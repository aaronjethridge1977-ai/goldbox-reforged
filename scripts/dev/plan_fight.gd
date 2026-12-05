class_name PlanFight
## Lab (main chat 96, Guide 12's step 3: "try plans in ours first"): plays the open fight by a plan file and prints
## its result, so candidate plans can be compared in ours over many seeds before the Player plays the best one in the
## original. Key `planfight=<plan file>` in main.gd's --keys replay, once the fight is open (after the keys that walk
## into it). tools/lab/planfight.sh runs a plan list over seeds and sums the results.
##
## The plan file, one entry a line (# comments; names and spells as the game shows them, any case):
##   <MEMBER> <round> cast <SPELL> [on <FIGURE>] [x<picks>]   CAST that spell (the first in the list with that name);
##                                                             aimed by NEXT until a figure whose name holds FIGURE
##                                                             (else the aim's first), TARGET <picks> times, EXIT
##   <MEMBER> <round> use <ITEM> [on <FIGURE>] [x<picks>]     USE the first item whose name holds ITEM, aimed so
##   <MEMBER> <round> aim <FIGURE>                             AIM, NEXT to that figure, TARGET
##   (FIGURE as "@<x>,<y>": the foe in the aim's list nearest that square, a bunch's middle; main chat 165)
##   <MEMBER> <round> turn | guard | delay | done | quick      TURN; DONE's GUARD / DELAY / QUIT; QUICK
##   <MEMBER> <round> move <dir>...                            MOVE, a step each direction (N NE E SE S SW W NW), Enter
##   <MEMBER> <round> move to <x>,<y>                          MOVE, stepping toward the square (straight, else the two
##                                                             directions beside it; never into a figure or off the
##                                                             field), Enter once there, blocked or out of movement
##                                                             (main chat 165). A move is carried out once a round; the
##                                                             member's next line for that round then plays (CAST, AIM,
##                                                             GUARD ...: write it after the move), else DONE (QUIT)
##   magic on                                                  Alt-M at the first turn: QUICK members cast
##   continue yes | no | ask                                   CONTINUE BATTLE? answered so (default NO; main chat 98); ask
##                                                             (with `ask`): asked of the orders' writer each time
##                                                             (c<wave>_r<round>.json -> `continue yes|no`)
##   waves <n>                                                 follow n fights in a row (default 1; main chat 99): after a
##                                                             won fight, Enter past the texts, EXIT and NO at the
##                                                             treasure (left behind), until the next fight opens
##   wave <n>                                                  the entries below are for the n-th fight (those before any
##                                                             wave line: the first); MAGIC ON holds for every wave
##   ask <dir> [<seconds>]                                     the arena's interactive mode (Combat Chat 85): a member's
##                                                             menu with no entry writes the field (the Player's field
##                                                             file: ArenaWatch.snapshot) to <dir>/f<wave>_r<round>_<NAME>
##                                                             .json and waits (default 600 s) for <same>.orders: plan lines
##                                                             for that turn (names with _ for spaces); none: QUICK.
##                                                             A begun spell's aim asks again at the turn it goes off
##                                                             (a<wave>_r<round>_<NAME>.json, "aim": the spell; orders
##                                                             `NAME R aim @x,y` or `NAME R aim none`), and an area spell
##                                                             is never aimed where its area holds one of ours
## <round> is a number or a range (1-3) or "*" (every round). A member's turn with no entry is played on QUICK for
## that turn (ours' QUICK, as the original's); the member is taken off QUICK again before a round with an entry.
## Entries that can't be carried out (no CAST on the menu, the spell not memorized) fall back to QUICK, logged.
##
## Prints "PLANFIGHT <key> <why>" per key, "PLANFIGHT WAVE <n> ..." after each fight of a plan with waves, and at the
## end one line (for waves: the first fight's HP to the last's end, rounds summed, waves=<fights played>/<n>):
##   PLANFIGHT RESULT outcome=<won|lost|fled|other> rounds=<n> hp=<before>-><after> lost=<n> down=<names> dead=<names>

const _OUTCOMES := {1: "won", 2: "lost", 3: "fled"}
const _DIR_NAMES := ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]     # Combat.DIRS' order
const _DIR_KEYS := ["Up", "PageUp", "Right", "PageDown", "Down", "End", "Left", "Home"]     # the MOVE loop's keys


