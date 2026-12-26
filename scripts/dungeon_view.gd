class_name DungeonView
extends RefCounted
## Renders the 88x88 first-person view the way the Gold Box games compose it:
## a backdrop, then wall pictures at three distances (far, middle, near) and three
## placements (ahead, left side, right side), far to near.
##
## Slot geometry (in 8-pixel tiles, relative to the 11x11-tile view window) follows
## the original screen layout as documented by the ssi-engine project.

const SIZE := 88

enum Dir { NORTH, EAST, SOUTH, WEST }
const DELTA: Array[Vector2i] = [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]

# Slot order: ahead (far, middle, near), left (far, middle, near), right (far, middle, near).
# Screen x/y are in tiles on the original 320x200 screen, where the view starts at tile 3.
# Far side walls start at the edge of the middle wall in the same column, so they are
# spaced 3 tiles like the middle walls. (ssi-engine has them 2 tiles apart starting at
# tiles 3 and 9; corrected 2026-11-09 against the original at New Phlan 12,6 W, where the
# far-left wall with the blue door sits at view x 8, not 16.)
const START_X := [2, 1, -2, 1, 2, 3, 9, 10, 12]
const START_Y := [7, 6, 4, 6, 4, 3, 6, 4, 3]
const SPACING := [2, 3, 7, 3, 3, 0, 3, 3, 0]
const MAX_HEIGHT := [16, 32, 64, 32, 64, 88, 32, 64, 88]
const VIEW_ORIGIN := 3

## Backdrop colours (EGA indices). Provisional: the real values come from the area scripts.
var sky_color := 11
var ground_color := 6
## Chat 121 (GAME.OVR 0x2DC4E, 0x2DC82): the horizon's top line and its two grey lines, from the area's line code
## (EclVM.backdrop_line); ground_color from its ground code (0x2DCB6). See set_backdrop.
var line_top := 15
var line_grey := 7
## Chat 121: off-map squares read the map's other edge (GAME.OVR 0x2ED72: every block but 0 and 10).
var wrap := false
## Curse's backdrop (main chat 192; game.json "backdrop"; Talonius' Curse view3d.pas DrawBackdrop, read only; DOSBox
## main chat 176 (the sun by hour and facing) and 192 (Yulash, the Pit: the cobbled ground)): no white line over the
## grey band; under an open sky (the square's map byte under 0x80) of light cyan the sun by hour and facing and the
## north sky facing north; then the horizon picture (the band and the ground) always. Pictures as colour indices
## ({"w", "h", "px"}, 13 clear): [north sky, sun, horizon]; empty for Pool. `hour` the clock's hour (main sets it).
var sky_pics: Array = []
var hour := 0
## Death Knights' backdrop (Combat Chat 210; game.json "backdrop" krynn_back): a whole 88x88 picture, the wall set's
## BACK picture on a square whose map byte has 0x80 (indoors), SKYGRND's outdoor one elsewhere (Talonius' Pools
## view3d.pas DrawBackdrop, read only; DOSBox, the outpost: combat210/cap backs.png). [indoors, outdoors], each
## {"w", "h", "px"} or {}; empty in the other games.
var back_pics: Array = []
static var _sky_for := ""
static var _sky_cache: Array = []


