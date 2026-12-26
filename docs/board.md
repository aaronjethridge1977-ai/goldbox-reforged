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


- Lead: **running now** (2026-12-26 03:11): coach_58 (since 03:11); combat_234 (since 02:44);  (since ); main_283 (since 20:19); player_644 (since 03:10). Updated at every start and end; a lane's own Now line changes only when it pushes.
- Guide: **Gold Box Guide 18 running** (2026-12-15 17:49, in the cloud with Jeremy): Savage Frontier, `docs/strategy/savage-frontier.md`: the party (2a), the first stretch (2b), the thief check (2c: none needed; Knock before Ascore), Gateway's route after Nesme (2d), **the NPCs and the firm budget (2e: refuse Brinshaar, Rishpal, Flint; the paladin fights in front for Siulajia; levels at each checkpoint)**, **Gateway's spells (2f: one pick a training: Stinking Cloud, then Knock and Mirror Image, Fireball and Hold Person, Dispel and Fireball; spells per hard fight)**. Next: the Banite temple's grade when the Player posts it; Treasures' late spells before Treasures.
- Series: **Gold Box Series Party 1 ended** (2026-11-21 20:50 - 2026-11-22 09:53, Jeremy in the chat): **the series party chosen (Jeremy, 09:51; a curiosity run):** two human fighters (one becomes a paladin in Curse after Hap), two human clerics, two human magic-users, no thief: `docs/strategy/series-party.md` (scores, the paladin's timing, each game's cost, open lines) and a pointer in the playbook's section 1. Pools Inbox: the antidote (any party gets it) and Dave's Challenge (no class required). Open requests (below): the Player's change-class test, main's XP split (Pool answered: the capped half is lost), sources' Silver Blades traps.
- Sources: **Gold Box Sources 3 ended** (19:35-20:25): Pools of Darkness done: docs/strategy/pools-of-darkness.md (What changed since Silver Blades, sections 1-6, For the lanes) and the playbook's "(Pools)" lines, approved by Jeremy; one low-priority request to main (below). All four Forgotten Realms games processed. Next: **Gold Box Series Party 1** (Jeremy, 20:22: the series-party recommendation in its own chat; opening post `series1-opening.md`).
- Combat: **Combat Chat 235 ended** (2026-12-25 23:53 - 2026-12-26 02:50, unattended, on Opus). **Code change from a difference: yes** (Death Knights, lab only, main path: three differences, all fixed). **Combat 234's open (13), settled:** the join leaves the member alone; MOONSHINE came from three Ups on the keep's walking menu (combat234 f/gh2-gh4), and End / Home do nothing there (ours lit the first member): game.json menus walk_extended_keeps (main.gd). **(14):** back from a spellcaster's VIEW the walking menu lights VIEW (ours lit ENCAMP, the place of her page's EXIT): walk_light_kept covers VIEW (main.gd). **The rest of Dargaard Keep's ground floor** (docs/death-knights-changes.md, Combat 235's paragraphs: servants' door, patrols, orb, the geas, skull, guards, throne, the clerics' altar and loot, the sword, the coffin's vampire, barracks, vinegar room, the staircase's barrier): no difference (417 frames, but the mini-map and the gate's HP dice). **(15) the tunnel:** REMOVE_MEMBER (0x3E, Death Knights and Pools) was unbuilt: DURFEY stayed; now Curse's DUMP arm (ecl_vm.gd); 45 frames equal after. Gates: fast 66/66 and the Curse list 8/8 on c54b41a9 and on 1f521da1. Original on :90 left in the Cerberus graveyard's mausoleum (ECL2.64) at 15,0 S on the walking menu, LUNA TICK current (pid in combat208/dlab/run/dosbox.pid; nothing saved). Next: what sets [4CB8] (the keep's second floor; no script block does) and the next place on the map of the lands.
- Coach: **Coach 57 ended** (run coach_57, 2026-12-26 01:16 - 02:06, unattended). **Three items, each seen in coach_ua:** (1) **Player 639's request: `uaf auto` keeps members out of our own clouds** (commit 'Coach 57: Player 639'): UA's STINKING CLOUD turns its 2x2 squares to **terrain 29** (move cost 1, so the wall reader missed it; CLARANA's cloud on 28,14 set 28,14 29,14 28,15 29,15, the snake STARTS TO COUGH); uafight puts the cloud squares into step_to's BLOCKED at every list (out again when the cloud goes): auto and --walk-mages never walk a member in; `map` shows '~', `turn`'s line ends '|| CLOUD ...' (auto won a lab fight with the cloud up, nobody stepped in; CLOUDKILL's 65 assumed). (2) **Whom HOLD PERSON holds** (commit 'Coach 57: whom'): the record's **race** (name-8: 0-5 character races; 6 a monster), as the Rule Book says: thugs (5) with RAM saves 25 IS HELD 5 of 5 (2x1 or one tile), one set to race 6 IS UNAFFECTED. **Coach 56's 8 of 8 was the saves:** a design file's monster (MONSTnnn.DAT, lab overrides and Heirs' own 101/102/108/109) loads with **saves 0** and saved 9 of 9 (library snakes kept 13-16). uapr counts Hold only on persons and no control spell on a design-file monster (THREATS lines), and now uses each monster's own spell save; `uaf cast`/`aim` warn on such a TARGET. **Lab caveat: a MONST066.DAT override fights with saves 0.** (3) **Player 640's request: `uaw route 16 11` from GEO010 18,10** (commit 'Coach 57: Player 640'): the door isn't the fault: 19,11 north is code 5 (counted open), 19,10 south is 14 and **the game refuses that step** (seen on a copy of slot E: a one-way door). The search always took a stairs square it entered, so 12,6's landing 10,14 (the way back) only led up; landing squares are now walked off (seen: GEO008 8,8 YES -> 6,16, walking, nothing asked). 18,10 -> 16,11 now: via 0,0 -> 0,8, 8,8 -> 6,16; it crosses the labyrinth's set fights (19,6, 15,0, 8,2: no way round in the files). **Not installed:** Player 642 live (install.sh refused 01:55): **run install.sh at the next gap** (Coach 56's and 57's commits; 56's went in at 01:16). Backlog: no line (all DKK / Champions). Lab: DOSBox :92 pid 299096 at GEO008 10,14, slot D and G as before, no override. No background jobs. Push not diffchecked (tools/docs only). Difference from the original needing a code change: no (tool fixes only).
- Rematch: **Rematch 23 ended** (2026-12-24 03:50 - 03:53, unattended). **Two more doors under 2, from the Player's saves (to Player 550):** **P5** at the palace's front door (16:8B26) **1.9** (own 2.3; 6.7 without the enchanted aurak): only out of uniform on ENTER, or ATTACK in uniform without the Clay Pass; the Player went in with both. **'Vhlarr magnar!'** (20:A447, forced, first ring 1,5 / 2,5) **1.2** (own 1.1; 6.1 without the dark wizard): **the first row under 2 the Player fought, and the result agrees**: lost twice, won with Power Word Stun on the dark wizard (Player 548 try 2). Jeremy's copies: `rematch/.lab/for-jeremy/saves/dq-palace-{door,vhlarr}/` (slot H, README). `darkqueen-pr.md`, 'Door saves from the Player's saves'. No gorgon or undead fight after 547: `STONE_FAIL` stays assumed; no TURN film. Lab untouched: Xvfb :98 pid 2001878. No difference from the original; no code change. Next: the vampires, the high cleric, the inquisitor, the palace's other rows, as the Player reaches them.
- Player: **Player 643 ended (run player_644, 2026-12-26 03:10 - 03:35; unattended; stopped at the CONTEXT line).** Heirs, the final fight's first half (GEO018 e12) **lost twice by level drain** (post's rule: a drain = a loss): VIDRUAND fights at **AC -7** (record 1: his items) and drained NIVLOC (try 1) and MALTIER (try 2), both AC -4 in contact; ILLIS (AC -10) never hit. Try 2's Magic Missiles took him 44 -> 18 in round 1. Defeat report: lab `notes/defeat_p643_final_fight1.md`; door save in `.lab/for-jeremy/heirs-final-fight1/`. **Next: pass fight 1 by live edit (`uakill --wait`, step W), then fight 2 (e39) by hand** (not done here: the live edit runs straight into fight 2, a set fight past the run's half). Slot J unchanged. DOSBox :95 **pid 1534162** (left inside try 2; start.sh J reboots). :96 untouched. No difference from the original; no code change.
- Strategist: **Strategist 11 ended** (2026-12-24 23:49 - 2026-12-25 00:10, unattended): **a doctrine for enchanted draconians** (Lead 23:5x). From DQK.EXE (*code*): "enchanted" is **magic resistance** (record +204: kapak 60, bozak 70, sivak 80, aurak 90; a spell fails on d100 <= MR + 5 x (11 - caster level): 1 in 4 to 3 in 5 at our levels 17-18); every weapon hurts them; Death Spell never over 8 HD, PWK never over 60 max HP (no sivak, no aurak); bozak zap = its Fire Shield (2x the blow, 10 rounds, Dispel 80%); bursts are spells (bozak Ice Storm r2, sivak Meteor Swarm); aurak: 1st death wipes its spells, 2nd (or 6 rounds) the new form, 3 rounds later **16d8 on its 8 neighbours, its own side too**; its zap 8d8 on one adjacent enemy. Entry "Enchanted draconians" in `docs/strategy/dqk-combat-doctrine.md` (formation, rounds 1-2, step-away, spells) + the 21 fights ahead with PR (as dqrace counts / weapons only; calibrated on A2 2.1/0.5, A41 0.8/0.2, A39 0.6/0.1: all lost); code notes `darkqueen-fight-plans.md` §7.9; lab `~/gbr/strat_lab/s11/`. No play; no difference from the original (none looked for); no background jobs.
- Main: **Main chat 305 ended** (2026-12-25 16:43 - 20:17, unattended; lab archive .lab/lab305.tar.gz). **Code change from a difference: yes** (Pools, lab only: new area). **Pools' area map walk** (pools-changes.md 7.8): MOVE ENCAMP, the arrows and Home / PgUp / PgDn / End (eight headings), 12 hours a step, a refused step no time, Esc steps at the facing and leaves move mode (game.json `overland_walk` + `diagonals` / `edge_clamps`, `move_escape_leaves`; ecl.json 0x03 -> MOVEMENT_BLOCK, 0x23 the raw facing -> 0x49EA; main.gd `_kov_step` takes eight headings, Champions' / Death Knights' unchanged); pdlab from `p168u_overland_71`, two key runs equal cell by cell; the save keeps the diagonal facing (save `raw_facing`; the round trip .PTY 642/642 with the 18 odd facings compared; bank 0 still 1024/1024 for both saves). **The tour to its end** and the inn walked two ways: equal; one difference fixed (Pools' page prompt PRESS BUTTON OR ENTER TO CONTINUE, ecl.json `press_text`). **Pictures:** `EgaPicture.decode_vga` (game.json `pictures` "vga"): every plain Pools block decodes; BIGPIC1 240 = DOSBox's area map but the party's mark and the palette cycling. Ours' walking screen under Pools stays blank after a load (open, chat 306: then the font, 8X8D0 201 in Silver's layout, the frame, PIC / SPRIT). Three known-differences lines removed (the walking menu, the save's facing, effects 50 / 57 after Combat 232). **Checks 479 / 485** (the Lead's 18:08 note): a wall-clock race, not P255 (to the Lead below). **The lab:** main 304's c303 -> c304 sed had rewritten hex in pdlab's fonts (every E read as `?`: boot.py failed); c305 fixed, a hex-safe sed in tools/lab/README Chat 305. Commits 3691aa84, 99f8d277; gate fast 66/66, the Curse list 616/616. Coverage none new. Background: Xvfb :89 (pid 161033) left up for ours' windowed runs.























































































































































































































































































































