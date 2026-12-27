# Pool of Radiance strategy

Pool of Radiance's route, hard fights, Pool-only rules and treasure, for players. General tactics are in the Gold Box
Players' Guide (`docs/playbook.md`); its tags (*seen*, *code*, *book*, *players*, *Jeremy*, **unconfirmed**) apply
here. Rewritten by Gold Box Guide 1 (2026-11-20) with Jeremy, section by section (section 2's route rebuilt on Jeremy's
tiered route by Gold Box Guide 15, 2026-11-28): sections 1-6 are done (section 3 in
part; the rest of the old hard-fight notes are parked below for review). New lessons go in the Inbox at the end; the
Lead folds them in daily.

## 1. The party

**Jeremy's standing rules for every party (2026-12-13, through the Lead; the playbook's method 4, 8, 12-14):** all six
abilities at the race and class maximum from the start (creation or save edit; check what the game recalculates);
train at every hall until it says "not enough experience" (nobody leaves purple); spend the spells when a rest
follows; the whole spell list against the foe sheet and a strategy chosen (doctrine S) before every set fight; fail
fast (first death; up to 5 round-1 restarts with new seeds); Haste only when absolutely necessary.

- **The guide's example party** (Jeremy, 2026-11-20): human fighter, dwarf fighter/thief, two human clerics, elf
  fighter/magic-user, human magic-user (guide section 1).
- **The comparison party** the Player lane uses for the Stage 1 match: ARN (fighter), BRAM (fighter), CEDRIC (cleric),
  ELWEN (cleric/fighter/magic-user), LIRA (fighter/magic-user), DORN (fighter/thief); the NPC DIRTEN in early fights.
  Its levels below are what it had, not what we recommend.
- **The cluebook's one marker:** a party that can clear the Slums' troll-and-ogre room can handle the rest. *book*
- **Races:** humans can't multi-class in Pool, so let humans be the single-class characters and demi-humans the
  multi-classes; a half-elf cleric stops at level 5. *book* (Cluebook, Manual) + *Jeremy*
- **Creating a party: no racial ability adjustments, and a young character loses 1 WIS.** The original's roll never adds
  the race's adjustments (a dwarf gets no CON +1, an elf no DEX +1: GAME.OVR 0x1ABB5 tests a loop counter, not the race;
  bug 20), and Wisdom loses 1 at or below the race's first age mark (a human of 20 or less; dwarves 50, elves 175,
  half-elves 40, halflings 33, gnomes 90). Ability rolls are the best of six 3d6 each, so a reroll (NO at KEEP THIS
  CHARACTER?) is cheap. MODIFY can still set every ability within the race's and class's limits before the character's
  first experience. *code* (main chat 100, checks 344-350)

## 2. The route

