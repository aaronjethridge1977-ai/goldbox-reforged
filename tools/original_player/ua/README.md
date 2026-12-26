# The Player's Unlimited Adventures tools (Heirs to Skull Crag)

Built by Coach 44 (2026-12-25) from the gap table in `docs/strategy/ua-tools.md`. UA is Dark Queen's engine laid out
again: these tools reuse `../dqk/dqtext.py` (the same GAME.FON; it now reads button bars off the 8-px grid) and
`../dqk/fight.py`'s RAM reader, and read the design's files with our own strongbox-dataset reader (`uaformat.py`,
`walk.py`; private repo) from a **pinned, read-only clone: `~/gbr/player_lab/shared/strongbox-dataset` at commit
`6e3530a`** (the Lead's answer, 2026-12-25 09:35; `READER_COMMIT` in uacore.py, checked by install.sh; `UA_READER`
overrides the folder). To move the pin: checkout the new commit there, change `READER_COMMIT`, note it here.

Install: `install.sh` (tools to `~/gbr/player_lab/shared/ua`, the lab `~/gbr/player_lab/ua` with its own game copy
and `ua.conf`; display **:95**, never :96, the Dark Queen run's). Then `. ~/gbr/player_lab/ua/env.sh` in each command.

| short | tool | what |
|---|---|---|
| `start.sh SLOT` | uastart.py | boot CKIT, the Rule Book word (from Manual.pdf, counted down the heading's column), PLAY, load SLOT, BEGIN, the opening texts printed; stops on a menu (the shipped start ends on the caravan's purse: VIEW TAKE POOL SHARE EXIT); prints the square (RAM) **To leave a fight for a slot** (a lost fight, a retry): `start.sh SLOT` (it reboots); `uac load` works only from walking or camp, not inside a fight (Player 630) |
| `uab` | uabook.py | the Heirs book from the files: `areas`, `area N [--short]`, `event N E [--save S]` (each event [ran] / [not run], the vars' values), `state SLOT [N]` (vars by name, events run per area), `square N X Y [--save S]`, `rest N`, `find TEXT`, `monsters`, `graph`, `route` **Coach 50:** an event square on the map's edge with that side open says `(reached across the map's edge from X,Y going S)`: the map wraps (Player 629: GEO011's way out east, walked at 23,12, is 0,12's e21; the south one, 9,0 going N, is 9,20's e66) |
| `uaw` | uawalk.py | `where` (square, area from RAM, zone and rest rule, the event here); `go X Y` round every event square (refuses, exit 4, when it can't: `--through` after checking them); `steps NNEE`; `route X Y`; `safe` (nearest safe rest squares); `map [R]` **Coach 50:** `route` / `go` / `safe` cross the map's edge where the side is open (the map wraps; **walked, Coach 51**: GEO005 18,14 going E stood the party at 0,14, and `go 17 16` from 0,14 went S2 W2 across to 17,16) |
| `uac` | uacamp.py | camp: `party`; `fix`; `rest` (**the rest gate from the zone**: forbidden exit 4, a wanderer's chance exit 7 unless `--unsafe "REASON"`, safe: rests; saves first to slot I); `memorize MEMBER SPELL[*N] ... [--drop]` (keeps the queue: Coach 58); `spells`; `buffs "WHO:SPELL[:TARGET], ..."` (Player wish 4); `save SLOT NAME` (EXIT PLAY? NO); `load SLOT` (LOAD ANYWAY? YES, the hall's BEGIN); `leave` **Coach 50:** the bar is tested with 'in': a long spell list reaches the bar's row (Player 629: ARDERIEL's buffs read 'KNOCK CHOOSE SPELL CAST EXIT' and stopped); CLARANA's BLESS cast after the fix, ARDERIEL not in the lab MIRROR IMAGE with images still up says IS UNAFFECTED: buffs notes it harmless (Player 630) |
| `uas` | uasheet.py | the party from a save: `[SLOT]` (class and levels, HP now / max, status (OKAY / DEAD ...), AC, THAC0, XP, money, spells in memory), `show SLOT MEMBER`, `items SLOT [MEMBER]` (VIEW's names and the full ones), `item N` (a treasure id), `ram` (HP now / max from the live game), **`gate [SLOT]`** (the party gate: exit 7 while DOWN, UNIDENTIFIED, UNREADIED or **SPELLS** lines are open (a slot empty: MEMORIZE; a spell cast: rest); HURT and **LEVELS WAITING** warn, the latter with the design's training events and their squares) and **`waive "LINE" "REASON"`** ($UA_LAB/waivers.tsv; the gate's printed line, heading and all, or the text after it; a line shown twice takes one reason: Coach 49) |
| `uaf` | uafight.py | the fight tool: Dark Queen's fight.py with UA's addresses (`uaf help` for every command): `list`, `map` (the arena's walls '#', double-cost ':'), `status`, `adj`, `aim TARGET`, `cast`, `use`, `watch`, `do`, `auto [--quick]` (walks round the walls), and **`turn KEY... / turn aim T / turn cast S [T]`** (Player wish 2: the action, then only the damage lines and one table line of both sides; the full watch in `runs/<run>/watch.log`). **The party gate** runs before aim, cast, use, do and turn (not auto): `uas gate` to see it, `uas waive` to log a reason; the save read is $UA_SAVE, else the newest slot written **Coach 49:** `auto --walk-mages` (a mage with Fireball or Magic Missile and nothing in range walks toward the nearest foe, stopping 3 squares short; **seen, Coach 50**, GEO005 3,17's Dutiocs fight from slot C: CLARANA walked in twice and the fight was won; its first try crashed on UA's step_to, fixed; with Magic Missile in memory it first aims the weapon `--dry` at the 4 nearest and walks when none is in sight, as an aborted spell ends a UA turn: the in-sight side seen, the walk-instead side not yet), `auto --kind set` (fights.tsv's kind for a set fight); `cast` waits up to 2 s more for a slow aim (Meteor Swarm); `status` names 52, 218, 221, 225, 226; auto (Player 628): a cleric (or cleric / magic-user) cures herself too, a cleric / magic-user takes the mage's turn, clerics GUARD instead of walking in, and a magic-user's Fireball needs only the blast's own room (it goes off at once; seen: 3 snakes, no member burnt) **Coach 50:** auto casts no FIREBALL or MAGIC MISSILE when every foe is immune to spells (uamon's record by name: 40, 117, 79), and walks no mage in for them (Player 629's rakshasas; seen in the lab nest with 6 rakshasas: CLARANA kept her 4 missiles and GUARDed) |
| `uam` | uamon.py | monsters from MONST.GLB and the design's MONSTnnn overrides: `N` or `NAME` (HP, AC, THAC0, both attack forms, damage, level, move, XP, the undead level, saves, spells, **the specials**: poison, drain, breath, immunities, each with its source tag), `list [TEXT]`, `fight AREA EVENT` (a set fight's groups) |
| `uapr` | uapr.py | the Power Rating (row 12): `SLOT [MONSTER[xN] ...] [--fight AREA EVENT]`, Dark Queen's `dqrace pr` on the save's party and uamon's monsters (the event's friendly groups left out); **the specials count** (Coach 47: poison, drain, breath, immunities and halving, the undead level; stone and paralysis flagged, a THREATS line a monster); **TURN UNDEAD counts** (Coach 47: CKIT.EXE holds the same turning table as DQK.EXE, read from UA's own file; a cleric at its level, a paladin at level - 2; Coach 51: a fight event's turning penalty counted, the column that much lower, seen to matter; Coach 52: the column, not the row, floored at 0, seen; dqrace's TURN line still says 'DQK.EXE'; not yet seen in a UA fight). The Dutiocs fight from slot C read 3.1 (comfortable; won by `uaf auto`); the snake nest 5.1 from slot I, **but its surprise round killed two of seven by poison**: read the THREATS line, not only the ratio **Coach 50 (Player 629):** effect 40 (the rakshasa) counts as immune to spells (no opening spell, every cast flagged as wasted), and each member's readied weapon plus is read (UA's own DISK1/ITEMS.DAT type table, slot 0): 4 rakshasas vs slot D weapons-only 0.0 -> offense 17.8, ratio 0.5 **Coach 50 (Player 630):** a WARNING line when their round 1 takes half our PR or more, or a full breath (the dragon's HP) would kill a member: the ratio itself leaves round 1 out (a blue dragon vs slot D: ratio 3.2, round 1 takes 73%, a breath of 80 kills five) |
| `uakill` | uakill.py | card 17's **live edit** (row 17, Dark Queen's killearly): `[--wait S] [--dry]`; start it, then step onto the fight (or run it at a member's menu): every foe is marked DEAD as the fight loads and the game ends it itself (THE PARTY HAS WON, XP and treasure by the game). Foes only: the side byte AND the monster flag (allies and the party never touched). Tested both ways on the Dutiocs fight |
| `uae` | uaedit.py | card 17's skip by edit: `ran SLOT AREA EVENT [1/0]` (an event's 'ran' bit), `var SLOT V VALUE`, `xp SLOT MEMBER|all +N`, `hp SLOT MEMBER N`, `copy FROM TO`; backs the file up first; then `uac load SLOT` |
| `ual` | dqlook.py | keys, then the screen's text |

Shared: `uacore.py` (settings, screen, RAM: the PSP from CKIT's memory block, the square at PSP+0x3E454). The install
puts its own copies of `../dqk/dqtext.py`, `fight.py` and `dqlook.py` beside the UA tools (a live Dark Queen run's
`shared/dqk` is never touched); uacore takes a copy beside it first, else git's `../dqk`.

## What was seen (coach_ua lab, GOG build, 2026-12-25)

- **Player 633's requests (Coach 54): `uawalk.py route` / `go`.** (1) With no way round every event, the way now
  crosses the fewest and lightest: texts 20 a square, stairs 5, transfers, fights and quest squares 1000 (Player 633:
  GEO006 14,4 -> the inn 11,9 took the keep gate 14,3, which asks and puts the party back; now it crosses only the
  inn's three texts; from 15,4 to 8,5 only 14,4's text). `--through` takes that same way (go's consent to the events
  printed), no longer the plain shortest. (2) Stairs and teleports within the area that ask only YES (no condition, no
  entry point) are edges: `route` prints `..., then YES at the stairs -> X,Y, then ...` (GEO015 8,9 -> 16,14: `W S W3
  S2 W2 N E N, then YES at the stairs -> 14,11, then E S3 E`, the Player's way by hand; 14,11 -> 8,9 by 14,12's stairs
  -> 3,11). A stairs square on the way is always taken, never crossed with a NO. `go` walks the first leg and stops at
  the stairs' question (exit 3: answer YES, go again; it says so only when the party stands on the stairs). Lab (GEO008):
  `route 6 16` = `N2 W2 N4, then YES at the stairs -> 6,16`; `go` stopped at 8,12's locked door (BLOCKED BASH PICK),
  as before, with no stairs line. The stairs leg itself not yet walked live.
- **Player 632's requests (Coach 54):** (1) the party gate (`uaf turn` / `aim` / `cast` / `use` / `do`) leaves the
  SPELLS lines out while a foe stands (spells cast in the fight are not a gate line; DOWN, UNIDENTIFIED, UNREADIED still
  refuse): no more `UA_SAVE=... UA_GATE_QUIET=1` round it. (2) `uaf auto` hands back **CHASE** (exit 3, as STALLED)
  after three rounds with no member attacking or casting on a foe (moved toward, GUARD, an aborted Magic Missile): a
  fleeing shaman's spells kept the HP changing, so STALLED never came. The aim left open ("CENTER EXIT") was not seen in
  the lab: CLARANA's aim at a square 19 away (no line of sight, rc 5) was closed by auto's back-to-menu in 2.8 s; a
  killed auto leaves its aim open, and the next `uaf auto` closes it first. A regression fight (six bugbears, `--dispel
  --bandage`): WON in 5.6 min, four idle turns in a row (the last bugbear out of reach) under the line of 18.
- **Dispel Magic on a held member (Coach 54, Player 631's request):** `uafight.py auto --dispel` (opt-in, not with
  `--quick`; pairs with `--bandage`): a member held (effect 52: Hold Person and a ghoul's touch alike, dur 8-11) is no
  hand back while another member who can act has DISPEL MAGIC in memory; that member's next turn casts it on the held
  one by its id. UA's Dispel **asks a TARGET** (NEXT PREV MANUAL TARGET, not Pools' ground aim) and takes a member as
  one. Seen twice in the lab (GEO008 10,14 nest): CLARANA's own HOLD PERSON held TORNILEE (IS HELD, 52 dur 8 str 5),
  her DISPEL MAGIC (delayed that time: asked at her next turn) gave TORNILEE IS AFFECTED and 52 left the list (105
  stayed); then live in `auto --dispel` against six drow priestesses: MALTIER held at the start, CLARANA's DISPEL
  aimed on #3 at once, (HELPLESS) MALTIER IS AFFECTED, 52 gone. With no DISPEL left (CLARANA, BARBARUS, STRANILLA
  held next) the hold hands back as before, saying so. Our own HOLD PERSON can aim a member (TARGET on the member).
- **Player 631's requests (Coach 53):** (1) `uafight.py auto --bandage`: a member DYING or UNCONSCIOUS no longer
  hands back; the next member whose bar offers BANDAGE (on every bar while a comrade is DYING: "A COMRADE IS DYING",
  seen) presses b; DEAD still hands back. **Not yet seen live:** three lab tries made no DYING member (efreeti hits
  left them DEAD or at 0 = UNCONSCIOUS; bugbears never hit); a status set in RAM doesn't put BANDAGE on the bar.
  Dispel Magic on a held member: `--dispel` (Coach 54, below). (2) `uacamp.py buffs` reads the
  CAST list afresh after the cast and prints `BLESS x1 -> x0 (spent)` (the screen just after the cast still showed a
  spent BLESS; PRAYER goes back to the camp menu, so the list is opened again). (3) `uawalk.py steps` / `go`: a refused
  step says the map's wall code on that side (14 a wall, 15 a false door, else open in the map: a locked door or an
  event).
- **Player 634's requests (Coach 55):** (1) `uacamp.py buffs` reported CLARANA's BLESS `x1 -> x1 (NOT spent)`:
  UA's CHOOSE SPELL list it comes back to after BLESS still shows it (seen again in coach_ua). The list is now read
  from a CAST list opened afresh every time: BLESS, PRAYER, MIRROR IMAGE and CURE LIGHT WOUNDS read spent. A CURE on a
  member at 0 HP (NIVLOC in D) is not spent in UA (`x2 -> x2 (NOT spent)`, `spells` agrees). (2) `uafight.py cast`
  (and `turn cast`) **needs a TARGET** (exit 2 without one): FIREBALL with none was cast, its aim came at a later
  segment (the casting time) and was lost. Only BLESS, PRAYER and MIRROR IMAGE go without one; `--no-target` casts
  anyway. With a TARGET a delayed aim is answered at its segment as before (fight.py's cast).
- **Player 637's requests (Coach 56, seen in coach_ua's nest with lab monsters):** (1) **Confusion:** a drow champion
  that knows only CONFUSION: 'BARBARUS / IS CONFUSED', effect 35 on those caught. At a confused member's turn 77 comes,
  the side byte (+287) and name-1 (the "monster flag") both go to 1; 77 leaves, name-1 goes back to 0, **the side byte
  stays 1 for rounds** (TORNILEE: 5 minutes, 35 coming and going): that is the 'foe' Player 637's `uaf list` showed and
  auto attacked (UA: ATTACK ALLY?). A confused champion's name-1 went 1 -> 0 and stayed. So uafight now takes the party
  from CKIT's own pointers: **PSP+0x3C3A4 the first member's record, PSP+0x3C3BC the last's** (in a fight, walking and
  in camp; 7 members and 6 seen), the chain between them; a party record is the party's whatever its side byte says.
  `uaf list` shows a turned member `party ... TURNED`, `turn`'s table `(TURNED)`; **auto never attacks it and fights
  on** (35, 77, 111 are carried on; the HP stop line still hands back: seen, MALTIER 15/77 TURNED; the end lists them).
  uakill also marks a confused foe (its name-1 reads 0). (2) **HOLD PERSON asks 3 targets:** after each TARGET the same
  aim comes back; a foe already chosen asks again (with two foes the third never comes); an empty square gives no
  TARGET; **one EXIT from that bar casts it on the targets chosen** (seen twice frame by frame: 'BUGBEAR / IS
  UNAFFECTED', 'THUG / IS UNAFFECTED' for each chosen, then the next member's turn, the spell spent; an EXIT in MANUAL
  only leaves MANUAL). The Player's two 'lost' spells most likely went off and the drow resisted. `uaf cast 'HOLD
  PERSON' '#9' '#8'` / `aim '#9' '#8'` / `turn ...` take several TARGETs and EXIT when they run out (`--more` leaves
  the aim open); one TARGET with the aim asking more EXITs too (auto's aims). **Open:** every bugbear and thug (8 of
  8) was UNAFFECTED, so UA may have a per-monster rule for Hold Person (no field found yet); a member was held (Coach 54).
