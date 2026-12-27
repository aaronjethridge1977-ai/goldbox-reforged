class_name TreasureMaker
extends RefCounted
## Random treasure, as Pool of Radiance makes it (chat 28, from GAME.OVR; combat's request).
##
## An event's TREASURE with an item list of 128 or more (the eighth operand) doesn't name an
## ITEM*.DAX block: the original's TREASURE handler (GAME.OVR 0x26F5) makes (list - 128) items
## at once, from the dice, before the fight that follows (128 makes none, 255 is "no items").
## Each item: a d100 picks the kind (0x28B4), then the item is built from its type (0x25C99).
## The items go to the front of the treasure list one by one (the last made comes first).
##
## The kind (d100):
##   1-60   a weapon or armour: a second d100 (0x28D3): 1-47 and 50-59 that type (45 is 59),
##          60-90 a d10 (0x2910): 1-4 type 36, 5-7 35, 8 34, 9 37, 10 38; 91-94 type 73,
##          95-97 93, 98-100 77; 48 and 49 set no type (the original keeps the last one: its
##          variable isn't set; for the first item of a TREASURE nobody can say what the
##          stack held, ours takes 0, an item of nothing)
##   61-85  type 61 (a magic-user's scroll), 86-92 type 62 (a cleric's scroll)
##   93-98  a d16: 1-7 type 71, 8-9 70, 10 84, 11-12 78, 13-14 79, 15 92, 16 67
##   99-100 type 69
## Built (0x25C99): the record cleared, byte 53 (hidden name words) 6.
##   Types 1-59, 73, 77, 93: a plus from a d20 (0x25C5B: 1-14 +1, 15-19 +2, 20 +3), name words
##   by type (below), weight and price by type; type 21 also rolls a d5 and on 5 becomes
##   the special item 0x90 (the table read one word off, as the original).
##   Types 61, 62 (scrolls): d3 spells, each a d3 for its level, then the spell from the
##   level's die (magic-user 1: d13+8, 2: d7+28, 3: d11+44; cleric 1: d8, 2: d7+21, 3: d9+35),
##   in bytes 60.., price 300 a spell level, weight 25, plus 1.
##   Other types: a special item from START.EXE's table (DS:0x970, eight words an entry: the
##   three name words, weight, price, three special bytes), some by a die (69: d10,
##   78: d3 + 1, 71: d11, 70: d10); plus 1 and save plus 1 (entry 0x61: 2 and 2).

##
## Curse's (content/curse/game.json "random_items" rules "curse"; main chat 186, Combat Chats 92-93: Talonius' Curse
## eclvm.pas's TREASURE and money.pas GenerateRandomItem, read only; h5's saved game H in DOSBox):
##   the kind: as Pool's to 60, but 48 and 49 give type 59; 93-98 a d15: 1-9 type 71, 10 84, 11-15 79; 99-100 type 59
##   the plus: a d20, 1-14 +1, 15-20 +2
##   type 21's d5 of 5: the specials' entry 49
##   scrolls: each spell's level a d5 (magic-user 4: d9+80, 5: d4+90; cleric 3: d8+36, 4: d5+65, 5: d6+70)
##   other types: 63 and 67 entry 41, 78 and 79 entry 33, 84 and 92 entry 9, 71 a d8 (1-5 entry 17, 6-8 entry 1);
##   the specials' table at Curse's START.EXE DS:0x0830 (entry 1's first word), plus and save plus 1.

