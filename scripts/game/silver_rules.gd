class_name SilverRules
extends RefCounted
## Silver Blades' class rules as a character loads (game.json "class_rules" rules "silverblades"; main chat 255): the
## original's every character load and the party's ADD end with its RecalcClassStats (Talonius' Silver Blades
## classcal.pas and saveload.pas LoadChar, read only, nothing copied), from Silver Blades' own tables (ClassTables
## _load_rules) and Silver Blades' record offsets (class_rules: race_at, old_levels_at, level_at_change_at,
## spell_slots_at). Measured against the original's saves after ADD, CURSE (DOSBox, main chat 254, lab
## data/c255/imp254/orig: DURGIN's saves and thief skills, ALWYN's and NESSA's spell slots).
##
## Seven classes (cleric, druid, fighter, paladin, ranger, magic-user, thief) to level 18; base THAC0 the best over the
## classes; attacks 3 / 4 at fighter and paladin 7 / 13, ranger 8 / 15; four lists of seven spell slots (cleric, druid,
## an unused one, magic-user); saves the lowest over the classes held, and then once more for the last class (the
## thief) at its earlier level, which for a thief never changed reads the row before the thief's table, the
## magic-user's level 18 (DURGIN's 10 7 5 9 6); thief skills from base, race (Silver Blades' race order; a human takes
## the sixth row) and Dexterity 9-19, with no item; the item mask from current and earlier classes.
## Known spells: a cleric (and a paladin past 8) knows every cleric spell of a level it has slots for, a ranger past 7
## every druid and magic-user spell likewise, from Silver Blades' own spell list (class_rules spells_at: the 16-byte
## entries after the 117 names in START.EXE, list then level; lists 0 cleric, 1 druid, 3 magic-user).


static func cfg() -> Dictionary:
	return GameData.game().get("class_rules", {})


static func active() -> bool:
	return String(cfg().get("rules", "")) == "silverblades"


static func _hex(key: String, default: int) -> int:
	var v = cfg().get(key, "")
	return String(v).hex_to_int() if String(v) != "" else default


static func _g(m: PartyMember) -> PackedByteArray:
	return m.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray())


## Main chat 327: 0 for a game with no old_levels_at (Champions, which reads the window as Silver Blades does): before, the
## missing offset read record byte c - 1, a letter of the name, so the window's 0xC9 gave a human fighter a magic-user level
## (ECL3.96 0x9B62, the windcaptain's parchment: ours handed it to AXEL GREASE, the original to MOONSHINE, its first mage).
static func old_level(m: PartyMember, c: int) -> int:
	var base := _hex("old_levels_at", -1)
	if base < 0:
		return 0
	var g := _g(m)
	var at := base + c
	return g[at] if at < g.size() else 0


## The rebuild's EarlierClassActive: a human's first current class's level (the thief's when none before it) above the
## level at the change.
static func earlier(m: PartyMember, n: int) -> int:
	if m.race_id != 7:
		return 0
	var i := 0
	while i < n - 1 and m.level_in(i) == 0:
		i += 1
	var g := _g(m)
	var at := _hex("level_at_change_at", -1)
	var change: int = g[at] if at >= 0 and at < g.size() else 0
	return 1 if m.level_in(i) > change else 0


static func _attacks(m: PartyMember, c: int, lv: int) -> void:
	if c in [2, 3]:
		if lv > 6:
			m.half_attacks = 3
		if lv > 12:
			m.half_attacks = 4
	elif c == 4:
		if lv > 7:
			m.half_attacks = 3
		if lv > 14:
			m.half_attacks = 4


static func recalc(m: PartyMember, t: ClassTables, types: ItemTypes = null) -> void:
	if t == null or t.thac0_60.is_empty():
		return
	var g := _g(m).duplicate()
	var n := t.classes
	var act := earlier(m, n)
	var best := 0
	for c in n:
		var lv := m.level_in(c)
		best = maxi(best, t.thac0_at(c, lv))
		if m.raw[0x73] < lv:
			m.raw[0x73] = lv
		_attacks(m, c, lv)
	_slots(m, t, g, act)
	_saves(m, t)
	if m.level_in(6) > 0 or (act and old_level(m, 6) > 0):
		_thief(m, g, act, t.game_path)
	var mask := 0
	for c in n:
		var o := old_level(m, c)
		if m.level_in(c) > 0 or (o > 0 and o < m.raw[0x73]):
			mask += int(t.class_flags[c]) if c < t.class_flags.size() else 0
	m.class_flags = mask
	m.raw[0xB0] = mask
	if types != null:
		for it in m.items:
			if it.readied and not it.cursed and (types.class_flags(it.type) & mask) == 0:
				it.readied = false
	if act:
		for c in n:
			var lv := old_level(m, c)
			_attacks(m, c, lv)
			best = maxi(best, t.thac0_at(c, lv))
	m.base_thac0_60 = best
	m.raw[0x2D] = best
	m.raw[0xA1] = m.half_attacks
	if not g.is_empty():
		m.set_meta(PartyMember.GAME_RECORD_META, g)


