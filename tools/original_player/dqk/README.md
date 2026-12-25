# The Dark Queen of Krynn: the Player's tools (Player 470)

Lab copies run from `~/gbr/player_lab/p470` (paths inside point there; DOSBox on :97, `p470/boot.sh SLOT`).

- `dqedit.py IN OUT [--set OFF=VAL] [--var ADDR=VAL] [--xp "NAME=+N"] [--xpall +N]`: the save editor. A DQK save is one
  plain file `SAVGAM<x>.QSV` (7965 bytes) + `VAULT<x>.DAT`. **XP: 4 bytes LE, 36 bytes before the member's name**
  (records are variable length: find the name). **An area script variable [ADDR] is save byte ADDR - 1.**
  The game gives a 10% prime-requisite bonus (3157 -> 3472): add what the game would give each member.
- `glbecl.py dis ECL.GLB BLOCK`: tools/ecl.py over DQK's HLIB archive (partial decode: see its docstring). Find a
  fight's block by its text (any 6-bit text scan; Caergoth is block 3), read what the event writes on a win.
- `ftest.sh TAG [dqedit args]`: test an edit: slot I = the pre-fight save edited, boot, journal word, walk, grab.
- `jw.py [--dry]`: answers the journal-word box at BEGIN ADVENTURING (heading line in Journal.pdf, word number by
  `fonread.py`, which matches the game's GAME.FON glyphs: tesseract can't read the magenta digits).
- `go.py FACING MOVES`: walk by compass letters, reads x,y (fonread) and any text; stops on a menu change or a wall.

- `qgeo.py BLOCK X0 Y0 [X1 Y1 | sq X,Y ...]` (Player 471): DQK's GEO.GLB (DISK3) read like DKK's GEO: a block is
  width, height, 6 bytes, then four width x height arrays (walls N/E nibbles, walls S/W nibbles, the square's info
  byte (& 63 = its event id), door bits); a route by BFS, the reachable map with event ids, or one square's walls.
  **The area's block is LOAD_AREA_MAP's 2nd number** (the Draconian Caves: `LOAD_AREA_MAP 10, 2` -> block 2, 28 x 28;
  matched against the in-game AREA map and walked).

**A skip by edit (card 17):** read the event in the block (glbecl), set its vars to what a win writes (`--var`), add the
XP (`--xp`, the per-member share the win would give; the fight's XP isn't in the script: estimate it from the
monsters or a won save), test with ftest.sh (the fight must not come; a control without the edit must bring it).

**Caergoth's dragons (block 3, seen):** on-move counts steps in [00A1] while [00A0] = 1; step 3 the omen (8B0C),
step 6 the dragons (8B54, writes [001B] = 99). A win leaves [00A0] 0, [00A1] 6, [001B] 99 (bytes 159, 160, 26);
3157 XP each (3472 with the bonus).

**Names are found case-blind** (Player 471): LUNA's record holds `luna tick ` in lower case. Captain Daenor (NPC) is
not in NAMES: his name at byte 482 is a script variable, not his record.

**The Draconian Caves (block 6; GEO block 2), Player 471:** Crysia's room (loc 4, on-move 8D26) runs while [00A8] = 0;
a win writes [002E] 0, [00BF] 2, [00A8] 1, [00C8] (AD5D), [00E9] 1 (loc 8's Crysia event tests [00E9] = 1). The
skip set [00A8] = 1 and [00E9] = 1 (bytes 167, 232); walking into 8,17 then brought no fight. Event ids on the GEO:
6 = loc 4 (8,17), 7 = loc 5 (5,20; SEARCH on, from 5,19), 12 = loc 8 (5,15), 11 = loc 7 (1,19, from 2,19),
40 = loc 18 (0,19), 43 = the mouth (11,27).

**Naulidis (block 7; GEO 3, 20 wide x 39 tall), Player 475:** GEO headers are height, width (qgeo.py fixed; wmap.py
draws walls/doors/event ids). The party's x, y, facing are save bytes 1024-1026. Locked room = 11-12 x 17-18 (event 1).
Player 476: the city is rows 8-27 in two sections joined by events 60 (15-16,18 S -> 9,19) and 61 (9,19 N -> 16,18);
block 7's on-move ON_GOTO on [009B] at 8639; event 16 = the workshop (17,25), 14/15 = the SW safe hall door (5,17).

**Reading the screen without tesseract (Coach 34):** `dqlook.py [STEP...] [--more N] [--colour]` presses keys
(keys.py steps), grabs, and prints the screen's text in one call; `dqtext.py PNG` is the reader alone. The game draws
GAME.FON's lowercase glyphs (small capitals, rows 0,1,3,4,6,8,9 of 12) on the 8-pixel grid at any y (the menu bar
is at y 189): an exact match, so names, HP, the time, the text box, the bar and the journal-word box come back as
typed. Pictures and the fight map aren't text: Read the PNG for those. Staged for `~/gbr/player_lab/shared/`.

