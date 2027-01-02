class_name GameItem
extends RefCounted
## One item, from a 63-byte record. The same layout is used in ITEM*.DAX lists (treasure
## and shop stock) and in a character's .ITM file.
##
## Record (partly known):
##   0       name length          1..41  name text (a cached display string)
##   42..45  links (in-memory list pointers; ignore)
##   46      item type            47..49 name word ids (into ITEMS; not decoded yet)
##   50      magic plus (signed)  51 saving-throw plus
##   52      readied (1) or not   54 cursed
##   55..56  weight (coins, per piece)   57 count (arrows, darts...; 0 = a single item)
##   58..59  price in gold
## Verified against the New Phlan silver shop (names, prices, counts) and the purchase
## test (Silver Mace weight 100), and against the starting party's daggers and armour.

const SIZE := 63

var name := ""
## The game folder whose name words build an item's shown name (main.gd sets it; ItemNames.name_of). The original
## never shows a record's cached text (START.EXE 0x1210; Talonius' Silver Blades charhlp.pas PrintItemString, read only),
## and Silver Blades' DAX records cache stale text: ITEM1.DAX block 16's canary (words 0 0 105, CUTE YELLOW CANARY)
## caches "Footman's", MON1ITM block 71's item "...DUPLICATE PATH" (P221, main chat 266). Unset (tools): the cached text.
static var names_path := ""
## SSI's item records whose magic plus disagrees with their name, played as the name says with ORIGINAL'S BUGS off
## (content/<game>/game.json "item_plus_fixes": each {"words": [47, 48, 49], "byte50": stored plus, "plus": the name's};
## main.gd sets it). Silver Blades' Banite priest's PLATE MAIL +1 (MON1ITM block 71 record 0, words 111 47 36, byte
## 50 = 0: the only one of its 273 records; P227, Combat 179 saw the original play it as +0; original-bugs S2). The
## record keeps its byte, so the switch can be turned back on.
static var plus_fixes: Array = []
## Silver Blades (game.json appraise keep_item with "heal_old": P257, main chat 367): APPRAISE's KEEP in ours made Curse's
## record (type 70, word 3 101 / 214) where Silver's is type 47, word 3 122 / 123 (Talonius' Silver Blades money.pas
## AppraiseMenu, read only; DOSBox olab c367/st310/gk367b k08: GARRET's kept gem is GEM); in Silver's table 101 is
## "2 Spells" (Jeremy's CHOP MCHACK: "2 SPELLS"). Such a record loads as Silver's and is saved so. main.gd sets it.
static var keep_heal: Dictionary = {}
var type := 0
var plus := 0
var readied := false
var cursed := false
var weight := 0
var count := 0
var price := 0
var raw := PackedByteArray()


static func from_record(rec: PackedByteArray) -> GameItem:
	var it := GameItem.new()
	if not keep_heal.is_empty() and rec.size() >= SIZE and rec[46] == 70 and rec[47] == 0 and rec[48] == 0 \
			and (rec[49] == 101 or rec[49] == 214):
		rec = rec.duplicate()
		var jewel := rec[49] == 214
		rec[46] = int(keep_heal.get("type", 70))
		rec[49] = int(keep_heal.get("jewel", 214)) if jewel else int(keep_heal.get("gem", 101))
	it.raw = rec.duplicate()
	var n := mini(rec[0], 41)
	it.name = rec.slice(1, 1 + n).get_string_from_ascii().strip_edges()
	# The cached name can carry a leftover "Yes"/"No" readied column; drop it.
	for prefix in ["Yes ", "No "]:
		if it.name.begins_with(prefix):
			it.name = it.name.substr(prefix.length()).strip_edges()
	it.type = rec[46]
	it.plus = rec[50] - 256 if rec[50] > 127 else rec[50]
	if not plus_fixes.is_empty() and not OriginalBugs.on():
		for f in plus_fixes:
			var w: Array = f.get("words", [])
			if w.size() == 3 and rec[47] == int(w[0]) and rec[48] == int(w[1]) and rec[49] == int(w[2]) \
					and rec[50] == int(f.get("byte50", -1)):
				it.plus = int(f.get("plus", it.plus))
	it.readied = rec[52] != 0
	it.cursed = rec[54] != 0
	it.weight = rec.decode_u16(55)
	it.count = rec[57]
	it.price = rec.decode_u16(58)
	if names_path != "" and rec.size() >= SIZE:
		var built := ItemNames.shared(names_path).name_of(it).strip_edges()
		if built != "" and not built.is_valid_int():
			it.name = built
	return it


## An item from a 17-byte definition (Death Knights' ITEM0.DAX, Combat 212): the definition is the record's bytes 46-62
## (type, name words, plus, saving plus, readied, unidentified, cursed, weight, count, price, charges...), no cached name.
static func from_definition(def: PackedByteArray) -> GameItem:
	var rec := PackedByteArray()
	rec.resize(46)
	rec.append_array(def.slice(0, SIZE - 46))
	rec.resize(SIZE)
	return from_record(rec)


## The record with what changes in play written back (readied, count, charges are in raw).
func to_record() -> PackedByteArray:
	var rec := raw.duplicate()
	if rec.size() < SIZE:
		return rec
	# The record's own readied byte stays while the item's state is the same: the original tests it for not 0 and
	# writes back what it holds (Silver Blades: DOSBox, main chat 253, the Player's save E: VALA's readied armour and
	# sword hold 128, saved again as 128; ours wrote 1).
	if (rec[52] != 0) != readied:
		rec[52] = 1 if readied else 0
	rec[54] = 1 if cursed else 0
	rec[57] = clampi(count, 0, 255)
	return rec


## All records in a block or file, in stored order. stride: the game's item record (Pool's and Curse's 63; Silver
## Blades' 67, RecordMap.item_size: the 63 and a pointer to a scroll bundle's contents, which follow a bundle, kind 73
## 'I', its count at byte 57, in the file: kept whole as the item's BUNDLE_META and written back after it; main chat 252,
## Talonius' Silver Blades saveload.pas, read only).
const BUNDLE_META := &"bundle"


static func list_from(data: PackedByteArray, stride: int = SIZE) -> Array[GameItem]:
	var out: Array[GameItem] = []
	var i := 0
	while i + stride <= data.size():
		var it := from_record(data.slice(i, i + SIZE))
		i += stride
		if stride > SIZE and data[i - stride + 0x2E] == 73:
			var n := data[i - stride + 57] * stride
			it.set_meta(BUNDLE_META, data.slice(i, mini(i + n, data.size())))
			i += n
		out.append(it)
	return out


## Whether Detect Magic marks the item: START.EXE 0xBA:0x443 (an item list's line) puts "* " before the
## name when any party member has effect 5 and the item's byte 50 (plus) or 51 is above 0 (signed),
## or byte 54 (cursed) is set (lab, chat 26: Darkstar's Detect Magic in camp, VIEW, ITEMS showed
## " YES  * FLAIL" for a +1 flail, the banded mail unmarked).
func detect_magic_marks() -> bool:
	var b := func(i: int) -> int:
		if raw.size() <= i:
			return 0
		return raw[i] - 256 if raw[i] > 127 else raw[i]
	return b.call(50) > 0 or b.call(51) > 0 or (raw.size() > 54 and raw[54] != 0)


## Weight of the whole stack, in coins (11 darts at 5 weigh 55).
func total_weight() -> int:
	return weight * maxi(count, 1)


func copy() -> GameItem:
	var it := GameItem.from_record(raw)
	it.readied = false
	return it
