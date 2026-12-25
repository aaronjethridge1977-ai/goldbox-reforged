class_name EclScript
extends RefCounted
## Gold Box ECL event scripts (ECL*.DAX blocks): reader and disassembler.
##
## Block: optional u16 5000 marker, then bytecode loaded at address 0x9900. The first five
## instructions are GOTOs to the area's entry points: on move, on search, on rest,
## on rest interrupted, on init.
##
## Instruction: u8 opcode, then a fixed number of operands; a few opcodes (menus, ON_GOTO,
## ON_GOSUB) take extra operands, their count given by one of the fixed ones.
## Operand: u8 type, then
##   0x00 u8 value | 0x04 s32 value | 0x01/0x02/0x03/0x05/0x81 u16 memory address |
##   0x80 u8 length + packed text (see GoldBoxText).
## Code and data tables are interleaved, so instructions are found by following the
## control flow from the entry points, not by reading straight through.
##
## Opcode arities for Pool of Radiance follow the ssi-engine project's documentation.
## Verified: all 29 ECL blocks disassemble without error, covering 90-99% of each block
## (the rest is lookup tables).

const BASE := 0x9900
const ENTRY_NAMES := ["on move", "on search", "on rest", "on rest interrupted", "on init"]

## opcode -> [name, operand count, index of the operand giving the extra-operand count or -1]
const OPS := {
	0x00: ["EXIT", 0, -1], 0x01: ["GOTO", 1, -1], 0x02: ["GOSUB", 1, -1], 0x03: ["COMPARE", 2, -1],
	0x04: ["ADD", 3, -1], 0x05: ["SUBTRACT", 3, -1], 0x06: ["DIVIDE", 3, -1], 0x07: ["MULTIPLY", 3, -1],
	0x08: ["RANDOM", 2, -1], 0x09: ["WRITE_MEM", 2, -1], 0x0A: ["LOAD_CHAR", 1, -1],
	0x0B: ["LOAD_MON", 3, -1], 0x0C: ["SPRITE_START", 3, -1], 0x0D: ["SPRITE_ADVANCE", 0, -1],
	0x0E: ["PICTURE", 1, -1], 0x0F: ["INPUT_NUMBER", 2, -1], 0x10: ["INPUT_STRING", 2, -1],
	0x11: ["PRINT", 1, -1], 0x12: ["PRINT_CLEAR", 1, -1], 0x13: ["RETURN", 0, -1],
	0x14: ["COMPARE_AND", 4, -1], 0x15: ["MENU_VERTICAL", 3, 2],
	0x16: ["IF_EQ", 0, -1], 0x17: ["IF_NE", 0, -1], 0x18: ["IF_LT", 0, -1], 0x19: ["IF_GT", 0, -1],
	0x1A: ["IF_LE", 0, -1], 0x1B: ["IF_GE", 0, -1], 0x1C: ["CLEAR_MON", 0, -1],
	0x1D: ["PARTY_STRENGTH", 1, -1], 0x1E: ["PARTY_CHECK", 6, -1], 0x1F: ["UNUSED_1F", 0, -1],
	0x20: ["NEW_ECL", 1, -1], 0x21: ["LOAD_AREA_MAP", 3, -1], 0x22: ["PARTY_SKILL_CHECK", 2, -1],
	0x23: ["SURPRISE", 4, -1], 0x24: ["COMBAT", 0, -1], 0x25: ["ON_GOTO", 2, 1], 0x26: ["ON_GOSUB", 2, 1],
	0x27: ["TREASURE", 8, -1], 0x28: ["ROB", 3, -1], 0x29: ["ENCOUNTER_MENU", 14, -1],
	0x2A: ["COPY_MEM", 3, -1], 0x2B: ["MENU_HORIZONTAL", 2, 1], 0x2C: ["PARLAY", 6, -1],
	0x2D: ["CALL", 1, -1], 0x2E: ["DAMAGE", 5, -1], 0x2F: ["AND", 3, -1], 0x30: ["OR", 3, -1],
	0x31: ["SPRITE_OFF", 0, -1], 0x32: ["FIND_ITEM", 1, -1], 0x33: ["PRINT_RETURN", 0, -1],
	0x34: ["CLOCK", 1, -1], 0x35: ["WRITE_MEM_BASE_OFF", 3, -1], 0x36: ["NPC_ADD", 2, -1],
	0x37: ["LOAD_AREA_DECO", 3, -1], 0x38: ["PROGRAM", 1, -1], 0x39: ["WHO", 1, -1],
	0x3A: ["DELAY", 0, -1], 0x3B: ["SPELL", 3, -1], 0x3C: ["PRINT_RUNES", 1, -1],
	0x3D: ["CLEAR_BOX", 0, -1], 0x3E: ["NPC_REMOVE", 0, -1], 0x3F: ["HAS_EFFECT", 1, -1],
	0x40: ["DESTROY_ITEM", 1, -1], 0x41: ["GIVE_EXP", 2, -1], 0x42: ["UNUSED_42", 0, -1],
	0x43: ["SOUND", 1, -1], 0x44: ["UNKNOWN_44", 0, -1], 0x45: ["RANDOM0", 2, -1],
	0x46: ["FOR_START", 2, -1], 0x47: ["FOR_REPEAT", 0, -1], 0x48: ["UNKNOWN_48", 1, -1],
	0x49: ["UNKNOWN_49", 6, -1], 0x4A: ["UNKNOWN_4A", 0, -1], 0x4B: ["UNKNOWN_4B", 1, -1],
	0x4C: ["PICTURE2", 2, -1],
}
## Opcodes after which execution does not continue with the next instruction. (ON_GOTO does:
## an index past its list falls through, as the nomads' camp shows, 7:17 0xA384 with 3.)
const STOPS := ["EXIT", "RETURN", "GOTO", "NEW_ECL", "UNUSED_1F", "CLEAR_TEXT_EXIT"]

