class_name AreaNames
extends RefCounted
## The area names table (content/poolrad/areas.json; Q10, chat 39): an area's name by its ECL data
## set and script block, for ours' additions (the save/load menu). The original shows no area names.
## Each entry: name, source (the game's text or the cluebook), confirmed (Jeremy confirmed it).

## The loaded game's table: GameData.content_file("areas.json") (Pool: res://content/poolrad/areas.json).
const FILE := "areas.json"

static var _tables := {}


## {"name", "source", "confirmed"} for the area, or {} when the table has none. `at`: the party's square; an entry's
## "parts" (each {"name", "rect": [x0, y0, x1, y1]}, corners included) name the squares of one map that are a place
## of their own (P197 / P185, main chat 255: Curse's Wizard's Tower roof shares the tower's map and script block), so
## the automap shows them as their own map under their own title. An entry's "levels" ({"cell", "names"}) name each value
## of a script cell (P239, Jeremy 2026-12-24: one PLACE: PART name a level: Silver Blades' lift keeps the mines' level in
## the game's 0x4C69, ECL2.48 0x8120, and blocks 49-51 run several levels each); `read`: the cell's value by its address
## (none: the entry's own name).
static func lookup(data_set: int, block: int, path: String = "", at: Vector2i = Vector2i(-1, -1),
		read: Callable = Callable()) -> Dictionary:
	var areas: Dictionary = _table(path if path != "" else GameData.content_file(FILE))
	var a = areas.get("%d:%d" % [data_set, block], null)
	if not a is Dictionary:
		return {}
	var name := String(a.get("name", ""))
	var lv = a.get("levels", null)
	if lv is Dictionary and read.is_valid():
		var v := int(read.call(String(lv.get("cell", "")).hex_to_int()))
		name = String((lv.get("names", {}) as Dictionary).get(str(v), name))
	for p in a.get("parts", []):
		var r: Array = p.get("rect", [])
		if r.size() == 4 and at.x >= int(r[0]) and at.y >= int(r[1]) and at.x <= int(r[2]) and at.y <= int(r[3]):
			name = String(p.get("name", name))
			break
	return {"name": name, "source": String(a.get("source", "")), "confirmed": bool(a.get("confirmed", false))}


static func _table(path: String) -> Dictionary:
	if not _tables.has(path):
		var areas := {}
		var f := FileAccess.open(path, FileAccess.READ)
		if f != null:
			var data = JSON.parse_string(f.get_as_text())
			if data is Dictionary and data.get("areas") is Dictionary:
				areas = data.areas
		_tables[path] = areas
	return _tables[path]
