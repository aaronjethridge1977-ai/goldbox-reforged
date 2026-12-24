class_name Automap
extends Control
## QoL (decided 2026-11-11): the automap. A mini-map in the corner of the walking screen
## (M opens and closes it) and a full map of the area (F), both showing only squares the
## party has stood on, with their walls and doors; the party is an arrow. It can be turned
## off for good in SETTINGS (start menu). The original's own AREA view is separate and stays
## as the original has it (off where ECL 0x49FB is set).
##
## Visited squares are kept per map (GEO file and block) and saved with quick saves: a byte a square, 1 walked,
## and bit 1 << (side + 1) for each side (0 N, 1 E, 2 S, 3 W) the party has stepped across.
## P100 (Jeremy's Q37 B1, 2026-11-24): a door mark only on a side the party has stepped through; every other
## door-bit side draws as the wall the 3D view shows (the map's door bits can't tell a secret door: Kuto's Well's
## 5,8 N showed a door the party couldn't use; the original's AREA draws no door marks at all).
## P118 (Jeremy, 2026-11-26 08:04-08:38; Combat Chat 67): a door mark once the side has appeared as a door in the
## 3D view, an opening mark once it has appeared as an archway or opening; area exits as doors once seen or used.
## What a picture shows is content (content/poolrad/wall_marks.json: D door, A opening, W wall, by WALLDEF block):
## neither the door bits (secret doors: a wall picture with door bits) nor passability (graves, trees and grass are
## passable; many door and arch pictures on the city's edges are not) can tell it. Each side the view draws is
## recorded as it is drawn (seen_kinds: 2 bits a side, 1 door, 2 opening; saved beside the visited squares under
## "<map key>#s"); a side stepped through with door bits (P100's) and a map edge the party left the area by
## (an exit used) draw as doors too. Secret doors, a wall picture in the view, stay walls until stepped through or
## until the game's text says one was found (P236, note_text).
##
## The look (Jeremy, 2026-11-16 20:55, from Combat Chat 15's mockups M2 and F1, the original's own AREA view
## as the model): drawn on the game's 320 x 200 grid with the game's own rope, gold blocks and font. The
## mini-map is a roped window in the bottom-right corner under the party list (its bottom and right ropes the
## screen's own, gold blocks at the joints), as tall as the party leaves room (6 members: 9 x 5 squares, 7 or 8:
## 9 x 3); the full map a roped screen with the area's name and ESC CLOSES on row 24. Squares walked are filled
## dark grey, the rest black; walls white, two pixels across the square edge (as AREA draws them), doors a
## brown stretch in the middle; the party the red arrow of the earlier parchment map (Jeremy, 21:00).

const SETTINGS_KEY := "automap"
const MINI_CELL := 8            # game pixels a square on the mini-map (the original AREA's size)
const FULL_CELL := 10           # on the full map: 16 x 16 squares = 160 x 160
const MINI_COLS := 9
const FLOOR := Color8(85, 85, 85)          # EGA dark grey
const WALL := Color8(255, 255, 255)
const DOOR := Color8(170, 85, 0)           # EGA brown
const ARROW := Color8(176, 32, 24)
const ARROW_LIGHT := Color8(232, 72, 48)
## The party, facing west ('R' red, 'H' highlight); turned for the other directions (the parchment map's).
const ARROW_W := ["....RR...", "..RRR....", ".RRHRRRRR", "RRRHHHHHR", ".RRHRRRRR", "..RRR....", "....RR..."]

var enabled := true             # the setting
var mini_open := true
var party_rows := 6          # members in the party list (main sets it): the mini-map stays below them
var full_open := false
var visited := {}               # map key -> PackedByteArray(256)
var seen_kinds := {}            # map key -> PackedByteArray(256): per square, 2 bits a side (1 door, 2 opening) seen in the view
var map: GeoMap
var map_key := ""
var pos := Vector2i.ZERO
var facing := 0
var title := ""
## P232 (Jeremy 2026-12-19, (a): one stitched map; Combat 179): an area that folds a larger place onto one map block
## (Silver Blades' ruins: GEO1 block 32, whose doors jump across the block while the place line moves one square) keeps
## its walked squares by the place line's square: each holds the map square walked there and the sides stepped across,
## and the full and mini maps draw them at those squares (game.json automap_stitch: {"<GEO file>:<block>": {}};
## status_cells x and y). A step, or a door's jump, moves the party one square the way it went; the place line's cells,
## read while no script runs, set the square outright (arrivals, a script's move).
var read_cell: Callable = Callable()   # (address, settled) -> the script cell, or -1 (settled: only while no script runs)
var stitched := {}                    # area key -> {Vector2i place-line square: map square index | sides crossed << 8}
var world := Vector2i.ZERO            # the party's place-line square in a stitched area
var world_ok := false
var _world_new := false               # the last step added world's entry (a settled reading elsewhere moves it)
var _steady := []
var _steady_n := 0
const WORLD_SUFFIX := "#w"

