class_name OriginalSave
extends RefCounted
## Writes a saved game in Pool of Radiance's own format, so a game saved here loads in the
## original and the other way round (Jeremy, 2026-11-12: support the original format for in-game
## saves). The reader is main.gd's load_original_save.
##
## SAVGAM<letter>.DAT (13,137 bytes), as the original writes it (lab, chat 10: a save made in
## DOSBox matched this layout byte for byte apart from the unused name slots):
##   0          the data set (ECLn/GEOn)
##   1..0x1400  the ECL memory cells, one word each (low byte first; EclVM.is_cell): 0x4900-0x4CFF,
##              then 0x6B00-0x6EFF, then 0x9700-0x98FF (GAME.OVR 0x1FE77-0x1FF60 writes the three
##              arrays at [0x49D2], [0x49D6], [0x49DA], 0x800, 0x800 and 0x400 bytes; chat 25: earlier
##              notes read the whole stretch as 0x4900-0x52FF). 0x6E3E is the party's size, 0x6E12 the
##              data set (both written at save time)
##   0x1401..   the current block's script as it stands in memory, from 0x9900, 0x1E00 bytes
##   0x3201     x, y, facing x 2, the wall ahead and the square's info byte (ECL 0xC04B-0xC04F: the
##              engine's five bytes at DS 0x6AAD)
##   0x3206     the view (DS 0x49FA): 1 a 3D area, 2-4 the wilderness bands 6:25, 7:26, 8:27 (chat 25:
##              ours wrote 1 in the wilderness and the original stopped with "Unable to load geo in
##              Load3DMap"); then the game mode (DS 0x49F3): 2, or 0 in a game saved before the
##              adventure starts (from the party menu after PARTY CREATION): with 2 there the original
##              goes straight to walking; then the party's size
##   0x3209     eight character file names, a length byte and 40 bytes each
## CHRDAT<letter><n>.SAV: the 285-byte character record (PartyMember.to_record) with its far
## pointers zeroed: the original rebuilds them from the files (lab: a save with every pointer
## zeroed loads with the items, readied weapon and armour all in place). 0xC7 holds the
## number of items. .ITM: the 63-byte item records (the next-item pointer at 42-45 zeroed).
## .SPC: the standing effects, 9 bytes each (type, minutes u16, power, 5 bytes of pointer).

const SIZE := 0x3351
const CELLS := 0xA00            # words from byte 1
const SCRIPT_AT := 0x1401
const SCRIPT_BYTES := 0x1E00
const POS_AT := 0x3201
const PARTY_SIZE_AT := 0x6E3E


## The ECL address of the save's word k (from byte 1).
static func cell_address(k: int) -> int:
	if k < 0x400:
		return 0x4900 + k
	if k < 0x800:
		return 0x6B00 + k - 0x400
	return 0x9700 + k - 0x800
const NAMES_AT := 0x3209


## The script bytes a save holds (game.json "save" "script_bytes"; Pool's and Curse's 0x1E00; Silver Blades' none: it
## loads the block afresh, main chat 252, Talonius' Silver Blades saveload.pas, read only) and where the square follows.
static func script_bytes() -> int:
	return GameData.save_offset("script_bytes", SCRIPT_BYTES)


static func pos_at() -> int:
	return GameData.save_offset("pos_at", SCRIPT_AT + script_bytes())


## Whether the save keeps a cell in one byte (Death Knights' .PTY: its three banks as bytes from byte 1, the cells in
## cell_address order; game.json "save" cell_bytes; Combat Chat 210), not a word.
static func cell_bytes() -> bool:
	return bool(GameData.game().get("save", {}).get("cell_bytes", false))


## Save byte `s`'s cell k (cell_address order) as [low byte, high byte].
static func cell_of(s: PackedByteArray, k: int) -> Array:
	if cell_bytes():
		return [s[1 + k] if 1 + k < s.size() else 0, 0]
	return [s[1 + 2 * k], s[2 + 2 * k]]