##
## Silver Blades' (game.json random_items rules "silverblades"; main chat 302 for P252: Talonius' Silver Blades eclvm.pas
## EclTreasure and money.pas GenerateRandomItem, read only, our words; docs/gear-maps.md "The rule"): the kind by a d100
## and further dice (_pick_kind_silver), the plus a d10 (1-6 +1, 7-9 +2, 10 +3), weapons and armour named plus + 110,
## scrolls of a d3 spells (a magic-user's level a d7, a cleric's a d6) from START.EXE's spells-by-level rows (game.json
## start_exe creation scroll_mage / scroll_cleric, one row of row_size bytes a level, 0 ends a row), 150 a spell level;
## potions, wands, the giant's strength potion and the javelin of lightning from the specials' table (start_exe creation
## specials: entry e is words e..e+7, entry 0's offset given), plus 1, saving plus 0. Before, Silver had no rules and
## a TREASURE of 128 + n gave nothing (P252: the weeping image's trap, ECL2.65 0x861D).
## The specials' table (Pool DS:0x0970): content/<game>/game.json, start_exe.creation.specials (main chat 181).
##
## Champions of Krynn's (game.json random_items rules "champions"; main chat 325, read from Champions' own GAME.OVR, no
## rebuild exists): the kind (0x2843) a d100: 1-20 a weapon by a second d100 (1-10 a d10, 11-25 a d20, 26-100 a d4, then
## a d20 or on 4 a d8; _pick_kind_champions), 21-65 a magic-user's scroll (39), 66-70 a cleric's (40), 71-80 a shield,
## 81-85 a ring of protection, 86-95 armour by a d20, 96-100 a d6 (bracers, potions, the wand). Built (0x2C92B): Silver's
## shape with its own numbers: the plus a d10 (1-9 +1, 10 +2, 0x2C8F7), no saving plus; Silver's weights; the price the
## plus times 1000 (30: 75, 37: 1250, 32, 33, 50: 1500, 34: 1750, 35: 2000, 36: 2500); a magic-user's scroll is one of
## two robes by a d2 (1: white, name word 0x78, hidden 0x14; 2: red, 0x77, hidden 0x24), each spell's level a d4 and the spell from
## that robe's and level's row by its own die (start_exe creation scrolls), 150 a spell level; specials (DS 0xB88):
## 7 on a d5 of 5 entry 49, 52 entry 33, 53 entry 9, 48 a d8 (1-5 entry 17, 6-8 entry 1), plus and saving plus 1.
var DS_SPECIALS := -1

var ok := false
## Curse's rules (game.json random_items.rules "curse").
var curse := false
## Silver Blades' rules (game.json random_items.rules "silverblades").
var silver := false
## Champions of Krynn's rules (game.json random_items.rules "champions").
var champions := false
## Champions' scroll rows: {"cleric"|"red"|"white": {"at": offset of level 1's row, "dice": [die size by level]}}.
var _scrolls := {}
var _scroll_mage := -1
var _scroll_cleric := -1
var _rules: CreationRules

static var _shared: TreasureMaker = null
static var _shared_path := ""


static func shared(game_path: String) -> TreasureMaker:
	if _shared == null or _shared_path != game_path:
		_shared = TreasureMaker.new()
		_shared._rules = CreationRules.shared(game_path)
		_shared.DS_SPECIALS = GameData.ds_offset("creation", "specials")
		var rules := String(GameData.game().get("random_items", {}).get("rules", "pool"))
		_shared.curse = rules == "curse"
		_shared.silver = rules == "silverblades"
		_shared.champions = rules == "champions"
		_shared._scroll_mage = GameData.ds_offset("creation", "scroll_mage")
		_shared._scroll_cleric = GameData.ds_offset("creation", "scroll_cleric")
		# Curse's creation rules aren't all found yet (CreationRules.ok false): its data segment alone serves.
		var own_ds: bool = _shared.curse or _shared.silver or _shared.champions
		_shared.ok = _shared.DS_SPECIALS >= 0 and (_shared._rules.ok or (own_ds and _shared._rules.load_ds(game_path)))
		if _shared.silver and (_shared._scroll_mage < 0 or _shared._scroll_cleric < 0):
			_shared.ok = false
		if _shared.champions:
			var sc = GameData.game().get("start_exe", {}).get("creation", {}).get("scrolls", {})
			for robe in ["cleric", "red", "white"]:
				if not sc is Dictionary or not sc.get(robe) is Dictionary:
					_shared.ok = false
					break
				_shared._scrolls[robe] = {"at": String(sc[robe].get("at", "")).hex_to_int(), "dice": sc[robe].get("dice", [])}
		_shared_path = game_path
	return _shared


## Makes `count` items with `die` (a Callable(lo, hi) -> int, the game's dice), in the order
## the treasure list shows them (the last made first).
func make(count: int, die: Callable) -> Array[GameItem]:
	var out: Array[GameItem] = []
	var kind := 0
	for n in count:
		if champions:
			kind = _pick_kind_champions(die)
			out.push_front(GameItem.from_record(build_champions(kind, die)))
			continue
		if silver:
			kind = _pick_kind_silver(die, kind)
			out.push_front(GameItem.from_record(build_silver(kind, die)))
			continue
		kind = _pick_kind_curse(die) if curse else _pick_kind(die, kind)
		out.push_front(GameItem.from_record(build(kind, die)))
	return out


