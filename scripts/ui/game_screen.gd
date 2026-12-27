class_name GameScreen
extends TextureRect
## The original's adventure screen, drawn as the original draws it: a 320x200 picture in
## the EGA palette with the game's own 1-bit font (8X8D1 block 201) and frame tiles
## (8X8D1 block 202: 20 the gold corner, 21 the rope upright, 22 the rope across), scaled
## up without smoothing.
##
## Layout (in 8x8 cells, from the lab's screenshots of the original):
##   frame: rows 0, 16 and 23 across, columns 0, 16 and 39 down to row 16, 0 and 39 below;
##   view: inner frame cells 2..14, the 88x88 3D view inside at (24, 24);
##   party: "NAME" at column 17 row 2, AC ending at column 34, HP at 38, members from row 4
##          (the selected one white, the others light cyan); place and time at row 15;
##   text box: rows 17..22, columns 1..38; menu: row 24 (hot letter white, the rest green).

const W := 320
const H := 200
const EGA := [
	Color8(0, 0, 0), Color8(0, 0, 170), Color8(0, 170, 0), Color8(0, 170, 170),
	Color8(170, 0, 0), Color8(170, 0, 170), Color8(170, 85, 0), Color8(170, 170, 170),
	Color8(85, 85, 85), Color8(85, 85, 255), Color8(85, 255, 85), Color8(85, 255, 255),
	Color8(255, 85, 85), Color8(255, 85, 255), Color8(255, 255, 85), Color8(255, 255, 255)]
const WHITE := 15
const CYAN := 11
const GREEN := 10
const YELLOW := 14
const RED := 12

static var _font := PackedByteArray()
static var _tiles: Array[Image] = []
## The symbols as stored, colour 13 kept (moons "opaque").
static var _raw_tiles: Array[Image] = []
## A game whose frame is drawn cell by cell from its own tables (Curse: game.json "frame"; main chat 184; Talonius'
## Curse border.pas and Sym8x8, read only): START.EXE's glyph tables (each frame edge and rule indexed by its column or
## row, in storage order: FRAME_FIELDS), the outer glyphs from block 202's frame `outer`, the view's inner box from
## `inner`. Empty: Pool's three tiles everywhere.
static var _frame := PackedByteArray()
static var _frame_outer := 0
static var _frame_inner := 0
const FRAME_FIELDS := {"top": 0, "hrule": 40, "bottom": 80, "inn_top": 118, "inn_bot": 131, "left": 146, "vrule": 170,
	"right": 187, "inn_left": 209, "inn_right": 222, "cb_left": 237, "cb_mid": 260, "cb_right": 283}
const FRAME_SIZE := 306
## A game whose frame is a few fixed symbols (Silver Blades: game.json "frame" "fixed"; main chat 254; Talonius' Silver
## Blades border.pas, read only): every cell across (rules, joints, corners) the bar; a cell down the top end when a
## cell across is above it, the bottom end when one is below, else the plain upright; the view's inner box its own four
## (across, top end, upright, bottom end). Each is a block 202 frame (symbol - 256). Empty: not this kind.
static var _fixed := {}
## The fixed frame's cells drawn since clear(): cell -> [across, inner].
var _fixed_cells := {}
## Champions' moons on the top bar (game.json "moons"; main chat 269): each moon's disc at its column, the symbol its
## base plus the phase cell (0 new, 1 waxing, 2 full, 3 waning), the bar's ends beside it. read_cell (main sets it:
## the script machine's byte at an address) gives the phases live, so a rest's new day shows on the camp's next draw.
static var read_cell := Callable()

var img: Image
## Mouse (MouseInput): each menu word drawn since the last clear(): [row, first col, last col, text, hot letter].
var _menu_hits: Array = []
## Mouse, step 2 (lists): the list lines a screen marked since the last clear() (row -> the line's
## index), the line now chosen, and the keys that move the choice one line (Up / Down, or Home /
## End where only those move it). A click on a line presses the key as many times as it takes;
## a double click on the chosen line presses the first menu word's letter (BUY, TAKE, VIEW...).
var _list_rows := {}
var _list_chosen := -1
var _list_keys: Array = [KEY_UP, KEY_DOWN]
var _hover := Vector2i(-1, -1)   # the text cell under the pointer
var _unlit: Image                 # the picture as drawn, before a hovered word was lit


