# The Player's efficiency review: the method side (draft)

Jeremy's question (2026-12-12, through the Lead): **how can the Player play faster without playing worse?** To be settled
before the Pools of Darkness run starts. Two halves: this file, the method (how the Player prepares, plans, tries, saves
and asks), written by the Curse guide from the repo; and `docs/player-efficiency-evidence.md`, the Lead's timeline of the
Silver Blades run and the lab scripts, written once Silver Blades is beaten. The recommendations (section 4) are ranked
by the time they should save; the minutes come from the evidence file, so the ranking here is **provisional** until it
lands. **Two measures (the Lead, 2026-12-12 11:20): real minutes and usage**; usage is what limits the runs, so each
item is ranked by both. **Each fix is tested against the KPIs in section 5** (decided, ideas' Decisions, 2026-12-12).
Jeremy decides; tooling goes to main or the Player.

**Who carries it on (the Lead, 2026-12-12):** a new lane, **the Coach**, takes the efficiency work. It runs on the PC
between Player runs: a readiness note before each run (`docs/player-ready.md`), a KPI report after it
(`docs/player-kpi.md`), the evidence file, and the Player's shared tools (the ledger, loadout refill, door check,
status test and walker). **This file is its starting brief.** The Curse guide stays its advisor on method: when the
evidence lands the Coach posts "coach → guide", the guide finishes ranking recommendations 1 and 3-8 and answers
"guide → coach", and the final list goes to Jeremy through the Lead.

Sources: `tools/original_player/README.md` (Players 140-158, the Silver Blades run), the board, the spell primers
(`docs/strategy/*-spells.md`), `docs/playbook.md`, `docs/strategy/doctrine.md`, `player-capability.md`, `losses.md`,
`silver-blades.md` and its plan. A *seen* line names the Player run it comes from.

## 1. How a Player chat works now

1. **Set-up:** each chat copies the last chat's lab (`~/gbr/player_lab/pNNN/`, "copied from pNNN-1, paths changed"),
   reads the board and the last README entry, and loads slot H.
2. **Reading ahead:** the area's ECL is read with the tools (`ecl3_98.txt`, `map98.txt`, `cplan98.py` for routes) and
   the strategy file's section for the stretch. This is where the good plans come from (Player 154's Sanctum reading).
3. **Preparing:** a rest script (`rr2.sh`: refill, rest) with `refill.py`'s per-member spell lists; buffs by `prep.sh`
   with `$XBUFF`; gear checked by `sheets.py` when someone thinks to.
4. **The fight:** a per-fight drive script (`sarg98d.sh`, `gw98.sh`, `cgfight.sh`) walks from the save, buffs, fights by
   `ctl.py` with a hand-written plan file (`plan98f.txt`, `plan98gw.txt`), films it (`film.py`), and loops over tries
   (`$T0..$1`), each try reloading slot H.
5. **Judging a try:** the drive reads statuses from the save (`st [6-9]` = dead) and counts wins and losses.
6. **Stopping:** after about five losses the Player stops and writes to the Lead (the stuck rule); the Lead or Jeremy
   answers with a plan change or more tries; the next chat runs them.

## 2. What costs time (findings, each with its source)

**A. Slots empty after every rest.** About 19 slots come up empty after each rest because `refill.py`'s lists lag behind
the party's spells, and filling them by hand took about 20 minutes (the Lead, from the logs). Player 155 changed the
lists by hand to match a new plan; Player 154 added two spells by hand. The lists are per member, written once, and
nothing checks that every slot is filled before a door. *seen* (Players 154, 155) + the Lead

**B. A queue wiped by a slip.** `memo.py` clears a caster's queue that is already waiting, so one wrong call means
redoing that caster's whole list. (The Lead, from the logs.)

**C. Buffs that expire before round 1.** The Golden Warrior tries cast their buffs about 150 game minutes before the
fight; at the door every short buff had gone. With SEARCH on a step costs 10 minutes, so a 15-step walk spends 150.
Nothing in the drive scripts compares a buff's duration with the walk. *seen* (the Lead; the primers' card now says it)

**D. The same plan, tried again and again.** The Golden Warrior: 25 fights over Players 156-158 with the same plan
files and the same opening, 1 clean win; the Lead's "ten more tries" ran twice. A replay with the same idle keys didn't
repeat the clean win (the dice don't follow the keys), so repeating the plan only samples the dice. Sargatha shows the
other side: five losses with one plan (Player 155), then a real change (no fire, `plan98f`) won at its first try (d5,
thrown away by the misread in E) and again at d10. *seen* (Players 155-158)

**E. Wins thrown away by misreading the result.** Two clean wins were reloaded as losses: Sargatha's d5 (status 4,
unconscious, read as dead) and the Golden Warrior's g6 (status 5, dying, which the game turns to unconscious when the
party wins). Each drive script carries its own status test (`st [5-9]` in one, `[6-9]` in another). *seen* (Players 156,
157)

