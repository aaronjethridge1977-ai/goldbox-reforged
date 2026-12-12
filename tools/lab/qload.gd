extends SceneTree
## Main chat 253 (P193): a quick load over another area. Loads original save G from <dir1>/start (copied into the game
## folder), quick-saves it to <out>/a.cfg; then <dir2>'s G, quick-saved to <out>/b.cfg; then quick-loads a.cfg over b's
## area, and a.cfg again with its "area" key taken out (a quick save from before chat 253). Prints the walls each one
## draws with (main._deco) and the area's LOAD_AREA_MAP / LOAD_AREA_DECO as the VM holds them.
## GBR_GAME=curse godot --headless --path <proj> -s res://tools/lab/qload.gd -- --game-path=<root> --save=<tmp.cfg>
##   one=<check dir> two=<check dir> out=<dir>
## Or fresh=<cfg>: only quick-loads that file in a game just started (as CONTINUE on the start menu).

var main: Node
var frame := 0
var dirs: Array[String] = []
var out := ""
var save_path := ""
var game := ""
var fresh := ""


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("one=") or a.begins_with("two="):
			dirs.append(a.substr(4))
		if a.begins_with("fresh="):
			fresh = a.trim_prefix("fresh=")
		if a.begins_with("out="):
			out = a.trim_prefix("out=")
		if a.begins_with("--save="):
			save_path = a.trim_prefix("--save=")
		if a.begins_with("--game-path="):
			game = a.trim_prefix("--game-path=")
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)


func _orig(dir: String) -> void:
	for f in DirAccess.get_files_at(dir.path_join("start")):
		DirAccess.copy_absolute(dir.path_join("start").path_join(f), game.path_join(f))
	if main._start_menu != null:
		main._start_menu.visible = false
		main._start_menu.set_process_input(false)
		main._start_menu.set_process_unhandled_input(false)
	print("== original G from ", dir, " ", main.load_original_save("G"))


func _quick(path: String) -> void:
	DirAccess.copy_absolute(path, save_path)
	main._quick_load()
	print("== quick load ", path)


func _report() -> void:
	var vm = main._vm
	print("   map ", main._maps[main._map_index].file, ":", main._maps[main._map_index].id, " pos ", main._pos,
			" script ", main._vm_file, ".", main._vm_block, " area_map ", vm.area_map, " area_deco ", vm.area_deco,
			" load_deco ", main._load_deco, " walls drawn ", main._deco)


func _process(_delta: float) -> bool:
	frame += 1
	if fresh != "":
		if frame == 20:
			if main._start_menu != null:
				main._start_menu.visible = false
			_quick(fresh)
		if frame == 60:
			_report()
		return frame >= 70
	match frame:
		20:
			_orig(dirs[0])
		80:
			_report()
			main._quick_save()
			DirAccess.copy_absolute(save_path, out.path_join("a.cfg"))
		100:
			_orig(dirs[1])
		160:
			_report()
			main._quick_save()
			DirAccess.copy_absolute(save_path, out.path_join("b.cfg"))
		180:
			_quick(out.path_join("a.cfg"))
		220:
			_report()
			var cfg := ConfigFile.new()
			cfg.load(out.path_join("a.cfg"))
			if cfg.has_section_key("script", "area"):
				cfg.erase_section_key("script", "area")
			cfg.save(out.path_join("a_old.cfg"))
			_quick(out.path_join("b.cfg"))
		260:
			_report()
			_quick(out.path_join("a_old.cfg"))
		300:
			_report()
	return frame >= 310