## Save byte `s`'s cell at ECL address `a` (one of the banks'), its low byte.
static func cell_at(s: PackedByteArray, a: int) -> int:
	var k := a - 0x4900
	if a >= 0x9700:
		k = a - 0x9700 + 0x800
	elif a >= 0x6B00:
		k = a - 0x6B00 + 0x400
	return int(cell_of(s, k)[0])


static func write(game_path: String, letter: String, set_no: int, mem: PackedByteArray,
		x: int, y: int, facing: int, party: Array[PartyMember], started: bool = true, hi: Dictionary = {},
		view: int = 1, ahead: int = 0, square: int = 0, walls: Array = [], states: Array = [], wall_set: int = 0) -> bool:
	letter = letter.to_upper()
	if bank_save():
		return _write_bank_pty(game_path, letter, mem, x, y, facing, party, ahead, square, states, wall_set)
	if cell_bytes():
		return _write_pty(game_path, letter, set_no, mem, x, y, facing, party, view, ahead, square, states, wall_set)
	# Main chat 182: the game's own layout (content/<game>/game.json "save"; Pool's when it gives none). Curse's
	# (Talonius' Curse saveload.pas SaveGame, read only; DOSBox saves in the lab): 0x335D bytes, the same cells,
	# script and square; at 0x3206 the interface state before and now (4 or 3, then 2: camping), then the three wall sets as
	# (set, slot) words at 0x3208 (Pool keeps them in the cells 0x4AFA-0x4AFF, which are script cells in Curse), the
	# member count at 0x3214 and the names from 0x3215.
	var names_at := GameData.save_offset("party_names", NAMES_AT)
	var walls_at := GameData.save_offset("wall_sets", -1)
	var s := PackedByteArray()
	s.resize(GameData.save_offset("size", SIZE))
	s[0] = set_no
	for k in CELLS:
		var a := cell_address(k)
		s[1 + 2 * k] = mem[a] if a < mem.size() else 0
		s[2 + 2 * k] = int(hi.get(a, 0)) & 0xFF
	var pos := pos_at()
	for i in script_bytes():
		var a := EclScript.BASE + i
		s[SCRIPT_AT + i] = mem[a] if a < mem.size() else 0
	# The party's size in the engine's own memory (lab: dropping one, the original's re-save
	# of our save changed only this word, 6 to 5).
	s[1 + 2 * (0x400 + PARTY_SIZE_AT - 0x6B00)] = party.size()
	s[pos] = x
	s[pos + 1] = y
	s[pos + 2] = (facing & 3) * 2
	s[pos + 3] = ahead & 0xFF
	s[pos + 4] = square & 0xFF
	if walls_at >= 0:
		# The state before the camp (4 the 3D view, 3 the overland, as after the last area change; after a load the
		# original has the saved one there until the next: its LOAD overwrites the byte unread) and the camp's (2).
		if states.size() != 2:
			states = GameData.game().get("save", {}).get("camp_states_3d" if view == 1 else "camp_states_overland", [2, 2])
		s[pos + 5] = int(states[0])
		s[pos + 6] = int(states[1])
		for i in 3:
			s.encode_u16(walls_at + 4 * i, int(walls[i]) & 0xFFFF if walls.size() == 6 else 0xFFFF)
			s.encode_u16(walls_at + 4 * i + 2, int(walls[3 + i]) & 0xFFFF if walls.size() == 6 else 0xFFFF)
		s[names_at - 1] = party.size()
	else:
		s[pos + 5] = view
		s[pos + 6] = 2 if started else 0
		s[pos + 7] = party.size()
	for k in mini(party.size(), 8):
		var stem := "CHRDAT%s%d" % [letter, k + 1]
		s[names_at + k * 41] = stem.length()
		for i in stem.length():
			s[names_at + k * 41 + 1 + i] = stem.unicode_at(i)
		if not _write_character(GameData.save_folder(game_path).path_join(stem), party[k]):
			return false
		# Curse (main chat 184; Talonius' Curse saveload.pas SaveGame, read only): each member saved deletes its working
		# files, the <NAME>.GUY / .SWG / .FX a REMOVE wrote (game.json "char_file").
		delete_char_files(game_path, party[k])
	return _put(GameData.save_folder(game_path).path_join("SAVGAM%s.DAT" % letter), s)


