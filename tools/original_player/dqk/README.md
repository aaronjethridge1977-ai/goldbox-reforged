# The Dark Queen of Krynn: the Player's tools (Player 470)

Lab copies run from `~/gbr/player_lab/p470` (paths inside point there; DOSBox on :97, `p470/boot.sh SLOT`).

- `dqedit.py IN OUT [--set OFF=VAL] [--var ADDR=VAL] [--xp "NAME=+N"] [--xpall +N]`: the save editor. A DQK save is one
  plain file `SAVGAM<x>.QSV` (7965 bytes) + `VAULT<x>.DAT`. **XP: 4 bytes LE, 36 bytes before the member's name**
  (records are variable length: find the name). **An area script variable [ADDR] is save byte ADDR - 1.**
  The game gives a 10% prime-requisite bonus (3157 -> 3472): add what the game would give each member.
- `glbecl.py dis ECL.GLB BLOCK`: tools/ecl.py over DQK's HLIB archive (partial decode: see its docstring). Find a
  fight's block by its text (any 6-bit text scan; Caergoth is block 3), read what the event writes on a win.
- `ftest.sh TAG [dqedit args]`: test an edit: slot I = the pre-fight save edited, boot, journal word, walk, grab.
- `jw.py [--dry]`: answers the journal-word box at BEGIN ADVENTURING (heading line in Journal.pdf, word number by
  `fonread.py`, which matches the game's GAME.FON glyphs: tesseract can't read the magenta digits).
- `go.py FACING MOVES`: walk by compass letters, reads x,y (fonread) and any text; stops on a menu change or a wall.

**A skip by edit (card 17):** read the event in the block (glbecl), set its vars to what a win writes (`--var`), add the
XP (`--xp`, the per-member share the win would give; the fight's XP isn't in the script: estimate it from the
monsters or a won save), test with ftest.sh (the fight must not come; a control without the edit must bring it).

**Caergoth's dragons (block 3, seen):** on-move counts steps in [00A1] while [00A0] = 1; step 3 the omen (8B0C),
step 6 the dragons (8B54, writes [001B] = 99). A win leaves [00A0] 0, [00A1] 6, [001B] 99 (bytes 159, 160, 26);
3157 XP each (3472 with the bonus).
