class_name Battlefield
extends RefCounted
## The combat grid: 50 x 25 cells of 24x24 tiles, built from the area map around the party.
##
## The original draws the battlefield in an oblique view. Each map square becomes a block of
## cells: one square east is 6 cells right; one square south is 5 cells down and 5 right, so
## walls running north-south appear as diagonals. The party's square sits at cells
## (21..27, 10..14); the 13 x 5 squares around it (6 each side, 2 north and south) are drawn.
## Within a square's block, rows 0-1 hold its north wall and corners, rows 2-4 its floor
## and west wall.
##
## A side of a square is open, a wall, or a doorway; a side counts as walled if either
## square says so. Beyond the map's edge everything is wall except east and west along the
## party's own row. Tile numbers index the area's combat tile set (DUNGCOM for dungeons
## and towns): 22 is bare floor; 5/10 are the two rows of an east-west wall; 4, 3, 13 make
## the diagonal of a north-south wall; 7/8 and 0 are door posts; the rest are corners.
##
## Checked against two fights in the Slums (13,1 facing west; 14,9 facing south): every
## visible tile matches the original's screen.
##
## Placement uses straightened coordinates: u = x - y, v = y. In (u, v) the grid is square:
## north is v - 1, east is u + 1, and a map square is 6 u by 5 v.

const WIDTH := 50
const HEIGHT := 25
const FLOOR := 22

const OPEN := 0
const WALL := 1
const DOOR := 3

const _DU := [0, 1, 0, -1]   # N E S W in map squares
const _DV := [-1, 0, 1, 0]

var cells := PackedByteArray()
var _map: GeoMap
var _px := 0
var _py := 0
## game.json "arena_door_corners" (Death Knights; Combat 227): a west door's north-west corner is tile 0 when the edges
## beyond it are open, as a west wall's (Pool, Curse and Silver keep 13), and a door on the east side of the square to
## the north with this square's north and east sides open is tile 7 (they keep 1). DOSBox combat227 arena_orig.txt:
## Kalaman's bazaar fight, the arena at DS:0xBD7A holds 1 (tile 0) at 0,0, 10,10, 34,10, 21,15, 8,20 and 14,20 and 8
## (tile 7) at 5,0 and 15,10; combat224 f/e230 draws tile 0 at 34,10 pixel for pixel; Talonius' Pools combatst.pas
## FillCornerNorthWest / FillCornerNorthEast the same, read only.
var _door_corners := false


static func build(map: GeoMap, px: int, py: int) -> Battlefield:
	var f := Battlefield.new()
	f._map = map
	f._px = px
	f._py = py
	f.cells.resize(WIDTH * HEIGHT)
	f.cells.fill(FLOOR)
	f._door_corners = bool(GameData.game().get("arena_door_corners", false))
	for dy in range(-2, 3):
		for dx in range(-6, 7):
			f._draw_square(dx, dy)
	return f


## Tiles a combatant can stand on (dungeon/town set): bare floor and the floor-side halves
## of walls and door posts. From the original's tile table as documented by Pilgrim's
## reconstruction (move cost 1; the rest cost 0xFF, impassable); the lab saw a character
## step onto a door post's base (tile 8) in the original.
## The original's ground table (DS:0x2744, 4 bytes a ground id: move cost (1, or 0xFF
## impassable), 0, sight (2 blocks), picture; read in the lab, Combat Chat 3) agrees, and adds
## ground 0x1E and 0x1F (pictures 0x26, 0x27: tiles 38 and 39, cost 1, see-through): 0x1F is a
## fallen party member's square (P40).
const WALKABLE := [4, 8, 10, 12, 14, 16, 22, 23, 34, 35, 36, 37, 38, 39]
## Silver Blades has no RANDCOM.DAX: its cloud, Cloudkill and body pictures are DUNGCOM's (game.json arena_pictures;
## Talonius' Silver Blades gdconsts.pas terrainInfo, magic.pas SpellStinkingCloud / SpellCloudkill, cbtmap.pas, read
## only: a cell holds a terrain number whose picture is one less; cells 26-30, pictures 25-29, cost 1, see-through).
## `walkable` adds those pictures to WALKABLE (P225, Combat 177).
var walk_more: Array = ((GameData.game().get("arena_pictures", {}) as Dictionary).get("walkable", []) as Array).map(func(v): return int(v))


