class_name CurseWild
extends RefCounted
## Curse's wilderness arena: the field of a fight started on the overland map (the cell 0x4BE6 at 0)
## (main chat 192; the rule from Talonius' Curse combatst.pas, read only; seen in DOSBox, lab data/c192/ov f_007:
## grass, a fallen log, scrub, rocks and a tree for the Zhentil patrol on the way to Yulash).
##
## The field is filled with grass; then, each steered by the place's class byte (START.EXE's data segment, a byte
## per place number the script keeps in the overland's location cell; game.json "wild_arena"):
##   a river (class 0x20: 35 in 100, 0x10: 75 in 100) from a column near the middle, down and one right a row,
##   with a ford where a d20 comes up 1;
##   trees on grass with grass above (none for 0x80; 10 in 100, less 5 for 0x02 and 2 for 0x04, plus 5 for 0x40 and
##   10 for 0x08): a second roll under the density gives a one-cell tree, else a two-cell one;
##   the ground's features on every grass cell, by a weight (50, plus 10 for 0x10, 30 for 0x20, 20 for 0x40, less 10
##   for 0x04, 20 for 0x02, 50 for 0x80) that picks one of five sets of odds.
## The field's cells hold terrain numbers; the battlefield keeps each one's picture (the terrain table's fourth
## byte), and a picture can be stood on when its terrain's cost isn't 255 and seen across when its blocking byte is 0
## (the field's terrains' rules only; a step costs the terrain's first byte x 2, x 3 diagonally: Battlefield.wild_cost).

const GRASS := 23          # the fill; its picture (22) is the open ground the trees and the features test
const OPEN_PICTURE := 22

static var _for := ""
static var _classes := PackedByteArray()
static var _terrain := PackedByteArray()     # 4 bytes a terrain from terrain 1: cost, clearance, blocking, picture


static func _cfg() -> Dictionary:
	return GameData.game().get("wild_arena", {})


## Whether fights on this game's overland use this field.
static func active() -> bool:
	return not _cfg().is_empty()


static func _load(game_path: String) -> bool:
	if _for == game_path and not _terrain.is_empty():
		return true
	_for = game_path
	_classes = PackedByteArray()
	_terrain = PackedByteArray()
	var rules := CreationRules.new()
	if not rules.load_ds(game_path):
		return false
	var c := String(_cfg().get("classes", "0")).hex_to_int()
	var t := String(_cfg().get("terrain", "0")).hex_to_int()
	for i in 256:
		_classes.append(rules.ds_byte(c + i))
	for i in int(_cfg().get("terrains", 65)) * 4:
		_terrain.append(rules.ds_byte(t + i))
	return true


static func _info(terrain: int, k: int) -> int:
	var i := (terrain - 1) * 4 + k
	return _terrain[i] if i >= 0 and i < _terrain.size() else 0


## The picture drawn for a terrain.
static func picture(terrain: int) -> int:
	return _info(terrain, 3)


## Builds `field` for a fight at overland place `location`; `roll` is the fight's die (1..n). False when the tables
## can't be read (the field is left as it was).
static func build(field: Battlefield, game_path: String, location: int, roll: Callable) -> bool:
	if not _load(game_path):
		return false
	var cls: int = _classes[location & 0xFF]
	var t := PackedByteArray()
	t.resize(Battlefield.WIDTH * Battlefield.HEIGHT)
	t.fill(GRASS)
	_river(t, cls, roll)
	_trees(t, cls, roll)
	_features(t, cls, roll)
	var walk: Array = []
	var clear: Array = []
	var cost := {}
	# From the terrains this field holds only: the table's terrains 1-31 reuse the overland's pictures with other
	# rules (picture 4 is T5's open ground and T36's tree top, 10 T11's ground and T42's tree, 16 T17's cost 1 and
	# T48's 2), while the field's own (23, 32-65) give each picture one cost and one blocking (main chat 193, check
	# 706's draws: FAELAR saw 7 foes through tree tops where the original saw 5).
	var used := {}
	for v in t:
		used[v] = true
	# The terrains a fight lays later count too: Cloudkill 28, Stinking Cloud 30, a body 31 (Talonius' Curse c_terr.pas,
	# gdconsts.pas terrainInfo: cost 1, blocking 0; read only). Combat Chat 147, DOSBox (lab combat145 cen145a, the
	# centaurs B2E2): NESSA's AIM NEXT x5 reached centaur 9 standing in FAELAR's cloud at 27,12 (keys #552-557); ours'
	# cloud cells blocked the line and NEXT passed it by, her cloud fell on GARRET (a save drawn for another figure).
	for v in [28, 30, 31]:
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


static func _river(t: PackedByteArray, cls: int, roll: Callable) -> void:
	var chance := 0
	if cls & 0x20:
		chance = 35
	if cls & 0x10:
		chance = 75
	if _dice(roll, 1, 100) > chance:
		return
	var col := 34 - _dice(roll, 5, 4)
	while (col + 2) % 7 > 0:
		col -= 1
	var last := Battlefield.WIDTH - 1
	for row in Battlefield.HEIGHT:
		if col > last:
			continue
		_put(t, row, col, _dice(roll, 1, 2) + 59)
		if col < last:
			_put(t, row, col + 1, _dice(roll, 1, 2) + 61)
		if _dice(roll, 1, 20) == 1 and col < last:
			_put(t, row, col + 1, 64)
			if row < Battlefield.HEIGHT - 1:
				_put(t, row + 1, col + 1, 65)
		col += 1


static func _trees(t: PackedByteArray, cls: int, roll: Callable) -> void:
	if cls & 0x80:
		return
	var dens := 10
	if cls & 0x02:
		dens -= 5
	if cls & 0x04:
		dens -= 2
	if cls & 0x40:
		dens += 5
	if cls & 0x08:
		dens += 10
	for col in Battlefield.WIDTH:
		for row in range(1, Battlefield.HEIGHT):
			if not (_open(t, row, col) and _open(t, row - 1, col)):
				continue
			if dens < _dice(roll, 1, 100):
				continue
			if dens >= _dice(roll, 1, 100):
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
	if weight < -30:
		return
	elif weight <= 9:
		odds = [0, 0, 0, 30, 15]
	elif weight <= 29:
		odds = [0, 1, 5, 20, 10]
	elif weight <= 69:
		odds = [0, 2, 5, 10, 5]
	elif weight <= 89:
		odds = [10, 2, 10, 10, 1]
	elif weight <= 110:
		odds = [15, 5, 15, 10, 1]
	else:
		return
	# Each set: the dice's sides and the first terrain less one.
	var sets := [[2, 57], [2, 47], [4, 43], [3, 54], [4, 49]]
	for col in Battlefield.WIDTH:
		for row in Battlefield.HEIGHT:
			if not _open(t, row, col):
				continue
			var r := _dice(roll, 1, 100)
			var top := 0
			for k in 5:
				top += int(odds[k])
				if r <= top:
					_put(t, row, col, _dice(roll, 1, int(sets[k][0])) + int(sets[k][1]))
					break