## The game's script memory (main chat 181; content/<game>/ecl.json): the engine keeps Pool's layout (its banks
## 0x4900-0x4CFF, 0x6B00-0x6EFF, 0x9700-0x98FF and the script at 0x9900, the addresses every part of ours names),
## and another game's addresses are moved into it as its operands are decoded: Curse's flags 0x4B00-0x4EFF, character
## bank 0x7C00-0x7FFF, third bank 0x7A00-0x7BFF and script 0x8000-0x9DFF (Talonius' Curse rebuild, eclmenu.pas's
## GbvmZone, read only; docs/curse-changes.md "eclmenu") sit where Pool's do, so a cell keeps its name and meaning
## (Pool's 0x49E6 is Curse's 0x4BE6). The special addresses outside the banks (0xC04B..., 0x33D) are both games'.
## A game's address outside its banks that falls in one of Pool's is put out of the way (VOID: the original reads
## nothing there). Pool's table moves nothing, so Pool decodes as before. The game's opcode arities differ too
## (Curse's CLOCK takes two operands): "ops" in the same file.
const VOID := 0xE000
static var _game_loaded := false
static var _banks: Array = []      # [game start, game end (exclusive), engine start]
static var _engine_banks: Array = []
static var _ops: Dictionary = OPS
static var _calls := {}            # the game's CALL key -> the engine's (Pool's) key for the same routine
static var _divide_remainder := -1 # the cell where the game's DIVIDE leaves its remainder (engine address), -1 none
## The one-choice menu text the game shows as its own PRESS <ENTER>/<RETURN> prompt (Pool's GAME.OVR 0x1E5A).
static var _press_text := "PRESS <RETURN> OR BUTTON TO CONTINUE"
## The game's rules where its script engine differs from Pool's ("rules" in the table; none for Pool): see rule().
static var _rules := {}
static var _window_game := {}      # a character-window offset -> the member's own game-record byte (Champions)


