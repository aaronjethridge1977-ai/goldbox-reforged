class_name CurseTraining
extends RefCounted
## TRAIN CHARACTER by Curse's rules (main chat 186; content/<game>/game.json "training" rules "curse"). From Talonius'
## Curse rebuild (chargen.pas TrainingMenu, RollFirstLevelHp, ConHpBonus; classcal.pas RecalcClassStats and the recalcs
## it calls, EarlierClassActive; read only, nothing copied) and DOSBox (Tilverton's hall, lab data/c186/tr: a changed
## fighter 9 with an old paladin 9 to fighter 10, a paladin 5 to 6, a fighter 4 / thief 5 with both next levels in
## reach; every record byte the original wrote matched).
##
## The plan: a class at its race's cap (training caps) trains no more; each class whose next level the experience
## reaches is ready, and the experience drops to "the level after next's, less 1" where it reaches that too. Then one
## class only trains a visit: the one whose next level costs most, the cost read at the LAST class's level for every
## class (the original's loop reuses that variable: a fighter 4 / thief 5 with both ready trains fighter, whose sixth
## level, 35,001, beats the thief's 20,001), and the experience drops again by that class's level after next (read the
## same way).
## The training: each ready class's level rises (a drained level paid back each); the class values worked out again
## (recalc); hit points only while the highest level is above the level at the change (0 for a character never
## changed; an imported one keeps Pool's highest level there): each trained class below its Constitution cap keeps the
## better of two rolls of its dice (one die past level 1), a class at its cap takes its fixed gain in place of the sum;
## the sum over the class count to the rolled HP (at least 1), and with the Constitution bonus to the maximum (at least
## 1), the damage kept.
## Earlier class (a human after HUMAN CHANGE CLASSES; game record old levels, level at the change): it counts again once
## the current class's level passes the level at the change: its THAC0 and third half-attack, its spell slots (its old
## level in place of the current one), its thief levels added; the item mask takes the old class back once the old
## level is below the highest. Saves never take the old class (the original's pass looks at one class only).


static func cfg() -> Dictionary:
	return GameData.game().get("training", {})


static func active() -> bool:
	return String(cfg().get("rules", "")) == "curse"


static func _cc_hex(key: String, default: int) -> int:
	# A game with its own class rules names its record's offsets there (Silver Blades, main chat 255).
	var v = GameData.game().get("class_rules", {}).get(key, GameData.game().get("class_change", {}).get(key, ""))
	return String(v).hex_to_int() if String(v) != "" else default


## The game record (the character's own bytes past the engine's), or [] when it has none.
static func _g(m: PartyMember) -> PackedByteArray:
	return m.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray())


static func old_level(m: PartyMember, c: int) -> int:
	var g := _g(m)
	var at := _cc_hex("old_levels_at", 0x111) + c
	return g[at] if at < g.size() else 0


static func level_at_change(m: PartyMember) -> int:
	var g := _g(m)
	var at := _cc_hex("level_at_change_at", 0xE6)
	return g[at] if at < g.size() else 0


## The rebuild's CurrentDualClassLevel: a human's first class held's level (0 for the other races).
static func dual_level(m: PartyMember) -> int:
	if m.race_id != 7:
		return 0
	for c in 7:
		if m.level_in(c) > 0:
			return m.level_in(c)
	return m.level_in(7)


## EarlierClassActive: 1 once the current class's level passes the level at the change.
static func earlier(m: PartyMember) -> int:
	return 1 if dual_level(m) > level_at_change(m) else 0


## RecalcClericSlots with its rebuild (MODIFY's KEEP; main chat 205): the spell slots worked out again from the levels
## and Wisdom, in the game record and the engine's.
static func recalc_slots(m: PartyMember, t: ClassTables, spells: SpellTable) -> void:
	var g := _g(m).duplicate()
	_slots(m, t, spells, g, earlier(m))
	if not g.is_empty():
		m.set_meta(PartyMember.GAME_RECORD_META, g)


static func _capped(m: PartyMember, c: int, level: int) -> bool:
	for cap in cfg().get("caps", []):
		if int(cap[0]) == m.race_id and int(cap[1]) == c and int(cap[3]) == level:
			var score: int = m.stats[0] if int(cap[2]) == 0 else m.stats[1]
			if score >= int(cap[4]) and score <= int(cap[5]):
				return true
	return false


