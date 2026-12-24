# The Dark Queen of Krynn: the Power Rating (PR) of the set fights, Kristophan on

Rematch 13, 2026-12-23 (the Lead's 17:26 directive; Jeremy 17:26: "a flag in the sand; we will tweak it"). Made by
`tools/original_player/dqk/dqrace.py pr PARTY MONSTER[xN] ...` (its docstring has the formula). Rebuild with the
commands in each row; the foes from `dqmon.py` (`docs/strategy/darkqueen-monsters.md`).

**The PR:** sqrt(Offense x Durability) for each side. Offense = expected damage a round against AC 0 (weapons, with
the foes' weapon immunities and halving), plus the memorized spells over a 5-round fight (blasts on the biggest group
they hurt; Sleep, Hold, Stinking Cloud and Snake Charm as the HP of the foes they take out, by the foe's own spell
save); the foes add breath (a dragon's HP on up to 3), a caster's blasts, save-or-die poison, a gorgon's stone
breath and a beholder's rays. What ignores armour (spells, breath, poison, rays) counts at its AC 0 equal, as
durability divides HP by armour. Durability = HP (and the clerics' cures) over the chance a THAC0 10 blow hits.
**The ratio** (PR party / PR fight)^2: 1 a coin flip, 2 comfortable, 4+ a slam dunk (Jeremy).

## The calibration: HELP BIRD and Luminari (`racebar.sh "" pr`)

| Fight | Ratio | Outcome |
|---|---|---|
| HELP BIRD, the plan (the fixed door) | 4.8 | **won by Jeremy, first try, nobody lost** |
| L6 ettins and trolls | 5.8 | won, nobody dead |
| L47 hydras | 4.2 | won (try 2), nobody dead |
| L9 gorgon patrol | 2.2 (3.0 before the rays were counted, Rematch 18) | lost 3 times |
| L8 fire elementals (`--area 1`) | 2.5 | lost 3 times |
| HELP BIRD, melee only | 1.5 | lost 9 times |
| L10 iron golems | 1.3 | lost twice |
| L3 web | 1.2 | lost twice |
| L7 beholder war | 0.6 (1.1 before Rematch 18) | lost |
| L3 camp horde | 1.0 | lost twice |
| L42 2nd Deep horde | 0.6 | lost twice (won by plan 6) |

**Every won fight rated 4.2 or more; every lost one 2.5 or less** (3.0 before the beholder's rays were counted, Rematch 18). The Lead's hand figures agree: HELP BIRD's fight
88 (here 88), the door party 182 (here 179, ratio 4.2 against 4.3). By these eleven, with the Players' tools,
"comfortable" (2-4) was not enough: **read under 4 as "raise it first"** until a human result says otherwise (L8 and
L9 were lost partly to the tools: no cures on others in a fight, fighters on GUARD; the beholder's and gorgons' specials: the rays counted from three films (`RAYS_LOST` 1.0, Rematch 18), the gorgons' breath still assumed (`STONE_FAIL`)). Since Rematch 19 (durability had counted the attackers' THAC0 twice) `--thac0 foes` and `own` sort the bar too: wins 3.7+ / 3.3+, losses 2.3- / 2.2-.

## Kristophan on: the current party (Player 523's kit, slot E, sword and board)

**The counts are assumed** (the Cluebook names the foes, not how many). **Rematch 14 read the true counts from the
ECL for the rows it could match: see "The ECL's counts" below, which replaces those rows**; the rest stay assumed: each row gives the ratio at the count shown, and **how far the count can grow** (x the row's counts)
with the ratio still 4 and still 2. Re-rate at each door with the true count (`dqrace.py pr SAVE FOExN ...`).

| Area | Fight | Foes (assumed counts) | PR fight | PR party | Ratio | The opening leaves theirs | Still 4 / 2 up to |
|---|---|---|---|---|---|---|---|
| Kristophan | minotaur band (Imperial City) | MINOTAURx4 MINOTAUR MAGEx2 | 533 | 728 | **1.9** | their PR 166 of 533 | under 1x / under 1x |
| Kristophan | K34 the arena (optional, hard) | MINOTAUR CHAMPx3 | 109 | 796 | **52.9** | their PR 27 of 109 | 7.5x / 7.5x |
| Tombs | T2 thieves (Selias' old gang) | BLACK ROGUEx8 | 96 | 648 | **45.8** | their PR 9 of 96 | 6.0x / 7.5x |
| Tombs | T15 / T53 / N22 / A33 vampires | VAMPIREx4 VAMPIRE CLERICx1 VAMPIRE MAGEx1 | 273 | 640 | **5.5** | their PR 106 of 273 | 1.2x / 2.0x |
| Tombs | T42 death dragons, wraiths, spectres | DEATH DRAGONx2 WRAITHx4 SPECTREx4 | 771 | 779 | **1.0** | their PR 361 of 771 | under 1x / under 1x |
| Tombs | T16 / T40 hydras | HYDRAx6 | 243 | 674 | **7.7** | their PR 71 of 243 | 1.6x / 2.4x |
| Tombs | T38 umber hulks | UMBER HULKx6 | 175 | 638 | **13.4** | their PR 0 of 175 | 2.0x / 3.8x |
| Tombs | T39 two-headed trolls | 2 HEADED TROLLx6 | 146 | 612 | **17.5** | their PR 0 of 146 | 2.4x / 4.8x |
| Tombs | T41 spiders | ENORMOUS SPIDERx8 | 402 | 677 | **2.8** | their PR 101 of 402 | under 1x / 1.2x |
| New Aurim | N18 / N21 Hithite high priests and servants | THENOL PRIESTx3 THENOL WARRIORx4 | 191 | 748 | **15.4** | their PR 17 of 191 | 2.4x / 4.8x |
| New Aurim | N23 the enchanted aurak | ENCHANTED AURAKx1 | 294 | 654 | **5.0** | their PR 0 of 294 | 1.2x / 1.2x |
| Palace | P5 draconian guards | SIVAK DRACONIANx4 BOZAK DRACONIANx4 | 115 | 585 | **26.0** | their PR 14 of 115 | 3.1x / 6.0x |
| Palace | P18 the corruption gathering (one wave) | THENOL FANATICx8 | 102 | 720 | **49.3** | their PR 60 of 102 | 6.0x / 7.5x |
| Palace | P20 fireshadows (the Tower's) | FIRESHADOWx4 | 138 | 644 | **21.9** | their PR 34 of 138 | 3.1x / 6.0x |
| Hawkbluff | H17 bakali barracks | BAKALI FIGHTERx6 BAKALI SHAMANx1 | 107 | 654 | **37.6** | their PR 0 of 107 | 4.8x / 7.5x |
| Hawkbluff | H24 Trandamere's generals and bakali bodyguard | BAKALI WARLORDx2 BAKALI FIGHTERx6 THENOL WIZARDx1 | 641 | 725 | **1.3** | their PR 302 of 641 | under 1x / under 1x |
| Aldinanachru | A2 disguised draconians | AURAK DRACONIANx2 BOZAK DRACONIANx4 SIVAK DRACONIANx4 | 258 | 631 | **6.0** | their PR 29 of 258 | 1.2x / 2.0x |
| Aldinanachru | A13 auraks preparing spells | AURAK DRACONIANx4 | 243 | 575 | **5.6** | their PR 0 of 243 | 1.0x / 1.6x |
| Aldinanachru | A19 gnome thieflords | GNOME THIEFLORDx2 GNOME WARRIORx6 | 141 | 805 | **32.7** | their PR 42 of 141 | 6.0x / 7.5x |
| Aldinanachru | A22 the portal: hydras, iron golems, a lich | HYDRAx2 IRON GOLEMx2 LICHx1 | 566 | 666 | **1.4** | their PR 420 of 566 | under 1x / under 1x |
| Bai'or / Blackwater | enchanted draconians | ENCHANTED BAAZx4 ENCHANTED BOZAKx2 ENCHANTED SIVAKx2 | 567 | 795 | **2.0** | their PR 127 of 567 | under 1x / 1.0x |
| Tower of Flame | fire creatures | FIRE MINIONx6 SALAMANDERx4 FIRE GIANTx2 | 158 | 702 | **19.7** | their PR 110 of 158 | 3.1x / 6.0x |
| The Tower | the five-headed chromatic dragon | CHROMATIC DRAGNx1 | - | 1580 | - | - | the record holds 0 HP (a scripted fight: rate it by hand) |

`7.5x` is the search's top: beyond it. "The opening leaves theirs" = their PR after our best round 1 (each caster's best
single cast on the start clusters; no melee, contact unknown).

**Raise it first** (ratio under 4, by these counts): minotaur band 1.9; T42 death dragons, wraiths, spectres 1.0; T41 spiders 2.8; H24 Trandamere's generals and bakali bodyguard 1.3; A22 the portal: hydras, iron golems, a lich 1.4; enchanted draconians 2.0.
The tool lists the ways for each (`dqrace.py pr`): the sheet's lines (levels, gear, spells), buffs against what the
foes bring (fire, poison, drain, breath; Prayer, Bless, Protection from Evil, Mirror Image against blows), memorized
spells that do nothing to these foes (re-rated with the mages' as Magic Missile); then the tactics; then a skip.


## The ECL's counts (Rematch 14): the same party, the fights as the game loads them

Read with `tools/original_player/dqk/glbecl.py dis DISK3/ECL.GLB BLOCK --pools`: with Pools of Darkness' opcode table
DQK's 0x0B decodes as `LOAD_MON monster, count, picture` (Curse's table shows it as SPRITE_START and misreads the
rest). **Checked on a known fight first:** block 12 (Luminari) at A6F2 holds `LOAD_MON 23, 7, 23`: L10's seven iron golems
(23 is dqmon's IRON GOLEM, 1-based). **Second look:** the fights seen in play agree: L47's 7 hydras (block 11, 9B57), L8's 15 fire
elementals (12:A401), L9's 8 gorgons and a beholder (12:A5C9), L7's 4 umber hulks and 4 gorgons (12:A84B, with 3
beholders there: the bar's fourth comes from another load). Each row below is one run of loads ending in COMBAT (the text before it names the
fight); the T-numbers are matched by the foes and the text (the circus run in block 27: hulks, trolls, the web, hydras,
undead, as the lich leads you on). Rebuild: `~/gbr/player_lab/rm1/pr/prtrue.py` (lab), the same party as above.

| Area | Fight | ECL (block:address) | Foes (the ECL's counts) | PR fight | PR party | Ratio | The opening leaves theirs | Still 4 / 2 up to | Was (assumed) |
|---|---|---|---|---|---|---|---|---|---|
| Tombs | T2 thieves (Selias' old gang) | 27:8B5B | BLACK ROGUE x14 | 168 | 759 | **20.5** | their PR 79 of 168 | 3.1x / 4.8x | BLACK ROGUEx8 |
| Tombs | vampires ("the vampire snaps his fingers") | 27:A30D | VAMPIRE MAGE x4 + VAMPIRE CLERIC x6 + VAMPIRE x6 + SPECTRE x5 | 1025 | 944 | **0.8** | their PR 737 of 1025 | under 1x / under 1x | VAMPIREx4 CLERICx1 MAGEx1 |
| Tombs | undead and death dragons ("I must insist") | 26:8E10 | SPECTRE x3 + WRAITH x2 + DEATH DRAGON x2 | 748 | 760 | **1.0** | their PR 32 of 748 | under 1x / under 1x | new |
| Tombs | T42 the circus: death dragons, wraiths, spectres | 27:9799 | DEATH DRAGON x5 + WRAITH x3 + SPECTRE x2 | 1802 | 1078 | **0.4** | their PR 744 of 1802 | under 1x / under 1x | DEATH DRAGONx2 WRAITHx4 SPECTREx4 |
| Tombs | T40 the circus: hydras | 27:966F | HYDRA x7 | 283 | 704 | **6.2** | their PR 115 of 283 | 1.2x / 2.0x | HYDRAx6 |
| Tombs | purple worms and hydras (the vanishing door) | 26:89EA | PURPLE WORM x7 + HYDRA x3 | 777 | 764 | **1.0** | their PR 431 of 777 | under 1x / under 1x | new |
| Tombs | T38 the circus: umber hulks ("our show is about to begin") | 27:9275 | UMBER HULK x10 | 291 | 733 | **6.3** | their PR 116 of 291 | 1.2x / 2.4x | UMBER HULKx6 |
| Tombs | T39 the circus: two-headed trolls | 27:93B3 | 2 HEADED TROLL x8 | 195 | 654 | **11.3** | their PR 49 of 195 | 2.0x / 3.1x | 2 HEADED TROLLx6 |
| Tombs | T41 the circus: spiders (the web in the doorway) | 27:9463 | WHISPER SPIDER x7 + ENORMOUS SPIDER x8 | 766 | 799 | **1.1** | their PR 454 of 766 | under 1x / under 1x | ENORMOUS SPIDERx8 |
| Tombs | T43 Lord Destries: spectres, ghasts, vampire mages | 27:9180 | SPECTRE x4 + GHAST x5 + VAMPIRE MAGE x4 | 654 | 708 | **1.2** | their PR 173 of 654 | under 1x / under 1x | new |
| Tombs | the circlet: a lich, ghasts, zombies, vampire mages | 27:996E | LICH x1 + GHAST x5 + ZOMBIE x6 + VAMPIRE MAGE x4 | 867 | 677 | **0.6** | their PR 454 of 867 | under 1x / under 1x | new |
| Tombs | T49 the coffin: skeletons, spectres, wraiths, vampire thieves | 27:9B9B | SKEL WARRIOR x4 + SPECTRE x5 + WRAITH x6 + VAMPIRE THIEF x3 | 263 | 826 | **9.9** | their PR 134 of 263 | 2.0x / 3.8x | new |
| Tombs | a lich and companions ("you deceive me") | 26:9790 | SKEL WARRIOR x1 + LICH x4 + WRAITH x3 + SPECTRE x2 | 1360 | 759 | **0.3** | their PR 400 of 1360 | under 1x / under 1x | new |
| Tombs | the temple of Hiteh: priests and wizards | 26:88A5 | THENOL WIZARD x2 + THENOL PRIEST x7 | 814 | 678 | **0.7** | their PR 27 of 814 | under 1x / under 1x | new |
| New Aurim | vampires (with treasure 160) | 16:A15E | VAMPIRE x5 + VAMPIRE THIEF x3 + VAMPIRE CLERIC x6 + VAMPIRE MAGE x4 | 1004 | 933 | **0.9** | their PR 712 of 1004 | under 1x / under 1x | new |
| Aldinanachru | A33 vampires (thief, cleric, mage) | 40:A20A | VAMPIRE THIEF x4 + VAMPIRE CLERIC x4 + VAMPIRE MAGE x4 | 837 | 829 | **1.0** | their PR 235 of 837 | under 1x / under 1x | new |
| Aldinanachru | A19 gnome thieflords | 37:9D7A | GNOME THIEFLORD x9 | 139 | 732 | **27.8** | their PR 46 of 139 | 4.8x / 7.5x | GNOME THIEFLORDx2 GNOME WARRIORx6 |
| Aldinanachru | A22 the portal: hydras, iron golems, a lich | 37:A1A1 | HYDRA x6 + IRON GOLEM x4 + LICH x1 | 882 | 839 | **0.9** | their PR 661 of 882 | under 1x / under 1x | HYDRAx2 IRON GOLEMx2 LICHx1 |
| Tower of Flame | fire creatures (elementals, minions, fireshadows) | 44:8CDA | FIRE ELEMENTAL x4 + FIRE MINION x5 + FIRESHADOW x4 | 292 | 823 | **7.9** | their PR 193 of 292 | 1.6x / 3.1x | FIRE MINIONx6 SALAMANDERx4 FIRE GIANTx2 |
| The Tower | the five-headed dragon: a fire giant and the five heads | 44:A8C8 | FIRE GIANT x1 + BLACK HEAD x1 + BLUE HEAD x1 + RED HEAD x1 + GREEN HEAD x1 + WHITE HEAD x1 | 1989 | 1387 | **0.5** | their PR 1479 of 1989 | under 1x / under 1x | CHROMATIC DRAGNx1 (0 HP) |

**Raise it first** (ratio under 4, at the ECL's counts): vampires ("the vampire snaps his fingers") 0.8; undead and death dragons ("I must insist") 1.0; T42 the circus: death dragons, wraiths, spectres 0.4; purple worms and hydras (the vanishing door) 1.0; T41 the circus: spiders (the web in the doorway) 1.1; T43 Lord Destries: spectres, ghasts, vampire mages 1.2; the circlet: a lich, ghasts, zombies, vampire mages 0.6; a lich and companions ("you deceive me") 0.3; the temple of Hiteh: priests and wizards 0.7; vampires (with treasure 160) 0.9; A33 vampires (thief, cleric, mage) 1.0; A22 the portal: hydras, iron golems, a lich 0.9; the five-headed dragon: a fire giant and the five heads 0.5.

**What it says:** at the ECL's counts the Tombs and the later undead and caster fights are far harder than the assumed
counts made them: the vampires 0.8 (assumed 5.5), T42 0.4 (assumed 1.0: five death dragons, not two), A22 0.9 (six
hydras and four golems, not two and two). The party here is Player 523's Kristophan kit: a party arriving at the Tombs will
be higher (re-rate with its save), but the gap is a factor of 4 to 10 on these rows: **level, gear and buffs before these
doors, not tactics alone.** Easier than assumed: none of the matched rows; T2 (14 rogues, not 8) still rates 20.5.

**Not re-counted** (still the assumed rows above): Kristophan (out of this pass), N18/N21, N23, P5, P18, P20, H17, H24,
A2, A13 and the enchanted draconians. The bakali (block 4, 99E1) and the disguised draconians load their counts from
variables (`x[00C4]`); and ids past 72 are the game's, not dqmon's (answered in Rematch 15: "The game's ids", below).

## The game's ids (Rematch 15): the rows past id 72

**LOAD_MON's monster is the game's id, not dqmon's record number.** MONCHA.GLB's dword at 0x10 points to a table (0x1A0):
a word count (98), then (game id, record) pairs. Ids 1-72 are their records; past that the game skips 75, 79, 80 and
95-111: 77 is the AURAK (record 75), 78 the BOZAK, 81 the SIVAK, 82 the BLUE DRAGON, 83 the GREEN, 85 the WHITE, 86-91
the enchanted traag to aurak, 92-94 the disirs and the MINOTAUR CHAMP, 112-119 the NPCs. `dqmon.py id GID`; dqrace
takes `idGID` (`id88x2`: two enchanted kapaks); `glbecl.py dis ... --pools` ends each LOAD_MON line with the record's
name. **Checked on three fights seen in play** (Methods 10): Crysia loc 7 (6:AC48's table, row 3: 77 x6, 81 x7, 78 x5;
Player 490 saw 6 auraks, 7 sivaks, 4 bozaks), Crysia 4 (row 2: 77 x7, 81 x5, 78 x4; seen 7 auraks, 4 sivaks, 2-3
bozaks), Caergoth (3:8C11: 82 x2, 83 x1; seen 2 blue dragons and a green: Players 470, 479). Rematch 14's rows (ids
1-72) stand, **except the five-headed dragon**: its 74 is the CHROMATIC DRAGN body (record 73), not a fire giant.
Rebuild: `~/gbr/player_lab/rm1/pr/prtrue15.py` (lab), the same party (Player 523's Kristophan kit).

| Area | Fight | ECL | Foes (the ECL's counts) | PR fight | PR party | Ratio | The opening leaves theirs | Still 4 / 2 up to | Was (assumed) | Matched by |
|---|---|---|---|---|---|---|---|---|---|---|
| Kristophan | minotaur band (Imperial City: "these monkeys are no fun") | 22:89C9 | MINOTAUR x6, MINOTAUR MAGE x2 | 641 | 815 | **1.6** | their PR 299 of 641 | under 1x / under 1x | MINOTAURx4 MINOTAUR MAGEx2 | text |
| Kristophan | K34 the arena ("justice will be served") | 23:A957 | MINOTAUR MAGE x2, MINOTAUR CHAMP x5 | 816 | 924 | **1.3** | their PR 399 of 816 | under 1x / under 1x | MINOTAUR CHAMPx3 | text |
| New Aurim | N18 the special blessing (a priest at black mass) | 17:8DFA | SKEL WARRIOR x9, THENOL PRIEST x1 | 294 | 720 | **6.0** | their PR 71 of 294 | 1.2x / 2.4x | THENOL PRIESTx3 THENOL WARRIORx4 | text |
| New Aurim | N21? a Thenol high priest ("just what I need for the undead army") | 18:9158 | THENOL FANATIC x12, THENOL PRIEST x1 | 191 | 835 | **19.2** | their PR 112 of 191 | 3.1x / 4.8x | THENOL PRIESTx3 THENOL WARRIORx4 | text, one of two |
| New Aurim | N21? the ancient human ("induct these fools") | 17:9115 | THENOL FANATIC x14, THENOL WARLORD x3, THENOL PRIEST x8, THENOL WIZARD x4 | 2391 | 1105 | **0.2** | their PR 2012 of 2391 | under 1x / under 1x | THENOL PRIESTx3 THENOL WARRIORx4 | text, one of two |
| New Aurim | N23 the enchanted aurak (the man transforms) | 18:9674 | ENCHANTED AURAK x1, ENCHANTED BAAZ x9 | 540 | 775 | **2.1** | their PR 294 of 540 | under 1x / 1.0x | ENCHANTED AURAKx1 | text |
| Palace | P5 draconian guards (the flag at A4BA clear) | 16:8AFD | ENCHANTED KAPAK x4 | 98 | 626 | **40.5** | their PR 0 of 98  -> our round 1 ends this | 4.8x / 7.5x | SIVAK DRACONIANx4 BOZAK DRACONIANx4 | text; conditional |
| Palace | P5 draconian guards (the flag set: all four loads) | 16:8AFD | ENCHANTED KAPAK x4, ENCHANTED BAAZ x4, ENCHANTED SIVAK x2, ENCHANTED AURAK x1 | 690 | 887 | **1.7** | their PR 361 of 690 | under 1x / under 1x | SIVAK DRACONIANx4 BOZAK DRACONIANx4 | text; conditional |
| Palace | P20 the crazed cleric ("if Trandamere learns") | 20:99C2 | THENOL PRIEST x1 | 27 | 494 | **342.1** | their PR 0 of 27  -> our round 1 ends this | 7.5x / 7.5x | FIRESHADOWx4 | text |
| Hawkbluff? | Trandamere at the fireplace (his acolytes) | 21:8B6B | THENOL PRIEST x4, DARK WIZARD x1, ENCHANTED AURAK x2 | 1138 | 701 | **0.4** | their PR 402 of 1138 | under 1x / under 1x | new | text (H24? the book has generals and bakali) |
| Wilderness | the bakali patrol (counts random, means) | 4:99E1 | BAKALI FIGHTER x6, BAKALI WARLORD x6, BAKALI SHAMAN x2 | 296 | 866 | **8.5** | their PR 137 of 296 | 1.6x / 3.1x | new | RANDOM: fighters 2+R8, warlords 4+R4, shaman R4 |
| Aldinanachru | A2 the false king and advisers ("shimmer and grow leather wings") | 39:94D7 | ENCHANTED KAPAK x2, ENCHANTED BOZAK x2, ENCHANTED SIVAK x2, ENCHANTED AURAK x1 | 819 | 874 | **1.1** | their PR 224 of 819 | under 1x / under 1x | AURAK DRACONIANx2 BOZAK DRACONIANx4 SIVAK DRACONIANx4 | text |
| Aldinanachru | A13 auraks preparing spells (the glowing orbs) | 37:950A | AURAK DRACONIAN x3, ENCHANTED AURAK x1 | 486 | 626 | **1.7** | their PR 0 of 486  -> our round 1 ends this | under 1x / under 1x | AURAK DRACONIANx4 | text |
| Aldinanachru | the gnome ship (gnomes transform into draconians) | 37:8E35 | ENCHANTED KAPAK x1, ENCHANTED BOZAK x1, ENCHANTED SIVAK x1, ENCHANTED AURAK x1 | 557 | 750 | **1.8** | their PR 0 of 557  -> our round 1 ends this | under 1x / under 1x | new | text |
| Aldinanachru | the gnome king (draconians surround him) | 38:A071 | ENCHANTED BAAZ x2, ENCHANTED KAPAK x2, ENCHANTED BOZAK x2, ENCHANTED SIVAK x2, ENCHANTED AURAK x2, DARK WIZARD x2 | 2028 | 901 | **0.2** | their PR 891 of 2028 | under 1x / under 1x | new | text |
| The Tower | the five-headed dragon: the body and the five heads | 44:A8C8 | CHROMATIC DRAGN x1, BLACK HEAD x1, BLUE HEAD x1, RED HEAD x1, GREEN HEAD x1, WHITE HEAD x1 | 2563 | 2392 | **0.9** | their PR 2198 of 2563 | under 1x / under 1x | CHROMATIC DRAGNx1 (0 HP) | id 74 is the CHROMATIC DRAGN body, not the fire giant (Rematch 14 misread) |

**Raise it first** (under 4): minotaur band 1.6; K34 the arena 1.3; N21? the ancient human 0.2; N23 the enchanted aurak 2.1; P5 draconian guards 1.7; Trandamere at the fireplace 0.4; A2 the false king and advisers 1.1; A13 auraks preparing spells 1.7; the gnome ship 1.8; the gnome king 0.2; the five-headed dragon: the body and the five heads 0.9.

**What it says:** the enchanted aurak decides every row it's in (72 HP, AC -8, 2 x 4d8; it dies twice, then explodes:
*book*): one with three plain auraks is 1.7 (A13), one with six others 1.1 (A2); the gnome king's room (ten enchanted,
two of them auraks, and two dark wizards) is 0.2, Trandamere's fireplace (two enchanted auraks, four priests, a dark
wizard) 0.4. Kristophan is harder than assumed: the band is 6 minotaurs, not 4 (1.6); the arena 5 champions and 2 mages,
not 3 champions (1.3, was 52.9: the old row read 94 as Tasslehoff). **Easier:** P20 is one crazed priest (342; the
fireshadows are the Tower's, where its mace helps), N18 nine skeletons and a priest (6.0), the wilderness bakali 8.5.
**P5 turns on a flag:** four enchanted kapaks always (40.5); with the bit GOSUB A4BA tests (a byte from [014C], the area's
mask) also 4 baaz, 2 sivaks and an aurak (1.7). The bakali patrol's counts are RANDOM (fighters 2 + R8, warlords 4 + R4,
a shaman on R4 > 0): rated at the means; whether R n tops at n-1 or n isn't read.

**Still open:** N21 (two text matches: 18:9158 rates 19.2, 17:9115 0.2: the Player's first screen decides); H24 (the
book's generals and bakali bodyguard: no Hawkbluff load reads so; 21:8B6B is Trandamere with priests and enchanted
auraks, maybe the same room); P18 (the waves: no text found); H17 (the barracks); the enchanted draconians of Bai'or
and Blackwater (no enchanted load in blocks 33-35: those areas load sharkmen, bakali and Thenol). Matched by the ECL's
text, not seen: a Player's first screen of each confirms it.

## TURN UNDEAD and the Lead's 18:40-19:00 rules (Rematch 15)

**The table is the game's** (Methods 10: found, then read): DQK.EXE at 0x6948A holds 13 rows (the foe's undead level) of 11
columns (the cleric's level; 9 for 9-13, 10 for 14 up): the d20 needed, under 0 destroys, 99 never. Its bytes are those of
the Pools of Darkness reconstruction's table (Talonius, read for the routine only); `dqrace.py` reads DQK.EXE's own copy
at run time. **The undead level is the record's byte 92** (dqmon `undead`): zombie 2, ghast 6, wraith 7, mummy and zombie
minotaur 8, spectre 9, vampire 10, the vampire cleric, mage and thief 11, lich 12; 0 for the rest: **skeleton warriors and
death dragons can't be turned.** BAND and BOO (clerics 15, the last column): zombies, ghasts and wraiths destroyed and mummies and
spectres turned on any roll (0 destroys, as -1 does, but the count is then 1d12: seen, Rematch 16), vampires on 4+, the
vampire casters and liches on 10+.
**The routine** (PoD's, *code*; DQK's not read, the table only): one d20 for the try; the highest undead level first,
the next lower after a failure; the first target sets the count (1d12, or 1d6+6 when it destroys); a turned foe leaves
the field. **Tries:** each cleric gets one per undead kind loaded (PoD's LOAD_MON adds one to the fight's limit per undead
record). `dqrace` counts it exactly over the dice: the race turns before the spells each round while tries are left;
the PR rates the fight on what the TURNs leave (a disable: the HP it removes, the Lead 18:40) and prints the ratio without.

| Fight | ECL | Ratio, Rematch 14 | **with TURN** |
|---|---|---|---|
| vampires ("the vampire snaps his fingers") | 27:A30D | 0.8 | **7.9** |
| undead and death dragons ("I must insist") | 26:8E10 | 1.0 | **4.8** |
| T42 the circus: death dragons, wraiths, spectres | 27:9799 | 0.4 | **1.8** |
| T43 Lord Destries: spectres, ghasts, vampire mages | 27:9180 | 1.2 | **19.6** |
| the circlet: a lich, ghasts, zombies, vampire mages | 27:996E | 0.6 | **41.2** |
| T49 the coffin: skeletons, spectres, wraiths, vampire thieves | 27:9B9B | 9.9 | **14.8** |
| a lich and companions ("you deceive me") | 26:9790 | 0.3 | **0.8** |
| vampires (with treasure 160) | 16:A15E | 0.9 | **1.8** |
| A33 vampires (thief, cleric, mage) | 40:A20A | 1.0 | **2.2** |
| A22 the portal: hydras, iron golems, a lich | 37:A1A1 | 0.9 | **1.0** |

**Still under 4 with TURN:** T42 1.8 (five death dragons, which can't be turned: Hold Monsters on them, then the
breath scroll), the lich room ("you deceive me") 0.8 (four liches at 10+ each try: an all-or-nothing roll, the race's
expected counts flatter it), New Aurim's vampires 1.8 and A33 2.2 (the casters at 10+), A22 1.0 (the golems and hydras: not
undead). **What raises them:** the second cleric's tries first on the casters; Dispel Evil / Holy Word are not modelled
(DQK's not read); levels (column 10 is reached at 14: no gain past it).
**Also adopted** (Strategist 10's 18:56 list): the undead immune to Sleep, Hold and charm (*rule*); Sleep 10 HD of foes of
HD 4 or less; Stinking Cloud on up to 4; a level drain priced at 15 HP a level a hit; `--front N` (only the N hardest
hitters reach us); the opening takes a control spell's expected share, not a whole foe. The calibration holds: the PR
bar's 11 rows and the race bar's 11 of 11 read as before.
**Jeremy's two questions:** (1) *weak crowds miss good armour*: the PR prices armour at a THAC0 10 blow (p10), so it shows
exactly for THAC0 10 foes only: against a THAC0 15 crowd AC -7 is 6x better than AC 0 in play, 2.75x in the PR; against
THAC0 1 1.6x in play, 2.75x in the PR (open: price their blows at their own THAC0 against our AC; a change of scale, for
the Lead). (2) *the sweep* (extra attacks on weak foes): in Pool, Curse and Silver Blades (foes under 1 HD, up to the
attacker's level, *code*), **not in the Pools of Darkness reconstruction**, whose script DQK's follows; DQK's foes are all
1 HD or more, so it changes no DQK fight. A fighter's attacks left after a kill go on to the next foe (PoD, *code*).
**Another weakness the PR missed:** the PoD rebuild scales the foes' HP by the area's difficulty byte ((d + 1) / 4 for
1-5): if DQK's game level does the same, the records' HP are not what we fight (open: read the save's level and DQK's
LOAD_MON).

**The battlefield** (after a loss, from the reports): set `--area` from the room (1 where they pack onto our front
row, as L8; `--no-area` where they mix with us, as the web and the horde) and `--field "TEXT"` for the plain note
("move slow, stick together, protect the NPC"). The PR doesn't see surprise (the web) or sight lines (the beholders).

## The game's level and TURN in play (Rematch 16)

**The difficulty level scales the foes' HP** (the Lead's 20:32 (b); Methods 10: read, then seen twice). DQK keeps camp
ALTER LEVEL in the save's byte 0x26 (1 Novice, 2 Squire, 3 Veteran, 4 Adept, 5 Champion: two saves a level apart differ in
that byte only). In play (rm1, the L10 door, slot J with byte 0x26 edited): the seven iron golems (record 80 HP) read
**40 at Novice, 80 at Veteran, 120 at Champion** on AIM: the record's HP x (level + 1) / 4, as the PoD rebuild's LOAD_MON.
**Every save we have is Veteran** (400 lab saves, the rm1 slots, Jeremy's GOG save of 12-17): x1, so no row above moves.
`dqrace.py` now takes the level from the save's byte (or `--level N`; a JSON party: 3) and prints a LEVEL line when it isn't
3; both bars read exactly as before (11 rows each, diffed against the old dqrace). **Not seen:** whether HP past 255 wraps
(the CHROMATIC DRAGN body's 255 would be 318 at Adept, 382 at Champion: a byte in the rebuild; not modelled), and the PoD
rebuild's party to-hit shift by level (+2 at Novice to -2 at Champion; 0 at Veteran; DQK's not read).

**TURN seen** (the second look the Lead asked for): Player 532's circlet fight (its log sits in player_533's folder) (`~/gbr/player_lab/dq/runs/player_533/t79.log`,
21:39-21:40, 27:996E: a lich, 4 vampire mages, 5 ghasts, 6 zombies; BAND and BOO clerics 15, the table's last column).
**BOO's TURN** (21:39:15): no lich, no vampire mage, then all 5 ghasts and 1 zombie *destroyed* (status GONE), 5 zombies
left: the routine's shape for a roll under 10 (the lich fails and sets the count, 1d12 = 6; the cap drops to the ghasts,
then the zombies). **BAND's TURN** (21:40:22): the lich and the 3 vampire mages left *turned* (RUNNING), then the 5 zombies
destroyed: everything left, a roll of 10+ with a count of 9 or more. `turn_try()` gives each exact outcome 3.8% (9/20 x
1/12) and 18% (11/20 x 4/12): **both possible, the order (highest level first, the next lower after a failure, one try
going on through the kinds) and turned-versus-destroyed as modelled.** Not seen: how many tries a cleric has (each TURNed
once; the fight ended).


## The foes' blows at their own THAC0, and TURN's tries (Rematch 17)

**(a) THAC0 pricing: tried, and it unsorts the bar; the default stays THAC0 10.** The Lead's answer (22:27): price each
side's durability at the other side's own THAC0s, not a THAC0 10 blow. `dqrace.py pr ... --thac0 own` now does this
(the attackers' THAC0s weighted by each one's damage a round; the no-armour scale of spells, breath and poison by the same
blows); `--thac0 foes` prices only their blows against our AC (our blows stay THAC0 10); the default `--thac0 10` reads
exactly as before (both bars diffed unchanged; the race bar doesn't use durability).

| Fight (`racebar.sh "" pr`) | Outcome | THAC0 10 | foes | own |
|---|---|---|---|---|
| HELP BIRD, the plan | won | 4.8 | 5.2 | 3.3 |
| L6 ettins and trolls | won | 5.8 | 6.7 | 9.3 |
| L47 hydras | won | 4.2 | 2.9 | 3.9 |
| L9 gorgon patrol | lost x3 | 3.0 | **3.7** | **5.4** |
| L8 fire elementals | lost x3 | 2.5 | 1.9 | 2.8 |
| L7 beholder war | lost | 1.1 | 1.3 | 1.9 |
| L3 web / L3 horde | lost x2 each | 1.2 / 1.0 | 1.3 / 1.2 | 1.8 / 1.8 |
| HELP BIRD, melee only | lost x9 | 1.5 | 1.7 | 1.1 |
| L10 iron golems | lost x2 | 1.3 | 0.9 | 1.2 |
| L42 2nd Deep horde | lost x2 | 0.6 | 0.6 | 1.0 |

**With either new pricing no line sorts wins from losses:** L9 (lost three times) rates above L47 (won) under `foes`,
and above HELP BIRD's plan and L47 under `own`. L9's gorgons are THAC0 12 against the party's AC -1 .. -5, so their blows
count for little; the fight was lost to the stone breath and the beholder's rays (the save `dq_I_L9won_stoned508`: two
members stoned, three dead), which the PR prices by assumption (`STONE_FAIL`, `RAYS_LOST`). The finer armour price makes
L9 hang on those assumptions alone. **So the PR tables above stay at THAC0 10**, and the question goes back to the Lead:
keep THAC0 10 until the gorgons' stone breath and the rays are seen (a count from a film), or adopt `own` and treat L9 as
a known miss of the specials. At `own` (lab: `rm1/pr/compare_thac0own_rm17.txt`, rows in `rows_true*_thac0own.json`), two rows of the true-count tables cross 4:
N23 the enchanted aurak 2.1 -> 4.3, the undead and death dragons ("I must insist") 4.8 -> 2.2; T42 1.8 -> 0.7, T38
6.3 -> 15.6, A19 27.8 -> 14.5, A13 1.7 -> 3.3; the rest under 4 stay under 4.

**TURN's tries, seen** (Methods 10: the film, then the routine). Player 535's coffin fight (T49, 27:9B9B: skeleton
warriors, spectres, wraiths, vampire thieves; `~/gbr/player_lab/dq/runs/player_535/t49.log`): BOO BEGONE TURNs at
22:35:59 (a vampire thief, five spectres and three wraiths turned: one roll going on down the kinds), and **again in the
same fight at 22:39:06: "NOTHING HAPPENS..."**; BOO's menu at 22:39:26 still offers TURN. BAND's one TURN (22:36:31)
also reads NOTHING HAPPENS. In the PoD rebuild's routine that line is a try that turned nothing (the roll failed on what
is left), not a refused try: each try counts one against the limit, and the menu offers TURN while the tries are under
the limit, one for each undead LOAD_MON. T49 loads four undead records, so four tries each: two used, TURN still offered,
**as `turn_tries()` has it** (one per undead kind). Not seen: the menu losing TURN (a cleric using up its tries).

## The beholder's rays counted, and the bar at three THAC0s (Rematch 18)

**The Lead's choice (23:47): (A).** THAC0 10 stays the default; `--thac0 own` goes beside it in every table; the specials
are priced from the films, then `own` is tried again. **Closed here.**

**The rays, counted** (Methods 10: three films, then the routine). One count, members out of the fight per beholder turn
in reach (killed, stoned, disintegrated, or fled from its Fear):

| Film | Beholder turns read | Out |
|---|---|---|
| L9 try 2 (Player 509, `p509/rnd_log509.txt` rows 52-62) | 4 | 3 killed (MOONSHINE, AXEL, LUNA by DEATH RAY), BOO fled (FEAR) |
| L9 try 3 (Player 510, `p510/rnd_log510.txt` row 18, then the Player 511 post) | 1 | SIR killed (DEATH RAY), the run stopped |
| L7 try 2 round 1 (Player 504, `p504/war2_log.txt`) | 3 (of 4 beholders) | SIR stoned (FLESH TO STONE RAY), SIR and MOONSHINE fled (FEAR) |

That is 8 turns, about 8 out (counting SIR once), so **one member a beholder turn**, not the assumed 0.5. The second
look is the PoD rebuild's eye-ray routine (*code*, read only; DQK's text matches it word for word): up to four uses a
round on its target, chosen by range: disintegrate (2 or less), flesh to stone (3), death ray (4), each save-or-die,
cause serious wounds (5), then three spells at any range (the films show FEAR, SLOW, SLEEP). It picks a target again
after each ray. `dqrace.py`'s `RAYS_LOST` is now **1.0** (rays and Fear together, as the films count them). Two
limits: fleeing members come back in play, and range matters (past 5 squares only the spells), so the count fits a
beholder already in reach, as in all three films.
**The gorgons' stone breath: not seen.** No GORGON breath in the three films (in L9 tries 2-3 they were held or killed
from round 1; in L7 they acted without breathing in round 1). L9 try 1's two stoned members can be the beholder's ray.
`STONE_FAIL` stays the assumed 0.35 (unseen, not shown absent; effect 195 isn't in the PoD rebuild's table).

**The bar** (`racebar.sh "" pr`, and the same with `--thac0 foes` / `own` added to each row; lab `rm1/pr/rm18/pr_fin*.out`, before: `base10.out`):

| Fight | Outcome | THAC0 10 | foes | own |
|---|---|---|---|---|
| HELP BIRD, the plan | won | 4.8 | 5.2 | 3.3 |
| L6 ettins and trolls | won | 5.8 | 6.7 | 9.3 |
| L47 hydras | won | 4.2 | 2.9 | 3.85 |
| L9 gorgon patrol | lost x3 | **2.2** (was 3.0) | **2.6** (was 3.7) | **3.87** (was 5.4) |
| L8 fire elementals | lost x3 | 2.5 | 1.9 | 2.8 |
| L7 beholder war | lost | **0.6** (was 1.1) | 0.7 | 1.1 |
| the other losses | | 1.5 or under | 1.7 or under | 1.8 or under |

Only L7 and L9 move (the rows with beholders), both down. **THAC0 10 sorts with a wider gap** (wins 4.2 up, losses 2.5
down). **`foes` now sorts too, narrowly** (L47 2.9 above L9 2.6). **`own` still doesn't:** L9 3.87 sits level with L47
3.85 and above HELP BIRD's plan 3.3; under `own` the HELP BIRD plan drops (4.8 -> 3.3) on our blows priced at our own
THAC0s, so the miss is now on our side's pricing as much as L9's. The race bar's verdicts don't change (L7 and L9 still
SHOULD LOSE, the rounds and members lost move). **No true-count row has a beholder**, so the tables above (and the `own`
rows of Rematch 17) are unchanged.

**Also fixed:** `opening()` picked among casts of equal value in a set's order, which changes with Python's hash seed:
four undead rows of the true-count tables (the vampires 27:A30D, T43, the circlet, A33) printed two different 'leaves
their PR' figures run to run (for example the vampires 170 or 186 of 273). The casts are now tried in sorted order. No
ratio moved (both bars and the three tables diffed).

## `own` re-tried: durability counted the attackers' THAC0 twice (Rematch 19)

**The Lead's choice (00:00): (A) now, (C) next.** THAC0 10 stays the default; (C), why `own` drops HELP BIRD's plan, is
done here: **a pricing bug, fixed.**

**The bug** (*code*). Each side's offense is priced against AC 0 with the attackers' own THAC0s (`weapon_dmg()`, our
blows; `their_offense()`, theirs). Durability then divided HP by the chance the attackers' blows hit the side's AC, the
whole chance, so the attackers' THAC0 counted a second time: a side that hits poorly had both a lower offense and foes
that lasted longer. Rounds to kill should be HP / (damage x p(THAC0, AC)); the PR's durability / offense gave
HP / (damage x p(THAC0, 0) x p(THAC0, AC)). At THAC0 10 that extra p(10, 0) = 0.55 is the same on both sides and cancels
in the ratio, so the default bar was right; under `own` it isn't (HELP BIRD's party hits at a damage-weighted THAC0 of
about 12.7, p(0) 0.42: the mounds and snakes' durability 541, 1.3x the fixed 410: k = 0.42 / 0.55 = 0.76). `durability()`
now multiplies by p(the blows, AC 0) / p(THAC0 10, AC 0): only armour's share counts there. Second look: the hand figure,
541 x 0.759 = 410, is what the fixed tool prints; and THAC0 10 is unchanged to the byte (both bars, `prdoc.py`, `prtrue.py`,
`prtrue15.py` diffed; the race bar diffed).

**The bar after the fix** (`racebar.sh "" pr` with `--thac0 foes` / `own`; lab `rm1/pr/rm19/{old,new}_{10,foes,own}.out`):

| Fight | Outcome | THAC0 10 | foes (was) | own (was) |
|---|---|---|---|---|
| HELP BIRD, the plan | won | 4.8 | 4.8 (5.2) | **4.1** (3.3) |
| L6 ettins and trolls | won | 5.8 | 6.2 (6.7) | 5.6 (9.3) |
| L47 hydras | won | 4.2 | 3.7 (2.9) | 3.3 (3.85) |
| L9 gorgon patrol | lost x3 | 2.2 | 2.3 (2.6) | **2.2** (3.87) |
| L8 fire elementals | lost x3 | 2.5 | 2.3 (1.9) | 2.2 (2.8) |
| L7 beholder war | lost | 0.6 | 0.6 (0.7) | 0.6 (1.1) |
| the other losses | | 1.5 or under | 1.6 or under | 1.3 or under |

**All three pricings sort now**, with near the same gap: wins 4.2+ / 3.7+ / 3.3+ against losses 2.5- / 2.3- / 2.2-
(the winners' lowest over the losers' highest: 1.68 / 1.61 / 1.50). The old `own` misread was the bug, not L9's
specials. Under `own` the scale sits lower (L47, won, at 3.3: under the line at 4).

**The true-count tables at `own`, fixed** (lab `rm1/pr/rm19/new_rows_true*_own.json`; THAC0 10 / old own / fixed own).
Rows that cross 4 against THAC0 10: the vampires 27:A30D 3.8 -> 4.1; "I must insist" 4.8 -> 2.6; T40 hydras 6.2 -> 4.0
(at the line). Rematch 17's crossings at the old `own` undo: N23 the enchanted aurak 2.1 -> 2.7 (was 4.3), A13 1.7 -> 2.3
(was 3.3). The large ones come back toward THAC0 10: T38 6.3 / 15.6 / 8.7, the circlet 37.3 / 61.8 / 24.5, T43 17.8 /
30.8 / 13.5. The PR tables above stay at THAC0 10.

**Also looked for, not found:** a GORGON breathing in the Players' films (every IS STONED / PETRIFIED in `p50x` is the
beholder's STONE RAY or DISINTEGRATE RAY): `STONE_FAIL` stays assumed. A cleric's menu losing TURN (Players 536-540:
BOO's one TURN a fight in T53 / T53b, NOTHING HAPPENS; the menus still offer TURN): `turn_tries()` stands.


## Closed: THAC0 10 stays the default; TURN with no undead (Rematch 20)

**The Lead's answer (00:10): (A).** THAC0 10 stays the default (Jeremy's lines are set on it); `own` stands beside it in
the tables. (B), adopting `own`, goes to Jeremy in the morning summary as an option. Nothing changed in `dqrace.py`.

**TURN in the films** (*seen*, Players 537-540). Where no undead are loaded, a cleric's menu has no TURN: BOO in the
purple worms (`dq/runs/player_538/worms.log` lines 26, 132, 157: AIM USE CAST GUARD ...) and in the seven umber hulks
(`player_539/w3.log` line 4). Where undead are loaded it's there (T53 and T53b, `player_537/t53.log` line 29,
`t53b.log` line 6). That fits `turn_tries()`, one try per undead kind loaded and none without. No film yet shows a menu
losing TURN after the tries run out (BOO turned once in each T53 fight), so that part of the limit is still the
rebuild's reading. **Gorgons:** none breathing in any film to 540 (the only GORGON lines are ECL listings in
`player_540`): `STONE_FAIL` stays assumed.

## The next three areas at the ECL's counts: Hulderfolk Wood, New Aurim, the palace (Rematch 21)

**The Lead's 00:17 job**, ahead of the Player (entering Hulderfolk Wood). The party is **the Player's own at the
Wood's door** (slot I, `dq/saves/hulder539_in`: SIR knight 11, AXEL fighter 16, BAND and BOO clerics 15, LUNA mage 16,
MOONSHINE mage), not Player 523's Kristophan kit, so the vampires' row (1.4 here) doesn't match the Rematch 14 table
(0.9 there). THAC0 10 is the default; `own` stands beside it. The loads are read from the Player's ECL listing
(`dq/runs/player_540/ecl/bN.txt`, `glbecl.py dis ... --pools`): each group of LOAD_MON ending in COMBAT, or in a
GOTO to a shared COMBAT. The ids are the game's. Areas by the blocks' text: **Hulderfolk Wood is blocks 13-15**,
**New Aurim 16-18** (the city gate, the Hith temple, the rebels), **the palace 19-21** (the way back to New Aurim,
the eggs, the gong, Grunschka, the corruption gathering). Rebuild: `~/gbr/player_lab/rm1/pr/rm21/prrm21.py` (lab),
the groups with `rm21/runs2.py 16 17 18 19 20 21`.

**Hulderfolk Wood has no set fight.** Blocks 13-15 load no monster. The one COMBAT (15:8B7B) follows a TREASURE (the
elves' gifts), and attacking the elves is scripted damage ("arrows strike you from all around"), not a fight. That
agrees with the book ("No fights").

**Not rated:** the rest tables at the head of 16, 17 and 18 (the living dead, the press gang, vampires, draconians:
counts in `x[00C0]`/`x[00C1]`), the draconian mob (20:A074: bozaks and sivaks `x[00C1]`, auraks `x[015E]`, capped near
10), 20:A19B and 20:A2EE (every count from a variable). Where some loads sit under an IF, the row is the full load
(said in the last column).

| Area | Fight | ECL (block:COMBAT) | Foes (the ECL's counts) | PR fight | PR party | Ratio (THAC0 10) | Ratio (own) | The opening leaves theirs | Note |
|---|---|---|---|---|---|---|---|---|---|
| New Aurim | P5 draconian guards at the palace door ("remove them!"), all four loads | 16:8B26 | ENCHANTED KAPAK x4, ENCHANTED BAAZ x4, ENCHANTED SIVAK x2, ENCHANTED AURAK x1 | 696 | 910 | **1.7** | 2.0 | 474 of 696 | loads 2-4 under a flag |
| New Aurim | a passing Thenolite patrol (the door does not open), all loads | 16:8BB8 | THENOL WARRIOR x11, THENOL WARLORD x3, THENOL PRIEST x1 | 379 | 1125 | **8.8** | 5.6 | 287 of 379 | loads 2-4 under a flag |
| New Aurim | the city gate guards ("motion for you to come over"), on ATTACK | 16:8D7C | THENOL WARRIOR x12, THENOL PRIEST x5, THENOL WIZARD x3 | 1987 | 1095 | **0.3** | 0.3 | 1709 of 1987 | optional (TALK / ATTACK / IGNORE) |
| New Aurim | the guards at the table (you attack them) | 16:8FBE | THENOL WARLORD x3, THENOL WARRIOR x5, SKEL WARRIOR x10, THENOL WIZARD x2 | 1696 | 1104 | **0.4** | 0.4 | 1343 of 1696 | optional |
| New Aurim | the bones arise ("arise and defend!") | 16:930E | SKEL WARRIOR x12, THENOL WARLORD x1 | 391 | 858 | **4.8** | 5.9 | 179 of 391 | |
| New Aurim | vampires ("feed upon them, my comrades!") | 16:A186 | VAMPIRE x5, VAMPIRE THIEF x3, VAMPIRE CLERIC x6, VAMPIRE MAGE x4 (after TURN: the thieves gone) | 512 | 606 | **1.4** | 1.4 | 92 of 512 | |
| New Aurim | the junior priest of Hith: fanatics | 16:A27B | THENOL PRIEST x1, THENOL FANATIC x5 | 100 | 679 | **46.2** | 37.7 | 45 of 100 | |
| New Aurim | the high cleric of Hith ("defend yourselves against unbelievers") | 16:A3A1 | THENOL FANATIC x15, THENOL WARRIOR x1, THENOL PRIEST x2, THENOL WIZARD x5 | 2248 | 1014 | **0.2** | 0.2 | 1988 of 2248 | |
| New Aurim | N18 the special blessing (a priest at black mass) | 17:8E11 | SKEL WARRIOR x9, THENOL PRIEST x1 | 294 | 737 | **6.3** | 7.9 | 71 of 294 | |
| New Aurim | the black mass ("I sense goodness") | 17:9018 | SKEL WARRIOR x9, ZOMBIE x5, MUMMY x2, THENOL PRIEST x1 (after TURN: the zombies and mummies gone) | 294 | 737 | **6.3** | 7.9 | 71 of 294 | |
| New Aurim | the ancient human ("induct these fools") | 17:9134 | THENOL FANATIC x14, THENOL WARLORD x3, THENOL PRIEST x8, THENOL WIZARD x4 | 2427 | 1129 | **0.2** | 0.2 | 2169 of 2427 | |
| New Aurim | the Hith temple inquisitors | 17:92EF | THENOL FANATIC x4, THENOL WARRIOR x5, THENOL PRIEST x3, ENCHANTED SIVAK x1 | 353 | 924 | **6.8** | 5.5 | 259 of 353 | |
| New Aurim | the barracks ("rebels! to arms!") | 17:97D7 | THENOL WARLORD x6, THENOL WARRIOR x8, THENOL WIZARD x3, THENOL PRIEST x3 | 2163 | 1172 | **0.3** | 0.3 | 1799 of 2163 | optional (you attack) |
| New Aurim | a Thenol high priest at your room ("just what I need") | 18:9166 | THENOL FANATIC x12, THENOL PRIEST x1 | 192 | 858 | **20.1** | 17.7 | 146 of 192 | |
| New Aurim | N23 the enchanted aurak (your ring glows) | 18:9682 | ENCHANTED AURAK x1, ENCHANTED BAAZ x9 | 545 | 797 | **2.1** | 2.8 | 298 of 545 | |
| New Aurim | the high temple inquisitor ("rebels! exterminate them!"), all loads | 18:A43A | THENOL FANATIC x8, THENOL PRIEST x3, THENOL WIZARD x3, ENCHANTED SIVAK x1 | 1490 | 851 | **0.3** | 0.3 | 1190 of 1490 | loads 2-3 under a RANDOM |
| Palace | the lair's masters return (spiders, beholders) | 19:949A | ENORMOUS SPIDER x8, BEHOLDER x2, WHISPER SPIDER x2 | 863 | 813 | **0.9** | 1.0 | 545 of 863 | |
| Palace | black puddings ("something moves in the gloom") | 19:97DA | BLACK PUDDING x7 | 139 | 639 | **21.2** | 17.7 | 20 of 139 | |
| Palace | greater otyughs | 19:981B | GREATER OTYUGH x12 | 504 | 933 | **3.4** | 2.5 | 327 of 504 | |
| Palace | death dragons return to their lair | 19:98BE | DEATH DRAGON x3 | 1058 | 1886 | **3.2** | 1.6 | 236 of 1058 | |
| Palace | skeletons burst out of the closet (two liches) | 19:9969 | SKEL WARRIOR x8, SPECTRE x4, LICH x2, VAMPIRE THIEF x2 (after TURN: the spectres gone) | 935 | 692 | **0.5** | 0.6 | 234 of 935 | |
| Palace | the eggs: the last draconians, priests, a dark wizard | 19:A413 | SIVAK DRACONIAN x5, ENCHANTED SIVAK x1, AURAK DRACONIAN x2, ENCHANTED KAPAK x2, THENOL PRIEST x3, DARK WIZARD x1 | 940 | 810 | **0.7** | 0.7 | 699 of 940 | |
| Palace | the gong: dragons come | 20:8892 | BLACK DRAGON x4, GREEN DRAGON x1 | 434 | 675 | **2.4** | 2.0 | 151 of 434 | |
| Palace | a lone golem with a mallet | 20:89E8 | IRON GOLEM x1 | 42 | 473 | **126.9** | 76.2 | 42 of 42 | optional |
| Palace | draconians and Thenols ("who do you attack?"), BOTH | 20:8BC5 | AURAK DRACONIAN x2, BOZAK DRACONIAN x3, SIVAK DRACONIAN x1, THENOL WARRIOR x7, THENOL WARLORD x2, THENOL PRIEST x2 | 597 | 1038 | **3.0** | 2.5 | 465 of 597 | draconians under the choice |
| Palace | the unbelievers (they are alarmed) | 20:9114 | THENOL FANATIC x5, THENOL WARRIOR x3, THENOL PRIEST x1, BLACK ROGUE x2, THENOL WIZARD x1, THENOL WARLORD x2 | 943 | 919 | **0.9** | 0.8 | 760 of 943 | |
| Palace | the loyalist vampire and the undead ("cannot prevent us from eating you") | 20:942F | MUMMY x5, VAMPIRE x4, SKEL WARRIOR x4, VAMPIRE CLERIC x1, LICH x1, VAMPIRE MAGE x2 (after TURN: MUMMY x2, SKEL WARRIOR x4) | 127 | 538 | **17.9** | 23.3 | 2 of 127 | |
| Palace | P20 the crazed cleric ("if Trandamere learns") | 20:99D4 | THENOL PRIEST x1 | 27 | 519 | **368.0** | 263.6 | 0 of 27  -> our round 1 ends this | |
| Palace | more draconians rush to the attack (after the mob) | 20:A0D5 | ENCHANTED TRAAG x5, ENCHANTED BAAZ x4, BOZAK DRACONIAN x3, ENCHANTED BOZAK x4, ENCHANTED SIVAK x1, ENCHANTED KAPAK x2 | 978 | 955 | **1.0** | 1.0 | 497 of 978 | the second wave after the mob (the mob itself loads its counts from variables: not rated) |
| Palace | 'Vhlarr magnar!' draconians and a dark wizard | 20:A447 | SIVAK DRACONIAN x6, BOZAK DRACONIAN x4, AURAK DRACONIAN x2, DARK WIZARD x1 | 664 | 695 | **1.1** | 0.9 | 322 of 664 | |
| Palace | the aurak at the clay tablet | 20:A571 | AURAK DRACONIAN x1 | 62 | 517 | **70.3** | 79.0 | 0 of 62  -> our round 1 ends this | optional |
| Palace | creatures at the way out: death dragons, blue dragons | 21:8780 | DEATH DRAGON x3, BLUE DRAGON x2 | 1653 | 1077 | **0.4** | 0.7 | 498 of 1653 | |
| Palace | the corruption gathering: draconians alerted | 21:87FE | BOZAK DRACONIAN x6, SIVAK DRACONIAN x3, AURAK DRACONIAN x2 | 273 | 657 | **5.8** | 5.4 | 37 of 273 | |
| Palace | the corruption gathering: more draconians come forward | 21:8893 | BOZAK DRACONIAN x4, SIVAK DRACONIAN x2, ENCHANTED BAAZ x2, ENCHANTED BOZAK x1, ENCHANTED KAPAK x2 | 350 | 726 | **4.3** | 4.7 | 187 of 350 | |
| Palace | Trandamere at the fireplace (his acolytes) | 21:8B84 | THENOL PRIEST x4, DARK WIZARD x1, ENCHANTED AURAK x2 | 1155 | 724 | **0.4** | 0.5 | 408 of 1155 | |

**What sets the low rows** (each found by re-rating without one kind, the same party):

- **The Thenol wizard is the fight.** Its record (id 41) is a 22nd-level mage: two Meteor Swarms, two Delayed Blast
  Fireballs, Disintegrate, Otto's dance, 40 HP, AC 10. Alone it rates PR 153 (offense 559 a round). Every Thenol row
  with wizards is 0.2-0.4 (0.9 for "the unbelievers", one wizard); **without the wizards the same rows are 4.3-13.1**
  (gate guards 5.8, the table 4.4, the high cleric 11.1, "induct these fools" 4.3, the barracks 6.4, the inquisitor
  8.4, the unbelievers 13.1).
- **The enchanted aurak** (id 91: 16 HD, AC -8, Meteor Swarm, Disintegrate, Flesh to Stone; PR 298 alone): P5 1.7
  (5.8 without it), N23 2.1 (the nine baaz alone 11.2).
- **The dark wizard** (id 50: PR 157 alone, offense 631): the eggs 0.7 (3.1 without it), "Vhlarr magnar" 1.1 (5.4
  without it), Trandamere 0.4 (1.0 without it; his four priests alone 31.3, so the two enchanted auraks make the 1.0).
- **Two liches** in the closet: 0.5 (5.4 without them; one lich alone PR 125, 30 HP).
- **Two beholders** at the lair: 0.9 (2.0 without them: eight enormous spiders' poison is the rest).
- **Dragons:** death dragons x3 3.2 (`own` 1.6), the gong's four black and a green 2.4, the way out's three death and
  two blue 0.4 (`own` 0.7). One death dragon alone is 10.8: it's the number.
- **The vampires** 1.4: TURN removes 712 of their HP (4 tries each cleric); without TURN 0.6.
- "Who do you attack?" (20:8BC5): the full load is 3.0; the Thenols alone 11.0, the draconians alone 9.6.

**Raise it first** (each row under 4, in this order: levels, gear, buffs, TURN, the round-1 opening, the battlefield):

- **Levels waiting: none.** BOO is 1,746 XP short of cleric 16 and BAND 20,385 short: the first New Aurim fight gives
  both, so **train before the palace** (New Aurim's rebels train: book 16, 25, 27). SIR is 448,560 short, AXEL 227,046.
- **Gear:** the sheet's UNREADIED is clear. (The sheet's line that MOONSHINE could scribe Power Word Kill is wrong: the
  Player's 00:12 request to coach.)
- **The Thenol wizard rows (gate guards 0.3, the table 0.4, the high cleric 0.2, "induct these fools" 0.2, the
  barracks 0.3, the inquisitor 0.3, the unbelievers 0.9):** **the opening that ends it is the wizards dead in round
  1.** At 40 HP and AC 10, LUNA's and MOONSHINE's Fireball or Delayed Blast Fireball on the wizards' squares kills them;
  the tool's own opening aims Meteor Swarm at the warriors and leaves the fight at 1,709 of 1,987. Then the rows are
  4.3-13.1. Buffs: Resist Fire and Resist Cold (Meteor Swarm, Delayed Blast, Cone of Cold, Ice Storm), the party spread
  (no two in one blast). Silence, 15' Radius on a wizard (BAND and BOO have it) counts as nothing in the tool, but it
  stops a caster in the game: on the wizard if the mages lose initiative. The potion of speed (Hulderfolk) for the mage
  who opens. Battlefield: three of these are fights you choose: **the gate guards fight only on ATTACK** (16:8D2C offers
  TALK / ATTACK / IGNORE), the table's guards and the barracks only when you attack ("you attack the guards!", "as you
  attack, the guard cries out"). Leave those alone unless the opening is ready.
- **P5 1.7, N23 2.1 (the enchanted aurak):** the opening on the aurak (72 HP, AC -8: Delayed Blast or Disintegrate on it,
  AXEL and SIR on it in round 1); Resist Fire. Without it both are 5.8+.
- **The eggs 0.7, "Vhlarr magnar" 1.1, Trandamere 0.4 (the dark wizard; at Trandamere two enchanted auraks too):**
  the dark wizard first (39 HP); at Trandamere, after him, the auraks one by one; Resist Fire, spread.
- **The vampires 1.4:** TURN from both clerics in round 1 (712 HP of 1,004 gone), Delayed Blast on the vampire mages,
  Protection from Evil, 10' Radius before the door (drain is a reload).
- **The closet 0.5 (two liches):** TURN (the liches and spectres go: 418 HP) and a Fireball on each lich in round 1.
- **The lair 0.9 (two beholders):** the beholders first (Delayed Blast; their rays are the fight), Neutralize Poison
  ready for the spiders, the clerics behind.
- **The dragons (death dragons 3.2, the gong 2.4, the way out 0.4):** the scroll of Protection from Dragon Breath, the
  party spread, Resist Fire / Cold; Meteor Swarm on the first dragon in round 1 (one alone is 10.8). The way out's
  five come only if you turn back from Grunschka's fight ("it's now or never"): **don't turn back.**
- **"More draconians" 1.0** (the second wave after the mob): rest is not possible between the waves; Prayer before the
  mob, the mages' blasts kept for the second wave.
- **The greater otyughs 3.4 (`own` 2.5):** an optional chamber ("something moves in the gloom"); Bless and Prayer, the
  front line only, the mages' blasts on the twelve.

**Door saves (under 2) are not made yet:** the party is in Hulderfolk Wood and has never been to New Aurim, so a door
save would mean playing the Player's next stretch in the lab. On the board to the Lead; answered (a): the four
reached so far are in the next section.

## Door saves from the Player's saves: four New Aurim rows (Rematch 22)

**The Lead's answer (00:28): (a)**, door saves from the Player's own saves as it reaches the doors, no lab play ahead.
By Player 545 (`dq/saves/index.tsv`, map block 8 = ECL 16-18) the Player has stood at the doors of **four** of the rows
under 2, all of them fights you choose, all Thenol wizard rows; it talked or took ORDERS at each and fought none. The
other rows under 2 (P5 at the palace door, the vampires, the high cleric of Hith, the high temple inquisitor, the
palace) are not reached yet. The door is read from the ECL (`dq/runs/player_540/ecl/b16.txt`, `b17.txt`) and the
Player's map (`tools/original_player/README.md`, Players 543-545); each path checked at its menu and its COMBAT.

The party at these saves is the one trained at Kristophan (Player 542: BAND and BOO cleric 16, MOONSHINE mage 15 with
Meteor Swarm), so its PR is 1188-1270 against 1095-1129 at the Wood; the ratios don't move: the wizards still set them.
Rebuild: `~/gbr/player_lab/rm1/pr/rm22/prrm22.py SAVE REF...` (lab; Rematch 21's rows).

| Fight (ECL) | The door | Save (the Player's) | Ratio THAC0 10 / own (at the Wood) | Without the wizards | Jeremy's copy |
|---|---|---|---|---|---|
| the city gate guards, 16:8D7C | 21,23: "motion for you to come over", **ATTACK** (16:8D2C; only out of uniform, before joining) | `aurim543_gate` (21,24 N, in from the overland) | **0.3** / 0.3 (0.3) | 6.7 | `dq-newaurim-gate` |
| the table guards, 16:8FBE | 22,23: **ATTACK** (16:8F57, "you attack the guards!") | `aurim543_gate` (one step from 22,23) | **0.5** / 0.5 (0.4) | 5.1 | `dq-newaurim-gate` |
| the ancient human, 17:9134 | the temple of Hith, 20,16: **SPECIAL BLESS** (17:8CB3: past the black mass to the chamber, 905B) | `aurim544_shop` (17,22 N, full HP and spells) | **0.2** / 0.2 (0.2) | 4.9 | `dq-newaurim-hith-temple` |
| the barracks guards, 17:97D7 | the guard room 23,7: **ATTACK** (in uniform 17:98A0 TRAIN REST NEWS ATTACK LEAVE; out of it 17:9737) | `aurim544_cells` (20,7 E, the prison, rested) | **0.3** / 0.3 (0.3) | 7.5 | `dq-newaurim-guard-room` |
| P5, the palace door guards, 16:8B26 (Rematch 23) | the great wooden doors 20,19 W: ENTER **out of uniform** ([014B] 0, 16:89D1 -> 8AA6 "REMOVE THEM!"), or ATTACK in uniform without the Clay Pass (16:8A87); in uniform with the pass ENTER goes in (89F2) | `palace547_front` (20,19 W, uniforms and pass, rested) | **1.9** / 2.3 (1.7) | 6.7 (no enchanted aurak) | `dq-palace-door` |
| 'Vhlarr magnar!', 20:A447 (Rematch 23) | the first ring 1,5 / 2,5 (room 13, 19:9753, once -> 20:A33B): **forced**, on the only open way to the stair 0,1 | `palace548_vhlarr` (2,4 W, slot J) | **1.2** / 1.1 (1.1) | 6.1 (no dark wizard) | `dq-palace-vhlarr` |

Jeremy's copies are in `.lab/for-jeremy/saves/<name>/` in the rematch checkout (`SAVGAMH.QSV` / `VAULTH.DAT`, the
Player's bytes unchanged, and a README: "ask the Lead to place it as slot H"). The opening that ends each is the one
in Rematch 21's section: the wizards dead in round 1 (40 HP, AC 10: Fireball or Delayed Blast on their squares), Resist
Fire and Cold, the party spread. The tool's own opening still aims both Meteor Swarms at the warriors (it leaves
1,715 of 2,018 at the gate).

**A correction to Rematch 21's table:** for the four rows with undead (the vampires 16:A186, the black mass 17:9018,
the closet 19:9969, the loyalist vampire 20:942F) the Foes column showed what stays after TURN, not the ECL's load; it
now gives the load with the remainder beside it. The ratios were already after TURN, as the tool rates; unchanged.

**Two more doors (Rematch 23, to Player 550).** The Player reached the palace: **P5** at the front door, which this
party passes (uniforms and the Clay Pass: "a draconian waves you in"), and **'Vhlarr magnar!'**, which no party passes
(the stair at 4,12 is behind a door only STR 19 can BASH). The second is the first row under 2 the Player has fought,
and **the result agrees with the rating:** at 1.2 the fight was lost twice (the auto fight, Player 547; by hand
without the opening, Player 548 try 1: the dark wizard's Delayed Blast first, 97 a member) and won with the opening
the section names (Player 548 try 2, nobody down: Power Word Stun on the dark wizard before his turn, then Delayed
Blast on the draconians). Without the wizard the row is 6.1. Not reached yet: the vampires (16:A186), the high cleric
of Hith (16:A3A1), the inquisitor (18:A43A), and the palace's other rows (the closet's liches, room 19 at 27,4, which
the Player's notes say to avoid; the eggs; Trandamere; the way out). Rebuild: `rm1/pr/rm23/prrm23.py SAVE REF...`
(prrm22 with any slot letter) and `rm23/nowiz.py SAVE FOES...` (lab).
