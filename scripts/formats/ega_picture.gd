class_name EgaPicture
extends RefCounted
## Decoder for Gold Box EGA picture blocks (inside .DAX files).
##
## Block layout:
##   u16 height        -- pixels
##   u16 width8        -- width in 8-pixel units
##   u16 x, u16 y      -- default screen position (in 8-pixel / pixel units; not yet confirmed)
##   u8  frame_count
##   u8  unknown[8]    -- purpose not yet known (possibly a colour or mask table)
##   frames: frame_count * (height * width8 * 4) bytes,
##           each 4 bits per pixel, high nibble first, rows top to bottom.
##
## Confirmed for TITLE, BODY, HEAD, CBODY, CHEAD, CPIC, COMSPR, ICON, 8X8D and
## the combat icon sets.
##
## Animated blocks (PIC*, SPRIT*, three FINAL blocks) wrap one picture per frame:
##   u8 frame_count
##   frame_count * { u32 delay, picture header (17 bytes, frame count 1), pixel data }
## Frames may differ in size (SPRIT holds the same sprite at several distances).
## See decode_animated(). Every PIC and SPRIT block in the DOS game matches this exactly.

const HEADER_SIZE := 17

## Standard 16-colour EGA palette, as R, G, B triplets.
const PALETTE_RGB := [
	0, 0, 0, 0, 0, 170, 0, 170, 0, 0, 170, 170,
	170, 0, 0, 170, 0, 170, 170, 85, 0, 170, 170, 170,
	85, 85, 85, 85, 85, 255, 85, 255, 85, 85, 255, 255,
	255, 85, 85, 255, 85, 255, 255, 255, 85, 255, 255, 255,
]

var width: int = 0
var height: int = 0
var x: int = 0
var y: int = 0
var frames: Array[Image] = []
## Per-frame delay for animated blocks (units not yet known); empty for plain pictures.
var delays: Array[int] = []
## A VGA animated block's first frame of the loop (decode_vga_anim: after the last frame the menu goes back to it).
var loop_first: int = 0


## True if the block's size matches the picture layout exactly.
static func is_picture(block: PackedByteArray) -> bool:
	if block.size() < HEADER_SIZE:
		return false
	var h := block.decode_u16(0)
	var w8 := block.decode_u16(2)
	var n := frame_count(block)
	return h > 0 and w8 > 0 and n > 0 and block.size() == HEADER_SIZE + n * h * w8 * 4


## The block's frame count: its byte 8, except a block of 256 frames, whose byte holds 255 (Death Knights' 8X8D1 block
## 1, the first wall set's tiles: 8,209 bytes = 17 + 256 x 32; Combat Chat 210).
static func frame_count(block: PackedByteArray) -> int:
	var n := block.decode_u8(8)
	var fb := block.decode_u16(0) * block.decode_u16(2) * 4
	if n == 255 and fb > 0 and block.size() == HEADER_SIZE + 256 * fb:
		return 256
	return n


static func decode(block: PackedByteArray) -> EgaPicture:
	if vga_game():
		return decode_vga(block)
	if not is_picture(block):
		return null
	var pic := EgaPicture.new()
	pic.height = block.decode_u16(0)
	pic.width = block.decode_u16(2) * 8
	pic.x = block.decode_u16(4)
	pic.y = block.decode_u16(6)
	var count := frame_count(block)
	var frame_bytes := pic.width * pic.height / 2
	for f in count:
		pic.frames.append(_pixels_to_image(block, HEADER_SIZE + f * frame_bytes, pic.width, pic.height))
	return pic


## True if the block is a frame list (u8 count, then {u32 delay, picture}) that fills it exactly.
static func is_animated(block: PackedByteArray) -> bool:
	if block.is_empty():
		return false
	var count := block.decode_u8(0)
	var p := 1
	for f in count:
		if p + 4 + HEADER_SIZE > block.size():
			return false
		var h := block.decode_u16(p + 4)
		var w8 := block.decode_u16(p + 6)
		if h == 0 or w8 == 0:
			return false
		p += 4 + HEADER_SIZE + h * w8 * 4
	return count > 0 and p == block.size()


