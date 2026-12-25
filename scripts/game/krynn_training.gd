class_name KrynnTraining
extends RefCounted
## TRAIN CHARACTER by Champions of Krynn's rules (game.json "krynn_training"; main chat 270). Silver Blades' kind of
## training (SilverRules.plan: free, the experience cut to one short of the level after next, the classes ready by their
## next level's experience) but each class's level table is a row chosen by the member: the knight's order (record 0x5C:
## Crown, Sword, Rose), the cleric's god (0x5D: good or neutral), the mage's robe (0x5E: White or Red). The tables come
## from START.EXE's unpacked image (docs/champions-changes.md "The level tables"): ten rows of 99 bytes from exp_at (11
## experience totals for levels 2-12, then 11 x 5 spell slots gained), THAC0 (60 - THAC0) by engine class and level 0-12
## from thac0_at, saves (five a level, levels 1-12) by engine class from saves_at (_thac0_saves, _slots).
## DOSBox (lab data/c270/krynn/klab/tr270, the Player's save D with poked experience, TRAIN in Throtl's hall, saved to H):
## a fighter 2 to 3 (9,000 cut to 8,000; base THAC0 40 to 42; saves each 1 lower; rolled HP +7, max +11, CON 18), a good
## cleric 1 to 2 (8,000 cut to 7,499; rolled +8, max +10; first-level slot +1), a White mage 2 to 3 (rolled +3, max +5;
## second-level slot +1; a spell to learn), a mage one experience point short unchanged; chat 269's Crown knight 1 to 2
## (rolled +5, max +9). The cached THAC0 and AC (0x18C, 0x18D) unchanged. The Player's own training in the original
## (p373 save I before, p374 save F after): a Sword knight 3 to 4 (THAC0 42 to 43, saves kept), two clerics 4 to 5.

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


## Trains `classes`: a level each, the spell slots (_slots), the highest level, base THAC0 and the saves (_thac0_saves),
## then the hit points: for each trained class the better of two rolls of its die (hit_dice by engine class) and the Constitution
## bonus (con_bonus: [the classes taking fighter_bonus, the table of [lowest CON, bonus] for the rest]), over the classes.
## True when a mage's level picks a spell.
static func train(m: PartyMember, game_path: String, classes: Array[int], rng: RandomNumberGenerator) -> bool:
	m.freeze_cache()
	var count := 0
	var old_levels := []
	for c in ClassTables.CLASS_COUNT:
		old_levels.append(m.level_in(c))
		if m.level_in(c) <= 0:
			continue
		count += 1
		if not c in classes:
			continue
		m.set_level(c, m.level_in(c) + 1)
		if m.raw[0x74] > 0:
			m.raw[0x75] -= m.raw[0x75] / m.raw[0x74]
			m.raw[0x74] -= 1
	_slots(m, classes, old_levels, game_path)
	m.raise_highest()
	_thac0_saves(m, old_levels, game_path)
	_thief_skills(m, game_path)
	_class_mask(m, game_path)
	# The hit points.
	var dice: Array = cfg().get("hit_dice", [])
	var hp := 0
	var con := 0
	# Death Knights past a class's name level (name_levels_at: START.EXE's image, DS:0x72A4, by the new level; fixed_hp):
	# a fixed gain and no Constitution bonus, which replaces the classes' sum so far rather than adding to it (GAME.OVR
	# 0x26F27; a -1 leaves the sum). DOSBox lab combat225 (slot E poked in Vingaard's hall): fighter 9 to 10 and 10 to 11
	# +3 each (f/q4, u5), cleric 9 to 10 +2 (w3), mage 11 to 12 +1 (x5), mage 10 to 11 a die and CON (y6).
	var names_at := _hex("name_levels_at")
	var fixed: Array = cfg().get("fixed_hp", [])
	var img := _img(game_path) if names_at >= 0 else PackedByteArray()
	for c in classes:
		if names_at >= 0 and names_at + c < img.size() and m.level_in(c) >= img[names_at + c]:
			if c < fixed.size() and int(fixed[c]) >= 0:
				hp = int(fixed[c])
			continue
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


