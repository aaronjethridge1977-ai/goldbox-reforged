class_name KrynnTraining
extends RefCounted
## TRAIN CHARACTER by Champions of Krynn's rules (game.json "krynn_training"; main chat 270). Silver Blades' kind of
## training (SilverRules.plan: free, the experience cut to one short of the level after next, the classes ready by their
## next level's experience) but each class's level table is a row chosen by the member: the knight's order (record 0x5C:
## Crown, Sword, Rose), the cleric's god (0x5D: good or neutral), the mage's robe (0x5E: White or Red). The tables come
## from START.EXE's unpacked image (docs/champions-changes.md "The level tables"): ten rows of 99 bytes from exp_at (11
## experience totals for levels 2-12, then 11 x 5 spell slots gained), THAC0 (60 - THAC0) by engine class and level 0-12
## from thac0_at (the best over every class's row), saves (five a level, levels 1-12; the lowest over the classes held) by
## engine class from saves_at.
## DOSBox (lab data/c270/krynn/klab/tr270, the Player's save D with poked experience, TRAIN in Throtl's hall, saved to H):
## a fighter 2 to 3 (9,000 cut to 8,000; base THAC0 40 to 42; saves each 1 lower; rolled HP +7, max +11, CON 18), a good
## cleric 1 to 2 (8,000 cut to 7,499; rolled +8, max +10; first-level slot +1), a White mage 2 to 3 (rolled +3, max +5;
## second-level slot +1; a spell to learn), a mage one experience point short unchanged; chat 269's Crown knight 1 to 2
## (rolled +5, max +9). The cached THAC0 and AC (0x18C, 0x18D) unchanged.

static func cfg() -> Dictionary:
	return GameData.game().get("krynn_training", {})


static func active() -> bool:
	return not cfg().is_empty()


static func _hex(key: String) -> int:
	var v := String(cfg().get(key, ""))
	return v.hex_to_int() if v != "" else -1


static var _image := PackedByteArray()
static var _image_path := ""


static func _img(game_path: String) -> PackedByteArray:
	if _image_path != game_path:
		_image = Exepack.unpack(GameData.read_bytes(game_path.path_join("START.EXE")))
		_image_path = game_path
	return _image


static func _g(m: PartyMember) -> PackedByteArray:
	return m.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray())


## The table row for engine class `c` (class_rows: [class, the game record's byte or "", rows by that byte's value]),
## -1 for a class with none.
static func row(m: PartyMember, c: int) -> int:
	for e in cfg().get("class_rows", []):
		if int(e[0]) != c:
			continue
		var rows: Array = e[2]
		var v := 0
		if String(e[1]) != "":
			var g := _g(m)
			var at := String(e[1]).hex_to_int()
			v = g[at] if at < g.size() else 0
		return int(rows[clampi(v, 0, rows.size() - 1)])
	return -1


## Experience needed for `level` (2-12) on table row `r`; -1 past the table or the class's cap.
static func needed(r: int, level: int, game_path: String) -> int:
	var img := _img(game_path)
	var n := int(cfg().get("exp_levels", 11))
	if r < 0 or level < 2 or level > n + 1:
		return 0 if level <= 1 and r >= 0 else -1
	var p := _hex("exp_at") + r * int(cfg().get("exp_stride", 99)) + (level - 2) * 4
	if p < 0 or p + 4 > img.size():
		return -1
	return img.decode_s32(p)


static func _gain(r: int, level: int, k: int, game_path: String) -> int:
	var img := _img(game_path)
	var n := int(cfg().get("exp_levels", 11))
	var sl := int(cfg().get("slot_levels", 5))
	if r < 0 or level < 2 or level > n + 1:
		return 0
	var p := _hex("exp_at") + r * int(cfg().get("exp_stride", 99)) + n * 4 + (level - 2) * sl + k
	return img[p] if p >= 0 and p < img.size() else 0


## As PartyMember.training_plan (SilverRules.plan's passes with each class's own row): {"error": text} or {"classes": [...]}.
static func plan(m: PartyMember, game_path: String, hall_mask: int, cut := true) -> Dictionary:
	if m.status != PartyMember.STATUS_OKAY:
		return {"error": "WE ONLY TRAIN CONSCIOUS PEOPLE"}
	var bits := ClassTables.CLASS_MASKS
	var mask_a := 0
	var mask_b := 0
	var best_xp := 0
	var cur := 0
	for c in ClassTables.CLASS_COUNT:
		if m.level_in(c) <= 0:
			continue
		mask_b |= bits[c]
		cur = m.level_in(c)
		var need := needed(row(m, c), cur + 1, game_path)
		if need > 0 and need <= m.experience:
			mask_a |= bits[c]
			var after := needed(row(m, c), cur + 2, game_path)
			if after > 0 and m.experience >= after and after > best_xp:
				best_xp = after - 1
	if best_xp > 0 and cut:
		m.experience = best_xp
	if mask_b & hall_mask == 0:
		return {"error": "WE DON'T TRAIN THAT CLASS HERE"}
	if mask_a & hall_mask == 0:
		return {"error": "NOT ENOUGH EXPERIENCE"}
	var classes: Array[int] = []
	for c in ClassTables.CLASS_COUNT:
		if m.level_in(c) > 0 and bits[c] & mask_a & hall_mask:
			classes.append(c)
	return {"classes": classes}


