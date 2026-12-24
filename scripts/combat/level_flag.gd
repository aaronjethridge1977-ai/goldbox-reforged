class_name LevelFlag
extends RefCounted

## Death Knights' can-level-up byte (game.json "level_up_table"; the byte at name_level_up.at, drawn light magenta by
## GameScreen.name_color). Pools' rule (Talonius' Pools of Darkness charhlp.pas CanLevelUp and its callers postcbt.pas,
## eclvm.pas, read only): after a fight's experience and a script's GIVE_EXP the byte is set again: 1 when any class the
## member has is short of its cap and the experience reaches its next level's total. DKK's totals are in START.EXE's
## unpacked image (Exepack): eleven rows of 204 bytes from 0x13320, 17 totals a row for levels 2-18 (-1 past the cap),
## Champions' row order (good and neutral clerics, fighters, the three orders, rangers, White and Red Robes, thieves) and
## an eleventh row (2,751, 5,501 ...: the paladin's by its totals). The row by class from the game record's order, god
## and robe bytes (class_rows, as Champions' krynn_training). Combat 218 (lab combat218/lvl.py: every member of slots
## A-J against its loaded byte, all equal but LUNA TICK's stale 0; DOSBox lab combat218 f/w1: after the EVIL ATTACKS
## fight's 6,225 she is magenta). Race caps: not read (no DKK member near one).

static var _image := PackedByteArray()
static var _image_path := ""


static func cfg() -> Dictionary:
	return GameData.game().get("level_up_table", {})


static func _img() -> PackedByteArray:
	var path := CharacterSheet.game_path
	if _image_path != path:
		_image = Exepack.unpack(GameData.read_bytes(path.path_join("START.EXE"))) if path != "" else PackedByteArray()
		_image_path = path
	return _image


## The experience total for `level` on table row `r` (-1 past the table or the cap).
static func needed(r: int, level: int) -> int:
	var n := int(cfg().get("exp_levels", 17))
	if r < 0 or level < 2 or level > n + 1:
		return -1
	var img := _img()
	var p := String(cfg().get("exp_at", "0")).hex_to_int() + r * int(cfg().get("exp_stride", 204)) + (level - 2) * 4
	if p < 0 or p + 4 > img.size():
		return -1
	return img.decode_s32(p)


static func _row(m: PartyMember, c: int) -> int:
	var g: PackedByteArray = m.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray())
	for e in cfg().get("class_rows", []):
		if int(e[0]) != c:
			continue
		var rows: Array = e[2]
		var v := 0
		if String(e[1]) != "":
			var at := String(e[1]).hex_to_int()
			v = g[at] if at < g.size() else 0
		return int(rows[clampi(v, 0, rows.size() - 1)])
	return -1


static func can_level_up(m: PartyMember) -> bool:
	for c in ClassTables.CLASS_COUNT:
		var lv := m.level_in(c)
		if lv <= 0:
			continue
		var need := needed(_row(m, c), lv + 1)
		if need > 0 and m.experience >= need:
			return true
	return false


## Sets the byte again after experience is given (no table: nothing changes).
static func refresh(m: PartyMember) -> void:
	if cfg().is_empty():
		return
	var at := String((GameData.game().get("name_level_up", {}) as Dictionary).get("at", "")).hex_to_int()
	if at > 0 and at < m.raw.size():
		m.raw[at] = 1 if can_level_up(m) else 0