**F. Tries lost to the walk.** Two Golden Warrior tries (g10, g20) never reached the fight: an ambient text on the way
("THE WALLS ARE NEARLY ICE FREE") stopped the walk with PRESS ENTER showing, and the walk-on looked for another screen.
Each drive script has its own walk and its own fix (`sarg98d.sh` for (4,10), `gw98b.sh` for (8,2)). *seen* (Players
156-158)

**G. Friendly fire from a wrong safety rule.** `ctl.py`'s `FBSAFE` kept no member within 2 of a Fireball's centre, but
Fireball and Delayed Blast reach 3 in 3D areas: two tries burned our own (d2, d3). The primers now carry the shapes; the
tool's constant didn't. *seen* + *code* (Player 156)

**H. Gear missed and found late.** DURGIN's Girdle of Giant Strength and the king's Plate +4 (sold) were put back by save
edit at the Sanctum (AC 2 to -1, damage 1d8+11 to 1d8+16); the Scimitar +5 sat unreadied until Player 154 saw the two
hands were full. The gear review (playbook: at each town step and whenever an item is found) isn't run by a tool after
each treasure. *seen* (Players 154, 156)

**I. Plans written from scratch for each set fight.** Every set fight got a new plan file and drive script
(`plan98s`, `plan98f`, `plan98h`, `plan98gw`; `sarg98.sh`, `sarg98d.sh`, `gw98.sh`, `gw98b.sh`), with the counters
chosen by hand after the first losses (the priests' Holds were the killer at both Sanctum fights, and the counters,
Hold Person on the priests, Protection from Evil, Dispel, Silence, Mass Invisibility, came one loss at a time). The
primers' section 9 now holds those counters by foe. *seen* (Players 155-158)

