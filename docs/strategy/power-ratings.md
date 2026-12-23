# Power Ratings: Pool, Gateway's HELP BIRD, the Dark Queen (Strategist 10, 2026-12-23)

Jeremy, 17:26: the baseline as Power Ratings, "a flag in the sand; we will tweak it". This replaces the detail of
`darkqueen-baseline.md` and `baseline-test-gateway.md` with one number a fight. Those files keep the levels and gear
behind the rows.

## The rating

**PR = sqrt(Offense x Durability)** for each side (the Rematch lane's `dqrace.py pr`, `docs/strategy/darkqueen-pr.md`).
Offense is the expected damage a round against AC 0. Spells count over a 5-round fight, and Sleep, Hold and Stinking
Cloud count as the HP of the foes they take out. Durability is HP plus healing, divided by the chance a THAC0 10 blow
hits. **Ratio = (PR party / PR fight)^2**: 1 is a coin flip, 2 comfortable, 4+ a slam dunk.

Each row adds three things:
- **After round 1:** the ratio once both openings have landed. Our side's opening is each caster's best single cast
  on the start clusters. Theirs is breath, blasts, save-or-die and rays. A figure over 20 means round 1 all but ends the
  fight ("2 Fireballs end this in round 1").
- **The competent party:** levels by the books, gear by its typical plus, and the spell levels those levels reach. It
  is not our party. No items are named.
- **The battlefield:** one plain line.

**Built with:** the lab scripts `~/gbr/strat_lab/s10/` (`prbook.py`, `prtable.py`, `prdqk.py`, `prreport.py`) on git's
`dqrace.py`. Pool's foes come from its MON*CHA records (gear.py's reader; offsets as `party_member.gd`). Gateway's come
from the Rematch sheets (`rm1/sheets/race/hb_*.json`), Dark Queen's from `dqmon.py` at the ECL's counts (Rematch 14).
The Pool and Gateway rules added over dqrace's Dark Queen defaults (lab patches only; put to the Rematch lane):
- **Sleep:** no save, 10 HD of foes with 4 HD or less. Jeremy saw about 6 orcs a cast at Sokal.
- **Stinking Cloud:** four cells.
- **The undead:** immune to Sleep, Hold and charm.
- **Level drain:** a hit costs 15 HP a level drained (gear.py's DRAIN_COST).
- **TURN:** once a cleric in round 1, by the DMG's table, *book*. It counts in Dark Queen too.
- **The opening:** a Hold or Turn takes its expected share, not at least one whole foe.
- **Frontage:** how many foes can reach us. It is an option, used only where the battlefield sets it.

## The bar: does it agree with what happened?

| Fight | Party | PR fight | PR party | Ratio | After round 1 | What happened |
|---|---|---|---|---|---|---|
| Sokal army, in the open | L2 (+0) | 98 | 47 | **0.2** | 0.4 | lost 8 of 10 |
| Sokal army, in the open | L3 (+0) | 98 | 93 | **0.9** | 2.0 | 2 deathless wins in 8; 5 of 5 lost in the open (Player 34) |
| Sokal army, a line against the wall (6 reach us) | L3 (+0) | 30 | 93 | **9.5** | 15 | won at the first try, nobody dead (Player 35, the line plan) |
| Sokal army, a line | F4/C4/MU3 (+1) | 30 | 120 | **16.0** | 25 | won in 2 tries, 0 deaths (Player 60); Jeremy won deathless from a line |
| Graveyard trip 7 | F6/C6/MU5, weapons +0 | 105 | 120 | **1.3** | 40 | 17 losses, until the magic weapons were readied |
| Graveyard trip 7 | F6/C6/MU5, +1 | 105 | 135 | **1.6** | 50 | then won |
| Graveyard, the two spectres | the comparison party (3-6, +1) | 60 | 98 | **2.6** | 3.7 | 0 of 18 |
| Throne room, wave 1 | the comparison party (F3-5, multis 3, +1) | 120 | 141 | **1.4** | 6.6 | lost 5 of 5 |
| Throne room, wave 1 | Jeremy, F6-7/C6/MU6 (+2) | 120 | 175 | **2.1** | 6.6 | won at the first try, all three waves |
| The finale's 12 guards | the comparison party (4-6, +1) | 224 | 276 | **1.5** | 2.9 | won 1 of 5 |
| The finale's 12 guards | Jeremy, F7 F7 C6 C6 MU6 MU6 (+2) | 224 | 309 | **1.9** | 4.4 | won at the first try |
| Tyranthraxus | the comparison party (4-6, +1) | 89 | 126 | **2.0** | 0.2 | 0 of 7 |
| Tyranthraxus | Jeremy (+2) | 86 | 145 | **2.8** | 1.3 | won at the first try |
| HELP BIRD | our door as fought, melee plans (Rematch) | 88 | - | **1.5** | - | lost 9 times |
| HELP BIRD | our door fixed, with the plan | 88 | 191 | **4.8** | 20+ | **Jeremy won at the first try, nobody lost** |
| Luminari's set fights (Rematch's bar, `racebar.sh`, re-run today) | Players 500-517's door saves | | | won 4.2-5.8; lost 0.6-3.0 | | 11 of 11 |