## Silver Blades' kind: a d100 (1-31 a weapon by a second d100, 32-62 a magic-user's scroll, 63-70 a cleric's, 71-80 a
## shield, 81-85 a ring of protection, 86-95 armour by a d20, 96-100 a d6 for bracers, potions, the wand, giant's
## strength). Every die's range is covered, so `last` is never kept; it stays for the shape of Pool's rule.
static func _pick_kind_silver(die: Callable, last: int) -> int:
	var r: int = die.call(1, 100)
	if r <= 31:
		var r2: int = die.call(1, 100)
		if r2 <= 20:
			return _by_die(die.call(1, 10), [[2, 6], [6, 8], [8, 70], [9, 15], [10, 29]], last)
		if r2 <= 44:
			return [5, 12, 30][die.call(1, 3) - 1]
		if r2 <= 60:
			return _by_die(die.call(1, 20), [[3, 7], [6, 24], [9, 22], [12, 25], [14, 23], [17, 28], [20, 15]], last)
		if die.call(1, 4) < 4:
			return _by_die(die.call(1, 20), [[8, 18], [13, 17], [14, 13], [15, 16], [18, 19], [20, 20]], last)
		return _by_die(die.call(1, 8), [[1, 1], [3, 4], [5, 9], [6, 10], [7, 14], [8, 71]], last)
	if r <= 62:
		return 39
	if r <= 70:
		return 40
	if r <= 80:
		return 37
	if r <= 85:
		return 59
	if r <= 95:
		return _by_die(die.call(1, 20), [[3, 31], [11, 35], [16, 36], [17, 32], [18, 33], [20, 34]], last)
	return _by_die(die.call(1, 6), [[2, 50], [4, 47], [5, 52], [6, 53]], last)


## The kind of the first [highest roll, kind] pair whose highest roll the die doesn't pass.
static func _by_die(roll: int, steps: Array, last: int) -> int:
	for s in steps:
		if roll <= int(s[0]):
			return int(s[1])
	return last


## Champions' kind (GAME.OVR 0x2843..0x2B26; see the class notes). Every die's range is covered.
static func _pick_kind_champions(die: Callable) -> int:
	var r: int = die.call(1, 100)
	if r <= 20:
		var r2: int = die.call(1, 100)
		if r2 <= 10:
			return _by_die(die.call(1, 10), [[2, 6], [6, 8], [8, 70], [9, 15], [10, 29]], 0)
		if r2 <= 25:
			return _by_die(die.call(1, 20), [[3, 5], [5, 7], [8, 24], [10, 22], [12, 25], [14, 23], [16, 28], [18, 29], [20, 30]], 0)
		if die.call(1, 4) < 4:
			return _by_die(die.call(1, 20), [[8, 18], [13, 17], [14, 13], [15, 16], [18, 19], [20, 20]], 0)
		return _by_die(die.call(1, 8), [[1, 1], [3, 4], [5, 8], [6, 10], [7, 14], [8, 71]], 0)
	if r <= 65:
		return 39
	if r <= 70:
		return 40
	if r <= 80:
		return 37
	if r <= 85:
		return 59
	if r <= 95:
		return _by_die(die.call(1, 20), [[3, 31], [11, 35], [16, 36], [17, 32], [18, 33], [20, 34]], 0)
	return _by_die(die.call(1, 6), [[2, 50], [4, 48], [5, 52], [6, 53]], 0)