## The attack level (the record's 0xE6; charhlp.pas RecalcStats, read only): the highest current fighter, ranger or
## paladin level while one is held (or an earlier fighter level once active), else 1. Set by the creation (DOSBox, main
## chat 257: a new human fighter at level 8 saves 8, a dwarf fighter / thief at 7 / 8 saves 7); not by the class rules a
## load runs: the original's ADD CURSE keeps GARRET's 9 at fighter level 10 (save J).
static func attack_level(m: PartyMember, act: int) -> int:
	if m.level_in(2) > 0 or m.level_in(3) > 0 or m.level_in(4) > 0 or (act and old_level(m, 2) > 0):
		return maxi(m.level_in(2), maxi(m.level_in(4), m.level_in(3)))
	return 1


static func _gain(t: ClassTables, c: int, level: int, k: int) -> int:
	if c >= t.slot_gain.size() or level >= (t.slot_gain[c] as Array).size():
		return 0
	var row: Array = t.slot_gain[c][level]
	return int(row[k]) if k < row.size() else 0


## The spell slots: four lists of seven in the game record (spell_slots_at; cleric, druid, unused, magic-user), the first
## three of the cleric's and the magic-user's in the engine's.
static func _slots(m: PartyMember, t: ClassTables, g: PackedByteArray, act: int) -> void:
	var lists := []
	for k in 4:
		lists.append([0, 0, 0, 0, 0, 0, 0])
	var cl: Array = lists[0]
	var dr: Array = lists[1]
	var mu: Array = lists[3]
	for c in t.classes:
		var lv := old_level(m, c) if act and old_level(m, c) != 0 else m.level_in(c)
		if lv <= 0:
			continue
		match c:
			0:
				# The cleric's count runs to the current and (once active) earlier levels together.
				var total := m.level_in(0) + old_level(m, 0) * act
				if total > 0:
					for k in 7:
						cl[k] = 0
					cl[0] = 1
					for j in range(2, total + 1):
						for k in 7:
							cl[k] += _gain(t, 0, j, k)
					var wis: int = m.stats[2]
					if wis > 12 and cl[0] > 0: cl[0] += 1
					if wis > 13 and cl[0] > 0: cl[0] += 1
					if wis > 14 and cl[1] > 0: cl[1] += 1
					if wis > 15 and cl[1] > 0: cl[1] += 1
					if wis > 16 and cl[2] > 0: cl[2] += 1
					if wis > 17 and cl[3] > 0: cl[3] += 1
					if wis < 17: cl[5] = 0
					if wis < 18: cl[6] = 0
				_learn(m, g, lists, [0], t.game_path)
			3:
				if lv > 8:
					for j in range(9, lv + 1):
						for k in 7:
							cl[k] += _gain(t, 3, j, k)
					_learn(m, g, lists, [0], t.game_path)
			4:
				if lv > 7:
					for j in range(8, lv + 1):
						for k in 3:
							dr[k] += _gain(t, 4, j, k)
						for k in range(3, 5):
							mu[k - 3] += _gain(t, 4, j, k)
					_learn(m, g, lists, [1, 3], t.game_path)
			5:
				mu[0] += 1
				for j in range(2, lv + 1):
					for k in 7:
						mu[k] += _gain(t, 5, j, k)
				if m.stats[1] < 12: mu[5] = 0
				if m.stats[1] < 14: mu[6] = 0
	# A readied Ring of Wizardry (special 0x81) doubles the magic-user's 5th-level slots (Curse: levels 1-3).
	for it in m.items:
		if it.readied and it.raw.size() > 62 and it.raw[62] == 0x81:
			mu[4] += mu[4]
	var at := _hex("spell_slots_at", -1)
	if at >= 0 and at + 28 <= g.size():
		for l in 4:
			for k in 7:
				g[at + l * 7 + k] = int(lists[l][k]) & 0xFF
	m.spell_slots = [cl.slice(0, 3), mu.slice(0, 3)]
	for k in 3:
		m.raw[0xB2 + k] = int(cl[k]) & 0xFF
		m.raw[0xB5 + k] = int(mu[k]) & 0xFF


