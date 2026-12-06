class_name CharacterModify
extends Control
## MODIFY CHARACTER (the party menu), as the original: the character page with one value
## in magenta; Up/Down choose STR..CHA or HP (wrapping), Right/Left raise or lower it within
## the race's and class's limits (STR 18 goes on to 18(01)..18(99) for a fighter, as far as
## race and sex allow; HP from 1 to the classes' dice at their most, with CON);
## "MODIFY CHARACTER: KEEP EXIT". Lab-checked on a new dwarf fighter.
## Offered, as here, for characters who have not adventured yet (no experience).
## Curse (main chat 205; the game's party_menu.modify rules: Talonius' Curse chargen.pas ModifyCharacterMenu, read only;
## DOSBox, lab data/c205/p170): a starting experience and no change of class; eight rows (the name the eighth), End /
## Home move, the hit points' limits over every class held, "MODIFY: KEEP EXIT"; KEEP sets the permanent abilities.

signal finished(changed: bool)

var game_path := ""
var tables: ClassTables
var spells: SpellTable
var types: ItemTypes

var _rules: CreationRules
var _screen: GameScreen
var _member: PartyMember
var _d := PackedByteArray()
var _sel := 0
var _view: PartyMember
var _portrait: Image
var _cm := {}            # the game's MODIFY rules (party_menu.modify); empty: Pool's
var _npos := 1           # the name row's cursor (1-based)
var _choice := 0         # KEEP / EXIT lit (',' and '.' move it; Enter takes it)
var _wis_slot := false   # Curse: a Wisdom change left the 1st-level cleric slots at 1 (kept past EXIT: original's bug)


## Whether MODIFY CHARACTER opens for the member (else "<NAME> CAN'T BE MODIFIED."): Pool's for no experience; Curse's
## for a starting experience (party_menu.modify xp) and no change of class.
static func allowed(m: PartyMember) -> bool:
	var cm: Dictionary = GameData.game().get("party_menu", {}).get("modify", {})
	if cm.is_empty():
		return m.experience <= 0
	return m.experience in (cm.get("xp", [0]) as Array).map(func(v) -> int: return int(v)) \
			and CurseTraining.level_at_change(m) == 0


func open(path: String, m: PartyMember, portrait: Image) -> void:
	game_path = path
	_rules = CreationRules.shared(path)
	_member = m
	_d = m.to_record()
	_portrait = portrait
	_sel = 0
	_cm = GameData.game().get("party_menu", {}).get("modify", {})
	_npos = 1
	_choice = 0
	_wis_slot = false
	ShopScreen._fill(self, 0)
	if _screen == null:
		var bg := ColorRect.new()
		bg.color = Color.BLACK
		ShopScreen._fill(bg, 0)
		add_child(bg)
		_screen = GameScreen.new()
		ShopScreen._fill(_screen, 0)
		add_child(_screen)
	visible = true
	_refresh()


func _refresh() -> void:
	if not _cm.is_empty():
		_view = PartyMember.from_bytes(_d, PackedByteArray())
		_view.items = _member.items
		_view.set_meta(PartyMember.GAME_RECORD_META, _member.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray()))
		_view.recalculate(types)
	else:
		_view = _rules.member(_d, tables, spells, types)
	var g := _screen
	g.clear()
	CharacterCreator.draw_sheet(g, _view, _portrait, _sel)
	if _cm.is_empty():
		g.text(0, 24, "MODIFY CHARACTER:", CharacterCreator.MAGENTA)
		g.menu_line(24, ["KEEP", "EXIT"], 18)
	else:
		# The name row: green, or magenta with the cursor's letter white ('%' on a space) while lit.
		var nm := _name()
		g.text(1, 1, " ".repeat(16), GameScreen.GREEN)
		g.text(1, 1, nm, CharacterCreator.MAGENTA if _sel == 7 else GameScreen.GREEN)
		if _sel == 7 and _npos <= nm.length():
			var ch := nm.substr(_npos - 1, 1)
			g.text(_npos, 1, "%" if ch == " " else ch, GameScreen.WHITE)
		var p := String(_cm.get("prompt", "MODIFY: "))
		g.text(0, 24, p, CharacterCreator.MAGENTA)
		g.menu_line(24, ["KEEP", "EXIT"], p.length(), _choice)
	g.update()


