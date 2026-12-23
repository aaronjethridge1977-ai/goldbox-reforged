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
		view: int = 1, ahead: int = 0, square: int = 0, walls: Array = [], states: Array = []) -> bool:
	letter = letter.to_upper()
	# Death Knights' .PTY isn't written yet (Combat Chat 210: its four member files and pointers, section 3 of
	# docs/death-knights-changes.md): no save rather than one in Pool's layout under its name.
	if cell_bytes():
		return false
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
