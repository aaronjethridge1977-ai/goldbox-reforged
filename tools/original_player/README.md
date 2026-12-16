# The original player (Player lane)

Plays the **original** Pool of Radiance (DOS, GOG copy) in DOSBox Staging by program: reads its memory, sends a
key only when it waits for one, follows a plan, records. Method: ai-business-ideas `plans/player-lane.md`.
Owned by the Player lane (Gold Box Player N).

## Lab

- Lab folder `~/gbr/player_lab` (`OP_LAB`), copied from the main lane's `~/gbr/lab` (its tools, `font.json`,
  `wheel.json`, DOSBox Staging, `re/start.img`, a copy of the game in `root/POOLRAD`, Godot). Never writes into
  `~/gbr/lab`. Saves, logs and DOSBox's files stay in the lab; checkpoint saves in `$OP_LAB/.lab/player/saves/`
  (game data: never in a repo).
- Its own virtual display `:97` (`OP_DISPLAY`; main uses `:99`) and its own pids (`$OP_LAB/run/*.pid`): `orig.py
  stop` stops only this lab's DOSBox and Xvfb, never another lane's (the lab's `pl.py stop` kills every DOSBox).
- Pinned versions (every run logs them): GOG Pool of Radiance (START.EXE md5 `4c28d37e6d94930e865dd59b528f4cfc`,
  GAME.OVR md5 `2ac38b4b35a33dafd375b76957463804`, the same as the Windows `Pool of Radiance/POOLRAD`); DOSBox
  Staging 0.83.0 (7b400); `por.conf`: machine svga_s3, core normal, **cpu_cycles 15000 (fixed)**, nosound,
  640x400 window, aspect off.
- `ptrace_scope` must be 0 (`/proc/<pid>/mem` is read and written).

## Files

| file | what |
|---|---|
| `orig.py` | start/stop this lab's DOSBox; `Mem`: the original's memory (linear, DS, far, ECL words, the dice seed) |
| `hooks.py` | the key-wait hook (below) and `Locator` (a caller's address -> START.EXE image or GAME.OVR file offset) |
| `game.py` | `Game`: wait kind, screen rows, party, area; `settled()` (waits for an input wait and a still screen); `press()`; `boot()` |
| `screens.py` | which screen is up (from the wait site and the screen's text and colours) |
| `plans.py`, `plans/` | area plans (format in `plans.py`); dialogue answers come from main's `tools/plans/playthrough.plan` |
| `player.py` | the driver: `player.py run <plan> --save=G --seed=<hex> --run=<id>` |
| `watchdog.py` | supervisor: heartbeat (the run's log growing, DOSBox alive), restart from the last checkpoint, stop after three restarts at one |
| `twice.sh` | repeatability: one plan, save and seed twice (each under the watchdog), checkpoints compared with `cmpsaves.py` |
| `cmpsaves.py` | two of the original's saves byte for byte (ECL addresses named) |
| `segment.py` | segment check: the original's keys between two checkpoints replayed in ours from the first save and seed; `statediff.gd` at the second |
| `field.py` | Player 46: a fight's field as text (map, figures, rays, cloud aims, Fireball points) and the key turns' orders (`keyturns`) |
| `explore.py`, `memdiff.py` | lab tools: press keys and show each wait; find state bytes by DS snapshots |

## A run

`player.py run plans/pilot_1-18.plan --save=G --seed=12345678 --run=p1b` (or under `watchdog.py` with the same
arguments). Boot: a fresh DOSBox, the hook, title -> LOAD -> the save (the code word answered whenever asked);
then the game's speed setting is set to 0 (DS:0x49E2, x 225 ms a message: delays only, no dice; logged) and the
seed (DS:0x4428). Every key is logged with the area, square, facing, seed, wait site, row 24 and the reason;
`logs/<run>.log`, `logs/<run>.summary.txt` (the short numbered summary), `logs/<run>_screen_<kind>.png` (the first
of each kind of screen). Checkpoints: ENCAMP, SAVE, slot H (`OP_SLOT`), **NO to QUIT TO DOS** (asked after every
save), EXIT; the save and its character files copied to `$OP_LAB/.lab/player/saves/<run>/<name>/` and one line in
`index.txt` there:

    pool <set>:<block> <x>,<y> <facing> | <checkpoint> | flags <ECL addr>=<value> (non-zero, 0x4A20-0x4AFF) | party <name> L<levels> <hp>/<max> ... | seed <hex> | key <n> | run <id> | <dir>

Stops (with the reason in the summary): a screen no rule answers, the party destroyed (a loss), the same key 20
times on an unchanged screen, no goal done in 300 keys, 60 s with no input wanted and no dice drawn.
**A stalled fight** (Player 2): while a fight plays itself the heartbeat (every 30 s while dice are drawn) logs
`BEAT figures <n> standing <n> hp <sum>` for the whole fight list (the party, then the monsters); when no figure's
hit points or status change for `OP_STALE` seconds (default 600) the run stops with "stalemate: ..." and the
monsters still standing. A boot that meets a screen it doesn't know (the original refusing a save: "Unable to load
wallset in LoadWallSet.") stops with the screen's text and `logs/boot_stop_<time>.png`.

## Starts from ours' saves (Player 2)

The hard fights are played from the state ours' bot had before them (main's full run c24f). In the Player lab's
`p2/` (lab files, not in git): `p2bot.sh` runs a private copy of c24f's bot (main lab `botproj_c24f`, read only;
its own user folder "Gold Box Reforged p2 <id>") resumed from a c24f checkpoint, with two lab hooks: `P2_RING=1`
(a quick save at every walking key, the last 32 kept) and `P2_FIGHT="<area> <min monsters> [x,y]"` (quit as such a
fight opens; the ring save before it is the start). `mkorig.sh <cfg> <name>` writes a quick save in the original's
format through ours' camp SAVE (slot I only: A-D and J are the shipped saves, G and H Player 1's) and keeps it in
`.lab/player/saves/p2start/<name>`; `useslot.sh <name>` puts it back in slot I; `queue.sh` plays several plans in
turn in the one DOSBox. **`fixwalls.py`** was needed on every such save until main fixed the save writer (chat 27, 6a8fd16; neither it
nor `cachepatch.py` is needed since): ours wrote a wall-set slot whose id is 255 or has no WALLDEF block as that id, and the original stops
with "Unable to load wallset in LoadWallSet."; written as 0xFFFF (id and slot number) it loads.

Plans can cross event squares on a walk: `walk 12,9 through 10,11` (Podol Plaza is all event squares).

## Screens and keys (lab, 2026-11-15)

| screen | how it is read | keys |
|---|---|---|
| walking | row 24 AREA ... ENCAMP | arrows; position from memory |
| text box | row 24 PRESS <ENTER>/<RETURN> TO CONTINUE | Enter |
| horizontal menu | row 24 items (CHALLENGE ATTACK FLEE BRIBE, NORTH SOUTH LEAVE, YES NO ...) | the item's first letter |
| vertical menu | row 24 empty, question row 17, items rows 18-22, the highlighted one white (others green) | **End = next, Home = previous** (the arrows do nothing), Enter |
| member choice | row 24 `... SELECT`, the party list's highlighted name white (others cyan) | End / Home, S |
| combat menu | row 24 MOVE VIEW AIM USE (CAST TURN) QUICK DONE, the member on row 1 | Q (QUICK) |
| encounter | COMBAT WAIT FLEE ADVANCE / PARLAY | C |
| CONTINUE BATTLE:YES NO | | N |
| treasure | VIEW TAKE POOL SHARE EXIT | S (coins), E; YES NO "go back and claim": N (pilot: items left) |
| camp | CAMP: SAVE VIEW MAGIC REST ALTER EXIT; SAVE WHICH GAME: A-J; QUIT TO DOS YES NO | S, slot, **N**, E |
| party destroyed | GetKey at START.EXE 0x7CC6, THE MONSTERS REJOICE ... PARTY HAS BEEN DESTROYED | (a loss: stop) |
| title / main menu / load | OVR 0x10F poll / CHOOSE A FUNCTION / LOAD WHICH GAME | Enter / L / the letter |

Learned on the way: the screen is **not redrawn** when a save's patched first step moves the party (the coordinates
line kept 14,5 S while memory said 8,4 W): memory is the truth for position and area. The code word was not asked
on most boots in this lab.

## How the Player knows the original waits for a key

All keyboard input goes through two routines (found in the unpacked START.EXE, `re/start.img`):

- **GetKey**, START.EXE seg 0x899:0x59 (image 0x89E9): calls Turbo Pascal CRT **ReadKey** (0xA40:0x30F, image
  0xA70F), which blocks in the BIOS; handles Ctrl-S etc. Callers: START.EXE 0x43B6, 0x7ABB, 0x7CC1, 0x81EF,
  0x826B; GAME.OVR 0xBB97, 0xBBA5, 0x24F84, 0x2CE41, 0x2CE4F, 0x2F7A6, 0x2FA45, 0x32352, 0x32416.
- **CRT KeyPressed** (0xA40:0x2FD, image 0xA6FD), polled by the menu loop and by fights between turns.

`hooks.py` patches three places in DOSBox's memory (nothing on disk) with far jumps to stubs in the unused
interrupt vectors C0-EF (linear 0x300-0x3BF, all zero in DOSBox; the dice-trace stub uses the PSP, so both can
run): GetKey's entry (count + caller), just after ReadKey returns (count + key), KeyPressed's entry (count +
caller). Installed before the title (`boot()` polls for START.EXE in memory from DOSBox's start), so no GetKey
is in progress when it goes in.

**Waiting** = GetKey entered and not left, or KeyPressed polled again and again from one **known input site**
(`waits.json`). Polls at other sites are not waits:

| site (the poll's return address) | what | evidence |
|---|---|---|
| GAME.OVR 0x2CE3A (KeyPressed at 0x2CE35, then GetKey at 0x2CE41) | **every menu**: the title's main menu, LOAD WHICH GAME, the walking screen's AREA CAST VIEW..., text boxes' PRESS <ENTER>, horizontal and vertical menus, member selection, the combat menu, treasure | lab 2026-11-15, each screen seen polling there |
| GAME.OVR 0x0010F | the title picture | lab, boot |
| GAME.OVR 0x0BB90 (KeyPressed at 0xBB8B, GetKey at 0xBB97) | **not a wait**: fights poll between turns on QUICK (a key here takes the party back from QUICK) | lab, the tavern fight |

The original draws **no dice while it waits** (the seed DS:0x4428 stays put at a menu: lab, 6 s at the tavern
menu), so key timing should not change outcomes; the repeatability test checks it.

## Memory table

DS = START.EXE's data segment (image segment 0xC7C + the load segment). ECL memory 0x4900-0x4CFF = words in the far
buffer [DS:0x49D2] at offset (addr - 0x4900) x 2; 0x6B00-0x6EFF = words in [DS:0x49D6] at 2 x addr + 0x2A00
(research/pool-of-radiance-formats.md).

| what | where | evidence |
|---|---|---|
| party x, y | DS:0x6AAD, DS:0x6AAE | lab: 14,5 -> step N -> y 4; 8,4 after the move into 1:18 (the screen still showed 14,5: the original doesn't redraw on that arrival) |
| facing x 2 | DS:0x6AAF (0 N, 2 E, 4 S, 6 W) | lab: S -> E -> N gave 4, 2, 0 |
| data set | ECL 0x6E12 (also DS:0x6AB2) | the lab's mksave (`WRITE_MEM 6E12`); 2 in the Slums, 1 in Podol Plaza |
| block | DS:0x84DC | lab: 20 (save J, the Slums) -> 18 after the step into Podol Plaza (the only DS byte that did so) -> 26 out the west gate (7:26) |
| party list | far pointer DS:0x5D96 -> records; next record at +0x104; in fights the monsters follow the party in the same list | lab: THRENDER GRONE at linear 0x3E198, BAKSHI +0x220 |
| record fields | name +0 (length byte first), max HP +0x32, HP +0x11B, class levels +0x96..+0x9D, status +0x10C | the CHRDAT .SAV layout (0x32, 0x11B) and the lab: HP 0 after a lost duel |
| dice seed | DS:0x4428 (Turbo Pascal RandSeed) | the lab's seed.py |
| key-wait hook | linear 0x300: enter, leave, caller IP, CS, key, polls, poll caller IP, CS | `hooks.py` |
| game speed | DS:0x49E2 (x 225 ms a message; ALTER's setting) | research/pool-of-radiance-formats.md; the Player sets 0 |

## Segment checks and first-difference triage

`segment.py <run> <from checkpoint> <to checkpoint>`: ours (`$OP_LAB/proj`, rebuilt by `check_godot.sh` after each
rebase) loads the `<from>` save as lab slot F, `tpseed=` its index line's seed, then the original's keys from the
log (camp keys left out; a fight's QUICK keys become `quickall,fightend`; two `wait`s after every key off the walking
screen), F2, and `statediff.gd` against the `<to>` save. On a difference:

1. **Count the original's draws between keys** from the log: every KEY line has the seed, and Turbo Pascal's
   generator is an LCG (`tp.steps(a, b)` in the lab), so the draws between two keys are the steps between seeds.
2. **Ours' draws**: the same keys with `tplog` after each one (each draw printed with what drew it).
3. **The original's draw list**: rerun the stretch from its checkpoint with `OP_TRACE=1` (the lab's `trace.py`
   installed after the seed is set, its reader writing `logs/<run>.trace.txt`; the lab copy of `seed.py` finds this
   lab's DOSBox by its pid file). Compare the two lists draw by draw (size and result): the first difference, with
   the original's caller (GAME.OVR offset), goes to the board.

## Pilot (Player 1, 2026-11-15): passed

- **Unattended, save to exit**: `plans/pilot_1-18.plan` from check 9's start with `strong` (Podol Plaza 1:18 8,4 W):
  the tavern (CHALLENGE, THRENDER GRONE, the duel on QUICK, main's DRINK HEAVILY|LEAVE), a hobgoblin patrol at 5,4
  (QUICK, about 50,000 draws), out the west gate to 7:26; 69 keys, about 8.5 minutes at speed 0; checkpoints entry,
  tavern, exit. (A level-1 party J loses the duel and is wiped by ATTACK: hence `strong`.)
- **Repeatable**: runs p1d and p1e (same save, seed 12345678) byte-identical at all three checkpoints; key lists,
  squares and seeds identical. A restart from the tavern checkpoint replays p1b key for key.
- **Segment check**: entry -> tavern 0 differences (walking: the patrol rolls draw for draw); entry -> exit splits
  at the duel's draw 926: the original rolls the turn-order d100 (GAME.OVR 0x9969) for all seven figures, ours for
  the two duellists (request to Combat on the board).
- **Watchdog**: restarted p1b from its tavern checkpoint after a heartbeat miss (fixed: a BEAT line every 30 s while
  dice are drawn); the restored run replayed exactly.
- **Screen state from memory**: no screen misread in the final runs; each new screen met (the wilderness walking
  menu, the band's NORTH SOUTH LEAVE) stopped the run with its reason and a screenshot, as intended.

Open: the treasure's items (the pilot takes coins only); the wilderness square (ECL 0x49C3/0x49C4 on the bands;
DS:0x6AAD/0x6AAE hold the 3D map's square there); member menus tried only with the first member highlighted.

## Queue item 2: the full run's hard fights (Player 2, 2026-11-15)

Played in the original from c24f's party (starts above), every fight on QUICK, two seeds each (12345678, 2468ace1):

| fight (c24f) | in ours (c24f's bot) | the original | verdict |
|---|---|---|---|
| 8:13 4,3, the kobold king's throne room [31 x4, 0 x35, 1 x11] | beat the party twice, then won by shortcut | **party destroyed** on both seeds (p2a, p2f: 3.4 and 4.3 min) | the game: the party is too weak there; no rule bug shown |
| 5:7 3,8, the finale's guards [85 x12] | beat the party twice (c24f); lost once, won once (p2 bot from valjevo6) | **party destroyed** on both seeds (p2g, p2h: about a minute) | the game (Combat's checks: this fight matches roll for roll) |
| 6:1 7,2, the run for the gate [100 x4, 99 x30] | stalemate at round 47 (c24f); won (p2 bot from buccaneers) | **won** on both seeds (p2c: two waves; p2e: one) | decided in the original: **rule difference found** (below) |
| 1:18, Podol Plaza's goblin hordes (13,9 [2 x40, 3 x5], random) | stalemate at round 52 (c24f) | **won**: waves of 11, 22, 27 and 29 figures (p2d, one seed) | decided in the original; ours' replay of the same stretch: below |

**6:1, first difference** (README triage: p2i = p2e rerun with `OP_TRACE=1`, `segment.py p2e entry gate --tplog`,
`cmpdraws.py logs/p2i.trace.txt logs/p2e.segment_entry-gate.txt`): the first 960 draws match (the walk, the alarm,
initiative, every "who acts next" d100); at **draw 961** LIRA (QUICK, round 1, nobody down yet) picks a target: the
original rolls **d32 at GAME.OVR 0x160DB** and attacks, ours rolls **d31** (one enemy fewer in sight) and re-picks.
Request to Combat on the board.

Both of ours' stalemates end alike: one monster left "FLEES IN PANIC" and "IS GUARDING" every round (it can't get
away) while every member on QUICK guards. Not seen in the original in five decided fights.

Tool changes on the way: stalemate stop and fight heartbeat (`OP_STALE`), `walk ... through`, `step` done on an area
change (out onto a band), the 5:7 text box (PRESS BUTTON OR RETURN TO CONTINUE), a plan's stop under `__main__`, back-
to-back fights counted, boot stops with the screen's text and picture, `segment.py --tplog`.

## Queue item 3: the service sweeps (Player 2, started 2026-11-15)

New Phlan (3:0) from c24f's `shopped` checkpoint (`p2start/3-0_shopped`, written with the record cache: `p2/cachepatch.py`).
The door plans are generated in the Player lab (`p2/svc/*.plan`: walk to the open side, step in, `snap` every screen);
ours from the same checkpoint with `at=<square>,up,y,b,screen=...`; `p2/cmpshop.py <door>` merges every list page of
both and compares them line by line (`p2/rows.py` reads a capture's 25 rows in the game's font).

- **Shops: all 13 doors match** item for item and price for price: the general store (event 19 at 15,8 9,10 12,10 9,11
  11,11: 7 items), the jeweller (21 at 8,10: 11), arms and armour (22 at 13,8 8,11 11,12 8,13 9,13: 57), silver (23 at
  11,10 10,13: 13). Both open the list one item down (the original's highlight is kept from an earlier menu).
  **One difference, row 24**: the original offers NEXT only when items lie below the window and PREV only when the
  window isn't at the first item (`ITEMS: BUY EXIT` for a short list at its top); ours always shows `BUY NEXT PREV EXIT`.
- **Temples** (Tyr: event 6 at 11,3 8,4 8,6; Sune: 7 at 1,1 3,1 1,3; Tempus: 24 at 0,12 2,12): DO YOU SEEK HEALING,
  then HEAL VIEW POOL APPRAISE EXIT, then the same nine services in both (CURE BLINDNESS ... STONE TO FLESH, EXIT).
  Prices and Tyr's DORN: Player 3, below.
- **Training halls**: Player 3, below.
- The town's other event squares, read in ours: 8 the river, 25 the gateway, 1 the pier (boat to 4:21), 2 the harbour
  master, 26 and 10 into 3:11, 9 the inn (WHO WILL PAY?).

## Queue item 3, the rest (Player 3, 2026-11-15): done

**The files first.** Every block of ECL1-8.DAX scanned (`tools/ecl.py dis`) for a shop (`WRITE_MEM 1, [6EF6]` after
TREASURE), a temple (`WRITE_MEM 1, [6DE2]` then COMBAT), training (`PROGRAM 0`) and the inn (`PROGRAM 9`): shops only in
New Phlan (3:0, four kinds); temples in New Phlan (Tyr, Sune, Tempus) and **the hidden temple of Ilmater in Podol Plaza
(1:18 1,15, event 4)**; training only in New Phlan's halls (3:11: the halls are ECL block 11 on New Phlan's map, entered
from 3:0's events 10 and 17); inns in 3:0 and 7:17. So there is nothing more to sweep outside New Phlan but Ilmater.

**Temples' prices: all match.** In the original (lab `p3/templeprices.py`: at the HEAL list, each service in turn, CAST CURE
ANYWAY YES where asked, the price read, PAY NO): Tempus 2,12, Sune 3,1, Tyr 8,6 and Ilmater 1,15 all ask the same: CURE
BLINDNESS 1000, CURE DISEASE 1000, CURE LIGHT WOUNDS 100, CURE SERIOUS WOUNDS 350, CURE CRITICAL WOUNDS 600, NEUTRALIZE
POISON 1000, RAISE DEAD 5500, REMOVE CURSE 3500, STONE TO FLESH 2000 ("<CURE> WILL ONLY COST n GOLD PIECES." then PAY FOR
CURE YES NO; "<NAME> IS NOT ..." and CAST CURE ANYWAY first for the six that need a condition): ours' `temple_screen.gd`
CURES table and texts (ours read from its code, not played).

**Tyr's DORN explained.** Tyr's greeting runs the mad-man check (ECL3 block 0, 0xAF56: `LOAD_CHAR` 0..7 over the party
looking for the MAD MAN), which leaves the last member selected (ours' VM does the same since chat 21). The original's
temple then addresses the selected member (DORN); ours' `temple_screen.gd` always opens on member 0 (request to Combat).
The same check runs on 1 step in 20 anywhere in New Phlan (on search, RANDOM 19), so any temple or shop can open on
another member in the original.

**Training halls: four differences** (request to main, one to Combat). Method: a start written from c24f's `shopped`
checkpoint with each member's experience and gold set (`p3/mktrain.py` -> `p3start/3-0_train`: ARN F 2001 XP, BRAM F
2000, CEDRIC C 1501, ELWEN C/F/MU 5000, LIRA F/MU 2501, DORN F/T 1251; 1500 gold, CEDRIC 1000, ELWEN 3000), each hall
played in the original (`p3/train_<hall>.plan`: in the party menu every member in turn T, Y, and L on a spell page,
then BEGIN ADVENTURING; checkpoints before and after), then `segment.py` and `p3/cmprec.py` (levels, spell book,
experience, HP, coins: statediff.gd doesn't compare levels or spell books). Runs p3t_thievesb, p3t_fighters,
p3t_clerics, p3t_mub (seed 12345678); dice: p3t_fightersT with `OP_TRACE=1`.
1. **Multi-class members train the hall's class in the original** when their experience reaches its next level: ELWEN
   (C/F/MU, 4000 XP) trained fighter in the fighters' hall, cleric in the clerics', magic-user in the magic-users';
   LIRA (F/MU, 2501) fighter in the fighters'. Ours refused them ("NOT ENOUGH EXPERIENCE"): `training_plan` first keeps
   only the slowest ready class and then checks the hall. Who can't train: nothing happens in the original (as ours'
   notes say), also for one a point short (the table is 1501 / 2001 / 2501 / 1251).
2. **The fee's change**: the original takes 1000 gold from the gold (1500 gold -> 500 gold; ELWEN 3000 -> 2000); ours'
   `pay_gold` gives the rest back as platinum (100 platinum; ELWEN 400 platinum). Not tried: a purse short of gold.
3. **Hit points from the game's dice**: the original draws one Random(hit die) per training at GAME.OVR 0x1DC04 (the
   fighter's d10 in all three of the fighters' hall: draws 6, 3, 1 -> +7, +4, +2 before the split), record 0xB1 rises
   by roll / classes (ARN 6 -> 13, ELWEN 5 -> 6, LIRA 4 -> 5) and max HP by that plus the CON bonus share (ARN 14 -> 25,
   ELWEN 9 -> 12, LIRA 9 -> 12: CON 18 all). Ours rolls with its own generator (`party_menu.gd`'s `_rng`, best of two),
   so its HP differ (ARN 27, CEDRIC 16 for 13, DORN 14 for 13, ...) and the shared dice don't move.
4. **Experience lowered at TRAIN** (when the fee can be paid; trained or not): the original sets XP to the largest
   "experience for the level after next, less 1" over the member's classes (levels before training) that is below the
   XP; one equal to it doesn't count. Seen in 10 cases: ELWEN C/F/MU L1/1/1 5000 -> 4000 (caps 3000/4000/5000) in all
   four halls; with 99999 XP (`p3start/3-0_xpcap`, fighters' hall): ARN 4000, BRAM 4001 -> 4000, CEDRIC 3000 (refused,
   still lowered), ELWEN and LIRA 5000, DORN 4000. Not at load, nor when the fee can't be paid. Ours keeps the XP.
5. **The spell page after a magic-user's training** (Combat): the original shows "ELWEN'S SPELLS TO CHOOSE FROM" (row 1,
   rope under it), "1ST LEVEL" (magenta) and the unknown first-level spells (the same set as ours), row 24 "CHOOSE
   SPELL: LEARN", the **last** spell lit (SHOCKING GRASP); L at once learned spell 20 for both ELWEN and LIRA. Ours
   shows "LEARN WHICH SPELL?", row 24 "CHOOSE SPELL:", the first lit (both learned BURNING HANDS). Picture:
   `logs/p3t_mu_stop.png`.
The same in both: the hall greetings, the party menu, WILL BECOME / A LEVEL 2 <CLASS> / DO YOU WISH TO TRAIN?, the
classes refused, the levels gained where both trained (DORN thief, ARN, CEDRIC), CEDRIC's exact 1000 gold.

Tool changes: plan lines `answer <words>|seq:<name>:<keys>` (a fixed key list, one key a wait, every screen snapped,
`@NAME` moves the lit member) and `alias <area>` (walks go on in another ECL block on the same map: 3:11);
`mainmenu` reads the party list and the lit member; checkpoints copy only the character files the save wrote (a stale
`CHRDATH7.*` from an older seven-member save had statediff report DIRTEN in the party). Note: a run id used twice
appends to the same log, and `segment.py` then replays the first run's keys: use a fresh id per run.

## Queue item 3: c27a's shortcut-won fights (Player 3, 2026-11-15): done

The fights c27a (main's chat 27 full run) won by shortcut after losing twice, played in the original from c27a's state,
QUICK for every member. **Checkpoints** (named here from c27a's log `data/logs27/full_c27a.log.gz`): `graveyard` before
2:9's ettins, `valjevo3` before 5:4's patrol, `valjevo6` before the finale. **Starts**: c27a's own bot (main lab
`botproj_c27a`, read only) resumed from those checkpoints in the Player lab (`p3/p3bot.sh`, Player 2's hooks: a quick save
at every walking key, quit as the fight opens; `p3/hook.py` adds a most-monsters word), the quick save before the fight
written in the original's format by ours' camp SAVE (`p2/mkorig.sh` -> `p2start/c27a_*`).

| fight (c27a) | in ours (c27a) | the original, QUICK | verdict |
|---|---|---|---|
| 2:9 7,6 [24 x2, 53 x2, 71 x6] "A GROUP OF MONSTERS IS WAITING ON THE OTHER SIDE OF THE WALL" (start 7,7 N; the bot answered FLEE, the Player COMBAT) | lost twice, won by shortcut | **party destroyed** on both seeds (p3x_ettins1b, p3x_ettins2b; about a minute) | the game |
| 5:4 patrol of giants led by a human fighter [75 x1, 55 x5] (5:4's "on rest interrupted" while Valjevo's alarm is up: start `c27a_5-4_alarm`, the alarm set as the script sets it, ENCAMP, REST) | lost twice, won by shortcut (c27a met it camping at 13,12) | **won 3 of 4 seeds** (p3x_patrol1, 3, 4: nobody down; p3x_patrol2: destroyed) | decided, mostly won: tactics or a rule gap; ours' rest interruption is off the shared dice (below), so the replay in ours splits before the fight |
| 5:7 3,8 the finale's guards [85 x12], then the vote and Tyranthraxus (start 3,6 S) | guards won in play, Tyranthraxus lost twice after them, won by shortcut | **party destroyed by the guards** on both seeds (p3x_finale1, p3x_finale2b) | the game (as Player 2 found with c24f) |
| 5:7 Tyranthraxus alone [66 x1] (the same start with ECL 0x4A6D \|= 0x0C: speech seen, guards beaten) | (not fought alone in c27a) | **won on both seeds** (p3x_dragon1, p3x_dragon2: the ending, the party in New Phlan) | a fresh c27a party beats him on QUICK; c27a met him after the guards |

So: 2:9's ettins and the finale's guards are the game for this party; Tyranthraxus alone and 5:4's patrol are won in
the original. Ours on the same footing could not be replayed yet: **ours loads the original-format saves of 5:4 and 5:7
onto the wrong map** (GEO3 block 0: both areas' inits skip LOAD_AREA_MAP when 0x49F2 already holds their block, and ours
doesn't take the map from the save; request to main), and **ours' rest interruption isn't on the game's dice**: the
original draws one Random(100) at GAME.OVR 0x24BC9 every 5-minute step (seed 12345678: 59, 31, 16 -> interrupted at
13:41 with 5:4's 17%), ours rolls the same rule with its own generator (`camp_screen.gd`; ours' patrol came at 13:31,
14:21, 13:56 on runs of the same seed; request to Combat). From ours' own quick save (right map) on QUICK the patrol
fight starts at another minute, so no like-for-like replay yet.

Wrong first try kept as a lesson: the step from 13,12 into 14,12 meets 5:4's fixed event (two officers and six scribes,
"YOU DON'T BELONG HERE!"), not the patrol (p3x_giant1b/2: won); c27a's patrol came from the bot's camp.

Tool changes: plan goal `keys <name> <k1>,...` (camp, REST: keys whatever the screens); "PRESS BUTTON OR <RETURN> TO
CONTINUE" is a text box (2:9, 5:4); `segment.py` reads keys logged with a negative time (WSL's clock stepped back during a
run: a stairs YES was dropped from the replay); Player 2's `queue.sh` reuses DOSBox and every second boot timed out at the
title, `p3/queue.sh` stops it before each boot.

## Player 4 (2026-11-15): item 1's reruns (c) and (d), TAKE first seen

Stopped early by the Lead (the design office: one lane at a time, Combat's gate items first). Ours on main's code before
chat 29 (origin/main eba466e: chat 28's training, Combat Chat 6's draw 961), replaying the original's runs from Player 2
and 3 (lab `p4/rerun_cd.sh`, no DOSBox needed; the old outputs kept in `logs/p3old/`):

- **(d) Training: all four halls match now.** `segment.py p3t_<hall> entry trained` + `p3/cmprec.py`: thieves', fighters'
  and clerics' halls **0 differences** (levels, experience, HP, coins); the magic-users' hall differs only in the spell
  learned (ELWEN and LIRA: the original SHOCKING GRASP, spell 20; ours BURNING HANDS, 9): the page lights the last spell
  in the original, the first in ours (Player 3's screen request to Combat, still open).
- **(c) 6:1: Combat's fix holds to draw 1010.** `segment.py p2e entry gate --tplog`, `cmpdraws.py logs/p2i.trace.txt`:
  7348 draws in the original, 9849 in ours; **the first difference is draw 1011**: ELWEN's target pick (d31 = 28) is the
  same in both, then the original rolls her to-hit d20 at GAME.OVR 0x2BBBF (a missile: she shoots), ours re-picks a
  target (d31) and walks (Combat's open "next split at 1010": ELWEN's bow). Ours still asks CONTINUE BATTLE at the end
  and still ends in the stalemate pattern (a buccaneer FLEES IN PANIC, members guarding); the original's fight ends won.
  Rerun this after Combat's bow fix (and on chat 29's ADD_NPC change, record 0x10E).
- (a) and (b) not run: main's load fix landed during this chat (chat 29, e0f20a3), Combat's rest dice not yet.

**TAKE in the original, first look** (lab, p1d's tavern checkpoint loaded as slot I: it loads c24f's party ARN...DORN;
the duel won by ARN, the tavern's treasure with items and no coins):
- Treasure menu `VIEW TAKE POOL SHARE EXIT` (SHARE only while coins lie there). **VIEW** is the selected member's sheet
  (`VIEW:ITEMS TRADE DROP EXIT`), the member lit in the party list (ARN here).
- **TAKE** -> `TAKE: MONEY ITEMS EXIT`; **ITEMS** -> a full-screen list headed `LOOT` (row 1), items from row 4
  (LONG SWORD, CHAIN MAIL), the lit one white, row 24 `ITEMS: TAKE EXIT`; **End** moves the light down (as the
  vertical menus). T on CHAIN MAIL for ARN left the list unchanged and showed no message the probe caught (ARN carries
  about 55,000 jewelry coins: overloaded? not confirmed). Not yet seen: how the member who takes is chosen (End on the
  treasure menu didn't move ARN's light), the refusal's message, a taken item's list.
- Plan line for probes: `default treasure stop` (the run stops at the treasure screen, DOSBox left up for
  `explore.py --attach`). Probe plan: lab `p4/probe_take.plan` (start p1d/tavern, seed 9d100b63).

Next for TAKE (Player 5): pick the member, take an item, read the refusal; then the policy: the same items main's bot
takes (`bot.gd` `_worth_taking`: magic and keepers, plain gear priced 20+ and weighing 400 or less, handed round the
party in turn), which needs each item's price and weight from memory (the treasure's item list) rather than its name.

## Player 5 (2026-11-15): item 1's reruns (a) Tyranthraxus alone and (b) 5:4's patrol

Ours on origin/main cd840bb (main's chat 29 load fix, Combat Chat 7's rest dice). Lab script `p5/rerun1.sh`: the original
traced again (`OP_TRACE=1`, runs `p5_dragon1T`/`p5_dragon2T` from `p2start/c27a_5-7_dragon`, seeds 12345678 and
2468ace1: the same outcome as Player 3's p3x_dragon1/2, won on both), then `segment.py <run> entry after --tplog` and
`cmpdraws.py logs/<run>.trace.txt logs/<run>.segment_entry-after.txt`. New: **`segment.py --ours-key=<n>:<key>`** sends
ours an extra key after the segment's n-th kept key, for a screen only ours shows (once it is on the board), so the
replay reaches the next difference.

**(b) 5:4's patrol: explained, the shortcut was ours' rest dice (now fixed).** Ours rests to the same minute as the
original (13:41 on seed 12345678, the same three d100s at 0x24BC9 and the surprise d6s). Two differences after that:
ours waits for a key on "THE PARTY IS RUDELY INTERRUPTED!" where the original goes straight to the patrol's text (so
replays need `--ours-key=5:Enter`); and **draw 780** (seed 12345678): LIRA, first to act on QUICK, steps to 26,13 and
attacks once in the original (0x0B95D d1, 0x2BBBF d20), ours shoots the hill giant twice from her square. With the
Enter, ours **wins on all three seeds the original won** (p3x_patrol1U 8 rounds, p3x_patrol3 8, p3x_patrol4 10;
ARN, BRAM and DIRTEN dying but the fight won on seed 13579bdf); the original lost seed 2468ace1 (the game). Side note:
after SHARE every member's coins differ (ours larger in kinds 0-4, the original keeps 50,000-63,000 in kind 6 where
ours has 0): not chased (treasure is item 2's).

**(a) Tyranthraxus alone: ours does not finish the fight the original wins** (both seeds). Draws match through the map
clutter (742 and 748 draws), then:
1. **Draw 743/749: the fear's half-elf roll.** Tyranthraxus's fear (GAME.OVR 0x10705) saves each enemy (0x2BC4D) and
   adds its effect through 0x2C540 by the record's level byte 0x73 (0-3 paralyzed, 4-5 weakened = Curse), saved or
   not; 0x2C540 runs the race handlers, so ELWEN (a half-elf, 0x73 = 5) draws the half-elf d100 (handler 0x11A3F,
   <= 30 throws off 0x0B/0x35) after her save. Ours (`combat.gd` `_afflict`) draws it only for paralysis. Tried in the
   lab build only (`SpecialAffects.blocks(tm, effect, ...)` for every effect): both seeds then match through
   initiative and "who acts next" (761 and 767 draws).
2. **The vote:** the original asks the six player characters; ours also asks DIRTEN (an NPC, record 0x10E = 1).
   Replays need `--ours-key=10:a`.
3. **Placement:** the original stands DIRTEN (0x10E = 1, with the monsters) at 27,13 and Tyranthraxus at 28,14, beside
   the party (25-28,11-12, facing S); ours at 37,23 and 40,23. Ours' QUICK party then guards round after round while
   Tyranthraxus breathes (ELWEN killed by 80 electricity in round 2) and the fight runs past segment's 600 s; the
   original wins in under a minute (seed 12345678: ARN, CEDRIC, ELWEN dead; seed 2468ace1: BRAM).
Requests to Combat (1, 3) and main (2) on the board.

## Player 6 (2026-11-15): Tyranthraxus alone, rerun: ours wins as the original does

Ours on origin/main 62f27f6 (Combat Chat 7's fear d100 and encounter distance 0, chat 31's vote by record byte 0xB8);
no `--ours-key`. Lab script `p6/rerun1.sh`: `segment.py p5_dragon1T|p5_dragon2T entry after --tplog` against Player 5's
traces, then `cmpdraws.py` (ours' log kept as `logs/<run>.segment6.txt`, results `logs/<run>.cmpdraws6.txt`).

**Ours now finishes and wins on both seeds** (seed 12345678 in 26 s, 2468ace1 in 39 s: "THE PARTY WINS."), as the
original does. c27a's loss there is explained: the fear's half-elf d100, the vote asking DIRTEN and the placement (all
three fixed). The vote asks the six; DIRTEN and Tyranthraxus stand beside the party. Draws now match much further:
- **Seed 12345678: to draw 785.** Tyranthraxus casts a spell whose area takes in CEDRIC and himself (ours: three saves,
  CEDRIC, TYRANITHRAXUS, TYRANITHRAXUS). The original rolls **a d100 at GAME.OVR 0x115BF after each of his saves**
  (draws 786, 788): the magic-resistance check (`cmp ds:0x6817,0` / `ds:0x6819 & 8`, then d100 against the resistance
  less `(11 - level) * 5`; at or under it calls 0x1EC5B). Ours rolls none. Who dies differs (the original: ARN,
  CEDRIC, ELWEN; ours: CEDRIC). The original's trace has one lost draw (unchecked).
- **Seed 2468ace1: to draw 817.** LIRA on QUICK steps 25,12 -> 26,13 and attacks once in the original (d20 2, then
  initiative); ours shoots DIRTEN twice from her square (d20 2 and 1): the same split as 5:4's patrol (draw 780,
  Combat's open request). Who dies differs (the original: BRAM; ours: ELWEN, DORN).
Both to Combat (board): not gate gaps (both games win), but they are the next draw-for-draw differences.

## Player 7 (2026-11-15): c32a's shortcut-won fights in the original, from c32a's own saves

Main's request (chat 32): c32a's 10 shortcut wins in 5 fights, the original from the same saves, QUICK. **Starts:** c32a's
bot (main lab `botproj_c32a`, read only) resumed from c32a's checkpoints (`data/c32/cp_c32a`, copied) in the Player lab
(`p7/p7bot.sh`, Player 2's hooks: a quick save at every walking key, quit as the fight opens), the ring save before the
fight written in the original's format by ours' camp SAVE (`p2/mkorig.sh` -> `p2start/c32a_*`); Tyranthraxus alone is
the finale's save with ECL 0x4A6D |= 0x0C (save byte 0x2DB, as Player 3). QUICK for all: c32a's records carry QUICK
(0x10F = 1 for the six), so the original fights with no keys. Runs `p7_*` (T = traced), lab logs.

| fight (c32a) | the original, QUICK (same save) | ours, QUICK (same save, `p7/oursrate.sh`, 8 dice seeds) | verdict |
|---|---|---|---|
| 5:7 Tyranthraxus alone [66 x1] (`valjevo6`) | **won 2 of 4** (12345678, 13579bdf), lost 2468ace1, 0badf00d; **every win with deaths** (BRAM, CEDRIC, DIRTEN / ARN, DIRTEN) | won 7 of 8, 6 of the 7 with deaths | the original never wins without a death: by the bot's rule (a death reloads) the game. Ours wins more often (below) |
| 4:10 9,1 [17 x2] spectres (`zhentil`) | **won 4 of 4**; DIRTEN dies in all four, ARN (seed 1) and BRAM (seed 2, drained to nothing) too; seeds 3, 4 no PC dies | won 8 of 8; DIRTEN guards and lives; one death (DORN drained, seed 1) | won in the original; c32a's two "losses" were **wins where BRAM was drained dead** (the bot reloads on a death): the bot's rule and the dice. First differing draw: DIRTEN's turn (below) |
| 2:9 7,6 [24 x2, 53 x2, 71 x6] the two magic-users (`mopup1`) | **party destroyed on both seeds** (p7_mu1Tc, p7_mu2Tc) | (not measured) | the game |
| 8:13 4,3 throne room [31 x4, 0 x35, 1 x11] (`band3`) | **party destroyed on both seeds** (p7_throne1T/2T) | (not measured) | the game (as Player 2 found with c24f) |
| 5:7 3,8 the guards [85 x12] (`valjevo6`) | **party destroyed on both seeds** (p7_guards1T/2T) | (not measured) | the game (as Players 2 and 3 found) |

**c32a's log shows what the bot counted as losses:** at Tyranthraxus (try 5) and at 4:10 (both tries) the party **won**,
then "!! <member> died ... reload" (CEDRIC killed; BRAM drained "DEAD FOREVER"). Try 4 at Tyranthraxus was a real wipe
in which LIRA and DIRTEN fought the party (LIRA attacks ARN, CEDRIC holds DIRTEN, ARN slays LIRA): not seen in any of
the 8 replays from the same save (a main/Combat question; c32a's log lines 47800-47878).

**Draw for draw (segment.py <run> entry end --tplog, with ours-only `quickall,fightend,tplog` after the step or the
votes: the original needed no fight keys):**
- Tyranthraxus seed 12345678: matches to draw 770; draw 771 is the original's **magic-resistance d100 at GAME.OVR
  0x115BF** (Player 6's request to Combat, still open). Ours wins this seed as the original does.
- Tyranthraxus seed 2468ace1 (the original loses) and **4:10 seeds 12345678 / 2468ace1** (match to 791 / 787): the same
  split, **DIRTEN's first turn**: the original draws the pattern (d8 at 0x0AC3A, d4 at 0x0AC63) and then nothing (the
  next draw is the next round's initiative); ours goes on (weighs an item, turns undead or attacks). In GAME.OVR the
  turn ends at 0x0ACC6 -> 0x0ADBD when [bp-2] != 0, set by the morale routine 0x0BC97 (record +0x84 = 0xFF for DIRTEN,
  0x10E = 0) or before. In the original DIRTEN dies in every 4:10 run; in ours he guards and lives.
- 2:9 7,6: screens differ before the fight: the original waits a key on the rocks' damage lines ("DIRTEN IS HIT FOR 4
  POINTS OF DAMAGE...", EXE:07cc6) before LOCKED, ours goes straight to LOCKED; the encounter menu after KNOCK is
  **COMBAT WAIT FLEE ADVANCE** in the original, COMBAT WAIT FLEE PARLAY in ours. Draws differ from draw 3. Not needed for
  the verdict (the original loses).

Tool changes: `segment.py <run> <from> end` (every key to the run's last, no statediff: for a run that stopped before
its next checkpoint); `screens.py`: EXE:07cc6 alone no longer means "wiped" when the bottom row is PRESS <ENTER> (2:9's
damage lines), and "HAS BEEN DESTROYED" is matched across the line break; plans `p7_2-9_7-6.plan` (KNOCK at the locked
gate, as c32a's bot did) and `p7_4-10_9-1.plan`. Lab: `p7/p7bot.sh`, `p7/hook.py` (Player 3's), `p7/rerun1.sh`
(segment + cmpdraws, `SEGX` for ours-only keys), `p7/oursrate.sh` (ours' rate from a save over dice seeds).

**Rerun on Combat Chat 8's push (b4b0cb5, the breath's magic resistance and the hands rule), the Lead's item 2:**
- Player 5's traces from c27a's save (`p7/rerun1.sh p5_dragon1T p5_dragon2T`): **both match to ours' last draw** (1273 /
  1042; the original then plays the round out, ours ends the fight: Combat's QoL note). Combat's result holds here.
- c32a's save, seed 12345678 (`p7_dragon1T`): now **matches to draw 853** (was 770), then splits at **DIRTEN's turn**
  (the same split as 4:10 below); ours wins as the original does. Seed 2468ace1 (`p7_dragon2T`): both lose; ours' fight
  ran to "THE PARTY HAS FALLEN" and then hung the lab key `fightend` (killed by pid after 8 minutes: draws cut at 799).
- 4:10 (`p7_zh1T`, `p7_zh2T`): unchanged, DIRTEN's turn at 792 / 788.
- **The clue for DIRTEN's turn:** c27a's save (written before main's chat 29) has DIRTEN's record 0x10E = 1 and its
  replays don't split there; c32a's has 0x10E = 0 (chat 29's ADD_NPC rule) and they do. The morale routine reads 0x10E
  at GAME.OVR 0x0BDA5 (0 -> on to 0x0BDB0, which can mark the figure fleeing and end the turn).

## Player 8 (2026-11-16): c33b's three new shortcut wins in the original, from c33b's own saves

Main's request (chat 33): c33b's new shortcut wins at 2:20 0,14 (`kuto`), 4:2 3,11 (`podol`), 5:4 9,1 (`valjevo3`), the
original from the same saves, QUICK, two seeds each, with deaths counted. **Starts:** as Player 7's: c33b's bot (main lab
`botproj_c33b`, read only) resumed from those checkpoints (`data/c33/cp_c33b`, copied) in the Player lab (`p8/p8bot.sh`,
Player 2's hooks), the ring save on the square before the fight (`p8/ring/`) through `p2/mkorig.sh` ->
`p2start/c33b_2-20_0-14`, `c33b_4-2_3-11`, `c33b_5-4_9-1`; plans `p8_*.plan` (one step; at 5:4 the encounter menu
answered FLEE, as c33b's bot did: the fight follows in both games). The records carry QUICK (0x10F = 1). **A death** is
status 6 (DEAD) in the `after` save (`p8/after.py <run>`: HP +0x11B, status +0x10C), as the bot counts it; 0 HP with
status 4 is UNCONSCIOUS. Ours: `p8/oursrate.sh kt|pd|v3 <seeds>` from the same ring saves (quickall), 8 dice seeds.

| fight | the original, QUICK (same save) | ours, QUICK (same save, 8 seeds, a26e676) | verdict |
|---|---|---|---|
| 2:20 0,14 [8 x2, 31 x4] | **won 2 of 2, both with deaths** (12345678: LIRA; 2468ace1: LIRA, DORN) | won 8 of 8, 2 without a death; 12345678 ends equal member for member | never deathless: the game under option (a) |
| 4:2 3,11 [28 x1, 7 x3, 6 x12] | **won 3 of 4, every win with deaths** (BRAM, DORN / BRAM, CEDRIC / ARN, BRAM, ELWEN, LIRA), lost 0badf00d | won 4 of 8 (lost 12345678 and 2468ace1; 12345678 won on the code before a26e676) | never deathless: the game under (a); ours parts at GRISHNAK's spell (below) |
| 5:4 9,1 [56 x4] | **won 2 of 2; 12345678 with no death** (DIRTEN unconscious), 2468ace1 LIRA and DORN dead | won 8 of 8, 4 without a death; both seeds end equal member for member | deathless half the time in both games: c33b's losses were the dice and the bot's tactics |

c33b's own tries there were wipes under the bot's tactics (2:20 x2, 4:2 x2, 5:4: two falls, then a win with LIRA dead),
where QUICK from the same square wins every seed at 2:20 and 5:4.

**Draw for draw** (`SEGX="--ours-key=2:quickall --ours-key=2:fightend --ours-key=2:tplog" p7/rerun1.sh <run>`):
- 4:2 (`p8_pd1T` to draw 1926, `p8_pd2T` to 1331, every cell agrees): **GRISHNAK's spell**: the original draws the aim d6
  (GAME.OVR 0x160DB) three times, then the saves (0x2BC5D) and a d100 at 0x115FB; ours aims once, then DORN's save. To
  Combat.
- 2:20 seed 2468ace1 (`p8_kt2T` to 804): an ogre's d20 = 15 against CEDRIC hits in the original, misses in ours ("needs
  18"). To Combat.

**Correction to Player 7:** at 4:10 9,1 DIRTEN ends every original run at 0 HP with status 4 (UNCONSCIOUS), not dead; so
the original won 4 of 4 there, 2 of them (13579bdf, 0badf00d) with no death at all.

**DIRTEN reruns on Combat Chat 9's push (a26e676, morale on the party's side):** `p7_zh1T`, `p7_zh2T` (4:10) and
`p7_dragon1T` (Tyranthraxus, c32a's save) **match to the end, every figure's cells** (1275 / 1320 / 1194 draws).

Lab: `p8/p8bot.sh`, `p8/oursrate.sh`, `p8/after.py`, `p8/ring/`, `p8/rate.log` (a26e676), `p8/rate_old_code.log`
(before it, partial). A boot timeout at the title (`p8_pd4T`, key not taken at OVR:0010f) was rerun as `p8_pd4Tb`.

## Player 9 (2026-11-16): c34d's three shortcut fights and c34e's Sokal Keep in the original, from their own saves

Main's request (chat 34): c34d's shortcut wins (the throne room 8:13 4,3 x4, 2:9 7,6, the guards 5:7 3,8: the same
fights as c32a's) and c34e's new one (Sokal Keep 4:21 2,11 [39 x2], event 8), the original from the same saves, QUICK.
**Starts:** as Player 8's: the run's bot (main lab `botproj_c34d` / `botproj_c34e`, read only) resumed from its
checkpoint (`data/c34/cp_c34d`, `cp_c34e`, copied) in the Player lab (`p9/p9bot.sh`, `P9RUN=c34d|c34e`), the ring save
before the fight (`p9/ring/`) through `p2/mkorig.sh` -> `p2start/c34d_8-13_throne` (4,4 N), `c34d_2-9_7-6` (7,7 N),
`c34d_5-7_finale` (3,6 S, before the stairs), `c34e_4-21_2-11` (2,12 N). Plans: `p2_8-13_throne.plan`, `p9_2-9_7-6.plan`
(no lock at 7,6 on c34d's way; COMBAT, as Player 7), `p3_5-7_finale.plan`, `p9_4-21_2-11.plan`. The throne-room save
comes from a second resume of `band3` (`p9_b3b`): the first went a different way through the caves (the bot's dice) and
never stepped on 4,3; the party there: ARN 33, BRAM 49, CEDRIC 33, ELWEN 28, LIRA 30, DORN 29, DIRTEN 20 HP.

| fight | the original, QUICK (same save) | ours, QUICK (same save, 8 seeds, 43d02cb) | verdict |
|---|---|---|---|
| 8:13 4,3 throne room [31 x4, 0 x35, 1 x11] (c34d `band3`) | **party destroyed** (`p9_th1T`, 12345678) | (not measured) | the game, as for c32a |
| 2:9 7,6 [24 x2, 53 x2, 71 x6] (c34d `mopup1`) | **party destroyed** (`p9_mu1T`) | (not measured) | the game, as for c32a |
| 5:7 3,8 the guards [85 x12] (c34d `valjevo6`) | **party destroyed** (`p9_gd1T`) | (not measured) | the game, as for c32a |
| 4:21 2,11 [39 x2] huge scorpions (c34e `sokal0`) | **won 4 of 4, 3 with no death** (12345678, 2468ace1, 13579bdf); 0badf00d: ELWEN, DORN dead | won 8 of 8, 3 without a death; 12345678 and 2468ace1 end equal member for member | won in the original: c34e's two losses were the bot's tactics and the dice |

**Draw for draw** (`SEGX="--ours-key=2:quickall --ours-key=2:fightend --ours-key=2:tplog" p7/rerun1.sh <run>`): Sokal
Keep `p9_sk3Tb` to draw 889 of 1002, `p9_sk4T` to 926 of 1119, then the same split: **the huge scorpion's poison save.**
After its first attack (d3 damage) both games draw the save (0x2BC5D); after a hit by its second or third attack (d8)
ours draws "<member> saves", the original doesn't (its next to-hit at 0x2BBBF, or the next round's initiative). Ours
loses CEDRIC on both seeds there. To Combat (not gate: both games win).

Lab: `p9/p9bot.sh`, `p9/oursrate.sh sk <seeds>`, `p9/ring/`, `p9/rate.log`, `p9/queue1-4.log`. A boot timeout at the
title (`p9_sk3T`) was rerun as `p9_sk3Tb`.

## Player 10 (2026-11-16): reruns on Combat Chat 10, showcase item 6, TAKE and the bands

**Reruns on Combat Chat 10's 0d4be44** (`SEGX="--ours-key=2:quickall --ours-key=2:fightend --ours-key=2:tplog"
p7/rerun1.sh`; rates `p9/oursrate.sh sk`, `p8/oursrate.sh pd`, seeds 12345678 2468ace1 13579bdf 0badf00d):

| fight | draw for draw | ours (4 seeds) against the original (same 4) |
|---|---|---|
| 4:21 2,11 Sokal Keep (`p9_sk3Tb`, `p9_sk4T`) | **both to the end** (1002, 1119; every cell) | **won 4 of 4, 3 deathless; 0badf00d ELWEN and DORN dead: the original's result seed for seed** |
| 4:2 3,11 (`p8_pd1T`, `p8_pd2T`) | seed 1 **to the end** (4839, every cell); seed 2 to 2506 of 3620 (GRISHNAK's to-hit at 2507: Combat's open item) | **won 3 of 4, every win with deaths, member for member as the original** (BRAM, DORN / BRAM, CEDRIC / ARN, BRAM, ELWEN, LIRA; 0badf00d lost) |
| 2:20 0,14 (`p8_kt2T`) | **draws identical to the end** (2556); positions of 3 figures differ in the record (below) | (not rated: both won before) |

`p8_kt2T`'s positions: figures 8, 9 and 11 in the original's record step back and forth (27,11 26,11 27,11 26,11 25,10
...), ours' go straight (27,11 26,11 25,10 ...), ending on the same cells; the draws are identical, so it's likely how
the original's trace records a move (figure redrawn on its old cell), not a rule. To Combat as a note, not gate. The
"end differs: ours ASKED CONTINUE BATTLE" line in every cmpdraws output is the replay's `fightend` key, as before.

**Showcase item 6** (`.lab/showcase/player/`, README.txt there): the Player driving the original (Podol Plaza's goblins,
379 s, lossless 640x400, recorded from the save's load: no title screens), its own log as a terminal at the same
pace, and a morning summary. Lab `p10/film.sh` (a Player run filmed), `p10/logtty.py`, `p10/termvid.py` (main's).
**Fight count fixed:** with every member already on QUICK the original shows no combat menu, so the count missed
those fights (the goblins: 1 of 4); a fight is now also counted at a CONTINUE BATTLE with no menu seen.

**TAKE in the original** (lab, p10t2-p10t5, Podol Plaza's goblin treasure, c24f's party; `loot.py`):
- The loot: the far pointer **DS:0x6810** to a list of 63-byte item records (next at +42; ours' `game_item.gd`
  layout), in the ITEMS screen's order. The name is a display cache without the plus (a Long Sword +1 shows as
  LONG SWORD; +50 holds the 1, the price 2000). A member's items: the far pointer at **record +0xC8** (+0xCC, +0xD0,
  +0xD4 look like the readied weapon, shield and armour).
- **Who takes: the selected member, the far pointer DS:0x5D92.** End / Home on the treasure menu (VIEW TAKE POOL
  ... EXIT) and on TAKE: MONEY ITEMS EXIT select the next / previous member (Player 4 judged by the screen's light,
  which doesn't show it). With coins left T opens TAKE: MONEY ITEMS EXIT; with none, T goes straight to the list.
- On the list (`LOOT`, row 1; items from row 4, the lit one white; `ITEMS: TAKE EXIT`): T gives the lit item to the
  selected member (appended to their list); the light stays on its row (the next item); End / Home move it and
  wrap. **A 17th item, or one over the load, is refused with the screen unchanged** (no message seen, game speed 0).
  Not yet seen: a list longer than the screen (the policy stops there).
- **Policy** `default treasure take` (plans.py): SHARE the coins, then main's bot's rule (`_worth_taking`: magic,
  quest types 74/75/82/91, the loot words, or plain gear priced 20+ and weighing 400 or less), handed round the party
  in turn, skipping a member with 16 items, at 0 HP, or who was refused that item. p10t5: 13 items taken (the Mace left: 3 gp), 9 refusals
  passed on (ARN and LIRA were over their load), then EXIT, the plan to its end.

**The wilderness bands** (lab, p1d/exit on 7:26; `p10/wild.py`): the view **DS:0x49FA = 2-4** on the bands (6:25,
7:26, 8:27; 1 in a 3D area); the band's square is **ECL 0x49C3 / 0x49C4** (ours' OVERLAND_X/Y), x from the band's
left edge (7:26 shows x + 13 on screen: 12,27 -> "25,27"); the 3D square stays put, the facing DS:0x6AAF follows the
last arrow; each arrow moves that way, no turning; a square it can't enter leaves the party where it stands.
`player.py where()` reads the band's square there, `step` sends the arrow, and `walk x,y` on a band goes the longer
axis first and the other when a step is refused (no band map in the tools yet), stopping when both are. p10b1
(walks and a checkpoint saved on the band) and p10b2 (11,26 refused, around by 12,27; 12,26 is the city's north edge
menu: a plan answer).

Lab: `p10/` (film.sh, logtty.py, termvid.py, findlists.py, memitems.py, selptr.py, wild.py, band*.plan,
gob_take*.plan, rates.sh), logs `p10*`.

## Player 11 (2026-11-16): showcase item 6 re-shot, the monotonic clock, 4:2 seed 2 to the end, TAKE against ours

**Showcase item 6 re-shot** (`.lab/showcase/player/`, README.txt there). p10f1 showed AC 60 for six members: its
start save `p2start/1-18_podol` (15 Nov 12:26) predates main's save-writer fix (6a8fd16), so the records' combat
cache (0x110-0x11C; the AC at 0x111) was 0, which the original shows as AC 60. The new start save
`p2start/1-18_podol_p11` (`p2/mkorig.sh p2/c24f/bot_podol.cfg`, today's code) shows ARN -1, BRAM -1, CEDRIC -1, ELWEN -1,
LIRA -2, DORN 0, DIRTEN 5 in the original. With real armour the run goes differently: 158 keys, 2 fights (was 4),
DIRTEN falls in the first. Filmed as p11f2; p11f3 (unfilmed, same keys) gave the summary.

**Timing: the monotonic clock.** The Player's log times, its waits and the watchdog now use `time.monotonic()`
(WSL steps the wall clock: measured here as one ~1.95 s step back about every 30 s); the log's second line is
`CLOCK monotonic <t0>`. **ffmpeg 6.1's x11grab paces and stamps its frames on the wall clock** (the first take, p11f1,
came out 219.0 s for 232.9 s of play, freezing ~2 s at each step), so the lab films with `p11/moncap.py` (a grab at
start + k/30 on the monotonic clock; a late grab repeats the last frame for the slots it missed): p11f2 is 7012 frames
= 233.733 s for 233.726 s of play, 0 repeats; the log video starts at (capture start - CLOCK) = 0.072 s into the log.
The summary now names members lost since the start ("gone since the start: DIRTEN").

**4:2 seed 2468ace1 on Combat Chat 11's c433eed** (`p8_pd2T`, `SEGX="--ours-key=2:quickall --ours-key=2:fightend
--ours-key=2:tplog" p7/rerun1.sh`): **draws identical to the end (3620 of 3620), every figure's cells agree.**

**TAKE against ours** (p11t1: `p10/gob_take2.plan` from `p2start/1-18_podol_p11`, seed 12345678, traced; ours replays its
keys, `segment.py p11t1 entry end --tplog`; ours' state just after the treasure: lab `p11/takecmp.py`, screens
`p11/oshot/`). The original took 13 items, refused 9 (as p10t5). Draws match to 2520 of the goblins' fight and the
script dice after it; then:
- **The original drops DIRTEN after the first fight and puts his items in the treasure**; ours keeps him in the party
  at 0 HP (status 4, shown red) with his 16 items. The party in the original then takes some of them back (a Long Bow,
  two Composite Short Bows, Scale Mail, Chain Mail, a Bastard Sword). Draw 2521 (the next encounter's script die,
  OVR:03cc4) is d16 in the original, Random(17) in ours: likely the party's size (6 against 7). To Combat (Requests).
- **Ours' T after SHARE opens TAKE: MONEY ITEMS EXIT**; the original, with no coins left, goes straight to the list,
  so the original's keys take nothing in ours. Likely a result of the above (ours shares among 7; a remainder stays in
  the pool): recheck once DIRTEN's rule matches. Ours' "X TAKES THE Y." / "OVERLOADED" texts are not reached by these
  keys: a TAKE check item for item waits for that.

Lab: `p11/` (film.sh, moncap.py, logtty.py with an offset, termvid.py, takecmp.py, ac.plan, oshot/), logs `p11*`.

## Player 12 (2026-11-16): Pool's full run, shape (c)/(a): segment 1 matches; segment 2 blocked by the heal gap

The Lead (design office) chose **(c), starting with (a)**: segments between c34d's checkpoints, the original playing
main's plan from each checkpoint (written in the original's format, `p2/mkorig.sh`) to the next, end states compared.

**New plan lines** (plans.py; all three are main's bot's own actions turned into keys):
- `buy <m> <item> | ...` (main's `shop` list without the door; one line per visit): the shop's list is the loot
  pointer DS:0x6810 (arms and armour: 57 items), the buyer DS:0x5D92 (End / Home on BUY VIEW POOL); on the list
  End / Home move the light, NEXT / PREV page. **POOL before every purchase** (ours' bot does); at the end the pool's
  coins are TAKEn back by the last buyer (SELECT TYPE OF COIN, the amount typed), as ours' POOL leaves them.
- `readyall` (main's bot's `_ready_all` after a shop): each member VIEW, ITEMS, READY every item showing NO, one try.
- `memorize <NAME> <spell>, ... | ...` (main's bot's `_pick_spells` at the inn): at the next camp, MAGIC, MEMORIZE,
  each spell lit and M, EXIT, YES; then REST for the time the original offers, EXIT.

**Segment 1, start -> shopped** (`plans/p12_c34d_01_shopped.plan`, run p12a6; lab `p12/cpdiff.sh` = main's
statediff.gd between ours' checkpoint and the original's): **one difference: the clock, 06:04 against ours' 06:00**
(the Player's own route reaches the inn at 01:04; both rest the 5:00 the memorizing needs). Items, readied flags
(LIRA's Short Bow stays NO in both), coins (DORN 3 gp 8 pp in both), HP and every script flag agree.

Found on the way:
- **ours' save writer leaves a 0-byte `CHRDAT<x><n>.ITM` (and .SPC) for a member with none; the original loads a
  0-byte .ITM as one garbage readied item** ("YES 254 PASSS"; the sheet then shows THAC0 148, ENCUMBRANCE 60420, DAMAGE
  0D0-128, and purchases are refused: overloaded). The original's own saves leave such files out (shipped save A).
  Lab workaround: `mkorig.sh` deletes 0-byte CHRDAT files. To main (Requests).
- **The shop's POOL differs**: ours hands every member's coins to the buyer; the original keeps them in the shop's
  pool (the menu then reads BUY VIEW TAKE POOL SHARE APPRAISE EXIT; leaving with coins in it asks "YOU HAVE LEFT SOME
  MONEY HERE. DO YOU WANT TO GO BACK AND GET YOUR MONEY"). To Combat (screens).
- The original lists memorized spells sorted (BLESS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS); ours keeps the bot's
  order ([3, 3, 1]). Not compared by statediff; noted only.
- New Phlan's inn (event 9) does nothing while ECL 0x4A07 = 1 (set by paying, cleared by a plain square's event):
  a second inn visit needs a step off and back.

**Segment 2, shopped -> slums** (`plans/p12_c34d_02_slums_a.plan`, run p12b1, traced): main's `explore` is the bot's
own code (event order by odds, rests and Cure Light Wounds in camp, inn trips, trades), not keys, and ours' bot draws
Godot's dice, not the original's, so the two runs part at the first fight; an end state can only agree on flags.
**Lane decision:** the original follows the bot's event order taken from c34d's log (lab `p12/botorder.py <from> <to>`),
with the Player's own fight (QUICK), TAKE and heal rules; ours then replays the original's keys from the same checkpoint
and seed (segment.py, draw for draw and statediff), and the flags are checked against ours' next checkpoint.
First pass: 3 fights won (event 2's goblins at 10,1, 8,2, 3,4), then **stopped: no route 1,7 -> 1,5** (event 14 is
reached only across a square of an event the walk excludes); the party was down to ARN 8/14, BRAM 9/14, CEDRIC 4/10,
ELWEN 5/9, LIRA 2/9, DORN 7/10. **Gaps before segment 2 can run:** (1) a heal step (camp MAGIC CAST Cure Light Wounds on
the lowest, then REST to memorize again, as the bot's `_heal`; the inn when spells are out); (2) the walks' crossing
rules as the bot's tour (which events it may cross); (3) segment.py keeping camp keys (MAGIC/MEMORIZE/REST/CAST change
state) so ours replays them. Segment 1 can't be replayed in ours for the same reason (3).

Lab: `p12/` (seg01.plan, seg02a.plan, cpdiff.sh, cfgparty.py: ours' checkpoint's members, botorder.py, lit.py,
find.py, scr.py: probes), saves `p2start/c34d_start`, `c34d_start_noitm`, `c34d_shopped`, runs `p12a6` (segment 1),
`p12b1` (segment 2's first pass), logs `p12*`.

## Player 13 (2026-11-16): segment 2's three gaps closed; segment 2 runs to event 3; segment 1 in ours parts at the shop

**Lead's item 2:** main's chat 41 (addbfc7) writes no empty `.ITM`/`.SPC`; lab `p2/mkorig.sh` no longer deletes 0-byte
files. A fresh start save (`p2start/c34d_start13`, no 0-byte files) loads clean: segment 1 rerun from it (p13a1)
matches ours' `shopped` as p12a6 did (statediff: only the clock, 06:04 against 06:00).

**New plan lines and tools** (plans.py, segment.py):
- `heal` (main's bot's `_heal_if_low` / `_heal`, camp areas): if a member is below half HP or not OKAY: ENCAMP; every
  memorized Cure Light Wounds cast on the most hurt (4+ HP missing; MAGIC, CAST, the CHOOSE SPELL list, CAST SPELL ON
  WHOM with End / Home and S); the bot's picks MEMORIZEd in the free level-1 slots (clerics CLW, CLW, Bless; magic-users
  Sleep, Magic Missile, if in the book); REST for the time offered; in rounds while cures heal, then rests of
  min(most missing HP, 10) days (REST: DAYS is Y, HOURS H, MINS M, INC / DEC). A member dead stops the run (death rule).
  An interrupted rest is fought out and the heal goes on (the bot walks to the inn there; noted, not copied).
  Probed in the original first: learning spells are id | 0x80 in record bytes 0x17-0x2B; the memorize list shows CAN
  MEMORIZE: CLERIC SPELLS: n; a rest ends on the CAMP menu.
- `walk x,y avoid 9,12,16`: the route crosses every event square but those, as the bot's tour (main.gd `_find_path`
  walks round only `explore`'s left-out events). Player 12's 1,7 -> 1,5 dead end came from also avoiding the bot's
  odds-deferred events (13 15 20).
- `answer <words>|type:<WORD>`: a typed answer (the Rope Guild booth's OHLO).
- TAKE pages a loot list longer than the screen: 19 rows a page, ITEMS: TAKE NEXT [PREV] EXIT; a 37-item pile's second
  page shows its last 19 items (overlapping). The window is found from the rows' names (counts like "10 ARROWS"
  stripped on both sides).
- segment.py keeps the heal's and memorize's camp keys (only a checkpoint's camp keys are left out), adds ours' waits
  for each REST's length, clears slot F before installing (an older save's .ITM/.SPC were loaded with a new .SAV), and
  `segment.py <run> begin <to> --start=<p2start save>` replays from a run's own start.

**Segment 2 (shopped -> slums)**, `p13/seg02b.plan` (the bot's event order 2 4 5 8 7 14 17 18 21 11 10 6 1 3 19, heal
after each), traced: p13b5 won 15 fights on QUICK with 7 heals (every heal back to full HP, no rest interrupted), and
stopped at event 3's commission menu (ACCEPT THE COMMISSION / REJECT IT: answer fixed to ACCEPT). p13b6 (with
checkpoints `s2a` before event 3 and `s2b` before 19) was running when the chat ended.

**Segment 1 replayed in ours** (`segment.py p13a1 begin shopped --start=c34d_start13`): ours stays in the shop. **First
difference: on the shop's item list NEXT / PREV keep the light on its screen row in the original** (Long Sword lit on
row 19, NEXT, one End lights Banded Mail on row 20); **ours puts the light on the page's top row**
(`shop_screen.gd` `_page`: `_cursor = _top`), so the same keys buy a Voulge. With that changed in the lab's copy only,
ours buys Banded Mail; a second difference remains around the pool's TAKE and EXIT (original keys 220-227: ours'
pool after the purchases was 2 gp 64 pp against the original's 3 gp 9 pp before the patch; not yet rechecked).
Request to Combat (board).

Lab: `p13/` (seg02b.plan, heal_test.plan, idle.plan, sethp.py: probe HP in memory, align.py: a segment's ours lines
next to the original's keys, oursat.py: ours' screens after chosen keys), saves `p2start/c34d_start13`,
`c34d_shopped13`, runs `p13a1` (segment 1), `p13h1` (heal probe), `p13b1`-`p13b6` (segment 2).

## Player 14 (2026-11-16): p13b6's loss explained (the route); the inn trip; segment 1 in ours matches with two shop fixes

**Why p13b6's party died at 14,10 (queue item 1): the route, not the dice.** The walk to event 3's square 11,9 went
through 13,10, event 3's door: PICK, the commission (TALK, SLY, ACCEPT), and then the event puts the party back on
14,10 facing E. The walker turned round and tried the same step ~30 times; each try rolled the Slums' encounters, and
the party, at 3 of 6 standing after fight 16, fought on until it was destroyed. Main's bot's tour refuses such a step
(main.gd `_tour`, `_refused`: "the square ahead turned the party back"), finds no other way to 11,9 and counts the
event visited; it also stops a tour after a fight that leaves the party hurt (bot.gd `_hurt`, then `_prepare`), and
walks to the inn when a camp's rest is interrupted (`_heal` → `_rest_at_inn`).

**New in the tools (plans.py, segment.py):**
- Walks: a step the square's script turns back (the party on the same square, facing elsewhere) is refused for the
  rest of the run and walked round; a walk to an event whose square turned the party back, with no way on, is done.
  A fight on a walk that leaves the party hurt (bot.gd `_hurt`: someone unconscious or dying, or the standing members
  under 60% of their HP) inserts a heal of anyone hurt (`heal (after a fight)`) before the walk goes on.
- `inntrip` ... `inntrip end` and `innheal`: an interrupted rest inserts the plan's trip to the inn (2:20: walk to
  15,4, step E; 3:0: walk to the inn at 4,12, TO REST HERE YES, the payer `@platinum` as the bot, the heal in the
  inn's camp; walk to 0,4, step W). The bot's tour back to the square it left is left out (the plan's next walk
  routes from where the party comes back in). `plans/p14_c34d_02_slums_c.plan` (lab `p14/seg02c.plan`).
- The stall guard (no goal in 300 keys) counts from an inserted heal or trip.
- segment.py: ours' waits after a REST also cover each spell being memorized (ours holds each HAS MEMORIZED line for
  the game speed x 225 ms with the rest's clock paused; p13a1's inn REST was still running at F2).

**Seeds:** a run resumed from a checkpoint with the same seed and keys can replay the original's dice exactly (p14b4
from p14b3's `s2b`: the same seed at every step, the same fight at 6,14), though not always (p14b1 and p14b2, both
from `s2a` with one seed, parted in their first fight). A "reload" after a loss therefore takes another seed (the
bot's reload meets new dice because the clock has moved on).

**Queue item 1, segment 2 to `slums`:** from `s2a` with the new rules: p14b1 stopped on the stall guard (fixed), p14b2
on 5 interrupted rests at 14,10 (before the inn trip existed). **p14b3** made the inn trip (New Phlan's inn, healed to
full, back by 0,4 W) and saved `s2b` (2:20 15,4 W), then was destroyed at 6,14 S (a 20-figure encounter in event 18's
southern streets, the only route to event 19); p14b4 (same seed) met the same fight; p14b5 (seed 2468ace1) lost ELWEN
there (death rule); **p14b6 (seed 12345678) reached `slums`** (2:20 15,12 E, two fights, a heal). At level 1 that
stretch is the dice: c34d's bot crossed it without a fight. Its flags against c34d's bot's `bot_slums.cfg`
(`p12/cpdiff.sh`): the same but counters 4A80 (13/15) and 4ABB (19/21), 4A16 (35/0), the 4AFA-4AFF words, the day,
and the party's XP, coins and loot (other fights).

**Segment 2 in ours (p13b5 replayed, `--tplog`): parts at draw 27 of 44733, the locked door's PICK** at 2:20 10,2 N
(→ 10,1, event 2): the original rolls a d100 for each of the six members (OVR:16be3), the lock opens and event 2's
fight begins; ours draws nothing from the game's dice (main.gd `_door_choice` "P" rolls `_door_rng`, its own
generator, and stops at the first success) and the party stays on 10,2. Request to main (board). The p14b6 replay
(`segment.py p14b6 begin slums --start=p14b3_s2b --tplog`) waits for that fix.

**Queue item 2, segment 1 in ours: matches but for the clock** with two lab-only patches of `shop_screen.gd`: NEXT /
PREV keep the light's row (Player 13's request), and **BUY opens the item list at its top again** (ours reopened it
where the last purchase left it: the last page, Shield lit, no NEXT; the original's NEXT + End keys then reach other
items, and ours' pool held GOLD 4 PLATINUM 58 against the original's 3 gold 9 platinum). With both, all 416 keys
follow the original square for square and statediff shows only the clock (ours 05:49, the original 06:04). Added to
the board request to Combat.

**Lead's item 3:** no fight compared to its end this chat (the segment 2 replay parted before its first fight).

Lab: `p14/` (q.sh: a queue run with player.py args such as `--after`; seg02c.plan), saves `p2start/p13b6_s2a`,
`p2start/p14b3_s2b`, runs p14b1-p14b6, ours' replays `logs/p14_*.out`, screens `p14/*.png`.

## Player 15 (2026-11-16): segment 1 checked on Combat's BUY fix; the inn's rest time; `prepare`; segment 3 to `slums2`

**Queue item 1 (segment 2 in ours) still waits:** main's `_door_choice` "P" still rolls `_door_rng` (origin/main
a0ea85d), so the replay parts at segment 2's first PICK as before.

**Queue item 2, segment 1 in ours:** Combat's BUY fix (867d3b1, "BUY opens the item list at its top") is on the
`combat-lane` branch, **not on origin/main yet**. On origin/main alone segment 1 still parts at key 64 (BRAM's BUY:
the list on its last page, Shield lit), ours' pool holds GOLD 4 PLATINUM 58 and the shop's last EXIT (key 230)
leaves the party in the shop. With 867d3b1 applied to the lab's copy only, **all 416 keys follow the original and
statediff shows only the clock** (3 differences: ours 05:49, the original 06:04). **The clock is the inn's REST
TIME:** after the same MEMORIZE (CEDRIC Cure Light Wounds x2, Bless; ELWEN Cure Light Wounds x2, Bless, Sleep;
LIRA Sleep) the original offers 00:05:00 (p13a1.log key #415), ours 00:04:45 (ours' screen at key 414:
`p13/oursat.py <seg txt> 414`). Both games arrive at 01:04. The original's offers fit "4 hours plus 15 minutes a
spell being memorized, the member with the most": ELWEN's four = 5:00 (ours counts three: her magic-user spell left
out?); p15c7's CEDRIC with two cures = 4:30. Request to Combat (board).

**New in the tools (plans.py):**
- `prepare`: main's bot's `_prepare` before each event of an `explore` (bot.gd: `_pick_spells` fills the free slots,
  `_memorize` rests for them, then `_heal`): camp, MEMORIZE the bot's picks in every free slot, REST for the time
  offered, and the heal of anyone hurt; nothing when no slot is free and nobody is hurt. Without it the party walked
  into event 9's 30-figure fight with its Sleep spells spent (p15c1, p15c2: lost at 3,3).
- The heal inserted after a fight on a walk that leaves the party hurt is now that `prepare` (the bot's stop on the
  way calls `_prepare`, which memorizes too).
- `innheal` always runs through the camp (memorize, then leave), whether or not anyone is hurt (the inn's camp is
  already open after TO REST HERE).
- Known gap: right after a cure in the inn's camp the cure's slot isn't seen free until the next camp, so the
  memorizing waits for the next `prepare` (one camp rest more than the bot).

**Queue item 5, segment 3 (slums -> slums2): reached** (p15c5 to `s3t`, p15c6 from `s3t`; plan
`plans/p15_c34d_03_slums2.plan`, lab `p15/seg03.plan`). The bot's order (`p12/botorder.py slums slums2`): a town
trip (out by 15,4: the only way from 15,12 is through event 18's southern streets, so the next walks start in the
north), explore 16 touring events 2 4 5 8 9 7 14 17 18 21 12 with `prepare` before each, `heal` after; the training
trip to the clerics' hall (3:11 6,0 W, Player 3's keys), the inn, back to 15,12 (event 19). **Walks avoid only
explore's left-out event (16)**: main.gd `_find_path` doesn't avoid the deferred ones (13 15 20; with them avoided
1,7 -> 1,5 had no route, p15c4). Left out: the clerk, temple and shop of the town trips (no gem-sale tool), the
second town trip (an inn rest) and the re-tour of 1 6 11 10 3. Losses: p15c1 (seed 12345678) and p15c2 (2468ace1)
at 3,3 (event 9, no `prepare` yet); p15c3 (87654321) a death in a 25-figure fight on the southern streets (before the
town trip was put back); p15c4 (13572468) stopped on 1,7 -> 1,5 (fixed); **p15c5 (13572468)**: 3 fights won, nobody
down, `s3a` (2:20 0,0 W) and `s3t` (3:11 5,0 W; nobody had the experience to train: the bot had one more fight and
trained CEDRIC); **p15c6** (24681357, `--after=s3t`, the halls' walk out needs `through 9,10,11,25`) to `slums2`
(2:20 15,12 E). Against c34d's bot's `bot_slums2.cfg` (`p12/cpdiff.sh`): the flags the same but the counters 4A80
(15/16) and 4ABB (22/24), **4A81 (250/255: the bot fought the goblin guards' group, the original's walks never met
it)** and 4AFA-4AFF; the party still level 1 (the bot's ARN 26 HP), coins (no gem sale, no pooling) and loot.

**Segment 3's town trip again, as the bot's (the party reached `slums2` at level 1 above; c34d's bot had sold its
gems for 19511 gold and trained ARN, BRAM 2, CEDRIC 3, DORN 1/2):** new in plans.py:
- `sell gems [share]`: at the next shop visit every member's gems and jewellery (record 0x92 / 0x94) APPRAISEd and
  SOLD (the original: APPRAISE: GEMS JEWELRY EXIT, a word dropped when none is left; "THE GEM IS VALUED AT 500 GP."
  over "YOU CAN : SELL", no KEEP); `share`: then everyone's coins POOLed and SHAREd, the Player's way to fund each
  trainee (main's bot moves the coins itself, bot.gd `_fund`, which the original has no key for).
- `innwait`: `innheal`, then from hour 14 (0x49C9) a rest in the inn's camp till midnight (bot.gd `_wait_for_day`:
  New Phlan locks its shop, City Hall and halls from hour 14; p15d1 met "THE DOOR IS LOCKED. DO YOU WANT TO BREAK
  IN?" at the arms shop at 16:00).
- The inn's camp, opened before the walk sees the inn's square, now carries the `prepare` / `innwait` flags (it was
  a plain heal: the "cure slot not seen free" gap above).
- The halls are on New Phlan's map (GEO3 block 0 events): 10 (6,1 6,2), 11 (6,0), 12 clerics (5,0), 13 magic-users
  (7,0), 14 corridor, 15 (8,1), 16 fighters (8,0), 17, 18; walks between halls need them in `through`. One
  `answer CHOOSE A FUNCTION|seq:<name>:...` per hall visit (a hall may ask twice: keep spares).
Plan `p15/seg03t.plan` (from `s3a`): the inn till midnight, the arms shop (sell, pool, share: each member ~331
platinum), the fighters', clerics', magic-users' and thieves' halls, the inn, back to 15,12.
**p15d8 (seed 11223344, `--after=s3a` from p15c5's `s3a`) reached `slums2` trained:** ARN 2 (25 HP), BRAM 2 (24),
CEDRIC 2 (18), DORN 1/2 (15); c34d's bot: the same but CEDRIC 3. Save `p2start/p15d8_slums2`; plan
`plans/p15_c34d_03_slums2_train.plan`. (p15d1-p15d7: the locked shop, the halls' routes, the sale screens, the answers.)

**Segment 3 in ours:** it has PICKs too (p15c5's first at key 55), so it waits for main's fix like segment 2; its
first fights come before the first PICK (p15c7, a traced rerun: below).

**Lead's item 4 (a fight ours ends on its last kill while the original plays the round out):** Tyranthraxus alone
(Combat Chat 8, regress.sh `orig_B_tyr1/2`): the original's traces `logs/p5_dragon1T.trace.txt` /
`p5_dragon2T.trace.txt` go on after his fall (draws 1274-1305 / 1043-1062: the round's rest), ours ends the fight
at once. Named to main on the board (Findings).

Lab: `p15/` (seg03.plan, screens `c_*.png`, `d_*.png`, `r_414.png`/`r_415.png` (ours' REST TIME), segment 1's
replay on 867d3b1 `p13a1.seg_combat867.txt`), saves `p2start/p14b6_slums`, `p2start/p15c5_s3a`, `p2start/p15c5_s3t`,
runs p15c1-p15c7.

**Segment 4 (slums2 -> sokal0): reached** (p15e3, seed 55667788, from `p2start/p15d8_slums2`; plan
`plans/p15_c34d_04_sokal0.plan`). The bot's order: the tours 14,11 and 11,9 (Ohlo at 13,10: "GIVE ME THE POTION
AND YOU WILL BE REWARDED": GIVE, main's plan's Ohlo's errand; the bot's run met only the locked door there), the
inn (`innwait`: before hour 14, no wait), the harbor master (11,1), then 14,1 and a step E onto the pier's end (a
walk onto 15,1 ends in 4:21 and the walk stops: "in area 4:21, not 3:0"). Sokal Keep's gate 4:21 8,14 N, no
encounter on arrival (the bot fought five there: undead, zombies). Against `bot_sokal0.cfg`: the counters 4A80
(15/16), 4ABB (23/24), the arrival fights' 4A03-4A0E (the bot's 4A0E 255), 49F0/49F1, XP and HP (CEDRIC 2 against
the bot's 3). Save `p2start/p15e3_sokal0`. (p15e1/p15e2: Ohlo's GIVE; the walk onto the boat.)
- `walk x,y avoid 99` for a walk that crosses every event (an `explore` with nothing left out): `avoid 0` avoids
  every plain square (event 0).

**Segment 5 (sokal0 -> sokal, Sokal Keep), open.** Plan `plans/p15_c34d_05_sokal.plan` (lab `p15/seg05.plan`): the
bot's event order 13 14 17 10 20 9 11 3 7 16 12 6 15 4 2 1 8 5, `prepare` / `heal` round each, checkpoints
`s5c13` (after 15,1), `s5c9`, `s5a`, `s5c16`, `s5c4`; answers A PALE FORM RISES -> PARLAY (main's `parley` line),
DO YOU TAKE IT -> YES (event 17's armour stands, the bot's choice). So far: p15f1-f3 (plan fixes: `avoid 99`, the
armour's answer), **p15f4 and p15f7 destroyed in event 9 at 7,4** ("A LARGE FORCE OF ORCS AND HOBGOBLINS": 56
figures; c34d's bot won it with CEDRIC at level 3 and casting), **p15f5, p15f6, p15f8 lost in the rest fights at
15,1** (the `prepare` after the two fights on the way there: four interruptions in five rests, undead). The rest
odds are the original's in ours too (p15f6 replayed: the same dice and interruptions, to draw 2935).
- **MAGIC (Player 15):** the original's QUICK members cast only after Alt-M (MAGIC ON, off at every fight's start,
  GAME.OVR 0xE457); the Player's fights so far all ran with MAGIC OFF (no Sleep), while main's bot casts. New:
  `OP_MAGIC=1` (game.py) presses Alt-M once a fight, at its first computer turn (the original polling the keyboard
  at a site that is no input screen, with monsters in the figure list), logged `MAGIC alt+m`; segment.py turns that
  line into ours' `magic` key. From p15f8 on, Sokal runs use it.
- **segment.py, fights with no combat menu:** the original's all-QUICK fights take no key, so nothing made ours wait
  for their end; the CONTINUE BATTLE `n` and the Enter after it reached ours mid-fight and were lost (p15f6: ours
  then took a later `y` as CONTINUE BATTLE YES). Now each "fight N ended" note inserts `fightend` (ours waits for the
  fight's end or its CONTINUE BATTLE). p15f6's replay went from draw 2179 to 2935.
- **Fights compared in ours:** p15c7 (segment 3's kobolds) matches to 876 (ARN's long sword: the original 2d4,
  ours d8 against a kobold; zombies 2d4 in both); p15f6 (Sokal's rest fights) to 2935 (a member at 0 HP: one more
  "who acts next" d100 in the original). Both to Combat (board).
- **A start save names its own character files.** SAVGAMx.DAT holds the party's file names (`CHRDATH1`-`6` at
  offset 12810 for a checkpoint written to slot H). The lab's `p2/useslot.sh` renames a start to slot I, but the
  original then reads `CHRDATH*` from the game folder: the characters of the last checkpoint written (p15f12 and
  p15f13 loaded `s5c13` with p15f11's dead DORN). The lab's `p14/q.sh` now also copies the start under its own names.
  Earlier runs that loaded another checkpoint's characters: p15d1-p15d8 (from `s3a`, slot H then held p15c6's
  `slums2`: the same party, no fight or training between, so likely no difference); the p15e and p15f runs read their
  own. Player 14's reloads should be checked the same way (p14b4-p14b6 from `s2b`).
- **Resting in Sokal Keep:** every camp so far (15,1 five times, 13,0 once) was interrupted four times; four of the
  15,1 camps ended with a death. The bot's c34d rested 11 times there with one interruption. Not a rule difference:
  p15f6 replayed in ours draws the same rest checks and the same interruptions. The plan drops the camp on 15,1.
- **Event 9 (7,4), the orcs and hobgoblins (56 figures), five losses:** p15f4 and p15f7 (no magic), p15f9 (Alt-M at
  EXE:08abd, before the fight's own reset: now only at OVR sites), p15f14 (from the camp-free plan, the checkpoint
  `s5pre9` at full HP and spells just before it, MAGIC ON), p15f15 (from `s5pre9`, traced). c34d's bot won it in ours
  with its own tactics (`smartquick`) and CEDRIC 3. Ours replaying p15f15 (`OP_SEG_TIMEOUT=600`) matches to draw
  1031 and then logs no more draws although its fight goes on to round 16 (the tplog lines stop after the last
  `tplog` key: inconclusive; rerun with a longer `OP_SEG_TIMEOUT` and a `tplog` after `fightend`). Lab script
  `p15/oursfight.py` (ours from a Player save, all on QUICK + magic, several seeds; ~12 minutes a seed): **ours from
  `s5pre9`: seed 11111111 won after 22 rounds with BRAM alone standing (LIRA, CEDRIC, DORN, ELWEN dying, ARN down:
  a loss under the death rule), seed 22222222 the whole party down in 7 rounds.** The original at event 9 in all, 10 tries:
  8 wipes, 2 wins each with a member dead (p15f17, p15f20). So ours' QUICK fares as the original's: no rule difference
  seen; c34d's bot won with its own tactics (`smartquick`, which the original doesn't have). **Decision (lane):** the
  Player's run defers event 9 until the party is stronger (as the plan defers the Slums' trolls to level 3), and logs
  the departure from c34d's order. Events 11 (7,6) and 12 (7,10, the pale form: Ferran Martinez and the library's
  word) are reached only across event 9's squares, so they wait too. Plan `p15/seg05b.plan` (repo
  `plans/p15_c34d_05b_sokal_part.plan`): from `s5pre9` the other events, ending at checkpoint `s5b`.
  **p15g1/p15g2 reached `s5b`** (4:21 2,8 E, nobody lost; p15g2 from p15g1's `s5c4` with event 1's TALK and NICE as
  the bot: the plan's ATTACK|LEAVE had taken LEAVE on that menu). Against the bot's `bot_sokal.cfg`: the counters,
  and the deferred events' flags 4A05 (0/1), 4A26 (0/255), 4AA7 (0/254), 4AD7 (0/255). Save `p2start/p15g2_s5b`.
  segment.py now also puts `fightend` after a wipe (it had only "fight N ended").
- **Queue item 3 (the fallen NPC), rechecked** on origin/main 00e56ab (Combat Chat 16): `segment.py p11t1 entry end
  --tplog`: draws identical to the original's, all 5974 (`logs/p11t1.cmpdraws15b.txt`; was 3613 at 747cb9e).

Lab (Player 15): `p15/` (seg03.plan, seg03t.plan, seg04.plan, seg05.plan, oursfight.py, tries.sh, screens), the lab's
`p14/q.sh` (copies a start under its own names too), saves `p2start/p14b6_slums`, `p15c5_s3a`, `p15c5_s3t`,
`p15d8_slums2`, `p15e3_sokal0`, `p15f4_s5c13`, `p15f14_s5pre9`; runs p15c1-c7, p15d1-d8, p15e1-e3, p15f1-f17.

**Segment 6, part a (s5b -> s6t): reached** (p15h6, seed 20202020, from `p2start/p15g2_s5b`; plan
`plans/p15_c34d_06a_town.plan`): the boat back (a walk onto Sokal's 7,15, then a step S: TAKE A BOAT BACK TO PHLAN
YES), the walk from the pier crosses the temple of Tyr (3:0 event 6 at 11,3; no route round it): DO YOU SEEK
HEALING YES, then the temple's HEAL VIEW POOL APPRAISE EXIT: EXIT (the bot's "leaving temple"; NO puts the party
back on 11,2 and the walker, whose refusal rule only sees a turn on the same square, tried again: a gap to close),
the inn till midnight, the clerk, the sale with pool and share (each ~255 platinum), the four halls: **ARN 3, BRAM 3,
CEDRIC 3** (c34d's bot at `kuto`: ARN 3, BRAM 3, CEDRIC 4, ELWEN 2/2/1, LIRA 2/2, DORN 2/3). Save `p2start/p15h6_s6t`
(3:0 4,12, the inn). Part b, Kuto's Well (travel 8:29 by the Slums' 0,4 W, explore: CLIMB DOWN NO until no event is
left, NAILED SHUT YES, SURRENDER/FIGHT FIGHT, the catacombs), is for Player 16.

**Segment 5's deferred events at level 3** (plan `plans/p15_c34d_05r_sokal_rest.plan`, lab `p15/seg05r.plan`, from
`p2start/p15h6_s6t`: the pier, the boat, a walk to 7,2 that crosses event 9's squares, then 7,6 and 7,10, checkpoint
`sokal`): p15i1 (seed 30303030) **won event 9 with nobody dead** (ELWEN and LIRA unconscious) and then stopped on a
tool bug (an interrupted rest's MEMORIZE seen as a repeat: fixed, `memo_last` cleared on an interruption); p15i2
(the same seed: other dice) and p15i3 won it with members dead, as did p15i4, p15i5 and p15i6 (lab `p15/tries3.sh`): **at level 3, 6 tries: 1 win with
nobody dead, 5 with deaths** (at level 2: 8 wipes, 2 wins with a death in 10). No `sokal` checkpoint yet.

## Player 16 (2026-11-17): `sokal`; segment 6b, Kuto's Well and Norris (`s6k`); segment 7 (`slums3`); the secret door

**Queue items 1 and 2.** Main's PICK still rolls `_door_rng` (origin/main a19aed7): segments 2 and 3 in ours wait.
Combat's answers rerun on origin/main: **segment 1 in ours, 0 differences** (`segment.py p13a1 begin shopped
--start=c34d_start13`); **p15f6 matched to 5646** of 9841 on a19aed7 and, on Combat Chat 17's 9b677c8 (members down get squares too), **draws identical, all 9841**.

**Segment 5's deferred events: `sokal` reached** (plan `plans/p15_c34d_05r_sokal_rest.plan`, lab `p16/seg05r.plan`).
p16a1 (seed 40404041) lost a member in event 9; **p16a2 (40404042) won event 9 with nobody dead** (fight 6, 56
figures: CEDRIC and ELWEN down, healed) and went on to 7,10, where it typed the plan's old `OHLO` at the pale form's
WHAT DO YOU SAY (a leftover answer from the Slums); **p16b2** from p16a2's `s5r9` (after event 9) with `LUX` (main's
bot's word), then HAS THE CITY BEEN FREED: TELL (the truth): checkpoint `sokal` (4:21 7,10; save
`p2start/p16b2_sokal`). Event 9 at level 3 in all: 8 tries, 2 wins with nobody dead. Against c34d's `bot_sokal.cfg`
(`p12/cpdiff.sh`): the deferred events' flags now agree (4A05, 4A26, 4AA7, 4AD7); left: the clock, the counters 4A80
(15/16) and 4ABB (23/24), the arrival fights' 4A06-4A10 (the bot fought at the gate, the Player's walks met none
there), 49F0/49F1/4A18, 4AFA-4AFF; XP, HP, coins and items (the bot's party is ahead: its own fights).
- An hmenu's answer is one of its words (`answer HAS THE CITY BEEN FREED|TELL`, not `TELL THE TRUTH?`).

**Segment 6 part b, Kuto's Well: reached `s6k`** (plan `plans/p16_c34d_06b_kuto.plan`, lab `p16/seg06b.plan`, from
`p2start/p16b2_sokal`): the boat back, the town trip as part a's (nobody had the experience to train: checkpoint
`s6t2`), the Slums' 0,4 W, the well's events 5 1 17 16 2 3 18 4 19 21 22 with CLIMB DOWN NO and NAILED SHUT YES
(`s6well`, 4 fights, nobody down), down the rungs (the catacombs are GEO8 block 32; the area stays 8:29), events 9
6 7 14 8 15 10 11 (`s6pre12`), Norris the Gray (event 12; its squares 1,5 5,5 10,3: FIGHT), the hideout's rest, up
the rungs: `s6k` (8:29 7,7 N, everyone whole: ARN 37, BRAM 34, CEDRIC 25, ELWEN 9, LIRA 9, DORN 15; save
`p2start/p16d1_s6k`). Runs: p16c1 (seed 60606061) to `s6well`, then gave up the secret door after two bumps, walked
round and met Norris early (LIRA dead); p16c2 (20 bumps, traced: below); p16c3 (LOOK) to `s6pre12`, then Norris
killed three; **p16d1 (70707071, from `s6pre12`) beat Norris with nobody dead**, 1 try. Against c34d's
`bot_kuto.cfg` (taken after the bot's next town trip): the well's and Norris's flags agree (4A21-4A24, 4AA6/4AA7);
left: 4A0F, 4A12-4A14, 4A1F (Sokal Keep's, the bot's 0), 4A22, 4AB0, 4AC1, 4ADB, the counters.

New in plans.py (README of the format at its top):
- **The walker's gap closed:** a step that leaves the party on its square still facing the same way (the temple of
  Tyr's NO; a wall that looks open) is refused the third time running and walked round (`bumps <n>`: the n-th).
- `bumps <n> look`: a LOOK before each new try of such a step (a secret door: one LOOK found the catacombs' 5,8 N).
- `map 8:32`: the following walks' map when it isn't the area's own block (the catacombs).
- `answerfrom <words>|<choice>`: an answer that holds from that step of the plan on (CLIMB DOWN: NO, then YES).
- `cure` and `norest`: main's bot's `_prepare` where the plan's rest rule is the inn (Kuto's Well before Norris):
  the memorized cures in camp, no MEMORIZE or REST; `norest` makes the walks' stop after a fight that `cure`.

**In ours (segment.py, draws by cmpdraws.py):**
- **The catacombs' secret door (8:29, map 8:32, event 6 at 5,8), to main.** p16c3 (from `p2start/p16c1_s6well`,
  seed 60606063): draws 1-22 agree (the well's d11/d21, the arrow volley at 7,8, four d6 on reaching 5,8). The
  original rolls **eight** d6 there (OVR:03cc4; draws 19-26: 1 1 2 0 0 2 0 3) and the door stays shut; **ours
  stops at the fourth (the 0), prints YOU FIND A SECRET DOOR IN THE NORTH WALL and lets the party through.** The
  original then rolls eight more at the bump N (draws 27-34: **a blocked step runs the square's script again**;
  p16c2: 20 bumps, 160 d6, never found, zeros among them; ours draws none at a bump) and finds the door at the
  LOOK (five d6, 35-39). So without SEARCH or LOOK the original never finds it on a 0; ours does.
- **Norris's fight matches draw for draw** (p16d1 from `p2start/p16c3_s6pre12`, seed 70707071: 3110 draws, every
  figure's cells). After it, to Combat: **the LOOT list.** The original's ITEMS list pages (`ITEMS: TAKE NEXT EXIT`,
  then `TAKE PREV EXIT`; Chain Mail is its item 21, taken at row 24 after NEXT and 17 Ends); ours shows `ITEMS:
  TAKE EXIT` and scrolls, so the same keys took Studded Leather Armor (ours' screens `p16/t_15.png`, `t_32.png`,
  `t_55.png`). **And the lit member:** the original keeps the member lit on the treasure screen (4, ELWEN) into the
  walk and the camp (Home there lights CEDRIC); ours is back on ARN after the treasure (`p16/n_61.png`), so Home
  wraps to DORN (`n_77.png`) and MAGIC MEMORIZE does nothing: the replay parts there.

**Segment 7 (kuto -> slums3): reached `slums3`** (plan `plans/p16_c34d_07_slums3.plan`, lab `p16/seg07.plan`, from
`p2start/p16d1_s6k`): out of the well by 15,4 E, the Slums, the town trip (inn, sale, the halls: nobody had the
experience; `s7t`), back by 0,4 W, the bot's tour 2 4 5 8 9 7 13 14 15 16 17 18 with `prepare` / `heal` round each
and the walks going round event 20's squares (`avoid 20`), `s7pre20`, then **the trolls and ogres at 0,14 (event
20): won with nobody dead** (CEDRIC down, healed), checkpoint `slums3` (2:20 0,14 N; save `p2start/p16e2_slums3`).
p16e1 (seed 80808081) lost LIRA in event 15's fight at 3,11; **p16e2 (80808082) went through**, 3 fights. The party
is still ARN, BRAM, CEDRIC 3, ELWEN 1/1/1, LIRA 1/1, DORN 1/2 (c34d's bot there: CEDRIC 4, ELWEN 2/2/1, LIRA 2/2,
DORN 2/3: it had fought more). Against `bot_slums3.cfg`: 4ABB 254 against the bot's 255, 4A80 (15/18), 4A00,
4A0A/4A0B, 4A14, 4A17 (the Player's 255, the bot's 0), 4A97, 4A9B/4A9C (the bot's), 4AB0, 4AC1, the counters.
The plan now also checkpoints `s7a` (after 1,5) and `s7b` (after 6,10) for a reload.
- **The troll fight in ours: draw for draw, all 2445** (`segment.py p16e2 s7pre20 slums3 --tplog`; the trace cut at
  the checkpoint by `slicetrace.py logs/p16e2.trace.txt <segment txt> logs/p16e2.trace_s7pre20.txt`, new: cmpdraws.py
  lines up from draw 1, and a from-checkpoint segment starts mid-trace). One thing after the last draw: **the
  original's records show figure 9 moving twice more (23,9, then 24,10), ours ends the fight at the last draw**
  (the last draws are a round's "who acts next" for two ogres and four trolls; no draw follows in either): to
  Combat with the Lead's standing item (a fight ours ends while the original plays on). The replay then parts in the
  camp (the lit member after the treasure, as after Norris).

Lab: `p16/` (the plans, tries*.sh, slice.py, screens), saves `p2start/p16a2_s5r9`, `p16b2_sokal`, `p16c1_s6well`,
`p16c3_s6pre12`, `p16d1_s6norris`, `p16d1_s6k`, `p16e1_s7t`, `p16e2_s7pre20`, `p16e2_slums3`; runs p16a1-a2,
p16b1-b2, p16c1-c3, p16d1, p16e1-e2.

## Player 17 (2026-11-17): segment 2 in ours whole; segment 8 (`library`, the mirrors) and segment 9 (`podol`)

**Queue items 1 and 2 (reruns on main chat 48's and Combat Chat 18/19's fixes).**
- **Segment 2 in ours: 0 differences** (`segment.py p14b6 begin slums --start=p14b3_s2b --tplog`, statediff against
  the original's `slums`, on Combat Chat 19's 932a8a8). On Combat Chat 18's push the replay parted in the last camp:
  CEDRIC's CAST list read CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, BLESS (the record's order since Combat Chat 18, the
  last spell lit), so `c c` cast BLESS where the original cured. The original's saves show its slot rule: a cast
  spell's byte is cleared in place and MEMORIZE fills the free ones (ELWEN's start record 0x28-0x2B: BLESS, 0, CLW,
  CLW 21; at `slums` the gap holds the new CLW); Combat Chat 19's MEMORIZE sorted by id gives the original's list here.
  p14b6 has no trace, so statediff is the comparison. (p13b5 is main's chat 48 request to Combat: draw 2351.)
- **The catacombs' secret door** (main chat 48): `segment.py p16c3 begin s6pre12 --start=p16c1_s6well --tplog`: draws
  1-46 identical to the checkpoint (the trace's later draws are past it); statediff: the counters 4AFA/4AFB only.
- **The loot list and the lit member** (Combat Chat 19): p16d1 **draws identical, all 3122** (every figure's cells);
  statediff 5: the original asks DO YOU WANT TO CLIMB DOWN right after CLIMB UP THE RUNGS (8:29 7,7), ours doesn't, and
  the replay's `n` reached ours' walking screen, where **N sets the clock to 20:00 (a lab key left live in the
  release: to main, flagged to the Lead)**; the rest are the counters 4AFA/4AFB.
- **The troll fight's end** (Combat Chat 19: not a difference): p16e2 **draws identical, all 2460**, statediff 0; cmpdraws still
  lists figure 9's two extra positions in the original's records (no draw follows them).

**Segment 8 (slums3 -> library): reached `library`** (plan `plans/p17_c34d_08_library.plan`, lab `p17/seg08.plan`,
from `p2start/p16e2_slums3`): the town trip as segment 7's (the sale, the halls: ELWEN, LIRA and DORN trained:
`s8t`), **the shops: Brass Mirrors at 15,8** (CEDRIC, ELWEN, LIRA, DORN bought one; ARN and BRAM were refused, no gold
or a full pack: the tool notes it and goes on, as main's bot, whose six all said OVERLOADED in c34d), two 10 Arrow for
LIRA at 13,8, `readyall` after each (`s8shop`), out by 3:0 0,4 W, 2:20 0,4 W, the well's 11,15 S, then the bot's 20
events 73 9 7 6 10 15 14 18 11 12 13 16 74 8 1 5 3 17 4 2 with `heal` / `prepare` round each: **`library` (2:15
12,6 W; save `p2start/p17a7_library`), 4 fights won, nobody dead** (the mad man and the basilisk: COMBAT, the bot's
two `menu >> 1`). Runs: p17a1-a6 tool stops (below), **p17a7** (seed 90909097, from `p2start/p17a6_s8shop`).
- **The mirrors in the original:** only a **readied** mirror turns a stoning gaze back on the gazer (GAME.OVR
  0x10908, Combat's `_act_powers`), and a mirror takes a hand. The original's READY refused it for CEDRIC, ELWEN and
  DORN (hands full) and took it for LIRA: so LIRA holds a mirror (her bow then can't be held: Player 5/6's note). The
  basilisk died in the fight before it gazed at anyone.
- The library's door at 8,2 N: after a failed PICK and BASH only KNOCK is left at every new bump (the original keeps
  the door's tries); on the way out the walker went round by 11,14 to 11,0 (`bumps 12` first).

**Segment 9 (library -> podol): reached `podol`** (plan `plans/p17_c34d_09_podol.plan`, lab `p17/seg09.plan`, from
`p2start/p17a7_library`): out by 11,0 N, the well's 15,11 E, the Slums' 15,4 E, the town trip (`s9t`), back by the
three 0,4 W exits (a fight in Kuto's Well), Podol (`cure` / `norest`: its rest rule is the inn; `s9in`), events 8 7 1
3 2 11 9 5 6 10 4: **`podol` (1:18 1,15 S; save `p2start/p17b2_podol`), 5 fights, nobody dead** (p17b2, seed
91919192). **Not the bot's way through:** no PLAZA AHEAD IS CROWDED question came (the bot answered DISGUISE), yet
0x4A35 (written only by that menu's answer, 1:18 0x9AAC) is 255, STRIDE BOLDLY FORWARD's, at `s9in`; the arrival took
0.6 s with no input wait. So no auction at 7,6, a fight at the tavern (4,8: CEDRIC took a Long Sword +1) and at the
robed orc (14,8). Against c34d's `bot_podol.cfg`: 4A34 2 (bot 64), 4A35 255 (254), 4A36 0 (1), 4A38 2 (0), 4A01 2
(22). Open for Player 18: rerun from `p2start/p17b2_s9t` with a trace and screens on arrival, find where 4A35 is set.

New in the tools:
- plans.py: an empty `buy` line is a visit that buys nothing (a `sell gems` visit takes one: p17a1 bought mirrors at
  the sale); a purchase refused is noted and skipped (was a stop); the pool's TAKE types at most 999 a round (the
  field takes three digits) and, when the TAKE leaves the pool as it was (more than the member can carry: p17a5,
  LIRA and 1036 platinum), EXIT and SHARE it instead.
- player.py `--after=<checkpoint>`: the `sell` / `buy` visits before the checkpoint are done too (p17a3 sold again).
- Plan answers learnt: the general store's `CAN I SHOW YOU SOMETHING` (YES), `BASH PICK KNOCK EXIT` (PICK), `LOCKED.
  BASH KNOCK EXIT` (BASH), `KNOCK EXIT` (EXIT: nobody has Knock; main's bot gives up so).
- segment.py: a rest of a day or more gets a wait more for every 2 hours of it (p16d1's last day rest was still
  running at F2: ours' clock 6 hours short); Godot's timeout is 900 s (`OP_SEG_TIMEOUT`). A wait an hour of every
  rest was tried first: p16d1's replay then passed 600 s and ours' save came out empty.

Lab: `p17/` (seg08.plan, seg09.plan, reruns*.sh, screens), saves `p2start/p17a2_s8t`, `p17a6_s8shop`,
`p17a7_library`, `p17b2_podol` (and `.lab/player/saves/p17*`); runs p17a1-a7, p17b1-b2.

## Player 18 (2026-11-17): Podol's question (the clerk); segment 9 redone the bot's way; replays with the original's rules

**p16d1 on main chat 50's CLIMB DOWN fix (663cf93):** draws identical (3122), statediff the counters 4AFA/4AFB only.

**Podol's DISGUISE question (queue item 1): the tool's plans never met the clerk.** Podol's on-init (1:18 0x998D) asks
THE PLAZA AHEAD IS CROWDED only when 0x4AB0 is 1 (the clerk's auction commission, 3:8 0xAA2A); otherwise it writes
0x4A34 = 0 and **0x4A35 = 255 itself** (so "written only by the menu" was wrong). City Hall's clerk is event 29 at 3:0's
5,5 (events 26-34 on New Phlan's map: 27 the hall, 28 outside her door at 4,5, 30 Cadorna at 6,5, 34 the guard).
Main's bot (`bot.gd _clerk`) walks to 4,5, turns to its facing 1 (**east**: ours' `"NESW"[_facing]`) and steps in; every
plan since Player 12's segment 1 said `step N` there, back to 4,4. So the original's run (segments 1-9) never had the
clerk's rewards (0x4ABB, 0x4AA7 stayed 254: cleared, not paid) nor her commissions; the bot's had them from segment 1.
- Decision (Player lane): the run goes on from segment 9 with the clerk, not redone from segment 1 (rewards are paid
  whenever the party next comes; the earlier segments stay a valid run of the original, a later-paid one). Board, to
  design, for information. Segments 1-8's plans keep `step N` as they ran.
- **Segment 9 redone** (plan `plans/p18_c34d_09_podol.plan`, lab `p18/seg09.plan`): the town trip's City Hall is the
  bot's round: in, the clerk (three reward pages, each a treasure screen, SHAREd as the bot), out; back in for the
  summons (the clerk again, then east to Cadorna, 6,5: the Textile House commission, 0x4A97 255); in once more. At
  `s9t` 0x4ABB 255, 0x4AA7 255, 0x4AB0 1, 0x4A97 255, as the bot's `library`; the rewards trained ARN, BRAM, CEDRIC
  to 4 and ELWEN, LIRA, DORN one level more (2/2/1, 3/1, 3/2). Podol then asked; DISGUISE; the auction (STAND, MAKE,
  FOLLOW), the buccaneer (CHALLENGE, ARN), LEAVE at the tavern and the robed orc. Runs: p18a1 (from `p17a7_library`,
  to the question: the tool's vmenu answer, below), p18a2 (from `s9t`: the tool's stuck limit in a long heal after
  the well's fight), p18a3 (to `s9b`, then a death), p18a4 (`s9b` -> `s9c`, a death), **p18a5 (`s9c` -> `podol`)**.
  Against the bot's `podol`: 0x4A34 64 and 0x4AB0 254 as the bot; 0x4A35 255 (bot 254: the cover blown, a 1-in-5
  RANDOM at 0xA882 or the tavern's 0xAC95), 0x4A38 2 (the robed orc's fight), 0x4A36 0 (overheard talk): the dice.
  Party at `podol`: ARN, BRAM, CEDRIC 4, ELWEN 2/2/1, LIRA 3/1, DORN 3/2.

**Segment 9 in ours** (on 4f4d19c):
- p18a1 (`library` -> `s9t`): **the well's east exit**: the original lands on 2:20 0,11, ours on 1,11 (ours carries
  the step on after the leaving script's CALL 0xC01E, main.gd `_arrival_event`; the same on 5b50367, so not 663cf93).
  In the Player's logs the original lands on the edge square in all 54 crossings (2:20/3:0 15,4, 2:20/8:29 0,4, 8:29
  15,4 E and 15,11 E, 2:15/8:29). To main. With `--ours-key=44:Down`: **the clerk's rewards, Cadorna, the halls: every
  flag and member equal; 8 differences: the clock (ours 4 hours later) and the counters.** The clock: the inn's REST
  offered 4:15 in ours (LIRA's DETECT MAGIC scroll to scribe: `learn_minutes` counts `scribe_pending`), 0:00 in the
  original, so the plan's 9 hours became 13:15. To Combat.
- **Ours ran the replays with the release's QoL switches on** (no settings.cfg in the shared user folder: REST
  REMEMORIZES put CEDRIC's cast CURE LIGHT WOUNDS back at the inn, the original's MEMORIZE keys found no free slot and
  the replay left the camp early). segment.py now runs ours in its own user folder (`<lab>/seg_xdg`, as diffcheck.sh)
  with a settings.cfg turning off every switch that changes play (`QOL_OFF`).
- p18a3 (`s9t` -> `s9b`: the question, DISGUISE, the auction, the duel): draws identical to the checkpoint (8214);
  statediff 6: the counters and **ARN's experience, ours 900 more** (the buccaneer duel, CHALLENGE with ARN). To Combat.
- p18a5 (`s9c` -> `podol`): draws identical to 10128; at 10129 **a fleeing GOBLIN GUARD**: after its run step (d2)
  from 33,24 ours draws "gets away?" d2, the original none (the next round's "who acts next"). To Combat.

**Segment 10 (podol -> textile), trip 1 of the bot's six: `s10a`** (plan `plans/p18_c34d_10_textile.plan`, lab
`p18/seg10.plan`, from `p2start/p18a5_podol`): `cure`, out by Podol's 0,11 W onto the band (7:26 11,28: WHICH
ENTRANCE, LEAVE), the band east to 12,27 and `step E` onto 13,27 (WHICH ROUTE at once: BOAT; the bot's "by 13,27 N" was
its facing), the boat to New Phlan's pier (3:0 15,1), west past the harbor master (he speaks only to a step north onto
11,1) and the temple of Tyr (11,2: HEALING YES, EXIT), the inn (`innwait`), the clerk twice (the Podol reward; **the
Valhingen Graveyard commission, YES: a Two-Handed Sword +1, +3 vs. Undead, BRAM**, as the bot), the halls, the inn
(`s10t1`), back by the three 0,4 W exits and Podol's 11,15 S into 4:2, events 23, 24, 1 with `heal` / `prepare`: **`s10a`
(4:2 4,10; p18b7, from `p2start/p18b6_s10t1`), nobody dead.** Runs: p18b1 (the band walk: the tool's AttributeError,
below), p18b2-b4 (the boat square, the pier's route: plan fixes), p18b5 (the stuck limit at the inn), p18b6 (to
`s10t1`, then 5 interrupted rests at the last heal), p18b7. Trips 2-6 to write: 2: events 2 4 22 5; 3: 12 13 16 14 15
20 21 (the box: TAKE IT UNOPENED); 4: 7; 5: 3 6 8 19 17 (the chained man: the bot answers FREE / UNLOCK three times,
then LEAVE "asked too often": the tool has no such count yet). Each trip leaves 4:2 by 0,11 W onto the band.

New in the tools:
- plans.py: a vmenu answer may be one word of a single item (the plan's DISGUISE for DISGUISE PARTY AS MONSTERS.).
- segment.py: ours with the original's rules (above).
- plans.py: `Walk.band_step` was a function nested in `hurt()` (Player 14's `route_refusing` and `hurt` had landed
  between Walk's methods), so every band walk failed (p18b1); back in Walk.
- player.py: the stuck limit is 4 x 300 keys for a heal goal (a hurt party's inn heal took more: p18a2, p18b5);
  `OP_STUCK_KEYS` sets the base.
- Lab: `p18/memflags.py <addr,...> <cfg>...` prints script bytes from ours' or the bot's .cfg (memory is the whole 64K).

Lab: `p18/` (seg09.plan, seg10.plan, memflags.py, archive.sh, old_src: 5b50367 for the crossing test), saves
`p2start/p18a1_s9t`, `p18a3_s9b`, `p18a4_s9c`, `p18a5_podol`, `p18b6_s10t1` (and `.lab/player/saves/p18*`; `s10a` is
`.lab/player/saves/p18b7/s10a`); runs p18a1-a5, p18b1-b7.

## Player 19 (2026-11-18): edge reruns; segment 1's inn since eae6114; segment 10 to `textile`; Combat's answers

**Main chat 51's edge crossing (302704b), the replays that cross an edge rerun** on 474e030: p18a1 (`library` -> `s9t`)
without `--ours-key=44:Down` the same 8 differences as before with it (main's fix confirmed; the clock was REST's
offer, Combat); p14b6 (segment 2) 0; p16d1 (6b) 2 (the counters); p18a3 6 and p18a5 its first difference at 10129 as
before. **p13a1 (segment 1) now 18 differences** (was 0): ours stops at New Phlan's inn on YOU DON'T HAVE ENOUGH
PLATINUM, the original's `s` paid with DORN (lit at WHO WILL PAY?). Ours' DORN holds the 9 platinum just before the inn
(the lab's `p19/money_probe.py`: ours saved at 4,11). Bisected on lab builds of each commit (`p19/src_<commit>`):
a19aed7 0, 9b677c8 0, **eae6114 18** (Combat Chat 18: `walk_selected`, LOAD_CHAR undone at EXIT / PROGRAM), f37a477,
7ce7091, d15afe3, 5b50367 and 1e7ef5c 18. Not segment.py's QoL settings (the release's defaults: 18 too) nor `--tplog`.
To Combat.

**Combat's answers to Player 18 (e8fc4e5) rerun on 1e7ef5c:** p18a1 5 differences (the counters: the clock now equal),
p18a3 5 (the counters: ARN's experience equal), **p18a5 0 differences, draws identical (11643)**.

**Segment 10, trips 2-5 to `textile`** (plan `plans/p19_c34d_10b_textile.plan`, lab `p19/seg10b.plan`, from
`p2start/p18b7_s10a`). Each trip: 4:2 0,11 W onto the band (LEAVE), 12,27, `step E` (BOAT), the town round of trip 1
(the clerk twice: no summons, 0x4A97 255 and 0x4A98-0x4A9A 0 every trip), back by the three 0,4 W exits and Podol's
11,15 S; then the bot's events. Checkpoints `s10t2`, **`s10b`** (p19a10), `s10t3`, **`s10c`** (p19b2), `s10t4`,
**`s10d`** (p19c2), `s10t5`, **`textile`** (p19d1, 4:2 2,15), nobody dead at any.
- **4:2's rest rule is the inn.** Main's bot never rested there (its tally: "4:2 rests 0"); every trip back to town in
  its log is "== to the inn to rest" after a fight left it hurt, and between events it cast its memorized cures. The
  first plan rested (`prepare` / `heal`) as trip 1: p19a3 (a death on the way back), p19a4 (destroyed in 4:2's
  interrupted rests), p19a5 and p19a7 (5 interruptions at 11,0), p19a6 (a death at event 2), p19a8 (5 at 5,9), p19a9
  (destroyed at 3,3). Then `norest` and `cure` in 4:2 (the bot's): trips 2-5 went through at the first try each.
- Event 22 is the whole floor of the house (every square but the rooms' events): the walk out avoids only the events
  still to come; event 7's room (6,14) opens only onto event 3's squares (the bot crossed one: its text printed).
- Event 13's body: the bot SEARCHes twice, then LEAVEs (its "asked too often"): `SEARCH*2`, then `LEAVE`.
- **Event 17's chained man: p19d1 LEFT at once** (FREE ATTACK PARLAY LEAVE matched the plan's older generic
  `ATTACK|LEAVE` before the new `FREE*3`); the bot tried FREE / UNLOCK three times, then LEAVE. No flag differs for it;
  the plan's answers are reordered for a rerun.
- **`textile` against the bot's** (`p12/cpdiff.sh`, `p18/memflags.py`): besides the clock, counters and members
  (levels, coins, items: our run's own), 4A32, 4A36, 4A38, 4A80, 4A9C differ already at `podol` (segment 9's dice);
  segment 10 adds **4AB8 (ours 255, bot 254) and 4AE4 (1, bot 2)**, both set at trip 4's event 7 (the ghouls; the bot's
  fight turned one and two got away): the dice.

**Segment 10's trip 1 in ours** (`segment.py p18b7 begin s10a --start=p18b6_s10t1 --tplog`, on 474e030 and 1e7ef5c): draws
identical to 989; **at 990 (the kobolds at 8:29 12,4, MAGIC ON) CEDRIC weighs a spell (d7 = 0), then the original
picks a target (d10 at 0x160DB) and moves 28,14 -> 27,13, ours picks a spell (d5) three times and a target**. To Combat.

New in the tools:
- plans.py: `answer <words>|<choice>*<n>`: a counted answer, given n times, then the next answer for the words applies
  (main's bot's "asked too often").
- plans.py: `OP_REST_INTERRUPTS` (default 5): a heal's interruptions before the stop.

**Segment 11 (textile -> nomads), open** (plan `plans/p19_c34d_11_nomads.plan`, lab `p19/seg11.plan`). Part A, the
town trip: **`s11t`** (p19e1, from `p2start/p19d1_textile`). Part B (to the nomads, 7:17, by Podol's 0,4 W, which lands on
the band's 11,28, and the band's 12,11): p19e2 (the band's SMALL WOODED GROVE: `WILL YOU ENTER|LEAVE` after the camp's
ENTER), p19e3 (the band's rests interrupted 5 times: `cure` there instead), p19e4 (the camp asks on arriving at 12,11:
`walk 12,12`, `step N`), p19e5 (the tool's hmenu answers are one word: STAY, DESTROY, ADVANCE, FOLLOW), p19e6 (the feast
at the ring's 3,12, the script's lodging at 9,12; then a `prepare` at 9,11 whose rests the kobolds interrupted three
times, and the walk on stopped: "in area 7:26, not 7:17" with the party still at 9,11, so the area bytes read 7:26 in
the nomads' camp then). **Next:** find what the area bytes hold there (p19e6's log, keys #400-#408), then the bot's
order: the lodging rest, 9,12, 0,0, `campday 3` (STAY), the step that sets off event 1 (DESTROY), the shaman's reward;
then its two town trips and 9,11 / 9,12 for `nomads`.
- plans.py: `campday <n>` (main's bot's): n day rests in camp whatever comes, an interrupted day counted, cures first
  (untested in the original: p19e6 stopped before it).

Lab: `p19/` (seg10b.plan, segment_qol.py, money_probe.py, src_<commit> builds, the pre-rerun replay outputs
`*.pre51.txt`), saves `p2start/p19a3_s10t2`, `p19a10_s10b`, `p19b1_s10t3`, `p19b2_s10c`, `p19c2_s10d` (and
`.lab/player/saves/p19*`; `textile` is `.lab/player/saves/p19d1/textile`); runs p19a1-a10, p19b1-b2, p19c1-c2, p19d1, p19e1-e6; `p19/archive.sh`.

## Player 20 (2026-11-18): segment 1's inn fixed; segment 11 to `nomads`; segment 10's trips 2-5 in ours

**Combat Chat 23's inn fix (8c87c86):** `segment.py p13a1 begin shopped --start=c34d_start13 --tplog`: **0 differences**
(was 18 since eae6114).

**Why p19e6 saw 7:26 in the nomads' camp:** its `prepare` at 9,11 rested before the bot's lodging, 9,12 and 0,0. The
first rest after the feast brought the headman's STAY, then one kobold wave a rest (ECL 7:17 0xB483 on 0x4A7E). The third
wave (0xB52A) is DESTROY THE KOBOLDS (0xB075 / 0xB30F), then the shaman's reward (0xB3D4), then `GOTO 0xA1C2`, whose
`NEW_ECL 26` (0xA1FC) puts the party on the band. The original then shows the walking screen with the camp's 3D view at
the same square (area bytes 7:26, 0x49FA not the band's mode) and asks nothing. The heal took that for a broken rest
and camped on in 7:26.

**Segment 11 part B to `nomads`** (plan `plans/p20_c34d_11_nomads.plan`, lab `p20/seg11.plan`; reloads: p20a1 lost on
the band at 11,27, p20a2 a stalemate in 8:29 at 12,4 with all on QUICK (stopped by pid), p20a3 from `s11t` to `s11k`,
p20a4 from `p2start/p20a3_s11k`). The bot's order: the feast (9,11), `cure` in the script's lodging, **`s11c`**, 9,12,
0,0, `campday 4` (STAY on day 1, waves on days 2 and 3, DESTROY on day 4, the shaman's reward, NEW_ECL 26), **`s11k`**.
Then trip 1 (the bot's "to the inn to rest": the boat, the temple, the inn), **`s11t1`**. Back by the band's 12,11
(ENTER), 0,0, out by 0,0 N, LEAVE at the camp. Trip 2 (the halls, the inn: nobody had the experience to train),
**`s11t2`**. Back, 9,11, 9,12: **`nomads`** (p20a4, 7:17 9,12 S, the bot's square).
- A save made right after NEW_ECL 26 (`s11k`) loads in 7:17 at 0,0. The step N then gets the camp's ENTER question at
  0,15, so the plan goes out by 0,14 W (THIS DIRECTION ... YES) and LEAVEs the camp, as the bot did.
- **`nomads` against the bot's** (`p12/cpdiff.sh`): the quest's flags agree (4A7C 9, 4A7E 3; 4AB8 now equal). New
  since `textile`: **4A22 (ours 10, the bot's 9): ECL 8:29's fight counter** (six references there; ours had 4 fights
  in 8:29 this segment, the bot 3: the dice), and **4A74 (1, the bot's 2)**: no script on the route mentions it (open).
- **In ours** (`segment.py p20a3 s11c s11k --tplog`; the original's trace cut at `s11c` by matching ours' first 12
  draws, `p20/p20a3_from_s11c.trace.txt`): STAY, then the walking screen, then wave 1 on the next rest, as in the
  original. But **wave 1 has 48 kobolds in ours and 36 in the original** (42 figures there, 54 in ours; 7:17 0xAF84 /
  0xAF8C load 0x6E81 each, from PARTY_STRENGTH at 0x9B24): draws identical to 628, then ours rolls more initiatives.
  To main (`ecl_vm.gd` `party_strength()`).
- plans.py: `campday` ends when a fight's script moves the party to another area.

**Segment 10's trips 2-5 in ours** (on 8c87c86): p19a10 (trip 2) 5 differences (the counters), draws identical (7986);
p19b2 (trip 3) the counters, draws identical to 9378. **p19c2 (trip 4) and p19d1 (trip 5) part on the band at 11,28:** the
plan's `right` there is a blocked move east. The original runs the square's event again (WHICH ENTRANCE WILL YOU TAKE,
answered `l`), ours only turns the party, so the `l` is a LOOK in ours (10 minutes, the question again) and the keys
fall out of step. Trips 2 and 3 never made that move. To main (the band's moves).

**The Lead's standing item (a fight ours ends while the original plays on):** p19e6's fight 1 (8:29 15,4, the
surprised gnolls; `segment.py p19e6 begin end --start=p19e1_s11t --tplog`): draws identical to 1348. In round 12 a gnoll
fleeing in panic ends at 23,13, next to ARN (24,12) and CEDRIC (24,14). The original draws two attacks (d20 17, d6 3,
then d20 13, d6 2) and plays on; ours draws ARN's only, then round 13's initiatives, and asks CONTINUE BATTLE. To
Combat. Also p20a3's first fight (8:29, the gnolls): LIRA's Sleep picks a target among 3 in the original (d3 at
0x160DB), among 2 in ours (draw 1434).

Lab: `p20/` (seg11.plan, the replay outputs `*.seg.out`, `*.cmpdraws.txt`, `nomads.cpdiff.txt`), saves
`p2start/p20a3_s11c`, `p20a3_s11k` (and `.lab/player/saves/p20a*`); runs p20a1-a4; `p20/archive.sh`.

## Player 21 (2026-11-18): segment 12 to `bane`; segment 13 to `library2`; `search`, `revisit`, a trainee's new spell

**Segment 12 (`nomads` -> `bane`)** (plan `plans/p21_c34d_12_bane.plan`, lab `p21/seg12.plan`): main's "town" (out by
7:17 8,15 S, the band, BOAT, the inn, City Hall, the halls, the inn: **`s12t`**), then 3:0 0,4 W, 2:20, 8:29, 1:18, the
band's 11,28 (LEAVE) and 13,27 SOUTH into 1:24 at 15,4 W (**`s12a`**). Trip 1: events 4 7 3 2 1 6 (the goblin slaves
KILL; **`s12b`**), out by 15,4 E (LEAVE), BOAT, the inn (**`s12c`**); trip 2: 5 8 9 11 12 10 (the hay beds SEARCH;
**`s12d`**), out by 15,11 E, the inn (**`s12e`**); back to 1:24 15,4 W: **`bane`**. Runs: p21a1 lost CEDRIC and LIRA to a
band fight before `s12t` (death rule: reload), p21a2 to `s12a`, p21a3 from `s12a` to `bane` (nobody lost).
- **1:24 walks on GEO1 block 31** (`map 1:31`; the bot's line says `map 31`), not block 24.
- **Event 5's trap door (10,9) is a find roll** (ECL 1:24 0x9DC2 -> 0xACE0: per member RANDOM 5 against SEARCH
  [0x6DCA] plus race bonuses): the original's party failed it, the bot's found it (scroll, potion, ring).
- **`bane` against the bot's:** 80 differences (79 at `nomads`); new only 4A2E 48 / 52 (bit 4: the trap door).
- **In ours** (on f5818d1): the town trip (`segment.py p21a2 begin s12a --start=p20a4_nomads --tplog`) parts at
  draw 119 of 4731, in the band's lizard men's fight setup: the original's wilderness clutter (GAME.OVR 0xD397-0xD459:
  for each ground-0x16 cell random(100), and if it is <= [bp-2], 0 here, a d10 for the kind, above 8 4 + d2, else
  (v + 1) / 2, then a d3 when 0xCE75 & 0x40), 16 of 16 times in the trace; ours only has the dungeon clutter
  (0x0C5D2). To Combat. 1:24 (`p21a3 begin bane --start=p21a2_s12a`): parts at 2967 of 13277 in the orcs' fight
  (event 4): LIRA (QUICK) weighs a spell d7 = 2, then ours draws "picks a spell" d1 twelve times before a target, the
  original a target d7 (0x160DB) at once. To Combat, with Player 19's (b).

**Segment 13 (`bane` -> `library2`)** (plan `plans/p21_c34d_13_library2.plan`, lab `p21/seg13.plan`): out by 15,4 E,
BOAT, the inn, the clerk twice, the arms shop (`sell gems share`), the halls, the inn (**`s13t`**); 3:0 0,4 W, 2:20,
8:29's 11,15 S into 2:15; segment 8's events 73 9 7 6 10 15 14 18 11 12 13 16 74 8 1 5 3 17 4 2 (**`s13a`-`s13d`**);
`search on`, `revisit 2 4`, `revisit 3 4`, `revisit 4 4`, `revisit 5 4`, `search off`: **`library2`** (p21b5 to `s13d`,
p21b6 from it; nobody lost). p21b1-b4 stopped on the new screens below.
- **Nobody knows Knock in the original here**: the party has trailed the bot's in experience since `slums3` (ELWEN
  15 max HP against 30 at `nomads`), LIRA and ELWEN were magic-users of level 1 at `bane`. Played in the bot's order
  anyway: PICK, then BASH where the bot KNOCKs.
- **This trip the party trained** (the clerics', magic-users' and thieves' halls, after the gems' sale and SHARE):
  ELWEN, LIRA and DORN went up, each left at exactly 5000 experience (the original's cap, "the level after next less
  1", which ours has: `party_member.gd` training_plan). Possibly the earlier halls' "TRAINING COSTS 1000 GP." (a member
  without 1000 gold of their own) is why the party fell behind: open.
- **`library2` against the bot's:** 72 differences; new: 4A2F 4 / 14 (the stacks: the original gave one book in 16
  visits, the bot three: the dice), 4AAB and 4AAD (0 / 254).
- plans.py: **`search on|off`** (the walking screen's SEARCH; the plan keeps the state) and **`revisit <event> <n>`**
  (main's bot's: the nearest square chosen first; on it, off to the first neighbour one step away, N E S W, whatever
  its event, then back); a running training seq answers **<NAME>'S SPELLS TO CHOOSE FROM** (bottom row CHOOSE SPELL:
  LEARN) with main's bot's LEARN_ORDER (Knock, Magic Missile, Sleep, ...; else the first offered). After SELL and SHARE
  some coins stay on the counter: the plan answers GO BACK AND GET YOUR MONEY with NO.

**Reruns on main's chat 54 (f9ad14d, the band's refused step):** p19d1 (trip 5, `segment.py p19d1 begin textile
--start=p19c2_s10d --tplog`): 10 differences at `textile`, draws agree to **984** of 2704 (were 19): ELWEN (QUICK) weighs
a spell d7 = 0, then the original picks a spell (d5 three times at 0x0B1CD), ours a target. To Combat (the same family).
p19c2 was rerun by main (5003 of 5410).

**Combat Chat 23's note on p17a7 (its re-run of the original parts at 990):** p17a7 ran with `OP_MAGIC=1` (Alt-M at
the fight's first poll, OVR:0bb90) from `p2start/p17a6_s8shop`, seed 90909097, `--after=s8shop`, plan `p17/seg08.plan`
(unchanged since); a re-run without `OP_MAGIC=1` leaves the original's QUICK casters without spells.

Lab: `p21/` (seg12.plan, seg13.plan, the replay outputs `*.seg.out`, `*.cmpdraws.txt`, `bane.cpdiff.txt`,
`library2.cpdiff.txt`), saves `p2start/p20a4_nomads`, `p21a2_s12a`, `p21a3_bane`, `p21b5_s13d` (and
`.lab/player/saves/p21*`); runs p21a1-a3, p21b1-b6; `p21/archive.sh`.

## Player 23 (2026-11-18): segment 17 (the kobold king) lost five of five and deferred; segment 18 to `band1`; segments 14 and 16 in ours

**Segment 17 (`kobold_caves` -> `kobold_king`)** (plan `plans/p23_c34d_17_kobold_king.plan`, lab `p23/seg17.plan`): out
by 10,15 (the truce kobold of event 3 asks again on the way: LET IT GO, the bot's answer), the boat, the inn (**`s17a`**;
then `innwait`: the rest had taken the party past hour 14 and City Hall was locked, 3:0's ECL 0x9920), the town (ELWEN
trained to MU 4), the trip in, `cure`, the throne room's door 8:13 4,4 (**`s17door`**: ARN 32/32, BRAM 52/54, CEDRIC
30/33, ELWEN 28/28, LIRA 22/22, DORN 29/32). The bot gives no order here: it reached `kobold_caves` with 0x4A8D = 5
already (the throne room and the king's quarters by shortcut restores in its segment 16).
- 8:13's ECL (`p23/ecl8_13.txt`): event 9 (4-6,3) is three fights in a row with no camp between: the horde (LOAD_MON 31 x4,
  0 x35, 1 x11: 50 figures), then the ballista (DAMAGE, then 120 x5, 0 x45, 1 x8), then the envoys; 0x4A8D 0 -> 1 -> 2 ->
  3 -> 4 ("THE KING HAS ESCAPED"). Event 20 (7,0 / 7,2, 0xA45B) is the king's guards (4 -> 5), event 11 (10,1, 0xA4C1)
  the pit (5 -> 6, 0x4AB6 = 254), event 10 (5,1) a secret-door search, events 24 and 25 nothing.
- **Five tries from `s17door` (p23a3-p23a7, seeds 23230003-07): the party destroyed every time in the first fight**,
  the horde (56 figures; at the wipe 16-23 still standing). **Deferred** (lane decision, as Sokal's event 9): events 9,
  20 and 11. Consequence: 0x4A8C (the Bivant commission that opens the Buccaneers' base, 6:25 12,31) stays 0 (board,
  to design).
- **The same fight in ours** (`segment.py p23a4 begin end --start=p23a3_s17door --tplog`, `p23/p23a4.cmpdraws.txt`):
  **draws identical to 16203 of 26521**, and ours loses too (THE PARTY HAS FALLEN). At 16204 a KOBOLD LEADER shoots BRAM
  "from behind": d20 = 15 hits in ours (needs 15), misses in the original (it shoots again: 19, then d6). To Combat.

**Segment 18 (`kobold_king` -> `band1`)** (plan `plans/p23_c34d_18_band1.plan`, run p23b1 from `p2start/p23a3_s17door`):
`kobold_king` taken at the door (the deferred state), out by 10,15, the town (**`s18a`, `s18t`**), 2:20, 8:29, 1:18,
7:26 2,20 and the step W onto 6:25 14,20 W, `cure`: **`band1`**. Nobody lost, everyone at full HP. Against the bot's
`band1`: 81 differences; new 4A8C 0 / 255, 4A8D 0 / 6, 4AB6 0 / 255 (the kobold king), 4AC1 6 / 7.

**In ours (on 122d6fb, main chat 57):**
- p22a4 (segment 14, the cabinet's trap roll; main's (d) fix): **draws identical through all of ours' 7942** (was 5473),
  86 differences down to 5 (4AFA-4AFF: the tail seen in every segment). Main's PARTY_CHECK fix confirmed.
- Segment 16: p22c4 identical to **1744** of 16466: a fleeing KOBOLD LEADER, after its eight run moves (d2s at 0xB492),
  shoots DORN twice in ours (d6 target, d20 d20), the original goes on to the next round's initiatives; ours then ends
  the fight where the original plays on (to Combat). p22c5 parts at 1163 (a QUICK caster's spell pick: the Alt-M timing
  below), p22c7 at 162 and p22c8 at 49 (the wilderness clutter, Player 21's (a)).

**Tools:** `segment.py` sends ours `magicat=<draw>` for a fight's Alt-M (Combat Chat 25's request: the original reads
the harness's Alt-M some computer turns late): from `OP_MAGICAT=<draw>,<draw>,...` (one per Alt-M of the run in turn,
`-` for a plain `magic`), or for a `begin` replay from the trace's `MAGIC 1 between draws <a> and <b>` lines (the lab's
`trace.py` is now the repo's, which prints them). Checked only to the point that ours takes the key: p21a3 with
`OP_MAGICAT=2987` put 2987 on the first Alt-M, which belongs to fight 1 (the original's MAGIC on by 949 there), so it
parted at 950. The per-fight values from the old trace (the last spell weighing with no list before the first with
one): fight 1 (from draw 2) 928, fight 2 (from 1985: 1:24's orcs) 2987; the rest not worked out. Stopped there (the
Lead's stop).

Lab: `p23/` (seg17.plan, seg18.plan, `*.seg.out`, `*.cmpdraws.txt`, `band1.cpdiff.txt`, `ecl8_13.txt`, `ecl3_0.txt`,
`trace_before_p23.py`, `archive.sh`), saves `p2start/p22c8_kobold_caves`, `p23a2_s17a`, `p23a3_s17door` (and
`.lab/player/saves/p23*`); runs p23a1-a7, p23b1; archive `player23_lab.tar.gz`.

## Player 176 (2026-12-14; the Lead's tracker: player_177): Cynthia's favours, Storm, Dennia, the Testing Grounds' trial passed

- Lab `~/gbr/player_lab/p176/` (p175's; ledger `p176.csv`). New: `ovplan.py X0 Y0 X1 Y1` (block 80's overland path
  as ovgo.py keys, from the terrain table at b80 8B45: rows of 38, **base 0x7FFE**; 0 = lava, 5 = mountain; 11+ =
  sites and gates). **The overland's sites** (terrain 30-36 = site 0-6): site 0 (3-4,13), **1 (19,3)**, 2 (13,11),
  3 (23,10), 4 (37,6), 5 (33,1), 6 (5,5); the Testing Grounds gate (13-14,7); the closed structure (34,1).
- **Cynthia's favours:** the cave (6,1): YES, YES, the pile's item (type 4 +3) taken = [0221]|16; **a random patrol's
  CAPTURE counts as the (4,4) patrol** (same event 8AC9): 7 damage each, [0221]|32. At the pool she gives the hints
  and asks to be killed: **BEHEAD** -> [021D]=1, [0216]=0 (the hard fight tables off).
- **Lost once (reloaded):** with the favours done but not yet saved, a random "discovered" fight at site 0 (9,0) on
  the hard table: 3 drow champions, 4 wizards, a priestess **mixed into our line**; DBF r1 killed a wizard and the
  priestess, but **GARRET 122 -> 0 in one foe turn** (a wizard's death spell; inferred). Part III: question 2 (who
  can kill us, how): the wizards could kill a full-HP fighter in one turn; Hold/Silence on every wizard in reach
  came second to the area spell. **Lesson: save after each favour** (the try cost both favours).
- **Rest in block 80 depends on the square:** on a site square [01E6]=0 -> 100% interrupted and no REST in the
  camp menu; one step onto plain terrain and rest.py rested (585 min, every slot).
- **save.sh leaves the camp menu open**: a Return after it opens SAVE WHICH GAME (Escape there asks QUIT TO DOS:
  NO). After save.sh: `k.py Escape n`, then walk.
- **Storm** at site 1 (5,6): GREET, YES (journal 35; Arta is in the Parlor (82) / larder (84)). Site 1's guardshack
  (0,1) BASH: Scale Mail +4, Bolts +3, Arrows +3; the dirt (2,9) DIG: **Trident +3** (KELVAN, for his Sword +1),
  money shared; DIG DEEPER declined. **No blunt weapon for the clerics.** Site 2's tumbleweb (5,9): a second Scale
  Mail +4: **TOMAS and ALWYN now Scale Mail +4, AC -2**.
- Site 2: (0,1) the thief's text (needed first), (1,4) Dennia's spiders (won), **Dennia: YES** ([0215]=1); the stash
  (6,1) (bows, crossbow, missiles +3: left). Leaving site 2 west from (0,8) took the party to the Testing Grounds (81)
  at (5,15) with Dennia ([01F5]=2: a companion flag, not an NPC).
- **Blocks 81/82 mapped** by a helper from the listings: `player_lab/p176/tg_notes.md` (arrivals, every tag, the
  trial, the altar, Daris and the Ward, the Parlor, Arta and Storm, rests, exits). The trial's squares and the 192
  rooms are safe rests (info bit 6); bit-7 squares raise spider packs (until the test is passed: [01FF]=1).
- **The trial:** the odd east wall (8,14) YES YES (one-way to (9,14)); HALDOR breaks the wall (10,14); PUSH FORWARD
  (11,11); **10 driders at (11,7)** (the map's info 214; the notes' (10,7)): DBF r1, over in one round; **4 drow
  champions + 4 wizards at (8,4)**, a fixed placement with TOMAS inside the west knot: **try 1 lost** (Hold Monsters
  failed on the drow twice; GARRET and KELVAN held by the drow, then killed outright by melee; Part III: question 2,
  the hold-and-kill was the threat, not the fireballs); **try 2 won clean** (in camp: Protection from Evil x4, Prayer,
  Bless; r1: TOMAS SILENCE centred on himself (wizards G, H, I and champions B, C, D inside), ALWYN Hold Person on the
  wizard outside, NESSA Haste on HALDOR; HEAL x2 when NESSA fell to 18). Its pile: **Drow Chain +3 x8, Drow Long
  Sword +3 x8** (KELVAN: Chain +3, AC -2). The riddle (7,4) **BANE**; the heat (4,6) YES YES (13 each); the elf
  (4,12) **IGNORE**; **(6,14) the test passed** ([01FC]=1, [01FF]=1): six Daggers +3 (item 115; one each), Dennia's
  amulet.
- castat.py after a multi-target Hold Monsters again answered the open picks first (Coach note (s)): `k.py e` closed
  them, then `aimto.py X Y` aimed the pending Silence.
- Fights: 9 won clean (overland stone/giant/phase spiders; pets of Kalistes; three spider packs in the sites; 81's
  three spider packs; the driders; the mages on try 2), 2 lost (the discovered fight at site 0; the mages try 1).
  Ledger `p176.csv`. **Save: slot H = `pools/p176r_test_passed`** (81 (6,14), rested, healed, full).

## Player 175 (2026-12-14; the Lead's tracker: player_176): Limbo, the drow gear for the Web, into Kalistes' Land (83)

- Lab `~/gbr/player_lab/p175/` (p174's scripts; ledger `p175.csv`; estimates `est_weapons.txt`, `est_patrol1.txt`;
  `web.loadout` = tower + the clerics' new 5th/7th slots + NESSA's Stone to Flesh and Meteor Swarm). New:
  `store_spare.py` (Elminster's DEPOSIT of unreadied plus items only), `take.py "IDX:TYPE+PLUS ..." [--storage]` (take
  from a treasure pile or Elminster's storage by type and plus read from memory, DS:A7CA; the list pages at 22 rows:
  NEXT, then Down), `web_notes.md` (blocks 83/85/80 mapped by a helper: sites, tags, Cynthia, rests).
- **Block 18 is Limbo, not the Web** (the post's name): the portal (8,4) of 69 leads to Elminster (HEAL TRAIN STORAGE
  REST MOVE ON); MOVE ON offers DROW TEMPLE, KALISTES LAND, REALM. **Kalistes' Land is block 83** (sites on one 10x10
  map), the overland block 80. Trained in Limbo (all six; NESSA learnt a spell, Dispel Magic meant).
- **The crossing to 83 keeps only types 60, 62, 63, 65, 73** (b18 9798: TAKE_ITEMS on the rest): drow chain (62) and
  drow long swords (63) survive, as NESSA's Ring +10 (65) and plain items. **The party had no drow gear** (Players
  172-174 left it: packs full). So: spare items deposited (`store_spare.py`), **DROW TEMPLE from Limbo** (no item loss
  that way), **the weapons room (3,10) again: the alarm fight** (2 champions, 6 priestesses, 2 driders): DBF at
  (23,12) r1 (6 in the area, none of ours), Hold Person x2; HALDOR/KELVAN held a round; **won clean**. Pile: Drow Chain
  +3 x2, Drow Long Sword +3 x2, many +1s. HALDOR and GARRET: sword +3, chain +3; KELVAN sword +1, chain +1; TOMAS and
  ALWYN chain +1 (no blunt weapon survives: the clerics go bare-handed). NESSA: no armour (bracers stored).
- **Limbo's camp memorizes magic-user spells only up to 5th level**: NESSA's (MU 20) MEMORIZE pages end at 5TH LEVEL
  in Limbo ("MAGIC-USER : 0 0 0 0 0", 5 columns), and rest.py reports DBF and Globe "not in the grimoire"; **in 69's
  camp the same save lists 6th-9th** (DBF queued, 9 columns). Her record's known-spell bytes didn't change (save diff
  p174s_end/p175d). So the high spells are refilled outside Limbo: the squad room (14,2) rest, twice, every slot ready.
- **A fourth 69 patrol** (11,4) on the way back to the portal: priests in contact, stone/gaze spiders behind. Hold
  Person x2, Silence at (28,13) (only our fighters inside), Hold Monsters on the spiders; NESSA to 5/65 and silenced in
  round 1 (HEAL from TOMAS); **won clean**, nobody stoned.
- **storage.py deposit also stores drow gear** (its keep: types 65, 73, 75+): taken back with `take.py --storage` (same
  indices both times: 66, 72, 79, 83, 87) and readied with `loadout.py --items`.
- **Kalistes' Land: arrived at site 0's pool (8,4)**; the Eyes of Kalistes: "DID YOU HAVE HELP?" YES, **SILK** ->
  **Cynthia, friendly** (journal 44): favours: spiders from the Cavern of Fireflies (6,1), drow prisoners (CAPTURE the
  patrol at (4,4)), a third later. Items checked after: all drow gear and the Ring +10 came through.
- route.py: 10-18 squares a walk in 6-11 s, 2-3 s for 1-2 squares (walk.py's own speed: it calls it); a walk
  that ends at a question stops the route (exit 11) even when the next line answers it: resume with --from.
- castat.py "SILENCE" cast the pending Hold Person picks of the previous member first (t1.sh left TOMAS's picks open):
  check the screen before castat.
- Ledger `p175.csv`: 2 won clean, no losses, no restarts. **Save: slot H = `pools/p175h_web_arrival`** (83 site 0 at
  the pool (8,4), after Cynthia, rested, full spells). Other saves: p175a-g (Limbo, the weapons room, the squad room).

## Player 174 (2026-12-14; the Lead's tracker: player_175): Kalistes' Temple (69): the altar, the antidote, the oracle, the statue chamber, HANDS

- Lab `~/gbr/player_lab/p174/` (p173's scripts; ledger `p174.csv`; estimates `est_altar.txt`, `est_statue.txt`).
  `t1.sh` now passes `--ally TRANED` (without it fight.py struck her: see below); `castat.py`/`aimq.py` carry ally TRANED.
- **The altar (3,2) facing W**, camp-buffed at (4,2): SAVE THE SLAVE yes; 2 champions, 6 priestesses, a drider placed
  against our west side; **NESSA's DBF (25,12) r1 killed 6 of 9**; KELVAN held r2 (dispelled); won clean. **Traned
  untied the slave: ASK HER TO JOIN yes ([0270]=1), the disguise yes ([027A]=3).** Her sheet: F4/T15.
- **The antidote (3,5) facing W: Traned (T15) stole it, no fight** ([0274]=1). The weapons (3,10) skipped (drow gear,
  packs full).
- **The squad room re-arms its rest on re-entry**: b69 926A writes [00A2]=1 on (13,1)/(14,2) before testing [0272]&8,
  so after (14,3) clears it, stepping back in makes it safe again with no fight (rested there twice).
- **69's id-0 patrols ignore the disguise** ("THE GUARDS ARE NOT FOOLED"): 4 priests, 4 electric, 2 stone, 1 gaze
  spider, mixed in with us; three in this run (won 3, lost 1 try). **A stone/gaze spider petrified HALDOR** (no
  Stone to Flesh on hand: reloaded); after that NESSA's Hold Monsters / Magic Missile went on the stone and gaze spiders
  first. A priest's Silence on ALWYN's person moved with her (no CAST 3 squares away); NESSA dying once, bandaged (4).
  The id-11 Pet of Kalistes at (5,3) twice: NO, "slip away" worked both times.
- **The slaves (12,13) facing E, the antidote given: [0275]=1.** The purse (6,10) facing N (answered by the disguise).
  **The oracle (9,10) facing N: [0277]=1.** The priests' map (8,2) yes (150 XP).
- **The statue chamber from (8,7) N** (buffed there: RF x6, PfE 10' x2, Globe + Mirror, Bless, Prayer): **we're placed
  in the middle, a caster knot W (x18-22) and E (x31-35), one Pet N**. Round-1 restart once (tool: GARRET struck Traned:
  t1.sh lacked --ally). Try 1: ALWYN Silence (33,12) east, TOMAS Hold Person, **NESSA DBF (20,12) west**, Cone east,
  fighters to the Pets (59 HP, steel only): **won clean**. Then the Winnowing: the slaves escape, **Traned steps through
  ([018F]=5)**, **HANDS: [0278]=1, 500 XP**.
- Ledger `p174.csv`: 5 won (altar, three patrols, statue), 1 lost try (the petrification), 1 restart.
- **Save: slot H = `pools/p174s_end`**: 69 (8,6) in the statue chamber after HANDS, not rested (KELVAN 33/108, ALWYN
  41/88); five names purple (training due; no hall here). Next: the portal (8,4) to the Web (18).
- For the Coach: (1) `aimq.py` at an empty square fails (no TARGET): aim at a figure's square; (2) a multi-target Hold
  Person's later picks by `aimq.py` left the cursor in MANUAL (USE CURSOR KEYS): EXIT twice ends it; (3) CURE CRITICAL
  WOUNDS@self by fight.py showed no HP change twice (TOMAS, ALWYN) while HEAL@self worked; (4) the shared tools have no
  ally default for an NPC who joins mid-run: every fight.py call needs `--ally NAME`.

## Player 173 (2026-12-14; the Lead's tracker: player_174): Silk's level (68) north to the Fire of Night; into Kalistes' Temple (69)

- Lab `~/gbr/player_lab/p173/` (p172's scripts; ledger `p173.csv`; estimates `est_*.txt`). New: `gv.py ADDR...` (script
  variables, hex), `castat.py SPELL X Y` (the member whose turn it is casts at a square with fight.py's own CAST and
  MANUAL cursor), `aimq.py X Y` (aim a pending AIM), `buff.sh "WHO|SPELL|TARGET" ...` (camp casts, back to walking),
  `t1.sh PLAN` (one fight.py turn, then whose turn is next).
- **68's patrols from the code (b68 0x8480):** a patrol comes only on id-37 steps, only while [009A] isn't 1 and
  [0264] <= 4; the step counter [009B] counts to 12 first, then 16% a step; each patrol adds 2 to [0264] (so about three
  in all) and **a won fight resets [009B] to 0** (12 free corridor steps). [009A]=1 only on Silk's square (id 3) and
  (1,8) facing W (id 20): both safe rests; **(8,13), Silk's square's only exit, is id 4 and sets [009A]=0 again**, so
  the safe flag doesn't carry. From the save the patrol came at (6,14) every time, with three seeds (the second id-37
  step after (2,13)).
- **The patrol (68, ledger `patrol68_walk`):** three lost tries (unbuffed; then buffed but our casters silenced or held
  in round 1, GARRET carried off the map, status 3), one walk-round restart; **won on try 4 from a camp door at (5,13)**
  (the last id-0 square before it): Bless, Prayer, PfE 10' x2, Minor Globe + Mirror on NESSA, Resist Fire on all, then
  step on: DBF on the knot, Silence on the champion's square, Hold Person, Flame Strike, Cone, Ice Storm, fighters
  guarding round 1. ALWYN dying, bandaged by the end rule (status 4). Then Silk's square: rest.
- **(7,9) 'hidden guards ambush'** (id 6, [0262]&4; 4 sorcerors, 3 driders, 2 sorceresses, 2 priestesses in a line on
  the two rows straight N of our front): try 1 lost (HALDOR 135 -> dying in round 2; Silences late); **try 2 won clean:
  NESSA's DBF centred (25,11) on the line itself, KELVAN and HALDOR inside with Resist Fire (5 of 11 died at once)**.
  The squad room in 69 placed its 12 the same way and fell to the same plan.
- **(9,6) the temple, ATTACK:** 8 drow in one knot 11-14 squares off: DBF r1, won clean (only a drow long sword, chain,
  arrows; not taken: packs full). The lightning doors (ids 33-35: by facing) and the pit (Silk's warning: no fall).
- **68's teleports by hand, never walk.py** (ids 24-31; most add 'A MISSILE STRIKES THE PARTY'): walk.py looped through
  them for 2.5 game hours (NESSA dead, two at 2-3 HP: reloaded). The way: (3,1) E onto (4,1) -> (8,2), W (7,2), W onto
  (6,2) -> (9,1), no missile either; then E along row 1.
- **The iron golem (10,1) facing E** (no medallion): its gas before our first turn left the **same HP** with three seeds
  (43/65/52/38/19/0: NESSA dying): TOMAS bandaged her, ALWYN Healed herself, the fighters cut its 120 HP in two rounds
  before it acted again. No rest or FIX on the runes and golem squares (camp has no REST): cure by camp casts.
- **The Fire of Night (13,1) destroyed** with the vials ([0260] 19 -> 23). Then back to **(1,8) facing W (id 20: 'IT
  SEEMS SAFE TO REST HERE', [009A]=1)** to rest before the temple, and (15,1) LOOK, E, YES: **69 at (0,0)**.
- **Kalistes' Temple (69):** row 0 and x 14 to (14,3) (no wanderer), the **squad room (14,2) ATTACK** (6 priests +
  6 priestesses in a line N of our front): Silence on both ends (ALWYN's went off a turn later: `aimq.py`), DBF (25,11)
  (6 dead), won clean (6 cloaks, drow chain: not taken). **Rested there** ([00A2]=1). Traned can still rejoin:
  [018F]=0, [0270]=0.
- Ledger `p173.csv`: 5 won (patrol, ambush, temple, golem, squad room), 4 lost tries (patrol x3, ambush x1), 2 restarts.
  Estimates `est_patrol68c/d/e.txt`, `est_ambush79.txt`, `est_temple96.txt`, `est_squad.txt`.
- **Save: slot H = `pools/p173s_end`**: 69 (14,2), the squad room, rested, all spells. No member lost.
- For the Coach: (1) `cast.py` after `k.py c` (and fight.py's own cast at times) returns with no aim when the spell
  goes off later in the round: Silence's AIM then opens during another member's turn and fight.py aims it 'foe -> foe'
  (`aimq.py X Y` aims it where planned); (2) a cleric's menu without CAST at her turn was a drow priestess's Silence on
  her square: moving 2 squares out gave CAST back the same turn; (3) fight.py stops at every call while a member is held
  and no dispel is planned (`dispel=NOBODY:9` lets it go on); (4) fight.py's FIREBALL/CONE 'no target -> foe' fallback
  aims at a foe next to us (try 1's back line burnt); (5) walk.py loops through 68's teleports (above); (6) after a fight
  whose foes are all at 0 HP the game still runs the round: GUARD the rest, then NO to CONTINUE BATTLE.


## Player 172 (2026-12-14; the Lead's tracker: player_173): the tower's way down, the Descent (ECL1 35) mapped and its west half played

- Lab `~/gbr/player_lab/p172/` (p171's scripts; ledger `p172.csv`; estimates `est_*.txt`). New: `step.py DIRS` (turn and
  step, Return through texts, stops at a question or a fight), `tmap.py` (the map with each W/N wall's **type** digit and
  the ids), `restore.sh KEPT` (a kept save back into slot H and boot), `descent_notes.md` (block 35 by square, from the
  ECL and GEO1 block 35: every event, the rest rules, the wanderers, the exits, addresses).
- **The way down from the tower (block 48 0x82B7):** a stairs-down wall (type 8) leads to the Descent only when **[0011]
  = 3**; [0011] is not the live facing (it read 0 whatever the party faced) but the facing the scripts set, so on L4 the
  (2,14) stairs are plain stairs (to L3 (5,13)). The Descent's stairs are **(3,8)'s west wall (type 8)**, reached
  from the centre through the inner room's doors (the map is shared by every level; only the ground floor tried): walking from (4,8) W onto (3,8) and pressing forward
  facing W gave 'THE PATH DESCENDS TO THE DEPTHS' (done from the ground floor). Level by level down: L4 (2,14) S -> L3
  (5,13); L3 (5,15) S across the edge to (5,0), E to (6,0), E wall -> L2 centre (8,8); **(5,2)->(5,3) S is a type-4
  teleport out of the centre** (L2 -> (13,6), L1 -> (13,0)); L2 (15,11) E -> L1 centre (8,8); L1 (13,0) N -> centre
  (5,2) -> back out -> (15,5) E -> the ground's centre (8,8) -> (4,8) through the inner room (a set fight there, below).
  The roof's debris hits one member for 4-8 a step on L3/L4.
- **The tower's ground-floor inner room (4,8)** held 3 swordsmen, 7 Banite clerics, 2 drow priests, a drow sorceress
  (not in Player 171's notes): DBF on the knot, Silence x2, fighters on the adjacent clerics; won clean. Its treasure
  ends with the book's row 22 (Darts, Light Crossbow, Clerical Scroll, Trident, Dagger, Elfin Chain): not taken (all full).
- **The Descent (ECL1 35):** arrival (0,2) facing E; doors are wall type 10 (walk.py `--special 99`). Played: the wagon
  room (wave 1: 9 drow priests; wave 2: 7 enormous, 4 giant, 5 phase spiders; **no third wave after a clean wave 2**,
  0x8942); the coach (4,5): **GET IN always succeeds, SLIP BY always fails** (b41 0x81BB: RANDOM 2 against the menu
  index); GET IN -> PARLEY -> the hall: AGREE to the ransom (10 gems, 100 platinum, 583 XP each, a light crossbow,
  drow chain, drow long sword) and out at (4,11). **The west part is closed off by the drow legions** (7 priests,
  5 priestesses, 2 sorcerors, 1 sorceress): from (2,9)/(2,10) E through the door you surprise them (b41 0x84D4).
  **Traned** (her room (1-2,9-10), the 3rd step): an NPC ally the party can't steer: she walked into the legions'
  knot and died (try 1, reloaded); fought them first without her, then took her (YES).
- **The east half:** from the legions' room the only ways east/south cross **the barracks (8,13)/(10,12)** and then a
  ladder with a **footfall** square ((10,15) or (14,6): it arms the shackles' umber hulks). Barracks: entering shows
  'THEY SEEM EMPTY'; **camp there, then LOOK**: 5 sorcerors + 3 sorceresses placed among the party (try 1, no
  protections: restarted at round 2; try 2 with Resist Fire on six and Globe of Invulnerability on NESSA: won, Traned
  bandaged). **The pens (12,9-11)** are on the only way to the SE: entering from (12,12) N with Traned, YES to her
  disguise: 6 sorceresses + 2 champions among us (same protections; won, ALWYN bandaged; the champions fled); she comes
  back poisoned and asks 'LET HER GO?': NO keeps her (Neutralize Poison), so she can be **lost healthy at the king
  pillar (0,13)**: [018F] stays 0, the condition for her to rejoin in Kalistes' Temple (block 69). The way to the
  68 exit: (13,13) ladder S to (13,15), E to (15,15), the ladder E **across the map edge to (0,15)**, N past the pillar,
  (3,14), and **the shackles (4,14)** (both (4,14) and (4,15) are entered through doorways): 7 umber hulks + 27 carrion
  crawlers; DBF x2 on the packed mass, Prayer, Flame Strike, fighters guarding: won clean. A wanderer (ogres and Zhentil
  mages) at (14,13). `temple_notes.md` (lab): blocks 68, 69, 71 from the code, unwalked.
- **Silk's level, ECL1 68** (arrival (7,15) N; `temple_notes.md` has blocks 68/69/71 from the code): Silk at (7,13)
  (reached (8,14), (9,14), (9,13), (9,12), (8,12), (8,13), W): APPROACH, YES: she joins; her square is a safe rest. The
  guard station (12,13): 4 sorcerors, 3 driders, 2 sorceresses, 2 priestesses among the party (try 1 lost to Hold
  Person on the fighters; **try 2: Silence aimed on the sorcerors' own square with our fighters inside**: won clean).
  (12,13) E runs **ECL 71 on the same map** (the prison): guards (14,12) (ATTACK: the keys), the cell (10,11) (the
  swanmays freed, Silk's gifts: 2 scrolls, 3 drow long swords, drow chain: not taken, all full; Silk leaves, [025E]=3,
  her amulet), the lab (14,5) (ATTACK: 3 Pets of Kalistes, 2 stone spiders, 4 sorcerors: won clean; Liil), **the vials
  (14,9)** (Essence of Pure Light, [0260]=1). 71 has no safe rest (every rest brings a patrol): rest at Silk's square.
  The chest (3,14) for the iron medallion: every member failed PICK LOCK (no thief; KNOCK not memorized).
- **Where it stops: the corridor patrols of 68** (id-37 squares; 5 sorcerors, 2 champions, a drider, 4 sorceresses):
  met twice walking from (3,14) toward (15,1): try 1 at (1,11) at range (restarted at NESSA 7/64), try 2 placed among
  us at (5,12) (a round-1 restart). **HALDOR had his 2 Javelins readied instead of his Scimitar** (when it happened is
  not known; after the lab): fight.py looped on 'HALDOR strikes' with no TARGET in his aim. Fixed in camp before the
  end save. **Save: slot H = `pools/p172s_end`**: (2,14) on 68, after the lab and the vials, Silk gone, spells partly
  spent (rest at Silk's square (7,13) first).
- Rest: the dark wells ((2,0), (3,0), (2,6), (11,11), (13,12), (7,15)) and prison cells are safe; camp FIX heals.
- For the Coach: fight.py loops on a member's melee when no weapon is readied (no TARGET in the aim: HALDOR, above); cast.py after a k.py `c` sometimes lost the turn (TOMAS twice): open the list and read it first; fight.py's DBF@group sometimes logs 'no target: exit the aim' yet the fight goes on as if cast
  (both times most foes died); a Heal aimed at a square two figures share lands on the top one (move the other off first);
  my own Return loop chose ATTACK at the coach's ATTACK/PARLEY menu (the default): read the menu before Return.

## Player 171 (2026-12-14; the Lead's tracker: player_172): stretch 9 done: Manshoon driven off, nobody lost

- Lab `~/gbr/player_lab/p171/` (p170's scripts; ledger `p171.csv`; estimates `est_*.txt`; `tower.loadout` = realm.loadout
  with the clerics' level-20/21 slots filled: they had 10 empty slots each). Archive `player_lab/player171_lab.tar.gz`.
- **Overland (ECL1 block 17):** REALM from Limbo lands at (10,3). The place grid (rows of 38 bytes, block offset 0x19B0,
  row 0 at 0x1BEA after Ungleow): **file byte = address - 0x7FFE + x** (P168's (6,0) for the Aerie fits). Place 15 =
  0x830B 'OUTSIDE THE CITY OF ZHENTIL KEEP' -> NEW_ECL 19, at **(0,4)** (also (0-1,4), (0-2,5)); (9,3) is a farmyard.
  A wanderer at (3,3): 8 giant skeletons + 4 spectres (DBF x2, TURN x2: nobody touched; 8 gems).
- **Zhentil Keep, ECL1 block 19** (ids by `[002D]&63`): 1 (7-8,15) the gate: PAY 50 platinum / BLUFF (a stat vs 15-17)
  / ATTACK / **GROVEL (passes, no roll)**; 12 (15,14) **Mabril** (YES: journal 36, 23; [00F7]=1); then from (14,9) step N
  to (14,8) and **walk into the north wall** (on-move: x14 y8, facing N, [00F7]=1): 'YOU PASS THROUGH THE WALL' -> the
  tower at (0,15). 4 (3,10) the office: 10 gems (one member pays), then 5 (3,9) the training hall (TRAIN / CHANGE
  CLASSES menu; `train.py` works). 18 (11-12,14-15) the tavern: **the safe rest** (on-rest: no wanderers on id 18 unless
  the alarm is up). 21 (2,14) the Mace +4 for 10 gems; 17 (3,15) the wounded man (Lamp of Vigilance, a drow fight: not
  taken); 2/3 (6,14)/(9,14) drow barracks (avoid); 9 (7-8,8) the wagon gate. HALDOR carried 227 gems.
- **Manshoon's Tower, ECL1 block 48 (+ block 49's events)**: one 16x16 plan reused for every level ([00A1] = level,
  0-3 then 4 = the palatial chamber); wall types 3/4/5 are doors/teleports, 8 stairs down, 9 stairs up (walk.py needs
  `--special 10` here: its default treats type 5 as a warp). Exits to the city: (15,15) and (0,15) facing S (stairs
  down at y 15). The route used: the front court (secret way) -> **the north gate alarm** (4-6,10-11: one set fight,
  8 warriors + 2 swordsmen + 2 champions + 2 red mages) -> through (5,10) N to (5,8) -> stairs **(8,8) facing W** ->
  L1 at (15,5): **fanatics (15,2)** (11: rogues, Zhentil mages, Banite clerics; LEAP BACK OUT? only bounces you) and
  **Zhentil guards (14,3)/(13,3)** (14) -> teleport **(13,0) N** -> L1 centre (5,2) -> (8,8) up -> L2 at (15,11): **the
  dragon ambush** row 9 (4 black, 4 green, 1 red, both sides) and **the adjutant (13,7)** (beholder MR 255 + 2 fire
  giants, 3 ettins, 2 salamanders; treasure: a ring, 10 bolts +4, 10 darts +4) -> teleport **(13,6) N** -> L2 centre:
  **the gelt** (ids 24-26 at (8,3-7), (3-7,9)): on its first gaze square 'WILL NESSA UTTER THE POWER WORD?' YES: blinded
  ([0161]=1), no damage -> (8,8) up -> L3 at (6,0): W to (5,0), **N across the map edge to (5,15)**, the lower chamber
  (the diagram; the necklace (5,14) springs the crystal trap: skipped) -> **(5,13) facing N, stairs up** -> (2,14) the
  palatial chamber: **SHOOT** (needs an item of type 22-27 in the party: KELVAN's Fine Long Bow, type 26): the book
  burns, Manshoon flees, [0162]=255, the roof collapses (upper floors fill with debris from now on).
- **The way in by the main gate** (block 49; met on the way OUT to train): the tax (12,14-15): RESIST, NO to 6 a head,
  then **offer more than 3 a head** (19 for six: 'AGREED'; 18 or less: the guards fight); paying also marks the
  questioning passed. The liches (10,12-14): **RESIST four times** unmasks 10 Zhentil mages (one fight, then pass);
  ALLOW lets them find the Horn and attack (8 + 2 liches). The questioning (13,12), not met: 'entered before?' must
  equal the entry count (1st visit NO, then 1, 2), and facing W 'a gift from Thorne?' YES with the Horn.
- **Wanderers in the tower** ('SERVANTS OF MANSHOON', 7 kinds, each once): rogues + mages; brutes (otyughs, ettins);
  dark lords + warriors; **the caster nest (2 Banite clerics + 6 red mages, 1-4 squares round the party): two round-1
  restarts, then avoided by a new seed** (try 1: KELVAN dead in round 1 from full HP with nobody else hurt; try 2: Hold
  missed both clerics, TOMAS 7/73). The shaft squares (31-34) gather 'evil forces' (a 14-foe pincer at (8,2)).
- Fights (ledger `p171.csv`, estimates `est_*.txt`): 13 won; fanatics try 1 lost (KELVAN dead in round 2 after 86 in
  round 1; terrain had flagged him: Part III, the danger line read but no order answered it); try 2 won with KELVAN
  unconscious (Mirror Image, Barkskin, PfE first; bandaged). Trained GARRET fighter 21, ALWYN cleric 21 (Zhentil Keep).
- For the Coach: walk.py's default `--special 5,10` blocks Pools' type-5 doors; `loot.py` names are garbage in Pools and
  the treasure chain past 40 items wasn't paged (block 49's 2 treasure items after the 10 mages' gear were left);
  `ledger.py add --left 0` writes won_clean even when a member died (fixed by hand).

## Player 170 (2026-12-14; the Lead's tracker: player_171): Thorne dead, the Horn of Doom, nobody lost; trained in Limbo; gear back

- Lab `~/gbr/player_lab/p170/` (p169's scripts; ledger `p170.csv`; estimates `est_*.txt`, one per set fight, written
  before round 1). New: `retrieve.py "IDX:N ..."` (Elminster's STORAGE: TAKE the first N stored items to member IDX, in
  store.py's deposit order), `dragons.loadout` (Resist Fire in the clerics' level-2 slots, Cone of Cold for Hold Monsters).
- **Thorne's Cave, ECL1 block 34** (`coach4/ecl/b34.txt`; ids by square: an `amap.py`-style listing in the run's notes):
  the arrival plays at once (LOAD_MON 26 x2: **2 red dragons**, 88 HP). Ids (0-based ON_GOTO): 2 (9,12) the prisoners
  (YES, YES, YES: Raizel joins, 500 XP); 1 (4,13) the captives' belongings (**two Plate Mail +2, not +4 as the book's
  list**; Banded +4, Elfin Chain +4, Light Crossbow +4, Short Swords +3/+2, Sling +4, Bolts/Arrows +4, Long Sword, Club);
  7 (15,12) a red dragon at its hoard (ATTACK: it is surprised; Bracers AC 2, Silver Shield +3, Long Sword +4, Mace +4,
  Flail +4, a Ring (+0, effect 61: fire resistance?), Necklace of Missiles, Arrows +4); 6 (9,6)/(8,7) the old man
  (Helm +4, Trident +4); 3 (15,8) the first horn; 12 (6,4) the second; 28 (5,1) **2 green + 2 red** (a fight every
  route to Thorne crosses); 17 (2,5)/(2,6) **3 red**; 18 (3-4,7) **Thorne (110 HP) + 7 red** (YES to his question);
  19 (3-4,9) his hoard (money); 30 (0,13) the gate to Limbo. Avoid 22 (6,9) and 23 (13,1) (3 and 4 red), 13 (7,14) after
  the second horn (16 dragons: YES leaves quietly), 41 (1,12) umber hulks, 21 (13,10) purple worms; 27 (13,6) and 32 (1,9)
  are money vaults that set the detour flag [0151] (then 5 dragons at 10 (6,2)). **Rest only on id 39** ((0-1,0-2),
  (10,9), (10,10)) until Thorne is dead, then anywhere (the on-rest script).
- **Wanderers (8265):** the first comes after 25 steps on a 6% roll (8 rogues); **after that every id-0 step once 25
  steps have passed brings a red + a green dragon, no roll, until four have come ([009F]=4)**: a reload replays them.
  The last one was met on purpose: paced 22 steps on the rest squares (1,1)-(1,2), buffed, then stepped onto (2,3).
- **Round 1 of the arrival: NESSA and KELVAN had no CAST in their menu** (TOMAS cast Prayer); from round 2 on, everyone.
- **Fights (ledger p170.csv; estimates before round 1):** the arrival (bare-handed fighters, AC 6: DBF r2, Cone; nobody
  down), 8 rogues, the hoard dragon, three dragon wanderers (one round-1 restart when surprised; one restart when my
  rest.py ran into a fight walk.py had stopped at; one round-1 restart: NESSA down), the gathered 4 (DBF on the knot,
  all saved; a second DBF), the waiting 3 (guard in place, DBF on their line), **Thorne: Resist Fire on all seven,
  Protection from Evil on four, Fire Shield (cold) on NESSA, from (4,6); DBF r1 on 4 dragons, r2 on 3, Dispel Magic on a
  charmed KELVAN, the fighters on Thorne, Heal on TOMAS by hand, a third DBF on the west pair. Nobody down.** Raizel
  took her share and left; the Horn of Doom (journal 34; Elminster: journal 47).
- **Limbo after an outer dimension:** the menu has no STORAGE ([00A2]=1); MOVE ON: REALMS, THORNE, STAY. REALMS warns,
  destroys every plus item from the outer dimension (the Thorne loot went), then offers the stored gear: STORAGE, TAKE.
  Trained in Limbo (HALDOR 19, KELVAN 18, TOMAS 21, ALWYN 20, NESSA 19: learned **Power Word Stun**); GARRET stays 20.
- For the Coach: fight.py's HARM@NAME and touch cures still miss; `cast.py HARM` for TOMAS found no row (memo2.py's
  'Harm' on fighters is a misread byte); rest.py run straight after a walk.py that stopped at a fight pressed keys
  into the fight (check walk's exit before resting).

## Player 169 (2026-12-13/14; the Lead's tracker: player_170): the Aerie done, nobody lost; trained in Limbo; gear stored before Thorne

- Lab `~/gbr/player_lab/p169/` (p168's scripts; ledger `p169.csv`; estimates `est_*.txt`). New: `amap.py` (the area's
  walls, doors and event ids as text), `rt.py X0 Y0 X1 Y1 ["x,y ..."]` (walk.py's route, printed with each square's id;
  `SP=5`: Pools' hidden doors (wall 5 with a door bit) blocked, type-10 doors open), `blast.py [SPELL] [--dry] [--at=X,Y]`
  (an area spell at the centre with the most live, unheld foes within dist2 10 and none of ours within dist2 13; casts and
  aims with aim2.py), `drive.py "FIGHT.PY PLAN" "NAME=BLAST/BLAST/STOP"` (turn by turn: fight.py for the others, blast.py
  or a stop for the named), `go.sh` (reload H, new seed, camp buffs from BUFFS), `fx.py` (each member's effects).
- **The Aerie, ECL1 block 33** (`coach4/ecl/b33.txt`; event ids by square: `amap.py`): ids 1-4 are the four quarters
  (1 NW white, 2 NE black, 3 SE green, 4 SW blue) and 0 the middle: **every step on ids 0-5 counts; after 25, each step
  has ~6% of a wandering pack: 1-6 dragons of that quarter's colour** (0x82E9). Rest only on ids 20/21 (and (5,11)):
  (5,12), (2,12)-(3,13), (1,2)-(3,3), (12,5)-(13,6). Hidden doors (ids 22/32: the search text names the wall) link the
  SE quarter; the middle hall (id 6 squares around (7-8,7-8)) plays a count: 1 the duel (**WATCH**: journal 54; ATTACK
  starts 15 dragons), 4 six dragons, 5 a dying dragon (MAKE IT TALK: journal 70), 8 eleven dragons, 11 one.
  Nests: **11 (4,14) blue** (5 blue; blue steel key), **10 (4,1) white** (9 Zhentil mages + 3 white; silver key),
  **13 (11,1) black** (YES: 6 black; black iron key), **14 (11,15) green** (6 green; copper key). Others: 30 (0,6) the
  imprisoned green (ATTACK: 1 green), 19 (0,1) 3 white, 16 (5,4) Modthryth's 8 snakes, 26 (15,6) 11 followers,
  15 (10-11,4) the corpse pit (burning: 500 XP and 11 dragons), 31 (11,10) the skeletons' sword, 23-25 caches (search).
  The four-lock door 12 (7-8,2): USE KEYS with all four; 9 (7-8,1): Modthryth and two dracoliches; 17 (7,0) the gate.
- **Fights (ledger p169.csv):** the blue nest (a surround: 2 dragons each side): try 1 Hold Monsters first: held 1 of 8
  targets, KELVAN dead round 2; **try 2 won clean: DBF first** (18d6+18 kills an 80-HP dragon on a failed save, 40 on a
  save), east knot then west, ALWYN walked to GARRET and Healed. Wanderers (5 blue, no buffs up): two round-1 losses
  (DBF on 4-5, most saved; five full-HP breaths = 3 down): reloaded and walked again. The imprisoned green and the
  3 whites: easy. **The white nest: 9 Zhentil mages in three knots (one on each side) + 3 white**: Hold Person on the
  near mages, DBF on each knot (mages die even on a save), Heal, Dispel Magic on a charmed HALDOR; nobody down.
- **The rest of the nests** (all four keys, nobody lost): Modthryth's 11 followers at (15,6) stood in one knot 12
  squares off: one DBF killed all 11. The black nest: one DBF killed 5 of 6. **The hall's 4th entry** (2 white,
  2 green, 2 black around us; restarts 1-2 lost both clerics in round 1 to the south pair's breaths): won on restart 3
  with buffs from the door square (10,7), the fighters cutting the near ones and a DBF on the west four. **The hall's
  count ([0143], read from memory: 5 after the dying dragon) goes up on every step onto an id-6 square from another
  square** ([00A2] was 0 again one step later): the hall's ring (7-8,6), (6,7), (9,7), (6,8), (9,8), (7-8,9) can't be
  crossed north-south without two entries, so **count 8 (11 dragons) comes on the next round trip south and back**. **The green nest**: 4 green start 15-20
  squares off in a diagonal corridor and fly in within round 1; try 1 lost the back three, standing together, to their
  cloud breaths; **try 2 won clean: DBF at range, the clerics moved apart (mv.py) in round 1, a second DBF** on the two
  that came in. SE quarter: search (LOOK) at (12,9) and (13,11) for the hidden east doors; (13,9) is a rest room.
- **Modthryth and the dracoliches** (id 9, behind the four-lock door at (8,2): USE KEYS): Modthryth is a BLACK MAGE
  (57 HP; Death Spell, Feeblemind, Cloud Kill, Ice Storm, Lightning Bolt) standing next to our front: KELVAN and GARRET
  cut him down in round 1; the dracoliches (80 HP; Charm Person: ALWYN charmed, TOMAS's Dispel Magic freed her) took a
  DBF and the fighters; **Power Word Kill did nothing to a 25-HP dracolich**. Nobody down. Money shared (1,000
  platinum, 400 gems, 16 jewellery). Mind Blank camp-cast on NESSA took (effect 123, 1,440 minutes).
- **The gate (7,0) leads to Limbo** (ECL1 block 18; facing W on (7,0), YES): the first arrival plays Elminster's island
  and his gifts (2 rings, Darts +4 x2, Sling +4: left, packs full), then **HEAL TRAIN STORAGE REST MOVE ON**: TRAIN
  (the party menu: `train.py` works there): HALDOR fighter 18, GARRET fighter 20, TOMAS cleric 20, ALWYN cleric 19,
  every name cyan; REST is a camp rest (rest.py). MOVE ON: AERIE, THORNE, REALM, STAY.
- **The passage to Thorne destroys magic items** (*seen*, a test from save H, then reloaded; block 18 0x96D6:
  TAKE_ITEMS for item types 0-74 unless [00A2]=1, which only an arrival from an outer dimension sets): every item with
  a plus went (armour, weapons, potions, scrolls, wands, rings +N, the Stone, the Eyes, the girdles); **kept**: rings
  without a plus (type 46), NESSA's Ring type 65 (+10), ALWYN's Cloak type 75, Mirrors, the Fine Long Bow. Thorne's
  first screen: 'THRUST THROUGH THE DIMENSIONAL DOOR, YOU FIND YOURSELF IN THE MIDST OF DRAGONS... WE ATTACK ON THE
  THIRD BLAST OF THE HORN!' and a fight at once (2 red dragons; ECL1 block 34). **Everything magic is now in
  Elminster's storage** (`p169/store.py`: STORAGE, VIEW, ITEMS, READY off, DEPOSIT, item by item; 88 items in the
  storage chain at DS:A7CA); saved `pools/p169zg_limbo_stored` (slot H, Limbo, camp, rested).
- **For the Coach:** a DBF/Fireball aim at a square the caster can't see shows only '(USE CURSOR KEYS) EXIT' (no
  TARGET): `@group` should pick a centre the caster sees; fight.py's touch cures still miss (cured by hand: MOVE next to
  the member, CAST HEAL, MANUAL, the arrow, TARGET).

## Player 168 (2026-12-13; the Lead's tracker: player_169): the Fire Giant Cave done, nobody lost; NESSA magic-user 18

- Lab `~/gbr/player_lab/p168/` (p167's scripts; the shared k.py, campcast.py, save.py (save.sh wraps it), loadout.py,
  train.py, terrain.py, fight.py; ledger `p168.csv`; estimates `est_*.txt`, one per planned fight, written before round 1).
- **NESSA's Ring +4** (ALWYN's) worn: AC -7 -> -8; her spare Ring +3 went to ALWYN. `loadout.py` picks the *first*
  RING that fits a step: with two rings of one name, unready the old one and trade it before readying the new.
- **The cave's door in the Steading:** stand on (15,0) in move mode (the 'EXIT' bottom line: Pools' move mode; arrows
  turn and move only there, at 'MOVE AREA ...' they move the menu light) and push north: 'THE DOOR LEADS TO A CAVE'.
  Leaving: on (3,15) push south ('DO YOU WANT TO LEAVE THE CAVE?'). **Door events fire on the push from the square,
  not on stepping onto it.**
- **The cave, ECL1 block 32** (search vector 0x8235, ON_GOTO 0-based by the square's id; `coach4/ecl/b32.txt`): id 4
  (5,12) the bribe (20 gems, 200 platinum and the cursed RING: left); 5 (7,15) the skull vanishes; 6 (8,15),(11,15)
  the endless corridor: the 12th entry of an id-6 square shows the skull: YES, YES, THROW IT AWAY ([0132] bit 0);
  16 (13,12) 10 fire giants; 7 (9,12) two hill giants: DEMAND, YES (Journal 86), 9 (3,7) the peephole (Journal 66),
  10 (3,6) 'DO YOU HELP THEM?' **NO, then leave by (4,8) southwards: the cave-in kills them, 250 XP, no damage**
  (YES costs the party the rockfall); 13 (10,4) loc 11 (7 fire giants, 6 assassins; Ungleow leaves); 20 (11,1) the
  ambush: **come in from (11,3) north through (11,2): 'FIRE GIANTS FALL AWAY... SURPRISED'**; 21 (12,3) is the
  ambush from behind (only before 20 fired); 14 (2,3) the envoy: YES, DEMAND MORE MONEY ('follow me': no guard fight);
  15 (2,5),(0,5) Ungleow (SIT DOWN gives Journal 53; NO to Manshoon: the fight); 22 (0,4) the dragons warned; 29 (0,2)
  the dragons (1 green, 2 red); 25 (0,0),(0,1) the tunnel out (facing W; it seals behind). **Rests hold on ids 34-35+**
  (the on-rest script: below 34 a rest is always broken): (6-7,12-13), (7-8,1-2), (12-14,1-2), (2,4).
- **Fights (ledger p168.csv; every planned one with its estimate before round 1):** the 10 giants (S3 in the
  corridor; 31 turns, nobody hurt: fire giants need a 20 against AC -10); loc 11 (S3, Hold Person on the assassins,
  Fireballs on them: the giants are fire-proof); the ambush (surprise; Hold Monsters on the shamans and elementals: no
  damage taken); **Ungleow: restart 1** (HALDOR 126 -> 0 in round 1's foe phase, not held: the 5 shamans stand in
  contact when the fight opens), **restart 2 won** (new seed, Protection from Evil on the front three: the shamans held
  and cut first, Ungleow held then killed, DBF + Fireballs on the assassins); the dragons (Hold Monsters x2; a red
  breath took the back rank to 20-35). Two wandering spider packs. No member lost.
- **Ungleow's treasure:** 1,000 platinum, 50 gems (SHARE), Javelins +4 (HALDOR), Fine Long Bow (KELVAN), Cloak +3
  (type 75, ALWYN's pack), a Ring (type 46, 1,000: NESSA's pack); trident and two-handed sword left. Dropped for room:
  HALDOR's 10 darts, ALWYN's dart, KELVAN's spare helm (VIEW -> ITEMS -> DROP works from the treasure screen).
- **Trained** at the barracks (5,8): HALDOR, GARRET, KELVAN, TOMAS one level each; **NESSA magic-user 18**: learned
  **Power Word Kill**; scribed **Meteor Swarm** and **Stone to Flesh** from her scrolls (**a scribe queue is lost if
  the party leaves camp before resting**: scribe and REST in one camp). Every name cyan.
- **For the Coach:** `fight.py FIREBALL@group` aimed (30,15) with ALWYN at (27,14) (dist2 10, inside its own AREA
  rule) and burned him 82 -> 25 (wandering spiders, (12,2)); the danger check (exit 22) stops for fighters at 97% HP
  against fire giants that need a 20 (the record dice, not the hit chance); `rest.py` on a loadout that doesn't match
  the slots sat in ALWYN's grimoire until its timeout; the first DOSBox memory read after a battle once failed
  ('START.EXE's code not found': the next call worked).
- Saves `p168a`-`p168p` (`pools/p168p_trained_scribed`: the Steading (9,10), rested, NESSA 18, slot H).
- **Back through the cave** (wanderers: 6 iron golems, 80 HP, THAC0 7, 14,550 XP each, killed by melee in 29 turns;
  7 salamanders; 5 umber hulks held): out by the tunnel (0,1) pushing W, YES: 'THE TUNNEL IS SEALED', overland (7,1).
- **The Aerie on the overland:** ECL1 block 17's place grid (rows of 38 bytes at block offset 0x19B0, row 0 swapped
  for the one at 0x1BEA once Ungleow is dead ([0134] bit 0)) puts place 29 (0x8B39: NEW_ECL 33) at **(6,0)**, one step
  NW of the tunnel. A second visit asks 'THERE IS A CAVE IN THE MOUNTAINSIDE. DO YOU ENTER?' (step away and back:
  `ovgo.py "DR UL"`).
- **The Aerie's gate (ECL1 block 33 init 0x805B, once: [0142] bit 0): 1 white, 3 green, 1 blue, 3 black dragons**
  in one knot 6-16 squares NW down a diagonal corridor. **Won on restart 5, nobody down** (ledger rows 'Aerie gate';
  estimate `est_aerie_gate.txt`). Restarts: 1, the DBF killed 4 but fight.py's default MELEE walked five members
  into the knot (2 dead); 2, everyone GUARDed, DBF killed 5, the white (outside the radius) and the blue breathed
  NESSA dead; 3, DBF killed 2, breaths and claws: 3 dead by round 2; 4, **'hold the door'** in the dead-end pocket
  behind the y=15 gap (29-30,15) (`mv.py`, new: moves the member whose turn it is to a square): the dragons never
  came to the door, they breathed through it and along the diagonal from 6-20 squares. **What won (5):** the restart-2
  plan plus **Globe of Invulnerability on NESSA** (camp-cast at the door: their Lightning Bolt and Stinking Clouds
  are 3rd level): everyone GUARD, NESSA DBF on the knot (most left at 3-40 HP), then Hold Monsters on the four
  nearest (the aim opened on her next action; finished by hand: NEXT cycles foes and NESSA; TARGET x4), KELVAN pulled
  back (`mv.py`) and Healed by ALWYN (touch: MANUAL, cursor Up, TARGET), then the fighters cut the held. Saves
  `p168v_aerie_door`, `p168w_aerie_door_buffed`, `p168x_aerie_gate_won` (inside, (8,15)).
- **For the Coach (the gate):** fight.py's default after a member's list (MELEE: walk toward the nearest foe) is what
  lost restart 1: against breathers a plan needs every member's orders to the end (a 'hold' default would help); its
  touch cures (`CURE CRITICAL WOUNDS@GARRET`) found no target twice; when its floor stop lands with an AIM open the
  next call doesn't finish the aim.

## Player 167 (2026-12-13; the Lead's tracker: player_168): the breach won without a death (try 7); Jeremy's save carried on; NESSA magic-user 17

- Lab `~/gbr/player_lab/p167/` (p166's tools; ledger `p167.csv`). **The breach, try 7 from slot H** (no plan on the
  board yet: (a)+(b) of Player 166's request; S1 wall and burn + S3 hold and cut). Restart 1 (seed 48227d02): TOMAS
  (no Resist Fire of his own) fell 53 -> 0 in round 2's enemy phase. **Restart 2 (seed bca7123a) won, nobody down**: DBF on
  (22,7) (the NW mages and their warriors' line in one radius) killed 2 NW mages, the third at 6; ALWYN's Heals kept
  TOMAS (7) and KELVAN (41) up; Magic Missile finished the NW mage; DBF #2 (33,19) left the SE mages at 8; **a Fireball
  on (34,19) killed the three 8-HP mages** (all 7 mages dead by round 4); TOMAS's Hold Person x3 and NESSA's Hold
  Monsters x3 held all 7 warriors left; one blow each. +121,797 XP each, +1,000 for the event. Kept
  `pools/p167a_breach_won`. **Then the Lead's 16:49: Jeremy won it too (2 tries); play goes on from his save**
  (`jeremy_breach_won_rested`, slot J's files renamed to H).
- **A save moved to another slot letter:** `SAVGAM<x>.PTY` names its members' files (`CHRDATJ1`..): renamed files
  alone don't load (LOAD returns to the menu). Change the six names in the PTY to the new letter (lab copy only).
  A stale `CHRDATH7` (Vala's file) was moved aside to `p167/stale_h7/`.
- **Aims (seen):** a spell's AIM menu cycles the caster in NEXT: `aim2.py X Y` NEXTs to a party member, then MANUAL
  from that known square to X Y (aimto.py's probe fails when the aim starts on a far foe). **Blade Barrier and touch
  spells refuse TARGET out of reach** (only EXIT shows): the barrier reached 3 squares from ALWYN, not 4. Hold Person,
  Heal, DBF, Fireball and Hold Monsters aimed at once or on the next action, as before (not settled what decides).
  `tgt.sh` targets held figures too: give it the unheld foes' HP ('HITPOINTS \(123\|72\) ').
- **On the way:** purple worms in Vala's cave (8,8) (5, 68 HP: `fight.py` with NESSA's Hold Monsters and Flame
  Strikes, won, nobody hurt badly); undead twice on the overland at (25,2) and (12,2) (8 giant skeletons, 4 spectres:
  TURN, Fireball; turned spectres count as gone for fight.py's 'no foes left'). Minis seen west of Vala's cave: a large
  farmhouse (20,2), a small stockade (14,2) (not entered).
- **Training:** NESSA purple after the breach: the Steading's barracks (5,8): **magic-user 17**, learned **Power Word
  Blind** (8th: Mass Charm, Otto's Dance, Power Word Blind offered). Every name cyan. Save `pools/p167b_nessa17_steading`.
- **The Temple of Tyr (stretch 5), done on Coach 4's plan** (`shared/plans/tyr.md`, `tyr.py` legs; ledger rows 'tyr'):
  Priam's YES at Melvaunt (overland (20,5): the place grid in ECL1 block 17 at file offset 0x19B0, real x = grid x - 2);
  no rest at the entrance (camp has no REST/FIX on the ground floor: as the plan says); camp buffs; door save.
  **Fight 1** restart 1 was my own error (a Prayer's aim keys went into ALWYN's delayed Hold Person: TOMAS held);
  restart 2: NESSA's DBF at (32,13) in the surprise round killed the vampire cleric, a black mage and 3 swordsmen;
  `fight.py` finished it (16 turns). Office (9,4): FIX heals only; **REST re-memorizes** (FIX doesn't). Altar: SCRUB
  PAINT, the blessing. Brimwulf's test, the ritual's third option ('THE RITUAL IS SUCCESSFULLY PERFORMED'), one earth
  and one fire elemental (`fight.py`, no damage), the Lamp, the armoury (6 items: Elfin Chain +3, Helm +3, Quarter
  Staff +4, a Wand (type 51, +1, 3,200), Two-Handed Sword +3, Hammer +4; packs nearly full: Helm to KELVAN (worn: AC -9),
  Wand to TOMAS, Hammer to ALWYN), the vault (5 neo-otyughs: **DBF's TARGET refused inside the vault** (no line);
  Hold Monsters and melee; the ghost's Ring +4 (protection, type 59) to ALWYN, for NESSA: open), four braziers, the
  bells once, the relics (Priam stays), leave. Saves `p167c`-`p167g` (`p167g_tyr_freed`). **tyr.py notes for the
  Coach:** the stairs' YES/NO ('STAIRS GO DOWN HERE...', 'STAIRS HERE LEAD DOWNWARD...') is not in its table (answered
  by hand: `p167/stairs.sh`); after the bells the leg walks back onto the ropes and loops (STEP AWAY x3); the braziers
  leg runs past a 590 s timeout (resume `--from`).
- **KELVAN ranger 16** at the barracks (`p167h`). **The Hill Giant Steading (stretch 6)**, on an event map of ECL block
  21 (ids 0-based): **Kardal's tip only when the tavern (9,8) is entered facing E**; REST is refused on most squares
  (camp shows SAVE VIEW MAGIC ALTER EXIT): it held in the claimed private room (3,12) (4 evil knights, 6 swordsmen
  first), on the cloud giants' square (9,10) after they died, and at (12,1); not at the tavern, the barracks (5,8),
  (6,8) or the vault (12,0). The shaman's way is a forced chain: the gate (7,8) N, Kardal's RESCUE (6,4) (Journal 49),
  the rear guard (3,6) (CHALLENGE by GARRET: 7 ogres, an ogre mage), (5,0) (7 hill giants, 7 ettins, 5 ogre shamans:
  DBF x2, Cone, Prayer), the dragons (11,1) (black + white), **the shaman (13,1)** (with 10 hill giants, 6 ogre magi, 4
  ogres; his 4d6 opener took 14 from each; DBF x2, Cone x2, Prayer, Hold Person on him; 43 turns, nobody down). Vault
  (13,0) KNOCK: jewellery 16, gems 40, 300 platinum taken; a Scimitar +3, a Ring (type 46, 1,000) and a cleric scroll
  left (packs full). `walk.py` in the Steading needs `--special 99`. Then **trained: GARRET fighter 18, TOMAS and ALWYN
  cleric 18, HALDOR fighter 16**; every name cyan (the selected name shows white: move the selection to see its
  colour); rested on (9,10). Saves `p167h`-`p167q` (**`p167q_trained_rested`**: the next run's start, slot H). Not
  done: the Fire Giant Cave (door (15,0) N); NESSA's Ring +4 (with ALWYN); the minis (20,2) and (14,2).
- Tools: `memo2.py` (each member's memorized spells; high bit = cast), `newseed.py` (a fresh RandSeed: a new seed for
  a restart), `enter.sh` (slot H -> new seed -> into the breach), `aim2.py`, `names.py` (the party list's colours:
  purple can train).

## Player 166 (2026-12-13; the Lead's tracker: player_167): Vala's four items; the breach not won; the party trained

- Lab `~/gbr/player_lab/p166/` (p165's tools; ledger `p166.csv`, 48 rows). Done: a Zhent patrol on the overland; **Vala
  joined** (the Silver Shield +4 to HALDOR); **all four talismans** ([01AD]=15): the Worldstone (hill giants), the
  Crucible (6 fire elementals), the Oakroot (SEARCH; 5 earth elementals), the Lindenwood (7 wraiths, 17 skeletons, a
  lich: DBF to 66, then TURN); wandering spectres x3 (TURN), the (5,3) ambush (5 Vaasan warriors, 3 drow wizards).
- **Vala's cave, ECL1 block 37** (ON_GOTO 0x82BF; `evmap.py`): 1 (1,8) giants 'Silver Lady?' YES; 2 (3,8) and (9,8)
  giants: without Vala, **BLUFF** passes whenever CHA > a 0-17 roll (0x9AA4: CHA 18 always passes); 3 (2,5-6) Vala's
  office; 4 (9,0) the Worldstone; 10 (4,12) the coffins (facing W from (5,12)); 12 (11,4) the Crucible, reached through
  (10,2); 14 (6,14) the Oakroot (SEARCH); 9 (14-15,7-9) **the breach** (0x8C73): the four items, then 12 Vaasan warriors
  (fighter 18, 123 HP, THAC0 4) and 7 Vaasan mages (MU 11, 44 HP, Minor Globe); 19 (1,11) vampires; 11 (5,3),(6,5)
  Vaasans and drow. Rest is quiet on ids 3, 25 ((1,5),(3,5),(1,6),(3,6)) and 26 ((8-9,5-6), (0-1,13-14)). The exit is (0,8) facing W.
- **Leaving the cave before the breach is safe** (code, 0x8206-0x827F, 0x8C97, 0x9161): Vala 'stays and takes care of
  the Vaasans' ([01AA]=1, she leaves the party); at the breach she 'rushes to your side' (NPC_ADD) and the quest goes on.
- **Training (the Lead's 12:04 order):** Limbo's TRAIN can't be reached from the Realms (Cluebook p.15: Limbo only from
  an outer dimension); Taydome's hall is abandoned (ECL1 22 0x8EE5). **The Hill Giant Steading** (overland (8-9,2),
  ECL1 block 21): TALK at the gate (the giants let 'mercenaries' in); the barracks at **(5,8), id 33** ('ALL MANNER
  OF MERCENARIES...': YES; 0x9CA6, PROGRAM 0 opens the party menu with TRAIN CHARACTER; free). On the way in: (7,13)
  hill giants' insult (NO still fights: 10 hill giants), (7,9) the ogre-ettin brawl (DUCK: the 8 ettins attack). Two
  visits (the first visit's repeat picks hit the wrong name: the pick cursor starts on the current name; `train.py` now
  reads the white name off the screen): **NESSA magic-user 16** (learned Mind Blank), **GARRET fighter 17, TOMAS
  cleric 17, ALWYN cleric 17, HALDOR fighter 15, KELVAN ranger 15**; every name cyan at the end.
- **The ability edit (Jeremy's 11:40):** `maxabil.py` (CHRDATH1-6.SAV; backup `p166/bak_abil/`): every base below 18
  to 18 (a girdle-raised current kept), fighter classes' exceptional STR 100 (male) / 50 (female). The game
  recalculated AC (DEX) and THAC0 (STR) at once (KELVAN -8, GARRET -13, NESSA -7, TOMAS -9, ALWYN -11, HALDOR -10);
  **max HP was not recalculated from CON** (only the new levels' HP came in at training). Meteor Swarm shows on SCRIBE
  but scribing does nothing at MU 15 or 16 (the scroll is kept).
- **The breach: not won; stopped by the stuck rule** (ledger rows 'vaasan breach'). Tries 1-4 lost (DBF on one mage
  group, the other group's Fireballs and Lightning killed a cleric; Haste aged 4 members in try 4: reloaded, no age
  kept); try 5: 2 restarts (cast misfires); **try 6**: restart 1 (DBF killed 1 SE mage; a Lightning Bolt killed ALWYN),
  restart 2 (NW warriors reached us in round 1; NESSA hit, no CAST: **her DBF scroll by USE still worked**), then the
  training, restart 3 (KELVAN's **Eyes of Charming charmed an NW mage** (effect 11); Hold Person: both saved;
  Lightning Bolts killed both clerics in round 1), **restart 4** (the wall-and-burn plan: two **Blade Barriers** killed
  2 warriors and hurt 2; **two DBFs killed 5 of the 7 mages by round 2**; round 1's check held, lowest 31; in round 3
  the 8 warriors left killed TOMAS and ALWYN). Slot H is the buffed door save.
- **Seen this run:** some spells open their **AIM on the caster's next action**, not at once (Cone of Cold, Blade
  Barrier, once a Cure Critical and a Destruction; DBF, Heal and the clerics' Hold Person aimed at once; not settled
  which rule decides), so a hit in between loses them (Talonius' Pools: any damage clears castAllowed for the round, cbtacts.pas, fxengine.pas; item USE needs only
  itemUseAllowed). **Blade Barrier: a 2x2 with the aim at its top-left.** Cures are touch: NEXT/PREV cycle only foes
  and the caster; reach a member with MANUAL and the cursor keys. BANDAGE shows for a member beside a dying one. Haste
  ages its targets a year in a fight too. Scrolls and wands must be READY (a free hand) before USE; KELVAN (ranger 14)
  couldn't ready a mage scroll. Drow wizards shrugged off a Cone of Cold (magic resistance); Slay Living on Vaasan
  warriors: saved twice (21 damage each). Hold Person (clerics, multi-target) held 3 of 5 warriors in the ambush; a held
  warrior died to one blow.
- **Tools:** `cw.sh SPELL [X Y]` (combat CAST: waits for the spell list, lights the spell across pages; aims only if
  an AIM opens), `holdall.sh`/`tgt.sh` (target every matching foe in an open multi-target AIM), `drive.sh` (fighters'
  turns until a caster or a fall), `loot.py` (the treasure list), `grim.py NAME` (a grimoire's pages and free slots),
  **`fill2.py NAME 'SPELL; ...'`** (queues and answers **KEEP**: Pools asks 'SPELLS OK? KEEP EXIT' and
  `camp.close_memorize` answers EXIT there, which **drops the queue**), **`cc2.py CASTER SPELL [TARGET]`** (camp cast on
  another member: reads the lit name off the screen; campcast's `camp.select` doesn't work on the WHOM list),
  `train.py N`, `maxabil.py`. Camp REST shows 00:00:00 and does nothing when nothing is queued; **FIX** heals and
  re-memorizes in one go.
- **Not done:** the Lead's 20:18 (1) Player 164's items by save edit (their bytes weren't logged). **No code-change
  difference** (no comparison with our engine this run). Save: slot H = `pools/p166r_breach_door_trained_buffed`
  ((13,8), camp buffs cast, all full).

## Player 165 (2026-12-12/13): Thar done: Bostell freed, Ruoln evaded, Kimarr killed, Sasha pleased

- Lab `~/gbr/player_lab/p165/` (p164's tools; ledger `p165.csv`, 11 rows). Slot H as kept by Player 164 was the hall
  **before** FIX (HALDOR 0/120 status 4, 00:12); FIX at once gave 05:17, all full (`p165a_fixed`).
- **The keep's events** (`evmap.py`: the GEO info byte & 63 per square; ECL1 block 22's ON_GOTO at 0x84B0 maps id to
  routine): 6 Ruoln (7,11) **EVADE** (code: REFUSE and KILL fight him as a grand mage with giants; AGREE takes him
  along); 10 Bostell (5,10): 6 ogres, then **BREAK CHAINS**; 16 Kimarr's wrath (6,4): 3 hill giants, 2 fire giants,
  a cloud giant shaman and mage; 9 drow reception (7,7): ATTACK and GREET both fight, LEAVE steps back; 18 drow round
  the corner (10,3): forced; 19 Quil's door (11,6): listening (YES or NO) wakes the patrol squares (id 3), one patrol at
  (10,6); 22 (13,3): a note teleports to (11,6) and marks the intrusion; 20 Kimarr (9,5).
- **The only way into (9,5)** is from (9,6) (`reach.py`: the walls), through (10,3) and (11,6). The note at (13,3) and a
  YES to 'retreat?' both make Kimarr 'unhappy': the fight starts at once **without Bostell and the army**. With Bostell
  freed and the army ([00C1] 0), **4 Phlan warriors** fight with us. Then 'GO WITH QUIL?' YES: Sasha pleased; the
  keep is safe; Quil leaves the party at the entrance (the next 'ENTER?' re-enters it).
- **Fights** (all won, no death): ogres (melee); the wrath (Silence on the shaman, Hold Monsters held 2); the drow
  reception (try 1 reloaded: Silence x2 and MM resisted, both clerics held; try 2: **Cone of Cold x4**); the drow corner
  (try 1 reloaded: three held, NESSA silenced, a Dispel misaimed; try 2: **Delayed Blast Fireball at once** on the
  champion's cluster killed 4 before they cast, Dispel freed three); a patrol; **Kimarr**: 5 fire giant mages, 6 cloud
  giant mages, a **blue** dragon (80 HP; the Cluebook says black): Globe, Mirror Image, Prot Evil 10', Bless, Prayer
  in camp; DBF on the cloud mages (the dragon too: 80 to 16), fighters on the mages beside them, Cone, Flame Strike.
  KELVAN fell to 0 twice (bandaged, status 4, kept), ALWYN once. Loot: three Mage Scrolls (Meteor Swarm / Read Magic /
  Detect Invisibility; Minor Globe / Prot Good 10' / Stone to Flesh; Cone of Cold / Hold Monsters / Burning Hands), a
  ring, a Ring of Protection +1; dropped TOMAS's Bracers AC 7, three spare Mirrors, a spare Ring of Protection +1.
- **New lab scripts:** `foes.py ID..` (a Pools foe sheet from MON1CHA.DAX with the party record's offsets: HP, levels,
  **memorized spells**; AC/THAC0 aren't on disk), `evmap.py`, `reach.py X Y [special] [avoid x,y ..]`, `campcast.py
  CASTER SPELL [TARGET]` (camp MAGIC CAST; TARGET only the caster himself: `camp.select` fails on the WHOM list),
  `ft.sh [WANT] [WANT2]` (a melee turn with the follow-on attacks), **`aimto.py X Y`** (MANUAL starts on the aim's
  current target, not the caster: it steps until a party member is under the cursor, then walks to X Y and TARGETs),
  `pick.py` (the densest foe), `drowloop.sh`, `finalloop.sh`. `fight1.sh` fixed (two-word names miscounted the foes
  left; MOVE/ATTACK continues). `ALLY=PHLANARIAN` keeps turn.py off our allies.
- **Not done:** the Lead's 20:18 (1) items back by save edit: their bytes weren't logged by Player 164 (Short Sword +2
  and Hammer +1 are below what everyone wields; the scroll and the type 75 item need their bytes). HALDOR's wand could
  not be USEd in a fight (the item list answered no key: open).
- **rest163.py** says 'broken' in the keep too while REST and FIX ran to the end (the Coach request covers it).
- **Final save: slot H = `pools/p165q_thar_done_rested`** (Taydome's Keep (7,15), 15:51, camp, all full, every slot).
  No difference needing a code change.

## Player 164 (2026-12-12): Phlan done, the fight addresses, three fights won; Taydome's Keep's hall

- Lab `~/gbr/player_lab/p164/` (p163's tools, plus the fight scripts below). Ledger `p164/p164.csv` (three rows).
- **HALDOR's extras by save edit** (the Lead's (b)): DURGIN.THG's Wand of Ice Storm, four Extra Healing, two
  Invisibility appended to `CHRDATH6.THG` (63 bytes each; the far `next` pointers chained, the last 0) and the item
  count `CHRDATH6.SAV` +0x1A6 = 15; loaded clean (`items.py`). Backup `p164/bak/`. Save `pools/p164a_haldor_kit`.
- **Fight addresses** (orig.py's `pools` entry): found in GAME.OVR by Player 131's forms (`p131/scanovr.py`): arena
  0xA6E0, figures 0xA583, cells 0x9EF5, ground 0x3EBA, loot 0xA7CA, clouds 29/28 (the rebuild's GDVars and C_Terr,
  read only). **Seen** in three fights: names, HP, AC, cells, status, effects, aim list; the loot read. The creature
  table runs on into an earlier fight's records with status 9: skip them. Ground table not checked yet.
- **Phlan** (east block 16; the exit west is (0,7) facing W -> west (14,7)): the fortune teller (west 3,3:
  5 platinum, HALDOR paid) 'SEEK OUT THE POOL TO THE NORTH'; the council chamber (east 5,8) empty at the start.
  **Kuto's Gate (west 0,4): Sasha's escort YES** -> three Cleric Scrolls, **each Restoration, Resurrection,
  Restoration** (TOMAS two, HALDOR one; every pack was full: TOMAS dropped his spare Cloak +2 and Bracers AC 6,
  useless under magic armour in Pools). Then Bane's hand takes Phlan; Elminster (Journal 15) throws the party back to
  the overland, the **Crater of Hulburg**.
- **The overland** (ECL1 block 17, `p164/ecl1_17.txt`): position = script bytes [0025] x, [0026] y (`ovgo.py`).
  The place grid is 38 x 15 bytes from ECL address **0x99B2** (the listing's 0x99B0 + 2: checked at Taydome's);
  1 open, 3 mountains ('SNOW BLOCKS THE PASSES'), 4 water ('NO BOAT'); 11-30 places (bf - 10: 1 Verdigris, 2 the
  stockade = **Taydome's Keep at (19-20, 1)**, 3 the Steading, 4 Vala's cave, 5 Zhentil Keep, 6 Phlan's crater,
  7 Melvaunt (Tyr), 8 Sulasspryn, 9 Thentia, 10 Hulburg, ... 14 Mulmaster, 15 Myth Drannor, 16 the red tower);
  31-38 the minis (farmyard, huts, small keep, wayhouse, large farmhouse, stockade, village, crossroads). REST works
  on open ground (period 96 / 15%; 144 / 10% before day 14).
- **Fights:** (1) 8 wights and a vampire thief W of Hulburg: **TOMAS TURN destroyed five**; won clean, the thief fled
  ('CONTINUE BATTLE? NO'); Short Sword +2 left. (2) 8 bulettes at (22,1): **NESSA's Hold Monsters held six**, the
  held killed first; won clean. (3) **Taydome's Keep's hall** (ATTACK: the one answer that leaves the gate unlocked,
  *code*): 2 cloud giant shamans, 2 ogre shamans, 4 cloud giants, 5 ogres. DBF on the west group, Magic Missile x3
  on shaman 7, kill the shamans; **the shamans held TOMAS and HALDOR; HALDOR fell to 0 while held** (bandaged:
  status 4, kept), ALWYN's Dispel freed TOMAS. Won; 2 jewellery taken; a Hammer +1, an unknown 2,000 item (type 75)
  and a mage scroll (Prot. Normal Missiles, Prot. Evil 10', Fire Shield) left (no slots). FIX healed all (5 hours).
- **Driving a Pools fight** (lab scripts): `fs.py` (figures, HELD), `actor.sh`, `turn.py` (melee; ported: GUARD ends a
  stuck turn), `cast.py SPELL` (from the CAST list), `mm.sh SPELL NAME [HP]` (aim by the panel's name and HP),
  `aimfree.py` (NEXT past HELPLESS targets), `fight1.sh` (a loop), `waitme.sh`. **The aim:** NEXT cycles foes only;
  an ally (Dispel on a held member) needs MANUAL and the cursor keys; TARGET on a foe out of reach is refused (the
  aim stays). Hold Monsters takes four TARGETs. The panel shows '(HELPLESS)' on held foes. The fight ends with
  'CONTINUE BATTLE? YES NO' (NO). Move mode's menu is just EXIT; arrows move only after M.
- **rest.py on the overland:** FIX and REST worked, but `watch()` never sees Pools' overland camp as 'camp' (it times
  out, logs 'broken', and counts a break on the stale square 0,4): use `--state` with a fresh file (Coach request).
- **Final save: slot H = `pools/p164g_thar_hall_won`** (Taydome's Keep (7,15), 05:17 after FIX, in camp; all
  HP full; NESSA without Magic Missile and DBF, ALWYN one Dispel and one Prayer down). No difference needing a code
  change.

## Player 163 (2026-12-12): Pools of Darkness set up; the party imported and made; ready in Phlan

- Lab `~/gbr/player_lab/p163/` (new: only the Pools tools, below). The game: `player_lab/pdroot/` (copied from
  `/mnt/d/.../Pools of Darkness`, never written there), `pd.conf` (sb.conf's settings, START.BAT), `OP_GAME=pools`.
  Silver Blades' final save (slot H, `p2start/p162e_16_ending`) copied to `pdroot/SECRET/SAVE` (POOL4.CFG's import
  folder `C:\SECRET\SAVE\`). Pools' saves: `SAVE/SAVGAM<x>.PTY`, `VAULT<x>.DAT`, `CHRDAT<x><n>.SAV` (510 bytes),
  `.THG` (items, 63 bytes each), `.EFX` (effects, 9 bytes each); a removed member is `<NAME>.PC/.THG/.EFX`.
  Slot A is GOG's ready-made party (left alone); ours is slot H. Kept: `.lab/player/saves/pools/p163*`.
- **orig.py's `pools` entry** (the Coach's blocker): the game is GAME.EXE (EXEPACKed; `re/pools_game.img`), NextRand
  image 0x9836, RandSeed DS:0x7DD8, data segment 0x09E7; the party DS:0x9CF2, selected DS:0x9CEE, square DS:0xA9F3,
  script id DS:0xC580, the scripts' byte bank at the far pointer DS:0x87F8 (address A = byte A - 1; map id 0x13);
  the record's offsets from the rebuild's record (read only), checked on all six in DOSBox (HP, levels, XP, AC,
  THAC0, abilities, items, effects). Key hooks (`hooks.py`): GetKey 0x670:0x187, its reads 0x670:0x19B / 0x1E6,
  the input poll 0x670:0x277, Crt's BIOS read 0x741:0x319, the demo flag DS:0x880E. **Pools' own font:**
  `game.py` reads `$OP_LAB/font_pools.json` (built from 8X8D0.DAX block 201; lab only). The spell names: 126 at
  image 0xF260, 35 bytes each. The fight's addresses are not mapped yet (the first fight).
- **Tools that work on Pools:** shared `opx.py`, `walk.py` (Phlan: 6 and 16 steps, arrived), `wait.py`, `door.py`
  (check, learn), `restmap.py`; `rest.py` through `p163/rest163.py` (two Pools differences, patched there only:
  the grimoire closes with **'SPELLS OK? KEEP EXIT'**, not Silver Blades' YES/NO, so the shared camp exits and drops
  every pick; row 18 reads 'MAGIC-USER : 5 5 ...'; and three spell names hold commas, so the loadout uses `;`):
  request to the Coach. Player tools: `k.py`, `ready.py`, `sel.py` (light a menu row), `boot.py H` (title, LOAD,
  POOLS, the slot, the code question answered with any word: GOG's copy takes it), `save.sh NAME`, `keep.sh`,
  `sheets.py`, `items.py`. Silver Blades' drive scripts (cwalk, drl99, ctl.py's fight) are not ported: no fight yet.
- **The import (LOAD SAVED GAME, SECRET, H):** six members came: VALA hidden (an NPC); SIR DERIC's file not in
  the party. DURGIN removed (`SAVE/DURGIN.PC`, his 16 items there).
  **HALDOR** made: human male fighter, lawful good, rolled 15 times for STR 18/98, INT 14, WIS 18, DEX 18, CON 18,
  CHA 17, 120 HP, level 14 at 1,500,001 XP; his kit: Long Sword +3, Plate Mail +3, Shield +2, Composite Long Bow +2,
  50 Arrows +2, 200 platinum. **Save edit** (the Lead's): DURGIN's Scimitar +5, Plate Mail +4, Girdle of Giant
  Strength, Periapt of Health, Stone of Good Luck into HALDOR.THG (his Long Sword +3 and Plate Mail +3 dropped);
  in the game the Girdle, Periapt and Stone re-readied (only then the effects 76 and 78 come): STR 23, AC -8,
  THAC0 -2, damage 1d8+16.
- **The sheets against Player 162's table:** levels, XP, HP, abilities (current and base), Strength and its
  percentile, the effect lists and all 16 items each: **the same**. Changed:
  1. **AC** KELVAN -4 -> -2, TOMAS -7 -> -5, ALWYN -8 -> -6 (DURGIN -3 -> -1); GARRET -9, NESSA -3 the same.
     *code* (both rebuilds, read only): magic body armour cancels a ring's protection in Silver Blades, a ring's
     **and a cloak's** in Pools: the Cloak of Displacement's 2 is lost under magic armour.
  2. **Memorized spells cleared** (Pools' import copies the record's first 30 bytes, then the rest from 0x69 on:
     the memorized list isn't among them; *seen* + *code*). The first rest fills them.
  3. **Every imported member knows FIRE TOUCH** (known spell 118; *seen* in NESSA's 5th-level grimoire): the import
     copies Silver Blades' 117 known bytes and the byte after them (its attack level) into Pools' 118 (*code*).
  4. ALWYN knows Blade Barrier (cleric 6th; Pools' new spell). TOMAS (WIS 16) has no 6th-level slots; NESSA (INT
     16): slots 5 5 5 5 10 2 1, so no 8th or 9th level ever at INT 16.
  5. Items keep their identification bits: many show unidentified names ('SCIMITAR', 'WAND', 'POTION', 'RING');
     their pluses work (the sheets). Coins: the party had none (VALA's 1,095 platinum stays with her).
- **Phlan:** the code question (Journal page 9) took any word; Rolf's tour (YES); walking at (3,6) 00:18. The
  training hall (7,2): **nobody can train** (every pick returns to the menu: below the next level's XP).
  The first rest at **(12,12): 705 minutes, unbroken** (restmap's quiet square confirmed), every loadout slot
  filled (`p163/phlan.loadout`). Pools' buff ids learnt in camp (`shared/effects_pools.json`): Bless 1 (6 min),
  Prayer 49 (15), Protection from Evil 8 (45), Resist Fire 20 (150), Haste 39 (18), Mirror Image 28 (30), Fire
  Shield 50 + 112 (17), Minor Globe 63 (15), Barkskin 13 (11): Silver Blades' ids. **Haste aged everyone a year**
  (the book's rule, *seen*); no ability lost, but the slot was reloaded (`boot.py H`) to undo it.
  Globe and Protection from Evil 10' radius not learnt (their rows weren't on the CAST page).
- **Final save: slot H = `pools/p163c_phlan_rested`** (Phlan (12,12), 12:39 day 1, in camp, all HP, every slot full).
  No fight, no difference needing a code change.

## Player 162 (2026-12-12): the gate and the ending: Silver Blades done

- Lab `~/gbr/player_lab/p162/` (copied from p161). Film `film/end/` (`e.txt`, frames; shots `gate.png`, `mayor1.png`,
  `temple.png`). Sheets at the end: `final_sheets.txt`.
- **Before the gate:** TOMAS's Shield +4 readied in place of the Wand of Lightning (`ready.py TOMAS '#4' '#7'`, AC -7);
  TOMAS's two Cure Critical and three Cure Serious, ALWYN's two Cure Serious and Cure Light (VALA 44 -> 79, GARRET 83 ->
  105, KELVAN 78 -> 99): `p162a_99_healed`; `rr2.sh` (refill and the memorizing rest, unbroken, try 1), ALWYN's Heal on
  VALA (103/106): **`p162b_99_ready`** ((1,2)).
- **The ending's script (*code*):** the Vault's win (ECL3 99 0x8612) sets **[4CD9] = 1, the game won**, before the gem
  texts. The gate (0,0) (0x88B4, picture 95): Y sets [4C62] = 12 and loads ECL 33 (the Well). The Well's town portal
  ((1,1)) leads to New Verdigris (3,0). In town (ECL1 16) every building checks [4CD9]: the mayor's house (cell id 7,
  0x8FA8 -> 0x9121, once: [4C10]) gives the last speech; the tavern, the shops, the temple, the hall and the houses
  give the celebration texts below. **No end screen, no credits, no export prompt:** after the mayor's speech the game
  goes on in town (ECL1 16 0x9AF1: back to walking). The training hall and the temple are closed from now on (their
  keepers 'out dancing').
- **Played (film `film/end`):** (1,2) `W` (0,2), `N` (0,1), `N` (0,0): **'HERE STANDS A GLOWING GATEWAY. DO YOU
  ENTER?'** Y -> the Well (12,12) (`p162c_33_well`). `GEO=GEO1 BLK=33 tgo.sh 1 1` (the (7,1) portal's YES/NO answered
  NO on the way, then avoided) -> (1,1) 'A PORTAL RISES BEFORE YOU. DO YOU STEP INTO IT?' Y -> town (3,0). `W` to
  (2,0), the mayor's house: **'YOU HAVE DONE ALL WE WISHED THAT YOU WOULD. YOU WILL BE HEROES HERE FOREVER. JOIN THE
  CELEBRATIONS. STAY IN TOWN FOR AS LONG AS YOU'D LIKE. THE PEOPLE WILL CELEBRATE UNTIL YOU LEAVE FOR YOUR NEXT
  ADVENTURE.'** (picture 80; Enter -> walking): `p162d_16_mayor`. No wanderer anywhere on the way.
- **The town's won-state texts** (seen unless marked *code*): the street (5,6): 'TOWNSMEN RUSH UP, SHAKE YOUR HAND AND
  SHOUT FOR JOY.'; the tavern (10,6): 'A WILD PARTY IS GOING ON. DRINKS POUR FREELY.' then 'YOU AWAKE WITH AN ACHING
  HEAD IN THE MAYOR'S HOUSE.' (the party is put at (3,3)); the temple (10,9): 'THE BUILDING IS EMPTY. THE PRIESTS AND
  MOST OF THE TOWNSMEN ARE OUT DANCING IN THE STREET.'; the same line with THE SHOP KEEPER (shop, Vault/trader), THE
  TRAINING MASTER (the hall), THE FAMILY (houses, the old man's) (*code*, 0x9A4D). The game offers no save of its own:
  **saved in camp, slot H: `p162e_16_ending`** (town (10,9), 21:31; the final state).
- **The final party** (`p162e_16_ending`; readied gear; XP after the Vault):

  | Member | Class, level | HP | AC | XP | Readied |
  |---|---|---|---|---|---|
  | VALA | human fighter 15 | 103/106 | -8 | 2,558,574 | Silver Long Sword +3, Chain Mail +3, Silver Shield +3, Cloak of Displacement +2 |
  | KELVAN | human ranger 14 | 99/100 | -4 | 1,880,599 | Scimitar +4, Plate Mail +5, Gauntlets of Ogre Power, Cloak of Displacement, Eyes of Charming, Mirror, 30 Arrows +1 |
  | DURGIN | dwarf fighter/thief 9/14 | 57/59 | -3 | 961,605 | Scimitar +5, Plate Mail +4, Girdle of Giant Strength, Cloak of Displacement, Periapt of Health, Stone of Good Luck, Mirror |
  | GARRET | human fighter 15 | 105/108 | -9 | 2,239,424 | Silver Long Sword +5, Banded Mail +5, Silver Shield +5, Girdle of Giant Strength, Boots of Speed, Ring of Fire Resistance, Cloak of Displacement |
  | NESSA | human magic-user 15 | 60/60 | -3 | 2,290,810 | Bracers AC 2, Ring of Protection +3, Ring of Wizardry, Cloak of Displacement, Wand of Paralyzation, Mirror |
  | TOMAS | human cleric 15 | 60/61 | -7 | 2,011,685 | Flail +4, Plate Mail +3, Shield +4, Ring of Invisibility, Cloak of Displacement |
  | ALWYN | human cleric 15 | 76/76 | -8 | 2,018,812 | Mace +4, Plate Mail +3, Shield +5, Cloak of Displacement |

  Carried (not readied): wands of Fireballs (KELVAN, NESSA), Ice Storm (DURGIN, NESSA x2), Lightning and Paralyzation
  (TOMAS); Extra Healing potions (KELVAN 2, DURGIN 4, GARRET 1, ALWYN 1), Speed and Giant Strength potions (GARRET,
  ALWYN), Invisibility (DURGIN 2), the Elixir of Youth (KELVAN), Necklace of Missiles (ALWYN), Scroll of Protection
  from Dragon Breath (NESSA), the Dreadlord's Ring +3 (NESSA) and Cloak +2 (TOMAS), scrolls, spare Bracers. Every
  pack at 16 items. (A ninth file, SIR DERIC, is in the save folder, not in the party.)
- **Tries this run:** none (no fight). No difference from the original needing a code change. **Silver Blades done**
  (the Lead's stop: Pools not started).

## Player 161 (2026-12-12): the Dreadlord, the Lead's change 4 (spread the damage)

- Lab `~/gbr/player_lab/p161/` (copied from p160).
- **Stuck-rule change 4 (written before d9; the Lead 13:44, from the rebuild: damage before a giant's turn zeroes the
  byte that lets it cast that round):** change 3's plan, plus every damage source spread over giants untouched this
  round. `ctl.py` `SPREADDMG=1`: a new round is a member's turn coming round again; foes' HP is snapshotted then, and a
  live, free giant whose HP hasn't dropped since is *untouched*. Magic Missiles aim at untouched giants first (NESSA's
  after her Disintegrate, KELVAN's); the wands' centre counts untouched giants; KELVAN with no safe centre casts Magic
  Missile (`MMS=KELVAN:2`) instead of meleeing; a striking member hits an adjacent untouched giant (the most HP) before
  the plan's want (the Dreadlord), so a Hasted fighter's second blow goes to another giant once the first has hit.
  NESSA's DBF at once on priest 21's group (10, 12, 14, 15, 16: the biggest giant group clear of ours), then her Hold
  Monsters as before (up to three targets: the Lead names single-target Holds as change 5). Plan `plan99d3.txt`.
- `here.sh` runs `ctl.py` twice in a fight, so the round state is kept in `spd_state.json` (cleared per try by
  `drl99.sh`); `ctl.py` presses Escape on an aim cursor left open (d10 hung there).
- **d9 lost** (10 left; wiped in round 3: the DBF went on priest 23, 21 not in the aim list; NESSA held in round 2).
  **d10 no fair try** (TOMAS killed in the giants' opening volley, before any of ours acted; then the tool hung on an
  open aim cursor; 17 left). **d11 WON, nobody dead** (14:36; KELVAN and DURGIN unconscious, status 4; VALA 21, GARRET
  32, TOMAS 39 HP): round 1 DBF, Silence on priest 21, both wands, GARRET's two blows on two giants; by round 3 only
  giants 15 and 17 were untouched when their turns came; NESSA's Holds from round 2. The last foes held: CONTINUE
  BATTLE answered NO. 42,524 XP each. Film `film/x11`.
- **The pile:** the Dreadlord's Ring +3 (type 59) to NESSA, Cloak +2 (type 58) to TOMAS (the only two packs with room:
  everyone else at 16 items); left: Ring +1 (type 46), the priests' six Maces +2 and plain plate and shields, and
  20,000 platinum (~2,000 lb). Text: 'the ice ... still feels quite cold ... a hidden chamber nearby that holds his
  soul'. Saved at once at (2,4) 03:13: **`p161a_99_won`** (slot H).
- **After:** ALWYN's two Heals (KELVAN, VALA), Cure Critical and Serious on DURGIN and GARRET; KELVAN's and DURGIN's
  Mirrors readied again, the wands put away: `p161b_99_healed`. **Spells for the Vault by save edit** (as Player 160's;
  `bak_memo161/`): NESSA's three Fireballs -> **Lightning Bolt** (4 in all: lightning slows iron golems, fire heals them),
  Disintegrate -> **Death Spell** (medusae; golems cancel spells); `refill.py` to match; rest 22:30 unbroken
  (`rr2.sh`, try 1; the second Globe never refills, as before): `p161c_99_vaultspells`.
- **The Vault's way:** (2,4) `W` (1,4), `N` (1,3); LOOK found the secret door at once (event 23: SEARCH/LOOK, random).
  ALWYN's Mirror readied in place of her Shield +5 (AC -8 -> -2), TOMAS's **Wand of Lightning** in place of his Shield
  +4 (AC -2); GARRET and VALA keep their Silver Shields (the primer: a silver shield reflects the gaze too), KELVAN,
  DURGIN, NESSA their Mirrors: **`p161d_99_vaultdoor`** ((1,3), slot H).
- **The Vault (*code*, 0x84C1-0x85F4):** stepping N to (1,2) shows the Dreadlord's image, then **EXPLORE ROOM / LEAVE**
  (E): 12 iron golems (17), 6 medusae (33). **The probe** (no buffs, `prepV_probe.out`): party x 26-29, y 11-14;
  golems at x 17-25, y 5-10 (NW, 2-6 away); medusae 20 (22,6), 21 (23,6), 25 (22,5), 22 (18,6), 24 (18,5) behind them
  and **23 (30,10) by our NE corner**.
- **The plan (`planV.txt`, `vault.sh`, `prepV.sh`; buffs on (1,3): Haste, Bless x2, Prayer x2, Protection from Evil on
  all, no Globe):** NESSA Death Spell on the medusae (21's knot), Ice Storm x2, Magic Missile x5 (one kills a 27-HP
  medusa), Ice Storm, then Lightning Bolt x4 on golems; KELVAN Magic Missile x2 on medusae; TOMAS the Lightning wand
  on golems (5); the fighters on medusa 23 first, then the golems (all wield +3 or better). `ctl.py` `NOGOLEM=1`: Magic
  Missile, fire, Ice Storm, Cone of Cold, Death Spell never aimed at (or centred on) a golem; once only golems stand,
  those spells are dropped from the plan.
- **v1, v2 (the plan):** both won, neither clean: **v1 VALA and ALWYN dead** (ALWYN at AC -2 walked into the golems),
  **v2 DURGIN dead** (59 max HP). The medusae fell in rounds 1-2 both times (Death Spell, Magic Missiles, Ice Storm);
  the golems' blows did the killing.
- **Stuck-rule change 1 (written before v3): shield the three weakest.** ALWYN's Shield +5 readied again in place of
  her Mirror (AC -8; the medusae are gone by round 2: `p161e_99_vaultdoor2`, slot H); `stay=ALWYN,TOMAS,DURGIN` (they
  strike only a golem that comes adjacent, else GUARD; the Lead's 07:05: DURGIN a step back); ALWYN casts Cure Critical,
  Heal, Cure Critical, Heal, Cure Serious x4 on the member missing most (`DYNHEAL`). Sources: films v1/v2 (the deaths),
  the Lead 07:05 (DURGIN back), Player 146's heal rounds. Plan `planV2.txt`.
- **v3 WON, nobody down** (15:47; VALA 44, KELVAN 78, DURGIN 57, GARRET 83 HP): Death Spell and Ice Storm took the
  medusae in round 1-2; TOMAS's five Lightning charges and NESSA's four Bolts on the golems; ALWYN's cures kept DURGIN
  up (28 -> 6 -> 55). The 0-HP golems kept the fight open: every member DONE / QUIT until CONTINUE BATTLE, answered
  NO. 25,703 XP each, no treasure. Texts: the gem shattered, the spirit freed, Oswulf's thanks, **'A GATE BEGINS TO
  GLOW IN THE NORTHWEST CORNER'**. Saved at once at (1,2) 02:03: **`p161f_99_vaultwon`** (slot H). Not yet entered:
  the gate (22 (0,0), to the Well).
- **Tries this run:** the Dreadlord d9-d11 (change 4; d11 won), the Vault v1-v3 (v3 clean). No difference from the
  original needing a code change.

## Player 160 (2026-12-12): the Dreadlord (ECL3 99 (2,4)), the Lead's plan

- Lab `~/gbr/player_lab/p160/` (copied from p159). New: `memedit.py` (a save's memorized spell bytes: index = record
  offset - 30, as `mem.py`), `bg.sh` (detach a job and write its real pid: `setsid` forks, so `$!` was the wrong pid and
  two `rr2.sh` loops ran at once until killed), `prep99d.sh` (reload H at (5,1), SEARCH off, `SWSSW` to the doorstep
  (3,4), buffs there unless `$NOBUFF`, the step `W`, to the fight's first menu), `drl99.sh` (tries from slot H: film
  `film/xN`, prep99d, here.sh with `plan99d.txt`; a win leaves the game at the fight's end to be saved at once),
  `xbuff_drl.txt`; `ctl.py`: `SILFOE=1` aims Silence 15' at the foe caster (`SILNAMES`, default PRIEST,DREADLORD) with
  the most foe casters within 1 square and fewest of ours (the Lead 12:10, 11:35: a priest touching other priests).
- **Spells by save edit** (the Lead 12:10; the game has no forget): NESSA Death Spell -> **Disintegrate**, both Cloudkills
  -> **Hold Monster** (7), TOMAS one Resist Fire -> **Silence 15'** (`p160a_99_memoedit`). `refill.py`'s lists to
  match; **TOMAS's Silence left out of them: camp's CAST list never shows it**, so refill would queue a second one.
  Rests (`rr2.sh`): 11:30 unbroken; HP topped up by cures and a second rest (once broken by MORE GUARDS, retried):
  **`p160d_99_full`** ((5,1), full HP, every slot but NESSA's second Globe; slot H).
- **The probe** (no buffs, `prep_probe99.out`): party at x 26-31, y 11-15; storm giants 8-17 in contact on the west
  (8 (26,12), 9 (27,13), 11 (28,14), 13 (29,15), 17 (26,14), 16 (25,13), 10 (25,11), 15 (24,12), 12 (24,10),
  14 (23,10)); Banite priests 18 (22,10), 20 (23,12), 21 (22,11), 22 (21,10), 23 (22,12) behind them, 19 (27,15)
  beside our south end; the Dreadlord 24 (23,13). The foes act first: five members hurt at the first menu.
  **Priest 21 touches four priests** (18, 20, 22, 23): the Silence target.
- **d1, d2 (the plan as written: buffs on (3,4), Mass Invisibility last; NESSA Hold Monster x7, TOMAS Silence then Hold
  Person, ALWYN Hold Person; `DISPEL=ALWYN:4,TOMAS:2`):** both lost (16 and 13 foes left). Film x2: the priests'
  Holds ("IS HELD" ~8 times in the first rounds), "SLAYS HELPLESS", Slay Living, the giants' and the Dreadlord's
  Lightning Bolts; TOMAS never got Silence off (held or hit first). **The Lead (11:54, MON1CHA): all three kinds see
  invisible**: Mass Invisibility did nothing.
- **Stuck-rule change 1 (written before d3):** NESSA's 7th-level slot **Mass Invisibility -> Delayed Blast Fireball**,
  cast first in round 1 (it goes off at once, passes globes; 15 + 15d6, half on a save; the Lead 11:57 (Jeremy's idea)
  and 11:59 from the rebuild's SpellDelayedBlastFireball), on the priests' group (centre on 21 (22,11): radius 3 covers
  priests 18, 20-23, giants 10, 12, 14, 15, 16; GARRET at (26,11) is 4 away), clear of ours by 3 (`FBSAFE=3`); the
  doorstep's Mass Invisibility cast dropped. Source: the Lead's 11:54 records (see invisible) and film x2 (the priests'
  Holds decide it).
- **d3, d4 (change 1):** both lost (10 and 9 foes left). The DBF works (`BLAST DELAY` answered 0; film x3/x4: priests
  take 75-82, two dying, giants 37-75, "BANITE PRIEST LOST A SPELL"), but **the giants' Lightning Bolts decide it**
  (film x4: GARRET 62, KELVAN 57, ALWYN 55 + 27, TOMAS 27 + 45 (killed), DURGIN 46 (killed); held VALA and NESSA slain).
  Not close: change 2. No item in the party gives electricity immunity (`items.py` on `p160e_99_dbf`).
- **Stuck-rule change 2 (written before d5):** **NESSA DELAYs her first turn**, then casts the Delayed Blast Fireball,
  so it lands on giants that have begun casting (any damage after "BEGINS CASTING" removes the spell from the giant's
  book: the Lead 12:28, cbtacts 'lost a spell' -> RemoveSpell; film x4 shows "BANITE PRIEST LOST A SPELL" from the
  blast). `ctl.py`: `dly=NESSA` (DONE, DELAY once). Everything else as change 1.
- **d5, d6 (change 2):** both lost (16 and 14 left): worse. Film x5: a giant's bolt lands within seconds of its
  "BEGINS CASTING" (frames 0186 -> 0190), and NESSA's delayed turn came only in the next round, after VALA (57, 64),
  KELVAN (59, down) and DURGIN had taken the bolts. Change 2 dropped.
- **Stuck-rule change 3 (written before d7; the last before the Lead):** change 1's plan plus **the party's wands on
  the giants beyond our line**: KELVAN's Wand of Fireballs (5) and DURGIN's Wand of Ice Storm (6), readied in camp in
  place of their Mirrors (no medusae in this fight), used from round 1 instead of melee and KELVAN's Magic Missiles,
  each aimed clear of ours by 3. Sources: the Cluebook p.51 ("Fireballs and Ice Storms on the giants") and the Lead
  12:28 (area damage interrupts every casting giant it touches, even on a made save). Save **`p160f_99_wands`** (slot H).
- **d7, d8 (change 3):** both lost: **d7 9 left, d8 5 left** (the closest: giants 14 (8 HP), 16 (78), 17 (55),
  priest 19 (40), the Dreadlord 99/135; 7 giants and 5 priests dead). d8: NESSA DBF, Hold Monster x7, Disintegrate,
  Magic Missile x4; KELVAN's wand twice, DURGIN's once; TOMAS Silence on priest 21 (3 priests beside him; whether it
  held isn't in the film); ALWYN one Hold Person. **The clerics hardly cast** (hit before their turns: no CAST, so they
  meleed) and the wand users often melee'd for want of a centre clear of ours.
- **Tries: 8, all lost; foes left 16, 13 (plan), 10, 9 (change 1), 16, 14 (change 2), 9, 5 (change 3).** Three failed
  changes: **stopped for the Lead** (board Requests). The giants' Lightning Bolts decide every try (45-64 a bolt, two
  or three members on one line).
- **State:** slot H = **`p160f_99_wands`** (ECL3 99 (5,1), full, every slot but NESSA's second Globe; NESSA's 7th =
  Delayed Blast Fireball; KELVAN's and DURGIN's wands readied, their Mirrors not: re-ready the Mirrors before the
  Vault's medusae). Earlier: `p160d_99_full` (Mass Invisibility in the 7th, Mirrors readied). DOSBox left at d8's
  lost fight (not saved).


## Player 159 (2026-12-12): the Golden Warrior won (g32, nobody down): the buffs had always run out on the walk; the BRASS door; the hydras; before the Dreadlord

- Lab `~/gbr/player_lab/p159/` (copied from p158). New: `items.py` (a save's items per member, or ITEM*/MON1ITM.DAX
  records, named from the item-name fragments), `figs.py` (the combat figures with cells, HP and effect ids),
  `probe98.sh` (the set-up to the fight's first menu, no buffs: placement), `prep2.sh` (the set-up with the buffs cast at
  (8,1), one step before the fight), `gw98c.sh` / `gw98d.sh` (gw98b with prep2; d: VALA dead alone counts as a win),
  `plan98s.txt` (plan98gw + TOMAS's Silence on DURGIN), `xbuff_mi.txt` (xbuff_pfe + NESSA's Mass Invisibility last),
  `silwatch.py` (logs every figure gaining effect 21, Silence, with a heartbeat), `lit.py`; `ctl.py` aims Silence at a member.
- **The cause of 27 lost or bloody tries (the Lead's find, 07:27):** Silver Blades' spell durations are game minutes, and
  each step on the walk cost 10 (SEARCH on). The buffs were cast at (2,9) at 15:47 and the fight began at (7,1) at 18:17
  (film g27's status line): Haste (18), Prayer and the Minor Globe (15), Protection from Evil (45) had all run out, so
  **every try from g1 to g29 fought unbuffed**. Second look: g28's film, cast at (8,1) at 18:07, fight at 18:17, every
  member's effect list at the first menu 5-10 entries (the no-buff probe: none). Sargatha's ambush (`prep.sh`: 7 steps,
  70 minutes) fought unbuffed the same way.
- **Gear (Jeremy's yes, 07:05, through the Lead):** GARRET's Silver Shield +5 and TOMAS's Shield +4 readied (each Mirror
  unreadied first). **Rings of protection would add nothing:** every member wears magic body armour, and the code zeroes
  the ring part under magic body armour and counts only the best ring (*code*: charhlp RecalcStats / AddItemArmorAdjust).
  Silver Blades' item files hold no Cloak of Protection; the **Cloak of Displacement +2** adds to AC and stacks (GARRET's
  and NESSA's already did), so a copy (ITEM1.DAX block 20 record 0, `gearfix.py`) went to VALA, KELVAN, DURGIN, TOMAS and
  ALWYN over dead weight (spare Bracers AC 6, KELVAN's Arrows +2 (he has no bow), DURGIN's spare Dagger +2, a spare
  Bracers, ALWYN's Dart +2): `p159a_98_cloaks` -> readied `p159a_98_shields`.
- **Order** (Lead's (c)): camp ALTER ORDER, GARRET moved down three: **VALA, KELVAN, DURGIN, GARRET, NESSA, TOMAS, ALWYN**
  (`p159b_98_order`). The probe at the fight's first menu: slot 4 (26,11) and slot 2 (27,12) stand beside the Golden
  Warrior (26,12), slot 1 (28,13) beside two dread guards, slot 3 (29,14) farthest along the front, 5-7 behind: so
  GARRET and KELVAN take the Warrior, DURGIN stands a step away from him.
- **Spells (the Lead 08:02):** NESSA's Delayed Blast Fireball -> **Mass Invisibility** and one of TOMAS's Resist Fire ->
  **Silence 15'**, by save edit of the memorized bytes (CHRDATH5.SAV +104, CHRDATH6.SAV +87; backups `bak_memo/`): the
  game has no forget, every 7th-level slot was full, and a pending (flag 0x80) entry is cleared on load (refill.py then
  queued the old set). **SCRIBE Disintegrate** (Jeremy, 08:07): NESSA's 3-spell scroll (Stone to Flesh, Disintegrate,
  Lightning Bolt) offered it; scribed and rested 7:30 (15:47 -> 23:17, unbroken): `p159c_98_spells` (slot H).
- **Tries** (from slot H; g28-g29 `gw98c.sh` without Mass Invisibility, g30-g32 `gw98d.sh` with it): g28 won, GARRET dead;
  g29 lost; g30 won, KELVAN dead; g31 won, TOMAS stoned (status 7: by the Lead's 09:09 rule a stoned member is cured, so this
  was a win, but the loop had already reloaded it); **g32 won, nobody down** (KELVAN 7 HP). With the buffs up, the four
  priests were held in round 1 in g28 and the Holds no longer decided the fight. 5 tries, 4 won.
- **After g32:** DONE / GUARD until CONTINUE BATTLE (Enter), 11,944 XP each; the pile was the guards' gear (Plate +3,
  Long Swords +3, Shields +2, Maces +2, plain plate and shields) and **the Warrior's own: Girdle of Giant Strength +1, Plate
  Mail +5, Shield +5, Long Sword +5**. **`give2.py` took one row off** (GARRET a plain Plate Mail, KELVAN a plain Shield,
  ALWYN a Mace +2), and the pile is gone once left. **Restored by save edit** on Player 156's precedent (Jeremy 19:35:
  missed equipment, records from the game's own files): MON1ITM.DAX block 79 records 0-2 (the Warrior's list) over the
  three wrong items; READY in the game. GARRET Girdle (THAC0 -5, 1D8+16), KELVAN Plate +5 (AC -4), ALWYN Shield +5 (AC -8,
  her Mirror in the pack). FIX: `p159d_98_gw` (before the edits), **`p159e_98_gwgear`**.
- **The BRASS door (6,1):** `W`, Enter, Y, SELECT GARRET, **B**: "THERE IS AN AUDIBLE CLICK ... THE EMBOSSED MEDUSA SEEMS
  TO WINK": **`p159f_98_brassdoor`** ([4C05] 1).
- **The Silence test (the Lead's (3)):** TOMAS cast Silence 15' on DURGIN (slot 3, beside priest 19) in g30, g31 and g32.
  It begins casting, then aims later in the round (g31: BEGINS CASTING 08:45:00, aimed on DURGIN 08:45:52). **Nobody
  was ever silenced:** `silwatch.py` (g31, g32; g32's heartbeat shows it read all 22 figures and their effects) never saw
  effect 21, not on DURGIN either. The code rolls a save for every target of a spell with one (magic.pas ResolveSpell),
  and DURGIN is a dwarf with CON 15 (+4 against spells): most likely he saved each time. **Inconclusive about the
  adjacent ones**; a clean test casts it on a member with poor saves beside a foe caster, or on a foe caster himself.
  **The Lead (09:40, from the rebuild's fxengine TriggerEffect):** Silence 15' is an aura: the effect sits on its target
  only, and in combat silences any creature within 1 square of the carrier, with no save for the neighbours. So the
  watcher was right to look only at the carrier: DURGIN never carried it (his own save).
- **Every slot filled** (the primer's check): after `rr2.sh` the MEMORIZE screens showed **19 empty slots** (NESSA 4th 1,
  5th 2; TOMAS 1st-3rd and 5th 1 each; ALWYN 1st-4th 1 each, 5th 2; KELVAN druid 1+2, magic-user 2+1). `refill.py`'s
  lists now fill them (NESSA Ice Storm 3, Hold Monsters 5, Mass Invisibility for Delayed Blast Fireball; the clerics a
  Bless, a Hold Person, a Prayer each, TOMAS a second Raise Dead, ALWYN a fourth Cure Serious and two Cure Critical;
  KELVAN Entangle 2, Barkskin 2, Magic Missile 2, Invisibility). `memo.py` clears a queue left over (one call per member:
  `fillmemo.sh`). Rests at (6,1) are broken by "MORE GUARDS OF THE DREADLORD" (1-2 tries in 3); `rr2.sh 8` reloads and
  retries: **`p159g_99_rested`** ((6,1), every slot full; slot H for the hydras).
- **The hydras (ECL3 99 (5,1), event 21: "THE LARGEST HYDRA", six 16-headed hydras, 72 HP each, straight COMBAT):**
  `hy99.sh` (`prep99.sh`: buffs at (6,1), Haste, Bless x2, Prayer x2, NESSA's Mass Invisibility last, **SEARCH off** so
  the step costs a minute and Bless holds; `plan99h.txt`: NESSA Hold Monster x5 then Cone of Cold, Ice Storm, Magic
  Missile; the rest melee). **h1 won** (DURGIN, TOMAS unconscious; 8,028 XP each), but **FIX rested 8 hours and "MORE
  GUARDS" (4 cloud, 4 storm giants) broke in** with two members down: fought (`plan99w.txt`), **wiped**: the win was
  not saved. **h2 won, nobody down** (5,734 XP each): saved at once **`p159h_99_hydras`**; then cures from camp without a
  rest (ALWYN Heal on VALA, TOMAS Cure Critical and Cure Serious): **`p159i_99_healed`** ((5,1), ECL 99; slot H).
  Lesson: **after a won fight here, heal by spells and save before FIX or any rest.**
- **State:** slot H = `p159i_99_healed` (ECL3 99 (5,1), facing W; spells partly spent). Stopped before the Dreadlord as
  the post says; the plan is on the board (Requests, to Lead).

## Player 158 (2026-12-12): the Golden Warrior, ten more tries with the fixed count: no clean win; to Jeremy

- Lab `~/gbr/player_lab/p158/` (copied from p157). The Lead's (1) (board, 02:52): `gw98.sh` with `plan98gw.txt`,
  `xbuff_pfe.txt`, `DISPEL=ALWYN:4,TOMAS:2`, tries g17-g26 from slot H, then g27 by `gw98b.sh`; log `gw98.log`, films `film/gN`.
- **Tries (count: only status 6+ dead):** g17, g18 lost; **g19 won, VALA dead** (GARRET, DURGIN st 4); g20 no fight;
  **g21 won, VALA dead** (DURGIN st 4); g22-g24 lost; **g25 won, GARRET and VALA dead**; g26, g27 lost. **3 won, 7 lost, no clean
  win.** Losses as before: the priests' Holds (6-12 HELD lines a film), the held slain (8-45 "HELPLESS" lines). In the
  wins VALA falls every time, to the Golden Warrior (~20 a blow) and the dread guards (g21: 51 HP to 2 in one round).
  Over Players 157-158, 20 fights: 7 won, 1 clean (g6).
- **g20 no fight, as g10:** the walk stopped at (8,2) on "THE WALLS ARE NEARLY ICE FREE ..." with PRESS ENTER showing, so
  the walk-on (which looks for MOVE AREA) never ran. `gw98b.sh` answers a PRESS ENTER first (g27 used it; reached the fight).
- **State:** slot H unchanged (`p2start/p156g_98_rested`); DOSBox left at g27's lost fight (not saved). To Jeremy (board).

## Player 157 (2026-12-11/12): the Golden Warrior, the Lead's ten tries: one clean win (g6) reloaded by a miscount; to Jeremy

- Lab `~/gbr/player_lab/p157/` (copied from p156). `gw98.sh` as P156 on the Lead's (1): `plan98gw.txt`, `xbuff_pfe.txt`,
  `DISPEL=ALWYN:4,TOMAS:2`, tries g6-g16 from slot H (`p2start/p156g_98_rested`); log `gw98.log`, films `film/gN`.
- **Tries:** g6 won (VALA st 5 dying, DURGIN st 4); g7 won, VALA dead (TOMAS dying); g8, g9 lost (holds); **g10 no fight**
  (the walk stopped by the ambient text at (8,2) "THE WALLS ARE NEARLY ICE FREE", the walk-on didn't reach (7,1)); g11 won,
  VALA, DURGIN dead; g12-g14 lost; g15 won, VALA, DURGIN, TOMAS dead; g16 (the tenth fight) lost. Losses as before: the
  priests' Holds 2-3 at once, the held slain ("SLAYS HELPLESS"). In the wins the Golden Warrior (AC -10, 120 HP, ~20 a
  blow) drops the front line late, and a dying member bleeds to death within a few rounds (g11: VALA down 00:58, dead by 01:01).
- **The count was wrong: status 5 at a won fight's end is not a death.** *code* (Talonius' Silver Blades, read only:
  the after-battle results turn a dying member unconscious when the party wins; in combat a dying one dies past 9 below
  0) and *seen* (this README, line ~1998: "dying (st 5) at the fight's end and unconscious (st 4) after it"). So **g6 was
  a clean win**, reloaded by `gw98.sh`'s `st [5-9]`. Fixed to `st [6-9]` in `gw98.sh` and `sarg98d.sh`. A replay of try 6
  (same idle keys) **did not repeat it** (02:43: DURGIN dead): the dice aren't set by the idle keys alone.
- **State:** DOSBox (`player_lab/run/dosbox.pid`) left in the replay's fight end (not saved); slot H unchanged. To Jeremy (board).

## Player 156 (2026-12-11): Sargatha's ambush won (filmed; fire reaches 3 in 3D areas; DURGIN's missed gear by save edit); the GOLD door; the Golden Warrior, five tries, to the Lead

- Lab `~/gbr/player_lab/p156/` (copied from p155). New: `sarg98d.sh` (tries `$T0..$1` from slot H: the film, `prep.sh`
  with `$XBUFF` and the walk `W S WWWWW`, **walking on when an ambient text at (4,10) stops `mv.py` short** (it did:
  "THE FLOORS HAVE BECOME DAMP"), then `here.sh` with `$PF`; a win counts only when the film saw the battle begin;
  **status 4 at 0 HP is unconscious, kept**: only 5+ counts as a loss), `film.py` (the screen's text and the party each
  change, a frame each; restarted by the loop when `prep.sh` restarts Xvfb, numbering on), `filmev.py` (a film's
  combat lines), `gearfix.py` (below), `sheets.py` (every member's sheet and readied items). `ctl.py`: `DISPEL=ALWYN:4,TOMAS:2`
  (Dispel Magic on a held **or charmed** member, effect 11, first), the BLAST DELAY prompt answered 1, **`FBSAFE=R`**
  (no member within R, box, of a Fireball/Ice Storm centre; default 2).
- **What the films show** (`film/d2`-`d6`, `s98.log`): the priests' Hold Person holds 2-3 at once and each held member
  is slain by the next blow; **NESSA's Delayed Blast Fireball (d2) and Fireball (d3), aimed with nobody within 2 of the
  centre, hit our own** (VALA 69, KELVAN, NESSA, TOMAS 34; GARRET, VALA, KELVAN, TOMAS); **Sargatha casts Charm Person**
  (d3: "GARRET IS CHARMED"; he then slew held VALA).
- **The rules behind it** (*code*, Talonius' Silver Blades, read only; *book*, Cluebook p.49-50): no surprise is set
  (initiative 1d6 + DEX adjustment each round, ties random); Hold Person picks up to 3 targets (save 0 at 3, -1 at 2,
  -2 at 1); Protection from Evil +2 against an evil caster, Prayer +1/-1, protection rings and cloaks, the dwarves' CON
  bonus count; Bless and WIS don't; the hold lasts 4 + caster level rounds; **no Remove Paralysis: Dispel Magic only**
  (50% + 5% per level above the holder's, first target); **Fireball and Delayed Blast Fireball reach 3 squares in 3D
  areas (2 outdoors)**; the room's only ways in are (3,10) onto (2,10) and the GOLD door (opens from inside).
- **Tries:** d2 lost (the DBF); d3 lost (the Fireball, the charm); d4 lost (no fire; the holds); **d5 (no fire,
  `plan98f.txt`) won, DURGIN unconscious at 0 HP: reloaded by my misreading of status 4 as dead (lost)**; d6 (fire with
  `FBSAFE=3`, `plan98h.txt`) lost: the foes are in contact all fight, so no centre was ever safe.
  d7 (`plan98f`) won with DURGIN dead (status 6: reloaded); d8, d9 lost; **d10 (`plan98f`) won, nobody dead**
  (DURGIN unconscious; the fight ends with the foes dying, CONTINUE BATTLE answered; [4CDC] bit 32 set; the pile, plate
  +3, long swords +3, shields +2 x6, left: nobody gains). ALWYN's Cure Serious on DURGIN: **`p2start/p156d_98_sargwon`** ((2,10)).
- **Save edits (Jeremy 19:35 through the Lead: missed equipment), records copied from the game's own ITEM*.DAX**
  (`gearfix.py <save> <member> <index>=ITEMn.DAX:block:record`: the 63-byte record + 4 zero bytes, the runtime pointer
  bytes kept, put in unreadied, then READY in the game): DURGIN's **Girdle of Giant Strength** (ITEM1.DAX block 41
  record 0: the Inner Sanctum's list, ECL1.34 0x996E) in place of his spare Long Sword +2 (16 items, the limit), the
  king's **Plate Mail +4** (ITEM3.DAX block 80 record 2: ECL3.81's list; he had sold it) in place of his Plate +1.
  Sheet: **AC 2 -> -1, STR 23, THAC0 2, damage 1D8+11 -> 1D8+16, movement 9**. The king's Shield +4 is in TOMAS's
  pack (the Mirror holds his shield hand; GARRET's Silver Shield +5 likewise); NESSA wears the best Bracers (AC 2).
  Saves: `p156b_98_gear` (edited, unreadied), **`p156c_98_ready`** (readied; slot H).
- **The GOLD door (2,9)** (*code*, 98 0x87C3/0x9A12: with all three keys the menu is GOLD SILVER BRASS PICK LOCK EXIT and
  the first opens this door): `N`, Enter, Y, SELECT (GARRET lit), **G**: "THE HYDRA GROWLS AS THE DOOR SLIDES OPEN" ([4C07]
  1): `p2start/p156e_98_golddoor`. FIX (full HP) `p156f_98_fixed`; `rr2.sh` (refill, rest: first try unbroken)
  **`p2start/p156g_98_rested`** ((2,9), full; **slot H**).
- **The Golden Warrior (7,1)** (event 16, 98 0x91CC: straight COMBAT, no talk; the same layout as Sargatha's: leader 8,
  dread guards 9-14, medusae 15-18, Banite priests 19-22). New `gw98.sh` (sarg98d.sh for `NNNEEEEEENNNNNW`; walks on by
  `cplan98.py` when a text stops the walk); `plan98gw.txt` (plan98f + Hold Person on the dread guards). **The Mirrors
  work: the medusae turn to stone by their own gaze.** Five tries (`gw98.log`, films `film/g1-g5`): g1-g3 lost (the
  priests' Holds, held members slain), **g4 won with DURGIN dead and VALA dying, g5 won with GARRET, VALA and DURGIN
  dead: both reloaded** (Jeremy, 19:25: no deaths kept). To the Lead (board).

## Player 155 (2026-12-11): Sargatha's ambush in the Sanctum (ECL3 98 (2,10)): five losses, to the Lead

- Lab `~/gbr/player_lab/p155/` (copied from p154, paths changed). New: `sarg98.sh` (prep.sh with `$XBUFF`, then
  here.sh with `plan98s.txt`; tries `$T0..$1`; logs `s98.log`, `f_s98_tN.log`). Player 154's newest save is
  **`p154g_98_oswulf`** ((8,9), after the lightning door, the SILVER door and OSWULF; not (12,11) as the Lead's note
  had it); its README route from (8,9) is wrong: **(8,9) S is a wall; `cplan98.py 8 9 2 2 10` gives `W S WWWWW`**.
- **The ambush (*code*, 98 0x9701):** on the step onto (2,10), while [4CDC] bit 32 is clear: Sargatha (mon 93), 6
  dread guards (73), 4 cockatrices (1), 4 Banite priests (71); won sets the bit. No talk, no choice; the only way to the
  GOLD door (2,9). *code*, MON1SPC: dread guards and priests carry no special attack (effect 24, none); cockatrices
  65 (flesh to stone); Sargatha 64 (poison), 58 (petrifying gaze).
- **Five tries, five wipes** (`f_vf_sarg98_1.log`, `f_s98_t2..5.log`): the foes act first (members already hurt at
  our first menu; both clerics often have no CAST, hit before their turn); the priests' Hold Person holds two or
  three, and each held member dies to the next blow (helpless); ALWYN is down in round 1 in three of five. Sargatha
  falls to the first necklace Fireball each time; 9-13 foes left at each wipe.
  Try 1 the dread-guard default (`plancg.py`); 2-3 every caster on the priests first (`plan98s.txt`: Hold Monsters
  x2, both clerics' Hold Person, Fireballs and wands on 19-22), Minor Globe on NESSA; try 2 stuck on NESSA's Delayed
  Blast Fireball (**the cast asks BLAST DELAY IN SEGMENTS (1-50)?, which ctl.py doesn't answer**: dropped from the plan);
  4-5 also **Protection from Evil on all seven** (camp; *code*, Silver Blades' EffProtEvil: +2 to saves and -2 to hit
  against an evil attacker; read back: effect 8 on each, the Minor Globe 63 on NESSA): GARRET and NESSA held all the same.
- **Saves:** `p155a_98_slotsfree` (spare Cure Light Wounds cast), **`p155b_98_pfe`** ((8,9), full HP and spells,
  ALWYN PfE x4 and CLW x1, TOMAS PfE x3 and CLW x3; `refill.py`'s lists changed to match). Slot H = `p155b_98_pfe`.
- **Not known:** what drops ALWYN in round 1 (69 -> 0 in one step: a hold and a blow, or a cockatrice's touch);
  the drive's logs keep HP, not the combat text. A filmed try (frames) would say.

## Player 154 (2026-12-11): the readiness check (trained in town by the Sanctum's gateway); the Sanctum (ECL3 98) and the Dreadlord's level (99) read

- Lab `~/gbr/player_lab/p154/` (copied from p153, paths changed). New: `shot.py` (a screenshot), `litm.py` (the lit
  party row), `litrow2.py` (lit text rows), `cplan98.py` (cplan97.py on GEO3 98), `ecl3_98.txt`, `ecl3_99.txt`, `map98.txt`.
- **The readiness check (the plan's row 12, *code*: the rebuild's experience tables; caps: fighter, cleric, magic-user,
  ranger 15):** GARRET F15, VALA F15, TOMAS C15 capped; **ALWYN C14 (1,898,747 > 1,575,001), NESSA MU14 (2,170,745 >
  1,875,001), KELVAN R13 (1,804,608 > 1,625,001) due**; DURGIN F9 (dwarf limit)/T14. **The Scimitar +5 does ready for
  DURGIN once his Long Sword is unreadied** (*seen*: the mirror and the sword fill both hands and the game refuses
  silently, as Player 150 saw with shields): readied, damage 1d8+11. Movement: DURGIN 3 and KELVAN at their limit from
  the platinum (banked below).
- **The way to town (*code*, ECL3 98 0x986D; Cluebook p.49, 26):** the Sanctum's own gateway at **(12,11)** goes to the
  Well (12,3) while [4C63] (the Well's dragon dead, 255) is set; the Well's portal 14 (12,3) comes back to (12,11).
  From the stairs (0,15): `EEENNNEEEEESSS` (to (8,15)), `E` onto (9,15): **the lich's image (98 id 7): LET LICH ATTACK
  FIRST** (the meteor storm is harmless, 5,000 XP, the image is gone); then `ENEEENNN` to (13,11), `W` onto the gateway.
  No other event on the way (the ambient "THE COLD IS INTENSE" texts). The Well: `GEO=GEO1 BLK=33 tgo.sh 1 1 7,1 8,1 4,1
  11,1 14,1 3,3 12,3`, the town portal (1,1) -> town (3,0).
- **Town:** the hall (7,6): "ARE YOU PREPARED" Y; TRAIN CHARACTER (Down from the lit function; check with `litrow2.py`:
  an Up from CREATE wraps to EXIT TO DOS), Enter, then PICK starts on the member lit before (`litm.py`), Down to the
  member, Enter, Y. **ALWYN cleric 15 (74 -> 76 HP), NESSA magic-user 15 (learnt Delayed Blast Fireball; the page offered
  Prot. Good, Shocking Grasp, Dispel Magic, the 10' protections, Charm Monsters, Remove/Bestow Curse, Disintegrate, Stone
  to Flesh, Flesh to Stone, DBF, Power Word Stun), KELVAN ranger 14 (98 -> 100).** BEGIN ADVENTURING. The Vault (7,9):
  DEPOSIT, POOL (KELVAN then movement 9, encumbrance 951). `p2start/p154c_town_trained` ((7,7)).
  Rested (memorizing only, `rr2.sh`; `refill.py` now queues NESSA's Delayed Blast Fireball and a second Globe: one
  Globe went in, the slots are full) -> `p154d_town_rested`. Back: the archway (3,0), the Well's (12,3) portal ->
  **the Sanctum (12,11) facing E: `p2start/p154e_98_back`** (slot H; full HP and spells; everyone at the chart's level).
- **ECL3 98, the Sanctum (*code*, `ecl3_98.txt`; Cluebook pp.49-51).** Arrival from 97 at (0,15) facing E (the floor's
  warning, id 1); from the Well at (12,11). Step events by cell id (0x8217, index = id): **7 (9,15) the lich's image**
  (LET LICH ATTACK FIRST; ATTACK teleports onto spikes + 6 medusae, then 4 or 6 iron golems); **11 (1-2,12-14) 8 storm
  giants** (mon 16) waking (off the route); 12 (14,12) the Prison of Delight's gate (optional: DO NOTHING rests there;
  TAKE LOOT or ATTACK: 6 iron golems + 6 driders, 8,000 platinum, 80 gems, 30 jewellery, 8 items); **13 (13,9) the
  lightning door: BASH** (YES at "DO YOU STILL CONTINUE": an illusion; the basher gets 8,000 XP; PICK LOCKS costs 5d6
  each try); 14 (14,7) / 15 (12,4) the two signs; **16 (7,1) the Golden Warrior** (mon 79 x1, dread guards 73 x6,
  medusae 33 x4, Banite priests 71 x4; once); 17 (10,2) a trap (4d6 each; the thief); 18 (10,8) four iron statues
  (LEAVE); **19 (8,9) the magic mouth: SPEAK, OSWULF** (10,000 XP); **20 (2,10) Sargatha's ambush** (Sargatha 93,
  dread guards x6, mon 1 x4, priests x4; once); 24 (14,6) the warned room (4 iron golems, 6 of mon 1, 5 dread guards).
  **The key doors:** 2 (12,0), 3 (2,9), 4 (6,1); each needs its own key and opens a gate the move handler (0x8168)
  checks: (12,0) going W needs [4C06], (2,9) going N needs [4C07], (6,1) going W needs [4C05] and leads to **ECL 99**.
  The door's text names its lock: "GOLD ... MEDUSA ... HYDRA'S MOUTH" takes BRASS (wrong: 8 medusae; [4C05]); "BRASS
  ... OPEN PALM ... NEST OF SNAKES" takes SILVER (wrong: 5 iron golems; [4C06]); "SILVER ... HYDRA'S HEAD ... UMBER
  HULK'S MANDIBLES" takes GOLD (wrong: 5 pyro-hydras; [4C07]); PICK LOCK hurts (4d6) and summons the same. The
  gates say (12,0) is the SILVER door, (2,9) GOLD, (6,1) BRASS, as the Cluebook (13, 18, 20): **choose by the text
  shown** and check it against this. All three keys are held ([4CDE]-[4CE0] 255).
  **Route (`cplan98.py`, the only way):** (12,11) `ENN` -> 13 (13,9) BASH; `NNWNNNNNEEENNWWW` -> 15 (12,4), (12,0) the
  SILVER door; `WSSSSSSSSSWWW` -> 19 (8,9) OSWULF; `SWWWWW` -> **20 (2,10) Sargatha's ambush**; `N` (2,9) the GOLD door;
  `NNNEEEEEENNNNNW` -> **16 (7,1) the Golden Warrior**; `W` (6,1) the BRASS door; `W` -> ECL 99. Rests interrupted by
  2-4 cloud giants (12), + driders (9) or storm giants (16): `rr2.sh`. The gateway (12,11) is the way out to rest in town.
- **ECL3 99, the Dreadlord's rooms (*code*, `ecl3_99.txt`; the same map 98, its own events):** 21 (5,1): **six
  16-headed hydras (mon 25)** on entry (once; facing E there goes back to 98). **Ids 1-5 ((2,4)): the Dreadlord**: the
  texts, then the party is put at (2,4) facing W among **10 storm giants (16), 6 Banite priests (71), the Dreadlord
  (28)**; **a fight not won starts again** (0x83E9: no fleeing out). After it, VALA's line about his hidden soul.
  **23 (1,3): SEARCH finds the secret door north** (random a search); **6 (1,2): the Vault of the Soul**: EXPLORE
  ROOM: **12 iron golems, 6 medusae**; won: the soul freed, the end ("A GATE BEGINS TO GLOW", 22 (0,0) to the Well).
  The plan (Cluebook p.51): before the Dreadlord's door, Enlarge on the fighters, Haste, Bless, Prayer, a Globe of
  Invulnerability on each magic-user; if they win the initiative and cast, back round a corner; else Fireballs and Ice
  Storms on the giants (the plan: Hold Monsters on the giants first, the Silver Blades Inbox), Hold Person on the
  priests, the fighters on him (spells and missiles barely touch him).

## Player 153 (2026-12-11): back to the castle gates; VALA's CON restored; the castle entrance (ECL3 96): Sargatha won

- Lab `~/gbr/player_lab/p153/` (copied from p152, paths changed).
- **The Lead's 06:06 rule in the drive:** `cwalk82.sh` keeps a won wanderer with one member dead (status 6, not VALA):
  `wmfix.sh`, then **`raise.sh TAG`** (the living cleric holding RAISE DEAD casts it from camp; on a failed raise the
  pre-fight H, kept in `hbak/`, is put back and the drive reloads). None was needed on this walk.
- **A fault that threw away won wanderers (*seen*):** a fight whose foes are all at 0 HP can still sit on the combat
  menu (or an open AIM); `after.sh` then took nothing, `save.sh` failed (SAVE FAILED in the cwalk log), and
  `fixretry.sh`, which starts by reloading H, went back to before the fight. Player 152's "hours a stretch" was partly
  this. `wmfix.sh` now ends the fight again (endfight, after) while the menu shows, and stops (exit 1) instead of FIXing
  from a stale H when the save fails.
- **The walk** (`drive82q.sh 15 11`, from (8,8) then (1,14)): six wanderer rounds won (the castle guards' bands among
  them), nobody dead; rests broken at (5,14) and (12,8) (six tries each), fine elsewhere; **arrived (15,11) 08:58**.
- **CON (Jeremy via the Lead, 07:52: no CON loss from Raise Dead is kept):** the audit found VALA only (18 -> 17 over
  Player 141's and 146's raises; max HP 100 -> 91 at the second). **`confix.py NAME CON DHP`** edits slot H's record
  (CON pair +0x18/+0x19, max HP +0x70, HP +0x1B5) with DOSBox stopped; then reload. VALA: CON 18/18, max HP 106 ->
  **`p2start/p153d_gates_con`**. `raise.sh` now does the same after any raise (the pre-fight save's CON and max HP;
  `raise_stats.txt` logs before and after).
- **ECL3 96:** YES at the gates: "THE SPIRIT OF OSWULF BLESSES YOU", then (0,8) facing E (journal 29).
  **Sargatha met on the first step** (1,8): SIGN / READ / REFUSE / ATTACK MEDUSA (a vertical SELECT). **The horde is
  4 cockatrices, 4 storm giants, 6 medusae** (not basilisks). Lost five times (a wipe by gaze with four members'
  mirrors unreadied; then with mirrors readied, wins with 2-4 dead or stoned): **the storm giants are the danger**
  (a Lightning Bolt kills NESSA before she acts; then their melee). **Won with nobody dead when NESSA's first two casts
  are Hold Monsters on the giants** and the fighters go for them (`plan96h.txt`, `sarg2.sh`); the cockatrices and
  medusae fall to the necklaces and melee. Mirrors: GARRET, TOMAS, KELVAN, DURGIN readied theirs (GARRET's Silver
  Shield +5 and TOMAS's shield off; KELVAN's and DURGIN's wands unreadied): `p153f_96_mirrors`.
  The won meeting came on the way from (8,8) (`sarg2.sh`: the alcove (8,9) WAIT -> (8,10), then S S W S S S E; a
  first meeting there at (8,12) was lost). Saves `p153e_96in`,
  `p153g_96_88` ((8,8), not met), `p153h_sargwon(f)` ((8,15)).
  **Correction to Player 152:** ECL3 96's monster 1 is the COCKATRICE (seen in the fight), not a basilisk; so in 97,
  mon 1 = cockatrices, mon 0 most likely the basilisks.
- **Resting at (8,15) (96):** the rest's text "MORE GUARDS OF THE DREADLORD HAVE AWAKENED FROM THE ICE AND TRACKED YOU
  DOWN" (5 medusae, 5 storm giants) wasn't in `rr.sh`'s list, so a broken rest was taken as done (now added). That
  wave, fought with three Hold Monsters on the giants first, was won with three dead (both clerics): reloaded.
- **ECL3 97, the plan (*code*, `ecl3_97.txt`; `cplan97.py X Y F TX TY [avoid ids]` walls only, absolute NESW moves):**
  on-step by cell id (0x8151, index = id). Each once (flags): **18 (14,8): 6 of mon 12 (giants), "THE GUARDIANS HERE
  WERE WAITING FOR YOU. YOU ARE TAKEN BY SURPRISE!"; won: the amulet 'FOR THE BASILISKS' ([4CD3]=1)**; with it, **14
  (1,2)/(3,2): "THE NUMEROUS CREATURES IN THIS ROOM SHY BACK"** (without it: 10 cockatrices + 6 basilisks, then FIGHT /
  RETREAT waves of 6+6); **15 (2,2): the treasure and a fight** (the Scimitar +5). 19 (9,3), (8,4), (11,5), (10,6):
  a patrol (6 of mon 9, 4 medusae, 4 cockatrices), then the letter: STEELEYE. **12 (4,2), 13 (0,2): ballista traps**
  (6d6 each; the thief's detect, then LEAVE REMOVE SET IT OFF). 4 (11,1): 5 medusae, 4 cockatrices, 6 basilisks (a
  frozen room). 9 (6,1): storm giants (PARLAY sells the false map). 27 (2,5) (and 24-26): a golem trio; **31 (0,14):
  the iron golems (SPEAK, STEELEYE; the magic mouth's FOOL starts the fight).** 28 (3,8) the lever (NO), 30 (4,15)
  the sign (RETREAT), 22 (15,15) Sargatha's corner (GIVE CHASE -> ECL 64), 7 (9,0) the ceiling.
  **Route:** (15,0) S x8, W -> 18 (14,8); then `ENNNWWWWWNWWWWWWNNWNWS` -> (2,2) (19 at (11,5), 12 at (4,2), 14,
  15); then `NESESSSEEEESSWNWSSWNNWWNWWWSSSSSSESWSESWS` -> (0,15) (14, 12 again, 27 at (2,5), 31 at (0,14)); avoids
  7, 8, 22, 23, 28-30. The stairs up (0,15): "THIS STAIRWAY LEADS UP. DO YOU CONTINUE?" -> ECL 98.
- **The rest that worked (96, (8,15)): only the memorizing time** (`rr2.sh`: camp REST takes the time the queue needs,
  9:15 here, instead of `rr.sh`'s added day): through on the first try, after four broken day-long rests (*code*: 96's
  and 97's rest rule from [4CF4], 2 now: [7ED3] = 20 + 5x). Saved `p153i_96rested`.
- **The stairs (15,0):** nothing on arrival; a press E (into the edge) gives "YOU ARE AT A STAIRWAY HEADING UP. DO YOU
  CONTINUE?" YES -> ECL 97 (15,0) facing W ("YOUR PUNY SKILLS ARE NO MATCH FOR MINE"): **`p153j_97in`**.
- **ECL3 97 walked (stretch 11 done):** (15,0) S x8 to (15,8) (`p153k_97_158`); camp Haste, Bless, Prayer, W: **id 18
  (14,8), 6 cloud giants, won on try 1, nobody dead** (`f18.sh`, `plan97_18.txt`: NESSA's three Hold Monsters first);
  the amulet flag [4CD3]=1 (`p153l_18won(f)`, rested `p153m_18rested`). **Id 19 (11,5), 5 driders, 4 medusae, 4
  cockatrices: won on try 1, nobody dead** (`f19.sh`, `plan97_19.txt`; `p153o_19won(f)`). **Id 12 (4,2): "YOU HAVE
  DETECTED A TRAP!" REMOVE, DURGIN: disabled.** Id 14 (3,2): the creatures shy back (the amulet). **Id 15 (2,2): Potions
  +1 and +2, Bracers (AC 3, +7), Scimitar +5, Hammer +4, 130 gems, platinum** (no fight). **`takelight.py` takes only items
  of weight <= 25: the Scimitar (40) and Hammer (50) were left and lost on leaving** (restored `p153q_97_32`, taken by
  hand: POOL, `give2.py`, then `takepp.py GEMS` before `takepp.py`: the gems are worth more a pound; 16 gems and 255
  platinum left, nobody could carry more). `wmfix.sh` now stops when magic items are left on the pile. **The Scimitar +5
  won't ready for DURGIN** (fighter 9 / thief 14: the game leaves it NO) and KELVAN (his Scimitar +4 readied) is at his
  weight limit, so the +5 rides in DURGIN's pack until town. TOMAS: Hammer +4, Bracers +7. Rested (`p153u_22_rested`).
  **Id 27 (2,5): the golem trio, SPEAK, STEELEYE: "THE IRON GOLEMS FADE BACK INTO THE SHADOWS"** (no flag: they come
  back each pass). **Id 31 (0,14): the magic mouth says FOOL; SPEAK, STEELEYE: "THE IRON GOLEMS MOVE ASIDE."** Then S
  to **(0,15), the stairs up to the Sanctum: `p2start/p153z_97_stairs`** (slot H; full HP; NESSA one Hold Monsters
  short of a full rest). The stairs prompt needs a press into the edge, as in 96 (not tried: stretch 12 next).
  Movement: DURGIN and KELVAN carry ~3,800 platinum each (DURGIN movement 3).

## Player 152 (2026-12-10/11): the teleporter (id 8) won; town (trained, sold, banked); the castle entrance (ECL3 96) read

- Lab `~/gbr/player_lab/p152/` (copied from p151, paths changed).
- **The walk to the teleporter** (`FIGHTS=... drive82.sh 12 3 p152b 15`, from (6,5)): 12 rounds, about four hours, mostly
  interrupted rests (rr.sh's six tries, about 30 minutes each time). Wanderers: the castle guards (dread guards and
  legion wizards) twice, **each won with two members dead** (reloaded), remorhaz three times and 12-headed hydras: won.
  **The drive doesn't stop at the teleporter's page**: cgo82's one-press-early stop missed it, and the page (ATTACK
  LEAVE) is an "other prompt" (cwalk exit 1), so the drive reloaded H twice; killed, then `cgo82.sh 12 3` by hand
  stopped on the page. **Id 8, three remorhaz: ATTACK, `here.sh`: won, nobody down** (1,160 XP each), then "HERE
  STANDS A GLOWING GATEWAY. DO YOU ENTER?" YES -> the Well (ECL 33) (14,7) facing W.
- **The Well's portals** (*code*, ECL1 33 0x8488: cell id - 9 indexes ECL 0x9DC7 and the page 0x9DD7): id 9 (1,1) town
  (16), **id 10 (7,1) the Ruins (32)**, 11 (8,1) the HQ (34), 12 (14,1) 32, 13 (3,3) mine 52, 14 (12,3) the Sanctum (98),
  15/16 (1,7)/(14,7) ECL3 80/82, 17-18 Dungeon 64/65, 19 66, 20 99, 21 (1,14) the castle (96), 22-24 80, 64, 34.
  `tgo.sh 1 1` from (14,7) passes (7,1) first and took the Ruins: from (14,7) avoid the others
  (`GEO=GEO1 BLK=33 tgo.sh 1 1 7,1 8,1 4,1 11,1 14,1 3,3 12,3`). **Id 21 (1,14) is the castle's portal** (page 6):
  the next trip back skips the crevasses, once it is open.
- **Town:** the Vault (7,9) DEPOSIT, POOL; the hall (7,6): **GARRET 14 -> 15, DURGIN (thief) 13 -> 14**; nobody else due
  (the party menu's cursor stays where it was: TRAIN is three Downs from CREATE only the first time; `game.party()`
  reads the levels). The shop (14,6): GARRET's Long Sword +4 sold (5,000; `takepp.py` left 0 in the shop's pool and
  leaving asked nothing); missiles not out (KELVAN 30 Arrows +1, 20 Arrows), nothing bought; the Vault again. **Leaving
  the Vault:** Enter at its page returns to the menu; E (GOOD DAY) then walk off at once (`tgo.sh 7 7`). FIX, rest.
- **ECL3 96, the castle entrance** (*code*, lab `ecl3_96.txt`, `map96.py` (walls and ids), `cplan96.py`; Cluebook
  pp.44-45): the party arrives at (0,7) facing E (or (0,8)). On-step by cell id (0x8296): **id 0: Sargatha** (20% a
  step until met): SIGN WITHOUT READING robs the party and sends it to Dungeon 64 (never); READ explodes (4d6) and
  fights; REFUSE or ATTACK fight 4 basilisks (mon 1), 4 storm giants (16), 6 medusae (33). **Ids 2/3, the row 6/9
  alcoves:** entering one rotates the party (WAIT) to row 5/10 (no lever needed); **ids 4/5 rotate back only once
  a lever (ids 6 top, 7 bottom) of the same column group is pulled**. Ids 8/9: (9,15) facing E <-> (13,0). **Id 10
  (6,9) a gateway to the Well (ECL 33).** Traps 22-25 (pit 4d6, scimitars, the ceiling 6d6, spears): DISARM -> WHO:
  the best thief's skill (PARTY_CHECK) against d100, 1,000 XP. Fights: 13 (15,10) giants and driders; 15 driders;
  16 basilisks + medusae; 20 cloud giants; 21 officers; 26 priests; 27 the cloister (+treasure); 30, 31, 32 medusae and
  basilisks; 14 spell ingredients (treasure, no fight); 12 the dwarf (HELP: journal 64); 17 the mad cleric (SPEAK:
  journal 67). Rest interrupted: guards (medusae, + driders or storm giants). **The stairs up: (15,0) -> ECL 97.**
  **`cplan96.py 0 7 1 15 0`: E along the corridor to (8,7), S, the alcove (8,9) -> (8,10), S to (7,15), E (9,15)
  -> (13,0), E to (15,0): no set fight and no trap** (only Sargatha on the way); the Cluebook's 15 -> 16 -> 23.
- **ECL3 97, the middle level** (*code*, lab `ecl3_97.txt`; Cluebook pp.46-48): arrives at (15,0) facing W; **the
  stairs up to the Sanctum (98) at (0,15)**. The golems (24-27, 31 in the Cluebook) ask SPEAK FLEE ATTACK; SPEAK, then
  the word from `.lab` (the code compares one string; the magic mouth's word makes them attack). Traps (DETECT:
  LEAVE REMOVE SET IT OFF; ceiling, floor, ballista 6d6); "DON'T PULL THIS LEVER": NO; "PROCEED NO FURTHER":
  RETREAT; Sargatha's corner: WAIT, never GIVE CHASE (NEW_ECL 64). The storm giants' PARLAY sells a false map.
- **Back to the castle gates** (the Well's (14,7) portal -> ECL3 82 (12,3) facing W, *code* 0x8200; `dplan82.py`:
  119 id-0 steps to (15,11)): `drive82q.sh` (drive82.sh with `RRN=n` rest tries). **Rests in 82 fail most of the
  time** (three tries at (0,15) and (8,8) broken again and again; a failed rr leaves its interrupting band on screen
  for the next round), and **the castle guards' wanderer band (6 dread guards, 2 legion wizards) killed members in 5 of
  7 meetings this run** (won each time, but a cleric or two dead: reloaded). `RRN=0` (FIX only) walked on with spent
  spells and lost two members to cloud giants and mastodons: don't. Stopped at (8,8) (slot H = `p152l_88_ready`:
  full HP and spells), 90 id-0 steps from the gates. Saves `p2start/p152a`-`p152m*`; `p152h_town_ready`.

## Player 151 (2026-12-10): USE in the lab (wands, necklaces); the castle guards (id 33) won; stretch 10 done (Oswulf)

- Lab `~/gbr/player_lab/p151/` (copied from p150, paths changed). The Lead's 12:36 answer: wands with real turns.
- **Who can ready a wand (*seen*, ECL3 82, VIEW ITEMS READY):** the ranger KELVAN and the thief DURGIN can, **once their
  readied MIRROR is unreadied** (the mirror holds the free hand, Player 150); TOMAS (shield and flail) can't. So Player
  142's "fighters can't ready a wand" was probably the mirror too (GARRET's was readied); not re-tested.
- **USE in combat (*seen*):** the menu `MOVE VIEW AIM USE CAST QUICK DONE`; U opens the actor's items (READY USE DROP
  HALVE JOIN EXIT, light on the first row); the light on a readied wand and U gives row 23 `ITEM:WAND` and the spells'
  AIM row (NEXT PREV MANUAL TARGET CENTER EXIT). **The clerics' readied Necklaces are spell 64** (record bytes: 7
  charges, spell 0x40): an item Fireball of 3, 5 or 7 d6 (*code*, the Silver Blades reconstruction's SpellFireball);
  wands: Fireballs 47, Lightning 51, Paralyzation 61, Ice Storm 87, the byte before it the charges.
- New `use.py NAME` (USE the first readied item holding NAME); **ctl.py: a plan entry `USE ITEM:SPELL`** (e.g.
  `KELVAN=USE WAND:FIREBALL/...`) uses it and aims as SPELL (the area rules: no member inside, centred for the most
  planned foes); an area use with no clear centre (2+ foes, no member within d2 13) melees that turn and keeps the
  charge; a member with no CAST (hit before acting) moves its next USE entry up; a spent or missing item drops its
  uses. `hold.sh` aims at `ITEM:` too. `cgfight.sh` appends `PLANX` (env); `planx_w.txt` the wand plan; `here.sh` uses
  `plancg.py` + `planx_w.txt` for any BC band (the wanderers after id 47).
- **Id 33 won** (try 10 overall; the wand plan's third: 1 the lab test, 6 dead foes; 2 lost with 4 foes left; **3 won,
  nobody dead**, TOMAS unconscious): Haste, Bless, Prayer in camp; NESSA's Fireballs and Ice Storms; KELVAN's Wand of
  Fireballs; DURGIN's Wand of Ice Storm; ALWYN and TOMAS two Hold Persons each, then their Necklaces; GARRET, VALA melee.
  Saves `p2start/p151a_wands` (H at (14,6) with the wands readied), `p151b_33won`.
- **The walk on (`drive82.sh 15 13 p151d`):** wanderers won: remorhaz, cloud giants + 10 mastodons, two ancient dragons,
  three BC bands; **lost three BC bands in a row** (unbuffed, in contact from the start: no clear centre for an area
  item) until **`here.sh` gave a BC band NESSA's Haste, ALWYN's Prayer and Hold Monsters first** (`CGHOLD=1`): then won.
  **The Fireball/Ice Storm area is "within 2" by a line walk from the centre** (*code*, the reconstruction's
  BuildTargetList and WalkLine, range 2): ctl's "none of ours inside" test is now the 5x5 box (was d2 <= 13). Rests at
  (2,8) broken six times running (rr.sh walks on unrested). VALA died to remorhaz once (reloaded).
- **Id 35 (1,14), 4 white dragons + 5 cloud giants: won on try 1 in two rounds, nobody down** (Hold Monsters, the
  necklaces and wands; `plan35x.txt`). Saves `p151e_at35` ((14,8) facing E), `p151f_35won`, `p151f_35wonr` (rested).
- **Id 47 (9,0) P1, three ancient (red) dragons: won on try 1, nobody down** (camp Resist Fire on all seven by `prep.sh`'s
  new `XBUFF="CASTER:SPELL_NAME@TARGET ..."`; Hold Monsters, Cones of Cold, Ice Storms, DURGIN's wand; `plan47.txt`).
  After it every wanderer was the castle guards: **of about ten, 3 won**, the rest lost and reloaded (the drive's loop).
  Faults fixed on the way: KELVAN's first Wand of Fireballs ran dry and vanished: **`use.py NAME+` readies a spare of the
  same name in the combat item menu (R) and uses it** (`USE WAND+:FIREBALL`; *seen*: the swap and the use in one
  turn); NESSA with no CAST uses her Wand of Paralyzation; **ctl.py acts only on a name panel read twice alike** (NESSA
  meleed once: the panel lagged the turn change and turn.py read the new actor).
- **Id 4 (1,1) P1: 5 white dragons + 4 cloud giants, then "HUGE WHITE DRAGONS CHARGE YOU!" (3 ancient dragons), no camp
  between: both won on try 1, nobody down** (Resist Cold on three; Fireballs, wands, necklaces; `plan4.txt`).
- **Id 41 (10,15), three ancient (red) dragons: won on try 1** (as 47; TOMAS unconscious).
- **Id 52 (15,14) from (15,15) N: 3 white dragons + 5 cloud giants (they breathe before the first menu), then "THE BLACK
  CIRCLE BREAK OFF THEIR ATTACK ON OSWULF AND CHARGE!" (the castle guards' band): both won on try 1, nobody dead**
  (ALWYN unconscious): wave 2 by `plancg.py` (holds first) + `planx_w.txt` + NESSA's wand. "THE SINGLE MAN WHO WAS
  FIGHTING BEFORE HAS DISAPPEARED."
- **Oswulf's spirit (15,13), N from (15,14):** VALA knows him; the staff glows; **journal entry 56**; 571 XP each; **the
  Silver Long Sword +5 and Silver Shield +5**: nobody could lift them (platinum): **POOL, give both to GARRET, then
  `takepp.py`** (125 platinum left). GARRET readied both: **AC -3 -> -9**, THAC0 -2, movement 6. **Stretch 10 done.**
  Saves `p151h_at47`, `p151i_47won`(r), `p151k_at4`, `p151l_4won`(r), `p151n_at41`, `p151o_41won`(r), `p151q_at52`,
  `p151r_52won`(r), **`p151s_oswulf`** (slot H: (15,13) facing N, rested, HP not full).
- **After the spirit, [4CBF]=255 sends wanderers to the normal table** (*code*, ECL3 82 0x8611: before the castle-guard
  test), and **52's cells are flagged by [4CBA] bit 4** (0x9768; `done82.txt` now `52:-1`). The walk to the teleporter
  (`FIGHTS=...,8:0 drive82.sh 12 3 p151u`): a remorhaz wanderer won; **stopped at the time cap** at (6,5), save
  `p151u_1x` (slot H: FIXed, not rested).

## Player 150 (2026-12-10): the Eastern Crevasses (ECL3 82) read and walked; the castle guards' set fight 5 of 5 lost

- Lab `~/gbr/player_lab/p150/` (copied from p149, paths changed). The Lead's (a): town -> the archway (3,0) -> the Well
  (`GEO=GEO1 BLK=33 tgo.sh 7 14`, the portal, Y) -> ECL3 80 (3,4) -> S, E into the village (0,8): **"DO WISH TO GO THROUGH
  THE VILLAGE?" YES goes straight to ECL 82** (*code* ECL3 81 0x9A44: NO goes back west) -> (1,11) facing E, P0.
- **ECL3 82, the Eastern Crevasses** (*code*, lab `ecl3_82.txt`; GEO3 82 one 16x16 block; the on-step table 0x84F3 by
  cell id, 0-based, id 0 = the wanderer roll): **a press into a type-5 wall warps** (index id-1; P=[4C6B]: P0 tables
  0x9C4F/0x9C7A, P1 0x9CA5/0x9CD0, new P >= 128 rubble; X 0x9BF7, Y 0x9C23; *seen* (5,9) E -> (1,7)); (1,11) W (type 10)
  back to 81; **(15,11), (15,12) E (type 9) the castle gates: DO YOU ENTER? -> NEW_ECL 96.** Set events: **19** (1,7) P0
  a cloud giant, 9 frost giants + 5 mastodons; **33** (5,12) P0 the castle guards (COMBAT WAIT FLEE ADVANCE; FLEE puts the
  party back at (14,6) and the next visit fights: "YOU HAVE DONE A FOOLISH THING"): 5 BC lords, 4 legionaires, 5 dread
  guards, 3 legion wizards; **35** (1,14) P0 hydras with cloud giants and white dragons (ATTACK/FLEE); **47** (9,0) P1 three
  red dragons, then **[4CBB]=255: every wanderer is the castle guards** until the spirit; **4** (1,1) P1 cloud giants and
  white dragons, then three huge white dragons; **41** (10,15) P0 three red dragons; **52** (3,4), (15,14) Oswulf holding
  them off: cloud giants and white dragons, then the BC (5+4+3+3); **49** (15,13) Oswulf's spirit (the staff, [4C86]=1:
  set): his weapons and 50,000 XP. **8** (12,3) P0 the teleporter's 3 remorhaz (ATTACK/LEAVE) -> the Well (opens the
  Well's (14,7) portal back, [4C62]=8). Wanderers 10-20% a step on id-0 cells, 20 quiet steps after a fight; 10% of them
  the castle guards. Rest is interrupted often (2 of 3 here).
- New `cplan82.py` (the warps) and **`dplan82.py X Y F P TX TY [TP]`** (fewest set fights, then fewest id-0 steps;
  `done82.txt` lists won fights; `TRUNC=1 ABS=1` stops one press before a set fight): **from (1,11), 19, 33, 35, 47, 4,
  41 and 52 are all unavoidable; ~240 id-0 steps.** `cgo82.sh`, `cwalk82.sh`, `drive82.sh` (cgo/cwalk/drive for 82: exit 7
  a wanderer (an ATTACK page or a fight on screen), 8 one press before a set fight); `vrest.sh` (vclose, rr, save);
  `prep.sh` (vfight's set-up alone); `plancg.py` and `cgfight.sh` (the castle guards). The rest scripts now see "ATTACK!",
  "MOVE VIEW" and "BATTLE BEGINS" as an interrupted rest; `here.sh` takes `plank.py B` when the foes are the BC.
- **Won:** two white dragons (wanderer); **id 19 on try 1, nobody dead** (TOMAS unconscious); wanderers: remorhaz,
  castle guards once (TOMAS unconscious), more; lost (reloaded): the castle guards twice as wanderers.
- **Id 33, the castle guards' set fight: 7 of 7 lost** (vfight with `plank.py B` x3; `plancg.py` Fireballs first; holds
  first; tries 6-7 the Lead-request's (a) in part: `CGSTAY=` every member holds the west corner and strikes only what comes): the foes act first and close at once on the open ground east of the corridor mouth; BC lords and legionaires
  take a member from 45 to 0 in a round, the wizards' Ice Storm, Lightning Bolt and Hold Monsters finish it (GARRET 99 -> 23 in one foe turn). **Asked the
  Lead (board).** The field (`tactics.walls`): a closed diamond room, the party in its west corner, the foes' way in at
  its north (28-33,10); no corridor to fall back into. Save **`p150h_82_at33`** (slot H: (14,6) facing E, P0, rested, all spells; E warps into 33).
- **Readying, *seen* (town, TOMAS):** a readied MIRROR holds the shield hand: the shield won't ready while it is, nor the
  mirror while the shield is, **with no message** (polled every 30 ms for 4 s). P149's GARRET and KELVAN had mirrors
  readied. TOMAS now wears his shield (AC 0 -> -5).
- Saves `p2start/p150a_town_shield`, `p150b_80_tele`, `p150c_82_entry`, `p150d_w1`(f), `p150e_82_at19`(r),
  `p150f_19`(f, r), the walk's `p150g_N*`, **`p150h_82_at33`**.

## Player 149 (2026-12-10): the Frost Giant Village: (9,15) won; the residence; the king's two fights

- Lab `~/gbr/player_lab/p149/` (copied from p148, paths changed). **Long jobs run detached** (`setsid nohup ... &`,
  polled by their log): a foreground call over 10 minutes is moved to the background and killed (rr.sh's first run).
- **(9,15), 7 mastodons + 7 frost giants:** `WALK=S vfight.sh 1 5 g6`: try 1 won with ALWYN dead (reloaded), **try 2 won
  with nobody dead** (both clerics unconscious). New `wake.sh TAG`: `rest1d.sh 1` (they wake at 1 HP), save, FIX, save,
  `rr.sh 8`, save.
- **The residence (12,14):** E E E from (9,15), N: TALK, ACCEPT (30,000 XP each): the woman walks the party to (2,15)
  facing W, no fight on the way.
- **The king (1,15):** TALK, AGREE TO HELP, then fight A at once: **the king's 3 frost giant guards fight on our side**
  (the game asks ATTACK ALLY when a member walks or strikes into one) **and 10 fire giants**; A won, its treasure 20,000
  platinum only (left: weight); a page, then fight B: **5 legionaires and 5 legion wizards, in contact from the start and
  acting first** (Ice Storm, Lightning Bolt, Hold Monsters). No camp between.
- New: `plank.py A|B` (A: NESSA's Ice Storms and Cones on the fire giants, cold-immune guards inside are harmless; her 3
  Hold Monsters kept for B; B: Hold Monsters and both clerics' Hold Persons on the wizards first, fighters strike them
  first); `king.sh T N` (c21.sh's frame: reload H at (2,15), Haste, Resist Cold x3, Bless, Prayer, the Globe, W, T, A,
  A then B); `kb.sh` (B alone from the screen). **`ALLY=names`** (env) in ctl.py, turn.py and foesleft.py: figures by
  name that are not foes; with it ctl backs out of an ATTACK ALLY move and guards, and a turn stuck three times guards.
- King try 1 (from the screen, A won cleanly, B wiped: GARRET down before his first turn, Fireball never aimable with
  the foes in contact); try 2 (Hold Monsters kept for B) **won both with TOMAS dead**: reloaded (a cleric); tries 3-4
  wiped in B (KELVAN spent every turn on ATTACK ALLY: **giants are two-cell figures (fp 2)**, `turn.py` walked him into
  a guard's second cell; now it walks and strikes by `tactics.cells`); **try 5 won both with nobody dead** (TOMAS
  unconscious). The legion wizards save against most Hold Persons and Hold Monsters (the same three aimed at again).
- **Loot at the weight limit:** B's 5 Bracers, darts, daggers, plate left (nobody could carry); the king's treasure:
  POOL the party's 17,442 platinum first, then items (GARRET Long Sword +4: he's at 16 items, so the Shield +4 went to
  KELVAN; DURGIN Plate +4 (sale) and Dagger +3; a Potion each to DURGIN, KELVAN, ALWYN), JEWELRY 75 and GEMS 483 (NESSA),
  then new `takepp.py`: each member (not VALA) takes as much platinum as they can, found by halving (the game takes
  nothing when it's too heavy): 1,210 left. `takelight.py` now skips unconscious takers. GARRET kept Banded +5 (the
  same AC as Plate +4, 100 lighter).
- **After the king (ECL3 81 0x99E4): "THE GUARDS ASK YOU WHICH DIRECTION": DUNGEON (west: NEW_ECL 80, the crevasses,
  (3,5) facing W) or CASTLE (east: NEW_ECL 82).** My Enter loop took DUNGEON: the party is at the crevasses' village door,
  the teleporter (3,4) beside it. Save `p149f_81_kingwon` (ECL3 80 (3,5)).
- **Town by the teleporter** ((3,4) N, YES; the Well's `GEO=GEO1 BLK=33 tgo.sh 1 1`, YES): **the temple's HEAL on KELVAN
  lifted the feeblemind** (temple (10,9): pick KELVAN, HEAL, the light on HEAL (sel.py doesn't see the light on that
  short row: it sits on HEAL after one Down and one Up), H; no message: INT 13, WIS 14, HP 68 -> 92). **Trained:**
  GARRET 14, VALA 15, ALWYN 14, NESSA 14, KELVAN 13, DURGIN 13 (thief), TOMAS 15 (after the wake: unconscious members
  aren't offered). **Readying:** a weapon must be unreadied before another is readied (GARRET's Long Sword +4); GARRET's
  and KELVAN's shields would not ready (not found why); sold the Long Sword +3, the Shields +3 and +4, Plate +4, Leather
  +5. **The sale money stays in the shop's pool (6,529 platinum); the loaded party took 539 and the rest was lost on
  leaving with NO** (`takepp.py` works there with `MENU="BUY VIEW"`). The Vault: DEPOSIT, POOL: it holds 125,091
  platinum, 2,286 gems, 228 jewellery, 2,011 gold; the party carries 1,000 platinum. `wake.sh`: full HP and lists.
- Saves `p2start/p149a`-`p149k`; **`p149k_town_ready`** (slot H: town (7,6), rested, all spells, trained).
  **Way on: the Lead's call (board, Requests):** stretch 10 is through the village (free passage; the guards' CASTLE
  answer goes east, NEW_ECL 82).

## Player 148 (2026-12-09/10): back to the crevasses; the Frost Giant Village: five guard fights won

- Lab `~/gbr/player_lab/p148/` (copied from p147, paths changed). The Lead's (a). **Town -> ECL3 80 (1,11)** in five
  legs, no wanderer: `tod3.sh`; `BLK=65 tgo.sh 3 9`, `mv.py E` (level 3, 5,6); `BLK=65 tgo.sh 13 9`, `mv.py W` (66
  level 2, 0,7); `BLK=66 tgo.sh 15 0`, `mv.py N` (level 1, 15,8); `BLK=66 tgo.sh 2 15`, `mv.py S`.
- **The village door from (1,11) is 395 keys by `cplan.py`** (through four warps; the door is reached on P0Q0: **any
  type-10 wall pressed facing E runs NEW_ECL 81**, *code* ECL3 80 0x84A0: `[C04D]`=1 there, W gives 66 or 32 by Q).
- **The memorize queue isn't in a save** (*seen*: refill, save, a reload and a rest learnt nothing): new `rr.sh` refills
  and rests in one sitting, reloading H and refilling again on each interrupted rest (6 tries; rests broke ~2 times
  in 3). New `drive.sh X Y TAG ROUNDS`: `cwalk.sh` until ARRIVED; a closed wanderer -> save, `rr.sh`, save; a death ->
  reload H (the last save) and walk on. **12 rounds, 00:11:** 11 wanderers, 3 deaths reloaded (white dragons with
  frost giants: TOMAS; 6 BC lords and 2 wizards: a wipe; 3 BC wizards and 2 cloud giants: a wipe, won the other
  time), the rest won (griffons and worgs, frost giants, mastodons).
- **ECL3 81, the village (*code*, GEO3 81 one 16x16 block, `LOAD_AREA_MAP 81`; events by cell id, the on-step table at
  0x8392 indexed by the id, 0-based):** arrival (0,8) facing E = id 1: **ten frost giant guards** (ATTACK or TALK, both
  fight; free passage once [4CB7]=1); ids 2-3 (2,8),(3,8) boulders; id 4 (4,8) **ten more guards from the side doors**;
  ice-blocked doors E (ids 3,4,6,7, BASH until it gives, boulders meanwhile); **id 34 (12,11),(14,11),(12,14),(14,14)
  a residence with women and children: TALK, ACCEPT = 30,000 XP each and a walk to (2,15) facing W**; **id 39 (1,15)
  the king: TALK, AGREE TO HELP** (ATTACK or REFUSE: 20 frost giants) -> two fights (10 monster-13 "fire giant dogs"
  with 3 guards; then 3 + 5 BC lords? + 5 wizards: records 96, 97), his treasure (483 gems, 75 jewellery, items),
  60,000 XP each, free passage. Optional: dragons (ids 26-27), worgs (28), the dragons' treasure (29), remorhaz (36),
  mastodons (38). `cplan81.py` (cplan.py on GEO3 81, no warps). Lab `ecl3_81.txt`.
- **Stretch 9, five fights won, each on try 1 with nobody dead** (`vfight.sh A B TAG`: reload H, Haste and both
  clerics' Bless and Prayer in camp, `WALK=` keys, BASH and ATTACK answered, `here.sh`; `vclose.sh TAG`: end the fight,
  light loot, coins, save, **stop if the save fails**, FIX, save; `rr.sh` after each): the entrance's 10 frost giants
  (0,8); the side doors' 10 at (4,8) and again at (8,8) (**the bash that breaks an ice door walks the party into the
  next square and its fight starts at once**: FIX and buff on the square before, *seen*: the first (4,8) fight began
  unbuffed with TOMAS at 14, reloaded); **4 mastodons + 4 frost giants** (9,10), **5 + 5** (9,13). Heavy treasure left
  each time. A failed save inside `wmfix.sh` let its `fixretry.sh` reload the older H (the fight undone): hence `vclose`.
- **The guard fights down the x=9 corridor are unavoidable** (`cplan81.py` with ids 9, 10, 12 avoided: no path to the
  residences or the king): **(9,15) id 12: 7 mastodons + 7 frost giants is next**, then E along y=15 to (12,15), N into
  **(12,14), the residence: TALK, ACCEPT** (30,000 XP; the walk to (2,15) facing W), W into (1,15): **the king, TALK,
  AGREE TO HELP**: two fights (the BC's "fire giant dogs" with 3 of his guards, then the BC mages and fighters).
- **KELVAN's feeblemind:** the strategy Inbox (Player 140, *code* temple.pas) says **the town temple's HEAL lifts it**;
  Player 147 read the list as having no cure: try the temple's HEAL on the next town visit.
- Saves `p2start/p148a_80_entry` ((1,11)), the walk's `p148d_N(x|r)`, `p148e_80_villagedoor` ((3,5) facing E, rested),
  `p148g_81_rested`, `p148i_81_sidefx`, `p148l_81_g3f`, `p148m_81_rested88`, `p148o_81_g4f`, `p148p_81_rested910`,
  **`p148r_81_g5f`** (slot H: (9,13) facing S, full HP, spells partly spent: `rr.sh` first). (`p148i_81_sidef` is stale:
  a pre-fight state.)

## Player 147 (2026-12-09): fight 21 won with nobody dead

- Lab `~/gbr/player_lab/p147/` (copied from p146, paths changed). **The closer's INTERROGATE answer:** `wmwin.sh` and
  `wmfix.sh` answer fight 20's "INTERROGATE HIM / LEAVE" with I (the Lead's 15:45, first item).
- **The Lead's (a) at fight 21:** `plan21.py` A: TOMAS guards (`kg=TOMAS`), `stay=ALWYN,NESSA`; ctl.py `ICECONE=1`
  (c21.sh sets it): an Ice Storm or Fireball whose best centre covers no planned foe becomes a Cone of Cold. B: the
  clerics' Hold Person and NESSA's Hold Monsters on the wizards first (they cast the Ice Storm and Lightning that wipe B).
  TOMAS still drops in A in most tries (the mastodons reach him before his first turn: he starts A at 27-47 HP twice).
- **The heal round didn't heal** (*seen*, tries 11-14): Heal and the Cures are touch spells, so on the AIM screen NEXT
  lights only members in reach and TARGET shows only there (`tgt.py`: "panel shows 'GARRET', wanted 'DURGIN'"). Now:
  heals try down the need list (`good[:6]`); `gather.py TO` walks a member up to 3 squares to TO and guards (heal21's
  `gat=ALWYN`); a heal nobody is in reach for is put back and the caster guards that turn (up to 4 times).
- Tries 11-15 wiped (11-14 in B, with 2-3 members down from A). **Try 16 (`MAXDEAD=2 ./c21.sh 15 8`) won with nobody
  dead** (ALWYN, TOMAS, DURGIN unconscious; one BC wizard fled), finished by hand: ctl's Cone of Cold aim looped on a
  "(USE CURSOR KEYS) TARGET" screen (E twice reaches AIM's EXIT, then ABORT SPELL YES; a cone from NESSA ran through
  GARRET and DURGIN), then a hand ctl plan without area spells. 18,361 XP each.
- **Loot at the weight limit:** the jewelry, then the 95 gems only by the 6th selected member (the treasure screen's
  Down moves the taker; `loot.selected`); left: plate, shields, swords, a Ring +1, two mage scrolls (nobody could carry).
- **Both clerics unconscious: FIX does nothing.** `rest1d.sh 1` (a day: each wakes at 1 HP), then FIX, refill, REST
  (D A R: 1 day 17 hours), FIX again (DURGIN): full HP, every list full.
- **Home by the teleporter:** `cwalk.sh 3 4` from (13,14). Walks 1-2 met wanderers that killed members (6 BC lords and 2
  wizards: GARRET, VALA dead; mastodons and giants: DURGIN): reloaded H. Walk 3 won a wanderer (2 frost giants, 5
  griffons) cleanly, closed by `wmfix.sh`, **which saves to slot H** (`p147t3_w1f`): my loop's next reload took that save,
  so walk 4 went on from it (NESSA's spent spells refilled in town). (3,4): "HERE STANDS A GLOWING GATEWAY", Y -> the Well
  (GEO1 33) (7,14); `GEO=GEO1 BLK=33 tgo.sh 1 1` (the portal, Y) -> town (3,0).
- **Town's cells** (*code*, `GEO=GEO1 BLK=16 mgeo.py` and ECL1 16's ON_GOTO at 0x852F, entry = cell id): the shop (14,6),
  Marcus (14,11), the tavern (10,6), the temple (10,9), the hall (7,6), the Vault (7,9), the mayor's house (id 7, NW).
- **The hall:** "ARE YOU PREPARED FOR ADVANCEMENT?" Y, the party menu: TRAIN CHARACTER, PICK starts on GARRET, Down to
  the member, Enter; not ready returns silently. **Only VALA trained** (91 -> 94 HP; an Enter at DO YOU WISH TO TRAIN is
  YES). Sold 10 unworn Bracers +6 (9,000 each: `sellall.sh MEMBER BRACERS`). The Vault: DEPOSIT, POOL: it holds
  109,099 platinum, 1,803 gems, 153 jewellery, 2,011 gold; the party carries none.
- **KELVAN is feebleminded** (*seen*, his sheet: INT 3 *, WIS 3 *; when, not seen: after fight 21's B, its wizards):
  ALWYN's Dispel Magic and Heal (both cast, `refill.py` showed them spent) didn't cure it; the temple's list has no cure
  for it (CURE BLINDNESS ... STONE TO FLESH).
- Saves `p2start/p147a_80_f21won`, `p147b_80_awake`, `p147c_80_fixed`, `p147d_80_rested`, `p147e_80_ready`,
  `p147f_33_well`, `p147g_town`, `p147h_town_hall`, `p147i_town_banked`, **`p147j_town_rested`** (slot H: town (7,8),
  rested, all spells).

## Player 146 (2026-12-09): the BC fight 20 won with Hold Person; VALA raised

- Lab `~/gbr/player_lab/p146/` (copied from p145, paths changed). Camp CAST lists checked first: ALWYN and TOMAS 4 Hold
  Person each, NESSA 3 Hold Monsters, the Globe on page 2; ALWYN also 2 Heal, 2 Raise Dead.
- **The Lead's (b): the clerics' Hold Person on the lords and legionaries** (foes 8-10 BC lords, 11-13 legionaries,
  14-17 the wizards): `GLOBE=1 WALK=E ANS=A EXTRA=";NESSA=HOLD MONSTERS/FIREBALL/HOLD MONSTERS/HOLD MONSTERS/ICE
  STORM/...;ALWYN=HOLD PERSON x4;TOMAS=HOLD PERSON x4;@HOLD PERSON=8,9,10,11,12,13;@HOLD MONSTER=11,12,13,8,9,10"`.
  Six tries: **won 1 (ALWYN, DURGIN dead), 3 (nobody dead), 4 (VALA, TOMAS), 6 (GARRET, ALWYN); lost 2 and 5.** Four
  wins in six against Player 145's three in nine.
- **Try 3's clean win was lost by our closer:** `wmwin.sh` doesn't answer fight 20's after-event (ECL3 80 0x938D: "ONE OF
  THE FIGHTERS IS BARELY CONSCIOUS", INTERROGATE HIM / LEAVE), so its save failed and `fixretry.sh` reloaded H.
  **After fight 20 answer I** (journal entry 2: the fighter talks about his companions), then save. New `c20k.sh` (c20g
  with a keep: a win with at most `MAXDEAD` dead, not both clerics, stops the run at the fight for a hand close).
- **The Lead's (a): try 8 kept, won with VALA dead** (tries 7-8 with `MAXDEAD=2`; 7 wiped); ALWYN's Raise Dead in camp:
  VALA 1/91 (was 100). A won fight with foes at "dying" stays on the menu: DONE, QUIT, CONTINUE BATTLE N ends it.
- **Loot with full packs:** dropped DURGIN's Leather Armor +2 and Shield +3, GARRET's 20 Arrows +1, ALWYN's Shield +3 (he
  can't ready it) for weight; took the four Bracers AC 6 (18,000 each) and 60 gems (DURGIN selected: the money goes to the
  lit member); left plate, shields, swords and two mage scrolls (weight). **VALA (an NPC) holds 4 Bracers, Plate +2 and
  more from before** (not this run): she can't trade or sell, so they're lost to the party when she leaves.
- **A rest relearns only what's still in memory:** spells cast are gone from the list (fight 20's Bless, Hold Persons,
  Raise Dead). New `refill.py` reads each caster's camp CAST pages and queues what's missing from the full lists in it
  (memo.py, YES); then REST by hand in the same sitting (camp R, D, A, R). `cwalk.sh` now closes a wanderer with
  `wmfix.sh` (wmwin.sh without its rest1d) and stops (`WANDERER CLOSED: refill`). `mem.py` (the record's memorized bytes)
  reads zeros in Silver Blades: not used.
- **Fight 21 (cell 46 on P1Q0, local (13,14), ECL3 80 0x9632) is two fights back to back:** A, 9 mastodons and 3 frost
  giants, its treasure 5,250 platinum (the party at its weight limit couldn't take even 100); then pages ("SOFT LAUGHTER
  COMES FROM BEHIND YOU", the party turned W: `[C04D]` is the facing) and B: 3 BC lords, 2 legionaries, 2 BC wizards, a
  legion wizard. **No camp between.** B's foes act first: casters hit before their turn have no CAST that round (*code*,
  the reconstruction's cbtacts.pas: damage stops casting; `castAllowed` is `spellsAllowed`, set each round from the
  stinking-cloud test). **It's a chokepoint:** the teleporter (cell 52 at (3,4): "A GLOWING GATEWAY", the Well's
  building 14) and the village door (3,5) E lie beyond it; the only other way out is back to (1,11) W.
- `c21.sh` (reload H at (13,13) facing S, buffs: Haste, Resist Cold on GARRET, VALA, KELVAN, Bless, Prayer, the Globe;
  step S; `plan21.py A`, then the treasure left and pages, `plan21.py B`). New in ctl.py: `FOESTOP=0` (stop when every
  free foe is held or dead), `kg=` (GUARD every turn), `PLANSTOP`, `CONTYES` (answer CONTINUE BATTLE Y while casts
  remain), `DYNHEAL` (cures on the member missing most), HEAL aimed like the cures. `heal21.py`: the heal round (ALWYN's
  Heals, Cure Criticals, NESSA's Minor Globe and Mirror Image; the rest guard). **A won fight's dying foes keep it on the
  menu: CONTINUE BATTLE YES lets the party act on** (the heal round ran four rounds).
- **Fight 21, five losses in a row, set aside for the Lead** (board, Requests 15:40): tries 1, 3, 5 wiped in B; try 2 won
  with ALWYN and NESSA dead; try 4 wiped in A (mastodons adjacent: the Ice Storm's safe-centre rule sent it at a
  cold-immune giant). TOMAS fought the mastodons and dropped in A in four of five (try 4 on: `stay=` for the casters).
- Wanderers on the way (cwalk): 6 BC lords and 2 wizards (DURGIN dead: reloaded), mastodons twice (won).
- Saves `p2start/p146a_80_bc20won` (VALA dead), `p146b_80_raised`, `p146c_80_fixed`, `p146d_80_rested`,
  `p146e_80_memorized`, `p146f_80_rested2` ((9,5)), **`p146g_80_f21door`** (slot H: (13,13) facing S, rested, all spells).

## Player 145 (2026-12-09): the BC fight 20: won three times, never without deaths; set aside for the Lead again

- Lab `~/gbr/player_lab/p145/` (copied from p144, paths changed); archive `player_lab/player145_lab.tar.gz`.
- **Player 144's five losses had a cause on our side: NESSA had no attack spell in memory** (*seen*, the camp cast
  list at `p144t`: Invisibility, Mirror Image, Stinking Cloud, Fire Shield, Cloud Kill, Death Spell, Globe; her
  MEMORIZE screen read `MAGIC-USER SPELLS: 5 1 5 3 6 0` free). Every "cast failed: back out" was a spell not in
  memory, not the aim list. **Check the casters' lists before a set fight** (camp: pick, M C). Learned: NESSA 5 Magic
  Missile, Mirror Image, Haste, 3 Fireball, Lightning Bolt, 2 Ice Storm, Minor Globe, 3 Hold Monsters, 3 Cone of
  Cold; ALWYN 2 Resist Cold, Hold Person, 2 Dispel Magic, Prayer, Cure Serious; TOMAS Resist Cold, Hold Person.
- **Memorizing:** `memo.py` leaves the queue at "MEMORIZE THESE SPELLS? YES NO" when its last E lands there: answer Y.
  **A queue doesn't survive a save and reload** (*seen*: queued, saved `p145a`, `rest1d.sh` reloaded H: nothing
  learned): queue and REST in the same session (22 hours here, no wanderer). `memo.py MEMBER` alone prints the free
  slots only from the camp menu.
- **`sel.py` now follows NEXT** on a paged list: NESSA's full load runs to two pages (CAST NEXT EXIT) and the Globe
  of Invulnerability on page 2 was never cast before (camp or fight). `globe.sh` (camp: NESSA's Globe on herself),
  `c20g.sh` (c20.sh with `GLOBE=1`: the Globe cast last in camp, after Bless and Prayer). Checked: effect 57 on
  NESSA in camp and at the fight's first menu (`tactics.figures(m)[i]['fx']`).
- **No CAST on a caster's turn means a hit before it** (*code*, the reconstruction's combat.pas `CombatMenu`: Cast
  only while `combatAddr^.castAllowed` is set; *seen* NESSA 58 to 12 HP, then no CAST). R1's "NESSA has no CAST"
  restart is that case.
- **The field has nowhere to hide** (the Lead's line-of-sight pull-back): the party starts in a closed diagonal pocket
  (rows 11-14 at x 24-33 of the fight map); its only openings (row 10 x 35-38, row 15 x 34-35) are behind the foes.
- **Fight 20, nine tries** (`c20g.sh 5 3 bc20 T N`, Haste, Bless, Prayer, R1 restarts): tries 1-6 without the Globe
  (the sel fault): try 2 **won with VALA, TOMAS, KELVAN dead**, five wiped. Tries 7-9 with the Globe on NESSA
  (no spell of hers failed after it; she ended each at 58/58): **try 7 won with VALA and ALWYN dead, try 9 won with
  ALWYN, KELVAN, DURGIN dead**, try 8 lost. VALA is held first and killed in most tries. Reload rule: every one a
  reload (a cleric among the dead). **Set aside for the Lead** (board, Requests).
- Saves `p2start/p145a_80_memoq` (the queue, not learned), **`p145b_80_memorized`** (slot H: (1,15) facing E, rested,
  all spells learned; one press E into fight 20).

## Player 144 (2026-12-09): town; Silver Blades stretch 8: the Western Crevasses' walker, the remorhaz, the kidnappers

- Lab `~/gbr/player_lab/p144/` (copied from p143, paths changed). **Combat 136's tool loop fixed** (tactics.py: a CAST
  on the menu that three `c`s in a row leave unchanged is refused: the doctrine again without spells; dr136b's
  ALWYN, CURE LIGHT WOUNDS). doctrine_tests pass.
- **The Drider Base to town** (`db2town.sh`, *seen*): 68 (7,15) **S** ("LEAVE THE COMPOUND", YES; W is a wall) -> 64
  level 7 (15,7); S -> level 8 (11,0); the gateway (8,11) -> the Well (1,8); the Well's (1,1) portal -> town. **Town to
  the crevasses:** `tod3.sh` (town -> the Well's (14,8) -> 65 (6,3)), 65 (3,9) E -> (5,6) level 3, (13,9) W -> 66 level
  2 (0,7), (15,0) N -> level 1 (15,8), (2,15) S -> ECL3 80 at [88,90] (local 1,11). Sold the spares (5 Bracers +4,
  NESSA's Bracers +7, plate, sword, crossbow; quarrels "WORTHLESS": discard YES); SHARE, the Vault. NESSA and DURGIN not
  ready to train; ALWYN can't READY his Shield +3.
- **ECL3 80 is one 16x16 GEO3 block reused as pages** (*code*: the block's on-move 0x8461-0x85D9 and tables at
  0x9C2C-0x9DB1; the reconstruction's explore.pas / view3d.pas): a step needs no wall or the barrier bits (off the map
  blocks in ECL 80); **a press into a type-5 wall warps** by the cell's own id (id-1 indexes the table of the page,
  `[4C05]`=Q and `[4C6B]`=P; *seen*: the step into (7,9) didn't warp, the press E did, onto (2,15) and the documents);
  the screen's coordinates ([x,y], the Cluebook's) are only a step count; events go by cell id and page (the remorhaz
  is id 7 on P0Q0, the BC fight 20 the same cell on another page); a type-10 wall is an exit: (1,11) W back to 66 (Q0)
  or the Ruins (Q1), **(3,5) E the Frost Giant Village (81)**. ECL3.DAX's block has a 2-byte header (table address
  - 0x8000 + 2). New: `cplan.py` (the planner; `TPQ=P,Q` asks for a page), `cgo.sh X Y` (walk by it), `cwalk.sh X Y
  TAG` (walk; a wanderer fought by here.sh, a win closed by `wmwin.sh`: loot, `money.sh`, save, FIX, save, rest),
  `kid.sh` (the kidnappers with buffs). `fixretry.sh`/`rest1d.sh` also reload on "MONSTERS APPROACH" (the crevasses'
  word, not PATROL). `money.sh`: TAKE, MONEY, each line with its amount typed.
- **Wanderers come often** (two in the first 20 steps; a rest broken 5 times in 6): BC wizards with cloud giants, white
  dragons with frost giants, 6 BC lords with 2 wizards (VALA dead: reloaded), mastodons with frost giants, griffons. All
  others won with here.sh's plan, some with members down (none dead). Rest after every fight (spells), not only FIX.
- **Won:** the remorhaz ([132,77], local 6,3 W; try 1, Haste/Bless/Prayer; 10 gems, 3 jewellery; +1 items left);
  **the kidnappers** ([146,50], local 2,0 page Q1: 5 BC lords, 3 BC wizards; try 1; TOMAS down): **the Phlan clerk
  freed** (journal 44). Her teleporter (cell 8,6 on P1Q1) only drops the party in the Well (flags 0x4C68/0x4C60 set):
  not followed.
- **The BC fight 20 ([192,74]; cell (5,3) on P1Q0, the same cell as the remorhaz on P0Q0; entered by the warp from
  (1,15) pressing E; WAIT or ATTACK lead to the same fight, *code* 0x92D1): five losses, set aside for the Lead.** The
  four casters (2 BC, 2 legion wizards) start 11-15 squares off: NESSA's whole list fails (out of the aim lists) while
  their Ice Storms, Lightning Bolts, Hold Monsters and Charm Person land; the 3 BC lords and 3 legionaries close in.
  `c20.sh X Y TAG T N` (r1fight.sh with `WALK=` keys and `ANS=` for the menu; `EXTRA=";spread=..."` reaches d1plan).
  The camp Minor Globe through `cure.sh NESSA MINOR_GLOBE...` went astray (GLOBE OF INVULNERABILITY's aim): not used.
- Saves `p2start/p144a_town`, `p144b_town_sold`, `p144c_d1_tunnel` (66 (2,15) facing S), `p144f_80_rested`,
  `p144k_80_remwon`, `p144p_80_kidwon`, `p144r_80_kidrested`, **`p144t_80_bc20door`** (slot H: (1,15) facing E, rested).

## Player 143 (2026-12-08): Silver Blades stretch 7 finished: the Gold Key, the seven worms, town, the Drider Base and the summoning room

- Lab `~/gbr/player_lab/p143/` (copied from p142, paths changed). **The Lead's (a) (board 17:14): KELVAN and DURGIN to
  the back** by camp ALTER ORDER (Select a member, arrow keys, Place): GARRET, VALA, ALWYN, TOMAS, NESSA, KELVAN,
  DURGIN (save `p2start/p143a_d1_order`). Combat placement follows the order: the front now takes the bites.
- **The Gold Key's four worms (event 25, 2,12) won on try 2, none swallowed** (`HOLDBRUTES=1 BLK=66 r1fight.sh 2 12
  worm 1 6`; try 1 lost TOMAS, swallowed). +10,020 XP each in the fight and **+50,000 each from the script** ("YOU
  TAKE THE GOLD KEY" comes after the treasure screen). Saves `p143b_d1_goldkey`, `p143c_d1_rested`.
- **The seven worms (event 30, 0,14) won on try 4, none swallowed** (tries 1-3 each lost one or two, swallowed:
  DURGIN, ALWYN, GARRET: the back rank is no shelter against seven). +4,471 each, no treasure. Save
  `p143e_d1_worm7won` (0,14, full HP, spells partly spent). The fleeing giants (event at 0,12, one time, flag
  [4CAE] 1) stopped the first walk: a walking script must answer ATTACK FLEE LET THEM PASS (save `p143d_d1_w7near`
  is after it).
- **Taking treasure with full packs (*code*, the reconstruction's CannotCarryItem):** the take refuses silently at 16
  items **or when the item's weight would pass the member's allowance + 1500**: the party's 16,774 platinum had every
  member at the weight limit, so even a ring (weight 1) failed for GARRET with 14 items. **POOL the coins, take, then
  SHARE**: what nobody can carry stays (179 platinum left). Dropped both Cute Yellow Canaries (10 gp) for room.
- **The summoning room isn't needed later (*code*):** it sets ECL2 68's [4CA0] bit 2; no other block of ECL1-3 reads
  [4CA0], and Sir Deric and Stiffbeard appear only in block 68. Its fight gives XP and the room's loot only.
- **Two branches:** `p142e_d1_rested2` (level 1) descends from `p141ak_d1_door`, saved **before** Player 141 entered
  the Drider Base; `p142h_db_rested2` is the other branch (no door guards, no Gold Key). This line had no Sir Deric, so
  **the Drider Base was replayed in it** (below). `p142h`/`p141ap` are dead ends now.
- **Town (the Well's portal from 64):** the Vault (7,9) DEPOSIT then POOL (it now holds 79,392 platinum, 1,586 gems, 146
  jewellery, 2,008 gold); **trained GARRET fighter 13, ALWYN cleric 13, TOMAS cleric 14, KELVAN ranger 12** (the hall:
  TRAIN CHARACTER, PICK by Up/Down from the lit member, Enter, "X WILL BECOME", Y; a member not ready returns to the
  menu silently: DURGIN, NESSA); sold 3 Bracers +4, 3 Shields, a Long Sword at the armoury (`sellall.sh` with
  `--max`), the takings SHAREd and banked. `p143f_town_trained`, `p143g_town_rested`.
- **The Drider Base, replayed:** the Well's (1,8) portal -> 64 level 8 (8,11) -> (11,0) N -> level 7 (15,7) -> E ->
  68 (7,15): Sir Deric (BE FRIENDLY, YES); **the iron golem took an empty answer as wrong** (Enter at WHO IS THY
  MASTER: the fight; won, melee only, `ctl.py want=9`); the skeleton's Chain Mail +3 to Sir Deric (READY: AC 0);
  **the guard station (6,8) won on try 1** (`CAST=VETERAN r1fight.sh 6 8`); **the meeting room (5,9) won on try 5**
  (`DS=DRIDER`; tries 1 and 3 lost, 2 and 4 won with a death); a patrol (3 necromancers, 6 hell hounds) at the camp
  after it, won with four down; **the summoning room (1,8 N) won on try 2** (`DS=DRIDER LAST=N`; try 1 won with DURGIN
  dead): +7,892 each; Sir Deric and Stiffbeard leave. Saves `p143h_db_deric`, `p143i_db_guardst`, `p143k_db_meetwon`,
  `p143n_db_summwon`, `p143p_db_rested` (slot H: 68 (1,7), rested, full HP). XP: GARRET 1,372,407, DURGIN 586,654,
  KELVAN 1,059,891, ALWYN 1,207,031, TOMAS 1,372,065, NESSA 1,353,134, VALA 2,159,475. Packs full again (11 Bracers +4).
- **Silver (seen):** **an NPC has no TRADE** (Sir Deric's items menu: READY USE DROP HALVE JOIN): four Bracers +4 that
  `takelight.py` gave him left with him (it now skips VALA and SIR DERIC). **A patrol interrupts FIX and REST in the
  Drider Base often** (four times this run): save before FIX; `rest1d.sh` (rest N days, reload H on a patrol) wakes
  the unconscious when no cleric is up, `fixretry.sh` (FIX, reload H on a patrol). **`r1fight.sh` prints WON while
  the last round still runs** (NESSA was mid-cast): close the fight with the D/Q loop before `after.sh`.
- Lab fixes: `tgo.sh` bashes a LOCKED door once the pick has failed (the summoning room's walk stopped at (2,8)).

## Player 142 (2026-12-08): Silver Blades stretch 7: the door guards, level 1's guards and the meeting room won; the worms and the summoning room set aside

- Lab `~/gbr/player_lab/p142/` (copied from p141, paths changed). **The door guards (ECL2 66, 3,15) won on try 5 of
  the Lead's six** (board 12:50), no deaths, +6,553 XP each: camp Haste on the party, Bless and Prayer, NESSA's
  Fireball aimed at an ettin whose burst caught two necromancers with none of ours inside; the hasted fighters reached
  the casters in round 2. Tries 1-4: 4 dead (round-1 Ice Storms and Lightning Bolts), two wipes and one win with two
  dead, **three of them partly our own Fireball** (below). Saves `p2start/p142b_d1_doorwon`, `p142c_d1_rested` (rested).
- **Level 1's guards at (1,10) (6 fire giants, 3 BC wizards: the BC WIZARD is monster 66) won on try 5** (+19,832 XP
  each; DURGIN and NESSA down, none dead): **the giants held first** (`HOLDBRUTES=1`: NESSA's three Hold Monsters on
  them, then Ice Storm, `AREA="ICE STORM"`: fire giants shrug off Fireball), the clerics' Hold Person on the wizards.
  Tries 1-4: three wipes and a win with KELVAN dead (reloaded: Raise Dead costs CON). Three Bracers (+6, 18,000) left
  on the floor (every pack full). Saves `p2start/p142d_d1_guards`, `p142e_d1_rested2` (1,10, rested).
- **The Gold Key's four purple worms (event 25, reached at 2,12): five tries, five wins, each with KELVAN or VALA
  swallowed whole** (dead at once from full HP: *code*, the swallow on an attack roll of 75+); reloaded each time (a
  Raise Dead costs CON). Tried: Hold Monsters first; fighters walking only to held worms (`hm=` in ctl, `turn.py
  --heldmove`); round-1 restarts when a member is down before NESSA acts. **Set aside for the Lead** (board, 17:10),
  with the seven worms (0,14) behind the same question.
- **The Drider Base's meeting room (5,9) won** on try 2 of the Lead's plan, none dead (+4,611 XP each): `DS=DRIDER`
  (NESSA's Death Spell on the driders first, then the Fireball on their cluster), the clerics' Hold Person on the
  necromancers. **A patrol (3 BC necromancers, 5 hell hounds) caught the wounded party on its way off the treasure
  screen** (won.sh's leave walked into it and pressed keys into the fight: ALWYN went down; stopped, fought with ctl,
  won, none dead). The rest at (6,8) was broken by patrols three times (`restall.sh` reloads and retries). Saves
  `p2start/p142g_db_meetwon`, `p142h_db_rested2` (5,9, rested).
- **The summoning room (1,7: 4 BC necromancers, 8 driders, 8 BC veterans): two losses** (a wipe; the second down to
  ALWYN and NESSA against 16), **set aside for the Lead.** It is entered from (1,8) going N (`LAST=N` in r1fight.sh:
  tgo's own path met a LOCKED door whose PICK vanished after one failed try: "LOCKED. BASH EXIT").
- **Silver (seen):** **a camp Haste hastes the whole party** (effect 39 on all seven from one cast; `fx.py` lists a
  member's effects); fighters and clerics **can't READY a Wand of Paralyzation** (GARRET with a free hand, TOMAS: "NO"),
  NESSA can with her darts unreadied. **Unidentified items are named by their name bytes** (record bytes 47-49, the
  game's item-name fragments, read from the reconstruction): `wands.py` lists them; the Wands of Paralyzation (51, +9)
  were GARRET's and TOMAS's (one now with NESSA), the Necklaces of Missiles ALWYN's and TOMAS's, Wands of Fireballs
  KELVAN's and NESSA's, Wand of Lightning TOMAS's, Ice Storm DURGIN's and NESSA's. **The aim list is in range only**: at
  the door the casters (9-10 squares off) are in Hold Person's list but not Fireball's (about 7).
- **Lab faults fixed:** (1) ctl.py's fallback (Player 141: planned targets not in the aim list -> any foe in it) sent
  NESSA's Fireball onto an ettin beside the party (DURGIN and ALWYN dead in try 4): **an area spell now goes only where
  none of ours is inside (d2 <= 13 for Fireball and Ice Storm), centred for the most planned foes, else no cast**; Hold
  Person's fallback skips non-persons. (2) `tgt.py`: after one TARGET the light doesn't restart on the actor, so Hold
  Person's second and third picks failed and `hold.sh`'s E then asked ABORT SPELL (YES loses the spell: *code*): now it
  walks NEXT to the same kind with TARGET shown. (3) `load.sh` sometimes types into CREATE CHARACTER on a slow start:
  `r1fight.sh` checks and reloads.
- New: `r1fight.sh X Y TAG T N` (dfight with BLK default 66, camp Haste via BUFF, plan by `d1plan.py`, ctl with
  `R1=NESSA`: a foe's cast before NESSA's first cast, or her turn without CAST, exits 2 and restarts, up to `RMAX`;
  `STOPAT=1` stops at the fight; `LAST=N` a last step by hand), `d1plan.py` (casters among brutes: Fireball's centre,
  holds, want; `AREA=`, `HOLDBRUTES=1`, `DS=DRIDER`, `EXTRA=`), `vi.py MEMBER N` (VIEW ITEMS with the light on row N),
  `fx.py`, `wands.py`. ctl.py prints the party's HP as it changes (`HP GA99 ... KE0*`: * down or held) and with `R1`
  also restarts on a member down before NESSA acts. **`load.sh` now Enters only until CHOOSE A FUNCTION** (a fast
  start took the second Enter as CREATE NEW CHARACTER, twice). **Python's output to a file is buffered: a fight log
  stays empty until ctl ends**; read the live state with ps.py and the figures.

## Player 141 (2026-12-08): Silver Blades stretch 7: the Dungeon levels 6-2 won; level 1's door guards and the Drider Base's meeting room set aside

- Lab `~/gbr/player_lab/p141/` (copied from p140, paths changed). **ECL2 65 on GEO2 65 is again one map with four
  levels** (*code*: on-move 0x8107, table at 0x9DDD, x / y / level; *seen*): 6 is the bottom-left quarter, 5 the
  bottom-right, 4 and 3 share the top half (3 = the east part and (5,6)'s corridor). Stairs (a press into the wall on
  the riddle squares): (7,10) E -> (15,10) level 5; (15,10) W back; (8,15) S -> (4,4) level 4; (4,4) N back; (3,9) E
  -> (5,6) level 3; (5,6) W back; (13,9) W -> ECL2 66; (1,10) S -> ECL2 64 (the arrival from 64's (12,0)). Riddles:
  WATER (7,10), SILENCE (8,15), WIND (3,9), FIRE (13,9) (+20,000 each). The teleporter (6,3) (reached from level 4's
  side only) <-> the Well's (14,8); the Well's (1,1) portal to town.
- **ECL2 68 is the Drider Base, not the seven worms** (*code*: Sir Deric, Stiffbeard, the chained skeleton's chain
  mail, the iron golem's password DREADLORD, the driders' barracks): Player 140's note on level 7's (15,7) E was wrong.
  **The seven purple worms are ECL2 66's event 30 at (0,14)**, the only way to the crevasses' tunnel (event 31 at
  (2,15), S -> ECL3 80); FLEE puts the party back.
- New: `evg.py` (a GEO2 block's event numbers), `wf.sh TAG` (won.sh, then camp FIX until everyone is at full HP, then
  save), `armory.sh` (65's armory: hulks then hydras), `totown65.sh` (level 3 to town by the teleporter), `inv3.py`
  (items with plus, price, weight: the item names on screen carry no plus), `trade.py N TO` (an item to a member;
  **the TRADE target is picked by Up/Down from where the light last was, and S selects: Enter is EXIT**). `tgo.sh`
  picks locks (`P` at LOCKED) and takes 25 steps; `dfight.sh` takes `BLK`; its BUFF loop no longer clobbers the try
  counter (`WON try TOMAS`).
- **Silver (seen):** camp **FIX raises the dead** with a memorized Raise Dead (VALA after the mages' fight: CON 18 ->
  17); a member killed is "dying" (st 5) at the fight's end and unconscious (st 4) after it; **an NPC can't SELL** in
  a shop (VALA: READY DROP JOIN ID); **a member can't DROP while unconscious**; the training hall's magic-user pick
  ("CHOOSE SPELL: LEARN") takes the lit spell on Enter: **a script that Enters through the hall's screens picks a
  spell by itself** (NESSA learnt Shocking Grasp: reloaded, Globe of Invulnerability picked). `sell.py` sells every
  unready match (KELVAN's two Composite Long Bows +2, his own included: a loss).
- **Background fights need `timeout` on the Bash call** (the default ends them at 10 minutes, mid-fight: the hydras' fight
  was carried on with `cont.sh`). **Wait for a fight job's FINISHED line, not its first "wiped"**: a job with tries
  left kept reloading and walking while the Player drove the game by hand (two runs pressing keys into one DOSBox; a
  try was lost and the hand walk typed into the camp menu). After a lost last try the game sits on the main menu:
  reload before any walking script (one typed into CREATE CHARACTER; nothing saved).
- **ECL2 66 (levels 2-1, *code* and *seen*):** arrival (0,7) level 2; (15,0) N -> (15,8) level 1 and back S; (0,7) E
  -> 65. Level 2: five umber hulks (2-3,7), the blind mage (7-10,6: AGAINST, with the Amulet: journal 13, 52, the word
  NACACIA, +5,000), his cache at (12,6) (NACACIA: Quarterstaff +4, Darts +3, Scimitar +4, Staff Sling +3, a wand), the
  trap illusion (4,0: DURGIN disarms; scrolls), six hydras' "large treasure" (0-1,0-1: 1,000 platinum, minor items),
  five fire giants and three necromancers (12-13,0-1), the screaming image (15,3: ATTACK IMAGE), random fire-giant
  patrols; the hydra gate (12,7) and its seven hydras (0-1,2-3) left alone. **Level 1: the Gold Key's worms (2-3,11-12)
  and the crevasses' tunnel (2,15) are reached only through the door guards at (3,15)** (event 26: 7 ettins, 3 BC
  necromancers, 2 BC wizards), then more guards at (1,10) (6 fire giants, 3 mages) and the fleeing giants (1,8, LET
  THEM PASS). **The guards: nine losses, set aside for the Lead** (board, 11:21).
- **ECL2 68, the Drider Base (*code* and *seen*):** entry (7,15) from 64's level 7 (15,7) E; Sir Deric there (BE
  FRIENDLY, YES: an NPC, AC 8, 70 HP; Chain Mail +3 from the chained skeleton (14,13) made him AC 0). **The iron golem
  at (10,7) asks WHO IS THY MASTER every time the party passes** (DREADLORD lets it by; a script that Enters through it
  starts the fight: one golem, killed by the +3 and +4 weapons). Monster 68 is the BC VETERAN: the guard station (6,8)
  (eight of them) won. **The summoning room (1,7: Stiffbeard, Sir Deric's mission) is reached only through the meeting
  room (5,9: 6 veterans, 5 driders, 4 necromancers): three losses, set aside.** The Well's (1,8) portal leads to 64's
  level 8 (8,11) (*seen*): the short way to the Drider Base.
- New (later): `NOR1=1` in dfight.sh plays on after a bad round 1 instead of restarting; `np.py` knows SIR DERIC (the
  fight tools aimed at him as a foe: ATTACK ALLY); **ctl.py: a spell whose planned targets aren't in the game's aim
  list now takes any live, unheld foe in it** (NESSA's Hold Monsters found none at the door guards and the spell was
  dropped); `drop.py MEMBER N...` (drop on the treasure menu; a readied item is unreadied first); `from66.sh`, `tod3.sh`
  (routes). `takelight.py` hangs when only an NPC has room (wf.sh timed out: leave and FIX by hand).

## Player 140 (2026-12-07): Silver Blades stretch 6: the Dungeon, levels 10-7 (finished)

- Lab `~/gbr/player_lab/p140/` (copied from p139, paths changed). **The Dungeon's first block (ECL2 64 on GEO2 64) is
  one 16x16 map with four "levels" side by side** (*code*, ECL2 64's on-move 0x8172 and its table at 0x9D50; *seen*):
  level 10 is x 0-3, 9 is x 4-7, 8 is x 8-11, 7 is x 12-15; 0x4C87 holds the level shown. The stairs are a press into
  the wall on a riddle square: (3,0) N -> (4,0) level 9; (4,0) S -> back; (7,15) S -> (8,15) level 8; (8,15) N -> back;
  (11,0) N -> (15,7) level 7; (15,7) S -> back; (12,0) N -> ECL2 65; (15,7) E -> ECL2 68; (0,12-15) W -> Mine 10.
  Each riddle image (events 8, 18, 28, 38) asks ANSWER / FIGHT; ANSWER, then type the words (`k.py Y O U R space ...`).
  A wrong answer drops the party at the Well. No fold tables: `tgo.sh` with `BLK=64` walks a level.
- New: `dfight.sh X Y TAG T N` (a Dungeon fight: reload H, `BUFF="ALWYN:RESIST_FIRE:GARRET ..."` camp casts, Bless,
  Prayer, tgo to the square, Enter through texts and menus, a ppat plan or `PLAN=`), `pos.py` (x, y, facing, level
  bytes). `ppat.py` takes `PRI` (kinds by priority: the first gets the Hold Monsters), `GUARD` (round-1 guards),
  `HOLDP=1` (ALWYN's and TOMAS's Hold Person on the human casters), `DSK=DRIDER` (Death Spell's aim). `won.sh` takes
  `TAKE="TOMAS:Plate_Mail+3 ..."` (heavy magic items by hand: takelight takes only weight 25 or less, and two wins left
  Plate Mail +3 on the floor). `sel.py` walks the light down a spell list that doesn't show the row (NESSA's at
  magic-user 12 scrolls: DEATH SPELL was off the screen and the cast never happened).
- **Silver (seen):** a member hit before his turn has no CAST that round (ALWYN and NESSA under the driders' round-1
  Lightning Bolts); Feeblemind (INT and WIS 3) stops a cleric's MEMORIZE and CAST outright, the cleric's Heal spell
  doesn't lift it, the town temple's HEAL does (free; no message shows); the treasure of a random-table fight is
  rolled again on a replay.
- Later: `here.sh LOG` (fight the encounter on screen now: Enter through a menu, ppat plan, ctl, cont.sh). **`won.sh`
  doesn't FIX** (its camp keys save): KELVAN walked at 0 HP, unconscious, from the hulks to town; run `E F` after it.
  `dfight.sh` can stop with "foes still standing" when ctl leaves the screen on GUARD DELAY QUIT: `cont.sh LOG` carries
  the fight on. A `restall.sh` started from the MAGIC submenu (CAST MEMORIZE ...) can't memorize: start from the camp
  menu. Lockpicks: `P` at "LOCKED. BASH PICK EXIT" until it opens (four or five tries). The cleric loadouts in
  `missing.py` carry three Resist Fire each now (a slot frees only when its spell is cast: the torture room's Hold
  Persons made the room).

## Player 139 (2026-12-07): the memorize fault fixed; Silver Blades stretch 5: Mines 9-10

- Lab `~/gbr/player_lab/p139/` (copied from p138, paths changed). **The memorize fault (asking for MAGIC MISSILE kept
  SHIELD) was full slots, not a wrong pick** (*seen*): a member's MEMORIZE list shows the free slots per level on row 18;
  with 0 free, M does nothing, memo.py still printed "ok", and REST relearned the old SHIELDs. A slot frees only when its
  spell is cast (NESSA cast her four Shields in camp). `memo.py` now prints the free slots, reports **NO FREE SLOT**
  when M leaves the count unchanged, pages back with PREV (forward-only paging missed ALWYN's PRAYER after HEAL),
  clears a pending queue (MEMORIZE on a member with an unconfirmed queue opens "SPELLS TO MEMORIZE": E, NO clears it,
  YES keeps it and adds nothing) and no longer drops the first spell with `--here`. Proof: four Magic Missiles
  memorized, REST, `ps.py` showed MAGIC MISSILE x4 (`p2start/p139a_town_mm`).
- New: `restall.sh [SLOT] [N]` (camp: memorize each caster's gaps by `missing.py`, whose loadouts are now the run's,
  then REST; reload on an interruption), `save.sh TAG` (save slot H, check the file changed, keep it: a first E after
  a walk is sometimes lost), `m8a.sh` / `tele.sh` / `art.sh` (Mine 8's ambush, the teleporter, Mine 9's artifact:
  reload, camp Bless/Prayer, step, fight). `mines.py` takes `MECL=51` (Mines 9-10: GEO2 49, the temple level's map;
  `mgo.py` picks it by level). The fight scripts' "go on" loop now also accepts an AIM row (ctl.py's round-1 budget can
  end mid-aim).
- REST relearns only what MEMORIZE queued: spent spells stay spent until memorized again.
- **`np.py`'s NP counted `loot.party`, which in a fight lists the foes too** (*seen*: turn.py said "no foes" beside a
  margoyle; ok.py named a PHASE SPIDER and GIANT SPIDER as members, three needless reloads). Now NP counts only the
  members and `ours(f)` tells a member by name (a fixed list); `ok.py`, `foesleft.py`, `ppat.py` use it; foesleft also
  skips garbage records (name bytes 0x88, HP 143: they made ctl ask ATTACK ALLY).
- Mine 10: `ppat.py` (a patrol plan from the live figures: Hold Monsters on the medusae, area spells medusae first),
  `pat.sh BH BX BY` (one patrol: reload, buffs, step, fight; tries), `cont.sh LOG` (carry on a fight on screen with
  the log's LEFT plan; `CONTN`), `chain10.sh "before:patrol:tag" ...` (rest, walk, save, fight, won.sh for each),
  `back10.sh N` (town to Mine N). **Fights over ten minutes must run with `run_in_background`** (a foreground call is
  moved to the background at 10 minutes and stopped 10 later): poll their output with a foreground until-loop.
- **A mirror readies only in a free hand** (ready.py's R left it NO while a shield or a readied wand held the hand).

## Player 138 (2026-12-07): Silver Blades stretch 4: KELVAN cured, Mines 3-4

- Lab `~/gbr/player_lab/p138/` (copied from p137, paths changed). New: `stats.py` (each member's six abilities, base /
  current, and the effects bytes: KELVAN's 13/3 and 14/3 showed the Feeblemind), `wdoor.sh` / `wfight.sh` (Mine 3's
  wyvern lair: reload H, camp buffs, step E, a plan with aim lists for every area spell), `wander.sh` (a wandering band:
  ATTACK, melee, won.sh). `mgeo.py` takes `GEO=GEO1` (the town is GEO1 16, the Well GEO1 33). `ctl.py` stops with the
  screen when one member's same turn line comes six times running (try 1's log had a GARRET line repeated many times).
- Later in the run: `np.py` (the party's figure count: **Vala makes it 7**; `ctl.py`, `turn.py`, `foesleft.py`, `ok.py`
  and others take foes as figures above it; Vala acts on her own), `foesleft.py` (a fight isn't won while a foe stands:
  held foes made one script call a fight won), `pfight.sh PLAN LOG` (a fight on screen: ctl, then melee until no foe),
  `wander.sh`, `bdoor.sh`/`bfight.sh` (Mine 6's barricade), `kdoor.sh`/`kfight.sh` (the Lizard King), `m7.sh` (Mine 7's
  mage and hulks), `temple.sh` (lift prompt to inside the Temple), `lift.sh N` (Temple to mine level N), `reloadp.sh
  SAVE WHY`. `mines.py` takes `MECL=50` for Mines 5-8 (`mgo.py` picks it by level). `ctl.py` answers NO to "ATTACK
  ALLY" (a stale square). **Open:** `memo.py` memorizes SHIELD when asked for MAGIC MISSILE once the Ring of Wizardry
  is worn (NESSA has four Shields); dying foes keep a fight open after `won.sh`'s endfight (press DONE, run it again);
  `load.sh` waits 9 s (6 s missed the title once); never start a second fight script while one runs (two DOSBoxes).
- **A spell in a ctl plan with no `@SPELL=` aim list is cast at nothing** (`aim FIREBALL -> []`): give every area spell
  its list.
- **Silver UI (seen):** the temple's HEAL list is vertical (`sel.py HEAL`); VIEW ITEMS's TRADE takes an unreadied item
  only, and TRADE WITH WHOM's light doesn't follow `pick.py`; R in ITEMS toggles the lit row (the light starts on row 1).

## Player 137 (2026-12-07): Silver Blades stretch 4: the Temple of Tyr, Mines 1-2

- Lab `~/gbr/player_lab/p137/` (copied from p136, paths changed). New: `mines.py` (Mines 1-4, GEO2 48 / ECL2 49: a press
  forward into a type-1 wall moves the party by the level's tables (0x4C69 - 1) and sets the half 0x4C6B; route with
  avoid squares), `mgo.py H X Y [h,x,y ...]` (walk it, checked each step; Enters through rubble and noise texts, NO at
  the lift), `mgeo.py` (`BLK=n`: any GEO2 map's walls and events, a path), `tgo.sh X Y` (walk a GEO2 map through text
  pages: the Temple is `BLK=50`), `mine.sh` / `minefight.sh` (the Ruins' mine entrance, Ruins 8 (3,12)), `tdoor.sh`
  (the temple's guard post), `won.sh TAG` (end a won fight, SHARE, take light magic items by `takelight.py`, FIX, save
  slot H, keep), `sellall.sh MEMBER NAMES` (a shop), `xp.py` (each member's XP, offset 300), `nbr.py`.
- **Silver UI (seen):** the wheel lift's menu (SURFACE TEMPLE 1 2 ... 9 B) starts lit on SURFACE: Right n times, Enter;
  TAKE asks MONEY / ITEMS while coins lie there (`give2.py` now presses I); the coin list's order shifts as kinds run
  out; a training hall's PICK CHARACTER takes `pick.py`, Enter, then Y; GEO2 maps print event numbers by the cell's
  first column (an off-by-one cost a walk to the wrong square).
- `ps.py`'s spell lists show what is memorized: after a REST a slot may stay empty (TOMAS's second Prayer, NESSA's
  Stinking Cloud): MEMORIZE again and rest once more.

## Player 136 (2026-12-07): the lab's spell pick checked; the Inner Sanctum, five more losses

- Lab `~/gbr/player_lab/p136/` (copied from p135, paths changed). **The "wrong spell" doubt was the foes' casts, not
  `cast.sh`:** a party member's aim shows `SPELL:<name>` on row 23 **with the AIM row on row 24** ("AIM:NEXT PREV MANUAL
  TARGET CENTER EXIT"); a foe's cast shows the same row 23 with row 24 empty and the foe on the panel. `ctl.py` took the
  foes' rows for its own and pressed aim keys into them. Fixed: `ctl.py` aims only when row 24 offers TARGET (else prints
  `foe casts X (who)` and waits); `sel.py` checks the light a second time before Enter. Proof (filmed, `p136/proof/`):
  a camp INVISIBILITY (the list lost it, nothing else), HASTE three times and FIREBALL twice in Sanctum rounds.
- New: `enter.sh T TAG` (reload I, camp buffs, step S into the Sanctum; T perturbs the start), `sanct2.sh T` (one try:
  `tplan.py`'s round 1, `ok.py` or `OK=ok2.py`, fight on with ctl's `LEFT:` plan), `tplan.py` (the Lead's (a): Ice Storm,
  Cloudkill on the casters, holds on the lords; `HOLDBACK=guard|spread|hide` for the fighters' first turn), ctl.py's
  `guard=`, `spread=`, `hide=` (first turn) and `stay=` (melee only when adjacent, else GUARD; `turn.py --stay`) items and
  its closing `LEFT:` line (the plan still to run: the old sanct.sh restarted every list on each call), `spread.py`,
  `hide.py`, `ok2.py` (bad only if a caster or two members are down), `litrow.py`.
- The party's XP is the record's u32 at offset 300 (Silver; one value for both of DURGIN's classes).

## Player 135 (2026-12-06): Silver Blades, the Black Circle HQ to the Inner Sanctum

- Lab `~/gbr/player_lab/p135/` (copied from p134, paths changed). New: `pplan.py` (the practice room's round 1: Haste on
  the member with most members near, holds on the lords and casters first), `hplan.py` (the hatchlings), `splan.py` (the
  Sanctum: area spells first on the foe with most foes within 1 and no member within 2), `pool.sh`/`pool2.sh` (buffs, one
  step south, the fight), `sanct.sh` (the Sanctum, reload on a bad round 1 by `ok.py`), `peek.sh` (reload, perturb, walk,
  report: does a square's event reroll?), `rest.sh` takes `NMEMO='"SPELL" ...'` for NESSA's empty slots.
- **ctl.py run with `setsid nohup ... &` from a tool call ended after a turn or two**: run it in the foreground with a
  timeout (and answer an `ATTACK ALLY: YES NO` with N, then run it again: it loops on that prompt).
- **Doubt, unchecked:** in the Sanctum the SPELL row twice read another spell than the one `cast.sh` asked for (HASTE ->
  LIGHTNING BOLT, FIREBALL -> ICE STORM); it may also be an enemy's cast on its own turn (ctl.py's `aim X -> []`). Check
  `sel.py`'s pick on NESSA's combat list before the next Sanctum try.
- A tool call's background job is stopped after 10 minutes unless started with `run_in_background` and a long timeout:
  long rests (`rest.sh`, ~6 minutes a try) need that.

## Player 134 (2026-12-06): Silver Blades, the Black Circle HQ, first part (to the practice room)

- **Silver UI (seen):** the camp CAST list shows only spells castable outside a fight (HASTE is missing: cast it in
  round 1); a magic mouth's "LEAVE CONTINUE" has LEAVE lit (Right, Enter continues); room texts fire one square early
  while walking on, but not after a camp stop (walk to the square before, buff, then step); a picked lock relocks after a
  reload; the Well's portal squares ask YES/NO and the HQ office's teleporter opens the Well's building 16 (14,14).
- **Lab tools** (`~/gbr/player_lab/p134/`, outside the repo; p133's carried on): `ctl.py` gains `rest=NAME,...` (they
  end their turns), BANDAGE in the DONE menu, and a failed cast drops only that caster's spell; `gplan.py` (a ctl plan
  from the live figures: clouds on the casters, holds on the fighters, MMFIRST=1 for Magic Missiles first);
  `hqfight.sh` (reload a slot, walk, step into a room, check round 1, fight; INSIDE=1, PLAN=...); `gate.sh` /
  `gatetry.sh` (reload to a small band); `rest.sh` (MEMORIZE the loadout and REST, reloading on an interruption; FIX=1);
  `goto.sh` (a Ruins walk with fights); `hqpath.py` (a move string over the HQ's walls); `inv2.py` (inventory with
  pluses, readied, weight, price); `keep.sh`; `mouth.sh`, `practice.sh` (the two rooms' loops); `reload.txt` (every reload).
- **Stretch 3, the HQ:** see `docs/strategy/silver-blades-plan.md`, "Stretch 3, the Black Circle HQ"; ends at
  `p2start/p134g_office` (slot J). The practice room (7,9) is stuck: the board's request to the Lead, 2026-12-06 12:02.

## Player 133 (2026-12-05): Silver Blades stretch 3, first half (Marcus, his assassins, the Ruins to the Ancient Red Dragon)

- **Silver UI (seen):** after SAVE, "QUIT TO DOS YES NO" has NO lit (N, or Enter, goes back; Right+Enter quits);
  shop and door YES/NO prompts have YES lit; selling is VIEW, ITEMS, SELL, Enter on YES (half the value); treasure TAKE
  asks MONEY / ITEMS while coins lie there (SHARE first); leaving a pile asks "go back?" (YES lit); E on an aim row asks
  "ABORT SPELL? YES NO" with NO lit (Y aborts); camp FIX heals (it casts the clerics' cures and rests) but leaves spent
  spells spent: MEMORIZE then REST; the DONE menu offers BANDAGE while a member is dying (status 5); darts readied can't
  be thrown at an adjacent foe and stop melee (DONE, QUIT); a FLEE at a dragon's "challenges" prompt moves the party
  off the square (Ruins sub-area 9: to 0,3, one step S of it).
- **The Ruins (ECL1/GEO1 block 32) fold a large maze onto one 16x16 map** with ten sub-areas (script variable 0x4C4B);
  the town's AREA map is off there. The model (lab `ruins.py`): an event square e in sub-area A walked in its exit
  direction (a 64-byte face table; squares 1-4 have a second) puts the party on the square of event tgt&63, tgt from A's
  64-byte table (255: blocked); tgt bit 64 changes the sub-area by a per-area rule; the tables sit 2 bytes after
  ecl.py's printed addresses. Checked on every step of ~600 walked (`rgo.py` stops on any mismatch: none).
- **Lab tools** (`~/gbr/player_lab/p133/`, outside the repo): `ctl.py` (a fight by plan: each caster's spells in order,
  an aim order per spell, a melee preference; the others melee by `turn.py`; NESSA ends her turn), `ok.py` (exit 1 when
  a member is held or down: the reload-as-a-tactic test after round 1), `bier.sh` / `prelate.sh` (reload, buff, start
  a fight), `march.sh` / `rgo.py` / `ruins.py` (walk the Ruins by the model), `after.sh` / `leave.sh` (end a fight, list
  the loot, leave it, FIX), `sell.py`, `inv.py`, `rv.py`, `mv.py`, `reach.py`, `pdfjpg.py` (the Cluebook's maps).
- **Stretch 3:** see `docs/strategy/silver-blades-plan.md`, "Stretch 3 played, first half"; ends at
  `p2start/p133f_ancient_dragon` (slot H). Next: the Black Circle HQ (ECL1 block 34; Ruins location 14), then training.

## Player 132 (2026-12-05): the fight layer checked at the Well; stretch 2 (the Well of Knowledge) played

- **The fight layer's addresses for `OP_GAME=silver` (Player 131) all held** against the screen in two fights (the
  Banites and swashbucklers after DUCK at the Well, then Black Circle troopers) and in every fight after: figures
  (0x8571), arenaLoc (0x7EE3), arena (0x86CE: walls and figure rows matched at 24 px squares), the aim list (0x86D2 /
  0x86D3: distances in half squares, max + min/2 from the actor; it holds the last aimer's list, a monster's too), the
  loot list (each take shrank it). One fix in `tactics.figures()`: the creature table runs on past the last monster into
  a record of 0xFF bytes (name "ÿÿÿ", HP 255) standing on a member's cell: skipped like an empty name.
- **Silver's combat menus (seen; the rebuild's combat code read only):** MOVE VIEW AIM USE CAST QUICK DONE; **DONE opens
  GUARD DELAY QUIT SPEED EXIT, and QUIT ends the turn** (Y doesn't). With no foe standing, QUIT comes back to "CONTINUE
  BATTLE: YES NO" and NO ends the fight; the fight does not end by itself when the foes are down. A Q on the main menu
  is QUICK (computer control); Space on a manual member's menu takes everyone off QUICK. Spells have a casting time: the
  targets are asked when the spell goes off later in the round ("23 SPELL:<name>" plus the AIM row; Hold Person / Hold
  Monster take up to three picks, E ends them, E with none asks ABORT SPELL?). A member hit earlier in the round has no
  CAST. Unconscious members can't be aimed at with cures in a fight.
- **Other Silver UI:** horizontal YES/NO prompts take Enter on the lit word (the Y key answered NO at "MEMORIZE THESE
  SPELLS?"; Left / Right move the light); SAVE offers A-J only; the treasure menu is VIEW TAKE POOL SHARE EXIT (Up / Down
  picks the taker; TAKE asks MONEY / ITEMS when coins lie there); the temple (10,9) heals free (HEAL, the member, HEAL);
  camp MAGIC: CAST / MEMORIZE, and memorized spells come back only after MEMORIZE then REST (rest heals no HP); DROP asks
  YES NO with NO lit.
- **Lab tools** (`~/gbr/player_lab/p132/`, outside the repo): `walk.py` (BFS over GEO walls, any block), `turn.py` /
  `fight.sh` (melee turns: strike the held or weakest adjacent foe, else step to the nearest; DONE-QUIT; stops at a
  caster's turn or a "23 SPELL:" aim), `tgt.py` / `cast.sh` (AIM by figure number, the panel's name checked),
  `endfight.sh`, `give2.py` (Silver's treasure menu), `cure.sh` / `memo2.sh` (camp casting and memorizing), `fl.py`
  (figures, held, the aim list, a wall map), `ready.py` takes `#n` for unidentified twins.
- **Stretch 2:** see `docs/strategy/silver-blades-plan.md`, "Stretch 2 played"; ends at `p2start/p132a_s2_done` (slot F).

## Player 131 (2026-12-05): KELVAN for FAELAR; ALWYN's WIS 17; the fight layer's addresses for Silver Blades; stretch 1

Unattended (Jeremy's 10:17 and 10:21 through the Lead). Lab `p131/` (k.py's screens; `ks.py`, `scanovr.py`,
`wis_edit.py` and its log, `give.py` (TAKE: Down picks the taker), `ready.py`, `buy.py` (money pooled), `sellgems.py`,
`walk.py` (GEO walls, MOVE mode), `memo.py` (MEMORIZE), `adv.sh` (Enter through text pages), `ecl1_16.txt` (the town's
script)).

**(1) KELVAN** (Silver Blades' CREATE NEW CHARACTER: human, male, ranger, neutral good; the first roll kept: STR 18/75,
INT 13, WIS 14, DEX 13, CON 17, CHA 14, 78 HP, level 8, 200,000 XP; `p131/kelvan_sheet.png`). FAELAR out by REMOVE
CHARACTER FROM PARTY (his `.WHO` written), KELVAN in by ADD, SECRET. **ALWYN's WIS 17:** the game's MODIFY refuses any
character whose XP isn't exactly 0, 66,667, 100,000 or 200,000 (rebuild's ModifyCharacterMenu; seen: ALWYN chosen, the
menu comes straight back; KELVAN chosen, the MODIFY screen): her `.SAV` bytes 0x14/0x15 16 -> 17 (`p131/wis_edit.py`,
backup `p131/backup/`), the sheet shows 17, the game's own save keeps it. Saves `p131a_ranger`, `p131b_alwyn17`.

**(2) The fight layer for `OP_GAME=silver`** (`orig.py`'s row; `tactics.py` / `ledger.py` take `spell_stride` and
`range_div`): arena 0x86CE, target count 0x86D2, targets 0x86D3, creatures 0x8571, arenaLoc 0x7EE3, loot 0x87C8,
ground table DS:0x1A9E, clouds 29 / 27, 117 spell names of 35 bytes, range = base + per level x level div 4. Found by the
instruction forms Player 91 used for Curse (`p131/scanovr.py` on both GAME.OVRs: the same counts and spacing) and the
rebuild's GDVars order. **Seen:** the ground table equals the rebuild's terrainInfo; **the loot list** at the mayor's
treasure read his twelve items in the screen's order and `give.py` took them by it. **Not yet seen** (no fight in
town): the figures, the arena and the targets: the first fight's job. Pool and Curse unchanged (the spell ranges
compared; doctrine_tests and ledger_tests pass).

**(3) Stretch 1 (New Verdigris):** the intro, the mayor's gifts (+2,500 XP; items to GARRET, DURGIN, ALWYN, NESSA,
KELVAN; Leather +1 to TOMAS spare); DURGIN thief 10 at the hall (the party menu with TRAIN; free); 15 gems sold at the
armoury for 677 pp (full value), the town list bought; the casters memorized and rested. **Silver's screens:** Up/Down
pick the member on the walking, TAKE and shop screens; a list's lit line is white text (not inverse: count white pixels
over the whole cell row); MEMORIZE's pages only go forward (NEXT) and, with spells pending, it shows them first and only
NO reopens the book (clearing them): memorize a day in one forward pass. The plan's section "Stretch 1 played" has the
rest. **`p2start/p131d_s1_done`** (slot E). A difference from the original needing a code change: no.

## Player 130 (2026-12-05): `OP_GAME=silver`; party A exported from Curse and imported; the demi-humans; the XP chart

Unattended (the Lead's 08:57 and 08:58). Nothing played in Silver Blades past the import.

**The lab's Silver Blades setting.** `~/gbr/player_lab/sbroot` (a copy of the GOG folder; `SAVE/`), `sb.conf` (from
`coab.conf`; mounts `sbroot`; **the DOS mouse off**, or GetKey polls the mouse), `re/silver_start.img` (START.EXE
unpacked). `OP_GAME=silver python3 tools/original_player/orig.py start|stop|...` as for Curse, display :97. The
`silver` row in `orig.py` (each address seen in DOSBox and checked against the rebuild's routine; the evidence is in
the row's comments):

| What | Silver Blades |
|---|---|
| data segment (image), RandSeed, NextRand | 0x0DE2, DS:0x599C, image 0xD2FE |
| script banks zone0-3 | DS:0x67C6 / 0x67CA / 0x67CE / 0x67D2 |
| party head, selected member | DS:0x7D3C, DS:0x7D38 |
| square and facing | DS:0x89D7 (x, y, facing: 2 E, 4 S) |
| script id, map id | DS:0xA4C2 (still to be seen changing at an area change); global cell 0x4BC5 (16 = the town) |
| record (439 bytes) | stats 0x10 (base, cur), strExc 0x1C/0x1D, memorized 0x1E (75), race 0x6B, hpMax 0x70, known spells 0x71, effects 0xFB, coins 0x103, levels 0x111-0x117, XP 0x12C, items 0x161, next 0x19D, status 0x1A6, THAC0 0x1AA, AC 0x1AB, HP 0x1B5 |

**Keys (`hooks.py`).** Silver Blades' GetKey (0x6EF:0x243) takes a waiting key at once; with no key it polls a mouse
or joystick if present, returns 0 in the demo (DS:0x67E9), else blocks in ReadKey (0x6EF:0x2A3). Polled screens go
through the game's input poll (0x6EF:0x3A9, which calls Crt's KeyPressed); the title and the text prompts call Crt's ReadKey directly, so
a third hook sits on ReadKey's `int 16h` (0xB79:0x318): BIN counts before the read and READS after it, and BIN ≠ READS
is a BIOS wait (`wait_kind` gives "key" at BCALLER). The counters moved: BIN 0x10, BCALLER 0x12, the stubs from 0x16;
the room is 0x100 for Silver Blades (vectors F0-FF, seen zero), 0xC0 for Pool and Curse (stubs end at Pool 0x88, Curse
0xAD, Silver 0xDF). `press()` counts a key as taken when READS moves. `waits_silver.json` names two waits so far.

**Playing it by hand (what differs from Curse).** The walking screen's arrows move the menu light: walking needs MOVE
first, EXIT leaves it. Letters don't pick from vertical menus; Enter and the arrows do, and a menu remembers its
cursor. In camp the party selection moves with the arrows (not Home/End). The lit item is drawn in inverse video
(the lab's `p130/lit.py` finds it on a screenshot).

**The export from Curse.** VIEW, ITEMS on the main menu to put the items away (`p128/ready.py`), save, then REMOVE
CHARACTER: it writes `NAME.GUY` (the 422-byte record; equal to `CHRDATJn.SAV` but the next pointer at 0x189-0x18C),
`NAME.FX`, `NAME.SWG`. Silver Blades' ADD CHARACTER, CURSE lists the `.GUY` files from SAVE. Saves `p2start/p130a_export`
(Curse J and the `guy/` files) and `p2start/p130b_sbimport` (Silver Blades A, the party in town, untrained).

**Not ported yet:** the fight layer (`fight=` has no loot table), `boot()` for Silver Blades (start by hand from the
title), the plans' Home/End selection. Lab: `p130/` (k.py, peek.py, lit.py, drv.py, cdrv.py, abilitems.py, mons.py,
rate.py, xpchart.py and its `.tsv`).

## Player 129 (2026-12-05): the Silver Blades plan for Jeremy's review (nothing played)

Unattended (the Lead's 07:57; Jeremy 07:20: a complete plan before Secret starts). **`docs/strategy/silver-blades-plan.md`**:
the import of party A from `p2start/p128h_won` (the six records decoded; Silver Blades' import read in Talonius' v1.3,
read only), the route in twelve stretches with entry-level floors and gear gates, the equipment plan (every notable item
from the scripts and item files, who wears it, the ACs at each marker), the spell plan (slots, scrolls, what each foe
takes from the monster records), the hard fights, traps and once-given consumables, seven questions for Jeremy. Found:
treasure gives XP as in Pool; DURGIN's STR 24 carries in the record's current byte but is lost at the first Enlarge;
FAELAR is at both his limits; the import reads `.GUY` files and `<name>.SFX` only. silver-blades.md Inbox 2 lines. On
the board to design (Jeremy). A difference from the original needing a code change: no.

## Player 128 (2026-12-05): Curse: the Dust restored, the Girdle on DURGIN, Tyranthraxus slain at the first try, the game won

Unattended (Jeremy 07:20: "He needs to use the dust and beat the game"). Lab `p128/` (p127's tools; `dust_edit.py`,
`try.sh <run> <seed>`: one traced try from `p128f_dust_haste`, `rnd.sh <run>`: orders on stdin, then the party and the
live foes from the next json, `film.sh`: a run's keys replayed and filmed, Curse; `backup/p127h1_t2_tyr_door`). Plan
`p128_01_tyr` (p117_06 with this start).

**(1) The Dust by save edit** (`p128/dust_edit.py`, log `p128/dust_edit.log`). **The record is the game's own:
ITEM2.DAX block 2 record 6** (Tilverton's guild treasure room), as the original copied it into GARRET's file when Player
92 took it (`p100k4_door_rm` CHRDATI3.SWG item 6: bytes 46-62 equal the DAX record's). Appended to GARRET's
CHRDATH1.SWG as item 12 (11 -> 12 items, 693 -> 756 bytes) with only bytes 42-45 (`next`) set to 0 (`08 00 06 53` in
p100k4); bytes 0-41 (the name the original wrote, " No   Dust ") and 46-62 as the original's. Every other file
byte-identical (cmp). **Charges: byte 60 = 1, as the game's record** (byte 50 = 5 is its plus; Combat 103 closed the
"5 uses" as a misread): not changed, so nothing is invented; one USE outside dusts all six. **Holder GARRET, not NESSA:**
the orders name none, NESSA's pack is full (16), and GARRET held it in this timeline. `p2start/p128d0_dust`. **Seen in
DOSBox:** GARRET's ITEMS lists "NO DUST" (row 16; `p128/dust_items1.png`).

**(2) The Girdle** (`ready.py 1 15`): DURGIN "YES GIRDLE"; his sheet: **STR 24**, THAC0 6, DAMAGE 1D8+13, AC -5, MOVEMENT 9
(`p128/durgin_sheet.png`). ALWYN's Cure Serious x2 in camp (DURGIN 38 -> 45, FAELAR 29 -> 35): **`p2start/p128e_girdle`**
(the fight's start, camp at 6,0). Then the orders' before-the-trigger steps: **USE the Dust: refused while unreadied
(nothing happens), READY, USE: the row gone**; NESSA's Haste in camp: **`p2start/p128f_dust_haste`** (second look: all six
.FX carry effect 71, durations 110, 130, 200, 140, 160, 160, and effect 39, 13).

**(3) The fight: try 1 of a fresh count, p128g1 (seed 61280101), traced (`logs/p128g1.trace.txt`, 19.9 MB), key turns
every round (orders in `logs/p128g1.field/*.orders`): WON, nobody dead.** Round 1: FAELAR's Minor Globe, NESSA's Minor
Globe scroll, TOMAS's Hold Person on the priests at 28,16 / 27,16, GARRET and DURGIN two margoyles; ALWYN's Hold Person
spoiled by a hit (50 -> 45), and at her hasted second menu **there was no CAST** (MOVE VIEW AIM USE TURN QUICK DONE; one
sighting, after a spoiled cast), so the tool's rules walked her to 31,11. Round 2: both memorized Hold Monsters at him
(no hold). Round 3: NESSA to 25,12, both read a Hold Monsters scroll (no hold); ALWYN's Prayer; the Haste gone. Round 4:
the next two scrolls: **him held** (fx 52 in the round-5 field; the field's text cuts the effects column: read the json).
Round 5: NESSA walked 7 squares round the margoyles and **struck him: TYRANTHRAXUS dead** (HP 0, status 5), DURGIN on
the way; FAELAR's Fireball on the priests. Rounds 6-11: Fireballs and Magic Missiles on the priests, DURGIN's blade (every
priest dead by round 12); rounds 12-22: the fighters on the margoyles (the dusted party unseen: none struck back), the
last fled. Nobody fell; HP at the end 289 of 306. Hold Monsters spent: 2 memorized + 4 scrolls (NESSA 2 of her 4 left,
FAELAR 1 of 3). **The count at this fight: 1 try, 1 won, 0 lost, 0 deaths** (Combat 109's 27/30 on ours).

**(4) The ending (*seen*):** the spirit's texts, the Gauntlet of Moander shattered in the pool, "TYRANTHRAXUS IS SLAIN
THIS DAY", the Knights of Myth Drannor, then Shadowdale's feast: **"YOU HAVE WON!"** (`p128/end_you_have_won.png`), and
the game returns to the party menu with every member healed (90, 49, 64, 49, 50, 42). **End save: `p2start/p128h_won`**
(SAVE CURRENT GAME, slot H). The plan tool stopped at the ending's animated pictures (a polled site, no key wait: its
process stopped by pid, cq.sh first so DOSBox stayed up). **Films** (on the PC, `Claude outputs/p128_curse_win/`, never
committed): `p128_ending_live.mp4` (the ending as it played, 07:40-07:44) and `p128g1_tyranthraxus_win.mp4` (the try
replayed from its keys by `p128/film.sh`, Player 42's replay.py: 731 keys, 0 drifts, the same "YOU HAVE WON!": a second look at the win). A difference from the original needing a code change: no.

## Player 127 (2026-12-04): Curse: Dagger Falls' scroll shop (the Lead's 23:00 (a)), back to 6,0

Unattended. Lab `p127/` (p126's tools; `t.sh <run>`: turn.sh cut to the figures and the doctrine; `clear.sh` /
`clearg.sh <run>`: "go" / guard for all while no foe stands (the no-blow rounds), stopping at the next foe; `reload.txt`).
Plans `p127_01`-`p127_03`.

**(1) There** (from `p126q_door_wands`): the ruins' west edge to the Glen (p127a0, `p2start/p127a0_glen`); the Glen's
north edge, Myth Drannor's edge, the Standing Stone, Ashabenford, Shadowdale, Dagger Falls' edge, SEARCH AREA (p127_02).
p127b0-b1 stopped on Glen answers the plan lacked (the thri-kreen's question, INSECTS); **p127b2: loss 1** (INSECTS
answered PARLAY: 6 giant and 5 phase spiders, key turn at round 1 only: GARRET 0, DURGIN 1; the plan now FLEEs INSECTS
and takes key turns every round); p127b3-b4 went to Tilverton (thri-kreen won by key turns in p127b4, nobody down).
**ECL1.80's journey lists (*seen*): "down" is not taken; "end" moves the light one down** (Tilverton's `j,end` chose
ASHABENFORD, its second; p126_05's three ends the Stone's fourth). p127b5 (from p127b4's fight checkpoint): no band,
camp saves at each edge, the shop's SHOP / EXPLORE: `p2start/p127b5_df_edge`.

**(2) The shop (hand session, *seen*):** SHOP is a TREASURE screen with BUY VIEW POOL APPRAISE EXIT (after POOL: TAKE
and SHARE too); **the price is twice the item's value**: ITEM4.DAX block 32 lists in reverse, and record 2 (Minor
Globe / Cloudkill / Hold Monsters, value 2,250) is the fifth MU scroll at **4,500** (the others 900-3,600: records 6-3,
values 450-1,800). The pool (650 pp after three scrolls from 3,350 pp) ran short, so the gems and jewellery were sold:
TAKE them to a member, APPRAISE, SELL each (54 gems, 10-1,000 gp, about 12,980; 17 jewellery, 222-7,092 gp, 37,982).
A pack holds 16 items: NESSA's Cleric scroll TRADEd to ALWYN, FAELAR's 6 arrows JOINed to his 44. **Bought 8: NESSA 5,
FAELAR 3** (spell bytes 88, 91, 94 read in memory; all READY), 36,000 gp. 6,336 pp left and SHAREd: `p127c_df_bought`.

**(3) Back** (p127_03, p127d0): the four legs and the Glen and the ruins, no band: `p127d0_door` (7,0). **At the door:**
the empty slots marked (one memfill visit a member) and REST (8 h, no band): **NESSA's Invisibility 10' back** (the 3rd
slot spent in the thri-kreen fight); every set as Player 126's. **The coins:** SHARE left each member 1,056 pp (1,056
encumbrance): NESSA, FAELAR and ALWYN fell to MOVEMENT 3; their and DURGIN's platinum DROPped (4,224 pp; MOVEMENT 12, 12,
9, 9); GARRET and TOMAS keep 1,056 each (MOVEMENT 9). Scrolls readied: `p127e_door_set`.

**(4) The temple.** The entry fight (p127f0, key turns every round), won in 6 rounds, nobody down: the Wand of
Fireballs at the far cluster, both Hold Persons on the high priests and the fighters on them, the clouds on the hounds.
Camp at 0,13: ALWYN Plate Mail +2 (Banded dropped): AC -1, MV 9; DURGIN's +2 to TOMAS (plain plate and Flail dropped):
AC 0, MV 9; GARRET's Flail dropped; TOMAS's Cure Light x4 on DURGIN (15 -> 33): `p127g_t1_geared`. To 6,0: p127h0 drew 7
hell hounds and 4 margoyles: **DURGIN 0 and GARRET 45/90 in round 2: reloaded** (reload as a tactic: the finale's spells
kept); p127h1: 2 hell hounds (Stinking Cloud, blades), then the plan's camp heal: **`p2start/p127h1_t2_tyr_door`**
(6,0 E). **There:** HP GARRET 90/90, DURGIN 38/49, ALWYN 50/64, TOMAS 49/49, NESSA 50/50, FAELAR 29/42; ACs -3, -5, -1,
0, -1, 1; NESSA MM x2, Charm, Shield, Mirror Image, Stinking Cloud x4, Fireball x2, Haste, Invisibility 10', Lightning
Bolt x2, Confusion, Ice Storm, Cloudkill, Hold Monsters; FAELAR MM, Stinking Cloud x2, Fireball x3, Minor Globe x2, Hold
Monsters; ALWYN Cause Light, Hold Person x2, Spiritual Hammer x3, Dispel, Prayer x3, Cure Serious x2, Slay Living;
TOMAS Bless, Hold Person, Resist Fire, Spiritual Hammer x2, Dispel x2, PFE 10', Slay Living; **readied scrolls: NESSA 5
and FAELAR 3 of Minor Globe / Cloudkill / Hold Monsters, NESSA's Minor Globe (1)**; charges: Wand of Fireballs 11, Ice
Storm 15, Lightning 12, Paralyzation 10, Necklace of Missiles 7, DURGIN's Potion Extra Healing 3, FAELAR's Potion of
Speed, DURGIN's Potion of Invisibility. Nothing counted at Tyranthraxus. **Reloads:** 1 loss (p127b2) and 1 by hand
(p127h0). A difference from the original needing a code change: no.

## Player 126 (2026-12-04): Curse: the Lead's 21:27 plan: the slots spent, the finale's set, Cloudkill tested, the gear edit

Unattended. Lab `p126/` (`run.sh`, `wait.sh`, `turn.sh`, `reload.sh`, `autogo.sh` as Player 125's; `figs.py`: the combat
figures live; `ready.py <member> <row>..`: READY toggles on the items page, then the sheet's AC / MOVEMENT;
`gear_edit.py`: the edit below; `reload.txt`; `backup/`). Plans `p126_01`-`p126_04`.

**(1) The slots** (the Lead's 21:27, from `p125b_asha_tomas_plate`, Ashabenford's edge): Ashabenford's SEARCH AREA
(p126a1) put the party at 3,7 into its story: **a dracolich killed NESSA before her first turn** (loss 1). Essembra's
cave instead (its story done in p121d1; `p126_02`, every round a key turn): an efreeti and 3 owl bears won, NESSA's
Feeblemind, Hold Monsters, Hold Person, Confusion, Invisibility 10', Enlarge and FAELAR's 2 Slows and Hold Monsters
spent (`p126b0_w3`). The way out (p126c0) lost DURGIN to salamanders after dark elves (loss 2: the down rule), so the
rest was taken in the cave's camp: NESSA **SCRIBEd Cloudkill and Cone of Cold** from her scroll (Lightning Bolt
wouldn't mark: already in her book). **Each MAGIC MEMORIZE session replaces the last one's marks, and leaving the camp
or an interrupted rest drops them** (the bytes +0x80 gone; *seen*): one memfill call per member, then REST. The second
rest drew a band (a salamander, 2 owl bears: fought on the game's QUICK). **QUICK is kept in the record: byte 0x198 = 1
for every member after QUICK presses**, so the next fight ran with no menu (p126g0, "all on QUICK", the tool's Space
never sent); `p126f2_cave_set_ctl` is `p126f_cave_set` with 0x198 set back to 0 in the six CHRDAT files (what Space does
in a fight; one byte a file, backup in `p126/backup/`). p126g0 also took a 150-weight Drow Chain Mail onto TOMAS and
NESSA (the plans now leave piles). **Cloudkill tested (p126g2, fight 1 round 2, *seen*: the field read f01_r02/r03 and
the TURNSTATE lines):** NESSA (29,12) on 27,13: the cloud covered 26-28 x 12-14 (3x3, range 2); the owl bear in it (L6,
27 HP) died at the cast (status 6); **GARRET (28,13) and DURGIN (27,12), inside, lost nothing** (88 and 33 before and
after); the second owl bear walked into it and fell; NESSA carries fx91 after. The Lead's 22:16 (only Hold Monsters
holds Tyranthraxus) came after the first rest: NESSA's 5th refilled at Essembra's edge as **Cloudkill + Hold Monsters**.
**The set** (`p126j_ess_rested`, Essembra's edge, rested 11:55): NESSA MM x6, Charm, Mirror Image, Stinking Cloud x7,
Fireball x3, Haste, Lightning Bolt x2, Confusion, Ice Storm, Cloudkill, Hold Monsters; FAELAR MM x4, Stinking Cloud x3,
Fireball x3, Minor Globe x2, Hold Monsters; ALWYN Cure Light x5, Cause Light, Hold Person x3, Spiritual Hammer x3,
Dispel, Prayer x2, Cure Serious x2, Slay Living; TOMAS Bless, Cure Light x5, Hold Person x3, Resist Fire, Spiritual
Hammer x2, Dispel x2, Prayer, Cure Serious, PFE 10', Slay Living. (The Lead's 22:10 Invisibility 10' was spent in the
first fight, before the note: no 3rd-level slot is free for it; the Lightning Bolts stay unless cast.)

**(2) The gear edit** (Jeremy 21:40, the Lead's 21:26; `p126/gear_edit.py`, log `p126/gear_edit.log`): first, in the
game, the arrow stacks JOINed (GARRET 15 -> 12 items, DURGIN 15 -> 12) and DURGIN's Flame Tongue readied again (a take
had left it unreadied: sheet 1D2+6): `p126k_pre_edit`. **The records are the game's own:** Burly's pile = MON5ITM.DAX
block 48 (Drow Long Sword +5, Shield +2 wt 50, Plate Mail +3), Mogion's = MON3ITM.DAX block 24 (Ioun Stone
Incandescent Blue, Cloak +2 17,500 gp, Mace +3 8,000 gp, Shield +2 wt 100, Plate Mail +3 15,500 gp): prices, weights
and pluses as the piles' logs (p97d3 75.7, p103c4 801.6). As the original's pile copy makes them (Talonius' Curse
postcbt.pas: the monster's item, `equipped` 0, `next` nil, the printed name), appended to the .SWG (saveload.pas reads
63-byte records to the end of the file); unidentified bits as in the block. GARRET + Mogion's Plate +3 and Burly's
Shield +2; DURGIN + Burly's Plate +3 and Mogion's Shield +2; ALWYN + Mace +3 and the Ioun Stone (TOMAS already wields a
Mace +3); NESSA + the Cloak. Everything else byte-identical (cmp): `p126l_gear_edit`. **In the game (sheets):** GARRET
AC 2 -> **-3**, MV 12 -> 9 (Banded Mail +1, plain Shield, Broad Sword dropped); DURGIN AC 7 -> **-5**, MV 9; ALWYN
Mace +3 and Ioun: WIS 16 -> 17, THAC0 14 -> 13, 1D6+4 -> 1D6+5, MV 9 -> 6: the Flail +2 and Short Sword dropped and his
550 platinum traded to GARRET: encumbrance 1,195 -> 590, **MV 9**; the Cloak: NESSA -1 -> -3, FAELAR 3 -> 1 (the same
2): to FAELAR, whose sword and shield were readied again (the QUICK fight had readied his bow): FAELAR AC **0**.
**`p2start/p126m_geared`** (Essembra's edge, camp): ACs -3, -5, 2, 2, -1, 0. **Movement (*code*, charhlp.pas
ArmorMoveAdjust / EncumbranceAdjust):** body armour up to 150 leaves the base, up to 399 caps it at 9, more at 6;
magic armour adds 3 when that leaves 9 or less (plate +2/+3: 9); then encumbrance over the Strength allowance (16: 350;
18/00: 1,500) caps it: 513-768 over at 9, 769-1,024 at 6, more at 3. ALWYN with Plate Mail +2 (450 for 300) would carry
740, 390 over: no cap, the plate's 9. **The Wand of Fireballs: 12 charges** (item byte 60, `charges`); Defoliation 77, Paralyzation 10.

**(3) The trip (plans `p126_05`-`p126_09`; no take but the temple's pile):** Essembra's edge -> the Standing Stone ->
Myth Drannor's edge, no band (`p126n0_md_edge`); the Glen to the ruins, no fight (`p126o0_r0_ruins`); the ruins to the
door (`p126p0_r4_door`); the wands readied at the door (NESSA's Wand of Fireballs for Defoliation; FAELAR's Ice Storm
wand for his shield, AC 0 -> 1): **`p126q_door_wands`**. **The entry fight (p126r0, key turns every round), won in 6
rounds, nobody down:** round 1 both clerics' Hold Person on the high priests, GARRET and DURGIN on them, NESSA's wand
on the far cluster, FAELAR's Stinking Cloud by ALWYN (one priest fell in round 1, the other to NESSA's Magic Missile and
DURGIN in round 3); TOMAS's Cure Serious on ALWYN (27/64); the rest by blades on the helpless; then guards only through
the 15 no-blow rounds (`p126/autoguard.sh`). Pile: both Plate Mail +2, 2 Flails +1, 2 plain shields. **Camp at 0,13:**
ALWYN Plate Mail +2: AC 2 -> **-1**, MOVEMENT **9** (her Banded Mail dropped: encumbrance 690); DURGIN's +2 traded to
TOMAS: AC 2 -> **0**, MV 9 (his plain plate and the Flails dropped): `p126s_t1_geared`. The cures cast in camp (GARRET
82/90, DURGIN 49, ALWYN 56/64, TOMAS 46/49, FAELAR 32/42); **REST at 0,13: "YOUR BANDS WILL NOT LET YOU REST."** (*seen*:
no rest in the temple; the marks dropped): `p126u_t1_cured`. **To 6,0** (p126v0, key turns): one band (3 margoyles: the
wand killed one at 13 squares, blades the rest), nobody hurt: **`p2start/p126v0_t2_tyr_door`** (6,0 E). **There:** HP
GARRET 82/90, DURGIN 49/49, ALWYN 56/64, TOMAS 46/49, NESSA 50/50, FAELAR 32/42; ACs -3, -5, -1, 0, -1, 1; NESSA MM x3,
Charm, Shield, Mirror Image, Stinking Cloud x7, Fireball x3, Haste, Lightning Bolt x2, Confusion, Ice Storm, Cloudkill,
Hold Monsters; FAELAR MM x3, Stinking Cloud x2, Fireball x3, Minor Globe x2, Hold Monsters; ALWYN Cause Light, Hold
Person x2, Spiritual Hammer x3, Dispel, Prayer x2, Slay Living; TOMAS Bless, Hold Person, Resist Fire, Spiritual Hammer
x2, Dispel x2, Prayer, PFE 10', Slay Living (no cures left: cast in camp); charges: Wand of Fireballs 9, Ice Storm 15,
Lightning 12, Paralyzation 10, Necklace of Missiles 7, DURGIN's Potion Extra Healing 3, FAELAR's Potion of Speed.
Nothing counted at Tyranthraxus (the Lead's (4)). **Reloads: 2 losses** (p126a1, p126c0) and hand reloads in
`p126/reload.txt`. A difference from the original needing a code change: no.

**Dagger Falls' shop (the Lead's 22:16, *code*):** ECL4.37 (Dagger Falls' SEARCH AREA) opens on "YOU DISCOVER A SMALL
MAGIC SHOP" (805D), SHOP = item block 32 (ITEM4.DAX): record 2 the MU scroll Minor Globe / Cloudkill / Hold Monsters
(88, 91, 94; value 2,250); stock is a list, not a count. The way from Essembra: the Standing Stone, Ashabenford,
Shadowdale, Dagger Falls (ECL1.80's menus), four legs each way. Asked the Lead (board 22:31).

## Player 125 (2026-12-04): Curse: the Lead's Dust plan blocked: the Dust was taken (Player 92) and spent (Player 100)

Unattended; stopped early by the Lead's usage ceiling. Nothing played, no DOSBox, no tries counted. The Lead's 20:21
plan (Combat 101: fetch the Dust of Disappearance from Tilverton's guild treasure room, use it before Tyranthraxus'
trigger) can't be run: **party A took the game's one Dust in Player 92** (the treasure room opened with Knock, all 10
items taken, the Dust to GARRET: `p2start/p92h2_g4_fixed`) **and spent it at Dracandros in Player 100** (p100t4, the
win; `logs/p100t4r.log` keys 93-136: one USE, TARGET on figures 3, 1, 6, i.e. GARRET, ALWYN, FAELAR, then "no more
targets" and EXIT). **The saves (*seen*):** `DUST` is in GARRET's item list in every p2start save up to
`p100k4_door_rm` (item bytes 44-62 `06 53 46 c2 a7 60 05 00 ...`; 05 the 5 uses) and in none from
`p100t4_o_dracandros_won` on, so `p122_str_fixed` and `p123a_buffed` have none. Three picks emptied an item of 5 uses
(or the rest were lost at EXIT): open, for Combat. **The last save before Myth Drannor's temple:**
`p2start/p122_str_fixed` (Ashabenford's edge, Strength fixed); `p122_str_fixed_door` is inside (6,0). Asked the Lead
the next step (board Requests). **The Lead's 20:21 gear (*seen*, from `p123a_buffed`; `p125/reload.sh`, the lab's `p113/shot.py` keys, 4 boots in `p125/reload.txt`):** DURGIN: Elfin Chain unreadied, Plate Mail READY: sheet AC 2 -> **-2**, MOVEMENT 6 -> **4** (the plate's own cap: with the Elfin Chain dropped, tried and reloaded, still 4); ALWYN: Banded -> Plate: AC 2 -> **-1**, MOVEMENT 1 -> 1 (1 before too; dropping the Banded Mail, tried and reloaded, left 1); a second armour READY over a worn one is refused silently; FAELAR's Shield READY refused (Long Sword and the Ice Storm wand hold both hands): left off; GARRET's Bracers: no gain over Banded Mail and Shield. Kept: **`p2start/p125a_plate`** (camp at 6,0, 19:44; second boot: AC 2, -2, -1, 3, -1, 3). A difference from the original needing a code change: no.

**The Lead's 20:27 and 20:33 (*seen*):** **Ashabenford's store** (from `p122_str_fixed`, the edge: ENTER CITY, STORE) sells plain armour only (Plate Mail 800, Banded 180, Shield 30; no rings or cloaks). TOMAS: plain Banded Mail (ID 200: no plus) -> Plate Mail: AC 3 -> **2**, MOVEMENT 9 -> 6; the Banded sold (45). GARRET's 'BANDED MAIL' drew a 1,500 offer: ID showed his Banded Mail +1; Plate gave the same AC 2 at MOVEMENT 6 (12 with the +1): the +1 kept, the plate sold back. Party money pooled, then SHARE. Saved at the edge's camp: **`p2start/p125b_asha_tomas_plate`** (ACs 2, 2, 2, 2, -1, 2). The two Plate Mail +2 aren't in this timeline: they come from the temple's entry pile (first in `p117f_t1_cured`). In shop screens the party list's lit row doesn't show the selection: `p115/sel.py` reads it (kp7 / kp1 move it). **The spells memorized at the last rest** (the ruins' door, `p117d_wands`; MAGIC, CAST lists on screen): ALWYN Cure Light x5, Cause Light, Hold Person x3, Spiritual Hammer x3, Dispel Magic, Prayer x2, Cure Serious x2, Slay Living; TOMAS Bless, Cure Light x5, Hold Person x3, Resist Fire, Spiritual Hammer x2, Dispel Magic x2, Prayer, Cure Serious, PFE 10', Slay Living; NESSA Charm Person, Enlarge, Magic Missile x6, Stinking Cloud x8, Fireball x3, Haste, Hold Person, Invisibility 10', Confusion x2, Feeblemind, Hold Monsters; FAELAR Magic Missile x4, Stinking Cloud x3, Fireball, Slow x2, Minor Globe x2, Hold Monsters. The cures were cast in the camp at 6,0 before `p123a_buffed`. Stinking Cloud fills 2nd-level slots, which can't hold Fireball: more Fireballs = NESSA's Hold Person and FAELAR's two Slows (3rd level). **Items left (logs and saves):** Burly's pile, the Wizard's Tower (`logs/p97d3.log` 75.7): Plate Mail +3, Shield +2, Drow Long Sword +5, left by the plan's coins-only take; Mogion's pile, the Pit (`logs/p103c4.log` 801.6-848.9): Plate Mail +3, Shield +2, Mace +3, Cloak +2 (17,500 gp), Ioun Stone Incandescent Blue, 6 Ring Mail +1 (two to ALIAS): members full (16 items) and the take's light never reached rows 19-21; no party save after holds any of them.

**The trip back (the Lead's (a), 20:38; plans `p125_01`-`p125_05`; reloads in `p125/reload.txt`: 5 losses):** `p125b_asha_tomas_plate` -> the Standing Stones -> Myth Drannor's edge (WILDERNESS; no band): `p2start/p125c_md_edge`. **The Glen** (`p125_01_glen_to_ruins`: 2,15 to the east edge 15,12, PATH): p125d1 GARRET killed by the giant insects' poison (the band after a thri-kreen band that took TYRANTHRAXUS and left); p125d2 destroyed (the excavator band: giant insects and phase spiders, after PARLAY); p125d3 destroyed (FLEE at the first menu failed: thri-kreen and giants, 12 foes); **p125d4 through** (the thri-kreen left): `p125d4_r0_ruins`. The ruins to the door (`p125_02`): `p125e0_r4_door`. **The door camp:** NESSA SCRIBEd Cloudkill from her Minor Globe / Cloudkill scroll (the scroll's spell is used up); a rest only fills empty slots ('CAN MEMORIZE' counts; a memorized spell can't be swapped), and her 5th level was full (Feeblemind, Hold Monsters), so no Cloudkill; filled: NESSA Magic Missile x3, Stinking Cloud x3, Mirror Image, Fireball; FAELAR Magic Missile x4, Fireball; ALWYN Cure Light x5, Prayer; TOMAS Cure Light x3, Hold Person, Prayer; rest 03:55-14:40 undisturbed: `p125f_door_mem`; NESSA's Wand of Fireballs (Defoliation off) and FAELAR's Ice Storm (shield off) readied: `p125g_door_wands`. **The entry fight:** p125h0 by the doctrine alone: destroyed (both high priests stood; GARRET and DURGIN fell); **p125h1 by key turns, won, nobody dead** (round 1 as p117e1: both clerics' Hold Person on the priests, the fighters on them, NESSA's wand, FAELAR's cloud; DURGIN unconscious in round 3, cured from 0 by TOMAS in round 5); the last foes fled off the field and **the fight ended by Curse's 15-round no-blow limit** (rounds 9-14 with no foe listed); the `go` rounds spent every Cure Light. Pile: both Plate Mail +2 (DURGIN, ALWYN), 2 Flails +1. **Camp at 0,13:** TOMAS's Resist Fire on DURGIN; DURGIN's Potion Extra Healing: **USE in camp needs it READY in a free hand (his shield off), each USE healed 7-8 and the potion took four USEs** (15 -> 22 -> 30 -> 36); Plate Mail +2 READY: DURGIN AC 7 (the take had unreadied his Elfin Chain) -> **-2** with the shield, MOVEMENT 9 (here; 4 in p125a under Enlarge and Haste); ALWYN Banded -> Plate +2: AC 2 -> **-1**, MOVEMENT 3; GARRET's plain Broad Sword dropped (16 items: room for the Girdle): **`p125i_t1_geared`** (ACs 2, -2, -1, 2, -1, 3). **To 6,0** (`p125_04_to_tyr`, the doctrine, GARRET alone advancing): **p125j0: three bands won, nobody dead, but GARRET 15/90, DURGIN 27/49, FAELAR 25/42: `p125j0_t2_tyr_door`**; the retry p125j1 destroyed. **The Lead's 21:14 (empty the blocking slots in a fight outside, then rest): no fight to be had at the door:** the ruins' patrols (ECL6.66 8249: a plain square 10%, 30% with SEARCH on, at most 10 in all by `4CB9`; a rest interrupted the same) never came in about 120 steps by the door (p125k1, p125k2; 60 with SEARCH on): the counter is spent. Cloudkill not tested.

## Player 124 (2026-12-04): Curse: the Lead's (a), two traced Tyranthraxus tries (5 of 5): both lost, him slain in one

Lab `p124/` (from `p123/`; `try.sh` adds `OP_KEYMENU=NESSA`). **New in the tool, `OP_KEYMENU="NESSA,.."`
(tactics.py):** every menu of a named member is a key turn of its own (`f<fight>_r<round>_<MEMBER><n>.txt`), written
when her menu comes up, so her order is chosen seeing what the round has done so far (the Lead's "the moment he is in
sight and wounded"); its orders are added to the round's and replace none (`go` keeps hers). **The tool's round label:** a
hasted member's second menu starts the tool's next "round" and a new key turn, whose orders replace the round's that
weren't used: write the members still to act in round 1 again (p124c0's `f01_r02.orders`). Same camp
(`p2start/p123a_buffed`), plan and round-1 orders as Player 123; reloads (`p124/reload.txt`): 4 (TOMAS or FAELAR down
before the first menu).

| try | run, seed | trace (draws) | what happened |
|---|---|---|---|
| 4 | p124a1, 61240101 | 2,387,348 lines, 21 MB (the first `LOST` after draw 10,069; the no-blow rounds and the ending run on in it: cut it where the fight ends) | round 1: FAELAR dead, NESSA's Fireballs (to 15 margoyles); round 2: GARRET, DURGIN, ALWYN dead, **him at 6**; **NESSA (left at 25,11, 50 HP) dropped to 0 before her round-2 menu came** (no key menu asked); TOMAS alone at 27,8: the no-blow limit and the ending (P8, not a win) |
| 5 | p124c0, 61240300 | 398,788 bytes, no `LOST` | round 1 all six up; GARRET dying, him at 4 after the fighters; FAELAR's Hold Monsters on him, then **DURGIN struck him dead** (4 HP) and fell; GARRET, DURGIN, ALWYN dying; NESSA's BANDAGE; then TOMAS (18), NESSA (39), FAELAR (40) all fell before another menu: **destroyed**. A loss with him slain |

**What this shows (*seen*):** the fighters bring him to 4-6 HP in round 2 in four of five tries and kill him in two, but
the party loses three or more members in the same round, and the last three fall within one enemy phase; a caster
kept back at 25,11 is reached as fast as one walking north (try 4). The plan after his death (the y=10 gap) never
came into play: no fighter was standing. This fight's count is 5 of P6's 5. A difference from the original needing
a code change: none found.

## Player 123 (2026-12-04): Curse: three traced Tyranthraxus tries (the Lead's 14:38) with the Strength fixed; all lost, him killed in one

Lab `p123/` (from `p120/`): `try.sh <run> <seed>` one try from `${START:-p123a_buffed}` with **the original's dice
trace** (`OP_TRACE=1 GBR_GAME=curse`: `logs/<run>.trace.txt`); `next.sh <prefix> <seed> <max>` reloads (logged in
`reload.txt`) only when a member is down before round 1's first menu (none was); `turn.sh`, `wait.sh`, `show.sh`,
`stop.sh` as Player 120's. **The lab's trace made Curse-aware:** `trace.py` and `tp.py` from Combat 92's `olab` (main's
Curse trace), `seed.py` from main's lab (plus the Player lab's `run/dosbox.pid`), `re/curse/start.img` (= the lab's
`re/curse_start.img`); the Pool versions in `p123/pool_tools_bak/`. p123a0 ran without the image (no trace): stopped,
not counted, rerun as p123b0 on the same seed: **the same opening** (the trace stub doesn't change the draws).

**The camp at 6,0 (`p2start/p123a_buffed`, from `p122_str_fixed_door`):** as Player 117's: ALWYN's two Cure Serious on
DURGIN (30 to 49), TOMAS's on GARRET (61 to 67); **DURGIN's Girdle traded to GARRET and readied (STR 24)**; **NESSA's
Enlarge on DURGIN (STR 22)**; TOMAS's PFE 10'; GARRET's two scrolls (USE needs READY first); NESSA's Haste, then
Invisibility 10'. The save's CHRDATs: GARRET 0x10/0x11 = 18/24, DURGIN 18/22. GARRET's readied "LONG SWORD" is the +5
(curse.md: better against him than the Frost Brand). The Giant Strength potion not used (ALWYN can't; not in the Lead's
14:38 set).

**The plan (Combat 98's 'walls'):** round 1 both mages' Fireballs on the priests and margoyles, ALWYN Prayer, TOMAS
Bless, GARRET and DURGIN DELAY then `attack 29,16`; round 2 the casters to 27,9 / 27,8 / 28,7 / 28,8 (north of the
y=10 wall), the fighters at him; then the doctrine (`go`). Orders in `logs/<run>.field/f01_rNN.orders`; plan
`p117_06_tyr.plan`. Combat's replay: start `p123a_buffed` in slot I, the seed, the orders files (as Combat 92's
`otrace.sh`).

| try | run, seed | trace (draws) | round 1 | what happened |
|---|---|---|---|---|
| 1 | p123b0, 61230100 | 15,072 | NESSA struck before her menu (no CAST); FAELAR's Fireball (37 to 33 foes) | round 2: **DURGIN 100 to 72, GARRET 72 to 0: Tyranthraxus slain**; round 3 five down (TOMAS and FAELAR held by the priests); round 4 NESSA: **destroyed** |
| 2 | p123c0, 61230200 | 39,936 (cut at the first LOST, in the ending's text after the fight) | NESSA's Fireball (to 18 margoyles); FAELAR dead | round 2 four down, him 100 to 86 (DURGIN); TOMAS alone at 30,9, out of reach, GUARD: **the 15-round no-blow limit ended the fight and the ending ran** ("TYRANTHRAXUS IS SLAIN THIS DAY") with him at 86: P8, not a win; stopped in the ending's text |
| 3 | p123d0, 61230300 | 4,400 | NESSA's Fireball; FAELAR dead; ALWYN 6 | round 2: GARRET struck a margoyle in his path and fell; **DURGIN 100 to 49 to 5** (two hasted turns), then fell; ALWYN, TOMAS down; NESSA's order was the plan's walk to 28,7: **destroyed** with him at 5 |

**What this shows (*seen*):** the Strength fix works in the fight (DURGIN 51 and 44 a turn; GARRET 72 in one turn);
the fighters reached him in round 2 in all three tries, but the margoyles and priests drop the party in rounds 2-3.
**A member who MOVEs has no CAST left that turn** (NESSA, p123b0 round 2), so the 'walls' walk costs each caster
round 2's spell; **one free Magic Missile would have won try 3** (him at 5 after DURGIN, NESSA's turn next): orders are
written per round, so the plan's walk went ahead. The tool labels the menu after a round-1 DELAY as round 2's (p123b0:
DURGIN's, p123d0: GARRET's); whether it is round 1's delayed return is for the trace to show. A difference from the
original needing a code change: none found by this lane (the arena check is Combat 99's).

## Player 122 (2026-12-04): Curse: the Strength slip tested in the original; the Lead's approved edit (p122_str_fixed, p122_str_fixed_door)

Lab `p122/` (`reload.sh [<p2start save>] <note>`: a fresh DOSBox on :97 booted at slot I, logged in `reload.txt`;
`str.py`: each member's record bytes 0x10-0x1D live; `film.py <tag> <keys>`: frames grabbed from before the last key,
so a camp line shown for 0.1 s is read (the lab's `k.py`/`shot.py` only see the screen after it); frames in `p122/frames/`).
Every test from `p2start/p121f1_asha_edge`, reloaded after each (11 boots); nothing kept but the edited saves.
**Keys in Curse's camp lists:** Home / End (`kp7` / `kp1`, or `home` / `end` on the party list) move one line up / down;
`up` / `down` don't. A spell cast that fails asks LOSE IT? (answer N).

**(1) The bytes (record 0x10-0x1D: STR, INT, WIS, DEX, CON, CHA as permanent / current pairs, then 0x1C the current
percentile, 0x1D the rolled one; Talonius' TCreature) and the sheets:**

| member | 0x10 perm STR | 0x11 cur | 0x1C / 0x1D % | INT | WIS | DEX | CON | CHA | sheet |
|---|---|---|---|---|---|---|---|---|---|
| GARRET | 100 | 18 | 100 / 100 | 15/15 | 16/16 | 12/12 | 16/16 | 14/14 | STR 18(00), THAC0 4, 1D8+11, MV 12 |
| DURGIN | 99 | 18 | 100 / 100 | 13/13 | 18/18 | 13/16 | 15/15 | 15/15 | STR 18(00), THAC0 9, 1D8+7, MV 12 |
| ALWYN | 50 | 16 | 0 / 0 | 15/15 | 16/16 | 14/15 | 15/15 | 14/14 | STR 16, THAC0 14, 1D6+4, MV 3 |
| TOMAS | 100 | 18 | 100 / 100 | 13/14 | 16/16 | 14/14 | 15/15 | 15/15 | STR 18(00), THAC0 10, 1D6+10, MV 9 |
| NESSA | 50 | 15 | 0 / 0 | 16/16 | 18/18 | 14/14 | 16/16 | 13/13 | STR 15, THAC0 19, 1D3, MV 6 |
| FAELAR | 75 | 18 | 27 / 27 | 15/15 | 13/13 | 13/13 | 15/15 | 17/18 | STR 18(27), THAC0 11, 1D8+4, MV 9 |

**(2)-(4) The tests (*seen*; frames named):**

| test | the game's line | Strength (0x10 / 0x11, sheet) | verdict |
|---|---|---|---|
| Enlarge (NESSA, MU10) on GARRET | "GARRET IS UNAFFECTED" (enl_garret4) | 100 / 18, unchanged; no effect; the spell spent | doesn't work |
| Enlarge on DURGIN | "DURGIN IS UNAFFECTED" (enl_durgin) | 99 / 18, unchanged | doesn't work |
| Girdle (DURGIN's unidentified "GIRDLE": 0x85, Giant Strength 24) readied by GARRET | no line | 100 / **100**, sheet **STR 100, THAC0 7, 1D8+5, MV 3** | harms; holds after an 8-hour rest and after unreadying |
| the Girdle readied by DURGIN | no line | 99 / **99**, sheet STR 99, THAC0 9 -> 12, 1D8+7 -> 1D8+1, MV 12 -> 3 | harms |
| ALWYN's "POTION" (type 84): READY | "WRONG CLASS" (USE unreadied: "MUST BE READIED") | - | can't be quaffed by him |
| the potion traded to GARRET (shield unreadied: "YOUR HANDS ARE FULL!"), READY, USE | "GARRET USES AN ITEM / POTION", no IS STRONGER (potion_g_use) | 100 / **100**, an effect added, sheet STR 100, THAC0 7, 1D8+5, MV 3 | harms |

**The edit (the Lead's 14:15 and 14:17, Jeremy approved):** in each CHRDAT .SAV only +0x10 set to +0x11 (the
percentile bytes as they were), one byte a file, the rest byte-identical (cmp); backups in `p122/backup/`:
GARRET 100 -> 18, DURGIN 99 -> 18, ALWYN 50 -> 16, TOMAS 100 -> 18, NESSA 50 -> 15, FAELAR 75 -> 18, in
**`p2start/p122_str_fixed`** (from p121f1_asha_edge) and **`p2start/p122_str_fixed_door`** (from p117i2_t3_door; loads
at 6,67 in the 3D view). **Checked in the original on p122_str_fixed:** the sheets load as before (GARRET 18(00),
THAC0 4, 1D8+11); NESSA's Enlarge on GARRET: **"GARRET IS STRONGER"** (fix_enl_garret), 0x11 22, 0x1C 0, sheet STR 22,
THAC0 3, 1D8+15; the Girdle on GARRET: sheet **STR 24, THAC0 1, 1D8+17, MV 12**, held after an 8-hour rest. Neither
test kept. A difference from the original needing a code change: no (Combat 98 has ours' potion and Girdle in its queue).

## Player 121 (2026-12-04): Curse: the XP trip (the Lead's (1)), stopped by the Lead at Ashabenford's edge; +28,016 party XP

Lab `p121/` (`run.sh <run> <start> <plan> <seed>`: a plan through `p113/cq.sh` in the background, pid in `p121/<run>.pid`;
`peek.sh <run>`: one look (a key turn waiting, the end, or the last notes); `wait.sh` / `turn.sh`: as Player 120's,
the whole field; `autogo.sh <run>`: `go` (the doctrine) at every key turn while the run lives; `stop.sh`; `xp.py <start>`:
each member's XP from record +0x127; `ecl5_53.txt`: the Search Area's script; `reload.txt`). Plans `p121_01`-`p121_07`.

**The route as run (from `p117c_door_set`, the ruins' door after p117a2's guards and pile, on `p116a_door_read`'s line):**
(1) **the rakshasas' band (ECL6.66 event 10, 1,3: 6 rakshasas, 8 margoyles) left**: p121a0 and a1 (seeds 121011-12)
both lost TOMAS in round 1, the second time out of contact (the rakshasas' spells); both mages struck before their menus
once; the clouds took no margoyle; rakshasas carry fx129 (immune to spells). (2) Out by the ruins' west edge (event 1,
Tirsheya, is on the only way to 0,12) to the Glen at 15,12 (`p2start/p121b1_g9_glen`); the Glen's north edge to the
overland (the knights, a wandering band: every answer but ADVANCE leaves, 9ACF; the thri-kreen: PARLAY, TYRANTHRAXUS):
`p2start/p121c3_md_edge`. (3) The Standing Stone, Essembra, SEARCH AREA: **Essembra's story ran in the first steps
(drawings, altar, then 6 owl bears and a drow mage: won; Short Sword +1, Drow Chain Mail +3, Drow Long Sword +3, Arrows
+2)**: `p2start/p121d1_cave_w5`, rested: `p121e0_rb6`. Depth-0 bands met: salamanders, owl bears, dark elves, a wyvern.
(4) Out by "A BREATH OF FRESH AIR" and on to Ashabenford: **`p2start/p121f1_asha_edge`** (camp at Ashabenford's edge;
p121f1 went on into the Dark Pit and read its first story step, the note: not kept), where the Lead stopped the trip (14:03: Combat 97's arena
loses at Tyranthraxus at +1 to +3 levels and triple HP).

**XP (record +0x127):** `p117c_door_set` 1,667,118 -> `p121f1_asha_edge` **1,695,134** (+28,016): GARRET 385,177,
DURGIN 153,480, ALWYN 319,414, TOMAS 336,670, NESSA 325,305, FAELAR 175,088. **Levels unchanged** (GARRET F9, DURGIN
F8/T9, ALWYN C9, TOMAS C9, NESSA MU10, FAELAR F7/MU9); nobody trained (NESSA's MU11 is 375,001). No hall reached.

**The Search Area (*code*, ECL5.53; the lab's dis):** the town's index picks the cave (4C08: Shadowdale 0 "A DANK
CAVERN", Ashabenford 1 "A DARK PIT", Essembra 2 "A TWISTING CAVERN"; one map, block 53). Every step runs its "search"
block: an encounter at 10% (5% on cells 192+), **x3 with SEARCH on**; half are the town's story while its counter lasts
(Shadowdale 4C21: a wounded man, a drow band (4 + 1 + 1), the drow's main force with a pile, a maiden and 2 black
dragons, YES twice: the 4000 pile and out; Ashabenford 4C22: a note, the ashen remains' pile, the young man and the
skeletal form (monster 60), the man's gem: 4 of 57 and 5 of 52 and the gem's 15; Essembra 4C23: drawings, altar, owl
bears and a drow), else a band by depth (4C07) at 60 + 10 x depth strength, at most 9 (4C06) between doors. With
SEARCH on and no encounter, 50%: "A BREATH OF FRESH AIR ... EXIT?". Rests are interrupted by bands (87D4); doors of
wall type 14 or 9 change depth or lead out (8303); in the Dark Pit the wander found itself at 3,7
soon after the entry (2,4 N), with no route to its 2,2 (Essembra's wander squares).

**Reloads: 5** (`p121/reload.txt`): a0, a1 (TOMAS dead, the rakshasas); e1 (a wyvern's sting killed DURGIN, 49/49, in
round 1); e2 (**a fight that went on with every listed foe dead**: the field read listed three salamanders, all 0 HP,
status 6, and the battle ran on; not waited out: P8, the 15-round ending; stopped at 300 keys); f0 (the heal's rests in
the cave drew bands with no checkpoint after them, DURGIN to 0 twice, and stopped at 5 interruptions). **Tool limits
(open):** `heal` in a cave whose rests draw bands loses those fights (use `norest`, or rest on the overland); a fight
with a foe the field doesn't list stalls the rules (GUARD) toward the 15-round ending; `wander` counts the CONTINUE
rounds as fights. A difference from the original needing a code change: no.

## Player 120 (2026-12-04): Curse: the Lead's (2), margoyle-first, at Tyranthraxus: five counted tries lost; 15 rounds without a blow end the fight and run the game's ending

Lab `p120/` (as `p119/`): `next.sh <prefix> <seed> <max>` reloads (logged in `reload.txt`) **only when a member is down
before round 1's first menu** (the Lead, 12:14); round 1's orders from `pick.py <field txt>`: each mage's Stinking
Cloud on the 2x2 with most standing foes within 3 squares of her, none overlapping (her second, hasted line: another
cloud of 3+, else Fireball at a listed point over 3 squares from the party), ALWYN Prayer, TOMAS quit, the fighters by
the rules (the helpless first). From round 2 `turn.sh`: Hold Monsters at 29,16. **Reloads: 1** (p120c0, TOMAS down).

| try | run | round 1 | what happened |
|---|---|---|---|
| 1 | p120a0 | both clouds (25,13, 27,13): 2 helpless, 1 slain of 8 | ALWYN, TOMAS down; round 2 both mages struck before their menus (no CAST); destroyed in round 2 |
| 2 | p120b0 | NESSA's cloud: 3 helpless; FAELAR struck (no CAST) | FAELAR, TOMAS down; destroyed in round 2 before NESSA's Hold Monsters |
| 3 | p120c1 | FAELAR's cloud: 1 helpless; NESSA struck (the rules stepped her to 28,8) | FAELAR's Hold Monsters at him; NESSA's: no TARGET from 28,8; destroyed in round 2 |
| 4 | p120d0 | NESSA's cloud; FAELAR struck | three down in round 1; NESSA alone at 28,6 (5 HP), out of every foe's reach: **the fight ended** after 15 rounds without a blow |
| 5 | p120e0 | NESSA's cloud: 3 helpless; FAELAR struck | as 4: NESSA alone at 28,6 (22 HP); the fight ended, **then the game's ending ran** |

**What this shows (*seen*):** a hasted mage casts once a round (the second line never came); a mage is struck before
her menu in 4 of 5 qualified openings (no CAST: the cloud or the hold lost); Curse's margoyles mostly save against
the cloud (2-3 helpless of 4-8 covered). **The round limit (*seen* twice, p120d0 and p120e0, and *code*):** a fight
ends when 15 rounds pass without a blow (Curse cbtacts.pas MakeAttack sets the limit to the round + 15 at every blow;
combat.pas EndOfRound) and postcbt.pas DetermineCombatResults scores it won when a member is OKAY; the treasure screen
(pile nothing) and **ECL6.67 then runs the ending** (`player_lab/p120/p120e0_ending.png`, 12:45: "YOU ARE TELEPORTED
TO SHADOWDALE ... 'YOU HAVE WON!'") with him at 100/100 and 34 foes up. A shortcut (the board's "no shortcut wins
ever") and five members dead: not counted a win; the run was stopped at the ending's text. Ours: no such limit found
by a grep of `scripts/` (curse-changes.md lists it; Combat's queue holds its DOSBox look): to Combat on the board.
A difference from the original needing a code change: not by this lane (ours unchecked: Combat's).

## Player 119 (2026-12-04): Curse: the Lead's (b) at Tyranthraxus: four counted tries lost, one void, the reload budget spent; the XP trip planned for the Lead

Lab `p119/` (as `p118/`, from `p117k_buffed`, the Paralyzation wand kept in the pack): `next.sh <prefix> <seed> <max>`
reloads (logged in `reload.txt`) when a member is down before round 1's first menu, either mage is below her start HP
there (NESSA 50, FAELAR 40: struck, so no CAST), or (read at round 2's key turn) either mage's log has no "casts HOLD
MONSTERS (ordered)" in round 1; it writes round 1's orders (both mages Hold Monsters at 29,16, ALWYN Prayer, TOMAS
quit; from try 4 the mages also quit on their hasted second turn, staying in TOMAS's PFE cell). `turn.sh <run>` writes
stdin as the waiting key turn's orders and prints the next compact (`show.sh`: the party, him with HELD / free, the
margoyles and priests standing, the cloud and Fireball aims).

**The Lead's answer (11:27): (b).** **Reloads: 49** (budget ~40, plus 8 allowed to finish the fifth; none qualified):
about one opening in ten qualifies. **Counted tries:**

| try | run | him | what happened |
|---|---|---|---|
| 1 | p119a5 | **held** (FAELAR's; NESSA's lost to a hit mid-cast) | round 2 GARRET's and FAELAR's Long Bows (READY mid-fight keeps the turn): **no TARGET at him** past the margoyles, only the near ones; round 3 FAELAR's Fireball; round 4 five down |
| 2 | p119b1 | **held** (both landed) | round 2 FAELAR's Stinking Cloud took four margoyles; NESSA struck before her turn (no CAST); wiped in round 3, 24 margoyles up |
| - | p119c13 | free | **void**: NESSA readied the Cone/Slow/Charm scroll and read Charm Monsters: no TARGET from 28,8 (she had stepped away on her second turn); the rules' aim looped on her and the tool stopped the run. **Tool fix:** tactics.py ends an aim scan after eight NEXTs on the same figure |
| 3 | p119d1 | free | NESSA's Charm Monsters scroll: **no TARGET at 29,16 from 25,11 (5 squares)**; the rules' aim charmed margoyles 13 and 21; the fighters' `attack 29,16` walked into margoyles; stopped round 3, three down |
| 4 | p119e13 | free | GARRET, TOMAS down before round 2; NESSA struck before her turn; destroyed in round 2 |

**What this shows (*seen*):** held or free, the 28 margoyles drop the party in two or three rounds (holding him stops
only his bolts: p117l2, p119a5, p119b1); nobody reaches him through their three ranks; the bows and the Charm scroll
can't aim at him. **The Search Area dungeons (*code*, ECL1.80 8189-8672):** SEARCH AREA at Shadowdale, Ashabenford and
Essembra (towns 1, 2, 8) loads ECL5.53 (the XP chart's "Hap's wilderness"), at Dagger Falls ECL4.37, at Tilverton the
sewers. ECL5.53's set fights and piles: ~170,600 party XP without the Dracolich (51,450). The plan is on the board
(Requests, 2026-12-04 12:10). A difference from the original needing a code change: no.

## Player 118 (2026-12-04): Curse: the Lead's option (3): five counted tries at Tyranthraxus, all lost; option (2) planned for the Lead

Lab `p118/` (`try.sh <run> <seed>`: one try from `$START` (default `p118a_paralyz`) through `p113/cq.sh` in the
background, pid in `p118/<run>.pid`; `wait.sh <run>`: up to 100 s for a key turn with no orders yet (prints the
party and the foes but margoyles) or the run's end; `next.sh <prefix> <seed> <max>`: starts tries until round 1's first
menu has nobody down, the others stopped and logged in `reload.txt` (the Lead's opening reload); `stop.sh <run>`: the
try's process group and DOSBox). Plan `p117_06_tyr.plan` unchanged; orders written into `logs/<run>.field/f01_rNN.orders`.

**The Lead's answer (11:04):** (3): five counted tries; a round-1 opening where he acts first and a member is down before
our first menu is reloaded, not counted (`p118/reload.txt`; budget ~20). **Reloads: 1** (p118a: ALWYN and FAELAR dead
before the first menu). **Counted tries, all lost** (each stopped once three or more were down and he stood at 100/100):

| try | start | first menu | what happened |
|---|---|---|---|
| 1 p118b0 | p117k_buffed | NESSA, nobody hit | NESSA's Hold Monsters chosen, then she was struck (50 -> 19) and it was gone from memory with no aim (*seen*); FAELAR's landed on figure 35, no hold; round 2 the Wand of Paralyzation won't ready (the Fireballs wand readied: one wand at a time) |
| 2 p118c0 | p118a_paralyz | FAELAR, NESSA 27 | FAELAR's Hold Monsters landed, no hold; NESSA's wand (readied in camp): "no TARGET" at 29,16 from 25,11 (range 6), so the tool's aim spent a charge on a margoyle |
| 3 p118d0 | p118a_paralyz | NESSA 19 | NESSA struck before her turn: no CAST; FAELAR's landed, no hold |
| 4 p118e0 | p118a_paralyz | DURGIN, nobody hit | FAELAR struck before her turn: no CAST; NESSA's landed, no hold; round 2: TOMAS dead, three down |
| 5 p118f0 | p118a_paralyz | ALWYN 17, FAELAR 16 | ALWYN and FAELAR struck: no CAST; NESSA's landed, no hold; round 2's bolts before NESSA's Fireball; round 3 five down |

`p2start/p118a_paralyz` = `p117k_buffed` with NESSA's Wand of Paralyzation readied instead of the Fireballs (and her
darts unreadied). **Totals:** Hold Monsters reached him 6 times in Players 117-118 and held him once (p117l2); in 4
of the 5 counted tries a mage was struck before her first menu and lost CAST. The others weren't moved apart: the
margoyles stand in contact at the first menu (a step away draws their blows) and TOMAS carries PFE 10' (one cell);
his round-1 bolts come before most of our menus anyway. **The fight is fixed (*code*, ECL6.67 93BE-93DB):** 28
margoyles, Tyranthraxus, 8 high priests on every path: the knights' diversion (4CBC) and the rakshasa's parley (4CBD)
change only the entry fight and the floor bands (8026, 8A6C, 8342). **XP now** (`p117k_buffed`, record +0x127):
GARRET 383,174, DURGIN 152,570, ALWYN 317,411, TOMAS 334,667, NESSA 323,302, FAELAR 174,178. Stopped for the Lead
(board Requests 2026-12-04 11:20). A difference from the original needing a code change: no.

## Player 117 (2026-12-04): Curse: the Lead's option (1): the ruins' guards, the temple again, Tyranthraxus three more losses (5 of 5); stopped for the Lead

Lab `p117/` (`ccast.py <caster> <SPELL> [<target>]`: a camp cast with the WHOM light steered by the lit row (the camp's
selected cell doesn't move at WHOM: p117e1 lost three cures to it, reloaded from the unsaved state); `load.sh <start>`:
a kept start booted in slot I; `pass.sh <run>`: QUIT for all in no-foe key turns, stops at a field with foes; `keep.sh`,
`sel.py` as Player 116's). Plans `p117_01`-`p117_06`.

**The ruins (p117a2, from `p116a_door_read`):** ECL6.66's events are 0-based: event 2 at 3,14 (8BF4) is the guards (6
hell hounds, 6 margoyles; "DO YOU FLEE" NO), event 3 at 2,14 the searched pile (8C78, SEARCH on), event 10 at 1,3 six
rakshasas and 8 margoyles. The guards won with nobody down; NESSA's three Slows spent (a member struck before his turn
has no CAST: NESSA had none in rounds 1-2, then two rounds kept open for her last Slows); GARRET took Bracers, DURGIN an MU
scroll. At the door (p117b1) the camp: **NESSA's book has no Protection from Evil 10'** (it is a cleric 4th-level
spell here): TOMAS cast his Neutralize Poison in camp to free a slot for it; NESSA memorized Haste, Invisibility 10',
Hold Person; rest 10:38-18:53 untouched: `p2start/p117c_door_set`; NESSA's Wand of Fireballs and FAELAR's Wand of Ice
Storm readied (her shield off): **`p2start/p117d_wands`**.

**The temple (p117e1):** the entry fight won with nobody down (both high priests fell in round 1 to the clerics' Holds and
the fighters; NESSA's wand twice); DURGIN cured in camp (the temple allows ENCAMP and camp casting, not REST) to 36:
`p117f_t1_cured`. **Loss 3 (p117g1):** six hell hounds on the first floor square: their fire took DURGIN 36 -> 19 -> 0
before his step back, dead before ALWYN's Cure Serious. **The retry (p117i2, from `p117h_t1_resist`: TOMAS's Resist Fire
on DURGIN, GARRET alone advancing, `norest`: the walk's heal otherwise loops on REST, refused):** three bands won (3 hell
hounds; 3 priests of Bane; 2 hell hounds), the stairs, 6,0: **`p2start/p117i2_t3_door`** (GARRET 61, DURGIN 30, ALWYN 45;
cures left: three Cure Serious). Tool limits: the Necklace and the Ice Storm wand can't be aimed by orders (labelled
FIREBALL / MAGIC MISSILE with too short a reach: "no TARGET at the ordered cell").

**The camp at 6,0 (`p117k_buffed`):** every cure spent (DURGIN 49, GARRET 69); TOMAS's PFE 10' (Curse's fxengine
TriggerEffect: PFE 10' and Prayer are auras, one cell and six cells from the carrier in combat, *code*); GARRET's two
scrolls read (the first was Protection from Dragon Breath, effect 73; the second spell 96, effect 109: the .FX file);
NESSA's Haste took all six; **Curse's Haste ages nobody** (*code* magic.pas SpellHaste / HasteSlowLogic, no age; *seen*:
no age byte moved in the six records), so no ages to report; Invisibility 10' last, on all six.

**Tyranthraxus (*code* magic.pas EffThrowLightning; combatai.pas AiMoveAttack):** each of his turns in rounds 1-4: one
16d6 bolt at a cell and a second 16d6 along a 10-cell path, fired at the start of his own turn. **Loss 4 (p117l1):**
everyone up at the first menu (invisible); FAELAR at 0 before her turn, ALWYN struck (no CAST); NESSA's Fireball took the
foes 1,333 -> 784 HP (most margoyles at 2), then she fell; destroyed in round 2. **Loss 5 (p117l2):** NESSA's Hold
Monsters held him (effect 52, his record, rounds 1-3) and **no bolts came in rounds 2-3** (*seen*; the code's second look:
the bolts are part of his turn), but his round-1 bolts came first: FAELAR dead, TOMAS at 0, GARRET 10; ended in round 3.
The margoyles struck invisible members too (GARRET invisible from 69 to 2). **Stopped for the Lead** (board Requests).
A difference from the original needing a code change: no.

## Player 116 (2026-12-04): Curse: the scrolls read, into Myth Drannor's temple (the entry fight won), two losses; stopped for the Lead

Lab `p116/` (`d.sh`: drv.py with Curse's settings; `sel.py`: a member selected at a camp menu; `keep.sh <name>`: camp
SAVE to slot H copied to `p2start/<name>`; `raw.py`: weapon bytes; `finale_r1_field.txt`: the last fight's first field
read). The Lead's review (board, 09:08): Read Magic yes, the +5, Haste only for Tyranthraxus' fight, Invisibility 10'
only if his targeting respects it.

**The scrolls (from `p115i_door_ready`, the door's camp):** NESSA's only camp-castable first-level spell was Enlarge (the
Strength slip: no), so FAELAR cast Shield on herself, memorized Read Magic (18; camp only, 2 rounds a level), rested
4:15, took NESSA's three scrolls, cast it and opened SCRIBE's list (Talonius' magic.pas AddScrollSpells: Read Magic
identifies a scroll whenever a list is built): **(1) Cone of Cold, Slow, Charm Monsters; (2) Protection from Good 10',
Protection from Normal Missiles, Lightning Bolt; (3) Confusion, Cone of Cold, Hold Person** (nothing scribed). (1) and
(2) back to NESSA, (3) kept by FAELAR (a Cone each). Every empty slot refilled (ALWYN 5 Cure Light, TOMAS 4 Cure Light
and Prayer, NESSA 4 Magic Missile, FAELAR 2 Magic Missile and 2 Stinking Cloud), rested to 09:46: **`p2start/p116a_door_read`**.
**The Frost Brand (*code*):** its affect byte 0x4C = effect 76 (EffBaneWeapon: +3 to hit and damage against charType 8);
charType is record byte 282 (after the coins and class levels): hell hound 8, Tyranthraxus 2, priests 0, margoyle 17:
**the +5 stays**.

**The temple's answers (*code*, ECL6.67; monsters MON6CHA):** the entry (852F): the speech, then 2 high priests (72),
6 hell hounds (68), 6 margoyles (69) (1/4/4 with the knights' diversion, 4CBC; not met). Each plain floor square (event
0, 8236): 5% the Helm's hint, 5% the bonds' warning, else about 20% a band (types and counts from 94E8/94EC; 4C15-4C18
add each fight's loaded counts, a type stops past 100), 50% wandering off with the rakshasa's 4CBD. **No rest (817F/
818C; seen: REST answers "YOUR BANDS WILL NOT LET YOU REST.")**. The rooms (event: square): kennel 7 (10 hell hounds),
statues 8 (10 margoyles), chapel 9 (a high priest, 4 priests), bedroom 10 (loot: a fight), barracks 14 and worship 15
(8 priests), the circle 16 (8d6, a high priest, 3 priests), library 18 (valuables); the stairs up 23 at 10,7 to 2,5
upstairs; **Tyranthraxus 26 at 6,1** (9280): 28 margoyles, Tyranthraxus, 8 high priests; a lost fight is fought again;
the win is PROGRAM 8. Tyranthraxus (71): 100 HP, AC -7, fighter 15, effects 24 (SEE_INVISIBLE), 112 (immune to fire),
79 (2d10 fire touch), 106 (magic resistance 15), **132: rounds 1-4, two 16d6 lightning bolts a round** (magic.pas
EffThrowLightning; no spell id is set, so a Minor Globe doesn't stop it). High priest (72): cleric 10, 60 HP, Hold
Person x3, Cause Serious, Dispel Magic, Cure Critical x2; margoyle (69): 30 HP, AC 2, four blows, effect 119 (only magic
weapons). GARRET's scroll spell 96 gives effect 109 (cancels paralysis: Hold Person is effect 52).

**p116b3: the entry fight won with nobody down** (`p116_01_temple_in.plan`; "A DREAM-LIKE VOICE ... DO YOU STILL
CONTINUE" answered YES; key turns every round): ALWYN's Hold Person held one high priest, NESSA's Hold Monsters three
margoyles, both fighters killed the other priest, then Stinking Clouds and blows; the tool's cure rounds spent every cure
(GARRET 46/90, DURGIN 27/49, ALWYN 52/64, TOMAS 40/49, NESSA 50, FAELAR 34/42): `p2start/p116b3_t1_in` (0,13). FAELAR's
ordered Stinking Cloud fell to the rules: a member hit before its turn has no CAST (castAllowed). **Wands:** one readied
at a time, and a wand needs a free hand; the order's `swap=` loops in the tool (tactics: "light to WAND OF
DEFOLIATION" six times, then nothing; open), and a USEd wand is labelled MAGIC MISSILE in the log (the fireball came).
Readied in camp: NESSA's Fireballs, FAELAR's Ice Storm (her shield off, AC 3): **`p2start/p116c_wands`**.

**p116d2 (loss 1):** to the stairs (`p116_02_to_tyr.plan`; `walk 9,7` then `step E`: a walk's goal doesn't take the
stairs' move) and up: `p2start/p116d2_t2_up` (2,5); then a band (4 hell hounds, 4 margoyles): the hounds' fire and the
margoyles put DURGIN (dying, saved by ALWYN's last Cure Serious), ALWYN and TOMAS at 0; won, but the down rule ended the
run (no cures left, no rest). **p116e1 (loss 2):** from `p116d2_t2_up` (seed 116031) to 6,0 (`p2start/p116e1_t3_door`),
then 6,1: at GARRET's first menu **DURGIN was dead and NESSA dying**: 28 margoyles round the party struck first. Stopped.

**Stopped for the Lead** (board Requests): the finale needs the party full and a set memorized at the ruins' door (no
rest inside). A difference from the original needing a code change: no.

## Player 115 (2026-12-04): Curse: the Glen read, the kit cleared at Voonlar, the princess's blessing, the ruins' cache, stopped at the temple's door

Lab `p115/` (`ecl6_64/66/67/69.txt`, `ecl1_80.txt`: the disassemblies; `sellh.py`: a store's item list by name: SELL
(an offer over 100 on a name without a plus is refused: magic?), `--id`, `--ready`, `--trade`; `whom.py`: TRADE WITH
WHOM by name (screens.classify's highlight); `abil.py`/`str.py`/`items.py`: the live records; `up.sh`: a save booted with
no plan; `poll.sh`/`auto.sh`: a run's key turns, `go` for weak bands).

**The Burial Glen's answers (*code*, ECL6.64; Talonius' c_gbvm.pas for 7F71):** an honour byte `4CBA` starts at 128;
LOOT GRAVE (8D0B) and LOOT the bones (9AA9) -1, REBURY SKELETON / REPLACE IN CRYPTS +1, the stair's armour TAKE or
ATTACK -2, GO UPSTAIRS +1 (only above 127). **The princess (89A2):** ACCEPT above 127 gives her blessing, +5 and `4CBB`
= 2, copied into **7F71, the party's THAC0 modifier, in every Myth Drannor block (64, 66, 67): +2 to hit through the
temple**; REJECT or KILL: -10 and -2 to hit. **The tower's spirit (93E8):** above 127 the gifts (12 gems, 8 jewellery,
items: 28,200); at 127 or less -5 and "WILL YOU?" (the 7,800 pile, the tower falls). One loot before the tower costs the
gifts. "YOU GATHER UP SOME VALUABLES" (982E) is the thri-kreen bivouac's spoils, no honour cost. **So: rebury and
replace everything, ACCEPT, GO UPSTAIRS.** The knights (84F7): PARLEY; 4C28 (Tilverton's brother helped) or a won
parley sets `4CBC`: a diversion in the temple (ECL6.67 8A6C: part of the force leaves). The ruins' rakshasa in splendour
(9611): PARLEY, HAUGHTY (PARLAY 1,0,0,0,0) sets `4CBD`: in the temple a minions' band wanders off at 50% (8342).
**The way out:** the Glen's edges other than north go to the overland (NEW_ECL 80, 8187); the ruins' south edge to the
Glen (8177); north from the ruins, or the sewer grate (95C1), into the temple (no way back). So the Glen and the ruins
can be left for a hall (DURGIN's T10).

**The wand (*code* then *seen*):** NESSA's (10 charges, spell byte 61): Talonius' magic.pas spells[61] =
SpellWandOfParalyzation (effect 52 PARALYZED, one target, range 6, save negates); Voonlar's store ID (200 gp): **WAND OF
PARALYZATION** (frame `p115/wand_id.png`). Wand bytes are the spell id as they are (Fireballs 47, Lightning 51, Ice
Storm 87).

**Every member carried 16 items (the cap): trades refused.** Voonlar's store (from `p115a_wand_id`): every unknown
identified, junk sold. Found: TOMAS readied a Mace +2 and carried a **Mace +3** (now readied); FAELAR carried **Banded
Mail +1** (now worn: AC 3 -> 2, movement 9 -> 12); ALWYN's **Flail +2**; DURGIN's **Long Sword +1 Flame Tongue**;
**20 Arrows +2** (NESSA's, to GARRET, readied); TOMAS's Staff Sling +1; two Darts of Hornet's Nest; DURGIN's potions
(Invisibility, Extra Healing). Sold: Bracers AC 4 x2, Mace +2, Mace +1, Broad Sword +1, Gloves of Thievery (the
Gauntlets' slot), Long Sword +2 Berserker, spare armour, stray arrows, quarrels, darts, slings. **The Gauntlets of
Dexterity to DURGIN** (Curse's code, fxengine RecalcAbility: +2 Dexterity under 14 permanent, +1 from 14, and +10 thief
skills; GARRET 12 -> 14 gains nothing): DURGIN DEX 13 -> 16, AC 4 -> 2 (seen on his sheet). TOMAS readied the Scarlet and
Blue (INT). TOMAS's three MU scrolls and a Dart of Hornet's Nest to NESSA. Coins pooled; 300 pp each taken (training is
1,000 gp; nothing to buy past the Glen); the rest left in the shop (8,590 pp, 278 gems, 64 jewellery: weight, no use).
**Movement (the door's rule, 9+):** GARRET 12, DURGIN 12, ALWYN 9, TOMAS 9, NESSA 12, FAELAR 12 (9: plain banded).
Lesson (p115 first pass): identify before selling: a "MACE" sold for 5,000 was a Mace +3 (reloaded).

**The import's Strength slip, seen in play (original-bugs C2; curse-changes "Open: the Strength bytes in play"):** the
records' permanent Strength holds the percentile (GARRET 100, DURGIN 99, ALWYN 50, TOMAS 100, NESSA 50, FAELAR 75; the
real score only in the current byte). Readying the Pale Blue (Strength) on ALWYN made RecalcAbility copy the permanent
into the current: **his sheet read STR 50** (out of TranslatedStrength's 0-25: undefined bonuses; damage 1D6+3 against
1D6+4 at 16), and unreadying left it (the recalculation reads the permanent). Reloaded `p115a_wand_id`; **the Pale Blue
stays unreadied (TOMAS)**. Anything that recalculates Strength does the same: the Potion of Giant Strength (ALWYN),
Strength, Enlarge, the ruins' Girdle of Giant Strength: not used.

**To Myth Drannor** (`p115_02_to_md.plan`, ECL1.81 8A43 / ECL1.80 8D17, 8D4B, 8DDD): Voonlar, Shadowdale, Ashabenford,
the Standing Stone (THANK HIM), MYTH DRANNOR; the lizard men's ambush (12 and a crocodile) won by the rules; the bridge
keeper answered as p105. p115d1-d4 left no save (d1: `keyturns every` waits each round; d3: the stuck guard at 300 keys,
now `OP_STUCK_KEYS=3000`); **p115d5: `p2start/p115d5_md_edge`** (Myth Drannor's edge, camp, 307 of 344 HP).

**The Glen** (`p115_03_glen.plan`; `p115_04_cure.plan`: cures need a walking screen, so into the Glen and out again,
the rest at the edge: `p115f5_edge_ready`, FAELAR 33/42). **The event list counts from 0** (ECL6.64 8259; my first
reading was off by one): the princess is event 3 (13,14), the tower's spirit 11 (1,3), the graves 4 (1,9 6,12 11,4).
p115g1: at the grave 1,9 the excavator's band (2 giant, 3 phase spiders, a thri-kreen; 8C17, 33%) killed three in
round 1 by poison and wiped the party: reloaded. The thri-kreen bands: WAIT, then PARLAY, then **TYRANTHRAXUS** typed
(842B: they leave); a blank menu WAIT (ADVANCE closes in). **p115g2: the princess met at 13,14, ACCEPT answered**
(the log's key line; the +2 is the code's, ECL6.64 8ABD-8ADD and 8249; Curse's ECL cells aren't mapped in the lab's
tools, so not read from memory) -> `p115g2_princess`. **The tower's spirit left:** every route to 1,3 crosses the
bones (event 22: six phase spiders) or the web funnel (19) (route.py on GEO6 block 64); the Red Plume (phase spiders
and a rakshasa) left too.

**The ruins** (`p115_06_ruins.plan`, from `p115h1_r0_ruins`: the Glen's east edge, PATH; a plan's walks read the map of
its `area` line, so the ruins need their own plan): **the dying man rescued** (YES; 6 hell hounds won with nobody down),
his cache at 14,3 with SEARCH on: **Long Sword +5, Girdle (special 0x85, effect 6: Strength 24), Gauntlets (0x82:
Dexterity)**; the rakshasa in splendour (9,6) PARLAY, HAUGHTY; the north edge at 7,0: "HEADING TOWARD A LARGE RUINED
TEMPLE" answered NO: **`p115h2_r4_door`** (7,1 N, everyone full). Readied there: the Gauntlets on ALWYN (DEX 14 -> 15,
AC 3 -> 2), the Long Sword +5 on GARRET (THAC0 6 -> 4, damage 1D8+11): **`p2start/p115i_door_ready`**.

**The loadout review at the temple's door** (Guide 13's rule; for the Lead; `p115i_door_ready`, everyone full):

| member | AC / THAC0 / move | weapon; readied | consumables (every one a line) |
|---|---|---|---|
| GARRET F9 90 | 2 / 4 / 12 | Long Sword +5 (1D8+11); 20 Arrows +2, Long Bow | 2 protection scrolls (spells 95, 96: from breath and paralysis per Player 112) |
| DURGIN F8/T9 49 | 2 / 9 / 12 | Flame Tongue +1; Gauntlets of Dexterity (DEX 16), Deep Red | Potion of Invisibility; Potion Extra Healing (3 doses) |
| ALWYN C9 64 | 2 / 14 / 9 | Flail +2; Gauntlets (DEX 15) | Necklace of Missiles (7); Potion of Giant Strength: **not to drink** (the Strength slip) |
| TOMAS C9 49 | 3 / 10 / 9 | Mace +3; Scarlet and Blue | Staff Sling +1; Pale Blue unreadied (the slip) |
| NESSA MU10 50 | -1 / 19 / 12 | 16 Darts | Wand of Fireballs 12, Defoliation 77, **Paralyzation 10**; cleric scroll (Raise Dead, Flame Strike, Curse); MU scroll readied (Minor Globe, Cloudkill); **three unread MU scrolls: Cone of Cold x2, Slow, Charm Monsters, Protection from Good 10', Protection from Normal Missiles, Lightning Bolt, Confusion, Hold Person** (Read Magic needed); Dart of Hornet's Nest |
| FAELAR F7/MU9 42 | 2 / 11 / 12 | Long Sword +1; Banded Mail +1, 44 Arrows, Long Bow | Potion of Speed; Wand of Lightning 12, Ice Storm 15; MU scrolls (Remove Curse, Friends, Dimension Door; Magic Missile); Dart of Hornet's Nest |

Spells as memorized after the edge's rest (the field reads list them). Not taken or left: the tower's gifts, the Glen's
looting piles (honour), the ruins' fights and piles (events 3 and 10: ~30,040 and ~35,220), the Girdle unreadied
(every permanent Strength is 50+: it can never apply), DURGIN's T10 (no hall trip). **Open for the review:** Read
Magic for the three scrolls (NESSA memorizes it in a camp at the door); the Frost Brand (+3, +6 against fire users) or
the +5 against the temple; the Haste and Invisibility opening (P7).

## Player 114 (2026-12-04): Curse: Voonlar's hall: nobody qualifies to train; stopped for the Lead before Myth Drannor

Lab `p114/` (`tmsg.py`: a key at the hall's menu and every row read each 50 ms for 4 s; `kit.py`: each member's items
from the running game). Resumed Player 113 after the PC's restart. **p113h1a's result:** none: the run fell over at its
first key (the plan had no goal line; fixed, `tactics on`). Re-run from `p113v3_voonlar_full` as `p114_01_hall_ask.plan`
(runs p114a1-a6).

**The hall:** Voonlar's HALL opens the party menu with TRAIN CHARACTER shown (the hall trains); TRAIN (`t`) on each of
the six gave **no "WILL BECOME" screen** (p114a2, a4: each screen snapped; p114a5: every row read each 50 ms for 4 s
after `t` on DURGIN: the menu redrawn, no text). **Second look, *code*** (Talonius' Curse chargen.pas TrainingMenu and
gdconsts.pas's experience table, read only; XP read from memory, the record's u32 at +0x127, `p113/xp.py`): nobody has
the next level's experience, so the original refuses with a short timed message that the redraw hides:

| member | levels | XP | next | needs |
|---|---|---|---|---|
| GARRET | fighter 9 | 371,156 | F10 500,001 | 128,845 |
| DURGIN (dwarf) | fighter 8 / thief 9 | 147,107 | T10 160,001 (F9 250,001) | 12,894 |
| ALWYN | cleric 9 | 305,393 | C10 450,001 (Curse's last) | 144,608 |
| TOMAS | cleric 9 | 322,649 | C10 450,001 | 127,352 |
| NESSA | magic-user 10 | 311,284 | MU11 375,001 (Curse's last) | 63,717 |
| FAELAR (elf) | fighter 7 / magic-user 9 | 168,715 | MU10 250,001 (fighter at the elf's limit) | 81,286 |

As `docs/strategy/curse-xp-route.md`'s projection had it: every level due by Zhentil Keep was trained at Essembra
(Player 101). **No training, so no `p114_voonlar_trained` save:** the start stays **`p2start/p113v3_voonlar_full`**
(Voonlar's edge, camp, everyone full: GARRET 90, DURGIN 49, ALWYN 64, TOMAS 49, NESSA 50, FAELAR 42).

**The kit** (`p113/cons.py`; ids as Player 112): DURGIN Potion of Invisibility x1 and Healing x3, Ioun Stone Deep Red
(readied); ALWYN Giant Strength, Necklace of Missiles (readied); FAELAR Speed, Wand of Lightning 12, Wand of Ice Storm
15, Ioun Stone Pink and Green (readied), MU scrolls (3 spells, 1 spell); NESSA Wand of Fireballs 12, Wand of
Defoliation 77, the unidentified wand (10, effect 61), a cleric scroll (Raise Dead, Flame Strike, Curse), an MU scroll
(2 spells); TOMAS three MU scrolls (unread: no Read Magic), Ioun Stones Pale Blue and Scarlet and Blue (not readied);
GARRET two protection scrolls, Gauntlets of Dexterity (not readied), Long Sword +3 Frost Brand and +2 Dragon Slayer.
No wand charge spent since Player 112.

**The way to Myth Drannor (*code*, ECL1.80 8CBA-8E47):** the Standing Stone's list (location 4) adds MYTH DRANNOR when
the Helm of Dragons (`4C59`, written at Hap's 8FB6) and the Amulet (`4C5A`) are both taken and `4C5B` (Myth Drannor
done) is 0: both are taken now. Voonlar to the Stone: Shadowdale, Ashabenford, the Stone (west), or Yulash, Hillsfar,
the Stone; the halls nearest the door are Ashabenford, Essembra and Hillsfar.

**Stopped** for the Lead (the post's step 4; board Requests). A difference from the original needing a code change: no.

## Player 113 (2026-12-03): Curse: Dexam killed with nobody down (the fifth counted try); filmed for Jeremy

Lab `p113/` (from `p112/`; new: `go.sh <run> <seed>` starts a try from `p108r2_door_full` with `p108_02_dexam.plan`
and prints the first key turn; `filmkt.sh` replays a key-turn try from its seed and its orders files, copied into the
new run's field folder before the start, and films display :97 once its X server is up). The Lead's 21:36 answer:
option (1): Invisibility in camp, p107g5's rounds; a bad opening (a fighter down or stoned in round 1) reloaded at
once and not counted (budget ~20), five counted tries. Round 1 every time as p107g5 (`p113/r1.txt`). Log `p113/reload.txt`.

| try | seed | result |
|---|---|---|
| h1 | 61130101 | strikers standing after round 1 (medusa dead, c and e held, Haste on GARRET and ALWYN) but NESSA stoned; round 2 GARRET dead, ALWYN stoned as Dexam came to 27,14: **counted loss 1** |
| h2 | 61130202 | the best opening (medusa dead, a b c held, all full; Haste on ALWYN); round 2 b and c dead, GARRET to 28,14 beside him; round 3 75 to 53, then he walked to 27,12 into our rows: GARRET and DURGIN disintegrated (status 8), ALWYN stoned, NESSA and FAELAR dead, one round: **loss 2** |
| h3 | 61130303 | good opening (Haste GARRET, ALWYN; a b e held); round 2 the medusa and four minotaurs dead, Dexam to 27,13 beside the three fighters; DURGIN feared off; 75 to 45 by round 4, then GARRET stoned, TOMAS disintegrated: **loss 3** |
| h4 | 61130404 | clean opening (b c held, Haste GARRET DURGIN ALWYN); round 2 GARRET killed a and struck him from 27,14, then ALWYN stoned, DURGIN dead, GARRET and TOMAS feared off (no key turn for round 3): **loss 4** |
| h5 | 61130505 | medusa and minotaur a dead, b c e held in round 1; NESSA's Haste fell on minotaur a's cell (he had come to 27,13): **none of ours hasted**; round 2 all three fighters beside him: **DURGIN 75 to 49, GARRET 49 to 0: Dexam dead in round 2**; NESSA's Hold Monsters held d and h; round 3 NESSA's and FAELAR's Fireballs ended the fight. **Won, all six standing** (GARRET 75/90, TOMAS 41/49); "YOU RETRIEVE THE AMULET OF LATHANDER": `p2start/p113h5_dexam_won` (2,11 S) |

**No opening was bad** (no reload needed): the five openings all left the fighters standing; the losses came in rounds
2-4, from his rays once he stood beside our rows. The win came when he walked up to the three fighters in round 1 and
they struck first in round 2 (*seen*, one run; at Dexam since Player 107: 40 tries, two clean kills, p107g5 and p113h5).

**The film for Jeremy** (Lead's 21:36): `p113h5` replayed as `p113v2` (same seed, same orders files, OP_KEYDELAY 0.35;
the end seed 5af3e7cf and every HP as h5's: exact), filmed at 15 fps from DOSBox's screen: `D:\ai_projects\
goldbox-reforged\Claude outputs\dexam-best-try.mp4` (4:20, 1280x800; the fight begins ~0:48, DURGIN's blows ~1:55,
GARRET's killing blow ~2:46; frames at 2:30 and 3:35 checked). Game footage: never committed.

**Haste this run** (P7): h1 GARRET, ALWYN; h2 ALWYN; h3 GARRET, ALWYN; h4 GARRET, DURGIN, ALWYN (all reloaded: no age
kept); **h5, the kept try: none of ours hasted** (a minotaur took it). Ages unchanged (as Player 112's list).

**Out of the Cave and to Voonlar** (plans `p113_00`-`p113_05`): the Cave's placed fights at 4,12 and 8,14 won, rests
by hand from saves; out at 11,15 (Olive takes Dimswart), the edge of Zhentil Keep (sealed now: the Amulet), camp and
rest there: `p2start/p113x2_rested`. `p113_05_voonlar.plan` (run p113v2t, seed 61131702): JOURNEY ON to Teshwave, then
Voonlar; on the road **a Zhentil Keep patrol** ("CONDEMNED TO DEATH": twelve L5 fighters, then six more waves, seven
fights in all) **won with nobody down** (GARRET 24/90, DURGIN 5/49 at the end); the coins left on the last pile (the
pilot's "don't go back"). Saved at Voonlar's edge (`p113v2t_voonlar_edge`), then camp, rest and memorize:
**`p2start/p113v3_voonlar_full`**. **Cut off** at 23:29 by the PC's restart: `p113_06_hall_ask.plan` (run p113h1a) had
fallen over at its first key (a plan with no goal line: player.py's key() indexes the goals; fixed by Player 114 with a
`tactics on` line); the hall was never reached.

## Player 112 (2026-12-03): Curse: the Cave's way out read; the kit listed; Dexam five losses on p107g5's way (one kill with a death); stopped for review

Lab `p112/` (from `p111/`; new: `ECL1.81.txt`, the overland east). The Lead's 21:13 answer: read whether the party can
leave the Cave before Dexam and come back; list every consumable; then up to five tries of p107g5's way; then stop.

**Leaving and coming back (*code*: ECL4.34, ECL1.81, ECL4.32-33, every ECL block searched; Talonius' Curse eclmenu.pas
and eclvm.pas for the flags, read only).** (1) The exit at **11,15** (event 19, ECL4.34 8465 -> 9305) **doesn't check the
Amulet**: Olive takes Dimswart, `4CE2` = 1, `7F12` = 1, DESTROY_ITEM 97 and 96, NEW_ECL 81 (the overland east).
`4CE2` is written there and **read nowhere** in ECL1-6. (2) The overland's Zhentil Keep entry (ECL1.81 828D, location
13 -> 8324) refuses only when **`4C5A` = 1 (the Amulet taken)**: "THE CITY IS SEALED, PENDING A REORGANIZATION OF THE
GOVERNMENT"; without it, NEW_ECL 32 (the city) as before. So the Cluebook's "Zhentil Keep closes" is the Amulet, not the
exit. (3) **The way back into the Cave is only the hooded woman's** (ECL4.33 87DE -> NEW_ECL 34): Zhentil Keep ->
Olive (10,11, YES) or the temple front -> the Shrine's cell, where Dimswart's event (84F1) runs again (its flag `4C01` is
a script-local) -> the woman (needs Dimswart along, shows every second visit). (4) **On re-entry the Cave's script-local
flags `4C00`-`4C1F` are cleared** (the engine zeroes them at every script load unless a saved game was just loaded):
`4C01` = 0 again, so **the chained Zhentil fight after Dexam comes back** (up to four), the placed fights (5,2, 4,12,
8,14 ...) come back, and the arrival scene (Fzoul, "KILL THEM") replays. Leaving costs the Cave's whole route twice and
gives back the chain; it doesn't change Dexam's opening.

**The kit at the door** (`p112/cons.py` with `OP_GAME=curse`; spell ids against Talonius' spell list, read only):
GARRET: scrolls of protection from breath (95) and from paralysis (96), Gauntlets of Dexterity. DURGIN: Potion of
Invisibility (97), **Potion of Healing x3** (99), Ioun Stone Deep Red (readied). ALWYN: **Potion of Giant Strength**
(59), Necklace of Missiles 7 (readied). TOMAS: three MU scrolls (Cone of Cold / Slow / Charm Monsters; Protection from
Good 10' / Protection from Normal Missiles / Lightning Bolt; Confusion / Cone of Cold / Hold Person; unread: no Read
Magic), Ioun Stones Pale Blue and Scarlet and Blue (not readied). NESSA: cleric scroll (Raise Dead, Flame Strike,
Curse), MU scroll (Minor Globe, Cloudkill), **Wand of Fireballs 12**, Wand of Defoliation 77, an unidentified wand (10
charges, effect id 61). FAELAR: **Potion of Speed** (57), MU scrolls (Remove Curse / Friends / Dimension Door; Magic
Missile), Wand of Lightning 12, **Wand of Ice Storm 15**. **The Dust of Disappearance and the Hold Monsters scroll are
gone** (spent before Player 107). For Dexam (immune to magic, effect 129) only the potions could help: the Speed potion
(P7) or Giant Strength on a striker; drinking costs the striker's round 1, when the opening is decided.

| try | seed | result |
|---|---|---|
| g1 | 61120101 | `p106_06_dexam.plan` (no Invisibility, as p107g5), round 1 as p107g5 (Haste 27,14; FAELAR's Hold Monsters on a, b, c, e; TOMAS's Slay Living and ALWYN's Hold Person on the medusa; GARRET and DURGIN strike her), each waiting member queued three lines: the Haste took GARRET, DURGIN, ALWYN, but **before TOMAS's menu GARRET and TOMAS were stoned and DURGIN dead**; the Hold took c and e: **loss 1** (bad opening) |
| g2 | 61120202 | TOMAS's Slay Living killed the medusa; ALWYN stoned and FAELAR hit (his Hold lost) before the Haste fired; the box open: **loss 2** (bad opening) |
| g3 | 61120303 | GARRET stoned before his menu; medusa (TOMAS) and minotaur a dead; Haste on DURGIN and ALWYN; FAELAR's Hold held none. Round 2: NESSA's Hold Monsters on b, c, e, f (c, e, f held), DURGIN through 27,14 onto him (75 to 47), ALWYN killed b; round 3 ALWYN to 28,14, **Dexam 6/75**, TOMAS feared off; round 4 **Dexam killed**, but **FAELAR dead** by his last ray: **loss 3** (a kill with a death; a magic-user's death always reloads) |
| g4 | 61120404 | GARRET dead, ALWYN stoned, TOMAS feared (no Slay Living) in round 1; the Hold took a, b, c, e; Haste on DURGIN only: **loss 4** |
| g5 | 61120505 | GARRET, DURGIN and FAELAR dead, NESSA feared off before her Haste, all in round 1: **loss 5** |

**What the tries show** (*seen*, one run each; a second look before any ruling): (1) without Invisibility the opening
lost a striker or more before their first menus in 4 of 5 (g1, g3, g4, g5) and g2 lost ALWYN in round 1; with
Invisibility in camp (Players 108-111) it was 2 in 10: **the camp Invisibility is what protects the opening** (the rays
need a visible target), so p107g5's clean kill was the dice. (2) Once the medusa and one box minotaur are down and the
rest of the box held, two hasted strikers take him from 75 to 6 in two rounds (g3, as p107g5 and p108d3); his rays in
those rounds still kill one of ours. (3) FAELAR's round-1 Hold Monsters held 2, 0, 0 and 4 of four (g1-g4): a hit
before it fires loses it (g2). **At Dexam since Player 107: 35 tries, one clean kill (p107g5), two with deaths (p109e5,
p112g3).**

**Haste this run** (Jeremy, P7): g1 NESSA at 27,14 (GARRET, DURGIN, ALWYN); g2 begun, never fired (NESSA kept it);
g3 at 27,14 (DURGIN, ALWYN); g4 at 27,14 (DURGIN); g5 none. Every try reloaded: no age kept. **Ages unchanged:** GARRET
human 38 (middle-aged at 41); ALWYN human 41 and TOMAS human 41 (middle-aged; old at 61); NESSA human 49 (middle-aged;
old at 61); FAELAR elf 200 (mature; middle-aged at 551); DURGIN dwarf 80 (mature; middle-aged at 151).

**Stopped** for Jeremy's morning review (the Lead's 21:13: five tries, then stop). Start **`p2start/p108r2_door_full`**
again. No tool changed (Pool's p14 check not needed).

## Player 111 (2026-12-03): Curse: Dexam, five losses under the Lead's 20:50 answer (options 2 and 3); stopped for review

Lab `p111/` (from `p110/`). All from `p108r2_door_full` with `p108_02_dexam.plan`. The Lead's 20:50 answer: ALWYN walks
out in round 1 and casts Slay Living in round 2 if the medusa lives; NESSA's Haste on GARRET and DURGIN in the strike
round; reload at once on a bad opening (a striker down, the medusa alive after round 2), counted a loss; strikers 3+
squares from where he arrives until they strike. Losses in `p111/reload.txt`.

| try | seed | result |
|---|---|---|
| g1 | 61110101 | TOMAS's round-1 Slay Living killed the medusa; NESSA's Fireball 18 on the box (FAELAR's never came); ALWYN slowed at 26,10; DURGIN's one queued `quit` was spent and **his next menu came before the next key turn: the rules walked him to 25,11**; Dexam came to 25,12: DURGIN dead, ALWYN status 7 (round 5): **loss 1** |
| g2 | 61110202 | medusa dead round 1 (TOMAS); both Fireballs (five dead, the rest at 2-6); Dexam out to 27,13, then 28,12 (the corner: from the pocket one strike cell, 27,12); **NESSA (slowed) and FAELAR (feared) had no menu rounds 3-6**; round 7 NESSA's Haste: 20,6 gave no TARGET from 24,9, the scan put it on GARRET at 21,6: **hasted nobody** (no fx39); GARRET's strike walk stopped on minotaur b; ALWYN status 7: **loss 2** |
| g3 | 61110303 | medusa dead round 1 (TOMAS); NESSA kept unseen (FAELAR's Fireball alone) but **slowed anyway in round 2** (his Slow aimed at the visible members beside her); strike ordered at 27,13 in round 3: he walked to 27,11 first, GARRET's walk ended at 25,12; NESSA no menu; round 4 NESSA dead, FAELAR status 7 before any Haste (Dexam 75 to 58 by Missiles and the Hammer): **loss 3** |
| g4 | 61110404 | TOMAS's Slay Living saved (14); **ALWYN's ordered walk to 25,10 took DURGIN's empty 26,12, beside the medusa**; his round-2 Slay Living killed her, then he died there (round 2): **loss 4** |
| g5 | 61110505 | **GARRET dead before the first menu** (90 to 0 in the opening contact; ALWYN 64 to 39): bad opening, reloaded at once: **loss 5** |

**What the tries show** (*seen*, a second look before any ruling): (1) TOMAS's round-1 Slay Living from 26,11 killed the
medusa 3 of 4 (g1-g3; g4 saved): the round-1 opening is now mostly the dice of the contact (g5, and p110f4: a striker dead
before any menu in 2 of 10 tries). (2) **Key turns come at one member's menu; between two key turns another member can
have two menus** (initiative is rolled each round): a waiting member needs two or three queued lines (`quit` x3) or the
rules take him (g1: DURGIN walked into the front and died). (3) Dexam's Slow and Fear, aimed at a visible member, take the
unseen casters within their area too (g2, g3: NESSA slowed, FAELAR feared); a slowed NESSA had no menu for four rounds, so
the strike-round Haste never came in time (g2, g3). (4) His walk out varies: 27,13, 25,12 (g1), 28,12, the corner with
one strike cell from our side (g2), 27,11 (g3); strikers waiting 6-8 squares off at 20-22,6 either fell short (g3) or
were blocked by the surviving minotaurs (g2). (5) In-fight Haste (*code*, Talonius' Curse magic.pas and cbtacts.pas,
read only): range 6, a radius-2 area round the aimed cell, casting time 3, up to the caster's level of our members; a
slowed target only loses the Slow.

**Haste this run** (Jeremy, P7): g2 NESSA's at 21,6 (GARRET's cell; hasted nobody); g1, g3, g4, g5 none. Every try
reloaded: no age kept. **Ages unchanged:** GARRET human 38 (middle-aged at 41); ALWYN human 41 and TOMAS human 41
(middle-aged; old at 61); NESSA human 49 (middle-aged; old at 61); FAELAR elf 200 (mature; middle-aged at 551); DURGIN
dwarf 80 (mature; middle-aged at 151).

**Stopped** for the Lead's review (five losses under the 20:50 answer; board Requests: what a different approach would
need). Start **`p2start/p108r2_door_full`** again. At Dexam since Player 107: 30 tries, one clean kill (p107g5: Haste at
27,14 in round 1 on the three in contact, Holds on the box, GARRET through 27,14 onto him in round 3) and one kill with
deaths (p109e5).

## Player 110 (2026-12-03): Curse: Dexam, five more losses under e5's way (the Lead's option 1, Jeremy's yes); stopped for review

Lab `p110/` (from `p109/`). All from `p108r2_door_full` with `p108_02_dexam.plan`, round 1 as e5 (both clerics'
Slay Living at the medusa, strikers out unseen to 20-21,6, FAELAR and NESSA to 25,10 and 24,9), round 2 both Fireballs
at 29,16. Losses in `p110/reload.txt`.

| try | seed | result |
|---|---|---|
| f1 | 61100101 | ALWYN (in contact with three minotaurs) began his Slay Living, was hit before it went off: the spell gone, the medusa untouched; TOMAS's landed in round 2 for nothing; ALWYN's walk west (3 squares) left him beside the medusa; FAELAR, then ALWYN stoned; the strikers' DELAYed `attack 26,12` found Dexam gone (he walked) and the rules sent them at the medusa (tool, fixed); then 75 to 25 by GARRET and DURGIN, DURGIN and NESSA dead: **loss 1** |
| f2 | 61100202 | ALWYN's Slay Living lost the same way; TOMAS had no round-1 turn and my round-2 orders replaced his unused cast (my error: keep an unused order); GARRET boxed in at 27,12 killed the medusa with two Missiles in round 3; Dexam walked onto him: **GARRET disintegrated** (Dexam 75 to 47): **loss 2** |
| f3 | 61100303 | ALWYN wounded before his round-1 turn: **no CAST on his menu**; TOMAS's saved (4); NESSA had no round-2 turn (also f1; not explained); one Fireball, minotaurs at 8-21; ALWYN's round-2 Slay Living lost when hit; GARRET (DELAY) killed the medusa in round 4; strike: 75 to 24, **DURGIN disintegrated, FAELAR dead**: **loss 3** |
| f4 | 61100404 | **DURGIN dead before the first menu** (the opening contact): **loss 4** |
| f5 | 61100505 | ALWYN wounded before round 1 (55/64): he walked out to 26,10 instead; TOMAS's saved (13); round 2 both Fireballs (seven down) and the medusa died; Dexam came to 27,13 beside GARRET (boxed in, DELAYed for the medusa): **GARRET dead, TOMAS stoned**: **loss 5** |

**What the tries show** (*seen*): (1) **ALWYN's round-1 Slay Living fails every time here** (f1, f2: begun, then
lost when a minotaur hit him before it went off; f3, f5: hit before his turn, no CAST at all); e5's success was luck. A
cleric hit before his turn has no CAST that round (f3 rounds 1 and 4: ALWYN's menu MOVE VIEW AIM USE TURN QUICK DONE).
(2) TOMAS's alone saved twice (f3 4, f5 13 damage); with ALWYN out at 26,10 in round 1 and casting in round 2, the
medusa died in round 2 (f5). (3) Dexam walks up to the front (27,13, 26,12, 25,10) by round 3-5, beside whoever is
still in the opening: every member within 2 of him risks disintegration (f2, f5: GARRET where he walked up; f1, f3:
DURGIN in his strike rounds). (4) Two unslowed strikers do 28-50 a round: two rounds beside him, so
he gets two rounds of rays at them. (5) The opening itself can kill before any order (f4).

**Tool change** (`tactics.py`): `attack <NAME> at x,y` (e.g. `attack BEHOLDER at 27,13`) strikes the named foe nearest
the cell when the cell is empty (he walks during a DELAY). Pool p110pool1: 26 keys.

**Haste this run:** none. Ages unchanged (Player 103's list): ALWYN 41 and TOMAS 41 human (middle-aged; old at 61),
GARRET 38 human (middle-aged at 41), NESSA 49 human (middle-aged; old at 61), FAELAR 200 elf (mature; middle-aged at
551), DURGIN 80 dwarf (mature; middle-aged at 151).

**Stopped** for the Lead's review (five losses under e5's way). Start **`p2start/p108r2_door_full`** again.

## Player 109 (2026-12-03): Curse: Dexam under the Lead's option 1, five losses; e5 killed him but lost ALWYN and DURGIN; stopped for review

Lab `p109/` (from `p108/`). The Lead's 19:03 answer (option 1): casters in the pocket, fighters away from his spells'
reach of any visible caster, quit while waiting, strike after his action (DELAY), five tries. All from
`p108r2_door_full` with `p108_02_dexam.plan` (Enlarge, Bless, Prayer, Invisibility, 10' Radius in camp; no camp Haste).

| try | seed | how | result |
|---|---|---|---|
| e1 | 61090101 | round 1 the fighters DELAYed to walk out after the casters | **loss 1**: DURGIN dead before TOMAS's Slay Living landed; the DELAYed returns wiped the queued walks (tool, fixed) and the walks out were boxed in by the casters (the rules then struck: GARRET, ALWYN visible); both Fireballs at 29,16 killed eight; he came out to 29,13; wiped |
| e2 | 61090202 | DURGIN out by 25,12-24,11, GARRET after him (21,8, 22,8 unseen) | NESSA at 25,11 (5 from him) was wounded before her turn every round: no CAST in her menu for four rounds; members I left unnamed got the rules and walked off (my error: name all six every turn); NESSA's fight Haste at 19,8 took DURGIN only, gone two rounds later; he walked out to 27,13; **DURGIN 75 to 39, GARRET to 11 in one round**; then GARRET dead, DURGIN stoned, FAELAR gone: **loss 2** |
| e3 | 61090303 | strikers to 20-22,6; NESSA unseen at 24,9 until her Fireball | the medusa saved against Slay Living (6 damage); GARRET, DELAYed beside the visible casters, was slowed in round 1; Fireballs killed six; he went 29,13, 28,15, 27,13, then up the pocket to 25,10; ALWYN, TOMAS stoned; NESSA's Haste at 24,8: nobody; slowed strike 75 to 30, then two misses, wiped: **loss 3** |
| e4 | 61090404 | round 1: FAELAR, NESSA walk out unseen (no Hold), only TOMAS visible | GARRET and DURGIN out unslowed; the medusa saved again; one Fireball at 28,15 killed seven; FAELAR stoned unseen at 24,8 (the medusa came up beside the casters), NESSA, ALWYN stoned; the last three minotaurs came out onto the strikers at 20-21,6; DURGIN dead: **loss 4** |
| e5 | 61090505 | both clerics' Slay Living on the medusa in round 1 | medusa dead, strikers out unslowed; both Fireballs at 29,16: eight down; ALWYN (slowed, 1 move left) was routed into 27,13 beside him and died; he walked up to 26,10; Missiles killed d; GARRET and DURGIN DELAYed and struck: **75 to 32**; DURGIN dead; GARRET 32 to 12 to 2: **Dexam dead** (round 8), NESSA stoned: **loss 5** (a cleric's death and a fighter's: reload) |

**What the tries show** (*seen*; one try each unless said): (1) **the strike kills him**: two unslowed fighters did 64
(e2) and 43 (e5) in one round, and GARRET alone finished him in e5; (2) once the box thins he walks out up the pocket
toward the visible casters (e2, e3, e4, e5: 27,13, 25,10, 25,9, 26,10), within a walk of strikers waiting unseen at
20-21,6; (3) a member exactly 5 from him is wounded before his turn and gets no CAST that round (e2: NESSA at 25,11, four
rounds); (4) one Slay Living on the medusa failed twice (e3, e4: 6 damage); the medusa alive stoned unseen members (e4);
both clerics' in round 1 killed her (e5); (5) his Fear also takes his own minotaurs and the medusa (fx142; they ran: e3,
e4); (6) a fight Haste is unreliable: e1 at 28,12 took ALWYN only, e2 at 19,8 took DURGIN not GARRET beside him and was
gone two rounds later, e3 at 24,8 took nobody (`HasteSlowLogic` has no invisibility filter, so d1's riddle is something
else; not yet looked at again); (7) slowed strikers miss (e3); a striker DELAYed beside a visible caster in round 1 gets
the Slow (e3); (8) the opening: DURGIN's way out (25,12, 24,11) is free from the start, GARRET's opens when DURGIN or
FAELAR has moved, ALWYN's only when FAELAR has.

**Tool changes** (`tactics.py`): a DELAYed member's return opens a new key turn (the round count ticks at a second
menu): his queued next line now stays unless the new orders name him; an ordered walk with no route takes the member's
next line at once (e.g. `quit`) instead of the rules. Still open: an ordered walk ignores danger (e5: ALWYN, slowed,
stepped toward the foe). Key-turn practice: name all six every turn (unnamed members get the rules).

**Haste this run:** e1 NESSA in the fight at 28,12 (ALWYN); e2 NESSA at 19,8 (DURGIN); e3 NESSA at 24,8 (nobody); e4, e5
none. Every try reloaded: no age kept. Ages unchanged (Player 103's list): ALWYN 41 and TOMAS 41 human (middle-aged; old
at 61), GARRET 38 human (middle-aged at 41), NESSA 49 human (middle-aged; old at 61), FAELAR 200 elf (mature; middle-aged
at 551), DURGIN 80 dwarf (mature; middle-aged at 151).

**Stopped** for the Lead's review (five losses under the 19:03 answer). Start **`p2start/p108r2_door_full`** again.

## Player 108 (2026-12-03): Curse: the fourth Zhentil band won (4C01 now 4); Dexam lost five times under the Lead's surround plan; stopped for review

Lab `p108/` (from `p107/`). The Lead's 18:05 answer: a fourth Zhentil fight at full strength, rest, then Dexam g5's way
with Invisibility, 10' Radius from camp; five tries, then review. The Lead's notes during the run (18:45, 19:05, 19:12,
Jeremy's idea): close unseen, wait until the strikers are beside him, Haste in camp, strike after his action (DELAY).

| try | how | result |
|---|---|---|
| b1, b2, b4 | `p108_01_band.plan` from `p106f1_door_full` (Enlarge, Bless, Prayer in camp; the corridor 4,4, 2,3 and back) | no band met (the routine at ECL4.34 89D4: 15 % a step, a third of those the Zhentil forces at 8C94) |
| b3 | band at 4,8 (7 fighters, 4 mages, 2 clerics, high priest) | **loss** (tool fault): FAELAR's Fireball at 28,16 had no TARGET and the fallback scan put it on figure 7, beside four of ours (party from full to DURGIN 26, NESSA 16, FAELAR 13 in round 1); round 2 NESSA's the same; four dying; GARRET's route stepped into a cloud: wiped |
| b5 | band at 2,4 (7 fighters, 3 mages, 3 clerics, high priest) | **won**, nobody down: round 1 Holds on the six in contact, FAELAR's Fireball at 22,8; round 2 Holds and Missiles; the clerics behind the wall at 28-30,8-9 came round the gap at 24-25,10 and fell; the high priest lay dying (status 4) and the fight went on until ALWYN finished him. **4C01 = 4** (SAVGAMH byte 0x203; again after the rest): `p108b5_band_won` |
| rest | camp SAVE first (`p108r1_camp_saved`), memfill, REST 13:16 to 23:31 uninterrupted, FIX | everyone full; NESSA with Haste, Invisibility, 10' Radius, one Fireball, Hold Monsters: **`p108r2_door_full`** (2,10 S, swords readied) |
| d1 | `p108_02_dexam.plan` (Enlarge, Bless, Prayer, Invisibility in camp), g5's round 1 | NESSA's Haste at 27,14 took ALWYN only (g5: all three; ALWYN was invisible too, so not explained); DURGIN feared off at once; round 2 GARRET stoned, ALWYN and FAELAR dead: **loss 1** |
| d2 | same camp; round 1 only TOMAS (Slay Living) and NESSA (Hold Monsters on the box) acted, the rest GUARD | medusa dead, box held, nobody hurt; round 2 his Slow and Fear (aimed at the visible casters) caught GARRET and ALWYN unseen too; round 3 FAELAR's Fireball at 29,16 killed b; he came out to 28,13: GARRET stoned, FAELAR dead: **loss 2** |
| d3 | `p108_03_dexam_haste.plan` (+ NESSA's Haste in camp before Invisibility: all six hasted at the first menu) | round 2 NESSA's Fireball at 29,16 killed seven minotaurs (only e, g, j left); GARRET and DURGIN walked unseen to 27,14 and 28,14, DELAYed, struck: 75 to 55 to 40 to 31 to 21; GARRET stoned, then DURGIN disintegrated, ALWYN stoned; FAELAR (one `guard`, his bow: DELAY) went back to the rules, which cast at him: **loss 3** |
| d4 | as d3, waiting members QUIT | the Haste was gone from most by round 3 (cast in camp; ALWYN kept it to round 6 in d3); one Fireball landed on the outer minotaurs; a and b held kept the box shut; when a fell he walked out to 23,8 among the casters: DURGIN and NESSA dead, ALWYN and FAELAR stoned: **loss 4** |
| d5 | `p108_02_dexam.plan` (no camp Haste: NESSA's Haste kept for the strike) | round 2 Fear sent GARRET, DURGIN, TOMAS off to 19-24,5-8; round 3 both Fireballs at 29,16 killed eight minotaurs (j and i left); round 4, before the strikers were back, he came out to 27,12: NESSA and FAELAR dead, ALWYN dying, the rest fled: **loss 5** |

**What the tries show** (*seen*, one try each unless said; a second look before any ruling): (1) the box opens to
Fireballs aimed at 29,16 (d3, d5: seven or eight minotaurs a cast), and a Hold Monsters on a, b, c, e keeps it shut; (2)
once a box square is open he may walk out to the visible casters (d2, d4, d5) or stay (d3); (3) his Fear and Slow,
aimed at a visible member, take invisible members near it (d2, d5), and Fear runs the strikers ten squares off; (4) the
minotaurs swing at an invisible member beside them (ALWYN 64 to 24 in d5); (5) the strike landed only with two
strikers beside him (d3: 54 damage in three rounds), and each striker, visible once he strikes, was rayed in turn.

**Tool changes:** `tactics.py` (a blast spell, Fireball or Ice Storm, whose ordered cells give no TARGET no longer falls
back to the nearest foe: b3; it takes the doctrine's safe picks or EXITs); key-turn orders `delay` (DONE, DELAY; name his
next line) and `quit` (DONE, QUIT: the turn ends with no GUARD swing) (`field.py`, `tactics.py`). Lab `p108/memfill.py`:
a member with spells already queued opens on the queue's list; EXIT, then NO at "MEMORIZE THESE SPELLS?" drops that queue,
so give a member all his spells in one call. Pool `p108pool1` (p89_02_hall from p88n1_e88done): 26 keys, as before.

**Haste this run:** d1 NESSA in the fight at 27,14 (ALWYN only); d3 and d4 NESSA in camp (all six); d2, d5 none. Every
try reloaded: no age kept. Ages unchanged (Player 103's list): ALWYN 41 and TOMAS 41 human (middle-aged; old at 61),
GARRET 38 human (middle-aged at 41), NESSA 49 human (middle-aged; old at 61), FAELAR 200 elf (mature; middle-aged at
551), DURGIN 80 dwarf (mature; middle-aged at 151).

**Stopped** for the Lead's review (five losses at Dexam under the 18:05 answer). Start **`p2start/p108r2_door_full`** (the
band done, 4C01 = 4, rested, full).

## Player 107 (2026-12-03): Curse: Dexam under the Lead's plan: won once (g5) but the chained Zhentil fight lost; (b) at range lost four times; stopped for review

Lab `p107/` (from `p106/`). The Lead's 17:12 answer (Jeremy approved 17:21): (a) Haste on the three front fighters,
Enlarge GARRET, Hold Monster the minotaurs to wall him, swarm, DURGIN backstabs; five tries, then (b) at range, then review.

| try | how | result |
|---|---|---|
| g1 | `p106_06_dexam.plan`; NESSA's Haste **aimed at 27,14** (took GARRET, DURGIN, ALWYN only), FAELAR's Fireball on the beholder | the Fireball did nothing to him (**effect 129: immune to all magic**) and killed minotaur b: the box opened, GARRET and ALWYN stoned round 1: loss |
| g2 | Haste 27,14; FAELAR's Holds on the outer minotaurs; fighters on b and a | round 1 Slow on four (fx42); round 2 DURGIN dead, ALWYN and TOMAS stoned, GARRET feared off: loss |
| g3 | as g2, fighters on the medusa | round 1 GARRET and DURGIN dead, ALWYN and NESSA stoned: loss |
| g4 | FAELAR's Hold on the box (a, b, c, e), ALWYN's Hold Person on the medusa | round 1 DURGIN dead, TOMAS stoned: loss |
| g5 | as g4 | **Dexam won in round 3**, nobody down (medusa and minotaur a round 1; GARRET hasted through 27,14 onto him, 75 to 39 to 0); **"YOU RETRIEVE THE AMULET OF LATHANDER"** (log 265.0), then at once the Zhentil forces fight (fight 4): my blind `go`s let the doctrine run its first rounds (GARRET, ALWYN, TOMAS down) and the party was destroyed: the chain lost, nothing saved between |
| m1 | `p107_01_melee.plan` (a fourth band first: below) | a band at 3,3 on the long way round, in contact, unbuffed: their clerics held GARRET and DURGIN round 1; loss (reloaded) |
| b1 | (b): Holds on a, b, c; medusa; the front to the pocket | DURGIN dead before the first menu: loss |
| b2 | as b1 | ALWYN stoned round 1; DURGIN's ordered blow killed the medusa and the rules then struck held a (the box open); FAELAR dead, DURGIN disintegrated: loss |
| v1 | `p107_04_dexam_inv.plan` from `p107a2_door_inv` (NESSA rested with **Invisibility, 10' Radius**; Bless, Prayer, then Invisibility in camp: all six fx25) | **nobody invisible was rayed**; the bows never fired (`ready BOW` failed, below); FAELAR's DELAY came back to the doctrine (Fireball: the box broke), the beholder came to 28,13; the swarm took him to 24/75 before GARRET was disintegrated, DURGIN killed, TOMAS stoned: loss |
| v2 | `p107a3_door_bows` (bows readied in camp: shield and sword off), every order followed by `guard` twice | the bows fired (75 to 50 in four rounds); **each of his actions at range was Fear + Slow + Sleep**: GARRET, TOMAS, FAELAR feared off, everyone slowed, the box broke, the party down: loss |

**Dexam (*code*, Talonius' Curse, read only):** `cbtacts.pas` AcquireTarget: **the rays' target is random among the
members he can target** (not the nearest; Player 106's note corrected), with a clear line first; CanTarget fails on an
**invisible** member (effect 25) for the rays and his spells (relaxed 0), while melee AI (relaxed 1) still swings at
them. After each ray he keeps the target unless it fell. Distance (doubled steps: straight 2, diagonal 3, halved): 2 or
less disintegrate (save 3), 3 stone (save 1), 4 death (save 0), 5 a 2d8+1 wound; beyond 5 Fear, Slow, Sleep, once each
an action. Effect 129 (EffImmuneMagic) on him: Fireball, Hold, Stinking Cloud do nothing. A member turns visible when he
attacks or casts (fxengine AttackRoll, magic.pas). **Haste in a fight** (`magic.pas` HasteSlowLogic, gdconsts targetType
10): radius 2 (doubled distance 5 or less) round the aimed cell, caster's side, up to the caster level; on a slowed
member it only removes the Slow. Aimed at 27,14 from the opening it takes exactly GARRET, DURGIN, ALWYN. Out of combat
Haste and Invisibility, 10' Radius take the whole party (targeting 4). Curse's temple Stone to Flesh: 2000 gp, no CON
change (`temple.pas`). Dwarves' CON save bonus covers save types 2 and 4 only (not the rays).

**The room** (`p107/los.py`, distances from 28,15): the opening puts GARRET and ALWYN at 3, DURGIN and FAELAR at 4, TOMAS
and NESSA at 5. With minotaurs a, b, c (27-29,13-14) held, nothing south of row 13 can reach the party's pocket (24-26,11,
23-26,10, 22-25,9: all 5 or more, wound only). Bows: GARRET, DURGIN, FAELAR (Long Bow), NESSA darts.

**The chain:** `4C01` (Cave's Zhentil forces fights, bank 0x4B00 in Curse's SAVGAM: offset 1 + 2*(addr-0x4B00); `flags.py`
reads Pool's layout) is **3** at Dexam's door; ECL4.34 8C94 skips the fight after the Amulet when it is 4 or more. The
melee room (events 17/18, 35 % a step, half bands) is reached only by the east door at 8,7 (the long way round).

**Stopped** for the Lead's review (Requests 17:59): 8 losses at Dexam since the answer (g1-g4, b1, b2, v1, v2; g5 won
Dexam and lost the chained fight). Start **`p2start/p107a3_door_bows`** (2,10 S, camp save, full, every slot memorized,
NESSA with Invisibility, 10' Radius instead of one Slow, GARRET, DURGIN, FAELAR with bows readied, shields and swords
off) or `p106f1_door_full` (as Player 106 left it).

**Haste this run:** g1-g5 NESSA cast it at 27,14 (GARRET, DURGIN, ALWYN; g2 hasted none before the loss): every try
reloaded, no age kept; v2 none (no CAST). Ages unchanged (Player 103's list: ALWYN 41, TOMAS 41, GARRET 38, NESSA 49
humans; FAELAR 200 elf; DURGIN 80 dwarf).

**Tool faults:** `ready BOW` presses READY on the bow and logs "readied" without checking: with a shield and a sword
readied the bow stays NO (unready both first; done by hand in camp for `p107a3`); `guard` for a bow-holder is DELAY and
the returning turn goes to the doctrine (FAELAR's Fireball broke the box): name `guard` twice (DELAY, then QUIT); after an
ordered target falls, the rest of a member's attacks go to the rules, which strike held foes (name `guard` after
`attack`); a caster hit before his turn has no CAST (NESSA's v2 Haste fell to the rules); `walk` found no route into the
melee room's west door (4,9: the door is the east one). Pool p107pool1 not run (no shared tool changed).

## Player 106 (2026-12-03): Curse: rested in the Cave (the Lead's ruling); 5,2 and a Zhentil band won; Dexam lost five times (stopped for review)

Lab `p106/` (from `p105/`). The Lead's 16:15 answer: rest in the Cave as the Pit was ruled (save first, reload a lost
interruption); Haste at Dexam only after a loss without it, GARRET alone (Jeremy confirmed, 16:21).

| step | how | result |
|---|---|---|
| rest at 9,1 | camp SAVE first (`p106a2_camp_saved`), `memfill.py` each caster, FIX | a1: interrupted at once (01:05) by **12 griffons and a hasted dark elf lord**, GARRET 31/90: reloaded before anyone acted; a3: **FIX through, everyone full**, every slot memorized; ALWYN's Cure Blindness on DURGIN in camp (`p106_02_blind.plan`): `p106c1_rested` |
| 5,2 | `p106_03_to_52.plan` (Bless, Prayer in camp) | **9 minotaurs, 2 clerics, 2 high priests: won in 3 rounds** (the doctrine's round 1: two Fireballs, two clerics' Holds), DURGIN unconscious, cured: `p106d1_52won`. The pile (2 Plate Mail +2, 2 Flails +1) left: nobody could carry it |
| to 2,10 | `p106_04_to_door.plan` | e1: a **Zhentil forces band at 4,5** (straight into combat): round 1 GARRET and ALWYN dying, TOMAS and FAELAR held before any order: **loss 1**; rested to full at 5,2 (`p106e3_full52`); e3: the band again at 4,4: GARRET dying round 2, casters hit before their turns, ALWYN and TOMAS held: **loss 2**; **e5 won** (Enlarge, Bless, Prayer in camp; round 1 clerics' Holds, NESSA's and FAELAR's Fireballs on the mages and the back, Hold Monsters; 18 down, one fled), nobody dead: `p106e5_band_won`; `p106_05_door2.plan` to 2,10: `p106e6_door`; FIX there, full: **`p106f1_door_full`** |
| Dexam f1 | `p106_06_dexam.plan` (Enlarge GARRET, Bless, Prayer in camp; one step S) | 10 minotaurs, the hooded medusa (26,13, beside GARRET and DURGIN), the beholder (28,15): round 1 FAELAR dead, GARRET stoned: **loss 1** (no Haste) |
| f2 | NESSA's Haste on GARRET's cell | **Curse's Haste in a fight is an area: it took GARRET, ALWYN, TOMAS, NESSA, FAELAR**; Slay Living killed the medusa; the beholder moved to 28,13 and stoned GARRET, killed ALWYN; round 2 NESSA dead, FAELAR gone (status 8): **loss 2** (reloaded: the ages go with it) |
| f3 | no Haste; both Hold Monsters in round 1, fighters on the medusa | 5 minotaurs held, a wall before the beholder, nobody down; round 2 at GARRET's blow **the party was destroyed within 10 s** ("THE MONSTERS REJOICE", `p106f3_screen_wiped.png`; who did it not seen): **loss 3** |
| f4 | as f3 | DURGIN dead before the first menu: **loss 4** |
| f5 | as f3 | the medusa killed round 1, 3 minotaurs held; GARRET stoned round 1; FAELAR's Fireball killed 6 minotaurs; round 3 ALWYN unconscious, TOMAS held and feared, NESSA feared, the beholder 75/75: **loss 5: stopped for the Lead** |

**The beholder** (*code*, Talonius' Curse `cbtacts.pas` AttackEyeRays, read only): each action up to four rays, each
kind once, at the nearest target first: **disintegrate at distance 2 or less, stone at 3, death at 4, a 2d8+1 wound at
5**, each with a save; **beyond 5 it casts Fear (a 3-ray cone of 6 cells: fx142, seen on TOMAS and NESSA), Slow,
Sleep**; the rays never test line of sight. The medusa's gaze is reflected by an equipped item of name id 118
(magic.pas, effect 127). So the casters lose nothing by standing 6+ squares off, and a fighter beside him faces all
four rays every action.

**Stopped:** five losses at Dexam; a question for the Lead (board Requests, 17:05): Haste (area) for the front, or a
range fight. Start **`p2start/p106f1_door_full`** (2,10 S, everyone full, every slot memorized).

**Haste this run:** one cast (f2, NESSA, on GARRET's cell: five members), reloaded: no age kept. Ages unchanged
(Player 103's list).

**Tool faults:** a `campcast` runs as the heal goal (works); casters hit before their turn have no CAST (the order falls
to the rules: Curse's rule, M1); `move` orders often refused ("no walk toward"); a fled foe (status 3) kept the fight
open for rounds; the down rule stopped p106e5 after a won fight (ALWYN cured from 0: "down").
Pool p106pool1 not run (no shared tool changed).

## Player 105 (2026-12-03): Curse: the Pit's last-ditch force won (reordered party); Voonlar's hall; Zhentil Keep; the fourth bond gone; stopped in the Cave (rest question)

Lab `p105/` (from `p104/`; new: `ECL4.32-34.txt` dumps, `zk_route.md` (a route sheet for Zhentil Keep, the Shrine and
the Cave, read from ECL4.32-34 by a helper; its **[inf]** lines are inferences), `zk_map.txt`, `beholder_map.txt`).
The Lead's 14:55 answer: (a') reorder in camp, (b) Haste on GARRET only after two losses; five tries; then out, train,
Zhentil Keep.

| step | how | result |
|---|---|---|
| ORDER | by hand in camp (ALTER, ORDER: Home/End light a member, S SELECT, Home/End to the slot, P PLACE) | **the NPCs move too**: GARRET, DURGIN, ALIAS, DRAGONBAIT, ALWYN, TOMAS, NESSA, FAELAR, camp SAVE, checked in the character files: `p105a1_ordered` |
| force j1 | `p103_06_force.plan` (Bless, Prayer in camp); key turns | Fireballs 27,9 and 23,9 took 8 cultists and 2 vegepygmies, **the mounds took nothing (fire)**; Slow at 25,9 (round 2) and 26,10 (round 3) slowed all five; Slay Living killed one, a cloud made one helpless (one blow); my Confusion at 25,11 left fx35 on ALWYN and ALIAS (*seen*, not checked further); round 19 **NESSA dead** (engulfed by the last mound at 2 HP): reloaded, **loss 1** |
| j2, j3 | `p105_01_force.plan` with FAELAR's two Minor Globes for GARRET and DURGIN in camp | **tool stops, not fights**: Curse's Minor Globe is the caster's own (both went on FAELAR); plan changed |
| **force j4** | `p105_01_force.plan` (Enlarge GARRET, Bless, Prayer in camp) | round 1 as j1 (GARRET engulfed at once); round 2 NESSA's Slow at 27,9 caught four mounds; NESSA's cloud at 27,11, Slay Living (ALWYN) and blows killed them one by one; FAELAR's Slow on the fifth; **won round 10, nobody down**; 1,11, W: 0,11 W, a step W: **Alias and Dragonbait leave**, the Zhentil army takes Yulash, the overland: `p105j4_g_out`, `p105k1_overland` |
| rest | the edge of Yulash (wilderness): `refill.py`, `memfill.py`, REST, FIX | everyone full: `p105k2_rested` |
| Voonlar | `p105_02_voonlar.plan` (TRAIL, no fight) | **HALL seen** (INN STORE HALL TEMPLE BAR); **DURGIN fighter 8, NESSA magic-user 10 (Hold Monster learnt), FAELAR magic-user 9 (Hold Monster learnt)**; FAELAR's fighter 8 not offered (elf limit, STR 18/27): `p105l2_trained`. Voonlar's list: SHADOWDALE, TESHWAVE, YULASH (no Zhentil Keep) |
| to Zhentil Keep | by hand: Yulash, then ZHENTIL KEEP by TRAIL | each road: "A PATROL FROM ZHENTIL KEEP ... NOTING THE SIGILS ON YOUR ARMS, THEY LET YOU PASS": `p105m1_zk_edge` |
| Olive | `p105_03_zk_olive.plan` (n1, n2 attached) | the legless soldier at 7,2 (LET HIM GO); Olive at 10,11 YES: the Shrine at 7,14 (journal 51) |
| Dimswart | `p105_04_cell.plan` | the cell door LOCKED (PICK); "WILL YOU TAKE DIMSWART ALONG" YES: `p105n4_cell` |
| the altar | `p105_05_altar.plan` (search on; single steps) | the minions face to face: FLEE (got away); the secret door at 5,15; the altar OPEN DOOR: gas (DURGIN, FAELAR 16 each) and the pile (Wand of Paralyzation, Long Sword +2 (the Berserker one, carried, not readied), 20 Arrows +2) |
| the cell | `p105_06_back_cell.plan`; FIX, memfill (Hold Monster, NESSA's new Stinking Cloud), REST (chance 0) | full: `p105o5_cell_ready` |
| the woman | `p105_07_woman.plan`, `p105_08_woman2.plan` | 4,10: FOLLOW YES; the Cave at 5,7: Fzoul ashed by Dexam, **"THE BOND OF FZOUL FADES" (the fourth bond, by script, ECL4.34 8365)**; at once minotaurs and priests: won by the tool's tactics, nobody down: `p105p2_cave` |
| to Dexam q1 | `p105_09_to_dexam.plan` (key turns) | the placed fight at 5,2 (4 minotaurs, 4 clerics, 2 high priests): **DURGIN (38/49) dead in round 1**: reloaded, **loss 1 there** |
| q2 | DURGIN cured in camp first | a melee-room band at 7,7 (8 minotaurs, 2 clerics, 2 high priests): round 1 **GARRET 90 to 0**, FAELAR dying, NESSA held; round 2 **ALWYN dead**: reloaded, **loss 1 there** |
| q3 | Enlarge GARRET, Bless, Prayer in camp too | no melee-room fight; **two Zhentil forces bands won** (11,2: 11 fighters, 2 mages, 2 clerics, a high priest; two Fireballs, three casters' Holds; 9,1: three fighters left); DURGIN 0 (unconscious, cured in camp: `p105_10_cure.plan`): **`p105r1_cave_9_1`** (GARRET 31/90, DURGIN 15/49, most cures and Fireballs spent) |

**Stopped:** the way on (5,2's placed fight, then Dexam: 10 minotaurs, a medusa, the beholder, then a Zhentil forces
fight at once) can't be fought with what is left, and the Cave has no safe rest (ECL4.34 8482: outside the melee room a
rest is interrupted at 25 in 100 a 96-minute period, by one of five wandering bands): **a question for the Lead**
(board Requests). Minotaurs in Curse hit hard: GARRET lost 90 HP in one round to the 7,7 band.

**Haste this run:** none. Ages unchanged (Player 103's list).

**Tool faults:** a plan's `answer` choice of several words ("LET HIM GO", "PASS ON BY") is not matched: use its first
word; `campcast <MU> MINOR GLOBE OF INVULNERABILITY|<member>` ignores the target (the caster's own in Curse); `walk`
takes 'D' doors for walls (the Shrine's and the Cave's doors: single `step`s); an order whose cell is out of a spell's
range falls to the rules' aim (FAELAR's cloud from 30,14 to 27,11, j1); a member hit before his turn has no CAST
(the order falls to the rules); a bare `guard` loop let GARRET chase fleeing foes across the field (q3).
Pool p105pool1 not run (no shared tool changed).

## Player 104 (2026-12-03): Curse: the Pit's last-ditch force, the Lead's plan (a) lost twice (losses 4 and 5); stopped for review

Lab `p104/` (from `p103/`, nothing new). The Lead's 14:45 answer: (a) the two Fireballs four rows ahead, FAELAR's two
Minor Globes on the clerics, Slow aimed at the squares in front; two more tries (h1-h3 count as losses 1-3).

| try | orders (key turns, `p103g4_force_door`, `p103_06_force.plan`) | result |
|---|---|---|
| i1 (seed 10410001) | round 1 as h3: NESSA Fireball 27,9, FAELAR Fireball 23,9, ALWYN and TOMAS Hold Person on row 12, GARRET attack 26,12 | **FAELAR held before his turn** (his Fireball never cast); after NESSA's Fireball (8 foes down) GARRET 90 to 0 and NESSA engulfed (fx13, no CAST on her menu: her round-2 Slow fell to the rules); round 2 ALWYN's Dispel Magic at 28,14 freed nobody; round 3 **TOMAS dying**: reloaded, **loss 4** |
| i2 (seed 10410002) | the same | both Fireballs went off (9 foes down, the party untouched: 433 HP before and after); FAELAR held after; **mounds t and q reached row 12 in round 1 and dropped ALWYN and TOMAS (both dying) before their turns**: reloaded, **loss 5: stopped** (Requests) |

**Why it loses** (*seen*, i1 and i2 fields `f01_r02`): the mounds start 3-5 rows off and close in round 1 (6 squares),
so Slow (casting time) can't catch them before they reach the front row, and the front row is **ALWYN, TOMAS, GARRET,
NESSA**: the fight places the party in list order, members 1-4 in the row in front (*code*: Talonius' Curse
combatst.pas PlaceAllCreatures walks the party list in order; *seen*: h3, i1, i2 the same cells). The Globes never got
cast (FAELAR held both times). **QUIT** on the combat menu only ends a member's actions (combat.pas DoneMenu): no way
out of the fight. The fight's flag 4C2D is set before COMBAT (ECL3.17 9259), so the force comes once.

**Haste this run:** none. Ages as at Player 103's end (no change).

Pool p104pool1 not run (no shared tool changed).

## Player 103 (2026-12-03): Curse: Mogion's altar won (try c4, nobody dead); the cache; stopped at the Pit's last-ditch force

Lab `p103/` (from `p102/`; new: `fx.sh` (a field's figures with all their effects, and the ground), `att.sh` (attach a
plan to the running game: `player.py attach`, no boot), `hand17.plan`; `refill.py`'s target is the altar's loadout).
The Lead's 12:52 answer: rest out of the Pit, back fully memorized, door buffs, the doctrine for fight 1, the Cluebook's
list for the bits; five tries. Changed on the board before the try (12:52, 13:20): **the Pit seals behind the party**
(ECL3.17 8143), so the rest is on level 2's room square 13,6 with the save reloaded on fanatics; no Hold Monster in any
grimoire; **NESSA's Slow on the mounds** (Talonius' Curse: no save).

| step | how | result |
|---|---|---|
| rest | `p103_01_rest` (13,6), memfill, REST, camp SAVE, FIX | a1's FIX drew the fanatics (reloaded); a2 rested, FIX: `p2start/p103b2_fixed` (every slot, everyone full) |
| the altar, c1 | `p103_02_mogion` (the Ice Storm wand to FAELAR; Bless, Prayer, Haste, Enlarge GARRET in camp) | round 2 a mound came 3 squares and engulfed GARRET (82 to 0) before any cloud reached (range 3): **reloaded, nobody dead** |
| c2 | round 1 NESSA's Slow at 21,8 | only 2 mounds and Mogion slowed (the rest had moved); GARRET walked to the cultists, engulfed by unslowed a, **dead** (status 6): **loss 1** |
| c3 | Slow round 1, FAELAR's Slow round 2 | 4 of 5 slowed; GARRET stepped out of contact with three foes to reach Mogion: 71 to 0 by free blows: **reloaded, nobody dead** |
| **c4** | the same, nobody walks into contact | **all five slowed by round 2**; clouds and blows on the slowed mounds (a slowed mound has one attack: no engulf); **fight 1 won round 10, nobody down but TOMAS at 2**; Mogion dead; CONTINUE rounds for cures, Bless, Prayer |
| the bits | Confusion, the Defoliation wand, Slay Living, Magic Missiles | **ALWYN's Slay Living took bit a (139) at once**; c engulfed GARRET, DURGIN, TOMAS, FAELAR in turn (all unconscious, none dead), killed by the wand and blows; b hurt to 53 **fled: won**, `p2start/p103c4_d_mogion_won` |
| heal | the altar (12,3) and 12,0, room squares: REST, FIX with the save first | all full, all memorized: `p103d4_ready`, `p103f1_out_ready` |
| the cache | `p103_03_cache` (SEARCH on; two bands: mounds, 14 vegepygmies) | **the cache at 12,0** (journal 20, gems shared, Gloves +2 to FAELAR, a Clrc Scroll to ALIAS; a Deck left: Tool faults): `p103e3_e_cache` |
| out | `p103_04_out` (stairs up), `p103_05_exit` (to 1,13: vegepygmies at 3,9, the slugs EVADEd) | `p103g4_force_door` (level 1, 1,13 W, rested) |
| the last-ditch force | `p103_06_force` (Bless, Prayer in camp; key turns every round) | 0,12 (ECL3.17 9249): 10 cultists in contact, 5 large vegepygmies, 5 mounds. h1 TOMAS dying, two held in round 1; h2, h3 **Fireballs at row 9 (27,9 and 23,9) took 7 cultists and most vegepygmies in round 1 without touching row 13**, but the cultists' Holds held 2-3 a round, Slow aimed at the mounds went off after they moved: **reloaded each time, nobody dead; stopped for review** |

**Haste this run** (the Lead's 13:06 P7): one cast kept, NESSA's in camp at the altar's door in c4 (c1-c3's were reloaded
away): all eight aged a year (`p103b2_fixed` to `p103c4_d_mogion_won`). Ages now (race; Talonius' Curse ageThresholds,
read only): ALWYN 41 and TOMAS 41 human (**middle-aged since this Haste**; old at 61), GARRET 38 human (middle-aged at 41),
NESSA 49 human (middle-aged; old at 61), FAELAR 200 elf (mature; middle-aged at 551), DURGIN 80 dwarf (mature; middle-aged
at 151), ALIAS 8, DRAGONBAIT 24 (NPCs). *code*: Curse changes abilities by age only at character creation (chargen.pas);
in play the years only count (gametime.pas, EffHasted "ages").

**Learnt** (curse.md Inbox): the Pit is sealed until Moander dies; Slow has no save (radius 2, caster level of foes) and
a slowed mound never engulfed, but its casting time lets them walk out: aim where they will be; Slay Living kills a bit;
the last bit flees when hurt; after Moander the way out (level 1's 0,11 facing W) crosses the last-ditch force at 0,12.

**Tool faults:** `stoprun.sh` ends with `orig.py stop`, which stops DOSBox too (p103g1's unsaved progress lost: use it only
on boot runs); a `move` order routes round blocked squares (fallen figures, clouds, members) and can end far off (NESSA
into the south room, c4); the Ice Storm wand's USE fails on FAELAR's long item list ("no single lit row") after the tool
unreadies his shield; the treasure TAKE named the cache's Deck but took the Gloves (the Deck stayed); key turns `r1 contact`
fire only in a run's first fight; with `keyturns every` the hasted party's turns make a "round" end at ALWYN's menu.
Pool p103pool1 not rerun (no shared tool changed).

## Player 102 (2026-12-03): Curse: Mogion's altar, try 5 lost (the fifth loss); stopped for review

Lab `p102/` (from `p101/`). The Lead's 11:28 answer: (a) once from `p101s4_altar_order`; if lost, stop and leave the
door save for Combat's arena.

**The kit at the door** (cons.py, item byte 60 = charges, 61 = the spell): NESSA's Wand of Defoliation **89 charges**
(spell 98), Wand of Fireballs 12, Wand of Ice Storm 15; FAELAR's Wand of Lightning 12; ALWYN's Necklace of Missiles 7;
TOMAS carries three MU scrolls from the Helm's pile (spells 92/55/81, 53/54/51, 82/92/49; unread: no Read Magic). The
Defoliation wand needn't be saved for the bits. **The FIX at 13,6 was skipped**: only ALWYN was short (50/64) and a
fanatic interruption there is a wipe; s6 had started from the same state (the walk is `p102a1`, harmless).

| round | orders (key turns, `p102s5`, seed 10210005, `p101_17_mogion.plan`) | result |
|---|---|---|
| 1 | NESSA Fireball 21,6 and 18,6; FAELAR Fireball 20,6, Minor Globe; the rest guard | cultists g h i l dead; Mogion 29/60 came beside ALWYN and GARRET; mound b at 24,11 |
| 2 | Holds on Mogion and the two cultists, NESSA's MMs on Mogion, GARRET attack Mogion | Mogion 8; cultist j held; **mound b reached GARRET: 79 to 0 (engulfed) before his turn** |
| 3 | MM and Spiritual Hammer on Mogion, ALWYN's Cure Serious on GARRET | **Mogion dead**; mound b sits on GARRET's square |
| 4-5 | Defoliation on b, ALWYN, TOMAS, DURGIN attack b | b dead; **ALWYN 7 (engulfed: fx13, no MOVE on her menu), TOMAS 13** |
| 6 | ALWYN and TOMAS to step back two squares and heal | ALWYN had no MOVE (the rules cast a cure); TOMAS fell to a blow as he stepped |
| 7 | Defoliation on e, ALWYN's Cure Serious on herself | **ALWYN down: GARRET, TOMAS, ALWYN out**, mounds a 48, c 65, d 62, e 23 standing, the bits (420 HP) still to come: **lost, stopped** |

**Learnt** (curse.md Inbox): **a shambling mound engulfs when both its attacks hit** (*code*: Talonius' Curse
`cbtacts.pas` AttackEngulf / AttackClawRake, read only; *seen*: p102s5 GARRET 79 to 0 in one round, ALWYN fx13 and no
MOVE): the victim is immobile and takes two 2d8 blows "as from behind" each of the mound's turns until it drops (then
it's let go), and suffocates when effect 13's 2d4 count runs out. So nobody may stand where a mound can reach: the
fighters' "guard" in front of the mounds is what loses this fight (s6, s5); one wand use a round, even Hasted.

**Tool faults:** the log names a Wand of Defoliation's use "MAGIC MISSILE" (the zap is right: b 53 to 23); a second
`use` line in the same round is never used.

## Player 101 (2026-12-03): Curse: out of the tower, Essembra's hall, the items named, Yulash won, the Pit to Mogion's door; stopped for review

Lab `p101/` (from `p100/`; new: `rollkt.sh` starts key-turn tries until a random band's size is small enough, `stoprun.sh`
stops a run's player.py by pid, `yulash_map.txt`, `pit1_map.txt`, ECL3.16-3.18 dumps). The Lead's 09:18 answer: rest
on the roof or courtyard, out to the overland, train at the next hall, identify at the next town, then the next bond
(stop at its end or any death).

| step | how | result |
|---|---|---|
| rest | the courtyard (4,13), FIX | `p2start/p101h1_rested` |
| out | 7,15 facing E (ECL5.51 87D7: the wall bump), WILDERNESS, DEPART | Hap's edge: `p101a1_hap_edge` |
| Hap's road | `p101_01_essembra` | **the Dracolich** (ECL1.80 93E9: once the Helm is taken, 4C62): the rules sent GARRET alone (`advance`), he dropped (not dead); the party QUIT the fight (no XP, 4C62 set); the bridge's old man on the way (9AA4: any answer passes, the wheel patched to A) |
| Essembra | the hall by hand | **ALWYN, TOMAS cleric 9, GARRET fighter 9, DURGIN thief 9**; FAELAR short of MU 9 |
| the items | the store's ID (200 gp each; POOL first: a member's purse alone can't pay) | **Wand of Fireballs, Wand of Ice Storm, Ring of Wizardry (on NESSA), Robe of Powerlessness (sold, 500), Ring of Protection +3 and Bracers AC 2 (readied on NESSA, AC -1), Quarter Staff +2, Gauntlets of Dexterity, GARRET's spare Long Sword +2 Dragon Slayer and readied Long Sword +3 Frost Brand**; Bracers AC 4 sold (9,000); the Ioun Stone Scarlet and Blue keeps its colour name: not readied. `p101c1_essembra_trained` |
| the Stone, Hillsfar | `p101_02_hillsfar` | "SEEK GREEN TO THE NORTHWEST"; Fire Knives disguised as fighters won: `p101d2_hillsfar_ready` (rested, memorized) |
| the Hillsfar-Yulash road | `p101_03_yulash` / `_04_yulash_kt` | **the Red Plume patrol** (ECL1.81 9AAF: 12 fighters L5 while the Zhentrim bond holds, 4C5A = 0; every pass): p101e1 **wiped** (the rules: one Fireball by round 5); p101e2 won (DURGIN down): `p101e2_yulash_edge` |
| Yulash: the commander | `p101_05_enter`, `p101_06_spies` | ASK PERMISSION, PARLAY, GO WITH GUARDS; the spies (8363: a cleric, 8 fighters L?, 2 mages, all in contact at round 1): g1 ALWYN dead, g2 DURGIN and GARRET dead; **g3 won, nobody dead** (Protection from Evil on the front fighters, Bless, Prayer, Haste, ALTER ORDER DURGIN GARRET ALWYN NESSA TOMAS FAELAR, the rear casters' Holds on the four touching slot 2); the commander: NICE, "**I SEE YOU HAVE ONE OF THE SWANMAYS WITH YOU**", pleased (journal 22): `p101g3_f_spies_won` |
| the barracks, the bone wand | `p101_07`, `_08*` | a street band of Zhentrim marauders **wiped** the party (i3); `rollkt.sh` for a mound roll of 2 (8EBB: 2-6); **won, nobody down: the Wand of Defoliation (NESSA), the Wand of Lightning (FAELAR)**: `p101j_i_wands`; rested in the barracks: `p101k3_barracks_ready` |
| the Pit level 1 | `p101_10_pit`, `_11_alias`, `_12_stairs` | in (11,0 N: the ceiling falls); **Alias and Dragonbait joined** (1,4: PARLAY, TELL HER YOUR STORY, YES); round every band to the stairs (7,14): `p101n2_level2`. The KAHEE force left (region 15 on level 1) |
| level 2: the slug | `p101_13`, `_14_slug` | the dead Zhentrim (journal 46), Alias' tattoo (TELL TRUTH); 1 giant slug and 8 cultists at 12,10: p1 won with three down (no cure left, no rest: reloaded); **p2 won, nobody down** (PfE, Bless, Prayer, Haste; MM on the slug, Holds): `p101p2_p_slug_won` |
| Mogion | `p101_16`, `_17_mogion` (from `p101r1_r_altar_door` 12,4, and `p101s4_altar_order`: ALWYN TOMAS GARRET NESSA FAELAR DURGIN) | 975D: Mogion (60 HP), 6 cultists, 5 mounds; then at once 984B: **three bits of Moander, 140 HP each, 4x4**. s2 DURGIN dead (round 3); s3 a replay that wasn't exact, lost; s5 Mogion's Holds failed, GARRET walked into three mounds; **s6 Mogion won** (round 1 Fireballs on the clustered row: 4 cultists, round 2 three Holds and MMs: Mogion held, killed round 4; the Wand of Defoliation on the mounds) **but three members down when the bits came: lost**. **Stopped: Requests** |
| a rest before Mogion | `p101_18_rest` | 13,6 (a room square): FIX went through; the REST drew the fanatics (10 cultists): **wiped** (their Holds) |

**Learnt** (curse.md Inbox): Pit level 2 rests only on "room" squares (GEO info bit 7: a 20 chance; corridors 100;
ECL3.17 84F6, 3.18 8066), and an interruption is 5-10 cultists who Hold; a magic-user hit before her turn loses CAST
from her menu (seen: ALWYN's menu without CAST after a blow); the Wand of Defoliation fires (range 3) and hurts a mound
or a bit (seen: 40 to 11 with blows); Minor Globe isn't on the camp CAST list (FAELAR, twice): Player 100's open point.

**Tool faults** (open): orders aimed at a 2x2 or larger figure (`shoot`, a spell's cells) find no TARGET at the figure's
listed cell (MANUAL), and fall to the rules' aim; a replay with the same seed and the same orders files diverged in
round 3 (p101s3); `keyturns` now runs on Curse's overland (plans.SETTINGS); seq answers fire once (a repeated menu
needs a word answer). Pool p101pool1: 26 keys.

## Player 100 (2026-12-03): Curse: Dracandros won (try 4 of 5), the Helm and his pile taken; stopped for review

Lab `p100/` (from `p99/`; `cons.py` lists each member's scrolls, potions and wands with their raw bytes 44-62). The
Lead's 08:20 answer: (b) then (a), Protection from Evil on the clerics, every consumable listed and planned (a boss).

**The kit** (item affects 60-62 read against Talonius' Curse spell ids, read only): GARRET's MU scroll = Minor Globe,
Cloudkill, **Hold Monsters** (88 / 91 / 94); GARRET's Dust = **Dust of Disappearance** (63); his two Scrolls =
protection from breath (95) and from paralysis (96); NESSA's cleric scroll = Raise Dead, Flame Strike, Curse (75 / 74 /
2); potions: ALWYN Giant Strength (59), DURGIN Invisibility (97) and Healing (99), FAELAR Speed (57); NESSA's one-spell
scroll = Magic Missile; TOMAS's Ioun Stone Pale Blue left unreadied (Strength: his 18/00 is kept from Pool).
**A magic-user scroll lists its spells only to a reader with Read Magic on** (*code*: Talonius' `AddScrollSpells` clears
the scroll's unid byte, item offset 53, when the reader has effect 16; *seen*: NESSA's USE in p100a2 went straight back
to the items page; the byte went 06 -> 00 when FAELAR opened SCRIBE with Read Magic on). Read Magic is camp-only and
NESSA's level-1 slots are all combat spells, so: the scroll to FAELAR, his free level-1 slot memorized with Read Magic
(4C1A = 5 at the door: no more patrols, a 4h15 rest undisturbed), cast, SCRIBE opened (identified for good), the scroll
back to NESSA, readied, Shield memorized again: **`p2start/p100k4_door_rm`** (by hand; plans `p100_00_door_kit`,
`p100_00b_read_magic`). The plan's `trade` of a readied item failed ("Must be unreadied"): unready first.

**New key-turn orders** (field.py, tactics.py): `<MEMBER> scroll <SPELL> [at cells]` (a readied scroll's spell),
`<MEMBER> ready <ITEM>` (READY mid-fight, the turn kept), `<MEMBER> shoot x,y` (a readied bow's AIM at that figure, a
helpless one too; not yet used in a fight). `loot.OP_NOTAKE=<words>` (opt-in): items holding a word are never taken.

| try | seed | plan | result |
|---|---|---|---|
| p100a1 | 10010001 | kill box, GARRET's Dust in round 1 | an efreet beside GARRET before anyone moved; FAELAR dead in round 1 (after his cloud); the Dust: on GARRET only (he had walked away from the others): he fell in round 2 anyway (cause unfilmed) |
| p100a2 | 10010002 | kill box; NESSA's Hold Monsters from the gap | the scroll unreadable (no Read Magic: above); GARRET, who acted last, caught south of the wall among five: lost |
| p100t3 | 10010003 | kill box, clerics behind (ALWYN 26,8; TOMAS 25,7) | GARRET acted last in round 1, knocked out at 28,12 before his turn; the box killed one efreet, but a drow came round through 23,9 to NESSA; DURGIN down in round 4: lost |
| **p100t4** | 10010004 | **in place**: round 1 GARRET's Dust and FAELAR's Minor Globe, the rest guard; round 2 NESSA's Hold Monsters on four efreeti (one held), FAELAR's cloud | **won, nobody down, 11 rounds**: clouds and Hold made the efreeti helpless, one blow each (rounds 2-7); the drow by blows and Hold Person; Dracandros (who never struck us) by one Ice Storm from 33,20 (round 11) |

p100t4 replayed exactly twice (the same seed, its orders files copied first): p100t4r (`default treasure take`,
`OP_NOTAKE=DROW`) took the Helm pile's items but none of the gems or jewellery, and missed Dracandros' own items on the
first screen (the light never moved past the 23-row list, and ALWYN, the taker, already held 16 items: the limit);
p100t4s (`p100_01b_dracandros_stop.plan`, `default treasure stop`) by hand: **the first screen** (the fight's drop):
NESSA took the Ring (+3), the Bracers (+8) and the Quarter Staff (+2), ALWYN 8 gems; the drow gear, short bows,
shields and 24 arrows left; **the Helm's pile** ("EACH CHARACTER RECEIVES 9575 EXPERIENCE POINTS" on finding): DURGIN 25
gems and 18 jewellery, TOMAS 2 wands (+5, +6), the Ring (+10), the Ioun Stone Scarlet and Blue, the Robe (cursed by
curse.md's list: never ready it) and 3 MU scrolls. 4C59 = 4C60 = 1 (the Helm). **`p2start/p100t4h_helm_taken`**
(5:51 4,13, camp; GARRET 34/79, DURGIN 35/45, the rest near full). The Sphere: left.

**Learnt** (curse.md Inbox): Dracandros carries effect 54 (cold damage doubled), 138 (lasting invisibility), 143
(melee hitters zapped), 41 (nonmagical weapons miss) (*code*, Talonius' effect handlers): Ice Storm is the answer;
**the Dust of Disappearance covers its user and the members beside him** (p100t4: GARRET, ALWYN, FAELAR fx71; NESSA two
squares off not; p100a1: GARRET alone), but GARRET still lost 26 HP in p100t4 rounds 2-4 while carrying it (what hit him
unfilmed: open); Hold Monsters from a scroll held one of four efreeti (the rest saved);
whoever acts last in round 1 is caught in any walk (three tries of three): fight in place. **Open:** p100a3 the loaded
game's camp CAST list had no Minor Globe for FAELAR although his save file holds two (one screen); ALWYN's Giant
Strength potion: READY gave "NO POTION" and nothing was drunk (one look).

## Player 99 (2026-12-03): Curse: what hit GARRET, the door fight's ECL, five more Dracandros tries; stopped for review

Lab `p99/` (copied from `p98/`; new: `kt.sh <run> <seed> [start]` starts a key-turn try in the background, `wr.sh <run>
<round>` waits for a round's field and prints it). The Lead's 07:44 answer: (c) then (a).

**(c) What struck GARRET at 24,9 in p98a5: Dracandros' Magic Missile.** p98a5 replayed with its seed (98010005) and its
orders files (run p99g1; the same HP, round for round: the replay is exact) and filmed (`/tmp/p99film/g1.mkv`, 10 fps;
the frames kept in lab `logs/p99film/`): round 2 (film ~62.8 s) "GARRET TAKES 19 POINTS OF DAMAGE FROM MAGIC" after
"SPELL: MAGIC MISSILE" from Dracandros at 37,23, who had cast Fire Shield on himself the turn before; round 3 (~78.8 s)
the same, 24 points. Two looks, two rounds. The field's 2-square cells were right (Talonius' Curse `combatIconOffsets`
size 2: the cell and the one south). A second film (p99g2, the replay of p99a2) shows his **Lightning Bolt**: GARRET
19, then FAELAR 39 on the bounce (dead) (~97.5-99 s). His sight reaches through the gap to its north-west (23,9, 24,8,
24,9 were struck), not to the cells east of it (25,8, 26,7-9 never were).

**The ECL: the efreeti don't leave.** ECL5.51 8F6C-8F8A: CLEAR_MON, LOAD_MON 58 (Dracandros) x1, 52 (efreeti) x6, 49
(drow) x4, one COMBAT; if the party fled ([7EC7] > 128) the same fight again; then the Helm (4C59, 4C60) and the pile
(TREASURE 25 gems, 18 jewellery, item 49). Nothing ends the fight when he dies; it's won when all eleven are down or
gone.

**Party order changed** (a camp ALTER / ORDER, nothing else): `p2start/p99o1_door_order` = ALWYN, TOMAS, GARRET,
NESSA, DURGIN, FAELAR (was ALWYN, GARRET, TOMAS, DURGIN, FAELAR, NESSA), so GARRET, not TOMAS, takes the front corner
28,12 (the start's cells follow the order: slots 1-6 at 27,12, 26,12, 28,12, 26,11, 25,11, 27,11) and both magic-users
stand where their clouds reach the front.

| try | seed | plan | result |
|---|---|---|---|
| p99a1 | 99010001 | in place (old order), clouds on the three beside us | FAELAR's cloud refused (28,13 out of range from 25,11); TOMAS dead, NESSA dying in round 2 |
| p99a2 | 99010002 | in place (new order) | efreeti c, e, f dead by round 3 (clouds, blows); Dracandros' Lightning Bolt killed FAELAR in round 3 |
| p99a3 | 99010003 | north of the wall | NESSA's cloud on the gap laid before ALWYN and FAELAR were through: both cut off south, lost by round 3 |
| p99a4 | 99010004 | north: GARRET 23,9, ALWYN 26,9, DURGIN 24,8, TOMAS 25,8, casters 25,7 / 26,7 | all through; efreet f killed in the gap, but ALWYN at 26,9 was the only one beside the gap: each efreet there struck her alone: dying in round 4 |
| p99a5 | 99010005 | north, a kill box: nobody beside the gap; GARRET 24,8, ALWYN 25,8, TOMAS 26,8, DURGIN 24,7, FAELAR 25,7, NESSA 26,7; a cloud on the mouth (24,9) | **best: three efreeti and three drow dead by round 7**; but ALWYN (11) and TOMAS (17) were caught in round 1's walk, both down by round 6; round 8: GARRET 11 beside a woken efreet: stopped |

**Learnt** (curse.md Inbox): Dracandros casts Magic Missile (19-24) and Lightning Bolt (bounces) at anyone in his sight
from 37,23; **Magic Missile does nothing to him** (p99a2 61.7 s: NESSA's at figure 7, 32/32 after; one look); the spell
range counts a diagonal step as a half (25,11 to 28,13 refused at range 3; 26,7 to 24,9 taken); **a 2-square efreet
can't stand where its south cell is wall**, so north of the wall it can only be in the mouth (24-25,9-10); members
beside the gap itself (23,9, 26,9) are struck by whatever waits in it, members one row back (row 8) only by what comes
into the mouth, where three can strike back; a cloud laid on the gap closes it to our own walkers too. **Open (tools):**
p99a4 152.1 s, TOMAS's Cure Serious Wounds went from CHOOSE SPELL straight to the next figure's turn with no aim screen,
and nobody was healed (one look); Cure Light Wounds aimed normally (195.6 s).

## Player 98 (2026-12-03): Curse: Dracandros by key turns, five losses; stopped for the Lead's review

Lab `p98/` (copied from `p97/`). Unattended; the Lead's 07:20 answer (Jeremy agreed 07:31): key turns, the Player
orders every round, up to five tries, the Sphere left. Plan `p98_01_dracandros_kt.plan` (the door spells, `keyturns on
every`, no advance list) from `p97o1_o_dracandros_door`; each round's field and orders in `logs/p98a<n>.field/`.

**Tool change:** an orders file may name a member twice or more: the second line is his order at his next menu (the
rest of the turn after a move, a hasted second turn); before, that menu fell to the doctrine (p98a1: FAELAR's ordered
move, then the doctrine's Fireball; p98a3: NESSA's Ice Storm at round 1's end). Pool still behaves (p98pool1: 26 keys).

| try | plan of the round 1 orders | result |
|---|---|---|
| p98a1 | one efreet beside us at the start: NESSA's cloud on it, TOMAS's blow | **the held efreet (55 HP) died to TOMAS's one blow**; the other five reached us in round 1; NESSA dead, TOMAS down: reloaded at round 2 |
| p98a2 | all far: the party north through the gap (24-25,10) | TOMAS, last to act, caught at 28,12 and dying; the north room sees nothing south but the gap; GARRET out alone at 30 HP: reloaded at round 3 |
| p98a3 | three beside us at the start: clouds on them, blows on the held | **all six efreeti and one drow killed by round 5**; GARRET's ordered attacks walked him round to 31,14 among the drow: dead in round 5 |
| p98a4 | all far: two clouds laid first on the east approach | FAELAR, struck before her turn, had no CAST in rounds 1 and 2; TOMAS and FAELAR dead in round 2 |
| p98a5 | all far: the gap fortress (fighters 24,9 / 25,9, casters 24,7 / 25,7, a cloud on the gap) | ALWYN, last to act, caught at 27,12 and dead in round 4; the cloud held two efreeti in the gap's mouth (the gap plugged), out of the blockers' reach |

**Learnt** (curse.md Inbox): a clouded (helpless) efreet dies to one blow; the efreeti reach any member still south of
the wall in round 1; a caster struck before his turn has no CAST that round (a4 rounds 1 and 2); after a MOVE the
menu has no CAST (a3 round 5, NESSA); an ordered `attack` walks the route to any cell beside the target, however far
(a3: GARRET from 26,12 to 31,14). **Open:** GARRET at 24,9 in p98a5 lost 17-24 HP a round in rounds 2-3 with no figure
beside him by the field (log 60.1, 86.1, 172.2 s): either a size-2 figure's cells are read wrong (the field draws them
x,y and x,y+1) or something strikes past the wall; not yet looked at in a film.

## Player 97 (2026-12-03): Curse: the Wizard's Tower to Dracandros' door; five losses there, stopped for the Lead

Lab `p97/` (copied from `p96/`; new: `waitend.py` (polls a run's log for `END `: a foreground `sleep` is refused),
`face.py` (turn to N/E/S/W, then keys), `toroof.sh` (level 4's stairs up to the roof, FIX, memorize), `ecl551.txt`,
`tower_map.txt`; `refill.py` knows Protection from Evil and Cure Serious Wounds). Unattended (the Lead's 05:22 answers:
the barracks left, find why no Fireball; SURRENDER YES; banded mail back on GARRET).

**Why no Fireball in the elf barracks** (*code*): a tool fault: the doctrine's core ranked a Stinking Cloud on the one
drow touching DURGIN (tier 3, +1 in contact) above a Fireball on ten (236 HP). Fixed (a blast taking 4+ big awake foes
ranks first; `doctrine_tests` 10, the round rebuilt as `logs/p96b2.field/f01_r01.json`).

**The tower (ECL5.51, GEO5 block 51)**: four levels and the roof on one 16x16 map (the Cluebook p.17-18): the roof
0-3,0-3; level 4 x 4-9 y 0-4; level 3 x 9-14 y 0-5; level 2 x 9-15 y 6-12; level 1 x 0-7 y 5-12 and the courtyard
y 13-15. Region numbers are the GEO events (geomap's hex: 0x0a = 10). **Stairs fire on pressing forward against the
stair wall** (not on stepping in), facing the 9C81 table's way (0-3 = N E S W): the roof 3,1 N (down), level 4 8,0 S
(up), 5,4 W (down), level 3 9,5 E (up), 14,1 N (down), level 2 14,6 S (up), 9,12 W (down), level 1 0,12 E (up); a
plan does it with `walk` onto the square then `keys stairs up` (and `answer THE STAIRS LEAD|YES`). **The stair events
fire going down**, at the square arrived on: Burly (the roof's stairs down), the note (14,1 down: NO; reading it is the
magic-user's level x 5 %), the spike trap (9,12 down: 3d6 each, 16 seen). Rest: the roof and the courtyard only, and
anywhere once 4C1A passes 4 (five patrols; ECL 9A28: then no more patrols) until Dracandros dies or the bedroom (18) is
looted (it sets 4C1A to 0). The way down crosses the owl bears at 14,2 (17), the wyverns at 4,10/5,11 (15) and
Dracandros at 4,13 (10): **the courtyard and the exit (7,15) only through Dracandros' square**.

| step | how | result |
|---|---|---|
| the lair | `p97_01_surrender.plan` (GARRET's banded mail on; Resist Fire on GARRET, Bless, Prayer, Haste); SURRENDER YES; the roof's menu ATTACK WIZARD by hand | `p97a1_a_lair_door_banded`; the dragons leave; Dracandros' patrol (an efreet, 2 drow, a mage) **won, nobody down** (`p97_02_roof`): `p97b1_b_roof_won` |
| Burly (the dark elf lord, L12, 108 HP) | the roof's stairs down, spells on the roof | p97d1: won, two dead (the gate called him "weapons": NESSA guarded all fight; fixed); **p97d3 won, nobody down**: `p97d3_d_burly_won` |
| the wyverns at 6,0 (region 16) | `p97_06`, `p97_08` (Protection from Evil on DURGIN) | **four losses** (DURGIN or TOMAS stung dead each try; DURGIN also walked out alone: fixed); **left** (no key item) |
| five patrols | `p97_10_patrol.plan` by the roof's stairs (SEARCH on), `toroof.sh` between | efreet bands, armoured drow, salamanders: all won; 4C1A = 5 |
| the owl bears at 14,2 | `p97_12`, `p97_13` | p97j1 a wipe; **p97j2 won, nobody down**: `p97j2_j_owlbears_won` |
| the egg | `p97_14_egg`, `p97_15_egg2` (the note NO; forward, reach in, take it) | **4C65 = 1** (Silk's pay at the cave's 6,15); the spikes 16 each: `p97k2_k_l1` |
| the wyverns at 4,10 (region 15) | `p97_16`, `p97_17` | five losses (FAELAR and DURGIN die each time: the weakest poison saves, in the front three); **ALTER ORDER (ALWYN, GARRET, TOMAS in front; DURGIN, FAELAR, NESSA behind): `p97_18` won at once, nobody down**: `p97m2_l_wyverns_won` |
| Dracandros (4,13: 6 efreeti L10 55 HP, 4 drow, him L11 32 HP behind a Minor Globe) | the drow gear dropped (`p97_19_drop`); `p97_20`, `p97_21` from `p97o1_o_dracandros_door` | **five losses** (three wipes): the efreeti hit for 20+ a blow; Stinking Cloud holds them; Fireball doesn't hurt them (the doctrine counted them: fixed), nor him behind the globe (fixed, with Magic Missile and Hold Person); Ice Storm added. **Stopped: Requests** |

XP at Dracandros' door (`p97o1_o_dracandros_door`, 4,12, everyone full): GARRET 270,661, TOMAS 216,933, ALWYN 211,800,
NESSA 196,933, FAELAR 120,663, DURGIN 112,720. Flags: 4C1A = 5, 4C65 = 1 (the egg), 4C00 = 1 (Burly).

**Tool changes:** the gate counts Curse's named and leader foes and any foe of level 10+ as special; the doctrine holds
back fighters not on the plan's `advance` list (no far walk out; tactics.ADVANCE_SET), ranks a big Fireball first,
leaves fire-immune foes out of a Fireball (`FIRE_IMMUNE`), leaves a Minor Globe's foes out of the level 1-3 spells
(`GLOBED`), casts Ice Storm (`icestorm_aim`: an enemy caster inside counts twice). Pool still behaves (p97pool1: 26 keys).

**Open:** Dracandros (Requests); the Sphere (12 at 7,2: one magic-user, a random walk at about 35% a step, lost at
4 net steps: the member is gone for good; won at 4: the chests, ~78,880; SURRENDER any round costs items and money:
Requests); the wyverns at 6,0, the second owl bears (14), the bedroom (18) and Burly's Plate Mail +3 left; ALWYN's
first-level slot holds Cause Light Wounds (a memorize misfire) instead of Protection from Evil.

## Player 96 (2026-12-03): Curse: the Cave of the Dracolich by the Cluebook's path; stopped at Crimdrac's lair

Lab `p96/` (copied from `p95/`; new: `where.py` (square, facing, area), `fixloop.sh` (ENCAMP, FIX until full, an
interrupting patrol fled), `memrest.sh` (refill.py's lists memorized, REST; again after an interruption: it clears the
queue), `cask.py` (one cask, GARRET going); `refill.py`'s FAELAR list now has Haste and two Minor Globes). Unattended
(the Lead's review 17:05: keep the training, go on from `p95m1_m1_cave_door`; stop at the tower's door or any death).
**The cave (ECL5.50) on GEO5 block 50, columns 6-15** (the Cluebook's map p.15 at x + 6): walks need `avoid` lists (the
event squares 3 and 4 by Silk's room block every route otherwise): `walk x,y avoid 6,7,8,10,11,12,13,14,15`.

| step | how | result |
|---|---|---|
| Silk | `p96_01_silk.plan` (SEARCH on: the arrows at 14,5 and 13,5); the guards at 14,7 YES; Silk at 15,8 | **ALWYN wears Silk's mark** (the first healthy woman in party order; 4C61 = 1); FIX and REST at 15,8, nobody came |
| the elf barracks (14,2: a locked door from 13,2 E; 12 dark elf fighters, 40,236) | `p96_02`/`03` (no door spells), `p96_04_barracks2.plan` (Bless, Prayer, Haste in camp; PICK, BASH when the pick fails) | **three losses**: p96b2 (round 7: ALWYN, DURGIN, GARRET down, 9 drow standing), p96c4 a wipe with the door Haste; DURGIN falls first, the doctrine never finds a Fireball cell. **Left** (Requests): door save `p96b1_b_barracks_door` |
| the walk west | `p96_05_casks.plan` from the barracks' door | four patrols on the way (all won; DURGIN, FAELAR down at the end): `p96e1_e_after4` (11,1); FIX in camp, the rest's patrols fled |
| the salamander cavern (7,2 facing N) | Resist Fire on GARRET in camp; PARLAY **SLY** ("WE HAVE NO LOVE FOR DARK ELVES"); the six casks by hand and `cask.py` (GARRET goes: no heat damage with Resist Fire; TOMAS without it took 10) | 2,933-3,466 XP each a cask (~18,300 each in all); 24 gems, 18 jewellery; **a Scroll and a Long Sword (the Cluebook's breath scroll and dragon slayer, on GARRET)**, Gauntlets, an Ioun Stone Pale Blue (TOMAS), 2 MU and a cleric scroll, a mace; the 12,000 pp left (a member takes only so much: GARRET refused 1,000, took 100): `p96g1_g_casks_done` |
| the anhkhegs (12,3) | `p96_06_anhkhegs.plan` (Drow Chain Mail +3 readied on GARRET, the banded mail kept) | won (GARRET down, healed) |
| the archway's efreeti and drow (13,15) | `p96_07_efreeti.plan` (door: 12,15; Bless, Prayer, Haste) | **won, nobody down**: `p96i1_i_efreeti_won` |
| the fixed patrol (9,10) | `p96_08`/`09` (door 10,10; Resist Fire on GARRET, Bless, Prayer, NESSA's Haste) | **won, nobody down** ("GREAT DANGER LIES BEFORE YOU"): `p96j3_j_patrol_won` |
| Crimdrac's door | `p96_10_lair_door.plan` | **`p2start/p96k1_k_lair_door`** (7,11 facing W; everyone full, every slot memorized) |

XP at the door: GARRET 249,014, TOMAS 195,286, ALWYN 190,153, NESSA 175,286, FAELAR 110,823, DURGIN 102,880. Flags: 4C48 =
40 (the fixed patrol and the efreeti), 4C01 = 5, 4C61 = 1 (the mark), 4C63 = 6 (the casks).

**The way to the tower** (*code*, ECL5.50 92B6, geomap): every route to the tower door (6,15) crosses 7,12, Crimdrac's
square; while he lives and Dracandros does, he asks "DO YOU SURRENDER?": YES walks the party up the ramp into the tower
(NEW_ECL 51: "GIVE MY GREETINGSSS TO DRACANDROSSS"); NO is the fight (51,450). So the tower's door is his lair.

**Resting in the cave** (*code* 859E/85C7/8855, *seen*): a rest is interrupted while 4C01 <= 8 and Dracandros lives; each
interruption adds 1 to 4C01 and brings "THE PATROL WATCHES YOU" (COMBAT WAIT FLEE PARLAY or ADVANCE): **FLEE always
works** (ECL 97A6: no fight) but the memorize queue is lost; a walking step draws a patrol 10% (30% with SEARCH on) and
adds 1 too; from 4C01 = 9 neither happens (the Cluebook's "10 random patrols").

**Open:** the elf barracks (Requests); Silk's pay at 6,15 needs Dracandros dead and the black heart or eggs; NESSA's
first-level slot holds Charm Person (Enlarge not memorized); the drow gear taken from the patrols' piles (the tool's take;
it decays outside) fills GARRET's and FAELAR's packs (16 items): drop it before the tower's piles.

## Player 95 (2026-12-02): Curse: the overland, two halls, Hap won; stopped at the Cave of the Dracolich's door

Lab `p95/` (copied from `p94/`; new: `memfill.py` memorizes spells by name in camp, `refill.py` lists the slots spent
against party A's lists, `status.py`, `cell.py` (ECL cells), `items.py`, `xp.py` (the record's XP at +0x127)).
Unattended (the Lead's review 15:23: heal, train at the first overland hall, Hap, stop at the cave's door or any death).
**The overland** is a chain of menus (no walking screen): the edge's ENTER CITY / JOURNEY ON / CAMP; JOURNEY ON lists
the places (a vertical menu, End/Home and Enter), then TRAIL / WILDERNESS / EXIT; each road's landmark (ECL1.80 9120,
one flag a landmark) fires on either way. Plans run it with `answer <words>|seq:...` lines (the bottom line is matched
too) and `cqk.sh` (DOSBox kept: the stop screen is the next plan's start or a hand drive's).

| step | how | result |
|---|---|---|
| FIX at Tilverton's edge | by hand: CAMP, FIX twice, MEMORIZE each caster (End/Home select in camp) | everyone full: `p2start/p95a2_fixed` |
| Tilver's Gap (8 hippogriffs) | `p95_01_ashabenford.plan` | p95b1: the plan's `tactics on` never ran (no walking screen): all on QUICK, ALWYN too (not kept); p95b2: the party size unread, the tactics took two hippogriffs for members 7 and 8 (3 down, stopped); **p95b3 (both fixed, below): won in 9 rounds**: `p95b3_asha` |
| Ashabenford | by hand: **HALL seen**; TRAIN: **DURGIN thief 8, TOMAS cleric 8** (1,000 gp each from their purses); the STORE: Flail +1 2,000, Broad Sword +1 1,000, the Girdle 10,000, the cursed Bracers 1,000, DURGIN's banded mail 45 (**the Elfin Chain readied on DURGIN**, curse.md's hideout line: AC 3 -> 4, movement 9 -> 12); ID 200 each: the Necklace of Missiles (readied on ALWYN), two MU scrolls (3 spells each) | `p95c1_trained`; the coins below; NESSA scribed Fear, Fire Shield, Fumble, Dimension Door: `p95c2_asha_ready` |
| the Standing Stones | `p95_02_stone.plan` | Fire Knives "DISGUISED AS A PATROL" won; the grey-robed man: "YOU PRESENTLY SERVE FOUR MASTERS. RETURN TO ME WHEN YOU HAVE SLAIN THREE MORE": THANK HIM ("SEEK RED TO THE SOUTH"); the stones' menu PATROL FOREST / JOURNEY ON / CAMP: `p95d2_stone_ready` |
| Essembra | `p95_03_essembra.plan` | no fight: `p95e1_essembra` |
| the road to Hap: 3 black dragons | `p95_04_hap.plan` (fixed: ECL1.80 9364, flag 4CA2) | f1 (FAELAR, GARRET dead), f2, f3 (DURGIN dead: he advanced), f4 (GARRET dead): reloaded; **f5 (`advance GARRET` only): won, nobody down**: `p95f5_hap_edge`; FIX, slots: `p95g1_hap_ready` |
| Hap: the inn, the patrols | `p95_05_inn` .. `p95_09_fightinn` (attached); the patrols' rule below | a night patrol (FLEE failed) won; **Akabar joined** (YES); patrols 2-4 by day (`wander 2,4 2,10 1 nosleep`, SEARCH on), each healed at the inn (FIX, `memfill`); a fifth on the way to the barn (DURGIN, GARRET down, healed): 4C47 = 5, no more patrols: `p95j3_barn_ready2` |
| the barn | `p95_10_barn.plan` (door checkpoint) + `p95_11_barnfight.plan` | p95j4: **a wipe** (round 1: the drow mages' spells dropped ALWYN, NESSA, Akabar); **p95k1 from the door: won, nobody dead**; the efreeti's map, the village saved (4C5E = 1): `p95k1_k1_after`, `p95k2_barn_fixed` |
| Essembra's hall | `p95_12_out` (WILDERNESS: **Akabar leaves**, "I MUST FREE THIS TOWN"; the drow gear decays in the sun), `p95_13_essembra` | **HALL seen**; **NESSA magic-user 9 (Enlarge learnt; Feeblemind scribed), FAELAR magic-user 8 (Haste learnt)**: `p95l3_trained`, `p95l4_essembra_ready` |
| the caves | `p95_14_cave.plan` (Hap's gate asks at once on arrival; CAVES) | "AN ANCIENT LAVA TUBE": 4 salamanders won, nobody down; **`p2start/p95m1_m1_cave_door`** (15,5 facing W; ALWYN 43, DURGIN 30, GARRET 69 of their max) |

XP at the door: GARRET 215,465, TOMAS 157,957, ALWYN 152,824, NESSA 137,957, FAELAR 95,317, DURGIN 87,374. Coins:
GARRET 2,500 pp, DURGIN 2,000, TOMAS 1,200, FAELAR 244, NESSA 212 (and the 31 gems, 12 jewellery), ALWYN 200.

**Hap's patrols** (ECL5.49, *code*, all seen): a street step draws "A DARK ELF PATROL ARRIVES" 10% of the time, 30% with
SEARCH on (850B); a rest outside the inn and temple draws one too; COMBAT WAIT FLEE (ADVANCE or PARLAY): fight; 2-4 drow
fighters, up to one mage and one cleric; each won adds 1 to 4C47 and they stop after five; the barn's efreeti brings
2 + 2 x (4 - 4C47) mages and as many clerics (2 each from four on); the inn's squares skip the rest check.

**Coins weigh one each in the load** (*seen*, ALWYN: 1,005 coins, encumbrance 1,783, movement 3; without them 666, movement
9). The store pays sales in platinum. With START.EXE's allowance (ours' `load_allowance()`: 18/00 is 3,000) the 18/00
members carry thousands at full movement: GARRET 3,205 still 12.

**The tools:** a plan's settings at the head of its goals (`tactics`, `advance`, `lightloot`, `focus`, `spare`,
`answerfrom`: plans.SETTINGS) run on any screen, and the party's size is read on the first screen before a fight
(player.py; Curse's overland never shows the walking screen). Pool still behaves (p95pool1: 26 keys).

**Open:** the cave's slot plan (the drow casters' 50% resistance: FAELAR's two Minor Globes; Resist Fire on TOMAS for
the salamanders); the take keeps drow gear that decays outside (piles left in Hap's patrols); Akabar's loss (the Lead
may prefer `p95k2_barn_fixed`: CAVES with Akabar, no training).

## Player 94 (2026-12-02): Curse: the Fire Knives' hideout won, the party overland; a CON item cuts an import's HP

Lab `p94/` (copied from `p93/`; `geomap.py` prints a GEO block's walls, doors and events). Unattended (the Lead's
13:52: go into the hideout; stop when the party is overland or at any death). **ECL2.4 read first** (combat's
`ecl.py dis`, lab `/tmp/p94clue/ecl24.txt` copied to p94/): the only safe rest is the hidden passage (event 21: 15,3-8,
6-9,7, 9-15,8, 13,9-10); a rest anywhere else draws "A FIRE KNIFE PATROL" (6 Fire Knives, 3,348) while fewer than 10
are beaten, and a walk meets one on the wander counter's 3rd, 5th, 7th and 9th message; Kybor's desk (event 27,
14,11) and the storage room give their finds only with SEARCH on; the leader (event 7, 3,13) ends in NEW_ECL 80
(overland: no way back), so the desk and the armoury come first. The party entered at 11,0 (sewers 13,15 S).

| step | how | result |
|---|---|---|
| gear | `p94_01_gear.plan` | p94a1: the Girdle readied on GARRET cut his max HP 79 -> 62 (below): reloaded; p94a2: the Girdle carried unreadied (GARRET), the Ioun Stone Pink and Green readied on FAELAR (CHA 17 -> 18, the parlays), the Staff Sling +1 to TOMAS: `p2start/p94a2_a2_inside` |
| Kybor's desk | `p94_02_kybor.plan` (SEARCH on for the step E onto 14,11) | journal 9; 500 gp, 500 pp shared, 3 gems, 2 jewellery, Broad Sword +1, 10 Arrows +1: `p94b1_b2_desk` |
| the torture room | `p94_03_torture` / `03b` (ATTACK) | 6 Fire Knives won (p94c4), nobody down; Gharri freed ("RESCUE NACACIA") |
| the passage, FIX | `p94_04_passage.plan` (`norest`: p94d1's walk healed by resting outside the passage five times, five patrols, FAELAR 0, ALWYN 2: reloaded); FIX by hand, one press; MEMORIZE: CAN MEMORIZE 0 | `p94d3_fixed` |
| the armoury | `p94_05_armory.plan` (YES; `lightloot off` for the box: p94e1 left the Elfin Chain Mail, a heavy item with no plus) | p94e2: the Necklace (+6, 7 charges, effect 0x40), Elfin Chain Mail, Long Sword +3 (Frost Brand), Long Sword +1 (Flame Tongue, 4,500 gp), Bracers -1 (cursed: NESSA, never readied), Mace +2, Flail +2 |
| the weapons | `p94_06_arms.plan` (items matched on their plus) | GARRET the Frost Brand, DURGIN the Flame Tongue, TOMAS the Mace +2, ALWYN the Flail +2; plain swords and TOMAS's flail dropped; Flail +1, Broad Sword +1, Elfin Chain, Girdle kept to sell: `p94f2_f1_arms` |
| the checkpoint (4,12) | `p94_07_checkpoint.plan` (SURRENDER? NO) | 7 Fire Knives won, nobody down (p94g1) |
| Haste for room 15 | `p94_08_patrol.plan`: a patrol drawn by a rest on 12,11 with Fireball, Ice Storm, Stinking Cloud spared | won, but NESSA cast no level-3 spell: her slots stayed Fireball x2, Hold Person; nobody knows Enlarge: **room 15 fought without Haste and Enlarge** (Bless, Prayer, 8 Hold Persons) |
| FIX | `p94_09_fix.plan` (the cures memorized, `keys fix e,f,f,e`) | everyone full, every slot memorized: `p94i1_i1_fixed` |
| the door | `p94_10_leader.plan` | p94j1 met a patrol on the way, saved the door hurt and lost DURGIN in the fight (status 6; the win unsaved: the run stopped on the overland menu); p94j2: no patrol, full: `p94j2_j1_door` |
| room 15 | `p94_11_room15.plan` (W; at "EDGE OF TILVERTON": CAMP, SAVE H by `seq`) | p94k1 won (stopped on the take, unsaved); **p94k2, the same seed: won, nobody dead** (ALWYN 10, DURGIN 2, FAELAR 5, NESSA 3, GARRET 42, TOMAS 34); journals 54, 53; the dream; **`p2start/p94k2_k1_out`** (the edge of Tilverton, ENTER CITY JOURNEY ON CAMP; GUARDS BAR the city) |

XP at the end: GARRET 200,588, TOMAS 138,480, ALWYN 133,347, NESSA 118,480, FAELAR 86,512 (MU 8 at 90,001), DURGIN
80,612; each member ~430 gp and ~590 pp (TOMAS and DURGIN can pay their 1,000 gp training).

**A CON item on an imported character (seen + code):** readying the Girdle (special 0x86: CON +1, CHA -1) set GARRET's
max HP 79 -> 62 (record +0x78 and +0x1A4; CON +0x19 16 -> 17). Curse's RecalcAbility for CON (fxengine.pas, read only)
rebuilds max HP from the rolled HP (+0x12C, GARRET's 59) plus the CON bonus for the levels above `levelAtChange`
(+0xE6), and the import leaves that at the import's level (6, GARRET 7): only the levels gained in Curse get the bonus.
On the board to the Lead (match the original?) and main. The Ioun Stone Pink and Green (0x88, effect 5) is CHA +1 under
18.

**The tools:** `game.searching()` reads Curse's SEARCH (zone1 at DS:0x4FB6, cell 0x7ECA; seen toggling); the take's list
pages 22 rows in Curse (rows 1-22; Pool 19 from row 4); an item the light can't reach on a page is given up after 12
moves (p94c2: Curse's second page); in Curse a list matching no window leaves the rest (p94k1: 60 plain items); `ready`
/ `trade` / `drop` match pluses in Curse (the record read to +0x14D). Pool still behaves (p94pool1: 26 keys).

**Open:** FAELAR, NESSA, ALWYN, DURGIN hurt at the edge (FIX in the wilderness first); TOMAS and DURGIN to train at the
first overland hall; the spares to sell (the Girdle 20,000 gp list, Flail +1, Broad Sword +1, Elfin Chain, the cursed
Bracers); the Necklace unidentified; the take's page matching in Curse (big piles: a window found wrong).

## Player 93 (2026-12-02): Curse: the sewers to the hideout's door; NESSA and ALWYN trained at the secret hall; Hold Person passes beasts

Lab `p93/` (copied from `p92/`). Unattended (the Lead's 12:58: curse-xp-route.md, the secret hall before the hideout,
stop at the hideout's door or any death). **The map:** GEO2 block 3 holds the Cluebook's three sections side by side:
section 1 is x 0-4 (the Cluebook's x - 3), section 2 x 5-9 (x + 4, y - 16), section 3 x 10-15 (x + 10, y - 32); 2,15
S leads to 9,0, 5,15 S to 11,0 (the walks can't see those links: one plan a section).

| step | how | result |
|---|---|---|
| the checkpoint (1,8) | `p93_01_checkpoint.plan`: `walk 1,7 avoid 1,4,11,18`, SURRENDER? NO | 5 Fire Knives won (p93a2), nobody down |
| the otyugh pack (2,14) | `p93_02_otyughs.plan` (a locked door on 3,13: PICK) | won in 3 rounds (Stinking Cloud); "A SAFE PLACE TO REST": `p93_03_lairfix.plan` + FIX by hand: `p2start/p93h_o4_fixed` |
| section 2 | `p93_04_down`, `p93_05_s2`, `p93_06_check2` | the second checkpoint (5,5) gave no fight on this route |
| the otyughs' trade (event 5) | by hand from 7,10: ATTACK BARGAIN FLEE: BARGAIN; AGREE ("BRING US" the southern otyughs' food) | `p2start/p93t2_agreed` |
| the southern otyughs (9,14) | `p93_08_south.plan` (p93g1: won, ALWYN, DURGIN, FAELAR down: seven Hold Persons thrown at otyughs, below); `p93_09_otyughs2.plan` (p93g2) | won in 5 rounds, FAELAR 3 HP; "CARRY THEM BACK": YES; FIX, NESSA's 4 dart stacks joined (16) and readied (the staff unreadied first): `p2start/p93v2_fixed` |
| the trade's pay | by hand (7,12 has no way N: round by 6,10 and 7,10) | "YOU MAY PASS THROUGH FREELY": the Zhentrim jewellery, 5 gems, 2 jewellery, 941 XP each: `p2start/p93w2_traded` |
| the secret hall | `p93_13_hall.plan` (coins to NESSA; "PIECES OF TROLLS" at 10,2: BURN); the secret door 13,6 E found on a second step; YES; **NESSA magic-user 8** (Confusion learnt) | `p2start/p93y2_nessa8` |
| Bonegrinder (15,4) | `p93_14_bonegrinder.plan` (NESSA's new slots: Fireball, Ice Storm) | won; ALWYN, DURGIN, FAELAR unconscious (VIEW: UNCONSCIOUS, nobody dead); the pile: Bracers AC 4, the Girdle (of the Dwarves), Ioun Stone Pink and Green, Flail +1, Staff Sling +1; the 200 pp shared; FIX (three presses) |
| gear, ALWYN | by hand: Bracers to NESSA (AC 10 -> 4), the Flail +1 to ALWYN (the old one dropped); the platinum pooled to ALWYN; the hall found again only with SEARCH on ("JUST SEARCH AROUND THIS AREA TO FIND US AGAIN"): **ALWYN cleric 8** | `p2start/p93h3_alwyn8` |
| the trolls' swamp (11,3) | `p93_17_trolls.plan` | won, nobody down (Prayer, two clouds, FAELAR's Fireball on 9 big); FIX, every slot full: `p2start/p93q1_k5_slots` |
| the Knight (13,10) | by hand: FIRE KNIVES / PRINCESS NACACIA / NO ONE: PRINCESS ("DON'T KILL THE CLERIC WITH A HAMMER") | passed: `p2start/p93n2_knight` |
| the hideout's door | `p93_21_door.plan` (12,12's door: PICK failed, BASH) | **`p2start/p93s2_q1_hideout_door`** (13,15 S, everyone full, every slot full) |

Levels at the door: ALWYN cleric 8 (119,846), NESSA magic-user 8 (104,979), GARRET 8, TOMAS cleric 7 (124,979: qualifies),
DURGIN 7/7 (74,476: thief 8 qualifies), FAELAR 7/7 (84,418: MU 8 at 90,001). **Training is 1,000 gp from the trainee's
own purse** (Talonius' Curse, chargen.pas, read only; the party had ~1,335 gp, and ~1,250 after Bonegrinder's 200 pp):
two trained, TOMAS and DURGIN wait for the first overland hall (gems and jewellery not sold). Curse's training keeps
the XP (ALWYN 118,079 before, 119,846 after: not set to one short, as p90 read Tilverton's).

**The tool:** the doctrine's Hold Person took any one-square foe as a person: p93g1 threw seven at otyughs. `BEASTS`
(otyughs, crocodiles, dogs, monkeys) in doctrine.py and tactics.py: p93g2 cast none. Pool still behaves (p93pool1,
the hall plan from `e88done`: 26 keys).

**FIX in Curse:** one press may stop with members still hurt (Bonegrinder's lair: DURGIN 5, FAELAR 0): press again
until the party is full; afterwards MEMORIZE shows the free slots (ALWYN's three cure slots were empty after p93m1's
FIX and went into the swamp fight empty): read "CAN MEMORIZE" after every FIX.

**Open:** the Girdle (NESSA carries it) and the Ioun Stone Pink and Green (TOMAS) not readied; the Staff Sling +1
(NESSA); the hideout (ECL2.4) from 13,15 S.

## Player 92 (2026-12-02): Curse: the Thieves' Guild (FIX, the Fire Knives, the treasure room); CONTINUE fixed; the ledger reads Curse

Lab `p92/` (copied from `p91/`; `shot.py`: drv's keys, then the frame to /tmp/p92_s.png with its lit rows marked).
Unattended (the Lead's 11:38: go on, FIX in the guild first; 11:39: the six idle CONTINUE rounds; 12:31: read
docs/strategy/curse-xp-route.md before leaving the guild).

### The guild (Cluebook pp.8-10; the guild is GEO2 block 1's x 8-15: guild x + 8)

Found by hand first (drv, `shot.py`), then by plan where a fight could come.

| step | how | result |
|---|---|---|
| the alley | by hand from `p91b6_t7_wave1` (2,0 W): E to 3,0, S to 3,4 ("THE DARK ALLEYWAYS LOOK SAFER"), E 4,4, N 4,3, E 5,3, 6,3 ("'PSST. COMMERE.'"), 7,3: "A THIEF APPEARS ... DO YOU ACCEPT?" YES | the guild, 9,3 S: the guildmaster "CARE TO REST?" YES: camp |
| FIX (G1) | by hand in that camp: MEMORIZE queues the free slots (ALWYN, TOMAS: 3 Cure Light Wounds, Cure Serious Wounds; NESSA: Knock, Ice Storm; FAELAR: Stinking Cloud, Minor Globe), then FIX | 12:41 -> 14:21, everyone full, every slot memorized (the save's +0x1E lists): **`p2start/p92h1_g1_fixed`** |
| the Fire Knives (G2) | `plans/p92_01_guild.plan`: one step E (the talk, the side door bursts): 2 Fire Knives, 15 thieves; tactics | p92a1-a2 stalled on the tool (below), **p92a3-a5 won, nobody down**; the guildmaster dies (journal 4); the pile 32 plain items (daggers, leather): `p92a5_g2_knives` |
| the kennels (G3) | `plans/p92_02_door.plan`: E into 6 (the guest book), S down the corridor, the door E of 11,7 LOCKED (BASH PICK KNOCK EXIT): the plan's snap pressed Enter = the lit BASH, and it gave; 1 Fire Knife, 8 fighting dogs; on to 12,5 | won, nobody down (DURGIN 35/42): **`p92b2_g3_door`** |
| the treasure room (G4) | `plans/p92_03_treasure.plan`: E onto the door, KNOCK (NESSA's, spent: no caster asked) | "YOU HAVE FOUND THE TREASURE ROOM": 10 items, all taken: 4 potions, the Dust (+5, GARRET), Ioun Stone Deep Red, 2 MU scrolls (Fear / Fire Shield / Fumble; Magic Missile / Dimension Door / Feeblemind), Long Sword +1, Banded Mail +1; 33 pp each after SHARE |
| the gear, FIX | by hand: GARRET readies the Banded Mail +1 (AC 3 -> 2), FAELAR the Long Sword +1 (THAC0 12 -> 11, damage +3 -> +4), the old ones dropped; the ioun stone NESSA -> DURGIN, readied (DEX 13 -> 14: nobody reaches 15's AC bonus, DURGIN's thief skills gain); FIX | **`p92h2_g4_fixed`**; Curse's FIX re-memorizes only what MEMORIZE has queued: `plans/p92_04_memorize.plan` queues the spent spells and RESTs (NESSA's Knock slot: a third Stinking Cloud): **`p92c2_g4b_memorized`** (every slot full but TOMAS's Dispel Magic, cast at the Fire Knives) |
| to the sewers | `plans/p92_05_exit.plan`: the clerics' scrolls to NESSA (`p92d1_g5_scrolls`); `walk 10,14 avoid 99` (the guild's squares are nearly all events: a plain walk finds no route); "SOME RUNNING THIEVES": REMAIN CALM; two fights at 8,10 (Fire Knives and thieves; the dogs' howl); the door 10,13 -> 10,14 LOCKED (BASH PICK EXIT): PICK | p92d3: both fights won; p92d4-d5 stopped on the camp heal (below); **p92d6**: won, healed (2 cures, a 2-day rest), `g5_scrolls~w6f3` (`p2start/p92d6_g5w`), PICK failed, then the menu offers BASH only; `plans/p92_06_down.plan` (p92e1): PICK worked on this seed, 10,15 (`p92e1_g8_exitsq`); `plans/p92_07_sewers.plan` (p92e2): S: "YOU ARE ENTERING THE FOUL SMELLING ... SEWERS": **`p2start/p92e2_s1_sewers`** (2:3, everyone full) |

Second looks: the DEX order (GARRET's sheet DEX 12 = the save's fourth pair), the Banded Mail +1 (the sheet's AC 2),
the load word (three sheets' ENCUMBRANCE).

### The tools

- **CONTINUE BATTLE (the Lead's 11:39):** the rounds went on while anyone was 4 HP down, but the doctrine casts a cure
  between waves only below 3/4 (rule 15): p91b6 had six rounds of nothing. Now `tactics._cure_due` asks the doctrine's
  bar (`doctrine.WAVEBAR`): p92a3's Fire Knives ended at once (GARRET 74/79); p92b2's dogs went 5 rounds, each with a
  cure, and stopped when nobody was below the bar.
- **Allies:** a figure refused twice at ATTACK ALLY? is an ally by number in tactics, but only ally *names* reached the
  doctrine: p92a1's guild THIEF (figure 13, fighting for the party) stayed the doctrine's target and the fighters
  guarded round after round. The numbers go too (`ally_n`). And two refusals on THIEFs made every THIEF an ally while
  the Fire Knives' own thieves stood (p92a2): no name rule for a name whose figures have fallen in the fight.
- **The take:** `lightloot keepcoins` (Tilverton's chase) dropped magic items over weight 1 (Pool's finale rule): it
  keeps magic and missiles now; the pile is logged once a fight (each item, * where the take rule wants it).
- **The camp heal** reads Curse's counted spell rows ("CURE LIGHT WOUNDS (2)", p92d4) and sets its rest with
  Curse's keys (REST DAYS HOURS MINS ADD SUBTRACT EXIT: D H M A S, seen in DOSBox; Pool's Y H M I D, p92d5).
- **`walk` in the guild:** its squares are nearly all events (64): `walk x,y avoid 99`.
- **`ledger.py` reads Curse** (orig.G rec: coins +0xFB, load +0x187, base movement +0xE4, STR +0x11 / +0x1D; items
  in `CHRDAT<x><n>.SWG`, Pool's 63-byte records; Curse's 100 spell names): on `p92c2_g4b_memorized` every member's
  worked-out movement equals the save's own current movement byte (+0x1A5) and the loads match the sheets. **Pool
  still behaves:** the ledgers of `e88done` and `t87home` unchanged, `ledger_tests.py` passes, the hall run p92p1 26
  keys (as p91a2).

**Open:** NESSA's darts are not readied (4 stacks); TOMAS's Dispel Magic slot. Next: the sewers (curse.md 2a part 2,
curse-xp-route.md part 1 step 2): **train at the guild's secret hall in the sewers' hidden chambers (ECL2.3 event 14,
x 13-15, y 6-15) before the hideout** (ALWYN, TOMAS, NESSA, DURGIN qualify now); the Knight (13,10): answer, don't
fight; the otyughs at 6: parley and agree.

## Player 91 (2026-12-02): the fight layer plays Curse; Tilverton T4-T7: both guard waves beaten

Lab `p91/` (copied from `p90/`; `cload.sh` puts a p2start save in Curse's slot I without a run). Unattended (the Lead's
11:20: port the fight layer first; no QUICK on hard fights; stop before the guild). Main's fight map wasn't waited for:
read from Curse's GAME.OVR and Talonius' Curse rebuild (read only, nothing copied).

### The fight layer per game (`orig.G` rec and fight; `tactics.py`, `loot.py`, `plans.py` read them)

| what | Pool | Curse | how found |
|---|---|---|---|
| the figures' far pointers (n at + 4n) | DS:0x65B9 | DS:0x6D4F | GAME.OVR: `les di,[di+X]` 7 and `mov ax,[di+X]` 16 / 22, the same forms and counts |
| their cells (x, y at + 4(n - 1)) | 0x5F2B | 0x66C1 | GDVars' order (arenaSlots .. combatCreatures), Pool's gap |
| the combat map's far pointer (+7: 50 x 25) | 0x6716 | 0x6EAC | `les di,[X]` 87 / 116 |
| the aim list's count, entries | 0x671A, 0x671B | 0x6EB0, 0x6EB1 | `mov al,[X]` 15 / 16 |
| the aimed entry | 0xBEFD | none (-1: the panel's name and HP decide, as before) | no match in Curse's code |
| the ground table (4 bytes an id) | 0x2744 | 0x26A4 | `shl di,2; mov al,[di+X]` 11 / 18 |
| the loot's item list (63-byte items, as Pool's) | 0x6810 | 0x6FA6 | `les di,[X]` 14 / 14; TItem's fields at Pool's offsets |
| the record's fight fields | Pool's | TCreature: effects +0xF2, class levels +0x109.., icon size +0xDE, highest level +0xE5, race +0x74, THAC0 / AC now +0x199 / +0x19A, attacks +0x11C, dice +0x11E/+0x120/+0x122 | counted, checked on ALWYN's bytes |
| spells | 56 | 100 in START.EXE's table (the first 56 are Pool's, same ids and ranges) | the names at 41 bytes, the ranges after |
| clouds on the map | 30, 66 | 28 (Cloudkill), 30 | C_Terr |

Effect ids (Bless 1, Haste 39, Prayer 49, held 31/52/53) are Pool's. **Checked against a frame** (p91 by hand,
`p91/fight/first_menu.png`, the coach fight's first menu): the 11 figures' cells match the picture cell by cell
(GARRET lit at 30,13; the five guards at 25-27, 11-13), HP and AC match the panel (GARRET 79, AC 3); a second look:
the run's checkpoint save after the fights carries the HP the log read (ALWYN 47, DURGIN 37, FAELAR 27, GARRET 72).
Screens: Curse's CAST list shows a spell memorized more than once on one line with its count ("CURE LIGHT WOUNDS
(3)"): read without the count (p91b3: the clerics' cures were refused till then); the ITEMS list starts on row 1
(`list_row0`). `lightloot keepcoins`: the light take without POOLing the coins away (p91b4 left the party's coins in
the pile: thrown away, Plan 5's finale rule). **Pool still behaves:** p91a1 and p91a2 (the hall plan from `e88done`),
the same 26 keys; Pool's offsets are the old literals, moved into `orig.G`.

### Tilverton T4-T7 (`plans/p91_01_coach.plan`, from `p2start/p90i4_t3b_trained`)

Found by hand first (drv), then played by the plan. p91b1-b5 stopped on the tool (routes round event squares, the
cures, the loot rows, the coins, the key limit: `OP_STUCK_KEYS=2000`): no reload as a tactic, nobody down in any.

| run | result |
|---|---|
| p91b6 | the temple: the acolyte (3,7), the altar's menu (0,7: HEAL VIEW POOL APPRAISE EXIT, left); the tavern (6,10): a drink, the tip refused, the side door, the alley at 7,12: journal 17; **`t6_presage`** (5,5); the sage FILANI (6,5): the truth, 49 pp, journal 38; the post at 1,0 twice: the coach, the bonds' attack; **wave 1** (5 royal guards, F3, 21 HP, AC 3) by blows, cures from ALWYN and TOMAS; nothing worth taking (lightloot keepcoins; no coins); "DO YOU SURRENDER?" NO: **wave 2** at once (5 more), cures again; "REINFORCEMENTS ARE COMING. YOU MOVE AWAY.": **`t7_wave1`** at 2,0 W |

Party A at `p2start/p91b6_t7_wave1`: ALWYN 47/49, DURGIN 37/42, FAELAR 27/36, GARRET 72/79, NESSA 35/35, TOMAS 41/41;
XP +308 each (+140 a class for the multi-class); 49 pp (TOMAS); spells (the save's memorized lists, +0x1E): NESSA's
and FAELAR's all left; the clerics' six Cure Light Wounds all spent (3 each, between and after the waves), the rest
left (Bless, Protection from Evil, Hold Person x3, Spiritual Hammer x2, Prayer, Dispel Magic each). **Stopped for the Lead's review before the guild** (README
"Player 90" plan, step 7; curse.md 2a part 2).

**Open:** the ledger (`ledger.py`) still reads Pool's record (its LEDGER.txt beside a Curse checkpoint is garbage);
story flags, bands and the speed byte for Curse; the tactics' CONTINUE rounds (6 rounds of nothing when the hurt are
above the cure threshold: harmless here, slow). Next: the alley and the guild from `t7_wave1` after the Lead's review.

## Player 90 (2026-12-02): Curse: Tilverton's route plan; the tools' game setting (OP_GAME=curse)

Lab `p90/` (copied from `p89/`). Unattended (the Lead's 09:59). The Lead's answer to Player 89 (10:02): (a), the route
reading first, then the Player's tool layer ported to Curse as a game layer under a game-neutral core.

### Tilverton: the plan (Queues' item 3; curse.md 2a part 1; Cluebook pp.7-8, the map page's scan `p90/clue/t21L.png`)

Party A as it stands in Curse save A (`p2start/p89i1_c89import`; curse.md 2a's party list is an older party A, VOSS ...
TAVIN: to the Lead for the Guide): ALWYN cleric 6, DURGIN dwarf F/T 6/6, FAELAR elf F/MU 6/6, GARRET fighter 7, NESSA
MU 6, TOMAS cleric 6; AC 10, no items, 300 pp each (1,800 pp = 9,000 gp; 1 pp = 5 gp, Rule Book). Nothing in Curse is
seen yet: every price and the XP sums below are the books' or tabletop's, **to check on the screen**.

The map (8 x 16, x east, y south; door places read off the scan, to confirm): 1 the inn (x5-7, y12-15; the party wakes
here), 2 the armour shop (x0-3, y11-13, door E at 3,12), 3 the "Curse" tavern (x6-7, y8-11), 4 the Temple of Gond
(x0-3, y5-9), 5 the high priest (0-1,10), 6 Julynn the sage (x6-7, y4-6, door W at 5,5), 7 the general store (x0-2,
y2-3), 8 the training hall (x5-7, y0-1, door S at 5,2), 9 the guards' posts at the two ways out (2,0 and 2,14), 10 the
madman (7,14).

Steps (each ends at its marker with a check-in: a save in the next free letter, a frame, the party's money and levels):
1. **Load A; at the inn, memorize** (both clerics, NESSA, FAELAR) and rest (free; the inn is safe). Marker: the inn,
   spells in.
2. **The armour shop (2) first** (Cluebook p.7, "as soon as it exits the inn"). POOL the money, then buy, cheapest
   that serves (the books' list, p.4): GARRET, DURGIN, FAELAR banded mail (or plate if the money stands), shield,
   long sword, **long bow and arrows** (bows for all who can: the three fighters; DURGIN's thief side keeps leather
   only if elfin chain matters later: banded for now, his thieving is a backstab, not locks, here); ALWYN, TOMAS banded,
   shield, mace or flail, **sling** and stones; NESSA staff and **darts** (the take rule). Spend no more than about
   1,000 gp on gear: the rest is training. Marker: everyone armed, AC on the sheets.
3. **The training hall (8)**, 1,000 gp a level (Rule Book), one level a visit (curse.md 2a; to see). Re-enter for
   another level while the XP and money allow. By the tabletop XP the party could take 13 levels (ALWYN, TOMAS 6 -> 8;
   NESSA 6 -> 9; GARRET 7 -> 8; DURGIN F 7, T 8; FAELAR F 7 (his cap at STR 18/27), MU 7): about 8,000 gp buys eight.
   **Order of value:** NESSA 7, 8, 9 (4th- and 5th-level spells, and a new spell each level); ALWYN 7 and TOMAS 7 (4th-
   level cleric spells: Cure Serious, Neutralize Poison); FAELAR MU 7; GARRET 8; DURGIN F 7; then whatever is left.
   The XP stays for later halls. Before training, **open HUMAN CHANGE CLASS for GARRET** (curse.md 2a's paladin test,
   for this party's human fighter: WIS 16, CON 16, CHA 14 by the code's rule give no paladin), record what's offered,
   choose nothing. Marker: the levels on the sheets, the money left.
4. **The general store (7)** only if money is left after training (nothing on the route needs it).
5. **The temple (4)** to see its menu; the tavern (3) for gossip; brawls only if a member is a few XP short of a level
   (Cluebook p.8): not for party A. Refuse the bartender's tip once (the princess's abduction: a story beat, p.7).
6. **The sage (6) last** (her fee is half the money: after buying and training). Marker: before the sage, a save.
7. **The coach:** with 2 and 6 visited, try to pass 9 twice; the coach comes and the bonds force the attack. **Fight
   the first wave of royal guards** (the Cluebook's path; surrendering to save a fight is a shortcut, not taken), then
   into an alley between buildings: the thief leads the party to the guild. **Marker: the first wave beaten, a save,
   the Lead's review before the guild** (curse.md 2a part 2: Knock for the treasure room, FIX in the guild).

Rules carried: the reload rule (the Manual's exception doesn't apply in Curse: the Lead, 10:03); FIX before each
marker; Haste only for the fights curse.md section 3 names; the band rule outside.

### The port: the Player's tools play Curse (`OP_GAME=curse`; Pool's default unchanged)

The game is a setting: per-game numbers live in `orig.py`'s `GAMES` and `hooks.py`'s `HOOKS`; the rest stays
game-neutral (the Lead's 10:02: core, precheck, turn report, field format). Found in DOSBox (Tilverton's inn, save A)
and by the code that reads them (Curse's START.EXE unpacked by main: `re/curse_start.img`):

| what | Pool | Curse |
|---|---|---|
| NextRand / data segment / RandSeed | image 0xC18F, DS 0xC7C, 0x4428 | 0xA5A9, 0xABE, 0x47F0 (main's seed.py) |
| GetKey (the key wait) | 0x899:0x59 | 0x670:0x112; it only polls while DS:0x4FD5 is set (then its ReadKey at 0x670:0x129 counts enter and leave together); the blocking ReadKey call at 0x670:0x139 is hooked (its call moved into the stub) |
| KeyPressed | 0xA40:0x2FD | 0x83F:0x2FB |
| the menu wait / title | OVR:2ce3a / OVR:0010f | OVR:3c677 / OVR:00109 (`waits_curse.json`); the code wheel's prompt EXE:05447 |
| party head / selected | DS:0x5D96 / 0x5D92 | DS:0x6524 / 0x6520 (both ALWYN at the start; a second look after TOMAS was lit split them) |
| the record | 0x120 a member (README tables) | 422 bytes as the .SAV: max HP +0x78, known spells +0x79, memorized +0x1E (84), coins +0xFB (pp +0x103), levels +0x109, XP +0x127, next +0x189, status +0x195, HP +0x1A4; abilities in (permanent, current) pairs from +0x10 |
| the square, facing | DS:0x6AAD | DS:0x7229 (7, 13, 2 = E at the inn; 0 after a turn to N) |
| the scripts' variables | words at [DS:0x49D2], 0x4900- | words at [DS:0x4FB2], 0x4B00-: the 3D map 0x4BC5 (code: les di,[4FB2] ... es:[di+0x1CC], VIEW_3D) |
| the area | (data set, block) | (GEO file, map block): Tilverton = GEO2 block 1; the script id DS:0x8B78 (`game.script()`) |

Screens: Curse draws row 24's prompt, a menu's lit item and a list's lit line in inverse video (black on white): read
cell by cell inverted (`game.rows`); its frames are white chains (never a lit line, `screens._rowcol`); "CAMP:SAVE"
gets Pool's space; the party menu takes capital letters (`T`, `H`); after SAVE Curse asks QUIT TO DOS (NO); the
title's PLAY / DEMO line; the code wheel through main's `cwheel.py` (every answer A, this DOSBox only). Lists start on
row 1 (the shop), the spell sheet's title reads "SPELLS TO MEMORIZE", the view sheet "ITEMS SPELLS EXIT" (no VIEW:).
Not yet ported (Pool only, or never needed so far): the fight layer (`tactics.py`, the loot list DS:0x6810, the
monsters' records), story flags, bands, the party-count cell, the game speed. Lab: `p90/cq.sh` (Curse's q.sh: the
start copied under its own letter too, as Pool's Player 15: the save loads CHRDAT<its letter>), `p90/cqk.sh` (keeps
DOSBox), `p90/drv.py` (a hand driver on the tools). **Pool still behaves:** the hall plan from `e88done`, p90a1 and
p90a2 (after every change), the same 26 keys and screens.

### Tilverton by program (T1-T3), from the CON ruling's start

**Jeremy's ruling (via the Lead, 10:45):** DURGIN's and FAELAR's CON back to 15 (pre-finale, `p88g1_f88door`; 14 after
their raises): the Curse start save's CON pair (+0x18/+0x19) 14 -> 15 each -> **`p2start/p90h0_c90con`**
(`p89i1_c89import` kept); HP and saves unchanged (the dwarf's band 14-17); the game's sheets show CON 15
(`p90/con/*.png`). T1-T3 were then played again from it (`p90/chain.sh`; the first pass from the import, p90c6-p90g2,
is kept only as the trial).

| run | plan | result |
|---|---|---|
| p90i1 | `p90_02_inn.plan` (T1) | the inn's texts; ENCAMP, MAGIC, MEMORIZE: ALWYN and TOMAS Bless, Cure Light x3, Prot. Evil, Hold Person x3, Spiritual Hammer x2, Prayer, Dispel Magic; NESSA MM x3, Charm Person, Stinking Cloud x2, Fireball, Hold Person; FAELAR MM x3, Shield, Stinking Cloud x2, Fireball, Hold Person; REST (to 11:15): **`t1_memorized`** |
| p90i2 | `p90_04_shop.plan` (T2) | Weaponers of Cormyr (2,12): 34 purchases (banded, shields, long swords, three long bows and 30 arrows each, flails, slings, staff, 16 darts), 510 gp; READY all: AC 3 (NESSA 10): **`t2_armed`** (1,698 pp left, all TOMAS's after the shop's pool) |
| p90i3 | `p90_06_train.plan` (T3) | TRADE 200 pp NESSA, 400 DURGIN, 400 FAELAR, 200 ALWYN, 200 GARRET; the Hall of Training (5,2, from 5,3 N): NESSA 7 (ICE STORM), ALWYN 7, TOMAS 7, FAELAR fighter 7, GARRET 8, DURGIN fighter 7: **`t3_trained`** |
| p90i4 | `p90_07_train2.plan` (T3) | visit 2 (one step N from 5,3): FAELAR magic-user 7 (MINOR GLOBE OF INVULNERABILITY), DURGIN thief 7: **`t3b_trained`** at 5,4 S |

Party A now: ALWYN cleric 7 (HP 49), DURGIN F/T 7/7 (42), FAELAR F/MU 7/7 (36), GARRET fighter 8 (79), NESSA MU 7 (35),
TOMAS cleric 7 (41); 98 pp left (TOMAS). **Seen:** training sets the XP to one short of the next level (ALWYN
178,405 -> 110,000; NESSA 175,513 -> 90,000; DURGIN 70,000): the carried Pool XP buys one level each here, and a
brawl's few XP would buy another (Cluebook p.8) but the money is gone; GARRET (WIS 16, CON 16, CHA 14): HUMAN CHANGE
CLASSES offers nothing (the menu redraws at once, the code's "doesn't qualify"). The spell-book "missing SLEEP and
SLOW" I first read was my misread (the list scrolls a line at a time; SLOW is on its third page): no finding.

**Open (next):** T4-T7: the store (no money: skip), the temple's look, the sage last (half of 98 pp), then the coach and
the royal guards' first wave: **the fight layer isn't ported yet** (QUICK only would play it; `tactics.py`'s orders
read Pool's figures and spells). Then the Lead's review before the guild.

## Player 89 (2026-12-02): five tries at a deathless finale (none); party A imported into the original Curse

Lab `p89/` (copied from `p88/`). Unattended (the Lead's 09:13). Times from `date`.

**The deathless finale** (the Lead, 09:16: up to 5 tries from `p2start/p88g1_f88door`, stop at the first deathless win;
else `p88n1_e88done` imports). `plans/p89_01_finale.plan` (p88_03's from f88door), key turns every round:

| run | result |
|---|---|
| p89a1 (09:15) | order as p88k1; the guards hit the clerics before their turns (no CAST: castAllowed, below), FAELAR (slot 3) dying in round 1, DURGIN dying in round 3, TOMAS at 2: stopped (clearly lost) |
| p89b1 (09:19) | **FAELAR (slot 3, AC 3, 31 HP) dead in the guards' round 1** before he acted: a loss. New order from here: **DURGIN, GARRET, TOMAS (AC -1), NESSA (slot 4, off his lines), ALWYN, FAELAR** (slot 6: the N line, which kills DURGIN's 39 anyway on a saved breath) |
| p89c1 (09:22) | the new order; ALWYN and TOMAS hit before their turns three rounds running (no CAST), ALWYN 5, TOMAS dying: stopped |
| p89d1 (09:25) | **the guards won with nobody dead** (clouds 25,13 / 28,13 in round 1, holds, FAELAR's Wand of Paralyzation, blows on the held; TOMAS unconscious at 0, cured to 16); but two guards were **charmed** (NESSA, effect 11) and stood as allies when the fight ended: **the tool counted them as foes and answered CONTINUE BATTLE NO**, so Tyranthraxus came at once with the party half cured; **his opening breath (NW line) killed GARRET (42) and ALWYN (22)**: a loss |
| **p89e1 (09:32)** | tactics fixed (a charmed figure is ours at CONTINUE BATTLE); no charms; **the guards in 13 rounds, nobody down** (round 1: both clouds and both clerics' holds landed), the last five held while everyone was cured (DURGIN 31/39, GARRET 58/67, TOMAS 34/34, the rest full), Haste, Prayer, Giant Strength; **his opening breath, before any menu, ran N through slots 1 and 6: DURGIN (31) dead, FAELAR (31, not beside him) dying** (field f02_r02 -> f02_r03): a loss |

**No deathless win in five**: `p2start/p88n1_e88done` (Player 88's win, DURGIN and FAELAR raised) is the party that imports.
Honest note: his opening breath decides it more than our play: the N line (slots 1 and 6) and the NE line (slot 3) kill
anyone under 41 even on a saved 40, and only GARRET and ALWYN are over 40; the NW line (GARRET, ALWYN) is the only
survivable one. Seen twice now (p88j1 NW, p89e1 N; p89d1 NW at half HP).

**The import into the original Curse** (`p89f2`, 09:44-09:53; *seen*, frames and bytes in `p89/import/`):
1. Pool (`e88done`, slot I) -> the training hall at 3:0 6,0 E ("WE TRAIN ONLY MAGIC USERS HERE... YES": the in-game
   party menu) -> **REMOVE CHARACTER FROM PARTY** six times: Pool wrote `<NAME>.CHA/.ITM/.SPC` and CHARLIST.TXT
   (Talonius v1.3 saveload.pas SaveChar) (`plans/p89_02_hall.plan` walks there; the removes by hand).
2. My own Curse copy (`~/gbr/player_lab/coabroot`, from the GOG folder, empty SAVE; `p89/coab.conf`, display :97;
   `p89/curse.py start | keys | text | shot | big | cwheel`; main's cwheel patch aimed at this DOSBox only). EXIT TO
   DOS, **COPYCURS**: "Pool of Radiance to Curse of the Azure Bonds", FROM C: (C:\POOLRAD\), TO Other `c:\save`
   (this install's CURSE.CFG save path; COPYCURS's default is C:\CURSE\SAVE): it copied the six `.CHA` and the four
   `.SPC`, **no `.ITM`**.
3. `START`, the code wheel, **ADD CHARACTER TO PARTY, ADD FROM WHERE? POOL**: a list marked with ADD (End = next); the
   party comes in alphabetical order. **SAVE CURRENT GAME A** -> `p2start/p89i1_c89import` (Curse save A).

What carried, against `e88done` (sheets `p89/import/curse/view_1..6.png`; bytes from save A):

| member | Curse sheet | against Pool |
|---|---|---|
| ALWYN | female human cleric 6, age 31; STR 16 INT 15 WIS 16 DEX 14 CON 15 CHA 14; HP 41; XP 178,405; THAC0 18 | all the same; items gone (AC 10) |
| DURGIN | male dwarf F/T 6/6, age 70; **STR 18(00)** INT 13 WIS 18 DEX 13 CON 14 CHA 15; HP 38; XP 78,729; THAC0 12 | the same; his 18/00 was the Gauntlets' (Pool effect 0x26, dropped): **kept as his own** |
| FAELAR | male elf F/MU 6/6, age 190; STR 18(27) INT 15 WIS 13 DEX 13 CON 14 CHA 17; HP 29; XP 80,608; THAC0 14 | the same; spell book byte for byte (16 spells) |
| GARRET | male human fighter 7, age 28; STR 18(00) INT 15 WIS 16 DEX 12 CON 16 CHA 14; HP 67; XP 172,108; THAC0 11 | the same |
| NESSA | female human MU 6, age 39; STR 15 INT 16 WIS 18 DEX 14 CON 16 CHA 13; HP 29; XP 175,513; THAC0 19 | the same; spell book byte for byte (25 spells) |
| TOMAS | male human cleric 6, age 31; **STR 18(00)** INT 13 WIS 16 DEX 14 CON 15 CHA 15; HP 34; XP 180,649; THAC0 15 | the same; 18/00 from the Gauntlets of Ogre Power: **kept** |

Every member: 300 platinum, no item (AC 10), status OKAY, HP full. Pool's coins, gems, jewellery and every item stay
behind (the Manual of Bodily Health unread, as Jeremy's rule). THAC0s are without weapons now.
- **The Strength bytes** (record 0x10-0x11, a pair; 0x1C-0x1D the percentile pair): the **first** byte now holds the
  race-and-sex percentile cap, the second the real score (which the sheet shows): ALWYN 0x32 (50) / 16, DURGIN 0x63
  (99) / 18, FAELAR 0x4B (75) / 18, GARRET 0x64 (100) / 18, NESSA 0x32 (50) / 15, TOMAS 0x64 (100) / 18; as main chat
  128 read the code. DURGIN's percentile stays 100 (not clamped to the dwarf's 99). **The players' fix does not clear
  it**: ALWYN removed (`ALWYN.GUY`) and added from CURSE keeps 0x32 / 0x10 (save B, `p89/import/curse/saveB`). What it
  does in play (when a Strength effect ends) is not yet seen.
- **Effects** (`.FX`): DURGIN keeps 0x61, 0x1A, 0x2F; his 0x5A (poison save) and 0x26 (Gauntlets) dropped; FAELAR keeps
  0x6B; ALWYN's 0x59 and TOMAS's 0x26 dropped: as main chat 159 read the code.
- **The clerics' spell book loses ANIMATE DEAD** (Pool's spell 36: book byte 35 is 0 in Curse for both clerics, seen
  in saves A and B); every other book byte is copied. Main's reading said the 56 bytes are copied as they are: a
  difference to find in the code (main).

**Learnt** (poolrad / curse Inboxes): a hit before a caster's turn clears CAST for that round (Talonius v1.3
cbtacts.pas: castAllowed, reset each round; scrolls still offered), so the guards' first round decides how many holds
land; a charmed foe stays on the field as an ally when the fight ends; FAELAR (AC 3) in a front slot dies in the
guards' round 1; the import's steps above. **Open:** the Strength bytes in play (an Enlarge or Strength wearing off);
the clerics' lost ANIMATE DEAD (where in Curse's code); the Player's tools in Curse (orig.py, game.py, hooks are
Pool's: Curse play by program needs them ported, or main's map).

## Player 88 (2026-12-02): the finale's loadout review (movement settled: the byte was stale); M13b: THE GAME WON (p88k1), the dead raised, City Hall's end

Lab `p88/` (copied from `p87/`). Unattended (the Lead's 07:56). Times from `date`.

**Movement, settled (*code* + *seen*):** the save's movement byte 0x11C goes **stale after a money move**: Talonius'
v1.3 money.pas PoolMoney / ShareMoney / TradeMoney change only the load word (0x102), while the movement is worked out
again (charhlp.pas RecalcStats: armour, then the load over the allowance: 512 / 768 / 1024 cap it at 9 / 6 / 3) at
VIEW (viewchar.pas), at every fight's start (combatst.pas InitCreatureCombatData) and every turn (combat.pas
CreatureAction). So `ledger.movement` was right and p87q1's "game" figures (TOMAS 3, NESSA 9) were the stale byte: in
a fight TOMAS moved 6 and NESSA 3. Over Players 84-87's 563 member saves the byte and the rule agree in 527; the 36
others all follow a money move (rewards, piles, the shop's pool). **Second look:** p88a1 / p88b1 VIEWed every member
after the pool (`ready <NAME>` alone) and the checkpoint's byte then equals the rule for all six. Plans.py's own
`coins` note had it already (GAME.OVR 0x250D5 / 0x2165C). **Tool:** `ledger.fight_movement` and `ledger.item_weight`
(a stack weighs count x weight: DURGIN's "20 Arrows" weighed 200), `grade.py`'s MOVE and `precheck` read the rule,
not the byte (the byte printed beside it); `precheck move=6` (Jeremy: 6 from armour is fine); `ledger_tests.py` 3/3.
`pooltake ..., LEAVE rest`: the pool's leftovers stay in the shop (no TAKE, no SHARE).

**The finale's loadout review** (from `p2start/p87q1_t87home`; the door review repeats it at 5:7 3,6):

| member | fight movement at t87home | done (p88b1, `p88_01_load.plan`) | at `l88home` |
|---|---|---|---|
| DURGIN F6/T6 (Plate Mail +2) | 3 (over 1,130) | dropped his 20 heavy arrows (200), 8 arrows, the Cause Blindness scroll; coins to the pool | **9** (over 695) |
| ALWYN C6 (Plate Mail) | 6 | 450 pp | **6** (850) |
| GARRET F7 (Banded Mail +1) | 6 (860) | 2,000 pp, the party's 104 jewellery | **12** (439) |
| TOMAS C6 (Plate Mail) | 6 | 2,699 pp | **6** (651) |
| FAELAR F6/MU6 (Plate Mail) | 6 | 800 pp | **6** (825) |
| NESSA MU6 | 3 (1,497: 1,229 copper) | NESSA's 4 Darts bought (the pool turned to platinum: the copper ~12 gp), 230 pp, the party's 151 gems; two unusable Long Swords and the Silver Mirror dropped | **12** (367) |

(p88a1 did the same but left the gems and jewellery in the shop's pool: discarded, p88b1 redone from t87home.)
Every consumable, for the finale (doctrine.md layer 3, "The finale"):
- Potions: DURGIN 2 Extra Healing, ALWYN Extra Healing and 3 Healing, TOMAS 3 Healing: the front line under half,
  guards or him. GARRET's Giant Strength: in the guards' last rounds (blows alone count on him). NESSA's Speed: DURGIN's,
  if NESSA's Haste is lost (one Haste only: FAELAR doesn't know it).
- Wands: FAELAR's Paralyzation (22) on free guards; Lightning Bolt (3) on a line of guards clear of ours; the Magic
  Missile wands (TOMAS 35, NESSA 33): guards only (spells don't take him).
- Scrolls: ALWYN's Hold Person and Prayer (3-spell scrolls) in the guards' fight; FAELAR's Stinking Cloud and
  Fireball scrolls on the guards (Fireball hardly matters on 87 HP: last); the Cure Light Wounds scrolls are on
  magic-users who can't read them (NESSA, FAELAR) and the clerics' packs are full (16 items): not used; the
  Restoration scrolls (22, 43 spells): nothing drains here, kept (no load to spare for selling: the price comes back as coins).
- Rings: the guards' 12 Rings of Protection +3, READY one each in his first round. The Manual stays unread.
- Not in this party: the Necklace of Missiles, the Javelin of Lightning (Jeremy's loadout had them).

| run | result |
|---|---|
| p88a1 (08:03) | `p88_01_load.plan` from `p87q1_t87home`: the drops, the pool; the gems and jewellery left in the shop (my plan's `LEAVE rest`): discarded |
| p88b1 (08:07) | the same with the gems to NESSA and the jewellery to GARRET: **`l88home`** -> `p2start/p88b1_l88home` |
| p88c1 (08:16) | `p88_02_valjevo.plan`: Phlan to 5:6, 5:3 by 0,12, the road's giants PARLAY MEEK / HARASH, the well's text but no dive (the dive is a forward press facing N **on** 15,10: ECL5 block 3's on-move 0x9AD7), the gate RHODIA; stopped: no route to the false Tyranthraxus (3,1) |
| p88d1 | from `v88well`: `keys dive up`: GARRET dove, "AND YOU FIND A SWORD!" (0x4A65 bit 32; 6 HP of water; the sword left: `lightloot`); stopped at the garden's hedge (map 5:5 wall 9) |
| p88e1 (08:21) | the hedge cut (ECL5 block 5 0x9B4B: one random member saves vs poison or takes 201, DAMAGE 128,1,1,200,0): passed twice; **the false Tyranthraxus PARLAY ABUSIVE fought** (the party's rating, 50-62 by GAME.OVR's figure, plus 0x6DCF reached 85: block 5 0xA9DA), won on rules, 0x4A65 = 96; giant snakes at the rest (won); stopped: my "GO DOWN THESE STAIRS: YES" led into the medusa room at 5:7's entry (5,7): NO there |
| p88f1 | from `v88s`: **`v88hall`** (5:7 3,6, rested; the chapel's flag 0x4A6A clear; no Genheeris: 0x4A6D 0) |
| p88g1-i1 | `p88_03_finale.plan`: the loadout at the door (the order, the Gauntlets (+3, Ogre Power's effect 2683, the false one's) to DURGIN, NESSA's Speed to DURGIN) **`f88door`**; g1 the precheck refused SEARCH on; h1 the stairs at 3,6 S answered NO (YES is the way to the guards); i1 the guards' menu had no answer |
| **p88j1 (08:37)** | **a loss**: the guards won by key turns in 7 rounds, nobody dead (clouds on 27,13 / 25,13, holds on the contacts, blows on the held, NESSA's Charm on one); **his first breath before our menus took the NW line: GARRET 49 -> 9 (a saved 40), TOMAS 27 -> dead**: stopped (a cleric) |
| **p88k1 (08:44)** | order DURGIN, GARRET, FAELAR, NESSA, ALWYN, TOMAS (GARRET and ALWYN on the NW line): **the guards in 9 rounds, nobody dead**, the last two kept held while ALWYN and DURGIN drank Extra Healing and the clerics cured, then Haste, Prayer, Giant Strength; two CONTINUE rounds (ALWYN's Healing potion: 41/41); **no breath before our menus**; his round 1: 45 damage to him (35/80) and FAELAR (18) dead; round 2: DURGIN dead, he at 14; round 3: **TYRANTHRAXUS fell** (GARRET's and the clerics' hasted blows). **0x4ABA = 254: THE GAME WON in the original**, the script walked the party to New Phlan: `f88won` -> `p2start/p88k1_f88won` (two dead in his fight: Player 29's rule, as p45i5) |
| p88l1, p88m1 | `p88_04_end.plan`: stopped at the bishop's DIRTEN question; then the temple answered NO by the town rules |
| **p88n1 (08:58)** | spare gear sold (GARRET's swords and Ring of Fire Resistance, TOMAS's Sling and sword), 1,100 pp traded to each of the dead, **RAISE DEAD for DURGIN and FAELAR** (CON 15 -> 14 each), the inn, **City Hall: "CONGRATULATIONS! YOUR QUEST IS OVER!"** (0x4ABA = 255; ~45,000 XP each, gems 200, jewellery 100): **`e88done`** -> `p2start/p88n1_e88done` (all six alive, all full). **M13b recorded** (FAIL on the loose stone, not on this way, and the grade's Friends scroll; the 254 row passes at `f88won`) |

**Learnt** (poolrad Inbox): the save's movement byte is stale after a money move (above); the well is a forward
press facing N on it; the false Tyranthraxus's garden costs a poison save a crossing; ABUSIVE fought him (our rating
under 85 by GAME.OVR's figure: 0x6DCF adds); 5:7's stairs: NO at the entry, YES at 3,6 S (the guards); **with six
members his lines from 27,13 run N through slots 1 and 6, NW through 2 and 5, NE through 3; slot 4 (26,11) is off them
all** (main's "slots 4-5 never" was a seven-member formation); keep the last guards held, not killed, until everyone is
cured and the Haste is cast. `lightloot on` (Player 43's) POOLs every member's money **and gems** into a pile and
leaves it: p88e1 left ~6,180 pp, 159 gems and 105 jewellery at the false Tyranthraxus's pile (no use after the finale:
Curse's import keeps no item or coin; but the Raise Dead money had to come from sold gear). **Open:** the loose stone
(map 5:3 0,2, the west yard: block 3 loads map 3 on an entry facing N or W; not reached); NESSA's Friends scroll; the
guards' pile gave 4 of 12 rings (the take stopped at "TREASURE LEFT"); the Lead's ruling on the win with two dead
(raised after).

## Player 87 (2026-12-02): M12 finished (the caves' trip 3, City Hall, the Zhentil outpost won) and M13a (Stojanow Gate taken)

Lab `p87/` (copied from `p86/`). Unattended (the Lead's 05:22). Times from `date`.

**The core** (`doctrine_tests.py` 13/13, the two new tests fail on Player 86's core): a foe fighting on (effect 95)
draws one free fighter only, the nearest not holding a fallen troll nor sent to hold one (`_fo_walker`; p86a3 f03_r05:
GARRET stays on his troll), the magic-user's Magic Missile not from one sent to hold; a Fireball's aim adds the full HP
of every troll it can drop (E2's fire rule: no return timer), so two weakened trolls away from the envoys draw it (test
8, p86a1 f03_r01 with the trolls moved). **The arena** (Combat's `ask` mode, `pool_throne_room_doctrine`, seeds
50010001-04, lab `p87/arena1/`): **1 won of 4** (50010002), the other three lost in wave 3 as before (Combat Chat 85's
core: 0 of 4); ours' numbers, untrusted mechanics as its summary lists.

**The tool:** an ATTACK ALLY prompt made every figure of the refused figure's name "no foe" for the rest of the fight
(p87a1 508.8 s: GARRET's second blow at kobold 13; every KOBOLD then idle while the party guarded): now one figure, and
the name only when a second figure of it is refused (`tactics.py`, Player 82's Hassad case still covered).

| run | result |
|---|---|
| p87a1 (05:26) | `p87_01_trip3.plan` from `p2start/p86b1_k84inn2`: the rest outside, 14 band fights on the walk in, the precheck at 6,2; **the king's guards won by key turns** (3 trolls, 3 boars, 24 kobolds, 4 leaders; Haste from camp): two clouds on the trolls, Prayer, Sleep on the boars, the three fallen trolls held by ALWYN, TOMAS and FAELAR beside the cloud until it lifted; GARRET 0 (walked into the boar fighting on, bandaged by TOMAS), the kobolds finished by DURGIN on QUICK (the ATTACK ALLY bug above); cured to 55/67 in camp; the king's pit (0x4A8D 6, 0x4AB6 254), the efreeti's bottle (PULL, NO: 0x4AD3 1, NESSA's Efreeti Bottle 35,000 gp), the wealth (0x4A8D 7); the walk out's lizard men left GARRET down: stopped (no `tripend`: added) |
| p87a2 (05:47) | from `k87wealth`: home, **`k87inn`** (all six full) -> `p2start/p87a2_k87inn`. **M12c recorded** (FAIL on the grade's town flags and the efreeti's text: the tool logs no TEXT for the PRESS ENTER screen after NO; the flag and the item are the proof) |
| p87b1-b3, p87c1 | `p87_02_hall.plan`: **City Hall paid the kobolds** (0x4AB6 255); the scribe stopped on FRIENDS (already in NESSA's book: the game's list leaves it out); c1 without it: NESSA scribed Charm Person, Protection from Evil, Strength, Invisibility, Protection from Normal Missiles; TOMAS's spare Chain Mail left: **`h87done`** -> `p2start/p87c1_h87done` |
| p87d1 | `p87_03_outpost.plan`: stopped at a wilderness SMALL DARK CAVE with no answer (LEAVE added) |
| p87e1 (06:05) | from `z87out`: **the Zhentil outpost WON, first try** (Player 83 lost 5): the guards' door (three fights), Haste and Prayer from camp at 4,0, key turns: **the dwarf's group** (FAELAR's Fireball on 29,16 and both clerics' Hold Person on the dwarf and the aides in round 1: 18 down; NESSA's Sleep on the west flank) won with nobody below 25; **the commandant's group** (Al-Hyam, the commandant 100 HP, 24 corporals, 20 aides): NESSA 29 -> 5 -> 0 before she could cast, FAELAR's Fireball lost twice to hits before it went off; Al-Hyam held and killed, **the commandant held in round 2 and killed by GARRET and DURGIN**, the corporals held as they reached FAELAR, his third Fireball on the west group (22,13: ten), then Sleeps and a cloud on the aides and the helpless killed one by one; FAELAR at 4, NESSA out to the end, nobody dead: 0x4A5A 1, 0x4AB4 254; **`z87done`** -> `p2start/p87e1_z87done`; **M12a recorded** (its rows pass; the Bivant row reads 255, paid) |

| p87f1 (06:44) | `p87_04_home.plan`: the walk home's nomad band stalled: two refused aims on two nomads made every NOMAD "no foe" (tactics.py fixed: a figure after two refusals on it); stopped by hand, not a loss |
| p87g1-g3, p87h1 | g: the 7:26 boat question had no answer (TAKE added); **h1: home, City Hall paid the Zhentil message** (0x4AB4 255; Cadorna named a traitor, Urslingen's summons): **`m87done`** -> `p2start/p87h1_m87done`; **M12d recorded** (every report and XP floor PASS; FAIL only on the grade's load flags) |
| p87i1, p87j1 (07:21) | `p87_05_stojanow.plan` (M13a part 1): the load audit (coins moved within each member's band: DURGIN and ALWYN 3 -> 6; the potion trades to ALWYN failed silently: 16 items); i1 stopped at the trader's text-less menu (`answerfrom ...PARLAY*1`); **j1: the wagon bought, the toll, the west tower by surprise: two Fireballs and FAELAR's second, won in 2 rounds, nobody hurt** (`s87w`) |
| p87k1, p87l1 | `p87_06_gate.plan`: no east garrison came at 4,5; l1 met the gate's bugbears **from outside** (7,10; two clouds, Hold Person, Sleep: won, nobody below 27) but the gate stayed untaken (0x4AB9 0) |
| p87m1, **p87n1 (a loss)**, p87o1 | the wall: **event 13 at 7,6 / 8,6 (0xB081) fights whatever the answer and loads both garrisons** (2 x LEVEL 6 MU, 2 aides, 6 ettins) though the west one was dead: their two Fireballs went first, ALWYN and FAELAR 0, NESSA 1 in round 1: stopped (reload rule); o1: no route to 11,5 avoiding 7,6 |
| **p87p1 (07:42)** | `p87_08_east.plan` from `s87east` (west tower beaten, before the bugbears): **the east tower by surprise** (two Fireballs, FAELAR's second and a Magic Missile: won in 2 rounds, nobody hurt), rest, then **the bugbears met from inside** at 7,7 (event 8: surprised; two Fireballs: 15 of 16 down at once), **"YOU HAVE TAKEN THE GATE!"** (239.6 s), home by the boat, **City Hall paid** (0x4AB9 255): **`s87done`** -> `p2start/p87p1_s87done`; **M13a recorded** (every row and XP floor PASS but the grade's loads: the reward's coins put DURGIN and TOMAS at 3) |

**Stojanow's gate, from the script** (ECL 2:9, read twice: the event table 0x9D7B-0x9D84 indexed by the square's value
& 31; 0xA617-0xA702; 0xA41A-0xA476; 0xAD0E; 0xB081; 0x9920; *seen* p87l1 / p87n1 / p87p1): "the gate taken" (0x4AB9 =
254, which City Hall pays) is written only after 0xA60E with the bugbears beaten: **the order is each tower's room, then
the bugbears met from inside at 7,7 / 8,7 (event 8: "BUGBEARS WERE WAITING ON THE OTHER SIDE OF THE GATE", surprised;
its win takes the gate)**. Met from outside (7,10, 0xA72C) the bugbears set only bit 16; then, with a tower still manned,
7,6 / 8,6 (event 13) brings both garrisons whatever the answer, and the one-garrison wall fight (0xA3FC) is at the
towers' stairs (4,5, 11,5) under the alarm; with both towers beaten and the bugbears met from outside, no event takes
the gate. Second look: Player 35's `s35g` (towers first; the bugbears "came out to 8,7", the inside event) reads 0x4AB9 = 254: taken, as the reading says.

| p87q1 (07:49) | `p87_09_town.plan`: the shop's pool and `pooltake` from `s87done`: **`t87home`** -> `p2start/p87q1_t87home` (Phlan's inn, all full); the pool gave the platinum back as asked but the copper (1,229) went whole to NESSA ("rest") and the silver back to everyone: movement (the save's byte) DURGIN 3, ALWYN 6, GARRET 9, TOMAS 3, FAELAR 6, NESSA 9. **`ledger.movement` disagrees with the game's byte** (TOMAS: the model 6 with or without coins, the game 3; NESSA: the model 3 at 1,497 over, the game 9): the band rule above is the model's, unconfirmed: open |

Learnt (poolrad Inbox): the commandant's group in the original shoots and swarms at once (NESSA 29 -> 5 in round 1,
out of contact): a caster's delayed Fireball is lost to any hit before it goes off; Hold Person on the commandant
works (round 2) and a held one dies to two fighters. Open: **the finale's loadout review before M13b** (movement from the game's byte: DURGIN and TOMAS 3; the ledger's
model disagrees, see p87q1); the Genheeris deal (the Lead's call, markers M13b); NESSA's Friends scroll (not scribable
for her: FAELAR's?); the efreeti's text not logged (a PRESS ENTER screen).

## Player 86 (2026-12-02): the throne room's crash found (a boar's FIGHT_ON freed twice); layer 2 from sources

Lab `p86/` (copied from `p85/`). Unattended (the Lead's 04:01: the crash first).

**The crash, "Runtime error 204 at 00B0:013A", is a bug in the original** (original-bugs.md #23; main chat 139's
"00B0:0136" at tpseed 39600016 is the same, its 6 likely a misread A). How it was found, every step read-only:
- **00B0 is an overlay stub** (the running image, `orig.Mem`, load segment + 0xB0: `CD 3F` header, the overlay's code
  0x1937 bytes at GAME.OVR 0x2AEEA, 23 entries). Walking the stubs in TP's reverse-`uses` order (`fixmain.pas`, the v1.3
  tag of Talonius' rebuild) it is the 25th, followed by the non-overlaid CharHlp's code: **unit FxEngine**.
- **013A** is the return address of `CALL FAR 0AF8:0254` (System.FreeMem) at overlay offset 0x135 (GAME.OVR 0x2B01F),
  inside the routine at entry 0x0026 (`55 89 E5`): **RemoveEffect** (the only FreeMem in the unit; unlinks one effect
  node from a creature and frees it). Second look: the stub's entry table and the call's bytes agree.
- FreeMem (TP 6 heap, System 0AF8:03D3) raises 204 when the pointer is at or above HeapPtr (03EB-03F7) or when a free
  block already starts there (041E-0422): **a double free**, unless the first free merged the node into a free block
  just below it (then it passes silently: why some boar fights survive).
- **The path** (the rebuild's source, read only): the timed-effect walk (GameTime's expiry) removes an expired
  **FIGHT_ON (effect 95)** with its handler; the handler (a boar still fighting at 0 HP "falls dead") marks the creature
  dead, which removes the hp-zero effects **by id, FIGHT_ON among them**, so the node still linked is unlinked and
  freed inside the handler; back in the outer RemoveEffect the node is no longer in the list (it writes through a nil
  `prev`) and is **freed again: 204**.
- **Second look in our runs** (field snapshots, record +0x7F's list): just before each crash a live WILD BOAR carried
  effect 95 and nothing else: p85c1 `logs/p85c1.field/f02_r08.json` figure 9 (4 HP), p85d1 `f02_r09.json` figure 10
  (1 HP); p85e1 (no field files) had boar 10 at 3 HP at its last TURNSTATE (log 610.0 s). A boar killed outright at 0
  HP (CAN_FIGHT_ON, effect 99) revives at 6 - overkill HP with FIGHT_ON for 1d4+1 rounds; the crash comes when that
  timer runs out with the boar still standing. Boars are in waves 2 and 3, never wave 1: all five crashes.
- **Suspects ruled out:** the lab's DOSBox memory (the game never calls OvrInitEMS, TP uses no XMS; the bug is in the
  game's logic, the heap's layout only decides 204 or silent); the tool and OP_TRACE (main chat 139's crash was QUICK
  only, in main's lab; e1 had no key turns); the MANUAL cure (e1 had none); the clouds (c1 had none on the field);
  the figure count (the game's arrays hold 72).
- **What the Player does:** a boar standing at 1-6 HP with effect 95 is killed before its timer runs out (a blow then
  takes the hp-zero path with the creature already disabled: no second free). The doctrine's E5 and the core carry it.

**Layer 2 redrafted from sources** (`docs/strategy/doctrine.md`, for Jeremy to correct): the Cluebook (via
ai-business-ideas research section 7), the CRPG Addict and the GOG thread (read again 2026-12-02), our *seen*/*code*
lines, every line tagged; E1-E9 keep their ids (the core cites them), E10 special movers, E11 thri-kreen, E12 talk
first. New *code* lines: a troll downed by fire or acid gets no return timer (EffTrollBurn); the boar fighting on.

**The core and the tool** (`doctrine_tests.py` 10/10): step 1b, a foe fighting on (effect 95) is struck by everyone in
reach, a fighter walks to it, a magic-user's Magic Missile; an attack order walks past adjacent kobolds when its target
isn't adjacent; **spell range as the game measures it** (`in_range`: a straight step 2, a diagonal 3, within 2 x range
+ 1; Pathing's line walk); **an area spell's fallback aim never takes one of ours** (p86a2); a USE's shield re-ready
gives up after two refused READYs (p86a1). Open for the core: step 1b sends everyone, holders too (p86a3 f03_r05: I
kept GARRET on the troll's square by hand); `go` recomputes at each member's turn, so a Fireball meant for the trolls
went to the envoys (p86a1 wave 3: casters weigh double).

**The throne room** (`p85_01_throne.plan` from `p2start/p84n1_k84door2`, key turns every round; times from `date`):

| run | result |
|---|---|
| p86a1 (04:17) | horde won in round 8, nobody down; ballista wave won (16 rounds; FAELAR to 0, cured to 1; **two boars fought on and were killed by blows: no crash**); envoys' wave: both boars slept and killed in round 1, both envoys held, troll a killed; **stopped by the tool** (ALWYN's shield re-ready looped, 1429.5 s) with troll b at 4 HP: not a loss |
| p86a2 (04:40) | horde won in round 8, but **TOMAS under our own cloud** (the fallback aim) went to 0 and stayed out; ballista volley: TOMAS and FAELAR dying: **a loss** (stopped, P6) |
| p86a3 (04:51) | **won all three waves**: horde in 3 rounds (NESSA's Fireball on 24,10 dropped 31, troll a by fire: no return timer); CONTINUE: GARRET's potion and five cures (252/274); ballista wave: FAELAR's Fireball on the boars and the kobolds, NESSA's cloud, the boar fighting on killed; envoys: TOMAS's and ALWYN's holds, the last boar killed while fighting on, both envoys killed; NESSA down (the envoys' spells). Checkpoint `k84throne` (869.1 s) -> `p2start/p86a3_k84throne`. The walk out's first band won, then the down rule stopped the run (no `tripend` leg) |
| p86b1 (05:08) | `p86_02_home.plan` (`tripend k84throne` after the throne room) from `p86a3_k84throne`: the walk out's band at 8:27 6,16 won (GARRET 3/67, DURGIN 7/39, NESSA still down), the down rule's leg home, the plan's cures and the inn: **`k84inn2` reached** (553.9 s): all six alive at full HP, ALWYN's Hammer +3 still readied -> `p2start/p86b1_k84inn2` |

Open: the take rule gave the throne room's second Two-Handed Sword +2 (4,000 gp) to PRINCESS FATIMA just before the
script took her out of the party (p86a3 865.1 s, 892.3 s): loot goes to party members only when an NPC is leaving. ALWYN
stays in `OP_NOQUICK` (Combat Chat 85: QUICK throws his Hammer +3; the Lead 05:15).

Learnt (Inbox lines in poolrad.md): a member cured while unconscious stays out until the next wave (p86a1 FAELAR,
p86a2 TOMAS); no cure reaches a member inside a Stinking Cloud (p86a2 ALWYN: no TARGET, the cast spent); a caster hit
before his turn loses his CAST (the clerics' cures failed three rounds running in p86a1: cure from out of contact).

## Player 85 (2026-12-01): teaching the Player to play: the doctrine, the decision core, the pre-fight check, the turn report

Jeremy (20:23, through the Lead): "We are going to have to teach the player to play." Lab `p85/` (`reload.txt`; `kf.sh`
one key turn, `reload.sh` now writes the turn report after each try). From `p2start/p84n1_k84door2` (the door).

| item | what | where |
|---|---|---|
| the doctrine | `docs/strategy/doctrine.md`: layer 0 (party combat, any game: P1-P6), layer 1 (Gold Box AD&D mechanics: M1-M12), layer 2 (enemy types: E1-E9, first cut), expedition (X1-X5), layer 3 (supplements as plans; the throne room's first) | docs |
| the decision core | `doctrine.py`: `decide(snap, member, state)` one member's order (cast with cells / hold / move / attack / guard / weapons), the `why` starting with its rule ids; `plan_round` every member's (the field file's "doctrine says" block). Pure: runs on saved field JSON (`python3 doctrine.py <field dir>`) | tools |
| tactics.py rebuilt | `choose()` and `_fight()`'s move rules now ask the doctrine; the patch layers are gone (`priority` / `horde` lists, `OP_TACTICS=horde`, `OP_PLAN4`, `OP_HOLDDOWN`, `OP_HOLDCORNER`, `_sweep_cell`, `_fireball_stepup`, `_step_back`, `_hard_persons`, the focus walk, the advance walk, the reach-none walk). Kept: the menus, aim and MANUAL, USE, scrolls, `uses`, `prep`, `spare`, TURN, BANDAGE, the field and key turns, the plan directives (`OP_FLIGHT`, `OP_GOTO`, `OP_MOVETEST`, the boss rule), the spell gate (`gate()` -> the doctrine's `cheap`: no attack spells; cures are never gated). A key turn's `rules` (or `go`) is the doctrine | tools |
| open list fixed | (1) the fight's USE on a long item page: the light's limit is the page's rows x2 + 8 (p84q1: 12 rows down), and a READY that fails (hands full: TOMAS's mace and shield) unreadies the shield (or the weapon) and readies it again next turn; GARRET's Potion of Healing drunk in p85d1 (273.1 s). (2) The hold-down walk comes from the doctrine at every turn, `rules` included. (3) A fallen troll under our cloud: the holder stands beside it (E2) until the cloud lifts; ordered cells in a cloud are reachable. (4) MOVE orders route by the shortest walk, to the nearest reachable cell when the goal is taken (never greedy steps). The hold goes to the fallen troll's **corner** (x, y): it rises there (p40t1) | tools |
| the pre-fight check | `precheck [waive=NAME:WORD,..]` (plans.py `Precheck`): stops the run when a member has no weapon readied, a better usable weapon unreadied, his picks unmemorized, SEARCH is on outside a marked area, or his load leaves him under the movement his armour gives (Jeremy 20:44: movement 6 from armour is fine). NPCs (`OP_LEAVERS`) noted only. **First catch (p85a1): SEARCH was on in the door save** (8:13 isn't marked: its kobolds 1 in 20 steps); p85b1: DURGIN 6 (9 without his coins and spares), waived for the throne room (no town at the door) | tools |
| ALWYN's Hammer +3 | **the step found:** readied in `p83o1_b83camp`, in the Buccaneer base fight's treasure pile after p83p1's fight (log 692.1 s, TEXT HAMMER +3) and TAKEn back unreadied at 702.5 s ("take: Hammer +3 ... for member 2"); every save after it has it unreadied until p84n1's `ready`. How it left his hand in the fight (a thrown hammer?) is not confirmed. The precheck now catches it | lab |
| the turn report | `turnreport.py <log>` -> `<log>.turns.txt` (round by round: member, HP, action, spell, target, HP dealt in his window, HP taken by his next menu) and `<log>.turns.jsonl` (the shared format, below), with a SCORECARD (rounds, party HP lost, members down, spells cast in a fight the gate called cheap). tactics.py logs a `TURNSTATE` line at each member's menu | tools |
| the tests | `doctrine_tests.py`: 7 calls on saved snapshots (p84r1 round 1 clouds the trolls; no Hold Person or Sleep on kobolds alone in 120 rounds; p84m1 a caster on a fallen troll; p85d1 the ballista wave's cloud, Fireball and cure): run before any try | tools |

**The tries** (`p85_01_throne.plan`: the door, `search off`, `precheck`, key turns every round; I decided every round
from the field and the doctrine's lines; times from `date`):

| run | result |
|---|---|
| p85a1, p85b1 | the precheck refused (SEARCH on; DURGIN's and GARRET's load): fixed in the plan |
| p85c1 | **the horde won in round 6, nobody down** (two clouds and Prayer in round 1; the Fireball in round 2; three casters on the fallen trolls); the ballista wave: FAELAR's Fireball on the boars; **the original crashed** at 684.5 s: "Runtime error 204 at 00B0:013A" on screen (`logs/p85c1_stop.png`), ~60 s after the last key, during the foes' turns |
| p85d1 | **the horde won in round 5, nobody down**; between the waves GARRET's potion and three cures; the volley: TOMAS 0 (dying, cured to 2), NESSA 4; NESSA's cloud on three boars, FAELAR's Fireball (84 HP in his window), four boars dead by round 9; **the same crash** at 632.9 s (`logs/p85d1_stop.png`, the same text and address), 60 s after ALWYN's TARGET |
| p85e1 | **no key turns: the doctrine alone** (`p85_01b_rules.plan`): **the horde won in 5 rounds, nobody down; the ballista wave won too** (13 rounds; ALWYN down once, cured) with no crash; the envoys' wave (2 trolls risen or new, 2 boars, 2 envoys, kobolds) began at 106 HP after CONTINUE rounds that cured nobody above half: four down by round 4 (**a loss**); **then the same crash** at 675.4 s (`logs/p85e1_stop.png`), after NESSA's BANDAGE, not a cure |

**Not losses:** c1 and d1 were winning when the original stopped; e1 was a loss before its crash. **Three crashes,
same text and address, in the throne room's second and third waves, each about a minute after the last key during
the foes' turns** (after a MANUAL cure, a MOVE attack, a BANDAGE): not the cure's aim. The crash (65 figures on the field: the
tool's BEAT; Talonius' rebuild has 72 arena slots, so not the plain count) is on the board for Combat and the Lead.

**What the Player needs from Combat's arena** (Jeremy approved 20:30, Combat from 2 Dec, on main's plan_fight lab):
- **Scenarios** from a door save or a field snapshot (the party's records, the foes, the map and placement), so a set
  battle (the throne room's three waves back to back, the outpost's two groups) can be replayed in ours many times.
- **An interactive round mode:** the arena stops at every member's menu, writes the same field file and reads the
  same `.orders` lines (field.py's syntax: cast/use/move/attack/guard/rules), so the Player's key turns and the doctrine
  run unchanged against ours first.
- **The doctrine as a player:** `doctrine.decide()` on the arena's snapshot (it is pure), N seeds a plan, the win rate,
  and the rounds where it and a hand order differ.
- **The shared turn format** (`turnreport.py`'s JSONL: game, source = original | arena, run, fight, round, member,
  action, spell, targets, dealt, taken, hp, why, gate, foes_up, party_up) written by the arena too, so a turn report
  reads the same from either.
- **Learnt (for the core, next run):** between waves the core cured only members below half (E9), and the volley and
  the third wave then found the party at 106-174 HP: before a known next wave, cure to near full (X2 over E9's bar);
  Prayer was missing from the core (added after p85e1's start: M5).
- **Drills:** small fights that teach one rule at a time (a troll held down, a cloud aimed past the line, a Fireball
  aimed with nobody inside, a cure between waves), each with the doctrine's expected call (doctrine_tests.py's form).

## Player 84 (2026-12-01): the wyvern and its nest; the throne room stopped at five losses (for the Lead); the spell gate

Lab `p84/` (`reload.txt`, `kw2.sh`: a 90-second key-turn wait, `kf.sh`: one key turn, the round's party, standing foes
and memory). From `p2start/p83s1_t83train` (the inn).

| stretch | plan | runs | result |
|---|---|---|---|
| the wyvern, its nest | `p84_01_wyvern` | p84a1-c2 | **the LARGE cave can't keep the wyvern last**: it lands at 10,15, east of the rubble slope (13,9: WILL YOU GO UP? wakes it, 0xA998; from the west the party tumbles, 0xA952) and the wyvern's ledge (14,8): the wyvern is the first fight. a1 FAELAR killed by its sting (walked up by the rules); **b1 won by key turns** (Magic Missiles, the fighters; nobody hurt), **the nest** (0x4A8E = 2: 2 gems, 2 jewels, a Ring +1); b1's way out looped (8:27's cave menu: LARGE again: `answerfrom ...|EXIT`); c1 a gnoll band at 7:26 downed GARRET and FAELAR (the down rule); **c2 home**: `p2start/p84c2_k84inn` |
| the throne room | `p84_02_throne`, `p84_02b_gear` | p84d1-m1 | d1-d3 the camp's Prayer missed TOMAS with seven in the party (PRINCESS FATIMA joins at 1,3): Haste only; **e1, e2 lost** (the rules: the walk had spent the spells); f1-h1 stopped (spells spent on the walk: the tool's QUICK, then `OP_NOQUICK`; a displacer band dropped NESSA); **i1** (rest outside at 8:27 6,16, the Lead 18:40; key turns): the horde won, **lost** in the ballista wave (no cures left); k1 stopped (the CONTINUE rounds' cures ignored `spare`: fixed); **l1 lost** (a fallen troll rose at full HP while I mopped up sleepers); **m1** (the door save): the horde won, **lost** in the ballista wave. **Five in a row: stopped, losses.md, board Requests 19:47.** n1: the door's gear (ALWYN's Hammer +3, NESSA's spares): `p2start/p84n1_k84door2` |
| the gate's check | `p84_02c_gatecheck` | p84o1 | the walk in from `p84i1_k84out` with the gate on |
| the throne room, the Lead's (a) | `p84_02_throne` | p84p1-t1 | five more from `p2start/p84n1_k84door2`, every member ordered every round: **p1, q1, r1, s1, t1 lost** (losses.md); r1 won the horde with the trolls held; **Jeremy's decision (the Lead 20:23): no more tries, the Player is taught to play (Player 85)** |

- **Tool changes (my lane):** **the spell gate** (tactics.py `gate()`, the Lead 19:39): at a caster's menu, weapons only
  when the estimate is cheap: the rounds the party's weapons need (fighters sweep foes under 1 HD, a blow a fighter
  level) and the damage the standing foes deal meanwhile (hit chance against the party's mean AC x their dice, from
  the figures' records: THAC0 +0x110, AC +0x111, attacks +0xA1, dice +0xA3/+0xA5/+0xA7), under 15% of the party's HP,
  no member droppable by the foes touching him, no special foe by name (`GATE_SPECIAL`); one `gate:` line a fight in the
  log when the call changes; `OP_GATE=0` turns it off. v1 estimates a member's weapon by class (fighter 7, cleric 5,
  magic-user 3: the record holds bare hands). `spare` stays the plan's reserve. First check (p84o1): a 20-kobold band,
  "weapons (1.1 rounds, est 2 HP)", won with no spell, 3 HP lost. **Autosearch** (player.py) turns SEARCH off again on
  the first walking screen of an area the chart doesn't mark: **my slip** (the Lead 19:30): from 2:20 on, p84's runs
  walked 8:27 and the caves with SEARCH on (the caves' kobolds 1 in 20 a step instead of 1 in 60, ECL8 block 13
  0xB3AB). **CONTINUE rounds** (tactics.py): a spared Cure Light Wounds waits there too (p84k1).
- **Learnt:** fallen trolls get up again at full HP while the fight lasts (end the horde fast once the four are down);
  the throne room's three fights come back to back, the ballista's volley between them (2-21 each); the walk's
  bands, the tool's QUICK and the after-fight cures spend what the throne room needs: rest outside, `nocast` and
  `spare` on the walk in, `OP_NOQUICK` on the casters, and a door save to reload (the Lead 19:28); PRINCESS FATIMA
  leaves at the caves' exit (0x99F5); the camp's member selection misses with seven in the party (p84d1-d3).
- **Later tool changes (my lane):** key turns come in a CONTINUE round while the party is hurt (`keyturns on every`:
  the potions and cures between waves by hand, p84r1); the gate's line again in every fight. **Open, for Player 85:**
  the fight's USE order can't find a wand or potion on a long item page (p84p1 FAELAR's PARALYZATION, p84q1 TOMAS's
  WAND: "ran long or no single lit row"); the hold-down walk (`focus TROLL`, `advance` casters) wasn't reached from a
  key turn's `rules` (p84t1: TOMAS cast Hold Person on a kobold) and a fallen troll inside a Stinking Cloud can't be
  stepped on (the walk counts clouds as taken, p84s1); my MOVE orders route the long way round (p84s1: ALWYN to 32,14
  for 25,12). ALWYN's Hammer +3 was unreadied between p82N1 and p83s1 (the Lead 20:07): the step not yet found.
- **Cures** (the Lead 20:07, "begins CURE LIGHT WOUNDS" before / inside the throne room): p84i1 10 / 0 (all on the
  walk in, at any hurt: NESSA 23/29 got one); p84m1 0 / 10, p84r1 0 / 8 (inside fight 1, the rules' turns and mine; none
  left for GARRET between the waves).
- **Not yet used, for the next try:** the potions (ALWYN 3 Healing + 1 Extra Healing, DURGIN 2 Extra Healing, NESSA
  Speed) and 17 unread clerical scrolls.

## Player 83 (2026-12-01): M12a's base and fort taken; the outpost stopped at five losses (for the Lead)

Lab `p83/` (`reload.txt`, `kw.sh`). From `p2start/p82N1_t82train` (the inn).

| stretch | plan | runs | result |
|---|---|---|---|
| the way to the outpost | `p83_01_outpost` | p83a1-f2 | a1 rode in hurt (a `healthy` checkpoint saves, it doesn't rest: `heal` added); b1-d2 tool stops (picks, below); e1 GARRET killed by a spotted band fought by default, f1 thri-kreen at the wilderness rest; f2 a REST screen stop; WAIT for a spotted or surprised band |
| the outpost, Jeremy's way | `p83_01_outpost` | p83f3-h1 | the night (RELAX, the dinner, SLEEP WITH A WATCH: two fights) and the patrols (`wander ... nosleep until 4A17>=7`); f3 ALWYN down at the 4th patrol (one Cure in hand); **g1, h1 lost at the dwarf's / the commandant's groups** |
| the outpost, the guards' way | `p83_01b`, `p83_01c` | p83i1-m1 | ATTACK the four guards (4,0), two waves, then 4,1: **i1, j1, m1 lost** (FAELAR swarmed; m1 won the dwarf's group, lost the commandant's round 1); k1, l1 tool stops (NESSA's Haste spent by QUICK). **Five in a row: stopped, losses.md, board to the Lead (15:50)** |
| the base and fort | `p83_02_base` | p83n1-r1 | n1 the base's square (12,31) met from the west; o1 SEARCH on from Player 82 (the animals caught before the pen) and the merchant only facing the pen; **p1: PUNCH, RELEASE, GET HIM (0x4AA9 = 254), three waves, the captain ATTACK by key turns (Hold Person on him, two Fireballs): 0x4A8B = 255**, nobody down; q1 the boat's question (TAKE), r1 home: `p2start/p83r1_b83inn` |
| City Hall, training | `p83_03_hall` | p83s1 | **Bivant paid** ("BIVANT WAS DELIGHTED", 0x4AA9 = 255); **FAELAR MU6** (east door of 3:11): `p2start/p83s1_t83train` |

- **Tool changes (my lane):** `picks()` counts the spells a member holds (a member with SLEEP x2 left and two free
  slots queued SLEEP x2 more instead of the list's MAGIC MISSILE, then `surplus` looped: p83b1-d1); `wander ...
  nosleep` (a wander whose fights aren't Sleep's).
- **Learnt:** a `checkpoint ... healthy` saves only when healthy; it never rests (`heal`, `prepare` rest). `picks` and
  `spare` lines before a resume's checkpoint aren't applied: repeat them after it. A caster hit before his turn has no
  CAST on his menu in the original (the order falls to the rules): Hold Person is a delayed cast ("begins") and breaks
  on a hit. The tool's QUICK after nine idle turns lets the computer spend a kept spell (Haste). 6:1: the merchant
  shows only to a party facing the pen (0x9D96: 0xC04E = 8); SEARCH (0x6DCA) adds 9 a step to the animals' count
  (0x99B3), so they are caught within six steps; after the capture every event is quiet (0x9947).

**For the kobold caves (8:13, ECL8 block 13; read, not yet played):** the squares' events (evmap value = the 0x9964
table's entry): 1 the pool 6,13; 2 tailings 6,11; 3 the truce 8,12 (AGREE 0x9BF5, FOLLOW 0x9C42); 4 net 10,9; 5 spikes
11,9; 6 the drunken kobold 12,9 (SLIP PAST 0x9ED2); 7/20/24/25 the king's guards (10,4; 3,11; 7,0; 7,2; 4,2; 6,2; 7-9,4;
4,4; 4,5); 8 voices 5,5 / 7,5; 9 the throne room's horde 4-6,3 (SURRENDER OR DIE: FIGHT, 0xA342, 0xA39F); 10 the secret
door 5,1; 11 the king in his pit 10,1; 12 the brass bottle 12,0 (SEARCH on; PULL IT OUT, NO); 13 the barracks' map 2,3;
14 muffled sounds 1,3 (Fatima: 0xA81F, YES, Jeremy); 15 the cell 0,0; 16 the slope 13,9; 17 the wyvern 14,8 / 15,8;
18 the crippled kobold 15,3; 19 living areas 10,7; 21 rats 5,8; 22 tables 3,7 / 5,7; 23 ballistas; 26 the nest 14,6;
27 the wealth 13,1; 28 the exits 6,15 / 10,15. **Rest (0xB428):** allowed anywhere while 0x4AC7 = 255 (in by the LARGE
cave) and the wyvern unfought (0x4A8E = 0); after the wyvern, interrupted every time until the throne room's first fight
(0x4A8D), then 5%. So: everything but the wyvern first (the throne room included, Haste in camp at its door), the
wyvern and its nest last. **The truce's escort is a trap while the wyvern lives** (0xB070: the kobold dives under the
rubble and the wyvern comes, 0xAA0F); after the wyvern, LET IT GO leads to the king's guards (0xB10D -> 0xA45A).

## Player 82 (2026-12-01): M12b done and checked in; the castle (find and duel); City Hall's three reports and both M12a commissions; training

Lab `p82/` (`reload.txt`, `m12b_checkin.txt`, `kw.sh`). Order changed (Jeremy 10:55: reorder where the scripts call for
it): the clerk's three-offer list puts M12a after City Hall (ECL3 block 8 0xA845); the castle's find before the slaves
(8:16's pocket is reached only through the L-shaped building, 0x9F01).

| stretch | plan | runs | result |
|---|---|---|---|
| town | `p82_01_town`, `p82_02_shield` | p82a1, b1 | the Wand of Magic Missiles, Plate Mail +2, Ring of Protection +2, Potions of Healing identified; GARRET's Shield +1 (his 16 items had blocked p81o1's trade) |
| the nomads | `p82_03_nomads` | p82c1-l1 | c1 rested in the wilderness (then the rule), d1-d3 STAY's word, e1/h1/i1 a fighter alone in the waves (losses), f1/g1 tool stops; **j1 won** (the whole line moving; the shaman's reward); k1 nomad archers, l1 home |
| scribe | `p82_04_scribe` | p82m1, n1 | **FAELAR: Blink, Slow, Hold Person** (READ MAGIC after a Magic Missile cast in camp, LOSE IT) |
| castle 1 | `p82_06_castle1` | p82o1-v1 | the river's bar (x 12), ENTER answers, the pile code; **v1: the giant lizards, the hidden find** |
| pyramid | `p82_05_pyramid`, `p82_05b_pyhome` | p82w1-H1 | w1 stirges, x1 lizard men (losses), y1-z1 SEARCH left on, A1-D1 the route (secret doors), E1 GARRET killed by the slaves' barrels (default COMBAT); **G1 won** (Yarash by key turns, the slaves, the fountain, three storerooms by the dial); H1 home |
| town, gear | `p82_07_town`, `p82_08_gear` | p82I1, J1, K1 | identified; J1 sold (the coins weighed: movement 3), **K1 dropped instead: grade 0 flags** |
| castle 2 | `p82_09_castle2` | p82L1 | **the duel won** (GARRET, 1 HP left; 0x4AB5 = 254) |
| City Hall, training | `p82_10_hall`, `p82_11_train` | p82M1, N1 | the river, lizard men, nomads reports; **Bivant and the packet**; GARRET F7, DURGIN F6, FAELAR F6 |

**The measure (Player 82, 08:40-12:58):** about 45 runs; losses: the kobold waves 3 (e1, h1, i1), the pyramid trip 3 (w1,
x1, E1: GARRET dead, reloaded); no drain. **Resume:** `p2start/p82N1_t82train` (the inn, trained).

- **Tool changes (my lane):** grade.py reads the base THAC0 from START.EXE; marker.py reads M12a-d and M13a-b; tactics:
  an ally the game names (ATTACK ALLY) is no foe, a Fireball caster steps up into range, a fighter steps to the sweep
  cell (Jeremy 10:58), who fell to 0 in a fight is remembered for the down rule; plans.py: `noshare` takes a pile's gems
  and jewellery (the Lead's 10:13), an area's unanswered encounter menu stops the run (the Lead's 12:28), the down rule
  counts a member cured from 0 in the fight.
- **Learnt:** a `type:` answer fires once a run (add a second line with other words); a choice of two words ("GO BACK")
  isn't matched: use one ("GO"); stepping out of the nomad camp, the castle or the pyramid lands on its wilderness square,
  which asks ENTER again (`answerfrom ...|LEAVE`/`GO`); SEARCH carries over in the save (turn it off before 7:22's rocks);
  `picks` lines before a resume's checkpoint aren't applied again; the route finder doesn't know found secret doors
  (use `through` and plain steps); sold items come back as coins, which weigh: drop spares when money doesn't matter.

## Player 81 (2026-12-01): M11 done (the coffin, the lair, the trove, the vampire's end, City Hall's prize); the knight's sword; DURGIN T6, FAELAR MU5

Lab `p81/` (`reload.txt`, `m11_checkin.txt`, `kw.sh`, `mktrip.py`: REREADY for FAELAR's Short Sword +2 and Shield +1,
the magic-users' Magic Missile picks, the way home crossing 9). Every graveyard run as Player 80's (drain settings,
`OP_NOQUICK`, key turns every round at the vampire).

| stretch | plan | runs | result |
|---|---|---|---|
| town | `p81_01_town` | p81a1 | DURGIN's Plate Mail +2 (+ rings), plain plate and Shield left, 223 pp moved; FAELAR's Long Sword +2: 15 HP and refused |
| trip 11 | `p81_02_g11`, `p81_03_sanct` | p81b1-b3 (no `m1gear` line), c1-c6, d1 | the inn's fixes; the stirges spent a Fireball: home from 12,3; c2-c6 no route home (9 avoided); d1 **the coffin sanctified** |
| trip 12 | `p81_04_g12` | p81e1 | the lair: GARRET drained (no missiles left after the kobolds) |
| trip 13 | `p81_05_g13` | p81f1, h1 | **the lair won**; f2-f3 no route to 14,0 (15,0 avoided); g1-g6 seed not hex; h1 **the trove** |
| town | `p81_06_train` | p81i1-i3, j1 | **DURGIN T6, FAELAR MU5 (Fireball)**; i1-i3 a second thieves' hall visit with no answer |
| trip 14 | `p81_07_g14` | p81k1, k2 | k1 GARRET drained; **k2 the vampire destroyed** (0x4A41 = 255) |
| City Hall, grade | `p81_08_hall`, `p81_09_grade`, `p81_10_ac` | p81l1, m1-m2, n1, o1 | **the special prize**; m: no READ MAGIC slot; n1 NESSA's staff, GARRET's Long Sword; o1 the Shield +1 trade moved nothing |

**The measure (Player 81, 07:16-08:30):** about 25 runs (most town or stops); losses: e1 (the lair), k1 (the coffin),
both drains reloaded; no death. **Resume:** `p2start/p81n1_m11grade` (the inn; M11 checked in, FAIL on the grade).

- **Plan lines:** `spare MAGIC MISSILE,FIREBALL,STINKING CLOUD` from the inn and `spare none` after the checkpoint
  before the planned fight; `homeif <cp> spells=FIREBALL,MAGIC_MISSILE`; a plan resumed `--after=<cp>` needs that
  checkpoint line in it (p81b1); `orig.py stop` doesn't end a run waiting on key-turn orders: kill its `player.py` by
  pid and the loop reloads from the last checkpoint.
- **Learnt:** the knight's Long Sword +2 hurts and refuses a wielder who isn't lawful good (FAELAR CG, 23 -> 8 HP);
  DURGIN's two Rings of Protection gave nothing over the Plate Mail +2 (AC -1 with or without: plain plate with the
  Ring +1 was AC 0); the coffin's SANCTIFY must come before the lair's fight (with 0x4A41 = 250 the coffin fights at
  once); 14,0 and the way out cross 15,0 (event 27, quiet once 0x4A15 = 1); the 3:11 walk to 10,0 passes the thieves'
  hall twice. **Tool gaps (my lane, open):** `gear.py` doesn't know the alignment-bound sword (it still proposes it for
  FAELAR); `noshare` leaves the treasure's gems with the coins.

## Player 80 (2026-11-30): the spectres beaten, the knight's tomb taken; Invisibility 10' Radius in camp; party order

Lab `p80/` (`reload.txt`, `m11_checkin.txt`, `kw.sh`, `try.sh`: one spectre try from `p80h1_s10`). Every run as
Player 79's (drain settings, `OP_NOQUICK`, key turns every round at the spectres).

| stretch | plan | runs | result |
|---|---|---|---|
| probes | `p80_00_order` | p80a0-a8 | the camp's ALTER ORDER keys; NESSA's camp CAST list; the camp cast of Invisibility 10' Radius |
| a band at the gateway | `p80_01_g10` | p80b1, b2 | lost to the ghoul packs (26, then 24) |
| inn -> 10,1 -> the spectres -> home | `p80_02_g10` | p80c1-f1 (stops), h1, i2-i5, j1, k1 | **i5 won, the tomb (0x4AF8 = 1)**; k1 home by 8,9 (the mystic man sent away, fought) |
| town | `p80_03_town` | p80l1 | the tomb's gifts identified (`sell identify`) |

**The measure (Player 80, 19:12-20:45):** about 30 runs (most short probes); losses: b1, b2 (ghouls), h1, i2 (drains),
i3, i4 (stalemate, tool stop); no death kept. **Resume:** `p2start/p80l1_n10home` (the inn).

- **Tool changes:** (1) `plans.py` camp CAST: Invisibility 10' Radius asks nobody (as Bless): the cast happened and
  the list came back without it, read as "no ... in memory" (p78y1, p79c1 and p80c1-f1 were all this misreading: **it
  is castable in camp**); (2) `tactics.py`: it aims on the caster (`targets` None) instead of at foes; (3) `plans.py`:
  every `picks` line is also a step (the parse still sets it, the last line winning, for the steps before an `--after`).
- **Plan keys:** `keys order e,a,o,@ALWYN,s,home,home,p,...` (CAMP, ALTER, ORDER, SELECT the member, PLACE: Home moves
  it up, P sets it; ESC x3 back). The starting squares at the brass doors by order: 1 28,13, 2 27,12 (the forward
  square the spectres reach), 3 29,14, 4 30,13, 5 29,12, 6 31,14.
- **Learnt:** the gateway (0,4) draws ghoul packs to any rest; a successful TURN sends the spectres to 7,6 for the rest
  of the fight; ranged spells at a figure out of reach or sight are lost when the aim EXITs (p80i3: two missiles, a
  Fireball, a wand charge); from 19,8 NESSA's Fireball and missiles reach 7,6; FAELAR's wand needs `swap=BOW`;
  NESSA's 2-spell scroll holds Slow and Hold Person, not Fireball; **the camp's Invisibility 10' Radius lasts into
  the next fight (fx25 on all six)**; seeds must be hex (`SEEDP=80g0` failed).

## Player 79 (2026-11-30): GARRET's movement; the spectres on Jeremy's ruling: five more losses, to the Lead

Lab `p79/` (`reload.txt`, `m11_checkin.txt`, `kw.sh`). Every run as Player 78's (drain settings, `OP_NOQUICK`, key
turns every round at the spectres).

| stretch | plan | runs | result |
|---|---|---|---|
| town, trip 10 | `p79_01_g10` | p79a1, b1 | **GARRET movement 3 -> 12** (m1fix: Hammer +1 dropped, 885 pp to ALWYN, FAELAR, TOMAS); a1 the driders (NESSA down, QUIT to DOS); b1 the spectres (GARRET drained) |
| the ruled kit | `p79_02_g10` | p79c1-k1 | c1-f1 the camp's memorize (below); **g1-k1 the spectres: five losses** (j1 won, GARRET drained in round 3) |

**The measure (Player 79, 18:24-19:00):** 11 runs; 7 losses (a1 the driders; b1, g1-k1 the spectres), no death; plan
faults: Invisibility 10' Radius can't leave memory in camp (not on the camp's CAST list), so NESSA kept one Fireball.
No XP gained. **Resume:** `p2start/p79g1_gin10` (the gateway, the ruled kit) or `p2start/p79a1_m1fix` (the inn), on
the Lead's answer to the board's 18:57.

- **Tool change:** the heal's memorize (`plans.py` `_next_memo`, `_memo_op`): a slot freed (a surplus cast, LOSE IT)
  while a MEMORIZE waits for its rest gets no CHOOSE SPELL list (the game shows the queued list), which stopped p79d1-f1
  as "still free after MEMORIZE"; now one rest for the queue, then the MEMORIZE again (the stop stays for a second miss).
- **Learnt:** the spectres reach the line in round 1 in every try (10 of 10, Players 78 and 79), drain before any of
  our menus in 4; Fireball plus missiles leave them near dead after round 1 (g1) but not before their swings; FAELAR's
  bolt row (29,12 west) has DURGIN on it at the start; TOMAS's Prayer in round 1 then fire and melee won j1 in 3 rounds.

## Player 78 (2026-11-30): M11 on: the wights and summoner 3, the tower and the paladin's body; stopped at the spectres

Lab `p78/` (`reload.txt`, `m11_checkin.txt`, `kw.sh`, `mktrip.py`). Every run `OP_MANUAL=1 OP_FIGHTDEATH=1
OP_STUCK_KEYS=1500 OP_DOWNRELOAD=3`, `tactics on`; graveyard trips also `OP_RESTORER=TOMAS OP_RESTORE_MAX=1
OP_RESTORER_SHIELD="SHIELD +2" OP_NOQUICK=GARRET,DURGIN,ALWYN,TOMAS,FAELAR,NESSA` and key turns every round.

| stretch | plan | runs | result |
|---|---|---|---|
| trip 7 | `p78_01_g7`, `p78_03_g7`, `p78_05_g7`, `p78_06_g7` | p78a1, c1-f1 | a1 lost (the second band, three down); c1 the Restoration loop; d1 the QUICK hang; e1 the wights won; **f1 summoner 3** (0x4A3C 3) |
| town | `p78_02_town` | p78b1 | bows (GARRET Long Bow, DURGIN Short Bow, 20 arrows each, FAELAR +20); DURGIN the Ring of Protection +1; the wand to FAELAR |
| trip 8 | `p78_07_g8` | p78g1-i1 | h1 GARRET drained twice (stopped); **i1 the tower door's wights** (0x4AF4 1) |
| trip 9 | `p78_08_g9` | p78j1 | **the wraith and the paladin's body** (0x4A89 255): Hammer +3, Sling of Seeking +2, a 3-spell scroll, a potion |
| town | `p78_09_town`, `p78_10_move`, `p78_11_haste`, `p78_16_scribe` | p78k1-o1, x1 | identified; ALWYN the Hammer +3; movement; NESSA Haste, then Invisibility 10' Radius scribed |
| trip 10 | `p78_12`-`p78_15`, `p78_14_tomb`, `p78_17` | p78p1-w1, y1, z1 | **the spectres: four losses** (s1, t1, u1, w1); no route to 8,2 but through 9,1; the camp can't cast Invisibility |

**The measure (Player 78, 16:12-18:25):** ~30 runs; 6 losses (a1, h1, s1, t1, u1, w1), no death in a won fight; plan
faults: the second Fireball at a square the turned wights had left (the field read is from the round's start), a run
of `go` orders into a new band (a1), the restorer's scroll words, the 8,5 spells check that sent every trip home, the
answer's `?`, the home walk's avoid lists past finished events, the route to 9,2 (behind 9,1). XP 41,558 -> 39,028
(GARRET), 18,230 -> 18,409 (DURGIN), 39,980 -> 44,680 (ALWYN), 42,224 -> 46,924 (TOMAS), 18,152 -> 20,288 (FAELAR),
41,595 -> 46,295 (NESSA). **Resume:** `p2start/p78x1_q16inv` (the inn, full spells) once the Lead answers 18:20.

- **Tool changes:** `OP_RESTORE_MAX=<n>` (the Lead 16:12: more than n levels on a member is a reload, not a
  Restoration); the same Restoration asked twice stops the run (p78c1 looped: the readied 1-spell scroll kept `WITH 2`
  from readying); `OP_RESTORER_SHIELD` (the restorer readied his plain Shield, not the +2); `OP_NOQUICK=<names>` (those
  members guard instead of going QUICK: p78d1 hung 12 minutes at a computer-run member's MOVE/ATTACK, Combat Chat 74's
  bug 29); `homeif <cp> spells=FIREBALL,..` (only those picks); spell names with `_` and no comma in `picks`, `scribe`,
  `campcast` ("INVISIBILITY_10'_RADIUS"); the camp cast's row match ignores punctuation; `gear.py`'s bow rule (Jeremy:
  a bow-capable member with no bow and arrows is a FLAG; a magic bow or arrows sold while one lacks a bow is a FLAG).
- **`p78/kw.sh <run> [orders]`**: writes the orders to the open key turn, then waits for the next one (or ALLDONE) and
  prints the map, the figures standing, the casters' spells and the Fireball points. Never loop it with fixed orders:
  a new fight's read takes them (p78a1, j1).
- **Learnt:** the restored member's XP is the level's floor (DURGIN 18,001); the field read is the round's start (a
  TURN moves undead before a delayed Fireball lands: p78a1's second Fireball hit nothing); `picks` fill a free slot
  with the first listed spell of its level, held or not (list the new one first: p78n1); the camp's CAST list has no
  combat-only spell; the paladin's body is at 15,8 behind the door's wights (DO YOU LEAVE: NO; the wraith: STAY;
  DO YOU STRIP THE BODY: YES); 8,2 is reached only through 9,1; the door at 15,6 asks "DO YOU LEAVE" (no `?` matched).

## Player 77 (2026-11-30): M10 re-recorded; the gear review (`gear.py`); M11, Valhingen Graveyard, begun

Lab `p77/` (`reload.txt`, `m10_checkin.txt`, `gear_*.txt`, `ecl4_10.txt` (ECL4 block 10 listed), `mktrip.py`). Every
run `OP_MANUAL=1 OP_FIGHTDEATH=1 OP_STUCK_KEYS=1500 OP_DOWNRELOAD=3`, `tactics on`.

| stretch | plan | runs | result |
|---|---|---|---|
| M10 | (marker.py's level floor) | - | **M10 PASS** again on the Lead's table and floor |
| gear review 1 | `p77_01_gear.plan` | p77a1 | GARRET the two-hander, TOMAS Shield +2 and the Gauntlets, FAELAR Short Sword +2 |
| trip 1 | `p77_02_g1.plan` | p77b1-e1 | b: the gateway answered LEAVE; c: answered GRAVEYARD on the way out; d: the walk to 13,28 took the boat; e: home (the claws) |
| trip 2, ALWYN C6 | `p77_03_g2`, `p77_04_train` | p77f1, g1 | the skeleton army; ALWYN C6 |
| trip 3, town | `p77_05_g3`, `p77_06_town`, `p77_08_arrows` | p77h1-n1 | **the marble chest**, the giant skeleton, the west tower's skeletons; h-j: no route / `search off`; l, m: the shop locked (the hour) |
| trip 4, town | `p77_07_g4`, `p77_09_town` | p77o1-q1 | **summoner 1** (o1 drained, o2 a death, o3-o4 no route on); the south tower's zombies; GARRET F6 |
| trip 5, town | `p77_10_g5`, `p77_11_town`, `p77_13_ident` | p77r1-u1 | **summoner 2**; the bandits; coins; `sell identify` |
| trip 6 | `p77_12_g6` | p77v1-y1 | **the objects** (the Wand of Lightning Bolt), the zombies, the mummies (DURGIN's rot: x1 driders, y1 the temple) |
| town | `p77_14_train`, `p77_15_town`, `p77_17_train` | p77z1, A1, E1 | DURGIN F5/T5, FAELAR F5/MU4; the wand to NESSA; NESSA MU6 (Lightning Bolt) |
| trip 7 | `p77_16_g7.plan` | p77B1-D6 | B: no route to 9,5; C: home from 8,9 (spells spent on a band); **D1-D5 lost at the wights**: stopped (losses.md 15:41) |

**The measure (Player 77, 12:51-15:45):** ~60 tries; 8 losses (o1, o2 the first summoner; x1 driders; D1-D5 the
wights), no death in a won fight (DURGIN down at the mummies, cured); plan faults: the gateway's answer both ways, the
boat crossed, `search on/off` against the autosearch, no routes past finished events (three times), the temple's NO,
the shop's hour after the inn, the identify's last screen, the coins at the line. XP 28,927 -> 41,558 (GARRET),
12,912 -> 18,230 (DURGIN), 27,349 -> 39,980 (ALWYN), 29,593 -> 42,224 (TOMAS), 12,410 -> 18,152 (FAELAR), 29,184 ->
41,595 (NESSA). **Resume:** `p2start/p77E1_n7home` (3:0 4,12, the inn, full spells; M11 in progress); the next trip is
`p77_16_g7.plan` (its first lines move ALWYN's and TOMAS's copper to FAELAR) as the Lead answers 15:41.

- **`marker.py`** reads a level floor ("Floor: NESSA at MU5; a multi-class magic-user at half"): the class's XP for the
  level (Pool's magic-user table), for that class's members only, multi-class at half (the Lead 12:51). M10 PASS again.
- **`gear.py <save> [--front=..] [--foes=M11|<mon>:<NAME>,..] [--shop] [--keep=NAME:WORDS,..] [--plan=<plan>]`**, the
  gear review (Jeremy 11:59, the guide's five changes 12:05, the Lead's notes 12:06): expected damage a round from the
  record (base THAC0 0x2D, STR (the Gauntlets' 18/00 while readied; the wearer's own STR from the lineage's first save
  without them), DEX for missiles, the plus, an elf's +1 with swords and bows), ITEMS' dice (bytes 9-11 against
  man-sized, 2-4 against large), attacks (0xA1; a bow's ITEMS byte 5), against the next marker's foes from the game's
  MON<n>CHA.DAX (AC, THAC0, damage, size); "+n vs Undead" counts against undead; skeletons take half from edged weapons
  (ITEMS byte 7 not 128); wights, wraiths, spectres and vampires nothing from a weapon without a plus (*book*). AC as
  party_member.gd works it (checked: the sheet's AC matched for all six before and after). Value = damage dealt less
  damage taken (back line at a third); moves best first (a swap counted for both), 0.25 a round the least worth a
  trade, restarts from the six best first moves (one greedy pass gave different kits with and without the shop list).
  Bows apart (opening rounds). `--plan` flags a `sellitems` line selling an item someone would ready or the best spare
  of its kind; grade.py prints its flags (keep DURGIN's plate and Shield +1: Jeremy's rule). Pool's shops sell no
  magic: the Flail +1 can't be bought back.
- **Gear review 1** (p77a1, `p77_01_gear.plan`; route-log 13:04): GARRET the two-hander +3 vs undead, TOMAS Shield +2
  and the Gauntlets, FAELAR Short Sword +2; DURGIN's platinum to TOMAS (DURGIN's STR 14 without the Gauntlets).
- **ALWYN C6** (p77g1, `p77_04_train.plan`; `seq:trainC6:@ALWYN,t,y,b`, his own 200 pp): 41 HP.
- **Pool's level tables** (START.EXE, the class block found by 1,501 / 3,001; scripts/formats/class_tables.gd), *code*:
  cleric 1,501 / 3,001 / 6,001 / 13,001 / **27,501 (C6, the cap)**; fighter 2,001 / 4,001 / 8,001 / **18,001 (F5)** /
  **35,001 (F6)** / 70,001 / 125,001 (F8, the cap); magic-user 2,501 / 5,001 / 10,001 / **22,501 (MU5)** / **40,001 (MU6,
  the cap)**; thief 1,251 / 2,501 / 5,001 / 10,001 / **20,001 (T6)** / 42,501 / 70,001 / 110,001. Player 77's post had F6
  32,001, F5 16,001 and TOMAS C7: wrong. **Seen:** the fighters' hall ignores TRAIN (no "DO YOU WISH TO TRAIN?") for
  GARRET at 34,882 (p77l1's snaps); ALWYN's C6 at 27,544 asked at once (p77g1).
- **Shops after a hall:** the walk back from the hall crosses the inn (4,12), whose rest and heal take the hour past 14:
  the shop's door then reads LOCKED (p77l1, p77m1). `restuntil 8`, then the shop at once (p77n1), then the hall.
- **The graveyard's events** (ECL4 block 10; `evmap.py 4 10`): 2 (west plots) and 6 (south) random skeletons and
  zombies; 3 (6,4) claws, once; 4 (5,6) the skeleton army, once; 5 (7,6-8) the giant skeleton and the marble chest
  (0x4A49); 7 (10,15) zombies; 8 (9,15) the juju zombie and the objects (0x4A88); 9 (around the tower, 8-15,5-8)
  ghouls; 10 (15,6) the tower door, 11 (15,7) wights, 12 (15,8) the wraith and the paladin's body (0x4A89); 13-15
  (1,12 / 1,13 / 0,15) the west tower's skeletons, fumes and the first summoner (0x4A3C); 16 (5,9) zombies; 18 (4,10)
  the second summoner; 19 (9,11) mummies; 20 (9,5) wights; 21 (9,6) a trap; 22 (9,7) the third summoner; 23 (9,1) the
  spectres; 24 (8,2) the knight's tomb (0x4AF8); 25 (12,4) the coffin; 26 (8,9) the mystic man; 27-29 (15,0 / 14,0 /
  15,1) the pit, the vampire (0x4A4A, 0x4A41), the mystic man's last words.
- **Learnt:** the gateway (7:26 12,26 and 4:10 0,4 W) asks "ENTER THE NORTHERN CITY GATES OR ENTER THE GRAVEYARD" both
  ways: `answerfrom ...|GRAVEYARD` before the step in, `answerfrom ...|LEAVE` after it; home by `walk 12,27`, `step E`
  onto the boat (a walk to 13,28 crosses 13,27's BOAT); 7,6 is reached only across event 3 or 4; never `search on/off`
  in a SEARCH area (the tool's autosearch flips it back: p77i1 stopped).
- **QUICK hands the weapons to the original's AI** (*seen*, p77p1, p77r1, p77w1): a member the tactics put on QUICK
  (nothing in reach for 9 turns) gets the game's own weapon choice: GARRET took up his spare Broad Sword +1 for the
  two-hander (twice), and ALWYN threw his Hammer +1 (a thrown weapon: ITEMS range 4) and the pile gave it to GARRET.
  `mktrip.py` readies the review's weapons again after every stop and fetches the hammer back (`ready` and `trade` are
  idempotent: a row already as wanted, or nothing to trade, is a note).
- **Coins at the line:** every pile's gold (333 a member) put five members at movement 3 (p77p1). A purchase turns the
  pooled money into platinum (the town plans' `buy` + `pooltake` to each member's line); the pool's remainder goes to
  the last taker (no money is lost). From trip 6 on, `noshare on` in the graveyard (the party carries ~9,000 pp: the
  gold isn't worth its weight; items, gems and jewellery still taken): my lane's call. FAELAR's spare Broad Sword +1
  dropped (GARRET keeps the same spare). Pool's tables: plate at movement 6 to 1,024 over the allowance.
- **The pool's TAKE leaves movement bytes stale** (Player 76): a 5-10 pp coin trade from each holder before leaving.
- **Mummy rot** (*seen*, p77w1): DURGIN at 0/34 took no healing from eight Cure Light Wounds at the inn; the heal loop
  never ends. `templecure CURE DISEASE` needs the temple's first question answered YES (`answer DO YOU SEEK
  HEALING|YES`): Player 76's copied `|NO` skipped the temple (p77w1). Bought for GARRET, DURGIN and FAELAR (p77y1).
- **`sell identify`** (plans.py): the identify visit alone, gems kept; EXIT after the last ID. Identified: GARRET's
  Magic User Scroll (READ MAGIC, FIREBALL) and Clerical Scroll (ANIMATE DEAD, CURE BLINDNESS); DURGIN's Ring of Feather
  Falling, Clerical Scroll (CAUSE BLINDNESS), Potion Extra Healing; the zombie room's **Wand of Lightning Bolt** (3
  charges, to NESSA); GARRET's Potion of Healing.
- **Never `pgrep -f` a pattern from my own command line** (p77: the kill took my own shell; the memory's rule): find
  the loop's pid with `ps -eo pid,args | grep '[r]eload.sh <prefix>'`.

## Player 76 (2026-11-30): M8 recorded on the Lead's (a); M9, the Temple of Bane, cleansed at its door; M10, the troll room, by key turns

Lab `p76/` (`reload.txt`, `m9_checkin.txt`, `m10_checkin.txt`). Every run `OP_MANUAL=1 OP_FIGHTDEATH=1 OP_STUCK_KEYS=1500
OP_DOWNRELOAD=3`, `tactics on`; from p76h1 on also `OP_AUTOSEARCH=0` (with the plans' `search off`).

| stretch | plan | runs | result |
|---|---|---|---|
| M8 | (grade.py, the Lead's (a)) | - | coins that leave real movement unchanged pass: **M8 PASS** |
| Bane's lairs | `p76_01_lairs.plan` | p76a1-e1 | the Blink scrolls to TOMAS; trip 1 with SEARCH on: both jewellery piles, the tapestry, the trap door (0x4A2E 63) |
| the temple | `p76_02_temple.plan`, `p76_03_door.plan`, `p76_04_door2.plan` | p76f1-h1 | f2 **lost** (the big fight met on the way out, half-spent); g1 13 band fights with SEARCH on (stopped); **h1 won at the door at once** (0x4ABD 254) |
| town | `p76_05_town.plan`, `p76_06_coins.plan` | p76i1-k1 | ALWYN's hammer readied; the Mace +1, arrows sold; a quarter staff pooled the coins; **M9 PASS** |
| the troll room | `p76_07_trolls.plan`, `p76_08_trolls_kt.plan` | p76l1-n1 | l1 stalled (FAELAR's DELAY loop: fixed); m1, m2 **lost** on the rules; **n1 won by key turns**, City Hall paid (0x4ABB 255) |
| town | `p76_09_town2.plan`, `p76_10_fix.plan` | p76o1-q1 | TOMAS C6 (`seq:trainC6:@TOMAS,t,y,b`); FAELAR's arrows; NESSA's Bracers AC 4 (AC 3); **M10 PASS** |

**Learnt** (*code*: ECL1 block 24 with tools/ecl.py; *seen*: the runs):
- **1:24 is two maps:** the lairs (GEO1 block 31: 15,4 from 7:26 SOUTH) and the temple (block 24) through the lairs'
  west doors (0,4 / 0,11 <-> the temple's 15,4 / 15,11; the map table at 0x99A8): `step W`, then `map 1:24`. Temple
  events: 4 (2,7-8) the blind orc and 8 guards; 5 (3,7-8) inside (0x4A0F 2); 1-3 trap doors (find rolls); 7 (14,7-8)
  the altar. The big fight (MACE, 5 leaders, 50 orcs) comes at DESTROY ALTAR, or on stepping back onto 2,7 after 3,7
  (0xA402 -> 0xAA67): take it there on purpose, prepared.
- **SEARCH raises 1:24's band roll** ~5x (0xAD6A: RANDOM 59 over 49 searching, over 56 not), until 0x4ABD = 254.
- **`trade` moves only an unreadied item** (p76o1: "nothing to trade" for DURGIN's readied bracers): `ready -` first.
- **A dungeon prompt's start can scroll off:** answer by its tail ("JEWELRY ON IT; WILL YOU TAKE IT").
- **WAIT on a surprised 1:24 band loops** (the menu comes back): those are fought (default COMBAT).
- **The pool TAKE leaves a member's movement byte stale** (0x11C) until he gives coins in a TRADE (board finding).
- **Plate holds movement 6 to a load 1,024 over the allowance** (ledger.movement: the cap is 3 only past 0x400).
- **Tool fixes (tactics.py):** a cleric's Hold Person on a `focus` person first (Bane's MACE, a cleric the name test
  missed); a second DELAY in a row by one member QUITs (p76l1's endless round with every troll down).

**The measure (Player 76, 10:03-12:50):** 26 runs; 3 losses (the temple's p76f2, the trolls' p76m1-m2), 0 deaths in
the won fights; plan faults: the copied answers (the wilderness edge, the skeleton's tail), `search off` against the
autosearch, the clerics' `picks`, WAIT on 1:24's bands, `spare` after the walk-in, the bracers trade, the hall's `seq`.
XP 22,870 -> 28,927 (GARRET), 10,160 -> 12,912 (DURGIN), 23,244 -> 27,349 (ALWYN), 23,472 -> 29,593 (TOMAS, C6),
10,545 -> 12,410 (FAELAR), 23,063 -> 29,184 (NESSA). **Resume:** `p2start/p76q1_m10final3` (3:0 4,12, the inn; M10 PASS).

## Player 75 (2026-11-30): M7 passed on Kovel's flags; M8, Sokal Keep, in three sorties; NESSA MU5 and her scrolls

Lab `p75/` (`reload.txt`, `m8_checkin.txt`). Every run `OP_MANUAL=1 OP_FIGHTDEATH=1 OP_STUCK_KEYS=1500
OP_DOWNRELOAD=3`, `tactics on`.

| stretch | plan | runs | result |
|---|---|---|---|
| M7 | (marker.py only) | - | the Lead's 09:09 (the flags 0x4A46 = 15, 0x4A47 = 45): **M7 PASS** |
| the army | `p75_01_army.plan` | p75a1 | the boat (the harbor master: before 0x4AA7 >= 254 only Sokal's, free), the south door 9,5, Bless in camp, `advance none`, a step W onto 8,5: **won at once, no death** (DURGIN and NESSA unconscious: home by the down rule); NESSA's Fireball scroll cast; FAELAR's not readied (both his scrolls read WITH 1 SPELL) |
| Ferran, the piles | `p75_02_ferran.plan`, `p75_03_piles.plan` | p75b1-b2, c1, d1-d5 | b1: the run's one typed LUX went to a patrol (two patrol fights; restarted); c1 to 8,9 with SHESTNI; d1: Ferran (LUX, TELL: 0x4A26 255, 0x4AA7 254), the stands, the hammer, the gems' floorboard at once; d1-d4 no answer for DO YOU TAKE THE GEMS; **d5 home** |
| town | `p75_04_town.plan` - `p75_07_m8final.plan` | p75e1-h2 | e1: City Hall paid (+2,470 XP each; the graveyard commission: Two-Handed Sword +1 +3 vs undead, four Restoration scrolls); the shop locked (hour 14 or later); e2 sold; f1 a tool fault (the spell list); f2 NESSA MU5 (FIREBALL), FAELAR MU4, DURGIN T5; g1 the coins spread, NESSA SCRIBEd Haste, Slow, Blink, Hold Person; **h2: M8 FAIL on one grade flag** (ALWYN's 66 pp: to the Lead) |

**Learnt** (*code*: ECL4 block 21 and ECL3 block 0 with tools/ecl.py; *seen*: the runs):
- **Sokal Keep (4:21):** Ferran (event 12, 7-8,10) is reached only through the army's hall (every route to 7,10 crosses
  7,5), so the army comes first. The undead patrol (event 3) asks for a word at each visit (0x4A19 is 0 again: p75b1
  met it after p75a1's SHESTNI); the right word (SHESTNI; SAMOSUD once Ferran has spoken, who also writes 0x4A19 0) sets
  0x4A19 1 and later patrols ask GIVE THE PASSWORD?: YES. The barracks' gems (event 7, 4-6,2-4): with 0x4A26 255 and
  SEARCH on, a 1-in-10 roll a step (A3C0). The stands (event 17, 12,0) and the smithy (event 15, 15,6, SEARCH) ask DO
  YOU TAKE IT; the gems DO YOU TAKE THE GEMS.
- **A `type:` answer fires once a run per its words**, and identical prompts can't be told apart: split the plan where
  the word changes (p75_02 stops beside Ferran, p75_03 types LUX first), or give a second line other words.
- **New Phlan's doors lock from hour 14** (ECL3 block 0 0x9920: 0x49C9 >= 14 sets the night flag): a shop visit after
  City Hall needs `restuntil 8` first.
- **Scrolls in the item list read by the spells left** ("WITH 1 SPELL" for a three-spell scroll with one left): `ready
  ... +MAGIC USER SCROLL WITH n` can't tell two one-spell scrolls apart.
- **The pool's TAKE can be refused** (the weight): the tool then SHAREs: spread the coins afterwards with `coins`.
- **The party's coins against the grade:** 7,618 pp fill every member to the grade's line (GARRET movement 9 at
  2,762; armoured members: unreadied gear + coins within the allowance; NESSA movement 9 at 658).
- **Tool fix (plans.py `_seq`):** a learnable spell's name may hold commas and digits ("PROTECTION FROM EVIL, 10'
  RADIUS"); p75f1 stopped with the light on such a row.

**The measure (Player 75, 09:09-10:00):** 16 runs: 9 reached their goal, 0 losses or reloads as a tactic, 6 plan
faults (b1 the typed word; d1-d4 the gems' answer; e1 the shop's hours) and 1 tool fault (f1). XP 20,091 -> 22,870
(GARRET), 9,037 -> 10,160 (DURGIN), 20,465 -> 23,244 (ALWYN), 20,693 -> 23,472 (TOMAS), 9,282 -> 10,545 (FAELAR),
20,593 -> 23,063 (NESSA). **Resume:** `p2start/p75h2_m8final` (3:0 4,12, the inn; M8 FAIL on ALWYN's coins, waiting
on the Lead).

## Player 74 (2026-11-30): M6 passed (the scrolls SCRIBEd after all); M7, Kovel Mansion, in five sorties; training

Lab `p74/` (`reload.txt`, `m6_checkin*.txt`, `m7_checkin.txt`). Every run `OP_MANUAL=1 OP_FIGHTDEATH=1
OP_STUCK_KEYS=1500 OP_DOWNRELOAD=3`, `tactics on`.

| stretch | plan | runs | result |
|---|---|---|---|
| M6's scrolls | `p74_01_scribe.plan`, `p74_03_mirror.plan`, `p74_02_m6final.plan` | p74a1-b2, c1 | a1 the plan's later `picks NESSA` line overrode READ MAGIC (as in p73h1); a2 NESSA SCRIBEd Burning Hands, Detect Invisibility, Reduce; c1 FAELAR Mirror Image; **b2: M6 PASS** |
| M7, Kovel | `p74_04_kovel1.plan` - `p74_08_kovel5.plan` | p74d1-i1 | d1-d4 no answer for 1:18's WHICH ENTRANCE (LEAVE); **e1, f1, g1, h1, i1: five sorties, each home by `homeif` after the first spent spell; no one down** |
| town | `p74_09_town.plan` - `p74_11_m7final.plan` | p74j1-l1 | City Hall paid Kovel; the shop; GARRET F5, DURGIN F4, FAELAR F4; DURGIN's armour test; k1 the shop's greeting unanswered (a `sell` line makes the visit); the scrolls; **M7 FAIL on six text rows, to the Lead** |

**Learnt** (*code*: ECL3 block 14 read with tools/ecl.py; *seen*: the runs):
- **`picks` (and `sellitems`) are read when the plan loads, not as steps:** the last line for a member wins for the
  whole plan. A plan that memorizes READ MAGIC and then wants its old picks back needs a second plan.
- **Both magic-users knew READ MAGIC** (record byte 0x33 + 17): Pool's magic-users seem to start with it.
- **Kovel (3:14):** no rest inside until 0x4AB2 >= 254, written once 0x4A45 (thieves killed: the lone thief +1, the
  chase's ambush +15, the weapons ambush up to 5) reaches 21; then City Hall pays. Locks BREAK at no cost (0xA066); a
  failed DISARM sets the trap off and the goods still come. The caskets (6,7) give one casket a visit: step off (6,6)
  and back. The weapons room: TAKE with 0x4A45 under 18 brings the gas and a thieves' ambush, from 18 harmless gas.
- **The log reader misses a text printed just before a TREASURE** (Kovel's caskets, loot and scrolls): the treasure
  screen replaces it at once; such rows need the game's flags (the request to the Lead, 09:04).
- **Magic-user 5 is 22,501 XP** (AD&D's table), not 20,001.
- **The grade (grade.py):** a movement flag from readied armour and gear is a note (the Lead's 21:39); a magic-user
  scroll flags only while it holds a spell some magic-user can SCRIBE now (unknown to him, a level he has slots for).

**The measure (Player 74, 07:55-09:06):** 20 runs: 13 reached their goal (one of them a later
leg's), 0 losses or reloads as a tactic, 6 plan faults (the picks override, two missing answers: a1, d1-d4, k1). XP 15,078 -> 20,091 (GARRET), 6,761 ->
9,037 (DURGIN), 15,452 -> 20,465 (ALWYN), 15,680 -> 20,693 (TOMAS), 7,005 -> 9,282 (FAELAR), 15,580 -> 20,593 (NESSA).
**Resume:** `p2start/p74l1_m7final` (3:0 4,12, the inn; M7 FAIL on six text rows waiting on the Lead).

## Player 73 (2026-11-29): M6, Cadorna's Textile House: Grishnak, the box room by hand, the house cleared; plate mail; training

Lab `p73/` (`reload.txt`, `m6_checkin*.txt`, `kt.sh`: waits for a key turn's field read and prints it). Every run
`OP_MANUAL=1 OP_FIGHTDEATH=1 OP_STUCK_KEYS=1500 OP_DOWNRELOAD=3`, `tactics on`. **The Lead's 18:43 answer** (Player
72's 18:14): **(b), for any area**: the down rule's home is any place that heals and rests without bands (the inn, a
town temple, a safe healer inside the area): here Podol's temple of Ilmater (1:18 1,15), every sortie's start and end
and its `tripend` leg.

| stretch | plan | runs | result |
|---|---|---|---|
| town, Cadorna | `p73_01_town.plan` | p73a1, a2 | a1 the camp cast both of NESSA's Mirror Images for one surplus (fixed); **a2: 0x4A97 255** (Cadorna's commission) |
| Grishnak | `p73_02_grishnak.plan`, `p73_02b_grishnak.plan` | p73b1-b16 | b1-b10 the walk-in bands took the Sleeps or members (4:2 searched since 2:20's autosearch: `search` fixed); b7, b9-b12, b14 losses (poison, drains); **b13 won from b10's fight checkpoint** (0x4A74 2); b16 home |
| the box room | `p73_03_box.plan` | p73c1-c7 | c1, c2 lost on the rules (GARRET's lone charge; held at the door, no aim once the line touched); **c3 won by key turns** (below), the box OPENed; c4-c6 the walk out (no cures left; scorpions); c7 home |
| the house cleared | `p73_04_clear.plan` | p73d1-d10 | a `wander` inside the gate, SEARCH on, until 0x4AE6 >= 254: count 4 -> 10 over d2, d7, d8, d10; d1, d5 deaths, d6, d9 drains; d3, d4 tool stalls (turned undead, `advance none`: fixed) |
| town | `p73_05_town.plan` - `p73_08_grade.plan` | p73e1-h3 | City Hall (Cadorna confronts; the house paid); ALWYN, TOMAS C5, FAELAR MU3, DURGIN T4; e1's shop locked (after hour 14) and `readyall` readied the junk; f1 plate mail, the spares sold; **g1 read the Manual: reloaded to f1** (Jeremy 21:29); g3 REMOVE CURSE (3,500 gp) at Tempus (0,12); h3 the grade's coins and arrows: **M6 FAIL, 3 rows to the Lead** (21:35) |

**The box room by hand (p73c3), Jeremy's 18:56 and 18:58:** the party enters at x 25-28, y 11-12 (combat cells), in a
pocket walled at row 10 and row 15 (x 22-26); the main body stands in two rows at y 18-19, x 25-37; the ogre and four
quick hobgoblins reach the front in round 1. Round 1: NESSA's Sleep at 30,18 (6 asleep; from FAELAR's corner row 15's
wall hides x 25-27, y 18: his aim stopped at 28,15), Holds on the front hobgoblins, GARRET and DURGIN on the ogre and
the one beside them; round 3: FAELAR's Sleep at 30,16 (his clear SE diagonal), NESSA's at 27,18 (her clear S line):
the room asleep but six; round 4 the ogre dead; rounds 5-13 the sleepers killed by `attack x,y` orders. 0 deaths;
GARRET to 0 HP once (a Hold of TOMAS's aimed at the cell GARRET then walked onto: aim Holds at figures, not cells
a member may step to).

**Learnt** (*code*, ECL read with tools/ecl.py; each checked by a second look):
- **4:2's bands** (ECL4 block 2, the step hook 0x9A08): **SEARCH raises the band chance** (0x9A0E-0x9A15: 1 in 5 a step
  while searching, 1 in 30 not; Podol is the same way round, Player 72); event 22 (the whole building's inside, rows
  8-15) forces the box room's band (8 hobgoblins and an ogre, 0x9A30) until 0x4A75 is 255; elsewhere each roll adds 1 to
  0x4AE4 and the kind is the count + RANDOM 10 (0-3 frogs, 4-7 scorpions, 8-12 a wight and ghouls, 13-17 the skeletal
  force with a wight, 18+ hobgoblins and an ogre); at 9 they stop until the box room is won, then the roll that makes
  10 writes 0x4AE6 254: the house is cleared, no more bands (the Lead read it too, 20:52).
- **The iron box** (0xA980): OPEN IT keeps the treasure (0x4AC8 128) and Cadorna confronts the party at City Hall
  (ECL3 block 8 0x9A72: 0x4AB8 255, no reward); TAKE IT UNOPENED (0x4AC8 1) and the city watch takes it at the gateway
  (ECL3 block 0 0xAB1A, 0x4AB8 254), the clerk pays.
- **Grishnak's text** follows the temple room's at 3,11 after a PRESS RETURN (0xA614-0xA66A), then the fight; the win
  writes 0x4A74 2 (0xA722). The log reader missed the text in p73b13 (the M6 row: to the Lead).
- **A purchase paid from the shop's pool turns the pool into platinum and a gold remainder at value** (Talonius' v1.3
  shop.pas 130, money.pas 107; p72s1's ledger: 1,633 pp + 719 gp + 4,000 sp + 23 ep = 1,819 pp after): Podol's gold
  and silver weren't lost.
- REMOVE CURSE costs 3,500 gp at the temple of Tempus (3:0 0,12, from 0,11 S; DO YOU SEEK HEALING YES).
- Party B's magic-users don't know READ MAGIC: the scrolls wait for it (`learn READ MAGIC` at the next training).
- **Tools:** `search on|off` reads the game's 0x6DCA (it trusted the plan's state, which autosearch had set); `spare
  <spell>,...|none` (tactics.SPARE: not cast in fights); under `advance none` the last two foes, or any after 3 idle
  turns, are walked to (turned ghouls at the field's edge stalled two fights); `sellitems` runs on every planned shop
  visit; `pooltake ... rest` takes every coin kind; a camp Mirror Image ends the cast; `templecure <service>@<NAME>`.
  **`readyall` readies junk and cursed items**: unready them by name instead, sell junk first.

**The measure (Player 73, 18:43-21:35):** 61 runs: 17 reached their goal, 14 losses or reloads as a tactic (deaths,
drains, the box room's c1 and c2), 30 plan or tool faults, stops by hand or partial legs (to a fight checkpoint). XP 11,176 -> 15,078 (GARRET), 4,663 -> 6,761 (DURGIN),
10,836 -> 15,452 (ALWYN), 11,064 -> 15,680 (TOMAS), 4,907 -> 7,005 (FAELAR), 10,964 -> 15,580 (NESSA). **Resume:**
`p2start/p73h3_m6final` (3:0 4,12, the inn; M6 FAIL on 3 rows waiting on the Lead; M7 gated until then).

## Player 72 (2026-11-29): M4 passed (the basilisk, then the spectre the Library's reward needs); DURGIN and FAELAR F3; M5: the auction; Podol's clearing

Lab `p72/` (`reload.txt`, `m4_checkin.txt`, `m4_checkin2.txt`). Every run `OP_MANUAL=1 OP_FIGHTDEATH=1 OP_STUCK_KEYS=1500
OP_DOWNRELOAD=3`, `tactics on`.

| stretch | plan | runs | result |
|---|---|---|---|
| M4, the basilisk | `p72_01_m4.plan` | p72a1-d1 | a1 the 13,9 N shop has no mirrors (14,8 E has); b1 the shop's greeting unanswered; c1 no route from the entry to 5,5 but by the 8,1 door; **d1 the basilisk at the first try** (a Brass Mirror each, shields and NESSA's staff off for it); **City Hall paid nothing: M4 FAIL** (15:57) |
| the Cloak | `p72_02_cloak.plan` | p72e1 | ALWYN wears the Cloak of Displacement (AC 3 -> 1) |
| M4's fix, the spectre | `p72_03_spectre.plan` | p72f1-i2 | f1 the camp refills one slot a rest (FAELAR's second Magic Missile); g1 the stacks walked on the wrong rooms (below); h1 the 8,1 door again after a reload; **i1 the spectre won, DURGIN drained: reloaded; i2 won, no drain; City Hall: the Library and three documents; the auction offered: M4 PASS** (16:14) |
| DURGIN, FAELAR F3 | `p72_04_train.plan` | p72j1 | both F3 (22, 14 HP) |
| M5a, the auction | `p72_05_podol.plan` | p72k1, l1 | k1 `SLY|NICE` answered the goblins' WHO ARE YOU? with NICE: the cover blown, the plaza's fights chained, 3 down (a reload); **l1 HAUGHTY: the auction at the first try**, Player 67's three legs, City Hall (the auction reported, 16:55) |
| M5b, Podol cleared | `p72_06_podolclear.plan` | p72m1-o1 | m1 stopped (the wander ends out of Sleep after one encounter: more rounds); n1 a plaza `prepare` cut 5 times by bands: stopped; o1 a wander and `restbands 8 2` a round (stopped for the Lead's 17:34: rest where no band comes); p1 event 10 turned the party back from 0,13 (a locked door at 2,13 W); q1 the door BASHed, the temple's rest (1,15) uninterrupted, then no route out (the wander's avoid list); **q2 a reload inside keeps the count** (1 -> 5), then NESSA down: home by the down rule and FAELAR, NESSA down on the way: a reload; **r1 from q2's count-4 fight checkpoint: 0x4AE7 254 (18:30), City Hall 255** |
| M5's town work | `p72_07_town.plan`, `p72_08_load.plan` | p72s1, t1 | s1 NESSA MU4 (KNOCK); the pooltake took only the platinum (Podol's gold and silver lost in the pool) and `sellitems` didn't run beside a `buy`; t1 the loads fixed by drops and a coin trade: **M5 PASS** (18:38) |

**Learnt** (*code*, ECL read with tools/ecl.py; each checked by a second look):
- **City Hall's Library reward needs the spectre as well as the basilisk** (ECL3 block 8 0x9DC6: `AND [4A31],96` = 96
  before 0x9DF2 writes 255 to 0x4AC2; our quests.json `library` agrees). The spectre (MON 17, 0x4A31 bit 32) comes only on
  the way out once a stacks' book is taken (ECL2 block 15 0x9A1F-0x9ADC, 0x4A2F & 159; seen: p72i1, i2 at 8,2).
- **The Library's map event numbers index a table at 0x9B5D** (the COPY_MEM base 0x9B5B + 2, as Kuto's Well's): 1 the
  garden, **2 philosophy** (12-14,6-8: Fyerdetha's, Urgund's, minor works), 3 mathematics (nothing), **4 history**
  (10-12,2-4: maps, histories, records), 5 rhetoric, which is the basilisk's room. Each step there with SEARCH on draws one.
  From a save in 2:15 the party stands at 9,14 and the 8,1 S door is locked again.
- **The clerk lists at most three open commissions** (ECL3 0xA845, 0x4A05 > 2 stops the list): the Slums, Sokal Keep
  and the books fill it until one is paid, so the auction (0xA9B0, 0x4AB0 1) waits for the Library's reward; Podol's
  auction runs only with 0x4AB0 = 1 (ECL1 block 18 0x998D: party A, without it, met none).
- **Podol's WHO ARE YOU?** (ECL1 0x9C31, PARLAY HAUGHTY SLY NICE MEEK ABUSIVE): NICE and MEEK always fight (and the
  cover is blown, 0x4A35 255); HAUGHTY and ABUSIVE pass when PARTY STRENGTH >= a 0-50 roll; SLY on a 0-30 roll.
- **Podol is cleared by nine fights won in one visit after the auction** (0x4A34: +1 a fight at 0x9E0C, held at 64 while
  the auction is on; reset at entry from another area, 0x99A5, but not when 0x49F2 is 18 already; 0x4AE7 254 on the step
  after the ninth, 0xB241). A plaza encounter is a chain of waves and counts once; a rest's interrupting band counts too
  (0x9960 -> 0x9DE2). Party A never had it (0x4AE7 0 in every p6x log).
- **Podol's hidden temple of Ilmater (1,15)** is the one safe rest: Podol's on rest (0x9914-0x9952) sets the band chance
  0x6DD2 to 0 where [C04F] is 132 (1,15) or 138 (event 10's squares, which turn the party back but for the door at 2,13
  W); 0xADAB offers free healing. From inside, `walk 1,13` and `bashdoor E W 15` lead out.
- **Tools:** none changed. `wander`'s out-of-Sleep stop and `prepare`'s five-interruption stop shape Podol's plan; the
  pooltake takes only the coins it is told (a `rest GOLD` after a `rest PLATINUM` took none: the gold stayed in the pool).

**The measure (Player 72, 15:43-18:38):** 22 runs: 9 reached their goal, 3 reloads as a tactic (p72i1 a drain, p72k1, p72q2),
10 plan or tool faults or stops (a1-c1, f1, h1, m1-p1, q1; g1 reached its goal without a book), 0 deaths in wins. XP 8,264 -> 11,176 (GARRET), 3,422 -> 4,663 (DURGIN),
8,103 -> 10,836 (ALWYN), 8,331 -> 11,064 (TOMAS), 3,666 -> 4,907 (FAELAR), 8,231 -> 10,964 (NESSA). **Resume:**
`p2start/p72t1_m5load` (3:0 4,12, the inn; M5 PASS). NESSA's picks for the next trip: her two level-2 slots hold Mirror
Image x2 (Stinking Cloud and Knock unmemorized); DURGIN and FAELAR still have a Brass Mirror readied.

## Player 71 (2026-11-29): M1 ruled and passed; M2 (Kuto's Well, Norris) and M3 (the Library) passed; the down rule on a step; `bashdoor`

The Lead's 13:20 ruling on M1 (ba9a118). Lab `p71/` (`reload.txt`, `m1_checkin3.txt`, `m2_checkin.txt`,
`m3_checkin.txt`). Every run `OP_MANUAL=1 OP_FIGHTDEATH=1 OP_STUCK_KEYS=1500 OP_DOWNRELOAD=3`, `tactics on`.

| stretch | plan | runs | result |
|---|---|---|---|
| M1's scroll flags | `p71_01_scribe.plan`, `p71_02_sleep.plan` | p71a1-a2, b1 | a1 a plan fault (picks are read once a plan); **FAELAR SCRIBEs Magic Missile**; **M1 PASS** (`m1sleep`) |
| M2a, the rug | `p71_03_m2a.plan` | p71c1-c9 | the entry's bands (13-15,4) nearly every entry: c1, c3, c8 home by the down rule, c2 a stalemate, c4 a reload (the rests drew 9 bands: cures only since), c5 a wipe on the leg home, c7 a reload (the step's fight: fixed); **c9 the rug** (`welldone`) |
| FAELAR F2 | `p71_05_train.plan` | p71d1 | F2 (12 HP); DURGIN's bow readied (he still guards: the tactics never fired it) |
| the rug's gear, NESSA MU3 | `p71_06_town.plan`, `p71_07_scribe.plan` | p71e1-e2, f1 | e1 the shop locked after hour 14 (`innwait` since); Banded Mail +1 on GARRET, the Bracers to DURGIN (AC 7 -> 4), darts; **NESSA MU3** (learnt Mirror Image), **SCRIBEd Stinking Cloud** |
| M2b, Norris | `p71_04_m2b.plan` | p71g1-g6 | g1 a camp cast of Mirror Image (not on the camp list) stopped; g2 the `answerfrom` lines in the header (never climbed down); g3 home by the down rule, then no route from the top; **g4 Norris won at the first try**, but home without the bandits' treasure (reloaded from `norris`); **g5 the treasure (13,1)**; g6 City Hall (`m2clerk`) |
| training, Friends | `p71_08_train.plan`, `p71_09_train.plan`, `p71_10_scribe.plan`, `p71_11_memorize.plan` | p71h1-h2, i1-i3, j1, k1 | h1 an empty `buy` skipped the pooltake; h2 the gems sold, coins pooled (movement 9-12), no one trained (**each trainee pays from his own purse**); i1-i2 the LEARN list's title and a glyph row taken (fixed); **i3 DURGIN F2/T3, ALWYN and TOMAS C4, FAELAR MU2** (Burning Hands); NESSA SCRIBEs Friends; **M2 PASS** (`m2done`) |
| M3, the Library | `p71_12_m3.plan` | p71l1-l4 | l1 a reload (surprised lizard men fought: WAIT since); l2 BASH failed once and left the menu; **l3 `bashdoor`: the door gave at try 7; the jar and the book**; l4 home (`libdone`) |
| GARRET F4 | `p71_13_train.plan` | p71m1 | **F4** (45 HP); **M3 PASS** (`m3done`) |

**New, general (tools):**
- **The down rule sees a fight on a `step`** (plans.py Walk; p71c7: the well's entry fight came on `step W`, ALWYN down,
  and the next walk counted fights from its own start): a walk's first look takes the fights since the last walk
  looked (`p.fights_seen`).
- **`bashdoor <dir> <away> <n>`** (plans.py BashDoor): a locked door BASHed until it gives; after a refusal, a step
  `<away>` and back (a failed BASH leaves the door's menu until the party steps onto another square: GAME.OVR's door
  flags, our main.gd `_step_into`). Answer the menu without BASH with EXIT (`LOCKED.  PICK KNOCK EXIT|EXIT`).
- **The LEARN list** (plans.py `_seq`): the title row (`<NAME>'S SPELLS TO CHOOSE FROM`) and rows of unread glyphs
  are no spells (p71i1-i2: Home sent for ever).
- **grade.py:** a magic-user scroll with Stinking Cloud isn't a flag while no magic-user has a level-2 slot (the
  Lead's 13:22: SCRIBE it at the first). **marker.py:** a max HP under the average (the roll) is written off, listed
  as a note (Players 65 and 70 did it by hand; the Lead may veto: board).

**Learnt:** (*code*, ECL8 block 29) the bandits' treasure is event 13 at 13,1 on the catacombs' map, open while
scratch 0x4A0F is 250 (Norris' win; leaving the area clears it); the event table is at AFD0 (the ON_GOTO's
COPY_MEM base AFCE + 2: event 6, the secret door at 5,8, and event 12, Norris, check). (*seen*) Kuto's Well's entry
(13-15,4) met a band on 8 of 11 entries until 0x4A22 reached 9-10. The Library's 8,1 S door bashes at 18/00.
In the shops and halls the trainee pays his own fee. A cheap band that avoids or is surprised by the party is let go
(WAIT; Jeremy's band rule): the plans' answers now say so. **The original's QUICK stall** (p71c2): NESSA on QUICK
(the tactics' 9 idle turns) drew dice for 600 s, the screen unchanged, no key wanted (3 lizard men standing).

**The measure (Player 71, 13:16-15:40):** 34 runs: 17 reached their goal (3 of them home by the down rule), 3
reloads as a tactic, 1 wipe, 1 stalemate, 12 plan or tool faults (g3's a down-rule trip that stopped); 0 deaths in wins. XP 4,298 -> 8,264 (GARRET),
1,908 -> 3,422 (DURGIN), 4,298 -> 8,103 (ALWYN), 4,365 -> 8,331 (TOMAS), 1,921 -> 3,666 (FAELAR), 4,230 -> 8,231
(NESSA). **Resume:** `p2start/p71m1_m3done` (3:0 4,12, the inn; M3 PASS).

## Player 70 (2026-11-29): the route's markers (`marker.py`), the gate, SEARCH on by area; party B made (M0 PASS)

Jeremy's 09:52 and 09:59 (party A stops; a new party; the route gated by markers, a check-in at each; no hireling);
Gold Box Guide 15's markers (`docs/strategy/poolrad-markers.md`). Lab `p70/` (`reload.txt`, `create_c1.out`).

**New, general (tools):**
- **`marker.py <M0..M10> <save dir> [--record]`**: PASS / FAIL for each line of a marker, read from the guide's
  `poolrad-markers.md` (each table row's proof: `flag 0xNNNN = v / >= v / bit b set`, several flags, `text "..."`;
  anything else MANUAL), the floor (XP 0xAC; a multi-class member at half), the grade (`grade.py`, no FLAG); M0's own
  lines (six members, no hireling; CON 15+; max HP the first level's top; the human fighter 18/00). Text proofs are
  searched only in the **save's lineage**: its run's log up to the checkpoint, then the run its p2start save came from
  (`logs/<run>.queue.txt`: "from <run>_<checkpoint>"), back to a save no run made: a pile found in a reloaded try
  doesn't count. Logs from before Player 70 have no TEXT lines: a text not found there is UNKNOWN (fails). Then the
  party summary table (markers rule 3; PARTY STRENGTH the original's figure, GAME.OVR 0x200C as our ecl_vm.gd works it).
  `--record` appends the verdict to the lab's `markers.txt`. `marker.py gate M<n> <save>` and `marker.py search-areas`.
- **The gate** (plans.py `marker M<n>`, `approved <who> <time> [why]`; player.py): a plan naming its marker starts
  only when markers.txt has a PASS of M<n-1> for the start save or a save in its lineage; else the run ends at once
  ("GATE ... REFUSED" in the log and summary). `approved` overrides it, logged. M0 has no gate.
- **TEXT lines** (player.py): the game's text box (rows 17-22) as it changes, outside fights: the piles' messages.
- **SEARCH on by area** (player.py `autosearch`, `game.searching()`): on a walking screen in an area the treasure
  chart marks (`marker.py search-areas`: 2:15 2:20 8:29 1:24 4:21 4:10 7:23 8:16 5:3) with the scripts' 0x6DCA at 0,
  press S. **0x6DCA is the ECL cell in the [DS:0x49D6] buffer (+0x2A00), as the area's cell** (seen at 3:0 0,4: S
  toggled it 0 -> 1 -> 0; DS:0x6DCA and the [DS:0x49D2] buffer stayed 0). `OP_AUTOSEARCH=0` turns it off; three
  presses with no effect give up with a report.
- **`create.py --modify`**: after the ADDs, MODIFY on every member: the human fighter's STR Right to 18/00 (18/97 ->
  18/98 -> 18/99 -> 18/00: seen), CON to 15, HP to the first level's top for the class and new CON (`marker.max_hp1`);
  each Right checked; then KEEP.

**The test on party A** (Methods 10's second look; Guide 15's read of `p68e1/rtown8`): M1 PASS the treasure room
(0x4AD6 255) and City Hall (0x4ABB 255); **FAIL the leather bag (0x4ACC 0), the valuables (0x4ACE 250: the fight won,
the pile not found), the floorboard chest (0x4A83 0)**, the sack-of-grain fight (0x4AD9 0); M2 **PASS the rug (0x4A23
31: bit 4)** and Norris (0x4AA6 255); M3 FAIL the jar and the book (0x4A2F 0). Second look: the checkpoint's index line
(read from memory when it was saved) has 4A23=31, 4AA6=255, 4ABB=255, 4ACE=250, 4AD6=255 and no 4ACC, 4A83 (0): the
same. Agrees with Guide 15 on every line.

**Party B** (`plans/p70_party_b.txt`): GARRET human F, DURGIN dwarf F/T, ALWYN human C, TOMAS human C, FAELAR elf F/MU,
NESSA human MU. Made by `create.py p70c1 ... --seed=70000001 --modify --begin` (45 rolls: GARRET 31 for 18/xx, NESSA 9
for INT 16), saved by hand-keys (E, S, H, N: `logs/p70c1.log`) to `p2start/p70_party_b`. Shopped (`p70_00_newphlan.plan`,
party A's loadout; `p70a1`, one try): **M0 PASS** (`p70a1/shopped`, `p2start/p70a1_shopped`; route-log.md).

**M1, the Slums (2:20), SEARCH on** (every run `OP_MANUAL=1 OP_FIGHTDEATH=1 OP_STUCK_KEYS=1500 OP_DOWNRELOAD=3`, `tactics
on`; Jeremy's method by the Lead's 11:26 and 11:28: the bands first, then the piles and set fights, then City Hall):

| stretch | plan | runs | result |
|---|---|---|---|
| the bag, the treasure room (level 1) | `p70_01_m1a.plan` | p70b1-b14, d1-d7, e1 | b1 a rest drew bands: wiped (`norest` since); b2-b6 no route to the floorboard chest (behind event 15); b7-b11 the walk out spell-less: 5 lost (a plan fault: a rest in the room's dead end since); **b14 home with DURGIN at 56 XP** (down at both finds): redone with `allup` (d1-d2), e1 home (`m1town1`, 0x4A80 14) |
| the bands | `p70_02_bands.plan` | p70f1 | one sortie: **0x4A80 15, the bands stop** (`bandsdone`) |
| the valuables, the potion errand | `p70_03_m1c1.plan` | p70g1-g2 | g1 a plan fault (BASH); **g2 all in one try** (`c1done`) |
| the sale, training 1 | `p70_04_sell.plan`, `p70_05_train1.plan` | p70h1-h2, i1-i2 | the gems and jewels: 2,922 pp; **GARRET F2, ALWYN and TOMAS C2, NESSA MU2** (Magic Missile) (`train1`) |
| events 1, 2, 6 | `p70_06_m1c2.plan` | p70j1-j3 | 6 lost twice (3 down), **won at j3** (`c2done`) |
| training 2 | `p70_07_train2.plan` | p70k1-k2 | **ALWYN, TOMAS C3; DURGIN thief 2** (`train2`) |
| events 9, 13 | `p70_08_m1c3.plan` | p70m1-m4 | 9 wiped once, won at m2; 13 won at m2 (lost to `allup` at the inn: fixed), m3 a stalemate, **won at m4** (home by the down rule) |
| events 14, 15, the floorboard chest | `p70_09_m1c4.plan` | p70n1 | **all in one try** (`c4done`, 0x4ABB 24) |
| the loadout | `p70_10_gear.plan` | p70o1 | the piles' gear shared out, darts, the coins pooled (`geared`) |
| training 3 | `p70_11_train3.plan` | p70p1 | **GARRET F3** (33 HP; 4,298 XP over 4,001: missed at `geared`) (`train3`) |

**M1 check-in (13:07): FAIL on three rows, all to the Lead:** the sack-of-grain row is the troll room (event 20); the
potion man's text isn't seen (0x4A81 255 proves it); City Hall needs 0x4ABB 25, the 25th the trolls. Every pile else
and every floor passed; the grade's two scroll flags written off.

**New, general (tools):**
- **The down rule** (Jeremy 2026-11-29 11:22; plans.py Walk, `DownCheck`, `tripend <checkpoint>`): after a walk's fight
  (a band's, or the event's on the walk's own target square: p70j1) with a member down, the cures in hand only; anyone
  downed not over half their HP ends the trip: on to just before the `tripend` checkpoint (the leg home, as `homeif`);
  past it, on home; none: stop as a reload. On by default (`OP_DOWNRULE=0` off).
- **`allup [off]`**: a walk never steps onto its target's event square with a member at 0 HP (the downed get no share
  of a pile): a reload instead. **Off on the leg home** (p70m2: the inn's square is an event).
- **`wander x1,y1 x2,y2 <n> [avoid ...] [until NNNN>=v]`** (Jeremy's 11:26): back and forth near an entrance meeting
  bands until n fights, no Sleep memorized, or the cell's value; a fight checkpoint resumes into it.
- **`flaggoal NNNN>=v <checkpoint>`**: as `xpgoal`, by a script cell (the sorties end at 4A80>=15).

**Learnt (*code*, ECL2 block 20; *seen*, p70):** the Slums' walking band comes when RANDOM 0-13 (+4 while SEARCHing,
+5 once 0x4A0B is 255) is over 12: 1 step in 14, 5 in 14 with SEARCH (9B3A; measured 2.8 squares a fight in p70b);
**the move, rest and rope-guild generators stop at 0x4A80 15 won bands** (9B32, ADD6; seen: no band in p70g2's whole
walk, and rests in the Slums safe after); 0x4ABB counts every won fight (B69C) to 25; events 3 and 19 close once the
potion is delivered. A pile's text that goes straight to the treasure screen isn't on any settled screen (TEXT misses
it). Clerics' training at 3:11 5,0; the thieves' hall at 9,0 trains on the walk to 10,0.

**The measure (Player 70, 10:01-13:15):** 42 runs: 13 reached their goal, 12 reloads as a tactic (3 down, the down
rule, `allup`), 6 wipes, 1 stalemate, 10 plan or tool faults; 0 deaths in wins. XP 0 -> 4,298 (GARRET), 1,908 (DURGIN),
4,298 (ALWYN), 4,365 (TOMAS), 1,921 (FAELAR), 4,230 (NESSA). **Resume:** `p2start/p70p1_train3` (3:0 4,12, the inn; GARRET F3).

## Player 69 (2026-11-29): Cadorna's Textile House (all but the box room); MIRA MU3; Grishnak won; the box room stuck

The Lead's 04:58 answer (c), Cadorna's Textile House now. Lab `p69/` (`reload.txt` every try, `grade.log` every grade,
forecast, write-off and result). Every run `OP_MANUAL=1 OP_FIGHTDEATH=1 OP_STUCK_KEYS=1500 OP_DOWNRELOAD=3`, the
general rules, `tactics on`. In and out by land (3:0 0,4 W, 2:20, 8:29, 1:18 11,15 S; home by 4:2 11,0 N): those
areas' bands are spent but Podol's.

| stretch | plan | runs | result |
|---|---|---|---|
| trip 1 (events 23, 24, 1) | `p69_01_trip1.plan` | p69a1-a8 | a1 a plan fault; a2-a4 4:2's spiders after Podol's band took the Sleeps; a5 event 1's hobgoblins spell-less; a6 a drain (the wight band at 8,2); a7 deaths; **a8 done** (`xtown1`) |
| trip 2 (2, 4, 22, 5) | `p69_02_trip2.plan` | p69b1-b3 | b1 ISOLDE at 0 walked on to a wipe (`homeif` made); b2 event 5 spell-less; **b3 done** (`xtown2`) |
| trip 3 (12 13 16 14 15 20 21) | `p69_03_trip3.plan`, `p69_03b_trip3b.plan` | p69c1, d1-d3 | the shop's regroup (the copper); 12-20 done; **event 21 lost** (c1, d1, d2) |
| the south-west (7 3 6 8 19 17) | `p69_04_sw.plan` | p69e1-e5 | **all six in one leg** (e1); e2-e3 the walk home crossed Grishnak's 2,12 (event 18) spell-less: a plan fault; e5 home (`xtown5`) |
| Podol's bands | `p69_05_podolbands.plan` | p69f1 | 2 trips, ~12 bands, 0 losses: **MIRA 5008** |
| MIRA MU3 | `p69_06_train.plan` | p69g1 | **MU3, Stinking Cloud** (`mu3`, 07:12) |
| Grishnak (event 18) | `p69_07_grishnak.plan` | p69h1-h6 | h1 lost (his Hold Person on four); **h2 won**, 0 deaths, ~+330 a member; the pile: Cursed Necklace, Brass Key, Potion, two MU scrolls; **no Gauntlets**; h3-h4 a plan fault (2,11's way out); h6 home (`gtown`) |
| the scrolls | `p69_08_scribe.plan` | p69i1 | READ MAGIC, then MIRA SCRIBEs Burning Hands, Mirror Image, Detect Invisibility, Reduce (`scribed`) |
| the box room (event 21) | `p69_09_box.plan`, `p69_09b_box.plan` | p69j1-j2, k1, m1-m3 | j1 a tool fault (`prepare` ended with empty slots); j2 Podol's door rest chained 9 bands; k1 turned home (`homeif spells`); **m1-m3 lost at full spells** (m3 within 13 HP): **stuck, 7 losses: to the Lead** (stuck-fights.md section 8) |
| City Hall; F2 | `p69_11_clerk.plan`, `p69_12_train.plan` | p69l2, n1 | the clerk: nothing without the box; **ELANDOR and BROK F2** (`ftrain`) |
| the box room, (a) | `p69_09c_box.plan`, `p69_09d_box.plan` | p69o1, p1 | the Lead's 09:32 (a): the Fireball scroll, `advance`, BERIC's Potion, the box OPENed; o1's walk-in bands (Podol, three in 4:2) took the spells and half the HP: home; p1: a `prepare` rest at the door under `OP_REST_INTERRUPTS=1` (a cut rest reloads the door), at the door with full spells (`b1ready`), **stopped at the fight's first round: Jeremy paused the lane (09:48)** |

**New, general (tools):** `homeif <checkpoint> [spells]`: skip ahead to the checkpoint (a leg's walk home) when the
party isn't healthy, or with `spells` when a member's `picks` aren't all memorized. `prepare`: an interrupted rest
rests again while the picks are unmemorized (p69j1: it had ended at full HP with MIRA's 3 slots and BERIC's 6 empty).
tactics.py: **Sleep aims at the 3x3 with the most hit dice expected to sleep**: the original spends the 4d4 pool
greedily in target order at its costs (level 0-1 1, 2 2, 3 4, 4 6, a level-5 monster 10, higher 20; Talonius'
SleepHandler, v1.3), the figures' order taken as the target order (p69m3: on a hobgoblin bunch, not the ogre).

**The measure (Player 69, 05:03-09:50, ~4h45m):** 40 runs: Textile House events done (trips 1-2, 3's 12-20, the
south-west), Grishnak won (h2), MIRA MU3 (g1), ELANDOR and BROK F2 (n1), the scrolls scribed (i1); losses: 7 at the box
room (stuck), 9 other losses or reloads (spiders, a drain, deaths, spell-less fights), 8 plan or tool faults. 0 deaths
in wins. XP 4572 -> 5617 for MIRA (`p69o1_b20`: CORVIN 5543, BROK 2285, ISOLDE 5672, BERIC 5295, ELANDOR 2364, the
WARRIOR 8528). Unspent: the Fireball scroll (for the box room), BERIC's Potion, CORVIN's clerical scroll, the Blink
scroll. **Resume:** `p2start/p69p1_b1ready` (4:2 11,14, the box room's door, full spells) with `p69_09d_box.plan
--after b1ready`, `OP_REST_INTERRUPTS=1`; the Lead's (a): up to five tries, each loss to `docs/strategy/losses.md`.

**Learnt:** Podol (1:18) still draws bands though 0x4A35 is 255: one most walks, one at every rest at its door (nine in
a row, p69j2): no camp before 4:2; 4:2's own bands (the wight and ghouls, the spiders) roam its entrance. The coins:
copper weighs (movement 6): POOL at the shop, one purchase, `pooltake` (p69c1). Grishnak's pile is the gear map's first
group only. The box is worth opening (poolrad-xp-route.md stop 7: 13,603): p69_09c answers OPEN.

## Player 68 (2026-11-29): bands for MIRA's MU3 in short trips; Kuto's Well's bands spent; to the Lead

The Lead's 03:39 answer (a): bands in short trips, one rest at Kuto's Well's top, then home to the inn, spells full at
every rest, the first hour measured. Lab `p68/` (`reload.txt` every try, `grade.log` the forecast, the measure and the
result). Every run `OP_MANUAL=1 OP_FIGHTDEATH=1 OP_STUCK_KEYS=1500 OP_DOWNRELOAD=3`, the general rules.

| stretch | plan | runs | result |
|---|---|---|---|
| bands, 8:29 3,4 then the inn | `p68_01_bands.plan` | p68a1 | trips 1-2 (2 bands, +85 XP a member standing); trip 3's walk back: `fightcheck`'s prepare rest after each walk fight chained 10 bands at 14,4, stopped by hand (a plan fault: `norest` added) |
| the same, `norest` | `p68_01_bands.plan` | p68b1-b3, d1 | b1, b2 reloads (three down: 4 lizard men, 6 gnolls); b3 trips 3-4 and a reload in trip 5 (its rest began with MIRA at 0: `restbands` now skips an unhealthy rest); d1 trips 5-6 |
| the same | `p68_01_bands.plan` | p68e1 | trips 7-8: no band; stopped: **the bands are spent** |

**Kuto's Well's top's bands are spent** (*code* and *seen*): 8:29's script (ECL8 block 29) adds 1 to 0x4A22 a band
(0xAC96-0xAC9D) and at 10 writes 255 (0xA3DB-0xA3E6): no band after. 0x4A22 went 2 (r1a) to 8 (`rtown4~w61f7`) to 255
(`rtown5`); trips 6-8 (an 8-hour rest each at 3,4) drew none. Podol's 0x4A35 is 255 too, and the Slums' and the
Library's were spent before (Players 59, 66): **the city has no bands left for party A.**

**New, general (tools):** `restbands <hours> <n>`: a camp rest of that many hours (memorizing first) that ends after n
fights, so the plan goes home instead of chaining (p67f2); skipped when the party isn't healthy (the checkpoints'
rule). On band trips use `norest` on the walks: `fightcheck`'s prepare rest after a walk fight is itself a rest that
draws bands (p68a1).

**The measure (Player 68, 03:42-04:55, ~73 minutes):** 8 runs: 2 trips' stretches done (d1, and the trips inside a1,
b3, e1), 3 reloads (b1-b3), 1 plan fault (a1), 1 started from a missing save by mistake (c1, stopped at once), 1
stopped at the bands' end (e1). 0 deaths, 0 wipes. **MIRA 4311 -> 4572 (+261 in the first 64 minutes: ~245 an hour,
at the Lead's ~250 line)**; 429 short of 5001. XP at `p2start/p68e1_rtown8` (3:0 the inn, full): CORVIN 4410, BROK
1817, ISOLDE 4539, BERIC 4162, ELANDOR 1876, MIRA 4572, the WARRIOR 7544. `p68_02_train.plan` (MU3, Stinking Cloud,
BROK's 80 pp to MIRA) is written and not run. Unspent: CORVIN's clerical scroll.

## Player 67 (2026-11-29): City Hall's clerk; Podol Plaza done; Norris won; CORVIN F3, BERIC C3, BROK T2; tier 2 blocked at Stinking Cloud

The Lead's 02:18 answers to Player 66 (Norris: Podol first for levels, train, Norris with the forecast; the Library
waits for Knock after Stinking Cloud). Lab `p67/` (`reload.txt` every try, `grade.log` every grade, forecast and
result). Every run `OP_MANUAL=1 OP_FIGHTDEATH=1 OP_STUCK_KEYS=1500 OP_DOWNRELOAD=3`, the general rules, `fightcheck on`.

| stretch | plan | runs | result |
|---|---|---|---|
| City Hall's clerk; Podol in one go | `p67_01_podol.plan` | p67a1-a2 | the clerk: **+423 XP a member** and the auction commission (0x4AB0 1: `town14`); then on cures only the crossing's bands and Podol's events 7 and 1 put CORVIN and BROK at 0, the plan's checkpoints saved that party, a wipe at 1:18 5,6; a2 stopped by hand |
| BERIC C3; Podol in three legs | `p67_02_podol.plan` | p67b1 | **done at the first try, 0 deaths**: DISGUISE, the auction (STAND, MAKE, FOLLOW), the duel by CORVIN (Long Sword +1, Chain Mail +1), events 8 7 1 3 2 11 9 5 6, each leg home to the inn; the clerk (0x4AB0 255) |
| the sale; Norris (the sixth try) | `p67_03_norris.plan` | p67c1 | the duel's Chain Mail +1 sold (1750); **Norris won at the first try, 0 deaths** (met at 1,5; BERIC's Hold on Norris; round 1's Sleeps on kobolds, the lizard men adjacent); XP only to those standing at the end |
| the clerk again | `p67_04_clerk.plan` | p67d1 | **+195 XP a member** (Kuto's Well); Cadorna's summons (0x4A97 255) |
| training | `p67_05_train.plan` | p67e1-e2 | e1 a plan fault (no PARTNER answer); **CORVIN F3** (23 HP), **BROK F1/T2** (`town18`) |
| bands for MIRA's MU3 | `p67_06_bands.plan` | p67f1-f2 | f1 a plan fault (2:20's locked door, 9,2); f2: no band on two crossings at full HP; the third's rest at 8:29 3,4 drew 18 bands in a row, then **4 lizard men destroyed the party** with its spells spent: a loss; stopped, to the Lead |

**Tier 2 is blocked at Stinking Cloud** (to the Lead): the Library is barred (Knock after Stinking Cloud), the troll
room waits for Stinking Cloud, MIRA is 4311 of 5001 (MU3), Podol is done, and a band is worth ~18 XP a member
(p67a1 town14 -> pin) and comes only through rests that chain (p67f2; Player 66's f1-f4).

**New, general (tools):** `checkpoint <name> healthy`: no save when anyone is down or the party is under 2/3 of its HP
(the fight checkpoints' rule; p67a1's `pa`/`pb`). tactics.py: **Sleep aims at the 3x3 with the most hit dice** (the
records' levels summed, the count on a tie; the Lead's 02:18): the L3 lizard men before the L0 kobolds, though not
those touching the line (Sleep catches allies).

**Learnt:** City Hall's clerk pays XP for each area cleared, once (Slums +423, Kuto +195 a member), and gives the
auction commission Podol's DISGUISE needs: visit her after each area is cleared (from 4,5 step E).
A fight's XP goes only to the members standing at its end (p67c1: CORVIN and BROK at 0, nothing). Podol's three legs
each home to the inn cost no reload where one long leg on cures wiped.

**The measure (Player 67, 02:21-03:35, ~75 minutes):** 10 runs: 5 done (b1, c1, d1, e2 and a1's clerk part), 2 wipes
(a1 Podol, f2 the rest chain), 3 plan faults (e1, f1, and a1's unhealthy checkpoints: fixed), 1 by hand (a2). Set
fights won: Podol (10 fights), Norris (at the sixth try overall, the first this run). 0 deaths in wins. XP at
`town18`: CORVIN 4149 (F3), BROK 1783 (F1/T2), ISOLDE 4278 (C3), BERIC 3986 (C3), ELANDOR 1758, MIRA 4311 (MU2), the
WARRIOR 7305. Unspent: CORVIN's clerical scroll. Last save: `p2start/p67e2_town18` (3:0 the inn, full).

## Player 66 (2026-11-29): the Slums' events 12, 14 and 9 won, 19 done; four trained; the Library barred; Norris stuck

The Lead's 23:08 answer to Player 65 ((a): leave Norris, the Library's jar and book, the Slums' events 12 and 9, train,
then Norris). Lab `p66/` (`reload.txt` every try, `grade.log` every grade, write-off, forecast and result). Every run
`OP_MANUAL=1 OP_FIGHTDEATH=1 OP_STUCK_KEYS=1500 OP_DOWNRELOAD=3`, the general rules, `tactics on`, `fightcheck on`.

| stretch | plan | runs | result |
|---|---|---|---|
| the rug's gear, home, the Slums' event 12 (0,0) | `p66_01_slums12.plan` | p66a1-a3 | a1, a2 reloads (5 and 3 down); **a3 to `town3`**: event 12 gave 20 Arrows +1 (and coins); a chain of fights at 2:20 13,7 on the way back gave ~1100 XP a member |
| the sale; training | `p66_02a_sell.plan`, `p66_02b_train.plan` | p66b1-b2, c1 | gems sold (b1's sale money went into the shop's pool: GET YOUR MONEY, a stop; b2 to the purses); **CORVIN F2, ISOLDE C2, BERIC C2** (`town4`) |
| Norris (1) | `p66_03_norris.plan` | p66d1-d6, e1-e4, f1-f4 | d1 a reload at the well's entry camp; d2-d5 a tool stop (below); d6 a plan fault (below); **e1-e3 lost** (Norris in the rest at 1,10, from a hurt `well2`); f1-f4 the well-top camp's kobold and gnoll bands: 3 reloads, stopped |
| bands near the city; MIRA MU2 | `p66_04_bands.plan`, `p66_05_mira.plan`, `p66_06_mira2.plan` | p66g1, h1, i1 | the walks drew bands only while someone was hurt (a `heal` rests only then); `campday 1` at 14,4 did; **MIRA MU2** (2530; learnt Magic Missile; `town8`) |
| Norris (2) | `p66_07_norris2.plan` | p66j1 | **lost** (the crossing spent the Sleeps; the rest at 1,10 interrupted by the band) |
| camps for C3 | `p66_08_camps.plan` | p66k1 | 24 camps, **no band: the city's bands have run out** (0x4ABB 254 from the 23rd band; poolrad.md's Inbox) |
| the Slums' event 14 (1,5, 32 orcs) | `p66_09_slums14.plan` | p66l1-l2 | **won at the first try**, 0 deaths, +177 XP a member (l1's way home avoided event 13's squares, its only way out) |
| the Slums' event 19 (15,12) | `p66_10_slums19.plan` | p66m1-m2 | m1 a plan fault (a walk twice); m2: no fight, nothing taken (0x4A81 250) |
| the Slums' event 9 (3,3) | `p66_11_slums9.plan` | p66n1 | **won at the first try** (the Lead's "only after level 2" read as trained to level 2: event 14, larger, had just been won): Broad Sword +1 x3, Flail +1, Chain Mail +1 |
| the sale; ISOLDE C3 | `p66_12a_sell.plan` | p66o1-o2 | o1 discarded (a TRADE from the hired WARRIOR does nothing; ISOLDE's banded sold under her); o2: two Broad Swords +1 sold (1000 gp each), **ISOLDE C3** (Hold Person x2) |
| Norris (3) | `p66_13_norris3.plan` | p66p1 | the coins POOLed at the shop by a purchase, only platinum and gold taken back (movement BERIC 3 -> 9+); the arrows to the bows; reached 1,10 full; **lost at 1,5**: the fifth loss in a row, **stuck** (`docs/strategy/stuck-fights.md` section 7) |

**The Library is barred to party A** (to the Lead): both doors (2:15 8,1 S, 9,14 N) are door type 3 in GEO2 block 15's
door plane, and Talonius' BashDoor fails a barred door outright below Strength 18/91 (CORVIN 18/07); PICK never opens
one. Player 58's 12 failed tries agree. KNOCK is the way.

**New, general (tools):** player.py resumes a fight checkpoint taken before the plan's first checkpoint (`start~w...`,
p66d2-d5: "no checkpoint 'start'") from the plan's top.

**Learnt:** copying a plan's header with `grep "^answer"` takes its `answerfrom` lines too (p66d6: CLIMB UP YES from
the start, up and down at the well for ever): grep `"^answer "`. **The original keeps a trainee's load from before the
1000 gp fee** (MIRA: record 0x102 1174 and movement 6 at `town8`, after the fee and a rest; READY recounted it: 144,
movement 12 at `town8b`, her coins and items weighing ~144): a READY after training. Talonius' PayFromCreature recounts
(to main, not checked in ours). A hired NPC won't TRADE an item away (p66o1). A shop's POOL with the coins left there
on leaving (GET YOUR MONEY NO) drops copper and silver for movement.

**The measure (Player 66, 23:11-02:12, ~180 minutes):** 36 runs: 11 done, 5 wipes (all Norris: e1-e3, j1, p1), 6
reloads as a tactic (a1, a2, d1, f1-f3), 4 tool stops (d2-d5: fixed), 4 plan faults (b1, d6, l1, m1), 2 by hand (e4,
f4), 1 discarded (o1). 0 deaths in wins. Set fights won: events 12, 14, 9 (each at the first try). XP at `town13`:
CORVIN 3119 (F2), BROK 1384, ISOLDE 3127 (C3), BERIC 2835, ELANDOR 1234, MIRA 3160 (MU2), the WARRIOR 6154.
Unspent: CORVIN's clerical scroll (2 Cure Light Wounds). Money: BERIC 200 pp (his C3 at 3001), little else.
Last saves: `p2start/p66o2_town13` (3:0 the inn; the loadout before the fixes), `p66p1/town13b` (the fixes done).

## Player 65 (2026-11-28): MODIFY's HP (`--hp-bonus`); the Slums at level 1 won with fight checkpoints; Kuto's Well to the rug; Norris stops it

The Lead's 21:08 answers to Player 64: MODIFY HP (b), the Slums (a). Lab `p65/` (`reload.txt` every try, `grade.log`
every grade, write-off and the fight forecast). Every run `OP_MANUAL=1 OP_FIGHTDEATH=1 OP_STUCK_KEYS=1500
OP_DOWNRELOAD=3` (from p65e1), the general rules, `tactics on`.

**Creation again** (`create.py p65c1 plans/p64_party_a.txt --seed=64000001 --con=15 --hp-bonus=1`): the same 57 rolls
and party as p64c1; MODIFY's HP row +1 on BROK, ISOLDE, MIRA (HP 6, 6, 3; each Right checked). The save's max HP 0x32
is raised, the rolled 0xB1 stays (5, 5, 2). Start save **`p2start/p65_party_a`** (3:0 0,4, BEGIN, ENCAMP SAVE H).

**New, general (tools):**
- `create.py --hp-bonus=<n>`: with `--con`, Down twice more from CON to the HP row and Right n times, then KEEP.
- **`fightcheck on`** (plan line; plans.py Walk, player.py): after every won fight on a walk, `prepare` (under `norest`:
  cures only), then a checkpoint named `<last checkpoint>~w<the walk's plan line>f<fight>`; `--after=` that name resumes
  the walk itself (the reload loop does it as for any checkpoint). Skipped when anyone is at 0 HP or the party is under
  2/3 of its HP (p65g1 saved ISOLDE at 0 and g2 lost from it), and on `inntrip` walks (no plan line: p65h5's `w0`).
- **`OP_DOWNRELOAD=<n>`** (player.py): a fight that ends with n or more members at 0 HP stops the run as a reload (reload
  as a tactic; p65d1's fight 10 left 4 of 6 down and the rests after it drew band after band).

| stretch | plan | runs | result |
|---|---|---|---|
| 1 New Phlan | `p64_01_newphlan.plan` | p65a1 | done in one try: `shopped`; grade 1 flag, MIRA's HP 3 against 3.5 (written off: the roll) |
| 0-1 the hire, the Slums at level 1 | `p65_02_slums.plan` (P64's + `fightcheck on`) | p65d1, e1-e4 | the hire rolled a WARRIOR (13 HP, Long Bow, no arrows); d1 4 down (by hand), e1 wiped, e2-e3 reloads (3 down), **e4 to `slums`** (14,10) from e03's fight checkpoints; XP 218-535 |
| 1 Kuto's Well, part 1 | `p65_03_kuto.plan` | p65f1-f4, g1-g4, h1-h5, i1-i3 | town: Leather Armor +1 to BROK, Bracers AC 6 to MIRA, the plain leather sold, 20 arrows to the WARRIOR (`town1`); f1 a plan fault (one `inntrip` served both areas: now one per area); the crossing of the Slums to 0,4: f2-h5 lost or stopped 12 times (bands of 9 kobolds or 12 goblins; the rests after each band drew more), `norest` across it; **i1 crossed** (`well1`), i2 wiped, **i3 to `rug`** (7,14) |
| 1 Kuto's Well, part 2 | `p65_04_kuto.plan` | p65j1-j3 | the rug's gear: Bracers AC 4 to ELANDOR (chain dropped), Banded Mail +1 on CORVIN, Quarter Staff +1 to MIRA; **Norris' band (Norris 25 HP, 5 lizard men, 9 kobolds: 116 HP) wiped the party twice** (j1 in the rest at 1,10, j2 at 1,5 after `pre12`); the forecast says lost; **stopped: to the Lead** |

**The wand:** none in the Slums at level 1: the kobold leader's pile (7,0, p65e2 201-206 s) gave Bracers AC 6 alone,
and no take note of d1-e4 names one; poolrad.md's row lists a Wand of Magic Missiles for the Slums
without its square: not found (one look; the skipped events 9, 12, 14, 16, 19 not seen).

**Grishnak's pile (Guide 15's 20:00):** no Player 60 run stood on 4:2 3,11 (every p60 log: 3,10 and 4,11 only, passing;
second look, the plans: no walk to 3,11): the room was never entered, so the Gauntlets and the two MU scrolls were never
fought for, not fought and left.

**The measure (Player 65, 21:13-23:03, ~110 minutes of play):** 25 tries: 3 done (a1, e4, i3), 7 wipes (e1, g2, h2, i1,
i2, j1, j2), 9 reloads as a tactic (d1 by hand, e2, e3, f3, g1, g3, h1, h3, h4: 3+ down), 6 stops (f1 the plan fault, f2
and h5 rests interrupted 5 times, f4, g4, j3 by hand). 0 deaths in wins (OP_FIGHTDEATH). HP lost per fight not tallied.
XP at `rug`: CORVIN, ISOLDE, MIRA 1194, BERIC 877, ELANDOR 542, BROK 530 (nobody at level 2; clerics need 1501). Unspent:
CORVIN's clerical scroll (2 Cure Light Wounds). Grades: at `shopped` and `slums` (`grade.log`), not at each hard door.
Last saves: `p2start/p65i3_rug` (8:29 7,14), `p65j2_pre12` (8:32 1,10, before Norris).

## Player 64 (2026-11-28): the new party A by creation and MODIFY; the party grade (`grade.py`)

Jeremy's 19:48/19:52 decision (ideas Decisions 2026-11-28 19:52): party A remade, the same six classes, CON raised to
15 by MODIFY CHARACTER. Lab `p64/` (`grade.log`: every grade and its write-offs).

**Creation** (`create.py p64c1 plans/p64_party_a.txt --seed=64000001`, then MODIFY by hand-keys in DOSBox, logged in
`logs/p64c1.log`; reproduced by `create.py p64c2 ... --con=15`, the same rolls and the same result). MODIFY's keys: the
hall's roster cursor moves with Home (up) and End (down); MODIFY CHARACTER opens the lit member's sheet with STR lit
(purple); Down steps INT, WIS, DEX, CON, CHA, HP; Right raises the lit value by 1; KEEP keeps, EXIT drops every change.

| member | race, class, alignment | rolls | scores as rolled (sheet) | CON after MODIFY | HP |
|---|---|---|---|---|---|
| CORVIN | human male fighter, LG | 37 (STR 18/xx) | STR 18/07 INT 13 WIS 14 DEX 14 CON 16 CHA 11 | 16 | 8 |
| BROK | dwarf male fighter/thief, NG | 1 | STR 16 INT 15 WIS 13 DEX 14 CON 14 CHA 14 | **15** | 5 |
| ISOLDE | human female cleric, LG | 14 (WIS 16+) | STR 16 INT 15 WIS 16 DEX 14 CON 10 CHA 14 | **15** | 5 |
| BERIC | human male cleric, NG | 2 (WIS 16+) | STR 15 INT 10 WIS 18 DEX 15 CON 15 CHA 15 | 15 | 6 |
| ELANDOR | elf male fighter/magic-user, CG | 1 | STR 15 INT 14 WIS 15 DEX 15 CON 16 CHA 18 | 16 | 7 |
| MIRA | human female magic-user, NG | 2 (INT 16+) | STR 14 INT 16 WIS 10 DEX 12 CON 12 CHA 18 | **15** | 2 |

**The original doesn't recount HP after MODIFY raises CON** (reported to the Lead): the sheet kept BROK 5, ISOLDE 5,
MIRA 2 through each Right and after KEEP (frames: the MODIFY page at CON 15, the roster after KEEP); second look, the
save's bytes: the three unmodified members have max HP 0x32 = 0xB1 (the roll) + CON bonus (CORVIN 6 + 2, BERIC 5 + 1,
ELANDOR 5 + 2), the three modified 0x32 = 0xB1 (5, 5, 2). MODIFY's own HP row knows the new bonus: MIRA's HP rises
by Right to 5 at most (d4 + 1), ELANDOR's to 9 (both left by EXIT, unchanged). Start save **`p2start/p64_party_a`**
(3:0 0,4 W 00:00, ENCAMP, SAVE H; no items).

**`grade.py <save dir> [--front=A,B] [--room="troll ogre"] [--door] [--plan=<plan>] [--log=<file>] [--what=<text>]`**
(new, general): the party grade on the Lead's spec (2026-11-28 20:00, with Jeremy's 19:58-20:00 spell rules): HP
against the 1e average for class, level and CON; the front holders' ACs and every base THAC0 (0x2D) against the
level's; movement (0x11C) with load and allowance (ledger.py); gear (spare body armour, a better weapon unreadied, bows
and arrows for the back fighters, arrows with a member who can't shoot, darts for a pure magic-user); spells (Stinking
Cloud the first level-2 spell unless a scroll of it is at hand to SCRIBE, Knock not before it, Sleep or Stinking Cloud
memorized, Hold Person only where the room has persons, every slot memorized, magic-user scrolls to SCRIBE);
consumables (at a door, each wants a plan line: `uses <carrier>`, or a `trade` to a `uses` member). Each line ok /
FLAG / note; exit 1 on any flag. **The test, Guide 15's sheet** (`p61k1_pre20`, `--front=VOSS,GRUM --room="troll
ogre" --door --plan=plans/p63_09c_trolls.plan`): 19 flags, every cause the sheet lists: (1) MAREN, OSRIC, the CURATE
at movement 6 (load and coins; the spare Chain Mail +1); (2) GRUM front with 8 HP, under the average (and SYLVAR,
MAREN, TAVIN under theirs); (4) Hold Person memorized by MAREN x4, OSRIC x2, the CURATE x1 in a room of non-persons; (5)
arrows with MAREN, OSRIC, TAVIN (no fighter class), SYLVAR's bow unreadied, TAVIN without darts; and the two clerical
scrolls with no plan line. The creation grade (`p64_party_a`): 12 flags: HP BROK, ISOLDE, MIRA (MODIFY: written off,
to the Lead); AC, gear, spells (no armour, bows, darts or memorized spells yet: New Phlan's shops and the first camp).

**The route, tier 0 and tier 1's start** (every run `OP_MANUAL=1 OP_FIGHTDEATH=1 OP_STUCK_KEYS=1500`, the general
rules, `tactics on`; lab `p64/reload.txt` lists every try, `p64/grade.log` every grade and write-off):

| stretch | plan | runs | result |
|---|---|---|---|
| 1 New Phlan | `p64_01_newphlan.plan` | p64a1, a2 | a1: scale mail (400) put BROK and ELANDOR at movement 6, and 3 gold left: the inn refused, nobody memorized (both by the grade); a2 (chain for ELANDOR, leather for BROK, 45 gold kept): `shopped`, the grade's only flags the three MODIFY HP |
| 0-1 the hire, the Slums at level 1 | `p64_02_slums.plan` | p64b1-b6, d1-d6 | the hire at 3:11 7,1 is rolled: **a THEURGIST (magic-user 4, 13 HP, Sleep x2, Stinking Cloud, Knock)**, not Player 57's CURATE; NPCs fight on the game's own AI. b1 stopped at LOCKED. BASH PICK KNOCK EXIT (answered BASH); **b2-b6, 5 losses: the plan's `heal` left the spent Sleeps unmemorized** (the grade at `p64b3/e08`: ELANDOR and MIRA with neither Sleep nor Stinking Cloud), now `prepare` at every door; **d1-d6, 6 losses in a row** to the Slums' wandering bands at level 1 (12 goblins at 4,1, 4,2 and 14,5 three times; 11 kobolds at 11,2; 6 orcs at 14,7) in contact from the first round; d3 reached `e01`, `e03` (2:20 11,0); d6 won 8 band fights after `e03` and lost the ninth with no checkpoint on the walk to 11,9. **Stopped by the rule (5 losses in a row): to the Lead.** |

**The measure (Player 64, 20:16-21:03, ~47 minutes of play):** 14 tries, 11 losses (wipes), 3 stops (a1 the inn, b1
the door question; a2 reached its goal), 0 deaths in wins (OP_FIGHTDEATH reloads any), HP lost per fight not tallied.
XP at `p64d3_e03`: CORVIN 668, BERIC 668, ELANDOR 304, MIRA 191, ISOLDE 92, BROK 87 (no member near level 2).
Unspent: a clerical scroll (2 Cure Light Wounds, found). The party's last save: `p2start/p64d3_e03` (2:20 11,0).

## Player 63 (2026-11-28): the trolls with the guide's whole plan; four tool faults fixed; still stuck (11 losses)

The Lead's 18:23 answer (a). Lab `p63/` (`reload.txt` lists every try), saves `p2start/p62b1_pre20` (the start);
every run `OP_MANUAL=1 OP_FIGHTDEATH=1 OP_STUCK_KEYS=1500`, the general rules, `tactics on`.

| stretch | plan | runs | result |
|---|---|---|---|
| 9c the trolls | `p63_09c_trolls.plan` (from `p62b1_pre20`, after `pre20`) | p63a1-a5 | 5 losses |
| (the cloud-list check) | the same | p63c1, c2 | c1 lost before a troll fell; c2 stopped at VOSS's items page (fault 4) |
| 9c after the fixes | the same | p63d1-d5 | **5 losses**: stuck-fights.md section 6 |
| 10a the Temple of Bane (option (b)) | `p63_10a_bane.plan` (from `p62b1_pre20`; Player 21's route and two trips) | p63e1 | **done in one try** (16 min): 13 fights, 0 deaths, `bane_e` at the inn; only +147 XP a member (the orcs are cheap), arrows only |
| 10b 1:24's hidden treasure | `p63_10b_bane_search.plan` (from `bane_e`; Player 41's `search on`, `revisit 5`) | p63f1-f6, g1-g2, h1 | f1-f6 stopped at the jewellery question (an answer added); g2: **the jewellery at 14,5 taken** (0x4A2E 48 -> 56), `bs_home`; the trap door (event 5, 10,9): 4 + 12 find rolls, never found; h1 stopped by the Lead's 19:50 note |

**Stopped 19:53 by the Lead's 19:50 note** (Jeremy: party A is remade from creation, CON 15 by MODIFY): the old party ends at `p63g2/bs_home` (3:0 the inn).

**The measure, the trolls (Player 63, 18:27-19:20, ~45 minutes of play):** 11 tries, 11 losses (wipes), 1 stop (c2), 0 wins,
0 reloads otherwise. Fights 1.6-5.4 minutes. Spent per try (reloaded): OSRIC's Bless, VOSS's Giant Strength, MAREN's
potions as hurt. Unspent: the Manual, 2 Clerical Scrolls, the Restoration scroll.

**Plan lines (general):** the potions by their item bytes (raw[61]: 0x03 Extra Healing, 0x52 Giant Strength, 0x55
Healing; the sheet and the game show "POTION" for each unidentified one), `trade` to the drinker, `uses <M> POTION r1
swap=SHIELD` (`hurt=<hp>` for a heal); `ready SYLVAR -SHIELD, -BROAD SWORD, +SHORT BOW, +20 ARROWS` for the back line;
`campcast OSRIC BLESS` on the square before the door; `focus TROLL` with the front in `advance` (a member next to a
troll stays and strikes it; OP_HOLDDOWN takes a fallen troll's square).

**Tools (general rules, tactics.py):** (1) a Stinking Cloud aims at the cell its target test checked, trying every cell
of a figure (the cursor must be on a figure to TARGET) with no member in the 2x2 (the aim, E, SE, S): before, the cursor
went to the cell nearest the caster and every troll-room cloud gassed VOSS and GRUM; (2) `live_clouds`: the clouds
standing now, read from the combat map at each menu (terrain 30 and 66, Talonius' C_TERR; a cloud lasts its caster's
level in rounds), not every cloud cast this fight; (3) no QUICK for a member holding a fallen figure's square, or for
anyone while a fallen focus figure lies on the field (he guards); (4) an items page without USE (a member in a cloud)
is EXITed and the `uses` line waits a round. The log adds "clouds (the map)" when they change, and for a hold-down walk
that can't step, why each step was refused.

## Player 62 (2026-11-28): the memorize and Sleep faults fixed; the trolls still stuck (5 more losses)

The Lead's 18:00 answer (a). Lab `p62/` (`reload.txt` lists every try), saves `p2start/p62*`; every run `OP_MANUAL=1
OP_FIGHTDEATH=1 OP_STUCK_KEYS=1500`, the general rules, `tactics on`.

| stretch | plan | runs | result |
|---|---|---|---|
| probe | `p62_09c_trolls.plan` | p62probe1 (stopped at round 1) | the foes' +0x73: ogres 5, trolls 7 |
| 9c the trolls | `p62_09c_trolls.plan` (from `p61k1_pre20`: `prepare` at 6,11, then the fight) | p62b1-b5 | **5 losses in a row**: stuck-fights.md section 6 |

**The measure (Player 62, 18:06-18:19, ~13 minutes of play):** 5 tries, 5 losses (wipes), 0 reloads otherwise, 0 wins.
Unspent: everything Player 61 listed (the Manual, 2 Potions of Extra Healing, Giant Strength, Healing, 2 Clerical
Scrolls, the Restoration scroll).

**Tools (general rules):** plans.py `surplus`: with a plan's `picks` line, a spell held beyond the picks in a full
level is cast in camp to free its slot (a combat-only one LOST at the original's question), then the pick memorized
(`prepare` / `heal` / `innheal`); the CAST list's "in memory" names are a set (TAVIN held 3 Sleeps all along).
tactics.py: `_sleepable` follows SleepHandler's price (level 4 or less, or a level-5 monster, race +0x2E 0); a level-5
figure is aimed at even near an earlier Sleep (one Sleep's pool takes one); the state log adds a "foe levels (+0x73)"
line (level, race, bytes +0x72-0x75) when it changes.

## Player 61 (2026-11-28): Sokal Keep finished; TAVIN MU4 (Stinking Cloud); the trolls stuck (5 losses)

The Lead's 16:10 answer (a). Lab `p61/` (`reload.txt` lists every try), saves `p2start/p61*`; every run `OP_MANUAL=1
OP_FIGHTDEATH=1 OP_STUCK_KEYS=1500`, the general rules, `tactics on`.

| stretch | plan | runs | result |
|---|---|---|---|
| 9a Sokal Keep | `p61_09a_sokal.plan` | p61a1-a2, b1, c1, d1, e1, f1, g1-g6, h1, i1 | **the keep's undead band (6 skeletons + 6 zombies) meets most walks there since the army**: a1, a2 wiped leaving at 57 HP; the potions first (c1); the inn by boat (`inn1`); **Ferran Martinez** at 7,10 (PARLAY, NICE, LUX, TELL: 4A26=255; 7,6 ran nothing); the inn again (`inn2`; the harbor master's SOKAL passage); **the huge scorpions** (event 8, 2,11: 2, won; 2,8 ran nothing); `sokal` (3:0 the inn). The other stops were the plan's walks |
| 9b TAVIN's XP | `p61_09b_laps.plan` | p61j1, j2 | 3 laps of the keep by boat (7,10, 2,11, 7,15; `norest`), the inn after each (+214, +290, +275 for TAVIN); j1 a death (MAREN): reloaded; **TAVIN MU4** at 10,070, STINKING CLOUD learnt; `mu4` |
| 9c the trolls | `p61_09c_trolls.plan` | p61k1-k2, l1, m1, n1 | **5 losses in a row**: stuck-fights.md section 6 |

**The measure (Player 61, 16:13-17:55, ~100 minutes):** Sokal: 2 losses (a1, a2), 0 deaths in wins; the laps: 1
reload (a death); the trolls: 5 losses. HP lost in wins: healed at the inn each time. Spent: 1 Potion of Extra
Healing (MAREN's). Unspent: the Manual (unread), 2 Potions of Extra Healing (VOSS's now readied, GRUM's), Giant
Strength, Healing (MAREN), 2 Clerical Scrolls (VOSS's Cure Light Wounds now OSRIC's; SYLVAR's), the Restoration scroll.
XP at `mu4`: VOSS 10791, GRUM 3984, MAREN 8514, OSRIC 10247, SYLVAR 4611, TAVIN 10070.

**Learnt (tools):** a potion or scroll is USEd only when readied, in a free hand: `ready <M> -SHIELD, +POTION`, `use`,
`ready <M> +SHIELD` (b1 drank nothing); `use`'s SPELL ON WHOM for MAREN's potion went three rows down (her potion
seems to have gone to VOSS: 2 -> 10 HP) and OSRIC's scroll on GRUM did nothing seen: check both before trusting
them. **A bare `walk` avoids every event's squares** (`no route`): name the events to avoid instead. The second boat
to Sokal asks the harbor master (`WHAT PASSAGE CAN I SELL YOU|SOKAL`). **tactics.py (general):** Sleep's member test is
the aimed cell's 3x3 (Talonius' TargetArea), and `_sleepable` uses the record's highest level (+0x73) when it has
one; neither has yet made a Sleep land on the ogres (section 6).

## Player 60 (2026-11-28): Cadorna's Textile House; Podol's DISGUISE; Sokal Keep's army won (the stop to report)

The Lead's 14:10 answer: Cadorna's Textile House next (tier 3, Jeremy's order after the basilisk). Lab `p60/`
(`reload.txt` lists every try), saves `p2start/p60*`; every run `OP_MANUAL=1 OP_FIGHTDEATH=1 OP_STUCK_KEYS=1500`, the
general rules, `tactics on`.

| stretch | plan | runs | result |
|---|---|---|---|
| 8a trip 1 | `p60_08a_textile.plan` (Player 59's draft) | p60a1-a4 | 4:2's wight-and-ghouls band: a drain (a1), deaths (a2, a3): 3 reloads; a4 to `t1` (4,10) |
| 8b trips 2-5 | `p60_08b_textile.plan` (Player 19's route) | p60c1, d1-d3 | the Brass Mirrors sold (5 gp each); a drain (d1), a death (d2): 2 reloads; d3 through trips 2-5 to `textile` (2,15; the box TAKEN unopened; GRUM 0 HP in the last fight) |
| 8c home | `p60_08c_home.plan` | p60e1 | VOSS's spare Long Sword +1 sold (1250 gp), the gems; City Hall twice; **VOSS F4, MAREN C4** (money pooled first); `home` |
| 8d Podol | `p60_08d_podol.plan` | p60f1, g1 | **DISGUISE, the auction (STAND, MAKE, FOLLOW)**; events 10 and 4 left (behind KNOCK-only doors; LEAVEs anyway); `phome` |
| 8e the army | `p60_08e_army.plan` | p60h1, i1 | SYLVAR F3, GRUM F2 (money pooled); the south door (Bless, `advance none`); h1 won the army, then `heal`'s rest drew the skeletons twice: wiped; **i1 won the army at once** (no death, no drain); `army` (4:21 8,5) |

**The measure (Player 60, 14:13-16:05, ~112 minutes of play):** Cadorna's: 6 tries to the end (5 reloads: 2 drains,
3 deaths; all 4:2's wandering wight band), 0 deaths in wins; Podol: 0 losses; the army: 2 tries (1 wipe, after the
win, by the rest), 0 deaths in wins, HP left 95 of 130. Unspent: the Manual of Bodily Health (unread), 3 Potions of
Extra Healing, Potions of Giant Strength and Healing, 2 Clerical Scrolls (VOSS, SYLVAR), SYLVAR's Restoration scroll;
none spent. XP at `army`: VOSS 9664, GRUM 3554, MAREN 7580, OSRIC 9120, SYLVAR 4196, **TAVIN 8943** (MU4 at 10,001).

**Learnt:** **training is paid from the trainee's own purse** (1000 gp; README Player 58's note): after trip 2's gems
sale SHAREd the money, p60d3's twelve hall visits trained nobody (TRAIN does nothing, no message); `coins` first, then
the hall. A `seq:` answer fires once a run: one per hall visit (`train1`-`train16` in 8b). **The clerk's auction
commission (0x4AB0) came at the town round after Cadorna's trip 1**: 0 in `p60c1/t2sold`, 1 in `p60d1/t2inn` and
`p60d3/t4inn` (with 0x4ABB 254 -> 255, 0x4AC1 1 -> 2); after the army 0x4AB0 is 254. The tool took no item in 4:2
(coins only; as Players 18-19's runs). Don't rest in Sokal Keep after the army (poolrad.md Inbox).

## Player 59 (2026-11-28): tier 2's basilisk; the city's bands used up (tier 2 has no XP left before Stinking Cloud)

The Lead's 13:08 answer (a): the basilisk first, then bands and the rest of tier 2 for XP, the trolls at TAVIN MU4 with
Stinking Cloud. Lab `p59/` (`reload.txt` lists every try), saves `p2start/p59*`; every run `OP_MANUAL=1 OP_FIGHTDEATH=1
OP_STUCK_KEYS=1500`, the general rules, `tactics on`.

| stretch | plan | runs | result |
|---|---|---|---|
| 7a the basilisk | `p59_07a_basilisk.plan` | p59a1-a4 | the spares sold (GRUM's Chain Mail +1, SYLVAR's Long Sword +1 and Long Sword, OSRIC's Mace: 2761 gp); a Brass Mirror each at 15,8 (VOSS refused: his pack); in the Library every shield (TAVIN's staff) swapped for the mirror, the CURATE's in his free hand; **event 5 (5,4 from 5,5 N): COMBAT, won, 0 HP lost**; Potion of Giant Strength, Potion of Healing, Cloak of Displacement (to GRUM), the Restoration scroll; shields back; `basil2` |
| 7b the well's top | `p59_07b_bands.plan` | p59b1 | 40 rest loops: **no band** (at full HP `heal` doesn't rest); `townB` |
| 7c-7e camp days | `p59_07c_slumscamp.plan`, `p59_07d_slumsloop.plan`, `p59_07e_libcamp.plan` | p59c1, d2, e1 | the Slums' 15,4: 2 bands in the first 4 days (TAVIN +157 XP; GRUM and MAREN near 0 HP once), then **none in 36 more** (8 in place, 16 over 8 re-entries, 4 at the well's top, 4 at the Library's entry); `townE` |

**Learnt:** a `sell gems` visit takes a `buy` line: give it an empty `buy` before a later shop's list (p59a1: the
mirrors' line was spent at the sale and the purchase "not on the shop's list"); plans.py's `_buy` now sets its own
state after such a visit (p59a2 crashed on `buy_pending`). **Rests pass the days** (the save's byte 405, the day count,
+14 over 14 camp days) and the reconstruction's CampRest (v1.3 gametime.pas) rolls an interruption only while the area's
safe-rest value is set: the city's areas (the Slums, the well's top, the Library) seem to have none left for this party.
Podol's DISGUISE needs the clerk's auction commission (0x4AB0 = 1; ours 0 after Player 58's clerk visit; Player 18's
`p18a1_s9t` had 1 with Sokal Keep cleared): asked main. `trace.py` in the lab: Combat Chat 62's read order (the seed's
address first, then the count and the seed together).

## Player 58 (2026-11-28): party A on Jeremy's tiered route: Kuto's Well, tier 1, Podol Plaza

The Lead's 09:35 answer (leave Sokal Keep's army, train, Kuto's Well), then Jeremy's tiered route (approved 10:09,
poolrad.md's Inbox: the army waits for tier 3, after Cadorna's). Lab `p58/` (`reload.txt` lists every try), saves
`p2start/p58*`; every run `OP_MANUAL=1 OP_FIGHTDEATH=1 OP_STUCK_KEYS=1500`, the general rules, `tactics on`.

| stretch | plan | runs | result |
|---|---|---|---|
| 4a the boat back, the town, the well, the rug | `p58_04a_kuto.plan` | p58a1-a8 | `rug`: the loadout review (VOSS's Shield +1; MAREN's Chain Mail +1; spares sold, 2063 gp), the well's events, FORCE IT, LOOK at 7,14: Banded Mail +1, Bracers AC 4, Quarter Staff +1. **2 losses** (p58a5, a6: a rest in the well interrupted, the camp again, wiped); won after the 8:29 `inntrip` (an interrupted rest walks to the inn) |
| 4b the rug's gear, the catacombs, Norris | `p58_04b_kuto.plan` | p58b5-b8 | the Bracers to SYLVAR (no scale mail), Banded +1 to GRUM, Staff +1 to TAVIN; **Norris 2 losses, won at the 3rd** (p58b7: VOSS, OSRIC, the CURATE advancing; 4 knocked out, none dead); `kuto` |
| 5a training | `p58_05a_train.plan` | p58c1 | VOSS F3, SYLVAR F2; MAREN and GRUM refused: at 0 HP after a street fight ("WE ONLY TRAIN CONSCIOUS PEOPLE") |
| 5b, 5f the Library's jar and book | `p58_05b_library.plan`, `p58_05f_library2.plan` | p58d3-d30, p58h1-h9 | MAREN C3, GRUM T2 first; both locked doors (8,1 S, 9,14 N) refused PICK and BASH 12 tries running; **with KNOCK** (TAVIN's MU3 spell): the jar (3 Potions of Extra Healing) and the study's Manual of Bodily Health (through the mad man's 11,12) |
| 5c the Slums' event 19 | `p58_05c_slums19.plan` | p58e1-e7 | **1 loss** (p58e1: walking on hurt with cures only, wiped at 8:29 11,14); `town8` |
| 5d, 5e, 5g, 5h bands, levels, money | `p58_05d/05e/05g/05h_*.plan` | p58f1-f3, g1, i1, j1-j3 | the cleared Slums and the well's top drew bands only in rests (none on walks or in `campday`); 15 fights at the well gave TAVIN MU3 (KNOCK); the spares sold (GRUM's Short Bow +1) |
| 6a, 6b Podol Plaza | `p58_06a_podol.plan`, `p58_06b_podol.plan` | p58k1-k3, l1-l3 | SYLVAR MU2, City Hall's clerk; the arena's duel by VOSS (Long Sword +1, Chain Mail); the temple (1,15) behind locked doors by KNOCK; **no DISGUISE prompt and no auction met** on Player 18's route; `podol` |

**Tool (general rules, tactics.py):** Sleep aims within the spell's reach (START.EXE: 7 at MU1, 11 at MU2; at most
10, Jeremy's army line), not 6; the sleepers already down neither count in a bunch nor are aimed at; no Sleep within 2
of one laid this fight (p57i8 stacked two). The last two foes standing are walked to at any distance along a route
round the walls (`_route`), not the greedy steps (p58a4: a zombie behind walls, every member on QUICK, 13 minutes).

**Learnt (plans):** `answerfrom` for an answer that must not fire earlier (KNOCK spent at a Slums door on the way in
p58h1); a `--after` must name a checkpoint in the plan (p58b1-b4); two reload loops on one DOSBox collide (p58e3-e6:
stop a loop by its own pgid, `p58/loop.pgid`); New Phlan's shops and halls are shut from hour 14 (`innwait`); sale
money comes in platinum (`coins ... PLATINUM`); an NPC's items can't be sold; `sell gems share` spreads the money evenly
(no trainee can pay after it: pool to the trainee with `coins`).

## Player 57 (2026-11-28): party A created in the original by keys (`create.py`); the clean run from the start

Jeremy's Q42 (2026-11-27 21:38): the Player starts over in the original with party A and beats Pool cleanly; the old
chain's 70 recordings stay the Stage 1 match.

**`create.py <run> <party file> [--seed=<hex>] [--begin]`** (new): a fresh DOSBox, the title, then per member the hall's
CREATE NEW CHARACTER (the hall's menu is hot keys: each item's white first letter), the race, sex, class and alignment
lit by name (End = next, as the original's lists), **KEEP THIS CHARACTER? NO until the line's need holds** (the sheet's
scores; exceptional Strength reads `STR 18(87)` on that sheet), YES, the name, the portrait's KEEP, the icon page's
EXIT, IS THIS ICON OK? YES; then ADD CHARACTER TO PARTY for each in order. Every key and every try's rolls go to
`logs/<run>.log` with the seed. The party file: `plans/p57_party_a.txt` (one member a line: name, race, sex, class,
alignments in preference, need). No memory written; the seed is set once at the title, as every run's. Ours' replay
tools don't take the creation (main's checks 344-366 cover creation against the original).

**Party A** (run p57c1, seed 57000001 at the title, 35 rolls in all; the Lead's rule: reroll only for the class's
prime need, every other score as rolled; good alignments; the fighter lawful good for the knight's sword):

| member | race, class, alignment | rolls | scores (sheet) | HP | gold |
|---|---|---|---|---|---|
| VOSS | human male fighter, LG | 21 (STR 18/xx) | STR 18/79 INT 18 WIS 14 DEX 17 CON 14 CHA 17 | 8 | 140 |
| GRUM | dwarf male fighter/thief, NG | 1 | STR 18/69 INT 14 WIS 16 DEX 13 CON 14 CHA 16 | 6 | 105 |
| MAREN | human female cleric, LG | 4 (WIS 16+) | STR 15 INT 14 WIS 16 DEX 13 CON 14 CHA 13 | 5 | 130 |
| OSRIC | human male cleric, NG | 4 (WIS 16+) | STR 15 INT 16 WIS 17 DEX 17 CON 16 CHA 14 | 7 | 80 |
| SYLVAR | elf male fighter/magic-user, CG | 1 | STR 18/15 INT 15 WIS 13 DEX 14 CON 13 CHA 17 | 6 | 75 |
| TAVIN | human female magic-user, NG | 4 (INT 16+) | STR 17 INT 16 WIS 12 DEX 12 CON 17 CHA 14 | 4 | 70 |

Then BEGIN ADVENTURING, Rolf's tour (Enter through its texts) to 3:0 0,4 W 00:00, ENCAMP, SAVE H: the start save
**`p2start/p57_party_a`** (no items yet). Both magic-users know Sleep (book 11 18 19 21), one level-1 spell each; the
clerics three level-1 spells each.

**The run (from `p2start/p57_party_a`; the reload rule `OP_RELOAD=1`, `OP_FIGHTDEATH=1`, `OP_MANUAL=1`,
`OP_STUCK_KEYS=1500`; the general rules, `tactics on`; lab `p57/reload.txt` lists every try):**

| stretch | plan | runs | result |
|---|---|---|---|
| 1 New Phlan | `p57_01_newphlan.plan` | p57a1 | `shopped`, 1 try: the line in banded/chain/scale and shields, two short bows, darts; the clerk; the inn |
| 2a the Slums at level 1 | `p57_02_slums.plan` | p57b1-b10 | `slums` (every event but 9, 12, 14, 16, 19): 4 losses (a wipe at 8,2 on a camp's interruptions; event 14's 32 orcs twice; the southern streets at 6,11 on the way to 19) |
| 3a Sokal Keep at level 1 | `p57_03_sokal.plan` | p57d1-d4 | 2 losses at the keep's gate patrols (6 skeletons + 6 zombies, 90 HP against the party's 33): levels first |
| 2b-2c the Slums' set fights | `p57_02b/02c_slums.plan` | p57e1-e3, p57f1-f6 | event 12 won; event 9 lost twice, then won at once with the hired CURATE (3:11 7,1: DO YOU DUEL NO, PARTNER YES, "A FINE WARRIOR WHO WILL JOIN YOU FOR 1 SHARE" YES, CONSIDER SOMEONE ELSE NO: a cleric 4, 26 HP; the cluebook's hired NPC); event 14 lost once, won (`slums2b`) |
| 3b-3c town, training, Sokal | `p57_03b/03c_sokal.plan` | p57g1-g2, p57h1-h17 | the gems sold for 6987 gp: VOSS F2, MAREN C2, OSRIC C2, TAVIN MU2; Sokal's events but 5, 8 (the huge scorpions: VOSS stung dead twice), 9, 11, 12 (`s5b`); 1 wipe |
| 3d-3e the army | `p57_03d_army.plan`, `p57_03e_army_south.plan` | p57i1-i10, p57j1- | OSRIC C3 (Hold Person); **the army (event 9) 5 of 5 lost from the north door (7,2 -> 7,4), then lost from the south door (9,5, Bless, step W into 8,5)**: stuck by the rule (stuck-fights.md section 1, "Party A") |

Tool fixes on the way (all general): `--after` re-applies the plan's setting lines before the checkpoint (p57b2 had
fought on QUICK); an inn trip per area (`inntrip` blocks keyed by their `area`); the hall's member list read to row 11
(an NPC in slot 7); no MOVE step off the field (the original asks FLEE); **TURN only on dangerous undead** (the board's
standing rule: p57i5's TURN sent Sokal's skeletons and zombies running for 30 rounds).

## Player 50 (2026-11-23): Guide 13's (4), main's breath spread in the original: worse (the guards 2 of 5, the game 0 of 5)

**Main chat 104's spread** (DORN, ARN, CEDRIC, LIRA, ELWEN, BRAM, GENHEERIS; ALTER ORDER `keys order
e,a,o,@DORN,s,home,home,home,home,home,p,@BRAM,s,end,end,end,p,@LIRA,s,home,p,e,e,e` in lab `p50/rules48.plan`), else
Player 49's measure: **the guards 2 of 5, the game 0 of 5** (Player 49's order: 5 of 5 and 4 of 5). No camp lies between
the guards and him, so the order also sets the guards' start, and the spread puts DORN, CEDRIC and LIRA in their front
row. His fight forms from the order as main found. Details: stuck-fights.md section 5, "Guide 13's (4)".
**tactics.py** logs `TACTICS party HP: <name> <hp> @x,y, ...` whenever a member's HP or square changes (the original's
combat text isn't in the logs); lab `p50/breath.py <log>...` prints the guards' last line, his fight's start slots and
each change (a 40 or 80 fall marked as the breath).

Lab: `p50/` (measure.txt, breath.py, rules48.plan with the spread); runs p50t1-t5.

## Player 56 (2026-11-24): the 4:2 ghoul fixture for Combat (P115); Jeremy's troll-room plan, 0 of 2 at our closest save

**Where 4:2's ghouls come from** (ECL 4_2, lab `data/c109/dis/4_2.txt`): a step onto a plain square (event 0) draws
1 in 30 (0x9A08; 1 in 5 when [6DCA] is 1); then RANDOM 10 + [4AE4] picks the band (0x9A85): over 17 hobgoblins, 13-17
the skeletal force, **8-12 "SOME GHOULS DECIDE TO ADD YOU TO THEIR MENU." (0x9B91): 1 wight (20) + 5 ghouls (72), COMBAT
at once** (no COMBAT WAIT FLEE menu), 4-7 scorpions, 0-3 frogs. An interrupted rest draws the same table (0x9A2A).
These are Jeremy's "1 wight, 5 ghoul" fights (P114).

**The fixture:** `p56/ghoul42.plan` from `p2start/p41b3_s41back` (3:0 4,12, the inn; the Plan 2 chain's level-6 party,
all full) by grish.plan's way into 4:2, then pacing 9,5 <-> 9,8 with a checkpoint before every step (each save faces its
step), `tactics on`. Run p56a1 (seed 56020001): scorpions at 9,6, then the ghouls on the 42nd paced step. The save
**`.lab/player/saves/p56a1/g042`** (also `p2start/p56a1_g042`, slot H's files): **4:2 9,6 facing N, seed aeba0d61**;
one step N (`up`) onto 9,5 gives the text, seed c58ffa7f, and the fight: **WIGHT 23 HP at 27,12; GHOULS 10 HP each at
26,12, 28,12, 26,11, 25,11, 27,11**; the party at ARN 27,13, BRAM 28,13, CEDRIC 26,13, ELWEN 28,14, LIRA 29,14, DORN
27,14 (the band starts in contact with the front row and closes at once); ELWEN's menu first (round 1, seed 59d003d8).
Party at the save: ARN F6 57/65, BRAM F6 53/60, CEDRIC C6 42/42, ELWEN C5/F5/MU4 41/41, LIRA F5/MU5 43/43, DORN F5/T6
43/46; **ELWEN memorized: 2 STINKING CLOUD** (3 Bless, 3 Sleep, 5 Hold Person, 1 Prayer), LIRA 2 STINKING CLOUD (2
Sleep, Read Magic), CEDRIC 2 Bless, 4 Hold Person, 3 Prayer, 1 more. Checked: `p56/ghoulv.plan` (p56v1) from that save
and seed: the same seed after the step, the same six figures on the same squares. In p56a1 and p56v1 our tactics TURNed
in round 1 (ELWEN, then CEDRIC): four destroyed or gone, two ghouls turned and fled; Combat casts by hand instead.
Memorized spell ids read from the save (0x17..0x2B): 1 Bless, 21 Sleep, 23 Hold Person, 34 Stinking Cloud, 42 Prayer.

**The coach's 23:10 (2): Jeremy's troll-room win as a plan, 0 of 2** (the Lead's two tries). Jeremy's win (2:20 0,14,
2 ogres and 4 trolls; F3/F3/C4/C4/MU3/MU3): Stinking Cloud on the contact troll (slain helpless round 2), two Sleeps on
the ogres, every fallen troll's square taken. **The closest save we have is `p2start/p16e2_s7pre20`** (2:20 6,11, the
route's only save before the room, Player 16's chain): ARN F3 37, BRAM F3 34, CEDRIC C3 25, ELWEN C1/F1/MU1 9, LIRA
F1/MU1 9, DORN F1/T2 15 = 129 HP; memorized: ELWEN and LIRA one Sleep each, CEDRIC 2 Bless 2 CLW, ELWEN Bless 2 CLW.
**No Stinking Cloud** (no magic-user above level 1), so the plan's first and decisive part couldn't be tried.
`p56/troll56.plan` = `p40/troll.plan` (`focus TROLL`, `advance ARN,BRAM`, OP_HOLDDOWN) with `keyturns on r1 contact`,
OP_MANUAL=1; round 1's orders: ELWEN Sleep at ogre 26,11, LIRA Sleep at ogre 25,11, ARN and BRAM attack the contact
troll at 27,11, CEDRIC Bless. **p56t1** (seed 56070001): both Sleeps took (both ogres helpless, slain rounds 2-3), the
contact troll fell and ARN stood on its square (it didn't rise), then the three back trolls (36 HP each) destroyed the
party (176 s). **p56t2** (56070002): one ogre slept, the other fought to its death; the contact troll fell in round 2
(ARN on its square), a second troll later; the last two destroyed the party. **Limits:** two tries, one save, a party
about 2 levels and two Stinking Clouds short of Jeremy's (his MUs at 3); it shows only that Sleep-on-the-ogres and the
hold-down work as he described, and that without the cloud a level 1-3 party still loses to the back trolls. A
fair test of the whole plan needs a save at the room with MU3s (none of our saves at the room
has one), so it stays a plan for parties that arrive as Jeremy's did.

## Player 55 (2026-11-23/24): the full recheck, 70 of 70 on f12ed9f (28 of 70 again on 30db957, all identical); baseline.txt to 70

**All 70 replayed** on origin/main **f12ed9f** (2026-11-23 21:42; the day's text timing, type-ahead, experience share
and attacker's facing in), `match.py run -j 2`, 21:43-03:29 (beside main's and Combat's diffcheck runs): **70 of 70
identical** (0 game, 0 replay tool, 0 known shortcut). Lab: `p55/match_all.out`, `p55/score_f12ed9f.md`, the kept
outputs `p55/match_f12ed9f_outputs/`.
**match/baseline.txt** (the release gate's list, `tools/build/match_gate.sh`) rewritten to the 70 (was 68 from
2026-11-21: p17a6 and p45i5 added). Written from the f12ed9f score, not by `match.py baseline`: that reads ours' logs
from LAB/logs, which the second run below was already rewriting.
**Keys the recordings give at a fight's YES / NO question** (Combat Chat 56's 5cbfda2: only Y and N): always a letter
(y, n, and stray c / d / p / f the original ignored), never Enter or Esc; segment.py adds no Enter of its own.
**The lab's keys.py** (main chat 123: X keysym names are case-sensitive, so a name missing from the table was sent
lowercased and gave no key): the 70 recordings' keys to the original are all in the table (pgdn 21 times, pgup once,
no esc, F-key, Delete or Insert), so the original got every key; none needs a look.
**Second run on 30db957** (main and Combat landed many input changes after f12ed9f: the fight's Y / N, the shared
menu highlight, digits and Home / End at menus, Space at a one-word menu, keys during row 24's notes), all 70 from a
detached checkout `p55/wt` so this worktree's pushes can't change files under it, 03:31-05:29: **28 of 70 replayed,
all 28 identical** (p13a1 through p19a3 in recordings.txt's order; statediff the 4AFA-4AFF counters only); stopped
there by the Lead's time cap (pid killed, no jobs left). The other 42 stand at f12ed9f (all identical); p19a10 and
p19b1 were mid-replay, so LAB/match and LAB/logs hold no output for them (`match.py score` says "not yet"; their
f12ed9f outputs are in `p55/match_f12ed9f_outputs/`). Lab: `p55/match_all2.out`, `p55/score_30db957_partial.md`.
The release gate (`match_gate.sh <commit>`) replays all 70 on the release commit anyway.
**The lab's keys.py** got main's keysym fix (only `keycode()`; main's file drops `_solve_once` and defaults to
another display, so not copied whole); the old one is `p55/keys_before_p55.py`.

## Player 54 (2026-11-23): the ghoul fixture for Combat (P115)

**Combat's ghoul checkpoint** (the Lead's item, Jeremy's cloud-on-ghouls report P115): p32a4's band at 4:10 8,8 is
four wights, 16 zombies and **two ghouls** (figures 27 and 28, at 21,7 and 23,7 at the fight's start). `p54/ghoul.plan`
is `p32/seg26b.plan` as p32a4 ran it (the gear lines came after p32a4), cut before the band: trip 7's walk to 9,5 as
p32a4's legs (`walk 2,4`, `2,13`, `6,13`, `6,9`, `8,9`, all `avoid 5,28`), `keys faceN left`, `checkpoint s26ghoul`,
`step N`. A rerun from p32a4's own start (`p32a1_s26g5`, seed 32010004) parted at the trip-6 fight (key 147: tactics.py
has changed since Player 32), so p54a2 runs from **p32a4's own save `p2start/p32a4_s26g6` with the seed it had there,
77d16d91**: every key, place and seed after it is p32a4's #433-#574 (the one extra key is the save's QUIT TO DOS NO),
and the step N gives p32a4's seed 663a9927 and fight seed cd51c166, the same 22 figures. The save
`.lab/player/saves/p54a2/s26ghoul` (also `p2start/p54a2_s26ghoul`, slot H's files): **4:10 8,9 facing N, seed
788697a8** (the whole 4:10 walk draws nothing), all six up (257 HP), p32a4's gear (BRAM Flail +1 and shield; no
council sword: that came after p32a4). From it, one step N (`up`) with seed 788697a8 meets the band at 8,8.
Lab: `p54/keycmp.sh` (two runs' keys, places and seeds side by side).

## Player 53 (2026-11-23): p45i5 identical on Combat Chat 53's experience fix (Stage 1: 70 of 70); the stirge checkpoint

**p45i5** (segment 34, Tyranthraxus's finale) rerun on origin/main 6d42d32 (Combat Chat 53's c792aa4: a won fight's
experience goes to the members still in it): draws 6563 of 6563, **statediff 0 after known.txt's ignores** (the three
lines left are the 4AFA-4AFF counters, `ignore ^memory 4AF[A-F]`); its known.txt line dropped. `match.py score`:
**70 of 70 recordings identical** (0 game, 0 replay tool, 0 known shortcut). Lab: `p53/match_p45i5.out`, `p53/score.md`.

**The stirge checkpoint for Combat** (Combat Chat 53's request, the sated stirge): `p53/stirge.plan` is `p37/king5.plan`
cut at 7:26 (p37n1's audit, the trip, `walk 11,24`, `step E`, `step N`, `step E`, `checkpoint s37stirge`, `step N`),
run p53a1 from `p37k1_s37tombinn`, seed 37130001, `OP_MAGIC=0`: every key and seed as p37n1's to the save. The save
`.lab/player/saves/p53a1/s37stirge` (also `p2start/p53a1_s37stirge`, slot H's files): **7:26 13,23 facing E, seed
b871d583**, all six at full HP, ARN lit. From it, one step N (`up`) with seed b871d583 meets the band at 13,22, seed
f0122bdd: YOU SURPRISE A GROUP OF STIRGES, COMBAT WAIT FLEE PARLAY (p53a1 KEY #340, as p37n1's #335; p37n1 chose WAIT).

## Player 52 (2026-11-23): p17a6 identical on today's origin/main (Stage 1: 69 of 70)

p17a6 (segment 8, `p17a2_s8t` -> `s8shop`) rerun on origin/main 203f024 (main chat 103's and Combat Chat 45's shared
list top and Home / End wrap, checks 378-379, landed 2026-11-22): **statediff 0 differences**, so its known.txt line
("a coin of a kind apart ... waits on main and design") is dropped. `match.py score`: **69 of 70** (the one left:
p45i5 game, the experience after Tyranthraxus, with Combat). Lab: `p52/match_p17a6.out`, `p52/score.md`.

## Player 51 (2026-11-23): p45i5 replayed draw for draw (6563 of 6563); the parting is the experience (game)

Combat Chat 52's asks for **segment.py**, and three more found on the way (each rerun of p45i5 ~22 min):
- **`controlat=<draw>`** for each `CONTROL space` line with no OP_CONTROLAT and no trace line: the draw of the next
  logged seed (a KEY line's or a NOTE's), the RNG stepped from the run's `SEED set` (hex) by `seed_draws()`. The
  member whose turn it is takes it by hand with no draw, so that seed is the computer turn's opening (p45i5: 990 and
  6466; Combat's file had 980 and no second one).
- **`fightmenu` always** before a key at a member's fight menu (`OP_FIGHTMENU=0` turns it off), and the new
  **`fightaim`** before an AIM's first key after a screen that was neither an AIM nor a MANUAL's cursor screen (61 in
  p45i5, as Combat's keys file).
- **`fightend` before every CONTINUE BATTLE key** (draw 6467: the YES came 0.4 s after the last turn, logged as
  `fight N over`, not `ended`, so no fightend; it reached ours mid-turn and was lost).
- **Waits before a PRESS BUTTON key 5 s or more after the key before** (twice the gap; draw 6563: the closing text
  after Tyranthraxus took 28 s and ours' F2 came first).
- `match/replay.txt`: **p45i5 GBR_PLAYOUT=1** (draw 6534: Tyranthraxus bled to death in CONTINUE round 2; ours' QoL
  ended the battle on the next YES, the original played the round).

Result: **draws identical, 6563 of 6563**; statediff leaves only the experience (game, to Combat): ARN, BRAM, CEDRIC
+11074 in the original, +9229 in ours (5/6); ELWEN +3356 / +2796 (5/6); GENHEERIS 2018 more than the fighters in both;
LIRA +917 / +5112; DORN 0 in both. The positions block (13 figures) is the CONTINUE battles' new figures under new
indices in ours' trace, not a difference in play. Stage 1 stays **68 of 70** (2 game: p17a6, p45i5).
p19d1 rerun with the new keys (fightmenu, fightaim): still identical.
Lab: `p51/` (match_p45i5*.out: the four reruns; match_p19d1.out); `match/p45i5.cmpdraws.txt`.

## Player 49 (2026-11-23): Q34's finishing blows (the game 4 of 5); p45i5's parting is the replay tool (CONTROL space)

**Q34 (Jeremy 07:33: "casters never strike Tyranthraxus" is a guideline, not a rule):** tactics.py `BOSS_FINISH`
(`OP_BOSS_FINISH=20`, 0 off): a member with cleric or magic-user levels **and fighter levels** (record +0x98-0x9A,
now the figure's `fi`; ELWEN F5, LIRA F6) walks to him past the others and strikes by stepping in (a `focus` move)
once he is at 20 HP or less or is the last foe standing (he comes alone, so from his first round); CEDRIC and
GENHEERIS still step away and guard. `targets()` carries the Lead's note on Jeremy's two lessons (front or back line
first). **The measure** (lab `p49/measure.sh`, `measure.txt`; seeds 47010001-05 from `p45i1_s45ready`, plan
`p49/rules48.plan`; the plan path must be absolute, the 07:40 false start): **the guards 5 of 5, none dead; the game
4 of 5** (Player 48's rules alone: 2 of 5); deaths in wins 5 in 4; LIRA's blows landed in four tries, ELWEN's never.
Not tried in ours first (no lane tool runs tactics.py against ours). Details: stuck-fights.md section 5, "Q34's
finishing blows".

**Stage 1, p45i5 (parts at 991): the replay tool.** The original's run sent `MAGIC alt+m` and then `CONTROL space`
(game.py: the QUICK members handed back) in the guards' fight; segment.py carried the Alt-M as `magicat=` and
dropped the Space, so ours' ELWEN stayed QUICK. Labelled `replay tool` in match/known.txt; the only recording of the
70 with a CONTROL line. segment.py now has `control_draws()` (`OP_CONTROLAT=<draw>,...` or the trace's `CONTROL
between draws` lines) and emits `controlat=<draw>` at the magicat slot; nothing is emitted until one of those
exists, since ours has no such key yet (asked of Combat with the trace line; board). Score: 68 of 70 (p17a6 game,
p45i5 tool, NOT RUN).

Lab: `p49/` (measure.sh, measure.txt, rules48.plan, score.md); runs p49t1-t5.

## Player 48 (2026-11-23): the score without the shortcuts and with p45i5; the door review; the guards' orders as the general rules (OP_PLAN5 retired); the measure, rules alone

**Stage 1:** Jeremy (2026-11-22 08:37): p45i5, the win without shortcuts, meets the full-run item, so the two shortcut
recordings leave the score: `match.py score` lists recordings flagged `shortcut` (p27c2, p29f2) as dropped, never
counted. **p45i5 added as a recording** (segment 34, `p45i1_s45ready` -> `s45won`, seed 45070005), the finale won
in the original: **68 of 70 identical** (p17a6 waits on main / design; p45i5 differs). **p45i5 in ours parts at draw
991 of 6563** (the guards' fight, ours' fourth "who acts next" series done): ours runs ELWEN by the computer (pattern
d8, a walk 25,10 to 32,9) where the original's draw is another d100 at OVR:09969 (its overlay segment 2130 -> 21a3 at
that draw); ours' messages show ELWEN GUARDING in round 1 where the original's ELWEN cast Hold Person by MANUAL (KEY
#30-#45). The first recording with MANUAL aims (OP_MANUAL=1, cursor keys after `m`): the replay of those keys may be
the cause; to Combat (board). Files: lab `logs/p45i5.segment_begin-s45won.txt`, `match/p45i5.cmpdraws.txt`,
`p48/p45i5_run1.*` (the first replay). **segment.py fix:** two Alt-Ms in one battle were inserted at the same slot
and came out reversed (`magicat=6380,911`; ours queues them in draw order, so MAGIC stayed off till 6380); the
second replay with the order fixed parts at 991 all the same (and stopped before F2: NOT RUN).

**Guide 13's (1), the door review:** `review <file> door [ledger=<save dir>]` (plans.Review, door_check): the review
read again at the fight's door against the day's ledger (the run's last checkpoint, or the dir given): every
consumable in the ledger needs a line naming its carrier and the item as the ledger lists it ("x<N>" covers N
alike), every member up movement 9+, else a tool stop listing what's missing. `ledger.py` now prints the movement
itself (base 0x72; readied body armour over 150 coins 9 / 6, magic +3; the load over the allowance caps 9 / 6 / 3, the
signed word: party_member.gd's rule): **the ledger's "over 412: movement 12/9" was a band, not a disagreement**
(BRAM at `s45ready` moves 9; at `s44throne` BRAM, CEDRIC and DORN 3, ELWEN 6). The finale's door review:
lab `p48/reviews/finale_door.md`; plan `p48/rules48.plan` (finale45.plan + the door review after `s45ready`).

**Guide 13's (3), the guards' orders as the general rules (tactics.py; OP_PLAN5 retired):** while 3 or more standing
persons Sleep can't take are on the field, a member with cleric levels Holds Person first, a pure magic-user Stinking
Clouds first; Hold Person on the standing persons in contact with a member first (then mages, then the nearest; none
helpless, none picked in the last 10 member turns); clouds on the foes touching our members first, no two
overlapping, the helpless not counted; every member's blow on a helpless foe beside him first (Plan 5's fighters on
the standing retired); Plan 5's step back before a delayed spell dropped (the chat cast in contact). **Casters never
strike Tyranthraxus** (`BOSS`): a member with cleric or magic-user levels and nothing to cast steps to the free square
within 3 farthest from him, then GUARDs; never AIMs at him.

**The measure (rules alone, no key turns, `OP_FIGHTDEATH=1 OP_MANUAL=1 OP_STUCK_KEYS=1500`, seeds 47010001-05; lab
`p48/measure.sh`, `measure.txt`):** **the guards 5 of 5, none dead in any** (the chat 4 of 5); **the game 2 of 5**
(p48t3: ARN dead; p48t5: BRAM and CEDRIC dead), as the chat's 2 of 5; p48t1 and p48t4 lost to him at his 15 and 10
HP, p48t2 at 80 (no blow landed). Chat minutes: 0. Unspent in both wins: 23 of the door's 26 consumables (9 Restoration
scrolls, the cursed Necklace; the Necklace of Missiles (no aim), the wand, the healing potions, 8 other scrolls). Details: stuck-fights.md section 5, "The measure for Guide 13". (p48r1, p48s1: tool stops: the 300-key
stall guard; a try begun before the casters' rule.)

**The reload rule's Manual of Bodily Health exception** (Jeremy 2026-11-23 06:57; the coach's request 07:00):
`plans.manual_exception`: one death in a won fight is not a reload while the Manual is unread (`OP_MANUAL_READ=1`
or plan line `manualread` once it is) and 5,500 gp (gold + 5 x platinum) is in hand; a member with no fighter class
(record 0x98-0x9A: fighter, paladin, ranger; ELWEN and LIRA count as fighters) always, a fighter only with
`OP_RAISE_FIGHTER=1` (the plan says the replay would be long); a second death, or one after the Manual is read, is
a reload. The run notes the raise owed and goes on (the plan takes the party to the temple and the Manual).

Lab: `p48/` (measure.sh, measure.txt, rules48.plan, reviews/finale_door.md, spent.py, score.md, p45i5_run1.*);
runs p48t1-t5.

## Player 47 (2026-11-22): the Lead's key turns in the tool; the finale five times under them (Guide 12's measure)

**Stage 1:** 68 of 71, nothing new from main or Combat to re-score (p17a6 waits on main / design). Guide 12 (d), the
Restoration sale, still waits on main's drainer check (not on the board).

**The Lead's key turns** (2026-11-22: round 1, first contact, any round after a member falls, a held figure wakes or an
enemy caster begins; every round in a fight on the stuck-fights list): `keyturns on` takes `fall`, `wake`, `caster` (an
enemy's memorized spells fewer than at the last look), `every@<fight>` (every round of that fight number) and
`default` (= r1 contact fall wake caster). An event marks the next menu not yet asked; the field read's second line
says why ("key turn: a member fell (DORN); every round"). "Round 1" is now the first round with foes (the finale's
second fight has its CONTINUE rounds first: Tyranthraxus came at its round 6-8).

**The measure** (stuck-fights.md section 5, last entry): five tries from `p45i1_s45ready` with `p47/kt47.plan`
(`keyturns on default every@1`), seeds 47010001-05: the guards 4 of 5, each win with none dead; the game 2 of 5
(p47k1, p47k5; ELWEN died in both, ordered to strike him); p47k2 and p47k3 lost to his breath before our first menu;
p47k4 lost the guards (seven of ten Hold Person picks saved against). About 10 minutes of the chat a try.

Lab: `p47/` (kt47.plan, reload.txt); runs p47k1-k5 (field reads and orders in `logs/p47k*.field/`).

## Player 46 (2026-11-22): p45i5 filmed for Jeremy; Guide 12's step 2, the field read and the key turns (`keyturns`, field.py); the game won again under the chat's orders (p46k3)

**Stage 1:** 68 of 71, nothing new from main or Combat to re-score (p17a6 still waits on main / design).

**The win for Jeremy (the Lead's (a) with (c)):** p45i5's 991 keys replayed in the original at a human pace (lab
`p46/film.sh`, `p46/replay.py`, a 1 s pause before each key, message speed 9): 0 drifts; the replay's end save equals
p45i5's checkpoint s45won (characters byte for byte, ECL by cmpsaves.py) but for the message-speed byte the replay
sets. `.lab/showcase/player/p45i5_win_dosbox.mkv` (FFV1, 36:45) and `p45i5_win_share.mp4`; README.txt there has the
times. film.sh fix: the capture waited for a "STARTED" line nobody logs any more, so earlier films (p43f4's) began
120 s late; it now starts at the replay's second key (after the save's load).

**Guide 12's step 2 (the field read and the chat's key turns):** plan line `keyturns on [r1] [contact] [every]
[dir=<path>]` / `keyturns off` (tactics.KEYTURNS). At a key turn (a fight's round 1, the first round in contact, or
every round) the member's menu waits: `field.py` writes the field read to `logs/<run>.field/f<fight>_r<round>.txt`
(and `.json`; `python3 field.py <json>` prints it again): a map around the figures (party digits, foes letters,
small = helpless, '+' fallen, '#' walls, '~' clouds), every figure's cell, HP, effects, who it touches; each
caster's spells in memory with their ranges (START.EXE's table: Stinking Cloud 3, Hold Person 6 cleric / 12
magic-user, Fireball 10 + level); the eight rays from each caster; the best Stinking Cloud cells (2x2, none of ours,
no cloud there); Fireball points (no member within 3). The run then waits (OP_ORDERWAIT, 3600 s) for
`f<fight>_r<round>.orders`, one line per member: `cast <SPELL> [at x,y ...]` (MANUAL to each cell in turn: Hold
Person's picks), `use <ITEM> [at x,y] [swap=..]`, `move x,y`, `attack x,y` (both by a searched route round walls,
figures and clouds), `guard`, `quick`, `rules`; `go` for none. Members not named, and every later turn, by the rules
(a dying member's bandage too). An order holds until that member's next menu uses it or the next key turn's orders
replace it. A refused file gets `.error` and is read again when rewritten. A key turn resets the 300-key stall guard.
**What the runs showed:** the round count ticks at a member's second menu, which also comes when a turn's menu is
shown again (p46k1: the orders were wiped; now kept until used); after a Hold Person pick the aim is back on AIM
(p46k2: an EXIT there lost LIRA's third pick); an ordered cell out of range has no TARGET (LIRA's cloud at 4 squares:
the rules' aim then laid it where ELWEN's was ordered: ordered clouds overlapping one laid since are skipped); an
item's aim name stayed set into the next member's cast (DORN's Javelin: LIRA's cloud aimed as "LIGHTNING BOLT", its
cells not kept out of walks, and she walked into it); **the NPC (Genheeris) has no menu: the computer plays him**
(the field read names members with no menu seen).

**The runs** (all from `p45i1_s45ready`, `p46/kt46.plan` / `kt46e.plan` = finale45.plan + `keyturns`, `OP_PLAN5=1
OP_FIGHTDEATH=1 OP_MANUAL=1`, k3 also `OP_STUCK_KEYS=1500`): p46k1 (stopped by hand: the orders wiped), **p46k2: the
guards beaten in 5 rounds with all seven standing** (round 1 two clouds, round 2 two more on the flanks and the
fighters on the clouded, round 3 Hold Person on the three still free, rounds 4-5 a blow each on the held: one blow
slays a held or clouded figure), stopped by the stall guard in the CONTINUE rounds (a tool stop); **p46k3: the game
won** (the guards in 8 rounds with none dead, DORN bandaged; Tyranthraxus by ARN's blow at 5 HP; BRAM, CEDRIC and
ELWEN dead to his breath, LIRA ordered out to 23,8 and Genheeris lived; 0x4ABA = 254): `p2start/p46k3_s46won`.

Lab: `p46/` (film.sh, replay.py, kt46.plan, kt46e.plan, reload.txt, test_field.json, replay_end/); runs p46k1-k3.

## Player 45 (2026-11-22): items in fights (`uses`, `prep`); home from the throne room; everything identified; Tyranthraxus beaten by blows

**Stage 1:** 68 of 71, nothing new in scripts/ or content/ since Player 44 (lab `p45/score.md`).

**Guide 12's step 1 (c), items in fights** (tactics.py, plans.py): `uses <MEMBER> <item> r<n>|cont [vs=] [aim=]
[swap=] [hurt=] [ready]`: the member opens USE at his turn, readies the item (unreadying `swap` first: a shield for a
one-handed potion or wand, the sword for the Javelin; re-readied at his next turn) and USEs it; an item's aim is the
spell it casts (Necklace: Fireball's rule, no member within 3; wand: Magic Missile; Javelin: the bolt; potion: the
drinker); `ready`: READY only (the guards' rings in his fight); `=RING`: the name exactly. `prep <spell>, ...`: in the
CONTINUE BATTLE rounds the members cast these (Haste and Shield once per caster, Prayer and Bless once; Haste, Bless
and Shield kept out of the fight itself), the battle continued one round past the last begun. **Checked in the
original (p45c1, a throwaway test from s44door):** READY of an unreadied item in a fight keeps the turn (no message
with the swap first); the Javelin of Lightning's USE aims by MANUAL like a spell; the Potion of Speed is drunk at once
(no aim) and its drinker strikes twice (ARN's second blow); the wand aims by MANUAL; the Necklace's fireball goes off
at once and its aim screen names the item ("NECKLACE"), so the tool first aimed it at the nearest foe and caught our
own (273 to 246 HP): now aimed as Fireball.

**Out of the throne room** (`p45/out45.plan` from `s44throne`, five at 0 HP): 8:13's camp is allowed once 0x4A8D > 0
(ECL8 block 13, 0xB428), but the rocks (0xB45A: seven random members, d20 + 50 > 60 - AC, 1d4+1 each) cut every rest
short before a day passed (p45d1, stopped); walking out, 8,12's deadfall (event 3, one-time: no thief awake to find
it) dropped the roof and 20 kobolds, who killed the five lying down (p45d2, a loss); the way round it by 5,7, 3,7, 4,10
(events 22 and 7: descriptions); 8:27's cave menu: EXIT; the cave mouth's kobolds won by ARN and LIRA alone twice
(p45d7, p45d9; `s45mouth`); 8:27 3,20 W, W (x 2 facing west), 7:26 12,27 E into New Phlan, the inn (`p45d11_s45inn`).
Princess Fatima leaves at the exit by the script (`OP_LEAVERS`: not a loss). The king's quarters (7,2: 3 trolls, 3
boars, 24 kobolds; behind them 13,1's 50,000 copper, 6 gems, 2 jewellery) left: nothing the finale needs.

**Identified at the shop (3:0 13,8; `sell gems identify gear`, `sellitems`)**, 36 items (`p45e2_s45shopped`
LEDGER.txt): Ring of Protection +2 x2, Cursed Necklace, Wand of Magic Missiles (33), Potion of Speed (ARN); Potion
Extra Healing (3), Two-Handed Sword +2, Mace +3 (BRAM); Potion of Giant Strength, Ring of Feather Falling, Necklace of
Missiles (6) (CEDRIC); Potion of Healing (ELWEN, DORN); Cloak of Displacement (LIRA); Bracers AC 6, Ring of Fire
Resistance, Javelin of Lightning (DORN); the scrolls' spells. Sold: ARN's Chain Mail +1, BRAM's Two-Handed Sword +1 +3
vs Undead (1,750 gp each); the gems (BRAM then moved 3 at the weight cap: 400 pp to ARN).

**The finale** (`p45/finale45.plan`, the review `p45/reviews/finale.md`): `picks` now places any book spell by class
and level (SHIELD and the magic-user's HOLD PERSON had been dropped); the trip from s45loadout needed a `map` line per
area (the plan's `map 3:0` held for 2:20); `s45hall` (5:7 3,6, Genheeris joined), `s45ready` (the review's spells).
**p45i3: the guards won with none dead** (Hold Person, clouds, the Javelin round 2; the Necklace never had a clear
aim); CONTINUE rounds: BRAM's Giant Strength, LIRA's Haste (six hasted), ARN's Speed, ELWEN's Prayer, the Shields,
CEDRIC's Bless; three idle cure rounds after that ran the Haste down; the rings readied in his fight (USE, READY);
**Tyranthraxus fell to ARN's blow** (11 HP to none), BRAM and ELWEN dead in his fight; the tool stopped it as a reload
at his CONTINUE BATTLE (OP_FIGHTDEATH is for the guards; Player 29's rule makes it a win: fixed), before the script's
win (0x4ABA). (p45i4 stopped as its fight began: the fix.) **p45i5: THE GAME WON in the original, no shortcut**:
the guards won with none dead (DORN at 0 HP, unconscious), the CONTINUE rounds' prep (LIRA's Haste, the Shields,
Prayer, Bless; Giant Strength, Speed), the rings readied, Tyranthraxus by blows alone (ORIGINAL'S BUGS as the game:
he resists every spell); he fell at 13 HP in the computer-run part of a round with LIRA (8 HP) and Genheeris
standing; CEDRIC and ELWEN dead in his fight. **0x4ABA = 254** (5:7's win flag); the script took the party home to New
Phlan (3:0 0,4): `p2start/p45i5_s45won`. Finale tries counted: p45i3 (he fell; stopped by the tool before the
script's win) and p45i5 (won); p45i1, p45i2, p45i4 tool stops. After p45i5's start: the idle cure rounds once the
prep is cast end the CONTINUE (Haste kept for him).

Lab: `p45/` (itemtest.plan, out45.plan, home45.plan, finale45.plan, memotest.plan, reviews/finale.md, ecl8_b27.txt,
ecl7_b26.txt); runs p45c1, p45d1-d11, p45e1-e2, p45f1-f4, p45g1-g2, p45h1, p45i1-i5.

 (the theft read in ECL5; the barracks from the outer court); noshare

**Stage 1:** 68 of 71, nothing new in scripts/ or content/ since Player 43 (p17a6 still waits on main / design).

**Why Player 43's stage 2 stopped (ECL5 blocks 3 and 6 read):** the Bane altar's TWO CROSSED SWORDS (5:6 1,0) set
0x4A6A bit 2 (the offering box's change sets bit 1, the same test): 12,12's two giants (map 5:5's event 14) then attack
on sight with no PARLAY and ring the alarm, and the gate (12,7 / 12,8 W) answers "THIEF! YOU STOLE FROM LORD BANE!"
**for good** (boulders, the alarm, no password), whatever the clock; the LOCKED door after it opens only by PICK / BASH.
And the **2 Long Swords +3 can't be used** by this party: power 0x52, alignment 2 only (docs/coverage.md): ARN and
BRAM each took 5 HP and READY did nothing (p44a1). So stage 2 went back to **`p43v1_s43v1`** (5:6 1,2, before the
altar; 0x4A6A = 0) with TWO CROSSED SWORDS: NO. Not a difference: ours has the same rules.

**Valjevo's geography (route.py on GEO5):** the inner castle shares map 5:5 with the outer court (the gate is 12,7 /
12,8 W, the passage 11,7 / 11,8); **map 5:4's north half (the barracks) and map 5:3 (the west wing) are outside the
gate**, reached from the outer court's 12,0 N (5:4 12,15), 5:4's 0,3 W to 5:3's 15,3; Player 43's valjevo2 walked
there from inside (no route). Map 5:3 runs on ECL block 3 (its 1,3: two hill giants, "WELL FITTED APARTMENT").
**Safe camps in an alarm** (info bit 64; blocks 3 and 4 skip the patrol there): map 5:5's NE room (13-15,0-3, behind
14,3's five giant snakes) and SW room (9-10,14-15, 10,14's cave-in), map 5:3's 0-1,2-3 and 4-5,4-6. In an alarm block
5 rolls a step encounter (1 in 20): four giant snakes (FLEE puts the party back a square); their bites killed
fighters (p44v1-v2, p44w1). The barracks fights (5,2's four fire giants, 5,1's fighter) ring the alarm.

**The run:** p44v1-v2 (from p43w1_s43w1: the snakes at 14,3, a hurt party: `cure` healed nobody, no cures memorized:
losses), p44a1 (the swords' test), p44w1 (from s43v1: rested at 1,2, `s44p1`; 12,12 fought by mistake, the gate by
RHODIA; inside a patrol of snakes killed BRAM), p44y1 (12,12 by **PARLAY, MEEK, HARASH**; in by 12,0 N, `s44b1`; the
fire giants won, 5,1's pile refused: everyone at the weight cap), p44z1-z3 (the fire giants: 2 losses, 1 win), p44u1
(`noshare on`: **the fire giants won; BRAM the Two-Handed Sword +2, CEDRIC the Javelin of Lightning, ARN a Chain
Mail +1**; 1,3's hill giants; rested at 5:3 1,2), p44t1 (9,1 empty; **0,2's Potion of Speed, under a loose stone,
SEARCH on only**: `p2start/p44t1_s44c8`). The fire giants at 5,2: 3 wins in 5 (p44y1, p44z3, p44u1), 2 losses. Spare
+1 gear dropped for weight (ARN Leather +1, Chain +1, Broad Sword +1; ELWEN Chain +1, Shield; CEDRIC Long Sword +1;
BRAM Flail +1; LIRA Broad Sword +1): movement 9+ for all at s44c8. The Flame Tongue's square is still unknown.

**Home and training** (`p44/home44.plan` from `s44c8`): the fire giants' alarm was still ringing; walks out by the
barracks met a patrol every few squares and rests after fights drew more (p44h1-h2, p44i1, p44j1 BRAM, p44k1 ARN and
CEDRIC, p44l1 DORN: losses to patrols on the way out). Fixed: `restuntil 23` on 0,2 (a safe square), `norest`, and out
by **map 5:3's south edge (3,15 S into 5:6's 3,0)**, 17 squares, no fight (p44m1, `s44o1`); then 2:9, 1:18, 8:29,
2:20 (a `map` line per area: a `map` line holds for every later walk, p44m1's "no route" in 2:9), Phlan's inn and
train5's round: **LIRA magic-user 6, LIGHTNING BOLT learnt** (p44n1, `p2start/p44n1_s44trained`, 3:0 the inn).
**The party ledger** (`ledger.py <save dir>`; `LEDGER.txt` beside every checkpoint since p44n1) and **`review <file>`**
(the audit as a stop: the run halts there until the loadout review file exists; Guide 12's step 1 (a), (b)); the
first review, for the throne room: lab `p44/reviews/throne.md`.

**The throne room under the first loadout review** (`p44/throne44.plan` trip from `s44trained`: the review's swaps
by `campcast` then `picks`, the scrolls traded to readers, `review` read, `s44loadout`; Player 39/41's trip with MAGIC
OFF to the door; `p44/throne44f.plan`: Fatima armed, LIRA's Fireball scroll, focus TROLL, E, E, N onto 6,3): p44f1
**the original crashed in wave 2** ("Runtime error 204 at 00B0:0136", `logs/p44f1_stop.png`, 51 figures; a tool stop);
p44f2 lost in wave 3 (the trip's `cure` steps had spent every Cure Light Wounds: no cure rounds after wave 2; trip again
without them: `p2start/p44s1_s44door`); p44g1 lost in wave 3 (two unburned trolls back, the envoys); **p44g2 won**
(waves 1-3; ARN and LIRA up, five unconscious, none dead: `p2start/p44g2_s44throne`). The measure: Player 39 0 of 5;
here 1 win in 3 counted tries.

**`noshare on|off`** (plans.py, loot.NOSHARE): a pile's coins are left, not SHAREd (the party carries ~8,700 pp).

Lab: `p44/` (valjevo4-8.plan, audit44.plan, home44.plan, throne44.plan, throne44b.plan, throne44f.plan, reviews/,
ecl5_b3-b7.txt and ecl8_b13.txt: the disassembly); runs p44v1-v3, p44a1, p44w1-w2, p44x1-x8, p44y1, p44z1-z5, p44u1-u4,
p44t1, p44h1-h2, p44i1, p44j1-j2, p44k1-k2, p44l1, p44m1, p44n1, p44r1, p44f1-f3, p44s1, p44g1-g2.

## Player 43 (2026-11-21): MANUAL aiming; Plan 5 at the finale (the guards won, the flight failed); xpgoal, lightloot

**Stage 1:** 68 of 71, nothing new from main or Combat in it (p17a6 still waits on main / design).

**`OP_MANUAL=1`** (Guide 10's (b): no NEXT/PREV scans): a spell's aim presses M, then the cursor keys (DIRS, the
diagonals Home / PgUp / End / PgDn) straight to the target's nearest cell, counted from where the aim is (the caster at
the aim's start and after every pick: seen), checks the right panel's name there (a half-drawn panel: CENTER and read
again), then TARGET; no TARGET there: the next target; none left: EXIT (MANUAL's EXIT goes back to the AIM menu: seen),
then EXIT. A wrong name hands over to the old scan. **Spell ranges** from START.EXE's spell table (after the 56 names,
16 bytes an entry: +2 range, 255 touch; +3 per caster level; +12 the casting delay, a next-turn spell when / 3 > 0):
`spell_range()`; the aim list's second byte gives each figure's range in half squares (`aim_dist()`). Melee and bow
aims still scan (`_aim_attack`, `_aim_shoot`).

**`OP_PLAN5=1`** (Guide 10's Plan 5 for the finale's guards): a member with cleric levels Holds Person first (persons
in contact with a member first, none helpless, none picked in the last 10 member turns), a pure magic-user Stinking
Clouds first (never overlapping a cloud laid, no member inside), fighters (OP_ADVANCE) strike the standing, the others
the helpless, and a caster next to a standing foe steps back one square first when the spell goes off next turn
(`_step_back`). **`OP_FIGHTDEATH=1`**: a member dead at a fight's end stops the run as a reload (the finale's guards,
the vote and Tyranthraxus come in one step). Cures now reach an unconscious member (status 4, 0 HP). A second ATTACK
ALLY in one turn ends the attack's aim (p43f5: 130 in a row). Plan steps: **`lightloot on|off`** (only rings, gems,
jewellery or weight <= 1 from a pile; no SHARE; every member's coins POOLed into the pile: one POOL takes them all but
an NPC's, seen) and **`xpgoal <NAME>=<xp>,... <checkpoint>`** (skip ahead to the checkpoint once all have the XP).

**The finale (`p43/finale5.plan` from `p40c1_s40hall`):** six tries, the guards won 5 of 6 fights (4 with nobody
dead), Tyranthraxus's flight failed 3 of 3 even at movement 12 (stuck-fights.md section 5, "Plan 5's tries"). Video
of p43f4 in `.lab/stuck/finale_guards/p43/`. Superseded by Guide 11's one chain (the Plan 2 chain, Tyranthraxus by
blows, Haste in the guards' CONTINUE BATTLE rounds).

**Plan 2's levels:** `p43/bands5.plan` (bands4 with xpgoal BRAM=70001,LIRA=40001) from `p42k1_s42d108`: BRAM 70,922,
LIRA 37,591 at `p2start/p43b2_s43d75`; `p43/train5.plan` (LIRA learns LIGHTNING BOLT, Jeremy 20:00) for the trip.

**Training** (`p43/train5.plan`, from `p43c1_s43cinn`): ARN and BRAM fighter 7, LIRA and DORN fighter 6
(`p2start/p43t4_s43trained`, 3:0 the inn); LIRA 38,194, not yet magic-user 6 (Valjevo's giants first: Jeremy 21:27).
**The chain's trace** (Guide 11's (1)): lab `p43/trace.md` (a helper read all 599 saves; stuck-fights.md section 5).

**Valjevo, stage 1** (`p43/valjevo1.plan` from `p43t4_s43trained`, Player 40's way in): 5:6 1,2's LEVEL 5 CLERIC
won (Mace +3 BRAM, Necklace of Missiles CEDRIC, Plate Mail +1 ARN), 5:6 1,0 the Bane altar: TWO CROSSED SWORDS YES,
the 2 Long Swords +3 (ARN, BRAM), no fight (`p2start/p43v2_s43v2`). **Stage 2** (`p43/valjevo2.plan`, `valjevo3.plan`):
the walk to the gate met a fight at 5:3 12,12 (map 5:5's event 14; straight into combat, no encounter menu) and it
**rang the alarm** (0x4A62-0x4A64 21,3,0 → 14,2,15; the cleric and the altar left them alone): at the gate's bump
(12,7 W) "A VOLLEY OF BOULDERS ARE THROWN AT YOU..." and LOCKED instead of the password; back in 5:6 every rest drew a
patrol, and p43x3 lost CEDRIC (a reload). Player 40 fought at 12,12 too, from COMBAT WAIT FLEE PARLAY on QUICK, and was
asked the password. Open for Player 44: PARLAY (MEEK + HARASH) at 12,12, or wait out the hour before the gate; the
party is also heavy again (the Plate Mail +1, the swords: "full or overloaded" at 5:3 12,12's pile).

Lab: `p43/` (reload.sh and helpers from p42; bands5.plan, finale5.plan, train5.plan, valjevo1-3.plan, gateprobe.plan,
trace.md); runs p43a1, p43b1-b2, p43c1, p43d1-d2, p43f1-f6, p43t1-t4, p43v1-v2, p43w1-w2, p43g1, p43x1-x4.

## Player 42 (2026-11-21): the vampire; the movement audit; exact replays in the original (Guide 9's videos); Plan 4 at the finale; walls, flight, Fireball's reach

**Stage 1:** 68 of 71, nothing new from main or Combat in it. Combat Chat 40's p37i1 (a new-area recording, outside the
71) re-scored on 2d308e9 with `OP_FIGHTMENU=1`: the end save's statediff 0 differences.

**Plan 2's levels (the throne room):** `p42/vamp.plan` from `s41trained`: 4:10's vampire (ECL4 block 10: 15,0's stairs,
event 27, YES: the lair at 14,0, event 28, him and three wolves; then 14,0 again with SEARCH on: the trove; then the
coffin 12,4, entered from 12,3, sanctified: the weakened vampire, 15 HP): p42v13 lost (four members went from full HP
to dying within a round with one wolf left: cause not found), p42v14 and p42v37 won, **0x4A41 = 255, no drain**, +5,017
XP each (`s42vinn`). The trove's potions and scrolls were refused for weight: **the party was at movement 3 again**
(about 8,300 pp and 6,200 gp): `p42/audit.plan` (Player 38's way: a purchase regroups the pooled money into platinum,
`pooltake` hands it out): movement 9, DORN 12 (`s42moved`). **The bands** (`p42/bands.plan`, 7:26, `bands on`): one band
a cycle at best (displacers 434 XP each); **driders surprised the party twice and destroyed it in their first round**
(p42w3, p42w4). `p42/bands2.plan` stays in 7:26 (eight rounds, a camp checkpoint each, `prepare` there, the boat home:
7:26 13,27 WHICH ROUTE: BOAT lands on 3:0 15,1), skipping Podol's waves. Then `p42/bands4.plan` (a checkpoint after every walk and rest; `OP_QUICKKINDS=STIRGE`): at the stop **ARN 72,442,
BRAM 69,641, LIRA 37,008** (`p2start/p42k1_s42d108`, 7:26 12,27); five drider wipes on the way. Guide 10's tactics: a
large foe touching the member is in reach (no GUARD beside a troll); no walk into this fight's Stinking Clouds;
MANUAL aiming not done.

**`replay.py <run log> <seed> <out log> [speed]`** (Guide 9's videos): boots slot I (copy the save first: lab
`p42/film.sh`), sets the game's message speed (DS:0x49E2) and the run's seed, sends the log's keys through
`game.press` (the original's own key waits; `OP_KEYDELAY` before each), and the tool's Space at a fight's start **as
many seconds after the key before as in the run** (it decides how many turns the computer plays; at the slow speed
the Space keeps the fast run's timing). The seed is checked before each key (DRIFT lines). p41g1, p41d4 and p39c2:
0 drifts in 325, 851 and 1177 keys. `OP_STOPAT=<n>`, `OP_PROBE=<n,...>` (every figure before those keys),
`OP_PROBEMAP=1` (the field's walls and figures).

**Tactics:** `walls(mem)`: the field's impassable cells (the combat map at the far pointer DS:0x6716 + 7, 50 x 25
ground ids; an id's move cost at DS:0x2744, 4 bytes an id; Combat's trace.py and battlefield.gd), kept out of every
MOVE step and `OP_GOTO` (p41g1's DORN pressed into 27-28,10). **Fireball keeps every member 3+ squares from the aimed
figure** (the p41g1 probe: its Fireball at 27,15 took 15 from ARN and BRAM on row 12). `OP_PLAN4=1` (Guide 9's Plan
4: Stinking Cloud then Hold Person first, Hold Person only from a caster with no standing foe next to him, nobody
walks while a member is next to a standing foe, missiles may take a held foe out of reach), `OP_FBCLEAR`.
**`OP_FLIGHT=<name>`**: while a foe of that name stands, every member walks a shortest path (8 directions, walls and
figures avoided, a refused cell avoided after) to the field's border and steps off; the original asks FLEE: YES NO
(YES). **The finale with Plan 4** (`p42/finale4.plan` from `p40c1_s40hall`): guards 1 of 5 counted (3 of 7 in all);
the flight fails at movement 3 (stuck-fights.md section 5).

**DORN's crossbow** (Jeremy): never had one; the 10 Quarrels +2 came from 2:20's pile (`p16e2/slums3`).

Lab: `p42/` (reload.sh and helpers from p41, flags.py: ECL cells from a save, poll.sh, replay.py, film.sh, films.sh,
vamp.plan, audit.plan, bands.plan, bands2.plan, finale4.plan); runs p42v*, p42m1, p42w*, p42x*, p42y1, p42z*, p42u*, p42t*, p42s*, p42q1, p42o1, p42n*, p42k1, p42f1-f8,
p42r1-r3 and p42p1 (replay tests); saves `p2start/p41t1_s41trained`, `p42v37_s42vinn`, `p42m1_s42moved`; videos in
`.lab/stuck/finale_guards/p41/`, `.lab/stuck/kobold_king/p42/`; tries in `.lab/stuck/finale_guards/p42/`.

## Player 41 (2026-11-21): the finale's guards with finale2 5 of 5 lost; a spell's aim named the wrong figure among look-alikes (fixed); Stinking Cloud's 2x2

**Stage 1:** 68 of 71, nothing new to rerun (p17a6 waits on main / design, p37i1's DORN step on Combat).

**The finale's guards (the Lead's (a)):** five counted tries from `p40c1_s40hall` with `p41/finale2.plan` (DORN and
LIRA forward) and the MOVE fix, `p41/reload.sh p41a 1 5 ...` (seeds 41010001-05), all lost: 6, 8, **3**, 5, 5 guards
left (stuck-fights.md section 5). Stopped there, files in `.lab/stuck/finale_guards/p41/`.

**A spell's aim among look-alikes (tactics.py `_aim`):** in a spell's aim the original leaves DS:0xBEFD unset (p41x1,
`OP_AIMDEBUG=1`: 21 throughout, the list 19 long), so `_aimed` fell back to the panel's name and HP; with twelve unhurt
8TH LVL FIGHTERs it named the first guard not yet picked, and every TARGET after the first went to one guard again (the
aim stays up on a figure picked again): Hold Person took 8-12 picks and held one. Now, when the index is out of the
list, the NEXTs since the aim opened (on the caster, entry 0, and again after each pick) name the entry, the list
wrapping where the panel shows the caster again; a party member on the panel that disagrees stops the count ("aim
count lost") and the old reading is used. p41x2: picks 8, 9, 10, then the aim closed by itself (Hold Person: three).
Any fight with look-alike enemies (kobold hordes, the guards) had the fault; Sleep, Stinking Cloud and Fireball aim
once, so only their aim point was a guess.

**Stinking Cloud's aim (Guide 6's request):** the area is the aimed square and the squares right, below and
below-right (2x2), not a 3x3 around it: the aim may now sit beside a member (a troll next to ARN).

**The finale, the fair tries** (the Lead's (a) again, `p41/reload.sh p41d 1 5 ...`, seeds 41040001-05): the guards
won 3 of 5 (d2, d4, d5), Tyranthraxus 0 of 3 (stuck-fights.md section 5; to the guide chat). **Sleep and Hold Person
skip figures over one square** (p41d5: three Sleeps and four Hold Persons at TYRANITHRAXUS, 2x2), and Sleep reads a
foe's HP (its record has no "max": every foe passed the 36).

**Plan 2, step 1 (the throne room; Jeremy 08:16):** `p41/grish.plan` from `p38a2_s38audit`: Grishnak's temple (4:2
3,11; never visited in this chain): won (p41b1), **its Fireball scroll** (Fireball, Detect Invisibility, Reduce: ARN),
a second (Blink, Burning Hands, Mirror Image: LIRA), the Cursed Necklace (carried), potions, the Brass Key; back at the
inn (`s41back`, p41b3). `p41/bane.plan`: 1:24 with `search on` (the chain's party missed the trap door, 0x4A2E = 48):
on the way two 7:26 band losses (p41c2 displacer beasts, fought on QUICK: the plan's `tactics on` sat before the
checkpoint the try started after; p41c4 13 driders) and p41c10 stopped in Podol's crowd (34 min of waves, then four
goblins at the map's edge: stale figure records with empty names counted as enemies near the party, so everyone
guarded; `figures()` skips them now); p41c11 reached `s41bane`: SEARCH found the bodies' jewelry (14,5) and the trap
door (12,6: a clerical scroll, a potion, a Ring +3). `p41/train.plan`: ELWEN trained to magic-user 5 and learnt FIREBALL
(p41t1, `s41trained`, the inn). Saves `p2start/p41b3_s41back`, `p41c1_s41b0`, `p41c11_s41bane`; `.lab/player/saves/p41t1/s41trained`.
Plan lessons: a `map` stays in force across areas (`map` alone after the next `area`); steps before the checkpoint a
try starts `--after` are skipped (`tactics on`, `bands on` after each checkpoint).

**Guide 8's plans:** the MOVE walk no longer goes back and forth (no step back onto a cell of the same MOVE, two
sideways steps at most, distance and taken cells by footprint: p39c2's ARN 27,13 / 27,14 / ...). **`OP_GOTO="x,y;..."`**
(a test switch): each member with MOVE walks once a round, striking nothing, to the nearest free listed square.
Checks: p41s1 (the throne fight's start on 6,3: trolls all left) and p41g1 (the finale's gap 24-25,10 open, the
guards follow; 313 to 151 HP getting there).

**`OP_AIMDEBUG=1`** logs the raw aim list, its index, the reading and the held enemies at each aim step.

Lab: `p41/` (reload.sh and the helpers from p40, finale2.plan, reload.txt, `*.q.out`); runs p41a1-a5, p41x1, p41x2;
archive `player41_lab.tar.gz`.

## Player 40 (2026-11-21): the finale's guards 5 of 5 lost; MOVE's Esc undoes the walk (the hold-down fixed); party ORDER; a troll stays down under a member on its corner

**Stage 1:** nothing new to rerun (p17a6 waits on main/design; Combat hasn't answered p37i1's DORN step). main chat 86
confirmed p36h1 on origin/main: its commented label left `match/known.txt`. Still 68 of 71.

**The finale on the no-shortcut chain** (the Lead: on along the chain while the throne room waits; stuck-fights.md
section 5). `p40/finale1.plan` from `p38a2_s38audit`: DORN's Ring +3 to CEDRIC and ARN's spare Ring +2 to BRAM (plain
armour: the ring's AC counts), segment 34's way in (5:6, the gate with RHODIA, 5:5's maps, the stairs to 5:7),
**Genheeris** at 2,5 (reached only through 2,6, event 6, a small fight; `answer IN FACT I WILL JOIN YOU. IS IT A
DEAL|YES`; the computer runs him), `prepare` at 3,6 (`s40hall`), then the hall. 5:3's events 14 and 12,10 and a 5:5
fight are met on the way (p40a1: BRAM dead, reloaded from `s40g`). **Five counted tries from `p40c1_s40hall`, all lost**
(best p40d4: 8 of 12 guards down). The guards open in contact with the order's first four, so the clerics' Hold
Persons were often spoilt.

**Tactics:** Sleep skips figures above level 4 (a level in the name over 4) or over 36 HP at full (p40c1: the horde
order cast Sleep at 8th-level fighters). **MOVE ends with Enter, not Esc** (seen in DOSBox, `OP_MOVETEST=<key>`: the
first member with MOVE steps once, then presses the key; p40m1 Esc: ARN back on 27,12, MOVE offered again; p40m2
Enter: ARN stays on 28,11). Esc undoes the walk in the original and in ours (combat_screen.gd, GAME.OVR 0xA2D2), so
every OP_HOLDDOWN stand of Players 38-39 and every walk the tool stopped short was undone. `OP_HOLDCORNER=1` holds a
fallen figure's corner square only.

**Party order** (camp ALTER, ORDER: SELECT a member (End / Home light him), PLACE: Home / End move him, PLACE again):
the order's first four start in the front row. `keys order e,a,o,@DORN,s,home,home,home,p,@LIRA,s,home,home,p,e,e,e`
(`p40/finale2.plan`) gives ARN, BRAM, DORN, LIRA, CEDRIC, ELWEN, GENHEERIS (p40e0: CEDRIC starts at 26,11, the back row).

**Guide 6's troll question** (`p40/troll.plan`: the Slums' trolls and ogres, 2:20 0,14, from `p16e2_s7pre20`, tactics
on, `focus TROLL`, `advance ARN,BRAM`): a fallen troll rises at full HP as a new figure on its corner square (p40t1:
when the last other enemy fell, ARN standing on its second cell 26,11). p40t3 (`OP_HOLDCORNER=1`): BRAM on troll 9's
corner 27,11 from 56 s to the end: it never rose; troll 12 rose on its corner 26,10 after ARN, who stood there, fell.
The regeneration shows too: 3 HP a round. All three troll tries lost (tactics, QUICK won it in p16e2).

Lab: `p40/` (finale1.plan, finale2.plan, troll.plan, poke.py: keys by hand outside fights), saves `p2start/p40a2_s40s`,
`p40c1_s40hall`; stuck folders `finale_guards/`, `kobold_king/p37`-`p40` and `saves/`; archive `player40_lab.tar.gz`.

## Player 39 (2026-11-21): the match 68 of 71; tactics' HASTE; the throne room with Haste 5 of 5 lost; segment.py's waits (p37i1)

**Stage 1:** nothing answered by main or Combat this run (the MEMORIZE paging diff for p36h1 not on origin/main;
p17a6 open). segment.py's new waits change one recording's keys (p13b6: two keys): replayed, still identical (67).
Then Combat Chat 38 landed main 83's MEMORIZE paging (1c68d3a): **p36h1 identical: 68 of 71** (baseline 68; known.txt's
p36h1 label kept as a comment; lab `p39/score.md`).

**Tactics.** `HASTE` comes first of all spells while no member carries effect 39 (once a fight; `STANDING`), before a
readied scroll's spell; its aim is the party member with most `advance` fighters within 2 squares (the spell takes up
to the caster's level of figures within 2 of its point), never an enemy. **The aim reads the right panel's name first
when it is a party member's** (p39a1: a begun spell going off at a later turn kept DS:0xBEFD on one entry through all
53 NEXTs). **A hasted member's second blow:** AIM back after a blow (or an AIM with no order: the attacker is the aim
list's first figure) is answered as the bow's second shot. The state lines log who is hasted once Haste is cast.
player.py: a menu no rule takes in a tactics fight is polled again (10 times, 0.3 s) before stopping; a stop's
message shows the bottom row.

**segment.py** (Combat Chat 38's p37i1 ask (1)): before a fight menu's key (QUICK and DONE on the bottom row) ours
waits **twice the original's gap** from the key before when it is over 1.5 s (ours' figures move at about half the
DOSBox speed). p37i1: ELWEN's TURN (key #105, 6.4 s after LIRA's Fireball: two spectre rounds) was sent to ours while
the spectres still moved and was lost; now it reaches her menu (d12 = 11, d20 = 10) and the draws are **identical to
1048 of 1307**; then DORN's MOVE parts (ours: CAN'T GO THERE from 29,16 where the original steps on to 25,14; ARN one
step more, 13,11): to Combat.

**The throne room** (stuck-fights.md section 3, Player 39): `p39/king11.plan` from `p38a2_s38audit`: `answer LOSE
IT|YES`, `campcast LIRA FIREBALL`, `picks LIRA HASTE`, `prepare` (`s39haste`; 8:13 allows no camp), king10's trip to
`s39door` (`p39a1_s39door`), then king10f's fight with `ready LIRA -BROAD SWORD, -SHORT BOW, +MAGIC USER SCROLL`
(p39a1 picked up a plain BROAD SWORD on the trip). Counted p39a1, b2, b4, c1, c2: all lost (c2: three trolls down,
9 enemies left, then two rose again at full HP). Stopped for the Lead.

**The band rule** (`p39/bandtrip.plan`, p39f1-f12 from `p38a2_s38audit`): the manner menu used: kobolds at 7:26
12,23, PARLAY ABUSIVE, gone at once (p39f9). Fix: the band rule's manner comes before the plan's answers (p39f2's
`answer SLY|NICE` took the menu). Lizard men who surprised the party at 8:27 6,18: FLEE went straight into the fight (p39f10).

Lab: `p39/` (king11.plan, bandtrip.plan, reload.txt, score.md, seg_i1*.out), saves `p2start/p39a1_s39door`; archive
`player39_lab.tar.gz`.

## Player 38 (2026-11-21): the match 67 of 71; the audit's movement (`pooltake`, `coins`, `buypurse`); the throne room from a fit door (hold-down, CONTINUE BATTLE)

**Stage 1:** p36e1 identical since Combat Chat 38's fix (0xB44E): **67 of 71** (baseline 67). p36h1 re-scored on main chat
82's PARTY_STRENGTH fix: all 16374 draws identical, statediff 1 left (ELWEN's MEMORIZE at 7:17 1,14: the original's
screens took the recorded keys to SLEEP, MAGIC MISSILE, SLEEP; ours to SHIELD and one SLEEP: ours' list, main chat 83
and Combat). Lab `p38/score.md`.

**New plan lines.** `pooltake <NAME> <n> [<COIN>], ..., <NAME> rest` (after a `buy` line, the same shop visit): after the
visit's purchases each member in turn TAKEs n of the coin (platinum unless named) from the shop's pool (999 a round,
the member's record read after each), the last `rest` takes what is left (the buy step's own TAKE). `coins <FROM> <COIN>
<n>|<TO>` (CoinTrade): the view menu's money TRADE (TRADE TO?, the coin lit on the view page's list from row 7, HOW
MUCH; the giver's record read after each round). `buypurse on|off`: a purchase from the buyer's own purse, no POOL first
(the purse regroups into platinum and gold). A member at his most (load word = allowance + 1500) is refused a purchase
and any coins by TRADE (p38a1: ARN, BRAM, CEDRIC, DORN): so `p38/move.plan`'s way is the pool: the buy step POOLs all
the money, one purchase (LIRA's arrows) regroups the pool, `pooltake CEDRIC 600, ELWEN 700, LIRA 1000, DORN 1600, ARN
2300, BRAM rest`, then `ready <NAME>` with no items (a VIEW: it works the load word out again): everyone 9 or 12
(p38a2, `p38a2_s38audit`; `p38/plan_coins.py` and `p38/load.py` read the purses, loads and allowances). The SCRIBE list
logs each key's lit row ("SCRIBE list" lines).

**Tactics.** `OP_HOLDDOWN` (default on): with a focus kind, a fighter in `advance` walks onto a fallen focus figure's
square (any of its cells) that no member holds and stays there (p38e1: two killed trolls rose again on their squares).
**CONTINUE BATTLE: YES NO** (the original's question when the last enemy of a wave falls): YES while a member up is hurt
by 4+ and someone has Cure Light Wounds memorized (`OP_CONTINUE` rounds, 6), and with no enemy up the clerics cast it on
the most hurt (the dying are bandaged as before); NO otherwise.

**The throne room** (stuck-fights.md section 3): (a) the SMALL cave (`p38/king8.plan`, p38b1) enters 8:13 at 6,15 but
skips nothing (8:27 6,16's 30 kobolds come before the cave menu); (b) QUICK with MAGIC OFF (`tactics off`, OP_MAGIC=0)
to the door (`king9.plan`, `king10.plan`): **the door fit** (`p38d1_s38door10`). `king10f.plan` (LIRA's Fireball scroll
readied, `scrolls LIRA FIREBALL`, `focus TROLL`): p38e1-e5 lost (e3 cleared wave 1, lost in wave 2); to the Lead.
The band rule: nomads at 7:26 13,23 PARLAYed (p38b1: they greet and leave). Combat Chat 38's SCRIBE ask: p38s1 (p37b2
rerun): the original's list holds the clerical scroll's spells too.

Lab: `p38/` (move.plan, king8-10.plan, king10f.plan, bandtrip.plan, load.py, plan_coins.py, score.md, reload.txt),
saves `p2start/p38a2_s38audit`, `p38c1_s38kobold9`, `p38d1_s38door10`; archive `player38_lab.tar.gz`.

## Player 37 (2026-11-21): the match 66 of 71; `scribe`, `scrolls`; the graveyard spectres beaten; the throne room with Fireball

**Stage 1:** Combat Chat 37 fixed p35i6 and p35i7 (OVR:0b95d): both identical, **66 of 71** (baseline 66; 3 game: p17a6,
p36e1, p36h1; 2 known shortcut; lab `p37/score.md`). Combat's YARASH hold (p36e1): `p37/yarash.sh` (run A with
`OP_MAGIC=0`, traced: runs without the Alt-M repeat; YARASH's turn found in A's trace; run B the same seed with `HOLD`).

**New plan lines.** `scribe <NAME> <spell>, ...` (CampScribe): ENCAMP, MAGIC, SCRIBE, each spell lit and marked, the
"SPELLS TO BE SCRIBED" list checked, YES, then REST for the time offered **again while a marked spell is missing from
the book** (record 0x33 + id - 1; MU_IDS), up to 6 rests: the original copies one scroll's spells a rest (p37b2: 11:00,
9:00 and 7:30 offered for 3, 4 and 2 spells; ours offered 9:30 once and copied all nine: to combat). An unidentified
scroll (item byte 53 set) is listed only under Read Magic's effect: `campcast <MU> READ MAGIC` first (it identifies the
member's scrolls). `campcast` answers "LOSE IT?" YES for a combat-only spell (a slot freed: LIRA's Fireball for Haste)
and casts Read Magic, Detect Magic and Haste with no ON WHOM. `scrolls <MEMBER> <spell>, ...|none` (tactics.SCROLLS):
in a fight the member USEs a readied scroll for the spell while it has a target (the items page, the readied scrolls
in turn, the scroll's page through `_spell_list`, the aim kept in `scroll_aim`: an item's AIM has no SPELL: line). **A
scroll takes both hands** (ITEMS types 61/62: hands 2): the weapon is put away to ready one. With two foes or fewer and
a focus kind among them, Fireball may take a lone figure. `advance` fighters walk to a focus figure at any distance
(30 turns; p37g1's turned spectres stood 21 squares off). With a focus kind, Fireball before Stinking Cloud. The
restorer is `OP_RESTORER`, `OP_RESTORER_WEAPON`, `OP_RESTORER_SCROLL` (words; ELWEN's "CLERICAL SCROLL WITH 2"); a
scroll is readied before each Restoration and USE takes the readied one first. Fix: a MOVE step into any cell of a
large figure (p37n1's StopIteration).

**The graveyard spectres** (stuck-fights.md section 4): the wand is gone in this chain (segment 26's p25l2 EXITed the
zombie room's pile: no `default treasure take`). `p37/kovel.plan`: 3:14 3,13's scroll cabinet (event 12, list 25:
DISARM by DORN; p37a1), LIRA SCRIBEs nine spells (p37b2, `s37scribed`). `p37/grave1.plan`: Fireball lost for Haste,
ELWEN's scroll read and copied, the marble chest (event 5 at 7,6 with SEARCH on: a giant skeleton first; four scrolls of
two Restorations), the inn; 10,1's camp (Haste, Bless, Prayer, Protection from Evil on BRAM); LIRA one Fireball scroll
in both hands. p37g1 lost (TURN sent the spectres off; the party guarded; four drained), **p37i1 won, no drain**
(`p37i1_s37spectres`). `p37/grave2.plan`: the knight's tomb (event 24, 8,2: Plate Mail +2, Shield +1, Long Sword +2, a
Ring +3, three Restoration scrolls; `p37k1_s37tombinn`).

**The throne room** (`p37/king5.plan` to `king7.plan`): the audit at New Phlan (ELWEN wears the Plate Mail +2 and
Shield +1: ARN, overloaded with the shared coins, refused every trade; LIRA refused the Long Sword +2: lawful good only),
the trip with the band rule on 7:26 and 8:27. 8:27 6,16's cave mouth: 30 kobolds straight into combat (p37n1: ARN and
CEDRIC down to a few HP). **Try 1 (p37n2) lost** from a hurt door (`s37door`: ARN 7/65, CEDRIC 0/42): the party
destroyed, three trolls left. **Leaving the caves makes Princess Fatima leave the party** (p37r1, a reload under the
rule), so the heal trip starts before her (`king7.plan` from `p37n1_s37kobold`). The tool's cave exit needs
`answerfrom DO YOU WANT TO LEAVE|YES` and `answerfrom WHAT CAVE WILL YOU ENTER|EXIT` (p37q1: 558 re-entries).
p37u1 (`king7.plan` from `p37n1_s37kobold`): out through two fights, the inn (`s37inn4`), back in through the cave
mouth's 30 kobolds and 10,9's pair, Fatima, the door (`s37door3`) with ARN, CEDRIC and ELWEN at 0 HP: stopped by hand
as the throne fight began (not counted). 8:13's rest script allows no camp before the throne room (0x4A8E = 2 here).
The SCRIBE difference held on Combat Chat 37's code (a second replay). Combat's YARASH hold: `p37/yarash.sh` run A
(p37y1) and B (p37y2, `HOLD=1353,1365,1366`) identical for 3852 draws; his combat struct's byte +3 is 05 at his turn's
start, after the nine weighing picks and after the pick (`p37/p37y2_hold.txt`). Fix: a long SPELLS TO BE MEMORIZED /
SCRIBED page (NEXT EXIT). The band rule met one band on 7:26 (stirges, surprised: WAIT); the party moved 3.

Lab: `p37/` (kovel.plan, grave1.plan, grave2.plan, king5-7.plan, yarash.sh, score.md, p37y2_hold.txt, reload.txt),
saves `p2start/p37b2_s37scribed`, `p37i1_s37spectres`, `p37k1_s37tombinn`, `p37n1_s37kobold`, `p37n2_s37door`;
archive `player37_lab.tar.gz`.

## Player 36 (2026-11-20): the DOSBox speed test (keep 15000); the match 64 of 71 (three re-recordings); the band rule; the throne room 5 of 5 lost

**The DOSBox speed test** (the Lead's Stage 1 item; lab `p36/speed.sh`, `p36/samecheck.py`, `p36/speed.txt`):
`OP_CYCLES=<n|max>` (orig.py) sets `cpu_cycles` for one run; `samecheck.py <ref> <new>` compares two runs of the
original from one start, plan and seed (the trace's draws by address and roll, and each checkpoint's save files byte
for byte; SAVGAM bytes 12818-13030 differ between two runs at 15000 too, p35i1 against p35h1: set aside). Reruns of
Player 35's traced references: **p35i1** (segment 3, the training trip, no fight, no Alt-M) identical at 60000 (242 s)
and at max (239 s), 15000 took 249-260 s; **p35i2** (segment 2, QUICK casters, an interrupted rest) parts at 60000
(draw 850) **and at 15000 too** (p36c2: draw 7823); **p19d1** (an OP_MAGICAT recording) parts at 60000 (draw 984; 310 s
against 346 s); **p35i7** (segment 25, a long rest, the soldiers' band) parts at 60000 (draw 15619 of 33593; 602 s
against 666 s). Each parting follows an Alt-M (OP_MAGIC: MAGIC ON for the QUICK members) that landed at another draw
(p35i2: 798 at 15000, 850 at 60000; the control at 15000: 3981 against 4045): **the asynchronous Alt-M makes runs with
QUICK casters unrepeatable at any speed** (only the trace records where it landed; ours replays from it, OP_MAGICAT or
the trace's MAGIC lines), and a run without it repeats at any speed. **Kept 15000:** the gain is under 10% (the tool's
own pacing, about 0.5 s a key, is most of a run's time), and nothing about the original's side needs more.

**The match's last three re-recorded** (the Lead's answer to Player 35's options: traced, the slot emptied, new references;
lab `p36/rerec.sh <prefix> <start> <plan> <first seed> <tries> <checkpoint>`: seeds in turn until a run ends `done` with
the checkpoint saved): **p24b6 -> p36e1** (seed 24240020; 24240016-1f each lost a member in YARASH's fight) and **p26a1 ->
p36h1** (`p36/seg27c.plan`: the clean start memorizes and rests first, so 3:0's 4,4 was met at night, BREAK IN, locked;
a `restuntil 8` after the inn). Both part in ours where the old ones did: p36e1 at draw 2219 (the original draws d100 at
OVR:09969 where ours has YARASH pick whom to hit), p36h1 at draw 3932 (the same draw as p26a1: the original's d100 at
OVR:09969, ours a NOMAD's initiative): real differences, not the stale files (to combat). **p16a2 -> p36m3** (from `p15h6_s6t`,
seg05r.plan, seed 40404049; 40404042-48: a death, a wipe, or "rest interrupted 5 times" at Sokal Keep's 8,14):
**identical in ours: 64 of 71** (segment 5 complete; baseline 64). Combat's YARASH dump: a HOLD rerun of p36e1's seed (p36g1, `HOLD=2212,2218
HOLDREC=17,15`) parted at draw 770 (an Alt-M), so it is the same fight in another run: YARASH rec+0x17 `00 00 00 0f 13 22
22 20 2d 2f 36` (lab `p36/p36g1_hold.txt`). Score: **64 of 71** (`p36/score.md`).

**Guide 3's band rule** (`bands on|off`, plans.py BANDS; Jeremy 17:26, poolrad.md section 3): on 6:25/7:26/8:27 the member
with the best Charisma is lit before each step (Home/End on the walking screen); at COMBAT WAIT FLEE PARLAY: "YOU SURPRISE
A GROUP OF ..." WAIT (the band leaves at once: p36t2's wild boars and centaurs), nomads/merchants/centaurs PARLAY, the
cheap humanoid kinds PARLAY with the area's manner (6:25 NICE, 7:26 and 8:27 ABUSIVE; FLEE first when the manner's value
+ 1 + the lit member's Charisma bonus can't reach 100 and the party's slowest has the kind's movement), the rich kinds
and beasts fought when rested (HP and memorized spells at 3/4 of the most seen), else FLEE when movement allows. The
reason and the screen's text are logged (`bands: <kind> [<text>] ...`). Tested from `p25h2_s25b` on 6:25
(`p36/bandtest.plan`, p36t1-t3): WAIT and the talkers work; no cheap band met yet (PARLAY's manner menu untried); that
party moves 3, so FLEE never applied. "YOU ARE SURPRISED BY A GROUP OF ..." parses since p36t3.

**The kobold throne room, Plan 1: 5 of 5 lost** (p36n1-n5, `p36/king4.plan`; stuck-fights.md section 3). New: **`focus
<kind>,...|none`** (tactics.FOCUS: blows, arrows and MOVE goals on that kind first, the helpless of them first; Stinking
Cloud at the bunch with most of them, first in the casters' order while one stands unhurt; a fighter in `advance` walks
to a focus figure within 4 squares past the small fry, 6 walks a fight); **the party's size from ECL 0x6E3E** at every
walking screen (Fatima joined as the seventh and the tactics took her for an enemy, p36n1); member lists read eight rows
(TRADE WITH WHOM had no row for her, p36k1-k5: tool stops, not tries); `ready`/`trade` take `PRINCESS_FATIMA`.

## Player 35 (2026-11-20): the match 63 of 71; Stojanow and Sokal's army done without a shortcut (the audit); tactics MOVE, bows, Hold Person's three picks; the original's leftover save files

**The Stage 1 match (60, then 63 of 71 after the reruns below):** main chat 72's two fixes (the wall ahead in an arrival's init, 0x6DC8's fled monsters) and
segment.py's **`OP_CAMPEND=1`** (match/replay.txt, p16d1 only: the original's checkpoint save is made in camp, so ours
ENCAMPs and EXITs before F2) make p16d1, p22c2 and p25e4 identical: **60 of 71** (baseline 60). **Run `check_godot.sh
<worktree>` in the lab before any replay**: match.py replays the lab's `proj` (the first run of this chat replayed
Player 34's build). Combat Chat 35: **`watchdog.py restore()` left slot I's old files and the original loaded them**
(p22c3's ARN and p25j10's BRAM POISONED, p15d8's DORN coin): restore() now empties the slot first; those three
labelled `replay tool`; p22c8's label dropped (Combat's ROB fix).

**Stojanow Plan 1** (Gold Box Guide 2, Jeremy 15:16; `p35/audit2.plan`, `spells.plan`, `west.plan`, `east.plan`,
`gate.plan`, `seg29.plan`): **the audit was the difference**: five of six moved 3 (seven spare Long Bows a fighter,
spare Chain Mail, platinum). Drops (`drop <NAME> <words>*<n>, ...`; `<words> +0` a plain one), the trades (TRADE to a
member with 16 items fails silently: drop first), Bracers to DORN, Shield +1 to CEDRIC, Chain Mail +1 to ELWEN, LIRA's
bow (both hands: the Brass Mirror unreadied), Knock cast away in camp (LOSE IT? YES) for Stinking Cloud. Then: the
west tower room won at once (p35b1), the east garrison at the stairs (p35c4, after one loss), the patrol and the
16 bugbears (p35d3: `s35g`), a loss to the third patrol on the old explore walk (don't wander under the alarm), town
(p35e2: LIRA MU5 learns FIREBALL: `learn FIREBALL`, the list paged with NEXT): **`mopup2`, no shortcut**.

**tactics.py:** (1) **Hold Person rescans after every pick** (the guide's diagnosis: the aim goes back to the caster;
before, only figures seen before the first pick were candidates); picks taken and nothing left: EXIT keeps them.
(2) **MOVE (Jeremy's line rule):** members in `OP_ADVANCE` (default ARN, BRAM, DORN; plan step `advance <names>|none`)
walk toward the nearest enemy (helpless first, within 8 squares, 8 idle turns at most) when nothing is in reach, and
**attack by stepping into the enemy's square** (the original's MOVE/ATTACK); figures' footprints from record +0x6C.
(3) **Bows:** a member with a readied bow and arrows shoots past melee reach; the aim is read from the right panel
(name and HP: with a missile weapon DS:0x671A doesn't follow NEXT); magic-users and leaders first; the second arrow
of the round; DELAY instead of GUARD (no GUARD with a missile weapon). (4) Fireball (the biggest bunch, nobody of
ours within 2). (5) Sleep at one lone figure twice at most. (6) A MOVE screen not asked for: Esc.

**Sokal Keep Plan 1** (`p35/sokal_p1.plan`, `sokal_direct.plan`, from Player 34's `p15h6_s6t`): the audit at the inn
(`s9a`: ELWEN and LIRA from movement 3 to 9 and 12, LIRA's Chain Mail +1 worn, DORN's Bracers, ELWEN's Shield +1, LIRA's
Short Bow +1 with BRAM's 20 Arrows +1). The level detour by Kuto's Well (Player 16's route) lost twice: the old route
never rests in the well, `s6well`/`s6pre12` hold an unconscious DORN and no spells, and Norris's band comes at 1,5.
Then straight to the door (the Lead's "try at level 3"): the rests at 8,14 and 9,5 drew undead five times (tool stops).
Detour v2/v3 (`sokal_rug.plan`, `sokal_v3.plan`: rests in the well, cures only at its bottom): **the hag's rug wants LOOK**
on 7,14 after FORCE IT ("BENEATH A RUG YOU FIND A COMPARTMENT..." YES: Banded Mail +1, Bracers AC 4, Quarter Staff +1);
Norris's band won, ELWEN C2 / LIRA F2 / DORN F2 trained, and **the army won at the first try, nobody dead** (p35k5:
`s9won`). Plan pitfalls met: `--after` skips `tactics on` written before the checkpoint; a merged header's answers can
contradict (CLIMB DOWN YES before segment 7's NO); a foreground `timeout` under 600 s kills a try (start long jobs with
`setsid nohup` and poll). **The Stage 1 reruns** (lab `p35/stage1.sh`, `stage1b.sh`): p14b3 and p15d8 (identical), p22c3
and p25j10 (new traced differences at OVR:0b95d in band fights) swapped into `match/recordings.txt`; p16a2, p24b6, p26a1
don't repeat. **The lab's `p14/q.sh` now empties the start's slots** (the stale CHRDATH*.SPC behind the POISONED pair).

## Player 34 (2026-11-20): the Stage 1 match fresh, 57 of 71 identical; NOT RUN; replay settings; Sokal's event 9 and Stojanow's west tower by hand, 5 of 5 lost each; stuck-fights.md

**The Stage 1 match** (on origin/main a8c6d64; d772b5c has the same scripts/ and content/): `match.py run -j 4` over all
71 recordings (~2.5 h, four scratch labs side by side), then the QUICK-caster family again with its replay settings:
**57 of 71 identical**, 12 game, 2 known shortcut, 0 NOT RUN (`p34/score.md` in the lab; baseline 57). By segment: every
segment identical but 2 (p14b3), 3 (p15d8), 5 (p16a2), 6 (p16d1), 8 (p17a6), 16 (p22c2, p22c3, p22c8; 3 of 6), 20
(p24b6), 22 (p25e4), 25 (p25j10), 27 (p26a1), 28 and 34 (the shortcuts).
- **match.py:** (1) **NOT RUN** (main chat 70's finding): a replay counts only if ours' log has its F2 line and
  statediff's "N differences" line; otherwise NOT RUN, never identical; each replay clears its old outputs first.
  (2) `run -j N`: N replays side by side, each in `LAB/match_w/<pid>/wK` (own game copy, proj, Godot user folder; logs/
  and match/ shared). `gate --run` takes `OP_MATCH_JOBS=N`. (3) **`match/replay.txt`**: per-recording replay settings
  (OP_MAGICAT, GBR_PLAYOUT=1), listed on the scoreboard. Combat Chat 34 found the QUICK-caster family is the replay's
  MAGIC timing (traces before Player 23 have no MAGIC lines); `magicat_all.py <run>` (run in the lab) works out each
  Alt-M's draw from the trace (Player 24's rule; fights start at each run of OVR:1efd6 draws) and gives Player 24's known
  values back (p21a3, p17a7, p19d1). With them **p17a7, p18a4, p18b7, p19d1, p20a4, p21a3, p22a1, p22a2, p22c4, p22c5,
  p22c7 identical**; p22c3 and p22c8 draw for draw to the checkpoint with one state difference each.
- **segment.py:** a `SHORTCUT win` line of the original's log becomes ours' `shortcutwin` key (main chat 70's lab key);
  p27c2 identical to 1057 and p29f2 to 801, then the hack's artefact (known shortcut, the Lead's answer).
- **New differences** (all on the main path; none needs a fix in this lane): ARN's (p22c3) and BRAM's (p25j10) affect
  0x37 POISONED power 0xFF is in the original's saves and not in ours (to combat); the wall ahead (ECL 0xC04E) after
  p16d1 and p22c2, ECL 0x4A5F after p25e4's lizard men (to main); a copper of a split (p22c8, as p15d8).
- **Route levels** for poolrad.md (the guide's request): `levels.py` reads each checkpoint's levels (three Inbox lines).

**Strategy track** (reload rule; `p34/reload.sh`; `OP_STUCK_KEYS=3000`: a hand-fought 50-figure fight takes more than
the 300 keys the stuck rule allowed, p34a1):
- **Sokal Keep event 9 by hand at level 3** (Jeremy's doorway tactic; `p34/sokal9.plan`, from `p34a1_s9door` at 9,5,
  Bless from camp, step W into 8,5, `tactics on`, horde order): **5 of 5 lost** (p34b1 4 dead with 6 enemies left; b3
  won with CEDRIC dead; b2, b4, b5 destroyed). The map puts the party in the open; the tool can't form a line or shoot
  the leaders first. To the Lead (options in stuck-fights.md).
- **Segment 28, the redo** from `p33f3_mopup1`: `s28g` and `s28p` in one try (p34c1, nobody dead). From `s28p` the
  towers are already beaten (the bugbears' fight sets both bits): so from `s28g`, **the west tower's room** (the
  5th-level fighter, aides, three ettins; `p34/seg28c.plan`): **5 of 5 lost** (p34e1, e2, e5 won with CEDRIC dead; e3,
  e4 destroyed). Two tool faults found and fixed: **the dying were never bandaged** (tactics: DONE, BANDAGE, from
  p34e4) and **an unreachable Hold Person was begun every turn** (the refusal forgotten when another member acted; now
  skipped for two turns, after p34e5).
- `docs/strategy/stuck-fights.md` (the Lead's note, Jeremy 12:44): the four stuck fights; each one's logs and saves on
  D: `.lab/stuck/<fight>/` with a README.txt.

Lab: `p34/` (reload.sh, wait.sh, rwait.sh, replays.sh, archive.sh, sheet.py, levels.py, magicat_all.py, sokal9.plan,
seg28a.plan, seg28b.plan, seg28c.plan, match_run*.out, score.md, reload.txt), `match/`, saves `p2start/p34a1_s9door`,
`p34c1_s28g`, `p34c1_s28p`; runs p34a1, p34b1-b5, p34c1, p34d1-d2, p34e1-e5.

## Player 33 (2026-11-20): saves for Jeremy; 9,1 trained and pre-buffed: 5 more lost, left out; `graveyard` reached; `campcast`; the spell sheet in the tactics; segments 11-17 in ours

- **For Jeremy** (`.lab/for-jeremy/graveyard/`, README.md): slot-H saves `s26t` (the inn before the graveyard),
  `s26g7b` (4:10 9,7, before 9,1) and `s26g7c` (trained, at 10,1); each loaded in the original and in 0.1.5 (a
  source build of 6d34e55, lab `p33/src_015`, `--keys=load=H,wait,wait,F2` and statediff: s26t 0 differences, the
  others only an item's lent effect, which ours works out from the readied item); party tables with XP per class
  (lab `p33/sheet.py <save folder>`: the CHRDAT records and items) and the bot's party for comparison.
- **BRAM's Two-Handed Sword was not readied at `s26g7b`** (seen in the original's memory, lab `p33/items.py` on a
  probe): Player 32's `ready` showed it readied before trip 7, but the Flail +1 and Shield +1 were back by `s26g7`
  (around BRAM's drain and the scroll's Restoration): all 18 of Player 32's 9,1 tries were without it.
- **Levels owed:** XP at `s26g7` allowed ARN F6, ELWEN C5, LIRA F5, DORN F5/T6; the redo's plan never visited the
  halls. `p33/seg26c.plan` (from `s26g7b`): the sword readied, LIRA a Broad Sword +1, out to town, `innwait`, the
  halls (3:0's own map, alias 3:11: **13,9 N is the arms shop**), the inn: `s26g7t`; back to 10,1: `s26g7c`.
- **New plan step `campcast <CASTER> <SPELL>[|<TARGET>]`** (plans.py CampCast, on the heal's camp screens): camp,
  MAGIC, CAST, the spell lit, CAST, CAST SPELL ON WHOM (the caster when no target); Bless and Prayer ask nobody.
  Seen working in the original: CLW in camp (to free a slot for Protection from Evil, id 6), Bless (effect 1 on all
  six), Prayer (49 on CEDRIC), Protection from Evil on BRAM (8). `picks CEDRIC PROTECTION FROM EVIL` then filled it.
- **9,1 with everything (p33c1-c5 from `s26g7c`): 5 of 5 lost** (drains or deaths within 80-160 s). **TURN was not
  offered to either cleric in p33c1** (their menus MOVE VIEW AIM USE CAST QUICK DONE), and was offered to ELWEN in
  p33c3. By the Lead's five-losses rule 9,1 was left out (`p33/seg26d.plan`: event 23 avoided on every walk; 8,2,
  event 24, the knight's tomb, is reached only through 9,1: left out too). **`graveyard` reached** (p33e1, nobody
  drained); its flags against the first run's: 4A42 1 (255 there), 4A3C 3 (6), 4A3B 12 (11), 4AF8 unset (1).
- **Tactics** (tactics.py, from docs/playbook.md's spell sheet): Hold Person before Magic Missile; no Magic Missile
  below magic-user 2 (it fires none); Slow added (no save: the strongest enemy not slowed yet, the caster's level in
  figures nearest it counted as slowed); a standing Bless (effect 1) or Prayer (49) is not cast again (p33c1 cast
  both again after the camp's); the party's effects are logged at a fight's first menu; **ten or more small enemies
  up: the horde order (Sleep first)** (p33f1: the band's 29 kobolds with Sleep last, CEDRIC dead). Checked on the
  Stojanow wall once (p33a1, from `p26c1_s28b`: lost as before, no tool fault).
- **Segment 27 under the reload rule** (`p33/seg27.plan`, Player 26's with `tactics on`): the clerk's reward as in
  the first run; `s27t` (trained); the band in 7:26 11,26: lost twice (p33f1 29 kobolds, p33f2 ten displacer beasts:
  CEDRIC dead both times).
- **Segments 11-17 in ours** (`p33/rest2.lst`, `p33/replays.txt`): see the board (Requests to combat and main).
- Lab: `p33/` (reload.sh, wait.sh: now watches only reload.txt's last line, seg26c/d.plan, seg27.plan, sheet.py,
  items.py, replays.sh, `*.cmpdraws.txt`), saves `p2start/p33c1_s26g7c`, `p33d1_s26g8`, `p33e1_graveyard`.

## Player 32 (2026-11-20): the reload rule; the graveyard redo; segments 1-17 replayed in ours on today's main

The Lead's answer to Player 31: keep the logged shortcuts for the match, the no-shortcut wins as standing work; then
during the run Jeremy's notes (board, playbook "From Jeremy"): **the reload rule**, **redo the original's full run from
before the graveyard (4:10) with it**, **TURN UNDEAD first**, the take rule, missiles from the back rank, **no more
shortcut wins, ever**.
- **The reload rule in the tools** (`OP_RELOAD=1`, plans.py `rule_state` / `reload_rule`, checked at every walking
  screen against the last checkpoint, or the run's start): a member dead (6), stoned (7), gone (8) or missing, a level
  drained (record 0x74 up or the class levels 0x96-0x9D down), INT/WIS/DEX/CON/CHA (0x11-0x15) down: the run stops with
  `RELOAD: ...`. STR is left out (a Strength spell's end). Not yet: key items, a temple's cure at a price, a Restoration
  scroll used at once (none in the packs here). Lab **`p32/reload.sh <prefix> <first> <last> <p2start> <plan> <after>
  <goal>`**: each try goes on from the last checkpoint any try reached (copied to `p2start/<run>_<cp>`); a plan's
  `tactics on` must follow every checkpoint (a resumed try skips the goals before its checkpoint: p32a2 fought on QUICK).
- **The take rule** (loot.py, with `OP_RELOAD=1`): magic items, quest items, scrolls, gems and jewellery, missiles
  (arrows, quarrels, darts, bolts) and anything else worth 100 gp or more; the rest stays.
- **tactics.py:** clerics **TURN** first when undead are on the field (once a fight each); no Sleep, Hold Person or
  Stinking Cloud at undead. **Seen:** CEDRIC and ELWEN had **no TURN** in three 4:10 fights with skeletons, TURN
  against a spectre, zombies, mummies, wights (Requests, to Combat: the code offers TURN to any cleric until it turns, so
  fights 1-3 are open in Combat's queue). (Player 32 first read TURN as not ending the turn: wrong, Combat Chat 33: it
  ends it, GAME.OVR 0x13B39; ELWEN's next menu was her next turn.) Against 4:10's mummies (trip 6) the turns cleared the way: won whole.
- **The graveyard redo** (`p32/seg26b.plan` = Player 25's with `tactics on`, from `p2start/p25k1_s26t`, `OP_MELEE=0`,
  seeds 3201xxxx): p32a1 reached `s26g5` with no drain (the original's first run lost LIRA's level by `s26g4`), then lost
  BRAM and LIRA at trip 6 (9,11, a wight and three mummies): reload; p32a4 won trip 6 (`s26g6`); trip 7 (8,8: four
  wights and 16 zombies) drained ARN, BRAM and CEDRIC (6 -> 2): reload.
- **Gear steps for the plans** (plans.py, on readyall's screens): **`ready <NAME> -<item>, +<item>`** (READY toggles
  in order), **`trade <FROM> <item>|<TO>`** (TRADE, "TRADE WITH WHOM?" SELECT), **`drop <NAME> <item>`** (DROP IT? YES),
  **`use <NAME> <item>|<TARGET>`** (a scroll: CHOOSE SPELL: CAST, "CAST SPELL ON WHOM" SELECT). `<item> +<n>` is matched
  on the record's plus: **an unidentified item shows without it** (p32b12: MACE for DORN's Mace +2, CHAIN MAIL for
  LIRA's Chain Mail +1). **Seen in the original:** a clerical scroll is USEd from the walking screen's VIEW once it is
  READY (both hands free: weapon and shield unreadied first; USE on an unreadied scroll does nothing, p32s1); the
  scroll then reads "WITH 1 SPELL" (p32s4).
- **The rule's exception, a Restoration scroll** (`OP_RESTORER=<cleric>`): a drain the scroll's Restorations cover
  (one a level) is restored at once by that cleric (weapon and shield off, the scroll on, one USE a level, then
  `OP_RESTORER_WEAPON` and the shield back on) and the run goes on; p32d1: BRAM drained a level at trip 7, restored to 6.
- **The graveyard redo's gear** (`p32/seg26b.plan` after `s26g6`): BRAM readies the council's Two-Handed Sword +1 +3
  vs undead (he had fought with a Flail +1 and a shield), CEDRIC takes DORN's Mace +2 (a plain mace did nothing to a
  wight in five rounds, p32b8; tactics.py now spares the drainers for members without a magic weapon), DORN a Long
  Sword +1, LIRA her Cloak +2 and Chain Mail +1, the Restoration scroll to CEDRIC (spare long bows dropped: full packs).
  Trip 7 (four wights and zombies at 9,5) lost 17 times (p32a4, b1-b12, c1-c4: every one a drain), then **won in
  p32d1** with the gear, fighters by hand and one level restored: **`s26g7`**. Trip 8 (9,6's trap, 9,7's spectre,
  9,1's two spectres; a spectre's hit drains two levels, so the scroll's last Restoration covers none): p32d1 stopped
  on a trap's text read as a menu (screens.py fixed); p32d2-d7 lost; a checkpoint **`s26g7b`** after 9,7 (a camp SAVE
  inside 4:10) was reached by p32d8; **9,1 then lost 18 of 18** (p32d9-d26, one to three members drained or dead within
  a minute or two each). Stopped there: asked of the Lead (Requests). Lab saves `p2start/p32d1_s26g7`,
  `p32d8_s26g7b`.
- **Segments 1-17 replayed in ours on today's main** (lab `p32/all.lst`, `p32/replays.txt`; the 54 runs from the start
  save to `s17door`): **segment 1 parts** (p13a1, 18 differences; was 0 on 8c87c86): DORN's TAKE of 3 gold at the arms
  shop is refused in ours (the start save's load word 0, POOL wraps it; the original takes it): Requests, to Combat;
  p13b6 identical to its checkpoint (42279 draws, the 4AFA-4AFF counters only); p14b3 (no trace) parts at a camp REST
  at 2:20 14,10 (the original's rest is interrupted by an encounter, ours rests on to 17:40); p14b6 **0 differences**;
  p15c5 one electrum between ARN and ELWEN after four SHAREs (no trace); p15d8 DORN one platinum more; p16a2 (no trace)
  held at a treasure screen after Sokal Keep's courtyard fight; **p17a7 identical to 5165** (Player 22: 3233), then a
  QUICK CEDRIC's spell (the original d1 at OVR:160db, ours "picks a spell" d4); **p18b7 at 990** the same family (after
  "weighs a spell" d7 = 0 the original goes to its target pick, ours picks a spell d5); **p19c2 at 5003** a fleeing goblin
  guard: the original draws d2 run steps (OVR:0b492), ours gives ARN a blow from behind. Identical (or to their
  checkpoint, statediff the 4AFA-4AFF counters only): p13b6, p14b6, p15e3, p15f4, p15f14, p15g1, p15g2, p15h6, p16b2,
  p16c1, p16c3, p16d1, p16e2, p17a2, p18a1, p18a3, p18a4, p18a5, p18b6, p19a3, p19a10, p19b1, p19b2; p17a6 the clock
  (49C7/49F0). How to read `p32/replays.txt`: "draws differ from N" with ours' count N - 1 is the checkpoint (the
  trace goes on past it). Not reached this run (stopped at the wrap-up): `p32/rest2.lst`.

## Player 31 (2026-11-19): fighters by hand (the Lead's advice); the wall 5 more lost; `valjevo6`'s stall was the timeout

The Lead's answer to Player 30 (Requests, "player (Player 30) → Lead"): fighters by hand too, attacking helpless
enemies first; casters cast before contact from the back; a corner; every magic-user's level 1 on Sleep for the king.
- **The original's screens, seen** (lab `p31/probe.sh`: q.sh without the final stop, so `OP_STOPAT` leaves DOSBox up):
  a fighter's AIM opens on himself (RANGE = 0) and offers **TARGET only for figures in reach** (RANGE = 1 for a melee
  weapon; NEXT steps through the aim list as for spells); the right panel shows name, HITPOINTS, AC, no status; **DONE
  opens GUARD DELAY QUIT SPEED EXIT**.
- **A figure's standing effects** are the far pointer at **record +0x7F** (9-byte entries: type, minutes u16, power,
  ?, next far pointer at +5; ai-business-ideas research/pool-of-radiance-formats.md "Standing effects"): seen in the
  wall fight, DORN 5A 61 1A 2F (dwarf), ELWEN 7C (half-elf), LIRA 6B (elf), ARN and BRAM 37 (poisoned). tactics.py
  `effects()`, `helpless()`: types 0x33 0x34 0x35 0x1F (snake charm, Hold, Sleep, Stinking Cloud's helpless).
- **tactics.py, fighters by hand** (`OP_MELEE=0` gives Player 30's QUICK back): a member with nothing to cast AIMs, scans
  the list once for the figures TARGET takes and attacks the best: helpless first, then the enemy magic-users, then the
  weakest; nothing within 2 squares (a large figure's cell is its corner): DONE, GUARD (up to 8 turns, then QUICK).
  Hold Person's first pick must be a person (p31b2 spent picks on the ettins, which it never holds).
  **The aim list runs nearest first** (distance in half squares; 2-3 is RANGE 1), so the tool picks among those
  entries and steps NEXT straight to its choice, counting (a weapon's aim leaves DS:0xBEFD alone, p31c2; a full scan of
  the throne room's 55 entries took ~28 s a turn, p31c1).
- **The wall (2:9 7,6) by hand, fighters too: 5 more lost** (p31b2-b6 from `p26c1_s28b`, `p30/wall2.plan`; p31b1 a
  tool stop at GUARD's menu, fixed). Best p31b2: 122 of 382 HP dealt, one ettin slain, two blows at helpless ettins;
  b3-b6 dealt 41-45 each and died in 160-260 s. Seen: **an ettin starts next to the party** (p31a1's placement: 16 at
  27,10 beside BRAM 28,11), so there is no "before contact"; the casters stand in the front line and lose their begun
  Stinking Clouds to hits; the six ettins kill the party in about three rounds. Asked the Lead (more levels first).
- **`valjevo6` in ours: not a missing key.** Its key list has 2638 `wait`s (1319 s of waits alone), so segment.py's
  1500 s timeout cut ours mid-camp (the log simply ends in CEDRIC's MEMORIZE list, every cure before matching the
  original's targets and HP). Lab `p31/replays.sh` now takes `OP_SEG_TIMEOUT` from the environment; **rerun at 3200 s (1521 s): all 3024 draws
  identical, statediff 0 differences** (`p31/p29a2.cmpdraws.txt`; its "positions" and "end of fight" as README
  "Player 30" reads them). So segments 18-33 in ours: 11 identical, 5 part (Requests, to Combat).
- **The kobold king by hand: 5 of 5 lost** (p31c1, c3, c4, c6, c7 from `p23a2_s17a`, lab `p31/king3.plan`: Player 30's
  king2 with `picks` of Sleep for every magic-user's level 1; `OP_MAGIC=0 OP_TACTICS=horde`; p31c2 a tool stop, the
  aim fix above; p31c5 destroyed on the way at 7:26 11,27). At the throne room the party had 123-193 HP; 18-34 of
  the 56 slain (best c7), two to eight blows each at sleeping kobolds; **the horde holds four TROLLs** (36 HP; Sleep
  doesn't take them) that finish the party. The clerics' `picks` of cures never applied: their level-1 slots were
  already full from the save (`picks` fill free slots only). Asked the Lead again (more levels first).
- **Combat's five, rerun on dce19fd** (lab `p31/r5.lst`, `p31/replays.txt`): p25e4 now identical to 5615 (new at
  5616: a QUICK ELWEN's spell pick d6 against ours' d5); p24b6 1838, p25j10 4108, p26a1 3932, p27d3 57 as before
  (p27d3 on the build with Combat Chat 32's brawl fix). Under the request, to Combat.

## Player 30 (2026-11-19): the tactical mode (`tactics on`, tactics.py); the Stojanow wall by hand: 8 of 8 lost; `picks`; segment.py's magicat

The Lead's note (Jeremy's standing goal): beat the shortcut fights for real, the tool giving each member's orders
from the playbook instead of QUICK; after five losses in a row, ask the Lead.
- **segment.py:** `MAGIC 1 between draws a and a` gives `magicat=a` (Combat Chat 31: the Alt-M read at a turn-opening
  poll); a < b keeps a + 1. `segment.py p29d1 begin end --start=p29b2_s34h --tplog`: **all 2819 draws identical**.
- **`OP_STOPAT=<kind>,...`** (player.py): a probe stops at the first screen of that kind with DOSBox left running
  (lab `p27/k.py`, `p30/lit.py` the rows' colours, `p30/fig.py` the fight's figures and the aim list).
- **The original's fight screens, seen** (the wall from `s28p`): Space during a QUICK member's turn hands every QUICK
  party member back (GAME.OVR 0xBC26); a member's menu MOVE VIEW AIM USE CAST [TURN] QUICK DONE, the member on row 1;
  CAST: "<NAME>'S SPELLS IN MEMORY", spell names under level headers, the lit one white, opening on the last, **Home up
  one, End down one**, a long list pages (CAST NEXT [PREV] EXIT); a spell is **begun** at CAST and **goes off at a later
  turn of the caster** with its AIM (no menu); AIM:NEXT PREV MANUAL [TARGET] CENTER EXIT opens on the caster; the aim
  list is DS:0x671A (count) and 0x671B (3 bytes: the fight's figure, 1-based, distance in half squares, direction),
  the aimed entry **DS:0xBEFD - 1** (for a begun spell's aim at a later turn it can point past the list: the tool then
  reads the right panel's name and HITPOINTS); the fight's figure n is the record at the far pointer DS:0x65B9 + 4n,
  its cell DS:0x5F2B + 4(n - 1); **cleric Hold Person takes three picks** (the aim stays up after each TARGET); EXIT
  from a spell's aim asks **ABORT SPELL? YES NO**.
- **tactics.py, `tactics on|off`:** game.py presses Space at the fight's first poll; at each member's menu a caster
  gets an order (Stinking Cloud on the biggest bunch with nobody of the party in its radius 1, Prayer once, Magic
  Missile on the magic-users, Hold Person on persons only, Bless once before contact, Sleep on the aides), anyone else
  QUICK (and stays QUICK). Every menu logs `TACTICS state` (both sides' HP). Long tactical fights want
  `OP_STUCK_KEYS=3000`.
- **`picks <NAME> <spell>, ...`** (plans.py): `prepare` / `heal` memorize these first (known spells, while their level
  has a free slot), the bot's picks fill the rest.
- **The wall (2:9 7,6), tactical: 8 of 8 lost** (p30a3, c3, d1-d3 from `p27a1_s28p`, plan `p30/wall.plan`; e1-e3
  from `p26c1_s28b` with three Stinking Clouds, `p30/wall2.plan`; a1, a2, b1, b2, c1, c2 were tool stops, fixed). Best:
  **p30d2, 139 of 382 HP dealt, two ettins slain** (ELWEN's Stinking Cloud on the bunch: helpless ettins die to one
  blow); the rest 49-78 (the old best 70). What failed: the begun spells (Hold Person, Prayer) never went off for a
  caster in melee (a hit takes CAST away for the round: ours' combat_screen.gd notes GAME.OVR 0x9F46); Stinking Clouds
  in e2/e3 went off but the QUICK fighters didn't slay the helpless ettins; the six ettins (300 HP, two attacks each)
  outlast the party (~205 HP) by rounds. Asked the Lead (Requests, "player (Player 30) → Lead").

- **The kobold king's throne room (8:13 4,3), tactical** (`p30/king.plan`, `OP_TACTICS=horde`: Sleep and Stinking
  Cloud on the biggest bunch first): the door save `p28g1_s17door` has the casters' spells spent on the way (ELWEN
  and LIRA Knock only, CEDRIC Slow Poison only: every throne-room try so far was fought so); **a camp at the door
  draws KOBOLDS APPEAR AND BOMBARD YOU WITH ROCKS** (p30g1: why the plan's rest is the inn). So from the inn (`s17a`,
  `p30/king2.plan`, `picks` ELWEN and LIRA Sleep and Stinking Cloud) with **MAGIC OFF on the way** (`OP_MAGIC=0`, lab
  `p30/tries0.sh`) the casters reach the throne room with their spells: **p30h3 lost** (two Sleeps and the Hold Persons
  went off, the party whole for ~2 minutes, destroyed at ~1030 s with 37 of 56 standing); p30h1, h2 ended on a tool
  loop (a Hold Person pick of a figure already picked: the original keeps the aim up; now its spare picks go to other
  enemies in reach). Each try is ~17 minutes (the town trip and the way in).
- **The Stage 1 match, segments 17-34's final runs replayed in ours** (lab `p30/replays.sh`, `p30/replays.txt`,
  `p30/<run>.cmpdraws.txt`, on 24d141f): **identical draws** for p23b1 (`band1`, 26013 draws), p24a4 (`pyramid1`),
  p25b1 (`pyramid2`), p25d3 (`pyramid3`), p25f1 (`buccaneers0`), p25g3 (`heir`), p25q5 (`graveyard`), p28a2
  (`valjevo3`), p28i3 (`valjevo5`); their statediffs only the counters 4AFA-4AFF and the clock word 49F0 (or 0).
  cmpdraws' "end of fight" there is the original's trace without end markers, and its "positions" the original's
  extra position records (no draw between; Combat Chat 19's note). **Five part** (Requests, to Combat): p24b6 (`s20m`)
  at 1838 of 3356, p25e4 (`lizard`) at 2259 of 16975, p25j10 (`zhentil`) at 4108 of 25450, p26a1 (`mopup1`) at 3932
  of 23832, p27d3 (`mopup2`) at 57 (the tavern brawl). Segment 17 (the kobold king) has no final run (deferred);
  segments 28 (p27c2) and 34 (p29f2) end by logged shortcut, which ours can't replay (the guards' fight p29d1 matches
  all 2819 draws up to it). **p29a2 (`valjevo6`): identical to draw 3022 of 3024**, then ours
  stalls in the last camp's cures (OVR:280a2 d8s) until segment.py's 1500 s timeout, so its statediff is void: the
  replay's camp keys are the likely cause (the Player's own, open for Player 31).

## Player 29 (2026-11-19): segments 32 to `valjevo5` and 33 to `valjevo6`; the take loop skips overloaded members

Lead's answer to "player (Player 28) -> design": (a), 5:4 9,1 (the four fire giants) and the west of 5:4 deferred; for
a main-path fight that blocks the end, a tactical try first, then Q27's logged shortcut.
- **Segment 32 (`valjevo4` -> `valjevo5`) reached** by Player 28 before the outage (p28i3 from `p2start/p28i1_s32in`,
  plan `plans/p28_c34d_32_valjevo5.plan`: from `s31e` out of 5:4 by 12,15 S, the gate, 5:5 8,0, back to 5:3 13,7 E;
  5:5's 10,11 has no route from 11,7 on GEO5 block 5 and the bot's LEAVE there is text only). `p28/valjevo5.cpdiff.txt`:
  the flags against the bot's `valjevo5` differ in the deferred 5:4 events, the kobolds' and the counters.
- **Tool gap fixed (p28j1):** after the smithy fight (5:6 3,14) the 40-item pile offered every heavy item (Long Sword,
  Chain Mail, Bastard Sword, Two-Handed Sword...) to all six overloaded members, about 50 keys an item, until the
  300-key stall watchdog stopped the run. `_pick` now skips a member for an item as heavy as or heavier than one
  they refused (the refusal is the weight limit; 16 items is counted apart).
- **Segment 33 (`valjevo5` -> `valjevo6`) reached** (p28j1 to `s33in`, then p29a2 from `p2start/p28j1_s33in`, seed
  29a10002, plan `plans/p29_c34d_33_valjevo6.plan`): the smithy's smith and three fire giants (won on QUICK), the
  laundry (SLY... NICE, the disguise YES, TIE), Bane's temple (LEAVE: the fight, won), the altar (NO, NO), 0,0; nobody
  hurt at the end. `p29/valjevo6.cpdiff.txt`: the flags as at `valjevo5` (only the clock moved). The party lags the
  bot's in XP (ARN 31296 / 116460, CEDRIC 78897 / 118773) and HP (45 / 64 for ARN).

**Segment 34 (`valjevo6` -> `valjevo7`): the game won, the last two fights by logged shortcut** (plans
`plans/p29_c34d_34_valjevo7.plan` for the real tries, `plans/p29_c34d_34s_valjevo7_shortcut.plan` for the win; the bot's
"18e", full_c34d.log 46768-47113).
- p29b1 from `p2start/p29a2_valjevo6`: the town trip (`s34t`: ELWEN trained to MU 5), back by 2:9 4,0 N (`s34in`), 5:3
  by 5:6 15,12 E, the gate (`s34g`, 5:5 11,7). Stopped: no route to 4,0: a plain walk goes round every square with an
  info byte, and 5:5's 32/64 bits (patrol odds, safe rest) count; the walks now name 5:5's real events (`avoid`).
- p29b2 from `s34g`: 4,0 N (map 5 -> 4), 0,11 W (-> 3), 15,10 ... 12,15 (`s34s`), the stairs E to 5:7 5,7 (GO DOWN: NO),
  LOOK (the secret door north found at once), 5,6 N (GO UP: YES), 4,4 4,5 4,6 3,6 (`s34h`), S down: the hall at 3,8.
  **The two guards' fight (12 8th-level fighters) won** at the first try, 5 standing with 141 of 263 HP; the treasure
  (12 Rings of Protection +3, Plate Mail +2...), the vote (ATTACK x6), and Tyranthraxus destroyed the party.
- From `p2start/p29b2_s34h`: the guards **lost 4 of 4** more (p29d1-d4, under a minute each): 1 win in 5. With the
  guards by shortcut (as main's bot), **Tyranthraxus lost 5 of 5** at full HP (p29e1-e5, ~18 s each; p29f1 too, see
  below): 0 of 7 with p29b2 and p29f1. Main's bot (7 members, levels 6-7, ARN 116k XP against ours' 31k) won him for
  real with CEDRIC dead (main's `won 4ABA 254` rule).
- **`valjevo7` reached by shortcut** (p29f2, seed 29f10002, `shortcutwin 5:7 3,8 2`): both fights logged SHORTCUT,
  0x4ABA = 254, the party (nobody hurt) at 3:0 0,4 E. `p29/valjevo7.cpdiff.txt`: the flags as the bot's but the clock
  (0x4ABA agrees). **Pool's full run has reached the end in the original**, with these by shortcut: the Stojanow wall
  (2:9 7,6), the finale guards and Tyranthraxus (5:7 3,8); deferred:
  the kobold king's throne room (8:13), 5:4 9,1 and the west of 5:4.
- **Tools:** `shortcutwin <area> <x,y> <n>` (the next n fights there; game.py re-arms when the figure list after the party
  changes names: between the guards and Tyranthraxus the list never shrinks to the party, p29f1 missed the re-arm so);
  plans.py `game_won` (0x4ABA = 254): a member dead after the winning fight doesn't stop a walk or a checkpoint (main's
  `won` rule). Lab `p29/tries.sh` takes `NEED=<flag>=<v>` (a "reached" needs that in the checkpoint line: p29c1's
  counted answer `NO*1` restarted at `--after` and checkpointed on the stairs; now `answerfrom` steps).

**In ours** (on 39339c2): `segment.py p29d1 begin end --start=p29b2_s34h --tplog` (the guards' fight, lost in both):
draws identical to **802 of 2819**; at 803, after ELWEN's "weighs a spell" d7 = 0, the original draws d18 at OVR:0b1cd
(a spell pick), ours picks a melee target (d12). To Combat (Requests). p29b2 can't be lined up the same way (its trace
starts at `s34g`); in ours it too wins the guards and falls to Tyranthraxus.

## Player 28 (2026-11-19): Valjevo's gate (a tool misread); segment 30 to `valjevo3`

**The gate asked every time; the tool didn't see it.** ECL 5:3's on-move (0x9A80) runs before a step, with the square
the party stands on and the new facing (as ours, main.gd `_try_move`; main's check 24): on event 31's squares (12,7 /
12,8) facing W a bump W asks "WHAT IS THE PASSWORD?" (0xA8D0), a step onto them from the east doesn't (the on-move
sees 13,x's info byte, 0). The original draws that vertical menu **over the walking menu, whose row 24 stays**, so
the tool read "walking" and bumped on (p27k3's stop screen shows the question; p27k1-k5 all were asked). Probed with
`p28/pk.py` (keys plus DS 0x6AAD-0x6AB1 and ECL 4A64/4A66/4A6A after each). **Fixed:** screens.py reads a walking
screen with a question on row 17 and two or more items on rows 18-22, exactly one white (lit) and the rest green, as
a vmenu (a wrapped question's second row counts as an item: the distance to the answer stays right).
- **Segment 30 part d: `valjevo3` reached** (p28a2 from `p2start/p27k2_v3probe`, seed 28a20002, plan
  `plans/p27_c34d_30d_valjevo3.plan`: one bump W, GIVE, RHODIA: 5:5 11,7 W, nobody hurt). Against the bot's
  `valjevo3` (`p28/valjevo3.cpdiff.txt`): new words against `mopup2` only the clock's 49F0/49F1, the sky 49FD and
  5:5's 4AFA/4AFC/4AFF (ours' bot's 5:5 locals); 49C7 and 4A63 now agree.

**Segment 31 (`valjevo3` -> `valjevo4`): open at 5:4 9,1** (plans `plans/p28_c34d_31a..31d_valjevo4.plan`, lab
`p28/seg31a-d.plan`). The bot's order (`p12/botorder.py valjevo3 valjevo4`, full_c34d.log 41366-45135): a town trip,
5:4 (9 at 14,12, 8 at 14,9, 39 at 14,5, 69 at 14,2, 35 at 9,1, 36 at 8,0, 1 at 5,2, 34 at 5,1, 0,0), with three more town
trips and four reloads (two deaths, two wipes, shortcut restores). ECL 5:4 in `p28/ecl5_4.txt`; 5:4 is GEO5 block 4
(`map 5:4`); event numbers & 31 index the step table (bit 32 doubles the patrol odds' divisor, bit 64 a square with no
patrol and a safe rest).
- part a (p28b1 to **`s31t`**, **`s31in`**: the town as segment 30's, nobody trained; 5:3 12,0 N into 5:4 12,15 N).
- part b (p28c2-c4): the scribes and two officers at 14,12 (won; two Two-Handed Swords +2 taken), the records at 14,9
  (YES, as the bot: the patrol of six fighters, won: **`s31b`**; the walk on crossed 15,9 and read again: a death,
  p28c3; now `answerfrom ...|NO` and the walks keep off 8 and 9), KILL THE OVERSEER (the hedge maze's password),
  the armory: **`s31c`** (5:4 13,2; ~119 of 260 HP, cures spent). The giants at 9,1 then wiped p28c4.
- part c (p28d1 a death in a patrol at 13,10; p28d2): a town trip out by 12,15 S: **`s31u`**, **`s31e`** (5:4 12,15 N,
  full HP).
- part d: **the four fire giants at 9,1 (event 35, ECL 0xA2B5): 1 deathless win in 12** (p28d2, p28e1-e3, p28f1-f9; p28e3
  won and stopped on my avoid list, which then held every "32" square: fixed). Behind it: 8,0 (36, a slip of paper),
  5,2 / 5,3 (event 1: the four giants charge unless 9,1 was won, 0x4A66 bit 16), 5,1 (34, an armed man), 0,0 (nothing).
  With no alarm 9,1's giants parley (0xA38D: HAUGHTY or SLY gives the passwords, no fight; 0x4A66 bit 32), untried: it
  doesn't stop 5,2's giants. Board: "player (Player 28) -> design".
- The party against the bot's at `valjevo3`: XP ARN 22187 / 66634, BRAM 39831 / 25479, CEDRIC 69788 / 82505, ELWEN
  21204 / 13414, LIRA 11690 / 15127, DORN 12843 / 32604, and the bot's DIRTEN; HP 260 / 318.

**The Lead's item 2, the deferred fights with the fixed tool.** Sokal Keep's event 9 was won after all (Player 16: 2
deathless wins in 8 at level 3), so it needs no retry. **The kobold king's throne room again** (plan
`plans/p28_c34d_17r_kobold_retry.plan`: Player 23's segment 17 from `p2start/p23a2_s17a` with `sell gems share gear`
and the fixed `picks`): p28g1 sold every spare item and memorized CEDRIC Hold Person x4, Prayer x2, Slow Poison, ELWEN
Hold Person x4, Knock (the bot's picks); four fights on the way; at the door ARN 27/32, DORN 19/32 (cures spent).
**5 of 5 destroyed in the horde** (p28g1, p28h1-h4 from `p2start/p28g1_s17door`, seeds 28a7000n), 23-31 of 56 figures
standing at the last count (Player 23's: 16-23). **"Too hard at that level" stands.**

**Docs (the Lead's note, Jeremy 09:40):** `docs/playbook.md` (Gold Box tactics, one line each, run and tag) and
`docs/strategy/poolrad.md` (the route by segment, levels, the hard fights), seeded from Players 1-28 and the Stojanow
report.

## Player 27 (2026-11-19): the Stojanow Gate for Jeremy (videos, report, saves); `picks` at all three levels; `shortcutwin`; `sell ... gear`; segments 28 to `stojanow`, 29 to `mopup2`, 30 to Valjevo's gate

**For Jeremy** (`.lab/for-jeremy/stojanow/`: README.md, REPORT.md): two videos of the wall fight in the original at game
SPEED 3 (p27v1: p26d2 replayed from `s28b` and its seed, every draw identical; p27v2: a FLEE try, p26e1's seed,
identical to draw 1080), the report (the monsters' table, both parties, p26d2 round by round, what decided it), and
two slot-H saves at 2:9 7,10 (`s28b`; `s28p` with every slot filled), both loaded in the original and in ours (0.1.5's
6d34e55 and main 82bfafd: ours replays the fight from each draw for draw). Lab: `p27/film.sh` (a replay filmed from a log
pattern to END), `figdump.py` (read-only: every figure's record at a fight's start, then HP each second), `ledger.py`
(ours' fight log per round), `mons.py` (MONnCHA.DAX records), `botparty.py` (a bot checkpoint's party),
`loadcheck.py` (boot the original on a slot), `k.py` (keys to the running original, the screen after each),
`tries.sh` (`SEEDP=<4 hex digits>` for a prefix not ending in a hex letter).
- **Why the party loses:** numbers (six ettins, 50 HP, AC 3, THAC0 10, two blows 2d8 / 3d6; two level-6 mages with
  Magic Missile 3d4+3; two aides; 382 HP against ~205): p26d2 dealt 70 and lost in 5 rounds. Main's bot's stronger
  party lost it twice in ours too.
- **`OP_KEYDELAY=<s>`** (game.py): a pause before each key, for films a person watches; `OP_SPEED=3` is the game's
  speed. The Alt-M (OP_MAGIC) isn't paused, so a film can meet MAGIC at another moment than the try did (p27v2).

**Tool fault found: `prepare` filled only level-1 slots** (plans.py `picks`, since Player 13/15; main's bot.gd `PICKS`
covers levels 1-3: Hold Person, Prayer; Knock / Stinking Cloud / Mirror Image; Fireball / Haste / Lightning Bolt; and
one Slow Poison kept in the party, Chat 31). So from about Sokal Keep on the original's casters went into every fight
with their level-2 and level-3 slots empty (at the gate CEDRIC 5 + 3, ELWEN 5 + 2 cleric and 2 magic-user, LIRA 1),
where the bot's were full. **Fixed:** `picks(m, M)` mirrors `_pick_spells` (cleric levels 1-3, then magic-user 1-3,
cycling the known picks; Slow Poison first in the first free cleric level-2 slot when nobody has one). Checked on the
gate: p27a1 memorized CEDRIC Slow Poison, Hold Person x4, Prayer x3; ELWEN Hold Person x5, Prayer x2, Knock, Stinking
Cloud; LIRA Knock (**`s28p`**). It didn't save the gate (p27a1, p27b1, p27b2 wiped: QUICK aimed Hold Person at the
large ettins, never cast Prayer or Stinking Cloud), but every earlier deferred or lost fight (Sokal Keep's event 9,
the kobold king) was fought short of spells the bot had.

**`shortcutwin <area> <x,y>`** (plans.py, game.py `_shortcut_win`; Q27 (a), as main's bot's logged shortcut): a plan
step that arms the next fight starting with the party on that square; at the fight's first poll every figure after
the party in DS:0x5D96's list gets HP 0 (+0x11B), status dead (+0x10C), **out of the fight (+0x10D 0)**, no blows
(+0x115-0x11A) and no spells (+0x17-0x2B); logged `SHORTCUT win ...` and in the summary's findings. **HP and status
alone don't do it** (p27c1: the "dead" monsters kept their initiative and fought on; a member died): +0x10D is
START.EXE 0xBA:0x23DB's count of enemies left (ours' combat.gd notes it). p27c2: the fight over in 3 s, nobody hurt,
the party's XP for it as the bot's (each fighter +3346; the bot's +3668 with seven).

**Segment 28 (`mopup1` -> `stojanow`): reached** (plan `plans/p27_c34d_28_stojanow.plan`, lab `p27/seg28_sc.plan`; run
p27c2 from `p2start/p27a1_s28p`, `--after=s28p`, seed 27c10002): back in to 7,6 (FLEE, the fight comes), the shortcut
win (**`s28w`**), YOU HAVE TAKEN THE GATE (0x4AB9 = 254, 0x4A77 = 127, as the bot's), the bot's tour (7,8 7,9 7,10 6,10
2,12 4,14 4,5 11,5 0,0, the guard rooms up and down at 4,5 and 11,5): **`stojanow`** (2:9 11,5 N, nobody dead).
- Against the bot's `stojanow` (`p27/stojanow.cpdiff.txt`): the gate's flags agree; new against `mopup1` only the clock's
  words (0x49CC, 0x49F0, 0x4A62/63, the alarm's time) and 0x4A34 now agrees.
- **The mages' two rings were left** (the bot took them): every member carries 16 items, the tool's take rule finds
  no room.

**Second tool gap: spare gear never sold.** Main's bot sells "spare gear" at every town trip's shop (bot.gd: not
readied, not a keeper, not the member's missile kit, price 2 or more: `m.items.erase`, half price); the Player's
`sell gems` sold only gems, so by `stojanow` every member carried 16 items (Long Bows and Chain Mail from Podol on):
**encumbrance 4085, MOVEMENT 3** on ARN's sheet (the whole party moved 3 in fights, the wall's included), loot and
the clerk's coins left behind ("treasure left", p27d1). **New: `sell gems [share] gear`** (plans.py `spare_gear`,
`_sell_gear`): after the gems, each member's spare gear sold at the shop, VIEW, ITEMS, the item lit, SELL, YES (the
light stays on the next row; an item offered twice and kept is left); missile kit from the ITEMS file (+13 class
flags against the record's +0xB0, +14 launcher 0x08 / thrown 0x10; ammunition types 28 and 73). Probed in the shop
from `mopup2` (p27e1-e3: 37 items sold). Also: the camp's spell lists are read on rows 4-22 (CEDRIC's three levels
put the light below row 17: p27d2 stopped at "no single lit spell").

**Segment 29 (`stojanow` -> `mopup2`): reached** (plan `plans/p27_c34d_29_mopup2.plan`, lab `p27/seg29b.plan`; run
p27d3 from `p2start/p27c2_stojanow`, seed 27d10003): main's "town" (out by 4,15 S, 1:18 0,4 W, the band's western
edge LEAVE, 12,27 and a step E: BOAT; the temple of Tyr, the inn), **one extra shop visit, gear only, before City
Hall** (lane decision: the packs the old tool filled; 50 items sold in the two visits), City Hall twice (the gate's
reward, Urslingen at 5,7), the shop (gems, gear, the pile shared), the halls (ARN 4, ELWEN 5/5/4, LIRA 4/3, DORN 4/4;
the bot's BRAM, ELWEN, LIRA), the inn: **`mopup2`** (3:0 4,12 S, nobody hurt). The bot's "mopup" had nothing to do.
p27d1 (without gear) reached it too but left the clerk's coins; p27d2 stopped at the cure's list (above).
- Against the bot's `mopup2` (`p27/mopup2.cpdiff.txt`): 34 words, fewer than at `stojanow` (the clock and the save's
  own words now agree); no new one.

**Segment 30 (`mopup2` -> `valjevo3`, Valjevo Castle 5:3): to the gate, not through it** (plans
`plans/p27_c34d_30a..30d_valjevo3.plan`, lab `p27/seg30a-d.plan`). Main's "log 18": its answers (one word of each
menu: RELEASE, SNEAK, AMBUSH, LET, GIVE; the password typed, `type:RHODIA`), "travel 5:3" (3:0 0,4 W, 2:20, 8:29,
1:18 11,0 N, 2:9 4,0 N, 5:6 15,12 E), and its explore with its two town trips:
- part a (p27f1 to **`s30in`**, p27f2): event 44 at 7,14 (the giants putting on their armour: the bot's FLEE, the
  fight comes: 8 hill giants beaten, nobody dead): **`s30a`**.
- part b (p27g2 to **`s30t`**, the training trip: ARN 5, BRAM 6, LIRA 4/4, DORN 4/5; p27j1 from it): 45, 75, 14 (two
  hill giants), 52, 50 (the prisoner: RELEASE, YES), 49: **`s30b`**. p27g4 and p27h1 were wiped by **camps at 12,12
  interrupted three times**: main's rest rule there is `rest 5:3 inn-while 4A64 1` (the alarm; ours reads 14-15), so
  the bot never camps in 5:3, it only casts its memorized cures and rests at the inn (its trips). The plans now use
  `norest` and `cure` inside 5:3.
- part c (p27k1 to **`s30c`**, **`s30d`**, **`s30u`**): 47 at 14,8, the re-explore (49, 50, 14, 52, 42, 75, 44, 45),
  31 at 12,7, the second town trip. **None of the bot's fights there came** (its three at 14,8, the patrol of 14 hill
  giants, the six fighters at 12,7: patrols, 17% a step while the alarm holds, ECL 5:3).
- **The gate (5:3 12,7 / 12,8 W, ECL 5:3 0x9AC7 -> 0xA8A0: the password, then Cadorna's slip, RHODIA): open.** Ours'
  bot got the question walking to event 22 at 11,7. In the original the step W from 12,7 is refused with no question
  (p27k1, p27k2; the GEO has door type 3 west of 12,7 and 12,8); **once, in a probe (p27e4, `p27/k.py` keys one
  process each), a bump W from 12,8 asked it**, but the tool's same moves didn't (p27k3, p27k4; p27k5 with
  `OP_KEYDELAY=2`); no dice are drawn at the bumps. Start for Player 28: `p2start/p27k2_v3probe` (5:3 12,7 W, after
  part c; its index name `valjevo3` is that, not the bot's, which is through the gate in 5:5 11,7 W).

## Player 26 (2026-11-19): segment 27 to `mopup1`; segment 28 blocked at the Stojanow Gate (6 of 6 lost); `restuntil`; 0x4A99 is the clerk's

**Segment 27 (`graveyard` -> `mopup1`): reached, first try** (plan `plans/p26_c34d_27_mopup1.plan`, lab `p26/seg27.plan`;
run p26a1 from `p2start/p25q5_graveyard`, seed 26a10001): main's bot's "town" (City Hall twice, the arms shop, the
halls: ARN 2 -> 3, ELWEN 4 -> 5, LIRA 2/2 -> 3/3, DORN 3/3 -> 3/4; the inn: **`s27t`**), then its "mopup": 2:20 (the
bot's rest; events 13 at 0,5 and 15 at 3,10, done long ago in both runs, 0x4AD6 / 0x4AD0 = 255: only the walk), out by
0,11 W, 8:29, 1:18 11,15 S into 4:2 (the bot's walk to 0,4 W; event 18 left as the bot's: "4 Hold Person ahead"; the
bot's two orc fights didn't come), 7:26 to 12,12 and a step N (two band fights won, as the bot's two lizard men),
the nomad camp ENTER, 7:17's rest: **`mopup1`** (7:17 1,14 E, the bot's square; nobody dead).
- Against the bot's `mopup1` (`p26/mopup1.cpdiff.txt`): fewer than at `graveyard` (0x4A00, 0x4A07, 0x4A16, 0x4A17, 0x4A1B,
  0x4A92, 0x4A93 and the place words now agree); new only 0x4A34 (Podol's fight counter, as at `buccaneers0`) and 0x4AFA-0x4AFF (the
  save's own words). **0x4A99 now agrees (254 in both).**
- **0x4A99 is not a difference** (Player 25's request to main, withdrawn): the clerk's listing writes 254 at every visit
  that lists "LORD URSLINGEN WISHES URGENTLY TO SPEAK WITH YOU" (ECL 3:8 0xAE9E: until the Stojanow gate is taken,
  0x4AB9 >= 254), after Urslingen's own 255 (0xB292). The original's party read 255 at `graveyard` because its last
  clerk visit came before Urslingen; at `s27t` (two clerk visits after) it reads 254, as the bot's.

**Segment 28 (`mopup1` -> `stojanow`): blocked at the Stojanow Gate** (plan `plans/p26_c34d_28_stojanow.plan`, lab
`p26/seg28.plan`; runs p26b1-b6 from `p2start/p26a1_mopup1`, p26c1 from `p26b6_s28g`, p26d1-d2 and p26e1-e5 from
`p26c1_s28b`). Main's "log 17" in the bot's order: 7:17 0,14 W (BACK INTO THE WILDERNESS: YES; the camp LEAVE), the
band to 11,27 and a step S onto 11,28 (WHICH ENTRANCE: NORTH, Podol's north gate), 1:18 4,0 N into 2:9 (4,15 N),
**`restuntil 8`**, a step N onto 4,14 (the trader: PARLAY, YES, the wagon for 250 gold), 7,13, 7,12 and a step N (the
toll: 15 gold; through to 8,5): **`s28g`**; the bot's explore: 11,5, 4,5, 0,0 (the guard rooms, quiet before the
alarm), down the gate passage 7,6-7,9, 7,10 (THE BUGBEARS: ATTACK, the plan's answer: 16 bugbears; p26b6 lost a member,
p26c1 won), `prepare`: **`s28b`** (ARN L3 32 HP, BRAM L5 50, CEDRIC L6 42, ELWEN L5/4/4 36, LIRA L3/3 22, DORN L3/4 30).
Then 6,10, 2,12, 4,14 and back in: at 7,6 **"A GROUP OF MONSTERS IS WAITING ON THE OTHER SIDE OF THE WALL"** (ECL 2:9
0xB081, once the bugbears at the gate are fought, 0x4A77 bit 16: monsters 24 x2, 53 x2, 71 x6; 16 figures, ~580 HP
against the party's ~210): **the party destroyed 6 of 6** (p26d2 with COMBAT, p26e1-e5 with the bot's FLEE, its odds
0.03: the fight comes anyway). Main's bot's stronger party (seven members, ARN L6 55 HP, DIRTEN) lost the same fight
twice in ours and **took the gate by its logged shortcut win** (full_c34d.log: "the fight that beat the party will be
won by shortcut: 2:9 7,6"); c34d's party in the original was destroyed there too (Player 9, `p9_mu1T`). Everything
after (`stojanow`'s "YOU HAVE TAKEN THE GATE!", 0x4AB9 = 254; Valjevo, the castle, the finale) needs the gate:
**design question** (board Requests, "player (Player 26) → design").
- New plan line **`restuntil <hour>`** (plans.py; main's bot's "restuntil"): camp and rest (hour - now) mod 24 hours,
  an interruption fought out and not rested again. The trader drives up only before hour 14, once a visit, without
  the wagon (ECL 2:9 0xADAA: 0x49C9 < 14, 0x4A77 bit 64 clear, 0x4A00 = 0).
- **The trader's menu screen shows only COMBAT WAIT FLEE PARLAY** (his words are on the screen before): the default
  COMBAT kills him and takes the wagon (p26b5, 0xB056, no gold paid); the plan's `answerfrom COMBAT WAIT FLEE
  PARLAY|PARLAY` around the step buys it as the bot did.
- **A walk without `avoid` walks round every event square** (Player 13's rule), so in 2:9 the south yard is cut off
  from the gate passage by event 4's squares (2,12, 4,12, 7,13, 12,12) and the passage's own events: the way back in
  is `walk 11,5 avoid 3,64,65,66` (p26c1, p26d1 stopped at "no route").
- **Two DOSBoxes for a moment** (p26b5, p26b6): p26b5 went on past `s28g` (a run goes to its plan's end) and was
  still running when p26b6 started; p26b5 stopped at 04:28:18 as p26b6's began (its log ends without an END) and
  p26b6 ran alone: kept. Before a new run: `grep -a " END " logs/<last run>.log`. The first p26e loop reused p26c's
  seeds (stopped at once): `p26/tries.sh` now gives each prefix its own seeds (26 <letter> 1 <n>).

Lab: `p26/` (seg27.plan, seg28.plan, `ecl2_9.txt`, `ecl2_20.txt`, `mopup1.cpdiff.txt`, tries.sh, tries.txt, `*.q.out`),
saves `p2start/p25q5_graveyard`, `p26a1_mopup1`, `p26b6_s28g`, `p26c1_s28b` (and `.lab/player/saves/p26*`).

## Player 25 (2026-11-18): segments 20 to `pyramid2`, 21 to `pyramid3`, 22 to `lizard`, 23 to `buccaneers0`, 24 to `heir`, 25 to `zhentil`, 26 to `graveyard`; `templecure`; `nocast`; 0x4A8C

**Segment 20, second part (`s20m` -> `pyramid2`)** (plan `plans/p25_c34d_20b_pyramid2.plan`, lab `p25/seg20b.plan`; runs
p25a1-a3 from `p2start/p24b6_s20m` and `p25a1_s20r`, p25b1 from `p25a3_s20t`): `heal` at 7:23 4,1 (**`s20r`**), the dial
(5,0: NO), a step E onto 6,0 (event 16, the dial on BLUE: the flash to 7:22 15,8 E), up 7:22's east corridor to 15,0
and a step N (the secret door is known, 0x4A4B bit 0): AS YOU LEAVE ... RECOVER (0x4AA2 = 255, the river clean;
its key is HIT <RETURN>, not PRESS BUTTON), the pyramid's menu GO BACK (the band's 6,14), 8,14, 8,29 and a step W onto
7,29 (TAKE BOAT: the temple of Tyr), the inn (**`s20t`**); the way back as segment 19 (1:18, 7:26 by the river's west
side, the rowboat at 6,14, ENTER: 7:22 15,0 S); down the corridor, a step W onto 14,8 (event 15: the flash to 5,11),
13,13, **the secret door 13,14 E** (events 7/11, 0x4A4B bit 6, the bot's; `bumps 30`), up column 14 and a step N onto
14,9 (event 16: the flash to 0,0), 6,0: **`pyramid2`** (7:22 6,0 W, p25b1, nobody hurt).
- **7:22's flashes are fixed, not random** (ECL 7:22 0x992D, the table at 0x9955: x 5 1 8 9 0 1 8 11 15 12, y 11 10 14 8
  0 3 6 1 7 15): 14,8 -> 5,11; 14,9 -> 0,0; a FLEE from a room's fight -> one of three squares in the same half
  (RANDOM 3, +4 north of row 8). The pyramid is two halves (rows 0-7, 8-15) joined only by the flashes; its secret doors
  are walls the GEO marks as doors, held shut by the on-move script (0x9B26) until their bit in 0x4A4B is set; each
  entry to a door square rolls each member's search (1 in 5 without SEARCH, 2 in 5 for elves and half-elves).
- **Lane decision:** the bot's 7:22 wanderings after the teleporter (its route finder in the flashes, back into 7:23
  by 6,1 and out by its rocks) are left out: the corridor 15,8 -> 15,0 is the way out.
- p25a1 stopped at AS YOU LEAVE (the key's wording), p25a2 at GO BACK (an `answerfrom` before `--after`'s checkpoint
  is skipped: plain `answer` now); **p25a3 destroyed on the band** at 7:26 5,21 (a 51-figure encounter after two
  fights won at 5,27 and 5,26); p25a4-a8 never ran (a 9-digit seed: `--seed` is hex, 8 digits at most); p25b1 from
  `s20t` reached `pyramid2`.
- Against the bot's `pyramid2` (`p25/pyramid2.cpdiff.txt`): the pyramid's flags agree (0x4A4B, 0x4AA2, 0x4A9A); new only
  0x4A4C / 0x4A4E (which of 7:22's room fights were met: the bot met more), 0x4A4D (the rocks' bit, below) and 0x4A51
  bit 5 (7:23's notebook: SEARCH on, segment 20a).

**Segment 21 (`pyramid2` -> `pyramid2b` -> `pyramid3`)** (plan `plans/p25_c34d_21_pyramid3.plan`, lab `p25/seg21.plan`;
runs p25c1-c5 from `p2start/p25b1_pyramid2`, p25d1-d3 from `p25c5_s21b`): 7,1 and a step W onto 6,1 (event 17: the
flash to 7:23 0,12; 6,0 and 6,1 are walled apart), `heal` (**`s21a`**), 14,12 and a step E onto the rocks (15,12): MOVE
ON: **`pyramid2b`** (7:22 15,7 E); then 7:22's events in the bot's order: 15,15, 14,8 (to 5,11), 5,10, 4,10, 1,12,
1,13 (**`s21b`**), 13,14, 14,14, 13,15 (the priest: COMBAT, as the bot's), 14,10 and a step N (to 0,0), 7,1 and a
step W: **`pyramid3`** (7:23 0,12 N, p25d3, nobody dead).
- **The rocks:** MOVE ON's square depends on 0x4A4D bit 0 *after* THROW A ROCK toggles it (ECL 7:23 0x9C9D: bit set ->
  7:22 15,7 (0x9E08), clear -> 7:23's table, the room's next square). The original's party came here with bit 0 set
  (segment 20a's three rooms each threw once and moved on once: net no change), the bot's with it clear (its 7:22
  wanderings crossed 7:22's rocks). **Lane decision: MOVE ON without the bot's throw**, which lands where the bot's
  THROW + MOVE ON did (7:22's corridor). The bot's re-tour of 7:23's done events (each guarded by its 0x4A51 bit) is
  crossed on the walk, not toured.
- 7:22's room fights are strong for this party (ARN 3/32 HP; the bot's ARN 4/43): **p25c5 destroyed** at 12,15 (a
  fight left ARN down, then the heal's camp rests were interrupted twice: 7:22 rolls a fight on rest); **p25d2
  destroyed** at 11,13 (three fighters, THE LEADER WAVES AND CALLS TO YOU: COMBAT as the bot's rule); `norest` from
  `s21b` on (cures only in 7:22, as on the bands). p25c1-c4: plan faults (the plan file, a step into a wall, a random
  fight that ended the teleporter's step before it was taken), fixed.
- Against the bot's `pyramid3` (`p25/pyramid3.cpdiff.txt`): 0x4A4B 77 against the bot's 79 (bit 1: the door at 15,15,
  whose search roll failed for ours), 0x4A4C / 0x4A4E (the rooms' fights), the rest as at `pyramid2`.

**Segment 22 (`pyramid3` -> `lizard`)** (plan `plans/p25_c34d_22_lizard.plan`, lab `p25/seg22.plan`; runs p25e1-e4 from
`p2start/p25d3_pyramid3`, `p25e1_s22a`, `p25e3_s22c`): `heal` (**`s22a`**), 14,12 and a step E onto the rocks: THROW, MOVE
ON (bit 0 was clear after segment 21: 7:22 15,7), the corridor, 15,0 N, GO BACK, the boat (7:26 7,29), the inn
(**`s22b`**); City Hall three times (the river's reward), the arms shop (gems sold, shared), the halls (ARN, BRAM,
CEDRIC, ELWEN, LIRA, DORN trained where they could: ARN 32 -> 46 HP), the inn (**`s22t`**); 3:0, 2:20, 8:29, 1:18, the
band's west edge, 11,20, 15,20 E, 8:27 3,9, 11,9 and a step N (RUINED CASTLE: ENTER; 8:16 8,14 N, **`s22c`**); 8:16's
events in the bot's order with `avoid 99` (15 5 8, prepare, 10 6 7 4 9 the stairs NO, **`s22d`**, 3 the giant lizards,
prepare, 2 16 1 the lizard men, 13 12 11 14): **`lizard`** (8:16 1,15 S, p25e4, nobody dead; 3 fights).
- **8:16's init sets 0x49E5 (the anti-magic shell): the original's CAST in camp does nothing** (p25e3: the heal's
  CAST pressed 20 times, DORN at 0 HP). New plan line **`nocast [off]`** (plans.py): the goals after it heal by rests
  only (`cure` does nothing; `heal`, `prepare` and a walk's stop rest). p25e4 healed DORN from 0 in 54 days of rests,
  none interrupted. Ours has the shell (main chat 23, Combat Chat 2); main's bot's 32 camp casts in 8:16 in c34d's log
  were not checked further (its party's QUICK casters' Sleeps in fights are the original's too: 0xB105 has no test).
- **0x4A8C is set by the clerk, not by the kobold king** (ECL 3:8 0xAC9A: listing "THE HEIR TO THE HOUSE OF BIVANT MUST
  BE RESCUED" writes 0x4A8C = 255 once 0x4AA7 = 255 and 0x4AA9 = 0): p25e3's clerk listed it, so **the Buccaneers' base
  is open to the original's party** (`lizard`: 0x4A8C agrees with the bot's). Design's question (Player 23) updated.
- **Cadorna's second summons waits**: the clerk lists three offers at most (0x4A05 > 2 ends the list, 0xA845): ours'
  three are the kobolds (0x4AB6: the deferred king), the lizard men (0x4AB5) and Bivant, so "LORD CADORNA HAS A
  DELICATE DIPLOMATIC MISSION" (0x4A98 = 254) didn't fit; the bot's (kobolds done) listed it. The plan's step S into
  5,6 met YOUR PRESENCE IS NOT AUTHORIZED. It should fit at the next town trip (the lizard men's offer gone).
- p25e1/p25e2 stopped at the rocks: the plan's answer block was cut short (a slice to the first of two `HEAL VIEW POOL`
  answers; segment 21's plan too, rebuilt).
- Against the bot's `lizard` (`p25/lizard.cpdiff.txt`): new beside `pyramid3`'s only 0x4A98 (above) and 0x4A5F (a kill
  counter, ECL 8:16 0x99F6); 0x4A8C now agrees.

**Segment 23 (`lizard` -> `buccaneers0`)** (plan `plans/p25_c34d_23_buccaneers0.plan`, lab `p25/seg23.plan`; run p25f1
from `p2start/p25e4_lizard`, the first try): 8,15 and a step S (the drawbridge; the castle's question LEAVE), 8:27 to
9,28 and a step S (the boat), the inn (**`s23a`**), City Hall twice, the arms shop, the halls, the inn (**`s23t`**);
2:20 (prepare), 8:29, 1:18, 7:26 (the river clean now: 11,20, 2,20) and a step W into 6:25 (**`s23b`**), 12,30 and a
step S onto 12,31 (the Buccaneers' base: ENTER): **`buccaneers0`** (6:1 8,10 S). One band fight (displacer beasts:
FLEE, the plan's old answer; the bot fought them). Against the bot's `buccaneers0`: new beside `lizard`'s only 0x4A34
(Podol Plaza's fight counter, ECL 1:18: the bot met a fight crossing it).

**Segment 24 (`buccaneers0` -> `heir`)** (plan `plans/p25_c34d_24_heir.plan`, lab `p25/seg24.plan`; runs p25g1-g3 from
`p2start/p25f1_buccaneers0`, `p25g2_s24a`): 6:1 in the bot's order, event 5 left out (the bot's odds): 6,10, 7,11 (the
captain's guards: LEAVE), 7,6 (the merchant at the pen: PUNCH MERCHANT, the bot's first item; the fight won at 6,9),
6,6 (the pen's gate: LEAVE), 12,5, 11,6 (RELEASE ANIMALS), 7,0, 6,0 (a tower: LEAVE), 5,2, 2,11 (**`s24a`**); then the
bot's tours to 11,6 and 7,7 (the pen's gate unguarded now: PICK, BASH; GET HIM): **`heir`** (6:1 7,6 N, p25g3).
Against the bot's `heir`: new beside `buccaneers0`'s only 0x4A05 (the clerk's counter) and 0x4A19 (a saved band square).
- p25g1 stopped at 6,7 (event 12, inside the pen: no route, as the bot's own "no route from (8, 6)"; dropped). p25g2
  stopped at the tour to 7,7: **a step the square's script turned back stays refused for the whole run** (the pen's
  gate while guarded), so after the stampede the walker found no way in; a new run from `s24a` (p25g3) went in.

**Segment 25 (`buccaneers` -> `zhentil`)** (the bot's `buccaneers` is its `heir`: nothing between; plan
`plans/p25_c34d_25_zhentil.plan`, lab `p25/seg25.plan`; runs p25h1-h2 from `p2start/p25g3_heir`, p25j* from
`p25h2_s25b`): out of 6:1 by its gate (7,0 N), 6:25 12,20, 15,20 E, 7:26 7,20, 7,28 and a step S (the boat), the inn
(**`s25a`**); City Hall twice, each visit with a step S into Cadorna's chambers (5,6), the shop, the halls, the inn
(**`s25t`**); 2:20, 8:29, 1:18, 7:26 11,20, 2,20 W into 6:25 (**`s25b`**), 3,30, 3,31, `prepare`, a step S onto 3,32 (the
riders: ARE YOU THE DIPLOMATIC ENVOYS: YES), 6:28 (**`s25c`**, `norest`: main's `rest 6:28 none`), the tours to 6,0 and
5,0 (the dinner: CITY OLD TROUBLE DON'T TALK, MAGIC MENTION POOL, POLITICS DON'T KNOW; SLEEP WITH A WATCH; the night's
two fights), `cure`: **`zhentil`** (6:28 5,0 E).
- **The heir's escape** (ECL 6:1 0x9A64): with the boy, each step adds 1 to 0x4A19 and a d11 (+1 while the animals
  run) at or under it brings the next wave (0x4A1A: 20 guards; the alarm, 30 and 4; 40 and 4; then the captain:
  "YOU MAY RANSOM YOURSELVES OR DIE", SURRENDER (robbed: ROB 1, 75, 50; the rescue kept, 0x4AA9 = 128) or ATTACK (the
  captain, 15 and 40: a win captures the fort, 0x4A8B = 255)). The bot's dice let it walk out unseen; p25h1 met all
  three waves and stopped at the captain (no answer); **lane decision: SURRENDER** (main's bot takes the choice that
  isn't an attack: "LEAVE rather than ATTACK"). p25h2 met two waves and walked out.
- **Cadorna's summons came at this trip** (the heir rescued, Bivant's offer is gone from the clerk's three): 0x4A98
  254, his chambers, the packet (0x4A98 = 255), which 6:25's riders (3,32, ECL 6:25 0x9E4C) need.
- **A member dead after a fight now stops the run wherever it happens** (plans.py: after a walk's fight, after the
  fight that interrupts a rest, at the inn's camp): p25h2's BRAM died in a band fight in 6:25 after `s25b`, the others
  standing well, so no heal came to look and the run went on into 6:28 with him dead (its `s25c` and `zhentil` are
  void; p25i1-i3 from that `s25c` too); p25j5's BRAM died in the fight that interrupted the band rest at 3,31 and the
  inn trip healed the rest.
- **The band rest before the riders** (3,31): p25j1's was interrupted five times; the plan now has main's bot's trip to
  the inn for an interrupted rest (an `inntrip` block: 6:25 15,20 E, the boat, the inn, back by 2:20, 8:29, 1:18,
  7:26 2,20 W), as the bot's own two inn trips here. p25j2-j4 void (two try loops ran at once).
- **p25j10 reached `zhentil`** (from `s25b`: the band rest interrupted once, the inn trip, back, the riders, the dinner,
  the night's two fights won, nobody dead). Against the bot's `zhentil` (`p25/zhentil.cpdiff.txt`): nothing new beside
  `heir`'s; 0x4A98, 0x4A34, 0x4A05 and 0x4A19 now agree.

**Segment 26 (`zhentil` -> `graveyard`): reached** (p25q5) (plans `plans/p25_c34d_26a_town.plan`, `p25_c34d_26b_graveyard.plan`;
lab `p25/seg26a.plan`, `seg26b.plan`). **Part a to `s26t`** (p25k1 from `p2start/p25j10_zhentil`): out of 6:28 by its
gate (one fight; 6:25's 3,32 made 0x4AB4 254), the boat, the inn (**`s26a`**), City Hall twice (the Zhentil reward:
0x4AB4 255, 0x4ABE 255), the arms shop, the halls, the inn: **`s26t`**. **Lord Urslingen** (3:8 5,7, event 32, ECL 3:8
0xB158) needs 0x4A99 = 254, which ours' clerk set only at the round's second visit (the first was the reward), after
the walk to 5,7: part b begins with one more visit and the walk (p25l2: the texts at 6,7). **Part b**, Valhingen
Graveyard in the bot's nine trips (4:10's rest rule is the inn; events 28 and 5 left for later as the bot's): trips
1-5 done (**`s26g1`-`s26g5`**, p25l2, from `p2start/p25k1_s26t`); p25l2 then destroyed by a band fight at 7:26 12,27;
**trip 6 (9,11: "YOU SURPRISE A FIGURE AS IT SUMMONS A WIGHT", with mummies) is where the run stands**: p25l3, p25l4,
p25n1 lost a member there (drained away or dead); p25m1 won it but ARN stayed at 14/51 through cures and 80 days of
rest: **the mummies' disease** (ours: SpecialAffects 0x32, no healing; "ROTS AWAY", status 8, when it runs its
course), which killed BRAM in p25n2's day rests at the inn.
- New plan line **`templecure <service>`** (plans.py; main's bot's `_temple_cures`): at a temple's HEAL VIEW POOL
  APPRAISE EXIT, each member selected in turn, HEAL, the service lit, HEAL; CAST CURE ANYWAY (the member doesn't need
  it): NO; PAY FOR CURE: YES. Checked in p25n7 at the temple of Tyr: CURE DISEASE bought for BRAM, CEDRIC, LIRA and
  DORN, ANYWAY for ARN and ELWEN. **NEUTRALIZE POISON is priced for anyone** (no ANYWAY: p25n7 bought ARN's), so the
  plan buys only CURE DISEASE. The trips' walk from the pier now crosses the temple (11,3) and back out (the temple's
  inside, 11,4 to 9,4, has no way out but its own squares).
- **No checkpoint with a member dead or gone** (plans.py): p25l3's `s26g6` was saved with BRAM and DORN drained away in a
  fight on a walk's last step, which no walk's check saw.
- p25l1 stopped where the walk to 13,28 crossed 13,27 (the eastern edge's BOAT): the trips now step E onto it from 12,27.
- **Trips 6-9 done:** p25o1 (from `p2start/p25l2_s26g5`) won the wight's fight and bought four CURE DISEASE at the
  temple (**`s26g6`-`s26g8`**); trip 9 (from `p2start/p25o1_s26g8`): **the tower's door (15,6, event 10)** asks DO YOU
  LEAVE after the spirits' warning (YES puts the party on 14,6; NO would fight its wights), so the walker looped
  (p25p1): the plan steps onto it once from 15,5 and walks round it after (`avoid 5,10,28`); **15,7 and 15,8 (events
  11, 12) lie behind it** (no way round; the bot's 103 LEAVEs never got in either): left out. **p25q5 reached
  `graveyard`** (3:0 4,12, the inn; nobody dead; ARN drained to 21 HP max, LIRA 16, DORN 27, as the bot's ELWEN and
  LIRA were). Against the bot's `graveyard` (`p25/graveyard.cpdiff.txt`, the bot's taken in 4:10 at 0,4): 4:10's own
  flags 0x4A39-0x4A3B and 0x4A8F-0x4A93 differ (events left out, which fights were met), 0x4A00, 0x4A16, 0x4A1B; and
  **0x4A99: the original's party 255, ours' bot 254, at `graveyard` and still at `stojanow`**: Urslingen's script
  writes 255 after its two texts (ECL 3:8 0xB292); in ours' run the texts show but the write never happened (to main).

Lab: `p25/` (seg20b.plan to seg26b.plan, `ecl3_8.txt`, `ecl8_16.txt`, tries.sh: `tries.sh <prefix> <first> <last> <p2start save> <plan> <after> <goal>`,
`ecl7_26.txt`, `*.cpdiff.txt`, `*.q.out`), saves `p2start/p24b6_s20m`, `p25a1_s20r`, `p25a3_s20t`, `p25b1_pyramid2`,
`p25c5_s21b`, `p25d3_pyramid3`, `p25e1_s22a`, `p25e3_s22c`, `p25e4_lizard`, `p25f1_buccaneers0`, `p25g2_s24a`, `p25g3_heir`, `p25h2_s25b`, `p25j10_zhentil`, `p25k1_s26t`, `p25l2_s26g5`, `p25o1_s26g8` (and `.lab/player/saves/p25*`).

## Player 24 (2026-11-18): `magicat=` settles the QUICK casters' replays; segment 19 to `pyramid1`; segment 20 to the mage

**The Alt-M replays with `magicat=`** (Combat Chat 25's request). The draw for an old trace, per fight: the last spell
weighing (OVR:0b16c) with no list (no OVR:0b1cd right after it) before the first with one, plus 2 (lab
`p24/magicat.py <trace> <fight start draw> ...`, `p24/weigh.py <trace>` lists every weighing, L = with a list).
**segment.py now sends a `magicat=<draw>` key where the walk to its fight began** (after the previous fight's end, or
at the segment's start), not at the Alt-M's place: ours' QUICK fight can play past the draw before a key sent mid-fight
arrives (p19d1: ELWEN's turn at 980 came before `magicat=958` reached ours). Ours keeps the draw
(`Combat.magic_at_draw`, static) until a computer turn reaches it. A plain `magic` (no draw known) stays where it was.
- **p21a3** (`OP_MAGICAT=928,2987,4677,6891,9608,11479,12736`, `OP_SEG_TIMEOUT=1100`: ours needs ~15 minutes, so run
  it in the background and poll): **draws identical, all 13277; 0 differences at `bane`** (was 2966).
- **p19d1** (`OP_MAGICAT=958`): **draws identical, all 2704; 0 differences at `textile`** (was 984; the reverse case was
  the key's timing too).
- **p22a1** (`OP_MAGICAT=1020,2300`; the second fight drew no list before the trace ends): identical through all of
  ours' 1279 draws to `s14a`, only the 4AFB/4AFC tail (was 943).
- **p22c5** (`OP_MAGICAT=1194`): past 1163 to **2124**, the wilderness clutter (Player 21's (a), with Combat).
- **p17a7** (on 61b091b with `GBR_PLAYOUT=1`; Combat 25's helpless shot): without `magicat` identical to 5165 (was
  3232: BRAM's bow settled), then the basilisk fight's QUICK CEDRIC (MAGIC not yet on in the original); with
  `OP_MAGICAT=968,2827,5167` (Alt-Ms in fights 1, 2 and 4; fight 3 had none): **draws identical, all 5289**, only
  the 4AFA-4AFF tail.
- p22c4 with `GBR_PLAYOUT=1`: still 1744 (the fleeing kobold leader's shot: Player 23's (b), open with Combat).

**Segment 19 (`band1` -> `pyramid1`)** (plan `plans/p24_c34d_19_pyramid1.plan`, lab `p24/seg19.plan`; runs p24a1-a4
from `p2start/p23b1_band1`, reloads from `p2start/p24a1_s19t`): 6:25 15,20 E onto 7:26, 12,27 E into the town, the inn
and `innwait` (**`s19a`**), seg18's town round (City Hall twice, sell and buy, the halls), the inn (**`s19t`**); 2:20,
8:29, 1:18, onto 7:26; round the poisoned river's west side to **6,14, the rowboat's own square** (TAKE IT TO THE
PYRAMID YES, the secret door ENTER: 7:22 15,0 S), `cure` (**`s19p`**); 15,7 and a step W onto the rocks (14,7: on a
first visit with SEARCH off, the flash into 7:23 4,15): **`pyramid1`** (7:23 4,15 N, as the bot's). No fights in
p24a4, nobody hurt. Against the bot's `pyramid1` (`p24/pyramid1.cpdiff.txt`): 86 differences, new beside `band1`'s
only the clock and coin kind 5 (the sale); the pyramid's flags agree.
- Lane decision: main's ten LOOKs at 7:22 15,0 (SEARCH on, facing N) are left out: they teach main's route finder the
  door north (0x9A0B) and cost 100 minutes; the original's party needs nothing from them here.
- **The wilderness has no map in the tools** (the band walk is greedy and stops at water): new `bandmap.py <band 6|7|8>
  [x0,y0 x1,y1] [--river-ok]` reads START.EXE's overland map (format as ours' `scripts/formats/overland_map.gd`) and
  prints the band, or a BFS route as waypoints. p24a1 stopped at 7:26 6,22 (the river, 0x4AA2 unset); p24a2 found
  6,14 is the rowboat (the plan's step N was wrong); p24a3 met RUINED HUTS (5,26 on the new route: LEAVE, main's
  bot's "only passing", c34d 26690).
- 7:22's ECL: lab `p24/ecl7_22.txt` (`tools/ecl.py dis game/ECL7.DAX 22`).

**Segment 20, first part (`pyramid1` -> `s20m`)** (plan `plans/p24_c34d_20a_mage.plan`, lab `p24/seg20a.plan`; runs
p24b1-b6 from `p2start/p24a4_pyramid1`, `p24b1_s20a`, `p24b5_s20f`): 7:23 in the bot's order: events 5, 3, 4, 18, 1, 2,
then 6 (3,13, five lizard men: **the original's reaction roll gave COMBAT WAIT FLEE ADVANCE, not the bot's "wary"
PARLAY menu**, so the party fought and won; 0x4A51 bit 1 is set either way, the parley sets nothing more:
`p24/ecl7_23.txt` 0x9E76-0x9F94; **`s20a`**), 7, 8, the rocks at 15,12 (THROW A ROCK, MOVE ON: to 11,3), **round to 13,3
and a step W onto the second rocks room** (12,3 opens only east; 11,3 only south), to 0,4, 0,3 and a step N onto the
third (to 0,0), 1,1 (the password NOKNOK), 2,1 (the fountain: MOVE QUICKLY AWAY; **`s20f`**), 4,1 (locked: PICK then
BASH; the mage and his mutated guards, 13 figures): **p24b5 destroyed, p24b6 won** (nobody dead; ARN 3/32): **`s20m`**
(7:23 4,1 E; 0x4AB3 = 254, the commission done). Left of the segment: the rest, the dial (event 26, NO), the
teleporter (event 16, 6,0) into 7:22, and the bot's 7:22 wanderings, town trip and return (c34d 30288-31048).
- **The harness and animated pictures** (`game.py`): 7:23's fountain animates while its text box waits; the two reads
  of the key polls name different callers and the screen's rows never read the same twice (the picture's rows are read
  as text), so the harness saw "busy" and stopped (p24b2-b4). Now: with the poll count moving, a known input site
  among the two callers is the wait; a known site whose text box (rows 17-24) reads the same over five reads is
  settled; and after 15 s busy, a text box asking PRESS BUTTON OR <RETURN> that reads the same twice is the menu's wait.
- 7:23's ECL: lab `p24/ecl7_23.txt`.

Lab: `p24/` (seg19.plan, `*.seg.out`, `*.cmpdraws.txt`, `pyramid1.cpdiff.txt`, `bot_band1_pyramid1.txt`,
`ecl7_22.txt`, magicat.py, weigh.py, bandmap.py, `archive.sh`), saves `p2start/p23b1_band1`, `p24a1_s19t` (and
`.lab/player/saves/p24*`); runs p24a1-a4, p24b1-b6 (`p24/tries.sh`); saves also `p2start/p24a4_pyramid1`, `p24b1_s20a`,
`p24b5_s20f`; archive `player24_lab.tar.gz`.

## Player 22 (2026-11-18): segments 14 to `kovel`, 15 to `band3`, 16 to `kobold_caves`; segments 13 and 14 in ours

**Segment 14 (`library2` -> `kovel`)** (plan `plans/p22_c34d_14_kovel.plan`, lab `p22/seg14.plan`): out of the library
by 11,0 N (the spectre: ARN drained to level 2, as the bot's), 8:29 15,11 E, 2:20 15,4 E; the clerk twice, the arms
shop (`sell gems share`), the halls, the inn (**`s14t`**); then Kovel Mansion (3:14, from the band's 13,27 NORTH, 15,4 W)
in the bot's four trips with the inn between (out by 11,0 N, the north edge LEAVE, 13,27 BOAT): events 2 1 8 14
(**`s14a`-`s14c`**) | 15 (the two thieves: chase, SOUTH; **`s14d`, `s14e`**) | 16 17 19 6 12 20 7 13 18 (**`s14f`-`s14h`**)
| 3 9 4 10 5 11: **`kovel`** (3:14 14,14 S). Runs: p22a1 (to `s14a`), p22a2 (stopped at 3,13 by a tool fault, below),
p22a3 (stopped by hand: a lock answer that couldn't match), p22a4 (to `s14g`, stopped in the inn's heal, below), p22a5
(to `kovel`). Nobody lost.
- **The original's party finds Kovel's traps; the bot's never did** (ECL 3:14 0xB3A2: `PARTY_CHECK [6BA7], 0, ...`, then
  RANDOM 99 against the second cell): event 8 (4,3), the cabinet (event 12, 3,13) and casket A (event 13). The menu
  AVOID TRAP / DISARM TRAP has no rule in main's bot (its party never saw it): the plan takes the bot's default, the
  first item (AVOID), and the bot's three-asks rule on the cabinet (EXAMINE*3, then LEAVE). So the scrolls (4A47 bit 3)
  and the casket's gems (4A46 bit 0) stay. AVOID then EXAMINE again rolls again; once (p22a2) the trap went off.
- Locks (cabinets, caskets): the bot PICKs once with the best at locks (DORN), then BREAKs: in the plan a counted
  `answerfrom <words>|PICK*1` per lock with its own words (a count is per words and choice), BREAK the standing answer.
  Words that end in `?` never match (the screen reader strips it).
- **`kovel` against the bot's:** 84 differences; new only 4A46 / 4A47 (the two untaken trap rooms) and the clock.

**Segment 15 (`kovel` -> `band3`)** (plan `plans/p22_c34d_15_band3.plan`): out to the inn (**`s15a`**), the clerk, the
shop, the halls (ARN trained to 3), the inn (**`s15t`**); 3:0 0,4 W, 2:20, 8:29, 1:18, the band's western edge LEAVE,
15,20 and the step E off it into 8:27 (3,20 E; the bot's "by 15,20 E" is the square stepped *from*: p22b1 stopped on
it, p22b2 made the step): **`band3`**. No trolls this time (a random encounter). 73 differences; new 4A00 / 4A02 (0 in
the original, set in the bot's).

**Segment 16 (`band3` -> `kobold_caves`)** (plan `plans/p22_c34d_16_kobold_caves.plan`): the boat at 8:27 9,29 (walk to
9,28, step S: a walk onto a square whose script moves the party ends in the wrong area), the temple of Tyr, the town
round (**`s16a`, `s16t`**); into the caves by 8:27 6,15 (from 6,16 step N: LARGE, then NO to DO YOU WANT TO LEAVE; the
bot's YES/LARGE loop left out); out by 8:13 10,15 (from 10,14 step S: YES), `cure`, and straight to the boat as the bot
("to the inn to rest"; a `prepare` at the cave mouth met fight after fight: p22c3). Trips: 17 (**`s16b`-`s16d`**; p22c2
lost ARN there, reloaded) | 16 6 5 4 (**`s16e`, `s16f`**) | 5 4 6 16 17 26 18 19 8 (**`s16g`-`s16i`**) | 19 4 5 6 16 17 26 18 21 8 25 (**`s16j`-`s16l`**) | 17 26 18 16 6 5 4 19 8 21 22 7 2 1 28 (**`s16m`**): **`kobold_caves`** (8:13 6,15 S). Nobody lost in the end (p22c2 ARN and p22c6 LIRA died: reloads). **Event 9 (4,3, the throne room) walked round
(`avoid 9`)**: the bot wiped there seven times and went on by logged shortcut restores; main's plan wins it by
shortcut in log 11b. Events 24 (4,2), 10 (5,1) and 20 (7,0) lie behind it (p22c7: no route round 4,3): deferred with it. On the band `cure`, not `prepare` (p22c5: the rest at 8:27 3,20 was interrupted five times). Against the bot's `kobold_caves`: 91 differences; new 4A8D 0 / 5 (the throne room's story, event 9 left), 4A01-4A18 (1 in the original), the place.

**In ours (Player 22, on 981bd33 / 44811de):**
- Segment 13: p21b6 (`s13d` -> `library2`) **0 differences, draws identical**. p21b5 (`bane` -> `s13d`) parts at draw 58:
  the arms shop's APPRAISE draws from its own generator in ours (`shop_screen.gd` `_rng`), the original's from the
  game's (GAME.OVR 0x26900 per gem, 0x26B8D and START.EXE 0x8D1D per piece of jewellery); then nobody trains in ours.
- Segment 14: p22a1 identical to 943 (the QUICK caster's spell pick, Player 21's (b)); p22a2 to 1962 (**ours kills
  Kovel's thief, the original's goes down dying and the fight plays on**: one point of HP or damage); p22a4 to 5473 (the
  cabinet's trap-find roll: ours' PARTY_CHECK cell is the party's average); p22a5 **0 differences, draws identical**.
- Segment 15: p22b1 parts at 77 (APPRAISE again).
- Segment 16: p22c3 (`s16b` -> `s16e`) identical to 1183 of 57219: at the fight after the walk out of the caves the
  original draws a d8 at GAME.OVR 0x280A2 (when DS:0x6C94 is set) before the monster colours; ours doesn't.
- p17a7 (Combat 23's note): identical to 3232; the original's BRAM readies his flail and shield during the kobolds
  (`s8b` -> `s8c`), ours keeps shooting. All to Combat and main (board, Requests "player (Player 22)").

Tools: `screens.py`: a "PRESS ANY KEY TO CONTINUE" at EXE:07cc6 (a trap's text) is an enter screen, not the wipe;
`plans.py`: the heal's MEMORIZE pages back with PREV from the last page (ELWEN's MAGIC MISSILE before SLEEP).

Lab: `p22/` (seg14.plan, seg15.plan, seg15b.plan, seg16.plan, `*.seg.out`, `*.cmpdraws.txt`, `kovel.cpdiff.txt`,
`band3.cpdiff.txt`, `kobold_caves.cpdiff.txt`, `readme_section.md`), saves `p2start/p21b6_library2`, `p22a1_s14a`, `p22a2_s14e`, `p22a4_s14g`, `p22a5_kovel`,
`p22b1_band3`, `p22b2_band3`, `p22c2_s16b`, `p22c3_s16e`, `p22c4_s16f`, `p22c5_s16i`, `p22c7_s16j` (and `.lab/player/saves/p22*`); runs
p22a1-a5, p22b1-b2, p22c1-c8; `p22/archive.sh`.

## Player 177 (2026-12-14; the run after Player 176): the altar, Daris' guards, the Ward

- Lab `~/gbr/player_lab/p177/` (p176's; ledger `p177.csv`; estimates `est_altar81.txt`, `est_daris.txt`, `est_shest.txt`).
- **The altar (8,9), HELP:** 4 drow priests (record 35 is DROW PRIEST: Hold Person, Silence x2), 5 gaze spiders, 5
  driders, **placed in contact** (priests on our front). Camp PfE x4 + Prayer; r1 NESSA DBF@group (all 5 driders and
  3 spiders dead), TOMAS Silence at (26,12) on three priests; won clean in 2 rounds. Dennia leaves with Hern ([01F5]=0).
  Pile: Bracers (type 50, +6) x4, **Elfin Chain +3 x2** (type 61), **Chain Mail +4** (type 34), Long Sword +3, bows +1.
  NESSA readied Bracers.
- **Daris' guards (7,8):** 8 driders, 4 giant spiders, 6 priests, mixed into our line; TOMAS Silence at (32,13) on
  four priests, NESSA DBF@group; won clean. Item 234 is type 46 (val 1500, TOMAS). The Ward's question: NO steps
  back (rested at (8,10): info 192 = safe), then YES.
- **Shest (the Ward):** record 7 (PET OF KALISTES, 59 HP) + 5 enormous spiders. TOMAS Silence centred one square
  east of him (himself outside); **Power Word Kill did not kill him (59 HP)**; Flame Strikes + melee did in round 2; won
  clean, [01F7]=1. Save slot H = `p177_ward` (81 (7,8)).
- **Leaving 81:** walk.py routed through (12,10) ("two armed drow", NO steps back and re-asks: it blocks the way out
  of the trial side): YES with no thief = 2 drow sorcerors (36) + 2 sorceresses (39) in contact; Silence + melee, won.
  Pile: two type-59 rings +1 (TOMAS, ALWYN). The gate (15,7) east: "Leave the Testing Grounds?" YES -> overland (13,7).
- **The overland's cliffs (block 80):** ovplan.py's route east from (13,7) hit "THE CLIFF FACE IS TOO STEEP" at
  (19,5) (terrain 7 -> 2, and 6 -> 2 at (20,1) -> (20,2)): **the way east is row 1** ((17,1) to (32,1): terrain 6/7,
  a ridge) to the Parlor's site (33,1), then (33,2) (34,3) (35,4) (36,5) to site 4 (37,6). With the Ward a drow patrol
  "sensing the Ward, do not attack"; pets of Kalistes still do (FLEE failed; 2 pets won with Silence + DBF).
- **Camp FIX heals** (the clerics' cures, then rest.py refills): rest.py alone left HP short.
- **Site 4:** a random fight at (8,0): 2 champions, 2 wizards, 6 priestesses mixed into our line, no buffs: NESSA
  held before her first cast: **restart** (ledger r1), reloaded at the door, buffed in camp, walked in again (no fight).
  **(3,1) trapdoor: Elfin Chain +4** (TOMAS: AC -3), then 8 giant spiders, won.
- **The Parlor (82), not yet done:** with the Ward, TRY TO ENTER at site 5 (1,4) -> the foyer (7,15) ("the Ward keeps
  you safe"). **Site 5's map has no REST** (camp menu without REST): rest on the overland at (33,2), one step south of
  the site. **Lost twice to the Parlor's random fight on the way to the guard room** (3 drow priests (35) + 3 priestesses
  (38): six Hold Person casters **placed in contact**, at (6,11) and (4,11)): no Protection from Evil up (the first time
  none cast; the second time cast on the overland and **gone by the fight**, ~25 game minutes and a site-5 spider
  fight later); fighters held then cut down (GARRET 129 -> 0 in one turn, once dead), NESSA held. Silence centred on a
  figure was cast (castat ok) and still the holds came. Both reloaded. **Next:** cast PfE x4 + Prayer **in the foyer**
  (camp works there) and walk the 9 steps to the guard room (3,14) at once; at a priest pack, round 1: Silence on the
  knot that holds most of them, Prayer, dispel a held fighter the same round.
- castat.py: an empty square is refused (aim at a figure: `aimto.py X Y`); twice ALWYN's castat printed "no aim (cast
  at once?)" with no spell cast (his menu had CAST); once castat left the aim open and fight.py then aimed it as the
  plan's pending HASTE ("aim HASTE foe"); an open aim followed by `k.py e` asks ABORT SPELL (YES).
- Ledger `p177.csv`: 7 won clean (altar, Daris, Shest, the 81 ambush, pets, the trapdoor's spiders, two site-5 spider
  packs), 1 round-1 restart (site 4's drow casters), 2 lost (the Parlor's priest packs). **Save: slot H =
  `pools/p177_parlor_ov`** (overland (33,2), rested, full; no buffs up).

## Player 178 (2026-12-14; the run after Player 177): the Parlor's guard room, Arta

- Lab `~/gbr/player_lab/p178/` (p177's; ledger `p178.csv`; estimates `est_guard82.txt`, `est_kitchen.txt`; `ally.txt` = STORM).
- **Foyer (7,15):** camp PfE x4 + Prayer there, walked 13 steps to (3,14) with no fight. **Guard room (tag 3):** 4 priests
  + 4 priestesses mixed into our line; Silence x2 + Hold Monsters + melee, won clean; rest there is safe (rest.py ok).
- **The random 3+3 priest pack at (3,14) right after a rest** (twice in a row: the same seed from the same rest): lost
  once with no buffs (HALDOR, GARRET down, NESSA held in round 1: **effect 52 = held**), reloaded; won clean with PfE
  + Prayer cast before stepping out. **Rule: in 82, PfE + Prayer before every walk, not only at a planned door.**
- **Delayed spells:** Silence (both clerics), Dispel and Heal often don't aim at once: the turn passes and the aim comes
  up later in the round, on another member's turn. castat.py then prints "no aim (cast at once?)" (Player 177's (z1)),
  and **fight.py's next call aims the pending spell itself at the nearest foe ("aim SILENCE foe -> foe"; a pending HEAL
  went to a foe; a pending DBF after castat's REFUSED hit HALDOR and KELVAN for 45 each)**. Also seen: NESSA's Hold
  Monsters multi-target aim left open, so castat moved its cursor (Player 175's (s)).
- **Kitchen (2,1), RESCUE:** 4 pets (2x2 figures), 6 sorcerors (75 HP), 2 gaze spiders, mixed in. Mind Blank on NESSA
  and TOMAS, PfE, Prayer, ALWYN's PfE 10' radius first. DBF at (22,10) (6 foes, none of ours), a second DBF, Silence,
  Hold Person/Monsters, melee: won clean (KELVAN 27/110 low). **[0209]=1**, journal 80; the trap door declined.
  Pile: Cloak +1, Flail +1, Banded Mail +3, a potion, rings +1 (taken); bracers and drow swords left.
- **fightx.py** (lab p178, wraps fight.py): `SPELL@AT:X,Y` aims at a square (the MANUAL cursor), and a delayed spell's
  intent is kept across calls in `pending.json`, so a Silence cast this turn lands where planned when its aim opens on
  a later turn (seen twice: both Silences on their squares, rnd82e and rnd82f). `rm pending.json` at each new fight.
- **82's random priest pack comes often** (six times this run: (3,14) x3, (0,7), (6,9), (11,8)): 5 won, 1 lost (no
  buffs). The loss and the round-1 restart (rnd82c, GARRET down while TOMAS's Silence was still pending) both had no
  PfE on the fighters. The camp at the kitchen and the corridors has no REST or FIX: cures by hand (campcast).
- `rest.py parlor.loadout` (PfE x4 per cleric) said "no free slot": the extra CLW stay memorized; rest.py doesn't drop
  spells to make room.
- **The mirror (13,6), YES: [020A]=1**, journal 2; **the throne (7,8) facing N: the key, [0207]=1.** Scrolls (5,10):
  two type-39 scrolls (NESSA) and a potion.
- Ledger `p178.csv`: 7 won clean (guard room, kitchen, 5 random packs), 1 lost (rnd82a, no buffs, reloaded), 1 round-1
  restart (rnd82c). **Save: slot H = `pools/p178_key`** (GEO 82 (7,8), the key taken, spells partly spent, PfE about
  30 left on the fighters). Other saves: `p178_guard_rested3` (the guard room, rested), `p178_arta`.
- **Next:** walk to the guard room (2,14), rest (rest.py web.loadout) and FIX; then PfE x4 + Prayer and the weapons
  room (13,2: 6 driders + 4 x 100), tag 4 (13-15,13-15: 4+4 priests, then its safe rest), then the keyed stairs (13,3)
  to GEO 84 (driders at (15,4)); the pens, the torturer; map the mazy room before stepping in; Storm's items off him
  before Kalistes.

## Player 179 (2026-12-14; the run after Player 178): the weapons room and tag 4

- Lab `~/gbr/player_lab/p179/` (p178's; ledger `p179.csv`; estimates `est_weapons82.txt`, `est_tag4.txt`, `est_rnd82a.txt`).
  fight.py's Coach 8 fix is staged but not installed: lab `fightx.py` used throughout.
- **The random pack without Silence** (the p178 save had none memorized): Hold Person failed on the drow, GARRET,
  KELVAN, ALWYN held, **STORM killed**: reloaded (rnd82a). A new seed: Hold Monsters + Flame Strike x2 + melee won.
- **fightx `SILENCE@AT:X,Y` must be a figure's square:** at an empty square the aim is REFUSED and the spell lost
  (rnd82d try 1, both Silences; a round-1 restart). Aim at a foe whose 3x3 covers the knot.
- **The weapons room (13,2)** is entered from (12,2) through the door east (walk.py 13 2; k.py Up didn't pass it):
  6 driders (36 HP) + 4 **stone spiders** (monster 100, 24 HP), placed mixed into our line (the same squares as the
  random pack's and tag 4's set-up). DBF@group at (31,11) killed the 4 spiders and a drider in round 1; won clean.
  [0205]&1 set. Taken: Elfin Chain +4 (GARRET), Light Crossbow +3 and bolts +3 x2 (KELVAN); 6 Composite Long Bows +1
  and arrows +1 left.
- **Tag 4 (13,14 from 12,14):** 4 priests + 4 priestesses, the same placement every try. Try 1 (Silence x2 at
  figures B (28,13), E (26,11), both ok): **GARRET 129 -> 0 in round 1**, then STORM dying: lost, reloaded. Part III:
  question 2's threat (eight Flame Strikes before the Silences) had no answer. **Try 2 with Resist Fire on all six**
  (+ PfE x4 + Prayer): won clean (GARRET -7). [0204]=216. Taken: darts +2 x2 and item type 48 (NESSA), type 41 +2
  (GARRET); armour type 35 +2 (350 lb) and the drow gear left. Rested there (safe): save `p179_tag4`.
- **The keyed stairs (13,3):** "try the door" YES (the key works), "take the stairs" YES: GEO 84 (13,4), "a room
  filled with gold and gems": **6 driders, 3 drow champions (37, 81 HP), 3 drow wizards (40, 77 HP)**, the champions
  and driders against our line, the wizards and a champion in a knot at the east end (34-35,13-14). DBF x2 on the
  knot, Silence x2 at figures (27,13), (29,13), melee: won with nobody down, but **the wizards' spells took NESSA to
  3/65, TOMAS 13, ALWYN 28** (RF on all). [020B]=4. Taken: four +3 items (types 21, 6, 20, 13; unidentified);
  drow +3 gear, short bows +2, bows +1 left. Heal x6 in camp; save `p179_b84`.
- **Back up to rest:** step (13,3) and back onto (13,4): "go back upstairs?" YES = 82 (13,3). A pack at (14,12) with
  no Silence: Hold Monsters x2 + Flame Strike x4 + melee won; STORM held then down to 0 (BANDAGE at a member's
  menu: unconscious, kept). Rested at tag 4 (14,13): save `p179_rest84` (all full).
- **The female pen (7,1 from 8,1; Arta's "help them"):** 4 priests, **4 drow wizards**, 2 driders, mixed in. Try 1
  (Silence x2 at H (25,12) and E (28,14), both ok; DBF; Hold Monsters at F (24,10)): the wizards first took NESSA
  to 22/65 and held ALWYN, then GARRET 124 -> 0 in one round: lost, reloaded (no door save: the walk again). Part III:
  question 4: Globe, Mirror Image and PfE 10' radius unused. **Try 2: door save, Globe of Invulnerability (NESSA),
  PfE 10' radius (both clerics), Prayer: won with nobody down, NESSA untouched.** "They agree to await Kalistes'
  death." Save `p179_pens`. Then a pack at 84 (12,4) (one Silence + Hold Monsters + Flame Strike): won clean.
- **All 82/84 set pieces and packs place the foes on the same squares around the party's fixed spots** (the
  weapons room, tag 4, the stairs, the pens and the packs): one plan's aims carry to the next.
- Ledger `p179.csv`: 11 won clean, 1 won with STORM dead (reloaded), 2 lost (tag 4, the pen; both won on the next
  try), 1 round-1 restart. **Save: slot H = `pools/p179_84b`** (84 (12,4); Silence x1 (TOMAS), DBF x2, HM x1, Heal
  x4 left; PfE and RF partly up). Other saves: `p179_pens`, `p179_pens_door`, `p179_rest84b` (tag 4 rested, buffed).
- **Next:** the torturer (12,9 from 13,9 via the door at (13,10)/(13,11); estimate `est_torturer.txt`; 32 and 39
  unread): rest first (tag 4 via the stairs (13,4)) or go with one Silence; then map the mazy room, Storm's items,
  the eggs (DESTROY) and Kalistes.

## Player 180 (2026-12-14; the run after Player 179): the torturer

- Lab `~/gbr/player_lab/p180/` (p179's; ledger `p180.csv`; estimate `est_torturer.txt` with the round-1 read).
- Rested at tag 4 (82 (14,13)): `rest.py web.loadout --full` (RF x3 per cleric = the six); save `p180_rest`. Walk
  82 (13,2) -> `down84.sh` -> 84 (13,9): no packs either way.
- **The torturer (12,9 from 13,9):** monster 32 = **OGRE** (22 HP), 39 = **DROW SORCERESS** x6 (75 HP, cleric 9 /
  MU 11: Cloud Kill, Ice Storm, Minor Globe, Lightning Bolt, Fireball). Placed mixed into our line as every 82/84 set
  piece: D/G/H west at (25,11), (25,12), (24,11) next to TOMAS (26,11); C/E/F on a diagonal (27,13), (28,14), (29,15)
  among HALDOR, KELVAN, ALWYN. Buffs at the door: RF x6, Globe + (Mirror Image) on NESSA, PfE 10' x2, Prayer, PfE x4.
  Try 1 (Silence at H (24,11) ok, Hold Monsters x2 on sorceresses: no hold, drow resistance): the west three, untouched,
  took five of us 30-60 each over two rounds; **ALWYN dead**: reloaded. Part III Q4/Q6: the west knot was not hit,
  and the round-1 condition (ALWYN 81 -> 25 before his cast) fired and was played on. **Try 2 (new seed): DBF at
  (22,11)** (the fight.py fireball area r^2 <= 10 takes all three west sorceresses and leaves TOMAS at (26,11) out),
  Silence at E (28,14), melee: **won clean**. [020C]=2. Taken: +3 items types 70 (HALDOR), 8 (GARRET), 15 (KELVAN);
  drow gear, short bows +1, arrows +1 left. The battle ended at "CONTINUE BATTLE? NO" with foes dying (fight.py
  printed "no foes left" at the combat menu). Save `p180_torturer`.
- **Storm's items can't be taken:** his ITEMS menu is READY USE DROP HALVE JOIN (no TRADE; the view menu ITEMS EXIT).
  He wears Plate +3 (type 36), Helm +3 (41), Battle Axe +3, Light Crossbow +2; they leave with him.
- **The way to the eggs steps on one mazy-room square only:** torture-room door (11,8) -> (8,8) -> (8,5) -> (6,5) ->
  **(5,5)** (the first tag-20 step: "your amulets fade in power", text only) -> (5,6) -> (3,6) -> egg (2,6).
  `walk.py X Y --avoid "7,8 5,5 6,6 6,10 5,11 8,11"` up to (6,5). Rested first at tag 4 (save `p180_rest2`).
- **Kalistes (DESTROY at (2,6): 250 XP, "no egg remains whole", then the fight), six tries, none won:** 21 foes in
  three knots: NW line on row 7 (wizards 19,7 20,7 23,7; champions 21,7 22,7; pets 15-18,6-7), east by us (Kalistes
  32-33,13-14; champions 32,11 33,12; wizards 33,11 34,12 36,14; pet 37,13), south row 18 (pets 26-29,18; wizards 30,18
  34,18; champions 31-33,18); ours at the usual block (HALDOR 28,13, GARRET 27,12, KELVAN 29,14, TOMAS 26,11, ALWYN
  30,13, NESSA 29,12, STORM 31,14). Buffs at (3,6): RF x6, Globe + Mirror Image + Mind Blank (NESSA), Mind Blank
  (TOMAS), PfE 10' x2, PfE x4, Prayer; save `p180_eggdoor`. Every try lost 150-400 HP in round 1 to the casters'
  area spells: try 1 STORM dead (NW DBF killed 3); try 2 DBF on the east knot did no damage, KELVAN and ALWYN dying;
  try 3 ALWYN 1 HP; try 4 **PWK killed Kalistes in round 1** (no rout), ALWYN dead; try 5 three members under 25%;
  try 6 ALWYN dead (TOMAS's Silence REFUSED: E had moved). 4 round-1 restarts + 2 losses: **stopped, to the Lead**
  (board Requests). Rules read in Talonius' rebuild (read only): see the Pools Inbox (*code* lines).
- **Save: slot H = `pools/p180_eggdoor`** (84 (3,6), rested, fully buffed, spells full but the buffs). Other saves:
  `p180_rest`, `p180_tdoor`, `p180_torturer`, `p180_rest2`.

## Player 181 (2026-12-14; the run after Player 180): Kalistes, five round-1 restarts

- Lab `~/gbr/player_lab/p181/` (p180's; ledger `p181.csv`). No Lead answer to Player 180's 15:10, so option (a), the
  post's cap of 5 restarts. Each try: `restore.sh p180_eggdoor`, `newseed.py`, `walk.py 2 6`, `d`, Returns x3, then
  `fightx.py PLAN --floor 0.5 --danger 0 --turns 6` (the floor at half is the round-1 condition).
- Try 1: DBF at (30,18) (south row: 3 hurt), Silence (33,12): nobody under 80% after our first five turns; played on:
  the rest of round 1 killed HALDOR and STORM. Tries 2-4: Silence (33,12) and (30,18), DBF (21,7): ALWYN 26, 44, 5
  (hit before his turn in try 3). Try 5: DBF at (35,11) on the east knot (7 foes in the area; Kalistes and 3 others
  resisted): ALWYN dead after two of our turns. To the Lead (board Requests, 15:10 addendum).
- `terrain.py` at round 1 (try 4): three knots as Player 180 found; ALWYN's (30,13) is the closest of ours to the
  east knot (3-4 squares) and to the south row's wizard (5).
- fightx: two Silences in one plan: ALWYN's aim at (30,18) went 'foe -> foe' (the nearest) in try 4; aim checks after.
- Save unchanged: slot H = `pools/p180_eggdoor`.

## Player 182 (2026-12-14; the Lead's 16:35 ruling on Kalistes): five tries, four plans, not won

- Lab `~/gbr/player_lab/p182/` (p181's; ledger `p182.csv`; estimate `est_kalistes2.txt`). `retry.sh` (DOOR=save):
  door save, new seed, walk, DESTROY, the three PRESS screens. New lab tools: `cover.py X0 X1 Y0 Y1` (each square:
  how many foes of the NW/S/E knots see it), `storm.py "OTHERS" X,Y,R` (the best Ice Storm score that catches a square,
  by the AI rule from the rebuild; walls ignored), `watch.py SECONDS` (logs every new text line of the screen's right
  panel: **the foes' turns, spell by spell**; run it in the background during a fightx call).
- What the foes do (watch logs, tries 2-5): round 1 brings ~6 Ice Storms on the block's middle (14-27 each), 3-4
  Disintegrates (pets; NESSA "unaffected" twice, then "disintegrates" in try 5), Confusion from champions, the pets'
  poison bite (move 17; "STORM IS POISONED, IS KILLED"), Kalistes' two-handed sword +4 (18-21).
- Tries: (1) hug: TOMAS Silence (33,12), ALWYN Silence (30,18), NESSA DBF (19,7) (NW: one champion dead, 3 hurt),
  fighters MELEE (GARRET's nearest went to the NW wizard): ALWYN 7, KELVAN 27, STORM 30. (2) the pocket: GARRET
  MV:31,11, DBF (36,13) (47 to a champion): ALWYN 3, then KELVAN, ALWYN down, STORM dead. (3) Hold Monsters at the
  pets: "unaffected"; TOMAS's Silence at champion E "unaffected" (the whole Silence lost); ALWYN dead in round 1.
  (4) disperse: ALWYN MV:24,16 got 3 squares; 6 storms; HALDOR, KELVAN, ALWYN down. (5) line-up for this fight
  (camp, ALTER, ORDER: HALDOR, GARRET, KELVAN, TOMAS, STORM, NESSA, ALWYN; kept as `p182_eggdoor_b`): ALWYN at
  (31,14), STORM at (30,13); DBF (28,18): a pet 84 (dead), a wizard 42; ALWYN 22 after round 1 (a storm reached his
  square, champions 13 + 14); round 2: 4 storms, NESSA disintegrated. Loss.
- A random fight (6 driders) at 84 (3,5) on a lab walk; reloaded away (not a try).
- Save: slot H = `pools/p180_eggdoor` (restored: Jeremy's line-up). To the Lead: Requests 16:58.

## Player 183 (2026-12-14; Jeremy's (d) through the Lead's 17:05): can we leave Kalistes and come back? (investigation)

- Lab `~/gbr/player_lab/p183/`: `all/bN.txt` = every Pools ECL block disassembled (`tools/ecl.py dis pdroot/ECL1.DAX N
  --pools`; Pool's opcode table gives errors on Pools blocks). Block 82 = the Parlor's script (GEO 82 and 84); block 84
  = its text block only; 80 = Kalistes' Land overland; 83 = its sites and the arrival pool; 81 = the Testing Grounds;
  18 = Limbo; 17 = the Realms overland; 64 = Dark Phlan / the Iron Wall; 65/74 = the Palace with / without Gothmenes.
- **Character record (Pools, CHRDATHn.SAV, 510 bytes):** class levels 0x151-0x157 (C D F P R M T), experience
  LongInt at 0x172 (the rebuild's TCharRecord). **THG items:** 63-byte records, name String[40] at 0, type at 46, plus
  at 50, equipped at 52. XP for a level past 11 = xp[11] + (L-11) x increment (C 675001/225000, F 750001/250000,
  R 650000/325000, M 375001/375000).
- **Training (rebuild chargen TrainingMenu, mode 0):** one level a training; XP is cut to the level after it - 1 (the
  excess is lost). Player 175's Limbo save shows it (every member at threshold - 1). At slot H all six are past that cap.
- Nothing played; slot H unchanged (`pools/p180_eggdoor`).
- **Answers** (to the Lead, board Requests 17:17; the full text):

open

## Player 184 (2026-12-14; the Lead's 17:44, Jeremy: "Invisibility: this needs tested"): Invisibility at Kalistes; the Lead's code questions; the kit

- Lab `~/gbr/player_lab/p184/` (p182's; ledger `p184.csv`). New: `rwatch.py SECONDS` (watch.py plus every HP change
  with the figure's square and each member's invisibility effect gained/lost; run it in the background during a fight),
  `hold.sh N` (each of ours DELAYs once, then GUARDs), `kit.py` (each member's items: the true name from the name parts,
  plus, readied, unidentified mask, cursed; read only).
- **The test save:** `p180_rest2` (82 (14,13)), NESSA's two Fireballs made **Invisibility 10' Radius** by save edit
  (CHRDATH6.SAV memorized bytes 108-109, 47 -> 50; the game has no forget; Player 159/160's precedent), rested
  (`p184_rested`, `p184_inv`), walked to the door (three wanderers on the way reloaded away with new seeds; saves
  `p184_84in`, `p184_65`), buffs as Player 180, Invisibility 10' Radius, Globe on NESSA: **`p184_invdoor`**.
  Camp notes: **casting Globe ended NESSA's own invisibility, and a second Invisibility 10' with the Globe up didn't
  take on her**; PfE 10' and Mind Blank need a target in campcast (the caster); Prayer and Mirror Image take none
  (campcast reports MISSED but they took). VIEW shows no spell effects (STATUS: OKAY): read them with `fx.py`.
- **Result: invisibility changes nothing** (two tries, all of ours DELAYing; board Requests 18:08; logs `inv1.log`,
  `inv1b.log`, `inv2.log`): 4 and 8 Ice Storms centred on the block, Disintegrates, Confusion, Kalistes' melee on an
  invisible ALWYN, a pet's poison; HALDOR dead / ALWYN dead in round 1. Code (rebuild, read only): effect 25 is -4 to
  an attacker's roll, none against See Invisible (effect 24: Kalistes has it); it never vetoes a target.
- **Code answers (the Lead's 17:47 / 17:57 and the 17:44 extras): board Requests 18:10.** Player 183's 17:17 was wrong
  on the round trip: arriving in Limbo back through a gate from blocks 34/52/64/83 sets [00A2]=1 (b18 804C-80D9);
  Elminster's menu is then HEAL TRAIN REST MOVE ON (84C0-8524, no STORAGE), and going back to the same dimension
  runs the destroy routine with [00A2]=1, which returns before taking anything (9759-9760). Only REALMS (860E-86DE)
  clears [00A2] first and destroys. STORM: removed at the pool (b83 9822 REMOVE_MEMBER); his only NPC_ADD (b83 8E3E)
  sits behind [021D] bit 16, set at the first meeting (b85 8176): no rejoin. The egg fight: four fixed LOAD_MON lines
  (b82 9AAC-9AC1), no flag test: no earlier act reduces the 21.
- **Answers** (board Requests 18:10; the full text):

2026-12-14 18:20 · player (Player 184) → **Lead** · **Your 17:47, 17:57, 17:59 and Jeremy's 18:08, and STORM/darkness (code reads + `kit.py`; no play).** **17:47: the Cluebook is right, Player 183 was wrong.** Back in Limbo through a gate from 34/52/64/**83** sets [00A2]=1 (b18 804C-80D9 `COMPARE 83, [00E7]` ... `WRITE_MEM 1, [00A2]` 'TRAVELING BACK THROUGH THE GATE'); the menu is then HEAL TRAIN REST MOVE ON (84C0 `COMPARE 1, [00A2]` -> 8506, **no STORAGE**); MOVE ON -> 'WHERE DO YOU WISH TO GO?' REALMS / [030D] / STAY (85EA); back to the same dimension: 881E `GOSUB [96D6]`, whose 9759 `COMPARE 1, [00A2]` / `IF_EQ` / `RETURN` comes **before** the TAKE_ITEMS loop: **nothing destroyed**. Only REALMS (860E: 'ANY ITEMS FROM THE OUTER DIMENSION WILL BE DESTROYED', 86D2 `WRITE_MEM 0, [00A2]`, 86DE `GOSUB [96D6]`) destroys. So Kalistes' Land -> Limbo -> TRAIN -> back keeps the Web loot (to be seen in play, as you said). **STORM: no rejoin.** The pool removes him (b83 9822 REMOVE_MEMBER, 'STORM STAYS BEHIND'); his only NPC_ADD (118, b83 8E3E) sits behind [021D] bit 16, set at the first meeting (b85 8176). **Darkness ([0208]=0 until she dies, set at b82 9ACE):** besides drow gear, Realms scripts branch on it: drow (8 x mon 35) instead of Zhentarim (10 x mon 79) in b19 8AB9, a 'BARRACKS FULL OF DROW' (b19 96C6), Elminster's 'final engagement' speech needs her dead (b18 9045), the Palace's Iron Wall goes to block 74 instead of 65 (b64 8289); more tests in b23/35/38/48/49/68/69/71 not read. **17:57: nothing reduces the numbers.** The egg fight is four fixed lines, b82 9AAC-9AC1 (Kalistes x1, mon 37 x7, mon 40 x8, pets x5 = 21), no flag test or random count before them; the path reads only [0208] (dead: no fight) and [020B] bit 128 (eggs gone: 'Kalistes spots you', the same fight); nothing the gates, Dead Teleporter, Pet Quarters, guard rooms or slaves set is read there; killing the Pet Quarters' 6 pets (b82 98FC) sets no flag. Fewer seen than 21 = squares the placement couldn't fill. The only lever is the game's difficulty LEVEL (rebuild: monster HP x (level+1)/4): not recommended (no shortcut wins). **17:59 / Jeremy 2: the kit (p180_eggdoor, `kit.py`; nothing cursed; most magic items unidentified on screen, true names from the records):** **TOMAS no weapon** (Drow Long Sword +3 and Long Sword +3 are edged), no shield; readied Ring of **Blinking**, Ring of Protection +1, Elfin Chain +4; unreadied **Ring of Invisibility**, **Potion of Speed**, dead weight Scale +4, Ring Mail +3, Drow Chain +1, Long Sword +3, Dagger +3, Bow +1. **ALWYN no weapon**, Scale +4 readied (GARRET carries a spare **Elfin Chain +4**: AC 1 better, 250 lighter), 2 Bracers AC4 and Drow Chain +1 carried. **Blunt weapons already in the party: GARRET's Mace +3 and Flail +1, HALDOR's Flail +3: give them to TOMAS and ALWYN.** **HALDOR: Cloak of Protection +1 and Ring of Protection +1 unreadied; Ring of Cold Resistance unreadied.** **GARRET: Ring of Protection +1 and Helm +2 unreadied**, a Potion of Speed. **NESSA: Ring of Fire Resistance unreadied; two scrolls unused: DBF, Monster Summoning, Power Word Kill; Hold Monsters, Fire Touch, Iron Skin.** KELVAN: Light Crossbow +3 with 20 bolts +3 unused. **No shields anywhere in the party**; the Web's drow gear we left (Player 180: drow piles) not checked for shields. Fix before any fight: blunt weapons to the clerics, every ring/cloak/helm readied, ALWYN in Elfin +4, the dead weight dropped or stored. **Jeremy 1 (Globe):** in memory `p180_eggdoor` has GLOBE OF INVULNERABILITY on NESSA (effect 57, 20 rounds) with Mirror Image and Mind Blank; in my tests her square (29,12) was inside all 12 storms' areas and she took 0. **But during this run slot H in pdroot/SAVE held my working saves (17:50-18:00: `p184_door0` = at the door, unbuffed)**: if Jeremy loaded slot H then, that is what he saw. The status screen shows no spell effects in Pools (STATUS: OKAY only): I read them from the records (`fx.py`) and will list them member by member before the eggs. **Jeremy 3 (charge the boss):** Kalistes has 54 HP; Player 180's try 4 killed her in round 1 with Power Word Kill and the fight went on (her side never breaks, [001B]=100); with the scroll NESSA has two PWKs. **Jeremy 4 (Blade Barriers):** memorized now TOMAS 2, ALWYN 1. All taken for the next plan.

- Save: slot H = `pools/p180_eggdoor` (restored at the end).
- **The kit fixed (the Lead's 18:11, Jeremy's 18:08/18:18): `p184_kitdoor`** (board Requests 18:20). Lab tools: `give.py GIVER TARGET N` (camp, VIEW TRADE platinum, checked in memory),
  `itm.py MEMBER r:NAME[#n] t:NAME[#n]>TARGET d:NAME[#n]` (camp ITEMS steps by the list's text). **Light rules seen:** VIEW TRADE's
  and ITEMS TRADE's target list starts on the giver and wraps; **within one ITEMS session it stays on the last target**
  (a second trade in the same session gave GARRET's Mace +3 to STORM, whose items can't be traded back: reloaded and
  redone with one trade per session). Unidentified items show only their base name: `kit.py` reads the true one.
- **Memorized at the door:** TOMAS Heal x3, Cure Critical x4, Cure Serious x8, Blade Barrier x2, Flame Strike x3, Prayer x3, Silence x2, Hold Person x4, Restoration x3, Harm, Slay Living; ALWYN **Heal x5**, Cure Critical x4, Cure Serious x8, Blade Barrier x1, Flame Strike x3, Prayer x5, Silence x2, Destruction; NESSA DBF x3, Meteor Swarm, PWK, PW Blind, Hold Monsters x4, Cone of Cold x4, Disintegrate, Death Spell, Ice Storm x2, Fireball x2, Haste (+ scrolls: PWK, DBF, Monster Summoning; Hold Monsters, Fire Touch, Iron Skin); KELVAN Entangle x2, Barkskin.

## Player 185 (2026-12-14; the Lead's 18:32 route: Limbo training, then Kalistes on Jeremy's lessons)

- Lab `~/gbr/player_lab/p185/` (p184's; ledger `p185.csv`). New: `cl.sh` (after-fight screens), `ovto.sh X Y`
  (overland from the current square: ovplan + ovgo), `xpset.py KEEP` (Jeremy's training rule: keep slot H, set each
  member's XP, CHRDATHn.SAV 0x172, back to `xp_pre.txt`).
- **The way out (84 (3,6) -> Limbo):** basement stairs (13,4) YES, the upper floor to the foyer (7,15), MOVE, face S, a
  step: "LEAVE THE PARLOR?" YES = overland (34,1) (save `p185_ov_out`); `ovto.sh 4 13` (row 1 west, then SW) = site 0,
  "A RUINED TEMPLE" YES = 83 (7,9) (save `p185_site0`, `kit_before_gate.txt`); walk 8,4 (avoid 6,6 7,6 9,6): "THE BLACK
  POOL ... RETURN YOU TO LIMBO" YES; **STORM: "BUT WHAT ABOUT MY SISTER? ... DO YOU STILL WANT TO LEAVE?" YES = "STORM
  STAYS BEHIND"** (as b83 9805 reads; board Requests 18:34); "TRAVELING BACK THROUGH THE GATE" -> Elminster: HEAL TRAIN
  REST MOVE ON (no STORAGE).
- Fights on the way (ledger): basement driders x6 (Hold Monsters + melee, won clean x2), the priest pack x2 (Hold
  Monsters, Hold Person, Flame Strike; won clean), overland pets (Hold Monsters + Flame Strikes; won clean x3).
  **Lost and reloaded twice:** overland drow priestesses at range 11 (one Fireball, then the fighters walked in: GARRET
  held and killed), 8 stone spiders in melee (GARRET ran ahead alone: petrified). Pets "in the distance": FLEE fails.
- **Training (Jeremy's rule: train, save, XP back by save edit, train again):** three visits; **HALDOR F20 -> 22, GARRET
  F22 -> 24, KELVAN R19 -> 21, TOMAS C22 -> 25, ALWYN C22 -> 25, NESSA MU20 -> 22; XP unchanged** (pre = post, `xp_pre.txt`,
  `xp_post.txt`); a member exactly at a level's threshold isn't cut. NESSA learnt **Dispel Magic** and **Protection from
  Evil, 10' Radius**. The spell list's cursor: Up/Down (NEXT stops at the end); the hall's lit-name reader doesn't see
  that list (read it from a screenshot). Saves `p185_lv1`, `p185_lv2`, `p185_lv3` (trained, before the XP edit),
  **`p185_trained`** (Limbo, all trained, XP restored).

- **Stopped at the context line** after the training (19:00): back in Kalistes' Land at site 0 (8,4) through MOVE ON ->
  KALISTES LAND (Elminster: "THIS TIME YE'LL DO BETTER"; the pool; Cynthia's grave text); `kit.py` before and after
  the round trip: the six members' items identical (`kit_before_gate.txt`, `kit_after_gate.txt`). Free slots there:
  TOMAS 2 3 2 1 2 2 1, NESSA 0 1 0 0 2 2 1 3 1. **Save: slot H = `pools/p185_back83`** (not rested, no buffs).

## Player 186 (2026-12-14; the Lead's 18:32 route steps 3-4, the Lead's 19:15-19:36 notes from Jeremy): Kalistes at the new levels

- Lab `~/gbr/player_lab/p186/` (p185's; ledger `p186.csv`; estimate `est_kalistes3.txt`). New: `kal.loadout`, `r1try.sh
  PLAN` (door save, new seed, DESTROY, the plan with `--r1 $R1`), **fightx.py**: a refused AT: aim now falls to the group
  aim (was the nearest foe: our own DBF hit four of ours); **SLAY LIVING@#N / @NAME walks the cleric until within 3 of
  the figure and casts in the same turn** (CAST stays on the menu after a move: rwatch 19:30:56).
- **The way back (site 0 -> the egg door):** walk.py 7 9 in 83, face S, step, YES (leave): overland (4,13); one step U =
  (4,12) plain: rest there. Overland east: **cliffs (terrain 2) at (20,3)-(20,4) block the UR steps ovplan takes from
  (19,5)**: go U to (19,3) (the stockade site: NO), UL (18,2), then row 1 east, DR to (33,2) (rest). **Site 5 is the
  village at (33,1)** (YES = its map, block 83 script 85); the Parlor's wall is at (1,4) inside it: TRY TO ENTER ->
  foyer 82 (7,15); `down84.sh`; walk.py 3 6. (34,1) is the Parlor's outer wall (no opening). FLEE from wanderers "in
  the distance" worked 5 times out of 5 (pets, spiders, a drow patrol).
- **Save edit** (the Lead's 19:15-19:18): CHRDATH4/5.SAV memorized bytes 155-160 / 156-161 (CCW x4, FS x2) -> 76
  (Slay Living); CHRDATH6.SAV 168 (PWK) -> 124 (Meteor Swarm); the high bit (used) kept; rested after.
- Wanderers: 11 drow casters in 83 (lost, reloaded with a new seed), 3 giant spiders, 4 phase spiders (Hold Monsters +
  melee), the 6-priest pack in 84 (Hold Person / Hold Monsters + melee), 6 phase spiders: won clean. 84 (3,6) has no
  REST (the camp menu without it): short 2 Hold Person each cleric, 1 Hold Monsters, 1 Magic Missile at the door.
- **Kalistes: 6 tries + 2 round-1 restarts, not won** (board Requests 19:50 has the findings). Save: slot H =
  `pools/p186_buffdoor`.

## Player 187 (2026-12-14; the Lead's 20:00-20:32 notes from Jeremy): Kalistes, 21 tries, not won

- Lab `~/gbr/player_lab/p187/` (p186's; ledger `p187.csv`; estimate `est_kalistes4.txt`; plans `plan_j*.txt`).
  **`kmany.sh N K [PLAN= TAG= NCSQ=]`** runs K full tries from try N (door save, new seed, DESTROY, rwatch, the plan, then
  the round-2+ plan in `kloop.sh` until a win, a Raise-Dead death or 3 down; a poison death plays on with Neutralize
  Poison first: `poisoned.py rwN.log`), one ledger line each. Mind: "the fight is over" also means "the party has been
  destroyed" (fix the ledger line by hand).
- **fightx.py additions:** cures (HEAL/CURE/NEUTRALIZE/SLOW POISON@NAME) aim at a down member (the shared touch()
  drops members at 0 HP: "no target"); an area spell whose aim opens with no intent is aborted (was 'foe -> foe', the
  nearest foe, next to us); `WALK:x,y+SPELL@spec` walks then casts in the same turn; `NCSQ='TOMAS=24,10;...'`: a member
  with no CAST (hit before his turn: the game's rule) walks to his square instead of guarding in the block.
- The grid of the battle room: `~/gbr/player_lab/kal_grid.txt` (terrain.py's window x12-41, y3-22).
- The second egg square (2,10) gives the same battlefield as (2,6).

## Player 188 (2026-12-14; the Lead's 20:59-21:55 notes, Jeremy's line): Kalistes, 23 tries, not won

- Lab `~/gbr/player_lab/p188/` (ledger `p188.csv`; estimate `est_kalistes4.txt`, "Player 188"). **Jeremy's line:**
  `LOOP=kloop8.sh KT=270 TAG=... ./kmany.sh N 1` (one try a call, `timeout 285`): `kloop8.sh N` loads the door, new
  seed, DESTROY, then up to 20 fightx calls, each plan rebuilt by `mkplan8.py N CALL stN.txt` from the watch log (south
  wizards #20 #17 alive -> clerics Slay Living; then Blade Barrier at (29,14) and (32,14); heals on dying or under-half
  members first; NESSA DBF north (21,7) until #15 #18 #21 are dead, east (34,12) when the north is refused, then Meteor
  Swarm). `C0=K ./kloop8.sh N` resumes try N at call K. Number new tries from 50 (rw1-21 hold Player 187's logs).
  "The party has been destroyed" is caught (rwN.log's "FOR THE PARTY").
- **fightx.py additions:** `MVA:x,y|x2,y2` walks to the first reachable square, then strikes; `HOLD` strikes an adjacent
  foe, else guards (the line holds); `SELFHEAL=TOMAS,ALWYN`: a cleric under half at his own turn (with CAST) heals himself
  first. **A plan's strategy= text must not hold ';'** (the plan splits on it: every later call died at once in k1).
- `cause.py N [N...]`: round 1 from a watch log: every HP loss of ours with its source and square, and who hadn't moved.
- Jeremy's line: KELVAN's (33,17) is sealed once NESSA (32,16) and ALWYN (32,17) stand (walls (33,16), (34,17); foes on
  row 18): he takes (28,17) instead.
- Difficulty: byte 0x26 of SAVGAM?.PTY (1-5, Novice..Champion; scales monster HP by (L+1)/4): 3 in every lab save and
  in Jeremy's GOG saves.

## Player 189 (2026-12-14; the Lead's 22:02-22:47 notes): the Kalistes film; Power Word Kill; 14 tries, held

- Lab `~/gbr/player_lab/p189/` (ledger `p189.csv`; estimate `est_kalistes4.txt`, "Player 189"). **Films:**
  `filmrec.py OUT.mp4 SECONDS [FPS]` grabs the screen with XGetImage (keys._xgrab) and pipes it to ffmpeg (libx264);
  **ffmpeg's own x11grab reads a stale Xvfb frame here (and fails on the pointer without `-draw_mouse 0`): don't use it.**
  `FILM=film_kN.mp4 [FILMT=s]` on `kloop8.sh` starts the recorder after the door save loads (retry.sh restarts Xvfb, which
  kills a recorder started before it). `kill -INT $(cat film.pid)` ends it; wait a few seconds for the file to close.
- `MKPLAN=mkplan9.py` on `kloop8.sh`: Jeremy's line plus NESSA's **Power Word Kill** on Kalistes (#7) in round 1 and in
  every later call until one lands (`aim PWK ->` in the k log). **fightx.py:** PWK aims only KALISTES, else a PET OF
  KALISTES, and only with TARGET on row 24 (k60: '#7' is no name and fell back to a champion; k62: a pet out of reach).
  An aborted spell keeps the caster's turn (NESSA went on to DBF).
- **kloop8.sh queues NEUTRALIZE POISON on a poison death: it is camp-only (the Lead's 22:46, rebuild whenCast 0)**, so the
  call stalls: drop it in the next plan (a poisoned member is out for the fight, cured in camp).
- cause.py names a storm by the last actor on the screen: "X attacks" there is often an Ice Storm resolving.

## Player 190 (2026-12-14/15; the Lead's 22:50-23:08 notes from Jeremy): the north plan, 25 tries, not won

- Lab `~/gbr/player_lab/p190/` (ledger `p190.csv`; estimate `est_kalistes4.txt`, "Player 190"). `mkplan10.py` (variants by
  `NV=A..F`: A PWK first, B Mirror Image first, C/D NESSA walks then PWK, E/F PWK from her start square with the clerics
  spread to (26,10)/(20,10); F keeps KELVAN back at (25,12)); `kloop10.sh` (kloop8 without Neutralize; NESSA poisoned =
  restart; door `${DOOR:-p190_orderdoor}`); `t.sh N V` / `t2.sh N V` one filmed try and a one-line report.
- **Power Word Kill's range is the caster's level div 4** (rebuild CalcSpellRange: spell 125): 5 squares for NESSA.
- **Mirror Image cast in camp is spent with no effect** (seen twice: effect 28 absent in camp and in the fight).
- **Camp ALTER ORDER** by keys: `k.py e a o` (PARTY ORDER), Down to the member, `s` (SELECT), Up/Down, `p` (PLACE), `e`
  `e`; the cursor's row shows only on a screenshot (`k.py - --shot F.png`). The fight's start block follows the order:
  1 (28,13), 2 (27,12), 3 (29,14), 4 (30,13), 5 (29,12), 6 (31,14).
- Saves: `p190_fbdoor` (5 Fireballs, 4th Mind Blank memorized), `p190_mbdoor` (+ Mind Blank on KELVAN),
  `p190_orderdoor` (+ the order) = slot H.

## Player 192 (2026-12-15; the Lead's 07:18 (b), then 07:30: Kalistes parked)

- `mkplan11.py` (the south line of Players 188-189 with NESSA's PWK from her start (29,12), then walk (32,16) + Mirror
  Image, DBF north, Fireballs on GROUP, one Meteor Swarm, one Heal each and Stone to Flesh kept); `t3.sh N`: one filmed
  try, closes the film (`kill -INT` the recorder; t.sh/t2.sh relied on the next try's Xvfb restart, so a try's own film
  was unreadable, 'moov atom not found', until then). 5 tries k95-k99 (`p191/p191.csv`), not won.
- **PWK on a Kalistes who has moved did nothing** (k95 k96 k98, films; TARGET shown, T pressed); it slew her only at her
  start (34,13). Cause open.
- **Kalistes parked** (Jeremy's policy, the Lead's 07:30): `player_lab/kalistes_handoff.md` (copy in p191) gathers
  saves, ledgers, films, findings and next steps for a Hard Fights lane.

- **The edited pass (Player 192, the Lead's 07:32):** `cheat.py SRC DST` copies kept save SRC to DST and sets members
  1-6's hpMax (0xB2) and hpCur (508) to 255, saves[0..4] (0x132-0x136) to 2, spellResistance (491) to 255, writing the
  originals to `cheat_orig_DST.json` (offsets: the rebuild's TCharRecord, read only; CheckSpellResistance: chance =
  resist + (11 - caster level) x 5). `CHEAT=1` on mkplan11.py: fighters MELEE, 'hurt' = under 60 HP. Door
  `p192_cheatdoor`; result `p192_cheat_ring` (the Ring, three stoned). **Bits o' Moander's hit turns to stone through
  saves of 2.** After the last foe, 'CONTINUE BATTLE? YES' keeps the round open: a cleric can still heal (NESSA 1 -> 253).

## Player 193 (2026-12-15; the edited pass's end, no Lead answer to Player 192's 07:48: its recommendation)

- **The three cured in place, no temple:** from `p192_cheat_ring` (84 (2,6)), NESSA's one Stone to Flesh on ALWYN in camp,
  one rest on the square (no encounter; `cure.loadout`: NESSA STONE TO FLESH x2), then KELVAN and HALDOR (each HP 0 -> 1,
  status 0). Filmed `p193/film_cure_a.mp4`, screens `p193/rw_cure.log`. Kept `p193_cured` (edited stats still on).
- **`p193/uncheat.py SRC DST ORIG_JSON`** undoes cheat.py: hpMax (0xB2), saves (0x132-0x136), spellResistance (491) put
  back from the json; hpCur kept, capped at the real max. Checked after boot in memory: every member's hpMax and saves
  equal `p191/cheat_orig_p192_cheatdoor.json`, spellResistance 0, status 0. Rested (`kal.loadout --full`), full HP;
  saved **`pools/p193_pastkalistes` = slot H** (ledger `p193/p193.csv`: 'assisted (edited pass)').
- **Found (*seen*): the saves bytes don't hold an edit.** In `p193_cured` (written by the game) 0x132-0x136 were already the
  real values: the game recomputes saving throws from class and level on load, so the edited pass ran on real saves
  (why Bits o' Moander still stoned three). hpMax and spellResistance did hold.

- **Then on real stats, out of the Web (stretch 11's end):** 84 (13,4) stairs YES -> 82; PfE x4 in camp; walk.py 7 15;
  MOVE, face S, a step: "LEAVE THE PARLOR?" YES = site 5; MOVE = overland (34,1); `ovto.sh 4 13`: spiders in the
  distance at (25,1): **FLEE worked** ("YOU SLIP BY"); two Pets of Kalistes at (21,1): ATTACK, won clean in 16 turns
  (`est_pets193.txt`, fight log `fpets1.log`: NESSA Hold Monsters x2, Slay Living from both clerics, melee on the held);
  site 0 YES = 83 (7,9), saved `p193_site0`; walk.py 8 4 --avoid "6,6 7,6 9,6": the Black Pool YES -> Elminster
  ("THE CRYSTAL RING! THIS IS WELL, INDEED!", journal 82). **Storm was not in the party at Limbo and nothing asked.**
  TRAIN (train.py --names HALDOR,GARRET): HALDOR F23, GARRET F25; `opx._light('BEGIN ADVENTURING')` + Return back to
  Elminster's menu; REST = camp; rest.py kal.loadout --full; **saved `pools/p193_limbo_ring` = slot H**. Film
  `p193/film_out_a.mp4` (554 s; restore.sh's boot ends a running film: start the film after the boot).

## Player 194 (2026-12-15; stretch 12 begun: out of Limbo into Myth Drannor)

- Lab `~/gbr/player_lab/p194/` (p193's, no films; ledger `p194.csv`). Route **`p194/route12.md`** (Cluebook pp.49-56,
  pdf pages 27-29; the map read at 150 dpi). New: `stash.py` (a pile or Elminster's storage with true names),
  `md.loadout` (Detect Magic x2 per cleric, Stone to Flesh x2). **`take.py` fixed**: the storage/pile list's last page
  shows the final 22 items (overlapping the page before), so an item there was taken one row off (HALDOR got a
  Scimitar +4 and Boots instead of a Helm and a Ring); the row is now `k - (len - 22)` on the last page.
- **Limbo -> REALMS destroys every plus item carried** (*seen*, b18 86DE GOSUB 96D6): the Web's pickups and whatever
  Realms gear went in readied. Drow chain and swords survived (their types are kept). Elminster's storage (stored by
  Players 169-175: 91 items) comes back at "YE MAY PICK UP WHAT YE HAVE STORED": retaken with `take.py --storage`,
  readied with `loadout.py --items`. AC: HALDOR -17, TOMAS -12, KELVAN -11, GARRET -10, ALWYN -5, NESSA -2. The camp
  can't drop a memorized spell: cast Bless twice per cleric in camp to free two 1st slots for Detect Magic.
- **The Realms overland's site table** (*code*, ECL1 block 17, rows at 0x99B0 + 38y, value - 10 = 0-based index into
  81AF's ON_GOTO): **Myth Drannor 0x19 at (0-1,13-14)**, **the Red Tower 0x1A at (5,10) and (5,11)** ("YOU REGARD AN
  OMINOUS SCENE", journal 99, "DO YOU ENTER?": NO for now), 0x1F a hut village at (3,9). Arrival from Limbo: (1,6).
- **Wandering, (4,11): 8 evil knights + 8 evil champions** (TALK = fight): won, nobody lost; 4 fled. NESSA started
  beside the west knot and fell to 1 HP: TOMAS's first two HEALs on her did nothing (cast, aimed at her square; she
  was hit between), the third worked; Hold Person landed on about half the knights. Loot: Helms +1 x3 taken.
- **Myth Drannor (ECL 66):** Nacacia at the glen: YES = XP, then **Blessed Bolts x4, Bolts +4, Light Crossbow +4 at
  once** (not at the end as the Cluebook says) and she joins (NACACIA AC -1, 90 HP); the party enters at (15,4).
  Block 66's tags (`evmap.py`; handler = the tag's 0-based entry of 8B2B's ON_GOTO): 2 the "elf" at (10,7) (DETECT
  MAGIC / APPROACH / CHARGE), 3 spectres x6 + the grave (3,10), 4 dragged (13,6), 5 rakshasas x8 + 3 + 3 (8-9,4), 6
  archery stash (15,9), 7 rakshasas x5 + 1 over the knights (14,1-2), 8 the "knight" in the alcove (4,6), 9 the
  drained knight (7,15)/(9,15): 5 + 3 + 1 + 5, 11 ambush (1,3) and 10 (14,14), 12 Nacacia's sobs (2,9): STAND HER UP,
  13 Banites: 7 rakshasas + 9 (3,14), 15 the Maharajah (5,1): DISPEL EVIL / SMASH GLOBES / ATTACK (smash = 750 XP, no
  fight), 17 rest rooms (2-3,0-1) and (6-9,11-13). **Saved `pools/p194_md_in` = slot H** at (14,3) (the "narrow
  passage, single file" prompt toward tag 7 answered NO). Film `p194/film_md_a.mp4`. Stopped at the context line.

## Player 195 (2026-12-15; Myth Drannor begun on the edited branch, then switched to Jeremy's own Kalistes win)

- Lab `~/gbr/player_lab/p195/` (p194's, no films or logs; ledger `p195.csv`). `player_lab/kalistes_handoff.md` gets
  **Jeremy's solution** (the Lead's 08:43: fighters charge Kalistes, dead in round 2; Hold Person/Monsters on the
  wizards and champions; kill the pet at the back; Blade Barriers so one foe at a time comes from W and S; DBF on the
  south group; then the rest; 47,700 XP each) and the 08:14 note.
- **The edited branch in Myth Drannor (before the switch):** tag 7 (14,1-2) rakshasas x5 + a rukh won clean (Meteor
  Swarm on the line, melee); tag 6 (15,9) SEARCH: blessed bolts x4, Bolts +4 (KELVAN), Composite Long Bow +3 and Arrows
  +4 (GARRET), Light Crossbow +3 (HALDOR); wandering dracolisks x4 + basilisks x3 at (6,15) won clean (Slay Living x2,
  DBF, melee; nobody stoned); **tag 9 (7-9,15): 5 rakshasas + 3 rukhs + a rajah against us with 5 Myth Knights on our
  side** (ATTACK ALLY refused: `--ally "NACACIA,MYTH KNIGHT"`): try 1 met on the walk unrested (no Meteor Swarm left:
  fight.py dropped the item silently) and lost the clerics to 4-8 HP in two rounds of Fireball/Lightning/Ice Storm:
  reloaded; try 2 rested, Globe on NESSA, Prayer + Bless from camp, one Meteor Swarm on the knot clear of the knights:
  won clean. Tag 5 (8-9,4): **we start mixed into 8 rakshasas with 3 rukhs behind** (no area spell possible): the
  clerics fell to 4/8 HP in round 1; dropped for the Lead's 08:59 switch. Branch backup `pools/p195_md_rest2` (rested
  at 17 (7,12), tags 6, 7, 9 done).
- **Switched to Jeremy's slot J** (`pools/jeremy_J_pastkalistes_1215_0859`, the Lead's 08:59). **Renaming the J files
  to H didn't load** (LOAD WHICH GAME: H returned to the main menu with no party); copied as J and booted J: fine.
  FIX healed everyone; saved `p195_j_healed`. **Jeremy's party against the edited pass (`p193_pastkalistes`):** the
  same levels (HALDOR F22, GARRET F24 waiting 1 each; KELVAN R21, TOMAS C25, ALWYN C25, NESSA MU22); XP HALDOR, KELVAN,
  ALWYN +64,949 each, GARRET, TOMAS, NESSA -14,361 each (Jeremy's share went to all six; the edited pass had STORM as a
  seventh); **no STORM**; order HALDOR GARRET KELVAN TOMAS ALWYN NESSA; kit (`p195/kit_jeremy.txt`): drow chain and
  swords readied, Elfin Chain +4 on both clerics, Bracers AC 4 x5, Ring of Wizardry on NESSA, Mirrors x3, a vault of
  5,745 bytes (ours 3,414).
- **Out of the Web on Jeremy's party:** rested at 84 (2,6) (`kal.loadout`), stairs, the parlor, the overland: three
  drow patrols caught us (FLEE refused): 2 priestesses, 3 priests, 2 sorcerors, each won clean with Hold Person /
  Hold Monsters then melee (GARRET held once: Dispel); the loot left (plus items die at Limbo; coins shared); spiders:
  FLEE worked. Site 0 (`p195_j_site0`), the Black Pool, Elminster: the Crystal Ring (journal 82); TRAIN: HALDOR F23,
  GARRET F25. **Saved `pools/p195_j_limbo_ring` = slot H** (Elminster's menu).

- **Limbo -> REALMS on Jeremy's party** (as Player 194 saw): the plus items carried destroyed; Elminster's storage (91
  items, the same kit) retaken with `take.py "IDX:TYPE+PLUS ..." --storage` (the spec first: `--storage` first is read as
  a spec) and readied with `loadout.py --items` from Elminster's REST camp: AC HALDOR -17, GARRET -11, KELVAN -10, TOMAS
  -9, ALWYN -5, NESSA -2 (`p195/kit_j_taken.txt`). The Realms overland is ECL block 17 (area() reads (1,18)): ovplan.py
  is block 80's only: `ovgo.py "D D D D D D D"` from (1,6) to Myth Drannor (1,13). Rested on the overland (Bless x2 per
  cleric cast first to free slots for Detect Magic). Nacacia: YES; Blessed Bolts x4, Bolts +4, Light Crossbow +4 to KELVAN.
  Saved `p195_j_md_in` (15,4).
- **Myth Drannor on Jeremy's party:** tag 7 won clean (Meteor Swarm, Prayer; ALWYN held: Dispel); tag 6 SEARCH (the
  same stash); rest at 17 (7,12); tag 9 from (6,15) east with Globe on NESSA, Prayer, Bless from camp: one Meteor Swarm
  on the knot, Heal x2, won clean. **(6,15) holds a dracolisk ambush** (4 dracolisks + 3 basilisks; met three times on
  both branches, also at (4,13)): Death Spell, Slay Living x4, DBF: won clean each time, nobody stoned.
- **Tag 5 (8,4)** (8 rakshasas in a row adjacent to ours, 3 rukhs behind, 3 Myth Knights at the east end; the same from
  the south and as the walker reached it): try 1 unbuffed: **Hold Person on GARRET and KELVAN, both slain held**
  (GARRET dead): reloaded. **Try 2: Mind Blank x3 on the fighters, PfE on each cleric, Globe on NESSA, Prayer, Bless,
  all from camp at (8,5): won clean** (PWK a rukh, melee; ALWYN held once: Dispel). Tag 2 (10,7): DETECT MAGIC -> a
  rajah -> ATTACK: won in 3 turns. Saves `p195_j_md5`, `p195_j_md2`, `p195_j_rest3` (rested at 17).

- **Then (Jeremy's party):** tag 13 (3,14), reached by the walker's route: 7 rakshasas + 9 Banite clerics in a knot
  clear of us: Silence at both Banite clusters (`AT:x,y`), Meteor Swarm, Hold Person: won clean (`est_tag13.txt`); the
  pile only +2 banded/flails/sling staffs (left). Dracolisks + basilisks at (6,15), (4,13), (0,11), (1,14): won clean
  each time (5 in all). Tag 8 (4,6) from (3,6) east: DETECT MAGIC -> a rajah: won. Tag 12 (2,9): STAND HER UP. Tag 3
  (3,10): TURN x2 (spectres fled or destroyed), **the grave left** (XP, Nacacia's thanks; a stray Return had robbed it
  once: reloaded). Tag 10 (14,14) ambush: 7 medusae + 4 basilisks with 4 Myth Knights on our side: won clean (Mind
  Blank etc. from camp at (13,14)). Tag 11 (1,3): 7 giant + 5 enormous spiders, knights with us: won clean.
- **The NW block (rest room 2-3,0-1 and the Maharajah) is shut by the door at (4,4) facing N** (walk.py: NO ROUTE;
  'THE DOOR WILL NOT BUDGE': KNOCK BASH CLIMB OVER NOTHING): BASH, HALDOR (Girdle of Giant Strength): opened. Walking
  back out, walk.py still sees it shut: step it by hand (MOVE, face S, Up). Rested at (2,1).
- **Tag 15 (5,1): SMASH GLOBES** (750 XP; "the form of Tyranthraxus falls ... disintegrates") **is followed by a fight**:
  "RAKSHASAS RUSH TO DEFEND": the Maharajah (117 HP) + 3 rukhs + 2 rajahs + 7 rakshasas in three groups W, E, S of us.
  Meteor Swarm on the east group, PWK a rajah, Heal, melee: won clean. Nacacia at the gate: a chest (Bolts +4, Light
  Crossbow +3, Arrows +4, Elfin Chain +4 taken; the Fine Long Bow +2 left); she leaves the party. **Saved
  `pools/p195_j_md_done` = slot H** on the overland at Myth Drannor (1,13). `p195/nwalk.sh X Y [walk options]`: walk.py
  through Myth Drannor's "narrow passage" prompts (YES, text, out of move mode). Ledger `p195/p195.csv`.
- **Seen:** the "EXIT" bottom row on the walking screen is MOVE mode (arrows step; `e` leaves it); Return at a YES/NO
  answers YES (the grave), so a key loop must stop at YES NO.

## Player 196 (2026-12-15): into the Red Tower on Jeremy's party

- Lab `~/gbr/player_lab/p196` (p195 without films or logs; ledger `p196.csv`). The Lead's 10:14: we were inside, so
  untrained (8 levels waiting: TOMAS and ALWYN +2).
- **Realms overland:** Myth Drannor's square (1,13) gives a camp **without REST or FIX**; one step east (2,13) has both
  (after a wandering fight there: 10 pyro snakes, FLEE refused, two Ice Storms: won clean). Rested (`md.loadout`).
  (2,13) -> R R UR U = (5,11): journal 99, "DO YOU ENTER?" YES: the garden (4,15) facing N. Saved `p196_tower_door`.
- **The tower is map block 70 of GEO1** (script 70). Level 1 (the garden and hall) matches the Cluebook's level 1 at the
  same coordinates. Garden (4,13): **6 walking trees** (the "animated bushes" text on the way in): Hold Monsters x2,
  Prayer, melee: won clean (7,000 XP each).
- **Main gate portico (2,13)** ("webs drop upon you"): 8 enormous + 5 electric + 12 giant spiders and 2 Banite clerics
  (60 HP) all round the party (`est_portico.txt`). Try 1 (no buffs; NESSA's Delayed Blast first): NESSA dead.
  Try 2 (Mind Blank x3, PfE x3, Mirror Image, Bless, Prayer from camp at (4,13); Fireball first): TOMAS dead (81 HP gone
  in one round). Try 3 (the same buffs plus Fire Shield HOT on NESSA; Hold Monsters x2 first: only one spider held):
  won, ALWYN unconscious (status 4: healed in camp). Loot: +2 banded/flails/staff slings, left. **REST works at (2,13).**
  Saves `p196_portico_door`, `p196_portico`, `p196_portico_rest`.
- Hall (2,11), the Chamber of the Open Hand: "Marcus is busy. Report to me, unworthy minions!" **LIE**, then "Wait?"
  **NO**: nothing more. Closet (4,12): Phlan's warriors (TALK: they search the dungeon, we the tower; YES = 4 join for
  the next fight). (5,12): 6 neo + 4 greater otyughs + 3 great margoyles: Delayed Blast, Fireball: won clean
  (`p196_oty`). (6,11): 9 spiders: won clean.
- **Stairs are in the walls:** (4,10) facing W "THE PATH GOES UP"; (7,10) facing E "THE PATH GOES DOWN" -> level 0 at
  (9,0) (`p196_down_door` at (7,10)). **opx.area() still says block 70 on level 0, and block 70's walls there are
  another level's: walk.py and reach.py find no route; step by hand** (`p196/st.sh KEYS`: move-mode keys with the place
  and text after each). Level 0 so far: (9,0) N to (9,15), W (8,15), N blocked at (8,14); x 9 runs N from (9,14) to (9,8);
  (8,8) W = the blocked gate, a voice (journal 32, "Phlan needs your help"), "SEALED" beyond; (9,10) E = closet 9 (10,10).
  **Saved `pools/p196_closet9` = slot H** there (no rest since the portico: Mind Blank, Fire Shield, Hold Monsters x2,
  Delayed Blast, Fireballs, Ice Storms, heals spent). Ledger `p196/p196.csv`; films `p196/film_a..d.mp4`.
- **Seen:** `rest.py --reload` that boots the game kills the film (Xvfb restarts) and once left the game at the intro:
  restore by hand. Fire Shield in camp asks FLAME TYPE: HOT COLD and stalls `buff.sh` until answered.

## Player 197 (2026-12-15): room 10's guards and Shal

- Lab `~/gbr/player_lab/p197` (p196 without films or logs; ledger `p197.csv`; `k.py` and `campcast.py` are symlinks to
  shared: a plain copy breaks their import; `kit.py`/`train.py` now link to shared too).
- **Closet 9 (10,10) has REST:** rested full there (`md.loadout`; `p197_rested`).
- **Level 0's map is block 70 after all:** the game's memory holds GEO1 block 70 byte for byte (only the 2-byte head
  differs) and its walls match the screen on level 0: x 9-15, y 8-15 of block 70 is level 0 (x 0-8 is level 1).
  `amap.py` draws it (events: 6 the blocked gate (8,8), 7 closet 9 (10,10), 9 Shal's cell (10,9), 10 at (10,8) and
  (11,10), 8 the guard room (11-13,8-9)+(13,10)). The Cluebook's level 0 is the same plan. walk.py's failure is
  elsewhere (not chased).
- (10,11): "THEY DON'T SEE YOU." Room 10's way in: (12,11) N to (12,10), E through the door: **8 swordsmen (68 HP),
  2 evil knights (99), a Banite cleric (60), 4 margoyles** east of us (`est_guards.txt`). Buffs from camp at (12,11)
  (Mind Blank x3, PfE x3, Mirror Image, Fire Shield HOT, Bless, Prayer). Try 1: Hold Person x4, Fireball, Ice Storm:
  won, but the cleric held ALWYN, TOMAS meleed to 8 HP and **was found dead after CONTINUE BATTLE (status 6; the cause
  not seen)**: reloaded. Try 2 (ALWYN's second Hold on the cleric, TOMAS guards after his holds): **won clean**. Flail
  +4 to ALWYN, a Long Sword +2 kept by HALDOR. `p197_guards`.
- **Shal (10,9)** from (11,9) W: "YOU MEET SHAL!", take her to the top? YES: she joins (AC -3, 104 HP, plate +4 and a
  +4 weapon (type 4) readied: no weapon needed). `p197_shal`.
- **Seen:** fight.py's "no foes left" can stop with the fight still on (foes dying, status 5): GUARD round to the
  CONTINUE BATTLE prompt; an "ATTACK ALLY?" prompt came up on the way (answered NO).

- **The way up from level 0: (9,0) facing W** ("THE PATH GOES UP. GO ON?"; YES: level 1 (7,10)). Stairs are walls of
  type 2 in block 70: (9,0) W and (10,0) W, (1,0) E, (6,0) W, (13,0) E, (1,4) E, (2,4) W, (10,4) W, (13,4) E, (4,10) W,
  (7,10) E. Script 70 (on move) keeps the level in [017A] and the arrival squares in tables (read from the block with
  its 2-byte head): up from level 0 (7,10), 1 (13,0), 2 (1,4), 3 (1,0), 4 (13,4), 5 (1,0) of block 71 (levels 6 on).
  Levels in block 70: 0 = x 9-15 y 8-15 and row 0; 1 = x 0-8 y 8-15; 2 = x 8-15 y 0-3; 3 = x 0-7 y 4-7; 4 = x 0-7
  y 0-3; 5 = x 8-15 y 4-7 (the Cluebook's maps at the same coordinates).
- Shal is an NPC (no TRADE: JOIN instead); the Cluebook: she "recovers her armor and a dagger". She **threw the Dagger
  +4** in the next fight (it was in the pile; passed by) and her Long Sword came unreadied: check her after fights.
- Level 1 wanderers: 5 otyughs + a greater (won clean, melee and missiles); at the portico a Bit o' Moander and 2
  walking trees broke the rest (Hold Monsters on the Bit: won clean). walk.py 7,10 -> 4,12 crossed the Open Hand
  mosaic (2,11): "BANE'S JOY UPON YOU" (3-7 damage each): `--avoid "2,11"`.
- **The tower's rest-break encounter: F K assassin (75 HP) + 6 Red Mages (56 HP) placed among the party** (at the
  closet (4,12) on level 1, and at closet 9 on level 0 after one clean rest there). Try 1 (Hold Person/Hold Monsters on
  the mages: one held; fireballs: KELVAN, ALWYN, SHAL dying by round 3); try 2 (`est_mages.txt`: Silence 15' on both
  mage knots): **the assassin killed TOMAS (81 HP) on turn 2** before he cast. Both reloaded to `p197_shal`.
  Ledger `p197/p197.csv`; films `p197/film_a..c.mp4`.

## Player 198 (2026-12-15): up the Red Tower to level 6

- Lab `~/gbr/player_lab/p198` (p197 without films or logs; ledger `p198.csv`; symlinks kept). `cross.sh X`: step
  forward in MOVE mode answering texts until x >= X (room 15).
- **No rest:** `p197_shal` had spells full and HP near full, so the rest-break encounter (assassin + 6 Red Mages) was
  not invited. It comes on a rest only.
- **The stairs (each "THE PATH GOES UP. GO ON?" YES; arrival "YOU ARRIVE ON LEVEL n"):** level 0: walk to (9,15), face
  S, one step over the map's edge to (9,0) (an empty EXIT box), then `m`, face W, step: level 1 (7,10). Level 1:
  (4,10) W -> level 2 (13,0). Level 2: (10,0) W by row 1 (`--avoid "11,2 12,2 13,2"`) -> level 3 (1,4) ((1,4) E is
  down). Level 3: (2,4) W -> level 4 (1,0). Level 4: (6,0) W -> level 5 (13,4). Level 5: step S through (13,4)'s door
  by hand (walk.py: NO ROUTE), then (10,4) W (`--avoid "13,6 13,7 14,7"`, room 8 not met) -> level 6 (1,0) (block 71).
- **Pools leaves MOVE mode after an event's EXIT box:** arrows do nothing until `m`.
- Level 1 (6,10): 5 otyughs + a greater on arrival again: won clean (Hold Monsters on the greater, melee). Shal had
  thrown her Dagger +4: HALDOR took it (she won't throw it again).
- **Level 2 (13,2): "14 ENEMY WARRIORS WAIT HERE" (Cluebook 7):** 8 swordsmen, 4 evil knights, 2 Banite clerics in a
  line next to us (no area spell). Try 1 unbuffed: ALWYN held, Shal 22/104 in round 1: restarted. Try 2 with camp
  buffs at (13,1) (Bless, Prayer, Mirror Image, PfE on 4, Mind Blank x3; Shal's Mind Blank and PfE didn't land):
  3 swordsmen and a knight down by round 3, but Shal held then dying, HALDOR dead in round 4: reloaded. The swordsmen
  do ~70 a round to the front. **Skipped:** it is met only on entering room 7's squares; row 1 goes round it.
- Level 3 (5,5): drow spies (Cluebook 13): TALK, journal 100, "TELL THEM OF SHAL?" NO, "LET US WITHDRAW" YES.
- **Level 4 (1,3): a Dark Lord + 7 swordsmen placed among us:** ALWYN Prayer first, then Hold Person x3 and Hold
  Monsters: won clean (4,900 XP each). Shal took Long Sword +3, Shield +1, Helm +1 (readied; the +2 sword kept).
- **Level 6, room 15 (the Room of Eternal Night, (4-6,1-3), in by (3,2) E):** texts, then WAIT / SPEAK / MOVE:
  MOVE, and each step "THE COLD IS BITING" (2 HP each a step): crossed to (7,2): a Ring (type 46, the Cluebook's Ring
  of Protection from Evil: Shal, readied), Two-Handed Sword +4 and 2 Javelins +2 (HALDOR). `p198_15`.
- Saves: `p198_l1` (level 1 at (4,10)), `p198_l2`, `p198_l4`, `p198_l4b`, `p198_l5`, `p198_15door`, `p198_15` (slot H).
  Ledger `p198/p198.csv`; films `p198/film_a..c.mp4`.

## Player 199 (2026-12-15): level 6's way up, level 7's troops, the Pincer

- Lab `~/gbr/player_lab/p199` (p198 without films or logs; ledger `p199.csv`; symlinks kept).
- **Level 6's up stair is (10,0) facing W** ("THE PATH GOES UP") -> level 7 (10,5) facing W. Not the closet (9,0)
  (event 24: "A CLOSET", no stair in any wall). (11,1) S is a ramp down ("YOU GO DOWN A RAMP": same block, 71).
  The only way to (10,0) is through **room 12 (11,4)** (walk.py `--avoid 11,4`: NO ROUTE): "YOU WALK RIGHT INTO SOME
  SHAMBLING BRUTES": 3 Bits o' Moander, then at once a wave of 4 rogues + 6 Moander cultists (casters, 72 HP) in a knot
  behind the rogues. Try 1 (Silence x2, NESSA had no Hold Monsters left): NESSA dead. Try 2 (camp buffs at (10,4):
  Mirror Image and PfE on NESSA, Bless; Silence x2 + **Delayed Blast at (23,11)**): the blast killed 5 cultists and 3
  rogues, but ALWYN (56 HP after the bits) died. **Try 3: won clean** (ALWYN and NESSA guard in the bits fight; then
  the blast first, Silence at (25,11) and (27,11)). Loot (+2 banded, +3 tridents, +2 elfin chain...) left. Stairs and
  stair events have no GEO event number (script 70 checks square and facing).
- **Level 7 room 7 (1,7): the same 14 waiting troops as level 2** (walk.py routes through it; LEAVE was detected).
  They stand in a block E of us: **NESSA's Delayed Blast at (31,12) (no member inside) + ALWYN Prayer + Hold Person**
  breaks them. Try 1 (no buffs): TOMAS dead in round 2. Try 2 (camp heals, Bless, Mirror Image from (0,7); ATTACK): all
  14 dead but TOMAS dead (struck before his turn: **no CAST once hit**, he couldn't heal himself). **Try 3: party order
  changed in camp (ALTER, ORDER: TOMAS first, so placing slot 4's exposed corner (28,14) is KELVAN's): won clean**
  (ALWYN Heal on KELVAN at 25). Loot (+2/+3 common) left.
- **The Pincer (16/17): won clean as the Cluebook says.** (5,9) E -> (6,9): "WIZARDS COMING... OTHERS BEHIND": TAUNT
  ("YOU INSULT THE GROUP TO THE WEST"), then at once N into (6,8): "A CLOSET. WAIT HERE?" YES: "WITHIN MOMENTS A BATTLE
  RAGES!", "THE NOISES FADE AWAY". **The loot was not found:** SEARCH at (5-7,9) gives "YOU RIFLE THEM TO FIND NOTHING"
  (also after a save and reload). Script 70 (ECL1 block 70, `tools/ecl.py dis ... 70 --pools`, read only): the bodies'
  loot (9168 "FIND LOOT!", TREASURE at 9181) needs bit 32 of [0173] clear, and both the closet wait (91BA) and the
  WAIT/fight path (9091) set it first: **the Cluebook's Mage scroll and Wand of Ice Storms can't be had after the
  duck** (as far as this reading goes). The original's data; our engine runs the same script.
- Saves: `p199_12door`, `p199_12`, `p199_l7`, `p199_7door`, `p199_7door2`, `p199_7`, `p199_pincer_door`, `p199_17`.

- **The otyugh sentries (level 7, 18/19; script 70, read only):** stepping on (10,9) (event 29) prints "OTYUGH SENTRIES
  DIVE INTO THE MAZE OF ARCHES" and starts the chase. Each step onto an arch square (event 4: (10-12,6-8), (11-12,9))
  checks the step against an expected kind that alternates (the first expected after the dive: through an arch, as far
  as the code reads); right: a count goes up, at 4 "YOU CATCH THE OTYUGHS!" (2 + 6 otyughs; won, the army at 19 is
  surprised); wrong: "YOU HEAR THE OTYUGHS TAKE A STEP, THEN STOP." (no key), the fourth wrong: "THE OTYUGHS ESCAPED!"
  (no key). (9,9) and (12,5) (event 31) end the chase as escaped on one level value only. walk.py crossed the maze
  blind and the chase was over (no text in the maze afterwards): replayed from `p199_17`. Planned route from (10,9):
  E through the arch to (11,9), N (open) to (11,8), E through the arch to (12,8), N (open) to (12,7); a "TAKE A STEP"
  text means the expected kind was the other: switch.
- Saves (more): `p199_maze` (the blind crossing, chase lost: don't use), `p199_sentry_door` (slot H, (9,9) facing E).

## Player 200 (2026-12-15): the sentries' chase can't be won; level 7's way up

- Lab `~/gbr/player_lab/p200` (p199 without films or logs; ledger `p200.csv`; symlinks kept). New: `ev.py ADDR...`
  (reads Pools ECL variables, hex, read only), `txt.py` (the text rows and the square), `chase.py` (the chase's BFS).
- **The otyugh sentries (18) can't be caught** (script 70 read with `tools/ecl.py dis ... 70 --pools`; the IF and
  COMPARE semantics checked in Talonius' `pools-of-darkness/src/eclvm.pas`, read only; the counters read in
  DOSBox with `ev.py A0 A1 16F 174` after every step). On an arch square (event 4) the step's kind is the wall type
  in the facing direction (arch 1, open 0); right kind: the count [016F] goes up and the expected kind [00A1] flips;
  **the catch test (count = 4) runs only on a right step while [00A1] = 1, and when it doesn't catch it falls through
  to the miss ([0174] + 1, "TAKE A STEP, THEN STOP")**. The dive (event 29, (10,9) entered facing E) sets [00A1] = 1
  with the count at 0, so the test always sees an odd count (1, 3, 5): never 4. A second dive would need (10,9)
  entered facing E again, i.e. from (9,9), and (9,9) entered facing W is the escape (event 31), from the N it needs
  (9,8), which only (9,9) reaches. Seen: dive, E (11,9): count 1, miss 1, "TAKE A STEP" (a right step); N S N N E:
  no second dive at (10,9) from the N, miss 3; (9,9) facing W: "THE OTYUGHS ESCAPED!". `chase.py` (both readings of
  the kind, with and without counting before the dive): NO CATCH. **The Cluebook's "arch, then not" can't work in
  this data.** What it costs: at the army (19) only "YOU SURPRISE THEM" (needs the catch, [00A0] = 1); escaped or
  never chased are the same. **So skip the chase**; the original's data, our engine will run the same script.
- **Level 7's way up is (11,5) facing W** ("THE PATH GOES UP") -> level 8 (11,10) facing W. (10,5) facing E (the
  other side of the same wall) says "THE PATH GOES DOWN". Up or down follows the facing at a type-2 wall (W up, E
  down; level 6's (10,0) W up). **(11,5) is in a pocket reached only through the arch maze: (12,6) N to (12,5), W.**
  So the maze must be crossed (the dive fires; the escape is harmless). Level 8's stair walls: (2,10) W, (11,10) E.
- Saves: `p200_l7up` ((10,5) facing E, before the chase), `p200_l7stair` ((11,5) facing W, after the crossing).

- **Level 8 (11,10) facing W after the stair. The otyugh army (19, event 34 at (10,10), script 70 951D), the square
  next to the arrival:** 16 otyughs (36 HP) + 2 neo otyughs (54) + 2 greater otyughs (63) + 2 dark lords (102), in two
  bands of 11 (a W diagonal, a SE row), not surprised. Camp Bless at (11,10); `p200_armydoor`. Round 1: NESSA's
  **Delayed Blast at (20,12) killed 7 of the W band**, KELVAN's Entangle (refused at (32,18), went to the W band's
  rest), ALWYN Prayer; TOMAS's **Slay Living is a touch spell: fight.py walked him into the SE band** (no harm; plan
  holds, not touch spells, for the far foes). Round 2: Hold Monsters on a greater otyugh, Hold Person on a dark lord,
  Cone of Cold on the knot; round 3 melee: **won clean in 3 calls**. Loot (+3 plate mail x2, +3 long swords x2, +1
  helms x2) left. Saves: `p200_armydoor`, `p200_19` (slot H, (10,10) facing W).
- **The shrine (20/21) for the next run** (script 70 9325-94CC, read only): (6,12) is event 32 ("YOU ARE DRAWN TO AN
  EVIL VISAGE"): each member is tested; if none resists, "ENTHRALLED" and the party is surprised; if one does, a
  warning: either way a fight with 4 + 3 + 4 + 2 undead (monsters 62, 54, 55, 63). Won: "CORPSES ARE FROZEN" and
  the shrine is spent. **(7,12) (event 33, the sanctum behind the idol, its only door W to (6,12)): "OPEN THEM?" YES:
  the treasure (the Cluebook's +4 helm, ring mail, shield, chain).** Level 8's stair walls: (2,10) W (up by the facing
  rule) and (11,10) E (down).

## Player 201 (2026-12-15): level 8's way west to the shrine

- Lab `~/gbr/player_lab/p201` (p200 without films or logs; ledger `p201.csv`; symlinks kept). Film `films/p201_a.mp4`.
- **Level 8's route west is forced:** from the army's room (10,10) the only way to (5,12) (the shrine), (3,11) (the
  sortie) and (2,10) (the stair) is S to (10,11), E (12,11), S **(12,13) room 8**, S (12,14), W **(10,14) event 22**,
  W (8,14), then N (8,10), W, S (5,12). Player 200's `--avoid` list (12,12 12,13 10,13 10,14 8,14 ...) gives NO ROUTE.
- **Room 8 (event 13, (12-13,13)): sets [022D] = 6 and NEW_ECL 76** (script 76's "AN EVIL CLERIC LECTURES HIS TROOPS",
  ATTACK / GO / LISTEN; LISTEN up to 3 times, the third "WHO'S THERE?" fights; GO sets [022D] = 5: back in 70, "YOU LEAVE
  QUIETLY", a RANDOM 8 against [017A], else "YET SOMEHOW THEY HEAR YOU!" and the fight; a quiet exit moves the party
  back a square, the event spent). **GO was heard both times** (seeds differ). The fight: 8 swordsmen (68), 4 evil
  knights (99), 2 Banite clerics (60), the swordsmen's row touching ours, a wall behind us (as level 2's 14 for
  Player 198). Try 1 (Hold Person x2: both saved; melee drifted east): ALWYN dead in round 2. **Try 2 won**
  (`p201_8door`: TOMAS CSW and Heals in camp, KELVAN Mirror Image; NESSA's **Delayed Blast @group: fight.py put it at
  (28,16), no member within 2: the 4 knights and a cleric died**; TOMAS Silence on a cleric, ALWYN Prayer, KELVAN
  Entangle; melee): TOMAS unconscious (status 4, not dead), healed after. 10,233 XP each. Loot common: left.
- **Event 22 at (10,13)/(10,14) ("MORE MOANDER BERSERKERS!", script 70 8EE4)** fires when [0173] bit 2 is set (room 12's
  cultists, Player 199; read 0x43): 2 bits o' Moander + 5 Moander cultists, the cultists' knot W of us at (24-25,10-12),
  one among us. Try 1: TOMAS dead (his plan ran out and fight.py's melee walked him to the cultists). **Try 2 won clean**
  (`p201_22door`: Silence at (24,11) covered the knot (KELVAN at (26,11) outside), Prayer, Hold Person, Cone of Cold,
  fighters on the cultist among us, every caster GUARD after the spells; ALWYN Heal on TOMAS at 4). 6,395 XP.
- (8,14): a fight with 3 walking trees + a bit, no text (the drow, event 36, are spent: [0172] bit 32 set on level 3):
  won clean, 4,412 XP.
- Saves: `p201_8door`, `p201_8`, `p201_22door`, `p201_22`, **`p201_shrinedoor` (slot H: (5,12) facing N)**.
  Party: TOMAS 81, HALDOR 145, GARRET 73/138, KELVAN 95, ALWYN 92, NESSA 45/67, SHAL 53/104; 12 levels waiting.
  Spells left: TOMAS Heal 1, CSW 1, Prayer 4, Blade Barrier 4, Slay Living 5, Hold Person 1; ALWYN Silence 2, CSW 2,
  Blade Barrier 3, Slay Living 6, no Heal, no Prayer; NESSA Fireball, Meteor Swarm 2, Death Spell, Cloud Kill,
  Stinking Cloud 2, Confusion, Slow, Hold Person 1, Power Word Kill/Blind; KELVAN Magic Missile, Entangle.

## Player 202 (2026-12-15): rest set aside, the shrine won by turning

- Lab `~/gbr/player_lab/p202` (p201 without films or logs; ledger `p202.csv`; symlinks kept). Films `p202/films/p202_a..d.mp4`.
- **Rest first, tried at (5,12), (5,11), (5,10): every rest broke at 00:35-00:37 into the rest.** At (5,12): a bit + 2
  walking trees (won clean), then a bit + 4 Moander cultists (Silence @group at (30,13) on their row; won clean;
  `p202_rest2`). **The installed fight.py skipped the first foe in the roster (the bit)**: Coach 12's staged copy
  (`../coach3/shared_next/fight.py`) used from then on. Then three caster nests placed touching the party's N side,
  all lost: Banite cleric + 7 Black Mages (one Silence, a save each; NESSA dying, reloaded), F K assassin + 6 Red Mages
  (**fight.py's `@AT:X,Y` aims on empty squares behind the mages were refused** ("no target"); ALWYN and SHAL dead),
  Black Mages again (`@group` aims worked, ALWYN hit before her Silence; KELVAN and ALWYN dead). Three losses in a row:
  rest set aside (estimates `est_rest2.txt`, `est_rest3.txt`, `est_mages2.txt`).
- **The shrine (event 32, (6,12)) from `p202_rest2`:** camp CLW x9, PfE x4, Mirror Image NESSA/KELVAN, Barkskin, Bless;
  `p202_shrinedoor`; E. **4 vampires, 3 wraiths, 4 wights, 2 vampire clerics** (foesheet: all drainers) in three
  knots (5 on us, 4 NW, 4 SE). **TOMAS's and ALWYN's TURN in round 1 ended the fight**: wraiths and wights destroyed
  (status 8), the vampires and clerics fled (status 3); "CONTINUE BATTLE?" NO; "CORPSES ARE FROZEN IN DEATH". Won clean.
- **The sanctum (7,12): "OPEN THEM?" YES: "IMPALED BY LIGHT, EVIL SHADES WAIL AND PERISH"** (the fled vampires):
  10,266 XP each and the pile: +4 chain (34), +4 shield (37), +4 ring mail (32), +4 helm (41). Took the helm (TOMAS:
  no helm) and the shield (ALWYN: none); the armours don't beat the party's plate/banded: left. Save `p202_shrine`.
- **The sortie (event 15 at (4,11)/(3,12), script 70 8C17): Shal's bluff isn't offered in this state.** 8C17: [0171]
  (32 on level 8) = [0178] exits; then `COMPARE [0178], 31` / IF_GE: with [0178] = 255 it falls to [022D] = 7 and
  NEW_ECL 76, which shows nothing (seen at (4,11) facing N: no text). The guards' text and the bluff (-> "YOU HURRY
  PAST", NEW_ECL 67) need [0178] <= 31, which 837B / 8322 / 83F2 set when Shal has left once. The on-move code (81FB:
  event 15 with [0032] = 1) prints "AHEAD YOU HEAR MANY TROOPS MUSTERING. GO ON?" (YES goes on, NO steps back).
  **The stair (2,10) is in a pocket (2,10)-(3,10)-(2,11) whose only way in is (3,11), the gate (event 16, 8D03):**
  so the gate fight is forced. `walk.py 4 11` from (5,12) goes round by (3,12) and N into (3,11) (17 steps the other way:
  `--avoid "3,12 3,11 4,11"` to (4,12), then N).
- **The gate fight ("EVIL MAGES LEAP UP!", from (4,11) stepping W): 6 great margoyles (54 HP, 4 attacks to 1d10/2d8),
  4 Moander cultists (clerics 9: Hold Person, Blade Barrier), 3 evil champions (83), 3 Red Mages (56; Disintegrate,
  Fireball x2)** (foesheet 98 84 91 83). The same placement every try from (4,11): a NW knot of 8 at (19-23,6-7),
  8 among us (mage at (26,13) touching HALDOR). Tries (`p202_gatedoor`, `est_gate.txt`): 1 Silence @group (21,7),
  Meteor + Fireball @group (21,9), ALWYN dead r3; 2 Meteor `@AT:21,7` never aimed, TOMAS dead r1; 3 HALDOR (147 HP)
  dead r1 (the near mage's Disintegrate, most likely); **4 won**: Prayer, HALDOR killed the near mage, Meteor/Fireball
  @group, holds, MM; KELVAN unconscious (cured). Loot (+6 bracers, +4 scale, +1 helm) left. **Slot H = `p202_gate`**
  (level 8 (3,11) facing W). **fight.py `@AT:X,Y` is refused on an empty square behind foes** ((25,11), (29,11), (25,13):
  "no target"); on a foe's square it works ((26,11), (21,7)).
- Ledger `p202/p202.csv` (9 fights: 4 won, 5 lost). Films `p202/films/p202_a..h.mp4`.

## Player 203 (2026-12-15): the level 8 rest set aside (five lost breaks); the wanderer table read

- Lab `~/gbr/player_lab/p203` (p202 without films or logs; ledger `p203.csv`; symlinks kept). No films (only rest breaks).
- **The pocket:** walked (3,11) -> (2,11); KELVAN cured in camp 3 -> 28 (TOMAS CCW, ALWYN CSW; KELVAN's own CLW wasn't
  memorized). `p203_pocket`. **Then five rests, five breaks, five losses** (every rest broke at the first check):
  1 (2,11) FIX + REST, 00:42 into REST: assassin + 6 Red Mages, ALWYN dead r1; 2 the same, new seed: Banite cleric + 7
  Black Mages, ALWYN dead r2 (FIX had spent the clerics' combat spells: no Hold Person, no Silence); 3 (3,10) a short
  rest of fight spells only (`stage1.loadout`; the waiting queue is memorized first, so it didn't help): Red Mages,
  TOMAS dead r1; 4 FIX + REST: Black Mages, TOMAS dead r1 (3 mages down); 5 party reordered (ALTER ORDER: HALDOR,
  GARRET, TOMAS, KELVAN, ALWYN, NESSA: the fighters on the two squares the nest touches): Red Mages, ALWYN dead r1
  from 96/96, nobody else hurt, 3 mages dead (Disintegrate). Reload rule (a cleric's death): every one reloaded.
- **Level 8's rest (script 70, block 70; read, then seen):** on rest sets period 96 (5-minute steps: a roll every
  8 hours of resting) and the chance from 9862[[00A8]] (60; [002C] = 60 read in memory); a forced break (period 1,
  99%) when SHAL's [05FD] <= 50 ('HURT, SHAL MURMURS A SECRET': her journal entry 84). The rest loop (gametime.pas in
  the Pools of Darkness rebuild, read only) counts steps in a global that only a break or the program's start clears,
  and memorizes one spell at a time per caster (3 x level steps, plus a wait every 12th step): a full refill is ~30 h,
  so several rolls. **Seen: all 10 rests of Players 202-203 broke at the first roll** (60% each by the table: to look at).
- **The wanderers (on rest interrupted, 854F):** RANDOM 7 over a table of 7 kinds, each **used once** (mask [00A5],
  bit 2^i; all used -> cleared): 0 enormous spider + 8 giant spiders; 1 bit + 3 walking trees; 2 bit + 2 walking trees;
  3 greater otyugh + 5 otyughs; 4 dark lord + 7 swordsmen; 5 F K assassin + 6 Red Mages; 6 Banite cleric + 7 Black
  Mages. **`p203_pocket` has [00A5] = 159: kinds 0-4 used, so every break here is one of the two caster nests** until
  each is won once (seen: [00A5] 159 -> 191 at a Red Mage break). Both are placed in among us (mages on four of our
  squares) and act first; Disintegrate kills a full-HP cleric in round 1 (three of five).
- **Slot H = `p203_order`** (level 8 (2,11) facing W, the pocket; reordered; KELVAN 28/114, spells nearly gone).
  Question to the Lead (board Requests 15:17): go up unrested, keep trying the nests, or accept one Raise Dead.
- Tools: `restmap.py` read block 71 for level 8 (its key is `1:71:70`; the rest script is block 70's). opx prints 'a poll
  at OVR:00037 ... taken as a wait (add it to INPUT_SITES?)' after every boot.

## Player 204 (2026-12-15): level 8 rested unbroken in the closet (the rest chance is per square)

- Lab `~/gbr/player_lab/p204` (p203 without films or logs; ledger `p204.csv`; symlinks kept).
- **The Lead's first question (is the break table only the pocket's?), read and then seen:** the whole Red Tower is
  script 70 (levels 0-5 on map 70, 6-8 on map 71). Its on-step code sets [00A8] = the square's event byte & 63, and
  the rest reads its chance from a 40-byte table by [00A8] (our ecl.py listing names it 9862; the bytes as read from
  the DAX sit two lower: event e's chance is byte e+2 there). The wanderer kinds and their mask [00A5] are
  tower-wide. Per event: 0 (plain floor) 60%, 15 70%, 16 (3,11) 20%, **30 (a closet; its step text can say "IT SEEMS
  SAFE TO REST IN.") 4%**, 9, 10 and 25 0%, the shrine (32) and (7,12) (33) 100% (period 1: REST refused, nothing
  happens). **Seen:** at (6,12) [00A8] = 32, [002C] = 100, rest refused; at **(0,10) facing N (map 71 event 30: "A
  CLOSET.")** [00A8] = 30, [002C] = 4, period 96: `rest.py tower.loadout --full` rested a whole night unbroken: all at
  full HP, every slot full. After a load [00A8] is 0 (60%) until the party steps: step onto the square, then rest.
- Saves: `p204_shrine` ((6,12)), **`p204_rested` = slot H** (level 8 (0,10), rested, full).
- Not tried: the caster nests (no break came). [00A5] still 159.
- **Up (block 67, "THE WIZARD GATE SLAMS BEHIND YOU"):** level 8 (2,10) W -> level 9 (1,0) W (`p204_l9`). Upper tower map
  67: level 9 = rows 0-4, level 10 = rows 5-9, level 11 = rows 10-15; stairs are wall type 2: level 9 (11,2) W up ->
  level 10 (10,7) W ((10,7) E down). Block 67's rest: event 27 squares 0% ((2,0) beside the arrival; (5,9), (11,15)),
  else 10-30% (period 96), none while [0250] is set.
- **The Red Wizards' code word (Cluebook upper 5-6; script 67, read then played):** the order matters: event 11 (the
  antechamber, (12,7) from (12,8) N: "WAIT HERE?" YES, "SAY 'RED.'") **before** event 24 ((13,7), "YOU SURPRISE 2 RED
  WIZARDS": the fight sets [00B0] = 1); a later step on event 11 sets [00B0] = 2 and the lofts' door (event 4, (14,7))
  no longer asks. Then (14,7): RAP YES, type RED: block 77 8758, the covens destroy each other, treasure, [0251] bit 2
  (the Red Wizards disrupted), [00B0] = 3. The 2 wizards: Hold Monsters, Hold Person x2, Magic Missile: won clean.
  Saves `p204_reddoor`, `p204_rapdoor`, `p204_coven` (slot H, (14,7) E). Film `films/p204_red24.mp4`.
- **Marcus needs [0251] = 255** (event 3, (0-1,13), (2,14-15): else the spectral servant names the next undone bit, block 77).
  Bits: 1 event 10 (9 (10,1), "CULTISTS CHARGE!"); 2 the Red Wizards (done); **4 any Black Circle loft (event 15: set on
  entry, before the fight)**; 8 the fountain (event 16, (1,8): 2 bits + 3 Black Mages + 2 of 81); 16 event 19 (11 (7,11),
  (8,12), the Red Wizards' manufactory); 32 event 21 (11 (7,14), (8,15), the Black Circle's manufactory); 64 event 20
  (11 (9,13), the cult); 128 event 22 (11 (14,14-15), the diagram: set on entry). Event 17 ((1,7), (2,8), the formed
  circle: 7 mages less one per loft fought + 8 others) fires only when entered through a type-1 wall: (2,7) S (2,8) W
  (1,8) reaches the fountain without it.
- **The loft (1,5) from (1,6) N:** no "ATTACK THEM?" (not the sleeping loft): a Dark Lord + 4 Black Mages in a row
  touching ours. Hold Monsters, Hold Person, Magic Missile, Stinking Cloud, PWK on the last: **won, nobody down** (NESSA
  8 at worst, healed to 22; ALWYN 37). [0251] = 6, [00AF] = 1. fight.py's danger stop needed `--danger 0` for NESSA's PWK
  at 8 HP (the last mage). Film `films/p204_loft1.mp4`. **Slot H = `p204_loft1`** (level 10 (1,5) N; hurt: ALWYN 37,
  NESSA 22, TOMAS 62, SHAL 66, HALDOR 108).

## Player 205 (2026-12-15): rested at (5,9); the fountain won

- Lab `~/gbr/player_lab/p205` (p204 without films or logs; ledger `p205.csv`; symlinks kept).
- **Rest at a 0% square:** level 10 (5,9) ([00AA] = 27 on the step), `rest.py tower.loadout --full`: 600 min unbroken,
  all full (the loadout over-asks: 'no free slot' lines only). Save `p205_rested`.
- **The fountain (event 16, block 67 8F8E):** reached (5,9) -> (2,7) -> (2,8) S (a blank EXIT prompt on (2,8): Return;
  no circle) -> turn W (`k.py M Right`) -> (1,8). No question: 2 Bits o' Moander + 3 Black Mages + 2 Banite clerics.
  Camp at (2,8): NESSA Globe of Invulnerability + Mirror Image, ALWYN Bless; door save `p205_fountdoor`. Hold Monsters,
  Hold Person x3, PWK, Magic Missile, fighters: **won, nobody down** (ALWYN 43/96 worst). [0251] = 14 (bit 8).
  Pile: +2 banded, slings, flails, bracers (AC 6), staves, cloaks, robes; 9 darts +2 to NESSA (no weapon readied).
  Film `films/p205_fountain.mp4`. Save `p205_fountain` (slot H, (1,8) W).
- **Leaving the fountain room fires the formed circle, any exit** (block 67 9013: [00A1] = 1 and [024F] bit 32 clear;
  seen from (1,8) E into (2,8) and from (1,8) N into (1,7)); the room's other sides ((1,9) E, (0,8) N) are walls. So the
  fountain and the circle are one stretch: rest before the fountain. (0,9) event 5 ("THE CLERICS LEFT A FEW THINGS
  BEHIND", [024F] bit 64): boots +2 (GARRET), a cleric scroll (TOMAS), 3 jewelry; mace +2, sling, staff left.
- **Block 67's rest wanderers come in a fixed order** (8407: [00A7] counts 0-7, each entry from tables 9923/9929/992F;
  a new seed doesn't change the band): 1st a greater otyugh, a great margoyle, 4 otyughs (melee, easy); 2nd a
  swordsman, a Bit o' Moander and **4 Moander cultists** (Hold Person, Cause Critical: lost twice inside the fountain
  room, KELVAN held then cut down, NESSA Cause-ed, ALWYN killed at 2 and 11 before his own cure). Their band is next
  ([00A7] = 1 at `p205_fount2`).
- **The circle won** (est_circle): from `p205_fount2` (HP full after the otyughs' broken rest; NESSA without Globe,
  PWK, Mirror Image), camp at (1,8): Minor Globe, Bless; door save `p205_circledoor`; (1,8) N. The nest at (18-24,5-8),
  ours at (26-29,13-14): Silence 15' x2 on the mages (TOMAS, ALWYN), Entangle, **DBF x2** (NESSA) killed all six
  mages, the elementals and champions; Hold Person / Monsters on the rest. **Won, nobody down** (GARRET 20/138 after
  walking back past the elementals, Shal 16/104 ran in alone). Film `films/p205_circle.mp4`. Save `p205_circle`.
- fight.py: a cure cast at a member that walked off left the aim open ('no target'): aimed by hand (the cursor
  starts at the caster's view centre; arrows, T). The fighters walk into the foes by default (GARRET took 3 free
  blows walking back).
- Rested at (5,9) after the circle (0%, unbroken): all full. **Slot H = `p205_rested2`** (level 10 (5,9); [0251] = 14,
  [024F] = 120, [00A7] = 1: the cultist band is the next wanderer). Left for Marcus: bits 1, 16, 32, 64, 128.
- Ledger `p205.csv`: the fountain won; the circle 2 restarts then won; rests: 1 at (5,9) ok, 3 broken inside the
  fountain room (2 lost to the cultist band, reloads), 1 at (5,9) ok. No code-change difference.

## Player 206 (2026-12-15): bits 1, 128, 32; level 11

- Lab `~/gbr/player_lab/p206` (p205 without films or logs; ledger `p206.csv`; symlinks kept).
- **Event numbers:** block 67's ON_GOTO at 82FF takes [00AA] 0-based: event 10 is 8B2A ("CULTISTS CHARGE!", no
  question), event 9 (15,2) is 8AA2 (the vines question, then falls into 8B2A). Both set [0251] bit 1 before COMBAT.
- **Bit 1:** `walk.py 10 2` from (11,2) routed through (10,1) (event 10) and started the fight with no buffs and no door
  save (lesson: always `--avoid` the event square when walking up to it). 1 Bit + 2 swordsmen + 4 cultists + 2 walking
  trees, scattered among us: DBF @AT on the far knot (cultist + Bit), Hold Monsters, Hold Person x2, Cone of Cold,
  melee: **won, nobody down** (ALWYN 21/96). [0251] = 15. Pile: +2 banded, +3 tridents, +2 long swords, +1 shields
  (left: members full). Rested at level 9 (2,0) (0%). Save `p206_vines`.
- **The cultist wanderer** ([00A7] = 1) came walking, on the first step off (2,0): 4 cultists in a row beside us, the
  Bit, a swordsman. Silence @AT on two cultists each side (none of our casters inside), Hold Monsters held the Bit at
  the second cast: won, but **Shal died** (ran in) and TOMAS 2/81 (the swordsman and the Bit): reloaded `p206_vines`
  (new seed; it hasn't come since).
- **Up to level 11:** level 9 (11,2) W -> level 10 (10,7); level 10 (11,9) W "THE PATH GOES UP" -> level 11 (10,15).
- **Bit 128, the diagram:** (13,15) E -> (14,15): the bit is set with the first text; ATTACK / LISTEN / MOVE: MOVE (no
  fight). Event 12 ((15,14-15), circling it) is the cleric's line: not needed.
- **Bit 32, the Black Circle's manufactory** (est_bcman): camp at (9,15) (Globe of Invulnerability, Bless; door save
  `p206_bcdoor`), (9,15) W -> (8,15), ATTACK: 3 Black Mages placed beside our fighters, 2 Bits behind. Silence x2 @AT
  (TOMAS on (27,13), ALWYN on (25,11)), Hold Monsters, melee: two mages dead in round 1; **won, nobody down** (KELVAN
  100/114). [0251] = 175. Pile: bracers AC 4 (x2), cloaks +1, staves +2, darts +2 (left). Film `films/p206_bcman.mp4`.
  Rested at (11,15) (0%): save `p206_rested1`.
- **Bit 16, the Red Wizards' manufactory** (est_redman; event 19, block 67 911C, the bit set on entry): reached only
  from (8,11) (S into (8,12) or W into (7,11); the way runs (9,15) W, (8,14), (7,14), (6,14), up column 5, row 10 E).
  2 Bits (81 HP, 4x 4d8, move 12), 2 Red Mages (Disintegrate), a Banite (Slay Living). **Three round-1 restarts**:
  from (8,12) NESSA (at the west edge, (25,11)) killed twice in round 1 (a Bit runs round to her) and ALWYN once (96 HP
  in one blow: a kill spell); from (7,11) TOMAS (AC -13) killed in round 1 by a spell. **Won clean** from (7,11) with
  Prayer cast in camp before the door save (25 min; `p206_reddoor2`), new seed: NESSA DBF @AT the east knot (mage +
  Banite + Bit), Silence @AT on each mage, Hold Monsters on the Bits, fighters held in line in round 1 (Coach 13's
  `--hold all`), then let go: Shal 89/104 worst. [0251] = 191. Film `films/p206_redman.mp4`. Rested at (11,15): save
  `p206_rested2`.
- **Bit 64, the cult** (est_cult20; event 20, (9,13) from (9,14) N, the bit set on entry): camp at (9,14) (Globe,
  Mirror Image, Prayer, Bless; door save `p206_cultdoor`). 10 cultists + a Banite: five in a line against us, six in a
  knot at (31-35,10-14): **DBF @AT:33,12 killed all six**; Hold Person x4 and melee on the line. ALWYN and Shal fell
  (dying; unconscious at the end); fight.py won't cure with no foe standing (it guards), so NO ended it and TOMAS's Heal
  in camp brought them back. Wave 2 at once ("FRAGMENTS OF MOANDER SPRING TO LIFE!": 3 Bits): Hold Monsters, melee:
  won. **[0251] = 255.** Film `films/p206_cult.mp4`. **Slot H = `p206_cult`** (level 11 (9,13) N; HP full, spells
  spent). Next: rest at (11,15), then Marcus (event 3).
- Ledger `p206.csv`: 5 fights won (one a reload for Shal's death), 4 round-1 restarts (the Red Wizards' manufactory), 3
  rests at 0% squares. No code-change difference.

## Player 207 (2026-12-15): Marcus won

- Lab `~/gbr/player_lab/p207` (p206 without films or logs; ledger `p207.csv`; `castat.py` patched for Coach 13's
  fight.py: `hold=''`, `walk=False`). Script listings `ecl67.txt`, `ecl77.txt` (tools/ecl.py dis --pools).
- Walked (9,13) -> (11,15) through (10,14) (event 8: the Black Mages' return needs [009B] = 1; it was 0) and rested
  full (`p207_rested1`). Event 31 ((3,12), (3,14), (1,12)) is past the ON_GOTO's 31 entries: it falls into 8362
  (Shal's low-HP line), harmless. Event 21 with bit 32 set and [009C] = 0: "TORN BEASTS", harmless.
- **Marcus** (est_marcus): event 3 = 85DF: [0251] = 255 -> [022D] = 3 -> NEW_ECL 77, ON_GOSUB 3 = 835C: four COMBATs
  in a row, no question, no rest: (1) 5 spectres + a banshee; (2) 4 Minions of Bane, a Bit, 2 Banite clerics, a
  cultist; (3) 4 Evil Champions, 3 Fire Knife assassins, 2 Red Mages, a cultist (treasure); (4) Marcus (cleric 13:
  Energy Drain, Flesh to Stone, Harm), 2 Black Mages, 3 minions (treasure). Losing or fleeing any -> 8706.
  Camp at (2,13): Globe, Prayer, Protection from Evil 10', Bless; door save `p207_mdoor`; (2,13) W.
- Try 1: won, but GARRET died in wave 4 (entered at 43/138 between two minions) and Marcus drained KELVAN: reloaded.
- **Try 2 won with nobody down** (film `films/p207_marcus_t2.mp4`): wave 1 TOMAS + ALWYN TURN (all 5 spectres fled;
  CONTINUE BATTLE? NO ends it as won); wave 2 DBF @AT:34,12 (both Banites dead), Silence + Hold Person, Hold Monsters
  held the Bit; wave 3 DBF @AT:20,12 and @AT:32,19 (both knots, 10 foes), Silence on each Red Mage; Shal ran into the
  south knot (1 HP): held the foes round her, TOMAS walked to her and Healed her in the CONTINUE BATTLE? YES round;
  wave 4 DBF @AT:20,12 (west mage + minion dead, Marcus 32), Hold Person the near mage, ALWYN Heal GARRET 35 -> 137,
  melee. **[0250] = 1: "SHAL AND PETRA MEET", 1,500 XP; "GO TO THE TEMPLE WITHOUT DELAY".** Taken: Ring +3 (NESSA,
  type 59: Ring of Wizardry?), the two type-66 "Darts" worth 1,500 (TOMAS; the Elixir of Youth?), Mace +4 (ALWYN),
  Cloak +1 (GARRET). **Slot H = `p207_marcus`** (level 11 (1,13) S; spells mostly spent; KELVAN 87, NESSA 51).
- fight.py's touch Heal found no target three times (a diagonal neighbour; Shal as target): castat.py worked (board,
  to the Coach). No code-change difference. Next: the Vessel (event 7 at (13,9), 895F -> NEW_ECL 75).

## Player 208 (2026-12-15): the Vessel, Limbo, into Moander

- Lab `~/gbr/player_lab/p208` (p207 without films or logs; ledger `p208.csv`). Listings `ecl75.txt`, `ecl18.txt`.
- **The tower's clock** (*code*, block 67 on move 0x8119-0x813D, table 0x9935 = 13, 23, 31, 36, 40, 43; [00AE] the steps
  since Marcus (zeroed at 77's 0x85BE), [00AD] the shudders): at those step counts THE TOWER SHUDDERS, then at the sixth
  it crumbles (DAMAGE to all). **No rest clock**: resting doesn't count; after Marcus the rest handler sets [002B] = 1
  (breaks at once). Seen: no shudder by step 15 (the increment after GOSUB 0x9854 seems gated by its last compare);
  19 steps (1,14) -> (11,11) temple (journal 56) -> (13,9) the Vessel: no fight on the way.
- **The Vessel (block 75)**: no fight. 'JUMP ON, YOU FOOLS!' JUMP / WAIT (three WAITs: the tower falls on you); JUMP
  -> Shal joins, the tower falls, the ichor ebbs -> **Limbo (block 18)**: Shal's thanks, **the vorpal long sword**
  (type 73, shows LONG SWORD +3; HALDOR readied it), Shal leaves. Elminster: HEAL TRAIN STORAGE REST MOVE ON.
- Trained in Limbo (all; NESSA learnt Monster Summoning), rested full (NESSA's 6th-9th all memorized here: not
  Player 175's 5th-level limit), `moander.loadout` (+1 DBF slot, +PWB, the clerics +1 Heal).
- **Moander costs the kit** (*code*, b18 0x874D -> 0x96D6): from the Realms side ([00A2] = 0) the gate takes every
  item with a plus except types 65 and 73. So **all 60 magic items deposited** with Elminster (`storage.py deposit`;
  back with `storage.py take "0:13 1:10 2:10 3:9 4:10 5:8"`, lab `stored_limbo.txt`). Kept: the vorpal sword, NESSA's
  Ring +10 (type 65; the Ring +3 type 59 from Marcus is not the Ring of Wizardry: stored). Saves `p208_limbo`
  (before the rest), `p208_stored` (camp, rested, stored).
- **Into Moander** (b18 MOVE ON -> MOANDER -> NEW_ECL 52): every kept item survived. Arrival: the depression (7,10)
  of block 52 (a map holding all the minis; (7,10) event 10 = the gate back to Limbo); (7,9) "CLIMB OUT?" YES ->
  **block 51, Moander's overland** (38x15; table at 0x8B23, rows of 38; 0 = nothing to walk on; 31-38 sites, [0224]
  = value - 30): **31 (15,13) the great wound (Aeghwaet), 32 (29,7) the lips (mouth), 33 (4,2) the wall of flesh
  (cult), 34 (32,8) the tear duct (brain), 35 (12,4) the depression, 36 (34,13) the hair (priestess), 37 (27,11) the
  ear (hermit), 38 (21,3) a deep wound**. Lab `ovplan51.py`, `ovto51.sh X Y` (Player 176's planner for block 51).
- Wandering band on the way to the Ear, (19,4): 5 Bits o' Moander (63, 63, 63, 72, 81). The party bare-handed but
  HALDOR. Hold Monsters held 2; HALDOR (MELEE) walked alone to the unheld one; four Bits died (Cone of Cold) but the
  large Bit's poison killed HALDOR: **reload `p208_stored`** (the reload rule: a fighter, short replay). Not saved over.
  Lesson: no member alone into Bits; keep the party a block, hold first, then strike held ones.
- No code-change difference. Next (Player 209): reload, the Ear first (the hermit's +4 gear, training, rest).

## Player 209 (2026-12-15): Moander bare-handed; the Ear's Bits set aside; the cult next

- Lab `~/gbr/player_lab/p209` (p208 without logs; ledger `p209.csv`, page row 58). Cluebook pp.58-59 read.
- Moander again from `p208_stored`: two wandering bands of **Minions of Bane** on the overland (flee failed both times):
  (18,4) 6 minions (45-54): **won clean** (DBF x2, Fireball, Power Word Kill; they keep their range and strike 22-45 a
  blow from afar); (21,11) 3 caster minions (36): won clean. Fire works on them. **Cone of Cold and Ice Storm did
  nothing in these calls; not a resistance finding**: fight.py's Cone @MINION aim (Coach 14 fixed the Cone wedge, 19:10).
- **The Ear (block 52)**: entering it from the overland (27,11) puts the party at (15,5) facing W; the hermit (event 7,
  ECL 98EB: TALK -> XP, journal 58, the armour, then TRAIN at the Ear's init 838D) sits at (14,2), reachable **only through
  (13,4)** (event 32 -> 9885: BITS OF MOANDER BREAK AWAY, 3 Bits (72) + a large one (81), **the same fixed placement
  each time**: B next to the party, D 2 squares NW, A and C 6-8 squares SE). Rested there (`p209_ear`, slot kept, camp
  at (15,5)). Leave: face E at (15,5) and step (DO YOU WANT TO LEAVE? YES).
- **Lost three times** (`est_bits_ear.txt`): a Bit's turn kills a member at AC 6 (KELVAN 116 + ALWYN 98 in one round;
  ALWYN 98; GARRET 141 in one turn), and a far Bit charges and strikes before NESSA's turn in round 1. foesheet: Bit
  4 attacks 4d6, THAC0 8, AC 0, HD 16 (large 4d8, HD 18): Death Spell and PWK don't reach them. Hold held only the
  adjacent one.
- **No shop from the rope**: Limbo's DOWN ROPE lands at (5,12) of block 17; Phlan is still "CRATER OF PHLAN" (8334, no
  entry), and the Moonsea (4) and impassable squares (5) cut the south shore from Zhentil Keep, the Steading and
  Mulmaster (block 17 grid, rows at 0x99B0). Plain armour (it survives the gate) isn't reachable this way.
- A third band, 6 minions at (17,10), killed TOMAS (AC 6 again): reload. **Slot H = `p208_stored`** (Limbo).
- **The cult next** (Player 210): the entrance's 13 cultists (b52 818E: YES/NO both fight; MOANDER CULTIST: cleric 9,
  AC 10, 72 HP, melee 1d2, spells Hold Person, Cause Critical, Poison, Blade Barrier): Hold Person + strikes on held
  ones, Silence 15', DBF; then the woman (event 25? 9180: scimitar +4, scale mail +4), the belongings (94FD: Boots of
  Speed, shield +2, ring mail +2, helm +2, long sword +3). Rest only in the Ear, the heart's entrance, Aeghwaet's.
- No code-change difference.

## Player 210 (2026-12-15): plain armour by save edit; a patrol won; the cult's entrance lost twice

- Lab `~/gbr/player_lab/p210` (p209 without logs; ledger `p210.csv`). Coach 14's fight.py installed (shared).
- **Gear edit** (the Lead's 19:17; Jeremy's 2026-12-11 rule): `p210/plain_edit.py`: plain **Plate Mail** and **Shield**
  (the game's own ITEM0.DAX block 1 definitions 40 and 43, copied whole as a shop copy does, readied) appended to
  HALDOR, GARRET, TOMAS, KELVAN, ALWYN's .THG (the loader reads 63-byte records to the end of the file; .SAV +0x1A6
  raised); `plain_weapons.py`: plain Long Sword (GARRET, KELVAN), Mace (TOMAS, ALWYN), Quarter Staff (NESSA) (defs 28,
  16, 24; the Lead named armour; weapons added under the same rule, nobody held one). In the game: AC 6 -> **-2**, move 6,
  KIT ready; **the gate kept them** (Limbo -> Moander). Saves `p210_plain`, `p210_armed`, `p210_moander` (the depression).
- **Overland (8,4): a human patrol** (WAIT failed; TALK never works here: best CHA x 3 - 105 against d100, b51 8442):
  4 Dark Lords (102) + Banite cleric + Red Mage: **won clean** (DBF, Fireball, Hold Person x4; 6,916 XP each). Pile: 4
  Plate Mail +3, 4 Helm +1, 4 Long Sword +3, Banded +2, Flail +2, Bracers (+6), Quarter Staff +2, 2 mage scrolls (3
  spells each), Elixir of Youth. Readied: **AC -6** HALDOR GARRET TOMAS KELVAN (plate +3, move 9), ALWYN -3 (banded +2,
  move 12), NESSA 0 (bracers); the plain plate and swords dropped (shields kept). NESSA's staff +2 refused (hands: a
  mirror readied). Rested on the overland (7,9): **slot H = `p210_ov_rested`** (full, 4 squares from the cult).
- **The cult's entrance** (`est_cult_entry.txt`; b52 818E: NO -> 824A at once; YES -> dragged to the pallets, RESIST
  YES -> the same 824A, 13 x mon 84): **try 1 (NO)**: the 13 stand mixed among us in a diagonal corridor; Prayer + Holds
  held 1, GARRET -69 in a round, KELVAN held: restart. **Try 2 (YES)**: we are a knot on the north wall, 7 in a row right
  below us, 6 in a diagonal line west; **NESSA's DBF killed all six of the west line**; ALWYN held in round 1 and a
  cultist **Blade Barrier on 5 of our 6 squares** (terrain.py: 26-28,11-12, 'NOT 2x2'): HALDOR -89, NESSA 68 -> 5,
  TOMAS 83 -> 8 -> dead while the fighters walked out west: reload.
- Six levels wait (one each): the hermit in the Ear trains.
- No code-change difference. Context ran out after try 2.

## Player 211 (2026-12-15): the cult's entrance, tries 3-8 lost; the Blade Barrier rules; party order sets the pocket

- Lab `~/gbr/player_lab/p211` (p210 without logs; ledger `p211.csv`; `t1turn.sh N` = one fight.py call that keeps the
  plan's LEFT in `plan_t3.txt`). Estimate and every try: `p211/est_cult_entry.txt`; logs `fight_cult3..8.log`.
- **Rules read in Talonius' Pools rebuild (read only):** Blade Barrier = a 2x2 (the aimed square, E, SE, S), 8d8 at the
  cast (save for none), then **8d8 with no save at every round's end and on every step into a blade square**, for
  caster level x3 rounds; **Dispel Magic clears only Stinking Cloud / Cloudkill, not blades**; Globe / Minor Globe stop
  levels up to 4 / 3 (not a 6th-level barrier; they do stop Hold Person). **The AI aims an area spell at the square
  scoring +1 per foe affected and -10 per one of its own side.** Prayer: +1 on our saves, -1 on theirs; Protection from
  Evil: +2 on saves against an evil caster. Hold Person is the AI's top priority (7).
- **Seen:** a held member struck once is slain (GARRET 141 -> 0, try 5); a member damaged by blades this round has **no
  CAST** (TOMAS, try 7); the round-end tick is real (~36 each a round). **The YES path's pocket follows party order**
  (slot 1 (27,12), 2 (26,12), 3 (28,12), 4 (26,11), 5 (25,11), 6 (27,11), walls N and E; slot 6 is boxed in); the
  cultists' two barriers land on 26-28,11-12 in round 1 every time; only slot 5 stays clear. ALTER ORDER now HALDOR
  ALWYN GARRET TOMAS NESSA KELVAN: **slot H = `p211_ordered`** (overland (7,9), full; NESSA on the clear square).
- **Tries:** 3 (YES; holds) and 4, 6 (YES + Jeremy's barrier: ALWYN's at (25,13) halves the row; TOMAS's lost) restarts;
  5 (NO, corridor): no barrier on us, but three held at once and a held GARRET slain; 7 (ordered): round 1 good, ALWYN
  held + slain r2; 8 (ordered, TOMAS out west in r1: untouched): 7 cultists down by r2, then the pocket's fighters ate
  barrier + ticks and two were held: lost. Best so far: 8.
- No code-change difference. Notes for Coach: fight.py's delayed BLADE BARRIER @AT fallback 'foe' landed on empty
  squares (try 5); KELVAN 'guards' in a blade square (no step-out rule).

## Player 212 (2026-12-15): Jeremy's three filmed tries at the cult's entrance, all lost; Protection from Evil can't be carried in

- Lab `~/gbr/player_lab/p212` (p211 without logs; ledger `p212.csv`; estimate and every try `est_cult_p212.txt`; logs
  `fight_p212_t1..3.log`; `t1turn.sh` takes the log name from `FLOG`). Films (one per try, copied to
  `/mnt/d/ai_projects/goldbox-reforged/.lab/for-jeremy/`): `p212/films/p212_cult_t1.mp4` .. `t3.mp4`.
- **Protection from Evil:** the clerics' Detect Magic and Neutralize Poison slots were cast off in camp (no unmemorise
  in the game or rest.py), then rested (`pfe.loadout`): PROTECTION FROM EVIL x2 and PROTECTION EVIL, 10' RADIUS x2
  each. Rebuild (read only): cleric PfE lasts 3 rounds/level, the 10' one 10 rounds/level, **both single-target in
  camp**; +2 saves and -2 to an evil attacker's roll. All eight cast at (5,3), one step from the entry (door save
  `p212_door`): **every one is gone right after the first YES at the wall of flesh** (seen in try 1's fight, then a
  replay with fx.py at each prompt). Nothing between the wall and the fight allows a camp: option (a)'s buff can't be
  carried in (in the fight: castTime 4 and 7).
- **Tries** (no PfE): **1** try 8's plan (ALWYN's barrier on I/E, DBF west, TOMAS out, KELVAN out r2 through one blade
  step 48->6, Healed): GARRET held in the blades, the round-end tick killed him. **2** ALWYN's round-1 barrier on C
  (28,13) instead (C G K M: C and G dead in round 1); a Fireball at (22,13) cleared DBF's four west survivors; HALDOR
  (40) MV:26,15 walked the diagonal into the blade at (28,13) and fell. **3** as 2; one pocket barrier only (KELVAN out
  free); the west survivors walked up and ALWYN was held beside one; a third cultist barrier at a round's end killed
  KELVAN (12) and dropped GARRET (39). 11 losses in all: stopped at `p212_door` (slot H) for the Lead's edited pass.
- **Seen:** a Blade Barrier must be aimed at a figure: (28,13) refused once its cultist had died ('no TARGET there'),
  and the spell was lost; Dispel Magic @member aims 'no target' (lost, twice). **fight.py MV:X,Y's path counts blade
  squares as open** (an equal-cost route took HALDOR into one): board, to the Coach.
- No code-change difference.

## Player 236 (2026-12-16): the bell's test is facing; the clock's deadline path; the finale's first fight lost three times; Resist Cold memorized, Mahasvad won again

- Lab `~/gbr/player_lab/p236` (p235 without logs). New: `es_route2.py` (fewest N/W steps onto id<10), `pace.py` (E/W
  pacing that runs the clock), `finstart.sh` (restore `p236_buffed`, new seed, the deadline step, the grab, COUNTERMAND
  YES, to the fight's first menu), `restrc.sh` (restore `p234_mahdoor`, Blesses cast away, rest for Resist Cold x4 each),
  `memo2b.py` (memorized spells outside a fight), `st.py`, `finale.loadout`. Estimates `est_finale1_p236.txt`,
  `est_mah_p236.txt`; logs `fight_p236_f1*.log`, `fight_p236_mah.log`.
- **The bell's defenders' test** (73 8A8D, *code*, Talonius' Pools VM read only): [0011] reads the facing / 2 in a
  dungeon (N0 E1 S2 W3): E and S exit; **any N or W step onto an id<10 square calls them** (*seen*: (5,0)->(4,0) W
  fought; Player 235's 'not' was wrong). The best walk to the pool has 8 such steps (es_route2.py). **No REST in block
  73's camp** (SAVE VIEW MAGIC ALTER EXIT) and block 74's rests always break: no re-memorizing after Mahasvad.
- **The deadline path** (*code* 65 80B4-8695, 73 83F9-8484, 75 8025/859A): at the clock's end Gothmenes transports the
  party to (8,8) facing E with [0254]=1 (dead at 6, one a step); E to (9,8), turn S, press forward: the grab as usual
  (TOMAS; GO ON? NO; RING YES), then NEW_ECL 75 straight to 85DD (the trade offer skipped; the same three fights).
  Pacing E/W (5,0)-(6,0) runs the 77 strikes with no fight (~5 min). Chosen over the 8 bell fights (route choice).
- **The finale's first fight lost three times** (07:52-08:02; Part III: question 5, the targets, wrong): COUNTERMAND
  leaves TOMAS at 8-11 HP; 'somewhat' (7 dracoliches, 5 bits, 13 minions, 9 pets) or 'many' (5/4/11/9). Try 1 TOMAS
  killed before his turn; try 2 wiped in round 3 (ALWYN's Heal found no target; DBF no clear spot once they closed);
  try 3 KELVAN dead and TOMAS 89 -> 4 in one foes' turn without contact. **The dracoliches' breath (cold) does it**:
  DBF, Meteor, Cone, TURN did nothing to them; NESSA (Fire Shield HOT, Minor Globe) never touched. DBF does kill
  minions and pets (3 + 2 a cast).
- **The fix in hand: Resist Cold** (cleric 1st level, in Pools' list). From `p234_mahdoor`: Blesses cast away, rested
  690 min (one rest broken by a band of banshees and liches: reloaded with a new seed), **Mahasvad won again** (fighters
  in melee, nobody down), into block 73. **Kept: `p236_rc73`** (slot H: (5,0) N, block 73, clock 1/77, Resist Cold x4
  per cleric, Heal 6+4, DBF x5, Meteor x4). Also kept: `p236_clock77`, `p236_buffed` (the old memorization).
- **Next try's plan**: pace.py 77; camp: Resist Cold on all six, Prayer, Prot Evil x4, NESSA Mirror/Shield/Fire Shield
  HOT/Minor Globe, Barkskin; deadline; finstart's grab; round 1 TOMAS HEAL@TOMAS, NESSA DBF on the minions; fighters
  melee the dracoliches when they close. Lead's stuck rule (08:07): about 10 tries or an hour of losses, then the best
  door save for Jeremy and on to Gateway.
- **A difference that needed a code change: no** (no comparison with ours).

## Player 235 (2026-12-16): block 73 listed (the clock, the Crystal, the finale); healed in camp; the bell's defenders lost once

- Lab `~/gbr/player_lab/p235` (p234 without logs). New: `ecl73.txt`, `ecl74.txt`, `ids73.py` (every square id),
  `es_route.py` (a route that never steps W/N onto an id<10 square), `heal_loop.sh` (small cures on the most wounded),
  `est_band73_p235.txt`, log `fight_p235_band.log`. **Kept: `p235_healed`** (slot H: (5,0) block 73, everyone at full
  HP, the 9 Heals and every attack spell kept; clock 1 of 77).
- **Block 74's init ends in NEW_ECL 73: the inner palace is block 73** (geo 65's map). *code*: the per-step script
  (85F0) strikes the clock every second step ([01CE] up to [01CD] = 77, so ~150 steps); casting in camp doesn't move it
  (*seen*: 1/77 before and after 25 cures). At the limit: NEW_ECL 65 with [01D0]=255, Gothmenes returns.
- **The Crystal** (*code* 73 80E1-8484): on a pool-edge square (id 13: (9,8) (10,8) (8,9) (8,10) (11,10) (10,11))
  facing the pool, YES, WHO = the ring bearer ([0303] = TOMAS); 'TUG AT A POCKET, GO ON?' NO, then 'PUT ON THE RING?'
  YES: he grabs it ([01CF] is 0): 500 XP, the clock set to 6 more strikes. Any other hand takes the pool's damage.
- **The finale** (*code* 65 80B4-8488, 75 85DD-97A5): Gothmenes offers Elminster for the Crystal: NO twice; block 75:
  COUNTERMAND YES (the holder drops to 1-16 HP; most rolls drive back 'many': 5 dracoliches, 4 bits, 11 minions, 9
  pets, else 7/5/13/9; NO: 11/9/13/7); then Xoham (2 x id 95, id 94, 4 beholders, 3 if anyone is down); then
  Gothmenes' offer of the word: **answer NO** (YES ends in death or a harder fight); his fight with our magic stopped
  (Gothmenes, 2 x id 28, 8 minions, 2 bits). **No rest between the three.** Without the Crystal at the deadline the
  party is sent to the pool with ~4 steps to grab it ([0254]).
- **The bell's defenders** (73 8A8D: 5 minions 45 HP + 2 dracoliches): stepping W onto an id<10 square brought them
  twice ((7,3)->(6,3) on a strike step, (5,0)->(4,0) not); a N step (7,1)->(7,0) didn't. The test ([0011] not 1 or 2)
  isn't understood: open. Fought once: NESSA's DBF killed the 5 minions; **Meteor Swarm and Cone of Cold did nothing to
  the dracoliches** (80/80 after both); their breath took NESSA 70 -> dead at 9 squares: reloaded (loss 1).
- **A difference that needed a code change: no** (no comparison with ours).

## Player 234 (2026-12-16): the stewards' band won; the legion lost (the one try); Mahasvad won, nobody down; into block 74

- Lab `~/gbr/player_lab/p234` (p233 without logs). New: `reach65.py` (every square a route reaches, with an avoid
  list). Estimates `est_stew_p234.txt`, `est_legion_p234.txt`, `est_mahasvad_p234.txt`; logs `fight_p234_stew`,
  `_leg`, `_mah`. Saves kept: `p234_rested` ((5,6), full), `p234_legbuff`, **`p234_mahdoor`** ((6,0) facing W,
  rested and buffed, before NEW_ECL 74), **`p234_ecl74`** (slot H: (5,0) N in block 74, the clock running).
- **Skipped by the Lead** (06:38, 06:45): the dragons (5,7) and the legion (7,5), optional (XP only), after five
  losses; the beholders' lair (9,0)/(10,1) given one try through the legion.
- **The lair can't be reached without a set fight** (*code*, walk.py's map, every square tried): the east and south
  half is reached only through the legion's (7,5) (the door from (6,5)) or the dragons' (5,7) square; the first step
  on either shows the text only, any later forward press starts the fight. The lair's TREASURE (91D2): 20 platinum,
  3 gems, 2 jewellery, 8 items (ids 163, 165, 228, 140, 95, 110 x3).
- **A broken rest at (5,6)**: 9 Bane minions in a line against us (6 x 45, 2 casters 36, one 54). DBF on the back
  knot killed the casters; Hold Monsters, Heals; NESSA fell to 0 (bandaged by GARRET: CONTINUE BATTLE? YES, then
  BANDAGE): **won, nobody dead**. Rested again (975 min).
- **The legion, the one try: lost** (HALDOR dead, ALWYN dying). Four knots of six round us (N, E, S, W; each a Pet and
  two 36-HP casters); S8: no cover from more than one knot, Blade Barrier's reach 3 too short. Round 1 the foes didn't
  act; NESSA's DBF took 4 of the E knot. TOMAS's two Silences went onto foe figures (the game offers only figures),
  ALWYN's had a casting time; **Silence 15' moves with its target: a silenced foe walked next to NESSA and she had no
  CAST in round 3** (*seen* once); one foes' round took HALDOR 126 -> 0. Part III: question 4 (our tools) wrong.
- **Mahasvad** ((5,0) id 10, 9348): the square's script tests the wall picture ahead ([0032]), and turning doesn't
  run it: **face N (the secret-door picture, type 5) and press forward**: the game runs the move and square scripts on
  every forward press, even into a wall (*code*, Talonius' Pools main loop, read only; seen). ELMINSTER: FIGHT.
  NESSA's Meteor Swarm (casting time) landed with him next to us: ours took ~40-85 each (or his Cone); the fighters
  finished him (117 HP) in three rounds: **won, nobody down**. GIVE_EXP, then NEW_ECL 74: Gothmenes winds the
  **Tantalus Clock** ('in about an hour') and leaves; Xoham the beholder stays.
- fight.py: a member with no GUARD in her menu (NESSA, round 3 with Mahasvad) loops 'guards'; END (`e`) by hand.
- **A difference that needed a code change: no** (no comparison with ours).

## Player 233 (2026-12-16): the dragons lost twice more, the legion twice: five losses in a row, stopped for the Lead

- Lab `~/gbr/player_lab/p233` (p232 without logs). New: `dragstart.sh` (restore `p232_dragbuff`, new seed, onto the
  dragons, horn, the fight's first menu), `legstart.sh` (the same for the legion: walk to (6,5), E, talisman).
  `avoid65.txt` now has (5,7) too. Estimates `est_dragons_p233.txt`, `est_legion_p233.txt`; logs `fight_p233_drag`,
  `_drag2`, `_leg`, `_leg2`, `_leg3`.
- **The dragons and the legion are optional** (*code*, ecl65 8F6E-9121): their shared win (9107) sets only [009D] 1
  (one rest rule) and [0258] 2 (the voices); no TREASURE; the inner palace (9348) tests [0098] (a wall ahead) only.
  XP only. (5,7) once seen is fought on any later step there or move on it ('FLY FORWARD'); the legion square the
  same (a turn on it in MOVE mode opened 'CHARGE' with no surprise and [001B] 100).
- **The dragons, tries 2 and 3** (every member held, as the post said; horn checked: [002E] 2, [001B] 40): the
  surprise gives about two of our rounds; NESSA's DBFs killed 3 each (6 of 16); then one foes' round took ~60 from
  most members: try 2 both clerics dead in round 2 (they guarded at their round-2 turns: one long call hid it), try 3
  ALWYN's Heal lost to a hit, GARRET dying, then HALDOR dead (101 -> 0 in one round).
- **The legion** (ALWYN's talisman: 'BRANDISHES', [001B] 40): 5 Pets of Kalistes 59, 6 x 54, 5 x 45, 8 casters 36,
  **scattered all round the field** (x 16-38, y 5-20), not one knot: each DBF took 1-3. Try 1 (all held): the casters'
  Cone of Cold / Ice Storm (~65 a hit; NESSA's Globe doesn't stop 5th level) took both clerics to 13 and NESSA dead in
  round 3. Try 2 (fighters MELEE, the casters by MV: no path; MELEE took the nearest Pets): TOMAS 89 -> 10, NESSA's DBF
  lost to a hit before her turn, 20 of 24 still up: stopped.
- Part III (all four): question 5 (moves: who acts first): the foes' casters and breaths come before our casters and
  spoil their casts (4 casts lost in 3 fights); question 3 (the ground): a surrounding scattered ring has no knot for
  area spells. The party has 5 levels untrained (HALDOR, ALWYN, GARRET, TOMAS, NESSA +1); the breach (87D9) leads
  back to Dark Phlan, but Limbo's trainer means re-entering Bane's Land, which destroys plussed items (Player 230).
- **Stopped at five losses in a row: the Lead's ruling asked on the board** (skip the optional fights and go to
  Mahasvad at (5,0), or a new plan). Slot H = `p232_dragbuff` again (unchanged).
- **A difference that needed a code change: no** (no comparison with ours).

## Player 232 (2026-12-16): through the wall into the palace's antechamber; Sasha's rakshasas and a stewards' band won, nobody down; the dragons lost once

- Lab `~/gbr/player_lab/p232` (p231 without logs). New: `ids65.py` (event squares by id), `rt65.py` (a route with
  avoid list, squares printed), `map65.txt`, `palace.loadout` (NESSA's palace set: DBF x5, Meteor x4, MI x2...),
  `avoid65.txt`. Estimates `est_band_p232.txt`, `est_sasha_p232.txt`, `est_dragons_p232.txt`; logs `fight_p232_band`,
  `_sasha`, `_stew`, `_drag`.
- **Dark Phlan had a 6th random band**: (0,12) at the inn's way back, 6 Bane minion casters: one DBF, won. The band
  test (64: 871C, COMPARE [0099],5 IF_GT EXIT) still fires at [0099] 5; at 6 none came in 26 steps. Rested at the
  inn twice (`p232_inn2`). (14,12) E reaches (0,12) by `m` Right Right Up Up (walk.py finds no route over the wrap).
- **Block 65 ids** (*code*, [002D]&63 into 8836's ON_GOTO, from 0; `ids65.py`): 0 Sasha (4,4) (9,9) (10,9) (15,9)
  (9,10) (10,10), first one only; 1 quiet halls; 2 the stewards' table (a step chance, 45 falling by 5; also every
  broken rest: 876C); 3 voices (4,2) (2,4); 4 dragons (5,7); 5 legion (7,5); 6 (8-10,4) (3,8) (4,9) (3,10): 1 in 6 a
  stewards' fight; 7 **beholders' lair** (9,0) (10,1) (then the remains' treasure); 8 empty chamber (1-2,8)
  (0-2,9) (0-1,10): resting there brings two set fights; 9 secret door (3,0) (4,0) (0,3) (0,4); 10 inner palace
  (5,0) (0,5) (8,7) (7,8): only facing a wall (wallAhead [0032] not 0), Elminster = Mahasvad; **11 (9,7) (8,8) (7,9):
  NEW_ECL 74 at once: avoid**. From (0,0) every way to the dragons/legion crosses (4,4) (Sasha).
- **What the objects do** (*code* + Talonius' Pools VM, read only: zone 0's 0x2D is the surprise mask, 0x1A the
  morale break %): SEARCH on + LOOK opens the objects menu (first time: who bears what; here ALWYN talisman, TOMAS horn
  and ring, not worn). On the dragons' square after 'THEY WAIT', USE HORN -> 'REEL IN TERROR': **[002E] 2 (the
  monsters surprised) and [001B] 40 (they may break at 40% lost)**, seen in memory; the fight still comes. The legion:
  the TALISMAN the same. Stepping off resets it (then 'FLY FORWARD', no surprise). Sasha: [002E] 1 = the party surprised.
- **Sasha** ((4,4); TELL HER? NO, NO: [01CD] 77; YES betrays the refuge and costs Mahasvad's XP): 2 Rakshasa Mah
  (117), 7 Rajahs (60), scattered round us. Try 1 lost (TOMAS dead in round 2: the knot took ~65 each a round).
  **Try 2 won, nobody down**: Resist Fire x4 and Prot Evil 10' added; HALDOR + GARRET walked out east (MV) to split
  the knot, KELVAN west; NESSA 3 Meteors + PWK + PWB (spells under 8th don't touch them); Heals. Loot: Two-Handed
  Sword, 2 Javelins, Hammer (2,000-2,500 each: magic, unidentified; on HALDOR), 10 Arrows, jewels/gems (SHARE).
  `p232_sashawon`.
- **A broken rest** at (4,4): stewards' band (4 Bane fighters 54, 3 casters 36, a dracolich): DBF on the caster knot,
  ALWYN held a round, NESSA to 16 (Heals): **won, nobody down** (`p232_stew1`). Rested full (`p232_rested1`).
- **The dragons, try 1 lost**: buffed at (5,6) (`p232_dragbuff`, slot H: Globe, MI, Mind Blank x3, Resist Fire x4,
  Prot Evil x2, KELVAN MI), the horn's surprise worked; 4 red, 5 dracoliches, 5 black, 2 blue in a circle; NESSA's 2
  DBF killed 4 and hurt 4; but **KELVAN's MELEE walked him out to (24,13): the breaths killed him** (reload: Raise Dead
  costs CON). Part III: the estimate's hold was broken by MELEE items in the plan (MELEE ends --hold); the circle's
  breaths reach any member who stands apart. Next try: no MELEE items (all hold), Heals from round 2.
- **A difference that needed a code change: no** (no comparison with ours).

## Player 231 (2026-12-16): the escort, the last band and the Iron Wall won, nobody down; the wall in ruins

- Lab `~/gbr/player_lab/p231` (p230 without logs). Estimate `est_wall_p231.txt`; logs `fight_p231_esc.log`, `_band`,
  `_wall`; listing `ecl65.txt` (block 65). ECL vars: `python3 ev.py 0020 01B9` (orig.Mem().ecl).
- **The way to the wall** (*code* 86B2, ids from 0): every route to the W doors (x 0, rows 4/5/8/11/12) crosses an
  **id-5** square ((1,4) (1,5) (2,11) (2,12): 88EA, Gothmenes' escort, once, [01BC] & 4) or an **id-7** one ((2,6)
  (2,10): the tree park, [01B9] & 8). Correction to Player 230: **id 9 (9,6) is the vampires and the town treasury**
  (8AB9), **id 10 (8,1) is 'MINIONS BEING INSTRUCTED'** (8BBC: 92, 8 x4, 9 x2, 10). Random bands: [0098] steps
  (from 20, 10%), [0099] bands (**5 now: no more**); group tables 9D97..9DCE (group 7 = escort, 8 = the horn's).
- **The escort** ((3,12) W onto (2,12); NESSA Globe + MI + Mind Blank, KELVAN MI in camp; `p231_escbuff`): 6 casters
  36, 3 x 45, 2 x 54, all east of us. **NESSA's first DBF killed all 11** (TOMAS Prayer, ALWYN Hold Person, the
  fighters on the dying): **won, nobody down** (9,000 XP). All at 0 HP but 'dying' keeps CONTINUE BATTLE coming:
  **NO ends it as won**. `p231_escwon`.
- Walking back a band at (3,12) (spells short: reloaded, `newseed.py`); rested at the inn ((12,11) YES, `rest.py
  web.loadout --full`); then **the 5th band at (11,11)** with spells full: 7 wights, 4 spectres, 2 giant skeletons;
  both clerics TURN, one DBF: **won**; **GARRET drained F29 -> F28: ALWYN's Restoration in camp at once restored him**
  (no reload: the reload rule's 'covered at once'). Rested again (`p231_inn3`).
- **The wall**: walk.py to (0,12), `m` Up wraps to (15,12) facing W (`p231_walldoor`); buffs NESSA Globe + MI, Mind
  Blank on HALDOR and GARRET (NESSA's from the escort still stood), KELVAN MI (`p231_wallbuff`); `m` Up: the wall's
  menu; `u` USE HORN OF DOOM, Gothmenes' speech, the fight (careful: extra Returns go into the fight's menus).
  **16 minions east of us; NESSA's first DBF killed all 10 casters**; the 4 fighters (move 30) hit hard (HALDOR 159 ->
  69 in a round, KELVAN to 25): TOMAS Heal, melee: **won, nobody down** (13,000 XP). 'DO YOU SOUND THE HORN?' YES,
  **6** (`k.py 6`, Return) -> the wall shatters, 1,000 XP, **[01BB] 255**; 'GO THROUGH?' answered NO for now.
  **Slot H = `p231_wallwon`** ((14,12) facing W; HALDOR 158, GARRET 123, TOMAS 67, KELVAN 25, NESSA 43; NESSA used
  Globe, MI, 2 Mind Blank, 2 DBF, Meteor). The inn is reachable (no bands left): rest before going through.
- **Block 65 read** (`ecl65.txt`; *code*): first entry (with [01D0] not 255) 'IN THE ANTECHAMBER OF THE PALACE OF
  GOTHMENES, SILENCE REIGNS'; the wall's YES goes to 65 only with the Crystal Ring ([0208] 1), else 74. Step handler
  8836, ids from 0: 0 8861 Sasha and Phlanerians ('TELL HER?' either way: 2 rakshasa 73 + 7 x 72, treasure), 1 8ACD
  quiet halls / whispers, 2 8B34 'STEWARDS OF THE EVIL ONE' (a table fight), 3 8C26 voices in the horn (Xoham,
  Mahasvad: story), 4 8F6E **dragons crouch in a circle** (26 x4, 77 x5, 30 x5, 29 x2; 'REEL IN TERROR' with an object
  of power?), 5 9049 **a legion of minions** (7 x5, 10 x6, 9 x5, 8 x8 = 24; 'DISMAYED' branch), 6 9122 **beholders'
  lair** (98 x6, 74 x6, 31 x4, 98 x5), 7 913F remains + treasure, 8 91ED empty chamber (rest: 102 x8, 74 x6, 103 x5,
  7 x3; then 74 x2, 104 x10, 103 x4, 102 x8), 9 9302 a secret door, 10 9348 the inner palace: 'ELMINSTER' appears:
  ALLOW / DECLINE / FIGHT (**FIGHT: it is Mahasvad the rakshasa**, 1 x 73, then NEW_ECL 74), 11 95DD; the objects
  menu (talisman, horn, ring: USE). Gothmenes' return (8129..) and the Elminster trade: DO IT? / TRADE? NO -> 75.
  Not read in full: what the 'REEL IN TERROR' / 'DISMAYED' branches test (read before those squares).
- Not done: the town treasury (optional, skipped: vampires drain).
- **A difference that needed a code change: no** (no comparison with ours).

## Player 230 (2026-12-16): Limbo (KELVAN trained, the kit stored); Bane's Land: the arrival won, rested at the inn

- Lab `~/gbr/player_lab/p230` (p229 without logs). Listing `ecl64.txt` (Dark Phlan, `tools/ecl.py dis ... 64 --pools`),
  `tabb.py` (tab36.py for any block: `B=64 python3 tabb.py ADDR..`); estimate `est_arrival_p230.txt`; log
  `fight_p230_arr.log`.
- **Block 18 read** (*code*): from block 38 ([00E7] 38) the menu is HEAL TRAIN STORAGE REST MOVE ON; MOVE ON offers
  ARCAM'S CAVE / BANE'S LAND / REALM / STAY (926D, [0099] 4: [009B] 64). BANE'S LAND: 'FOR THE REALMS, MAY THY SKILL
  PREVAIL!', 'THY ITEMS MAY BE DESTROYED... CAN BE LEFT SAFELY IN STORAGE', YES -> **96D6: every item with a plus of
  types 0-74 but 65 and 73 is destroyed** (Pools rebuild EclDestroyItems: plus <> 0; the drow types 60/62/63 are
  spared only for 83, Kalistes' Land) -> NEW_ECL 64. Elminster's 5 items are a first visit's only (none now).
- **In Limbo**: (4,12) Up, YES; Return picks HEAL (`e` backs out); TRAIN: KELVAN ranger 25 (BEGIN ADVENTURING is
  5 Downs from TRAIN CHARACTER). **STORAGE: `storage.py deposit`: 66 items** (take-back spec `storage.py take "0:13
  1:10 2:14 3:10 4:10 5:9"`; ours follow the pool's 53 older items, so take back with `stake.py` as Player 225). Kept:
  HALDOR's vorpal sword (type 73), NESSA's Ring +10 (65) and Cloak +3 (type 75), plain shields, rings, mirrors.
  The older pool is scrolls, potions, wands (magic): nothing plain worth taking. **REST opens a camp with SAVE:
  save.sh works there** (`p230_limbo`, `p230_ready`); rest.py: **Limbo memorizes only to 5th level** (6th+ already
  queued were filled). NESSA Globe + Mirror Image, KELVAN Mirror Image cast in camp (`p230_buffed`): they lasted
  through the gate (clock unchanged).
- **Bane's Land = Dark Phlan (block 64)**, arrival (13,0) facing W: 'SASHA BEING TORMENTED BY DROW', then at once 3
  drow priestesses (60 HP, MR 66, Hold Person x2) + a drow sorceress (75, MR 72), ~12 squares off. HALDOR and GARRET
  guarded (fight.py's danger stop: walking alone); **NESSA's one Delayed Blast killed all four: won, nobody hurt**
  (6,233 XP each). Treasure: drow chain +3 (HALDOR), +1 x3 (GARRET, KELVAN, TOMAS), drow long sword +3 (GARRET), +1
  (KELVAN; spares with HALDOR, ALWYN), composite short bow +4 + arrows +4/+3 (KELVAN), short bow +1 + arrows (GARRET),
  quarter staff +4 (ALWYN: TOMAS's shield blocks it), cloak +2 (ALWYN), darts +4 (NESSA): AC -3 to 6. `p230_arrwon`.
- **Block 64's map** (*code*, `amap.py`): [0011] is the facing (0 N .. 3 W). The step handler (8675) runs id = [002D] &
  63: **1 = column 14, the Iron Wall, only facing W** (so from x 0 through a W door (rows 4, 5, 8, 11, 12) wrapping
  to (15,y), then W onto (14,y)); 23 (13,0) the gate back to Limbo (facing E); 2 (13,11) the inn ('DO YOU WISH TO
  REST' YES; A FIGHT x2 / INFORMATION: journal 22, 60), **3 (14,11-13) (13,12-13): rests unbroken** (the rest chance is
  0 on ids 2 and 3, else 100); 22 (11,2) 'A TIDE OF MONSTERS' (moves you; LISTEN: journal 76, no fight); 10 (8,1)
  vampires (5+3+2+3) + **the town treasury** (300/200/7 coins, 13 items); the gown (drow 4+2+1), Cadorna, the temple
  (Gothmenes' wedding: rescue Sasha = Cadorna + 5+8+9, 6,000 XP), Gragnak; random bands every 20 steps (10%, 5 at most).
- **The Iron Wall** (81EF/8296): USE HORN OF DOOM -> Gothmenes' speech, **16 Minions of Bane at once** (9D25 group 8:
  10 casters 36 HP (Cone of Cold, Hold Monsters, Ice Storm), 3 x 45 HP, 3 x 54 HP fighters, MR 0); won -> 'HOW MANY
  TIMES DO YOU BLOW THE HORN?' = [0020] (**6** in memory now; check at the wall) -> 1,000 XP, the wall in ruins -> YES
  -> NEW_ECL 65 (the Crystal Ring held, [0208] 1) else 74. A wrong count: 'THE WALL REMAINS UNTOUCHED'.
- **Rested at the inn** ((12,11) facing E after the innkeeper's YES; rest.py unbroken, NESSA full: Globe, DBF x5,
  Meteor x4, MI x3). **Slot H = `p230_inn`**. Ended at the context line.
- Next: the Iron Wall's minion fight (estimate first: Globe + Mirror Image on NESSA, Prayer, DBF/Meteor on the
  casters' knot); optional before it: the town treasury (vampires) for gear.
- **A difference that needed a code change: no** (no comparison with ours).

## Player 229 (2026-12-16): Arcam's trove; the Sentinel Halls won (dragons, spiders, the hand); into Limbo

- Lab `~/gbr/player_lab/p229` (p228 without logs). Estimates `est_dragons_p229.txt`, `est_spiders_p229.txt`; logs
  `fight_p229_drag.log` (lost), `_drag2`, `_spid`. k.py is `../shared/k.py` (the lab's copy has no opx beside it).
- **Arcam's trove** ((11,14), id 38; walk.py from (13,13) by (13,14), (12,14)): potion, Eyes of Charming, Scimitar
  +4, Cloak +3 (take.py: KELVAN, NESSA, GARRET, NESSA) and 5 jewellery (SHARE). Escape twice on the treasure screen
  leaves it ('WANT TO GO BACK AND CLAIM IT?' YES). `p229_trove`.
- **(11,13) W is a link to (7,13)** (and (7,13) E back to (11,13); *seen*): the middle region (rows 9-13, x 7-15, and
  (0-2,10-12) through (15,11) E) is reached that way from Arcam's side. **The dying captive (10,13) is not**: its
  doors lead to the west region (the cells, (6,12) and (0,13) rest squares, the cave entrance (14,5)): only by
  going out and back in by the tunnel. Not done.
- **Correction to Player 226's rest reading** (*code* 815F-81BC, *seen*): Arcam's death ([01A4] 255) only changes
  [002B] (96 -> 150); the chance is 0 only when [01A6] = 255. A rest at (7,13) was broken by 2 ettins, 6 basilisks
  and a dracolisk (reloaded: spells short). **Rested at (15,1) (id 24) unbroken.** `p229_rested`.
- **The Sentinel Halls (block 38) are block 36's middle region** (LOAD_FILES 36: the same map), entered at (8,11)
  from (7,11) E; block 38's step handler (81CF) reads the same squares' ids: **2 (9,10-12) the dragon alarm** (Thorne
  dead, [019B] & 128 not set), **3 (13,10-12) the spider alarm** ([0208] 1, [01A5] & 128), 5 (2,11) the hand (Bane's
  talisman [0245] 1: 6 walking trees + 2 Bits o' Moander, then [01A2] 1), 7 (4,12) walking into its type-1 wall: 'A
  POOL OF DARKNESS IS REVEALED BEFORE YOU! DO YOU ENTER?' -> block 18; (8,11) into its type-10 wall: back to 36. Rest
  breaks are Bane's minions (3 mages: Cone, Hold Monsters, Ice Storm; 2+2 fighters) or 'THEY PASS BY'; [00A4] counts
  them (+0/1 a pass, +1 a fight) and past 3 the rests are quiet.
- **The dragon alarm** (4 white 56, 3 blue 80, 1 red 88; around the party at once): try 1 lost (NESSA 40 down before
  her turn, lost her cast to a hit, then died: reloaded). Try 2 with NESSA's Globe of Invulnerability + Mirror Image,
  Resist Fire on TOMAS: NESSA DBF x2 first, fighters melee: **won, nobody down** (no treasure). `p229_dragwon`.
- **The spider alarm** (6 enormous spiders, 8 pyro snakes, 7 phase spiders, 2 Pets of Kalistes; NESSA Mind Blank +
  Minor Globe + Mirror Image, KELVAN Mind Blank before): NESSA had the first turn: DBF, Meteor, DBF, Meteor:
  **won in try 1, nobody down** (no treasure). `p229_spidwon`. Rested at (13,11): one minion band (reloaded), then
  six passes and [00A4] 4: unbroken. `p229_rested2` (full).
- **The hand** ((15,11) E wraps to (0,11) 'A GIANT BLACK HAND'; (1,11) E onto (2,11), then Up into its E side; NESSA
  Globe + Mirror Image + Mind Blank before; estimate `est_hand_p229.txt`): 6 walking trees, 2 Bits o' Moander. NESSA
  DBF + Meteor took the trees; the Bits put TOMAS unconscious (0, alive) and KELVAN to 31 (MV back, `--danger 0`):
  **won in try 1, nobody dead** (no treasure); TOMAS cured in camp. [01A5] 196, [01A2] 1. `p229_handwon`.
- **Into the Pool**: (2,11) E through the open hand -> (3,11); S, E to (4,12); Up into its E side (type 1): 'A POOL OF
  DARKNESS IS REVEALED BEFORE YOU! DO YOU ENTER?' (`p229_pooldoor`) YES -> **block 18, Elminster's camp in Limbo**:
  'YE, I THINK, ARE PREPARED FOR THE FINAL ENGAGEMENT! I URGE YE THROUGH THE GATE AHEAD, TO THE DARK DIMENSION!'
  Menu HEAL TRAIN STORAGE REST MOVE ON (Return picks HEAL). TRAIN: KELVAN to ranger 25 (`../shared/train.py`);
  the hall's BEGIN ADVENTURING is 2 below REMOVE CHARACTER. **save.sh can't save on Elminster's menu** (no walk
  menu): **Slot H = `p229_pooldoor`** ((4,12) facing E, full HP, NESSA's Globe/MI/Mind Blank used; KELVAN untrained).
  Ended at the context line.
- Not done: the dying captive (10,13) (out and back in by the tunnel (14,5)). Block 18 (585 lines, `ecl18.txt`)
  is not read past the arrival: Elminster's items 'DO NOT TAKE THESE TO THE OUTER DIMENSIONS' (TREASURE 153, 146 x2,
  233, 237 on a first visit) and 'ITEMS FROM THE OUTER DIMENSION WILL BE DESTROYED': read before MOVE ON.
- **A difference that needed a code change: no** (no comparison with ours).

## Player 228 (2026-12-16): through the labyrinth; Arcam's defenders, the medusae, the chamber and two beholders won

- Lab `~/gbr/player_lab/p228` (p227 without logs). New: `reach2.py X Y [TX TY] ["x,y ..."]` (like reach36.py, but
  the map's edges wrap through doors too; prints the route; avoid list). Estimates `est_def_p228.txt`,
  `est_chamber_p228.txt`; logs `fight_p228_def.log`, `_medu`, `_ch`, `_amb`, `_r`, `_sk`.
- **The labyrinth door is (11,4) S** (wall type 4, a door), not (12,4) (type 7: nothing; *seen*). From (11,4):
  'THIS DOOR LEADS INTO THE LABYRINTH. GO ON?' YES -> (11,5) (82A9: from x 11 no teleport; from (14,9) S it puts you
  at (12,8)). walk.py to (12,8) (4 steps, `--special ""`), `m`, face N, Up into the type-1 wall: **id 54 -> (14,9)
  'YOU'RE OUT OF THE LABYRINTH!'** No chant needed. `p228_arcamside`.
- **Arcam's side is one line** (reach2.py): (14,9) -> (15,8) -> **(15,7) the defenders** -> (15,3) **the medusae** ->
  (15,1) (rest, id 24: chance 0) / (14,0) N wraps to **(14,15) the chamber** -> (14,14) the ambush (random table) or
  (13,15) -> (13,14) the skulking beholder -> (13,13) -> (12,13) the duel. Nothing south is reachable otherwise.
- **Beholders** (*seen*, 5 fought): Harm, Slay Living, Magic Missile (KELVAN, NESSA), Disintegrate and Power Word
  Kill did nothing or were saved; **melee kills them** (75 HP: three members next to it take ~45 a round). Their
  Fear ray sends a member running alone (TOMAS ran next to one and was disintegrated: reload). In the (15,3) fight
  NESSA lost ~40 a round and her CAST (the Banite cleric's work, not the rays: Cause Serious is 2d8+1 once a round,
  rebuild's AttackEyeRays).
- **(15,7) the defenders** (beholder 75, 2 great margoyles 54, 2 ettins 45, 4 medusae 27; everyone adjacent at the
  start): restart 1 (ALWYN disintegrated in round 1 with spells at the beholder); then ALWYN/TOMAS/KELVAN melee on
  the beholder (it is 2x2 and touches them), NESSA Hold Monsters on the medusae, DBF: **won, nobody down** (5,840
  XP). 'ARCAM HAS GOTTEN AWAY!'; [019F] 1 after it (so (15,3) is always 'ORGANIZED': + a Banite cleric).
  `p228_defwon`.
- **(15,3)** (3 live medusae, the Banite cleric 60, a beholder 2 squares off): try 1 lost (GARRET gone, NESSA
  silenced and at 10); a Haste restart (the aim found no target); try 2: NESSA PW Kill at the cleric (no effect, he
  fled), fighters MV next to the beholder then melee: **won, nobody down** (3,797). Plain gear left.
  `p228_meduwon`; **rested at (15,1)** unbroken (`p228_rested`).
- **The chamber** ((14,15), 4 spectres, 2 vampire thieves, a beholder): both clerics TURN (all six fled), HALDOR MV
  beside the beholder, KELVAN melee: **won in try 1, nobody down** (2,733). `p228_chamberwon`.
- (14,14)'s ambush (a beholder, 10 carrion crawlers, a snake; stepped on by mistake: from (14,15) N is (14,14), the
  way back is S): crawlers killed, then TOMAS feared off and disintegrated: reloaded, rested again (`p228_rested2`).
- (13,15): a wandering band (2 medusae, 2 dracolisks, a beholder): **won, nobody down** (3,567). **(13,14) the
  skulking beholder: won in try 1, nobody down** (2,400): 'FAR OFF, ARCAM'S UGLY ORB DRIFTS INTO AN ARCHWAY',
  [019F] 0, [01A4] 39 (`p228_skulkwon`).
- **The duel** ((13,13) W onto (12,13); estimate `est_duel_p228.txt`; NESSA's Mind Blank on HALDOR, GARRET, KELVAN
  before): the death tyrant next to ALWYN, the elder orb (75) next to GARRET. Both clerics TURN (the tyrant fled,
  st 3), HALDOR and KELVAN MV beside the orb, melee: **won in try 1, nobody down** (3,000 XP). Keep answering YES to
  CONTINUE BATTLE until the orb is dead; with only the turned tyrant left, NO still counts as won. **[01A4] 255: Arcam
  is dead**, 'THE TYRANT'S GREAT EYE GAZES ON HIS OWN RUIN.' **Slot H = `p228_arcamdead`** ((13,13) facing W).
  Ended at the context line.
- Next: Arcam's treasure trove (11,14) / (11,15) (id 38: 'ARCAM'S TREASURE TROVE!'); the dying captive (10,13) (id 30,
  journal 18, a treasure: not reachable from this side by reach2.py: check); rest (chance 0 now Arcam is dead); then
  the Sentinel Halls (block 38, id 13 at (8,11)) or out.
- **A difference that needed a code change: no** (no comparison with ours).

## Player 227 (2026-12-16): the Chancellor's hall won (mercenaries, then the lich at once), nobody down; trained in Mulmaster

- Lab `~/gbr/player_lab/p227` (p226 without logs or films). Estimate `est_hall_p227.txt`; logs `fight_p227_merc.log`,
  `fight_p227_lich.log`.
- **Rested at (1,3)** (rest.py: unbroken; NESSA's 9th-level slots were already full: nothing by hand).
- **The hall can't be avoided** (*code* and *seen*): Player 226's avoid route doesn't exist. (0-2,4) and the tunnel
  open only from (2,6), and (2,6) only from (3,6) (id 22) or (2,7) (id 3), which is reached only from (3,8) (id 22)
  ((2,9) opens N only). Walked into (3,4) W and (3,5) W in the game: walls (type 5).
- **Keys** (*seen*): in Pools the arrows turn and step only in MOVE mode (`m`, bar 'EXIT'); on the walk menu they do
  nothing (walk.py presses M first). `e` on the walk menu is ENCAMP; Return is MOVE. **LOOK (`l`) re-runs the square's
  event with [0032] 0.** The tunnel (0,3) fires only when you walk into its W side (wall type 1): the on-move handler
  copies [0032] (the wall type walked into, set only during the step) into [009D] and needs 1 (`m`, face W, Up at
  (0,3)); stepping N onto (0,3) does nothing.
- **The hall** (from (4,5) S onto (4,6); `p227_hallgate`, buffed NESSA Mirror Image + Shield, KELVAN Mirror Image):
  'YOU WITNESS A SPECTACLE', journal 39, 'OUR HEROES OF THE ARENA. WE HAVE A TASK FOR YOU', then the fight at once.
  **27 men** (2 rogues 47 HP, 10 dark warriors 80, 12 master thieves 79, 3 dark lords 102) in rows 13-16 against our
  knot in rows 11-12, adjacent. NESSA 2 Fireballs (the first took the 27 to 30-31 HP each and killed 6) and 2 Ice
  Storms, KELVAN MM, the clerics' Prayer + Hold Person, the fighters holding the line: **won, nobody down** (NESSA
  48/70). Treasure plain gear (left). **Then 'THE CHANCELLOR COVERS ARCAM'S RETREAT!' at once** (the 50%): lich 104,
  2 iron golems 80, 5 great margoyles 54, 6 margoyles 27, adjacent again. ALWYN's Cure Critical took NESSA over 60 (PW
  Kill) first; **NESSA's Delayed Blast on the lich's square killed the lich and most margoyles in one cast**;
  fighters on the golems: **won, nobody down** (ALWYN 27/102 at worst, Healed). 14,632 XP each; GARRET took the
  Quarter Staff, Long Sword, Cloak (block 36's item ids 48, 156, 154: unidentified). 'ARCAM HAS FLED TO THE SOUTH!'
  [01A7] 2, [019B] 1: the hall is quiet now. `p227_hallwon` (4,7).
- Treasure screens (*seen*): **Down on VIEW TAKE POOL SHARE EXIT selects the next member** (End does nothing); T on
  the list is refused silently for HALDOR (load).
- **Out and trained**: (0,3) W 'THIS WAY LEADS TO THE SURFACE' YES -> block 17 (35,11) ('DO YOU ENTER?' NO);
  `ovto17.sh 33 11`: Mulmaster (MOVE ON at the gate). The clerk is id 17 at (7,1) entered facing W (from (8,1));
  bribe YES (100 platinum) only talks: **the hall is id 18 at (6,0)** (8A14, [0032] 0, no bribe flag checked):
  walk.py there opens the menu. `train.py`: HALDOR 27, ALWYN 29, GARRET 29, TOMAS 29 (`p227_trained`). The inn
  (13,5), 10 platinum, rest: full; the clerics' 3 new 7th-level slots: TOMAS Restoration, Resurrection, Destruction;
  ALWYN Restoration x2, Destruction (fill2.py, rested again). `p227_inn` ((13,5) Mulmaster, full).
- **Back in**: Mulmaster's W gate (0,3) W, 'ABOUT TO LEAVE' YES -> (32,11); `ovto17.sh 35 11`, 'A TUNNEL...' YES ->
  block 36 (14,5) facing W ('YOU RETURN TO THE CAVES OF ARCAM'; the clock jumps 12 hours) (`p227_cave2`). Reachable
  from there (`reach36.py 14 5 ""`): the north undead area (ids 6, 7/8, 31, 32) and the labyrinth only; Arcam's side
  ((15,3), (15,7), (14,9)) is not.
- **The labyrinth's way through** (*code*, walls read, not walked yet): (12,4) S is wall type 4 (bar open): 'THIS DOOR
  LEADS INTO THE LABYRINTH. GO ON?' (81FE, facing S, [009D] 4) -> (12,8). **(12,8)'s N side is wall type 1** (bar
  closed): walking into it (`m`, face N, Up) is id 54 (8361) -> **(14,9)**, id 23 'YOU'RE OUT OF THE LABYRINTH!', on
  Arcam's side. If that works the chant isn't needed (it may be the way for a party arriving elsewhere: check).
  **Slot H = `p227_labdoor`** ((12,4) facing W, full, trained). Ended at the context line.
- **A difference that needed a code change: no** (no comparison with ours).

## Player 226 (2026-12-16): the Cave of the Beholder

- Lab `~/gbr/player_lab/p226` (p225 without logs or films; ledger `p226.csv`). Listings `ecl36.txt` (the cave),
  `ecl42.txt` (the Chancellor's and the captives' texts, called with [022D] and returning to 36); `tab36.py ADDR..`
  (block 36's data bytes); `st36.py` (the cave's state vars).
- **Block 36, read before walking** (*code*). The step handler (8371) runs id = [002D] & 63 through a 39-way ON_GOTO;
  ids 50-54 run only on a plain move ([0032] 1): **50 (0,3) and 51 (14,5) 'THIS WAY LEADS TO THE SURFACE'** (YES:
  block 17 at (35,11) and (31,13), and [019C] / [019D] set: block 17's terrain 27 (35,11) 'A TUNNEL LEADING FAR
  UNDERGROUND' and 28 (31,13) 'STAIRS' then lead back in, to (14,5) and (0,3)); 52 (6,9) -> (1,7), 53 (1,7) -> (6,9),
  54 (12,8) -> (14,9) (id 23 there: 'YOU'RE OUT OF THE LABYRINTH!'); a move with [0032] 4 facing S: 'THIS DOOR LEADS
  INTO THE LABYRINTH' (-> (12,8)). Squares by id (`amap.py`'s info): 1 (5,4) (15,12) the hall of victory text; 2 the
  mercenary squares (a fight once [01A7] = 1); 3 (2,7-8) (13,10-12) overhearing the Chancellor (journal; then the
  teams ATTACK / WAIT / HIDE); 4 (11,10) (4,15) Arcam's envoy (AGREE / REFUSE / FIGHT: the bag is 5 fire elementals +
  a red mage); 5 (2,11) (1,14) and 26 (5,10) the escaping captives (block 42: FOLLOW leads to an exit); 6 (10,1) (12,11)
  (14,11) the Hall of the Dead (6 giant skeletons, 4 giant zombies, 4 spectres, a death tyrant); 7/8 the undead ambush
  (set off at 7, foiled at 8: 3-5 banshees + spectres + 2 vampire thieves); 12 (10,11) (15,13) (13,14) a skulking
  beholder; **13 (8,11): NEW_ECL 38** (the Sentinel Halls); 15 (14,14) an ambush; 17 the troops mustering; **22 (3-6,6)
  (3,7) (3,8) the Chancellor's hall** (journal 39; block 42: with every mission done ([019E] 31, Thorne [0152],
  Manshoon [0162], Marcus [0250] all set: so on this save) **'YOU WORRY US. YOUR TASK IS TO DIE!'** -> [01A7] 1 and
  **the mercenaries at once**: 2 teams (the count is 2 + the missions not done: 0) of rogues, dark warriors, master
  thieves + 3 dark lords, at most 14 each; won: 50% 'AS YOUR FOES REGROUP, YOU MAY MANEUVER', else **'THE CHANCELLOR
  COVERS ARCAM'S RETREAT!'** (also id 25 (5,8)): **a lich (104 HP: Meteor Swarm, Power Word Kill, Otto's, DBF x2), 2
  iron golems, 5 great margoyles, 6 margoyles** + treasure; 21/24/28 storerooms, 27 barracks, 29 cells, **30 (10,13) the
  dying captive** (journal 18, a treasure), 31 Arcam's undead (vampires, wraiths, vampire clerics; once a row), 32
  (6,0) (7,2) the spectres' lair (6 spectres, 3 wights, a lich), **33 the labyrinth** (counts steps in [00AA]: at 20
  'A DISTANT CHANT', journal 46; at 45 the id-10 squares offer BANE MINIONS FOLLOW (they lead out) / ATTACK (4+2+2
  minions)), 34 (15,7) Arcam's defenders (a beholder, 2 great margoyles, 2 ettins, 4 medusae), 35 (15,3) 4 medusae (+ a
  Banite cleric when 'ORGANIZED') + a beholder, 36 Arcam's chamber (4 spectres (+ 2 vampire thieves) + a beholder), **37
  (12,13) 'ARCAM MEETS YOU IN A DUEL TO THE DEATH!'** (a death tyrant + the elder orb: Mass Charm, PW Blind, DBF,
  Flesh to Stone, Disintegrate), 38 (11,14-15) Arcam's treasure trove.
- **Rest** (on rest, 8159): the interruption chance is 60, but by the square's id 21 -> 5, **24 -> 0**, 28 -> 18, 29 ->
  8, **30 -> 0**, 32 -> 100, 15 -> 10, 33 -> 12; 0 once Arcam is dead or every random set is used. **Rest on an id-24
  square ((15,1), (6,12), (0,13)) or (10,13).** Resting with [019F] 2 (set when Arcam's defenders or the duel are
  met) sets it 1: 'ORGANIZED RESISTANCE!' (the medusa line's Banite cleric; the Cluebook's 'the less the party has
  rested since 8').
- **The beholder's eye rays** (*code*, Pools rebuild cbtacts AttackEyeRays, read only): up to 4 a round at its
  target, by distance: <= 2 disintegrate (save), 3 flesh to stone, 4 death ray, 5 Cause Serious Wounds, then Fear,
  Slow, Sleep at any range; **no attack roll, so Mirror Image doesn't stop them**; it re-targets after each ray.
  Members more than 5 squares off see only the three spells: kill beholders from range (Magic Missile, DBF), or close
  with one fighter, not a crowd.
- **The chant** (Journal 46, OCR of the Adventurer's Journal p.20): in: *Left step, Right step, Step step, Left
  left*; out: *Right step, Right step, Step step step*.
- **Plan:** (1) out by the tunnel (0,3) at once (3 squares from the ladder) to block 17 (35,11), Mulmaster (33,11):
  the clerk's bribe -> the training hall (4 levels), the inn (rest, full); back by the tunnel (35,11) (-> (14,5)).
  (2) Rest spots: id 24 squares. (3) The Chancellor's hall (id 22) -> the mercenaries (2 teams) and maybe the lich at
  once: plan both before entering. (4) The labyrinth by the chant to Arcam's antechamber; Arcam's defenders and the
  duel. (5) The Sentinel Halls (block 38) after Arcam.
- **Walked** (*seen*): (0,0)'s E side is wall type 10, and so are 170 wall sides of this map (its arches): **walk.py
  here needs `--special ""`** (with the default it finds no route). `reach36.py X Y ["SPECIALS"]` maps what is
  reachable. **The tunnel (0,3) is entered only from (0,4)**, and (0-2,4) only through (2,5)-(2,6) (id 17, the troops'
  text): a route avoiding the hall's id-22 squares exists (walk.py --avoid "3,6 4,6 5,6 6,6 3,7 3,8" found one).
  Walked to the storeroom (1,3) (id 21: rest chance 5), 5 steps, no hit. **Slot H = `p226_store`** ((1,3) facing S;
  not rested yet: HP as `p225_cave`). Ended at the Lead's context line.
- Next: rest at (1,3) (`rest.py arena.loadout --full`; NESSA's 9th-level slot by hand), then walk.py to (0,4) with
  the avoid list above and `--special ""`, step N onto (0,3): 'THIS WAY LEADS TO THE SURFACE' YES -> (35,11); Mulmaster
  (33,11) W; the clerk's bribe (YES: the hall at once, PROGRAM 0), `train.py`; the inn; back by (35,11).
- **A difference that needed a code change: no** (no comparison with ours).

## Player 225 (2026-12-16): out of Moander's realm to Mulmaster

- Lab `~/gbr/player_lab/p225` (p224 without logs or films; ledger `p225.csv`). Listings `ecl17.txt`, `ecl38.txt`
  (`tools/ecl.py dis ... --pools`); `ovplan17.py` / `ovto17.sh X Y` (block 17's planner).
- **The way out** (*code*, read before walking): block 51 has no exit; the way back is the gate in the depression.
  (1) The Ear: face E at (15,5) and step, DO YOU WANT TO LEAVE? YES -> block 51 (27,11). (2) `ovto51.sh 12 4`: the
  depression (site 35) -> block 52's depression; (7,10) 'DO YOU STEP THROUGH THE GATE?' YES (b52 883E) -> **Limbo**
  (block 18). (3) Elminster: arriving from 52 with [0245] 1 plays 'THE TALISMAN OF BANE!' (8FBE, Journal 41, [00E9] |=
  4). MOVE ON -> **REALMS** (85EA; from the outer side the menu is REALMS / MOANDER / STAY): the warning, YES ->
  **every item with a plus but types 65 and 73 is taken** (96D6, the same loop as going in: the hermit's and the
  shaft's gear is lost; the vorpal sword and NESSA's Ring +10 stay); 'YE MAY PICK UP WHAT YE HAVE STORED' YES ->
  storage (`storage.py take "0:13 1:10 2:10 3:9 4:10 5:8"`, the Realms kit from Player 208). Then the menu
  [02EF] DOWN ROPE / [030D] MOANDER / STAY (926D for [0099] 3): **DOWN ROPE** -> block 17 at (5,12) (the rope at the
  red tower's ruins). (4) Block 17: **the move script refuses only 3 (snow) and 4 (no boat)** (9848-98B2), so the
  5s and 6s of the south shore are walkable (Player 208 read 5 as a wall): (5,12) along rows 11-13 to **Mulmaster
  (29-31,11), place 24 -> 879F, NEW_ECL 26**, avoiding the minis 33 (21,12) and 36 (28,12). Planned keys:
  `R R R R UR R R R R R R R R DR R DR R R R R R R R UR U`.
- **Walked** (`p225_dep` the depression; `p225_realm` (5,12) of block 17; `p225_mulgate`; `p225_inn`): on block 51 a
  failed FLEE at (18,10) met 3 Minions of Bane (casters, 36 HP): Ice Storm + MM, won, nobody down. The gate, Journal
  41, REALMS: the outer items went as the code says (AC 5-6). **The storage pool holds 31 + 22 older items ahead of
  ours** (Jeremy's save's): Player 208's take spec takes from the top and would have taken the wrong ones; ours were
  items 54-113 in deposit order. Lab `stake.py IDX START N` (moves the light by NEXT pages of 22, then Down: **the last
  page shows the last 22**, so a START in it needs its own count: NESSA's first try took 5 older items, put back by
  `sdep.py`/DEPOSIT and hers taken). Readied in camp (`loadout.py --items`): HALDOR's Silver Long Sword +5 (the vorpal
  sword put away), everyone's plate/shields/cloaks/rings: AC -17 to -5. **Block 17's grid is at 0x99B0, not 0x99B2**
  (*seen*: (29,11) said 'NO BOAT'; Player 164's +2 put every square 2 east): Mulmaster is (31-33,11), reached from
  (31,12) N; the 5s and 6s walked (23,13) (*seen*). A band of undead and one other slipped by FLEE.
- **Mulmaster's script** (block 26; event ids by square: `amap.py`): 13 the gate guards (MOVE ON; ATTACK raises the
  alarm), 14/15 the guard rooms (the alarm), 16 the First Justicar ((5,4), (1,12)): **CONFESS = 2 arena rounds**
  ([00A6] 2; 'you again' after a refusal: 3; after slain troops: 5), 20 the one-armed warrior: RANDOM 2 + 1 rounds
  (0-2 + 1, +1 with [00A1] bit 1: the rebuild's RANDOM is 0..n), 10 the inn (13,5) (rest unbroken: the rest handler
  zeroes the chance on ids 10 and 26), 7/17 the training hall and its clerk, 12 the shop. **The arena's rounds** (table
  989A-98B5): 1: 2 black dragons; 2: 4 purple worms + 4 displacer beasts; 3: 3 salamanders + 7 pyro snakes; 4: 4
  ettins + 5 ogres; 5: a greater otyugh + 4 carrion crawlers; a lost round repeats; then a beholder offers Arcam's
  interview: YES -> block 36 (the cave); NO -> an elder orb + 5 swordsmen and the city closed.
- **In Mulmaster** (`est_arena_p225.txt`): gate guards MOVE ON; the inn (13,5), 10 platinum, `rest.py arena.loadout
  --full`: unbroken (`p225_inn`; the clerics' 5th level was full, 2 7th-level slots each left free). **The Justicar
  (5,4): CONFESS -> 2 rounds, teleported straight in.** Round 1, 2 black dragons: NESSA's Hold Monsters held one, her
  turn then had no CAST (a breath/cloud: fight.py stuck 5 turns; END by hand), the rest by melee: won. Round 2 at once,
  4 purple worms + 4 displacer beasts: Hold Monsters (delayed), Prayer, Cone of Cold x2, cures (a delayed cure by
  `aimq.py`), fighters holding the line: **won, nobody down, nobody swallowed** (`fight_p225_ar1/ar2.log`). The
  beholder's 'INTERVIEW WITH ARCAM?' YES: 'HE LEADS YOU DOWN INTO THE EARTH' -> block 36 (0,0) facing E, 'THE LADDER
  ... IS DRAWN UP'. **Slot H = `p225_cave`** (block 36 (0,0); HP 156 68 143 87 120 50; NESSA spent Hold Monsters x2,
  Cone of Cold x2, MM x3; the clerics a Prayer and three cures). **4 levels wait** (HALDOR, ALWYN, GARRET, TOMAS):
  Mulmaster's hall is behind the drawn ladder (the cave's tunnel to the overland, Cluebook item 3, may be the way back).
- **A difference that needed a code change: no** (no comparison with ours).
- **Mulmaster** (Cluebook pp.63-64, PDF p.34): the inn (13) to rest; the training hall (10) through the clerk's 100
  platinum bribe (14); the shop (12) ranged weapons +2; the chant (15) is the labyrinth's route (Journal 46); obey the
  guards (2) and the First Justicar (6) (the alarm and offences add arena rounds); the arena (4), then Arcam's
  interview -> the Cave of the Beholder.

## Player 224 (2026-12-16): the kit fixed (why Tanetal took no damage); the Talisman won in try 1, nobody down (the hunt's end); trained at the hermit

- Lab `~/gbr/player_lab/p224` (p223 without logs or films; ledger `p224.csv`; estimate `est_tanband_p224.txt`; log
  `fight_p224_tal.log`).
- **Why Tanetal took no damage** (*code*, MON1SPC.DAX record 14 read with the Pools rebuild's effect ids, read only;
  *seen*): Tanetal (fake) is **immune to weapons under +2** (effect 125), fire, cold, electricity, fear and gaze, and
  sees invisible; **ALWYN was striking with a plain Mace +0** (and TOMAS a Flail +2, nothing on large iron golems: hit
  only by +3 or better, effect 60). Fire elementals: weapons under +2 and fire. **Bits of Moander: half damage from cut
  and crush weapons**, fire, electricity, fear, deadly poison -2. HALDOR was at move 3 by weight (the shaft's weapons).
  **The kit** (camp, `itm.py`, one trade per call): HALDOR's **Hammer +4 to ALWYN, Hammer +3 to TOMAS**, readied;
  dropped ALWYN's Mace +0, plain Shield and Banded Mail +2, TOMAS's Flail +2 and two Ring Mails, HALDOR's Scale Mail +4,
  Leather +4 and a spare Light Crossbow +3, KELVAN's plain Shield and Leather +3: **everyone move 9** (plate). NESSA's
  pack is full (16): the Dagger +4 stays with HALDOR. `p224_kit`.
- **The Talisman's square (5,12) is walled on the W**: (4,12) E doesn't move. It opens from (5,11) going S (or (6,12)
  W): from (4,12) W, W, N, N ((2,10): slime, the potion repels it), E, E, E, S to (5,11) (`p224_talisdoor2`), S.
  The heartbeat swept us from (13,7) to (9,0) on the way; no random hit.
- **The Talisman fight, try 1 won, nobody down** (buffed at (4,12): NESSA Mirror Image + Shield, KELVAN Mirror Image,
  TOMAS Prayer, `p224_talisdoorb`): ours at (25-28,11-12), the band in a line along row 18-19, 7-17 squares SE:
  **Tanetal, 4 Bits, 2 cultists seen** (no golems, 2 of the 5 cultists: the load counts may be cut). Bit B came 7
  squares to GARRET in round 1. NESSA Slow @AT:37,18 (delayed), MM and Hold Person on cultists, Cone of Cold on Bits;
  **Tanetal fell to KELVAN's MM, ALWYN's Hammer +4 and HALDOR's sword** (8/45 after round 2: the kit was the answer).
  GARRET held, then 2/144 (ALWYN's Dispel freed him; TOMAS's Heal by touch). 20,016 XP; treasure Banded Mail and
  Tridents (left). **'YOU PICK UP THE TALISMAN OF BANE AND REJOICE!'** 200 XP, [0245] 1. `p224_talisman` (5,12).
- **The Talisman fight was the hunt's end** (*code*, ecl53 88F8 writes [0240] 26 and calls block 55, whose entry 26
  (9483) is the hunt's ending: 'TANETAL HUFFS AND STAGGERS... THE BITS DISINTEGRATE... HE STABS HER IN THE BACK...
  HIS MINIONS BOIL OUT... THEY ATTACK'; step.py showed only the last page). **With [0245] 1 the chase (9170) exits at
  once, the Heart's random hits (92F8) and the per-step band (98F3) stop**, and the rest handler (829E) changes: the
  post's item 4 (ids 32-38) is closed by the code. Stretch 13's aim (Tanetal dead, the Talisman) is met.
- Out by (7,0) N: the first try met 6 Bits on the overland with spells short: reloaded before round 1 (ruling (a));
  saved at (7,0) (`p224_exit`), a new seed, out with no hit. Rested on the overland (`p224_rested`); back by (21,3)
  (8,1)..(8,5) CUT THROUGH (`p224_back`). Lab `hgo.sh X Y [AVOID]`: walk in the Heart one step at a time, re-planned
  by xroute.py after each (the heartbeat sweeps mid-route); `outtry.sh`: from `p224_exit`, a new seed and out.
- **Trained at the Ear's hermit**: out again (`p224_exit2`, no hit), `ov_ear.sh` to (27,11), YES: the hermit greets
  at once ('WOULD YOU LIKE TO TRAIN?' YES: the hall's menu). `train.py` trained all 10 waiting levels (one call; NESSA's
  spell choice: **Mass Charm**); `--check`: no level waiting. BEGIN ADVENTURING, (15,5) in the Ear (`p224_trained`).
  Rested there (REST allowed); NESSA's new 9th-level slot was again left free by rest.py: Meteor Swarm memorized by hand
  (`camp.open_memorize`, `_light_and_memorize`, `close_memorize`), rested again: full. **Slot H = `p224_rested2`**
  ((15,5) in the Ear facing W, full; HP 156 102 147 87 120 70).
- Next: stretch 14 (Mulmaster and the Cave of the Beholder, Cluebook pp.63-68): first how the party leaves Moander's
  realm (block 51's script has no exit text: read how Player 208 came in through the Vessel and Limbo).
- **A difference that needed a code change: no** (no comparison with ours). Inbox: pools-of-darkness.md (the Heart's
  immunities; the Talisman is the hunt's end), playbook (read immunities before blaming the dice).

## Player 223 (2026-12-16): the unguent; the Watcher's tea and hunt; the wall shocked; the fork fails after it: Tanetal's band lost twice

- Lab `~/gbr/player_lab/p223` (p222 without logs or films; ledger `p223.csv`; estimates `est_rnd_p223.txt`,
  `est_tanband_p223.txt`; logs `fight_p223_rnd.log`, `fight_p223_tanband.log`).
- **The unguent** (from `p222_magnet`, step.py `EEEEE`, then E, E, E, E one at a time): (9,3) quiet ([024B] bit 4),
  (10,3), (11,3), then **E onto (12,3) landed (15,3)**: 'BITS OF MOANDER RECOIL... DO YOU TAKE IT?' YES: 'IT'S THE
  UNGUENT THE WATCHER NEEDS!', a **Dagger +4** (val 2,000) taken; [024A] 0xEF (bit 64 set after the treasure screen).
  `p223_unguent`.
- **The Watcher's spots** (*code*, ecl53 8C60): the spot's bit (table 9D5A) in [024D] marks it used (0x11 = ids 26
  and 30 used); a spot fires only while [024C] bit 4 is clear. **Stage 3** at id 29 (9,4), entered from (10,4): tea,
  the unguent handed over, the magnetic weapons rubbed: 'AN ELECTRIC SHOCK... WHAT A SURPRISE FOR TANETAL IF YOU DID
  THAT INSIDE THE LEFT VENTRICLE' ([024B] bit 8, [0242] 4, [024D] 0x19). `p223_tea`.
- **The wall shock** (ecl53 850F; id 2 (13,7), and id 44 (12,8) entered E): needs [0241] >= 3 and [024B] bit 8:
  'TANETAL HAS NOT YET SEEN YOU. DO YOU SHOCK THE WALL MEMBRANE...?' YES: 'SPARKS FLY! THE CHAMBER SQUIRMS AND
  CONSTRICTS!', a LUB sweep to (9,0), XP, **[0241] 4**. (save.py's keys answered the YES: save only from the walk
  menu.) `p223_shock`.
- **Stage 4** at id 27 (10,10), entered from (10,9): 'YOU NEED ONLY FIND THE TALISMAN NOW.' 'FORGET THE TALISMAN...
  I'VE SET A TRAP IN THE RIGHT VENTRICLE... HELP ME FIND HIM AND CHASE HIM THERE.' **YES** ([0244] stays 0;
  NO sets it 1): 'YOU FAN OUT, LOOKING FOR TANETAL.' [024C] bit 4 set (0xF6): the Talisman (5,12, ecl53 88DB)
  is open and the Watcher's spots are done. `p223_help`. **The hunt** (*code*, ecl53 9170): with [0241] 4 the first
  step onto id 32 (15,4) starts it ([0241] 5); then ids 33 (15,15), 34 (12,15), 35 (12,12), 36 (9,12), 37 (9,15),
  38 (2,15) in that order (a chase square out of order: 'YOU LOST HIM', back to [0241] 4); at 38 a YES_NO, then a
  DUB sweep to ecl55 8EBD (likely the right ventricle's fight).
- Out by (7,0) N (a random 'agents' hit at (10,7) first, spells short: reloaded before round 1, ruling (a)),
  rested on the overland (`magnet.loadout`, 615 min unbroken; NESSA one Slow again): `p223_rested`; back by (21,3),
  (8,5) CUT THROUGH: `p223_back` ((13,0), full).
- **A random hit at (12,5), won in try 1, nobody down** (ruling (b), spells full): 1 iron golem, 6 fire elementals,
  3 large iron golems, 1 cultist. HALDOR killed the cultist in round 1, NESSA's Slow @AT:29,12 on the near knot,
  blows on the elementals, Heals by touch on NESSA (10/69 once) and GARRET; **the magnetic weapons cut the three
  large golems in about two rounds**.
- **The fork stops working after the shock** (*code*, ecl55 9889/8ABA; *seen*): a band hit asks 'DO YOU USE THE
  TUNING FORK?'; with [0241] < 4 Tanetal unravels, at [0241] >= 4 'NOTHING HAPPENS THIS TIME' and the band attacks
  ([0244] 1). Swept to (13,8) right after the fight above, the band attacked: Tanetal and three cultists died to the
  DBF and blows, but the elementals and golems pressed the front and **GARRET died**: reloaded `p223_back` (the reload
  rule). By the Lead's ruling this one should have been reloaded before round 1 (spells no longer full).
- **The crossing at (12,3) once used** (*code*, ecl53 8A8F; *seen*): it keeps the last crossing's x in [0017]; walking
  W from (13,3) onto it again landed (12,3) and W went no further (treated as the artery). Way W instead: (13,3) S to
  (13,8), W along row 8 ((8,8) jumps to (7,8)), N (6,7)..(6,5), W row 5 (passing the shaft: NO), S column 2 to (2,12).
  The shock square doesn't ask again at [0241] 4 (ecl53 850F).
- **Hiding from the band** (*code*, ecl55 8B0E): NO to the fork gives LAUGH ALONG / ATTACK / TRY TO HIDE; without
  ATTACK the band passes by only with [024C] bit 32 and [0241] <= 2 (then a 1-in-3 roll): at [0241] 4 every answer fights.
- **The band again at (7,10)** (swept there from (2,7), spells full: ruling (b); `est_tanband2_p223.txt`,
  `fight_p223_tanband2.log`): DBF @AT:34,12 killed three cultists in round 1 (Tanetal had already moved to (28,13));
  Slow @AT:28,13; **Tanetal stayed 45/45 through KELVAN's MM and three of ALWYN's blows** (not known why: images,
  or no damage to him); ALWYN beside Tanetal and two elementals fell 100 -> 28, his own HEAL was lost (hit before his
  turn: no CAST), then dead. Reloaded (a cleric's death), at the CONTEXT line. **Slot H = `p223_back`** ((13,0) in the
  Heart, rested, full; [0241] 4, [0242] 4, [024C] 0xF6, [0244] 0, [0245] 0).
- Next: the Talisman (5,12) by the row-8 way (approach (4,12) facing E); random band hits now fight every time:
  plan for one (ALWYN out of the front row, cures before he drops under half, Tanetal held or left to the fighters),
  or reload before round 1 when spells are short. Then the hunt (ids 32-38 in order, from (15,4)).
- **A difference that needed a code change: no** (no comparison with ours). Inbox: pools-of-darkness.md (the fork
  after the shock; the crossing's memory).

## Player 222 (2026-12-16): the shaft's 4 weapons; Tanetal's band won (a fake); the Watcher's cornucopia; the magnetic weapons won

- Lab `~/gbr/player_lab/p222` (p221 without logs or films; ledger `p222.csv`; estimates `est_tan_p222.txt`,
  `est_mag_p222.txt`; logs `fight_p222_tan.log`, `fight_p222_mag.log`; `hunt.sh N` walks (3,4) <-> (5,7) until a stop;
  `tt.sh N` one fight.py call with `plan_tan.txt` (LEFT carried; HOLD=, FLOG=); **`xroute.py X0 Y0 X1 Y1 [AVOID..]`**: a
  route in the Heart that models the crossings; drive it with `step.py DIRS`; `magnet.loadout`).
- **The shaft (4,5)** (walk.py from `p221_tools`, no hit): YES x4, each 200 XP and a TAKE (Hammer +3, 10 Arrows +3,
  2 Light Crossbows +3, all to HALDOR), NO: 'MOANDER'S HEART HAS QUICKENED.' [0243] 14, [0241] 2. `p222_weapons`.
- **The cornucopia is carried into fights** (*code*, ecl53 9C25: with [024E] bit 2 every Heart fight adds 1/5/2 to
  engine vars [0001]/[001C]/[002F], as the slime did): so the band came first, the cornucopia after.
- **Tanetal's band, try 1 won, nobody down** (met at (5,6) on `hunt.sh`; ATTACK; open ground, the knot 7-16 squares
  SE): NESSA DBF @AT:32,19 (Tanetal and cultists K, L dead in round 1), DBF @AT:36,21 (M, N); fighters held and cut
  the elementals as they came; **NESSA's Slow @AT:29,12 on the three golems** once they reached us; heals by touch
  (the cleric steps beside the member). 28,096 XP; 'TANETAL'S BODY DECAYS INTO BITS OF MOANDER. A FAKE!' [024C] 114
  (bit 32 set after that text). Tool losses: HASTE@HALDOR and CONE OF COLD@GROUP aimed 'no target' and were spent
  (Coach: friendly area spells @member and cones @group in Pools). `p222_tan_won`.
- Random hits at [0241] 2-3 (*code*, tables 9D3C-9D55 by [0241], 10% a step on id-0 squares): 0 agents (a fight),
  1 Tanetal's band, 7 'you wonder why', 4 nothing. **Agents were 18 Bits + an iron golem, then 6 Bits + 4 golems,
  then 9 Bits + 3 golems: each reloaded before round 1** (spells kept for the set fights; the Lead's ruling asked).
- **The Watcher** (cornucopia at (8,0) YES, then the id-30 spot (7,4) entered from another id: [0246] = 1, ecl53
  83E8): 'YOU PLACE IT BEFORE HER... DO YOU HELP?' YES: XP, **heartbeat 80**, the **tuning fork** ([023E] 1),
  [0241] 3, [0242] 3. `p222_watcher`. **With the fork, Tanetal's band is no fight**: 'DO YOU USE THE TUNING FORK?' YES:
  'TANETAL UNRAVELS INTO BITS... REVEALING FAKES' (seen twice).
- **The unguent's way** (*code*, ecl53 8A8F/8BF1): crossings id 24 (E-W: (2,3) (8,8) (12,3) (14,3)) jump x by 3
  (x > 10) or 1 when entered E/W; id 25 ((6,3) (10,3) (10,8)) jump y by 1 when entered N/S; entered the other way you
  stand in the artery. **The unguent: [0242] 3 and a step E from (11,3) onto (12,3) (lands x 15)**; (11,3) is reached
  only from (10,3) going E, and (10,3) only from **(9,3), the magnetic weapons**. walk.py doesn't model the jumps
  (it looped 79 steps on (8,8)): use xroute.py + step.py.
- **Leaving and re-entering the Heart works**: an artery end at the map edge (wall type 3) pushed outward ((7,0) N):
  'ARE YOU SURE YOU WANT TO LEAVE THE HEART?' YES: overland (20,3). Rested there (`p222_rested`; NESSA's ready
  Fireballs kept her 3rd-level slots: one Slow). (21,3) YES, (8,1)..(8,5) by k.py `M Up`, **CUT THROUGH** (no potion
  needed again: [023B] 1, [023F] bit 2): in at (13,0), every flag kept. `p222_back`; by hand to (8,3): `p222_magdoorb`
  (NESSA Minor Globe, Mirror Image, Shield; KELVAN Mirror Image).
- **The magnetic weapons (9,3), try 1 won, nobody down**: 'IRON GOLEMS SPRING FROM THE WALLS... THE GOLEMS ARE
  MAGNETIC!', the fork (no effect), 9 damage each prying the weapons loose; **6 iron golems 80 (2 x 4d10) + 4 large
  120** in a 4-wide corridor E of us. NESSA Slow @AT:30,12 then Haste @AT:25,12; fighters held, then walked to melee;
  TOMAS healed HALDOR (55) by touch. Ice Storm showed no damage on golems. 32,816 XP, Scale Mail (HALDOR),
  'YOUR WEAPONS ARE NOW MAGNETIC' ([024B] 5), swept by the artery to (3,3). **Slot H = `p222_magnet`** ((3,3) facing W,
  HP 76-135 of full, NESSA's Slow, Haste, Shield, 1 Mirror Image, Minor Globe and Ice Storm spent).
- Next: the unguent ((9,3) -> (10,3) E -> (11,3) E -> (12,3) E, at [0242] 3: 'BITS OF MOANDER RECOIL... DO YOU TAKE
  IT?' YES), then the Watcher's tea spot (stage 3), the wall shock, the Talisman (5,12).
- No code-change difference (no comparison with ours). Inbox: pools-of-darkness.md (the fork; crossings; golems).

## Player 221 (2026-12-16): the deep wound reached (the Bits slipped), the heart's wall cut: into Moander's Heart

- Lab `~/gbr/player_lab/p221` (p220 without logs or films; ledger `p221.csv`; `ecl53.txt`: block 53 (the Heart)
  by `tools/ecl.py dis ECL1.DAX 53 --pools`).
- From `p220_ovmin_won`: `rest.py ear.loadout --full --reload H --tries 2`: unbroken, 270 min, 'short' only for the
  clerics' slots the loadout overfills (as Player 220's): `p221_rested` (overland (27,7)). `ov_to.sh 21 3`: the 4 Bits
  met again at (23,5): **FLEE: YOU SLIP BY!**; (21,3) 'A WOUND CUTS DEEP INTO MOANDER'S SIDE. DO YOU ENTER?' YES:
  region 8 at (8,0) facing S (`p221_wound`).
- **The heart's wall** by hand (k.py `M`, `Up`): (8,1)..(8,4) nothing; **(8,5): 'YOU FEEL THE TREMENDOUS BEATING OF
  MOANDER'S HEART THROUGH THE TISSUE WALLS. WHAT DO YOU DO?' USE POTIONS / CUT THROUGH / NOTHING** at once, no SEARCH
  needed. **[0032] reads 0 both before and after** the handler ran (9ADB exits on [0032] = 0): [0032] is set only while
  a step's event runs (a moved-this-step flag, likely), so a read between steps can't see it. NOTHING, back to (8,4)
  facing S: `p221_walldoor` (rested, full). Then (8,5): USE POTIONS ('IT SEEMS TO WEAKEN. DO YOU CUT THROUGH?') YES:
  'YOU CUT THROUGH.' -> block 53: **'AS YOU SWIM INTO MOANDER'S HEART, SLIMY ORGANISMS CLING TO YOU. YOU CAN BARELY
  MOVE.'** ([0241] = 0: no ward yet; the Watcher's potions set it to 1, ecl53 8D3E). At (2,15) facing N:
  **`p221_heart`** (slot H). [0243] = 60, [024B] = 1, [023C] = 2.
- **The Heart's script** (*code*, `ecl53.txt`, `ecl55.txt` = block 55, the Heart's texts and Tanetal's menu; read by a
  helper, checked in play where noted): a step runs id = [002D] & 63 through ON_GOTO 8428 (id 24/25 crossings move
  you; 26-30 the Watcher's spots; 5 (4,5) the shaft and blade; 9 (11,1) the tools; 7 (8,0) the cornucopia; 8 (5,12)
  the Talisman's fight; 3 (9,3) the magnetic weapons; 2/44 (13,7) the left ventricle's wall; 32-38 a chase). The
  **heartbeat**: [009B] counts steps, DUB at [0243]/2, LUB at [0243] (60; the shaft sets 14, the Watcher's spell 80):
  you're swept only standing on a LUB (ids 10-18) or DUB (20-23) artery on that step. **The first four random hits
  are story events** (*seen*: 'the remains of the army' [024A] 32, 'you scrape off slime' 4, the Watcher's 'go check
  the left ventricle' [024C] 16, 'two soldiers asleep' 1); then **the Watcher at a spot** (*seen*, (1,13), id 26):
  journal 16, 'DO YOU ADMINISTER THE POTIONS?' YES: **[0241] = 1, the slime falls away** (`p221_clean`).
  **The tools at (11,1)** YES ([024A] 173): `p221_tools` (walk.py from (1,13), 34 steps).
- **Tanetal's band** (a random hit, outcome 1, at [0241] 1): 'TANETAL AND HIS MINIONS STRIDE INTO VIEW... LAUGH ALONG
  / ATTACK / TRY TO HIDE' (55: 8B0E): with [024C] bit 32 clear every answer fights (ATTACK sets [0244] = 1). TANETAL
  45 HP (a fake? 55 8C57 'unravels into bits' later), 6 fire elementals 72, 3 large iron golems 120, 4 cultists 72
  (table row 0). **Try 1** (at (2,7), a diagonal corridor; `est_tan1_p221.txt`, `fight_p221_tan1.log`): NESSA's cones
  had no line (boxed behind HALDOR); DBF @AT:24,9 and Hold Person on the cultists, blows on the elementals: all but the
  golems dead with nobody hurt. The golems stayed idle behind walls; **chased by the fighters one at a time they
  struck ~45 a round: KELVAN unconscious (st 4), GARRET dying (st 5) and dead before a cure reached him** (my order:
  HALDOR finished the golem first). Won, then reloaded (death). After the win: [0244] 1, [024C] 80 (bit 64; 32 not yet
  seen: read before the treasure screen). **Try 2** (new seed, met at (4,14) on the walk to the shaft; open ground, the
  band W of us in one knot; `est_tan2_p221.txt`, `fight_p221_tan2.log`): Cone of Cold x2, Ice Storm, MM, Hold Person:
  two elementals hurt, one killed, the knot pressed in; TOMAS walked into the front to cure ALWYN (8/85): **left
  unfinished at the CONTEXT line** (01:04). **Slot H = `p221_tools`** ((11,1) facing E, full, rested; restore with
  `./restore.sh p221_tools`).
- Next: the band (it seems to come at the first random hit after the tools; winning it is step F: [024C] bit 32 for
  the Watcher's later stages); then the shaft (4,5) (4 weapons; the 5th stings), the cornucopia, the Watcher, the
  magnetic weapons, the unguent, the wall shock, the Talisman (5,12).
- No code-change difference (no comparison with ours). Inbox: pools-of-darkness.md (the golems; the story hits).

## Player 220 (2026-12-16): the priestess saved in try 4, nobody down; the amphora cast into the throat; the heart's wall is in the deep wound

- Lab `~/gbr/player_lab/p220` (p219 without logs or films; ledger `p220.csv`; estimate `est_pr_p220.txt`; logs
  `fight_p220_pr.log`, `fight_p220_ov*.log`; films `p220/films/p220_pr_t1..4`, `p220_ov*`; `enterp.sh DOOR FILM`:
  restore, new seed, film, step N onto (2,14), YES; `st.py`: square and [00A0] [00A4] [0224] [0234]).
- **Why Player 219's walk raised no event:** the squares do fire on a plain step (by hand, k.py `M` then arrows), but
  each handler needs the other's flag: **id 30 (pursuit, (4,12) (3,15)) needs [00A0] = 0, id 18 (scream, (2,14) (5,13))
  needs [00A0] = 255**; each flips it and adds 1 to [00A4]; with [00A4] = 3 either asks DO YOU SAVE HER. From (1,15):
  (3,15) pursuit, (2,14) scream, (3,15) pursuit, then (2,14) the question (four steps between them). Player 219's
  walk started on (2,14)/(3,15) in an order that met a scream first with [00A0] = 0 (silent exit) and its reads came
  after a reload. Exits in block 52 take the facing ([0011]: the hair leaves stepping S on (1,15), the mouth E on (15,7)).
- **The priestess fight** (9 Moander cultists 72 HP, cleric 9 + 3 fire elementals 72, large): the same placement every
  try: ours in rows 13-14 at (26-29,13-14) against a wall, cultists D E F adjacent on row 12, four more on row 11,
  G (30,12) and H (23,12) on the ends, elementals A (25,12-13), C (24,12-13), B (29,12-13).
  Try 1: NESSA's DBF @AT:25,10 + blows killed 7 cultists in round 1; elemental B (next to NESSA at 29,14) killed
  her in round 2. Try 2 (same): round 2 NESSA, KELVAN and TOMAS had **no CAST** in their menus. **The rule**
  (*code*, Pools rebuild cbtacts.pas: any damage clears castAllowed until the round ends; BeginRound sets it again):
  **a member hit before his turn cannot cast that round** (and a delayed spell is lost). Try 3: **party order NESSA
  6th** (camp ALTER ORDER; placement follows the order: slot 6 stands at (27,14), no foe adjacent): she still fell in
  round 3 to the casters (G at (30,12) never touched; Blade Barrier ticks, likely). **Try 4 won, nobody down**
  (NESSA 69/69): round 1 NESSA DBF @AT:25,10, **KELVAN Magic Missile @AT:30,12 on G** (every cultist damaged in round 1:
  damage cancels their delayed casts), blows on D/E/F; 6 dead in round 1, the rest by MM and blows. 750 XP; 9 Banded
  +2 and 9 Trident +3 left (the party is over its weight allowance and better armed). **`p220_priestess_won`** (2,14).
  The party order stays **NESSA 6th, KELVAN 5th**.
- **The amphora** (5,14): YES, [0234] = 0xD1 (bit 128). `p220_amphora`. Out of the hair ((1,15) facing S), overland
  to the mouth (29,7) with no encounter, (15,7) W to **(10,7): DO YOU CAST THE AMPHORA INTO IT? YES**: 500 XP, [023F]
  bit 1, blown out to (29,7). No REST in the mouth (camp SAVE VIEW MAGIC ALTER EXIT): rested at overland (30,7)
  (`p220_rested`; once broken, and DOSBox/Xvfb :97 restarted during the reload: restored, rested unbroken 555 min).
- **The heart's wall is not in the mouth**: the mouth is a closed 2x6 corridor ending in the throat. The wall
  squares (8-10,5) (id 29) and (12,4-5) (id 22) share a pocket of block 52's map with one exit, **(8,0) leaving N**:
  region 8 (or 9) by the on-move table: **the deep wound, overland (21,3)**. The wall also needs ECL [0032] <> 0
  (an engine variable: not known yet).
- Overland toward (21,3): **2 black Bane minions at (27,7)** (flee failed): Magic Missiles, won in try 1, nobody down
  (`p220_ovmin_won`, (27,7)). **4 Bits at (23,5)** (flee failed): NESSA's Slow @AT:40,13 on the near pair; the far Bit
  B came 9 squares in round 1 and killed NESSA (61 HP) before her second turn: reloaded. **Slot H = `p220_ovmin_won`**
  (overland (27,7), HP 8 below full, NESSA 2 and KELVAN 2 Magic Missiles spent).
- No code-change difference (no comparison with ours). Inbox: pools-of-darkness.md (a hit member can't cast; party
  order sets placement).

## Player 219 (2026-12-15): Aeghwaet's fight 4 (blue minions) won in try 2, nobody down; his reward; to the priestess

- Lab `~/gbr/player_lab/p219` (p218 without logs or films; ledger `p219.csv`; estimate `est_f4_p219.txt`; log
  `fight_p219_f4.log`; films `p219/films/p219_f4_t1..2`). `fight218.py` (NOMELEE=MINION) carried over.
- **The rules that decided it** (*code*, Pools of Darkness' rebuild, read only): **the blue's breath** (magic.pas
  EffBreatheLightning) does **the blue's max HP (45; half on a save: the 22 seen)** along a path from its target that
  bounces off walls, **at most 3 times a fight per blue**; **casting time**: a spell whose table castTime div 3 is 0
  goes off at once (Magic Missile, Delayed Blast Fireball, Mirror Image, Stinking Cloud, the Power Words); others
  begin casting and are delayed in the round (Hold Monsters, Cone of Cold, Fireball, Ice Storm, Slow: 1; Blade
  Barrier, Meteor Swarm: 3), lost if the caster is hit meanwhile. Power Word Blind (<= 100 HP of targets, no save)
  only gives -4 to hit, AC and saves: it doesn't stop a breath.
- Try 1 (from `p218_door4b`, the same placement as Player 218's): NESSA's Hold Monsters first: delayed, the breaths
  came first, none held; KELVAN's MM killed D; by round 3 ALWYN 8, TOMAS 18, KELVAN 29: reloaded.
- **Try 2 won, nobody down**: **NESSA's Delayed Blast Fireball @AT:30,14** first (instant; A, B and elemental E;
  ALWYN 3 squares off) killed A and B; KELVAN's and NESSA's Magic Missiles killed D and C; the fighters (no blows on a
  blue) and KELVAN cut the elementals; the clerics cured (ALWYN 100 -> 11 at the end). 4,631 XP each, no treasure.
  **`p219_fight4_won`** (10,15).
- **Aeghwaet's reward** (12,8): 'A SMALL REWARD': four potions (two val 80, two val 2,000: the Extra Healings and
  the Elixirs of Youth, unidentified; taken by HALDOR, ALWYN, GARRET, TOMAS), then **the two vials** ([023B] = 1: the
  heart's wall takes 'USE POTIONS', ecl52 9B2B) and his healing services (a temple's menu; not used).
  **`p219_reward`** (12,8).
- Out by (12,15) to the overland (16,12) (`p219_ov1612`), rested full (`p219_rested`). **Where the Heart's way is**
  (*code*, `ecl52.txt`; block 51's terrain table 8B23): overland terrain 30+N enters block 52's region N at the
  table 9C36/9C41/9C4C: **2 = Moander's mouth (29,7) -> (15,7)**, 3 the cult (4,2), 4 the tear duct (32,8), 5 the
  depression (12,4), **6 the forest of Moander's hair (34,13) -> (1,15): the priestess**, 7 the Ear (27,11), 8 the
  deep wound (21,3). Block 52's step events (id = info & 63): **18 (2,14), (5,13) and 30 (4,12), (3,15)** alternate
  scream / pursuit ([00A0] 0 <-> 255, [00A4] counts); at [00A4] = 3 'MOANDER CULTISTS ARE FORCING THE PRIESTESS
  TOWARD ELEMENTALS. DO YOU SAVE HER?' YES: 9 cultists (mon 84) + 3 elementals (43), then 750 XP, her story,
  [0234] bit 64; **19 (5,14) the amphora** (after her). **21 (10,6-7) the throat**: with the amphora 'DO YOU CAST
  THE AMPHORA INTO IT?' YES: 500 XP, [023F] bit 1 (slows the heart), blown out of the mouth; without it you get stuck.
  **29 (8-10,5) and 22 (12,4-5): the heart's wall**: USE POTIONS (needs [023B], Aeghwaet's vials), CUT THROUGH:
  block 53.
- Toward the hair: **6 Bits at (26,12)** (flee failed): NESSA's Delayed Blast @group did **nothing** (all five
  unhurt; fire), a Bit held NESSA (TOMAS's DISPEL MAGIC freed her: `dispel=TOMAS:2` worked), GARRET and NESSA died
  in the press: reloaded `p219_rested` with a new seed. Second walk: **5 umber hulks at (31,12)** (flee failed): won
  in try 1, nobody hurt (DBF x2 + Fireball + Ice Storm on the knot as it came, MM). `p219_ovhulks_won`, rested there
  (`p219_rested3`), on to (34,13): 'A WOMAN'S SCREAM... DO YOU ENTER?' YES: **`p219_hair` = slot H** ((1,15) in the
  hair, rested, full).
- Open: walking (3,15), (2,14), (3,15) raised no text and left [00A0] = [00A4] = 0 (read with `mem.ecl`); the walker
  may step through without the event, or the reading is wrong: Player 220 steps by hand (k.py) and reads the screen.
- No code-change difference (no comparison with ours this run). Inbox: pools-of-darkness.md (instant spells, the
  blue breath, Bits and fire).

## Player 218 (2026-12-15): Aeghwaet's fights 2 (Bits) and 3 (red mages) won, nobody down; fight 4 (blue minions) lost twice

- Lab `~/gbr/player_lab/p218` (p217 without logs or films; ledger `p218.csv`; estimate `est_bits_p218.txt`; log
  `fight_p218_bits.log`; films `p218/films/`; `enter11.sh SAVE FILM`: restore, new seed, film, step N into (11,10)).
- **Fight 2 from another square** (the order is by count, so (11,10) gives the Bits too): walk.py from (9,15) to
  (11,11) (avoiding the other fight squares), `p218_door11` (facing N), buffed `p218_door11b` (NESSA Mirror Image +
  Shield, TOMAS Prayer). The ground: a NW-SE diagonal corridor; only large A and B touch our front row (GARRET,
  HALDOR, ALWYN at (26-28,13)); at (10,15) four large ones pressed two members.
- Restart (r0, counted apart): GARRET 144 -> 0 in round 1 before NESSA's turn (A and B on him). **Try 1 won, nobody
  down: NESSA's SLOW @AT:25,11 first** (*code*: Slow has no save and keeps only the foes' side, up to the caster's level
  in targets, so ours inside the area are safe); slowed, the Bits hardly struck (GARRET 144 -> 66 over the fight); blows
  and Magic Missiles killed B, D, A, E, F; Ice Storms missed (they had moved); large C walked round the S wall and the
  fighters (MELEE) cut it. **`p218_fight2_won`** (11,10).
- Rest on the overland (16,12): try 1 broken by 6 Bits (NESSA without Slow: the rest had not relearnt it); KELVAN
  118 -> 0 in one round: reloaded `p218_fight2_won`, walked out again ((12,15) step S, Aeghwaet's YES, the wound's
  NO), `p218_ov1612`; `rest.py ear.loadout --full --reload H --tries 2`: ok but short (NESSA's SLOW 'no free slot': a
  third Fireball held the 3rd-level slot). `p218_rested`.
- **Fight 3 (8 red mages 56 + 4 earth elementals 72) at (6,11), from (7,11) facing W** (`p218_door3`, buffed
  `p218_door3b`: NESSA Mirror Image + Shield + Minor Globe, TOMAS Prayer; `est_f3_p218.txt`): the mages stand in our
  front (A, B, D adjacent), the elementals behind them. **Won in try 1, nobody down** (ALWYN 100 -> 53): blows on the
  adjacent mages, TOMAS/ALWYN Hold Person on mages, **NESSA's Ice Storm @AT:24,11 (12 to each in the knot), then
  Fireball @AT:24,11 killed the rest** (neither red mages nor earth elementals resist fire). `p218_fight3_won` (6,11).
- Rested again at (16,12) (`out_rest.sh SAVE`: out by (12,15) to (16,12) and save; `p218_ov1612b`; rest ok, NESSA's
  Slow back): `p218_rested2`. **Fight 4 at (10,15)** (the only square left), from (9,15) facing E (`p218_door4`,
  buffed `p218_door4b`; `est_f4_p218.txt`; films `p218_f4_t1..2`): blues D (26,10-11), C (27,11-12) on GARRET,
  HALDOR, ALWYN; A, B (28-29,13-14); elementals behind. **Lab copy `fight218.py`** (NOMELEE=MINION: nobody strikes
  a foe whose name holds it; END instead of GUARD).
- **What the blues do** (*seen*, the film read with tesseract; *code*, Pools of Darkness' rebuild, effhndlr
  EffZapAttacker): **MINION OF BANE BREATHES LIGHTNING**, 22 a member hit, the bolt crossing several of us and
  bouncing (round 1: NESSA 69 -> 25, KELVAN 118 -> 74, HALDOR, ALWYN -44); **a damager within 1 square of a blue is
  zapped for double the damage** (distance < 2: melee or a spell from next to it; ranged Magic Missiles are safe: one
  did 42). Slow lands on them ('IS SLOWED').
- Try 1 (Slow, Blade Barriers on both blue pairs, MM): round 2 HALDOR, NESSA, KELVAN down; the barriers killed none.
  Try 2 (DBF @AT:30,14 first): NESSA hit before her turn (cast lost), KELVAN's MM killed D, round 2 KELVAN 51 -> 0.
  Both reloaded. **Slot H = `p218_door4`** ((9,15) facing E, unbuffed, full HP and spells).
- Next (Player 219): the breath is the killer, at once and on everyone: options: spread out at once (out of shared
  lines; the bolt bounces off the S wall), Minor Globe doesn't stop breath; kill the blues from range in round 1
  (NESSA's MM 42 = nearly one), Hold Monsters on the blues (they save?), heal NESSA before her second round; the
  rebuild's monster data or the cluebook may say what stops the breath. No code-change difference.

## Player 217 (2026-12-15): Aeghwaet found; his wound's fight 1 (8 Bane minions) won in try 2; fight 2 (Bits) lost twice

- Lab `~/gbr/player_lab/p217` (p216 without logs or films; ledger `p217.csv`; estimates `est_min8_p217.txt`,
  `est_bits_p217.txt`; logs `fight_p217_*.log`; films `p217/films/` (min8 t1-t2, bits t1-t2)). Fixed in the lab copy:
  the `*.sh` called a lab `k.py`/`campcast.py` that no longer import (now `../shared/`); `ov_to.sh X Y [avoid]`: the
  overland walk with FLEE (ov_ear.sh with a target).
- **Where Aeghwaet is** (*code*, `ecl52.txt`, `ecl51.txt`): block 52 holds the Ear, the cult and the wounds as regions
  ([0x224]); overland terrain 31 at **(15,13)** ('A GREAT WOUND...') enters **region 1**. Aeghwaet is the young man at
  **(12,12)** (id 11, 8BF0): YES = 200 XP each and 0x232 bit 128. **He asks for four fights, in a fixed order by the
  count done (0x233), not by square**: squares (6,11), (11,10), (10,15), (14,13) (ids 14-17, one-shot by bit in 0x239);
  monster tables 9C1E..: **1) 6 black Minions of Bane (mon 8, 36 HP, casters) + 2 red (mon 10, 54)**; **2) 4 large
  Bits 81 + 2 Bits 63**; **3) 8 Red Mages + 4 Earth Elementals**; **4) 4 blue Minions (mon 9, 45: return double damage
  to strikers; no melee) + 3 Earth Elementals**. 150 XP each a fight. When 0x239 = 30, (12,8) gives his reward (the
  potions for the Heart). Leaving region 1 meanwhile: 'DON'T LEAVE!... ARE YOU TRULY LEAVING?' YES leaves, no loss.
  **No REST or FIX in the wound** (camp SAVE VIEW MAGIC ALTER EXIT), nor on the overland site square (15,13): **rest at
  (16,12)** (one step UR), worked unbroken (585 min).
- Overland from the Ear (`p217_earout`): FLEE failed; 6 Bits at (20,11) stoned/killed NESSA and KELVAN (reloaded, new
  seed); then 4 Bane minions at (19,11): DBF killed two, ALWYN dying (bandaged by KELVAN: BANDAGE showed in his menu
  though not adjacent), two fled: won (`p217_ovmin_won`), rested there (`p217_ovrested`). `p217_aeghwaet` at (12,12).
- **Fight 1 (14,13), from (14,12) facing S** (`p217_door1b`: NESSA Mirror Image + Shield, ALWYN Prot. Evil 10',
  TOMAS Prayer): we start in a corner pocket (walls N), six blacks in a row adjacent S of the front row, the reds
  behind. Try 1: **Slay Living does nothing (minions ignore death magic)**; ALWYN fell in round 1, everyone else
  -70 to -99 (their spells and breath): restarted (the round-1 rule). **Try 2 won, nobody down**: blows on the row,
  **NESSA's DBF @AT:29,16 behind the row** (killed the two blacks at 28-29,13; the reds are fire-immune: 0),
  TOMAS's Blade Barrier @AT:24,13 on the W end, Hold Monsters held a red, the fighters cut it; ALWYN healed himself
  (Heal) at 10. **`p217_fight1_won`** (14,13).
- **Fight 2 (10,15), from (9,15) facing E** (`p217_door2b`: Mirror Image + Shield, Prayer): a band with a wall S;
  ours at (23-27,11-13), the Bits all E in one knot, large B and A adjacent to HALDOR and ALWYN. **Cone of Cold has no
  line** (NESSA at 25,13 boxed behind ALWYN and HALDOR: `@group` exits the aim, the spell kept), Ice Storm hits one
  or two. Try 1: KELVAN (MELEE) walked into the knot, 118 -> dead in one round; try 2 (all holding): **ALWYN 100 ->
  dead in round 1** (four large Bits on him). Both reloaded. **Slot H = `p217_door2`** ((9,15), unbuffed, full).
- Next (Player 218): fight 2 needs a different opening: a member off ALWYN's square before the press (he is the
  corner of the line), or fight 2 from another square (the order is fixed, the ground isn't: (11,10) or (6,11)), Hold
  Monsters on the adjacent pair first, cones once a line opens. Then fights 3-4 (no melee on the blue minions).
- No code-change difference (no comparison with ours this run).

## Player 216 (2026-12-15): the Ear's (15,2) Bits won in try 1, nobody down; the hermit's armour and six levels

- Lab `~/gbr/player_lab/p216` (p215 without logs or films; ledger `p216.csv`; estimate `est_bits152_p216.txt`; log
  `fight_p216_bits152.log`; film `films/p216_bits152_t1.mp4`).
- From `p215_bits134_won`: rested full at (13,4) (`bits.loadout --full`, 615 min, unbroken; 'short' only for slots the
  loadout overfills): `p216_rested`. walk.py's way to (15,2) is N W N N N E E E S: the step before is **(15,1)**
  (entered facing S): `p216_door152`; NESSA Mirror Image + Shield, TOMAS Prayer in camp: `p216_door152b`.
- **(15,2)'s Bits, won in try 1, nobody down or stoned** (S1 + focus): the same placement as Player 213's: A adjacent S
  of HALDOR/GARRET, C behind it SE, B and the large D NW in line down the diagonal corridor toward NESSA (25,11).
  Round 1: GARRET, HALDOR and KELVAN's Magic Missile killed A; **NESSA's Cone of Cold @AT:22,8 down the NW diagonal**
  (B and D in line, none of ours in it; a cone at A would have crossed ALWYN) left B at 1 and D at 2; TOMAS's barrier
  @AT:24,9 and ALWYN's @AT:30,15 (landed at 24-25,9-10 and 27-28,13-14, by nobody of ours). Round 2-3: Magic Missiles
  finished B and D; C stayed behind the barrier: Ice Storm and a Magic Missile killed it. 8,799 XP each, no treasure.
  **`p216_bits152_won`** (15,2).
- **The hermit (14,2)**: TALK ('GO AWAY, I SAID!'): XP, his story (journal 58: an army went into Moander for his heart
  and vanished); 'THIS BIT OF ARMOR. DO YOU WANT IT?' YES: 1,333 XP each and a pile of six (`pile.py` by type + plus,
  the TAKE list by name, in the same order): Long Sword +3 (GARRET), **Shield +3 and Plate Mail +2 (ALWYN: AC -3 ->
  -7**, `ready.py ALWYN #1 #3 #7 #8`; his banded +2 and plain shield carried, movement 6), Leather +4 (HALDOR), Ring
  Mail +4 (TOMAS), Trident +4 (KELVAN). 'BEFORE ENTERING THE HEART, TALK TO AEGHWAET. HE LIVES WEST OF HERE.'
  **TRAIN? YES** opens the hall's menu: `train.py --max 6` trained five levels and stopped at **NESSA's spell choice**
  (fight's lit-row reader saw nothing there: a screenshot showed the light; picked **Iron Skin**), a second call trained
  KELVAN (ranger 23): **no level waits**. BEGIN ADVENTURING by `opx._light`, Enter, Enter at EXIT.
- Rested at (14,2) (REST allowed). NESSA's new 9th-level slot: **rest.py didn't fill METEOR SWARM** from `ear.loadout`
  (bits.loadout + METEOR SWARM; the slot stayed free, no 'not known' line); memorized by hand
  (`camp.open_memorize`, `_light_and_memorize`, `close_memorize`) and rested again: ready. For the Coach: rest.py's
  fill skips a spell past an earlier 'no free slot' at a higher level? Not chased. **`p216_hermit_trained` = slot H**
  (14,2), HP 153 100 144 85 69 118, full.
- Next: Aeghwaet, west of the hermit; then the Heart.
- No code-change difference. Lesson (Inbox): a cone down the corridor's diagonal at the far pair.

## Player 215 (2026-12-15): the belongings, the captives freed, out of the cult; a patrol won; rested on the overland

- Lab `~/gbr/player_lab/p215` (p214 without logs or films; ledger `p215.csv`; `pile.py` lists a treasure pile;
  `ov_ear.sh` steps the overland toward the Ear (27,11), FLEE on every encounter; estimate `est_patrol_p215.txt`; log
  `fight_p215_patrol.log`).
- **The belongings pile doesn't come back** on `p214_belongings` (SEARCH, LOOK, off and on: nothing; *code*: b52 9537
  TREASURE, COMBAT, then 0x234 bit 16 set: the pile is gone once its screen closes). From **`p214_ritual_won`** (6,7)
  walked onto (8,7) again: took Helm +2 (HALDOR, AC -6 -> -7), Shield +2 (KELVAN; his plain shield off, -6 -> -8),
  Boots +2 (NESSA, 0 -> -2), Long Sword +3 (ALWYN, spare), Ring Mail +2 (TOMAS, spare). Healed in camp (ALWYN Heal on
  GARRET, Cure Serious x3 on HALDOR). `p215_claimed`.
- **The captives (6,3)**: walk.py by (7,6), (7,5), (6,4); YES: cut free, 500 XP, no fight. `p215_freed`.
- **Out**: the exit is (0,3) (event id 3), stepping **W** from it (M, Left, Up): DO YOU WANT TO LEAVE? YES; the overland
  (block 51) at (4,2) by the wall of flesh (DO YOU ENTER? NO). `p215_out`. **No REST at (4,2)** (camp SAVE VIEW MAGIC
  ALTER EXIT) **but REST and FIX at (8,3)** after the patrol.
- **Overland toward the Ear**: FLEE failed three times in four (Bane minions at (5,2) and (15,5), Bits at (10,5);
  reloaded `p215_out` with new seeds), then a **human patrol at (8,3) (5 cultists 72 + 2 black mages 57): won, nobody
  dead**: Fireball @16,3 on their row (2 dead, 2 at 5), KELVAN cut the two, the fighters closed, Magic Missiles; Cone
  of Cold's aim found no target at range (lost). **TOMAS fell in a cultist's Blade Barrier** (I read the BLADE line a
  call late); bandaged by GARRET (CONTINUE BATTLE? YES; the others DELAY; B with GARRET next to him); the round's tick
  didn't kill him (0 HP, unconscious). Took 2 Cloaks +1 (ALWYN, TOMAS: no AC change over magic armour), a mage scroll
  and Darts +2 (NESSA), Leather +3 and Arrows +3 (KELVAN). `p215_patrol_won`. Healed, **rested full** (bits.loadout,
  270 min, unbroken): **`p215_rested`** at (8,3).
- **Bane minions at (18,5)** (2, flee failed): DBF x3 and KELVAN's Magic Missiles, won, nobody down
  (`p215_minions_won`). **A second human patrol at (26,10)** (5 dark warriors 80 + 2 black mages 57, in two knots NW and
  E with us between: the two-front set-up): DBF on the E knot (its mage dead; the warriors spread before it went off),
  ALWYN 98 -> 25 from the NW mage (healed), Hold Monsters + Hold Person held two warriors, DBF on the NW knot killed its
  mage, the fighters cut: **won, nobody down** (`p215_patrol2_won`; a mage scroll taken). Rested full at (26,10)
  (`p215_rested2`). Entered the Ear (27,11) -> (15,5) ('GO AWAY! I WANT NONE OF YOUR SCHEMES!': the entry text).
- **On Jeremy's branch the Ear is fresh** (ECL var 0x238 = 0x0C: neither Bits event (bits 128, 64) nor the hermit (16)
  done); walk.py's only way to the hermit (14,2) crosses both (13,4) and (15,2). `p215_ear` at (15,5).
- **The Ear's Bits at (13,4), won in try 1, nobody down or stoned** (`est_bits134_p215.txt`, film
  `films/p215_bits134_t1.mp4`; NESSA Mirror Image + Shield, TOMAS Prayer in camp): the placement differs from Player
  213's: B adjacent NW, the large D behind it, A and C at the SE end (32-35,18-19) beyond the row-15 neck. Plan S1 (the
  funnel, Jeremy 21:28): barriers across the SE neck (TOMAS @AT:30,15, ALWYN @AT:28,15). **Round 1: GARRET, HALDOR,
  KELVAN's Magic Missile and NESSA's Cone killed B and the large D**; C reached (30,15) by NESSA before the barriers
  opened; **neither barrier ever landed** (no BLADE line after; casting time: the fight was over first, not a finding).
  Cone + Ice Storm @31,18 + blows killed C and A. **`p215_bits134_won` = slot H** (13,4); HP 150 53 141 56 58 116.
  6 levels wait (TRAIN at the hermit).
- Next: (15,2)'s Bits (rest at (13,4) first if the square allows; Mirror Image + Shield on NESSA), then the hermit.
- No code-change difference. Lesson (Inbox): kill the adjacent Bits pair in round 1 with blows + Cone; the far pair
  needs a round to close.

## Player 214 (2026-12-15): on Jeremy's save; the cult's (2,7) band and the ritual won on real stats

- Lab `~/gbr/player_lab/p214` (p213 without logs or films; ledger `p214.csv`; estimates `est_band27_p214.txt`,
  `est_ritual_p214.txt`; logs `fight_p214_*.log`; films `p214/films/`). `ft1.sh PLAN [TURNS]`: terrain.py's rows, then
  fight.py (--hold all --danger 0).
- **Switched to Jeremy's save** (the Lead's 21:03): `pools/jeremy_J_cultwon_1215_2103` (his cult entrance win by hand,
  real stats, nobody dead). Slot H backed up as `pools/p214_slotH_backup`, the old slot J as `pools/p214_oldJ_backup`;
  the old J files removed from pdroot/SAVE first (it had EFX files for members 2-4 that Jeremy's J lacks), his copied as
  J and booted J; saved to H as `p214_jeremy_cult` (the pallets room (2,5)). HP 138 98 137 83 68 115 (GARRET full, not
  17). `p213_cultwon` kept as the edited branch's backup only.
- **The cult has no REST or FIX** (camp menu SAVE VIEW MAGIC ALTER EXIT): the party goes on with Jeremy's memorized set
  (rest.py: 'no free slot', 'rested 0 min'); healed between fights with the clerics' Cure Serious and Heal in camp.
- **(2,7), 12 cultists** (`p214_door27` at (1,7); NESSA Mirror Image, Shield, Globe of Invulnerability in camp, TOMAS
  Protection Evil 10'): the same ring as (3,3): a corridor 4 wide (y11-14, walls whole from x15 to x46), east six on a
  diagonal, west six 2-6 away. **S8 doesn't fit** (no wall in reach). Try 1 lost (NESSA dead, 3 held); try 2 won the
  field but **KELVAN dead: the cultists' Blade Barriers did it** (ALWYN, TOMAS, NESSA dying in their squares; KELVAN
  walked into one to bandage NESSA; HALDOR 30 -> 0 at the round's end); reloaded. **Try 3 won, nobody down**: DBF
  @20,12 on the west six, ALWYN's barrier @28,12 on the east knot, holds and cut the held, members stepped out of the
  cultists' 5-cell barrier before its tick; one fled. `p214_band27_won`.
- **The ritual (6,7), 9 cultists** (`p214_door67` at (5,7); NESSA Mirror Image + Minor Globe): the same east knot
  beside us, four in a row at y7 NW. **Won in 2 rounds, nobody down**: DBF @21,7 killed all four, GARRET cut a held
  one, ALWYN's barrier @28,13 and the fighters the rest (HALDOR and GARRET walked into our own barrier at the end:
  97, 66). Took the altar's 4 magic items (types 6+4, 29+4, 40+1, 30+4), coins shared; banded +2 and tridents +3 left.
  **`p214_ritual_won` ** (at (6,7)).
- **The belongings (8,7)**: a pile of 15 unidentified items (types 18+3, 41+2, 32+2, 37+2, 45+2 and mundane ones):
  left on the square for now (the context ran out); claim the magic ones next run. **`p214_belongings` = slot H** (8,7),
  HP 97 94 66 83 68 115, no rest possible. Next: the captives (6,3) via (6,6), (7,6), the door (7,5), (6,4); the exit
  (force field until they are freed); the woman at (3,0) past the (3,3) band optional; then the hermit (TALK, YES, TRAIN).
- Lessons: in the cult the cultists' Blade Barriers kill, not their holds (DBF first on the far group; every member out
  of a B square at his turn; fight.py's MELEE/MV walked members into barriers: Coach 15 fixes it). No code-change difference.

## Player 213 (2026-12-15): the cult's entrance by the edited pass; the cult locks us in; the Ear's Bits won

- Lab `~/gbr/player_lab/p213` (p212 without logs; ledger `p213.csv`; estimates `est_cult_p213.txt`, `est_band33_p213.txt`,
  `est_bits_p213.txt`; logs `fight_p213_*.log`; films `p213/films/`). `bits.loadout`: moander.loadout with NESSA's Death
  Spell and Disintegrate as Stone to Flesh x2.
- **The edited pass (assisted; Jeremy's 20:13, the Lead's 20:39):** `cheat.py p212_door p213_cheatdoor` (originals in
  `cheat_orig_p213_cheatdoor.json`); tries 2-3's opening (ALWYN's barrier on C (28,13), DBF @21,13, TOMAS out to (24,10)
  and his barrier @25,13, Fireball @22,13): **won in round 3, nobody hurt**, no cultist spell took hold (MR 255). Saved
  `p213_cheat_won`; `uncheat.py` -> **`p213_cultwon`** (real HP 150 98 141 83 68 116, real saves, MR 0, checked on the
  screen after boot). Film `p213_cult_t1.mp4` (copied to .lab/for-jeremy/). `p212_door` kept unedited.
- **Found (*code*, b52's ECL, `ecl52.txt`; the event table is 0-based on the map's ids):** the cult's exit squares (id 3,
  region 3, facing W, on-move 848F) say THE CULTISTS HAVE SET UP A FORCE FIELD until the captives are freed (0x232 bit
  32). From the pallets room (2,5) the captives (6,3, id 23), the belongings (8,7, id 20) and the exit all lie past
  (2,7) (id 36, 935A: 12 cultists, 0x23F bit 64) and (6,7) (id 25, the ritual 92C4: 9 cultists); the woman (3,0, id 24)
  only past (3,3) (id 26, 9350: 12 cultists, 0x23F bit 128). ECL vars read with `game.Game().mem.ecl(0x23F)` etc.
- **The (3,3) band, real stats, 2 tries lost** (films p213_band33_t1..2): we stand in a ring of 12 (east six on a diagonal,
  three adjacent; west six 3-8 away). DBF @20,12 kills 3 of the west, ALWYN's barrier on A/E; but HALDOR is held in round
  1-2 next to a cultist and slain at once (try 2), or a barrier lands on a 2x2 holding a held fighter and NESSA (try 1).
  Set aside: request to the Lead (board).
- **The Ear from p212_door** (real stats): `ovto51.sh 27 11`; overland Bits x5 at (10,3) (FLEE failed): **DBF x2, Fireball
  and two Blade Barriers did 0** (fire immune; blades too): reloaded with a new seed; then FLEE slipped past Bane minions
  twice and a human patrol. Entered (15,5), saved `p213_ear`; rested (`bits.loadout`), `p213_ear_rested`.
- **The Ear's Bits at (13,4)** (3 x 72 + large 81): try 1 NESSA stoned in round 1 (C ran up the SE corridor from (34,18));
  try 2 (Mirror Image + Shield on NESSA in camp, new seed) **won**: Hold Monsters held nothing twice (casting time; they
  save), HALDOR stoned before it opened; Cone of Cold x3, Ice Storm @24,10, Magic Missiles and blows. NESSA's Stone to Flesh
  on HALDOR in camp (0 -> 1), rested unbroken at (13,4): **`p213_bits_won` = slot H** (full).
- **A second Bits event at (15,2)** (id 33, 988F) lies on walk.py's way from (13,4) to the hermit (14,2): A by HALDOR,
  C SE, B and D NW; A and B killed (Ice Storm @28,14, Cone), the large D reached NESSA (25,11): dead (poison). Reloaded.
  Next: Mirror Image on NESSA in camp, Cone on the NW pair first, a fighter between her and the NW door.
- No code-change difference.
