class_name ConveniencesScreen
extends Control
## The Conveniences (QoL; Jeremy, ideas Decisions 2026-12-05 07:47; main chat 201): K on the walking screen opens it.
## Three switches the saved game keeps (Conveniences, scripts/game/conveniences.gd), every one off in a new game. As
## SETTINGS draws its list: one line a switch (hot letter white, name green, value cyan; the lit line all white), the
## lit switch's help in the box under the rope, CHANGE EXIT. Up / Down / Home / End move the light; C or Enter changes
## the lit switch, its hot letter changes that one; E, Esc or K go back to walking.

signal closed

const ITEMS := [
	["identify", "AUTO IDENTIFY", [
		"AN ITEM TAKEN FROM A TREASURE OR BOUGHT SHOWS ITS TRUE NAME AND BONUS AT ONCE, CURSED ITEMS TOO. FREE.",
		"THE ORIGINAL: 200 GP AT A SHOP'S ID."]],
	["keep_xp", "FULL EXPERIENCE KEPT", [
		"TRAINING KEEPS ALL THE EXPERIENCE; ONE TRAIN TAKES EVERY LEVEL IT REACHES, 1000 GP EACH.",
		"THE ORIGINAL CUTS IT TO ONE POINT SHORT OF THE LEVEL AFTER NEXT."]],
	["anywhere", "LEVEL UP ANYWHERE", [
		"A LEVEL IS TRAINED AS SOON AS THE EXPERIENCE REACHES IT, ON THE WALKING SCREEN: NO HALL, NO FEE.",
		"THE ORIGINAL TRAINS ONLY AT A HALL, FOR 1000 GP."]],
]
const MENU := ["CHANGE", "EXIT"]

var _scr: GameScreen
var _sel := 0


func open() -> void:
	ShopScreen._fill(self, 0)
	if _scr == null:
		var bg := ColorRect.new()
		bg.color = Color.BLACK
		ShopScreen._fill(bg, 0)
		add_child(bg)
		_scr = GameScreen.new()
		ShopScreen._fill(_scr, 0)
		add_child(_scr)
	_sel = 0
	visible = true
	_draw()


func _draw() -> void:
	var g := _scr
	g.clear()
	for c in 40:
		g.tile(c, 0, 22)
		g.tile(c, 16, 22)
		g.tile(c, 23, 22)
	for r in range(1, 23):
		g.tile(0, r, 21)
		g.tile(39, r, 21)
	for p in [Vector2i(0, 0), Vector2i(39, 0), Vector2i(0, 23), Vector2i(39, 23), Vector2i(0, 16), Vector2i(39, 16)]:
		g.tile(p.x, p.y, 20)
	g.text(2, 2, "CONVENIENCES", GameScreen.WHITE)
	g.text(28, 2, "THIS GAME", GameScreen.CYAN)
	for i in ITEMS.size():
		var row := 4 + i
		var lit := i == _sel
		var label := String(ITEMS[i][1])
		g.text(3, row, label.left(1), GameScreen.WHITE)
		g.text(4, row, label.substr(1), GameScreen.WHITE if lit else GameScreen.GREEN)
		g.text(26, row, "ON" if Conveniences.on(String(ITEMS[i][0])) else "OFF", GameScreen.WHITE if lit else GameScreen.CYAN)
		g.list_line(row, i)
	g.list_chosen(_sel)
	var row := 17
	var help: Array = ITEMS[_sel][2]
	for k in help.size():
		for line in GameScreen.wrap(String(help[k]), 38):
			if row <= 22:
				g.text(1, row, line, GameScreen.GREEN if k == 0 else GameScreen.CYAN)
			row += 1
	g.menu_line(24, MENU)
	g.update()


func _change(i: int) -> void:
	var n := String(ITEMS[i][0])
	Conveniences.set_on(n, not Conveniences.on(n))


func _input(event: InputEvent) -> void:
	if not visible or not event is InputEventKey:
		return
	get_viewport().set_input_as_handled()      # the walking screen under it reads no key meanwhile
	if not event.pressed:
		return
	var key := (event as InputEventKey).keycode
	if key in [KEY_ESCAPE, KEY_E, KEY_K]:
		visible = false
		closed.emit()
		return
	if event.is_action("ui_up"):
		_sel = (_sel + ITEMS.size() - 1) % ITEMS.size()
	elif event.is_action("ui_down"):
		_sel = (_sel + 1) % ITEMS.size()
	elif key == KEY_HOME:
		_sel = 0
	elif key == KEY_END:
		_sel = ITEMS.size() - 1
	elif key in [KEY_C, KEY_ENTER, KEY_KP_ENTER]:
		_change(_sel)
	else:
		for i in ITEMS.size():
			if String(ITEMS[i][1]).unicode_at(0) == key:
				_sel = i
				_change(i)
	_draw()