## The game's picture for `key` (cloud, killcloud, body), Pool's `pool` when game.json has none.
static func picture(key: String, pool: int) -> int:
	return int((GameData.game().get("arena_pictures", {}) as Dictionary).get(key, pool))

## Clutter (GAME.OVR 0x0C5D2, read in side chat 2): when a fight starts, every bare floor cell
## (x 0..49, then y 0..24) rolls d100: 98 pebbles, 99 two stones, 100 a d100 of 1 and then
## d10 1-6 a bone, 7-10 a potted flower (all four walkable). The pictures are RANDCOM.DAX's
## first four (the original's tile ids 0x1A-0x1D, pictures 0x22-0x25: tiles 34-37 here).
## The original skips the 100 branch, with no more draws, when DS:0x84DC is 10: its copy of
## the area's ECL block (0x49F2; Combat Chat 5: 4:10, the graveyard's spectres, matched only so).
const CLUTTER := [34, 35, 36, 37]


## `roll` is the fight's die: roll.call(n) gives 1..n. `no_bones`: the area's block is 10.
func scatter(roll: Callable, no_bones: bool = false) -> void:
	for x in WIDTH:
		for y in HEIGHT:
			var i := y * WIDTH + x
			if cells[i] != FLOOR:
				continue
			var r: int = roll.call(100)
			if r == 98:
				cells[i] = CLUTTER[0]
			elif r == 99:
				cells[i] = CLUTTER[1]
			elif r == 100 and not no_bones and roll.call(100) == 1:
				cells[i] = CLUTTER[2] if roll.call(10) <= 6 else CLUTTER[3]


## Curse's dungeon field draws its floor decoration as it builds (game.json curse_decorate; Talonius' Curse
## combatst.pas BuildDungeonArena and DecorateCell, view3d.pas GetMapEvent, read only; Combat Chat 104): after each
## map square is drawn, in the build's order, a square that is enclosed (a solid side, no door, and no two opposite
## solid sides unless all four are) and whose map byte has 0x40 rolls d10 for each bare floor cell of its six
## (columns 2-3 plus rows 2-4 across, rows 2-4 down): 1-5 makes it ground 34 (cost 2), and then each bare floor
## cell beside it (north, east, south, west) rolls d10, 1-9 ground 35. A later square's floor draws over what lies
## in it. Off the map the byte comes from the edge's far side (column 16 reads 0, -1 reads 15) unless the area's
## block is 0 or 10.
## The dungeon arena isn't cleared first (combatst.pas: the wilderness build fills it, the dungeon build takes the
## memory as it comes), so a cell no square has drawn yet isn't floor: the cells past a square's own floor (its
## columns 6 and 7) and the neighbours in the next row of squares roll nothing. Seen in DOSBox (Combat Chat 106,
## Tilverton's bar fight from save B, tpseed 11111111): held at the first d10, the arena past the drawn squares held
## 0, 255 and other leftover bytes; the original drew 15 d10s (9,8: 4; 10,8: 8; 9,9: 3), ours with a floor fill 30;
## with this, all 47 draws to the first menu and the arena held after the build equal, cell for cell.
func rebuild_decorated(roll: Callable, block: int) -> void:
	cells.fill(0xFF)
	for dy in range(-2, 3):
		for dx in range(-6, 7):
			_draw_square(dx, dy)
			_decorate(dx, dy, roll, block)
	wild_cost = {34: 2}


const _NEXT := [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]


func _decorate(dx: int, dy: int, roll: Callable, block: int) -> void:
	var x := _px + dx
	var y := _py + dy
	var n := side(x, y, GeoMap.Side.NORTH)
	var e := side(x, y, GeoMap.Side.EAST)
	var s := side(x, y, GeoMap.Side.SOUTH)
	var w := side(x, y, GeoMap.Side.WEST)
	var enclosed := (n == WALL or e == WALL or s == WALL or w == WALL) \
			and (n != WALL or s != WALL or (e == WALL and w == WALL)) \
			and (e != WALL or w != WALL or (n == WALL and s == WALL)) \
			and n != DOOR and e != DOOR and s != DOOR and w != DOOR
	if not enclosed or (_map_event(x, y, block) & 0x40) == 0:
		return
	var o := square_origin(dx, dy)
	for i in [2, 3]:
		for j in [2, 3, 4]:
			var p := Vector2i(o.x + i + j, o.y + j)
			if not in_bounds(p.x, p.y) or cells[p.y * WIDTH + p.x] != FLOOR:
				continue
			if int(roll.call(10)) > 5:
				continue
			cells[p.y * WIDTH + p.x] = 34
			for d in _NEXT:
				var q: Vector2i = p + d
				if in_bounds(q.x, q.y) and cells[q.y * WIDTH + q.x] == FLOOR and int(roll.call(10)) <= 9:
					cells[q.y * WIDTH + q.x] = 35