static func _thr(t: ClassTables, c: int, level: int) -> int:
	return t.needed(c, level) if level <= 12 else -1


## The session right after the win (Talonius' Curse eclvm.pas EclProgram 8 sets victoryStart, gameinit.pas clears it at
## every load and new game; read only): TRAIN asks no fee and takes none. Set by main's Curse ending, cleared by main at
## a load or a new game.
static var victory_start := false


## As PartyMember.training_plan: {"error": text} or {"classes": [...]}; the experience lowered at once (`cut` false: kept;
## `free`: no fee's test; the Conveniences, main chat 201).
static func plan(m: PartyMember, t: ClassTables, hall_mask: int, cut := true, free := false) -> Dictionary:
	if m.status != PartyMember.STATUS_OKAY:
		return {"error": "WE ONLY TRAIN CONSCIOUS PEOPLE"}
	if (m.wealth_copper() + 100) / PartyMember.COIN_VALUE[3] < 1000 and not victory_start and not free:
		return {"error": "TRAINING COSTS 1000 GP."}
	var bits := ClassTables.CLASS_MASKS
	var mask_a := 0
	var mask_b := 0
	var best_xp := 0
	var cur := 0
	for c in 8:
		if m.level_in(c) <= 0:
			continue
		mask_b |= bits[c]
		cur = m.level_in(c)
		if _capped(m, c, cur):
			continue
		var need := _thr(t, c, cur + 1)
		if need > 0 and need <= m.experience:
			mask_a |= bits[c]
			var after := _thr(t, c, cur + 2)
			if after > 0 and m.experience >= after and after > best_xp:
				best_xp = after - 1
	var best_next := 0
	var best_class := -1
	for c in 8:
		if bits[c] & mask_a and _thr(t, c, cur + 1) > best_next:
			best_next = _thr(t, c, cur + 1)
			best_class = c
	if best_next > 0:
		mask_a = bits[best_class]
		var after := _thr(t, best_class, cur + 2)
		if after > 0 and m.experience >= after and after > best_xp:
			best_xp = after - 1
	if best_xp > 0 and cut:
		m.experience = best_xp
	if mask_b & hall_mask == 0:
		return {"error": "WE DON'T TRAIN THAT CLASS HERE"}
	if mask_a & hall_mask == 0:
		return {"error": "NOT ENOUGH EXPERIENCE"}
	var classes: Array[int] = []
	for c in 8:
		if m.level_in(c) > 0 and bits[c] & mask_a & hall_mask:
			classes.append(c)
	return {"classes": classes}


## The free training at creation (TrainingMenu with autoTraining; main chat 187): every class not at its race's cap
## whose next level the experience reaches trains at once, the experience kept; [] when none (the creation stops).
static func auto_classes(m: PartyMember, t: ClassTables) -> Array[int]:
	var out: Array[int] = []
	if m.status != PartyMember.STATUS_OKAY:
		return out
	for c in 8:
		var cur := m.level_in(c)
		if cur <= 0 or _capped(m, c, cur):
			continue
		var need := _thr(t, c, cur + 1)
		if need > 0 and need <= m.experience:
			out.append(c)
	return out


## The attack level (charhlp.pas RecalcStats; record +0xDD, the engine's 0x6B): the fighter level plus an active
## earlier fighter class's, 1 for a member with neither.
static func attack_level(m: PartyMember) -> int:
	var act := earlier(m)
	if m.level_in(2) > 0 or (old_level(m, 2) > 0 and act):
		return m.level_in(2) + act * old_level(m, 2)
	return 1