## Death Knights' SAVGAM<x>.PTY (Combat 223; docs/death-knights-changes.md section 3, the ten DOSBox slots of lab
## combat208 and combat221; Talonius' Pools saveload.pas SaveGame, read only, for the order): 2,913 bytes. 0 the disk;
## 1-0xA00 the three cell banks, a byte a cell in cell_address order; 0xA01 x, y, facing x 2, the wall ahead, the
## square's byte; 0xA06 the interface state before the camp (4 the 3D view, 3 the map of the lands: slot H 3, the
## others 4) and the camp's 2; 0xA08 the wall set, then 0 0 0 and twelve 0xFF (every slot); 0xA18 the party's count,
## 0xA19 eight 41-byte names (CHRDAT<x><n>). Each member as .GAM, .JNK, .EFF (RecordMap) and its .WIZ.
static func _write_pty(game_path: String, letter: String, set_no: int, mem: PackedByteArray, x: int, y: int,
		facing: int, party: Array[PartyMember], view: int, ahead: int, square: int, states: Array, wall_set: int) -> bool:
	var s := PackedByteArray()
	s.resize(GameData.save_offset("size", 0xB61))
	s[0] = set_no
	for k in CELLS:
		var a := cell_address(k)
		s[1 + k] = mem[a] if a < mem.size() else 0
	s[1 + 0x400 + PARTY_SIZE_AT - 0x6B00] = party.size()
	var pos := pos_at()
	s[pos] = x
	s[pos + 1] = y
	s[pos + 2] = (facing & 3) * 2
	s[pos + 3] = ahead & 0xFF
	s[pos + 4] = square & 0xFF
	s[pos + 5] = int(states[0]) if states.size() == 2 else (4 if view == 1 else 3)
	s[pos + 6] = int(states[1]) if states.size() == 2 else 2
	var ws := GameData.save_offset("wall_set_at", pos + 7)
	s[ws] = maxi(wall_set, 0) & 0xFF
	var names_at := GameData.save_offset("party_names", 0xA19)
	for i in range(ws + 4, names_at - 1):
		s[i] = 0xFF
	s[names_at - 1] = party.size()
	for k in mini(party.size(), 8):
		var stem := "CHRDAT%s%d" % [letter, k + 1]
		s[names_at + k * 41] = stem.length()
		for i in stem.length():
			s[names_at + k * 41 + 1 + i] = stem.unicode_at(i)
		var path := GameData.save_folder(game_path).path_join(stem)
		if not _write_character(path, party[k], RecordMap.record_extension()) or not _write_spells_file(path, party[k]):
			return false
	return _put(GameData.save_folder(game_path).path_join("SAVGAM%s.%s" % [letter, GameData.game().get("save", {}).get("ext", "PTY")]), s)


## Pools of Darkness' SAVGAM<x>.PTY (game.json "save" layout "byte_bank"; main chat 303, docs/pools-changes.md 7.2: all
## 642 of the Player's DOSBox saves are 1,364 bytes; Talonius' Pools saveload.pas SaveGame for the order, read only):
## 0x000-0x3FF bank 0 as it stands (ECL address A at A - 1), 0x400 x, y, facing x 2, the wall ahead, the square's event,
## 0x405 the interface state before the camp and the camp's, 0x407 the wall set's id and 0x409 its slot (words), 0x40B the
## member count, 0x40C eight 41-byte names. Each member as .SAV / .THG / .EFX (RecordMap). Bank 0's image is the engine's
## (EclVM.BYTE_BANK) with each routed cell (content/pools/ecl.json "banks": the clock, the speed, the difficulty, prevX...)
## read from its engine home, but the square's five (x, y, facing, wall ahead, event): the bank keeps the bytes it had,
## stale in the original's saves too (6.2: 0x34 / 0x35 equal the square in 109 of 642), the square going at 0x400.
const BANK_SQUARE := [0xC04B, 0xC04C, 0xC04D, 0xC04E, 0xC04F]