## Champions' item record of `kind` (GAME.OVR 0x2C92B; see the class notes).
func build_champions(kind: int, die: Callable) -> PackedByteArray:
	var rec := PackedByteArray()
	rec.resize(GameItem.SIZE)
	rec[0x35] = 6
	rec[0x2E] = kind
	var special := 0
	if (kind >= 1 and kind <= 37) or kind in [50, 59, 70, 71]:
		var d10: int = die.call(1, 10)
		var plus := 2 if d10 == 10 else 1
		var words := [0, plus + 110, kind]
		match kind:
			7:
				if die.call(1, 5) == 5:
					special = 49
			31:
				words = [plus + 110, 48, 31]
				rec[0x35] = 4
			32, 33, 34, 35, 36:
				words = [plus + 110, 47, kind]
				rec[0x35] = 4
			50:
				plus = 4
				words = [107, 90, 50]
			59:
				words = [plus + 110, 49, 46]
		for k in 3:
			rec[0x2F + k] = words[k]
		rec[0x32] = plus
		var w := _weight_silver(kind)
		rec.encode_u16(0x37, w[0])
		rec[0x39] = w[1]
		var each := 1000
		match kind:
			30:
				each = 75
			37:
				each = 1250
			32, 33, 50:
				each = 1500
			34:
				each = 1750
			35:
				each = 2000
			36:
				each = 2500
		rec.encode_u16(0x3A, (plus * each) & 0xFFFF)
	elif kind == 39 or kind == 40:
		var spells: int = die.call(1, 3)
		var robe := "cleric"
		rec[0x35] = 0
		if kind == 39:
			robe = "white" if die.call(1, 2) == 1 else "red"
			rec[0x35] = 0x14 if robe == "white" else 0x24
		rec[0x2F] = spells + 99
		rec[0x30] = 40 if kind == 39 else 39
		rec[0x31] = {"white": 0x78, "red": 0x77, "cleric": 38}[robe]
		rec[0x32] = 1
		rec.encode_u16(0x37, 25)
		var price := 0
		var row: Dictionary = _scrolls.get(robe, {})
		for k in range(1, spells + 1):
			var level: int = die.call(1, 4)
			var dice: Array = row.get("dice", [])
			if ok and level <= dice.size():
				rec[0x3B + k] = _rules.ds_byte(int(row.at) + (level - 1) * 10 + die.call(1, int(dice[level - 1])))
			price += level * 150
		rec.encode_u16(0x3A, price & 0xFFFF)
	elif kind == 52:
		special = 33
	elif kind == 53:
		special = 9
	elif kind == 48:
		special = 17 if die.call(1, 8) <= 5 else 1
	if special != 0 and ok:
		var wd := func(i: int) -> int: return _rules.ds_word(DS_SPECIALS + i * 2)
		for k in 3:
			rec[0x2F + k] = wd.call(special + k) & 0xFF
		rec[0x32] = 1
		rec[0x33] = 1
		rec.encode_u16(0x37, wd.call(special + 3))
		rec.encode_u16(0x3A, wd.call(special + 4))
		for k in range(1, 4):
			rec[0x3B + k] = wd.call(special + 4 + k) & 0xFF
	return rec


## Silver Blades' item record of `kind` (see the class notes).
func build_silver(kind: int, die: Callable) -> PackedByteArray:
	var rec := PackedByteArray()
	rec.resize(GameItem.SIZE)
	rec[0x35] = 6
	rec[0x2E] = kind
	var special := 0
	if (kind >= 1 and kind <= 37) or kind in [50, 59, 70, 71]:
		var plus := _plus_silver(die)
		var words := [0, plus + 110, kind]
		match kind:
			29:
				words = [plus + 110, 28, 29]
				rec[0x35] = 4
			7:
				if die.call(1, 5) == 5:
					special = 49
			31:
				words = [plus + 110, 48, 31]
				rec[0x35] = 4
			32, 33, 34, 35, 36:
				words = [plus + 110, 47, kind]
				rec[0x35] = 4
			50:
				plus = 4
				words = [107, 90, 50]
			59:
				plus = 1
				rec[0x33] = 1
				words = [plus + 110, 49, 46]
		for k in 3:
			rec[0x2F + k] = words[k]
		rec[0x32] = plus
		var w := _weight_silver(kind)
		rec.encode_u16(0x37, w[0])
		rec[0x39] = w[1]
		rec.encode_u16(0x3A, (plus * _price_each_silver(kind)) & 0xFFFF)
	elif kind == 39 or kind == 40:
		var spells: int = die.call(1, 3)
		rec[0x2F] = spells + 99
		rec[0x30] = 39
		rec[0x31] = 40 if kind == 39 else 38
		rec[0x32] = 1
		rec.encode_u16(0x37, 25)
		var price := 0
		for k in range(1, spells + 1):
			var level: int = die.call(1, 7 if kind == 39 else 6)
			rec[0x35] = 4 if kind == 39 else 0
			rec[0x3B + k] = _scroll_spell(_scroll_mage if kind == 39 else _scroll_cleric, 11 if kind == 39 else 10, level, die)
			price += level * 150
		rec.encode_u16(0x3A, price & 0xFFFF)
	elif kind == 52:
		special = 33
	elif kind == 53:
		special = 9
	elif kind == 47:
		special = [1, 1, 17, 17, 25, 25, 41, 41][die.call(1, 8) - 1]
	if special != 0 and ok:
		var wd := func(i: int) -> int: return _rules.ds_word(DS_SPECIALS + i * 2)
		for k in 3:
			rec[0x2F + k] = wd.call(special + k) & 0xFF
		rec[0x32] = 1
		rec[0x33] = 0
		rec.encode_u16(0x37, wd.call(special + 3))
		rec[0x39] = 0
		rec.encode_u16(0x3A, wd.call(special + 4))
		for k in range(1, 4):
			rec[0x3B + k] = wd.call(special + 4 + k) & 0xFF
	return rec