## Returns the view as colour indices (88 * 88 bytes).
func render(map: GeoMap, walls: WallSet, x: int, y: int, facing: int) -> PackedByteArray:
	var px := PackedByteArray()
	px.resize(SIZE * SIZE)
	_backdrop(px)
	if sky_pics.size() == 3:
		_sky_pictures(px, map.flag(x, y) < 0x80, facing)
	if back_pics.size() >= 2:
		var pics: Array = [back_pics[0 if map.flag(x, y) >= 0x80 else 1]]
		# Combat 216 (Talonius' Pools view3d.pas DrawBackdrop, read only: the sky by the clock's hour, 14 on the
		# other picture; DOSBox, Kalaman 2,3 W: the clouds at 13:41, f/k0; the dark sky at 14:06 and 14:08, f/l4, f/m2):
		# outdoors from that hour the night sky (game.json backdrop night_block, 88x44) over the day picture's top.
		if back_pics.size() == 3 and map.flag(x, y) < 0x80 \
				and hour >= int(GameData.game().get("backdrop", {}).get("night_from_hour", 99)):
			pics.append(back_pics[2])
		for i in pics.size():
			var pic: Dictionary = pics[i]
			if pic.is_empty():
				continue
			# Combat 219: the night sky drawn whole, its light magenta too (Talonius' Pools view3d.pas DrawBackdrop blits
			# the sky picture with flag 0, read only; DOSBox lab combat218 f/a3 and combat219 f/v3: screen 70,59, the
			# night block's 46,35, light magenta; ours had let the day picture's light cyan through).
			var opaque := i == 1
			if pic.has("pal") and vga_palette.size() == 768:
				# Pools: the backdrop's palette slots (144-175) as the picture drawn sets them (view3d.pas DrawBackdrop).
				for k in int(pic.count) * 3:
					var at: int = (int(pic.first) * 3 + k) % 768
					vga_palette[at] = pic.pal[at]
			for yy in mini(int(pic.h), SIZE):
				for xx in mini(int(pic.w), SIZE):
					var c: int = pic.px[yy * int(pic.w) + xx]
					if c != 13 or opaque:
						px[yy * SIZE + xx] = c
	var visible := _visible_walls(map, x, y, facing)
	for distance in 3:          # 0 far, 1 middle, 2 near
		for placement in 3:     # 0 ahead, 1 left, 2 right
			var slot := placement * 3 + distance
			var values: Array = visible[slot]
			var tx: int = START_X[slot]
			for i in values.size():
				var w: int = values[i]
				if w > 0 and w <= walls.walls.size():
					var wall: Dictionary = walls.walls[w - 1]
					_blit_part(px, wall, distance * 3 + placement, tx, slot)
				tx += SPACING[slot]
			if distance == 0 and placement == 0:
				_far_fillers(px, map, walls, x, y, facing, values)
	return px


## Chat 121 (GAME.OVR 0x2EF7D): the far row's fillers. From the centre outward on each side, a far wall's
## filler goes in the gap between it and the next far wall out; when the next square has no far wall, only if
## the wall's own square has a side wall on that side. A square off the map clears it unless its side toward
## the centre has a wall (wall_at). (Chat 11 drew a filler at every far wall's outer side; DOSBox, New Phlan
## 14,4 W: two far walls side by side show one filler between them and none outside.)
func _far_fillers(px: PackedByteArray, map: GeoMap, walls: WallSet, x: int, y: int, facing: int, far: Array) -> void:
	for d in [-1, 1]:
		var toward := 2 if d < 0 else 1     # the face toward the centre (the right side, going left)
		var away := 1 if d < 0 else 2
		var pending := 0
		for k in 4:
			var i: int = 3 + d * k
			var w: int = far[i]
			var here: Vector2i = _cell_for(x, y, facing, [2, d * k, 0])[0]
			if not _inside(here):
				var back: Array = _cell_for(x, y, facing, [2, d * k, toward])
				if wall_at(map, back[0], back[1]) == 0:
					pending = 0
			var tile: int = START_X[0] + SPACING[0] * i - d
			if w != 0:
				if pending > 0 and pending <= walls.walls.size():
					_blit_part(px, walls.walls[pending - 1], WallSet.FILLER, tile, 0)
				pending = w
			else:
				if pending > 0 and pending <= walls.walls.size():
					var side: Array = _cell_for(x, y, facing, [2, d * (k - 1), away])
					if wall_at(map, side[0], side[1]) != 0:
						_blit_part(px, walls.walls[pending - 1], WallSet.FILLER, tile, 0)
				pending = 0


static func _inside(p: Vector2i) -> bool:
	return p.x >= 0 and p.y >= 0 and p.x < GeoMap.SIZE and p.y < GeoMap.SIZE


