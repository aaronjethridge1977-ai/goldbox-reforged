class_name ClassChange
extends RefCounted
## HUMAN CHANGE CLASSES (Curse's hall; main chat 185). The rules from Talonius' Curse rebuild (classcal.pas ChangeClass
## and its recalcs; read only, nothing copied) and DOSBox (Tilverton's hall, lab data/c185/cc: MATHEW, a lawful good
## paladin with STR 18(00) INT 17 WIS 16 DEX 17 CON 17 CHA 17, is offered FIGHTER and MAGIC-USER; after FIGHTER the
## sheet reads FIGHTER, LEVEL 1, EXP 0, THAC0 17, HP 49).
##
## Who may change to what: a class in the race's list (START.EXE's class lists) other than the current one, when every
## ability the current class needs at 9 or more is above 14 (permanent scores), every ability the new class needs at 9
## or more is above 16, and the new class takes the character's alignment (START.EXE's class minimums and alignments).
## The change: experience 0, one attack, the current class's level kept as the old level (game record), the highest
## level kept as the level at the change and set to 1, the current class 0 and the new one 1, every spell slot and
## memorized spell cleared (a new cleric gets a 1st-level slot; a new magic-user one, and four spells in the book), the
## class byte, THAC0, saves and slots worked out again, the class mask from the classes held, and any readied item the
## new mask can't use unreadied unless cursed.
##
## The game's own tables and record offsets come from content (game.json "class_change", start_exe "creation").
##
## Silver Blades (main chat 258; Talonius' Silver Blades classcal.pas ChangeClass and chargen.pas MainMenu, read only;
## DOSBox, lab data/c258/cc258): the same rules over its own record (class_change "human": the race byte's human, and
## old_levels_size earlier levels: anyone else, or a human who changed before, gets "<NAME> DOESN'T QUALIFY.", as
## an empty list), its 28 spell slot bytes and 75 memorized, its own class rules after (SilverRules.recalc: THAC0,
## attacks, slots and known spells, saves, the class mask, unreadying; the thief skills for any class, SilverRules
## change_thief), and its class effects: the
## paladin's Protection from Evil and the ranger's damage taken off, the new class's added (class_effects).


static func _cfg() -> Dictionary:
	return GameData.game().get("class_change", {})


static func _hex(key: String, default: int) -> int:
	var v = _cfg().get(key, "")
	return String(v).hex_to_int() if String(v) != "" else default


## The first class the character has a level in (the rebuild's FirstCurrentClass), -1 if none.
static func current_class(m: PartyMember) -> int:
	for c in 8:
		if m.level_in(c) > 0:
			return c
	return -1


## The classes `m` may change to, in the race's list order (class ids); [] when none (or the game has no change).
static func choices(m: PartyMember, game_path: String) -> Array[int]:
	var out: Array[int] = []
	var raw: PackedByteArray = m.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray())
	var rules := CreationRules.new()
	if _cfg().is_empty() or raw.is_empty() or not rules.load_ds(game_path):
		return out
	var lists := GameData.ds_offset("creation", "class_lists")
	var stride := int(_cfg().get("class_list_size", 12))
	var mins := GameData.ds_offset("creation", "class_min")
	var aligns := GameData.ds_offset("creation", "alignments")
	var abil := _hex("abilities_at", 0x10)
	var race := raw[_hex("race_at", 0x74)]
	var cur := current_class(m)
	if cur < 0:
		return out
	var perm := PackedInt32Array()
	for j in 6:
		perm.append(raw[abil + j * 2])
	var cur_ok := true
	for j in 6:
		if rules.ds_byte(mins + cur * 6 + j) >= 9 and perm[j] <= 14:
			cur_ok = false
	if not cur_ok:
		return out
	if _cfg().has("human"):
		if raw[_hex("race_at", 0x74)] != int(_cfg().human):
			return out
		var old := _hex("old_levels_at", 0x111)
		for i in int(_cfg().get("old_levels_size", 8)):
			if raw[old + i] != 0:
				return out
	var alignment := raw[_hex("alignment_at", 0x11B)]
	for i in rules.ds_byte(lists + race * stride):
		var c := rules.ds_byte(lists + race * stride + 1 + i)
		if c == cur:
			continue
		var ok := true
		for j in 6:
			if rules.ds_byte(mins + c * 6 + j) >= 9 and perm[j] <= 16:
				ok = false
		var al := false
		for k in rules.ds_byte(aligns + c * 10):
			if rules.ds_byte(aligns + c * 10 + 1 + k) == alignment:
				al = true
		if ok and al:
			out.append(c)
	return out