static func decode_animated(block: PackedByteArray) -> EgaPicture:
	if not is_animated(block):
		return null
	var pic := EgaPicture.new()
	var count := block.decode_u8(0)
	var p := 1
	for f in count:
		var delay := block.decode_u32(p)
		var h := block.decode_u16(p + 4)
		var w := block.decode_u16(p + 6) * 8
		if f == 0:
			pic.x = block.decode_u16(p + 8)
			pic.y = block.decode_u16(p + 10)
		pic.width = maxi(pic.width, w)
		pic.height = maxi(pic.height, h)
		pic.delays.append(delay)
		pic.frames.append(_pixels_to_image(block, p + 4 + HEADER_SIZE, w, h))
		p += 4 + HEADER_SIZE + h * w / 2
	return pic


## Pools of Darkness' pictures (game.json "pictures": "vga"; main chat 305; Talonius' Pools blit.pas PreparePic, read
## only; docs/pools-changes.md section 1): height byte, width byte (8-pixel cells), x and y words, frame count word,
## the first palette slot, the palette's count less one, its RGB triples (6 bits each), a nibble each (the EGA / Tandy
## colour), 32 bytes more when the palette is slots 32-143 (else 4), then one byte a pixel, each a palette slot.
## Slots the block doesn't set are black here. Lab (data/c305/pic305): BIGPIC1 240, the area map, equal to the
## original's screen (DOSBox, pdlab) in 36,199 of 36,480 pixels, the rest the party's mark and the picture's palette
## cycling (Portrait.SelectPicturePalettePreset). The animated PIC and SPRIT blocks (key frame + RLE / XOR frames) not yet.
static func vga_game() -> bool:
	return String(GameData.game().get("pictures", "")) == "vga"


static func vga_layout(block: PackedByteArray) -> Dictionary:
	if block.size() < 10:
		return {}
	var h := block[0]
	var w8 := block[1]
	var n := block.decode_u16(6)
	var first := block[8]
	var count := block[9] + 1
	var at := 10 + count * 3 + count / 2 + (32 if first == 32 and count == 112 else 4)
	if h == 0 or w8 == 0 or n == 0 or block.size() != at + h * w8 * 8 * n:
		return {}
	return {"h": h, "w": w8 * 8, "n": n, "first": first, "count": count, "pixels": at}


static func decode_vga(block: PackedByteArray) -> EgaPicture:
	var l := vga_layout(block)
	if l.is_empty():
		return null
	# Slots 0-15 the standard 16 colours under the block's own (main chat 306, *seen*: pdlab's area map frame, BORDERS'
	# white and yellow are slots 15 and 14, which no BORDERS palette holds; ours drew them black).
	var rgb := PackedByteArray(PALETTE_RGB)
	rgb.resize(768)
	for i in int(l.count):
		for c in 3:
			var v := block[10 + i * 3 + c] & 63
			rgb[((int(l.first) + i) & 255) * 3 + c] = (v * 255 + 31) / 63     # as DOSBox shows a 6-bit DAC value
	var pic := EgaPicture.new()
	pic.height = l.h
	pic.width = l.w
	pic.x = block.decode_u16(2)
	pic.y = block.decode_u16(4)
	var size: int = l.w * l.h
	for f in int(l.n):
		var px := PackedByteArray()
		px.resize(size * 3)
		var s: int = l.pixels + f * size
		for i in size:
			var c := block[s + i] * 3
			px[i * 3] = rgb[c]
			px[i * 3 + 1] = rgb[c + 1]
			px[i * 3 + 2] = rgb[c + 2]
		pic.frames.append(Image.create_from_data(l.w, l.h, false, Image.FORMAT_RGB8, px))
	return pic


## Pools' palette cycling (game.json palette_cycling; main chat 307): picture `id`'s preset, up to four [first slot,
## count, delay] ranges, from the table in GAME.EXE's unpacked image ("table": its offset, 12 bytes a row; the row for
## each picture as GAME.OVR's code picks it, "pictures"); [] when the picture has none.
static var _cycle_rows := PackedByteArray()
static var _cycle_for := ""