## A wall as the original's view reads it (GAME.OVR 0x2ED72): off the map, nothing in blocks 0 and 10 (wrap
## false); in every other block a coordinate past 15 reads 0 and one under 0 reads 15 (the map's other edge).
func wall_at(map: GeoMap, p: Vector2i, side: int) -> int:
	if not _inside(p):
		if not wrap:
			return 0
		p = Vector2i(0 if p.x > 15 else (15 if p.x < 0 else p.x), 0 if p.y > 15 else (15 if p.y < 0 else p.y))
	return map.wall(p.x, p.y, side)


## The backdrop's colours from the original's two codes (GAME.OVR 0x2DC4E / 0x2DC82 / 0x2DCB6).
func set_backdrop(ground_code: int, line_code: int) -> void:
	line_top = 0 if line_code in [8, 0x41] else 15
	line_grey = 8 if line_code == 8 else 7
	match ground_code:
		0x0B: ground_color = 8
		0x06: ground_color = 1
		_: ground_color = 6


## A 256-colour game's palette for the view (Pools, main chat 306: EGA's 16 first, then the wall set's own slots;
## 768 bytes of 8-bit RGB). Empty: the EGA games' 16 colours.
static var vga_palette := PackedByteArray()


## Converts colour indices to an RGB image.
static func to_image(px: PackedByteArray, palette := PackedByteArray()) -> Image:
	var rgb := PackedByteArray(EgaPicture.PALETTE_RGB)
	if palette.size() == 768:
		rgb = palette
	elif vga_palette.size() == 768:
		rgb = vga_palette
	var data := PackedByteArray()
	data.resize(SIZE * SIZE * 3)
	for i in px.size():
		var c := px[i] * 3
		data[i * 3] = rgb[c]
		data[i * 3 + 1] = rgb[c + 1]
		data[i * 3 + 2] = rgb[c + 2]
	return Image.create_from_data(SIZE, SIZE, false, Image.FORMAT_RGB8, data)


func _backdrop(px: PackedByteArray) -> void:
	# Sky to row 43, a white and a grey horizon line, then ground.
	for row in SIZE:
		var c := sky_color
		if row == 43 and sky_pics.is_empty():
			c = line_top
		elif row == 44 or row == 45:
			c = line_grey
		elif row > 45:
			c = ground_color
		for col in SIZE:
			px[row * SIZE + col] = c


func _blit_part(px: PackedByteArray, wall: Dictionary, part_index: int, tile_x: int, slot: int) -> void:
	var part: Dictionary = wall.parts[part_index]
	var tiles: Array = wall.tiles
	var size: Vector2i = part["size"]
	var cells: PackedByteArray = part.cells
	var left := (tile_x - VIEW_ORIGIN) * 8
	# Pictures are bottom-aligned within the slot's height.
	var top: int = (START_Y[slot] - VIEW_ORIGIN) * 8 + MAX_HEIGHT[slot] - size.y * 8
	for ty in size.y:
		for tx in size.x:
			var ti := cells[ty * size.x + tx]
			if ti == 0 or ti >= tiles.size():
				# Tile 0 is never drawn (Talonius' Pools view3d.pas DrawWallSlice, read only: a slice of 0 is skipped). Pool's
				# list has a clear tile there anyway; Death Knights' own tiles (8X8D<n>) have a real tile 0, a "C" on black:
				# Combat 233, DOSBox the Cerberus graveyard (ECL2.64, wall set 4: walls 8 and 9 use it), f/ga2-gc12: the sky.
				continue
			var tile: PackedByteArray = tiles[ti]
			for py in 8:
				var sy := top + ty * 8 + py
				if sy < 0 or sy >= SIZE:
					continue
				for pxl in 8:
					var sx := left + tx * 8 + pxl
					if sx < 0 or sx >= SIZE:
						continue
					var c := tile[py * 8 + pxl]
					if show_slots and (ty * 8 + py == 0 or tx * 8 + pxl == 0 \
							or ty * 8 + py == size.y * 8 - 1 or tx * 8 + pxl == size.x * 8 - 1):
						px[sy * SIZE + sx] = 12
					elif c != WallSet.TRANSPARENT:
						px[sy * SIZE + sx] = c


