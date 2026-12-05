class_name CurseEnding
extends EndingScreen
## Curse of the Azure Bonds' ending (PROGRAM 8 after Tyranthraxus; main chat 200). The rules from Talonius' Curse
## ending.pas WinGame, PlayFinalAnim, VictoryAnim and textrend.pas DisplayMessageWindow (read only); the look from the
## Player's film of the original (p128g1, `Claude outputs/p128_curse_win/`, 648-700 s, frames compared by hand).
## Everything shown comes from the player's own game files: the words are GAME.OVR's Pascal strings (game.json
## "ending": where the first one lies and which strings make each screen), the pictures PIC, HEAD, BODY and BIGPIC blocks.
##
## Six screens, the text typed into the box (columns 1-38, rows 17-22) at game speed x 3 ms a character while the
## typewriter is on, laid out as a script's PRINTs (PrintWrap, each string apart):
##   1. over the screen as the fight's end left it (the view, the place line, the bottom row's last menu); then
##      PRESS ANY KEY TO CONTINUE. (light magenta, row 24) and a key.
##   2. the box cleared, the text, animation 74 once in the view (cell 3, 3); a key (the bottom line still shows the
##      prompt from screen 1), then the bottom line cleared.
##   3. the same with animation 75.
##   4. the text, animation 77 played (10 - speed) x 2 times, then the portrait (head and body 65) in the view; no key.
##   5. the text; a key; the bottom line cleared; the overland layout's top with big picture 122.
##   6. the text, then fireworks over the picture's sky until a key (the key is noticed when a burst ends).
## Then `finished`: main heals and revives the party, marks the game won and opens the hall's menu (eclvm.pas
## EclProgram 8).
##
## Not as the original: the disk's LOADING...PLEASE WAIT line before animations 75 and 77 (a disk wait, not drawn); the
## fireworks draw on their own random generator (the original's Random: the game's dice after the win differ) and a
## burst starts about every 2 s (the original polls Random(10000) < 1 as fast as the machine runs); the palette flash
## (1 ms) is left out.

const BOX := Rect2i(8, 17 * 8, 38 * 8, 6 * 8)
const VIEW_AT := Vector2i(24, 24)
const PRESS := "PRESS ANY KEY TO CONTINUE."
const MAGENTA := 13

var game_path := ""
## The screen as main left it (screen 1 draws over it).
var start_image: Image = null
var typewriter := true

var _texts: Array = []        # the screens' strings (each an Array of String)
var _press := PRESS
var _keys := 0                # keys typed and not yet read (the BIOS buffer)
var _waiting := false
var _rng := RandomNumberGenerator.new()
var _fireworks := false
var _sky: Image = null        # the screen without the stars


func open(path: String) -> void:
	game_path = path
	ShopScreen._fill(self, 0)
	if _screen == null:
		var bg := ColorRect.new()
		bg.color = Color.BLACK
		ShopScreen._fill(bg, 0)
		add_child(bg)
		_screen = GameScreen.new()
		ShopScreen._fill(_screen, 0)
		add_child(_screen)
	_read_texts()
	_keys = 0
	_rng.randomize()
	visible = true
	if start_image != null:
		_screen.img = start_image.duplicate()
		_screen.update()
	_run()


static func _cfg() -> Dictionary:
	return GameData.game().get("ending", {})


## True when the game's content has Curse's ending (game.json "ending" "kind" "curse").
static func active() -> bool:
	return String(_cfg().get("kind", "")) == "curse"


## GAME.OVR's strings: one after another from "texts_at" (each a length byte, then the text); "screens" lists each
## screen's string numbers, "press" the prompt's.
func _read_texts() -> void:
	_texts = []
	var d := GameData.read_bytes(game_path.path_join("GAME.OVR"))
	var at := String(_cfg().get("texts_at", "0")).hex_to_int()
	var all: Array = []
	var n := int(_cfg().get("count", 0))
	while all.size() < n and at > 0 and at < d.size():
		var l := d[at]
		all.append(d.slice(at + 1, at + 1 + l).get_string_from_ascii().to_upper())
		at += 1 + l
	for s in _cfg().get("screens", []):
		var t: Array = []
		for i in s:
			if int(i) < all.size():
				t.append(all[int(i)])
		_texts.append(t)
	var p := int(_cfg().get("press", -1))
	if p >= 0 and p < all.size():
		_press = all[p]


func _speed() -> int:
	return clampi(CampScreen.speed, 0, 10)


func _input(event: InputEvent) -> void:
	if not visible or not event is InputEventKey:
		return
	get_viewport().set_input_as_handled()
	var k := event as InputEventKey
	if k.pressed and not k.echo and not k.keycode in [KEY_SHIFT, KEY_CTRL, KEY_ALT, KEY_META, KEY_CAPSLOCK]:
		_keys += 1


