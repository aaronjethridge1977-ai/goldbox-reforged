class_name WallSet
extends RefCounted
## The wall graphics an area uses in the first-person view.
##
## WALLDEF blocks hold walls of 156 bytes each. Every byte is an index into the area's
## 8x8 tile list, and the 156 bytes are ten tile grids, one per view slot:
##   far ahead 1x2, far left 1x4, far right 1x4, middle ahead 3x4, middle left 2x8,
##   middle right 2x8, near ahead 7x8, near left 2x11, near right 2x11, far filler 1x2
## (width x height in tiles, rows top to bottom).
##
## Tile list: index 0 is a fully transparent tile, then the 45 shared tiles in
## 8X8D1.DAX block 203, then the area's own tiles (8X8D block with the WALLDEF id;
## sets of 15 walls add blocks 10*id+1..3, with id 0 counted as 10).
## Colour 13 (light magenta) is transparent in wall tiles.
##
## Layout from the ssi-engine project's documentation of the format; verified by
## rendering New Phlan (WALLDEF3 block 0, 15 walls, 256 tiles).

const TRANSPARENT := 13
const PART_SHAPES: Array[Vector2i] = [
	Vector2i(1, 2), Vector2i(1, 4), Vector2i(1, 4),
	Vector2i(3, 4), Vector2i(2, 8), Vector2i(2, 8),
	Vector2i(7, 8), Vector2i(2, 11), Vector2i(2, 11),
	Vector2i(1, 2),
]
const FILLER := 9
const BYTES_PER_WALL := 156

## walls[w] -> {"tiles": Array[PackedByteArray] (64 colour indices each, the tile list
## of the block the wall came from), "parts": [{"size": Vector2i, "cells": PackedByteArray}] x 10}
var walls: Array = []
## A 256-colour game's palette for the walls (Pools: the tile block's own slots, 768 bytes of 8-bit RGB; empty for EGA).
var palette := PackedByteArray()


## Builds an area's walls from its LOAD_AREA_DECO operands [id1, id2, id3] (see EclScript).
## Each id names a WALLDEF block in WALLDEF<file_no>.DAX contributing 5 walls; together they
## give the map's wall values 1..15. Special values, as the original resolves them:
##   127 or an id with no block: reuse the previous block's next 5 walls (a 10- or 15-wall
##   block fills several slots); id1 127 means block 0; 255: slot unused.
static func build_for_area(game_path: String, file_no: int, deco: Array) -> WallSet:
	var walldef := DaxFile.open(game_path.path_join("WALLDEF%d.DAX" % file_no))
	if walldef == null or deco.size() < 3:
		return null
	var id1: int = deco[0]
	var id2: int = deco[1]
	var id3: int = deco[2]
	var def1 := 0 if id1 == 127 else id1
	var replace2 := id2 == 127 or not walldef.blocks.has(id2)
	var def2 := def1 if replace2 else id2
	var replace3 := id3 == 127 or not walldef.blocks.has(id3)
	var def3 := ((def1 if id2 == 255 else def2) if replace3 else id3)
	var segments := [[def1, 0]]
	if id2 != 255:
		segments.append([def2, 5 if replace2 else 0])
	if id3 != 255:
		segments.append([def3, (10 if id2 == 127 else 5) if replace3 else 0])
	return build(game_path, file_no, segments)


## Death Knights' wall set `id` (Combat Chat 210): one WALLDEF block of 15 walls, in whichever WALLDEF<n> holds it
## (WALLDEF1: 1; 2: 3, 4; 3: 5, 6; 4: 2; 5: 7), its tiles 8X8D<n>'s block of the same id; null when none holds it.
static func build_set(game_path: String, id: int) -> WallSet:
	var n := set_file(game_path, id)
	if n <= 0:
		return null
	return build(game_path, n, [[id, 0], [id, 5], [id, 10]], true)


## The WALLDEF file number holding block `id` (1-9), 0 if none.
static func set_file(game_path: String, id: int) -> int:
	if id <= 0:
		return 0
	for n in range(1, 10):
		var path := game_path.path_join("WALLDEF%d.DAX" % n)
		if not FileAccess.file_exists(path):
			break
		var walldef := DaxFile.open(path)
		if walldef != null and walldef.blocks.has(id):
			return n
	return 0


