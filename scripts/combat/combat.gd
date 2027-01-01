class_name Combat
extends RefCounted
## The rules of a fight, apart from the screen: turn order, movement, melee and the end.
##
## As the original does it (rules as documented by Pilgrim's reconstruction; checked against
## the original in the test lab as each part lands):
## - Each round every combatant rolls initiative: d6 + DEX reaction adjustment, at least 1;
##   a surprised side gets -6 (0 or less: no action that round). Highest acts first, ties
##   broken at random.
## - Moves and attacks are set for everyone when the round starts. Movement points are
##   half-moves: twice MOVE. A step costs 2, a diagonal step 3; walls and other figures block.
##   Attacks per round come from the half-attack count (3 = 1 and 2 on alternate rounds).
## - Moving into an enemy attacks it with all the attacks left (until it falls). To hit:
##   d20 >= THAC0 - target AC; a natural 1 always misses, a natural 20 always hits. Damage:
##   weapon (or natural) dice + bonuses, at least 0. Attacking ends the combatant's movement.
## - Facing: everyone faces one of eight directions. An attacker turns to its target; the
##   target turns to face the attacker unless it has already been attacked twice this round.
##   A combatant hit from directly behind after being attacked from several sides that
##   round (more than 4 eighth-turns of attacks in all) is attacked "from behind".
## - Free attacks: stepping away from an adjacent enemy (to a cell no longer next to it)
##   gives that enemy an attack from behind, against the rear AC (no shield or DEX, 2
##   worse). It uses all the attacks it has left this round, or one if it has none, so it
##   happens even after the enemy has attacked. It is skipped only if that enemy has
##   already taken its turn, has been attacked this round, and the mover is behind it (the
##   three cells at its back). A mover who falls stops where it is. (Checked in the lab:
##   an orc's free attack on Bakshi stepping away, "(FROM BEHIND)", after it had attacked
##   him that round.)
## - Guarding: a combatant on guard attacks the first enemy that steps next to it, once,
##   with the attacks it saved; guarding ends at its next turn.
## - Going down (party and monsters alike): damage that leaves exactly 0 HP knocks the
##   target out (UNCONSCIOUS, "GOES DOWN"); damage past 0 by 1-9 leaves it DYING ("GOES
##   DOWN AND IS DYING"), bleeding that many points; more than 9 past 0 kills it ("IS
##   KILLED"). HP shows 0 for anyone down. Each new round a dying combatant bleeds one
##   point more and dies past 9; while a party member is dying the round opens with
##   "YOUR TEAMMATE IS DYING". (The lab saw all four messages in the original.)
## - Bandage: a party member can spend its turn bandaging the first dying party member
##   (anywhere on the field), who becomes UNCONSCIOUS and stops bleeding ("IS BANDAGED").
##   (The original's QUICK doesn't bandage; the lab bot does, as a player.) The original offers it under
##   DONE: GUARD DELAY QUIT BANDAGE SPEED EXIT (GUARD only with a melee weapon).
## - The fight ends when one side has nobody standing. (QoL: when the last enemy falls the
##   battle ends at once; the original asks "Continue Battle?".)
## Every die roll goes through roll(), which uses a seedable generator and logs the roll, so
## a fight can be replayed and compared rule by rule.
##
## Morale, fleeing, surrender and surprise: see the sections below and start_round().
## Large creatures fill more than one cell (see "Size" below). Spells and their effects:
## CombatSpells (helpless figures lose their turns; attacks on them slay).

signal message(text: String)
## P205: a free attack on a mover begins (`done` false) or is over (true): the screen shows the attacker's panel and pose
## for its lines, then the mover's again (both rebuilds' free attack, see combat_screen _panel_for). Display only.
signal free_blow(by: int, mover: int, done: bool)
## Silver Blades' gaze: its picture flown from figure `from` to `to`, `ms` the wait after each step (the rebuild's
## CombatAnimateMovingIcon with icon 18, which its start-up loads from COMSPR block 5: the spell's spark picture; Combat
## Chat 175). Display only.
signal flown(from: int, to: int, ms: int)

## Champions' reserve (record status 9, game.json "reserve_status"): off the field until gated in (SIR LEBAUM's 76;
## _lebaum_gates). -1 in the other games.
static func reserve_status() -> int:
	return int(GameData.game().get("reserve_status", -1))


const DIRS := [Vector2i(0, -1), Vector2i(1, -1), Vector2i(1, 0), Vector2i(1, 1),
	Vector2i(0, 1), Vector2i(-1, 1), Vector2i(-1, 0), Vector2i(-1, -1)]

var field: Battlefield
var combatants: Array = []     # dictionaries from CombatScreen: who, team, cell, icon, dir, ...
var rng := RandomNumberGenerator.new()
var roll_log := PackedStringArray()
var round_no := 0
var order: Array[int] = []
var active := -1
var surprised_team := -1
var surprise_flags := 0      # the script's ambush flag: bit 1 the party, bit 2 the monsters
var morale_base := 99        # the encounter's morale (0x6DC6)
# A script's modifiers for the next fight (ECL 0x6E70 monsters' to-hit, 0x6E71 the party's
# to-hit, 0x6E72 the party's movement; signed bytes, zeroed after every COMBAT). The kobold
# caves' traps write +2 / -2 / -4 (8:13: "A NET ENTANGLES YOU"), the lizard men's swamp -4.
# GAME.OVR: the to-hit roll 0x2BBF2 (d20 + 0x6E71 for a party figure, 0x6E70 for a monster,
# a natural 20 always hits), each round's movement 0x1291E.
## A Stinking Cloud just laid, not yet shown (CombatSpells._lay_cloud): {aim, cells, under}; the paced screen draws the
## old ground there until the caster's CREATES A NOXIOUS CLOUD line is up (Combat Chat 65, GAME.OVR 0x28EDC).
var cloud_shows: Array = []
var monster_hit_mod := 0
var party_hit_mod := 0
var party_move_mod := 0
var flee_dir := 0            # where the monsters run: the party's facing on the grid
var enemy_health := 100      # the monsters' remaining HP, percent in fives
## Curse's morale value (Talonius' Curse gdvars.pas combatMorale, read only): one for the fight, left by the last morale
## test that got as far as setting it, and read by the step roll (_step_morale). A turned figure's test stops before
## setting it, so its step roll reads the last figure's (Combat Chat 117, DOSBox tr117c, Yulash's troops, seed 33333333,
## draws 791-792: DURGIN, forced to flee, rolled 28 at OVR:0C4BA and stepped (the Random(2) at 0C543 after it); ours
## read his own 0 and he guarded).
var combat_morale := 0
var types: ItemTypes = null  # for re-readying weapons (missiles, the computer's choices)
var dropped: Array[GameItem] = []   # thrown weapons left on the field (found after a win)
var drained := {}                    # QoL (DRAIN REMINDER): a party member -> the levels this fight drained
var magic_on := false                # Alt-M: the party's QUICK members cast (the original's DS:0x6E30)
## Lab (Combat Chat 25): `magicat=<draw>` turns MAGIC ON at the first computer turn opening at or
## after that draw: a replay's Alt-M lands in the original when its harness's key arrives, a real-time
## matter (p18b7: read after CEDRIC's weighing at draw 989, not at the turn it was sent).
## Combat Chat 26: a queue, in draw order, so a replay can send every fight's key before the fights
## (ours plays in real time: a key sent at the Alt-M's place could reach ours after its draw, p19d1).
static var magic_at_draws: Array[int] = []
## Lab (`controlat=<draw>`): the replay's Space (the party's QUICK members handed back), read at the first computer
## turn's opening poll from that draw on, as magic_at_draws (Combat Chat 52, Player 48's p45i5).
static var control_at_draws: Array[int] = []
## Space pressed while the computer runs a turn: read at the next computer turn's opening (GAME.OVR 0xBB81).
var control_pending := false
## Keys typed before the fight's first menu (A BATTLE BEGINS..., main's hand-off), in order: a player's menu takes them
## one at a time (CombatScreen._feed_typed) and each computer-run turn's opening poll reads one and drops it unless it
## is Space or Alt-M (GAME.OVR 0xBB81) (main chat 127, DOSBox at speed 4, check 84's goblins: "q d" QUICK, the d gone;
## "q Down" and "Down q" both QUICK; "d q" DONE's menu, then QUIT: DARKSTAR's menu).
var key_queue: Array = []
## Keys typed in the fight while no menu waits (a computer-run turn, a fight line, a note; CombatScreen adds them):
## they wait as in the BIOS buffer, and the next read takes them all as one (START.EXE 0x899:0x59's drain: the last
## byte; Combat Chat 59): a computer turn's poll (poll_keys) or a player's menu (CombatScreen._feed_typed).
var typed := KeyBurst.new()
## The poll's Alt-M (or 2) line: "MAGIC ON" / "MAGIC OFF" (the original's 0xBA:0x1693 note, from 0xBBD7 / 0xBBED).
signal magic_note(text: String)
## P202 (QoL, main chat 261): a line for the message log only, never drawn (the original prints no save): each saving
## throw made or failed, "FAELAR SAVES VS SPELL" / "FAELAR FAILS TO SAVE VS BREATH" (main.gd _log_fight_lines).
signal log_note(text: String)
## The save kinds' words for log_note (the record's five saves, 0-4).
const SAVE_WORDS := ["POISON", "PETRIFICATION", "WAND", "BREATH", "SPELL"]
## The computer's choice readied an item on figure i (the screen draws the turn's panel again; Combat Chat 65).
signal weapon_readied(i: int)
## Whose line a message is, for the screen's sparkles (Combat Chat 52, Jeremy's troll and cloud): the figure an effect
## is being added to (>= 0; the original shows the sparkles from its add-effect routine, START.EXE 0x2B8B from GAME.OVR
## 0x2C617, on that figure while its line is up), -2 inside a spell's resolution with the figure not known (the screen
## pairs by name there), -1 outside a spell (no sparkles).
var fx_subject := -1
## fx_subject for a damage-routine line outside a spell: ROUTINE_SUBJECT - <figure> (the screen's burst on it).
const ROUTINE_SUBJECT := -10
var handed_back := -1      # a member whose computer turn Space ended: next_turn gives it back for the menu
var side_empty_seen := false   # Pools: a side found empty mid-round once this fight (next_turn)
var paid: Array = []       # the party members a won fight's experience goes to (finish(): still in the fight)
## The anti-magic shell (ECL 0x49E5 above 0, the ruined castle's): in a fight the original hides CAST on the menu
## (GAME.OVR 0x9F59) and USE in the item list (0x21FD6), and computer-run figures use no items (0xAFF6); their
## spells (0xB105) are not stopped.
var anti_magic := false
var magic: CombatSpells = null      # spells and their effects (when the spell table is loaded)


func _init(battlefield: Battlefield, people: Array, seed_value: int = 0) -> void:
	field = battlefield
	combatants = people
	if seed_value != 0:
		rng.seed = seed_value
	else:
		rng.randomize()
	# SETTINGS: CONTROL NPCS (P243), read before the figures are set up; headless runs (the bot, the lab, the
	# differential checks) and the lab dice keep the original's rule unless the lab asks with --npc-control.
	npc_control = (npc_control_on() and DisplayServer.get_name() != "headless" and not TpDice.on) \
			or "--npc-control" in OS.get_cmdline_user_args()
	for c in combatants:
		_setup_figure(c)
	_setup_free_miss()


## A figure's fight state as the fight starts (also a body claimed later: claim_aside_body).
func _setup_figure(c: Dictionary, body := false) -> void:
	c["down"] = false
	if not body:
		(c.who as PartyMember).refresh_load_word()     # the fight's setup (GAME.OVR 0xD8DA): the cached load
	# The computer runs monsters, NPCs (0x6BB8 128+) and members a script set to 0x80 (an NPC is the player's with
	# SETTINGS: CONTROL NPCS: led_npc).
	c["led"] = not body and led_npc(c)
	if not body and GameData.game().get("quick_cleared_at_fight", false):
		# Pools (game.json quick_cleared_at_fight; Combat 276, seen: GARRET left on QUICK by Kuto's gate fight had his own
		# menu in the sewer invaders' fight, record +0x1F0 back to 0; Talonius' Pools cbtacts.pas UseLeadership, read
		# only): each fight's start sets a party figure's quick byte from its NPC flag alone, so QUICK never carries over.
		set_record_quick(c.who, false)
	c["quick"] = c.team == 1 or (c.who.npc >= 128 and not c.led) or c.who.script_team == 0x80 or record_quick(c.who)
	c["moves"] = 0
	c["attacks"] = 0
	c["acted"] = false
	c["received"] = 0     # attacks received since its own turn (or last step)
	c["second"] = 0       # of this round's attacks, how many are the second kind (used first)
	c["ctr"] = 0          # the round's attack counters as the original keeps them (record +0x113 and +0x114:
	c["ctr2"] = 0         # all, and the second kind): spent only by blows, not by a turn's end (see free_attacks)
	c["guarding"] = false # guarding until its next turn
	c["bleeding"] = 0     # points past 0 while dying
	c["target"] = -1
	c["pattern"] = 0      # the computer's movement pattern (see below)
	c["turned"] = 0       # eighth-turns of those attacks, as the original counts them
	c["fp"] = foot_size(c.who)
	c["last_kind"] = 0    # damage type of the last blow taken (SpecialAffects.FIRE...)
	c["regen_in"] = 0     # rounds until a troll starts regenerating (0x65)
	c["revive_in"] = 0    # rounds until a downed troll gets up (0x64)
	c["dies_in"] = 0      # rounds until a wild boar falls dead (0x63)
	c["first_miss"] = false   # Tyranthraxus's one free miss used (0x59)
	if not body and (c.who as PartyMember).is_monster and (c.who as PartyMember).status == reserve_status():
		# Champions' reserve (record status 9; only MON3CHA 58's GHAST, SIR LEBAUM's): placed, then off the field from the
		# setup (GAME.OVR 0xFD14: record 0x189 0, icon size 0) until his 76 gates it in (_lebaum_gates). With 0x189 0 the
		# sides' recount (0x38C30, each round's end 0xB979) leaves it out, so it never keeps the fight going: here down
		# and gone, never drawn, aimed at or given a turn.
		c["down"] = true
		c["fled"] = true
		c["reserve"] = true


## Death Knights' leadership (game.json "leadership"; Combat Chat 211: DKK's GAME.OVR 0x237DE, the first call of the
## fight routine 0x8BF5, before the field is set up). First every figure's quick byte as the fight starts: a hostile
## one's set, a friendly one's set only for a computer-run record (npc 128+, engine 0x84), so a member left on QUICK
## is the player's again. Then each leader in the figure list (friendly, not computer-run, status OKAY, a knight's
## level above 0 in the game's record) tries each follower (friendly, computer-run, still quick, status OKAY, INT over
## 3) in list order: led when the order's chance (by the record's knighthood byte: 1 20, 2 40, 3 80; the original
## leaves another value unset) + 5 per CHA point over 13 beats 1d100 (0x23734); a led follower is no longer quick,
## so the player runs it. Returns [leader, follower] of the first lead (the only one the original names), or [].
## Pools of Darkness the same (Talonius' Pools cbtacts.pas UseLeadership, read only): the leader a paladin, the chance by
## the paladin level itself (1 20, 2 40, 3 and up 80: game.json leadership chance_clamp), no page (page false).
## An NPC the player runs by SETTINGS' CONTROL NPCS (led) stays the player's.
func leadership(rule: Dictionary) -> Array:
	var order_at := String(rule.get("order", "0x22")).hex_to_int()
	var level_at := String(rule.get("knight_level", "0x4C")).hex_to_int()
	var chances: Array = rule.get("chance", [0, 20, 40, 80])
	for c in combatants:
		var m: PartyMember = c.who
		c["quick"] = c.team != 0 or (m.raw.size() > 0x84 and m.raw[0x84] >= 128 and not c.get("led", false))
		set_record_quick(m, false)
	var first := []
	for l in combatants:
		var lm: PartyMember = l.who
		var g: PackedByteArray = lm.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray())
		if l.team != 0 or l.quick or lm.status != 0 or g.size() <= maxi(order_at, level_at) \
				or (g[level_at] ^ 0x80) - 0x80 <= 0:
			continue
		var order: int = g[order_at]
		var chance: int = int(chances[order]) if order < chances.size() else 0
		if order >= chances.size() and bool(rule.get("chance_clamp", false)):
			chance = int(chances[-1])
		if lm.stats.size() > 5 and lm.stats[5] > 13:
			chance += (lm.stats[5] - 13) * 5
		for f in combatants:
			var fm: PartyMember = f.who
			if f.team != 0 or not f.quick or fm.raw.size() <= 0x84 or fm.raw[0x84] < 128 or fm.status != 0 \
					or fm.stats.size() < 2 or fm.stats[1] <= 3:
				continue
			if chance > roll(1, 100, "leadership"):
				if first.is_empty():
					first = [lm.name, fm.name]
				f.quick = false
	return first


func roll(count: int, size: int, why: String) -> int:
	var total := 0
	for i in count:
		total += (TpDice.random(size, why) + 1) if TpDice.on else rng.randi_range(1, size)
	roll_log.append("%s: %dd%d = %d" % [why, count, size, total])
	return total


# --- Rounds and turns -------------------------------------------------------------------

func standing(team: int) -> int:
	var n := 0
	for c in combatants:
		if c.team == team and not c.down:
			n += 1
	return n


## 0 = fight on, 1 = the party won, 2 = the party lost, 3 = the party ran away (no one
## left standing, but some got off the field).
func outcome() -> int:
	# Every enemy dead or gone: the fight ends at once (QoL, decided 2026-11-10). With some
	# only down (dying, unconscious) the original plays out the round and then asks
	# CONTINUE BATTLE (next_turn; checked roll for roll in the lab, 2026-11-14); NO wins.
	if time_up:
		# The limit reached (postcbt.pas DetermineCombatResults): won when a party member stands okay or animated (no
		# foe need be down: Player 120's p120e0 scored it won with him 100/100); else lost, or fled if one got away.
		for c in combatants:
			var w: PartyMember = c.who
			if c.team == 0 and not w.is_monster and not c.get("fled", false) \
					and w.status in [PartyMember.STATUS_OKAY, PartyMember.STATUS_ANIMATED]:
				return 1
		for c in combatants:
			if c.team == 0 and c.get("fled", false):
				return 3
		return 2
	if standing(1) == 0 and (decided or (enemies_all_gone() and not lab_play_out())):
		# After the fight (GAME.OVR 0x5AD8) the party lives on only if a player character (record +0x84 under 0x80:
		# no NPC, no charmed member) stands on its side (status okay, animated or running); else THE MONSTERS
		# REJOICE (the spell matrix, chs1, Combat Chat 45: BAKSHI alone, charmed by his own spell, won the fight
		# and the party was destroyed).
		for c in combatants:
			var w: PartyMember = c.who
			if c.team == 0 and not c.down and not c.get("fled", false) and not w.is_monster and w.npc < 128 \
					and w.status in [PartyMember.STATUS_OKAY, PartyMember.STATUS_ANIMATED, PartyMember.STATUS_RUNNING]:
				return 1
		return 2
	if standing(0) == 0:
		# With the whole party down the original also plays out the round before the fight is
		# lost (lab, Combat Chat 2: 7:23, the party held by Yarash's wand, the last one slain,
		# then the round's remaining turns and picks, 29 draws); and so when the last one got away
		# (Combat Chat 41, DOSBox: 8:27's kobolds, ARN alone off the field's edge with FLEE: YES: the
		# eighteen kobolds left in the round took their turns, 531 draws, then THE PARTY HAS FLED).
		if not order.is_empty():
			return 0
		for c in combatants:
			if c.team == 0 and c.get("fled", false):
				return 3
		var up := charmed_members_up()
		if not up.is_empty():
			for c in combatants:
				if up.has(c.who):
					c["charm_fled"] = true     # main.gd's fled path keeps them
			return 3
		return 2
	return 0


## Champions (game.json charmed_count_as_fled): the party's members charmed onto the foes' side and still up when
## nobody is up on the party's: the fight then ends as fled (THE PARTY HAS FLED., 0 experience), they stay in the party
## uncharmed and the rest are left (fled_removes_fallen). DOSBox combat267 c2o3 (C2's fighters on AUTO: SIR LOIN and
## AXEL charmed, the four others down) and c2p1 (AXEL charmed, the others poked to 1 HP): THE PARTY HAS FLED., the
## roster AXEL GREASE alone, STATUS: OKAY, his effect list empty. Other games: empty (the party destroyed, combat.gd above).
func charmed_members_up() -> Array:
	var out := []
	if not GameData.game().get("charmed_count_as_fled", false):
		return out
	for c in combatants:
		var w: PartyMember = c.who
		if c.team != 0 and not c.down and not w.is_monster and w.has_affect(CombatSpells.EFFECT_CHARM):
			out.append(w)
	return out


## The field log (Guide 11's request, Jeremy approved 2026-11-21 19:20; Combat Chat 42): in play (not a lab --keys
## or --play run, unless GBR_FIELDLOG is set) each turn's start writes the field to the game's log, one line a figure
## (cell, HP, status, effects), and combat_screen.gd writes the menu choice made; nothing on screen. So a tester's
## log carries every turn and no replay is needed.
static var _field_log := -1


static func field_log() -> bool:
	if _field_log < 0:
		_field_log = 1
		if not OS.has_environment("GBR_FIELDLOG"):
			for a in OS.get_cmdline_user_args():
				if a.begins_with("--keys=") or a.begins_with("--play="):
					_field_log = 0
	return _field_log == 1


func _write_field(turn: int) -> void:
	print("FIELD R%d turn %s" % [round_no, (combatants[turn].who as PartyMember).name])
	for k in combatants.size():
		var f: Dictionary = combatants[k]
		var fm := f.who as PartyMember
		var fx := PackedStringArray()
		for a in fm.affects:
			fx.append("%02x:%d" % [int(a.get("effect", 0)), int(a.get("minutes", 0))])
		print("FIELD  %d %s team %d cell %d,%d hp %d st %d%s%s fx %s" % [k, fm.name, int(f.team), f.cell.x, f.cell.y,
			fm.hp, fm.status, " down" if f.down else "", " fled" if f.get("fled", false) else "", " ".join(fx)])


## Lab (the fxlog key): print every figure's effects at each round's start.
static var lab_print_effects := false
## Lab (the fxwatch key, Combat Chat 42, the spell matrix): print a figure's status, HP and effects whenever they
## changed, looked at each turn's start and each round's start (as the lab's trace.py FXWATCH=1 in the original).
static var lab_watch_effects := false
var _fx_seen := {}


func _lab_fx_watch(where: String) -> void:
	for k in combatants.size():
		var m := combatants[k].who as PartyMember
		var fx := PackedStringArray()
		for a in m.affects:
			fx.append("%02x:%d/%d" % [int(a.get("effect", 0)), int(a.get("minutes", 0)), int(a.get("value", 0))])
		var sig := "st%d hp%d fx %s" % [m.status, m.hp, " ".join(fx) if fx.size() else "-"]
		if _fx_seen.get(k, "") != sig:
			_fx_seen[k] = sig
			# Into the draw log (printed by tplog), after the draw it follows, as trace.py's FX lines.
			TpDice.log.append("FX after %d R%d %s %d %s %s" % [TpDice.calls, round_no, where, k, m.name, sig])


## The fight was ended by NO at CONTINUE BATTLE.
var decided := false


## Lab (Combat Chat 25): with GBR_PLAYOUT=1 in the environment a fight whose enemies are all dead or
## gone plays out its round and asks CONTINUE BATTLE, as the original does, instead of ending at once
## (the QoL rule above): segment replays of the original's runs go on past such fights.
## Combat Chat 142: the `playout` key sets it from a check's own keys (diffcheck runs no environment of its own): a check
## that goes on past a fight whose last foe died mid-round (Dagger Falls' manor, chk_md: the original's otyugh killed
## by GARRET, then TOMAS, FAELAR, DURGIN and NESSA still had their turns, 42 initiative d100s, before CONTINUE BATTLE).
static var lab_playout_key := false
static func lab_play_out() -> bool:
	return lab_playout_key or OS.has_environment("GBR_PLAYOUT")


## No enemy left on the field alive: each is dead or got away.
func enemies_all_gone() -> bool:
	for c in combatants:
		if c.team == 1 and not (c.get("fled", false) or (c.who as PartyMember).status == PartyMember.STATUS_DEAD):
			return false
		# A troll down with its rounds still running gets up again (0x64's 3d6 rounds): not gone, so the QoL
		# end at once doesn't apply (Combat Chat 34, the spell lab's Hold Person on 2:20's trolls: the original
		# fought on and the trolls rose; ours ended the fight with THE PARTY WINS).
		if c.team == 1 and not c.get("fled", false) and int(c.get("revive_in", 0)) > 0:
			return false
	return true


## The original's end of round (GAME.OVR 0xA087): the effects' clocks (0x241A1), then each
## figure's bleeding, before the enemies are counted for CONTINUE BATTLE (0xA139). Once a round.
## (Combat Chat 10, Player 8's 2:20 0,14 seed 2468ace1: a troll whose 3d6 rounds ran out stood
## up at that round's end and the fight went on, where ours asked CONTINUE BATTLE first.)
func _end_round() -> void:
	if round_no <= 0 or ended_round == round_no:
		return
	ended_round = round_no
	_bleed()
	if magic:
		magic.tick()
	_power_timers()
	# Then the round counter (DS:0x6DE3), the enemies' health (0x15074) and, for each figure,
	# affect category 0x13: a troll's regeneration (0x62, 0x1135B), so after the count.
	# (Combat Chat 29: ours regenerated at the next round's start; the troll fight seed 98e616ec,
	# the original's troll 21 HP at draw 2972 where ours' had 24.)
	_count_enemy_health()
	_regenerate()
	# Spiritual Hammer's handler runs in the same pass, after the troll's (both games: Talonius' Pool v1.3 and Curse
	# fxengine.pas, the round-end condition, read only): a figure still under the effect whose hammer is gone (thrown and
	# lost) gets a new one, and its record is worked out again. Seen: DOSBox ma152a (3.18's cultists, seed 22222222): the
	# cultist at (29,14) threw its hammer at TOMAS, 2 squares off, at draw 2322 (NESSA, the one beside it, still 66 of 66
	# in the hold before draw 2390); next round, draw 2749, it picked from 4 in hammer reach (ours from 2 with its flail)
	# and rolled a d4 for damage at 2751 (Combat Chat 152).
	for f in combatants:
		if (f.who as PartyMember).has_affect(SpellCaster.SPIRITUAL_HAMMER) and SpellCaster._hammer_on(f.who):
			message.emit("%s GAINS AN ITEM" % f.who.name)   # the remade hammer, said as at the cast (Combat 220)
	# A charm's handler runs at each round's end too (Curse: Talonius' Curse effhndlr.pas EffCharm, read only, every
	# call but the removal sets the fight's one morale value to 100), so a charmed figure on the field leaves 100 for
	# the next step roll (_step_morale; Pool has no step roll, so this reads nowhere there). Combat Chat 118.
	for f in combatants:
		if f.who.has_affect(CombatSpells.EFFECT_CHARM):    # every figure in the list, down or not
			combat_morale = 100
			break
	if magic:
		# Each figure in a Stinking Cloud saves (GAME.OVR 0xA0CE, after category 0x13). Curse (game.json curse_stink):
		# none, its EndOfRound runs ConsiderTerrainEffects with flag 0, which skips the stinking cloud (Talonius' Curse
		# combat.pas, fxengine.pas, read only; Combat Chat 102-103); the Cloudkill below still runs.
		if not GameData.game().get("curse_stink", false):
			magic.cloud_round()
		magic.killcloud_round()  # Curse's Cloudkill (EndOfRound: every figure)
		magic.barrier_round()    # Pools' Blade Barrier (EndOfRound, CountDownAreaEffects first)
	acid_round()     # Champions' kapaks' pools (0x34D6E in the round's end pass, after the cloud's part)
	# Curse's end test (combat.pas EndOfRound, after the round's effects): the counter (the rounds played) at the limit.
	if _no_blow_rounds() > 0 and round_no >= blow_limit:
		time_up = true


## Curse's no-blow limit in rounds (0: none, Pool).
func _no_blow_rounds() -> int:
	return int(GameData.game().get("no_blow_rounds", 0))


## An attack made (MakeAttack, melee or missile, hit or miss): the limit moves to the counter + 15. The original's
## counter is the rounds already ended (0 in round 1).
func _blow_made() -> void:
	if _no_blow_rounds() > 0:
		blow_limit = round_no - 1 + _no_blow_rounds()


func start_round() -> void:
	if round_no > 0:
		_end_round()
		if time_up:
			return
	else:
		_battle_start_powers()
		_count_enemy_health()     # the fight's setup (GAME.OVR 0xE550)
	round_no += 1
	if lab_watch_effects:
		_lab_fx_watch("round")
	if lab_print_effects:
		# Lab (fxlog key, Combat Chat 41): every figure's effect records at each round's start.
		for k in combatants.size():
			var f: Dictionary = combatants[k]
			var fx := PackedStringArray()
			for a in (f.who as PartyMember).affects:
				fx.append("%s:%s" % [str(a.get("effect", "?")), str(a.get("minutes", "?"))])
			print("   FX R%d %d %s%s %s" % [round_no, k, (f.who as PartyMember).name, " (down)" if f.down else "",
				" ".join(fx)])
	_round_start_powers()
	var delays := {}
	for c in combatants:
		c["init"] = 0
		# Each round (GAME.OVR 0x127FB, for every figure): a spell still being cast is
		# dropped (not forgotten), and a wounded figure may cast again.
		c["pending"] = {}
		c["no_spells"] = false
		# Silver Blades (game.json cloud_bars_cast; Talonius' Silver Blades cbtacts.pas BeginRound and cbtmap.pas
		# ProbeDirection, read only; P234): a figure with any of its cells in a Stinking Cloud as the round starts casts
		# nothing this round (its CAST is not offered and the computer picks no spell), coughing or not. Pool and Curse
		# allow casting at every round's start.
		if magic and field != null and GameData.game().get("cloud_bars_cast", false):
			for p in cells(c):
				if field.tile(p.x, p.y) == CombatSpells.CLOUD_GROUND:
					c["no_spells"] = true
		# The sides as the round starts (both games' CountTeams, DS:0x6814): a figure that changes sides in the round (a
		# berserk, a charm) is still counted on its old side till the round's end (CombatSpells._enemy_left).
		c["round_team"] = int(c.team)
		c["no_items"] = false      # combat byte +2 (Combat Chat 33: the cough clears it)
		c.erase("kept_attacks")
		c.erase("kept_moves")
	# Curse (game.json "haste_ages_in_fight"): the round's start runs Haste's handler for every creature in the list, the
	# fallen and the dead too, before its enabled test (Talonius' Curse CombatMain and BeginRound, read only): a dead
	# member hasted in camp ages in the fight (DOSBox mb143a, check 1225: ALIAS 7 -> 8; Combat Chat 155).
	if magic and GameData.game().get("haste_ages_in_fight", false):
		for c in combatants:
			if c.down and (c.who as PartyMember).has_affect(CombatSpells.EFFECT_HASTE):
				magic.haste_mark(c.who)
		for m in aside_members:
			if (m as PartyMember).has_affect(CombatSpells.EFFECT_HASTE):
				magic.haste_mark(m)
	for i in combatants.size():
		var c: Dictionary = combatants[i]
		if c.down:
			continue
		var m: PartyMember = c.who
		c.moves = _round_movement(m) * 2
		c.attacks = attacks_for(m)
		c.second = second_for(m)
		c.attacks += c.second
		c.ctr = c.attacks
		c.ctr2 = c.second
		c.acted = false
		c.struck = false           # record +0x108 byte 8 (0x12829), set by the attack (0x13C01)
		if magic:
			magic.adjust_round(c)
		if _stirge_on(i) or _engulfed(i):
			c.moves = 0          # effect 0x3A's handler in the movement routine (see _stirge_on, _engulfed)
		# A held figure still draws its initiative (GAME.OVR 0x1289F tests only record +0x10d,
		# the figure in the fight; lab, Combat Chat 2: Brother Sean paralysed by Yarash's wand
		# in 7:23) and is picked in the turn order (next_turn passes it by).
		var d := roll(1, 6, "initiative %s" % m.name) + m.dex_missile_bonus()
		d = maxi(d, 1)
		if round_no == 1 and (c.team == surprised_team or ((c.team + 1) & surprise_flags) != 0):
			d -= 6
		if d <= 0 or d > 20:
			continue
		c["init"] = d
		delays[i] = d
	order.clear()
	for i in delays.keys():
		order.append(i)
	order.sort_custom(func(a, b): return delays[a] > delays[b])
	# next_turn picks from "init" itself (_pick_next); order only says the round has
	# someone left to act. (The original's rule in all play since 2026-11-14, Jeremy's A1;
	# before, only with the lab dice.)
	message.emit("ROUND %d" % round_no)


## Advances to the next combatant who can act; starts new rounds as needed.
## Returns their index, or -1 if the fight is over.
func next_turn() -> int:
	bozaks_explode()      # Champions: after each turn (GAME.OVR 0xAFA9), a spell's too
	if handed_back >= 0:
		var h := handed_back
		handed_back = -1
		if outcome() == 0 and not combatants[h].down:
			active = h
			return h
	if not side_empty_seen and not order.is_empty() and GameData.game().get("side_empty_ends_round", false) \
			and (standing(0) == 0 or standing(1) == 0):
		# Pools (game.json side_empty_ends_round; Talonius' Pools combat.pas CombatMain, read only): the sides are counted
		# after every action, and the first time one has no figure in play (fallen, dying or gone) the round's other
		# turns are dropped: the round's end runs at once and asks CONTINUE BATTLE (or the fight is lost). Once a fight;
		# after YES the rounds play out. Pool, Curse and Silver play the round out (Pool v1.3 and Silver's CombatMain).
		side_empty_seen = true
		order.clear()
	while outcome() == 0:
		if order.is_empty():
			# The original's end of round (GAME.OVR 0xA163): with no enemy left in the fight
			# (START.EXE 0xBA:0x23DB counts record +0x10D, which falling and getting away clear,
			# running doesn't), it asks "CONTINUE BATTLE:" (answered by continue_battle()). YES
			# plays another round. (Combat Chat 8: ours also asked when every enemy standing was
			# on the run; Tyranthraxus, his morale failed, breathed and fought on.)
			_end_round()
			if time_up:
				break
			if round_no > 0 and asked_round != round_no and standing(1) == 0:
				asked_round = round_no
				if lab_watch_effects:
					_lab_fx_watch("ask")
				return ASK_CONTINUE
			start_round()
			# A round where no one can act (everyone left asleep, held or choking, chat 13:
			# the driders' Sleep and Stinking Cloud) still passes: the effects wear off and the
			# dying bleed, round by round, until someone acts or the fight is decided.
			var idle := 0
			while order.is_empty() and outcome() == 0 and idle < 500:
				idle += 1
				start_round()
			if order.is_empty():
				return -1
		active = _pick_next()
		if active < 0:
			order.clear()          # nobody has initiative left: the round is over
			continue
		var c: Dictionary = combatants[active]
		(c.who as PartyMember).refresh_load_word()     # each figure's turn (0x99FD: 0x9A8A)
		c.erase("speed_ac")      # its record worked out again: Boots of Speed's raised AC off the panel (CombatSpells.armour)
		if lab_watch_effects:
			_lab_fx_watch("turn")
		if c.down:
			continue
		if curse_view():
			# Curse's turn start clears the attacks counted on it before its held test (combat.pas CreatureAction:
			# flankCount, flankSpread, then condition 7), so a held figure's count starts afresh too.
			c.received = 0
			c.turned = 0
		if field_log():
			_write_field(active)
		if lab_print_effects:
			var fx := PackedStringArray()
			for a in (c.who as PartyMember).affects:
				fx.append("%s:%s" % [str(a.get("effect", "?")), str(a.get("minutes", "?"))])
			print("   FX T R%d %d %s %s" % [round_no, active, (c.who as PartyMember).name, " ".join(fx)])
		if magic and (c.who as PartyMember).has_affect(SpecialAffects.CURSE_SNAKES):
			magic.snakes(active)      # Curse's Sticks to Snakes: condition 7, as the holds below (CombatSpells.snakes)
			continue
		if magic and CombatSpells.held(c.who):
			# Its turn comes, but the holding effects' handler (GAME.OVR 0xFF9A: sleep, hold, snake charm,
			# nausea) ends it at once with the turn end 0xBA:0x2637: its guard (combat byte +7) and any spell
			# it was casting (+0, left in memory) are gone (Combat Chat 33, the spell lab's Hold Person on the
			# net trap's kobolds: a kobold held while guarding struck nobody once free; ours kept the guard).
			c.guarding = false
			c.pending = {}
			continue
		if magic and turn_lost(c.who):
			# Pools' lose-turn effect (game.json turn_lost_effects: 27; Talonius' Pools fxengine.pas TURN_START, effhndlr.pas
			# EffClearGuard, read only; Combat 248): the turn ends as it starts (EndActions: no guard, no casting); the
			# figure is not helpless.
			c.guarding = false
			c.pending = {}
			continue
		if curse_view():
			view_turn_start(c)
		if magic:
			magic.silence_turn(active)     # first of the action-start handlers (Silence's aura too)
		if magic and (c.who as PartyMember).has_affect(CombatSpells.EFFECT_COUGH):
			magic.cough(active)      # its turn start's handlers (category 15, GAME.OVR 0x9AA3)
		if (c.who as PartyMember).has_affect(SpecialAffects.CH_OWN + 79):
			_ghast_stench(active)
		if (c.who as PartyMember).has_affect(SpecialAffects.CH_OWN + 48):
			_aurak_immolates(active)
		if (c.who as PartyMember).has_affect(SpecialAffects.CH_OWN + 66):
			_aurak_zaps(active)
		if (c.who as PartyMember).has_affect(SpecialAffects.CH_OWN + 72):
			_lebaum_fear(active)
		if (c.who as PartyMember).has_affect(SpecialAffects.CH_OWN + 76):
			_lebaum_gates(active)
		if magic and (c.get("pending", {}) as Dictionary).is_empty() \
				and (c.who as PartyMember).has_affect(SpecialAffects.CURSE_CONFUSED):
			if magic.confusion_turn(active):     # Curse's condition 21 (CombatSpells.confusion_turn)
				continue
		c.acted = true
		c.received = 0
		c.turned = 0
		c.guarding = false
		c.ai = false
		if c.has("kept_attacks"):
			c.attacks = c.kept_attacks      # back for the turn after BEGINS CASTING (CombatSpells.cast)
			c.erase("kept_attacks")
		if c.has("kept_moves"):
			c.moves = c.kept_moves
			c.erase("kept_moves")
		if magic:
			magic.item_in_use = false      # DS:0x6DBF never outlives an item's use
		if c.get("led", false) and not record_quick(c.who):
			# SETTINGS: CONTROL NPCS keeps an NPC's morale: a turn its morale test fails (or a turn it is made to
			# flee) is the computer's, as without the setting; else the player's. P243b (c) (Jeremy, Lead 18:50): the
			# led NPC takes the test only once hurt (hp below its maximum), so Pool's DIRTEN (morale 0 by record +0x84
			# 0xFF) fights on unhurt instead of surrendering on his first turn; with the setting off the original's rule.
			var hurt := (c.who as PartyMember).hp < (c.who as PartyMember).hp_max
			c.quick = c.get("turned_undead", false) or (hurt and _morale_check(active) != "")
		return active
	active = -1
	if standing(0) == 0 and order.is_empty():
		# The original ends a fight only in its end of round (GAME.OVR 0xA087: the clock 0x8c:0x25, a minute off every
		# figure's effects; the dying's counters; category 0x13; then the end test at 0xA163): a party beaten or fled
		# plays the round out (outcome) and then that round's end runs (Combat Chat 57; main chat 123's duel473: 1:18's
		# duel lost by BAKSHI in round 1, the original's save has his 1-minute disguise (effect 1) gone; ours never ran
		# round 1's end and kept it).
		_end_round()
	elif outcome() == 1:
		# Won with every enemy dead or gone, ended at once (the QoL rule of 2026-11-10): the original plays the round
		# out and its end runs (combat.pas EndOfRound: a minute off every figure's effects, the dying's counters),
		# so that round's end still runs here, unseen (Combat Chat 118, check 801: Yulash's last mound got away, the
		# original's save has FAELAR's effects a minute lower; ours kept them). Run once (ended_round).
		_end_round()
	if lab_watch_effects:
		_lab_fx_watch("end")
	return -1


const ASK_CONTINUE := -2


## The original's choice of who acts next (GAME.OVR 0x9938, read in side chat 2; the rule in
## all play since 2026-11-14, Jeremy's A1): every combatant in the fight, standing or not,
## rolls d100; the highest initiative left acts, a tie going to the higher roll and an equal
## roll to the later one. Nobody with initiative left: -1 (the round is over). The one chosen
## has none left after its turn.
func _pick_next() -> int:
	var best_init := 0
	var best_roll := 0
	var chosen := -1
	for f in _figure_order():
		if f is String:
			roll(1, 100, "who acts next: %s (aside)" % f)
			continue
		var i: int = f
		var c: Dictionary = combatants[i]
		var r := roll(1, 100, "who acts next: %s" % c.who.name)
		var init: int = c.get("init", 0) if not c.down else 0
		if init > best_init:
			best_roll = r
		if init >= best_init and r >= best_roll:
			best_roll = r
			best_init = init
			chosen = i
	if best_init == 0:
		return -1
	combatants[chosen]["init_was"] = best_init
	combatants[chosen]["init"] = 0
	combatants[chosen].erase("fell")
	return chosen


## The members standing aside in a duel (CALL 0x8000 / 0x8001), and (Combat Chat 16) anyone down, dying or
## dead as the fight starts: [party position, name] each. The original keeps them in its figure list, so
## they roll the d100 above in their party places, but they get no initiative (0x1289F rolls for figures in
## the fight only), no square and are never picked as targets (Player 1's segment check, 1:18's tavern duel:
## seven d100s, two d6s, the target picks d1; Player 15's p15f6: DORN at 0 HP, 17 d6s and 18 d100s).
var aside: Array = []
var aside_members: Array = []     # their records (the end pass, finish)
## Where each of aside_members lies as a body ((-1, -1): none, a duel's onlookers), and the ones claimed as figures
## (claim_aside_body: aside index -> figure index).
var aside_cells: Array = []
var aside_claimed := {}


## The original's fallen list starts with the members down as the fight starts: the placing puts each one disabled
## (not in a duel) on its square, marks the ground a body and adds it to the list (both games' PlaceAllCreatures:
## Talonius' Pool v1.3 and Curse combatst.pas, read only), so a spell's aim (ManualAimCursor, Pool's 0x157B9) and the
## computer's cure (cure_target) find it as any body. Ours keeps them out of the figures; the one aimed at becomes a
## figure here, down, and a figure flagged "aside_body" stays out of what ours runs for the aside ones elsewhere (the
## who-acts-next order, the bleeding, the effects' clock, the fight's end passes). Combat Chat 144, DOSBox mg1434 keys
## #747-749 (main 239's Mogion (c): ALWYN's CURE LIGHT WOUNDS by MANUAL on GARRET, down since the mounds).
func aside_body_at(cell: Vector2i) -> int:
	var found := -1
	for n in aside_cells.size():
		if aside_cells[n] == cell:
			found = n
	return found


func claim_aside_body(n: int) -> int:
	if aside_claimed.has(n):
		return int(aside_claimed[n])
	var f := {"who": aside_members[n], "team": 0, "cell": aside_cells[n], "icon": null, "dir": 0, "pic": -1}
	_setup_figure(f, true)
	f["down"] = true
	f["aside_body"] = true
	f["init"] = 0
	combatants.append(f)
	aside_claimed[n] = combatants.size() - 1
	return combatants.size() - 1


## Who rolls the d100 above, in the original's figure order: the party in party order (the members
## standing aside at their places, as their names), then everyone else.
func _figure_order() -> Array:
	var out: Array = []
	if aside.is_empty():
		out.assign(range(combatants.size()))
		return out
	var party: Array = []
	var rest: Array = []
	for i in combatants.size():
		# (a party member fighting on the monsters' side keeps his party place: the party list, 0x5D96)
		if combatants[i].get("aside_body", false):
			continue     # rolls at its aside place
		if combatants[i].who is PartyMember and not combatants[i].who.is_monster:
			party.append(i)
		else:
			rest.append(i)
	var places := {}
	for a in aside:
		places[int(a[0])] = String(a[1])
	var k := 0
	while not party.is_empty() or places.has(k):
		if places.has(k):
			out.append(places[k])
			places.erase(k)
		else:
			out.append(party.pop_front())
		k += 1
	out.append_array(rest)
	return out


## A spell with a casting time (GAME.OVR 0x14C0F: the table's delay / 3, here `d`) goes off
## on the caster's next turn: its initiative drops by d (to 1 if that is all it has), so it
## acts again later this round.
func delay_cast(i: int, d: int) -> void:
	var c: Dictionary = combatants[i]
	var was: int = c.get("init_was", c.init)
	var now := was - d if was > d else 1
	c.init = now
	if order.is_empty():
		order.append(i)      # someone is left to act this round


var ended_round := -1           # the round whose end has been played (_end_round)
## Curse's no-blow limit (game.json "no_blow_rounds"; Combat Chat 97, Talonius' Curse read only: combatst.pas sets the
## limit to 15 as a fight starts, cbtacts.pas MakeAttack to the round counter + 15 at every attack, combat.pas
## EndOfRound ends the fight once its counter reaches it). Seen by the Player (Player 120, p120d0 and p120e0: NESSA alone
## out of every foe's reach, the fight ended after 15 rounds without a blow and was scored won). Pool has none (v1.3).
var blow_limit := 15
var time_up := false
## DELAY (the original's DONE menu): the active combatant acts again after everyone else
## this round, keeping what it has left. Its initiative becomes 1 (after everyone with more, ties
## by the d100), with no once-a-round limit: a delayed turn may DELAY again (Pool v1.3 and Curse
## DoneMenu, Talonius' rebuilds, read only; seen in Curse, DOSBox: Player 123's p123b0, NESSA
## delayed twice in round 1 and held initiative 1 at draw 3149, Combat Chat 105).
func delay() -> bool:
	if active < 0:
		return false
	combatants[active].init = 1
	order.append(active)
	return true
var asked_round := -1


## A turn left with no turn end and its initiative set to 20 (GAME.OVR 0x9D40, Alt-Q at the menu): the order's next
## draw picks it again first.
func keep_turn(i: int) -> void:
	if i < 0:
		return
	combatants[i].init = 20
	if not order.has(i):
		order.append(i)


func enemies_all_running() -> bool:
	var any := false
	for c in combatants:
		if c.team == 1 and not c.down:
			any = true
			if not c.get("fleeing", false):
				return false
	return any


## The answer to "CONTINUE BATTLE:": no ends the fight, the runners getting away (no
## experience or treasure for them).
func continue_battle(yes: bool) -> void:
	if yes:
		return
	decided = true
	for c in combatants:
		if c.team == 1 and not c.down:
			c.down = true
			c.fled = true
			(c.who as PartyMember).status = PartyMember.STATUS_RUNNING


## Attacks this round with the readied weapon: half-attacks (missile weapons: the ITEMS
## table's) rounded up on even rounds, and never more shots than are left. The original rounds
## up when its round counter (DS:0x6DE3) is odd (GAME.OVR 0x1364D), and that counter is 0 at the
## fight's start and counts up at the end of each round (0xA098): odd in rounds 2, 4, ... (lab,
## Combat Chat 1: 5:7's 8TH LVL FIGHTERs, 3/2 attacks, struck once in round 1; ours twice).
func attacks_for(m: PartyMember) -> int:
	var half: int = m.half_attacks
	var shooting := m.weapon_ranged and m.missile_ready
	if shooting:
		half = m.missile_half_attacks
	half = speed_half(m, half)
	if round_no % 2 == 0:
		half += 1
	var n := half / 2
	if shooting and not _single_volley(m):
		n = mini(n, m.shots_left())
	return n


## Curse (content game.json "single_volley"; Combat Chat 108): a missile weapon that is its own ammunition and a single
## item (quantity 0) is not held to one shot: its attacks all roll, then it is gone (Talonius' Curse cbtacts.pas
## RecalcAttacksLeft caps the attacks only when the quantity is above 0; MakeAttack takes the quantity off after the
## attack rolls, and removes the item at 0; read only). Pool v1.3 caps it at 1. Seen in DOSBox (check 706, holds
## before draws 3658-5435): FAELAR's Dart (type 100, half-attacks 28, quantity 0) readied with 14 attacks, 12 left
## two throws into his turn, 44 arrows untouched; ours threw it once.
func _single_volley(m: PartyMember) -> bool:
	return m.ammo != null and m.ammo.count == 0 and bool(GameData.game().get("single_volley", false))


## Haste and Slow work on the half-attacks before the round's rounding (category 0x12 between GAME.OVR 0x135A7
## and 0x1364D, and 0x12850 for the second count): Haste's handler (0xF8A6) doubles them, Slow's (0xFD1C) halves
## them (shr), so a slowed one-attack figure strikes every other round (Combat Chat 33, the spell lab's Slow on
## the net trap's kobolds: ours took the attack away every round).
func speed_half(m: PartyMember, half: int) -> int:
	if m.has_affect(CombatSpells.EFFECT_HASTE):
		return (half * 2) & 0xFF
	if m.has_affect(CombatSpells.EFFECT_SLOW):
		return half >> 1
	return half


## The second attack count this round (record +0xA2 -> +0x114, GAME.OVR 0x12843-0x12869).
func second_for(m: PartyMember) -> int:
	return (speed_half(m, m.half_attacks_2) + (1 if round_no % 2 == 0 else 0)) / 2


## The end of a round: the dying bleed; anyone past 9 dies.
func _bleed() -> void:
	for c in combatants:
		var m: PartyMember = c.who
		if m.status == PartyMember.STATUS_DYING and not c.get("aside_body", false):
			c.bleeding += 1
			if c.bleeding > 9:
				m.status = PartyMember.STATUS_DEAD
				c.bleeding = 0
	if first_dying(0) >= 0:
		message.emit("YOUR TEAMMATE IS DYING")


## The monsters' remaining HP as a percentage (in fives), as the original works it out
## each round for morale.
func _count_enemy_health() -> void:
	var now := 0
	var full := 0
	for c in combatants:
		if c.team != 1:
			continue
		var m: PartyMember = c.who
		if not c.down:
			now += m.hp
		full += m.hp_max
	if full > 0:
		enemy_health = (20 * now / full) * 5


## The first dying combatant of a team, or -1.
func first_dying(team: int) -> int:
	for i in combatants.size():
		var c: Dictionary = combatants[i]
		if c.team == team and (c.who as PartyMember).status == PartyMember.STATUS_DYING and not c.get("aside_body", false):
			return i
	return -1


## SETTINGS: QUICK BANDAGES (QoL, Jeremy's P18). On: a QUICK party member bandages a dying
## ally first, as a player would from the DONE menu. Off by default, as the original (its
## QUICK never bandages). CombatScreen sets it for each fight; headless runs (the bot, the
## lab) and the lab dice keep it off, so they play as before.
## QUICK is kept in the character record, byte 0x10F (Combat Chat 6, GAME.OVR): QUICK sets it
## (0xAA38), Space in a fight clears it for members who aren't NPCs (0x9D16; 0xBC26 during a
## computer-run turn, not for status 1), a script's team change sets or clears it (0x808F-0x80C5);
## nothing clears it when a fight ends, so the party stays on QUICK into the next fight (check 5:
## Tyranthraxus's fight played itself after the guards'). The record goes into saves with it.
const RECORD_QUICK := 0x10F

static func record_quick(m) -> bool:
	return m is PartyMember and not m.is_monster and m.raw.size() > RECORD_QUICK and m.raw[RECORD_QUICK] != 0


static func set_record_quick(m, on: bool) -> void:
	if m is PartyMember and not m.is_monster and m.raw.size() > RECORD_QUICK:
		m.raw[RECORD_QUICK] = 1 if on else 0


## SETTINGS: CONTROL NPCS (Jeremy's P243, a QoL addition, off by default): a hired NPC gets the turn menu as a
## player character does, where the original's computer runs every NPC (record +0x84 128 and up). Its morale stays:
## a turn its test fails is the computer's (next_turn), the test taken only once it is hurt (P243b (c)). Only a hired NPC on the party's side: not a monster, not a
## member a script hands to the computer (0x6C0C 0x80), not a charmed figure.
var npc_control := false
const NPC_CONTROL_KEY := "npc_control"


static func npc_control_on() -> bool:
	var cf := ConfigFile.new()
	if cf.load(GameData.SETTINGS_PATH) != OK:
		return false
	return bool(GameData.setting(cf, NPC_CONTROL_KEY, false))


static func save_npc_control(on: bool) -> void:
	var cf := ConfigFile.new()
	cf.load(GameData.SETTINGS_PATH)
	GameData.set_setting(cf, NPC_CONTROL_KEY, on)
	cf.save(GameData.SETTINGS_PATH)


## A hired NPC the player runs (SETTINGS: CONTROL NPCS on).
func led_npc(c: Dictionary) -> bool:
	var m = c.who
	return npc_control and c.team == 0 and m is PartyMember and not m.is_monster and m.npc >= 128 \
			and m.script_team != 0x80 and not m.has_affect(CombatSpells.EFFECT_CHARM)


var quick_bandages := false
const QUICK_BANDAGES_KEY := "quick_bandages"
## SETTINGS: TACTICS FOR QUICK, SMARTER (B1; SmartQuick). Set like quick_bandages.
var smart_quick := false
## SETTINGS: MONSTER TACTICS, SMARTER (B2; SmartQuick). Set like quick_bandages.
var smart_monsters := false


static func quick_bandages_on() -> bool:
	var cf := ConfigFile.new()
	if cf.load(GameData.SETTINGS_PATH) != OK:
		return false
	return bool(GameData.setting(cf, QUICK_BANDAGES_KEY, false))


static func save_quick_bandages(on: bool) -> void:
	var cf := ConfigFile.new()
	cf.load(GameData.SETTINGS_PATH)
	GameData.set_setting(cf, QUICK_BANDAGES_KEY, on)
	cf.save(GameData.SETTINGS_PATH)


## SETTINGS: MAGIC ON DONE (decided, Methods 3): DONE's menu gains MAGIC after SPEED, showing
## whether QUICK party members may cast (the original's Alt-M). Off: the original's DONE menu.
const MAGIC_MENU_KEY := "magic_menu"


static func magic_menu_on() -> bool:
	var cf := ConfigFile.new()
	if cf.load(GameData.SETTINGS_PATH) != OK:
		return true
	return bool(GameData.setting(cf, MAGIC_MENU_KEY, true))


static func save_magic_menu(on: bool) -> void:
	var cf := ConfigFile.new()
	cf.load(GameData.SETTINGS_PATH)
	GameData.set_setting(cf, MAGIC_MENU_KEY, on)
	cf.save(GameData.SETTINGS_PATH)


## The active combatant bandages the first dying party member; its turn ends.
func bandage() -> bool:
	if active < 0:
		return false
	var j := first_dying(combatants[active].team)
	if j < 0:
		return false
	var t: Dictionary = combatants[j]
	(t.who as PartyMember).status = PartyMember.STATUS_UNCONSCIOUS
	t.bleeding = 0
	message.emit("%s IS BANDAGED" % t.who.name)
	done()
	return true


## Can the active combatant guard? (Not with a missile weapon, as in the original.)
func can_guard() -> bool:
	if active < 0:
		return false
	var m: PartyMember = combatants[active].who
	return not m.weapon_ranged or m.weapon_ranged_melee


# --- Missiles ----------------------------------------------------------------------------
# As the original does it (rules as documented by Pilgrim's reconstruction; the weapons'
# ranges, attacks and flags from Pool of Radiance's ITEMS file):
# - Distance is counted along the original's line walk: 2 per straight cell, 3 per
#   diagonal one, halved. A target needs a clear line of sight (walls block) and to be
#   within the weapon's range less 1.
# - Nobody fires a missile weapon with an enemy next to them, unless the weapon can also be
#   used in melee (axes, spears): then an adjacent target is simply hit with it.
# - Beyond a third of the range the target counts 2 better in AC, beyond two thirds 5.
# - Each shot uses one arrow, quarrel or thrown weapon; a thrown axe or spear lands on the
#   field and is found after a win, darts and arrows are gone.

## Steps (2 straight, 3 diagonal) along the line from a to b, and whether walls allow it.
func line_steps(a: Vector2i, b: Vector2i, walls: bool = true) -> Vector2i:
	var dx := absi(b.x - a.x)
	var dy := absi(b.y - a.y)
	var sx := signi(b.x - a.x)
	var sy := signi(b.y - a.y)
	var cur := a
	var err := 0
	var steps := 0
	while true:
		if walls and not field.see_through(cur.x, cur.y):
			return Vector2i(steps, 0)
		if cur == b:
			return Vector2i(steps, 1)
		if dx >= dy:
			cur.x += sx
			err += dy * 2
			steps += 2
			if err >= dx:
				cur.y += sy
				err -= dx * 2
				steps += 1
		else:
			cur.y += sy
			err += dx * 2
			steps += 2
			if err >= dy:
				cur.x += sx
				err -= dy * 2
				steps += 1
	return Vector2i(steps, 0)


## Range in squares, as the original reports it ("RANGE = n").
func range_between(a: Vector2i, b: Vector2i) -> int:
	return line_steps(a, b, false).x / 2


## The line between two combatants, over every pair of their cells: the shortest clear
## one (steps, 1), or if none is clear, the shortest (steps, 0).
func clear_line(a: Dictionary, b: Dictionary) -> Vector2i:
	var best := Vector2i(1 << 30, 0)
	for p in cells(a):
		for q in cells(b):
			var l := line_steps(p, q)
			var steps := line_steps(p, q, false).x
			if l.y == 1 and (best.y == 0 or steps < best.x):
				best = Vector2i(steps, 1)
			elif l.y == 0 and best.y == 0 and steps < best.x:
				best = Vector2i(steps, 0)
	return best


func enemy_adjacent(i: int) -> bool:
	var c: Dictionary = combatants[i]
	for j in combatants.size():
		if _enemy_of(c, j) and touching(c, combatants[j]):
			return true
	return false


## Can combatant i shoot j with its readied missile weapon? "" if so, else why not.
func why_not_shoot(i: int, j: int) -> String:
	var c: Dictionary = combatants[i]
	var m: PartyMember = c.who
	if not m.weapon_ranged:
		return "NO MISSILE WEAPON READY"
	if not m.missile_ready:
		return "OUT OF AMMUNITION"
	if c.attacks <= 0:
		return "NO ATTACKS LEFT"
	if not _enemy_of(c, j):
		return "NOT AN ENEMY"
	if enemy_adjacent(i) and not m.weapon_ranged_melee:
		return "CAN'T FIRE WITH AN ENEMY NEXT TO YOU"
	var line := clear_line(c, combatants[j])
	if line.y == 0:
		return "NO CLEAR SHOT"
	if line.x / 2 > m.missile_range:
		return "OUT OF RANGE"
	return ""


## Combatant i shoots j with all its attacks left (stopping when j falls or the
## ammunition runs out). An adjacent target of a melee-capable missile weapon is hit
## hand to hand instead.
func shoot(i: int, j: int) -> void:
	var a: Dictionary = combatants[i]
	var t: Dictionary = combatants[j]
	var am: PartyMember = a.who
	var tm: PartyMember = t.who
	if am.weapon_ranged_melee and touching(a, t):
		attack(i, j)
		return
	a.target = j
	a.struck = true                # (the attack routine 0x13C01, as attack())
	_blow_made()
	_note_attack(a, t)
	_target_turns(a, t, false)
	var behind: bool = t.received > 1 and face_dir(a, t) == t.dir and t.turned > 4
	a.dir = face_dir(a, t)       # as attack(): 0x1407F turns the attacker by 0x14E38 from the two figures' own cells
	if curse_view():
		view_face(a)
		view_flight(a.cell, t.cell)     # AnimateMissile (cbtacts.pas), before the rolls
	a.moves = 0
	var reach: int = range_of(a, t)
	var third: int = (am.missile_range) / 3
	var penalty := 0
	if reach > third:
		reach -= third
		penalty += 2
	if reach > third:
		penalty += 3
	# Range makes the shot harder (lab, side chat 2: the original's to-hit threshold for
	# Phineas's darts at an orc was 59, its melee one 54 = 60 - AC; ours had the penalty
	# the other way, making long shots easier).
	var ac: int = (tm.rear_ac if behind else tm.ac) - penalty
	var bonus := 0
	if magic:
		magic.reveal(am)
		ac = magic.armour(tm, (tm.rear_ac if behind else tm.ac)) - penalty
		bonus = magic.hit_bonus(am, tm)
		if magic.speed_armour(tm):
			t["speed_ac"] = true
		a.erase("speed_ac")
		# A helpless target (asleep, held, ...) is slain by the shot, no dice: the attack routine
		# (GAME.OVR 0x13C01) tests it first (0xBA:0xB73) for missiles as for blows, after the flight
		# (0x14EAB); one missile is counted (DS:0x6E2D, spent at 0x141EF) and both attack slots
		# cleared (Combat Chat 25: p19e6 draw 21571, a nomad's arrow at a sleeping kobold).
		if CombatSpells.held(tm) and am.shots_left() > 0:
			_spend_shot(am)
			a.attacks = 0
			a.ctr = 0
			a.ctr2 = 0
			message.emit("%s SLAYS HELPLESS %s WITH ONE CRUEL BLOW" % [am.name, tm.name])
			_hurt(j, tm.hp + 5)
			bozaks_explode()
			return
	var how := " (FROM BEHIND)" if behind else ""
	var volley := _single_volley(am)       # Curse: a single item's attacks all roll, then it goes (below)
	var first_shots := 0
	while a.attacks > 0 and not t.down and am.shots_left() > 0:
		a.attacks -= 1
		a.ctr = maxi(int(a.get("ctr", 0)) - 1, 0)
		# A shot runs the blows' attack loop (Pool v1.3 DoAttack, Curse cbtacts.pas RollAttacks; Talonius, read only):
		# the second kind's attacks go first with their own dice (curDice[2], not the weapon's), and the missiles
		# spent are the first kind's attacks only. DOSBox, 6.64's grave (gs138d draws 254, 1313): the rakshasa's
		# first shot of each turn rolled d4 (its 1d4+1), the next ones the arrows' d6.
		var second: bool = int(a.get("second", 0)) > 0
		if second:
			a.second -= 1
			a.ctr2 = maxi(int(a.get("ctr2", 0)) - 1, 0)
		else:
			first_shots += 1
		# The shot's item for its target's weapon tests (banish, weapon resistance, magic weapons only): the readied arrows or
		# quarrels (the stack, whatever its count), a thrown weapon itself, else the launcher (a sling): both rebuilds'
		# FindDamagingWeapon / FindDamagingRangedWeapon (Talonius' Pool v1.3 and Curse, read only). Ours took the launcher
		# for every shot but a stack's last (use_shot returns the item only when it is gone): P213, the queen's Blessed
		# Crossbow Bolts (type 28, word 135, 8 in the stack) didn't banish the rakshasa and hurt it as the Crossbow +5.
		var shot_item: GameItem = am.ammo
		var gone: GameItem = null if volley or second else _spend_shot(am)
		var need: int = am.thac0 - ac - bonus
		need -= SpecialAffects.hit_bonus(am, tm)
		need -= script_hit_mod(am)
		var d20 := roll(1, 20, "%s shoots %s%s (needs %d)" % [am.name, tm.name, how.to_lower(), need])
		hoopak_draw(am, d20, range_of(a, t) > 1)
		need += hoopak_thac0(am, d20, range_of(a, t) > 1)
		var free_miss := _free_miss(t, d20)     # to-hit category 16, on every roll above 1
		if d20 > 1 and blinked(j):
			free_miss = true
		# A roll that misses a helpless target (the effects 0xBA:0xB73 tests, DS:0x286C: 51, 52, 53, 31) hits anyway
		# (GAME.OVR 0x13ED3), so one made helpless by an earlier blow of the same attack is struck (a ghoul's bite).
		var hit := (d20 != 1 and (d20 == 20 or d20 >= need) and not free_miss) or CombatSpells.held(tm)
		if not hit:
			message.emit("%s ATTACKS %s%s AND MISSES" % [am.name, tm.name, how])
		else:
			var dice: Array = am.base_damage_2 if second else (am.damage_large if tm.is_large() else am.damage)
			var dmg := maxi(roll(dice[0], dice[1], "%s damage" % am.name) + int(dice[2]), 0)
			var imaged: bool = magic != null and magic.image_die(tm)
			var weapon: GameItem = gone if gone != null else (shot_item if shot_item != null else am.readied_weapon(types))
			if _banished(i, j, weapon, how):
				if gone != null and types != null:
					am.recalculate(types)
				break
			var notes: Array = []
			var before := dmg
			if not imaged:
				dmg = SpecialAffects.weapon_damage(am, tm, weapon, types, dmg, _dice, range_of(a, t) > 1, notes,
						func(): return _save(tm, 4, 0))
				_zap(i, j, dmg)
			for n in notes:
				message.emit(n)
			if imaged:
				pass                # an image took it (bug #14's fix: ORIGINAL'S BUGS off)
			elif dmg == 0 and before > 0 and not (_zero_hit_shown() and notes.is_empty()):
				if notes.is_empty():
					message.emit("%s ATTACKS %s%s AND MISSES" % [am.name, tm.name, how])
			else:
				message.emit("%s ATTACKS %s%s HITTING FOR %d" % [am.name, tm.name, how, dmg])
				_hurt(j, dmg, SpecialAffects.blow_kind(am))
		if gone != null and types != null:
			am.recalculate(types)
	if volley and first_shots > 0 and _spend_shot(am) != null and types != null:
		am.recalculate(types)
	if not am.missile_ready or am.shots_left() <= 0:
		a.attacks = 0


## Curse's 143 (Fire Shield; Talonius' Curse effhndlr.pas EffZapAttacker, read only; Combat Chat 117): a blow on the
## shielded figure from next to it (distance under 2) zaps the attacker for twice the blow's damage (a byte), from magic,
## through the damage routine, before the blow's own line (condition 5, last).
## Silver Blades' (game.json zap_effect 112, zap_needs_damage; Talonius' Silver Blades effhndlr.pas, read only): the
## same, but a doubled damage of 0 (a byte) zaps nothing and prints nothing (Combat Chat 183, DOSBox: NESSA's Fire Shield
## records moved onto KELVAN and GARRET; a BC VETERAN's d8 7 on GARRET: TAKES 14 POINTS OF DAMAGE FROM MAGIC; a trooper's
## 6 on KELVAN: 12, before its blow's line).
func _zap(i: int, j: int, dmg: int) -> void:
	if not (combatants[j].who as PartyMember).has_affect(SpecialAffects.zap_id()) or combatants[i].down \
			or range_of(combatants[i], combatants[j]) >= 2:
		return
	var z := (dmg << 1) & 0xFF
	if z == 0 and bool(GameData.game().get("zap_needs_damage", false)):
		return
	var am: PartyMember = combatants[i].who
	message.emit("%s GETS ZAPPED" % am.name)
	if z > 0:
		_routine_line(i, SpecialAffects.damage_words(am.name, z, SpecialAffects.MAGIC))
		hurt(i, z, SpecialAffects.MAGIC)


## Curse prints a blow its target's effects brought to 0 as a hit (content game.json "zero_hit_shown"; Combat Chat
## 95, DOSBox, rakshasas (effect 60) in Tilverton's patrol: MATHEW, MARK, SHARA, TRAVIS "ATTACKS RAKSHASA HITTING FOR 0
## POINTS OF DAMAGE", its HP 35 kept; Talonius' Curse cbtacts.pas ProcessAttackResult prints the damage left). Pool
## calls it a miss.
func _zero_hit_shown() -> bool:
	return bool(GameData.game().get("zero_hit_shown", false))


## Curse's rakshasa (effect 130; Combat Chat 95: Talonius' Curse effhndlr.pas EffBanishByWeapon and cbtacts.pas
## ProcessAttackResult, read only): a shot whose missile is a quarrel (type 28) named with word 135 (record 0x31, the
## third name word) takes it out at once (status gone). Seen (Combat Chat 96, DOSBox, mkmon rakshasas in Tilverton's
## patrol, MARK's crafted quarrels, lab combat96/README): on a hit only, "<A> ATTACKS <T> HITTING FOR 0 POINTS OF
## DAMAGE" (the damage left after the handler took its HP to 0), HP 35 to 0 in the same frame, and no other line.
func _banished(i: int, j: int, missile: GameItem, how: String = "") -> bool:
	var tm: PartyMember = combatants[j].who
	if not tm.has_affect(SpecialAffects.CURSE_BANISH) or missile == null or missile.type != ItemTypes.TYPE_QUARREL:
		return false
	if missile.raw.size() <= 0x31 or missile.raw[0x31] != 135:
		return false
	var t: Dictionary = combatants[j]
	if t.down:
		return true
	message.emit("%s ATTACKS %s%s HITTING FOR 0" % [(combatants[i].who as PartyMember).name, tm.name, how])
	tm.status = SpecialAffects.GONE
	tm.hp = 0
	t.down = true
	_went_down(j)
	return true


## One missile used (thrown ones land on the field, picked up after the fight). Returns the item
## the shot came from (null: the launcher's own, e.g. a sling's stone).
func _spend_shot(am: PartyMember) -> GameItem:
	var gone := am.use_shot()
	# The ranged attack ends with the shooter's stats worked out again (Pool v1.3 and Curse cbtacts.pas, RecalcStats
	# after the shot, read only): the lighter load can raise its movement mid-fight, which the morale tests' speeds read.
	# DOSBox, check 923 (the Pit level 2's shambling mounds): FAELAR's arrows took him from 6 to 9 (the original's save
	# after the fight); at draw 6357 a mound, speed 6, didn't run from a party now with a 9, where ours ran.
	am.movement = am.cached_move()
	if gone != null and types != null:
		# A thrown weapon lands on the field unless its special byte is 0x89 (both games' MakeAttack: Pool's Spiritual Hammer
		# is simply gone; Curse's hammer has 0xA0 and lands, so the party may pick it up: DOSBox ma151b, GARRET's after
		# 3.18's cultists; Combat Chat 152).
		if (types.flags(gone.type) & 0x14) == 0x14 and not (gone.raw.size() > 62 and gone.raw[62] == 0x89):
			var copy := gone.copy()
			copy.name = gone.name
			dropped.append(copy)
	return gone


# --- The computer's choice of weapon -----------------------------------------------------
# As the original does it at the start of each computer-run turn (rules as documented by
# Pilgrim's reconstruction; read in GAME.OVR by Combat Chat 7: 0xBF8A, the rating 0xBE4D):
# every weapon the combatant may use (its class bits, record 0xB0) is rated: dice count x
# size, + 8 per plus, + 2 per point of damage bonus, + (ITEMS byte 5 - 1) x 2 for a
# launcher, + 3 if one-handed; cursed ones count 0, and so does one the hands held by other
# readied items would leave no room for (past 3). (Not built, rare: item type 85's
# rating 8 against some targets, 0 for an item whose bytes 61/62 mark it.) The best
# missile weapon (thrown or launcher) is readied if it rates over half the best melee
# weapon (or bare hands), has its ammunition, and either no enemy is adjacent or it can
# also be used in melee; otherwise the best melee weapon (none: bare hands). Readying it
# follows the game's hands rule (see choose_weapon's end): a two-handed weapon puts the
# shield away, a one-handed one takes the best shield up again, and with a hand held by
# something else (a mirror) a two-handed weapon can't be held at all. (The lab saw this:
# Phineas on Quick switches between his dagger and his darts; a kobold readies its sword.)

func _rate(m: PartyMember, it: GameItem, hands_left: int = 0) -> int:
	if it.cursed:
		return 0
	var dmg := types.damage(it.type, false)
	var r: int = dmg[0] * dmg[1]
	if it.plus > 0:
		r += it.plus * 8
	if dmg[2] > 0:
		r += dmg[2] * 2
	# GAME.OVR 0xBEF4: a launcher adds (ITEMS byte 5 - 1) x 2, byte 5 as it is (bows 4 -> 6;
	# javelins, flagged thrown and launcher, 2 -> 2). Combat Chat 7: ours halved byte 5 first,
	# so 6:1's ELWEN kept her +1 melee weapon (19) over her javelins (9; the original's 11).
	if types.flags(it.type) & ItemTypes.FLAG_LAUNCHER:
		r += (types.half_attacks(it.type) - 1) * 2
	if types.hands(it.type) <= 1:
		r += 3
	# 0xBF22: 0 when the hands held by other readied items (record 0x100 less the readied weapon's and
	# shield's) and the weapon's own would pass 3. Silver Blades (game.json ai_weapon_hands): the shield's hands
	# stay counted (choose_weapon) and 3 is already too many, so a shield-bearer rates a two-handed weapon 0
	# (GAME.OVR 0xE471: cmp ax,3; jl; 0xE4C6 takes off only the weapon's hands from record +0x199; Combat 177).
	if hands_left + types.hands(it.type) > int(_ai_hands().get("limit", 3)):
		return 0
	# 0xBF3E: an aligned sword (byte 62 0x84) that doesn't answer to the bearer (byte 61's low nibble against
	# record 0xA0) rates 0; 0xBF5F: so does an item whose byte 61 is 0x53 (main chat 97: the throne room's LIRA
	# readied a Long Sword +2 of another alignment each turn, took its 15 damage and fought bare-handed).
	if not ItemPowers.aligned(m, it):
		return 0
	if it.raw.size() > 61 and it.raw[61] == 0x53:
		return 0
	return r & 0xFF                 # the original keeps the rating in a byte


## The computer's weapon rating's hands rule (game.json ai_weapon_hands): limit, the most hands the weapon and the
## other readied items may hold (Pool and Curse 3, Silver Blades 2), and shield_counts (the shield's hands stay in).
static func _ai_hands() -> Dictionary:
	return GameData.game().get("ai_weapon_hands", {}) as Dictionary


func choose_weapon(i: int) -> void:
	if types == null:
		return
	var c: Dictionary = combatants[i]
	var m: PartyMember = c.who
	# A cursed weapon stays (no change below), but the shield rule still runs (0xC3E1).
	var bare: int = m.base_damage[0] * m.base_damage[1] + maxi(int(m.base_damage[2]), 0) * 2
	var best_melee: GameItem = null
	var melee_rate := bare
	var best_missile: GameItem = null
	var missile_rate := 1
	# Hands held by readied items other than the weapon and the shield (record 0x100, less theirs: 0xBF8A).
	var other_hands := hands_used(m)
	if m.weapon != null:
		other_hands -= types.hands(m.weapon.type)
	if m.shield != null and not _ai_hands().get("shield_counts", false):
		other_hands -= types.hands(m.shield.type)
	for it in m.items:
		if not types.has(it.type) or types.slot(it.type) != ItemTypes.SLOT_WEAPON:
			continue
		if (types.class_flags(it.type) & m.class_flags) == 0:
			continue
		var f := types.flags(it.type)
		var r := _rate(m, it, other_hands)
		if f & (ItemTypes.FLAG_LAUNCHER | ItemTypes.FLAG_THROWN):
			if r > missile_rate:
				best_missile = it
				missile_rate = r
		if (f & ItemTypes.FLAG_LAUNCHER) == 0 and r > melee_rate:
			best_melee = it
			melee_rate = r
	var pick := best_melee
	if best_missile != null and missile_rate > melee_rate / 2:
		var f := types.flags(best_missile.type)
		var has_ammo := (f & ItemTypes.FLAG_THROWN) != 0 or f == 0x0A
		if f & ItemTypes.FLAG_LAUNCHER and not has_ammo:
			var want := ItemTypes.ammo_list("arrow") if f & ItemTypes.FLAG_ARROWS else ItemTypes.ammo_list("quarrel")
			for it in m.items:
				if it.readied and it.type in want:
					has_ammo = true
		var melee_too := (f & 0x14) == 0x14
		if SmartQuick.order(self, i) == SmartQuick.MELEE:
			has_ammo = false           # B3: MELEE keeps a hand weapon
		if has_ammo and (melee_too or not enemy_adjacent(i)):
			pick = best_missile
	if OS.has_environment("APDBG"):
		print("   @%d choose_weapon %s attacks %d moves %d melee %s=%d missile %s=%d pick %s (had %s)" % [TpDice.calls, m.name, c.attacks, c.moves,
			best_melee.type if best_melee else -1, melee_rate, best_missile.type if best_missile else -1,
			missile_rate, pick.type if pick else -1, m.weapon.type if m.weapon else -1])
	# Readying (0xC2EC on; Combat Chat 8): unless the readied weapon is the pick or cursed, it is put away
	# and the pick readied through the game's ready routine (0x2250A), which refuses it when the hands in
	# use (the shield's not counted) and its own would pass 2 ("Your hands are full!"). Then, with more than
	# 2 hands in use, the readied shield goes away (one not cursed), else the pick itself; with fewer than 2
	# and the readied shield the best one (or none readied), the best shield is taken up. Player 5/6: LIRA
	# with a Brass Mirror readied (1 hand) puts her sword away for her bow and can't hold the bow: she
	# fights bare-handed (one step, one blow), where ours shot twice.
	var weapon_before: GameItem = m.weapon
	var readied_before := m.items.map(func(it): return it.readied)
	var shield: GameItem = m.shield
	var best_shield: GameItem = null
	var shield_rate := 0
	for it in m.items:
		if types.has(it.type) and types.slot(it.type) == ItemTypes.SLOT_SHIELD \
				and (types.class_flags(it.type) & m.class_flags) != 0:
			var sr := it.plus + 1 if it.plus >= 0 else 0
			if sr > shield_rate:
				best_shield = it
				shield_rate = sr
	if m.weapon == null or (m.weapon != pick and not m.weapon.cursed):
		if m.weapon != null:
			_put_away(i, m.weapon)
		var hands := hands_used(m)
		if shield != null and not shield.cursed:
			hands -= types.hands(shield.type)
		if pick != null:
			_toggle_ready(i, pick, hands)
	var held := hands_used(m)
	var keep_shield := shield == null or (shield == best_shield and not shield.cursed)
	if held > 2:
		if shield != null and not shield.cursed:
			_put_away(i, shield)
		elif pick != null:
			_toggle_ready(i, pick, hands_used(m))
	elif held < 2 and keep_shield:
		if shield != null:
			_put_away(i, shield)
		if best_shield != null:
			_toggle_ready(i, best_shield, hands_used(m))
	if m.items.map(func(it): return it.readied) != readied_before:
		m.recalculate(types)       # (only on a change: ours' recalculate would rebuild a monster's AC)
		if m.weapon != weapon_before:
			weapon_readied.emit(i)
		if m.weapon != weapon_before and c.attacks > 0:
			c.attacks = attacks_for(m)
			c.second = second_for(m)
			c.attacks += c.second
			c.ctr = c.attacks
			c.ctr2 = c.second
			return
	# Changed or not, the choice ends in the attack count (GAME.OVR 0xC333 jumps to 0xC3C7, then 0xC3D8 ->
	# 0x1351E): its category 0x12 runs Haste's handler (the mark, "ages") and doubling, and a figure that hasn't
	# attacked this round yet (record +0x108 byte 8, set by the attack 0x13C01) takes the new count. So one hasted
	# in the middle of a round gets the doubled blows at its next computer turn (main chat 98's throne room with
	# MAGIC on, seed 39600002 draw 2002: DORN, hasted by LIRA in round 1, struck twice; ours once).
	recount_attacks(i)


## The attack count worked out again in the middle of a turn: after the computer's weapon choice (above), and after a
## player's VIEW or USE in a fight (CombatScreen._after_sheet; both rebuilds call it there: Talonius' Pool v1.3 combat.pas
## SetCurAttacksX2 and Curse combat.pas RecalcAttacksLeft after ViewCharMenu / UseItemMenu, read only). P207 (Jeremy,
## Curse): a Dart of Hornets Nest (type 100, half-attacks 28) readied from VIEW kept the round's count of the weapon
## before it (one blow), so it was thrown once and gone; the original throws it 14 times (Combat 108's DOSBox, check 706).
func recount_attacks(i: int) -> void:
	var c: Dictionary = combatants[i]
	var m: PartyMember = c.who
	if magic and m.has_affect(CombatSpells.EFFECT_HASTE):
		magic.haste_mark(m)
	if not c.get("struck", false):
		c.attacks = attacks_for(m) + c.second
		c.ctr = c.attacks
		c.ctr2 = c.second
	elif str(GameData.game().get("struck_attacks_reset", false)) == "lower":
		# Silver Blades: the smaller of the new count and the first kind's attacks left (Talonius' Silver Blades
		# cbtacts.pas RecalcAttacksLeft, read only). DOSBox (Combat Chat 181, save J's commander fight, KELVAN 3/2,
		# his combat record's madeAttack poked to 1, then VIEW and EXIT): left 5 -> 1 and 0 kept (a round of 1); left
		# 4 -> 2 and 1 kept (a round of 2). Pool keeps the count; Curse's rule is below.
		var n := attacks_for(m)
		if n < int(c.attacks) - int(c.second):
			c.attacks = n + int(c.second)
			c.ctr = c.attacks
	elif GameData.game().get("struck_attacks_reset", false):
		c.attacks = _struck_first_kind(c, m) + int(c.second)
		c.ctr = c.attacks


## Curse (game.json "struck_attacks_reset"): the computer turn's attack count for a figure that has already struck this
## round (a free blow at a runner, say). The first kind's attacks left become the new whole count when it is below them,
## or (hand to hand) below twice them; otherwise the record's half-attacks as they stand (Talonius' Curse cbtacts.pas
## RecalcAttacksLeft, read only: it loads the half-attacks first and keeps them when neither test passes). DOSBox
## (Combat Chat 131, the tower's first owl bear room, seed 11111111, draws 3126-3132): GARRET (3/2), with one of his two
## attacks spent on a fleeing dark elf, went berserk and struck ALWYN three times; ours once. Pool keeps the count.
func _struck_first_kind(c: Dictionary, m: PartyMember) -> int:
	var left: int = int(c.attacks) - int(c.second)
	var n := attacks_for(m)
	var shooting := m.weapon_ranged and m.missile_ready
	if n < left or (n < left * 2 and not shooting):
		return n
	return m.half_attacks


## Hands held by `m`'s readied items (record 0x100: ITEMS byte 1 of each, START.EXE 0xBA:0xBB8).
func hands_used(m: PartyMember) -> int:
	var n := 0
	for it in m.items:
		if it.readied and types.has(it.type):
			n += types.hands(it.type)
	return n


## The game's ready/put-away routine (GAME.OVR 0x2250A) as the computer's choice uses it: a readied item
## is put away (not a cursed one); another is readied unless the hands in use (`hands`) and its own pass
## 2 ("Your hands are full!"), its slot is taken, or its class doesn't match.
func _toggle_ready(i: int, it: GameItem, hands: int) -> void:
	var m: PartyMember = combatants[i].who
	if it.readied:
		if not it.cursed:
			_put_away(i, it)
		return
	if hands + types.hands(it.type) > 2:
		message.emit("YOUR HANDS ARE FULL!")
		return
	var slot := types.slot(it.type)
	for o in m.items:
		if o != it and o.readied and types.has(o.type) and types.slot(o.type) == slot and slot <= 9:
			return
	if (types.class_flags(it.type) & m.class_flags) == 0:
		return
	it.readied = true
	for line in ItemPowers.changed(m, it, true):
		message.emit(line)


## A member hurt down by readying an item in a fight (an aligned sword of another alignment, ItemPowers: DYING or DEAD
## past the HP): the figure is down for the fight, its movement gone, the bleeding counted from the HP short, and the
## damage routine's fall words (DOSBox, Combat Chat 62, sw_kob: BAKSHI at 5 HP readied the knight's tomb's Long Sword
## +2: TAKES 15 POINTS OF DAMAGE FROM MAGIC in the panel, DEAD, his menu back without MOVE; on QUICK his turn drew only
## the pattern d8 and d4 and the fight was lost; ours left him standing. Combat Chat 63 at speed 6: BAKSHI / IS KILLED
## under the damage line, flashed at speed 0).
func ready_downed(j: int, past: int) -> void:
	var t: Dictionary = combatants[j]
	t.down = true
	t.moves = 0
	if (t.who as PartyMember).status == PartyMember.STATUS_DYING:
		t.bleeding = past
	_routine_fall(j)
	_went_down(j)


## Puts a readied item away through the ready routine (0x2250A): its power's unready runs (ItemPowers.changed:
## a lent effect's record goes; Combat Chat 40).
func _put_away(i: int, it: GameItem) -> void:
	var m: PartyMember = combatants[i].who
	it.readied = false
	for line in ItemPowers.changed(m, it, false):
		message.emit(line)


## Applies damage the way the original does (see "Going down" above).
## Its callers are the damage routine's (GAME.OVR 0x2C22E: a spell's, a breath's, a drink's), which words a fall its own
## way (_routine_fall).
func hurt(j: int, dmg: int, kind: int = 0) -> void:
	_hurt(j, dmg, kind, true)


## A damage line the damage routine prints outside a spell (a stirge's drink, fiery blows, an ankheg's acid, the acid
## spit): the figure's own line, the screen putting the explosion on it (START.EXE 0x2B8B; Combat Chat 64).
func _routine_line(j: int, words: String) -> void:
	var was := fx_subject
	fx_subject = ROUTINE_SUBJECT - j
	message.emit(words)
	fx_subject = was


## `routine`: the damage came through the damage routine (0x2C22E), not a blow: its fall words (_routine_fall).
func _hurt(j: int, dmg: int, kind: int = 0, routine := false) -> void:
	var t: Dictionary = combatants[j]
	var tm: PartyMember = t.who
	t.last_kind = kind
	if dmg > 0 and tm.has_affect(0x65) and not tm.has_affect(0x62) and int(t.regen_in) == 0:
		t.regen_in = 3      # a troll's wounds start closing three rounds later (0x65, 0x3B)
	if dmg > 0:
		# A wound spoils a spell being cast ("LOST A SPELL", forgotten) and keeps the figure
		# from starting another for the rest of the round (GAME.OVR 0x12CDA: record bytes 0
		# and 1, set again at each round's start, 0x127FB).
		t.no_spells = true
		if not t.get("pending", {}).is_empty():
			# The spell is dropped (combat byte +0), but START.EXE 0xBA:0x148B takes it out of the memory of
			# the figure whose turn it is (DS:0x5D92), not the wounded caster's: the caster keeps it, an attacker
			# with the same spell memorized loses one (Combat Chat 33, the spell lab's Prayer: BAKSHI's 19 kept).
			# Curse (game.json curse_lost_spell; Talonius' Curse cbtacts.pas RollAttacks and fxengine.pas, read only:
			# RemoveSpell(defender); Combat Chat 103) takes it from the wounded caster, ORIGINAL'S BUGS or not.
			if not OriginalBugs.on() or GameData.game().get("curse_lost_spell", false):
				tm.forget(int(t.pending.id))     # bug #5's fix: the caster loses the spoiled spell
			elif active >= 0 and active < combatants.size():
				(combatants[active].who as PartyMember).forget(int(t.pending.id))
			t.pending = {}
			message.emit("%s LOST A SPELL" % tm.name)
	if tm.hp >= dmg:
		tm.hp -= dmg
		if tm.hp > 0:
			return
		tm.status = PartyMember.STATUS_UNCONSCIOUS
		t.down = true
		message.emit("%s GOES DOWN" % tm.name)
		_went_down(j)
		return
	var past := dmg - tm.hp
	tm.hp = 0
	t.down = true
	if past > 9:
		tm.status = PartyMember.STATUS_DEAD
	else:
		tm.status = PartyMember.STATUS_DYING
		t.bleeding = past
	if routine:
		_routine_fall(j)
	elif _down_only(tm):
		message.emit("%s GOES DOWN" % tm.name)
	elif past > 9:
		message.emit("%s GOES DOWN" % tm.name)
		message.emit("%s IS KILLED" % tm.name)
	else:
		message.emit("%s GOES DOWN AND IS DYING" % tm.name)
	_went_down(j)


## Pools' lose-turn effects (game.json turn_lost_effects, Pools' ids: 27, Otto's Dance and Entangle's).
static func turn_lost(m: PartyMember) -> bool:
	for e in GameData.game().get("turn_lost_effects", []):
		if m.has_affect(SpecialAffects.own_id(int(e))):
			return true
	return false


## Pools (game.json down_only_immune: [offset, mask], the record's 0x1A5 bit 3): a figure with the immunity bit only
## GOES DOWN, under a blow and under the damage routine alike, never AND IS DYING or IS KILLED (its status is set as
## anyone's). Talonius' Pools cbtacts.pas and fxengine.pas InflictNonWeaponDamage, read only; Silver's routine has no
## such test. DOSBox (Combat 248, lab combat248 o_n6 b01_05, the Palace finale: NESSA's Delayed Blast, MINION OF BANE
## (0x1A5 = 0x58) TAKES 52 POINTS OF DAMAGE FROM FIRE / GOES DOWN, its status 6 dead in memory); ours said IS KILLED.
static func _down_only(tm: PartyMember) -> bool:
	var cfg: Array = GameData.game().get("down_only_immune", [])
	if cfg.size() < 2:
		return false
	var rec: PackedByteArray = tm.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray())
	return rec.size() > int(cfg[0]) and (rec[int(cfg[0])] & int(cfg[1])) != 0


## The damage routine's fall words (GAME.OVR 0x2C44A, once the figure is out of the fight): "Goes Down", with
## ", and is Dying" for DYING, or "is killed" alone for DEAD, STONED or GONE (the set at 0x2C204), on the row under
## the damage line (DOSBox: Combat Chat 39's c39j3, KOBOLD / IS KILLED under a bolt's ELECTRICITY; fbk2b, KOBOLD /
## GOES DOWN, AND / IS DYING under FIRE; Combat Chat 63's sw_kob, a READY's BAKSHI / IS KILLED). A blow's are its own
## (0x12AB3: "goes down", "and is Dying", then "is killed").
func _routine_fall(j: int) -> void:
	var tm: PartyMember = combatants[j].who
	if _down_only(tm):
		message.emit("%s GOES DOWN" % tm.name)
	elif tm.status >= PartyMember.STATUS_DEAD:
		message.emit("%s IS KILLED" % tm.name)
	elif tm.status == PartyMember.STATUS_DYING:
		message.emit("%s GOES DOWN, AND IS DYING" % tm.name)
	else:
		message.emit("%s GOES DOWN" % tm.name)


## After the fight, as the original does: the dying stop bleeding (UNCONSCIOUS, 0 HP).
## An unconscious member with hit points (healed while down: a cure in a fight leaves a fallen figure unconscious,
## 0x2C6F7) stands up OKAY, unless the party got away (GAME.OVR 0x5BD9-0x5C23: running -> okay, else dying ->
## unconscious, else unconscious with HP -> okay; DS:0x443B, a member running and none okay, takes only the first;
## Jeremy's P89, Combat Chat 46, DOSBox: RHIANNON unconscious at 5 HP before the Slums' orcs, OKAY at the fight's end).
func finish() -> void:
	# Champions' baazes' weapons go back to their owners (GAME.OVR 0x7B5D at the fight's end 0x7C66).
	for hw in held_weapons:
		(hw[0] as PartyMember).items.append(hw[1])
		(hw[0] as PartyMember).recalculate(types)
	held_weapons = []
	acid_pools = []
	# Who the won fight's experience goes to, taken before the fixes below: the original's award (GAME.OVR 0x58D3,
	# divisor 0x58A0) runs before them (0x5B9B, then 0x5BB5) and pays each party member still in the fight (record
	# +0x10D, cleared when a figure falls, START.EXE 0xBA:0x2E81, or runs, and set again only by a revival 0x2C792)
	# and not animated (status 1). A member who fell and was cured in the fight is unconscious with hit points
	# until the fixes: no share (Player 51's p45i5, Combat Chat 53: LIRA, bandaged and cured in the guards' fight,
	# got none in the original, a sixth in ours; the others' shares 6/5 of ours).
	paid = []
	# The attack counters stay in the record as the last round left them (+0x113, +0x114; main chat 186, Combat Chat
	# 93's h5 save H: Curse's 0x19C read GARRET 0, DURGIN 1, ALWYN 1, TOMAS 0, NESSA 1, FAELAR 0 in the original, as
	# ours' counters at the end; ours had kept the loaded record's).
	for c in combatants:
		if c.team == 0 and not c.who.is_monster and c.who.raw.size() > 0x114 and not c.get("aside_body", false):
			c.who.raw[0x113] = int(c.get("ctr", 0)) & 0xFF
			c.who.raw[0x114] = int(c.get("ctr2", 0)) & 0xFF
	for c in combatants:
		var w: PartyMember = c.who
		if c.team == 0 and not w.is_monster and not c.down and not c.get("fled", false) \
				and w.status != PartyMember.STATUS_ANIMATED:
			paid.append(w)
	var got_away := false
	for c in combatants:
		if c.team == 0 and not c.who.is_monster and c.who.status == PartyMember.STATUS_RUNNING:
			got_away = true
	for c in combatants:
		if c.team == 0 and not c.who.is_monster and c.who.status in [PartyMember.STATUS_OKAY, PartyMember.STATUS_ANIMATED]:
			got_away = false
	for c in combatants:
		var m: PartyMember = c.who
		if c.get("aside_body", false):
			continue     # the aside pass below
		if m.status == PartyMember.STATUS_DYING:
			m.status = PartyMember.STATUS_UNCONSCIOUS
		elif c.team == 0 and m.status == PartyMember.STATUS_RUNNING:
			m.status = PartyMember.STATUS_OKAY
		elif c.team == 0 and not got_away and not m.is_monster and m.status == PartyMember.STATUS_UNCONSCIOUS and m.hp > 0:
			m.status = PartyMember.STATUS_OKAY
		c.bleeding = 0
	# The pass runs over the whole party list (0x5D96), so the members set aside at the start too (Combat Chat 61: an
	# UNCONSCIOUS member with HP, kept so through rests and cures, wakes OKAY at the next fight's end).
	for m in aside_members:
		if m.status == PartyMember.STATUS_DYING:
			m.status = PartyMember.STATUS_UNCONSCIOUS
		elif not got_away and m.status == PartyMember.STATUS_UNCONSCIOUS and m.hp > 0:
			m.status = PartyMember.STATUS_OKAY
	# Record +0x10D, "in the fight": cleared when a member falls or runs (START.EXE 0xBA:0x2E81), set again by the pass
	# above for the ones it stands up and by 0x5D59 for every member OKAY or animated; the next fight rolls initiative
	# only for the figures with it set (0x1287F), and the hired NPC's SELL needs it (CharacterSheet).
	var members: Array = aside_members.duplicate()
	for c in combatants:
		if c.team == 0 and c.who is PartyMember and not c.who.is_monster and not c.get("aside_body", false):
			members.append(c.who)
	for m in members:
		if m.raw.size() > 0x10D:
			m.raw[0x10D] = 1 if m.status in [PartyMember.STATUS_OKAY, PartyMember.STATUS_ANIMATED] else 0
	_after_fight_removals()


## A game's effects taken off every party member as a fight ends (content game.json "after_fight_removed": Curse's
## postcbt.pas loop over GDConsts.postCombatRemovalEffects 1-19, Talonius' Curse, read only; Combat Chat 94; Pool has
## none): in party order, each id's first record, its end run (a charm's side; 137's and 142's control byte 0xB3 back
## to 0, as EffConfusedBerserk and EffFear do when removed).
func _after_fight_removals() -> void:
	var members: Array = []
	for c in combatants:
		if c.who is PartyMember and not c.who.is_monster and not c.get("aside_body", false):
			members.append(c.who)
	members.append_array(aside_members)
	after_fight_removals(members)


## The same for a list of members: also a treasure-only COMBAT's (main.gd), where the original's EclCombat runs PostCombat
## and so DetermineCombatResults' loop too (Talonius' Curse eclvm.pas EclCombat, postcbt.pas, read only; Combat Chat 137:
## Dracandros' courtyard, 5.51 A8D4 after A882, took FAELAR's second Stinking Cloud clock off, check 1029).
static func after_fight_removals(members: Array) -> void:
	var cfg: Dictionary = GameData.game().get("after_fight_removed", {})
	var ids: Array = cfg.get("ids", [])
	if ids.is_empty():
		return
	# Silver Blades: passes 2 (DOSBox, Combat Chat 181: three records of 51 on DURGIN left one; two of 21, 51 or 3: none).
	for _pass in int(cfg.get("passes", 1)):
		_remove_after_fight(members, ids)


static func _remove_after_fight(members: Array, ids: Array) -> void:
	for m in members:
		var pm: PartyMember = m
		for raw_id in ids:
			var id := SpecialAffects.own_id(int(raw_id))
			for a in pm.affects:
				if int(a.effect) == id:
					pm.affects.erase(a)
					SpellCaster.ended(pm, a, PackedStringArray())
					if (id == SpecialAffects.CURSE_BERSERK or id == 142) and pm.morale == 0xB3:
						SpellCaster.set_control(pm, 0)
					break


# --- Actions ----------------------------------------------------------------------------

# --- Size ---------------------------------------------------------------------------------
# As the original does it (rules as documented by Pilgrim's reconstruction; sizes and icon
# shapes read from Pool of Radiance's MON*CHA and CPIC files): the low 3 bits of record
# byte 0x6C give the cells a combatant fills, counted from its own cell (top left):
# 1 = one cell; 2 = that cell and the one below (24x48 icons: ogres, trolls, giants,
# minotaurs, gnolls); 3 = that cell and the one to the right (48x24: scorpions, snakes,
# centaurs, boars); 4 = a 2x2 block (48x48: wyverns, Tyranithraxus).
# - Placement: every cell of the footprint must be bare floor and free.
# - Moving: every cell of the moved footprint must be walkable; anyone found in it (other
#   than the mover) blocks the step, or is attacked if an enemy.
# - Distance, adjacency, sight and direction between two combatants use their closest
#   pair of cells.
const FOOTPRINT := [[], [Vector2i(0, 0)], [Vector2i(0, 0), Vector2i(0, 1)],
	[Vector2i(0, 0), Vector2i(1, 0)],
	[Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]]


static func foot_size(m: PartyMember) -> int:
	return clampi(m.size & 7, 1, 4)


static func cells_at(at: Vector2i, fp: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for d in FOOTPRINT[clampi(fp, 1, 4)]:
		out.append(at + d)
	return out


func cells(c: Dictionary) -> Array[Vector2i]:
	return cells_at(c.cell, int(c.get("fp", 1)))


func occupant(cell: Vector2i, ignore: int = -1) -> int:
	for i in combatants.size():
		var c: Dictionary = combatants[i]
		if i != ignore and not c.down and cell in cells(c):
			return i
	return -1


## Can combatant i stand with its top-left cell at `at`? Returns [ok, who's in the way]:
## ok is false if a cell is not walkable or someone else is there (who = their index).
func fits(i: int, at: Vector2i) -> Array:
	var who := -1
	var ok := true
	for p in cells_at(at, int(combatants[i].get("fp", 1))):
		var o := occupant(p, i)
		if o >= 0:
			who = o
			ok = false
		elif not field.walkable(p.x, p.y):
			ok = false
	return [ok, who]


## The closest pair of cells between combatants a and b (by range): [a's cell, b's cell].
func closest(a: Dictionary, b: Dictionary, a_at = null) -> Array:
	var ac: Array[Vector2i] = cells_at(a.cell if a_at == null else a_at, int(a.get("fp", 1)))
	var best := [ac[0], b.cell]
	var best_r := 1 << 30
	for p in ac:
		for q in cells(b):
			var r := line_steps(p, q, false).x
			if r < best_r:
				best_r = r
				best = [p, q]
	return best


## Are combatants a and b next to each other (a optionally at another cell)?
func touching(a: Dictionary, b: Dictionary, a_at = null) -> bool:
	var ac: Array[Vector2i] = cells_at(a.cell if a_at == null else a_at, int(a.get("fp", 1)))
	for p in ac:
		for q in cells(b):
			if adjacent(p, q):
				return true
	return false


## Direction from a to b, from their closest cells.
## The direction from a to b for facing and attacks from behind: the original's wedges
## (GAME.OVR 0x14E38, which every facing and behind test calls), from their closest cells.
func dir_between(a: Dictionary, b: Dictionary) -> int:
	var pr := closest(a, b)
	return wedge_dir(pr[0], pr[1])


## The direction the original's facing rules use (GAME.OVR 0x14E38 from 0x13FF1, 0x1407F, 0x13DDC, 0x14D6F):
## from a's own cell to b's (DS:0x5F27 / 0x5F28, a large figure's anchor), not their closest cells
## (Combat Chat 28: the troll fight, seed 98e616ec draw 2972: the original's troll faced 5 and had turned 4,
## so PHINEAS's blow was a plain one; ours, from the closest cells, had it facing 6, turned 5, struck from behind).
func face_dir(a: Dictionary, b: Dictionary) -> int:
	var mode: Variant = GameData.game().get("curse_dir", false)
	if mode is String:
		return slope_dir(a.cell, b.cell, mode == "strict")
	if mode:
		return slope_dir(a.cell, b.cell)
	return wedge_dir(a.cell, b.cell)


## Curse's direction from one figure to another (content game.json "curse_dir"; Talonius' Curse cbtacts.pas
## DirTowardTarget, read only; Combat Chat 105): the first d, 0 (north) clockwise, whose sector holds `to`, the sectors
## cut by the slopes 106/256 and 618/256 of the x distance, each product rounded down. So a square one step east is
## north-east (618/256 of 1 rounds to 2, not under the y distance 0), as is any square at x distance 1 or 2 with a y
## distance up to its rounded slope. Every facing of Curse's fight takes it: the blow's turn, the flank count's angle, the
## attack from behind, the attacker's own facing. Seen in Curse, DOSBox: Player 124's p124c0, the original held at draw
## 3048: TYRANTHRAXUS (29,16) facing 1 after GARRET's blow from 30,16, GARRET facing 5; at 3205 DURGIN's blows from 28,17
## took his rear AC (ours, by Pool's wedges, faced him 2 and struck his front).
## Silver Blades (game.json curse_dir "strict"; Talonius' Silver Blades charhlp.pas DirTowardTarget, read only; Combat
## 180): the same sectors, but a diagonal needs the target strictly north or south and strictly east or west, so a square
## 1-2 along the row is due east / west. Casts turn by another test there (pathing.pas IsDirToward: the wedges, as ours'
## cast already does). DOSBox (save J's commander fight; lab combat180 face.py reads the combat record's facing): NESSA at
## 24,14, facing 4, threw darts at the BC TROOPER at 26,11 and turned to 1 (twice; c180mwa.log draw 62), and the struck
## trooper turned to 5; Pool's wedges, which ours ran for Silver, give 0 and 4.
static func slope_dir(from: Vector2i, to: Vector2i, strict := false) -> int:
	var dx := absi(to.x - from.x)
	var dy := absi(to.y - from.y)
	var steep := (618 * dx) >> 8
	var flat := (106 * dx) >> 8
	var north := to.y <= from.y
	var south := to.y >= from.y
	var east := to.x >= from.x
	var west := to.x <= from.x
	var slant := steep >= dy and flat <= dy
	# The diagonals' own tests (strict in Silver Blades).
	var dn := to.y < from.y if strict else north
	var ds := to.y > from.y if strict else south
	var de := to.x > from.x if strict else east
	var dw := to.x < from.x if strict else west
	var sectors := [north and steep <= dy, dn and de and slant, east and flat >= dy, ds and de and slant,
			south and steep <= dy, ds and dw and slant, west and flat >= dy, dn and dw and slant]
	for d in 8:
		if sectors[d]:
			return d
	return 0


## Range from a to b in squares, from their closest cells.
## Champions' hoopak (its 7) in condition 10: the damage drawn there (1d6 beside, 1d4 further) and thrown away, since
## condition 4 draws it again (GAME.OVR 0x10DF0; code only, as Silver Blades' 75's copy: on a d20 above 1).
func hoopak_draw(am: PartyMember, d20: int, far: bool) -> void:
	if d20 > 1 and am.has_affect(SpecialAffects.CH_HOOPAK):
		roll(1, 4 if far else 6, "%s hoopak (condition 10, replaced)" % am.name)


## Its THAC0 there too (record 0x18C = the base 0x59, then Strength's to-hit beside or Dexterity's missile to-hit further):
## the readied weapon's plus left out (the ready, 0x365C9, gives the hoopak, type 0x43 with neither flag 2 nor 4, base +
## plus). The change to the roll's need.
func hoopak_thac0(am: PartyMember, d20: int, far: bool) -> int:
	if d20 <= 1 or not am.has_affect(SpecialAffects.CH_HOOPAK):
		return 0
	var hit_60 := am.base_thac0_60 + (am.dex_missile_bonus() if far else am.strength_hit_bonus())
	return (60 - hit_60) - am.thac0


func range_of(a: Dictionary, b: Dictionary) -> int:
	var pr := closest(a, b)
	return range_between(pr[0], pr[1])


func adjacent(a: Vector2i, b: Vector2i) -> bool:
	return a != b and absi(a.x - b.x) <= 1 and absi(a.y - b.y) <= 1


## Pool of Radiance's own direction from `from` to `to` (GAME.OVR 0x14E38 with its test at
## 0x300CD, read in side chat 2): the first d (0 up, clockwise) for which `to` lies in d's
## region seen from the cell one step that way (n): up/right/down/left are 90-degree wedges
## opening out from n (north: n.y - to.y >= |to.x - n.x|), the diagonals the quarter beyond n
## (north-east: to.x >= n.x and to.y <= n.y). `to` on `from` or on n counts. The computer's
## approach steps from it (lab: Rhiannon at 29,14 went west for an orc at 25,12, which these
## wedges call west and dir_to north-west), and so do facing and attacks from behind.
static func wedge_dir(from: Vector2i, to: Vector2i) -> int:
	for d in 8:
		if in_wedge(from, to, d):
			return d
	return 0


## GAME.OVR 0x300CD: does `to` lie in direction d's region seen from `from` (see wedge_dir)?
## The regions overlap (north and north-east share the squares beyond the diagonal), so "in any
## of these wedges" is not "the first wedge is one of these".
static func in_wedge(from: Vector2i, to: Vector2i, d: int) -> bool:
	var n: Vector2i = from + DIRS[d]
	if to == from or to == n:
		return true
	match d:
		0: return n.y - to.y >= absi(to.x - n.x)
		1: return to.x >= n.x and to.y <= n.y
		2: return to.x - n.x >= absi(to.y - n.y)
		3: return to.x >= n.x and to.y >= n.y
		4: return to.y - n.y >= absi(to.x - n.x)
		5: return to.x <= n.x and to.y >= n.y
		6: return n.x - to.x >= absi(to.y - n.y)
		7: return to.x <= n.x and to.y <= n.y
	return false


## The direction (0..7) in which `to` lies from `from`, as the original works it out:
## eight sectors split at about 22.5 and 67.5 degrees.
static func dir_to(from: Vector2i, to: Vector2i) -> int:
	var dx := absi(to.x - from.x)
	var dy := absi(to.y - from.y)
	var steep := (0x26A * dx) / 0x100      # tan 67.5 * dx
	var flat := (0x6A * dx) / 0x100        # tan 22.5 * dx
	for d in 8:
		var ok := false
		match d:
			0: ok = to.y <= from.y and steep <= dy
			2: ok = to.x >= from.x and flat >= dy
			4: ok = to.y >= from.y and steep <= dy
			6: ok = to.x <= from.x and flat >= dy
			1: ok = to.y <= from.y and to.x >= from.x and steep >= dy and flat <= dy
			3: ok = to.y >= from.y and to.x >= from.x and steep >= dy and flat <= dy
			5: ok = to.y >= from.y and to.x <= from.x and steep >= dy and flat <= dy
			7: ok = to.y <= from.y and to.x <= from.x and steep >= dy and flat <= dy
		if ok:
			return d
	return 0


var step_ally := -1            # the teammate a step ran into ("ally": the screen asks ATTACK ALLY)


## Steps the active combatant one cell in direction `dir` (0..7, 0 = up, clockwise), or
## attacks whoever stands there. Returns "moved", "attacked", "fell" (brought down by a
## free attack on the way), "ally" (a teammate there: `step_ally`), "edge" (off the field: Flee?),
## "blocked", "no moves" or (Curse) "refused".
func step(dir: int) -> String:
	if active < 0:
		return "blocked"
	var c: Dictionary = combatants[active]
	var to: Vector2i = c.cell + DIRS[dir]
	if curse_view() and not c.get("quick", false):
		view_face(c)                   # MoveMenu turns it to the key first (SetCreatureFacing)
	var fit := fits(active, to)
	var other: int = fit[1]
	if other < 0 and field != null:
		for p in cells_at(to, int(c.get("fp", 1))):
			if not field.in_bounds(p.x, p.y):
				# The field's edge (ground 0, GAME.OVR 0xA413): the screen asks "Flee:" YES NO; YES runs the
				# getaway (0x13465, `player_flees`). Combat Chat 40.
				return "edge"
	if other >= 0:
		if combatants[other].team == c.team:
			# GAME.OVR 0xA54C -> 0x15193: a step onto a figure of one's own side asks "ATTACK ALLY:" YES NO (the
			# screen asks; NO goes back to the MOVE loop, the movement kept). Combat Chat 40, DOSBox (disp_kob).
			step_ally = other
			return "ally"
		if c.attacks <= 0:
			return "no attacks"
		if not sweep(active, other):
			attack(active, other)
		return "attacked"
	if not fit[0]:
		# A wall: "Blocked" (GAME.OVR 0xA466: the ground's cost, DS:0x2744, over the movement left; 0xFF a wall).
		return "blocked"
	var cost := step_cost(to, dir)
	if cost > c.moves and GameData.game().get("step_dearer_refused", false):
		# Curse (Combat Chat 81, DOSBox, the tavern brawl's poked terrain): a step dearer than the movement left is
		# refused with CAN'T GO THERE, the movement kept and the figure turned to the key's direction.
		c.dir = dir
		return "refused"
	if cost > c.moves:
		# GAME.OVR 0x12F0D: a step dearer than the movement left takes none and ends the movement (the
		# MOVE loop 0xA236 then ends: the menu without MOVE). Combat Chat 39, Player 39's p37i1: ARN, 2
		# half-moves left, pressed Home (a diagonal, 3) and the original's menu came back without MOVE.
		c.moves = 0
		return "no moves"
	var from: Vector2i = c.cell
	if curse_view() and c.get("quick", false):
		# AiMoveStep: the map shows for the party's side or a figure in view, then it turns to the step (scrolls).
		map_visible = c.team == 0 or in_view(c)
		view_face(c)
	free_attacks(active, to)
	if c.down:
		c.moves = 0
		c.attacks = 0
		return "fell"
	c.moves -= cost
	c.cell = to
	if curse_view():
		# CombatMoveCreature: a computer's step out of view first brings its old square within 2; then the new
		# square within 3 (the computer's) or 1 (a member's own MOVE), while the map shows.
		var q: Vector2i = to - view
		if c.get("quick", false) and map_visible and (q.x < 0 or q.x > 6 or q.y < 0 or q.y > 6):
			view_scroll(from, 2)
		if map_visible:
			view_scroll(to, 3 if c.get("quick", false) else 1)
	if TpDice.on:
		TpDice.log.append("pos %d:%d,%d" % [active, to.x, to.y])
	c.dir = dir
	c.received = 0
	c.turned = 0
	guard_attacks(active)
	if c.down:
		c.moves = 0
		c.attacks = 0
		return "fell"
	if stopped(c.who):
		# The step routine (GAME.OVR 0x12F0D) ends with 0x13091-0x130A2: a mover holding 0x33, 0x34 or 0x35 after the
		# guards' blows (START.EXE 0xBA:0xB73) has no movement left; its blows stay (Combat Chat 67; check 544's
		# QUICK CEDRIC, paralysed by a ghoul as he stepped, still struck).
		c.moves = 0
	if magic:
		var was_sick: bool = c.who.has_affect(CombatSpells.EFFECT_HELPLESS)
		magic.cloud_save(active, null, true)     # a step into a Stinking Cloud (GAME.OVR 0xA4ED, 0xB6E2)
		# A computer's step that leaves it sick ends its actions (EndActions: initiative 0), and the AI's move/attack loop
		# stops there, before any blow (Pool v1.3 and Curse combatai.pas AiMoveAttack's initiative test, read only;
		# DOSBox: Combat Chat 117's cv117d, Hap's lava tube, draw 1446: FAELAR stepped into AKABAR's cloud, made sick,
		# and struck nothing; ours struck the salamander next to it). A member's own MOVE: the screen ends his turn (stopped, P237).
		if not was_sick and c.who.has_affect(CombatSpells.EFFECT_HELPLESS) and (c.team == 1 or c.get("quick", false)):
			c.sick_stop = true
		magic.killcloud_check(active)     # and Curse's Cloudkill (ConsiderTerrainEffects after the step)
		magic.barrier_check(active, false)     # Pools' Blade Barrier (the same call, no save)
	acid_check(active)     # Champions' kapaks' pools (0x34D6E after the step: 0xBDE2, 0xD256)
	return "moved"


## START.EXE 0xBA:0xB73: does the figure hold one of DS:0x286C-0x286F's effects (0x33, 0x34 paralysed, 0x35
## asleep, 0x1F a cloud's nausea)? P237 (desk 2026-12-22 10:09; Combat Chat 195): the routine loops i = 1 to 4 over
## DS:0x286B + i (START.EXE file 0x17EF; the bytes 33 34 35 1F at file 0xE3B5), so a member made sick by the cloud as
## he steps by hand has his turn ended (GAME.OVR 0xA4ED the cloud, 0xA4F8 this test, 0xA507 EndActions); Talonius'
## Pool v1.3, Curse and Silver Blades combat.pas the same (IsHelpless after the step's terrain effects, read only).
## Combat Chat 67 (P129) had read three effects and let him move on.
static func stopped(m: PartyMember) -> bool:
	return m.has_affect(0x33) or m.has_affect(0x34) or m.has_affect(0x35) or m.has_affect(CombatSpells.EFFECT_HELPLESS)


## Enemies guarding next to combatant `i`'s new cell attack it (each once), in the order of the
## mover's reach-1 list, nearest first (GAME.OVR 0x12E22: 0xBA:0x2433 from the mover, as the free
## attacks), not by figure number (Combat Chat 24, Player 20's p19e6 draw 1347: a gnoll fleeing to
## 23,13 between ARN at 24,12 and CEDRIC at 24,14; CEDRIC's mace struck first, d6+2, then ARN's sword;
## the original's HOLD dump: the gnoll 10 HP, 4 after CEDRIC's blow).
func guard_attacks(i: int) -> void:
	var c: Dictionary = combatants[i]
	var near: Array[int] = []
	for j in combatants.size():
		if not combatants[j].down and combatants[j].team != c.team and touching(combatants[j], c):
			near.append(j)
	_by_distance(c, near)
	for j in near:
		var e: Dictionary = combatants[j]
		if c.down:
			return
		if e.down or e.team == c.team or not e.guarding or not touching(e, c):
			continue
		if CombatSpells.held(e.who):
			continue       # asleep or held: no strike (GAME.OVR 0x13263, see free_attacks)
		e.guarding = false
		# The guard strike (GAME.OVR 0x12E22) clears the guard flag (+7) and runs the attack routine (0x1407F) on
		# the attack counters as they stand: the round's own (0x127FB) when its turn hasn't come yet this round,
		# else what it kept when it guarded. Its turn ends (START.EXE 0xBA:0x2637: initiative, movement, guard
		# flag) only when every attack is spent (0x13FB7, 0x142AB); a target that falls with attacks left ends
		# nothing, so it keeps its movement and attacks for its own turn (Combat Chat 51, DOSBox k220 seed 33333333:
		# a troll guarding from round 9 felled LIRA as she stepped up in round 10 and later ran with its full
		# movement, draw 2636; ours had zeroed both and struck again).
		var fresh: bool = not e.get("acted", false)
		var n: int = int(e.attacks) if fresh else int(e.get("ctr", 0))     # the counters as they stand (a free blow spends them)
		if n <= 0:
			continue
		var moves: int = e.moves
		e.attacks = n
		if not fresh:
			e.second = int(e.get("ctr2", 0))
		e.guard_attacks = 0
		if curse_view():
			view_scroll(c.cell, 2)     # GuardersAttack (cbtacts.pas)
		attack(j, i)
		if fresh and e.attacks > 0:
			e.moves = moves
		elif not fresh:
			e.attacks = 0
			e.second = 0


## Free attacks on combatant `i` as it leaves its cell for `to` (see the rules above).
func free_attacks(i: int, to: Vector2i) -> void:
	var c: Dictionary = combatants[i]
	# In the order of the mover's reach-1 list (GAME.OVR 0x130AD: 0xBA:0x2433, nearest first
	# from the mover), not by figure number (Combat Chat 7, 6:1's draw 6519: DORN's long sword
	# struck the runner before BRAM's mace).
	var near: Array[int] = []
	for j in combatants.size():
		if not combatants[j].down and combatants[j].team != c.team and touching(combatants[j], c):
			near.append(j)
	_by_distance(c, near)
	for j in near:
		var e: Dictionary = combatants[j]
		if c.down:
			return
		if e.down or e.team == c.team or not touching(e, c) or touching(c, e, to):
			continue
		# A figure asleep, held, charmed by a snake or helpless strikes nobody: GAME.OVR 0x13263 skips any
		# attacker with one of the four effects of DS:0x286C (START.EXE 0xBA:0xB73) before the free and the
		# guard attacks (Player 18, p18a5 draw 11293: a goblin guard asleep struck BRAM in ours; Jeremy's P79).
		if CombatSpells.held(e.who):
			continue
		# Nor one that can't target the mover (an invisible one, unless it sees invisible): Pool v1.3's
		# MoveOpportunityAttacks and Curse's AttacksOfOpportunity ask CanAttackTarget / CanTarget next (Talonius' rebuilds,
		# read only; Combat Chat 99, Player 123's p123b0 draw 2134: invisible NESSA stepped away from a margoyle, no blow).
		if not targetable(j, i):
			continue
		# Not at its back: GAME.OVR 0x132E7 tries d = facing - 2 .. facing + 2 and asks 0x300CD whether the
		# mover lies in d's wedge from the two figures' own cells (DS:0x5F27 / 0x5F28, a large figure's
		# anchor), as 0x14E38 does; not the first wedge from their closest cells.
		var seen := false
		for k in range(-2, 3):
			if in_wedge(e.cell, c.cell, (int(e.dir) + k + 8) % 8):
				seen = true
				break
		# GAME.OVR 0x132F8: it strikes if it still has initiative this round (combat byte +3), or has taken no
		# blow (+0xF), or the mover is in front of it. Not "has had its turn" (Combat Chat 34, the spell lab's
		# sl44 and Player 32's p19c2: a figure whose turn passed while it was asleep or sick has no initiative
		# left but never acted, and ours gave it a blow at a runner from behind).
		if int(e.get("init", 0)) <= 0 and e.received > 0 and not seen:
			continue
		# GAME.OVR 0x13372: the blow uses the attack counters (record +0x113, +0x114) as they stand, the last
		# hand with any left first, and sets the hand's counter to 1 only when it is 0 (hand 2 for a figure with
		# no attacks of the first kind, record +0xA1 = 0); 0x1407F then strikes with every attack left. The
		# counters are spent only by blows: a turn's end (START.EXE 0xBA:0x2637) clears initiative, guard and
		# movement, not them, so a figure whose turn ended with attacks unspent (DONE, a walk that didn't reach,
		# a spell) strikes a leaver with all of them; ours zeroes its attacks at a turn's end, so they come back
		# from ctr here (Combat Chat 52, DOSBox k220z seed 10203040 draw 3314: ARN, fighter 7 with two blows in
		# round 18, guarding by hand, struck a troll fleeing past him twice; ours had struck once).
		var raised := false
		if e.attacks <= 0:
			raised = true
			if int(e.get("ctr", 0)) > 0:
				e.attacks = int(e.ctr)
				e.second = int(e.get("ctr2", 0))
			else:
				e.attacks = 1
				e.second = 1 if int((e.who as PartyMember).half_attacks) == 0 else 0
				e.ctr = 1
				e.ctr2 = e.second
		var moves: int = e.moves
		free_blow.emit(j, i, false)
		attack(j, i, true)
		free_blow.emit(j, i, true)
		e.moves = moves        # a free attack doesn't cost the attacker its movement
		if raised:
			e.attacks = 0      # its turn stays over (or still to come with none, as before)
			e.second = 0


## Counts an attack on `t` from `a` the way the original does (attacks received this round
## and how far they have turned it), before the attack is made.
func _note_attack(a: Dictionary, t: Dictionary) -> void:
	t.received += 1
	var diff := (face_dir(t, a) - int(t.dir) + 8) % 8
	if diff > 4:
		diff = 8 - diff
	t.turned = (t.turned + diff) % 8


## Curse's combat view (game.json curse_facing; Talonius' Curse cbtmap.pas BuildViewBuffer, ScrollView,
## CombatIconVisible, SetCreatureFacing, DisplayMapViewCentered and charhlp.pas CombatAnimateMovingIcon,
## PrintNameStringAnim, read only; Combat Chat 104): the 7x7 squares the screen shows, kept here because Curse's
## blow turns its target by it (view_turn). `view` is its top-left square; `map_visible` the original's flag
## (a turn start sets it for the party's side or a figure in view; a blow, a cast and a free attack set it).
var view := Vector2i.ZERO
var view_on := false
var map_visible := false


func curse_view() -> bool:
	return GameData.game().get("curse_facing", false)


## CombatIconVisible: any of the figure's squares in the view (`whole`: all of them). A fallen figure has none.
func in_view(c: Dictionary, whole := false, fallen_too := false) -> bool:
	if c.down and not fallen_too:
		return false
	var any := false
	for p in cells(c):
		var q: Vector2i = p - view
		var ok := q.x >= 0 and q.x <= 6 and q.y >= 0 and q.y <= 6
		if whole and not ok:
			return false
		any = any or ok
	return any


## BuildViewBuffer: moves the view's centre the least to bring `cell` within `delta` of it (255: onto it), the
## centre kept within 3..46 and 3..21.
func view_scroll(cell: Vector2i, delta: int) -> void:
	if not view_on:
		return
	var cx := view.x + 3
	var cy := view.y + 3
	var d := 0 if delta == 255 else delta
	if delta != 255 and absi(cell.x - cx) <= d and absi(cell.y - cy) <= d:
		return
	if cell.x < cx - d:
		while cell.x < cx and cx > 3:
			cx -= 1
	elif cell.x > cx + d:
		while cell.x > cx and cx < 46:
			cx += 1
	if cell.y < cy - d:
		while cell.y < cy and cy > 3:
			cy -= 1
	elif cell.y > cy + d:
		while cell.y > cy and cy < 21:
			cy += 1
	view = Vector2i(cx - 3, cy - 3)


## SetCreatureFacing's scroll: a figure not wholly in view is brought in (3) while the map shows.
func view_face(c: Dictionary, fallen_too := false) -> void:
	if view_on and map_visible and not in_view(c, true, fallen_too):
		view_scroll(c.cell, 3)


## PrintNameStringAnim and CreatureDowned: a figure not wholly in view is brought in (3), map shown or not.
func view_line(c: Dictionary) -> void:
	if view_on and not in_view(c, true, true):
		view_scroll(c.cell, 3)


## CombatAnimateMovingIcon: a spell's or missile's flight. Both ends in view: the view stays; within 6 squares of
## each other: centred between them; farther: it follows the flight and ends centred on its end. Only a flight to
## its own square isn't drawn: NextPathStep returns False without moving once at the end (pathing.pas), so a flight
## to the square next door has three third-steps and four entries (pathCount 2) and is drawn, view rule and all
## (Combat Chat 111: the lightning's bounce off the wall north of TOMAS at the finale's door, ck111, where the
## original's view at NESSA's first menu is (23,8), the flight's centre (26,11) - 3).
func view_flight(a: Vector2i, b: Vector2i) -> void:
	if not view_on or a == b:
		return
	var qa := a - view
	var qb := b - view
	if qa.x >= 0 and qa.x <= 6 and qa.y >= 0 and qa.y <= 6 and qb.x >= 0 and qb.x <= 6 and qb.y >= 0 and qb.y <= 6:
		return
	var dx := b.x - a.x
	var dy := b.y - a.y
	if absi(dx) <= 6 and absi(dy) <= 6:
		view_scroll(Vector2i(a.x + int(dx / 2.0), a.y + int(dy / 2.0)), 255)
	else:
		view_scroll(b, 255)


## Curse's turn start (combat.pas CreatureAction): the map shows for the party's side or a figure in view, and the
## view comes within 2 of the figure. The fight's first view: the party's first figure's square - 3.
func view_turn_start(c: Dictionary) -> void:
	_view_init()
	map_visible = c.team == 0 or in_view(c)
	if map_visible:
		view_scroll(c.cell, 2)


func _view_init() -> void:
	if view_on:
		return
	for f in combatants:
		if f.team == 0:
			view = (f.cell as Vector2i) - Vector2i(3, 3)     # CombatStart (combatst.pas): the party's head - 3
			break
	view_on = true


## Curse's blow (cbtacts.pas MakeAttack): its first attack since its own turn or last step, not a free one, turns
## the target to face the attacker when any of its squares is in view, else to face away; later attacks and free
## ones leave it. Then the attacker turns (both scroll as SetCreatureFacing does). Pool's rule: the first two attacks
## turn it to the attacker.
func _target_turns(a: Dictionary, t: Dictionary, free: bool) -> void:
	if not curse_view():
		if not free and t.received < 3:
			t.dir = face_dir(t, a)
		return
	_view_init()
	map_visible = true
	var seen := in_view(t)
	if not free and t.received < 2:
		t.dir = face_dir(t, a) if seen else (face_dir(t, a) + 4) % 8
	if seen:
		view_face(t)


## Combatant i attacks combatant j with all its attacks left this round, stopping when j
## falls. `free` marks a free attack (from behind, and the target doesn't turn).
func attack(i: int, j: int, free: bool = false) -> void:
	var a: Dictionary = combatants[i]
	var t: Dictionary = combatants[j]
	var am: PartyMember = a.who
	var tm: PartyMember = t.who
	var behind := free
	a.struck = true                # the attack routine 0x13C01 sets record +0x108 byte 8
	_blow_made()
	if not free:
		# Whoever it attacks becomes its target (GAME.OVR 0x14126; a free attack puts the old
		# one back, 0x13402).
		a.target = j
		# The original (GAME.OVR 0x12EDB: 0x13FF1 then 0x1407F) counts the attack, turns
		# the target to face the attacker on its first two attacks of the round, and only
		# then asks whether the attacker stands behind it (0x13DCF), so a second attacker
		# never strikes from behind (lab, side chat 2: a goblin's d20 of 16 at Rhiannon's
		# back missed against her front AC 0). The count (0x13FF1, from the attack at 0x15519)
		# was left out here from Combat Chat 3 to 10, so a melee target always turned and was
		# never struck from behind (Combat Chat 11, 4:2 seed 2468ace1 draw 2506: GRISHNAK, DORN's
		# third attacker of the round, hits his rear AC 56; a probe in the to-hit showed it).
		_note_attack(a, t)
		_target_turns(a, t, false)
		if t.received > 1 and face_dir(a, t) == t.dir and t.turned > 4:
			behind = true
	elif curse_view():
		_target_turns(a, t, true)
	# The attacker turns to its target as 0x1407F turns it (its second 0x14E38 call: attacker, target), from the two
	# figures' own cells (a large figure's anchor), not their closest cells (Combat Chat 54, Player 23's p23a4: BRAM's
	# blow at the troll on 29,12 left him facing north-east in the original, east in ours; eight attacks later his
	# turned sum was 4 there, 5 here, and the leader's arrow at draw 16203 struck him from behind only in ours; the
	# original's record held at each of the eight: facing, count and turned sum as these rules give them).
	a.dir = face_dir(a, t)
	if curse_view():
		view_face(a)
	var moves_was: int = a.moves
	a.moves = 0
	var stab := not free and _can_backstab(a, t)
	var ac: int = tm.rear_ac if behind else tm.ac
	if stab:
		# GAME.OVR 0x13DA8: a backstab (0x14D6F) strikes the target's record +0x112 less 2, its rear AC + 2
		# (Combat Chat 26: p22a2 draw 4127, a thief's 10 at BRAM, rear AC 6, missed; ours had + 4 and hit).
		ac = tm.rear_ac + 2
		if GameData.game().get("backstab_curse", false):
			ac = tm.rear_ac + 4      # Curse: the rear AC less 4 in the record's terms (IsBackstab's caller, RollAttacks)
	var bonus := 0
	if magic:
		magic.reveal(am)
		ac = magic.armour(tm, ac)
		bonus = magic.hit_bonus(am, tm)
		if CombatSpells.held(tm) and a.attacks > 0:     # the slaying blow is one of its attacks (RollAttacks)
			a.attacks = 0
			a.ctr = 0
			a.ctr2 = 0
			message.emit("%s SLAYS HELPLESS %s WITH ONE CRUEL BLOW" % [am.name, tm.name])
			_hurt(j, tm.hp + 5)
			bozaks_explode()
			return
	if magic and magic.speed_armour(tm):
		t["speed_ac"] = true
	a.erase("speed_ac")          # the attacker's record is worked out again after its attack (MakeAttack)
	var how := " (FROM BEHIND)" if behind and not stab else ""
	# The backstab's word has its dashes in all three games (GAME.OVR's "-Backstabs-" in Pool's, Curse's and Silver's;
	# seen in Silver Blades' DOSBox, Combat Chat 181: "DURGIN / -BACKSTABS- / BC TROOPER / HITTING FOR 64").
	var verb := "-BACKSTABS-" if stab else "ATTACKS"
	a["hits"] = 0     # the slot hit counts start at each attack call (GAME.OVR 0x13C14)
	while a.attacks > 0 and not t.down:
		a.attacks -= 1
		a.ctr = maxi(int(a.get("ctr", 0)) - 1, 0)
		var second: bool = int(a.get("second", 0)) > 0
		if second:
			a.second -= 1
			a.ctr2 = maxi(int(a.get("ctr2", 0)) - 1, 0)
		var need: int = am.thac0 - ac - bonus - SpecialAffects.hit_bonus(am, tm) - script_hit_mod(am)
		var d20 := roll(1, 20, "%s to hit %s%s (needs %d)" % [am.name, tm.name, how.to_lower(), need])
		if d20 > 1 and am.has_affect(SpecialAffects.SB_GIANT_SLAYING) and SpecialAffects.giant_slain(tm):
			roll(6, 6, "%s giant slaying (condition 10, replaced)" % am.name)     # Silver Blades' 75: drawn, then set again
		hoopak_draw(am, d20, false)
		need += hoopak_thac0(am, d20, false)
		var free_miss := _free_miss(t, d20)     # to-hit category 16, on every roll above 1
		if d20 > 1 and blinked(j):
			free_miss = true
		# A roll that misses a helpless target (the effects 0xBA:0xB73 tests, DS:0x286C: 51, 52, 53, 31) hits anyway
		# (GAME.OVR 0x13ED3), so one made helpless by an earlier blow of the same attack is struck (a ghoul's bite).
		var hit := (d20 != 1 and (d20 == 20 or d20 >= need) and not free_miss) or CombatSpells.held(tm)
		if not hit:
			message.emit("%s %s %s%s AND MISSES" % [am.name, verb, tm.name, how])
			continue
		var dice: Array = am.base_damage_2 if second else (am.damage_large if tm.is_large() else am.damage)
		var dmg := roll(dice[0], dice[1], "%s damage" % am.name) + int(dice[2])
		dmg = maxi(dmg, 0)
		if magic and magic.image_die(tm):
			continue
		if stab:
			dmg *= (am.thief_level() - 1) / 4 + 2
		if magic:
			dmg = magic.damage_after(am, dmg)
		var before := dmg
		dmg = SpecialAffects.weapon_damage(am, tm, am.readied_weapon(types), types, dmg, _dice, false, [],
			func(): return _save(tm, 4, 0))
		_zap(i, j, dmg)
		if dmg == 0 and before > 0 and not _zero_hit_shown():
			# Only magic (or silver) hurts it: the original reports the blow as a miss (lab: a
			# party with THAC0 1 "ATTACKS FERRAN MARTINEZ AND MISSES" round after round).
			message.emit("%s %s %s%s AND MISSES" % [am.name, verb, tm.name, how])
			continue
		message.emit("%s %s %s%s HITTING FOR %d" % [am.name, verb, tm.name, how, dmg])
		_hurt(j, dmg, SpecialAffects.blow_kind(am))
		if not second:
			# GAME.OVR 0x13EED counts hits per attack slot (DS:0x6822 + slot), from 0 at each attack
			# call (0x13C14); the rake (0x161CD) asks for two hits of the first slot, the claws: the
			# bite's hit doesn't count (Player 35's p35i7, draw 29021: a tiger's free attack on BRAM
			# hit with the bite and one claw, and the original didn't rake; ours did).
			a["hits"] = int(a.get("hits", 0)) + 1
		if not t.down:
			_on_hit_specials(i, j, second, 100 if d20 == 20 else d20)
		if am.has_affect(0x49) and not second and int(a.hits) == 2 and not t.down:
			# A tiger whose two claws both hit rakes with its rear claws: two more attacks of
			# 2d4 (GAME.OVR 0x161CD sets the second attack to 2 x 2d4 and attacks).
			message.emit("%s RAKES..." % am.name)
			if _extra_attacks(i, j, 2, 2, 4) > 0:
				# The rake runs the whole attack routine (0x1407F) with the two 2d4 attacks; a target that falls
				# with one left sends it to a new target (0x15FDF, its d-count pick at 0x160DB) before the rake
				# ends the turn (0x2637) (Player 35's p35i7, draw 29060: LIRA fell to the first rear claw, d5).
				find_target(i)
	# A figure whose own blow fells its target with attacks left keeps its movement: MakeAttack ends the turn only when
	# no attacks are left (Pool v1.3 and Curse cbtacts.pas, Talonius' rebuilds, read only). Seen in Curse (Combat Chat
	# 99, p124c0 draw 2572: GARRET's move-into kill, MOVE LEFT 24, he walks on) and in Pool (Combat Chat 101, DOSBox,
	# fixture orc3 seed 12345678: ARN, fighter 7, MOVE into an orc kills it with his first of two blows, draws 883-884;
	# MOVE/ATTACK, MOVE LEFT = 2 stays and no draw follows).
	if i == active and not free and t.down and a.attacks > 0:
		a.moves = moves_was
	if i != active and a.attacks <= 0:
		# Out of turn (a guard's strike, a free attack) with its attacks spent: that is its
		# turn for this round (GAME.OVR 0x142AB ends the attacker's turn, 0xBA:0x2637; lab:
		# Thrender, on guard, struck a goblin and didn't act again that round).
		_spend_turn(i)
	bozaks_explode()


## The sweep (GAME.OVR 0x1367D, "<NAME> SWEEPS"), tried before every blow at an adjacent
## target (the computer's attack 0xBA3C, AIM 0xA5BD, 0x154F2): when the target is of level 0
## (record 0x73 = 0: the buccaneers, the city's thugs), the attacker's attacks (its first
## weapon's, +0x113) are below its sweep level (fight record +5 = record 0x6B, START.EXE
## 0xBA:0x1003: the fighter level, record 0x98, for a character of a race, else 1), and more
## level-0 enemies stand next to it (the reach-1 list 0xBA:0x2433, nearest first) than it has
## attacks: it strikes min(that many, its sweep level) of them once each, the target first
## (swapped to the list's front), each turned to face it (0x13FF1), and its turn ends.
## Combat Chat 7, 6:1's draw 1772: DORN (fighter 5) swept the two buccaneers beside him.
func sweep(i: int, j: int) -> bool:
	var a: Dictionary = combatants[i]
	var am: PartyMember = a.who
	var tm: PartyMember = combatants[j].who
	var fighter: int = am.raw[0x98] if am.raw.size() > 0x98 else 0
	var race: int = am.raw[0x2E] if am.raw.size() > 0x2E else 0
	if CurseTraining.active() and race > 0 and race < 128:
		# Curse: the budget is the attack level, the fighter level plus the old fighter level once a changed human's
		# earlier class counts again (Talonius' Curse cbtacts.pas sweep budget and charhlp.pas RecalcStats, read only;
		# main chat 215's request): an ex-fighter 9 now magic-user 10 sweeps up to 9. Code only, not seen in a fight.
		fighter = CurseTraining.attack_level(am)
	elif GameData.game().get("sweep_warriors", false) and race > 0 and race < 128:
		# Silver Blades (P242; Talonius' Silver Blades charhlp.pas, the attack level's recalc, read only): the highest
		# of the fighter, paladin and ranger levels; an old fighter whose earlier class counts again, holding none of
		# the three now, gets 0 (the recalc takes the current levels only), so never sweeps.
		var w: int = maxi(am.level_in(2), maxi(am.level_in(3), am.level_in(4)))
		if w <= 0 and CurseTraining.old_level(am, 2) > 0 and CurseTraining.earlier(am) > 0:
			return false
		fighter = w
	var cap: int = fighter if fighter > 0 and fighter < 128 and race > 0 and race < 128 else 1
	if a.get("struck", false):
		# The cap (record +0x108 byte 5, set each round at 0x12878) is cleared at the end of every attack
		# (0x13FCC), so only a first blow of the round can sweep; later ones strike the pick (main 98's throne
		# room with MAGIC on, seed 39600002 draw 8480: DORN, one blow left after his first killed a kobold, slew
		# the held kobold of his d2 pick; ours swept the two).
		cap = 0
	var first: int = a.attacks - int(a.get("second", 0))
	if first >= cap or tm.raw.size() <= 0x73 or tm.raw[0x73] != 0 or not touching(a, combatants[j]):
		return false
	var near: Array[int] = []
	for k in combatants.size():
		if _enemy_of(a, k) and touching(a, combatants[k]):
			near.append(k)
	_by_distance(a, near)
	var low := 0
	for k in near:
		if combatants[k].who.raw.size() > 0x73 and combatants[k].who.raw[0x73] == 0:
			low += 1
	if low <= first:
		return false
	low = mini(low, cap)
	message.emit("%s SWEEPS" % am.name)
	var p := near.find(j)
	if p > 0:
		near[p] = near[0]
		near[0] = j
	for k in near:
		if low <= 0:
			break
		if combatants[k].who.raw[0x73] != 0:
			continue
		a.attacks = 1
		a.second = 0
		if not combatants[k].down:
			attack(i, k)
		low -= 1
	a.attacks = 0
	a.second = 0
	a.ctr = 0
	a.ctr2 = 0
	return true


## Figures down in the fight, not counting those that got away.
func fallen_count() -> int:
	var n := 0
	for e in combatants:
		if e.down and not e.get("fled", false):
			n += 1
	return n


## Ends combatant i's turn out of turn: no initiative left this round, guard and any
## spell being cast gone (the original's 0xBA:0x2637).
func _spend_turn(i: int) -> void:
	var c: Dictionary = combatants[i]
	c.init = 0
	c.guarding = false
	c.pending = {}
	c.moves = 0
	order.erase(i)


## Attacks a power adds (a tiger's rake, a mantis's hold): `n` rolls to hit, `count`d`size` each.
## Returns the attacks left unmade because the target fell.
func _extra_attacks(i: int, j: int, n: int, count: int, size: int) -> int:
	var am: PartyMember = combatants[i].who
	var t: Dictionary = combatants[j]
	var tm: PartyMember = t.who
	for k in n:
		if t.down:
			return n - k
		var need: int = am.thac0 - tm.ac - script_hit_mod(am)
		var d20 := roll(1, 20, "%s to hit %s (needs %d)" % [am.name, tm.name, need])
		if d20 == 1 or (d20 != 20 and d20 < need):
			message.emit("%s ATTACKS %s AND MISSES" % [am.name, tm.name])
			continue
		var dmg := roll(count, size, "%s damage" % am.name)
		message.emit("%s ATTACKS %s HITTING FOR %d" % [am.name, tm.name, dmg])
		_hurt(j, dmg)
	return 0


## What a hit does besides damage, from the attacker's standing effects (SpecialAffects):
## poison, paralysis, level drain. The original runs them per hit (GAME.OVR 0x13F49) as the
## effect category of the attack's slot + 1 (0x2B1E4): a hit from the first slot runs
## category 2 (0x44, 0x4C, 0x4D, 0x4F, 0x50, 0x55-0x57), from the second (`slot2`, the slot
## the original's attack loop uses first) category 3 (0x40-0x46, 0x4F, 0x55-0x57). (Combat
## Chat 10, Player 9's 4:21 2,11: the huge scorpion's d3 sting poisons, its d8 claws don't.)
const HIT_SLOT1 := [0x44, 0x4C, 0x4D, 0x4F, 0x50, 0x55, 0x56, 0x57]
const HIT_SLOT2 := [0x40, 0x41, 0x42, 0x43, 0x44, 0x45, 0x46, 0x4F, 0x55, 0x56, 0x57]

func _on_hit_specials(i: int, j: int, slot2: bool = false, d20: int = 0) -> void:
	var am: PartyMember = combatants[i].who
	var allowed: Array = HIT_SLOT2 if slot2 else HIT_SLOT1
	var t: Dictionary = combatants[j]
	var tm: PartyMember = t.who
	if t.down:
		return
	for type in SpecialAffects.POISON_BONUS:
		if _hit_has(am, allowed, type) and not t.down:
			# The poison routine (GAME.OVR 0x101A0): the save, and on a failure the effect goes on
			# through 0x2BD3C, not the add-effect routine 0x2C540, so no resistance (no d100s:
			# Combat Chat 10, Player 9's 4:21 2,11, LIRA's elven d100 is not drawn).
			var pb := int(SpecialAffects.POISON_BONUS[type])
			for a in tm.affects:
				if int(a.effect) == SpecialAffects.CH_OWN + 116:
					# Champions' 116 on the target (its poison helper 0x1273D; code only): a bonus under 0 becomes 0, then
					# the record's strength is added as a byte, which the save (0x350E5) reads signed: AXEL GREASE's 116
					# (save H) has strength 255, so his save vs poison is at -1 (+3 against a 65's +4).
					pb = (maxi(pb, 0) + int(a.value)) & 0xFF
					pb = pb - 256 if pb > 127 else pb
					break
			if not _save(tm, 0, pb):
				message.emit("%s IS POISONED" % tm.name)
				SpellCaster.add_affect(tm, SpecialAffects.POISONED, 0, 0, 0xFF)   # power 0xFF (GAME.OVR 0x10204; main chat 68)
				tm.hp = 0
				tm.status = PartyMember.STATUS_DEAD
				t.down = true
				message.emit("%s IS KILLED" % tm.name)
				_went_down(j)
	if am.has_affect(SpecialAffects.SB_TOUCH) and not t.down:
		# Silver Blades' cockatrice (its own 65, conditions 2 and 3: any hit; Talonius' Silver Blades effhndlr.pas
		# EffFleshToStone, read only): the target saves vs petrification (+0) or IS TURNED TO STONE. DOSBox (Combat 174,
		# Marcus' pets, combat174/sb/op/m1_6): COCKATRICE's panel, GARRET / IS TURNED TO / STONE.
		if not _save(tm, 1, 0):
			stone(j, "IS TURNED TO STONE")
	if _hit_has(am, allowed, 0x4D) and int(combatants[i].get("gripping", -1)) < 0 and not t.down \
			and tm.stats[0] < 19:
		# A giant mantis grips anyone with STR under 19 ("IS HELD FAST", GAME.OVR 0x10590).
		combatants[i]["gripping"] = j
		message.emit("%s IS HELD FAST" % tm.name)
	if not slot2 and am.has_affect(SpecialAffects.CURSE_ENGULF) and int(combatants[i].get("hits", 0)) == 2 \
			and not t.down and not _engulfed(j) and not _stirge_on(j):
		_engulf(i, j)
	# Curse's hug (effect 96, condition 2: after each hit of the first attack kind; Talonius' Curse cbtacts.pas AttackHug,
	# read only): a hit whose d20 is 18 or more (a 20 read as 100) holds the target, "<NAME> HUGS <TARGET>": immobile (58,
	# its movement 0 at once) and the attacker holds it (144). As the engulf's hold, 144 and 58 are among the effects a
	# computer-run turn strips (C8), so the hold goes at the hugger's next turn, before its 2d8 squeeze. DOSBox: Combat
	# Chat 140's tc140a (5.53's owl bears, dice 22222222, draw 199 = 18): GARRET, hugged by a guarding owl bear as he
	# stepped next to it, had no movement left (his menu came back without MOVE); ours walked him on.
	if not slot2 and am.has_affect(SpecialAffects.CURSE_HUG) and d20 >= 18 and not t.down:
		_hug(i, j)
	# Curse's touches (condition 2, after a first-kind hit; Talonius' Curse effhndlr.pas EffParalyzingTouch and
	# EffColdTouch, read only): 122 a save vs paralysation or paralysed for good (strength 255), then 123 2d8 cold, no
	# save. DOSBox: main 234's check 1047 (the dracolich, seed 11111111, draws 2871-2873: GARRET's save, then 2d8).
	if not slot2 and am.has_affect(0x100 + 122) and not t.down:
		if not _save(tm, 0, 0):
			SpellCaster.add_affect(tm, SpecialAffects.PARALYZED, 0, 0, 255)
			message.emit("%s IS PARALYZED" % tm.name)
	if not slot2 and am.has_affect(0x100 + 123) and not t.down:
		var cold := roll(2, 8, "%s cold touch" % am.name)
		if cold > 0:
			_routine_line(j, SpecialAffects.damage_words(tm.name, cold, SpecialAffects.COLD))
			hurt(j, cold, SpecialAffects.COLD)
	if _hit_has(am, allowed, 0x4C) and int(combatants[i].get("latched", -1)) < 0 and not t.down:
		combatants[i]["latched"] = j        # a stirge latches on (0x4C)
		combatants[i]["drink"] = 207 >> 4
	var paralysis := 0
	if _hit_has(am, allowed, 0x43):
		paralysis = roll(2, 8, "paralysis rounds")
	# Silver Blades' 68 is Feeblemind's mark (game.json feeblemind; CombatSpells.feeblemind), not Pool's paralysing hit.
	if _hit_has(am, allowed, 0x44) and tm.race_id != 2 \
			and int((GameData.game().get("feeblemind", {}) as Dictionary).get("effect", -1)) != 0x44:
		paralysis = 63
	if _hit_has(am, allowed, 0x45):
		paralysis = roll(1, 9, "paralysis rounds") + 10     # drider (GAME.OVR 0x10341)
	# Champions' paralysing hits (its own ids; GAME.OVR 0x12BF3, 0x13DCA; code only): 69 (the kapak's and the ghast's,
	# conditions 2 and 3: any hit) and 88 (the ghoul's, condition 2, the first kind; not on an elf, race byte 0x5A 0 or
	# 1) call 0x10BF5 with 100: Pool's 0x10246 (the save vs paralysation, "IS PARALYZED", 100 rounds at strength 12).
	if am.has_affect(SpecialAffects.CH_OWN + 69) or (not slot2 and am.has_affect(SpecialAffects.CH_OWN + 88)
			and tm.race_id > 1):
		paralysis = 100
	# The handlers (GAME.OVR 0x102F4, 0x10316, 0x10341) call 0x10246: the save (0xB0:0x43), with no test for a target
	# already held (a ghoul's bite on a member its claw paralysed is saved against), and on a failure "IS PARALYZED"
	# and the effect appended (0xB0:0x52 = 0x2BD3C runs no add-effect handlers: no racial d100, as a half-elf's
	# 0x11A3F at a spell's add, and no resistance pass).
	if paralysis > 0 and not t.down and not _save(tm, 0, 0):
		message.emit("%s IS PARALYZED" % tm.name)
		SpellCaster.add_affect(tm, SpecialAffects.PARALYZED, 0, paralysis, 12)
	for type in [0x55, 0x56]:
		if _hit_has(am, allowed, type) and not t.down:
			drain(j, 1 if type == 0x55 else 2)
	if _hit_has(am, allowed, 0x57) and not t.down:
		# A mummy's touch (GAME.OVR 0x11047): disease, no save.
		# The months are drawn only for a member not yet diseased (0x11074: effect 0x32 tested first).
		if not tm.has_affect(SpecialAffects.DISEASE) and SpecialAffects.infect(tm, roll(1, 6, "months of rot")):
			message.emit("%s IS DISEASED" % tm.name)
	if _hit_has(am, allowed, 0x4F) and not t.down:
		# Tyranthraxus's fiery blows (handler at GAME.OVR 0x10674): 2d10 more, as fire.
		var burn := SpecialAffects.element_damage(tm, SpecialAffects.FIRE, roll(2, 10, "fire"))
		if burn > 0:
			_routine_line(j, SpecialAffects.damage_words(tm.name, burn, SpecialAffects.FIRE | SpecialAffects.MAGIC))
			_hurt(j, burn, SpecialAffects.FIRE | SpecialAffects.MAGIC, true)
	if _hit_has(am, allowed, 0x50) and not t.down:
		# An ankheg's acid (0x106A7): 1d4 more.
		var acid := roll(1, 4, "acid")
		_routine_line(j, SpecialAffects.damage_words(tm.name, acid, SpecialAffects.ACID))
		_hurt(j, acid, SpecialAffects.ACID, true)


## Has `m` effect `type` among the ones this hit's category runs (`_on_hit_specials`)?
func _hit_has(m: PartyMember, allowed: Array, type: int) -> bool:
	return type in allowed and m.has_affect(type)


func _save(m: PartyMember, kind: int, bonus: int) -> bool:
	if magic:
		return magic.save(m, kind, bonus, null)
	var d := roll(1, 20, "%s saves" % m.name)
	var made := d != 1 and (d == 20 or d + bonus + m.item_save + SpecialAffects.save_bonus(m, kind) >= (m.saves[kind] if kind < m.saves.size() else 20))
	note_save(m, kind, made)
	return made


## P202: the log's line for a save (log_note); no draw, nothing on the screen.
func note_save(m: PartyMember, kind: int, made: bool) -> void:
	var w: String = SAVE_WORDS[kind] if kind >= 0 and kind < SAVE_WORDS.size() else "MAGIC"
	log_note.emit("%s %s VS %s" % [m.name, "SAVES" if made else "FAILS TO SAVE", w])


## Level drain as GAME.OVR does it (overlay 0x10D7D): LevelDrain.drain (the record keeps
## the drained levels and HP for Restoration). A figure left dead or gone falls.
func drain(j: int, levels: int) -> void:
	var t: Dictionary = combatants[j]
	var m: PartyMember = t.who
	if int(t.team) == 0:
		drained[m] = int(drained.get(m, 0)) + levels
	if not (GameData.game().get("drain_pools", {}) as Dictionary).is_empty():
		# Pools of Darkness' own drain (LevelDrain.drain_pools; Combat 246).
		for line in LevelDrain.drain_pools(m, levels, func(n: int, d: int) -> int: return roll(n, d, "drain hp")):
			message.emit(line)
		if m.status == LevelDrain.STATUS_GONE or m.status == PartyMember.STATUS_UNCONSCIOUS:
			t.down = true
		return
	var ct := ClassTables.shared(CharacterSheet.game_path) if CharacterSheet.game_path != "" else null
	if ct == null or m.raw.size() <= LevelDrain.DRAINED_HP:
		message.emit("%s IS DRAINED %s" % [m.name, "A LEVEL" if levels == 1 else "%d LEVELS" % levels])
		return
	for line in LevelDrain.drain(m, levels, ct, CharacterSheet.spells):
		message.emit(line)
	if m.status == LevelDrain.STATUS_GONE or m.status == PartyMember.STATUS_DEAD:
		t.down = true


## A thief's backstab (GAME.OVR 0x14D6F): a thief (record +0x9C) in no body armour or leather (the slot-2
## pointer +0xD4: none or item type 0x32) with no weapon or one of types 7, 8, 35-37 (+0xCC), striking a target
## already attacked more than once this round (its combat byte +0xF) from directly behind (0x14E38's direction,
## the figures' own cells, equal to the target's facing +0x9). No size test: a troll is backstabbed too. Strikes
## rear AC + 2 (0x13DA8) and damage x2 (levels 1-4), x3 (5-8)... (Combat Chat 29, seen: the troll fight seed
## 31872a7a draw 3687, PHINEAS in leather with a dagger behind a troll, roll 15; the original's fight follows the
## backstab's doubled damage through all 4329 draws. Ours had a man-sized test, took weapon type 97, any armour.)
const BACKSTAB_WEAPONS := [7, 8, 35, 36, 37]
const LEATHER_ARMOUR := 0x32

func _can_backstab(a: Dictionary, t: Dictionary) -> bool:
	var am: PartyMember = a.who
	if am.thief_level() <= 0:
		return false
	# Curse (game.json backstab_curse; Talonius' Curse cbtacts.pas IsBackstab, read only; Pool v1.3's has the armour test):
	# any armour, item type 97 as well, and not against a large figure (icon over 1). DOSBox: the Wizard's Tower stair
	# guard (5.51 8,0), bu136a, draw 126: DURGIN in plate backstabbed the dark elf lord (d20 8 hit; ours struck from behind).
	var curse := bool(GameData.game().get("backstab_curse", false))
	if not curse:
		var body := _body_armour(am)
		if body != null and body.type != LEATHER_ARMOUR:
			return false
	# Silver Blades (game.json backstab_weapons, backstab_adjacent; Talonius' Silver Blades cbtacts.pas IsBackstab, read
	# only): its own item types (none, 3, 4, 17-19) and the backstabber adjacent; as Curse's otherwise. DOSBox (Combat
	# Chat 181, save J's commander fight, a BC TROOPER's facing and flank count poked): DURGIN in plate mail with a long
	# sword (type 18) -BACKSTABS- twice (64, 48).
	var own: Array = GameData.game().get("backstab_weapons", [])
	if am.weapon != null and not own.is_empty():
		if not own.any(func(x): return int(x) == am.weapon.type):
			return false
	elif am.weapon != null and not am.weapon.type in BACKSTAB_WEAPONS and not (curse and am.weapon.type == 97):
		return false
	if curse and int(t.get("fp", 1)) > 1:
		return false
	if GameData.game().get("backstab_adjacent", false) and _pair_range(a, t) >= 2:
		return false
	return int(t.received) > 1 and face_dir(a, t) == int(t.dir)


## The least range in squares between two combatants' cells (the original's CalcDistance).
func _pair_range(a: Dictionary, b: Dictionary) -> int:
	var best := 1 << 30
	for p in cells(a):
		for q in cells(b):
			best = mini(best, range_between(p, q))
	return best


## The readied item in the body-armour slot (START.EXE 0x1847 sets record +0xD4 in list order: the last).
func _body_armour(m: PartyMember) -> GameItem:
	if types == null:
		return m.armor
	var found: GameItem = null
	for it in m.items:
		if it.readied and types.has(it.type) and types.slot(it.type) == ItemTypes.SLOT_ARMOR:
			found = it
	return found


## Ends the active combatant's turn.
func done() -> void:
	if active >= 0:
		combatants[active].moves = 0
		combatants[active].attacks = 0
		combatants[active].second = 0


# --- Computer-controlled turns ----------------------------------------------------------
# The original's computer-controlled turn (monsters, and party members on Quick), melee
# only, as documented by Pilgrim's reconstruction of the engine:
# - Each combatant keeps a movement pattern (1..6), rerolled at the start of its turn when it
#   is 0, 5 or 6, or (1-4) on a 1 in 4: d8, then d4 (on 1-7) or d2 + 4 (on 8). (Read from
#   GAME.OVR in side chat 2, 2026-11-13; this note had it the other way round.)
# - Target: it keeps its target while that one is standing; otherwise it picks one at
#   random among the enemies it has a line of sight to (walls block; figures don't), or
#   among all enemies if it sees none. No target: it guards.
# - Each action: a monster attacks a random adjacent enemy (its own target is ignored once
#   adjacent, as in the original: d count, even for one, GAME.OVR 0xB951); a party member
#   attacks its target if adjacent, else a random adjacent enemy. Lists of figures go
#   nearest first (_by_distance). With no enemy adjacent it steps towards its target: the
#   direction to the target turned by the pattern's offsets, the first of five that is free.
#   A step needs movement left at least its cost (GAME.OVR 0xB235; side chat 2 corrected
#   "the computer never spends its last half-move"). Stepping straight back counts as a failure, as does finding no step; after
#   two failures it picks a new target, after three it stops. A step can draw free attacks.
# - A combatant that cannot attack or move ends its turn guarding: the first enemy to step
#   next to it before its next turn is attacked. An unarmoured magic-user guards rather
#   than closing in.
# - At most 20 tries per turn.

const PATTERN_TURNS := [[8, 7, 6, 1, 2, 8], [8, 1, 2, 7, 6, 7], [7, 1, 8, 6, 2, 1],
	[1, 7, 8, 2, 6, 8], [8, 7, 6, 5, 4, 8], [8, 1, 2, 3, 4, 8], [8, 4, 6, 2, 8, 6]]
const CLASS_MAGE := 5


func _enemy_of(c: Dictionary, j: int) -> bool:
	return j >= 0 and j < combatants.size() and not combatants[j].down and combatants[j].team != c.team


## Can figure i attack figure j (GAME.OVR 0x13880: the effect dispatcher's category 1 on the
## target, then category 0 on the attacker, either setting DS:0x681E; Combat Chat 4): not a
## figure under Invisibility (0x19) unless the attacker sees invisible (0x18, Tyranthraxus),
## nor one under Disappearance (0x47); a vampire (0x7E) not one with a readied mirror or wooden
## holy symbol; in Curse, a blinking figure with no initiative left (blinked, below). (Pool's 0x25, the
## phase spider's blink, refuses when its fight record's +3 is above 0: not built.)
func targetable(i: int, j: int) -> bool:
	if i == j:
		return true
	var a: PartyMember = combatants[i].who
	var t: PartyMember = combatants[j].who
	if t.has_affect(0x19) and not a.has_affect(0x18):
		return false
	if t.has_affect(0x47):
		return false
	if blinked(j):
		return false
	return not SpecialAffects.repels(a, t)


## Curse: a blinking figure (0x25: the phase spiders, Blink) is out of reach once it has no initiative left this
## round, its turn over (game.json curse_blink): the can-target test refuses it and an attack roll on it misses
## (Talonius' Curse EffBlinking, conditions 1 and 16, read only: initiative 0; EndActions clears it at the turn's
## end, so a figure in its own turn still has it). Pool v1.3's handler tests the reverse (above 0): not built.
## DOSBox: 6.64's phase spiders, seed 11111111, draw 167: GARRET's 13 missed a spider that had acted (Combat Chat 119).
func blinked(j: int) -> bool:
	if j < 0 or j >= combatants.size() or not GameData.game().get("curse_blink", false):
		return false
	var t: Dictionary = combatants[j]
	if not (t.who as PartyMember).has_affect(0x25):
		return false
	var ini: int = int(t.get("init_was", 0)) if j == active else int(t.get("init", 0))
	return ini <= 0


## Line of sight between two cells: a straight line across the grid (the original's own
## line walk: the longer axis steps every cell, the shorter one when the error builds up)
## with no wall tile on it.
func can_see(a: Vector2i, b: Vector2i) -> bool:
	var dx := absi(b.x - a.x)
	var dy := absi(b.y - a.y)
	var sx := signi(b.x - a.x)
	var sy := signi(b.y - a.y)
	var cur := a
	var err := 0
	while true:
		if not field.see_through(cur.x, cur.y):
			return false
		if cur == b:
			return true
		if dx >= dy:
			cur.x += sx
			err += dy * 2
			if err >= dx:
				cur.y += sy
				err -= dx * 2
		else:
			cur.y += sy
			err += dx * 2
			if err >= dy:
				cur.x += sx
				err -= dy * 2
	return false


## Is j within `reach` squares of i with a clear line (1 = adjacent)? As the original checks
## a kept target (GAME.OVR 0xB88C-0xB8F8): from the two figures' own squares (their top-left
## cells, 0x31321 / 0x31349), not their closest cells: a clear line (0x2FF74) whose length in
## half-moves, halved, is at most the reach. (Lab, side chat 5: Brother Sean, beside a
## basilisk's second cell, picked again with a d1 at 0xB951.)
func _within(i: int, j: int, reach: int) -> bool:
	var a: Vector2i = combatants[i].cell
	var b: Vector2i = combatants[j].cell
	return line_steps(a, b).y == 1 and line_steps(a, b, false).x / 2 <= maxi(reach, 1)


## Keeps the combatant's target if it still stands and can be attacked, else picks a new one
## (GAME.OVR 0x15FDF, Combat Chat 4): first among the enemies in sight, then, if that found
## nobody, among all of them; each pass up to 20 tries of a die the size of the list, a figure
## that can't be attacked (targetable) struck off and the die rolled again (its size kept),
## until the list is empty. (Check 5's Tyranthraxus drew his d6 twice at 0x160DB: draw 794.)
## `unchecked` (the callers that pass 1 as 0x15FDF's [bp+8]: the turn loop 0xAD87 and the step loop's re-pick 0xB632):
## the second pass (all enemies) takes its pick without the can-be-attacked test 0x13880 (0x16110-0x1611F: DS:[0x6716]+6
## is set as that pass starts and cleared at the exit), so an invisible enemy can become the target there (Combat Chat
## 57, the spell matrix q30k: a kobold took the invisible BAKSHI and the action picked again; ours struck him off).
func find_target(i: int, unchecked := false, rng := -1) -> bool:
	var c: Dictionary = combatants[i]
	var keep: int = c.get("target", -1)
	if _enemy_of(c, keep) and targetable(i, keep):
		return true
	c.target = -1
	var seen: Array[int] = []
	var all: Array[int] = []
	for j in combatants.size():
		# `rng`: only those within that many squares (Curse's aimed gaze: AcquireTarget's CountTargets(range)).
		if _enemy_of(c, j) and (rng < 0 or range_of(c, combatants[j]) <= rng):
			all.append(j)
			if clear_line(c, combatants[j]).y == 1:
				seen.append(j)
	for pass_two in [false, true]:
		# Curse's aimed powers (`rng`: castTargets' forced new pick, AcquireTarget(range, 0, 1)) recount the same figures
		# in sight on the second pass: the widening to every figure (distMode 1) comes only without forceNew (Talonius'
		# Curse cbtacts AcquireTarget, read only). Combat Chat 138, DOSBox rk138g draws 2111-2113 (6.66's dinner, check
		# 1063): a hell hound with no enemy in sight drew no pick for its breath, then its d100, then the turn's pick;
		# ours picked blind for the breath.
		var blind: bool = pass_two and rng < 0
		var pool: Array[int] = (all if blind else seen).duplicate()
		if pool.is_empty():
			continue
		_by_distance(c, pool, blind)
		# Champions' YELL: for a figure with 0x5B the list builder (0x38DAD) swaps the yeller to the front, and the first
		# of the 20 tries (0x18E37) takes it without a draw.
		var to_yeller := yeller >= 0 and pool.has(yeller) and (c.who as PartyMember).has_affect(YELLED_AT)
		if to_yeller:
			pool[pool.find(yeller)] = pool[0]
			pool[0] = yeller
		if OS.has_environment("APDBG"):
			var ps := ""
			for j in pool:
				ps += " %d@%s" % [j, combatants[j].cell]
			print("   @%d find_target %d at %s seen %d pool%s" % [TpDice.calls, i, c.cell, seen.size(), ps])
		if SmartQuick.smart(self, i):
			var left: Array[int] = pool.filter(func(j): return targetable(i, j))
			if not left.is_empty():
				c.target = SmartQuick.weakest(self, i, left)
				return true
			continue
		var n := pool.size()
		var tries := 20
		while tries > 0 and n > 0:
			tries -= 1
			var k := 0 if to_yeller and tries == 19 else roll(1, n, "%s picks a target" % c.who.name) - 1
			if pool[k] < 0:
				continue
			if (blind and unchecked) or targetable(i, pool[k]):
				c.target = pool[k]
				return true
			pool[k] = -1
			if pool.all(func(j): return j < 0):
				n = 0
	return false


## The original lists figures nearest first (GAME.OVR 0x3045B builds the list of every
## figure in sight in combatant order, 0x2FB80 sorts it, then the caller keeps the ones it
## wants; read in side chat 2): the distance in half-moves (2 a straight step, 3 a diagonal
## one) between the closest cells; the sort is an exchange sort (each entry against every
## later one) that swaps when the later one is nearer, or equally near with a lower direction
## (wedge_dir from the chooser) unless that one is diagonal and the other straight.
## What goes into the sort (lab, Combat Chat 1, fitted to all 230 target picks of the kobold
## net trap): every standing figure in sight, both sides, and the chooser itself (distance 0,
## direction 0, so it moves to the front and the figures it passes change places); the caller
## then keeps the ones it wants. With no enemy in sight (`any_sight`, find_target's fallback)
## every standing figure goes in, seen or not. Side chat 6's "enemies alone" matched more
## picks than ours did then (it left the chooser out), 33 differing ties against 1 now.
func _by_distance(c: Dictionary, list: Array[int], any_sight := false) -> void:
	var me := combatants.find(c)
	var full: Array = []          # [index, distance, direction]
	for j in combatants.size():
		if combatants[j].down and j != me:
			continue
		if j != me and not (j in list) and not any_sight and clear_line(c, combatants[j]).y != 1:
			continue
		# The distance and direction come from the nearest pair of cells with a clear line between
		# them (GAME.OVR 0x3045B: each pair through 0x3FF74, the least distance kept with its pair);
		# with none clear, the nearest pair. (Combat Chat 7, 2:9: an ettin on 33,19-33,20 sees
		# Phineas at 29,12 only from its lower cell: 20, not 18.)
		var pr := closest(c, combatants[j])
		if j != me:
			var best_r := 1 << 30
			for p in cells(c):
				for q in cells(combatants[j]):
					if line_steps(p, q).y == 1:
						var r := line_steps(p, q, false).x
						if r < best_r:
							best_r = r
							pr = [p, q]
		var d: Vector2i = (pr[1] - pr[0]).abs()
		full.append([j, 2 * (maxi(d.x, d.y) - mini(d.x, d.y)) + 3 * mini(d.x, d.y), wedge_dir(pr[0], pr[1])])
	for a in range(full.size() - 1):
		for b in range(a + 1, full.size()):
			var x: Array = full[a]
			var y: Array = full[b]
			var swap: bool = y[1] < x[1]
			if y[1] == x[1] and y[2] < x[2] and not (y[2] % 2 > x[2] % 2):
				swap = true
			if swap:
				full[a] = y
				full[b] = x
	var keep := list.duplicate()
	list.clear()
	for e in full:
		if e[0] in keep:
			list.append(e[0])
	for j in keep:            # (anyone the scan left out keeps its place at the end)
		if not (j in list):
			list.append(j)


## `list` in the order GAME.OVR 0x3045B gives figures seen from a square (an area spell's aim point, 0x14A64:
## the area's figures, its target list 0x6C91 in that order): nearest first, the distance to each figure's
## nearest cell with a clear line, ties by direction as in _by_distance (Combat Chat 33, the spell lab's Slow:
## a level 1 caster's one figure is the aimed kobold, not the first in figure order).
func by_distance_from(cell: Vector2i, list: Array[int]) -> void:
	var full: Array = []
	for j in list:
		var best_r := 1 << 30
		var pr := [cell, combatants[j].cell]
		for q in cells(combatants[j]):
			if line_steps(cell, q).y == 1:
				var r := line_steps(cell, q, false).x
				if r < best_r:
					best_r = r
					pr = [cell, q]
		var d: Vector2i = (pr[1] - pr[0]).abs()
		full.append([j, 2 * (maxi(d.x, d.y) - mini(d.x, d.y)) + 3 * mini(d.x, d.y), wedge_dir(pr[0], pr[1])])
	for a in range(full.size() - 1):
		for b in range(a + 1, full.size()):
			var x: Array = full[a]
			var y: Array = full[b]
			var swap: bool = y[1] < x[1]
			if y[1] == x[1] and y[2] < x[2] and not (y[2] % 2 > x[2] % 2):
				swap = true
			if swap:
				full[a] = y
				full[b] = x
	list.clear()
	for e in full:
		list.append(e[0])


## A figure's movement for the round (GAME.OVR 0x1291E): a party figure's gets the script's
## modifier (0x6E72), added as a byte; anything outside 1-96 becomes 1.
func _round_movement(m: PartyMember) -> int:
	var mv := m.movement
	# The difficulty's modifier ([0x49D6]+0x6E4) goes by the figure's side (record +0x10E = 0, GAME.OVR 0x12932), not
	# its kind, as the to-hit's (script_hit_mod): a kobold charmed onto the party's side moves as the party (the spell
	# matrix, chs1, Combat Chat 45: a running kobold met only it and BAKSHI, both slower, and got away with no d2 at
	# draw 12881; ours tied 6 with 6).
	var side := 1 if m.is_monster else 0
	for c in combatants:
		if c.who == m:
			side = c.team
			break
	if side == 0:
		mv = (mv + party_move_mod) & 0xFF
	return mv if mv >= 1 and mv <= 0x60 else 1


## The script's to-hit modifier for an attacker (GAME.OVR 0x2BBF2).
## The to-hit routine (GAME.OVR 0x2BBEF) picks the bonus by the attacker's side (record 0x10E), not its kind: a
## charmed kobold on the party's side takes the party's (the spell matrix, chk1, Combat Chat 43: its d20 of 15 at
## draw 4323 missed in the original, hit in ours).
func script_hit_mod(m: PartyMember) -> int:
	for c in combatants:
		if c.who == m:
			return monster_hit_mod if c.team == 1 else party_hit_mod
	return monster_hit_mod if m.is_monster else party_hit_mod


## Ends combatant `i`'s turn on guard, keeping its unused attacks for a guard attack.
func guard(i: int, computer: bool = true) -> void:
	var c: Dictionary = combatants[i]
	c.moves = 0
	if computer and (c.who as PartyMember).weapon_ranged:
		# With a missile weapon the original just ends the turn: no guard.
		c.attacks = 0
		return
	c.guarding = true
	c.guard_attacks = c.attacks
	c.attacks = 0
	message.emit("%s IS GUARDING" % c.who.name)


func _ai_begin(i: int) -> void:
	var c: Dictionary = combatants[i]
	c.ai = true
	c.tries = 0
	c.last_pass = false
	c.sick_stop = false
	c.fails = 0
	c.last_step = 8
	var p: int = c.get("pattern", 0)
	# GAME.OVR 0xABF0 (read in side chat 2; ours had the d8 and the keep rule the other way
	# round): 0, 5 or 6 is always rerolled, 1-4 on a d4 of 1; d8, then 8: d2 + 4, else d4.
	if p == 0 or p > 4 or roll(1, 4, "%s keeps its pattern?" % c.who.name) == 1:
		var r := roll(1, 8, "%s pattern" % c.who.name)
		p = roll(1, 2, "%s pattern" % c.who.name) + 4 if r == 8 else roll(1, 4, "%s pattern" % c.who.name)
	c.pattern = p


# --- Turning undead ----------------------------------------------------------------------
# Clerics can try once a fight (TURN on the fight menu; quick clerics do it when undead are in sight); paladins
# never do in either game (Combat Chat 111: Talonius' Pool v1.3 and Curse combat.pas menus, combatai.pas TurnUndeadAi
# and cbtacts.pas CombatTurnUndead test only a cleric level, read only; ours had paladins from 3rd level turn, with
# the column of a cleric level 0: 10). Curse also counts an earlier cleric level (turn_earlier_cleric). As GAME.OVR 0x13965
# does it (Combat Chat 5, the graveyard's spectres roll for roll): a d12 for how many, then
# one d20 for all of them. The column is the cleric level (record 0x96): 1-8, 9 for 9-13,
# else 10. Again and again it takes, from the nearest-first list of the standing figures in
# sight (0xBA:0x2433 with no range limit), the one with the lowest undead kind (record 0x76,
# above 0; 1 skeleton, 2 zombie, 3 ghoul, 5 wight, 7 wraith, 8 mummy, 9 spectre, 10 vampire)
# not yet turned; the game's table (DS:0x447 + kind x 10 + column) gives a value: the d20
# must reach its size, or the turning stops; above 0 the figure IS TURNED (it runs), 0 or
# below it IS DESTROYED (gone, status 8). Each success spends one of the d12; a destroyed one
# gives it back while the six extra last. None: "NOTHING HAPPENS...".
const TURN_VALUES := [
	[],
	[10, 7, 4, 1, 1, 0, 0, -1, -1, -1],
	[13, 10, 7, 1, 1, 0, 0, 0, -1, -1],
	[16, 13, 10, 4, 1, 1, 0, 0, 0, -1],
	[19, 16, 13, 7, 4, 1, 1, 0, 0, -1],
	[20, 19, 16, 10, 7, 4, 1, 1, 0, 0],
	[99, 20, 19, 13, 10, 7, 4, 1, 1, 0],
	[99, 99, 20, 16, 13, 10, 7, 4, 1, 0],
	[99, 99, 99, 20, 16, 13, 10, 7, 4, 1],
	[99, 99, 99, 99, 20, 16, 13, 10, 7, 1],
	[99, 99, 99, 99, 99, 20, 16, 13, 10, 4]]


## The cleric level a figure turns at (0: no TURN). Curse's menu adds an earlier cleric level while the earlier
## class is active (combat.pas: classLevels[cleric] + oldClassLevels[cleric] x EarlierClassActive); its quick
## figures turn on an earlier cleric level above the level at the change (combatai.pas TurnUndeadAi): `quick`.
static func turn_level(m: PartyMember, quick := false) -> int:
	# Silver Blades has no turning (Talonius' Silver Blades combat.pas CombatMenu: no Turn; usedTurnUndead only zeroed,
	# combatai none, read only; DOSBox Combat 173 op/b14: cleric ALWYN's menu MOVE VIEW AIM QUICK DONE): game.json.
	if m == null or m.is_monster or not GameData.game().get("turn_undead", true):
		return 0
	var lv := m.level_in(0)
	if GameData.game().get("turn_earlier_cleric", false):
		var old := CurseTraining.old_level(m, 0)
		if quick:
			if lv == 0 and old > CurseTraining.level_at_change(m):
				return old
		else:
			lv += old * CurseTraining.earlier(m)
	return lv


## The turning table's column (CombatTurnUndead): the level 1-8 itself, 9 for 9-13, else 10. In Curse a level 1-8
## gives the current cleric level as the column, so one turning only by an earlier cleric level reads column 0:
## the table's byte before the row (the row above's column 10; Pascal's absolute array, unchecked bounds).
static func turn_column(m: PartyMember, quick := false) -> int:
	var lv := turn_level(m, quick)
	if lv >= 1 and lv <= 8:
		return m.level_in(0) if GameData.game().get("turn_earlier_cleric", false) else lv
	return 9 if lv >= 9 and lv <= 13 else 10


static func is_undead(m: PartyMember) -> bool:
	if not _turn_own().is_empty():
		return _own_byte(m, "kind_at") > 0
	return m.raw.size() > 0x9F and m.raw[0x9F] == 4


## Champions' turning (game.json turn_own; GAME.OVR 0x16021, its pick 0x1620C, the computer's test 0xC772; DOSBox, Jelek
## F14 with the Player's save E on AUTO, lab combat190/e2/kw.log: BOO BEGONE's TURN, GHAST / IS TURNED, GHOUL / IS
## DESTROYED, ZOMBIE / IS DESTROYED). An undead is a figure whose record byte 0xDA (its kind, 1-12) isn't 0. The level is
## the cleric level (0xF9), 2 more for a cleric of Majere (byte 0x5D = 2); the value is the table at DS:0x444 (read from
## START.EXE, `table_at` its unpacked image's offset) at kind x 13 + level, read flat, so a level past 12 runs into the
## next row. The pick, among the enemies in sight (nearest first) not yet turned, is the first of the highest kind at
## or under a limit (13 at first, then the kind picked): a d20 at or over the value's size turns it (value over 0:
## "IS TURNED") or destroys it ("IS DESTROYED"); under it the limit drops by one and the pick goes on among weaker
## kinds. A d12 counts the undead, as Pool's (the 6 extra for those destroyed).
static func _turn_own() -> Dictionary:
	var t = GameData.game().get("turn_own", null)
	return t if t is Dictionary else {}


static func _own_byte(m: PartyMember, key: String) -> int:
	var rec: PackedByteArray = m.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray())
	var o := String(_turn_own().get(key, "0")).hex_to_int()
	return rec[o] if o > 0 and o < rec.size() else 0


static var _own_table := PackedByteArray()

static func _own_turn_value(kind: int, level: int) -> int:
	if _own_table.is_empty():
		var gp: String = SpellTable._shared_path if SpellTable._shared_path != "" else GameData.find_game_path()
		var image := Exepack.unpack(GameData.read_bytes(gp.path_join("START.EXE")))
		var at := String(_turn_own().get("table_at", "0")).hex_to_int()
		if at > 0 and at + 256 <= image.size():
			_own_table = image.slice(at, at + 256)
	var k := kind * 13 + level
	if k < 0 or k >= _own_table.size():
		return 99
	var v: int = _own_table[k]
	return v - 256 if v > 127 else v


func _own_turn_level(m: PartyMember) -> int:
	var lv := m.level_in(0)
	if _own_byte(m, "god_at") == int(_turn_own().get("god", -1)):
		lv += int(_turn_own().get("god_levels", 0))
	return lv


## 0x1620C: the first enemy in sight (nearest first) of the highest kind at or under `limit`, not yet turned (-1: none).
func _own_turn_pick(i: int, limit: int) -> int:
	var list: Array[int] = []
	for j in combatants.size():
		var e: Dictionary = combatants[j]
		if j != i and not e.down and _enemy_of(combatants[i], j) and clear_line(combatants[i], e).y == 1:
			list.append(j)
	_by_distance(combatants[i], list)
	var best := 0
	var pick := -1
	for j in list:
		var e: Dictionary = combatants[j]
		var kind := _own_byte(e.who, "kind_at")
		if e.get("turned_undead", false) or kind <= 0 or kind <= best or kind > limit:
			continue
		best = kind
		pick = j
	return pick


func _own_turn_undead(i: int) -> void:
	var c: Dictionary = combatants[i]
	var m: PartyMember = c.who
	message.emit("%s TURNS UNDEAD..." % m.name)
	var limit := 13
	var extra := 6
	var count := roll(1, 12, "how many undead")
	var d20 := roll(1, 20, "%s turns undead" % m.name)
	var lv := _own_turn_level(m)
	var any := false
	while count > 0:
		var j := _own_turn_pick(i, limit)
		if j < 0:
			break
		var e: Dictionary = combatants[j]
		limit = _own_byte(e.who, "kind_at")
		var v := _own_turn_value(limit, lv)
		if d20 < absi(v):
			limit -= 1
			continue
		any = true
		if v > 0:
			# 0x16162 calls the take-out routine 0x352E7 with status 3: record 0x189 0 (out of play), status 3, the HP
			# kept, its square emptied. So a turned undead leaves the field at once, as one that got away: no
			# experience, and the round's end asks CONTINUE BATTLE without it (DOSBox, Combat 268's O16 arena,
			# combat268/o16o, o16o2: each IS TURNED takes the figure off the field; 66 each = the destroyed alone).
			e.turned_undead = true
			e.down = true
			e.fled = true
			(e.who as PartyMember).status = PartyMember.STATUS_RUNNING
			message.emit("%s IS TURNED" % e.who.name)
		else:
			e.down = true
			(e.who as PartyMember).hp = 0
			(e.who as PartyMember).status = LevelDrain.STATUS_GONE
			message.emit("%s IS DESTROYED" % e.who.name)
		if extra > 0:
			extra -= 1
		count -= 1
		if count == 0 and extra > 0 and v < 0:
			count += 1
	if not any:
		message.emit("NOTHING HAPPENS...")
	c.moves = 0
	c.attacks = 0


func _undead_in_sight(i: int) -> Array[int]:
	var out: Array[int] = []
	for j in combatants.size():
		var e: Dictionary = combatants[j]
		if _enemy_of(combatants[i], j) and not e.get("turned_undead", false) and is_undead(e.who) \
				and can_see(combatants[i].cell, e.cell):
			out.append(j)
	return out


func can_turn(i: int) -> bool:
	var c: Dictionary = combatants[i]
	if not _turn_own().is_empty():
		# Champions' computer (0xC772): its turns fewer than the fight's undead loads (DS:0x8859), a cleric level, and the
		# pick finding one (its limit a leftover stack byte: taken as no limit).
		return int(c.get("turns", 0)) < undead_loads and turn_level(c.who, true) > 0 and _own_turn_pick(i, 255) >= 0
	return turn_level(c.who, true) > 0 and not c.get("tried_turning", false) and not _undead_in_sight(i).is_empty()


var undead_loads := 0     # Champions: the fight's LOAD_MONs of undead records (DS:0x8859; CombatScreen sets it)
var yeller := -1          # Champions: the kender who yelled this fight (DS:0x71A7, cleared at the setup 0xFE96; yell)
const YELLED_AT := SpecialAffects.CH_OWN + 0x5B     # "wants to kill" the yeller (only the targeting reads it)


## Champions' YELL (GAME.OVR 0x33FCE, from the menu's 'Y', 0xB799; code only): the yeller is kept for the fight; then
## each figure of the other side, in the list's order, with status 0, intelligence (record 0x13) above 3, not held
## (0x37281: effects 0x33, 0x34, 0x35, 0x1F) and a failed save vs spells (type 4, +0) gets 0x5B through the effect's
## add (0x360A2: condition 9, so SIR LEBAUM's 71 too): "<NAME> WANTS TO KILL <YELLER>". The turn ends (the caller).
func yell(i: int) -> void:
	yeller = i
	var y: PartyMember = combatants[i].who
	for j in combatants.size():
		var e: Dictionary = combatants[j]
		var m: PartyMember = e.who
		if e.down or e.team == combatants[i].team or m.status != PartyMember.STATUS_OKAY \
				or (m.stats[1] if m.stats.size() > 1 else 0) <= 3 or CombatSpells.held(m):
			continue
		if _save(m, 4, 0):
			continue
		var k := reflects(j)
		var km: PartyMember = combatants[k].who
		if magic != null and magic.resists(km, YELLED_AT):
			message.emit("%s IS UNAFFECTED" % km.name)
			continue
		km.affects.append({"effect": YELLED_AT, "spell": 0, "minutes": 0, "value": 255})
		message.emit("%s WANTS TO KILL %s" % [km.name, y.name])


func turn_undead(i: int) -> void:
	var c: Dictionary = combatants[i]
	c.tried_turning = true
	c.turns = int(c.get("turns", 0)) + 1     # Champions' count (GAME.OVR 0x16061; CombatScreen._turn_offered)
	if not _turn_own().is_empty():
		_own_turn_undead(i)
		return
	var m: PartyMember = c.who
	var count := roll(1, 12, "how many undead")
	var d20 := roll(1, 20, "%s turns undead" % m.name)
	var col := turn_column(m, bool(c.get("quick", false)))
	var extra := 6
	var any := false
	while count > 0:
		var j := _turn_pick(i)
		if j < 0:
			break
		var e: Dictionary = combatants[j]
		var kind: int = clampi(int(e.who.raw[0x76]), 1, TURN_VALUES.size() - 1)
		var v: int = TURN_VALUES[kind][col - 1] if col > 0 else (TURN_VALUES[kind - 1][9] if kind > 1 else 99)
		if d20 < absi(v):
			break
		any = true
		if curse_view() and map_visible:
			view_scroll(e.cell, 3)       # CombatTurnUndead centres on each one it affects (cbtacts.pas)
		if v > 0:
			e.turned_undead = true
			e.fleeing = true
			message.emit("%s IS TURNED" % e.who.name)
		else:
			e.down = true
			(e.who as PartyMember).hp = 0
			(e.who as PartyMember).status = LevelDrain.STATUS_GONE
			message.emit("%s IS DESTROYED" % e.who.name)
		if extra > 0:
			extra -= 1
		count -= 1
		if count == 0 and extra > 0 and v < 0:
			count += 1
	if not any:
		message.emit("NOTHING HAPPENS...")   # the original's line (lab: a turn at Ferran Martinez)
	c.moves = 0
	c.attacks = 0


## 0x13B4C: the next figure to turn (-1: none).
func _turn_pick(i: int) -> int:
	var list: Array[int] = []
	for j in combatants.size():
		var e: Dictionary = combatants[j]
		if not e.down and (j == i or clear_line(combatants[i], e).y == 1):
			list.append(j)
	_by_distance(combatants[i], list)
	var best := 13
	var pick := -1
	for j in list:
		var e: Dictionary = combatants[j]
		var raw: PackedByteArray = (e.who as PartyMember).raw
		var kind: int = raw[0x76] if raw.size() > 0x76 else 0
		if e.get("turned_undead", false) or kind <= 0 or kind >= best:
			continue
		best = kind
		pick = j
	return pick


# --- Morale, fleeing and surrender -------------------------------------------------------
# As the original does it (rules as documented by Pilgrim's reconstruction; names of the
# script variables from ssi-engine; "KOBOLD SURRENDERS" seen in the lab):
# - Each computer-run figure (a monster, or an NPC/QUICK member with morale over 127) checks its morale at the start of its turn. Its morale is
#   the low 7 bits of record byte 0x84 doubled (over 102 counts as 0). If that is below
#   the share of its own HP it has lost (or 0), the side's morale is tried: the monsters'
#   remaining HP percentage against 100 - the encounter's morale (0x6DC6; the scripts use
#   99 for steady foes, 60 for skittish ones).
# - Failing both, it runs if no party member moves faster than it ("FLEES IN PANIC"),
#   otherwise surrenders if its INT is over 5 ("SURRENDERS": out of the fight, beaten).
# - Running: its whole turn goes into steps away from the party (the direction the party
#   faces, by a random one of the first two movement patterns). Reaching the edge of the
#   field it gets away ("GOT AWAY": no experience, no loot) if faster than every party
#   member, or on an even roll if as fast; otherwise "ESCAPE IS BLOCKED" and it stops
#   running. Out of movement, it fights whatever is next to it.

## The fastest figure of a side still in the fight, in whole squares (GAME.OVR 0x15103: the round's
## movement, 0x1291E, halved; Combat Chat 16, p11t1 draw 5430: a goblin guard leaving the field drew the
## d2 at 0x134C6 where ours, comparing whole movements, let it go).
func _fastest(team: int) -> int:
	var best := 0
	for c in combatants:
		if c.team == team and not c.down:
			best = maxi(best, _movement_value(c.who as PartyMember) >> 1)
	return best


## A figure's own speed for the same comparisons (morale 0xBDC4, the getaway 0x1348E): the movement
## routine's value halved.
func _speed(m: PartyMember) -> int:
	return _movement_value(m) >> 1


## The movement routine (GAME.OVR 0x1291E): the round's movement x 2 (DS:0x681A), then category 0x12: Haste
## doubles it (its handler 0xF8A6 marks the effect and ages the figure the first time), Slow halves it. So the
## speeds above are the whole movement with Haste or Slow (ours took half the movement and no Haste or Slow),
## and a hasted figure's effect is marked whenever its movement is worked out, a morale test's included (the
## spell matrix, hak1, Combat Chat 43).
func _movement_value(m: PartyMember) -> int:
	var v := (_round_movement(m) * 2) & 0xFF
	for k in combatants.size():
		if combatants[k].who == m and _stirge_on(k):
			return 0
	if magic:
		if m.has_affect(CombatSpells.EFFECT_HASTE):
			magic.haste_mark(m)
			v = (v * 2) & 0xFF
		if m.has_affect(CombatSpells.EFFECT_SLOW):
			v >>= 1
	return v


## The morale check (see above). Returns "", "flee" or "surrender".
func _morale_check(i: int) -> String:
	var c: Dictionary = combatants[i]
	var m: PartyMember = c.who
	# The arena's double (morale 0xB2) takes this same test (Combat Chat 30, main's 3:11 ready check:
	# ROLF hurt by 1 fought on in the original, draw 1021; ours had it run once hurt).
	# GAME.OVR 0x0BC97 runs for every computer-run figure with morale over 127, on either side
	# (Combat Chat 9: DIRTEN, an NPC with the party, 0x84 = 0xFF, surrenders on his first turn
	# at 4:10 9,1 and Tyranthraxus). The side's morale (0xBDA5) can hold only a monster-side
	# figure (record 0x10E != 0); the enemies' speed is the other side's (0x15103).
	# A turned figure (combat byte +0x10, set by TURN's "is turned", GAME.OVR 0x13A84) never takes the test: 0xBCC1
	# marks it running (+0x14) and prints "is forced to flee" (string 0xBC7A), each of its turns; the turn then
	# skips "flees in panic" (0xAC9F). So turned undead never surrender (Jeremy's P113: ours tested a turned GHOUL
	# at 1 HP, cornered at the field's edge, and it surrendered).
	if c.get("turned_undead", false):
		message.emit("%s IS FORCED TO FLEE" % m.name)
		return "flee"
	if m.morale < 0x80 or m.hp_max <= 0:
		return ""
	var own := (m.morale & 0x7F) * 2
	if own > 102:
		own = 0
	own = _morale_hooks(m, own)
	var lost := 100 - (m.hp * 100) / m.hp_max
	combat_morale = own       # Curse's step roll reads what the test left (_step_morale)
	if not (own < lost or own == 0):
		return ""
	var side := _morale_hooks(m, enemy_health)
	combat_morale = side
	if c.team == 1 and not (side < 100 - morale_base or side == 0):
		return ""
	if _fastest(1 - c.team) <= _speed(m):
		return "flee"
	if m.stats.size() > 1 and m.stats[1] > 5:
		return "surrender"
	return ""


## The figure's effects of category 0x11 (GAME.OVR 0x2B1E4: 0x01, 0x02, 0x0B), run by the morale test (0xBD2C on
## its own value, 0xBD7F on the side's) over the byte DS:0x6825: Bless adds 5 (0xED68), Curse takes 5 off, not
## below 0 (0xED78), a charm makes it 100 (0xF05B), so a charmed figure never runs or gives up (the spell matrix,
## chk1, Combat Chat 43: ours' charmed kobold ran at draw 2534, the original's struck).
func _morale_hooks(m: PartyMember, value: int) -> int:
	if m.has_affect(CombatSpells.EFFECT_BLESS):
		value = (value + 5) & 0xFF
	if m.has_affect(CombatSpells.EFFECT_CURSE):
		value = 0 if value < 5 else value - 5
	if m.has_affect(CombatSpells.EFFECT_CHARM):
		value = 100
	return value


## One step of a running combatant. Returns "moved", "retry", "gone", "blocked", "stop" or "end" (the turn ends).
func _flee_step(i: int) -> String:
	var c: Dictionary = combatants[i]
	var m: PartyMember = c.who
	if c.moves / 2 <= 0:
		# GAME.OVR's run loop (0xB75F) steps only while the movement is above 0; out of it, the action
		# goes on to its blow (`fleeing_was`). With one half-move left the step (0xB3B2) ends the turn
		# instead (0xBB0F: on guard, or done with a missile weapon) and the action strikes nothing
		# (Player 23's p22c4, draw 1745: a KOBOLD LEADER stopped with 1 left; ours shot DORN).
		return "stop" if c.moves <= 0 else "end"
	if not _step_morale(i):
		guard(i)
		return "end"
	var base := flee_dir if c.team == 1 else (flee_dir + 4) % 8
	# The d2 becomes the figure's pattern (GAME.OVR 0xB49A): the next turn's pattern check reads it.
	c.pattern = roll(1, 2, "%s runs" % m.name)
	var turns: Array = PATTERN_TURNS[c.pattern - 1]   # patterns 1-2 (rows 0-1)
	for k in 5:
		var dir := (base + int(turns[k])) % 8
		var off_field := false
		for p in cells_at(c.cell + DIRS[dir], int(c.fp)):
			if not field.in_bounds(p.x, p.y):
				off_field = true
		if off_field:
			if _gets_away(i):
				return "gone"
			c.fleeing = false
			c.moves = 0
			return "blocked"
		if _can_step(c, dir):
			# A step straight back is a failure too (0xB5A7), but the step is still taken.
			if (dir + 4) % 8 == c.last_step and _step_failed(i):
				return "stop"
			c.last_step = dir
			return "moved" if step(dir) == "moved" else "stop"
	# No step fits (GAME.OVR 0xB5CA, the same code as an approach; Combat Chat 5, the
	# graveyard's turned spectre): a failure, and the run goes on with a new d2 unless the
	# failures end the moving.
	if _step_failed(i):
		return "stop"
	return "retry"


## A failed step (all five directions blocked, or straight back): the pattern moves on; the
## second clears the target and picks again (none: guard), the third ends the movement.
## True: this turn's moving is over.
func _step_failed(i: int) -> bool:
	var c: Dictionary = combatants[i]
	c.fails += 1
	c.pattern = c.pattern % 6 + 1
	if c.fails > 1:
		c.target = -1
		if c.fails > 2:
			c.moves = 0
			return true
		if not find_target(i, true):
			guard(i)
			return true
	return false


## YES at a MOVE's "Flee:" (GAME.OVR 0xA43A -> 0x13465): the getaway as a running figure's, the speeds and the
## d2 on a tie; away, the member leaves the field (GOT AWAY). Blocked, the getaway prints "Escape is blocked" on
## row 24 (0x13502: 0xBA:0x1693, the routine of a step's "Blocked"; the screen shows it) and ends the member's turn
## either way (0x1350D: 0xBA:0x2637). Combat Chat 47, DOSBox (flee_k6: ARN at movement 6, kobolds 6): five d2s at
## OVR:0x134C6 came up blocked, and after each YES the next turn was a kobold's; ours kept the MOVE going.
func player_flees(i: int) -> bool:
	var away := _gets_away(i, false)
	if not away:
		var c: Dictionary = combatants[i]
		_spend_turn(i)
		c.attacks = 0
		c.second = 0
	return away


func _gets_away(i: int, say_blocked: bool = true) -> bool:
	var c: Dictionary = combatants[i]
	var m: PartyMember = c.who
	var foes := _fastest(1 - c.team)
	# GAME.OVR 0x1346F: first the list of the other side's figures in sight (START.EXE 0xBA:0x2433 with
	# range 0xFF: 0x3045B's gather, each pair of cells through 0x3FF74's clear line); with none, away at
	# once, no speeds, no dice (Player 18, p18a5 draw 10129: a goblin guard leaving Podol's field out of
	# everyone's sight; ours compared speeds and drew the d2).
	var seen := false
	for j in combatants.size():
		var o: Dictionary = combatants[j]
		if o.team != c.team and not o.down and clear_line(c, o).y == 1:
			seen = true
			break
	var away := not seen or foes < _speed(m)
	if not away and foes == _speed(m):
		away = roll(1, 2, "%s gets away?" % m.name) == 1
	if away:
		# Still counted in the fight (DS:0x6814, START.EXE 0xBA:0x23DB) until the next recount: the
		# round's end or a figure falling (CombatSpells._enemy_left; Combat Chat 7, 2:9's last ettin).
		c.away_round = round_no
		c.away_fallen = fallen_count()
		if curse_view() and map_visible:
			view_scroll(c.cell, 3)       # PutOutOfPlayWithStatus (fxengine.pas)
		c.down = true
		c.fled = true
		m.status = PartyMember.STATUS_RUNNING
		message.emit("%s GOT AWAY" % m.name)
	elif say_blocked:
		message.emit("ESCAPE IS BLOCKED")
	return away


## A step's cost in half-moves: 2, or 3 diagonally, times the ground's terrain cost (Curse's overland field: scrub,
## rocks and the river bank 2, the river 4; the figure's own square only, a large one's too; Talonius' Curse v1.3
## cbtacts.pas CombatMoveCreature, read only; main chat 193). Every other field's ground costs 1.
func step_cost(to: Vector2i, dir: int) -> int:
	var g := field.ground_cost(to.x, to.y) if field != null else 1
	return (3 if dir % 2 == 1 else 2) * g


## The computer's test of a step's cost: 2, or 3 diagonally, times the costliest ground under every cell the figure
## would cover there (a large figure's whole footprint), where the step itself spends only its top-left cell's (step_cost).
## Talonius' Curse v1.3 cbtmap.pas ProbeDirection and combatai.pas AiCanStep, read only; DOSBox: Dagger Falls' minotaurs
## (Combat Chat 120, seed 11111111, draw 107: a minotaur at 31,16 could not step W, its lower cell on rubble, cost 2).
func probe_cost(c: Dictionary, dir: int) -> int:
	var g := 1
	if field != null:
		for p in cells_at(c.cell + DIRS[dir], int(c.get("fp", 1))):
			g = maxi(g, field.ground_cost(p.x, p.y))
	return (3 if dir % 2 == 1 else 2) * g


## Could the computer step in direction `dir`? It needs more movement left than the cost.
func _can_step(c: Dictionary, dir: int) -> bool:
	var fit := fits(combatants.find(c), c.cell + DIRS[dir])
	if not fit[0]:
		return false
	# GAME.OVR 0xB235 (side chat 2): the step is allowed when the movement left is at least its
	# cost (2, or 3 diagonally); the original's computer does spend its last half-moves (lab:
	# Phineas used all 20 of his).
	var cost := probe_cost(c, dir)
	# Into a Stinking Cloud (ground 0x1E) the step costs the moves left + 1, so the computer never takes it,
	# unless the mover already has effect 0x20, 0x1E, 0x6F or 0x7D (GAME.OVR 0xB304-0xB375; Combat Chat 34:
	# the spell lab's Slums orcs walked round the cloud).
	if magic and field != null:
		var in_cloud := false
		for p in cells_at(c.cell + DIRS[dir], int(c.get("fp", 1))):     # every cell of a large figure
			if field.tile(p.x, p.y) == CombatSpells.CLOUD_GROUND:
				in_cloud = true
		if in_cloud and not _cloud_step_ok(c, cost):
			return false
		if magic.killcloud_balks(c.who, cells_at(c.cell + DIRS[dir], int(c.get("fp", 1))), bool(c.get("turned_undead", false))):
			return false
		if magic.barrier_balks(cells_at(c.cell + DIRS[dir], int(c.get("fp", 1))), bool(c.get("turned_undead", false))):
			return false
	if ai_balks_acid(c, cells_at(c.cell + DIRS[dir], int(c.get("fp", 1)))):
		return false
	# Curse's computer step needs its cost under the movement left, not equal (Talonius' Curse v1.3 combatai.pas
	# AiCanStep, read only; Combat Chat 92, h5's draws 572-574: a minotaur stopped where ours took two more steps).
	if GameData.game().get("step_cost_under", false):
		return cost < c.moves
	return cost <= c.moves


## May the computer step into a Stinking Cloud? Pool: only a mover with effect 0x20, 0x1E, 0x6F or 0x7D. Curse
## (game.json curse_stink; Talonius' Curse combatai.pas AiCanStep, read only; Combat Chat 103): also 129 or 63 (Minor
## Globe), or turned; else, for a step whose cost is under the movement left (none other is taken, and no die is
## drawn for it), a save vs poison at +0 (so a figure that made the cloud's save, coughing, 0x1E, steps in too).
func _cloud_step_ok(c: Dictionary, cost: int) -> bool:
	var m: PartyMember = c.who
	var curse: bool = GameData.game().get("curse_stink", false)
	# Silver Blades (game.json stink_step_free; Talonius' Silver Blades combatai.pas AiCanStep, read only): the cough, 63,
	# 57 and 99 (its own numbers), and a figure forced to flee.
	var free_ids: Array = GameData.game().get("stink_step_free", [0x20, 0x1E, 0x6F, 0x7D, 129, 63] if curse else [0x20, 0x1E, 0x6F, 0x7D])
	for fx in free_ids:
		if m.has_affect(SpecialAffects.own_id(int(fx))):      # Curse's 129 and 63 are its own (OWN + id)
			return true
	if not curse:
		return false
	if bool(c.get("turned_undead", false)):
		return true
	if GameData.game().has("stink_step_free") and bool(c.get("fleeing", false)):
		return true
	if cost >= int(c.moves) and not GameData.game().get("stink_step_save_any", false):
		return false     # Champions (stink_step_save_any; GAME.OVR 0xCD5D) draws the save whatever the step costs
	return _save(m, 0, 0)


## One step towards the target. Returns "moved", "retry" or "end".
## Curse's step roll (Talonius' Curse v1.3 combatai.pas AiMoveStep, read only; Combat Chat 92, h5's draws 523-524 at
## OVR:0c4ba, a minotaur's d100 before each step): before each computer-run step, with a half-move left, a figure with
## morale over 127 rolls d100; a monster steps whatever it rolls, a party-side NPC steps only when the monsters' HP
## share is at most the morale its last test left plus the roll, else its turn ends. Pool has no such roll. True: it
## may step.
func _step_morale(i: int) -> bool:
	var c: Dictionary = combatants[i]
	var m: PartyMember = c.who
	if not GameData.game().get("step_morale", false) or m.morale <= 0x7F:
		return true
	var r := roll(1, 100, "%s steps (morale)" % m.name)
	return c.team == 1 or enemy_health <= combat_morale + r


func _approach(i: int) -> String:
	var c: Dictionary = combatants[i]
	var m: PartyMember = c.who
	# A magic-user (record class byte +0x2F == 5) that isn't running never steps towards a target: GAME.OVR
	# 0xB444-0xB455 goes straight to the guard end (0xBB0F), armour or not (Combat Chat 38, Player 36's p36e1:
	# YARASH stood all fight in 7:23 in the original, a HOLD at draw 2218 showed his +3 at 6 and +6 at 24; ours
	# walked him 8 squares because his items count as armour here).
	if c.moves / 2 <= 0 or not _step_morale(i) or m.class_id == CLASS_MAGE:
		guard(i)
		return "end"
	# The base direction is GAME.OVR 0x14E38's (called at 0xB47D): from the mover's own square
	# to the target's (their positions 0x5F27/0x5F28; a large figure's first cell), not between
	# their nearest cells (Combat Chat 7, the troll fight: Brother Sean at 28,14 went NE for a troll
	# on 24,10-24,11, its own square NW of him, where ours aimed W at 24,11).
	var pair := [c.cell, combatants[c.target].cell]
	var base := wedge_dir(pair[0], pair[1])
	# Curse's approach aims by the eight sectors (dir_to; Talonius' Curse v1.3 combatai.pas AiMoveStep calls
	# cbtacts.pas DirTowardTarget, read only; Combat Chat 92, h5's draw 574, DOSBox held at 572 with the arena and the
	# figures read: a minotaur at 34,16 for a target at 26,12 aimed north-west, all five tries blocked, it stayed;
	# Pool's wedges said west and ours stepped south).
	if GameData.game().get("approach_sectors", false):
		base = dir_to(pair[0], pair[1])
	# Pattern p is row p - 1 (the original's table at DS:0x02AE, read in side chat 2: pattern p
	# takes bytes p * 5 + 1 .. p * 5 + 5; ours read the row of p + 1).
	var turns: Array = PATTERN_TURNS[c.pattern - 1]
	var k := 0
	while k < 5 and not _can_step(c, (base + int(turns[k])) % 8):
		k += 1
	var dir := (base + int(turns[k])) % 8
	if OS.has_environment("APDBG"):       # lab: APDBG=1 prints each computer step's choice
		var tried := ""
		for kk in k:
			var dd := (base + int(turns[kk])) % 8
			var f := fits(i, c.cell + DIRS[dd])
			tried += " d%d:%s/%d" % [dd, f[0], f[1]]
		print(tried)
		print("   @%d approach %d at %s target %d at %s base %d pattern %d k %d dir %d last %d fails %d moves %d pair %s" % [TpDice.calls, i, c.cell, c.target, combatants[c.target].cell, base, c.pattern, k, dir, c.last_step, c.fails, c.moves, pair])
	if k == 5 or (dir + 4) % 8 == c.last_step:
		c.fails += 1
		c.pattern = c.pattern % 6 + 1
		if c.fails > 1:
			c.target = -1
			if c.fails > 2:
				c.moves = 0
				return "retry"
			if not find_target(i, true):
				guard(i)
				return "end"
	if k == 5:
		return "retry"
	c.last_step = dir
	var what := step(dir)
	return "moved" if what == "moved" else "end"


## Space at a computer turn's opening poll (GAME.OVR 0xBB81, from 0xABDC): every party member that isn't an NPC
## (record +0x84 below 0x80) and whose status isn't 1 comes off QUICK (+0x10F = 0); if the one whose turn it is
## is no longer on QUICK, the computer turn ends there (0xACC6 -> 0xADBD: no morale, no action; its +0x108 byte 3
## = 20 keeps its turn) and it takes the same turn by hand, with no new order pick (Combat Chat 52: Player 48's
## p45i5, the original's ELWEN had her menu at draw 990, the RNG state the Player's log shows there, where ours ran
## her by the computer). True when the turn went to the menu (next_turn gives it back: handed_back).
func hand_back() -> bool:
	for k in combatants.size():
		var o: Dictionary = combatants[k]
		var w: PartyMember = o.who
		if o.team == 0 and not w.is_monster and (not (w.npc >= 128 or w.script_team == 0x80) or o.get("led", false)) \
				and w.status != 1:
			o.quick = false
			set_record_quick(w, false)       # GAME.OVR 0xBC26
	var c: Dictionary = combatants[active]
	if c.team != 0 or c.get("quick", false):
		return false      # a monster's or an NPC's turn goes on (the original restarts it, drawing nothing)
	handed_back = active
	return true


## One action of a computer-controlled turn. Returns false when the turn is over.
## Lab (PlayBot): a player's call for a computer-run party member at the start of its turn:
## party_judge(combat, i) returns "flee" to run for the edge, as a player would.
static var party_judge: Callable


## The original's key poll in a computer-run turn (GAME.OVR 0xBB81: at the turn's opening, 0xABDC; each time round
## the turn loop, 0xAD6C; before each step, 0xB409). If a key waits it reads it with the get-key, which drains every
## key waiting and keeps the last byte (START.EXE 0x899:0x59; an extended key's 0 is followed by a second read), then
## acts on that byte alone: 0x32 (Alt-M, or 2) switches MAGIC (DS:0x6E30) with its note; 0x20 (Space, or Alt-D) takes
## every party member off QUICK (hand_back, read here as control_pending); 0x2D (Alt-X, or -) only with the debug
## parameter (0x1638E); anything else is gone. The keys typed before the fight's first menu (key_queue) are drained with
## the rest (main chat 131, DOSBox at check 84's goblins with the BIOS buffer watched: three Q repeats waiting, RHIANNON
## QUICK at her menu, the poll at her turn's opening took the other two and DARKSTAR's menu waited; ours took one a poll
## and the third made DARKSTAR QUICK).
func poll_keys() -> void:
	var b := -1
	for ev in key_queue:
		var q := KeyBurst.dos_byte(ev)
		if q >= 0:
			b = q
	key_queue.clear()
	if typed.has_key():
		b = typed.take_byte()
	if b == 0x32:
		magic_on = not magic_on
		magic_note.emit("MAGIC ON" if magic_on else "MAGIC OFF")
	elif b == 0x20:
		control_pending = true


func ai_act() -> bool:
	if active < 0:
		return false
	var c: Dictionary = combatants[active]
	if c.get("fell", false) and not c.down:
		return false        # fell in its own turn and stood up again (a wild boar fighting on): the turn is over
	if c.down:
		if not c.get("ai", false) and c.get("quick", false):
			# Down at its own menu (ready_downed) and put on QUICK: the computer turn's opening still draws the pattern
			# (0xABF0) before it stops (DOSBox, Combat Chat 62, sw_kob: the dead BAKSHI's d8 and d4, draws 2046-2047).
			_ai_begin(active)
		return false
	if c.get("ai", false):
		# The turn loop's poll (0xAD6C) and the step's (0xB409): each further step or blow reads the keys waiting.
		poll_keys()
		if control_pending:
			control_pending = false
			if hand_back():
				return false
	if not c.get("ai", false):
		var magic_was := magic_on
		poll_keys()
		if magic_was != magic_on:
			return true      # its note holds the turn (the screen waits for it), then the opening goes on
		# Lab (`magicat=<draw>`): the original read the replay's Alt-M at this turn's opening poll
		# (GAME.OVR 0xABDC calls 0xBB81, before the item and spell weighing).
		if not magic_at_draws.is_empty() and TpDice.on and TpDice.calls >= magic_at_draws[0]:
			magic_at_draws.pop_front()
			magic_on = true
		if not control_at_draws.is_empty() and TpDice.on and TpDice.calls >= control_at_draws[0]:
			control_at_draws.pop_front()
			control_pending = true
		if control_pending:
			control_pending = false
			if hand_back():
				return false
		c.powers_done = false
		if _stirge_drink(active):
			c.ai = true
			return false
		_ai_begin(active)
		_turn_start_powers(active)
		if c.down:
			return false
		if c.get("drank", false):
			c.drank = false
			return false
		# The original's QUICK never bandages (lab, side chat 2: Bakshi lay dying through the
		# rest of the orc fight while Thrender and Brother Sean fought on). The bot still does,
		# as a player would from the DONE menu (party_judge is its hook).
		var smart := SmartQuick.smart(self, active)
		if c.team == 0 and (party_judge.is_valid() or quick_bandages or smart) and bandage():
			return false
		_engulf_strip(active)
		var morale := _morale_check(active)
		if c.team == 0 and party_judge.is_valid() and party_judge.call(self, active) == "flee":
			morale = "flee"
		elif SmartQuick.applies(self, active) and morale == "" and SmartQuick.hopeless(self):
			morale = "flee"
		if morale == "surrender":
			var sm: PartyMember = c.who
			c.down = true
			c.surrendered = true
			# The panel keeps what it showed as the turn began (Jeremy's P105; DOSBox prayer_kob5: "KOBOLD
			# SURRENDERS" under HITPOINTS 3, no status line): the HP is kept here for it.
			c.surrender_hp = sm.hp
			sm.status = PartyMember.STATUS_UNCONSCIOUS
			sm.hp = 0
			# Counted among the enemies left until the next recount, as one that got away
			# (CombatSpells._enemy_left).
			c.surrender_round = round_no
			c.surrender_fallen = fallen_count()
			if curse_view() and map_visible:
				view_scroll(c.cell, 3)       # PutOutOfPlayWithStatus (fxengine.pas)
			message.emit("%s SURRENDERS" % sm.name)
			return false
		# After its morale check (a goblin that surrendered drew nothing more) the original's
		# computer turn weighs its items with d7 tries (GAME.OVR 0xAFA4), then turning undead
		# (0xADC3), then its spells with d7 tries (0xB105; the d7 is drawn even with nothing
		# memorized).
		var spell_d7 := -1
		var item_d7 := roll(1, 7, "%s weighs an item" % c.who.name)
		if magic and not (smart and SmartQuick.order(self, active) in [SmartQuick.NOSPELL, SmartQuick.MELEE]) \
				and magic.ai_use_item(active, item_d7):
			return false
		# A spell begun last turn goes off now (GAME.OVR 0xACEE, after the item weighing).
		if magic and magic.resolve_pending(active):
			return false
		c.fleeing = morale == "flee" or c.get("turned_undead", false)
		if c.team == 0 and not c.get("turned_undead", false) and can_turn(active):
			turn_undead(active)
			return false
		spell_d7 = roll(1, 7, "%s weighs a spell" % c.who.name)
		# A runner (morale, or turned: "IS FORCED TO FLEE") still weighs and casts its spells; only a turn without a
		# spell sends it on its way (Talonius' Pool v1.3 and Curse combatai.pas CombatAiControl, SelectSpellToCast, read
		# only; DOSBox, Combat Chat 118: Yulash's marauders, seed 33333333, draw 616, a turned FAELAR's spell picks; the
		# cultists at 2,8, seed 22222222, draw 1160, a fleeing CULTIST's nine picks of its one spell).
		if c.fleeing and not c.get("turned_undead", false):
			message.emit("%s FLEES IN PANIC" % c.who.name)
		if smart and SmartQuick.order(self, active) in [SmartQuick.NOSPELL, SmartQuick.MELEE]:
			pass                       # B3: this one doesn't cast
		elif smart and (SmartQuick.heal(self, active) or
				(SmartQuick.order(self, active) != SmartQuick.HEAL and SmartQuick.cast(self, active))):
			return false
		elif magic and not smart and magic.ai_cast(active, spell_d7):
			return false
		# The weapon choice (GAME.OVR 0xBF8A) comes here, after the item, TURN and spell weighing (0xAD62; Combat
		# Chat 39, seen in DOSBox: BAKSHI on QUICK, a kobold next to him, threw his readied Javelin of Lightning
		# where ours had readied his sword at the turn's start and had no item left to use).
		choose_weapon(active)
		if not find_target(active, true):
			guard(active)
			return false
		# Curse (game.json quick_bandage): a computer-run figure of the party's side, a target found, first bandages the
		# first dying member and its turn ends (Talonius' Curse combatai.pas AiMoveAttack, charhlp.pas BandageDying, read
		# only; seen in DOSBox by main chats 178-179, and Combat Chat 116's tr116a: the trolls' swamp from the Player's
		# p93o1/k1_door, NESSA's QUICK turn after ALWYN fell dying drew nothing after its spell weighing, draw 2398).
		if c.team == 0 and GameData.game().get("quick_bandage", false) and bandage():
			return false
		# The action (GAME.OVR 0xB6FC) runs the powers category (0x0E: breath, spit) before a
		# runner's steps too (Combat Chat 8: Tyranthraxus failed his morale and breathed, seed
		# 12345678 draw 1216; ours ran).
		if c.get("fleeing", false) and c.moves > 0:
			c.powers_done = true
			_act_powers(active)
			if c.down or (c.moves <= 0 and c.attacks <= 0):
				return false
		if c.get("fleeing", false):
			# The runner's line ("IS FORCED TO FLEE", "FLEES IN PANIC") shows for its time with the turn
			# box up, then the first step (DOSBox tu_spec5, Combat Chat 49's frames): the step comes at
			# the next call, after the screen's message pause. No dice move.
			return true
	if c.get("fleeing", false):
		var fr := _flee_step(active)
		if fr == "moved" or fr == "retry":
			return true
		c.fleeing_was = fr == "stop" and c.moves <= 0
		c.fleeing = false
		if fr == "end":
			guard(active)
			return false
		if fr == "gone" or fr == "blocked" or c.down:
			c.moves = 0
			c.attacks = 0
			return false
	# Out of movement while running, it strikes an enemy within reach at once (GAME.OVR
	# 0xB75F-0xB958: the action's run loop, then the blow's d-count pick; no target pick:
	# Combat Chat 5, the graveyard's turned spectre).
	var ran_out: bool = c.get("fleeing_was", false)
	c.fleeing_was = false
	while true:
		if c.get("sick_stop", false):
			c.sick_stop = false
			return false
		c.tries += 1
		if c.tries > 20 or c.down:
			if c.get("last_pass", false):
				return false
			guard(active)
			# Curse: the pass that ends the round at the limit still seeks a blow, as the next pass would (Talonius'
			# Curse AiMoveAttack, read only: FinishRound, then the pick from those in range; DOSBox: 6.64's spiders,
			# seed 11111111, draw 375, FAELAR's 21st d2 pick). Pool's loop reads the same in Talonius' Pool v1.3: not
			# built for Pool (unseen there). Ours' guard spends the attacks, so a good last pick strikes nothing (not seen).
			if c.down or not GameData.game().get("ai_last_pass", false):
				return false
			c.last_pass = true
		# The original's turn loop (GAME.OVR 0xAD72) finds a target first each time round
		# (0x15FDF: kept if it still stands, else a new pick); ours did only when nothing was in
		# reach (lab, side chat 5: Darkstar's dart killed its kobold mid-volley, and the next
		# dart's d17 target pick was missing).
		if c.get("last_pass", false) and not _enemy_of(c, c.get("target", -1)):
			c.guarding = false      # FinishRound again on initiative 0: the turn just ends (see the empty reach below)
			return false
		if not ran_out and not _enemy_of(c, c.get("target", -1)) and not find_target(active, true):
			guard(active)
			return false
		ran_out = false
		# Once an action (GAME.OVR 0xB6FC dispatches category 0x0E before its own loop of steps
		# and blows): at the turn's first step or blow and again after a kill (Combat Chat 8:
		# ours checked Tyranthraxus's breath before every step; seed 2468ace1 draw 910).
		if c.moves > 0 and _enemy_of(c, c.get("target", -1)) and not c.get("powers_done", false):
			c.powers_done = true
			_act_powers(active)
			if c.down:
				return false
			if c.moves <= 0 and c.attacks <= 0:
				return false
		var m: PartyMember = c.who
		var shooting: bool = m.weapon_ranged and m.missile_ready
		var reach: int = m.missile_range if shooting else 1
		var t: int = c.get("target", -1)
		# A monster strikes a random enemy within reach (d count, even for one; GAME.OVR
		# 0xB951); a party member its own target if in reach, else a random one. (Checked roll
		# for roll in side chat 2, with the target lists nearest first.)
		if not _enemy_of(c, t) or combatants[t].team == 0 or not _within(active, t, reach):
			t = -1
		# Curse: a kept target it can't target now (a blinked phase spider, its turn over) is not struck; a pick from
		# those in reach follows (Talonius' Curse AiMoveAttack: CanTarget before the range test, read only; DOSBox: 6.64's
		# spiders, seed 11111111, draw 1582: ALWYN's d2 after the second pass's unchecked pick).
		elif blinked(t):
			t = -1
		if t < 0:
			# The ones to pick from: every enemy within reach, clear shot or not (GAME.OVR
			# 0xB90F, the same count as for spells; lab: Phineas's darts had four to pick
			# from where ours saw three). The target kept above needs a clear shot (0xB8DF).
			# A missile's list holds only figures in sight (lab, side chat 5: in the kobold caves
			# the original's count left out the one kobold in range behind a wall; START.EXE
			# 0x2433 counts the in-sight list 0x3DB:0x3E builds).
			var near: Array[int] = []
			for j in combatants.size():
				if _enemy_of(c, j) and (touching(c, combatants[j]) if reach <= 1 else
						range_of(c, combatants[j]) <= reach and clear_line(c, combatants[j]).y == 1):
					near.append(j)
			if near.is_empty():
				if c.get("last_pass", false):
					# Curse: with nothing in reach the last pass ends the round once more (Talonius' Curse AiMoveAttack:
					# the target hunt's step or FinishRound, read only); its guard set initiative 0, so this FinishRound
					# only ends the turn (EndActions clears the guard): no guard strike follows. DOSBox: the Wizard's
					# Tower wyverns (5.51 4,10), wy135c's keys, draw 213: the wyvern at 25,14, at its 20-pass end in
					# round 1, made no strike on DURGIN stepping to 26,13 (ours struck). Pool v1.3 reads the same; Pool's
					# loop has no last pass here (unseen there).
					c.guarding = false
					return false
				if not find_target(active):
					guard(active)
					# The guard (0xB948 -> 0xBB0F) leaves the action's "going on" flag set, so the action returns
					# "not done" and the turn loop (0xAD72) picks once more (0xAD87, unchecked) before its own guard
					# ends the turn (movement 0 now): an invisible enemy costs the figure two more draws and becomes
					# its target (Combat Chat 58, the spell matrix q30k: draws 1898-1899).
					find_target(active, true)
					# That turn loop's guard (FinishRound) finds the initiative the first guard's turn end set to 0 and
					# only ends the turn (EndActions: initiative, movement, guard): the figure isn't guarding, though
					# "IS GUARDING" showed (Combat Chat 100, Player 123's p123b0: the original's record at draw 600 held
					# guard 0, initiative 0, movement 0 and its attacks for margoyles 13, 20, 26 and 31, which had guarded
					# so in ours; the guard struck DURGIN at draw 2934 in ours only. Pool v1.3 and Curse combatai.pas
					# CombatAiControl, AiMoveAttack and FinishRound alike, read only).
					c.guarding = false
					return false
				if SmartQuick.applies(self, active) and ((not shooting and SmartQuick.hurt(self, active))
						or SmartQuick.stays(self, active)):
					guard(active)          # hurt, or ordered to HOLD / HEAL: it doesn't walk up (SmartQuick)
					return false
				var r := _approach(active)
				if r == "moved":
					return true
				if r == "end":
					return false
				continue
			_by_distance(c, near)
			if SmartQuick.smart(self, active):
				t = SmartQuick.weakest(self, active, near)
			else:
				t = near[roll(1, near.size(), "%s picks who to hit" % c.who.name) - 1]
				# Curse: a pick neither next to it nor one it can target (a blinked phase spider) is no blow; the turn
				# loop goes round again (Talonius' Curse AiMoveAttack: in range when the distance is 1 or CanTarget,
				# read only; DOSBox: 6.64's spiders, seed 11111111, draws 355-375: FAELAR's 21 d2 picks, no shot).
				if blinked(t) and not touching(c, combatants[t]):
					if c.get("last_pass", false):
						return false
					continue
			if OS.has_environment("APDBG"):
				var ns := ""
				for j in near:
					ns += " %s@%s" % [combatants[j].who.name, combatants[j].cell]
				print("   @%d hit list%s" % [TpDice.calls, ns])
			if shooting and not m.weapon_ranged_melee and enemy_adjacent(active):
				# Someone is next to it: it changes weapons (GAME.OVR 0xB9B8 -> 0xBF8A) and the action stops "not done"
				# with its attacks and movement kept ([bp-2] = 1), so the turn loop (0xAD72) finds a target (0x68:0x89,
				# kept while it stands) and runs the action again (0xADA6): the powers, the last step and failed steps
				# cleared, and with the melee weapon a pick from those in reach and the blow (main chat 138, DOSBox: the
				# throne room, seed 3960000a, draws 15134-15136: a KOBOLD LEADER with a bow stepped next to PRINCESS
				# FATIMA, picked from five in bow range, changed weapons, picked from the one in reach and struck; ours
				# ended its turn there, as since Combat Chat 4).
				choose_weapon(active)
				c.powers_done = false
				c.last_step = 8
				c.fails = 0
				if not _enemy_of(c, c.get("target", -1)) and not find_target(active, true):
					guard(active)
					return false
				continue
		if OS.has_environment("APDBG"):
			print("   @%d strike %s t %d attacks %d moves %d" % [TpDice.calls, c.who.name, t, c.attacks, c.moves])
		if c.attacks <= 0:
			return false
		c.target = t
		if curse_view():
			view_scroll(c.cell + DIRS[face_dir(c, combatants[t])], 2)     # AiMoveAttack, in range (combatai.pas)
		if sweep(active, t):
			# The sweep ends the action loop (0xB6FC) as "not done", so the turn loop (0xAD72)
			# finds a target once more (kept if the last one swept still stands, else a pick:
			# 6:1's d23 at draw 3563) before the turn ends (initiative 0: 0xBB0F).
			c.moves = 0
			if not _enemy_of(c, c.get("target", -1)):
				find_target(active, true)
			return false
		var moves_left: int = c.moves
		if shooting:
			shoot(active, t)
		else:
			attack(active, t)
		c.moves = 0
		if c.attacks <= 0 or not combatants[t].down:
			c.attacks = 0
			return false
		# The target fell with attacks to spare: the original's attack loop (GAME.OVR 0x13C01)
		# ends the turn (0xBA:0x2637, which clears the movement) only when no attacks are left, so
		# the turn loop goes on with the movement it had: a new target, the powers (a breath
		# check), a step and the next blow (Combat Chat 8: Tyranthraxus after BRAM fell, seed
		# 2468ace1 draw 907).
		c.moves = moves_left
		c.powers_done = false
		# The turn loop calls the action (0xB6FC) again, and the action starts by clearing the last step
		# (DS:0x443C = 8) and the failed steps (0x443D = 0) (main chat 137: the throne room, BRAM hasted).
		c.last_step = 8
		c.fails = 0
		return true
	return false


# --- Monsters' powers outside the blow itself ---------------------------------------------
# The standing effects GAME.OVR runs at set moments (SpecialAffects has the full list):
# at the start of the fight (category 8), of each round (19), of a computer-run turn (14),
# and when a figure goes down (13).

func _dice(count: int, size: int) -> int:
	return roll(count, size, "power")


## Tyranthraxus (0x59; handler GAME.OVR 0x110EB, Combat Chat 4; read again in Combat Chat 8). The
## handler looks at DS:0x6822, which is the attack's d20 (0x2BBBF; 20 counts 100), as the attacker's
## and the target's earlier to-hit handlers left it (0x19 and 0x47 take 4), and the round counter
## DS:0x6DE3: with the counter 0 (ours' round 1) and that value 0 it clears bit 0x10 of the effect's
## power; otherwise, with the bit clear, the attack misses and the bit is set. A natural 1 runs no
## handlers. The fight's setup (0xE461 sets 0x6822 = 0, then category 8 runs 0x59 for each figure,
## 0xE536) clears the bit, so the first attack on him that rolls above 1 misses. Player 6's seed
## 2468ace1, draw 860: BRAM's 11 missed in the original (Combat Chat 4 had read 0x6822 as "another
## to-hit change" and cleared the bit through round 1).
func _free_miss(t: Dictionary, d20: int) -> bool:
	if d20 <= 1:
		return false
	var tm: PartyMember = t.who
	for a in tm.affects:
		if int(a.effect) != 0x59:
			continue
		var v := 100 if d20 == 20 else d20
		if tm.has_affect(0x19) or tm.has_affect(0x47):
			v -= 4
		if round_no <= 1 and v == 0:
			a.value = int(a.value) & 0x0F
			return false
		if (int(a.value) & 0x10) == 0:
			a.value = int(a.value) | 0x10
			return true
		return false
	return false


## The fight's setup (GAME.OVR 0xE400): DS:0x6822 = 0, then category 8 for every figure; for 0x59
## that clears its bit (see _free_miss).
func _setup_free_miss() -> void:
	for c in combatants:
		for a in (c.who as PartyMember).affects:
			if int(a.effect) == 0x59:
				a.value = int(a.value) & 0x0F


## Adds a condition the way the original's add-effect routine (GAME.OVR 0x2C540) does:
## immunities first, then the save; "IS UNAFFECTED" when either stops it.
func _afflict(j: int, effect: int, rounds: int, saved: bool, words: String, value := 12) -> void:
	var tm: PartyMember = combatants[j].who
	# The effect goes on through the add-effect routine (GAME.OVR 0x2C540), saved or not, which runs
	# the race handlers for any effect: a half-elf draws its d100 even for fear's weakening
	# (Player 5's request, Combat Chat 7: ELWEN at Tyranthraxus, draw 743).
	var blocked := SpecialAffects.blocks(tm, effect, func(): return roll(1, 100, "resists"))
	if blocked or saved:
		message.emit("%s IS UNAFFECTED" % tm.name)
		return
	SpellCaster.add_affect(tm, effect, 0, rounds, value)
	# The add-effect routine's line (0x2C617) shows the effect's sparkles on the figure while it is up; "is unaffected"
	# is printed plainly (DOSBox at speed 6, Combat Chat 68: check 543's mummies, RHIANNON / IS PARALYZED / WITH FEAR
	# with the sparkles on her 1.79 s, no hold after; the UNAFFECTED lines 1.18 s, nothing on the field).
	var was := fx_subject
	fx_subject = j
	message.emit("%s %s" % [tm.name, words])
	fx_subject = was


func _battle_start_powers() -> void:
	# Curse's condition 22 (below) runs over the whole party list, so the members kept off the field (down, dying or
	# dead as the fight starts, a duel's onlookers) get effect 138's Invisible too, and keep it: no attack or end pass
	# takes it off them. Combat Chat 145, DOSBox mb143a (main 239's Mogion (b), ALIAS dead with 138 in his .FX): after
	# the two fights his .FX held 25/219 and 25/231 (one per fight, 12 minutes apart); ours none (chk_mb). Curse's
	# AddEffect always appends (fxengine.pas), so a second fight adds a second record.
	# Champions' red dragon's 82 runs in conditions 8 (the setup, figure by figure) and 24 (every figure, before round
	# 1): two passes (_dragon_awe).
	for pass_no in 2:
		for i in combatants.size():
			if (combatants[i].who as PartyMember).has_affect(SpecialAffects.CH_OWN + 82):
				_dragon_awe(i)
	for m in aside_members:
		if m.has_affect(SpecialAffects.CURSE_LASTING_INVISIBLE):
			m.affects.append({"effect": 0x19, "spell": 0, "minutes": 255, "value": 255})
	for i in combatants.size():
		var c: Dictionary = combatants[i]
		var m: PartyMember = c.who
		var race: int = m.raw[0x2E] if m.raw.size() > 0x6B else 0
		if CurseTraining.active() and c.team == 0 and race > 0 and race < 128:
			# Curse works the party's stats out again as the fight starts (RecalcStats for each party member: Talonius'
			# Curse combatst.pas InitCreatureCombatData, read only), so the record's attack level (+0xDD) becomes
			# CurseTraining.attack_level, which the sweep reads. DOSBox, Combat Chat 125 (Tilverton's patrol, the save's
			# MATHEW a human ex-fighter 9): magic-user 10 with +0xDD 1 in the save held 9 in the fight; magic-user 1 with
			# check 834's kept 9 held 1. Ours kept the saved byte.
			m.raw[0x6B] = CurseTraining.attack_level(m)
		if m.has_affect(SpecialAffects.CURSE_LASTING_INVISIBLE):
			# Curse: once every figure is placed, condition 22 runs effect 138, which adds Invisible for 255 minutes
			# (Talonius' Curse combatst.pas CombatStart, effhndlr.pas EffLastingInvisibility, read only). DOSBox, Combat
			# Chat 122: main 212's ALIAS (its .FX holds 138), Dagger Falls' minotaurs, seed 11111111: NESSA's NEXT never
			# reached ALIAS (ch122b, ten NEXTs over eight figures). Ours had it in the list (the 7th NEXT), so the same
			# keys charmed FAELAR instead of TOMAS.
			SpellCaster.add_affect(m, 0x19, 0, 255, 255)
		if m.has_affect(0x51):
			# Tyranthraxus's fear (GAME.OVR 0x10705): every enemy saves vs spells.
			for j in combatants.size():
				var t: Dictionary = combatants[j]
				if t.down or t.team == c.team:
					continue
				var saved := _save(t.who, 4, 0)
				# The tier by record 0x73, the highest level the character has had (0x10705).
				var tw: PartyMember = t.who
				var lvl: int = tw.raw[0x73] if tw.raw.size() > 0x73 else SpecialAffects.level_of(tw)
				if lvl <= 3:
					_afflict(j, SpecialAffects.PARALYZED, 0, saved, "IS PARALYZED WITH FEAR")
				elif lvl <= 5:
					_afflict(j, CombatSpells.EFFECT_CURSE, 0, saved, "IS WEAKENED BY FEAR")
		if m.has_affect(0x52):
			# A mummy's fear (0x10803), once a fight: save vs paralysis, +2 for humans, +1
			# when the side numbers six or more; else held 1d4 rounds.
			for e in combatants:
				var em: PartyMember = e.who
				em.affects = em.affects.filter(func(a): return int(a.effect) != 0x52)
			for j in combatants.size():
				var t: Dictionary = combatants[j]
				if t.down or t.team == c.team:
					continue
				var bonus := 0
				if _side_size(t.team) >= 6:
					bonus += 1
				if (t.who as PartyMember).race_id == 7:
					bonus += 2
				var saved := _save(t.who, 0, bonus)
				_afflict(j, SpecialAffects.PARALYZED, roll(1, 4, "fear rounds"), saved, "IS PARALYZED WITH FEAR")
		if m.has_affect(0x48):
			_hide(i)
		_ring_invisible(m)


func _side_size(team: int) -> int:
	var n := 0
	for c in combatants:
		if c.team == team:
			n += 1
	return n


## A thief who hides (0x48): 95% to be invisible for the round.
func _hide(i: int) -> void:
	var m: PartyMember = combatants[i].who
	if roll(1, 100, "%s hides" % m.name) <= 95:
		SpellCaster.add_affect(m, CombatSpells.EFFECT_INVISIBLE, 0, 1, 12)


func _round_start_powers() -> void:
	for i in combatants.size():
		var c: Dictionary = combatants[i]
		if c.down:
			continue
		var m: PartyMember = c.who
		if m.has_affect(0x48):
			_hide(i)
		_ring_invisible(m)


## The Ring of Invisibility (effect 56, lent while the ring is readied; P214): as a fight starts and at each round's
## change, after the hiding thief, its bearer becomes Invisible (25) for a minute, strength 12, no dice and no line; an
## attack ends it as any Invisible, until the next round (both games: Talonius' Pool v1.3 EffRingInvis under COMBAT_START
## and ROUND_END, Curse EffRenewInvisibility under conditions 8 and 19, read only). Ours had no rule for 56: the ring did
## nothing.
func _ring_invisible(m: PartyMember) -> void:
	if m.has_affect(SpecialAffects.RING_INVISIBLE):
		SpellCaster.add_affect(m, CombatSpells.EFFECT_INVISIBLE, 0, 1, 12)


## A troll's regeneration (0x62, GAME.OVR 0x1135B: +3 HP up to its most), at the round's end.
func _regenerate() -> void:
	for c in combatants:
		if c.down:
			continue
		var m: PartyMember = c.who
		if m.has_affect(0x62):
			m.hp = mini(m.hp + 3, m.hp_max)


## The powers' own clocks, a round at a time (in the original, effects that run out).
func _power_timers() -> void:
	for i in combatants.size():
		var c: Dictionary = combatants[i]
		var m: PartyMember = c.who
		if int(c.regen_in) > 0:
			c.regen_in -= 1
			if c.regen_in == 0:
				SpecialAffects.add(m, [0x62])
		if int(c.revive_in) > 0 and c.down:
			c.revive_in -= 1
			if c.revive_in == 0 and not _revive(i, m.hp_max):
				c.revive_in = 1     # its square is taken: it tries again next round
		if int(c.dies_in) > 0 and not c.down:
			c.dies_in -= 1
			if c.dies_in == 0:
				m.hp = 0
				m.status = PartyMember.STATUS_DEAD
				c.down = true
				message.emit("%s FALLS DEAD" % m.name)


## A fallen party member's body on `cell`, or -1 (Combat Chat 4, GAME.OVR 0x157B9): a spell's
## aim on a square whose ground is 0x1F takes the member at that square from the fallen list
## (DS:0x66D6: party members only); an attack's aim never targets a body (0x15889). Under a
## Stinking Cloud the ground stays 0x1E, so no body is found there (ground 38 in ours).
func body_at(cell: Vector2i) -> int:
	if field != null and field.tile(cell.x, cell.y) == 38:
		return -1
	for d in combatants.size():
		var e: Dictionary = combatants[d]
		if e.down and not e.get("fled", false) and not e.who.is_monster and e.cell == cell \
				and not e.get("aside_body", false) and not (e.who.status == LevelDrain.STATUS_GONE \
				and GameData.game().get("gone_leaves_no_body", false)):   # Pools: no body (combat_screen.gd)
			return d
	# (the bodies of the fight's start come first in the fallen list, so one fallen since on the square wins)
	var n := aside_body_at(cell)
	return claim_aside_body(n) if n >= 0 else -1


## Slow Poison's "back up" (Combat Chat 4): `_revive` with 1 hit point, for CombatSpells.
func stand_up(i: int, hp: int) -> bool:
	return _revive(i, hp)


## Gets a downed figure back up with `hp` (GAME.OVR 0x2C753), if its square is free.
func _revive(i: int, hp: int) -> bool:
	var c: Dictionary = combatants[i]
	for p in cells(c):
		if occupant(p, i) >= 0:
			return false
	var m: PartyMember = c.who
	m.status = PartyMember.STATUS_OKAY
	m.hp = hp
	c.down = false
	if curse_view() and map_visible:
		view_scroll(c.cell, 3)       # ReviveDeadCreature (fxengine.pas)
	c.bleeding = 0
	message.emit("%s %s" % [m.name, "STANDS UP AND GRINS" if c.team == 1 else "GETS BACK UP"])
	return true


## The affects a figure loses as it goes down (GAME.OVR 0x2BEF4, the table DS:0xC14), before
## category 13 runs: among them a troll's regeneration (0x62) and its wait (0x3B, ours' regen_in),
## so a troll that stands up again must be wounded again and wait 3 rounds (Combat Chat 29: the
## troll fight seed 98e616ec, the original's troll down at draw 3086 where ours' kept 0x62).
const DOWN_STRIPS := [0x07, 0x0B, 0x1E, 0x1F, 0x20, 0x33, 0x34, 0x35, 0x36, 0x3A, 0x3B, 0x5F, 0x62,
		0x89, 0x4A, 0x4B]


## The effects a fall strips: Pool's DOWN_STRIPS, or the game's own list (game.json down_strips, Curse's ids taken
## through effects_own).
func _down_strips() -> Array:
	var d = GameData.game().get("down_strips", null)
	if not d is Dictionary:
		return DOWN_STRIPS
	var out := []
	for e in (d as Dictionary).get("ids", []):
		out.append(SpecialAffects.own_id(int(e)))
	return out


## What happens as a figure goes down (0x12DE7 / 0xED1B: the strip, then category 13).
func _went_down(j: int) -> void:
	var t: Dictionary = combatants[j]
	var tm: PartyMember = t.who
	if curse_view():
		view_line(t)      # CreatureDowned (cbtmap.pas): the fallen figure brought into view
	for a in tm.affects:
		if int(a.effect) == CombatSpells.EFFECT_CHARM:
			# The removal (0x2AF10) runs the charm's handler (0xF05B) with its flag: the side back from bit 6, and a
			# control byte of 0xB3 (the charm's) back to 0 (0xF07E).
			t.team = (int(a.value) >> 6) & 1
			if tm.morale == 0xB3:
				SpellCaster.set_control(tm, 0)
		elif int(a.effect) == SpellCaster.MANUAL_TRAINING:
			# The fall's strip runs each removed record's end (0x12DE7 -> 0x2BEF4 -> 0x2AF10), as the kill outside a
			# fight: the Manual's training ends with CON + 1 (main chat 148, DOSBox: check 578, Player 56's ghouls
			# with CEDRIC training and knocked down by DORN and ARN: CON 18 -> 19, the training gone).
			SpellCaster.ended(tm, a, PackedStringArray())
	var strips := _down_strips()
	for a in tm.affects:
		if int(a.effect) == SpellCaster.SPIRITUAL_HAMMER and strips.has(SpellCaster.SPIRITUAL_HAMMER):
			SpellCaster.ended(tm, a, PackedStringArray())    # Curse: the removal runs the handler, the hammer goes
	if strips.has(SpecialAffects.CURSE_BERSERK) and tm.has_affect(SpecialAffects.CURSE_BERSERK):
		# Curse's 137 stripped by the fall runs its end too (RemoveEffect with onRemove: EffConfusedBerserk): the side
		# back, a control byte of 0xB3 back to 0, as the round's tick and the fight's end do (Combat Chat 152: check
		# 974, DURGIN berserk then down kept 0xB3 after the fight; the original 0).
		if t.has("berserk_team"):
			t.team = int(t.berserk_team)
			t.erase("berserk_team")
		if tm.morale == 0xB3:
			SpellCaster.set_control(tm, 0)
	tm.affects = tm.affects.filter(func(a): return not strips.has(int(a.effect)))
	# A fall spends the figure's turn: its initiative (fight record +0x108 byte 3 = 0) and what is left of its moves
	# and blows, so a wild boar that fights on (below) gets nothing back this round (main chat 137's throne room,
	# DOSBox: wave 2's revived boar at 5 of 18 HP had initiative 0 at draw 26946, ours 5 and the round's turn; wave
	# 3's running boar dropped by ELWEN's free blow at 40086 and revived (40088) ended its turn, ours ran on).
	t.init = 0
	t.moves = 0
	t.attacks = 0
	t.fell = true       # its turn, if running, ends here (ai_act); cleared when the order next picks it
	t.regen_in = 0      # 0x3B
	t.dies_in = 0       # 0x5F
	if tm.has_affect(0x63) and tm.status in [PartyMember.STATUS_DYING, PartyMember.STATUS_UNCONSCIOUS]:
		# A wild boar fights on (0x1138B): back up with 6 less the rounds it bled.
		var hp := 6 if tm.status == PartyMember.STATUS_UNCONSCIOUS else maxi(6 - int(t.bleeding), 0)
		if hp > 0 and _revive(j, hp):
			t.dies_in = roll(1, 4, "boar rounds") + 1
			tm.affects = tm.affects.filter(func(a): return int(a.effect) != 0x63)
			return
	if tm.has_affect(0x64) and (int(t.last_kind) & (SpecialAffects.FIRE | SpecialAffects.ACID)) == 0:
		t.revive_in = roll(3, 6, "troll rounds")    # 0x11434, then 0x114C1
	if tm.has_affect(0x67) and tm.status != PartyMember.STATUS_RUNNING:
		tm.status = PartyMember.STATUS_RUNNING      # 0x1151A
		t.fled = true
		message.emit("%s TURNS GASEOUS AND ESCAPES" % tm.name)
	if tm.has_affect(SpecialAffects.CH_OWN + 68) and not t.get("exploding", false):
		# Champions' bozak (its own 68, condition 13; GAME.OVR 0x12B7F; code only): marked (record byte 0x188 = 10) and
		# queued (DS:0x6B41, at most 20) to explode after the attack, spell or turn (bozaks_explode).
		t.exploding = true
		if bozak_queue.size() < 20:
			bozak_queue.append(j)
	if tm.has_affect(SpecialAffects.CH_OWN + 67):
		_baaz_grip(j)
	if tm.has_affect(SpecialAffects.CH_OWN + 70):
		_kapak_pool(j)
	if tm.has_affect(SpecialAffects.CH_OWN + 13):
		_aurak_mad(j)
	elif tm.has_affect(SpecialAffects.CH_OWN + 32):
		_aurak_arises(j)


## Champions' baaz (its own 67, condition 13: as it goes down; GAME.OVR 0x129AD; code only): a d20 drawn first; then
## the figure whose turn it is (DS:0x6096) loses its readied weapon when the d20 is at least its DEX - 3 (record byte
## 0x17), the fall wasn't a spell's (DS:0x6B33, the spell going off) nor a bozak's blast (DS:0x6B96), the weapon isn't
## cursed (item byte 0x36) and the baaz stands beside it (0x38E2E: the near list's distance / 2 = 1): "<NAME> LOSES HIS
## WEAPON", the weapon put away (0x28C12), taken from its items and held (the list DS:0x609E) until the fight's end,
## when it goes back among the owner's items (0x7B5D from the end 0x7C66, won or lost). A Spiritual Hammer (type 6,
## byte 0x31 121) gets the line and stays. Not built: a launcher's ammunition (0x11F91 asks 0x396B7 first).
var held_weapons: Array = []      # [PartyMember, GameItem] the baazes took (finish gives them back)
var bozak_queue: Array[int] = []  # Champions' fallen bozaks waiting to explode (DS:0x6B41, count DS:0x6B95)
var exploding_now := false        # DS:0x6B96


## Champions' bozaks explode (GAME.OVR 0x36320, called after each attack 0x16675, a spell's targets 0x1264F and each
## turn 0xAFA9; code only): each queued one in turn "<NAME> EXPLODES.", and every figure beside it (the near list of
## reach 1, any side, nearest first) that isn't an exploding bozak itself takes 1d6, no save (the damage routine with
## type 0; the routine clears DS:0x6B31 first, 0x3632B, so the line ends FROM MAGIC: Combat 191); then the bozak is dead and gone from the field (byte 0x188 = 6, 0x40118). While they explode a baaz's grip
## is off (DS:0x6B96).
func bozaks_explode() -> void:
	if bozak_queue.is_empty():
		return
	exploding_now = true
	while not bozak_queue.is_empty():
		var b: int = bozak_queue.pop_front()    # the loop reads the count afresh: a bozak its blast fells explodes too
		var bt: Dictionary = combatants[b]
		message.emit("%s EXPLODES." % bt.who.name)
		var near: Array[int] = []
		for k in combatants.size():
			if k == b or combatants[k].down or combatants[k].get("exploding", false):
				continue
			if range_of(bt, combatants[k]) > 1 or clear_line(bt, combatants[k]).y != 1:
				continue
			near.append(k)
		_by_distance(bt, near, true)
		for k in near:
			if combatants[k].down:
				continue
			var dmg := roll(1, 6, "bozak blast")
			_routine_line(k, SpecialAffects.damage_words(combatants[k].who.name, dmg, SpecialAffects.MAGIC))
			hurt(k, dmg, 0)
		bt.exploding = false
		(bt.who as PartyMember).status = PartyMember.STATUS_DEAD
	exploding_now = false


## Champions' ghast (its own 79, condition 15: its turn's start; GAME.OVR 0x13747): "<NAME> EMITS AN EVIL STENCH" each
## turn, then each figure of the other side beside it (the near list of reach 1, nearest first) that fails a save vs
## spells (type 4, +0) and hasn't 118: "<NAME> IS AFFECTED", and a 118 record (-2 to hit, strength 0xFF, no time) is
## added, but to the ghast itself (0x13852 pushes the handler's own figure), so the victim stays unmarked and is affected
## again each turn while the ghast's to-hit drops 2 a record. DOSBox (Jelek F14, the Player's save E, the party on GUARD;
## lab combat190/e2/kw2.log): MYSELLIA / IS AFFECTED at three of the ghast's turns, SIR LOIN once; the EMITS line, shown
## without a pause (0x37E29 with 0), wasn't caught by the lab's watch.
func _ghast_stench(i: int) -> void:
	var c: Dictionary = combatants[i]
	message.emit("%s EMITS AN EVIL STENCH" % c.who.name)
	var near: Array[int] = []
	for k in combatants.size():
		if k != i and not combatants[k].down and range_of(c, combatants[k]) <= 1 \
				and clear_line(c, combatants[k]).y == 1:
			near.append(k)
	_by_distance(c, near, true)
	for k in near:
		var tm: PartyMember = combatants[k].who
		if combatants[k].team == c.team or _save(tm, 4, 0) or tm.has_affect(SpecialAffects.CH_STENCH_HIT):
			continue
		message.emit("%s IS AFFECTED" % tm.name)
		(c.who as PartyMember).affects.append({"effect": SpecialAffects.CH_STENCH_HIT, "spell": 0, "minutes": 0,
				"value": 255})


## Champions' kapak (its own 70, condition 13: as it goes down; GAME.OVR 0x12C1F; code only): a pool record on the list
## DS:0x7119 (30 bytes: the kapak, its square, the ground under it, its number among this kapak's pools), a d6 drawn for
## its clock, effect 80 on the kapak for that many rounds (power the pool's number, its end handler on: 0x35230), the
## square's ground made 0x1D (under a Stinking Cloud the ground kept is the cloud's), "<NAME> DISSOLVES INTO ACID!". Any
## figure standing on a 0x1D square takes 1d6 through the damage routine, no save (0x34D6E after the cloud's part:
## after each step and in the round's end pass, flag or not), worded FROM MAGIC (DS:0x6B31 is 0: the bozaks' routine
## 0x36320 clears it at every attack and turn). When 80 runs out (0x13895): "THE ACID DRAINS AWAY..", the ground back,
## then every cloud square and every other pool drawn again. The computer won't step onto a pool (ai_balks_acid).
var acid_pools: Array = []        # {"by": PartyMember, "n": int, "cell": Vector2i, "under": int}
static var ACID_GROUND := 37      # ground 0x1D's picture (Battlefield.picture "acid")
const CH_ACID_CLOCK := SpecialAffects.CH_OWN + 80


func _kapak_pool(j: int) -> void:
	var t: Dictionary = combatants[j]
	var tm: PartyMember = t.who
	if field == null:
		return
	var n := 0
	for pl in acid_pools:
		if pl.by == tm:
			n += 1
	var rounds := roll(1, 6, "acid pool")
	tm.affects.append({"effect": CH_ACID_CLOCK, "spell": 0, "minutes": rounds, "value": n, "end": 1})
	var p: Vector2i = t.cell
	ACID_GROUND = Battlefield.picture("acid", 37)
	var under := field.tile(p.x, p.y)
	if magic and under == CombatSpells.CLOUD_GROUND:
		for o in magic.clouds:
			var k: int = (o.cells as Array).find(p)
			if k >= 0:
				under = int(o.under[k])
	acid_pools.append({"by": tm, "n": n, "cell": p, "under": under})
	field.cells[p.y * Battlefield.WIDTH + p.x] = ACID_GROUND
	message.emit("%s DISSOLVES INTO ACID!" % tm.name)


## The pools whose kapak's clock ran out drain (after the round's clocks: CombatSpells.tick).
func acid_time() -> void:
	if acid_pools.is_empty():
		return
	var keep: Array = []
	var gone: Array = []
	for pl in acid_pools:
		var on := false
		for a in (pl.by as PartyMember).affects:
			if int(a.effect) == CH_ACID_CLOCK and int(a.value) == int(pl.n):
				on = true
		if on:
			keep.append(pl)
		else:
			gone.append(pl)
	acid_pools = keep
	for pl in gone:
		message.emit("THE ACID DRAINS AWAY..")
		var p: Vector2i = pl.cell
		field.cells[p.y * Battlefield.WIDTH + p.x] = int(pl.under)
		if magic:
			for o in magic.clouds:
				for q in o.cells:
					field.cells[q.y * Battlefield.WIDTH + q.x] = CombatSpells.CLOUD_GROUND
		for o in acid_pools:
			field.cells[o.cell.y * Battlefield.WIDTH + o.cell.x] = ACID_GROUND


## Figure j on a pool (0x3FFAD's acid flag: any of its squares on ground 0x1D) takes 1d6.
func acid_check(j: int) -> void:
	if acid_pools.is_empty() or field == null:
		return
	var e: Dictionary = combatants[j]
	if e.down:
		return
	var inside := false
	for p in cells(e):
		if field.tile(p.x, p.y) == ACID_GROUND:
			inside = true
	if not inside:
		return
	var dmg := roll(1, 6, "acid pool")
	_routine_line(j, SpecialAffects.damage_words(e.who.name, dmg, SpecialAffects.MAGIC))
	hurt(j, dmg, 0)


## The round's end pass (0xB8EB: each figure in the list): the pools.
func acid_round() -> void:
	if acid_pools.is_empty():
		return
	for j in combatants.size():
		acid_check(j)


## Would the computer balk at a step onto `cells` (Champions' AiCanStep, GAME.OVR 0xCDF8): a pool square costs the
## movement left + 1 unless the mover's level (record 0xD6, ours 0x73, signed) is 7 or more, it holds Champions' 99
## (Pool's 0x6F) or it is turned.
func ai_balks_acid(c: Dictionary, at: Array) -> bool:
	if acid_pools.is_empty() or field == null:
		return false
	var on := false
	for p in at:
		if field.tile(p.x, p.y) == ACID_GROUND:
			on = true
	if not on:
		return false
	var m: PartyMember = c.who
	var lvl: int = m.raw[0x73] if m.raw.size() > 0x73 else 0
	if lvl >= 128:
		lvl -= 256
	if lvl >= 7 or m.has_affect(SpecialAffects.own_id(99)) or bool(c.get("turned_undead", false)):
		return false
	return true


## Champions' aurak (GAME.OVR, code only; lab combat191/README.md). Its own 4 (condition 14, 0x326C3): the strength set
## to 3 in the first round (DS:0x714B, the rounds ended, 0); a d100 over 75 nothing; with strength left a second d100 of
## 25 or less looks for a foe beside it (the near list of reach 1 after itself, the last of the other side): "BREATHES!",
## a save vs breath (type 3, +0): made 10 damage, failed 20 and "IS BLINDED" (0x21 through the add-effect routine, no
## time), the strength down 1 and the turn ended. No breath: up to two "FIRES AN ENERGY BOLT!", each at the computer's
## pick for spell 61 (0x170A1), 1d8+2 a bolt and a second 1d8+2 at once when the first leaves its target standing;
## then the turn ended. Its own 13 (condition 13, 0x110AA) as it goes down: back up on its square with 20 HP (0x36262)
## "GOES MAD!", 32, 48, 57 and 58 (6 rounds, its end handler on) added, 13 taken off, the memorised spells cleared
## (record 0x1E, 58 bytes). Mad: 48 (condition 15, 0x121B5) "IMMOLATES" each turn's start, 1d6 to every other figure
## beside it; 57 (condition 10, 0x123AE) +2 to hit. 58 running out (0x123D2): 59 and 60 (3 rounds, end handler on),
## 4, 32, 48, 57 off. 32 (condition 13, 0x117B1), down again while mad: back up with 20 HP "ARISES IN A NEW FORM", 59,
## 60 (3 rounds, no end handler) and 66 added, 32, 4, 48, 57 and 58 taken off (58's end handler runs: another 59 and
## 60 with it). 59 (conditions 5, 6, 9; 0x12479): every damage to it 0. 66 (condition 15, 0x1283C): the first foe
## beside it "GETS ZAPPED!", 2d6, the turn ended. 60 ending with its handler (0x124A1): "EXPLODES!", the aurak gone
## (status 8), every figure that was beside it 3d6 and, failing a save vs spells, "IS STUNNED" (106, which Champions'
## lists never run). The damage lines read FROM MAGIC (DS:0x6B31 0, as the acid pool's).
func _aurak_turn(i: int) -> void:
	var c: Dictionary = combatants[i]
	var m: PartyMember = c.who
	var rec: Dictionary = {}
	for a in m.affects:
		if int(a.effect) == SpecialAffects.CH_OWN + 4:
			rec = a
			break
	if rec.is_empty() or magic == null:
		return
	if round_no <= 1:
		rec.value = 3
	if roll(1, 100, "aurak acts") > 75:
		return
	if int(rec.value) != 0 and roll(1, 100, "aurak breathes") <= 25:
		var j := -1
		for k in _beside(i):
			if combatants[k].team != c.team:
				j = k
		if j >= 0:
			var tm: PartyMember = combatants[j].who
			message.emit("%s BREATHES!" % m.name)
			if _save(tm, 3, 0):
				_routine_hurt(j, 10)
			else:
				_routine_hurt(j, 20)
				_afflict(j, CombatSpells.EFFECT_BLIND, 0, false, "IS BLINDED", 0)
			rec.value = int(rec.value) - 1
			c.moves = 0
			c.attacks = 0
			return
	var fired := false
	var k := 0
	while k < 2:
		c.target = -1
		if not find_target(i, false, magic.spell_range(i, 61)) or CombatSpells.held(combatants[c.target].who):
			break
		var j: int = c.target
		k += 1
		message.emit("%s FIRES AN ENERGY BOLT!" % m.name)
		_routine_hurt(j, roll(1, 8, "energy bolt") + 2)
		if not combatants[j].down and k == 1:
			_routine_hurt(j, roll(1, 8, "energy bolt") + 2)
			k += 1
		fired = true
	if fired:
		c.moves = 0
		c.attacks = 0


## The near list of reach 1 after the figure itself (0x3F031 with reach 1): the figures beside figure i, nearest first.
func _beside(i: int) -> Array[int]:
	var c: Dictionary = combatants[i]
	var near: Array[int] = []
	for k in combatants.size():
		if k != i and not combatants[k].down and range_of(c, combatants[k]) <= 1 \
				and clear_line(c, combatants[k]).y == 1:
			near.append(k)
	_by_distance(c, near, true)
	return near


## The damage routine (0x35D62) with no save, DS:0x6B31 0: "TAKES n POINTS OF DAMAGE FROM MAGIC"; Champions' aurak's 59
## brings it to nothing, no line.
func _routine_hurt(j: int, dmg: int) -> void:
	var tm: PartyMember = combatants[j].who
	if combatants[j].down or tm.has_affect(SpecialAffects.CH_OWN + 59) or dmg <= 0:
		return
	_routine_line(j, SpecialAffects.damage_words(tm.name, dmg, SpecialAffects.MAGIC))
	hurt(j, dmg, 0)


## A record's own effect, or {}.
func _own_rec(m: PartyMember, id: int) -> Dictionary:
	for a in m.affects:
		if int(a.effect) == SpecialAffects.CH_OWN + id:
			return a
	return {}


## 0x34194 by type: the first record of the type taken off; true when its end handler (byte 4) was on.
func _take_off(m: PartyMember, id: int) -> bool:
	var a := _own_rec(m, id)
	if a.is_empty():
		return false
	m.affects.erase(a)
	return int(a.get("end", 0)) != 0


func _add_own(m: PartyMember, id: int, rounds: int, end: int) -> void:
	m.affects.append({"effect": SpecialAffects.CH_OWN + id, "spell": 0, "minutes": rounds, "value": 255, "end": end})


## 0x36262: back up on its own square with `hp`, the line with the effect's sparkles; false when the square is taken.
func _aurak_rises(j: int, words: String) -> bool:
	var t: Dictionary = combatants[j]
	var tm: PartyMember = t.who
	for p in cells(t):
		if occupant(p, j) >= 0:
			return false
	tm.status = PartyMember.STATUS_OKAY
	tm.hp = 20
	t.down = false
	t.bleeding = 0
	var was := fx_subject
	fx_subject = j
	message.emit("%s %s" % [tm.name, words])
	fx_subject = was
	return true


func _aurak_mad(j: int) -> void:
	var tm: PartyMember = combatants[j].who
	if not _aurak_rises(j, "GOES MAD!"):
		return
	_add_own(tm, 32, 0, 0)
	_add_own(tm, 48, 0, 0)
	_add_own(tm, 57, 0, 0)
	_add_own(tm, 58, 6, 1)
	_take_off(tm, 13)
	tm.memorized = []


func _aurak_arises(j: int) -> void:
	var tm: PartyMember = combatants[j].who
	if not _aurak_rises(j, "ARISES IN A NEW FORM"):
		return
	_add_own(tm, 59, 0, 0)
	_add_own(tm, 60, 3, 0)
	_add_own(tm, 66, 0, 0)
	for id in [32, 4, 48, 57]:
		_take_off(tm, id)
	if _take_off(tm, 58):
		_aurak_unmad(tm)


## 58's end handler: the madness over.
func _aurak_unmad(tm: PartyMember) -> void:
	_add_own(tm, 59, 0, 0)
	_add_own(tm, 60, 3, 1)
	for id in [4, 32, 48, 57]:
		_take_off(tm, id)


func _aurak_immolates(i: int) -> void:
	var near := _beside(i)
	message.emit("%s IMMOLATES" % combatants[i].who.name)
	for k in near:
		_routine_hurt(k, roll(1, 6, "immolates"))


func _aurak_zaps(i: int) -> void:
	var c: Dictionary = combatants[i]
	for k in _beside(i):
		if combatants[k].team != c.team:
			message.emit("%s GETS ZAPPED!" % combatants[k].who.name)
			_routine_hurt(k, roll(2, 6, "zapped"))
			c.moves = 0
			c.attacks = 0
			return


## 60's end handler: the aurak explodes.
func _aurak_explodes(i: int) -> void:
	var t: Dictionary = combatants[i]
	var tm: PartyMember = t.who
	var near := _beside(i)
	message.emit("%s EXPLODES!" % tm.name)
	if not tm.status in [PartyMember.STATUS_DEAD, SpecialAffects.STONED, SpecialAffects.GONE]:
		tm.status = SpecialAffects.GONE
		tm.hp = 0
		t.down = true
		_went_down(i)
	for k in near:
		if combatants[k].down:
			continue
		_routine_hurt(k, roll(3, 6, "aurak blast"))
		var km: PartyMember = combatants[k].who
		if not combatants[k].down and not _save(km, 4, 0):
			message.emit("%s IS STUNNED" % km.name)
			_add_own(km, 106, 0, 0)
	bozaks_explode()


## The own clocks whose end handlers Champions runs (byte 4 on): taken before the round's clocks pass, compared after.
func ch_clocks() -> Array:
	var out: Array = []
	for k in combatants.size():
		for a in (combatants[k].who as PartyMember).affects:
			if int(a.get("end", 0)) != 0 and int(a.effect) in [SpecialAffects.CH_OWN + 58, SpecialAffects.CH_OWN + 60]:
				out.append([k, a])
	return out


func ch_clocks_ended(before: Array) -> void:
	for pair in before:
		var k: int = pair[0]
		var m: PartyMember = combatants[k].who
		var still := false
		for a in m.affects:
			if is_same(a, pair[1]):
				still = true
		if still:
			continue
		if int(pair[1].effect) == SpecialAffects.CH_OWN + 58:
			_aurak_unmad(m)
		else:
			_aurak_explodes(k)


## Champions' fear (code only; GAME.OVR 0x130DC, 0x13C24): "<NAME> IS TERRIFIED" through the add-effect routine
## (0x360A2: Champions' own 111, no time), and when it holds: record 0x18B 1, a control byte of 0x7F or less made 0xB3,
## the fight record's target cleared and its +0x10 set: the figure runs (as Curse's Fear: quick, turned, no target).
func _terrify(k: int, value: int) -> void:
	_afflict(k, SpecialAffects.CH_OWN + 111, 0, false, "IS TERRIFIED", value)
	var f: Dictionary = combatants[k]
	var fm: PartyMember = f.who
	if not fm.has_affect(SpecialAffects.CH_OWN + 111):
		return
	f.quick = true
	if fm.morale <= 0x7F:
		SpellCaster.set_control(fm, 0xB3)
	f.target = -1
	f.turned_undead = true


## SIR LEBAUM's 72 (condition 15, each turn's start; 0x130DC): each foe beside him (the near list of reach 1) without
## Champions' 92 that fails a save vs spells (type 4, +0) is terrified (value 0).
func _lebaum_fear(i: int) -> void:
	var c: Dictionary = combatants[i]
	for k in _beside(i):
		var km: PartyMember = combatants[k].who
		if combatants[k].team == c.team or km.has_affect(SpecialAffects.CH_OWN + 92):
			continue
		if not _save(km, 4, 0):
			_terrify(k, 0)


## SIR LEBAUM's 76 (condition 15, each turn's start; GAME.OVR 0x13312; code only): below half his HP (record 0x197 <
## 0x62 / 2) the reserve gates in. The gate figures: the figure list's run of status-9 figures from the first. The
## anchors: the first figure of the other side, each next one until a figure of his side, then himself (his ring gets
## at most one). Round each anchor the 8 squares N NE E SE S SW W NW, the direction count running on from figure to
## figure: a square in the field (0-49, 0-24), with no figure (0x3F7A3) and ground 0x17 (plain floor: a fallen
## member's body is ground 0x1F) takes the next: its square, HP = its max (record 0x62), status 0, "<NAME> GATES IN"
## (0x36262). The run's end, or his ring done, ends it; then 76 is taken off (0x34194 type 0x4C), gated or not.
## A square off the field: the original's loop goes back without counting the direction on (0x1347D to 0x13563), so an
## anchor on the field's edge would hang it; ours goes on to the next direction.
func _lebaum_gates(i: int) -> void:
	var c: Dictionary = combatants[i]
	var m: PartyMember = c.who
	if m.hp >= m.hp_max / 2:
		return
	# The figure list (the party at its places, the members standing aside too; then the rest): [team, cell, index].
	var figs: Array = []
	for e in _figure_order():
		if e is String:
			var n := -1
			for a in aside.size():
				if String(aside[a][1]) == String(e):
					n = a
			figs.append([0, aside_cells[n] if n >= 0 else Vector2i(-1, -1), -1])
		else:
			figs.append([int(combatants[int(e)].team), combatants[int(e)].cell, int(e)])
	var me := -1
	var gate := -1
	for f in figs.size():
		if int(figs[f][2]) == i:
			me = f
		if gate < 0 and int(figs[f][2]) >= 0 and (combatants[int(figs[f][2])].who as PartyMember).status == reserve_status():
			gate = f
	var anchor := 0
	while anchor < figs.size() and int(figs[anchor][0]) == c.team:
		anchor += 1
	var done := false
	if anchor >= figs.size():
		anchor = me
		done = true
	var k := 0
	while gate >= 0:
		if k > 7:
			anchor += 1
			if anchor >= figs.size() or int(figs[anchor][0]) == c.team:
				anchor = me
				done = true
			k = 0
		var gated := false
		while not gated and k <= 7:
			var at: Vector2i = figs[anchor][1] + DIRS[k]
			k += 1
			if at.x < 0 or at.x > 49 or at.y < 0 or at.y > 24 or occupant(at) >= 0 \
					or field.tile(at.x, at.y) != Battlefield.FLOOR or _body_at(at):
				continue
			var g: int = figs[gate][2]
			var gm: PartyMember = combatants[g].who
			combatants[g].cell = at
			combatants[g].down = false
			combatants[g].fled = false
			combatants[g].reserve = false
			gm.status = PartyMember.STATUS_OKAY
			gm.hp = gm.hp_max
			var was := fx_subject
			fx_subject = g
			message.emit("%s GATES IN" % gm.name)
			fx_subject = was
			gated = true
			gate += 1
			if gate >= figs.size() or int(figs[gate][2]) < 0 \
					or (combatants[int(figs[gate][2])].who as PartyMember).status != reserve_status():
				gate = -1
				done = true
		if done or anchor == me:
			break
	_take_off(m, 76)


## Pools' Monster Summoning (spell 126, game.json monster_summoning_id; a 9th-level magic-user spell no monster holds, met
## on random scrolls): the fight's reserve (status 9, _add_reserve) gates in, at most two, on the caster's side, run by
## the computer. The reserve's figures in list order from its first; the anchors: every figure in list order from the
## first (dead or not, at its cell), until one whose ring is done is a reserve figure or the last, then the caster (one
## more ring, the last). Round each anchor the 8 squares N NE E SE S SW W NW, the direction running on after a placing:
## a square in the field, with no figure, plain floor and no body, where the whole footprint is free and walkable,
## takes the next figure: HP its maximum, status 0, "<NAME> GATES IN". None placed: "<CASTER> SUMMONS IS NOT ANSWERED".
## DOSBox (Combat 246, lab combat246 o_sm: the library's gaunt shades from main 319's H_an, NESSA given a scroll of three
## (THG item 5: type 39, spells 126)): two MINIONs OF BANE at 26,13 (HALDOR's S) and 28,14 (ALWYN's SE; his E and the
## SE before it held), then at her next cast 24,13 and 23,13 (TOMAS's S and SW; size-2 footprints tested: HALDOR's W
## 25,12 refused for KELVAN at 25,13). The second look: Talonius' Pools magic.pas SpellMonsterSummoning, fxengine.pas
## ReviveDeadCreature, read only. Outdoors the square's ground must be the open ground (terrain 69: field.plain_ground,
## PoolsWild's), seen in Combat 254 (combat254 sv/realm_sum, Pools' Moonsea: two GREAT BASILISKs at HALDOR's NE and E,
## his N a tree's lower square passed over). Not seen: a square off the field (the original's loop doesn't count the
## direction on there and would hang; ours goes on).
func summon_reserve(i: int) -> void:
	var caster: Dictionary = combatants[i]
	var gate := -1
	for k in combatants.size():
		if combatants[k].get("reserve", false):
			gate = k
			break
	var placed := 0
	var anchor := 0
	var k := 0
	var done := gate < 0
	while not done:
		if k > 7:
			if anchor >= combatants.size() - 1 or combatants[anchor].get("reserve", false):
				anchor = i
				done = true
			else:
				anchor += 1
			k = 0
		var found := false
		while not found and k <= 7:
			var at: Vector2i = combatants[anchor].cell + DIRS[k]
			k += 1
			if at.x < 0 or at.x > 49 or at.y < 0 or at.y > 24 or occupant(at) >= 0 \
					or field.tile(at.x, at.y) != field.plain_ground or _body_at(at) or not fits(gate, at)[0]:
				continue
			var g: Dictionary = combatants[gate]
			var gm: PartyMember = g.who
			g.cell = at
			g.team = caster.team
			g.quick = true
			g.down = false
			g.fled = false
			g.reserve = false
			gm.status = PartyMember.STATUS_OKAY
			gm.hp = gm.hp_max
			var was := fx_subject
			fx_subject = gate
			message.emit("%s GATES IN" % gm.name)
			fx_subject = was
			found = true
			placed += 1
			gate += 1
			if placed == 2 or gate >= combatants.size() or not combatants[gate].get("reserve", false):
				done = true
	if placed == 0:
		message.emit("%s SUMMONS IS NOT ANSWERED" % (caster.who as PartyMember).name)


## SIR LEBAUM's 71 (conditions 6 and 9, first in both: the damage routine and the effect's add; GAME.OVR 0x12F8C; code
## only): a d10, then the last spell's aiming byte (START.EXE's table, entry byte 6; DS:0x31B9 + 16 x DS:0x6B33, the
## spell number kept after it goes off): above 0x0E (Silence 15' Radius, Snake Charm, Animate Dead) always, below 8
## (one figure or himself) on a 1, 8-0x0E never: "<NAME> REFLECTS THE SPELL", the flight from him, and the damage or
## effect goes to the figure whose turn it is (DS:0x6096) instead. Returns the figure it goes to. Not built: the
## target list's entries for him replaced by the caster (DS:0x6FE7; only the flight's end and 74's stale list read it).
func reflects(j: int) -> int:
	var t: Dictionary = combatants[j]
	var tm: PartyMember = t.who
	if magic == null or not tm.has_affect(SpecialAffects.CH_OWN + 71):
		return j
	var kind: int = magic.table.field(magic.last_spell, 6)
	var d := roll(1, 10, "%s reflects" % tm.name)
	if not ((d == 1 and kind < 8) or kind > 0x0E):
		return j
	var to := active if active >= 0 and active < combatants.size() else j
	message.emit("%s REFLECTS THE SPELL" % tm.name)
	view_flight(t.cell, combatants[to].cell)
	return to


## A fallen party member lies at `cell` (the original's body ground 0x1F, GAME.OVR 0x3169B; ours draws it only).
func _body_at(cell: Vector2i) -> bool:
	for e in combatants:
		if e.down and not e.get("fled", false) and not (e.who as PartyMember).is_monster and e.cell == cell:
			return true
	return cell in aside_cells


## The red dragon's 82 (conditions 8 and 24, the fight's start; 0x13C24): every figure of the other side in the list
## without 92, 111 or 119: level (record 0xD6, ours 0x73) 0-3 terrified (value 0xFF); else a failed save vs spells
## (type 4, +0) "IS AFRAID" (Champions' 119: -1 to hit, 0x1445E; value 0xFF, no time).
func _dragon_awe(i: int) -> void:
	var c: Dictionary = combatants[i]
	for k in combatants.size():
		var km: PartyMember = combatants[k].who
		if combatants[k].team == c.team or km.has_affect(SpecialAffects.CH_OWN + 92) \
				or km.has_affect(SpecialAffects.CH_OWN + 111) or km.has_affect(SpecialAffects.CH_OWN + 119):
			continue
		var lvl: int = km.raw[0x73] if km.raw.size() > 0x73 else 0
		if lvl >= 128:
			lvl -= 256
		if lvl >= 0 and lvl <= 3:
			_terrify(k, 0xFF)
		elif not _save(km, 4, 0):
			_afflict(k, SpecialAffects.CH_OWN + 119, 0, false, "IS AFRAID", 0xFF)


## SIR LEBAUM's 74 (condition 14, before 78 in his record's order; GAME.OVR 0x1328D): 1d20 (0x351C1); on a 1 the
## spell handler table's Dispel Magic (DS:0x6EDE: 0x30E1A) runs with no aim of its own, on the last spell's target
## list (DS:0x6FEA/0x6FEB: CombatSpells.cast_list) at the caster level 0x38FA4 gives for the spell DS:0x6B33 (0 on his
## turn: it holds a spell only while it resolves). That routine gives 6 to a figure with record bytes 0xF9 and 0xFE
## at 0, 0x100 below 9 and 0xFD below 8, as SIR LEBAUM (0 0 0 0; DOSBox memory, combat194). The list in DOSBox at
## his turns (combat194 r7, r8): the last Magic Missile's one target (himself, a MINOTAUR), BOO BEGONE after his own
## Prayer, his own Fireball's seven. Not seen firing (1 in 20).
func _lebaum_dispel(i: int) -> void:
	if magic == null:
		return
	if roll(1, 20, "%s dispels?" % (combatants[i].who as PartyMember).name) != 1:
		return
	magic.dispel(magic.cast_list.duplicate(), 6)


## SIR LEBAUM's 78 (condition 14, once; 0x329CD): the computer's pick for spell 47; none, nothing. "<NAME> THROWS A
## FIREBALL", the flight to the aim, then Fireball's effect there at 15d6 (0x3EC7C with spell 47 and the dice drawn
## before), and 78 taken off. The turn goes on.
func _lebaum_fireball(i: int) -> void:
	var c: Dictionary = combatants[i]
	var m: PartyMember = c.who
	if magic == null:
		return
	c.target = -1
	if not find_target(i, false, magic.spell_range(i, CombatSpells.FIREBALL)):
		return
	var cell: Vector2i = combatants[c.target].cell
	message.emit("%s THROWS A FIREBALL" % m.name)
	view_flight(c.cell, cell)
	var targets: Array[int] = magic._people_in(magic.area_cells(i, CombatSpells.FIREBALL, cell))
	by_distance_from(cell, targets)
	magic.forced_level = 15
	magic._cast_cell = cell
	magic._resolve(i, CombatSpells.FIREBALL, targets)
	magic.forced_level = -1
	_take_off(m, 78)


func _baaz_grip(j: int) -> void:
	var d20 := roll(1, 20, "baaz grip")
	var i := active
	if i < 0 or i >= combatants.size() or i == j or types == null:
		return
	var am: PartyMember = combatants[i].who
	var w: GameItem = am.readied_weapon(types)
	if am.stats[3] - 3 > d20 or (magic != null and magic._resolving != 0) or exploding_now or w == null:
		return
	if w.cursed:
		return
	if range_of(combatants[i], combatants[j]) != 1:
		return
	message.emit("%s LOSES HIS WEAPON" % am.name)
	if w.type == 6 and w.raw.size() > 0x31 and w.raw[0x31] == 121:
		return
	_put_away(i, w)
	am.items.erase(w)
	am.recalculate(types)
	held_weapons.append([am, w])


## Turns `j` to stone (status 7), as the original's kill routine (0xECB3) does.
func stone(j: int, words := "IS STONED") -> void:
	var t: Dictionary = combatants[j]
	var tm: PartyMember = t.who
	if tm.status in [PartyMember.STATUS_DEAD, SpecialAffects.STONED, SpecialAffects.GONE]:
		return
	message.emit("%s %s" % [tm.name, words])
	tm.status = SpecialAffects.STONED
	tm.hp = 0
	t.down = true
	_went_down(j)


## Curse's beholder (power 87, held as 0x100 + 87: content game.json effects_own; Combat Chat 92: Talonius' Curse
## cbtacts.pas AttackEyeRays, read only; DOSBox, Player 113's h5, Dexam's turns): its target dropped, a new pick with the
## can-be-targeted test (forced new, not relaxed); then up to four eyes, each by the distance to the target (in squares,
## CalcDistance): 2 or less a disintegrate ray (save 3, "IS DISINTERGRATED", the original's spelling, GONE), 3 stone to
## flesh (save 1, STONED), 4 a death ray (save 0, killed), 5 "WOUNDS YOU" (2d8 + 1, no save), each kind once a turn and
## the target picked again after each (kept while it can be targeted); further off (or with those kinds spent) the
## spells 84, 55 (Slow), 21 (Sleep), one an eye, at the target. No target, no ray. Original's bug C10: the pick tests
## the line to the target and never reads the result, so a ray goes through walls; with ORIGINAL'S BUGS off a blocked
## line ends the rays (Jeremy's rule: the bug hurts the player).
func _eye_rays(i: int) -> void:
	var c: Dictionary = combatants[i]
	var m: PartyMember = c.who
	var used := 0
	var eyes := 4
	c.target = -1
	find_target(i, false)
	while true:
		var j: int = c.get("target", -1)
		eyes -= 1
		if j >= 0 and not combatants[j].down and not (not OriginalBugs.on() and clear_line(c, combatants[j]).y != 1):
			var t: Dictionary = combatants[j]
			var tm: PartyMember = t.who
			var dist := range_of(c, t)
			if dist <= 2 and used & 1 == 0:
				used |= 1
				message.emit("%s FIRES A DISINTEGRATE RAY" % m.name)
				if not _save(tm, 3, 0):
					_ray_kill(j, SpecialAffects.GONE, "IS DISINTERGRATED")
				find_target(i, false)
			elif dist <= 3 and used & 2 == 0:
				used |= 2
				message.emit("%s FIRES A STONE TO FLESH RAY" % m.name)
				if not _save(tm, 1, 0):
					_ray_kill(j, SpecialAffects.STONED, "IS STONED")
				find_target(i, false)
			elif dist <= 4 and used & 4 == 0:
				used |= 4
				message.emit("%s FIRES A DEATH RAY" % m.name)
				if not _save(tm, 0, 0):
					_ray_kill(j, PartyMember.STATUS_DEAD, "IS KILLED")
				find_target(i, false)
			elif dist <= 5 and used & 8 == 0:
				used |= 8
				message.emit("%s WOUNDS YOU" % m.name)
				_hurt(j, roll(2, 8, "%s's ray" % m.name) + 1, 0, true)
				find_target(i, false)
			else:
				for bit_id in [[0x10, 84], [0x20, 55], [0x40, 21]]:
					if used & bit_id[0] == 0:
						used |= bit_id[0]
						if magic != null:
							var plan := magic._ai_plan(i, bit_id[1], true)
							if not plan.is_empty():
								# At once, and the turn goes on (CastSpell, not the combat cast: no casting time,
								# no end of the turn; Combat Chat 92, h5's round 2: ours' beholder "BEGAN CASTING" its
								# Fear and Slow, the original's went off at once).
								var kept := [c.moves, c.attacks, c.get("resolving", false)]
								c.resolving = true
								magic.cast(i, bit_id[1], plan.cell, plan.picked)
								c.moves = kept[0]
								c.attacks = kept[1]
								c.resolving = kept[2]
						break
		elif j >= 0 and not combatants[j].down:
			c.target = -1     # C10 fixed: the line is blocked
		if eyes <= 0 or c.get("target", -1) < 0 or c.down:
			return


## A ray's kill (FxEngine.KillCreature): the status, the words, out of the fight.
func _ray_kill(j: int, status: int, words: String) -> void:
	var t: Dictionary = combatants[j]
	var tm: PartyMember = t.who
	if t.down:
		return
	message.emit("%s %s" % [tm.name, words])
	tm.status = status
	tm.hp = 0
	t.down = true
	_went_down(j)


## At the start of a computer-run turn: a mantis's grip (a stirge's drinking is _stirge_drink, before the pattern;
## the gazes, spit and breath are _act_powers, before each step or blow).
func _turn_start_powers(i: int) -> void:
	var c: Dictionary = combatants[i]
	var gripping: int = c.get("gripping", -1)
	c["hits"] = 0
	if gripping >= 0:
		# The mantis attacks whoever it holds: one attack of 3d4 a turn (0x16281).
		if combatants[gripping].down:
			c.gripping = -1
		else:
			_extra_attacks(i, gripping, 1, 3, 4)
			c.moves = 0
			c.attacks = 0
			c["drank"] = true
			return


## Is a stirge that is still in the fight latched on figure j? Its hit (0x4C) gives the victim effect 0x3A, taken off
## with the stirge's 0x4B (when it lets go, is sated, or falls). 0x3A's handler (GAME.OVR 0x100AD, category 0x12: the
## movement routine 0x1291E and the round's attack setup 0x127FB / 0x1351E) clears the figure's movement byte (+6)
## and makes the movement value 0, so a figure a stirge hangs on at the round's start doesn't move that round
## (Combat Chat 54, DOSBox, the Player's 7:26 stirges, seed b871d583: a stirge latched on DORN at draw 4862; at
## round 4's start his +6 was 0 with 0x3A on him, and at his turn (5110) the original guarded where he stood; ours
## walked him two squares).
func _stirge_on(j: int) -> bool:
	for c in combatants:
		if int(c.get("latched", -1)) == j and not c.down:
			return true
	return false


## Curse's engulf (Talonius' Curse cbtacts.pas AttackEngulf, read only; Combat Chat 91): when both blows of the first
## attack hit (a shambling mound's, a bit of Moander's: effect 57) and the target is up, neither immobile (58) nor
## already engulfed (13), "<NAME> ENGULFS <TARGET>": the target is immobile (58: its movement 0 at once and at each
## round's start, the stirge's 0x3A here) with 13 at 2d4, and the attacker holds it (139). The holds never last
## (docs/original-bugs.md C8, seen in DOSBox, Combat Chat 89): every computer-run turn's morale check strips the actor's
## 13, 58 and 139, and 139's removal frees the victim, so the hold goes at the mound's next turn (and at a QUICK victim's
## own), before its 2d8 blows, and 13 never runs out (no SUFFOCATES).
func _engulf(i: int, j: int) -> void:
	message.emit("%s ENGULFS %s" % [(combatants[i].who as PartyMember).name, (combatants[j].who as PartyMember).name])
	roll(2, 4, "engulfed count")     # 13's strength (FxEngine.RollDice(2, 4)), drawn
	combatants[i]["engulfing"] = j
	combatants[j]["engulfed_by"] = i
	combatants[j].moves = 0


## Curse's hug (see _on_hit_specials): the target immobile (58) and held by the hugger (144), kept as the engulf's hold
## (no 13 and no 2d4: the hug adds neither).
func _hug(i: int, j: int) -> void:
	message.emit("%s HUGS %s" % [(combatants[i].who as PartyMember).name, (combatants[j].who as PartyMember).name])
	combatants[i]["engulfing"] = j
	combatants[j]["engulfed_by"] = i
	combatants[j].moves = 0


## Does figure j carry the engulfed effects (13, 58), placed by an engulfer still in the fight?
func _engulfed(j: int) -> bool:
	var by := int(combatants[j].get("engulfed_by", -1))
	return by >= 0 and not combatants[by].down


## A computer-run turn's morale check strips its actor's own 13, 58 and 139 (C8). The hold (139, on the engulfer) and
## the victim's 13 and 58 are separate effects: an engulfed figure's own QUICK turn takes off its 13 and 58 and leaves
## the engulfer's 139, and the engulfer's strip later frees the figure that 139 names, whoever engulfed it since
## (Talonius' Curse fxengine.pas RemoveAiEffects, cbtacts.pas AttackClawRake, read only; DOSBox, Combat Chat 118:
## Yulash's mounds, seed 11111111, draw 3025: GARRET freed his own hold, a second mound engulfed him, the first mound's
## turn freed him, and a third engulfed him).
func _engulf_strip(i: int) -> void:
	combatants[i]["engulfed_by"] = -1
	var v := int(combatants[i].get("engulfing", -1))
	if v >= 0:
		combatants[v]["engulfed_by"] = -1
		combatants[i].engulfing = -1


## A stirge's drinking (effect 0x4B, set by its hit's 0x4C; GAME.OVR 0x103CB): the effect's handler at the start of
## the stirge's turn, before the computer's pattern draws (0xABF0). With its victim still in the fight it SUCKS SOME
## BLOOD, 1d4, and the turn ends there (0xBA:0x2637); when that drink reaches what is left of its fill (about 12: the
## effect's 207 >> 4) the effect goes, and its removal, the stirge and the victim both still in the fight, sets the
## stirge's combat byte +0x10: sated, it is forced to flee every turn after (as a turned figure). A victim who falls
## (or is gone) ends it with no flag, and the turn goes on as usual. Combat Chat 54, DOSBox (the Player's 7:26 13,22
## band, seed b871d583): the original drew the drink's d4 and went to the next turn; ours drew the pattern first,
## and showed no damage line.
## Returns true when the turn is over.
func _stirge_drink(i: int) -> bool:
	var c: Dictionary = combatants[i]
	var latched: int = c.get("latched", -1)
	if latched < 0:
		return false
	if combatants[latched].down:
		c.latched = -1
		return false
	message.emit("%s SUCKS SOME BLOOD" % (c.who as PartyMember).name)
	var d := roll(1, 4, "blood")
	# The damage routine (0xB0:0x7F, with DS:0x6819 cleared at 0x10498) words it "FROM MAGIC" (0x2C392: the type
	# byte & 8 == itself, so 0 too): DOSBox, "BRAM TAKES 1 POINT OF DAMAGE FROM MAGIC" after the drink.
	_routine_line(latched, SpecialAffects.damage_words(combatants[latched].who.name, d, SpecialAffects.MAGIC))
	hurt(latched, d)
	if not combatants[latched].down and int(c.drink) > d:
		c.drink = int(c.drink) - d
	else:
		c.latched = -1
		if not combatants[latched].down and not c.down:
			c.turned_undead = true      # +0x10: forced to flee (_morale_check)
	c.moves = 0
	c.attacks = 0
	return true


## Category 14 (GAME.OVR 0xB6FC calls it first, each time the computer's turn loop has found
## a target and has movement left, so before every step or blow): gazes, the ankheg's spit
## and Tyranthraxus's breath, at the figure it goes for. (Lab, side chat 5: a basilisk's
## first turn picked its target, then gazed; the save came before anything else.)
func _act_powers(i: int) -> void:
	var c: Dictionary = combatants[i]
	var m: PartyMember = c.who
	var j: int = c.get("target", -1)
	if j < 0 or j >= combatants.size() or combatants[j].down:
		return
	var t: Dictionary = combatants[j]
	if m.has_affect(0x100 + 87):
		_eye_rays(i)
		return
	if m.has_affect(0x100 + 0x53):
		# Curse's petrifying gaze is aimed (content game.json effects_own 83; Combat Chat 92: Talonius' Curse magic.pas
		# EffAimedPetrifyingGaze, read only; DOSBox, Player 113's h5, the hooded medusa's first turn, draws 180-205: its
		# target dropped, a new pick with the can-be-targeted test (forced new, not relaxed: 16 + 10 picks, the party
		# invisible) found nobody, so no gaze, and it struck one of the two beside it (the d2 at draw 206); ours gazed
		# at invisible DURGIN, its turn's unchecked pick, and stoned him). Aimed as spell 65 (its range).
		c.target = -1
		var rng := magic.spell_range(i, 65) if magic != null else -1
		if not find_target(i, false, rng):
			c.target = -1
			return
		j = c.target
		t = combatants[j]
		message.emit("%s GAZES..." % m.name)
		var victim := j
		if m.has_affect(0x7F) and SpecialAffects.readied_with(t.who, SpecialAffects.WORD_MIRROR) != null:
			message.emit("%s REFLECTS IT!" % t.who.name)
			victim = i
		if not _save(combatants[victim].who, 1, 0):
			stone(victim)
		if c.down:
			return
	if m.has_affect(SpecialAffects.SB_GAZE):
		_sb_gaze(i)
		if c.down:
			return
		j = int(c.get("target", -1))
		if j < 0 or j >= combatants.size() or combatants[j].down:
			return
		t = combatants[j]
	if m.has_affect(SpecialAffects.SB_FIRE_ADJACENT) and not c.down:
		_sb_fire_adjacent(i)
		if c.down:
			return
		j = int(c.get("target", -1))
		if j < 0 or j >= combatants.size() or combatants[j].down:
			return
		t = combatants[j]
	if m.has_affect(SpecialAffects.SB_CONFUSING_GAZE):
		_sb_confusing_gaze(i)
		j = int(c.get("target", -1))
		if j < 0 or j >= combatants.size() or combatants[j].down:
			return
		t = combatants[j]
	for b in [[SpecialAffects.SB_OWN + 83, 7, SpecialAffects.COLD, "BREATHES COLD"],
			[SpecialAffects.SB_OWN + 104, 9, SpecialAffects.FIRE, "BREATHES FIRE"]]:
		# Silver Blades' dragon breaths (its own 83 cold, 104 fire; condition 14 after the gaze; Talonius' Silver Blades
		# magic.pas EffDragonBreath, read only): Curse's breath (three rays, 7 or 9 cells, the breather's max HP, half on a
		# save vs breath, three a fight, the turn ended), but held back when anyone in the cone is of its own side, fire too,
		# and the damage lines name no element. DOSBox (Combat 174, main 263's save C, the red hatchlings; lab
		# combat174/sb/h1.log 6.28-7.68, frames h1_6-h1_12): RED HATCHLING / BREATHES FIRE, then TOMAS / TAKES 5 POINTS /
		# OF DAMAGE, ALWYN 2, GARRET 2 and 5, TOMAS 5 and 5 (a figure in two rays hit twice).
		if m.has_affect(int(b[0])) and not c.down and c.moves > 0:
			_curse_breath(i, int(b[0]), 3, int(b[1]), true, int(b[2]), String(b[3]), false)
			if c.moves <= 0 and c.attacks <= 0:
				return
	for b in CH_BREATHS:
		# Champions' dragon breaths (its own ids; GAME.OVR handlers 0x33079 for 6, 83, 104, 0x32E32 for 90, 0x32AF5 for
		# 84, 0x32CDA for 85; code only, combat190 lab): each a save vs breath for half of the breather's max HP, the
		# lines naming no element (the type byte DS:0x6B31 carries the breath bit 0x20), and the turn ended.
		if m.has_affect(int(b[0])) and not c.down and c.moves > 0:
			if int(b[0]) == SpecialAffects.CH_OWN + 85:
				_ch_lightning_breath(i)
			else:
				_curse_breath(i, int(b[0]), int(b[1]), int(b[2]), bool(b[3]), int(b[4]), String(b[5]), false, int(b[6]),
						int(b[7]), bool(b[8]), int(b[9]))
			if c.moves <= 0 and c.attacks <= 0:
				return
	if m.has_affect(SpecialAffects.CH_OWN + 74) and not c.down:
		_lebaum_dispel(i)
	if m.has_affect(SpecialAffects.CH_OWN + 78) and not c.down and c.moves > 0:
		_lebaum_fireball(i)
		if c.down:
			return
	if m.has_affect(SpecialAffects.CH_OWN + 4) and not c.down and c.moves > 0:
		_aurak_turn(i)
		if c.moves <= 0 and c.attacks <= 0:
			return
	if m.has_affect(0x100 + 131):
		# Curse's hell hound (effect 131; Combat Chat 92: Talonius' Curse magic.pas EffBreatheFireAdjacent, read only;
		# not yet seen in DOSBox): a target pick as for spell 65, then d100: over 50 nothing; else a target beside it
		# (distance below 2) takes "BREATHES FIRE", 7 damage, half on a save vs breath, and the hound's turn ends.
		c.target = -1
		var reach := magic.spell_range(i, 65) if magic != null else -1
		var found := find_target(i, false, reach)
		if roll(1, 100, "%s breathes?" % m.name) <= 50 and found and range_of(c, combatants[c.target]) < 2:
			j = c.target
			c.moves = 0
			c.attacks = 0
			message.emit("%s BREATHES FIRE" % m.name)
			var fire := 7
			if _save(combatants[j].who, 3, 0):
				fire /= 2
			# The damage routine's line, fire (element 1): seen (Combat Chat 94, mkmon 6 68 in Tilverton's patrol)
			# "PHILIPPE TAKES 7 POINTS OF DAMAGE FROM FIRE", and TRAVIS the same.
			_routine_line(j, SpecialAffects.damage_words(combatants[j].who.name, fire, SpecialAffects.FIRE))
			hurt(j, fire, SpecialAffects.FIRE)
			return
		if not found:
			return
		j = c.target
		t = combatants[j]
	if m.has_affect(0x100 + 86):
		# Curse's acid spit (effect 86, a giant slug's; Combat Chat 131: Talonius' Curse magic.pas EffSpitAcidBreath,
		# read only): a target pick as for spell 65, then d100; within 6 squares of the pick, 30 or under "SPITS ACID"
		# for the spitter's max HP, half on a save vs breath, else "SPITS ACID AND MISSES"; the turn goes on at the
		# pick. DOSBox (check 912's fight, seed 11111111, draws 70-75): a slug's second d8 pick, d100 21, the save's
		# d20, then its d3 and blow; ours read 86 as Pool's level drain and drained three members.
		c.target = -1
		var reach86 := magic.spell_range(i, 65) if magic != null else -1
		var found86 := find_target(i, false, reach86)
		var r86 := roll(1, 100, "%s spits?" % m.name)
		if not found86 or range_of(c, combatants[c.target]) >= 7:
			return
		j = c.target
		t = combatants[j]
		if r86 <= 30:
			message.emit("%s SPITS ACID" % m.name)
			var acid := m.hp_max
			if _save(t.who, 3, 0):
				acid /= 2
			if acid > 0:
				_routine_line(j, SpecialAffects.damage_words(t.who.name, acid, SpecialAffects.ACID))
				hurt(j, acid, SpecialAffects.ACID)
		else:
			message.emit("%s SPITS ACID AND MISSES" % m.name)
		if c.down or t.down:
			return
	# Curse's breaths and the aimed paralysing gaze, in the original's order of condition 14 (90, 126, 128; each runs
	# whatever the one before did; Talonius' Curse magic.pas EffBreatheAcid, EffAimedParalyzingGaze, EffBreatheFire,
	# read only). DOSBox: main 234's check 1042 (1.80's black dragons, seed 11111111, draws 2775-2777): the dragon's
	# turn pick, the breath's own pick (spell 61's reach, 6: one enemy), the save, and its turn ended; ours stepped.
	var own_powers := false
	if m.has_affect(0x100 + 90):
		own_powers = true
		_curse_breath(i, 0x100 + 90, 1, 6, true, SpecialAffects.ACID, "BREATHES ACID")
	if m.has_affect(0x100 + 126) and not c.down:
		own_powers = true
		_curse_paralyzing_gaze(i)
	if m.has_affect(0x100 + 128) and not c.down:
		own_powers = true
		_curse_breath(i, 0x100 + 128, 3, 9, false, SpecialAffects.FIRE, "BREATHES FIRE")
	if own_powers:
		j = int(c.get("target", -1))
		if c.down or j < 0 or j >= combatants.size() or combatants[j].down:
			return
		t = combatants[j]
	if m.has_affect(SpecialAffects.CURSE_LIGHTNING) and round_no <= 4:
		_throw_lightning(i)
		return
	if m.has_affect(0x53):
		# Stoning gaze (0x10908): a readied Mirror turns it back on the gazer.
		message.emit("%s GAZES..." % m.name)
		var victim := j
		if m.has_affect(0x7F) and SpecialAffects.readied_with(t.who, SpecialAffects.WORD_MIRROR) != null:
			message.emit("%s REFLECTS IT!" % t.who.name)
			victim = i
		if not _save(combatants[victim].who, 1, 0):
			stone(victim)
		if c.down:
			return
	if m.has_affect(0x54) and not t.down and t.team != c.team and clear_line(c, t).y == 1:
		# A vampire's charming gaze (0x10AD2): save vs spells at -2.
		message.emit("%s GAZES..." % m.name)
		var tm: PartyMember = t.who
		var immune: bool = magic != null and magic.resists(tm, SpecialAffects.CHARM)
		if immune or _save(tm, 4, -2):
			message.emit("%s IS UNAFFECTED" % tm.name)
		else:
			# Effect 0x0B (0x10BD8: power the gazer's side x 128 + 12), stored as its handler leaves it (0xF05B:
			# + 0x20 + the figure's own side x 64), and a player character's control byte 0xB3 (0xF0E4); it stays
			# on a member after the fight (Combat Chat 45, as Charm Person's: the spell matrix, chs1).
			SpellCaster.add_affect(tm, CombatSpells.EFFECT_CHARM, 0, 0, (c.team << 7) | (t.team << 6) | 0x20 | 12)
			if tm.morale <= 0x7F:
				SpellCaster.set_control(tm, 0xB3)
			t.team = c.team
			t.quick = true
			t.target = -1
			message.emit("%s IS CHARMED" % tm.name)
	if m.has_affect(0x79) and not t.down and roll(1, 100, "spit?") <= 25 and range_of(c, t) < 4:
		# An ankheg's acid spit (0x11877), once: 8d4, half on a save vs breath. The spit is its whole turn: the
		# original ends the turn (0xBA:0x2637 at 0x118C6) before the message (Combat Chat 32: Player 30's p25j10,
		# draw 4108: ours went on to a bite).
		c.moves = 0
		c.attacks = 0
		message.emit("%s SPITS ACID" % m.name)
		var dmg := roll(8, 4, "acid spit")
		if _save(t.who, 3, 0):
			dmg /= 2
		m.affects = m.affects.filter(func(a): return not int(a.effect) in [0x79, 0x50])
		if dmg > 0:
			_routine_line(j, SpecialAffects.damage_words(t.who.name, dmg, SpecialAffects.ACID))
			hurt(j, dmg, SpecialAffects.ACID)
	# Tyranthraxus's breath (GAME.OVR 0x2A0F1): the 50% d100 (it breathes on 51-100) only once the round counter
	# DS:0x6DE3 is past 0 (it counts at each round's end, so not before or in round 1: ours'
	# round_no is that counter + 1); then the breath aims as a spell does, with a fresh target
	# pick (0x15FDF from the spell's aim, which becomes its target). Lab, Combat Chat 4: check
	# 5's Tyranthraxus drew his d6 twice in round 1 and no d100 (draws 793-794).
	if m.has_affect(0x58) and not t.down and (round_no <= 1 or roll(1, 100, "breathe?") > 50):
		c.target = -1
		if find_target(i):
			_breathe(i, int(c.target))


## Curse's dragon breath (effects 90 acid, 128 fire; Talonius' Curse magic.pas EffBreatheAcid and EffBreatheFire, read
## only): the effect's strength is set to 3 in the first round and each breath spends one (none left: no breath; so a
## dragon that can't breathe in the first round never does). The aim is spell 61's computer pick (a new target within
## its reach, 6; one that is helpless is refused, the spell's effect being paralysis), then the cone from the breather
## through it (`rays`, `reach`: acid 1 and 6, fire 3 and 9); acid is held back when the cone holds anyone of its own
## side. Each figure in it saves vs breath for half of the breather's max HP, in turn, and the breather's turn ends.
## When the breath's center line passes no figure, the original's side rays read its direction from a leftover stack
## byte: 222 (0xDE) at the dracolich's breath (DOSBox sk139e, main 234's check 1047, held before draw 2961: the cone's
## frame at DS:0xCAEC, its list empty, the line cut at (35,13)), which indexes past the side tables to the offsets (+4,+5)
## and (+2,+9): both rays run off behind the aim, and TOMAS, ours' side ray's figure, was not breathed on.
const BREATH_STALE_SIDES: Array = [Vector2i(4, 5), Vector2i(2, 9)]


## Champions' (`aim_spell`, `charges`, `reset_over`, `cloud`; GAME.OVR 0x33079, 0x32E32, 0x32AF5): the aim is that
## spell's computer pick (36 Animate Dead for the green dragon's, reach 5; only spell 61's refuses a helpless figure);
## the strength set to `charges` in the first round, and with `reset_over` whenever it is over 3 too (the monster's
## record loads it 255, so the white and red dragons and Maya breathe even when they can't in the first round, while a
## black or green dragon that can't keeps its 255); `cloud`: the green dragon's (combat_spells.gd cone_targets).
func _curse_breath(i: int, id: int, rays: int, reach: int, enemies_only: bool, kind: int, words: String,
		element_words := true, aim_spell := 61, charges := 3, reset_over := false, cloud := 0) -> void:
	var c: Dictionary = combatants[i]
	var m: PartyMember = c.who
	var rec: Dictionary = {}
	for a in m.affects:
		if int(a.effect) == id:
			rec = a
			break
	if rec.is_empty() or magic == null:
		return
	if round_no <= 1 or (reset_over and int(rec.value) > 3):
		rec.value = charges
	if int(rec.value) <= 0:
		return
	c.target = -1
	if not find_target(i, false, magic.spell_range(i, aim_spell)):
		return
	if aim_spell == 61 and CombatSpells.held(combatants[c.target].who):
		return
	var targets: Array[int] = magic.cone_targets(i, combatants[c.target].cell, rays, reach, BREATH_STALE_SIDES, null,
			cloud)
	if enemies_only:
		for k in targets:
			if not _enemy_of(c, k):
				return
	if targets.is_empty():
		return
	message.emit("%s %s" % [m.name, words])
	for k in targets:
		var tm: PartyMember = combatants[k].who
		var dmg := m.hp_max
		if _save(tm, 3, 0):
			dmg /= 2
		if tm.has_affect(SpecialAffects.CH_OWN + 73):
			# Champions' 73 (the dragons' and Maya's; condition 6, GAME.OVR 0x1324D): with the breath bit (DS:0x6B31 &
			# 0x20) the damage is 0 and "IS UNAFFECTED" (code only).
			message.emit("%s IS UNAFFECTED" % tm.name)
			continue
		if not element_words and (tm.has_affect(SpecialAffects.SB_IMMUNE_BREATH)
				or (kind & SpecialAffects.FIRE and tm.has_affect(SpecialAffects.SB_IMMUNE_FIRE))):
			# Silver Blades' breath (its mask 0x21 fire, 0x22 cold: the breath bit 0x20 and the element's) after the save:
			# a dragon's 73 and a fire giant's 93 (fire) bring it to nothing, and no line (Talonius' Silver Blades magic.pas
			# EffDragonBreath, effhndlr.pas EffImmuneBreath, EffImmuneFire, read only; Combat 176, code only).
			dmg = 0
		if dmg > 0:
			_routine_line(k, SpecialAffects.damage_words(tm.name, dmg, kind if element_words else 0))
			hurt(k, dmg, kind)
	rec.value = int(rec.value) - 1
	c.moves = 0
	c.attacks = 0


## Champions' breaths (`_act_powers`): id, rays, reach, enemies only, element, words, the aim's spell, the strength
## set, its reset over 3, the cloud. 6 (Maya) and 83 (white) cold and 104 (red) fire as Silver Blades' (one handler,
## 0x33079: reach 8, 7, 9; Maya's once a fight); 90 (black) acid as Curse's, one ray of 6; 84 (green) "breathes
## poison", aimed as spell 36 and spread 3 around the line's end, its own side too. 85 (blue): _ch_lightning_breath.
const CH_BREATHS: Array = [
	[SpecialAffects.CH_OWN + 6, 3, 8, true, SpecialAffects.COLD, "BREATHES COLD", 61, 1, true, 0],
	[SpecialAffects.CH_OWN + 83, 3, 7, true, SpecialAffects.COLD, "BREATHES COLD", 61, 3, true, 0],
	[SpecialAffects.CH_OWN + 84, 1, 3, false, 0, "BREATHES POISON", 36, 3, false, 3],
	[SpecialAffects.CH_OWN + 85, 0, 0, false, SpecialAffects.ELECTRIC, "", 51, 3, false, 0],
	[SpecialAffects.CH_OWN + 90, 1, 6, true, SpecialAffects.ACID, "BREATHES ACID", 61, 3, false, 0],
	[SpecialAffects.CH_OWN + 104, 3, 9, true, SpecialAffects.FIRE, "BREATHES FIRE", 61, 3, true, 0],
]


## Champions' blue dragon (its own 85; GAME.OVR 0x32CDA; code only): the strength set to 3 in the first round, none
## left no breath; aimed as a computer's Lightning Bolt (spell 51; nobody to aim at: no breath); "BREATHES!", then the
## bolt (0x315C6 on the aim's square, then 0x3167A walked 10 squares from the breather through the aim, as Lightning
## Bolt's), each figure it meets saving vs breath for half of the breather's max HP; the turn ended.
func _ch_lightning_breath(i: int) -> void:
	var c: Dictionary = combatants[i]
	var m: PartyMember = c.who
	var rec: Dictionary = {}
	for a in m.affects:
		if int(a.effect) == SpecialAffects.CH_OWN + 85:
			rec = a
			break
	if rec.is_empty() or magic == null:
		return
	if round_no <= 1:
		rec.value = 3
	if int(rec.value) <= 0:
		return
	var plan: Dictionary = magic._ai_plan(i, 51, true)
	if plan.is_empty():
		return
	var aim: Vector2i = plan.cell
	message.emit("%s BREATHES!" % m.name)
	view_flight(c.cell, aim)
	var dmg := m.hp_max
	var state := {"last": -1}
	var hit_one := func(p: Vector2i) -> bool:
		var k := occupant(p)
		if k >= 0 and k != int(state.last) and k != i:
			var t: PartyMember = combatants[k].who
			var hit := dmg / 2 if _save(t, 3, 0) else dmg
			if t.has_affect(SpecialAffects.CH_OWN + 73):
				message.emit("%s IS UNAFFECTED" % t.name)     # Champions' 73 (_curse_breath)
				hit = 0
			if hit > 0:
				_routine_line(k, SpecialAffects.damage_words(t.name, hit, 0))
				hurt(k, hit, SpecialAffects.ELECTRIC)
		state.last = occupant(p)
		return field != null and field.tile(p.x, p.y) >= 0 and not field.walkable(p.x, p.y)
	hit_one.call(aim)
	_bolt(c.cell, aim, 10, dmg, hit_one)
	rec.value = int(rec.value) - 1
	c.moves = 0
	c.attacks = 0


## Silver Blades' petrifying gaze (its own 58; Talonius' Silver Blades effhndlr.pas EffPetrifyingGaze, read only), run
## with the turn's other condition-14 powers: a target picked as spell 61's, an enemy only, else nothing; "GAZES...";
## when the gazer holds 59 and the target 72 (a readied mirror's marker) "REFLECTS IT!" and the gazer is the one who
## saves; a failed save vs petrification (+0) "IS TURNED TO STONE". DOSBox (Combat 174, main 263's save F, Marcus'
## pets; lab combat174/sb/op/m1_1, m1_2): MEDUSA / GAZES... on its own panel, then TOMAS / IS TURNED TO / STONE on the
## view moved to him; a gaze saved against prints nothing more (m1.log 10.27, 13.91). The gaze's picture flies to the
## target after GAZES..., and back after REFLECTS IT! (`flown`). Reflection seen in DOSBox (Combat 175, a lab-made save F
## with save E's readied Mirrors; lab combat175/sb/n1.log, op/n1_1-n1_6): MEDUSA / GAZES... / GARRET / REFLECTS IT!
## under the medusa's panel, then MEDUSA / IS TURNED TO / STONE.
func _sb_gaze(i: int) -> void:
	var c: Dictionary = combatants[i]
	var m: PartyMember = c.who
	c.target = -1
	var rng := magic.spell_range(i, 61) if magic != null else -1
	if not find_target(i, false, rng) or not _enemy_of(c, int(c.target)):
		c.target = -1
		return
	var j: int = c.target
	var t: Dictionary = combatants[j]
	message.emit("%s GAZES..." % m.name)
	flown.emit(i, j, 45)
	var victim := j
	if m.has_affect(SpecialAffects.SB_REFLECTABLE) and (t.who as PartyMember).has_affect(SpecialAffects.own_id(72)):
		message.emit("%s REFLECTS IT!" % t.who.name)
		flown.emit(j, i, 45)
		victim = i
	if not _save(combatants[victim].who, 1, 0):
		stone(victim, "IS TURNED TO STONE")


## Silver Blades' pyro-hydra (its own effect 67, condition 14; P250, Combat 222; Talonius' Silver Blades effhndlr.pas
## EffBreatheFireAdjacent, read only): from the second round (the rounds already ended, 1 or more) while the record's
## attacks byte (0x121; the pyro-hydra's 24) is at least that count, at its own target when beside it (distance under
## 2): "BREATHES FIRE", the flames' picture flies, a save vs breath, then 8 fire damage through the damage routine (the
## target's fire effects first; halved on the save), no line when nothing is left. The turn goes on. Ours before: 67
## held with no rule, the hydras never breathed.
func _sb_fire_adjacent(i: int) -> void:
	var c: Dictionary = combatants[i]
	var m: PartyMember = c.who
	var ended := round_no - 1
	if ended <= 0:
		return
	var g: PackedByteArray = m.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray())
	if g.size() <= 0x121 or g[0x121] < ended:
		return
	var j: int = int(c.get("target", -1))
	if j < 0 or j >= combatants.size() or combatants[j].down or range_of(c, combatants[j]) >= 2:
		return
	var tm: PartyMember = combatants[j].who
	message.emit("%s BREATHES FIRE" % m.name)
	flown.emit(i, j, 30)
	var saved := _save(tm, 3, 0)
	var fire := SpecialAffects.element_damage(tm, SpecialAffects.FIRE, 8)
	if saved:
		fire /= 2
	if fire <= 0:
		return
	_routine_line(j, SpecialAffects.damage_words(tm.name, fire, SpecialAffects.FIRE))
	hurt(j, fire, SpecialAffects.FIRE)


## Silver Blades' umber hulk (its own effect 70, condition 14 as the medusa's; P245, Combat 222; Talonius' Silver
## Blades effhndlr.pas EffReflectSpell, the handler table's 70, read only): spell 68's computer aim; a target found and
## beside it (distance under 2) gets "GAZES...", the gaze's picture flies, and a failed save vs spells (at 0) confuses it
## for 1d10 + 2 rounds, "STARES BLANKLY" (Silver's 35, ours' CURSE_CONFUSED as Silver's Confusion spell; its turns:
## combat_spells.gd confusion_turn). The hulk's turn goes on. Ours before: 70 held with no rule, the hulks never gazed.
func _sb_confusing_gaze(i: int) -> void:
	var c: Dictionary = combatants[i]
	var m: PartyMember = c.who
	c.target = -1
	var rng := magic.spell_range(i, 68) if magic != null else -1
	if not find_target(i, false, rng):
		c.target = -1
		return
	var j: int = c.target
	if range_of(c, combatants[j]) >= 2:
		return
	var tm: PartyMember = combatants[j].who
	message.emit("%s GAZES..." % m.name)
	flown.emit(i, j, 45)
	if not _save(tm, 4, 0):
		var rounds := roll(1, 10, "%s's blank stare" % tm.name) + 2
		for a in tm.affects:
			if int(a.effect) == SpecialAffects.CURSE_CONFUSED:
				tm.affects.erase(a)
				break
		SpellCaster.add_affect(tm, SpecialAffects.CURSE_CONFUSED, 0, rounds, int(c.team))
		message.emit("%s STARES BLANKLY" % tm.name)


## Curse's aimed paralysing gaze (effect 126, the dracolich's; Talonius' Curse magic.pas EffAimedParalyzingGaze, read
## only): the target dropped, then spell 36's computer aim; a found target gets "GAZES...", and a failed save vs
## paralysation paralyses it for 60 (strength 255). The turn goes on. Spell 36's entry seeks no enemy (byte 14 0:
## cbtacts.pas SelectSpellTarget aims at the caster itself), so no target is found and the gaze never comes: it only
## drops the target. DOSBox: main 234's check 1047 (the dracolich, seed 11111111, draws 2957-2961: its turn's pick, no
## gaze nor save, then its blow).
func _curse_paralyzing_gaze(i: int) -> void:
	var c: Dictionary = combatants[i]
	var m: PartyMember = c.who
	if magic == null:
		return
	c.target = -1
	if magic.table.field(36, 14) == 0:
		return
	if not find_target(i, false, magic.spell_range(i, 36)):
		return
	var tm: PartyMember = combatants[c.target].who
	message.emit("%s GAZES..." % m.name)
	if not _save(tm, 1, 0):
		SpellCaster.add_affect(tm, SpecialAffects.PARALYZED, 0, 60, 255)
		message.emit("%s IS PARALYZED" % tm.name)


## Tyranthraxus's breath (GAME.OVR 0x2A0F1; Combat Chat 4): its max HP (record 0x32) in
## lightning, half on a save vs breath, as Lightning Bolt goes (0x298D4, 0x29973): it starts on
## the square beside it towards its target (one step each way, past its own 2x2 body), hits
## the figure there, then walks a Bresenham line (0x2FCF2 / 0x2FE1E: 2 a straight step, 3 a
## diagonal one) on from there, away from it, with 20 half-moves; it stops at each new figure
## (hit), at a wall (it bounces back: a new line from the wall the other way, the budget less
## the half-moves walked) or when the budget is spent. Three breaths a fight (the effect's power
## counts down from 0xFF). Check 5's breath at draw 1147 hit three where ours' straight line hit two.
func _breathe(i: int, j: int) -> void:
	var c: Dictionary = combatants[i]
	var m: PartyMember = c.who
	message.emit("%s BREATHES!" % m.name)
	var dmg := m.hp_max
	var from: Vector2i = c.cell
	var to: Vector2i = combatants[j].cell
	var aim := Vector2i(from.x + signi(to.x - from.x), from.y + signi(to.y - from.y))
	if aim.x == from.x + 1:
		aim.x += 1
	if aim.y == from.y + 1:
		aim.y += 1
	_bolt_hit(aim, dmg)
	_bolt(from, aim, 10, dmg)
	for a in m.affects:
		if int(a.effect) == 0x58:
			if int(a.value) > 0xFD:
				a.value = int(a.value) - 1
			else:
				m.affects.erase(a)
			break
	c.moves = 0
	c.attacks = 0


## Curse's Tyranthraxus (effect 132; Combat Chat 95: Talonius' Curse magic.pas EffThrowLightning, LightningAttackAt,
## LightningPath, read only): while the round counter is under 4 (ours' round_no 1-4), "THROWS LIGHTNING", aimed as a
## computer's Lightning Bolt (spell 51; with nobody to aim at, his own square), 16d6 on the aim's figure (himself
## too), then a fresh 16d6 walked on 10 squares from it as Lightning Bolt's bolt (no first-bounce cost), each figure
## saving vs spells for half; then his turn ends.
func _throw_lightning(i: int) -> void:
	var c: Dictionary = combatants[i]
	var m: PartyMember = c.who
	message.emit("%s THROWS LIGHTNING" % m.name)
	var aim: Vector2i = c.cell
	if magic != null:
		var plan: Dictionary = magic._ai_plan(i, 51, true)
		if not plan.is_empty():
			aim = plan.cell
		magic.reveal(m)
	var lvl: int = m.caster_level(magic.table, 51) if magic != null else 6
	# EffThrowLightning animates the throw to the aim (CombatAnimateMovingIcon) first, then LightningPath each stretch:
	# the view follows both (Talonius' Curse magic.pas, read only; Combat Chat 111: main's finale door, ck111, where the
	# original's view at NESSA's first menu stood a square up and left of ours).
	view_flight(c.cell, aim)
	var first := roll(16, 6, "lightning")
	var state := {"last": occupant(aim)}   # the figure just hit (prevCr), none after a bounce
	_curse_bolt_hit(aim, first, lvl, -1)
	var dmg := roll(16, 6, "lightning bolt")
	var hit_one := func(p: Vector2i) -> bool:
		var wall := _curse_bolt_hit(p, dmg, lvl, int(state.last))
		state.last = -1 if wall else occupant(p)
		return wall
	_bolt(c.cell, aim, 10, dmg, hit_one)
	c.moves = 0
	c.attacks = 0


## A Curse bolt's hit on one square (LightningAttackAt): the figure there, unless it is `skip` (the one just hit),
## saves vs spells, then the damage handlers (special_affects.gd curse_magic_resistance: magic resistance first, at
## the thrower's level), half on the save; electricity, no line for 0. True at a wall.
func _curse_bolt_hit(p: Vector2i, dmg: int, lvl: int, skip: int) -> bool:
	var k := occupant(p)
	if k >= 0 and k != skip and not combatants[k].down:
		var t: PartyMember = combatants[k].who
		var saved := _save(t, 4, 0)
		var hit := dmg
		if SpecialAffects.magic_resists(t, 0, func(): return roll(1, 100, "%s resists" % t.name), lvl, 0):
			hit = 0
		hit = SpecialAffects.element_damage(t, SpecialAffects.ELECTRIC, hit)
		if t.has_affect(SpecialAffects.CURSE_ABSORB_ELECTRIC):
			roll(1, 8, "%s absorbs (dropped)" % t.name)
			t.hp += 8
			hit = 0
		if t.has_affect(SpecialAffects.CURSE_IMMUNE_MAGIC):
			hit = 0
		if saved:
			hit /= 2
		if hit > 0:
			message.emit(SpecialAffects.damage_words(t.name, hit, SpecialAffects.ELECTRIC))
			hurt(k, hit, SpecialAffects.ELECTRIC | SpecialAffects.MAGIC)
	return field != null and field.tile(p.x, p.y) >= 0 and not field.walkable(p.x, p.y)


## The bolt's hit on one square (0x298D4): the figure standing there, if any, takes `dmg`
## (half on a save vs breath). True if the square is a wall.
func _bolt_hit(p: Vector2i, dmg: int) -> bool:
	var k := occupant(p)
	if k >= 0:
		var t: Dictionary = combatants[k]
		var hit := dmg / 2 if _save(t.who, 3, 0) else dmg
		hit = SpecialAffects.element_damage(t.who, SpecialAffects.ELECTRIC, hit)
		# The hit's damage type is electricity and magic (DS:0x6819 = 0x0C), so the damage
		# routine (0x2C22E) runs magic resistance (0x11570) after the save: Tyranthraxus's own
		# breath bouncing back on him draws a d100 and he takes nothing (Player 6, seed
		# 12345678, draws 786 and 788).
		if hit > 0 and SpecialAffects.magic_resists(t.who, 0,
				func(): return roll(1, 100, "%s resists" % t.who.name), -1, 0):
			hit = 0
		if hit <= 0:
			message.emit("%s IS UNAFFECTED" % t.who.name)
			return field != null and field.tile(p.x, p.y) >= 0 and not field.walkable(p.x, p.y)
		message.emit(SpecialAffects.damage_words(t.who.name, hit, SpecialAffects.ELECTRIC | SpecialAffects.MAGIC))
		hurt(k, hit, SpecialAffects.ELECTRIC | SpecialAffects.MAGIC)
	return field != null and field.tile(p.x, p.y) >= 0 and not field.walkable(p.x, p.y)


## The bolt's walk on from `aim` (0x29973): see _breathe. `from` is the caster's square.
## `hit(cell) -> bool` (the wall flag) replaces the breath's _bolt_hit for a spell's bolt; `first` is the
## routine's first-bounce flag (Lightning Bolt passes 1, the breath 0: 0x29B79): at the first wall, when the
## caster stands 8 steps or fewer from it, 8 more steps are spent.
## The walk ends only on the void (the original's ground 0): ours' cells hold the picture, the original's the ground
## (picture + 1: Talonius' Curse combatst.pas PlotCell, read only), so picture 0 (a wall corner) is ground 1, a wall the
## bolt turns at; off the field (-1) is the void (Combat Chat 149, 5.50's mages' room ABAB, DOSBox mg149b held before
## draw 305: (26,14) holds 1; ours ended the bolt there and the mage behind NESSA never saved).
func _bolt(from: Vector2i, aim: Vector2i, reach: int, dmg: int, hit: Callable = Callable(),
		first := false) -> void:
	if from == aim:
		return
	var budget := reach * 2
	var sgn := 1
	var last := occupant(aim)
	# Curse (game.json curse_bolt; Talonius' Curse magic.pas LightningPath / LightningAttackAt, read only; Combat Chat 99,
	# Player 123's p123c0 draw 756 and p123d0 draw 172): the budget loses only the steps since the last stop (lastDist,
	# a byte kept across a bounce, so the first stop after one wraps it and ends the bolt), and a wall turns the bolt only
	# in a 3D area (VIEW_3D: taken as 1, the fights so far are all in one) when the last square didn't (`blocked`, cleared
	# on each plain square walked).
	var curse: bool = GameData.game().get("curse_bolt", false)
	var last_dist := 0
	var blocked := false
	while budget > 0:
		var end := aim + (aim - from) * sgn * budget
		var w := _walker(aim, end)
		while true:
			var seg_from: Vector2i = w.cur
			while true:
				if w.cur == end:
					break
				var moved := _walk_step(w)
				var fig := occupant(w.cur)
				var ground: int = field.tile(w.cur.x, w.cur.y) if field != null else 1
				if curse and ground >= 0 and (field == null or field.walkable(w.cur.x, w.cur.y)):
					blocked = false
				if not moved or (fig >= 0 and fig != last) or ground < 0 \
						or (field != null and not field.walkable(w.cur.x, w.cur.y)):
					break
				if int(w.steps) >= budget:
					break
			var cur: Vector2i = w.cur
			last = occupant(cur)
			var ground2: int = field.tile(cur.x, cur.y) if field != null else 1
			if ground2 < 0:
				budget = 0
			if curse:
				view_flight(seg_from, cur)     # LightningPath animates each stretch (CombatAnimateMovingIcon) before its hit
			var wall: bool = hit.call(cur) if hit.is_valid() else _bolt_hit(cur, dmg)
			if curse:
				wall = wall and not blocked
				blocked = wall
			if wall:
				if first:
					var back := _walker(cur, from)
					while _walk_step(back):
						pass
					if int(back.steps) <= 8:
						w.steps = int(w.steps) + 8
				first = false
				aim = cur
				sgn = -sgn
				last = -1
			if curse:
				last_dist = (int(w.steps) - last_dist) & 0xFF
				budget = budget - last_dist if last_dist < budget else 0
				last_dist = int(w.steps) & 0xFF
			else:
				budget = 0 if int(w.steps) >= budget else budget - int(w.steps)
			if wall or budget <= 0:
				break
	return


## A Bresenham walker as the original's (0x2FCF2): x-major only when |dx| > |dy|.
func _walker(a: Vector2i, b: Vector2i) -> Dictionary:
	var dx := absi(b.x - a.x)
	var dy := absi(b.y - a.y)
	var w := {"a": a, "b": b, "dx": dx, "dy": dy, "sx": signi(b.x - a.x), "sy": signi(b.y - a.y),
		"cur": a, "steps": 0}
	if dx > dy:
		w.err = dy * 2 - dx
		w.d1 = (dy - dx) * 2
		w.d2 = dy * 2
	else:
		w.err = dx * 2 - dy
		w.d1 = (dx - dy) * 2
		w.d2 = dx * 2
	return w


## One step (0x2FE1E): false at the end of the line.
func _walk_step(w: Dictionary) -> bool:
	var cur: Vector2i = w.cur
	if int(w.dx) > int(w.dy):
		if cur.x == w.b.x:
			return false
		if int(w.err) >= 0:
			cur.y += int(w.sy)
			w.err = int(w.err) + int(w.d1)
			w.steps = int(w.steps) + 3
		else:
			w.err = int(w.err) + int(w.d2)
			w.steps = int(w.steps) + 2
		cur.x += int(w.sx)
	else:
		if cur.y == w.b.y:
			return false
		if int(w.err) >= 0:
			cur.x += int(w.sx)
			w.err = int(w.err) + int(w.d1)
			w.steps = int(w.steps) + 3
		else:
			w.err = int(w.err) + int(w.d2)
			w.steps = int(w.steps) + 2
		cur.y += int(w.sy)
	w.cur = cur
	return true