static var _spells := PackedByteArray()
static var _spells_path := ""


## Each spell's [list, level] from START.EXE (class_rules spells_at, spell_count entries of 16 bytes), read once a game.
static func _spell_at(id: int, game_path: String) -> Vector2i:
	if _spells_path != game_path:
		_spells_path = game_path
		_spells = PackedByteArray()
		var rules := CreationRules.new()
		var at := _hex("spells_at", -1)
		if at >= 0 and rules.load_ds(game_path):
			for i in int(cfg().get("spell_count", 0)):
				_spells.append(rules.ds_byte(at + i * 16))
				_spells.append(rules.ds_byte(at + i * 16 + 1))
	var k := (id - 1) * 2
	return Vector2i(_spells[k], _spells[k + 1]) if k >= 0 and k + 1 < _spells.size() else Vector2i(-1, 0)


## Every spell of the lists `which` whose level has slots now is known (the record's known bytes from known_at; the
## engine's spell book for the ids it shares, 1-56). A level outside 1-7 reads the four lists as one row of 28 bytes
## from (list, level 1), as the original's array does: always an empty slot for the shipped list.
static func _learn(m: PartyMember, g: PackedByteArray, lists: Array, which: Array, game_path: String) -> void:
	var at := _hex("known_at", -1)
	for id in range(1, int(cfg().get("spell_count", 0)) + 1):
		var s := _spell_at(id, game_path)
		if not s.x in which:
			continue
		var flat := s.x * 7 + s.y - 1
		if flat < 0 or flat >= 28 or int(lists[flat / 7][flat % 7]) <= 0:
			continue
		if at >= 0 and at + id - 1 < g.size():
			g[at + id - 1] = 1
		if id <= 56 and id - 1 < m.spell_book.size():
			m.spell_book[id - 1] = 1


## The saves: each the lowest over the classes held; then the last class's (the thief's) at its earlier level when its
## current level is above it, which for an earlier level 0 is the row before the thief's table (the magic-user's level
## 18): the original's bytes (DURGIN, a dwarf fighter / thief, 10 7 5 9 6), with ORIGINAL'S BUGS on (every lab run);
## off (the default; the Lead, board 2026-12-17 06:30; docs/original-bugs.md S1) a thief who never changed class takes
## only the thief's own table, no row before it. The poison save takes the Constitution
## bonus with a readied item of special 6 (the first readied special the search finds; no race test) and for 19+.
static func _saves(m: PartyMember, t: ClassTables) -> void:
	var item6 := false
	for it in m.items:
		if it.readied and it.raw.size() > 62 and it.raw[62] > 0x80:
			item6 = (it.raw[62] & 0x7F) == 6
			break
	var n := t.classes
	var last := n - 1
	var lb := old_level(m, last)
	var after := PackedInt32Array([20, 20, 20, 20, 20])
	if m.level_in(last) > lb:
		if lb > 0:
			after = t.saves_at(last, lb)
		elif last > 0 and OriginalBugs.on():
			after = (t.saves[last - 1] as Array).back()
	var con: int = m.stats[4]
	var s := PackedInt32Array([20, 20, 20, 20, 20])
	for k in 5:
		for c in n:
			if m.level_in(c) > 0:
				s[k] = mini(s[k], t.saves_at(c, m.level_in(c))[k])
		s[k] = mini(s[k], after[k])
	if item6:
		s[0] += PoolImport.range_value(cfg().get("con_save_item", []), con)
	s[0] += PoolImport.range_value(cfg().get("con_save_high", []), con)
	m.saves = s
	for k in 5:
		m.raw[0x6D + k] = clampi(s[k], 0, 255)


