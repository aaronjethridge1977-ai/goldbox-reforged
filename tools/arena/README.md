# The arena / fight school (lab only)

Jeremy, 2026-12-01 20:30: Combat builds an arena where a party is put against any fight in ours, many times over,
fast, so the Player (and anyone) can learn fights and test plans before playing the original. Game-neutral by design:
scenarios and results are data; the game's rules stay behind ours' combat engine (Pool first; other Gold Box games,
later Might and Magic, Bard's Tale, Wizardry, would add their own engine behind the same files). **Lab only: nothing
here changes how the game plays.** Started Combat Chat 85 (2026-12-02).

## Files

| file | what |
|---|---|
| `arena.py` | the runner: `run <scenario> [--seeds S] [--jobs N] [--out DIR]`, `report <out dir>`, `check <scenario>` |
| `scenarios/*.json` | the scenarios (format below); the first drills of the curriculum |
| `scripts/combat/arena_watch.gd` | the recorder in ours (lab key `arena=<file>`): every fight's turns, lines and result |
| `ask.py` | the interactive mode answered by the Player's doctrine: `ask.py <dir>` answers each field file with `doctrine.decide()` as plan lines |
| `scripts/dev/plan_fight.gd` `ask <dir>` | (main's file, a contained change) at a member's menu with no plan entry: the field file to `<dir>/f<wave>_r<round>_<NAME>.json`, then the turn's orders from `<same>.orders` |
| `scripts/combat/lab_hooks.gd` | the lab keys `arena=<file>` and `stagedist=<0-2>` (the test fight's start distance) |

`arena.py run` copies the checkout's project once, imports it, and for each seed runs ours headless (as
`tools/lab/planfight.sh` does: a game copy, the party's save as slot G, every QoL switch that changes play off, the
original's dice from the seed with `tpseed=`), then writes into the out folder (default `arena_out/<name>`):

- `results.jsonl`: one line a seed: `outcome` (won / lost / fled / stalled / short: fewer fights won than `waves` /
  none: no result recorded), `rounds` (summed over the fights), `hp` [party HP at the start, at the end], `lost`, `down`,
  `dead` (at the end), `fell` (every member who was down at any time), `spent` ({member: {spell or item: count}}),
  `per_fight` (each fight's outcome and rounds), `original_crashes` (when the run passed a point where the
  original crashes: a risen boar's FALLS DEAD).
- `turns.jsonl`: one line a party member's turn, **the shared turn format** (tools/original_player/turnreport.py's,
  with `"source": "arena"`): game, source, run, fight, round, member, action (cast / use / attack / guard / turn /
  bandage / other, read from the fight's lines in his turn), spell, targets (empty for now), dealt (the foes' HP lost
  from his turn to the next figure's), taken (his HP lost from this turn to his next), hp [now, null], why (his turn's
  first lines), gate, foes_up, party_up.
- `summary.txt`: the table, each pass mark met or not, and the scenario's **trust line**.
- `logs/<seed>.log` (ours' replay log) and `logs/<seed>.arena.jsonl` (the recorder's log, `gbr-arena-log/1`:
  the header of `arena_watch.gd`).

## The orders (`.orders`, plan_fight.gd's syntax)

One line each, for the member and round of the file's name (names with `_` for spaces): `NAME R cast SPELL [on @x,y
[xN]]`, `NAME R use ITEM [on @x,y]`, `NAME R aim @x,y` (the foe nearest that square), `NAME R move to x,y`,
`NAME R guard`; lines run in order (a move, then an aim). No line, or no file in `ask_wait` seconds: QUICK.

**A begun spell's aim** (Combat Chat 86): a spell with a casting time (Fireball) goes off later (main chat 98); at that
moment plan_fight writes `a<wave>_r<round>_<NAME>.json` (the field then, `"aim"`: the spell, `"aimable"`: the snapshot
numbers of the figures the aim can light, its range and sight) and reads `<same>.orders`: one line `NAME R aim @x,y`
(the new aim) or `NAME R aim none` (EXIT, ABORT SPELL: the spell is lost, as in the original). ask.py answers with the
doctrine's aim on the new field, else (a Fireball already begun) the lit foe square with the most foe HP whose blast
misses all of ours, else none. And in ask mode plan_fight never TARGETs an area spell where **ours' own area**
(`combat_spells.gd` `area_cells`: the spell's targets) holds one of ours not dead: it takes the nearest safe lit foe to
the `@`, else EXITs. **Stinking Cloud's area is its four cloud cells** (the aim, E, SE, S: `preview_cells`, the cells
`_lay_cloud` tries), not its radius (Combat Chat 87 corrected Combat Chat 86's note and the guard: the original's
handler tries the four cells only (Talonius v1.3 magic.pas), seen in Player 86's p86a3 `f01_r01`/`r02`: the cloud on
29,11 took KOBOLD 15 at 29,12 (effect 0x1F) and left ALWYN at 28,13, TOMAS at 29,13 and three kobolds in the ring
untouched). The doctrine's 2x2 model is right.

**Fixed orders and held spells** (Combat Chat 87): `control.fixed`, plan lines with the wave first (`"1 NESSA 1 cast
FIREBALL on @24,10"`), replace the doctrine's order for that member, wave and round (a hand opening, the doctrine for
the rest); `control.reserve`, `[{"waves": [2], "spell": "FIREBALL", "keep": 0}]`, hides a spell from the doctrine in
those waves (with `keep` n: while the party has n or fewer), its CONTINUE answer too.

## The scenario (`gbr-arena-scenario/1`)

```json
{
  "format": "gbr-arena-scenario/1",
  "name": "pool_boar_charge",
  "game": "poolrad",
  "about": "what the drill teaches",
  "party": {"save": "<folder with an original-format save>", "slot": "H"},
  "fight": {"kind": "staged", "foes": [{"mon": 120, "count": 5}], "distance": 1},
  "control": {"quick": true, "magic": true, "continue": "no"},
  "seeds": "n:20:50010001",
  "pass": {"win_rate": 0.95, "max_fell": 0.3, "max_mean_hp_lost": 60},
  "relies_on": [{"mechanic": "...", "checked": true, "where": "the check or film that shows it"}],
  "max_rounds": 100,
  "timeout": 900
}
```

- `party.save`: a save folder (the original's files, `SAVGAM<x>.DAT` and `CHRDAT<x>*`; `~` and paths relative to the
  scenario work); `slot`: which slot's files to take. They are copied in as slot G and the names inside SAVGAM patched.
  The party fights where the save stands: **the map, and for a staged fight the monster file, are the save's area's**
  (a staged fight's `mon` ids are that area's MON<n>CHA.DAX records: the kobold caves' door save has MON8: 0 KOBOLD,
  31 TROLL, 87 ENVOY, 120 WILD BOAR). Saves stay outside the repo (game data).
- `fight.kind`:
  - `staged`: the test fight (ours' B) against `foes` (`mon` record and `count`), placed by the game's own rules at
    `distance` 0-2 (the encounter distance), the party copied (the save is never changed).
    **The foes placed are fewer when the square is cramped** (Combat Chat 86: at the throne room's door, 2 trolls + 12
    kobolds placed 2 + 4, 4 trolls + 20 kobolds placed 3 + 2): results.jsonl's `placed` lists each fight's foes and the
    summary says PLACED FEWER FOES. A staged fight takes a `prelude` too (keys walked before the fight is staged), to
    stand on an open square first; the drills want a save at an open square of an area whose monster file has the foe.
    **From the door save, `"prelude": "s,right,right,up,up"`** (SEARCH off, two steps E to 6,4 facing E) places 30
    kobolds + 4 trolls in full (the door square 8 kobolds and no troll; 3,4 W 20 kobolds; Combat Chat 87's stageprobe).
  - `script`: the area's own fight: `prelude` (ours' `--keys` words, comma-separated: the walk into it from the save),
    `waves` (fights in a row, as plan_fight's `waves`). Needs `control.plan`.
- `control`: `ask` (**the interactive mode**: every member's turn asks: `"doctrine"` answers with the Player's
  doctrine (ask.py, started by the runner), `"hand"` leaves the `.orders` to you or the Player chat (the runner waits
  `ask_wait` seconds a turn, then QUICK); the field files and orders stay in `<out>/ask/<seed>/`, with `ask.log`:
  each order and its `why`), or `quick` (every member on QUICK; `magic`: Alt-M, the QUICK members cast; `continue`: the answer to
  CONTINUE BATTLE?) or `plan`: a plan file in `scripts/dev/plan_fight.gd`'s format (main's; a plan with only
  `waves <n>` plays every turn on QUICK).
- `control.fixed` (hand orders for chosen turns), `control.reserve` (spells hidden from the doctrine in chosen waves) and
  **`control.state`** (Combat Chat 89: the doctrine's state keys per wave, `{"1": {"trolls_ahead": true}}`, written to
  `<ask dir>/state.json` and given to `doctrine.decide()` as each wave's starting state: the Player's rule 9 reads
  `trolls_ahead`).
- `seeds`: `n:<count>[:<first hex>]` or a list; the original's dice (TpDice) from each.
- `pass`: the pass marks: `win_rate` (0-1), `max_mean_hp_lost` (mean over the wins), `max_fell` (members fallen,
  mean over the wins).
- `crash_is_loss` (default true; the Lead, 2026-12-02 05:16): a run where a risen wild boar is still standing when its
  fight-on rounds end (ours: FALLS DEAD; the original: Runtime error 204, docs/original-bugs.md 23) is **lost**
  (`outcome` lost, `ours_outcome` what ours played, `lost_by` "the original's crash"), so a player learns to finish
  risen boars.
- `max_rounds` (default 100): a fight still going past it is stopped and the seed's outcome is `stalled` (seen at once:
  the throne room's wave 2 on QUICK, six KOBOLD LEADERs cornered and fleeing in panic every round, the party guarding,
  past round 600; main chat 139 saw a stalled round loop in the original's wave 2 too). `timeout`: seconds a seed.
- `relies_on`: **every mechanic the drill leans on, and whether it is checked against the original** (Jeremy, Decisions
  2026-12-01 20:50): a drill with one unchecked mechanic is **untrusted** (the summary says so) until Combat checks it
  in DOSBox (docs/combat-tests.md, docs/known-differences.md).

## Where the arena's results can't be trusted

Ours matches the original roll for roll on the checked fights (the Stage 1 match, the differential checks, regress).
Beyond those:
- **Mechanics a drill relies on that were never filmed** (each scenario's `relies_on`; the summary prints them).
- **docs/known-differences.md**: none of its lines touch fight results today (2026-12-02); check it before trusting a
  drill near one.
- **The original's bugs** are fixed in play but **on** in the arena (every lab run turns ORIGINAL'S BUGS on, as the
  checks do), so a drill plays the original's rules, bugs included, except where the original **crashes**: a wild
  boar that fights on and outlives its 1d4+1 rounds FALLS DEAD in ours and crashes the original (docs/original-bugs.md
  23): a run where that happens is one the original would not have finished.
- **Staged fights** place the foes by the game's rules for a wandering encounter at the save's square; a scripted
  set battle (the throne room's waves, the ballista's volley) is only as the original in a `script` scenario.
- **QUICK** is ours' QUICK as the original's (checked); smarter QUICK and smarter monsters (SETTINGS) are off.
- A seed's dice are the original's draws, but the same seed in the original only gives the same fight when every
  key and draw before it matches (the arena compares plans in ours; a plan's result in the original is the Player's).

## First results (Combat Chat 85, 2026-12-02; party A from the door save, every turn on QUICK with magic)

| scenario | seeds | result |
|---|---|---|
| `pool_trolls_kobolds` (2 trolls, 12 kobolds, distance 1) | 10 | **10 won**, 4.6 rounds, 40 HP lost; PRINCESS FATIMA fell in 3. Pass marks met: too easy to teach anything on QUICK; next run raises it to the throne room's own count (4 trolls) |
| `pool_boar_charge` (5 wild boars, distance 1) | 10 | **10 won**, 3.9 rounds, 11 HP lost; 32 boars rose, none outlived its rounds |
| `pool_trolls_kobolds_doctrine` (the doctrine ordering every turn) | 10 | **10 won**, 4.0 rounds, 60 HP lost, 0.6 members fallen a run (pass mark missed: seed 50010002's two Fireballs went off on the line, see "Next") |
| `pool_throne_room_doctrine` | 4 | **0 won: waves 1 and 2 won in 4 of 4, wave 3 (the envoys) lost in 4 of 4**, entering it at 76-142 HP: the same as the Player's p85e1 in the original (the doctrine alone: the horde and the ballista wave won, the envoys' wave lost); 2 runs passed a risen boar's FALLS DEAD (the original would have crashed) |
| `pool_trolls_kobolds_doctrine`, **Combat Chat 86** (the begun spell's aim asked again, the area guard) | 20 | **20 won**, 4.4 rounds, 38.9 HP lost (was 60), 0.25 fallen a run (was 0.6): pass mark met; seed 50010002 now won with nobody down (was three down); of 38 begun Fireballs' aims, about half aborted (no safe lit square by then) |
| `pool_trolls4_doctrine` (Combat Chat 86; asked 4 trolls + 20 kobolds, **placed 3 + 2**: the door square is cramped) | 10 | 10 won, 4.0 rounds, 36 HP lost |
| `pool_envoys_doctrine` (Combat Chat 86; 2 envoys + 8 kobolds, placed 2 + 6) | 10 | **10 won**, 4.7 rounds, 39 HP lost: at full strength the envoys are no match (Hold Person on both, rule M8) |
| `pool_throne_room_doctrine`, **Combat Chat 86** (cures on ours, the doctrine's CONTINUE, the boar's fight-on shown, walks round walls) | 10 | **4 won** (40%): waves 1-2 won 10/10, wave 3 won 5/10 (one counted lost: a risen boar outlived its rounds, the original's crash; 2 runs passed one). Wave 3 lost at 120-190 HP: the two trolls did 661 of the 917 HP we lost (25 of 33 falls), with 0-1 cures, no Stinking Cloud and at most one Fireball left from waves 1-2; casters "out of first reach" guarded ~10 turns a run. Before these fixes: 0 of 10 (2 stalled in wave 2 on an unreachable boar) |
| `pool_throne_room_doctrine_haste`, **Combat Chat 87** (the door routine first: SEARCH off, NESSA's HASTE on six) | 10 | **4 won**, 3 lost, **3 stalled in wave 2** (six KOBOLD LEADERs in the walled corner at 2-5,1-2; `move to` walked the straight steps up the wrong diagonal channel and back each round: fixed, ask mode walks the shortest path from the first step); wave 3 won 4 of 7 |
| `pool_throne_room_haste_fireball` (Combat Chat 87; and the Player's one hand order of p86a3, NESSA's round-1 Fireball on 24,10, `control.fixed`) | 10 | **4 won** (one counted lost: a risen boar outlived its rounds); no stalls; wave 3 won 5 of 9 |
| `pool_throne_room_haste_reserve` (Combat Chat 87; and no Stinking Cloud or Fireball in wave 2, the last 2 Cure Light Wounds kept, `control.reserve`) | 10 | **5 won**; one lost in wave 2 (no cloud or Fireball on the boars); **wave 3 entered with 2 Fireballs, 1-2 clouds and 1-2 cures, and still won 5 of 9** |
| `pool_kobold_crowd_doctrine`, **Combat Chat 87** (staged at 6,4, two steps E of the door: all 40 placed) | 10 | **10 won**, 8 rounds, 14.7 HP lost, nobody down, **no spell cast**: the sweeps alone (a crowd of kobolds is weapons' work, as Jeremy's guidance) |
| `pool_trolls4_doctrine`, **Combat Chat 87** (at 6,4: 4 trolls + 20 kobolds all placed; Combat 86's door run placed 3 + 2) | 10 | **9 won**, 9.9 rounds, 89.9 HP lost in the wins (1.9 down a win); seed 50010004 lost in round 31 |
| `pool_throne_room_rule9_reserve`, **Combat Chat 89** (as `..._haste_reserve`, with the Player's doctrine core of Player 87: rule 9, a Stinking Cloud's cells must hold a troll while one stands, and `control.state`'s `trolls_ahead` in waves 1-2) | 10 | **5 won** (as before), but **wave 3 won 7 of the 8 runs that reached it** (Combat 87's same seeds: 5 of 9); the other losses come before or after: 2 counted lost for the original's crash (a risen boar outliving its rounds in wave 2: seeds 50010006 and 5001000a, both of which then won wave 3), 1 stalled in wave 2 (50010003, round 63), 1 short (50010002: NESSA died in wave 1 and plan_fight stopped at the next wave's text) |
| `pool_throne_room_rule9`, **Combat Chat 89** (as `..._doctrine_haste`: the door Haste, the doctrine for every turn, no reserve; with rule 9 and `trolls_ahead` in waves 1-2) | 10 | **8 won** (Combat 87's `..._doctrine_haste` on the same seeds: 4 won, 3 stalled before the walk fix); **wave 3 won 8 of 9 reached** (was 4 of 7); losses: 50010003 in wave 1 (round 15), 5001000a in wave 3 (round 3; it had also passed a risen boar's FALLS DEAD, the original's crash). Wave 2 cast no Stinking Cloud (was 6 cloud orders over 10 runs in Combat 86), 9 Fireballs; wave 3's 12 clouds held trolls. Pass mark met (`combat89/r9doc`) |
| `pool_throne_room` (the three fights) | 4 | **0 won**: 2 lost (wave 1, rounds 16-17, all seven down), **2 stalled in wave 2** (past round 60: six KOBOLD LEADERs cornered at 2-5,1-2 fleeing in panic every round while the party on QUICK guards at 14-18,1-4; main chat 139 saw a stalled round loop in the original's wave 2) |

Combat Chat 90 read the rule-9 losses before wave 3: **risen boars:** the doctrine (`r9doc`) finished 44 of 45 risen boars; the one that fell dead (5001000a wave 2, round 4) was asleep from NESSA's Sleep 3 squares from GARRET and TOMAS, who struck 3-HP kobolds in reach in round 3 (rule 1b loses to M7's "in reach" when the boar is a few steps off). The reserve run's two (`r9res` 50010006, 5001000a) came from QUICK turns, which have no rule 1b. **The stall** (`r9res` 50010003, round 63) is QUICK's too: DURGIN at 3 HP and ALWYN guard while four kobolds flee in the corners (ESCAPE IS BLOCKED); the doctrine run had none. **The short run** (`r9res` 50010002): after NESSA's death wave 1 ends THE PARTY WINS but plan_fight logs `outcome=other(0)` and stops at wave 2's text (main's plan_fight: a request).

Also seen: on QUICK **ALWYN's Hammer +3 leaves his hand** in most fights (spent 1 in the throne room's 4 seeds and 3 of
the trolls' 10): QUICK throws it (in the field's dropped weapons, found in a won fight's treasure, unreadied): the
likely answer to the Player's p83p1 question.

**The throne room's losses (Combat Chat 87, the Lead's 2026-12-02 06:03 question; `combat87/spend.py`, `trolls.py`):**
(1) **Fallen trolls are held:** in Combat Chat 86's 10 runs (`throne_doc10b`) one of ours stood on a fallen troll's
square for 63% of its down turns (1,501 of 2,379), and only 3 trolls rose in 10 runs (2 in wave 1, 1 in wave 3 at round
28): the trolls that did the damage were standing ones, not risen ones. (2) **The spend:** yes. Every one of the 10
entered wave 3 with no Stinking Cloud, 0-1 Fireball and 0-1 Cure Light Wounds (one seed 1): wave 1 took both mages'
clouds and 1-3 Fireballs, waves 1-2 and their CONTINUE rounds every cure (63 cure orders in wave 1, 37 in wave 2, over
the 10); wave 2 (boars and kobolds, no trolls) 6 cloud, 13 Fireball and 21 Sleep orders. The original's win (Player 86, p86a3)
spent 1 cloud, 1 Fireball (a hand order) and no cure in the horde's 3 rounds, 5 cures between the waves and 3 in
wave 2, and came to wave 3 with a cloud, a Fireball and 2 cures, its party hasted at the door. (3) **But the spend
alone doesn't decide wave 3:** held back (`pool_throne_room_haste_reserve`), the party came to wave 3 with 2 Fireballs,
clouds and cures and won it 5 of 9, as before (5 of 10). What the wave-3 field files show: **the casters often start
wave 3 low** (NESSA 2/29 in seed 50010008: the held cures were never cast on her; the foes' first moves of round 1
take 4-11 more before our first turn) and round 1 goes on cures; **the doctrine's wave-3 clouds go on the boars and
kobolds** (rule E2 scores the cell with the most foes: "Stinking Cloud on 28,11: WILD BOAR, WILD BOAR, KOBOLD"),
leaving both trolls standing; the trolls did the killing. (No volley before wave 3, in ours or the original: ours'
FIELD at wave 3's open = the last CONTINUE round's HP; the original's p86a1 and p86a3, `f02` last -> `f03_r01`, only
cures. For the Player: Requests.)

**The envoys' spells: checked** (Combat Chat 88, 2026-12-02). Sealed differential checks 533 and 538 (main chat 139)
play the original's throne room, all three waves on QUICK, from Player 39's door save, and match the original draw for
draw (37,509 and 48,271 draws). Ours' log of their keys (`combat88/runchk.sh` in the lab) shows the wave-3 envoys
casting: **MAGIC MISSILE** (4 in each check, 7-13 damage on one figure) and **MIRROR IMAGE** (1 in 533, 2 in 538: "ENVOY
IS DUPLICATED"), never Sleep, Stinking Cloud or Fireball though their record holds them; then into melee. With
ORIGINAL'S BUGS on (the arena's setting) an image never takes a blow (docs/original-bugs.md 14): 538's round 6, BRAM and
ARN hit a duplicated envoy for 14 each, the image die still drawn, the same draws as the original. The drills'
`relies_on` updated: the envoys' spells and Mirror Image are checked; the ballista's volley, the boar that outlives its
fight-on rounds and the doctrine's keys are what stays unchecked in the throne room. **Combat Chat 90: the volley is
checked too**: checks 533 and 538 hold it ("BALLISTA APPEAR AND FIRE.", then each member's hit: 538 LIRA 9, BRAM 6,
PRINCESS FATIMA 5, CEDRIC dies, ELWEN 4) and both MATCH the original draw for draw (2026-12-03's fast diffcheck).

## Next (the plan, 2-3 runs; Combat Chat 85's opening)

1. ~~The scenario format, the batch runner, the recorder, the first drills~~ (Combat Chat 85).
2. ~~The doctrine as a player~~ and 3. ~~the interactive mode~~ (Combat Chat 85: `control.ask`; the field file is
   the Player's format from ours, the orders plan_fight's syntax, `doctrine.decide()` unchanged). ~~A delayed spell's aim~~ (Combat Chat 86: asked again
   at the aim, and the area guard). Open: hand mode's
   prompt (a `.orders` written by the Player chat: works, untried), the doctrine's `state` across turns (ask.py keeps
   `prayed` only), and the rounds where the doctrine and QUICK differ (turns.jsonl of both side by side).
Combat Chat 86 also found and fixed, in the interactive mode (plan_fight's `ask`, a contained change in main's file):
**a helpful spell's `@x,y` went on the nearest foe** (Combat Chat 85's doctrine runs healed kobolds: "KOBOLD IS FULLY
HEALED", throne room seed 50010001 round 6): now a spell whose offensive flag is 0 (the aim list's own test) takes the
nearest of ours; **CONTINUE BATTLE? was always NO** (no cure rounds between waves): `continue ask`; **the field file
had no fight-on for a risen boar** (ours keeps it as `dies_in`): now effect 0x5F, so the doctrine's rule 1b fires;
**`move to` stopped at the first wall** (25 rounds at 14,1 in the throne room's diagonal walls): a breadth-first
detour.

4. **The curriculum** with pass marks: trolls with kobolds (the throne room's three fights from the door save), a boar
   charge, enemy casters (the envoys), drainers, a big crowd of small foes; each with its `relies_on` checked.
   Combat Chat 86: `pool_envoys_doctrine`, `pool_kobold_crowd_doctrine` (not run: the door square places only a few;
   wants a save at an open square), `pool_trolls4_doctrine`; the troll's regeneration checked from the original's
   memory (the Player's field files). Open: drainers (a save in an area with them), an open-square save for the
   staged drills, Stinking Cloud's helplessness and duration in DOSBox, the camp Haste before the throne room (the
   prelude's camp keys).
