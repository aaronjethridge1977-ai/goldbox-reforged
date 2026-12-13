class_name CreationRules
extends RefCounted
## Pool of Radiance's character creation, as GAME.OVR does it (the function at file 0x19EEB),
## with its tables read from START.EXE's data segment (DS offsets below; the segment is
## found by the race names at DS:0x0F03 in Pool, "Monster", "Dwarf"...). Checked against the original in the lab.
##
## The order: race (no half-orc offered), sex, class (the race's list), alignment (the
## class's list), then the roll: age once, then abilities, spells, gold and hit points,
## rolled again each time the player turns the character down.
##
## Abilities, each STR..CHA: the best of six 3d6 rolls, each roll adjusted for race (dwarf
## CON+1 CHA-1, elf DEX+1 CON-1, halfling STR-1 DEX+1, half-orc STR+1 CON+1 CHA-2); then age
## (older than each of the race's four age marks: STR +1 -1 -2 -1, INT . +1 . +1,
## WIS -1 +1 +1 +1, DEX . . -2 -1, CON . -1 -1 -1); then the race's limits (STR by sex),
## the class's minimum, and WIS at least 13 for the cleric multi-classes. STR 18 with a
## fighter level rolls d100 exceptional strength, capped by race and sex.
## Hit points: each class's level-1 die (at least two thirds of its size), plus the CON
## bonus, divided among the classes. Gold: each class's dice x 10, divided likewise.
## Clerics know every 1st-level cleric spell; magic-users know spells 11, 18, 19 and 21.

## The tables' offsets in START.EXE's data segment, per game: content/<game>/game.json, start_exe.creation
## (main chat 181; Pool's below as comments). -1 when the game's table isn't known yet (ok stays false).
var DS_RACE_NAMES := -1  # Pool 0x0F03; 10-byte Pascal strings by race
var DS_CLASS_NAMES := -1  # Pool 0x0D38; 27-byte Pascal strings by class
var DS_ICON_COLOURS := -1  # Pool 0x3CF5; 1..6
var DS_CLASS_LISTS := -1  # Pool 0x3E17; race * 12: count, classes
var DS_AGE := -1  # Pool 0x3E5B; race * 28 + class * 4: base (u16), dice count, dice size
var DS_LIMITS := -1  # Pool 0x3DA3; race * 16: STR min, max, 18/xx max (by sex), INT..CHA min, max
var DS_AGE_MARKS := -1  # Pool 0x3F31; race * 10: u16 x 5
var DS_CLASS_MIN := -1  # Pool 0x3F81; class * 6
var DS_ALIGNMENTS := -1  # Pool 0x3FE7; class * 10: count, alignments
var DS_GOLD := -1  # Pool 0x4263; class * 2: dice count, size
var DS_CLASS_FLAGS := -1  # Pool 0x05D6; class: bit summed into record 0xB0
var DS_HP_MASK := -1  # Pool 0x05DE
var DS_HP_COUNT := -1  # Pool 0x08B6
var DS_HP_SIZE := -1  # Pool 0x08BE
var DS_HEADS := -1  # Pool 0x2870; 14 head pictures, then 12 bodies

const HEADS := 14
const BODIES := 12

const RACE_CHOICES := [1, 2, 3, 4, 5, 7]
const MAGE_START_SPELLS := [11, 18, 19, 21]
## A multi-class's age comes from one of its classes, the most it could roll.
const MULTI_AGE_CLASS := {8: 0, 9: 0, 10: 0, 11: 0, 12: 0, 13: 5, 14: 2, 15: 5, 16: 5}
## Age adjustments by ability, for ages past the race's marks 0..3 (Wisdom's at mark 0: at or
## below it, the young character's).
const AGE_ADJUST := [[1, -1, -2, -1], [0, 1, 0, 1], [-1, 1, 1, 1], [0, 0, -2, -1], [0, -1, -1, -1], [0, 0, 0, 0]]
const RACE_ADJUST := {1: [0, 0, 0, 0, 1, -1], 2: [0, 0, 0, 1, -1, 0], 5: [-1, 0, 0, 1, 0, 0], 6: [1, 0, 0, 0, 1, -2]}

