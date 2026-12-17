# The Player's efficiency review: the evidence (Silver Blades baseline)

The Coach (Coach 1, 2026-12-12), for `docs/player-efficiency-method.md` (the guide's section 6 asks for these
numbers). Silver Blades was played by Players 130-162 (2026-12-05 to 2026-12-12): 35 run logs, `player_129` to
`player_163` (two runs relaunched: Player 135 ran as logs 134-135 after a login expiry, Player 156 as 156-157 after
the power cut).

## 0. How it was measured

- **Sources (read only):** the run logs `~/gbr/lead/logs/player_*.log` (stream-json: each message's time and tokens,
  each Bash call's start and end), the Player's drive logs with a timestamp per try (`p162/s98.log`, `gw98.log`,
  `hy99.log`, `drl99.log`, `vault.log`), the rest retries (`reload.txt`), `run/player.history` (starts and exits),
  and the README entries (Players 130-162) for plans, results and causes.
- **The tools:** `~/gbr/player_lab/shared/runscan.py` (runs, Bash calls, a usage window, a drive log as ledger rows)
  and the baseline ledger `~/gbr/player_lab/shared/sb_baseline_ledger.csv` (the Sanctum's 67 tries, one line each, with
  plan ids and causes from the README).
- **Usage as a share of the weekly window:** each message's tokens weighted by their relative list price (input 1,
  cache write 2, cache read 0.1, output 5) and converted at the rate measured over the week 2026-12-05 09:00 -
  2026-12-12 09:00Z (all lanes' logs, 666 M weighted tokens; the window went 0 -> 79%): **0.119% of the week per
  million weighted tokens**. That rate folds in the Lead's and the cloud chats' share, so lane figures are slightly
  high; comparisons between runs and fights are fair.
- **Real minutes** are wall-clock from the logs. A **try** is one fight from slot H; its minutes run from the drive
  log's previous line (walk, buffs, fight, judging, reload).

**The main fact behind everything below: minutes and usage come from different places.** A try runs in the
background (DOSBox, `ctl.py`): about 17 real minutes, but only ~0.005% of the week, since the Player waits. Usage goes
to reading, planning, writing and fixing scripts, and polling running jobs. So **fewer tries save hours; fewer new
scripts, fewer polls and less re-reading save usage.**

## 1. The run as a whole

| | Silver Blades |
|---|---|
| Player runs | 33 chats (35 logs), Players 130-162 |
| Real time in runs | **8,711 min (145 h)** |
| Usage | **17.4% of a week** (0.50% a chat; heaviest: Players 130-134, the new game's lab and reading, 5.0%) |
| Set fights stopped for the Lead | 16 stops (practice room, Inner Sanctum x2, door guards, meeting room, worms, summoning room, BC fight 20 x2, fight 21, castle guards, Sargatha's ambush, the Golden Warrior x3, the Dreadlord) |

Per run (`runscan.py runs 129 163`; minutes from the result line; "Bash wall" adds up calls, so background loops
can exceed the run's length):

| log | Player | start | min | week % | Bash calls | | log | Player | start | min | week % | Bash calls |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 129 | 130 | 12-05 08:57 | 54 | 0.89 | 308 | | 147 | 147 | 12-09 15:42 | 223 | 0.31 | 175 |
| 130 | 131 | 12-05 10:17 | 79 | 0.58 | 258 | | 148 | 148 | 12-09 19:09 | 512 | 0.29 | 166 |
| 131 | 132 | 12-05 11:36 | 131 | 1.17 | 405 | | 149 | 149 | 12-10 04:05 | 311 | 0.45 | 227 |
| 132 | 133 | 12-05 13:44 | 289 | 1.32 | 559 | | 150 | 150 | 12-10 08:57 | 218 | 0.39 | 179 |
| 133 | 134 | 12-06 04:05 | 516 | 1.03 | 390 | | 151 | 151 | 12-10 12:32 | 609 | 0.51 | 245 |
| 134 | 135 | 12-06 12:12 | 159 | 0.31 | 165 | | 152 | 152 | 12-10 22:05 | 517 | 0.44 | 217 |
| 135 | 135 | 12-06 15:08 | 128 | 0.11 | 95 | | 153 | 153 | 12-11 06:04 | 444 | 0.50 | 233 |
| 136 | 136 | 12-07 04:05 | 71 | 0.10 | 73 | | 154 | 154 | 12-11 13:15 | 36 | 0.24 | 127 |
| 137 | 137 | 12-07 05:10 | 212 | 0.93 | 320 | | 155 | 155 | 12-11 16:21 | 86 | 0.15 | 99 |
| 138 | 138 | 12-07 08:30 | 386 | 1.07 | 421 | | 156 | 156 | 12-11 17:42 | 23 | 0.10 | 59 |
| 139 | 139 | 12-07 14:44 | 272 | 0.64 | 264 | | 157 | 156 | 12-11 18:17 | 308 | 0.55 | 242 |
| 140 | 140 | 12-07 18:57 | 277 | 0.65 | 273 | | 158 | 157 | 12-11 23:16 | 226 | 0.07 | 69 |
| 141 | 141 | 12-08 04:03 | 545 | 1.06 | 391 | | 159 | 158 | 12-12 02:48 | 198 | 0.05 | 54 |
| 142 | 142 | 12-08 12:46 | 280 | 0.73 | 328 | | 160 | 159 | 12-12 07:14 | 231 | 0.53 | 236 |
| 143 | 143 | 12-08 17:10 | 307 | 0.46 | 257 | | 161 | 160 | 12-12 11:04 | 165 | 0.19 | 108 |
| 144 | 144 | 12-09 04:03 | 275 | 0.58 | 250 | | 162 | 161 | 12-12 13:44 | 141 | 0.20 | 119 |
| 145 | 145 | 12-09 08:25 | 155 | 0.19 | 126 | | 163 | 162 | 12-12 15:57 | 29 | 0.09 | 74 |
| 146 | 146 | 12-09 10:57 | 298 | 0.48 | 263 | | | | | | | |

Players 157-158 (the Lead's "ten more tries" twice) ran 424 minutes for 0.12%: almost all of it background tries.

## 2. The fight ledger: the set fights

### 2a. The Sanctum (ECL3 98-99): every try timed (`sb_baseline_ledger.csv`)

The span runs from the last fight's win (or the run's start) to this fight's kept win; it holds the reading, the plan,
the rests, the edits and the tries; gaps of over 30 minutes without a message (waits between runs) are taken out
(`kpi.py --base` prints these from the ledger and the logs).

| Fight | Tries (fights) | Not a fight | Plans | First clean win | Kept | Span (real min) | Usage (week %) |
|---|---|---|---|---|---|---|---|
| Sargatha's ambush (98 (2,10)), P155-156 | **14** | 3 (a walk, the power cut, two loops on one DOSBox) | 7 (plancg, 98s, 98s+PfE, 98d, 98e, 98f, 98h) | 9th fight (d5), **misread** | 14th (d10) | 298 | 0.60 |
| The Golden Warrior (98 (7,1)), P156-159 | **31** (g1-g32 and the g6 replay) | 2 (walks) | 4 (98gw; +PfE+Dispel; gwB with buffs at the door; +Mass Invisibility) | 6th (g6), **misread** | 31st (g32) | 632 | 0.56 |
| The hydras (99 (5,1)), P159 | 2 | 0 | 1 | 1st (h1), **lost to FIX's rest** | 2nd | 98 | 0.23 |
| The Dreadlord (99 (2,4)), P160-161 | **11** (10 fair) | 0 | 5 (the plan and changes 1-4, two tries each) | 11th | 11th | 227 | 0.31 |
| The Vault (99 (1,2)), P161 | 3 | 0 | 2 | 3rd | 3rd | 72 | 0.11 |

Per try: **median 17 real minutes** (11-33), median **0.004%** of the week. The Golden Warrior under one plan
(g6-g27, the Lead's ten twice): 22 fights, 393 minutes, 0.11%: 7 won, 1 clean (misread).

### 2b. The earlier set fights (from the README; tries counted there, not timed per try)

| Fight | Player | Tries | Outcome |
|---|---|---|---|
| The practice room (BC HQ (7,9)) | 134 | 31 | stuck, to the Lead |
| The Inner Sanctum (BC HQ) | 135-136 | 5 + 5 lost | to the Lead; stretch 4 first |
| Dungeon level 1's door guards | 141-142 | 9 lost, then 4 (a win with a death, reloaded) | won in 142 |
| The Drider Base's meeting room / summoning room | 141-143 | 3 lost / 2 lost, then won | won in 142-143 |
| The Gold Key's four purple worms | 142-143 | 5 wins each with a death, then 4 | won (try 4, 143) |
| The kidnappers' BC fight 20 | 144-146 | 5 (NESSA had **no attack spell memorized**) + 9 + 8 | won (try 8, VALA dead, raised: the Lead's (a)); try 3's clean win **lost by the closer script** |
| Fight 21 (the mastodons, giants) | 146-147 | 5 + 11 | won at 16 |
| The castle guards (id 33) | 150-151 | 7 lost + 3 | won (try 10 overall) |
| Sargatha at the castle entrance (96) | 153 | 5 lost + 1 | won (Hold Monsters on the giants first) |

### 2c. Rests

- **One rest** (`rr2.sh`: refill, rest, check): **8-9.5 real minutes** unbroken (13 unbroken calls timed in Players
  153-162), ~0.01% of the week.
- **Broken rests** (a wandering band: reload H, refill again, rest again): **95 retries** in `reload.txt` across Players
  148-162 (41 second tries, 24 third, 13 fourth, 9 fifth, 8 sixth); Players 152-153 in ECL3 82 and 96 "fail most of
  the time, about 30 minutes each". At ~9 minutes a retry, **about 14 hours**, mostly in the background.
- **A refill by hand** when `refill.py`'s lists lagged (finding A): Player 159, 09:26-10:27, **61 min, 0.08%**
  (19 empty slots, `memo.py` one call per member, `fillmemo.sh` written, three rest tries for MORE GUARDS); Player
  160's spells by save edit and two rests, **35 min, 0.04%** (with two `rr2.sh` loops at once, killed).
- About **112 rest launches** in the run.

### 2d. Stops and waits

- **Waiting for an answer** was short: the Lead answers at the next launch (1-2 minutes between runs), except
  **84 minutes** after Player 158 (the Golden Warrior to Jeremy; the Lead's 07:27 find came in that gap). Overnight
  gaps (5-11 h) are the usage allowance, not waits. The cost of K is what the answers asked for: "ten more tries"
  twice (Players 157-158, 20 tries, 424 minutes) on a plan whose losses had a cause nobody had found yet (C).
- **Set-up per chat** (start to the first game call): **median 0.5 min, 0.013%**; 0.62% for the whole run. Small: the
  cost of J is in the drift between copies (g20 repeated g10's walk fault one chat later), not the copy itself.

## 3. The six KPIs: the Silver Blades baseline

Per fight and per rest (never totals): Pools is compared row by row.

| # | KPI | Silver Blades baseline |
|---|---|---|
| 1 | Tries per set fight won | Sanctum: **14, 31, 2, 10 (11 with the void d10), 3** (median 10); earlier: 31+, 10+, 13, 22, 16, 10, 6. Fights to the first clean win: 9, 6, 1, 10, 3 |
| 2 | Usage per set fight won (the span) | **0.60, 0.56, 0.23, 0.31, 0.11%** of the week (median 0.31%) |
| 3 | Real minutes per rest / per fight won | rest: **8-9.5 min** unbroken, ~95 broken retries (~14 h); refill by hand 35-61 min; fight won: **298, 632, 98, 227, 72 min** (median 227) |
| 4 | Misses at the door | **45 tries with every buff expired** (Sargatha's ambush all 17, the Golden Warrior g1-g27 and the g6 replay); **19 empty slots** after one rest (Player 159); **5 fights with no attack spell memorized** (Player 144); TOMAS's Silence and NESSA's second Globe never refilled by the lists |
| 5 | Tries wasted by tooling | **11**: misreads 4 (Sargatha d5, g6, g31 under the later stone rule, BC fight 20's try 3 by the closer), walks 3 (d2, g10, g20), other 4 (the BLAST DELAY prompt, two loops on one DOSBox, `ctl.py` hung on an aim cursor, two rest loops at once); plus 1 win lost by process (h1, FIX before saving) |
| 6 | Quality held | held: no death kept (every one reloaded; VALA raised once under the Lead's (a), Player 146; a stoned member cured by the 09:09 rule), no CON loss kept, no rule broken found in the README |

## 4. What each finding cost (A-K, and two the logs add)

Minutes are real time; usage is the share of the week. Several findings overlap (the Golden Warrior's tries were
unbuffed **and** repeated): the totals don't add up.

| Finding | Where | Real minutes | Usage | How often |
|---|---|---|---|---|
| **C. Buffs expired before round 1** | Sargatha's ambush (all 17 runs), the Golden Warrior g1-g27 | **~780** (298 + 486) | **~0.81%** (the two spans; an upper bound: not every loss was the buffs, but 4 of 5 won once fixed) | 45 tries |
| **M. Broken rests** (new) | Players 148-162, worst in ECL3 82 and 96 | **~850** (95 retries x ~9) | ~0.1% (polls) | 95 retries |
| **D. The same plan again** | the Golden Warrior g6-g27; Sargatha d8-d10 | 393 (GW) + 57 | 0.11% + 0.02% | 22 + 3 tries |
| **A, B. Empty slots; a queue wiped** | P144 (no attack spell: 5 losses), P154-155 list edits, P159 (19 slots), P160 | **~185** (60 + ~20 + 61 + 35 + ~9 for P155's edit) | **~0.27%** (0.14 + 0.08 + 0.04 + ~0.01) | 4 rests or doors |
| **E. A win thrown away by a misread** | Sargatha d5 (5 more tries), g6, g31, BC fight 20 try 3 | **~150** (97 + 19 + ~35, the last estimated) | ~0.16% | 4 wins |
| **L. Polling a running job** (new) | every run: `sleep N; cat log` turns | (none: the job runs anyway) | **1.41%** (680 polls; 8% of the run's usage) | ~20 a chat |
| **I. A plan written from scratch per fight** | reading to the first try: the Dreadlord 66 min, the Vault 25, the Golden Warrior 20 | ~110 for three fights | **0.15 + 0.08%** for two | each set fight |
| **K. Waiting on an answer** | Player 158 -> 159 | 84 (plus D's 424 of tries the answers asked for) | (in D) | 1 long wait; 16 stops |
| **F. Tries lost to the walk** | d2, g10, g20 | 32 | ~0.01% | 3 |
| **G. Friendly fire from a wrong safety number** | Sargatha d2, d3 | 24 (+ d6, fire at FBSAFE 3, never a safe centre: 12) | ~0.01% | 2-3 |
| **H. Gear missed** | P156 (DURGIN's Girdle and Plate), P159 (the Warrior's pile: `give2.py` took a wrong row) | ~30 each (save edits; the Scimitar unreadied till P154) | ~0.05% each | 3 |
| **J. Set-up per chat** | every chat | 0.5 a chat (17 in all) | 0.013% a chat (0.62% in all) | 35 |

**Read as a ranking (for the guide):**
- **By minutes:** C (the door step: buffs) and M (broken rests) first, then D (the stuck rule, decided), then A/B, E.
- **By usage:** L (polling) is the largest single item and the only one with no game cost to fix; then C, A/B, I
  (new scripts per fight), E. The tries themselves are nearly free in usage.
- **Two findings the method file doesn't have:** **L**, polling: a job waited on in one call (the `until` loop with a
  timeout, up to 10 minutes) costs one turn; a `sleep 100; cat` per minute and a half costs one turn each, each
  re-reading the whole context. **M**, broken rests: the rest square and length are the Player's choice; the ECL shows
  where the area's wandering checks run (Player 152 found ECL3 82's rests fail most of the time).

### 4a. The guide's ranking, and what is built (Coach 2, 2026-12-12)

The guide ranked the fixes from this section (`docs/player-efficiency-method.md` section 7): (1) the door check, (2)
the one-call wait, (3) rests where rests hold, (4) the loadout file and a full rest, (5-6) one status function, walker
and ledger, (7-8) plans from the primers and the gear check (Player method, no build), (9) one lab (folded into the
shared tools). Jeremy approved building the Coach's 1-3 (the Lead, 16:52), which cover the guide's 1, 2, 4, 5 and
the half of 3 that needs no area reading. Built and tested in `~/gbr/player_lab/shared/` (README there), in a lab copy
(`player_lab/coach2/`, its own DOSBox on :95, the Player's saves p161f, p162b, p162e copied in), never in the Player's
slots:

| Fix | Tool | Tested (Silver Blades, the lab) |
|---|---|---|
| L: one call per job | `wait.py` | a walk in the background waited on in one call: back in 16 s at its result line; a timeout returns 1 |
| E, F, J: one status, one walker, one copy | `opx.py`, `walk.py` | New Verdigris 10,9 -> 6,6: 7 steps, one town text answered, 7 minutes by the screen's clock; ECL3 99 1,2 -> stopped at the hydra lock's YES/NO after the door's text (exit 11), as it should |
| A, B, M: the loadout, a rest that fills and keeps the queue | `camp.py`, `rest.py` | after the Vault (p161f): TOMAS with BLESS waiting and CURE LIGHT WOUNDS spent, ALWYN's HEAL spent: both chosen, the queue kept, REST at the game's own 7:30, every loadout slot ready: **37 s real** (the baseline's unbroken rest: 8-9.5 min); `--full` (FIX, then fill, then REST 11:15): one call; two breaks logged on a square -> exit 4, move |
| C, G, A: the door check | `door.py` | flagged Bless (6 min) against an 8-step walk, FBSAFE 1 with Fireball and Ice Storm, the spent slots; after the full rest, only what was true: **TOMAS's free 2nd-level slot that the Player's list never filled** (finding A's "TOMAS's Silence never refilled") and the buffs not yet cast |

**Two things the tests showed.** (1) **The rest's real cost was the tooling, not the game:** the game rests 7-11 hours
in seconds; the baseline's 8-9.5 minutes were mostly the old refill reading every CAST page and a fixed 200 s wait, and
`rr.sh` added a whole day to every rest (R D A R), four times the exposure to wanderers the slots needed: likely part of
M's 95 broken rests. `rest.py` rests the game's own REST TIME (the time the chosen spells need). (2) **Bless lasts 6
minutes in Silver Blades** (Prayer 15, Haste 18, the Globes 15, Protection from Evil 45, Resist Fire / Cold 150): the
effect durations read from memory, so the door check counts each buff's minutes against the walk instead of guessing.

**Rank 3's other half, the quiet square:** `restmap.py` evaluates each area's on-rest script square by square (the
rule, *code*, read twice in the Pools rebuild, the rest loop and the camp menu: every <period> 5-minute steps a d100
against <chance>; Pools' script sets them in [002B] and [002C] from the square's map byte). Pools' ECL1: Phlan (16)
refuses REST on 171 squares, breaks within minutes on 79 and is quiet on 6 (12-13,11-13); blocks 21, 26, 32, 64 have
quiet squares; 30 blocks depend on a quest variable (named, not guessed). The square byte's reading is from the
scripts' own use: **to confirm in DOSBox at the Pools run's first rest** before anything is decided on it.

## 5. Open (to measure in the Pools run)

- Per-try usage for the planning between tries (the ledger will carry the plan change's time).
- The broken-rest count per area, with the rest square and hours, to test M's fix.
- How many polls a fight costs once the shared walker waits in one call (`wait.py`).
- Real minutes per rest with `rest.py` (lab: 37 s after the Vault) and the broken rests per area at the game's own REST TIME.

## 6. The usage split (Coach 22, 2026-12-17 18:4x; the Lead's 07:14 note, Jeremy's ask)

Measured with `player_lab/coach3/shared_next/usesplit.py` (lanes 24 and 48; README 'Coach 22'). Weekly points are
the 7d window's 1 % steps (every lane log's rate_limit_event), each shared by token weight among the lanes' turns
since the step before; the Lead's own and the cloud chats' turns aren't in the logs, so the lanes carry them.
Token weights fitted to 108 Opus 5.5 result lines (median error 0.8 %).

**The Lead's first cut, checked (24 h to 18:44):** Player **51 %** (Lead: 53), Combat **25 %** (19), main **15 %**
(17), Coach **10 %** (11); the Player **0.44 weekly points an hour** (the same; 0.51 over 48 h). Gateway: **93.1 % in
13.7 weekly points over the last 8 days = 6.8 % a weekly point** (3.3 %/h; `progress.py gateway --usage`).
**The hand steps (g.py, kx.py, k8.py, k.py, turn.sh, Treasures' rows.py) are 25 % of the Player's usage (29 % of its
turns), not 64 %:** a key turn is cheap (little output); fights and reading carry larger turns.

| lane (48 h: 35.2 points) | kind | share of lane | weekly pts | up (Fable 5.2, ~2x a token) | down (local model, RTX 3060 12 GB) |
|---|---|---|---|---|---|
| Player 60 %, 42 h, 0.51 pts/h | menus/keys | 39 % | 8.4 | no | **hand keys 25 % (5.3 pts)**: runs of 4+ keys ~half; a scripted macro first (no model), then Haiku (below); a 7-8B local model can follow menus but misreads refusals (the READY blockers): risk medium |
| | fights | 15 % | 3.3 | no (fight.py decides) | no: the plan is the decision |
| | reading (logs, waits, code) | 19 % | 4.0 | no | waits and log tails: a local digest of a long log (fight.log, walk.log) to 5 lines: ~1 pt; risk low (the Player re-reads on doubt) |
| | wrap-up | 13 % | 2.8 | no | the chat-log and board drafts: risk high (facts and frames); keep |
| | walking | 8 % | 1.6 | no | no (walk.py) |
| Combat 20 %, 29 h, 0.23 pts/h | reading (code, rebuild, films) | 52 % | 3.5 | **yes, trial**: the difference hunts (a root cause in the rebuild): worth it only if Fable needs half the turns; risk: 2x usage if not | grep/sed digests: low gain |
| | checks, labs | 18 % | 1.2 | no | check output digests (diffcheck, regress): ~0.3 pt, risk low |
| | wrap-up | 14 % | 0.9 | no | no |
| main 13 %, 30 h, 0.16 pts/h | reading | 49 % | 2.4 | trial with Combat's (desk root causes) | no |
| | wrap-up | 23 % | 1.1 | no | no |
| Coach 7 %, 5.5 h | all | | 2.4 | no | no |

**The Haiku pilot (coach3, Gateway, READY; `coach3/c22/hk.py`):** two tasks, both done right and checked on screen
(A: ready Sir Cumference's long bow, which needs his shield and +2 sword un-readied first; B: restore them, then read
Hal Berd's YES rows, picking him with a key it was not told). Haiku 5.5: 27 turns, 41 s and 47 s, reports exact; it
stopped at the step cap as told (cap 25 < the task's 38 keys; given 15 more, it finished). Opus doing A by hand: 11
turns, ~50 s. **Usage at the Player's context (~150k):** Opus by hand ~0.35 units a task (11 turns at ~0.03); delegated:
two Opus turns (the goal, the one-line reply) ~0.08 + Haiku's ~0.04 (its turns at 5-25k context, priced at 1/5 of Opus:
the ratio this run's result line will check) = **~0.12, a third.** A one- or two-key step costs more delegated than done.
**Worth it for runs of 4+ keys: ~11 % of the Player's usage, ~7 % saved (~0.6 weekly points a day).** Before the
Player uses it: a whitelist per task kind, the cap set from the task, and the Player checks the end screen itself.
