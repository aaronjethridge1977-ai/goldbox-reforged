# Player efficiency: usage points per area and per fight (measured 2026-12-19)

Measure only; nothing built. Unit: weekly points (1 point = 1 % of the weekly model-usage window), from
`player_lab/coach3/shared_next/usesplit.py` (turn weights fitted to result lines, fit 0.93-1.01; each rise in the logs'
`seven_day` reading shared among the turns of all lanes live then; 1 % steps, so a single run is +-0.1 pt).
Commands: `usesplit.py run 238..285 --lane player` (Gateway), `run 286..331 --lane player` (Treasures), `lanes 48`.
Logs: `~/gbr/lead/logs/player_N.log` (jsonl, one per run; usesplit globs `LOGS/*_*.log`); run numbers/times:
`~/gbr/lead/run/player.history`. Area table: `docs/progress/games.md`; Treasures events: `docs/progress/treasures.tsv`.

## 1. MEASURE

### Class mapping (usesplit class -> the requested split)
- planning = `sub-agent` (the parent's Agent-call turns) + the Strategist/plan lanes (own logs, `lanes 48`).
- hand keys = the "hand" flag: turns whose Bash is only g/kx/k8/k/turn/kk/st/rows/mem/menu_to. It sits inside
  menus/keys (mostly), fights and walking; "menus/keys" in full = hand keys + rest/camp/shop/train/save.
- fight.py calls = `fights` (first call is fight.py / floop; the model's reasoning turns around a fight are
  `thinking`/`reading`, not here, so "fights" is a floor of the real fight cost).
- reading/dumping = `reading` (Read, Grep, cat, logs, polls, ledger); wrap-up = `wrap-up` (board, git, wrap.py, chat-log).
- Not in any class: the planner sub-agent's OWN tokens. Whether the run log carries them is not shown (the fit of
  ~1.00 against the parent's result line suggests not). Strategist lane + `plan` lane = 6 % of all lanes' last 48 h.

### Totals (player lane)
| | Gateway #238-285 | Treasures #286-329 (so far) |
|---|---|---|
| runs / run-hours | 48 / 28.1 | 44 / 32.4 |
| weekly points | 13.6 | 16.2 |
| points per run-hour | 0.48 | 0.50 |
| share: menus/keys (of it hand keys) | 43 % (30 % hand) | 29 % (22 % hand) |
| reading / wrap-up / fights / walking | 16 / 12 / 16 / 8 % | 29 / 11 / 14 / 5 % |
| code-notes / labs / thinking / sub-agent | 1 / 2 / 2 / 0 % | 5 / 3 / 2 / 2 % |

Cost scales with turns, not hours or run count: linear fit over 44 Treasures runs, 0.0029 pts per model turn,
intercept ~0 (no fixed per-run start-up charge; a 0.4 h run costs 0.2-0.3, a 2 h run 0.75-1.1).
A typical Treasures run (195 turns, 0.37 pts, 0.7 h) after the changes (#313-329): reading 33, menus/keys 24
(hand 19), fights 15, wrap-up 9, code/notes 6, labs 3, sub-agent 3, walking 5, thinking 2 %.
Before them (#286-299): menus/keys 42 (hand 32), reading 22, wrap-up 13, fights 9, walking 6.

### Points per game area
Gateway (runs mapped as games.md; pts from usesplit; area hours from that table's run boundaries):
Setup 0.7 (1.2 h) | A Yartar 1.2 | B Nesme 1.6 | C Silverymoon 0.5 | D Everlund 0.8 | E Kraken complex 0.9 |
F Neverwinter 0.5 | G Port Llast 0.4 | H Luskan 0.8 | I Hosttower 0.35 | J-L Tuern..Purple Rocks 0.7 |
M Kraken HQ 0.25 | Neverwinter again 0.2 | N Secomber 0.25 | O Loudwater 0.4 | P Llorkh 0.2 | Q Arena 0.15 |
R Star Mounts 2.0 (HELP BIRD lost 9 times) | S Sundabar 0.25 | T Ascore 0.25 | Finale 1.0 | waiting runs + ending 0.2.
Median area ~0.5 pts; the two dear ones are R (loss loop) and B (3 runs).

Treasures (letters as in treasures.tsv; runs per its start/done rows; #286-312 predate the tsv, so grouped by run only):
| Runs | Area | Pts | Run-h |
|---|---|---|---|
| 286-299 | setup, Waterdeep/Loudwater/Leilon etc. (not mapped per area) | 3.95 | 8.4 |
| 300-312 | caverns, Smuggler's Dock, Longsaddle (not mapped per area) | 3.3 | 6.8 |
| 313-315 | M Tower of Twilight + Longsaddle barn (Big Star 3rd try) | 1.8 | 2.8 |
| 316-317 | K Triboar (Waterbaron 4th try) | 0.63 | 1.4 |
| 318 | J Yartar Kraken base | 0.30 | 0.5 |
| 319-320 | I Way Inn (room 13, 3rd try) | 0.53 | 1.4 |
| 321-322 | Q Neverwinter | 1.10 | 2.3 |
| 323 | N Mintarn | 1.11 | 2.5 |
| 324-325 | O Orlumbor (temple + 5 tunnel fights) | 0.52 | 1.2 |
| 326 | P Farr Windward (+ Port Llast sea tour) | 0.75 | 1.4 |
| 327-328 | Port Llast events + 6e | 1.44 | 2.9 |
| 329 | Ruathym + Luskan 2nd visit (9 wins) | 0.76 | 1.5 |
Treasures areas now cost ~0.5-1.1 pts, about 1.5-2x a typical Gateway area, because each holds several set fights.

### Points per set fight
- Treasures #325-329 (tsv rows): 28 wins, 2 losses (both #326), 5 reloads. Those five runs cost 3.22 pts in all:
  **0.11 pts per fight outcome whole-run** (range 0.05 in #325 to 0.28 in #327, which also did setup work), of which
  fight.py turns 0.65 pts = **0.02 pts per fight**, planner Agent-call turns 0.10 = 0.004 per fight (parent side only).
  Most of a fight's cost is therefore the reading, buffing keys, reloads and wrap-up around it, not the fight.py calls.
- A lost fight: #326 (2 losses + 4 wins, 1.44 h, 0.75 pts) ~0.125 per attempt; a loss costs about one fight's whole-run
  share plus a re-plan (estimate; no run isolates a loss).
- Gateway: no per-fight log (games.md says so); fights class = 2.2 pts of 13.6 (16 %). Fight count is not recorded, so no
  per-fight Gateway figure (data gap). Gateway's one measured loop: R Star Mounts, 9 losses, area 2.0 pts, of which the
  fight loop ~1.5 (estimate: runs #264-267 less the typical 0.5/run baseline).
- Older reference (docs/player-efficiency-evidence.md row 2, other game, pre-card): 0.11-0.60 % of the week per set
  fight won, median 0.31 %. Today's 0.11 whole-run mean is lower, but fights differ (Sanctum was a hard finale set).

## 2. What each change saved (honest read)
Dates: hk.py rollout 12-17 20:12 (board-archive); fight card first quoted in runs #292 (12-17 ~21:00; absent in
#286-290); card rule 17 (two-loss stop) first cited #298 (12-18 00:14); fresh planner per set fight from #312/#313
(12-18 ~07:00-08:30, chat-log "Next" lines) and used in nearly every set fight from #319.
Pts/h by window: #286-299 0.48, #300-312 0.52, #313-322 0.52, #323-329 0.48. **Flat.** Per-hour usage didn't move; the
changes show only in WHAT each hour bought (fights per run) and in the class mix.
- **Fight card + fresh planner:** class mix shift: sub-agent 0 -> 3-4 %, fights 9 -> 15-18 %, fight losses fell: the tsv
  shows 2 losses in 30 attempts for #325-329 against repeated 3rd/4th/6th tries in #313-319 (Big Star 3rd, Waterbaron 4th,
  Legson 6 losses, Way Inn two losses). Saving per fight is plausible but NOT measured: no before/after set-fight
  count per run exists for #286-312 (tsv starts at #313 with backfill). Fights per run: #325-329 averaged 6 outcomes/run.
- **Two-loss stop (rule 17):** #298 reports it won the second try (spiders). No loss run of 3+ tries after #298 in the tsv
  except p326 (2 losses, stopped, re-planned, won on 2). Saving = the 9-loss/6-loss loops not recurring (R-type loop ~1.5
  pts, Legson 6 losses): ~1 pt avoided per loop that would have happened; no counterfactual, so "unproven, plausible".
- **Haiku key hand-offs (hk.py):** **saved ~0.** Player wraps #293-331 say "Haiku: 0 hand-offs" in all but one (#295:
  one hand-off, failed at its 16-key cap). `.hk/log` has 69 lines, all 12-17 22:01 to 12-18 05:12 (tests and pilot),
  none since; hk.py also stopped on a cleric's sheet (board, Player 302). Coach 22's pilot estimate was ~7 % of Player
  usage (~0.035 pts/h); realised: nothing. Hand keys stayed 18-22 % of usage (19 % after, 32 % before: the fall comes
  from cur.py/readyset-style scripts and fight.py taking over, not from Haiku).
- **fight.py improvements:** charmed/ally/QUICK handling (12-17 20:26) cannot be isolated; the hand-key share fell
  32 % (#286-299) -> 21 % (#300-312) -> 18-19 % (#313-329) while pts/h held: worth ~0.05 pts/h by that fall, mixed
  with other tools (cur.py, readyset.py, takename.py). Treat as "directionally real, unattributed".
- Data too thin: no controlled before/after exists for any of the four; two sample windows of 13-14 runs each with
  different areas, run lengths and 1 % reading steps (+-0.1 pt per run).

## 3. Savings still open, ranked (pts per Player hour; hour = 0.50 pts, so share x saved fraction x 0.5)
| # | Saving | Basis | Est. pts/h | Measure before / after |
|---|---|---|---|---|
| 1 | Cut reading/dumping (33 % now, 22 % earlier): files re-dumped each run (board.md reads ~177 kB of result in 36 calls in #329; ecl dumps 46 kB + 21 kB in one run; 70 Bash polls of ts326 dirs in #327), start-up reads of the opening/README; cap tool output (head/grep -c), hand the planner a digest | 0.5 x 0.33 x 0.3 | **0.05** | `usesplit run N`: reading share and result chars (my script over the jsonl tool_results: chars per run) |
| 2 | Make hand keys vanish: the 4+ key menu runs (READY, ID, SELL, rest/camp/shop) as one call each (scripts, no model) instead of Haiku, which is unused (0 of ~35 runs); hand 18-22 % of usage | 0.5 x 0.20 x 0.4 | **0.04** | `usesplit`'s hand-turns column (turns and usage %) |
| 3 | Shrink wrap-up (9-13 % of usage; the board/chat-log/README/git round in every run, runs ending at the context wrap line anyway): wrap.py doing board and chat-log in one call, board read by section | 0.5 x 0.11 x 0.4 | **0.022** | wrap-up class share; chars of board reads |
| 4 | Fewer retries: each lost set fight ~0.12 pts; losses 2 of 30 now, so little left in Treasures; larger in a game with a loop (Gateway R: ~1.5 pts per 9 losses) | 0.12 x 0.07 losses per fight x 6 fights/run / 1 h | **0.01** (Treasures); loops 0.3+ | tsv `lost` rows per fight won, per run |
| 5 | Planner sub-agent cost not in the player log: measure it before cutting | gap | ? | strategist/plan lanes' log by lane (`lanes 48`: 6 % of all lanes, 1.3 pts/h in-lane) |
| 6 | Longer runs (fewer starts): intercept ~0, so no gain per start; but each start re-reads the opening (part of 1) | fit | ~0 | pts per turn by run length |

Also seen: usage per turn grows with context (cache reads): a run near the 150k wrap line costs ~1.5x per turn of a fresh
one (reading and wrap-up share rise with run length); no per-turn-by-position table was built (gap).

## Data gaps
- Planner sub-agent's own tokens (unclear if in the player log); Strategist/Coach lane cost is in `lanes 48`, not per area.
- Gateway has no set-fight log, so no per-fight figure; Treasures tsv covers only #313 on (earlier from run grouping).
- #330 shows 0.00 pts (reading steps not yet available) and #331 is running; both excluded from the totals.
- Weekly points have 1 % resolution; per-run figures +-0.1; the week reset on 12-17..18 may bias a window.

## Top three for the Lead
1. Cap and digest the reading class (board/ecl/dir dumps, planner digest): ~0.05 pts/h, the largest open class (33 %).
2. Script the 4+ key menu runs in place of Haiku (unused: 0 hand-offs in ~35 runs): ~0.04 pts/h, measure by hand-key share.
3. Cut wrap-up to one call and keep the two-loss stop; ~0.02 pts/h plus the loops it prevents (0.3+ pts/h when a 6-9 loss loop happens).

## 4. Saving 1 built (Coach 25, 2026-12-19): the ECL digest

Jeremy picked all three savings, one at a time, each measured before the next (the Lead's 06:50). Saving 1 first.

**Where the reading goes, measured closer** (`coach3/c25/readsize.py`: every tool result's size and its carried cost,
chars/4 x (cache write + cache read x the later turns of its own context); the run logs carry the sub-agents' own turns,
so the planner's cost is in them after all: sub-agents were 17-20 % of #327, #329, #330):
- Tool results carried ~22 % of a run's units (parent 16-17 %, sub-agents 4-5 %). The rest of "reading 33 %" is the
  turns themselves (each turn re-reads the whole context), so fewer reading *calls* matters as much as smaller ones.
- **ECL is the largest piece that a tool can take, and it is spiky** (`coach3/c25/eclbase.py`): a run that maps a new
  area spends 13.1 % (#329: 'Map Luskan's events from ECL', 39 sub-agent turns) and 17.9 % (#330: mirabar.md and
  ruathym.md writers, 61 turns, plus the parent's 6 awk/grep calls) of its usage on ECL; other runs 0-3.3 %
  (#320-328, #331); mean #320-331 3.3 %.
- The board in the parent: 8-16 calls, 4-5 % of turns + 1.3-2 % carried (mostly the wrap-up's edit rounds: saving 3).
- Planners' reading of the card in full (Jeremy's rule) costs ~1-1.5 % a run in fresh sub-agent contexts: left as is.
- fight.py's own output carries ~3.5 % (61-68 k chars over ~50 calls; much of it the tool's own --help and the
  sub-agent launch lines): not capped (the Player reads what it says).

**Built:** `shared/eclsum.py` (installed 06:58, README 'Coach 25'): an area's listing digested in one call, every
handler on one line (its dispatch index, flags tested, text heads, menus, fights with monsters named from MON1CHA,
treasure, shops, NPCs, flags set, GOSUBs), the dispatch tables and the map's squares per value; 10-15 k chars for a
whole town (listings 30-43 k), capped at 12 k; `--at ADDR` and `--text WORD` for the rest.

**Expected:** a mapping sub-agent from ~40 turns to ~10-15 (brief = the digest; the listing read by `--at` only): about
two thirds of 10-13 % on a new-area run, ~2-3 % of Player usage on average (~0.01-0.015 pts/h at 0.5 pts/h), below
the 0.05 estimated for the whole reading class in section 3 (that estimate counted turns' base cost as reading).

**Measure after:** `eclbase.py N` on the next new-area runs (before: 13.1 %, 17.9 %; the sub-agent's turns: 39, 61);
needs the Player post to name eclsum.py for a new area (board, to the Lead).

**A local model (Jeremy's RTX 3060, 12 GB)?** The notes sub-agent's job after eclsum is a rewrite of a ~3 k-token
digest into a ~1.5 k-token area note: a 7-8 B model at 4 bits (~40 tokens/s on a 3060) does it in under a minute, and
would take the remaining ~10-15 sub-agent turns (~3-5 % of a new-area run, ~1 % of Player usage) to zero. Not
recommended yet: luskan.md's best lines were judgement (the wrong opcode table caught, the dispatch offset worked out)
that a small model would miss, and a wrong note costs a lost set fight (~0.12 pts). Revisit if the measure shows the
digest leaves only mechanical rewriting.

## 5. Saving 1 measured; saving 2 picked (Coach 26, 2026-12-19, cut short by the Lead's stop)

**Saving 1 after** (`coach3/c25/eclbase.py`): the Firemines (Fireshear, ECL 28: a 48 k listing, the largest yet) were
mapped in **#333** (folder p332/ecl): the parent ran `eclsum.py` (`--text`, `--at`, then the whole digest, 16 k chars)
and wrote fireshear.md itself, no notes sub-agent. **ECL 1.8 % of #333** (before: #329 13.1 %, #330 17.9 %; sub-agent
turns 39, 61 → 0). #332 2.7 %, #334 1.4 % (eclsum on ECL 33/34). One new-area run so far: confirm on the next.

**What to build next, weighed** (#332-334, `c25/readsize.py`, `usesplit.py run`):
- Planner sub-agents: **1-2 % of a run now** (4-10 sub-agent turns; were 17-20 % in #327-330, most of it the ECL
  notes writers that eclsum removed). Little left.
- Tool results carried: 22-23 %, spread over every kind (no kind above 4.3 %); a cap cuts it only by cutting what
  the Player reads. No single target.
- **Menus/keys: 23-27 % of units, 38-76 turns a run, the largest class.** By script (`coach3/c26/menusplit.py`):
  `rows.py` (one key, then the screen's rows) 17 / 48 / 18 calls, `campin.sh` 7 / 11 / 6, `loadout.py` 6 / 2 / 3.
  #333's 48 rows.py calls are key-by-key menu walks (y, enter, e, f, t, s, r...).

**Saving 2 is the best one** (as section 3 ranked it): a `rows.py`-style driver that takes a key list and stops on a
screen word (`keys.py 'e,f,t' --until WORD`), plus one-call scripts for the walks seen (train, camp→rest, shop sell),
measured by menusplit's rows.py calls and the menus/keys share. Not built yet (the Lead's stop at 09:43).

## 6. Saving 2 built (Coach 27, 2026-12-19): go.py, a menu walk in one call

**Saving 1, second look:** no Player run since 09:43 mapped a new area (#334 1.4 %, #335 1.2 % so far: no eclsum
dump). The next new-area run is still the check.

**Built** (`player_lab/coach3/shared_next/go.py`, README 'Coach 27'): `go.py STEP...` does a whole menu walk in one
call, checking the screen before every step and stopping at the first that doesn't fit (the screen and why, exit 3):
menu words (`ENCAMP REST`), keys (`a*18`), `+` (Return through PRESS ... CONTINUE), `@TEXT` (the light Down to a row),
`?WORDS` (a check), `~N` (wait out a REST), `'TEXT` (typed). Never Escape at Pools'/Treasures' camp menu, never a key in
a fight. Live in coach3 (Treasures): camp, rest menu, a member's items by name, the exits, the guards' stop, the flee
box. The save walk (campin.sh + rows.py s + savecp.sh: 3 calls) is already one: shared `save.py J NAME` works on
Treasures (3 s). The loot and train walks are not yet run live (no pile or level in the lab).

**Expected:** #333's 48 rows.py + 11 campin.sh calls are ~12 walks; at one call a walk, menus/keys falls from 76 turns
to ~30, about half the class: **~10-13 % of a run** (the class is 23-27 %). Stopwatch: no timed tool changed.
**After:** `coach3/c26/menusplit.py N` on the next Player runs (go.py now counted as menus/keys by usesplit/hours).
**Installed** 2026-12-19 10:37 (`coach3/install.sh`; Player 335 had ended at 10:35), with walk.py's Treasures SPECIAL
(Player 291). One more before: **#335 menus/keys 32 % of units, 62 turns, rows.py 33 calls** (it ended before go.py).

## 7. Saving 2 measured; Champions' tools; the push gate's time (Coach 28, 2026-12-19)

**Saving 2, before/after** (`coach3/c26/menusplit.py N`, menus/keys share of a run's units):
- Before (#332-335, no go.py): 24 / 27 / 23 / 32 % (mean 26.5 %); 38-76 turns; rows.py 17-48 calls a run.
- After, Pool and Treasures (#336-348, go.py installed 10:37): 16 11 14 31 39 11 26 11 12 25 33 21 30 % (mean
  21.5 %); turns 14-64. The Players used go.py (#339: 38 calls; #341-344, #348: exits, items by name, rests, YES/KEEP)
  and save.py (#344: 4 calls). The runs at 11-14 % are the walk-and-camp runs; 31-39 % are #339 (12 x `go.py EXIT`,
  a walk through exits, no go.py loop) and #340 (27 rows.py calls in the Pools finale lab, whose tools are p237's: no
  go.py). Saving: about 5 points of a run, half the 10-13 expected; the rest are walks go.py could take but the posts
  didn't show.
- **Champions (#349-355): 47-69 %**, 71-153 menus/keys turns a run, nearly all `k.py` key by key. go.py was tried once
  (#349: `'SIR_LOIN`, '_' typed as a key, failed) and never again. Split of #350-354's key calls: fights by hand
  (hit.sh, loop.sh, k.py d g ...) 35-60 %, camp (memorize, rest, cure) 20-25 %, the rest menus, shops, creation.
  **fight.py was never used on Champions**, and the posts never named go.py or fight.py there.

**Champions, tested in coach3** (a Champions copy in `coach3/krroot`, :95; Player 351's slot E at the gate, Player
355's slot E at camp):
- go.py works: Champions' lit row (white ground) is read by go.py's `lit()` (the portrait art stays under its
  threshold); a whole memorize and rest is one call: `go.py @LUNA_TICK MAGIC MEMORIZE @SLEEP MEMORIZE EXIT EXIT YES
  REST REST ~300 ?CAST_MEMORIZE` (10 steps, 5 s, camp never left: the backlog's 'picks lost' item). Fixed in
  shared_next: `~N` stopped only at Pool-style screens (Champions' MAGIC and party menus: now any menu without REST
  TIME on screen); `'TEXT` takes `_` as a space; `?WORDS` ignores doubled spaces ('BONUS SPELLS  1').
- **fight.py works**: A1 (the gate) played: the mages' SLEEP@WARRIOR cast and aimed, melee, the danger and first-death
  stops. One fix: Champions keeps the last member's name in lower case in memory ('luna tick'), so fight.py stuck on her
  turn ('the same turn five times'); names now match without case. LEVELS and KIT lines say 'not ported' (harmless).
- **Expected:** a Champions fight by hand is ~30-40 calls (#353's A23: turns 57-93), fight.py ~5-8; a camp walk 4-8
  calls, go.py 1. Menus/keys from ~150 turns to ~50: **~35-40 % of a Champions run's usage.**

**Backlog, done in shared_next:** (1) fight.py's area aim: right before T, the figures are read again and the square
is skipped if any of ours is now inside the area, or the cursor's panel names another square (Player 336: the fallback
FIREBALL at (31,12) was chosen on positions read 12 s earlier). (2) MELEE no longer walks a pure caster (no fighter
levels): he strikes a foe next to him, else guards; the new item WALK (or --walk) sends any member in (Player 342:
ANNA's 'HOLD PERSON@SPY/MELEE' walked into 3 masters). Checked live on Champions (LUNA: guards, then strikes the
hobgoblin that came next to her). (3) readyset (Player 345, board): the saved set is one file per lab, kept across
games and saves; a set from another game, or naming gear a member doesn't carry, is now 'READY SET stale ... no
--restore', and fight.py advises --restore only on a real change. Stopwatch (fight, same stop only): before 1.9 / 2.6 s,
after 1.9 / 2.5 s: not slower. Not installed: Player 357 was live (the Lead's pre_player installs shared_next).
**Local model:** none this run: the Champions key work goes to fight.py and go.py (no model turns at all).

**Saving 1, second look:** new-area runs since 09:43: #340 0.0 %, #341 5.3 %, #345 0.0 %, Champions #351-355 0.0 %
(Throtl mapped from the Cluebook's map) (before 13.1 / 17.9 %). Holds.

**The push gate's time** (the Lead's note 2; read only in ~/gbr/checks, tests in a /tmp copy):
- 1278 sealed checks, 9.4 h serial by their profiles (Curse 624 checks 7.4 h, Pool 663 checks 2.0 h). Fit of run time
  against the key script: **~9-10 s fixed a check** (ours' Godot start and load ~5 s, statediff's own Godot start ~3 s,
  copies and sha 0.1 s) = 3.5 h of the 9.4; the rest is play: **Curse's key scripts are 5.1 M characters, 95 % of the
  tokens `wait`** (check 1141: 25,121 of 26,381), each 0.5 s of game time at --fast's time scale 25 (20 ms) plus 4
  idle frames: ~5.6 h of the 9.4.
- Order doesn't matter (longest-first saves < 1 %: the gate is throughput-bound); a fast set of 1028 checks is 80 %
  of the full set. At 4 jobs alone the full set is 2.3 h; three gates at once share 12 cores with 5 DOSBoxes (2.2 cores
  busy idling: main lab's two since Dec 16, coach3's, coach5's, the Player's).
- **ours' `--time-scale=100`** (its lab switch, after --fast) on Curse checks: 1140 105 s -> 40 s, 1141 -> 173 s (its
  profile 535 s), both 0 differences. Side by side under the same load, check 1141: 544 s at 25, 173 s at 100, 79 s at
  400. **At 400: all 81 checks of >= 100 s (half the gate's time) MATCH, 16,808 s -> 3,117 s (5.4x)**; a random 26
  (Curse and Pool, short ones) at 100: all MATCH, the short ones unchanged (their time is the fixed start-up).
- **Proposal to the Lead** (shared ~/gbr/checks: the Lead's yes; the switch is main's, honoured in debug builds, as
  bin/godot is): diffcheck passes ours `--time-scale=400` after `--fast` (not to the 2 `paced` checks); one full run
  to confirm, then adopt. Expected full set ~9.4 -> ~4.4 h serial, 2.3 -> ~1.1 h at 4 jobs alone. Next, main's code:
  statediff inside ours' process (-3 s a check, ~1 h serial); and stop the idle DOSBoxes (2.2 cores).

## 8. Champions after the install; short plan names; the gate at --time-scale=400 (Coach 29, 2026-12-20)

**Champions, before/after the install** (shared_next installed 00:28, before Player 359; `coach3/c26/menusplit.py N`):
- Before (#349-355): menus/keys 47-69 % of a run's units, 71-153 turns, nearly all `k.py` key by key; fight.py never.
- After (#359-363): **34 / 32 / 45 / 29 / 34 %** (mean 35 %), 38 / 63 / 86 / 58 / 55 turns. **fight.py now plays the fights** (#360's B5 mop-up,
  #361's hobgoblin patrol: 37 turns in one call). go.py: once (#359); never named in the posts (#360-362: 0 mentions).
- What's left: camp menus by `k.py e`/`k.py -` chains (exits, memorize, rest: 10-16 `k.py e` a run), saves by hand
  (#361: 3-4 calls a save, 3 saves), overland steps one key and one look a call (a new place: fair).
- Fixed in shared_next: fight.py's plan takes a member's first word (#361 lost 3 turns: `SIR=MELEE` 'no such member'
  twice, then a wrapper script, then full names). save.py works on Champions as it is (tested: 4 s, one call).
- **Installed 03:07** (between Players 363 and 364): fight.py's short names, Haste at a member.
- The rest is the posts: the Player's opening post names neither go.py nor save.py; request on the board (to player).

**Backlog:** Player 338's Haste at a member (done, see the README); walk.py's set-fight squares on Champions need the
Krynn square byte first (coach-backlog.md).

**Stopwatch** (fight, same stop only, 'HALDOR's MELEE would walk him alone'): before 2.4 s, after 2.1 / 2.1 s: not
slower.

**The gate at --time-scale=400** (the Lead's yes, 00:09, on the condition: one full set compared check by check
with the last full run at scale 1; any check that differs stays at 1):
- `~/gbr/checks/diffcheck.next.sh` (a copy; 9 lines differ): ours gets `--time-scale=$DIFFCHECK_SCALE` (default 400)
  after `--fast`; not a paced check, not a check named first on a line of `~/gbr/checks/scale1.txt`;
  `DIFFCHECK_SCALE=1` runs everything as before; `DIFFCHECK_PROFILE` / `DIFFCHECK_RES` for a run kept apart (tested:
  the switch reaches ours at 400 and not at 1; checks 1-2 MATCH).
- The baseline: the watcher's full run at scale 1 (835979f8, 01:3x-~04:10), every check's result line copied as it
  came. The 400 run: the same commit (`git archive`), 3 jobs, its profiles apart; started 02:58, ~13 checks a minute
  while the baseline's long Curse checks ran beside it; at 03:12 191 compared, **191 the same**.
- `coach3/c29/gate/finish.sh` (detached) waits for both, compares (`compare.py`: the same line, timings aside),
  puts any differing check in `scale1.txt`, and moves the copy over diffcheck.sh in one step: only if the 400 run
  has every sealed check and diffcheck.sh is still the one the copy was made from. Result: `coach3/c29/gate/result.txt`.

**Local model:** none: the remaining Champions menu work is one go.py call a walk, no model turns needed.

## 9. The gate's timed checks; Champions' cloud, step map and menus (Coach 30, 2026-12-20)

**Why finish.sh's scale1.txt didn't land** (the Lead's 05:10): its line 23 was `cat scale1.txt scale1.new >
scale1.txt.new && mv ...`; scale1.txt didn't exist yet, so cat exited 1 (its message thrown away) after writing the
file, the `&&` skipped the mv, and ADOPTED was written regardless. Next swaps use `coach3/c30/gate/swap.sh FILE BASE
NEW`: refuses if FILE changed since BASE, moves in one step, then compares FILE with NEW and says SWAPPED or FAILED.

**Checks 477/478/479/488 at 400: timing in the checks, not ours.** All four use `timed=` keys, which main.gd sends at
their recorded wall-clock times (`Time.get_ticks_msec`), while the game runs 400 times faster: the party is further on
when a key lands (0,15 E vs N; wilderness x 5 vs 4; the clock). 11 sealed checks use `timed=` (477-483, 485, 488-490);
7 matched at 400 by luck. **diffcheck.sh (swapped 06:52, tested 13/13: the 11 and checks 5, 9) runs any check whose
keys hold `timed=` at scale 1**, as a paced one; scale1.txt keeps its four lines (harmless). The scale-1 vs 400 time:
the watcher's run started 03:58 is still the old script; `coach3/c30/gate/timing.sh` (detached) writes the first two
runs after it to `timing.txt`; the scale-1 runs before: 7624-11745 s (last three 9814, 8345, 9288). The 400 run on
835979f8 beside the watcher: 7346 s with 3 jobs.

**Champions after 03:07 (#364-368):** menus/keys **37 / 36 / 46 / 39 / 39 %** (mean 39 %; #359-363 35 %). fight.py
plays every fight; first names from #366 (#364-365 full names: #364 began at the install). Saves: the Players' own
one-call `sv.sh` (it also stops at Champions' copy-protection word): as good as save.py. go.py: twice in five runs;
the opening posts (#365-369) name sv.sh, never go.py nor save.py. What's left is memorizing member by member (`Down m m`,
`e y e`: 10-21 `k.py e` a run) and screen reads (`k.py -`). Next: one call to memorize a plan for every caster.

**Player 368's AXEL in our cloud:** Champions' ground table is Gateway's (ids 27-31 -> tiles 35-39, read live in
coach3), so its Stinking Cloud is id 30; terrain.py used Pools' ids on Champions (30 = a corpse), and MELEE's no-cloud
path never saw the cloud. Fixed in shared_next (README 'Coach 30').

**Champions' step map:** Champions keeps script variables in four zones (4B00-4EFF, 7C00-7FFF, 7A00-7BFF, script code
8000-); from C04B the engine serves the party's position (x, y, facing, wall ahead, event): no memory, hence 0,56.
`opx.var()` reads them all (live: 7,15 at 7,15). steps_champions.json built (ECL1-3); walk.py now routes round the
squares that still fight with the live values (Throtl, slot J: 31 of 49; 4 of Player 361's 14 avoid squares, his
state being later). Live: 7,15 -> 9,12 in 23 steps round them.

**Stopwatch** (coach3/c30/sw): fight, the same stop (HALDOR's MELEE DANGER): 2.1 / 2.1 s before, 2.0 / 2.0 after.
Walks (walk5+walk9+walk4): the first staging narrowed every map (+0.4 s a call, 18.9 -> 20.2 s); now only when the
plain route crosses a marked square: 17.8 -> 18.0 s (reps spread 0.6 s): not slower.

**Local model:** none: the jobs here are lookups and one-call tools, no text to judge.

## 10. What fills the Player's context (Coach 31, 2026-12-21)

The Lead's question (12:54): the Player is 63 % of the week; what do its runs re-read? Measured from the stream logs
`~/gbr/lead/logs/player_333.log` .. `player_418.log` (86 runs, read only) by `player_lab/coach3/c31/usage.py LOG...`.
**Weights** (usage taken as proportional to list price): input 1, cache write (1 h) 2, cache read 0.1, output 5.
**Per run:** 2.22 M units, 37 min (3.6 M units an hour), 148 calls, peak context 169 k (median 167 k); reads 69 %,
writes 14 %, output 12 %, subagents 5 %. **44 % of the cost is in calls made with more than 115 k in context.**

Two views of the same total (don't add them): **content** = the tokens a tool's turn adds to the context (its
result, plus the call and the thinking around it) x 2 once + x 0.1 on every later call; **calls** = what the calls
that issue the tool cost (each re-reads the whole context: ~10 k units at 100 k).

| # | what | calls | k tok a turn (result) | content | calls | proposed cut | est. saving |
|---|---|---|---|---|---|---|---|
| 1 | base: system prompt, tool schemas, CLAUDE.md, post + run notes | 1 a run | 24.8 | 18.7 % | | `--tools Bash,Read,Write,Edit,Agent` (drop Workflow, Cron*, Skill, ... schemas); post + notes 11.5 k chars -> 6 k | ~0.75 % per 1 k cut: 4-5 % |
| 2 | k.py (single keys, `-` screen reads) | 4259 (50 a run) | 0.58 (0.14) | 12.9 % | 25.4 % | 90 % of k.py calls come in runs of 2+ (`k.py e`, `k.py -`, `k.py m`...): one call per key chain with a wait-for-text (go.py's `@TEXT`), a grep of the screen in the same call | k.py calls halved: ~10 % |
| 3 | opening reading (to the first game call) | | 19.4 a run | 13.6 % (overlaps 4) | | one state digest (where, party, plan, open requests, 3 k) the last run writes; the post names sections only | halved: ~6 % |
| 4 | docs: cat/sed/grep of .md (README, strategy, board) | 850 | 1.93 (0.97) | 11.0 % | 5.7 % | a section reader with a cap (`sec.sh FILE 'heading' [lines]`); never whole files | ~3 % (beyond 3) |
| 5 | output tokens (incl. thinking) | 55 k a run | | 12.4 % | | shorter notes and board text; not a tool | - |
| 6 | fight.py | 772 | 1.49 (0.44) | 5.2 % | 5.4 % | `--quiet`: per round only HP changes, kills, the stop reason; the full log stays in the file | ~1.5 % |
| 7 | subagent calls (fight planners, 62 Agents) | | | 4.9 % | | `model: sonnet` for planners (Lead's call: same plans?) or fewer, bigger plans | ~2.5 % |
| 8 | git (status/log/diff/push) | 423 | 1.37 (0.60) | 2.5 % | 3.9 % | one gate script (fetch, rebase, checks, push, one line out) | ~2 % |
| 9 | progress.sh, castat.py, foes.py, walk.py, to.sh | 303/346/233/274/198 | 0.8-1.2 | 1.2/1.1/1.4/1.2/0.9 % | 2.1/2.4/1.5/1.6/1.1 % | one-line outputs; castat folded into fight plans; progress.sh at the end of a fight only | ~2-3 % |
| 10 | Agent results (the planner's report) | 97 | 2.98 (1.12) | 1.4 % | 0.7 % | ask for a 300-word report, the plan in its file | ~0.7 % |

The per-turn size is mostly not the result: a k.py turn adds 0.58 k for a 0.14 k result (the call, the thinking).
So the lever is the number of calls more than `--quiet`: every call re-reads the context.

**The 115 k wrap** (from Player 419, `~/gbr/lead/run/wrap_k`): 44 % of 333-418's cost sat above 115 k; a fresh run
starts at ~44 k (base + opening). No 419+ run had ended at 13:00; compare per run and per hour with the line above
(2.22 M a run, 3.6 M an hour) by `usage.py` once some have.

**Local model:** not for these cuts (they are tool output shapes and call counts); the fight planner (item 7) could
be a local 8-14 B model on the RTX 3060 only if its plans hold up: untested.

**Champions after Coach 30's install** (shared 2026-12-20 08:13; Players 370-418): menus/keys 36.6 % of units on
average (49 runs, `coach3/c26/menusplit.py`; #364-368: 39 %). Walk logs: 24 `STEPMAP block ... routed round` lines,
no WARN (exit 13); 23 `WALK STOP fight`: K's guard post and patrols (390, not in the step map: patrols move), cells
and set fights walked into on purpose (381, 391); none on a routed-round square except 378's walk whose target was
7,15. Clouds: 12 fight logs show one of ours coughing (e.g. 388 pat1 17:44: BOO and MAYA striking in place beside
MOONSHINE's cloud at 27,11; 411 f_p20b: SIR by MOONSHINE's at 26,13; 385: a bozak's cloud); none has a MELEE walk
before the cough. So the cloud is aimed onto our engaged fighters, not walked into: the blast check of card 3, the same
request as Player 418's wand and 401's fallback.

**One-call memorize: not built.** Since Player 391 the Player memorizes a caster in one call (its lab's `mq.sh NAME
SPELL N ...`, `to.sh`, `mem.py`); 400-418: 34 calls with mq.sh (1.7 casters a call) for 15 camps, 2.3 calls a camp.
One call a camp saves ~1 call a run (~0.5 %): below the cuts above. (The Lead's note: no Player tool changed this run.)

## 11. k.py chains, the wand's blast check, the 115 k wrap's first runs (Coach 32, 2026-12-21)

**The 115 k wrap, first data** (`coach3/c31/usage.py`): Players 419 and 420 (both lab set-up, Champions) wrapped at
128 k and 129 k after 6.4 and 8.7 min: 0.99 M and 1.05 M units, 71 and 77 calls: **~14 k units a call against 15.0 k**
for 333-418 (-8 %, the lower mean context), but **7-9 M units an hour against 3.6 M** (set-up calls come fast: 8-11 a
minute against 4) and the opening is paid every ~75 calls instead of every 148 (419's opening 45 k, 36 % of its run;
420's 20 k, 17 %). Two set-up runs don't settle it: judge on 5+ play runs by units a call and by progress a run.

**What the k.py calls are** (`coach3/c32/kseq3.py`, Players 380-419, 40 runs): 75 Bash calls a run run k.py, but
**51 of them are k.py added to another tool's call** (`fight.py ...; k.py -`): only 24 a run are k.py alone, and
2/3 of those carry a `sleep 0.6-1.5; k.py -` re-read. go.py (one call for a whole menu walk, Coach 27) was used 22
times in 40 runs: no post or README section names it. **Why the re-read** (`c32/settle.py`): 13 of 34
`k.py KEY --quiet; sleep N; k.py -` calls read a different row 24 after the sleep: k.py printed the screen from
before the key's answer (opx.press's 0.5 s CHANGE path: the key taken, nothing drawn yet; or a text still drawing).
Plain menu keys in coach3 all settled in 0.3-0.8 s (`c32/probe.py`): the late ones are text boxes and treasure screens.

**Built in shared_next** (tested in coach3, Champions slot J and the gate fight A1): (1) k.py prints the settled
screen: after the last key, the pixels held still 0.35 s (1 s when the key drew nothing at first), 'late' in the K
line when they changed; a slowly drawn text box (Throtl's gate: 5.7 s) came out whole. Cost +0.4 s a call that
presses keys (0.6 -> 1.0 s), 0 for reads; the Players' own sleeps were 0.6-1.5 s. (2) **go.py's steps work in k.py,
in fights too**: `?WORDS` (now waits up to 2 s), `+`, `@TEXT`, `k*N`, `~N`, and a new conditional **`?WORDS=k`**
(the key only if WORDS show): `k.py Up ?YES=y ?ATTACK=a`, `k.py t ?ITEMS Escape e ?STILL_TREASURE=n --quiet`; a
check that fails stops the chain (exit 3, 'K STOP at step N'). README's k.py entry says so. The stopwatch suite times
the old `p166/k.py`, not shared's: no timed tool changed. Saving: only when the Players chain; the post has to name it
(to Lead). Estimate: 24 lone k.py calls a run -> ~12, ~5 % of a run.

**The wand's blast check** (Player 418; second look `p418/f_s6.log:34`: 'LUNA TICK uses WAND (as WAND)'): Champions
lists an item by its kind alone, so `USE:WAND@...` took the spell 'WAND', which has no area: card 3's check (none of
ours inside) never ran. Now `USE:ITEM=SPELL@SPEC` names the item's spell, and an item whose name gives no spell is
checked as a Fireball (the widest wand area), with a line saying so. Tested on the live gate fight (the parse; a
fight.py turn). **Clouds: no change.** Pool's rule (Talonius' Pool rebuild, cbtmap/magic notes: Stinking Cloud is the
2x2 with the aim square at its upper left; whoever stands on it when laid and at each round's end) is fight.py's
AREA. The second look at section 10's cases: 388 pat1's coughs came from a **foe's** cloud (BOZAK's, 17:44:05) and
the ally MAYA (who moves on her own); 401 mob1's fallback (27,14) choked BAND, but the reads either side put BAND and a
MOBAT both at (28,14) (inside fight.py's own 2x2, which its two checks refuse): not explained; not reproduced. So
section 10's "our clouds aimed beside our fighters" doesn't hold as stated.

## 12. fight.py on Death Knights; the 115 k wrap's first play run (Coach 33, 2026-12-21)

**Why first:** Player 421 played DKK's opening fight by hand: 173 of its 215 calls were k.py (67 %; 333-418: 50 a
run), 3.2 M units, the run's whole budget on one fight. fight.py stopped at once on DKK (`tactics.effects`: Pools'
effects pointer 0x143 lies past DKK's 216-byte record). The other cuts are a few % each; this is most of a run per
set fight.

**Found live** (coach3 on :95, Player 421's slot B, the opening fight; `coach3/c33/recs.py`, `dsdump.py`, dumps in
`c33/dump/`): the record's **effects pointer is 0x3A**, Pools' 9-byte chain (type, minutes, power, ?, next). Before
and after MOONSHINE's Stinking Cloud: SIR LOIN and AXEL went from a null pointer to a chain (0x1E, 0x6C), BAND and
NIGHTMARE 14 each gained 0x1F (helpless; fight.py then printed both HELD, and the screen agreed); the chains of all 18
figures parse (skeletons six immunity entries, knights 0x18). Bless changed no record byte (not seen cast: not
counted). The rest of the record, from the same dumps (Champions' tail is DKK's + 0xC1): side 0xC9 (0 ours and the
knights, 1 the foes), THAC0 0xCB, AC 0xCC, attacks 0xCE, dice 0xD0/0xD2/0xD4 (skeleton 1d12+3 = 1, 12, 3); class levels
from 0x45 in Champions' order (cleric 0x45, fighter 0x47, mage 0x4A, knight 0x4C), highest level 0x30, movement 0x2F
(12 ours, 6 skeletons, 36 nightmares), footprint 0x29 (NIGHTMARE 0x83: 3, two squares wide, as the cells say), race
0x20 (6 humans, 1 elves, 7 monsters: not Pools' 0 = monster, so Sleep's level-5 price stays the dear one). Spells are
in a block (pointer 0xC2), not the record: `memo` is empty on DKK (casters still known by level; no pre-cast prep).

**Changed:** `tools/original_player/orig.py` (DKK's record map; the Player's file: a contained change, on the board)
and, staged in shared_next, `terrain.py`: a figure on our side (the side byte) is not a foe (the four knights had been
FOES in TERRAIN and in the danger counts). **Tested** on the live fight: `x=STOP` prints the table; a plan ran two
turns (BOO and AXEL struck, AXEL the held nightmare first) and stopped at the first death (BAND, in our test cloud);
TERRAIN and the danger check read (7 foes reach, not 11). Still not ported: LEVELS and KIT (pre-fight notes only).

**The 115 k wrap, play runs:** 421 (the hand fight): 215 calls, 3.2 M units, **14.9 k a call** (15.0 k before), the
opening 13.5 %. One play run; 422 is running: judged at 5+.

## 13. The 115 k wrap judged; k.py chains; DQK's screen read in one call (Coach 34, 2026-12-22)

**The 115 k wrap, judged** (`coach3/c31/usage.py` on each ended Player log, 421-482; the line is `run/wrap_k` = 115):

| runs | calls a run (median) | units a run (median) | units a call |
| --- | --- | --- | --- |
| 333-418 (150 k line) | 148 | 2.22 M | 15.0 k |
| 422-469 less 460 (115 k line, 47 runs) | 105 (102) | 1.33 M (1.30) | 12.7 k |
| 473-482 (115 k line + the gauge hook, 10 runs) | 101 (101) | 1.20 M (1.15) | 11.9 k |
| 460, 470-472 (no CONTEXT line: DKK/DQK tools don't call note()) | 315-758 | 4.5-18.2 M | 19-24 k |

A call costs 15-21 % less; a run 40-46 % less with about 30 % fewer calls (a run does less before it wraps: the
units a call is the measure of the same work for less). **The hook fired on every run since 473:** no hook output is
written to the stream-json log, but all ten ended at 123-144 k (the wrap's own calls after 115 k), the Players name the
line at 115-118 k (474, 477, 482), and the four runaways before it reached 278-366 k. The opening is 11-17 k tokens.

**k.py chains** (`coach3/c32/kseq3.py`): lone k.py calls 24 a run before, **18 a run over 422-482** (61 runs), 0.4
on 473-482 (DQK: the Players drive keys.py and their own scripts). Four `K STOP` lines in 422-482, all a check that
stopped as meant (a spell not in the list, SAVE WHICH not shown): no wrong key from a conditional.

**fight.py on DKK in the Player's runs:** no IndexError/struct.error from fight.py itself in 422-469. Seen ~20 runs:
`walk.load_map()` opens `dkroot/GEO0.DAX` (Pools' GEO name; DKK's map is live in memory, GEO1 block 36), so the
Players wrote walls/evsq of their own (p422, p435, p455). Moot now (DQK; the Players' qgeo.py reads GEO.GLB).

**DQK's biggest hand cost: a look is two calls.** In 473-482, 290 Reads, 263 of them of `now.png` (and rt/rp/s.png)
right after a `keys.py ... grab=` call; keys.py 293 calls, the OCR scripts mv1.sh/rp.sh 176 (tesseract, crops).
The game's text is GAME.FON's lowercase glyphs (drawn as small capitals: rows 0,1,3,4,6,8,9 of 12) on the 8-pixel
grid, at any y (the bar at 189): **`dqtext.py` reads it exactly** (0.25 s; 873 Player screens: one shape unread, the
full-height bar between menu words; live in coach3 :95 from slot G: menus, LOAD, the journal box, walk, camp), and
**`dqlook.py STEPS`** presses, grabs and prints it in one call (`--more N` through PRESS RETURN, `--colour` for the
selected member and hot letters). Staged in shared_next (install to Lead); copies in `tools/original_player/dqk/`.
Expected: ~26 calls a run (a quarter of 101) at ~12 k units = ~0.3 M a run, if the Player Reads the PNG only for the
3D view and the fight map. To check on the first runs after the install: Reads of lab PNGs a run (29 now).

**The state digest** (the Lead's next cut, section 10 item 3): `shared/digest.py` is game-aware (Levels/Kit only when
OP_GAME names Pools or Gateway: unset, it had read Pools' save H on DKK/DQK runs) and capped (`--cap`, 3000 chars:
Now, the requests to the lane, the newest README section's head with its `sed -n` line, the lane's own open requests
as heads). It also took the README's last section by position (Player 409); now the highest number. 3.0 k chars on
today's board against Player 482's 36 k opening (board grep 12 k, README + fight-card 21 k): about 8 k tokens less
an opening, ~2 % of a 1.2 M run, if a post names it instead of the grep (post line on the board to the Lead). Staged.
