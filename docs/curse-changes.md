# Curse of the Azure Bonds: what changed from Pool of Radiance

Main's queue item (Methods 10, 2026-11-28 12:44; the board's Queues, "From 2 Dec" (2)): Talonius' Pool and Curse
rebuilds compared routine by routine (`~/gbr/refs/talonius/`, the v1.3 tags; **read only, copy nothing**: no code, no
tables, our own words; every rule checked in DOSBox before ours relies on it, CLAUDE.md). This file is Curse's queue and
coverage checklist: each routine read gets its line under "Read" (what Curse does differently and what ours must change,
or "as Pool"), and the checklist below shrinks as it goes.

## How the checklist was made (main chat 167, 2026-11-29)

A first, mechanical pass (lab `data/c167/cc/`: `rcmp.py` lists each unit's procedures and functions in both rebuilds
and compares their bodies with comments and blank space dropped, `rcmp.tsv`; `mkdoc.py` writes the list below). 1,118
routines by name: 23 alike in text, 531 in both but changed, 355 only in Curse, 209 only in Pool. The two rebuilds are
written separately, so "changed" often means rewritten, not a different rule, and many "new" and "gone" names are the
same routine renamed (above all the effect handlers in `effhndlr` and the spells in `magic`). Read in this order: the
units the main path runs first (the ECL machine, the camp, the character rules, combat), then the rest.

## Read

Each line: the routine read (Pool's name / Curse's), what Curse does differently, what ours must change, or "as Pool".
Not yet checked in DOSBox unless it says so.

**eclvm** (main chat 168, 2026-11-30; every routine; the later lines from a reading agent, spot-checked: CLOCK, ROB)
- *The script memory's named cells move* (the rebuilds' address tables): Pool's 0x49xx block sits at 0x4Bxx in Curse
  (+0x200: the 3D-view flag 0x49E6 -> 0x4BE6, no-automap 0x49FB -> 0x4BFB) and Pool's 0x6Dxx-0x6Exx at 0x7Exx-0x7Fxx
  (+0x1100: the approach distance 0x6DC1 -> 0x7EC1, the move lock's neighbours 0x6DCA / 0x6DCB, the training mask
  0x6DA8 -> 0x7EA8, the party size 0x6E3E -> 0x7F3E). Ours: every address `ecl_vm.gd` and `main.gd` name becomes the
  game's (a table per game, not constants). New in Curse's table: the previous script id 0x4BF2, game won 0x4CFD.
- *Dispatch* (ExecNextEclCmd / DispatchEclCommand): Pool's 0x00-0x3D as before; Curse adds 0x3E DUMP, 0x3F FIND
  SPECIAL, 0x40 DESTROY ITEMS (ours decodes all three already, from the format notes, as NPC_REMOVE, HAS_EFFECT,
  DESTROY_ITEM).
- *0x3E DUMP* (EclDump): removes the current member whatever the NPC flag; the member before becomes current (the next
  one when it was the first), and is kept as the one to restore; the party list is redrawn. Ours removes an NPC only and
  keeps the index: must follow Curse.
- *0x3F FIND SPECIAL* (EclFindSpecial): equal when the current member has the effect, else not equal. As ours.
- *0x40 DESTROY ITEMS* (EclDestroyItems): every member loses the items of the type, then each record is worked out
  again (RecalcStats: the cached load, movement, THAC0, AC). Ours drops the items only: add `refresh_load_word()` for
  each member.
- *0x3C* (EclProtection): Pool prints a rune text (PRINT_RUNES in ours); Curse asks the copy-protection question and
  redraws the screen. Ours: Curse's opcode is a different routine (whether ours asks anything is a design question).
- *PROGRAM* (EclProgram): 0, 8 and 9 as Pool (the main menu, the win, camp); Curse's 8 also marks the game won (0x4CFD =
  255), opens training to every class (the mask 0xFF), heals and revives the whole party (HP to max, status okay,
  enabled), runs the main menu, asks "YOU'VE WON. SAVE BEFORE QUITTING?" and quits; new 3: the party defeated, the
  script ends. Ours: Curse's 8 and 3.
