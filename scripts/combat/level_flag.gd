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
		var exe := String(cfg().get("exe", "START.EXE"))     # Pools: GAME.EXE
		_image = Exepack.unpack(GameData.read_bytes(path.path_join(exe))) if path != "" else PackedByteArray()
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
	if cfg().has("class_xp_at"):
		return _pools_can_level_up(m)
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



## Pools' experience total for `level` in class `cls` (Talonius' Pools classcal.pas XpForLevel, read only): the class's
## row of GAME.EXE's image (class_xp_at) to class_xp_last, past it the last plus (level - last) times the class's
## increment; 0 below level 2; 0x7FFFFFFF from level 41 (the level drain's experience, Combat 246).
static func pools_xp(cls: int, level: int) -> int:
	var c := cfg()
	if level >= 41:
		return 0x7FFFFFFF
	if level < 2 or not c.has("class_xp_at"):
		return 0
	var img := _img()
	var last := int(c.get("class_xp_last", 11))
	var at := String(c.class_xp_at).hex_to_int() + cls * int(c.get("class_xp_stride", 0)) + (mini(level, last) - 2) * 4
	if at < 0 or at + 4 > img.size():
		return 0
	var v := img.decode_s32(at)
	var inc_at := String(c.get("xp_increment_at", "")).hex_to_int()
	if level > last and inc_at > 0 and inc_at + cls * 4 + 4 <= img.size():
		v += (level - last) * img.decode_s32(inc_at + cls * 4)
	return v


## Pools of Darkness (game.json level_up_table with class_xp_at; Combat 239, main 308's request; Talonius' Pools
## charhlp.pas CanLevelUp and classcal.pas XpForLevel, read only): for each class 0-6 the member has at a level under
## level_max, the experience for the next level is the class's row of the unpacked GAME.EXE (class_xp_at, a row of
## class_xp_stride bytes from level 2, 4 bytes a level to class_xp_last), past it the last total plus (level - last)
## times the class's increment (xp_increment_at, 4 bytes a class); the next level is barred at the race's cap
## (race_caps_at, 7 bytes a race by the record's own race byte race_at) and by stat_caps ([race, class, stat index or -1
## for the level alone, level, "eq" / "lt" / "ge", value]: Strength and Intelligence exceptions). Set when any class
## reaches its total (a total of 0 or less, the druid's -1, never does).
static func _pools_can_level_up(m: PartyMember) -> bool:
	var c := cfg()
	var img := _img()
	var g: PackedByteArray = m.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray())
	var race_at := String(c.get("race_at", "")).hex_to_int()
	var race: int = g[race_at] if race_at > 0 and race_at < g.size() else -1
	var xp_at := String(c.class_xp_at).hex_to_int()
	var stride := int(c.get("class_xp_stride", 0))
	var last := int(c.get("class_xp_last", 11))
	var inc_at := String(c.get("xp_increment_at", "")).hex_to_int()
	var caps_at := String(c.get("race_caps_at", "")).hex_to_int()
	for cls in int(c.get("classes", 7)):
		var lv := m.level_in(cls)
		if lv <= 0 or lv >= int(c.get("level_max", 40)):
			continue
		var next := lv + 1
		var need := -1
		var at := xp_at + cls * stride + (mini(next, last) - 2) * 4
		if at >= 0 and at + 4 <= img.size():
			need = img.decode_s32(at)
			if next > last and inc_at > 0 and inc_at + cls * 4 + 4 <= img.size():
				need += (next - last) * img.decode_s32(inc_at + cls * 4)
		var capped := false
		if race >= 0 and caps_at > 0 and caps_at + race * 7 + cls < img.size():
			capped = img[caps_at + race * 7 + cls] <= lv
		for e in c.get("stat_caps", []):
			if int(e[0]) != race or int(e[1]) != cls or int(e[3]) != lv and String(e[4]) != "ge":
				continue
			var v := lv if int(e[2]) < 0 else (m.stats[int(e[2])] if int(e[2]) < m.stats.size() else 0)
			match String(e[4]):
				"eq":
					capped = capped or v == int(e[5])
				"lt":
					capped = capped or v < int(e[5])
				"ge":
					capped = capped or lv >= int(e[3])
		if need > 0 and not capped and m.experience >= need:
			return true
	return false
