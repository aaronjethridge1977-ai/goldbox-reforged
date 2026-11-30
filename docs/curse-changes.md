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

(none yet)

## Checklist by unit (first pass; units with the most to read first)

Counts only: the routines' names stay in the lab (`data/c167/cc/units.md`, `rcmp.tsv`), as the reconstructions' own
identifiers aren't carried into this repo; a line under "Read" names the routine it read as a reference, as our code's
comments do.

- **effhndlr** (126 in Pool, 131 in Curse): 0 alike in text, 45 changed, 86 new, 81 gone.
- **magic** (73 in Pool, 116 in Curse): 0 alike in text, 18 changed, 98 new, 55 gone.
- **eclvm** (55 in Pool, 59 in Curse): 3 alike in text, 42 changed, 14 new, 10 gone.
- **charhlp** (51 in Pool, 52 in Curse): 0 alike in text, 41 changed, 11 new, 10 gone.
- **cbtacts** (38 in Pool, 44 in Curse): 0 alike in text, 21 changed, 23 new, 17 gone.
- **camp** (22 in Pool, 30 in Curse): 0 alike in text, 20 changed, 10 new, 2 gone.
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