static func load_enabled() -> bool:
	var c := ConfigFile.new()
	if c.load(GameData.SETTINGS_PATH) != OK:
		return true
	return bool(GameData.setting(c, SETTINGS_KEY, true))


static func save_enabled(on: bool) -> void:
	var c := ConfigFile.new()
	c.load(GameData.SETTINGS_PATH)
	GameData.set_setting(c, SETTINGS_KEY, on)
	c.save(GameData.SETTINGS_PATH)


## Whether the walking screen is showing (set by the game); checked every frame.
var gate: Callable = Callable()


var _g: GameScreen                 # the overlay: a transparent 320 x 200 picture over the game's


func _ready() -> void:
	_live = self
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	enabled = load_enabled()
	_g = GameScreen.new()
	_g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_g)


func _process(_delta: float) -> void:
	var show := enabled and gate.is_valid() and bool(gate.call())
	if show != visible:
		visible = show
		queue_redraw()
	elif show:
		_learn_world()
		# The party can grow while the window shows (an NPC joins, a save with 7 or 8 loads): _draw repaints
		# only when what it shows changed, the party's size included (Combat Chat 32: an 8-member save kept the
		# 6-member window over members 7 and 8).
		queue_redraw()
	if not show:
		full_open = false
		# _draw doesn't run while hidden: the place line no longer makes room for the window (Combat Chat 58: the
		# camp drew CAMPING above the time; DOSBox "E 17:04 CAMPING" on one row).


## Where the party is now; marks the square visited. `walls`: the 3D view's pictures when the view has just been
## drawn from here (its door and opening sides are recorded as seen), else null.
func place(m: GeoMap, key: String, at: Vector2i, dir: int, name: String, walls: WallSet = null) -> void:
	var stitch := _stitch_cfg(key)
	var part := _stitch_part(key) if stitch else ""
	key = _area_key(key, name) + part
	var from := pos
	var from_facing := facing
	var same_area := _page_base(map_key) == key
	if stitch:
		pass     # one page: the place line's squares keep its parts apart
	elif same_area and at != from and STEPS.find(at - from) < 0:
		if _lone(map_key, from):
			# P215: a page holding nothing but the square jumped from (an arrival a script moves on at once) opens no
			# page of its own: the jump stays on it, or goes to the page holding its square.
			var held := _page_for(key, at, false)
			key = held if _holds(held, at) else map_key
		else:
			key = _page_for(key, at, true)        # a jump within the area (stairs, a script's move)
	elif same_area:
		key = map_key
		if at != from:
			_join_page(key, at)
	else:
		key = _page_for(key, at, false)
		if _lone(key, at):
			# P215 (Jeremy, Curse's Burial Glen: back from the ruins the map showed one square): an arrival onto a page
			# that holds only that square joins the page holding a walked square beside it (a save from before keeps
			# such a split: the glen's first page held its arrival square alone, its walked streets went on ~2).
			for st in STEPS:
				var n: Vector2i = at + st
				var other := _page_for(key, n, false)
				if other != key and _holds(other, n):
					_join_page(other, at)
					key = other
					break
	var same := map_key == key
	if not same_area and map != null and visited.has(map_key) and _inside(from):
		# Leaving an area: a step off the map's edge is an exit used (a door mark on that side).
		var out: Vector2i = from + STEPS[facing]
		if not _inside(out) and map.wall(from.x, from.y, facing) == 0:
			_mark_seen(map_key, from, facing, KIND_DOOR)
	map = m
	map_key = key
	pos = at
	facing = dir
	title = name
	if not visited.has(key):
		var b := PackedByteArray()
		b.resize(256)
		visited[key] = b
	if at.x >= 0 and at.x < 16 and at.y >= 0 and at.y < 16:
		visited[key][at.y * 16 + at.x] |= 1
		var side := STEPS.find(at - from)
		if same and side >= 0 and from.x >= 0 and from.x < 16 and from.y >= 0 and from.y < 16:
			visited[key][from.y * 16 + from.x] |= 2 << side
			visited[key][at.y * 16 + at.x] |= 2 << ((side + 2) % 4)
	if walls != null:
		_walls_now = walls
		_record_view(m, key, at, dir, walls)
	if stitch:
		if not same_area:
			world_ok = false      # the cells set the square once the arrival's script is done
		elif world_ok and at != from:
			var side := STEPS.find(at - from)
			var d := side if side >= 0 else from_facing      # a door's jump: one square the way the party faced
			# P233: the way taken on the place line's squares is the map's turned by the zone left (its entry's turn).
			var q := _turn_at(world)
			var wd := (d + q) % 4
			_world_mark(world, from, 2 << wd, q)
			world += STEPS[wd]
			_world_new = not (stitched.get(key, {}) as Dictionary).has(world)
			_world_mark(world, at, 2 << ((wd + 2) % 4), q)
		elif world_ok:
			_world_mark(world, at, 0, _turn_at(world))
	queue_redraw()