static func cycle_preset(game_path: String, id: int) -> Array:
	var cfg: Dictionary = GameData.game().get("palette_cycling", {})
	var row := int(cfg.get("pictures", {}).get(str(id), -1))
	if row < 0:
		return []
	if _cycle_for != game_path:
		_cycle_for = game_path
		var image := Exepack.unpack(GameData.read_bytes(game_path.path_join(String(cfg.get("file", "GAME.EXE")))))
		var at := String(cfg.get("table", "0")).hex_to_int()
		var rows := int(cfg.get("rows", 15))
		_cycle_rows = image.slice(at, at + rows * 12) if at > 0 and at + rows * 12 <= image.size() else PackedByteArray()
	var out := []
	for k in 4:
		var o := row * 12 + k * 3
		if o + 2 < _cycle_rows.size() and _cycle_rows[o + 1] > 0:
			out.append([_cycle_rows[o], _cycle_rows[o + 1], _cycle_rows[o + 2]])
	return out


## A VGA picture's first frame with each preset range turned `steps[k]` times (Talonius' Pools portrait.pas
## CyclePaletteRange, read only: each turn moves every colour of the range one slot up, the last to the first).
static func vga_cycled(block: PackedByteArray, preset: Array, steps: Array) -> Image:
	var l := vga_layout(block)
	if l.is_empty():
		return null
	var rgb := PackedByteArray(PALETTE_RGB)
	rgb.resize(768)
	for i in int(l.count):
		for c in 3:
			rgb[((int(l.first) + i) & 255) * 3 + c] = ((block[10 + i * 3 + c] & 63) * 255 + 31) / 63
	var turned := rgb.duplicate()
	for k in mini(preset.size(), steps.size()):
		var first: int = preset[k][0]
		var count: int = preset[k][1]
		var s := posmod(int(steps[k]), count)
		for j in count:
			for c in 3:
				turned[((first + (j + s) % count) & 255) * 3 + c] = rgb[((first + j) & 255) * 3 + c]
	var size: int = l.w * l.h
	var px := PackedByteArray()
	px.resize(size * 3)
	for i in size:
		var c := block[int(l.pixels) + i] * 3
		px[i * 3] = turned[c]
		px[i * 3 + 1] = turned[c + 1]
		px[i * 3 + 2] = turned[c + 2]
	return Image.create_from_data(l.w, l.h, false, Image.FORMAT_RGB8, px)


## Pools' animated blocks (PIC, SPRIT: main chat 306; the layout from Talonius' Pools portrait.pas LoadAnimation and
## vgaframe.asm ExpandRleFrame / XorFrame, read only): height word, width word in 8-pixel units, x and y words, the last
## frame's number (at most 8), the palette's first slot and count, its RGB triples, a nibble per slot, 4 bytes, the key
## frame's and the first shown frame's numbers, then each frame's code size word and delay byte, then the frames' codes.
## A code: a byte up to 0x7F is that many plus one bytes as they are, a higher byte repeats the next 257 minus it times;
## the key frame decodes whole, every other frame is XORed on it. Frames come out whole; `delays` as stored. Null when the
## block doesn't fit the layout exactly.
static func decode_vga_anim(block: PackedByteArray) -> EgaPicture:
	var parts := _vga_anim_parts(block)
	if parts.is_empty():
		return null
	var rgb := PackedByteArray(PALETTE_RGB)
	rgb.resize(768)
	var first: int = parts.first
	var pal: PackedByteArray = parts.rgb
	for i in pal.size():
		rgb[(first * 3 + i) % 768] = pal[i]
	var pic := EgaPicture.new()
	var w: int = parts.w
	var h: int = parts.h
	pic.height = h
	pic.width = w
	pic.x = parts.x
	pic.y = parts.y
	pic.delays = parts.delays
	pic.loop_first = parts.loop_first
	var n := w * h
	for px: PackedByteArray in parts.frames:
		var data := PackedByteArray()
		data.resize(n * 3)
		for i in n:
			var c := px[i] * 3
			data[i * 3] = rgb[c]
			data[i * 3 + 1] = rgb[c + 1]
			data[i * 3 + 2] = rgb[c + 2]
		pic.frames.append(Image.create_from_data(w, h, false, Image.FORMAT_RGB8, data))
	return pic