func _wait(sec: float) -> void:
	if sec <= 0.0:
		return
	await get_tree().create_timer(sec, true).timeout


## A key: one already typed is read at once.
func _key() -> void:
	while _keys == 0 and visible:
		await get_tree().process_frame
	_keys = maxi(_keys - 1, 0)


func _run() -> void:
	var screens := _texts.size()
	for i in screens:
		_clear_box()
		await _type(_texts[i])
		match i:
			0:
				await _pause()
			1, 2:
				await _play_anim(int(_cfg().get("anims", [74, 75, 77])[i - 1]), 1)
				await _pause()
				_clear_bottom()
			3:
				await _play_anim(int(_cfg().get("anims", [74, 75, 77])[2]), maxi((10 - _speed()) * 2, 1))
				_portrait()
			4:
				await _pause()
				_clear_bottom()
				_big_picture()
			5:
				await _fireworks_until_key()
	_end()


func _clear_box() -> void:
	_screen.img.fill_rect(BOX, GameScreen.EGA[0])
	_screen.update()


func _clear_bottom() -> void:
	_screen.img.fill_rect(Rect2i(0, 24 * 8, GameScreen.W, 8), GameScreen.EGA[0])
	_screen.update()


func _pause() -> void:
	_clear_bottom()
	_screen.text(0, 24, _press, MAGENTA)
	_screen.update()
	await _key()


## The strings typed one character at a time, laid out as PRINTs with seams between them.
func _type(strings: Array) -> void:
	var s := ""
	var seams := PackedInt32Array()
	for t in strings:
		if s != "":
			seams.append(s.length())
		s += String(t)
	var rows := PrintWrap.lines(s, 38, seams)
	var per := _speed() * 0.003 if typewriter else 0.0
	for r in mini(rows.size(), 6):
		var line: String = rows[r]
		if per <= 0.0:
			_screen.text(1, 17 + r, line, GameScreen.GREEN)
			continue
		for c in line.length():
			_screen.text(1 + c, 17 + r, line[c], GameScreen.GREEN)
			_screen.update()
			await _wait(per)
	_screen.update()


func _pic_block(stem: String, id: int) -> PackedByteArray:
	for n in range(1, 10):
		var p := GameData.real_path(game_path.path_join("%s%d.DAX" % [stem, n]))
		if not FileAccess.file_exists(p):
			continue
		var dax := DaxFile.open(p)
		if dax != null and dax.blocks.has(id):
			return dax.blocks[id]
	return PackedByteArray()


func _put(im: Image, at: Vector2i) -> void:
	var f := im.duplicate()
	f.convert(Image.FORMAT_RGBA8)
	_screen.img.blit_rect(f, Rect2i(Vector2i.ZERO, f.get_size()), at)
	_screen.update()


## PlayFinalAnim: each frame for its delay x (speed + 3) hundredths, `cycles` times; the last frame stays.
func _play_anim(id: int, cycles: int) -> void:
	var block := _pic_block("PIC", id)
	if block.is_empty():
		return
	var frames := EgaPicture.xor_frames(block)
	var pic := EgaPicture.decode_animated(block)
	if frames.is_empty():
		var one := EgaPicture.decode_any(block)
		if one != null and not one.frames.is_empty():
			_put(one.frames[0], VIEW_AT)
		return
	for c in cycles:
		for f in frames.size():
			_put(frames[f], VIEW_AT)
			var d := 1
			if pic != null and f < pic.delays.size():
				d = maxi(int(pic.delays[f]), 1)
			await _wait(d * (_speed() + 3) / 100.0)


func _portrait() -> void:
	var id := int(_cfg().get("portrait", 65))
	var img := Image.create_empty(88, 88, false, Image.FORMAT_RGBA8)
	img.fill(GameScreen.EGA[0])
	for part in [["HEAD", 0], ["BODY", 40]]:
		var b := _pic_block(String(part[0]), id)
		var p := EgaPicture.decode_any(b) if not b.is_empty() else null
		if p != null and not p.frames.is_empty():
			var f: Image = p.frames[0].duplicate()
			f.convert(Image.FORMAT_RGBA8)
			img.blit_rect(f, Rect2i(Vector2i.ZERO, f.get_size()), Vector2i(0, int(part[1])))
	_put(img, VIEW_AT)


func _big_picture() -> void:
	var b := _pic_block(String(CurseOverland._cfg().get("file", "BIGPIC")), int(_cfg().get("big_picture", 122)))
	var p := EgaPicture.decode_any(b) if not b.is_empty() else null
	var pic: Image = null
	if p != null and not p.frames.is_empty():
		pic = p.frames[0].duplicate()
		pic.convert(Image.FORMAT_RGBA8)
	_screen.overland_top(pic, Vector2i(-1, -1), false)
	_screen.update()