static func load_art(game_path: String) -> void:
	if not _font.is_empty():
		return
	var dax := DaxFile.open(game_path.path_join("8X8D1.DAX"))
	if dax == null:
		return
	if dax.blocks.has(201):
		_font = dax.blocks[201]
	if dax.blocks.has(202):
		var pic := EgaPicture.decode_any(dax.blocks[202])
		if pic != null:
			for f in pic.frames:
				var t: Image = f.duplicate()
				t.convert(Image.FORMAT_RGBA8)
				_tiles.append(t)
				_raw_tiles.append(t.duplicate())
	var fc: Dictionary = GameData.game().get("frame", {})
	if fc.has("file"):
		# Pools (main chat 306, a small change in Combat's file; Talonius' Pools sym8x8.pas Load8x8Set and border.pas, read
		# only): the frame's symbols are a set of their own (BORDERS.DAX, a VGA block of 8 x 8 frames, symbol `base` its
		# first), not 8X8D1's block 202.
		# Every block is kept: the set follows the area's tile set (`block_cell`, read through read_cell; a value with no
		# block is block 0, as Load8x8Set(0, 2) for tile set 4), picked at each clear().
		var bd := DaxFile.open(game_path.path_join(String(fc.file)))
		if bd != null:
			for b in bd.ids():
				var bp := EgaPicture.decode_any(bd.blocks[b])
				if bp == null:
					continue
				var set: Array[Image] = []
				for f in bp.frames:
					var t: Image = f.duplicate()
					t.convert(Image.FORMAT_RGBA8)
					set.append(t)
				_tile_sets[int(b)] = set
			_use_tile_set(int(fc.get("block", 0)))
	if fc.has("fixed"):
		for k in fc.fixed:
			if not String(k).begins_with("_"):
				_fixed[k] = int(fc.fixed[k]) - int(fc.get("base", 256))
		_clear_colour_13()
	if fc.has("ds"):
		var rules := CreationRules.new()
		if rules.load_ds(game_path):
			var at := String(fc.ds).hex_to_int()
			for i in FRAME_SIZE:
				_frame.append(rules.ds_byte(at + i))
			_frame_outer = int(fc.get("outer", 0))
			_frame_inner = int(fc.get("inner", 0))
			_clear_colour_13()


## The frame's symbol sets by block (game.json frame "file"; Pools' BORDERS.DAX), and the block in _tiles now.
static var _tile_sets := {}
static var _tile_set_now := -1


static func _use_tile_set(b: int) -> void:
	if not _tile_sets.has(b):
		b = 0
	if b == _tile_set_now or not _tile_sets.has(b):
		return
	_tile_set_now = b
	_tiles.clear()
	_raw_tiles.clear()
	for t in _tile_sets[b]:
		_tiles.append(t)
		_raw_tiles.append(t)


## Colour 13 is the symbols' clear colour (Load8x8Set): what was under the cell shows through.
static func _clear_colour_13() -> void:
	for t in _tiles:
		for y in t.get_height():
			for x in t.get_width():
				if t.get_pixel(x, y).is_equal_approx(EGA[13]):
					t.set_pixel(x, y, Color(0, 0, 0, 0))


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	set_anchors_preset(Control.PRESET_FULL_RECT)
	img = Image.create(W, H, false, Image.FORMAT_RGBA8)


## Curse's frame glyph for a frame cell drawn with Pool's tile `index` (20 a corner or joint, 21 upright, 22 across), as
## Border's procedures leave it, the later loops over the earlier: the window frame (top, then the sides over its
## corners, then the bottom over theirs), a rule across (rows 2, 3, 8, 16: its joints with the sides are the rule's), the
## view's rule down (column 16 to row 16, over the rule across), the view's inner box (its sides over its corners), the
## combat frame (columns 0, 22, 39 over the top, its bottom on row 22 over them).
func _frame_tile(col: int, row: int, index: int) -> int:
	var field := "hrule"
	var i := col
	var inner := false
	if _drawing_inner:
		inner = true
		if col == 2 or col == 14:
			field = "inn_left" if col == 2 else "inn_right"
			i = row
		else:
			field = "inn_top" if row == 2 else "inn_bot"
	elif combat_frame:
		if row == 22:
			field = "bottom"
		elif col == 0 or col == 22 or col == 39:
			field = "cb_left" if col == 0 else ("cb_mid" if col == 22 else "cb_right")
			i = row
		elif row == 0:
			field = "top"
	elif col == 16 and row <= 16 and index != 22:
		field = "vrule"
		i = row
	elif row == 23:
		field = "bottom"
	elif (col == 0 or col == 39) and not (index == 20 and row != 0):
		field = "left" if col == 0 else "right"
		i = row
	elif row == 0:
		field = "top"
	var at := int(FRAME_FIELDS[field]) + i
	if at < 0 or at >= _frame.size():
		return -1
	return (_frame_inner if inner else _frame_outer) + _frame[at]


## Glyph index in the font for a character: '0'-'?' and space as they are, letters from 1.
static func glyph(c: int) -> int:
	if c >= 0x61 and c <= 0x7A:
		c -= 0x20
	if c >= 0x40 and c <= 0x5F:
		return c & 0x3F
	return c if c < 0x40 else 0x20


func clear() -> void:
	if not _tile_sets.is_empty() and read_cell.is_valid():
		var cell := String(GameData.game().get("frame", {}).get("block_cell", ""))
		if cell != "":
			_use_tile_set(int(read_cell.call(cell.hex_to_int())))
	img.fill(EGA[0])
	_fixed_cells.clear()
	_menu_hits.clear()
	_list_rows.clear()
	_list_chosen = -1
	_zones.clear()


