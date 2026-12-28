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
| **Strategist** (plans the original's set fights ahead of the Player; plays nothing: no DOSBox, no keys, no saves; Jeremy 2026-12-18) | Claude Code on Jeremy's PC, clone `~/gbr/strat` | `docs/strategy/treasures-fight-plans.md` (and the next game's plans file) |
| Design office | claude.ai | no code; proposals and Jeremy's decisions (`ideas/game-modernizer.md`) |

Files not listed: whoever needs them asks here first.

**Opening posts for chats on claude.ai** (the feedback desk, Methods, any cloud chat; design office, 2026-11-16) include this line: "Attach ai-business-ideas with add_repo and clone it in the cloud workspace; the PC link has no internet and the Project's GitHub sync can't be read by path." (Lanes the Lead starts run on the PC and already have both repos.)

## Queues

- Combat (Lead 2026-12-28 04:02): 1. Silver Blades' 6 partly rows in completion.md: compare each open fight, win it in the original, post the won save to .lab/stuck/silver/ for main's after-fight pages. 2. Pools' rows the same, row by row. 3. Champions' rows the same. Parked: Pools' outdoor field cell by cell (no TpDice trace).





































































































































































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


- Lead: **running now** (2026-12-28 11:04): combat_259 (since 09:46);  (since ); main_312 (since 11:04). Updated at every start and end; a lane's own Now line changes only when it pushes.
- Guide: **Gold Box Guide 18 running** (2026-12-15 17:49, in the cloud with Jeremy): Savage Frontier, `docs/strategy/savage-frontier.md`: the party (2a), the first stretch (2b), the thief check (2c: none needed; Knock before Ascore), Gateway's route after Nesme (2d), **the NPCs and the firm budget (2e: refuse Brinshaar, Rishpal, Flint; the paladin fights in front for Siulajia; levels at each checkpoint)**, **Gateway's spells (2f: one pick a training: Stinking Cloud, then Knock and Mirror Image, Fireball and Hold Person, Dispel and Fireball; spells per hard fight)**. Next: the Banite temple's grade when the Player posts it; Treasures' late spells before Treasures.
- Series: **Gold Box Series Party 1 ended** (2026-11-21 20:50 - 2026-11-22 09:53, Jeremy in the chat): **the series party chosen (Jeremy, 09:51; a curiosity run):** two human fighters (one becomes a paladin in Curse after Hap), two human clerics, two human magic-users, no thief: `docs/strategy/series-party.md` (scores, the paladin's timing, each game's cost, open lines) and a pointer in the playbook's section 1. Pools Inbox: the antidote (any party gets it) and Dave's Challenge (no class required). Open requests (below): the Player's change-class test, main's XP split (Pool answered: the capped half is lost), sources' Silver Blades traps.
- Sources: **Gold Box Sources 3 ended** (19:35-20:25): Pools of Darkness done: docs/strategy/pools-of-darkness.md (What changed since Silver Blades, sections 1-6, For the lanes) and the playbook's "(Pools)" lines, approved by Jeremy; one low-priority request to main (below). All four Forgotten Realms games processed. Next: **Gold Box Series Party 1** (Jeremy, 20:22: the series-party recommendation in its own chat; opening post `series1-opening.md`).
- Combat: **Combat Chat 261 ended** (2026-12-28 09:46 - 11:59, unattended, on Opus; lab combat261_lab.tgz). **Code change from a difference: yes (two, Pools lab only).** Queue item 2, the Temple of Tyr's other fights (pools-changes §7.62; §7.54's list corrected: 0x9045 is the library's empty pile, main 322's): **(1) the fire elemental** 17/17 cells; **(2) the lamp and the armory's pile** equal after **fix A: Esc at TRADE TO? / TRADE WITH WHOM? leaves the pick** (game.json menus whom_esc_exits; character_sheet.gd); **(3) the undead priest's band** (PURSUE from the door) 39/39, both piles and journal 11; **(4) the temple plunder** equal after **fix B: the refresh re-reads the wall ahead** (ecl.json refresh_reads_wall_ahead: ours asked A STAIRCASE LEADS UPWARD at block 54's arrival); **(5) Brimwulf** 25/28: three wraiths on other cells (the original refuses slots on arena cells 24,11 / 24,10, floor by its build; cause open): known-differences, **open**; **(6) the banshee** not compared (the shriek's deaths are dice). Left: the random bands. Queue item 3 begun: **the Hill Giant Steading's four reachable fights** (§7.63, main's g323/g332 lab copies): the rear guard 16/16, Kardal's captors 29/29, the shaman 37/37 (his DAMAGE roll 15 / 14: dice), the dragons 20/20, every page after the wins equal. All new areas (Pools). content/pools game.json and ecl.json: one key each (Combat's rows). No DOSBox or Xvfb of this run left up.
- Coach: **Coach 58 ended** (run coach_58, 2026-12-26 03:11 - 04:12, unattended). **Player 642's three requests (Lead 03:11), each checked, pushed 03:27:** (1) uapr's 'xelez-dar foe' was the placeholder in `uapr H x --fight 18 12` ('x' fit xelez-dar's name): MONSTER optional with --fight, a part of a name needs 3 letters and one match, uapr prints what each name became (slot J: e12 7.8, e39 2.3); (2) `uac memorize` keeps the relearn queue (seen: UA's EXIT at SPELLS OK? clears it; the tool picks it again after the new spells; `--drop`); (3) `uaw route`/`go`/`where` name the whole event chain ('8,12 text+combat'), weighted as a fight. **Gate item 1 (seen in coach_ua, RAM saves at the load):** only a design file's character-race monster fights with saves 0 (xelez-dar); race-6 ones load their class table (Khulzond 5 6 7 5 8): uapr fixed; saves 0 is no sure save vs Fireball (full 2 of 3). **uakill:** lab fights of Khulzond's record marked DEAD never ended while a member read TURNED (on the foes' side, likely charmed): uakill now warns (Player 644's e12/e39 ended fine). Item 2 (CLOUDKILL) set aside: no caster with it in the lab. **install.sh done 04:02** (Coach 56-58). Lab: :92 pid 299096 at GEO008 10,14 on slot D (restored), no override. No background jobs. Push not diffchecked (tools/docs only). Difference from the original needing a code change: no (tool fixes only).
- Rematch: **Rematch 23 ended** (2026-12-24 03:50 - 03:53, unattended). **Two more doors under 2, from the Player's saves (to Player 550):** **P5** at the palace's front door (16:8B26) **1.9** (own 2.3; 6.7 without the enchanted aurak): only out of uniform on ENTER, or ATTACK in uniform without the Clay Pass; the Player went in with both. **'Vhlarr magnar!'** (20:A447, forced, first ring 1,5 / 2,5) **1.2** (own 1.1; 6.1 without the dark wizard): **the first row under 2 the Player fought, and the result agrees**: lost twice, won with Power Word Stun on the dark wizard (Player 548 try 2). Jeremy's copies: `rematch/.lab/for-jeremy/saves/dq-palace-{door,vhlarr}/` (slot H, README). `darkqueen-pr.md`, 'Door saves from the Player's saves'. No gorgon or undead fight after 547: `STONE_FAIL` stays assumed; no TURN film. Lab untouched: Xvfb :98 pid 2001878. No difference from the original; no code change. Next: the vampires, the high cleric, the inquisitor, the palace's other rows, as the Player reaches them.
- Player: **Player 659 ended (run player_660, 2026-12-26 10:05 - 10:07; unattended): the rules draft's review folded in.** `docs/strategy/rules.md` now carries the Lead's five points (10:05): priority 2's example is Heirs with its shipped party; the four conflicts confirmed; "look it up" kept in D (the cluebook and one online search before try 2); "fixes its own tool faults" replaced (a tool fault to the Coach; the Player builds nothing); marked reviewed by the Lead 2026-12-26. Next: Jeremy's approval. **Queue empty; the Lead holds the lane** until the next item. Docs only; no DOSBox started; :96 untouched; no background jobs. No difference from the original; no code change.
- Strategist: **Strategist 11 ended** (2026-12-24 23:49 - 2026-12-25 00:10, unattended): **a doctrine for enchanted draconians** (Lead 23:5x). From DQK.EXE (*code*): "enchanted" is **magic resistance** (record +204: kapak 60, bozak 70, sivak 80, aurak 90; a spell fails on d100 <= MR + 5 x (11 - caster level): 1 in 4 to 3 in 5 at our levels 17-18); every weapon hurts them; Death Spell never over 8 HD, PWK never over 60 max HP (no sivak, no aurak); bozak zap = its Fire Shield (2x the blow, 10 rounds, Dispel 80%); bursts are spells (bozak Ice Storm r2, sivak Meteor Swarm); aurak: 1st death wipes its spells, 2nd (or 6 rounds) the new form, 3 rounds later **16d8 on its 8 neighbours, its own side too**; its zap 8d8 on one adjacent enemy. Entry "Enchanted draconians" in `docs/strategy/dqk-combat-doctrine.md` (formation, rounds 1-2, step-away, spells) + the 21 fights ahead with PR (as dqrace counts / weapons only; calibrated on A2 2.1/0.5, A41 0.8/0.2, A39 0.6/0.1: all lost); code notes `darkqueen-fight-plans.md` §7.9; lab `~/gbr/strat_lab/s11/`. No play; no difference from the original (none looked for); no background jobs.
- Main: **Main chat 334 ended** (2026-12-28 09:31-11:00, unattended; lab `data/c334`, `data/g334`; archive `.lab/lab334.tar.gz`). **Code change from a difference: yes (three), pushed through the gate (66/66, 107/107 fast).** (1) **Pools: a picture drawn before a NEW_ECL holds its frame at the new block's prompts** (main.gd `_pic_drawn`, ecl.json `new_ecl_stops_picture_turn`; Talonius' Pools EclInit clears eclPicShown): Kalistes' Parlor's 'GIVE ME THE RING' equal (main 333's 'plain view' was PIC 44's first frame, the empty floor); pools-changes 7.55, the known-differences line marked fixed. (2) **Pools' temple YES NO take Enter as the lit word** (scripts/temple_screen.gd, **Combat's file, small**: menus `temple_yes_no_enter`) and (3) **its VIEW opens on ITEMS** (menus first_word_on_open `temple_view`), seen at Elminster's HEAL (7.59). Equal: Limbo's 'I WAS HOPING ... SHAL' (a lab party of eight, `g334/sv/H_g67e`; 7.59); the pages after fights in Kalistes' Temple (guards, altar and Traned, vial; 7.56), the Descent (captive, legions; 7.57), Manshoon's Tower level 2 (7.58), Myth Drannor's ambush (7.60); the Beholder's hall gate and the palace's dragons (7.61). completion rows 2, 12, 13, 15, 18, 19. **Not fixed (Combat's; request below):** Pools' temple VIEW / items menus (TRADE, SELL, ID; known-differences), a weapon kept readied after ours' QUICK, the original's CONTINUE BATTLE? with allies up (7.60). Coverage none new (rank334 = rank333). Champions: nothing new (task 4's not-seen are fights). No DOSBox or Godot of main's left running.











































































































































































































































































































































