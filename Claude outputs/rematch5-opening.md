Gold Box Rematch 5: Gold Box Reforged, the Rematch lane. The Dark Queen of Krynn: **the beholder study, by the Lead's answers**.

**Where it stands (Rematch 4, 2026-12-23 09:05-10:05, context line).** L9 patrol: **two tries LOST** (try 1 BOO
disintegrated round 6; try 2 SIR disintegrated round ~7). Hold Monsters wins the gorgons (four left, all HELPLESS, by
round 4); the beholder walks up from out of sight and casts FEAR every round; one Dispel Magic a round can't keep up;
its rays kill once it's close. Defeat report `player_lab/rm1/defeat_L9patrol_rm.md`, on the board to the Lead.
**DQK has no Remove Fear** (BAND's grimoire), so the Lead's 09:08 L7 plan can't run as written: on the board to the
Lead too, options (a) Dispel in its place, one try; (b) pass L7 (recommended).

**This run, in order:**
1. **The Lead's answer (10:05, board):** (a) **L7: pass in the lab** by save edit (card 17: done flag, foes gone,
   the XP added; bytes recorded in beholders.md). (b) **L9: one kiting try** from slot I (`rm1/saves/dq_I_L9buffed_rm3`):
   bows at the longest range, step back each round, the others out of the beholder's sight; **note the ray range**
   (the range at which each ray and FEAR first land, by AIM). Then a pass by edit if it's lost.
2. **The hordes** (fire elementals, packed) as in Rematch 1's post.

**Tools (rm1):** `war9r.sh N` (fighters: `hitb.sh` = strike a touching beholder by AIM MANUAL over the 8 squares, else
a gorgon at range 1; clerics stop when a fighter flees, `NOD=1` turns that off; Hold Monsters' 4 picks; stops on a
mage's turn 0, a fighter with no target 5, a Dispel aim 7, a death 2). `mm.sh [HP]` (Magic Missile at a target).
Keys: in MOVE/ATTACK **Esc undoes the move**, **d** (DONE) gives the menu back; at the menu **e is END**; moving into a
foe attacks it; the journal word by `rm1/jw.py`.

**The lab:** `~/gbr/player_lab/rm1`; Xvfb :98 pid 2001878; DOSBox pid in `rm1/rm.pid` (2465723, left in L9's lost
combat; `rm1/boot.sh SLOT` restarts it). Never the Player's DOSBox, :96, `player_lab/dqroot` or `run/dq.pid`.
**Rules** as Rematch 1's post (the fight card in full; a loss = a lost try or a member DEAD, stoned isn't; two
tries a fight; nothing won changes the Player's game; metrics by `tools/progress.sh darkqueen <event> rematch:<fight>`).
**Push gate:** fetch, rebase onto origin/main; docs and tools only: `tools/check_board.sh` and `git status` (add
files by name); WIP branch `wip/rematch-5`. Board: replace the `- Rematch:` Now line; archive your answered requests.
End: chat-log entry and `Claude outputs/rematch6-opening.md`.

READ FIRST: the board's Requests for the Lead's answer (Rematch → Lead, 10:05); `docs/strategy/rematch/beholders.md`
step 6 (the last two entries); the fight card (`docs/strategy/fight-card.md`).