## Frame `i` of an animated VGA block's parts (_vga_anim_parts) as an image, the preset's ranges turned `steps[k]` times
## (vga_cycled's turn; main chat 307: Pools' PICs with a palette preset, PIC 149 the temple of Sune's).
static func anim_frame(parts: Dictionary, i: int, preset: Array, steps: Array) -> Image:
	var rgb := PackedByteArray(PALETTE_RGB)
	rgb.resize(768)
	var first: int = parts.first
	var pal: PackedByteArray = parts.rgb
	for k in pal.size():
		rgb[(first * 3 + k) % 768] = pal[k]
	var turned := rgb.duplicate()
	for k in mini(preset.size(), steps.size()):
		var f: int = preset[k][0]
		var count: int = preset[k][1]
		var s := posmod(int(steps[k]), count)
		for j in count:
			for c in 3:
				turned[((f + (j + s) % count) & 255) * 3 + c] = rgb[((f + j) & 255) * 3 + c]
	var w: int = parts.w
	var h: int = parts.h
	var px: PackedByteArray = parts.frames[clampi(i, 0, parts.frames.size() - 1)]
	var data := PackedByteArray()
	data.resize(w * h * 3)
	for n in w * h:
		var c := px[n] * 3
		data[n * 3] = turned[c]
		data[n * 3 + 1] = turned[c + 1]
		data[n * 3 + 2] = turned[c + 2]
	return Image.create_from_data(w, h, false, Image.FORMAT_RGB8, data)


static func vga_anim_parts(block: PackedByteArray) -> Dictionary:
	return _vga_anim_parts(block)


## A VGA SPRIT block's frames for the 3D view (main chat 307; Talonius' Pools portrait.pas LoadAnimation and Show3DSprite,
## read only): each frame as DungeonView.draw_sprite takes it, palette indices with 0 clear and 13 black (the original
## swaps the two keys of a sprite's frames), at the block's x and y in cells; "pal_first" and "pal" the slots the block
## sets (its own first slot and RGB, 8-bit), of which the original shows 176-255 only. [] when the block isn't one.
static func vga_anim_frames(block: PackedByteArray) -> Array:
	var parts := _vga_anim_parts(block)
	if parts.is_empty():
		return []
	var out := []
	for px: PackedByteArray in parts.frames:
		out.append({"w": parts.w, "h": parts.h, "x": parts.x, "y": parts.y, "px": px, "vga": true,
				"pal_first": parts.first, "pal": parts.rgb})
	return out


## The animated block's fields and its frames as palette indices (the layout above); {} when it doesn't fit.
static func _vga_anim_parts(block: PackedByteArray) -> Dictionary:
	if block.size() < 13:
		return {}
	var h := block.decode_u16(0)
	var w := block.decode_u16(2) * 8
	var last := mini(block[8], 8)
	var first := block[9]
	var count := block[10]
	var o := 11 + count * 3 + count / 2 + 4
	if h == 0 or w == 0 or o + 2 + (last + 1) * 3 > block.size():
		return {}
	var rgb := PackedByteArray()
	rgb.resize(count * 3)
	for i in count * 3:
		rgb[i] = ((block[11 + i] & 63) * 255 + 31) / 63
	var key := block[o]
	var loop_first := block[o + 1]
	o += 2
	var sizes: Array[int] = []
	var delays: Array[int] = []
	for f in last + 1:
		sizes.append(block.decode_u16(o))
		delays.append(block[o + 2])
		o += 3
	var codes: Array[PackedByteArray] = []
	for sz in sizes:
		if o + sz > block.size():
			return {}
		codes.append(block.slice(o, o + sz))
		o += sz
	if o != block.size() or key >= codes.size():
		return {}
	var n := w * h
	var key_px := _vga_rle(codes[key], n)
	var frames: Array[PackedByteArray] = []
	for f in codes.size():
		var px := key_px if f == key else _vga_rle(codes[f], n)
		if f != key:
			for i in n:
				px[i] = px[i] ^ key_px[i]
		frames.append(px)
	return {"h": h, "w": w, "x": block.decode_u16(4), "y": block.decode_u16(6), "first": first, "rgb": rgb,
			"delays": delays, "loop_first": loop_first, "frames": frames}


