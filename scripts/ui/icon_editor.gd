class_name IconEditor
extends Control
## The combat icon editor (camp ALTER → ICON, and the last step of character creation), as
## the original shows it: a grey page with the OLD and NEW icons in their READY and ACTION
## poses, and the menu
##   PARTS COLOR-1 COLOR-2 SIZE EXIT
##   PARTS → HEAD WEAPON EXIT → NEXT PREV KEEP EXIT     (record 0xBD head, 0xBE body/weapon:
##                                                       the CHEAD / CBODY pictures)
##   COLOR-1 (key 1), COLOR-2 (key 2) → WEAPON BODY HAIR SHIELD ARM LEG EXIT
##                                    → NEXT PREV KEEP EXIT  (COLOR-1 steps the low nibble,
##                                       COLOR-2 the high one; lab: NEXT goes 7, 8, 9...).
##     The parts' record bytes (lab, 2026-11-13: each part stepped a different number of
##     times in the original, then the saved records compared): WEAPON 0xC6, BODY 0xC1,
##     HAIR 0xC4, SHIELD 0xC5, ARM 0xC2, LEG 0xC3.
##   SIZE: small (record 0xC0 = 1) or normal (2) → SMALL KEEP EXIT (or LARGE KEEP EXIT): the word is the
##     size to switch to, its letter (S or L) switches and flips it; KEEP keeps, EXIT drops the change
##     (main chat 101, DOSBox: S, S, KEEP leaves a normal icon; S, L on a small one, EXIT leaves it small)
##   EXIT → IS THIS ICON OK? YES NO  (No goes back to the editor)
## KEEP keeps a change, EXIT drops it; both go back to the list the part was picked from
## (lab, 2026-11-13: the colour parts, or HEAD WEAPON).

signal finished(changed: bool)

var _screen: GameScreen
var _art: CombatArt
var _member: PartyMember
var _old := PackedByteArray()
var _new := PackedByteArray()
var _trial := PackedByteArray()      # the change being tried (NEXT/PREV) before KEEP
var _stage := "main"
var _field := 0                       # record offset being changed
var _nibble := 0                      # 0 low (COLOR-1), 4 high (COLOR-2)
var _back := "main"                   # the list NEXT PREV KEEP EXIT returns to
## Curse's SAVE <NAME>? (main chat 188, DOSBox lab data/c188/cr/a11.png): after IS THIS ICON OK? YES the page stays
## under the normal palette again (the page shows the combat palette, 0 and 8 swapped: Talonius' Curse chargen.pas
## CustomizePortrait, read only), so its grey turns black and the icons' outlines dark grey; the creator's question
## on row 24.
## Keys pass through to the creator while it shows (backdrop()).
var _question := ""
var _menu_at := 0
var backdrop_on := false
const PARTS := ["WEAPON", "BODY", "HAIR", "SHIELD", "ARM", "LEG"]
const PART_FIELDS := [0xC6, 0xC1, 0xC4, 0xC5, 0xC2, 0xC3]   # record byte of each part, in menu order


func open(game_path: String, m: PartyMember) -> void:
	_member = m
	_art = CombatArt.load_set(game_path)
	_old = m.raw.duplicate()
	_new = m.raw.duplicate()
	_trial = PackedByteArray()
	ShopScreen._fill(self, 0)
	if _screen == null:
		var bg := ColorRect.new()
		bg.color = Color.BLACK
		ShopScreen._fill(bg, 0)
		add_child(bg)
		_screen = GameScreen.new()
		ShopScreen._fill(_screen, 0)
		add_child(_screen)
	_stage = "main"
	backdrop_on = false
	visible = true
	_draw()


## Shows the last page again, black, with a YES NO question on row 24 (NO lit); keys go to the screen below.
func backdrop(question: String) -> void:
	_question = question
	_stage = "ask"
	backdrop_on = true
	visible = true
	_draw()


func end_backdrop() -> void:
	backdrop_on = false
	visible = false


