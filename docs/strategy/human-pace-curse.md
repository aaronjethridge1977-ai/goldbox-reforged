# A human's pace in Curse: Jeremy's play against the Player's (Gold Box Guide 17, 2026-12-13)

For the Lead and the Coach (KPI 7, "half a human's pace"). The first measured human pace for any Gold Box game we
play: Jeremy's own Curse in ours, Tilverton to the end of the Wizard's Tower, set beside Players 90-100 over the same
ground.

## In short

- **Jeremy: about 8 h 30 of play** from Tilverton's start to past Dracandros (2026-12-11 and 12, ours).
- **The Player: about 12 h 05 of run time** over the same ground (Players 90-100, 2026-12-02 09:59 - 12-03 09:12,
  the original in DOSBox).
- **Ratio about 1.4.** Most of the Player's extra time is in two places where it lost again and again: Tilverton's
  guard waves and Dracandros (19 tries over Players 97-100). On ordinary ground (the overland, the Cave of the
  Dracolich) the Player kept pace with Jeremy or beat him.
- **So Curse was not where the time went.** Curse in all: about 37 h (Players 89-128, Tyranthraxus included). Silver
  Blades: 145 h (evidence file section 1). The jump came after Curse, not in it.
- **The Lead's rest bug** (rest.py's false 300 s wait after each FIX or REST: Coach 3, board 08:10) is a Pools tool
  built 2026-12-12; it can't account for Curse or Silver Blades. Silver Blades' own rest cost was **broken rests**
  (finding M: ~95 retries, ~14 h, evidence 2c), a different cause from the same corner. Worth checking whether the
  two share a root (how a rest is judged finished or broken) before the fix is installed.

## How it was measured

- **Jeremy's side:** his recordings (SETTINGS: RECORD MY GAME), `%APPDATA%\Godot\app_userdata\Gold Box Reforged\recordings\`,
  read only with his leave (2026-12-13 08:24). Each .gbrrec has a header (the start time, the starting save's files)
  and one line a key with its time. **Play** is time between keys, less any gap of **5 minutes or more** (counted as
  away). Pauses under 5 minutes count as play, so the figure leans high. 20 sessions carry Curse's save files (.FX,
  .SWG); the rest from 2026-12-06 are new games or a quick load in the same days.
- **Where he was:** each session's starting SAVGAM*.DAT: the data set (byte 0), the block whose script matches the
  saved image best (as SaveSlots.area_block), the square (0x3201), the game day (cells 0x49CA-0x49CC), and each
  CHRDAT .SAV's XP (record 0x127). Area names from content/curse/areas.json.
- **The Player's side:** run start and end times from ai-business-ideas `plans/chat-log.md`; what each run did from
  `tools/original_player/README.md`. Run time only: waits between runs and overnight gaps aren't counted (the same
  rule as evidence 2d).
