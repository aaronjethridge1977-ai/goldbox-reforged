class_name CombatScreen
extends Control
## The combat screen: a 7 x 7 window onto the battlefield (as the original shows it), the
## selected combatant's details on the right, and the command line below.
##
## Setting up (test battles):
##   Arrows: move the view    Tab: next combatant (the view centres on them)
##   PgUp/PgDn: previous/next set battle of this area    +/-: monsters nearer/further
##   F: fight    Esc: leave
## Fighting (rules in Combat; the party here is a copy, so test fights hurt nobody):
##   Arrows, Home/PgUp/End/PgDn (or the keypad): step, or attack the enemy in that direction
##   Space: done    Q: let the computer fight for this character    Esc: leave
## The monsters come from the area's own set battles (LOAD_MON ... COMBAT in its event
## script: monster, count, icon); an area without any falls back to each monster in turn.

signal closed
## After a real (event) fight: 1 = the party won, 2 = the party fell.
signal finished(result: int)
## A player answered YES at "ATTACK ALLY:" (the game sets 0x6E33 = 1; chat 17).
signal ally_attacked

const VIEW_CELLS := 7
const CELL := 24
## RANDCOM's pictures 0x26 (ground 0x1E) and 0x27 (ground 0x1F, a fallen party member), P40; Silver Blades' are
## DUNGCOM's (game.json arena_pictures, P225): CombatSpells.CLOUD_GROUND and Battlefield.picture("body").
const SCALE := 3

var _field: Battlefield
var _art: CombatArt
var _undead_loads := 0     # Champions: the fight's LOAD_MONs of undead records (_turn_offered)
var _party: Array[PartyMember] = []
var _monsters: Array[PartyMember] = []
var _combatants: Array = []      # [{who: PartyMember, team: 0 party / 1 monsters, cell: Vector2i, icon: Image}]
var _selected := 0
var _last_dropped: Array[GameItem] = []
var _last_paid: Array = []       # Combat.paid of the fight just left (main's award; Combat Chat 53)
var _last_rounds := 0          # rounds() after _leave: main adds them to the clock (finished)
var _aiming := false          # AIM: choosing a target
var _aim_list: Array[int] = []
var _aim_index := 0
var _reaim := -1              # the aim entry an aimed blow left from (-1: none), for the aim after it
# CAST: "" (not casting), "choose" (the spell list) or "aim" (where it goes)
var _casting := ""
var _spell_list: Array[int] = []
var _spell_index := 0
var _spell_id := 0
var _spell_cell := Vector2i.ZERO
var _spell_picks: Array[int] = []
var _picks_left := 0          # the aim's picks still to make (GAME.OVR 0x14AD1's count)
var _pick_budget := -1        # Curse's area code 5: the picks' budget (combat_spells.gd weighted_pick), -1 for none
var _pick_vote := 0           # the weights picked so far
var _view := Vector2i.ZERO       # top-left cell of the 7x7 window
var _facing := 0
var _morale_base := 99      # the encounter's morale (from the script)
## Set by the caller just before a scripted fight: ECL 0x6E70, 0x6E71, 0x6E72 (bytes, signed)
## (monsters' to-hit, the party's to-hit, the party's movement); see Combat.
var area_mods: Array[int] = [0, 0, 0]
## The area's ECL block (0x49F2, main sets it): the original's clutter skips bones and flowers
## in block 10 (GAME.OVR 0xC67B tests DS:0x84DC, its copy of the block).
var area_block := 0
## The loaded wall set (main sets it; Pools' dungeon field is DUNGCOM's block of this id: _field_block).
var wall_set := -1
## Set by main before a scripted fight in the wilderness bands (the original's view DS:0x49FA
## 2-4): [band 0-2, x, y, ECL 0x4AB3]; empty elsewhere. See Battlefield.make_wild.
var wild: Array = []
## Set by main before a fight on Curse's overland map (the cell 0x4BE6 at 0): the place number (0x4CA1) whose class
## byte steers the field (CurseWild); -1 elsewhere.
var curse_wild := -1
## Set by main before a scripted fight: ECL 0x49E6 is 0 (the wilderness view). COMBAT (GAME.OVR
## 0x253D) takes the lesser of the approach distance (ECL 0x6DC1) and 0x7955's open squares
## ahead, and 0x7955 with 0x49E6 at 0 sets 0x6DC1 to 2 and gives 2: the fight starts at 2
## whatever the event's own maximum and advances (8:27's kobolds, main's ready check).
var open_two := false
## Set by main before a scripted fight: ECL 0x49F3 above 0 (the Pools engine's river on the wilderness field; PoolsWild).
var wild_river := false
var _pools_wild := false    # this fight's field is PoolsWild's (open_two as the fight opens, the game's pools_wild)
var anti_magic := false                  # set by main before a fight: ECL 0x49E5 above 0 (the shell)
var _surprise := 0          # the script's ambush flag
var _px := 0
var _py := 0
var _distance := 0
var _mon_file := 1
var _monster_teams: Array[int] = []
var _monster_morale: Array[int] = []   # a script's morale per loaded creature (EclVM.monster_morale), -1 none
## Dev shortcut (M6, PlayBot): the next scripted fight is won at once. Debug builds only.
var dev_auto_win := false
## Dev only (M6): asked at each new round with the round number; true ends the fight as won
## (the bot's stalemate rule: nobody has been hurt for many rounds).
var dev_round_check: Callable
var _dev_win_now := false
var dev_flee := false               # dev (chat 15): the next scripted fight is fled at once
var dev_win_if: Callable          # (rows) -> bool, asked as each scripted fight opens   # each loaded creature's 0x6C0C (0x80: fights for the party)
var _encounters: Array = []      # [{monsters: [[id, count, picture]], text}]
var _enc_index := 0
var _pictures: Array[int] = []   # icon id for each of _monsters
var _types: ItemTypes
var _game_path := ""

var _combat: Combat = null
var _messages := PackedStringArray()
## P16 (side chat 4): the original's pacing of a fight's messages (lab, 2026-11-14, the Slums orcs
## filmed at 30 frames a second at game speeds 0, 4 and 9). A blow's message appears about 0.2 s
## after the blow, stays game speed x 0.2 s (0.8 s at 4, 1.8 s at 9, a flash at 0) and is cleared
## before the next; "GOES DOWN ..." is added under the blow's lines, "YOUR TEAMMATE IS DYING" goes
## on row 24. The next figure acts only once its messages are shown. Display only: off in headless,
## --play, --keys and --fast runs (the lab's --anim turns it on there), so the bot, the coverage
## runs and the lab's replays are unchanged.
const MESSAGE_GAP := 0.2
const TURN_START := 0.05
## Curse (Speaker.plays_out(), as for the 0.04 s blow): a computer-run figure's first draw comes ~0.01 s after the
## draws that pick it (Talonius' Curse combat.pas: no delay before CombatAiControl; read only). DOSBox at cycles 15000
## (Combat Chat 126, Tilverton's patrol, a time-stamped dice trace, all 1237 draws equal with ours): the pick -> the
## first step draw 0.008-0.016 s in 13 of 16 turns (3 at ~0.055), the pick -> the first to-hit 0.048-0.068 s over 14
## (that 0.01 and MakeAttack's ~0.04). Ours waited Pool's filmed TURN_START.
const TURN_START_CURSE := 0.01
var _panel_msgs := PackedStringArray()      # paced: the messages now on the right
var _pending_msgs := PackedStringArray()    # paced: still to be shown
var _pending_subj: Array[int] = []           # each one's Combat.fx_subject when it was said
var _row24_msg := ""
# A player's aimed spell (Combat Chat 23, DOSBox, save E's Bakshi, Sleep; GAME.OVR 0x27D60): "<NAME> CASTS A SPELL"
# first, rows 23-24 empty, for a message's time (_announcing), then the aim; after TARGET no second line: the
# spell's lines show under the aim's rows 23-24, left as they were (_aim_rows_kept) until the last one.
var _announcing := false
var _announced := false
var _aim_rows_kept := false
var _kept_row23 := ""             # row 23 as the aim left it (SPELL:<name> or ITEM:<name>), kept through the lines
var _aim_end := false              # the cast's end frame: row 23 cleared, the AIM row kept (Combat Chat 67)
var _kept_prompt := ""
# A computer-run cast (no CASTS A SPELL before an aim; GAME.OVR's computer turn): at speed 0 the original shows no CASTS
# A SPELL line (at higher speeds it stays the speed's pause first: Combat Chat 99) but SPELL:<name> on row 23 with the caster's box still on, then the box off, the cast pose and the spark at once,
# and row 23 stays through the spell's lines (DOSBox, Combat Chat 69-70: check 526's fight, o526a / o70a: ELWEN's
# HOLD PERSON f1087-f1105, her instant SLEEP f134-f183, CEDRIC's PRAYER f1246; ours drew the pose alone 0.2 s, then
# SPELL: on row 24 for the spark only). The caster waiting for its SPELL: line (-1: none).
var _ai_cast_at := -1
var _ai_cast_dry := 0.0     # that cast finds nothing to aim at: how long its SPELL: line shows (_on_spell_dropped)
var _kept_items := []
var _kept_lit := 0
var _cast_announced := false
const CAST_MARK := "\u0001CAST"
const BLOW_MARK := "\u0001BLOW"     # P205: a free blow begins (its attacker in _pending_subj)
const BACK_MARK := "\u0001BACK"     # P205: the free blow is over (the mover in _pending_subj)
const FLY_MARK := "\u0001FLY"       # Silver Blades' gaze: a picture flown (its figures and pace in _fly_queue)
var _draining := false
var _muted := false
## P16 step 3: computer turns step by step (lab: the view's corner read from the battlefield
## record, DS:[0x6716] bytes 2-3, through a whole fight). GAME.OVR 0x30F0E keeps a cell in view:
## if it is more than `margin` from the view's centre on an axis, the centre moves onto it on
## that axis (centre column 3-46, row 3-21). A turn starts with the actor at margin 2; a computer-run step
## keeps the new cell in the 7x7 view (margin 3; GAME.OVR 0x12F0D: if it was off the view, the
## walker's own cell comes within 2 first), a step the player makes keeps it within 1; a
## hand-to-hand blow brings its target within 2 (0xB9F5: the cell beside the attacker toward it). Steps come
## about 0.15 s apart; a monster's or QUICK member's first TURN_START after its turn starts (Combat
## Chat 12: the original's first step is in the frame after the panel's). "MOVE/ATTACK, MOVE
## LEFT = n" is on row 24 while a computer turn walks; the actor's grey box goes once it acts.
## P16 step 4: blows and missiles (lab, filmed): the attacker shows its attack pose (icon block
## + 128) from the blow until its messages are done. A missile flies from the attacker's square to
## the target's in 8-pixel steps (a dart ~720 px/s, Magic Missile ~240), once a volley, before
## the first message; a target off the view first brings the view's centre to the midpoint
## (rounded up). Darts, arrows and quarrels fly as the arrow for their direction, a sling's stone
## and other thrown weapons as COMSPR's two-frame stone and axe.
signal flight_done
var _posed := -1
## P205: the figure whose panel shows while its free blow's lines are up (-1: the selected figure's). Both games' free
## attack is the ordinary attack routine: the attacker's panel drawn, the attacker turned to strike, Delay(100), its
## lines; after it the mover's panel again if the mover still stands (Talonius' Pool v1.3 MoveOpportunityAttacks /
## CombatAttack and Curse AttacksOfOpportunity / MakeAttack, cbtacts.pas, read only).
var _panel_for := -1
var _turn_cleared := false   # Curse: a figure's turn began and no line has come since (the panel cleared)
var _message_count := 0   # every message so far (_messages keeps only the last six)
var _flying := false
var _aim_flying := false     # AIM's box flying from the last figure to the new one (fight_menu aim_box_flight)
var _box_flight_id := 0
var _box_flight_end := Vector2i.ZERO     # the view the box's flight ends with
var _box_flight_start := Vector2i.ZERO
var _box_flight_from := Vector2i.ZERO     # the square the box's flight left
var _flight := {}          # {img: Image, at: Vector2i} while a missile is drawn
var _fly_queue: Array = []    # Silver Blades' gaze flights waiting for their FLY_MARK: [from, to, ms]
var _spell_flight := {}
var _cast_sound := 0         # the sound of the spell whose CASTS / USES line is still to show
var _hold_seq: Array = []    # Hold Person's targets as taken, last aimed first: [name, cell, flown to before its line]
var _hold_from := Vector2i.ZERO
var _spell_hits: Array[int] = []   # figures the last spell reached, not yet shown
var _sparkle := -1                 # the figure showing a spell's sparkles
var _after_sparkles := false       # the last line shown had sparkles: the next follows with no gap (Combat Chat 67)
var _spark_who := -1               # the figure the burst's frames were started on, and when (msec)
var _spark_t0 := 0
## The picture shown on a figure the spell reaches (COMSPR block and its second frame): the sparkles (picture 0x12)
## for most spells; the burst (0x13: GAME.OVR 0x298D4 the bolt's hit on a square, 0x2A1C6) for Fireball, Lightning
## Bolt and the Javelin of Lightning (P86, seen in DOSBox, Combat Chat 42).
var _hit_pic: Array = [9, 137]
## Lightning Bolt's and the Javelin's walk (P86): the squares still to crackle through (CombatSpells.bolt_path, taken
## at the first hit's line) and where the crackle is.
var _bolt_walk: Array[Vector2i] = []
var _bolt_on := false
var _bolt_started := false
var _crackle_at := Vector2i.ZERO
## A figure struck down stays standing through the blow's message; its fall shows COMSPR's
## skull (block 11) on its square while "GOES DOWN ..." is up, then the square is empty (lab:
## Bakshi and the orcs at speed 4, 0.8 s).
var _lingering: Array[int] = []
var _last_hurt := -1     # the figure whose effect line was shown last (its fall, if any, comes next)
var _skulls: Array[int] = []    # a spell's missile, flown after its "CASTS A SPELL" (P16)
var _box_off := false
## A member's own MOVE after a step: no box. The box is drawn only by the menu's view (DisplayMapViewCentered with the
## cursor on); a step draws the view again without it (Talonius' Pool v1.3 and Curse cbtmap.pas, read only). DOSBox,
## Combat 205 (main's sg042): DORN boxed at his menu and in MOVE before a step (w00, x00-x10), no box after his step
## (y00-y10); ours kept the box on the mover all through MOVE.
var _move_stepped := false
var _move_label := ""
var _moves_after_step := 0    # the figure's moves (half-moves) at its turn's start or after its last step: the label before GUARDING
var _turn_weapon_of := -1   # paced: the figure whose turn began, and its weapon line then
var _turn_weapon := ""
var _shown_by := {}      # paced: attackers whose blows were shown in this run of messages
signal messages_shown
static var _paced := -1
var _ai_timer: Timer
var _result := 0
var _event_fight := false

var _picture: TextureRect
var _info: Label
var _prompt: Label


## The field's picture block in a VGA game (Pools; CombatArt.VGA_KEY's note, Talonius' Pools combatst.pas
## LoadCombatTileSet, read only): in a dungeon the wall set's id (its low byte), outdoors the area's tile set (game.json
## backdrop.tile_set_cell, engine 0xD039) when 1 or 2, else 0. Other games: block 1.
func _field_block(outdoors: bool) -> int:
	if not EgaPicture.vga_game():
		return 1
	if not outdoors:
		return wall_set & 255 if wall_set > 0 else 1
	var cell := String(GameData.game().get("backdrop", {}).get("tile_set_cell", ""))
	var t := int(GameScreen.read_cell.call(cell.hex_to_int())) if cell != "" and GameScreen.read_cell.is_valid() else 0
	return t if t == 1 or t == 2 else 0


## Starts a test battle at map square (px, py) facing `facing` (0..3 = N E S W) against
## the set battles in `script` (monsters from MON<mon_file>CHA).
func open_test(game_path: String, map: GeoMap, px: int, py: int, facing: int,
		party: Array[PartyMember], mon_file: int, script: EclScript, load_now: bool = true) -> void:
	_game_path = game_path
	_show_area = show_area_on()
	_field = Battlefield.build(map, px, py)
	_px = px
	_py = py
	_art = CombatArt.load_set(game_path, false, _field_block(false))
	_party = party
	_morale_base = 99
	_surprise = 0
	_facing = facing
	_mon_file = mon_file
	if _types == null:
		_types = ItemTypes.load_file(game_path)
	_encounters.clear()
	if script:
		for e in script.encounters():
			var rows := []
			for row in e.monsters:
				if row[0] >= 0:
					rows.append([row[0], maxi(row[1], 1), row[2] if row[2] >= 0 else row[0]])
			if not rows.is_empty():
				_encounters.append({"monsters": rows, "text": e.text})
	if _encounters.is_empty():
		# Combat 220: a game with one monster set (game.json monster_file) lists that set's (Death Knights on disk 2).
		var set_no := int(GameData.game().get("monster_file", 0))
		var cha := DaxFile.open(game_path.path_join("MON%dCHA.DAX" % (set_no if set_no > 0 else mon_file)))
		var ids: Array = cha.ids() if cha else []
		ids.sort()
		for id in ids:
			_encounters.append({"monsters": [[id, 6, id]], "text": ""})
	_enc_index = 0
	_distance = Placement.encounter_distance(_field, px, py, facing)
	_combat = null
	_result = 0
	_drain_notes = []
	_event_fight = false
	_messages.clear()
	if _picture == null:
		_build()
	if load_now:    # (an event fight loads its own monsters next: a record loaded here
		_load_monsters()   # would roll its colours a second time, see load_monster)
	visible = true


## A fight started by an event script: the real party against `rows` ([[id, count,
## picture], ...]) from MON<mon_file>, `max_distance` and `advances` from the script's
## SPRITE_START / SPRITE_ADVANCE. Emits `finished` when it is over.
func open_event(game_path: String, map: GeoMap, px: int, py: int, facing: int,
		party: Array[PartyMember], mon_file: int, rows: Array, max_distance: int, advances: int,
		morale_base: int = 99, surprise: int = 0, extra: Array[PartyMember] = [],
		teams: Array[int] = [], morale: Array[int] = []) -> void:
	open_test(game_path, map, px, py, facing, party, mon_file, null, false)
	_extra_monsters = extra
	_monster_teams = teams
	_monster_morale = morale
	_event_fight = true
	_morale_base = morale_base
	_surprise = surprise
	_encounters = [{"monsters": rows, "text": ""}]
	_enc_index = 0
	_pools_wild = open_two and PoolsWild.active()
	var open_ahead := Placement.encounter_distance(_field, px, py, facing, 2)
	_distance = 2 if open_two else maxi(mini(open_ahead, max_distance) - advances, 0)
	open_two = false
	_load_monsters()
	_start_fight(dev_seed, false)
	var lead_rule: Dictionary = GameData.game().get("leadership", {})
	if not lead_rule.is_empty():
		# Death Knights: the leaders take their followers before the field shows (Combat.leadership); the page waits for a
		# key (shown wherever there is a screen, a lab's typed keys too).
		var lead := _combat.leadership(lead_rule)
		if not lead.is_empty() and DisplayServer.get_name() != "headless" and bool(lead_rule.get("page", true)):
			_lead_page = lead
			_refresh()
			await _lead_key
			_lead_page = []
			_scr.clear()     # the page's frame cells forgotten (the fight's frame joins only its own)
	if dev_win_if.is_valid() and dev_win_if.call(rows):
		dev_auto_win = true
	if dev_flee and DevShortcuts.allowed():
		# Dev shortcut (M6 coverage runs, chat 15): the whole party gets away at once, so the
		# script's "fled" side (0x6DC7 = 129) plays.
		dev_auto_win = false
		for c in _combat.combatants:
			if c.team == 0:
				c.down = true
				c.fled = true
				(c.who as PartyMember).status = PartyMember.STATUS_RUNNING
	dev_flee = false
	if dev_auto_win and DevShortcuts.allowed():
		# Dev shortcut (M6): the enemies fall at once; experience and treasure as for a win.
		for c in _combat.combatants:
			if c.team == 1:
				c.down = true
		_combat.decided = true     # won now: no round played out, no CONTINUE BATTLE
	dev_auto_win = false
	_advance()


## Testing aid: a battle with given monsters ([[id, count, picture], ...]) and distance;
## writes the whole battlefield with everyone on it to `image_path` and prints each
## combatant's cell. Used by the lab to compare with the original.
func run_check(game_path: String, map: GeoMap, px: int, py: int, facing: int,
		party: Array[PartyMember], mon_file: int, rows: Array, distance: int, image_path: String) -> void:
	open_test(game_path, map, px, py, facing, party, mon_file, null)
	_encounters = [{"monsters": rows, "text": ""}]
	_enc_index = 0
	_load_monsters()
	if distance >= 0:
		_distance = distance
		_load_monsters()
	for e in _combatants:
		print("%s %s %d %d  move %d morale 0x%02X int %d classes 0x%02X size 0x%02X att2 %d weapon %s" % ["party" if e.team == 0 else "monster",
			e.who.name, e.cell.x, e.cell.y, e.who.movement, e.who.morale,
			e.who.stats[1] if e.who.stats.size() > 1 else 0, e.who.class_flags, e.who.size, e.who.half_attacks_2,
			e.who.weapon.name if e.who.weapon else "-"])
	if image_path != "":
		var full := Image.create_empty(Battlefield.WIDTH * CELL, Battlefield.HEIGHT * CELL, false, Image.FORMAT_RGBA8)
		full.fill(Color8(85, 85, 85))
		for y in Battlefield.HEIGHT:
			for x in Battlefield.WIDTH:
				var ti := _art.tile(_field.tile(x, y))
				if ti:
					full.blit_rect(ti, Rect2i(0, 0, CELL, CELL), Vector2i(x * CELL, y * CELL))
		for e in _combatants:
			var icon: Image = e.icon
			if icon:
				var src := icon
				if _mirrored(e.dir):
					src = icon.duplicate() as Image
					src.flip_x()
				full.blend_rect(src, Rect2i(Vector2i.ZERO, src.get_size()), e.cell * CELL)
		full.save_png(image_path)


## Thrown weapons left lying on the field (found with the treasure after a win).
func dropped_items() -> Array[GameItem]:
	return _combat.dropped if _combat != null else _last_dropped


## The party members a won fight's experience goes to: those still in it at its end (Combat.finish()).
func paid_members() -> Array:
	return _combat.paid if _combat != null else _last_paid


## Testing aid: the encounter's morale for the next fight.
func set_morale_base(value: int) -> void:
	_morale_base = value


## The monsters brought down in the fight just finished (for experience and treasure).
## Rounds fought (a minute of game time each: GAME.OVR 0xA093 calls the clock routine 0x241A1
## at each round's end). Kept past _leave, which runs before `finished` (main's request: the
## clock lost the fight's minutes, checks 3 and 10).
func rounds() -> int:
	return _combat.round_no if _combat != null else _last_rounds


## Party members who fought on the monsters' side (turned: record 0x10E = 1 or a script's 0x81).
func turned_members() -> Array:
	var out := []
	for c in _combatants:
		if c.team == 1 and c.who in _party:
			out.append(c.who)
	return out


## The foes the fight's end counts: down and not got away, and Champions' reserve still off the field (record status 9,
## never gated in), as the original counts every hostile figure neither OKAY nor RUNNING (Talonius' Curse and Silver
## postcbt.pas DetermineLootExp, read only). DOSBox, Combat 282 (Duerghast's death knight, ECL3.82 0x9B22: three
## minotaurs, SIR LEBAUM and four GHASTs at status 9): 1972 each = (3 x 1092 + 4708 + 4 x 262 + 7 pluses x 400) / 6; ours
## left the ghasts out, 1797. Only where game.json sets "reserve_exp": Pools' ten tile-set copies at status 9 (Combat 243)
## count for nothing (DOSBox, Combat 287: the Cave of the Beholder's patrol, six cockatrices, four basilisks and a
## dracolisk with ten GREAT BASILISKs at status 9 off the field: 3254 each = 19528 / 6, the basilisks left out).
func defeated() -> Array:
	var out := []
	var reserve_exp := bool(GameData.game().get("reserve_exp", false))
	for c in _combatants:
		if c.team == 1 and (c.get("down", false) and not c.get("fled", false) or reserve_exp and c.get("reserve", false)):
			out.append(c.who)
	return out


## Testing aid: fights the check battle to the end with the computer on both sides and the
## given dice seed, printing every roll and message (for the lab).
## `plan` "away" replays the lab's free-attack check: party members wait until a monster
## attacks them, then the attacked one steps straight back (away from the monsters).
func run_fight(seed_value: int, plan: String = "") -> void:
	_start_fight(seed_value)
	for c in _combat.combatants:
		c.quick = c.team == 1 or plan == ""
	var attacked := {}
	_combat.message.connect(func(t: String) -> void:
		for c in _combat.combatants:
			if c.team == 0 and t.contains(" ATTACKS %s" % c.who.name):
				attacked[c.who.name] = true)
	var guard := 0
	var stop := false
	while not stop and guard < 5000:
		guard += 1
		var t := _combat.next_turn()
		if t == Combat.ASK_CONTINUE:
			print("CONTINUE BATTLE: NO")
			_combat.continue_battle(false)
			continue
		if t < 0:
			break
		var c: Dictionary = _combatants[_combat.active]
		if plan == "use" and c.team == 0 and _combat.magic != null:
			# Lab check: each member with a readied item that casts uses it once, at the nearest
			# enemy (or itself, for a potion), then fights on Quick.
			var used := false
			for it in c.who.items:
				var id := CharacterSheet.item_spell(c.who, it) if it.readied else 0
				if id == 0 or c.has("used"):
					continue
				var best := -1
				for j in _combatants.size():
					if _combatants[j].team != 0 and not _combatants[j].down and (best < 0 or
							_combat.range_of(c, _combatants[j]) < _combat.range_of(c, _combatants[best])):
						best = j
				var picks: Array[int] = [best if _combat.magic.table.field(id, 14) != 0 else _combat.active]
				var at: Vector2i = _combatants[picks[0]].cell
				print("== %s uses %s (spell %d) at %s (%s)" % [c.who.name, it.name, id, at,
					_combat.magic.why_not(_combat.active, id, at)])
				if _combat.magic.aim_kind(id) == "self" or _combat.magic.why_not(_combat.active, id, at) == "":
					c["used"] = true
					_combat.magic.cast(_combat.active, id, at, picks, it)
					used = true
					break
			if used:
				continue
			if not c.has("used"):
				for it in c.who.items:
					if it.readied:
						print("   %s has %s (spell %d, class %d, slot %d)" % [c.who.name, it.name,
							CharacterSheet.item_spell(c.who, it), c.who.class_flags, CharacterSheet.types.slot(it.type)])
				c["used"] = true
			c.quick = true
		if plan == "cast" and c.team == 0 and _combat.magic != null:
			# Lab check: each caster casts its first combat spell at the nearest enemy (or
			# itself), then fights on Quick.
			var list := _combat.magic.castable(_combat.active)
			if not list.is_empty():
				var id: int = list[0]
				var best := -1
				for j in _combatants.size():
					if _combatants[j].team != 0 and not _combatants[j].down and (best < 0 or
							_combat.range_of(c, _combatants[j]) < _combat.range_of(c, _combatants[best])):
						best = j
				var picks: Array[int] = [best if _combat.magic.table.field(id, 14) != 0 else _combat.active]
				var at: Vector2i = _combatants[picks[0]].cell
				print("== %s casts %s at %s (%s)" % [c.who.name, _combat.magic.table.name_of(id), at,
					_combat.magic.why_not(_combat.active, id, at)])
				if _combat.magic.why_not(_combat.active, id, at) == "":
					_combat.magic.cast(_combat.active, id, at, picks)
					continue
			c.quick = true
		if c.quick:
			while _combat.ai_act():
				guard += 1
			continue
		if attacked.has(c.who.name):
			var back: int = (Placement.FACING_TO_DIR[_facing] + 4) % 8
			print("== ", c.who.name, " steps away")
			for k in 3:
				var what := _combat.step(back)
				print("step: ", what, " at ", c.cell)
				if what != "moved":
					for y in range(c.cell.y - 2, c.cell.y + 3):
						var row := ""
						for x in range(c.cell.x - 3, c.cell.x + 4):
							row += "%3d" % _field.tile(x, y)
						print(row)
					break
			stop = true
		else:
			_combat.done()
	for line in _combat.roll_log:
		print("roll ", line)
	print("result ", ["", "party won", "party lost"][_combat.outcome()], " after ", _combat.round_no, " rounds")
	_combat.finish()
	for m in _party:
		print("  %s %s HP %d" % [m.name, m.status_name(), m.hp])
	if _combat.outcome() == 1:
		var sp := Spoils.gather(defeated(), [], [])
		var standing := _combat.paid.duplicate()      # still in the fight (Combat.finish(); Combat Chat 53)
		var before := {}
		for m in _party:
			before[m.name] = m.experience
		var share := sp.award(standing)
		var names := PackedStringArray()
		for it in sp.items:
			names.append(it.name)
		print("spoils: experience %d, %d standing, %d each; money %s; items %s" % [
			sp.experience, standing.size(), share, sp.money, ", ".join(names)])
		for m in _party:
			print("  %s %d -> %d" % [m.name, before[m.name], m.experience])


func _build() -> void:
	ShopScreen._fill(self, 0)
	var bg := ColorRect.new()
	bg.color = Color8(85, 85, 85)
	ShopScreen._fill(bg, 0)
	add_child(bg)
	_picture = TextureRect.new()
	_picture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_picture.position = Vector2(24, 24)
	_picture.size = Vector2(VIEW_CELLS * CELL * SCALE, VIEW_CELLS * CELL * SCALE)
	_picture.stretch_mode = TextureRect.STRETCH_SCALE
	add_child(_picture)
	_info = Label.new()
	_info.position = Vector2(VIEW_CELLS * CELL * SCALE + 64, 24)
	_info.size = Vector2(600, 500)
	_info.add_theme_font_size_override("font_size", 24)
	_info.add_theme_color_override("font_color", Color8(85, 255, 85))
	add_child(_info)
	_ai_timer = Timer.new()
	_ai_timer.one_shot = true
	_ai_timer.timeout.connect(_ai_step)
	add_child(_ai_timer)
	_prompt = Label.new()
	_prompt.position = Vector2(24, VIEW_CELLS * CELL * SCALE + 40)
	_prompt.size = Vector2(1200, 120)
	_prompt.add_theme_font_size_override("font_size", 18)
	add_child(_prompt)
	# The original's combat screen over all of it (F12 shows the developer layout).
	_scr = GameScreen.new()
	_scr.transparent_tiles = true
	add_child(_scr)
	_sheet = CharacterSheet.new()
	_sheet.visible = false
	_sheet.closed.connect(_after_sheet)
	_sheet.spell_chosen.connect(_on_spell_chosen)
	_sheet.item_used.connect(_on_item_used)
	_sheet.member_hurt.connect(_on_ready_hurt)
	_sheet.scroll_oops.connect(_on_scroll_oops)
	add_child(_sheet)
	_flash_timer = Timer.new()
	_flash_timer.one_shot = true
	_flash_timer.timeout.connect(func() -> void:
		_flash = ""
		var then := _after_flash
		_after_flash = Callable()
		if then.is_valid():
			then.call()
		else:
			_refresh()
		_feed_typed.call_deferred())
	add_child(_flash_timer)


var _scr: GameScreen
static var dev_view := false
## Lab only: a fixed dice seed for event fights (main's combatseed= key), so a fight can be
## replayed the way the original's capture went.
static var dev_seed := 0
## The original's controls (lab, chat 11): a menu, MOVE VIEW AIM USE [CAST] [TURN] QUICK DONE,
## the hot letter or Enter on the lit item (the chosen item's place carries over to the next
## menu); MOVE: "MOVE/ATTACK, MOVE LEFT = n" with the arrows and keypad stepping (Esc back);
## AIM: "RANGE = n" above "AIM:" NEXT PREV MANUAL [TARGET] CENTER EXIT, the figure aimed at
## shown on the right (TARGET only where the attack is allowed); MANUAL: "(USE CURSOR KEYS)"
## TARGET CENTER EXIT; DONE: [GUARD] DELAY QUIT [BANDAGE] SPEED EXIT (GUARD not with a
## missile weapon, BANDAGE only with someone dying; GUARD says GUARDING a moment).
## VIEW, USE and CAST open the character sheet (CharacterSheet.open_combat).
var _cmode := "menu":     # menu, move, done, aim, manual
	set(v):
		_cmode = v
		# Silver Blades lights the fight menu's first word each time it comes back (Talonius' Silver Blades combat.pas
		# CombatTurn: horizChoice := 1 before each CombatMenu, read only; DOSBox Combat 173 op/b11, b14: DURGIN's and
		# ALWYN's menus MOVE lit after NESSA's QUICK). Pool and Curse keep the shared light.
		if v == "menu" and _fight_menu_lights():
			EclVM.menu_hl = 0