const TABLES := ["race_names", "class_names", "icon_colours", "class_lists", "age", "limits", "age_marks",
	"class_min", "alignments", "gold", "class_flags", "hp_mask", "hp_count", "hp_size", "heads"]

var ok := false
var _ds := PackedByteArray()
var _base := 0

static var _shared: CreationRules = null
static var _shared_path := ""


static func shared(game_path: String) -> CreationRules:
	if _shared == null or _shared_path != game_path:
		_shared = CreationRules.new()
		_shared._load(game_path)
		_shared_path = game_path
	return _shared


func _load(game_path: String) -> void:
	var table := {}
	# Curse's creation (CurseCreation) has no portraits, its own icon colours and Curse's hit dice (ClassTables).
	var optional: Array = ["icon_colours", "hp_mask", "hp_count", "hp_size", "heads"] if CurseCreation.active() else []
	for key in TABLES:
		table[key] = GameData.ds_offset("creation", key)
		if table[key] < 0 and not key in optional:
			return   # a table this game's description lacks: no creation rules yet
	DS_RACE_NAMES = table.race_names
	DS_CLASS_NAMES = table.class_names
	DS_ICON_COLOURS = table.icon_colours
	DS_CLASS_LISTS = table.class_lists
	DS_AGE = table.age
	DS_LIMITS = table.limits
	DS_AGE_MARKS = table.age_marks
	DS_CLASS_MIN = table.class_min
	DS_ALIGNMENTS = table.alignments
	DS_GOLD = table.gold
	DS_CLASS_FLAGS = table.class_flags
	DS_HP_MASK = table.hp_mask
	DS_HP_COUNT = table.hp_count
	DS_HP_SIZE = table.hp_size
	DS_HEADS = table.heads
	if not load_ds(game_path):
		return
	ok = _byte(DS_CLASS_LISTS + table_race(1) * _list_size()) == 3   # dwarves: three classes


## START.EXE's data segment alone (found by the race names at the game's "anchor"), for a table read without the
## whole creation set (PoolImport's race limits, main chat 182). False when it isn't found.
func load_ds(game_path: String) -> bool:
	var image := Exepack.unpack(GameData.read_bytes(game_path.path_join("START.EXE")))
	if image.is_empty():
		return false
	var pat := PackedByteArray([7]) + "Monster".to_ascii_buffer() + PackedByteArray([0, 0, 5]) + "Dwarf".to_ascii_buffer()
	# A game whose race names run otherwise names its own bytes (game.json start_exe creation anchor_bytes, hex; Silver
	# Blades', main chat 254: its offsets are then the unpacked image's, its anchor the bytes' own place).
	var own := String(GameData.game().get("start_exe", {}).get("creation", {}).get("anchor_bytes", ""))
	if own != "":
		pat = own.hex_decode()
	var at := ItemNames._find(image, pat)
	if at < 0:
		return false
	_ds = image
	_base = at - GameData.ds_offset("creation", "anchor")
	return true


## A byte of the data segment at a table's offset (load_ds first).
func ds_byte(off: int) -> int:
	return _byte(off)


func _byte(off: int) -> int:
	return _ds[_base + off]


func _word(off: int) -> int:
	return _ds.decode_u16(_base + off)


## A word of START.EXE's data segment, for other rules' tables (TreasureMaker).
func ds_word(off: int) -> int:
	return _word(off)


func _pstring(off: int) -> String:
	var n := _byte(off)
	return _ds.slice(_base + off + 1, _base + off + 1 + n).get_string_from_ascii().to_upper()


func race_name(race: int) -> String:
	return _pstring(DS_RACE_NAMES + table_race(race) * int(CurseCreation.cfg().get("race_name_size", 10)))


## The tables' row for one of the engine's races (Pool's numbers): the same in Pool and Curse; Silver Blades numbers its
## races otherwise (elf 1 ... human 6: game.json chargen race_tables, main chat 257), its tables' offsets set so that row
## 0 is the one before its first race.
static func table_race(race: int) -> int:
	var m = CurseCreation.cfg().get("race_tables", null)
	return int(m.get(str(race), race)) if m is Dictionary else race


