class_name SpellTable
extends RefCounted
## Pool of Radiance's own spell list, read from START.EXE (EXEPACK-compressed): 56 names
## as 41-byte Pascal strings (found by the first, "Bless"), followed at once by one
## 16-byte entry per spell (id 1..67; ids over 56 are item and monster powers with no name
## here: an item's spell byte over 56 is reduced by 23 before it is cast, GAME.OVR 0x22B62,
## so Potion of Healing's 85 is entry 62; see from_item).
##
## Entry bytes (meanings as documented by Pilgrim's reconstruction of the engine, which
## uses the same layout; the values here are Pool of Radiance's own):
##   0 class (0 cleric, 1 magic-user, 2 monster)   1 spell level
##   2 range (255 = touch)   3 range per caster level
##   4 duration   5 duration per caster level (rounds; a round is a minute)
##   6 area of effect code   7 target (0 in combat, 1 self, 2 one party member,
##   4 the whole party)   8 on a save (0 no save, 1 no effect, 2 half damage, 3 special)
##   9 save against (0 poison, 1 petrification, 2 rod/staff/wand, 3 breath, 4 spell)
##   10 effect id   11 when (0 camp only, 1 combat only, 2 both)   12 casting delay
##   13 priority (the computer's choice)   14 offensive   15 area kind
## Checked: Brother Sean's and Darkstar's spell books list in the original's MEMORIZE
## screen as these names, in this order.

const NAME_SIZE := 41
const ENTRY_SIZE := 16
const NAMED := 56
const COUNT := 67

const CLERIC := 0
const MAGE := 1
const MONSTER := 2
## Curse's druid list (rangers; main chat 184): no list of Pool's, so no cleric's or magic-user's check takes it.
const DRUID := 3

const TARGET_COMBAT := 0
const TARGET_SELF := 1
const TARGET_MEMBER := 2
const TARGET_PARTY := 4

const WHEN_CAMP := 0
const WHEN_COMBAT := 1
const WHEN_BOTH := 2

static var _shared: SpellTable = null
static var _shared_path := ""

var names: PackedStringArray = []     # by id; index 0 unused
var entries: Array = []               # by id: PackedByteArray of 16
## The game's own sizes (content/<game>/game.json "spell_table"; main chat 184, Combat Chat 90's request): Curse's
## START.EXE holds 100 names and 100 entries after them (Pool: 56 named, 67 entries).
var named := NAMED
## The game's class byte as the engine's (game.json "spell_table" "classes": Curse's 0 cleric, 1 druid, 2 magic-user,
## 3 special as CLERIC, DRUID, MAGE, MONSTER); empty: Pool's bytes as they are.
var class_map: Array = []


## The number of named spells in the loaded game's table (Pool's 56; Curse's 100).
static func named_count() -> int:
	return int(GameData.game().get("spell_table", {}).get("named", NAMED))


static func shared(game_path: String) -> SpellTable:
	if _shared == null or _shared_path != game_path:
		_shared = SpellTable.load_from(game_path)
		_shared_path = game_path
	return _shared


static func load_from(game_path: String) -> SpellTable:
	var t := SpellTable.new()
	t.names.append("")
	t.entries.append(PackedByteArray())
	# Pools of Darkness has no START.EXE: its table is GAME.EXE's (game.json spell_table "exe"; main chat 311's finding,
	# Combat 241: 126 names of 35 bytes from Bless at 0xF260 of the unpacked image, then 126 entries at 0x1039A).
	var exe := String(GameData.game().get("spell_table", {}).get("exe", "START.EXE"))
	var image := Exepack.unpack(GameData.read_bytes(game_path.path_join(exe)))
	if image.is_empty():
		return t
	var at := ItemNames._find(image, "\u0005Bless".to_ascii_buffer())
	if at < 0:
		return t
	t.named = named_count()
	t.class_map = GameData.game().get("spell_table", {}).get("classes", [])
	var count := int(GameData.game().get("spell_table", {}).get("count", COUNT))
	# Silver Blades' names are 35 bytes (game.json spell_table name_size; main chat 256), Pool's and Curse's 41.
	var size := int(GameData.game().get("spell_table", {}).get("name_size", NAME_SIZE))
	for i in t.named:
		var p := at + i * size
		t.names.append(image.slice(p + 1, p + 1 + mini(image[p], size - 1)).get_string_from_ascii())
	var base := at + t.named * size
	for i in count:
		t.entries.append(image.slice(base + i * ENTRY_SIZE, base + (i + 1) * ENTRY_SIZE))
	for i in range(t.named + 1, count + 1):
		t.names.append("")
	return t


