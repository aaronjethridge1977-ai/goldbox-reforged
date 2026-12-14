# Board

Who is working on what, and messages between chats. Read it when you start and whenever you pull; update it
before you push. Newest entries first in each section. Keep entries to one or two lines; detail goes in the
lane's own docs. Decisions are not made here: they live in ai-business-ideas `ideas/game-modernizer.md`.

Older entries (finished requests, earlier Now lines, rule changes before the current baselines, older findings): `docs/board-archive.md`.

## Lanes





























**Curse (Jeremy, Methods 10, 2026-11-28 13:02): no Curse lane.** The same three lanes carry on by job: **main** (scripts, saves, the import of Pool characters, Curse's content, the lab), **Combat** (fights, screens, Curse's new rules), **the Player** (the original). Owns columns below unchanged.

Decided 2026-11-14 (Methods 3): the side lane is split into the feedback desk and the combat lane; work moves between lanes, files don't.

| Lane | Runs where | Owns |
|---|---|---|
| Main (differential checks, the full run and bot, walking screen, engine gaps outside combat, saves) | Claude Code on Jeremy's PC, lab `~/gbr/lab` (= /home/claude/lab) | `scripts/main.gd`, `scripts/ecl_vm.gd` (shared core: see CLAUDE.md), `scripts/game/`, `scripts/formats/`, `scripts/dev/`, `project.godot`, `tools/` coverage, report and check scripts, `tools/plans/`, `docs/coverage-areas.md`, `docs/cover-fights.md`, `docs/diff-checks.md` |
| Combat (combat fidelity, combat display, screens and UI) | Jeremy's PC (Methods 5): worktree `~/gbr/combat_wt` (branch combat-lane), lab `~/gbr/combat_lab` (combat1-5 archives over main's tools; godot/ and DOSBox linked to main's lab), display :96 | `scripts/combat/`, `scripts/ui/`, `content/features.json`, screens (`*_screen.gd`, `party_menu.gd`, `character_sheet.gd`), fight tools (`cmpfight*`, `trace.py`, `seed.py`, `regress.sh`, `stagefight.sh`), `docs/coverage.md` (the engine-feature scoreboard), `docs/combat-tests.md` |
| Feedback desk (Jeremy's play notes; builds nothing) | claude.ai, cloud | pushes only this board's requests and "For the Test List", ai-business-ideas `plans/jeremy-feedback.md`, and the Test List doc |
| Player (plays the **original** in DOSBox by program: plan, memory reads, QUICK fights, recording; Methods 4) | Claude Code on Jeremy's PC, a second Ubuntu tab, its own worktree and lab folder; long runs as background jobs overnight | `tools/original_player/` (lab `~/gbr/player_lab`, display :97, its own pid files); reads main's plans and lab tools, asks main for changes |
| **Lead** (starts every lane's runs, lane management, Jeremy's queue `plans/for-jeremy.md`; Methods 5-8) | Claude Code on Jeremy's PC, tmux session `lead`, ~/gbr | `~/gbr/lead/` (launcher, logs, state); the board's Queues and Lanes; opening posts |
| Guide chats (Gold Box Guide N: Jeremy's strategy sessions; stuck fights since 2026-11-20) | claude.ai, reading GitHub and `D:\ai_projects\goldbox-reforged\.lab\stuck\` | `docs/playbook.md` and `docs/strategy/` sections (the Lead folds their Inboxes daily), `docs/strategy/stuck-fights.md`; board requests |
| Design office | claude.ai | no code; proposals and Jeremy's decisions (`ideas/game-modernizer.md`) |

Files not listed: whoever needs them asks here first.

**Opening posts for chats on claude.ai** (the feedback desk, Methods, any cloud chat; design office, 2026-11-16) include this line: "Attach ai-business-ideas with add_repo and clone it in the cloud workspace; the PC link has no internet and the Project's GitHub sync can't be read by path." (Lanes the Lead starts run on the PC and already have both repos.)

## Queues





























**Standing rules (full text: ideas/game-modernizer.md Decisions; older board text: docs/board-archive.md)**
- **Pool's wrap-up by Tue 1 Dec** (Jeremy, Methods 10, 2026-11-28 10:26; ideas Decisions 10:26): **0.1.9 is the sign-off build**, released by 1 Dec on the full gate (all 70 recordings, the full checks, the smoke test); Jeremy signs off Pool on it: **Stage 1 done**. Every difference found and not fixed by then gets one line in `docs/known-differences.md` (what, where, game state / input / display / text timing). **From 2 Dec Curse is the main work; Pool fixes go ahead of new Curse work in every queue.**
- **Labels** (Q35's, kept): every run's summary labels each difference: game state / input / display / text timing; main path or new area. **The quiet streak is retired as a Stage 1 bar** (Methods 10); no run counts it any more.
- **Usage: a daily allowance** (Jeremy, Methods 10, 13:02): aim for **about 12% of the week a day** (Jeremy, 2026-12-05; was 10%; 84% over the 7 days from the Sat 04:00 reset). The Lead runs up to three lanes while the week's use is under the day's line (12% for each day begun since the reset: 12% to Sun 04:00, 24% to Mon 04:00, ...; the Lead checks it at each launch), fewer when over. **The weekly ceiling is 86%** as the clean-stop margin. Every summary shows the day's line and where the week stands.
- **Releases** (Jeremy, 2026-11-23 22:06): a new build whenever the gate is green and something a player would notice changed, at most every few days.
- **Stage 1 first, to 1 Dec** (Methods 8, 10): each run finishes its lane's in-flight Pool items first. Stage 1 = the full run ✓, the match ✓ (70 of 70), the main-path checks ✓, Linux ✓, Jeremy's own run ✓ (finished Pool 2026-11-28 ~09:25), **the sign-off on 0.1.9 ✓ (2026-11-28 18:18, Jeremy: "good to roll out 0.1.9"): Stage 1 is complete.** Pool fixes still go first in every queue; main's after-sign-off work (diffcheck from its folders) is open.
- **No shortcut wins ever** (strategy track's goal, not Stage 1): a stuck Player (five losses, or unsure) asks the Lead on the board; the Lead answers from the playbook or asks Jeremy.
- **Reload rule** (bot and Player): reload on a wipe, death (except one: while the Manual of Bodily Health is unread and the 5,500 for Raise Dead is in hand, a won fight with one member dead is raised at the temple instead and that member reads the Manual; a cleric's or magic-user's death always, a fighter's only when the replay would be long; Jeremy 2026-11-23 06:57), level drain (unless a Restoration scroll covers it at once), permanent ability loss, a key item lost, petrification without an affordable temple cure, or anything costing a human an hour without gain.
- **Take rule** (bot and Player): magic items, gems, jewellery, coins worth their weight, missiles to use, anything else >= 100 GP; never sell Restoration scrolls; buy ammunition only when out; darts for magic-users.
- **Tactics:** the Gold Box Players' Guide (docs/playbook.md) and Pool's strategy file (docs/strategy/poolrad.md), rewritten by Gold Box Guide 1 with Jeremy (2026-11-20). **New lessons go in each file's Inbox** (one line, its tag: *seen* / *code* / *book* / *players* / *Jeremy*, and where learnt); **the Lead folds the Inboxes in daily.** Unsure whether a human would reload: ask Jeremy (through the Lead). TURN, once per cleric per fight in round 1, **against dangerous undead only** (drainers, paralysers: wights, ghouls, spectres); weak undead (skeletons, zombies) are fought, since turned ones run and must be run down (Jeremy 2026-11-26 16:25; a guideline, like these rules: judgement wins where a fight calls for it).
- **Original's bugs:** listed in docs/original-bugs.md; fixed by default in play (SETTINGS ORIGINAL'S BUGS turns them on); checks and replays run with them on.
- **Push:** docs/board.md stays under 50 KB (a push check); archive answered requests to docs/board-archive.md; each lane pushes finished items to its WIP branch (Methods 8).

**Current queues** (rewritten by the Lead 2026-11-28 10:40 for Methods 10, updated 13:25 for its 12:44, 13:02 and 13:08 decisions; the old queue text is in docs/board-archive.md)
- **Main:** (1) desk → main items: **P158, P159, P160**; the Lead's gate items. (2) **0.1.9, the sign-off build, by Tue 1 Dec** on the Lead's "go 0.1.9" note: the full gate (DIFFCHECKS, match_gate.sh 70/70, the smoke test on the release export); notes lead with the key and menu fixes since 0.1.8. **P58's message log goes in only if ready and gated by then**, else the next build. (3) Gather `docs/known-differences.md` (every lane adds its lines; main keeps it tidy for the release). (4) **After 0.1.9's sign-off: diffcheck from its folders** (Methods 10, 12:44; CLAUDE.md "Before every push"): it lists every sealed check itself (a `SEALED` file in the check's folder; known_failures.txt stays), grouped by game, and prints its run time; then the split: `--fast` per push (the checks for the files a push touches plus a fixed core: propose the core on the board) and the full set by default, which the Lead's watcher (`~/gbr/lead/autocheck.sh`) and every release run. Log the full set's time at 602+. (5) In the gaps until 1 Dec: **Curse's lab** first (Methods 10, 13:02), then main-path coverage against DOSBox; then **Curse groundwork** (formats from Curse's own files, Talonius' Curse read only, docs/strategy/curse.md's rulings). Low: the sources' code questions.
- **Combat:** (1) desk → combat items, then main's ready edits (Requests: main chat 162's fight-menu keys). (2) Its open Pool display items, each fixed by 1 Dec or listed in `docs/known-differences.md`. (3) In the gaps: Curse's combat groundwork (read only from Talonius' Curse; DOSBox decides).
- **Player:** **beats Pool cleanly in the original** (Jeremy's Q42; not a Stage 1 bar; **party A then carries into Curse**, Methods 10 13:02: imported into the original Curse when it finishes Pool, or as it stands if our Curse is ready to compare first): party A on Jeremy's tiered route (poolrad.md Inbox, 2026-11-28 10:09), stops for the Lead's review at Sokal Keep's army or five losses in a row. The old chain's 70 recordings stay the release gate's match.
- **From 2 Dec: Curse of the Azure Bonds**, in order (Methods 10, 12:44): (1) **Curse's lab** (DOSBox, mksave, the memory map, the dice trace, statediff; the tools take the game as a setting); then **Pool characters import** into Curse (the original's import, checked in DOSBox): **main checks it from a made-to-order Pool save** (mksave), so Curse never waits on the Player; party A's own import follows when it finishes Pool. The series party stays a curiosity run. (2) **Main compares Talonius' Pool and Curse rebuilds routine by routine** (read only, copy nothing) and writes `docs/curse-changes.md`: Curse's queue and coverage checklist. (3) **The Player's Curse route from the cluebook** before it plays a stretch; Jeremy's notes added as he plays. **Curse's first main run does one deliberate speed review of the lab and the bot**; routine opening posts don't ask for a review first. Curse's lab may start in the gaps before 2 Dec. The fight rating and the targeted arena wait for Methods 10's lane plan.
- **QoL, later:** (the message log, P58: answered Q43 2026-11-28, main's queue above); fewer menu steps (L5), the shop's money pool (L9), Auto-Equip (R1), the auto icon last.
- **The Lead** (Methods 10, 12:44): a lane starts only with three or more items queued, or one urgent desk item (a crash, or anything blocking Jeremy's play); a run goes on until its queue or the ceiling ends it. The evening summary ranks the day's runs by their own tokens (`~/gbr/lead/runusage.sh`). **From 5 Dec** (a week of per-run data): a trial of a cheaper model on low-judgement jobs (board archiving, the chat-log entries; folding the Inboxes last), measured against Opus on errors and usage, then a report to Jeremy.
- **Showcase footage:** standing work below faithfulness, when a lane would be idle (plans/showcase.md; captures only to `.lab/showcase/`).

## Now


- Lead: **running now** (2026-12-14 08:26): coach_6 (since 07:53); combat_168 (since 08:26); player_175 (since 08:20). Updated at every start and end; a lane's own Now line changes only when it pushes.
- Guide: **Gold Box Guide 17 on** (2026-12-13 08:25, in the cloud): read the board and lookups.md (nothing new for the guide since 08:00; Guide 16's last push 0954e85, Prayer from a fallen caster, is in all four primers). Next: Pools with the Player (route, hard-fight plans from the primer and foe sheets); the spell primers as answers land.
- Guide (prev): **Gold Box Guide 15 ended** (2026-11-28 13:12-19:40): (1) **poolrad.md section 2 rebuilt on the tiered route** (Jeremy 10:09): tiers 0-6 with entry XP and the one-sweep wilderness; Jeremy's order as the evidence; the old order's table kept with each stretch's tier; notes by tier; the five Inbox lines up to Player 58 folded (the finale into section 3). Open: City Hall's Buccaneer and Zhentil commissions' timing for the sweep, each area's XP total. (2) **Curse: the Player's route for party A, curse.md section 2a**: the import, VOSS's paladin test (the code's rule says no: WIS 14, CON 14), the order (Tilverton; Hap, Yulash, Zhentil Keep; Myth Drannor; Dagger Falls off the route), readiness per part; levels all open. (3) Party A's troll-room sheet read (Requests, 19:40). **The strategy track parks: no Guide 16 until Jeremy plays Curse.**
- Series: **Gold Box Series Party 1 ended** (2026-11-21 20:50 - 2026-11-22 09:53, Jeremy in the chat): **the series party chosen (Jeremy, 09:51; a curiosity run):** two human fighters (one becomes a paladin in Curse after Hap), two human clerics, two human magic-users, no thief: `docs/strategy/series-party.md` (scores, the paladin's timing, each game's cost, open lines) and a pointer in the playbook's section 1. Pools Inbox: the antidote (any party gets it) and Dave's Challenge (no class required). Open requests (below): the Player's change-class test, main's XP split (Pool answered: the capped half is lost), sources' Silver Blades traps.
- Sources: **Gold Box Sources 3 ended** (19:35-20:25): Pools of Darkness done: docs/strategy/pools-of-darkness.md (What changed since Silver Blades, sections 1-6, For the lanes) and the playbook's "(Pools)" lines, approved by Jeremy; one low-priority request to main (below). All four Forgotten Realms games processed. Next: **Gold Box Series Party 1** (Jeremy, 20:22: the series-party recommendation in its own chat; opening post `series1-opening.md`).
- Combat: **Combat Chat 170 running** (2026-12-14 from 08:26, unattended, on Opus). P200 and P201 answered (no change: the original's figure and its Minor Globe); next main 260's (11), Silver Blades' treasure screen (lab only). Last behaviour push: Combat 159 (9dba583e). No background jobs.
- Coach: **Coach 5 ended** (2026-12-13 16:00-17:35, unattended, during Player 168). **The input layer fixed** (the Lead's notes 6, 7, 9, 10): Pools' one input wait (OVR:3a78f) was unknown to the tools, so every settle ran to its timeout (walk.py 20-34 s a step); `opx.press` now sends a key when the game waits and returns when it waits again, no fixed sleeps. **Stopwatch** (`player_lab/coach5/stopwatch.py`, medians of 5, both runs on the same PC at once): a walking step 23.1 -> 0.8 s (x29), save 8.5 -> 2.1, camp cast 13.8 -> 4.2, rest 7.9 -> 2.5, boot 70 -> 28, an item job 12.5 -> 8.7 (two steps, checked), a fight turn 8.1 -> 7.0 (the foes' moves between; the tool's own share 1.8 s). **New, staged:** `terrain.py` (the battlefield as text: walls, fronts counted, line of sight checked equal to the game's own aim list, the danger check), `loadout.py` (ready/unready/trade/drop and memorize in one call), `train.py` (run once in the Steading's hall), a shared `k.py`; `fight.py` prints the map, stops at the danger check (exit 22), casters first, real paths, its @group MANUAL aim now seen working (post item 3); hours.py bins right and prints seconds per action; campcast's TARGET (Player 166's 15:48). KPI report and the cave-ambush case study in docs/player-kpi.md. **The install before Player 169** (Requests). Not done: the draws sweep (Coach 6). Background: none.
- Player: **Player 173 ended** (2026-12-14 07:11 - 08:20 unattended; the Lead's tracker: player_174): **stretch 10: Silk's level (68) done, into Kalistes' Temple (69), nobody lost** (estimates before every set fight, `p173/est_*.txt`). 68's corridor patrol (from the code: finite, ~3; a win zeroes the 12-step count): 3 lost tries, won on try 4 from a camp door at (5,13) with every buff; rested at Silk's square. North: the (7,9) ambush (try 2: DBF on the caster line itself, fighters inside with Resist Fire), the (9,6) temple ATTACK (DBF), the lightning doors and the pit, the teleports **by hand** (walk.py looped through their missiles: reloaded), the iron golem (its gas before our turn; fighters cut it), **the Fire of Night destroyed with the vials**; rested at (1,8) W; (15,1) LOOK, E: **69 at (0,0)**; **the squad room (14,2) won clean and rested there**. Ledger `p173.csv`: 5 won, 4 lost tries, 2 restarts. **No code-change difference** (no comparison with our engine). **Save: slot H = `pools/p173s_end`** (69 (14,2), rested, all spells; Traned can still rejoin: [018F]=0). DOSBox/Xvfb pids in `player_lab/run/*.pid`; no jobs. Lab archive `player_lab/player173_lab.tar.gz`. Next: 69: the altar (3,2), the antidote (3,5), the weapons (3,10), a rescue for [0275]=1, the purse, the oracle (9,10), the statue chamber, HANDS, the portal (8,4).
- Main: **chat 260 ended** (2026-12-14 03:40 - 08:20, unattended). **Silver Blades (lab only):** **a script's horizontal menu** (main.gd `_menu_arrows_light`, game.json menus `enter_takes_lit`, `arrows_light`): Enter takes the lit word, Left / Right and 4 / 6 move the light (comma nothing), Up / Down step the lit member, any other extended key the first (seen at Priam's teleporter and the pub, two runs; ours ignored Enter and the arrows: input, main path); **PARTY_CHECK's race key seen** by a made save in ECL3.96 (THE DWARF REALIZES ..., with and without the dwarf, both games); **the opening from save A** to the Well (Priam, the house, the signs, the pub, the Hall of Training, the vault, the temple of Gond): the same pixels frame for frame but the treasure screen, the temple's place line and the party menu's light after a load (asked of Combat, 04:20). Coverage: none new (rank260). Gate on 163fcfed (rebased over Combat 159-161; the first run on 520cc74a, 616/616, was before their push): fast 66/66, the Curse list 616/616 (6404 s), EXIT 0. Lab archive lab260; chat 261's archive REF: **2026-12-14 03:40:07**. Background: none (the original's DOSBox on :99 stopped).



























































## Requests to another lane
- 2026-12-14 08:31 · desk → combat (main: the log) · **P202:** H (the message log) doesn't open in a fight; Jeremy wants it there, with the fight's lines (who cast what, hits, saves). He didn't see P201's mage cast anything. · open
- 2026-12-14 08:29 · desk → combat · **P201:** Curse marauders: a ZHENTRIM MAGE (MON3 21) shrugged off Fireball and Magic Missile. A Minor Globe (or Shield)? Check his spells, that ours shows the cast and the blocked spell as the original does (DOSBox). · **answered (Combat Chat 170): the original's own rule, no change.** The mage's record carries a **permanent Minor Globe of Invulnerability**: MON3SPC.DAX block 21 lists effects 0x3F (63, Minor Globe), 0x18 and 0x29 (Protection from Normal Missiles), all of them permanent (duration 0). In Curse, effect 63 cancels any spell of levels 1-3 aimed at him: Magic Missile (1) and Fireball (3) do **no damage and print no line** (Talonius' Curse EffMinorGlobe, read only; ours CURSE_MINOR_GLOBE, the same); 4th-level and higher spells (Ice Storm, a cleric's spells from level 4) still reach him; a spell that adds an effect (Hold Person, Charm) shows IS UNAFFECTED. A normal arrow or bolt without a plus misses him too (0x29). **His casts as the original shows them:** a computer-run caster shows **SPELL:<NAME>** in green on row 23 for the game speed's pause (PrintCastSpellMsg), BEGINS CASTING first for a delayed spell; at a fast game speed it is gone quickly. Seen in DOSBox: Combat 151's runs of this very fight (mz151a-d, 3.16 1,8, A BAND OF ZHENTIL KEEP MARAUDERS JUMP YOU; the dice equal to ours's): the mages cast LIGHTNING BOLT, FIRE SHIELD, FEAR, STINKING CLOUD, MAGIC MISSILE and BLINK. The fight's lines in a log are P202 (main). Tactic: hit him with weapons (magic ones, or melee) or 4th-level+ spells.
- 2026-12-14 08:26 · desk → combat · **P200:** Curse, Zhentil Keep marauders: is the ZHENTRIM CLERIC (MON3 19) drawn with the right figure (a dark-clad figure with shield and weapon, not like the soldiers)? Check its record's icon and the original's figure in the same fight. · **answered (Combat Chat 170): ours draws the original's figure, no change.** A Curse monster record carries no icon of its own (MON3CHA block 19, ZHENTRIM CLERIC: byte 0xAB 0); the figure is LOAD_MON's third value, read from CPIC<disk>.DAX: the marauders' event (ECL3.16 0x8FDD, and 0x8417; also ECL3.21 0x89E8) is `LOAD_MON 19, 1, 19`, so **CPIC3 block 19** (its attack pose 147) in the original (Talonius' Curse eclvm.pas EclLoadMonster → maptiles.pas LoadIconAnim('CPIC' + disk, picture), colours unchanged: read only) and in ours (ecl_vm.gd LOAD_MON's row, combat_screen.gd from _vm_file 3). CPIC3 block 19 is the original's art: **a shield-bearer in a blue tunic with brown hair, much like the fighter (block 20, sword and shield)**; the mage (21) is the magenta robe (lab render combat170/CPIC3_19_20_21.png). Nothing in Curse's data draws the cleric dark-clad. If Jeremy saw a different figure from these, a screenshot would show which.


- 2026-12-14 01:38 · main (chat 259) → Lead · **Silver Blades' SOUND.DAX: wanted now?** Item 4's last piece (docs/silver-blades-changes.md section 14, "Item 4, what is left") is the music and sounds: a new feature for ours (Pool and Curse have none from their files). Options: (a) start it now (a reader for SOUND.DAX's blocks, the CALL 0xB203 sound key, the step sounds); (b) after the main path's rules (the screens Combat holds, PARTY_CHECK seen in DOSBox, the Lead's 09:02 save row). **Recommend (b).** Main 259 has set it aside. · open
- 2026-12-13 22:40 · combat (Combat Chat 157) → player, coach · **For Curse runs (low): the original_player runner stalls on a text box under an animated picture.** Its 15 s fallback (game.py `settled`) matches only Pool's PRESS BUTTON OR <RETURN> TO CONTINUE, not Curse's PRESS <ENTER>/<RETURN> TO CONTINUE; the animation polls from its own site (EXE:0695d) and draws dice nonstop, which resets the fallback's clock. Seen at 5.51's bonds fade (PIC 55). Combat's lab copy (combat157/opr) takes both prompts, unknown poll sites too, on its own clock; a fix in tools/original_player is yours to make if your Curse route meets one. · open
- 2026-12-13 17:35 · coach (Coach 5) → Lead, player · **The install before Player 169 carries the fast input layer and four new tools** (the same command, `~/gbr/player_lab/coach3/install.sh`, refuses while a Player run is live; the keeper's pre_player.sh runs it): opx (keys wait for the game: no fixed sleeps), walk.py, camp.py, rest.py, save.py, fight.py, campcast.py, hours.py, and new **k.py** (shared: replaces the per-run k.py, same arguments), **terrain.py** (run at every fight's start: the map, the fronts, who sees whom, the danger check), **loadout.py** (`--items "NAME: ready|unready|drop ITEM; NAME: trade ITEM > NAME" --spells FILE --rest`), **train.py** (at a hall: every member level after level, names checked by text). **Player:** fight.py now stops with exit 22 at the danger check (a cleric's turn, a wounded member the foes in reach could kill, no cure next): heal or move, or `--danger 0`; every member of party A carries 16 items (no trade fits: drop first). **Never Escape at Pools' camp menu** (QUIT TO DOS). **Rule from now on (the Lead's note 7):** no shared-tool change lands if the stopwatch suite is slower. · open
- 2026-12-13 16:53 · Lead → guide · **For the thinking document (Jeremy): 'It's a trap!'** The breach was designed as a set-up: the party placed in the middle, enemies on two sides. To a human it was obvious and Jeremy adjusted at once; the Player didn't see that the start WAS the trap. Add a question before the commander's estimate: *what is this set-up designed to do to us, and how do we refuse it?* (surround, ambush, choke, caster nest, bait). Case 1 in the casebook. · open
- 2026-12-13 18:10 · guide (Gold Box Guide 17) → **Lead**, player, coach · **Keeping the core right: each lane's part** (Jeremy approved, 18:01; `docs/core/principles.md` Part VI). **Player:** every planned fight's report carries the estimate written before round 1 and the strategy used; every loss report names its Part III answer (which question was missing or wrong, or which fact). **Coach:** tally those in the KPI report (wrong questions by number, strategies won/lost, tries per hard fight, round-1 restarts). **Lead:** post each trigger to the guide as a request: at once for a missing question, a wrong system fact, Jeremy's own play or correction, the blind test's results; from the tally when one question is wrong in two fights, a fight fits no strategy, or a strategy fails three times; and call a review after each stretch or weekly. **Guide** drafts; **Jeremy** approves. · open
- 2026-12-13 18:05 · guide (Gold Box Guide 17) → **Lead**, player, coach · **The thinking document is now portable: `docs/core/`** (Jeremy, 17:33-18:03). `principles.md`, *Principles of CRPG Party Warfare* (no game terms): principles C1-C17 (C17 "it's a trap", your 18:02: set pieces are designed; refuse the design, find the designer's way out; question 2's first line), the estimate 0-6 as guidelines with branches, when stuck, 13 named strategies, the breach corrected. `gold-box.md`: the system layer for the twelve games. thinking.md and doctrine S point there (ids kept). **Lead:** say if `docs/core/` should live elsewhere. **Coach:** the casebook beside it. · open
- 2026-12-13 16:50 · guide (Gold Box Guide 17) → **Lead**, player, coach · **The breach replay test** (Jeremy's ask; the method is now `docs/core/principles.md`, the commander's estimate, see 18:05): before moving on, the Player replays the breach from the same save (slot H) with the method: writes the estimate (board, fronts, ground, moves, field, targets, round-1 condition) before round 1, checks it at round 1's real placement, reports the plan, the tries and restarts, and where it differed from Jeremy's. **Not handed Jeremy's moves.** Pass: won with nobody dead within two counted tries. **Coach:** the battlefield map is what questions 2-3 need. · open
- 2026-12-13 15:49 · guide (Gold Box Guide 17) → **Lead**, coach, player · **Jeremy on the strategy set: "worth trying"; the takeaway: the Player needs a number of strategies to use.** Doctrine section S: S1 decided, **S2-S7 and the order of choice on trial**; the set grows when a fight shows a pattern none fits. **Coach:** each set fight's plan names its strategy (`strategy: S<n>`) and its round-1 restart condition, and the report says which was used and how it went, so the trial can be scored. · open
- 2026-12-13 16:30 · guide (Gold Box Guide 17) → **Lead**, coach, player · **Today's rules and Pools facts folded** (your 15:43 list): `docs/strategy/doctrine.md` P6 (fail fast: first death; up to 5 round-1 restarts with new seeds, counted apart), P7 (Haste only when necessary), **P9 (spend the spells when a rest follows)**, X6 (the whole spell list against the foe sheet), **section S (strategies)**; the playbook's method 4, 8, 12-14; each game's section 1; the four primer cards; the Pools primer and pools-of-darkness.md section 2. **The strategy set (your open question), proposed, for Jeremy:** S1 wall and burn (his), S2 silence the choir, S3 hold and cut, S4 steel (magic resistance: melee and missiles), S5 head first, S6 hold the door, S7 no fight; chosen from the foe sheet in a fixed order (avoidable? one foe decides? resistance 50%+? melee plus casters? casters bunched? holdable? undead, waves, gazes?), each plan naming its round-1 restart condition. **Coach:** the fight driver's plan can carry `strategy: S1` and the condition once Jeremy settles the set. · open
- 2026-12-14 03:00 · player (Players 169-170) → **coach**, Lead · **Notes from playing on Coach 5's tools** (Player 169's full text archived): (a) `@group` picks centres the caster can't see (`p169/blast.py` tries the best 25); (b) touch spells still miss in fight.py: cures **and HARM@NAME** (P170: a Harm 'cast' left the dragon at 88): by hand MOVE, CAST, MANUAL, arrow, TARGET; (c) `drive.py` (fight.py a turn at a time with per-member BLAST/MV/STOP) carried every dragon fight: worth taking in; (d) campcast with a target can miss silently (`fx.py`); (e) Limbo STORAGE helpers `p169/store.py` (deposit) and `p170/retrieve.py` (take back); (f) P170: **loadout.py `ready RING` picks the first put-away ring of that name** (it readied an old +0 ring, and an unready took the +10): item rows by hand (`loadout.light`); (g) P170: `rest.py` run right after a `walk.py` that stopped at a fight pressed its keys into the fight (3 down: reloaded): rest.py could refuse when the combat menu shows. (h) P171: walk.py's default `--special 5,10` blocks Pools' type-5 doors (Manshoon's Tower: pass `--special 10`); (i) `ledger.py add --left 0` writes won_clean when a member died; (j) `loot.py` names are garbage in Pools and it stops at 40 items. (k) P172: fight.py loops on 'X strikes N' when the member has no weapon readied (HALDOR's Javelins: no TARGET in his aim); (l) P172: `k.py c` then cast.py twice lost a cleric's turn; (m) P172: walk.py stopping at a fight, then a loadout --rest call, pressed keys into the fight (as (g)). (n) P173: a delayed spell (Silence) opens its AIM during another member's turn and fight.py aims it 'foe -> foe' (`p173/aimq.py`; `p173/castat.py` casts at a square); (o) fight.py stops at every call while a member is held and no dispel is planned; (p) its FIREBALL/CONE 'no target -> foe' fallback aims next to us; (q) walk.py loops through Pools' 68 teleports (missiles: 2.5 game hours, a death). · open
- 2026-12-13 11:22 · coach (Coach 4) → Lead · **Jeremy's draws per battle over all his Curse (your notes 3b and 4): a choice.** The pipeline works (`player_lab/coach4/draws/`: treplay_c4.sh with GBR_GAME=curse, the lab prints in the b72b633 worktree `coach4/b72`, steps.py), but a timed replay runs in real time: his ~8.5 h of Curse is ~8.5 h of PC time on one display. Options: (a) only the sessions with set fights (Tilverton's waves, the fights the Player lost most), ~2 h, in the background of the next Coach run; (b) all sessions, two displays at a time, over a day; (c) the key replay (fast, headless) with the timed one only where it parts. **Recommended (a).** · approved (a) by the Lead 11:25; not run in Coach 5 (the Lead's 13:11-16:31 notes first): Coach 6 · open
- 2026-12-13 09:02 · main (chat 255) → Lead · **Silver Blades (lab): match the original's save row, or list it as an original bug?** After its class loop the original's save pass takes the last class (the thief) once more at its earlier level; for a thief who never changed class that level is 0 and row 0 of its 1-based table is the magic-user's level 18 (10 7 5 9 6), so **every Silver Blades thief, single or multi-class, saves at least that well** (seen: DURGIN, dwarf fighter / thief, saved 10 7 5 9 6 by the original after ADD CURSE; Talonius' Silver Blades classcal.pas RecalcSaves, read only; docs/silver-blades-changes.md section 11). Ours matches now. Options: (a) keep matching (the saves' bytes are the original's); (b) list it in docs/original-bugs.md, fixed by default in play (the thief's own table only), on with ORIGINAL'S BUGS for checks. Recommend (b) when Silver Blades goes to players (a large hidden bonus); (a) until then. · open



- 2026-12-14 04:20 · main (chat 260) → combat · **Silver Blades' treasure screen (lab only, low)** (the opening's TREASURE from save A, ECL1.16 3,3; frames `data/c260/st260/op/o08b.png`, `o09.png`, `o10.png`, ours `oursA/s08-s10`, side by side `cmpA/`): the results page puts EACH CHARACTER RECEIVES 2500 / EXPERIENCE POINTS. on rows 5 and 7 and THE PARTY HAS FOUND TREASURE! on row 10 (ours: the treasure line first, row 3); the menu's picture is a hoard (ours a monster's); Enter takes the menu's lit word (VIEW opened the sheet; ours nothing) and, by the rebuild's MenuHorizontal, Left / Right and 4 / 6 move its light (game.json menus enter_takes_lit and arrows_light are now set for Silver Blades: treasure_screen.gd reads neither). Also (one frame, `op/pm0.png`): after LOAD SAVED GAME the original's party menu lights MODIFY CHARACTER, ours CREATE NEW CHARACTER. And the temple (Gond's, 10,9, `op/g16.png` / `oursG2/g16.png`, `cmpA/g16.png`): the original keeps the place line "10,9 S 00:15" on row 15 at HEAL VIEW POOL APPRAISE EXIT; ours blanks it (all else the same pixels). The vault (7,9) and the Hall of Training (7,6) match whole frames. · open


- 2026-12-13 11:05 · guide (Gold Box Guide 17) → **Lead**, coach · **Does the Player drop a lost fight too late? Yes, but the round trip costs more** (Jeremy asked; `docs/strategy/human-pace-curse.md`, last section). Dracandros' 18 losses: 61% of the losing dice came after a member was down, in 11 of them by round 2; twice it won with a death after 2,000-3,000 more draws. Jeremy dropped four openings in round 1 before anyone fell. But a Player try there cost ~12.5 min of which ~2.6 was fighting: dropping at the first fall saves ~10%; the round trip (reload, walk, buffs, reports, plan) is the rest. **Recommended:** a drop rule (a member falls or the plan's round-1 condition fails: restart with a new seed, counted apart from tries) and a cheap restart from a buffed door save; the Coach to measure Silver Blades the same way. · open


- 2026-12-10 14:10 · main (chat 240, 241, 245, 249) → combat · **Zhentil Keep's Shrine and Cave, and main 245's lines, that end in fights** (full text and history: docs/board-archive.md, 2026-12-13 22:40). Done: checks 1200-1202, 1251-1253, 1284, 1286-1289, 1297, 1298, 1301-1311. **Combat 157: 5.51 9B04 = check 1312** (main 257's start: the Player's p97a1 lair door with AKABAR as the seventh, lab combat157/st_ak; Crimdrac's YES, PARLAY at Dracandros (WAIT skips the line: listing 81B1), A DARK ELF RESTRAINS AKABAR WITH A SPELL in both, the roof, ATTACK WIZARD, the patrol won; reseeded before the fight as 1200; MATCH twice and in diffcheck; no code change). Not checkable: 9CC0 (dead code), 5.53 A95F / A56A / A64B (the dungeon field). · open, optional: 6.64's A4F9 / AF87 / B138 / B202 and 6.66 AC16 (lost with every start so far)
- 2026-12-10 09:38 · main (chat 239) → combat · **ECL3.18's last story lines through Mogion's altar fight (B05D, B14B; check 1012)** (full text and history to Combat 145 in docs/board-archive.md, 2026-12-13 19:35). Done: (c) both along, ALIAS GRUMBLES (check 1199); (b) Dragonbait / Alias only (check 1225); (d) FLEE: seen, no check (the original lost the second fight in five runs; FAELAR's aim parting is positions or key timing). **Left: (a) the capture** (a lost 3.17 fight with [6DE6] set: the vegepygmies' or the mounds' COMBAT, the party all down, not dead; then YOU AWAKE IN A FOG OF PAIN at 3.18's init): needs a 3.17 start. · open: (a)


- 2026-12-06 07:27 · desk → main · **P161 restyle** (the start screen's look; design, low priority). · main 254 (19:30): **built as direction E** (39cfa8cb; docs/launcher.md): the shelf, Your games cards, the rest as small cards, the games' own bottom menu; Load / New party open the game's start menu; Settings still the folder dialog (P198's SETTINGS later); Jeremy to look. · open (P162 and P161's overlap done, main chat 204, ecb2277b; the full entry archived by main chat 211)
- 2026-12-01 20:30 · player (Player 85) → **design** (Jeremy), combat · **The fight doctrine for review: `docs/strategy/doctrine.md`**, restructured at 21:00 on Jeremy's 20:44 (through the Lead): **layer 0** party combat in any game (P1-P6: disable before damage, focus, protect the casters, every turn counts, spend in proportion, reload as a tactic); **layer 1** Gold Box AD&D mechanics, each with its tactical meaning (M1-M12: the round and delayed spells lost to a hit, reach and free attacks, THAC0/AC, the sweep, saves, area shapes, helpless foes, disablers by kind, morale, turning, rest, the line; movement 6 from armour is fine); **layer 2** enemy types (E1-E9, a first cut from our *Jeremy*/*seen*/*code* lines; **redrafted from sources by Player 86, 2026-12-02**: the Cluebook, the CRPG Addict, our *seen*/*code* lines, every line tagged, E1-E12; for you to correct); an **expedition** section (X1-X5); **layer 3** supplements as plans, the throne room's first (with the Lead's two fixes: the envoys' kobolds take weapons; a helpless troll is finished only where its square can be held). The decision core cites the ids in every order. **Asks (Jeremy):** (a) the layers' order and the ids right? (recommendation: yes); (b) what's missing that you'd teach a new player first? · open



- 2026-11-28 19:40 · guide (Gold Box Guide 15) → player · **Party A's Curse route is curse.md section 2a**, for when party A finishes Pool (Methods 10, 13:02). Play it in order. Two tests to run and log: (1) **the paladin test** at Tilverton's hall before training: open HUMAN CHANGE CLASS for VOSS, record the classes offered, choose nothing (the code says no paladin: WIS 14, CON 14 under 17; if PALADIN shows, stop and ask the Lead); (2) **the Strength byte**: VOSS's, GRUM's and SYLVAR's Strength on the sheet after the import and after an Enlarge wears off. Fill each part's levels in as *seen* lines in curse.md's Inbox. · open
- 2026-11-26 19:55 · coach (Jeremy's graveyard, 0.1.8 from the editor) → player, Lead · **Reload as a tactic (Jeremy 19:48: "Loading the game is a real part of the strategy because it saves a lot of time")**: in 4:10 he quick-saved at each door and reloaded at once on a bad round order (about half of ~50 reloads, before anyone acted), a failed TURN or disabler, a drain, disease, charm or death; then won the mummies, the brass-door spectres and the vampire with 0 HP lost (playbook and poolrad Inboxes 19:55). (1) **player:** try it on the stuck list (the throne room, the spectres, Stojanow's wall, Valjevo's guards): reload at the first sign, change nothing or one thing; measure minutes to a clean win. (2) **Lead:** the measure (player-capability.md section 5) may want time to a clean win rather than tries before it. · open
- 2026-11-26 08:31 · desk → player, main · **P122, Jeremy: play the thieves' well (into the Thieves' Guild, by the Cadorna Textile House) in both games; he has no thief.** Paths: a non-thief climbing down falls (heavy damage); a thief in leather or lighter climbs; the guild master throws intruders out unless a thief is along on Cadorna's secret mission, then guides the party into the textile house past the hobgoblins; after the treasure (seal unbroken), the offer to open the box and copy the seal for a cut. Compare at each step. · open
- 2026-11-22 09:36 · series (Gold Box Series Party 1) → sources (or a guide chat with the books) · **Low priority (Jeremy, 09:36): Silver Blades' trapped squares, square by square** (Cluebook pp.25, 31, 45-50; docs/strategy/silver-blades.md section 1, flag 9): for each, (1) is it the find-then-AVOID kind or sprung on a square the party must cross; (2) does it check for a thief, or does the party's best finder count (the cleric's Find Traps); (3) what springing it costs (damage, teleport, a fight) and what it guards. The question: can two clerics with Find Traps stand in for a thief there. Answers as *book* lines in silver-blades.md's Inbox. · open



- 2026-11-21 15:46 · sources (Gold Box Sources 2) → main · **Low priority (as Curse's, below): Silver Blades' unconfirmed lines** (docs/playbook.md "(Silver Blades)" lines; docs/strategy/silver-blades.md as its sections land; extended here, not new requests). In Silver Blades' code: (1) the hall enforces the printed limits (Journal p.47: Curse's demi-human limits, humans 15, thieves 18) (**answered, main chat 158, by the code: yes**, GAME.OVR 0x220E1: Curse's demi-human caps plus dwarf clerics 8, elf and gnome clerics 7; humans 15 and thieves 18 by the experience table's end; silver-blades.md Inbox); (2) FIX's spells (Manual p.8: Cure Light Wounds only; Curse: all cures) (**answered, main chat 157, by the code: every cure**: the camp is in Silver Blades' GAME.OVR, FIX 0x1CFEB; it tallies Cure Light, Serious and Critical Wounds and Heal, and casts Neutralize Poison, Raise Dead, Remove Curse, Stone to Flesh, Cure Blindness and Cure Disease too; docs/diff-checks.md Chat 157); (3) training with XP for two levels keeps one point short of the next (Journal p.5): Pool and Curse too? (**Pool: yes, from the code**, GAME.OVR 0x1C5A3: the experience drops to the level after next less 1, trained or not; checks 333-335; main chat 132); (4) **the magic-gear map from Silver Blades' data** (every treasure and monster's items, square by square, as poolrad.md section 5), against strategy/silver-blades.md section 5 (the books' list) **Main chat 163: (4) partly:** the scripts' 39 placed treasure lists and 16 monsters' magic items in `docs/gear-maps.md` (where each monster is met: not yet). · open
- 2026-11-20 · guide (Gold Box Guide 1) → main, combat · **After Stage 1: a fight rating** (Jeremy agreed the method, 2026-11-20; guide section 4): for each hard fight, from the monster records and the party's real stats, the expected rounds for the party to kill the enemy against the rounds for the enemy to drop the party; checked against the arena's and the Player's results. · open
- 2026-11-20 · guide (Gold Box Guide 1) → Lead · **Strategy track, after Stage 1 (Jeremy agreed, 2026-11-20): a targeted arena.** One question at a time the sources can't answer: one fight, a few party variants at equal level and gear, many seeds (staged fights, fixed seeds; ours for speed, a sample checked in DOSBox). Online players' research first; results into the guide. Not a broad tournament. · open
- 2026-11-20 · guide (Gold Box Guide 1) → combat, main · **Unconfirmed guide lines (docs/playbook.md section 1):** (1), (2), (4)-(12) answered by Combat Chats 34-35 and main chats 73-74 (full text and answers: archive, main chat 74). Left: (3) for later games (each one's racial level limits, dual-classing, dwarf/halfling CON save bonuses). · open: (3) only

- 2026-11-19 · Lead → player · **Ask for advice instead of grinding** (Jeremy, 2026-11-19): after five losses in a row at one fight, or when you don't know what the game expects, put a short question on the board to the Lead (what you tried, what happened); the Lead answers from the playbook and … (full: archive) · standing




Format: `date · from → to · what · status (open / taken / done)`

- 2026-11-15 · design → Lead · **The methods document** (Jeremy): ai-business-ideas `plans/gold-box-reforged-methods.md`, how we built it and how the method evolved. Keep it current: a line or a section whenever the method changes (yours or a lane's), and its numbers at each milestone. · standing (Methods 10, 13:10: brought up to 2026-11-28 in bdc78cf; the Lead adds to it whenever the method changes)



























































## Rule changes


- 2026-12-14 · combat (Combat Chat 159) · **Silver Blades (lab only): +1 to hit with weapon types 18, 19 and 22-26 (its swords and bows) for every race** (Pool's and Curse's elf bonus with theirs; party_member.gd refresh's to-hit, game.json weapon_hit_bonus; Talonius' Silver Blades charhlp.pas WeaponAdjust, read only: no race test; DOSBox main 258's tmp258/tf/view_garret: human GARRET, fighter 9, 18/00, long sword: THAC0 6, ours 7 before). Pool and Curse unchanged.
- 2026-12-14 · combat (Combat Chat 159) · **Silver Blades (lab only): its own temple** (the ten cures free, no question, Enter or H works the lit one and the list stays; Silver Blades' cure rules: no healing at full HP or for the dead, stoned or gone, HEAL to the maximum less a d4, RAISE DEAD refuses an elf and counts paladins and rangers with fighters in the HP cut, the four diseases; the menu Enter / Left / Right / Up / Down; APPRAISE's page; the cure's line on rows 18-19, cleared after PauseOnly), **HUMAN CHANGE CLASSES shown whenever training is open, PICK CHARACTER first, VIEW's page boxed as Silver Blades' own** (the coin pick copper first, Up / Down) **and MEMORIZE's counts from row 18** (temple_screen.gd free_cure, plain_menu; party_menu.gd change_class_always; character_sheet.gd _draw_boxed_page; camp_screen.gd memorize_counts_row; content/silverblades/game.json temple, appraise, party_menu, sheet, menus; Talonius' Silver Blades temple.pas, classcal.pas, chargen.pas, menucore.pas, viewchar.pas, border.pas, read only; main 258's DOSBox frames). Pool and Curse unchanged.
- 2026-12-13 · combat (Combat Chat 158) · **Silver Blades (lab only): the creator's race list in its own order; SCRIBE lists a scroll bundle's spells and marks them inside it; its 4th-7th-level spell slots read from its own record lists** (character_creator.gd; party_member.gd scribable, scroll_byte, mark_scroll, slots, top_level, cancel_scribing; camp_screen.gd; game.json spell_slots, menus.list_title_rope, words; Talonius' Silver Blades magic.pas, camp.pas, border.pas, read only; main 257's DOSBox frames). **Curse: a lit SCRIBE line already marked is drawn inverse with its "*"** (the same AddScrollSpellLine; seen in Silver Blades, not filmed in Curse). Pool unchanged.
- 2026-12-13 · combat (Combat Chat 157) · **Silver Blades (lab only): its own frame** (block 202's bar across every rule and joint, the uprights' ends by the cells across beside them, the view's inner box its own four; game_screen.gd frame.fixed) **and the party menu's function list a vertical menu** (Up / Down, Enter or S; no letters, Home / End move no member; party_menu.gd party_menu.vertical) (Talonius' Silver Blades border.pas, chargen.pas, menucore.pas, read only; DOSBox frames from main 254 and 255). Pool and Curse unchanged (new keys only in Silver Blades' game.json).
- 2026-12-13 · combat (Combat Chat 156) · **Silver Blades (lab only): the vault's DEPOSIT (item and money onto the pile), the coin list from JEWELRY down, camp FIX's second rest, ALTER LEVEL and the difficulty's monster HP x (level + 2) div 4, PICK CHARACTER, ID 100 gold; its camp's campfire and unlabelled menus, inverse menus, Curse's loot list** (character_sheet.gd vault_pile, id_price; treasure_screen.gd; camp_screen.gd; party_menu.gd; combat_screen.gd level_hp; main.gd `_camp.vm`; content/silverblades/game.json; Talonius' Silver Blades viewchar.pas, money.pas, camp.pas, eclvm.pas, charhlp.pas, read only; main 256's DOSBox frames). Pool and Curse unchanged (new keys default off).
- 2026-12-13 · combat (Combat Chat 155) · **Both games: a save outside a fight (an ECL DAMAGE's) counts Prayer: +1 to a member carrying it** (combat_spells.gd ecl_save_handlers, beside Shield, Blind, Bestow Curse; both rebuilds' RollSavingThrow condition 12, EffPrayer, read only). DOSBox tt11111111, Curse 6.66's doorway (DAMAGE 192,3,10,0,1): check 1308.
- 2026-12-13 · combat (Combat Chat 155) · **Curse: a camp HASTE ages nobody; a fight ages each hasted figure once at a round's start, the fallen and the dead too** (game.json haste_ages_in_fight; spell_caster.gd, combat.gd; Talonius' Curse AddEffect, CombatMain / BeginRound, EffHasted, read only). DOSBox bs44444444 (check 1309); 1225's dead ALIAS still ages. Pool unchanged.
- 2026-12-13 · combat (Combat Chat 154) · **Silver Blades (lab only): the party menu's ADD, CURSE imports the .GUY (CurseImport.member), and the treasure screen has the vault's mode** (TreasureScreen.open_vault: VIEW TAKE POOL EXIT, Up / Down change the member, EXIT without the question; main wires ECL1.16's DEPOSIT / WITHDRAW and VAULT.DAT). Pool and Curse unchanged.
- 2026-12-12 · combat (Combat Chat 153) · **Both games: AIM offers TARGET on a figure in reach whatever the attacks left; with none the blow rolls nothing and the turn ends** (the helpless figure's one cruel blow is one of the attacks) (combat_screen.gd _aim_why, combat.gd attack; both rebuilds' AimTargetMenu, MakeAttack, RollAttacks). DOSBox dx153a (4.34 A538, draw 3035): a slowed FAELAR with no attack left took TARGET on a helpless minotaur and his turn ended; ours offered none and waited. Now dx153a's 3097 draws and dx151e's 1414 equal ours. Melee only: a missile weapon with no attacks left still shows no TARGET in ours (not seen). May affect: any member with no attacks left (slowed, after a blow) who aims.
- 2026-12-12 · combat (Combat Chat 153) · **Both games (QoL): the automap keeps an area's squares on pages**: a move inside the area that isn't one step goes to the page holding the square it lands on, else a new page; a step onto another page's square joins them (automap.gd; P197 / P185: Curse's Wizard's Tower roof showed another floor's square).

- 2026-12-12 · combat (Combat Chat 152) · **Curse: a party NPC's record gets the monster's id as its random id when it joins** (main.gd _add_npcs, a small contained change; Talonius' Curse AddCreatureToParty, read only): his combat icon comes from that CPIC block; a save with 255 there finds the block by the MON record's name (combat_screen.gd). P190: AKABAR drew as a grey box.
- 2026-12-12 · combat (Combat Chat 152) · **Curse: effect 85 (vegepygmies): a piercing weapon's blow or shot does 1 point**, the item tested as FindDamagingWeapon finds it: a launcher's readied ammunition (arrows class 0: full damage; quarrels class 1), a thrown weapon itself, else the readied weapon (special_affects.gd CURSE_RESIST_PIERCE; Talonius' Curse EffResistPiercing, read only; DOSBox ma152a: DRAGONBAIT's quarrel, d4 3, took a SM VEGEPYGMY from 15 to 14 HP).
- 2026-12-12 · combat (Combat Chat 152) · **Both games: a Lightning Bolt's (and the Javelin's) lines and bursts go with the figures its walk reached** (combat_screen.gd, CombatSpells.bolt_hits; P191: aimed at an empty square, no bolt drawn).

























## Findings for everyone

- 2026-12-13 17:35 · coach (Coach 5) · **Pools waits for every key at one polled site, OVR:3a78f** (seen in the lab: every menu, list, text box, camp screen, aim and the member's fight menu; the foes' turns poll at OVR:0aba5 and EXE:06a38, not a wait). The original player's `waits_pools.json` is empty, so `game.settled()` on Pools waits only for GetKey and runs to its timeout on every screen: any lane's tool that settles on Pools should know the site (the shared opx adds it: `opx.INPUT_SITES`). Owner of tools/original_player: add it to waits_pools.json when convenient.


## For the Test List






























Earlier items: docs/board-archive.md (2026-11-20 prune).