## The lit word of a horizontal menu is the one every horizontal menu shares (GAME.OVR 0x2CC8C's DS:0x6B2B,
## EclVM.menu_hl; main chat 122): a fight's menus light the word the walking menu, a script's menu or the sheet
## left lit (DOSBox, Combat Chat 55: SEARCH taken on the walking menu, the fight's first menu lit QUICK, its 5th word).
var _pick: int:
	get:
		return EclVM.menu_hl
	set(v):
		EclVM.menu_hl = v
var _flash := ""
var _flash_timer: Timer
var _after_flash := Callable()
var _sheet: CharacterSheet
const MAGENTA := 13


## A message in the original's pieces (lab): "HITTING FOR n" is followed by "POINT(S) OF
## DAMAGE" on its own line, and "AND IS DYING" starts a line of its own.
static func _message_pieces(msg: String) -> String:
	var re := RegEx.create_from_string("HITTING FOR (\\d+)$")
	var m := re.search(msg)
	if m != null:
		msg += "\n" + ("POINT OF DAMAGE" if m.get_string(1) == "1" else "POINTS OF DAMAGE")
	if msg.contains(", AND IS DYING"):
		return msg      # the damage routine's (Combat._routine_fall): "GOES DOWN, AND" / "IS DYING" by the wrap
	return msg.replace(" AND IS DYING", "\nAND IS DYING")


## The panel's status names for a figure out of the fight (START.EXE DS:0x1047, 13 bytes each).
const PANEL_STATUS := ["OKAY", "ANIMATED", "TEMPGONE", "RUNNING", "UNCONSCIOUS", "DYING", "DEAD", "STONED", "GONE"]


## The original's combat screen: rope frame (rows 0 and 22, columns 0, 22 and 39), the
## 7x7 field at (8, 8), the figure's name (yellow), HITPOINTS, AC and weapon at column 23
## rows 1-7, the fight's messages below them, and the prompt or menu on row 24.
func _draw_original(field: Image) -> void:
	_scr.visible = not dev_view
	if dev_view:
		return
	var g := _scr
	if not _lead_page.is_empty():
		_draw_lead_page(g)
		return
	g.combat_frame = true            # Curse's own combat frame glyphs (GameScreen._frame_tile; main chat 184)
	# The original's combat screen is dark grey throughout (its palette swaps black and grey); Silver Blades' black.
	g.img.fill(GameScreen.EGA[8] if CombatArt.swaps() else GameScreen.EGA[0])
	for c in 40:
		g.tile(c, 0, 22)
		g.tile(c, 22, 22)
	for r in range(1, 22):
		g.tile(0, r, 21)
		g.tile(22, r, 21)
		g.tile(39, r, 21)
	for p in [Vector2i(0, 0), Vector2i(22, 0), Vector2i(39, 0), Vector2i(0, 22), Vector2i(22, 22), Vector2i(39, 22)]:
		g.tile(p.x, p.y, 20)
	var f: Image = field.duplicate()
	f.convert(Image.FORMAT_RGBA8)
	g.img.blit_rect(f, Rect2i(0, 0, mini(f.get_width(), 168), mini(f.get_height(), 168)), Vector2i(8, 8))
	g.click_zone(Rect2i(8, 8, VIEW_CELLS * CELL, VIEW_CELLS * CELL), _field_click)
	var state := ""           # the panel's status line (DEAD, (HELPLESS)) and its row, drawn with the lines below
	var state_row := 0
	if not _combatants.is_empty() and not _bare and not _opening:
		# A free attacker's panel while its blow's lines show (_panel_for), else the selected figure's.
		var sel: int = _panel_for if _panel_for >= 0 and _panel_for < _combatants.size() else _selected
		var e: Dictionary = _combatants[sel]
		var m: PartyMember = e.who
		# A kept panel keeps its name's colour too (DOSBox chk1 at speed 6, Combat Chat 66: the charmed KOBOLD's
		# name yellow under IS CHARMED; ours turned it cyan with the side it changed to).
		var team: int = _kept_team if _panel_kept else int(e.team)
		var name_col := GameScreen.CYAN if team == 0 else GameScreen.YELLOW
		# Death Knights (Combat 221; Talonius' Pools charhlp.pas DisplayCreatureName, read only): the party's side in
		# light magenta when it can level up, as on the party list (game.json name_level_up). DOSBox lab combat221
		# f/x21: AXEL GREASE magenta on the tunnel fight's panel; ours light cyan.
		var lu: Dictionary = GameData.game().get("name_level_up", {})
		if team == 0 and lu.has("at"):
			var lu_at := String(lu["at"]).hex_to_int()
			if lu_at < m.raw.size() and m.raw[lu_at] != 0:
				name_col = int(lu.get("colour", name_col))
		g.text(23, 1, m.name.left(16), name_col)
		# A figure that surrenders (GAME.OVR 0xBE31: 0xB0:0x57 makes it UNCONSCIOUS with 0 HP, off the field) is not
		# drawn again: its own turn's panel keeps the HP it began with and no status line under "SURRENDERS"
		# (Jeremy's P105; DOSBox prayer_kob5, Combat Chat 48).
		var gave_up: bool = e.get("surrendered", false) and _turn_weapon_of == sel
		var hp_shown: int = int(e.get("surrender_hp", m.hp)) if gave_up else m.hp
		if _panel_kept:
			hp_shown = _kept_hp      # the panel isn't drawn again (DOSBox fb_kob1: HITPOINTS 3 under its fall)
		g.text(23, 3, "HITPOINTS", GameScreen.GREEN)
		g.text(33, 3, str(hp_shown), GameScreen.YELLOW if hp_shown < m.hp_max else GameScreen.GREEN)
		# Boots of Speed's AC stays in the record from a blow at the bearer until it is worked out again (its turn, its
		# own attack): the panel shows it (Combat 175's s2.log 4.64: GARRET AC -5, his sheet's -3).
		var ac_shown: int = m.ac - (2 if e.get("speed_ac", false) else 0)
		if m.has_affect(CombatSpells.EFFECT_COUGH):
			# The cough's handler sets the record's AC to its rear AC made 2 worse and draws the panel again with it
			# (Talonius' Pool v1.3 effhndlr.pas EffStinkCough, read only; DOSBox, Combat 205: LIRA AC -2, STARTS TO
			# COUGH as she stepped into ELWEN's cloud, then AC 6, lab combat205/q03, q05). Ours drew her front AC.
			ac_shown = mini(m.rear_ac + 2, 10)
		if _step_label >= 0 and sel == _combat.active:
			ac_shown = _step_ac      # the panel isn't drawn again under the step's own lines (see _hold_step_lines)
		g.text(23, 5, "AC %d" % ac_shown, GameScreen.GREEN)
		var wn := _weapon_text(m)
		if paced() and _turn_weapon_of == sel and e.get("quick", false):
			# A computer-run turn's panel is drawn once as the turn starts: the original keeps
			# "5 DARTS" under a volley's lines and "2 DARTS" while the last two fly (main's
			# cold-open capture, rounds 2 and 3).
			wn = _turn_weapon
		var cut := wn.left(16).rfind(" ") if wn.length() > 15 else -1
		var last_row := 5
		if cut > 0:
			g.text(23, 7, wn.left(cut), GameScreen.GREEN)
			g.text(23, 8, wn.substr(cut + 1).left(16), GameScreen.GREEN)
			last_row = 8
		elif wn != "":
			g.text(23, 7, wn.left(16), GameScreen.GREEN)
			last_row = 7
		# START.EXE 0x16A0: a blank row under the weapon (or AC), then in white a figure out of the fight's status
		# (+0x10D clear: the table DS:0x1047) or, standing, "(Helpless)" under any of effects 0x33, 0x34, 0x35,
		# 0x1F (DS:0x286B: snake charm, hold, sleep, helpless). Jeremy's play (2026-11-21) and p41g1's video.
		state = _kept_state if _panel_kept else _panel_state(e, gave_up)
		state_row = last_row + 2
	# The last action, as the original prints it from row 10: each name on its own line
	# (party light cyan, monsters yellow), the rest green, 16 to a line.
	var names := {}
	for c in _combatants:
		names[(c.who as PartyMember).name.to_upper()] = GameScreen.CYAN if c.team == 0 else GameScreen.YELLOW
	var lines := []
	var shown := []
	if paced():
		shown = Array(_panel_msgs)
	elif not _turn_cleared and not _messages.is_empty() and not String(_messages[-1]).begins_with("ROUND "):
		shown = [_messages[-1]]
	var prev := ""
	for m_text in shown:
		var rest := _message_pieces(String(m_text).to_upper())
		# A fall under a blow's lines: a blank line before it and the falling figure's name in
		# light red (main's cold-open capture of the original: "ORC" red over "GOES DOWN"). The damage
		# routine's fall goes on the row under its damage line (GAME.OVR 0x2C4E0: DS:0x5E25 + 1; DOSBox,
		# Combat Chat 63's sw_kob: BAKSHI red on row 14 under MAGIC).
		var falls := not lines.is_empty() and _falls_line(rest)
		var red := falls
		if falls and not (prev.contains(" TAKES ") and prev.contains(" OF DAMAGE")):
			lines.append(["", GameScreen.GREEN])
		prev = rest
		while rest != "":
			var hit := ""
			var at := rest.length()
			for n in names:
				var k := _name_at(rest, n)
				if k >= 0 and (k < at or (k == at and n.length() > hit.length())):
					at = k
					hit = n
			if at > 0:
				var said := rest.substr(0, at)
				if said.strip_edges().begins_with("TAKES ") and said.contains(" OF DAMAGE"):
					# The damage routine's line keeps TAKES n POINT(S) on a row of its own (DOSBox at speed 6, Combat
					# Chat 65's fireball: TAKES 1 POINT / OF DAMAGE FROM / FIRE; ours TAKES 1 POINT OF / DAMAGE FROM FIRE).
					said = said.replace(" OF DAMAGE", "\nOF DAMAGE")
				for piece in said.split("\n"):
					for w in GameScreen.wrap(piece.strip_edges(), 16):
						if w != "":
							lines.append([w, GameScreen.GREEN])
			if hit == "":
				break
			lines.append([hit.left(16), GameScreen.RED if red and at == 0 else names[hit]])
			red = false
			rest = rest.substr(at + hit.length()).strip_edges()
	# Under a weapon on two rows the status falls on row 10, the lines' first: each line clears rows 10-21 before it is
	# written (both games' message window: Talonius' Pool v1.3 and Curse charhlp.pas PrintCreatureMessage, ClearBox(23,
	# row, 38, 21), read only), so the status goes while lines show (P212, Jeremy's Curse 2026-12-16 12:41 recording
	# played again: CHOP MCHACK's LONG SWORD +3 / FROST BRAND, DEAD drawn over PHASE SPIDER and over CHOP).
	if state != "" and (state_row < 10 or lines.is_empty() or _casting == "choose"):
		g.text(23, state_row, state, GameScreen.WHITE)
	if _casting != "choose":
		for i in mini(lines.size(), 12):
			g.text(23, 10 + i, lines[i][0], lines[i][1])
	# Bottom lines.
	if _bare or _opening:
		g.forget_menu(24)      # a READY's damage on the fight's screen: nothing on row 24 (DOSBox, Combat Chat 63)
	elif _aim_rows_kept and _row24_msg == "":
		if not _aim_end:
			g.text(0, 23, _kept_row23, GameScreen.GREEN)
		if _kept_prompt != "":
			g.text(0, 24, _kept_prompt, MAGENTA)
			g.menu_line(24, _kept_items, _kept_prompt.length() + (_aim_gap() if _kept_prompt == "AIM:" else 1), _kept_lit)
		g.forget_menu(24)
	elif _announcing:
		if _use_item != null:
			g.text(0, 23, _row23_label(), GameScreen.GREEN)     # ITEM:WAND under USES AN ITEM (c67wd f456)
		g.forget_menu(24)
	elif _row24_msg != "":
		g.text(0, 24, _row24_msg, GameScreen.GREEN)
	elif _flash != "":
		if _combat != null and (_cmode == "aim" or _cmode == "manual"):
			# An aim's note (0xBA:0x1693) clears and writes row 24 only: row 23's SPELL or RANGE line stays (DOSBox
			# hpk1 at speed 6: SPELL:HOLD PERSON over ALREADY BEEN TARGETED; Combat Chat 66).
			if _aim_for == "spell":
				g.text(0, 23, _row23_label(), GameScreen.GREEN)
			else:
				g.text(0, 23, "RANGE = %d" % _aim_range(), GameScreen.GREEN)
		g.text(0, 24, _flash, GameScreen.GREEN)
	elif _asking_flee:
		# GAME.OVR 0xA41E: "Flee:" through the question 0x2D9A0 with colour 0xD, YES straight after the colon
		# (Combat Chat 41, DOSBox: magenta, the menu from column 5).
		g.text(0, 24, "FLEE:", MAGENTA)
		g.menu_line(24, ["YES", "NO"], 5, _lit(["YES", "NO"]))
	elif _asking_ally:
		if not _ally_from_move:
			g.text(0, 23, "RANGE = %d" % _aim_range(), GameScreen.GREEN)
		g.text(0, 24, "ATTACK ALLY:", MAGENTA)     # 0x151C5: "Attack Ally: " with 0x2D9A0's colour 0xD, as FLEE's
		g.menu_line(24, ["YES", "NO"], 13, _lit(["YES", "NO"]))
	elif _asking_flame:
		# MenuHorizontal('flame type: ', 'Hot Cold', LightMagenta, LightGreen, White): the prompt, the words after it;
		# row 23 keeps SPELL:FIRE SHIELD in green (DOSBox, Combat Chat 119: 6.64's spiders, NESSA's delayed cast, frames
		# combat119/fs/11_u.png and 12_esc.png, rows 23-24 read cell by cell; the same under ABORT SPELL?).
		g.text(0, 23, _flame_row23(), GameScreen.GREEN)
		g.text(0, 24, "FLAME TYPE:", MAGENTA)
		g.menu_line(24, ["HOT", "COLD"], 12, _lit(["HOT", "COLD"]))
	elif _asking_blast:
		# InputNumberMax(50, 'Blast Delay in segments (1-50)? ', LightGreen): the question from column 0, the digits in
		# white after it; row 23 keeps SPELL: (DOSBox, Combat 233, lab combat233 f/db13, dc3, dc4).
		var bq := _blast_prompt()
		g.text(0, 23, "SPELL:" + _combat.magic.table.name_of(int(_combatants[_combat.active].get("blast_wait", {}).get("id", 0))), GameScreen.GREEN)
		g.text(0, 24, bq, GameScreen.GREEN)
		g.text(bq.length(), 24, _blast_typed, GameScreen.WHITE)
	elif _asking_flame_abort:
		g.text(0, 23, _flame_row23(), GameScreen.GREEN)
		g.text(0, 24, "ABORT SPELL?", MAGENTA)     # MenuHorizontal('Abort spell? ', 'Yes No', LightMagenta, ...)
		g.menu_line(24, ["YES", "NO"], 13, _lit(["YES", "NO"]))
	elif _asking_abort:
		g.text(0, 23, "SPELL:" + _combat.magic.table.name_of(_spell_id), GameScreen.GREEN)
		# Death Knights (fight_menu.abort): "ABORT SPELL" magenta, YES straight after it (DOSBox, Combat 211: MOONSHINE's
		# STINKING CLOUD, Esc at the aim, lab combat211/n4.png, YES from column 11).
		var ab: Dictionary = _fight_menu().get("abort", {})
		var ap := String(ab.get("prompt", "ABORT SPELL?"))
		g.text(0, 24, ap, int(ab.get("color", GameScreen.YELLOW)))     # 0x27EFD: colour 0xE through 0x2D9A0 (Combat Chat 41)
		g.menu_line(24, ["YES", "NO"], ap.length() + int(ab.get("gap", 1)), _lit(["YES", "NO"]))
	elif _asking_continue:
		# Magenta, YES straight after the colon (main's cold-open capture of the original).
		# Death Knights (fight_menu.continue_prompt): "CONTINUE BATTLE?" and a space, YES from column 17 (DOSBox,
		# Combat 211: a key during the QUICK fight, lab combat211/zz1.png, NO lit).
		var cp := String(_fight_menu().get("continue_prompt", "CONTINUE BATTLE:"))
		g.text(0, 24, cp, MAGENTA)
		g.menu_line(24, ["YES", "NO"], cp.length() + (1 if cp.ends_with("?") else 0), _lit(["YES", "NO"]))
	elif _combat != null and _result != 0 and not _drain_notes.is_empty():
		g.text(0, 24, String(_drain_notes[0]), GameScreen.YELLOW)     # QoL DRAIN REMINDER
	elif _combat != null and _result != 0 and not (paced() and _event_fight and _result in [1, 2]):
		g.text(0, 24, ["", "THE PARTY WINS.", "THE PARTY HAS FALLEN.", "THE PARTY HAS FLED."][_result], GameScreen.WHITE)
	elif _combat != null and (_cmode == "aim" or _cmode == "manual"):
		# A spell's aim shows the spell on row 23, an attack's the range (lab, Combat Chat 4:
		# "SPELL:SLOW POISON" over AIM: and over (USE CURSOR KEYS)).
		if _aim_for == "spell":
			g.text(0, 23, _row23_label(), GameScreen.GREEN)
		else:
			g.text(0, 23, "RANGE = %d" % _aim_range(), GameScreen.GREEN)
		var prompt := "AIM:" if _cmode == "aim" else "(USE CURSOR KEYS)"
		g.text(0, 24, prompt, MAGENTA)
		var items := _bottom_menu()
		g.menu_line(24, items, prompt.length() + (_aim_gap() if _cmode == "aim" else 1), _lit(items))
	elif paced() and _combat != null and _combat.active >= 0 and _combatants[_combat.active].get("quick", false):
		g.forget_menu(24)
		if _move_label != "":
			g.text(0, 24, _move_label, GameScreen.GREEN)
	elif _combat != null and _step_label >= 0:
		g.forget_menu(24)      # a hand step's cloud lines: the label as it was before the step (see _hold_step_lines)
		g.text(0, 24, "MOVE/ATTACK, MOVE LEFT = %d" % (_step_label / 2), GameScreen.GREEN)
	elif _combat != null and _cmode == "speed":
		# Death Knights' prompt "GAME SPEED: (n)" (DOSBox, section 7: cap/sp1.png).
		var prompt := ("GAME SPEED: (%d)" if _two_rows() else "GAMESPEED (%d) :") % CampScreen.speed
		g.text(0, 24, prompt, MAGENTA)
		var items := _bottom_menu()
		g.menu_line(24, items, prompt.length() + 1, _lit(items))
	elif _combat != null and _combat.active >= 0 and not _combatants[_combat.active].get("quick", false):
		if _cmode == "move":
			g.forget_menu(24)      # main's chat 42: the menu's words stayed live, the hover drew AIM over the prompt
			var label := "MOVE/ATTACK, MOVE LEFT = %d" % (_combatants[_combat.active].moves / 2)
			if _two_rows():
				# Death Knights: the line magenta with DONE lit straight after the number (DOSBox, section 7: e4.png);
				# Enter there ends MOVE as before.
				g.text(0, 24, label, MAGENTA)
				g.menu_line(24, ["DONE"], label.length(), 0)
			else:
				g.text(0, 24, label, GameScreen.GREEN)
		elif _two_rows() and _cmode == "menu":
			var items := _bottom_menu()
			if _two_row_ctx != [_combat.active, "menu"]:
				EclVM.menu_hl = 0     # the menu shown anew: its first word lit
			var lit := _lit(items)
			g.menu_line(23, items.slice(0, _row23), 0, lit if lit < _row23 else -1)
			g.menu_line(24, items.slice(_row23), 0, lit - _row23 if lit >= _row23 else -1)
		else:
			var items := _bottom_menu()
			g.menu_line(24, items, 0, _lit(items))
	if _two_rows() and _combat != null:
		# What row 24 showed last: a menu drawn for another figure or after another screen starts on its first word.
		_two_row_ctx = [_combat.active, _cmode if _flash == "" and not _bare and not _opening else ""]
	g.update()


## Death Knights' leadership page (Combat Chat 211; GAME.OVR 0x23903-0x239C6): the screen cleared to its outer frame,
## "  Using leadership ability" from column 1 of row 1 in light magenta, "<leader> leads <follower>." on row 3 in white
## (both in the window 1,1-38,22), then PRESS BUTTON OR ENTER TO CONTINUE on row 24 in light magenta (0x4E4:0x96A with
## colour 13) until a key. DOSBox: the Coach's B, ECL1.16's fight, lab combat211 s10.png.
func _draw_lead_page(g: GameScreen) -> void:
	g.combat_frame = false
	var was := g.transparent_tiles
	g.transparent_tiles = false
	g.clear()
	for c in 40:
		g.tile(c, 0, 22)
		g.tile(c, 23, 22)
	for r in range(1, 23):
		g.tile(0, r, 21)
		g.tile(39, r, 21)
	for p in [Vector2i(0, 0), Vector2i(39, 0), Vector2i(0, 23), Vector2i(39, 23)]:
		g.tile(p.x, p.y, 20)
	g.transparent_tiles = was
	g.text(1, 1, "  USING LEADERSHIP ABILITY", MAGENTA)
	g.text(1, 3, "%s LEADS %s." % [_lead_page[0], _lead_page[1]], GameScreen.WHITE)
	g.text(0, 24, EclScript.press_text(), MAGENTA)
	g.update()


## Opponents that aren't monster records (the arena's copy of the duelist).
var _extra_monsters: Array[PartyMember] = []


func _load_monsters() -> void:
	_monsters.clear()
	_pictures.clear()
	_undead_loads = 0
	if not _encounters.is_empty():
		for row in _encounters[_enc_index].monsters:
			var first := PartyMember.load_monster(_game_path, _mon_file, row[0])
			if first == null:
				continue
			first.recalculate(_types)
			if row.size() > 3:
				level_hp(first, int(row[3]))
			var base_morale := first.morale
			var tl := String(_fight_menu().get("turn_loads_at", ""))
			if tl != "":
				var rec: PackedByteArray = first.get_meta(PartyMember.GAME_RECORD_META, PackedByteArray())
				if rec.size() > tl.hex_to_int() and rec[tl.hex_to_int()] != 0:
					_undead_loads += 1
			for i in int(row[1]):
				if _monsters.size() >= 63:   # the original's limit
					break
				var m := first if i == 0 else first.clone()
				if i > 0:
					# The original's copy of a monster holds its items in reverse order (lab, Combat
					# Chat 7: 2:9's second AIDES held Long Sword, Chain Mail, Long Bow, 20 Arrows; the
					# first the file's order), which decides the pile's d10s (no more after 8 items).
					m.items.reverse()
					# So do its effects (Combat Chat 58, P115: 4:2's five GHOULS, the first 6C then 44 as its MON4SPC
					# block, the other four 44 then 6C; one WIGHT in the block's order).
					m.affects.reverse()
					m.recalculate(_types)
				var k := _monsters.size()
				m.script_team = _monster_teams[k] if k < _monster_teams.size() else 0
				m.morale = _monster_morale[k] if k < _monster_morale.size() and _monster_morale[k] >= 0 else base_morale
				_monsters.append(m)
				_pictures.append(int(row[2]))
	for m in _extra_monsters:
		# The arena's double fights as combat picture 11 of the area's CPIC file, as
		# GAME.OVR loads it (lab: ROLF is a stock swordsman, not the duelist's icon).
		_monsters.append(m)
		_pictures.append(11)
	_add_reserve()
	_place()
	_selected = 0
	_centre_on_selected()
	if _start_cell.x >= 0:
		# The view opens on figure 1, the party's first member, down or not (main chat 122, DOSBox 7:23: the lizard
		# men's fight opened centred on THRENDER, killed by the barrels before it; ours was a row higher).
		_centre_on(_start_cell)
	_refresh()


## Pools' reserve (game.json fight_reserve; Combat 243): before every fight the original puts `count` copies of the
## area's monster at the end of the list, each with record status 9 (game.json reserve_status: placed, then off the
## field until a summoning gates it in), the monster by the tile set (backdrop.tile_set_cell, engine 0xD039) from the
## unpacked GAME.EXE's byte table at monsters_at, its combat picture from pictures_at, while fewer than 63 are loaded.
## They count in the foes' first line (Placement: half the team, rounded up) and take their grid slots, never a cell.
## DOSBox combat243 q3 (Myth Drannor's spectres from main 311's md13z, the running list read from DS:0x9CF2): six
## SPECTREs then ten GREAT BASILISKs at status 9, the spectres at 25,11 25,12 26,12 26,13 27,13 28,14 (combat242 q7
## k01-k02: the sixth at 28,14, the first line's fourth; ours, without the reserve, 24,11). Talonius' Pools eclmenu.pas
## CharFightsAlone, eclvm.pas (COMBAT), combatst.pas PlaceAllCreatures, read only.
func _add_reserve() -> void:
	var cfg: Dictionary = GameData.game().get("fight_reserve", {})
	if cfg.is_empty() or _monsters.is_empty() or Combat.reserve_status() < 0:
		return
	if _reserve_image.is_empty():
		_reserve_image = Exepack.unpack(GameData.read_bytes(_game_path.path_join(String(cfg.get("exe", "GAME.EXE")))))
	var cell := String(GameData.game().get("backdrop", {}).get("tile_set_cell", ""))
	var t := int(GameScreen.read_cell.call(cell.hex_to_int())) if cell != "" and GameScreen.read_cell.is_valid() else 0
	var at := String(cfg.get("monsters_at", "")).hex_to_int()
	var pics := String(cfg.get("pictures_at", "")).hex_to_int()
	var kinds := int(cfg.get("tile_sets", 5))
	if t < 0 or t >= kinds or at <= 0 or at + kinds > _reserve_image.size() or pics + kinds > _reserve_image.size():
		return
	var first := PartyMember.load_monster(_game_path, _mon_file, _reserve_image[at + t])
	if first == null:
		return
	first.recalculate(_types)
	first.status = Combat.reserve_status()
	for i in int(cfg.get("count", 10)):
		if _monsters.size() >= 63:
			break
		var m := first if i == 0 else first.clone()
		if i > 0:
			m.items.reverse()
			m.affects.reverse()
			m.recalculate(_types)
		m.status = Combat.reserve_status()
		_monsters.append(m)
		_pictures.append(int(_reserve_image[pics + t]))


static var _reserve_image := PackedByteArray()


## Silver Blades' difficulty (game.json difficulty; LOAD_MON's row carries the level at the load): a hostile monster's
## current and maximum hit points x (level + 2) div 4, kept to a byte, both 1 if either comes to 0; a level outside
## 0-4 changes nothing (Talonius' Silver Blades eclvm.pas EclLoadMonster, read only: the game record's hostile byte
## 0x1A8 = 1; the copies take the scaled record). Main chat 256's request.
static func level_hp(m: PartyMember, level: int) -> void:
	if level < 0 or level > 4 or not m.has_meta(PartyMember.GAME_RECORD_META):
		return
	var game_raw: PackedByteArray = m.get_meta(PartyMember.GAME_RECORD_META)
	if game_raw.size() <= 0x1A8 or game_raw[0x1A8] != 1:
		return
	m.hp = (m.hp * (level + 2) / 4) & 0xFF
	m.hp_max = (m.hp_max * (level + 2) / 4) & 0xFF
	if m.hp == 0 or m.hp_max == 0:
		m.hp = 1
		m.hp_max = 1


# --- Placement --------------------------------------------------------------------------

## The whole party in order while a fight starts (its members who are down are placed too).
var _place_order: Array = []
var _down_cells: Array[Vector2i] = []   # the squares of members down as the fight starts, drawn as bodies
var _down_at := {}                      # the same by member (Combat.aside_cells)
var _start_cell := Vector2i(-1, -1)     # the party's first member's square (the view opens on it)


## Both sides placed by the original's rule (see Placement): the party around its own
## square, the monsters around the square `_distance` squares ahead, facing the party.
func _place() -> void:
	_combatants.clear()
	var placer := Placement.new(_field, _px, _py)
	# Monsters a script set to 0x80 (LOAD_CHAR past the party; Hassad's nomads) fight on the
	# party's side, computer-run, and stand with it.
	var allies: Array[PartyMember] = []
	var foes: Array[PartyMember] = []
	var foe_pictures: Array = []
	# Death Knights (game.json monster_side "record"; Combat Chat 211): a monster's side is its record's hostile byte
	# (DKK 0xC9, the engine's 0x10E): MON1CHA 64's SOLAMNIC KNIGHT holds 0 and stands with the party (DOSBox, the
	# Coach's B, ECL1.16's fight: four knights beside the party, lab combat211 f1.png).
	var by_record := String(GameData.game().get("monster_side", "")) == "record"
	for i in _monsters.size():
		if _monsters[i].script_team == 0x80 or (by_record and _monsters[i].is_monster and _monsters[i].raw.size() > 0x10E \
				and _monsters[i].raw[0x10E] == 0):
			allies.append(_monsters[i])
		else:
			foes.append(_monsters[i])
			foe_pictures.append(_pictures[i])
	# A member turned against the party (a script's 0x6C0C = 0x81, kept in the record as byte
	# 0x10E = 1 with 0x10F = 1, so it survives a save: GAME.OVR 0x80B2) is placed with the monsters,
	# before them, and the rest of the party in the formation for its own size (Combat Chat 6, the
	# Player's 6:1 run for the gate: DIRTEN, saved so, stood at the monsters' first place in the
	# original and was in LIRA's target list). The figure order stays the party's.
	var home: Array = []
	var turned: Array = []
	var down: Array = []        # places in `home` of members who are down (placed, but not fighting)
	for m in (_place_order if not _place_order.is_empty() else _party):
		if _turned(m):
			if m in _party:
				turned.append(m)
		else:
			if not m in _party:
				down.append(home.size())
			home.append(m)
	var side_list: Array = home + allies
	var party_sizes := side_list.map(func(m): return Combat.foot_size(m))
	# Pools: allies loaded together after foes are placed after the foes (Placement.place_ally); `foes_before` foes
	# come before them (later ones, as the reserve, after them too in the original, never between them).
	var spread := (hostile_dirs & 0xF) != 0 and EclScript.rule("hostile_directions")
	var foes_before := 0
	var allies_after := spread and not allies.is_empty() and EclScript.rule("ally_after_foes_grid")
	if allies_after:
		var first := _monsters.find(allies[0])
		var last := _monsters.find(allies[allies.size() - 1])
		for f in foes:
			var at := _monsters.find(f)
			if at < first:
				foes_before += 1
			elif at < last:
				allies_after = false
		allies_after = allies_after and foes_before > 0
	var party_cells: Array[Vector2i]
	if allies_after:
		party_cells = placer.place_team(home.size(), _facing, Vector2i.ZERO, true, party_sizes.slice(0, home.size()),
			down, [], side_list.size())
	else:
		party_cells = placer.place_team(side_list.size(), _facing, Vector2i.ZERO, true, party_sizes, down)
	var party_dir: int = Placement.FACING_TO_DIR[_facing]
	var ahead: Vector2i = Placement.SQUARE_STEP[_facing] * _distance
	var mon_list: Array = turned + foes
	var mon_sizes := mon_list.map(func(m): return Combat.foot_size(m))
	var reserve: Array = []
	for k in mon_list.size():
		if (mon_list[k] as PartyMember).status == Combat.reserve_status() and (mon_list[k] as PartyMember).is_monster:
			reserve.append(k)
	var mon_cells: Array[Vector2i]
	var foe_dirs: Array = []
	if spread:
		# Death Knights: the foes come from SPRITE_START's ways in turn (Placement.place_spread).
		mon_cells = placer.place_spread(mon_list.size(), hostile_dirs & 0xF, _facing, _distance, mon_sizes, reserve)
		foe_dirs = placer.spread_facing.map(func(f): return Placement.FACING_TO_DIR[f])
		if allies_after:
			var half := (side_list.size() - down.size() + 1) / 2
			for j in allies.size():
				var way: int = (placer.spread_facing[turned.size() + foes_before - 1] + 2) % 4 if j == 0 else _facing
				party_cells.append(placer.place_ally(way, half, int(party_sizes[home.size() + j])))
	else:
		mon_cells = placer.place_team(mon_list.size(), (_facing + 2) % 4, ahead, false, mon_sizes, [], reserve)
	for m in _party:
		var t := turned.find(m)
		var cell: Vector2i = mon_cells[t] if t >= 0 else party_cells[home.find(m)]
		if cell.x < 0:
			continue
		var fig := {"who": m, "team": 1 if t >= 0 else 0, "cell": cell,
			"icon": _art.character_icon(m), "dir": (foe_dirs[t] if t < foe_dirs.size() else (party_dir + 4) % 8) if t >= 0 \
				else party_dir, "pic": -1}
		var np := _npc_pic(m)
		if not np.is_empty():
			fig.icon = _art.monster_icon(np[0], np[1])
			fig.pic = np[1]
			fig.pic_file = np[0]
		_combatants.append(fig)
	if TpDice.on:
		for i in down:
			TpDice.log.append("downcell %s %d,%d" % [home[i].name, party_cells[i].x, party_cells[i].y])
	_down_cells.clear()
	_down_at.clear()
	for i in down:
		if party_cells[i].x >= 0:
			_down_cells.append(party_cells[i])
			_down_at[home[i]] = party_cells[i]
	_start_cell = party_cells[0] if not party_cells.is_empty() and not home.is_empty() else Vector2i(-1, -1)
	# The creatures follow the party in the order they were loaded, whichever side each is on
	# (the original's figure list: Combat Chat 32, main's tavern brawl, 3:0 0xA696: LOAD_CHAR 41-53
	# sets the last 11 loaded to 0x80; its figures 6-25 are the drunks, 26-31 the patrons on the
	# party's row 11, the cells as ours). The order decides the initiative and target draws.
	var creatures: Array = []
	for i in range(home.size(), side_list.size()):
		if party_cells[i].x < 0:
			continue
		var k := _monsters.find(side_list[i])
		creatures.append({"who": side_list[i], "team": 0, "cell": party_cells[i],
			"icon": _art.monster_icon(_mon_file, _pictures[k]) if _pictures[k] >= 0 else _art.character_icon(side_list[i]),
			"dir": party_dir, "pic": _pictures[k]})
	for i in foes.size():
		var cell: Vector2i = mon_cells[turned.size() + i]
		if cell.x < 0:
			continue
		var icon: Variant = _art.character_icon(foes[i]) if foe_pictures[i] < 0 \
			else _art.monster_icon(_mon_file, foe_pictures[i])
		var k2 := turned.size() + i
		creatures.append({"who": foes[i], "team": 1, "cell": cell,
			"icon": icon, "dir": foe_dirs[k2] if k2 < foe_dirs.size() else (party_dir + 4) % 8, "pic": foe_pictures[i]})
	creatures.sort_custom(func(a, b): return _monsters.find(a.who) < _monsters.find(b.who))
	_combatants.append_array(creatures)