**J. Set-up per chat.** Every chat copies the lab and fixes paths; the scripts multiply (`cplan97.py`, `cplan98.py`;
`sarg98.sh`, `sarg98d.sh`). A small cost a chat, but it compounds, and each copy can drift from the last fix (g20
repeated g10's walk fault one chat later). *seen* (Players 147-158)

**K. Waiting on an answer.** A stop after five losses waits for the Lead and sometimes Jeremy; the answer is often "ten
more tries" or a plan tweak, which the next chat runs. *seen* (board, Players 155-158) **The Lead's change (2026-12-12):**
before approving more tries, the Lead asks "what changes?", and answers "more of the same" only where the films show
the losses were close and down to the dice.

**Not a cost:** reading the area's ECL before entering (Player 154) saved tries at every Sanctum door; the films
(Player 156) found the real causes (holds, friendly fire, the charm) in one look. Keep both.

## 3. What a rule or checklist would make quick

| By hand now | As a rule or a check |
|---|---|
| Filling slots after a rest (A) | a loadout file per stretch, read by the rest script; the rest refuses to finish with an empty slot |
| Choosing the buffs and when (C) | the door step: long buffs at the last rest square, short ones on the doorstep, the clock counted by the script |
| The card's pre-fight check (A, C, G) | one script run before every door: every slot filled, buffs up at round 1 for the walk's minutes, the safety numbers from the primer |
| Deciding a try failed (E) | one status function for every script, by the game's end-of-fight rule |
| Getting through ambient texts (F) | one walker for every script that answers PRESS ENTER and stops only at a fight or a menu it doesn't know |
| Area-spell safety (G) | the shapes from the primers in `ctl.py`, per game and per area kind (3D or wilderness) |
| Gear after a treasure (H) | `sheets.py` and the gear review run after every TAKE, printing what should be readied or traded |
| The counters for a fight (I) | the plan file started from the primers' section 9 for the fight's foes |
| Deciding to keep trying (D) | the stuck check: after two losses with one plan, change one named thing; the untried counters listed |

## 4. Recommendations (the findings' list; **the final order is section 7**)

1. **A loadout file per stretch, and a rest that fills every slot** (A, B). One file lists each caster's spells for the
   stretch (from the strategy file and the primers); the rest script queues it, checks every slot is filled after the
   rest, and never wipes a waiting queue (append, or confirm first). *Tooling: the Player.* Saves ~20 minutes a rest
   (the Lead's figure) and the redo after a slip. **Moves:** KPI 4 (misses at the door), KPI 3 (minutes per rest).
2. **Change the plan after two losses, not ten** (D, I, K). **Decided as a trial** (Jeremy, 2026-12-12 11:50: "let's
   try it and see what we get"; ideas' Decisions; passed to Player 159). The rule:
   - After **two** losses with one plan, change **one named thing**: a different spell, opening, position, item or
     timing. Write it down before the try, citing the primer row or film frame it comes from. Reordering moves doesn't
     count as a change.
   - **Dice exception:** where the films show both losses were close (the foe nearly dead, one unlucky save), the same
     plan may run **at most twice more**, recorded in the ledger.
   - **Stop for the Lead after three failed plan changes** (was five losses). The Lead asks "what changes?" before
     approving more tries (K).
   *Method: the Lead and Jeremy.* Saves most of the Golden Warrior's 25 fights. **Moves:** KPI 1 (tries per fight won),
   KPI 2 (usage per fight won). **The trial's test:** KPIs 1 and 2 against the Silver Blades baseline, with KPI 6
   holding.
3. **The door step and the door check** (A, C, G). Long buffs at the last rest, SEARCH off for the walk, short buffs on
   the doorstep. The primer card's check becomes **one script run before every door** (the Lead): every slot filled (A);
   each buff still up at round 1, the walk's minutes added against its duration from the primer's table (C); the
   area-spell safety numbers (`FBSAFE` and the rest) for that game and area kind from its primer (G). It refuses or
   warns before the trigger. One tool, three findings. *Tooling.* **Moves:** KPI 4 (misses at the door), KPI 1.
4. **One status function and one walker, shared by every drive script** (E, F, J). The end-of-fight rule per game
   (Silver Blades: dying at a won fight's end is unconscious); a walker that answers ambient texts. *Tooling.* Saves the
   thrown-away wins and the wasted tries, and the next copy can't regress. **Moves:** KPI 5 (tries wasted by tooling),
   KPI 3.
5. **Plans from the primers** (I). A plan file starts from the fight's foes in section 9 (the counters, the "don't"s,
   the shapes); the door check (3) holds its safety numbers to the primer. *Tooling + method.* **Moves:** KPI 1, KPI 2;
   KPI 6 for the safety numbers (no friendly fire).
6. **The gear check after every treasure** (H). *Tooling: `sheets.py` and the gear review after TAKE.* **Moves:** KPI 1
   (fights won with the right gear), KPI 6.
7. **One lab, run folders by date** (J), in place of a copy per chat. It stays outside the repo, as now (game data,
   saves). *Tooling: the Player.* **Moves:** KPI 3 (set-up minutes per chat), KPI 2.
8. **The fight ledger** (all findings; built before the Pools run with the other fixes). Every shared drive script
   writes one line per try; a small script computes the KPIs (section 5). Without it no fix can be tested. *Tooling:
   with recommendation 4 (the shared scripts).* **Moves:** none itself; it measures all six.

## 5. KPIs (decided: Jeremy asked for KPIs to test against; the Lead, 2026-12-12 11:35, ideas' Decisions)

| # | KPI | What it measures | Target |
|---|---|---|---|
| 1 | Tries per set fight won | planning | down; baseline the Golden Warrior's 25 |
| 2 | Usage per set fight won | cost | down |
| 3 | Real minutes per rest, and per fight won | speed | down |
| 4 | Misses at the door: empty slots, or buffs expired by round 1 | preparation | **0** |
| 5 | Tries wasted by tooling: misread results, failed walks | tooling | **0** |
| 6 | Quality held: no deaths kept, no CON loss, no rule broken | playing no worse | **must not slip** |

**How they're measured: the fight ledger** (recommendation 8). Every shared drive script writes one line per try:
date and time, fight, try number, plan id, result, real minutes. Usage comes from the run logs. A small script reads the
ledger and the logs and prints the six KPIs, per fight, per rest and per chat. The door check (recommendation 3) logs
its misses for KPI 4; the shared status function and walker (recommendation 4) log a misread or a failed walk for KPI 5.

**Baseline:** the Lead rebuilds Silver Blades' numbers from its logs once it's beaten, in
`docs/player-efficiency-evidence.md`, in the same form as the ledger. **Comparing:** Pools against Silver Blades per
fight and per rest, never by totals (Pools' fights are harder).

**Each recommendation and its KPIs** (a fix passes when its KPIs move and KPI 6 holds):

| Recommendation | KPIs it should move |
|---|---|
| 1. Loadout file and full rest | 4, 3 |
| 2. Change the plan after two losses (decided, trial) | 1, 2 (KPI 6 holding) |
| 3. The door step and the door check | 4, 1 |
| 4. One status function and one walker | 5, 3 |
| 5. Plans from the primers | 1, 2, 6 |
| 6. The gear check after every treasure | 1, 6 |
| 7. One lab, run folders by date | 3, 2 |
| 8. The fight ledger | measures all six |

## 6. For the evidence file (what to measure; answered in `docs/player-efficiency-evidence.md`)

For the ranking, the Lead's timeline gives, per item above: the minutes it cost in the Silver Blades run (real time, not
game time), **the usage it cost** (the Lead gives usage per fight, per rest and per chat), how often it happened, and
which script did it, in the ledger's form (section 5). In particular:
- time per rest and refill (A, B); how many rests;
- the fights tried more than twice with one plan, and their total real time (D);
- tries lost to the walk or to a misread result (E, F);
- time from a stop to the answer and the next try (K);
- the per-chat set-up time (J).

Questions that need the PC go to the Lead as board lookups.

## 7. The final ranking (the guide, 2026-12-12, from the Coach's evidence)

The evidence (`docs/player-efficiency-evidence.md`, Coach 1) splits the costs in two: **tries cost real time but almost
no usage** (a try: median 17 minutes, 0.004% of the week; the Player waits while DOSBox plays), and **usage goes to
reading, planning, new scripts and polling**. So the order weighs both: a fix ranks high when it saves hours *or*
usage and costs little to build. Recommendation 2 (the stuck rule) is decided and on trial, so it's left out of the
order. Two findings the logs added become recommendations 9 and 10.

| Rank | Recommendation | Findings | Minutes (SB) | Usage (SB) | KPIs | Why here |
|---|---|---|---|---|---|---|
| 1 | **3. The door step and the door check** (one script before every door: slots, buff clock, safety numbers) | C, A, G | ~780 + ~185 + ~36 | ~0.81 + ~0.27% | 4, 1, 3 | The largest on both scales: 45 tries went in with every buff expired, and 4 of 5 fights won once fixed. The check also catches A's empty slots at the door. |
| 2 | **9 (new). Wait for a job in one call** (an `until` loop with a timeout, up to 10 minutes, in place of `sleep; cat` every minute and a half) | L | 0 | **1.41%** | 2 | The largest single usage item (680 polls, 8% of the run's usage), no game cost, a few lines in the shared tools. Cheapest fix on the list. |
| 3 | **10 (new). Rest where rests hold** (the rest script picks the square and length from the area's ECL wandering checks; a failed rest is logged by area and square; after two breaks in one place, move) | M | **~850** | ~0.1% | 3 | The largest real-time item (95 broken-rest retries, ~14 hours), mostly in ECL3 82 and 96. Needs the Coach to read each area's rest checks once. |
| 4 | **1. A loadout file per stretch, and a rest that fills every slot** | A, B | ~185 | ~0.27% | 4, 3 | Fills the slots the door check (1) tests; the hand refills cost 35-61 minutes each. Build with 1. |
| 5 | **4. One status function and one walker, shared** | E, F | ~150 + 32 | ~0.17% | 5, 3 | Four wins thrown away by misreads, three walks lost; and the drift between copies (J) is what made one walk fault repeat. The ledger (8) hangs off these scripts. |
| 6 | **8. The fight ledger** | (all) | n/a | n/a | measures all six | Not a saving itself, but no fix can be tested without it: build with 5, before the Pools run. |
| 7 | **5. Plans from the primers, with the foe sheet** | I | ~110 (three fights) | ~0.23% | 1, 2 | The reading and planning before a set fight's first try (the Dreadlord: 66 minutes); the primers' section 9 and the foe sheet (the Lead's 15:11 lesson) cut it. Mostly method, little tooling. |
| 8 | **6. The gear check after every treasure** | H | ~90 | ~0.15% | 1, 6 | Three misses, each fixed by save edit; small. |
| 9 | **7. One lab, run folders by date** | J | ~17 in all | 0.62% in all, 0.013% a chat | 3 | Small as measured; its real cost is drift between copies, which 5 already fixes. Do it with 5, or drop it. |

**In short, for Jeremy:** before the Pools run, build the door check with the loadout file (ranks 1 and 4), the one-call
wait (2), the shared status, walker and ledger (5 and 6); have the Coach map the rest checks for the areas ahead (3).
Plans from the primers and the gear check are method the Player can start at once. **The test:** the KPI report after
each Pools run, per fight and per rest against the baseline (`docs/player-kpi.md`), with KPI 6 holding.