## Requests to another lane






- 2026-12-28 10:38 · main (chat 334) → **combat** · **Pools (lab only), two from main 334's runs; frames in `~/gbr/lab/data/g334`:** (1) **The temple's VIEW and items menus** (Elminster's camp HEAL; `pd/lve_H_g67e` against `o_lve` k70-k76; pools-changes 7.59): the original's VIEW menu there is ITEMS DROP EXIT and its items menu READY DROP HALVE JOIN EXIT; ours ITEMS TRADE DROP EXIT and READY TRADE DROP HALVE JOIN SELL ID EXIT. SELL / ID: Talonius' Pools viewchar.pas (read only) adds them only IN_SHOP with healerRequest not 1, and a Pools temple is a healer request (eclvm.pas EclCombat → TempleMainMenu). TRADE: no rule found (its condition reads as met for a PC with money; the pile's VIEW shows it, `pd/al2_H_al` k19): please look. (Main 334 fixed in temple_screen.gd, small: the temple's YES NO take Enter (menus temple_yes_no_enter), and Pools' first_word_on_open temple_view.) (2) **A weapon readied in ours' QUICK fight stays readied after it**: Kalistes' Temple's guards (`pd/al2_H_al` against `o_al4` k19-k23: HALDOR ends on 2 JAVELINS, the original on his SCIMITAR), as main 333's `g333/o_ka1` (a DAGGER; `ka2` kept the sword in both). Whether the original re-readies the melee weapon after a fight, or never switches under QUICK, is yours to find. (3) **CONTINUE BATTLE?** (Myth Drannor's ambush, `pd/m10b_H_m10` against `o_m10b` k15-k19; pools-changes 7.60): after the lab's `foesz=*` the original asked CONTINUE BATTLE? YES NO with the knights (the party's side) still up; ours went straight to the won page. Maybe the lab's win only; yours to judge. · open
- 2026-12-27 04:53 · combat (Combat 246) → **main** (low) · **bot.gd's _restore_drained looks for spell 56 and Pool's 0x74**: right for Pool, but in Silver and Pools 56 is Harm, and Pools' Restoration is 102 with its own drained record (peak level 0x15F). If the bot ever plays those, take the id from `LevelDrain.restoration_id()` and restore with `LevelDrain.restore_any(...)` (both in combat's level_drain.gd). · main 329: not taken (the bot plays Pool only; a bot.gd change needs refcheck) · open · main 333: not taken (low; the bot doesn't play Silver or Pools) · main 334: not taken (low; the bot plays Pool only)
- 2026-12-26 14:07 · main (chat 310) → **player** · **Silver's partly index, row 12's gyno-sphinx cell:** `H_p141s_d3_sphinx` (11,0 E) reaches no sphinx: in the original (olab, `c310/st310/sph`, `sph2`: m up up right up) 12,0, 13,0 and 13,1 run no event, as in ours. ECL2.65 0x8A46 exits when [4C91] bit 32 is set (freed or fought), so the save is likely after the sphinx. If an earlier save (before the cell) exists, please add it to the index; else the row stays open. · open






- 2026-12-23 08:46 · P241 · desk → design (combat + main to estimate) · **Jeremy is considering a modern-resolution layout** (bigger mini-map, etc.): smaller party-list text in the same font means a finer canvas than 320x200 (art 2x, text 1x). Desk: an optional MODERN LAYOUT, the original's the default, walking screen first. **Parked (Jeremy 08:49): ideas pile; if taken up, only the party list on the right shrinks, for a bigger mini-map (and optional menu items).** · parked





- 2026-12-20 16:11 · main (chat 273) → **combat** · **Champions' monster effect ids (lab only)**: built and seen by combat 188-195 (the full thread in docs/board-archive.md, archived 2026-12-22 by Combat 206). **Still without a rule:** TURN by 0x101 (low: only a class-changed human, no save has one) · open
- 2026-12-20 14:02 · main (chat 272) → **combat** · **Champions' fight screen at Jelek's ambush (lab only)**: (1)-(5), YELL built and seen by combat 188-195 (the full thread in docs/board-archive.md, archived 2026-12-22 by Combat 206). **Open:** TURN by record 0x101 (low); (4)'s F13 dragon facing not compared · open






















- 2026-12-17 08:44 · desk → main (content) + combat (automap) · **P218:** Silver Blades' automap: UNNAMED AREA, a stray square apart from the party's. content/silverblades/ has no areas.json or wall_marks.json (Curse's P171/P172); check the per-area squares (P182/P215) for it too. · main 266: **areas.json, the four blocks walked so far** (New Verdigris ECL1.16, the Ruins 1.32, the Well 1.33, the headquarters 1.34; unconfirmed). and **wall_marks.json** (all 95 WALLDEF1-3 pictures sorted by eye; doors now on the mini-map at 3,4). Open: **main** the other blocks' names as they're walked, (the marks checked against the maps' door bits); **combat** the stray square: the ruins' 13 zones are one ECL block on several maps (zone [4C4B]; the step script ECL1.32 9A1C), so the per-area split may need the zone. · main 267: no block walked past the four within the Lead's scope (to the Mines' entrance): the rest waits for the scope · main 268: nothing walked (the scope as before) · main 275: nothing walked in Silver (Champions first) · main 276: only the headquarters' locked door (a poke), no new block · main 277: the headquarters' west wing walked (block 34, already named), no new block · main 279: the town (block 16) and ruins only, no new block · main 280: the Well and HQ by poke, no new block · main 281: **2:51 The Mines: Temple Level, 2:52 The Temple of Tyr** (walked: section 32; unconfirmed) · main 282: **2:49 The Mines: Levels 1-4, 2:50 The Mines: Levels 5-8** (walked: section 33; unconfirmed) · main 283: **2:64-2:66 The Dungeon, 2:68 The Drider Base** (walked: section 34; unconfirmed) · main 284: **3:80, 3:82 The Ice Crevasses, 3:81 The Frost Giant Village** (walked: section 35; unconfirmed) · main 285-287: **3:96 The Castle, 3:97 The Castle's Middle Level, 3:98 The Castle's Upper Level, 3:99 The Dreadlord's Sanctum** (walked: sections 36-40; unconfirmed) · combat (Combat 232, code only): the ruins' zones are Combat 179's stitching (P232: one RUINS map by the place line's square, done); the stray square of Jeremy's 12-17 screenshot (a new game's New Verdigris) not reproduced yet: wants ours from a new game, its first steps and the automap. · main 319: nothing walked in Silver · main 329: nothing walked in Silver · main 333: **main's part done**: every walkable block named (ECL1.3 the intro demo, 2.17 the opening dream and 2.48 the lift's menu have no walk) · open (combat: the stray square)

















Format: `date · from → to · what · status (open / taken / done)`

























## Rule changes

- 2026-12-28 · combat (Combat Chat 261) · **Pools (lab only): Esc at TRADE TO? and TRADE WITH WHOM? leaves the pick as EXIT** (game.json menus whom_esc_exits; character_sheet.gd; DOSBox the Temple of Tyr's armory pile, lab combat259/pd lm k131-k133, pr k24-k28; Talonius' Pools SelectChar, read only). Before: Pool's rule (no one lit, the pick stays); Pool, Curse, Silver unchanged.
- 2026-12-28 · combat (Combat Chat 261) · **Pools (lab only): a script's refresh (CALL 1) re-reads the wall ahead** (ecl.json refresh_reads_wall_ahead, as Curse's; DOSBox the Temple of Tyr's stairs to block 54, pl k25; Talonius' Pools eclmenu.pas UpdateEclDisplay, read only). Before: the wall ahead kept from the last step or turn.
- 2026-12-28 · combat (Combat Chat 259) · **Silver Blades: the pile drops item kinds 55-57 (the giants' boulders) once the experience is counted** (content/silverblades pile_drops_types; spoils.gd gather; Talonius' Silver postcbt.pas PurgeTreasureItems, read only; DOSBox: the Dungeon's fire giants, TAKE straight to the coins; their +1 still counts in the 4351 each). Before: 6 BOULDERS listed on TAKE.
- 2026-12-28 · combat (Combat Chat 259) · **Silver, Death Knights, Pools: Esc / EXIT from the treasure's item list straight from the menu (no money) come back on the shared light** (loot list_exit_keeps_light; treasure_screen.gd; DOSBox Silver level 5's secret compartment, two boots, lab combat259 sb/op bq4, br4, br7, br10): Esc with TAKE lit -> VIEW, with EXIT lit -> TAKE; EXIT -> TAKE. Before: TAKE every time (Pool's rule, kept for Pool, Curse, Champions).
- 2026-12-28 · combat (Combat Chat 259) · **Silver, Pools: Left / Right move the light at the treasure's ITEMS: TAKE EXIT, wrapping** (list_arrows_move, as main 322's camp lists; treasure_screen.gd; DOSBox Silver br6, br12-br14). Before: the light stayed (Pool's).
- 2026-12-28 · combat (Combat Chat 259) · **Pools (lab only): a fight's share adds the paladin's and the ranger's 10% and the cleric's at WIS 15** (content/pools xp_bonus_paladin_ranger, xp_bonus_cleric_over 14, as Silver's; party_member.gd gain_experience; Talonius' Pools postcbt.pas AwardExperience, read only; DOSBox the breach: KELVAN, a ranger, +21797 of 19816). Before: Pool's (no paladin or ranger bonus, the cleric's at 16).
- 2026-12-28 · combat (Combat Chat 257) · **Pools: TREASURE's item id 255 is a random scroll** (scripts/ecl_vm.gd _treasure_by_ids, shared core: small, this lane; content/pools shop_tables random_scroll, the shop's builder; Talonius' Pools eclvm.pas EclTreasure, eclmenu.pas EclBuildRandomScroll, read only): a +1 MAGE SCROLL with three magic-user spells (each a d126 rolled again), made at the TREASURE; its plus counts 400 in the share. Seen: Kimarr's share 8658 (main 331 g331 pd/kl1 k13), ours now 8658 (was 8591). Death Knights unchanged.
- 2026-12-28 · combat (Combat Chat 257) · **Pools: the round stops when a side empties** (content/pools side_empty_ends_round; combat.gd next_turn; Talonius' Pools combat.pas CombatMain, read only): after the action that leaves a side with no figure in play (the last foe fallen, dying or gone, or the whole party down), the round's other turns are dropped, its end runs and CONTINUE BATTLE is asked (or the fight is lost); once a fight, after YES the rounds play out. Seen in main 330's pdlab pokes (ended after the first member's action); ours combat257 o_qd3p. Pool, Curse, Silver unchanged (they play the round out).
- 2026-12-28 · combat (Combat Chat 256) · **Every game: a monster's experience award is unsigned** (scripts/game/party_member.gd decode_u16 at 0xB8; xpAward a Word in Talonius' Pool, Curse, Silver and Pools types.pas, read only). Pools' TANETAL 44000, KALISTES 45000, GOTHMENES 46000 counted as negative before; main 328's Tanetal fight: ours 20016 each (was 9094), the original's 24580 with one member down and the throws' pluses.
- 2026-12-28 · combat (Combat Chat 256) · **Pools (lab only): the wilderness field's river comes from the script's cell 0x33** (content/pools pools_wild river_cell; PoolsWild.river_cell; main.gd; Talonius' Pools types.pas placeRiver, read only; ECL1.3, 1.17, 1.25, 1.51, 1.80 write it). DOSBox combat256 r7/s0 k01-k02 (the Moonsea's river square (1,6)); ours u4. Before: never a river (Death Knights' 0x49F3 read).
- 2026-12-28 · combat (Combat Chat 256) · **Champions: AIM boxes every square of a large figure; NEXT / PREV fly the box** (content/champions fight_menu box_footprint, aim_box_flight; DOSBox combat256 ch/nf f001-f003, nf4 x001-x055, s/n2: SIR LEBAUM's MINOTAURs). Before: one square, and the box jumped.
- 2026-12-27 · combat (Combat Chat 255) · **Death Knights: AIM's NEXT / PREV fly a one-square box to the new figure, then box it whole** (content/deathknights fight_menu aim_box_flight; DOSBox combat255 dk/nf f0092, f0096-f0099, Kalaman's blue dragons). In the curse-view games (Curse, Pools, Death Knights) the flight's view lands by combat.gd view_flight (a long one centred on its end: Talonius' Pools charhlp.pas CombatAnimateMovingIcon), then the aim within 3. Before: the box jumped.
- 2026-12-27 · combat (Combat Chat 255) · **Curse: AIM boxes every square of a large figure; NEXT / PREV fly the box** (content/curse fight_menu box_footprint, aim_box_flight; DOSBox combat255 cu/ n7391_03, n16578_02, n7962_02, n1397_02; Talonius' Curse cbtacts.pas AdvanceAimTarget, cbtmap.pas DrawCursorCell). Before: one box, and it jumped.
- 2026-12-27 · combat (Combat Chat 255) · **Pools (lab only): AIM boxes every square of a large figure; NEXT / PREV fly the box; an aim off the screen keeps the view on the field** (content/pools fight_menu box_footprint, aim_box_flight; combat_screen.gd _show_aim, _land_box_flight; DOSBox combat255 pd/aim k03, pd/fl n2_02-n6_02; Talonius' Pools cbtacts.pas AdvanceAimTarget, cbtmap.pas ScrollView / BuildViewBuffer: the centre within 3..46, 3..21). Before: one box, it jumped, and an aim at row 23 showed two grey rows past the field.
- 2026-12-27 · combat (Combat Chat 255) · **Pools (lab only): a fight off the 3D view is fought on the wilderness field; Monster Summoning gates in only on its open ground** (content/pools pools_wild: GAME.EXE image 0xDD2E / 0xA7EC; Battlefield.plain_ground; Talonius' Pools combatst.pas BuildWildernessArena, magic.pas SpellMonsterSummoning: terrain 69 outdoors, 23 in a dungeon). DOSBox combat254 pd/f1, f13 (grass, rocks, a two-square tree; two GREAT BASILISKs at HALDOR's NE and E, a tree's square passed over); ours combat255 a5, d5. Before: the outdoor fight on the map's own field.

- 2026-12-27 · combat (Combat Chat 254) · **Pool and Silver Blades: AIM's NEXT / PREV fly a one-square box from the last figure to the new one, then box the whole figure; the view moves by the flight's rule** (game.json fight_menu aim_box_flight; combat_screen.gd _box_flight, _box_flight_plan; Talonius' Pool v1.3 and Silver cbtacts.pas AdvanceAimTarget, CombatAnimateMovingIcon with pace 0, read only; DOSBox combat254 Pool pool/pf1_03, pf2_02, pf3_02, about 0.1 s; Silver op/fl3_02, fl4_02; the Lead's 20:10 answer). A key during the flight lands it. Before: the box jumped; off the view, the view centred on the new figure.
- 2026-12-27 · combat (Combat Chat 254) · **Pool and Silver Blades: AIM's grey box covers every square of a large figure** (content/poolrad/game.json, content/silverblades/game.json fight_menu box_footprint, as Death Knights'; Talonius' Pool v1.3 and Silver cbtmap.pas DisplayMapViewCentered, read only; DOSBox combat254: Silver's IRON GOLEM op/b6, b9; Pool's 2:20 ogres and trolls pool/p05, p07-p10; ours u2 k17, up1 k07-k13). Before: one box, on the figure's first square.
- 2026-12-27 · combat (Combat Chat 253) · **Silver Blades: in a fight a scroll's OOPS ends the turn and spends the spell; an aborted item spell is spent** (content/silverblades/game.json item_use oops_in_fight, abort_spends; Pools' code from Combat 252). Seen in DOSBox (combat253, DURGIN's scroll in the Vault fight); read in Talonius' Silver viewchar.pas UseItem. Before: a thief over 10 always cast from a scroll in a fight.
- 2026-12-27 · combat (Combat Chat 252) · **Pools (lab only): scrolls as the original's**: USE lists a scroll's spells for any reader, CAST by a member with no cleric or magic-user level says OOPS! (a thief over 9 reads 3 in 4), in a fight the OOPS ends the turn and spends the spell; an aborted item spell is spent; a scroll counts word 1 down (102, 101, 100) and no longer vanishes at its first spell; the scroll's page has no rope; USE IT? lights YES (content/pools/game.json item_use oops_at_cast, oops_in_fight, abort_spends, use_yes, uses_first, char_s / pause_s; scroll_count; character_sheet.gd scroll_oops, _use_pick, the page's frame; combat_screen.gd _on_scroll_oops, _abort_spell). Seen in DOSBox (combat252 pdlab, RAIZEL's scroll); Silver reads the same for the fight's OOPS and the abort, not set there.
- 2026-12-27 · combat (Combat Chat 251) · **Pools (lab only): an item casts its own spell id; the aim after USE clears USES AN ITEM; monsters carry their MON1ITM items; every monster item goes on the pile and stacks join** (content/pools/game.json item_spell_direct, fight_menu item_aim_clears_message, monster_item_def 17, monster_items_all, loot_join; party_member.gd load_monster, combat_screen.gd, spoils.gd _join; Talonius' Pools viewchar.pas UseItem, saveload.pas LoadCreatureData, postcbt.pas DetermineLootExp and CoalesceItem, read only; DOSBox lab combat251, Manshoon's gate: the Wand of Paralyzation paralyzes, a Zhentil warrior AC -3 with a long sword, 11560 each and the original's TAKE ITEMS pages). Before: Pool's item-spell rule (a wand of paralyzation cast Cause Blindness), monsters without weapons or armour, Pool's d10 for their items.
- 2026-12-27 · combat (Combat Chat 250) · **Pools (lab only): a drain's recount does all of RecalcClassStats**: thief skills from GAME.EXE's tables, the class mask (an earlier class under the hit dice too) and the readied items it no longer allows unreadied (not cursed ones), the known spells a cleric's, a paladin's (above 8) or a ranger's (above 7) slots open, a readied special 0x81 item doubles the magic-user's 5th level, a readied special 0x86 item adds the Constitution's item bonus to save 0 per class held, the earlier class's attacks set again by its own level, the hit dice raised (level_drain.gd, game.json drain_pools thief_at, class_mask_bits_at; Talonius' Pools classcal.pas, read only; 266 records of the lab's saves; DOSBox combat250 NESSA 25 to 24, 5th level 10 kept). Before: the 5th level 5 after a drain, no thief skills, the class mask as loaded.
- 2026-12-27 · combat (Combat Chat 249) · **Every game: a fallen figure's skull goes on every square of its footprint** (combat_screen.gd; every rebuild's CreatureDowned loops the footprint: Talonius' Pool v1.3, Curse, Silver Blades, Pools cbtmap.pas, read only; DOSBox lab combat249 o_v5 b08: Pools' MINION OF BANE, two squares, two skulls). Before: one skull on the top-left square.
- 2026-12-27 · combat (Combat Chat 249) · **Pools (lab only): COMSPR in Pools' own order** (game.json comspr_blocks, combat_art.gd sprite: 4 the spark, 5 the crackle, 6 the rock, 7 the sling stone, 8 sparkles, 9 skull, 10 explosion; Talonius' Pools combatst.pas, cbtacts.pas AnimateMissile, charhlp.pas, read only; DOSBox o_w3: the spark and sparkles; o_v5: the explosion, the skull); **Fireball, 64, 74 and Delayed Blast fly the flame (COMSPR 17-19, by direction)** (flame_flight_spells; o_v5 b00); Pools' missile item types (missile_pictures). Before: Pool's numbers (a spell's sparkles drew the skull).
- 2026-12-27 · combat (Combat Chat 249) · **Pools (lab only): Stinking Cloud and Cloudkill drawn as COMSPR 12 / 13 over the covered ground** (game.json cloud_sprites; Talonius' Pools gdconsts.pas terrains 29 / 28, cbtmap.pas DrawTerrainCell, read only; DOSBox o_r6 c02, o_t6 k00; ours u_cl2 k62). Before: the field tile 38 / 36, none in the dungeon sets (bare floor).
- 2026-12-27 · combat (Combat Chat 248) · **Pools (lab only): Remove Curse (43, 89) takes effect 43 with IS CURED and IS UN-CURSED, else unreadies the first cursed item (still cursed) HAS AN ITEM UN-CURSED; in a fight too, Curse's and Silver's as well** (game.json camp_spells, remove_curse_effect; spell_caster.gd _curse_remove_curse, combat_spells.gd; Talonius' Pools magic.pas, read only; not filmed). Before: Pool's in camp; in a fight the table's effect.
- 2026-12-27 · combat (Combat Chat 248) · **Pools (lab only): the record's spell resistance byte 0x1EB for every spell: a d100 at or under it + 5 x (11 - the caster's level), an Integer, cancels an effect being added or a spell's damage** (game.json magic_resistance_byte 491, resistance_integer; special_affects.gd, Silver's path; Talonius' Pools fxengine.pas CheckSpellResistance, read only; ours u_mr2: the Pet of Kalistes 85 against NESSA level 25, 15). Before: only for the kill spells.
- 2026-12-27 · combat (Combat Chat 248) · **Pools (lab only): Flesh to Stone (114) IS TURNED TO STONE on a failed save, nothing on a made one or a resisted spell; Iron Skin IS PROTECTED, Fire Touch IS COVERED IN FLAME** (game.json pools_kills flesh_to_stone, spell_words; DOSBox o_p14, o_p4, o_p7). Before: the table's effect, no line.
- 2026-12-27 · combat (Combat Chat 248) · **Pools (lab only): Otto's Irresistible Dance (121): a to-hit roll, then a lost turn (effect 27 ends the turn as it starts) and the dance (every save fails, AC 4 worse), BEGINS TO DANCE WILDLY; Iron Skin AC 4 better** (game.json otto_dance, turn_lost_effects, ac_effects; combat.gd turn_lost; DOSBox o_q3, o_u17). Before: the table's effect.
- 2026-12-27 · combat (Combat Chat 248) · **Pools (lab only): Mass Invisibility (116) only on the caster's side and none with a foe within 1 in sight, IS INVISIBLE (SPELL)** (game.json mass_invisibility; DOSBox o_r3). Before: every target.
- 2026-12-27 · combat (Combat Chat 248) · **Pools (lab only): Mass Charm (120): hit dice up to twice the caster's level; the caster's side passed over (o_s2: no line); without the charmable bit 0x1A5 & 2 or larger than 1 IS UNAFFECTED; else a save vs spells at -2, IS CHARMED** (game.json mass_charm; Talonius' Pools magic.pas, read only; the enemy branch not filmed: the finale's live minion not offered at aim). Before: every target charmed by the table.
- 2026-12-27 · combat (Combat Chat 248) · **Pools (lab only): Blade Barrier (101): four squares from the aim (the aim, E, SE, S) for 3 x the caster's level rounds; a save vs spells as it is laid, then at each round's end and after each step 8d8 FROM MAGIC with no save (IS CUT BY KNIVES first), unless spell resistance; the computer won't step in unless turned; COMSPR 14 drawn over the ground** (game.json blade_barrier; combat_spells.gd _lay_barrier, combat.gd, combat_screen.gd; DOSBox o_bb3 k01, o_bb5, o_bb6 988.9: ALWYN TAKES 36 POINTS OF DAMAGE FROM MAGIC). Before: nothing on the field.
- 2026-12-27 · combat (Combat Chat 248) · **Pools (lab only): Energy Drain (103) drains the first target one level, no save** (game.json energy_drain; Combat.drain, Pools' drain; Talonius' Pools, read only; not filmed as a spell). Before: the table's effect.
- 2026-12-27 · combat (Combat Chat 248) · **Champions (lab only): the treasure holds every defeated monster's items** (game.json monster_items_all; main 320's request; Talonius' Silver postcbt.pas DetermineLootExp, read only; Skyla's fight: page 1 as the original's o10_o22). Before: only some.
- 2026-12-27 · combat (Combat Chat 248) · **Pools (lab only): Slay Living by its own form**: spell resistance, then slain on a failed save without the immunity bit 0x1A5 & 8, else 2d8+1 FROM MAGIC (game.json pools_kills slay_living; combat_spells.gd pools_slay_living; DOSBox o_m5: MINION OF BANE 9 FROM MAGIC). Before: Curse's form.
- 2026-12-27 · combat (Combat Chat 248) · **Pools (lab only): Delayed Blast Fireball (115) goes off at once, Fireball's handler plus the level; a figure with the immunity bit only GOES DOWN** (game.json spell_as, delayed_blast_now, down_only_immune; DOSBox o_n6). Before: the delay asked.
- 2026-12-27 · combat (Combat Chat 248) · **Pools (lab only): Globe of Invulnerability and Mind Blank say IS PROTECTED** (game.json spell_words; DOSBox o_g2, o_g6); **Power Word Blind blinds within 100 maximum HP, IS BLINDED** (power_word_blind; o_g9). Before: no line, or nothing.
- 2026-12-27 · combat (Combat Chat 248) · **Pools (lab only): Meteor Swarm, four meteors on the aim's diagonals, each its own blast** (game.json meteor_swarm; combat_spells.gd meteor_swarm; DOSBox o_ms4, ours u_m2 the same order). Before: nothing.
- 2026-12-27 · main (chat 321) · **Pools (lab only): the refresh CALL clears the picture flags when it redraws** (ecl.json refresh_clears_picture, as Death Knights'; DOSBox pdlab g321 tyA k18-k19: Tyr's bell tower, the ghostly woman after PICTURE 113). Before: the old picture's flag hid the figure.
- 2026-12-27 · main (chat 321) · **Pools (lab only): a redraw also clears the picture and figure flags** (ecl.json exit_redraws_moved, ecl_vm.gd; DOSBox pdlab g321 fA k37-k40: the Fire Giant Cave's cave-in). Before: CLEAR_TEXT_EXIT drew the place line again.
- 2026-12-27 · main (chat 321) · **Pools (lab only): a script's DAMAGE hits only members in play** (ecl.json damage_in_play_only, ecl_vm.gd _hurt; DOSBox pdlab g321 kD2 k07-k08: Taydome's cloth). Before: an unconscious member was hit too.
- 2026-12-27 · combat (Combat Chat 247) · **Pools (lab only): after a COMBAT the comparison flags are EQ unless the party fled, and the loaded-monster count is 0**; LOAD_MON's first copy only below 48 (ecl.json post_combat_compare, post_combat_clears_count, load_mon_first_below; ecl_vm.gd _post_combat_rules; DOSBox o_fn1w2). Before: the flags left as the last compare set them.
- 2026-12-27 · combat (Combat Chat 247) · **Pools (lab only): the bank cell [0002] is the anti-magic shell** (ecl.json banks to 0x49E5): no CAST inside (DOSBox o_am4 k17). Before: CAST offered.
- 2026-12-27 · combat (Combat Chat 247) · **Every game: an empty answer to INPUT_STRING is stored as one space** (ecl_vm.gd answer_input; all four rebuilds; seen in Pools, o_fn1w4 k04-k05). Before: an empty string (a script comparing with ' ' took the other branch).
- 2026-12-27 · combat (Combat Chat 247) · **Pools (lab only): Destruction (104) and Power Word Kill (125) by their own handler** (game.json pools_kills; combat_spells.gd pools_kill): no save; spell resistance 0x1EB, a mirror image; Destruction's immunity bit 0x1A5 & 8 IS UNAFFECTED, else IS DESTROYED (gone); PWK a first target of 11-60 max HP, else all of 10 or less, IS SLAIN. **A gone figure leaves no body** (gone_leaves_no_body). Before: nothing happened; a body drawn.
- 2026-12-27 · combat (Combat Chat 246) · **Pools (lab only): Monster Summoning (126) brings the fight's reserve in on the caster's side**: two at most, the first reserve figure stepping round each combatant in turn (N, NE ... NW), on a free floor square it fits; GATES IN; none: SUMMONS IS NOT ANSWERED (game.json monster_summoning_id; combat.gd summon_reserve; Talonius' Pools magic.pas, read only; DOSBox combat246 o_sm/c2 b08_03, b08_05; ours u_sm5). Before: nothing.
- 2026-12-27 · combat (Combat Chat 246) · **A scroll's spell that needs no target prints no USES AN ITEM** (combat_screen.gd; DOSBox combat246 o_sm: NESSA's scroll, the spell's lines only). Before: USES AN ITEM first.
- 2026-12-27 · combat (Combat Chat 246) · **Pools (lab only): a level drain by Pools' rules** (game.json drain_pools; level_drain.gd drain_pools / restore_pools; XP to the middle of the level below, the HP by the level's die, peak and old levels kept for Restoration, THAC0, attacks, slots and saves recounted, spells over the new slots forgotten; GETS DRAINED; Talonius' Pools charhlp.pas, read only; DOSBox combat246 o_sm: HALDOR, ALWYN; ours every field equal). Before: Pool's tables: script errors, XP 0.
- 2026-12-27 · combat (Combat Chat 246) · **Pools and Silver (lab only): spell ids by game**: Pools' Restoration is 102 (one level back, in the class whose next level costs least, and a share of the lost HP; twice in the lab returned HALDOR's and ALWYN's records byte for byte), Silver has none; 56 is Harm (diseased, HP to 1d4); 98 the druid's Cure Light Wounds; 63 Elixir of Youth (1d4+1 years younger, 18 at least); Pools' 58 / 71 / 67 / 36 / 75 by Silver's heal handlers (game.json restoration_id, harm_id, spell_as, youth_id, cure_serious_id, camp_spells; combat_spells.gd, character_sheet.gd; GAME.EXE's names; Talonius' Pools / Silver magic.pas, read only). Before: Pool's 56 Restoration ran for Harm.



































































## Findings for everyone



## For the Test List






































































































































































Earlier items: docs/board-archive.md (2026-11-20 prune).