## A spell of `level` from START.EXE's row for it (row_size bytes a row; the row's spells end at its first 0), evenly.
func _scroll_spell(table: int, row_size: int, level: int, die: Callable) -> int:
	var at := table + (level - 1) * row_size
	var n := 0
	while n < row_size and _rules.ds_byte(at + n) != 0:
		n += 1
	if n == 0:
		return 0
	return _rules.ds_byte(at + die.call(1, n) - 1)


## Silver Blades' plus: a d10, 1-6 +1, 7-9 +2, 10 +3.
static func _plus_silver(die: Callable) -> int:
	var d: int = die.call(1, 10)
	return 1 if d <= 6 else (2 if d <= 9 else 3)


## Silver Blades' [weight, count] by kind.
static func _weight_silver(kind: int) -> Array:
	match kind:
		1, 17:
			return [75, 0]
		6, 14, 15, 23, 25, 29, 37:
			return [50, 0]
		9:
			return [125, 0]
		8, 16, 24:
			return [100, 0]
		31, 70:
			return [150, 0]
		71:
			return [175, 0]
		4, 50:
			return [10, 0]
		5:
			return [5, 20]
		10, 18:
			return [60, 0]
		22:
			return [80, 0]
		7:
			return [20, 0]
		13:
			return [40, 0]
		19:
			return [35, 0]
		20, 32:
			return [250, 0]
		33:
			return [400, 0]
		34:
			return [300, 0]
		35:
			return [350, 0]
		36:
			return [450, 0]
		28, 59:
			return [1, 0]
	return [4, 20]


## Silver Blades' price: the plus times this.
static func _price_each_silver(kind: int) -> int:
	match kind:
		5, 12, 30:
			return 50
		37:
			return 1250
		32, 33, 50:
			return 1500
		34:
			return 1750
		35:
			return 2000
		36:
			return 2500
	return 1000


## GAME.OVR 0x28A9..0x2A13: the item's type.
static func _pick_kind(die: Callable, last: int) -> int:
	var r: int = die.call(1, 100)
	if r <= 60:
		var r2: int = die.call(1, 100)
		if r2 <= 47 or (r2 >= 50 and r2 <= 59):
			return 59 if r2 == 45 else r2
		if r2 >= 60 and r2 <= 90:
			var d: int = die.call(1, 10)
			if d <= 4:
				return 0x24
			if d <= 7:
				return 0x23
			return [0x22, 0x25, 0x26][d - 8]
		if r2 >= 91 and r2 <= 94:
			return 0x49
		if r2 >= 95 and r2 <= 97:
			return 0x5D
		if r2 >= 98:
			return 0x4D
		return last      # 48, 49: the original sets nothing
	if r <= 85:
		return 0x3D
	if r <= 92:
		return 0x3E
	if r <= 98:
		var d16: int = die.call(1, 16)
		if d16 <= 7:
			return 0x47
		if d16 <= 9:
			return 0x46
		if d16 == 10:
			return 0x54
		if d16 <= 12:
			return 0x4E
		if d16 <= 14:
			return 0x4F
		return 0x5C if d16 == 15 else 0x43
	return 0x45