## Whether `geo_key`'s area draws stitched (P232).
func _stitch_cfg(geo_key: String) -> bool:
	var cfg = GameData.game().get("automap_stitch", {})
	return cfg is Dictionary and (cfg as Dictionary).has(geo_key) and read_cell.is_valid()


## P239 (the desk, 2026-12-22: Silver Blades' mines showed only the party's square): one map block can hold several
## stitched places told apart by a script cell (the mines' levels 1-9 and the Temple Level all load GEO2 block 49, each
## starting at place-line square 50,50; the lift's ECL2.48 sets the level in 0x4C69). A stitch entry's "part_cell" keeps
## each value of that cell on its own page ("@<value>" after the area key); "" for none.
func _stitch_part(geo_key: String) -> String:
	var cfg = GameData.game().get("automap_stitch", {})
	var entry = (cfg as Dictionary).get(geo_key, {}) if cfg is Dictionary else {}
	if not entry is Dictionary or not (entry as Dictionary).has("part_cell"):
		return ""
	var v := int(read_cell.call(String(entry["part_cell"]).hex_to_int(), false))
	return "" if v < 0 else "@%d" % v


## Records map square `sq` at place-line square `w` of the area shown, with `sides` (2 << side, the place line's sides)
## crossed and `q`, the zone's turn (bits 16-17; P233).
func _world_mark(w: Vector2i, sq: Vector2i, sides: int, q: int) -> void:
	if not _inside(sq):
		return
	if not stitched.has(map_key):
		stitched[map_key] = {}
	var cells: Dictionary = stitched[map_key]
	var v := int(cells.get(w, -1))
	var i := sq.y * 16 + sq.x
	if v < 0 or v & 0xFF != i:
		v = i | 1 << 8           # a square walked (bit 0 of the sides), or another map square found there: start again
	cells[w] = (v & ~(3 << 16)) | sides << 8 | (q & 3) << 16


## P233 (the desk, 2026-12-20: the ruins' "74,26 W" with the arrow up): each zone of a stitched area is its map turned
## by the place line's facing cell (status_cells facing, the game's 0x4CFF) in quarter turns: ECL1.32's step script moves
## the place line's square by the party's map facing plus that cell (its on-move, 87A5-87F6: N, E, S, W) and a door
## between zones turns the party's map facing by the difference (85F7-8621). The full and mini maps draw each square's
## walls, doors and the arrow turned by it, so they agree with the place line.
func _turn_now() -> int:
	var sc: Dictionary = GameData.game().get("status_cells", {})
	if sc.is_empty() or not sc.has("facing") or not read_cell.is_valid():
		return 0
	var f := int(read_cell.call(String(sc["facing"]).hex_to_int(), false))
	return 0 if f < 0 else f & 3


## The turn kept with place-line square `w` (its entry), else the cell's now.
func _turn_at(w: Vector2i) -> int:
	var v := int((stitched.get(map_key, {}) as Dictionary).get(w, -1))
	return (v >> 16) & 3 if v >= 0 else _turn_now()


## P232: while no script runs the place line's cells are the party's square; a reading must hold for 3 frames. One that
## differs from `world` sets it (and moves the entry the last step added there).
func _learn_world() -> void:
	if not stitched.has(map_key) and not _stitch_cfg(map_key.get_slice("|", 0).get_slice("@", 0)):
		return
	var sc: Dictionary = GameData.game().get("status_cells", {})
	if sc.is_empty():
		return
	var x := int(read_cell.call(String(sc["x"]).hex_to_int(), true))
	var y := int(read_cell.call(String(sc["y"]).hex_to_int(), true))
	if x < 0 or y < 0 or x & 0xFF == 255:
		_steady = []
		return
	var w := Vector2i(x & 0xFF, y & 0xFF)
	var q := _turn_now()
	var sample := [map_key, pos, w, q]
	if sample != _steady:
		_steady = sample
		_steady_n = 0
		return
	_steady_n += 1
	if _steady_n != 3 or (world_ok and w == world and _turn_at(world) == q):
		return
	if world_ok and w != world and _world_new and stitched.has(map_key):
		(stitched[map_key] as Dictionary).erase(world)
	world = w
	world_ok = true
	_world_new = false
	_world_mark(world, pos, 0, q)
	queue_redraw()