## Is party member `m` on the monsters' side: a script's 0x81 this session, or the record's
## byte 0x10E (the original keeps the side there, so a save carries it).
static func _turned(m: PartyMember) -> bool:
	return m.script_team == 0x81 or (m.script_team == 0 and m.raw.size() > 0x10E and m.raw[0x10E] != 0)


# --- Fighting ---------------------------------------------------------------------------

## Set by main before open_event for a duel (CALL 0x8000 / 0x8001): the whole party, of whom only
## the duellist fights (Combat.aside).
var duel_party: Array[PartyMember] = []
## Set by main before open_event: the last SPRITE_START's fourth operand, the ways the foes come from (Death Knights;
## Placement.place_spread). Kept by the VM until the next SPRITE_START, as the original's.
var hostile_dirs := 0


func _start_fight(seed_value: int = 0, copy_party: bool = true) -> void:
	if copy_party:
		# Test fights use copies of the party, so nobody gets hurt for real.
		var copies: Array[PartyMember] = []
		for m in _party:
			var c := m.clone()
			c.recalculate(_types)
			copies.append(c)
		_party = copies
	# Characters who are down don't take part.
	var everyone: Array[PartyMember] = _party.duplicate()
	var standing: Array[PartyMember] = []
	for m in _party:
		# An UNCONSCIOUS member with HP whose record still has +0x10D ("in the fight") set fights: the round's setup
		# rolls initiative for every figure with it (GAME.OVR 0x1287F), whatever the status (Combat Chat 61, DOSBox:
		# main chat 133's check 508, DORN poked UNCONSCIOUS at 10 HP: his d6 at 0x1289F, then 7979 draws the same as
		# ours with him in; one who fell has it cleared, Combat.finish).
		if m.can_fight() or (m.status == PartyMember.STATUS_UNCONSCIOUS and m.hp > 0 and m.raw.size() > 0x10D and m.raw[0x10D] != 0):
			standing.append(m)
	_party = standing
	# Clutter on the floor (Battlefield.scatter), rolled as the original does: after the
	# monsters are loaded, before placement and initiative.
	var clutter_rng := RandomNumberGenerator.new()
	if seed_value != 0:
		clutter_rng.seed = seed_value
	else:
		clutter_rng.randomize()
	var dungeon := curse_wild < 0 and wild.is_empty() and not _pools_wild
	if _pools_wild:
		# Death Knights' wilderness field (PoolsWild; GAME.OVR 0xCE4B: WILDCOM's set while ECL 0x49E6 is 0).
		if PoolsWild.build(_field, _game_path, wild_river, func(n: int) -> int:
				return TpDice.random(n, "wild field") + 1 if TpDice.on else clutter_rng.randi_range(1, n)):
			_art = CombatArt.load_set(_game_path, true, _field_block(true))
		_pools_wild = false
	elif curse_wild >= 0:
		# Curse's overland field (main chat 192): built where the original builds the arena, before the places.
		if CurseWild.build(_field, _game_path, curse_wild, func(n: int) -> int:
				return TpDice.random(n, "wild field") + 1 if TpDice.on else clutter_rng.randi_range(1, n)):
			_art = CombatArt.load_set(_game_path, true, _field_block(true))
		curse_wild = -1
	elif not wild.is_empty():
		# The wilderness field (GAME.OVR 0xD785) comes first, with the clutter on top.
		_field.make_wild(_wild_terrain(), int(wild[3]), func(n: int) -> int:
			return TpDice.random(n, "wild field") + 1 if TpDice.on else clutter_rng.randi_range(1, n))
		_art = CombatArt.load_set(_game_path, true, _field_block(true))
	# Curse has no clutter roll (content game.json "clutter": false; Combat Chat 92: Talonius' Curse combatst.pas
	# BuildDungeonArena and BuildWildernessArena, read only, call no SprinkleRareFeatures; DOSBox, Player 113's h5 at
	# Dexam: 51 draws to TOMAS's first menu, the 15 colours, 18 initiative and 18 places; ours drew 724 for clutter).
	if dungeon and GameData.game().get("curse_decorate", false):
		# Curse's dungeon field draws its decoration as it is built (Battlefield.rebuild_decorated).
		_field.rebuild_decorated(func(n: int) -> int:
			return TpDice.random(n, "decorate") + 1 if TpDice.on else clutter_rng.randi_range(1, n), area_block)
	if GameData.game().get("clutter", true):
		_field.scatter(func(n: int) -> int:
			return TpDice.random(n, "clutter") + 1 if TpDice.on else clutter_rng.randi_range(1, n), area_block == 10)
	# The members who are down get places too (Placement.place_team's `down`), in party order.
	_place_order = everyone if duel_party.is_empty() else []
	_place()
	_place_order = []
	if _start_cell.x >= 0:
		# The view opens on figure 1's square as placed on the fight's own field (main chat 192: Curse's overland
		# field is built here, after open_test's placement on the map's; DOSBox f_007, the Zhentil patrol: GARRET at
		# the view's centre, FAELAR a row above; ours had opened a row lower).
		_centre_on(_start_cell)
	if TpDice.on:
		for c in _combatants:
			TpDice.log.append("cell %s %d,%d" % [c.who.name, c.cell.x, c.cell.y])
		for y in Battlefield.HEIGHT:
			var row := PackedStringArray()
			for x in Battlefield.WIDTH:
				row.append("%02d" % _field.tile(x, y))
			TpDice.log.append("field %02d %s" % [y, " ".join(row)])
	_combat = Combat.new(_field, _combatants, seed_value)
	_combat.undead_loads = _undead_loads
	_combat.key_queue.append_array(_typed_keys)
	_typed_keys.clear()
	# The members who don't fight (a duel's onlookers, anyone down, dying or dead) keep their places in the
	# original's figure list: GAME.OVR 0x9938 rolls "who acts next" for every figure in the party list, any
	# status (Combat Chat 16, Player 15's p15f6: DORN at 0 HP since the last fight, no initiative, a d100).
	if not duel_party.is_empty():
		everyone = duel_party
	for k in everyone.size():
		var m: PartyMember = everyone[k]
		var fights := false
		for p in _party:
			if p == m or p.name == m.name:
				fights = true
		if not fights:
			_combat.aside.append([k, m.name])
			_combat.aside_members.append(m)
			_combat.aside_cells.append(_down_at.get(m, Vector2i(-1, -1)) if duel_party.is_empty() else Vector2i(-1, -1))
	duel_party = []
	_combat.quick_bandages = Combat.quick_bandages_on() and DisplayServer.get_name() != "headless" and not TpDice.on
	_combat.smart_quick = SmartQuick.on() and DisplayServer.get_name() != "headless" and not TpDice.on
	_combat.smart_monsters = SmartQuick.monsters_on() and DisplayServer.get_name() != "headless" and not TpDice.on
	# Lab: --smart-quick / --smart-monsters turn them on in headless test fights too.
	_combat.smart_quick = _combat.smart_quick or "--smart-quick" in OS.get_cmdline_user_args()
	_combat.smart_monsters = _combat.smart_monsters or "--smart-monsters" in OS.get_cmdline_user_args()
	_combat.types = _types
	var table := SpellTable.shared(_game_path)
	if table.is_loaded():
		_combat.magic = CombatSpells.new(_combat, table)
		_combat.magic.flame_menu = true
		_combat.magic.spell_cast.connect(_on_spell_cast)
		_combat.magic.spell_dropped.connect(_on_spell_dropped)
	_combat.flee_dir = Placement.FACING_TO_DIR[_facing]
	_combat.morale_base = _morale_base
	# The script's modifiers for this fight (ECL 0x6E70-0x6E72), used once.
	_combat.monster_hit_mod = (area_mods[0] & 0xFF ^ 0x80) - 0x80
	_combat.party_hit_mod = (area_mods[1] & 0xFF ^ 0x80) - 0x80
	_combat.party_move_mod = (area_mods[2] & 0xFF ^ 0x80) - 0x80
	area_mods = [0, 0, 0]
	_combat.anti_magic = anti_magic
	CharacterSheet.anti_magic = anti_magic
	_combat.surprise_flags = _surprise
	_combat.message.connect(_on_combat_message)
	_combat.free_blow.connect(func(by: int, mover: int, done: bool) -> void:
		if paced() and not _muted:
			_pending_msgs.append(BACK_MARK if done else BLOW_MARK)
			_pending_subj.append(mover if done else by)
			if not _draining:
				_draining = true
				_show_messages.call_deferred())
	_combat.flown.connect(func(from: int, to: int, ms: int) -> void:
		if paced() and not _muted:
			if from == _selected and not _panel_kept and from < _combatants.size():
				# The gazer's panel isn't drawn again through its turn's lines: a gaze turned back on it shows its HP as it
				# gazed and no status under IS TURNED TO STONE (DOSBox, Combat 175: MEDUSA / HITPOINTS 9 / AC 5 from GAZES...
				# to the stone line and after, lab combat175/sb/n1.log 5.94-6.27; ours drew HITPOINTS 0 and STONED from
				# GAZES... on, the turn's end state).
				_kept_state = _panel_state(_combatants[from], false)
				_kept_hp = (_combatants[from].who as PartyMember).hp
				_kept_team = int(_combatants[from].team)
				_panel_kept = true
			_pending_msgs.append(FLY_MARK)
			_pending_subj.append(from)
			_fly_queue.append([from, to, ms])
			if not _draining:
				_draining = true
				_show_messages.call_deferred())
	_fly_queue.clear()
	_panel_for = -1
	_combat.magic_note.connect(func(t: String) -> void: _say(t))
	# A computer-run figure with no weapon readied at its turn's start that readies one: the panel drawn again with it
	# (DOSBox, Combat Chat 65: fb_kob1 at speed 6, each kobold's first turn: KOBOLD HITPOINTS 3 AC 7, then SHORT SWORD
	# with its first step; ours kept the panel of the turn's start, no weapon).
	_combat.weapon_readied.connect(func(i: int) -> void:
		if i == _turn_weapon_of and _turn_weapon == "":
			_turn_weapon = _weapon_text(_combatants[i].who)
			if paced():
				_refresh())
	_messages.clear()
	_panel_msgs.clear()
	_pending_msgs.clear()
	_pending_subj.clear()
	_row24_msg = ""
	_result = 0
	_drain_notes = []


var _asking_continue := false
## Chat 17: "ATTACK ALLY: YES NO" (GAME.OVR 0x15193, checked in the original): TARGET on a figure
## of the attacker's own side asks first; NO goes back to the aim. YES sets 0x6E33 (and 0x6DE2,
## not done here: ours reads 0x6DE2 as the temple flag) and turns every computer-run ally with
## morale over 127 against the party (record +0x10C = 0, +0x84 > 0x7F; +0x10E = 1). The lab:
## the player characters stay the player's.
var _asking_ally := false
var _move_start := {}          # where MOVE began (Esc puts the figure back there)
var _asking_abort := false     # ABORT SPELL? (EXIT from a spell's aim)
var _asking_flame := false     # Curse's Fire Shield: FLAME TYPE: HOT COLD (CombatSpells.flame_wait)
var _asking_flame_abort := false     # its other keys: ABORT SPELL? YES NO
var _asking_blast := false     # Silver Blades' Delayed Blast Fireball: BLAST DELAY IN SEGMENTS (1-50)? (blast_wait)
var _blast_typed := ""
var _ally_target := -1
var _asking_flee := false      # Combat Chat 40: "FLEE:" YES NO, a MOVE step off the field's edge (GAME.OVR 0xA413)
var _ally_from_move := false   # asked from MOVE (a step onto a teammate): NO stays in MOVE, YES strikes as a step does


## The terrain byte under the party's band square (0xD7A0: DS:0x3648[y * 44 + x + the band's
## edge], read from the player's START.EXE by OverlandMap); 0 when it can't be read.
func _wild_terrain() -> int:
	var om := OverlandMap.shared(_game_path)
	if om == null or wild.size() < 4:
		return 0
	var band: int = clampi(int(wild[0]), 0, om.band_left.size() - 1)
	var i: int = int(wild[2]) * OverlandMap.WIDTH + int(wild[1]) + om.band_left[band]
	return om.cells[i] if i >= 0 and i < om.cells.size() else 0


## A figure's attack pose (its icon's block + 128), kept with it.
func _attack_icon(e: Dictionary) -> Image:
	if not e.has("icon_attack"):
		var pic: int = e.get("pic", -1)
		e.icon_attack = _art.monster_icon(e.get("pic_file", _mon_file), pic, true) if pic >= 0 \
			else _art.character_icon(e.who, true)
	return e.icon_attack if e.icon_attack != null else e.icon


## Curse (content game.json "npc_cpic_icon"; Combat Chat 109): a party member whose NPC byte is 0x80 or more (ALIAS,
## DRAGONBAIT) is drawn from CPIC<disk> block <its random id> (record 0xAB), as a monster is, not from CHEAD/CBODY: its
## record holds icon size 0 and colours 0, which Pool's way draws as a bare outline. (Talonius' Curse saveload.pas: the
## load's icon pass and AddCreatureToParty, read only.) The original loads it at the load or the join from the disk
## then in use; ours takes the fight's file, else the first CPIC that holds the block (ALIAS 22 and DRAGONBAIT 23 are
## only in CPIC3). Seen: Combat 107's slug frame (lab combat107/slug/both.png): the original draws DRAGONBAIT's
## knight, ours drew an outline. Returns [file, block] or [] for a member drawn as a character.
func _npc_pic(m: PartyMember) -> Array:
	if not GameData.game().get("npc_cpic_icon", false) or m.raw.size() <= 0xAB or m.raw[0x84] < 0x80:
		return []
	var id: int = m.raw[0xAB]
	if _art.monster_icon(_mon_file, id) != null:
		return [_mon_file, id]
	for f in range(1, 10):
		if _art.monster_icon(f, id) != null:
			return [f, id]
	# A save made before ours' join wrote the monster's id (P190, Combat Chat 152: AKABAR joined with 255): the block of
	# the MON<n>CHA record bearing its name (the id the original's join writes).
	var named := _npc_block_by_name(m.name)
	return [] if named.is_empty() else _npc_pic_at(named)


func _npc_pic_at(fb: Array) -> Array:
	return fb if _art.monster_icon(fb[0], fb[1]) != null else []


var _npc_names := {}


func _npc_block_by_name(name: String) -> Array:
	if _npc_names.has(name):
		return _npc_names[name]
	var out: Array = []
	for f in range(1, 10):
		var path := _game_path.path_join("MON%dCHA.DAX" % f)
		if not out.is_empty() or not GameData.exists(path):
			continue
		var cha := DaxFile.open(path)
		if cha == null:
			continue
		for id in cha.ids():
			var b: PackedByteArray = cha.blocks[id]
			if b.size() > 16 and b[0] > 0 and b[0] < 16 and b.slice(1, 1 + b[0]).get_string_from_ascii() == name:
				out = [f, id]
				break
	_npc_names[name] = out
	return out


## The original's view rule (GAME.OVR 0x30F0E), see _box_off.
func _ensure_view(cell: Vector2i, margin: int) -> void:
	var cx := _view.x + 3
	var cy := _view.y + 3
	if cell.x < cx - margin:
		cx = maxi(cell.x, 3)
	elif cell.x > cx + margin:
		cx = mini(cell.x, Battlefield.WIDTH - 4)
	if cell.y < cy - margin:
		cy = maxi(cell.y, 3)
	elif cell.y > cy + margin:
		cy = mini(cell.y, Battlefield.HEIGHT - 4)
	if Vector2i(cx - 3, cy - 3) != _view:
		_view = Vector2i(cx - 3, cy - 3)
		print("   view %d,%d" % [_view.x, _view.y])     # lab: compared with viewlog.py


## Is the display paced like the original's (P16)? Not in the lab's runs, unless --anim.
static func paced() -> bool:
	if _paced < 0:
		var args := OS.get_cmdline_user_args()
		_paced = 1
		if DisplayServer.get_name() == "headless" or "--fast" in args:
			_paced = 0
		for a in args:
			if a.begins_with("--play=") or a.begins_with("--keys="):
				_paced = 0
		if "--anim" in args:
			_paced = 1
	return _paced == 1


## How long a spell's effect shows on a figure it reaches (P85): START.EXE 0x2B8B's 4 frames (game speed + 1) times,
## 70 ms each by the code, ~63 ms as they come out: DOSBox at speed 6 (Combat Chat 67), 28 frames in 1.76-1.77 s on
## Haste's caster (c67ha f370-f399), each sleeper (c65sl f416-f447) and the held kobold (c66hp f433-f464); ours 1.96 s.
static func sparkle_time() -> float:
	return (CampScreen.speed + 1) * 4 * 0.063


## How long a combat message stays: game speed x 0.2 s, as the original.
static func message_hold() -> float:
	return CampScreen.speed * 0.2


func _on_combat_message(text: String) -> void:
	_on_message(text)
	if paced() and not _muted and not text.begins_with("ROUND "):
		_pending_msgs.append(text)
		_pending_subj.append(_combat.fx_subject)
		if not _draining:
			# Start once the action has queued all its messages (a volley's later darts, the
			# missile's flight): shown at once, a dart's miss went up before its volley's hits
			# were known (Jeremy's P16 test, 2026-11-14).
			_draining = true
			_show_messages.call_deferred()


## The original's sound for a line as it shows (Speaker; GAME.OVR's attack routine 0x13C01):
## each hit's line has the hit's (id 7, 0x13EF1), "slays helpless" too (0x13C54), and the one
## miss line of an attack that hit nothing the miss's (id 9, 0x13F6F; ours shows that line
## once, as the original); a cast's at its CASTS A SPELL / USES line (0x27E05), played on
## through its flight. In the original each sound in a fight lasts 0.1 s (DS:0x5374).
func _sound_for(msg: String) -> void:
	if msg.contains(" HITTING FOR ") or msg.contains(" SLAYS HELPLESS "):
		Speaker.play(Speaker.HIT)
	elif msg.ends_with(" AND MISSES"):
		Speaker.play(Speaker.MISS)
	elif _cast_sound > 0 and (msg.ends_with(" CASTS A SPELL") or msg.contains(" USES ")):
		Speaker.play(_cast_sound, true)
		_cast_sound = 0
	elif msg.contains(" TAKES ") and msg.contains(" OF DAMAGE"):
		# START.EXE 0x2B8B shows a figure's line with its picture: magic damage (flag 0, from the
		# damage routine 0x2C3C7) plays id 3 (0.15 s, played out).
		Speaker.play(Speaker.DAMAGE, true)
	elif _effect_line(msg):
		# ... and an effect (flag 1: the add-effect routine's line 0x2C617, "is Paralyzed",
		# "is turned", "is Healed", "is affected"...) id 4, cut when the picture's loop ends
		# (DS:0x5374 set again): 0.75 s in DOSBox (Combat Chat 10's cap/audio0002.wav).
		Speaker.play(Speaker.EFFECT, true, 0.75)


## A figure's effect line that the original shows through START.EXE 0x2B8B with flag 1: the
## monster powers' and turning's (0x10294 "is Paralyzed", 0x13AA1 "is turned") and a spell's
## line on a figure it reached (not "is unaffected", which the original prints plainly).
func _effect_line(msg: String) -> bool:
	if msg.ends_with(" IS PARALYZED") or msg.ends_with(" IS TURNED") or msg.ends_with(" BY FEAR") \
			or msg.ends_with(" WITH FEAR"):
		return true     # the fight's start fear (0x10705 / 0x10803) through the add-effect routine too (Combat Chat 68)
	if msg.ends_with(" IS CONFUSED") or msg.ends_with(" IS ENRAGED") or msg.ends_with(" GOES BERSERK") \
			or msg.ends_with(" RUNS AWAY") or msg.ends_with(" IS FIGHTING WITH SNAKES"):
		return true     # Confusion's and Sticks to Snakes' turn lines (CombatSpells._own_line), the spell's or a later round's
	if msg.ends_with(" IS UNAFFECTED") or msg.contains(" ATTACKS ") or msg.ends_with(" SAVES") \
			or msg.ends_with(" CASTS A SPELL") or msg.contains(" USES ") or _continues(msg):
		return false
	for k in _spell_hits:
		if msg.begins_with((_combatants[k].who as PartyMember).name.to_upper() + " "):
			return true
	return false


## A message that goes under the last one instead of replacing it.
func _continues(msg: String) -> bool:
	# Silver Blades' REFLECTS IT! goes on row 12 under the gaze's GAZES... (row 10), the lines kept (Talonius' Silver
	# Blades effhndlr.pas EffPetrifyingGaze, read only; DOSBox, Combat 175: MEDUSA / GAZES... / GARRET / REFLECTS IT!,
	# lab combat175/sb/op/n1_3; ours had cleared GAZES...).
	return not _panel_msgs.is_empty() and (_falls_line(msg) or msg.ends_with(" REFLECTS IT!"))


## A figure's fall (GOES DOWN, IS KILLED...).
func _falls_line(msg: String) -> bool:
	for w in ["GOES DOWN", "IS KILLED", "IS DYING", "FALLS DEAD", "IS DEAD FOREVER"]:
		if msg.contains(w):
			return true
	return false


## The figure a blow's message starts with ("" if none).
func _attacker(msg: String) -> String:
	var best := ""
	for c in _combatants:
		var n := (c.who as PartyMember).name.to_upper()
		if n.length() > best.length() and msg.begins_with(n + " "):
			best = n
	return best


## The original shows a volley's hits one by one and none of its misses; a miss shows only when
## the whole volley missed, once (lab: darts, three a round, at speeds 0 and 4).
func _skip_miss(msg: String, who: String) -> bool:
	if who == "" or not msg.ends_with(" AND MISSES"):
		return false
	if _shown_by.has(who):
		return true
	for m in _pending_msgs:
		if m.begins_with(who + " ") and (m.ends_with(" AND MISSES") or m.contains(" HITTING FOR ")):
			return true
	return false