static func _parse(path: String) -> Dictionary:
	var plan := {"entries": [], "magic": false, "cont": false, "cont_ask": false, "waves": 1, "ask": "", "ask_wait": 600.0}
	var n := 0
	var wave := 1
	for raw in FileAccess.get_file_as_string(path).split("\n"):
		var l := raw.split("#")[0].strip_edges()
		if l == "":
			continue
		var w := l.split(" ", false)
		if w[0].to_lower() == "magic":
			plan.magic = w.size() < 2 or w[1].to_lower() == "on"
			continue
		if w[0].to_lower() == "waves" and w.size() > 1:
			plan.waves = maxi(1, int(w[1]))
			continue
		if w[0].to_lower() == "wave" and w.size() > 1:
			wave = maxi(1, int(w[1]))
			continue
		if w[0].to_lower() == "ask" and w.size() > 1:
			plan.ask = w[1]
			if w.size() > 2:
				plan.ask_wait = float(w[2])
			continue
		if w[0].to_lower() == "continue":
			plan.cont = w.size() > 1 and w[1].to_lower() == "yes"
			plan.cont_ask = w.size() > 1 and w[1].to_lower() == "ask"
			continue
		if w.size() < 3:
			push_warning("planfight: bad line: " + l)
			continue
		var e := {"who": w[0].to_upper(), "act": w[2].to_lower(), "arg": "", "on": "", "picks": 1, "line": l, "wave": wave, "i": n}
		n += 1
		var r := w[1]
		if r == "*":
			e.r0 = 1
			e.r1 = 9999
		elif "-" in r:
			e.r0 = int(r.split("-")[0])
			e.r1 = int(r.split("-")[1])
		else:
			e.r0 = int(r)
			e.r1 = int(r)
		var rest := w.slice(3)
		var words := PackedStringArray()
		var i := 0
		while i < rest.size():
			if rest[i].to_lower() == "on" and i + 1 < rest.size():
				e.on = " ".join(rest.slice(i + 1)).to_upper()
				var m := RegEx.create_from_string(" X([0-9]+)$").search(e.on)
				if m != null:
					e.picks = int(m.get_string(1))
					e.on = e.on.substr(0, m.get_start())
				break
			if RegEx.create_from_string("^x[0-9]+$").search(rest[i].to_lower()) != null:
				e.picks = int(rest[i].substr(1))
			else:
				words.append(rest[i])
			i += 1
		e.arg = " ".join(words).to_upper()
		if e.act == "aim":
			e.on = e.arg
		if e.act == "move":
			e.on = ""
			e.steps = []
			var mw := w.slice(3)
			if mw.size() >= 2 and mw[0].to_lower() == "to" and "," in mw[1]:
				e.to = Vector2i(int(mw[1].split(",")[0]), int(mw[1].split(",")[1]))
			else:
				for d in mw:
					var di := _DIR_NAMES.find(d.to_upper())
					if di < 0:
						push_warning("planfight: bad direction %s: %s" % [d, l])
					else:
						e.steps.append(di)
		plan.entries.append(e)
	return plan


## The member's first entry for that round, skipping the moves already carried out this round (`used`: "i:round").
static func _entry(plan: Dictionary, who: String, rnd: int, wave := 1, used := {}) -> Dictionary:
	for e in plan.entries:
		if used.has("%d:%d" % [e.i, rnd]):
			continue
		if e.wave == wave and e.who == who.to_upper() and rnd >= e.r0 and rnd <= e.r1:
			return e
	return {}


static func _party_hp(cs) -> Array:
	var hp := 0
	var down := PackedStringArray()
	var dead := PackedStringArray()
	for c in cs._combatants:
		if c.team != 0:
			continue
		var m: PartyMember = c.who
		hp += maxi(m.hp, 0)
		if m.status >= 6:     # DEAD, STONED, GONE (PartyMember.STATUS_NAMES)
			dead.append(m.name.replace(" ", "_"))
		elif m.status in [4, 5] or m.hp <= 0:     # UNCONSCIOUS, DYING
			down.append(m.name.replace(" ", "_"))
	return [hp, down, dead]


## Key `planprep=<plan file>`, before the keys that walk into the fight: each member's QUICK flag (the record's, kept
## from the last fight: GAME.OVR 0xAA38) set as the plan's round 1 wants it: off for a member with a round-1 entry (so
## the menu comes, even for the fight's first figure), on for the others. NPCs are left alone.
static func prepare(main: Node, path: String) -> void:
	_prepare_wave(main, _parse(path), 1)


static func _prepare_wave(main: Node, plan: Dictionary, wave: int) -> void:
	for m in main._party:
		var w: PartyMember = m
		if w.npc >= 128:
			continue
		var want: bool = plan.ask != "" or not _entry(plan, w.name, 1, wave).is_empty()
		Combat.set_record_quick(w, not want)
		print("   PLANFIGHT prep%s %s %s" % ["" if wave == 1 else " wave %d" % wave, w.name, "menu in round 1" if want else "QUICK"])


## The field as the fight opens: every figure (team, name, cell, HP) and each member's memorized spells, so a plan can
## name its figures and spells.
static func _print_field(cs) -> void:
	# The ground around the figures (main chat 165, for move orders): '#' no step, '.' ground, 'P' party, 'F' foe.
	var f = cs._combat.field
	if f != null:
		var lo := Vector2i(1 << 20, 1 << 20)
		var hi := Vector2i(-1, -1)
		for c in cs._combatants:
			lo = Vector2i(mini(lo.x, c.cell.x), mini(lo.y, c.cell.y))
			hi = Vector2i(maxi(hi.x, c.cell.x + 1), maxi(hi.y, c.cell.y + 1))
		var occ := {}
		for c in cs._combatants:
			for p in Combat.cells_at(c.cell, int(c.get("fp", 1))):
				occ[p] = "P" if c.team == 0 else "F"
		print("PLANFIGHT MAP x %d-%d" % [lo.x - 4, hi.x + 4])
		for y in range(lo.y - 4, hi.y + 5):
			var row := ""
			for x in range(lo.x - 4, hi.x + 5):
				row += occ.get(Vector2i(x, y), "." if f.in_bounds(x, y) and f.walkable(x, y) else "#")
			print("PLANFIGHT MAP %3d %s" % [y, row])
	for c in cs._combatants:
		var w: PartyMember = c.who
		var line := "PLANFIGHT FIELD %s %s %s HP %d" % ["party" if c.team == 0 else "foe", w.name, str(c.cell), w.hp]
		if c.team == 0 and cs._sheet != null:
			var names := PackedStringArray()
			for row in cs._sheet._spell_rows(w):
				if row[1] != 0:
					names.append(String(row[0]).to_upper())
			if not names.is_empty():
				line += " spells " + ", ".join(names)
		print(line)


