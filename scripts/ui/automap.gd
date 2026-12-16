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
## (an exit used) draw as doors too. Secret doors, a wall picture in the view, stay walls until stepped through.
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
	key = _area_key(key, name)
	var from := pos
	var same_area := _page_base(map_key) == key
	if same_area and at != from and STEPS.find(at - from) < 0:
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
		_record_view(m, key, at, dir, walls)
	queue_redraw()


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
	return out


const SEEN_SUFFIX := "#s"


func from_save(d: Dictionary) -> void:
	visited.clear()
	seen_kinds.clear()
	for k in d:
		if String(k).ends_with(SEEN_SUFFIX):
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
		map.get_instance_id() if map != null else 0]
	if what == _shown:
		return
	_shown = what
	_g.img.fill(Color(0, 0, 0, 0))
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
	_paint(origin, MINI_CELL, pos - Vector2i(MINI_COLS / 2, rows / 2), Vector2i(MINI_COLS, rows), inner)


## The full map: a roped screen, the area's name on row 1, the 16 x 16 squares, ESC CLOSES on row 24.
func _draw_full() -> void:
	_g.img.fill(Color.BLACK)
	_rope_box(0, 0, 39, 23)
	var name := title.substr(0, 38)
	_g.text((40 - name.length()) / 2, 1, name, GameScreen.YELLOW)
	var origin := Vector2i((320 - 16 * FULL_CELL) / 2, 16 + (168 - 16 * FULL_CELL) / 2)
	_paint(origin, FULL_CELL, Vector2i.ZERO, Vector2i(16, 16), Rect2i(8, 16, 304, 168))
	_g.text(0, 24, "ESC", GameScreen.WHITE)
	_g.text(4, 24, "CLOSES", GameScreen.GREEN)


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
func _paint(origin: Vector2i, cell: int, first: Vector2i, n: Vector2i, clip: Rect2i) -> void:
	var img := _g.img
	for cy in n.y:
		for cx in n.x:
			var sq := first + Vector2i(cx, cy)
			if seen(sq.x, sq.y):
				img.fill_rect(Rect2i(origin + Vector2i(cx, cy) * cell, Vector2i(cell, cell)).intersection(clip), FLOOR)
	for cy in n.y:
		for cx in n.x:
			var sq := first + Vector2i(cx, cy)
			if not seen(sq.x, sq.y):
				continue
			var p := origin + Vector2i(cx, cy) * cell
			for side in 4:
				if map.wall(sq.x, sq.y, side) == 0:
					continue
				# Two pixels across the edge (one each side), as the original's AREA draws walls.
				var r: Rect2i = [Rect2i(p.x - 1, p.y - 1, cell + 2, 2), Rect2i(p.x + cell - 1, p.y - 1, 2, cell + 2),
					Rect2i(p.x - 1, p.y + cell - 1, cell + 2, 2), Rect2i(p.x - 1, p.y - 1, 2, cell + 2)][side]
				img.fill_rect(r.intersection(clip), WALL)
	# The marks after every wall, so a neighbour's wall on the same edge doesn't cover them.
	for cy in n.y:
		for cx in n.x:
			var sq := first + Vector2i(cx, cy)
			if not seen(sq.x, sq.y):
				continue
			var p := origin + Vector2i(cx, cy) * cell
			for side in 4:
				var kind := seen_kind_at(map_key, sq, side)
				if kind == 0 and map.wall(sq.x, sq.y, side) != 0 and map.door(sq.x, sq.y, side) != 0 and crossed(sq.x, sq.y, side):
					kind = KIND_DOOR
				if kind == 0:
					continue
				var m := cell / 4
				var d: Rect2i = [Rect2i(p.x + m, p.y - 1, cell - 2 * m, 2), Rect2i(p.x + cell - 1, p.y + m, 2, cell - 2 * m),
					Rect2i(p.x + m, p.y + cell - 1, cell - 2 * m, 2), Rect2i(p.x - 1, p.y + m, 2, cell - 2 * m)][side]
				# A door: a brown stretch in the wall; an opening: the wall broken there (the floor's grey).
				img.fill_rect(d.intersection(clip), DOOR if kind == KIND_DOOR else FLOOR)
	var rel := pos - first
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
			match facing:
				0: v = Vector2i(v.y, v.x)            # north
				1: v = Vector2i(-v.x, v.y)           # east
				2: v = Vector2i(v.y, -v.x)           # south
			var q := c + v
			if clip.has_point(q):
				img.set_pixel(q.x, q.y, ARROW if ch == "R" else ARROW_LIGHT)
