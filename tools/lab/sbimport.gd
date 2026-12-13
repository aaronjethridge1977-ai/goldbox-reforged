extends SceneTree
## Silver Blades' Curse import (main chat 254; docs/silver-blades-changes.md section 9):
##   GBR_GAME=silverblades godot --headless --path <proj> -s res://tools/lab/sbimport.gd -- <game folder> <out dir> <.GUY>...
## Each .GUY (a Curse character, 422 bytes) through CurseImport: the converted record as <out>/<n>.rec (before the
## load's own work), then the member as the party menu's ADD takes it (recalculated) written as a character file
## (<out>/<n>.WHO with .STF / .SFX), to compare with the original's own (ADD, CURSE, then SAVE: CHRDAT<x><n>.SAV).


func _init() -> void:
	var a := OS.get_cmdline_user_args()
	var game_path: String = a[0]
	var out: String = a[1]
	DirAccess.make_dir_recursive_absolute(out)
	print("game ", GameData.game_id(), "  import table ", CurseImport.active())
	var types := ItemTypes.load_file(game_path)
	for i in range(2, a.size()):
		var n := i - 1
		var rec := CurseImport.convert_record(GameData.read_bytes(a[i]), n - 1)
		var f := FileAccess.open(out.path_join("%d.rec" % n), FileAccess.WRITE)
		f.store_buffer(rec)
		f.close()
		var m := CurseImport.member(a[i], n - 1, game_path)
		if m == null:
			print(a[i], ": not read")
			continue
		if types != null:
			m.recalculate(types)
		print("%d %s race %d class %d HP %d/%d AC %d THAC0 %d XP %d effects %s" % [n, m.name, m.race_id, m.raw[0x2F],
				m.hp, m.hp_max, m.ac, m.thac0, m.experience, str(m.affects.map(func(x): return int(x.effect)))])
		OriginalSave._write_character(out.path_join(str(n)), m, "WHO")
	quit()