## A game's own editor (content/<game>/game.json "icon_editor"; Curse, main chat 188: Talonius' Curse chargen.pas
## CustomizePortrait, read only; DOSBox lab data/c188/cr/a09-a11.png): "main" the first menu's words, "face" the colour
## list's third part after the second colour, "lit" the shared lit word shown (inverse in Curse) and taken by Enter,
## moved by Left / Right and ',' '.'; IS THIS ICON OK? opens with NO lit; "box" "curse" the boxes' 2-pixel edges.
func _cfg() -> Dictionary:
	return GameData.game().get("icon_editor", {})


func _lit() -> bool:
	return bool(_cfg().get("lit", false))


## The words on row 24 at the current stage.
func _words() -> Array:
	match _stage:
		"main": return _cfg().get("main", ["PARTS", "COLOR-1", "COLOR-2", "SIZE", "EXIT"])
		"parts": return ["HEAD", "WEAPON", "EXIT"]
		"colour":
			var w: Array = PARTS + ["EXIT"]
			if _nibble == 4 and _cfg().has("face"):
				w[2] = String(_cfg()["face"])
			return w
		"step": return ["NEXT", "PREV", "KEEP", "EXIT"]
		"size": return [_size_word(), "KEEP", "EXIT"]
		"ok": return ["YES", "NO"]
	return []


func _icon_box(x: int, y: int, d: PackedByteArray, attack: bool) -> void:
	var g := _screen
	if String(_cfg().get("box", "")) == "krynn":
		# Champions (game.json icon_editor box krynn; main chat 357, klab tr357 ca357_o8): both boxes light grey, white top
		# and left (two pixels at the left), dark grey right (two) and bottom, on the black page.
		g.img.fill_rect(Rect2i(x, y, 24, 24), GameScreen.EGA[7])
		g.img.fill_rect(Rect2i(x, y, 23, 1), GameScreen.EGA[15])
		g.img.fill_rect(Rect2i(x, y, 2, 23), GameScreen.EGA[15])
		g.img.fill_rect(Rect2i(x, y + 23, 1, 1), GameScreen.EGA[15])
		g.img.fill_rect(Rect2i(x + 23, y, 1, 1), GameScreen.EGA[8])
		g.img.fill_rect(Rect2i(x + 22, y + 1, 2, 23), GameScreen.EGA[8])
		g.img.fill_rect(Rect2i(x + 1, y + 23, 23, 1), GameScreen.EGA[8])
		var kic := _art.record_icon(d, attack)
		if kic != null:
			g.img.blend_rect(kic, Rect2i(0, 0, mini(kic.get_width(), 24), mini(kic.get_height(), 24)), Vector2i(x, y))
		return
	if String(_cfg().get("box", "")) == "bevel":
		# Pools (game.json icon_editor box bevel, box_fill; main chat 358, pdlab g358/pd/ic358c_p163a_start k03): both
		# boxes the combat cursor's shape (white top and left two columns, black bottom and right two columns, the corner
		# pixels as combat_screen.gd's _bevel) filled with the game's grey (Pools' 150,166,178, COMSPR's slot 87).
		var f: Array = _cfg().get("box_fill", [170, 170, 170])
		g.img.fill_rect(Rect2i(x, y, 24, 24), Color8(int(f[0]), int(f[1]), int(f[2])))
		g.img.fill_rect(Rect2i(x, y, 23, 1), GameScreen.EGA[15])
		g.img.fill_rect(Rect2i(x, y, 2, 23), GameScreen.EGA[15])
		g.img.fill_rect(Rect2i(x + 22, y + 1, 2, 23), GameScreen.EGA[0])
		g.img.fill_rect(Rect2i(x + 1, y + 23, 23, 1), GameScreen.EGA[0])
		g.img.set_pixel(x + 23, y, GameScreen.EGA[0])
		g.img.set_pixel(x, y + 23, GameScreen.EGA[15])
		var bic := _art.record_icon(d, attack)
		if bic != null:
			g.img.blend_rect(bic, Rect2i(0, 0, mini(bic.get_width(), 24), mini(bic.get_height(), 24)), Vector2i(x, y))
		return
	if String(_cfg().get("box", "")) == "curse":
		# The box as the original shows it under the combat palette (a10.png): READY light grey with white edges top
		# and left (two pixels at the left), ACTION the page's grey with light grey edges; black right (two) and bottom.
		var edge: Color = GameScreen.EGA[7 if attack else 15]
		g.img.fill_rect(Rect2i(x, y, 24, 24), GameScreen.EGA[8 if attack else 7])
		g.img.fill_rect(Rect2i(x, y, 23, 1), edge)
		g.img.fill_rect(Rect2i(x, y, 2, 23), edge)
		g.img.fill_rect(Rect2i(x, y + 23, 1, 1), edge)
		g.img.fill_rect(Rect2i(x + 23, y, 1, 1), GameScreen.EGA[0])
		g.img.fill_rect(Rect2i(x + 22, y + 1, 2, 23), GameScreen.EGA[0])
		g.img.fill_rect(Rect2i(x + 1, y + 23, 23, 1), GameScreen.EGA[0])
		var ic := _art.record_icon(d, attack)
		if ic != null:
			g.img.blend_rect(ic, Rect2i(0, 0, mini(ic.get_width(), 24), mini(ic.get_height(), 24)), Vector2i(x, y))
		return
	g.img.fill_rect(Rect2i(x, y, 24, 24), GameScreen.EGA[7])
	g.img.fill_rect(Rect2i(x, y, 24, 1), GameScreen.EGA[15])
	g.img.fill_rect(Rect2i(x, y, 1, 24), GameScreen.EGA[15])
	g.img.fill_rect(Rect2i(x + 23, y, 1, 24), GameScreen.EGA[0])
	g.img.fill_rect(Rect2i(x, y + 23, 24, 1), GameScreen.EGA[0])
	var icon := _art.record_icon(d, attack)
	if icon != null:
		g.img.blend_rect(icon, Rect2i(0, 0, mini(icon.get_width(), 24), mini(icon.get_height(), 24)), Vector2i(x, y))