static func bank_save() -> bool:
	return String(GameData.game().get("save", {}).get("layout", "")) == "byte_bank"


## The save's bank 0 image from the engine's memory (see _write_bank_pty).
## Pools (main chat 305; game.json save raw_facing): the engine cell bank 0's 0x23 is routed to, the party's raw facing
## 0-7 (Talonius' Pools eclmenu.pas ReadGbvm answers 0x23 with mapState.facing, read only; the bank's own byte is a
## tail the image keeps). The load puts the save's 0x402 there; a save on the area map writes it back at 0x402 (the
## original's 642 saves hold odd, diagonal values there only on the area map). -1: none.
static func raw_facing_cell() -> int:
	var c := String(GameData.game().get("save", {}).get("raw_facing", ""))
	return c.hex_to_int() if c != "" else -1


static func bank_image(mem: PackedByteArray, party_size: int) -> PackedByteArray:
	var b := PackedByteArray()
	b.resize(0x400)
	var raw := raw_facing_cell()
	for i in 0x400:
		var e := EclScript.to_engine(i + 1)
		if e in BANK_SQUARE or e == raw or e < 0 or e >= mem.size():
			e = EclVM.BYTE_BANK + i
		b[i] = mem[e] if e < mem.size() else 0
	var ps := EclScript.to_engine(0x20)
	if ps == PARTY_SIZE_AT:
		b[0x1F] = party_size     # the member count (= 0x40B in all 642 saves; the load zeroes the engine's cell)
	return b


## Puts a .PTY's bank 0 into the engine's memory: every byte into EclVM.BYTE_BANK, and each routed cell's into its
## engine home too (the square's five come from the save's 0x400 block instead). Returns the tail: x, y, facing (0-3),
## the wall ahead, the square's event, the two interface states, the wall set, its slot and the member count.
static func bank_from_pty(s: PackedByteArray, vm: EclVM) -> Dictionary:
	for i in 0x400:
		var v := s[i] if i < s.size() else 0
		vm.mem[EclVM.BYTE_BANK + i] = v
		var e := EclScript.to_engine(i + 1)
		if e != EclVM.BYTE_BANK + i and not e in BANK_SQUARE and e >= 0 and e < vm.mem.size():
			vm.mem[e] = v
			vm.hi.erase(e)
	var p := pos_at()
	var raw := raw_facing_cell()
	if raw >= 0 and raw < vm.mem.size() and p + 2 < s.size():
		vm.mem[raw] = s[p + 2] & 7
		vm.hi.erase(raw)
	var ws := GameData.save_offset("wall_set_at", p + 7)
	var t := {"x": s[p], "y": s[p + 1], "facing": (s[p + 2] >> 1) & 3, "ahead": s[p + 3], "square": s[p + 4],
		"states": [s[p + 5], s[p + 6]], "wall_set": s.decode_u16(ws), "wall_slot": s.decode_u16(ws + 2),
		"count": s[GameData.save_offset("party_names", 0x40C) - 1]}
	vm.mem[EclVM.PARTY_X] = t.x
	vm.mem[EclVM.PARTY_Y] = t.y
	vm.mem[EclVM.PARTY_DIR] = t.facing
	vm.mem[EclVM.WALL_AHEAD] = t.ahead
	vm.mem[EclVM.SQUARE_INFO] = t.square
	return t


