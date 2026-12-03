# Known differences from the original (Pool of Radiance)

Started 2026-11-28 by the Lead (Jeremy, Gold Box Methods 10, 10:26). The sign-off build is 0.1.9, by Tue 1 Dec. Every difference from DOS Pool of Radiance that a lane has found and not fixed by then gets **one line** here. The 0.1.9 release notes link to this file.

Each line gives what differs; where it shows (area and script, or the screen); its kind (**game state / input / display / text timing**); main path or new area; and the source (the run that found it, the board entry or the lab folder). Fix an item and you remove its line in the same push. Not listed here: the original's bugs we fix by default (docs/original-bugs.md; SETTINGS ORIGINAL'S BUGS), and QoL additions.

Every lane adds its own lines. Main keeps the file tidy for the release.

## Game state

- The move lock (ECL 0x6DC9, 255 = the step is refused): the original clears it as it refuses the step and at every walking menu, ours before the next step, so a save made after a refused step holds 255 in ours, 0 in the original. No script reads it; play is the same. Any 3D area. Game state (the saved image only), main path. Main chat 166, docs/diff-checks.md "Chat 166" (the bank sweep).
- The record's derived bytes: the original stores the attack level (+0x6B), thief skills (+0x77-0x7E), the fight's order number (+0xBF), the item count (+0xC7), hands readied (+0x100), the save bonus (+0x101) and attacks this round (+0x113) as it works a character out; ours works them out when used and leaves the bytes as loaded. An item's name text (item bytes 0-40) is a cached string in the original (a trailing space, an old count), blank or built from the name words in ours. Play is the same. Game state (the saved image only), main path. Main chat 167, docs/diff-checks.md "Chat 167" (the record sweep).
- The approach distance and the training hall's class mask (ECL 0x6DC1, 0x6DA8): ours zeroes them after an encounter or a training where the original keeps the last value; both are set again before each use. Game state (the saved image only), main path. Main chat 166, the bank sweep.

## Input

None known.

## Display

None known.

## Text timing

- A computer-run caster's spell that finds nothing to aim at: the original shows SPELL:<name> on row 23 for a time that varies (0.46 s for CEDRIC's begun HOLD PERSON early in check 526's fight, 0.12 s for ELWEN's late, 0.04 s for LIRA's weighed SLEEP; likely with how many figures its aim looks through); ours shows it 0.46 s for a begun spell and 0.04 s for a weighed one. Fights, row 23. Text timing, new area. Source: Combat Chat 71 (lab combat71/README.txt section 2; o70a f472, f1446, f1450).

## Curse of the Azure Bonds (in progress; not released)

Kept apart from Pool's list: Curse is being built (main chat 182 on). Lines for differences found and not yet fixed.

- The Pool import's records (main chat 183: the load-time work done, checked on Player 89's DOSBox import): the original's record holds two heap pointers (+0xF2 the effects list, +0x189 the next member) that ours writes as 0; the original never reads them back (LoadChar sets both anew). Files only, no game state; new area.
- A new character in Curse: the original asks "SAVE <NAME>? " after the portrait and writes <NAME>.GUY (not into the party); ours writes the .GUY (the overwrite question as REMOVE's, main chat 184) without asking. DROP in Curse prints "YOU DUMP <NAME> OUT BACK" / "<NAME> BIDS YOU FAREWELL" (or "... BREATHES A SIGH OF RELIEF" on NO); ours prints nothing. Input and text; new area; Talonius' Curse chargen.pas (read only), not yet seen in DOSBox.
- HUMAN CHANGE CLASSES (Curse's hall): ours shows the item as the original (main chat 184) but H does nothing yet (the class change not built). The party menu's QUIT in Curse asks "GAME NOT SAVED.  QUIT ANYWAY?" after an unsaved change; ours doesn't. Input; new area; docs/curse-changes.md "chargen".
- ADD, HILLSFAR: Curse lists the save folder's .HIL files (188 bytes) and merges or makes the character; ours lists them, but ADD on one does nothing (the Hillsfar import not built). Game state; new area; main chat 183.
- Highlights: Curse draws the highlighted word and list line in inverse (black on white); ours does it on the bottom-line menus and ADD's list (main chat 183), the other lists still as Pool's (white on black). Display; docs/curse-changes.md "menucore".
- CLEAR BOX (0x3D): Curse redraws the frame, the party list and the place line and puts the picture's first frame back; ours does nothing. Display; ECL2 block 4 (before NEW_ECL 80) and ECL3 block 16; docs/curse-changes.md "eclvm".
- The temple's (and shop's) screen in Curse: the original shows the priest's head-and-body portrait (Portrait.LoadPortraitBufs from the script's portrait ids) and the place line on row 15 (Talonius' Curse charhlp.pas DisplayNoncombatInterface, read only; DOSBox twice, main chat 184: lab data/c184/tmp1/t01.png, ck11/m01.png); ours shows the last 3D view and no place line. Display; new area (Curse's towns).