## The races the creator offers, in its list's order (the engine's numbers; Silver Blades': chargen races).
static func race_choices() -> Array:
	return CurseCreation.cfg().get("races", RACE_CHOICES)


func class_name_of(c: int) -> String:
	return _pstring(DS_CLASS_NAMES + c * 27)


func classes_for(race: int) -> Array[int]:
	var out: Array[int] = []
	var at := DS_CLASS_LISTS + table_race(race) * _list_size()
	for i in _byte(at):
		out.append(_byte(at + 1 + i))
	return out


## A race's class list's bytes (Pool 12; Curse 14: game.json chargen class_list_size).
static func _list_size() -> int:
	return int(CurseCreation.cfg().get("class_list_size", 12))


func alignments_for(c: int) -> Array[int]:
	var out: Array[int] = []
	for i in _byte(DS_ALIGNMENTS + c * 10):
		out.append(_byte(DS_ALIGNMENTS + c * 10 + 1 + i))
	return out


func head_id(index: int) -> int:
	return _byte(DS_HEADS + posmod(index, HEADS)) if DS_HEADS >= 0 else 0


func body_id(index: int) -> int:
	return _byte(DS_HEADS + HEADS + posmod(index, BODIES)) if DS_HEADS >= 0 else 0


## The classes (0..7) a class id is made of.
static func parts(c: int) -> Array[int]:
	var table := {8: [0, 2], 9: [0, 2, 5], 10: [0, 4], 11: [0, 5], 12: [0, 6], 13: [2, 5],
		14: [2, 6], 15: [2, 5, 6], 16: [5, 6]}
	var out: Array[int] = []
	out.assign(table.get(c, [c]))
	return out


static func dice(rng: RandomNumberGenerator, count: int, size: int) -> int:
	var t := 0
	for i in count:
		t += _between(rng, 1, maxi(size, 1))
	return t


## lo..hi from the creator's generator, or with the original's dice on (tpseed, lab only) from
## TpDice, drawn as GAME.OVR draws them (main chat 100, traced in DOSBox: Random(256) for byte
## 0xAB, the age dice, six tries of 3d6 per ability, the gold dice, the hit die; a reroll
## draws from the abilities on), so a creation can be checked against the original's.
static func _between(rng: RandomNumberGenerator, lo: int, hi: int) -> int:
	if TpDice.on:
		return TpDice.between(lo, hi, "creation")
	return rng.randi_range(lo, hi)


## A new record (285 bytes) with everything set before the roll.
func start_record(race: int, sex: int, c: int, alignment: int, rng: RandomNumberGenerator) -> PackedByteArray:
	var d := PackedByteArray()
	d.resize(285)
	var colours: Array = CurseCreation.cfg().get("icon_colours", [])
	for i in range(1, 7):
		var k := int(colours[i - 1]) if DS_ICON_COLOURS < 0 and i <= colours.size() else _byte(DS_ICON_COLOURS + i)
		d[0xC0 + i] = ((k + 8) << 4) + k
	d[0xA9] = 50
	d[0x2D] = 40
	d[0x10D] = 1
	d[0xBB] = 1
	d[0xBC] = 1
	d[0x6C] = 1
	d[0xAB] = _between(rng, 0, 255)
	d[0x2E] = race
	d[0xC0] = 1 if race in [1, 3, 5] else 2   # icon size: the small folk 1
	d[0x9E] = sex
	d[0x2F] = c
	d[0x73] = 1
	d[0xB0] = 0
	for p in parts(c):
		d[0x96 + p] = 1
		d[0xB0] += _byte(DS_CLASS_FLAGS + p)
	d[0xA0] = alignment
	# Age, once.
	var ac := MULTI_AGE_CLASS.get(c, c) as int
	var e := DS_AGE + table_race(race) * 28 + ac * 4
	var age := _word(e)
	if c >= 8:
		age += _byte(e + 2) * _byte(e + 3)
	else:
		age += dice(rng, _byte(e + 2), _byte(e + 3))
	d.encode_u16(0x30, age)
	return d