- **Player 638's requests (Coach 56):** (1) `uapr D --fight 13 20` crashed on the efreeti's 'resists fire' THREATS
  line (a bare '%' in its format string): fixed, the line prints (run in coach_ua). (2) `uas waive "UNIDENTIFIED: X: Y"`
  (the gate's printed line) found no exact line in the save it read and fell to the part match: it waived another
  line. A printed line (with its heading) now matches **exactly only**; on no match waive lists the save's lines and
  names the save it read; `uas waive SLOT "LINE" "REASON"` reads that slot (else $UA_SAVE, else the newest written, as
  the gate). A part of a line with no heading matches as before.
- **Player 639's request (Coach 57): auto keeps out of our own clouds.** In coach_ua's nest CLARANA's STINKING CLOUD
  aimed at a snake on 28,14 changed the combat map's cells 28,14 29,14 28,15 29,15 (the aim square, E, S, SE) from
  floor 23 to **terrain 29**, move cost 1 (so the wall reader never saw it), and the snake STARTS TO COUGH. uafight
  reads the cloud squares at every list and puts them in step_to's BLOCKED (taken out when the cloud goes): auto and
  `--walk-mages` never walk a member into a cloud; one already in it may step out; a foe in a cloud is attacked from a
  clear square next to it, or the member GUARDs. `map` marks them '~' with a 'cloud x,y' line each; `turn`'s line ends
  `|| CLOUD x,y ...`. CLOUDKILL's 65 is assumed from Pool's numbering (Pool 30 / 66; UA's 29 is one less): not seen.
- **Whom HOLD PERSON can hold (Coach 57, coach_ua's nest with lab monsters, CLARANA's casts):** the record's **race**
  (name-8; CKIT's list: 0 elf, 1 half-elf, 2 dwarf, 3 gnome, 4 halfling, 5 human; 6 a monster), as the Rule Book says
  ("Hold Person may paralyze targets of character types (human, dwarf, etc.)"; Charm Person's line is the same, not
  seen). Seen: thugs (race 5) with their RAM saves set to 25 **IS HELD 5 of 5** (effect 52; two of them 2x1, three
  edited to one tile: size doesn't matter); one thug set to race 6 with saves 25 **IS UNAFFECTED**. So bugbears and
  every other race-6 monster can't be held; the drow (0) and the human NPCs (5) can. **Coach 56's 8 of 8 was the
  saves:** a monster from a design file (MONSTnnn.DAT) loads into a fight with **saves 0** (seen: a library thug and
  Heirs' own MONST109 xelez-dar copied to MONST066.DAT; the library's snakes loaded 13 14 15 16 16), and saves 0 is
  UNAFFECTED every time (9 of 9). Heirs' own design files: 101 Khulzond, 102 mordroka, 108 keremish, 109 xelez-dar.
  **Lab caveat (Coach 58: only a character-race record, name-8 under 6; a race-6 one loads its class table's saves):** a MONST066.DAT override fights with saves 0 (every save test with one is void unless the RAM saves
  are set). uamon gives `race` / `person`; uapr counts Hold Person only on persons and no control spell on a design
  file's monster (its saves 0; its other saves likely made too, not seen), with a THREATS line; uapr now also takes
  each monster's own spell save for Sleep / Hold / Stinking Cloud (dqrace's fails) instead of the flat guess;
  `uaf cast` / `aim` with HOLD or CHARM PERSON print a WARNING for such a TARGET (the cast goes on).
- **Player 640's request (Coach 57): `uaw route 16 11` from GEO010 18,10 said 'no way'.** Not the secret door: 19,11's
  north side is code 5 (the door the party bashed; uawalk counts it open), but **19,10's south side is 14 and the game
  refuses that step** (seen in coach_ua on a copy of the Player's slot E: 'blocked', still 19,10): the door works one
  way, so the party is in the north labyrinth. The search's fault was the stairs: a stairs square entered was always
  taken, so the square a stairs lands on (12,6 -> 10,14, itself the way back up) only led back up. Now the landing
  square is walked off (seen in GEO008: 8,8 YES -> 6,16 'THE PARTY HAS ARRIVED AT THE PANTRY', the walking menu, no
  question). `uaw route 16 11` from 18,10 now: through the labyrinth to 0,0 (YES -> 0,8), E8 to 8,8 (YES -> 6,16), then
  to 16,11; it crosses the labyrinth's set fights (19,6 encounter, 15,0 combat, 8,2 combat): no way round them in the
  files.
- **Player 642's request (Coach 58): `uapr --fight 18 12/39` counted xelez-dar as a foe.** The run was `uapr.py H x
  --fight 18 12`: the 'x' (a placeholder for MONSTER) was read as a monster name, and a part of a name fits 109
  xelez-dar, the one name with an X. The events themselves hold no xelez-dar. Now MONSTER is optional with --fight
  (`uapr H --fight 18 39`), a part of a name needs 3 letters or more and must fit only one monster's name (uamon too),
  and uapr prints which monster each given name became. Slot J (Player 643's door): **e12 7.8 (was 4.0), e39 2.3 (was
  1.8)**; e39's round-1 WARNING stays (their opening takes 53% of ours).
- **Player 642's request (Coach 58): `uac memorize MEMBER SPELL` dropped the whole relearn queue.** Seen in coach_ua
  (STRANILLA): MEMORIZE opens on SPELLS OK? KEEP EXIT with the queue ('*MAGIC MISSILE (4)'); **UA's EXIT clears it**
  (the grimoire then showed MAGIC-USER : 4 0 0 free, MEMORIZE again showed no queue), and KEEP leaves with nothing
  added. So memorize now reads the queue, chooses the new spells, then the old queue again, then KEEP (`--drop` leaves
  the old queue out). A spell whose level is full is skipped and the rest go on (before, the first full level ended
  the whole list); a part of the old queue that found no slot is printed as NOT KEPT. Seen: Mirror Image cast in camp
  (queued), `memorize STRAN MAGIC_MISSILE*5` with 4 level-1 slots free: MAGIC MISSILE x4 of 5 (NO FREE SLOT for the
  5th), MIRROR IMAGE x1 of 1 (the old queue); MEMORIZE again showed MAGIC MISSILE (4) and MIRROR IMAGE queued.
- **Which monsters fight with saves 0 (Coach 58, gate item 1, coach_ua's nest, RAM saves read at the fight's load):**
  only a design file's monster of a character race. Seen: Heirs' xelez-dar (109, race 0) copied to MONST066.DAT: 0 0 0
  0 0 (its file 8 9 7 10 8); **Khulzond (101, race 6): 5 6 7 5 8**, the fighter-14 table (its file holds the same);
  the snake's record (race 6, fighter 4) with the file's saves set to 25: 13 14 15 16 16, the table, not the file. So
  Heirs' Khulzond, mordroka, keremish (race 6) fight with their saves; uapr now gives saves 0 (and no control spell)
  only to a design file's person, and its THREATS line says so. **Saves 0 is no sure save against a Fireball** (all
  five saves set in RAM; the same Fireball hits every target with one roll): saves 0 took full damage twice (17 and
  17 beside a saves-25 target: snake, Khulzond) and half once (7 beside a saves-2 target's 7); saves 2 took 9 beside a
  saves-25 target's 19. uapr's Fireball keeps its flat 50% save (dqrace), so the ratings don't change. Sleep and
  Stinking Cloud on saves 0: not seen.
- **uakill and the vampire trait (Coach 58, coach_ua): a fight of Khulzond's record did not end.** Six marked at the
  load (all of them), and four marked mid-fight in another load: they lay DEAD at 0 HP on the field, 12 to 22 ENDs
  brought no CONTINUE BATTLE; taking them off the field too (the arena slot's size to 0) changed nothing. Snakes
  marked the same way, mid-fight, ended at once (THE PARTY HAS WON). Each time a member was TURNED (fleeing in fear,
  effect 11, from the Khulzonds), so the cause isn't pinned: effect 124 (the vampire trait, on all of Heirs' 101,
  102, 106 VIDRUAND, 108) or the fleeing member. The lab fights ended only when the marked foes were set back to 1 HP
  and the party fought on (it ended THE PARTY HAS FLED, the members in fear). uakill now prints a WARNING when a
  marked foe carries 124. **For the final fight (GEO018 e12, e39): card 17's live edit may not end it.**
- **Player 642's request (Coach 58): `uaw route` named one event a square.** GEO010 8,12 printed 'text' (e85, if
  facing S) though its chain goes on to e67, the IRON GOLEM fight. The kinds come from the files: every event the
  square's chain can reach (its next events and branches), each once: 8,12 is now 'text+combat', 12,4 (the web)
  'choice_buttons+combat+text', 19,6 'encounter+combat+teleport'. `route`, `go`, `where` print them; the route's
  weighting takes a square as a cheap text one only when every kind on it is a text (8,12 was weighted 20, as a text;
  now 1000, as a fight), and `map` shows the gravest letter ('c' at 8,12). GEO010's routes from 18,10, 13,18, 6,27 and
  0,8 are unchanged (no other way round); the ones into the cellar past 8,12 (from 6,16 to 8,5 and its neighbours)
  now say they cross a fight, so `go` refuses them without --through.
- **The word is asked at boot** (before the design menu), about 50 s after start: "RULE BOOK, PAGE (n) / WHAT IS
  WORD # k / AFTER THE HEADING / H". **A wrong word passes** (XYZZY: straight to the design menu; later effects not
  looked for); `uastart` types the right one anyway. The Manual's flat text puts boxes between a heading and its prose,
  so the word is counted from the word boxes (pdftotext -bbox-layout) down the heading's column: checked on BEGINNING
  TO PLAY 4 = RUNNING, NON-PLAYER CHARACTERS 6 = ENCOUNTERS, ALIGNMENT 4 = PHILOSOPHY, ENCAMPING 8 = SAVING.
- The book's numbers: texts are 1-based; vars 0-7 keys, 8-19 special items (GAME001.DAT names; two keys are both
  "key of rage", the design's own), 20-63 flags and quests (a `special_item` may give a flag: var 29 in GEO006);
  conditions coded as strongbox's converter writes them.
- **The area in RAM:** the loaded area's header at 0x5B2E0 (GEO005 and GEO006 seen), the map right after it; some
  header bytes differ from the file, so uawalk matches the name and zone names (header bytes 118-262). **The save's
  area byte is 0x12** (5 in the GEO005 saves, 6 in the GEO006 one; not 0x16: 0x16-0x17 hold another square).
- **Walking:** an event starts a moment after the step (the bar comes back first), so `go` reads the bar twice; a key
  pressed while the game finishes a multi-page text is lost (turns and steps retry). Rest zones: the towns rest only
  at the inn (every street square has a 100% "move along" event); the keep's rest area is behind a text square
  (GUEST QUARTERS), so `safe` lists squares across events too.
- **Camp:** FIX shows only where the zone allows rest; it heals in passes (two healed the lab party). Casting in camp
  asks CAST SPELL ON WHOM (SELECT EXIT) with the caster lit; BLESS takes the whole party. Cast spells come back
  queued (SPELLS OK? KEEP EXIT); EXIT drops the queue and opens the grimoire with the free slots; when the last slot
  fills UA asks SPELLS OK? by itself (KEEP keeps); EXIT from the grimoire with slots still free asks it too.
- **The save's state (Coach 45, save diffs round single events):** the vars one byte each from **0x44** (three
  seen: var 13 the keep pass 0x51, var 29 flag 10 0x61 set by Dutiocs' e65 and cleared by Yemandra's e51, var 22
  Yemandra's quest 0x5A, 1 after stage 1 was accepted). **A quest_stage's `quest` field is the var itself** (20-25 in
  Heirs; uabook added 20 before: fixed). **The 'ran' bits:** one bit an event, bit `524*8 + area*100 + event-1`,
  low bit first, set when the event runs, once or not, chain members too (seen in GEO005 / 006 / 008: the caravan's
  e2-e4, the chapel's e78 / e35 / e9, Dutiocs' e64 / e65 and the stairs' e18). **A once event whose bit is set does not
  run** and its 'else' chain does: slot F = slot I with GEO008 e52's bit set by `uaedit`, loaded, gave the else text
  "THE STABLES." at 11,26; slot I unedited gave e52's "A STABLE." (two looks). The time: 0x05 minutes (units), 0x06
  minutes (tens), 0x07 the hour.
- **LOAD** from camp asks GAME NOT SAVED. LOAD ANYWAY? when there is unsaved play, then the hall (BEGIN ADVENTURING).
  **The LOAD list showed A-I only** (J, written outside the game while it ran, was not offered and its letter did
  nothing): edit a slot the game already lists. Late events: Lunit's and Dutiocs' texts came well after the walking
  bar was back; `go` now watches 2 s on an event square.
- **The member records (Coach 45; uasheet.py's docstring has the map):** DQK's record with a 96-byte head (DQK
  104) and 18-byte items (DQK 17): from byte 1039, 398 bytes, then the items (count at name+97, as DQK's +201), then a
  10-byte effects list (DQK 9). Fields checked against VIEW, CAST and the camp list on seven members (XP, money,
  age, encumbrance, race, class, sex, alignment, stats, HP, AC, THAC0, damage, levels, items, spells). **HP now is
  name+299, max name+33**: an edit 78 -> 70 gave VIEW's 70/78; an XP edit +1000 showed in VIEW after LOAD. Item and
  spell names come from far-pointer tables in CKIT.EXE (found by the strings, read at run time); treasure id N is
  ITEM.DAT record N-1 (the book now names them: GEO008 e77 LONG SWORD +2, GAUNTLETS OF OGRE POWER, CLOAK OF PROT +2).
  RAM keeps the same 398-byte records in a chain (Barbarus at 0x4FBA0 in the lab): `uacamp party` shows HP max from it.
- **Combat (Coach 45, GEO005 3,17's Dutiocs fight, 23 combatants with three allies):** the tables in RAM are
  fight.py's, moved (uafight.py's docstring: pointers PSP+0x3C931, slots +0x3DCB6, arena +0x3CEAA, actor +0x3C41D,
  turn order +0x3D56E); combat uses the same 398-byte records (no 414-byte copy as DQK); status at name-2 (DQK's
  numbers: a minotaur GOES DOWN AND IS DYING read 5). **Differences from DQK the tools now handle:** at 0 moves the bar
  stays MOVE/ATTACK, MOVE LEFT = 0 UNDO DONE and DONE returns to the member's menu (DQK ended the turn); at CONTINUE
  BATTLE? every side byte reads 1 (the side then comes from name-1, the monster flag); allies (Sir Dutiocs, the road
  guards) take turns at the member's menu like the party. Diagonal keys (keypad 7 9 1 3) move as in DQK; BANDAGE sits
  on the second bar row when a member is DYING and bandaged NIVLOC to UNCONSCIOUS.
- **Monsters (Coach 45):** MONST.GLB's 450-byte records are the character record plus 52 bytes; the fight's
  minotaurs, ogres, hill giants and ogre mage matched the file on HP, THAC0, AC (but the minotaur: file 6, fight 5)
  and damage dice (uamon.py's docstring has the offsets). Class-built monsters (Sir Dutiocs, the road guards) read
  AC 10 and 1D2 in the file: their AC and weapon come from their items.
- **Monster specials (Coach 47):** the record's last 20 bytes (+430) are effect ids in the Gold Box numbering (the
  same as Dark Queen's: 64 poison, 101 / 102 drain, 84-96 breath, 98 immune to cold, 103 weapons without a plus ...).
  Seen in the snake nest (slot D with e33's ran bit cleared, then put back): every snake's combat record held effect 64
  (strength 255) as the fight loaded; the surprise round killed BARBARUS and CLARANA ("IS KILLED", "IS POISONED"),
  their records then held 55 (POISONED). The XP word at name-12 checked twice: the Dutiocs fight (16,624 / 6 = 2,770)
  and the nest (6 x 490 / 4 left = 735, the game's line). A second attack form (+76 / +78 / +80 / +82) carries the
  snakes' and spiders' only bite and the troll's 2D6; the undead level is name-6 (Pool's order).
- **Spell slots and XP tables (Coach 47):** from CKIT.EXE, found by shape: the spell records (22 bytes: the list 0
  cleric / 1 druid / 2 magic-user / 3 special, the level) and the XP tables (7 classes x 12 dwords, AD&D's). The record:
  +243 the known spells' bits, +259 the slots (cleric, druid, magic-user rows of nine, the Wisdom bonus in), a cast
  spell's id + 128 until a rest. **Checked in the game:** BARBARUS edited to exactly 70,001 XP in slot I, the road
  guards' hall (GEO008 e12 at 6,24 hands on to e13) offered "A LEVEL 7 FIGHTER" (declined; slot I put back). The
  thief's row has a stray 12th dword (1): a row ends where it stops rising (Coach 48).
- **The race's level limits and a multi-class member's training (Coach 48):** not in CKIT.EXE as a plain table
  (searched by the fighter's shape at any stride); uasheet takes the Rule Book's "Maximum Level Limits by Race,
  Class, and Prime Requisite" (Manual.pdf p. 46: half-elf cleric 5, elf magic-user 9 / 10 / 11 by INT, fighters by
  STR ...; humans and thieves none) and LEVELS WAITING stops at the limit. **Seen in the game** (slot I, CLARANA, a
  half-elf cleric 5 / magic-user 5, edited to 45,000 XP): the road guards' hall (6,24) offered "A LEVEL 6
  MAGIC-USER" alone; the cleric hall (GEO008 e15 at 16,19) said NOT ENOUGH EXPERIENCE. Second look, her race byte
  (name-8) set to Human (5): both halls offered "A LEVEL 6 CLERIC AND A LEVEL 6 MAGIC-USER", though the road guards'
  hall trains no clerics. So a hall trains a member when one of its classes has a level waiting, then raises every
  class waiting. (Declined each time; slot I put back.)
- **TURN UNDEAD in a UA fight (Coach 48):** Heirs' undead fights are all late (GEO010 / 018, the mountains' zombies),
  so the lab put a 450-byte override `MONST066.DAT` (the poisonous snake's record, the undead byte name-6 set) into
  its own design copy and re-armed the snake nest (slot D; the override deleted and D put back after). Editing the
  byte in RAM as the fight loads is not enough: the menu then has no TURN (it is decided from the files at the
  fight's start). With the override: **undead 1**, LADY ILLIS (paladin 6, turns as 4) "AIM USE TURN GUARD QUICK",
  TURN: "POISONOUS SNAKE IS TURNED", all six RUNNING (status 3) off the field, the fight over, **0 XP** ("EACH
  CHARACTER RECEIVES 0"); **undead 10** (99 in the table for 4 and 5), CLARANA (cleric 5): "CLARANA TURNS UNDEAD...
  NOTHING HAPPENS...", and her menu came back without TURN. The table and the paladin's level - 2 as uapr counts them.
- **The surprise round (Coach 48):** the fight event's SURPRISED byte (UAHELP: NEITHER / PARTY / MONSTER: the surprised
  side gets no turns in round 1): 42 Heirs fights 1 (the party), 12 fights 2 (the monsters). The snake nest (1, distance
  0) killed 2 of 7, then 1 of 6, then 0 of 6 before the party's first turn; uapr's SURPRISE line expects 0.5. A fight
  event's `turning_harder` (1-3 on 18 Heirs events, the endgame's) is UAHELP's "undead are more difficult to turn by"
  (Pools' rebuild lowers the turning column by its area penalty). **Seen to matter (Coach 51):** the nest (slot D) with
  its e33 penalty set to 3 in the lab's GEO008 and a MONST066.DAT override of undead 3 (the table: CLARANA, cleric 5,
  turns it on any roll at penalty 0): "CLARANA TURNS UNDEAD... NOTHING HAPPENS...", then LADY ILLIS the same; with the
  penalty back at 0, CLARANA's TURN turned 5 of 6 ("POISONOUS SNAKE IS TURNED"). uapr counts it as the PoD rebuild's
  column that much lower (the column-or-row choice told apart by Coach 52, below): GEO010 e50 (penalty 1: 2 spectres,
  3 wraiths, 3 wights) against slot D reads 3.4, not 5.1. (Lab put back: GEO008, slot D, the override deleted.)
  **Column, not row (Coach 52):** the same nest, the override at undead 1, slot D's CLARANA set to cleric 3 and LADY
  ILLIS to paladin 5 (both turn from column 3; the save's class-level bytes, name+56+k). Penalty 3: the column reading
  gives column 0 (never: the table's first column is all 99), the row reading row 4, needing 13 (40%): **0 of 8 tries
  turned** (four each, "NOTHING HAPPENS"; 0.6^8 = 1.7% under the row). Penalty 1 (both readings need 7, 70%): **4 of 7
  turned** (CLARANA 2 of 3, LADY ILLIS 2 of 4), so a penalty isn't simply a block. So UA lowers the column and floors
  it at 0, as uapr counts it (no change to its numbers). The lab's `tools/turncycle52.sh` runs one fight (end, reload
  D, step in, TURN with whoever offers it); in two of the fights only one try was made (snake poison killed CLARANA
  first in one; not counted). (Lab put back: GEO008, slot D and VAULTD from `saves/c52_turn/`, the override deleted, D loaded.)
- **Effect 216, the troll's (Coach 48):** the same override, the snakes carrying 216 and 224 instead of 64, their HP
  set to 5 in RAM as the fight loaded. Up, they did not heal (four rounds). Each one downed got a new effect **218**
  (its word 4, 7, 9, 10: one off a round); two rose at 20 / 20 HP, OKAY, as it ran out (one DYING, one DEAD for
  rounds); two held at 1 for rounds. The fight ended (won) with those two still down. uamon names 216 / 218 *seen*; uapr
  prints a THREATS line for 216. 224 (the ghoul's): one hit on CLARANA, a half-elf, paralysed nothing (left a '?').
- **`auto --walk-mages` in a fight (Coach 50, GEO005 3,17's Dutiocs fight from slot C, distance 2: the party at
  x 26-30, the foes at x 9-17):** the first try crashed (UA's step_to had no `stop`: fixed); then CLARANA walked in
  twice ("moved toward #17 HILL GIANT (near; stops 3 short)") and the fight was won (2,394 XP each). An out-of-sight
  MAGIC MISSILE (CLARANA behind a wall, round 1) was aborted and **the abort ended her turn** (UA: the next actor came
  at once), so with --walk-mages a mage with MAGIC MISSILE first aims the weapon `--dry` at the 4 nearest: none in
  sight, she walks (seen: "STRANILLA: MAGIC MISSILE: none of the 4 nearest in sight: moved toward #14 OGRE"); in sight,
  she casts as before. The 4 dry aims cost about a minute of the mage's turn.
- **The map wraps, walked (Coach 51, GEO005, slot C's save with the square set to 17,14 facing E in a copy loaded as
  slot I, then put back; the town's east half is behind the guard at 14,4, "YA CAN'T GO THROUGH", which turns the party
  back):** `uaw steps EE` from 17,14 went to 18,14, then across the edge to **0,14** (RAM and the screen's 0,14); `uaw
  go 17 16` from 0,14 routed S2 W2 and arrived at 17,16 (the screen's 17,16). No text, no turn, no cost at the edge.
  Areas with an open edge: walk round an area's squares with uawalk.passable; GEO008 has none.
- **The other specials by the override (Coach 49):** MONST066.DAT holding the snake's record with the ids, or a
  carrier's whole 450-byte record (ghoul, owlbear, hell hound, efreeti: six of them in the nest); slot D re-armed each
  time and put back, the override deleted after. **217 (troll):** with 216 + 217 on snakes at 5 HP, every one downed got
  225 (3 rounds) then 226 (3 HP back a round, up to full, dying or dead); downed by a weapon (four) it also got 218
  (seen up to 13) and rose OKAY at full HP when that ran out (one rose, fled in panic, was cut down from behind and got
  a new 218 at once); downed by CLARANA's Fireball (two) it got no 218 and lay at full HP to the fight's end: fire
  keeps it down. All down, the game asks CONTINUE BATTLE?: YES lets the counts run; NO ends it won. **224 (ghoul):** a
  hit on a human or half-elf rolls a save ("IS UNAFFECTED") or "IS PARALYZED BY POISON" (effect **52**, dur 10, str 12);
  the next hit "SLAYS HELPLESS ... WITH ONE CRUEL BLOW" (to 0, DYING): MALTIER, BARBARUS, CLARANA (half-elf, held on her
  second hit) and TORNILEE held and slain; STRANILLA (elf, ~8 hits) had no roll at all; LADY ILLIS (paladin, with
  protection from evil 8) saved 7 of 7. The status byte stays OKAY while held. **220 (owlbear):** its second form
  (2D6) shows as "OWL BEAR / HUGS X", seen only after its claws hit (4 of 7 hits, never after a miss, 9); each hug leaves
  **221** on the member (str the member's own combat id, dur 0); after the fight some stayed (BARBARUS four, CLARANA one)
  and went into the save; BARBARUS still took every turn in the next fight. **223 (hell hound):** "BREATHES FIRE" at one
  member every turn it had one in reach (5 of 5, 6 of 6), 7 damage (its level), 3 on a save, a bite besides some
  turns. **219 (efreeti, Coach 53):** fire resistance as Pool's efreeti: a fire spell does 1 less a die, never under its
  dice count, then the save halves. Seen in the nest (the efreeti's whole record, six of them; 219 cleared in RAM on
  three: their effect-list pointer at record+4 set to 0): a Fireball rolls once for every target; 6d6 rolled 20 (the
  members took 20): 219 took 14 and 7 on a save, a cleared one 10 on a save; 5d6 rolled 8: 219 took 5 (8 - 5 = 3, up to
  the dice count 5), a cleared one 8. uapr counts it (0.75 x the dice less a fire spell) and names it. A sword hurt it as
  usual. GAME
  SPEED in a fight (SPEED, SLOWER) keeps each message up longer. uamon names them, uafight's status too (52, 218, 221,
  225, 226); uapr counts 223 and 224 (six ghouls against slot D's party: 30.9 -> 2.5 without TURN; six hell hounds
  13.1 -> 3.2). **uasheet waive** takes a line that appears twice (two like items) with one reason.
- **UNCONSCIOUS and DYING in the save (Coach 47):** in the snake nest TORNILEE was set UNCONSCIOUS (HP 0) and
  STRANILLA DYING (HP -2) in RAM, then the fight was won by uakill: both shared the XP (2,940 / 6: only the dead
  NIVLOC left out), and the save (`saves/c47_down`) held 4 UNCONSCIOUS at name-2 for both, STRANILLA's HP still -2:
  DYING does not outlast the fight. uasheet's DOWN line gates both; HP below 0 now prints negative.
- **Arena walls (wish 1), found (Coach 46, GEO008 10,14's snake nest, the keep's cellar):** the combat map sits behind a
  far pointer (uafight.py's docstring has the offsets): the view's origin, then a terrain index per square (50 x 25);
  CKIT's terrain table gives each index a move cost, 255 = no entry. An indoor arena has diagonal wall bands (indexes
  5 / 4 / 14: 5 is the open half, members stand on it; 4 and 14 refused every step); outdoors trees (44) cost 2 and
  grass 1, so trees don't block (Coach 45's tree step). The tile grid Coach 45 saw is this map, read 24 bytes late.
  `uafight map` marks '#' walls and ':' double cost; `auto` / `step_to` plan round the walls from the first step.
- **A member's status in the save (Coach 46):** the byte at name-2, as in combat (DEAD 6 after a snake's poison, HP 0,
  the can-act byte +286 cleared); `uasheet` prints it.
- **The live edit (Coach 46, uakill):** the Dutiocs fight from slot C: foes marked at load (69 s after the start, the
  walk included) and mid-fight (at a member's menu, then END: CONTINUE BATTLE? at once) both ended in THE PARTY HAS
  WON with XP by the game (2,770 each with all six up). **The side byte is not a foe test while a fight loads:** it read
  1 on five of the party, and the first version marked them DEAD; the monster flag at name-1 (1 on monsters only) now
  gates it.