static func run(main: Node, path: String) -> void:
	var plan := _parse(path)
	var cs = main._combat
	var first: Dictionary = {}
	var r: Dictionary = {}
	var rounds := 0
	var wave := 1
	while true:
		r = await _fight(main, plan, wave)
		if first.is_empty():
			first = r
		rounds += int(r.rounds)
		if plan.waves > 1:
			print("PLANFIGHT WAVE %d outcome=%s rounds=%d hp=%d->%d lost=%d down=%s dead=%s" % [wave, _OUTCOMES.get(r.result, "other(%d)" % r.result),
				r.rounds, r.hp0, r.end[0], r.hp0 - r.end[0], ",".join(r.end[1]), ",".join(r.end[2])])
		if r.result != 1 or wave >= plan.waves:
			break
		if not await _between(main, plan, wave + 1, r.fight):
			break
		wave += 1
	var end: Array = r.end
	var tail := "" if plan.waves == 1 else " waves=%d/%d" % [wave, plan.waves]
	print("PLANFIGHT RESULT outcome=%s rounds=%d hp=%d->%d lost=%d down=%s dead=%s%s" % [_OUTCOMES.get(r.result, "other(%d)" % r.result),
		rounds, first.hp0, end[0], first.hp0 - end[0], ",".join(end[1]), ",".join(end[2]), tail])


## Between two fights of a plan with waves (main chat 99): Enter past the texts (THE PARTY HAS WON, the script's),
## EXIT at the treasure and NO to DO YOU WANT TO GO BACK AND CLAIM YOUR TREASURE?, until the next fight opens.
## Each member's QUICK flag is set for the next wave's round 1 once the last fight has closed. False when no fight
## opens within 120 s (the plan asked for more waves than the place has).
static func _between(main: Node, plan: Dictionary, wave: int, last_fight) -> bool:
	var cs = main._combat
	var prepared := false
	var t_end := Time.get_ticks_msec() + 120000
	var last := ""
	var steady := 0
	var pressed_ms := 0
	while Time.get_ticks_msec() < t_end:
		await main.get_tree().process_frame
		if cs.visible and cs._combat != null and cs._combat != last_fight:
			print("   PLANFIGHT wave %d opens" % wave)
			return true
		if not prepared and not cs.visible:
			_prepare_wave(main, plan, wave)
			prepared = true
		var tr = main._treasure
		var st := "busy" if main._busy else "other"
		if tr != null and tr.visible:
			st = "treasure:" + String(tr._mode)
		steady = steady + 1 if st == last else 0
		last = st
		if st == "busy" or steady < 3 or Time.get_ticks_msec() - pressed_ms < 500:
			continue
		var k := "Enter"
		if st == "treasure:menu":
			k = "e"
		elif st == "treasure:ask_exit":
			k = "n"
		print("   PLANFIGHT %s (between waves: %s)" % [k, st])
		await main._press(k)
		pressed_ms = Time.get_ticks_msec()
		steady = 0
	print("   PLANFIGHT wave %d: no fight opened in 120 s" % wave)
	return false