## The class's name as the game prints it (START.EXE's class names, upper case).
static func class_name_of(c: int, game_path: String) -> String:
	var rules := CreationRules.new()
	if not rules.load_ds(game_path):
		return PartyMember.CLASSES[c] if c < PartyMember.CLASSES.size() else "?"
	var at := GameData.ds_offset("creation", "class_names") + c * 27
	var s := ""
	for i in rules.ds_byte(at):
		s += char(rules.ds_byte(at + 1 + i))
	return s.to_upper()


## Changes `m` to a 1st-level `new_class` (see the header).
static func apply(m: PartyMember, new_class: int, game_path: String, tables: ClassTables, spells: SpellTable,
		types: ItemTypes) -> void:
	var g: PackedByteArray = m.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray()).duplicate()
	var cur := current_class(m)
	if g.is_empty() or cur < 0:
		return
	g[_hex("old_levels_at", 0x111) + cur] = m.level_in(cur)
	g[_hex("level_at_change_at", 0xE6)] = m.raw[0x73]
	var slots_at := _hex("spell_slots_at", 0x12D)
	for i in int(_cfg().get("spell_slots_size", 15)):
		g[slots_at + i] = 0
	var mem_at := _hex("memorized_at", 0x1E)
	for i in int(_cfg().get("memorized_size", 84)):
		g[mem_at + i] = 0
	m.freeze_cache()     # the record's THAC0 and AC cache stay as they were (DOSBox: MATHEW's 47), as TRAIN's (main chat 82)
	m.experience = 0
	m.raw.encode_u32(0xAC, 0)
	m.half_attacks = 2
	m.raw[0xA1] = 2
	m.raw[0x73] = 1
	m.set_level(cur, 0)
	m.set_level(new_class, 1)
	m.raw[0x2F] = new_class
	m.class_id = new_class
	m.char_class = PartyMember.CLASSES[new_class] if new_class < PartyMember.CLASSES.size() else "?"
	m.memorized.clear()
	m.learn_hours = 0
	if new_class == 5:
		var known_at := _hex("known_at", -1)
		for id in _cfg().get("mage_spells", []):
			if int(id) - 1 < m.spell_book.size():
				m.spell_book[int(id) - 1] = 1
			if known_at >= 0 and known_at + int(id) - 1 < g.size():
				g[known_at + int(id) - 1] = 1
	if SilverRules.active():
		m.set_meta(PartyMember.GAME_RECORD_META, g)
		SilverRules.recalc(m, ClassTables.shared(game_path), types)
		SilverRules.change_thief(m, ClassTables.shared(game_path))
		var fx: Dictionary = _cfg().get("class_effects", {})
		if not fx.is_empty():
			var gone: Array = fx.get("removed", [])
			for e in gone:
				for i in m.affects.size():
					if int(m.affects[i].effect) == int(e):
						m.affects.remove_at(i)
						break
			for e in fx.get(str(new_class), []):
				m.affects.append({"effect": int(e), "spell": 0, "minutes": 0, "value": 0xFF, "end": 0})
		return
	var rules := CreationRules.new()
	if _cfg().has("thac0_at") and rules.load_ds(game_path):
		_recalc(m, rules, spells)
	else:
		m.apply_class_tables(tables, spells)
	# The class mask: the classes held (an old class counts again once the new level passes it: not at the change).
	var flags_at := GameData.ds_offset("creation", "class_flags")
	if flags_at >= 0 and rules.load_ds(game_path):
		var mask := 0
		for c in 8:
			if m.level_in(c) > 0:
				mask += rules.ds_byte(flags_at + c)
		m.class_flags = mask
		m.raw[0xB0] = mask
	if types != null:
		for it in m.items:
			if it.readied and not it.cursed and (types.class_flags(it.type) & m.class_flags) == 0:
				it.readied = false
	m.set_meta(PartyMember.GAME_RECORD_META, g)