func _draw() -> void:
	var g := _screen
	# Champions (game.json icon_editor black_page; main chat 357, klab tr357 ca357_o8): the page and row 24 black.
	var black_page := bool(_cfg().get("black_page", false))
	g.img.fill(GameScreen.EGA[0 if black_page else 8])
	# Curse (frame_swap): the frame's glyphs are drawn over the page's black (colour 0), so their see-through pixels show
	# dark grey under the combat palette, as their black lines (DOSBox ~/gbr/lab/data/w357/b10.png: seven dot pairs on
	# rows 5-6 and 189-190, dark grey; Combat 280). Ours drew them over the page's grey, which the swap made black.
	var frame_rects: Array[Rect2i] = [Rect2i(0, 0, 320, 8), Rect2i(0, 184, 320, 8), Rect2i(0, 8, 8, 176), Rect2i(312, 8, 8, 176)]
	if bool(_cfg().get("frame_swap", false)):
		for r in frame_rects:
			g.img.fill_rect(r, GameScreen.EGA[0])
	for c in 40:
		g.tile(c, 0, 22)
		g.tile(c, 23, 22)
	for r in range(1, 23):
		g.tile(0, r, 21)
		g.tile(39, r, 21)
	for p in [Vector2i(0, 0), Vector2i(39, 0), Vector2i(0, 23), Vector2i(39, 23)]:
		g.tile(p.x, p.y, 20)
	# Curse (icon_editor frame_swap; main 357's request, Combat 278): the frame shows under the combat palette too, so
	# its black lines are dark grey and its dark grey dots black (DOSBox ~/gbr/lab/data/w357/b10.png; ours'
	# data/w343/c_t357b/k14.png with this swap: 2,512 px apart to 14, seven frame dots). The SAVE question's whole-page
	# swap (normal palette again) puts the frame back.
	if bool(_cfg().get("frame_swap", false)):
		for r in frame_rects:
			_swap_0_8_in(g.img, r)
	var shown := _trial if not _trial.is_empty() else _new
	g.text(8, 6, "OLD", GameScreen.WHITE)
	_icon_box(32, 56, _old, false)
	_icon_box(104, 56, _old, true)
	g.text(3, 10, "READY", GameScreen.WHITE)
	g.text(11, 10, "ACTION", GameScreen.WHITE)
	g.text(8, 12, "NEW", GameScreen.WHITE)
	_icon_box(32, 104, shown, false)
	_icon_box(104, 104, shown, true)
	g.text(3, 16, "READY", GameScreen.WHITE)
	g.text(11, 16, "ACTION", GameScreen.WHITE)
	if _lit() and _stage != "ask":
		var w := _words()
		var at := 17 if _stage == "ok" else 0
		if _stage == "ok":
			g.text(0, 24, "IS THIS ICON OK?", 13)
		g.menu_line(24, w, at, EclVM.menu_lit(w.size()))
		# The combat palette shows colour 0 (the inverse word's letters) dark grey.
		for y in range(192, 200):
			for x in 320:
				if not black_page and g.img.get_pixel(x, y) == GameScreen.EGA[0]:
					g.img.set_pixel(x, y, GameScreen.EGA[8])
		g.update()
		return
	match _stage:
		"main":
			g.menu_line(24, ["PARTS", "COLOR-1", "COLOR-2", "SIZE", "EXIT"])
			# The keys for the colours are 1 and 2, and the original lights those (lab, 2026-11-13):
			# "COLOR-1" all green but its "1" white.
			for col in [6, 14]:
				g.text(col, 24, "C", GameScreen.GREEN)
				g.text(col + 6, 24, "12"[(col - 6) / 8], GameScreen.WHITE)
		"parts":
			g.menu_line(24, ["HEAD", "WEAPON", "EXIT"])
		"colour":
			g.menu_line(24, PARTS + ["EXIT"])
		"step":
			g.menu_line(24, ["NEXT", "PREV", "KEEP", "EXIT"])
		"size":
			g.menu_line(24, [_size_word(), "KEEP", "EXIT"])
		"ok":
			g.text(0, 24, "IS THIS ICON OK?", 13)
			g.menu_line(24, ["YES", "NO"], 17)
		"ask":
			_swap_0_8(g.img)
			g.text(0, 24, _question, 13)
			g.menu_line(24, ["YES", "NO"], _question.length() + 1, 1)
	g.update()