## Builds walls from [[walldef_id, first_wall], ...]: 5 walls from each, in order.
static func build(game_path: String, file_no: int, segments: Array, own_tiles: bool = false) -> WallSet:
	var ws := WallSet.new()
	var walldef := DaxFile.open(game_path.path_join("WALLDEF%d.DAX" % file_no))
	var tilesets := DaxFile.open(game_path.path_join("8X8D%d.DAX" % file_no))
	var shared := DaxFile.open(game_path.path_join("8X8D1.DAX"))
	if walldef == null or tilesets == null or shared == null:
		return null
	var tile_cache := {}
	for seg in segments:
		var id: int = seg[0]
		var first: int = seg[1]
		if not walldef.blocks.has(id):
			continue
		var data: PackedByteArray = walldef.blocks[id]
		var count := data.size() / BYTES_PER_WALL
		if count < first + 5:
			continue
		# Each WALLDEF block indexes its own tile list.
		if not tile_cache.has(id) and own_tiles:
			# Death Knights (Combat Chat 210): a wall's byte is a tile of the set's own 256 (8X8D<n> block <id>).
			var own: Array[PackedByteArray] = []
			var own_block: PackedByteArray = tilesets.blocks.get(id, PackedByteArray())
			if EgaPicture.vga_game():
				# Pools (main chat 306; Talonius' Pools view3d.pas LoadWallSet and sym8x8.pas Load8x8Set, read only): the
				# set's symbols are 8X8D1's VGA picture of the same id, 256 frames of 8 x 8 bytes, each byte a palette slot
				# (the block's own palette: slots 32-143), light magenta (13) clear as in the EGA games.
				own.append_array(_vga_tiles(own_block))
				ws.palette = vga_palette(own_block, ws.palette)
			else:
				own.append_array(_tiles_from(own_block))
			tile_cache[id] = own
		if not tile_cache.has(id):
			var tiles: Array[PackedByteArray] = [_transparent_tile()]
			tiles.append_array(_tiles_from(shared.blocks.get(203, PackedByteArray())))
			tiles.append_array(_tiles_from(tilesets.blocks.get(id, PackedByteArray())))
			if count > 5:
				var base: int = 10 * (id if id != 0 else 10)
				for extra in [base + 1, base + 2, base + 3]:
					tiles.append_array(_tiles_from(tilesets.blocks.get(extra, PackedByteArray())))
			tile_cache[id] = tiles
		for w in range(first, first + 5):
			var parts := []
			var o := w * BYTES_PER_WALL
			for shape in PART_SHAPES:
				var n := shape.x * shape.y
				parts.append({"size": shape, "cells": data.slice(o, o + n)})
				o += n
			# "src": which picture this is (WALLDEF file, block, wall in the block): the automap's door marks.
			ws.walls.append({"tiles": tile_cache[id], "parts": parts, "src": Vector3i(file_no, id, w)})
	return ws


static func _transparent_tile() -> PackedByteArray:
	var t := PackedByteArray()
	t.resize(64)
	t.fill(TRANSPARENT)
	return t


## Splits an 8x8 tile-set picture block into colour-index tiles.
static func _tiles_from(block: PackedByteArray) -> Array[PackedByteArray]:
	var out: Array[PackedByteArray] = []
	if not EgaPicture.is_picture(block) or block.decode_u16(0) != 8 or block.decode_u16(2) != 1:
		return out
	var count := EgaPicture.frame_count(block)
	for f in count:
		var t := PackedByteArray()
		t.resize(64)
		var start := EgaPicture.HEADER_SIZE + f * 32
		for i in 32:
			var b := block[start + i]
			t[i * 2] = b >> 4
			t[i * 2 + 1] = b & 15
		out.append(t)
	return out


## A VGA 8 x 8 symbol set's tiles (Pools): each frame's 64 bytes as they are.
static func _vga_tiles(block: PackedByteArray) -> Array[PackedByteArray]:
	var out: Array[PackedByteArray] = []
	var l := EgaPicture.vga_layout(block)
	if l.is_empty() or int(l.w) != 8 or int(l.h) != 8:
		return out
	for f in int(l.n):
		var s: int = int(l.pixels) + f * 64
		out.append(block.slice(s, s + 64))
	return out


## `pal` (768 bytes of 8-bit RGB; empty: all black) with a VGA picture block's own palette slots laid over it, each
## 6-bit value as DOSBox shows it (EgaPicture.decode_vga).
static func vga_palette(block: PackedByteArray, pal: PackedByteArray = PackedByteArray()) -> PackedByteArray:
	var out := pal.duplicate()
	if out.size() != 768:
		out.resize(768)
	var l := EgaPicture.vga_layout(block)
	if l.is_empty():
		return out
	for i in int(l.count):
		for c in 3:
			out[((int(l.first) + i) & 255) * 3 + c] = ((block[10 + i * 3 + c] & 63) * 255 + 31) / 63
	return out