## The spell slots after training (Silver Blades' rule, worked out from the level): a cleric's list (cleric_slots_at)
## from 1 first-level spell plus each level's gains to the current one, then Wisdom's: 13 and 14 a first-level spell
## each, 15 and 16 a second-level one each while it has any, 17 a third, 18 a fourth (DOSBox: BAND AIDA, WIS 18, a
## good cleric, 3 at level 1, 4 at 2, 4 4 at 4, 5 5 2 at 5: the Player's saves p373 I and p374 F); the first_bonus_rows
## (the neutral gods) one first-level spell more (Research 2: 4 where Wisdom gives 3). A mage's (mage_slots_at) from 1
## first-level spell plus the gains (MOONSHINE: 2 at level 2, 2 1 at 3, 3 2 at 4). Another class of cleric_lists (the
## Sword's and Rose's spells from level 6) adds its trained level's gains to the cleric's list (not seen).
## Death Knights keeps the counts in the member's .WIZ (game.json spells_file slots_at, slots_stride, slot_lists: the
## cleric's list from 0xBC, the magic-user's from 0xD4; Combat 224, DOSBox lab combat224: slot E trained in Vingaard's
## hall and saved to F: BAND AIDA and BOO BEGONE, good clerics, WIS 18, 8 to 9: 5 5 4 3 to 6 6 4 3 1; MOONSHINE and
## LUNA TICK, White mages 7 to 8: 4 3 2 1 to 4 3 3 2), and a cleric's training flags every spell of each level it holds
## slots at as known (cleric_spells: cleric_spell_levels lists of ten ids in START.EXE's unpacked image; the clerics' 9
## flagged 71, 73, 74 and 75, the 5th level's list).
static func _slots(m: PartyMember, classes: Array[int], old_levels: Array, game_path: String) -> void:
	var g := _g(m).duplicate()
	var sf: Dictionary = GameData.game().get("spells_file", {})
	var wiz_on := sf.has("slots_at") and m.has_meta("spells_file")
	var w: PackedByteArray = m.get_meta("spells_file", PackedByteArray()).duplicate() if wiz_on else PackedByteArray()
	var n := int(cfg().get("slot_levels", 5))
	for c in classes:
		var at := -1
		var cleric: bool = float(c) in cfg().get("cleric_lists", [])
		var mage: bool = float(c) in cfg().get("mage_lists", [])
		var in_wiz := wiz_on and (cleric or mage)
		if in_wiz:
			at = String(sf.slots_at).hex_to_int() + int((sf.get("slot_lists", [0, 3]) as Array)[0 if cleric else 1]) \
					* int(sf.get("slots_stride", 8))
		elif cleric:
			at = _hex("cleric_slots_at")
		elif mage:
			at = _hex("mage_slots_at")
		if at < 0 or at + n > (w.size() if in_wiz else g.size()):
			continue
		var r := row(m, c)
		var lv := m.level_in(c)
		var list := []
		for k in n:
			list.append(int(w[at + k] if in_wiz else g[at + k]))
		if c == 0 or not cleric:
			list = [1]
			for k in range(1, n):
				list.append(0)
			for j in range(2, lv + 1):
				for k in n:
					list[k] += _gain(r, j, k, game_path)
			if c == 0:
				var wis: int = m.stats[2]
				if wis > 12: list[0] += 1
				if wis > 13: list[0] += 1
				if wis > 14 and list[1] > 0: list[1] += 1
				if wis > 15 and list[1] > 0: list[1] += 1
				if wis > 16 and list[2] > 0: list[2] += 1
				if wis > 17 and list[3] > 0: list[3] += 1
				if float(r) in cfg().get("first_bonus_rows", []):
					list[0] += 1
		else:
			for k in n:
				list[k] += _gain(r, lv, k, game_path)
		for k in n:
			if in_wiz:
				w[at + k] = int(list[k]) & 0xFF
			else:
				g[at + k] = int(list[k]) & 0xFF
		var e := 0xB2 if cleric else 0xB5
		for k in 3:
			m.raw[e + k] = int(list[k]) & 0xFF
			(m.spell_slots[0 if cleric else 1] as Array)[k] = m.raw[e + k]
		if cleric:
			_learn_cleric_lists(m, list, game_path)
	m.set_meta(PartyMember.GAME_RECORD_META, g)
	if wiz_on:
		m.set_meta("spells_file", w)


## The cleric's spells of every level it holds a slot at, flagged known (cleric_spells; Death Knights only).
static func _learn_cleric_lists(m: PartyMember, list: Array, game_path: String) -> void:
	var base := _hex("cleric_spells")
	if base < 0:
		return
	var img := _img(game_path)
	var levels := mini(int(cfg().get("cleric_spell_levels", 8)), list.size())
	for lv in levels:
		if int(list[lv]) <= 0:
			continue
		for k in 10:
			var p := base + lv * 10 + k
			if p >= img.size() or img[p] == 0:
				break
			m.learn_spell(img[p])