func _map_event(x: int, y: int, block: int) -> int:
	var on := x >= 0 and y >= 0 and x < GeoMap.SIZE and y < GeoMap.SIZE
	if not on and (block == 0 or block == 10):
		return 0
	if x > 15:
		x = 0
	elif x < 0:
		x = 15
	if y > 15:
		y = 0
	elif y < 0:
		y = 15
	return _map.flag(x, y)


# --- The wilderness field (Combat Chat 30) -----------------------------------------------
#
# GAME.OVR 0xD8A2 builds the dungeon field (0xCDE1) when the view DS:0x49FA is 1 and the
# wilderness one (0xD785) otherwise (2-4: the bands 6:25, 7:26, 8:27). The field holds ground
# ids; ground 0x20-0x41 show WILDCOM.DAX block 1's pictures 0x00-0x21 and ground 0x17 its
# picture 0x16 (START.EXE's ground table DS:0x2744, 4 bytes an id: move cost 1 or 0xFF, 0,
# sight 0 or 2 (2 blocks the line walk 0x2FF74), picture). Cells here keep the picture, as
# for the dungeon: ground 0x17 and 0x36 (both "01 00 00 16") are both 22 = FLOOR.
# 0xD785: fill with 0x17; the terrain byte DS:0x465A = the overland map's byte at the party's
# band square (ECL 0x49C3 + the band's edge, 0x49C4; OverlandMap); then the river 0xD1AF, the
# trees 0xD2E4, the ground scatter 0xD46F, then the clutter 0xC5D1 (scatter above).

## Pictures a figure can stand on outdoors (cost 1): WILDCOM 4-7, 10-17, 20-22, 25-27, 32 and
## RANDCOM's six.
const WILD_WALKABLE := [4, 5, 6, 7, 10, 11, 12, 13, 14, 15, 16, 17, 20, 21, 22, 25, 26, 27, 32,
		34, 35, 36, 37, 38, 39]
## Pictures the line walk sees through outdoors (sight 0): the walkable ones and the river
## (18, 19) and the other impassable low ground (8, 9, 23, 24, 28).
const WILD_CLEAR := [4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24,
		25, 26, 27, 28, 32, 34, 35, 36, 37, 38, 39]