## Mouse step 2b: a region of the picture (pixels, 320 x 200) where a left click calls
## `on_click(point: Vector2i in the region, double: bool)`; the screen turns it into key presses.
## Menu words and list lines are tried first.
var _zones: Array = []


func click_zone(rect: Rect2i, on_click: Callable) -> void:
	_zones.append([rect, on_click])


## Marks row `row` as line `index` of a list whose chosen line is `chosen` (mouse step 2).
func list_line(row: int, index: int) -> void:
	_list_rows[row] = index


func list_chosen(chosen: int, up: Key = KEY_UP, down: Key = KEY_DOWN) -> void:
	_list_chosen = chosen
	_list_keys = [up, down]


## The party list (draw_walk's rows 4-11) as a clickable list, for screens where Up / Down choose a
## member (the shop's buyer, the treasure's taker).
func party_clickable(party_size: int, chosen: int) -> void:
	for i in mini(party_size, 8):
		list_line(4 + i, i)
	list_chosen(chosen)


func text(col: int, row: int, s: String, color: int = WHITE) -> void:
	for i in s.length():
		put_glyph(col + i, row, glyph(s.unicode_at(i)), color)


## The highlight drawn in inverse, black on the colour (Curse's MenuHorizontal and MenuVertical; Pool draws the colour
## on black): the game's content says (game.json "menus" "inverse_highlight"; main chat 183, DOSBox: ADD's list and words).
static var _inverse := -1


static func inverse_highlight() -> bool:
	if _inverse < 0:
		_inverse = 1 if bool(GameData.game().get("menus", {}).get("inverse_highlight", false)) else 0
	return _inverse == 1


func text_inverse(col: int, row: int, s: String, color: int = WHITE) -> void:
	img.fill_rect(Rect2i(col * 8, row * 8, s.length() * 8, 8), EGA[color])
	# The letters are colour 0 (Talonius' Curse menucore.pas DisplayOption: RenderChar ink 0 on the highlight paper, read
	# only), which Curse's combat screen shows as its dark grey: DOSBox, main's frames of Dexam's, the high priest's
	# circle's and the temple door's first menus (lab c199 ck97 a3, ck103 a5, ck121 a17; Combat Chat 111); ours drew black.
	text(col, row, s, 8 if combat_frame and CombatArt.swaps() else 0)


func text_px(x: int, y: int, s: String, color: int = WHITE) -> void:
	for i in s.length():
		put_glyph_px(x + i * 8, y, glyph(s.unicode_at(i)), color)


func put_glyph(col: int, row: int, g: int, color: int) -> void:
	put_glyph_px(col * 8, row * 8, g, color)


func put_glyph_px(x0: int, y0: int, g: int, color: int) -> void:
	if g * 8 + 7 >= _font.size():
		return
	for y in 8:
		var bits := _font[g * 8 + y]
		for x in 8:
			if bits >> (7 - x) & 1:
				var px := x0 + x
				var py := y0 + y
				if px >= 0 and py >= 0 and px < W and py < H:
					img.set_pixel(px, py, EGA[color])


## The combat screens draw the frame tiles over their grey: black is left out (lab, chat 11).
var transparent_tiles := false
## The combat screen's frame (Curse's own glyphs for columns 0, 22 and 39 and its bottom on row 22): set by the screen.
var combat_frame := false
var _drawing_inner := false      # frame_main is drawing the view's inner box