## The thief skills: base at the thief level (current, plus earlier once active), the race's row (race_at, Silver
## Blades' numbering; a negative one that would take the skill below 0 gives 0) and, for the first five, Dexterity's.
## HUMAN CHANGE CLASSES' own RecalcThiefSkills (main chat 258; Talonius' Silver Blades classcal.pas ChangeClass, read
## only): run for every class, so a non-thief reads the thief table's level 0, the eight bytes before level 1's row
## (DOSBox, lab data/c258/cc258: TOMAS to fighter and NESSA to cleric, Dexterity 14, saved 7 16 6 2 3 9 11 0).
static func change_thief(m: PartyMember, t: ClassTables) -> void:
	_thief(m, _g(m), earlier(m, t.classes), t.game_path, true)


static func _thief(m: PartyMember, g: PackedByteArray, act: int, game_path: String, from_zero := false) -> void:
	var rules := CreationRules.new()
	var ts := _hex("thief_at", -1)
	if ts < 0 or not rules.load_ds(game_path):
		return
	var tl := int(cfg().get("thief_levels", 18))
	var races := int(cfg().get("thief_races", 6))
	var dx: Array = cfg().get("thief_dex", [9, 19])
	var lvl := clampi(m.level_in(6) + old_level(m, 6) * act, 0 if from_zero else 1, tl)
	var ra_at := _hex("race_at", -1)
	var race: int = clampi(g[ra_at] if ra_at >= 0 and ra_at < g.size() else races, 1, races)
	var dex := clampi(m.stats[3], int(dx[0]), int(dx[1]))
	for k in 8:
		var b := rules.ds_byte(ts + (lvl - 1) * 8 + k)
		var ra := rules.ds_byte(ts + tl * 8 + (race - 1) * 8 + k)
		ra = ra - 256 if ra > 127 else ra
		var v := 0
		if not (ra < 0 and b < absi(ra)):
			v = b + ra
			if k < 5:
				var d := rules.ds_byte(ts + tl * 8 + races * 8 + (dex - int(dx[0])) * 5 + k)
				v += d - 256 if d > 127 else d
		m.raw[0x77 + k] = v & 0xFF


## TRAIN CHARACTER by Silver Blades' rules (Talonius' Silver Blades chargen.pas TrainingMenu and RollFirstLevelHp, read
## only; main chat 255): free; a class at its race's cap (class_rules caps: [race (the engine's numbers), class, ability
## (0 STR, 1 INT), lowest level, highest level, lowest score, highest score]) trains no more; every class whose next level
## the experience reaches is ready, and the experience drops to "the level after next's, less 1" where it reaches that;
## the pass for the dearest class (its cost read at the last class's level, as Curse's) adds that class but keeps the
## others (Curse: that class alone). As PartyMember.training_plan: {"error": text} or {"classes": [...]}.
static func plan(m: PartyMember, t: ClassTables, hall_mask: int, cut := true) -> Dictionary:
	if m.status != PartyMember.STATUS_OKAY:
		return {"error": "WE ONLY TRAIN CONSCIOUS PEOPLE"}
	var bits := ClassTables.CLASS_MASKS
	var n := t.classes
	var mask_a := 0
	var mask_b := 0
	var best_xp := 0
	var cur := 0
	for c in n:
		if m.level_in(c) <= 0:
			continue
		mask_b |= bits[c]
		cur = m.level_in(c)
		if _capped(m, c, cur):
			continue
		var need := t.needed(c, cur + 1)
		if need > 0 and need <= m.experience:
			mask_a |= bits[c]
			var after := t.needed(c, cur + 2)
			if after > 0 and m.experience >= after and after > best_xp:
				best_xp = after - 1
	var best_next := 0
	var best_class := -1
	for c in n:
		if bits[c] & mask_a and t.needed(c, cur + 1) > best_next:
			best_next = t.needed(c, cur + 1)
			best_class = c
	if best_next > 0:
		mask_a |= bits[best_class]
		var after := t.needed(best_class, cur + 2)
		if after > 0 and m.experience >= after and after > best_xp:
			best_xp = after - 1
	if best_xp > 0 and cut:
		m.experience = best_xp
	if mask_b & hall_mask == 0:
		return {"error": "WE DON'T TRAIN THAT CLASS HERE"}
	if mask_a & hall_mask == 0:
		return {"error": "NOT ENOUGH EXPERIENCE"}
	var classes: Array[int] = []
	for c in n:
		if m.level_in(c) > 0 and bits[c] & mask_a & hall_mask:
			classes.append(c)
	return {"classes": classes}


