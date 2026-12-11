class_name GameSettings
extends Control
## P178 (Jeremy, 2026-12-11 09:40, QoL): SETTINGS inside the game. Esc on the walking screen opens it (main.gd; the
## original's walking screen takes no Esc: main chat 245, DOSBox; the message log keeps H). Sound first: the items are
## the start menu's SETTINGS entries named in ITEMS (content/features.json), drawn as there: one line an item (hot
## letter white, name green, value cyan; the lit line all white), the lit item's help in the box under the rope, CHANGE
## EXIT. Up / Down / Home / End move the light; C, Space or Enter changes the lit item (the next value), Left / Right
## step VOLUME down / up; an item's hot letter lights and changes it; E or Esc goes back to walking.

signal closed

## The start menu's SETTINGS items offered in the game (the others are read as a game starts).
const ITEMS := ["sound", "volume"]

var _screen: GameScreen
var _sel := 0


func open() -> void:
	ShopScreen._fill(self, 0)
	if _screen == null:
		var bg := ColorRect.new()
		bg.color = Color.BLACK
		ShopScreen._fill(bg, 0)
		add_child(bg)
		_screen = GameScreen.new()
		ShopScreen._fill(_screen, 0)
		add_child(_screen)
	_sel = 0
	visible = true
	_draw()


func _items() -> Array:
	var out: Array = []
	for f in FeatureText.settings():
		if String(f.setting) in ITEMS:
			out.append(f)
	return out


func _draw() -> void:
	var g := _screen
	g.clear()
	for c in 40:
		g.tile(c, 0, 22)
		g.tile(c, 16, 22)
		g.tile(c, 23, 22)
	for r in range(1, 23):
		g.tile(0, r, 21)
		g.tile(39, r, 21)
	for p in [Vector2i(0, 0), Vector2i(39, 0), Vector2i(0, 16), Vector2i(39, 16), Vector2i(0, 23), Vector2i(39, 23)]:
		g.tile(p.x, p.y, 20)
	g.text(2, 2, "SETTINGS", GameScreen.WHITE)
	var items := _items()
	_sel = clampi(_sel, 0, maxi(items.size() - 1, 0))
	for i in items.size():
		var f: Dictionary = items[i]
		var label := String(f.label)
		var vals: Array = f.get("values", [])
		var v := StartMenu.setting_value(String(f.setting))
		var lit := i == _sel
		g.text(4, 4 + i, label.substr(0, 1), GameScreen.WHITE)
		g.text(5, 4 + i, label.substr(1), GameScreen.WHITE if lit else GameScreen.GREEN)
		g.text(24, 4 + i, String(vals[v]) if v < vals.size() else str(v), GameScreen.WHITE if lit else GameScreen.CYAN)
		g.list_line(4 + i, i)
	g.list_chosen(_sel)
	if not items.is_empty():
		var lines := FeatureText.box_lines(items[_sel], true)
		for i in lines.size():
			if String(lines[i][0]) != "":
				g.text(1, 17 + i, lines[i][0], lines[i][1])
	g.menu_line(24, FeatureText.menu("settings"))
	g.update()


func _close() -> void:
	visible = false
	closed.emit()


func _change(id: String) -> void:
	StartMenu.change_setting(id)      # VOLUME: up a step, 10 back to 1


func _input(event: InputEvent) -> void:
	if not visible or not event is InputEventKey:
		return
	get_viewport().set_input_as_handled()      # the walking screen under it reads no key meanwhile
	if not event.pressed:
		return
	var key := (event as InputEventKey).keycode
	if key in [KEY_ESCAPE, KEY_E]:
		_close()
		return
	var items := _items()
	if items.is_empty():
		return
	var id := String(items[_sel].setting)
	var letter := OS.get_keycode_string(key).to_upper() if key != KEY_NONE else ""
	if event.is_action("ui_up"):
		_sel = (_sel + items.size() - 1) % items.size()
	elif event.is_action("ui_down"):
		_sel = (_sel + 1) % items.size()
	elif key == KEY_HOME:
		_sel = 0
	elif key == KEY_END:
		_sel = items.size() - 1
	elif key == KEY_LEFT or key == KEY_RIGHT:
		if id == "volume":
			Speaker.save_level(Speaker.level() + (1 if key == KEY_RIGHT else -1))
		else:
			_change(id)
	elif event.is_action("ui_accept") or key == KEY_C or key == KEY_SPACE:
		_change(id)
	else:
		for i in items.size():
			if letter != "" and String(items[i].label).begins_with(letter):
				_sel = i
				_change(String(items[i].setting))
				break
	_draw()