## The combat palette's swap undone on a drawn page: black and dark grey change places.
static func _swap_0_8(img: Image) -> void:
	_swap_0_8_in(img, Rect2i(0, 0, img.get_width(), img.get_height()))


static func _swap_0_8_in(img: Image, r: Rect2i) -> void:
	var k := GameScreen.EGA[0]
	var d := GameScreen.EGA[8]
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			var c := img.get_pixel(x, y)
			if c == k:
				img.set_pixel(x, y, d)
			elif c == d:
				img.set_pixel(x, y, k)


## The SIZE list's first word: the size the NEW icon would switch to.
func _size_word() -> String:
	var d := _trial if not _trial.is_empty() else _new
	return "SMALL" if d[0xC0] == 2 else "LARGE"


func _step(d: int) -> void:
	if _trial.is_empty():
		_trial = _new.duplicate()
	if _field == 0xBD or _field == 0xBE:
		var ids := _art.part_ids("CHEAD.DAX" if _field == 0xBD else "CBODY.DAX")
		if ids.is_empty():
			return
		var at := maxi(ids.find(_trial[_field]), 0)
		_trial[_field] = ids[posmod(at + d, ids.size())]
	else:
		var v := _trial[_field]
		var n := posmod(((v >> _nibble) & 15) + d, 16)
		_trial[_field] = (v & ~(15 << _nibble) & 0xFF) | (n << _nibble)