## Shows the queued messages one at a time, the original's way (P16).
func _show_messages() -> void:
	_draining = true
	_shown_by.clear()
	_after_sparkles = false
	while not _pending_msgs.is_empty() and is_inside_tree():
		var msg := _pending_msgs[0]
		_pending_msgs.remove_at(0)
		var subj: int = _pending_subj.pop_front() if not _pending_subj.is_empty() else -1
		var who := _attacker(msg)
		if _skip_miss(msg, who):
			continue
		if msg.ends_with(" IS GUARDING") or msg == "ESCAPE IS BLOCKED" or msg == _blast_off_words():
			# The original has no "<name> is guarding": a computer-run figure's guard prints "Guarding" (START.EXE
			# 0x32E2) on row 24 under its own panel, the panel's lines kept (DOSBox, Combat Chat 49, tu_spec5: a
			# turned SPECTRE's run counts MOVE LEFT down to 4, then GUARDING; none of the lab's original screen logs
			# has the panel line). Jeremy's P113 read ours' "GHOUL IS GUARDING" as turned ghouls not running.
			# A runner's "Escape is blocked" likewise: the getaway (0x68:0x39, called by the player's flee at
			# 0xA440 and by the computer's run at 0xB52D) prints it through the row-24 routine 0xBA:0x1693 (the
			# player's seen in DOSBox, Combat Chat 47's flee_k6).
			if msg.ends_with(" IS GUARDING") and _moves_after_step >= 2 and paced():
				# A computer-run guard shows MOVE LEFT first, a frame before GUARDING: GAME.OVR 0xB3B2, each pass of the
				# figure's action, prints the label with the movement left at its top, the guarding pass too (DOSBox at
				# speed 6: hpk1, a kobold with no step: 6, GUARDING; fb_kob1, c65fb f076-f086: 6 4 3 2, 1, GUARDING); with
				# under a move left none (hpk1 c66hp f025-f037: 6 5 4 3 1, the last step, GUARDING; fb f054-f062).
				_move_label = "MOVE/ATTACK, MOVE LEFT = %d" % (_moves_after_step / 2)
				_refresh()
				if OS.has_environment("AIMDBG"):     # lab (Combat Chat 66)
					print("GUARDLABEL ", _move_label)
				await SafeWait.frame(self)
			_row24_msg = "GUARDING" if msg.ends_with(" IS GUARDING") else msg
			_move_label = ""
			_after_sparkles = false
			_refresh()
			await SafeWait.secs(self, message_hold())
			_row24_msg = ""
			_refresh()
			continue
		if msg == BLOW_MARK:
			if subj >= 0 and subj < _combatants.size():
				_panel_for = subj
				_panel_kept = false
				_panel_msgs.clear()
				_posed = subj
				_refresh()
				await SafeWait.secs(self, 0.1)     # the attack routine's Delay(100) after the pose
			continue
		if msg == FLY_MARK:
			# Silver Blades' gaze (Combat Chat 175; Talonius' Silver Blades effhndlr.pas EffPetrifyingGaze, read only): its
			# picture, the rebuild's icon 18 (COMSPR 5 / 133, the spell's spark), flown with 4 steps and a wait of `ms` after
			# each; the spark's 30 ms is ours' 240 px/s, so the gaze's 45 ms 160.
			var f: Array = _fly_queue.pop_front() if not _fly_queue.is_empty() else []
			if f.size() == 3 and int(f[0]) < _combatants.size() and int(f[1]) < _combatants.size():
				_refresh()
				_fly(_combatants[f[0]].cell, _combatants[f[1]].cell, [5, 133], 240.0 * 30.0 / float(f[2]))
				await flight_done
				_refresh()
			continue
		if msg == BACK_MARK:
			if subj >= 0 and subj < _combatants.size() and not _combatants[subj].down:
				# The mover's panel drawn again (the panel box cleared: the blow's lines go).
				_panel_for = -1
				_panel_msgs.clear()
				_posed = -1
				_refresh()
			continue
		if who != "":
			_shown_by[who] = true
		var dying := msg == "YOUR TEAMMATE IS DYING"
		if msg == CAST_MARK:
			# An announced cast (CASTS A SPELL shown before the aim): its sound (GAME.OVR 0x27E18, after the
			# aim) and its flight, the panel kept; the sound cut as at a CASTS A SPELL line's end (0x27E56;
			# 0.31 s in DOSBox when nothing flies).
			var snd := _cast_sound
			_cast_sound = 0
			if not _spell_flight.is_empty():
				if snd > 0:
					Speaker.play(snd, true)
				var sf := _spell_flight
				_spell_flight = {}
				if sf.has("from"):
					_fly(sf.from, sf.to, sf.get("frames", [5, 133]), 240.0)
					await flight_done
					# The spell's first line follows the spark at once (DOSBox at speed 6, Combat Chat 71: o70a f165-f166
					# and o71sl f242-f243, ~0.02 s; ours left the panel empty MESSAGE_GAP, 0.2 s). Not Fireball's (its burst).
					_after_sparkles = not sf.has("centre")
				Speaker.play(0xFF)
				if sf.has("centre"):
					_ensure_view(sf.centre, 0)     # Fireball (0x29746)
					_refresh()
			elif snd > 0:
				# Nothing flies: the spell's first line follows at once (DOSBox: Sleep's ~0.2 s after TARGET,
				# Mirror Image's 0.06 s after its SPELL line), the sound cut on its own.
				Speaker.play(snd, true, 0.31)
			continue
		var ai_item := _ai_cast_at >= 0 and msg.ends_with(" USES AN ITEM") and not _pending_msgs.is_empty() \
				and _pending_msgs[0].begins_with("ITEM: ")
		if ai_item:
			# A computer's item (CombatSpells.cast): ITEM:<name> on row 23 under its USES AN ITEM, then as a cast's line
			# (Talonius' Pool v1.3 magic.pas UseItemSpell, read only; DOSBox, Combat Chat 195: r2/kw_4.png ITEM:WAND).
			_aim_rows_kept = true
			_aim_end = false
			_kept_row23 = "ITEM:" + _pending_msgs[0].substr(6)
			_kept_prompt = ""
			_kept_items = []
		if ai_item or (_ai_cast_at >= 0 and msg.ends_with(" CASTS A SPELL") and not _pending_msgs.is_empty() \
				and _pending_msgs[0].begins_with("SPELL: ")):
			# A computer cast's CASTS A SPELL (see _ai_cast_at) stays the speed's pause, then the panel is cleared
			# before its SPELL: line: PrintCastSpellMsg pauses the same for every cast (Talonius' Pool v1.3 combatai.pas
			# and Curse's, read only: game delay x 225 ms in Pool, x 100 in Curse), so at speed 0 nothing shows (o70a);
			# seen in Curse (Combat Chat 94's cf_watch.log 52.41 / 54.92 / 56.29: a priest's CASTS A SPELL a line's time).
			if message_hold() > 0.0:
				_panel_msgs.clear()
				_panel_msgs.append(msg)
				_refresh()
				await SafeWait.secs(self, message_hold())
				_panel_msgs.clear()
				_refresh()
			continue
		if _ai_cast_at >= 0 and (msg.begins_with("SPELL: ") or msg.begins_with("ITEM: ")):
			# A computer cast: SPELL:<name> on row 23 with the box kept, then the box off, the pose and the spark (o70a
			# f134-f136: 0.04 s at speed 0), row 23 kept through the lines and cleared at their end (_aim_end).
			_after_sparkles = false
			_panel_msgs.clear()
			_aim_rows_kept = true
			_kept_row23 = ("SPELL:" + msg.substr(7)) if msg.begins_with("SPELL: ") else ("ITEM:" + msg.substr(6))
			_kept_prompt = ""
			_kept_items = []
			_refresh()
			if _ai_cast_dry > 0.0:
				var hold := _ai_cast_dry
				_ai_cast_dry = 0.0
				_ai_cast_at = -1
				await SafeWait.secs(self, hold)     # row 23 then cleared at the drain's end (_aim_end), the box kept
				continue
			await SafeWait.secs(self, 0.04)
			if _ai_cast_at >= 0 and _ai_cast_at < _combatants.size():
				_posed = _ai_cast_at
			_ai_cast_at = -1
			_box_off = true
			var snd := _cast_sound
			_cast_sound = 0
			if snd > 0:
				Speaker.play(snd, true, 0.31 if _spell_flight.is_empty() else 0.0)
			_refresh()
			if not _spell_flight.is_empty():
				var sf := _spell_flight
				_spell_flight = {}
				if sf.has("from"):
					_fly(sf.from, sf.to, sf.get("frames", [5, 133]), 240.0)
					await flight_done
					# The spell's first line follows the spark at once (DOSBox at speed 6, Combat Chat 71: o70a f165-f166
					# and o71sl f242-f243, ~0.02 s; ours left the panel empty MESSAGE_GAP, 0.2 s). Not Fireball's (its burst).
					_after_sparkles = not sf.has("centre")
				if snd > 0:
					Speaker.play(0xFF)
				if sf.has("centre"):
					_ensure_view(sf.centre, 0)
					_refresh()
			continue
		if msg.begins_with("ITEM: "):
			continue     # a computer's item with no cast drawn (unpaced): its row-23 name only
		if msg.begins_with("SPELL: "):
			_after_sparkles = false
			# A spell with no flight: its name on row 24 for a message's time, the panel kept.
			_row24_msg = "SPELL:" + msg.substr(7)
			_refresh()
			await SafeWait.secs(self, message_hold())
			_row24_msg = ""
			_refresh()
			continue
		if not _continues(msg) and not dying:
			_panel_msgs.clear()
			_refresh()
			if _after_sparkles:
				# A line straight after a spell's line with sparkles follows at once (the lines cleared for a tick):
				# DOSBox at speed 6 (Combat Chat 67): c67ha's BAKSHI IS HASTED, then BAKSHI AGES as the sparkles end;
				# c65sl's four FALLS ASLEEP 0.01 s apart (ours left the panel empty 0.2 s before each).
				await SafeWait.frame(self)
			elif Speaker.plays_out() and msg.contains(" ATTACKS "):
				# Curse: a blow's line comes ~0.04 s after the figure's choice, with or without a step before it
				# (MakeAttack's Delay(100) and panel; Talonius' Curse cbtacts.pas, read only). DOSBox at cycles 15000:
				# after a step, the step's sound -> the blow's ~0.09 s (Combat Chat 123's cap_a.wav, 9.374 -> 9.458 s;
				# ours' step is 0.05 s); standing, the choice's last draw -> the to-hit draw 0.030-0.050 s over 25
				# computer blows (Combat Chat 125, Tilverton's patrol, a time-stamped dice trace: draws 374, 398, 983).
				# Ours waited MESSAGE_GAP, Pool's filmed 0.2 s.
				await SafeWait.secs(self, 0.04)
			else:
				await SafeWait.secs(self, MESSAGE_GAP)
			if _flying:
				await flight_done
				await SafeWait.secs(self, 0.13)
		if who != "" and not _hold_seq.is_empty() and _hold_seq[0][0] == who:
			var hs: Array = _hold_seq.pop_front()
			if hs[2]:
				_fly(_hold_from, hs[1], [5, 133], 240.0, Speaker.SPELL)
				await flight_done
		_sound_for(msg)
		var pic_before: Array = _hit_pic
		if msg.contains(" TAKES ") and msg.contains(" OF DAMAGE"):
			# A damage line is the damage routine's (0x2C3C7 -> START.EXE 0x2B8B, picture set 0x17): the explosion, whatever
			# the spell (DOSBox at speed 6, Combat Chat 68: scrr_kob c68scr2 f475-f477, Magic Missile's KOBOLD / TAKES 12
			# POINTS with the burst on it; ours drew the spell's sparkles).
			_hit_pic = [10, 138]
		if dying:
			_panel_msgs.clear()
			_row24_msg = msg
		else:
			_panel_msgs.append(msg)
			# The sparkles go on the figure whose line it is (Combat.fx_subject): exactly for the cloud's saves (Jeremy,
			# 2026-11-23: a Stinking Cloud's sparkles on the wrong troll), by name only inside a spell's own lines
			# (-2), never on a line outside a spell (a guard's, a turn's IS COUGHING; ours had paired those by name).
			var cands: Array[int] = []
			if subj <= Combat.ROUTINE_SUBJECT:
				# A damage line through the damage routine outside a spell (a stirge's drink, fiery blows, acid): the
				# explosion on the figure hurt (START.EXE 0x2B8B, called from 0x2C3C7 with 0: picture set 0x17; DOSBox,
				# Combat Chat 64: the stirge band at speed 6, BRAM / TAKES 1 POINT / OF DAMAGE FROM / MAGIC with the burst
				# on BRAM, the stirge's panel kept).
				var k: int = Combat.ROUTINE_SUBJECT - subj
				cands = [k]
				_hit_pic = [10, 138]
				_bolt_on = false
				if not _spell_hits.has(k):
					_spell_hits.append(k)
				if OS.has_environment("AIMDBG"):     # lab (Combat Chat 64)
					print("ROUTINEBURST %s at %s: %s" % [(_combatants[k].who as PartyMember).name, _combatants[k].cell, msg])
			elif subj >= 0:
				cands = [subj]
				if not _spell_hits.has(subj):
					_hit_pic = [9, 137]      # a cloud's save in a later round: the sparkles
					_bolt_on = false
					_spell_hits.append(subj)
			elif subj == -2:
				if _bolt_on and not _bolt_started:
					# The bolt's lines go with the figures its walk reached, not the aim's straight-line preview, whose
					# squares the walk need not cross (P191: aimed at an empty square, the enemies beyond hit, no crackle
					# drawn; a preview figure the walk missed also kept the crackle from running on to the walk's end).
					_spell_hits = _combat.magic.bolt_hits.duplicate()
				cands = _bolt_order(_spell_hits, who)
			for k in cands:
				# A fall line (GOES DOWN...) is the damage routine's words under the figure's own line, with no picture
				# of its own (DOSBox, Combat Chat 65: fb_kob1, the skull on the burnt kobold and no burst; ours gave
				# the fall line the next KOBOLD's burst, and the skull went to that one).
				if (_combatants[k].who as PartyMember).name.to_upper() == who and not msg.contains(" ATTACKS ") \
						and not (subj == -2 and _falls_line(msg) and _last_hurt >= 0):
					_spell_hits.erase(k)
					_sparkle = k
					if k == _posed:
						# Sparkles on the caster draw him standing again (DOSBox prk1 at speed 6, Combat Chat 66:
						# BAKSHI IS PRAYING, the sparkle over his standing icon; ours kept the cast pose).
						_posed = -1
					if _bolt_on:
						# The walk reaches the square first, then its burst and line.
						_panel_msgs.erase(msg)
						_refresh()
						await _crackle_to(_walk_square(k))
						_panel_msgs.append(msg)
					break
			if _sparkle >= 0 and not _on_screen(_combatants[_sparkle].cell):
				# START.EXE 0x2B8B: a figure off the view first brings the view to it (0x3E0:0x4D, then 0x3E0:0x52 with
				# margin 3, as a step's 0x12FFC with 2), and the view stays there (DOSBox, Combat Chat 65: sl_kob1's
				# third sleeper at the field's right edge).
				_ensure_view(_combatants[_sparkle].cell, 3)
			if _sparkle >= 0:
				_last_hurt = _sparkle
				if OS.has_environment("AIMDBG"):     # lab (Combat Chat 65)
					print("BURST %d at %s subj %d: %s" % [_sparkle, _combatants[_sparkle].cell, subj, msg])
			if msg.contains("GOES DOWN") or msg.contains("IS KILLED") or msg.contains("FALLS DEAD"):
				# The fall is the figure whose line came last (a fireball's GOES DOWN under its own burst; DOSBox,
				# Combat Chat 65: fb_kob1's skull on the kobold just burnt, ours took the first KOBOLD lingering).
				var order: Array[int] = []
				for k in [subj, _last_hurt]:
					if k >= 0 and _lingering.has(k):
						order.append(k)
				order.append_array(_lingering)
				for k in order:
					if (_combatants[k].who as PartyMember).name.to_upper() == who:
						_lingering.erase(k)
						_skulls.append(k)
						# The fall's sound (id 5), played out while the line holds (both games' CreatureDowned:
						# Pool GAME.OVR 0x3154B, its wrapper's wait off first; Talonius' Pool v1.3 and Curse
						# cbtmap.pas, read only). DOSBox: Combat Chat 10's Pool capture (a 0.75 s sound: row 4,
						# 177 ticks); Combat Chat 121's Curse capture (row 4 at 30.6 s, until the next sound).
						Speaker.play(Speaker.DOWN, true)
						if OS.has_environment("AIMDBG"):     # lab (Combat Chat 65)
							print("SKULL %d at %s subj %d last %d" % [k, _combatants[k].cell, subj, _last_hurt])
						break
		_refresh()
		if (msg.ends_with(" CREATES A NOXIOUS CLOUD") or msg.ends_with(" CREATES A POISONOUS CLOUD")) \
				and not _combat.cloud_shows.is_empty():
			# GAME.OVR 0x28EEC-0x28F04: the line up, then the view centred on the aim and drawn with the cloud. Curse's
			# Cloudkill the same (Talonius' Curse magic.pas SpellCloudkill, read only): P208, ours never showed its cloud
			# (its squares kept their old ground: only Stinking Cloud's line took its show off the list).
			var cs: Dictionary = _combat.cloud_shows.pop_front()
			_ensure_view(cs.aim, -1)
			_refresh()
		var routine_burst := _sparkle >= 0 and (subj <= Combat.ROUTINE_SUBJECT or (msg.contains(" TAKES ") and msg.contains(" OF DAMAGE")))
		if _sparkle >= 0:
			# P85: START.EXE 0x2B8B shows the effect's 4 frames 70 ms apart (speed + 1) times with the message up
			# (GAME.OVR 0x2C617), and no hold after: 0.28 s at SPEED 0, 1.4 s at 4 (ours had at least 1.2 s).
			# The damage routine's burst (0x2C3C7) shows its 4 frames once, then the line holds a message's time
			# (DOSBox at speed 6, Combat Chat 67: Cause Light Wounds c67cl f417-f422, the stirge's drink c64 stf
			# f911-f916: 0.25 s of burst, 1.18 s more; every damage line so: the wand's bolt c67wd 1.43 s, Combat
			# Chat 65's fireball c65fb 1.45 s; ours had the sparkles' 1.76 s and no hold).
			var until := Time.get_ticks_msec() + (4 * 63 if routine_burst else int(sparkle_time() * 1000.0))
			while Time.get_ticks_msec() < until and is_inside_tree():
				await SafeWait.secs(self, 0.03)
				_refresh()
			_sparkle = -1
			_spark_who = -1
			_after_sparkles = not routine_burst
			if routine_burst:
				_refresh()
				await SafeWait.secs(self, message_hold())
			if _bolt_on and _spell_hits.is_empty():
				# The last figure hit: the walk goes on to its end (GAME.OVR 0x29B02's loop).
				await _crackle_to(Vector2i(-1, -1))
				_bolt_on = false
		else:
			_after_sparkles = false
			await SafeWait.secs(self, message_hold())
		if not _spell_flight.is_empty() and (msg.ends_with(" CASTS A SPELL") or msg.contains(" USES ")):
			var sf := _spell_flight
			_spell_flight = {}
			_panel_msgs.clear()
			# The original names the spell on row 24 while it flies ("SPELL:MAGIC MISSILE",
			# main's cold-open capture, chat 38), not in the panel.
			if not _pending_msgs.is_empty() and _pending_msgs[0].begins_with("SPELL: "):
				_row24_msg = "SPELL:" + _pending_msgs[0].substr(7)
				_pending_msgs.remove_at(0)
				if not _pending_subj.is_empty():
					_pending_subj.pop_front()
			_refresh()
			if sf.has("from"):
				_fly(sf.from, sf.to, sf.get("frames", [5, 133]), 240.0)
				await flight_done
			if sf.has("centre"):
				_ensure_view(sf.centre, 0)
				_refresh()
		if _cast_sound == 0 and (msg.ends_with(" CASTS A SPELL") or msg.contains(" USES ")):
			# The cast's sound plays while its line is drawn; then the wrapper's wait is set
			# again (0x27E56), which takes the driver off the timer: the sound stops there (in
			# DOSBox a cast's 1.0 s sound lasted 0.31 s).
			Speaker.play(0xFF)
		_row24_msg = ""
		if _hit_pic != pic_before and not (subj <= Combat.ROUTINE_SUBJECT):
			_hit_pic = pic_before     # the spell's own picture again for its later lines
		# A gaze's flight keeps the lines up: GAZES... while its picture flies, and with REFLECTS IT! while it flies back
		# (DOSBox, Combat 175: lab combat175/sb/filmp/q f018-f023).
		if _pending_msgs.is_empty() or (_pending_msgs[0] != FLY_MARK and not _continues(_pending_msgs[0])):
			_panel_msgs.clear()
			_skulls.clear()
		_refresh()
	if _aim_rows_kept and paced() and is_inside_tree():
		# The cast's end: the lines and row 23 (SPELL:) cleared, the AIM row kept, ~70 ms before the next figure's
		# panel (DOSBox at speed 6, Combat Chat 67: c67ha f400, c67sl f433, c67dm f343 and f523, c66hp f464; ours went
		# straight on).
		_aim_end = true
		_refresh()
		await SafeWait.secs(self, 0.07)
		_aim_end = false
	_draining = false
	_feed_typed.call_deferred()
	_aim_rows_kept = false
	_spell_hits.clear()
	_skulls.clear()
	_lingering.clear()
	_last_hurt = -1
	if _posed >= 0:
		_posed = -1
		_refresh()
	_panel_kept = false
	if not is_inside_tree():
		return   # P153: off the tree (F3's restart) nothing waiting on the lines goes on
	messages_shown.emit()


## Where the figure name `n` first stands as whole words in `s` (-1 if nowhere). The original builds a fight line from
## pieces, each name in its own colour (Talonius' Pool v1.3 tests/tcbtlog.pas: a colour code before the name, GREEN
## before "Hitting for ..."; read only), so a name is never found inside a word. P183 (Jeremy, Curse's Fire Knives):
## a MAGE in the fight made ours light "MAGE" inside DAMAGE in yellow, on a row of its own ("DA" / "MAGE").
static func _name_at(s: String, n: String) -> int:
	var k := s.find(n)
	while k >= 0:
		var before_ok := k == 0 or not _is_word_char(s[k - 1])
		var e := k + n.length()
		if before_ok and (e >= s.length() or not _is_word_char(s[e])):
			return k
		k = s.find(n, k + 1)
	return -1


static func _is_word_char(c: String) -> bool:
	return (c >= "A" and c <= "Z") or (c >= "a" and c <= "z") or (c >= "0" and c <= "9")


func _on_message(text: String) -> void:
	if text.begins_with("ROUND ") and dev_round_check.is_valid() and DevShortcuts.allowed() \
			and dev_round_check.call(int(text.substr(6))):
		_dev_win_now = true
	_messages.append(text)
	_turn_cleared = false
	_message_count += 1
	if _messages.size() > 6:
		_messages = _messages.slice(_messages.size() - 6)
	print(text)


## The panel's weapon line: the original builds the name from the item's words and its count
## (8 DARTS, then 5), not the record's cached name, and wraps it onto row 8 at a space
## (TWO-HANDED / SWORD) (main's cold-open capture, chat 38).
func _weapon_text(m: PartyMember) -> String:
	if not m.weapon:
		return ""
	var wn := m.weapon.name
	if CharacterSheet.game_path != "":
		var names := ItemNames.shared(CharacterSheet.game_path)
		if names.is_loaded():
			wn = names.name_of(m.weapon)
	return wn.to_upper()


## QoL DRAIN REMINDER (Jeremy approved 2026-11-22 23:07, the coach's restart read: two wight drains
## in 4:2 went by as one scroll line each, he saved over them): at a won or fled fight's end, row 24
## tells each party member a drain took levels from, a key each, before the results. Only when
## paced (a person playing); the lab's runs don't stop. The original says it once, mid-fight.
const DRAIN_KEY := "drain_reminder"
## QoL FALLEN MONSTERS (P101; Jeremy said yes 2026-11-23 07:33, off by default): a monster that is down but will get up
## (a troll waiting to rise, Combat.revive_in) is drawn as a dim skull on its squares. The original shows a downed
## monster only while its GOES DOWN line is up (DOSBox, Combat Chat 47), then bare floor.
const FALLEN_KEY := "fallen_monsters"
static var _fallen_cache := -1


static func fallen_monsters_on() -> bool:
	if _fallen_cache < 0:
		var c := ConfigFile.new()
		_fallen_cache = 0
		if c.load(GameData.SETTINGS_PATH) == OK:
			_fallen_cache = 1 if bool(GameData.setting(c, FALLEN_KEY, false)) else 0
	return _fallen_cache == 1


static func save_fallen_monsters(value: bool) -> void:
	var c := ConfigFile.new()
	c.load(GameData.SETTINGS_PATH)
	GameData.set_setting(c, FALLEN_KEY, value)
	c.save(GameData.SETTINGS_PATH)
	_fallen_cache = 1 if value else 0
var _drain_notes: Array = []


static func drain_reminder_on() -> bool:
	var c := ConfigFile.new()
	if c.load(GameData.SETTINGS_PATH) != OK:
		return true
	return bool(GameData.setting(c, DRAIN_KEY, true))


static func save_drain_reminder(value: bool) -> void:
	var c := ConfigFile.new()
	c.load(GameData.SETTINGS_PATH)
	GameData.set_setting(c, DRAIN_KEY, value)
	c.save(GameData.SETTINGS_PATH)


## The notes for `drained` (Combat.drained: member -> levels), none when the party fell.
static func drain_notes(drained: Dictionary, result: int) -> Array:
	var out: Array = []
	if result == 2:
		return out
	for m in drained:
		var n := int(drained[m])
		out.append("%s LOST %s." % [String(m.name), "A LEVEL" if n == 1 else "%d LEVELS" % n])
	return out


## What follows THE PARTY WINS / HAS FALLEN / HAS FLED (after any drain notes): an event fight won or lost goes
## straight on (the results, or main's THE END!); the rest wait for Esc or Enter.
func _after_result() -> void:
	if _event_fight and _result in [1, 2, 3]:
		# Straight on to the results (the original's "Continue Battle?" is skipped). Paced,
		# as the original: no line on row 24, the results ~0.1 s after the last line or the
		# NO (Combat Chat 12, main's cold-open capture). A fight lost the same way: the last line, then main's THE END!
		# (main chat 132, DOSBox at check 84's goblins with every member at 1 HP: no key, nothing on row 24; ours showed
		# THE PARTY HAS FALLEN. and waited for a key). A fight the party fled too (Combat Chat 144, DOSBox, Mogion's
		# altar with the members walking off the field: fl144b keys #547 BANDAGE -> #548 Enter at the results' PRESS
		# <ENTER>, fl1445 #503 -> #504, fl1447 #518 -> #519; ours held THE PARTY HAS FLED. for a key).
		await SafeWait.secs(self, 0.1 if paced() else 1.0)
		if visible and _event_fight and _result in [1, 2, 3]:
			_leave()


## Moves on to whoever acts next; computer-controlled turns play out on a timer.
func _advance() -> void:
	if not is_inside_tree():
		return   # P153: F3's scene restart took the screen away mid-fight (SafeWait)
	if _dev_win_now:
		_dev_win_now = false
		for c in _combat.combatants:
			if c.team == 1:
				c.down = true
		_combat.decided = true
	# P135 (Jeremy, 0.1.8: the mummies' fear lines over SIR KILLEMGOOD's panel): the lines of the fight's start (a mummy's
	# or Tyranthraxus's fear, GAME.OVR 0x10705 / 0x10803, before round 1's first figure) go on an empty panel, no figure
	# boxed, row 24 empty (DOSBox at speed 6, Combat Chat 68: check 543's mummies, c68fear f003-f048: BATTLE BEGINS...,
	# then THRENDER GRONE / IS UNAFFECTED, BAKSHI / IS UNAFFECTED, RHIANNON / IS PARALYZED / WITH FEAR ... alone, then
	# DARKSTAR's panel and menu). Ours drew the first member's panel and menu under them, its (HELPLESS) row overwritten.
	_opening = _combat.round_no == 0
	var i := _combat.next_turn()
	if _draining:
		await messages_shown
		if _combat == null:
			return
	_opening = false
	if i == Combat.ASK_CONTINUE:
		_asking_continue = true
		_pick = 1     # the YES / NO question 0x2D9A0 lights NO (0x2D9B9)
		if not _fight_menu().has("continue_prompt"):
			_on_message("CONTINUE BATTLE: YES NO")
		# (Death Knights: the panel keeps the figure, no line there; lab combat211/zz1.png.)
		_refresh()
		return
	if i < 0:
		_result = _combat.outcome()
		_combat.finish()
		_on_message(["", "THE PARTY WINS.", "THE PARTY HAS FALLEN.", "THE PARTY HAS FLED."][_result])
		_drain_notes = drain_notes(_combat.drained, _result) if paced() and drain_reminder_on() else []
		for n in _drain_notes:
			print(n)
		_refresh()
		if _drain_notes.is_empty():
			_after_result()
		return
	_selected = i
	_panel_for = -1
	_panel_kept = false
	_cmode = "menu"
	_aiming = false
	_aim_rows_kept = false
	_announcing = false
	_ai_cast_at = -1
	_turn_weapon_of = i
	_turn_weapon = _weapon_text(_combatants[i].who)
	if bool(_fight_menu().get("turn_clears_panel", false)):
		# Silver Blades (P254, Combat 233): each figure's turn start draws its panel with the box cleared (Talonius'
		# Silver Blades combat.pas, read only: panelDirty at the turn's start, CombatPrintCreatureInfo's ClearBox
		# 23,1-38,21). DOSBox, Combat 175 (lab combat175/sb/filmp/q f032-f033): MEDUSA / IS TURNED TO STONE gone at
		# the FIRE GIANT's turn. Ours kept a saved gaze's GAZES... (kept for its flight) into the next figure's turn.
		_panel_msgs.clear()
		_skulls.clear()
		_turn_cleared = true
	if _combat.curse_view() and _combat.view_on:
		# Curse's turn start (Talonius' Curse combat.pas, read only: DisplayMapViewCentered, then CombatPrintCreatureInfo
		# with combatRedraw set clears the whole panel, ClearBox 23,1-38,21): the view is the model's (combat.gd view),
		# and the last figure's lines go. Main's chapel fight (ECL6.67), DOSBox, Combat Chat 107: TOMAS's first menu with
		# FAELAR's 23,11 in the view's first column and an empty panel under his weapon; ours centred on TOMAS and kept
		# HIGH PRIEST BEGINS CASTING.
		_view = _combat.view
		_panel_msgs.clear()
		_turn_cleared = true
		if paced():
			_box_off = false
			_move_label = ""
			_moves_after_step = int(_combatants[i].get("moves", 0))
	elif paced():
		_ensure_view(_combatants[i].cell, 2)
		_box_off = false
		_move_label = ""
		_moves_after_step = int(_combatants[i].get("moves", 0))
	else:
		_centre_on_selected()
	_refresh()
	var going_off: Dictionary = _combat.magic.take_pending_aim(i) if _combat.magic else {}
	if not going_off.is_empty():
		# P80 (Combat Chat 22, DOSBox): at the turn a begun spell goes off the original shows no combat
		# menu: "CASTS A SPELL" with row 24 empty, then the aim. Ours aims it here, then casts it.
		_spell_resolving = true
		_cmode = "aim"
		_begin_spell(int(going_off.id), null)
		return
	if not _combatants[i].get("quick", false) and _combat.magic and _combat.magic.resolve_pending(i):
		# A player's spell begun last turn goes off at this turn, which it uses up.
		_refresh()
		await SafeWait.secs(self, 0.5 * CampScreen.delay_scale())
		if _draining:
			await messages_shown
		if _combat != null and _combat.active == i and _combatants[i].has("blast_wait"):
			_ask_blast()
			return
		if _combat != null and _combat.active == i and _combatants[i].has("flame_wait"):
			# Curse's Fire Shield: FLAME TYPE: HOT COLD after the cast's lines (magic.pas SpellFireShield); the turn
			# ends after the answer (_flame_answer).
			_flame_panel()
			_asking_flame = true
			_pick = 0
			_refresh()
			return
		if _combat != null and _combat.active == i:
			_combat.done()
			_advance()
		return
	if not _combatants[i].get("quick", false):
		_feed_typed.call_deferred()
	if _combatants[i].get("quick", false):
		if not paced():
			_ai_timer.start(0.35)
		else:
			# A QUICK member acts as a monster does: no menu, its panel then at once its first
			# step or blow (Combat Chat 12, main's cold-open capture, rounds 2-3: the panel ~0.03 s
			# after the last line clears, the blow's line 0.2 s later; the round-1 menus there were
			# the recorder's Q key, sent every 0.5 s).
			_ai_timer.start(TURN_START_CURSE if Speaker.plays_out() else TURN_START)


## Keys typed before the fight's first menu (main hands them on; Combat.key_queue): taken in order.
var _typed_keys: Array = []


func queue_keys(keys: Array) -> void:
	if _combat != null:
		_combat.key_queue.append_array(keys)
		_feed_typed.call_deferred()
	else:
		_typed_keys.append_array(keys)


## A player's menu takes the next typed key, then the one after while a player's menu still waits; a computer-run
## turn stops it (its opening poll reads the next one: Combat.ai_act). Then the keys typed during the fight while no
## menu waited (Combat.typed), all as one: the get-key's burst (KeyBurst).
func _feed_typed() -> void:
	if _combat == null or not visible or _result != 0 or not _player_waits():
		return
	var ev: InputEventKey = null
	if not _combat.key_queue.is_empty():
		ev = _combat.key_queue.pop_front()
	elif _combat.typed.has_key():
		ev = _combat.typed.take()
		if ev == null:
			return       # an extended key's scan code no key has: read, nothing done
	else:
		return
	_unhandled_input(ev)
	_feed_typed.call_deferred()


## A player's menu or question waits for a key (no computer-run turn, fight line or note running).
func _player_waits() -> bool:
	if _flash != "" or _draining or _announcing:
		return false
	if _asking_continue:
		return true
	return _combat.active >= 0 and not _combatants[_combat.active].get("quick", false)


func _ai_step() -> void:
	if _combat == null or not visible:
		return
	if _flash != "":
		# A note the poll put up (MAGIC ON: 0xBA:0x1693's Delay) holds the turn (DOSBox, Combat Chat 59).
		await _flash_timer.timeout
		if _combat == null or not visible:
			return
	var actor: Dictionary = _combatants[_combat.active] if _combat.active >= 0 else {}
	var before: Vector2i = actor.get("cell", Vector2i.ZERO)
	var moves_before: int = actor.get("moves", 0)
	var shown_before := _message_count
	var weapon_before: GameItem = (actor.who as PartyMember).weapon if not actor.is_empty() else null
	var up_before := _standing()
	var more := _combat.ai_act()
	_note_falls(up_before)
	if paced() and not actor.is_empty():
		_after_blow(_combat.active, shown_before, weapon_before)
	var curse_model_view: bool = _combat.curse_view() and _combat.view_on
	if paced() and not actor.is_empty():
		# The box goes at the figure's first step or blow; a guard with no step keeps it through GUARDING
		# (DOSBox, Combat Chat 49, tu_spec5 at speed 5: a cornered turned SPECTRE's box stayed up with GUARDING;
		# at a blow or a step it went within 0.1-0.2 s of the turn's start).
		var blow := false
		for k in range(maxi(0, _messages.size() - (_message_count - shown_before)), _messages.size()):
			if String(_messages[k]).contains(" ATTACKS "):
				blow = true
		var waiting: bool = actor.get("guarding", false) or (more and actor.get("fleeing", false))
		if (actor.cell != before or blow or not waiting) and _ai_cast_at < 0:
			_box_off = true     # (a computer cast's box goes at its SPELL: line, _show_messages)
		if actor.cell != before:
			Speaker.play(Speaker.STEP)    # a square moved (GAME.OVR 0x13071)
			_move_label = "MOVE/ATTACK, MOVE LEFT = %d" % (moves_before / 2)
			var stepped: Vector2i = actor.cell - before
			_moves_after_step = maxi(0, moves_before - (3 if stepped.x != 0 and stepped.y != 0 else 2))
			if not curse_model_view:
				# GAME.OVR 0x12F0D: a computer-run step whose square is off the view first brings
				# the walker's own square within 2, then keeps the new one in view.
				if not _on_screen(actor.cell):
					_ensure_view(before, 2)
				_ensure_view(actor.cell, 3)
		var t: int = actor.get("target", -1)
		if curse_model_view:
			# Curse: the model's view (combat.gd: CombatMoveCreature, AiMoveStep, MakeAttack's rules), which holds still
			# while a figure out of view walks with the map hidden (Combat Chat 116, main 201's rakshasa hall: the
			# original's g4 and g5, frames 0.15 s apart, keep the view (25,10) while the first margoyle walks in from
			# 23,10 and strikes DURGIN; ours' screen scrolled to the walker by the steps' rule above, main's ws3).
			_view = _combat.view
		elif _draining and t >= 0 and t < _combatants.size() and _combat.touching(actor, _combatants[t]):
			_ensure_view(_combatants[t].cell, 2)   # a blow; missiles are framed as they fly (step 4)
	elif curse_model_view:
		_view = _combat.view
	else:
		_centre_on_selected()
	_refresh()
	if _draining:
		await messages_shown
		if _combat == null or not visible or not is_inside_tree():
			return
	if more:
		# Pool's ~0.15 s between a computer turn's steps holds its sound call's 0.1 s wait (SoundCommand with autostop:
		# SoundDelay(10), DS:0x5374); Curse's call returns at once (Speaker.plays_out), so its steps come ~0.05 s apart
		# (DOSBox, Combat Chat 123, combat123/snd/cap_a.wav, the minotaurs' fight, all 367 draws equal: a minotaur's 5
		# steps between ALWYN's miss at 44.418 s and ALIAS's guard blow at 44.663 s; round 1's at 9.20-9.46 s).
		_ai_timer.start((0.05 if Speaker.plays_out() else 0.15) if paced() else 0.3)
	else:
		# The next figure's panel follows the last line's clearing at once (~0.03 s, a frame).
		await SafeWait.frame(self)
		if _combat != null:
			_advance()


