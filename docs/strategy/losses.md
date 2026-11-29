# Lost hard fights, for Jeremy's review

Every lost hard fight of the Player's runs in the original, newest first (the Lead's 09:32, Jeremy 08:57: "to figure
out what we need to teach the player or how we need to change the tools"). One entry per fight (a run's losses at one
fight together): the date and the fight; the film (a replay of the run's keys in DOSBox, under `.lab/stuck/<fight>/`
on D:, not committed); the plan; `grade.py`'s lines at the door; the logs; one line on the round it turned. The
write-ups behind each are in `stuck-fights.md`; the Player lane keeps this file.

## 2026-11-29, Cadorna's box room (the Textile House 4:2, event 21, 12,14): 7 losses (Player 69)

- **The fight:** an ogre (21 HP, 2x2) and 22 hobgoblins (6 HP): 153 HP, opening at range; party A at CORVIN F3,
  BROK F1/T2, ISOLDE C3, BERIC C3, ELANDOR F1/MU1, MIRA MU2-MU3, the hired WARRIOR F2 (84-90 HP).
- **Tries:** p69c1, d1 (the spells spent before: event 20; a band on the way), d2 (full, MU2), j1 (a tool fault:
  the door rest left the slots empty), m1, m2, m3 (full, MU3: two Sleeps, Stinking Cloud). Enemy HP left at the wipe:
  d2 84, m1 118, m2 76, **m3 13** (3 hobgoblins, 3 of ours up).
- **Film:** `D:\ai_projects\goldbox-reforged\.lab\stuck\textile_box\p69\p69m3_video_dosbox.mkv` (m3, ~27 min at speed
  9; 779 keys, 0 drifts), with `p69m3_video.replay.txt`.
- **Plan:** `tools/original_player/plans/p69_09b_box.plan` (m1-m3; c1-d2 `p69_03_trip3.plan`, `p69_03b_trip3b.plan`).
- **Grade at the door** (`p69m1_b1door`): HP under the average for BROK 7, ISOLDE 13, MIRA 10 (the rolls); BROK's
  Long Sword +1 sheathed (he shoots); the WARRIOR's spare Chain Mail +1 (a hired NPC); the Blink and Fireball scrolls
  (level 3, no slot); CORVIN's clerical scroll, BERIC's Potion and the two MU scrolls with no plan line.
- **Logs:** `.lab\stuck\textile_box\p69\` (p69c1, d1, d2, j1, m1-m3 logs; reload.txt; grade.log).
- **Where it turned (m3, 457-474 s):** four of ours down; the three standing guarded 9 turns with the last three
  hobgoblins (13 HP) out of reach, because the plan had no `advance` line; then QUICK, and the computer lost it in
  19 s. Before that (d2, m1): the first Sleep spent on the ogre (fixed: tactics.py's Sleep aim, the expected hit dice).
- **Next** (the Lead's 09:32 (a)): the Fireball scroll on the bunched hobgoblins in round 1, `advance CORVIN,BERIC,ISOLDE`,
  BERIC's Potion as a plan line; up to five tries (`p69_09c_box.plan`).