func tile(col: int, row: int, index: int) -> void:
	# A fight's frame too (Silver Blades' border.pas DrawCombatFrame: the same symbols; Combat 173, the Well's ambush).
	if not _fixed.is_empty() and (combat_frame or not transparent_tiles) and index >= 20 and index <= 22:
		var cell := Vector2i(col, row)
		_fixed_cells[cell] = [index != 21, _drawing_inner]
		_fixed_put(cell)
		# Death Knights draws the moons on the fight's top bar too (game.json moons in_fights; Combat Chat 211, DOSBox: the
		# Coach's B, ECL1.16's fight, lab combat211 f3.png, columns 7-9, 18-20, 29-31).
		if row == 0 and index == 22 and (not combat_frame or bool(GameData.game().get("moons", {}).get("in_fights", false))):
			_moon_put(cell)
		# A cell across changes the ends of the uprights above and below it; with joints, any neighbour's shape.
		var joints := _fixed.has("tl")
		for d in [Vector2i(0, -1), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(1, 0)]:
			if _fixed_cells.has(cell + d) and (joints or (d.x == 0 and not _fixed_cells[cell + d][0])):
				_fixed_put(cell + d)
		return
	if not _frame.is_empty() and index >= 20 and index <= 22:
		index = _frame_tile(col, row, index)
	if index < 0 or index >= _tiles.size():
		return
	if not transparent_tiles:
		if _frame.is_empty():
			img.blit_rect(_tiles[index], Rect2i(0, 0, 8, 8), Vector2i(col * 8, row * 8))
		elif combat_frame:
			# Curse's combat frame: the glyphs' black and dark grey change places (DOSBox, cell by cell on two fights'
			# shots: lab data/c174/ps/aim.png and data/c182/cz/f1.png; cl1.png and f0.png agree).
			var t: Image = _tiles[index]
			for y in 8:
				for x in 8:
					var c := t.get_pixel(x, y)
					if c.a == 0:
						continue
					if c.is_equal_approx(EGA[0]):
						c = EGA[8]
					elif c.is_equal_approx(EGA[8]):
						c = EGA[0]
					img.set_pixel(col * 8 + x, row * 8 + y, c)
		else:
			img.blend_rect(_tiles[index], Rect2i(0, 0, 8, 8), Vector2i(col * 8, row * 8))
		return
	var t: Image = _tiles[index]
	for y in 8:
		for x in 8:
			var c := t.get_pixel(x, y)
			var drawn := c.r8 != 0 or c.g8 != 0 or c.b8 != 0
			if combat_frame and not _frame.is_empty() and c.a > 0 and c.is_equal_approx(EGA[8]):
				# Curse's combat palette swaps black and dark grey: the glyphs' black is the screen's grey (left out),
				# their dark grey shows black (Combat Chat 112: the rope's 30 knot cells, 134 pixels, against main's
				# frames of Dexam's first menu, ck97 a3, and the high priest's circle, ck103 a5 and a6: now equal).
				c = EGA[0]
			# Only inside the screen (Combat Chat 42: release builds don't check set_pixel's bounds).
			if drawn and col * 8 + x >= 0 and row * 8 + y >= 0 \
					and col * 8 + x < img.get_width() and row * 8 + y < img.get_height():
				img.set_pixel(col * 8 + x, row * 8 + y, c)


## A fixed frame's plain upright at a cell whatever its neighbours (Silver Blades' VIEW page: border.pas
## DrawCharViewFrame draws column 19 before the rule across row 16, which leaves the cells above and below it plain).
func fixed_side(col: int, row: int) -> void:
	var index := int(_fixed.get("side", -1))
	if index < 0 or index >= _tiles.size():
		return
	img.fill_rect(Rect2i(col * 8, row * 8, 8, 8), EGA[0])
	img.blend_rect(_tiles[index], Rect2i(0, 0, 8, 8), Vector2i(col * 8, row * 8))


## A moon's disc or the bar's end beside it on the top bar (see read_cell), over the bar just drawn; no moons, nothing.
## DOSBox (main chat 268's 42 days at Throtl's inn, data/c268/krynn/klab/days): the discs at x 64, 152 and 240 are
## Solinari's (white, 286-289), Lunitari's (red, 282-285) and Nuitari's (blue, 290-293) symbols, base + phase, on 41 of
## the 42 days (day 9, the day Solinari's phase turned, still showed the waning disc: open).
func _moon_put(cell: Vector2i) -> void:
	var m: Dictionary = GameData.game().get("moons", {})
	if m.is_empty():
		return
	var cols: Array = m.get("cols", [])
	for i in cols.size():
		var c := int(cols[i])
		var index := -1
		if cell.x == c - 1:
			index = int(m.get("bar_right_end", 0)) - 256
		elif cell.x == c + 1:
			index = int(m.get("bar_left_end", 0)) - 256
		elif cell.x == c:
			var phase := 2
			if read_cell.is_valid():
				phase = int(read_cell.call(String(m.cells[i]).hex_to_int())) & 3
			index = int(m.symbols[i]) - 256 + phase
		if index < 0 or index >= _tiles.size():
			continue
		# Death Knights' red full disc is colour 13, drawn (DOSBox, Combat 210's cap/w1, column 19 of the top bar).
		if bool(m.get("opaque", false)):
			img.blit_rect(_raw_tiles[index], Rect2i(0, 0, 8, 8), cell * 8)
			continue
		img.fill_rect(Rect2i(cell * 8, Vector2i(8, 8)), EGA[0])
		img.blend_rect(_tiles[index], Rect2i(0, 0, 8, 8), cell * 8)


## The fixed frame's symbol for a cell (see _fixed), drawn over black.
func _fixed_put(cell: Vector2i) -> void:
	var k: Array = _fixed_cells[cell]
	var pre := "inner_" if k[1] else ""
	var key := "bar"
	if _fixed.has("tl"):
		if _moon_cell(cell):
			return
		key = _joint(cell)
	elif not k[0]:
		var above: Array = _fixed_cells.get(cell + Vector2i(0, -1), [false, false])
		var below: Array = _fixed_cells.get(cell + Vector2i(0, 1), [false, false])
		key = "top" if above[0] else ("end" if below[0] else "side")
	var index := int(_fixed.get(pre + key, _fixed.get(key, -1)))
	if index < 0 or index >= _tiles.size():
		return
	img.fill_rect(Rect2i(cell * 8, Vector2i(8, 8)), EGA[0])
	img.blend_rect(_tiles[index], Rect2i(0, 0, 8, 8), cell * 8)


