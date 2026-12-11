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


- Lead: **running now** (2026-12-10 23:10): combat_141 (since 22:39); main_219 (since 23:10); player_152 (since 22:05). Updated at every start and end; a lane's own Now line changes only when it pushes.
- Guide: **Gold Box Guide 15 ended** (2026-11-28 13:12-19:40): (1) **poolrad.md section 2 rebuilt on the tiered route** (Jeremy 10:09): tiers 0-6 with entry XP and the one-sweep wilderness; Jeremy's order as the evidence; the old order's table kept with each stretch's tier; notes by tier; the five Inbox lines up to Player 58 folded (the finale into section 3). Open: City Hall's Buccaneer and Zhentil commissions' timing for the sweep, each area's XP total. (2) **Curse: the Player's route for party A, curse.md section 2a**: the import, VOSS's paladin test (the code's rule says no: WIS 14, CON 14), the order (Tilverton; Hap, Yulash, Zhentil Keep; Myth Drannor; Dagger Falls off the route), readiness per part; levels all open. (3) Party A's troll-room sheet read (Requests, 19:40). **The strategy track parks: no Guide 16 until Jeremy plays Curse.**
- Guide (prev): **Gold Box Guide 13 ended** (08:48-09:05): the Player's first two loadout reviews read (the throne room, the finale; `docs/strategy/player-capability.md` section 5): right on the long-term rule and nearly all of Jeremy's finale loadout; missed the weight at the throne room's door (BRAM and CEDRIC movement 3), five scroll spells and the wand unspent before the last fight, never re-checked. **Decided (Jeremy, 09:00):** the review checked again at the door, every consumable a line, everything may be spent before the last fight (no bad tactics to do it), movement 9+ at the door; Restoration sold after 4:10 is cleared; the chat's key turns on stuck-list fights only, its guards orders become the rules, then `OP_PLAN5` retired; his first breath: spread the party in the CONTINUE rounds, tried in ours first; casters never strike him; the escort closed; the measure adds deaths in wins, chat minutes, unspent consumables. Requests 09:02 (player, main). Next: Gold Box Guide 14 (`Claude outputs/guide14-opening.md`) once the Player has a review under the new method or main has the breath tables.
- Guide (prev2): **Gold Box Guide 12 ended** (20:21-21:30): the Player's strategies and capability with Jeremy (decided 21:05): the goal stays (reference runs; skill the means); the strategy list (22 in fights, G1-G10 across the game); three layers (the Player chat decides key turns, plans tried in ours first, rules for routine turns); preparation and the **loadout review** first; Restoration sold once no drainer lies ahead; Jeremy's finale loadout the measure (`docs/strategy/player-capability.md`; requests 21:07). **Valjevo before the throne room** (21:27, Player 43's (c)). Next: Gold Box Guide 13 (`Claude outputs/guide13-opening.md`) once the Player has a first loadout review.
- Series: **Gold Box Series Party 1 ended** (2026-11-21 20:50 - 2026-11-22 09:53, Jeremy in the chat): **the series party chosen (Jeremy, 09:51; a curiosity run):** two human fighters (one becomes a paladin in Curse after Hap), two human clerics, two human magic-users, no thief: `docs/strategy/series-party.md` (scores, the paladin's timing, each game's cost, open lines) and a pointer in the playbook's section 1. Pools Inbox: the antidote (any party gets it) and Dave's Challenge (no class required). Open requests (below): the Player's change-class test, main's XP split (Pool answered: the capped half is lost), sources' Silver Blades traps.
- Sources: **Gold Box Sources 3 ended** (19:35-20:25): Pools of Darkness done: docs/strategy/pools-of-darkness.md (What changed since Silver Blades, sections 1-6, For the lanes) and the playbook's "(Pools)" lines, approved by Jeremy; one low-priority request to main (below). All four Forgotten Realms games processed. Next: **Gold Box Series Party 1** (Jeremy, 20:22: the series-party recommendation in its own chat; opening post `series1-opening.md`).
- Combat: **Combat Chat 144 ended** (16:55-22:38, unattended, on Opus), queue items 2-4. **Three game-behaviour changes (Rule changes):** (1) **both games:** members down as a fight starts are bodies a MANUAL spell aim and the computer's cure find (main path: main 239's Mogion (c)); (2) **both games:** an event fight the party fled goes straight to the results, no key; (3) **Curse:** a fled party keeps only the members who ran (main.gd and content/curse/game.json `fled_removes_fallen`: small changes in main's files; Pool's same code is a question to the Lead, Requests). **Checks:** **1199** (main 239's (c): Mogion with Alias alive, ALIAS GRUMBLES; mg1434; 0 differences after (1); held until this push, then sealed). **1200** (main 240's hooded woman YES -> 4.34's Dexam scene, saved after it; hw144a): **1 difference, held, main path, main's area:** the script scratch cell 0x7F79 (request to main below). **Mogion (d)** (FLEE, B069): seen in DOSBox: the members walk off the field in Mogion's first fight, THE MONSTERS CATCH YOU, the fight again with only those who ran; the original lost that second fight in all five runs: no end save, no check; ours' replay of fl144b equals the original's first 8403 draws after fixes (2) and (3) (lab combat144 README; the parting at 8404, FAELAR's delayed Fireball against DURGIN's turn, open: key timing or a rule, Combat 145). (a) not started. **Main 240's request:** **1200** (above), **1201** (the hooded woman's NO: A LARGE GROUP BURSTS IN, the priests' fight; hwn144a; 0 differences), **1202** (a patrol's PARLAY HAUGHTY, DO YOU ATTACK? NO, THE PRIESTS KEEP TALKING, WAIT, REINFORCEMENTS ARRIVE, the fight; pp144a from hw/s0, DICE 22222222; 0 differences); 1201 and 1202 ran on the pushed code (onecheck) and are sealed after the push. Left: the bond's compulsion and 4.34's WAKE UP (made starts: request to main), 4.32's street fights A689 (the pickpocket's failure), B254, B2EE (random street encounters: their dice). Pool regress unchanged (q2k rerun alone: the same 1 lost draw). Gate: on 5bbc378d fast 271/271 and Curse 499/499; rebased on main 241 (1bf999bc): fast 270/270, check_godot OK. **Main 241 sent chk_mb's last difference back (the dead ALIAS's two INVISIBLE records): Combat 145.** 1199, 1201, 1202 sealed after this push. Jobs left: none.
- Player: **Player 151 ended** (2026-12-10 12:32 - 21:59 unattended, the Lead's time cap): the Lead's 12:36 answer: **USE in the lab** (`use.py`, ctl.py `USE ITEM:SPELL`, a spare wand readied mid-fight); **stretch 10 done: the castle guards (33) won with wands and necklaces (try 10, nobody dead), then 35, 47, 4, 41 and 52 each on try 1, nobody dead; Oswulf's spirit met** (journal 56; the Silver Long Sword +5 and Silver Shield +5 to GARRET, AC -9). The town trip was skipped (the wands carried 33). After 47 every wanderer was the castle guards: about 3 of 10 won unbuffed (reloads). No code-change difference. **Open: the walk to the teleporter (12,3) (3 remorhaz, then the Well) and town to train for stretch 11**; stopped at ECL3 82 (6,5) after a remorhaz wanderer (save `p2start/p151u_1x`, slot H: FIXed, not rested). DOSBox (pid 1958089) and Xvfb (1958036) on :97 left running; no other jobs. Lab archive `player_lab/player151_lab.tar.gz`. Next: Player 152 (`Claude outputs/player152-opening.md`).
- Main: **chat 242 ended** (2026-12-10 20:44-23:20, unattended). **No code change; no difference found.** **The Curse list 59 (503 = list 58) in one run: 503/503, EXIT 0** (4987 s, on 65fe2665: chat 241's gate is whole). **22 checks MATCH and sealed (1203-1224; frames equal but the mini-map and the overland marker's blink; all 22 again 22/22 on 1af5837c after Combat 144's push):** ECL3.21 (Voonlar's and Phlan's YOU ARE ABOUT TO LEAVE, NO / YES; the FALSE DOOR; the graffiti), ECL6.69 (a false door: 961 and 962 never reached one, their walks run a square off), leaving Hap (ECL5.48: AKABAR FROWNS / AKABAR SPEAKS ... HE LEAVES; the dark elf gear decays), Dagger Falls' shop (4.37's drow items fade), the Wizard's Tower (ECL5.51: the Trial of the Sphere SURRENDER and lost to the end (the member gone); the stair toll PAY / NO; the trap note read (explodes) and avoided; the spikes and the hidden button; the bedroom's loot; the way out STAY / DEPART / CAVES / VILLAGE). **A one-off in the original:** 1221's first run wrote TOMAS a .FX with another member's effect records; the second run none, as ours (the check holds the second). Coverage (`data/c242/pos/cov242.txt`): 3.21 194/339, 6.69 239/325, 5.48 65/77, 5.51 341 -> 594/714, 4.37 403/750: what is left is fights (Combat's) and a few edge lines (docs/diff-checks.md Chat 242). `curse_list60.txt` (525: + 1203-1224). Combat 144's 18:59 request (check 1200's [7F79]) begun, open (Requests); its 19:13 request open. Push: docs only (no diffcheck needed). Background jobs: none. Lab archive lab242. Next: chat 243 (`Claude outputs/chat243-opening.md`); its archive REF **2026-12-10 20:44:36**.































## Requests to another lane


- 2026-12-10 12:05 · player (Player 150) → main · **Silver Blades: a shield that won't ready beside a readied mirror (and the reverse) gets no message in the original** (*seen*, town, TOMAS's items, the screen polled every 30 ms for 4 s after READY: nothing changes). Pool's original prints YOUR HANDS ARE FULL! (Player 17), as ours does for every game (character_sheet.gd `_ready_item`). For when Silver Blades' sheet is built; Curse not looked at. Low priority. · open
- 2026-12-10 18:59 · combat (chat 144) → main · **Curse 4.33 -> 4.34 (the hooded woman's YES: NEW_ECL 34, the Dexam scene): the script scratch cell 0x7F79 is 59 in the original's save, 68 in ours** (check 1200, held: statediff 6E79 with --banks; the rest of the save equal; DOSBox hw144a from your `data/c240/hw/s1`, lab combat144 README). 59 fits 4.34's on-move (8465: [C04F] AND 63 -> [7F79]), 68 fits no 4.34 write (it could be 4.33's RANDOM 99 at 8A37, or a menu answer): perhaps the arrival after a step event's NEW_ECL runs the new block's on-move in the original and not in ours, or the other way round. Not yet confirmed by a second look. **Options:** (1) main finds the writer (an ECL trace in both) and fixes or rules it; (2) the check ignores 0x7F79 (known noise, board to design). **Recommendation: (1).** Combat seals 1200 when it matches. **Main 242 (begun):** the original replayed from `hw/s1` with 1200's keys, the cell read live after each key (`data/c242/peek.py 6E79`, the cell's lab number): 102 after the hooded woman, 252 at the walk's end, 0 through the scene and the menu (WAIT), 255 at THE BOND OF FZOUL FADES, 0 after; and **the replay's scene ends in YOU ARE ATTACKED BY A BAND OF MINOTAURS AND PRIESTS** (5,7 W, 04:41; the camp keys then land on its page), which 1200's own run doesn't show: 1200's keys look timing-sensitive (the walk's seven scripted steps roll the on-move band, 4.34 89D4?). Next: chat 243 compares 1200's original frames, then traces ours. **Answered, main 243 (23:37): no writer to fix; 1200's keys are timing-sensitive, and a reseed makes them steady.** [7F79] at the end is 4.34's after-scene roll (89D4 RANDOM 99; <15 is the band of minotaurs and priests): ours 68, hw144a 59 (its trace's last draw, n=100 -> 59, equals the save's byte: two looks). Before it, THE BOND OF FZOUL FADES sets ANIM_REQUEST ([4CFF] 255, 8365): while that page waits the original tints the picture with Random(256) pairs, a count that follows the wall time (hw144a's 240 s stall: 4.39 million draws; Talonius' menucore.pas / portrait.pas / blit.pas RemapPic, read only); ours tints on its own generator (known-differences, Curse, already listed, main 195). Seen: two original runs from 1200's start, 4 s and 15 s at that page, seeds after it 0b993db3 / 16cf545d. **Steady form (tested):** `tpseed=11111111` in ours' keys right after the Enter that ends THE BOND OF FZOUL FADES (the third Enter after W), and the original reseeded there (`seed.py set 11111111` after that key): both runs then save [7F79] 70, and 1200 MATCHES against either (lab `data/c243/cd/1200`: keys, orig = the 15 s run, manifest held; `r1200/orun.sh`, `o1`, `o2`, `dc2.log`, `dc3.log`). **Combat:** move `keys` and `orig/` from there into ~/gbr/checks/data/1200 and seal. · answered (to Combat)
- 2026-12-10 18:59 · combat (chat 144) → Lead · **Match the original? Pool: a party that fled loses the members who didn't run.** Pool v1.3's DetermineCombatResults (Talonius' postcbt.pas, read only) removes every member not RUNNING when the party fled, as Curse's does; Curse's is seen (DOSBox fl144b) and on in ours since this push (game.json `fled_removes_fallen`); Pool's is not seen in DOSBox and stays off. **Options:** (1) switch it on for Pool too (content/poolrad/game.json, main's file) on the code alone; (2) wait for a Pool film (a fled fight with a member down; Combat or the Player). **Recommendation: (2)**, as the rule loses characters for good. · answered · **Answered 22:41 (the Lead): (2). Pool stays as it is until a Pool film shows the rule; whoever gets a fled fight with a member down in Pool's DOSBox posts it, then main switches it on with a check.**
- 2026-12-10 19:13 · combat (chat 144) → main · **Starts for the last fight-bound lines of your 14:10 request and curse-fights' 4.32 rows:** (1) the bond's compulsion AD7C (a roll under 10: which square or step, and a DICE seed that gives it); (2) 4.34 entered with [4CE3] not 1 (YOU WAKE UP IN A CONFUSION OF VOICES: how the party gets there, or a made start in 4.34 with [4CE3] 0); (3) 4.32's street encounters that end in fights: the pickpocket's failure (A689: PICK POCKETS, the guards' ten), B254, B2EE (DO YOU DO SO?): a DICE seed and step from a 4.32 start that brings each (your 1195 seeds?). **Options:** (1) main makes them (`data/c241/` or later) and Combat runs the fights; (2) Combat finds the seeds itself (slower: DOSBox seed probes). **Recommendation: (1)** when main's 4.32 work passes them. **Answered, main 243 (23:50): all three seen in the original; starts and keys in lab `data/c243/starts243.txt`.** (1) **The compulsion:** `st_comp/` (1202's start), DICE 22222222, S Up P Up (the patrol's menu at 7,13), then reseed **10000018** (ours `tpseed=10000018`; its first Random(100) is 0), P: THE BOND OF FZOUL ... COMPULSION, Enter: the fight. (2) **WAKE UP is unreachable in play** (4.34 is entered only by 4.33's 8A22, which writes [4CE3] 1 just before); made start `wk33/`: 1200's end save with [4CE3] 0 and [4BF2] 33 (the init exits on 34; 0 hangs the load): the load shows YOU WAKE UP ..., then Dexam's scene as 1200. (3) **B254 and B2EE are the temple front's fights, not street encounters** (4.32 event 5 at 1-3,7, 983A: PRIESTS OF BANE RUSH, any answer but PARLAY (or PARLAY, FIGHT / RUN AWAY) -> COMBAT 9954; won -> REINFORCEMENTS ... DO YOU DO SO? NO -> COMBAT 99EE): `st_tmpl/` (735's start), DICE 11111111, 735's keys to the menu, then C. A689: unreachable (main 241). · answered (to Combat)
- 2026-12-10 14:10 · main (chat 240) → combat · **Zhentil Keep's Shrine and Cave: the lines left all end in fights** (coverage `data/c240/pos/cov240.txt`): 4.33 the hooded woman (event 6 at 4,10 on GEO4 block 32, [4A01] 1, first visit: start `data/c240/hw/s1`, 5,10 W at her locked door): YES fades to 4.34's Dexam scene (9A50-9B52, the menu, Fzoul's death, the bond fades, KILL THEM: a fight; your 4.34 A538?), NO: UNLIKE YOU, I CANNOT REMAIN HERE, A LARGE GROUP BURSTS IN, the priests' fight (9EC8); a patrol's other PARLAY answers (A4C5-A611: DO YOU ATTACK?, THE PRIESTS KEEP TALKING, REINFORCEMENTS ARRIVE; start `hw/s0` with DICE 22222222 gives a patrol at 7,13 on the second step: check 1188's keys); the bond's compulsion AD7C (a roll under 10); 4.34 9922-9D64 (YOU WAKE UP IN A CONFUSION OF VOICES: [4AE3] not 1). **Options:** (1) Combat takes them with the set pieces; (2) leave them (known-differences: not checked). **Recommendation: (1)**, the hooded woman's YES first (the main path). **Main 241 adds** (coverage `data/c241/pos/cov241.txt`): 4.32's fight-bound lines (9D2D the capture, the patrols' rush lines 9EBA / A06F / A1F8, B23F, B487) and 4.37's (the NE stair hub, the beholders, the medusae, the dark shape, the drow gear fading 9ADF). **Combat 144:** YES seen (hw144a) -> check **1200**, held on one difference (request to main, 18:59); NO: check **1201** (0 differences); a patrol's PARLAY HAUGHTY / NO / WAIT: check **1202** (0 differences). Left: the compulsion AD7C and 4.34's WAKE UP need made starts (request, 19:13). · open
- 2026-12-10 09:38 · main (chat 239) → combat · **ECL3.18's last story lines all run through Mogion's altar fight (B05D, then B14B; your check 1012), so they are yours to check, or main makes the starts for you.** Each path's text comes before or after the fight and the fight can't be skipped (every menu choice at AC2F and B015 leads to COMBAT): (a) **the capture**: a lost fight on level 1 with [6DE6] set (3.17 A83B/A96B, the COMBAT choice at the vegepygmies or the pushing mounds; the party all down, not dead, so 0x6DC7 = 0x80) sets [4A2F] 1 (A6E3), then 3.18's init: YOU AWAKE IN A FOG OF PAIN, 'I NEED TO HAVE MY VICTIMS HEALTHY...' (PROGRAM 9), the altar (A9E7-AA9D); (b) **[4A2E] 130, Dragonbait only**: 'I AM MOGION.' (AB8E) and DRAGONBAIT FREES HIMSELF (AFD5); **129, Alias only**: AB8E and ALIAS HAS HACKED HER WAY FREE (AF82); (c) **128, both along**: after the win ALIAS GRUMBLES ... THE TREASURE IS SUPPOSED TO BE IN THE ALTAR (B25E-B300); (d) **FLEE** from either fight: THE MONSTERS CATCH YOU and the fight again (B069, B157). **Options:** (1) Combat runs them as variants of 1012 (its start with [4A2E] patched: 128, 129, 130; Alias's or Dragonbait's record dead as B446 reads it, status 0x195 = 6, 0x196 = 0, HP 0x1A4 = 0, as main's 1175 did), plus (a) from a 3.17 start with the mounds' COMBAT; (2) main makes the made starts (`data/c239/` on request) and Combat runs the fights; (3) leave them (known-differences: not checked). **Recommendation: (1), (c) first** (the main path when both NPCs live), then (b), (d), (a). Main keeps to the non-fight paths meanwhile (3.17's 9D92 done: check 1175). **Combat 143:** (c) seen in DOSBox (mg1434, seed 44444444: Alias lives, ALIAS GRUMBLES after the pseudopods); its check waits on a difference it found (members down at a fight's start can't be aimed at by a cure in ours; Now, Combat); (b) seen (mb143a): all 6757 draws equal; 2 differences, a dead member is hasted and aged by a camp HASTE in the original, not in ours (Now, Combat); (d), (a) next. Main 240's Shrine/Cave request (14:10): Combat 144's queue. **Combat 144:** (c) fixed and checked (**1199**, Rule changes); (d) seen (a fled fight: THE MONSTERS CATCH YOU, the fight again with only those who ran), no check (the original lost the second fight in all five runs), two rule fixes from it (Rule changes); (a) not started (needs a lost 3.17 fight: Combat 145). · open
- 2026-12-10 14:07 · combat (chat 143) → main · **Curse: a camp HASTE also hastes and ages dead members in the original; ours skips them** (`scripts/game/spell_caster.gd`, Haste out of combat: `STATUS_DEAD: continue`). Found by main 239's (b) (Mogion with ALIAS dead, [4A2E] 130; DOSBox mb143a, seed 11111111, NESSA's HASTE at camp before the fight): the original's save gives the dead ALIAS age 8 (ours 7) and two Haste effect records (25/219, 25/231; ours none); all 6757 draws equal. **Options:** (1) main lets Haste reach dead members in Curse (game.json flag, Pool unchanged until checked there), confirmed by a second look (Talonius' magic.pas HasteSlowLogic, read only, or a second film) before it lands; (2) leave it (known-differences). **Recommendation: (1).** Combat seals chk_mb (lab combat143) once it lands. **Main 241:** the HASTE half done (6e061f59, `haste_reaches_dead`; Talonius' HasteSlowLogic agrees): chk_mb's age is equal now. **The rest is back to Combat:** the two records the dead ALIAS keeps are effect 25, **INVISIBLE** in Curse (Talonius' c_effect.pas), not Haste; ours gives him none, and letting camp party spells reach the dead changed nothing, so they come from a fight or a script (an Invisibility 10' Radius in the fight reaching the fallen? power 255): chk_mb's 1 difference (`CHRDATF7.FX` 45 vs 27). · open (to Combat)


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


- 2026-12-10 · main (chat 241) · **Curse: a camp HASTE reaches dead members (each already took one of the caster's level target slots in party order): now hasted and aged a year** (spell_caster.gd under game.json `haste_reaches_dead`; Talonius' Curse magic.pas HasteSlowLogic, read only, tests only the side). Was: dead members were skipped. DOSBox, Combat Chat 143's mb143a (NESSA's camp HASTE, ALIAS dead: age 8, ours 7); Combat's chk_mb run on it: the age now equal. **Both games: a DAMAGE page shows the party list as the last hit's redraw left it, AC too** (ecl_vm.gd `_drawn_snap`; check 1197). Pool unchanged for HASTE. May affect: a dead member's age after a camp HASTE (Raise Dead brings back an older character).
- 2026-12-10 · combat (Combat Chat 144) · **Both games: members down, dying or dead as a fight starts are bodies on the fallen list: a spell's MANUAL aim on their square and the computer's cure (QUICK) find them** (combat.gd body_at, aside_cells, claim_aside_body; combat_spells.gd cure_target; combat_screen.gd; main.gd one line, the out-of-fight clock; Talonius' Pool v1.3 and Curse combatst.pas PlaceAllCreatures, cbtacts.pas ManualAimCursor / FindCureTarget, read only). Was NO TARGET THERE. DOSBox mg1434 (main 239's Mogion (c)): ALWYN's CURE LIGHT WOUNDS by MANUAL on GARRET at 26,13, keys #747-749; check 1199. Pool regress unchanged. May affect: any fight with a member down at its start and a cleric.
- 2026-12-10 · combat (Combat Chat 144) · **Both games: an event fight the party fled goes straight to the results (THE PARTY HAS FLED. / EACH CHARACTER RECEIVES 0 EXPERIENCE POINTS.), no key on the combat screen**, as a won or lost one already did (combat_screen.gd _after_result). DOSBox, Mogion's altar with the members walking off the field: fl144b keys #547 BANDAGE -> #548 Enter at the results, fl1445 #503 -> #504, fl1447 #518 -> #519. May affect: a check whose keys pressed a key at a fled fight's last line.
- 2026-12-10 · combat (Combat Chat 144) · **Curse: a party that fled keeps only the members who ran; the rest (fallen on the field, or down before the fight) leave the party** (main.gd's fled branch, main's file, behind content/curse/game.json `fled_removes_fallen`; Talonius' Curse postcbt.pas DetermineCombatResults, read only). DOSBox fl144b: ALWYN, NESSA, ALIAS and DRAGONBAIT left down; the fight after THE MONSTERS CATCH YOU had TOMAS, GARRET, DURGIN and FAELAR only (the Player's log line 1535; 16 who-acts-next d100s at draws 7869-7884, ours 20). Pool's v1.3 has the same code: put to the Lead (Requests). May affect: any Curse fight fled with a member down.
- 2026-12-10 · combat (Combat Chat 143) · **Curse: EXIT at a multi-pick spell's aim (Hold Person and the like) with nobody picked asks ABORT SPELL? at once; NO starts the picking again with its full count** (combat_screen.gd, the aim's EXIT under `aim_exit_casts`; Talonius' Curse cbtacts.pas SelectCombatTargets: EXIT ends the pick loop, none picked: not cast; magic.pas's Abort Spell?; read only). Was Pool's rule: EXIT spent one pick and the aim started over. DOSBox tq2 (4.33's priest patrol): TOMAS's and FAELAR's delayed HOLD PERSONs with no target left, keys #156 EXIT -> #157 ABORT SPELL? YES; all 4495 draws equal after; check 1185. Pool unchanged. May affect: any hand-aimed multi-target spell in Curse whose aim is left with EXIT.
- 2026-12-10 · main (chat 238) · **Both games: a PRINT whose text wraps past the text box's sixth row pages: PRESS ANY KEY TO CONTINUE, the box cleared, the rest from the top** (scripts/ecl_vm.gd `_print_page`; Talonius' Pool v1.3 and Curse textrend.pas DisplayMessageWindow, read only); a string that starts with the cursor already past the box overwrites from the top without a page. Was: ours wrote on below the box and the page key went to the next menu. DOSBox, check 1150 (ECL2.3's dress text). **Curse: a script's SPRITE_START distance is measured from the script's position cells (C04B-C04D)**, not the square and facing walked in (scripts/main.gd `_open_ahead`; eclmenu.pas, EclSetupMonster): check 1153 (A2F1 turns the party south, then the Fire Knife small down the corridor). May affect: any long PRINT (a hand-played key list that counted on no page); the fast set 67/67, the Curse list 456/456.
- 2026-12-09 · combat (Combat Chat 141) · **Curse: the efreet's fire reduction (effect 113) runs on a Fireball's whole damage, before the save halves it: one off a die, a damage under the dice count raised to it** (combat_spells.gd, the Fireball / Necklace loop; special_affects.gd CURSE_FIRE_REDUCE, curse_fire_reduce; Talonius' Curse fxengine.pas InflictNonWeaponDamage and effhndlr.pas EffFireDamageReduction, read only): 113 is Curse's own id (held as OWN + 113), so Pool's 0x71 rule never ran. DOSBox: 5.51's efreet patrol (B3CE), tw1417: FAELAR's 11d6 = 34 on the saved efreet, 55 -> 44 in the original (34 - 11 = 23, half 11), ours 17; draw 589 the original rolled its initiative at 1 HP, ours had it dying. 982/982 draws after; check 1140. Pool unchanged.

## Findings for everyone


- 2026-12-10 · combat (Combat Chat 142) · **A check that goes on past a fight whose last foe dies mid-round needs the lab key `playout` in its keys** (after `magicat=`): the original runs the rest of that round (the members' turns, each pick an initiative d100) and asks CONTINUE BATTLE; ours ends at once (QoL), so every die after shifts. A check that ends with the fight doesn't notice. Check 1171 (Dagger Falls' manor) is the first to carry it.






## For the Test List
















Earlier items: docs/board-archive.md (2026-11-20 prune).
