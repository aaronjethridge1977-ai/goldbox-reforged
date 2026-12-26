class_name CurseOverland
extends RefCounted
## Curse's overland map (main chat 191): while the 3D-view cell 0x4BE6 is 0 and the village picture isn't up, the
## screen's top (rows 1-15, the whole width) is a full-screen picture from BIGPIC<data set> with the party's place
## marked by a solid white 8x8 cell that blinks while a script menu waits. Everything here comes from the game's
## content (content/<game>/game.json "overland"); a game without that key has no overland screen.
##
## The rules (Talonius' Curse portrait.pas DisplayBigPic, mapcurs.pas, menucore.pas MenuHorizontal, charhlp.pas; read
## only) and DOSBox (lab data/c191/ov, the Player's p113v3_voonlar_full): the picture at cell (1, 1); the cursor's cell
## from two tables in START.EXE's data segment (columns, then rows, 32 each) by the location number the script keeps in
## the cell `location`; hidden at first, shown at 0.30 s, then 0.50 s shown and 0.30 s hidden.

static var _pics := {}
static var _cols := PackedByteArray()
static var _rows := PackedByteArray()
static var _tables_for := ""


static func _cfg() -> Dictionary:
	return GameData.game().get("overland", {})


## True when the game has an overland screen.
static func active() -> bool:
	return not _cfg().is_empty()


## The cell holding the place's number (Curse 0x4CA1).
static func location_cell() -> int:
	return String(_cfg().get("location", "0")).hex_to_int()


## Reads a cell of the script machine's memory (engine address; main sets it): Pools' picture by tile set.
static var read_cell := Callable()


## The overland picture's id (Curse 121) and the village picture's (80: the walking layout with it in the view).
## Pools (main chat 306; Talonius' Pools mapview.pas DisplayMapView and gdconsts.pas areaPictureIds, read only): the
## picture by the tile set, `pictures` indexed by the cell `picture_cell` (engine address), the first past its end.
static func picture_id() -> int:
	var by: Array = _cfg().get("pictures", [])
	if not by.is_empty() and read_cell.is_valid():
		var i := int(read_cell.call(String(_cfg().get("picture_cell", "0")).hex_to_int()))
		return int(by[i]) if i >= 0 and i < by.size() else int(by[0])
	return int(_cfg().get("picture", -1))


static func village_id() -> int:
	return int(_cfg().get("village", -1))


## The first PICTURE id drawn as a full-screen picture (Curse 120: Talonius' Curse eclvm.pas EclPicture, read only: an
## id of 120 or more loads BIGPIC<disk> and DisplayBigPic redraws the window frame, clearing rows 1-22, text and all;
## main chat 231, DOSBox: the Standing Stones' TYRANTHRAXUS, PICTURE 123). -1: none. A game with no overland names it in
## game.json big_pictures.from (Silver Blades 112: Talonius' Silver Blades eclvm.pas EclPicture, read only; main chat
## 264, DOSBox, save G: the Mines' DO YOU GO INTO THE MINE? under PICTURE 113 across the top).
static func big_from() -> int:
	var f := int(_cfg().get("big_from", -1))
	return f if f >= 0 else int(GameData.game().get("big_pictures", {}).get("from", -1))


## True when PICTURE `id` is a full-screen picture (the overland's own included).
static func is_big(id: int) -> bool:
	return big_from() >= 0 and id >= big_from() and id != 255


## The picture `id` (the overland's when -1; 304 x 120 for Curse), from BIGPIC<set> or, when that file lacks it, the
## first BIGPIC file that has it.
static func picture(game_path: String, set_no: int, id := -1, steps: Array = []) -> Image:
	if id < 0:
		id = picture_id()
	var key := "%s|%d|%d" % [game_path, set_no, id]
	if not steps.is_empty() and steps.any(func(s): return int(s) != 0):
		# Pools (main chat 307): the picture with its palette ranges turned (EgaPicture.vga_cycled); the last kept.
		var ck := key + "|" + str(steps)
		if _cycled_key != ck:
			_cycled_key = ck
			_cycled = null
			var b := _block(game_path, set_no, id)
			var preset := EgaPicture.cycle_preset(game_path, id)
			if not b.is_empty() and not preset.is_empty():
				_cycled = EgaPicture.vga_cycled(b, preset, steps)
				if _cycled != null:
					_cycled.convert(Image.FORMAT_RGBA8)
		if _cycled != null:
			return _cycled
	if _pics.has(key):
		return _pics[key]
	var found: Image = null
	var stem := String(_cfg().get("file", "BIGPIC"))
	var order := [set_no]
	for n in range(1, 10):
		if n != set_no:
			order.append(n)
	for n in order:
		var path := GameData.real_path(game_path.path_join("%s%d.DAX" % [stem, n]))
		if not FileAccess.file_exists(path):
			continue
		var dax := DaxFile.open(path)
		if dax != null and dax.blocks.has(id):
			var p := EgaPicture.decode_any(dax.blocks[id])
			if p != null and not p.frames.is_empty():
				found = p.frames[0].duplicate()
				found.convert(Image.FORMAT_RGBA8)
				break
	_pics[key] = found
	return found


static var _cycled: Image = null
static var _cycled_key := ""


## The block `id` from BIGPIC<set> or the first BIGPIC file that has it (as picture's); empty when none.
static var _blocks := {}


static func _block(game_path: String, set_no: int, id: int) -> PackedByteArray:
	var key := "%s|%d|%d" % [game_path, set_no, id]
	if not _blocks.has(key):
		_blocks[key] = _block_read(game_path, set_no, id)
	return _blocks[key]


static func _block_read(game_path: String, set_no: int, id: int) -> PackedByteArray:
	var stem := String(_cfg().get("file", "BIGPIC"))
	var order := [set_no]
	for n in range(1, 10):
		if n != set_no:
			order.append(n)
	for n in order:
		var path := GameData.real_path(game_path.path_join("%s%d.DAX" % [stem, n]))
		if not FileAccess.file_exists(path):
			continue
		var dax := DaxFile.open(path)
		if dax != null and dax.blocks.has(id):
			return dax.blocks[id]
	return PackedByteArray()


## The cursor's cell (8x8 units) for a place number; (-1, -1) when the tables can't be read.
static func cursor_cell(game_path: String, location: int) -> Vector2i:
	if _tables_for != game_path:
		_tables_for = game_path
		_cols = PackedByteArray()
		_rows = PackedByteArray()
		var rules := CreationRules.new()
		var n := int(_cfg().get("places", 32))
		if rules.load_ds(game_path):
			var c := String(_cfg().get("cursor_columns", "0")).hex_to_int()
			var r := String(_cfg().get("cursor_rows", "0")).hex_to_int()
			for i in n:
				_cols.append(rules.ds_byte(c + i))
				_rows.append(rules.ds_byte(r + i))
	if location < 0 or location >= _cols.size():
		return Vector2i(-1, -1)
	return Vector2i(_cols[location], _rows[location])


## Whether the cursor shows `ms` milliseconds after a menu began waiting.
static func cursor_shown(ms: int) -> bool:
	var b: Array = _cfg().get("blink_ms", [300, 500, 300])
	var first := int(b[0])
	if ms < first:
		return false
	return (ms - first) % (int(b[1]) + int(b[2])) < int(b[1])
