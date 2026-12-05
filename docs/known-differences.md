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
- (Fixed, main chat 188: Curse's icon editor by its own look and SAVE <NAME>? over the icon page; the editor's three pages equal DOSBox's cell for cell. Not yet seen in DOSBox: the colour list with FACE, built from Talonius' Curse chargen.pas CustomizePortrait.)
- HUMAN CHANGE CLASSES (Curse's hall): the change and the earlier class counting again at TRAIN are built (main chats 185-186, checks 689-690). Input; new area; docs/curse-changes.md "chargen". (QUIT's "GAME NOT SAVED.  QUIT ANYWAY?": fixed, main chat 188, check 697.)
- Curse's load (main chat 187, decided): the original works RecalcClassStats, the attack level (+0xDD) and the load out again as a party loads; ours keeps the saved bytes (equal in an honest save; a poked or hand-made record differs). TRAIN's no fee right after the win (the session's flag) not built. Game state; new area; docs/curse-changes.md "classcal", "chargen".
- The import's Strength slip (original-bugs C2; Player 115 saw it in play: ALWYN's sheet read STR 50 after readying an Ioun Stone): ours writes the slipped permanent byte as the original (the saved bytes equal), but never works the score out again from it (ours keeps Pool's way, scripts/game/strength.gd: the effect remembers the strength to go back to; Curse's RecalcAbility works it out from the permanent bytes), so the slip never shows in play, with the switch on too; the Ioun Stone Pale Blue (special 0x88) changes nothing in ours yet (item powers). Game state; new area.
- ADD, HILLSFAR (built, main chat 190: the three paths, checks 699-703, each joined record equal DOSBox's byte for byte, heap pointers aside). Left: an overloaded member's platinum that doesn't fit goes to the pool in the original ("OVERLOADED.  MONEY WILL BE PUT IN POOL.", ours shows the line); ours drops it, and where that pool money turns up later (the next treasure?) is not looked at. A .HIL whose name matches a .GUY or .CHA stored under another file name makes the original ask for the disk (it opens the .HIL's own base name); ours does nothing. Game state; new area.
- Highlights: Curse draws the highlighted word and list line in inverse (black on white); ours does it on the bottom-line menus and ADD's list (main chat 183), the temple's cures (184), the camp's spell lists (185), the icon editor and VIEW's items (188, each equal DOSBox's cell for cell); the shop's BUY list (189: no title, 22 lines from row 1, the first item lit; equal DOSBox's cell for cell), the treasure's LOOT list and its won page's PRESS line (189: no title, 22 lines from row 1, the lit line inverse; equal DOSBox's cell for cell). Still as Pool's: lists not yet seen (the coin page's SELECT TYPE OF COIN list). Display; docs/curse-changes.md "menucore".
- (Fixed, main chats 191-192: an overland save loads into ECL1's waiting menu, the map's picture and cursor, a journey, the village screen (checks 704-705); a fight on the map gets Curse's wilderness field and the overland picture comes back after it; a script's write to 0x4BE6 keeps the screen until a redraw; Enter takes a script menu's lit word; the Pit's 3D area entered from the map and left again (checks 707-708); the green-robed group's menu on a journey (check 709); Zhentil Keep entered from the map and left again (checks 710-711, main chat 193).) Curse's overland: the rest seen equal (no figure off the 3D view; ENCOUNTER MENU unused there).
- (Fixed, main chat 194, checks 712-718: the sky colours, the old view kept through a 3D arrival's init, Hap's walls, the figure's picture under the same head and in the encounter menu, the hall's menu highlight, the temple's highlight and Enter (719); each seen in DOSBox.) Pool's hall (main chat 197, DOSBox, check 333's start): AREA is lit after BEGIN ADVENTURING; the hall's YES before it lights the first word anyway, so the list's own reset can't show in Pool.
- A fight on Curse's overland (the Zhentil patrol on the TRAIL to Yulash, lab check 706, unsealed): the field, the first menu and the screens after equal DOSBox's; the terrain step costs and the field's own walk and sight rules are built (main chat 193) and the fight follows the original's dice for 3559 draws, then parts: a fighter's arrow at FAELAR hits his rear AC in the original (Curse's facing after a blow: the struck figure turns only on the first blow since its turn, toward the striker only on the view: docs/curse-changes.md "Facing after a blow"; ours turns it on the first two, as Pool). Combat's. Game state; Curse's main path.
- Curse's combat frame in a live fight: 30 knot cells of the rope (columns 0, 22, 39; rows 0, 22) draw their shading dark grey where DOSBox (and ours' probe_cframe) draw black (the patrol's fight, main chat 192). Display; Combat's file.
- (Fixed, main chat 192: CLEAR BOX (0x3D) in Curse blanks the view inside its frame until an op redraws it or the script stops; DOSBox, Yulash's first entry. And the 3D view's backdrop pictures: the cobbled ground, the sun, the north sky.)
- The slug's fight in the Pit (ECL3.18, 12,10; main chat 197, frames only): the original opens on DURGIN's turn, ours on a cultist's cast, the field a column over. Display and game state (the order); Curse's main path; Combat's (board Requests).
- (Fixed, main chat 197, checks 725-732: ADD_NPC's portrait, PARLAY's column, the encounter menu's text kept, Curse's CLEAR_BOX roster, and the printer per PRINT, which Pool shares: 5:4's records text one column in, seen in Pool's DOSBox.)
