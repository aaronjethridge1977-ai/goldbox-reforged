class_name ClassTables
extends RefCounted
## Pool of Radiance's own class tables, read from START.EXE (EXEPACK-compressed). Classes
## in the record's order: 0 cleric, 1 druid, 2 fighter, 3 paladin, 4 ranger, 5 magic-user,
## 6 thief, 7 monk.
##
## - One 56-byte block per class, starting with the cleric's (found by its 1,501 and 3,001):
##   eight 32-bit experience totals needed for levels 2..9 (-1 where the class stops: the
##   level caps are cleric 6, fighter 8, magic-user 6, thief 9; druids, paladins, rangers
##   and monks can't advance), then the spells per day for levels 2..6 as five rows of
##   three (spell levels 1-3), then padding. A first-level caster has one first-level spell.
## - THAC0 (as 60 - THAC0) by class and level 0..10, found by the cleric's row.
## - Saving throws by class and level 1..9: five values each (poison, petrification,
##   rod/staff/wand, breath, spell), found by the cleric's first rows.
## - Hit dice by class (d8 d8 d10 d10 d8 d4 d6 d4) and how many are rolled at first level.
## - Thief skills (pick pockets, open locks, find/remove traps, move silently, hide in
##   shadows, hear noise, climb walls, read languages) for levels 1..9, then adjustments by
##   race (dwarf, elf, gnome, half-elf, halfling, half-orc, human) and, for the first five,
##   by dexterity 9..18. These are the game's own values (two dexterity entries differ from
##   the printed AD&D table: dexterity 10 pick pockets -19, dexterity 16 open locks -5).
## Checked against the shipped characters: every first-level save and THAC0 matches the
## record's cached values, and Brother Sean's three first-level spells are 1 plus wisdom.

const CLASS_COUNT := 8
const CLASS_NAMES := ["CLERIC", "DRUID", "FIGHTER", "PALADIN", "RANGER", "MAGIC-USER", "THIEF", "MONK"]
## The class bits the training halls use (written to 0x6DA8 by their scripts) and items
## check: cleric 2, druid 2, fighter 8, paladin 16, ranger 32, magic-user 1, thief 4, monk 4.
const CLASS_MASKS := [2, 2, 8, 16, 32, 1, 4, 4]

var exp_needed := []     # [class][level] experience needed for that level (-1: can't); index 0, 1 = 0
var slots := []          # [class][level] -> [l1, l2, l3] spells per day (before wisdom)
var thac0_60 := []       # [class][level 0..10]
var saves := []          # [class][level 1..9] -> PackedInt32Array of 5
var hit_die := [8, 8, 10, 10, 8, 4, 6, 4]
var first_dice := [1, 1, 1, 1, 2, 1, 1, 2]
var thief := []          # [level 1..9] -> 8 skills
var thief_race := []     # [race 1..7] -> 8 adjustments
var thief_dex := []      # [dexterity 9..18] -> 5 adjustments
var ok := false
## Curse's wider tables (main chat 186; content/curse/game.json "training", start_exe creation experience; read by
## CurseTraining only, so `ok` stays as it was for the rest): exp_needed for levels 2-12, thac0_60 for levels 0-12,
## saves for levels 1-12, and these.
var wide := false
var game_path := ""      # the game the tables came from
var slot_gain := []      # [class][level 2..12] -> the five spell levels' slots gained at that level (index 0, 1 empty)
var con_caps := []       # [class] the level at which the Constitution bonus and hit dice stop
var con_hp := []         # [constitution 0..25] the Constitution hit-point bonus (3..25 from the table)
## A game whose class tables have their own shapes (game.json "class_rules"; Silver Blades: 7 classes, levels to 18,
## seven spell levels; main chat 255): the class count and the item mask's bit by class, read with the tables.
var classes := CLASS_COUNT
var class_flags := []

static var _shared: ClassTables = null
static var _shared_path := ""


static func shared(game_path: String) -> ClassTables:
	if _shared == null or _shared_path != game_path:
		_shared = ClassTables.load_from(game_path)
		_shared_path = game_path
	return _shared


## The game folder the shared tables were last read from ("" before any).
static func shared_path() -> String:
	return _shared_path