## Curse's kind (Talonius' Curse eclvm.pas, TREASURE; read only).
static func _pick_kind_curse(die: Callable) -> int:
	var r: int = die.call(1, 100)
	if r <= 60:
		var r2: int = die.call(1, 100)
		if r2 <= 47 or (r2 >= 50 and r2 <= 59):
			return 59 if r2 == 45 else r2
		if r2 >= 60 and r2 <= 90:
			var d: int = die.call(1, 10)
			if d <= 4:
				return 36
			if d <= 7:
				return 35
			return [34, 37, 38][d - 8]
		if r2 >= 91 and r2 <= 94:
			return 73
		if r2 >= 95 and r2 <= 97:
			return 93
		if r2 >= 98:
			return 77
		return 59      # 48, 49
	if r <= 85:
		return 61
	if r <= 92:
		return 62
	if r <= 98:
		var d15: int = die.call(1, 15)
		if d15 <= 9:
			return 71
		return 84 if d15 == 10 else 79
	return 59


## GAME.OVR 0x25C99: a 63-byte item record of `type`.
func build(type: int, die: Callable) -> PackedByteArray:
	var rec := PackedByteArray()
	rec.resize(GameItem.SIZE)
	rec[0x35] = 6
	rec[0x2E] = type
	var special := 0
	if (type >= 1 and type <= 0x3B) or type in [0x49, 0x4D, 0x5D]:
		var plus := _plus(die, curse)
		rec[0x32] = plus
		match type:
			0x15:
				if die.call(1, 5) == 5:
					special = 49 if curse else 0x90
				rec[0x31] = 0x15
				rec[0x30] = plus + 0xA1
			0x1C:
				rec[0x31] = 0x1C
				rec[0x30] = plus + 0xA1
			0x32, 0x33, 0x34, 0x35, 0x36, 0x37, 0x38, 0x39, 0x3A:
				rec[0x31] = type
				rec[0x30] = 0x31 if type <= 0x33 else (0x32 if type == 0x34 else 0x30)
				rec[0x2F] = plus + 0xA1
				rec[0x35] = 4
			0x49:
				rec[0x31] = 0x3D
				rec[0x30] = plus + 0xA1
			0x4D:
				rec[0x31] = 0x4F
				rec[0x30] = 0xA7
				plus = plus * 2 + 2
				rec[0x32] = plus
				if plus == 4:
					rec[0x2F] = 0xDD
				elif plus == 6:
					rec[0x2F] = 0xDE
				elif plus == 8:
					rec[0x2F] = 0xDC
			0x5D:
				rec[0x31] = 0x42
				rec[0x30] = 0xE0
				rec[0x2F] = plus + 0xA1
			_:
				rec[0x31] = type
				rec[0x30] = plus + 0xA1
		var w := _weight(type)
		rec.encode_u16(0x37, w[0])
		rec[0x39] = w[1]
		rec.encode_u16(0x3A, (plus * _price_each(type)) & 0xFFFF)
	elif type == 0x3D or type == 0x3E:
		var spells: int = die.call(1, 3)
		rec[0x31] = 0xD1 if type == 0x3D else 0xD0
		rec[0x30] = spells + 0xD1
		rec[0x32] = 1
		rec.encode_u16(0x37, 25)
		var price := 0
		for k in range(1, spells + 1):
			var level: int = die.call(1, 5 if curse else 3)
			rec[0x3B + k] = _mu_spell(level, die) if type == 0x3D else (_cleric_spell_curse(level, die) if curse else _cleric_spell(level, die))
			price += level * 300
		rec.encode_u16(0x3A, price & 0xFFFF)
	else:
		special = _special_of_curse(type, die) if curse else _special_of(type, die)
	if special != 0:
		_apply_special(rec, special)
	return rec


static func _mu_spell(level: int, die: Callable) -> int:
	match level:
		1:
			return die.call(1, 13) + 8
		2:
			return die.call(1, 7) + 0x1C
		3:
			return die.call(1, 11) + 0x2C
		4:
			return die.call(1, 9) + 80     # Curse's levels 4 and 5
		5:
			return die.call(1, 4) + 90
	return 0


static func _cleric_spell(level: int, die: Callable) -> int:
	match level:
		1:
			return die.call(1, 8)
		2:
			return die.call(1, 7) + 0x15
		3:
			return die.call(1, 9) + 0x23
	return 0