The walkthroughs agree on the shape: New Phlan and the Slums first, then the council's commissions, the graveyard late,
Stojanow Gate and Valjevo Castle last. *players* ([GameBanshee](https://gamebanshee.com/poolofradiance/walkthrough/gameplaytips.php))
The game isn't a straight line: take what you can and come back (guide section 4).

**The Player's route is the tiered route** (*Jeremy*, approved 2026-11-28 10:09; built by Gold Box Guide 14 from his
finished run, 2026-11-22 to 11-28, 0.1.6-0.1.8, party F/F/C/C/MU/MU, all single-class, which won the finale). **Each
tier is entered at the experience (each member, single-class) that unlocks its spells**, by the AD&D table (his 82k end
save is F7/C6/MU6): 5,000 F3/C4/MU3 (Stinking Cloud, Hold Person); 13,000 F4/C5/MU4; 22,500 F5/C5/MU5 (Fireball);
40,000 the F6, C6 and MU6 caps; 70,000 F7; F8 (125,000) is out of reach (his fighters ended at ~82k). Play the tiers in
order, and the places in a tier in the order given (rule 3, 12:44: Player 57 lost Sokal Keep's army 8 of 8 by playing
out of order). Party A's multi-classes (playbook section 1) reach these spell levels later than the single-classes the
thresholds are written for: train by the casters' levels, not the fighters'.

| Tier | Enter at (XP each) | Places, in order (area) | Levels it was won at |
|---|---|---|---|
| 0 | start | New Phlan: shop (by day), inn, memorize; hire the CURATE at the halls' street (3:0, 3:11) | 1 |
| 1 | 0, to ~5,000 | The Slums but the troll room (2:20); Kuto's Well (8:29); Mendor's Library, the book and the jar only (2:15); bands near the city for money; train | Jeremy: level 1 up; party A (Player 58): done, VOSS F3, MAREN C3, OSRIC C4, SYLVAR F2/MU2, TAVIN MU3, GRUM F1/T2, the CURATE C4 |
| 2 | ~5,000 (F3/C4/MU3), to ~13,000 | The Library's basilisk (brass mirrors) first; Podol Plaza with DISGUISE and the auction, one visit each (1:18) | Jeremy: trolls at F3/C4/MU3, with Stinking Cloud; party A: Podol done (no DISGUISE prompt or auction met) |
| 3 | ~13,000 (F4/C5/MU4), to ~25,000 | Cadorna's Textile House to Grishnak (4:2); Sokal Keep by boat, its army with Hold Person, Stinking Cloud, then Fireball (4:21); the Temple of Bane, Mace's 42-50 orcs with Fireball (1:24); **Kovel Mansion (3:14), moved here from tier 4 (Jeremy 2026-11-29 08:49, a trial: its ~22,800 in piles bridge tier 4's line; `poolrad-xp-route.md`)**; **then the Slums' troll room (2:20, 0,14), moved here from tier 2 (Jeremy 2026-11-29 08:57): once the magic-users reach MU5 (Fireball), with Stinking Cloud and the Slums' Wand of Magic Missiles (the kobold leader, 7-8,0-1); the Slums' reward doesn't need it (Player 67)** | Jeremy: Textile House, then Sokal Keep, then (after tier 4) Bane |
| 4 | ~25,000, to ~40,000 | Valhingen Graveyard, with a cleric 6 for the spectres' TURN (4:10) | Jeremy: the graveyard at about F6/C6/MU5 |
| 5 | ~40,000 (the caps) | Every City Hall commission first (3:8); then **one wilderness sweep from the WEST boat**: the Zhentil outpost (6:28, 3,32), the Buccaneers' base and fort (6:1, 12,31), the nomads (7:17, 25,11), Sorcerer's Island and the pyramid with the pumping-room slaves freed (7:22, 7:23), the ruined castle with the old lizard man before any tunnel (8:16, 37,8), the kobold caves, resting before the wyvern (8:13, 32,15); home from the east dock (35,29); City Hall once | Jeremy: the whole wilderness at F7/C6/MU6; the throne room won at the first try |
| 6 | the caps | Stojanow Gate, the towers by surprise (2:9); Valjevo Castle by the passwords route and Tyranthraxus (5:3-5:7) | Jeremy: F7 F7 C6 C6 MU6 MU6, the finale won at the first try (section 3) |

**Experience on the route** (*Jeremy*, 2026-11-29 08:17: treasure and commissions, not band fights; *code*:
`poolrad-treasure-xp.md`, `poolrad-hunting.md`). Each tier's treasure (finds and piles, the party's XP) and its City
Hall rewards (report each area as soon as it's cleared, before training):

| Tier | Treasure | City Hall rewards |
|---|---|---|
| 1 | ~36,000 (the Slums 19,700, Kuto's Well 8,400, the Library 8,000) | the Slums 2,700, Norris 1,250, the Library 1,250 |
| 2 | the Library's basilisk 2,000; Podol 0 | the auction 1,250, Podol 1,250 |
| 3 | ~54,500 (Kovel 22,800, the Textile House 14,900, Bane 13,200, Sokal Keep 3,650) | Sokal Keep 7,850, Cadorna's treasure 5,000, the Textile House 1,250, Kovel 1,150 |
| 4 | ~82,300 (the graveyard) | the graveyard 58,750 + its sword and scrolls |
| 5 | ~67,000 (the nomads 26,300, the kobold caves 18,100, the bands' finds 17,500, the castle 3,450, the pyramid 1,900) | the river 34,250, the Bivant heir 17,250, the lizard men 14,800, the outpost message 12,750, the kobolds 6,250, the nomads 5,900 |
| 6 | ~8,300 (Valjevo) | Stojanow Gate 22,000 |

The old-Phlan books add 2,500. Tier 1's treasure alone is ~5,100 a member for seven: tier 2's line. **Hunting** (a small
gap only): `poolrad-hunting.md`; loot rarely pays (only quicklings, centaurs, thri-kreen and driders carry gems); the
western wilderness band (6:25) pays best mid-game, the eastern (8:27) late; the city's bands run out.

**Check levels after every drainer fight before saving** (the drainers: the Library's spectre, the Textile House's
wights, the graveyard's undead; the last bullet below).

**Open (not checked; don't guess):** (1) whether City Hall gives the Buccaneer and Zhentil commissions early enough for
the sweep's order; (2) each area's experience total: the tiers' XP lines are set by spells and fight difficulty, not
counted per area, so whether a tier's places alone carry the party to the next line (or bands must make up the rest)
is not known; (3) where Podol's DISGUISE prompt and the auction start (Player 58 met neither; the Lead's 13:08 note
asks main for one ECL read).

**Jeremy's order, as he played it** (*Jeremy*, 2026-11-22 to 11-28; the tiers are built from it): New Phlan; the Slums
from level 1; Kuto's Well and a training trip; the Slums' trolls at F3/C4/MU3; Mendor's Library; Podol Plaza; the
Library's basilisk; Cadorna's Textile House to Grishnak; **Sokal Keep only then**; Podol's DISGUISE and the auction;
**the graveyard next, at about F6/C6/MU5**; Kovel Mansion; the Temple of Bane; **then the whole wilderness at
F7/C6/MU6**: the pyramid, the nomads, the kobold caves with the throne room (won first try), the ruined castle, City
Hall, the Buccaneers' base and fort, the Zhentil outpost, City Hall; Stojanow Gate; Valjevo and Tyranthraxus (won).
How it differs from the old order below: Sokal Keep after the city's dungeons, not third (the old order's party lost
its army 8 of 10 at level 2); the graveyard before the wilderness; the wilderness last, at the caps (the old order took
the kobold caves at 3-5 and lost the throne room every try).

**The old order, with the levels the comparison party had** (*seen*, kept as evidence: not the route; Jeremy,
2026-11-20: levels are a place to start, refined by the Player's feedback)

| # | Stretch (old order) | Area | Tier now | Levels the party had (outcome) |
|---|---|---|---|---|
| 1 | New Phlan: shop, inn, memorize | 3:0 | 0 | 1 |
| 2 | The Slums (the trolls and ogres at 0,14 last) | 2:20 | 1; trolls 2 | 1-2 (a 20-figure street fight destroyed level-1 parties); trolls and ogres at 3, won deathless |
| 3 | Sokal Keep by boat | 4:21 | 3 | 2: the big battle lost 8 of 10 (Player 34: 5 of 5 at F2/C2, multis 1); 3: 2 deathless wins in 8, and Player 34's win (multis still 1/1/1) |
| 4 | Kuto's Well (Norris the Gray) | 8:29 | 1 | 3: won deathless at the first try |
| 5 | Mendor's Library | 2:15 | 1; basilisk 2 | fighters and cleric 3, multis 1-2 (Player 34's checkpoints) |
| 6 | City Hall; Podol Plaza | 3:8, 1:18 | 2 (Podol); City Hall throughout | fighters and cleric 4 |
| 7 | Cadorna's Textile House | 4:2 | 3 | about 4: Grishnak won 3 of 4, every win with deaths |
| 8 | The nomads; the Temple of Bane | 7:17, 1:24 | 5; 3 | about 4 |
| 9 | Kovel Mansion | 3:14 | 4 | ARN drained to 2 by a spectre (leaving the library: last bullet below) |
| 10 | The kobold caves | 8:13 | 5 | 3-5: the throne room lost every try (deferred) |
| 11 | Sorcerer's Island, the pyramid, the ruined castle | 7:22, 7:23, 8:16 | 5 | 3-5 |
| 12 | The Buccaneers' base; the Zhentil outpost | 6:1, 6:28 | 5 | 4-5 |
| 13 | Valhingen Graveyard | 4:10 | 4 | 3-6: the wights won only with magic weapons; two spectres 0 of 18 |
| 14 | Stojanow Gate | 2:9 | 6 | 3-6: the wall fight lost every try (main's bot table expects 7) |
| 15 | Valjevo Castle and Tyranthraxus | 5:3-5:7 | 6 | 4-6: the guards won 1 of 5; Tyranthraxus 0 of 7 (taken by shortcut) |

**The comparison party member by member** (*seen*, Player 34 from the original's checkpoint saves; ARN, BRAM fighters,
CEDRIC cleric, ELWEN C/F/MU, LIRA F/MU, DORN F/T)
- Stretches 1-5: the Slums cleared at level 1 (multis 1/1/1; trained to F2/C2 only after `slums2`); Sokal Keep's
  event 9 lost 5 of 5 at F2/C2/multis 1, won at F3/C3 (multis 1/1/1, DORN F1/T2); Kuto's Well at F3/C3, multis 1;
  **Mendor's Library at F3/C3, multis 1-2 (ELWEN C1/F2/MU1, LIRA F2/MU1), not 3-4**.
- Stretches 6-12: City Hall to Bane at F4/C4, multis 2-3 (ELWEN C2/F2/MU1, LIRA F3/MU1, DORN F3/T2); Kovel at F4-5/C5
  (ARN drained 4 -> 2); the kobold caves and Sorcerer's Island at ARN F3, BRAM F5, CEDRIC C5, ELWEN C4/F3/MU3, LIRA
  F3/MU3, DORN F3/T4 (the throne room lost 5 of 5 at these); the Buccaneers and Zhentil at F5-6/C6, ELWEN 4/4/4, LIRA
  F4/MU4, DORN F4/T5.
- Stretches 13-15: the graveyard entered at ARN F5, BRAM F6, CEDRIC C6, ELWEN C4/F4/MU4, LIRA F4/MU4, DORN F4/T5 and
  left drained (ARN F2, LIRA F2/MU2, DORN F3/T3: p25q5); Player 33's redo with no drain reached `graveyard` at ARN F6,
  BRAM F6, CEDRIC C6, ELWEN C5/F4/MU4, LIRA F5/MU4, DORN F5/T6, and 4:10 9,1's two spectres still won 5 of 5;
  Stojanow's wall lost at ARN F3, BRAM F5, CEDRIC C6, multis 3-5 (still drained); Valjevo at ARN F5, BRAM F6, CEDRIC
  C6, ELWEN C5/F5/MU4-5, LIRA F4/MU4, DORN F4/T5 (the guards 1 of 5).

**Notes by tier** (*seen* unless marked; the hard fights are in section 3)
- (T0) **New Phlan:** buy, ready everything, rest at the inn, memorize. **New Phlan's shop is shut at night** (BREAK IN?
  NO): rest at the inn first. **Hire the CURATE** at the training halls' street (3:11 7,1): DO YOU DUEL NO, PARTNER FOR
  YOUR ADVENTURING YES, "A FINE WARRIOR WHO WILL JOIN YOU FOR 1 SHARE" YES, CONSIDER SOMEONE ELSE NO. A cleric 4 (26 HP)
  joined party A at level 1 (36 HP); it then won the Slums' event 9 (24 orcs) at the first try after two losses without
  him, and event 14 (32 orcs) at the second. *seen* (Player 57, 2026-11-28, the original, p57f1-f5)
- (T0) **New Phlan's halls** (3:11): fighters 8,0 (from 8,1 N), thieves 9,0 W (from 3:0 10,0 step W; the walk to 9,1
  enters it first), clerics 5,0 W, magic-users 7,0 E (from 6,0); 9,0 N trains neither cleric nor thief. **A member at 0
  HP is refused** ("WE ONLY TRAIN CONSCIOUS PEOPLE"): heal before the halls (p58c1 lost two members' training to a
  street fight on the way). *seen* + *code* (Player 58, DOSBox, 2026-11-28)
- (T1) **The Slums:** heal after each event; avoid the southern streets (6,14) at level 1; an inn trip between visits;
  the trolls and ogres last (section 3).
- (T1) **Kuto's Well:** CLIMB DOWN NO, NAILED SHUT YES; in the catacombs LOOK for the secret door (5,8 N); Norris:
  FIGHT.
- (T1) **Mendor's Library:** only a member with a free hand can ready a brass mirror; the basilisk: COMBAT, raise saves,
  kill it before it gazes (*book*); the library spectre attacks if you took books (*book*). **In tier 1 take only the
  jar (8,11) and the study's book:** both need SEARCH on as the party steps there (0x99BA); the stacks' books (flags
  0x4A2F & 159) are what call the spectre, not the jar or the book. **Both ways in (the doors 8,1 S and 9,14 N) are
  locked;** PICK and BASH failed 12 tries running with party A (F3/T2), **BASH opens locked doors: keep bashing with the
  strongest member; but these two are barred (map type 3), and BASH opens a barred door only at Strength 18/91+
  (*code*, Talonius' Pool; Player 66; Jeremy's fighters were 18/00): the Gauntlets of Ogre Power (Grishnak's, 4:2) give
  18/00; without them, Knock; Knock is learned after Stinking Cloud, or first when a Stinking Cloud scroll is at hand to SCRIBE at once.** *Jeremy* (2026-11-28 19:58, 20:00, 20:03) Player 58 took KNOCK as the
  magic-user's first level-2 spell and Stinking Cloud waited to the troll room. *seen* + *code* (Player 58, DOSBox, 2026-11-28)
- (T2) **City Hall, Podol:** the clerk: from 4,5 step east, not north. Podol: DISGUISE, the auction, the buccaneer duel.
  City Hall gives the commissions throughout (the Textile House's and the graveyard's below); tier 5 takes every one
  left before the sweep.
- (T3) **Textile House:** five trips by band and boat; the graveyard commission brings the council's Two-Handed Sword +1
  (+3 vs undead) and 4 Restoration scrolls; in 4:2 use cures only and rest at the inn; the chained man: FREE x3, then
  LEAVE.
- (T3) **Sokal Keep:** GIVE Ohlo the potion, see the harbor master, take the boat from the pier's end. Event 1: TALK,
  NICE. The pale form: PARLAY. Ferran Martinez: parley, say LUX, tell the truth (*book*). The big battle (event 9) can
  wait until level 3 (section 3).
- (T3) **Bane:** goblin slaves KILL; Bane's Mace: Hold Person on him in round 1 (section 3); hay beds SEARCH; the trap
  door at 10,9 needs a find roll.
- (T3, moved from T4: Jeremy 2026-11-29 08:49) **Kovel Mansion:** traps AVOID (or clear them if the loot is worth it); locks PICK once, then BREAK.
- (T4) **The graveyard:** not before the council's sword and the Restoration scrolls; nine trips; CURE DISEASE after the
  mummies; the tower door (15,6): LEAVE (section 3).
- (T5) **Buccaneers, Zhentil:** PUNCH MERCHANT, RELEASE ANIMALS, the pen gate (PICK, BASH), GET HIM; the captain:
  ATTACK, not SURRENDER (SURRENDER strips items and money: section 4, *code* ECL6:1); envoys YES; no camp in 6:28: after
  the night attack stay inside and walk (section 3).
- (T5) **The nomads:** the feast, lodging, the kobold waves (STAY, DESTROY; they come at 18:00 that day: section 3), the
  shaman's reward.
- (T5) **Sorcerer's Island and the pyramid:** round the poisoned river's west side to the rowboat (6,14); password
  NOKNOK; the fountain: DESTROY THE EQUIPMENT, then MOVE QUICKLY AWAY at the first whine (MOVE QUICKLY AWAY alone does
  nothing: section 3, *code* ECL7 block 23); the dial on BLUE; MOVE ON at the rocks; the human priest (7:22): PARLAY
  NICE or MEEK, not COMBAT (section 3); cures only in 7:22; the ruined castle is anti-magic (heal by resting). Parley
  Nice with the caged lizard men (*book*); free the pumping-room slaves before any tunnel in the ruined castle (section
  4).
- (T5) **The kobold caves:** enter by the large wyvern cave and rest there (only while the wyvern lives: section 3);
  free Princess Fatima (she joins); tell the efreeti the truth (*book*). The throne room: section 3.
- (T6) **Stojanow Gate:** buy the merchant's wagon by day (section 3).
- (T6) **Valjevo Castle:** section 3 and section 4's rules.
- Level drainers load only in 2:15 (Mendor's Library: the spectre, MON2 17), 4:2 (the Textile House: wights) and 4:10 (the graveyard: wights, a wraith, spectres, vampires): every fixed and table LOAD_MON in ECL1-8 read, and MON3CHA (all of ECL3's monsters, Kovel Mansion 3:14's included) has no drainer at all; so the route table's row 14 (`library2` -> `kovel`, "spectre on the way out") and the trips table's row 9 drain happened leaving the library (2:15), not in Kovel: Restoration can go once 4:10 is cleared. *code* (Chat 113, data/c109/dis + MON1-8CHA, for the Lead's 05:04 note)

## 3. Hard fights

First pass (2026-11-20): Jeremy reviewed the Slums, Sokal Keep, the Textile House and the throne room; the rest is
parked until he circles back. Enemies are the game's own (fight scripts: docs/cover-fights.md; names: the MON*CHA.DAX
files); results *seen* unless marked.

**The Slums (2:20)**
- **The southern streets (6,14):** a wandering encounter of 24, either 4 goblin leaders, a bugbear and 19 goblin
  guards, or 4 orc leaders, a bugbear and 19 orcs. *code* It destroyed two level-1 parties (p14b3, p14b4) and killed a
  member in two others (p14b5, p15c3). **Two Sleeps should cut it down** (*Jeremy*): Sleep's 4d4 hit dice cover goblins and orcs
  (1 each), but its 3x3 holds at most 9 figures, so bunch them first (a corner or a doorway), then Sleep.
- **Event 9 (3,3):** 4 orc leaders and 20 orcs (24 in one load; the Player counted 30: perhaps a second wave). *code* +
  *seen* Lost twice at level 1 by a party that had spent its Sleeps on the way (p15c1, c2). Two fresh Sleeps should do
  much of the work. *Jeremy*
- **The trolls and ogres (0,14):** 2 ogres and 4 trolls; the cluebook's test of the party. *code*
  - Works: two low-AC fighters hold the ogres in the narrow room so they block the trolls; everyone else shoots and
    casts at the trolls from one square back; drop the trolls together and stand on a fallen troll's square so it can't
    rise (either of its squares, held by a member not on QUICK, and the MOVE ended with Enter: *seen*, Player 40;
    Combat Chat 51, guide section 5); then the ogres. *book* Cast Sleep at the ogres twice: if it fails, little is lost. *Jeremy* (2026-11-20) In the original, on this
    room: 10 Sleeps (4d4 = 7-13) put 2 ogres down and never a troll, about 1 cast in 5, so two casts give roughly a 1 in 3
    chance of at least one sleeping ogre (small sample: anywhere from about 1 in 10 to 3 in 4), and a sleeping ogre is
    slain outright. Keep the party out of the 3x3 (the caster too). *seen* (Combat Chat 34)
  - Results: at level 3, won deathless at the second try (p16e2); from an earlier save, won 2 of 2, both with deaths
    (Player 8). **Never on QUICK:** the grain sack (SOME MONSTERS ARE TOSSING A SACK OF GRAIN..., then a fight with no
    menu) destroyed three different parties fought on QUICK (checks 45, 327, 64; DOSBox, tpseed 11111111). *seen* (main
    chat 110) Come with a plan: Jeremy's win (Stinking Cloud on the contact troll, Sleeps on the ogres, every fallen
    troll's square taken: guide section 5).
  - Without Stinking Cloud a level 1-3 party (129 HP, MUs at 1) lost 0 of 2 in ours, even with both Sleeps taking the ogres and the contact troll's square held: the three back trolls outlasted it. Jeremy's win used the cloud (MU3s); that party was never tried with it. *seen* (Player 56, p56t1-t2 from p16e2_s7pre20)
- From the cluebook (merged by Gold Box Guide 8, Jeremy 09:29): Sleep the goblin guards' leaders. *book*

**Sokal Keep (4:21)**
- **The army (event 9, 7,4):** 31 orcs, 4 orc leaders, 15 hobgoblins. *code*
  - Works: go in fully rested; enter by a **southern door** to form a short straight line with secure flanks; Sleep and
    Hold Person on the archers and the front rank, a wall of helpless enemies; their archers run out of arrows after
    about 4 rounds. *book* One player held the doorway with fighters on Guard, shot the orc leaders first, and used Hold
    Person and Sleep to narrow the front. *players* ([Demetrios1453, ENWorld](https://www.enworld.org/goto/post?id=9284429))
  - Results: at **level 2**, 10 tries, 8 wipes, 2 wins each with a death (the early tries with MAGIC OFF and no level-2
    spells); at **level 3**, 2 deathless wins in 8. (Players 15, 16, 27)
  - At level 2 the example party carries 4 Sleeps (two magic-users with 2 each); the comparison party carried fewer.
    *Jeremy* Open to experiment: the doorway tactic by hand (request to the Player).
  - (Gold Box Guide 2, 2026-11-20) Freeing Ferran first would empty the hall (0x4A26), but his rooms lie beyond the
    army's squares (7-8,4-5). The party's Hold Persons took one figure each (a tool fault, fixed); the line of four in
    the doorway, Sleep and Hold Person on leaders and archers, bows behind. Plan: stuck-fights.md section 1. *code*
- **Ferran Martinez** (the spectre; 2 levels a hit): never melee him. Parley, say LUX, tell the truth (he shows the
  hidden treasure). *book*
- **No safe camp anywhere in the keep:** at 15,1 undead interrupted four rests in five and four camps ended with a
  death (Player 15); rests at 8,14 and 9,5 drew undead five times, besides 13,0 (Player 35, "Sokal Keep Plan 1").
  **Rest at New Phlan's inn:** from 7,15 a step S, TAKE A BOAT BACK TO PHLAN; the pier's walk crosses the temple of
  Tyr (EXIT); the inn is 3:0 4,12. *seen* (Gold Box Guide 4, Jeremy 18:22)
- **The barracks** (the splintered-bunks building, 4-6,2-4): pace it with SEARCH on: each step inside rolls 1 in 10
  for a floorboard: a diary page (journal entry 3) and gems worth 208 experience each to a party of six; after Ferran
  Martinez's truth the haunts' text there never shows. *code* + *seen* (main chat 111, 4:21 0xA3C0; DOSBox check 446)
- **The huge scorpions (2,11):** won 4 of 4, 3 deathless (Player 9). Memorize Slow Poison first. *book*
- From the cluebook (merged by Gold Box Guide 8, Jeremy 09:29): the patrols parley with the password SHESTNI before the
  chapel, SAMOSUD after Ferran; the armoury's secret room (its north-west corner, behind the illusionary north-east wall);
  the cluebook suggests hiring an NPC for the army. *book*

**Kuto's Well (8:29)** (Gold Box Guide 3 with Jeremy, 2026-11-20 17:09)
- **Norris the Gray** (event 12; his squares 1,5 5,5 10,3, in the catacombs behind the secret door at 5,8 N: LOOK):
  the bandits **surround the party**; the menu is SURRENDER (every valuable taken: ROB 1, 100, 100) or FIGHT. Norris
  (fighter 5, 25 HP), 5 lizardmen (fighter 3, 11 HP, AC 4, THAC0 16), 9 kobold leaders (4 HP): about 116 HP. Winning
  gives Journal entry 50, the bandits' treasure and the hideout (a rest there is never interrupted). Nothing else
  depends on it. *code* (ECL8 block 29, MON8CHA)
- Results at fighter/cleric 3, multis 1: p16c1 met Norris early (LIRA dead), p16c3 three dead, **p16d1 won deathless**
  at the first try from `s6pre12`. *seen* Not a stuck fight; the risk is the surround (ELWEN and LIRA at 9 HP start
  beside enemies).
- Works: cure in camp, Bless, then step onto his squares; round 1 both Sleeps on the thickest clump not touching the
  party (all of them are small enough), CEDRIC's Hold Person on Norris; the fighters close on Norris, then the
  lizardmen (the line rule); the casters step behind them. *Jeremy* (Plan 1 of Sokal's detour)
- **The hag's rug (7,14), behind the nailed door at the well's bottom** (FORCE IT: YES; a lizardman and 4 giant lizards,
  move 15, guard the door): **Banded Mail +1, Bracers AC 4, Quarter Staff +1** (ITEM8 list 58). Bracers AC 4 to the
  front-line magic-user (they replace body armour: with a shield one AC better than chain mail, and lighter); Banded
  Mail +1 to the fighter/thief in the line (his thief skills wait while he wears it). *code* + *Jeremy* **How to
  find it:** after FORCE IT, walking onto 7,14 gives one text only; **LOOK** there asks "BENEATH A RUG YOU FIND A
  COMPARTMENT CONTAINING ARMS AND ARMOR." (YES; the Bracers AC 4 show as +6). The guards' fight leaves no items, and
  rests at the well's bottom (7,13) are interrupted by lizard men again and again. *seen* (Player 35, p35j3, p35j6)

**Yarash's pyramid (7:22, 7:23)** (Gold Box Guide 3 with Jeremy, 2026-11-20 17:15)
- **Yarash (7:23 4,1):** a 9th-level magic-user (27 HP, AC 9; Fireball at 9d6, Stinking Cloud, Mirror Image, Shield,
  Blink, Protection from Normal Missiles) and 6 mutant lizard men (fighter 4, 18 HP, AC 3, THAC0 14, move 6). The
  menu's PARLAY fights too; FLEE gets away with the party's slowest at movement 12. **Optional:** breaking the pump
  finishes the council's commission as his death does (both write 0x4AB3 = 254; the cluebook: break the pump once and
  leave); his room holds the Wand of Paralyzation, Bracers AC 4, a Potion of Speed and 2 Potions of Healing. *code*
  (ECL7 block 23, MON7CHA)
  - Works: everything on Yarash in round 1 (a hit spoils a spell he has begun): CEDRIC's Hold Person (he is human),
    Magic Missiles before his Shield, magic arrows (his spell stops plain ones), the fighters' blows (Mirror Image
    doesn't stop them); Stinking Cloud on the slow lizard men; the party spread out against his Fireball. *Jeremy*
  - Results: p24b5 destroyed, p24b6 won with nobody dead; both with ARN drained to fighter 3. *seen* **Won in 2 rounds,
    0 HP lost**, everything on him in round 1: Hold Person on Yarash and two mutant lizard men, Stinking Cloud on
    Yarash's square (nauseated), Fireball on the lizard men. *Jeremy* (his play 2026-11-27, 0.1.8)
- **The fountain chamber (the pump): DESTROY THE EQUIPMENT once, then MOVE QUICKLY AWAY at the first whine.** MOVE
  QUICKLY AWAY alone does nothing (the machinery stays). Each DESTROY smashes pieces until a 1-in-10 starts the
  pressure ("YOU HEAR A WHINING... NOT ALL THE EQUIPMENT IS YET DESTROYED"); leaving then (pressure 1-2): "YOU RUN FOR
  THE EXIT... AN ENORMOUS EXPLOSION" behind the door, the equipment destroyed; each further DESTROY adds pressure, and
  past 3 it blows up on the party (damage; at 3 a run "DOESN'T MAKE IT"); all ten pieces smashed with no whine also
  does it. Destroying it (or killing Yarash) sets 0x4AB3 = 254: the council's commission to stop the river's
  poisoning. *code* (ECL7 block 23, 0xA58C-0xA8EB; Jeremy asked 2026-11-27 15:48)
- **The human priest (7:22) is friendly: talk, don't fight.** PARLAY NICE or MEEK (HAUGHTY, SLY, ABUSIVE only get
  "PEACE BROTHER..."); then 1 in 2 he tells his secret (else "PEACE BROTHER": PARLAY again): he has chiselled almost
  through to the outside; YES and the party breaks through, he leaves through the hole, and the hole stays (0x4A4B bit
  128): "THERE IS A HOLE IN THE WALL THAT LEADS TO THE OUTSIDE", a way out of the pyramid from then on. *Jeremy*
  (2026-11-27 15:46) + *code* (ECL7 block 22, 0x9CAB-0x9EF6)
- **The rooms' fights (7:22):** random, each kind met once: north half 20 stirges, 3 driders (magic-user 7), 3
  minotaurs, 3 "emaciated elves" (magic-user 5) or 3 kobolds; south half 3 human fighter 6s, 3 displacer beasts, 3
  dwarf fighter 7s, 3 lizard men or 3 driders. **A fight comes 1 step in 2 with SEARCH on, 1 in 20 with it off: walk
  7:22 with SEARCH off.** "THE LEADER WAVES AND CALLS TO YOU" is only text: COMBAT, WAIT, ADVANCE and PARLAY all fight;
  **FLEE gets away** when the party's slowest has the kind's movement (human and dwarf fighters, lizard men 6; kobolds
  9; driders, minotaurs, elves 12; displacer beasts 15; stirges 18; 3 more when surprised) and drops the party
  somewhere in the pyramid. No treasure, only experience. A rest in 7:22 can bring one: heal with cures. *code* (ECL7
  block 22, its tables at 0xA58D-0xA602)
  - Results: p25c5 destroyed at 12,15 (a fight, then rests interrupted), p25d2 destroyed at 11,13 (COMBAT on a waving
    band of three fighters); ARN drained to fighter 3. *seen* The room fights (7th-level thieves, 6th-level fighters,
    dwarf fighters, displacer beasts) each by Hold Person or Stinking Cloud in round 1, 12-25 HP. *Jeremy* (his play
    2026-11-27, 0.1.8)

**The wilderness bands (6:25, 7:26, 8:27)** (Gold Box Guide 3 with Jeremy, 2026-11-20 17:26)
- **Wilderness coordinates here are the screen's, not the script's.** The wilderness is one 44x36 map; ECL6:25, ECL7:26
  and ECL8:27 each cover a band of columns, and their tables count x from the band's left edge (0, 13, 26); the screen
  shows x plus that edge (y the same). So 7:26's 12,11 is 25,11 on screen (the nomad camp: Jeremy found it there; at
  12,11 nothing), and 8:27's 6,15 is 32,15 (the kobold caves), 11,8 is 37,8 (the ruined castle), 9,29 is 35,29 (the
  east boat's dock). Inside a dungeon (8:13 and the like) the script's numbers are the screen's. *seen* (Jeremy,
  2026-11-27 16:57) + *code* (overland_map.gd)
- **How a band comes:** 1 step in 19 (rests too). Its size is the party's strength (PARTY_STRENGTH) over the kind's
  weight (kobolds 1; gnolls, stirges, bandits, soldiers, thieves 2; lizard men 3; boars, centaurs, quicklings, giant
  lizards, hippogriffs 4; displacers, tigers, phase spiders 6; driders, trolls, minotaurs 7; ankhegs, snakes, wyverns 8;
  mantises, thri-kreen 10), then a third (1 in 5), a half (3 in 5) or all of it (1 in 5), at most 56: a stronger party
  meets bigger bands (p25a3's 51 kobolds at 7:26 18,21, screen coordinates). *code* (ECL6 block 25, ECL7 26, ECL8 27) The strength reads
  each member's cached THAC0 and AC, which TRAIN doesn't refresh: right after training the bands come sized as before
  it, until a fight (or the member's VIEW page) refreshes them. *code* + *seen* (main chat 82, p36h1 in DOSBox:
  strength 49 at 7:26, 24 nomads; fresh it would be 51, 25)
- **The menu:** spotted, FLEE gets away when the party's slowest has the kind's movement (kobolds, lizard men, soldiers
  6; gnolls, bandits, buccaneers 9; driders, trolls, minotaurs, tigers, mantises, ankhegs, thieves 12; boars, displacers,
  giant lizards, snakes 15; stirges, centaurs, hippogriffs, thri-kreen 18; wyverns 24; phase spiders 31; quicklings
  never). **PARLAY:** the manner's value + d30 + the lit member's Charisma bonus (16: 50, 17: 55, 18: 60) must reach
  100: **6:25 NICE (50), 7:26 ABUSIVE (60)**, both sure with Charisma 16+; **8:27 ABUSIVE (30)**, about 2 in 3 with
  Charisma 18. Beasts never talk; nomads, merchants and centaurs greet and leave. Surprised by them: no FLEE (fight or
  talk); the party surprises them: WAIT and they go, with no fight and no further menu. *code* + *seen* (Player 36,
  p36t2)
- **What they're worth:** no magic items (plain gear of 50 gp or less, a few coins); experience per figure (the fight's
  total is split among the six): 6:25 quicklings 221, boars 157, **giant mantis 2,120**, tigers 453, **thri-kreen
  1,064** (3 gems each), ankhegs 430, soldiers 46, thieves 14 (their leader 449), buccaneers 14, snakes 260; 7:26
  kobolds 8, **displacer beasts 715**, **driders 1,163** (7 platinum, 3 gems each; a gem on the pile is 250 more),
  stirges 46, lizard men 98, bandits 16; 8:27 kobolds 8, gnolls 48, lizard men 98, giant lizards 124, hippogriffs 132,
  **wyverns 1,345**, **trolls 813**, phase spiders 910, **minotaurs 664**. *code* (MON6-8CHA, MON6-8ITM)
- **Stirges** (7:26): one that drinks its fill while its victim still stands is forced to flee every turn after, like a
  turned undead: no need to chase it, and its victim is free at once; one whose victim falls first fights on. *code*
  (Combat Chat 50, GAME.OVR 0x103CB / 0x10462; not yet seen in DOSBox; ours still has it fight on)
- **The rule** (*Jeremy*, 17:26): talk to (or flee) the cheap humanoid bands (kobolds, gnolls, lizard men, bandits,
  soldiers, thieves, buccaneers): a few hundred experience and junk. **Fight the rich kinds** (driders, trolls,
  minotaurs, thri-kreen, and the beasts that can't be talked to) when the party is rested with its spells; flee them
  when it isn't and movement allows. The spokesman: the member with the best Charisma, lit before PARLAY.
- Results (all with COMBAT, the route's old rule; screen coordinates): p25a3 destroyed by 51 kobolds at 7:26 18,21,
  p25l2 destroyed at 7:26 25,27; 6:25's bands killed BRAM twice (p25h2, p25j5). *seen* Under the rule: a cheap band
  met with a sure manner left at once on PARLAY ABUSIVE (kobolds, 7:26 25,23); a band that SURPRISED the party took
  FLEE straight into a fight (lizard men, 8:27 32,18). *seen* (Player 39, p39f9, p39f10) 7:26's driders that surprise a level-5/6 party destroy it
  in their first round (two of five band cycles, p42w3/p42w4: 300 HP to ~35; no FLEE when surprised). *seen* (Player 42)

**The nomads (7:17)** (the camp at 25,11 on the wilderness screen)
- **The kobold attack comes at 18:00 on the day you answer STAY AND FIGHT** ([4A7D] 3: rest in camp is cut short at
  18:00 by "THE SOUND OF WAR CRIES DRAWS YOU OUT OF THE HUT"; after 18:00 a step in camp can start it). Before that: the
  feast (JOIN), the lodging, the next day's games and feast, then the headman's question the morning after. *code*
  (ECL7:17, read for Jeremy 2026-11-27 17:05)
- **The three kobold waves (44, 50, 53 kobolds) cost 24 HP in all**: Fireball from both magic-users in round 1 of each
  wave, then Sleep and Stinking Cloud on what was left; Hassad and a guard fought beside the party. No reload.
  *Jeremy* (his play 2026-11-27, 0.1.8)

**Valjevo Castle (5:3-5:5)** (Gold Box Guide 3 with Jeremy, 2026-11-20 17:37)
- **The barracks giants (5:4 9,1):** 4 fire giants (59 HP, AC 3, THAC0 9, 3,644 experience each: 14,576), immune to
  fire (*book*); Hold Person doesn't take giants. **With no alarm ringing, PARLAY HAUGHTY or SLY** gets the passwords
  (today's and the gate's) with no fight; NICE or MEEK: "get lost" (LEAVE, or STAY and fight); ABUSIVE fights. With
  the alarm on they attack on sight. A won fight sets 0x4A66 bit 16 (the four of 5,2 stay away) and a SEARCH of the
  room finds the passwords. *code* (ECL5 block 4, MON5CHA) Results: 1 deathless win in 12 (Player 28); 2 of 2 won
  from c33b's save, one with nobody dead (Player 8). *seen*
  - **Talk or fight, decided at the audit before Valjevo** (*Jeremy*): fight only if a member is short of a level the
    finale needs (CEDRIC is capped at cleric 6: his share is lost); then the graveyard's **Wand of Lightning Bolt**
    (**3 charges**: record byte 60, the 12 is its plus; ITEM4 list 28; 6d6 down a line, it bounces), Stinking Cloud,
    Haste, rested. Otherwise HAUGHTY or SLY. The guards get Genheeris's wand (56 charges), not this one. *code*
    (Gold Box Guide 4)
- Patrols and camps as the cluebook says (MEEK + HARASH, or HAUGHTY / ABUSIVE + TYRANTHRAXUS; the safe rest rooms during
  an alarm). *book*
  The patrol (5:4: a human fighter and five giants, [75 x1, 55 x5]) comes on a camp while the alarm holds; won on 3
  of 4 seeds (Player 3). *seen*
- **Camps (5:3, 5:4):** the area's rest script runs at ENCAMP and sets the camp's odds until it is left. **With no
  alarm a camp is never interrupted.** While the alarm rings (it runs from the fight that rang it to about the next
  hour on the clock: 0x4A62-0x4A64), a camp off a safe square (info bit 64, the book's safe rooms) is checked every 5
  minutes at 17% (a patrol of giants and a human fighter, "SURPRISES YOU"): 11 minutes about 1 in 3, an hour 9 in 10,
  a night certain. So **after a fight that rang the alarm, cure with spells and walk on; rest only in a safe room, or
  ENCAMP anew after the hour has passed** (a camp made during the alarm keeps its odds). *code* (ECL5 blocks 3-4, on
  rest 0x9BC7, the alarm 0x995D-0x9A04) Player 27's two losses (p27g4, p27h1) camped where they had just fought (5:3
  12,12) and were interrupted at 8, 11 minutes and 10 hours. *seen* (Gold Box Guide 5)

**The finale (5:7)** (Gold Box Guide 3 with Jeremy, 2026-11-20 17:37)
- **Genheeris** (the robed man at the desk, 2,5): agree to his deal and he **joins** (a 7th-level magic-user, 22 HP,
  carrying a **Wand of Lightning Bolt with 56 charges** (MON5ITM 88: byte 60; the 10 is its plus): the finale's wand),
  unless the party already has 8. *code* (ECL5 block 7, NPC_ADD 88; charges Gold Box Guide 4) **He is played by the
  computer:** no menu and no orders for him; he carries Sleep, Magic Missile x3, Stinking Cloud x2 and Fireball x2 and
  casts them himself. *seen* (Gold Box Player 46, p46k3)
- **The 12 guards (3,8):** 8th-level fighters (87 HP each, about 1,044 in all; 1,370 experience each); no PARLAY; **FLEE
  gets away** with the party's slowest at movement 9 (to 3,6; come back later). They are human: **Hold Person and
  Stinking Cloud take them**, and a held guard dies to one blow (a fighter 8 fails the save about 60%; a cast picks up
  to three, about 1.8 held; CEDRIC's and ELWEN's 2nd-level slots and the magic-user Hold Person, about 6 casts, hold
  about 10 of 12); the wands and the clouds for the rest; Fireball hardly matters against 87 HP. *code* + *Jeremy*
  **They come at distance 0** with a 2-cell doorway (24-25,10) behind the party's back row: fight through it, two guards
  at a time. *code* (Gold Box Guide 8; stuck-fights.md section 5)
- **Tyranthraxus follows at once, no camp between** (80 HP, AC 0, THAC0 5, three attacks (corrected 2026-11-22 from two:
  Combat Chat 42), a lightning breath, fear). In the original he resists every spell (the original's bug #7): only blows
  count. "STARTS TO COUGH" in his Stinking Cloud prints before his resistance roll, so it doesn't mean the cloud took:
  spend the spells on the guards (*code* / *seen*: Combat Chat 42, regress orig_B_tyr1 draw for draw, GAME.OVR 0x2BAA1).
  So **Haste, Prayer and Bless are cast in the guards' last rounds**, once most are held, to be fresh for him (Haste
  lasts 3 + level rounds: cast in camp before the guards it may run out). **An effect carries into the next fight with
  the rounds it has left** (a fight's end clears nothing; Combat Chat 36, *code*), and **5:7's script passes no time
  between the two fights** (ECL5 block 7, 0xA614 to 0xA802: flag tests, his speech with two PRESS BUTTON pauses, the
  vote, the next fight's setup cells; no REST, clock step or effect clear; *code*, Gold Box Guide 5). The guards'
  experience and treasure screens come at their fight's end, before his speech, so the rings are taken then. **The
  guards' 12 Rings of Protection +3** come on their pile: TAKE them and READY one on every member in his fight: USE, End
  to the ring, R, EXIT; **its AC counts at once and the member's turn is kept** (*seen*: Combat Chat 38 in DOSBox, a
  Ring of Protection +2 readied in a fight, AC 4 to 2; folded by Gold Box Guide 6). **Only the better ring counts**, and
  **magic body armour cancels a ring's AC**; its +3 to saves counts either way (Combat Chat 36: START.EXE 0xE22). So
  every member gains +3 against his fear and breath, and those **without magic body armour** (DORN in the Bracers, the
  magic-users, plain armour) also gain AC 3: Tyranthraxus (THAC0 5) hits AC -1 75% of the time and AC -4 60%. Armour
  stays as it is (*Jeremy*, 2026-11-20 20:14): plain plate with a ring would be AC 1 better than Plate Mail +2, but the
  rings come only with the guards. **The vote:** everyone ATTACK (a JOIN vote makes that member his, as do evil-aligned
  NPCs; Genheeris doesn't vote). *code*
- **Tyranthraxus can wait, on paper:** win the guards, run from his fight (back to 3,6; the guards stay beaten: 0x4A6D
  bit 4), camp and ready the rings, then come back to him alone. *code* (Gold Box Guide 8; stuck-fights.md section 5,
  Plan 3) **In play the flight failed:** it needs movement 9+ (at 3 the party fell on the way to the edge: p42f1,
  p42f7); leaving the pile's coins (one POOL there takes every member's coins but an NPC's) lifted the party from
  movement 3 to 12, but he acts first, his opening turn can drop two members and the edge is 11-13 squares off: 3 of 3
  failed. *seen* (Player 42; Player 43, p43f1-f6)
- **The finale's loadout, as Jeremy would have gone in** (the worked example for the loadout review, guide section 4;
  docs/strategy/player-capability.md section 3): cleric level 1 all Cure Light Wounds; magic-user level 1 Charm Person;
  Stinking Cloud and Hold Person; magic-user level 3 a Haste per caster (Tyranthraxus) and the rest Fireball or
  Lightning Bolt (the guards); cleric level 3 all Prayer. The Potion of Giant Strength on the best fighter for
  Tyranthraxus (blows alone), the Potion of Speed (5:3), the Necklace of Missiles and the Javelin of Lightning on the
  guards, healing potions with the front line. *Jeremy* (Gold Box Guide 12, 2026-11-21 20:56-21:01)
- **Rings of Protection before the finale** (main's gear map): the Slums' hobgoblins' valuables (+1, 2:20 0,2-0,3); the
  east tower's level 6 magic-user at Stojanow (+2, 2:9 11,7); the graveyard's level 6 magic-user (+2, 4:10 8,9);
  the false Tyranthraxus in 5:5 (+3, 3,1; only if fought: the cluebook parleys past him). The city watch's (3:0) and City Hall's (3:8) +3s come only from fighting
  the city. *code*
- Results: guards 1 win in 5 at levels 4-6 (Player 29), Tyranthraxus 0 of 7 after them; main's bot (7 members,
  levels 6-7) beat him with one death. *seen*
- **Jeremy's finale, won at the first try** (*Jeremy*, his play 2026-11-28 09:1x, 0.1.8; F7 F7 C6 C6 MU6 MU6, no
  Genheeris): the 12 guards cost 0 HP in 7 rounds (rounds 1-2: Stinking Cloud from both magic-users twice, Hold Person
  from both clerics, 3 targets each; then blows on the held). Tyranthraxus died in 4 rounds (CHOP 71 of his 80); his
  breath killed KABOOM (MU, 26 HP, round 1) and SIR KILLEMGOOD (round 3). No rings readied, no potions logged: the
  rings' +3 on saves is the counter to the breath.
- **Plan 5 on the guards** (holds three a cast from the clerics, guards in contact first; clouds not overlapping;
  fighters on the standing, the rest on the helpless): won 5 of 6, 4 with nobody dead; their pile is twelve Rings +3
  (weight 0). *seen* (Player 43, p43f1-f6) Under the chat's key turns (5 tries from the ready save): the guards fell
  with none dead in 4 of 5 (round 1 the clouds on those touching the fighters, holds on those touching LIRA and DORN,
  then holds on the free and a blow each on the held); the one loss came from Hold Person saves, not from the start
  positions. *seen* (Player 47, stuck-fights.md section 5)
- **Tyranthraxus won by blows (Plan 2 chain):** Hold Person and clouds on the guards; once no guard stands, CONTINUE
  BATTLE for Haste, Prayer, Bless, the Shields and the Speed and Giant Strength potions, then stop (idle cure rounds run
  Haste down); READY a guard's Ring of Protection +3 on everyone in his fight. Won twice in two tries (p45i3, p45i5),
  two members dead to his breath each time. *seen* (Gold Box Player 45) **His breath killed the members standing at him
  and two squares off** (BRAM, CEDRIC, ELWEN in p46k3); LIRA, walked out through the wall gap to 23,8 off his lines,
  lived: keep anyone low or not striking well away from him. *seen* (Gold Box Player 46, p46k3) **No caster strikes
  him** (ELWEN died both times she was ordered to, p47k1, p47k5); his first breath may come before any menu, and the
  wins were ARN's and BRAM's hasted blows. *seen* (Player 47; Gold Box Guide 13)
- **His fight re-forms the party from its order** (ALTER ORDER), whatever places it took in the guards' CONTINUE
  rounds: on 3,8 S slot 1 stands 27,12, 2 26,12, 3 28,12, 4 25,12, 5 26,11, 6 25,11, 7 27,11, with him at 27,13. His
  first breath never caught slots 4-5 and seldom 3 in 60 seeds, but slot 2 in 55% and slot 6 in 37%: casters 3rd-5th,
  the sturdiest fighter 2nd. *code* + *seen* (main chat 104, ours over 60 seeds; the formation seen in DOSBox)
- The finale's 12 guards fall to rules alone, no chat orders: Hold Person on the guards touching a member, clouds on the guards touching ours (no overlap), every blow on a held or clouded guard beside the striker: 5 of 5 won, none dead (seeds 47010001-05). With the casters kept off Tyranthraxus the game was 2 of 5, two losses at his 15 and 10 HP. *seen* (Gold Box Player 48, p48t1-t5; stuck-fights.md section 5)
- Tyranthraxus (AC -4, alone after the CONTINUE rounds): the casters with fighter levels strike him too, not only the fighters: with ELWEN and LIRA walking in from his first round the game went 4 of 5 against 2 of 5 with them standing back; LIRA (F6) hit in four of five tries (14-22 HP, one killing blow), ELWEN (F5) never in five swings. *seen* (Player 49, stuck-fights.md section 5, "Q34's finishing blows"; Jeremy's Q34 2026-11-23 07:33)
- No camp lies between the finale's guards and Tyranthraxus (guards, treasure, the vote, his COMBAT), so the one party order sets both fights' start: a breath spread that puts DORN, CEDRIC and LIRA in the front row lost the guards 3 of 5 (main's spread, the game 0 of 5 against 4 of 5); keep the fighters in slots 1-3 *seen* (Player 50, 5:7, seeds 47010001-05)

**Cadorna's Textile House (4:2)**
- **Grishnak's temple (3,11):** Grishnak (a caster: Curse, Hold Person, Silence 15', Cause Disease, Bestow Curse and
  more), 3 hobgoblin leaders, 12 hobgoblins. *code* Won 3 of 4, every win with deaths (Player 8, from main's bot's save;
  the party about level 4: fighters and cleric 4, ELWEN 2/2/1, LIRA 3/1, DORN 3/2 at that route point, **unconfirmed**
  for that save). Kill or Hold Grishnak first. Rest only at the inn in 4:2.
  - (Gold Box Guide 4, 2026-11-20; *Jeremy*: a guide line, no Plan 1 while the run is past him) **Every win cost a
    member, so 0 clean wins in 4.** The killer is Grishnak's own casting: each Hold Person picks up to four members
    (Combat Chat 10: `orig_I_grishnak1`), and Silence 15' stops the party's casters. **Round 1:** Hold Person on
    Grishnak from every cleric (he's the one figure worth the slots); Sleep from the magic-users on the hobgoblins
    bunched at the door; the fighters go straight to Grishnak. Bless and Prayer in camp before the door, at full HP,
    rested at the inn. His temple holds a Fireball scroll: keep it (section 3, the spectres). *code* + *seen*

**The kobold caves (8:13)** (Jeremy is keeping an eye on this one: report every new try to him)
- **The throne room (event 9, 4,3):** three fights with no camp between: the horde (56 figures, **4 trolls Sleep
  doesn't touch**), the ballista, the envoys. *code* + *seen*
  - Works: enter by the large wyvern cave and rest there; free Princess Fatima (she joins and fights); tell the efreeti
    the truth (he helps in a later fight); between waves, Continue Combat for a round or two to heal. *book* **The camp
    holds only while the party came in by the LARGE cave (0x4AC7 = 255) and the wyvern lives (0x4A8E = 0)**, the
    cluebook's "rest in the wyvern cave": once the wyvern is woken (the rubble slope) or killed, no camp before the
    throne is beaten, so spells for the throne are memorized before the caves. *code* (ECL8 block 13 0xB428, 0xB388;
    ECL8 block 27 0x9DB5; Gold Box Guide 6) + *seen* (Player 39: "8:13 allows no camp") **The wyvern can't be
    bypassed from the LARGE cave:** it enters at 10,15; the south part (y 9-15) opens north only through 14,8 and 15,8,
    the wyvern's squares (event 17: it charges); 13,9 is the rubble slope (event 16: going up wakes it). Any wyvern
    fight, won or fled, sets [4A8E] 1 and ends the camp. So rest and memorize for the throne room in the south part
    first, then fight it; its nest (14,6) pays after. *code* (GEO8:13 + ECL8:13, read for Jeremy 2026-11-27 17:40)
  - **Won first try, all three fights** (*Jeremy*, his play 2026-11-27, 0.1.8; party F6-7/C6/MU6ish, rested before the
    wyvern). The horde (4 trolls, 35 kobolds, 11 leaders): R1 Stinking Cloud from both magic-users on the two troll
    groups (5 trolls coughing), R2 Fireball on the kobolds, then Magic Missiles on the trolls; 4 rounds, 45 HP. The
    envoys' fight (2 trolls, 2 envoys, boars, kobolds): R1 Hold Person from both clerics on the envoys and nearest
    kobolds, Sleep, Fireball; Magic Missiles on the trolls; 5 rounds, 26 HP. A later 3 trolls, 3 boars, 16 kobolds: two
    Fireballs, then Missiles: 0 HP. The wyvern: one Stinking Cloud, dead in 1 round, 0 HP. The Player's losses used
    Sleep, which trolls ignore: Stinking Cloud on the trolls is the key.
  - Failed: every try before Jeremy's (Players 2, 7, 9, 23, 28, 30, 31; main's bot seven times). Sleep and blows at sleeping kobolds
    cleared 15-35 kobolds, then the trolls finished the party; walking in cost HP and spells (123-193 of ~197 HP at the
    door); a camp at the door draws kobolds bombarding the party with rocks. The cluebook route (wyvern cave, Fatima,
    the efreeti) was untried. Player 39 (p39a1-c2): Haste in round 1 took 5 figures within 2 of its point (1-2 casters
    always among them) and still lost 5 of 5, the killed trolls rising at full HP while the fighters were spread over
    the kobolds. *seen* (stuck-fights.md section 3)
  - (Gold Box Guide 2, 2026-11-20) **The waves** (ECL8 block 13): 4 trolls, 35 kobolds, 11 leaders; a ballista volley,
    then 5 wild boars, 45 kobolds, 8 leaders; then 2 trolls, 2 boars, 8 kobolds and 2 envoys (F6/MU6, 45 HP). The
    trolls do the killing (kobolds hit AC -1 only on a 20): at every wipe they stood at 25-36 HP while the blows went
    to kobolds. **Kill the trolls first:** Stinking Cloud on them (half fail, and a sick troll dies to one blow), three
    fighters on one, stand on a fallen troll's corner (top-left) square (Enter ends the MOVE; Esc undoes it). **Princess Fatima** waits in her cell west of the throne and
    joins for the asking (F4, 33 HP, AC 10: give her spare armour). The efreeti helps against a vampire, not here.
    SURRENDER after a fled wave keeps the waves won but robs the party (not used, *Jeremy*). *code* + *seen* +
    *players* ([Demetrios1453](https://www.enworld.org/goto/post?id=9305676): won with two Fireballs and Fatima;
    [GameBanshee](https://gamebanshee.com/poolofradiance/walkthrough/koboldcave.php): a Fireball for each of the
    first two waves). Plan: docs/strategy/stuck-fights.md section 3.
  - **The way in** (*seen*, Player 38, p38b1/c1/d1): 8:27 32,16's (screen coordinates) 30 kobolds come on the square before the cave menu, so
    the SMALL cave (into 8:13 at 6,15; LARGE at 10,15) doesn't avoid them; on QUICK with MAGIC OFF they and the bands
    inside (7,12, 10,9, 5,6) cost the party about 30 HP and no spells: the door fit.
  - **Princess Fatima** is event 14 at 1,3, reached from the throne room's door (4,4) by the west passage (1,5, 1,4)
    without setting off the throne (4,3); YES adds her when the party is under 8. She comes with Leather Armor, Shield
    and Short Sword readied; gear traded to her shows without its plus on her list (READY by the plain name). She
    leaves the party when it leaves the caves. *code* + *seen* (ECL8 block 13 0xA720, NPC_ADD 104; Player 36, p36n1;
    Player 37, p37r1)
  - Between waves the original asks CONTINUE BATTLE: YES plays rounds with no enemy up, for cures and bandages; killed
    trolls rise unless a standing member holds one of their two squares (the corner or the one below it; corrected
    2026-11-23 from "the second cell doesn't stop it": Combat Chat 51, guide section 5). *seen* (Player 38, p38e1, p38e3; Player 40,
    p40t1-t3)
  - **Where to stand** (*code* + *players*, Gold Box Guide 8; stuck-fights.md section 3): the waves start at distance 0,
    on the party's square; event 9 lies on 4,3, 5,3 and 6,3, and 6,3 puts the east wall on the party's right with all
    four trolls on the left (our placement code on GEO8 13). The ballista is script damage from sealed cells (7 x 2d6,
    0xA1A4): cure to 20+ HP before wave 1 ends. The drunk kobold's escort (12,9 WAKE IT, YES) skips 10,9's and 11,9's
    traps.
  - **Wave 3's two trolls are the script's own, not wave 1's survivors** (ECL8 block 13: 0xA286 CLEAR_MON, then 0xA287
    LOAD_MON 31, 2 with 2 boars, 8 kobolds and the 2 envoys; ours the same, 2 trolls in all 58 wave-3 fields): burning
    every troll in wave 1 doesn't remove them, so keep fire (a Fireball, Burning Hands) for wave 3 whatever wave 1
    burned. *code* (main chat 99; the Player's `p44/ecl8_b13.txt`) p44g1 met them at 23 and 30 HP with boars, kobolds
    and ENVOYs at 45 / 34 HP after waves 1 and 2 were won; five members went down in about three rounds. *seen* (Gold
    Box Player 44, p44g1) (corrected 2026-11-22: Player 44 read them as wave 1's unburnt trolls coming back)
  - **Plan runs in ours from 6,3** (Plan 2 chain's party, Player 44's door save, 20 seeds; ours, not the original):
    round-1 Fireballs on the trolls also burn our own front line (the trolls start in contact). Wave 1 alone: Plan 2
    (Prayer, two Fireballs, the scroll) won 20 of 20 but lost 203 HP (5 with nobody dead, PRINCESS FATIMA dead in 11);
    MAGIC-ON QUICK won 20 of 20 for 138 HP (5 with nobody dead; 13 rounds against 5); Haste for one Fireball no better
    (201 HP). *seen* (main chat 98, `~/gbr/lab/data/c98/plans_throne44_main.log`) All three waves: members down at wave
    1's end stay out of waves 2 and 3 (no camp, only the ballista between), so wave 3 is fought by whoever stood after
    wave 1. Plan 2 then QUICK with MAGIC ON won all three 4 of 20; MAGIC-ON QUICK throughout 10 of 20 (140 HP lost in
    wave 1 against 203); a round-1 Fireball in wave 3 (trolls in contact again) 0 of 19. **Spend less in wave 1, cure
    before it ends.** *seen* (main chat 99, `~/gbr/lab/data/c99/plans_throne44_w3_waves.txt`) Wave 3 from 6,3 with
    CEDRIC's Prayer and LIRA's Fireball on the kobolds (off our front line) in round 1 against MAGIC-ON QUICK: alike
    over 119 seeds (70 and 69 wins; chat 101's 40 against 36 of 60 was noise); pick either, the Fireball plan ends wave
    3 about two rounds sooner with about 10 HP less lost. Four seeds of 59 ended the throne room after wave 1 in 3-5
    rounds in both plans (not read). *seen* (ours, planfight; main chats 101-102)
  - **Leaving the caves with members at 0 HP:** no rest in 8:13 (its rocks hit members at random and cut every rest
    short); round 8,12's one-time deadfall (no thief awake: 20 kobolds) by 5,7, 3,7, 4,10. *seen* + *code* (Gold Box
    Player 45; ECL8 block 13)

**Valhingen Graveyard (4:10)** (Gold Box Guide 2 with Jeremy, 2026-11-20)
- **The two spectres at the brass doors (event 23, 9,1) are optional:** they guard only the knight's tomb (8,2), the one
  way into that block of crypts. The vampire's coffin and lair don't depend on them; the three lone spectres creating
  skeletons, zombies and wights make the 3 kills the mystic man waits for; the graveyard is cleared when the vampire
  dies the second time (at his coffin). *code* (ECL4 block 10, GEO4 block 10) The cluebook names "#13 and #16" as
  needed for the vampire's room; the script doesn't check them. They stay until beaten (no parley; fleeing throws
  the party out), but **the vampire's final death (0x4A41 = 255) stops every event in the graveyard, the tomb's
  too**: to take the tomb later, leave the vampire's last fight until after. *code*
- **The earlier trips** (Gold Box Guide 4, 2026-11-20, from the parked notes): trips 1-6 go without a drain when the
  clerics TURN first (Player 32). **Trip 6, the summoner at 9,11 with the mummies:** three of five tries lost a member
  (p25l3, p25l4, p25n1); the mummies' disease stops all healing: cure it at once after the fight, by a cleric's Cure
  Disease in camp (3rd level: free) or, if no cleric has it memorized, the temple of Tyr in New Phlan (3:0 11,3; HEAL,
  CURE DISEASE, 1000 gp a member, and it asks first, so only the diseased pay). Raise saves (Prayer, Bless) against their fear before the door. **Trip 7, 9,5 (4 wights, 16
  zombies):** 17 losses until BRAM READIED the council's Two-Handed Sword +1 (+3 vs undead) and CEDRIC took DORN's Mace
  +2; then won. Wights need magic weapons (p32b8): **ready every magic weapon before the graveyard, not in it.** *seen*
- **The knight's gifts** (ITEM4 list 29): four clerical scrolls, each **two Restorations** (8 in all); Plate Mail +2;
  Long Sword +2 (lawful good only: ARN, BRAM, CEDRIC); Shield +1; Ring of Fire Resistance. *code* + *players*
  ([GameBanshee](https://gamebanshee.com/poolofradiance/walkthrough/valhingengraveyard.php)) **Worth taking** (*Jeremy*):
  ARN in the plate and the sword goes from AC -1 to AC -4.
- **The spectres** (MON4CHA 17): 38 HP each (fixed), AC 2, THAC0 12, one 1d8 touch draining two levels (on a hit
  only), move 30 (on the party in round 1), magic weapons only; immune to Sleep, charm, Hold, poison and cold; about
  2,030 experience each. *code* **TURN:** a spectre needs a d20 of 20 at cleric 5, 16 at cleric 6 (Pool's cap), so
  never reliable here; they are turned, never destroyed. *code* (the turning table, DS:0x447)
- **Results:** Player 32, 0 of 18 (BRAM's +3 vs undead sword not readied); Player 33, 0 of 5 trained and buffed (every
  try drained). *seen* **Player 37 won** (p37i1: both dead, no drain, nobody hurt): when the clerics' TURN works the
  spectres flee to the far side and don't fight back, and hasted fighters walk after them and kill them; p37g1, where
  the party waited, lost four members' levels when they came back. LIRA's scroll Fireball there did 6d6 (a scroll casts
  at level 6). The Haste and Restorations came from the Kovel scroll cabinet (3:14 3,13) and the marble chest (7,6,
  SEARCH on). *seen* (Player 37, p37g1, p37i1, p37a1, p37d1) So: TURN, then chase them with the advance fighters while
  Haste lasts; don't guard. *seen* (Player 37; stuck-fights.md section 4, Gold Box Guide 6)
- **Still open in the Player's run** (Gold Box Guide 3, 2026-11-20): at `p33f3_mopup1`, the save the current chain
  grew from, 0x4A41 = 0 (the vampire never fought), 0x4A18 = 0 (9,1 not beaten), 0x4AF8 = 0 (the tomb not opened);
  only the coffin sanctified (0x4A43 = 251). So the plan starts from the current chain (`p35e2_mopup2`, LIRA at MU5
  with Fireball), not `s26g7c`. *code* (the saves' script memory)
- **Haste without spending the scroll** (*Jeremy*, 17:03-17:09): the game has **one Haste**, on the Kovel scroll (3:14
  3,4, list 25: Fireball, Haste, Hold Person). LIRA SCRIBEs it (a magic-user with 3rd-level slots may) and casts it from
  her book; ELWEN takes Haste as her new spell at magic-user 5. At MU5 LIRA has one 3rd-level slot: Haste for this
  fight. **Fireball scrolls: four** (Kovel x2, Grishnak's temple in 4:2, Bane's temple's hidden lists); **no Wand of
  Fireball in Pool**; the nearest thing is the **Wand of Lightning Bolt** in the graveyard's zombie room (9,15), on the
  way to 9,1. *code* (main's gear map, chat 69)
- **The simulation redone** (Gold Box Guide 3; a spectre needs 13+ against AC -1, about 40% a swing; the fight lasts
  about three rounds): with Prayer and Bless only, 3 drains a fight on average; with Haste on the fighters, about 1.7
  (1.4 with Strength bonuses), **2 drains at most in 77-88% of fights, 4 at most in 99%**; Haste and the Wand of
  Lightning Bolt in round 1, 2 at most in 90-94%. **A drain-free fight is the exception (13-29%), not the plan:** each
  2-level hit costs one Restoration scroll at once (the reload rule allows it). Guide 2's "about 2 in 3 without a
  drain" was too hopeful.
- **The plan** (Jeremy agreed, 2026-11-20; a simulation of the fight from the party's real numbers, Gold Box Guide 2):
  1. **The audit first:** nothing was owed at Player 33's save (corrected 15:10), but **LIRA is 1,295 from MU5**, which
     brings Fireball and Haste: earn it first (done: Player 35, Stojanow; Haste by SCRIBE, above);
     movement 6+; every fighter a magic weapon (the Slums' Bows +1 for the archers: a magic bow makes every shot
     magic); DORN in the Bracers AC 6; **four or more Restoration scrolls** in the packs (the marble chest at 7,6-8
     gives four; the zombie room two, the paladin's crypt one), so a hit costs a scroll, not a reload; the Wand of
     Lightning Bolt from the zombie room.
  2. **On 10,1, in camp:** LIRA's Haste on the four fighters (a camp Haste takes the first members in party order:
     the fighters first), Prayer, Bless; then step onto 9,1.
  3. **Round 1:** the Wand of Lightning Bolt (3 charges) down a long open line through both spectres, **never at a
     wall close to the party**: the bolt runs 8 squares' worth and turns back off walls, and everyone on its path,
     the caster too, saves for half (Combat Chat 36); no clear line, no wand; the bows;
     then every fighter on one spectre at a time, BRAM's sword first. Each drain: a Restoration scroll at once.
  - The simulation: see "The simulation redone" above (Guide 2's first figures were too hopeful). **Mirror Image
    doesn't help** (section 4's rule: images take spells, not blows).
- From the cluebook (merged by Gold Box Guide 8, Jeremy 09:29): clear it early, the undead multiply; raise saves before
  the gas room; the evil magic-user who joins betrays the party; Tempus's wooden holy symbol (New Phlan's shop) repels
  vampires; the ju-ju zombie has treasure. *book*

**Stojanow Gate (2:9)** (Gold Box Guide 2 with Jeremy, 2026-11-20)
- **Take the towers one at a time, by surprise, and the wall fight never comes.** Each tower room opens with the guards
  unaware (the party gets the surprise round) and starts an alarm of about an hour. The wall fight (7,6) comes only
  while an alarm rings and brings only the towers not yet beaten; winning it marks both beaten (0xA60E). Fighting the
  gate's bugbears first rings the alarm with both towers manned: that is the fight every earlier run lost. *code*
  (ECL2 block 9) + *book* (the wagon, the towers, resting out the alarm in a tower)
- **The west tower:** a 5th-level magic-user, an aide, 3 ettins (50 HP, AC 3, THAC0 10); the east: a 6th-level
  magic-user (Mirror Image, Fireball), an aide, 3 ettins. Stinking Cloud on the bunched ettins in the surprise round,
  Hold Person on the mage and the aide, fighters on the helpless ettins. About 8,200 experience a tower. *code*
- **The patrol inside** (a 6th-level fighter, 5 hill giants) parleys only with no alarm ringing (HARASH, or TYRANTHRAXUS
  as the authority; 0x9E73) *code*; after a tower's alarm it comes "THEY ADVANCE, WEAPONS READY" with no PARLAY: fight
  it. *seen* (Player 35) The east tower's garrison comes down to the party once the west is taken. **No road out
  before the gate:** the town trip waits until the bugbears are beaten. *seen* (Player 35)
- **Results:** Player 34 won the west tower 3 of 5 with a death (movement 3, no cloud, CEDRIC in reach). **Player 35,
  after the audit (movement 9-12): both towers, the patrol and the 16 bugbears won, nobody dead: the gate taken**
  (`s35g`). The audit was the difference. *seen*
- **From inside the wall (after the toll, 8,5):** the west tower room (4,5 up); on the way down the east tower's
  garrison comes to the stairs at 4,5 (the level-6 magic-user, an aide, three ettins: "THEY ADVANCE"); the patrol came
  at 5,5 with COMBAT WAIT FLEE ADVANCE, no PARLAY; the only way out is the gate's 16 bugbears (they come out to 8,7);
  after them the alarm rings: walk straight out by 4,15, patrols come at about one step in six. *seen* (Player 35,
  p35b1-p35e2)

**Not hard** (Gold Box Guide 4, 2026-11-20): **Podol Plaza's goblin hordes (1:18) and the run for the gate (6:1 7,2)**
[100 x4, 99 x30]: won in the original (Player 2); no plan needed. *seen*

The other hard fights are still in "Not yet folded in" below, to be reviewed with Jeremy.
- **A camp HASTE at the throne room's door (8:13) carries into the fight:** LIRA's HASTE (magic-user 5: the first five in party order, 8 minutes, each AGES a year) cast in camp at the door, then Right, Up, Enter: the kobold king's fight on QUICK ran 16281 draws instead of 31163 from the same seed. Cast it at the door, after the last rest. *seen* (main chat 136, DOSBox, Player 39's p39a1_s39door, tpseed 39600001; ours identical draw by draw)
- *Jeremy* (his play 2026-11-26, 0.1.8; `.lab/jeremy/2026-11-22_restarts/`): **Sokal Keep's army (event 9) won deathless, 13 rounds, 6 HP lost**: a line of four (25-28,12) with both magic-users right behind (26-27,11) and the wall at their backs, the army to the south; **four Sleeps in rounds 1-2 aimed deep into the crowd** (up to ten squares off: 13 orcs and 2 leaders, then 7 hobgoblins and 2 leaders asleep); the line held still five rounds while the army came, then advanced through the sleepers. No Hold Person was needed.
- *Jeremy* (his play 2026-11-26, 0.1.8; `.lab/jeremy/2026-11-22_restarts/`): **Valhingen Graveyard (4:10) cleared**, magic-users with Fireball, fighters 49-53 HP. **The two spectres at the brass doors (9,1): won twice in 1-2 rounds, 0 HP lost** (one reload each): the three melee with magic weapons on one (15-19 a blow), Fireball on the other (18-25). **The three mummies: TURN first, both Fireballs on them while they flee: 0 HP, no disease** (23 tries, each reloaded at once on a failed TURN or a touch). **The vampire and 15 wolves: Magic Missile on the vampire first (down in round 1), Fireball on the wolves, then Stinking Cloud: 0 HP** (a charmed member: reload).
- *Jeremy* (his play 2026-11-27, 0.1.8; `.lab/jeremy/2026-11-22_restarts/`): **The Temple of Bane (1:24): Bane's Mace with 5 orc leaders and 42-50 orcs.** With Mace left free he cast Hold Person every turn and four members were held and slain helpless (194 HP lost, reloaded); with **Hold Person on Mace in round 1** (and two leaders), two Fireballs on the orcs and Stinking Cloud in round 2: **won in 3 rounds, 3 HP lost**. Kovel Mansion's thief bands (3:14): Hold Person or one Fireball in round 1, 0-10 HP.
- *Jeremy* + *code* (his play 2026-11-27 20:2x, 0.1.8; ECL6:28): **the Zhentil outpost (6:28) after the night attack: stay inside and walk.** Each step can bring a patrol ([4A17] grows per fight, so they come oftener and bigger); after about six, the dwarf's group (dwarven fighter, 31 men), then at once the commandant's (Al-Hyam Dazid, 30 men). Jeremy: the dwarf by Sleep x2 and Hold Person on him in round 1 (12 rounds, 14 HP); the commandant by Hold Person on him and Al-Hyam plus two Fireballs in round 1 (4 rounds, 26 HP). The commandant dead: the outpost surrenders ([4AB4] 1). The gate squares (7,0 / 8,0) don't leave; only stepping out does.
- (4:2) The wight with 10 skeletons and 8 zombies: an easy win but slow; one TURN routs most skeletons and zombies and the rest is a mop-up once the wight is down (every blow on it after the TURN). Jeremy skipped it as not worth the time on a run to the end. *Jeremy* (2026-11-26 10:13)
- Scorpions: disable before contact with Stinking Cloud. A large scorpion's 1-HP sting killed CHOP outright twice (IS POISONED, IS KILLED, from 45 HP); two Stinking Clouds won it for 2 HP. A Sleep also put one down in ours; whether Sleep works on scorpions in the original is being checked (Jeremy 2026-11-26 13:57): until then, don't count on it. *Jeremy* (his play 2026-11-26)


**Set-battle plans (moved from the doctrine's layer 3, Player 135, 2026-12-06, on Jeremy's review through the Lead)**:
each written as a **plan, not a key script** (the goal of each round or wave, and what to do if it fails); the doctrine
keeps a pointer to each.

**The kobold throne room** (8:13 4,3, event 9; three fights back to back, no camp; *Jeremy* 2026-12-01 18:40-20:11,
*seen* p84, p85c1):
- Door: rest outside (8:27 6,16), memorize Sleep/Stinking Cloud/Fireball/Haste; Haste from camp at the door; save.
- Horde (4 trolls, ~35 kobolds, 11 leaders). Goal round 1: every troll touching us clouded (two clouds), Prayer up,
  fighters on the trolls. Round 2-3: the trolls fall; a caster onto each fallen troll's square at once; the Fireball on
  the biggest kobold-and-troll bunch clear of us. If a cloud misses: gang the fighters on that troll, the second caster
  clouds it next. Won when all four trolls are down together (p85c1: round 6, nobody down).
- Between waves: cure the members below half, and DURGIN-type front members to near full: the volley comes first.
- Ballista wave (a volley 2-21 each, then boars and kobolds): Fireball the boars (with kobolds behind them), weapons on
  the rest; Sleep the boars if a Fireball is gone; cure whoever the volley left under a third at once.
- Envoys: Hold Person on the power hitters; weapons on the kobolds (E1, not Sleep).

**The finale: the 12 guards and Tyranthraxus** (5:7: the guards at 3,8, then Tyranthraxus with no camp between;
written by Player 88, 2026-12-02, before the first try, from poolrad.md "The finale (5:7)", its Inbox, Jeremy's win
(*Jeremy* 2026-11-28) and Players 43-50 (*seen*); party A: DURGIN F6/T6, GARRET F7, FAELAR F6/MU6 the fighters;
ALWYN, TOMAS C6; NESSA MU6. No Genheeris (the Lead, 2026-12-02 07:58)):
- **Door (5:7 3,6):** rested; clerics 5 Cure Light Wounds, 5 Hold Person, 2 Prayer each; NESSA 4 Charm Person,
  2 Stinking Cloud, Haste, Hold Person; FAELAR 3 Magic Missile and a Shield, 2 Stinking Cloud, 2 Hold Person (no
  Sleep: 8th-level guards). Movement 6+ by the fight's rule (ledger.fight_movement; Jeremy: 6 from armour is
  fine). Party order fighters first and the frail out of his breath: DURGIN, GARRET (the sturdiest 2nd: his breath
  takes slot 2 in about half his first rounds), FAELAR, NESSA, TOMAS, ALWYN (slots 4-5 never caught, 6 a third of
  the time: the 41-HP cleric there, not NESSA's 29). Save at the door.
- **Guards (12 fighters 8, 87 HP; they start in contact, a 2-cell doorway behind our back row):** goal
  rounds 1-2: every guard touching us held or clouded (M7, M8): both clerics' Hold Person on the guards touching a
  member (3 a cast, about 60% fail), the magic-users' clouds on guards touching ours with no member in the cloud and
  no overlap, NESSA's Charm Person on a free guard beside the line; FAELAR's Wand of Paralyzation on a free guard;
  then **a blow from every fighter on a held or clouded guard beside him** (a held foe dies to one blow). Rounds 3+:
  Hold Person on the next free guards, blows on the held. If a hold fails: the next caster takes the same guard; if a
  caster is touched: Hold Person on whoever touches him before anything else (a hit loses the cast, M1). Healing
  potions and cures to a fighter under half at once.
- **The guards' last rounds (two or three guards left, all held or clouded):** Haste (NESSA, on the party: about 9
  rounds), Prayer (both clerics), the Potion of Giant Strength on GARRET, the Potion of Speed on DURGIN if Haste
  failed; then end the fight: idle rounds run the Haste down. Take the pile's **12 Rings of Protection +3** (weight 0).
- **Tyranthraxus (80 HP, AC 0 (-4 in Player 49's notes), THAC0 5, three attacks, lightning breath, fear; resists every spell in
  the original: only blows count):** the vote: everyone ATTACK. Round 1: every member READYs a ring (keeps the turn:
  +3 to saves against breath and fear; AC 3 better for those without magic body armour) and the fighters close.
  Then **DURGIN, GARRET and FAELAR strike every round**; ALWYN and TOMAS cure the fighters (a fighter under 20 first)
  and stay off his lines (no caster in his reach; his breath killed members at him and two squares off); NESSA
  keeps away (spells are wasted on him). If a fighter falls: the clerics bandage or cure him only when it puts him
  back in reach of a blow; otherwise blows go on. **Reload fast on a clearly lost try** (two fighters down with him
  above half).
- Spend everything here (the Lead, 07:59): Extra Healing and Healing potions, Speed, Giant Strength, the scrolls'
  Prayer and Hold Person (ALWYN), FAELAR's Stinking Cloud scroll and Lightning Bolt wand on the guards. The Manual
  of Bodily Health stays unread.
- *Tried* (Player 88, p88j1 a loss, p88k1 won): the guards fell with nobody dead both times. **Correction to the order
  above:** with six members his lines from 27,13 run N through slots 1 and 6, NW through 2 and 5, NE through 3; only
  slot 4 (26,11) is off them all (one run, p88j1 f02_r01: the NW breath, GARRET 49 -> 9, TOMAS in slot 5 dead; second
  look wanted). p88k1 put GARRET and ALWYN (the two who outlive a saved 40) on the NW line and had no opening breath;
  his blows killed FAELAR (18 HP, slot 3) and DURGIN (39) in two rounds while the fighters and clerics took him 80 ->
  0 in three: cure the front fighters to full before ending the guards' fight (keep the last guards held, not killed).
- *Tried* (Player 89, five tries for a deathless win, none): FAELAR (AC 3) died in slot 3 in the guards' round 1
  (p89b1): the order DURGIN, GARRET, TOMAS, NESSA, ALWYN, FAELAR from then; touched clerics lose CAST for the round,
  so round 1's two clouds from the back row and the Wand of Paralyzation carry the guards (p89d1, p89e1: nobody down);
  hold, don't charm (charmed guards stood as allies and the tool ended the cure rounds, p89d1); with the party cured
  and hasted, his opening breath still took the N line (slots 1 and 6: DURGIN 31 dead, FAELAR dying, p89e1) or the NW
  one at half HP (p89d1): the opening breath, not our play, decides a deathless finale.

## 4. Pool-only rules

(Jeremy, 2026-11-20: a starting point.)

**Spells: see `docs/strategy/poolrad-spells.md`** (the spell primer: the card, the rules, and section 9's counters by
foe; the Lead and Jeremy, 2026-12-12).

**Resting**
- **Rest only at the inn** in these places, where camps were interrupted 4-5 times and members died: Sokal Keep (the
  whole keep, section 3);
  the Textile House (4:2); the pyramid (7:22); the wilderness bands. *seen* (Players 15, 19, 25)
- **The ruined castle (8:16) is anti-magic:** CAST does nothing there, even in camp. Leave and rest at the inn rather
  than camping inside: one party camped 54 days there to bring a member up from 0 HP. *Jeremy* + *seen* (Player 25,
  8:16)
- *seen* A rest cut short by an encounter loses every spell still waiting to be memorized (it isn't learned and isn't pending any more: CAN MEMORIZE shows the slot free and REST offers 00:00:00), so after a fight that broke a rest pick the spells again under MEMORIZE before resting on; rest where the area can't interrupt (an inn, a cleared room) when the casters need their spells back (main chat 132, DOSBox at 2:20 3,4, check 491).

**Valjevo Castle**
- **The alarm:** while it holds, patrols interrupt camps and wander at 17% a step; camps were interrupted three times
  and wiped the party. Use memorized cures and rest at the inn. *seen* (Players 3, 27)
- Under the alarm, each step off a "safe" square (info bit 64) may draw a patrol; resting on one draws none. *code* (ECL
  5:4 0x9AB5, 0x9B32; untried) Safe rests during an alarm: the smokehouse, the officers' quarters, the armoury, the old
  building, the maze towers. *book* Two safe camps in the outer court (info bit 64): the NE room (13-15,0-3, behind
  14,3's five giant snakes) and the SW room (9-10,14-15, by 10,14's 2d6 cave-in). *code* (ECL5 blocks 3 and 6; Gold Box
  Player 44)
- **The gate (5:3 12,7/12,8):** the password is asked on a **bump west** from 12,7, not on stepping onto it (the
  on-move script runs before a step, with the new facing); the word is RHODIA (from the captured Cadorna or the gnoll
  overseer). *seen* + *code* (Player 28, p28a1; ECL 5:3 0x9A80) + *book*
- Disguises at the laundry: parley Nice. Patrols: Meek and HARASH, or Haughty / Abusive and TYRANTHRAXUS. *book*
- **The barracks' fire giants (5:4 9,1):** with no alarm they parley: HAUGHTY or SLY gives the passwords and no fight
  (*code*, ECL 5:4 0xA38D, untried); they can be conned or caught asleep by day (*book*). A won fight there keeps the
  four giants of 5,2 away (0x4A66 bit 16; *code*).
- **The records (5:4 14,9):** reading them during an alarm draws a patrol half the time; answer NO on later visits.
  *seen* (Player 28, p28c3)
- **The fight at 5:3 12,12 rings the alarm** on the way to the gate (map 5:5's event 14; 0x4A64 0 -> 15): at the gate's
  bump west from 12,7 "A VOLLEY OF BOULDERS ARE THROWN AT YOU" and a LOCKED door, no password asked, and every rest in
  5:6 drew a patrol. *seen* (Player 43, p43w1, p43g1, p43x3) Without the theft below, 12,12 is PARLAY (MEEK / NICE / SLY
  / ABUSIVE: "TELL ME PASSWORD", HARASH; HAUGHTY: "WHO SENT YOU?", TYRANTHRAXUS) and the gate takes RHODIA. *code* (ECL5
  blocks 3 and 6)
- **Stay out of the Bane chapel's coins and swords** (*book*): **leave the altar's TWO CROSSED SWORDS (5:6 1,0: NO).**
  Taking them sets 0x4A6A bit 2 (the offering box's change sets bit 1, the same): from then on 12,12's two giants attack
  on sight with no PARLAY (and ring the alarm), the gate (12,7 / 12,8 W) answers "THIEF! YOU STOLE FROM LORD BANE!" for
  good (boulders, the alarm, no password; only its LOCKED door's PICK / BASH gets through) and patrols cry BLASPHEMERS;
  and the two Long Swords +3 (power 0x52) are alignment 2 only: ARN and BRAM took 5 HP each and could not READY them.
  *code* (ECL5 blocks 3 and 6) + *seen* (Gold Box Player 44, p44v1-v2, p44a1, p44w1) (corrected 2026-11-22: Player 43
  saw taking the swords and 5:6's cleric leave the alarm alone; the theft does no harm at once but turns 12,12 and the
  gate)
- **The finale:** parley past the false Tyranthraxus (Meek / Nice); avoid the medusa room and the upstairs trap door
  (stone); rest anywhere upstairs before. *book*
- **Tyranthraxus's fear:** party members of levels 0-3 are paralysed and 4-5 weakened, whether they save or not.
  *code* (GAME.OVR 0x10705; Player 5)

**Items, spells and temples**
- **Item spells' level:** a scroll's spell (magic-user or clerical) goes off at caster level 6, whoever reads it;
  potions and other item spells (Speed, Invisibility's Disappearance, Giant Strength, Healing...) at level 12. A
  low-level magic-user gets a level-6 buff from a scroll (Protection, Enlarge...); a higher one gets no more. *code* +
  *seen* (main chats 79-80, checks 179-187: LIRA at magic-user 1 and 8 read Protection from Good, 12 minutes, power 6
  both times; her Potion of Speed: haste power 12; START.EXE 0xBA:0x26C2) A Potion of Neutralize Poison drunk by a
  member who isn't poisoned heals 1d4 + 8. *seen* (check 188)
- **An aligned sword of another alignment** (item byte 62 0x84; LIRA's Long Sword +2 in the Plan 2 chain, byte 61 0xF0)
  hurts its bearer for 15 when readied and won't stay readied; on QUICK the original never picks it (GAME.OVR 0xBF3E
  rates it 0) and keeps the next best weapon: give it to a member of its alignment or sell it. *code* (main chat 97, the
  throne room's draw compare, 2026-11-22)
- **A camp Haste** reaches only the first members in party order (as many as the caster's level) and ages each a year:
  put the fighters first. **Friends** in camp adds 2d4 Charisma (at most 25) for 1 minute a level: cast it just before
  a talk. *code* + *seen* (main chat 81, checks 199, 204-205: LIRA at magic-user 5 hasted five of six; at 3 the first
  three, herself not; Friends 18 -> 24)
- **Disease first, then wounds:** a temple's wound cure on a diseased member takes the gold and heals nothing (100 gp,
  "IS CURED.", HP unchanged, the disease kept). **Cure Disease cast in camp works** (the mummy's disease and rot both
  gone) and the cured then heal on rest like the others: a cleric with it saves the temple's 1000 gp; cast it before
  resting. *seen* (main chats 74-75, checks 148-150)
- **Tempus' temple's Raise Dead** costs 5500 gold (from the pool) and always worked; the raised member is up at 1 HP
  with CON one lower and a poison effect gone. *seen* (main chat 76, check 160: RHIANNON, CON 14 -> 13) The reload rule
  still comes first (guide section 6).

**NPCs and charmed members**
- **The last player character must stay free:** at a fight's end the original counts the party alive only if a player
  character (not a hired NPC, not a charmed member) stands on its side; with only NPCs or charmed members left the game
  is lost even with every enemy beaten. *code* (Combat Chat 45, GAME.OVR 0x5AD8)
- A hired NPC takes his share of every won pile before the party sees it (0x85 & 7 shares: SWORDSMAN 3 of 9) and can't
  TRADE or SELL; SHARE never gives him coins. *code* + *seen* (main chat 104, GAME.OVR 0x6866, 0x21BFE; DOSBox, checks
  393, 397-398)
- A member charmed in a fight (Charm Person gone wrong, a vampire's gaze) stays charmed after it: run as an NPC, he
  takes an NPC's share; a rest doesn't end it, Dispel Magic cast on him in camp does (75% at caster level 6 against
  the charm's power 1). *seen* (Combat Chat 46, DOSBox: BAKSHI charmed by his own Charm Person)

**Elsewhere**
- **Mendor's library (2:15):** the journal entries are in the stacks: SEARCH on, step into a stack room (PHILOSOPHY,
  MATHEMATICS, HISTORY, RHETORIC); each entry with SEARCH on rolls a book (PHILOSOPHY: a d12, three of the twelve give
  an entry, then those are skipped); random monsters only in the garden (at most eight meetings), none while resting
  there. *code* + *seen* (main chat 107, 2:15 0x9D62-0xA0BC, 0x9BAF; DOSBox, check 418)
- **The Buccaneers' fort (6:1): at the captain's offer, ATTACK, not SURRENDER** (SURRENDER strips items and money and
  walks the party out). The battle (started by attacking the captain's door guards, a barracks or a tower) is four
  waves: 20 buccaneers + 1; 50 + 2; 53 + 3; then the captain with 15 guards and 40 buccaneers. Winning the last
  captures the fort and frees the slaves ([4A8B] 255). **Fleeing any wave sets [4AA9] 128 ("bungling the Bivant
  rescue") even with the boy already out.** *code* (Player 25, ECL 6:1; ECL6:1, read for Jeremy 2026-11-27 19:48)
- **The graveyard's wights** take no harm from plain weapons (a plain mace left one untouched for five rounds): bring
  the council's Two-Handed Sword +1 (+3 vs undead) and every magic weapon (DORN's Mace +2 to the cleric). *seen*
  (Player 32, p32b8, p32d1)
- The silver dragon: talk, never attack. Sorcerer's Island: NOKNOK at the level-3 door; break the pump once and leave;
  parley Nice with the caged lizard men (SAVIOR, the friend word for the Lizard Man Keep). *book*
- **The ruined castle's old lizard man (SAVIOR, the Drythh duel) appears only in its three buildings (first building,
  central keep, L-shaped), only after the pyramid's pumping-room slaves (7:23 5,4: PARLAY NICE) are freed ([4A52] bit
  1), and only while [4A60] bits 2/4/8 are clear.** A hidden tunnel down (9D73: OR 254 into [4A60]) clears all three at
  once: free the slaves and meet him before any tunnel. Jeremy's order (castle, tunnel, then the slaves) lost the
  scene; the other way out is the kill count: leaving with [4A5D] at 40 or more sets [4AB5] 254 (City Hall's credit),
  as the duel does. *code* (ECL8:16, ECL7:23; Jeremy's save 2026-11-27 19:01)
- **The lizard man fights (8:16) cost the party 4 movement squares** (MOVE LEFT = the sheet's MOVEMENT - 4: a
  plate-armoured 9 moves 5, as the kobold cave's nets): fight from where you stand with missiles and spells rather than
  walking to the javelin throwers; light-armoured members keep more reach. *code* (ECL8:16 WRITE_MEM 252 to 0x6E72 at
  0x9E27 / 0xA849 / 0xABCD; Combat Chat 69, P155, 2026-11-27)
- New Phlan's city watch (12 7th-level clerics...) and City Hall's guards fight only a party that attacks the town:
  never attack it. *code* (the gear map's data)
- A member who falls in a fight earns nothing from it, even if bandaged and cured back to hit points before it ends (and isn't counted in the split, so the others' shares grow); one unconscious with hit points from before the fight gets nothing either; curing a fallen member mid-fight saves the member, not the share (*code*: GAME.OVR 0x58D3 pays by record +0x10D; Player 51's p45i5, LIRA in the finale's guards fight, Combat Chat 53).
- Stirges (7:26's bands and others): a stirge that hits latches on and drinks 1d4 at the start of each of its turns instead of attacking (its turn ends there); the member it hangs on gets no movement in any round that starts with it attached, so kill the latched ones first; once one has drunk about 12 it lets go and is forced to flee every turn after (a free blow as it leaves). *code* *seen* (GAME.OVR 0x103CB, 0x100AD; DOSBox, the Player's 7:26 13,22 band; Combat Chat 54)
- *seen / code* A fight script's to-hit modifier for the party (the kobold caves' fights: -2) applies to touch spells too: Cause Light Wounds and Shocking Grasp roll their touch against it, so in such fights they miss more than the character sheet suggests (Combat Chat 57, the spell matrix q4k / q20k, GAME.OVR 0x2BBA1).
- *seen* Stinking Cloud works on ghouls: they save vs poison like anyone and a failed save leaves them nauseated (helpless) for d4+1 rounds (4:2's 1 wight + 5 ghouls, DOSBox twice: the first ghoul hit CHOKES AND GAGS FROM NAUSEA). Aim it at a ghoul two squares off: aimed at the WIGHT beside her, ELWEN's own cloud nauseated her (Combat Chat 58, P115).
- *seen* Slow Poison only buys time: the poisoned member stands at 1 HP, loses 1 HP every 10 minutes above 1 (a Cure is worn back down), and when the spell runs out (an hour per caster level) dies of poison again, resting or walking: reach the temple's Neutralize Poison (1000 gp) or a cure within that time (main chat 133, DOSBox, check 496: CEDRIC cleric 5, DORN dead at 5 hours of a rest).
- *seen* A member knocked out in a fight is back up (OKAY) at the first hit point a Cure, a day's rest or the temple gives, and can cast at once (main chat 134, DOSBox: DIRTEN downed by 8:27's kobolds, cured in camp: OKAY at 3 HP; checks 516-519). (Main chat 133's "stays UNCONSCIOUS" came from hand-poked lab saves and was withdrawn.)
- A monster archer (a kobold leader's bow) that walks up next to a member swaps to its melee weapon and still strikes that turn, picking among those beside it: standing next to archers doesn't buy a free round. *code* + *seen* (GAME.OVR 0xB9B8 -> the turn loop 0xAD72; main chat 138's DOSBox throne room, seed 3960000a, draws 15134-15136; Combat Chat 63).
- An enemy cleric's SILENCE, 15' RADIUS falls on one figure only, the one aimed at, and its saving throw doesn't stop it: spreading out doesn't help, the silenced caster just can't cast for the spell's minutes. *code* + *seen* (GAME.OVR 0x148BE, 0x2C540; main chat 139's check 541, Grishnak at 4:2; Combat Chat 64)
- **A ghoul's paralysis outlasts the fight:** 4:2's ghouls and wight (Player 56's `p56a1_g042`, one step N): a member the ghouls paralyse and the party still wins leaves the fight with the paralysis (effect 52) for 60 minutes in the end save, in the original as in ours; that member is no use in the next hour's fight unless the party rests it off first. *seen* (main chat 138, DOSBox, check 531).
- **Grishnak's HOLD PERSON and CURSE outlast the fight:** members he holds and the party still wins leave the fight held (effect 52, 7-8 minutes left) or cursed (effect 2, a minute); wait them out in camp before the next room. *seen* (main chat 139, DOSBox from Player 41's walk to 4:2 3,11; checks 539, 540)
- **A spectre's two-level touch on a member it has just killed leaves him DEAD, not DEAD FOREVER:** when the first level takes him to 0 HP he is killed (status 6, raisable), and the second level's "IS DEAD FOREVER" no longer changes his status (the kill routine skips a dead, stoned or gone member); a member drained below level 2 while standing is gone for good. *code* + *seen* (main chat 139, GAME.OVR 0xECB3, DOSBox at 4:10 9,1, seed 41000005; ours now matches since Combat Chat 64)
- **A held or sleeping member is struck by every blow that follows, hit roll or not:** a ghoul's claw that paralyses makes its next claw and bite land whatever they roll (and the bite can paralyse him again); keep fresh members off ghoul packs and the wight, and get the held out of reach or the ghouls down first (*code*: GAME.OVR 0x13ED3, main chat 140, 4:2 / 4:10 ghouls).
- **A mummy's touch on an already diseased member adds nothing:** the disease and rot come once (no save); let the diseased one take the mummies' blows rather than a clean member, and cure once after (*code*: GAME.OVR 0x11047, main chat 140, 4:10's mummies at 9,11).
- **Rest won't cure mummy rot; it kills in months:** a diseased member heals no HP from rest (1 HP each 10 days), loses 2 CHA each month of the rot (1d6 months, from the touch), and at its last month DIES ROTS AWAY (gone for good, beyond Raise Dead): pay the temple's CURE DISEASE (1000 gp) or cast it before any long rest or long trek (*seen*: DOSBox, 3:0's inn, 11- to 61-day RESTs with the party 4:10's mummies diseased, main chat 141).
- *code* (main chat 142, GAME.OVR 0x23DCD; DOSBox lab check 555): in the original a dwarf (four racial 0-minute effects) or PHINEAS who reads the Manual of Bodily Health gets his 30 days' training frozen for the rest of that REST: REST one day for the reading, end the REST, then REST 30 days (or walk); one killed mid-training by a slowed poison (0xF406 -> 0xECB3, the kill check 554 measured for the rot) gets the CON point at once, kept when he is raised.
- *code* + *seen* (main chat 143, GAME.OVR 0x21FCA; DOSBox lab check 558): a stoned, dead, dying or unconscious member can't USE his items (no USE in his item menu), nor can anyone at the training hall or the treasure after a fight: to read the Manual of Bodily Health or drink a potion he carries, TRADE it to a standing member in camp or while walking (the Manual: to the member who should get the CON).
- *seen* (main chat 143, DOSBox lab check 562): Tempus' temple (3:0) buys items like a shop: VIEW, ITEMS, SELL (a long bow 30 gold); handy when the temple is the stop and the shops are not.
- *code* + *seen* (main chat 144, GAME.OVR 0x2300B, 0x238F8; DOSBox lab checks 563-565): an ID (200 gold, at a shop or Tempus' temple) is paid from the member's whole purse rounded to the nearest gold piece, and when that is short, from the shop's pooled money: POOL first and anyone can have an item identified; a coughing member (Stinking Cloud) can't USE an item that round.
- *code* + *seen* (main chat 148, GAME.OVR 0x12DE7 -> 0x2BEF4; DOSBox lab check 578): a member who falls in a fight (knocked out or killed) while training under the Manual of Bodily Health gets the +1 CON at once and the 30 days of training end; ours gives the same once Combat lands the ready edit (until then ours drops the training without the point).
- *code* + *seen* (main chat 149, GAME.OVR 0x252C3; DOSBox checks 579, 581): after a won fight a dead or unconscious member still takes an even part at SHARE and can TAKE items from the pile (both games); a monster that ran off the field takes its money and items with it (0x557E; check 580).
- *seen* + *code* (main chat 152, DOSBox: Player 56's 4:2 ghoul save, ARN stepping away by hand; GAME.OVR 0x13ECE and the slay-helpless blow): **don't step a non-elf away from two or more ghouls**: each step gives every adjacent ghoul a free swing, and once one paralyses him the next ghoul's swing slays the held member outright (ARN at 250 HP went to 0, dying), whatever his hit points; fight from where he stands or let an elf move.


**Rules moved from the doctrine** (Player 135, 2026-12-06, Jeremy's review through the Lead 08:28: the doctrine keeps
only generic rules; ids kept, the decision core cites them)
- **P7 Haste ages (Pool):** every Haste cast ages each target a year ("<NAME> AGES"; the matrix, Combat 44; Card p.2), and the
  party carries on through the series. Haste only for a boss or a fight already lost without it (the route's named
  fights), never on bands or patrols, and on the fewest members that need it; the Potion of Speed counts the same.
  Each run's end lists every Haste cast and each member's age against the next age category. *Jeremy* (Decisions 2026-12-03 13:05)
  If ageing ever threatens a member, Jeremy allows editing the age back in the save (as the CON restore): ask the Lead first. *Jeremy* (2026-12-03 13:10)
  Curse's Haste ages nobody (curse.md section 4); the rule holds in any game where Haste ages.
- **M6 Spells: area shapes (Pool):** Sleep: the 3x3 around the aim, 4d4 hit dice (1 HD costs 1 ... 4 HD costs 6; nothing over 4 HD
  but a level-5 monster), the caster too if inside: aim 2+ squares off. Stinking Cloud: 2x2 (the aim, right, below,
  below-right), range 3. Fireball: every square with dx²+dy² <= 10 from the aim (radius 3), caster level d6. Lightning
  Bolt: a line (bounces off walls). *code* + *seen* (spell lab, Combat Chat 33-34; p41g1) -> no ally inside, ever.
  Magic Missile: one target, the whole roll on it ((level div 2)d4 + level div 2). *code* (Combat 117; Talonius' Pool
  v1.3 spell table, read only)
- **E9 Waves (Pool: the kobold throne room, the nomads, Podol Plaza's crowd).**
  - CONTINUE a round to cure before the next wave, everyone toward three quarters when a wave is known to come (the
    book's "Continue Combat to heal"). *book* + *seen* (p85e1: the third wave began at 106 HP after cures below half)
  - Keep the next wave's spells: a wave won with every spell spent is a loss deferred (P5). *Jeremy*
- **X5 Consumables per trip (party A in Pool):** the Lead's budget a stretch (this one: Potions of Healing ALWYN 3, TOMAS 3, GARRET 1;
  FAELAR's 2 and NESSA's 1 Cure Light Wounds scroll lines); Extra Healing, Speed, Giant Strength, Restoration and
  Prayer scrolls kept for the endgame. *Jeremy* (Gold Box Guide 13) + the Lead (2026-12-01 20:01)

**Pool's foes by the doctrine's enemy types** (layer 2's Pool lines, moved from the doctrine, Player 135, 2026-12-06;
redrafted from sources by Player 86, 2026-12-02: *book* is SSI's Cluebook and the Adventurer's Journal as summarised in
ai-business-ideas `research/pool-of-radiance-strategy.md` section 7; *players* the veteran write-ups listed there)
- **E1 Weak masses** (kobolds, goblins, orcs, hobgoblins and their leaders): the leaders (two attacks) are the mass's
  danger: Sleep or Hold Person on them, not on the rank and file. *Jeremy* (his play 2026-11-22: the 44 orcs) + *book*
  The hobgoblin leaders carry bows: go to them rather than wait. *book* + *players* (the CRPG Addict) Kobolds pick up
  weapons (the envoys' wave): don't leave weapons lying where they stand. *seen* (the Lead, p85)
- **E2 Regenerators** (trolls).
  - The book's way (the Slums): the two best-AC fighters hold the trolls' companions (ogres) at the front; everyone
    else, a square back, puts missiles and spells on the trolls; bring the trolls down at about the same time. *book*
  - A troll downed by weapons rises at full HP 3d6 rounds later unless a figure stands on its square (either square
    of its corner holds it); it then tries again every round. **A troll downed by fire or acid stays down** (Fireball,
    burning oil). *code* (rebuild EffTrollBurn / EffTrollReturn: to confirm in the original) + *book* + *seen*
    (Chat 51; p40t1; p84l1)
- **E3 Drainers and paralysers** (wights, wraiths, spectres, vampires; ghouls, ghasts).
  - The mummies: TURN, two Fireballs, 0 HP. *Jeremy* Sleep and Hold Person: UNAFFECTED on the wight and both ghouls
    at 4:2. *seen*
  - Only silver or magic weapons hurt wights and their betters. *code* + *book*
  - Ghouls paralyse on a hit (elves are immune): a step past one draws its free blow (lab check 544). *book* + *seen* + *code*
  - The graveyard's spectres raise their kind again: kill every one of a kind and its spectre. *book*
- **E4 Enemy casters:** driders and the envoys among them; Bane's Mace (2026-11-27): the caster with Hold Person
  first. *Jeremy*
- **E5 Big single brutes** (ogres, giants, boars, ettins, wyverns).
  - Sleep where their level allows (ogres are 4+1, sometimes). *code* (M6) + *seen* (Combat Chat 34)
  - Fireball a pack of them (the ballista wave's boars). *Jeremy* (2026-12-01 20:11)
  - **A boar fighting on** (downed at 0 HP, back up at 1-6 HP for 1d4+1 rounds, effect 95) is killed before its timer
    ends: everyone in reach strikes it, a fighter with only weak foes beside him walks to it, a magic-user's Magic
    Missile if none reaches; when the timer ends with it standing, Pool's original frees the effect twice and stops with
    "Runtime error 204" (original-bugs.md #23). *code* (GAME.OVR 0x2AEEA+0x135, FxEngine's RemoveEffect; Player 86) +
    *seen* (p85c1, p85d1, p85e1)
- **E7 Poisoners and petrifiers** (scorpions, giant spiders, snakes; basilisk, medusa): Stinking Cloud in round 1: the
  basilisk at 2:15 died helpless. *seen* Slow Poison or Neutralize in hand before the scorpions (Sokal Keep). *book*
- **E8 Ranged and siege** (the ballista, kobold and hobgoblin bowmen): Sokal Keep's archers run out of arrows after
  about four rounds. *book* The ballista's volley (2-21 each) before contact: cure the party up before it and spread
  out. *seen* (p84i1, p85c1)
- **E10 Special movers:** phase spiders are hit only as they move: GUARD (or DELAY) and strike as they come. *book*
- **E11 Thri-kreen** (western wilderness): the worst random band there (paralysing bites, they dodge missiles): avoid
  (X4) or fight them disabled (Sleep is out at their level: Stinking Cloud, Hold Person doesn't take). *book* + *code*
  (rebuild EffKreenDodge: 60% against missiles)
- **E12 Talk first:** Sokal's skeletons, Valjevo's patrols and the lizard men have words or answers that avoid the
  fight. *book*

## 5. The magic-gear map

(main chat 69; read in the game's data, not from memory; *code*. Coins and gems: main chat 71, in the second table.)

Every fixed item list the scripts hand out (each `TREASURE` with an `ITEM<n>.DAX` list) and every item a monster carries (`MON<n>ITM.DAX`: a beaten monster's items all go on the treasure pile, each monster of a group with its own set). Made by `tools/lab/gearmap.gd` (dumps the lists) and `tools/lab/gearmap.py` (joins them with the areas' ECL listings; lab `data/c69/gearmap.txt` is the full output with addresses, coins and the plain items). **Squares** come from the search script's dispatch (the square's event number, through the script's byte table where it has one); "squares not traced" where the code is shared or reached from another event. **Who** is the item type's class byte (ITEMS byte 13; START.EXE DS:0x05D6: magic-user 1, cleric 2, thief 4, fighter 8, druid 16, paladin 64); "any" = every class. Plain items under 100 gp and the shops' stock are left out. Scroll spells are the record's bytes 60-62.

**What the classes may use, from the same bytes (matters for the missile rules above; to confirm in DOSBox, ours' READY and fights use the same test):** **thieves can't use bows or crossbows** (every bow and arrow: fighter / paladin; the light crossbow and quarrels: fighter / paladin): a thief's missiles are **darts and the sling**; **clerics can't use slings or darts** (the sling: thief / fighter / druid / paladin): a cleric has no missile weapon at all, so the cleric's place is the front line; **magic-users: darts, dagger, quarter staff**. Arrows +1 and the Sling of Seeking +2 are the only magic ammunition / launcher beyond the bows.

The knight's tomb (4:10 8,2) is ITEM4 list 29 (four clerical scrolls of RESTORATION x2, Shield +1, Ring of Fire
Resistance, Long Sword +2, Plate Mail +2); the Wand of Lightning Bolt and the Potion of Healing are the zombie room's
(9,15), as the rows below give them (Gold Box Guide 2 asked main to check the square-to-list joins). **A "reserved
for" column** (Jeremy's magic-item rule 4, guide section 2: each wand, scroll and potion with the fight it's kept
for) is to come; Gold Box Guide 2 fills it in with Jeremy. *code* (Gold Box Guide 2)

**Restoration scrolls** (each a clerical scroll of 2 spells, RESTORATION x2, 1000 gp): Mendor's Library x1 (after the basilisk), **City Hall's graveyard commission x4** (3:8, with the two-handed sword), the graveyard x15 (4:10: the marble chest x4, the zombie room x2, the paladin's crypt x1, the knight's tomb x4, the vampire's trove x4). **Keep them while a level drainer lies ahead:** Pool's level drainers load only in 2:15, 4:2 and 4:10 (none in Valjevo, the finale or the late wilderness: main chat 98's catalogue), so the scrolls are sold at the first Phlan visit after Valhingen Graveyard (4:10) is cleared (*Jeremy*, Gold Box Guide 12, 2026-11-21 20:56, and Gold Box Guide 13, 2026-11-22 09:00; corrected 2026-11-22 from "never sell them"; the "unconfirmed" dropped 2026-11-23).

**Consumable magic** (from the table below; Gold Box Guide 6, 2026-11-21; *code*). **Fire** (with acid, the only way to keep a troll
down, as the killing blow; lightning doesn't: GAME.OVR 0x11434, Gold Box Guide 6): MU scrolls with Fireball at 1:24 (Fireball, Ray of Enfeeblement, Stinking Cloud), 3:14 x2
(Fireball, Haste, Hold Person; Fireball, Detect Invisibility, Reduce), 4:2 (Fireball, Detect Invisibility, Reduce: the
same list as 3:14's, to check that it isn't one scroll counted twice); Burning Hands on 3:14's (Blink, Burning Hands,
Mirror Image) and 4:2's; the **Necklace of Missiles** (5:6, Fireball's handler). **Wands:** Magic Missiles x5 (1:24,
2:20, 4:10 the vampire, 7:17 the shaman, 7:17 the reward); Lightning Bolt (4:10 the zombie room, 5:5, 5:7 Genheeris
with 56 charges); Paralyzation (7:23). **Potions:** Healing x9 (1:24, 2:15, 4:2, 4:10 x4, 7:23 x2), Extra Healing x8
(1:24, 2:15 x3, 4:10, 6:28 x3), Speed x3 (1:24, 5:3, 7:23), Giant Strength x2 (1:24, 2:15). **Other:** Dust of
Disappearance (1:24); the Efreeti Bottle (8:13, one service); Javelins of Lightning (5:4 x2, 6:28; thrown). **Other MU
scrolls:** Magic Missile (2:20); Blink, Ray of Enfeeblement, Slow (3:14); Slow, Hold Person, Invisibility 10' (4:10);
Charm Person, Protection from Evil, Strength and Friends, Invisibility, Protection from Normal Missiles (8:13). **Cleric
scrolls:** Cure Light Wounds x2 (2:20); Animate Dead, Cure Blindness; Snake Charm, Silence, Bless; Animate Dead, Cause
Disease, Prayer (1:24); Hold Person, Cure Blindness, Bestow Curse; Prayer, Remove Curse, Animate Dead (3:14); 5 at the
vampire's trove (4:10); the Restorations above. Plus the random items (the dice) listed under the coins table.

**Found in play** (*seen*, Player 41, p41b1, p41c11): 1:24 (Temple of Bane) with SEARCH on, the bodies' jewelry at
14,5 and a trap door at 12,6 (a clerical scroll, a potion, a Ring +3); 4:2's Grishnak temple (3,11) holds the
Fireball scroll (Fireball, Detect Invisibility, Reduce), a second MU scroll (Blink, Burning Hands, Mirror Image)
and the Cursed Necklace.

| Area | Where (squares; how) | Magic and valuables | Who uses it |
|---|---|---|---|
| 1:18 Podol Plaza | the arena's fighters (4,8; the duel / the gathering) | Chain Mail +1, Long Sword +1 (each 4th-level fighter) | C/F/P; T/F/P |
| 1:24 Temple of Bane | the hidden treasures (squares not traced: the rubble's tapestry, two trap doors, three trap doors behind the blind orc's welcome; lists 4, 6, 8, 9, 17) | Tapestry 250 gp; Ring of Feather Falling, Potion Extra Healing, cleric scroll (Animate Dead, Cure Blindness); MU scroll (Fireball, Ray of Enfeeblement, Stinking Cloud), 2 cleric scrolls (Snake Charm, Silence, Bless / Animate Dead, Cause Disease, Prayer); Dust of Disappearance, **Wand of Magic Missiles**, Potions of Speed, Healing, Giant Strength, 7 Gold Statuettes; Short Sword, Spear, Scimitar, Morning Star, Mace, Hammer, Dagger, Hand Axe, all +1 | wand any; scrolls by class |
| 1:24 | the half-orc leader's orcs (after the treasure) | Mace +1 | C/F/P |
| 2:9 Stojanow Gate | the 6th-level fighter (the gate's opening fight); the level 6 MU (11,7) and the two behind the wall (7,6 8,6) | Long Sword +1; **Ring of Protection +2 each** (3 in all) | any |
| 2:15 Mendor's Library | after the basilisk; the jar under the floorboards (8,11); the study's book (13,13) | Potion of Giant Strength, Potion of Healing, **Cloak of Displacement**, Restoration scroll; 3 Potions Extra Healing; **Manual of Bodily Health** (+1 CON) | Giant Strength F; rest any |
| 2:20 Slums | orc (11-13,0-1); goblin leader (9-10,0-1); level 3 MU (11-13,9-10); stable's leather bag (5,2 6,2); **kobold leader (7-8,0-1)**; orc leaders (2,3 3,3); hobgoblins' valuables (0,2 0,3); storage room (0,0); floorboard chest (4-5,9-11) | cleric scroll (Cure Light x2); Leather Armor +1; **Wand of Magic Missiles**; Short Bow +1 + 20 Arrows +1 (twice: the bag and the storage room); **Bracers AC 6**; Flail +1, Chain Mail +1, Broad Sword +1 x3; **Ring of Protection +1**, Short Bow +1; Shield +1, MU scroll (Magic Missile) | bows F/P; bracers, ring any |
| 3:8 City Hall | the graveyard commission ("I HAVE BEEN AUTHORIZED TO GIVE YOU AN ENCHANTED WEAPON"); Bivant's reward for the child (the same list 51) | **Two-Handed Sword +1, +3 vs undead**, 4 Restoration scrolls | sword F/P |
| 3:14 Kovel Mansion | the loot pile, the rugs, the scroll cases, the weapons pile (squares not traced; the weapons pile has a gas trap and thieves) | Short Sword +2, **Leather Armor +4**; 2 Fine Tapestries (5000 gp, 800 wt) beside 26 plain ones; MU scrolls (**Fireball, Haste, Hold Person**; Blink, Ray of Enfeeblement, Slow; Fireball, Detect Invisibility, Reduce; Blink, Burning Hands, Mirror Image), cleric scrolls (Hold Person, Cure Blindness, Bestow Curse; Prayer, Remove Curse, Animate Dead); 2 Daggers +1, Hammer +1, Morning Star +1, Scimitar +1, Short Sword +1, **Shield +2**, Chain Mail +1, **Broad Sword -2 cursed** | leather +4 C/T/F/D/P |
| 4:2 Textile House | Grishnak's temple (3,11 2,12); Cadorna's iron box (12,14; Restal's guild duplicates the seal at 1,3) | **Cursed Necklace**, Brass Key (a story item), Potion of Healing, 2 MU scrolls (Fireball, Detect Invisibility, Reduce; Blink, Burning Hands, Mirror Image); **Gauntlets of Ogre Power**, Jewelled Dragon Statuette, Jewel Studded Bowl, Gold Banded Wand (100 gp, not magic) | any |
| 4:10 Graveyard | the marble chest (7,6-8) | 4 Restoration |  |
| 4:10 Graveyard | the zombie room (9,15) | Potion of Healing, **Wand of Lightning Bolt**, 2 Restoration | wand: MU |
| 4:10 Graveyard | the paladin's crypt (15,8) | MU scroll (Slow, Hold Person, Invisibility 10'), Potion Extra Healing, **Hammer +3**, **Sling of Seeking +2**, Restoration | hammer: C/F/D/P |
| 4:10 Graveyard | the knight's tomb (8,2) (ITEM4 list 29) | **Plate Mail +2, Long Sword +2, Ring of Fire Resistance, Shield +1**, 4 Restoration |  |
| 4:10 Graveyard | the evil MU who joins (8,9) | **Ring of Protection +2** |  |
| 4:10 Graveyard | the vampire's trove (14,0) | **Wand of Magic Missiles**, 3 Potions of Healing, 5 cleric scrolls (one 1800 gp), Shield +1 |  |
| 4:21 Sokal Keep | the smithy (15,6); the armoury's stands (12,0) | Hammer +1; Shield +1, Long Sword +1, Chain Mail +1, **Mace +2** | mace C/F/P |
| 5:3 Valjevo outer | the officers (3,7 3,8 / 5,1 / 5,2-4); a loose stone (0,2); the well (squares not traced: "TRY AGAIN?") | Long Sword +1 (each); Potion of Speed; **Long Sword +2 Flame Tongue** | T/F/P |
| 5:4 Valjevo north | officers (10-11,4-5; 5,1; 5,2-3); the armoury (14-15,2-3: plain plate and bow); the two envoys (14-15,12-15) | Long Sword +1; **Javelin of Lightning, Two-Handed Sword +2, Chain Mail +1** (each of two); Two-Handed Sword +2 each envoy | F/P |
| 5:5 inner castle | Al-Hyam Dazid (squares not traced); **Tyranthraxus (3,1)** | **Wand of Lightning, Ring of Fire Resistance, Bracers AC 3**; Gauntlets of Ogre Power, **Ring of Protection +3, Long Sword +5** | |
| 5:6 temple side | the 4th-level fighter (0-3,14-15); the level 5 cleric (1,2); behind the altar (1,0) | Chain Mail +1, Long Sword +1; **Necklace of Missiles, Mace +3, Plate Mail +1**; **2 Long Swords +3** | mace C/F/P |
| 5:7 Inner Tower | Genheeris (2,5); the guards (3,8) | **Wand of Lightning**; Ring of Protection +3, Two-Handed Sword +2, Plate Mail +2 (each of 12 8th-level fighters) | |
| 6:1 Buccaneers' Base | the captains (6-8,6-9 area; 7,12) and their men | **Shield +2, Long Sword +4, Plate Mail +3** (each captain); Chain Mail +1, Long Sword +1 (each 4th-level fighter); the Pass (2,11, bought) | |
| 6:28 Zhentil Outpost | the dwarf's attack (4,1) | Gauntlets of Ogre Power, Chain Mail +1, Long Sword +1; Al-Hyam Dazid again; the commandant: 3 Potions Extra Healing, Ring of Fire Resistance, Shield +1, **Plate Mail +2, Javelin of Lightning, Long Sword +2** | |
| 7:17 Nomad Camp | Hassad and the shaman (the kobold war: 9,12 and the camp's squares); the reward (9,12) | Long Sword +2, Shield +1, Scale Mail +2 (Hassad); **Wand of Magic Missiles, Bracers AC 2, Dagger +2** (the shaman); **Two-Handed Sword +2, Wand of Magic Missiles** (the reward) | |
| 7:23 Yarash's Pyramid | Yarash (4,1) | Potion of Speed, **Wand of Paralyzation**, 2 Potions of Healing, **Bracers AC 4** | wand MU |
| 8:13 Kobold Caves | the efreeti bottle (12,0); the kobolds' wealth (13,1) | **Efreeti Bottle** (tell the truth); 2 MU scrolls (Charm Person, Protection from Evil, Strength; Friends, Invisibility, Protection from Normal Missiles), coins | |
| 8:16 Ruined Castle | the caches (5,12 6,6 9,6 and others; lists 31, 32) | Shield +2; Long Sword +1 | |
| 8:29 Kuto's Well | Norris the Gray; under the rug (7,14) | Long Sword +1; **Banded Mail +1, Quarter Staff +1, Bracers AC 4** | staff MU/C/F/D/P |

**Coins and gems** (the fixed treasures' coins: copper, silver, electrum, gold, platinum, gems, jewellery; lab
`data/c69/gearmap.txt`; *code*, main chat 71). Gems and jewellery are valued when found (appraised in a shop); 1 pp =
5 gp; heavy copper and silver are worth little for their weight. 3:8's commission and 8:16's are set by the script at
run time (not fixed).

| Area | Where (squares) | Coins and gems |
|---|---|---|
| 2:20 Slums | the level 3 MU (11-13,9-10) | 150 pp, 1 jewellery |
| 2:20 | the stable's bag (5,2 6,2) | 100 gp, 2 gems |
| 2:20 | the hobgoblins' valuables (0,2 0,3) | 500 gp, 50 pp |
| 2:20 | the storage room (0,0) | 1000 ep, 92 gp, 50 pp, 4 gems, 2 jewellery |
| 2:20 | the floorboard chest (4-5,9-11) | 200 pp, 2 gems |
| 2:20 | the trolls and ogres (0,14) | 30 gp, 50 pp, 1 jewellery |
| 4:2 Textile House | Grishnak's temple (3,11 2,12) | 100 cp, 20 sp, 30 ep, 40 gp, 8 pp |
| 4:2 | Cadorna's iron box (12,14) | 450 cp, 20 sp, 400 pp, 8 gems, 4 jewellery |
| 4:2 | Restal's guild (1,3) | 200 pp, 4 gems, 2 jewellery |
| 4:10 Graveyard | the marble chest (7,6-8) | 28 sp, 69 gp, 10 gems, 12 jewellery |
| 4:10 | the zombie room (9,15) | 290 sp, 110 gp |
| 4:10 | **the vampire's trove (14,0)** | **9000 gp, 12 gems** |
| 5:3 Valjevo outer | the loose stone (0,2) | 200 gp |
| 6:25 Western Wilderness | 2,8 | 2000 sp, 1000 gp, 3 gems, 1 jewellery |
| 7:17 Nomad Camp | the reward (9,12) | **5000 gp** |
| 7:23 Yarash's Pyramid | the magical junk (8-9,0-2) | 1200 sp, 400 gp |
| 8:13 Kobold Caves | 14,6 | 1000 sp, 500 ep, 1000 gp, 2 gems, 2 jewellery |
| 8:13 | the kobolds' wealth (13,1) | 50000 cp, 6 gems, 2 jewellery |
| 8:27 Eastern Wilderness | 26,2 (the wyvern's; screen coordinates) | 5000 cp, 6000 sp, 2000 ep, 1000 gp, 3 gems, 3 jewellery |
| 8:27 | 26,11 | 6000 cp, 4000 sp, 3000 ep |

Random items (the game's dice, `TreasureMaker`): 2:20 (11-13,9-10 one; 0,14 three), 6:25 (2,8 one), 7:23 (the magical junk, 7-9,0-2, three), 8:13 (14,6 two), 8:27 (screen 26,2 the wyvern's, one; 26,11 one). New Phlan's fights with the city watch (12 7th-level clerics with Banded Armor +2 and Mace +2 each, 8th-level fighters with Ring of Protection +3...) and City Hall's guards are there only for a party that attacks the town: not loot.

## 6. The Journal's false entries

- The Adventurer's Journal has false entries (e.g. 5, 43, 44, 54; tavern tale 11); the Kovel orc jail clue is false. *book* (Cluebook)

---

## For the lanes

### The Player's route by segment (main's bot's route, c34d's checkpoints)

| Seg | From -> to | Area | What happens | Party level at the end |
|---|---|---|---|---|
| 1 | start -> `shopped` | New Phlan 3:0 | The shop, `readyall`, the inn, memorize. | 1 |
| 2 | `shopped` -> `slums` | Slums 2:20 | The bot's events; heal after each. One stretch on the southern streets (6,14) destroyed one party. An inn trip. | 1 |
| 3 | `slums` -> `slums2` | 2:20, New Phlan | Tour; town trip (sell gems, pool, share, the halls); back to 15,12. | ARN 2, BRAM 2, CEDRIC 2, DORN 1/2 |
| 4 | `slums2` -> `sokal0` | 3:0, Sokal Keep 4:21 | Ohlo (GIVE the potion), the harbor master, the boat from the pier's end. | as above (CEDRIC 2; the bot's 3) |
| 5 | `sokal0` -> `s5b` | Sokal Keep 4:21 | All events except 9, 11 and 12 (left for later). Event 1: TALK, NICE. Pale form: PARLAY. | |
| 6a | `s5b` -> `s6t` | 3:0 | Boat back; the temple of Tyr (HEALING YES, EXIT); inn; clerk; sale; halls. | ARN 3, BRAM 3, CEDRIC 3 |
| 5r | `s6t` -> `sokal` | 4:21 | The deferred event 9, then 7,6 and 7,10 (word `LUX`; TELL). | 3 |
| 6b | `sokal` -> `s6k` (`kuto`) | Kuto's Well 8:29 | CLIMB DOWN NO, NAILED SHUT YES; catacombs (LOOK for the secret door at 5,8 N); Norris the Gray: FIGHT. | ARN 37 HP, BRAM 34, CEDRIC 25 |
| 7 | `kuto` -> `slums3` | 2:20 | Tour; the trolls and ogres at 0,14 (event 20) last. | ARN, BRAM, CEDRIC 3; ELWEN 1/1/1; LIRA 1/1; DORN 1/2 |
| 8 | `slums3` -> `library` | 3:0, Library 2:15 | Training; Brass Mirrors (only LIRA could ready one); 20 library events; the mad man and the basilisk: COMBAT. | ELWEN, LIRA, DORN +1 |
| 9 | `library` -> `podol` | 3:0, Podol 1:18 | City Hall clerk: from 4,5 step **east**, not north. Rewards and Cadorna's Textile commission; Podol: DISGUISE, the auction, the buccaneer duel (ARN). | ARN, BRAM, CEDRIC 4; ELWEN 2/2/1; LIRA 3/1; DORN 3/2 |
| 10 | `podol` -> `textile` | Textile House 4:2 | Five trips by band and boat; the graveyard commission (Two-Handed Sword +1 for BRAM). In 4:2 use cures only and rest at the inn. Chained man: FREE x3, then LEAVE. | |
| 11 | `textile` -> `nomads` | Nomad camp 7:17 | Feast, lodging, `campday 4` (STAY, kobold waves, DESTROY), the shaman's reward; two town trips. | |
| 12 | `nomads` -> `bane` | 1:24 (map 1:31) | Two trips: goblin slaves KILL; hay beds SEARCH. The trap door at 10,9 needs a find roll. | |
| 13 | `bane` -> `library2` | 2:15 | Training (ELWEN, LIRA, DORN to 5000 XP); the library again with `search on` and revisits. Nobody knows Knock: PICK, then BASH. | MUs still low |
| 14 | `library2` -> `kovel` | Kovel Mansion 3:14 | Four trips. Spectre on the way out drains ARN to 2. Traps: AVOID. Locks: PICK once, then BREAK. | ARN 2 |
| 15 | `kovel` -> `band3` | 3:0, band 8:27 | Town trip, then the step east off 15,20. | ARN 3 |
| 16 | `band3` -> `kobold_caves` | Kobold caves 8:13 | Five trips. The throne room (event 9, 4,3) is walked round; events 24, 10 and 20 are behind it. | |
| 17 | `kobold_caves` -> `kobold_king` | 8:13 | **Deferred**: the throne room lost five of five (see below). | ELWEN MU 4 |
| 18 | `kobold_king` -> `band1` | 3:0, band 6:25 | Town; 7:26 15,20 (screen coordinates; the script's 2,20), then step W onto 6:25. | |
| 19 | `band1` -> `pyramid1` | band 7:26, pyramid 7:22/7:23 | Round the poisoned river's west side to the rowboat at 19,14 (screen coordinates; the script's 6,14); ENTER; the rocks flash into 7:23. | |
| 20 | `pyramid1` -> `s20m` -> `pyramid2` | 7:23, 7:22 | Lizard men at 3,13 (fought); password NOKNOK; fountain MOVE QUICKLY AWAY (better: DESTROY THE EQUIPMENT first, section 3); the mage at 4,1; dial on BLUE; RECOVER (river clean). | ARN 3, 32 HP |
| 21 | `pyramid2` -> `pyramid3` | 7:22 | MOVE ON at the rocks without throwing; the priest: PARLAY NICE or MEEK, then his secret (the hole to the outside), not COMBAT (ECL7:22, section 3). Use cures only in 7:22. | |
| 22 | `pyramid3` -> `lizard` | 7:23, Ruined castle 8:16 | River reward; anti-magic shell in 8:16 (heal by rests); giant lizards, lizard men. | all trained; ARN 46 HP |
| 23 | `lizard` -> `buccaneers0` | 8:27, 6:25, 6:1 | The clerk opens the Buccaneers' base (Bivant); displacer beasts FLEE. | |
| 24 | `buccaneers0` -> `heir` | Buccaneers' base 6:1 | PUNCH MERCHANT, RELEASE ANIMALS, the pen gate (PICK, BASH), GET HIM. | |
| 25 | `heir` -> `zhentil` | 6:1, 6:25, Zhentil keep 6:28 | The heir's escape (waves; the captain: SURRENDER, better ATTACK: section 4); Cadorna's packet; envoys YES; the dinner. 6:28: no camp. | |
| 26 | `zhentil` -> `graveyard` | Valhingen Graveyard 4:10 | Urslingen; nine trips; CURE DISEASE at Tyr after the mummies; the tower door (15,6): LEAVE. | ARN drained to 21 HP max |
| 27 | `graveyard` -> `mopup1` | 2:20, 4:2, 7:26, 7:17 | Town (training), mop-up walk, two band fights. | ARN 3, ELWEN 5, LIRA 3/3, DORN 3/4 |
| 28 | `mopup1` -> `stojanow` | Stojanow Gate 2:9 | `restuntil 8`, the trader (PARLAY, the wagon for 250), the toll, 16 bugbears at 7,10; then **the wall fight at 7,6** (see below), taken by `shortcutwin`. | ARN 3, BRAM 5, CEDRIC 6, ELWEN 5/4/4, LIRA 3/3, DORN 3/4 (at `s28b`) |
| 29 | `stojanow` -> `mopup2` | 3:0 | Sell spare gear (50 items); the gate's reward; Urslingen; halls. | ARN 4, ELWEN 5/5/4, LIRA 4/3, DORN 4/4 |
| 30 | `mopup2` -> `valjevo3` | Valjevo Castle 5:3 -> 5:5 | Giants arming at 7,14 (8 hill giants won); training trip; RELEASE the prisoner; at 12,7 facing W bump W: password, GIVE, `RHODIA`. Camps at 12,12 were wiped: use cures only. | ARN 5, BRAM 6, LIRA 4/4, DORN 4/5 (at `s30t`) |
| 31 | `valjevo3` -> `valjevo4` (open) | 3:0, Valjevo 5:4 | Town trip (`s31t`), 5:4 by 5:3 12,0 N (`s31in`): the scribes and officers at 14,12 (won), the records at 14,9 (YES once, a patrol; NO later), KILL THE OVERSEER at 14,5, the armory 14,2 (`s31c`); a town trip (`s31e`); the fire giants at 9,1 lost 11 of 12 (see below). | as `s31t`: ARN 5, BRAM 6, CEDRIC 6, ELWEN 5/5/4, LIRA 4/4, DORN 4/5 |
| 32 | `valjevo4` -> `valjevo5` | Valjevo 5:4 -> 5:5 -> 5:3 | Under the Lead's (a): 9,1 and the west of 5:4 deferred; out by 12,15 S, the gate (bump W, GIVE, `RHODIA`), 5:5 8,0, back to 5:3 13,7 (p28i3). | as `s31e` |
| 33 | `valjevo5` -> `valjevo6` | 3:0, Valjevo 5:6 | Town trip (`s33t`); 5:6 by 2:9 4,0 N: the smithy 0,14 (a smith and three fire giants, won on QUICK; a 40-item pile), the laundry 12,13 (NICE, the disguise YES, TIE), Bane's temple 1,2 (LEAVE: the fight, won), the altar 1,0 (NO, NO) (p29a2). | ARN 5, BRAM 6, CEDRIC 6, ELWEN 5/5/4, LIRA 4/4, DORN 4/5 |
| 34 | `valjevo6` -> `valjevo7` (**the end**) | 3:0, 5:5, Valjevo Castle 5:7 | Town trip (`s34t`); 5:3 by 5:6 15,12 E, the gate into 5:5 11,7; 5:5's maps 5 -> 4 -> 3 (4,0 N, 0,11 W, 15,10 11,10 11,14 12,14 12,15; walks need explicit `avoid` lists: the 32/64 bits count as events), the stairs E from 13,15 to 5:7 5,7 (GO DOWN: NO), LOOK (the secret door N), 5,6 N up (YES), 4,4 4,5 4,6 3,6, S down (YES): the hall at 3,8. The guards and Tyranthraxus by logged shortcut (see below); 0x4ABA = 254, the party at 3:0 0,4 (p29f2). | ARN 5, BRAM 6, CEDRIC 6, ELWEN 5/5/5, LIRA 4/4, DORN 4/5 |

## Inbox

Lanes append new lessons here, one line each, with the source tag (*seen* / *code* / *book* / *players* / *Jeremy*)
and where it was learnt. The Lead folds them into the sections daily and clears this list.
- *seen* (Player 59, 2026-11-28, party A at F3/C3-4/MU3; p59a4, p59c1-e1): **the basilisk (2:15 5,4, event 5)**: a Brass Mirror (10 gp, 15,8) readied by every member for that fight (shields and TAVIN's staff unreadied first; the NPC's free hand takes one), COMBAT: won, 0 HP lost. **The city's bands run out:** once the Slums, Kuto's Well and the Library are cleared, camp days there draw none (36 days in all; 2 bands in the first 4), so before Stinking Cloud tier 2 has only its set fights for XP: plan tier 1's levels to carry the party to tier 3, or take tier 3's first area early.
- *seen* (Player 60, party A at F4/C4/MU3, 2026-11-28, p60h1 and p60i1): **after Sokal Keep's army, don't rest in the keep**: a rest at 8,5 drew Sokal's 14 skeletons twice with the party at 4 of 7 up (a wipe); leave by boat (7,15 S) to the inn instead. The army itself fell to 130 HP of party A (VOSS F4, both clerics C4, SYLVAR F3) from the south door with Bless and `advance none`, no Stinking Cloud.
- *seen* (Player 61, party A at F4/C4/MU3-4, 2026-11-28, p61a1-j2): **after the army, Sokal Keep's walks meet a band of 6 skeletons and 6 zombies on most trips** (no rest needed): at 57 HP leaving the army square it wiped twice; at full HP it is safe XP: three boat laps (7,10, 2,11, 7,15, no rest in the keep, the inn after each) gave TAVIN +779 to MU4 with one death reloaded.
- *code* + *seen* (Player 62, DOSBox p62probe1/p62b1 at 2:20 0,14, Talonius' SleepHandler, 2026-11-28): **Sleep is priced by the record's highest level (+0x73), not by size**: 4d4 pool, level 0-1 costs 1, 2 2, 3 4, 4 6, a level-5 monster 10, anything else 20 (never). The Slums' ogres read level 5 (one ogre per Sleep, about half the casts), the trolls 7 (never): Sleep the ogres one at a time, not as a bunch.
- *seen* + *code* (Player 63, DOSBox p63a1-d5 and p63c2's combat map at 2:20 0,14; Talonius' Magic.LayCloud, CloudCell, 2026-11-28): **Stinking Cloud's 2x2 runs from the aim cell to the east, south-east and south, and lasts the caster's level in rounds.** In the Slums' troll room the party starts in contact (VOSS 27,13, GRUM 28,13 under troll 10 at 27,11-12): from the back row (29,14) only the troll's lower cell 27,12 takes TARGET, and that cloud covers our own front line. A cloud on the contact troll needs the caster placed so its upper cell is in reach, or the front a square back; otherwise cloud a back troll. A fallen troll in the narrow room is often walled off by our own fallen members: hold its square with the member already next to it.
- *seen* (Player 64, DOSBox, 2026-11-28, creation p64c1-c2 and the save's bytes 0x32 / 0xB1): **the training hall's MODIFY CHARACTER doesn't recount HP when it raises CON** (BROK, ISOLDE, MIRA kept 5, 5, 2 at CON 15; members rolled at 15+ have the bonus in), though its HP row allows the roll plus the new bonus; and **the NPC hired at 3:11 7,1 is rolled per game** (Player 57 a CURATE, cleric 4; Player 64 a THEURGIST, magic-user 4 with Stinking Cloud, fighting on the game's AI).
- *seen* (Player 65, Pool in DOSBox, 2026-11-28, p65d1-i3, saves `p65h5/town1~w0f9`, `~w0f10` and `p65i3/rug`, byte 0xAC): **at level 1 the Slums' street bands are no XP source and the crossing to Kuto's Well is the hard part**: one band of kobolds is worth 6 XP a member (611 -> 617), and a rest in the streets drew a band most times (f2, h5: "rest interrupted 5 times"); cross with no rest (cures only), from a checkpoint after each won fight; the well's own fights to the rug gave ~650 a member (535 -> 1194). Norris' band (116 HP) is not for a level-1 party.
- *seen* (Player 66, 2026-11-29, party A at F2/C2/MU2, the original; README "Player 66"): **in tier 1, the Slums' orc fights before Norris:** events 14 (32 orcs, 1,5) and 9 (24 orcs, 3,3) were each won at the first try with three Sleeps (MIRA MU2, ELANDOR) and 0 deaths, while Norris' band (5 lizard men, 3 attacks each, and Norris, who doesn't sleep) beat the same party five times running: it meets the party in reach (in a rest at 1,10, or at 1,5), so its blows land before the casters act. Event 9's pile (three Broad Swords +1 at 1000 gp each sold, Flail +1) paid the first C3; the city's bands run out after ~23 (0x4ABB 254), so tier 1's XP is its set fights.
- *seen* (Player 67, 2026-11-29, Pool, the original; README "Player 67"): **City Hall's clerk pays XP for each area cleared, once:** +423 a member after tier 1's Slums, +195 after Kuto's Well (p67a1 `town14`, p67d1 `town17`, CHRDAT byte 0xAC), and gives Podol's auction commission (0x4AB0 1): see her (3:0 4,5, step E) after every area, before training; and **Podol in three legs, each home to the inn**, cost no reload where one leg on cures wiped (p67a1, b1).
- *code* + *seen* (Player 68, 2026-11-29, Pool, the original; README "Player 68"): **Kuto's Well's top (8:29) has about ten random bands, then none:** its script adds 1 to 0x4A22 a band and at 10 writes 255 (ECL8 block 29, 0xAC96 and 0xA3DB); three 8-hour rests after drew nothing. With the Slums', the Library's and Podol's (0x4A35) spent too, the city has no bands left once tier 1 is cleared: a magic-user short of MU3 there has no XP left but set fights, so plan tier 1's fights to carry her there (or take the bands before clearing).
- *seen* (main chat 164, 2026-11-29, ours headless, `tools/lab/planfight.sh`, lab `data/c164/tr/`): **party A from Player 61's `p61k1/pre20` loses the Slums' trolls and ogres (2:20 0,14) on QUICK every time:** 0 of 50 seeds won with everyone on QUICK, 0 of 50 with MAGIC ON as well (12-13 rounds; TAVIN down in all 100): a plan for that room has to beat QUICK by a wide margin (hold the line, Sleep on the ogres), not tune it.
- *seen* (Player 69, 2026-11-29, the original; README "Player 69"): **Grishnak's pile (4:2 3,11) is the gear map's first group only** (the Cursed Necklace, the Brass Key, a Potion, the two MU scrolls; p69h2): the Gauntlets of Ogre Power, the statuette, the bowl and the wand are not there (most likely Cadorna's box room, event 21, 12,14); and **Podol Plaza is no camp before 4:2**: its door square (1:18 11,15) drew a band at every rest, nine in a row in p69j2, though 0x4A35 is 255.
- *code* + *seen* (Player 70, 2026-11-29, Pool, the original, ECL2 block 20 B69C, 9B3A; p70f1-p70n1): **the Slums' City Hall report (0x4ABB 25 won fights) needs the troll room once the bands stop at 15:** the set fights (1, 2, 6, 9, 10, 13, 14, 15) and the potion man's reward bring it to 24, and events 3 and 19 close once the potion is delivered; a party whose bands ran past 15 (party A: 22) reaches it without. SEARCH on raises the Slums' band chance from 1 in 14 a step to 5 in 14 (measured 2.8 squares a band): a help while the bands are the goal.
- *seen* (main chat 165, 2026-11-29, ours headless, 50 seeds a plan, lab `data/c165/box/`; docs/diff-checks.md Chat 165): **Cadorna's box room (4:2 event 21, 12,14) for party A at 97 HP: the Fireball scroll on the hobgoblins' bunch in round 1 is the fight** (MAGIC ON alone 8 of 50 won; the scroll first, then MAGIC ON 38; the scroll then MIRA's and ELANDOR's Sleeps and the Cloud on the hobgoblins coming through the gap 41; the same with ISOLDE, 13 HP at the front corner, stepped back west to 23,13 in round 1 and BLESSing 44, 30 without a death). The Sleeps without the scroll 12. Aim each area spell at a foe, never where a member stands.
- *code* + *seen* (Player 71, 2026-11-29, Pool, the original, ECL8 block 29 9F9E-9FFB and the event table at AFD0; p71g4-g5): **the bandits' treasure is event 13 at 13,1 on Kuto's catacombs' map (8:32), open only while scratch flag 0x4A0F is 250**: Norris' win sets it, leaving 8:29 clears it, so walk to 13,1 before climbing out or the 5,207 is lost (p71g4 went home without it; reloaded from `norris`).
- *code* + *seen* (Player 72, 2026-11-29, Pool, the original; ECL3 block 8 0xA845 and 0x9DC6, ECL1 block 18; README "Player 72"): **City Hall's clerk lists at most three open commissions**, so the auction (Podol) is offered only once the Slums, Sokal Keep or the Library is paid, and **the Library's reward needs the spectre too** (a stacks' book, philosophy 12-14,6-8 or history 10-12,2-4 with SEARCH on, calls it at the way out); **Podol's goblins' WHO ARE YOU?: HAUGHTY** (NICE and MEEK always fight); **Podol is cleared by nine fights won in one visit after the auction** (rest bands count; leaving resets; a reload inside keeps it), resting between them in the hidden temple of Ilmater at 1,15 (no bands, free healing; the door at 2,13 W BASHed).
- *Jeremy* (Lead chat, 2026-11-29 18:56): **Cadorna's box room (4:2 event 21, 12,14): if it proves difficult, fall back behind the wall to the left and force the enemy to come to you** (out of their missiles; they come round a few at a time to the fighters at the corner).
- *code* (the Lead, 2026-11-29 20:52, ECL4 block 2 9A08-9A84; Jeremy: "The wights are a pain in the butt"): **Cadorna's Textile House (4:2): its bands run out.** Each adds 1 to 0x4AE4; before the box room (0x4A75 = 0) they stop at 9; after it, the next band past 9 ends them for good (0x4AE6 = 254: no walking or resting band after). The band's kind is RANDOM 10 + the count, so the later ones are the wights' ghouls, the skeletal force and the hobgoblins with an ogre. SEARCH on: 1 in 5 a step (off: 1 in 30). Jeremy's way: quick-save in safe places and work around the wights.
- *Jeremy* (Lead chat, 2026-11-29 21:29): **keep the Manual of Bodily Health (Mendor's Library) unread until the end of the game**: "It's the only way to reverse the con loss from resurrection. It allows you to have one death without defeat." And for a fighter/thief, Kovel's Leather Armor +4 (thief skills kept) against plate and a shield is "worth playing around with. He will need a very low AC in the final fight."
- *code* (the Lead, 2026-11-29 21:31, Talonius' Pool rebuild, read only: effhndlr.pas EffTrainManual, fxengine.pas RemoveEffectsHp0; seen in Player 73: CON unchanged right after the USE): **the Manual of Bodily Health takes 30 game days**: reading it starts "Training with Manual of Bodily Health" (43,200 minutes); CON +1 and its HP come when that ends, and the training is lost if the reader drops to 0 HP meanwhile. So at the end of the game (Jeremy: keep it until then) read it with 30 days of safe rest ahead. To check in DOSBox before relying on it.
- *seen* (Player 73, 2026-11-29, p73c3; the original): **Cadorna's box room won from the doorway pocket by Sleeps on the main body before contact**: the party starts at x 25-28, y 11-12 (walls at rows 10 and 15), the 22 hobgoblins in two rows at y 18-19; NESSA's Sleep at 30,18 in round 1 (6 asleep), two more Sleeps in round 3 along each caster's clear line (row 15's wall hides x 25-27 at y 18 from the west corner), Holds on the quick ones at the front, the fighters on the ogre; then every sleeper killed. 0 deaths at F4/C4/MU4.
- *code* (Player 74, 2026-11-30, ECL3 block 14 with tools/ecl.py; *seen* p74e1-i1): **Kovel Mansion clears with no loss in sorties from the inn, home after the first spent spell**: no rest inside until 21 thieves are dead (0x4A45: the chase's ambush at 6,5 gives 15, the weapons room up to 5); fight the chase's ambush (15 + 3 thieves, the party surprised) with full Sleeps; BREAK every lock (no cost) and DISARM with the thief (a failed try still gives the goods); the four caskets (6,7) give one a visit: step off and back.
- *seen* + *code* (Player 75, 2026-11-30, Pool, p75a1-d5; ECL4 block 21): **Sokal Keep in three sorties by boat from the inn**: the army first (Ferran's rooms lie behind its hall): south door 9,5, Bless in camp, the line held still (`advance none`), a step W onto 8,5; four Sleeps, nine Hold Persons and one Fireball scroll won it at the first try with no death (two members unconscious: home). Then PARLAY the undead patrol with SHESTNI (asked again each visit; SAMOSUD after Ferran), Ferran (PARLAY, LUX, TELL THE TRUTH: City Hall's flag), the armory's stands (12,0), the smithy (15,6) and the barracks (4-6,2-4) with SEARCH on.
- *code* + *seen* (Player 76, 2026-11-30, Pool, ECL1 block 24 with tools/ecl.py; p76c1-h1): **the Temple of Bane (1:24) in two sorties, its big fight taken at the door**: the lairs (GEO block 31) first with SEARCH on (the dining room's crushed skeleton and the bodies' jewellery need it); the temple map (block 24) through the lairs' west door 0,4; after the blind orc's guards, step onto 3,7 and back onto 2,7 to start the big fight (MACE, 5 leaders, 50 orcs) where you stand, Bless up, Fireball scrolls readied, Hold Person on MACE first: won at once, 3 HP lost. **Walk 1:24 with SEARCH off once its finds are taken**: until the temple is cleansed each eventless square rolls for a band, ~15% a step searching, ~3% not (0xAD6A); leaving the temple over the door after entering starts the big fight wherever you are (0xA402).
- *Jeremy* (2026-11-30 12:22, to the Lead; Pool 2:20 0,14, his own win): **the Slums' trolls: Stinking Cloud first, kill them quickly, and stand on the bodies** (a fallen troll's square shows nothing: remember where each fell; a member on it keeps it down).
- *seen* (Player 76, 2026-11-30, Pool, p76m1-n1, party B at F5/C5/MU5): **the Slums' troll room by hand**: round 1 Fireball on the back trolls (23,9 from the doorway pocket: 4 squares from the nearest member, three trolls and an ogre burned; the burned contact troll died for good), Sleep on the ogres, then a member on each fallen troll's corner (first) cell till the end; on the rules (Fireball never laid in contact, three fighters walking to one body) the party lost twice. The clouds held nothing in four casts.
- *seen* (Player 77, 2026-11-30, Pool 4:10, party B F5-6/C6/MU5): **Valhingen's summoners are spectres** (0,15 drained GARRET two levels in p77o1, killed him in o2; won in o3, o4, p77p1 with both clerics' TURN in round 1); **mummy rot stops all healing** (DURGIN at 0/34 through eight Cure Light Wounds at the inn): the temple of Tyr's CURE DISEASE (1,000 gp) on the way home, answering the temple's question YES; the wights at 9,5 are reached only across the mystic man's square (8,9) and the tower's ghoul ground.
- *Jeremy* (2026-11-30 16:15, to the Lead; Pool 4:10 9,5): **the graveyard's wights: two Fireballs** (the magic-user at MU6 memorizes both 3rd-level slots as Fireball) **on the wights before they close, the second magic-user on the Wand of Lightning Bolt**; after that the zombies are simple.
- *Jeremy* (2026-11-30 16:42, to the Lead; Pool, the graveyard): **never go into a fight drained: restore first** (a level restored later loses the XP earned while drained); **the mummies: two Fireballs open the fight** (he reloaded them several times himself), then Cure Disease at once.
- *seen* + *code* (Player 78, 2026-11-30, 4:10, p78a1-p78f1; ECL4 block 10): **the 9,5 wights (event 20) are met on the tower ground** (8,7-8,8: four wights, sixteen zombies, juju zombies or ghouls, with surprise blows before the first menu); the walk on to 9,5 then has no fight. Won with Fireball at 25,9 (the corridor's far side: no member within reach), both clerics' TURN (all zombies gone) and the magic weapons on the wights in contact. **The spectres (9,1) struck before or in round 1 in 3 of 4 tries** (p78t1, u1, w1; two levels a hit; p78s1 lost a lone chase of the turned one); the tomb lies only through 9,1.
- *Jeremy* (2026-11-30 18:35, Lead 7): spectres (Valhingen 9,1): reload on any spectre drain, never restore it (a Restoration sets XP to the level's floor); kill them at range: two Fireballs (+ the scroll), the Wand of Lightning Bolt, Magic Missiles.
- *seen* (main chat 175, 2026-11-30, DOSBox with checks 55, 452 and 436's starting party, levels 1-2): **choices that start fights a young party loses**: at the Zhentil Outpost's quarters (6:28) **RELAX** brings the night attack (a member killed in his sleep, four guards, then a second wave); WALK AROUND does not. At the kobold's truce (8:13) **KILL IT or REFUSE** drops the roof (5 each) and a horde of 26 kobolds; AGREE / FOLLOW is safe. The small man in the slums (2:20): **ASK FOR MORE MONEY or REFUSE TO GIVE** for his potion starts a 42-figure fight; GIVE is safe. The 5:3 giants: ATTACK AS THEY SLEEP wakes them (a loose board).
- *seen* (Player 79, 2026-11-30, Pool 4:10 9,1, p79b1-p79k1 with Player 78's s1-w1): **the brass doors' two spectres reach the line in round 1 every time** (10 of 10; 4 drained someone before any of our menus, one flew past the line to the magic-user): Fireball plus Magic Missiles leaves them near dead after round 1 but not before their swings; the one win (p79j1) came from Prayer first, then fire and two fighters in melee, and still cost a drain in round 3.
- *Jeremy* (2026-11-30 19:26, Lead 7): spectres: both clerics TURN first to send them running, then Fireball and Magic Missile them from range; nobody chases.
- *seen* (Player 80, 2026-11-30, Pool 4:10, p80h1-i5): **the brass doors' spectres: a TURN that works sends both to the far corner (7,6) for the whole fight** (turned never clears: bc-pool TurnUndead), out of reach from the line; a caster who walks to about 19,8 (12 squares) reaches them with Fireball and missiles; won on the 5th try with NESSA's Fireball in round 1, missiles and the fighters' blows on the one in contact; **the gateway (0,4) draws ghoul packs (26, 24) to any rest**.
- *seen* (Player 81, 2026-12-01, Pool 4:10, p81a1, p81d1, p81f1, p81h1, p81k2): **the knight's Long Sword +2 is for lawful good only: anyone else takes damage and can't ready it** (FAELAR CG, 23 -> 8 HP); **SANCTIFY the coffin (12,4) before the lair**: once the vampire has fled (0x4A41 = 250) the coffin fights at once; the lair is 15,0's stairs (YES) to 14,0 (him, 43 HP, and 3 wolves; the trove on 14,0 again with SEARCH, the way back through 15,0); the coffin's weakened vampire (15 HP) came alone and fell to the round-1 Magic Missiles.
- *Jeremy* (2026-12-01 12:01, Lead 7): Pool's wilderness (the overland map) is usually safe for resting: rest there to heal and re-memorize between areas instead of going home; inside areas, town or a known safe square as before.
- *seen* + *code* (Player 82, 2026-12-01, Pool 7:17, p82e1-p82j1; ECL7 block 17): **the nomads' kobold waves: two fighters who advance alone into the swarm go down (DURGIN twice, GARRET to 3 HP); the whole line moving up together won all three and the last fight with no one down** (p82j1); Hassad and his guards fight on the party's side (LOAD_CHAR, 0x9A74): answer NO at ATTACK ALLY (YES sets 0x6E33 and the nomads turn on you, 0x9ABA); out of the camp afterwards, LEAVE at LARGE NOMAD CAMP or you are back in.
- *code* + *seen* (Player 83, 2026-12-01, ECL6 block 28 0x9F2B-0xA2FA, ECL8 block 13 0xB428, ECL6 block 1 0x9D96/0x99B3; p83g1-m1, p83p1): **the Zhentil outpost's dwarf's and commandant's groups (1 + 47, then 2 + 44) come back to back with no camp**: Jeremy's night-and-patrols way spends the spells first (five patrols); ATTACK the four guards at 4,0 before the night instead (three cheap fights) reaches the same pair fresh, but a level-6 party still lost five in a row there. **The Buccaneers' base:** the merchant shows only facing the pen from 7,10; turn SEARCH off before RELEASE ANIMALS (SEARCH adds 9 a step and the animals are caught within six); GET HIM, three waves, the captain held and two Fireballs: won with nobody down. **The kobold caves:** rest is free anywhere until the wyvern is fought (in by the LARGE cave), so the wyvern goes last.
- *Jeremy* (Lead chat, 2026-12-01 17:51): **the Zhentil outpost (6:28) was not difficult for him** ("I don't even remember how I beat it"): after Player 83's five losses, plan from his way (line 629: Sleep x2 + Hold Person on the dwarf's group; Hold Person on the commandant and Al-Hyam + two Fireballs) with spells kept for both groups, not as a hard fight; the outpost goes last in M12.
- *Jeremy* (Lead chat, 2026-12-01 18:40): **the kobold throne room (8:13, event 9) "should not be that difficult"**: rest up outside and memorize for it; fight 1: Stinking Cloud on the trolls, Sleep for most of the rest; fight 2 (boars, he thinks): Fireballs and Sleep; fight 3: Hold Person on the power hitters, Sleep for most of the kobolds.
- *Jeremy* (Lead chat, 2026-12-01 19:28): **save at a hard fight's door with spells intact and reload fast**: retries load the door save, not the rest outside; a try clearly going wrong is reloaded at once, not played out ("We are wasting time on hard to win scenarios"). *code* (the Lead, ECL8 block 13 0xB388): the kobold caves' wandering kobolds never run out: 1 in 60 a step with SEARCH off, 1 in 20 with SEARCH on, 1 in 160 once the throne room has started (0x4A8D > 0); none before the wyvern for a party that came in by LARGE (0x4AC7 = 255, 0x4A8E = 0).
- *Jeremy* + *code* (Lead chat, 2026-12-01 19:34; MON8CHA): **kobolds take no spells**: "Each fighter's attack should kill three. Each cleric should kill one a round." KOBOLD and KOBOLD LEADER are AC 7 and under 1 HD (both swept); an F7 with THAC0 9 hits on 2+ with 7 sweep blows, each a kill; a C6 kills about one a round. Melee them from a line placed for sweep; save Sleep for real threats.
- *Jeremy* (Lead chat, 2026-12-01 20:11): **the kobold throne room's waves**: Fireball the boars too ("If nothing else, it will loosen them up. It will spare a few kobolds, but will deal out far more HP in damage."); the magic-users and clerics hold the fallen trolls' squares so the fighters stay free to sweep.
- *seen* (Player 84, 2026-12-01, the throne room 8:13 4,3, p84l1.log 920.6 s and p84m1/p84r1's fields): **a fallen troll gets up again at full HP while the fight lasts unless someone stands on it; a troll helpless in a Stinking Cloud dies to one blow, but the cloud keeps holders off its square until it lifts**; the ballista volley between the horde and the boars hits a member up to three times (FAELAR 6+7+8, p84r1.log 537.6 s): the CONTINUE rounds before it are for the cures; the LARGE cave's way west goes over the wyvern's slope (ECL8 block 13 0xA998, 0xA952): the wyvern can't be left for last from there.
- *seen* (Player 85, 2026-12-01, the throne room 8:13 4,3, p85c1 and p85d1 from the door save, key turns): **the horde won twice with nobody down (rounds 6 and 5)**: round 1 a Stinking Cloud on each troll touching the line (NESSA on 30,12, FAELAR on 25,11), ALWYN's Prayer (the trolls' saves -1), the fighters on the trolls; round 2 FAELAR's Fireball on the trolls-and-kobolds bunch clear of us (24,10); the casters onto the fallen trolls' corner squares at once.
- *seen* (Player 85, p85d1 field f02_r07): **the ballista wave puts the party back in its start formation and its volley lands first**: TOMAS 31 -> 0 (dying), NESSA 22 -> 4, GARRET 46 -> 30, after three cures and a Potion of Healing in the CONTINUE rounds: cure the casters to full before it, not only the members below half.
- *seen* (Player 85, p85c1 684.5 s, p85d1 632.9 s; frames `logs/p85c1_stop.png`, `logs/p85d1_stop.png`): **the original crashed twice in the ballista wave** ("Runtime error 204 at 00B0:013A"), about a minute after the last key, during the foes' turns, 65 figures on the field: cause unknown (the Lead and Combat, board 2026-12-01).
- *code* (Combat Chat 85; GAME.OVR 0x2AEEA+0x13A, 0x1126B, Talonius' v1.3 effects unit; docs/original-bugs.md 23): **a wild boar that stands back up (6 HP or less, for 1d4+1 rounds) must be dropped again before those rounds run out**: if it is still standing when they end, the original kills it and frees its effect record twice: "Runtime error 204 at 00B0:013A", the game lost (Player 85's three throne-room crashes, each with a risen boar up). Focus a risen boar at once (P2; it has 6 HP or less), even before a bigger threat; or end the wave first.
- *seen* (Combat Chat 85, the arena in ours: `pool_throne_room`, seeds 50010001 and 50010004; main chat 139 saw a stalled round loop in the original's wave 2): **the throne room's wave 2 can stall**: the last KOBOLD LEADERs flee into the far corner (2-5,1-2) and "FLEE IN PANIC" every round without leaving, while QUICK members guard (60+ rounds): walk the fighters to the corner and finish them by hand; never leave the wave to QUICK once only fleeing foes are left.
- *seen* (Combat Chat 85, the arena in ours, party A on QUICK): **ALWYN's Hammer +3 leaves his hand on QUICK** (thrown; spent in 4 of 4 throne-room runs and 3 of 10 troll drills): after a won fight TAKE it from the treasure and READY it again (the Player's p83p1 loss of it); or keep ALWYN off QUICK.
- *code* + *seen* (Player 86, 2026-12-02, GAME.OVR 0x2AEEA+0x135, FxEngine's RemoveEffect; p85c1 `f02_r08.json`, p85d1 `f02_r09.json`): **the throne room's "Runtime error 204 at 00B0:013A" is the original's bug**: a wild boar fighting on at 0 HP (effect 95, 1d4+1 rounds) that outlives its timer has its effect freed twice; kill a boar fighting on before its timer runs out (a blow is safe); p86a1 and p86a3 killed four that way, no crash (original-bugs.md #23; the Player 85 line above "crashed twice" is this).
- *code* + *seen* (Player 86, the rebuild's EffTrollBurn; p86a3 `f01_r03.json`): **a troll downed by fire stays down**: troll a, downed in NESSA's Fireball, had no return timer (effect 102), the three downed by blows had it: a Fireball that finishes trolls saves a holder each.
- *code* (Player 86, Pathing's line walk in Talonius' v1.3, read only; p86a2's cloud at 25,11 from 28,14 got no TARGET): **spell range counts a straight step 2 and a diagonal 3, within 2 x range + 1**: Stinking Cloud (range 3) reaches 3 squares straight but only 2 diagonally (3 straight + 1 diagonal at most).
- *seen* (Player 86, p86a1 FAELAR, p86a2 TOMAS): **a member cured while unconscious stays out until the next wave** (TOMAS 1/34 "unconscious" through the CONTINUE rounds, FAELAR up again only when wave 3 began): a cleric downed in the horde takes his cures out of the battle; keep the clerics out of reach and out of our own clouds.
- *seen* (Player 86, p86a2 f01_r07, ALWYN's cure 426.0-428.1 s): **no TARGET on a member inside a Stinking Cloud** (the cure couldn't be aimed at TOMAS under the cloud, and ALWYN's count went down): cure after the cloud lifts. One run; second look wanted.
- *seen* (Player 86, p86a3, the throne room won from the door save): **the order that won**: round 1 one cloud on the troll touching two of ours and the Fireball on the trolls' bunch away from the line (24,10: 31 down); the holders on the fallen trolls; CONTINUE: potions first, cures to the front fighter, ~250 of 274 at the volley; ballista wave: Fireball on the boars and the kobolds behind them, cloud on the two boars in contact; envoys: Sleep on the boars (when the caster isn't hit first), Hold Person on the envoys from a cleric nobody touches.
- *seen* (Combat Chat 86, the original's memory in the Player's field files p76n1, p84i1, p85c1, p86a1, p86a3): **a troll regenerates 3 HP a round, up to its full 36, starting about two rounds after its first wound** (0x3B on the first damage, then 0x62): wound a troll and keep at it; one left alone a few rounds is back to full.
- *code* (Combat Chat 86, the arena in ours: `pool_throne_room_doctrine`, 10 seeds, the doctrine ordering every turn): **save a Stinking Cloud or Fireball and two cures for the throne room's third wave**: its two trolls did three quarters of the damage in the lost runs (25 of 33 falls), and the party came to it with 0-1 cures, no cloud and at most one Fireball (waves 1-2 won 10 of 10, wave 3 won 5 of 10); with full spells the envoys alone are easy (10 of 10, Hold Person on both).
- *code* + *seen* (Combat Chat 87; Talonius v1.3 explore.pas and gametime.pas; ours from the door save; the original's p86a3 field file f01_r01): **cast Haste at the throne room's door with SEARCH off**: with SEARCH on a step is a turn (10 minutes) and a level-6 Haste's 9 minutes are gone on the one step in; with it off the step is a minute and all six start the horde hasted (PRINCESS FATIMA, the seventh, isn't reached).
- *code* (Combat Chat 87, the arena: `pool_throne_room_haste_reserve`, 10 seeds): **in the throne room's third wave put the Stinking Cloud on the trolls**, not on the cell with the most figures: the doctrine's wave-3 clouds took boars and kobolds and left both trolls standing, and wave 3 was still won only 5 of 9 with two Fireballs, clouds and cures held back for it.
- *seen* (Player 87, 2026-12-02, the Zhentil outpost 6:28 by the guards' door, p87e1 `f06_r07`/`f06_r08`, log 1329.4 s): **the commandant's group hits the casters before they act**: NESSA 29 -> 5 in round 1 out of contact, FAELAR's Fireball begun and lost to a 1-point hit (his Fireballs 2 -> 1, the corporals untouched); **what won**: both clerics' Hold Person on Al-Hyam and the commandant (Al-Hyam held round 1, the commandant round 2, each killed held by GARRET and DURGIN), Hold Person on each corporal that reached a caster, the Fireball only once nobody touched FAELAR (22,13: ten down), then Sleep and a cloud on the aides and the helpless killed one by one. First try won; Player 83's five lost.
- *seen* (Player 87, p87a1, the king's guards 8:13 7,2: 3 trolls, 3 boars, 24 kobolds, 4 leaders): **won with Haste from camp, two clouds on the trolls in round 1, Prayer, Sleep on the boars**; the three fallen trolls (two on one square) held from beside the cloud, then on their squares once it lifted; GARRET, ordered onto the sleeping boar, ended on a cloud cell (26,10) beside it and fell 48 -> 0 in one round (the boar woke fighting on; the cloud's share not separated): don't route a fighter through a cloud's cells.
- *code* + *seen* (Player 87, ECL 2:9 read twice: 0x9D7B-0x9D84, 0xA617-0xA702, 0xAD0E, 0xB081, 0x9920; p87l1, p87n1, p87p1; second look: Player 35's `s35g` reads 0x4AB9 = 254): **Stojanow's gate is taken (the 22,000 report) only by the order towers first, then the bugbears met from inside at 7,7 / 8,7** ("BUGBEARS WERE WAITING ON THE OTHER SIDE OF THE GATE", surprised: two Fireballs dropped 15 of 16). Met from outside (7,10) they set only bit 16; then 7,6 / 8,6 brings both towers' garrisons at once whatever you answer (p87n1: their two magic-users' Fireballs first, a loss). Each tower's room by surprise fell to two Fireballs and a third in two rounds, nobody hurt (p87j1, p87p1).
- *code* + *seen* (Player 88, Talonius v1.3 money.pas vs charhlp.pas RecalcStats; p87q1, p88b1): **the save's movement byte (0x11C) goes stale after a money move** (POOL, SHARE, a coin TRADE change only the load word); every fight's start and turn, and VIEW, work it out again from the load and the allowance: judge movement by that rule (ledger.fight_movement), or VIEW each member before reading the byte.
- *code* + *seen* (Player 88, ECL5 block 3 0x9AD7 / 0xADBB; p88c1, p88d1): **Valjevo's well (map 5:5 15,10) needs a forward press facing north while standing on it**: stepping on only prints "BEFORE YOU IS A WELL"; then DIVE: YES, a diver with a good score (GARRET), TAKE IT: YES (TRY AGAIN: YES until found; 1d6 when air runs out).
- *code* + *seen* (Player 88, ECL5 block 5 0x9B4B and 0xA9BD-0xAABF; p88e1): **the false Tyranthraxus's room (map 5:5 3,1) lies in a hedged garden**: each cut through a hedge pricks one random member, save vs poison or 201 damage (a death is a reload). MEEK / NICE only send the party off with nothing; **ABUSIVE fought him** (the talk needs the party's rating plus 0x6DCF under 85); his fight was won on rules, with a Ring +3 and Gauntlets of Ogre Power in the pile.
- *seen* (Player 88, p88e1, p88h1, p88j1): **5:7's stairs: NO at the entry (5,7: YES is the medusa room), YES at 3,6 facing south (the guards' hall)**.
- *seen* (Player 88, p88j1 f02_r01, one run, second look wanted): **with six members Tyranthraxus's lines from 27,13 run N through slots 1 and 6, NW through 2 and 5, NE through 3; slot 4 (26,11) is off them all**; his first breath (before any menu) took the NW line: GARRET 49 -> 9 (a saved 40), TOMAS dead. Only members above 40 HP outlive a saved breath.
- *seen* (Player 88, p88k1, the game won): **keep the last two guards held, not killed, while the party is cured to full and Haste, Prayer and Giant Strength go up**; two CONTINUE rounds after; he fell in three rounds to hasted blows from GARRET (Giant Strength), DURGIN (Gauntlets) and both clerics, but killed FAELAR (18 HP) and DURGIN (39) first: front fighters full before his fight.
- *seen* (Player 88, p88n1): **after the win the game goes on**: sold spare gear paid two Raise Deads at Tempus' temple (coins traded to the dead: the temple charges the selected member first), and City Hall's last report ("YOUR QUEST IS OVER", 0x4ABA 255) gave about 45,000 XP each to the six alive.
- *seen* (Player 89, p89b1, p89c1; Player 88 p88k1): **FAELAR-like members (AC 3, ~30 HP) die in the finale guards' round 1 in a front slot** (slot 3 touches three guards at the start, and the guards often act first): put the best-armoured members in slots 1-3 (AC -1 clerics beat an AC 3 fighter there).
- *code* + *seen* (Player 89, Talonius v1.3 cbtacts.pas castAllowed; p89a1, p89c1): **in the finale's guards' fight the clerics' Hold Person mostly never comes when they are touched**: a hit before a caster's turn clears CAST for that round (scrolls are still offered); the round-1 clouds from the back row (27,11 at 28,13; 26,11 at 25,13) and the Wand of Paralyzation (an item: a hit doesn't block it) are what take the guards down. p89e1's round 1 (both clouds and both holds landed) won the guards with nobody down.
- *seen* (Player 89, p89d1): **a charmed guard stays on the field as an ally when the fight ends** (blows on it ask ATTACK ALLY?); at the finale the charmed guards ended the guards' fight with the party half cured (our tool answered CONTINUE BATTLE NO, now fixed): hold, don't charm, the guards you keep for the cure rounds.
- *seen* (Player 89, p89e1 field f02_r02 -> f02_r03; second look at Player 88's p88j1): **his opening breath (before any menu) ran N through slots 1 and 6** (DURGIN 31 dead; FAELAR 31 dying, not beside him): with six members only the NW line (slots 2 and 5) can be lived through on a saved 40, by members over 40 HP; a deathless finale was not reached in five tries (Player 89).
- *seen* (Combat Chat 90, the arena's `pool_throne_room_rule9`, seed 5001000a wave 2, lab combat89/r9doc): **a risen wild boar put to Sleep still falls dead when its 1d4+1 rounds end** (the original crashes there, original-bugs 23): the round-1 Fireball dropped five boars, all rose; NESSA's Sleep on two of them (rounds 2-3) made them helpless 3 squares from the fighters, GARRET and TOMAS struck 3-HP kobolds in reach in round 3, and one sleeping boar's timer ran out in round 4. Sleep a risen boar only where a fighter reaches it this round; a risen boar outranks anything in reach (the doctrine finished the other 44 of 45 risen boars in the 10 runs).
- *seen* + *code* (main chat 203, DOSBox traces of the roof collapse at 8:13, lab data/c203/rs; Talonius v1.3 charhlp.pas): **a Ring of Protection's plus improves AC only, not saving throws**; only an item's own save byte (0 on the Ring of Protection +1 seen) adds to saves. Two rings: the better plus counts for AC, not both.
- *seen* (Player 202, Red Tower level 8 shrine): against a mixed drainer band (vampires, wraiths, wights, vampire clerics) two high-level clerics' TURN in round 1 can end the whole fight: the lesser undead are destroyed and the vampires flee, and the coffins behind the shrine finish the fled vampires for full XP.
- *seen* + *code* (Player 205, the Tower of Marcus level 10, block 67 8407): **the upper tower's rest wanderers come in a fixed order** ([00A7] steps 0-7 per band, whatever the seed): a broken rest's band is next again after a reload; the 2nd band (4 Moander cultists with Hold Person and Cause Critical, a Bit o' Moander, a swordsman) killed a cleric twice, so rest on the 0% squares (event 27) and save after each band beaten. Leaving the fountain room fires the formed Black Circle by any exit: rest before the fountain, not after.
- *seen* (Player 205, the formed Black Circle, 15 foes bunched 7-10 squares off): **two Silences, 15' radius on the mages' knot, then two Delayed Blast Fireballs** killed six Black Mages, three earth elementals and three Evil Champions in two rounds without one of their spells landing; keep the fighters back (they walked into the elementals and took free blows walking out).
- *seen* (Player 206, the Red Wizards' manufactory, level 11 (8,12)): **casters with save-or-die spells (Disintegrate, Slay Living) kill one of ours in round 1 before our casts** (three restarts, ALWYN at 96 HP, TOMAS at AC -13): cast Prayer in camp before the door save (25 min in Pools: the saves start the fight improved) and enter by the side that puts the magic-user inside the party; then DBF the casters' knot first.
- *seen* (Player 210, Pools: Moander's cult entrance, b52 824A, 13 Moander cultists): **the cultists open with a Blade Barrier on the party's knot** (5 cells over 5 of 6 members in round 1; ~45-90 a member a round; a cleric died moving out) and Hold Person; Hold Person / Hold Monsters held 1 of ~10 (they save well); **a Delayed Blast Fireball killed all six of a line (72 HP each)**. Fire them while they stand apart; never stand knotted where a barrier fits.
- **Moander's cultists aim their Blade Barrier at the 2x2 holding most of ours and none of theirs (the AI scores -10 per own figure): a knot against a wall draws it every round; mixed among them, it doesn't come; the clear squares follow party order (ALTER ORDER).** *code* + *seen* (Talonius' Pools rebuild cbtacts AimAreaSpell, read only; Player 211, the cult's entrance)
- *seen* (Player 214, Moander's cult (2,7) and the ritual, 2026-12-15): **the cultists' Blade Barriers, not their holds, are what kill in the cult's set fights**: DBF the far group in round 1 (it took 4 of 6 and all 4 of the ritual's row), wall the near knot with our barrier, hold and cut, and move every member out of a barrier square at his turn; never walk through one to bandage.
- *seen* (Player 215, Pools: the Ear's Bits at (13,4), 2026-12-15): **the Bits' adjacent pair dies in round 1 to the fighters' blows, a Cone of Cold and Magic Missiles; the far pair needs a round to close** (Blade Barriers to wall it out land too late: their casting time); open with everything on the near pair, Mirror Image + Shield on the mage in camp.
- *seen* + *code* (Player 217, Pools: Aeghwaet's wound, 2026-12-15): **Bane minions ignore death magic (Slay Living wasted) and the red ones are fire-immune; against a row of black (caster) minions pressed on the front row, blows on the row and a DBF just behind it (none of ours within 2) won with nobody down. Large Bits kill a 100-118 HP member in one round when three or four reach him: nobody walks into their knot.**
- (Pools) *seen* + *code* (Player 218, Aeghwaet's wound, 2026-12-15; Pools of Darkness rebuild, magic.pas HasteSlowLogic): **Slow first on a melee knot**: no save, it keeps only the foes' side (ours inside the area are safe), up to the caster's level in targets; slowed large Bits hardly struck (won, nobody down, where the unslowed opening lost a fighter in round 1).
- (Pools) *seen* (Player 229, the Sentinel Halls' dragon alarm, 2026-12-16): **eight dragons act before the party and pick the magic-user (70 HP): she lost her cast and died in try 1; with Globe of Invulnerability + Mirror Image on her first (their Fireball, Lightning Bolt, Stinking Cloud are below 4th) she cast DBF twice and nobody fell** (one try each: not a proof).
- (Pools) *seen* + *code* (Player 233, the palace's antechamber, block 65, 2026-12-16): **the dragons' circle and the minions' legion are optional (XP only, no treasure, nothing tests their win) and stand scattered all round the party over the whole field**: a DBF takes 1-3, their breaths/casters act before our casters and spoil the casts; holding the line wastes the fighters, walking out meets the breaths: five losses; ask before spending tries on an optional fight of 16+ foes.
- (Pools) *seen* + *code* (Combat 243, Kalistes' Temple, the cleansing room at 3,5 W, 2026-12-26): **taking the spider venom antidote is a d100 against the taker's [053F] (ECL1.69 0x8A82-0x8AAB)**: HALDOR (a fighter) was seen at once and the attendants attack: six drow priests, two drow wizards and three enormous spiders; send the party's thief, or save first.
- (Pools) *code* + *seen* (Combat 244, Silk's prison post, block 71, 2026-12-27): **Pools' monsters break (flee or surrender) only once their side has lost 80% of its HP** (bank 0's [001B] = 80, written on each step; Talonius' Pools combatai.pas CheckMorale; the original's RAM at the dice room's fight): expect drow to fight on to the last few, so a fight's end is the last two or three standing, not an early rout; a failed own-morale check alone does nothing until then.