static func _vga_rle(src: PackedByteArray, n: int) -> PackedByteArray:
	var out := PackedByteArray()
	out.resize(n)
	var i := 0
	var o := 0
	while i < src.size() and o < n:
		var t := src[i]
		i += 1
		if t <= 0x7F:
			for k in t + 1:
				if o < n and i < src.size():
					out[o] = src[i]
				o += 1
				i += 1
		else:
			var v := src[i] if i < src.size() else 0
			i += 1
			for k in 257 - t:
				if o < n:
					out[o] = v
				o += 1
	return out


## Decodes either layout.
static func decode_any(block: PackedByteArray) -> EgaPicture:
	if vga_game():
		var v := decode_vga(block)
		return v if v != null else decode_vga_anim(block)
	var pic := decode(block)
	if pic == null:
		pic = decode_animated(block)
	return pic


static func _pixels_to_image(block: PackedByteArray, start: int, w: int, h: int) -> Image:
	var rgb := _palette_bytes()
	var pixels := PackedByteArray()
	pixels.resize(w * h * 3)
	var o := 0
	for i in w * h / 2:
		var b := block[start + i]
		var hi := (b >> 4) * 3
		var lo := (b & 15) * 3
		pixels[o] = rgb[hi]
		pixels[o + 1] = rgb[hi + 1]
		pixels[o + 2] = rgb[hi + 2]
		pixels[o + 3] = rgb[lo]
		pixels[o + 4] = rgb[lo + 1]
		pixels[o + 5] = rgb[lo + 2]
		o += 6
	return Image.create_from_data(w, h, false, Image.FORMAT_RGB8, pixels)


## All frames laid out in a grid (columns wide), for viewing multi-frame sets.
func sheet(columns: int = 16) -> Image:
	var cols := mini(columns, frames.size())
	var rows := ceili(frames.size() / float(cols))
	var img := Image.create_empty(width * cols, height * rows, false, Image.FORMAT_RGB8)
	for i in frames.size():
		var f := frames[i]
		img.blit_rect(f, Rect2i(0, 0, f.get_width(), f.get_height()), Vector2i((i % cols) * width, (i / cols) * height))
	return img


static func _palette_bytes() -> PackedByteArray:
	return PackedByteArray(PALETTE_RGB)


## The pictures an animated PIC block shows, in turn: the first frame, then each later
## frame laid over it by exclusive-or of the colour numbers (the later frames hold only
## what changes). Checked in the lab, chat 10: the camp's fire (PIC 29) as the original
## draws it is frame 0 XOR frame 1, pixel for pixel. Each later frame goes over the first, not
## over the one before (laid one on another, the boat's frames, PIC 41, turn to noise).
## Not for SPRIT blocks (whole frames).
static func xor_frames(block: PackedByteArray) -> Array[Image]:
	var out: Array[Image] = []
	var fr := frame_indices(block)
	if fr.is_empty():
		return out
	var base: Dictionary = fr[0]
	var rgb := _palette_bytes()
	for f in fr:
		var w: int = base.w
		var h: int = base.h
		var px := PackedByteArray()
		px.resize(w * h * 3)
		for i in w * h:
			var c: int = base.px[i]
			if f != base and i < f.px.size():
				c ^= f.px[i]
			px[i * 3] = rgb[c * 3]
			px[i * 3 + 1] = rgb[c * 3 + 1]
			px[i * 3 + 2] = rgb[c * 3 + 2]
		out.append(Image.create_from_data(w, h, false, Image.FORMAT_RGB8, px))
	return out


## Frames of an animated block as colour indices, for compositing over the 3D view:
## [{"w", "h", "x", "y", "px": PackedByteArray (w*h)}]; x and y are the header's
## position in 8-pixel tiles.
static func frame_indices(block: PackedByteArray) -> Array:
	var out := []
	if not is_animated(block):
		return out
	var count := block.decode_u8(0)
	var p := 1
	for f in count:
		var h := block.decode_u16(p + 4)
		var w := block.decode_u16(p + 6) * 8
		var px := PackedByteArray()
		px.resize(w * h)
		var start := p + 4 + HEADER_SIZE
		for i in w * h / 2:
			var b := block[start + i]
			px[i * 2] = b >> 4
			px[i * 2 + 1] = b & 15
		out.append({"w": w, "h": h, "x": block.decode_u16(p + 8), "y": block.decode_u16(p + 10), "px": px})
		p += 4 + HEADER_SIZE + h * w / 2
	return out