func _after_player_action(what: String) -> void:
	if _draining:
		await messages_shown
		if _combat == null:
			return
	if what == "blocked":
		# GAME.OVR 0xA478 -> START.EXE 0xBA:0x1693: "Blocked" on row 24 in green for the message pause, then the
		# MOVE line again (Combat Chat 40; was CAN'T GO THERE, not an original string).
		_say("BLOCKED")
	elif what == "refused":
		# Curse: a step dearer than the movement left, the movement kept, the figure turned (Combat Chat 81, DOSBox:
		# a game-speed pause on row 24, then the MOVE prompt back; main chat 193).
		_say("CAN'T GO THERE")
	elif what == "no attacks":
		_on_message("CAN'T GO THERE")    # an enemy's square with no attacks left: not yet seen in the original
	elif what == "fell":
		if _combatants[_selected].team == 0:
			_on_message("YOUR TEAMMATE IS DOWN")
	var c: Dictionary = _combatants[_selected]
	var reaim := _reaim
	_reaim = -1
	if _combat.outcome() != 0 or what == "fled" or (c.moves <= 0 and c.attacks <= 0) \
			or (what == "attacked" and c.attacks <= 0):
		_advance()
	elif what == "attacked" and reaim >= 0 and _aim_for == "attack":
		# An aimed blow that leaves attacks (its target fell first) stays in AIM: the list is built again from the
		# attacker and the aim stays on the same entry, now the figure after the fallen one (both games' aim loop:
		# TARGET, then BuildAimTargets and a step of 0; Talonius' Pool v1.3 and Curse cbtacts.pas, read only). DOSBox
		# (Combat Chat 137, 6.64's stairs, st137d 44444444, holds at draws 315 and 319): GARRET killed giant spider 10
		# with two of three blows, the AIM menu came back, NEXT, TARGET struck thri-kreen 18 (d8; check 1033); ours went back to
		# the MOVE menu.
		_start_aim("attack", reaim)
	elif paced():
		_ensure_view(c.cell, 1)     # a step the player made: margin 1 (GAME.OVR 0x12F0D)
		_refresh()
	else:
		_centre_on_selected()
		_refresh()


# --- AIM ---------------------------------------------------------------------------------
# The original's AIM (lab, chat 11): the aim starts on the figure whose turn it is (RANGE = 0),
# NEXT / PREV step through the others nearest first, showing each one on the right with
# "RANGE = n"; TARGET (offered only where the attack is allowed) attacks it; MANUAL moves a
# cursor square with the arrows; CENTER brings the view to the aim; EXIT goes back. Spells
# aim the same way (_aim_for "spell": TARGET picks the square or figure).

var _aim_for := "attack"      # attack or spell
var _aim_cell := Vector2i.ZERO


func _start_aim(purpose: String = "attack", keep_index: int = -1) -> void:
	var me: int = _combat.active
	_aim_for = purpose
	_aim_list = [me]
	var others: Array[int] = []
	for j in _combatants.size():
		if j != me and not _combatants[j].get("down", false):
			others.append(j)
	var offensive := purpose == "attack" or _combat.magic.table.field(_spell_id, 14) != 0
	# The list NEXT walks is 0x3045B's from the aimer (GAME.OVR 0x15AE1, range 0xFF): the figures in sight,
	# nearest first in half-moves (a diagonal step 3, a straight one 2), ties by direction, the aimer sorted in
	# (Combat._by_distance). Ours sorted by range in steps, enemies first, and so walked a different figure
	# (Combat Chat 34: the spell lab's hand-cast Sleep, replayed in ours, aimed 12 deep at another kobold).
	others.assign(others.filter(func(j): return _combat.clear_line(_combatants[me], _combatants[j]).y == 1))
	# NEXT / PREV pass over a figure the aimer can't target (Combat.targetable: Invisibility unless he sees invisible,
	# Disappearance, a repelled vampire): both games' aim menus step on while the target veto refuses (Pool v1.3
	# CanAttackTarget, Curse CanTarget, Talonius' rebuilds, read only). Seen: Curse's finale traced (combat113 ty113b,
	# seed 22222222): GARRET's AIM, NEXT, NEXT, TARGET struck margoyle 8 (28,13), passing the invisible FAELAR and
	# DURGIN; ours struck margoyle 7 (27,13) and parted at draw 2634.
	others.assign(others.filter(func(j): return _combat.targetable(me, j)))
	# Pools of Darkness' cycle leaves the aimer's allies out, for an attack and a spell alike (Talonius' Pools
	# cbtacts.pas CombatAimMenu's BuildAimTargets: CanTarget with allowAlly 0, the aimer itself allowed, read only;
	# DOSBox Combat 278 pd o_rd4 / o_rd6, an attack; Combat 279 pd o_sp3 k83-k98, ALWYN's CURE SERIOUS WOUNDS: ALWYN,
	# the three WALKING TREEs, ALWYN again): game.json fight_menu "aim_skips_allies". The QoL setting below decides
	# when it is on (its helpful spell walks the party first).
	if GameData.game().get("fight_menu", {}).get("aim_skips_allies", false) and not skip_party_on():
		var own: int = _combatants[me].team
		others.assign(others.filter(func(j): return _combatants[j].team != own))
	_combat._by_distance(_combatants[me], others)
	_aim_list.append_array(others)
	if OS.has_environment("AIMDBG") and purpose == "spell":
		# lab (Combat Chat 64): squares in range with a clear line whose ground is seen through but not walked
		var f: Battlefield = _combat.field
		for y in Battlefield.HEIGHT:
			for x in Battlefield.WIDTH:
				if f.see_through(x, y) and not f.walkable(x, y) and _combat.range_between(_combatants[me].cell,
						Vector2i(x, y)) <= _combat.magic.spell_range(me, _spell_id) and _combat.line_steps(
						_combatants[me].cell, Vector2i(x, y)).y == 1:
					print("AIMLOW %s at %s ground pic %d" % [_combatants[me].who.name, Vector2i(x, y), f.tile(x, y)])
		print("AIMFROM %s %s range %d" % [_combatants[me].who.name, _combatants[me].cell,
			_combat.magic.spell_range(me, _spell_id)])
	_aiming = true
	_cmode = "aim"
	# Every aim starts on the first of the list, the caster or attacker himself (GAME.OVR 0x15D53: 0x15B84 takes
	# entry 0 and moves on only when 0x13880 refuses it; DOSBox, Combat Chat 23, lab save E: Bakshi's Sleep and
	# Magic Missile and Brother Sean's Magic Missile and Fireball opened on the caster, his panel up; ours started
	# a spell on the nearest other figure).
	_aim_index = 0
	if skip_party_on():
		# TARGETING SKIPS THE PARTY (QoL, C11-3): an attack or a harmful spell's NEXT / PREV
		# step through the enemies only, nearest first, starting on the nearest; a helpful
		# spell's through the party first (nearest first), then the enemies. MANUAL still
		# reaches any square. OFF: the original's cycle through every figure.
		var mine: int = _combatants[me].team
		var foes := others.filter(func(j): return _combatants[j].team != mine)
		var friends := others.filter(func(j): return _combatants[j].team == mine)
		if offensive and not foes.is_empty():
			_aim_list.assign(foes)
			_aim_index = 0
		elif not offensive:
			_aim_list.assign([me] + friends + foes)
	if keep_index >= 0:
		_aim_index = keep_index if keep_index < _aim_list.size() else 0
	# (A spell from an item starts on the user, with no SPELL: line: lab, Combat Chat 5, a
	# Restoration scroll used in the Slums' orc fight.)
	_show_aim()


const SKIP_PARTY_KEY := "aim_skips_party"
static var lab_original_aim := false   # lab (handcast=): the original's aim cycle whatever SETTINGS says


## SETTINGS: TARGETING SKIPS PARTY, ON (an addition, on unless turned off) or OFF (the original).
static func skip_party_on() -> bool:
	if lab_original_aim:
		return false
	var cf := ConfigFile.new()
	if cf.load(GameData.SETTINGS_PATH) != OK:
		return true
	return bool(GameData.setting(cf, SKIP_PARTY_KEY, true))


static func save_skip_party(on: bool) -> void:
	var cf := ConfigFile.new()
	cf.load(GameData.SETTINGS_PATH)
	GameData.set_setting(cf, SKIP_PARTY_KEY, on)
	cf.save(GameData.SETTINGS_PATH)


## `from`: NEXT / PREV's last figure in the list (-1 at the aim's start). With fight_menu aim_flight (Death Knights) the
## step flies the aim from that figure's square to the new one first (AdvanceAimTarget's CombatAnimateMovingIcon: the
## flight's view rule, combat.gd view_flight), then the view comes within 3 (DisplayMapViewCentered). Talonius' Pools
## cbtacts.pas, read only; Pool, Curse and Silver's rebuilds animate the same. DOSBox, Combat 226 (combat224 f/e21-e23,
## BAND AIDA's AIM at Kalaman's blue dragons): N 26,11 to W 20,12 leaves the view at 20,8 (the flight's midpoint 23,11
## - 3), W to E 34,13 (14 apart) at 31,10; ours centred on W (17,9).
func _show_aim(from := -1) -> void:
	_selected = _aim_list[_aim_index]
	_aim_cell = _combatants[_selected].cell
	_spell_cell = _aim_cell
	# fight_menu aim_box_flight (Pool, Silver Blades): NEXT / PREV fly a one-square box from the last figure's square
	# to the new one's (AdvanceAimTarget's CombatAnimateMovingIcon with pace 0: the box at each square, no delay, with
	# the flight's view rule, _fly's), then the box covers the new figure. Talonius' Pool v1.3 and Silver cbtacts.pas,
	# read only; DOSBox, Combat 254 (lab combat254): Pool's 2:20 ogres and trolls, pool/pf1_03, pf2_02, pf3_02 (the
	# box between the two, about 0.1 s); Silver's Vault fight op/fl3_02, fl4_02 (the view moved first, the box on its
	# way to the IRON GOLEM). Ours before: the box jumped. Pools (curse_facing; Combat 255, lab combat255 pd/fl n2_02,
	# n5_02, n6_02: the one-square box on its way, n4_02 the view moving; Talonius' Pools cbtacts.pas AdvanceAimTarget,
	# charhlp.pas CombatAnimateMovingIcon, the same rule): the flight starts from the model's view and leaves it there,
	# then the aim comes within 3 below (_land_box_flight keeps the two alike).
	var boxed := false
	if GameData.game().get("fight_menu", {}).get("aim_box_flight", false) \
			and (not _combat.curse_view() or _combat.map_visible) \
			and from >= 0 and from < _combatants.size() and _combatants[from].cell != _aim_cell:
		if _combat.curse_view():
			_view = _combat.view
		if not await _box_flight(_combatants[from].cell, _aim_cell):
			return     # a key landed it (_land_box_flight) and went on
		boxed = true
	if _combat.curse_view() and _combat.map_visible:
		var flight: bool = GameData.game().get("fight_menu", {}).get("aim_flight", false)
		if flight and from >= 0 and from < _combatants.size():
			_combat.view_flight(_combatants[from].cell, _aim_cell)
		_combat.view_scroll(_aim_cell, 3)     # Curse's aim menu centres on its figure (cbtacts.pas, Combat Chat 104)
		if flight or boxed or (_combat.view_on and not _on_screen(_aim_cell)):
			# The model's view is the screen's (else the stale one re-centres below). An aim off the screen takes the
			# model's too: ScrollView keeps the centre within 3..46, 3..21 (Talonius' Pools cbtmap.pas, read only); ours
			# centred past the field's edge (Combat 255, lab combat255 e5b/k11: a VAMPIRE CLERIC at 35,23, two grey rows).
			_view = _combat.view
	if OS.has_environment("AIMDBG"):     # lab: each aim step's figure, cell, range and TARGET (Combat Chat 64)
		print("AIMSTEP %d %s %s range %d target %s tl %d near %d" % [_aim_index, _combatants[_selected].who.name,
			_aim_cell, _combat.range_of(_combatants[_combat.active], _combatants[_selected]), _can_target(),
			_combat.line_steps(_combatants[_combat.active].cell, _aim_cell, false).x / 2,
			_combat.clear_line(_combatants[_combat.active], _combatants[_selected]).x / 2])
	if not _on_screen(_aim_cell):
		_centre_on(_aim_cell)
	_refresh()


func _on_screen(cell: Vector2i) -> bool:
	var d := cell - _view
	return d.x >= 0 and d.y >= 0 and d.x < VIEW_CELLS and d.y < VIEW_CELLS


func _centre_on(cell: Vector2i) -> void:
	_view = cell - Vector2i(3, 3)


## _ensure_view's move worked out without moving: the view that brings `cell` within `margin` of the centre.
static func _view_toward(view: Vector2i, cell: Vector2i, margin: int) -> Vector2i:
	var cx := view.x + 3
	var cy := view.y + 3
	if cell.x < cx - margin:
		cx = maxi(cell.x, 3)
	elif cell.x > cx + margin:
		cx = mini(cell.x, Battlefield.WIDTH - 4)
	if cell.y < cy - margin:
		cy = maxi(cell.y, 3)
	elif cell.y > cy + margin:
		cy = mini(cell.y, Battlefield.HEIGHT - 4)
	return Vector2i(cx - 3, cy - 3)


## The aim box's flight from square a to b, worked out at once: [view, the box's place in the view] at each square
## it is drawn on (pace 0 draws only where the path meets a square), by _fly's view rule (CombatAnimateMovingIcon):
## with an end off the view, a flight within 6 each way centred on its middle, a longer one carrying the view along.
func _box_flight_plan(a: Vector2i, b: Vector2i) -> Array:
	var view := _view
	var d := b - a
	var stepping := false
	var off := func(c: Vector2i) -> bool:
		var q := c - view
		return q.x < 0 or q.y < 0 or q.x >= VIEW_CELLS or q.y >= VIEW_CELLS
	if off.call(a) or off.call(b):
		if absi(d.x) <= 6 and absi(d.y) <= 6:
			view = _view_toward(view, Vector2i(a.x + d.x / 2, a.y + d.y / 2), 0)
		else:
			stepping = true
	var cam := view + Vector2i(3, 3)
	var leg_from := a
	var w0 := Vector2(a * CELL)
	var w1 := Vector2(b * CELL)
	var length := maxf(absf(w1.x - w0.x), absf(w1.y - w0.y))
	var plan := []
	var gone := 0.0
	while true:
		var w := w0.lerp(w1, gone / length if length > 0 else 1.0)
		var at := w - Vector2(view * CELL)
		if stepping and gone < length and (at.x < 0 or at.y < 0 or at.x > 6 * CELL or at.y > 6 * CELL):
			var st := a + Vector2i(int((w.x - w0.x) / CELL), int((w.y - w0.y) / CELL))
			cam += st - leg_from
			if st.x != leg_from.x:
				if st.x >= view.x + 6:
					cam.x = st.x + 3
				elif st.x <= view.x:
					cam.x = st.x - 3
			if st.y != leg_from.y:
				if st.y >= view.y + 6:
					cam.y = st.y + 3
				elif st.y <= view.y:
					cam.y = st.y - 3
			view = _view_toward(view, cam, 0)
			leg_from = st
			at = w - Vector2(view * CELL)
		elif stepping and gone >= length and off.call(b):
			view = _view_toward(view, b, 3)
			at = w - Vector2(view * CELL)
		var e := [view, Vector2i(roundi(at.x / CELL) * CELL, roundi(at.y / CELL) * CELL)]
		if plan.is_empty() or plan[-1] != e:
			plan.append(e)
		if gone >= length:
			break
		gone = minf(gone + CELL / 3.0, length)
	return plan


## Draws the aim box's flight (fight_menu aim_box_flight), a square at a time; false when a key landed it first.
func _box_flight(a: Vector2i, b: Vector2i) -> bool:
	var plan := _box_flight_plan(a, b)
	_box_flight_id += 1
	var me := _box_flight_id
	_box_flight_end = plan[-1][0]
	_box_flight_start = _view
	_box_flight_from = a
	_aim_flying = true
	var box := Image.create(CELL, CELL, false, Image.FORMAT_RGBA8)
	_bevel(box, Vector2i.ZERO)
	for e in plan:
		_view = e[0]
		_flight = {"img": box, "at": e[1]}
		_refresh()
		await SafeWait.secs(self, 0.025)     # Pool's flight over 4 squares took about 0.1 s (pool/pf1, pf3)
		if me != _box_flight_id or not is_inside_tree():
			return false
	_land_box_flight()
	return true


## The aim box's flight landed: its last view, no box in the air.
func _land_box_flight() -> void:
	_box_flight_id += 1
	_aim_flying = false
	_flight = {}
	_view = _box_flight_end
	if _combat != null and _combat.curse_view():
		# The model's view: the flight's rule from the view it started with (combat.gd view_flight: a long flight ends
		# centred on its end, Pools charhlp.pas CombatAnimateMovingIcon jumping the view there), then the aim within 3
		# (DisplayMapViewCentered).
		_combat.view = _box_flight_start
		_combat.view_flight(_box_flight_from, _aim_cell)
		_combat.view_scroll(_aim_cell, 3)
		_view = _combat.view
	if _view != _box_flight_start:
		print("   view %d,%d" % [_view.x, _view.y])     # lab: as _ensure_view's


func _aim_range() -> int:
	if _combat == null or _combat.active < 0:
		return 0
	return _combat.range_between(_combatants[_combat.active].cell, _aim_cell)


func _aim_why(j: int) -> String:
	var me: int = _combat.active
	if j == me or j < 0:
		return "NO TARGET"
	var m: PartyMember = _combatants[me].who
	if m.weapon_ranged:
		var why := _combat.why_not_shoot(me, j)
		if why == "" or (m.weapon_ranged_melee and _combat.touching(_combatants[me], _combatants[j])):
			return ""
		return why
	# Pools of Darkness measures a hand weapon's reach (1) from the attacker's square to the aim's square (NEXT / PREV:
	# the figure's own square), half the line's length, not to the nearest of a large figure's squares (Talonius' Pools
	# cbtacts.pas AimTargetMenu, the attack as the spell, read only; DOSBox Combat 280 pd o_at1 k79 / k81 / k83 / k87:
	# ALWYN's MACE, RANGE = 2 and no TARGET on each WALKING TREE, the one whose lower square touches him too):
	# game.json fight_menu "aim_range_to_cell".
	if GameData.game().get("fight_menu", {}).get("aim_range_to_cell", false):
		if _combat.range_between(_combatants[me].cell, _aim_cell) > 1:
			return "OUT OF RANGE"
	elif not _combat.touching(_combatants[me], _combatants[j]):
		return "OUT OF RANGE"
	# TARGET is offered whatever the attacks left (both games' AimTargetMenu: in reach and another figure); with none
	# the blow rolls nothing and the turn ends (MakeAttack's attack count test, then EndActions; Talonius' Pool v1.3
	# and Curse cbtacts.pas, read only). Combat Chat 153, DOSBox dx153a (4.34 A538, draw 3035): a slowed FAELAR with
	# no attack this round was offered TARGET on a helpless minotaur and his turn ended; ours offered none.
	return ""


## Why a spell's aim can't TARGET where it is ("" if it can): a figure walked to with NEXT / PREV by the in-sight
## list's range (CombatSpells.why_not_figure), a MANUAL square by the line to it and its ground (why_not).
func _spell_why() -> String:
	if _cmode == "aim" and _aiming and not _aim_list.is_empty():
		return _combat.magic.why_not_figure(_combat.active, _spell_id, _aim_list[_aim_index])
	return _combat.magic.why_not(_combat.active, _spell_id, _aim_cell)


## Whether TARGET is offered at the aim.
func _can_target() -> bool:
	if _aim_for == "spell":
		return _spell_why() == ""
	var who := _combat.occupant(_aim_cell)
	return who >= 0 and _aim_why(who) == ""


func _bottom_menu() -> Array:
	match _cmode:
		"aim":
			return ["NEXT", "PREV", "MANUAL"] + (["TARGET"] if _can_target() else []) + ["CENTER", "EXIT"]
		"manual":
			return (["TARGET"] if _can_target() else []) + ["CENTER", "EXIT"]
		"speed":
			# SLOWER only below 9, FASTER only above 0, as the camp's (main chat 162, DOSBox: GAMESPEED (0) : SLOWER EXIT).
			if _two_rows():
				# Death Knights: FASTER first (DOSBox, section 7: GAME SPEED: (1) FASTER SLOWER EXIT).
				return (["FASTER"] if CampScreen.speed > 0 else []) + (["SLOWER"] if CampScreen.speed < 9 else []) + ["EXIT"]
			return (["SLOWER"] if CampScreen.speed < 9 else []) + (["FASTER"] if CampScreen.speed > 0 else []) + ["EXIT"]
		"done":
			var items := []
			if _combat.can_guard():
				items.append("GUARD")
			items.append_array(["DELAY", "QUIT"])
			if _combat.first_dying(_combatants[_combat.active].team) >= 0:
				items.append("BANDAGE")
			if bool(_fight_menu().get("auto_in_done", false)):
				items.append("AUTO")     # Champions' GUARD DELAY QUIT BANDAGE AUTO SPEED EXIT (DOSBox, Combat 188)
			items.append("SPEED")
			if Combat.magic_menu_on():
				items.append(_magic_item())
			items.append("EXIT")
			return items
	var c: Dictionary = _combatants[_combat.active]
	var who: PartyMember = c.who
	if _two_rows():
		return _two_row_menu(c)
	# P36 (lab, Combat Chat 3: the original at 0 movement shows VIEW AIM USE QUICK DONE): MOVE
	# only with movement left (GAME.OVR 0x9E8E, fight record +6), USE only with items
	# (0x9EE8, the character's item count 0xC7).
	var items := []
	if int(c.get("moves", 0)) > 0:
		items.append("MOVE")
	items.append_array(["VIEW", "AIM"])
	if not who.items.is_empty():
		items.append("USE")
	# CAST: not once the figure has been wounded this round (GAME.OVR 0x9F46, record byte 1).
	# Nor inside the anti-magic shell (0x9F59).
	# Any memory slot holding a spell counts (0x9F18-0x9F44: bytes 0x17-0x2A above 0, a camp-only spell or one still
	# being memorized too; Combat Chat 62, DOSBox: BAKSHI with READ MAGIC alone offered CAST; ours left it out).
	if _combat.magic != null and not c.get("no_spells", false) and not _combat.anti_magic and \
			who.memorized.any(func(s: int) -> bool: return s > 0):
		items.append("CAST")
	# TURN: a cleric level (record +0x96) and no turn yet this fight (GAME.OVR 0x9F89: combat byte +0x11, set by
	# the turn 0x139A5, the block zeroed at each fight's setup 0xD909). Undead in sight or not (Player 32, p32a1:
	# ELWEN's menu lost TURN after her TURN; Combat Chat 33). The turn itself ends the turn (0x13B39).
	if Combat.turn_level(who) > 0 and _turn_offered(c):
		items.append("TURN")
	# Champions' YELL (GAME.OVR 0xB799): a kender (record race 5) while nobody has yelled this fight (DS:0x71A7).
	if _fight_menu().has("yell_race") and who.race_id == int(_fight_menu().yell_race) and _combat.yeller < 0:
		items.append("YELL")
	# Champions has no QUICK on the menu: its AUTO is in DONE's list (game.json fight_menu; GAME.OVR 0xB5F7 builds MOVE
	# VIEW AIM USE CAST TURN YELL DONE; DOSBox, Combat 188: the Tomb's fight, SIR LOIN MOVE VIEW AIM USE DONE).
	if bool(_fight_menu().get("quick", true)):
		items.append("QUICK")
	items.append("DONE")
	return items


## Columns between "AIM:" and NEXT: none in Pool and its series (AIM:NEXT), one in Death Knights (DOSBox, Combat 211:
## MOONSHINE's AIM, "AIM: NEXT PREV MANUAL CENTER EXIT", NEXT from column 5; lab combat211/a2.png); game.json
## fight_menu.aim_gap.
static func _aim_gap() -> int:
	return int(GameData.game().get("fight_menu", {}).get("aim_gap", 0))


## Death Knights' one menu on two rows (game.json fight_menu two_rows; Combat Chat 211; docs/death-knights-changes.md
## section 7, DOSBox, Combat 208; START.EXE 0xF134 "Move Aim Use Cast Turn Guard Quick@Delay Bandage Yell View Speed
## End"; the words each member gets as Pools' CombatMenu, Talonius' Pools combat.pas, read only, which the frames
## agree with): row 23 MOVE (movement left) AIM USE (items) CAST TURN GUARD (not with only a missile weapon) QUICK,
## row 24 DELAY BANDAGE (a member dying) YELL VIEW SPEED END. `_row23` keeps row 23's count for the drawing and Up/Down.
static func _two_rows() -> bool:
	return bool(_fight_menu().get("two_rows", false))


var _row23 := 0


func _two_row_menu(c: Dictionary) -> Array:
	var who: PartyMember = c.who
	var items := []
	if int(c.get("moves", 0)) > 0:
		items.append("MOVE")
	items.append("AIM")
	if not who.items.is_empty():
		items.append("USE")
	if _combat.magic != null and not c.get("no_spells", false) and not _combat.anti_magic and \
			who.memorized.any(func(s: int) -> bool: return s > 0):
		items.append("CAST")
	if Combat.turn_level(who) > 0 and _turn_offered(c):
		items.append("TURN")
	if _combat.can_guard():
		items.append("GUARD")
	items.append("QUICK")
	_row23 = items.size()
	items.append("DELAY")
	if _combat.first_dying(c.team) >= 0:
		items.append("BANDAGE")
	if _fight_menu().has("yell_race") and who.race_id == int(_fight_menu().yell_race) and _combat.yeller < 0:
		items.append("YELL")
	items.append_array(["VIEW", "SPEED", "END"])
	return items


## The two-row menu's light at each showing: the first word (Pools' ManualControl sets the choice to 1 before every
## CombatMenu; DOSBox: MOVE lit at every turn's start and after AIM's EXIT, section 7). Kept while Left / Right move it.
var _two_row_ctx := [-1, ""]


## The game's fight menu differences (content game.json "fight_menu"; Pool's when absent).
static func _fight_menu() -> Dictionary:
	var f = GameData.game().get("fight_menu", {})
	return f if f is Dictionary else {}


## TURN once a fight (GAME.OVR 0x9F89: the combat block's +0x11), or in Champions while the member's turns are fewer
## than the fight's loads of undead (fight_menu turn_loads_at: the record byte 0xDA, counted into DS:0x8859 at each
## LOAD_MON, GAME.OVR 0xECD; each TURN adds 1, 0x16061; DOSBox, Combat 188, the Tomb's four SKELETAL DRAGONs, one load:
## 0x8859 = 1, BAND AIDA's and BOO BEGONE's TURN once each, then no TURN on their menus).
func _turn_offered(c: Dictionary) -> bool:
	if _fight_menu().has("turn_loads_at"):
		return int(c.get("turns", 0)) < _undead_loads
	return not c.get("tried_turning", false)


func _lit(items: Array) -> int:
	return EclVM.menu_lit(items.size())     # past the last word: the first, for good (0x2CC8C)


func _bevel(img: Image, at: Vector2i) -> void:
	# Pools: the cursor is COMSPR's picture 15 in its own colours (Talonius' Pools combatst.pas CombatStart loads COMSPR
	# 0-21 into icon slots 13-34, cbtmap.pas DrawCursorCell draws slot 28, read only; *seen*: main 309's pdlab frames
	# c309/pd307/drag_p225_realm k06, the box's grey 150,166,178 is COMSPR's palette slot 87; Combat Chat 240).
	if EgaPicture.vga_game() and _art != null:
		var spr := _art.sprite(15)
		if spr != null:
			var inside := Rect2i(Vector2i.ZERO, img.get_size())
			for y in mini(spr.get_height(), CELL):
				for x in mini(spr.get_width(), CELL):
					var c := spr.get_pixel(x, y)
					if c.a > 0.0 and inside.has_point(at + Vector2i(x, y)):
						img.set_pixelv(at + Vector2i(x, y), Color(c.r, c.g, c.b))
			return
	# The original's cursor square (lab): light grey, white along the top and the left two
	# columns, black along the bottom and the right two columns.
	img.fill_rect(Rect2i(at, Vector2i(CELL, CELL)), Color8(170, 170, 170))
	img.fill_rect(Rect2i(at, Vector2i(CELL - 1, 1)), Color8(255, 255, 255))
	img.fill_rect(Rect2i(at, Vector2i(2, CELL - 1)), Color8(255, 255, 255))
	img.fill_rect(Rect2i(at + Vector2i(CELL - 2, 1), Vector2i(2, CELL - 1)), Color8(0, 0, 0))
	img.fill_rect(Rect2i(at + Vector2i(1, CELL - 1), Vector2i(CELL - 1, 1)), Color8(0, 0, 0))
	# Only inside the image (main chat 93): release builds don't check set_pixel's bounds (debug builds log an
	# error and skip it), so a box for a figure off the view (the caster after a cast moved the view) wrote outside
	# the image: Jeremy's crashes after TARGET in 0.1.7-test2 (a segfault on the release template).
	var inside := Rect2i(Vector2i.ZERO, img.get_size())
	if inside.has_point(at + Vector2i(CELL - 1, 0)):
		img.set_pixelv(at + Vector2i(CELL - 1, 0), Color8(0, 0, 0))
	if inside.has_point(at + Vector2i(0, CELL - 1)):
		img.set_pixelv(at + Vector2i(0, CELL - 1), Color8(255, 255, 255))


func _say(text: String, then: Callable = Callable(), hold := -1.0) -> void:
	_flash = text
	_after_flash = then
	_flash_timer.start(hold if hold > 0.0 else CharacterSheet.MESSAGE_TIME)
	print(text)
	_refresh()


