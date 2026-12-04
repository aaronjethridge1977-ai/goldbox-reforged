class_name HillsfarImport
extends RefCounted
## ADD, HILLSFAR (main chat 190; content/<game>/game.json "hillsfar"): a Hillsfar character file (.HIL) brought into the
## party as Curse's own import does it. From Talonius' Curse rebuild (saveload.pas LoadChar's Hillsfar branch, chargen.pas
## TrainingMenu's silent mode and ConHpBonus, money.pas GivePlatinum; read only, nothing copied) and DOSBox (main chats
## 189-190, lab data/c190/hil, ck13-ck15).
##
## Three paths, by whether a character of the file's name is in the save folder: (a) a .GUY holds that name: the
## character in <the .HIL's base name>.GUY, merged; (b) else a Pool .CHA holds it: <base name>.CHA converted as POOL's
## import, then merged; (c) neither: a new character.
##
## (c): the game's new-character defaults (as the creator's start: the default icon colours, base AC and THAC0, two
## half-attacks of 1d2, Strength used, move 12), a random id (the one draw before the training's), the name, the
## abilities, race (Hillsfar's less one; a half-orc comes in human) with its icon size and racial effects, the class by
## the file's class code through START.EXE's map, age, gender, alignment and experience from the file; the cleric,
## magic-user, fighter and thief levels 1 or 0 by the file's flags; a magic-user knows four first-level spells; then the
## free training as far as the experience reaches (CurseCreation's: no fee, every ready class at once, a magic-user
## learning its fixed spells; the experience kept); the platinum; the hit points from the file (the rolled HP the maximum
## less the Constitution bonus); then the load's recompute, as any loaded member.
##
## The merge, (a) and (b): the better of each ability (permanent; the current set with it), of exceptional Strength
## (current), of the experience and of the age; the file's gold as platinum (gold / 5) when worth more than the coins
## held (valued in gold, half up), the coins dropped first and the platinum given as a sale's (an overloaded member
## takes what fits: ShopScreen.appraisal_pay); the cleric, magic-user, fighter and thief levels 1 or 0 by the flags
## (other classes kept), the highest level 1, the script flag; the silent training; the hit points from the file. The
## items and effects come in after the merge (the record's own .SWG and .FX), so the training runs without them.
## (a) only: an item for each charge kind the file holds (chime, wand, ring, healing potions: game.json charge_items),
## ahead of the character's own items. **The original's slip** (docs/original-bugs.md C11): once a charge item is given,
## the character's own items are lost (the .SWG list is linked to the item template, not the member's list); with
## ORIGINAL'S BUGS off they are kept, after the charge items. (b) only: no .SPC is read (C12: a Pool demi-human comes in
## without its racial effects; with ORIGINAL'S BUGS off they are kept as POOL's import keeps them).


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


## The member the file brings in, or null (a bad file, or a named file the original would ask the disk for).
static func member(hil_path: String, place: int, game_path: String, t: ClassTables, spells: SpellTable, types: ItemTypes,
		rng: RandomNumberGenerator) -> PartyMember:
	var h := GameData.read_bytes(hil_path)
	if h.size() < int(cfg().get("size", 188)):
		return null
	if t == null:
		t = ClassTables.shared(game_path)
	if spells == null:
		spells = SpellTable.shared(game_path)
	var folder := hil_path.get_base_dir()
	var stem := hil_path.get_basename()
	var name := file_name(h).left(15)
	if _named(folder, "GUY", name):
		var guy := GameData.real_path(stem + ".GUY")
		if not FileAccess.file_exists(guy):
			return null
		var m := PartyMember.load_files(guy, guy)
		if m == null:
			return null
		return _merge(m, h, game_path, t, spells, types, rng, true)
	if _named(folder, "CHA", name):
		var cha := GameData.real_path(stem + ".CHA")
		if not FileAccess.file_exists(cha):
			return null
		# LoadChar reads the .SPC in POOL's import only: the original's slip C12 (a dwarf, gnome, halfling or elf loses
		# its racial effects); with ORIGINAL'S BUGS off its racial ones are kept, as POOL's import keeps them.
		var m := PoolImport.member(cha, place, game_path, not OriginalBugs.on())
		if m == null:
			return null
		return _merge(m, h, game_path, t, spells, types, rng, false)
	return _new_member(h, game_path, t, spells, types, rng)


## Whether a file of this kind in the folder holds the name (16 bytes at 0, the length first).
static func _named(folder: String, ext: String, name: String) -> bool:
	for f in GameData.list_files(folder, ext):
		var d := GameData.read_bytes(folder.path_join(f))
		if d.size() < 16:
			continue
		var s := ""
		for i in mini(d[0], 15):
			s += char(d[1 + i])
		if s == name:
			return true
	return false


