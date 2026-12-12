extends SceneTree
## Silver Blades' script machine, item 1 (main chat 252; docs/silver-blades-changes.md "Ours for Silver Blades"):
##   GBR_GAME=silverblades godot --headless --path <proj> -s res://tools/lab/sbcheck.gd -- <Silver Blades folder>
## 1. Decodes every block of ECL1-3 with the game's ecl.json and prints errors, coverage and the uses of GIVE_EXP
##    (0x41), CALL (as the engine knows the key) and PROGRAM.
## 3. Runs a made DAMAGE on the whole party (0xE0: no save) of 1d100: Silver Blades rolls once a member (rule
##    damage_rolls_per_member), so the hits differ; Curse's single roll gives every member the same.
## 4. Reads every saved game in the game's save folder (item 2: the record map, the 67-byte items, the save without
##    the script bank): the slot's place and party, then each member's record moved into the engine's with its items.
## 2. Runs a made block (0x41 on the whole party, then on the current member) over a made party and prints each
##    member's experience and the text, against Talonius' Silver Blades EclAwardExperience (read only).


func _init() -> void:
	var path: String = OS.get_cmdline_user_args()[0]
	print("game ", GameData.game_id(), "  refresh 0x2DCB -> %X, sound 0xB203 -> %X, award rule %s" % [
		EclScript.call_key(0x2DCB), EclScript.call_key(0xB203), EclScript.rule("award_experience")])
	var blocks := 0
	var bad := 0
	var uses := {}
	for n in [1, 2, 3]:
		var dax := DaxFile.open(path.path_join("ECL%d.DAX" % n))
		if dax == null:
			print("no ECL%d.DAX" % n)
			continue
		var ids := dax.blocks.keys()
		ids.sort()
		for id in ids:
			var s := EclScript.decode(dax.blocks[id])
			blocks += 1
			if not s.errors.is_empty():
				bad += 1
				print("ECL%d.%d errors: %s" % [n, id, str(s.errors.slice(0, 3))])
			for off in s.instructions:
				var ins: Dictionary = s.instructions[off]
				var key := ""
				match String(ins.op):
					"GIVE_EXP":
						key = "GIVE_EXP"
					"CALL":
						key = "CALL %X" % EclScript.call_key(int(ins.args[0].value))
					"PROGRAM":
						key = "PROGRAM %d" % int(ins.args[0].value)
					"PRINT_RUNES", "UNUSED_1F", "UNUSED_42", "UNKNOWN_44", "UNKNOWN_48", "UNKNOWN_49", "UNKNOWN_4A", \
							"UNKNOWN_4B", "PICTURE2":
						key = String(ins.op)
				if key != "":
					if not uses.has(key):
						uses[key] = [0, "ECL%d.%d %X" % [n, id, off + EclScript.BASE]]
					uses[key][0] += 1
	print("blocks %d, with errors %d" % [blocks, bad])
	var keys := uses.keys()
	keys.sort()
	for k in keys:
		print("  %-14s x%-3d first %s" % [k, uses[k][0], uses[k][1]])
	_award()
	_damage()
	_saves(path)
	quit()


## Members: a fighter (one class), a fighter / magic-user (two), a dead cleric (out of play, 0x10D 0).
func _member(name: String, levels: Dictionary, enabled: int) -> PartyMember:
	var m := PartyMember.new()
	m.name = name
	m.raw = PackedByteArray()
	m.raw.resize(0x11D)
	for i in levels:
		m.raw[0x96 + int(i)] = int(levels[i])
	m.raw[0x10D] = enabled
	m.experience = 1000
	return m


