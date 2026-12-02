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


## The open fight as the Player's field file (tools/original_player/field.py and doctrine.py read it; the arena's
## interactive mode writes one at each member's menu: plan_fight.gd's `ask`). Figures numbered party first (1..party_n)
## then the foes, as the Player's: n, name, hp, max, status, x, y, fp (footprint), fx (effect types; 0x5F for a risen
## boar's fight-on, kept by ours as the combatant's dies_in; Combat Chat 86), dies_in (its rounds left), cl / mu / fi
## (cleric, magic-user, fighter-class levels), lv (the top level), race, thac0, ac, att2 (attacks x2), dice; walls (the
## field's cells no figure can enter), clouds (Stinking Cloud cells), spells ({n: "Name xK (range R), ..."}: range 0
## leaves the doctrine its own default; cures "(touch)").
static func snapshot(cs, title: String) -> Dictionary:
	var c = cs._combat
	var order := []
	for i in cs._combatants.size():
		if int(cs._combatants[i].team) == 0:
			order.append(i)
	var party_n := order.size()
	for i in cs._combatants.size():
		if int(cs._combatants[i].team) != 0:
			order.append(i)
	var table := SpellTable.shared(cs._game_path)
	var figs := []
	var spells := {}
	for k in order.size():
		var e: Dictionary = cs._combatants[order[k]]
		var m: PartyMember = e.who
		var fx := []
		for a in m.affects:
			fx.append(int(a.effect))
		if int(e.get("dies_in", 0)) > 0 and not 0x5F in fx:
			fx.append(0x5F)     # a risen wild boar's fight-on (the original's effect 0x5F; ours keeps it as dies_in)
		var lv := 0
		for cl in 8:
			lv = maxi(lv, m.level_in(cl))
		figs.append({"n": k + 1, "name": m.name, "hp": m.hp, "status": m.status, "x": e.cell.x, "y": e.cell.y,
			"fx": fx, "cl": m.level_in(0), "mu": m.level_in(5), "fi": maxi(m.level_in(2), maxi(m.level_in(3), m.level_in(4))),
			"fp": int(e.get("fp", 1)), "max": m.hp_max, "lv": lv, "race": m.race_id, "thac0": m.thac0, "ac": m.ac,
			"att2": m.half_attacks, "dice": m.damage, "down": bool(e.get("down", false)), "dies_in": int(e.get("dies_in", 0))})
		if k < party_n:
			var count := {}
			var names := []
			for id in m.memorized:
				if table == null or not table.valid(id):
					continue
				var nm := table.name_of(id)
				if not count.has(nm):
					names.append(nm)
				count[nm] = int(count.get(nm, 0)) + 1
			var parts := PackedStringArray()
			for nm in names:
				var u := String(nm).to_upper()
				var rng := "(touch)" if u.begins_with("CURE") else "(range 0)"
				parts.append("%s x%d %s" % [String(nm).capitalize(), count[nm], rng])
			spells[str(k + 1)] = ", ".join(parts)
	var walls := []
	var f: Battlefield = c.field
	for y in Battlefield.HEIGHT:
		for x in Battlefield.WIDTH:
			if not f.walkable(x, y):
				walls.append([x, y])
	var clouds := []
	if c.magic != null:
		for cl in c.magic.clouds:
			for cell in cl.cells:
				clouds.append([cell.x, cell.y])
	return {"title": title, "figs": figs, "party_n": party_n, "walls": walls, "clouds": clouds, "spells": spells,
		"source": "arena"}
