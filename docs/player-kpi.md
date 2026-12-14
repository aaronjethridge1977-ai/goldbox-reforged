# The Player's KPI reports

The Coach appends one report after each Player run, newest first: what moved, what didn't, and at most two changes to
try. Measured by `~/gbr/player_lab/shared/kpi.py` from the run's fight ledger and the run logs, against the Silver
Blades baseline (`docs/player-efficiency-evidence.md`), **per fight and per rest, never by totals**. Usage is the share
of the weekly window.

## The baseline (Silver Blades, Players 130-162; Coach 1, 2026-12-12)

| KPI | Per fight won (median of the Sanctum's five) | Target |
|---|---|---|
| 1 Fights to the kept win | 10 (14, 31, 2, 10, 3) | down |
| 2 Usage per fight won (span) | 0.31% (0.60, 0.56, 0.23, 0.31, 0.11) | down |
| 3 Real minutes per fight won (span) / per unbroken rest | 227 (298, 632, 98, 227, 72) / 8-9.5 | down |
| 4 Misses at the door | 45 tries unbuffed; 19 empty slots at one rest; 5 fights without an attack spell | 0 |
| 5 Tries wasted by tooling | 10 in the Sanctum (11 in the run) | 0 |
| 6 Quality held | held (no death or CON loss kept) | must not slip |

## The training gate and the gauge's first firings (Coach 9, 2026-12-14)

**The training gate** (the Lead's 17:15, Jeremy's top item; staged in `player_lab/coach3/shared_next`, README "Coach 9"):
`lvwait.py` (also `train.py --check`) prints each member's levels waiting from the game's own XP tables (read from the
lab's unpacked GAME.EXE at run time); `digest.py` prints it first (save H); `fight.py` prints `UNTRAINED: N levels
waiting (...)` or `TRAINED: no level waiting` at every call. Cost: 35 ms alone, 0.3 ms a fight.py call, ~5 ms in the
digest; about 60 tokens a fight.py call. Slot H (the Kalistes save, 17:20): **14 levels waiting over six members**
(TOMAS and ALWYN +3), and the hall gives one level a member a visit and cuts the XP to one below the next level
(*code*, the Pools rebuild's TrainingMenu; Player 183 read the same): **1,204,618 XP** thrown away if they train now.

**The gauge** (Coach 7; installed for Player 178 = log 179). Turns and the share of a run's cost units after the
context passes 150k:

| log | turns | after 150k | share | gauge fired | turns from the firing to the end |
|---|---|---|---|---|---|
| 174-178 | 174-252 | 60-170 | 40-78% | (not installed) | |
| 179 | 208 | 52 | 34% | turn 188 (171k), 32 turns late | 20 |
| 180 | 205 | 72 | 45% | turn 184 (188k), 51 turns late | 21 |
| 181-182 | 126, 46 | 0 | 0% | (under 150k) | |
| 183 | 87 | 16 | 23% | no (the investigation ended first) | |

Once seen, the Player wrapped in 20-21 turns (the aim ~15). It is seen late because the Player's calls in between were
its own copies (`fightx.py`, `k.py`, `buff.sh`: no gauge) or shared tools piped through `| grep`, `| sed -n`, `| tail`,
`>/dev/null`, which drop the one line. **Fix staged: `gauge.py --hook`** for a PostToolUse hook in the lane settings
(the Lead's file): it reads the session transcript and adds the line as context after every tool call past 150k,
whatever the command printed (32 ms a call; only when LEAD_LANE is player). Expected: the firing at ~150k instead of
171-188k, ~30-50 fewer turns past the line a long run (~10-25% of its units).

## The scripted wrap-up and the start-up digest, measured on Players 174-178 (Coach 8, 2026-12-14)

Staged in `player_lab/coach3/shared_next` (README "Coach 8"; install.sh lists them); not yet used in a Player run.

| log (Player) | turns | units | wrap-type turns, units | start-up board/README reads |
|---|---|---|---|---|
| 175 (174) | 198 | 7.6 | 18, 0.91 (12%) | 23k chars |
| 176 (175) | 174 | 8.2 | 14, 0.82 (10%) | 21k |
| 177 (176) | 252 | 10.9 | 20, 1.09 (10%) | 38k |
| 178 (177) | 198 | 8.0 | 15, 0.73 (9%) | 24k |
| 179 (178, live) | - | - | - | 29k |

**`wrap.py`** (one file written, one call: the Now line, Requests, replies, archive, README, Inbox, check_board,
commit of its own files only, lab tar, opening post to `Claude outputs/`, chat-log, push with a rebase retry, WIP;
`--wip` for an item's push): the wrap-type turns go from 14-20 to ~6 (the file, the call, a check; ~2 a WIP item).
At their measured cost (0.049-0.059 units a turn) that is **0.44-0.76 units a run, 5.5-8% (mean ~0.57, ~6.6%)**.
The wrap call itself: 1-2 s on the lab's bare clones. Player 177's wrap also wrote its opening post to the wrong
folder (the keeper waited 30 min): wrap.py writes it to `Claude outputs/` always. **check_godot** takes ~3.5 min
(timed 12:34-12:38) and the Player's pushes are docs only: wrap.py skips it unless the push touches Godot files
(asked of the Lead, Requests): ~3.5 min of wall and 2-3 polling turns a run.
**`digest.py`** (the Now line, requests to the player since its last run in full and older ones as heads, its own
open requests head and end, the last README section): ~8.5k chars against 21-38k read in turns 1-8 by the
opening board grep and README reads; ~3-7k tokens less carried by every later turn (~0.7-1.5M cache-read tokens a
run, ~2-4% of the reads).
**Also staged (tool notes):** save.py leaves camp after the save (x): 3.4-4.3 s against 4.8-5.6 s for save.py plus
the Player's `k.py Escape n`, one call fewer and no Escape at the camp menu; storage.py keeps drow types 60, 62, 63
and takes `--unreadied` (u); fight.py keeps a delayed spell's target across calls and stops (exit 26) at an
unplanned aim of a spell of ours (z2: log 178's 11:32:46, NESSA's Haste, cast at HALDOR a call earlier, was aimed
at a foe); a shared castat.py (s, z1).

## Players 167-177: usage per run and stretch, the start-up and wrap-up, route.py (Coach 7, 2026-12-14)

`usage.py 168-178 --activity` and Coach 7's lab scripts `player_lab/coach5/phases.py` and `admin.py` (read only).
Log N is Player N-1; log 178 (Player 177) was live, not counted.

| stretch | logs (Players) | turns | units | units / 100 turns | wall h |
|---|---|---|---|---|---|
| 9, Zhentil Keep | 172 (171) | 335 | 18.5 | 5.5 | 1.2 |
| 10, the Descent, 68, 69 to HANDS | 173-175 (172-174) | 927 | 50.6 | 5.5 | 4.5 |
| 11 so far: Limbo, 69, 83, Cynthia, 81 | 176-177 (175-176) | 426 | 19.1 | 4.5 | 1.9 |

**Cost a turn** fell 20%: 5.7 units / 100 turns over logs 168-173, 4.6 over 174-177 (mean context 200k to 125k; the
Lead's read confirmed). Per Cluebook page: still no `page:N` rows in the ledgers (asked again).

**Where the runs overrun: after 150k, not in the wrap-up.** A run can't see its own context. Logs 174-177 crossed
150k at turns 79, 138, 103 and 171 and went on **60-170 more turns, 40-78% of each run's cost**; about half of those
turns were still game calls (finishing "to the next clean point"). The wrap-up itself is small: after the last game
call 2-4 turns; wrap-type turns anywhere in a run (board, README, Inbox lines, git, chat-log, opening post, archive)
**10-29 turns, 0.7-1.5 units, 4-12% of a run**. Start-up: 5-9 turns before the first game call, **0.21-0.34 units
(2-4%)**; the opening context is ~26k fixed (harness and post) plus 10-20k of reading (the first board grep ~4.3k
tokens, notes files 4-6k), carried by every later turn. **A strict wrap at 150k** (the same turns re-run in a fresh
run from ~65k, start-up and wrap 0.8 units added) would have saved ~5.3 of 39.8 units over logs 174-177 (**~13%**;
-1% to 25% a run). **Built: the context gauge** (`gauge.py`, staged: k.py, walk.py, fight.py and route.py print
`CONTEXT 152k (the wrap line 150k): finish this fight, save in a safe place, wrap up` past the line, in a Player
run only; 1-3 ms a call). **Proposed (not built): a scripted wrap-up** (one script: the Now line replaced, the README
paragraph and Inbox lines from files, check_board, commit, push, WIP; ~10-29 wrap turns to ~6: ~0.5 units, ~5% a
run) and a **start-up digest** (one call printing the Player's Now line, its requests and the last README paragraph
instead of the board grep: ~3k tokens a turn less, ~2% of the reads).

**route.py in a Player run (stretch runner step 2):** Player 175 (log 176) ran 7 routes (13 calls with reading and
retries) and 1 walk.py call: **walking fell to 10% of turns and 9% of cost** against 19% / 19% over logs 168-175 (~16
turns, ~0.7 units, ~9% of that run). Players 176 and 177 (logs 177-178): no route, 41 and 22 walk.py calls (81, the
Testing Grounds, new ground mapped as it was walked; walk share 35% / 25%). Route.py pays on known ground only.
Note (w) (a walk's menu stop before its KEYS answer) fixed and staged. **Step 3 (a random-fight policy): not now.**
Random fights were 7% of turns and cost over logs 168-178 (0-25% a run); a policy saving half of them is ~3%, below
the gauge (~13%) and the scripted wrap-up (~5%). Revisit if random fights pass 15% over three runs. The local-model
candidates (item 4): not measured, so not taken up.

## Players 167-172 (logs 168-173; Pools: the Fire Giant Cave, the Aerie, Thorne, Zhentil Keep, the Descent; Coach 6, 2026-12-14)

Ledgers `player_lab/p167..p172/*.csv`; `kpi.py`, `hours.py 168-173`, and new `usage.py` (the Lead's 08:06 and 08:14
notes: a run's model turns, context and cost units from its log; never read as money). Player 167 (log 168) ran on
the old input layer; Players 168-172 on Coach 5's (installed before Player 169's log).

| run (log) | fights (clean / lost) | restarts | min a try: median (max) | wall min (model) | s per game action: median (90th) | turns | context median / peak | units |
|---|---|---|---|---|---|---|---|---|
| 167 (168) | 17 (17 / 0) | 2 | 4.5 (25) | 363 (28) | 13.9 (178) | 427 | 207k / 367k | 24.8 |
| 168 (169) | 11 (11 / 0) | 5 | 2 (6) | 88 (28) | 2.8 (35) | 377 | 200k / 365k | 21.5 |
| 169 (170) | 15 (12 / 3) | 4 | 4 (8) | 114 (23) | 8.1 (51) | 312 | 192k / 324k | 17.3 |
| 170 (171) | 9 (9 / 0) | 3 | 4 (14) | 85 (20) | 5.8 (47) | 285 | 178k / 289k | 14.7 |
| 171 (172) | 11 (11 / 0) | 2 | 4 (10) | 70 (23) | 2.7 (22) | 335 | 202k / 322k | 18.5 |
| 172 (173) | 8 (4 / 4) | 0 | - (no minutes logged) | 162 (28) | 3.6 (32) | 480 | 200k / 366k | 29.9 |

**KPI 1-6:** every fight won at the first or second try (KPI 1: 1); KPI 4 and 5: 0; **KPI 6 held** (no death kept;
p172's 'won_unconscious' was GARRET bandaged). **The trash-fight target (under 5 min a try) is met at the median** (2-4.5
min) but not at the tail: 18 of 62 timed tries over 5 min, the set pieces 10-25. **The action target (under 3 s) is met
at the median in logs 169, 172 and 173** (2.7-3.6 s), not in 170-171 (5.8-8.1): their slow calls are full rests (the
game plays 570-1,200 rested minutes on its own clock: 2-5 min a rest, not the tool) and hand-written estimates.
**KPI 7, run-hours per stretch:** the Fire Giant Cave 1.5 h, the Aerie 2.0, Thorne 1.5, Zhentil Keep 1.2, the Descent
(stretch 10, not finished) 2.7: each stretch 1.2-2.7 h against Player 166's 8.7 h for the breach stretch. The Player
used the shared fight.py, walk.py, rest.py, loadout.py, save.py in every run and k.py for screens (131-164 calls a
run); Player 169 wrote drive.py/blast.py/mv.py over fight.py (now in fight.py: see below). The strategy tags: plans
name S1/S2/S5 in the ledgers' plan column; the tally waits for Jeremy's set.

**Usage (the Lead's 08:06 note), measured:** every turn re-reads the whole context; the context grows ~700-800 tokens a
turn from ~48k at the start, so **half of a run's cost is spent at 200k+** (logs 168-173: 35-51% in 200-300k, 0-34% at
300k+). Tool output is 23-40% of the cache reads, and the big part of it is reading code and data (grep/sed/Read:
570-4,200 tokens a call), not the game tools (fight.py ~200, walk.py ~80, k.py ~90 tokens a call): **quieter game tools
save little; fewer turns save most.** The turns that call k.py alone carry **33-38% of a run's cost** (131-164 screen
reads at ~0.06 units each); fight calls 17-18%, walks 15-16%. **Wrap-up size:** with growth g ~ 750 tokens a turn, an
opening B ~ 48k and a fresh start's cost W ~ 2M cache-read tokens, the cheapest wrap is at **C = B + sqrt(2Wg) ~ 100k**
(a turn there costs on average ~100k of context against ~175k running to 300k); the curve is flat, so **150k** keeps
~28% of the saving with half the handoffs. Recommended to the Lead: wrap a Player run at ~150k context.

**The stretch runner, step 1 (the Lead's 08:14 note), measured:** turns and cost by activity over logs 169-173 (a screen
read or wait counted to the activity of the call before it; a fight random when its ledger name says wander, patrol,
overland or ambush): **walking 19%, resting / loadout / saving 16%, random fights 7%: 42% of turns and of cost**; set
fights 28%, thinking, reading and admin 27%. At the ~40% line: step 2 (a walk-only route runner) is worth building.
**Built and staged: `route.py`** (a route file of walk legs, overland keys, planned keys, checks, rests and saves, run in
one call, stopping at the first step not as planned): in the lab 3 walk legs (20 squares), a save and a check in one
call, 22.7 s, against 5 calls and their screen reads by hand. Step 3 (a random-fight policy) waits for step 2's
measure in a Player run.

**Stopwatch after the install (item 2), and Coach 6's staged tools against it** (`stopwatch.py`, 5 reps each, the two
suites side by side on labs coach5 :93 and coach3 :95, Player 173 live; medians): the installed tools equal Coach 5's
'after' (boot 75.7 s here against 28.5: three DOSBoxes at once). Staged against installed: boot 75.9 / 75.7, camp cast
4.6 / 4.4, rest 2.5 / 2.6, save 2.2 / 2.2, a walking step 0.9 / 0.9, the breach's approach 6.8 / 8.9, a fight turn
11.2 (n 2) / 7.9 (n 3; the dice: the breach stops at the floor or the danger check after 1-2 turns). **The item job
read 10.0 / 8.8**: loadout.py's new fight check waited for the screen (0.3 s); made a bare input wait, then **12
alternating pairs on one lab: 4.29 / 4.28 s (median)**. No item slower; the staged tools may install.

## Player 166 (log 167; Pools: Vala's cave, the talismans, the Steading, the breach; Coach 5, 2026-12-13 17:10)

Ledger `player_lab/p166/p166.csv` (48 rows, 15 fights); run log 167 (07:50-15:54, **1.93% of the week**, 779
Bash calls: 0.0025% a call); hours by `hours.py 167` (Coach 5's binning: a call is its most expensive script's kind).

| KPI (per fight won) | baseline (SB) | Players 164 / 165 | Player 166 |
|---|---|---|---|
| 1 Fights to the kept win | 10 | 1 / 1 | 1 (14 fights won first try); the breach **not won** (4 tries, 6 restarts, 34 min of restarts) |
| 2 Usage per fight won (span) | 0.31% | 0.19% / 0.11% | 0.01% median; the cave ambush 0.18% (one fight = 9% of the run) |
| 3 Real minutes per fight won (span) | 227 | 34 / 41 | 11.5 median; the ambush 33 |
| 4 Misses at the door | 45 | 1 / 4 | 0 (kpi.py) |
| 5 Tries wasted by tooling | 10 | 0 / 0 | 0 |
| 6 Quality held | held | held | held (no death kept; GARRET unconscious, bandaged) |

**KPI 7, run-hours per stretch:** Players 163-166 on Pools: 0.7 + 1.7 + 4.1 + 8.7 h. Player 166's 8.7 h covered Vala's
cave, the four talismans, the Steading's training and the breach (not won); no `page:N` rows in the ledger, so no
hours per Cluebook page yet (proposed again: `ledger.py start LEDGER page:N` at each new page).

**Where the 484 min went** (hours.py 167; minutes (calls)): the model 49 (10%); fights 175 (246); walking 134 (67);
rest/camp 46 (44); screen/keys 44 (252); boot/save/reload 25 (35); the rest under 10. **Seconds per game action:
median 11, 90th percentile 90** (652 calls; the worst: drive.sh rounds and walks of 375-547 s). The Lead's two
questions: **ledger/kpi's 22 min** were fights (`ledger.py start ...; ./drive.sh` in one call was binned by its first
script); **'other' 38 min** were the Player's own fight drivers (drive.sh 48, cw.sh 17, holdall.sh 9 min) that hours.py
didn't know. Both fixed in hours.py.

**Why it was slow (found in the lab, not guessed):** Pools' input wait list (`waits_pools.json`) is empty, so every
`opx.settle()` on a Pools screen ran to its 20 s timeout: walk.py's one settle a step was 20-34 s of every step. On top,
k.py slept 0.4 s a key and 0.8 s after, the Player's scripts added `w1`-`w5` waits, and cw.sh polled k.py in loops.
Every Pools menu, list, text box, camp screen, aim and member's fight menu waits at **one polled site, OVR:3a78f**;
the fix (opx: send a key when the game waits, return when it waits again with the screen still) needs no persistent
driver (a process starts in 0.3 s).

### Stopwatch (the Lead's note 7: the suite, before and after the input-layer change)

`player_lab/coach5/stopwatch.py` on one fixed save (lab slot J: Player 166's H at the breach door; cast, rest and save
from slot G, his p166n at (1,13), where rests hold), each rep from a fresh boot, every tool as the Player calls it (a
new process a call); medians of 5 reps; the before and after suites ran side by side on the same PC (Player 168 live), the fight benches after. **From now on no
shared-tool change lands if this suite is slower.**

| action (one call as the Player makes it) | before: median (n) | after: median (n) | faster |
|---|---|---|---|
| walk, seconds a step (walk.py, three legs of 5, 9 and 4 squares) | 23.1 (15) | 0.8 (15) | x29 |
| save (save.py) | 8.5 (5) | 2.1 (5) | x4 |
| cast one spell in camp (campcast.py, NESSA's Minor Globe) | 13.8 (5) | 4.2 (5) | x3 |
| memorize + rest (rest.py on the loadout: the spell re-memorized) | 7.9 (5) | 2.5 (4) | x3 |
| boot a save to the walking screen | 70.3 (10) | 28.5 (15) | x2.5 |
| ready / put away one item (before: the Player's k.py calls, 4 calls; after: loadout.py, two steps checked in memory) | 12.5 (5) | 8.7 (5) | x1.4 |
| a member's fight turn, the foes' moves between included (fight.py; the breach) | 8.1 (4) | 7.0 (5) | x1.2 |
| the same, the tool's own time a turn (to its last key taken; new in fight.py's stop line) | - | 1.8 (3) | - |

A fight turn is mostly the game's own animation (19 foes moving between our members); the tool's share is now ~2 s a
turn. One key costs ~0.4 s (was 1.2 s in k.py plus the scripts' waits). The breach fight kills a member in round 1
too often for a clean fight bench (the floor and first-death stops): n is small there.

Train: not in the suite (train.py is new; run once in the lab at the Steading's barracks: 8 s for three members, GARRET trained a level, NESSA stopped at her spell choice). Targets: an action under 3 s (met by
cast, rest, save, a walking step, an item step), a trash fight under 5 min (see the case study).

### Case study: the cave ambush (log 167, 14:25-14:58; Jeremy: "the perfect example of what we have to tighten up")

5 Vaasan warriors adjacent and 3 drow wizards, surprise at (5,3); won clean in **33 min, 70 tool calls, 0.18% of the
week**. The time: **tools 29.8 min, the model 3.9 min** (2-8 s between calls). By tool: drive.sh 12 calls 8.9 min (44 s
each), cw.sh 13 casts 7.8 min (36 s each), holdall.sh 4 calls 7.0 min (105 s each), NEXT-cycling loops of k.py 6 calls
3.3 min, the rest k.py looks and fs.py reads. **Minutes lost to timers:** about 25 of the 29.8 (each cast's ~30 s of
fixed waits and timeouts against ~5 s of game; each holdall round's ~90 s). **Minutes lost to wasted actions:** about
4: Slay Living twice on warriors who saved (2 casts, ~1.5 min), a Cone of Cold into the drow (magic resistance: the
foe sheet says so, ~1 min), a stray `m Right` moving NESSA out of line (~1 min to undo), writing holdall.sh mid-fight
(1.7 min). **With the fixed tools and the defaults:** a cast or aimed spell ~5 s (seen: Fireball at a group 5 s), a
member's melee turn ~2 s, whole rounds in one fight.py call stopping only at decisions (about 8 calls for this fight
instead of 70), casters first and no spell into resistance (the foe sheet in the plan): **about 8 calls x (15 s tools +
15 s model) = 4-5 min**, the target.

**Changes staged (coach3/shared_next, installed before Player 169 by the keeper):** the input layer (opx.press/ready,
k.py shared), terrain.py (the battlefield, the fronts, sight, the danger check), loadout.py, train.py, fight.py (map,
danger stop, casters first, real paths, the area aim seen working), hours.py, campcast's TARGET (Player 166's 15:48).

## Players 164-165 (Pools: Hulburg, Thar, Taydome's Keep; Coach 3, 2026-12-13 08:10)

Ledgers `player_lab/p165/p164.csv`, `p165.csv`; run logs 165-166 (log N is Player N-1); hours by `hours.py` (new,
staged in `player_lab/coach3/shared_next/`): wall time split into the model's time between calls and each tool
call's time by kind.

| KPI (per fight won) | baseline (SB) | Player 164 | Player 165 |
|---|---|---|---|
| 1 Fights to the kept win | 10 | 1 (3 fights, 3 tries) | 1 (6 fights, 8 tries; 2 reloads in round 2) |
| 2 Usage per fight won | 0.31% | 0.19% (0.56% / 3) | 0.11% (0.66% / 6) |
| 3 Run minutes per fight won (rests and walks included) | 227 | 34 | 41 |
| 3 Minutes per rest call | 8-9.5 | 5.4 (false 300 s wait) | 5.4 (the same; 11 calls) |
| 4 Misses at the door | 45 | 1 | 4 (kpi.py's tags; drow magic resistance was a plan miss, not a door miss) |
| 5 Tries wasted by tooling | 10 | 0 | 0 |
| 6 Quality held | held | held | held (members at 0 bandaged, status 4 kept; no death, no CON loss) |

**KPI 7 (new, the Lead 08:04): run-hours per stretch.** Pools so far (`run/player.history`): Player 163 0.7 h
(Phlan, set-up), 164 1.7 h, 165 4.1 h: **6.5 h for the Cluebook's pages 13-19, about 0.93 h a page.** Per stretch
from now on: each stretch cheaper than the last until Jeremy's target (half a human's pace) comes. The ledger has no
page yet: proposed, a `ledger.py start LEDGER page:N` row at each new Cluebook page, so the hours split by page.

**Shared tools used:** `walk.py` (13 and 9 calls; 8 and 12 min), `wait.py` (4 and 3 polls in all: no `sleep; cat`
loops), `rest.py` through Player 163's wrapper at every rest (Pools' fixes, now in the staged tools), `door.py` not
in the Keep (0-1 call: the buffs were cast in camp by `campcast.py` instead). Rests: 3, none broken (restmap below).

**Where Player 165's 245 minutes went** (ranked; model = the time between a result and the next call):

| | min | calls | note |
|---|---|---|---|
| rests | 66 | 23 | **about 50 of it the false 'broken' wait** (11 calls at ~325 s; fixed: FIX 17 s, a rest 19-38 s in the lab) |
| fight drivers | 59 | ~60 | fight1.sh, ft.sh, drowloop.sh, fs.py, mm.sh, turn.py, aimto.py: about 7 min a try |
| screen round trips | 58 | 142 | `k.py` 121 calls, median 7 s, p90 41 s (one look or a few keys, then a decision) |
| saves and reloads | 23 | 13 | `save.sh`: camp + 3 `k.py` processes with fixed waits, 31-80 s each |
| model | 19 | | reading and writing between calls: 8% of the run |
| walks | 12 | 9 | |
| other | 8 | | ledger, checks, reading code |

**Restmap against the first rests** (*code*, `restmap.py --set`, new): Taydome's Keep (block 22) depends on [0123]:
0 = a check every 450 min at 10%, 1 = never (1 in save H, after Kimarr). The three rests (525-720 min) were one check
each: all held, consistent, not proof. The overland (block 17): [00A2] = 1 never; [00D8] = 0 NO REST; else a check
every 480 min at 15% (or every 720 at 10%, by [0008] against 14): Player 164's 585 min rest held. **A rest shorter
than the period makes no check** (to confirm in DOSBox).

**Two changes to try:** (1) install the staged rest fixes (between runs: `player_lab/coach3/install.sh`); worth about
50 min a run like 165's. (2) a fight driver that plays whole rounds in one call from a plan (the Player's own
fight1.sh / ft.sh / drowloop.sh / aimto.py / pick.py merged into one shared tool; stops only at a decision: a member
held or under its HP floor, a foe not in the plan): the fights' ~60 calls and the ~60 `k.py` looks inside fights
become a few. Next after it: one-process `save.py` (~8 s) and `campcast.py` into the shared tools.