func _award() -> void:
	var party: Array = [_member("ANNA", {2: 5}, 1), _member("BRAN", {2: 4, 5: 4}, 1), _member("CORA", {0: 6}, 0)]
	# Five entry GOTOs to 0x8014 (the game's script address), then 0x41 1, 60000, 0x41 0, 1000 (type 2, the word, as ECL1.34's B2B5), EXIT.
	var code := PackedByteArray()
	for i in 5:
		code.append_array([0x01, 0x02, 0x14, 0x80])
	code.append_array([0x41, 0x00, 0x01, 0x02, 0x60, 0xEA])
	code.append_array([0x41, 0x00, 0x00, 0x02, 0xE8, 0x03])
	code.append(0x00)
	var vm := EclVM.new()
	vm.party = party
	vm.selected = 1
	vm.load_script(code)
	var st := vm.start(1)
	print("award 1: state %s, text '%s' %s" % [EclVM.State.keys()[st], vm.text, vm.error])
	for m in party:
		print("  %s %d" % [m.name, m.experience])
	vm.resume()
	st = vm.run()
	print("award 2: state %s, text '%s'" % [EclVM.State.keys()[st], vm.text])
	for m in party:
		print("  %s %d" % [m.name, m.experience])
	vm.resume()
	st = vm.run()
	print("end: state %s" % EclVM.State.keys()[st])


func _damage() -> void:
	var party: Array = []
	for n in ["ANNA", "BRAN", "CORA", "DREW"]:
		var m := _member(n, {2: 9}, 1)
		m.hp = 200
		m.hp_max = 200
		party.append(m)
	var code := PackedByteArray()
	for i in 5:
		code.append_array([0x01, 0x02, 0x14, 0x80])
	code.append_array([0x2E, 0x00, 0xE0, 0x00, 0x01, 0x00, 100, 0x00, 0x00, 0x00, 0x00])
	code.append(0x00)
	var vm := EclVM.new()
	vm.party = party
	vm.selected = 0
	vm.load_script(code)
	vm.start(1)
	var hits := []
	for m in party:
		hits.append(200 - m.hp)
	print("damage (rule %s): %s" % [EclScript.rule("damage_rolls_per_member"), str(hits)])


func _saves(path: String) -> void:
	print("save folder ", GameData.save_folder(path), "  record %d bytes, items .%s %d bytes" % [RecordMap.game_size(),
		RecordMap.items_extension(), RecordMap.item_size()])
	for letter in "ABCDEFGHIJ":
		var e := SaveSlots.read_game(path, letter)
		if not e.exists:
			continue
		if not e.get("ok", false):
			print(letter, " bad: ", e.get("why", ""))
			continue
		print("%s: set %d block %d at %d,%d %s; %s" % [letter, e.set, e.block, e.x, e.y, e.facing_text, e.area])
		var s := FileAccess.get_file_as_bytes(e.path)
		var names_at := GameData.save_offset("party_names", OriginalSave.NAMES_AT)
		for k in s[names_at - 1]:
			var o := names_at + k * 41
			var stem := GameData.save_folder(path).path_join(s.slice(o + 1, o + 1 + s[o]).get_string_from_ascii())
			var rec := GameData.read_bytes(stem + ".SAV")
			var m := PartyMember.from_bytes(RecordMap.to_engine(rec), GameData.read_bytes(stem + "." + RecordMap.items_extension()))
			if m == null:
				print("  ", stem, " no record")
				continue
			var lv := []
			for i in 8:
				lv.append(m.raw[0x96 + i])
			var items := []
			for it in m.items:
				var b: PackedByteArray = it.get_meta(GameItem.BUNDLE_META, PackedByteArray())
				items.append("%d%s%s" % [it.type, "+%d" % it.plus if it.plus else "", " [bundle %d]" % (b.size() / 67) if b.size() else ""])
			print("  %-15s %-8s %-9s %-12s HP %d/%d XP %d lv %s AC %d %s; items %d (game count %d): %s" % [m.name, m.race,
				m.char_class, m.alignment, m.hp, m.hp_max, m.experience, str(lv), m.ac, m.status_name(), m.items.size(),
				rec[0x160], " ".join(items)])
		if letter != "A" and letter != "E":
			continue