static func load_from(game_path: String) -> ClassTables:
	var t := ClassTables.new()
	t.game_path = game_path
	var image := Exepack.unpack(GameData.read_bytes(game_path.path_join("START.EXE")))
	if image.is_empty():
		return t
	var sig := PackedByteArray()
	sig.resize(8)
	sig.encode_s32(0, 1501)
	sig.encode_s32(4, 3001)
	var base := ItemNames._find(image, sig)
	var th := ItemNames._find(image, PackedByteArray([40, 40, 40, 40, 42, 42, 42, 44, 44, 44, 46, 40]))
	var sv := ItemNames._find(image, PackedByteArray([10, 13, 14, 16, 15, 10, 13, 14, 16, 15]))
	var dice := ItemNames._find(image, PackedByteArray([1, 1, 1, 1, 2, 1, 1, 2, 8, 8, 10, 10, 8, 4, 6, 4]))
	# The thief tables first: found by their own bytes, so a game whose other tables aren't found yet (Curse) has them.
	var ts := ItemNames._find(image, PackedByteArray([30, 25, 20, 15, 10, 10, 85, 0, 35, 29]))
	if ts >= 0:
		var sb := func(b: int) -> int: return b - 256 if b > 127 else b
		# The levels the base table holds (Pool 9, Curse 12: content/<game>/game.json start_exe thief_levels; main chat 183,
		# Curse's START.EXE read in the lab), then the races' rows and the dexterity rows.
		var tl := int(GameData.game().get("start_exe", {}).get("thief_levels", 9))
		for lvl in tl:
			t.thief.append(Array(image.slice(ts + lvl * 8, ts + lvl * 8 + 8)))
		for r in 7:
			var row := []
			for k in 8:
				row.append(sb.call(image[ts + tl * 8 + r * 8 + k]))
			t.thief_race.append(row)
		for dx in 10:
			var row := []
			for k in 5:
				row.append(sb.call(image[ts + tl * 8 + 56 + dx * 5 + k]))
			t.thief_dex.append(row)
	if dice >= 0:
		for c in CLASS_COUNT:
			t.first_dice[c] = image[dice + c]
			t.hit_die[c] = image[dice + 8 + c]
	if not (GameData.game().get("class_rules", {}) as Dictionary).is_empty():
		_load_rules(t, game_path)
		return t
	if String(GameData.game().get("training", {}).get("rules", "")) == "curse":
		_load_wide(t, game_path)
		return t
	if base < 0 or th < 0 or sv < 0:
		return t
	for c in CLASS_COUNT:
		var p := base + c * 56
		var e := [0, 0]
		var s := [[0, 0, 0], [1, 0, 0]]
		for k in 8:
			e.append(image.decode_s32(p + k * 4))
		for k in 5:
			var q := p + 32 + k * 3
			s.append([image[q], image[q + 1], image[q + 2]])
		t.exp_needed.append(e)
		t.slots.append(s)
		var row := []
		for lvl in 11:
			row.append(image[th + c * 11 + lvl])
		t.thac0_60.append(row)
		var sr := [PackedInt32Array([20, 20, 20, 20, 20])]
		for lvl in 9:
			var q := sv + (c * 9 + lvl) * 5
			sr.append(PackedInt32Array([image[q], image[q + 1], image[q + 2], image[q + 3], image[q + 4]]))
		t.saves.append(sr)
	t.ok = true
	return t


## Curse's tables from its data segment (game.json "training" and start_exe creation / class_change offsets).
static func _load_wide(t: ClassTables, game_path: String) -> void:
	var tr: Dictionary = GameData.game().get("training", {})
	var cc: Dictionary = GameData.game().get("class_change", {})
	var rules := CreationRules.new()
	var ex := GameData.ds_offset("creation", "experience")
	if ex < 0 or not rules.load_ds(game_path):
		return
	var stride := int(tr.get("exp_stride", 99))
	var n := int(tr.get("exp_levels", 11))
	var sl := int(tr.get("slot_levels", 5))
	var th := String(cc.get("thac0_at", "")).hex_to_int()
	var th_n := int(cc.get("thac0_levels", 13))
	var sv := String(cc.get("saves_at", "")).hex_to_int()
	var sv_n := int(cc.get("saves_levels", 12))
	var word := func(off: int) -> int:
		var v := rules.ds_word(off) | (rules.ds_word(off + 2) << 16)
		return v - 0x100000000 if v >= 0x80000000 else v
	t.exp_needed = []
	t.slot_gain = []
	t.thac0_60 = []
	t.saves = []
	for c in CLASS_COUNT:
		var p := ex + c * stride
		var e := [0, 0]
		var g := [[], []]
		for k in n:
			e.append(word.call(p + k * 4))
			var row := []
			for j in sl:
				row.append(rules.ds_byte(p + n * 4 + k * sl + j))
			g.append(row)
		t.exp_needed.append(e)
		t.slot_gain.append(g)
		var trow := []
		for lvl in th_n:
			trow.append(rules.ds_byte(th + c * th_n + lvl))
		t.thac0_60.append(trow)
		var sr := [PackedInt32Array([20, 20, 20, 20, 20])]
		for lvl in sv_n:
			var q := sv + (c * sv_n + lvl) * 5
			sr.append(PackedInt32Array([rules.ds_byte(q), rules.ds_byte(q + 1), rules.ds_byte(q + 2), rules.ds_byte(q + 3), rules.ds_byte(q + 4)]))
		t.saves.append(sr)
	var caps := GameData.ds_offset("creation", "con_caps")
	var hp := GameData.ds_offset("creation", "con_hp")
	t.con_caps = []
	for c in CLASS_COUNT:
		t.con_caps.append(rules.ds_byte(caps + c) if caps >= 0 else 255)
	t.con_hp = [0, 0, 0]
	for v in range(3, 26):
		var b := rules.ds_byte(hp + v - 3) if hp >= 0 else 0
		t.con_hp.append(b - 256 if b > 127 else b)
	t.wide = true