## Base THAC0 from thac0_at: the best over every class's row, level 0 for one not held (as Silver Blades'
## RecalcClassStats; so 40 is a floor: DOSBox, MOONSHINE, a White mage at level 3, kept 40 where the mage's row gives
## 39). The saves: the record's own moved by what the rows' lowest over the classes held changes from the old levels to
## the new (saves_at, 12 levels a class); saves_fixed classes (the knight) move none: DOSBox, SIR LOIN and STRANGBOURN
## hold 11 10 10 14 11 at knight levels 1 to 4 (not the table's eighth class's rows), and a fighter 2 to 3 goes 14 15 16
## 17 17 to 13 14 15 16 16 as the fighter's rows; a member's own offsets (KILDIRF, a kender thief: poison 16 where the
## row says 13) kept.
## `fixed` false: the saves_fixed classes move too (Death Knights' KNIGHT CHANGE ORDER's lost level, Combat 225: DOSBox lab
## combat225 f/h02, SIR LOIN 7 to 6 goes 10 11 12 12 13 to 11 12 13 13 14, the knight's rows; scripts/ui/knight_order.gd).
static func _thac0_saves(m: PartyMember, old_levels: Array, game_path: String, fixed := true) -> void:
	var img := _img(game_path)
	var th := _hex("thac0_at")
	var th_n := int(cfg().get("thac0_levels", 13))
	var best := 0
	for c in ClassTables.CLASS_COUNT:
		if th >= 0:
			best = maxi(best, img[th + c * th_n + clampi(m.level_in(c), 0, th_n - 1)])
	# Death Knights' recompute (GAME.OVR 0x36602; DOSBox lab combat226): the THAC0 one better for a god's cleric
	# (thac0_plus: [god, [races] or none]: god 3; god 6 and a dwarf), seen with BAND AIDA poked god 3, cleric 9 to 10:
	# 47 where the row gives 46 (f/u0); and the attacks (attack_levels: [classes, [above level, half attacks]...]):
	# fighter, paladin and knight above 6 three, above 12 four, ranger above 7 three, raised only (AXEL GREASE poked
	# 12, trained to 13: 0x57 4, f/r0).
	var g := _g(m)
	for plus in cfg().get("thac0_plus", []):
		var gb := _hex("god_byte")
		var rb := _hex("race_byte")
		if best > 0 and gb >= 0 and gb < g.size() and int(g[gb]) == int(plus[0]) \
				and ((plus as Array).size() < 2 or (rb >= 0 and rb < g.size() and float(g[rb]) in plus[1])):
			best += 1
			break
	if best > 0:
		m.base_thac0_60 = best
		m.raw[0x2D] = best
	for rule in cfg().get("attack_levels", []):
		for c in rule[0]:
			for pair in rule[1]:
				if m.level_in(int(c)) > int(pair[0]) and int(pair[1]) > m.half_attacks:
					m.half_attacks = int(pair[1])
					m.raw[0xA1] = m.half_attacks
	var sv := _hex("saves_at")
	if sv < 0:
		return
	var sv_n := int(cfg().get("saves_levels", 12))
	var lowest := func(levels: Array) -> PackedInt32Array:
		var s := PackedInt32Array([255, 255, 255, 255, 255])
		for c in ClassTables.CLASS_COUNT:
			if int(levels[c]) <= 0 or (fixed and float(c) in cfg().get("saves_fixed", [])):
				continue
			var q := sv + (c * sv_n + clampi(int(levels[c]), 1, sv_n) - 1) * 5
			for k in 5:
				s[k] = mini(s[k], img[q + k])
		return s
	var now := []
	for c in ClassTables.CLASS_COUNT:
		now.append(m.level_in(c))
	var a: PackedInt32Array = lowest.call(old_levels)
	var b: PackedInt32Array = lowest.call(now)
	if a[0] == 255 or b[0] == 255:
		return
	var saves := m.saves.duplicate() if m.saves.size() == 5 else PackedInt32Array([m.raw[0x6D], m.raw[0x6E], m.raw[0x6F], m.raw[0x70], m.raw[0x71]])
	for k in 5:
		saves[k] = clampi(saves[k] + b[k] - a[k], 0, 255)
		m.raw[0x6D + k] = saves[k]
	m.saves = saves