## A frame with corners and joints (Death Knights: game.json "frame" "fixed" with "tl"; DOSBox, the original's walking
## and party screens, every frame cell equal to one of 8X8D1 block 202's symbols, Combat 210's frames w1 and m1): each
## cell's symbol from which of its four neighbours are frame cells too.
func _joint(cell: Vector2i) -> String:
	var l := _fixed_cells.has(cell + Vector2i(-1, 0))
	var r := _fixed_cells.has(cell + Vector2i(1, 0))
	var u := _fixed_cells.has(cell + Vector2i(0, -1))
	var d := _fixed_cells.has(cell + Vector2i(0, 1))
	if u and d:
		if l and r and _fixed.has("cross"):
			return "cross"     # Combat 221 (DOSBox lab combat221 f/g51: VIEW's rule over the middle pillar at 19,16, symbol 268)
		return "t_right" if r and not l else ("t_left" if l and not r else "side")
	if l and r:
		return "t_down" if d else ("t_up" if u else "bar")
	if d:
		return "tl" if r else ("tr" if l else "side")
	if u:
		return "bl" if r else ("br" if l else "side")
	return "bar"


## A cell of the top bar a moon's disc or the bar's ends beside it hold (a neighbour's redraw leaves it).
func _moon_cell(cell: Vector2i) -> bool:
	if cell.y != 0 or (combat_frame and not bool(GameData.game().get("moons", {}).get("in_fights", false))):
		return false
	for c in GameData.game().get("moons", {}).get("cols", []):
		if absi(cell.x - int(c)) <= 1:
			return true
	return false


## A menu line: each item's first letter white, the rest green; the highlighted item
## (`selected`, the one Enter picks) all white, as the original shows it.
func menu_line(row: int, items: Array, col: int = 0, selected: int = -1) -> void:
	var c := col
	var i := 0
	_menu_hits = _menu_hits.filter(func(h: Array) -> bool: return h[0] != row)
	for it in items:
		var s := String(it)
		if s == "":
			continue
		if i == selected and inverse_highlight():
			text_inverse(c, row, s, WHITE)
		else:
			text(c, row, s.substr(0, 1), WHITE)
			text(c + 1, row, s.substr(1), WHITE if i == selected else GREEN)
		_menu_hits.append([row, c, c + s.length() - 1, s, s.substr(0, 1), _word_pixels(row, c, s.length())])
		c += s.length() + 1
		i += 1


## A menu given as the original's string, each word where the string puts it from column `col` (Curse's APPRAISE
## page: "  GEMS  JEWELRY EXIT" after "APPRAISE : "; main chat 195), word `selected` lit as menu_line lights it.
func menu_words(row: int, col: int, s: String, selected: int = -1) -> void:
	_menu_hits = _menu_hits.filter(func(h: Array) -> bool: return h[0] != row)
	var i := 0
	var at := 0
	while at < s.length():
		if s[at] == " ":
			at += 1
			continue
		var end := s.find(" ", at)
		if end < 0:
			end = s.length()
		var w := s.substr(at, end - at)
		var c := col + at
		if i == selected and inverse_highlight():
			# The light takes the spaces after the word but the last before the next word (DOSBox: "GEMS " lit in
			# "  GEMS  JEWELRY EXIT"; main chat 195).
			var nxt := end
			while nxt < s.length() and s[nxt] == " ":
				nxt += 1
			var lit := w + (" ".repeat(nxt - end - 1) if nxt < s.length() else "")
			text_inverse(c, row, lit, WHITE)
		else:
			text(c, row, w.substr(0, 1), WHITE)
			text(c + 1, row, w.substr(1), WHITE if i == selected else GREEN)
		_menu_hits.append([row, c, c + w.length() - 1, w, w.substr(0, 1), _word_pixels(row, c, w.length())])
		at = end
		i += 1


## Forgets row `row`'s menu words (a screen drawing a prompt where a menu was, without clear()).
func forget_menu(row: int) -> void:
	_menu_hits = _menu_hits.filter(func(h: Array) -> bool: return h[0] != row)


## Word-wraps `s` to `width` characters a line.
static func wrap(s: String, width: int) -> PackedStringArray:
	var out := PackedStringArray()
	for para in s.split("\n"):
		var line := ""
		for word in para.split(" "):
			while word.length() > width:
				if line != "":
					out.append(line)
					line = ""
				out.append(word.substr(0, width))
				word = word.substr(width)
			if line == "":
				line = word
				if word == "":
					continue
			elif line.length() + 1 + word.length() <= width:
				line += " " + word
			else:
				out.append(line)
				line = word
		out.append(line)
	return out