static func _capped(m: PartyMember, c: int, level: int) -> bool:
	for cap in cfg().get("caps", []):
		if int(cap[0]) == m.race_id and int(cap[1]) == c and level >= int(cap[3]) and level <= int(cap[4]):
			var score: int = m.stats[0] if int(cap[2]) == 0 else m.stats[1]
			if score >= int(cap[5]) and score <= int(cap[6]):
				return true
	return false


## Trains `classes`: each a level (a drained level paid back each), the class rules again, an earlier ranger's or
## paladin's effect given back, then the hit points when the highest level is above the level at the change: for each
## trained class below its fixed level (class_rules fixed_hp_level_at) the better of two rolls of its dice (one die past
## level 1, first_dice_at's at level 1; hit_die_at's sides) and its dice times the Constitution bonus, else the class's
## fixed gain (fixed_hp) in place of the sum so far; both over the class count, the hit points at least 1, the sums kept
## to a byte as the original's. True when a new magic-user level or a ranger past 8 picks a spell.
static func train(m: PartyMember, t: ClassTables, classes: Array[int], rng: RandomNumberGenerator,
		types: ItemTypes = null) -> bool:
	m.freeze_cache()
	var n := t.classes
	var old_mu := m.level_in(5)
	var count := 0
	for c in n:
		if m.level_in(c) > 0:
			count += 1
			if c in classes:
				m.set_level(c, m.level_in(c) + 1)
				if m.raw[0x74] > 0:
					m.raw[0x75] -= m.raw[0x75] / m.raw[0x74]
					m.raw[0x74] -= 1
	recalc(m, t, types)
	if earlier(m, n):
		for pair in [[4, 105], [3, 8]]:
			if old_level(m, pair[0]) > 0 and not m.affects.any(func(a): return int(a.effect) == int(pair[1])):
				SpecialAffects.add_records(m, PackedByteArray([int(pair[1]), 0, 0, 255, 0, 0, 0, 0, 0]))
	var g := _g(m)
	var at := _hex("level_at_change_at", -1)
	var change: int = g[at] if at >= 0 and at < g.size() else 0
	if m.raw[0x73] > change:
		_roll_hp(m, t, classes, maxi(count, 1), rng)
	return m.level_in(5) > old_mu or m.level_in(4) > 8


static func _table(key: String, c: int, t: ClassTables, default: int) -> int:
	var at := _hex(key, -1)
	if at < 0:
		return default
	var rules := CreationRules.new()
	if not rules.load_ds(t.game_path):
		return default
	return rules.ds_byte(at + c)


## ConHpBonus: the table's bonus, and for a fighter, paladin or ranger class the extra (fighter_con).
static func con_bonus(m: PartyMember, t: ClassTables, c: int) -> int:
	var con: int = m.stats[4]
	var b := int(t.con_hp[clampi(con, 0, t.con_hp.size() - 1)]) if not t.con_hp.is_empty() else 0
	if c in [2, 3, 4]:
		b += PoolImport.range_value(cfg().get("fighter_con", []), con)
	return b


static func _roll_hp(m: PartyMember, t: ClassTables, classes: Array[int], count: int, rng: RandomNumberGenerator) -> void:
	var hp := 0
	var con := 0
	var fixed: Array = cfg().get("fixed_hp", [])
	for c in t.classes:
		if m.level_in(c) <= 0 or not c in classes:
			continue
		if m.level_in(c) < _table("fixed_hp_level_at", c, t, 255):
			var dice := 1 if m.level_in(c) > 1 else _table("first_dice_at", c, t, 1)
			var sides := _table("hit_die_at", c, t, 8)
			var r1 := CurseTraining._roll(dice, sides, rng)
			var r2 := CurseTraining._roll(dice, sides, rng)
			hp = (hp + maxi(r1, r2)) & 0xFF
			con = (con + dice * con_bonus(m, t, c)) & 0xFF
		elif c < fixed.size():
			hp = int(fixed[c])
	hp = maxi(hp / count, 1)
	con = con / count
	m.hp_rolled = (m.hp_rolled + hp) & 0xFF
	var lost := m.hp_max - m.hp
	m.hp_max = (m.hp_max + hp + con) & 0xFF
	m.hp = m.hp_max - lost
	m.raw[0x32] = m.hp_max & 0xFF
	m.raw[0xB1] = m.hp_rolled & 0xFF