## One fight by the plan's entries for that wave: {result, rounds, hp0, end, fight}.
static func _fight(main: Node, plan: Dictionary, wave: int) -> Dictionary:
	var cs = main._combat
	CombatScreen.lab_original_aim = true     # the original's AIM cycle (TARGETING SKIPS PARTY off)
	var seen := false
	var hp0 := -1
	var last_round := -1
	var cur: Dictionary = {}     # the entry being carried out
	var phase := ""              # "", "choose", "aim", "done"
	var aim_n := 0
	var picks := 0
	var picked := []
	var list_n := 0     # End presses in the spell list (a guard)
	var aim_seen := []  # the figures NEXT has lit in this aim    # the figures this aim has TARGETed: a second pick looks for another (main chat 165)
	var pend := {}      # member -> the entry whose CAST / USE was pressed: a spell with a casting time aims later (main chat 98)
	var aim_who := ""
	var tries := {}     # member:round -> menu actions pressed; a 4th falls back to QUICK (main chat 98)
	var used := {}      # "entry:round" -> true: a move carried out (main chat 165)
	var moved := {}     # member:round -> moves carried out: with no entry left, DONE rather than QUICK
	var asked := {}     # member:round -> the field written and the orders read (`ask`)
	var reaimed := {}   # member:round -> a begun spell's aim asked again at the turn it goes off (`ask`, Combat Chat 86)
	var mv := {}        # the move being walked: {e, n (keys pressed)}
	var last := ""
	var steady := 0
	var pressed_at := ""         # the state a key was sent at: no key again until the state changes (or 3 s pass:
	var pressed_ms := 0          # a key the screen ate, as at the fight's first menu, is sent again)
	var result := 0
	var rounds := 0
	var fight = null
	var t_end := Time.get_ticks_msec() + 3600000
	while Time.get_ticks_msec() < t_end:
		await main.get_tree().process_frame
		if not cs.visible or cs._combat == null:
			if seen:
				break
			continue
		if hp0 < 0:
			fight = cs._combat
			hp0 = _party_hp(cs)[0]
			_print_field(cs)
			if plan.magic:     # at the fight's start: a plan with no entries never shows a menu
				cs.toggle_magic()
				print("   PLANFIGHT magic on")
		rounds = maxi(rounds, cs._combat.round_no)
		if cs._result != 0 and not cs._asking_continue:
			result = cs._result
			break
		# A new round: members with an entry in it come off QUICK (not the one acting).
		if cs._combat.round_no != last_round:
			last_round = cs._combat.round_no
			for i in cs._combatants.size():
				var c: Dictionary = cs._combatants[i]
				var w: PartyMember = c.who
				if c.team != 0 or w.npc >= 128 or i == cs._combat.active:
					continue
				var want: bool = plan.ask != "" or not _entry(plan, w.name, last_round, wave).is_empty()
				if want and c.get("quick", false):
					c.quick = false
					Combat.set_record_quick(w, false)
		var st := ""
		var sheet = cs._sheet
		if cs._asking_continue:
			st = "continue"
		elif cs._asking_abort:
			st = "abort"
		elif cs._asking_ally:
			st = "ally"
		elif cs._asking_flee:
			st = "flee"
		elif sheet != null and sheet.visible and sheet._mode == "cast":
			st = "choose"
		elif sheet != null and sheet.visible and sheet._mode == "items":
			st = "use"
		elif sheet != null and sheet.visible and sheet._mode == "scroll":
			st = "scroll"
		elif cs._flash != "" or cs._row24_msg != "" or cs._announcing or main._busy:
			st = ""
		elif cs._cmode == "move" and cs._combat.active >= 0:
			var mc: Dictionary = cs._combatants[cs._combat.active]
			st = "move:%d:%d:%d:%d" % [cs._combat.active, mc.cell.x, mc.cell.y, mc.moves]
		elif cs._cmode == "aim":
			st = "aim:%d:%d" % [cs._aim_index, cs._aim_list.size()]
		elif cs._cmode == "done":
			st = "done"
		elif cs._cmode == "menu" and cs._combat.active >= 0 and not cs._combatants[cs._combat.active].get("quick", false):
			st = "menu:%d:%d:" % [cs._combat.active, cs._combat.round_no] + ",".join(cs._bottom_menu())
		steady = steady + 1 if st == last else 0
		last = st
		if pressed_at != "":
			if (st == pressed_at or st == "") and Time.get_ticks_msec() - pressed_ms < 3000:
				continue
			pressed_at = ""
		if st == "" or steady < 3:
			continue
		var k := ""
		var why := ""
		if st == "continue":
			var yes: bool = plan.cont
			if plan.get("cont_ask", false) and plan.ask != "":
				yes = await _ask_continue(main, plan, cs, wave)
			k = "y" if yes else "n"
			why = "CONTINUE BATTLE: " + ("YES" if yes else "NO")
		elif st == "abort":
			k = "y"
			why = "ABORT SPELL: YES"
		elif st == "ally" or st == "flee":
			k = "n"
			why = st + "? NO"
		elif st == "choose":
			var ids: Array = sheet._spell_ids()
			var want_id := -1
			for row in sheet._spell_rows(sheet._who()):
				# Curse's list counts the copies ("FIREBALL (3)", character_sheet.counted_rows): match the name before
				# the count (Combat Chat 101: every Curse spell held twice or more fell to QUICK here).
				var nm := String(row[0]).to_upper()
				if nm.ends_with(")") and nm.rfind(" (") > 0:
					nm = nm.left(nm.rfind(" ("))
				if row[1] != 0 and nm == cur.get("arg", ""):
					want_id = int(row[1])
					break
			if want_id < 0 or not want_id in ids:
				k = "e"
				why = "no %s to cast: EXIT" % cur.get("arg", "?")
				cur = {"act": "quick"}
			elif list_n > 2 * sheet._spell_rows(sheet._who()).size() + 2:
				k = "e"
				why = "%s not reached on the page: EXIT" % cur.get("arg", "?")
				cur = {"act": "quick"}
				list_n = 0
			elif int(sheet._spell_rows(sheet._who())[clampi(sheet._cast_cursor, 0, sheet._spell_rows(sheet._who()).size() - 1)][1]) != want_id:
				# _cast_cursor is a row of _spell_rows (the level lines count), not an index of _spell_ids (main chat 165:
				# MIRA's STINKING CLOUD under its level line was never lit and End ran for good)
				k = "End"
				why = "spell list down"
				list_n += 1
			else:
				k = "c"
				list_n = 0
				why = "CAST " + cur.arg
				aim_n = 0
				picks = 0
				picked = []
				aim_seen = []
		elif st == "use":
			var m: PartyMember = sheet._who()
			var at := -1
			for j in m.items.size():
				if cur.get("arg", "") != "" and cur.arg in m.items[j].name.to_upper():
					at = j
					break
			if at < 0 or cur.get("act", "") != "use":
				k = "e"
				why = "no %s to use: EXIT" % cur.get("arg", "?")
				cur = {"act": "quick"}
			elif sheet._cursor != at:
				k = "End"
				why = "item list down"
			else:
				k = "u"
				why = "USE " + m.items[at].name
				aim_n = 0
				picks = 0
				picked = []
				aim_seen = []
		elif st.begins_with("move:"):
			var mk := _move_key(cs, mv)
			k = mk[0]
			why = mk[1]
		elif st == "scroll":
			# A scroll's own page (<NAME>'S SPELLS ON SCROLL, the last spell lit): CAST it (main chat 98).
			k = "c"
			why = "scroll: CAST"
		elif st.begins_with("aim:"):
			var items: Array = cs._bottom_menu()
			var aw := ""
			if cs._combat.active >= 0 and cs._combat.active < cs._combatants.size():
				aw = String(cs._combatants[cs._combat.active].who.name)
			if aw != aim_who:
				aim_who = aw
				picks = 0
				picked = []
				aim_seen = []
				aim_n = 0
			if pend.has(aw):
				cur = pend[aw]
				# `ask` (Combat Chat 86): a begun spell goes off at the caster's next turn (Fireball, main chat 98); its aim
				# was ordered on the field of the turn it began. Ask again on this field (arena seed 50010002: both
				# Fireballs went off on a troll by then in contact with our line).
				var rk := "%s:%d" % [aw, cs._combat.round_no]
				if plan.ask != "" and cs._spell_resolving and not reaimed.has(rk) and cs._combat.magic != null \
						and cs._combat.magic.aim_kind(cs._spell_id) == "area":
					reaimed[rk] = true
					var on2: String = await _ask_aim(main, plan, cs, cs._combatants[cs._combat.active].who, cs._combat.round_no, wave, String(cur.get("arg", "")))
					if on2 != "":
						cur = cur.duplicate()
						if on2 == "none":
							cur.abort = true
						else:
							cur.on = on2
						pend[aw] = cur
					last = ""
					steady = 0
					continue
			var tj: int = cs._aim_list[cs._aim_index] if cs._aim_index < cs._aim_list.size() else -1
			var tname := String(cs._combatants[tj].who.name).to_upper() if tj >= 0 else ""
			var on: String = cur.get("on", "")
			var match_here := on == "" or on in tname
			if on.begins_with("@") and "," in on and tj >= 0:
				var sq := Vector2i(int(on.substr(1).split(",")[0]), int(on.split(",")[1]))
				var best := -1
				var bd := 1 << 20
				if not tj in aim_seen:
					aim_seen.append(tj)
				# First the nearest foe in the list; after a whole round of NEXT, the nearest of those NEXT lit (the list
				# can hold figures NEXT never lights: main chat 165, a Stinking Cloud's NEXT ran 19 times without it).
				# `ask` (Combat Chat 86): a helpful spell's square is one of ours (the spell's offensive flag, as the aim's own
				# list, combat_screen _start_aim); Combat Chat 85's doctrine runs cured the kobold nearest the patient
				var ours_wanted: bool = plan.ask != "" and cs._aim_for == "spell" and cs._combat.magic != null \
						and cs._combat.magic.table.field(cs._spell_id, 14) == 0
				for j in (cs._aim_list if aim_n < cs._aim_list.size() else aim_seen):
					if (cs._combatants[j].team == 0) != ours_wanted:
						continue     # a square's figure is a foe: never a cloud or a fireball on our own
					if plan.ask != "" and _area_hits_ours(cs, cs._combatants[j].cell):
						continue     # `ask`: never an area spell whose area (ours' own) holds one of ours
					var cj: Vector2i = cs._combatants[j].cell
					var dj := maxi(absi(cj.x - sq.x), absi(cj.y - sq.y))
					if dj < bd:
						bd = dj
						best = j
				match_here = tj == best
			if tj in picked and cs._aim_list.any(func(j: int) -> bool: return not j in picked and (on == "" or on.begins_with("@") or on in String(cs._combatants[j].who.name).to_upper())):
				match_here = false     # an earlier pick: another figure of the kind is left
			if plan.ask != "" and match_here and tj >= 0 and _area_hits_ours(cs, cs._aim_cell):
				match_here = false
			if cur.get("abort", false):
				k = "e"
				why = "aim EXIT (asked again at the aim: no safe square)"
			elif picks >= int(cur.get("picks", 1)) or aim_n > 2 * cs._aim_list.size() + 4:
				k = "e"
				why = "aim EXIT"
			elif on.begins_with("@") and not match_here and aim_n >= 2 * cs._aim_list.size():
				# A square's foe never lit: EXIT rather than TARGET whoever is lit (main chat 165: a Stinking Cloud on
				# MIRA herself)
				k = "e"
				why = "aim EXIT (no foe near %s lit)" % on
			elif "TARGET" in items and (match_here or (aim_n >= cs._aim_list.size() and not on.begins_with("@"))):
				k = "t"
				why = "TARGET %s %s" % [tname, str(cs._combatants[tj].cell) if tj >= 0 else ""]
				picks += 1
				picked.append(tj)
				aim_n = 0
			else:
				k = "n"
				why = "aim NEXT"
				aim_n += 1
		elif st == "done":
			var items: Array = cs._bottom_menu()
			var act: String = cur.get("act", "done")
			if act == "guard" and "GUARD" in items:
				k = "g"
				why = "GUARD"
			elif act == "delay" and "DELAY" in items:
				k = "d"
				why = "DELAY"
			else:
				k = "q"
				why = "QUIT"
		elif st.begins_with("menu:"):
			seen = true
			var p := st.split(":")
			var who: PartyMember = cs._combatants[int(p[1])].who
			var rnd := int(p[2])
			var items := p[3].split(",")
			cur = _entry(plan, who.name, rnd, wave, used)
			var tk := "%s:%d" % [who.name, rnd]
			if cur.is_empty() and plan.ask != "" and not asked.has(tk):
				asked[tk] = true
				await _ask(main, plan, cs, who, rnd, wave)
				cur = _entry(plan, who.name, rnd, wave, used)
			if cur.is_empty() and moved.has(tk):
				cur = {"act": "done", "line": "after the move: DONE"}
			var act: String = cur.get("act", "quick")
			aim_who = ""
			tries[tk] = int(tries.get(tk, 0)) + 1
			if act != "quick" and tries[tk] > 3 + int(moved.get(tk, 0)):
				print("   PLANFIGHT round %d %s: %s tried 3 times: QUICK" % [rnd, who.name, act])
				act = "quick"
				cur = {}
			if act == "cast" and "CAST" in items:
				k = "c"
				pend[who.name] = cur
			elif act == "use" and "USE" in items:
				k = "u"
				pend[who.name] = cur
			elif act == "aim" and "AIM" in items:
				k = "a"
				aim_n = 0
				picks = 0
				picked = []
				aim_seen = []
			elif act == "move":
				used["%d:%d" % [cur.i, rnd]] = true
				moved[tk] = int(moved.get(tk, 0)) + 1
				if "MOVE" in items:
					k = "m"
					# ask mode walks the shortest path from the first step (Combat Chat 87: the straight steps first
					# led GARRET up the throne room's diagonal channel to 14,1 and back each round, 3 of 10 hasted
					# runs stalled in wave 2 on kobold leaders in the walled corner at 2-5,1-2)
					mv = {"e": cur, "n": 0, "path": plan.ask != "" and cur.has("to")}
				else:
					print("   PLANFIGHT round %d %s: %s: MOVE not on the menu (%s): next entry" % [rnd, who.name, cur.line, ",".join(items)])
					last = ""
					steady = 0
					continue
			elif act == "turn" and "TURN" in items:
				k = "t"
			elif act in ["guard", "delay", "done"]:
				k = "d"
				# `ask` (Combat Chat 98): a DELAY spends its entry and the member's turn later in the round is asked again
				if act == "delay" and plan.ask != "" and cur.has("i"):
					used["%d:%d" % [cur.i, rnd]] = true
					asked.erase(tk)
			else:
				if act != "quick":
					print("   PLANFIGHT round %d %s: %s not on the menu (%s): QUICK" % [rnd, who.name, act, ",".join(items)])
				k = "q"
				act = "quick"
			why = "round %d %s: %s" % [rnd, who.name, cur.get("line", "QUICK (no entry)") if act != "quick" or not cur.is_empty() else "QUICK (no entry)"]
		if k == "":
			continue
		print("   PLANFIGHT %s (%s)" % [k, why])
		await main._press(k)
		# Lists (End) and the aim (NEXT) may stay in the same state string: those need no change to go on.
		pressed_at = "" if k in ["End", "n"] or st.begins_with("move:") else st
		pressed_ms = Time.get_ticks_msec()
		last = ""
		steady = 0
	# The screen can close before its result was read here (a member's death adds messages; Combat Chat 90's r9res seed
	# 50010002: a won wave with NESSA dead logged other(0) and the next wave never ran): the fight's own outcome then.
	if result == 0 and fight != null:
		result = fight.outcome()
	return {"result": result, "rounds": rounds, "hp0": hp0, "end": _party_hp(cs), "fight": fight}