func _unhandled_input(event: InputEvent) -> void:
	if not visible or backdrop_on or not event is InputEventKey or not event.is_pressed():
		return
	get_viewport().set_input_as_handled()
	var k := (event as InputEventKey).keycode
	# Pools (game.json icon_editor esc_ignored; main chat 358, pdlab g358/pd/ie358_p163a_start k03-k21: no pixel
	# changes; Talonius' Pools chargen.pas CustomizeIcon takes no extended key, Esc's included, read only): Esc does
	# nothing on any of the page's menus or at IS THIS ICON OK?.
	if k == KEY_ESCAPE and bool(_cfg().get("esc_ignored", false)):
		return
	if _lit():
		var w := _words()
		if k in [KEY_LEFT, KEY_RIGHT, KEY_COMMA, KEY_PERIOD]:
			EclVM.menu_step(w.size(), -1 if k in [KEY_LEFT, KEY_COMMA] else 1)
			_draw()
			return
		if k in [KEY_ENTER, KEY_KP_ENTER]:
			k = OS.find_keycode_from_string(String(w[EclVM.menu_lit(w.size())]).left(1))
		for i in w.size():
			if OS.find_keycode_from_string(String(w[i]).left(1)) == k:
				EclVM.menu_hl = i     # a choice by letter leaves the light on its word
				break
	var was := _stage
	match _stage:
		"main":
			match k:
				KEY_P: _stage = "parts"
				KEY_1: _stage = "colour"; _nibble = 0
				KEY_2: _stage = "colour"; _nibble = 4
				KEY_S: _stage = "size"
				KEY_E, KEY_ESCAPE: _stage = "ok"
		"parts":
			match k:
				KEY_H: _field = 0xBD; _stage = "step"; _back = "parts"
				KEY_W: _field = 0xBE; _stage = "step"; _back = "parts"
				KEY_E, KEY_ESCAPE: _stage = "main"
		"colour":
			var i := ["W", "B", "H", "S", "A", "L"].find(OS.get_keycode_string(k))
			if _lit() and _nibble == 4 and _cfg().has("face"):
				i = ["W", "B", String(_cfg()["face"]).left(1), "S", "A", "L"].find(OS.get_keycode_string(k))
			if i >= 0:
				_field = PART_FIELDS[i]
				_stage = "step"
				_back = "colour"
			elif k == KEY_E or k == KEY_ESCAPE:
				_stage = "main"
		"size":
			if k == (KEY_S if _size_word() == "SMALL" else KEY_L):
				if _trial.is_empty():
					_trial = _new.duplicate()
				_trial[0xC0] = 1 if _trial[0xC0] == 2 else 2
			elif k == KEY_K:
				if not _trial.is_empty():
					_new = _trial
				_trial = PackedByteArray()
				_stage = "main"
			elif k == KEY_E or k == KEY_ESCAPE:
				_trial = PackedByteArray()
				_stage = "main"
		"step":
			match k:
				KEY_N: _step(1)
				KEY_P: _step(-1)
				KEY_K:
					if not _trial.is_empty():
						_new = _trial
					_trial = PackedByteArray()
					_stage = _back
				KEY_E, KEY_ESCAPE:
					_trial = PackedByteArray()
					_stage = _back
		"ok":
			if k == KEY_Y:
				var changed := _new != _old
				for off in [0xBD, 0xBE, 0xC0, 0xC1, 0xC2, 0xC3, 0xC4, 0xC5, 0xC6]:
					_member.raw[off] = _new[off]
				visible = false
				finished.emit(changed)
				return
			elif k == KEY_N:
				_stage = "main"
	if _lit() and _stage == "ok" and was != "ok":
		# YesNoMenu: NO lit; Silver Blades' (game.json icon_editor ok_lit 0; main chat 357, olab al357a k09; Talonius'
		# Silver chargen.pas asks with YES first, read only) YES.
		EclVM.menu_hl = int(_cfg().get("ok_lit", 1))
	_draw()