## GAME.OVR 0xCE75: the terrain byte's flags (a chain of range tests, run by the lab's
## combat30/ce75.py on every byte). 0x02 light woods, 0x04 woods, 0x08 forest, 0x10 / 0x20 a
## river's chance, 0x40 its own trees, 0x80 bare. Bytes no case covers (UNSET) leave the
## result a stack byte: see _flags.
const UNSET := [0x00, 0x05, 0x86, 0xBB, 0xF7, 0xF8, 0xF9, 0xFB, 0xFD, 0xFE, 0xFF]
const TERRAIN_FLAGS := [
	0x00, 0x01, 0x01, 0x03, 0x03, 0x00, 0x03, 0x03, 0x03, 0x03, 0x02, 0x02, 0x02, 0x02, 0x02, 0x02,   # 0x00
	0x02, 0x02, 0x02, 0x03, 0x03, 0x03, 0x02, 0x03, 0x03, 0x03, 0x02, 0x02, 0x02, 0x02, 0x02, 0x02,   # 0x10
	0x02, 0x02, 0x02, 0x02, 0x02, 0x04, 0x41, 0x05, 0x01, 0x01, 0x05, 0x01, 0x05, 0x44, 0x44, 0x40,   # 0x20
	0x40, 0x40, 0x40, 0x44, 0x44, 0x44, 0x44, 0x44, 0x44, 0x04, 0x48, 0x48, 0x48, 0x08, 0x08, 0x08,   # 0x30
	0x04, 0x48, 0x48, 0x44, 0x44, 0x44, 0x44, 0x44, 0x44, 0x44, 0x44, 0x44, 0x44, 0x44, 0x20, 0x01,   # 0x40
	0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x88, 0x88, 0x88, 0x88, 0x01, 0x01, 0x44, 0x44, 0x44,   # 0x50
	0x44, 0x44, 0x40, 0x40, 0x40, 0x40, 0x90, 0x90, 0x90, 0x90, 0x90, 0x90, 0x90, 0x80, 0x81, 0x81,   # 0x60
	0x81, 0x81, 0x90, 0x81, 0x81, 0x81, 0x81, 0x81, 0x81, 0x08, 0x08, 0x08, 0x08, 0x09, 0x28, 0x28,   # 0x70
	0x28, 0x28, 0x28, 0x28, 0x28, 0x28, 0x00, 0x08, 0x08, 0x08, 0x09, 0x08, 0x09, 0x08, 0x09, 0x09,   # 0x80
	0x08, 0x08, 0x08, 0x08, 0x09, 0x08, 0x09, 0x08, 0x08, 0x05, 0x04, 0x04, 0x04, 0x04, 0x04, 0x05,   # 0x90
	0x08, 0x08, 0x08, 0x88, 0x04, 0x04, 0x08, 0x08, 0x21, 0x21, 0x21, 0x21, 0x21, 0x21, 0x21, 0x21,   # 0xA0
	0x21, 0x21, 0x60, 0x60, 0x04, 0x14, 0x14, 0x14, 0x14, 0x11, 0x14, 0x00, 0x11, 0x11, 0x11, 0x11,   # 0xB0
	0x11, 0x14, 0x14, 0x14, 0x14, 0x14, 0x14, 0x14, 0x14, 0x02, 0x02, 0x02, 0x02, 0x02, 0x02, 0x02,   # 0xC0
	0x02, 0x12, 0x12, 0x12, 0x12, 0x12, 0x08, 0x08, 0x08, 0x18, 0x18, 0x18, 0x18, 0x18, 0x18, 0x18,   # 0xD0
	0x88, 0xA0, 0xA0, 0xA0, 0xA0, 0x28, 0x28, 0x28, 0x20, 0x20, 0xA0, 0xA0, 0xA0, 0xA0, 0x08, 0x04,   # 0xE0
	0x04, 0x01, 0x40, 0x04, 0x80, 0x20, 0x80, 0x00, 0x00, 0x00, 0x04, 0x00, 0x04, 0x00, 0x00, 0x00,   # 0xF0
]

var outdoors := false
## The outdoor pictures that can be stood on and seen across (Pool's by default; Curse's overland field sets its own
## from its terrain table: CurseWild, main chat 192).
var wild_walk: Array = WILD_WALKABLE
var wild_clear: Array = WILD_CLEAR
## Curse's overland field: each picture's terrain cost (the terrain table's first byte; a step costs it x 2, x 3
## diagonally). Empty: every ground costs 1 (Pool's fields; main chat 193).
var wild_cost: Dictionary = {}
## The picture of the ground a summoned figure gates in on (Pools' Monster Summoning: terrain exactly 23 in a dungeon,
## 69 outdoors; Talonius' Pools magic.pas SpellMonsterSummoning, read only). Pools' terrain table (GAME.EXE image
## 0xDD2E) gives picture 37 to 69 alone, and 22 to 23 and 54, which no Pools field builder places, so the picture
## decides. PoolsWild sets 37; every other field keeps FLOOR (Combat Chat 255).
var plain_ground := FLOOR
var _terrain := 0
var _ecl_4ab3 := 0
var _slot := 0      # an unset terrain's flags: the stack byte 0xCE75 reads (see _flags)


## The flags of the terrain byte (0xCE75 with its end, 0xD139): a bare terrain (0x80) counts
## as 0x01 instead while ECL word 0x4AB3 ([0x49D2] + 0x366) is 0xFF.
static func terrain_flags(terrain: int, ecl_4ab3: int) -> int:
	return _fix(TERRAIN_FLAGS[terrain & 0xFF], ecl_4ab3)