## `ask` (Combat Chat 85, the arena's interactive mode, a contained change in main's file): the field for this turn as
## <dir>/f<wave>_r<round>_<NAME>.json, then the orders from <same>.orders (written whole: tools/arena/ask.py writes a
## .tmp and renames it) added to the plan for this member, wave and round.
static func _ask(main: Node, plan: Dictionary, cs, who: PartyMember, rnd: int, wave: int) -> void:
	var base := "%s/f%02d_r%02d_%s" % [plan.ask, wave, rnd, who.name.replace(" ", "_")]
	# asked again in the same round (after a DELAY, Combat Chat 98): the old field first, then its orders
	for ext in [".json", ".orders"]:
		if FileAccess.file_exists(base + ext):
			DirAccess.remove_absolute(base + ext)
	var f := FileAccess.open(base + ".json", FileAccess.WRITE)
	if f == null:
		push_warning("planfight: can't write " + base + ".json")
		return
	f.store_string(JSON.stringify(ArenaWatch.snapshot(cs, "Fight %d, round %d: %s's turn" % [wave, rnd, who.name])))
	f.close()
	print("   PLANFIGHT ask %s.json" % base)
	var t_end := Time.get_ticks_msec() + int(float(plan.ask_wait) * 1000.0)
	while not FileAccess.file_exists(base + ".orders") and Time.get_ticks_msec() < t_end:
		await SafeWait.frame(main)
	if not FileAccess.file_exists(base + ".orders"):
		print("   PLANFIGHT ask: no orders in %d s: QUICK" % int(plan.ask_wait))
		return
	var got := _parse(base + ".orders")
	for e in got.entries:
		e.who = String(e.who).replace("_", " ")
		e.wave = wave
		e.i = plan.entries.size()
		plan.entries.append(e)
		print("   PLANFIGHT ask: %s" % e.line)