static func _write_bank_pty(game_path: String, letter: String, mem: PackedByteArray, x: int, y: int, facing: int,
		party: Array[PartyMember], ahead: int, square: int, states: Array, wall_set: int, wall_slot: int = 0) -> bool:
	var s := PackedByteArray()
	s.resize(GameData.save_offset("size", 0x554))
	var b := bank_image(mem, party.size())
	for i in 0x400:
		s[i] = b[i]
	var pos := pos_at()
	s[pos] = x
	s[pos + 1] = y
	s[pos + 2] = (facing & 3) * 2
	s[pos + 3] = ahead & 0xFF
	s[pos + 4] = square & 0xFF
	# (4, 2) in a 3D area and (3, 2) on the area map, as the 3D flag says (575 and 60 of the 642 saves).
	var in_3d := mem[EclVM.VIEW_3D] != 0 if EclVM.VIEW_3D < mem.size() else true
	var raw := raw_facing_cell()
	if not in_3d and raw >= 0 and raw < mem.size():
		s[pos + 2] = mem[raw] & 7     # the area map's eight headings (raw_facing)
	s[pos + 5] = int(states[0]) if states.size() == 2 else (4 if in_3d else 3)
	s[pos + 6] = int(states[1]) if states.size() == 2 else 2
	var ws := GameData.save_offset("wall_set_at", pos + 7)
	s.encode_u16(ws, maxi(wall_set, 0) & 0xFFFF)
	s.encode_u16(ws + 2, maxi(wall_slot, 0) & 0xFFFF)
	var names_at := GameData.save_offset("party_names", 0x40C)
	s[names_at - 1] = party.size()
	for k in mini(party.size(), 8):
		var stem := "CHRDAT%s%d" % [letter, k + 1]
		s[names_at + k * 41] = stem.length()
		for i in stem.length():
			s[names_at + k * 41 + 1 + i] = stem.unicode_at(i)
		if not _write_character(GameData.save_folder(game_path).path_join(stem), party[k], RecordMap.record_extension()):
			return false
	return _put(GameData.save_folder(game_path).path_join("SAVGAM%s.%s" % [letter, GameData.game().get("save", {}).get("ext", "PTY")]), s)


## Death Knights' <stem>.WIZ (game.json spells_file; main.gd _load_spells_file reads it): the file as loaded, with the
## memorized list and the known flags written over it. An unchanged list keeps its slots as loaded; casts and memorizing
## since the load flag and clear in place; a list of other spells goes in sorted by id with the empty slots first, as the original's memorizing leaves
## it (Talonius' Pools camp.pas SortMemorizedSpells, read only; the slots CHRDATE7.WIZ 0x2E-0x48). The slot counts
## (0xBC on) stay as loaded. A member with neither a file nor a spell gets none.
static func _write_spells_file(stem: String, m: PartyMember) -> bool:
	var sf: Dictionary = GameData.game().get("spells_file", {})
	if sf.is_empty():
		return true
	var w: PackedByteArray = m.get_meta("spells_file", PackedByteArray())
	var path := stem + "." + String(sf.get("ext", "WIZ"))
	if w.is_empty() and m.memorized.is_empty():
		return _put_or_remove(path, PackedByteArray())
	w = w.duplicate()
	w.resize(maxi(w.size(), 220))
	var n := int(sf.get("memorized", 73))
	var as_loaded: Array[int] = []
	for i in range(n - 1, -1, -1):
		if w[i] != 0:
			as_loaded.append((w[i] & 0x7F) + PartyMember.LEARNING if w[i] & 0x80 else w[i])
	if as_loaded != m.memorized and _same_spells(as_loaded, m.memorized):
		# Only casts and a rest's memorizing since the load: each flags or clears in place, lowest slot first (Pools
		# charhlp.pas RemoveSpell: the first unflagged copy; gametime.pas CheckMemorizeDone: the first flagged one).
		for id in _flag_counts(m.memorized):
			var want: int = _flag_counts(m.memorized)[id]
			var have := 0
			for i in n:
				if w[i] == (id | 0x80):
					have += 1
			for i in n:
				if have < want and w[i] == id:
					w[i] = id | 0x80
					have += 1
				elif have > want and w[i] == (id | 0x80):
					w[i] = id
					have -= 1
	elif as_loaded != m.memorized:
		var ids: Array[int] = []
		for v in m.memorized:
			ids.append((v - PartyMember.LEARNING) | 0x80 if v >= PartyMember.LEARNING else v)
		ids.sort_custom(func(a: int, b: int) -> bool: return (a & 0x7F) < (b & 0x7F))
		ids = ids.slice(maxi(ids.size() - n, 0))
		for i in n:
			w[i] = 0
		for i in ids.size():
			w[n - ids.size() + i] = ids[i] & 0xFF
	var known := String(sf.get("known_at", "0x49")).hex_to_int()
	var count := int(sf.get("known", 115))
	for id in range(1, count):
		if known + id < w.size() and id - 1 < m.spell_book.size():
			if (w[known + id] != 0) != (int(m.spell_book[id - 1]) != 0):
				w[known + id] = 1 if int(m.spell_book[id - 1]) != 0 else 0
	return _put(path, w)

