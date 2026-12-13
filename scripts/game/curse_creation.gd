class_name CurseCreation
extends RefCounted
## CREATE NEW CHARACTER by Curse's rules (main chat 187; content/<game>/game.json "chargen" rules "curse"). From Talonius'
## Curse rebuild (chargen.pas CreateCharacterMenu, RollFirstLevelHp, ConHpBonus and TrainingMenu's autoTraining;
## charhlp.pas RecalcStats's attack level; read only, nothing copied) and DOSBox (Tilverton's hall, lab data/c187/cr: a
## human fighter from the dice 11111111, CRA.GUY).
##
## Before the roll, as Pool's (CreationRules.start_record): the random id, then the age once; the experience by class
## (25,000, split by the classes), the default icon colours, no portrait. Each roll: the abilities (CreationRules
## roll_abilities: the best of six 3d6 + 1, exceptional Strength for fighters, paladins and rangers); for each class
## held its old gold dice (rolled, unused) and a magic-user's four spells; 300 platinum; the first level's hit points
## (each class the better of two rolls of its first dice, the Constitution bonus over the class count); then the free
## training as far as the experience reaches (every ready class at once, no fee, the experience kept; a magic-user learns
## auto_spells at each new level). The class's standing effects (a paladin's Protection from Evil, a ranger's damage) and
## a paladin's Cure Disease use come with the record.


static func cfg() -> Dictionary:
	var c = GameData.game().get("chargen", {})
	return c if c is Dictionary else {}


## Curse's creation, or a later game's built on it (Silver Blades: SilverCreation, main chat 257).
static func active() -> bool:
	return String(cfg().get("rules", "")) in ["curse", "silverblades"]


## Whether the creator asks for a portrait (HEAD BODY KEEP): Pool's does, Curse's has none.
static func portraits() -> bool:
	return bool(cfg().get("portraits", true))


static func _hex(key: String, default: int) -> int:
	var v = cfg().get(key, "")
	return String(v).hex_to_int() if String(v) != "" else default


## The record before the roll (CreationRules.start_record with the game's experience and no portrait).
static func start_record(rules: CreationRules, race: int, sex: int, c: int, alignment: int,
		rng: RandomNumberGenerator) -> PackedByteArray:
	var d := rules.start_record(race, sex, c, alignment, rng)
	d[0xBB] = 0
	d[0xBC] = 0
	d.encode_u32(0xAC, int(cfg().get("experience", {}).get(str(c), cfg().get("experience_default", 25000))))
	return d


## One roll from the record before it (`d0`, kept for the next roll): the member, trained as far as it goes, with its
## game record (PartyMember.GAME_RECORD_META).
static func roll(rules: CreationRules, d0: PackedByteArray, t: ClassTables, spells: SpellTable, types: ItemTypes,
		rng: RandomNumberGenerator, game_path: String) -> PartyMember:
	if SilverCreation.active():
		return SilverCreation.roll(rules, d0, t, types, rng, game_path)
	if t == null:
		t = ClassTables.load_from(game_path)
	var d := d0.duplicate()
	rules.roll_abilities(d, rng)
	var classes := 0
	var gold_at := GameData.ds_offset("creation", "gold")
	for p in 8:
		if d[0x96 + p] == 0:
			continue
		classes += 1
		if gold_at >= 0:
			CreationRules.dice(rng, rules.ds_byte(gold_at + p * 2), rules.ds_byte(gold_at + p * 2 + 1))   # unused
		if p == 5:
			for id in cfg().get("mage_spells", []):
				d[0x32 + int(id)] = 1
	d.encode_u16(0x88 + 4 * 2, int(cfg().get("platinum", 300)))
	d[0xA1] = 2
	d[0xA3] = 1
	d[0xA5] = 2
	d[0xAA] = 1
	d[0x72] = 12
	d[0x6B] = 1
	var m := PartyMember.from_bytes(d, PackedByteArray())
	var g := PackedByteArray()
	g.resize(RecordMap.game_size())
	g[_hex("order_number_at", 0x143)] = int(cfg().get("order_number", 10))
	var uses: int = int(cfg().get("cure_disease", {}).get(str(m.class_id), 0))
	if uses > 0:
		g[_hex("cure_disease_at", 0x191)] = uses
	m.set_meta(PartyMember.GAME_RECORD_META, g)
	var fx := PackedByteArray()
	for id in cfg().get("class_effects", {}).get(str(m.class_id), []):
		var r := PackedByteArray([int(id), 0, 0, 255, 0, 0, 0, 0, 0])
		fx.append_array(r)
	SpecialAffects.add_records(m, fx)
	# The first level's hit points (RollFirstLevelHp with every class; the Constitution bonus over the class count).
	var rolled := 0
	for p in 8:
		if m.level_in(p) > 0:
			var n := int(t.first_dice[p])
			var r1 := CurseTraining._roll(n, int(t.hit_die[p]), rng)
			var r2 := CurseTraining._roll(n, int(t.hit_die[p]), rng)
			rolled += maxi(r1, r2)
	classes = maxi(classes, 1)
	var con := CurseTraining.con_bonus(m, t)
	var hp := 1 if con < 0 and rolled <= -con + classes else (rolled + con) / classes
	m.hp_max = clampi(hp, 1, 255)
	m.hp = m.hp_max
	m.hp_rolled = rolled / classes
	m.raw[0x32] = m.hp_max
	m.raw[0x11B] = m.hp
	m.raw[0xB1] = m.hp_rolled
	# The free training.
	var auto: Dictionary = cfg().get("auto_spells", {})
	while true:
		var ready := CurseTraining.auto_classes(m, t)
		if ready.is_empty():
			break
		CurseTraining.train(m, t, spells, ready, rng, game_path, types, false)
		var mu := m.level_in(5)
		if mu > 0 and auto.has(str(mu)):
			var gr: PackedByteArray = (m.get_meta(PartyMember.GAME_RECORD_META) as PackedByteArray).duplicate()
			for id in auto[str(mu)]:
				CurseTraining._know(m, gr, int(id))
			m.set_meta(PartyMember.GAME_RECORD_META, gr)
	m.refresh_cache()
	m.raw[0x6B] = CurseTraining.attack_level(m)
	m.recalculate(types)
	m.refresh_load_word()
	return m


## The kept character: its name, and the permanent abilities (the rolled ones) in the game record.
static func finish(m: PartyMember, name: String) -> void:
	m.name = name
	for i in 16:
		m.raw[i] = 0
	m.raw[0] = name.length()
	for i in mini(name.length(), 15):
		m.raw[1 + i] = name.unicode_at(i)
	var g: PackedByteArray = m.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray())
	if g.size() > 0x1D:
		for i in 6:
			g[0x10 + i * 2] = m.stats[i]
		g[0x1D] = m.strength_exceptional
		m.set_meta(PartyMember.GAME_RECORD_META, g)