func frame_main(view_frame: bool = true, overland: bool = false) -> void:
	for c in 40:
		tile(c, 0, 22)
		tile(c, 16, 22)
		tile(c, 23, 22)
	for r in range(1, 23):
		tile(0, r, 21)
		tile(39, r, 21)
		if r < 16:
			tile(16, r, 21)
	for p in [Vector2i(0, 0), Vector2i(16, 0), Vector2i(39, 0), Vector2i(0, 16), Vector2i(16, 16),
			Vector2i(39, 16), Vector2i(0, 23), Vector2i(39, 23)]:
		tile(p.x, p.y, 20)
	if overland:
		tile(16, 16, 22)   # the wilderness screens have rope across under the view
	if not view_frame:
		return
	# The view's own frame.
	_drawing_inner = true
	for c in range(2, 15):
		tile(c, 2, 22)
		tile(c, 14, 22)
	for r in range(3, 14):
		tile(2, r, 21)
		tile(14, r, 21)
	for p in [Vector2i(2, 2), Vector2i(14, 2), Vector2i(2, 14), Vector2i(14, 14)]:
		tile(p.x, p.y, 20)
	_drawing_inner = false


## The walking screen. `view` is the 88x88 3D view (or event picture); `lines` the text
## box's lines (the last six show); `menu` the bottom line's items. `overland`: the
## wilderness screen; `wild`: its map view, 120x120 from (8, 8) with no frame of its own
## (an event picture there sits in the usual framed view).
## The walking screen's row-24 menu starts here (main sets it per menu: Curse's PARLAY has a one-space prompt).
var menu_col := 0
## The message box's colour (main sets it: Pools' PRINT colour, bank 0's 0x39; main chat 304).
var message_colour := GREEN
## A member's name still white from a script's list while Up / Down light another (main sets it; main chat 318).
var stale_lit := -1
## Pools (main chat 307): per row of the box, [column, colour] where each PRINT's own colour begins (main sets it before
## draw_walk, which clears it); a row with none is drawn in message_colour.
var message_runs: Array = []


func draw_walk(view: Image, party: Array, selected: int, place: String, lines: PackedStringArray,
		menu: Array, wild: bool = false, overland: bool = false, menu_selected: int = 0,
		white_line: int = -1) -> void:
	clear()
	frame_main(not wild, overland or wild)
	if wild and view != null:
		var w: Image = view.duplicate()
		w.convert(Image.FORMAT_RGBA8)
		img.blit_rect(w, Rect2i(0, 0, mini(w.get_width(), 120), mini(w.get_height(), 120)), Vector2i(8, 8))
	elif view != null:
		var v: Image = view.duplicate()
		v.convert(Image.FORMAT_RGBA8)
		if v.get_width() != 88 or v.get_height() != 88:
			v.resize(88, 88, Image.INTERPOLATE_NEAREST)
		img.blit_rect(v, Rect2i(0, 0, 88, 88), Vector2i(24, 24))
	party_list(party, selected)
	var mini := Automap.mini_up() and not wild
	if mini and place.ends_with(" SEARCH"):
		# P78 (Jeremy, 2026-11-17, low): the mini-map's window (cols 29-39) covers the place line's SEARCH; while it
		# shows, SEARCH stands on the row above, left of the window.
		place = place.left(place.length() - 7)
		text(17, 14, "SEARCH", GREEN)
	if mini and 17 + place.length() > 29 and place.rfind(" ") > 0:
		# Main chat 118 (low, QoL): with x and y both two digits the line reaches col 29, under the window's rope; the
		# time goes up to row 14 as SEARCH, ending at col 28 (SEARCH, when shown, ends at col 22).
		var cut := place.rfind(" ")
		var time := place.substr(cut + 1)
		place = place.left(cut)
		text(29 - time.length(), 14, time, GREEN)
	text(17, 15, place, GREEN)
	text_box(lines, message_colour, white_line)
	message_runs = []
	if not menu.is_empty():
		menu_line(24, menu, menu_col, menu_selected)
	if "ENCAMP" in menu:
		_walk_zones(overland)
	update()


## Curse's overland map (main chat 191; CurseOverland): the screen's top drawn again over the walking layout: the
## window frame and its rule across row 16 (no view, no party list, no place line), the picture at cell (1, 1), and the
## cursor's cell when shown. The text box and the menu below stay as drawn.
func overland_top(pic: Image, cursor: Vector2i, shown: bool) -> void:
	img.fill_rect(Rect2i(0, 0, W, 17 * 8), EGA[0])
	_zones.clear()
	# The frame cells under the picture are gone (Death Knights' joints: column 16 plain bar on rows 0 and 16, DOSBox
	# Combat 210 cap/b4, the death dragon).
	for cell in _fixed_cells.keys():
		if cell.y <= 16:
			_fixed_cells.erase(cell)
	for c in 40:
		tile(c, 0, 22)
		tile(c, 16, 22)
	for r in range(1, 16):
		tile(0, r, 21)
		tile(39, r, 21)
	for p in [Vector2i(0, 0), Vector2i(39, 0), Vector2i(0, 16), Vector2i(39, 16)]:
		tile(p.x, p.y, 20)
	if pic != null:
		img.blit_rect(pic, Rect2i(0, 0, mini(pic.get_width(), 304), mini(pic.get_height(), 120)), Vector2i(8, 8))
	overland_cursor(pic, cursor, shown)


