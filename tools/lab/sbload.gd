extends SceneTree
## Main chat 253: loads one of Silver Blades' original saves in ours (Ours for Silver Blades, item 2: a save without
## the script bank) and prints where the party stands and what the screen says, then presses keys.
## GBR_GAME=silverblades godot --headless --path <proj> -s res://tools/lab/sbload.gd -- --game-path=<sbroot> load=E [keys=a,b]
## [save=A]: then saves the game into that slot with ours' camp SAVE (main._camp_save).

var main: Node
var frame := 0
var load_letter := "E"
var keys: PackedStringArray = []
var save_letter := ""
var next_key := 0


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("load="):
			load_letter = a.trim_prefix("load=")
		if a.begins_with("save="):
			save_letter = a.trim_prefix("save=")
		if a.begins_with("keys="):
			keys = a.trim_prefix("keys=").split(",")
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)


func _report(tag: String) -> void:
	var vm = main._vm
	print("== ", tag, ": script ", vm.script_name if "script_name" in vm else "?", " state ", vm.state,
			" pos ", main._pos, " facing ", main._facing, " mode ", main._mode, " map ", main._map_index,
			" party ", main._party.size(), " 49F2 ", vm.mem[0x49F2], " 49E6 ", vm.mem[0x49E6], " ifc ", vm.ifc_state)
	print("   status: ", main._status.text)
	print("   message: ", String(main._message.text).replace("\n", " | "))
	for m in main._party:
		var fx := []
		for a in m.affects:
			fx.append("%X" % int(a.effect))
		print("   member ", m.name, " hp ", m.hp, " effects ", fx)


func _process(_delta: float) -> bool:
	frame += 1
	if frame == 20:
		if main._start_menu != null:
			main._start_menu.visible = false
			main._start_menu.set_process_input(false)
			main._start_menu.set_process_unhandled_input(false)
		print("== load ", load_letter, " ", main.load_original_save(load_letter))
	if frame == 60:
		_report("after load")
	if frame > 80 and frame % 40 == 0 and next_key < keys.size():
		print("   key ", keys[next_key])
		main._press(keys[next_key])
		next_key += 1
		_report("after key")
	if frame == 100 + 40 * keys.size() and save_letter != "":
		print("== save ", save_letter, " ", main._camp_save(save_letter))
	return frame >= 120 + 40 * keys.size()