**Items by edit (Coach 35):** `dqitem.py list SAVE [MEMBER] [--raw]` prints each member's items as VIEW ITEMS shows
them (YES/NO readied, the name as shown, the full name when VIEW hides words, the bonus; a scroll's spells), with
the ITEM.DAT id (`~id`: same type and words, other bonus; `-`: none). `dqitem.py give SAVE OUT MEMBER ITEM
[--bonus N] [--known]` adds an item: ITEM is a treasure id as the ECL gives it (1-based: id N = ITEM.DAT record
N-1) or its full name; --bonus N takes the same item's +N record; --known shows its full name (a chest gives it
unidentified: STAFF SLING for a Staff Sling +3; the +3 counts anyway). The vault is copied with it when both are
SAVGAM<x>.QSV. `dqitem.py find TEXT` lists ITEM.DAT ids by name. The layout and what each byte is (and isn't
known) are in the script's docstring. Checked in coach3 (DOSBox :94, 2026-12-23): list = VIEW for all 77 items of
the Player's slot F; a given Staff Sling +3 shows, readies (THAC0 10 -> 6, 2D4+3) and hits in L42's fight; the
White Mage Scroll's spells match SCRIBE. Luminari's chest (ECL 12 A4FD: 49, 252, 254) = MIRROR, RED MAGE SCROLL
(Disintegrate, Mass Invisibility, Meteor Swarm), WHITE MAGE SCROLL (Delayed Blast Fireball, Otto's Irr. Dance,
Power Word Kill).

**The fight tool (Coach 36): `fight.py`** (shared as `~/gbr/player_lab/shared/dqfight.py`; the Gold Box `fight.py`
there is another tool). It reads the running game's memory (DOSBox's RAM through `/proc/PID/mem`: the DOSBox on
`$DISPLAY`, or `DQ_DOSBOX_PID`), so no picture is read to know who stands where, and keys go by keys.py.
- `fight.py list` / `map` / `status [MEMBER]`: every combatant (id, name, square(s), HP, status, AC); the arena as
  letters with each one's squares and range from whoever's turn it is; the party (HP, status, effect ids), in a fight
  and in camp.
- `fight.py aim X,Y | +DX,-DY | "#ID" | NAME`: AIM MANUAL onto that square (a 2x2 worm, a 1x2 otyugh, a 2x1 beetle:
  its square nearest the member), checks the panel and the bar, presses TARGET (no TARGET = exit 5, left open).
  Works from the member's menu, the AIM menu and a spell's aim. `fight.py cast SPELL [TARGET]` picks the row by name.
