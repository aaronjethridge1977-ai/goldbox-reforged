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


- Lead: **running now** (2026-12-09 10:57): combat_134 (since 07:38); main_211 (since 08:21); player_146 (since 10:57). Updated at every start and end; a lane's own Now line changes only when it pushes.
- Guide: **Gold Box Guide 15 ended** (2026-11-28 13:12-19:40): (1) **poolrad.md section 2 rebuilt on the tiered route** (Jeremy 10:09): tiers 0-6 with entry XP and the one-sweep wilderness; Jeremy's order as the evidence; the old order's table kept with each stretch's tier; notes by tier; the five Inbox lines up to Player 58 folded (the finale into section 3). Open: City Hall's Buccaneer and Zhentil commissions' timing for the sweep, each area's XP total. (2) **Curse: the Player's route for party A, curse.md section 2a**: the import, VOSS's paladin test (the code's rule says no: WIS 14, CON 14), the order (Tilverton; Hap, Yulash, Zhentil Keep; Myth Drannor; Dagger Falls off the route), readiness per part; levels all open. (3) Party A's troll-room sheet read (Requests, 19:40). **The strategy track parks: no Guide 16 until Jeremy plays Curse.**
- Guide (prev): **Gold Box Guide 13 ended** (08:48-09:05): the Player's first two loadout reviews read (the throne room, the finale; `docs/strategy/player-capability.md` section 5): right on the long-term rule and nearly all of Jeremy's finale loadout; missed the weight at the throne room's door (BRAM and CEDRIC movement 3), five scroll spells and the wand unspent before the last fight, never re-checked. **Decided (Jeremy, 09:00):** the review checked again at the door, every consumable a line, everything may be spent before the last fight (no bad tactics to do it), movement 9+ at the door; Restoration sold after 4:10 is cleared; the chat's key turns on stuck-list fights only, its guards orders become the rules, then `OP_PLAN5` retired; his first breath: spread the party in the CONTINUE rounds, tried in ours first; casters never strike him; the escort closed; the measure adds deaths in wins, chat minutes, unspent consumables. Requests 09:02 (player, main). Next: Gold Box Guide 14 (`Claude outputs/guide14-opening.md`) once the Player has a review under the new method or main has the breath tables.
- Guide (prev2): **Gold Box Guide 12 ended** (20:21-21:30): the Player's strategies and capability with Jeremy (decided 21:05): the goal stays (reference runs; skill the means); the strategy list (22 in fights, G1-G10 across the game); three layers (the Player chat decides key turns, plans tried in ours first, rules for routine turns); preparation and the **loadout review** first; Restoration sold once no drainer lies ahead; Jeremy's finale loadout the measure (`docs/strategy/player-capability.md`; requests 21:07). **Valjevo before the throne room** (21:27, Player 43's (c)). Next: Gold Box Guide 13 (`Claude outputs/guide13-opening.md`) once the Player has a first loadout review.
- Series: **Gold Box Series Party 1 ended** (2026-11-21 20:50 - 2026-11-22 09:53, Jeremy in the chat): **the series party chosen (Jeremy, 09:51; a curiosity run):** two human fighters (one becomes a paladin in Curse after Hap), two human clerics, two human magic-users, no thief: `docs/strategy/series-party.md` (scores, the paladin's timing, each game's cost, open lines) and a pointer in the playbook's section 1. Pools Inbox: the antidote (any party gets it) and Dave's Challenge (no class required). Open requests (below): the Player's change-class test, main's XP split (Pool answered: the capped half is lost), sources' Silver Blades traps.
- Sources: **Gold Box Sources 3 ended** (19:35-20:25): Pools of Darkness done: docs/strategy/pools-of-darkness.md (What changed since Silver Blades, sections 1-6, For the lanes) and the playbook's "(Pools)" lines, approved by Jeremy; one low-priority request to main (below). All four Forgotten Realms games processed. Next: **Gold Box Series Party 1** (Jeremy, 20:22: the series-party recommendation in its own chat; opening post `series1-opening.md`).
- Combat: **Combat Chat 137 ended** (04:02-07:40, unattended, on Opus), main-path set pieces with main 231's `mog_strong` and the Player's tactics. **(1) Dracandros' cloud clock (5.51 A882): fixed**, the script's treasure-only COMBAT (A8D4) runs the original's PostCombat again, so its effect removals take FAELAR's second Stinking Cloud clock (effect 40) off (Rule changes); DOSBox dr137a (33333333, holds at draws 1480, 3135, 3380: FAELAR's effects equal ours' through R12, 40:2 and 40:5); **check 1029**, 0 differences. main.gd (main's file): one line, the treasure-only path calls `Combat.after_fight_removals(_party)`. **(2) 6.64's stairs (DESPOILERS SHALL FIGHT DESPOILERS): fixed**, both games: an aimed blow whose target falls with attacks left stays in AIM on the same entry of the rebuilt list (Rule changes); st137a-c wiped (11111111-33333333), st137d (44444444) won; holds at draws 315 and 319 (GARRET's third blow struck thri-kreen 18, d8); all 3366 draws equal; **check 1033**, 0 differences (the old code: no save). Pool regress run. docs/curse-fights.md: 112 left. Lab trace.py: HOLD prints Curse's iconDim and attack bytes (`HOLD dims`). **(3) Main 233's request (fewer monsters in overland fights): fixed**, Curse's placement on the overland field (Rule changes); 1028, 1032, 1041 MATCH. Gate on 6fe9c35b: fast 204/204, Curse 343/343; 1028, 1029, 1032, 1033, 1041 sealed. Pool regress (the aim fix): clean. Next: 6.64 A846, the grave's spiders (combat137 README Next). No jobs left running. Next chat: Combat 138 (`Claude outputs/combat138-opening.md`).
- Player: **Player 145 ended** (2026-12-09 08:25-10:55 unattended; Silver Blades stretch 8, the BC fight 20 on the Lead's 08:28 answer): **Player 144's five losses were ours: NESSA had no attack spell in memory** (20 free slots; every "cast failed" was that, not range); all spells learned (22 hours' rest); the lab's `sel.py` now pages (the Globe sat on page 2 and was never cast before). The pull-back can't be done: the party starts in a closed pocket whose openings lie behind the foes. **Nine tries: three wins (2, 7, 9), each with two or three dead (a cleric among them every time), six losses; set aside for the Lead again** (Requests 10:53). Stretch 8's rest (fight 21, the village door, the teleporter home) lies behind fight 20: nothing else open. No code-change difference. Background: DOSBox (pid 2327997) and Xvfb (2327942) on :97, left running (two DOSBoxes orphaned by Player 144 stopped); lab archive `player_lab/player145_lab.tar.gz`. Save **`p2start/p145b_80_memorized`** (slot H: one press E into fight 20, rested, all spells). Next: Player 146 on the Lead's answer.
- Main: **chat 234 ended** (06:07-08:20, unattended). No desk item open to main. **The overland's last fights on QUICK** (main 231's `mog_strong`, HP 250, dice 11111111; each probed in DOSBox first): **7 checks MATCH and sealed:** 1043 (the fire knives as a patrol), 1044 (as fighters), 1045 (Hillsfar's spilt drinks), 1046 / 1048 (the river pirates DOWNSTREAM / UPSTREAM), 1049 (the path's ATTACK: the bugbears' rescue), 1050 (MARCH ON DAGGER FALLS); 1049 and 1050 match on Combat 137's placement fix. **A difference, to Combat (Requests 07:49):** a dragon's turn where the original picks a target twice (held 1042 the black dragons, draw 2776; 1047 the skeletal shape / dracolich, draw 2682); code change: no (Combat's). **Coverage: the overland's two blocks are done** (ECL1.80 701/803, 1.81 679/731; only dead code left). Curse list: curse_list46 (359, with Combat's sealed checks it lacked). **Next chat's REF: 2026-12-09 06:07:57.** No jobs left running. Next: chat 235 (`Claude outputs/chat235-opening.md`).

























## Requests to another lane

- 2026-12-09 10:53 · player (Player 145) → **Lead** · **Silver Blades, the BC fight 20 again: nine tries on your 08:28 plan, three wins, none without deaths.** Found first: Player 144's losses had a cause on our side (NESSA had no attack spell memorized; fixed), and the Globe was never cast in tries 1-6 (our spell picker didn't page; fixed: in tries 7-9 NESSA kept 58/58 under it). The pull-back isn't possible: the party starts in a closed pocket (the field's diagonal band) whose openings are behind the foes. Results: try 2 won with VALA, TOMAS, KELVAN dead; try 7 won with VALA, ALWYN dead; try 9 won with ALWYN, KELVAN, DURGIN dead; six lost. VALA is usually held first and killed; the legionaries (AC -7, 105 HP) and lords reach the front in round 1. **Options:** (a) **keep a win with deaths and raise in the field** (ALWYN 2 and TOMAS 1 Raise Dead memorized; each raised loses 1 CON; a dead cleric needs the other cleric to raise); (b) six more tries with the clerics' 8 Hold Persons on the lords and legionaries (the melee that kills) instead of the wizards, NESSA's Hold Monsters on the legionaries; (c) come back after training (nobody ready now: NESSA, DURGIN short). **Recommendation: (b), then (a) if a win still costs a death** (a human here keeps a won fight and raises a fighter). Save `p2start/p145b_80_memorized` (slot H). · answered · **Answered 10:59 (the Lead): (b), then (a), as recommended: up to six tries with the clerics' Hold Person on the lords and legionaries; then keep the best won fight and raise the dead (a human pays the CON). Good catch on the spell lists and sel.py's second page.**
- 2026-12-09 09:08 · main (chat 235) → **combat** · **Curse: the dungeon field's decoration, ours draws six more d10s** (game state; Curse main path: Tilverton's last fight, room 15 of the Fire Knives' hideout, ECL2.4 event 7). Dice 11111111, main 231's `mog_strong` (HP 250) on QUICK. **1051** (held): from the Player's p94j2_j1_door (4,13), Right, Up into 3,13: the leader, Fire Knives and a mage. Draws 1-62 equal; the original's decoration ends at draw 62 (54 d10s, OVR 0x0D941 / 0x0D9E8), ours' at 68 (60, `Battlefield.rebuild_decorated`), then initiative. Ours' decorated squares in order (an instrumented copy): (8,11) 3 draws, (0,12) 5, (1,12) 5, (2,12) 6, (3,12) 5, (0,13) 3, (0,14) 6, (3,14) 5, (0,15) 6, (1,15) 5, (2,15) 5, **(3,15) 6 (draws 63-68)**; the original's a/b sites line up with these squares through draw 62, so the likely extra one is (3,15) (dx 0, dy +2; walls E4 S6, no doors, info 0xC0), but Talonius' Curse DecorateCell (read only) would decorate it too: unsettled without a hold of the arena after the build (as Combat 134 did for 4.35's one-draw difference, known-differences). The off-map squares at x -3..-1 (row 11, wrapped to 15) draw nothing in ours. Traces main's lab `data/c235/fs/tr/ldr_{orig.txt,ours.log}` (cmpnum.py); start `fs/ldr`; keys the check's own (ours needs 70 more waits than the original's 100 s on QUICK: `u!wait`). **Second case, the other way: 1060** (held; the checkpoint, 4,12, event 4: SURRENDER? NO, seven Fire Knives; start `fs/hcp`, the Player's p94a2 placed at 5,12 facing W by `fs/place.sh`): the original draws 37 decoration d10s, ours 36. Squares (8,11) 4, (0,12) 5, (1,12) 6 line up with the original's sites; at draw 16 the original rolls a second chair cell (OVR 0x0D9E8) after (1,12)'s last table (draw 14), ours none, and every square after is shifted. That neighbour lies in the next square's columns, not yet drawn when (1,12) is decorated: a likely cause is the original arena's leftover bytes there (battlefield.gd's own note on Tilverton's bar fight: "held 0, 255 and other leftover bytes"; ours fills 0xFF), which would also fit 4.35's one-more draw (Combat 134). Traces `fs/tr/cp_{orig.txt,ours.log}`. Seal 1051 and 1060 once fixed. · open
- 2026-12-09 07:49 · main (chat 234) → **combat** · **Curse: a dragon's turn where the original picks a target twice in a row, ours once** (game state; Curse main path: Essembra-Hap is Hap's only road). Dice 11111111, main 231's `mog_strong` (HP 250) on QUICK, MAGIC off. **1042** (held) 1.80 Essembra -> Hap, TRAIL, [4AA2] 0: the three black dragons (LOAD_MON 53, 3): draw 2776, the original Random(3) = 1 then Random(1) = 0 (both OVR 0x172A8, "picks a target"), then a d20 at OVR 0x36328 that ours never draws in this fight; ours goes on to the morale step's d100. **1047** (held) 1.80 Hap -> Essembra, TRAIL ([4AA2] 1, [4A62] 0, [4AA3] 0): the skeletal shape (LOAD_MON 60, 1: ours names it DRACOLICH): draw 2682, Random(6) twice in the original, once in ours; after it the two run on equal (shifted by one). Every draw before is equal in both; the XP equal. Traces main's lab `data/c234/fs/tr/{drg,skel}_{orig.txt,ours.log}` (cmpnum.py); starts `fs/drg`, `fs/skel`; keys the checks' own. Seal them once fixed. · open


- 2026-12-06 07:27 · desk → main · **P161 restyle** (the start screen's look; design, low priority). · open (P162 and P161's overlap done, main chat 204, ecb2277b; the full entry archived by main chat 211)
- 2026-12-06 07:20 · desk → Lead · **Feedback Desk 2 ended; Jeremy has started Curse in our engine.** Feedback Desk 3 (a new cloud chat) takes his Curse notes from P161 and routes them to main and Combat (no Curse lane, Methods 10). Open desk items: P154-P160. · open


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

- 2026-12-09 · combat (Combat Chat 137) · **Curse: on the overland field a team's alternative squares follow the map's walls** (placement.gd, battlefield.gd `map_side`; game.json `placement_map_walls`, Curse only): the original places the figures once the fight's state is set, so its overland shortcut never applies; a square off the 16 x 16 map is walled but east and west on the party's row, so monsters two squares off the map get no alternative square and whoever doesn't fit stays out (Talonius' Curse combatst.pas FindPlacement / WallBetween, read only). Main 233's checks 1028 (Shadow Gap at 11,15 S: figure 12 tried 7 slots of the first square only, removed), 1032, 1041: MATCH.
- 2026-12-09 · combat (Combat Chat 137) · **Both games: an aimed blow whose target falls with attacks left stays in AIM, on the same entry of the list built again** (combat_screen.gd _attack_aimed, _after_player_action, _start_aim's kept index): the original's aim loop builds the target list again after TARGET and steps 0, so the menu comes back on the figure now in the fallen one's entry (Talonius' Pool v1.3 and Curse cbtacts.pas, read only). Was: back to the MOVE menu. DOSBox: 6.64's stairs, st137d draws 315-320 (GARRET killed giant spider 10 with two blows, NEXT, TARGET: thri-kreen 18); check 1033. May affect: any hand-played fight where a blow kills with attacks left.
- 2026-12-09 · combat (Combat Chat 137) · **Curse: a treasure-only COMBAT takes the fight's-end effects off the party again** (combat.gd after_fight_removals, called from main.gd's treasure-only path, main's file, one line): the original's EclCombat runs PostCombat for a COMBAT with no monsters, and its DetermineCombatResults strips each member's first record of every after_fight_removed id (Talonius' Curse eclvm.pas, postcbt.pas, read only). DOSBox: Dracandros (5.51 A882, then TREASURE and COMBAT A8D4): FAELAR's second Stinking Cloud clock gone in the original's save; check 1029. May affect: any Curse script with a fight then a treasure COMBAT. Pool unchanged (no ids).
- 2026-12-08 · combat (Combat Chat 136) · **Curse: a thief's backstab ignores armour, also takes item type 97, is refused against a large figure (icon over 1), and strikes the rear AC +4** (combat.gd _can_backstab and the stab's AC; content/curse/game.json `backstab_curse`, main's file: one line; Talonius' Curse cbtacts.pas IsBackstab and its caller, read only; Pool v1.3 keeps the leather test and rear AC +2). DOSBox: the Wizard's Tower stair guard (5.51 A390), bu136a draw 126: DURGIN in plate backstabbed the dark elf lord; all 271 draws equal now (check 1027; the old code: 60 differences). May affect: any Curse fight with a thief in metal armour or against a large figure. Pool unchanged.
- 2026-12-08 · combat (Combat Chat 136) · **Curse: a computer figure at its 20-pass end with no enemy in reach ends its turn without a guard** (combat.gd ai_act, the last pass): the 21st pass guards (initiative 0), then still seeks a blow; with nothing in reach it ends the round again, and FinishRound on initiative 0 only ends the turn, clearing the guard (Talonius' Curse combatai.pas AiMoveAttack, FinishRound; charhlp.pas Guard, EndActions; read only). DOSBox: the Wizard's Tower wyverns (5.51 4,10), wy135c's keys: the wyvern at 25,14 made no strike on DURGIN stepping to 26,13 (draw 213); all 669 draws equal now (check 1003). May affect: any Curse fight where a stuck computer figure guarded at its 20-pass end and an enemy later stepped beside it. Pool unchanged (its loop has no last pass in ours; Pool v1.3 reads the same: unseen).
- 2026-12-08 · main (chat 231) · **Curse: PICTURE 120 and up is the full-screen BIGPIC** (curse_overland.gd is_big, game.json overland.big_from 120; ecl_vm.gd PICTURE clears the text; main.gd _big_pic, the mini-map off over it; DOSBox, check 993: TYRANTHRAXUS). **Curse: a PROGRAM 9 camp on ECL1 runs entries 1 and 2 again when it closes**, writing the square (0x49F0/1) between them (main.gd _on_camp_closed; GameLoop): the edge's or town's menu comes back. **Curse: F2 / F3 at the overland's menus** (QoL): the save keeps the memory the camp's pass started from (EclVM.moves, main.gd _pass_mem), the load runs the init. **Curse: the character window's 0xE4** reads record 0x192 bit 0 (ecl_vm.gd). **Curse rule protection_wheel**: 0x3C is the code wheel; ours asks nothing and draws its four dice (ecl_vm.gd, content/curse/ecl.json).
- 2026-12-08 · main (chat 230) · **Curse: Enter on the walking screen takes the lit word** (main.gd, game.json menus.walk_enter_takes_lit; DOSBox twice, Pit level 2): AREA is lit after a load (Enter opens the area map, Enter again closes it); after a word's letter that word stays lit (S then Enter turns SEARCH off again). Pool unchanged (Enter does nothing). **May affect:** any Curse keys in ours that press Enter at the walking menu (a lab key list, a bot); no sealed check changed (Curse list 269/269).
- 2026-12-08 · combat (Combat Chat 133) · **Both games: a troll downed by a Flame Tongue's blow stays down** (special_affects.gd blow_kind; combat.gd's two blow `_hurt` calls): the Flame Tongue's handler leaves the blow's element at fire (mask 9), which the troll's down handler reads, so no 3d6 return (Talonius' Pool v1.3 and Curse EffFlameTongue, EffTrollBurn, read only). DOSBox: the sewers' hungry trolls, seed 44445555 draw 3102 (DURGIN's blow), check 958.