func _aim_input(event: InputEvent, key: Key) -> void:
	if _aim_flying:     # a key during the aim box's flight lands it at once, then counts as usual
		_land_box_flight()
	var items := _bottom_menu()
	var choice := _menu_choice(event, key, items)
	if event.is_action("ui_cancel"):
		choice = "EXIT"
	if _cmode == "manual":
		var moves := {KEY_UP: Vector2i(0, -1), KEY_DOWN: Vector2i(0, 1), KEY_LEFT: Vector2i(-1, 0),
			KEY_RIGHT: Vector2i(1, 0), KEY_HOME: Vector2i(-1, -1), KEY_PAGEUP: Vector2i(1, -1),
			KEY_END: Vector2i(-1, 1), KEY_PAGEDOWN: Vector2i(1, 1), KEY_KP_8: Vector2i(0, -1),
			KEY_KP_2: Vector2i(0, 1), KEY_KP_4: Vector2i(-1, 0), KEY_KP_6: Vector2i(1, 0),
			KEY_KP_7: Vector2i(-1, -1), KEY_KP_9: Vector2i(1, -1), KEY_KP_1: Vector2i(-1, 1), KEY_KP_3: Vector2i(1, 1),
			# the top row's digits as the keypad's (the cursor's menu 0x1596E has the extended flag: main chat 157)
			KEY_8: Vector2i(0, -1), KEY_2: Vector2i(0, 1), KEY_4: Vector2i(-1, 0), KEY_6: Vector2i(1, 0),
			KEY_7: Vector2i(-1, -1), KEY_9: Vector2i(1, -1), KEY_1: Vector2i(-1, 1), KEY_3: Vector2i(1, 1)}
		if moves.has(key):
			# The cursor stays on the field (GAME.OVR 0x1568D: x clamped to 0-49, y to 0-24; Combat Chat 64).
			_aim_cell = (_aim_cell + moves[key]).clamp(Vector2i.ZERO, Vector2i(Battlefield.WIDTH - 1, Battlefield.HEIGHT - 1))
			_spell_cell = _aim_cell
			var who := _combat.occupant(_aim_cell)
			if who < 0 and _aim_for == "spell":
				who = _combat.body_at(_aim_cell)    # a fallen member's body (0x157B9)
			if who >= 0:
				_selected = who
			if OS.has_environment("AIMDBG"):     # lab (Combat Chat 64)
				print("AIMMANUAL %s target %s" % [_aim_cell, _can_target()])
			if not _on_screen(_aim_cell):
				_centre_on(_aim_cell)
			_refresh()
			return
	if choice == "":
		return
	_pick = items.find(choice)
	match choice:
		"NEXT":
			var was: int = _aim_list[_aim_index]
			_aim_index = (_aim_index + 1) % _aim_list.size()
			_show_aim(was)
		"PREV":
			var was: int = _aim_list[_aim_index]
			_aim_index = (_aim_index + _aim_list.size() - 1) % _aim_list.size()
			_show_aim(was)
		"MANUAL":
			_cmode = "manual"
			_refresh()
		"CENTER":
			_centre_on(_aim_cell)
			_refresh()
		"EXIT":
			if _cmode == "manual":      # lab: MANUAL's EXIT goes back to the AIM menu
				_cmode = "aim"
				_refresh()
				return
			if _aim_for == "spell":
				# EXIT uses up one pick (GAME.OVR 0x14BD1); with picks left the aim starts over, with none the spell
				# goes off on the figures picked, and with none picked the original asks (0x27EF2) "ABORT SPELL?".
				# The aim's answer, none, is the caster's target now (0x1465B; Combat Chat 34, hpo1: BAKSHI's
				# QUICK turn after two EXITs picked a new target with d4).
				# Curse's EXIT ends the picking: the spell goes off on the figures picked so far (Talonius' Curse
				# cbtacts.pas, the pick loop's count set to 0; Combat Chat 92, h5's draw 480: ALWYN's HOLD PERSON at
				# the medusa alone, ours had restarted the aim and took the beholder as well).
				_combatants[_combat.active].target = -1
				_picks_left -= 1
				if _pick_budget >= 0:
					# Area code 5: EXIT ends the picking and the spell goes off on whoever was picked; with nobody it is
					# spent for nothing (Combat Chat 77: the memorized slot cleared, no ABORT SPELL?).
					_spell_cell = _combatants[_combat.active].cell
					_finish_cast()
					return
				if GameData.game().get("aim_exit_casts", false):
					if not _spell_picks.is_empty():
						_finish_cast()
						return
					# Curse, nobody picked: the spell isn't cast and ABORT SPELL? comes at once; NO starts the picking
					# again with its full count (Talonius' Curse cbtacts.pas SelectCombatTargets, the pick loop's count
					# set to 0, cast false; magic.pas, the cast loop's Abort Spell?; read only). Was Pool's rule here:
					# the aim started over for the next pick (Combat Chat 143, DOSBox tq2: TOMAS's delayed HOLD PERSON
					# with no target left, keys #156 EXIT -> #157 ABORT SPELL? YES).
					_picks_left = _combat.magic.max_picks(_spell_id) if _combat.magic.aim_kind(_spell_id) == "pick" else 1
					_asking_abort = true
					_pick = 1
					_refresh()
					return
				if _picks_left > 0:
					_restart_pick_aim()
					return
				if not _spell_picks.is_empty():
					_finish_cast()
					return
				_picks_left = 1
				_asking_abort = true
				# The YES / NO question 0x2D9A0 lights NO (0x2D9B9); Death Knights lights YES whichever word AIM had lit
				# (fight_menu.abort.lit 0; DOSBox, Combat 211, lab combat211: NEXT + Esc n4, EXIT + Enter q7, PREV + Esc
				# q9), and NO goes back to AIM with the second word lit, PREV (q5, q8: the shared light).
				_pick = int(_fight_menu().get("abort", {}).get("lit", 1))
				if bool(_fight_menu().get("abort", {}).get("recentre", false)):
					# Pools: the aim's Esc / EXIT turns the box off and centres the view on the caster before the question
					# (Talonius' Pools cbtacts.pas CombatAimMenu: cursorOn off, ScrollView to the caster's cell, read
					# only; DOSBox Combat 279 pd o_sp3 k100: ALWYN in the view's middle column, no box).
					_centre_on(_combatants[_combat.active].cell)
				_refresh()
				return
			_aiming = false
			_cmode = "menu"
			_selected = _combat.active
			_centre_on_selected()
			_refresh()
		"TARGET":
			var me: int = _combat.active
			if Combat.field_log():     # the field log (Combat Chat 42): the aim taken
				var tj := _combat.occupant(_aim_cell)
				print("CHOICE R%d %s TARGET %s at %d,%d%s" % [_combat.round_no, (_combatants[me].who as PartyMember).name,
					_combat.magic.table.name_of(_spell_id) if _aim_for == "spell" else _aim_for, _aim_cell.x, _aim_cell.y,
					(" on %d %s" % [tj, (_combatants[tj].who as PartyMember).name]) if tj >= 0 else ""])
			if _aim_for == "spell":
				_spell_target()
				return
			var j := _combat.occupant(_aim_cell)
			if j >= 0 and _combatants[j].team == _combatants[me].team and not _asking_ally:
				_asking_ally = true
				_pick = 1     # the YES / NO question 0x2D9A0 lights NO (0x2D9B9)
				_ally_target = j
				_refresh()
				return
			_attack_aimed(j)


## The active figure attacks figure j (TARGET in AIM, or YES at "ATTACK ALLY:").
func _attack_aimed(j: int) -> void:
	var me: int = _combat.active
	_reaim = _aim_index if _aiming else -1
	_aiming = false
	_cmode = "menu"
	_selected = me
	var shown_before := _message_count
	var weapon_before: GameItem = (_combatants[me].who as PartyMember).weapon
	var up_before := _standing()
	if _combat.sweep(me, j):
		pass                      # GAME.OVR 0xA5BD: the sweep comes first (Combat Chat 7)
	elif (_combatants[me].who as PartyMember).weapon_ranged and not _combat.touching(_combatants[me], _combatants[j]):
		_combat.shoot(me, j)
	else:
		_combat.attack(me, j)
	_note_falls(up_before)
	if paced():
		_after_blow(me, shown_before, weapon_before)
	_after_player_action("attacked")


func _standing() -> Array[int]:
	var out: Array[int] = []
	for i in _combatants.size():
		if not _combatants[i].get("down", false):
			out.append(i)
	return out


## Figures that were standing before and are down now linger until their fall is shown.
func _note_falls(up_before: Array[int]) -> void:
	if not paced():
		return
	for i in up_before:
		if _combatants[i].get("down", false) and not _lingering.has(i):
			_lingering.append(i)


## After figure i acted (P16, paced): if it struck at its target, its attack pose, and for a
## missile weapon the missile's flight.
func _after_blow(i: int, shown_before: int, weapon: GameItem) -> void:
	var c: Dictionary = _combatants[i]
	var t: int = c.get("target", -1)
	if t < 0 or t >= _combatants.size():
		return
	var name := (c.who as PartyMember).name.to_upper()
	var struck := false
	# The messages since the action began (counted, as _messages keeps only the last six:
	# with a plain index, every pose, missile and skull stopped after the sixth message,
	# Jeremy's P16 step 4 test).
	for k in range(maxi(0, _messages.size() - (_message_count - shown_before)), _messages.size()):
		var msg := String(_messages[k]).to_upper()
		if msg.begins_with(name + " ") and (msg.ends_with(" AND MISSES") or msg.contains(" HITTING FOR ")):
			struck = true
	if not struck:
		return
	_posed = i
	# QUICK may change weapons during its turn (Phineas: dagger to darts); the last dart thrown
	# can leave none readied: then the weapon from before the turn.
	var now: GameItem = (c.who as PartyMember).weapon
	if now != null and (c.who as PartyMember).weapon_ranged:
		weapon = now
	if _combat.touching(c, _combatants[t]) or weapon == null or _types == null:
		return
	var frames := missile_frames(weapon.type, _types.flags(weapon.type))
	if not frames.is_empty():
		# GAME.OVR 0x14EAB: id 6 as the missile flies, played out; at its end id 12, and the wait
		# set again at once (0x15065), which silences the speaker: id 12 is never heard. Curse's by the item's
		# type (Speaker.missile_sound).
		_fly(c.cell, _combatants[t].cell, frames, 720.0, Speaker.missile_sound(weapon.type))


## A spell went off (paced): the caster's pose; for a spell aimed away from the caster, COMSPR's
## spark (5 / 133 by turns, ~240 px/s) flown to the aim after "CASTS A SPELL" (lab: Bakshi's
## Magic Missile and Sleep); each figure the spell reaches shows sparkles (9 / 137 by turns)
## while its message is up, (game speed + 1) x 0.28 s (sparkle_time; P85). Fireball and Lightning Bolt show the
## burst instead (P86); the bolt's crackle walking its squares (COMSPR 6 / 134) is not drawn yet.
## A computer caster's begun spell with nothing to aim at (CombatSpells.resolve_pending): its SPELL:<name> on row 23
## with the box kept, then row 23 cleared; no pose, spark or sound (DOSBox, Combat Chat 71: o70a f472-f474).
## A weighed instant spell whose aim then finds nothing: the same for ~0.04 s (o70a f1449-f1451: LIRA's SLEEP).
func _on_spell_dropped(i: int, _id: int, begun: bool) -> void:
	if paced() and i >= 0 and i < _combatants.size():
		_ai_cast_at = i
		_ai_cast_dry = 0.46 if begun else 0.04


func _on_spell_cast(i: int, id: int, cell: Vector2i, targets: Array) -> void:
	if not paced() or i < 0 or i >= _combatants.size():
		return
	var caster := (_combatants[i].who as PartyMember).name.to_upper()
	var ai_cast := false
	if not _cast_announced:
		for k in _pending_msgs.size() - 1:
			if _pending_msgs[k].to_upper() == caster + " CASTS A SPELL" and _pending_msgs[k + 1].begins_with("SPELL: "):
				ai_cast = true
			if _pending_msgs[k].to_upper() == caster + " USES AN ITEM" and _pending_msgs[k + 1].begins_with("ITEM: "):
				ai_cast = true      # a computer's item (CombatSpells.cast)
	if ai_cast:
		_ai_cast_at = i     # posed at its SPELL: line
	else:
		_posed = i
	# The cast's sound (GAME.OVR 0x27E05, in a fight once the aim is taken): id 11 for
	# Fireball, 8 for Lightning Bolt, 2 for the rest.
	_cast_sound = 11 if id == CombatSpells.FIREBALL else (8 if id == CombatSpells.LIGHTNING else 2)
	# Hold Person: the cast's spark goes to the last figure aimed, the first its loop takes (P108's film,
	# Combat Chat 50: DOSBox hpk15, three kobolds: the spark flew from BAKSHI to the third aimed, then its
	# line; the second and first aimed each got their own spark after).
	var to := _combat.magic.aim_point(i, id, cell, targets)
	_hit_pic = [10, 138] if id in [CombatSpells.FIREBALL, CombatSpells.LIGHTNING, 60] else [9, 137]
	_bolt_on = id in [CombatSpells.LIGHTNING, 60]
	_bolt_started = false
	_bolt_walk = []
	# Fireball's spark flies to the aim too, and then its handler (GAME.OVR 0x29683) centres the view on the aim
	# (0x29746: 0x3E0:0x52 with margin 0) before the bursts (DOSBox, Combat Chat 65: fb_kob1 at speed 6, the spark
	# from BAKSHI to the aimed kobold in 0.3 s, then the view moved one column and two rows; P86's "no spark",
	# Combat Chat 42, was filmed at speed 0).
	if _combat.magic.aim_kind(id) != "self" and to != _combatants[i].cell:
		_spell_flight = {"from": _combatants[i].cell, "to": to}
	if id == CombatSpells.FIREBALL:
		_spell_flight["centre"] = cell
	if not _spell_flight.is_empty() and id in GameData.game().get("flame_flight_spells", []):
		# Pools (game.json flame_flight_spells; Combat 249; Talonius' Pools magic.pas's cast in a fight, read only:
		# spells 47, 64, 74, 115 build icon 30, COMSPR 17-19 by the flight's direction; every other spell icon 17, the
		# spark): the flame flies, pointed as the arrow is.
		_spell_flight["frames"] = ["flame"]
	if _cast_announced and not _muted:
		# No line after the aim: the cast's sound and its flight go first, before the spell's lines.
		_pending_msgs.append(CAST_MARK)
		_pending_subj.append(-1)
		if not _draining:
			_draining = true
			_show_messages.call_deferred()
	_spell_hits = []
	for t in targets:
		_spell_hits.append(int(t))
	# Hold Person (GAME.OVR 0x286E9): the targets last to first; every one but the first taken
	# gets the cast's sound again (id 2, played out) and a spark flown from the caster to it
	# before its save and line. The lines are paired with their figures in that order, not by name
	# alone (Jeremy's P108: three ORCs aimed, ours sparked the first aimed under the last one's line).
	_hold_seq = []
	if (id == 23 or id == 49) and targets.size() > 1:
		_hold_from = _combatants[i].cell
		_spell_hits.reverse()
		for n in range(targets.size() - 1, -1, -1):
			var t: int = targets[n]
			_hold_seq.append([(_combatants[t].who as PartyMember).name.to_upper(), _combatants[t].cell,
					n < targets.size() - 1])


## Lightning Bolt's crackle (P86; DOSBox, Combat Chat 42's film lb1 at 30 fps): the bolt's walk is drawn by the
## flight routine (START.EXE 0xBA:0x1A29, from GAME.OVR 0x29B02 / 0x2A1E4: COMSPR 6 / 134) stop by stop, and each
## square's figure gets its burst and line (0x298D4) as the walk reaches it. The routine draws a step every third
## of a square and waits its [bp+6] in ms after each (0x2884): the spark passes 30 (0x27E4D), the bolt 50
## (0x29AFF), so the crackle goes at 30/50 of the spark's ~240 px/s (P86, Combat Chat 45: ours filmed at 1x beside
## the original's lb1, 30 fps: the original's walk from the aim to the bounce and back took ~0.7 s, ours' 0.3 s). Flies the crackle along the walk's squares up to `to` (the walk's end for (-1, -1)); squares off
## the view are passed over.
## The figures a spell reached, for matching its lines by name: during a bolt's walk the same-named ones in the
## order the walk reaches their squares (several kobolds hit: the line is the next one's on the walk).
func _bolt_order(hits: Array[int], who: String) -> Array[int]:
	if not _bolt_on:
		return hits
	var out := hits.duplicate()
	out.sort_custom(func(a: int, b: int) -> bool: return _walk_index(a) < _walk_index(b))
	return out


## Where the bolt's walk still to come first reaches figure k: on any of its squares, as the hits (occupant) go; a
## large figure's top-left square need not be on the walk (P189: three ettins, the middle one crossed on another of
## its squares, its line matched to the third ettin: the bursts went 1, 3, 2). 999 when the walk misses it.
func _walk_index(k: int) -> int:
	var order: Array = _combat.magic.bolt_path if not _bolt_started else [_crackle_at] + _bolt_walk
	var mine: Array[Vector2i] = _combat.cells(_combatants[k])
	for n in order.size():
		if order[n] in mine:
			return n
	return 999


## The square of figure k the walk reaches first (its top-left square when the walk misses it).
func _walk_square(k: int) -> Vector2i:
	var order: Array = _combat.magic.bolt_path if not _bolt_started else [_crackle_at] + _bolt_walk
	var n := _walk_index(k)
	return order[n] if n < order.size() else _combatants[k].cell


func _crackle_to(to: Vector2i) -> void:
	if not _bolt_started:
		_bolt_started = true
		_bolt_walk = _combat.magic.bolt_path.duplicate()
		if _bolt_walk.is_empty():
			return
		_crackle_at = _bolt_walk.pop_front()     # the aim's square: the spark ended there
	var hit := _sparkle
	_sparkle = -1               # no burst while the crackle walks
	while _crackle_at != to and not _bolt_walk.is_empty():
		var p: Vector2i = _bolt_walk.pop_front()
		if _on_screen(_crackle_at) and _on_screen(p):
			_fly(_crackle_at, p, [6, 134], 240.0 * 30.0 / 50.0)
			await flight_done
		_crackle_at = p
	_sparkle = hit
	_refresh()


## A figure's icon is drawn mirrored when it faces S, SW, W or NW (dir 4-7): GAME.OVR 0x31F68
## mirrors the picture for any dir above 3 (DOSBox fb_kob1: the kobolds facing S drawn as the ones
## facing W) (was: only the dirs with a step west).
static func _mirrored(dir: int) -> bool:
	return dir > 3


## P206: a missile's picture by its item type, as the original picks it (Talonius' Pool v1.3 cbtacts.pas RangedAttackAnim,
## Curse cbtacts.pas AnimateMissile, read only; the COMSPR blocks in the original's order: 0-2 the arrow's facings, 3 the
## axe, 4 the flask, 7 the rock, 8 the sling stone). A bow or crossbow shoots its arrow or quarrel (straight); a thrown
## item by its type: straight (Pool 9, 21, 28, 31, 73; Curse adds 100, its magic dart), spinning (2, 7, 20), the flask
## (85, 86), the sling stone (Pool 47; Curse 47, 98, 101), else the rock; a sling (a launcher without ammunition) the
## sling stone. Was: by the flags alone, so a dart (flags 0x1A: the 0x08 bit) flew as the sling stone in both games
## (Jeremy, P206, Dexam's fight) and a spear spun; the lab film behind _arrow saw Darkstar's dart fly as the arrow.
const MISSILE_PICTURES := {"straight": [9, 21, 28, 31, 73], "spin": [2, 7, 20], "flask": [85, 86], "stone": [47]}

static func missile_frames(type: int, f: int) -> Array:
	if f & (ItemTypes.FLAG_ARROWS | ItemTypes.FLAG_QUARRELS):
		return ["arrow"]
	if f & ItemTypes.FLAG_THROWN or type == 9:
		var pics: Dictionary = GameData.game().get("missile_pictures", MISSILE_PICTURES)
		var kind := ""
		for k in ["straight", "spin", "flask", "stone"]:
			for v in pics.get(k, []):
				if int(v) == type:     # game.json's numbers are floats
					kind = k
		match kind:
			"straight": return ["arrow"]
			"spin": return [3, 131]
			"flask": return [4, 132]
			"stone": return [8, 136]
		return [7, 135]
	if f & ItemTypes.FLAG_LAUNCHER:
		return [8, 136]
	return []


## The arrow sprite for a flight from a to b, mirrored for the left diagonals (lab: Darkstar's
## dart thrown down-left).
## `base`: the first of the three facings (0 the arrow; Pools' flame 17).
func _arrow(a: Vector2i, b: Vector2i, base := 0) -> Image:
	var d := Vector2(b - a)
	var sector := int(round(atan2(d.x, -d.y) / (PI / 4.0))) % 8
	if sector < 0:
		sector += 8
	var block: int = [0, 1, 2, 129, 128, 129, 130, 1][sector] + base
	var img := _art.sprite(block)
	if img != null and sector in [5, 7]:
		img = img.duplicate() as Image
		img.flip_x()
	return img


## A missile's flight from cell a to cell b (P16); `sound` (if any) plays through it and stops
## as it lands.
func _fly(a: Vector2i, b: Vector2i, frames: Array, speed: float, sound := 0) -> void:
	_flying = true
	if sound > 0:
		Speaker.play(sound, true)
	# The view during a flight (DOSBox, Combat Chat 71: check 526's fight, ELWEN's SLEEP on kobolds far off; the
	# original's flight routine, read in Talonius' Pool v1.3): with the start or the end off the view, a flight that
	# fits in a view (7 cells or less each way) is drawn with the view centred on its middle (the start plus half the
	# distance, rounded toward the start); a longer one starts in the view as it is, and each time the icon leaves the
	# view, the view moves on with it: the icon's cell put at the view's edge it came in by (3 cells past the centre)
	# on the axes it moved along, the centre carried along with it on the others; at the end, an end still off the
	# view is brought in (margin 3). Was: the view centred on the middle at once, and a far flight left the view.
	var d := b - a
	var stepping := false
	if not _on_screen(a) or not _on_screen(b):
		if absi(d.x) <= 6 and absi(d.y) <= 6:
			_ensure_view(Vector2i(a.x + d.x / 2, a.y + d.y / 2), 0)
		else:
			stepping = true
	var cam := _view + Vector2i(3, 3)
	var leg_from := a
	var w0 := Vector2(a * CELL)
	var w1 := Vector2(b * CELL)
	var length := maxf(absf(w1.x - w0.x), absf(w1.y - w0.y))
	var t := 0.0
	var started := Time.get_ticks_msec()
	while is_inside_tree():
		t = (Time.get_ticks_msec() - started) / 1000.0
		var gone := minf(t * speed, length)
		var w := w0.lerp(w1, gone / length if length > 0 else 1.0)
		var at := w - Vector2(_view * CELL)
		if stepping and gone < length and (at.x < 0 or at.y < 0 or at.x > 6 * CELL or at.y > 6 * CELL):
			var s := a + Vector2i(int((w.x - w0.x) / CELL), int((w.y - w0.y) / CELL))
			cam += s - leg_from
			if s.x != leg_from.x:   # the axes moved along since the last move of the view
				if s.x >= _view.x + 6:
					cam.x = s.x + 3
				elif s.x <= _view.x:
					cam.x = s.x - 3
			if s.y != leg_from.y:
				if s.y >= _view.y + 6:
					cam.y = s.y + 3
				elif s.y <= _view.y:
					cam.y = s.y - 3
			_ensure_view(cam, 0)
			leg_from = s
			at = w - Vector2(_view * CELL)
		elif stepping and gone >= length and not _on_screen(b):
			_ensure_view(b, 3)
			at = w - Vector2(_view * CELL)
		var img: Image = _arrow(a, b, 17 if frames[0] == "flame" else 0) if frames[0] is String \
				else _art.sprite(frames[int(t * 15.0) % frames.size()])
		_flight = {"img": img, "at": Vector2i(int(at.x) / 8 * 8, int(at.y) / 8 * 8)}
		if (frames == [5, 133] or frames == ["flame"]) and _posed >= 0 and _combatants[_posed].cell == a and gone >= CELL:
			# A spell's spark that has left the caster's square: the field drawn under it again shows the caster
			# standing (DOSBox, Combat Chat 65: sc_orc1 and sl_kob1 at speed 6, BAKSHI's cast pose for the
			# spark's first ~0.12 s only; ours kept it to the end of the spell's lines).
			_posed = -1
		_refresh()
		if gone >= length:
			break
		await SafeWait.frame(self)
	_flight = {}
	_flying = false
	if sound > 0:
		Speaker.play(0xFF)
	_refresh()
	if not is_inside_tree():
		return   # P153
	flight_done.emit()


## Curse's Fire Shield answered (hot or cold; or aborted: the spell already spent), then the turn ends as a begun
## spell's does.
func _flame_answer(hot: bool, aborted := false) -> void:
	var i: int = _combat.active
	var w: Dictionary = _combatants[i].get("flame_wait", {})
	_combatants[i].erase("flame_wait")
	if not aborted and not w.is_empty():
		_combat.magic.fire_shield_flames(i, hot, int(w.id), int(w.dur))
	_refresh()
	await SafeWait.secs(self, 0.5 * CampScreen.delay_scale())
	if _draining:
		await messages_shown
	if _combat != null and _combat.active == i:
		_combat.done()
		_advance()


## Silver Blades' Delayed Blast Fireball (game.json delayed_blast; P256): the delay's question, its answer, the line.
static func _blast_cfg() -> Dictionary:
	var d = GameData.game().get("delayed_blast", {})
	return d if d is Dictionary else {}


static func _blast_prompt() -> String:
	return String(_blast_cfg().get("prompt", "BLAST DELAY IN SEGMENTS (1-50)? "))


static func _blast_most() -> int:
	return int(_blast_cfg().get("most", 50))


static func _blast_off_words() -> String:
	return String(_blast_cfg().get("off_words", "\u0001none"))     # no line matches when the game has none


func _ask_blast() -> void:
	_flame_panel()
	_asking_blast = true
	_blast_typed = ""
	_refresh()


func _blast_answer(segs: int) -> void:
	var i: int = _combat.active
	var w: Dictionary = _combatants[i].get("blast_wait", {})
	_combatants[i].erase("blast_wait")
	if not w.is_empty():
		_combat.magic.delayed_blast(i, segs, w)
	_refresh()
	await SafeWait.secs(self, 0.5 * CampScreen.delay_scale())
	if _draining:
		await messages_shown
	if _combat != null and _combat.active == i:
		_combat.done()
		_advance()


## The hot letter or Enter on the lit item ("" for neither).
## A YES / NO question's key (0x2D9A0 through the menu 0x2CC8C): 1 YES, 0 NO, -1 none. Only Y and N answer: the
## question asks again until the menu returns one of them (the set at 0x2D980), so Enter (0x2CC8C returns 0x0D) and
## Esc do nothing (DOSBox, Combat Chat 56: ATTACK ALLY: YES NO stayed up through Enter and Esc). ',' and '.' move
## the highlight. The word taken stays lit for the next menu (0x2CF4B).
func _yes_no(event: InputEvent, key: Key) -> int:
	if key == KEY_COMMA or key == KEY_PERIOD:
		EclVM.menu_step(2, -1 if key == KEY_COMMA else 1)
		get_viewport().set_input_as_handled()
		_refresh()
		return -1
	if key == KEY_Y:
		_pick = 0
		return 1
	if key == KEY_N:
		_pick = 1
		return 0
	if event.is_action("ui_accept") and key != KEY_SPACE and GameData.game().get("menu_enter_lit", false):
		# Curse's YesNoMenu is MenuHorizontal with NO lit, and Curse's Enter gives the lit word's letter (Pool's gives
		# Enter, so its loop waits for Y or N; Talonius' Pool v1.3 and Curse menucore.pas, read only). DOSBox, Combat
		# Chat 123, the minotaurs' fight (c123a, frames 056-057): Enter at CONTINUE BATTLE: THE PARTY HAS WON.
		return 1 if _pick == 0 else 0
	return -1


## Silver Blades' fight menu (game.json menus arrows_light): Left / Right and 4 / 6 move the light, wrapping; comma
## and period are no keys (Talonius' Silver Blades menucore.pas MenuHorizontal, read only; main chat 260 for its script
## menus). The light starts on the first word (_cmode's setter).
static func _fight_menu_lights() -> bool:
	# Death Knights' two-row menu too (DOSBox, section 7: Left / Right through both rows, wrapping).
	return bool(GameData.game().get("menus", {}).get("arrows_light", false)) or _two_rows()


func _menu_choice(event: InputEvent, key: Key, items: Array) -> String:
	if _two_rows() and _cmode == "menu" and key in [KEY_UP, KEY_DOWN, KEY_8, KEY_2, KEY_KP_8, KEY_KP_2]:
		# Up and Down alike swap rows by place (Pools' MenuHorizontal MoveVertical, read only; DOSBox section 7): on row
		# 23 the word as far along row 24, else the last; on row 24 back by row 23's count, else row 23's last.
		var at := _lit(items) + 1
		if at <= _row23:
			at = mini(at + _row23, items.size())
		else:
			at = mini(at - _row23, _row23)
		EclVM.menu_hl = at - 1
		_refresh()
		return ""
	if _fight_menu_lights() and _cmode != "manual" and not items.is_empty():
		if key in [KEY_LEFT, KEY_RIGHT, KEY_4, KEY_6, KEY_KP_4, KEY_KP_6]:
			if items.size() > 1:
				EclVM.menu_step(items.size(), -1 if key in [KEY_LEFT, KEY_4, KEY_KP_4] else 1)
				_refresh()
			return ""
		if key == KEY_COMMA or key == KEY_PERIOD:
			return ""
	if (key == KEY_COMMA or key == KEY_PERIOD) and not items.is_empty():
		# ',' and '.' move the shared highlight left and right, wrapping (0x2CE93 / 0x2CEB7; main chat 122).
		EclVM.menu_step(items.size(), -1 if key == KEY_COMMA else 1)
		_refresh()
		return ""
	if event.is_action("ui_accept") and not items.is_empty():
		# The fight's menus (MOVE VIEW AIM ..., DONE's, SPEED's, AIM's) take neither Enter nor Space: the menu routine
		# returns 0x0D / 0x20 and their callers (GAME.OVR 0xA772, 0xAA0E, 0x15427 ...) test only letters. AIM's cursor
		# (MANUAL, 0x1596E) takes Enter as TARGET (0x15979), Space not (main chat 158, DOSBox at check 84's goblins,
		# RHIANNON's hand turn: Enter and Space at each menu left the screen unchanged; ours took the lit word).
		if _cmode == "manual" and key != KEY_SPACE:
			return _cursor_enter(items)
		if key != KEY_SPACE and GameData.game().get("menu_enter_lit", false):
			# Curse's menu routine turns Enter into the lit word's first letter (Talonius' Curse menucore.pas
			# MenuHorizontal, read only). DOSBox, main's frames of the high priest's circle (lab c199 ck103 a6) and the
			# finale's door (ck111): NESSA's Enter on the lit MOVE gave MOVE/ATTACK, MOVE LEFT = 6 (Combat Chat 111).
			return String(items[clampi(_lit(items), 0, items.size() - 1)])
		return ""
	if _cmode == "manual" and event is InputEventKey and not (event as InputEventKey).ctrl_pressed \
			and not (event as InputEventKey).alt_pressed:
		# The cursor's menu has the extended flag and its case tests scan codes as letters (cbtacts.pas
		# ManualAimCursor): Shift+F1 (0x54, 'T') is Enter's TARGET, F9 (0x43, 'C') CENTER (main chat 162, DOSBox).
		if key == KEY_F1 and (event as InputEventKey).shift_pressed:
			return _cursor_enter(items)
		if key == KEY_F9 and not (event as InputEventKey).shift_pressed:
			return "CENTER"
	for it in items:
		if key == OS.find_keycode_from_string(String(it).substr(0, 1)):
			return it
	return ""


## Enter at the aim cursor: TARGET where it is offered; elsewhere the cursor's loop ends all the same and the aim's
## menu comes back, as EXIT (main chat 162, DOSBox at check 84's goblins: RANGE = 0, Enter: AIM:NEXT PREV MANUAL).
func _cursor_enter(items: Array) -> String:
	return "TARGET" if "TARGET" in items else "EXIT"


# --- CAST ---------------------------------------------------------------------------------
# The original's CAST: the caster's memorized spells, then (for a spell that isn't on the
# caster alone) the aim, with "ABORT SPELL?" on leaving. QoL: the cells an area spell will
# cover are shaded while aiming. Modern controls: C casts, ↑/↓ choose the spell, Enter
# picks it; arrows move the aim, Tab jumps to the next figure, Enter casts (or picks a
# figure, D when done picking), Esc asks ABORT SPELL? (YES: the spell is lost, the turn ends).

var _use_items: Array[GameItem] = []    # kept for the developer layout (empty)


## USE: the items page on grey (READY lit); USE there on a readied item that casts a spell
## (potion, wand, scroll...) aims it as CAST does, spending the item's charge.
func _start_use() -> void:
	_recount_after_sheet = true
	_sheet.open_combat(_party_view(), _active_index(), "use", 0)
	_sheet.no_use = _no_items_now()


## No USE in the fight's item list for a figure that may use no item this round (GAME.OVR 0x21FDE: record +0x108's
## byte 2, set each round 0x127FB, cleared by the cough 0xF6C0 and Silence 0xF36A). Main chat 144, DOSBox (Player
## 56's 4:2 ghouls, ELWEN's Stinking Cloud on ARN and CEDRIC): coughing ARN's and CEDRIC's USE lists READY DROP
## HALVE JOIN EXIT, BRAM's (outside the cloud) READY USE DROP HALVE JOIN EXIT.
func _no_items_now() -> bool:
	var c: Dictionary = _combatants[_combat.active]
	return c.get("no_items", false) or (c.who as PartyMember).has_affect(CombatSpells.EFFECT_SILENCED)


## CAST: the spells page on grey, "CHOOSE SPELL:" CAST EXIT.
func _start_cast() -> void:
	if _combat.magic == null:
		return
	if _combatants[_combat.active].who.ready_spells().is_empty():
		# Only spells still being memorized: the list (0x239D6 mode 0) has nothing and returns at once, no page (0x14C56).
		_refresh()
		return
	_sheet.open_combat(_party_view(), _active_index(), "cast", 0)


## The sheet's people: the active figure alone (its index 0).
func _party_view() -> Array[PartyMember]:
	var out: Array[PartyMember] = [_combatants[_combat.active].who]
	return out


func _active_index() -> int:
	return 0


## VIEW or USE opened the sheet: its close works out the member's attack count again (Combat.recount_attacks; P207).
var _recount_after_sheet := false

func _after_sheet() -> void:
	if _combat != null:
		for c in _combatants:
			(c.who as PartyMember).recalculate(_types)
		if _recount_after_sheet and _combat.active >= 0 and _combat.active < _combatants.size() \
				and not _combatants[_combat.active].get("down", false):
			_combat.recount_attacks(_combat.active)
	_recount_after_sheet = false
	_refresh()