- `fight.py watch` (and after aim / cast / `do KEY`): every turn (`turn: #id NAME` from memory, one per foe), every
  text (grabs every 0.05 s: an attack's text stays ~0.4 s) and every HP and status change from memory, to the next
  member's turn (0), a delayed spell's aim (0), a prompt (3) or the timeout (4). `--log FILE` appends with the time.
What memory holds is in its docstring (offsets from DQK's PSP). **Checked in coach3 c36 (2026-12-23, L42's fight, two
boots):** list against NEXT's targets and the screen; aim by square, offset, id and name, melee and spells (MAGIC
MISSILE on a beetle and a 2x2 worm, CURE LIGHT WOUNDS on MOONSHINE, FIREBALL on an otyugh: 8 hits logged); status
codes against the screen: 5 DYING (a beetle, then MOONSHINE: GOES DOWN AND IS DYING), 6 DEAD (AXEL: IS KILLED),
4 UNCONSCIOUS (after BANDAGE; and a save with the byte set: VIEW reads STATUS:UNCONSCIOUS). Seen there: **AIM and a
spell's aim open on a target or on the caster (MAGIC MISSILE opened on LUNA herself, TARGET lit)**; FIREBALL, CURE
LIGHT and CURE SERIOUS WOUNDS are delayed (the target is asked on a later turn; BAND lost one to a hit: LOST A SPELL);
a blank panel with no TARGET on a square 4 away from LUNA (a worm): no line of sight, I take it. Not done: the walls
(the terrain grid wasn't found; `map` shows combatants only), effect names (ids only), a fight's end.

**Coach 37 (2026-12-23, the Fight lane's gaps, coach3 c37 in L42's fight):** `fight.py use ITEM [TARGET]` (USE, the
item's row by name, USE, then aim: WAND OF LIGHTNING from MOONSHINE onto an otyugh, the bolt bounced and killed a
beetle; WAND OF PARALYZATION from LUNA); `cast SPELL TARGET` now aims a delayed spell when its caster's aim comes
(BAND's CURE LIGHT WOUNDS: MOONSHINE at range 2 got no TARGET, left open; then `aim SIR`, range 1: healed 10). An ally
is aimed by name or id as a foe is (BOO's CURE LIGHT onto MOONSHINE). `fight.py adj`: each member's foes at range 1
and the BANDAGE line. **BANDAGE** (members' status set to DYING in my RAM): on every member's bar while any member is
DYING; it bandages the first DYING in party order, not the nearest (AXEL 2 away before BOO adjacent), and ends the turn.
`fight.py area`: blast squares by foes caught with no member within dx²+dy² ≤ 10 (the Fight lane's Fireball model,
not checked against the game; no line of sight).
Also Coach 37: effect id 8 = PROTECTION FROM EVIL (BAND's, on SIR: duration 42; `status` names it); the party's
duration-0 / strength-255 entries (95, 147, 150, 200) are standing ones, unnamed. The view's upper-left square is two
words at PSP+0x42EA4 / +0x42EA6 (found by the view moving from 21,10 to 21,9). Walls: a lead only (docstring): a
stride-50 grid of tile ids at PSP+0x42FB0 matches two wall blocks but not the top-left stone nor rows 20+.

**The permanent lab and the walking and camping tools (Coach 38, 2026-12-23; checked in coach3 c38 on :94).** One lab
for every Player run, `~/gbr/player_lab/dq/` (layout and the tools' short names: `lab/README.md`, installed there);
`install.sh` (the Lead, between runs) copies these tools to `~/gbr/player_lab/shared/dqk/` and lays out the lab;
`install.sh --migrate last` copies the last pN lab's saves and notes once.
- `dq/start.sh SLOT` (`dqstart.py`): boots DOSBox on the lab's display (any DOSBox already on it is stopped), loads
  the slot, answers the journal word from the screen text (dqtext reads the box exactly, the game's misspelt
  DIETIES too; no tesseract) and prints `dqwalk.py where`. 10 s from a cold DOSBox to walking; 8 boots, 8 words
  taken (Deities, Initiative, Magic, Other Attributes x2, THAC0 x3, Ability Scores).
- `dqwalk.py where | go X Y | steps MOVES | route X Y | map`: the square and facing from memory (PSP+0x3EDD0: x, y,
  facing 0/2/4/6; the save's 1024-1026 are its copy), the loaded map by matching GEO.GLB's blocks in RAM
  (PSP+0x57C10); routes by BFS on GEO.GLB's walls and doors, avoiding the events of `dqwalk.json` (block 5:
  Player 502's pits, stairs, lairs, teleporters); per step, PRESS RETURN texts pressed through, a menu or a fight
  stops it (exit 3), a wall (4), a move off the route (5). Seen: Naulidis 16,18 -> 5,13 (20 steps, 24 s, texts
  printed), back, and S from 16,18 = MOVED to 9,19 (event 60); Luminari's ARCH menu at 1,6 stopped it.
- `dqcamp.py party | fix | rest | memorize WHO SPELL*N | spells [WHO] | save SLOT NAME | leave` (`--walk`): seen:
  FIX heals in one press (SIR 20/123, AXEL 30/127, LUNA 10/57 set in RAM: all full, 2 s); a spell cast in camp is
  queued again (MEMORIZE shows *CURE LIGHT WOUNDS; SPELLS OK? KEEP / EXIT drops it); memorize BAND BLESS then rest
  (REST TIME 00:04:15 offered) gave BLESS (3); a spell with no free slot = exit 6; spells reads CAST's list to the
  end (it scrolls, and wraps); save checks the slot's file changed and copies it to `dq/saves/NAME` + `index.tsv`.
- Paths: the tools take `DQ_ROOT` (the game), `DQ_LAB`, `DQ_CONF`, `DISPLAY`; qgeo, wmap, glbecl, mon and fonread
  no longer name a pN lab (qgeo takes Player 500's `AVOID`). `jw.py` and `go.py` (:97, p470) are kept as history:
  `dqstart.py` and `dqwalk.py` replace them.

**The party sheet and its verdict (Rematch 11, 2026-12-23; checked on VIEW for all six in rm1, :98).**
`dqsheet.py SAVE [MEMBER] [--need MEMBER:SPELL[*N]] [--hall TEXT] [--brief]`: each member's race, class and
level, XP and the XP of the next level (levels waiting), ability scores, HP, AC, THAC0, saves, every item
(readied, identified) and the spells in memory and known (mages' grimoire); then a **VERDICT** block: LEVELS
WAITING, UNREADIED (a better armour, the Gauntlets of Ogre Power, a spare ring, a weapon that fits the free hands),
UNIDENTIFIED, SPELLS (base slots empty, `--need` spells short, scrolls a mage could scribe). **Exit 0 when clear,
3 when anything is listed:** the set-fight step runs it at the door and fixes or logs each line. **Coach 39: the
party gate** (fix, ready, waive, brief, gate; fight.py refuses with exit 7 while lines are open; the ranking
rewritten on ITEMS.DAT's slots, hands and class masks and the AC seen on VIEW): `../README.md`, "The party gate". The record's
offsets past dqitem's 104 bytes (XP, coins, abilities, HP, saves, levels per class, memorized ids at +206, the
known-spell bits at +343, 60 - THAC0 at +397, 60 - AC at +398) are in its docstring, each marked seen or record.

**Fewer random fights, fought quickly (Coach 41, 2026-12-23; Jeremy 21:29; card 18-19; checked in coach3 on :94 from
Player 529's `tombs529_fixed` at 17,26).**
- `fight.py auto [--quick] [--fb 3] [--heal 0.33] [--stop 0.25] [--max S] [--log F] [--area TEXT] [--no-record]`: a
  wandering fight from any member's turn to its end with no model turns. Fighters (and the thief) attack the nearest
  foe; out of reach or out of sight they walk in by a shortest path round the combatants and the walls met so far (a
  refused step marks its square; the arena holds no walls), and once a step is taken the attack is a move into the foe
  (MOVE/ATTACK: AXEL's Left into a disir hit twice); a kill by a move leaves moves: DONE (`d`, seen). The diagonals are
  the keypad's (kp7 kp9 kp1 kp3: keys.py has no PageUp; Home / End pick a character). Mages: FIREBALL on 3+ foes clear
  of the party (no member within dx²+dy² ≤ 40 when cast: it is delayed and **its aim can't be cancelled**, EXIT brings
  it straight back; aimed at the best square with no member within 10, else on and round the foes, else hand back);
  else MAGIC MISSILE on the nearest; else their weapon; else GUARD (END when the bar has no GUARD: SELIAS). Clerics:
  the best CURE they hold on a member under 1/3 in reach. **Hand back (exit 8)** when a member drops under 1/4, goes
  down or dies, loses a level, gains an effect (auto casts no buffs: a foe put it there), or a text names a member
  DRAINED, PARALYZED, HELD, HELPLESS, PETRIFIED, CHARMED, SLAIN or KILLED; exit 3 a prompt with foes left or **STALLED**
  (three rounds, no HP change: walk in by hand); 0 won (CONTINUE BATTLE? answered NO when no member is DYING: THE PARTY
  HAS WON is left on screen). No party gate (a wanderer comes unprepared; the gate is the set fight's door). Spells in
  memory are record +206 ids **below 128**: +128 marks a spell cast and waiting to be memorized again (LUNA's MAGIC
  MISSILES read 143). HP now is one byte: above max it is negative (AXEL's 130 read -126 before).
  **Coach 42 (2026-12-25): no more ABORT SPELL stalls.** The stall of Players 568-601 was not the memorized list (it
  read right: LUNA none, MOONSHINE one) but MAGIC MISSILE's aim: auto cast it at the nearest foe, the aim found no
  TARGET (out of range or sight), EXIT then asked ABORT SPELL? and auto handed back. Now a spell's aim tries the four
  nearest foes, then EXIT + **ABORT SPELL YES** itself and goes on to the weapon, else GUARD; an ABORT SPELL prompt met
  while watching is answered YES too. **An aborted spell is used up** (coach3 t2: LUNA's 6 MISSILES = 3 cast + 3
  aborted), so aim reads the panel twice before it calls a foe out of sight (a MISSILE's panel read blank where the
  weapon's then showed the foe); the log line names each failed aim (`#11 rc 6: ...`). A delayed CURE's aim goes on a
  member only (Player 573 a6: BOO's CURE CRITICAL WOUNDS healed a held warlord), else aborted. **"X / SLAYS HELPLESS /
  Y" hands back only when Y is a member** (a member killing a held foe handed back 15 times, Players 570-601), and a
  foe's "(HELPLESS)" label is no stop. Measured (coach3, tof601_fixed's party at the Tower 1,19): fire elementals +
  minions (7) won with 6 ABORTs answered, each a stop before (7.6 min, cut by my timeout, + 1.5 min); elemental + minions + fireshadows (7) won
  in 3.0 min, 5 MISSILES, no prompt; a fireshadow's IMMOLATES ("IS TURNING TO GREEN FIRE!", effect 196) handed back.
  DISEASED (effects 172 and 215: a mummy's hit, "BAND AIDA / IS DISEASED") doesn't stop it: reported at the end, cure
  it after. **Measured (coach3, the final code, tombs529_fixed's party at 17,26):** spiders + disir (14) won in 2.2 min,
  no member hurt (one FIREBALL caught 8, none of ours); mummies + spectres + zombies (14) won in 4.2 min, no member
  hurt; the same kind (9) won in 3.0 min, two DISEASED; a spectre's drain handed back at 1.3 min (reload, as by hand).
  The Players' camp wanderers took 9.3 min each (wanderkpi, Players 521-536). **QUICK (`--quick`) is not the default:**
  three purple worms won in about 0.5 min twice (fighters alone), but in the spider + disir fight the mages and clerics
  did nothing and BAND went DYING at 79 s (a loss by card 17); auto won that fight untouched.
  **Seen:** QUICK (the game's) in a spider + disir wanderer: fighters hit, the mages' and clerics' turns did nothing,
  BAND went DYING at 79 s; SPACE takes control back at the next member's turn. A mummy slew a held SIR (123 -> 0, "SLAYS
  HELPLESS ... WITH ONE CRUEL BLOW") with no text before it: hence the effect stop.
- `dqcamp.py rest | fix` **save first** (slot I or `--slot S`, `--name N`; `--no-save`) and read the area's rest
  variable from that save against `dqrest.json`: off a safe square, **REST REFUSED, exit 7**; `--unsafe "REASON"` only
  where no square is safe (card 18). The Tombs (ECL 43 and 42, both GEO block 11): the on-rest code tests [00AF]
  (0: chance 1 in a 255 period; 1: 25 / 48 in ECL 43, 50 / 24 in ECL 42); the on-move events set it by the square's
  region. Every interrupted Tombs camp of Players 527-529 had 1 (17,26, 24,25); the whole rests had 0 (24,1 ECL 43;
  3,17 and 8,26 ECL 42). The area is save byte 0x15 (script variable [0016], written by the area's on-init).
- `dqfights.py add set|wander AREA [--pr X --tries N --result R --min M]` / `sum`: one line a fight in
  `$DQ_LAB/fights.tsv` (auto writes its own); `wanderkpi.py 521-536`: the KPI from the Player logs (a camp call whose
  rest broke, to THE PARTY HAS WON or a reload): before this, 6 camp wanderers in 6.8 h (0.88 an hour, 9.3 min each).
- `campcast.py WHO SPELL [TARGET] [--lose]` (Player 592's camp cast, folded into git by Coach 49 from Player 626's
  copy): on CAST SPELL ON WHOM it presses SELECT ('s'). fight.py (Coach 49, Player 626-627): `cast` waits up to 2 s
  more for a slow aim (METEOR SWARM's ~1.5 s); `auto --walk-mages` (mages walk into range, 3 squares short; seen in
  UA's Dutiocs fight, Coach 50; in DQK not yet; with MAGIC MISSILE in memory, a dry weapon aim at the 4 nearest first) and `auto --kind set`.
  auto's classes by id (Coach 49, Player 628): CURERS (0, 11) cure first, MAGES (5, 11) take the mage's turn;
  `CASTERS_BACK` and `FB_KEEP` are hooks (uafight: clerics back, a magic-user's Fireball keep 10; DQK unchanged but a
  cleric / magic-user now cures and casts as a mage instead of walking in).