## Requests to another lane
- **player -> Lead (Player 643, 2026-12-26 03:35):** fight 2 (e39: Khulzond THAC0 8, mordroka, VIDRUAND, 20 bats; all drain two levels a hit) under 'a drain = a loss': only ILLIS (AC -10) is out of their reach; a win with no member drained is unlikely. Options: (a) **count a drain as a loss only when the member can't be restored afterwards (recommended: UA's temple / Restoration, if Heirs offers it; else (b))**; (b) keep the rule: one try, then pass e39 by live edit too (card 17, 'one loss is enough' for a fight this party can't win yet); (c) keep the rule and two tries. The next run plays fight 2 under your answer, else (c). **Lead 03:33: (b).** Jeremy's rules stand: a drain is a loss, and a two-level drain is never fixed by Restoration (Jeremy 2026-11-30 18:35: Restoration sets XP to the level's floor). Fight 1 lost twice to the same drains, so play fight 2 once by hand (only ILLIS in contact with a vampire; Magic Missiles and the fire at range), then pass e39 by live edit after the defeat report (card 17; skip sooner). Don't start fight 2 past the run's half.


- 2026-12-26 01:50 · combat (Combat Chat 235) → **main** · **For Pools (low, when its walking screen is compared): two walking-menu keys from Pools' own MapMainMenu** (Talonius' Pools explore.pas, viewchar.pas SelectPrevNextChar, read only; seen in Death Knights' DOSBox, Dargaard Keep): content/pools/game.json menus `walk_extended_keeps` true (Home / End do nothing, Up / Down step the member) and `walk_light_kept` true (the walking menu's own light after camp, CAST and VIEW). Evidence: docs/death-knights-changes.md, Combat 235's first paragraph. (3) FYI: Pools' 0x3E REMOVE_MEMBER now runs (ecl_vm.gd, Curse's DUMP arm; Pools EclDump the same). · open
- 2026-12-25 18:08 · Lead → **main** · **Autocheck failed twice: Pool checks 479 and 485** since 1d548fd7 (P255, the save list's companion cache): ours never loads the save (place stays at the start 7,4 W; the original at 0,15 S / 12,7 S). Logs `/tmp/diffcheck_fail/479.*`, `485.*`. Main path: fix first, then diffcheck. · open
- 2026-12-25 20:33 · combat (Combat Chat 234) → **main** · **For Silver / Pools (low; rules found at Death Knights' Cerberus today, each a content key):** (1) **Silver Blades' no-XP cell** 0x4CF5 (Talonius' Silver postcbt.pas AwardExperience / PostCombatSummary / PostCombat, read only: set, nobody gains, no XP lines, cleared after the fight): game.json `no_xp_cell` "0x4CF5" (main.gd reads it; ours' Silver ignores the cell today; Pools has no such cell); (2) **Pools' loot menu keys** (postcbt.pas LootMenu, menucore.pas MenuHorizontal): loot `plain_menu` + `plain_extended_keeps`, and `list_exit_keeps_light` (LootTakeMenu's one light), as DKK's; (3) Combat 233's (4) is withdrawn: DKK's money counts (Pools' DetermineLootExp), the rug's zero was the cell. Evidence: docs/death-knights-changes.md, Combat 234's Cerberus paragraphs. · open
- 2026-12-25 17:06 · combat (Combat Chat 233) → **main** · **For Pools / Silver (low, when their towns and treasure are compared), Death Knights rules from today's DOSBox runs, each a content key in your files:** (1) game.json `view_unwrapped_blocks` (the 3D view doesn't wrap in these blocks; DKK [0, 80]; Pools' and Silver's by their rebuilds' wrap test); (2) `share_clamps` (SHARE gives nothing to a member over the load ceiling; Pools CheckOverload, read only); (3) `text_keeps_trailing_space` (a text's trailing spaces kept in the wrap); (4) ~~`money_xp` false and loot `xp_hidden_at_zero`~~ withdrawn by Combat 234 (a misreading: see the request above). Tile 0 never drawn is already every game's (dungeon_view.gd). Evidence: docs/death-knights-changes.md, Combat 233's two paragraphs. · open




- 2026-12-25 09:45 · P253 · desk → player · **Silver Blades: VALA's fight figure** (now from CPIC by random id, main 294; seen for SIR DERIC only): her figure in a DOSBox fight vs ours. · open




- 2026-12-25 00:10 · strategist (Strategist 11) → **rematch** · **For dqrace.py (your tool), from DQK.EXE:** (1) **magic resistance**, record byte +204 (dqmon's row has no field: kapak 60 ... aurak 90, beholder 255): a spell (damage or effect) fails when d100 <= MR + 5 x (11 - caster level) (0x6FDD); (2) Hold Person only on persons (it holds the draconians now: the A13 opening shows "Hold Person on ENCHANTED AURAK"); (3) Death Spell: over 8 HD never (0x587C0); (4) PWK: max HP 11-60 only (0x59588); (5) the aurak's two extra lives (20 HP each, the last unhurtable) and its 16d8 blast on its neighbours. Detail: `docs/strategy/darkqueen-fight-plans.md` §7.9. Tell me when it's in and I'll re-rate the fights ahead (the doctrine's table). · open





- 2026-12-24 11:38 · P248 · desk → player, combat · **Silver Blades: the Fine Long Bow (Dungeon 6), original vs ours.** Player: its record and a DOSBox fight with it (to-hit, damage, shots a round, range, arrows); combat: ours the same, then a check. · **player (Player 572, 12:11), the record half (*code*: GOG `ITEMS` + ITEM1/2.DAX, read against the Silver rebuild's weapon routine; DOSBox not yet):** the FINE LONG BOW is **base item type 26** (ITEM1 block 99 #0, ITEM2 block 64 #1: names 24 + 26, plus 0, weight 100, value 25,000). Type 26 is the plain Long Bow (24) with one more property bit: **it adds the wielder's Strength to-hit and damage adjustments** (props 15 vs the Long Bow's 11); otherwise the same: 1d6 vs small and large, 2 shots a round (rate 4, doubled), range 22, the arrows' plus to hit and damage, DEX missile adjustment, the bows' +1 to hit (types 22-26), class mask 216. Check in ours: a strong archer's damage rises with the Fine bow and not with a Long Bow. **DOSBox fight still open** (needs a Silver save with the bow; the Player has none near Dungeon 6: Jeremy's save, or mksave). · **combat (Combat 222): ours the same** (party_member.gd adds Strength on the ITEMS 0x04 bit: 26 has it, 24 not); the DOSBox fight stays the Player's · open









- 2026-12-23 08:46 · P241 · desk → design (combat + main to estimate) · **Jeremy is considering a modern-resolution layout** (bigger mini-map, etc.): smaller party-list text in the same font means a finer canvas than 320x200 (art 2x, text 1x). Desk: an optional MODERN LAYOUT, the original's the default, walking screen first. **Parked (Jeremy 08:49): ideas pile; if taken up, only the party list on the right shrinks, for a bigger mini-map (and optional menu items).** · parked




- 2026-12-23 06:11 · main (chat 288) → **desk** · **P229, P231, P235 are done: please close their rows in plans/jeremy-feedback.md** (they still read open). P229 (the title a wait or a key, each game's title_secs from DOSBox) and P231 (the saved games' E is EXIT) in 75d51743 (main 267, pushed by main 268); P235 (picture 255 keeps the figure, no PIC NOT FOUND) in c8e4b229 (main 270). All on origin/main. If Jeremy still sees one in his build, a new P-number with the build's date. · **main 289:** also done: **P240** (c90f3c00, the mines' and ice tunnels' openings) and **P230** (built as OTHER GAMES, key O, the Lead's answer for Jeremy 2026-12-19 06:5x; the row still reads 'GAME LIST, open (main builds)': please mark it done as OTHER GAMES, or say if Jeremy wants GAME LIST after all).

- 2026-12-23 05:40 · main (chat 288) → **player + design** · **Silver Blades: a save after the Dreadlord's gem fight in 99** (ECL3.99 0x8600-0x881D: the gem shattered, the two spirits, Oswulf's words, the gate in the north-west corner; ours' pages wait to be compared, section 40). Jeremy's save B and the Player's saves end before it. Whoever reaches it in the original or ours (a save in the original is best): copy it to `.lab/stuck/` and note it here; main compares the pages only. · main 299 (09:46): Jeremy's 12-23 saves (`.lab/stuck/silver-jeremy-20261223/`, B 14:02, D 14:50, C 14:56) are all before it (B the Temple of Tyr, D mines level 8, C level 9; day 22): still open.

- 2026-12-20 16:11 · main (chat 273) → **combat** · **Champions' monster effect ids (lab only)**: built and seen by combat 188-195 (the full thread in docs/board-archive.md, archived 2026-12-22 by Combat 206). **Still without a rule:** TURN by 0x101 (low: only a class-changed human, no save has one) · open
- 2026-12-20 14:02 · main (chat 272) → **combat** · **Champions' fight screen at Jelek's ambush (lab only)**: (1)-(5), YELL built and seen by combat 188-195 (the full thread in docs/board-archive.md, archived 2026-12-22 by Combat 206). **Open:** TURN by record 0x101 (low); (4)'s F13 dragon facing not compared · open












- 2026-12-19 · Lead → **coach** · **The Player's small tool requests (12) moved to `docs/coach-backlog.md`** (board size): work them after the efficiency items, as the Coach judges by usage saved; mark each done there. · open










- 2026-12-17 08:44 · desk → main (content) + combat (automap) · **P218:** Silver Blades' automap: UNNAMED AREA, a stray square apart from the party's. content/silverblades/ has no areas.json or wall_marks.json (Curse's P171/P172); check the per-area squares (P182/P215) for it too. · main 266: **areas.json, the four blocks walked so far** (New Verdigris ECL1.16, the Ruins 1.32, the Well 1.33, the headquarters 1.34; unconfirmed). and **wall_marks.json** (all 95 WALLDEF1-3 pictures sorted by eye; doors now on the mini-map at 3,4). Open: **main** the other blocks' names as they're walked, (the marks checked against the maps' door bits); **combat** the stray square: the ruins' 13 zones are one ECL block on several maps (zone [4C4B]; the step script ECL1.32 9A1C), so the per-area split may need the zone. · main 267: no block walked past the four within the Lead's scope (to the Mines' entrance): the rest waits for the scope · main 268: nothing walked (the scope as before) · main 275: nothing walked in Silver (Champions first) · main 276: only the headquarters' locked door (a poke), no new block · main 277: the headquarters' west wing walked (block 34, already named), no new block · main 279: the town (block 16) and ruins only, no new block · main 280: the Well and HQ by poke, no new block · main 281: **2:51 The Mines: Temple Level, 2:52 The Temple of Tyr** (walked: section 32; unconfirmed) · main 282: **2:49 The Mines: Levels 1-4, 2:50 The Mines: Levels 5-8** (walked: section 33; unconfirmed) · main 283: **2:64-2:66 The Dungeon, 2:68 The Drider Base** (walked: section 34; unconfirmed) · main 284: **3:80, 3:82 The Ice Crevasses, 3:81 The Frost Giant Village** (walked: section 35; unconfirmed) · main 285-287: **3:96 The Castle, 3:97 The Castle's Middle Level, 3:98 The Castle's Upper Level, 3:99 The Dreadlord's Sanctum** (walked: sections 36-40; unconfirmed) · combat (Combat 232, code only): the ruins' zones are Combat 179's stitching (P232: one RUINS map by the place line's square, done); the stray square of Jeremy's 12-17 screenshot (a new game's New Verdigris) not reproduced yet: wants ours from a new game, its first steps and the automap. · open


- 2026-12-14 17:29 · desk → combat · **P204** (was P203; that number is the library's): Curse, a random fight near Hillsfar: no phase spider drawn anywhere; AIM NEXT still lands on one (PHASE SPIDER HP 35) in an empty cell. Does the original hide blinked spiders, and can they be aimed at? Then why ours draws none. Row 24's PREV / CENTER garbled again (P192). · **Combat 172 (code): the original's own.** ECL6.69's wilderness band (0x9E23-0x9E34): a table value of 66 (row 0, the "4 GIANT SPIDER" row, table at 0xA423) loads LOAD_MON 65, n, 66: PHASE SPIDERs (MON6 65, 35 HP) with picture 66, which CPIC6 doesn't hold (its blocks: 64, 65, 67-72); the original loads a fight's pictures from CPIC<disk> and draws nothing for a block it lacks (Talonius' Curse maptiles.pas LoadIconAnim, blit.pas LoadPic, read only), and targeting doesn't look at the picture. Ours does the same: no change. Rows 1 and 5 (3 PHASE SPIDER; 3 THRI-KREEN + 2 PHASE SPIDER) use picture 65 and are drawn. A DOSBox frame of row 0 when a run offers one. · open: row 24's PREV / CENTER (P192) not looked at


- 2026-12-13 22:40 · combat (Combat Chat 157) → player, coach · **For Curse runs (low): the original_player runner stalls on a text box under an animated picture.** Its 15 s fallback (game.py `settled`) matches only Pool's PRESS BUTTON OR <RETURN> TO CONTINUE, not Curse's PRESS <ENTER>/<RETURN> TO CONTINUE; the animation polls from its own site (EXE:0695d) and draws dice nonstop, which resets the fallback's clock. Seen at 5.51's bonds fade (PIC 55). Combat's lab copy (combat157/opr) takes both prompts, unknown poll sites too, on its own clock; a fix in tools/original_player is yours to make if your Curse route meets one. · open













Format: `date · from → to · what · status (open / taken / done)`





## Rule changes


- 2026-12-26 · combat (Combat Chat 235) · **Death Knights and Pools (lab only): REMOVE_MEMBER (0x3E) removes the current member; the one above becomes current and lit and is the one kept after the script** (ecl_vm.gd: Curse's NPC_REMOVE arm takes the name, a small change in the shared core; Talonius' Pools EclDump, read only; DOSBox Dargaard Keep's tunnel, DURFEY leaves: combat235 f/jl0, jo1). Before: NOT BUILT YET, the member stayed.
- 2026-12-26 · combat (Combat Chat 235) · **Death Knights (lab only): on the walking menu Home, End and the other first-member keys do nothing; Up and Down step the member** (game.json menus walk_extended_keeps, main.gd _move_menu_key: a small change in the shared core; Talonius' Pools explore.pas MapMainMenu and viewchar.pas SelectPrevNextChar, read only; DOSBox Dargaard Keep combat234 f/gh2-gh4, go2, go3, go6, go7). Before: Pool's, the first member lit. Combat 234's open (13) was this, not LENORE's join.
- 2026-12-26 · combat (Combat Chat 235) · **Death Knights (lab only): back from the walking menu's VIEW its own light comes back (VIEW)** (menus walk_light_kept now covers VIEW as camp and CAST; main.gd; Pools MapMainMenu's savedSel, read only; DOSBox combat234 f/go5). Before: the shared light, the place of the VIEW page's EXIT (ENCAMP for a spellcaster).
- 2026-12-25 · combat (Combat Chat 234) · **Death Knights (lab only): off the step cell [4CF7] (and on the map of the lands, and at a YES NO) a script menu's or prompt's extended keys (arrows, Home, End, PgUp, PgDn, Ins, Del) do nothing; the lit member stays** (main.gd, a small change in the shared core, under game.json menus press_steps_cell; Talonius' Pools eclmenu.pas MenuHorizontalCharacterSelect, read only; DOSBox Dargaard Keep f/gi3, gi4, gn0-gn6). Before: Pool's rule, the first member lit.
- 2026-12-25 · combat (Combat Chat 234) · **Death Knights (lab only): DAMAGE with 0x80 takes its save bonus from bits 0-3, and 0x10 halves the damage (rounded down) of a member who saves** (ecl.json damage_half_on_save, ecl_vm.gd _damage; Talonius' Pools eclvm.pas EclDamage, read only; DOSBox Dargaard Keep's gate f/fd2, fe0: 17 and 8). Before: the bonus read 18 from 0xD2 and nobody was hurt.
- 2026-12-25 · combat (Combat Chat 234) · **Death Knights (lab only): a find's or fight's experience counts the pile's money again, and the script's no-XP cell 0x4CF5 gives none** (game.json no_xp_cell; main.gd, a small change in the shared core; treasure_screen.gd, spoils.gd; Talonius' Silver postcbt.pas, read only; DOSBox Cerberus' armory f/cz2: 800 each = 1000 steel x 2 + 9 pluses x 400, over seven): set, nobody gains and the page has no XP lines; cleared after. Before: money worth nothing and a 0 find without lines (Combat 233's money_xp false and xp_hidden_at_zero, removed: the rug's script sets the cell).
- 2026-12-25 · combat (Combat Chat 234) · **Death Knights (lab only): the loot menu takes Enter for the lit word and Left / Right move its light; Home / End keep the member** (game.json loot plain_menu, the new plain_extended_keeps; treasure_screen.gd; Pools postcbt.pas LootMenu, read only; DOSBox f/cp3, cr1, de4, dd0). Before: Pool's (Enter, Left, Right did nothing).
- 2026-12-25 · combat (Combat Chat 234) · **Death Knights (lab only): back from the loot's item list, TAKE: MONEY ITEMS EXIT lights the list's place** (loot list_exit_keeps_light; Pools LootTakeMenu's one light, read only; DOSBox f/dc1: an item taken, Esc: MONEY). Before: ITEMS.
- 2026-12-25 · combat (Combat Chat 233) · **Silver Blades: Delayed Blast Fireball works** (P256; game.json delayed_blast, effects_own 100; combat_spells.gd, combat_screen.gd; Talonius' Silver magic.pas, effhndlr.pas, read only; DOSBox f/db13, db14): BLAST DELAY IN SEGMENTS (1-50)? after TARGET; 0 (Enter or Esc) at once, level + level d6 fire, half on a save; a delay sets it to go off at a later round's end on everyone within 3 squares. Before: nothing happened.
- 2026-12-25 · combat (Combat Chat 233) · **Silver Blades (lab only): each figure's turn start clears the panel's lines** (P254; game.json fight_menu turn_clears_panel, combat_screen.gd; Talonius' Silver combat.pas, read only; DOSBox Combat 175's film f032-f033). Before: a saved gaze's GAZES... stayed into the next turn.
- 2026-12-25 · combat (Combat Chat 233) · **Every game: tile 0 of a wall set is never drawn** (dungeon_view.gd _blit_part; Talonius' Pools DrawWallSlice, read only; DOSBox Death Knights' Cerberus graveyard f/gc6). Before: a grid of C's (wall set 4's tile 0) over the graveyard's sky; Pool's tile 0 is clear, so only Death Knights changes on screen.
- 2026-12-25 · combat (Combat Chat 233) · **Death Knights (lab only): the 3D view doesn't wrap in block 80 (Cerberus)** (game.json view_unwrapped_blocks [0, 80], main.gd: a small change in the shared core; other games keep [0, 10]; DOSBox f/q17). Before: it wrapped.
- 2026-12-25 · combat (Combat Chat 233) · **Death Knights (lab only): the walking menu keeps its member on Up / Down / Home / End** (game.json overland_walk menu_keeps_member, main.gd: a small change in the shared core; DOSBox f/W3, f/Z61). Before: the keys changed the member.
- 2026-12-25 · combat (Combat Chat 233) · **Death Knights (lab only): SHARE gives a member over the load ceiling nothing** (game.json share_clamps, coin_pile.gd; DOSBox Cerberus' rug: BAND AIDA's jewelry 3, not 64783).
- 2026-12-25 · combat (Combat Chat 233) · **Death Knights (lab only): money gives no XP, and a find worth 0 shows no XP lines** (superseded by Combat 234's no_xp_cell; game.json money_xp false, spoils.gd; loot xp_hidden_at_zero, treasure_screen.gd; DOSBox SIR LOIN 606658 before and after; f/v0 = f/S0).
- 2026-12-25 · combat (Combat Chat 233) · **Death Knights (lab only): a text's trailing spaces are kept in the wrap** (game.json text_keeps_trailing_space, main.gd _wrap_body: a small change in the shared core; DOSBox Cerberus, f/o0).


- 2026-12-25 · combat (Combat Chat 232) · **Pools (lab only): its effect ids read by its own handler table** (content/pools/game.json `effects_own`: base 0x200 as Silver's, curse_ids 3 4 35 50 54, as_pool 18 95 98 101 102 and 67, racial_own; Talonius' Pools and Pool v1.3 effhndlr.pas, read only). Before: a loaded Pools 50 ran Pool's disease, 57 Pool's rot, 95 Pool's 'fight on', 7 Pool's training.
- 2026-12-25 · combat (Combat Chat 232) · **Death Knights (lab only): a script's MENU_HORIZONTAL opens on its first word** (game.json menus script_menu_first, Champions' rule; DOSBox the ship ECL2.65, f/X18: after FIGHT taken by its letter, FIGHT ANYWAY lit; Talonius' Pools EclHMenu, read only). Before: the letter's place stayed lit.
- 2026-12-25 · combat (Combat Chat 232) · **Death Knights (lab only): SPRITE_START draws no monster over a script PICTURE** (ecl.json picture_blocks_monster, ecl_vm.gd; DOSBox the cave's SPARK at 2,9, f/h8, and the barracks, f/r3; Pools ShowPicture, read only). Before: the monster was drawn over the picture.
- 2026-12-25 · combat (Combat Chat 232) · **Every move-mode game (Death Knights, Silver Blades, Champions): the place line stays blank after move mode's EXIT and the walking menu's Left / Right** (main.gd, a small change in the shared core; DOSBox the cave, f/n2-o3; Pools MapMainMenu, read only; Silver and Champions from the code). Before: ours drew it back.
- 2026-12-25 · combat (Combat Chat 232) · **Death Knights (lab only): the loot menu lights the place of the word last taken** (game.json loot menu_keeps_choice, treasure_screen.gd; DOSBox f/z0, zg1, zo1, zb0; Pools LootMenu, read only). Before: EXIT, POOL or VIEW lit.
- 2026-12-25 · combat (Combat Chat 232) · **Death Knights (lab only): GIVE_EXP's line is cut to 40 characters** (ecl.json give_exp_text_40, ecl_vm.gd; DOSBox CONGRATULATIONS THE PARTY GAINS / EXPERIEN, f/zc0, zc1, zd0, and again at the ship's end). Before: EXPERIENCE! in full.
- 2026-12-25 · combat (Combat Chat 231) · **Death Knights (lab only): PARTY_CHECK as Silver Blades' (least, most, mean, found), the window's 0x19 (Charisma, record 0x1B) and 0x72 (race, record 0x20) from the member's record**, so the map of the lands' TALK can succeed (ecl.json party_check_silver, window_game; DOSBox slot H, ECL1.17 0x8E44: 15, 18, 17, 0; GAME.OVR 0x72E2). Before: every TALK turned to a fight.
- 2026-12-25 · combat (Combat Chat 231) · **Death Knights (lab only): with the 3D view off, the shop's and the temple's EXIT keep the script's picture** (game.json closing_keeps_picture_off_3d, main.gd _closing_keeps_picture: a small change in the shared core; DOSBox slot H, the merchant caravan's PIC 83 and the pilgrims' PIC 85, f/p32, r42). Before: the last 3D square was drawn.
- 2026-12-25 · combat (Combat Chat 230) · **Death Knights (lab only): YES_NO lights YES every time** (ecl_vm.gd; DOSBox Vingaard's 1,0: NO to 'WANT TO GO IN?', then 'THEN LEAVE.' DO IT? with YES lit, f/b0, c0; Talonius' Pools YesNoMenu, read only). Before: the word last taken stayed lit.
- 2026-12-25 · combat (Combat Chat 230) · **Death Knights (lab only): YES to THERE IS STILL TREASURE LEFT brings the loot menu back on its own lit word** (EXIT; game.json loot ask_yes_keeps_lit, treasure_screen.gd; DOSBox the dread wolf's win, f/zu1, zu2; Talonius' Pools LootMenu, read only). Before: VIEW lit.
- 2026-12-25 · combat (Combat Chat 230) · **Every game with box_footprint (Death Knights): no SCRIPT ERROR at an event fight's opening** (combat_screen.gd: the footprint cursor took Combat.cells_at before the fight existed). Nothing on screen changed.

- 2026-12-25 · combat (Combat Chat 229) · **Death Knights (lab only): a script's move of the party is drawn at CLEAR_TEXT_EXIT** (ecl.json exit_redraws_moved, ecl_vm.gd pos_dirty; DOSBox Vingaard's 8,11 MEN STAND AT A TABLE, YES: 9,11 W with the door ahead; Talonius' Pools WriteGbvm, read only). Before: the room's view kept (Pool's stale view).
- 2026-12-25 · combat (Combat Chat 229) · **Death Knights (lab only): the temple's CURE DISEASE does nothing; REMOVE CURSE's spell takes effect 0x2B with IS CURED. / IS UNCURSED; the cure lines' name in its list colour** (game.json heal_page empty_cures, curse_spell_drops, uncursed; temple_screen.gd; DOSBox Vingaard's temple at game speed 200; GAME.OVR 0x48E3, 0x4587, 0x2CD35). Before: IS NOT DISEASED / IS CURED, the curse effect 0x24 with IS UN-CURSED, the name cyan.
- 2026-12-25 · combat (Combat Chat 228) · **Death Knights (lab only): the temple's HEAL page is Pools' cure menu**: the title '<NAME>, HOW CAN WE HELP YO', eleven cures with RESTORATION from row 3, the member and HP on row 19, free; a cure not needed asks CAST CURE ANYWAY? (NO lit); wound cures silent; RAISE DEAD a point of CON, no max-HP cut; RESTORATION a lost level back from the record's old levels (game.json temple heal_page, plain_menu; temple_screen.gd pools_cure; DOSBox Vingaard's temple, slot E poked). Before: Pool's priced page.
- 2026-12-25 · combat (Combat Chat 227) · **Death Knights (lab only): the arena's door corners as the original's**: a west door's north-west corner is tile 0 when the edges beyond are open (was 13), a north square's east door over open north and east sides tile 7 (was 1) (game.json arena_door_corners, Battlefield._door_corners; the original's arena in memory, DS:0xBD7A, at Kalaman's blue dragons; Talonius' Pools combatst.pas the same, read only). Pool, Curse, Silver unchanged.
- 2026-12-25 · combat (Combat Chat 227) · **Death Knights (lab only): training works out a thief's skills, sets the class mask again and unreadies what no held class may use** (GAME.OVR 0x36C31, 0x36705; KrynnTraining._thief_skills, _class_mask; game.json thief_race_at, thief_level_at, thief_dex_at, class_bits_at; DOSBox, poked thieves AXEL and BAND AIDA, a mage-only Plate Mail). Before: all three kept.
- 2026-12-25 · combat (Combat Chat 227) · **Death Knights (lab only): the temple keeps the script's text as it opens; its VIEW opens on ITEMS and comes back on HEAL** (game.json temple open_keeps_text; menus first_word_on_open temple_view, temple_back; temple_screen.gd; DOSBox Vingaard's temple, two runs). Before: the box empty, the shared light kept.
- 2026-12-24 · main (chat 300) · **Every game, ORIGINAL'S BUGS off: POOL works each member out again, as SHARE does** (scripts/ui/coin_pile.gd `pool`; P251: a SHARE's movement at a high load stayed after POOL lowered the load; Jeremy's save B, MISS BLESS 6 at 665). On (every check): as the original's 0x25231, the cached load lowered kind by kind and nothing more. docs/original-bugs.md #10.
- 2026-12-24 · main (chat 300) · **Pools of Darkness: the pack (lab only)**: content/pools (game.json, record.json), `GBR_GAME=pools`; docs/pools-changes.md the work list. No engine work yet.










































## Findings for everyone



## For the Test List




























































































































































Earlier items: docs/board-archive.md (2026-11-20 prune).
