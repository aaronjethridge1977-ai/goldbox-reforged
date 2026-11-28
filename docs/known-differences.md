# Known differences from the original (Pool of Radiance)

Started 2026-11-28 by the Lead (Jeremy, Gold Box Methods 10, 10:26). The sign-off build is 0.1.9, by Tue 1 Dec. Every difference from DOS Pool of Radiance that a lane has found and not fixed by then gets **one line** here. The 0.1.9 release notes link to this file.

Each line gives what differs; where it shows (area and script, or the screen); its kind (**game state / input / display / text timing**); main path or new area; and the source (the run that found it, the board entry or the lab folder). Fix an item and you remove its line in the same push. Not listed here: the original's bugs we fix by default (docs/original-bugs.md; SETTINGS ORIGINAL'S BUGS), and QoL additions.

Every lane adds its own lines. Main keeps the file tidy for the release.

## Game state

## Input

- **Alt-M / Alt-Q at the fight's DONE and AIM: menus** pick QUIT / MANUAL in ours; the original drops every extended key there (only the main menu takes Alt-Q / R / X / M). Any fight; input; main path; main chat 162 (check 613; ready edit to Combat, `~/gbr/lab/data/c162/fightkeys.patch`).
- **Space in a fight's MOVE** leaves MOVE in ours; the original's MOVE loop ignores it (only Esc and Enter end it). Any fight; input; main path; main chat 162 (check 614; same patch).
- **Enter / Shift+F1 at the aim cursor with no target** do nothing in ours; the original ends the cursor and goes back to AIM: (as EXIT); F9 is CENTER there. Any fight; input; main path; main chat 162 (check 615; same patch).
- **F10 at the treasure's menu** does nothing in ours; the original casts DETECT where it is offered (scan code 0x44 = D). After a fight with items, a Detect Magic memorized; input; main path; main chat 162 (check 617; `f10.patch`).
- **Esc at a script's WHO** (e.g. WHO WILL GAMBLE?) does nothing in ours; the original un-lights the member and Enter then goes on with no member (a nil record: YOU HAVE 174 PP.). 3:0's tavern and every WHO; input; main path (rare); main chat 162 (board: to the Lead).

## Display

- **A fight's SPEED** shows SLOWER FASTER EXIT at speed 0 and 9 in ours; the original drops the word that can't move (GAMESPEED (0) : SLOWER EXIT). DONE, SPEED; display; main path; main chat 162 (same patch as check 613).
- **CAN MEMORIZE's count with ORIGINAL'S BUGS on** shows a wrapped count in full ("255") in ours; the original prints its first two characters ("25"). Camp, MEMORIZE after a level drain; display; main path; main chat 162 (bug 27, check 618; to Combat).

## Text timing

- A computer-run caster's spell that finds nothing to aim at: the original shows SPELL:<name> on row 23 for a time that varies (0.46 s for CEDRIC's begun HOLD PERSON early in check 526's fight, 0.12 s for ELWEN's late, 0.04 s for LIRA's weighed SLEEP; likely with how many figures its aim looks through); ours shows it 0.46 s for a begun spell and 0.04 s for a weighed one. Fights, row 23. Text timing, new area. Source: Combat Chat 71 (lab combat71/README.txt section 2; o70a f472, f1446, f1450).