## The overland cursor's cell: solid white when shown, the picture under it when hidden (mapcurs.pas).
func overland_cursor(pic: Image, cursor: Vector2i, shown: bool) -> void:
	if cursor.x < 1 or cursor.y < 1 or cursor.x > 38 or cursor.y > 15:
		return
	var at := cursor * 8
	if shown:
		img.fill_rect(Rect2i(at, Vector2i(8, 8)), EGA[15])
	elif pic != null:
		img.blit_rect(pic, Rect2i(at - Vector2i(8, 8), Vector2i(8, 8)), at)
	update()


## Mouse step 2b (C11-1): clicks in the view while the adventure menu is up. The 3D view: the left
## third turns left, the right third turns right, the middle steps forward, the bottom strip steps
## back (Left, Right, Up, Down). The wilderness map: the side clicked is the way stepped.
func _walk_zones(overland: bool) -> void:
	var view := Rect2i(8, 8, 120, 120)
	if overland:
		click_zone(view, func(p: Vector2i, _d: bool) -> void:
			var c := p - Vector2i(60, 60)
			if absi(c.x) > absi(c.y):
				MouseInput.press(KEY_RIGHT if c.x > 0 else KEY_LEFT)
			else:
				MouseInput.press(KEY_DOWN if c.y > 0 else KEY_UP))
		return
	click_zone(view, func(p: Vector2i, _d: bool) -> void:
		if p.y >= 96:
			MouseInput.press(KEY_DOWN)
		elif p.x < 40:
			MouseInput.press(KEY_LEFT)
		elif p.x >= 80:
			MouseInput.press(KEY_RIGHT)
		else:
			MouseInput.press(KEY_UP))


## A roster name's colour (the selected member's is white): light red for a member out of the fight's list (record
## +0x10D 0), yellow for one on the other side (+0x10E 1), light cyan otherwise (Talonius' Pool v1.3,
## DisplayCreatureName; DOSBox, Combat Chat 71: check 318's start at 3:0's temple, RHIANNON dead with +0x10D 1 in light
## cyan; ours drew every member at 0 HP or down in light red). Without a record: the old status test.
static func name_color(m: PartyMember) -> int:
	# Death Knights draws a member who can level up in light magenta (game.json name_level_up: the record byte and the
	# colour; Combat Chat 210, DOSBox: combat210/cap b1, w1, combat208's p1); the others cyan.
	var plain := CYAN
	var lu: Dictionary = GameData.game().get("name_level_up", {})
	var lu_at := String(lu.get("at", "")).hex_to_int() if lu.has("at") else -1
	if lu_at >= 0 and lu_at < m.raw.size() and m.raw[lu_at] != 0:
		plain = int(lu.get("colour", CYAN))
	if m.raw.size() > 0x10E:
		if m.raw[0x10D] == 0:
			return RED
		return YELLOW if m.raw[0x10E] == 1 else plain
	return RED if m.status >= PartyMember.STATUS_UNCONSCIOUS or m.hp <= 0 else plain


func party_list(party: Array, selected: int) -> void:
	text(17, 2, "NAME", WHITE)
	text(33, 2, "AC", WHITE)
	text(37, 2, "HP", WHITE)
	for i in mini(party.size(), 8):
		var m: PartyMember = party[i]
		text(17, 4 + i, m.name.left(15), WHITE if i == selected or i == stale_lit else name_color(m))
		# AC light green; HP light green at full strength, yellow below (as the original).
		var ac := str(m.ac)
		if bool(GameData.game().get("list_ac_from_cache", false)):
			# Pools (main chat 306, a small change in Combat's file; DOSBox pdlab p231_inn3: all six as 60 - record 0x1F2):
			# the record's cached AC while ours can't work it out from ITEM0 (docs/known-differences.md, Pools).
			ac = str(60 - m.cached_ac_60())
		text(35 - ac.length(), 4 + i, ac, GREEN)
		var hp := str(m.hp)
		text(39 - hp.length(), 4 + i, hp, GREEN if m.hp >= m.hp_max else YELLOW)


## The text area (rows 17-22). white_line: one line drawn white (a vertical menu's choice).
func text_box(lines: PackedStringArray, color: int = GREEN, white_line: int = -1) -> void:
	var start := maxi(lines.size() - 6, 0)
	for i in range(start, lines.size()):
		if i == white_line and inverse_highlight():
			# Main chat 191 (DOSBox, Curse's JOURNEY ON list: SHADOWDALE black on white, the fill the text's width).
			text_inverse(1, 17 + i - start, lines[i], WHITE)
			continue
		if i != white_line and i < message_runs.size() and not (message_runs[i] as Array).is_empty():
			var runs: Array = message_runs[i]
			for k in runs.size():
				var col := int(runs[k][0])
				var end := int(runs[k + 1][0]) if k + 1 < runs.size() else lines[i].length()
				text(1 + col, 17 + i - start, lines[i].substr(col, end - col), int(runs[k][1]))
			continue
		text(1, 17 + i - start, lines[i], WHITE if i == white_line else color)


