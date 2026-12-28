class_name PoolsWild
extends RefCounted
## The wilderness field of the Pools of Darkness engine, as Death Knights of Krynn builds it (Combat Chat 211): a fight
## started while the 3D-view cell (ECL 0x49E6) is 0. Read in DKK's GAME.OVR: the tile set 0xCE4B (WILDCOM block 1, 38
## pictures), the builder 0xCDF2, the river 0xC7C0 (with its fords 0xC6FB), the trees 0xC95F, the features 0xCC74 (one
## cell 0xCAF6); the same rules as Talonius' Pools of Darkness combatst.pas (read only). DOSBox: the Coach's B, ECL1.16's
## fight (lab combat211 f1.png: grey ground, a tree, rocks, a log).
##
## The field is filled with terrain 69 (picture 37, the open ground); the terrain character is 15, whose class byte
## (the data segment's table at game.json pools_wild "classes", indexed by the character) steers the rest:
##   a river when the script's cell 0x49F3 is set: from 34 less 5d4, moved left to a column c with (c + 2) mod 7 = 0,
##   one cell right a row, with a ford where a d20 comes up at most the rows since the last ford (that count from 1);
##   trees on open ground with open ground above (none for class 0x80; 5 in 100, less 3 for 0x02 and for 0x04, plus 2
##   for 0x40 and 5 for 0x08; below 0 made 1): a second roll at most the density gives a one-cell tree, else two cells;
##   the ground's features on every open cell by a weight (50, plus 10 for 0x10, 30 for 0x20, 20 for 0x40, less 10
##   for 0x04, 20 for 0x02, 50 for 0x80) that picks one of five sets of odds (the third set's band always 1 wide).
## Each terrain's cost, heights and picture from the table at "terrain" (4 bytes a terrain from 1): a picture can be
## stood on when its cost isn't 255, seen across when its obstacle height is 0.

const FILL := 69
const OPEN_PICTURE := 37
const CHAR := 15

static var _for := ""
static var _classes := PackedByteArray()
static var _terrain := PackedByteArray()


static func _cfg() -> Dictionary:
	return GameData.game().get("pools_wild", {})


## Whether this game's fights off the 3D view use this field.
static func active() -> bool:
	return not _cfg().is_empty()


## The engine address of the river's cell: game.json pools_wild "river_cell" (a script address) when set, else
## Death Knights' 0x49F3. Pools' is bank 0's 0x33 (Talonius' Pools types.pas placeRiver, read only; ECL1.3, 1.17,
## 1.25, 1.51 and 1.80 write 1 there: 1.80 0x82DB); read at 0x49F3, ours' Pools field never had its river (Combat 256).
static func river_cell() -> int:
	var c := String(_cfg().get("river_cell", ""))
	return EclScript.to_engine(c.hex_to_int()) if c != "" else 0x49F3


static func _load(game_path: String) -> bool:
	if _for == game_path and not _terrain.is_empty():
		return true
	_for = game_path
	_classes = PackedByteArray()
	_terrain = PackedByteArray()
	# Pools of Darkness keeps the tables in GAME.EXE ("exe"; Combat Chat 240).
	var image := Exepack.unpack(GameData.read_bytes(game_path.path_join(String(_cfg().get("exe", "START.EXE")))))
	var anchor := String(_cfg().get("terrain_bytes", "")).hex_decode()
	if image.is_empty() or anchor.is_empty():
		return false
	var at := ItemNames._find(image, anchor)
	if at < 0:
		return false
	# The table's own place in the data segment gives the segment's start.
	var base := at - String(_cfg().get("terrain", "0")).hex_to_int()
	var c := base + String(_cfg().get("classes", "0")).hex_to_int()
	_classes = image.slice(c, c + 32)
	_terrain = image.slice(at, at + int(_cfg().get("terrains", 69)) * 4)
	return _classes.size() == 32


static func _info(terrain: int, k: int) -> int:
	var i := (terrain - 1) * 4 + k
	return _terrain[i] if i >= 0 and i < _terrain.size() else 0


static func picture(terrain: int) -> int:
	return _info(terrain, 3)


## Builds `field`; `river` the script's cell 0x49F3; `roll` the fight's die (1..n). False when the tables can't be read.
static func build(field: Battlefield, game_path: String, river: bool, roll: Callable) -> bool:
	if not _load(game_path):
		return false
	var cls: int = _classes[CHAR]
	var t := PackedByteArray()
	t.resize(Battlefield.WIDTH * Battlefield.HEIGHT)
	t.fill(FILL)
	if river:
		_river(t, roll)
	_trees(t, cls, roll)
	_features(t, cls, roll)
	var walk: Array = []
	var clear: Array = []
	var cost := {}
	var used := {}
	for v in t:
		used[v] = true
	for v in used:
		var p := picture(v)
		if _info(v, 0) != 255 and not p in walk:
			walk.append(p)
			cost[p] = _info(v, 0)
		if _info(v, 2) == 0 and not p in clear:
			clear.append(p)
	field.outdoors = true
	field.wild_walk = walk
	field.wild_clear = clear
	field.wild_cost = cost
	field.plain_ground = picture(FILL)
	for i in t.size():
		field.cells[i] = picture(t[i])
	return true