## Whether the area shown draws stitched now (its party square known).
func _stitched_now() -> bool:
	return world_ok and stitched.has(map_key)


## What the map shows at `w`: [key, map square, sides crossed], or [] for nothing. Stitched (P232): `w` is a place-line
## square; else the map's own square on the page shown.
func _at(w: Vector2i, st: bool) -> Array:
	if st:
		var v := int((stitched[map_key] as Dictionary).get(w, -1))
		return [] if v < 0 else [map_key, Vector2i((v & 0xFF) % 16, (v & 0xFF) / 16), (v >> 8) & 0xFF, (v >> 16) & 3]
	if not seen(w.x, w.y):
		return []
	return [map_key, w, int((visited[map_key] as PackedByteArray)[w.y * 16 + w.x]), 0]


## P182 (Jeremy, 0.1.9, Curse: the Thieves' Guild's map showed Tilverton's walked streets): two areas can draw one GEO
## map (Curse's ECL2 blocks 1 and 2, Tilverton and the guild, both LOAD_AREA_MAP 1,2), so the walked squares are kept
## per area as the title is: "<GEO file>:<block>|<area name>". A save from before keeps its squares under the GEO key
## alone: the first area to use it takes a copy (the others sharing the map too), new steps go to each area's own.
func _area_key(key: String, name: String) -> String:
	if name == "":
		return key
	var k := "%s|%s" % [key, name]
	if not visited.has(k) and visited.has(key):
		visited[k] = (visited[key] as PackedByteArray).duplicate()
		if seen_kinds.has(key):
			seen_kinds[k] = (seen_kinds[key] as PackedByteArray).duplicate()
	return k


## P197 / P185 (the desk, Curse's Wizard's Tower roof: the roof's map showed a walked square from another floor): one
## GEO map can hold several places the party only reaches by a jump (the tower's floors and its roof share ECL5 block 51
## and its map), so the walked squares go on pages: a move within the area that isn't one step goes to the page that
## already holds the square it lands on, else to a new page ("<area key>~<n>", n from 2); entering the area takes the
## page holding the square, else the first. A step always stays on its page. (Combat Chat 153, the Lead's 18:17.)
const PAGE_MARK := "~"


static func _page_base(k: String) -> String:
	return k.get_slice(PAGE_MARK, 0)


func _pages(base: String) -> Array[String]:
	var out: Array[String] = []
	if visited.has(base):
		out.append(base)
	for k in visited:
		if String(k).begins_with(base + PAGE_MARK):
			out.append(String(k))
	return out


func _page_for(base: String, at: Vector2i, jump: bool) -> String:
	var n := 1
	for k in _pages(base):
		if _inside(at) and (visited[k] as PackedByteArray)[at.y * 16 + at.x] & 1 != 0:
			return k
		if k != base:
			n = maxi(n, int(k.get_slice(PAGE_MARK, 1)))
	if not jump or not _inside(at) or not visited.has(base):
		return base
	return "%s%s%d" % [base, PAGE_MARK, n + 1]


func _holds(k: String, at: Vector2i) -> bool:
	return _inside(at) and visited.has(k) and (visited[k] as PackedByteArray)[at.y * 16 + at.x] & 1 != 0


## Whether page `k` holds the square `at` and nothing else.
func _lone(k: String, at: Vector2i) -> bool:
	if not _holds(k, at):
		return false
	var b: PackedByteArray = visited[k]
	for i in 256:
		if i != at.y * 16 + at.x and b[i] & 1 != 0:
			return false
	return true


## A step onto a square walked on another page of the area joins the two (a square has one set of walls, so it is the
## same place: a short scripted move inside one floor doesn't leave its map split).
func _join_page(key: String, at: Vector2i) -> void:
	if not _inside(at):
		return
	for k in _pages(_page_base(key)):
		if k == key or (visited[k] as PackedByteArray)[at.y * 16 + at.x] & 1 == 0:
			continue
		var a: PackedByteArray = visited[key]
		var b: PackedByteArray = visited[k]
		for i in 256:
			a[i] |= b[i]
		visited[key] = a
		if seen_kinds.has(k):
			if not seen_kinds.has(key):
				seen_kinds[key] = (seen_kinds[k] as PackedByteArray).duplicate()
			else:
				var sa: PackedByteArray = seen_kinds[key]
				var sb: PackedByteArray = seen_kinds[k]
				for i in 256:
					sa[i] |= sb[i]
				seen_kinds[key] = sa
			seen_kinds.erase(k)
		visited.erase(k)


