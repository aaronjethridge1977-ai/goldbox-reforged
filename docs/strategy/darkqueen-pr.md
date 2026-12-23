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
| L9 gorgon patrol | 3.0 | lost 3 times |
| L8 fire elementals (`--area 1`) | 2.5 | lost 3 times |
| HELP BIRD, melee only | 1.5 | lost 9 times |
| L10 iron golems | 1.3 | lost twice |
| L3 web | 1.2 | lost twice |
| L7 beholder war | 1.1 | lost |
| L3 camp horde | 1.0 | lost twice |
| L42 2nd Deep horde | 0.6 | lost twice (won by plan 6) |

**Every won fight rated 4.2 or more; every lost one 3.0 or less.** The Lead's hand figures agree: HELP BIRD's fight
88 (here 88), the door party 182 (here 179, ratio 4.2 against 4.3). By these eleven, with the Players' tools,
"comfortable" (2-4) was not enough: **read under 4 as "raise it first"** until a human result says otherwise (L8 and
L9 were lost partly to the tools: no cures on others in a fight, fighters on GUARD; the beholder's and gorgons' specials
are assumptions: `RAYS_LOST`, `STONE_FAIL`).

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
variables (`x[00C4]`); and **ids 82-94 don't read as dqmon's names in these loads** (block 37, 8E35: "the large gnomes ...
transform into draconians" loads 88-91, which dqmon names greater disir, disir, minotaur champ, Captain Daenor; block 23's
arena loads 94, "TASSLEHOFF"): the high records are swapped per area (open: read where the game loads MONCHA's records
for a fight before rating any row with ids over 81).

**The battlefield** (after a loss, from the reports): set `--area` from the room (1 where they pack onto our front
row, as L8; `--no-area` where they mix with us, as the web and the horde) and `--field "TEXT"` for the plain note
("move slow, stick together, protect the NPC"). The PR doesn't see surprise (the web) or sight lines (the beholders).