**What the bar says:**
1. **Inside every fight the winner rates above the loser** (all 7 Pool and Gateway pairs; Luminari's 11 by Rematch).
   The order is right.
2. **The line is not the same in every game.** Jeremy won Pool's set fights at **1.9-2.8**. Dark Queen's Players won
   at 4.2+ and lost at 3.0 or under. There are three reasons. Pool's fights are crowds of weak foes whose blows miss
   good armour. Sleep and Hold take a foe out at once, and the 5-round spread undercounts that. And the Dark Queen line
   comes from the bot Players' tools, while Pool's wins are Jeremy's. **Read Pool at 2, Gateway and Dark Queen at 4**,
   until more human results say otherwise.
3. **The battlefield moves Pool's army fight more than levels do.** In the open, every level lost. From a line with
   the wall behind, level 3 won.
4. **Exceptions (the PR is not the test):**
   - **Drainers under the reload rule.** A single spectre hit drains two levels, and a drain is a reload: the two
     spectres rate 2.6 and were lost 18 times. Against drainers, ask whether they die before they land one hit.
   - **A foe the weapons can't hurt.** Trip 7 at +0 rates 1.3 against 1.6 because spells and TURN still count. The
     race (`dqrace.py` without `pr`) says CAN'T HURT, and that is the call.
   - **Archers.** The army's bowmen shoot past the frontage for about 4 rounds; the line rows don't count them.

## Pool and Gateway: the set fights and a competent party

| Place | Set fight | PR fight | Competent party (books) | PR party | Ratio | After round 1 | The opening | The battlefield |
|---|---|---|---|---|---|---|---|---|
| Pool: Sokal Keep (tier 3) | the army: 31 orcs, 4 leaders, 15 hobgoblins | 98 | F5 F5 C5 C5 MU4 MU4, +1 | 133 | **1.8** in the open; **19.5** in a line | 4.1 / 31 | 2 Sleeps, 2 Holds: theirs 98 -> 66 | A big hall with the army to the south. Come in by a southern door: a line of four, the wall behind, the casters right behind it. Stand still while they come (6 reach you); the archers stop after about 4 rounds |
| Pool: Valhingen Graveyard (tier 4) | trip 7: 4 wights, 16 zombies | 105 | F6 F6 C6 C6 MU5 MU5, +1 | 135 | **1.6** | 50 | 2 TURNs and 2 Fireballs: theirs 105 -> 19 | Crypt rooms, the undead on you at once. The clerics TURN first; every fighter holds a magic weapon (the wights take nothing else) |
| Pool: Valhingen Graveyard | the two spectres (optional) | 60 | the same | 101 | **2.8** | 35 | 2 Fireballs (TURN needs a 19): theirs 60 -> 17 | They reach you in round 1, and a hit drains two levels. Kill them before they land one, or leave them |
| Pool: the kobold caves (tier 5) | the throne room, wave 1: 4 trolls, 35 kobolds, 11 leaders | 120 | F7 F7 C6 C6 MU6 MU6, +2 | 183 | **2.3** | 7.2 | Fireball on the kobolds, Stinking Cloud on the trolls: theirs 120 -> 68 | Three waves with no camp between: spend for three. The trolls come first and touch the line; the kobolds bunch behind them |
| Pool: Valjevo, the finale (tier 6) | the 12 guards (fighters 8, 87 HP) | 224 | F7 F7 C6 C6 MU6 MU6, +2 | 309 | **1.9** | 4.4 | 2 Holds, 2 Clouds on the guards touching us: theirs 224 -> 147 | They start in contact, with a 2-cell doorway at your back. There is no room to form up: hold and cloud what touches you, then blows on the helpless |
| Pool: Valjevo, the finale | Tyranthraxus, right after (no camp) | 86 | the same | 145 | **2.8** | 1.3 | 2 Clouds: theirs 86 -> 47; **his breath: ours 145 -> 54** | His breath takes a row. Keep the frail out of its line and spread; his round 1 is the danger, not his blows |
| Gateway: HELP BIRD (Star Mounts) | 2 shambling mounds, 3 giant snakes | 88 | F8 P7 C6 C6 MU6 MU6, +2 | 162 | **3.4** | 14 | Fireball on the snakes, a Cloud on a mound: theirs 88 -> 43 | Open ground. The snakes are fast, the mounds slow; fire does nothing to the mounds and blows do half. Snakes first; the fighters go on a mound only when it is helpless |
| Gateway: HELP BIRD | the same | 88 | the same, **+3** | 192 | **4.8** | 20 | the same | the same |

**The competent party:** two fighters, two clerics and two magic-users at the levels of
`baseline-spot-check.md`'s rows, built on the 1st-edition tables Pool uses:
- **HP a level:** fighters 8.5, clerics 6.5, magic-users 4.5 (CON 16-17).
- **THAC0:** fighters 21 - level, with STR 18/50 +1 / +3.
- **Armour:** plate and shield at DEX 16, less the gear's plus twice; the clerics one plus behind.
- **Spells:** the slots by level (clerics with WIS 17's bonus). Magic-users memorize Sleep and Magic Missile, then
  Stinking Cloud, then Fireball; clerics Cure Light Wounds, then Hold Person, then Prayer.
- **Multi-class members** (in the bar) take the HP between their classes, the fighter's blows and the mage's spells.

**Under the line, raise it first** (re-rated):
- **Sokal in the open, 1.8.** MU5 (Fireball) gives 1.9, and +2 gear 2.4; **the line gives 19.5**. The battlefield is
  the raise here.
- **Trip 7, 1.6.** +2 gear gives 2.1, C7 1.9. With every fighter on a magic weapon and TURN in round 1, round 1
  decides it (50).
- **The guards, 1.9.** +3 gear gives 2.5, F8 2.1.
- **HELP BIRD, 3.4.** **+3 gear gives 4.8**: the party's best weapon at +3 is what moves it, as the baseline said.

## The Dark Queen: the set fights (the ECL's counts) and a competent party

**The competent party** is our Tombs-door party, which `darkqueen-baseline.md` section 3 finds at the bar on levels.
The clerics' gear is brought to the bar (a +4 weapon, AC -5) and they TURN in round 1. Later areas are levelled by the
baseline's estimates: 16 at New Aurim, 19 at Aldinanachru, 20 at the Tower of Flame, 21 at the dragon. AC is 1-2
better from New Aurim on. **Ours** is Player 523's Kristophan kit (`darkqueen-pr.md`), for comparison.

| Area | Set fight | PR fight | PR party (level) | Ratio | After round 1 | Ours (523) | The opening | The battlefield |
|---|---|---|---|---|---|---|---|---|
| Tombs | T2 thieves (14) | 168 | 791 (15) | **22.3** | 20+ | 20.5 | theirs 168 -> 102 | a gang; nothing special |
| Tombs | the vampire room (21 undead) | 962 | 961 (15) | **1.0** | 1.7 | 0.8 | theirs 962 -> 255; **their casters: ours 961 -> 330** | A crowd of casters who charm and drain: TURN, Protection from Evil 10', and the casters held or killed in round 1 |
| Tombs | undead and 2 death dragons | 748 | 780 (15) | **1.1** | 20+ | 1.0 | **theirs 748 -> 7: round 1 ends it** | Meteor Swarm and Delayed Blast on the dragons' cluster first |
| Tombs | T42: 5 death dragons, wraiths, spectres | 1802 | 1095 (15) | **0.4** | 2.4 | 0.4 | theirs 1802 -> 712 | Five dragons: more than one round of blasts can reach. Raise first; spread against breath |
| Tombs | T40: 7 hydras | 283 | 738 (15) | **6.8** | 20+ | 6.2 | theirs 283 -> 111 | none |
| Tombs | purple worms and hydras (the vanishing door) | 735 | 796 (15) | **1.2** | 2.6 | 1.0 | theirs 735 -> 403; their poison: ours 796 -> 651 | Big bodies with poison and swallowing: Neutralize Poison ready, the front at full HP |
| Tombs | T38: 10 umber hulks | 291 | 766 (15) | **6.9** | 20+ | 6.3 | theirs 291 -> 116 | Gaze confuses: the line stays together |
| Tombs | T39: 8 two-headed trolls | 195 | 690 (15) | **12.5** | 20+ | 11.3 | theirs 195 -> 49 | none |
| Tombs | T41: 15 spiders (the web in the doorway) | 720 | 830 (15) | **1.3** | 2.6 | 1.1 | theirs 720 -> 428; poison: ours 830 -> 688 | The web: surprise, and they mix with us (no blasts). Move slow, stick together, cures ready |
| Tombs | T43 Lord Destries | 614 | 732 (15) | **1.4** | 20+ | 1.2 | **theirs 614 -> 25: round 1 ends it** | Blasts and TURN on the start clusters |
| Tombs | the circlet: a lich and undead | 812 | 703 (15) | **0.7** | 0.4 | 0.6 | theirs 812 -> 264; **theirs: ours 703 -> 165** | The lich's round 1 is the fight: Dispel, then kill or hold the casters first |
| Tombs | T49 the coffin | 263 | 843 (15) | **10.3** | 20+ | 9.9 | theirs 263 -> 39 | none |
| Tombs | a lich and companions (4 liches) | 1274 | 779 (15) | **0.4** | 0.0 | 0.3 | **4 liches' blasts: ours 779 -> 0** | Raise first, then tactics: four casters' round 1 wipes the party at these levels |
| Tombs | the temple of Hiteh (9 casters) | 763 | 713 (15) | **0.9** | 0.3 | 0.7 | theirs 763 -> 260; theirs: ours 713 -> 140 | Casters: who acts first decides it (Haste, a full-HP front, Globes) |
| New Aurim | vampires (18) | 986 | 1004 (16) | **1.0** | 3.5 | 0.9 | theirs 986 -> 357 | as the vampire room |
| Aldinanachru | A33 vampires (12) | 901 | 1099 (19) | **1.5** | 16 | 1.0 | theirs 901 -> 246 | as the vampire room |
| Aldinanachru | A19 gnome thieflords | 139 | 992 (19) | **51.1** | 20+ | 27.8 | theirs 139 -> 70 | none |
| Aldinanachru | A22 the portal: hydras, iron golems, a lich | 936 | 1127 (19) | **1.5** | 1.1 | 0.9 | theirs 936 -> 671 | The golems want +3 weapons and shrug off spells: the lich first, then the hydras, the golems by blows |
| Tower of Flame | fire creatures | 292 | 1236 (20) | **17.9** | 20+ | 7.9 | theirs 292 -> 53 | Resist Fire, cold spells |
| The Tower | the five-headed dragon and a fire giant | 2256 | 2039 (21) | **0.8** | 0.0 | 0.5 | **five breaths: ours 2039 -> 0** | The heads stand apart and each breathes. The breath scroll and spreading come first; the PR can't see the scripted parts |

**What it says:**
- At the ECL's counts, **a competent party rates under 2 in 13 of 20 Dark Queen fights**. Most of the Tombs' undead
  and caster rooms, A22 and the dragon are among them.
- **For four of them round 1 decides it either way.** Two we end in round 1 (undead and 2 death dragons; T43). In two
  their casters end us (the 4 liches; the dragon).
- These are the game's set pieces. Raise first (below), then the opening (blasts and TURN on the start clusters,
  casters first), then tactics, then a skip.

**Raise it first, for Dark Queen** (the vampire room re-rated):
- **Levels and AC:** level 16 with the clerics at AC -7 gives 1.0, after round 1 6.2; with every member 2 AC better,
  1.2, after round 1 10.0.
- **Levels alone move little, because spell damage is already capped at the foes' HP.** Armour and the opening do
  the work.
- **Buffs that cancel their weakness:** Protection from Evil 10' against drain, Resist Fire, the breath scroll. The
  PR doesn't count these yet.
- **Spell choice:** what the PR doesn't count (Death Spell, Power Word Kill, Disintegrate, Dispel Magic on the
  casters) is the Dark Queen party's biggest unrated strength.

## What the PR doesn't see (open; to the Rematch lane)
- **Death magic.** Our Death Spell, Power Word Kill and Disintegrate, and the foes' charm, are not counted.
- **Buffs.** Prayer, Bless, Protection from Evil and Mirror Image are listed in the raise list, not rated.
- **Regeneration** (trolls), **swallowing** (mounds, worms) and **archers past the frontage.**
- **The reload rule against drainers** (see the bar).
- **Dark Queen's high monster ids (82-94),** which are swapped per area (Rematch 14): the Kristophan, draconian and
  bakali rows stay on assumed counts in `darkqueen-pr.md`.