func _name() -> String:
	return _d.slice(1, 1 + mini(_d[0], 15)).get_string_from_ascii()


func _set_name(s: String) -> void:
	for i in 16:
		_d[i] = 0
	_d[0] = mini(s.length(), 15)
	for i in _d[0]:
		_d[1 + i] = s.unicode_at(i) & 0xFF


# --- Curse's rows (Talonius' Curse chargen.pas, read only) ---------------------------------------------------------

func _levels() -> Array[int]:
	var out: Array[int] = []
	for c in 8:
		out.append(_d[0x96 + c] if _d[0x96 + c] < 128 else 0)
	return out


## ClassConAdj: the CON adjustment to a class's hit points (fighter, paladin and ranger levels their own above 16).
func _con_adj(c: int) -> int:
	var key := "con_adj_fighter" if c in (_cm.get("fighter_levels", []) as Array) else "con_adj"
	var tab: Array = _cm.get(key, [])
	return int(tab[clampi(_d[0x14], 0, tab.size() - 1)]) if not tab.is_empty() else 0


func _cap(c: int) -> int:
	return int(tables.con_caps[c]) if tables != null and c < tables.con_caps.size() else 99


## HpMaximum: below a class's CON cap (die + adjustment) a level (ranger and monk on level + 1); at or past it the
## class's fixed sum replaces the running one; over the classes (a byte, as the original's).
func _hp_most() -> int:
	var dice: Array = _cm.get("hp_dice", [])
	var plus: Array = _cm.get("hp_level_plus", [])
	var over: Array = _cm.get("hp_over_cap", [])
	var lv := _levels()
	var n := 0
	var sum := 0
	for c in 8:
		if lv[c] <= 0:
			continue
		n += 1
		if lv[c] < _cap(c):
			sum = (sum + (_con_adj(c) + int(dice[c])) * (lv[c] + int(plus[c]))) & 0xFF
		else:
			sum = (int(over[c][0]) + int(over[c][1]) * (lv[c] - _cap(c) + 1)) & 0xFF
	return sum / maxi(n, 1)


## HpMinimum: a point a level (ranger and monk one more) plus ConHpBonus, over the classes; 1 when a negative bonus
## would leave too little.
func _hp_least() -> int:
	var plus: Array = _cm.get("hp_level_plus", [])
	var lv := _levels()
	var n := 0
	var sum := 0
	for c in 8:
		if lv[c] > 0:
			sum = (sum + lv[c] + int(plus[c])) & 0xFF
			n += 1
	var m := PartyMember.from_bytes(_d, PackedByteArray())
	var con := CurseTraining.con_bonus(m, tables) if tables != null else 0
	n = maxi(n, 1)
	if con < 0:
		return (sum + con) / n if sum > -con + n else 1
	return (sum + con) / n


func _set_hp(v: int) -> void:
	_d[0x32] = v & 0xFF
	_d[0x11B] = v & 0xFF


func _curse_change(step: int) -> void:
	if _sel == 7:
		var len := _name().length()
		_npos = (1 if _npos >= len else _npos + 1) if step > 0 else (len if _npos <= 1 else _npos - 1)
		return
	if _sel == 6:
		var hp := _d[0x32] + step
		hp = mini(hp, _hp_most()) if step > 0 else maxi(hp, _hp_least())
		_set_hp(hp)
		return
	var r := _rules.ability_range(_d, _sel)
	var at := 0x10 + _sel
	var v := _d[at] + step
	if step < 0:
		if _sel == 0 and _d[0x16] > 0:
			_d[0x16] -= 1
			v += 1
		v = maxi(v, r.x)
	else:
		var hi := _race_max(_sel)
		if v > hi:
			if v > 18 and (_d[0x96 + 2] > 0 or _d[0x96 + 3] > 0 or _d[0x96 + 4] > 0) \
					and _rules.exceptional_max(_d) > _d[0x16]:
				_d[0x16] += 1
			v = hi
	_d[at] = v
	if _sel == 2 and _d[0xB2] > 0 and OriginalBugs.on():
		# The original sets the 1st-level cleric slots to 1 on any Wisdom change, left so after EXIT (KEEP works them
		# out again).
		_d[0xB2] = 1
		_wis_slot = true
	if _sel == 4:
		# CON pulls the hit points inside their new limits.
		var hp := _d[0x32]
		hp = mini(hp, _hp_most()) if step < 0 else maxi(hp, _hp_least())
		_set_hp(hp)