## `ask` at a begun area spell's aim (Combat Chat 86; a pick spell, a cure or Hold Person, keeps its first aim): the field as <dir>/a<wave>_r<round>_<NAME>.json with "aim": the spell,
## "aimable": the snapshot numbers of the figures the aim can light), then <same>.orders: one line `NAME R aim @x,y` (the new aim) or `NAME R aim none` (EXIT: ABORT SPELL). Returns
## "@x,y", "none", or "" (no answer: the first order's aim stands).
static func _ask_aim(main: Node, plan: Dictionary, cs, who: PartyMember, rnd: int, wave: int, spell: String) -> String:
	var base := "%s/a%02d_r%02d_%s" % [plan.ask, wave, rnd, who.name.replace(" ", "_")]
	var snap := ArenaWatch.snapshot(cs, "Fight %d, round %d: %s's %s goes off: its aim" % [wave, rnd, who.name, spell])
	snap["aim"] = spell
	# the figures the aim can light (its list: range and sight), as the snapshot's n (party first, then the foes)
	var order := []
	for i in cs._combatants.size():
		if int(cs._combatants[i].team) == 0:
			order.append(i)
	for i in cs._combatants.size():
		if int(cs._combatants[i].team) != 0:
			order.append(i)
	var aimable := []
	for j in cs._aim_list:
		aimable.append(order.find(j) + 1)
	snap["aimable"] = aimable
	var f := FileAccess.open(base + ".json", FileAccess.WRITE)
	if f == null:
		return ""
	f.store_string(JSON.stringify(snap))
	f.close()
	print("   PLANFIGHT ask %s.json (the aim)" % base)
	var t_end := Time.get_ticks_msec() + int(float(plan.ask_wait) * 1000.0)
	while not FileAccess.file_exists(base + ".orders") and Time.get_ticks_msec() < t_end:
		await SafeWait.frame(main)
	if not FileAccess.file_exists(base + ".orders"):
		return ""
	for line in FileAccess.get_file_as_string(base + ".orders").split("\n"):
		var w := line.strip_edges().split(" ", false)
		if w.size() >= 4 and not line.strip_edges().begins_with("#") and w[2].to_lower() == "aim":
			print("   PLANFIGHT ask (the aim): %s" % line.strip_edges())
			return "none" if w[3].to_lower() == "none" else w[3]
	return ""