const KIND_DOOR := 1
const KIND_OPENING := 2
## The loaded game's marks: GameData.content_file("wall_marks.json") (Pool: res://content/poolrad/wall_marks.json).
const MARKS_FILE := "wall_marks.json"
static var _marks := {}            # "file:block" -> "AWAWD..."
static var _marks_loaded := false


## What wall picture `w` (a WallSet entry) shows: KIND_DOOR, KIND_OPENING or 0 (a wall).
static func picture_kind(w: Dictionary) -> int:
	if not _marks_loaded:
		_marks_loaded = true
		var f := FileAccess.open(GameData.content_file(MARKS_FILE), FileAccess.READ)
		if f != null:
			var d = JSON.parse_string(f.get_as_text())
			if d is Dictionary and d.get("walls") is Dictionary:
				_marks = d["walls"]
	if not w.has("src"):
		return 0
	var src: Vector3i = w["src"]
	var row := String(_marks.get("%d:%d" % [src.x, src.y], ""))
	if src.z >= row.length():
		return 0
	return {"D": KIND_DOOR, "A": KIND_OPENING}.get(row[src.z], 0)


static func _inside(p: Vector2i) -> bool:
	return p.x >= 0 and p.y >= 0 and p.x < 16 and p.y < 16


## P236 (desk 2026-12-22 09:35; Combat Chat 195): a secret door the game's text says was found draws as a door from
## then on, not only once stepped through; all three games. The scripts say it in their own words, the side after it
## or in a second PRINT: Pool "A SECRET DOOR IS FOUND " + IN FRONT OF YOU. / TO YOUR LEFT. / BEHIND YOU. / TO YOUR RIGHT.
## (ECL5 block 7) or "YOU FIND A SECRET DOOR IN THE " + the wall (ECL8 block 29); Curse "YOU FOUND (FIND) A SECRET
## DOOR TO THE " + NORTH. (ECL2 blocks 3-4, ECL4 block 33); Silver Blades "YOU HAVE FOUND A SECRET DOOR TO THE SOUTH!"
## (ECL1 block 34, ECL3 block 99). A hint (SKULLCRUSHER's "THERE'S A SECRET DOOR ...") marks nothing. With no side
## named, the party's square's sides with door bits drawn as a wall (the secret doors: see the header), else the side
## faced. KIND_FOUND keeps its mark when the view draws the side as the wall it still is.
const KIND_FOUND := 3
static var _found_re: RegEx
static var _side_re: RegEx
static var _rel_re: RegEx
var _walls_now: WallSet = null       # the last view's pictures (place)


## The message box's text as it changes (main), with the party's square and facing.
func note_text(text: String, at: Vector2i, dir: int) -> void:
	if map == null or not _inside(at):
		return
	if _found_re == null:
		_found_re = RegEx.create_from_string("(?:FIND|FOUND) A SECRET DOOR|A SECRET DOOR IS FOUND")
		_side_re = RegEx.create_from_string("SECRET DOOR (?:TO|IN|ON) THE (NORTH|EAST|SOUTH|WEST)\\b")
		_rel_re = RegEx.create_from_string("SECRET DOOR IS FOUND\\s*(IN FRONT OF YOU|TO YOUR RIGHT|BEHIND YOU|TO YOUR LEFT)")
	var t := text.to_upper()
	if _found_re.search(t) == null:
		return
	var sides: Array[int] = []
	var named := _side_re.search(t)
	var rel := _rel_re.search(t)
	if named != null:
		sides.append(["NORTH", "EAST", "SOUTH", "WEST"].find(named.get_string(1)))
	elif rel != null:
		sides.append((dir + ["IN FRONT OF YOU", "TO YOUR RIGHT", "BEHIND YOU", "TO YOUR LEFT"].find(rel.get_string(1))) % 4)
	elif t.ends_with(" ") or t.strip_edges().ends_with(" THE"):
		return       # the side comes in the next PRINT
	else:
		for side in 4:
			if map.wall(at.x, at.y, side) == 0 or map.door(at.x, at.y, side) == 0:
				continue
			var w := map.wall(at.x, at.y, side)
			if _walls_now != null and w <= _walls_now.walls.size() and picture_kind(_walls_now.walls[w - 1]) != 0:
				continue
			sides.append(side)
		if sides.is_empty():
			sides.append(dir)
	for side in sides:
		if map.wall(at.x, at.y, side) == 0 or seen_kind_at(map_key, at, side) != 0:
			continue
		_mark_seen(map_key, at, side, KIND_FOUND)
		var n: Vector2i = at + STEPS[side]
		if _inside(n) and map.wall(n.x, n.y, (side + 2) % 4) != 0 and seen_kind_at(map_key, n, (side + 2) % 4) == 0:
			_mark_seen(map_key, n, (side + 2) % 4, KIND_FOUND)
		queue_redraw()


