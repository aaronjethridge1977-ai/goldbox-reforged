class_name ArenaWatch
## Lab only (Combat Chat 85; the arena / fight school, Jeremy 2026-12-01 20:30): records a fight for
## tools/arena/arena.py. Key `arena=<file>` in main.gd's --keys replay, before the fight opens (a staged test
## fight's F, or the step into a script's fight): from then on every fight the replay plays is written to <file>, one
## JSON object a line (format "gbr-arena-log/1", read by tools/arena/arena.py; the README there):
##   {"t": "start", "party": [<member>...]}                      the party as the key found it
##   {"t": "fight", "fight": n, "figs": [<fig>...]}              a fight opened (its figures as placed)
##   {"t": "turn", "fight": n, "round": r, "who": name, "team": 0|1, "figs": [<fig>...]}
##                                                               a figure's turn began (every figure, both sides)
##   {"t": "msg", "fight": n, "round": r, "who": name, "text": "..."}   each line the fight shows, with whose turn
##   {"t": "end", "fight": n, "outcome": "won"|"lost"|"fled"|"other", "rounds": r, "party": [<member>...]}
## <fig> = [index, name, hp, status, x, y, team, down]; <member> = {"name", "hp", "hp_max", "status",
## "spells": {name: count memorized}, "items": {name: count}} (items with a count, else 1 each).
## Changes nothing in the fight: it only reads (a frame poll and the fight's `message` signal).

const _OUTCOMES := {1: "won", 2: "lost", 3: "fled"}


static func watch(main: Node, path: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		push_warning("arena: can't write " + path)
		return
	var screen = main._combat
	var table := SpellTable.shared(main._game_path)
	_put(f, {"t": "start", "party": _party(main._party, table)})
	var cur = null
	var fight := 0
	var last_active := -2
	var last_round := -1
	var ended := false
	var state := {"fight": 0, "round": 0, "who": ""}
	while is_instance_valid(main) and main.is_inside_tree():
		await SafeWait.frame(main)
		var c = screen.get("_combat")
		if c != cur:
			cur = c
			if c != null:
				fight += 1
				ended = false
				last_active = -2
				last_round = -1
				state.fight = fight
				state.round = 0
				state.who = ""
				(c as Combat).message.connect(func(t: String) -> void:
					_put(f, {"t": "msg", "fight": state.fight, "round": state.round, "who": state.who, "text": t}))
				_put(f, {"t": "fight", "fight": fight, "figs": _figs(c)})
		if c == null:
			continue
		var rn: int = c.round_no
		var act: int = c.active
		if not ended and (act != last_active or rn != last_round):
			last_active = act
			last_round = rn
			state.round = rn
			if act >= 0 and act < c.combatants.size():
				var e: Dictionary = c.combatants[act]
				state.who = (e.who as PartyMember).name
				_put(f, {"t": "turn", "fight": fight, "round": rn, "who": state.who, "team": int(e.team), "figs": _figs(c)})
		var res: int = int(screen.get("_result"))
		if not ended and res != 0:
			ended = true
			var party: Array = screen.get("_party")
			_put(f, {"t": "end", "fight": fight, "outcome": _OUTCOMES.get(res, "other"), "rounds": rn,
				"figs": _figs(c), "party": _party(party, table)})


static func _put(f: FileAccess, d: Dictionary) -> void:
	f.store_line(JSON.stringify(d))
	f.flush()


static func _figs(c) -> Array:
	var out := []
	for i in c.combatants.size():
		var e: Dictionary = c.combatants[i]
		var m: PartyMember = e.who
		out.append([i, m.name, m.hp, m.status, e.cell.x, e.cell.y, int(e.team), bool(e.get("down", false))])
	return out


static func _party(members: Array, table: SpellTable) -> Array:
	var out := []
	for m in members:
		var pm := m as PartyMember
		var spells := {}
		for id in pm.memorized:
			var n := table.name_of(id) if table != null and table.valid(id) else str(id)
			spells[n] = int(spells.get(n, 0)) + 1
		var items := {}
		for it in pm.items:
			var k := it.name.strip_edges()
			items[k] = int(items.get(k, 0)) + maxi(it.count, 1)
		out.append({"name": pm.name, "hp": pm.hp, "hp_max": pm.hp_max, "status": pm.status,
			"spells": spells, "items": items})
	return out