## The race's (and for STR the sex's) highest score for ability i (the original's Right clamps to it alone).
func _race_max(i: int) -> int:
	var r := _rules.ability_range(_d, i)
	return r.y


func _curse_type(ch: String) -> void:
	var nm := _name()
	if _npos > 15:
		return
	while nm.length() < _npos:
		nm += " "
	nm = nm.substr(0, _npos - 1) + ch + nm.substr(_npos)
	_npos += 1
	if _npos > 15:
		_npos = 15
	if _npos > nm.length():
		nm += " "
	_set_name(nm)


func _curse_delete(back: bool) -> void:
	var nm := _name()
	if back:
		if _npos > 1:
			nm = nm.substr(0, _npos - 2) + nm.substr(_npos - 1)
			_set_name(nm)
			_npos = mini(_npos, nm.length())
	elif nm.length() > 1:
		nm = nm.substr(0, _npos - 1) + nm.substr(_npos)
		_set_name(nm)
		_npos = mini(_npos, nm.length())


func _curse_exit() -> void:
	if _wis_slot:
		_member.raw[0xB2] = 1
		_member.spell_slots[0][0] = 1
	visible = false
	finished.emit(false)


func _curse_keep() -> void:
	var g: PackedByteArray = _member.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray()).duplicate()
	# The rolled hit points: the HP less the classes' CON adjustments' average (bytes, as the original's).
	var lv := _levels()
	var adj := 0
	var n := 0
	for c in 8:
		if lv[c] <= 0:
			continue
		var k := (lv[c] + (1 if c == 4 else 0)) if lv[c] < _cap(c) else _cap(c) - 1
		adj = (adj + _con_adj(c) * k) & 0xFF
		n += 1
	adj = adj / maxi(n, 1)
	_d[0xB1] = (_d[0x32] - adj) & 0xFF
	var fresh := PartyMember.from_bytes(_d, PackedByteArray())
	for k in [0x0, 0x1, 0x2, 0x3, 0x4, 0x5, 0x6, 0x7, 0x8, 0x9, 0xA, 0xB, 0xC, 0xD, 0xE, 0xF, 0x10, 0x11, 0x12, 0x13, 0x14,
			0x15, 0x16, 0x32, 0x11B, 0xB1]:
		_member.raw[k] = _d[k]
	_member.raw[0x85] = 1
	_member.name = fresh.name
	_member.stats = fresh.stats
	_member.strength_exceptional = fresh.strength_exceptional
	_member.hp_max = fresh.hp_max
	_member.hp = fresh.hp
	_member.hp_rolled = _d[0xB1]
	var pa := String(_cm.get("permanent_at", "")).hex_to_int()
	var xa := String(_cm.get("ex_str_base_at", "")).hex_to_int()
	if pa > 0 and g.size() > pa + 11:
		for i in 6:
			g[pa + i * 2] = _d[0x10 + i]
	if xa > 0 and xa < g.size():
		g[xa] = _d[0x16]
	_member.set_meta(PartyMember.GAME_RECORD_META, g)
	if tables != null:
		CurseTraining.recalc_slots(_member, tables, spells)
	_member.refresh_cache()
	_member.recalculate(types)
	_member.refresh_load_word()
	visible = false
	finished.emit(true)