## The spell an item's record byte 61 casts: over 56 it is reduced by 23 (GAME.OVR 0x22B62). A game whose item
## names its spell directly (content game.json "item_spell_direct": Curse, whose UseItem casts the byte's low 7 bits,
## Talonius' Curse viewchar.pas, read only; Combat Chat 91: NESSA's Wand of Defoliation, 98, cast 75 in ours).
static func from_item(b: int) -> int:
	if GameData.game().get("item_spell_direct", false):
		return b & 0x7F
	return b - 23 if b > 56 else b


## Words for the item spells, which have no names in the table.
const ITEM_NAMES := {57: "SPEED", 58: "NEUTRALIZE POISON", 59: "GIANT STRENGTH",
	60: "LIGHTNING", 61: "PARALYZATION", 62: "HEALING", 63: "DISAPPEARANCE", 64: "MISSILES",
	65: "MAGIC MISSILES", 66: "DISPLACEMENT", 67: "BODILY HEALTH"}


## Durations the original works out by hand for some item spells (GAME.OVR 0x277EE):
## Cause Disease 1d6 x 10; Speed and Paralyzation 5d4; Giant Strength 1d4 x 10 + 40;
## Disappearance 2d10 x 10 in a fight, (1d10 + 10) x 10 outside; Bodily Health a day.
## `roll(count, size)`; -1 when the table's own duration applies.
static func special_duration(id: int, roll: Callable, in_combat: bool) -> int:
	match id:
		40:
			return int(roll.call(1, 6)) * 10
		57, 61:
			return int(roll.call(5, 4))
		59:
			return int(roll.call(1, 4)) * 10 + 40
		63:
			return int(roll.call(2, 10)) * 10 if in_combat else (int(roll.call(1, 10)) + 10) * 10
		67:
			return 1440
	return -1


func is_loaded() -> bool:
	return names.size() > 1


func valid(id: int) -> bool:
	return id > 0 and id < entries.size() and entries[id].size() == ENTRY_SIZE


func name_of(id: int) -> String:
	if id > named:
		return ITEM_NAMES.get(id, "")
	return names[id].to_upper() if id > 0 and id < names.size() else ""


func field(id: int, i: int) -> int:
	return entries[id][i] if valid(id) else 0


func spell_class(id: int) -> int:
	var c := field(id, 0)
	return int(class_map[c]) if c < class_map.size() else c


func level(id: int) -> int:
	return field(id, 1)


func target(id: int) -> int:
	return field(id, 7)


func when(id: int) -> int:
	return field(id, 11)


func effect(id: int) -> int:
	return field(id, 10)


## Signed range in squares (-1 = touch) before the caster's level is added.
func base_range(id: int) -> int:
	var r := field(id, 2)
	return -1 if r == 255 else r


## Range in squares for a caster of `lvl` (touch counts as 1), as the original works it out.
func range_for(id: int, lvl: int) -> int:
	var r := base_range(id)
	if r == -1:
		return 1
	r += field(id, 3) * lvl
	if r == 0 and field(id, 6) != 0:
		r = 1
	return maxi(r, 1) if r != 0 else 0


## Duration in rounds (minutes) for a caster of `lvl`.
func duration_for(id: int, lvl: int) -> int:
	return field(id, 4) + field(id, 5) * lvl


## The effect's name for DISPLAY: the name of the first spell that gives it.
func effect_name(effect_id: int) -> String:
	for id in range(1, named + 1):
		if effect(id) == effect_id:
			return name_of(id)
	return "EFFECT %d" % effect_id