static func _put(t: PackedByteArray, row: int, col: int, v: int) -> void:
	t[row * Battlefield.WIDTH + col] = v


static func _open(t: PackedByteArray, row: int, col: int) -> bool:
	return picture(t[row * Battlefield.WIDTH + col]) == OPEN_PICTURE


static func _dice(roll: Callable, count: int, sides: int) -> int:
	var s := 0
	for k in count:
		s += int(roll.call(sides))
	return s


static func _river(t: PackedByteArray, roll: Callable) -> void:
	var last := Battlefield.WIDTH - 1
	var col := 34 - _dice(roll, 5, 4)
	while (col + 2) % 7 > 0:
		col -= 1
	var ford := 1
	for row in Battlefield.HEIGHT:
		if col > last:
			continue
		_put(t, row, col, 52)
		if col < last:
			if _dice(roll, 1, 20) <= ford:
				var c := col + 1
				_put(t, row, c, 58)
				if c < last:
					_put(t, row, c + 1, _dice(roll, 1, 2) + 58)
					if c + 1 < last:
						_put(t, row, c + 2, _dice(roll, 1, 2) + 58)
					if c + 2 < last:
						_put(t, row, c + 3, 61)
				ford = 1
			else:
				ford += 1
				_put(t, row, col + 1, _dice(roll, 1, 2) + 52)
				if col + 1 < last:
					_put(t, row, col + 2, 55)
				if col + 2 < last:
					_put(t, row, col + 3, 55)
				if col + 3 < last:
					_put(t, row, col + 4, _dice(roll, 1, 2) + 55)
		if col + 4 < last:
			_put(t, row, col + 5, 52)
		col += 1


static func _trees(t: PackedByteArray, cls: int, roll: Callable) -> void:
	if cls & 0x80:
		return
	var dens := 5
	if cls & 0x02:
		dens -= 3
	if cls & 0x04:
		dens -= 3
	if cls & 0x40:
		dens += 2
	if cls & 0x08:
		dens += 5
	if dens < 0:
		dens = 1
	for col in Battlefield.WIDTH:
		for row in range(1, Battlefield.HEIGHT):
			if not (_open(t, row, col) and _open(t, row - 1, col)):
				continue
			if _dice(roll, 1, 100) > dens:
				continue
			if _dice(roll, 1, 100) <= dens:
				_put(t, row, col, _dice(roll, 1, 2) + 41)
			else:
				_put(t, row - 1, col, _dice(roll, 1, 5) + 31)
				_put(t, row, col, _dice(roll, 1, 5) + 36)


static func _features(t: PackedByteArray, cls: int, roll: Callable) -> void:
	var weight := 50
	if cls & 0x10:
		weight += 10
	if cls & 0x20:
		weight += 30
	if cls & 0x40:
		weight += 20
	if cls & 0x04:
		weight -= 10
	if cls & 0x02:
		weight -= 20
	if cls & 0x80:
		weight -= 50
	var odds: Array
	if weight >= -30 and weight <= 9:
		odds = [0, 0, 0, 30, 15]
	elif weight >= 10 and weight <= 29:
		odds = [0, 1, 5, 20, 10]
	elif weight >= 30 and weight <= 69:
		odds = [0, 2, 5, 10, 5]
	elif weight >= 70 and weight <= 89:
		odds = [10, 2, 10, 10, 1]
	elif weight >= 90 and weight <= 110:
		odds = [15, 5, 15, 10, 1]
	else:
		return
	var a: int = odds[0]
	var b: int = odds[1]
	var c: int = odds[2]
	var d: int = odds[3]
	var e: int = odds[4]
	for col in Battlefield.WIDTH:
		for row in Battlefield.HEIGHT:
			if not _open(t, row, col):
				continue
			var r := _dice(roll, 1, 100)
			if r <= a:
				_put(t, row, col, _dice(roll, 1, 2) + 49)
			elif r <= a + b:
				_put(t, row, col, 44)
			elif r <= a + b + 1:
				_put(t, row, col, _dice(roll, 1, 5) + 44)
			elif r <= a + b + c + d:
				_put(t, row, col, 68)
			elif r <= a + b + c + d + e:
				_put(t, row, col, _dice(roll, 1, 6) + 61)