## Whether two memorized lists (ids, + PartyMember.LEARNING while pending) hold the same spells, pending or not.
static func _same_spells(a: Array[int], b: Array[int]) -> bool:
	var ka := a.map(func(v: int) -> int: return v - PartyMember.LEARNING if v >= PartyMember.LEARNING else v)
	var kb := b.map(func(v: int) -> int: return v - PartyMember.LEARNING if v >= PartyMember.LEARNING else v)
	ka.sort()
	kb.sort()
	return ka == kb


## Each spell id of a memorized list with the number of its copies still pending (cast and not memorized again).
static func _flag_counts(list: Array[int]) -> Dictionary:
	var out := {}
	for v in list:
		var id := v - PartyMember.LEARNING if v >= PartyMember.LEARNING else v
		out[id] = int(out.get(id, 0)) + (1 if v >= PartyMember.LEARNING else 0)
	return out

## A character's own files (game.json "char_file": Curse's <NAME>.GUY with .SWG items and .FX effects; main chat 184):
## the file stem for `m` (PoolImport.file_stem: the name without spaces, dots and the like, 8 letters), "" for a game
## without them (Pool keeps a removed character in ours' roster).
static func char_file_ext() -> String:
	return String(GameData.game().get("char_file", {}).get("ext", ""))


## Writes `m` as <stem>.<char_file ext> with its items and effects beside it (SaveChar): the record as a saved game's.
static func write_char_file(game_path: String, stem: String, m: PartyMember) -> bool:
	return _write_character(GameData.save_folder(game_path).path_join(stem), m, char_file_ext())


## Deletes `m`'s working files (DeleteCharacterFiles: <NAME>.GUY, .SWG, .FX), as the original does when the member is
## saved with a game, loaded with one, or dropped.
static func delete_char_files(game_path: String, m: PartyMember) -> void:
	var ext := char_file_ext()
	if ext == "" or game_path == "":
		return
	var stem := GameData.save_folder(game_path).path_join(PoolImport.file_stem(m.name))
	for e in [ext, RecordMap.items_extension(), RecordMap.effects_extension()]:
		_put_or_remove(stem + "." + e, PackedByteArray())