## For each slot (START_X order), the squares it shows: [steps ahead, steps right, face],
## where face 0 = the side facing away from the viewer, 1 = left side, 2 = right side.
const SLOT_CELLS := [
	[[2, -3, 0], [2, -2, 0], [2, -1, 0], [2, 0, 0], [2, 1, 0], [2, 2, 0], [2, 3, 0]],
	[[1, -2, 0], [1, -1, 0], [1, 0, 0], [1, 1, 0], [1, 2, 0]],
	[[0, -1, 0], [0, 0, 0], [0, 1, 0]],
	[[2, -2, 1], [2, -1, 1], [2, 0, 1]],
	[[1, -1, 1], [1, 0, 1]],
	[[0, 0, 1]],
	[[2, 0, 2], [2, 1, 2], [2, 2, 2]],
	[[1, 0, 2], [1, 1, 2]],
	[[0, 0, 2]],
]
const SLOT_NAMES := ["far ahead", "middle ahead", "near ahead", "far left", "middle left", "near left",
	"far right", "middle right", "near right"]
const DIR_NAMES := ["N", "E", "S", "W"]

## Debug: outline every drawn wall piece (colour 12) in the rendered view.
var show_slots := false


## Wall values seen from (x, y) facing a direction, per slot (see START_X order).
func _visible_walls(map: GeoMap, x: int, y: int, facing: int) -> Array:
	var slots := []
	for cells in SLOT_CELLS:
		var values := []
		for c in cells:
			var info := _cell_for(x, y, facing, c)
			var p: Vector2i = info[0]
			values.append(wall_at(map, p, info[1]))
		slots.append(values)
	return slots


## [square, map side] for a SLOT_CELLS entry.
func _cell_for(x: int, y: int, facing: int, c: Array) -> Array:
	var right := (facing + 1) % 4
	var p: Vector2i = Vector2i(x, y) + DELTA[facing] * int(c[0]) + DELTA[right] * int(c[1])
	var face: int = [facing, (facing + 3) % 4, right][int(c[2])]
	return [p, face]


## Text report of every slot: square, side, wall value and where its picture lands
## in the 88x88 view (x, y, width, height). For comparing against the original.
func report(map: GeoMap, walls: WallSet, x: int, y: int, facing: int) -> String:
	var lines := PackedStringArray()
	lines.append("position %d,%d facing %s" % [x, y, DIR_NAMES[facing]])
	lines.append("slot           i  square  side  wall  view rect (x,y,w,h)")
	var visible := _visible_walls(map, x, y, facing)
	for distance in 3:
		for placement in 3:
			var slot := placement * 3 + distance
			var cells: Array = SLOT_CELLS[slot]
			var tx: int = START_X[slot]
			for i in cells.size():
				var info := _cell_for(x, y, facing, cells[i])
				var p: Vector2i = info[0]
				var w: int = visible[slot][i]
				var rect := ""
				if w > 0 and w <= walls.walls.size():
					var size: Vector2i = walls.walls[w - 1].parts[distance * 3 + placement]["size"]
					var left := (tx - VIEW_ORIGIN) * 8
					var top: int = (START_Y[slot] - VIEW_ORIGIN) * 8 + MAX_HEIGHT[slot] - size.y * 8
					rect = "%d,%d,%d,%d" % [left, top, size.x * 8, size.y * 8]
				lines.append("%-14s %d  %2d,%-2d   %s     %2d    %s" % [
					SLOT_NAMES[slot], i, p.x, p.y, DIR_NAMES[info[1]], w, rect])
				tx += SPACING[slot]
	return "\n".join(lines)


## The view's palette with a VGA sprite frame's slots (EgaPicture.vga_anim_frames; main chat 307, Talonius' Pools
## portrait.pas LoadAnimation, read only: a SPRIT block sets the DAC's 176-255 only); [] for an EGA frame.
static func sprite_palette(frame: Dictionary) -> PackedByteArray:
	if not frame.has("pal") or vga_palette.size() != 768:
		return PackedByteArray()
	var rgb := vga_palette.duplicate()
	var first: int = frame["pal_first"]
	var pal: PackedByteArray = frame["pal"]
	for slot in range(176, 256):
		var i := (slot - first) * 3
		if i >= 0 and i + 2 < pal.size():
			rgb[slot * 3] = pal[i]
			rgb[slot * 3 + 1] = pal[i + 1]
			rgb[slot * 3 + 2] = pal[i + 2]
	return rgb


