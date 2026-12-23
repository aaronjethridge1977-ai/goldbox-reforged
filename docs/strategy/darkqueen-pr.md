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

**The counts are assumed** (the Cluebook names the foes, not how many; the ECL's monster loads are not decoded for
these blocks): each row gives the ratio at the count shown, and **how far the count can grow** (x the row's counts)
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

**The battlefield** (after a loss, from the reports): set `--area` from the room (1 where they pack onto our front
row, as L8; `--no-area` where they mix with us, as the web and the horde) and `--field "TEXT"` for the plain note
("move slow, stick together, protect the NPC"). The PR doesn't see surprise (the web) or sight lines (the beholders).