# --- The fireworks (VictoryAnim, StepSpark, InitStarField, RunStarField) -----------------------------------------------

func _px(x: int, y: int, c: int) -> void:
	if y > 8 and y < 65 and x >= 0 and x < GameScreen.W:
		_screen.img.set_pixel(x, y, GameScreen.EGA[c])


func _fireworks_until_key() -> void:
	_sky = _screen.img.duplicate()
	while visible:
		await _wait(_rng.randf_range(0.5, 3.5))
		await _burst()
		if _keys > 0:
			_keys = 0
			return


## Pascal's div: toward zero.
static func _div(a: int, b: int) -> int:
	return int(a / b) if a >= 0 else -int(-a / b)


func _burst() -> void:
	var sizes := [0, 1, 1, 1]
	for i in range(1, _rng.randi_range(1, 2) + 1):
		sizes[i] = _rng.randi_range(2, 6)
	var vx0 := _rng.randi_range(35, 54)
	var vy0 := -_rng.randi_range(50, 54)
	# The spark's path, first without drawing (60 steps of 15 ms), to find where it bursts.
	var s := [65, 65, vx0, vy0]
	await _spark(s, false)
	var stars := _init_field(s[0], s[1], s[2], s[3], sizes)
	s = [65, 65, vx0, vy0]
	await _spark(s, true)
	await _run_field(stars)


func _spark(s: Array, draw: bool) -> void:
	var xf: int = s[0] * 32
	var yf: int = s[1] * 32
	for k in 60:
		xf += s[2]
		yf += s[3] + 1
		var nx := _div(xf, 32)
		var ny := _div(yf, 32)
		s[3] += 1
		if draw:
			_screen.img = _sky.duplicate()
			_px(nx, ny, _rng.randi_range(8, 14))
			_screen.update()
		await _wait(0.015)
		s[0] = nx
		s[1] = ny
	xf += s[2]
	yf += s[3] + 1
	s[0] = _div(xf, 32)
	s[1] = _div(yf, 32)
	s[3] += 1
	if draw:
		_screen.img = _sky.duplicate()
		_screen.update()


func _init_field(px: int, py: int, bvx: int, bvy: int, mask: Array) -> Dictionary:
	var colors := []
	var layers := []
	var longest := 0
	for i in range(1, 4):
		var c := [1, 1, 1, 1, 1, 1]
		if int(mask[i]) > 1:
			c[1] = 15
		c[2] = 15
		if int(mask[i]) > 1:
			c[3] = int(mask[i]) + 8
		c[4] = int(mask[i])
		c[5] = 1
		colors.append(c)
		var t4 := _rng.randi_range(25, 44)
		longest = maxi(longest, t4)
		var t2 := _rng.randi_range(5, 9)
		var t3 := t2 + 15
		var a := _rng.randf() * TAU
		var b := _rng.randf() * TAU
		var lvx := bvx + int((_rng.randi_range(24, 33)) * cos(a) * cos(b))
		var lvy := bvy + int((_rng.randi_range(24, 33)) * sin(a) * cos(b))
		var layer := []
		for j in 40:
			a = _rng.randf() * TAU
			b = _rng.randf() * TAU
			layer.append({"x": px, "y": py, "fx": px * 32, "fy": py * 32,
				"vx": lvx + int(16.0 * cos(a) * cos(b)), "vy": lvy + int(16.0 * sin(a) * cos(b)), "size": 1,
				"tail": [0, 1, t2 + _rng.randi_range(0, 6) - 4, t3 + _rng.randi_range(0, 10) - 6,
					t4 - _rng.randi_range(0, 6), 99999]})
		layers.append(layer)
	return {"colors": colors, "layers": layers, "ticks": longest + 1}


func _run_field(f: Dictionary) -> void:
	for tick in range(1, int(f.ticks) + 1):
		_screen.img = _sky.duplicate()
		for li in 3:
			for st in f.layers[li]:
				st.fx += st.vx
				st.fy += st.vy
				if tick % 6 == 0:
					st.vy += 1
				if st.vx > 0:
					st.vx -= 1
				elif st.vx < 0:
					st.vx += 1
				if int(st.tail[st.size]) < tick and st.size < 5:
					st.size += 1
				st.x = _div(st.fx, 32)
				st.y = _div(st.fy, 32)
				_px(st.x, st.y, int(f.colors[li][st.size]))
		_screen.update()
		await _wait(0.03)
	_screen.img = _sky.duplicate()
	_screen.update()


func _end() -> void:
	visible = false
	finished.emit()


## EndingScreen's _draw is also Godot's CanvasItem draw callback (called as the node shows): Pool's page must not draw here.
func _draw() -> void:
	pass