## Rolls abilities, spells, gold and hit points into the record (again on each reroll).
func roll(d: PackedByteArray, rng: RandomNumberGenerator) -> void:
	roll_abilities(d, rng)
	_roll_rest(d, rng)


## The six abilities (and exceptional Strength) into the record: each the best of six 3d6 (+ the game's ability_bonus:
## Curse 1), the race's adjustment (see bug 20), age, the limits and the class's minimums; exceptional Strength at 18
## for a fighter (Curse: a fighter, paladin or ranger, game.json chargen exceptional_classes).
func roll_abilities(d: PackedByteArray, rng: RandomNumberGenerator) -> void:
	var race := d[0x2E]
	var tr := table_race(race)
	var sex := d[0x9E] & 1
	var c := d[0x2F]
	var age := d.decode_u16(0x30)
	var plus := int(CurseCreation.cfg().get("ability_bonus", 0))
	var strong := false
	for k in CurseCreation.cfg().get("exceptional_classes", [2]):
		strong = strong or d[0x96 + int(k)] > 0
	d[0x16] = 0
	for i in 6:
		var best := 0
		# The race's adjustment to each try: the original's bug 20 (docs/original-bugs.md; main chat
		# 100): GAME.OVR 0x1ABB5 tests the race list's loop counter ([bp-0x17], left at 7, the
		# human) for the race, so no race is ever adjusted; fixed with ORIGINAL'S BUGS off.
		var adjust: int = RACE_ADJUST[race][i] if RACE_ADJUST.has(race) and not OriginalBugs.on() else 0
		for k in 6:
			var r: int = dice(rng, 3, 6) + plus + adjust
			best = maxi(best, r)
		for m in 4:
			var mark := _word(DS_AGE_MARKS + tr * 10 + m * 2)
			# Wisdom's first adjustment is the young one: -1 at or below the race's first mark
			# (GAME.OVR 0x1B011, JB; every other adjustment applies past its mark, JAE; main
			# chat 100: ours took it past the mark, so a young character kept 1 too many and
			# every older one lost 1).
			if (age <= mark) if (i == 2 and m == 0) else (age > mark):
				best += AGE_ADJUST[i][m]
		var lo: int
		var hi: int
		if i == 0:
			lo = _byte(DS_LIMITS + tr * 16 + sex)
			hi = _byte(DS_LIMITS + tr * 16 + 2 + sex)
		else:
			lo = _byte(DS_LIMITS + tr * 16 + 6 + (i - 1) * 2)
			hi = _byte(DS_LIMITS + tr * 16 + 7 + (i - 1) * 2)
		best = clampi(best, lo, hi) if hi >= lo else maxi(best, lo)
		best = maxi(best, _byte(DS_CLASS_MIN + c * 6 + i))
		if i == 2 and best < 13 and c >= 8 and c <= 12:
			best = 13
		d[0x10 + i] = best
		if i == 0 and best == 18 and strong:
			d[0x16] = mini(_between(rng, 1, 100), _byte(DS_LIMITS + tr * 16 + 4 + sex))


## Pool's spells, gold and hit points after the abilities.
func _roll_rest(d: PackedByteArray, rng: RandomNumberGenerator) -> void:
	var c := d[0x2F]
	# Spells, gold and hit points.
	for k in range(0x33, 0x6B):
		d[k] = 0
	var classes := 0
	var gold := 0
	for p in 8:
		if d[0x96 + p] == 0:
			continue
		classes += 1
		gold += dice(rng, _byte(DS_GOLD + p * 2), _byte(DS_GOLD + p * 2 + 1))
		if p == 5:
			for id in MAGE_START_SPELLS:
				d[0x32 + id] = 1
	d.encode_u16(0x8E, gold * 10 / maxi(classes, 1))
	var rolled := 0
	for p in 8:
		if d[0x96 + p] == 0 or (_byte(DS_HP_MASK + p) & 0xFF) == 0:
			continue
		var size := _byte(DS_HP_SIZE + p)
		var r := dice(rng, _byte(DS_HP_COUNT + p), size)
		if d[0x96 + p] == 1:
			r = maxi(r, size * 2 / 3)
		rolled += r
	var con := 0
	for p in 8:
		if d[0x96 + p] > 0:
			con += PartyMember.con_hp_bonus(d[0x14], c)
	var hp: int
	if con < 0 and rolled <= -con + classes:
		hp = 1
	else:
		hp = (rolled + con) / maxi(classes, 1)
	d[0x32] = clampi(hp, 1, 255)
	d[0x11B] = d[0x32]
	d[0xB1] = rolled / maxi(classes, 1)
	d[0xA1] = 2
	d[0xA3] = 1
	d[0xA5] = 2
	d[0xAA] = 1
	d[0x72] = 12
	d[0x6B] = 1


