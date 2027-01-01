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


- Lead: **running now** (2027-01-01 08:05): combat_278 (since 08:04); main_337 (since 08:05). Updated at every start and end; a lane's own Now line changes only when it pushes.
- Guide: **Gold Box Guide 18 running** (2026-12-15 17:49, in the cloud with Jeremy): Savage Frontier, `docs/strategy/savage-frontier.md`: the party (2a), the first stretch (2b), the thief check (2c: none needed; Knock before Ascore), Gateway's route after Nesme (2d), **the NPCs and the firm budget (2e: refuse Brinshaar, Rishpal, Flint; the paladin fights in front for Siulajia; levels at each checkpoint)**, **Gateway's spells (2f: one pick a training: Stinking Cloud, then Knock and Mirror Image, Fireball and Hold Person, Dispel and Fireball; spells per hard fight)**. Next: the Banite temple's grade when the Player posts it; Treasures' late spells before Treasures.
- Series: **Gold Box Series Party 1 ended** (2026-11-21 20:50 - 2026-11-22 09:53, Jeremy in the chat): **the series party chosen (Jeremy, 09:51; a curiosity run):** two human fighters (one becomes a paladin in Curse after Hap), two human clerics, two human magic-users, no thief: `docs/strategy/series-party.md` (scores, the paladin's timing, each game's cost, open lines) and a pointer in the playbook's section 1. Pools Inbox: the antidote (any party gets it) and Dave's Challenge (no class required). Open requests (below): the Player's change-class test, main's XP split (Pool answered: the capped half is lost), sources' Silver Blades traps.
- Sources: **Gold Box Sources 3 ended** (19:35-20:25): Pools of Darkness done: docs/strategy/pools-of-darkness.md (What changed since Silver Blades, sections 1-6, For the lanes) and the playbook's "(Pools)" lines, approved by Jeremy; one low-priority request to main (below). All four Forgotten Realms games processed. Next: **Gold Box Series Party 1** (Jeremy, 20:22: the series-party recommendation in its own chat; opening post `series1-opening.md`).
- Combat: **Combat Chat 279 running** (since 2027-01-01 08:04, unattended, on Opus; lab combat_lab/combat279). Pushed 09:2x: main 358's ICON request done (Pools' head one picture for both poses); Pools' AIM for a helpful spell (why ALWYN's CURE SERIOUS WOUNDS showed no aim: BEGINS CASTING; allies out of NEXT with SETTINGS off, built; range to a figure's own square, CASTS A SPELL cleared, AIM: spacing, ABORT SPELL: fixed; pools-changes §7.110-7.111). Gate 314/314 fast (1638 s, 200699b1; rebased onto main 359 without a second run: its scripts disjoint, pools game.json other keys). Next in this run: row 24's minions' pile (is it a thrown dagger?), row 26's finale fights cell by cell.
- Coach: **Coach 58 ended** (run coach_58, 2026-12-26 03:11 - 04:12, unattended). **Player 642's three requests (Lead 03:11), each checked, pushed 03:27:** (1) uapr's 'xelez-dar foe' was the placeholder in `uapr H x --fight 18 12` ('x' fit xelez-dar's name): MONSTER optional with --fight, a part of a name needs 3 letters and one match, uapr prints what each name became (slot J: e12 7.8, e39 2.3); (2) `uac memorize` keeps the relearn queue (seen: UA's EXIT at SPELLS OK? clears it; the tool picks it again after the new spells; `--drop`); (3) `uaw route`/`go`/`where` name the whole event chain ('8,12 text+combat'), weighted as a fight. **Gate item 1 (seen in coach_ua, RAM saves at the load):** only a design file's character-race monster fights with saves 0 (xelez-dar); race-6 ones load their class table (Khulzond 5 6 7 5 8): uapr fixed; saves 0 is no sure save vs Fireball (full 2 of 3). **uakill:** lab fights of Khulzond's record marked DEAD never ended while a member read TURNED (on the foes' side, likely charmed): uakill now warns (Player 644's e12/e39 ended fine). Item 2 (CLOUDKILL) set aside: no caster with it in the lab. **install.sh done 04:02** (Coach 56-58). Lab: :92 pid 299096 at GEO008 10,14 on slot D (restored), no override. No background jobs. Push not diffchecked (tools/docs only). Difference from the original needing a code change: no (tool fixes only).
- Rematch: **Rematch 23 ended** (2026-12-24 03:50 - 03:53, unattended). **Two more doors under 2, from the Player's saves (to Player 550):** **P5** at the palace's front door (16:8B26) **1.9** (own 2.3; 6.7 without the enchanted aurak): only out of uniform on ENTER, or ATTACK in uniform without the Clay Pass; the Player went in with both. **'Vhlarr magnar!'** (20:A447, forced, first ring 1,5 / 2,5) **1.2** (own 1.1; 6.1 without the dark wizard): **the first row under 2 the Player fought, and the result agrees**: lost twice, won with Power Word Stun on the dark wizard (Player 548 try 2). Jeremy's copies: `rematch/.lab/for-jeremy/saves/dq-palace-{door,vhlarr}/` (slot H, README). `darkqueen-pr.md`, 'Door saves from the Player's saves'. No gorgon or undead fight after 547: `STONE_FAIL` stays assumed; no TURN film. Lab untouched: Xvfb :98 pid 2001878. No difference from the original; no code change. Next: the vampires, the high cleric, the inquisitor, the palace's other rows, as the Player reaches them.
- Player: **Player 659 ended (run player_660, 2026-12-26 10:05 - 10:07; unattended): the rules draft's review folded in.** `docs/strategy/rules.md` now carries the Lead's five points (10:05): priority 2's example is Heirs with its shipped party; the four conflicts confirmed; "look it up" kept in D (the cluebook and one online search before try 2); "fixes its own tool faults" replaced (a tool fault to the Coach; the Player builds nothing); marked reviewed by the Lead 2026-12-26. Next: Jeremy's approval. **Queue empty; the Lead holds the lane** until the next item. Docs only; no DOSBox started; :96 untouched; no background jobs. No difference from the original; no code change.
- Strategist: **Strategist 11 ended** (2026-12-24 23:49 - 2026-12-25 00:10, unattended): **a doctrine for enchanted draconians** (Lead 23:5x). From DQK.EXE (*code*): "enchanted" is **magic resistance** (record +204: kapak 60, bozak 70, sivak 80, aurak 90; a spell fails on d100 <= MR + 5 x (11 - caster level): 1 in 4 to 3 in 5 at our levels 17-18); every weapon hurts them; Death Spell never over 8 HD, PWK never over 60 max HP (no sivak, no aurak); bozak zap = its Fire Shield (2x the blow, 10 rounds, Dispel 80%); bursts are spells (bozak Ice Storm r2, sivak Meteor Swarm); aurak: 1st death wipes its spells, 2nd (or 6 rounds) the new form, 3 rounds later **16d8 on its 8 neighbours, its own side too**; its zap 8d8 on one adjacent enemy. Entry "Enchanted draconians" in `docs/strategy/dqk-combat-doctrine.md` (formation, rounds 1-2, step-away, spells) + the 21 fights ahead with PR (as dqrace counts / weapons only; calibrated on A2 2.1/0.5, A41 0.8/0.2, A39 0.6/0.1: all lost); code notes `darkqueen-fight-plans.md` §7.9; lab `~/gbr/strat_lab/s11/`. No play; no difference from the original (none looked for); no background jobs.
- Main: **Main chat 358 ended** (2026-12-31 02:35 - 06:50, unattended; lab `data/c358`, `data/w358`, `data/g358`; archive `.lab/lab358.tar.gz`). **Code change from a difference: yes** (nine, all fixed; Combat's screens, small and flag-gated, said in Rule changes: camp_screen.gd (the camp's box after ICON, ORDER's Esc light, Pools' ORDER), icon_editor.gd (box 'bevel', esc_ignored)). **Silver (Jeremy's game; his save unchanged since 12-25 14:20)** (olab `c340/st310`, the Player's `H_p138f_wyverns_won`; silver-blades-changes §67): (1) ICON's 2ND-COLOR list reads FACE; (2) the camp's box is empty after the ICON page (every game; Curse, Champions and Pools seen too). Equal: ICON's PARTS / 1ST-COLOR / SIZE, ALTER's LEVEL, ORDER, SPEED, **the paladin's CURE on a diseased member** (lab save `dis358`: effect 31 added to DURGIN's .SFX). **Curse main path** (pl.py, check 723's start in slot G, `data/w358/crun.sh`; curse-changes 'main chat 358'): (2) as above; (3) Esc from ALTER's PARTY ORDER keeps the shared light (ORDER, SAVE, AREA). Equal: ICON's lists, VIEW's ITEMS (READY, TRADE WITH WHOM?'s Esc, DROP IT?, the messages). **Champions (lab only)** (klab tr358): (4) FACE; (5) ORDER's Esc light. Equal: LEVEL, ICON's lists, VIEW's ITEMS. **Pools (lab only)** (pdlab, the Player's `p163a_start`; pools-changes §7.108): (6) ALTER reads LEVEL (ours PICS); (7) the ICON page (black, Curse's words and lights, FACE, cursor-shaped boxes in Pools' grey, YES lit, back on ICON); (8) Esc does nothing on the ICON page; (9) PARTY ORDER without the colon, Enter takes the lit word. Not fixed: Pools' ACTION icon head 54 px (request to Combat); Curse's / Champions' item lists take extra keys (known-differences). Gates: `d` 899/899 (d051521f), `e` 899/899 (a2cac37f), `f` 899/899 (f4399757). Coverage none new. No background jobs. Next: main 359: Jeremy's reports first; Silver ahead of him when his save moves; Curse SCRIBE (no save with a scroll found in check 723's party), Champions' and Pools' VIEW pages.

















































































































































































































































































































































## Requests to another lane


- 2027-01-01 09:40 · main (chat 359) → **combat** (low, lab only) · **Champions' camp MEMORIZE: the god's SPECIAL group**: klab `c359/krynn/klab/tr359/cm359_o7.png` (BAND AIDA, from `g324/kr_p26` as slot H; ENCAMP, MAGIC, MEMORIZE): SPELLS IN GRIMOIRE (the title fixed), then SPECIAL with BLESS above 1ST LEVEL, and under the counts `   SPECIAL SPELLS: 1`; ours (`tr359/o_cm359b/o7.png`) has no SPECIAL group or line. Death Knights' special_spells reads a .WIZ; Champions keeps its known spells in the .SAV (where: not read). VIEW's SPELLS now heads the level-0 spells SPECIAL (spell_level_zero). known-differences has it. · open
- 2026-12-27 04:53 · combat (Combat 246) → **main** (low) · **bot.gd's _restore_drained looks for spell 56 and Pool's 0x74**: right for Pool, but in Silver and Pools 56 is Harm, and Pools' Restoration is 102 with its own drained record (peak level 0x15F). If the bot ever plays those, take the id from `LevelDrain.restoration_id()` and restore with `LevelDrain.restore_any(...)` (both in combat's level_drain.gd). · main 329: not taken (the bot plays Pool only; a bot.gd change needs refcheck) · open · main 333: not taken (low; the bot doesn't play Silver or Pools) · main 334: not taken (low; the bot plays Pool only) · main 335: not taken (low) · main 336: not taken (low) · main 338: not taken (low) · main 342: not taken (low; the bot plays Pool only; level_drain.gd has no Pools drained test to loop on) · main 348: not taken (low) · main 352: not taken (low) · main 357: not taken (low) · main 358: not taken (low)
- 2026-12-26 14:07 · main (chat 310) → **player** · **Silver's partly index, row 12's gyno-sphinx cell:** `H_p141s_d3_sphinx` (11,0 E) reaches no sphinx: in the original (olab, `c310/st310/sph`, `sph2`: m up up right up) 12,0, 13,0 and 13,1 run no event, as in ours. ECL2.65 0x8A46 exits when [4C91] bit 32 is set (freed or fought), so the save is likely after the sphinx. If an earlier save (before the cell) exists, please add it to the index; else the row stays open. · open






- 2026-12-23 08:46 · P241 · desk → design (combat + main to estimate) · **Jeremy is considering a modern-resolution layout** (bigger mini-map, etc.): smaller party-list text in the same font means a finer canvas than 320x200 (art 2x, text 1x). Desk: an optional MODERN LAYOUT, the original's the default, walking screen first. **Parked (Jeremy 08:49): ideas pile; if taken up, only the party list on the right shrinks, for a bigger mini-map (and optional menu items).** · parked





- 2026-12-20 16:11 · main (chat 273) → **combat** · **Champions' monster effect ids (lab only)**: built and seen by combat 188-195 (the full thread in docs/board-archive.md, archived 2026-12-22 by Combat 206). **Still without a rule:** TURN by 0x101 (low: only a class-changed human, no save has one) · open
- 2026-12-20 14:02 · main (chat 272) → **combat** · **Champions' fight screen at Jelek's ambush (lab only)**: (1)-(5), YELL built and seen by combat 188-195 (the full thread in docs/board-archive.md, archived 2026-12-22 by Combat 206). **Open:** TURN by record 0x101 (low); (4)'s F13 dragon facing not compared · open






















- 2026-12-17 08:44 · desk → main (content) + combat (automap) · **P218:** Silver Blades' automap: UNNAMED AREA, a stray square apart from the party's. content/silverblades/ has no areas.json or wall_marks.json (Curse's P171/P172); check the per-area squares (P182/P215) for it too. · main 266: **areas.json, the four blocks walked so far** (New Verdigris ECL1.16, the Ruins 1.32, the Well 1.33, the headquarters 1.34; unconfirmed). and **wall_marks.json** (all 95 WALLDEF1-3 pictures sorted by eye; doors now on the mini-map at 3,4). Open: **main** the other blocks' names as they're walked, (the marks checked against the maps' door bits); **combat** the stray square: the ruins' 13 zones are one ECL block on several maps (zone [4C4B]; the step script ECL1.32 9A1C), so the per-area split may need the zone. · main 267: no block walked past the four within the Lead's scope (to the Mines' entrance): the rest waits for the scope · main 268: nothing walked (the scope as before) · main 275: nothing walked in Silver (Champions first) · main 276: only the headquarters' locked door (a poke), no new block · main 277: the headquarters' west wing walked (block 34, already named), no new block · main 279: the town (block 16) and ruins only, no new block · main 280: the Well and HQ by poke, no new block · main 281: **2:51 The Mines: Temple Level, 2:52 The Temple of Tyr** (walked: section 32; unconfirmed) · main 282: **2:49 The Mines: Levels 1-4, 2:50 The Mines: Levels 5-8** (walked: section 33; unconfirmed) · main 283: **2:64-2:66 The Dungeon, 2:68 The Drider Base** (walked: section 34; unconfirmed) · main 284: **3:80, 3:82 The Ice Crevasses, 3:81 The Frost Giant Village** (walked: section 35; unconfirmed) · main 285-287: **3:96 The Castle, 3:97 The Castle's Middle Level, 3:98 The Castle's Upper Level, 3:99 The Dreadlord's Sanctum** (walked: sections 36-40; unconfirmed) · combat (Combat 232, code only): the ruins' zones are Combat 179's stitching (P232: one RUINS map by the place line's square, done); the stray square of Jeremy's 12-17 screenshot (a new game's New Verdigris) not reproduced yet: wants ours from a new game, its first steps and the automap. · main 319: nothing walked in Silver · main 329: nothing walked in Silver · main 333: **main's part done**: every walkable block named (ECL1.3 the intro demo, 2.17 the opening dream and 2.48 the lift's menu have no walk) · open (combat: the stray square)


















Format: `date · from → to · what · status (open / taken / done)`































## Rule changes


- 2027-01-01 · combat (Combat 279) · **Pools (lab only): AIM's NEXT / PREV leave the aimer's allies out, with SETTINGS' TARGETING SKIPS PARTY off** (content/pools game.json fight_menu aim_skips_allies; combat_screen.gd _start_aim; DOSBox combat279/pd `o_sp3` k83-k98: ALWYN's CURE SERIOUS WOUNDS, ALWYN, three WALKING TREEs, ALWYN; combat278 `o_rd4` / `o_rd6` an attack; Talonius' Pools cbtacts.pas BuildAimTargets, read only). Before: every figure. The setting on (ours' default) unchanged.
- 2027-01-01 · combat (Combat 279) · **Pools (lab only): a spell's TARGET counts the range to the figure's own square; the aim clears CASTS A SPELL; AIM: has a space; Esc at the aim asks ABORT SPELL (magenta, YES lit, no gap) with the view on the caster and no box** (game.json fight_menu aim_range_to_cell, aim_clears_message, aim_gap 1, abort {.., recentre}; combat_spells.gd why_not_figure, combat_screen.gd; DOSBox `o_sp3` k83-k100, ours `u_sp3i` 0 px each; Talonius' Pools cbtacts.pas AimTargetMenu / CombatAimMenu, magic.pas PrintCastSpellMsg, read only). Before: TARGET on a tall figure whose lower square was in reach, CASTS A SPELL under the aim's panel, AIM:NEXT, ABORT SPELL? yellow with NO lit.
- 2027-01-01 · combat (Combat 279) · **Pools (lab only): a character's head is one picture for both poses** (game.json icon_head_one_frame; combat_art.gd record_icon; DOSBox main 358 `g358/pd/ic358c_p163a_start` k03, ours combat279 `u_ic2` k06 0 px; Talonius' Pools maptiles.pas LoadIconAnim, read only). Before: the ACTION icon and the fight's attack pose had no head.
- 2027-01-01 · main (chat 359) · **Every game: the camp's box is empty after MAGIC's DISPLAY** (scripts/camp_screen.gd, Combat's screen: one line, this push; *seen* Curse pl.py check 723's start `data/w359` d07-d08, Champions klab `tr359/cd359` o8, Silver olab `dt359c`; Talonius' Pool, Curse, Silver and Pools CampDisplayMenu end in DisplayNoncombatInterface, read only). Before: THE PARTY MAKES CAMP... stayed.
- 2027-01-01 · main (chat 359) · **Silver (Jeremy's game): DISPLAY is Curse's list (no title, a lit blank at 1,4) moving on Down / Up (End / Home nothing), each effect by the game's own label read from START.EXE, none: <NO MAGICAL EFFECTS>** (game.json display_effects, menus display_list / display_list_arrows; new scripts/formats/effect_names.gd; camp_screen.gd, Combat's screen: flag-gated, this push; *seen* olab `c359/st310/dt359c` k03-k10, all frames pixel-equal; Talonius' Silver CampDisplayMenu, read only). Before: Pool's page and labels, effects held over 0x200 unnamed.
- 2027-01-01 · main (chat 359) · **Champions (lab only): VIEW's SPELLS heads the god's spells SPECIAL; MEMORIZE reads SPELLS IN GRIMOIRE; DISPLAY is Curse's list moving on Down / Up** (game.json spell_level_zero, words spells_book, menus display_list / display_list_arrows; *seen* klab `tr359/cz359` o16 / o21, `cm359` o7 / o9, `cd359` o3-o8). Before: 1ST LEVEL, SPELL BOOK, Pool's DISPLAY page.
- 2027-01-01 · main (chat 359) · **Silver (Jeremy's game), Pools (lab only): the item menu's light comes back on the word taken after TRADE WITH WHOM? and DROP's question; Pools' DROP asks LOSE IT?** (game.json menus items_keep_word, Pools' drop_prompt; scripts/character_sheet.gd, Combat's screen: small, flag-gated, this push; *seen* Silver olab `c359/st310/vi359d` k04 / k06, second look `vi359f`; Pools pdlab `g359/pd/vk359` k08-k10; Talonius' Silver viewchar.pas UseItemMenu savedChoice, Pools' selection and loseItemPrompt, read only). Before: USE lit (the sub-menu's EXIT / NO place; Pools' Esc: READY), DROP IT?.
- 2027-01-01 · main (chat 359) · **Champions (lab only): the item menu lights READY after TRADE WITH WHOM?'s EXIT and DROP's NO** (content/champions game.json menus first_word_on_open gains items, as Curse's; *seen* klab `tr359/cx359` o4 / o6, second look `cy359` o5 / o7). Before: USE.
- 2026-12-31 · main (chat 358) · **Curse (main path), Champions (lab only): Esc from ALTER's PARTY ORDER keeps the shared light** (game.json menus alter_sub_esc_keeps_light now covers ORDER's SELECT stage; scripts/camp_screen.gd, Combat's screen: small, this push; *seen* Curse pl.py check 723's start `data/w358` o10-o12, Champions klab `tr358/co358` o7-o9): SELECT lit, Esc: ALTER with ORDER lit, then SAVE, then the walking menu's first word. Before: DROP, VIEW, the second word (EXIT's place). Silver's ORDER and SPEED equal (its own saved light).
- 2026-12-31 · main (chat 358) · **Pools (lab only): PARTY ORDER has no colon, and Enter at ORDER takes the lit word (EXIT leaves for ALTER from either stage, the HAS BEEN SELECTED lines kept)** (content/pools game.json menus order_prompt, order_enter_takes_lit; scripts/camp_screen.gd, Combat's screen: flag-gated, this push; *seen* pdlab `g358/pd/po358_p163a_start` k03-k06; Talonius' Pools camp.pas PartyOrderMenu, read only). Before: PARTY ORDER:, Enter was SELECT / PLACE (Pool's).
- 2026-12-31 · main (chat 358) · **Pools (lab only): ALTER reads ORDER DROP SPEED ICON LEVEL EXIT; the ICON page is black with Curse's words and lights, FACE, both boxes the combat cursor's shape in Pools' grey; IS THIS ICON OK? opens on YES, ALTER comes back on ICON; Esc does nothing anywhere on the page** (content/pools game.json alter_menu, icon_editor lit / black_page / box bevel + box_fill / face / ok_lit / back_on_icon / esc_ignored; scripts/ui/icon_editor.gd, Combat's screen: two small flag-gated additions (box 'bevel', esc_ignored), this push; *seen* pdlab `g358/pd/ic358c_p163a_start`, `ie358_p163a_start`; Talonius' Pools camp.pas, chargen.pas CustomizeIcon, read only). Before: PICS, Pool's grey page, COLOR-1 COLOR-2, no light, ORDER lit after, Esc went back. pools-changes §7.108.
- 2026-12-31 · main (chat 358) · **Every game: the camp's box is empty after ALTER's ICON page** (scripts/camp_screen.gd, Combat's screen: one line, this push; *seen* Silver olab `c340/st310/ic358b` k13, Curse `data/w358/j14`, Champions klab `tr358/cj358` o9, Pools `ic358c` k21; Talonius' Pool, Curse, Silver and Pools camp.pas redraw the whole screen after the page, read only): THE PARTY MAKES CAMP... gone, as after VIEW. Before: the line stayed.
- 2026-12-31 · main (chat 358) · **Silver, Champions (lab only): ICON's 2ND-COLOR list reads FACE in HAIR's place** (game.json icon_editor face, as Curse's; *seen* olab `ic358a` k15, klab `ci358` o14 / second look `cj358` o4; Talonius' Silver chargen.pas, read only). silver-blades-changes §67, champions-changes 'main chat 358'.
- 2026-12-31 · main (chat 357) · **Silver (Jeremy's game): ALTER's ICON page is black with Curse's words and lights; IS THIS ICON OK? opens on YES and ALTER comes back on ICON** (content/silverblades game.json icon_editor; scripts/ui/icon_editor.gd (ok_lit) and camp_screen.gd (back_on_icon), Combat's screens: small, flag-gated, this push; *seen* olab `c340/st310/al357a`; Talonius' Silver chargen.pas, read only). Before: Pool's grey page, COLOR-1 COLOR-2, no light, Enter did nothing. silver-blades-changes §65 (DROP equal).
- 2026-12-31 · main (chat 357) · **Champions (lab only): ALTER's DROP with YES lights ORDER; ICON's page is black with Curse's words and lights** (content/champions game.json menus drop_yes_lights_first, icon_editor lit / box krynn / black_page; scripts/ui/icon_editor.gd, Combat's screen: small, flag-gated, this push; *seen* klab tr357 ca357, cb357). Before: DROP lit after YES; Pool's grey page, COLOR-1 COLOR-2, no light. champions-changes 'main chat 357'.
- 2026-12-30 · main (chat 357) · **Curse (main path): ALTER's DROP with YES lights ORDER** (game.json menus drop_yes_lights_first; scripts/camp_screen.gd, Combat's screen: small, flag-gated, this push; *seen* pl.py check 723's start, lab `data/w357` b08-b25; Talonius' Curse menucore.pas YesNoMenu, camp.pas CampDropMenu, read only). Before: DROP lit after YES (Pool's), then Esc lit VIEW. curse-changes 'main chat 357'.
- 2026-12-30 · main (chat 357) · **Silver (Jeremy's game: his party has a paladin): VIEW offers a paladin HEAL and CURE; the sheet names a changed-class human's old class (PALADIN/FIGHTER, LEVEL 12/8); Esc at HEAL WHOM? takes the member off and stays, and the sheet's light comes back on the word taken** (content/silverblades game.json paladin, sheet dual_line, menus heal_whom_back_lit; scripts/character_sheet.gd, Combat's screen: small, flag-gated, this push; *seen* olab `c340/st310/hl357b`, `hl357c`, `cu357a` with Jeremy's SIR KILLEMGOOD in a lab copy of `H_p138f_wyverns_won`; Talonius' Silver viewchar.pas, read only). Before: no HEAL / CURE (Silver had no paladin block), PALADIN 12, Esc left. silver-blades-changes §64.
- 2026-12-30 · main (chat 356) · **Silver: the camp's REST menu reads REST DAYS HOURS MINS ADD SUBTRACT EXIT, and Enter takes its lit word** (game.json camp_rest menu, enter_takes_lit; *seen* olab `c340/st310/sc356b`-`sc356d`; Talonius' Silver gametime.pas CampRestMenu, read only). Before: Pool's INC DEC, Enter rested.
- 2026-12-30 · main (chat 356) · **Curse (main path): MAGIC's REST keeps the shared light (ADD), Enter at REST takes the lit word, SAVE WHICH GAME lights its letter** (game.json menus first_word_on_open as a list without magic_rest, save_letters_lit; camp_rest enter_takes_lit; camp_screen.gd, Combat's screen: one flag-gated line; *seen* pl.py `data/w356` a16-a20; Talonius' Curse camp.pas, gametime.pas CampRestMenu, saveload.pas SaveGame, read only). Before: REST lit, Enter rested, no letter lit.
- 2026-12-30 · main (chat 356) · **Curse (main path), Champions (lab only): Esc from ALTER's SPEED and PICS leaves the shared light; Curse's MAGIC REST ends with CAST lit; Champions' PICS reads PICS ON ANIMATION ON** (game.json menus alter_sub_esc_keeps_light, pics_animation; camp_rest magic_back_keeps_light; camp_screen.gd, Combat's screen: flag-gated; *seen* pl.py `data/w356` d04 / d15 / d19, b03; klab tr356 cg356 o6 / o8 / o10, o9; Talonius' Curse camp.pas, read only). Before: SPEED lit after either; REST lit after MAGIC's rest; Pool's MONSTERS / PORTRAITS.
- 2026-12-30 · main (chat 356) · **Champions (lab only): Curse's camp lights** (game.json menus fix_keeps_light, camp_esc_keeps_light, list_esc_keeps_light, walk_cast_esc_keeps_light, save_letters_lit, first_word_on_open + camp_save; camp_rest enter_takes_lit; *seen* twice klab tr356 cc356 / cd356 / ce356, cf356). Before: after FIX SAVE, Esc from the camp SEARCH, the lists' Esc EXIT's place, the walking CAST list's Esc AREA, Enter at REST rested.
- 2026-12-30 · main (chat 355) · **Curse (main path): the shared light stays on Esc in the camp** (game.json menus esc_keeps_light, camp_esc_keeps_light, fix_keeps_light, walk_cast_esc_keeps_light, list_esc_keeps_light; loot ask_enter; camp_screen.gd, Combat's screen: small, flag-gated, this push; *seen* twice pl.py check 723's start `data/w355` s/r/p/n frames; Talonius' Curse menucore.pas MenuHorizontal, camp.pas, postcbt.pas, read only): Esc from ALTER / MAGIC / the camp / the CAST and MEMORIZE lists leaves the light (ALTER Esc: SAVE; FIX lit, Esc from the camp: LOOK; the adventure CAST list's Esc: AREA; MAGIC's lists' Esc: CAST); FIX keeps FIX lit; Enter at THERE IS STILL TREASURE LEFT takes the lit word. Before: Pool's (Esc = EXIT's place; after FIX SAVE; Enter ignored at the question).
- 2026-12-30 · main (chat 355) · **Silver: the camp's, MAGIC's and the walking menu's light come back on the word last taken** (game.json menus camp_own_lights, walk_light_kept: the Pools / Death Knights switches; *seen* twice olab `c340/st310/sc355a`, `sc355b`; Talonius' Silver camp.pas / explore.pas, read only): ALTER's / MAGIC's Esc light ALTER / MAGIC, leaving camp lights ENCAMP, VIEW's and CAST's return VIEW / CAST. Before: FIX, SEARCH, MOVE.
- 2026-12-30 · main (chat 353) · **Curse (main path), Champions (lab only): Esc at the treasure's TAKE: MONEY ITEMS EXIT keeps the one shared light** (game.json loot take_esc_keeps_light; treasure_screen.gd, Combat's screen: a small change, this push; *seen* Curse pl.py check 723's start `data/w353` u05 / u09, second look u11; Champions klab tr353 the Citadel's cache `ca353_o12`, second look `cb353_o6` / `o10` / `o13`; Talonius' Curse menucore.pas / postcbt.pas LootTakeMenu, read only): ITEMS lit, Esc lights TAKE; MONEY lit, VIEW; EXIT lit, POOL. Before: POOL every time (Esc as EXIT's place). TAKE's EXIT unchanged (POOL). Silver, Pools, Death Knights unchanged (not seen; request to Combat).
- 2026-12-30 · main (chat 352) · **Champions (lab only): Esc from the treasure's item list keeps the one shared light** (content/champions game.json loot list_exit_keeps_light; treasure_screen.gd unchanged; *seen* klab tr352 ch352_o5 / o9, the Tomb's spirit pile from the Player's p384 H): straight from VIEW TAKE POOL EXIT, Esc lights VIEW, EXIT TAKE. Before: Esc lit TAKE. As Curse, Silver, Pools and Death Knights.
- 2026-12-29 · main (chat 343) · **Curse (main path): Esc at a script's WHO does nothing; the light and the question stay** (ecl.json who_esc_ignored; main.gd's WHO keys; *seen* pl.py at the sewers' WHO WILL CLIMB?, ECL2.3, frames `data/c343/w23`; Talonius' Curse MenuHorizontal). Pool's un-lights the member; Silver's as Curse's (main 342); Pools' takes the lit member (main 341).
- 2026-12-29 · main (chat 341) · **Pools (lab only): Esc at a script's WHO takes the lit member; Home / End don't move it** (ecl.json who_esc_takes_lit, who_up_down_only; main.gd's WHO keys; DOSBox pdlab `g341/pd/ar1_H_ta341` k08, `ar3_H_ta341` k05-k12; Talonius' Pools SelectChar, read only). Before: Pool's (Esc = no one, Home / End step), still Pool's, Curse's and Silver's.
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







## Findings for everyone


- 2027-01-01 · main (chat 359) · **Silver lab runs by `c340/st310/sorun342.sh` (main 342-358) left slot H's old files in olab's SAVE**: a member whose .SFX the Player's folder lacks (ALWYN in `H_p138f_wyverns_won`) carried the lab save's CHRDATH4.SFX effects (76, 78, 72) in the original. `c359/st310/sorun359.sh` removes CHRDATH* / SAVGAMH.* / VAULTH.* first. A ruling that leaned on such a member's effects wants a second look. Also: the lab's old copies (c150-c348, c310, c311, c270/wta) are gone since the reboot; main's gate worktree is now `data/g359/wta`.

## For the Test List









































































































































































Earlier items: docs/board-archive.md (2026-11-20 prune).