func _on_spell_chosen(id: int) -> void:
	if _combat == null or _combat.magic == null:
		return
	if _combat.magic.table.when(id) == SpellTable.WHEN_CAMP:
		# GAME.OVR 0x14C67: a spell whose table byte +0xB is 0 (Friends, Read Magic, Find Traps, Knock, Strength, Cure
		# Disease): "Camp Only Spell" through the row-24 note 0xBA:0x1693, the spell kept, back to the member's menu
		# with the turn not spent (Combat Chat 62, DOSBox: BAKSHI's READ MAGIC, 21407 draws the same after).
		_say("CAMP ONLY SPELL")
		return
	if not _combat.magic.castable(_combat.active).has(id):
		_say("CAN'T CAST THAT NOW")
		return
	_begin_spell(id, null)


func _on_item_used(it: GameItem) -> void:
	var m: PartyMember = _combatants[_combat.active].who
	var id := CharacterSheet.item_spell(m, it)
	if id > 0 and _combat.magic != null:
		_begin_spell(id, it)


## A READY in a fight that hurt the member (CharacterSheet.member_hurt; an aligned sword of another alignment): the
## original leaves the item list for the fight's screen (GAME.OVR 0x11D45 -> 0xBA:0x2B88: the field around the member,
## no box, the panel's top and row 24 empty), shows the damage routine's line with its burst (START.EXE 0x2B8B, the
## explosion, sprites 10/138) and, when the member went down, its fall words with the skull, then the item list again
## (DOSBox, Combat Chat 63: sw_kob at speed 6, tmp/c63/gsw_514-531; BAKSHI / TAKES 15 POINTS / OF DAMAGE FROM / MAGIC,
## the burst, BAKSHI / IS KILLED, BAKSHI'S ITEMS). Ours said the line on the sheet's row.
var _bare := false
var _opening := false                # the fight's start lines (P135): no panel, no box, row 24 empty
## Death Knights' leadership page ([leader, follower] while it shows; Combat.leadership) and the key that ends it.
var _lead_page: Array = []
signal _lead_key


func _on_ready_hurt(words: String, past: int) -> void:
	if _combat == null or _combat.active < 0:
		return
	var j: int = _combat.active
	_sheet.visible = false
	_bare = true
	_hit_pic = [10, 138]
	_bolt_on = false
	if not _spell_hits.has(j):
		_spell_hits.append(j)
	var was := _combat.fx_subject
	_combat.fx_subject = j
	_combat.message.emit(words)
	_combat.fx_subject = was
	if past >= 0:
		var up_before := _standing()
		_combat.ready_downed(j, past)
		_note_falls(up_before)
	_refresh()
	while _draining and is_inside_tree():
		await SafeWait.frame(self)
	_spell_hits.erase(j)
	_bare = false
	_panel_msgs.clear()
	_refresh()
	_sheet.resume()


## CAST from a scroll's page by a member who can't read it, in a fight (CharacterSheet.scroll_oops; game.json item_use
## oops_in_fight; Talonius' Pools viewchar.pas UseItem, read only): the fight's screen, <NAME> / OOPS! under the panel,
## then a spell castable in a fight ends the turn and leaves the scroll (EndActions, RemoveSpellFromScroll); a camp-only
## spell keeps it and gives the item list back. Outside a fight seen in DOSBox (Combat 252: RAIZEL, thief 20, a MAGE
## SCROLL 3 SPELLS: RAIZEL / OOPS! on rows 18-19 over the page, the item list after, the scroll whole); in a fight read only.
func _on_scroll_oops(it: GameItem) -> void:
	if _combat == null or _combat.active < 0:
		return
	var j: int = _combat.active
	var m: PartyMember = _combatants[j].who
	var id := CharacterSheet.item_spell(m, it)
	_sheet.visible = false
	var was := _combat.fx_subject
	_combat.fx_subject = j
	_combat.message.emit("%s OOPS!" % m.name)
	_combat.fx_subject = was
	_refresh()
	while _draining and is_inside_tree():
		await SafeWait.frame(self)
	if id > 0 and _combat.magic != null and _combat.magic.table.when(id) != SpellTable.WHEN_CAMP:
		CharacterSheet.spend_use(m, it, id)
		_sheet.end_for_turn()
		_combat.done()
		_refresh()
		_advance()
		return
	_panel_msgs.clear()
	_refresh()
	_sheet.resume()


var _spell_resolving := false        # aiming a begun spell at the turn it goes off (P80)


func _begin_spell(id: int, item: GameItem) -> void:
	if item == null and not _spell_resolving and _combat.magic.begin_cast(_combat.active, id):
		# A casting time: BEGINS CASTING, no aim yet; the turn ends.
		_casting = ""
		_aiming = false
		_cmode = "menu"
		_refresh()
		_advance()
		return
	_spell_id = id
	_use_item = item
	_combat.magic.item_in_use = item != null     # the aim's range at level 6 with an item (DS:0x6DBF)
	_spell_picks = []
	_picks_left = _combat.magic.max_picks(id) if _combat.magic.aim_kind(id) == "pick" else 1
	_pick_budget = -1
	_pick_vote = 0
	if _combat.magic.weighted_pick(id):
		_pick_budget = _combat.magic.pick_budget(_combat.active, id)     # drawn as the aim begins
		_picks_left = 255
	var self_spell := _combat.magic.aim_kind(_spell_id) == "self"
	if self_spell and item != null:
		# A scroll's spell with no aim goes off as the aimed ones below: no USES AN ITEM (Talonius' Pool v1.3 magic.pas
		# UseItemSpell and Pools viewchar.pas UseItem name only an item that isn't readable, read only; DOSBox, Combat
		# 246 o_sm c2: NESSA's Monster Summoning from a scroll, MINION OF BANE / GATES IN with nothing before it).
		_announced = PartyMember.is_scroll(item)
		_spell_cell = _combatants[_combat.active].cell
		_finish_cast()
		return
	if item != null and PartyMember.is_scroll(item):
		# A scroll's spell is cast from its page (GAME.OVR 0x22AC4 -> 0x239D6 "Spells on Scroll" -> 0x275B4), not used as
		# an item: no USES AN ITEM, nothing on row 23, CAST goes straight to the aim, and the lines come under the AIM row
		# as a spell's (DOSBox at speed 6, Combat Chat 68: scrr_kob c68scr2, BAKSHI's Magic Missile: AIM:, TARGET, the
		# spark, KOBOLD / TAKES 12 POINTS / OF DAMAGE FROM / MAGIC; ours gave it the wand's USES AN ITEM and
		# ITEM:MAGIC USER SCROLL).
		_announced = true
		_casting = "aim"
		_start_aim("spell")
		return
	if true:
		# CASTS A SPELL before the aim (GAME.OVR 0x27D60 prints it, then 0x2A332 aims; DOSBox, Combat Chat 23:
		# Bakshi's Sleep: the line with rows 23-24 empty for ~0.8 s, then SPELL:SLEEP and AIM:). An item's the same
		# way: USES AN ITEM with ITEM:<name> on row 23, then the aim under ITEM:<name>, kept through the lines
		# (DOSBox at speed 6, Combat Chat 67: wand_kob's Wand of Lightning Bolt, c67wd f456-f458, f478-f508; ours
		# aimed with row 23 empty, then BAKSHI USES WAND and SPELL:LIGHTNING BOLT after TARGET).
		var me: int = _combat.active
		_announced = true
		_announcing = true
		_casting = "announce"
		_cmode = "announce"
		_combat.message.emit(("%s USES AN ITEM" if item != null else "%s CASTS A SPELL") % (_combatants[me].who as PartyMember).name)
		_refresh()
		if paced():
			await SafeWait.frame(self)
			if _draining:
				await messages_shown
		_announcing = false
		if _combat == null or _combat.active != me:
			return
		if self_spell:
			# A spell on the caster: no aim; SPELL:<NAME> on row 23 under its lines (DOSBox, Combat Chat 23: Brother
			# Sean's Mirror Image, CASTS A SPELL, then SPELL:MIRROR IMAGE with IS DUPLICATED, row 24 empty).
			_spell_cell = _combatants[me].cell
			_finish_cast()
			return
	if bool(_fight_menu().get("aim_clears_message", false)) \
			or (item != null and bool(_fight_menu().get("item_aim_clears_message", false))):
		# Pools clears an item's USES AN ITEM before the aim (fight_menu item_aim_clears_message; Talonius' Pools
		# viewchar.pas UseItem, read only; DOSBox, Combat 251: NESSA's Wand of Paralyzation, the aim's panel the target
		# alone, ITEM:WAND kept on row 23).
		# Death Knights: the aim's panel shows the figure aimed at with the message rows cleared (DOSBox, Combat 211:
		# MOONSHINE's STINKING CLOUD and BOO BEGONE's CURE SERIOUS WOUNDS, lab combat211 n3, q3: no CASTS A SPELL under
		# the panel; Talonius' Pools magic.pas, read only, prints that line before the aim, as Pool).
		_panel_msgs.clear()
		_turn_cleared = true
	_casting = "aim"
	_start_aim("spell")


## Silver Blades' refusal of the caster as its own pick (game.json aim_refuses_self: "spells", and "weighted" for every
## area-5 spell); Pool and Curse take it.
func _refuses_self() -> bool:
	var r = GameData.game().get("aim_refuses_self", null)
	if not (r is Dictionary):
		return false
	return float(_spell_id) in (r.get("spells", []) as Array) or (_pick_budget >= 0 and bool(r.get("weighted", false)))


## TARGET while aiming a spell: an area spell goes off at the square; others pick figures
## (as many as the spell takes) and go off when the last is picked.
func _spell_target() -> void:
	var me: int = _combat.active
	var why := _spell_why()
	if why != "":
		_say(why)
		return
	# The figure aimed at becomes the caster's target (GAME.OVR 0x14611's own-hand branch: 0x15D53's pick written
	# to the combat block's +0xA), the one its next QUICK turn keeps (Combat Chat 34: the spell lab's hand-cast
	# Sleep replayed in ours; BAKSHI's QUICK kept the sleeping kobold he had aimed at, d6 for who to hit among
	# the six beside him, where ours picked a new target with d19).
	_combatants[me].target = _combat.occupant(_aim_cell)
	if _combat.magic.aim_kind(_spell_id) == "area":
		_finish_cast(true)
		return
	var who := _combat.occupant(_aim_cell)
	if who < 0:
		who = _combat.body_at(_aim_cell)     # a spell aimed at a body takes the fallen member
	if who < 0:
		_say("NO TARGET THERE")
	elif who == me and _refuses_self():
		# Silver Blades: the caster can't pick itself for spells 23, 49, 94 or any area-5 spell (game.json
		# aim_refuses_self; Talonius' Silver Blades cbtacts.pas SelectCombatTargets, read only): the note on row 24, no
		# pick spent, the aim again, as ALREADY BEEN TARGETED (PrintBottomLine's pause). DOSBox (Combat Chat 183, save J's
		# commander fight, NESSA's MANUAL aim on herself, TARGET): HOLD MONSTERS, c183hm.log 105.15 and 116.63; CHARM
		# MONSTERS (81, poked), c183sccm.log 93.77 and 97.64: CANNOT TARGET YOURSELF, then AIM:NEXT PREV ... again.
		_say("CANNOT TARGET YOURSELF", _restart_pick_aim, message_hold() if paced() else -1.0)
	elif who in _spell_picks:
		# A figure picked again costs no pick (GAME.OVR 0x14B79, "Already been targeted"); the aim starts over.
		# The note first, over the picked figure's panel and box, then the aim again (0x14B8E's row-24 note and its
		# Delay, the game speed's (1.2 s at 6), come before the next pass of the pick loop; DOSBox hpk1 at speed 6,
		# c66hp f410-f413).
		_say("ALREADY BEEN TARGETED", _restart_pick_aim, message_hold() if paced() else -1.0)
	else:
		_spell_picks.append(who)
		_picks_left -= 1
		if _pick_budget >= 0:
			# Area code 5: the picking ends by itself once two or more are picked and their weights pass the budget
			# (Combat Chat 77, DOSBox: Charm Monsters on an HD-4 patron then an HD-1 ended at the second pick).
			_pick_vote += _combat.magic.pick_weight(who, _spell_id)
			if _spell_picks.size() > 1 and _pick_vote > _pick_budget:
				_finish_cast(true)
			else:
				_restart_pick_aim()
		elif _picks_left <= 0:
			_finish_cast(true)
		else:
			_restart_pick_aim()


## The next pick of a spell with several (GAME.OVR 0x14AD1 calls the aim 0x14611 -> 0x15D53 once a pick): the aim
## starts again on the first of the list, the caster (Combat Chat 34, the spell lab's Hold Person by hand on the
## Slums orcs: after each TARGET the panel showed BAKSHI again, NEXT the same orc; ours walked on from the pick).
func _restart_pick_aim() -> void:
	if _aim_list.is_empty():
		return
	_aim_index = 0
	_cmode = "aim"      # back to AIM:, not MANUAL (Player 48's p45i5 log: after a MANUAL pick's TARGET the original's
	_show_aim()         # next pick opened on AIM:NEXT PREV MANUAL TARGET CENTER EXIT; Combat Chat 52)


## YES at ABORT SPELL? (GAME.OVR 0x27F19): "SPELL ABORTED", the spell is forgotten as if
## cast (0xBA:0x148B; not for an item's), and the turn ends (lab, Combat Chat 4: Brother Sean
## aborted Slow Poison twice; both were gone, and the next figure acted).
func _abort_spell() -> void:
	var me: int = _combat.active
	_casting = ""
	_aiming = false
	_cmode = "menu"
	_selected = me
	if _use_item == null:
		(_combatants[me].who as PartyMember).forget(_spell_id)
	elif bool(GameData.game().get("item_use", {}).get("abort_spends", false)):
		# Pools (game.json item_use abort_spends; Talonius' Pools viewchar.pas UseItem, read only: after CastSpell a
		# fight's EndActions makes the use done, aborted or not): the item's use is spent. DOSBox, Combat 252: RAIZEL's
		# BURNING HANDS from a MAGE SCROLL 3 SPELLS, ABORT SPELL? YES: the scroll's byte 62 cleared, word 1 102 -> 101.
		CharacterSheet.spend_use(_combatants[me].who as PartyMember, _use_item, _spell_id)
	_use_item = null
	_combat.magic.item_in_use = false
	_spell_resolving = false
	_announced = false
	_spell_picks.clear()
	_on_message("SPELL ABORTED")
	_combat.done()
	_refresh()
	_advance()


## Row 23 under a spell's or an item's aim and lines: SPELL:<spell> or ITEM:<the item's name>.
func _flame_row23() -> String:
	return "SPELL:" + _combat.magic.table.name_of(int(GameData.game().get("fire_shield_id", -1)))


func _row23_label() -> String:
	if _use_item != null and PartyMember.is_scroll(_use_item):
		return ""     # a scroll's spell (c68scr2: row 23 empty through the aim and the lines)
	if _use_item != null:
		return "ITEM:" + _use_item.name.to_upper()
	return "SPELL:" + _combat.magic.table.name_of(_spell_id)


## The last pick's panel kept through the cast's lines (see _finish_cast), with no box drawn and its status line as
## it was at TARGET (the original doesn't redraw it: no "(HELPLESS)" under a kobold just held, hpk15).
var _kept_team := 0     # the kept panel's side (its name's colour)
var _panel_kept := false
var _kept_state := ""
var _kept_hp := 0
## A hand step's cloud lines (P237): the movement before the step for row 24's label (-1: none) and the AC the panel had.
var _step_label := -1
var _step_ac := 0


## A member's own step into a Stinking Cloud: STARTS TO COUGH or CHOKES AND GAGS FROM NAUSEA shows under his panel as it
## was before the step (no "(HELPLESS)", the old AC) and row 24 keeps MOVE LEFT as it was before the step; then the
## panel is drawn again (the cough's AC) and the MOVE loop goes on, or the turn ends (Talonius' Pool v1.3 combat.pas
## MoveMenu: the label is printed at the loop's top, ConsiderStinkingCloud's line comes before the cough handler's
## redraw; read only. DOSBox, Combat 205, main's sg042 with ELWEN's cloud: q03 LIRA AC -2 / STARTS TO COUGH / MOVE
## LEFT = 6, q05 AC 6 / MOVE LEFT = 5; r03 CHOKES AND GAGS FROM NAUSEA / MOVE LEFT = 6, r04 DORN's menu). Ours drew
## the new count, LIRA's menu and "(HELPLESS)" under the line.
func _hold_step_lines(me: int, moves_before: int, state_before: String, ac_before: int) -> void:
	_step_label = moves_before
	_step_ac = ac_before
	_kept_state = state_before
	_kept_hp = (_combatants[me].who as PartyMember).hp
	_kept_team = int(_combatants[me].team)
	_panel_kept = true
	_refresh()
	await messages_shown
	_step_label = -1
	if _selected == me:
		_panel_kept = false
		_panel_msgs.clear()
	_refresh()


## The panel's status line for combatant `e` (START.EXE 0x16A0, see _draw_original).
func _panel_state(e: Dictionary, gave_up: bool) -> String:
	var m: PartyMember = e.who
	if gave_up:
		return ""
	if e.get("down", false):
		return PANEL_STATUS[clampi(m.status, 0, PANEL_STATUS.size() - 1)]
	if CombatSpells.held(m):
		return "(HELPLESS)"
	if GameData.game().get("panel_casting", false) and not (e.get("pending", {}) as Dictionary).is_empty():
		# Silver Blades: a figure with a spell begun (Talonius' Silver Blades charhlp.pas CombatPrintCreatureInfo, read
		# only; DOSBox, Combat 174, main 263's save J: BC NECROMANCER's panel "(CASTING)" under 5 DARTS as it CASTS A
		# SPELL, lab combat174/sb/c1.log 6.62-7.92).
		return "(CASTING)"
	return ""


func _finish_cast(by_target := false) -> void:
	var me: int = _combat.active
	var announced := _announced
	_announced = false
	_aim_rows_kept = announced and paced() and _cmode in ["aim", "manual", "announce"]
	_kept_row23 = _row23_label()
	if _aim_rows_kept:
		_kept_prompt = {"aim": "AIM:", "manual": "(USE CURSOR KEYS)"}.get(_cmode, "")
		_kept_items = _bottom_menu() if _kept_prompt != "" else []
		_kept_lit = _lit(_kept_items) if _kept_prompt != "" else 0
	var aimed_at := _selected if _cmode == "aim" else -1
	_casting = ""
	_aiming = false
	_cmode = "menu"
	_selected = me
	if by_target and paced() and _spell_picks.is_empty() and aimed_at >= 0:
		# A spell aimed with NEXT and TARGET keeps the aimed figure's panel, with no box, through its flight and lines
		# (the original's aim loop returns without redrawing the panel; DOSBox, Combat Chat 65: sl_kob1 at speed 6,
		# BAKSHI's Sleep on a kobold: KOBOLD HITPOINTS 3 from TARGET through the bolt and the four FALLS ASLEEP).
		_selected = aimed_at
		_kept_state = _panel_state(_combatants[_selected], false)
		_kept_hp = (_combatants[_selected].who as PartyMember).hp
		_kept_team = int(_combatants[_selected].team)
		_panel_kept = true
	elif by_target and paced() and not _spell_picks.is_empty():
		# The aim ends on the last figure picked and the panel stays on it, with no box, through the spell's
		# lines (P108's film, Combat Chat 50: DOSBox hpk15, Hold Person on three kobolds: KOBOLD HITPOINTS 3
		# from the third TARGET to the last line; after EXIT the aim has gone back to the caster, hp_orc1).
		_selected = int(_spell_picks[_spell_picks.size() - 1])
		_kept_state = _panel_state(_combatants[_selected], false)
		_kept_hp = (_combatants[_selected].who as PartyMember).hp
		_kept_team = int(_combatants[_selected].team)
		_panel_kept = true
	elif paced() and (not _spell_picks.is_empty() or (_use_item == null and _combat.magic.aim_kind(_spell_id) == "self")):
		# (A spell on the caster, no aim, the same: DOSBox prk1 at speed 6, Combat Chat 66: BAKSHI IS PRAYING with
		# the sparkle on him and no box; ours boxed him.)
		# Picks ended with EXIT: the aim has gone back to the caster, whose panel stays, with no box, through the
		# spark and the lines (DOSBox hpk1 at speed 6, Combat Chat 66: c66hp f427-f465, BAKSHI's panel, no box,
		# KOBOLD IS HELD; ours boxed him).
		_kept_state = _panel_state(_combatants[me], false)
		_kept_hp = (_combatants[me].who as PartyMember).hp
		_kept_team = int(_combatants[me].team)
		_panel_kept = true
	if _spell_resolving:
		_combatants[me].resolving = true
	_cast_announced = announced
	# The figures the spell puts down stay drawn until their own line (DOSBox, Combat Chat 65: fb_kob1, every kobold
	# standing through the spark and each one's burst until its GOES DOWN; ours dropped them all at TARGET).
	var up_before := _standing()
	_combat.magic.cast(me, _spell_id, _spell_cell, _spell_picks, _use_item, announced)
	_note_falls(up_before)
	_cast_announced = false
	_combatants[me].resolving = false
	_spell_resolving = false
	_use_item = null
	_refresh()
	if _combatants[me].has("blast_wait"):
		# Silver Blades' Delayed Blast Fireball: the delay asked after the cast's lines (_blast_answer ends the turn).
		if _draining:
			await messages_shown
		if _combat != null and _combat.active == me:
			_ask_blast()
			return
	if _combatants[me].has("flame_wait"):
		# Curse's Fire Shield going off: FLAME TYPE: HOT COLD after the cast's lines (_flame_answer ends the turn).
		if _draining:
			await messages_shown
		if _combat != null and _combat.active == me:
			_flame_panel()
			_asking_flame = true
			_pick = 0
			_refresh()
			return
	_advance()


## Curse's FLAME TYPE (and its ABORT SPELL?): the caster's plain panel and no box on the field (DOSBox, Combat Chat
## 119: 6.64's spiders, NESSA's delayed Fire Shield, combat119/fs frames 11, 12 and 13 all show NESSA's name, hit
## points, AC and darts only and no figure boxed; ours, paced, boxed her: Combat Chat 122's fsf_old/08_Q.png and
## 09_Q.png). The lines are cleared too for the unpaced lab runs, which showed the CASTS A SPELL line.
func _flame_panel() -> void:
	_panel_msgs.clear()
	_row24_msg = ""


var _use_item: GameItem = null


# --- Drawing ----------------------------------------------------------------------------

func _centre_on_selected() -> void:
	if _combatants.is_empty():
		return
	var c: Vector2i = _combatants[_selected].cell
	_view = c - Vector2i(3, 3)


## SHOW SPELL AREA (QoL 4, Jeremy's Q23, 2026-11-17: the 50% dither in the spell's colour): while an
## area spell is aimed, every other game pixel of a caught square's grey floor takes the spell's colour;
## figures, walls and the aim box are drawn as before. The original shows the aim box only. The colours
## are to be judged on testers' feedback: this table is all there is to change (EGA colours; a spell
## not named here takes AREA_OTHER).
const AREA_COLOURS := {
	"FIREBALL": Color8(255, 85, 85), "BURNING HANDS": Color8(255, 85, 85),
	"SLEEP": Color8(0, 0, 170), "HOLD PERSON": Color8(0, 0, 170),
	"STINKING CLOUD": Color8(0, 170, 0),
}
const AREA_OTHER := Color8(170, 0, 170)
const AREA_FLOOR := Color8(85, 85, 85)
const SHOW_AREA_KEY := "show_spell_area"


static func show_area_on() -> bool:
	var cf := ConfigFile.new()
	if cf.load(GameData.SETTINGS_PATH) != OK:
		return true
	return bool(GameData.setting(cf, SHOW_AREA_KEY, true))


static func save_show_area(on: bool) -> void:
	var cf := ConfigFile.new()
	cf.load(GameData.SETTINGS_PATH)
	GameData.set_setting(cf, SHOW_AREA_KEY, on)
	cf.save(GameData.SETTINGS_PATH)


static func area_colour(spell_name: String) -> Color:
	return AREA_COLOURS.get(spell_name.strip_edges().to_upper(), AREA_OTHER)


## The caught square's floor dithered: game pixels on a checkerboard, the grey ones only.
static func dither_floor(img: Image, at: Vector2i, colour: Color) -> void:
	# Only inside the image (Combat Chat 42, after main chat 93's _bevel crash: release builds don't check
	# get_pixel / set_pixel bounds).
	if at.x < 0 or at.y < 0 or at.x + CELL > img.get_width() or at.y + CELL > img.get_height():
		return
	for y in CELL:
		for x in CELL:
			if (x + y) & 1 == 0 and img.get_pixel(at.x + x, at.y + y) == AREA_FLOOR:
				img.set_pixel(at.x + x, at.y + y, colour)


var _show_area := true