func _mark_seen(key: String, sq: Vector2i, side: int, kind: int) -> void:
	if not seen_kinds.has(key):
		var b := PackedByteArray()
		b.resize(256)
		seen_kinds[key] = b
	var i := sq.y * 16 + sq.x
	seen_kinds[key][i] = (seen_kinds[key][i] & ~(3 << (side * 2))) | (kind << (side * 2))


## The sides the 3D view drew from `at` facing `dir` (DungeonView's slots; off the map the view reads nothing
## the automap draws): each door or opening picture is recorded; a side now drawn as a wall clears its mark
## (a script changed it).
func _record_view(m: GeoMap, key: String, at: Vector2i, dir: int, walls: WallSet) -> void:
	var right := (dir + 1) % 4
	for cells in DungeonView.SLOT_CELLS:
		for c in cells:
			var sq: Vector2i = at + STEPS[dir] * int(c[0]) + STEPS[right] * int(c[1])
			if not _inside(sq):
				continue
			var side: int = [dir, (dir + 3) % 4, right][int(c[2])]
			var w := m.wall(sq.x, sq.y, side)
			var kind := 0
			if w > 0 and w <= walls.walls.size():
				kind = picture_kind(walls.walls[w - 1])
			if kind == 0 and seen_kind_at(key, sq, side) == KIND_FOUND:
				continue     # P236: a found secret door still shows its wall picture
			if kind != 0 or (seen_kinds.has(key) and seen_kind_at(key, sq, side) != 0):
				_mark_seen(key, sq, side, kind)


func seen_kind_at(key: String, sq: Vector2i, side: int) -> int:
	if not seen_kinds.has(key) or not _inside(sq):
		return 0
	return (seen_kinds[key][sq.y * 16 + sq.x] >> (side * 2)) & 3


const STEPS := [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]   # a step across side 0-3


## Has the party stepped across this side of the square?
func crossed(x: int, y: int, side: int) -> bool:
	if x < 0 or y < 0 or x > 15 or y > 15 or not visited.has(map_key):
		return false
	return visited[map_key][y * 16 + x] & (2 << side) != 0


func seen(x: int, y: int) -> bool:
	if x < 0 or y < 0 or x > 15 or y > 15 or not visited.has(map_key):
		return false
	return visited[map_key][y * 16 + x] != 0


## For quick saves: {key: "0101..."} as hex strings.
func to_save() -> Dictionary:
	var out := {}
	for k in visited:
		out[k] = (visited[k] as PackedByteArray).hex_encode()
	for k in seen_kinds:
		out[k + SEEN_SUFFIX] = (seen_kinds[k] as PackedByteArray).hex_encode()
	for k in stitched:
		var parts := PackedStringArray()
		for w in stitched[k]:
			parts.append("%d,%d,%d" % [(w as Vector2i).x, (w as Vector2i).y, int(stitched[k][w])])
		out[k + WORLD_SUFFIX] = ";".join(parts)
	return out


const SEEN_SUFFIX := "#s"


func from_save(d: Dictionary) -> void:
	visited.clear()
	seen_kinds.clear()
	stitched.clear()
	world_ok = false
	# P246 (the desk, 2026-12-24: Silver Blades' quick save then load drew another place's walls until a step): the
	# place line's reading must count again, or one held from before the load (the same square) never reaches 3.
	_steady = []
	_steady_n = 0
	for k in d:
		if String(k).ends_with(WORLD_SUFFIX):
			var cells := {}
			for part in String(d[k]).split(";", false):
				var v := part.split(",")
				if v.size() == 3:
					cells[Vector2i(int(v[0]), int(v[1]))] = int(v[2])
			stitched[String(k).trim_suffix(WORLD_SUFFIX)] = cells
		elif String(k).ends_with(SEEN_SUFFIX):
			seen_kinds[String(k).trim_suffix(SEEN_SUFFIX)] = String(d[k]).hex_decode()
		else:
			visited[k] = String(d[k]).hex_decode()


var _shown := ""                   # what the overlay shows now: it is repainted only when this changes
## P78: GameScreen.draw_walk moves SEARCH (and a long line's time) above the mini-map's window while it is up.
## P187 (Jeremy, Curse: "W 14:20 SEAR" with the window up in a Tilverton building): the walking screen asked a flag the
## window's last repaint set, and the window repaints a frame after the walking screen is drawn: after a camp, a shop, a
## picture or the full map the line was drawn for the window's old state and kept until the next step. mini_up() asks
## the window's own test now. mini_blocked: a screen drawing the walking layout under its own (the shop, the temple,
## the camp's menu) keeps the line whole.
static var mini_blocked := false
static var _live: Automap = null


