class_name GameSettings
extends Control
## P178 (Jeremy, 2026-12-11 09:40, QoL): SETTINGS inside the game. Esc on the walking screen opens it (main.gd; the
## original's walking screen takes no Esc: main chat 245, DOSBox; the message log keeps H); K opens it too (the
## Conveniences' old key, kept as a shortcut for now: Jeremy, 2026-12-11 16:45). Two groups, one list:
##   the start menu's SETTINGS entries named in ITEMS (content/features.json), sound first;
##   under THIS GAME, the Conveniences' three switches (scripts/game/conveniences.gd), kept with each saved game
##   (they had their own screen on K until Jeremy's 16:45: one place for settings).
## Drawn as the start menu's SETTINGS: one line an item (hot letter white, name green, value cyan; the lit line all
## white), the lit item's help in the box under the rope, CHANGE EXIT. Up / Down / Home / End move the light; C, Space
## or Enter changes the lit item (the next value), Left / Right step VOLUME down / up; an item's hot letter lights and
## changes it; E, Esc or K go back to walking.

signal closed

## The start menu's SETTINGS items offered in the game (the others are read as a game starts).
const ITEMS := ["sound", "volume"]
const CONV_TITLE_GAP := 1      # blank rows between the two groups (the THIS GAME title sits in the last)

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


## Every line, in order: {"setting": f} for a start-menu entry, {"conv": i} for a Convenience (Conveniences.ITEMS[i]).
func _lines() -> Array:
	var out: Array = []
	for f in FeatureText.settings():
		if String(f.setting) in ITEMS:
			out.append({"setting": f})
	for i in Conveniences.ITEMS.size():
		out.append({"conv": i})
	return out


func _label(line: Dictionary) -> String:
	if line.has("conv"):
		return String(Conveniences.ITEMS[int(line.conv)][1])
	return String(line.setting.label)


func _value(line: Dictionary) -> String:
	if line.has("conv"):
		return "ON" if Conveniences.on(String(Conveniences.ITEMS[int(line.conv)][0])) else "OFF"
	var f: Dictionary = line.setting
	var vals: Array = f.get("values", [])
	var v := StartMenu.setting_value(String(f.setting))
	return String(vals[v]) if v < vals.size() else str(v)


## The screen row of line `i`: the settings from row 4, the Conveniences after a gap holding THIS GAME.
func _row(lines: Array, i: int) -> int:
	var n_set := 0
	for l in lines:
		if l.has("setting"):
			n_set += 1
	return 4 + i + (CONV_TITLE_GAP + 1 if i >= n_set else 0)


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
	for p in [Vector2i(0, 0), Vector2i(39, 0), Vector2i(0, 16), Vector2i(39, 16), Vector2i(0, 23), Vector2i(39, 23)]:
		g.tile(p.x, p.y, 20)
	g.text(2, 2, "SETTINGS", GameScreen.WHITE)
	var lines := _lines()
	_sel = clampi(_sel, 0, maxi(lines.size() - 1, 0))
	var title_done := false
	for i in lines.size():
		var line: Dictionary = lines[i]
		var row := _row(lines, i)
		if line.has("conv") and not title_done:
			g.text(2, row - 1, "THIS GAME", GameScreen.CYAN)
			title_done = true
		var label := _label(line)
		var lit := i == _sel
		g.text(4, row, label.substr(0, 1), GameScreen.WHITE)
		g.text(5, row, label.substr(1), GameScreen.WHITE if lit else GameScreen.GREEN)
		g.text(26, row, _value(line), GameScreen.WHITE if lit else GameScreen.CYAN)
		g.list_line(row, i)
	g.list_chosen(_sel)
	if not lines.is_empty():
		var sel: Dictionary = lines[_sel]
		if sel.has("conv"):
			var row := 17
			var help: Array = Conveniences.ITEMS[int(sel.conv)][2]
			for k in help.size():
				for l in GameScreen.wrap(String(help[k]), 38):
					if row <= 22:
						g.text(1, row, l, GameScreen.GREEN if k == 0 else GameScreen.CYAN)
					row += 1
		else:
			var box := FeatureText.box_lines(sel.setting, true)
			for i in box.size():
				if String(box[i][0]) != "":
					g.text(1, 17 + i, box[i][0], box[i][1])
	g.menu_line(24, FeatureText.menu("settings"))
	g.update()


func _close() -> void:
	visible = false
	closed.emit()


func _change(line: Dictionary) -> void:
	if line.has("conv"):
		var n := String(Conveniences.ITEMS[int(line.conv)][0])
		Conveniences.set_on(n, not Conveniences.on(n))
	else:
		StartMenu.change_setting(String(line.setting.setting))      # VOLUME: up a step, 10 back to 1


func _input(event: InputEvent) -> void:
	if not visible or not event is InputEventKey:
		return
	get_viewport().set_input_as_handled()      # the walking screen under it reads no key meanwhile
	if not event.pressed:
		return
	var key := (event as InputEventKey).keycode
	if key in [KEY_ESCAPE, KEY_E, KEY_K]:
		_close()
		return
	var lines := _lines()
	if lines.is_empty():
		return
	var line: Dictionary = lines[_sel]
	var letter := OS.get_keycode_string(key).to_upper() if key != KEY_NONE else ""
	if event.is_action("ui_up"):
		_sel = (_sel + lines.size() - 1) % lines.size()
	elif event.is_action("ui_down"):
		_sel = (_sel + 1) % lines.size()
	elif key == KEY_HOME:
		_sel = 0
	elif key == KEY_END:
		_sel = lines.size() - 1
	elif key == KEY_LEFT or key == KEY_RIGHT:
		if line.has("setting") and String(line.setting.setting) == "volume":
			Speaker.save_level(Speaker.level() + (1 if key == KEY_RIGHT else -1))
		else:
			_change(line)
	elif event.is_action("ui_accept") or key == KEY_C or key == KEY_SPACE:
		_change(line)
	else:
		for i in lines.size():
			if letter.length() == 1 and _label(lines[i]).begins_with(letter):
				_sel = i
				_change(lines[i])
				break
	_draw()