## As PartyMember.train (the fee, the levels, the recalc, the hit points); true when a new magic-user level asks for a
## spell. `types` unreadies what the new item mask refuses. `fee` false: the creation's free training.
static func train(m: PartyMember, t: ClassTables, spells: SpellTable, classes: Array[int], rng: RandomNumberGenerator,
		game_path: String, types: ItemTypes = null, fee := true) -> bool:
	m.freeze_cache()
	if fee and not victory_start:
		m.pay_training(1000)
	var old_mu := m.level_in(5)
	var count := 0
	for c in 8:
		if m.level_in(c) > 0:
			count += 1
			if c in classes:
				m.set_level(c, m.level_in(c) + 1)
				if m.raw[0x74] > 0:
					m.raw[0x75] -= m.raw[0x75] / m.raw[0x74]
					m.raw[0x74] -= 1
	recalc(m, t, spells, game_path, types)
	if m.raw[0x73] > level_at_change(m):
		var total := 0
		for c in 8:
			if m.level_in(c) <= 0 or not (ClassTables.CLASS_MASKS[c] & _mask_of(classes)):
				continue
			if m.level_in(c) < int(t.con_caps[c]):
				var n: int = 1 if m.level_in(c) > 1 else int(t.first_dice[c])
				var r1 := _roll(n, int(t.hit_die[c]), rng)
				var r2 := _roll(n, int(t.hit_die[c]), rng)
				total += maxi(r1, r2)
			else:
				var fixed := int(cfg().get("fixed_hp", [])[c]) if c < cfg().get("fixed_hp", []).size() else -1
				if fixed >= 0:
					total = fixed
		count = maxi(count, 1)
		m.hp_rolled += maxi(total / count, 1)
		var gain := maxi((total + con_bonus(m, t)) / count, 1)
		var lost := m.hp_max - m.hp
		m.hp_max += gain
		m.hp = m.hp_max - lost
		m.raw[0x32] = m.hp_max & 0xFF
		m.raw[0xB1] = m.hp_rolled & 0xFF
	# A new magic-user level, or any ranger level past 8, picks a spell (DOSBox, check 691: MARK at ranger 9 chose
	# SLEEP from the 1st-level list, the list's last lit, as a magic-user's).
	return m.level_in(5) > old_mu or m.level_in(4) > 8


static func _mask_of(classes: Array[int]) -> int:
	var k := 0
	for c in classes:
		k |= ClassTables.CLASS_MASKS[c]
	return k


static func _roll(n: int, die: int, rng: RandomNumberGenerator) -> int:
	var r := 0
	for k in n:
		r += (TpDice.random(die, "training HP") + 1) if TpDice.on else rng.randi_range(1, die)
	return r


## ConHpBonus: each class held below its cap adds the table's bonus, and a member whose class byte is a fighter,
## paladin or ranger the extra (fighter_con); a first-level ranger doubles the running sum.
static func con_bonus(m: PartyMember, t: ClassTables) -> int:
	var con: int = m.stats[4]
	var bonus := 0
	for c in 8:
		if m.level_in(c) > 0 and m.level_in(c) < int(t.con_caps[c]):
			bonus += int(t.con_hp[clampi(con, 0, t.con_hp.size() - 1)])
			if m.class_id in [2, 3, 4]:
				bonus += PoolImport.range_value(cfg().get("fighter_con", []), con)
			if c == 4 and m.level_in(c) == 1:
				bonus *= 2
	return bonus


## RecalcClassStats with its spell slots, saves, thief skills and item mask.
static func recalc(m: PartyMember, t: ClassTables, spells: SpellTable, game_path: String, types: ItemTypes = null) -> void:
	if SilverRules.active():
		SilverRules.recalc(m, t, types)
		return
	var g := _g(m).duplicate()
	var act := earlier(m)
	var best := 0
	for c in 8:
		var lv := m.level_in(c)
		best = maxi(best, t.thac0_at(c, lv))
		if m.raw[0x73] < lv:
			m.raw[0x73] = lv
		if (c in [2, 3] and lv > 6) or (c == 4 and lv > 7):
			m.half_attacks = 3
	if act:
		for c in 8:
			var lv := old_level(m, c)
			if (c in [2, 3] and lv > 6) or (c == 4 and lv > 7):
				m.half_attacks = 3
			best = maxi(best, t.thac0_at(c, lv))
	m.base_thac0_60 = best
	m.raw[0x2D] = best
	m.raw[0xA1] = m.half_attacks
	_slots(m, t, spells, g, act)
	_saves(m, t)
	if m.level_in(6) > 0 or (act and old_level(m, 6) > 0):
		_thief(m, act, game_path)
	var mask := 0
	for c in 8:
		var o := old_level(m, c)
		if m.level_in(c) > 0 or (o > 0 and o < m.raw[0x73]):
			mask += _class_flag(c, game_path)
	m.class_flags = mask
	m.raw[0xB0] = mask
	if types != null:
		for it in m.items:
			if it.readied and not it.cursed and (types.class_flags(it.type) & mask) == 0:
				it.readied = false
	if not g.is_empty():
		m.set_meta(PartyMember.GAME_RECORD_META, g)