## `continue ask` with `ask` (Combat Chat 86): CONTINUE BATTLE? (no foe standing) asked of the orders' writer: the field as
## <dir>/c<wave>_r<round>.json, then <same>.orders: a line `continue yes` or `continue no` (none, or no file: NO).
static func _ask_continue(main: Node, plan: Dictionary, cs, wave: int) -> bool:
	var rnd: int = cs._combat.round_no
	var base := "%s/c%02d_r%02d" % [plan.ask, wave, rnd]
	if FileAccess.file_exists(base + ".orders"):
		base += "_%d" % Time.get_ticks_msec()
	var f := FileAccess.open(base + ".json", FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(ArenaWatch.snapshot(cs, "Fight %d, round %d: CONTINUE BATTLE?" % [wave, rnd])))
	f.close()
	print("   PLANFIGHT ask %s.json (CONTINUE BATTLE?)" % base)
	var t_end := Time.get_ticks_msec() + int(float(plan.ask_wait) * 1000.0)
	while not FileAccess.file_exists(base + ".orders") and Time.get_ticks_msec() < t_end:
		await SafeWait.frame(main)
	if not FileAccess.file_exists(base + ".orders"):
		return false
	for line in FileAccess.get_file_as_string(base + ".orders").split("\n"):
		var w := line.strip_edges().to_lower().split(" ", false)
		if w.size() >= 2 and w[0] == "continue":
			return w[1] == "yes"
	return false


## An area spell (the one being aimed) at `cell` would take one of ours not dead (ours' own area, combat_spells.gd).
## Stinking Cloud's are the four cloud cells (preview_cells: the cells _lay_cloud tries, as the original's handler),
## not its radius: Combat Chat 86's guard turned away clouds whose radius but not cloud held one of ours.
static func _area_hits_ours(cs, cell: Vector2i) -> bool:
	var ms = cs._combat.magic
	if ms == null or cs._aim_for == "attack" or ms.aim_kind(cs._spell_id) != "area":
		return false
	var area: Array = ms.preview_cells(cs._combat.active, cs._spell_id, cell)
	for c in cs._combatants:
		if c.team != 0 or c.who.status == PartyMember.STATUS_DEAD:
			continue
		# Curse's Cloudkill leaves a figure of level 7 and up untouched (Combat Chat 102): no harm to ask it on them.
		if cs._spell_id == 91 and SpellTable.named_count() > 56 and c.who.raw.size() > 0x73 and c.who.raw[0x73] >= 7:
			continue
		for p in cs._combat.cells(c):
			if p in area:
				return true
	return false