static func _fix(f: int, ecl_4ab3: int) -> int:
	if f & 0x80 and ecl_4ab3 == 0xFF:
		f = (f - 0x80) | 0x01
	return f


## 0xCE75 as each call site gets it. On an UNSET terrain byte (Player 21's lizard men, 7:26
## 25,27: 0xFD) it returns the word under its [bp-2], what the last call at the same stack depth
## left there (Combat Chat 30, the lab's combat30/wildunset.py: all of p21a2's setup draws):
## the river and trees routines (6 bytes of locals each) share a slot each dice call fills with
## its return offset (low byte: the river's d100 0x13, 5d4 0x26, d20 0xA1, d9 0xD3; the trees'
## d100 0xDB, d10 0xEE, d2 0x02, d3 0x2C), the scatter routine (8) finds in its first calls a
## byte with 0x80 set and 0x40 clear (the dice routine's saved bp: seen, the rest unknown) and
## at its k = 4 test its d4's return offset (0x55). The river's own calls find what came before
## the field (unknown): no river here. 0xD139's fix-up writes back into the slot.
func _flags(site: int) -> int:
	if not (_terrain in UNSET):
		return terrain_flags(_terrain, _ecl_4ab3)
	if site >= 0:
		_slot = site
	_slot = _fix(_slot, _ecl_4ab3)
	return _slot


## A die with its return offset's low byte (the unset terrain's slot in the river and trees).
func _die(roll: Callable, n: int, ret: int) -> int:
	_slot = ret
	return roll.call(n)


## Turns this field into the wilderness one (0xD785, before the clutter): `terrain` the byte
## under the band square, `ecl_4ab3` ECL word 0x4AB3, `roll` the fight's die (1..n).
func make_wild(terrain: int, ecl_4ab3: int, roll: Callable) -> void:
	outdoors = true
	wild_cost = {}
	_terrain = terrain & 0xFF
	_ecl_4ab3 = ecl_4ab3
	cells.fill(FLOOR)
	_river(roll)
	_trees(roll)
	_wild_scatter(roll)


## A cell's ground is open (ground table class 0x16: ground 0x17 or 0x36).
func _open(x: int, y: int) -> bool:
	return cells[y * WIDTH + x] == FLOOR


## Sets ground id g (0x20-0x41) at the flat index i (the original indexes y * 50 + x, so x 50
## is the next row's first cell; past the field's end nothing is written).
func _ground(i: int, g: int) -> void:
	if i >= 0 and i < cells.size():
		cells[i] = g - 0x20


## 0xD1AF: a river (ground 0x32 / 0x33, impassable, seen across) running down and right one
## cell a row from a start column 12, 19 or 26, with fords (0x34 / 0x35, 0xD168) where a d20
## comes up 1 and on the row after each; with no ford, one at row 16 - d9.
func _river(roll: Callable) -> void:
	var flags := _flags(0)
	var chance := 0
	if flags & 0x20:
		chance = 0x23
	if flags & 0x10:
		chance = 0x4B
	if _die(roll, 100, 0x13) > chance:
		return
	var x := 0x22
	_slot = 0x26         # 5d4: one call of the dice routine
	for k in 5:
		x -= roll.call(4)
	while (x + 2) % 7 > 0:
		x -= 1
	var start := x
	var fords := 0
	for y in 25:
		if x <= 0x31:
			_ground(y * WIDTH + x, 0x32)
			_ground(y * WIDTH + x + 1, 0x33)
			if _die(roll, 20, 0xA1) == 1 or fords & 1:
				_ground(y * WIDTH + x, 0x34)
				_ground(y * WIDTH + x + 1, 0x35)
				fords += 1
			x += 1
	if fords == 0:
		var y: int = 16 - _die(roll, 9, 0xD3)
		x = start + y
		_ground(y * WIDTH + x, 0x34)
		_ground(y * WIDTH + x + 1, 0x35)
		_ground((y + 1) * WIDTH + x + 1, 0x34)
		_ground((y + 1) * WIDTH + x + 2, 0x35)


