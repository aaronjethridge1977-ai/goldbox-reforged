class_name HillsfarImport
extends RefCounted
## ADD, HILLSFAR (main chat 190; content/<game>/game.json "hillsfar"): a Hillsfar character file (.HIL) brought into the
## party as Curse's own import does it. From Talonius' Curse rebuild (saveload.pas LoadChar's Hillsfar branch, chargen.pas
## TrainingMenu's silent mode and ConHpBonus; read only, nothing copied) and DOSBox (main chat 189, lab data/c189/hil: a
## made-to-order HILDA.HIL joined as a level-3 fighter).
##
## Three paths, by what the save folder holds under the file's own base name: (a) a .GUY: that character, merged; (b) a
## Pool .CHA: converted as POOL's import, then merged; (c) neither: a new character. Only (c) is built so far: (a) and (b)
## return null (the ADD does nothing; docs/known-differences.md).
##
## (c): the game's new-character defaults (as the creator's start: the default icon colours, base AC and THAC0, two
## half-attacks of 1d2, Strength used, move 12, order number), a random id (the one draw before the training's), the
## name, the abilities, race (Hillsfar's less one; a half-orc comes in human) with its icon size and racial effects,
## the class by the file's class code through START.EXE's map, age, gender, alignment and experience from the file; the
## cleric, magic-user, fighter and thief levels 1 or 0 by the file's flags; a magic-user knows four first-level spells;
## then the free training as far as the experience reaches (CurseCreation's: no fee, every ready class at once, a
## magic-user learning its fixed spells; the experience kept); the platinum; the hit points from the file (the rolled
## HP the maximum less the Constitution bonus); then the load's recompute, as any loaded member.


static func cfg() -> Dictionary:
	var c = GameData.game().get("hillsfar", {})
	return c if c is Dictionary else {}


static func _at(key: String, default: int) -> int:
	var v = cfg().get("layout", {}).get(key, "")
	return String(v).hex_to_int() if String(v) != "" else default


## The file's name (a C string), as the ADD list shows it.
static func file_name(h: PackedByteArray) -> String:
	var at := _at("name", 0x4)
	var s := ""
	for i in 16:
		if at + i >= h.size() or h[at + i] == 0:
			break
		s += char(h[at + i])
	return s


## The member the file brings in, or null (a path not built, or a bad file).
static func member(hil_path: String, place: int, game_path: String, t: ClassTables, spells: SpellTable, types: ItemTypes,
		rng: RandomNumberGenerator) -> PartyMember:
	var h := GameData.read_bytes(hil_path)
	if h.size() < int(cfg().get("size", 188)):
		return null
	var stem := hil_path.get_basename()
	for ext in ["GUY", "CHA"]:
		# Paths (a) and (b): the original looks for the file's own base name with the other extension.
		if FileAccess.file_exists(stem + "." + ext) or FileAccess.file_exists(stem + "." + ext.to_lower()):
			return null
	return _new_member(h, place, game_path, t, spells, types, rng)


static func _new_member(h: PackedByteArray, place: int, game_path: String, t: ClassTables, spells: SpellTable, types: ItemTypes,
		rng: RandomNumberGenerator) -> PartyMember:
	if t == null:
		t = ClassTables.shared(game_path)
	if spells == null:
		spells = SpellTable.shared(game_path)
	var cc := CurseCreation.cfg()
	var rules := CreationRules.new()
	rules.load_ds(game_path)
	var d := PackedByteArray()
	d.resize(285)
	var colours: Array = cc.get("icon_colours", [])
	for i in range(1, 7):
		var k := int(colours[i - 1]) if i <= colours.size() else i
		d[0xC1 + i - 1] = ((k + 8) << 4) + k
	d[0xA9] = 50
	d[0x2D] = 40
	d[0x10D] = 1
	d[0xBB] = 1
	d[0xBC] = 1
	d[0x6C] = 1
	d[0xAB] = CreationRules._between(rng, 0, 255)
	d[0xA1] = 2
	d[0xA3] = 1
	d[0xA5] = 2
	d[0xAA] = 1
	d[0x72] = 12
	var name := file_name(h)
	d[0] = mini(name.length(), 15)
	for i in mini(name.length(), 15):
		d[1 + i] = name.unicode_at(i)
	d[0x10] = h[_at("strength", 0x14)]
	d[0x16] = h[_at("strength_exceptional", 0x15)]
	var ab := _at("abilities", 0x16)
	for i in 5:
		d[0x11 + i] = h[ab + i]
	var race := h[_at("race", 0x2D)] + 1
	if race == 6:
		race = 7     # a half-orc comes in human
	d[0x2E] = race
	d[0xC0] = 1 if race in [1, 3, 5] else 2
	var code := h[_at("class_code", 0x35)] & 0xF
	var cmap := GameData.ds_offset("creation", "hillsfar_classes")
	d[0x2F] = rules.ds_byte(cmap + code) if cmap >= 0 else 2
	d.encode_u16(0x30, h.decode_u16(_at("age", 0x1E)))
	var flags := _at("class_flags", 0xB7)
	# The file's cleric, magic-user, fighter and thief flags (the engine's class parts 0, 5, 2, 6).
	var parts := [0, 5, 2, 6]
	for k in 4:
		d[0x96 + parts[k]] = 1 if h[flags + k] > 0 else 0
	d[0x73] = 1
	d[0x9E] = h[_at("gender", 0x2C)]
	d[0xA0] = h[_at("alignment", 0x1C)]
	d.encode_u32(0xAC, h.decode_u32(_at("experience", 0x2E)))
	if d[0x96 + 5] > 0:
		for id in cfg().get("mage_spells", []):
			d[0x32 + int(id)] = 1
	var m := PartyMember.from_bytes(d, PackedByteArray())
	if m == null:
		return null
	var g := PackedByteArray()
	g.resize(RecordMap.game_size())
	# The place in the party at joining (the creator's order number 10 overwritten as the member joins: DOSBox, check 699).
	g[CurseCreation._hex("order_number_at", 0x143)] = place & 255
	for i in 6:
		g[0x10 + i * 2] = m.stats[i]
	g[0x1D] = m.strength_exceptional
	m.set_meta(PartyMember.GAME_RECORD_META, g)
	# The free training (TrainingMenu's silent mode, every class taught).
	var auto: Dictionary = cc.get("auto_spells", {})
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
	m.money[4] += int(cfg().get("platinum", 300))
	m.hp_max = h[_at("hp_max", 0x21)]
	m.hp = h[_at("hp", 0x20)]
	m.hp_rolled = clampi(m.hp_max - CurseTraining.con_bonus(m, t), 0, 255)
	m.raw[0x32] = m.hp_max
	m.raw[0x11B] = m.hp
	m.raw[0xB1] = m.hp_rolled
	m.refresh_cache()
	m.raw[0x6B] = CurseTraining.attack_level(m)
	m.recalculate(types)
	m.refresh_load_word()
	return m