## Draws a sprite frame (see EgaPicture.frame_indices) over a rendered view.
## Colour 0 is transparent; colour 13 is drawn as black (sprite outlines).
## Provisional: the colour handling is inferred from the sprite data, not yet checked
## against the original.
static func draw_sprite(px: PackedByteArray, frame: Dictionary) -> void:
	var w: int = frame["w"]
	var h: int = frame["h"]
	var left: int = int(frame["x"]) * 8
	var top: int = int(frame["y"]) * 8
	var data: PackedByteArray = frame["px"]
	for y in h:
		var sy := top + y
		if sy < 0 or sy >= SIZE:
			continue
		for x in w:
			var sx := left + x
			if sx < 0 or sx >= SIZE:
				continue
			var c := data[y * w + x]
			if c == 0:
				continue
			px[sy * SIZE + sx] = 0 if c == 13 else c


## Death Knights' backdrop pictures for wall set `wall_set` (game.json "backdrop": krynn_back): [BACK<n>'s block
## <wall_set> in whichever BACK file holds it, SKYGRND's outdoor block]; [] in the other games.
## Pools (main chat 306; Talonius' Pools view3d.pas DrawBackdrop, read only; *seen*: pdlab, p231_inn3 walked out to
## 10,11 W, tile set 3, the red SKYGRND 4): with backdrop "tile_set_cell", a tile set not in "day_tile_sets" takes
## "other_block" (no night sky); else "variant_cell" nonzero takes "variant_block". `read` reads an engine cell.
static func load_back(game_path: String, wall_set: int, read := Callable()) -> Array:
	var cfg: Dictionary = GameData.game().get("backdrop", {})
	if not bool(cfg.get("krynn_back", false)):
		return []
	var outdoor_block := int(cfg.get("outdoor_block", 2))
	var night := cfg.has("night_block")
	if cfg.has("tile_set_cell") and read.is_valid():
		var tile_set := int(read.call(String(cfg.tile_set_cell).hex_to_int()))
		var day := false
		for t in cfg.get("day_tile_sets", []):
			day = day or int(t) == tile_set
		if not day:
			outdoor_block = int(cfg.other_block)
			night = false
		elif cfg.has("variant_cell") and int(read.call(String(cfg.variant_cell).hex_to_int())) != 0:
			outdoor_block = int(cfg.variant_block)
	var key := "%s|%d|%d|%s" % [game_path, wall_set, outdoor_block, night]
	if _back_cache.has(key):
		return _back_cache[key]
	var indoor := {}
	for n in range(1, 10):
		var dax := DaxFile.open(game_path.path_join("%s%d.DAX" % [String(cfg.get("indoors", "BACK")), n]))
		if dax != null and dax.blocks.has(wall_set):
			indoor = _indices(dax.blocks[wall_set])
			break
	var outdoor := {}
	var sky := DaxFile.open(game_path.path_join(String(cfg.get("outdoors", "SKYGRND")) + ".DAX"))
	if sky != null and sky.blocks.has(outdoor_block):
		outdoor = _indices(sky.blocks[outdoor_block])
	_back_cache[key] = [indoor, outdoor]
	if sky != null and night and sky.blocks.has(int(cfg.night_block)):
		_back_cache[key].append(_indices(sky.blocks[int(cfg.night_block)]))
	return _back_cache[key]


static var _back_cache := {}