static var _flags := PackedByteArray()
static var _flags_path := ""


## The class's item-mask bit from START.EXE (start_exe creation class_flags), read once a game; 0 when not found.
static func _class_flag(c: int, game_path: String) -> int:
	if _flags_path != game_path:
		_flags = PackedByteArray()
		_flags_path = game_path
		var rules := CreationRules.new()
		var at := GameData.ds_offset("creation", "class_flags")
		if at >= 0 and rules.load_ds(game_path):
			for k in 8:
				_flags.append(rules.ds_byte(at + k))
	return _flags[c] if c < _flags.size() else 0


## RecalcSpellSlots (five spell levels: cleric, druid, magic-user lists in the game record) and the spells a cleric or
## paladin knows.
static func _slots(m: PartyMember, t: ClassTables, spells: SpellTable, g: PackedByteArray, act: int) -> void:
	var cl := [0, 0, 0, 0, 0]
	var dr := [0, 0, 0, 0, 0]
	var mu := [0, 0, 0, 0, 0]
	var know_cleric := false
	var know_paladin := false
	var know_druid := false
	for c in 8:
		var lv := old_level(m, c) if act and old_level(m, c) != 0 else m.level_in(c)
		if lv <= 0:
			continue
		match c:
			0:
				cl[0] += 1
				for j in range(2, lv + 1):
					for k in 5:
						cl[k] += _gain(t, 0, j, k)
				var eff := m.level_in(0) + old_level(m, 0) * act
				if eff > 0:
					var wis: int = m.stats[2]
					if wis > 12 and cl[0] > 0: cl[0] += 1
					if wis > 13 and cl[0] > 0: cl[0] += 1
					if wis > 14 and cl[1] > 0: cl[1] += 1
					if wis > 15 and cl[1] > 0: cl[1] += 1
					if wis > 16 and cl[2] > 0: cl[2] += 1
					if wis > 17 and cl[3] > 0: cl[3] += 1
				know_cleric = true
			3:
				if lv > 8:
					for j in range(9, lv + 1):
						for k in 5:
							cl[k] += _gain(t, 3, j, k)
					know_paladin = true
			4:
				if lv > 7:
					for j in range(8, lv + 1):
						for k in 3:
							dr[k] += _gain(t, 4, j, k)
						for k in range(3, 5):
							mu[k - 3] += _gain(t, 4, j, k)
					know_druid = true
			5:
				mu[0] += 1
				for j in range(2, lv + 1):
					for k in 5:
						mu[k] += _gain(t, 5, j, k)
	for it in m.items:
		if it.readied and it.raw.size() > 62 and it.raw[62] == 0x81:
			for k in 3:
				mu[k] += mu[k]
	if spells != null and (know_cleric or know_paladin):
		# A cleric knows every cleric spell of a level it has slots for but Animate Dead (no_cleric_spell); a paladin
		# past 8 every one.
		var skip := int(cfg().get("no_cleric_spell", 0))
		for id in range(1, SpellTable.named_count() + 1):
			var lvl := spells.level(id)
			if spells.spell_class(id) == SpellTable.CLERIC and lvl >= 1 and lvl <= 5 and cl[lvl - 1] > 0 \
					and (know_paladin or id != skip):
				_know(m, g, id)
	if spells != null and know_druid:
		# A ranger past 7 knows every druid spell (DOSBox, check 691: MARK at ranger 9 knew 77-80).
		for id in range(1, SpellTable.named_count() + 1):
			if spells.spell_class(id) == SpellTable.DRUID:
				_know(m, g, id)
	var at := _cc_hex("spell_slots_at", 0x12D)
	if at + 15 <= g.size():
		for k in 5:
			g[at + k] = cl[k]
			g[at + 5 + k] = dr[k]
			g[at + 10 + k] = mu[k]
	m.spell_slots = [cl.slice(0, 3), mu.slice(0, 3)]
	for k in 3:
		m.raw[0xB2 + k] = cl[k]
		m.raw[0xB5 + k] = mu[k]