## Reads the game's table once (GameData.content_file("ecl.json")); none, or Pool's, moves nothing.
static func _load_game() -> void:
	if _game_loaded:
		return
	_game_loaded = true
	var data = JSON.parse_string(FileAccess.get_file_as_string(GameData.content_file("ecl.json")))
	if not data is Dictionary:
		return
	for b in data.get("banks", []):
		var g := String(b.game).hex_to_int()
		var e := String(b.engine).hex_to_int()
		var n := String(b.size).hex_to_int()
		_engine_banks.append([e, e + n])
		if g != e:
			_banks.append([g, g + n, e])
	if _banks.is_empty():
		_engine_banks.clear()
	if data.has("press_text"):
		_press_text = String(data.press_text)
	_rules = data.get("rules", {})
	for k in data.get("window_game", {}):
		_window_game[String(k).hex_to_int()] = String(data.window_game[k]).hex_to_int()
	if data.has("divide_remainder"):
		_divide_remainder = String(data.divide_remainder).hex_to_int()
	for k in data.get("calls", {}):
		_calls[String(k).hex_to_int()] = String(data.calls[k]).hex_to_int()
	var ops: Dictionary = data.get("ops", {})
	if not ops.is_empty():
		_ops = OPS.duplicate()
		for k in ops:
			_ops[String(k).hex_to_int()] = ops[k]


## A game address as the engine keeps it (Pool: unchanged).
static func to_engine(addr: int) -> int:
	_load_game()
	if _banks.is_empty():
		return addr
	for b in _banks:
		if addr >= b[0] and addr < b[1]:
			return addr - b[0] + b[2]
	for e in _engine_banks:
		if addr >= e[0] and addr < e[1]:
			return VOID + (addr & 0xFFF)
	return addr


## The cell DIVIDE also writes its remainder into, as the engine keeps it (Curse's 0x7F3F, the engine's 0x6E3F); -1
## when the game's DIVIDE writes none (Pool).
static func divide_remainder() -> int:
	_load_game()
	return to_engine(_divide_remainder) if _divide_remainder >= 0 else -1


## The script's wording of a one-choice menu that the game replaces with its own prompt (Pool: "PRESS <RETURN> OR
## BUTTON TO CONTINUE"; Curse: "PRESS BUTTON OR RETURN TO CONTINUE.", Talonius' Curse eclvm.pas EclHMenu, read only).
static func press_text() -> String:
	_load_game()
	return _press_text


## A rule of the game's script engine where it differs from Pool's (content/<game>/ecl.json "rules"; false for Pool).
## Curse's (Talonius' Curse eclvm.pas, read only; docs/curse-changes.md "eclvm"):
## - refresh_reads_wall_ahead: the refresh (the engine's CALL 0x2C90) reads the wall ahead (0xC04E) again from the
##   square and facing it redraws (EclCall 0x2E10; seen in DOSBox, check 678: the bar's LEAVE puts the party back at
##   5,10 E, 0xC04E 2; Pool's refresh leaves the cell as the last step or turn wrote it).
## - return_exits: a RETURN with no GOSUB to go back to runs EXIT (EclReturn).
## - damage_full_on_save: DAMAGE's flag 0x10 hurts a member who made the save too (EclDamage; in Pool 0x10 is only
##   part of the save bonus, as it still is in Curse).
## - damage_sets_no_redraw: a DAMAGE page in a step's script sets no redraw flag (EclDamage, EclCall): the script's
##   later refresh leaves the blanked place line blank until a step or turn (check 854).
## - rob_item_chance_third: ROB's item chance is its third operand (EclRob; Pool's handler reads the second twice).
## - load_char_not_found: a LOAD_CHAR past the list's end makes the next read of the condition cell (0x100) give 0
##   once (EclLoadCharacter, SpecialReadZ1).
## - not_found_sticks: (with load_char_not_found) the not-found flag isn't cleared by the read: every read of 0x100
##   gives 0 until a LOAD_CHAR finds a figure or a WHO (Silver Blades' SpecialReadZ1).
## - who_clears_not_found: WHO clears the not-found flag (Silver Blades' EclWho).
## - window_reads_race: the character window's 0x72 reads the member's race (SpecialReadZ1; Pool's window read has
##   no case for it: a plain cell, 0).
## - window_reads_curse: the character window's 0x15 (Intelligence), 0xC9 (the magic-user level) and 0xD6 (the gender)
##   read the member (SpecialReadZ1; check 869: Silk's mark). Pool's window has none of them.
## - who_keeps_cursor: WHO blanks the text box but leaves the printer's row where the text before it ended; a DAMAGE
##   after it prints its hit line there (EclWho; check 870). Pool not seen: off.
## - damage_page_indent: a DAMAGE hit line that opens a new page keeps its two leading spaces (EclInflictDamage; check
##   874). Pool not seen: off.
## - spell_searches_party: SPELL looks through every member's record bytes 0x1F..0x83 (slots 1-101) for the id, after
##   any op; nobody: slot 255 and the last member's index (EclSpell; check 892). Pool's (chat 62): only the first
##   member's, and after an ON_GOTO / ON_GOSUB slot 1 of member 0 without a look.
## - window_spell_slots: a script's write to the character window's 0x20..0x70 sets memorized slot offset - 0x1F of
##   the current member (SpecialWriteZ1; check 1182: the Shrine's altar door spends the slot after the FIND TRAPS
##   SPELL found). Pool's (chat 62): record byte offset - 8.
## - spell_slots_memorized: Silver Blades' SPELL looks through each member's 75 memorized slots (record 0x1E..0x68) and
##   answers the slot from 0; the window's 0x1B..0x65 sets that slot, 0x66..0x70 nothing (EclSpell, SpecialWriteZ1; main
##   chat 277, the headquarters' flame sphere). Overrides spell_searches_party and window_spell_slots.
## - load_char_lights_on_dismiss: LOAD_CHAR's high bit lights the member in the list only when it dismisses one
##   (EclLoadCharacter; check 1182). Pool's (chat 114) lights the member every time.
## - picture_off_clears_redraw: PICTURE 255 after a picture or figure clears their redraw flags (it redraws the view
##   itself), so a refresh CALL after it leaves a DAMAGE-blanked place line blank (EclPicture; check 895); a COMBAT is no
##   picture there (check 741). Pool not seen: off.
## - protection_wheel: 0x3C is the code wheel's question (EclProtection, CopyProtection: Random 26, 22, 3 and 6, then a
##   typed character), not Pool's rune text; ours asks nothing (as Pool's wheel) and draws the four dice (check 1004:
##   1.80's bridge).
static func rule(name: String) -> bool:
	_load_game()
	return bool(_rules.get(name, false))


