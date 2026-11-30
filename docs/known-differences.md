# Known differences from the original (Pool of Radiance)

Started 2026-11-28 by the Lead (Jeremy, Gold Box Methods 10, 10:26). The sign-off build is 0.1.9, by Tue 1 Dec. Every difference from DOS Pool of Radiance that a lane has found and not fixed by then gets **one line** here. The 0.1.9 release notes link to this file.

Each line gives what differs; where it shows (area and script, or the screen); its kind (**game state / input / display / text timing**); main path or new area; and the source (the run that found it, the board entry or the lab folder). Fix an item and you remove its line in the same push. Not listed here: the original's bugs we fix by default (docs/original-bugs.md; SETTINGS ORIGINAL'S BUGS), and QoL additions.

Every lane adds its own lines. Main keeps the file tidy for the release.

## Game state

- The move lock (ECL 0x6DC9, 255 = the step is refused): the original clears it as it refuses the step and at every walking menu, ours before the next step, so a save made after a refused step holds 255 in ours, 0 in the original. No script reads it; play is the same. Any 3D area. Game state (the saved image only), main path. Main chat 166, docs/diff-checks.md "Chat 166" (the bank sweep).
- The record's derived bytes: the original stores the attack level (+0x6B), thief skills (+0x77-0x7E), the fight's order number (+0xBF), the item count (+0xC7), hands readied (+0x100), the save bonus (+0x101) and attacks this round (+0x113) as it works a character out; ours works them out when used and leaves the bytes as loaded. MODIFY's KEEP sets the NPC treasure share (+0x85) to 1 in the original, 0 in ours (it counts only for an NPC at the treasure split). An item's name text (item bytes 0-40) is a cached string in the original (a trailing space, an old count), blank or built from the name words in ours. Play is the same. Game state (the saved image only), main path. Main chat 167, docs/diff-checks.md "Chat 167" (the record sweep).
- The approach distance and the training hall's class mask (ECL 0x6DC1, 0x6DA8): ours zeroes them after an encounter or a training where the original keeps the last value; both are set again before each use. Game state (the saved image only), main path. Main chat 166, the bank sweep.
- An item spent by USE in a fight (a scroll's last spell, a wand's or potion's last charge): the original works the user's record out again at once (Talonius' Pool v1.3 ItemsMenu: RecalcStats after every item action), ours at the member's next turn, so a fight that ends first leaves ours' cached load (+0x102) with the item's weight (LIRA's FIREBALL scroll: 1929, the original 1879) and the cached movement (+0x11C) to match. Game state (the encounter menu's FLEE and the party survey read the cached movement), main path. Main chat 168, check 623 (held); a ready edit for Combat on the board (2026-11-30).

## Input

None known.

## Display

None known.

## Text timing

- A computer-run caster's spell that finds nothing to aim at: the original shows SPELL:<name> on row 23 for a time that varies (0.46 s for CEDRIC's begun HOLD PERSON early in check 526's fight, 0.12 s for ELWEN's late, 0.04 s for LIRA's weighed SLEEP; likely with how many figures its aim looks through); ours shows it 0.46 s for a begun spell and 0.04 s for a weighed one. Fights, row 23. Text timing, new area. Source: Combat Chat 71 (lab combat71/README.txt section 2; o70a f472, f1446, f1450).