static func _new_member(h: PackedByteArray, game_path: String, t: ClassTables, spells: SpellTable, types: ItemTypes,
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
	g[CurseCreation._hex("order_number_at", 0x143)] = int(cc.get("order_number", 10))     # the join numbers it again
	for i in 6:
		g[0x10 + i * 2] = m.stats[i]
	g[0x1D] = m.strength_exceptional
	m.set_meta(PartyMember.GAME_RECORD_META, g)
	_train(m, t, spells, types, rng, game_path)
	m.money[4] += int(cfg().get("platinum", 300))
	_hp(m, h, t)
	_loaded(m, types)
	return m


## The silent training (TrainingMenu's autoTraining, every class taught here): as the creator's free training.
static func _train(m: PartyMember, t: ClassTables, spells: SpellTable, types: ItemTypes, rng: RandomNumberGenerator,
		game_path: String) -> void:
	var auto: Dictionary = CurseCreation.cfg().get("auto_spells", {})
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


## The hit points from the file; the rolled HP the maximum less the Constitution bonus.
static func _hp(m: PartyMember, h: PackedByteArray, t: ClassTables) -> void:
	m.hp_max = h[_at("hp_max", 0x21)]
	m.hp = h[_at("hp", 0x20)]
	m.hp_rolled = clampi(m.hp_max - CurseTraining.con_bonus(m, t), 0, 255)
	m.raw[0x32] = m.hp_max
	m.raw[0x11B] = m.hp
	m.raw[0xB1] = m.hp_rolled


## LoadChar's end: RecalcStats and RecalcClassStats.
static func _loaded(m: PartyMember, types: ItemTypes) -> void:
	m.refresh_cache()
	m.raw[0x6B] = CurseTraining.attack_level(m)
	m.recalculate(types)
	m.refresh_load_word()


## The merge into a loaded character (paths a and b); `charges` gives the charge items (a).
static func _merge(m: PartyMember, h: PackedByteArray, game_path: String, t: ClassTables, spells: SpellTable,
		types: ItemTypes, rng: RandomNumberGenerator, charges: bool) -> PartyMember:
	var g: PackedByteArray = (m.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray()) as PackedByteArray).duplicate()
	if g.size() < 0x1E:
		return null
	var v := h[_at("strength", 0x14)]
	if g[0x10] < v:
		g[0x10] = v
		m.stats[0] = v
		m.raw[0x10] = v
	v = h[_at("strength_exceptional", 0x15)]
	if m.strength_exceptional < v:
		m.strength_exceptional = v
		m.raw[0x16] = v
		g[0x1D] = v
	var ab := _at("abilities", 0x16)
	for i in range(1, 6):
		v = h[ab + i - 1]
		if g[0x10 + i * 2] < v:
			g[0x10 + i * 2] = v
			m.stats[i] = v
			m.raw[0x10 + i] = v
	var xp := h.decode_u32(_at("experience", 0x2E))
	if m.experience < xp:
		m.experience = xp
		m.raw.encode_u32(0xAC, xp)
	# The gold: the coins' worth in gold, half up (CreatureCoinValueInGold); the coins dropped, their weight with them.
	var gold := h.decode_s32(_at("gold", 0x28))
	if (m.wealth_copper() + 100) / 200 < gold:
		for j in 5:
			m.lower_load(m.money[j])
			m.money[j] = 0
		var note: String = ShopScreen.appraisal_pay(m, gold / 5)[0]
		if note != "":
			m.set_meta("join_note", note)
	var age := h.decode_u16(_at("age", 0x1E))
	if m.raw.decode_u16(0x30) < age:
		m.raw.encode_u16(0x30, age)
		m.age = age
	var flags := _at("class_flags", 0xB7)
	var parts := [0, 5, 2, 6]
	for k in 4:
		m.set_level(parts[k], 1 if h[flags + k] > 0 else 0)
	m.raw[0x73] = 1
	if h[_at("script_flag", 0x26)] != 0:
		g[_hex(cfg().get("script_flags_at", "0x192"))] = 1
	m.set_meta(PartyMember.GAME_RECORD_META, g)
	# The items and effects come after the merge: the training runs without them.
	var own: Array[GameItem] = m.items
	var fx: Array = m.affects
	m.items = []
	m.affects = []
	_train(m, t, spells, types, rng, game_path)
	_hp(m, h, t)
	var got: Array[GameItem] = []
	if charges:
		for c in cfg().get("charge_items", []):
			var n := h[_hex(c.at)]
			if n > 0:
				got.append(_charge_item(c, n))
	if got.is_empty() or not OriginalBugs.on():
		got.append_array(own)
	m.items = got
	m.affects = fx
	_loaded(m, types)
	return m


static func _hex(v) -> int:
	return String(v).hex_to_int()


## A charge item (game.json charge_items: type, the three name words, plus, weight, value, charges and effect, each
## "per" a charge where the entry says so).
static func _charge_item(c: Dictionary, n: int) -> GameItem:
	var rec := PackedByteArray()
	rec.resize(GameItem.SIZE)
	rec[46] = int(c.type)
	var words: Array = c.names
	for k in 3:
		rec[47 + k] = int(words[k])
	rec[50] = int(c.get("plus", 0))
	rec.encode_u16(55, int(c.get("weight", 0)) * (n if c.get("weight_per", false) else 1))
	rec.encode_u16(58, (int(c.value) * n) & 0xFFFF)
	rec[60] = n
	rec[61] = int(c.effect)
	return GameItem.from_record(rec)