## A rule's value (ecl.json "rules"), `default` when the game has none.
static func rule_value(name: String, default: Variant = null) -> Variant:
	_load_game()
	return _rules.get(name, default)


## The game-record byte a script's read of the character window's `off` gives (ecl.json window_game; Champions, main
## chat 269), -1 when the window has no such entry.
static func window_game(off: int) -> int:
	_load_game()
	return int(_window_game.get(off, -1))


## A CALL's key as the engine knows the routine (Curse's refresh 0x2E10 is Pool's 0x2C90; Pool: unchanged).
static func call_key(key: int) -> int:
	_load_game()
	return int(_calls.get(key, key))


## An engine address as the game names it (for listings and the game's own saves; Pool: unchanged).
static func to_game(addr: int) -> int:
	_load_game()
	for b in _banks:
		if addr >= b[2] and addr < b[2] + b[1] - b[0]:
			return addr - b[2] + b[0]
	return addr


var code: PackedByteArray
## Decoded instructions by offset: {offset: {"op": name, "args": [{"type", "value"}], "size"}}
var instructions := {}
var errors: Array[String] = []


static func decode(block: PackedByteArray) -> EclScript:
	var s := EclScript.new()
	s.code = block.slice(2) if block.size() >= 2 and block.decode_u16(0) == 5000 else block
	s._follow()
	return s


## Offsets of the instructions in address order.
func offsets() -> Array:
	var keys := instructions.keys()
	keys.sort()
	return keys


## Walls an area uses: the LOAD_AREA_DECO operands [id1, id2, id3] nearest to a
## LOAD_AREA_MAP of map_id, or the block's first LOAD_AREA_DECO when none names the map.
## Empty if the script sets none.
func wall_ids_for_map(map_id: int) -> Array:
	var maps := []
	var decos := []
	for off in instructions:
		var ins: Dictionary = instructions[off]
		if ins.op == "LOAD_AREA_MAP" and ins.args[0].type == 0 and ins.args[0].value == map_id:
			maps.append(off)
		elif ins.op == "LOAD_AREA_DECO":
			decos.append(off)
	if decos.is_empty():
		return []
	decos.sort()
	var best: int = decos[0]
	if not maps.is_empty():
		var best_distance := 1 << 30
		for m in maps:
			for d in decos:
				if absi(d - m) < best_distance:
					best_distance = absi(d - m)
					best = d
	var result := []
	for a in instructions[best].args:
		result.append(a.value)
	return result


