class_name GameSettings
extends Control
## P178 (Jeremy, 2026-12-11 09:40, QoL): SETTINGS inside the game. Esc on the walking screen opens it (main.gd; the
## original's walking screen takes no Esc: main chat 245, DOSBox; the message log keeps H); K opens it too (the
## Conveniences' old key, kept as a shortcut for now: Jeremy, 2026-12-11 16:45).
## P198 (Jeremy, 2026-12-12 14:55, through the Lead): one SETTINGS screen holding every option. Two groups, one list:
##   every start menu SETTINGS entry (content/features.json), sound and volume first, then the rest in that file's
##   order; each takes effect as it changes (the automap when the screen closes: main.gd);
##   under THIS GAME, on its own page, the Conveniences' three switches (scripts/game/conveniences.gd), kept with each
##   saved game (they had their own screen on K until Jeremy's 16:45).
## Drawn as the start menu's SETTINGS: one line an item (hot letter white, name green, value cyan; the lit line all
## white), twelve to a page (rows 4-15), the lit item's help in the box under the rope, CHANGE EXIT with NEXT and PREV
## when they'd move. Up / Down / Home / End move the light (the page follows); C, Space or Enter changes the lit item
## (the next value), Left / Right step VOLUME down / up; N and P page when the menu shows them; an item's hot letter on
## the page shown lights and changes it; E, Esc or K go back to walking.

signal closed

## The start menu's SETTINGS items put first (the rest follow in content/features.json's order).
const FIRST := ["sound", "volume"]
const PER_PAGE := 12           # rows 4-15, above the box's rope (the start menu's SETTINGS_PER_PAGE)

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
	var rest: Array = []
	for f in FeatureText.settings():
		if String(f.setting) in FIRST:
			out.append({"setting": f})
		else:
			rest.append({"setting": f})
	out.sort_custom(func(a, b): return FIRST.find(String(a.setting.setting)) < FIRST.find(String(b.setting.setting)))
	out.append_array(rest)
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


func _settings_count(lines: Array) -> int:
	var n := 0
	for l in lines:
		if l.has("setting"):
			n += 1
	return n


## The page line `i` is on: the settings twelve to a page, THIS GAME on the page after them.
func _page(lines: Array, i: int) -> int:
	var n := _settings_count(lines)
	if i < n:
		return i / PER_PAGE
	return (n + PER_PAGE - 1) / PER_PAGE


func _pages(lines: Array) -> int:
	return _page(lines, lines.size() - 1) + 1 if not lines.is_empty() else 1


## The screen row of line `i`: a settings page from row 4; THIS GAME's title on row 4, its switches from row 6.
func _row(lines: Array, i: int) -> int:
	var n := _settings_count(lines)
	if i < n:
		return 4 + i % PER_PAGE
	return 4 + 1 + CONV_GAP + (i - n)


const CONV_GAP := 1      # blank rows between THIS GAME's title and its switches


## The lines on the page `page`, as indices.
func _on_page(lines: Array, page: int) -> Array:
	var out: Array = []
	for i in lines.size():
		if _page(lines, i) == page:
			out.append(i)
	return out


func _menu(lines: Array) -> Array:
	var page := _page(lines, _sel)
	var items: Array = FeatureText.menu("settings").duplicate()
	var at := maxi(items.find("EXIT"), 0)
	if page > 0:
		items.insert(at, "PREV")
	if page + 1 < _pages(lines):
		items.insert(at, "NEXT")
	return items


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
	var shown := _on_page(lines, _page(lines, _sel)) if not lines.is_empty() else []
	var title_done := false
	for i in shown:
		var line: Dictionary = lines[i]
		var row := _row(lines, i)
		if line.has("conv") and not title_done:
			g.text(2, 4, "THIS GAME", GameScreen.CYAN)
			title_done = true
		var label := _label(line)
		var lit: bool = i == _sel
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
	g.menu_line(24, _menu(lines))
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
	var page := _page(lines, _sel)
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
	elif key == KEY_N and "NEXT" in _menu(lines):
		_sel = _on_page(lines, page + 1)[0]
	elif key == KEY_P and "PREV" in _menu(lines):
		_sel = _on_page(lines, page - 1)[0]
	else:
		# A hot letter picks among the page shown (N and P page when the menu has them), as the start menu's SETTINGS.
		for i in _on_page(lines, page):
			if letter.length() == 1 and _label(lines[i]).begins_with(letter):
				_sel = i
				_change(lines[i])
				break
	_draw()