## The class-derived values worked out again from the game's own tables (Curse's START.EXE: class_change thac0_at,
## saves_at, thief_at; the rebuild's RecalcClassStats, RecalcSaves, RecalcThiefSkills, read only). At the change no
## earlier class counts (the new level 1 is not above the level at the change), so only the current levels are read.
## THAC0: the best of every class's row at its level, level 0 included (a fighter 1: 40). Saves: the best of the
## classes held. Thief skills: the thief level's row (level 0 for a non-thief: the eight bytes before level 1's row),
## the race's and the dexterity's adjustments, plus the original's uninitialised extra (DOSBox: 7 on every skill;
## thief_unset). Spell slots: a 1st-level slot for a new cleric (plus wisdom's, as Pool's) or magic-user; a cleric
## knows the 1st-level cleric spells. Not read: the items whose special raises the skills or saves (none at hand).
static func _recalc(m: PartyMember, rules: CreationRules, spells: SpellTable) -> void:
	var th := _hex("thac0_at", -1)
	var th_n := int(_cfg().get("thac0_levels", 13))
	var best := 0
	for c in 8:
		best = maxi(best, rules.ds_byte(th + c * th_n + clampi(m.level_in(c), 0, th_n - 1)))
	m.base_thac0_60 = best
	m.raw[0x2D] = best
	var sv := _hex("saves_at", -1)
	var sv_n := int(_cfg().get("saves_levels", 12))
	var saves := PackedInt32Array([20, 20, 20, 20, 20])
	for c in 8:
		var lv := m.level_in(c)
		if lv > 0:
			for k in 5:
				saves[k] = mini(saves[k], rules.ds_byte(sv + c * sv_n * 5 + (clampi(lv, 1, sv_n) - 1) * 5 + k))
	m.saves = saves
	for k in 5:
		m.raw[0x6D + k] = saves[k]
	var half := 2
	if m.level_in(2) > 6 or m.level_in(3) > 6 or m.level_in(4) > 7:
		half = 3
	m.half_attacks = half
	m.raw[0xA1] = half
	var ts := _hex("thief_at", -1)
	var tl := int(_cfg().get("thief_levels", 12))
	var extra := int(_cfg().get("thief_unset", 0))
	var lvl := clampi(m.level_in(6), 0, tl)
	var race := m.raw[0x2E]
	var dex := clampi(m.stats[3], 9, 18) if m.stats.size() > 3 else 9
	for k in 8:
		var b := rules.ds_byte(ts + (lvl - 1) * 8 + k)
		var ra := _sb(rules.ds_byte(ts + tl * 8 + (clampi(race, 1, 7) - 1) * 8 + k))
		var v := 0
		if not (ra < 0 and b < absi(ra) + extra):
			v = b + ra + extra
			if k < 5:
				v += _sb(rules.ds_byte(ts + tl * 8 + 56 + (dex - 9) * 5 + k))
		m.raw[0x77 + k] = v & 0xFF
	var cl := [0, 0, 0]
	var mu := [0, 0, 0]
	if m.level_in(0) > 0:
		cl[0] = 1 + (1 if m.stats[2] > 12 else 0) + (1 if m.stats[2] > 13 else 0)
		if spells != null:
			for id in range(1, mini(m.spell_book.size(), SpellTable.named_count()) + 1):
				if spells.spell_class(id) == SpellTable.CLERIC and spells.level(id) == 1:
					m.spell_book[id - 1] = 1
	if m.level_in(5) > 0:
		mu[0] = 1
	m.spell_slots = [cl, mu]
	for k in 3:
		m.raw[0xB2 + k] = cl[k]
		m.raw[0xB5 + k] = mu[k]


static func _sb(b: int) -> int:
	return b - 256 if b > 127 else b