static func mini_up() -> bool:
	if mini_blocked or _live == null or not is_instance_valid(_live):
		return false
	return _live._mini_fits()


## Whether the mini-map's window is drawn now (or at this frame's repaint).
func _mini_fits() -> bool:
	if not (enabled and map != null and gate.is_valid() and bool(gate.call())):
		return false
	return mini_open and not full_open and _mini_top() <= 12


## The window's top rope: under the last party row, row 10 at the highest.
func _mini_top() -> int:
	return maxi(4 + maxi(party_rows, 6), 10)


func _exit_tree() -> void:
	if _live == self:
		_live = null


func _draw() -> void:
	if _g == null:
		return
	var what := "%s|%s|%s|%s|%d|%s|%d|%s|%s|%d" % [enabled and map != null and visible, full_open, mini_open,
		map_key, party_rows, pos, facing, title, visited.get(map_key, PackedByteArray()).hex_encode() + seen_kinds.get(map_key, PackedByteArray()).hex_encode(),
		map.get_instance_id() if map != null else 0] + ("|%s|%s" % [world, stitched[map_key]] if _stitched_now() else "")
	if what == _shown:
		return
	_shown = what
	_g.img.fill(Color(0, 0, 0, 0))
	# Combat 220 (Death Knights, the High Clerist's Tower: NPC_ADD 74 puts SIR DURFEY on row 10, the window moves to row
	# 11): the frame's cells from the last paint go too, or a new rope cell draws its old neighbour again (GameScreen.tile
	# joins neighbours) and row 10's rope stayed over DURFEY's AC and HP.
	_g._fixed_cells.clear()
	if enabled and map != null and visible:
		if full_open:
			_draw_full()
		elif mini_open:
			_draw_mini()
	_g.update()


## The mini-map's window: cols 29-39, its top rope under the last party row, the bottom rope row 16.
func _draw_mini() -> void:
	var top := _mini_top()        # the first free row under the list
	if top > 12:
		return
	_rope_box(29, top, 39, 16)
	var inner := Rect2i(30 * 8, (top + 1) * 8, 9 * 8, (15 - top) * 8)
	_g.img.fill_rect(inner, Color.BLACK)
	var rows := inner.size.y / MINI_CELL
	if rows % 2 == 0:
		rows -= 1
	var origin := inner.position + Vector2i((inner.size.x - MINI_COLS * MINI_CELL) / 2, (inner.size.y - rows * MINI_CELL) / 2)
	var st := _stitched_now()
	var at := world if st else pos
	_paint(origin, MINI_CELL, at - Vector2i(MINI_COLS / 2, rows / 2), Vector2i(MINI_COLS, rows), inner, st)


## The full map: a roped screen, the area's name on row 1, the 16 x 16 squares, ESC CLOSES on row 24.
func _draw_full() -> void:
	_g.img.fill(Color.BLACK)
	_rope_box(0, 0, 39, 23)
	var name := title.substr(0, 38)
	_g.text((40 - name.length()) / 2, 1, name, GameScreen.YELLOW)
	if not _stitched_now():
		var origin := Vector2i((320 - 16 * FULL_CELL) / 2, 16 + (168 - 16 * FULL_CELL) / 2)
		_paint(origin, FULL_CELL, Vector2i.ZERO, Vector2i(16, 16), Rect2i(8, 16, 304, 168))
	else:
		_draw_stitched()
	_g.text(0, 24, "ESC", GameScreen.WHITE)
	_g.text(4, 24, "CLOSES", GameScreen.GREEN)


## P232: the stitched area's walked squares, every zone with a known offset, at the size that fits them (10 pixels a
## square down to 4); past that the party's part, centred on it.
func _draw_stitched() -> void:
	var lo := world
	var hi := world
	for w in stitched[map_key]:
		lo = Vector2i(mini(lo.x, (w as Vector2i).x), mini(lo.y, (w as Vector2i).y))
		hi = Vector2i(maxi(hi.x, (w as Vector2i).x), maxi(hi.y, (w as Vector2i).y))
	var clip := Rect2i(8, 16, 304, 168)
	var n := hi - lo + Vector2i.ONE
	var cell := clampi(mini(clip.size.x / maxi(n.x, 1), clip.size.y / maxi(n.y, 1)), 4, FULL_CELL)
	var fit := Vector2i(clip.size.x / cell, clip.size.y / cell)
	var first := lo
	var at := world
	for a in 2:
		if n[a] > fit[a]:
			first[a] = clampi(at[a] - fit[a] / 2, lo[a], hi[a] + 1 - fit[a])
		else:
			first[a] = lo[a] - (fit[a] - n[a]) / 2
	var origin := clip.position + (clip.size - fit * cell) / 2
	_paint(origin, cell, first, fit, clip, true)