static func _gain(t: ClassTables, c: int, level: int, k: int) -> int:
	if c >= t.slot_gain.size() or level >= (t.slot_gain[c] as Array).size():
		return 0
	var row: Array = t.slot_gain[c][level]
	return int(row[k]) if k < row.size() else 0


static func _know(m: PartyMember, g: PackedByteArray, id: int) -> void:
	if id - 1 < m.spell_book.size():
		m.spell_book[id - 1] = 1
	var at := 0x79 + id - 1     # the game record's known spells (record.json "spells known")
	if at < g.size() and at < 0x79 + 100:
		g[at] = 1


## RecalcSaves: the best table value over the classes held; save 0 takes the Constitution changes (a dwarf, a halfling
## or a member with a readied 0x86 item: original-bugs C4, added with the switch on, subtracted off; Constitution 19+).
static func _saves(m: PartyMember, t: ClassTables) -> void:
	var s := PackedInt32Array([20, 20, 20, 20, 20])
	for c in 8:
		if m.level_in(c) > 0:
			var row := t.saves_at(c, m.level_in(c))
			for k in 5:
				s[k] = mini(s[k], row[k])
	var lt := PoolImport.load_time_rules()
	var con: int = m.stats[4]
	var item6 := false
	for it in m.items:
		if it.readied and it.raw.size() > 62 and it.raw[62] == 0x86:
			item6 = true
	if float(m.race_id) in lt.get("con_save_races", []) or item6:     # JSON numbers are floats
		var v := PoolImport.range_value(lt.get("con_save_change", []), con)
		s[0] += v if OriginalBugs.on() else -v
	s[0] += PoolImport.range_value(lt.get("con_save_high", []), con)
	s[0] = maxi(s[0], 0)
	m.saves = s
	for k in 5:
		m.raw[0x6D + k] = s[k]


## RecalcThiefSkills, with the skill items (main chat 187): the first readied item whose special is 0x82 or 0x8B (the
## search stops there; other readied specials past 0x80 pass): 0x82 lifts a thief below level 4 to level 4's table, else
## adds 10 to every skill; 0x8B reads the first skill at level 5 at least and the second at level 7 at least, and the
## value the rest add (thief_unset without the item) becomes 0 where the floor lifted the level, else 5, the second
## skill's carried to the six after it.
static func _thief(m: PartyMember, act: int, game_path: String, unset := -1) -> void:
	var rules := CreationRules.new()
	if not rules.load_ds(game_path):
		return
	var cc: Dictionary = GameData.game().get("class_change", {})
	var ts := _cc_hex("thief_at", -1)
	var tl := int(cc.get("thief_levels", 12))
	var extra := int(cc.get("thief_unset", 0)) if unset < 0 else unset     # unset: the caller's leftover (Combat 107: READY's 14)
	var floor_item := false
	var bonus_item := false
	for it in m.items:
		if floor_item or bonus_item:
			break
		if it.readied and it.raw.size() > 62 and it.raw[62] > 0x80:
			floor_item = (it.raw[62] & 0x7F) == 11
			bonus_item = (it.raw[62] & 0x7F) == 2
	var lvl := clampi(m.level_in(6) + old_level(m, 6) * act, 0, tl)
	if lvl < 4 and bonus_item:
		lvl = 4
		bonus_item = false
	var race: int = m.raw[0x2E]
	var dex := clampi(m.stats[3], 9, 18)
	for k in 8:
		var at_lvl := lvl
		if floor_item and k < 2:
			var least := 5 if k == 0 else 7
			if at_lvl < least:
				at_lvl = least
				extra = 0
			else:
				extra = 5
		var b := rules.ds_byte(ts + (clampi(at_lvl, 1, tl) - 1) * 8 + k)
		var ra := rules.ds_byte(ts + tl * 8 + (clampi(race, 1, 7) - 1) * 8 + k)
		ra = ra - 256 if ra > 127 else ra
		var v := 0
		if not (ra < 0 and b < absi(ra) + extra):
			v = b + ra + extra
			if k < 5:
				var d := rules.ds_byte(ts + tl * 8 + 56 + (dex - 9) * 5 + k)
				v += d - 256 if d > 127 else d
		if bonus_item:
			v += 10
		m.raw[0x77 + k] = v & 0xFF