func update() -> void:
	_unlit = img.duplicate()
	_show()


## The picture with the menu word under the pointer lit as the highlighted item (white; Curse's in inverse). P177
## (Jeremy, 0.1.9, Curse): white letters over Curse's inverse lit NO drew a solid white block, and a row redrawn with no
## menu (Tilverton's weapon shop sign on row 24) still lit its old words: a word lights only while it is still drawn.
func _show() -> void:
	var shown := img
	var hit := _hit_at(_hover)
	if not hit.is_empty() and MouseInput.on() and _unlit != null and _word_still_drawn(hit):
		shown = _unlit.duplicate()
		var keep := img
		img = shown
		if inverse_highlight():
			text_inverse(hit[1], hit[0], hit[3], WHITE)
		else:
			text(hit[1], hit[0], hit[3], WHITE)
		img = keep
	elif _unlit != null:
		shown = _unlit
	texture = ImageTexture.create_from_image(shown)


## The pixels of a menu word's cells as drawn (to tell whether it is still on the screen).
func _word_pixels(row: int, col: int, n: int) -> PackedByteArray:
	return _word_pixels_in(img, row, col, n)


func _word_still_drawn(hit: Array) -> bool:
	return hit.size() < 6 or _word_pixels_in(_unlit, hit[0], hit[1], String(hit[3]).length()) == hit[5]


func _word_pixels_in(im: Image, row: int, col: int, n: int) -> PackedByteArray:
	var r := Rect2i(col * 8, row * 8, n * 8, 8).intersection(Rect2i(0, 0, im.get_width(), im.get_height()))
	return im.get_region(r).get_data() if r.size.x > 0 else PackedByteArray()


## Row 24's first menu word (the one a double click on a list line chooses).
func _first_menu_word() -> Array:
	var best: Array = []
	for h in _menu_hits:
		if h[0] == 24 and (best.is_empty() or h[1] < best[1]):
			best = h
	return best


func _hit_at(cell: Vector2i) -> Array:
	for h in _menu_hits:
		if cell.y == h[0] and cell.x >= h[1] and cell.x <= h[2]:
			return h
	return []


## The picture's pixel (320 x 200) under a point in this control's own coordinates.
func _px_at(pos: Vector2) -> Vector2i:
	if size.x <= 0.0 or size.y <= 0.0:
		return Vector2i(-1, -1)
	var k := minf(size.x / W, size.y / H)
	var p := (pos - (size - Vector2(W, H) * k) / 2.0) / k
	return Vector2i(int(floor(p.x)), int(floor(p.y)))


## The text cell (8x8, 40x25) under a point in this control's own coordinates.
func _cell_at(pos: Vector2) -> Vector2i:
	if size.x <= 0.0 or size.y <= 0.0:
		return Vector2i(-1, -1)
	var k := minf(size.x / W, size.y / H)
	var p := (pos - (size - Vector2(W, H) * k) / 2.0) / k
	if p.x < 0.0 or p.y < 0.0 or p.x >= W or p.y >= H:
		return Vector2i(-1, -1)
	return Vector2i(int(p.x) / 8, int(p.y) / 8)


func _gui_input(event: InputEvent) -> void:
	if not MouseInput.on():
		return
	if event is InputEventMouseMotion:
		var cell := _cell_at((event as InputEventMouseMotion).position)
		if _hit_at(cell) != _hit_at(_hover):
			_hover = cell
			_show()
		_hover = cell
	elif event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		var b := event as InputEventMouseButton
		match b.button_index:
			MOUSE_BUTTON_LEFT:
				var cell := _cell_at(b.position)
				var hit := _hit_at(cell)
				if not hit.is_empty():
					accept_event()
					MouseInput.press_letter(hit[4])
				elif _list_rows.has(cell.y) and _list_chosen >= 0:
					accept_event()
					var to: int = _list_rows[cell.y]
					if to == _list_chosen:
						if b.double_click:
							var first := _first_menu_word()
							if not first.is_empty():
								MouseInput.press_letter(first[4])
							else:
								MouseInput.press(KEY_ENTER)      # a vertical menu: Enter takes the line
					else:
						var key: Key = _list_keys[1] if to > _list_chosen else _list_keys[0]
						for n in absi(to - _list_chosen):
							MouseInput.press(key)
				else:
					var px := _px_at(b.position)
					for z in _zones:
						var r: Rect2i = z[0]
						if r.has_point(px):
							accept_event()
							(z[1] as Callable).call(px - r.position, b.double_click)
							break
			MOUSE_BUTTON_RIGHT:
				accept_event()
				MouseInput.press(KEY_ESCAPE)
			MOUSE_BUTTON_WHEEL_UP:
				accept_event()
				MouseInput.press(KEY_UP)
			MOUSE_BUTTON_WHEEL_DOWN:
				accept_event()
				MouseInput.press(KEY_DOWN)