func _curse_input(event: InputEventKey) -> void:
	# Off the name row the menu reads the digits as the keypad's keys (MenuHorizontal); the name row reads keys as typed.
	var ev := event if _sel == 7 else KeyBurst.ext_digit(event)
	var code := ev.keycode
	var u := event.unicode
	if u == 0:
		var ks := OS.get_keycode_string(event.keycode)
		u = ks.unicode_at(0) if ks.length() == 1 else (0x20 if event.keycode == KEY_SPACE else 0)
	match code:
		KEY_ESCAPE:
			_curse_exit()
			return
		KEY_END, KEY_KP_1, KEY_DOWN, KEY_KP_2:
			_sel = (_sel + 1) % 8
		KEY_HOME, KEY_KP_7, KEY_UP, KEY_KP_8:
			_sel = (_sel + 7) % 8
		KEY_LEFT, KEY_KP_4:
			_curse_change(-1)
		KEY_RIGHT, KEY_KP_6:
			_curse_change(1)
		KEY_DELETE:
			if _sel == 7:
				_curse_delete(false)
		KEY_ENTER, KEY_KP_ENTER:
			if _sel == 7:
				_sel = 0
			elif _choice == 0:
				_curse_keep()
				return
			else:
				_curse_exit()
				return
		KEY_BACKSPACE:
			if _sel == 7:
				_curse_delete(true)
		_:
			if _sel == 7:
				if u >= 32 and u <= 122:
					_curse_type(String.chr(u))
					if u == 75:      # a capital K types and keeps (the loop's test)
						_curse_keep()
						return
			else:
				var s := String.chr(u).to_upper() if u > 0 else ""
				if s == "," or s == ".":
					_choice = (_choice + 1) % 2
				elif s == "K":
					_curse_keep()
					return
				elif s == "E":
					_curse_exit()
					return
	_refresh()


func _change(step: int) -> void:
	if _sel == 6:
		var hp := clampi(_d[0x32] + step, 1, _rules.hp_most(_d))
		_d[0x32] = hp
		_d[0x11B] = hp
		return
	var r := _rules.ability_range(_d, _sel)
	var v := _d[0x10 + _sel]
	if _sel == 0 and _d[0x98] > 0 and v == 18 and _rules.exceptional_max(_d) > 0:
		# 18, 18(01) .. 18(99), 18(00)
		var e := _d[0x16]
		if step > 0 and e < _rules.exceptional_max(_d):
			_d[0x16] = e + 1
			return
		if step < 0 and e > 0:
			_d[0x16] = e - 1
			return
	_d[0x10 + _sel] = clampi(v + step, r.x, r.y)
	if _d[0x10] != 18:
		_d[0x16] = 0


func _unhandled_input(event: InputEvent) -> void:
	if not visible or not event is InputEventKey or not event.is_pressed():
		return
	get_viewport().set_input_as_handled()
	if not _cm.is_empty():
		_curse_input(event as InputEventKey)
		return
	# MODIFY's menu takes extended keys (GAME.OVR 0x1BAE8; 0x1BB01-0x1BEE8: Down next, Up the one before, Left / Right
	# lower / raise), so the digits 2, 8, 4, 6 are those keys too (KeyBurst.ext_digit; main chat 157, by the code).
	event = KeyBurst.ext_digit(event as InputEventKey)
	match (event as InputEventKey).keycode:
		KEY_UP, KEY_KP_8:
			_sel = (_sel + 6) % 7
		KEY_DOWN, KEY_KP_2:
			_sel = (_sel + 1) % 7
		KEY_RIGHT, KEY_KP_ADD, KEY_EQUAL:
			_change(1)
		KEY_LEFT, KEY_KP_SUBTRACT, KEY_MINUS:
			_change(-1)
		KEY_K:
			var fresh := PartyMember.from_bytes(_d, PackedByteArray())
			for k in [0x10, 0x11, 0x12, 0x13, 0x14, 0x15, 0x16, 0x32, 0x11B]:
				_member.raw[k] = _d[k]
			_member.raw[0x85] = 1           # KEEP sets the NPC treasure share (main chat 167; check 350's ZED)
			_member.stats = fresh.stats
			_member.strength_exceptional = fresh.strength_exceptional
			_member.hp_max = fresh.hp_max
			_member.hp = fresh.hp
			if tables != null:
				_member.apply_class_tables(tables, spells)
			_member.recalculate(types)
			_member.refresh_load_word()     # MODIFY (GAME.OVR 0x1C23B)
			visible = false
			finished.emit(true)
			return
		KEY_E, KEY_ESCAPE:
			visible = false
			finished.emit(false)
			return
	_refresh()