- **Not the same party:** Jeremy's came from Pool at about **160,000 XP a member** (159,463-160,057 in his Dec 6
  save; trimmed by the import to 90,000-160,000 by Tilverton); party A was far lower (the route log shows 29,000-76,000 a member at Pool's M12b, Player 82). That alone
  explains much of the Dracandros gap. **Not the same engine:** Jeremy played ours; the Player played the original.

## Jeremy's sessions (play minutes; breaks of 5 min or more taken out)

| Date | Start save | Where (game day) | Party XP (6 PCs) | Play |
|---|---|---|---|---|
| 12-11 | B | Tilverton (day 1) | 719,994 | 101 m |
| 12-11 | C | the sewers (day 4) | 802,506 | 64 m |
| 12-11 | D x3 | overland (day 19) | 700,227 (SIR KILLEMGOOD 0: a new start for him) | 46 m |
| 12-11 | E x3 | overland (days 59-68) | 727,977 - 793,665 | 46 m |
| 12-12 | C | overland (day 75) | 855,243 | 15 m |
| 12-12 | D | Hap (day 79) | 912,436 (Akabar joined) | 49 m |
| 12-12 | E x2 | the Cave of the Dracolich (days 84-87) | 1,062,765 - 1,315,397 | 107 m |
| 12-12 | E x6 | the Wizard's Tower (days 89-90) | 1,495,954 - 1,523,619 | 72 m |
| 12-13 | B | overland (day 96), after the tower | 1,730,521 | (today) |

Plus 9 m of a new game on 12-11 before slot B. **Total about 510 minutes.** Breaks of an hour or more with the game
open: 12-06 10:36-13:21, 12-11 09:49-14:00, and 12-12 16:19 to 12-13 08:21 (left running overnight; the save then
in slot B is the one loaded this morning).

## Stretch by stretch (boundaries approximate: saves and runs don't break at the same places)

| Stretch | Jeremy | Player | Runs | Where the Player's time went |
|---|---|---|---|---|
| Tilverton and the Thieves' Guild | ~1 h 40 | ~2 h 50 | 90-92 | the route plan, the tools' game setting (90), both guard waves (91) |
| The sewers and the Fire Knives' hideout | ~1 h 05 | ~1 h 50 | 93-94 | training at the secret hall; the CON item's import question |
| Overland, the halls, Hap | ~2 h 35 | ~2 h 10 | 95 | |
| The Cave of the Dracolich | ~1 h 45 | ~1 h 15 | 96 | the Cluebook's path |
| The Wizard's Tower and Dracandros | ~1 h 10 | ~4 h | 97-100 | **Dracandros: 5 + 5 + 5 losses, won on try 4 of 5 in Player 100** |
| **Total** | **~8 h 30** | **~12 h 05** | | |

## What it suggests (for the Lead; nothing decided)

1. **Losses are the cost, as in Silver Blades.** Where the Player didn't lose, it matched a human. The question for
   Silver Blades and Pools is why fights take 10+ tries (evidence KPI 1), not why walking is slow.
2. **Curse is the human benchmark we have.** KPI 7's "half a human's pace" needs a human figure per stretch; Curse's
   is the only one measured. Jeremy can't play Silver Blades or Pools in ours yet, so the per-stretch target there
   has to be estimated (the Cluebook's pages, or Curse's rate scaled).
3. **Check the rest fix against finding M.** If the false 300 s wait and Silver Blades' broken rests come from the
   same test of a finished rest, the fix may cover more than Pools; if not, M is still open for Pools' areas with
   wandering checks.
4. **Keep RECORD MY GAME on** in Jeremy's play of later games: it's the only clean human timing we get.

Open: the 2026-12-13 08:21 session was still open when read; Jeremy's Curse after the tower isn't measured yet.

## Dracandros: dice drawn, Jeremy against the Player (Jeremy asked, 09:49)

Dracandros at 5:51 (4,13): him, six efreeti, four drow. The biggest set battle both have fought.

**How counted.** *The Player* (the original): every line of its run log carries the original's random seed (Turbo
Pascal's generator, seed x 134775813 + 1); the draws in a fight are the generator's steps from the seed at "fight 1
begins" to the last seed before the treasure screen or the run's end (counted in C from the logs in
`.lab/player97-100_lab.tar.gz`). Exact. *Jeremy* (ours, 0.1.9 b72b633): his recordings replayed headless on that
commit with two lab prints (the fight's Godot RNG state at its start and at each key; not committed), the draws
counted as PCG32 steps between states. Exact while the replay keeps step; a key-by-key replay holds through round 1,
and his last, long session parts in round 2 (the replay notes say a key replay parts on typed-ahead keys; the exact
replay is the PC lab's timed one, `tools/lab/treplay.sh`).

**The Player: 19 tries, about 34,300 draws.**

| Player | tries (draws each) | result |
|---|---|---|
| 97 | 2,210; 4,326; 2,185; 3,014; 3,151 | all counted lost: two of them **beat Dracandros with a member dead** (4,326 and 3,014 draws, played to the end) |
| 98 | 465; 964; 1,581; 939; 1,251 | lost |
| 99 | 613; 1,326; 951; 1,776; 2,647 | lost |
| 100 | 935; 1,167; 1,740; **3,103** | the last **won, nobody down** (11 rounds) |

**Jeremy: five loads of slot E at the door (4,10), 15:32-15:43, then the fight he kept.**

| session | draws | how it ended |
|---|---|---|
| 15:32 | 325 | Alt-F4 in round 1 (SHAZAM coughing in a Stinking Cloud) |
| 15:38 | 54 | Alt-F4 after the first turn (CHOP MCHACK first, guarding) |
| 15:40 | 72 | Alt-F4 after two turns (SHAZAM casting, KILLEMGOOD guarding) |
| 15:42 | 54 | Alt-F4 after the first turn (MISS BLESS first) |
| 15:43 | not counted yet (the replay parts in round 2) | won; 36 minutes to his next save |

**What it shows**

1. **Jeremy throws a bad opening away in seconds; the Player plays every try to the end.** His four restarts cost
   about 500 draws and 11 minutes in all, each judged on round 1 (it looks like the order of turns: who acts first).
   The Player's 18 lost tries averaged about 1,700 draws, and two ran past 3,000 to a win that the death rule then
   threw away. A Silver Blades try costs a median of 17 real minutes (evidence 2a); a reload at round 1 costs one or
   two.
2. **A restart in the Player's lab would replay the same opening.** Its runs set the original's seed per try (seed
   10010001-10010004 for Player 100), so round 1 only changes with the seed. A "fail fast" rule needs a new seed per
   restart, which the tools already take.
3. **For the method (the Lead's, not decided):** a restart rule (judge round 1 against the plan's opening: who acts
   first, a caster disrupted, a key spell lost; restart at once on a miss), counted separately from tries so KPI 1
   stays honest. Jeremy's standing decisions don't forbid it: no death is kept either way.

Open: the 15:43 fight's draws (request to the Lead: the timed replay on the PC).

## Does the Player drop a lost fight too late? (Jeremy asked, 10:26)

Jeremy's question: does the Player play fights less efficiently, because it can't tell soon enough when to drop one?
Measured on the same 19 Dracandros tries, from the TURNSTATE line the Player's tool writes at every member's menu (each
figure's HP and status) and the seed on every line: when the first member went down (HP 0 or worse, or a status
other than OKAY), and the draws and log minutes before and after it.

| | |
|---|---|
| Lost tries | 18 (31,241 draws, **47 min of fighting** in the logs) |
| A member down before the end | 16 of 18; **in round 1 or 2 in 11** |
| Draws after the first member fell | **~18,900: 61% of all the losing draws** |
| Fighting after the first fall | **~24 min** over the 18 losses (0 to 4 min a try) |
| The two "wins with a death" (P97) | 3,245 and 2,373 draws after the first fall: played to the end, then thrown away by the death rule |
| The Players' whole time at Dracandros (97-100) | ~238 min of run time, 19 tries: **~12.5 min a try, of which ~2.6 the fight** |
| Jeremy | 4 restarts in 11 min (~2.5 min each, the walk to the fight included), each dropped in round 1 **before anyone fell**; then one fight to the win |

Per try (draws; the first fall's round and draw; what came after):

| try | draws | first down | after it |
|---|---|---|---|
| 97 o1 | 2,210 | r1, draw 201 | 2,009 |
| 97 o2 | 4,326 | r3, draw 1,081 | 3,245 (beat him, a death) |
| 97 21-2 | 2,185 | r2, draw 610 | 1,575 |
| 97 21-3 | 3,014 | r2, draw 641 | 2,373 (beat him, a death) |
| 97 21-4 | 3,151 | r3, draw 704 | 2,447 |
| 98 a1 | 465 | r1, draw 401 | 64 |
| 98 a2 | 964 | r1, draw 102 | 862 |
| 98 a3 | 1,581 | r3, draw 817 | 764 |
| 98 a4 | 939 | r2, draw 765 | 174 |
| 98 a5 | 1,251 | r1, draw 255 | 996 |
| 99 a1 | 613 | r2, draw 401 | 212 |
| 99 a2 | 1,326 | r3, draw 1,235 | 91 |
| 99 a3 | 951 | (none) | |
| 99 a4 | 1,776 | r4, draw 1,577 | 199 |
| 99 a5 | 2,647 | r2, draw 747 | 1,900 |
| 100 a1 | 935 | r1, draw 166 | 769 |
| 100 a2 | 1,167 | (none) | |
| 100 t3 | 1,740 | r2, draw 477 | 1,263 |
| 100 t4 | 3,103 | (none: **won**) | |

**Findings**

1. **Yes, the Player plays on after a fight is lost.** Most of its losing dice (61%) were rolled after a member was
   already down, and in 11 of 18 losses that happened in round 1 or 2. Under the no-deaths rule a fallen member is
   often the loss itself: twice the Player fought on for 2,000-3,000 more draws, won, and lost the try to a death
   anyway. (A member at 0 isn't always dead in Curse, so playing on isn't always wrong; the tool's line can't tell
   dying from dead.)
2. **Jeremy drops earlier still: on the opening alone.** He restarted four times in round 1 before anyone fell,
   apparently on the order of turns. The Player has no rule for that: every try is played and counted.
3. **But in Curse the fight itself is the small part of a try.** Dropping at the first fall would have saved about 24
   of the ~238 minutes (about 10%). A try cost ~12.5 minutes and its fight ~2.6: **the rest is the round trip
   between tries** (reload, the walk to the door, buffs, the turn reports and the Player reading them, the plan
   change). Jeremy's restart round trip was ~2.5 minutes. **So the larger saving is a cheap restart, not only an
   earlier drop.**
4. **Silver Blades should be checked the same way.** Its median try was 17 real minutes (evidence 2a), with tries
   per fight won at a median of 10. The Silver Blades lab archives aren't in `.lab` for me to read; the Coach has the
   run logs and `hours.py`, and can split each try into fight and round trip.

**Recommendations for the Lead (nothing decided; Jeremy decides method questions through you)**

- **A drop rule:** end a try at once when a member falls (or a plan's round-1 condition fails: a key caster
  disrupted, a key spell lost, the wrong side first), reload with a new seed, and count it as a **restart**, apart
  from tries, so KPI 1 stays honest. In DOSBox a new seed is needed or round 1 replays as before.
- **A cheap restart:** a save at the fight's door, buffed and ready, so a restart is load plus a few keys (Jeremy's
  is about 2.5 minutes, the walk included). The Coach could time the Player's reload-to-round-1 now and set a target.
- **For the Coach:** the same measure on Silver Blades' set fights (draws or minutes after the first fall, and fight
  against round-trip minutes per try), and a KPI for restarts.
