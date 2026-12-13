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