static func _cleric_spell_curse(level: int, die: Callable) -> int:
	match level:
		1:
			return die.call(1, 8)
		2:
			return die.call(1, 7) + 21
		3:
			return die.call(1, 8) + 36
		4:
			return die.call(1, 5) + 65
		5:
			return die.call(1, 6) + 70
	return 0


## 0x25C5B: d20, 1-14 +1, 15-19 +2, 20 +3 (Curse: 15-20 +2).
static func _plus(die: Callable, curse_rule := false) -> int:
	var d: int = die.call(1, 20)
	if d <= 14:
		return 1
	return 2 if d <= 19 or curse_rule else 3


## 0x25F0E: [weight, count] by type.
static func _weight(type: int) -> Array:
	match type:
		1, 0xD, 0xE, 0x23:
			return [75, 0]
		2, 0x14, 0x1D, 0x1F, 0x20, 0x21, 0x27, 0x2A, 0x2C, 0x2E, 0x3B:
			return [50, 0]
		3, 0x18, 0x28:
			return [125, 0]
		4, 0xF, 0x17, 0x22, 0x2B, 0x2D, 0x33:
			return [100, 0]
		5, 0xC, 0x11, 0x13, 0x32:
			return [150, 0]
		6:
			return [15, 0]
		7:
			return [30, 0]
		8, 0x4D:
			return [10, 0]
		9:
			return [25, 5]
		0xA, 0x1A, 0x24:
			return [60, 0]
		0xB, 0x10, 0x19, 0x1B, 0x29, 0x2F:
			return [80, 0]
		0x12:
			return [175, 0]
		0x15:
			return [20, 0]
		0x16, 0x1E:
			return [40, 0]
		0x25:
			return [35, 0]
		0x26, 0x35:
			return [250, 0]
		0x34:
			return [200, 0]
		0x36, 0x38:
			return [400, 0]
		0x37:
			return [300, 0]
		0x39:
			return [350, 0]
		0x3A:
			return [450, 0]
		0x5D:
			return [1, 0]
	return [40, 10]


## 0x2612B: the price is the plus times this.
static func _price_each(type: int) -> int:
	match type:
		0x3B:
			return 2500
		0x49, 0x1C:
			return 150
		0x35, 0x36, 0x4D:
			return 3000
		0x37, 0x38:
			return 3500
		0x39:
			return 4000
		0x3A:
			return 5000
	return 2000


## 0x26378: the special table's entry for the other types (0: none).
static func _special_of(type: int, die: Callable) -> int:
	match type:
		0x3F:
			return 0x49
		0x43:
			return 0x91
		0x45:
			var d: int = die.call(1, 10)
			return 0x29 if d == 1 else (0x79 if d <= 6 else 0x81)
		0x4E:
			var d: int = die.call(1, 3) + 1
			return {1: 0x31, 2: 0x41, 3: 0x71}.get(d, 0)
		0x4F:
			return 0x39
		0x54:
			return 0x09
		0x5C:
			return 0x61
		0x47:
			var d: int = die.call(1, 11)
			if d <= 5:
				return 0x11
			if d <= 8:
				return 0x01
			return {9: 0x19, 10: 0x51}.get(d, 0)
		0x46:
			var d: int = die.call(1, 10)
			return 0x59 if d <= 7 else 0x89
	return 0


## Curse's specials' entry for the other types (0: none).
static func _special_of_curse(type: int, die: Callable) -> int:
	match type:
		63, 67:
			return 41
		78, 79:
			return 33
		84, 92:
			return 9
		71:
			return 17 if die.call(1, 8) <= 5 else 1
	return 0


## 0x26494: name words, weight, price and special bytes from START.EXE's table DS:0x970
## (words; entry e is words e..e+7); plus and save plus 1 (2 for entry 0x61).
func _apply_special(rec: PackedByteArray, e: int) -> void:
	if not ok:
		return
	var w := func(i: int) -> int: return _rules.ds_word(DS_SPECIALS + i * 2)
	for k in 3:
		rec[0x2F + k] = w.call(e + k) & 0xFF
	var p := 2 if e == 0x61 else 1
	rec[0x32] = p
	rec[0x33] = p
	rec.encode_u16(0x37, w.call(e + 3))
	rec[0x39] = 0
	rec.encode_u16(0x3A, w.call(e + 4))
	for k in range(1, 4):
		rec[0x3B + k] = w.call(e + 4 + k) & 0xFF