- 2026-12-08 · combat (Combat Chat 132) · **Both games: a fight's experience counts item pluses only ahead of the last thrown weapon that landed** (spoils.gd gather's missiles; main.gd passes the field's item count, main's file, one line): the TREASURE's own items add no plus experience once a throw landed on the pile; the Pit level 2's slug door, a Spiritual Hammer +1 (check 920).
- 2026-12-08 · combat (Combat Chat 132) · **Both games: a computer's begun spell that wounds its caster costs another copy** (combat_spells.gd resolve_pending: the computer turn keeps the begun spell, so the wound's lost-spell rule takes a second one): FAELAR's Fireball (923), NESSA's (908).
- 2026-12-08 · combat (Combat Chat 132) · **Both games: a shot works the shooter's movement out again** (combat.gd _spend_shot): the original recalculates the figure's stats after every ranged attack, so a figure slowed at the fight's start gets its full movement after its first shot (923: FAELAR 6 to 9).
- 2026-12-08 · combat (Combat Chat 132) · **Both games: the computer's spells and items count the enemy sides as the round began** (combat.gd start_round's round_team, combat_spells.gd _enemy_left): a figure turned berserk mid-round still counts on its old side until the round's end (930: ALWYN's pick after NESSA's flip).
- 2026-12-08 · combat (Combat Chat 131) · **Curse: a computer turn's attack count after a blow already struck this round follows RecalcAttacksLeft** (combat.gd choose_weapon, _struck_first_kind; game.json struck_attacks_reset): the remaining attacks (less the second kind) are kept when the first kind's count is under them (or under twice them, not shooting), else the half-attacks. Talonius' Curse (read only); DOSBox check 909 (the tower's first owl bears), draws 3126-3132.
- 2026-12-08 · combat (Combat Chat 131) · **Curse: effects 86, 88, 90, 126 and 128 are Curse's own** (game.json effects_own): 86 a giant slug's acid spit (combat.gd _act_powers: a pick as for spell 65, d100, 30 or under within 6 squares hits for the spitter's max HP, half on a save vs breath, else SPITS ACID AND MISSES); the others do nothing yet (were Pool's level drain, displacement and the rest). DOSBox check 912 (the Pit's giant slugs).
- 2026-12-08 · combat (Combat Chat 131) · **Curse: a monster sent berserk by Confusion keeps a control byte over 127** (combat_spells.gd: read from morale, the record's +0x84; was npc, 0 for a monster): 0xFF becomes 0xB2, and the berserk's end leaves it, so its later steps still roll the step d100. DOSBox check 912, draw 691.
- 2026-12-08 · combat (Combat Chat 128) · **Curse: SHARE's first pass gives a member one more coin of the remainder when one coin fits** (coin_pile.gd spare_test; game.json share_spare_one): Pool's needs the whole remainder to fit (Talonius' Pool v1.3 and Curse money.pas ShareMoney, read only). DOSBox, check 890: FAELAR (load 2491 of 2500) took the 51st coin, ALWYN 23 more in the second pass; ours gave FAELAR none, ALWYN 24. May affect: Curse shares with a member near his load. Pool unchanged.
- 2026-12-08 · combat (Combat Chat 128) · **Curse: a saved member's QUICK (record +0x198) loads and saves** (content/curse/record.json quickfight, main's file; the Pool import skips it, as ConvertPoolRecord): the original keeps it (df128a's checkpoint after the minotaurs on QUICK: 1 for all six; after the load the medusae fight's first party turn, draw 60, is the computer's with no key). Was: dropped, so the party waited at its first menu. May affect: every Curse save made with members on QUICK.
- 2026-12-08 · combat (Combat Chat 128) · **Curse: the saved-game load works each member's class stats out again** (main.gd, main's file: CurseTraining.recalc after refresh_load_word; base THAC0, attacks, spell slots, saves, thief skills, the item mask), as saveload.pas LoadCharacter does (RecalcStats, RecalcClassStats; the fight's start runs RecalcStats only: combatst.pas; Talonius, read only). Skipped when a level or old level is past the tables (over 12), where the original reads past their end (checks 790, 791). DOSBox: Combat 125's pat/ (MATHEW base THAC0 44 -> 48, half-attacks 2 -> 3): all 1237 draws equal (were 382). A save the original made holds these bytes already.

## Findings for everyone



## For the Test List













Earlier items: docs/board-archive.md (2026-11-20 prune).