## Trains `classes`: a level each, the highest level, base THAC0 (the best over the classes held) and the saves (each the
## lowest over the classes) from the tables, the spell slots the level gains (cleric_lists / mage_lists: which classes'
## gains go to the cleric's list, 0x11C, and the mage's, 0x12B; the first three in the engine's record too), then the hit
## points: for each trained class the better of two rolls of its die (hit_dice by engine class) and the Constitution
## bonus (con_bonus: [the classes taking fighter_bonus, the table of [lowest CON, bonus] for the rest]), over the classes.
## True when a mage's level picks a spell.
static func train(m: PartyMember, game_path: String, classes: Array[int], rng: RandomNumberGenerator) -> bool:
	m.freeze_cache()
	var img := _img(game_path)
	var count := 0
	var g := _g(m).duplicate()
	var cl_at := _hex("cleric_slots_at")
	var mu_at := _hex("mage_slots_at")
	for c in ClassTables.CLASS_COUNT:
		if m.level_in(c) <= 0:
			continue
		count += 1
		if not c in classes:
			continue
		var lv := m.level_in(c) + 1
		m.set_level(c, lv)
		if m.raw[0x74] > 0:
			m.raw[0x75] -= m.raw[0x75] / m.raw[0x74]
			m.raw[0x74] -= 1
		var at := -1
		if float(c) in cfg().get("cleric_lists", []):
			at = cl_at
		elif float(c) in cfg().get("mage_lists", []):
			at = mu_at
		if at >= 0:
			for k in int(cfg().get("slot_levels", 5)):
				var add := _gain(row(m, c), lv, k, game_path)
				if add == 0 or at + k >= g.size():
					continue
				g[at + k] = (g[at + k] + add) & 0xFF
				if k < 3:
					var e := 0xB2 if at == cl_at else 0xB5
					m.raw[e + k] = (m.raw[e + k] + add) & 0xFF
					(m.spell_slots[0 if at == cl_at else 1] as Array)[k] = m.raw[e + k]
	m.set_meta(PartyMember.GAME_RECORD_META, g)
	m.raise_highest()
	# THAC0 and saves from the tables.
	var th := _hex("thac0_at")
	var th_n := int(cfg().get("thac0_levels", 13))
	var sv := _hex("saves_at")
	var sv_n := int(cfg().get("saves_levels", 12))
	var best := 0
	var saves := PackedInt32Array([255, 255, 255, 255, 255])
	for c in ClassTables.CLASS_COUNT:
		var lv := m.level_in(c)
		# As Silver Blades' RecalcClassStats, every class's row, level 0 for one not held (so 40 is the floor: DOSBox,
		# MOONSHINE, a White mage at level 3 kept 40 where the mage's row gives 39).
		if th >= 0:
			best = maxi(best, img[th + c * th_n + clampi(lv, 0, th_n - 1)])
		if lv <= 0:
			continue
		if sv >= 0:
			var q := sv + (c * sv_n + clampi(lv, 1, sv_n) - 1) * 5
			for k in 5:
				saves[k] = mini(saves[k], img[q + k])
	if best > 0:
		m.base_thac0_60 = best
		m.raw[0x2D] = best
	if saves[0] < 255:
		m.saves = saves
		for k in 5:
			m.raw[0x6D + k] = saves[k]
	# The hit points.
	var dice: Array = cfg().get("hit_dice", [])
	var hp := 0
	var con := 0
	for c in classes:
		var sides := int(dice[c]) if c < dice.size() else 8
		hp += maxi(CurseTraining._roll(1, sides, rng), CurseTraining._roll(1, sides, rng))
		con += con_bonus(m, c)
	count = maxi(count, 1)
	hp = maxi(hp / count, 1)
	con = con / count
	m.hp_rolled = (m.hp_rolled + hp) & 0xFF
	var lost := m.hp_max - m.hp
	m.hp_max = (m.hp_max + hp + con) & 0xFF
	m.hp = m.hp_max - lost
	m.raw[0x32] = m.hp_max & 0xFF
	m.raw[0xB1] = m.hp_rolled & 0xFF
	return 5 in classes


## The Constitution's hit-point bonus for class `c`: con_bonus "fighters" (classes) take "fighter" ([lowest CON, bonus]
## pairs, the last that applies), the rest "other".
static func con_bonus(m: PartyMember, c: int) -> int:
	var cb: Dictionary = cfg().get("con_bonus", {})
	var key := "fighter" if float(c) in cb.get("fighters", []) else "other"
	var b := 0
	for pair in cb.get(key, []):
		if m.stats[4] >= int(pair[0]):
			b = int(pair[1])
	return b