## 0xD2E4: trees on two open cells one above the other; the density (d100 at most) 1, 3 for
## 0x04, 4 for 0x40, 7 for 0x08, none for 0x80 (later flags win).
func _trees(roll: Callable) -> void:
	var dens := 1
	if _flags(-1) & 0x04:
		dens = 3
	if _flags(-1) & 0x40:
		dens = 4
	if _flags(-1) & 0x08:
		dens = 7
	if _flags(-1) & 0x80:
		dens = 0
	for x in WIDTH:
		for y in range(1, HEIGHT):
			if not _open(x, y) or not _open(x, y - 1):
				continue
			if _die(roll, 100, 0xDB) > dens:
				continue
			var k: int = _die(roll, 10, 0xEE)
			k = 4 + _die(roll, 2, 0x02) if k > 8 else (k + 1) / 2
			if _flags(-1) & 0x40:
				k = 3 + _die(roll, 3, 0x2C)
			_ground(y * WIDTH + x, 0x1F + 4 + k)
			if k < 5:
				_ground((y - 1) * WIDTH + x, 0x1F + k)


## 0xD46F: each open cell draws a d255 for the ground's small things.
func _wild_scatter(roll: Callable) -> void:
	var flags := _flags(0x80)
	var a := 0
	var b := 6
	var c := 0x0F
	var d := 0x28
	var e := 0
	if flags & 0x02:
		c = 0x2D
		d = 0x0A
	if flags & 0x04:
		c = 0x19
	if flags & 0x40:
		d = 5
		e = 0x1E
	if flags & 0x80:
		a = 0x0F
		d = 0x19
		c = 0x0A
	for x in WIDTH:
		for y in HEIGHT:
			if not _open(x, y):
				continue
			var i := y * WIDTH + x
			var r: int = roll.call(255)
			if r <= a:
				var k: int = roll.call(4)
				if k == 4 and y > 0 and _open(x, y - 1):
					_ground(i - WIDTH, 0x41)
					_ground(i, 0x40)
				if k < 4:
					_ground(i, 0x3C + k)
			elif r <= a + b:
				_ground(i, 0x36 + roll.call(3))
			elif r <= a + b + c:
				_ground(i, 0x29 + roll.call(4))
			elif r <= a + b + c + e:
				_ground(i, 0x38 + (roll.call(10) - 1) / 3 + 1)
			elif r <= a + b + c + e + d:
				var k: int = roll.call(4)
				if k == 4 and not _flags(0x55) & 0x40:
					k = roll.call(3)
				_ground(i, 0x2D + k)


func walkable(x: int, y: int) -> bool:
	if outdoors:
		return tile(x, y) in wild_walk
	return tile(x, y) in WALKABLE or (not walk_more.is_empty() and tile(x, y) in walk_more)


## The line walk's test (0x2FF74: the ground's sight byte): as walkable but outdoors, where
## the river and some low ground block a step, not the view.
func see_through(x: int, y: int) -> bool:
	if outdoors:
		return tile(x, y) in wild_clear
	return walkable(x, y)


func tile(x: int, y: int) -> int:
	if x < 0 or y < 0 or x >= WIDTH or y >= HEIGHT:
		return -1
	return cells[y * WIDTH + x]


func in_bounds(x: int, y: int) -> bool:
	return x >= 0 and y >= 0 and x < WIDTH and y < HEIGHT


## Cell of the top-left of map square (party + dx, party + dy).
static func square_origin(dx: int, dy: int) -> Vector2i:
	return Vector2i(dx * 6 + dy * 5 + 21, dy * 5 + 10)


static func to_cell(u: int, v: int) -> Vector2i:
	return Vector2i(u + v, v)


static func to_uv(cell: Vector2i) -> Vector2i:
	return Vector2i(cell.x - cell.y, cell.y)


# --- Sides ------------------------------------------------------------------------------

func _own_side(x: int, y: int, side: int) -> int:
	if x < 0 or y < 0 or x >= GeoMap.SIZE or y >= GeoMap.SIZE:
		if y == _py and (side == GeoMap.Side.EAST or side == GeoMap.Side.WEST):
			return OPEN
		return WALL
	if _map.wall(x, y, side) == 0:
		return OPEN
	return DOOR if _map.door(x, y, side) != 0 else WALL


## A side as both squares see it. Outdoors there are no walls (the wilderness field has no map).
func side(x: int, y: int, s: int) -> int:
	if outdoors:
		return OPEN
	return map_side(x, y, s)