## A picture block's first frame as colour indices {"w", "h", "px"}; {} when it doesn't decode.
static func _indices(block: PackedByteArray) -> Dictionary:
	if EgaPicture.vga_game():
		# Pools (main chat 306): the VGA picture's own bytes, its palette slots kept for the view ("pal", "first", "count").
		var l := EgaPicture.vga_layout(block)
		if l.is_empty():
			return {}
		var n: int = int(l.w) * int(l.h)
		return {"w": int(l.w), "h": int(l.h), "px": block.slice(int(l.pixels), int(l.pixels) + n),
			"pal": WallSet.vga_palette(block), "first": int(l.first), "count": int(l.count)}
	var pic: EgaPicture = EgaPicture.decode_any(block)
	if pic == null or pic.frames.is_empty():
		return {}
	var pal := PackedByteArray(EgaPicture.PALETTE_RGB)
	var img: Image = pic.frames[0]
	var w := img.get_width()
	var h := img.get_height()
	var px := PackedByteArray()
	px.resize(w * h)
	for yy in h:
		for xx in w:
			var c := img.get_pixel(xx, yy)
			for i in 16:
				if absi(pal[i * 3] - c.r8) + absi(pal[i * 3 + 1] - c.g8) + absi(pal[i * 3 + 2] - c.b8) < 8:
					px[yy * w + xx] = i
					break
	return {"w": w, "h": h, "px": px}


## Curse's three backdrop pictures from the game's file (game.json "backdrop": file, north, sun, horizon blocks);
## empty when the game has none.
static func load_sky(game_path: String) -> Array:
	if _sky_for == game_path:
		return _sky_cache
	_sky_for = game_path
	_sky_cache = []
	var cfg: Dictionary = GameData.game().get("backdrop", {})
	if cfg.is_empty() or bool(cfg.get("krynn_back", false)):
		return _sky_cache
	var dax := DaxFile.open(game_path.path_join(String(cfg.get("file", "SKY")) + ".DAX"))
	if dax == null:
		return _sky_cache
	var pal := PackedByteArray(EgaPicture.PALETTE_RGB)
	var out := []
	for k in ["north", "sun", "horizon"]:
		var n := int(cfg.get(k, -1))
		var pic: EgaPicture = EgaPicture.decode_any(dax.blocks[n]) if dax.blocks.has(n) else null
		if pic == null or pic.frames.is_empty():
			return _sky_cache
		var img: Image = pic.frames[0]
		var w := img.get_width()
		var h := img.get_height()
		var px := PackedByteArray()
		px.resize(w * h)
		for yy in h:
			for xx in w:
				var c := img.get_pixel(xx, yy)
				var best := 0
				for i in 16:
					if absi(pal[i * 3] - c.r8) + absi(pal[i * 3 + 1] - c.g8) + absi(pal[i * 3 + 2] - c.b8) < 8:
						best = i
						break
				px[yy * w + xx] = best
		out.append({"w": w, "h": h, "px": px})
	_sky_cache = out
	return _sky_cache


## The sun, the north sky and the horizon at their cells (8-pixel units from the view's corner).
func _sky_pictures(px: PackedByteArray, open: bool, facing: int) -> void:
	if open and sky_color == 11:
		if hour >= 1 and hour <= 5:
			if facing == Dir.EAST:
				_put_sky(px, sky_pics[1], 7, 5 - hour)
			elif facing == Dir.SOUTH and hour > 2:
				_put_sky(px, sky_pics[1], hour - 3, 5 - hour)
		elif hour >= 13 and hour <= 18:
			if facing == Dir.WEST:
				_put_sky(px, sky_pics[1], 0, hour - 13)
			elif facing == Dir.SOUTH and hour < 16:
				_put_sky(px, sky_pics[1], hour - 8, hour - 13)
		if facing == Dir.NORTH:
			_put_sky(px, sky_pics[0], 0, 0)
	_put_sky(px, sky_pics[2], 0, 5)


func _put_sky(px: PackedByteArray, pic: Dictionary, cx: int, cy: int) -> void:
	var w: int = pic.w
	var src: PackedByteArray = pic.px
	for yy in int(pic.h):
		var vy := cy * 8 + yy
		if vy < 0 or vy >= SIZE:
			continue
		for xx in w:
			var vx := cx * 8 + xx
			var c := src[yy * w + xx]
			if c != 13 and vx >= 0 and vx < SIZE:
				px[vy * SIZE + vx] = c