func _rope_box(c0: int, r0: int, c1: int, r1: int) -> void:
	for c in range(c0 + 1, c1):
		_g.tile(c, r0, 22)
		_g.tile(c, r1, 22)
	for r in range(r0 + 1, r1):
		_g.tile(c0, r, 21)
		_g.tile(c1, r, 21)
	for p in [Vector2i(c0, r0), Vector2i(c1, r0), Vector2i(c0, r1), Vector2i(c1, r1)]:
		_g.tile(p.x, p.y, 20)


## Squares `first` .. first + n - 1 at `cell` pixels each from `origin`, clipped to `clip`: the walked ones
## filled, their walls and doors, the party's arrow.
func _paint(origin: Vector2i, cell: int, first: Vector2i, n: Vector2i, clip: Rect2i, st: bool = false) -> void:
	var img := _g.img
	var shown := {}       # the cell's offset -> [key, map square]
	for cy in n.y:
		for cx in n.x:
			var w := first + Vector2i(cx, cy)
			var hit := _at(w, st)
			if not hit.is_empty():
				shown[Vector2i(cx, cy)] = hit
				img.fill_rect(Rect2i(origin + Vector2i(cx, cy) * cell, Vector2i(cell, cell)).intersection(clip), FLOOR)
	for cc in shown:
		var sq: Vector2i = shown[cc][1]
		var p: Vector2i = origin + (cc as Vector2i) * cell
		for side in 4:
			if map.wall(sq.x, sq.y, side) == 0:
				continue
			# Two pixels across the edge (one each side), as the original's AREA draws walls. A stitched zone's map
			# side drawn on the side its turn gives it (P233).
			var r: Rect2i = [Rect2i(p.x - 1, p.y - 1, cell + 2, 2), Rect2i(p.x + cell - 1, p.y - 1, 2, cell + 2),
				Rect2i(p.x - 1, p.y + cell - 1, cell + 2, 2), Rect2i(p.x - 1, p.y - 1, 2, cell + 2)][(side + int(shown[cc][3])) % 4]
			img.fill_rect(r.intersection(clip), WALL)
	# The marks after every wall, so a neighbour's wall on the same edge doesn't cover them.
	for cc in shown:
		var key: String = shown[cc][0]
		var sq: Vector2i = shown[cc][1]
		var p: Vector2i = origin + (cc as Vector2i) * cell
		var tq := int(shown[cc][3])
		for side in 4:
			var kind := seen_kind_at(key, sq, side)
			# The sides crossed are kept as drawn (a stitched square's: the place line's sides).
			if kind == 0 and map.wall(sq.x, sq.y, side) != 0 and map.door(sq.x, sq.y, side) != 0 \
					and int(shown[cc][2]) & (2 << ((side + tq) % 4)) != 0:
				kind = KIND_DOOR
			if kind == 0:
				continue
			var m := cell / 4
			var d: Rect2i = [Rect2i(p.x + m, p.y - 1, cell - 2 * m, 2), Rect2i(p.x + cell - 1, p.y + m, 2, cell - 2 * m),
				Rect2i(p.x + m, p.y + cell - 1, cell - 2 * m, 2), Rect2i(p.x - 1, p.y + m, 2, cell - 2 * m)][(side + tq) % 4]
			# A door: a brown stretch in the wall; an opening: the wall broken there (the floor's grey).
			img.fill_rect(d.intersection(clip), FLOOR if kind == KIND_OPENING else DOOR)
	var rel := (world if st else pos) - first
	if rel.x < 0 or rel.y < 0 or rel.x >= n.x or rel.y >= n.y:
		return
	var c := origin + rel * cell + Vector2i(cell / 2, cell / 2)
	for j in ARROW_W.size():
		for i in ARROW_W[j].length():
			var ch: String = ARROW_W[j][i]
			if ch == ".":
				continue
			# (i, j) in the west-facing sprite, centred, turned to face the party's way.
			var v := Vector2i(i - 4, j - 3)
			match (facing + (_turn_at(world) if st else 0)) % 4:
				0: v = Vector2i(v.y, v.x)            # north
				1: v = Vector2i(-v.x, v.y)           # east
				2: v = Vector2i(v.y, -v.x)           # south
			var q := c + v
			if clip.has_point(q):
				img.set_pixel(q.x, q.y, ARROW if ch == "R" else ARROW_LIGHT)