func _refresh() -> void:
	var size := VIEW_CELLS * CELL
	var img := Image.create_empty(size, size, false, Image.FORMAT_RGBA8)
	img.fill(Color8(85, 85, 85))
	var unseen := {}     # a cloud laid but not yet shown (Combat.cloud_shows): its old ground
	if _combat != null and not _combat.cloud_shows.is_empty():
		if paced():
			for cs in _combat.cloud_shows:
				for k in (cs.cells as Array).size():
					unseen[cs.cells[k]] = int(cs.under[k])
		else:
			_combat.cloud_shows.clear()
	for r in VIEW_CELLS:
		for c in VIEW_CELLS:
			var t := _field.tile(_view.x + c, _view.y + r)
			t = unseen.get(Vector2i(_view.x + c, _view.y + r), t)
			var ti := _art.tile(t)
			if ti:
				img.blit_rect(ti, Rect2i(0, 0, CELL, CELL), Vector2i(c * CELL, r * CELL))
	# P40: a fallen party member lies on its square: the original (GAME.OVR 0x3169B) puts it
	# in the fallen list with the ground it covered and makes that ground 0x1F (RANDCOM's
	# sixth picture, a body in its own colours; not when the ground is 0x1E), takes the figure
	# off the map, and puts the ground back when it gets up (0x3188C). Monsters leave nothing.
	# 0x1F is walkable and see-through (the ground table, DS:0x2744), so only the picture changes.
	# Pools' Blade Barrier (game.json blade_barrier sprite; Combat 248, *seen*: lab combat248 o_bb3 k01, the four rings
	# over the floor; Talonius' Pools gdconsts.pas terrain 27, tile 14, cbtmap.pas DrawTerrainCell, read only): COMSPR's
	# block 14 over the ground, as the corpse's 21.
	# Pools' clouds (game.json cloud_sprites; Combat 249, *seen*: lab combat249 o_r6 c02 and o_r8 k01, NESSA's Cloudkill,
	# nine blue-white puffs over the floor, a figure inside drawn over them; o_t6 k00, her Stinking Cloud, four
	# yellow-green; Talonius' Pools gdconsts.pas terrains 29 and 28, tiles 12 and 13, cbtmap.pas DrawTerrainCell and
	# ResolveTerrain, read only): the ground the cloud covers, then COMSPR's block over it. Ours drew the field's tile
	# 38 / 36 (none in the 25-tile dungeon sets: bare floor; ours u_cl2 k62 now as the original).
	var cloud_cfg: Dictionary = GameData.game().get("cloud_sprites", {})
	if not cloud_cfg.is_empty() and _combat and _combat.magic:
		for kind in [["cloud", _combat.magic.clouds, CombatSpells.CLOUD_GROUND],
				["killcloud", _combat.magic.killclouds, CombatSpells.KILLCLOUD_GROUND]]:
			var puff := _art.sprite(int(cloud_cfg.get(kind[0], -1)))
			if puff == null:
				continue
			for cl in kind[1]:
				for k in (cl.cells as Array).size():
					var cell: Vector2i = cl.cells[k]
					if unseen.has(cell) or _field.tile(cell.x, cell.y) != int(kind[2]):
						continue     # not shown yet, or a later cloud over it
					var at: Vector2i = (cell - _view) * CELL
					if at.x < 0 or at.y < 0 or at.x >= size or at.y >= size:
						continue
					var under := _art.tile(int(cl.under[k]))
					if under:
						img.blit_rect(under, Rect2i(0, 0, CELL, CELL), at)
					img.blend_rect(puff, Rect2i(0, 0, CELL, CELL), at)
	var bb_sprite := int((GameData.game().get("blade_barrier", {}) as Dictionary).get("sprite", -1))
	if bb_sprite >= 0 and _combat and _combat.magic and not _combat.magic.barriers.is_empty():
		var rings := _art.sprite(bb_sprite)
		if rings:
			for b in _combat.magic.barriers:
				for cell in b.cells:
					var at: Vector2i = (cell - _view) * CELL
					if at.x >= 0 and at.y >= 0 and at.x < size and at.y < size:
						img.blend_rect(rings, Rect2i(0, 0, CELL, CELL), at)
	var body := _art.tile(Battlefield.picture("body", 39))
	# Pools of Darkness (game.json arena_pictures body_sprite; Combat 242, *seen*: pdlab RUOLN's giants from main 312's
	# H_p164g_thar_hall_won, lab combat242 r2/k09: HALDOR, dead, lies on his square): the corpse cell (terrain 31, tile
	# 21) draws the ground beneath with COMSPR's block 21 over it (Talonius' Pools cbtmap.pas DrawTerrainCell and
	# combatst.pas's COMSPR n into icon slot n + 13, read only).
	var body_over := int((GameData.game().get("arena_pictures", {}) as Dictionary).get("body_sprite", -1))
	if body_over >= 0:
		body = _art.sprite(body_over)
	# Pools of Darkness (game.json gone_leaves_no_body; Combat 247, *seen*: lab combat247 o_d13 b01_06 and b01_17, ALWYN
	# destroyed by his own Destruction, status 8: his square bare; Talonius' Pools cbtmap.pas CreatureDowned, read only:
	# a GONE figure is taken off the map without the corpse cell or the fallen list). Ours drew his body.
	var no_gone_body := bool(GameData.game().get("gone_leaves_no_body", false))
	for i in _combatants.size():
		var e: Dictionary = _combatants[i]
		if body == null or not e.get("down", false) or e.get("fled", false) or not _party.has(e.who) \
				or (no_gone_body and e.who.status == LevelDrain.STATUS_GONE) or _lingering.has(i) or _skulls.has(i) or _field.tile(e.cell.x, e.cell.y) == CombatSpells.CLOUD_GROUND:
			continue
		var at: Vector2i = (e.cell - _view) * CELL
		if at.x >= 0 and at.y >= 0 and at.x < size and at.y < size:
			if body_over >= 0:
				img.blend_rect(body, Rect2i(0, 0, CELL, CELL), at)
			else:
				img.blit_rect(body, Rect2i(0, 0, CELL, CELL), at)
	# A member down as the fight starts lies on its square in the formation too (main chat 122, DOSBox 7:23: THRENDER,
	# killed by the barrels before the lizard men's fight, drawn at 27,13); not a figure, it takes no square.
	for cell in _down_cells:
		if body == null or _field.tile(cell.x, cell.y) == CombatSpells.CLOUD_GROUND:
			continue
		var at: Vector2i = (cell - _view) * CELL
		if at.x >= 0 and at.y >= 0 and at.x < size and at.y < size:
			if body_over >= 0:
				img.blend_rect(body, Rect2i(0, 0, CELL, CELL), at)
			else:
				img.blit_rect(body, Rect2i(0, 0, CELL, CELL), at)
	# Casting: the aim cursor and (QoL) the cells the spell will cover.
	if _casting == "aim" and not (_asking_abort and bool(_fight_menu().get("abort", {}).get("recentre", false))):
		var cells: Array[Vector2i] = []
		if _show_area and (_combat.magic.aim_kind(_spell_id) == "area" or not CombatSpells.cone_of(_spell_id).is_empty()):
			cells = _combat.magic.preview_cells(_combat.active, _spell_id, _spell_cell)
		var colour := area_colour(_combat.magic.table.name_of(_spell_id))
		for p in cells:
			var at := (p - _view) * CELL
			if at.x >= 0 and at.y >= 0 and at.x < size and at.y < size:
				dither_floor(img, at, colour)
		var cur := (_spell_cell - _view) * CELL
		if cur.x >= 0 and cur.y >= 0 and cur.x < size and cur.y < size:
			for k in CELL:
				for edge in [Vector2i(k, 0), Vector2i(k, CELL - 1), Vector2i(0, k), Vector2i(CELL - 1, k)]:
					if Rect2i(Vector2i.ZERO, img.get_size()).has_point(cur + edge):     # release builds: no bounds check
						img.set_pixelv(cur + edge, Color8(255, 255, 85))
	if _cmode == "manual":
		var mc := (_aim_cell - _view) * CELL
		if mc.x >= 0 and mc.y >= 0 and mc.x < size and mc.y < size:
			_bevel(img, mc)
	# P101 (FALLEN MONSTERS): the dim skulls first, under any figure standing there.
	for i in _combatants.size():
		var e: Dictionary = _combatants[i]
		if not e.get("down", false) or _skulls.has(i) or _lingering.has(i):
			continue
		if e.team == 1 and not e.get("fled", false) and int(e.get("revive_in", 0)) > 0 and fallen_monsters_on():
			var dim := _art.sprite(11)
			if dim != null:
				dim = dim.duplicate() as Image
				var bg := dim.get_pixel(0, 0)      # the sprite's ground: left out, the floor shows
				for y in dim.get_height():
					for x in dim.get_width():
						var px := dim.get_pixel(x, y)
						if px.is_equal_approx(bg):
							dim.set_pixel(x, y, Color(0, 0, 0, 0))
						else:
							dim.set_pixel(x, y, Color(px.r * 0.5, px.g * 0.5, px.b * 0.5, px.a * 0.7))
				for p in _combat.cells(e):
					var at2: Vector2i = (p - _view) * CELL
					if at2.x >= 0 and at2.y >= 0 and at2.x < size and at2.y < size:
						img.blend_rect(dim, Rect2i(Vector2i.ZERO, dim.get_size()), at2)
	# The art faces right; combatants facing a westward direction are drawn mirrored.
	var box_footprint: bool = GameData.game().get("fight_menu", {}).get("box_footprint", false)
	for i in _combatants.size():
		var e: Dictionary = _combatants[i]
		if _skulls.has(i):
			# The skull on every square of the figure (every rebuild's CreatureDowned loops the icon's footprint: Talonius'
			# Pool v1.3, Curse, Silver Blades and Pools cbtmap.pas, read only; DOSBox, Combat 249, lab combat249 o_v5 b08:
			# NESSA's Fireball, the MINION OF BANE, one square wide and two high, a skull on each). Ours drew one.
			var sk := _art.sprite(11)
			if sk != null:
				for p in Combat.cells_at(e.cell, int(e.get("fp", 1))):
					img.blend_rect(sk, Rect2i(Vector2i.ZERO, sk.get_size()), (p - _view) * CELL)
			continue
		if e.get("down", false) and not _lingering.has(i):
			continue
		var icon: Image = e.icon
		var at: Vector2i = (e.cell - _view) * CELL
		if i == _selected and _cmode != "manual" and not (_box_off and e.get("quick", false)) and not _panel_kept and not _bare and not _opening \
				and not (_cmode == "move" and _move_stepped) \
				and not _asking_flame and not _asking_flame_abort and not _asking_blast and not _aim_flying \
				and not (_asking_abort and bool(_fight_menu().get("abort", {}).get("recentre", false))):
			if box_footprint:
				# DisplayMapViewCentered sets the cursor's size to the figure's, and DrawCursorCell draws the cursor on
				# each square of the footprint (Talonius' Pools cbtmap.pas, read only). DOSBox, Combat 226 (combat224
				# f/e210, e220): Kalaman's blue dragons aimed at, four boxes behind each (the top-left's black right
				# edge at x 30-31, the top-right's white left edge at 32-33). Before: one box on the top-left square.
				# Combat.cells_at, not _combat.cells: _load_monsters draws before the fight exists (Combat 230).
				for p in Combat.cells_at(e.cell, int(e.get("fp", 1))):
					_bevel(img, (p - _view) * CELL)
			else:
				_bevel(img, at)
		if i == _posed:
			icon = _attack_icon(e)
		if icon:
			var src := icon
			if _mirrored(e.dir):
				src = icon.duplicate() as Image
				src.flip_x()
			img.blend_rect(src, Rect2i(Vector2i.ZERO, src.get_size()), at)
	if _sparkle >= 0 and _sparkle < _combatants.size():
		# START.EXE 0x2B8B's four frames from the burst's start, ~63 ms each: the picture, it mirrored, the second
		# picture mirrored, the second (DOSBox at speed 6, Combat Chat 67: c67ha f370-f374, BAKSHI's Haste: the cycle
		# X, mirror X, mirror Y, Y; ours alternated the two pictures unmirrored on the clock, 133 ms each).
		var now := Time.get_ticks_msec()
		if _spark_who != _sparkle:
			_spark_who = _sparkle
			_spark_t0 = now
		var phase: int = ((now - _spark_t0) / 63) % 4
		var sp := _art.sprite(_hit_pic[0] if phase < 2 else _hit_pic[1])
		if sp != null and (phase == 1 or phase == 2):
			sp = sp.duplicate() as Image
			sp.flip_x()
		if sp != null:
			img.blend_rect(sp, Rect2i(Vector2i.ZERO, sp.get_size()), (_combatants[_sparkle].cell - _view) * CELL)
	if not _flight.is_empty() and _flight.img != null:
		var fi: Image = _flight.img
		img.blend_rect(fi, Rect2i(Vector2i.ZERO, fi.get_size()), _flight.at)
	_picture.texture = ImageTexture.create_from_image(img)
	_draw_original(img)
	if _combatants.is_empty():
		_info.text = ""
	else:
		var e: Dictionary = _combatants[_selected]
		var m: PartyMember = e.who
		var weapon := m.weapon.name if m.weapon else ""
		_info.text = "%s\n\nHITPOINTS %d\n\nAC %d\n\n%s" % [m.name, m.hp, m.ac, weapon]
		if _combat != null:
			_info.text += "\n\nMOVES %d  ATTACKS %d\n\n%s" % [e.moves / 2, e.attacks, "\n".join(_messages)]
	if _combat != null:
		if _result != 0:
			_prompt.text = ["", "THE PARTY WINS.", "THE PARTY HAS FALLEN.", "THE PARTY HAS FLED."][_result] + "   Esc or Enter: leave"
		elif _casting == "choose":
			var names := PackedStringArray()
			for k in _spell_list.size():
				var label := _use_items[k].name if k < _use_items.size() else _combat.magic.table.name_of(_spell_list[k])
				names.append(("[%s]" if k == _spell_index else "%s") % label)
			_prompt.text = "CAST: %s\n↑/↓ choose   Enter cast   Esc back" % "  ".join(names)
		elif _casting == "aim":
			var why := _combat.magic.why_not(_combat.active, _spell_id, _spell_cell)
			var kind := _combat.magic.aim_kind(_spell_id)
			_prompt.text = "%s: %s   Arrows: aim   Tab: next figure   %s%sEsc: abort" % [
				_combat.magic.table.name_of(_spell_id), why if why != "" else "RANGE %d" % _combat.magic.spell_range(_combat.active, _spell_id),
				"Enter: cast   " if why == "" else "",
				(("D: done (%d picked)   " % _spell_picks.size()) if _pick_budget >= 0 else ("D: done (%d of %d picked)   " % [_spell_picks.size(), _combat.magic.max_picks(_spell_id)])) if kind == "pick" else ""]
		elif _aiming:
			var j: int = _aim_list[_aim_index]
			var why := _aim_why(j)
			_prompt.text = "AIM: RANGE = %d   %s   ←/→ next/prev   %sEsc: back" % [
				_combat.range_of(_combatants[_combat.active], _combatants[j]),
				why if why != "" else "", "Enter: target   " if why == "" else ""]
		else:
			_prompt.text = ("ROUND %d   Arrows / Home PgUp End PgDn: move or attack   Space: done   "
				+ "A: aim   C: cast   G: guard   B: bandage   Q: quick   Esc: leave") % _combat.round_no
		return
	var summary := PackedStringArray()
	var text := ""
	if not _encounters.is_empty():
		var e: Dictionary = _encounters[_enc_index]
		text = e.text
		for row in e.monsters:
			var n := "?"
			for i in _monsters.size():
				if _pictures[i] == row[2]:
					n = _monsters[i].name
					break
			summary.append("%s x%d" % [n, row[1]])
	_prompt.text = ("Battle %d of %d: %s   (%d square(s) away)\n%s\n"
		+ "Arrows: move view   Tab: next combatant   PgUp/PgDn: battle   +/-: distance   F: fight   Esc: leave") % [
		_enc_index + 1, _encounters.size(), ", ".join(summary), _distance, text]


func _unhandled_input(event: InputEvent) -> void:
	if not visible or not event.is_pressed():
		return
	var key := (event as InputEventKey).keycode if event is InputEventKey else KEY_NONE
	if _sheet != null and _sheet.visible:
		return
	if not _lead_page.is_empty():
		get_viewport().set_input_as_handled()
		if event.is_action("ui_accept") or key in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE] or event is InputEventMouseButton:
			_lead_key.emit()
		return
	if _bare:
		# A READY's damage on the fight's screen: no key is read; one typed waits for the item list (the get-key's drain).
		get_viewport().set_input_as_handled()
		if event is InputEventKey and not (event as InputEventKey).echo:
			_sheet.hold_key(event as InputEventKey)
		return
	if _combat != null and _result == 0 and event is InputEventKey and not _player_waits():
		# No key is read while a computer-run turn, a fight line or a note runs (their waits are START.EXE
		# 0x709:0xDBE's plain Delay): a key typed then waits in the BIOS buffer for the next read, a computer turn's
		# poll (GAME.OVR 0xBB81: Combat.poll_keys) or a player's menu, which takes all those waiting as one (the
		# get-key's drain, START.EXE 0x899:0x59) (Combat Chat 59; ours took Space and Alt-M at once and dropped the
		# rest).
		get_viewport().set_input_as_handled()
		_combat.typed.add(event as InputEventKey)
		return
	if event is InputEventKey:
		# Alt-M and Alt-Q only at the main menu (combat.pas CombatMenu keeps Alt-Q / R / X / M among extended keys);
		# DONE's, SPEED's and AIM's menus drop extended keys, the aim cursor and MOVE take only their own (main chat
		# 162, DOSBox at check 84's goblins: Alt-Q at DONE and Alt-M at AIM: did nothing; ours took QUIT and MANUAL).
		var keep: Array = [] if _cmode in ["done", "speed", "aim", "manual", "move"] else [KEY_M, KEY_Q]
		var dk := KeyBurst.menu_key(event as InputEventKey, keep)
		if dk == null:
			get_viewport().set_input_as_handled()
			return     # Ctrl / Alt and a letter: no menu letter (KeyBurst.menu_key; main chat 129, DOSBox)
		event = dk
		key = dk.keycode
	if _flash != "":
		# A key ends the message at once.
		_flash_timer.stop()
		_flash_timer.timeout.emit()
		get_viewport().set_input_as_handled()
		return
	if not _drain_notes.is_empty():
		# QoL DRAIN REMINDER: any key takes the next note; after the last, the fight's end goes on.
		get_viewport().set_input_as_handled()
		_drain_notes.pop_front()
		_refresh()
		if _drain_notes.is_empty():
			_after_result()
		return
	if _asking_flee:
		var yn := _yes_no(event, key)
		if yn >= 0:
			get_viewport().set_input_as_handled()
			_asking_flee = false
			if yn == 0:
				_refresh()       # NO: back to the MOVE loop (0xA44D)
				return
			var me: int = _combat.active
			var up_before := _standing()
			var away := _combat.player_flees(me)
			_note_falls(up_before)
			_move_start = {}
			_cmode = "menu"
			if away:
				_after_player_action("fled")
			else:
				# "ESCAPE IS BLOCKED" on row 24 for the message pause, then the turn is over (Combat.player_flees).
				_say("ESCAPE IS BLOCKED", func() -> void: _after_player_action("escape blocked"))
		return
	if _asking_ally:
		var yn := _yes_no(event, key)
		if yn >= 0:
			get_viewport().set_input_as_handled()
			if yn == 0:
				_asking_ally = false
				_ally_from_move = false
				_refresh()
				return
			var me: int = _combat.active
			for c in _combatants:
				var w: PartyMember = c.who
				if c.team == _combatants[me].team and (c.get("quick", false) or c.get("led", false)) \
						and (w.npc >= 128 or w.script_team == 0x80) and w.morale > 0x7F:
					c.team = 1 - int(c.team)
					if c.get("led", false):
						c.led = false      # SETTINGS: CONTROL NPCS: turned on the party, the computer's again
						c.quick = true
			ally_attacked.emit()
			_asking_ally = false
			if _ally_from_move:
				_ally_from_move = false
				var shown_before := _message_count
				var weapon_before: GameItem = (_combatants[me].who as PartyMember).weapon
				var up_before := _standing()
				if not _combat.sweep(me, _ally_target):
					_combat.attack(me, _ally_target)    # 0xA5BD: the sweep first, else the blow (0x1407F)
				_note_falls(up_before)
				if paced():
					_after_blow(me, shown_before, weapon_before)
				if _combatants[me].moves < 2:
					_combatants[me].moves = 0
				_after_player_action("attacked")
				return
			_attack_aimed(_ally_target)
		return
	if _announcing:
		get_viewport().set_input_as_handled()
		return
	if _asking_blast:
		# InputNumberMax: digits (past 50, 50), Backspace, Enter the number, Esc 0 (Talonius' Silver Blades money.pas,
		# read only).
		get_viewport().set_input_as_handled()
		if key >= KEY_0 and key <= KEY_9:
			_blast_typed = TreasureScreen.amount_digit(_blast_typed, char(key), _blast_most())
		elif key >= KEY_KP_0 and key <= KEY_KP_9:
			_blast_typed = TreasureScreen.amount_digit(_blast_typed, str(key - KEY_KP_0), _blast_most())
		elif key == KEY_BACKSPACE:
			_blast_typed = _blast_typed.left(-1)
		elif key in [KEY_ENTER, KEY_KP_ENTER, KEY_ESCAPE]:
			_asking_blast = false
			_blast_answer(0 if key == KEY_ESCAPE else _blast_typed.to_int())
			return
		_refresh()
		return
	if _asking_flame:
		get_viewport().set_input_as_handled()
		var w := _menu_choice(event, key, ["HOT", "COLD"])
		if w != "":
			_asking_flame = false
			_flame_answer(w == "HOT")
		elif key == KEY_ESCAPE:
			_asking_flame = false        # any other answer: ABORT SPELL? (SpellFireShield's loop)
			_asking_flame_abort = true
			_pick = 0
			_refresh()
		return
	if _asking_flame_abort:
		get_viewport().set_input_as_handled()
		var yn := _yes_no(event, key)
		if yn == 0:
			_asking_flame_abort = false
			_asking_flame = true         # NO: FLAME TYPE again
			_pick = 0
			_refresh()
		elif yn == 1:
			_asking_flame_abort = false
			_flame_answer(false, true)   # YES: the spell is gone, nothing more
		return
	if _asking_abort:
		get_viewport().set_input_as_handled()
		var yn := _yes_no(event, key)
		if yn == 0:     # Esc asks again (0x27F10 -> 0x2D9A0: Y or N only)
			_asking_abort = false
			_refresh()
		elif yn == 1:
			_asking_abort = false
			_abort_spell()
		return
	if _aiming:
		_aim_input(event, key)
		get_viewport().set_input_as_handled()
		return
	if _asking_continue:
		var yn := _yes_no(event, key)
		if yn >= 0:
			_asking_continue = false   # Y or N only (0x2D9A0)
			_combat.continue_battle(yn == 1)
			_advance()
		get_viewport().set_input_as_handled()
		return
	if (_event_fight or _cmode == "move") and _result == 0 and _combat != null:
		_fight_input(event, key)     # (a test fight's Esc leaves it, but not from inside MOVE)
		return
	if event.is_action("ui_cancel") or (_result != 0 and event.is_action("ui_accept")):
		_leave()
	elif _combat != null:
		_fight_input(event, key)
		return
	elif key == KEY_F:
		_start_fight()
		_advance()
	elif event.is_action("ui_left"):
		_view.x -= 1
	elif event.is_action("ui_right"):
		_view.x += 1
	elif event.is_action("ui_up"):
		_view.y -= 1
	elif event.is_action("ui_down"):
		_view.y += 1
	elif key == KEY_TAB:
		if not _combatants.is_empty():
			_selected = (_selected + 1) % _combatants.size()
			_centre_on_selected()
	elif key == KEY_PAGEDOWN or key == KEY_PAGEUP:
		if not _encounters.is_empty():
			var step := 1 if key == KEY_PAGEDOWN else -1
			_enc_index = (_enc_index + step + _encounters.size()) % _encounters.size()
			_load_monsters()
	elif key == KEY_EQUAL or key == KEY_KP_ADD:
		_distance = mini(_distance + 1, 2)
		_load_monsters()
	elif key == KEY_MINUS or key == KEY_KP_SUBTRACT:
		_distance = maxi(_distance - 1, 0)
		_load_monsters()
	else:
		return
	get_viewport().set_input_as_handled()
	_refresh()


func _leave() -> void:
	_ai_timer.stop()
	var was_event := _event_fight
	var result := _result
	_last_dropped = _combat.dropped if _combat != null else ([] as Array[GameItem])
	_last_paid = _combat.paid if _combat != null else []
	_last_rounds = _combat.round_no if _combat != null else 0
	_combat = null
	_event_fight = false
	anti_magic = false
	CharacterSheet.anti_magic = false    # outside fights main sets it (the shell's USE, 0x21FD6)
	visible = false
	if was_event:
		finished.emit(result)
	else:
		closed.emit()


## Mouse step 2b (C11-1): a click on the battlefield's square `p` (pixels in the 7 x 7 window) as
## the keys would do it. At the menu or in MOVE, a square next to the figure whose turn it is steps
## there (MOVE first at the menu, when the figure can still move). In AIM a click aims there
## (MANUAL's cursor, moved square by square as the keys move it); a click on the square already
## aimed at is TARGET, when TARGET is offered.
const _DIR_KEYS := [KEY_UP, KEY_PAGEUP, KEY_RIGHT, KEY_PAGEDOWN, KEY_DOWN, KEY_END, KEY_LEFT, KEY_HOME]


func _field_click(p: Vector2i, _double: bool) -> void:
	if _combat == null or _combat.active < 0 or _result != 0 or _combatants[_combat.active].get("quick", false) \
			or _flash != "" or _asking_ally or _asking_flee or _asking_abort or _asking_flame or _asking_flame_abort or _asking_blast or _casting != "":
		return
	var cell := _view + Vector2i(p.x / CELL, p.y / CELL)
	var me: Dictionary = _combatants[_combat.active]
	if _cmode == "menu" or _cmode == "move":
		var d: Vector2i = cell - me.cell
		if d == Vector2i.ZERO or absi(d.x) > 1 or absi(d.y) > 1:
			return
		var dir := [Vector2i(0, -1), Vector2i(1, -1), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1),
			Vector2i(-1, 1), Vector2i(-1, 0), Vector2i(-1, -1)].find(d)
		if _cmode == "menu":
			if me.moves < 2 or not "MOVE" in _bottom_menu():
				return
			MouseInput.press(KEY_M)
		MouseInput.press(_DIR_KEYS[dir])
	elif _cmode == "aim" or _cmode == "manual":
		if cell == _aim_cell:
			if "TARGET" in _bottom_menu():
				MouseInput.press(KEY_T)
			return
		if _cmode == "aim":
			MouseInput.press(KEY_M)
		var at := _aim_cell
		while at != cell:
			var step := Vector2i(signi(cell.x - at.x), signi(cell.y - at.y))
			at += step
			MouseInput.press(_DIR_KEYS[[Vector2i(0, -1), Vector2i(1, -1), Vector2i(1, 0), Vector2i(1, 1),
				Vector2i(0, 1), Vector2i(-1, 1), Vector2i(-1, 0), Vector2i(-1, -1)].find(step)])


## The top row's digits step as the keypad's: GAME.OVR's MOVE loop (0xA236) reads its keys through the menu routine
## 0x2CC8C with the extended flag (0xA2CA), whose 0x2CF60 turns the digit's ASCII, the same from either row, into the
## keypad's key (main chat 157).
const _STEP_KEYS := {KEY_UP: 0, KEY_KP_8: 0, KEY_8: 0, KEY_PAGEUP: 1, KEY_KP_9: 1, KEY_9: 1, KEY_RIGHT: 2, KEY_KP_6: 2,
	KEY_6: 2, KEY_PAGEDOWN: 3, KEY_KP_3: 3, KEY_3: 3, KEY_DOWN: 4, KEY_KP_2: 4, KEY_2: 4, KEY_END: 5, KEY_KP_1: 5,
	KEY_1: 5, KEY_LEFT: 6, KEY_KP_4: 6, KEY_4: 6, KEY_HOME: 7, KEY_KP_7: 7, KEY_7: 7}


func _fight_input(event: InputEvent, key: Key) -> void:
	get_viewport().set_input_as_handled()
	if _draining or _result != 0 or _combat.active < 0 or _combatants[_combat.active].get("quick", false):
		return
	if _cmode == "move":
		if event.is_action("ui_cancel") or (event.is_action("ui_accept") and key != KEY_SPACE):
			# Space does nothing in MOVE (the loop 0xA236 ends on Esc and Enter only; main chat 162, DOSBox).
			# Leaving MOVE (GAME.OVR 0xA2D2, Combat Chat 4; lab: Brother Sean stepped SE, then Esc
			# put him back): Esc undoes the walk, the figure back on the square where MOVE began
			# with its movement and facing as they were; Enter keeps it.
			var mc: Dictionary = _combatants[_combat.active]
			if event.is_action("ui_cancel") and not _move_start.is_empty() \
					and (mc.cell == _move_start.cell or _combat.fits(_combat.active, _move_start.cell)[0]):
				mc.cell = _move_start.cell
				mc.moves = _move_start.moves
				mc.dir = _move_start.dir
			_move_start = {}
			_cmode = "menu"
			if mc.moves < 2:     # leaving the MOVE loop (0xA51D)
				mc.moves = 0
			_centre_on_selected()
			_refresh()
		elif _STEP_KEYS.has(key):
			# A step into an enemy is a blow: like AIM's, its target stays up through the message,
			# then the skull (Jeremy's P16 step 5 test: manual melee showed no skull, manual darts did).
			var me: int = _combat.active
			var shown_before := _message_count
			var weapon_before: GameItem = (_combatants[me].who as PartyMember).weapon
			var up_before := _standing()
			var mover: PartyMember = _combatants[me].who
			var cloud_before: bool = mover.has_affect(CombatSpells.EFFECT_COUGH) or mover.has_affect(CombatSpells.EFFECT_HELPLESS)
			var moves_before: int = _combatants[me].moves
			var state_before := _panel_state(_combatants[me], false)
			var ac_before: int = mover.ac - (2 if _combatants[me].get("speed_ac", false) else 0)
			var what := _combat.step(_STEP_KEYS[key])
			if what == "edge":
				_asking_flee = true
				_pick = 1     # the YES / NO question 0x2D9A0 lights NO (0x2D9B9)
				_refresh()
				return
			if what == "ally":
				_asking_ally = true          # Combat Chat 40: ATTACK ALLY: YES NO, from the MOVE loop
				_pick = 1     # the YES / NO question 0x2D9A0 lights NO (0x2D9B9)
				_ally_from_move = true
				_ally_target = _combat.step_ally
				_refresh()
				return
			_note_falls(up_before)
			if what == "moved":
				Speaker.play(Speaker.STEP)    # a square moved (GAME.OVR 0x13071)
				_move_stepped = true
			if paced() and what != "moved":
				_after_blow(me, shown_before, weapon_before)
			# P36: the original's MOVE loop (GAME.OVR 0xA236) runs only while more than one
			# half-move is left, and on leaving it a last half-move is dropped (0xA51D): MOVE
			# ends and the menu comes back without MOVE (lab, Combat Chat 3: VIEW AIM USE QUICK
			# DONE after the step that left 1 of 3). Computer turns don't use this loop.
			if _combatants[me].moves < 2:
				_combatants[me].moves = 0
			if what == "moved" and Combat.stopped(_combatants[me].who):
				# The MOVE loop after a step and the cloud's save (GAME.OVR 0xA4F8-0xA50F): a member now paralysed,
				# asleep, 0x33 or sick from the cloud (START.EXE 0xBA:0xB73; P237) has his turn ended (0xBA:0x2637): no
				# blow either (Combat Chat 67; a computer-run step only loses its movement, Combat.step).
				_combatants[me].moves = 0
				_combatants[me].attacks = 0
			if paced() and what == "moved" and _draining and not cloud_before and _combat.magic \
					and (mover.has_affect(CombatSpells.EFFECT_COUGH) or mover.has_affect(CombatSpells.EFFECT_HELPLESS)):
				_hold_step_lines(me, moves_before, state_before, ac_before)
			_after_player_action(what)
			if _cmode == "move" and _combat.active == _selected and _combatants[_selected].moves <= 0:
				_cmode = "menu"
				_refresh()
		return
	# The original's reference card keys work at the combat menu too (lab, Combat Chat 1, the
	# kobold net trap; GAME.OVR 0x9CAE for Alt-M): Alt-M switches MAGIC ON / OFF, Alt-Q puts the
	# whole party on QUICK and gives the turn back to the order (_alt_quick), Space takes every party member off
	# QUICK (nothing to see at the menu; the turn goes on). Space used to end the turn here.
	if _cmode == "menu" and event is InputEventKey and (event as InputEventKey).alt_pressed:
		if key == KEY_M:
			toggle_magic()
			return
		if key == KEY_Q:
			_alt_quick()
			return
	if _cmode == "menu" and key == KEY_SPACE:
		for c in _combatants:
			var w: PartyMember = c.who
			if c.team == 0 and (not (w.npc >= 128 or w.script_team == 0x80) or c.get("led", false)):
				c.quick = false
				Combat.set_record_quick(w, false)   # GAME.OVR 0x9D16
		return
	var items := _bottom_menu()
	var choice := _menu_choice(event, key, items)
	if choice == "" and _cmode in ["done", "speed"] and event.is_action("ui_cancel"):
		choice = "EXIT"
	if choice == "":
		return
	_pick = items.find(choice)
	if Combat.field_log() and _combat.active >= 0:     # the field log (Combat Chat 42): the menu choice made
		print("CHOICE R%d %s %s %s" % [_combat.round_no, (_combatants[_combat.active].who as PartyMember).name, _cmode, choice])
	if _cmode == "speed":
		# The original's DONE -> SPEED (lab): "GAMESPEED (n) : SLOWER FASTER EXIT", 0 fastest
		# to 9 slowest, the same setting as ALTER's; EXIT goes back to DONE's menu.
		match choice:
			"SLOWER":
				CampScreen.speed = mini(CampScreen.speed + 1, 9)
			"FASTER":
				CampScreen.speed = maxi(CampScreen.speed - 1, 0)
			"EXIT":
				# The highlight stays on EXIT's place (no write but the menu's, 0x2CF4B). Death Knights: back to the member's
				# menu, the turn still on (section 7).
				_cmode = "menu" if _two_rows() else "done"
		_refresh()
		return
	if _two_rows() and _cmode == "menu":
		EclVM.menu_hl = 0      # every command's return shows the menu anew, its first word lit (Pools' ManualControl)
	if _cmode == "done" or (_two_rows() and choice in ["GUARD", "DELAY", "BANDAGE", "SPEED", "END"]):
		match choice:
			"END":
				# Death Knights' END (Pools' EndActions): the turn ends, as Pool's DONE -> QUIT.
				_combat.done()
				_advance()
			"GUARD":
				var shown := _messages.size()
				_muted = true
				_combat.guard(_combat.active, false)
				_muted = false
				# Lab: the original says only GUARDING on the bottom line, nothing on the right.
				_messages = _messages.slice(0, shown)
				_cmode = "menu"
				_say("GUARDING", _advance)
			"DELAY":
				_cmode = "menu"
				if _combat.delay():
					_advance()
				else:
					_refresh()
			"QUIT":
				_combat.done()
				_cmode = "menu"
				_advance()
			"BANDAGE":
				_cmode = "menu"
				if _combat.bandage():
					_refresh()
					_advance()
			"SPEED":
				_cmode = "speed"
				_refresh()
			"AUTO":
				_cmode = "menu"      # as QUICK (the member on the computer; not yet tried in DOSBox)
				_combatants[_combat.active].quick = true
				Combat.set_record_quick(_combatants[_combat.active].who, true)
				_ai_timer.start(0.2)
			"MAGIC:ON", "MAGIC:OFF":
				toggle_magic()
				_refresh()
			"EXIT":
				_cmode = "menu"
				_refresh()
		return
	match choice:
		"MOVE":
			if _combatants[_combat.active].moves < 2:       # the loop doesn't start (0xA23E)
				_combatants[_combat.active].moves = 0
			else:
				_cmode = "move"
				_move_stepped = false
				var mc: Dictionary = _combatants[_combat.active]
				_move_start = {"cell": mc.cell, "moves": mc.moves, "dir": mc.dir}
			_refresh()
		"VIEW":
			_recount_after_sheet = true
			_sheet.open_combat(_party_view(), 0, "view", _pick)
			_sheet.no_use = _no_items_now()
		"AIM":
			_start_aim()
		"USE":
			_start_use()
		"CAST":
			_start_cast()
		"TURN":
			_combat.turn_undead(_combat.active)
			_refresh()
			_advance()
		"YELL":
			_combat.yell(_combat.active)
			_refresh()
			_advance()
		"QUICK":
			_combatants[_combat.active].quick = true
			Combat.set_record_quick(_combatants[_combat.active].who, true)   # kept for the next fight (0xAA38)
			_ai_timer.start(0.2)
		"DONE":
			_cmode = "done"
			_refresh()


## Lab (--keys quickall): the whole party on QUICK, as pressing Q at each member's turn.
func quick_all() -> void:
	if _combat == null:
		return
	# Combat Chat 21: a member already on QUICK has its own chain of steps running (between steps the timer
	# is stopped while a line shows); a second chain made it act twice and skipped the next figure's turn.
	var was_quick: bool = _combat.active >= 0 and _combatants[_combat.active].get("quick", false)
	for c in _combatants:
		if c.team == 0:
			c.quick = true
			Combat.set_record_quick(c.who, true)
	if _combat.active >= 0 and not was_quick and _ai_timer.is_stopped():
		_ai_timer.start(0.2)


## Alt-Q at a member's menu (GAME.OVR 0x9D34): its combat record's +0x108 byte 3 (initiative) = 20, every party member
## on QUICK (0xAA32 each), the 200 ms Delay (0xA40:0x29C), and the menu is left with no turn end (0xBA:0x2637 not
## called): the order is drawn again (every figure's d100, 0x9938) and picks the member first (initiative 20), whose
## turn then runs on QUICK. Ours ran the turn at once, a d100 per figure short (Combat Chat 60, main chat 130's
## check 489: DOSBox at check 84's goblins, Alt-Q at BROTHER SEAN's menu: draws 868-879 the order, 880 his pattern d8).
func _alt_quick() -> void:
	var i: int = _combat.active
	for c in _combatants:
		if c.team == 0:
			c.quick = true
			Combat.set_record_quick(c.who, true)
	_combat.keep_turn(i)
	_refresh()     # a member on QUICK: no menu on row 24
	await SafeWait.secs(self, 0.2)
	if _combat != null and _combat.active == i and _result == 0:
		_advance()


## DONE's MAGIC item (SETTINGS: MAGIC ON DONE): its text shows the setting, the original's Alt-M.
func _magic_item() -> String:
	return "MAGIC:ON" if _combat != null and _combat.magic_on else "MAGIC:OFF"


## Alt-M in a computer turn or at the combat menu (and --keys magic in the lab): the party's
## QUICK members cast spells or not ("MAGIC ON" / "MAGIC OFF" on the bottom line; off at the
## start of each fight, GAME.OVR 0xE457).
func toggle_magic() -> void:
	if _combat == null:
		return
	_combat.magic_on = not _combat.magic_on
	_say("MAGIC ON" if _combat.magic_on else "MAGIC OFF")