## A game's tables in the shapes its game.json "class_rules" gives (main chat 255; Silver Blades' START.EXE, the unpacked
## image's offsets, docs/silver-blades-changes.md section 9's "Item 3's tables"): `classes` classes; experience at
## exp_at, exp_stride bytes a class: exp_levels 32-bit totals (levels 2 on), then the spell slots gained at each of those
## levels, slot_levels a level; THAC0 (60 - THAC0) at thac0_at, thac0_levels a class from level 0; saves at saves_at,
## saves_levels rows of five a class from level 1; class_flags_at the item mask's bits; con_hp_at the Constitution
## hit-point bonus for 3-25.
static func _load_rules(t: ClassTables, game_path: String) -> void:
	var cr: Dictionary = GameData.game().get("class_rules", {})
	var rules := CreationRules.new()
	if not rules.load_ds(game_path):
		return
	var hx := func(k: String) -> int: return String(cr.get(k, "")).hex_to_int() if String(cr.get(k, "")) != "" else -1
	t.classes = int(cr.get("classes", CLASS_COUNT))
	var ex: int = hx.call("exp_at")
	var stride := int(cr.get("exp_stride", 0))
	var n := int(cr.get("exp_levels", 0))
	var sl := int(cr.get("slot_levels", 0))
	var th: int = hx.call("thac0_at")
	var th_n := int(cr.get("thac0_levels", 0))
	var sv: int = hx.call("saves_at")
	var sv_n := int(cr.get("saves_levels", 0))
	var fl: int = hx.call("class_flags_at")
	var hp: int = hx.call("con_hp_at")
	if ex < 0 or th < 0 or sv < 0:
		return
	var word := func(off: int) -> int:
		var v := rules.ds_word(off) | (rules.ds_word(off + 2) << 16)
		return v - 0x100000000 if v >= 0x80000000 else v
	t.exp_needed = []
	t.slot_gain = []
	t.thac0_60 = []
	t.saves = []
	t.class_flags = []
	t.con_caps = []
	for c in t.classes:
		var p := ex + c * stride
		var e := [0, 0]
		var g := [[], []]
		for k in n:
			e.append(word.call(p + k * 4))
			var row := []
			for j in sl:
				row.append(rules.ds_byte(p + n * 4 + k * sl + j))
			g.append(row)
		t.exp_needed.append(e)
		t.slot_gain.append(g)
		var trow := []
		for lvl in th_n:
			trow.append(rules.ds_byte(th + c * th_n + lvl))
		t.thac0_60.append(trow)
		var sr := [PackedInt32Array([20, 20, 20, 20, 20])]
		for lvl in sv_n:
			var q := sv + (c * sv_n + lvl) * 5
			sr.append(PackedInt32Array([rules.ds_byte(q), rules.ds_byte(q + 1), rules.ds_byte(q + 2), rules.ds_byte(q + 3), rules.ds_byte(q + 4)]))
		t.saves.append(sr)
		t.class_flags.append(rules.ds_byte(fl + c) if fl >= 0 else 0)
		t.con_caps.append(255)
	t.con_hp = [0, 0, 0]
	for v in range(3, 26):
		var b := rules.ds_byte(hp + v - 3) if hp >= 0 else 0
		t.con_hp.append(b - 256 if b > 127 else b)
	t.wide = true
	t.ok = true


## Experience needed to reach `level` in class `c` (-1 if the class can't reach it).
func needed(c: int, level: int) -> int:
	if c < 0 or c >= exp_needed.size() or level < 0:
		return -1
	if level >= exp_needed[c].size():
		return -1
	return exp_needed[c][level]


## Spells per day for class `c` at `level` (cleric and magic-user rows; others none).
func slots_at(c: int, level: int) -> Array:
	if c < 0 or c >= slots.size() or level <= 0:
		return [0, 0, 0]
	if c != 0 and c != 5:
		return [0, 0, 0]
	var rows: Array = slots[c]
	return (rows[mini(level, rows.size() - 1)] as Array).duplicate()


func thac0_at(c: int, level: int) -> int:
	return thac0_60[c][clampi(level, 0, (thac0_60[c] as Array).size() - 1)]


func saves_at(c: int, level: int) -> PackedInt32Array:
	return saves[c][clampi(level, 0, (saves[c] as Array).size() - 1)]


## A thief's skill `k` (0..7) at `level` for race id `race` (1..7) and dexterity `dex`.
func thief_skill(k: int, level: int, race: int, dex: int) -> int:
	if level <= 0 or thief.is_empty():
		return 0
	var v: int = thief[clampi(level, 1, thief.size()) - 1][k]
	if race >= 1 and race <= thief_race.size():
		v += thief_race[race - 1][k]
	if k < 5 and not thief_dex.is_empty():
		v += thief_dex[clampi(dex, 9, 18) - 9][k]
	return clampi(v, 0, 255)