## A side as the map's walls give it, outdoors too (Curse's placement on its overland field: Placement).
func map_side(x: int, y: int, s: int) -> int:
	if _map == null:
		return OPEN
	return _own_side(x, y, s) | _own_side(x + _DU[s], y + _DV[s], (s + 2) % 4)


# --- Drawing a square -------------------------------------------------------------------

func _put(o: Vector2i, row: int, col: int, t: int) -> void:
	var x := o.x + col
	var y := o.y + row
	if in_bounds(x, y):
		cells[y * WIDTH + x] = t


func _draw_square(dx: int, dy: int) -> void:
	var x := _px + dx
	var y := _py + dy
	var o := square_origin(dx, dy)
	var n := side(x, y, GeoMap.Side.NORTH)
	var e := side(x, y, GeoMap.Side.EAST)
	var w := side(x, y, GeoMap.Side.WEST)

	# Floor, and the west wall as a diagonal (or door posts)
	for row in range(2, 5):
		for col in 6:
			_put(o, row, col, FLOOR)
	if w == WALL:
		for row in range(2, 5):
			_put(o, row, row - 1, 4)
			_put(o, row, row, 3)
			_put(o, row, row + 1, 13)
	elif w == DOOR:
		_put(o, 2, 1, 8)
		_put(o, 4, 5, 0)

	# North wall, middle
	var top := 5 if n == WALL else FLOOR
	var bottom := 10 if n == WALL else FLOOR
	for col in [3, 4]:
		_put(o, 0, col, top)
		_put(o, 1, col, bottom)

	# North-west corner: does anything else meet there?
	var nw_clear := side(x, y - 1, GeoMap.Side.WEST) == OPEN and side(x - 1, y, GeoMap.Side.NORTH) == OPEN
	var a: int
	if n == OPEN:
		a = FLOOR if w == OPEN else (13 if w == DOOR and not _door_corners else (0 if nw_clear else 13))
	elif w == OPEN:
		a = 15 if nw_clear else 5
	else:
		a = 18 if nw_clear else 2
	var b: int = {OPEN: FLOOR, DOOR: 17, WALL: 5}[n]
	var c: int
	if w == OPEN:
		c = FLOOR if n == OPEN else (16 if nw_clear else 10)
	elif w == DOOR:
		c = 20 if nw_clear else 7
	else:
		c = 1 if nw_clear else 3
	var d: int
	if w == WALL:
		d = {OPEN: 13, DOOR: 21, WALL: 6}[n]
	else:
		d = {OPEN: FLOOR, DOOR: 23, WALL: 10}[n]
	_put(o, 0, 1, a)
	_put(o, 0, 2, b)
	_put(o, 1, 1, c)
	_put(o, 1, 2, d)

	# North-east corner: the east side of the square to the north, and the north side of
	# the square to the east
	var ne := side(x, y - 1, GeoMap.Side.EAST)
	var en := side(x + 1, y, GeoMap.Side.NORTH)
	var f5: int
	var f6: int
	var g5: int
	var g6: int
	if n == OPEN:
		f5 = 4 if ne == WALL else FLOOR
		g5 = FLOOR
		if ne == OPEN:
			f6 = FLOOR
			g6 = FLOOR
		else:
			if ne == DOOR:
				f6 = 24 if (e == OPEN and en != OPEN) else (7 if e == OPEN and _door_corners else 1)
			elif e == OPEN:
				f6 = 11 if en != OPEN else 7
			else:
				f6 = 3
			if e != OPEN:
				g6 = 4
			else:
				g6 = 8 if en == OPEN else 12
	else:
		f5 = 15 if n == DOOR else 5
		g5 = 16 if n == DOOR else 10
		if e != OPEN:
			f6 = 9
			g6 = 14
		elif en != OPEN:
			f6 = 5
			g6 = 10
		else:
			f6 = 17 if ne == OPEN else 19
			g6 = 23
	_put(o, 0, 5, f5)
	_put(o, 0, 6, f6)
	_put(o, 1, 5, g5)
	_put(o, 1, 6, g6)


## The terrain cost of cell (x, y): Curse's overland field by its picture (CurseWild), else 1 (main chat 193).
func ground_cost(x: int, y: int) -> int:
	if wild_cost.is_empty() or not in_bounds(x, y):
		return 1
	return int(wild_cost.get(tile(x, y), 1))