- *COMBAT* (EclCombat): as Pool but for Curse's overlay loading (the shop, temple, treasure and fight units primed
  around each; the overland picture reloaded after a fight on the map). As Pool for ours.
- *EXIT* (EclExit): as Pool.
- *After a script switch* (NewEclDone): Curse has no wilderness scripts (Pool's 25-27 set the location type there, and
  26 runs the Yarash ending check); when the entry didn't switch again it stores the script id as the previous script
  (0x4BF2); it runs entries 5, 1 and 2 as Pool (Pool's 2 is the search entry); each switch frees the picture and its
  animation first. Ours: the previous-script cell; no wilderness types for Curse.
- As Pool (renames, Curse's overlay loading or a trace line only): the script runner (CallEclScript), AND / OR,
  APPROACH, COMPARE, FIND ITEM, GET TABLE, GOTO, the IFs, INPUT NUMBER / STRING, LOAD MONSTER (at most 63, a count of 0
  loads 1), ON GOTO / GOSUB, PARLAY, PARTY SURPRISE, PRINT, PRINT RETURN, RANDOM, SAVE, SAVE TABLE, SETUP MONSTER,
  SPRITE OFF, VERTICAL MENU, WHO, CLEAR MONSTERS, entering camp, the write into the character cells.
- *0x34 CLOCK* (EclClock): **two operands in Curse** (an amount and a time unit), one in Pool (which read an unset byte
  for its variable). Ours' opcode table gives 0x34 one operand: for Curse every script after a CLOCK would decode
  wrongly. The table's arities become per game. Checked in the rebuild twice (main chat 168); DOSBox first.
- *DIVIDE* (EclArith / EclArithmetic): Curse also stores the remainder at 0x7F3F. Ours: that write for Curse.
- *RETURN* (EclReturn): with an empty GOSUB stack Curse runs EXIT (the stack cleared, the text cursor reset); Pool only
  stepped past it. Ours: Curse's goes through EXIT.
- *ADD NPC* (EclAddNpc): Curse drops Pool's rule that monster 24 joins hostile. Ours has no such rule: as Pool.
- *LOAD CHARACTER* (EclLoadChar / EclLoadCharacter): an index past the party's end raises a "not found" flag; the next
  read of the character cell at offset 0x100 gives 0 once and clears it (else 1 for an enabled member, 0x80 not).
  Ours: the flag and the one-shot read.
- *CHECK PARTY* (EclCheckParty): keys are the address less 0x7FFF; Curse covers all eight thief skills (offsets
  0xA5-0xAC: 0x80A4-0x80AB), Pool only one (0x6BA7); the movement key is 0x9F (not sure: the cells' movement sits at
  0x11B; maybe the original's slip). Ours: `_party_check` takes Curse's keys and record layout.
- *PARTY STRENGTH* (EclPartyStr / EclPartyStrength): magic-user and cleric levels count the earlier class's levels too
  when that class is active (dual class). Ours: `party_strength()` for Curse.
- *DAMAGE* (EclDamage): new bit 0x10, the full damage even on a made save (all three save paths). Ours: the bit for
  Curse (Pool's DAMAGE never sets it).
- *ROB* (EclRob): the item chance is argument 3 in Curse (Pool used argument 2, the money's percentage, for both;
  checked). Ours: `_rob` reads the third for Curse.
- *SPELL 0x3B* (EclSpell): Pool's broken search fixed: each member in turn, memorized slots 1-101 from 1 each time;
  writes the slot and the member's index from 0; none found: slot 255 and the last member's index. Ours' Pool
  emulation stays Pool's; Curse's is the plain search.
- *SURPRISE 0x23* (EclSurprise): the same dice, but Curse writes the result outside the script banks (0x02CB), so the
  surprise cell 0x7ECB is never set by it (per the rebuild; DOSBox first).
- *CLEAR BOX 0x3D* (EclClearBox): Curse redraws the view frame, the party list and the place line, puts back the
  picture's first frame and marks the box cleared (EXIT unmarks it); Pool only blanked the view for 0x3C's text.
  Ours: a Curse branch.
- *CALL 0x2D* (EclCall): the refresh key is 0x2E10 (Pool 0x2C90; Curse also reads the wall ahead again), the sound key
  0xB200 (Pool 0xBA03; an unknown sound plays the footstep); the duels, the step ahead (0xC01E) and the wall read
  (0xC018) as Pool; new 0x6803: the picture's next animation frame (wrapping), then a pause. Ours: those keys for Curse.
- *PICTURE* (EclPicture): ids from 120 (0x78) are full-screen pictures; others an animation, or a portrait when the head
  cell 0x7EE1 is set; no window frame outdoors. Ours: the full-screen path.
- *LOAD FILES / PIECES* (EclLoadFiles): outdoors (0x4BE6 = 0) with argument 3 not 0xFF Curse loads the overland picture
  0x79 (unless the village picture 80 is up), where Pool loaded its wilderness tiles; slots 1 and 3 load only when not
  0xFF. Ours: Pool's wilderness test stays Pool's; Curse's overland picture.
- *NEW ECL* (EclNewEcl): no check that the file exists; "files loaded" kept; the encounter flags cleared. Ours: keep
  files-loaded for Curse.
- *ENCOUNTER MENU* (EclEncounter): outdoors the message window isn't cleared between rounds and the picture isn't
  animated (nor under the village picture); the rules as Pool. Ours: the outdoor drawing.
- *HORIZONTAL MENU* (EclHMenu): the one-choice prompt Curse rewrites reads "PRESS BUTTON OR RETURN TO CONTINUE." (the
  full stop). Ours: Curse's words.
- *TREASURE* (EclTreasure): the random item's dice change: a second roll of 48-49 gives item 59; the 91-98 branch rolls
  d15 (1-9: 71, 10: 84, 11-15: 79); a first roll of 99-100 gives 59; the rest as Pool. Ours: a Curse table in the
  treasure maker (content).
- *The game loop* (GameLoop): with the previous-script cell 0 Curse starts script 1; the demo runs script 82; the
  overland screen whenever 0x4BE6 = 0 (Pool: its three wilderness scripts only); a load doesn't reload the script; the
  footstep cells 0x4BF0 / 0x4BF1. Ours: the start and load paths for Curse.
- *Worth a DOSBox look first:* CLOCK's two operands; SURPRISE leaving 0x7ECB alone; CHECK PARTY's movement key; CALL
  0x2E10 / 0x6803 on the first maps; the overland picture and full-screen ids.

**camp** (main chat 168; from the rebuilds, not yet seen in DOSBox)
- *The camp menu* (CampMainMenu): SAVE VIEW MAGIC REST ALTER FIX EXIT, FIX always there (checked in the rebuild); the
  prompt "CAMP:" with no space; the loaded picture noted at camp and reloaded on leaving when its file starts "PIC";
  the shared menu highlight reset before VIEW, MAGIC, REST and ALTER. Ours: FIX on for Curse (Pool's is a setting);
  the highlight reset.
- *FIX* (Curse's camp fix): nothing unless someone is short of HP. It first rolls every cure an okay member has
  memorized (Cure Light 1d8, Serious 2d8+1, Critical 3d8+3; the spells stay). The rest: per okay member 240 minutes with
  first-level cleric slots, 360 with fourth- or fifth-level ones, plus 15 / 60 / 75 a slot of those levels; the longest
  member's. A heal budget (27 a member with first-level slots, plus 78 with fifth-level or 34 with fourth-level) shortens
  the rest by the whole ratio when the party is short of fewer HP. Quirks: the budget's start isn't set (not sure); a
  member not okay repeats the previous member's times. No rest menu, no countdown, no key stops it, but it can be
  interrupted, heals 1 HP a day and memorizes as REST does. Uninterrupted: each slot rolls again (1d8 / 2d8+1 / 3d8+3)
  and the total heals the party in order to each maximum, the clock put back; interrupted: nobody healed, not even by
  the first rolls. Ours (Pool's QoL FIX): first-level slots and Cure Light only, skips members not okay, shows the rest
  display: Curse's rules to follow.
- *REST* (CampRestMenu / RestForSpellPrep, gametime's rest): the time as Pool (4 or 6 hours plus 15 minutes a spell
  level); the menu "REST DAYS HOURS MINS ADD SUBTRACT EXIT" (D, A, S) for Pool's "REST DAYS HOURS MINS INC DEC EXIT"
  (Y, I, D) with single spaces; the interruption "YOUR REPOSE IS SUDDENLY INTERRUPTED!" (Pool: "THE PARTY IS RUDELY
  INTERRUPTED!"); healing as Pool (1 HP a day); Pool's preparation timer wraps below 0, Curse's stops at 0 (no 256-step
  pause after a spent scroll). Ours: the words, keys and columns per game; the wrap Pool's only.
- *Memorized spells and slots*: Pool 21 memorized, 2 classes x 3 levels; Curse 84, 3 classes (cleric, druid,
  magic-user) x 5 levels; the rules as Pool. Ours: `party_member.gd`'s 21 and `spell_slots` per game.
- *MEMORIZE's slot lines* (DisplaySpellSlots): five levels a class and a druid line between the cleric's and the
  magic-user's. Ours: the same.
- *DISPLAY* (CampDisplayMenu): new labels for the same effect numbers (4 Dispel Evil, 7 Faerie Fire, 27 Fumbling, 31
  Helpless, 35 Confused, 44 Cause Disease, 50 / 54 Hot / Cold Fire Shield, 55 Poisoned, 59 Regenerating, 61 Fire
  Resistance, 63 Minor Globe of Invulnerability, 68, 69, 71, 72, 73, 77, 89); effect 13 named by spell searches spells
  1-56 only (Curse has 100: later ones show "FUNKY--n"). Ours: DISPLAY's names as content.
- *ALTER's PICS* (CampAlterMenu): Pool's "MONSTERS ON/OFF PORTRAITS ON/OFF EXIT" (M, P) becomes "PICS ON ANIMATION
  ON/OFF EXIT" (P, A; with pics off only "PICS OFF EXIT"); ICON opens Curse's portrait editor. Ours: the toggles and
  ICON per game.
- *CAST from camp* (NoncombatCastMenu): the list keeps its highlight after a cast (Pool goes back to the start); no
  frame round the message area. Ours: keep the highlight for Curse.
- As Pool: MAGIC's menu, DROP, SPEED, ORDER (SELECT EXIT / PLACE EXIT) and its moves, the spell-activity tests and
  resets, and gametime's memorize and scribe ends.

## Checklist by unit (first pass; units with the most to read first)

Counts only: the routines' names stay in the lab (`data/c167/cc/units.md`, `rcmp.tsv`), as the reconstructions' own
identifiers aren't carried into this repo; a line under "Read" names the routine it read as a reference, as our code's
comments do.

- **effhndlr** (126 in Pool, 131 in Curse): 0 alike in text, 45 changed, 86 new, 81 gone.
- **magic** (73 in Pool, 116 in Curse): 0 alike in text, 18 changed, 98 new, 55 gone.
- **eclvm** (55 in Pool, 59 in Curse; **read**, main chat 168): 3 alike in text, 42 changed, 14 new, 10 gone.
- **charhlp** (51 in Pool, 52 in Curse): 0 alike in text, 41 changed, 11 new, 10 gone.
- **cbtacts** (38 in Pool, 44 in Curse): 0 alike in text, 21 changed, 23 new, 17 gone.
- **camp** (22 in Pool, 30 in Curse; **read**, main chat 168): 0 alike in text, 20 changed, 10 new, 2 gone.
- **eclmenu** (32 in Pool, 33 in Curse): 2 alike in text, 29 changed, 2 new, 1 gone.
- **fxengine** (23 in Pool, 29 in Curse): 1 alike in text, 21 changed, 7 new, 1 gone.
- **viewchar** (20 in Pool, 27 in Curse): 0 alike in text, 20 changed, 7 new, 0 gone.
- **combatst** (22 in Pool, 24 in Curse): 1 alike in text, 18 changed, 5 new, 3 gone.
- **blit** (19 in Pool, 30 in Curse): 5 alike in text, 14 changed, 11 new, 0 gone.
- **cbtmap** (22 in Pool, 23 in Curse): 1 alike in text, 21 changed, 1 new, 0 gone.
- **money** (21 in Pool, 22 in Curse): 0 alike in text, 21 changed, 1 new, 0 gone.
- **textrend** (19 in Pool, 22 in Curse): 1 alike in text, 17 changed, 4 new, 1 gone.
- **chargen** (18 in Pool, 19 in Curse): 0 alike in text, 16 changed, 3 new, 2 gone.
- **saveload** (13 in Pool, 19 in Curse): 0 alike in text, 11 changed, 8 new, 2 gone.
- **menucore** (19 in Pool, 20 in Curse): 1 alike in text, 18 changed, 1 new, 0 gone.
- **daxio** (17 in Pool, 19 in Curse): 3 alike in text, 13 changed, 3 new, 1 gone.
- **combatai** (14 in Pool, 15 in Curse): 0 alike in text, 13 changed, 2 new, 1 gone.
- **classcal** (4 in Pool, 13 in Curse): 0 alike in text, 2 changed, 11 new, 2 gone.
- **gametime** (14 in Pool, 15 in Curse): 0 alike in text, 14 changed, 1 new, 0 gone.
- **combat** (13 in Pool, 13 in Curse): 0 alike in text, 12 changed, 1 new, 1 gone.
- **explore** (13 in Pool, 13 in Curse): 0 alike in text, 12 changed, 1 new, 1 gone.
- **view3d** (12 in Pool, 12 in Curse): 0 alike in text, 11 changed, 1 new, 1 gone.
- **postcbt** (11 in Pool, 12 in Curse): 0 alike in text, 11 changed, 1 new, 0 gone.
- **temple** (11 in Pool, 12 in Curse): 0 alike in text, 11 changed, 1 new, 0 gone.
- **ending** (3 in Pool, 10 in Curse): 0 alike in text, 2 changed, 8 new, 1 gone.
- **sounddrv** (10 in Pool, 8 in Curse): 2 alike in text, 3 changed, 3 new, 5 gone.
- **border** (3 in Pool, 8 in Curse): 0 alike in text, 1 changed, 7 new, 2 gone.
- **portrait** (9 in Pool, 11 in Curse): 2 alike in text, 6 changed, 3 new, 1 gone.
- **mapview** (5 in Pool, 5 in Curse): 0 alike in text, 1 changed, 4 new, 4 gone.
- **pathing** (7 in Pool, 8 in Curse): 1 alike in text, 6 changed, 1 new, 0 gone.
- **maptiles** (5 in Pool, 6 in Curse): 0 alike in text, 5 changed, 1 new, 0 gone.
- **gameio** (4 in Pool, 5 in Curse): 0 alike in text, 4 changed, 1 new, 0 gone.
- **shop** (4 in Pool, 5 in Curse): 0 alike in text, 4 changed, 1 new, 0 gone.
- **gameinit** (1 in Pool, 3 in Curse): 0 alike in text, 0 changed, 3 new, 1 gone.
- **mapcurs** (0 in Pool, 4 in Curse): 0 alike in text, 0 changed, 4 new, 0 gone.
- **intro** (3 in Pool, 3 in Curse): 0 alike in text, 3 changed, 0 new, 0 gone.
- **sym8x8** (2 in Pool, 3 in Curse): 0 alike in text, 2 changed, 1 new, 0 gone.
- **copyprot** (1 in Pool, 2 in Curse): 0 alike in text, 1 changed, 1 new, 0 gone.
- **ecltrace** (0 in Pool, 2 in Curse): 0 alike in text, 0 changed, 2 new, 0 gone.
- **wilds** (2 in Pool, 0 in Curse): 0 alike in text, 0 changed, 0 new, 2 gone.
- **debug** (1 in Pool, 0 in Curse): 0 alike in text, 0 changed, 0 new, 1 gone.
- **gameboot** (0 in Pool, 1 in Curse): 0 alike in text, 0 changed, 1 new, 0 gone.
- **heaperr** (1 in Pool, 1 in Curse): 0 alike in text, 1 changed, 0 new, 0 gone.