## NPC_ADD's draws after the monster record loads (GAME.OVR 0x1F248, main chat 101, traced in DOSBox on
## 2:15's MAD MAN: after the LOAD_MON's five icon-colour d6s, none more for the record): Random(256) for
## byte 0xAB, then the portrait: one of the record's
## classes 0..6 at random (a fighter if none), the body from that class's table (cleric 0x8D7, magic-user
## 0x8EB, thief 0x8F5, the rest the fighter's 0x8E1; sex * 5 + 1d5) and the head from 0x8C7 (sex * 8 + 1d8).
## Before, ours kept the monster record's own bytes (MAD MAN's head 35, body 3: the original 11, 5).
func npc_join(d: PackedByteArray, rng: RandomNumberGenerator) -> void:
	d[0xAB] = _between(rng, 0, 255)
	var classes: Array[int] = []
	for c in 7:
		if d[0x96 + c] > 0:
			classes.append(c)
	if classes.is_empty():
		classes.append(2)
	var c: int = classes[_between(rng, 1, classes.size()) - 1]
	var table: int = {0: 0x8D7, 5: 0x8EB, 6: 0x8F5}.get(c, 0x8E1)
	var sex := d[0x9E]
	d[0xBC] = _byte(table + sex * 5 + _between(rng, 1, 5))
	d[0xBB] = _byte(0x8C7 + sex * 8 + _between(rng, 1, 8))


## What MODIFY allows for ability i (0 STR .. 5 CHA): the race's limits (STR by sex) and
## the class's minimum.
func ability_range(d: PackedByteArray, i: int) -> Vector2i:
	var race := table_race(d[0x2E])
	var sex := d[0x9E] & 1
	var lo: int
	var hi: int
	if i == 0:
		lo = _byte(DS_LIMITS + race * 16 + sex)
		hi = _byte(DS_LIMITS + race * 16 + 2 + sex)
	else:
		lo = _byte(DS_LIMITS + race * 16 + 6 + (i - 1) * 2)
		hi = _byte(DS_LIMITS + race * 16 + 7 + (i - 1) * 2)
	lo = maxi(lo, _byte(DS_CLASS_MIN + d[0x2F] * 6 + i))
	return Vector2i(lo, maxi(hi, lo))


## The best 18/xx the race and sex allow (0: none).
func exceptional_max(d: PackedByteArray) -> int:
	return _byte(DS_LIMITS + table_race(d[0x2E]) * 16 + 4 + (d[0x9E] & 1))


## The most level-1 hit points the classes and CON allow (lab: a dwarf fighter, CON 14, 1-10).
func hp_most(d: PackedByteArray) -> int:
	var classes := 0
	var most := 0
	var con := 0
	for p in 8:
		if d[0x96 + p] > 0:
			classes += 1
			most += _byte(DS_HP_COUNT + p) * _byte(DS_HP_SIZE + p)
			con += PartyMember.con_hp_bonus(d[0x14], d[0x2F])
	return maxi((most + con) / maxi(classes, 1), 1)


## The finished member from a record (class tables, cleric spells, derived values).
func member(d: PackedByteArray, tables: ClassTables, spells: SpellTable, types: ItemTypes) -> PartyMember:
	var m := PartyMember.from_bytes(d, PackedByteArray())
	if tables != null:
		m.apply_class_tables(tables, spells)
	m.recalculate(types)
	return m
