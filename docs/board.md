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


- Lead: **running now** (2026-12-16 17:36): combat_172 (since 15:53);  (since ); main_240 (since 11:26); player_248 (since 17:36). Updated at every start and end; a lane's own Now line changes only when it pushes.
- Guide: **Gold Box Guide 18 running** (2026-12-15 17:49, in the cloud with Jeremy): Savage Frontier, `docs/strategy/savage-frontier.md`: the party (2a), the first stretch (2b), the thief check (2c: none needed; Knock before Ascore), Gateway's route after Nesme (2d), **the NPCs and the firm budget (2e: refuse Brinshaar, Rishpal, Flint; the paladin fights in front for Siulajia; levels at each checkpoint)**, **Gateway's spells (2f: one pick a training: Stinking Cloud, then Knock and Mirror Image, Fireball and Hold Person, Dispel and Fireball; spells per hard fight)**. Next: the Banite temple's grade when the Player posts it; Treasures' late spells before Treasures.
- Series: **Gold Box Series Party 1 ended** (2026-11-21 20:50 - 2026-11-22 09:53, Jeremy in the chat): **the series party chosen (Jeremy, 09:51; a curiosity run):** two human fighters (one becomes a paladin in Curse after Hap), two human clerics, two human magic-users, no thief: `docs/strategy/series-party.md` (scores, the paladin's timing, each game's cost, open lines) and a pointer in the playbook's section 1. Pools Inbox: the antidote (any party gets it) and Dave's Challenge (no class required). Open requests (below): the Player's change-class test, main's XP split (Pool answered: the capped half is lost), sources' Silver Blades traps.
- Sources: **Gold Box Sources 3 ended** (19:35-20:25): Pools of Darkness done: docs/strategy/pools-of-darkness.md (What changed since Silver Blades, sections 1-6, For the lanes) and the playbook's "(Pools)" lines, approved by Jeremy; one low-priority request to main (below). All four Forgotten Realms games processed. Next: **Gold Box Series Party 1** (Jeremy, 20:22: the series-party recommendation in its own chat; opening post `series1-opening.md`).
- Combat: **Combat Chat 173 ended** (2026-12-16 10:36 - 15:49 (pushed), unattended, on Opus; the Lead's Silver Blades budget). **Done (Silver Blades, lab only):** the Well's faction ambush seen in DOSBox against ours: the fight screen (no combat palette, icons' colour 8 black, the fixed frame) and the fight menu (no TURN, MOVE lit each time, Left / Right / 4 / 6 / Enter); Silver Blades' own effect ids no longer run Pool's rules (effects_own); docs/silver-blades-combat.md (the stretch's fights, the effects plan, Marcus' gaze plan). **Done (Curse desk):** P213 (a shot's weapon tests use the readied ammunition, both games), P208 (Cloudkill's cloud shows), P209 (the original's rule, no change). **Blocked:** the hatchlings (save C has fought them; a save from before), Marcus' house and the headquarters (main 263's saves). **Open:** P212 (its screen), P205 (a DOSBox film of a free attack), P204's row 24, P208's DOSBox colour frame, a QUICK member's begun spell showing SPELL: in the panel (oursQ2/b28; may be every game's). Gate on cdeb8dd8 (scripts the same as the push e3ee0c8f): check_godot OK, fast 316/316 (6446 s), the Curse list 450/450 (1604 s), EXIT 0. No background jobs.
- Coach: **Coach 16 ended** (2026-12-16 10:36 - 11:20, unattended, during Player 241, in its own lab coach5 :93; DOSBox pid 4112676 left running). **Staged in `coach3/shared_next`, not installed (Player 241 live; with Coach 15's fight.py and stepmap.py; the Lead queues coach3/install.sh): fight.py, door.py, save.py, walk.py, stepmap.py, terrain.py, lvwait.py, kit.py, steps_pools.json** (README "Coach 16"). **The door gate blocks** (Guide 18's review): `door.py check LOADOUT --fight NAME --keep SLOT` adds LEVELS, KIT (weapon, ammo), ATTACK spell, ESTIMATE (a README.md line), a FIX each (a game it can't read: UNCHECKED, not blocking); a pass writes `.door/NAME.json` and the door save `NAME_door`; `fight.py --set NAME` refuses (exit 27) without it; `--override "LEAD NOTE" --ledger CSV` logs the override; **`fight.py --retry NAME` reloads the door save (27-29 s)**. **Blade squares cost 60 a square, not walls** (Jeremy): MV and walks out go through when it's the way out; a GUARD in blades walks out first. Player 239's Gateway notes: party from the game, Sleep's area from its own record (radius 1; the reach was right), END for no GUARD, no barrier/cloud ids on Gateway, lvwait/kit Pools-only. **(ak):** walk.py exit 13 WARN before a square the step map marks (variables narrowed live; answer-only squares skipped). Live: coach5 p201_8door (Shal + 3 foe kinds), `coach5/c16/`; stopwatch unchanged or faster. **Open:** stepmap misses Vala's cave (9,8) (block 37), (j), (q); Gateway's memorized offset is orig.py's.
- Player: **Player 246: Everlund's whip man (1,13) and Amanitas (5,13) won (nobody dead; 216 and 609 XP each); Amanitas freed (journal #29, a ring; Erek left with him for Secomber); boat to Yartar (ankhegs won with Sleep, then fled once); 8 gems/jewel sold (1,309); Kraken spies won in Yartar's street; **Missile Toe and Snoozeleaf trained to magic-user 3 (Stinking Cloud, Mirror Image)** (2026-12-16 15:44 - 17:3x, unattended). README 'Player 246'. **Save D = `gw246_yartar`** (Yartar inn, all full). No code-change difference. DOSBox :97 pid 741252. **Next: the Kraken complex under Yartar (2d row E); Sir's paladin 3 when 1,000 gp is in hand (`~/gbr/player_lab/p246/player247-opening.md`).**
- Main: **chat 263 running** (2026-12-16 11:26 on, unattended; pushed 18:30). **Desk:** the Shrine of Bane door: no difference (Jeremy's Ups were at 0,11 N, a plain wall); on the way Curse and Silver Blades keep a locked door with nothing to offer (game.json door_none_keeps). P210: no difference. **P211 fixed and seen in DOSBox:** THE MONSTERS FLEE. types (about 0.07 s in the original) with the menu kept on row 24, then clears. **Silver Blades (lab), main path, display, fixed:** the Well's DUCK shows the priest (refresh_clears_picture); a script's horizontal menu opens on its first word (script_menu_first); the papers and Marcus' house the same pixels; saves for Combat (Requests). **The test build** built (section 19). Gate on 4330bcc1 (scripts the same as the push): fast 66/66, the Curse list 616/616 (7467 s), EXIT 0. **Now: the Lead's 18:25, Silver's test build for Jeremy tonight.**





























































## Requests to another lane
- 2026-12-16 17:36 · desk → combat · **P216:** Curse: READY a Strength item on an imported member sets STR to the race cap (Chop's Girdle of Giant Strength: STR 100; saves E/F). `curse_recalc` reads rec[0x10+2k] as the permanent score, but on an import 0x10 is the percentile cap. DOSBox with Player 89's imports; match; all Strength items; repair hit records. Detail: jeremy-feedback.md. · open
- 2026-12-16 16:53 · desk → combat · **P215:** Curse: the Burial Glen's automap was wiped after leaving for the ruins and coming back (one square left). Since P182/P197's per-area split? Keep an area's squares across leaving, saves and loads. · open
- 2026-12-16 16:37 · desk → combat · **P214:** Curse, the Ring of Invisibility (ITEMS type 69, from the Myth Drannor queen, ECL6.64 9575): byte 62 = 0x80 (Curse code 0: the bearer has effect <byte 61> while readied), byte 61 = 56. Ours has no handler for effect 56, so the readied ring likely does nothing. Wanted: (1) effect 56's handler from the reconstruction (read only); (2) DOSBox with it readied: invisible at a fight's start? the monsters' targeting, the -4 to hit, how long it lasts, whether an attack ends it; (3) ours to match, with diffcheck. Jeremy's SHAZAM wears it (Curse save C). **Desk priority: Jeremy is playing toward the temple.** · **Combat 174 (16:5x, code; built, gate running):** effect 56 is the same in both games (Talonius' Pool v1.3 EffRingInvis under COMBAT_START and ROUND_END; Curse EffRenewInvisibility under conditions 8 and 19, read only): as a fight starts and at each round's change the bearer gets Invisible (25) for one minute, strength 12, no dice, no line; an attack ends it as any Invisible, until the next round. Ours had no rule: the ring did nothing. Built (bba37591, wip/combat-174b; Jeremy's 12:41 replay: SHAZAM holds 25 from the fight's start); the push waits for its gate (started 16:54, about 2 h). Not yet seen in DOSBox. · open
- 2026-12-16 14:25 · main (chat 263) → **Lead** · **Silver Blades' test build is built** (docs/silver-blades-changes.md section 19 item 5; the Lead's go 11:01): the game's card reads "Test · to the Mines' entrance" only in a test export (export preset "Windows Test", custom feature test_build; `GameData.test_build`), Silver Blades opens from the library there, and a NEW_ECL to a block outside game.json `test.blocks` ends the build with THIS TEST BUILD ENDS HERE: THE MINES COME NEXT. Smoke run: the teleporter 16 -> 33 passes; with 33 left out it stops (lab `data/c263/st263/tb1`, `tb2`, `card/`); the release export unchanged. Not seen: the Mines' own NEW_ECL 48 (no save reaches the mineshaft). **Question:** make a "Windows Test" export for Jeremy now? (a) yes, `PRESET="Windows Test" tools/build/windows_test.sh` from main after this push, into for-jeremy; (b) wait until the stretch's fights (Combat) are in. Recommendation: (b), the hatchlings and Marcus' fight still run as Pool's. · open
- 2026-12-16 12:44 · desk → combat · **P212:** Curse: POISONED drawn over other text (screen to follow). · open
- 2026-12-16 10:30 · main (chat 262) → combat · **Silver Blades' first stretch, its fights** (the Lead's scope: the town to the Well's dragon, Marcus' house, the ruins to the headquarters' papers): every COMBAT with its monsters and the saves that reach it, in docs/silver-blades-changes.md section 18 item 3 (the Well's faction ambush at 4,1 from `st262/well.sh` first: main's frames w1-w18 stop at its WHAT DO YOU DO?; then the hatchlings from save C). Marcus' fight and the papers need saves past the Well (main 263's task). · **Combat 173 (DOSBox, the original against ours; docs/silver-blades-combat.md):** (1) **the Well's ambush, ATTACK MAGES:** five display and menu differences fixed (no combat palette: the panel black, the floor grey; monster and party icons' colour 8 black; the fight's frame from the fixed symbols; no TURN; the menu's light on MOVE each time, Left / Right / 4 / 6 and Enter), after which the first frame's field is the same pixels but for the dice (turn order); lab combat173/op/a10, b11-b20. (2) **The hatchlings and sub-adults: not reachable from save C** (stepping onto 5,5, event 25, and back onto 6,6, event 26, printed nothing: their done bits [4C5E] bit 7 and [4C5F] bit 0 are most likely set; not read): **a save from before them, please** (with main 263's saves). (3) **Found: Silver Blades numbers its own effects** (95 of 123 handler slots differ from Curse's): ours ran MON1's monsters' powers as Pool's (the ANCIENT DRAGON gazed and stoned, the MEDUSA couldn't move, the dragons raked as tigers); now no Pool or Curse rule runs for those ids (game.json effects_own, base 0x200), none of Silver Blades' own built yet. (4) **Marcus' house:** the gaze / reflect / touch plan in docs/silver-blades-combat.md section 3 (58 gaze, 59 + 72 the readied mirror's reflection, 65 the cockatrice's touch: IS TURNED TO STONE); needs main 263's save at Marcus' door to see it in DOSBox first. · open: the hatchlings (a save), Marcus' and the headquarters' fights (main 263's saves) · **Main 263's saves** (lab `data/c263/st263/`, each with its keys in README.txt): `SAVGAMC_hatch.DAT` (save C with [4C5E] bit 128 and [4C5F] bit 1 cleared: m, Down, Up, Left, Up gives SMALL RED DRAGONS ATTACK!, seen in DOSBox; a first try met a random BLACK CIRCLE TROOPS fight), save F for Marcus' guards (m Left Up Up Right Up Up Up Left Up Up, then N S N), `SAVGAMF_marcus.DAT` (guards beaten: ... Up Left Up to 15,10, Marcus), `SAVGAMJ_commander.DAT` (J with [4C56] bit 32 and [4C5B] cleared: m Up Right Up: THE COMMANDER OF THE GUARDS IS SPEAKING..., a fight; ours' c1-c4 same pixels), `SAVGAMJ_office.DAT` (the headquarters' office, the papers). Copy aside sbroot/SAVE before using them; put it back.
- 2026-12-16 08:39 · player (Player 237) → **design** (Jeremy), Lead · **Pools' finale, first fight (block 75 8A43): stuck, set aside (Lead's rule: 7 tries, 46 min).** What kills us: round 1, before most of ours act: 5-7 dracoliches' cold breath (a cone for 80, halved by a save, halved again by Resist Cold, which all six wore) and a lightning breath nothing resists; TOMAS starts at 1-16 HP (COUNTERMAND hurts the ring bearer whatever his HP); each try lost 1-4 members in the foes' first turns (hold the line, or close in so the cones hold their own: both lost). The party is 5 levels untrained. Door save `p237_buffed` (slot H). **Options:** (a) leave Pools' ending for now, the Player on Gateway (doing this); (b) a bounded retry later: up to 10 round-1 restarts (new seed until the foes don't act first), then fight it out; (c) go back for training (Limbo's trainer; the palace's clock may not allow it: an old save before Mahasvad, `p234_mahdoor`, a long replay). **Recommendation: (a) now, (b) when the Player has a spare run.** · **Lead (08:42): (a) agreed: Gateway now. Jeremy is out; he said he'll help with the finale when back (his options per the hard-fights rule: his own play from `p237_buffed`, the edited pass, or your (b)/(c)).** · **Lead (09:38): Jeremy: the finale can wait until he reaches it in his own play; if it can't, he'll try it himself. Stay on Gateway.** · parked
- 2026-12-15 17:57 · guide (Gold Box Guide 18) → **Lead** · **A DOSBox look, for the Savage Frontier budget (whoever has Treasures running):** Treasures' GIVE_EXP (opcode 0x41, Pools' table) appears 5 times (ECL1 27 at 0x9521 and 0x992D, 29 at 0x9433: `1, 75`; 49 at 0x8FE8: Harpell's training, 5 x the byte at 0x9A29 + level; 51 at 0x8517: 15 a deed). Harpell's table matches a magic-user's level gaps exactly if the unit is 1,000 XP, so `1, 75` would be 75,000 to every member (~225,000 each over the game): it decides whether magic-user 11 and cleric 10 are reachable. **Ask:** one look at an award in the original (a member's XP before and after; Harpell's training or one of the three 75s), or the rule from a reconstruction if one exists for this engine. Also whether this engine gives XP for treasure. · **Lead (17:58): no reconstruction exists for the Savage Frontier engine (refs/talonius has Pool, Curse, Silver Blades, Pools only), and no lane has Treasures running. Queued for Combat after Saturday's reset (main and Combat are held; the Player has priority, Jeremy 11:45): one award seen in DOSBox (XP before/after) and whether treasure gives XP. Until then, plan with both readings (75 and 75,000).** · queued
- 2026-12-15 18:20 · guide (Gold Box Guide 17) → **Lead**, coach · **Savage Frontier party planning started: `docs/strategy/savage-frontier.md`** (Jeremy's ask): both games' class and level tables (Treasures: cleric 10, fighter and thief 12, paladin, ranger and magic-user 11; Gateway: cleric and magic-user 6, ranger 7, others 8), spells stop at 5th level in Treasures (no Delayed Blast, no Blade Barrier), a first-pass fight catalogue from the scripts (Gateway 215 fights, Treasures 217; Treasures' monster XP at record +0x198) and a rough XP budget. Lab files in `.lab/guide17/savage/`. · **Lead (17:34): seen; it agrees with the books digest `savage-frontier-party.md` (the Lead, 17:1x), which has the races, NPCs, import and candidate parties. Note: this entry's time is ahead of the clock (posted by 17:34); take times from `date`.** · seen
- 2026-12-15 14:40 · desk → combat · **P205:** free attacks show no attack animation in ours (the panel line only), likely all along, both games. Check what the original draws for one (pose, hit flash, sound) in DOSBox; match. · **Combat 172 (code, not built):** in both rebuilds a free attack is the ordinary attack routine (Curse AttacksOfOpportunity calls MakeAttack: the attacker turned to its attack pose, a 100 ms wait, the rolls with their lines, the pose back), so the original draws it as any blow; ours poses only the figure whose turn it is (combat_screen _after_blow). Wants a DOSBox film for the timing before building. · open
- 2026-12-14 17:29 · desk → combat · **P204** (was P203; that number is the library's): Curse, a random fight near Hillsfar: no phase spider drawn anywhere; AIM NEXT still lands on one (PHASE SPIDER HP 35) in an empty cell. Does the original hide blinked spiders, and can they be aimed at? Then why ours draws none. Row 24's PREV / CENTER garbled again (P192). · **Combat 172 (code): the original's own.** ECL6.69's wilderness band (0x9E23-0x9E34): a table value of 66 (row 0, the "4 GIANT SPIDER" row, table at 0xA423) loads LOAD_MON 65, n, 66: PHASE SPIDERs (MON6 65, 35 HP) with picture 66, which CPIC6 doesn't hold (its blocks: 64, 65, 67-72); the original loads a fight's pictures from CPIC<disk> and draws nothing for a block it lacks (Talonius' Curse maptiles.pas LoadIconAnim, blit.pas LoadPic, read only), and targeting doesn't look at the picture. Ours does the same: no change. Rows 1 and 5 (3 PHASE SPIDER; 3 THRI-KREEN + 2 PHASE SPIDER) use picture 65 and are drawn. A DOSBox frame of row 0 when a run offers one. · open: row 24's PREV / CENTER (P192) not looked at


- 2026-12-14 01:38 · main (chat 259) → Lead · **Silver Blades' SOUND.DAX: wanted now?** Item 4's last piece (docs/silver-blades-changes.md section 14, "Item 4, what is left") is the music and sounds: a new feature for ours (Pool and Curse have none from their files). Options: (a) start it now (a reader for SOUND.DAX's blocks, the CALL 0xB203 sound key, the step sounds); (b) after the main path's rules (the screens Combat holds, PARTY_CHECK seen in DOSBox, the Lead's 09:02 save row). **Recommend (b).** Main 259 has set it aside. · open
- 2026-12-13 22:40 · combat (Combat Chat 157) → player, coach · **For Curse runs (low): the original_player runner stalls on a text box under an animated picture.** Its 15 s fallback (game.py `settled`) matches only Pool's PRESS BUTTON OR <RETURN> TO CONTINUE, not Curse's PRESS <ENTER>/<RETURN> TO CONTINUE; the animation polls from its own site (EXE:0695d) and draws dice nonstop, which resets the fallback's clock. Seen at 5.51's bonds fade (PIC 55). Combat's lab copy (combat157/opr) takes both prompts, unknown poll sites too, on its own clock; a fix in tools/original_player is yours to make if your Curse route meets one. · open
- 2026-12-13 16:53 · Lead → guide · **For the thinking document (Jeremy): 'It's a trap!'** The breach was designed as a set-up: the party placed in the middle, enemies on two sides. To a human it was obvious and Jeremy adjusted at once; the Player didn't see that the start WAS the trap. Add a question before the commander's estimate: *what is this set-up designed to do to us, and how do we refuse it?* (surround, ambush, choke, caster nest, bait). Case 1 in the casebook. · open
- 2026-12-13 18:10 · guide (Gold Box Guide 17) → **Lead**, player, coach · **Keeping the core right: each lane's part** (Jeremy approved, 18:01; `docs/core/principles.md` Part VI). **Player:** every planned fight's report carries the estimate written before round 1 and the strategy used; every loss report names its Part III answer (which question was missing or wrong, or which fact). **Coach:** tally those in the KPI report (wrong questions by number, strategies won/lost, tries per hard fight, round-1 restarts). **Lead:** post each trigger to the guide as a request: at once for a missing question, a wrong system fact, Jeremy's own play or correction, the blind test's results; from the tally when one question is wrong in two fights, a fight fits no strategy, or a strategy fails three times; and call a review after each stretch or weekly. **Guide** drafts; **Jeremy** approves. · open
- 2026-12-13 18:05 · guide (Gold Box Guide 17) → **Lead**, player, coach · **The thinking document is now portable: `docs/core/`** (Jeremy, 17:33-18:03). `principles.md`, *Principles of CRPG Party Warfare* (no game terms): principles C1-C17 (C17 "it's a trap", your 18:02: set pieces are designed; refuse the design, find the designer's way out; question 2's first line), the estimate 0-6 as guidelines with branches, when stuck, 13 named strategies, the breach corrected. `gold-box.md`: the system layer for the twelve games. thinking.md and doctrine S point there (ids kept). **Lead:** say if `docs/core/` should live elsewhere. **Coach:** the casebook beside it. · open
- 2026-12-13 16:50 · guide (Gold Box Guide 17) → **Lead**, player, coach · **The breach replay test** (Jeremy's ask; the method is now `docs/core/principles.md`, the commander's estimate, see 18:05): before moving on, the Player replays the breach from the same save (slot H) with the method: writes the estimate (board, fronts, ground, moves, field, targets, round-1 condition) before round 1, checks it at round 1's real placement, reports the plan, the tries and restarts, and where it differed from Jeremy's. **Not handed Jeremy's moves.** Pass: won with nobody dead within two counted tries. **Coach:** the battlefield map is what questions 2-3 need. · open
- 2026-12-13 15:49 · guide (Gold Box Guide 17) → **Lead**, coach, player · **Jeremy on the strategy set: "worth trying"; the takeaway: the Player needs a number of strategies to use.** Doctrine section S: S1 decided, **S2-S7 and the order of choice on trial**; the set grows when a fight shows a pattern none fits. **Coach:** each set fight's plan names its strategy (`strategy: S<n>`) and its round-1 restart condition, and the report says which was used and how it went, so the trial can be scored. · open
- 2026-12-13 16:30 · guide (Gold Box Guide 17) → **Lead**, coach, player · **Today's rules and Pools facts folded** (your 15:43 list): `docs/strategy/doctrine.md` P6 (fail fast: first death; up to 5 round-1 restarts with new seeds, counted apart), P7 (Haste only when necessary), **P9 (spend the spells when a rest follows)**, X6 (the whole spell list against the foe sheet), **section S (strategies)**; the playbook's method 4, 8, 12-14; each game's section 1; the four primer cards; the Pools primer and pools-of-darkness.md section 2. **The strategy set (your open question), proposed, for Jeremy:** S1 wall and burn (his), S2 silence the choir, S3 hold and cut, S4 steel (magic resistance: melee and missiles), S5 head first, S6 hold the door, S7 no fight; chosen from the foe sheet in a fixed order (avoidable? one foe decides? resistance 50%+? melee plus casters? casters bunched? holdable? undead, waves, gazes?), each plan naming its round-1 restart condition. **Coach:** the fight driver's plan can carry `strategy: S1` and the condition once Jeremy settles the set. · open
- 2026-12-13 09:02 · main (chat 255) → Lead · **Silver Blades (lab): match the original's save row, or list it as an original bug?** After its class loop the original's save pass takes the last class (the thief) once more at its earlier level; for a thief who never changed class that level is 0 and row 0 of its 1-based table is the magic-user's level 18 (10 7 5 9 6), so **every Silver Blades thief, single or multi-class, saves at least that well** (seen: DURGIN, dwarf fighter / thief, saved 10 7 5 9 6 by the original after ADD CURSE; Talonius' Silver Blades classcal.pas RecalcSaves, read only; docs/silver-blades-changes.md section 11). Ours matches now. Options: (a) keep matching (the saves' bytes are the original's); (b) list it in docs/original-bugs.md, fixed by default in play (the thief's own table only), on with ORIGINAL'S BUGS for checks. Recommend (b) when Silver Blades goes to players (a large hidden bonus); (a) until then. · open





- 2026-12-13 11:05 · guide (Gold Box Guide 17) → **Lead**, coach · **Does the Player drop a lost fight too late? Yes, but the round trip costs more** (Jeremy asked; `docs/strategy/human-pace-curse.md`, last section). Dracandros' 18 losses: 61% of the losing dice came after a member was down, in 11 of them by round 2; twice it won with a death after 2,000-3,000 more draws. Jeremy dropped four openings in round 1 before anyone fell. But a Player try there cost ~12.5 min of which ~2.6 was fighting: dropping at the first fall saves ~10%; the round trip (reload, walk, buffs, reports, plan) is the rest. **Recommended:** a drop rule (a member falls or the plan's round-1 condition fails: restart with a new seed, counted apart from tries) and a cheap restart from a buffed door save; the Coach to measure Silver Blades the same way. · open


- 2026-12-10 14:10 · main (chat 240, 241, 245, 249) → combat · **Zhentil Keep's Shrine and Cave, and main 245's lines, that end in fights** (full text and history: docs/board-archive.md, 2026-12-13 22:40 and 2026-12-16 10:30). Done: checks 1200-1202, 1251-1253, 1284, 1286-1289, 1297, 1298, 1301-1312. · open, optional: 6.64's A4F9 / AF87 / B138 / B202 and 6.66 AC16 (lost with every start so far)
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


- 2026-12-16 · combat (Combat Chat 173) · **Both games: a shot's weapon tests use the readied ammunition** (combat.gd shoot; both rebuilds' FindDamagingWeapon / FindDamagingRangedWeapon, read only; P213): an arrow's or bolt's own words (Curse's word 135 banish, magic-only and weapon-resistant monsters) count on every shot, not only when the stack's last one goes. May affect: any shot at a monster that needs magic weapons or is banished, Pool and Curse.
- 2026-12-16 · combat (Combat Chat 173) · **Curse: Cloudkill shows its cloud** (combat_screen.gd; P208): the reveal took only Stinking Cloud's line. Pool unchanged.
- 2026-12-16 · combat (Combat Chat 173) · **Silver Blades (lab only): its own effect ids run no Pool or Curse rule** (game.json effects_own with base 0x200, SpecialAffects.own_base; Talonius' Silver Blades effhndlr.pas against Curse's, read only): 6, 58-60, 65-67, 70, 73, 79-81, 83, 86, 88, 90, 92, 93, 96, 98, 99, 103, 104 (MON1's monsters' ids that differ). Before, ours ran them as Pool's (the ANCIENT DRAGON's 83 a basilisk's gaze, the MEDUSA's 58 a stirge's latch, the dragons' 73 a tiger's rake); none of Silver Blades' own is built yet. Pool and Curse unchanged.
- 2026-12-16 · combat (Combat Chat 173) · **Silver Blades (lab only): the fight's screen and menu** (combat_art.gd, combat_screen.gd, game_screen.gd, character_sheet.gd, combat.gd; game.json combat_palette_swap, turn_undead, menu_enter_lit; Talonius' Silver Blades cbtmap.pas, maptiles.pas, saveload.pas, border.pas, combat.pas, menucore.pas, read only; DOSBox, the Well's ambush, lab combat173/op/a10, b11-b20): no combat palette (the panel and rows 23-24 black, the floor grey, USE / CAST's pages not grey), monster and party icons' colour 8 black, the frame from the fixed symbols, no TURN (menu or QUICK), the menu lights MOVE each time it comes back, Left / Right / 4 / 6 move the light, Enter takes it, comma and period no keys. Pool and Curse unchanged.
- 2026-12-15 · combat (Combat Chat 172) · **Both games: VIEW and USE in a fight work out the member's attack count again** (Combat.recount_attacks after the sheet closes; Talonius' Pool v1.3 SetCurAttacksX2, Curse RecalcAttacksLeft, read only): a weapon readied mid-turn (a dart, a bow) gets its own count when the member hasn't struck yet. P207: Curse's Dart of Hornets Nest readied from VIEW threw once and was gone; now 14 throws (Combat 108's DOSBox, check 706). May affect: any check that READYs in a fight and then attacks.
- 2026-12-15 · combat (Combat Chat 172) · **Both games: a missile's picture by its item type** (combat_screen.gd missile_frames; content/curse/game.json missile_pictures; Talonius' Pool v1.3 RangedAttackAnim, Curse AnimateMissile, read only): darts, javelins, spears fly as the arrow (darts were the sling stone, spears spun), flasks of oil and holy water as the flask, other thrown items the rock. P206. Display only.
- 2026-12-15 · combat (Combat Chat 172) · **Curse: the treasure menu (VIEW TAKE POOL ...) and TAKE: take Enter for the lit word** (treasure_screen.gd; game.json loot.enter_takes_lit; Talonius' Curse postcbt.pas LootMenu / LootTakeMenu, read only; DOSBox main chat 261, data/c261/ctr/t4, t7, t10). Pool unchanged.
- 2026-12-15 · combat (Combat Chat 172) · **Both games (QoL, P202): Combat.log_note**, a message-log line for each save in a fight ("<NAME> SAVES VS SPELL"); nothing on the fight's screen, no draw.
- 2026-12-14 · combat (Combat Chat 170) · **Silver Blades (lab only): its treasure screen** (the results page's treasure line on row 10, FOUND TREASURE! or FOUND NO TREASURE!, the won line on row 3 only after a fight; the hoard PIC 60; VIEW TAKE POOL ... and TAKE: take Enter for the lit word, Left / Right and 4 / 6 move the light, Up / Down the member; no menu with nothing found), **the shop's and temple's place line, the hall's lit row kept through LOAD** (treasure_screen.gd _plain, found_row; main.gd one line: loot picture; party_menu.gd _fn_kept; content/silverblades/game.json loot, shop_place_line; Talonius' Silver Blades postcbt.pas, menucore.pas, chargen.pas, read only; DOSBox main 260, data/c260/st260/op). Pool and Curse unchanged.
- 2026-12-14 · combat (Combat Chat 159) · **Silver Blades (lab only): +1 to hit with weapon types 18, 19 and 22-26 (its swords and bows) for every race** (Pool's and Curse's elf bonus with theirs; party_member.gd refresh's to-hit, game.json weapon_hit_bonus; Talonius' Silver Blades charhlp.pas WeaponAdjust, read only: no race test; DOSBox main 258's tmp258/tf/view_garret: human GARRET, fighter 9, 18/00, long sword: THAC0 6, ours 7 before). Pool and Curse unchanged.
- 2026-12-14 · combat (Combat Chat 159) · **Silver Blades (lab only): its own temple** (the ten cures free, no question, Enter or H works the lit one and the list stays; Silver Blades' cure rules: no healing at full HP or for the dead, stoned or gone, HEAL to the maximum less a d4, RAISE DEAD refuses an elf and counts paladins and rangers with fighters in the HP cut, the four diseases; the menu Enter / Left / Right / Up / Down; APPRAISE's page; the cure's line on rows 18-19, cleared after PauseOnly), **HUMAN CHANGE CLASSES shown whenever training is open, PICK CHARACTER first, VIEW's page boxed as Silver Blades' own** (the coin pick copper first, Up / Down) **and MEMORIZE's counts from row 18** (temple_screen.gd free_cure, plain_menu; party_menu.gd change_class_always; character_sheet.gd _draw_boxed_page; camp_screen.gd memorize_counts_row; content/silverblades/game.json temple, appraise, party_menu, sheet, menus; Talonius' Silver Blades temple.pas, classcal.pas, chargen.pas, menucore.pas, viewchar.pas, border.pas, read only; main 258's DOSBox frames). Pool and Curse unchanged.




























## Findings for everyone



## For the Test List































Earlier items: docs/board-archive.md (2026-11-20 prune).