## The next key of a move entry in the MOVE loop: [key, why]. A direction list steps once a direction; "move to"
## steps toward its square. Enter (keeping the walk) when done, blocked or out of movement.
static func _move_key(cs, mv: Dictionary) -> Array:
	if mv.is_empty():
		return ["Enter", "MOVE with no move entry: Enter"]
	var e: Dictionary = mv.e
	var i: int = cs._combat.active
	var c: Dictionary = cs._combatants[i]
	mv.n += 1
	var dir := -1
	if e.has("to"):
		var d: Vector2i = e.to - c.cell
		if d == Vector2i.ZERO or mv.n > 40:
			return ["Enter", "MOVE at %s: Enter" % str(c.cell)]
		var s := Vector2i(signi(d.x), signi(d.y))
		var s0: int = Combat.DIRS.find(s)
		var dist := maxi(absi(d.x), absi(d.y))
		for o in [0, 1, -1]:
			var di := posmod(s0 + o, 8)
			var to: Vector2i = c.cell + Combat.DIRS[di]
			var nd := maxi(absi(e.to.x - to.x), absi(e.to.y - to.y))
			if o != 0 and nd >= dist:
				continue
			if not _can_step(cs, i, to, di):
				continue
			dir = di
			break
		if mv.get("path", false) and dist <= 1 and not cs._combat.fits(i, e.to)[0]:
			return ["Enter", "MOVE beside %s at %s: Enter" % [str(e.to), str(c.cell)]]
		if mv.get("path", false) and c.moves >= 2:
			dir = _path_dir(cs, i, e.to)     # on a detour: keep to it (the straight step would walk back)
		elif dir < 0 and c.moves >= 2:
			# No straight step closer (Combat Chat 86: the throne room's diagonal walls held DURGIN at 14,1 for 25 rounds
			# with a wild boar at 2,1 round them): the first step of the shortest walk there
			dir = _path_dir(cs, i, e.to)
			mv.path = dir >= 0
		if dir >= 0 and not _can_step(cs, i, c.cell + Combat.DIRS[dir], dir):
			dir = -1     # the detour's step costs more movement than is left
		if dir < 0:
			return ["Enter", "MOVE toward %s: no step from %s (moves %d): Enter" % [str(e.to), str(c.cell), c.moves]]
	else:
		if mv.n > e.steps.size():
			return ["Enter", "MOVE done at %s: Enter" % str(c.cell)]
		dir = e.steps[mv.n - 1]
		if not _can_step(cs, i, c.cell + Combat.DIRS[dir], dir):
			return ["Enter", "MOVE %s from %s can't be taken (%s): Enter" % [_DIR_NAMES[dir], str(c.cell), _why_not(cs, i, c.cell + Combat.DIRS[dir], dir)]]
	return [_DIR_KEYS[dir], "MOVE %s from %s" % [_DIR_NAMES[dir], str(c.cell)]]


## The first direction of the shortest 8-way walk from figure i's square to `goal` (or beside it when a figure stands
## there) over squares it fits on, or -1 (a breadth-first search over the field).
static func _path_dir(cs, i: int, goal: Vector2i) -> int:
	var c: Dictionary = cs._combatants[i]
	var start: Vector2i = c.cell
	var f = cs._combat.field
	var first := {start: -1}
	var q: Array[Vector2i] = [start]
	var k := 0
	while k < q.size() and k < 4000:
		var p: Vector2i = q[k]
		k += 1
		if p != start and (p == goal or maxi(absi(p.x - goal.x), absi(p.y - goal.y)) <= 1 and not cs._combat.fits(i, goal)[0]):
			return int(first[p])
		for di in 8:
			var n: Vector2i = p + Combat.DIRS[di]
			if first.has(n):
				continue
			var ok := true
			for pp in Combat.cells_at(n, int(c.get("fp", 1))):
				if f == null or not f.in_bounds(pp.x, pp.y):
					ok = false
			if not ok:
				continue
			var fit: Array = cs._combat.fits(i, n)
			if not (fit[0] and fit[1] < 0):
				continue
			first[n] = di if p == start else first[p]
			q.append(n)
	return -1


## A step the MOVE loop would take as a walk: on the field, free and walkable, and the movement for it left.
static func _can_step(cs, i: int, to: Vector2i, dir: int) -> bool:
	var c: Dictionary = cs._combatants[i]
	if c.moves < (3 if dir % 2 == 1 else 2):
		return false
	var f = cs._combat.field
	if f != null:
		for p in Combat.cells_at(to, int(c.get("fp", 1))):
			if not f.in_bounds(p.x, p.y):
				return false
	var fit: Array = cs._combat.fits(i, to)
	return fit[0] and fit[1] < 0


static func _why_not(cs, i: int, to: Vector2i, dir: int) -> String:
	var c: Dictionary = cs._combatants[i]
	if c.moves < (3 if dir % 2 == 1 else 2):
		return "movement %d" % c.moves
	var fit: Array = cs._combat.fits(i, to)
	if fit[1] >= 0:
		return "%s there" % cs._combatants[fit[1]].who.name
	if not fit[0]:
		return "ground %d" % cs._combat.field.tile(to.x, to.y)
	return "off the field"