## Set battles: each COMBAT with the LOAD_MON instructions before it (in address order,
## since the last COMBAT or CLEAR_MON). LOAD_MON takes monster id, count and picture id:
## the monster record is MON<file>CHA block id, its icon CPIC<file> block picture.
## Returns [{offset, monsters: [[id, count, picture], ...], text}]; operands that come
## from memory (not literal) are -1. `text` is the last message printed before the fight.
func encounters() -> Array:
	var out := []
	var pending := []
	var text := ""
	for off in offsets():
		var ins: Dictionary = instructions[off]
		match ins.op:
			"LOAD_MON":
				var row := []
				for a in ins.args:
					row.append(int(a.value) if a.type == 0 else -1)
				pending.append(row)
			"CLEAR_MON":
				pending = []
			"PRINT", "PRINT_CLEAR":
				if ins.args[0].type == 0x80 and String(ins.args[0].value) != "":
					text = ins.args[0].value
			"COMBAT":
				if not pending.is_empty():
					out.append({"offset": off + BASE, "monsters": pending, "text": text})
				pending = []
	return out


## Picture (icon) id for each monster id, from the literal LOAD_MON instructions.
func monster_pictures() -> Dictionary:
	var pics := {}
	for off in instructions:
		var ins: Dictionary = instructions[off]
		if ins.op == "LOAD_MON" and ins.args[0].type == 0 and ins.args[2].type == 0:
			pics[int(ins.args[0].value)] = int(ins.args[2].value)
	return pics


## True if some LOAD_AREA_MAP names map_id literally.
## Whether the script loads any map (LOAD_AREA_MAP). Curse's Shrine (ECL4.33) loads none: it runs on the map 4.32
## loaded, with its own walls (main chat 204).
func loads_any_map() -> bool:
	for off in instructions:
		if instructions[off].op == "LOAD_AREA_MAP":
			return true
	return false


func loads_map(map_id: int) -> bool:
	for off in instructions:
		var ins: Dictionary = instructions[off]
		if ins.op == "LOAD_AREA_MAP" and ins.args[0].type == 0 and ins.args[0].value == map_id:
			return true
	return false


## Human-readable listing.
func disassemble() -> String:
	var lines := PackedStringArray()
	var entries := {}
	for i in ENTRY_NAMES.size():
		var off := i * 4
		if instructions.has(off):
			entries[int(instructions[off].args[0].value) - BASE] = ENTRY_NAMES[i]
	for off in offsets():
		if entries.has(off):
			lines.append("; --- %s ---" % entries[off])
		var ins: Dictionary = instructions[off]
		var parts := PackedStringArray()
		for a in ins.args:
			parts.append(_arg_text(a))
		lines.append("%04X  %-18s %s" % [off + BASE, ins.op, ", ".join(parts)])
	for e in errors:
		lines.append("; error: " + e)
	return "\n".join(lines)


static func _arg_text(a: Dictionary) -> String:
	match int(a.type):
		0, 4:
			return str(a.value)
		0x80:
			return "\"%s\"" % a.value
		_:
			return "[%04X]" % int(a.value)


func _follow() -> void:
	var work: Array[int] = []
	# The five entry points.
	var p := 0
	for i in ENTRY_NAMES.size():
		var ins := _read(p)
		if ins.is_empty():
			return
		instructions[p] = ins
		if ins.op == "GOTO":
			work.append(int(ins.args[0].value) - BASE)
		p += int(ins["size"])
	# An ON_GOTO falls through when its index is past the list; most never do, and what
	# follows them is often a table. So a fall-through is followed only on trial: kept if its
	# run decodes cleanly to a stop, dropped otherwise (2:15 0x9AEE runs into its data).
	var weak: Array[int] = []
	while not work.is_empty() or not weak.is_empty():
		if not work.is_empty():
			_walk(work.pop_back(), instructions, work, weak)
			continue
		var w: int = weak.pop_back()
		if instructions.has(w):
			continue
		var kept := errors.size()
		var trial := {}
		var more: Array[int] = []
		var more_weak: Array[int] = []
		if _walk(w, trial, more, more_weak):
			instructions.merge(trial)
			work.append_array(more)
			weak.append_array(more_weak)
		else:
			errors.resize(kept)