static func _write_character(stem: String, m: PartyMember, ext: String = "SAV") -> bool:
	var d := m.to_record()
	if d.size() < 285:
		return false
	for o in range(0x7F, 0x83):
		d[o] = 0
	for o in range(0xC8, 0x100):
		d[o] = 0
	for o in range(0x104, 0x108):
		d[o] = 0
	var itm := PackedByteArray()
	var count := 0
	var stride := RecordMap.item_size()
	for it in m.items:
		var r := (it as GameItem).to_record()
		if r.size() < GameItem.SIZE:
			continue
		for o in range(42, 46):
			r[o] = 0
		r = r.slice(0, GameItem.SIZE)
		r.resize(stride)    # Silver Blades' 67: the bundle pointer, 0 (main chat 252)
		itm.append_array(r)
		itm.append_array((it as GameItem).get_meta(GameItem.BUNDLE_META, PackedByteArray()))
		count += 1
	var spc := PackedByteArray()
	for a in m.affects:
		var r := PackedByteArray()
		r.resize(9)
		r[0] = SpecialAffects.saved_id(int(a.effect))    # Champions: its own number (effects_own as_pool; Combat 188)
		r.encode_u16(1, clampi(int(a.get("minutes", 0)), 0, 65535))
		r[3] = int(a.get("value", 0)) & 255
		r[4] = end_flag(a)
		spc.append_array(r)
	d[0xC7] = mini(count, 255)
	# Another game's record (Curse's 422 bytes): the engine's fields written over the record the member was loaded with
	# (RecordMap.from_engine), the items and effects under the game's extensions (.SWG, .FX: the same records).
	if RecordMap.active():
		d = RecordMap.from_engine(d, m.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray()), m.memorized_game_bytes())
	return _put(stem + "." + ext, d) and _put_or_remove(stem + "." + RecordMap.items_extension(), itm) \
		and _put_or_remove(stem + "." + RecordMap.effects_extension(), spc)


## A .SPC record's byte 4, the end-handler flag (GAME.OVR 0x2AF70: the removal 0x2AF10 runs the type's end handler
## only when it is not 0; main chat 150). A record loaded from a .SPC keeps its own byte; one ours added gets the
## original's: 1 for the spells' effects (ours carries the spell), the Manual, Slow Poison's tick and a disease or
## its rot with their renewals; 0 for the permanent ones (racial, monster and item powers, POISONED 0x37: spell 0).
## Without it a save made in ours never ends a Slow Poison, the Manual or a disease in the original (main chat 152).
static func end_flag(a: Dictionary) -> int:
	# The types the original always adds with 1 (a save from ours before chat 152 wrote 0 for every record: repaired).
	if int(a.effect) in [SpecialAffects.DISEASE, SpecialAffects.ROT, SpellCaster.SLOWED_POISON, SpellCaster.POISON_TICK,
			SpellCaster.MANUAL_READING, SpellCaster.MANUAL_TRAINING]:
		return 1
	if a.has("end"):
		return int(a.end) & 255
	# Main chat 167: of the spells' effects only these get 1 (Talonius' Pool v1.3: the spells' common add passes the flag
	# off but for Friends, Slow Poison, Spiritual Hammer and Cause Disease; Enlarge, Strength, Stinking Cloud's caster mark
	# and Animate Dead add their own with it on). The original's saves agree: Bless and 20 other spells' records saved with
	# 0 in 71 checks, Enlarge's with 1 in 8 (docs/diff-checks.md "Chat 167", the effects sweep); ours wrote 1 for every spell before.
	if int(a.get("spell", 0)) != 0 and int(a.effect) in END_FLAG_SPELL_EFFECTS:
		return 1
	return 0


## The spell effects the original adds with the end-handler flag on (see end_flag): Enlarge 12, Friends 14, Slow Poison
## 22, Spiritual Hammer 23, Animate Dead 32, Cause Disease 34, Strength 38, Stinking Cloud's caster mark 40.
const END_FLAG_SPELL_EFFECTS := [12, 14, 22, 23, 32, 34, 38, 40]


## Chat 41 (Player 12's request; DOSBox): the original writes no .ITM for a member with no items and no
## .SPC for one with no standing effects, and removes that member's old file from the slot (saving over
## slot F, a stale CHRDATF1.ITM went). A 0-byte .ITM loads in the original as one garbage readied item.
## Files of slots past the party's size are left as they were, as the original leaves them.
static func _put_or_remove(path: String, data: PackedByteArray) -> bool:
	if not data.is_empty():
		return _put(path, data)
	path = GameData.real_path(path)
	if FileAccess.file_exists(path):
		return DirAccess.remove_absolute(path) == OK
	return true


static func _put(path: String, data: PackedByteArray) -> bool:
	var f := FileAccess.open(GameData.real_path(path), FileAccess.WRITE)
	if f == null:
		return false
	f.store_buffer(data)
	f.close()
	return true