## Death Knights' thief skills after training (GAME.OVR 0x36C31, called from the recompute 0x36602 only while the
## thief level, the game record's 0x4B, is above 0): each of the eight is worked out whole, the race's row (thief_race_at,
## 8 a race by the record's 0x20) plus the thief level's (thief_level_at, 8 a level), and the first five DEX's too
## (thief_dex_at, 5 a point by the record's 0x17); each table's row starts one byte in. DOSBox lab combat227 (slot E in
## Vingaard's hall, poked): AXEL GREASE, human, DEX 18, thief 4 to 5 with fighter 8 to 9: 60 57 45 50 41 20 90 25
## (recAXEL1.bin); BAND AIDA, race 1, DEX 19, thief 8 to 9 with cleric 8 to 9: 90 77 70 87 78 35 98 45 (recBAND1.bin).
static func _thief_skills(m: PartyMember, game_path: String) -> void:
	var ra := _hex("thief_race_at")
	var la := _hex("thief_level_at")
	var da := _hex("thief_dex_at")
	var g := _g(m)
	if ra < 0 or la < 0 or da < 0 or g.size() <= 0x4B or m.level_in(6) <= 0 or m.raw.size() < 0x77 + 8:
		return
	var img := _img(game_path)
	var race := int(g[_hex("race_byte")])
	var dex := int(g[0x17])
	for k in 8:
		var v := int(img[ra + race * 8 + k + 1]) + int(img[la + m.level_in(6) * 8 + k + 1])
		if k < 5:
			v += int(img[da + dex * 5 + k + 1])
		m.raw[0x77 + k] = v & 0xFF


## Death Knights' class mask after training (GAME.OVR 0x36705, the recompute's next step): the record's 0x6B is the sum
## of class_bits_at (DS:0x728A by class: cleric 2, the second 32, fighter 8, paladin 64, ranger 128, mage 1, thief 4,
## knight 16)
## over the classes held, then every readied item no class held may use (ITEMS' class flags) and not cursed is unreadied.
## DOSBox lab combat227: AXEL GREASE with a poked thief level, 8 to 12 (recAXEL1.bin); BAND AIDA 2 to 6 (recBAND1.bin).
static func _class_mask(m: PartyMember, game_path: String) -> void:
	var at := _hex("class_bits_at")
	if at < 0:
		return
	var img := _img(game_path)
	var mask := 0
	for c in ClassTables.CLASS_COUNT:
		if m.level_in(c) > 0:
			mask += int(img[at + c])
	m.class_flags = mask
	m.raw[0xB0] = mask & 0xFF
	var types := ItemTypes.load_file(game_path)
	if types == null:
		return
	for it in m.items:
		if it.readied and not it.cursed and (types.class_flags(it.type) & mask) == 0:
			it.readied = false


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


## The spells a mage may pick after TRAIN (SPELLS TO CHOOSE; main chat 271): the robe's list (the record's robe_byte,
## 1 White, 2 Red; robe_spells: robe_levels levels of robe_level_size spell ids in START.EXE's unpacked image, 0 ends a
## level) at each level the mage holds a slot at, in the list's order, less the spells known. DOSBox (lab klab tr270,
## MOONSHINE, a White mage trained to 3): 1ST LEVEL CHARM PERSON, FRIENDS, PROTECTION FROM EVIL, SHIELD; 2ND LEVEL
## DETECT INVISIBILITY, STINKING CLOUD, RAY OF ENFEEBLEMENT (the list's order: 29 34 33).
static func learnable(m: PartyMember, table: SpellTable) -> Array[int]:
	var out: Array[int] = []
	var g := _g(m)
	var rb := _hex("robe_byte")
	var lists: Dictionary = cfg().get("robe_spells", {})
	var robe := str(g[rb]) if rb >= 0 and rb < g.size() else ""
	if not lists.has(robe):
		return out
	var img := _img(_image_path if _image_path != "" else SpellTable._shared_path)
	var base := String(lists[robe]).hex_to_int()
	var size := int(cfg().get("robe_level_size", 10))
	for lv in range(1, mini(int(cfg().get("robe_levels", 4)), m.top_level()) + 1):
		if m.slots(1, lv) <= 0:
			continue
		for k in size:
			var p := base + (lv - 1) * size + k
			if p >= img.size() or img[p] == 0:
				break
			var id: int = img[p]
			if table.valid(id) and not m.knows(id):
				out.append(id)
	return out
