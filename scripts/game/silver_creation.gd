class_name SilverCreation
extends RefCounted
## CREATE NEW CHARACTER by Silver Blades' rules (main chat 257; content/silverblades/game.json "chargen" rules
## "silverblades"; CurseCreation hands its start_record and roll here). From Talonius' Silver Blades rebuild (chargen.pas
## CreateCharacterMenu, RollFirstLevelHp and TrainingMenu's new-character pass; read only, nothing copied) and DOSBox.
##
## As Curse's (CurseCreation) but: the experience 200,000 (two classes 100,000; three, and the magic-user / thief, 66,667:
## chargen experience); no platinum and no gold dice: a thief class brings 2d6 gold; a cleric knows every first-level
## cleric spell and a magic-user mage_spells; the tables (ages, limits, age marks, class lists) are START.EXE's, indexed
## by Silver Blades' race numbers (chargen race_tables: the engine's race to the table's row; the record keeps the
## engine's and the save renumbers it, record.json values); the first level's hit points and the free training by
## SilverRules (RollFirstLevelHp over every class held; then each pass trains every ready class at once, no experience
## taken, the class rules after each, the hit points each level); a magic-user learns auto_spells when a pass leaves it
## at one of their levels (the original's list names levels 6-9 only).


static func cfg() -> Dictionary:
	return CurseCreation.cfg()


static func active() -> bool:
	return String(cfg().get("rules", "")) == "silverblades"


## One roll from the record before it (`d0`): the member, trained as far as it goes, with its game record.
static func roll(rules: CreationRules, d0: PackedByteArray, t: ClassTables, types: ItemTypes,
		rng: RandomNumberGenerator, game_path: String) -> PartyMember:
	if t == null:
		t = ClassTables.load_from(game_path)
	var d := d0.duplicate()
	rules.roll_abilities(d, rng)
	var classes := 0
	var gold := 0
	var held: Array[int] = []
	for p in t.classes:
		if d[0x96 + p] == 0:
			continue
		classes += 1
		held.append(p)
		if p == 6:
			gold += CreationRules.dice(rng, 2, 6)
	d.encode_u16(0x88 + 3 * 2, gold)
	d[0xA1] = 2
	d[0xA3] = 1
	d[0xA5] = 2
	d[0xAA] = 1
	d[0x72] = 12
	d[0x6B] = 1
	_default_icon(d)
	var m := PartyMember.from_bytes(d, PackedByteArray())
	# The racial effects in the creator's order (racial_order; DOSBox ZZD.SFX, a dwarf: 47, 26, 97), not a load's.
	var order: Array = (cfg().get("racial_order", {}).get(str(m.race_id), []) as Array).map(func(x): return int(x))
	if not order.is_empty():
		m.affects.sort_custom(func(a, b): return order.find(int(a.effect)) < order.find(int(b.effect)))
	var g := PackedByteArray()
	g.resize(RecordMap.game_size())
	g[CurseCreation._hex("order_number_at", 0x155)] = int(cfg().get("order_number", 10))
	var race_at := SilverRules._hex("race_at", -1)
	if race_at >= 0:
		g[race_at] = rules.table_race(m.race_id)
	var uses: int = int(cfg().get("cure_disease", {}).get(str(m.class_id), 0))
	if uses > 0:
		g[CurseCreation._hex("cure_disease_at", 0x6D)] = uses
	# The known spells: a cleric every first-level cleric spell, a magic-user its four.
	if 0 in held:
		for id in range(1, int(SilverRules.cfg().get("spell_count", 0)) + 1):
			if SilverRules._spell_at(id, game_path) == Vector2i(0, 1):
				_know(m, g, id)
	if 5 in held:
		for id in cfg().get("mage_spells", []):
			_know(m, g, int(id))
	m.set_meta(PartyMember.GAME_RECORD_META, g)
	var fx := PackedByteArray()
	for id in cfg().get("class_effects", {}).get(str(m.class_id), []):
		fx.append_array(PackedByteArray([int(id), 0, 0, 255, 0, 0, 0, 0, 0]))
	SpecialAffects.add_records(m, fx)
	# The first level's hit points: every class held, over the class count.
	m.hp_max = 0
	m.hp = 0
	m.hp_rolled = 0
	SilverRules._roll_hp(m, t, held, maxi(classes, 1), rng)
	m.raw[0x11B] = m.hp
	# The free training: every class the experience reaches, a level a pass, the experience kept.
	var auto: Dictionary = cfg().get("auto_spells", {})
	for _pass in 40:
		var p := SilverRules.plan(m, t, 0xFF, false)
		var ready: Array[int] = []
		ready.assign(p.get("classes", []))
		if ready.is_empty():
			break
		SilverRules.train(m, t, ready, rng, types)
		var mu := m.level_in(5)
		if mu > 0 and auto.has(str(mu)):
			var gr: PackedByteArray = SilverRules._g(m).duplicate()
			for id in auto[str(mu)]:
				_know(m, gr, int(id))
			m.set_meta(PartyMember.GAME_RECORD_META, gr)
	m.refresh_cache()
	m.raw[0x6B] = SilverRules.attack_level(m, SilverRules.earlier(m, t.classes))
	m.recalculate(types)
	m.refresh_load_word()
	return m


## SetDefaultIcon (chargen default_icon): the combat icon's head by sex and icon size ("<sex>,<size>"), its body by the
## first class held in the body list's order, else body_else (DOSBox ZZF.WHO, a human male fighter: 5, 24).
static func _default_icon(d: PackedByteArray) -> void:
	var di: Dictionary = cfg().get("default_icon", {})
	if di.is_empty():
		return
	d[0xBD] = int(di.get("head", {}).get("%d,%d" % [d[0x9E] & 1, d[0xC0]], 0))
	d[0xBE] = int(di.get("body_else", 0))
	for pair in di.get("body", []):
		if d[0x96 + int(pair[0])] > 0:
			d[0xBE] = int(pair[1])
			break


static func _know(m: PartyMember, g: PackedByteArray, id: int) -> void:
	var at := SilverRules._hex("known_at", -1)
	if at >= 0 and at + id - 1 < g.size():
		g[at + id - 1] = 1
	if id <= 56 and id - 1 < m.spell_book.size():
		m.spell_book[id - 1] = 1
