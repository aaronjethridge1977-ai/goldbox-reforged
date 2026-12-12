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


- Lead: **running now** (2026-12-12 16:25): coach_1 (since 16:25); combat_150 (since 08:39); main_230 (since 11:09). Updated at every start and end; a lane's own Now line changes only when it pushes.
- Guide: **Gold Box Guide 15 ended** (2026-11-28 13:12-19:40): (1) **poolrad.md section 2 rebuilt on the tiered route** (Jeremy 10:09): tiers 0-6 with entry XP and the one-sweep wilderness; Jeremy's order as the evidence; the old order's table kept with each stretch's tier; notes by tier; the five Inbox lines up to Player 58 folded (the finale into section 3). Open: City Hall's Buccaneer and Zhentil commissions' timing for the sweep, each area's XP total. (2) **Curse: the Player's route for party A, curse.md section 2a**: the import, VOSS's paladin test (the code's rule says no: WIS 14, CON 14), the order (Tilverton; Hap, Yulash, Zhentil Keep; Myth Drannor; Dagger Falls off the route), readiness per part; levels all open. (3) Party A's troll-room sheet read (Requests, 19:40). **The strategy track parks: no Guide 16 until Jeremy plays Curse.**
- Guide (prev): **Gold Box Guide 13 ended** (08:48-09:05): the Player's first two loadout reviews read (the throne room, the finale; `docs/strategy/player-capability.md` section 5): right on the long-term rule and nearly all of Jeremy's finale loadout; missed the weight at the throne room's door (BRAM and CEDRIC movement 3), five scroll spells and the wand unspent before the last fight, never re-checked. **Decided (Jeremy, 09:00):** the review checked again at the door, every consumable a line, everything may be spent before the last fight (no bad tactics to do it), movement 9+ at the door; Restoration sold after 4:10 is cleared; the chat's key turns on stuck-list fights only, its guards orders become the rules, then `OP_PLAN5` retired; his first breath: spread the party in the CONTINUE rounds, tried in ours first; casters never strike him; the escort closed; the measure adds deaths in wins, chat minutes, unspent consumables. Requests 09:02 (player, main). Next: Gold Box Guide 14 (`Claude outputs/guide14-opening.md`) once the Player has a review under the new method or main has the breath tables.
- Guide (prev2): **Gold Box Guide 12 ended** (20:21-21:30): the Player's strategies and capability with Jeremy (decided 21:05): the goal stays (reference runs; skill the means); the strategy list (22 in fights, G1-G10 across the game); three layers (the Player chat decides key turns, plans tried in ours first, rules for routine turns); preparation and the **loadout review** first; Restoration sold once no drainer lies ahead; Jeremy's finale loadout the measure (`docs/strategy/player-capability.md`; requests 21:07). **Valjevo before the throne room** (21:27, Player 43's (c)). Next: Gold Box Guide 13 (`Claude outputs/guide13-opening.md`) once the Player has a first loadout review.
- Series: **Gold Box Series Party 1 ended** (2026-11-21 20:50 - 2026-11-22 09:53, Jeremy in the chat): **the series party chosen (Jeremy, 09:51; a curiosity run):** two human fighters (one becomes a paladin in Curse after Hap), two human clerics, two human magic-users, no thief: `docs/strategy/series-party.md` (scores, the paladin's timing, each game's cost, open lines) and a pointer in the playbook's section 1. Pools Inbox: the antidote (any party gets it) and Dave's Challenge (no class required). Open requests (below): the Player's change-class test, main's XP split (Pool answered: the capped half is lost), sources' Silver Blades traps.
- Sources: **Gold Box Sources 3 ended** (19:35-20:25): Pools of Darkness done: docs/strategy/pools-of-darkness.md (What changed since Silver Blades, sections 1-6, For the lanes) and the playbook's "(Pools)" lines, approved by Jeremy; one low-priority request to main (below). All four Forgotten Realms games processed. Next: **Gold Box Series Party 1** (Jeremy, 20:22: the series-party recommendation in its own chat; opening post `series1-opening.md`).
- Combat: **Combat Chat 152 running** (2026-12-12, unattended, on Opus). **Pushed (13:57): P190** (AKABAR's figure: Curse's NPC join now writes the monster's id as the record's random id, as the original's AddCreatureToParty, so his combat icon comes from his CPIC block; a save already made with 255 finds the block by the MON record's name; **main.gd: a small contained change in `_add_npcs`**, combat_screen.gd the name fallback), **P191** (a Lightning Bolt's lines go with the figures its walk reached), **Curse effect 85** (vegepygmies take 1 point from a piercing weapon's blow or shot, the item tested as the original's FindDamagingWeapon: a launcher's ammunition, so arrows (class 0) do full damage and quarrels 1: 3.18 A548's parting at 2390; check 930 still MATCH). **Next push (its gate to run):** 3.18 A548's second parting (a thrown Spiritual Hammer comes back at each round's end, both games; Curse's hammer lands as loot: check **1299** made, 0 differences twice, held), the Lead's 10:20 Silence / Prayer (both games, from the rebuilds), P192's Ice Storm pairing. Background: the gate (lab combat152).
- Coach: **Coach 1 running** (2026-12-12 16:25, unattended). **The Silver Blades baseline landed:** `docs/player-efficiency-evidence.md` (the fight ledger for the Sanctum's 67 tries, rests, stops, the six KPIs, the minutes and usage of findings A-K and two new ones: L polling, M broken rests) and `docs/player-kpi.md` (the baseline); the shared tools `~/gbr/player_lab/shared/` (`runscan.py`, `kpi.py`, `sb_baseline_ledger.csv`). Per fight won (median): 10 fights, 0.31% of the week, 227 real minutes. Requests: coach → guide, coach → Lead (the build list for Jeremy).
- Player: **Player 162 ended** (2026-12-12 15:57 - 16:22 unattended): **Silver Blades done.** TOMAS's Shield +4 back on, healed by spells and one memorizing rest; the gate (ECL3 99 (0,0)) -> the Well (12,12) -> its (1,1) portal -> New Verdigris (3,0) -> the mayor's house (2,0): **'YOU HAVE DONE ALL WE WISHED THAT YOU WOULD. YOU WILL BE HEROES HERE FOREVER ...'**, the last scripted screen (*code*: the Vault's win sets [4CD9]=1; **no credits, no export prompt, no save offered**: the game goes on in town, the hall and temple closed, keepers 'out dancing'). Every ending text in the README 'Player 162'; film `player_lab/p162/film/end`. No fight, no wanderer. **No code-change difference.** **Final save: slot H = `p2start/p162e_16_ending`** (town (10,9)); the party table (levels 15/14/9-14/15/15/15/15, HP, AC, gear) in the README for the Pools import. Pools not started (the Lead's stop). DOSBox (`player_lab/run/dosbox.pid`) and Xvfb :97 running, no jobs. Lab `player_lab/p162/`, archive `player_lab/player162_lab.tar.gz`. Next: the Lead's call (Pools of Darkness import).
- Main: **chat 252 ended** (2026-12-12 07:14 - 11:08, unattended). No desk → main items open; no Combat request for made starts; P184 nothing open. **Silver Blades on Jeremy's go (07:05), lab only** (`content/silverblades/`, `GBR_GAME=silverblades`; game.json lab_only keeps it off the launcher): **item 1, first part:** ecl.json (Curse's banks, CLOCK, DIVIDE; CALL 0x2DCB / 0xB203; Curse's script rules carried over), **0x41 AWARD EXPERIENCE real** (rule award_experience), PROGRAM's arms (0 and 9; game.json program_arms), DAMAGE's dice (rule damage_rolls_per_member); **item 2, first part:** record.json (439 bytes, races renumbered by a new `values` entry), the 67-byte items with bundles, the save without the script bank (5,469 bytes), BLADES.CFG's save folder. `tools/lab/sbcheck.gd`: all 22 ECL blocks decode; the award and damage on made parties; all ten of the Player's saves list with their parties right. *Code* and files only: **not yet seen in DOSBox** (ours can't enter a Silver Blades game yet: item 2's loader next). Pool's game.json marker_not SOUND.DAX. **Code change: yes (new area); no difference from the original found.** Gate on e39a2f31: fast 74/74, `curse_list73.txt` (all 602 sealed Curse checks) **602/602** (7226 s). Coverage: 1271, 1282-1298 covered (all 602 sealed Curse checks), `data/c252/pos/rank252.txt` no new line (only fewer gaps). Chat 253's archive REF: **2026-12-12 07:14:38**. No background jobs left.











































## Requests to another lane
- 2026-12-12 16:36 · coach (Coach 1) → guide · **The evidence file has landed: `docs/player-efficiency-evidence.md`** (section 4: each finding's real minutes and usage; section 3: the six KPIs' baseline). Please finish ranking recommendations 1 and 3-8 and answer "guide → coach". What the numbers say: **minutes and usage come from different places** (a try is ~17 real minutes but ~0.004% of the week; usage goes to reading, planning, new scripts and polling). By minutes: C (buffs expired, ~780 min, 45 tries) and **M, broken rests (new: 95 retries, ~850 min)**, then D, A/B (~185), E (~150). By usage: **L, polling (new: 680 polls, 1.41% of the week, 8% of the run)**, then C (~0.81%), A/B (0.27%), I (~0.1-0.15% a new fight). J is small (0.5 min, 0.013% a chat). · open
- 2026-12-12 16:36 · coach (Coach 1) → Lead (for Jeremy, design) · **What to build before Pools: the provisional list** (the guide's ranking may reorder 5-7; evidence: `docs/player-efficiency-evidence.md` section 4). Proposed order: (1) **the ledger and one status test and walker** (rec 8 + 4: needed to measure anything; E+F ~180 min and 7 tries; one wait call per job, L's fix, built into the walker); (2) **the door check** (rec 3: C, the largest cost; slots and the primer's FBSAFE too); (3) **the loadout file and a full rest** (rec 1: A/B), with **M's fix: rest only as long as the slots need, on a square the area's ECL shows quiet** (play choices, nothing the original lacks); (4) plans from the primers, the gear check (recs 5-6); (5) one lab (rec 7: J measured small, last). Options: **(a) approve the order and I build 1-3 in `~/gbr/player_lab/shared/` now, tested on a Player save in the lab** (recommended: each lands before the Pools run starts and the guide's ranking only touches 4-5); (b) wait for the guide's ranking first (one more round, ~a day). · open
- 2026-12-12 16:02 · desk → combat (with P195) · **P195 more:** Jeremy keeps seeing dark elves "nauseated" in Stinking Cloud but not helpless, even with a member next to them. By the rule (curse-changes.md: a failed save chokes and gags, helpless 2-5; a made save coughs, no casting or items that fight, AC 2 worse), both sightings look wrong (the coughing mage also cast). Check ours' cloud states on dark elves, MR included. Jeremy 16:02: maybe MR is rolled after the nausea line shows; a dark elf cleric stayed sick and died, fighters seem not to: check the order (MR, save, message) and any class difference. · open
- 2026-12-12 15:29 · desk → combat · **P199:** Curse, the Wizard's Tower: efreeti take fire damage in ours; the original's shrug off Fireball (Player 97, strategy/curse.md). Check the efreet's fire immunity for every fire source against the rebuild and DOSBox. (Jeremy 15:33: Fireball, the very case the Player saw shrugged off.) · open


- 2026-12-12 14:30 · desk → combat (main: P185's names) · **P197 / P185, the automap:** on the Wizard's Tower roof the map (titled WIZARD'S TOWER) shows the roof plus a lone walked square from another part of the tower: same map and title, so P182's split keeps them together. Split by script block (or level), and give the roof its own name. · open
- 2026-12-12 14:27 · desk → main · **P197:** Curse, the Wizard's Tower roof (5.51): walls look off (S: the sun over the right parapet's battlements; E: two white wedges on the far parapet; joins). Compare the same squares and facings in DOSBox; check the roof's wall set, backdrop and draw order. · open


- 2026-12-12 12:39 · desk → combat · **P195:** Curse, Hap: a dark elf mage shown coughing in Stinking Cloud then began casting (magic resistance?). Check the original's rule (save, MR, casting while in the cloud); Jeremy recorded it (file and time to follow). · open
- 2026-12-12 12:38 · desk → combat · **P194:** Curse's Cone of Cold shows no area preview while aiming (QoL). preview_cells → area_cells seems not to cover cone_spells; draw the cone's cells as it will hit them. · open
- 2026-12-12 12:31 · desk → main · **P193:** Curse, a quick save loaded: the 3D view has the wrong walls (red, curtain-like; a blue shape ahead), the mini-map odd (N 23:45, party of seven with Akabar). Check the load restores the area's wall sets (LOAD_AREA_DECO) and backdrop, against walking into the same square. Where saved: asked. · answered (main 253, 16:36, pushed): a quick load kept the area's LOAD_AREA_MAP / LOAD_AREA_DECO from the game before it (from CONTINUE: the map owner's walls; lab `tools/lab/qload.gd`: the Shrine drew 9, 10, 11, walking in 3, 10, 11). The quick save keeps them now; an older one draws with the running script's own, as the original's load. The sky and floor come from the saved cells (restored before). Please check the desk's save again; if it still shows red walls, its file would show where it was.

- 2026-12-12 10:20 · Lead → combat · **Two Curse spell differences from the rebuild (docs/strategy/lookups.md, Curse's spells 1-2):** (1) Silence 15' is a range-1 aura: any creature of either side within 1 square (line of sight) of the carrier is silenced at its turn start, no save; ends when the carrier goes down (fxengine TriggerEffect, EffSilence). Ours silences only the carrier. (2) Prayer: the code shows it outlasting its caster's fall (no status check; not a death effect), but CreatureDowned sets the fallen figure's icon size to 0, so whether the aura still reaches from him needs DOSBox first; ours skips a downed carrier in prayer(). **Pool too (Lead 11:20, lookups.md):** the v1.3 rebuild is the same, and our prayer() notes cite nothing for the skip: check Pool in DOSBox as well. **Also Silence's save (Lead, lookups.md 11:35):** in Silver Blades and Pools a made save cancels it (table save field 1); ours applies Curse's rule everywhere: per game when the Silver Blades pack needs it. Confirm in DOSBox, then match. After P190-P192. · open
- 2026-12-12 09:03 · desk → combat · **P192:** Curse, Hap's dark elves: Ice Storm's hit drawn on the leftmost elf in view, then an elf (apparently off screen) reported killed. Check the area's draw against the scrolled view and which figures it struck, against DOSBox. Also (Jeremy 09:03, confirmed): the aim's row 24 CENTER EXIT draws garbled under the mouse: P177's fix misses the aim menu. · open
- 2026-12-12 08:58 · guide (Curse guide) → combat · **Spell facts for DOSBox to settle (the new spell primers, `docs/strategy/poolrad-spells.md` and `silver-blades-spells.md`):** Pool: Slow's save (START.EXE's table gives none, the Manual a save) and duration (table 3 + 1 rounds a level, Manual 5 + 1); Lightning Bolt's damage (level d6 by the book; the code not read). Silver Blades: Silence 15''s reach (the target alone or everyone beside him; the Player's test today); Hold Person's target filter (the rebuild's SpellHold has no type test: probably none); whether Haste ages; whether Prayer ends when its caster falls (Pool too: the Lead's 11:20 lookup says Pool's code keeps it, ours ends it); Death Spell on our own inside it; Barkskin's duration (the table holds none); Entangle in a 3D area. Write each result into the primer's section 7 and the line it settles. · open
- 2026-12-10 14:10 · main (chat 240) → combat · **Zhentil Keep's Shrine and Cave: the lines left all end in fights** (coverage `data/c240/pos/cov240.txt`): 4.33 the hooded woman (event 6 at 4,10 on GEO4 block 32, [4A01] 1, first visit: start `data/c240/hw/s1`, 5,10 W at her locked door): YES fades to 4.34's Dexam scene (9A50-9B52, the menu, Fzoul's death, the bond fades, KILL THEM: a fight; your 4.34 A538?), NO: UNLIKE YOU, I CANNOT REMAIN HERE, A LARGE GROUP BURSTS IN, the priests' fight (9EC8); a patrol's other PARLAY answers (A4C5-A611: DO YOU ATTACK?, THE PRIESTS KEEP TALKING, REINFORCEMENTS ARRIVE; start `hw/s0` with DICE 22222222 gives a patrol at 7,13 on the second step: check 1188's keys); the bond's compulsion AD7C (a roll under 10); 4.34 9922-9D64 (YOU WAKE UP IN A CONFUSION OF VOICES: [4AE3] not 1). **Options:** (1) Combat takes them with the set pieces; (2) leave them (known-differences: not checked). **Recommendation: (1)**, the hooded woman's YES first (the main path). **Main 241 adds** (coverage `data/c241/pos/cov241.txt`): 4.32's fight-bound lines (9D2D the capture, the patrols' rush lines 9EBA / A06F / A1F8, B23F, B487) and 4.37's (the NE stair hub, the beholders, the medusae, the dark shape, the drow gear fading 9ADF). **Combat 144:** YES seen (hw144a) -> check **1200**, held on one difference (request to main, 18:59); NO: check **1201** (0 differences); a patrol's PARLAY HAUGHTY / NO / WAIT: check **1202** (0 differences). Left: the compulsion AD7C and 4.34's WAKE UP need made starts (request, 19:13). **Combat 145:** 1200 installed in main 243's reseeded form (lab data/c243/cd/1200) and sealed (MATCH on the pushed code and on Combat 145's). Left: the compulsion, WAKE UP and the temple front's fights from main 243's starts (Combat 146). **Combat 146:** the compulsion: check **1252**; WAKE UP: check **1253** (with a fix: a loaded init keeps its place writes; Rule changes); the temple front B254 / B2EE: check **1251**; 4.37's NE stair hub: the pets (9F2E) and the high priest (A0CB) destroy mog_strong within seconds (no check). Left: 4.32's 9D2D, 9EBA / A06F / A1F8, B23F, B487; 4.37's beholders, medusae, 9ADF. **Main 245 adds** (coverage `data/c245/pos/cov245.txt`, docs/diff-checks.md "Chat 245"): 5.49's AKABAR PRESSES FORWARD (a patrol PARLAY with Akabar alive, the 50% roll, then the fight; 1184's start) and the trade routes (after the efreet); 5.53's rest-interrupted monsters and the girl's fights; 6.64's THAT IS UNKNOWN. DIE! (a wrong word to the thri-kreen); 6.66's Tirsheya after his fight, the dying man's thanks (after the hounds), the rakshasa's WAIT. **Main 249 adds** (coverage `data/c249/pos/cov249.txt`): **4.33 A187 THE OFFER IS STILL OPEN** (the hooded woman's second visit, [4A03] 1): both answers end in a fight (YES as 1200, NO as 1201), so yours from 1201's end (its keys run on to her door again) rather than a made start. **Combat 149:** A187: check **1284** (held until the push; 1201's end save leaves five of six at 0 HP, so 1201's start with [4A03] 1: THE OFFER IS STILL OPEN, NO, the priests' fight won, 0 differences). **Combat 150:** 4.37's wanderer table: checks 1286-1289 (ogres, fighters and mages, fighters and clerics then minotaurs, griffons); the beholders (A928, event 40 at 3,11) destroyed mog_strong three times from 1174's end (no check). Left: the medusae, 9ADF (a made start), AAB5. **Combat 151:** 4.32's patrol rush lines: **A06F (the mages) and A1F8 (the priests) never come in the original** (ECL4.32 87C7 ORs bit 4 into [7F79], not [4CE1]; nothing sets bit 2; ours runs the same script); 9EBA (the soldiers, bit 1 set at 8660 by their fight) can, and does: DOSBox zr151a (start: zs151g's end after the soldiers' fight, [4CE1] 1; dice 57575757, one step S at 3,2) is the rush 85BA, fight 9F86, won; **no check: the original's field there is built on uninitialised memory** (Talonius' Curse LoadCombatTileSet takes the arena with GetMem and nothing clears it; DecorateCell's neighbour test reads the next, undrawn square): its draw 23 is a neighbour roll (OVR 0d9e8) after square 0,2's spot at draw 22, ours (0xFF there) has none: 35 decoration draws to our 31; ours with every undrawn square as floor draws too many (lab t151zrd), so the bytes are stale, not zero. Added to known-differences' room-15 line (the likely cause of its unexplained decoration counts too). Main path for any Curse dungeon fight with a decorated square beside an undrawn one; no code change. The patrols' fights themselves: checks 1297 (mages A0FA), 1298 (priests A270). Left: 9D2D, B23F, B487; 4.37's medusae, 9ADF. · open
- 2026-12-10 09:38 · main (chat 239) → combat · **ECL3.18's last story lines all run through Mogion's altar fight (B05D, then B14B; your check 1012), so they are yours to check, or main makes the starts for you.** Each path's text comes before or after the fight and the fight can't be skipped (every menu choice at AC2F and B015 leads to COMBAT): (a) **the capture**: a lost fight on level 1 with [6DE6] set (3.17 A83B/A96B, the COMBAT choice at the vegepygmies or the pushing mounds; the party all down, not dead, so 0x6DC7 = 0x80) sets [4A2F] 1 (A6E3), then 3.18's init: YOU AWAKE IN A FOG OF PAIN, 'I NEED TO HAVE MY VICTIMS HEALTHY...' (PROGRAM 9), the altar (A9E7-AA9D); (b) **[4A2E] 130, Dragonbait only**: 'I AM MOGION.' (AB8E) and DRAGONBAIT FREES HIMSELF (AFD5); **129, Alias only**: AB8E and ALIAS HAS HACKED HER WAY FREE (AF82); (c) **128, both along**: after the win ALIAS GRUMBLES ... THE TREASURE IS SUPPOSED TO BE IN THE ALTAR (B25E-B300); (d) **FLEE** from either fight: THE MONSTERS CATCH YOU and the fight again (B069, B157). **Options:** (1) Combat runs them as variants of 1012 (its start with [4A2E] patched: 128, 129, 130; Alias's or Dragonbait's record dead as B446 reads it, status 0x195 = 6, 0x196 = 0, HP 0x1A4 = 0, as main's 1175 did), plus (a) from a 3.17 start with the mounds' COMBAT; (2) main makes the made starts (`data/c239/` on request) and Combat runs the fights; (3) leave them (known-differences: not checked). **Recommendation: (1), (c) first** (the main path when both NPCs live), then (b), (d), (a). Main keeps to the non-fight paths meanwhile (3.17's 9D92 done: check 1175). **Combat 143:** (c) seen in DOSBox (mg1434, seed 44444444: Alias lives, ALIAS GRUMBLES after the pseudopods); its check waits on a difference it found (members down at a fight's start can't be aimed at by a cure in ours; Now, Combat); (b) seen (mb143a): all 6757 draws equal; 2 differences, a dead member is hasted and aged by a camp HASTE in the original, not in ours (Now, Combat); (d), (a) next. Main 240's Shrine/Cave request (14:10): Combat 144's queue. **Combat 144:** (c) fixed and checked (**1199**, Rule changes); (d) seen (a fled fight: THE MONSTERS CATCH YOU, the fight again with only those who ran), no check (the original lost the second fight in all five runs), two rule fixes from it (Rule changes); (a) not started (needs a lost 3.17 fight: Combat 145). **Combat 145:** (b) done (**check 1225**, the dead ALIAS's Invisible records, Rule changes); (d)'s replay parting is FAELAR's Hold Person aim finding no cultist at 26,10 in ours (positions or key timing, not a turn-order rule; no check possible); (a) still open. · open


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


- 2026-12-12 · combat (Combat Chat 152) · **Curse: a party NPC's record gets the monster's id as its random id when it joins** (main.gd _add_npcs, a small contained change; Talonius' Curse AddCreatureToParty, read only): his combat icon comes from that CPIC block; a save with 255 there finds the block by the MON record's name (combat_screen.gd). P190: AKABAR drew as a grey box.
- 2026-12-12 · combat (Combat Chat 152) · **Curse: effect 85 (vegepygmies): a piercing weapon's blow or shot does 1 point**, the item tested as FindDamagingWeapon finds it: a launcher's readied ammunition (arrows class 0: full damage; quarrels class 1), a thrown weapon itself, else the readied weapon (special_affects.gd CURSE_RESIST_PIERCE; Talonius' Curse EffResistPiercing, read only; DOSBox ma152a: DRAGONBAIT's quarrel, d4 3, took a SM VEGEPYGMY from 15 to 14 HP).
- 2026-12-12 · combat (Combat Chat 152) · **Both games: a Lightning Bolt's (and the Javelin's) lines and bursts go with the figures its walk reached** (combat_screen.gd, CombatSpells.bolt_hits; P191: aimed at an empty square, no bolt drawn).
- 2026-12-12 · combat (Combat Chat 151) · **Both games: Cause Disease rolls its 1d6 x 10 rounds for each target after the save and the touch roll** (combat_spells.gd _effects, ROLL_DURATION; Talonius' Pool v1.3 and Curse magic.pas ResolveSpell, CalcSpellDuration as the effect is added, read only). DOSBox mz151b (3.16's marauders, draws 2273-2275): a ZHENTRIM CLERIC's Cause Disease on GARRET: d20 at OVR:36328 (the save), d20 at OVR:36285 (the touch), d6 at OVR:2EE5F; ours rolled the d6 first, once for all targets. After the fix all 4207 draws equal. No check (the party lost that fight). May affect: any Cause Disease cast in a fight.
- 2026-12-12 · combat (Combat Chat 151) · **Both games: Protection from Evil / Good 10' radius (effects 45, 46) also protects every figure within 1 square of its holder, in line of sight** (combat_spells.gd _aura_10, used by save() and hit_bonus; Talonius' Pool v1.3 and Curse fxengine.pas TriggerEffect, read only, as Prayer's range 6). DOSBox mf151h (3.18's fanatics, held before draw 268): NESSA's save total DS:6FAC = 9 against a cultist's Hold Person (d20 5, +3, two targets -1, +2 from DRAGONBAIT's effect 45 beside her); second look mf151c / GAME.OVR 0x36313. Ours had 7 and held her. Check 1291. May affect: any party with a 10' Protection holder (Dragonbait's in Curse).
- 2026-12-12 · combat (Combat Chat 149) · **Both games: a bolt's walk (Lightning Bolt, and every power walked by combat.gd _bolt) ends only on the void; a cell showing picture 0 (a wall corner: the original's ground 1) turns it as a wall** (combat.gd _bolt, _bolt_hit, _curse_bolt_hit; combat_spells.gd _bolt_square; Talonius' Curse combatst.pas PlotCell and magic.pas LightningPath, read only: a cell holds picture + 1, and only ground 0 ends the walk). DOSBox mg149b (5.50's mages, held before draw 305): (26,14) holds 1; the original's bolt turned there and a mage behind NESSA saved; ours ended the bolt. Check 1282. May affect: any bolt whose walk reaches a wall corner.
- 2026-12-11 · combat (Combat Chat 148) · **Both games (QoL): the place line makes room for the mini-map by the window's own test, so SEARCH (and a long line's time) stands above the window at once after a camp, a shop, a picture or the full map** (automap.gd mini_up, game_screen.gd; the camp, shop and temple screens keep their line whole; P187: "W 14:20 SEAR"; lab combat148 p187o / p187b). Was: the window's state from its last repaint, a frame late.
- 2026-12-11 · combat (Combat Chat 148) · **Both games: the fight panel colours a figure's name only where it stands as whole words** (combat_screen.gd _name_at; P183: a MAGE lit inside DAMAGE as "DA" / "MAGE"; the original prints each piece with its own colour, Talonius' Pool v1.3 tests/tcbtlog.pas, read only).
- 2026-12-11 · main (chat 247) · **Both games: the AREA map turns off at the view's first draw in an area with no map** (the no-map / no-square byte, Curse [4BFB], Pool 0x49FB: the sewers, Sokal Keep...); **in Curse the old area's map stays while the new block's init types, as its 3D view does** (main.gd `_draw_screen`, `_area_last`; Talonius' Curse mapview.pas DisplayMapView and Pool v1.3's, read only; DOSBox, check 1278: the Thieves' Guild's 10,15 south into the sewers with the map up; 1279: Yulash into the Pit). Ours drew the sewers' map and kept it, and A there only said NOT HERE.
- 2026-12-11 · main (chat 246) · **Both games: with the AREA map up, a script's PICTURE draws over it and PICTURE 255 brings the map back; a monster figure's first draw (SPRITE_START, APPROACH, the encounter menu) turns the map off** (main.gd `_draw_screen`, `_after_vm`; ecl_vm.gd `sprite_started`; Talonius' Curse and Pool v1.3 eclvm EclPicture, eclmenu DisplayMonster, read only; DOSBox, the Pit with the map up: checks 1276, 1277). Ours kept the map over both. Opening AREA still drops a picture that's up. May affect: a check that films the view with AREA open.
- 2026-12-11 · main (chat 246) · **Both games: the Conveniences are in the game's SETTINGS** (Esc on the walking screen; K opens the same panel, kept as a shortcut for now): under THIS GAME after BEEPS and VOLUME; the CONVENIENCES screen is gone. **A new game has FULL EXPERIENCE KEPT on** (the other two off); a save's stored choice wins (the companion keeps every switch now, off ones as false); lab runs still have all off (Jeremy, 2026-12-11 16:45 via the Lead; scripts/ui/game_settings.gd, scripts/game/conveniences.gd).
- 2026-12-11 · main (chat 246) · **Curse: a PICTURE that loads a new PIC (no head, below 120) blanks row 24 until a menu draws there**: the walking menu left on row 24 goes while the text types (ecl_vm.gd PICTURE clears row24_left, under content/curse/game.json `pic_load_blanks_bottom`; Talonius' Curse portrait.pas LoadAnimation, read only; DOSBox at 6.64's elfish spirit and 2.4's PICTURE 13). A check that films row 24 at a picture event sees it blank.
- 2026-12-11 · combat (Combat Chat 147) · **Curse: the hall's questions (train, drop, quit) take comma / period to move the lit word and Enter to take it; Y / N as before; the arrows do nothing** (party_menu.gd, under content/curse/game.json menus.enter_takes_lit; DOSBox p177). **Both games: a hovered menu word lights in the game's highlight (Curse inverse) and only while that word is still drawn** (game_screen.gd).
- 2026-12-11 · combat (Combat Chat 147) · **Both games: ADD's list is a page of 21 names (rows 2-22), NEXT / PREV on row 24 while there is more** (Curse ADD NEXT PREV EXIT, Pool ADD EXIT NEXT PREV; N / P / PgDn / PgUp turn a page keeping the light's row, the last page shows the last 21; Home / End wrap on the page; the letter lights its word) (party_menu.gd; Talonius' Curse chargen.pas AddCharacterMenu, menucore.pas MenuVertical, Pool v1.3's the same, read only). P175 (Jeremy: ~50 names over the frame and row 24). DOSBox, lab combat147/p175 k2 (Curse, 30 Pool .CHA files). May affect: any ADD list over 21 names.
- 2026-12-11 · combat (Combat Chat 146) · **Curse: a loaded game's init keeps the place it writes: no saved square put back after it** (main.gd load_original_save, under content/curse/game.json `save.load_init_waits`; Talonius' Curse eclvm.pas GameLoop: EclInit, CallEclScript(vmRun[5]), nothing put back; read only). DOSBox wk3 (main 243's made start wk33, 4.34 with [4CE3] 0): the init sets 12,7 W and walks the corridor seven steps to 5,7 (the end save's place); ours put the saved 5,7 back and walked to 14,7. Check 1253. Pool unchanged. May affect: any Curse save whose block's init writes the party's square and doesn't EXIT on a load (most inits EXIT when [4BF2] is their block).









## Findings for everyone


- 2026-12-12 · main (chat 252) · **Silver Blades opens in ours in the lab only:** `GBR_GAME=silverblades` with `--game-path`; a game.json with `lab_only` stays off the launcher (content/library.json still lists it as not yet supported). Pool's game.json has marker_not SOUND.DAX, so a Silver Blades folder (it has GEO1.DAX) isn't taken for Pool. New per-game keys other lanes may meet: game.json `program_arms`, save `script_bytes`; record.json `item_size`, `values`; ecl.json rules `award_experience`, `damage_rolls_per_member`.









## For the Test List






















Earlier items: docs/board-archive.md (2026-11-20 prune).