## Decodes a straight run from `p` into `into` until a stop or known code, queueing jump
## targets on `work` and ON_GOTO fall-throughs on `weak`. False if a decode failed.
func _walk(p: int, into: Dictionary, work: Array[int], weak: Array[int]) -> bool:
	while p >= 0 and p < code.size() and not instructions.has(p) and not into.has(p):
		var ins := _read(p)
		if ins.is_empty():
			return false
		into[p] = ins
		var op: String = ins.op
		if op == "GOTO" or op == "GOSUB":
			work.append(int(ins.args[0].value) - BASE)
		elif op == "ON_GOTO" or op == "ON_GOSUB":
			for i in range(2, ins.args.size()):
				work.append(int(ins.args[i].value) - BASE)
		var next := p + int(ins["size"])
		if op.begins_with("IF_"):
			# A failed test skips the next instruction.
			var skipped := _read(next)
			if not skipped.is_empty():
				work.append(next + int(skipped["size"]))
		if op in STOPS:
			return true
		if op == "ON_GOTO":
			weak.append(next)
			return true
		p = next
	return true


func _read(p: int) -> Dictionary:
	if p < 0 or p >= code.size():
		return {}
	var opcode := code[p]
	_load_game()
	if not _ops.has(opcode):
		errors.append("unknown opcode %02X at %04X" % [opcode, p + BASE])
		return {}
	var spec: Array = _ops[opcode]
	var q := p + 1
	var args := []
	for i in int(spec[1]):
		var a := _read_arg(q)
		if a.is_empty():
			return {}
		args.append(a)
		q += int(a["size"])
	if int(spec[2]) >= 0:
		for i in int(args[int(spec[2])].value):
			var a := _read_arg(q)
			if a.is_empty():
				return {}
			args.append(a)
			q += int(a["size"])
	if not _banks.is_empty():
		_to_engine_args(String(spec[0]), args)
	return {"op": spec[0], "args": args, "size": q - p}


## Moves a decoded instruction's addresses into the engine's layout: every memory operand (types 0x01, 0x03, 0x05,
## 0x81), and the code addresses a jump gives as a word (type 0x02: GOTO's and GOSUB's target, ON_GOTO's and
## ON_GOSUB's list) or COPY_MEM's source; a word elsewhere is a number and stays. CALL's operand names one of the
## game's routines, not memory (its keys are the game's: docs/curse-changes.md "CALL 0x2D"), and stays.
static func _to_engine_args(op: String, args: Array) -> void:
	if op == "CALL":
		return
	for i in args.size():
		var t := int(args[i].type)
		var addr := t == 0x01 or t == 0x03 or t == 0x05 or t == 0x81
		if t == 0x02:
			addr = ((op == "GOTO" or op == "GOSUB") and i == 0) or ((op == "ON_GOTO" or op == "ON_GOSUB") and i >= 2) \
					or (op == "COPY_MEM" and i == 0)
		if addr:
			args[i].value = to_engine(int(args[i].value))


func _read_arg(q: int) -> Dictionary:
	if q >= code.size():
		errors.append("operand past end at %04X" % (q + BASE))
		return {}
	var t := code[q]
	match t:
		0x00:
			return {"type": t, "value": code[q + 1], "size": 2}
		0x04:
			return {"type": t, "value": code.decode_s32(q + 1), "size": 5}
		0x01, 0x02, 0x03, 0x05, 0x81:
			return {"type": t, "value": code.decode_u16(q + 1), "size": 3}
		0x80:
			var length := code[q + 1]
			return {"type": t, "value": GoldBoxText.decode(code.slice(q + 2, q + 2 + length)), "size": 2 + length}
	errors.append("unknown operand type %02X at %04X" % [t, q + BASE])
	return {}
