# Champions of Krynn: what changes from Secret of the Silver Blades

The Lead's item (2026-12-19 06:19, from Jeremy's answer on `docs/krynn-plan.md` section 5: "start Krynn research
now"): research only, **no engine code**. In the form of `docs/silver-blades-changes.md`: what changes for our engine
from the games it runs (Curse, Silver Blades) to Champions of Krynn (v1.2, the GOG copy). Main chat 267,
2026-12-19 06:27-. Sources, each line tagged:

- *files*: Champions' own game files (the project's `Champions of Krynn` folder, read only, never committed), decoded
  with our tools (`tools/dax.py check`: 781 blocks, every one unpacks to its stated size; `tools/ecl.py`: all 22
  script blocks of ECL1-3 decode with **no errors**, loaded at 0x8000 with Curse's and Silver Blades' opcode table),
  measured (sizes, byte compares with Curse's and Silver Blades' files), or read from their strings.
- *save*: the six characters and the saved game that ship in the folder's `SAVE` (CHRDATA1-6, SAVGAMA.DAT: a ready
  party: SIR STRONGSWORD, ISTAN HORBIN, GARIN, MOLLY, KAL, SIRRION). Fields placed by lining them up against Silver
  Blades' record (content/silverblades/record.json): a field is placed when the six values make sense together.
- *book*: the Rule Book (`Manual.pdf`, 8 pages), the Adventurer's Journal (`Journal.pdf`, 32 pages), page given.
  `Codes.pdf` (the copy-protection answers) is used only by the lab to answer the original's word prompt in DOSBox
  (`klab/answer.py` reads its text in the lab); never copied into the repo, and ours asks no word (Jeremy).
- *DOSBox*: seen in the original in the Champions lab (main chat 268, section 6).
- *memory*: from what is known of the game's world (Dragonlance), unchecked.
- **open**: not settled. Research 1 (chat 267) was from the files only; research 2 (chat 268, section 6) checks what
  it could in DOSBox.

**No reference rebuild exists for any Krynn game** (Talonius' cover Pool, Curse, Silver Blades and Pools of Darkness).
For the shared parts the Silver Blades rebuild is the nearest reading (read only, copy nothing); the Krynn rules come
from the books, from GAME.OVR read in our own lab, and from DOSBox.

Lab: `~/gbr/lab/data/c267/krynn/` (`dis/`: the 22 blocks disassembled; `ecl_stats.txt`: opcodes, CALL keys and cells
by count; `start_strings.txt`, `ovr_strings.txt` and Silver Blades' for comparison; `books_digest.md`: the books'
rules by page; the books' text from `pdftotext -layout`).

## Ours for Champions (the engine changes by area, main path first)

What the engine needs, in the order a new game's start meets it. Sizes as `docs/krynn-plan.md` section 1.

1. **The pack** `content/krynn/` (`GBR_GAME=krynn`, lab only until Jeremy's word): `game.json` from Silver Blades'
   (the files by disk; monsters by disk as Curse; the start script **ECL1 block 36**, the inn at Solace, which goes on
   to the overland ECL1.16), `ecl.json` from Silver Blades' (the same banks; **Curse's refresh key 0x2E10**, Silver
   Blades' sound key 0xB203), `record.json` (section 2), `areas.json` and `wall_marks.json` as the blocks are walked.
   Small.
2. **The character record** (409 bytes; section 2) and the effects (9) and items (63, Curse's size: **no** Silver
   Blades widening to 67, no scroll bundles) (*files*, *save*). Small to medium.
3. **The saved game** is Silver Blades' 5,469-byte form (*files*); the character files `.SAV` / `.STF` / `.SFX` as
   Silver Blades' saved-game members. Small.
4. **Party creation:** Silver Blades' screens plus **Pick God** (clerics), the robe (mages), the knight's order;
   seven races, eight classes (a knight's slot in every class array), the races' and classes' tables (section 5).
   Medium.
5. **The moons** at the top of the screen and their effect on mages (saves, spell slots, level). Medium; cycle lengths
   **open** (section 6).
6. **The overland** is Curse's way (TILES.DAX byte for byte Curse's; the script draws its cursor with picture 121 as
   Silver Blades' map) (*files*). Small: ours has both.
7. **Outposts, the vault, the knights' tithe, the commandant** are **all script** (ECL1.17: the menus INN HALL
   COMMANDANT ARMOURY NEXT LEAVE / VAULT TEMPLE BAR PREV LEAVE, the deposit in lots of 100 steel with a 20-steel fee,
   the tithe by the character window) (*files*): no engine vault as Silver Blades' 0x4CFC (no Champions script sets
   it). Small: the window cells the scripts read (section 4).
8. **Combat:** the kender's YELL, the draconians' deaths, dragon fear, the Dragonlance (Combat lane). Medium.
9. **Money:** steel as the standard coin; the coin names Silver Copper Bronze Platinum Steel Gems Jewelry
   (START.EXE's list; *files*); exchange rates section 5. Small.

### Compared (main chat 367, rows H, I, L, C, K, E): the non-fight pages; one fix (the treasure's XP page takes the arrows; lab only)

The Lead's priority (08:14) and Combat 287's request (09:47): the rows where Combat has no fight left. klab `tr367/pair.sh`
(main 366's, a shot after each step in both, `pc.py` per step), run in lists by `tr367/batI.sh <list>` (`bat*.txt`, logs
`bat*.log`); lab copies by `tr367/krsv.py` (saves in `tr367/ksv/`): H from Combat 268's `saves/A_h6` (`GEO=3:99`), I from
Combat 282's `ksv/C_i3` (`GEO=2:68`), L from Combat 274's `ksv/E_br` (`GEO=3:80`), C, E and K from Combat 287's `ksv/E_c*`,
`G_e2`, `J_k4` (`GEO=1:34`, `2:49`, `2:66`); flags poked where an event's test asks (named below). Walking needs MOVE first
(`m`); a sign's page keeps MOVE on, a page that waits for Enter ends it. Every step below is **equal but ours' mini-map**
(rows 11-16, 629-864 px) and, where the party's SEARCH is on (L, E), our place line's SEARCH wrap (known-differences line
101; 980-1332 px), unless said.
- **H, the Ogre Base (ECL3.99):** the manor's entrance (event 2, 8,13 from inside: THE ENTRANCE TO THE MANOR IS GUARDED.
  WHAT DO YOU DO? ATTACK RETREAT GREET): GREET with the agreement ([4CD6] 1: 'THE OTHERS ARE GATHERED IN THE NORTH
  ROOMS ...', `hga`), GREET without (THE OGRES GROWL AND ATTACK., `hg`), RETREAT (back on 8,12, `hr`); the ogre's picture
  is on another animation frame in rows 4-10 (as main 323's Gravnak). Event 1 (15,8: the picture cleared, no text, `h1`).
  Events 15 and 16 (3,3, 4,3) exit at once in the script (no page). With main 274-333's pages, **every H event is
  compared: checked.**
- **I, the Southern Outpost (ECL2.68; two search tables: [4CA5] 1, the outpost freed, picks the second):** occupied: the
  signs (GENERAL STORE, INN, ARMORER'S SHOP, TAVERN OF THE CROSSED SWORDS, STABLE: `i7`, `i5b`, `i6`, `i4b`, `i8`), the
  innkeeper's WELCOME TO MY INN (`i5b`), the foul bar to WHAT'S YOUR PLEASURE? HAVE A DRINK RELAX LEAVE (`i4b`), the
  ransacked buildings (`i26`), the north houses' LOCKED. BASH EXIT and THIS HOUSE HAS BEEN CONVERTED INTO A BARRACKS FOR
  DRACONIANS / OFFICERS (`i24`, `i25`), the supplies (`i11`), the children's voices (`i39`), the cells filled with
  prisoners (`i32`), the guards' cell through its LOCKED door: the story, journal 3, WE CANNOT HELP YOU UNTIL OUR
  CHILDREN ARE SAFE (`i27s`) and, children freed ([4C05] 72), THANKS FOR FREEING OUR CHILDREN, THE REAL GUARDS CHARGE OUT
  (`i27sb`), the empty armory (`i38w`, `i38n`), the secret door to the east ([4C07] 1, `i37`). Freed: the ransacked
  building, the innkeeper, the bar's cheer (DRINKS ON THE HOUSE), the people's thanks, the guards' HI and PAT YOU ON THE
  BACK (`f26`, `f5b`, `f14b`, `f22`, `f21`, `f9`). A plain step's random page (0x837A, RANDOM 99: THE OUTPOST IS QUIET.,
  run on a blocked step too) came in one game and not the other once (`i27`): dice. **I: checked** (the new
  commandant's thanks at 3,8 from 3,9, `f28`; at 5,8 the LOCKED door's BASH failed in the original (the square's PAT
  page again) and opened in ours, `f29w`: the bash roll, dice; ours runs the square's event after a failed BASH too,
  main.gd `_door_choice`).
- **L, the Sanction Docks (ECL3.80):** the arrival ([4CAE] 0: YOU HAVE ENTERED THE CITY OF SANCTION., the docks, YOU
  BLEND IN, the notices, journal 69: `l1`), the woman dragged in (`l2`), the screams (west, the southern corridor,
  north, north-west: `l3`, `l4`, `l25`, `lt`), the signs (SANCTION WEAPONSMITH, SOUTHERN SANCTION INN, HORGATHINDORN'S
  TRAINING HALL: `lt`, `lh`), the tavernkeeper's THANK YOU FOR DEALING WITH THOSE NASTY MINOTAURS (`l14`), the thieves'
  guild with the thief's sign ([4CCD] 3: THE SIGN FROM THE THIEF ..., THE HALL IS FULL OF THIEVES ..., BLUFF LEAVE ATTACK:
  `l22`). At that menu `l` took the fight's branch in both (THE FIGHTERS DRAW THEIR WEAPONS AND ATTACK, then the fight);
  ours was in the fight at the shot the original still showed that page: **pace not compared** (ours' replay waits for
  the engine to go idle before each shot). Also equal: GUSMARKEN'S MAGIC SHOP's sign (`l28`), the amulet's THE AMULET
  GLOWS, REVEALING THE SECRET ENTRANCE. DO YOU WISH TO GO THROUGH IT? NO YES, NO back to 7,9 ([4CB4] 255, `l12s`), the
  training hall's DO YOU WISH TO TRAIN? NO YES, NO back to 15,1 (`l17e`). Not reached: the inn's 'DO YOU NEED TO REST?'
  (13,14: from 13,15 no page in either, `l5s`; from 13,13 a wall), the pickpocket's MONEY MISSING (dice). **L: checked.**
- **C, the Throtl Catacombs (ECL1.34):** events 7 (LOCKED. BASH EXIT, the treasure: VIEW TAKE POOL SHARE EXIT and the
  item, **0 px**), 9, 17 (the four pages of voices), 19, 20, 26, 27, 30, 31, 32, 33 (`c7`-`c33`); 13 without SEARCH (the
  glint only, `c13`) and with SEARCH on (its treasure, 0 px after the fix below, `c13s`). The entry page (34, 0,0) not
  reached (walls from 0,1 and 1,0). **C: checked.**
- **K, Neraka Prison (ECL2.66):** event 1 ([4C93] 224: A PARTY OF GUARDS LIES HERE. SIR KARL HAD KILLED THEM ..., `k1`);
  event 23 (the barracks) is the Prison Lord's fight's page (main 322). With main 275-323's pages, **K: checked**.
- **E, Gargath Keep (ECL2.49):** the dark form's EAVESDROP ATTACK GO AWAY and the mumbled words (`e2`), the barracks'
  BLUFF pages (`e3`), the prisoner's journal 42 (`e12`), the altar's two pages (`e22`), Myrtani's laugh (`e28`), the
  stairs' YOU SEE STAIRS GOING DOWN TO THE SOUTH (`e29`), each to its fight where it has one (the fights Combat's: the
  first mover and the view differ by the dice); the castellan (event 10 at 5,5: YOU FIND A MAN WHO IMMEDIATELY SHRINKS
  ..., journal 36, [4C6D] 1, `e10`), the stairs' lines (`e8e`, `e9`), the treasure room through 4,10's secret door
  ([4C6E] 160: THE TREASURE ROOM IS NEARLY EMPTY ..., the XP page, VIEW TAKE POOL EXIT, the items; `e27s`, after the fix
  `e27sb` 0 px).
- **Fixed: the treasure's XP page takes the arrows.** THE PARTY HAS FOUND TREASURE! EACH CHARACTER RECEIVES n
  EXPERIENCE POINTS. went on to VIEW TAKE POOL (SHARE) EXIT on Up (`c13u` o5, `e27s` o4), Down (`e27d` o4), Right
  (`c7r` o4) and Left (`c7l` o4) in the original; `e` left it up (`c7` o4); ours took only Enter, Esc and Space
  (game.json loot `results_arrows`; scripts/treasure_screen.gd, Combat's screen: a flag-gated change). After: `c13ub`,
  `e27db`, `c7rb`, `c7l`, `e27sb` **0 px**. The won page (THE PARTY HAS WON.) taken as the same page (not filmed).

### Compared (Combat 287, 2027-01-02): P and Q's last fights (the windcaptain's rest, the men at Kernen, seven castle-guard bands); every one equal, no fix

Lab `~/gbr/combat_lab/combat287` (`batchP.sh`; saves `ksv/F_*` from Combat 270's `F_q13`, slot F, [4C04] 1). ECL3.96 serves
both citadels (P before the tumble, [4C04] 0; Q after, 1); the fights below share its code.
- **The attack after the windcaptain's rest** (event 13 with [4C07] 1, set by YES to DO YOU? after P20; from 11,10 S onto
  11,11): SOME TIME PASSES AS TAS MANEUVERS THE CITADEL., two of monster 21 and four bozaks (0x91AE) **12/12, 1267**
  (`p13r`; ours `o_p13rw` 5944 + 1660 / 6).
- **THE MEN SPOT YOU AND ATTACK.** (event 24 at 0,10 with [4CD1] 0: SEVERAL DRAGONS ARRIVE AND MEN DISMOUNT ... DO YOU DO
  THIS? NO; 0x993D) **16/16, 1278** (`p24n`).
- **The castle guards** (0x8B28: every tenth step on an event-0 square, [4C0B] poked 9, from 1,5 E onto 2,5, byte 128):
  the original's Random(100) <= 9, Random(100) > 29 (no CASTLE SHAKES / MISSILES), Random(7) = the band and the counts,
  by its seed (10, 9, 65, d3, 12f, 92, 51), ours GBR_ROLLS the same five draws: **9/9, 143; 8/8, 585; 13/13, 896; 8/8,
  265; 10/10, 270; 8/8, 254; 8/8, 1076** (`g0`-`g6`). Combat 267's note (ours met these guards below Q's stairs and the
  original didn't) was a roll, as it said.
- **Rows P and Q: no fight left** (P13 Combat 267; the gate towers, the swarm, the bursting door, the ladder, the
  dispirited guards Combat 270; the door's second wave 273; MORE DRACONIANS 274). Still partly: pages (main's).

### Compared (Combat 287, 2027-01-02): K's last fights (five fixed, seven walking bands); every one equal, no fix

Lab `~/gbr/combat_lab/combat287` (`batchK.sh`; saves `ksv/J_*` from Combat 270's `J_k14`, slot J, beside each square,
the event's flag cleared by `clr.py`). Won pages by ours' rules, as E's below.
- **Fixed fights (ECL2.66):** event 4 at 10,6 (YOU REACH A GUARD POST.) **12/12, 185**; 7 at 15,8 (A PRISON GUARD ROOM)
  **12/12, 185**; 9 at 11,10 (THE GUARDS ARE STARTING TO KILL THESE SLAVES.) **14/14, 212** (a kapak GOT AWAY, log line
  61, with its 10 steel: 1300 - 147 + 120 = 1273 / 6); 10 at 13,10 (GUARDS AMBUSH YOU AS YOU ENTER.) **15/15, 240** (a baaz
  got away: 1300 + 140 = 1440 / 6); 22 at 5,9 (JEWELRY IS SCATTERED ... YES: SLABS FALL FROM THE CEILING., the 4d6 on
  everyone over three pages, A HORDE OF CHITINOUS HORRORS ...) **18/18, 1897** (the five jewels 11000 with the horrors'
  384). The slabs' pages (`k22x` k01-k06, ours `o_k22x`) equal but the roll (14 each there, 16 in ours: one roll for all
  in both) and our mini-map.
- **The walking forces (0x836C):** [4C04] poked 4 (the block exits over 4), from 2,0 S onto 2,1: the original's
  Random(100) <= 4, Random(7) = the band, then the two counts, by its seed (Combat 280's search over Turbo Pascal's
  Random: 65, 41, 34, 75, 10, da, 12f), ours GBR_ROLLS the same four draws: **8/8, 110; 13/13, 392; 10/10, 194; 10/10,
  131; 11/11, 159; 13/13, 274; 11/11, 159** (`b0`-`b6`).
- **Row K: no fight left** (the Prison Lord Combat 267, the green dragons 269, the mobat rooms, centipedes and rats 270).
  Still partly: the prison's pages (main's).

### Compared (Combat 287, 2027-01-02): E's last fights (eight fixed, six walking bands); every one equal, no fix

Lab `~/gbr/combat_lab/combat287` (`batchE.sh`, `batchW.sh`, `both.sh` = Combat 281's `both2.sh` with L here; saves
`ksv/G_*` from Combat 270's `G_e5`, slot G, by `place.py` / `krsv.py`, each event's flag cleared by `clr.py`). Every won page
by ours' rules (a member down shares nothing; a foe that got away gives nothing, nor its coins; a turned foe nothing, a
destroyed one its worth: Combat 268's).
- **Fixed fights (ECL2.49):** event 1 at 12,15 (YOU HAVE ENTERED GARGATH KEEP. GUARDS SPOT YOU AND ATTACK!, on the step)
  **15/15, 327**; 2 at 14,12 (the dark form over a manuscript, ATTACK) **11/11, 270**; 3 at 13,14 (the barracks, ATTACK)
  **15/15, 491**; 28 at 6,10 (MYRTANI LAUGHS AT YOU ..., THEY ATTACK!) **15/15, 247**; 37 at 9,5 (the exhumed dead,
  ATTACK) **19/19, 144** (two ghasts and a zombie turned: 1429 - 524 - 38 = 867 / 6) and its other branch ([4C81] 255,
  THE UNDEAD HAVE GATHERED AROUND THE DOOR., on the step) **19/19, 150** (the two ghasts turned: 905 / 6); 43 at 4,12 (the
  kapaks on the stairs) **11/11, 139**; 45 at 0,14 (reached by 43's stairs UP: Myrtani's followers) **12/12, 164**; 47
  at 5,9 (the copper eggs, two pages) **18/18, 278** (four kapaks got away with their 10 steel each: 2190 - 588 + 70 =
  1672 / 6) (`e1`-`e47`; ours `combat267/o_e*`).
- **The walking bands (0x82DE):** [4C0A] 0-5 poked, from 9,13 N onto 9,12, the original's RANDOM 99 <= 5 by its seed 34
  (first draw 2), ours GBR_ROLLS=2: **26/26, 81; 21/21, 237** (a giant snake got away: 1911 - 505 + 20 = 1426 / 6);
  **24/24, 101; 19/19, 203** (three zombies turned: 1219 / 6); **13/13, 192; 20/20, 242** (a member down: 1210 / 5)
  (`w0`-`w5`).
- **Row E: no fight left.** Still partly: the keep's pages (main's; event 27's treasure room, ITEM block 50, among them).

### Compared (Combat 287, 2027-01-02): A's treasure pages (events 12, 20, 21); one fix (the take's question); row A checked

Lab `~/gbr/combat_lab/combat287` (README.txt): the original by `combat282/kx.py` (klab :85, slot C backed up and put
back), ours by `combat267/ours267.sh` (synced, re-imported); saves from Combat 281's `C_a9` by `krsv.py`, the walking
bands off ([4C09] 255). Frames compared by `combat281/cmp.py` (ours scaled to 320x200).
- **Event 20** (ECL1.32 0x92C5, 3,7 from 4,7 W; `a20`, `a20t`): YOU HAVE FOUND A SCROLL., the COMBAT with no monsters:
  THE PARTY HAS FOUND TREASURE! EACH CHARACTER RECEIVES 133 EXPERIENCE POINTS., VIEW TAKE POOL EXIT, TAKE straight to the
  item list (RED SCROLL, ITEMS: TAKE EXIT: no money, no MONEY ITEMS menu), Enter takes it (VIEW POOL EXIT), Esc back to the
  walk: **0 px** on every frame (after the treasure only our mini-map's box, x 232-319, y 80-127, QoL).
- **Event 21** (0x92F7, 5,8 from 4,8 E; `a21t`): the same with WHITE SCROLL, 133 each: **0 px**.
- **Event 12** (0x8B86, the room 11-13,5-6, in by its north door from 12,4 S; `a12t`, `a12g`, `a12n`): AS YOU ENTER
  SOMEONE IS LEAVING THROUGH THE WEST DOOR., then 250 steel, 5 gems, 3 jewellery: 1391 each (8350 / 6) in both, VIEW TAKE
  POOL SHARE EXIT, SELECT TYPE OF COIN SELECT EXIT (JEWELRY lit), THERE IS STILL TREASURE LEFT ... YES NO after EXIT.
  **Differed:** the take's question. The original: HOW MUCH JEWELRY  WILL YOU TAKE? (a12t k06), HOW MANY GEMS  ... (a12g
  k06), HOW MUCH STEEL  ... (a12g k09): two spaces after the name (GAME.OVR 0x2C47F: each coin's name ends in a space;
  0x2C5DA How Many / will you take? / How much), Silver's form; ours one space and HOW MUCH for the gems. **Fixed**
  (content/champions game.json take_ask, take_ask_gems: TreasureScreen.take_ask, no code change): `o_a12t2`, `o_a12g`,
  `o_a12n` **0 px** on 26 frames (the typed 2 and 10, JEWELRY 1, STEEL 240 after). The shop's TAKE reads the same question
  (shop_screen.gd), not seen.
- **Row A: no main-path event left unseen** (every fight since Combat 281, the pit, event 4's LEAVE, these three pages):
  checked.

### Compared (Combat 286, 2027-01-02): A's event 4 LEAVE; one fix (the approach's distance)

Lab `~/gbr/combat_lab/combat281` `both.sh` (the original `a4l`, frames and log copied to combat286/a4l), ours
`combat267/ours267.sh` (proj re-synced and re-imported: the old class cache lost `load=C`). Save `ksv/C_a4` (Combat 281's,
beside 1,13). Event 4 (ECL1.32 0x8640): SPRITE_START 8, 2, 8 at 1,13 S, ZOMBIES AND RATS POUR INTO THE CORRIDOR., ATTACK
LEAVE; LEAVE writes the previous square back into the party's place ([4BF0] [4BF1] from [C04B] [C04C]: 1,12), the refresh
CALL, THE RATS CATCH YOU!, [4C08] 0, and the COMBAT with the ten rats alone.
- **The original** (`a4l`): 16 figures, **the ten rats beside the party** (27,13, 28,13, 26,13, 29,13, 25,13, 28,14 ...),
  as distance 0: won 15 each.
- **Ours before:** 6/16, the rats one square off (32,18 on): ours measured the distance again at the COMBAT from 1,12
  (one square open ahead). Talonius' Silver eclvm.pas (read only): EclSetupMonster stores the distance cut to the squares
  open **where the START ran** (1,13: 0); the COMBAT step lowers it only when fewer squares are open now.
- **Fixed** (game.json `approach_kept`; main.gd, the event fight takes the approach cell as Pools does): `a4l` **16/16**,
  the won page 90 / 6 = 15 each, as the original's. Regression: `a4` 21/21, `a1` 21/21, `a8` 15/15 still equal.
  Row A's last open: events 12, 20 and 21 (COMBATs with no monsters: the treasure pages, main's).

### Compared (Combat 283, 2027-01-02): Combat 282's opens G, I, O, A; every one equal, no fix

Lab `~/gbr/combat_lab/combat283` (README.txt; `batchGW.sh`, `batchIE.sh`, `batchI28.sh`, `batchA26.sh` over combat282's
`both.sh`; runs and saves in combat282 as before). Every won page by ours' rules (a member down shares nothing; a foe that
got away gives nothing, nor its coins; a turned foe nothing).
- **G's walking bands (ECL2.67 0x81EF):** the block opens with COMPARE_AND [4C9B] 0, [4C04] 0 / IF_EQ EXIT, so with both
  flags 0 (main 330's `kr_r20`: 0 and 0) no band ever comes: Combat 282's `gw0` / `gw0s` (no fight) were right, in both.
  The bands come only after YOU ARE BEREFT OF HONOR ([4C04] 1: the spectral minions) or after the minions are laid to rest
  ([4C9B] 1: the draconians), each then on Random(100) <= 4 with [7ECA] 1 (SEARCH on). Poked copies, from 13,3 W onto 12,3,
  SEARCH on, the original's seed: `gw2` ([4C04] 1, seed 0x10: twelve minions) **18/18, 1158** (seven fled: 6950 / 6);
  `gw3` ([4C9B] 1, seed 0x41: three kapaks, two bozaks) **11/11, 179**.
- **I's event 0 (ECL2.68 0x837A, the alarm's walking guards):** off a bit-128 square, Random(100) < 40, Random(100) < 25,
  the alarm bit 16 clear ([4CA4] bit 1 set: THE LEADER SHAPE CHANGES INTO A DRACONIAN!, THEY ATTACK!), Random(6) the band.
  `C_i33a` ([4CA4] 129) from 7,12 W onto 6,12, a seed for each band: `ie0` **13/13, 922**; `ie1` **15/15, 1187**; `ie2`
  **17/17, 1452**; `ie3` **17/17, 1288**; `ie4` **17/17, 1302**; `ie5` **17/17, 1365** (a member down: 6828 / 5).
- **I's event 28 (0x92AA, the 'commandant' at 3,8, from 3,7 S):** LISTEN / ATTACK / BACK UP. ATTACK (YOU SURPRISE THEM.,
  [7ECB] 2) `i28` **17/17, 615** (a kapak got away with its 20 steel: (3341 + 370 - 20) / 6); LISTEN (5000 each first, HE
  SPOTS YOU) `i28l` **17/17, 587** (two kapaks away: (3194 + 370 - 40) / 6).
- **O's 0x9649 (ECL3.82, the messengers' draconians):** event 22 (row 8, x 0-3) with [4CC5] not 0 (255 after the death
  knight) and [4CC8] not 255: a blue dragon first, then (2000 each, two pages) the draconians, no step between. `I_o22`
  (from `I_o21`, 3,7 S, [4CC5] poked 255): the blue **7/7, 1341** ((3650 + its hoard 4400) / 6; EXIT at the pile, NO at
  THERE IS STILL TREASURE LEFT); the draconians (the original driven on from its own pile, `o22x`, `o22d`) **17/17, 514**
  (a kapak away with 20 steel: (2424 + 680 - 20) / 6).
- **A's event 26 (ECL1.32 0x9851, the pit at 2,5, from 2,6 N):** no thief's find (seed 0x17), A PIT OPENS UP BENEATH YOUR
  FEET!, 1d8 each (two pages), MONSTERS ATTACK IN GIBBERING FURY! and the fight with no key: `a26` **23/23, 31** (a skeleton
  turned: 189 / 6).
- Rows G, I, O and A: every fight Combat has found in their blocks now placed and won equal.

### Compared (main chat 366, row D): Gargath's non-fight pages; none differ (lab only)

The Lead's priority (08:14): rows where Combat has no fight left. klab `tr366/pair.sh <save> <tag> <steps>` (the original
on slot D by `put.py`, ours by `ours366.sh` on the same slot-D files, a shot after each step, `pc.py` per step); lab
copies from Combat 274's `ksv/I_g40` (the Player's d1won) by `tr366/krsv.py` (`GEO=2:48`; [4C09] 255 stops the walking
bands; [4C68] / [4C7E] set where an event's flags ask). ECL2.48's events (`g323/evgrid.py`, `evtext.py`): 1-20 the stair
squares ('YOU SEE STAIRS CIRCLING UP / DOWN TO THE ...'), 21 the upper gate house, 22-25 the gate's flags, 26 the gate,
27 the alarm, 28-29 the movement, 30-34 the guard and the secret doors (fights, Combat's; 31 / 33 the finds by dice as
32 / 34), 35-38 the inn and tavern, 40-45 the rooms (fights, Combat's), 46-47 the signs. Compared, **all equal but ours'
mini-map**: `dst2` (13 at 2,15: UP TO THE WEST); `d21` (the upper gate house's pages, PARLAY, THE OFFICER SAYS ...,
LEAVE: back to 2,0); `d26` (YOU STAND WITHIN THE GATES OF GARGATH., SAY YOU'RE TRADESMEN, THEY LOOK VERY SUSPICIOUS ...,
the BLUFF ATTACK LEAVE list); `d27n` (THE GUARDS ABOVE YELL OUT AN ALARM, the townsman and journal 48, FOLLOW HIM? NO, DO
YOU DO SO? NO) and `d27y` (YES: journal 26, the scripted walk to 11,12, 'PUT THESE ON.' ... DO YOU PUT THEM ON?; the end
equal; mid-walk ours was ahead at one shot, a pace not measured); `d29b` (YOU NOTICE MOVEMENT TO THE EAST., the turn east,
YOU SEE DRACONIANS DISAPPEARING INTO THE BUILDING AHEAD.); `dinn`, `dinny` (YOU SEE A SIGN. GARGATH INN; AN INNKEEPER
COMES UP TO YOU. 'DO YOU WISH TO REST?' NO YES: NO, and YES's GO THROUGH THE DOOR TO YOUR LEFT ...); `dtv2` (THE TRENCHER
TAVERN, 'WANNA DRINK?' YES: TAVERN TALE 56, 'YOU WANT ANOTHER?' NO); `d40` (the officers: MAKE UP A UNIT, 101, SIT, THE
FOOD IS GOOD THOUGH., LEAVE); `d41` (the soldiers: GET OUT PARLAY ATTACK, PARLAY, the sneer, BACKUP). Not reached: 37
(THIS ROOM LOOKS RELATIVELY SAFE AND COMFORTABLE., the inn's rooms: three tries met walls). Seen on the way: ours' place
line puts the time on row 14 beside our mini-map box when the line is long (11,12 N 12:42): the mini-map QoL's wrap
(known-differences line 101). Lab note: ours loading the save's own slot I gave other AC / HP than the original's
slot D of the same files (not chased; slot D in both is equal). **Row D: checked.**

### Compared (main chat 366, 2027-01-02): the shop's money question, the shop's and the temple's EXIT; three fixes (lab only)

klab `tr366` (tr365's scripts, `ours366.sh`, NOQOL, `SL=B` from `tr366/svB`: the Player's p349 save B, as main 269's
`side.sh`: seven Returns to the first outpost's INN HALL COMMANDANT ARMOURY NEXT LEAVE). `sq366`: ARMOURY (the shop opens
on APPRAISE, the shared light), POOL (TAKE lit), EXIT: AS YOU LEAVE THE SHOPKEEPER SAYS, "EXCUSE ME BUT YOU HAVE LEFT SOME
MONEY HERE." DO YOU WANT TO GO BACK AND GET YOUR MONEY? YES lit (o4); **Right NO, Right YES, Left NO** (o5-o7), E nothing
(o9), Left YES (o10), **Enter on YES back to the shop with BUY lit and the text box empty** (o11). Second look `sr366`:
Left NO, Left YES, Enter (the box empty, o7), E, Right NO, **Enter on NO: out, the outpost's picture kept** under WHERE DO
YOU WISH TO GO? (o10). The temple (`te366`: NEXT, TEMPLE, EXIT; ARMOURY, EXIT): the picture kept after each EXIT (o4,
o6); the outpost script holds the 3D-view cell [4BE6] at 0 at its menu (ECL1.17). Ours took neither arrow nor Enter at
the question, drew WHERE DO YOU WISH TO GO? again after YES, and drew the last 3D square after EXIT: **fixed**, game.json
shop `ask_enter`, `ask_arrows`, `ask_yes_clears_text` (shop_screen.gd, Combat's screen: one flag-gated line) and
`closing_keeps_picture_off_3d` (Death Knights' rule). After: `o_sq366b`, `o_sr366b`, `o_te366` **0 px** but ours'
mini-map. Champions' temple is free: no money question there.

### Compared (main chat 365, 2027-01-02): a member-target camp cast; one fix (lab only)

klab `tr365` (tr364's scripts, `ours365.sh`, NOQOL; `SL=H ONLYO=1 runk.sh` from `g324/kr_p26`, then `tr365/burst.py enter`).
MOONSHINE memorizes ENLARGE (`e,w3|down x4|m,w3|m,w3|down x3,w2|m,w2|esc,w3|esc,w3|y,w4|r,w3|r,w40|w20`), CAST (the list:
ENLARGE, SLEEP (2), STINKING CLOUD (2), FIREBALL (2), ICE STORM; `up x4`, `c`): CAST SPELL ON WHOM SELECT EXIT
(o15), Down lights LUNA TICK (o16), SELECT: **LUNA TICK / IS STRONGER** (cyan name, green line, rows 18-19)
under the question **with LUNA TICK lit** at 0.1 and 0.3 s (`me365_b_0`, `_1`), the screen cleared at 0.5 s (`_2`), the
list with SLEEP (2) lit by 0.7 s (`_3`). Ours lit MOONSHINE (the caster, Pool's) and held the line Pool's 1 s (`o_me365`
c0-c1: 483 px in rows 8-9): **fixed**, game.json menus `cast_result_lights_target` and the page held `cast_page_s` as the
list's pages (camp_screen.gd `_cast`). After: `o_me365b` d, c0 **0 px** against o16, b_0; c1 (about 0.5 s) and c2 the
list, 0 px against b_3; c4 against b_9 0 px. The list before it (o14, o15) 0 px too. Not seen: which member the camp
menu lights after the list's EXIT (ours the caster). The same push holds HAS NO SPELLS MEMORIZED one PauseOnly
(the Lead's ruling for Silver, Curse and Pools, main 364's request (b); not filmed in Champions) and keeps a target lit
through it (Silver *seen*, silver-blades-changes §74).

### Compared (main chat 364, 2027-01-02): a camp cast's pages, their pace and frame; one fix (lab only)

klab `tr364` (tr363's scripts, `ours364.sh`, NOQOL; `SL=H ONLYO=1 runk.sh` from `g324/kr_p26`, then kl.py keys in the
same DOSBox). **The game speed:** ALTER, SPEED reads GAME SPEED = 4 (0=FASTEST 9=SLOWEST) with GAME SPEED: FASTER SLOWER
EXIT (`sp364` o3); five SLOWERs: 9, FASTER EXIT (o9). KRYNN.CFG holds no speed (E, A, M, C:\SAVE\, F and zeros).
**At speed 9** (`rn364_s9`, MOONSHINE's READ MAGIC, memorized and rested as chat 362's path, then `burst.py c` from
0.1 s): MOONSHINE CASTS / READ MAGIC to 0.9 s, MOONSHINE / IS AFFECTED typed at 0.95 s, the list by 1.96 s: about
0.95 s a page against 0.45 s at speed 4 (main 363's `rn363_b`): one PauseOnly, game speed x 100 ms (as Curse's and
Silver's textrend.pas PauseOnly in Talonius' reconstructions, read only). Ours held Pool's (speed + 1) / 5 s, 1 s a page:
**fixed**, game.json `cast_page_s` 0.1 (camp_screen.gd; at P104's speed 4: 0.4 s). **The frame:** the pages are written
inside the CAST list's one window (no rope at row 16; `rn363_b_1`, `_3`, and `rn364_s9_1`); ours drew Pool's message box
(1422 px in rows 16-18, `o_rn364` c0-c1): **fixed**, game.json menus `cast_page_rope` false. After: `o_rn364b` c0, c1,
c3 **0 px** against `rn363_b_1`, `_3`, `_7` and `rn364_s9_1`. The list before the cast was already equal (`sp364_o24`
against `o_rn364/l`). Not built: a member-target cast's line under CAST SPELL ON WHOM (not filmed).

### Compared and built (Combat 282, 2027-01-01): the partly rows' unfought fights G, I, O, R, A; one fix (lab only)

Lab `~/gbr/combat_lab/combat282` (README.txt; `batchG.sh`, `batchI.sh`, `batchO.sh`, `batchR.sh`, `batchR2.sh`, `batchA.sh`;
`both.sh` as Combat 281's; `evsq.py <geo> <map> <events>` lists an event's squares, `worth.py <run>` each foe's worth and
status from the original's records (award 0x130 + per-HP 0x132 x rolled HP 0x11B), `kx.py` the original key by key with a
frame each, `kcells.py` the cells polled from the fight's first frame). Each save beside its event square (place.py) from a
lab save of the block; every won page by ours' rules (a member down shares nothing; a foe turned or got away gives nothing,
nor its coins; an item's plus is 400).
- **G (ECL2.67, the tomb; main 330's `kr_r20`, slot D):** event 30 at 4,10 (the skeletons' roof: one Enter per member's
  damage line in both, nine to WILL YOU NOW ATTACK OR FLEE?, ATTACK; four skeletal knights) **10/10, 436**; 33 at 3,15 (from
  4,15 W through the door; the creatures, ATTACK: eight giant centipedes, three mobats, eight giant rats) **25/25, 236**
  (AXEL GREASE down: 1183 / 5); 36 at 1,12 (the undead dragons, ATTACK: four) **10/10, 1720**. Every fixed fight of the tomb
  now fought (the crypt door and room 19 Combat 269; 0x8994 and the swords' COMBATs are TREASUREs, main's). **Open:** the
  walking bands (0x81EF: spectral minions, or draconians with [4C9B] 1): they want [7ECA] 1 (the SEARCH mode, I read) and
  didn't come on a plain step (`gw0`), nor with SEARCH on (`gw0s`, the original's seed 0x10, 12,3 W: no fight).
- **I (ECL2.68, the outpost; the Player's `C_southout_arrive`, slot C, no alarm; `i33a` and `i1` with [4CA4] 129):** 21 at
  14,9 (the card players, ATTACK, the alarm page) **14/14, 1054**; 23 at 9,2 (the children's draconians) **19/19, 408** (four
  got away with their steel: (2000 + 530 - 80) / 6); checkpoint 3 at 12,6 (MOVE AWAY?, ATTACK) **11/11, 657**; checkpoint 33
  after the alarm (eight guards) **15/15, 1187**; the isolated checkpoint 36 at 9,4 **11/11, 657**; the guards' LEAVE OR DIE
  16 at 14,0 **14/14, 1318** (two down: 5274 / 4); the large force 1 at 14,7 (alarm, ATTACK) **19/19, 640** (a kapak and a
  bozak got away with 30 steel: (3336 - 394 + 960 - 60) / 6); 20 at 14,6 (the evil door's ambush, the party surprised)
  **14/14, 302** ((1576 + 240) / 6). The first reads had two kapaks elsewhere (ours' cells after the surprise round; the
  original's CELLSNEW read at 29,12, a second at 29,11): polled from the step (`kcells.py`, `i20d`), the original stands
  the fourth kapak at 30,14 at 1.0 s, then 30,13 and 29,12 by 1.15 s, the surprise round's moves; ours' placement (a lab
  print in the lab copy of placement.gd, `C282PL`) 30,14: equal. Not fought: event 0's guards (the alarm's walking band),
  event 28's surprised commandant (the same foes as Combat 267's I11).
- **O (ECL3.82, Duerghast; the Player's `I_i_duerghast`, slot I, the temple's flags 0):** 4 at 14,7 (the torture room,
  RESCUE) **16/16, 2591** (three down: 7775 / 3); 6 at 13,9 (the fighters' band, ATTACK) **12/12, 795**; 15 at 5,3 (Skyla,
  three pages) **16/16, 1241**; 19 at 4,8 (the reinforcements) **20/20** (the original's fight didn't end in the run's 400
  s); 21 at 2,10 (the blue dragons) **8/8, 2683**; 30 at 0,13 (the death knight: three minotaurs, SIR LEBAUM, four GHASTs)
  **14/14**, the original **1972** twice (`o30`, `o30b`), ours 1797: **fixed** (below). 12's entrance (from 5,14 S: onto the stairs at 5,15, a second step S takes the party to 12,0 and the page, in both)
  **11/11, 635**. **Open:** the messengers' draconians after O18 (0x9649: needs O18's fight won first).
- **R (ECL3.97, Kernen; the Player's `C_r_arrive_12_13`, slot C, disguised, the ogres allied):** 3 at 7,1 (the humans'
  discussion, ATTACK) **11/11, 647**; 4 at 14,2 (the plot, ATTACK) **19/19, 1528** (an evil champion fled: 9963 - 795 =
  9168); 5 at 4,2 ([4CD4] poked 1: THE OGRES ATTACK.) **12/12, 180**; 7 at 4,4 (the barracks, ATTACK) **18/18, 589** (five
  baaz got away with 25 steel: (2507 + 1080 - 50) / 6). The walking patrols (0x8205, from 12,13 N onto 12,12; the original's
  seed, ours GBR_ROLLS; RANDOM 99 < 33 the draconians, < 66 the humans, else the ogres): the draconians (an AURAK and five
  sivaks, seed 0x51) **12/12** (the original's fight didn't end in time); the humans (seed 9) **10/10, 514**; the ogres (seed
  0xD3, ATTACK at the allies' menu, the CHARGE page, RANDOM 3 drew 0: four ogres in both) **10/10, 120**. 11 at 10,5 (the old red dragon; 6,11 is event 6) **7/7, 2065** ((5790 + 6600 for the
  hoard's three pieces of the last money kind) / 6, the same in both, `r11b`).
- **A (ECL1.32, Throtl; Combat 281's `C_a9` copies):** 5 at 15,2 ([4C49] 1, [4C46] 0: the cleric's undead, ATTACK) **17/17,
  72** (three skeletons and two zombies turned: (90 + 345) / 6); 15 at 1,6 ([4C5E] 255: THEY WERE WAITING FOR YOU.) **14/14**
  (the original's fight didn't end in time); 16 at 4,0 (the soldier's parlay, NO: the hobgoblins) **13/13, 160**.
  With the soldier along (16's YES, the original's own save after it, `C_a17j`, placed at 2,7 N): 17 **20/20, 201** (1209 /
  6: the hobgoblins, their leaders and the SOLDIER's record, 795, all counted in both); 9 at 3,8 (the PRESS page, then the
  fight) **12/12, 488** (five skeletons turned). **Open:** event 26 (the pit).
- **M (ECL3.81):** no fight left for Combat: its COMBATs with foes are the patrols and mobats (0x8395, 0x853D), events 12
  and 29 (Combat 274); 0x8939 and 0x8A07 are TREASUREs.
- **Difference, fixed (lab only): Champions' reserve counts in the fight's experience.** GAME.OVR's setup takes a figure of
  record status 9 (only MON3CHA 58's GHAST) off the field until SIR LEBAUM's 76 gates it in; at the fight's end the
  original counts every hostile figure neither OKAY nor RUNNING (Talonius' Curse and Silver postcbt.pas DetermineLootExp,
  read only), so the four ghasts still at status 9 count: 1972 = (3 x 1092 + 4708 + 4 x 262 + 7 pluses x 400) / 6, seen
  twice (`o30` B00, `o30b` B00; the records' status 9 in `o30/snap.txt`). Ours marked the reserve down and got away, so
  left it out: 1797. Now `combat_screen.gd defeated()` takes a reserve still off the field too (its coins and items none:
  the ghast's record has neither); ours `o_o30bw` 1972. The DEFEATED count (0x6DC8) takes it too, as the original counts
  every figure out of the fight.

### Compared (Combat 281, A): Throtl's fights and walking bands (row A still partly)

Lab as 'Combat 281, B' (`batchA.sh`, `batchT.sh`, `both2.sh`: both.sh with ours' own opening key). No Throtl save in the
labs: copies of `g324/kr_bA` with [4BF2] (the last block) poked to 32 load ECL1.32 in both (its init skipped in both, as
[4BF2] is already 32), Throtl's flags [4C4A] [4C4B] [4C4C] (and [4C4D] for event 1) cleared. Every placement equal; every won
page equal by ours' rules (worths as B's, giant rat 9):
- **Fixed fights:** 1 at 7,15 ('THROTL'S OFF LIMITS TO YOU.', ATTACK) **21/21, 146**; 2 at 8,13 (the hobgoblins, ATTACK)
  **17/17, 56**; 4 at 1,13 (ZOMBIES AND RATS, ATTACK: ten rats, five zombies) **21/21, 15** (the zombies turned); 8 at 14,14
  (the voices, ATTACK) **15/15, 145**; 10 at 5,13 (the decaying bodies, ATTACK: ten rats, six skeletons) **22/22, 15**
  (skeletons turned); 11 at 9,10 (clerics and hobgoblins, ATTACK) **16/16, 81**; 22 at 3,9 (the trap door, at the step)
  **17/17, 295** (AXEL GREASE slain while held, the BLACK ROBE MAGE GOT AWAY: (1598 - 121) / 5) (`a1`-`a22`).
- **Walking bands** (0x8320: RANDOM 99 <= 10 on an event-0 square, the band [4C0A] from the tables at 0x9D7C, + 1 after
  each, none after 5; a rest draws RANDOM 5): from 7,14 N onto 7,13, the original's seed 9, ours GBR_ROLLS 8: band 0
  **12/12, 31**; 1 **17/17, 31**; 2 **16/16, 18**; 3 **14/14, 191**; 4 **17/17, 54**; 5 **16/16, 251** (BAND AIDA down, a baaz
  got away with its 5 steel) (`t0`-`t5`).
- **Open:** event 9 at 1,11 (A CLERIC IS OPENING A CHEST., five skeletons and a cleric, TREASURE): the original's fight
  opens but the lab reader never sees its foe list (three tries, `a9`); event 17 (the hobgoblins and THE SOLDIER JOINS YOUR
  FOES) needs the SOLDIER along (event 16's NPC); event 4's LEAVE (the rats alone) not fought; events 12, 20 and 21 are
  COMBATs with no monsters (a TREASURE: the pages', main's). No fix.

### Compared (Combat 281, B): the Throtl Temple's other fights and its walking bands; row B checked

Lab `~/gbr/combat_lab/combat281` (`batchB.sh`, `batchW.sh`, `both.sh` as Combat 280's; `tools/place.py` / `krsv.py` repointed
to combat267/klab/root (main's c323 root is gone), `tools/poke.py`; the scripts' COMBATs listed per block in `dis/`, `dis/ctx.py`).
Lab saves from main 324's `g324/kr_bA` (slot C; the temple shares GEO1 map 32 with Throtl). Every placement equal; every won
page equal by ours' rules (a member down shares nothing; a foe turned away or got away gives nothing, nor its coins). Worths
from MON1CHA (rolled HP x per-HP + award: baaz 9 x 8 + 81 = 153 with 5 steel, cleric 133, warrior 132, ghoul 83, zombie 38,
skeleton 18, evil curate 345, hobgoblin 28).
- **The fixed fights** (event = the square's byte & 63): 1 at 8,4 (the stench, ATTACK: four zombies, three skeletons, a
  cleric) **14/14, 25** (the cleric and a skeleton, 151 / 6; the rest TURNED); 2 at 8,7 ([4C65] 255: THE CLERIC LOOKS UP IN
  ANGER, ATTACK) **13/13, 150**; 4 at 1,13 (the opulent temple, YOU'RE JUMPED BY BAAZ.: six) **12/12, 163**; 5 at 15,2
  (clerics and draconians, ATTACK) **12/12, 98** (two baaz GOT AWAY with their 10 steel: 266 + 306 + 20 = 592); 6 at 9,2
  ([4C61] 255: the egg carriers, five baaz) **11/11, 135**; 7 at 8,1 ([4C61] 255: the zombies' cleric, ATTACK: six zombies,
  an evil curate, ITEM block 34) **13/13, 197** (five zombies turned); 9 at 8,6 ([4C52] 0: A CLERIC WITH AN UNDEAD PATROL
  SURPRISES YOU!) **13/13, 33** (AXEL GREASE slain while held: the cleric and two skeletons, 169 / 5) (`b1`-`b9`; ours
  `o_b1`-`o_b9w`). b9's first ours read had the GHOUL at 30,13: ours printed the cells after the surprise round, the ghoul
  had stepped; read before it (`o_b9t`, with a lab trace of the slot search) it stands at 29,14 as the original's.
- **The walking bands** (0x8257, on an event-0 square while [4C61] 0 and [4C09] not 255: RANDOM 99 <= [4C04] 10, then the
  band [4C0A] from the tables at 0x91BF, [4C0A] + 1 after each fight, none after band 7; a rest draws RANDOM 5): from 9,4 N
  onto 9,3, [4C0A] poked, the original's roll by its seed 9 (first draw 8), ours by GBR_ROLLS 8: band 0 **17/17, 37**; 1
  **13/13, 185** (by five); 2 **15/15, 18**; 3 **18/18, 69**; 4 **13/13, 87**; 5 **19/19, 56**; 6 **16/16, 130**; 7 **13/13,
  169** (`w0`-`w7`; each gap from ours' all-killed sum is undead turned or a member down).
- No fix. Row B checked: no Champions fight left in it. **Still Combat's in Champions' partly rows** (the blocks' COMBATs,
  `dis/`): A (ECL1.32: events 9 and 17 left, 'Combat 281, A'), and unfought ones in G (2.67), I (2.68), M (3.81), O (3.82), R (3.97).

### Compared (main chat 363, 2027-01-01): SCRIBE's scrolls by robe; a camp cast's pages; one fix (lab only)

klab `tr363` (`SL=H ONLYO=1 runk.sh`, chat 362's path to SCRIBE with the repeats written out: `down,down,down,down`, not
`down x4`; ours `ours363.sh`, NOQOL). **SCRIBE's scrolls:** a scroll's item byte 53 holds the robes that can read it:
MOONSHINE (record 0x5E robe 1, White) lists her two White MU Scrolls (byte 53 0x24), not the Red MU Scroll (0x10,
ENLARGE). The Red's byte poked (copies of `g324/kr_p26` in `g363/kx`): 0x24 and 0x20 list ENLARGE between the Whites'
spells (`e24`, `e20` o17), 0x04 and 0 don't (`e04`, `e00`); MOONSHINE poked to robe 2 (Red) lists **only** the Red's
ENLARGE (`rb2` o17). So White is bit 0x20, Red 0x10 (Black not seen). Ours listed every scroll: **fixed**, game.json
`scroll_robe_bits` {"1": 32, "2": 16} (party_member.gd `_scroll_robe_ok`); ours `o_sr363` o17 against `so362_o17` and
`o_rb363` o17 against `rb2_o17`, **0 px** each.

**A camp cast's pages** (chat 362's open line): `tr363/burst.py` presses one key and shoots from 0.05 s (kl.py's keys
shoot 1.3 s after a key). READ MAGIC (`rn363_b`) and DETECT MAGIC (`dn363_b`): MOONSHINE CASTS / <SPELL> on rows 19-20
to about 0.45 s, MOONSHINE / IS AFFECTED on rows 18-19 to about 0.9 s, then the list: **ours' words and rows**. Chat
362's "no line at all" was a misread film (its first shot at 1.3 s). BLESS by BAND AIDA (`bl363`): a line for each
member (BAND AIDA at 1.3 s, MOONSHINE at 2.4 s, the list by 3.5 s: all six at about 0.45 s a page). Left: the pace
(about 0.4 s a page against ours' 1 s; known-differences).

### Compared (main chat 362, 2027-01-01): SCRIBE with nothing to copy; one fix (lab only)

klab `tr362` (`SL=H ONLYO=1 runk.sh` from `g324/kr_p26` as is; ours `ours362.sh`, NOQOL). The camp's member moves on
Down (End does nothing: `sc362`). MOONSHINE (the magic-user) holds three MU scrolls (CHRDATH5.STF items 5, 7, 8: kind 39,
spells 46/49/52, 12, 54/86/89; byte 53 holds 36 / 16, so Pool's read-flag byte is something else here) with 46 and 52
not known; her memory holds no Read Magic (`sg362` o4: SLEEP, STINKING CLOUD, FIREBALL, ICE STORM). `sd362`, `se362`,
`sf362` (`e|down x4|m|s`, then Enter; shots at 0.1, 0.3, 0.8 and 1.8 s): **the box empties** (THE PARTY MAKES CAMP...
gone), **no note**, SCRIBE stays lit, no list. Ours said MOONSHINE / HAS NO COPYABLE SCROLLS (Pool's): **fixed**,
game.json menus `scribe_none_note` false (camp_screen.gd). Ours `o_sf362` o3-o5 **0 px** against `sd362_o3`,
`sf362_o4`, `se362_o6`. **Still open:** SCRIBE THESE SPELLS? needs a scroll the original lists (Read Magic first, or
Champions' read flag: its id is in START.EXE's unpacked spell table; ours also tells Champions' scrolls by ITEMS slot
11-13, where Champions' kind 39 has slot 10, as Silver's: Silver has game.json `scroll_types`, Champions none yet).

**SCRIBE reached** (the same chat; `so362`, keys in tools/lab/README.md 'Chat 362'): MOONSHINE memorizes READ MAGIC
(MEMORIZE THESE SPELLS? YES), MAGIC REST's REST (to 15:16), CAST READ MAGIC: **the list again with SLEEP (2) lit** (the
cast row kept; sm362 o15, sn362, so362 o15; ours lit ICE STORM: **fixed**, game.json `cast_keeps_light`, Curse's);
Esc, SCRIBE: MOONSHINE'S SPELLS ON SCROLLS, 3RD LEVEL DISPEL MAGIC, HOLD PERSON (known), PROTECTION FROM EVIL, 10'
RADIUS, PROTECTION FROM NORMAL MISSILES, 4TH LEVEL FUMBLE, REMOVE CURSE, the last lit (o17); DISPEL MAGIC marked (o19);
Esc: **MOONSHINE'S SPELLS TO SCRIBE** (o20; ours SPELLS TO BE SCRIBED: **fixed**, words `spells_to_scribe`); Esc:
**SCRIBE THESE SPELLS? YES NO, yellow, NO lit** (o21, o22: Curse's; equal). Ours saw no Champions scroll: **fixed**,
game.json `scroll_types` [39, 40] (40 the cleric's Cler Scroll, `g324/kr_g24`). Ours `o_sr362` o15, o20-o22 **0 px**.
**Open:** ours lists ENLARGE (id 12, the Red MU Scroll's one spell, known to MOONSHINE as HOLD PERSON is) between the two
white scrolls' spells (`o_sr362` o17-o19); the original lists the white scrolls' six only. The rule is not read (a robe's
colour? the scroll's byte 53, 16 against the whites' 36?); known-differences. The cast's own lines (`st362` o15-o20, shots at 0 to 3.8 s): the original goes straight
back to the list, no line; ours shows MOONSHINE / IS AFFECTED over the camp first (about a second): open, known-differences.

### Compared (main chat 361, 2027-01-01): MEMORIZE THESE SPELLS?; one fix (lab only)

klab `tr361` (`SL=H ONLYO=1 runk.sh` from `tr361/kp361`: `g324/kr_p26` with BAND AIDA's first memorized spell cleared,
CHRDATH3.SAV 0x46 (the memorized list 0x46-0x55 here, sorted, the empty slots first); ours `ours361.sh`, NOQOL). `cm361`
(`down|down|e|m|m|up|up|m|esc|n|esc`): RESIST COLD memorized (CLERIC SPELLS: 2 to 1, o8); Esc: **BAND AIDA'S SPELLS TO
MEMORIZE**, *RESIST COLD, EXIT (o9); Esc: **MEMORIZE THESE SPELLS? YES NO with NO lit** (o11: Curse's, not Silver's
YES): equal. Ours titled the page SPELLS TO BE MEMORIZED: **fixed**, game.json words `spells_to_memorize`. Ours
`o_cm361c` o11-o13 0 px (ours' keys Up x4: its list still lacks the god's SPECIAL group, two lines shorter; the open
request to Combat).

### Compared (Combat 281, 2027-01-01): the camp's MEMORIZE, the god's SPECIAL spells; one fix (lab only)

Main 359's request. Lab `~/gbr/combat_lab/combat281` (the original: klab `combat267/klab` on :85, slot H = main 324's
`g324/kr_p26`; ours: `combat267/ours267.sh` over the same save, `o_m281`, `o_m281b`; `cmp.py`).

- **Where the god's spells are kept:** the game record's known bytes (spells_known 0x63: BAND AIDA, Mishakal, knows 104
  REMOVE CURSE, 105 BLESS, 106 CHARM PERSON; BOO BEGONE, Majere, 102 SILENCE 15' RADIUS), no .WIZ; the ids 101-107 are
  class 2 at level 0 in START.EXE's table (the gods' extra spells). The label is GAME.OVR's, 0x1B15D, length-prefixed
  `   Special Spells:` (between `     Druid Spells:` and `Magic-User Spells:`).
- **Seen (the original, k1-k8):** BAND AIDA holds 104 and 106, so SPELLS IN GRIMOIRE opens with SPECIAL / BLESS (the one
  known and not held) and `   SPECIAL SPELLS: 1` under `    CLERIC SPELLS:` (k1, as main's cm359_o7); the light on it
  and MEMORIZE: the group goes, 1ST LEVEL's BLESS lit, `SPECIAL SPELLS: 0` stays (k3); Esc: `BAND AIDA'S SPELLS TO
  MEMORIZE` with SPECIAL / *BLESS (k5), then MEMORIZE THESE SPELLS? YES NO (k6), YES back to MAGIC (k7). BOO BEGONE, who
  knows and holds 102: no SPECIAL rows, `SPECIAL SPELLS: 0` (k8). Death Knights' rule (Combat 218) in every frame.
- **Ours** had no SPECIAL group or line: **fixed** (game.json special_spells with Champions' label, the known flags from
  the record when the game has no .WIZ: camp_screen.gd _specials_known); the pending list's title SPELLS TO MEMORIZE also
  found by main 361 (its words entry kept). Ours 0 px in all eight frames (m1-m3, m5-m8 to k1-k3, k5-k8; m1 also to
  main's cm359_o7).
- Not seen: a member who knows no god spell (no line, by Death Knights' rule), the rest's time for the level-0 pick.

### Compared (main chat 359, 2027-01-01): VIEW's ITEMS, the light after TRADE and DROP; one fix (lab only)

klab `tr359` (`SL=H ONLYO=1 runk.sh` from `g324/kr_p26`, SIR LOIN's list; ours `ours359.sh`, NOQOL). **The item menu's
light after a word with its own menu** (`cx359`: the SHIELD, T then E at TRADE WITH WHOM?: READY lit, o4; D, DROP IT?, N:
READY lit, o6; second look `cy359` on the SHORT BOW, o5 / o7; HALVE on the bow keeps HALVE lit, o8): Curse's first word.
Ours lit USE: **fixed**, game.json menus first_word_on_open gains `items`; ours `o_cx359b`, `o_cy359` pixel-equal (the
last frame: the mini-map, QoL). **HALVE / JOIN** on the 20 ARROWS (`cz359` o4-o6: 10 and 10, then one 60 ARROWS):
equal. **VIEW's SPELLS** (`cz359` o16 / o21, BAND AIDA and BOO BEGONE): the god's spells (REMOVE CURSE, CHARM PERSON;
SILENCE 15' RADIUS) under **SPECIAL**; ours read 1ST LEVEL: **fixed**, game.json `spell_level_zero` (as Death Knights').
**The camp's MAGIC** (`cm359`, `cd359`): CAST's list equal; MEMORIZE reads **SPELLS IN GRIMOIRE** (o7; fixed, words
spells_book) with a SPECIAL group (BLESS) and SPECIAL SPELLS: 1 that ours lacks (not built: request to Combat,
known-differences); **DISPLAY** has no title and a lit blank at 1,4, Down / Up move the light, End and Home do nothing
(`cd359` o3-o7), and the camp's box is empty after it (o8): **fixed**, menus `display_list`, `display_list_arrows`
(camp_screen.gd; the box for every game). Ours `o_cz359b`, `o_cm359b`, `o_cd359b` equal but MEMORIZE's group.

### Compared (main chat 358, 2026-12-31): ICON's lists, the camp after ICON, ALTER's LEVEL and ORDER; two fixes (lab only)

DOSBox (klab `krynn/klab/tr358`, `runk.sh` from `data/g324/kr_p26`, slot H). **ICON's lists** (`ci358`): PARTS (HEAD
WEAPON EXIT, NEXT PREV KEEP EXIT), 1ST-COLOR (WEAPON BODY HAIR SHIELD ARM LEG EXIT) and their Esc, as Curse's; **2ND-COLOR
reads FACE in HAIR's place** (o14; second look `cj358` o4): game.json icon_editor `face` (Curse's and Silver's too).
**The camp after ICON** (`cj358` o9): THE PARTY MAKES CAMP... gone once YES brings ALTER back (fixed for every game in
camp_screen.gd, silver-blades-changes §67). **LEVEL** (`cl358`): NOVICE SQUIRE VETERAN ADEPT CHAMPION; Esc back to ALTER
(o5), Enter takes the lit level and ALTER comes back (o8). Ours (`ours358.sh`, NOQOL) `o_cj358` and `o_cl358` pixel-equal (the last frame: the mini-map, QoL). **ORDER** (`co358`): PARTY ORDER:
SELECT EXIT, SELECT, PLACE, SELECT again; Esc: ALTER with **ORDER** lit (o7), then SAVE (o8), then MOVE (o9); ours lit
DROP, VIEW, AREA (EXIT's place): fixed with Curse's (menus alter_sub_esc_keeps_light covers ORDER's SELECT stage); ours
`o_co358b` equal after. **VIEW's ITEMS** (`cv358`, `cw358`): READY USE TRADE DROP HALVE JOIN EXIT; the lit item moves on
Down / Up (End and Home do nothing: Curse's opposite); TRADE WITH WHOM? SELECT EXIT, Esc there does nothing: equal (ours
`o_cv358`) but ours' End also moves the light (an extra key, known-differences).

### Compared (main chat 357, 2026-12-31): ALTER's DROP and ICON, as Curse's; two fixes (lab only)

DOSBox (klab `krynn/klab/tr357`, `runk.sh` from `data/g324/kr_p26`, slot H; ours `ours357.sh`). **DROP**: SIR LOIN / WILL
BE GONE, DROP FROM PARTY? with NO lit (`ca357_o3`); N lights DROP (o4); Esc does nothing (o6), Enter takes NO (o7); Y drops
him and ALTER lights **ORDER** (o14), Esc then the camp's SAVE (o15); second look `cb357` (Left, Enter: YES taken, ORDER
lit, then SAVE). Ours lit DROP after YES (Pool's): menus drop_yes_lights_first (Curse's, curse-changes 'main chat 357').
**ICON**: PARTS 1ST-COLOR 2ND-COLOR SIZE EXIT opened with SIZE lit (ICON's place, o8, o10), Esc: IS THIS ICON OK? with NO
lit (o9, o11), Y back on ORDER (o12); a black page with a black row 24, both boxes light grey with white top / left (two
pixels at the left) and dark grey right (two) / bottom. Ours drew Pool's grey page, COLOR-1 COLOR-2 and no light: game.json
icon_editor (lit, Curse's words, box krynn, black_page; scripts/ui/icon_editor.gd, Combat's screen, small and
flag-gated). Ours `o_ca357b` pixel-equal o1-o15 (o16: the mini-map, QoL). Not compared: the colour lists' words (Pool's).

### Compared (main chat 356, 2026-12-30): the camp's lights, as Curse's; eight fixes (lab only)

DOSBox (klab `krynn/klab/tr356`, `runk.sh` from `data/g324/kr_p26`, the Citadel's courtyard, slot H; ours
`ours356.sh`, `NOQOL=1` for the save list; Champions has no reconstruction: each rule seen in two runs). **FIX** ends with FIX lit (`cc356_o2`; ours SAVE):
menus fix_keeps_light. **Esc from the camp** leaves the camp's light for the walking menu: FIX lit gives SEARCH
(`cc356_o3`), SAVE lit gives MOVE (`cc356_o14`, `cd356_o9`); ours SEARCH every time: camp_esc_keeps_light. **MAGIC's CAST
and MEMORIZE lists** (MOONSHINE's), Esc: MAGIC lights CAST (`cd356_o5`, `o7`; ours MEMORIZE, SCRIBE): list_esc_keeps_light.
**The walking CAST list**, Esc: MOVE (`cd356_o11`; ours AREA): walk_cast_esc_keeps_light. **MAGIC's REST** lights ADD (the
shared light, as Curse; equal) and **Enter takes it**: REST TIME 00:00:05, no rest (`ce356_o4`; ours rested): camp_rest
enter_takes_lit. **SAVE WHICH GAME** lights **A** (`ce356_o7` with ALTER lit before S, `cf356_o24` with MAGIC lit; ours none):
save_letters_lit. A taken letter puts the shared light on its word (MAGIC's R gives ADD from CAST lit too, `cf356_o10`),
so A is SAVE's place, as Curse's; the site camp_save (camp_screen.gd) changes nothing there (harmless, kept). Second
look (`cf356`, another path): ALTER (ORDER) Esc: SAVE; the lists' Esc: CAST (o7, o9); REST, A, Enter: 00:00:10, no rest
(o12); Esc from the camp with ALTER lit: ENCAMP (o15); the walking CAST list's Esc: MOVE (o17); ALTER, SPEED lit, Esc:
MAGIC (o23). Equal: ESC from REST lights MAGIC's REST, then the camp's ALTER (the shared light);
QUIT TO DOS with NO lit, N: VIEW; CAST by SIR LOIN (no spells) at the walking menu lights MOVE in both. Ours after the
fixes: every row 24 equal, `ce356` pixel-equal.
**ALTER's SPEED and PICS** (`cg356`): Esc from SPEED with FASTER lit lights ORDER (o6), from SPEED opened on EXIT lights
SPEED (o8), from PICS ORDER (o10), then Esc from ALTER SAVE (o11); ours lit SPEED each time: menus
alter_sub_esc_keeps_light. **PICS reads PICS ON  ANIMATION ON  EXIT** (o9; ours Pool's MONSTERS ON PORTRAITS ON): menus
pics_animation, as Curse's (what PICS OFF changes in Champions not seen). Ours `o_cg356` pixel-equal (11 frames).

### Compared (Combat 280, 2027-01-01): J's patrols (all 21 bands) and J7's pursuers; row J checked

Lab `~/gbr/combat_lab/combat280` (`batchN.sh`, `seeds.py`, `tables.txt`, saves `ksv/` (game data: never commit); `both.sh`
and `k280.py` are Combat 274's, repointed to `~/gbr/combat_lab/klabdeps` since main's lab c269 is gone). Champions' save
keeps each script variable as a word: file offset 2 x (var - 0x4B00) + 1 (`[4BF2]` reads 64 at Neraka, MAYA's `[4C8B]` 1).

- **J, Neraka's patrols** (ECL2.64 0x8456, an event-0 square): `[4C07]` + 1 per step, at 10 with `[4C05]` (patrols met)
  at most 8, RANDOM 99 at most 8 (24 with `[7ECA]` 1): `[4C07]` 0, the band = base + RANDOM 6, base 7 on a square with
  bit 0x80 or with `[4BC9]` at least 14, else 0, and 14 in the base (`[4C08]` 1, set by 'YOU HAVE DISCOVERED THE SECRET
  BASE.'); two groups from the tables at 0x9477 on (the block's data begins 2 bytes in: the disassembler's 0x9475), each
  count + RANDOM n; MONSTROUS FORCES SPOT YOU AND ATTACK. (GUARDS SPOT YOU AND ATTACK. in the base); `[4C05]` + 1 after.
  The rest interrupted draws the same tables (0x84C3) with base 0 or 7 from the rest script.
- From Combat 274's `B_j4` (the Player's p388 `neraka_arrive`, MAYA along) with `[4C07]` 9: (1,8) W onto (0,8) (bands
  7-13), (15,9) W onto (14,9) with `[4C08]` 1 (14-20), (13,3) E onto (14,3) with `[4BC9]` 13 (0-6). The original's four
  draws forced by its seed (DS:0x43AE; `seeds.py`: the first seed giving RANDOM 99 under 9 and the band), ours by
  GBR_ROLLS (the same draws): band 12's first ours run (the tables read 2 bytes early) had 10 foes to the original's 13
  (9 giant centipedes, 4 giant rats), which the right tables and the seed's draws 0, 5, 4, 1 give: the seed's second look.
- Every band placed equal and its won page equal (ours' worth / 6, and ours' page for band 16: 177): band 0 **11/11, 220**;
  1 **11/11, 136**; 2 **13/13, 246**; 3 **13/13, 300**; 4 **14/14, 345**; 5 **13/13, 245**; 6 **13/13, 55**; 7 **16/16, 32**;
  8 **13/13, 285**; 9 **11/11, 190**; 10 **17/17, 348**; 11 **15/15, 19**; 12 **20/20, 54**; 13 **13/13, 200**; 14 **11/11,
  220**; 15 **10/10, 165**; 16 **12/12, 177**; 17 **15/15, 300**; 18 **15/15, 279**; 19 **11/11, 131**; 20 **10/10, 143**
  (`np0`-`np20`).
- **J7 without MAYA** (0x8720: SIR KARL STAGGERS UP THE STAIRWAY AHEAD ... HIS HEAD LOLLS BACK AND HE DIES., then with
  `[4C8B]` not 1 SIR KARL'S PURSUERS ARRIVE.: four baaz, four bozaks): `B_j4` at (9,14) W onto (8,14) with `[4C8B]` 2 and
  `[4C08]` 1 (from the west and the north: walls): **14/14, 300 each** in both (five FLEES IN PANIC in the original, all
  eight killed in the end; `j7w`).
- No fix. Row J checked: no Champions fight left in it.

### Compared (Combat 275, 2026-12-30): L's minotaur patrol and pier, D's secret-door fights, C12's SEARCH skeletons, Jelek's inn; two fixes

Lab `~/gbr/combat_lab/combat275` (`both.sh` and `ours2.sh` over Combat 274's `k274.py` and combat267's `ours267.sh`;
`pg.py`, k274 that only shoots after each |-part of the keys; `geo.py` prints a GEO block's events and walls; `cmp2.py`
compares ours' scaled shots with the original's frames outside the mini-map; lab copies in `ksv/` by g324's `krsv.py`
with GEO=f:blk). **Two differences, both fixed.**
- **L, the minotaur patrol** (ECL3.80): the step script sets [4CB0] to 255 whenever x is under 10 (so a poke at 14,10 is
  undone), and event 19 at 3,2 / 3,4 / 3,6 facing west goes straight to it (0x94B1 to 0x8749, no roll). From Combat 273's
  `E_de` at 4,2 W (`E_p19`): YOU ARE STOPPED BY A MINOTAUR PATROL. / WHAT DO YOU DO? / PARLAY FIGHT RUNAWAY equal but ours'
  mini-map and the SEARCH word (`c275p19pg` p01, ours `o_c275pg`); FIGHT (`seed=0`, three minotaurs; ours GBR_ROLLS=0)
  **9/9, 546 each** in both (`c275p19`).
- **L, the pier** (event 24 at 1,12, 0x99AA; [4CAE] 59, the woman rescued): YOU SEE THE WOMAN WHOM YOU RESCUED ..., the
  amulet, journal 19, SHE DISAPPEARS AGAIN., EXIT: seven frames equal but the mini-map and the SEARCH word (`c275pier`
  p00-p06, ours `o_c275pr`). Event 25 is the screams (0x9B5D), not the pier.
- **D, the secret doors** (ECL2.48, the second list): event 31 at 8,5 and 33 at 8,1 are doors (EAST, WEST); **32 at 9,2**
  (NORTH! DRACONIANS POUR THROUGH THE DOOR!, 0x90F7) and **34 at 5,0** (YOU ARE ATTACKED BY THE MINIONS OF TAKHISIS!, 0x9191)
  the fights. The search 0x9BC6 goes member by member: the race [7C72] at 5 or under (not human) counts 1, under 2 (an elf)
  one more, SEARCH one more; a human without SEARCH draws nothing; RANDOM 5 under the count finds the door. From `I_g21`
  (9,3 N and 6,0 W: `I_s32`, `I_s34`), `seed=0`: **BAND AIDA HAS FOUND A SECRET DOOR** in the original (`c275s32pg` p01, and
  at 8,1 `c275s33pg` p01: SIR LOIN and AXEL GREASE, human, drew nothing), **SIR LOIN in ours**. Ours read the window's
  0x72 as 0 for everyone (Silver's window read with no race_at). Seed CF7D5733 (a first draw of 1): BAND AIDA again
  (`c275s32r1` p01), so an elf counts 2: the race is the record's own byte 0x5A in Champions' numbers (6 human, 1
  Qualinesti), as the Citadel's disguise reads it (ECL3.96 0x9663: no dwarves or kender, 3 to 5). **Fixed** (ecl.json
  window_game 0x72 -> 0x5A): ours' two frames now equal outside the mini-map (`o_c275s32f0`, `o_c275s32f1`). The fights:
  32 **13/13, 192 each** (1053 + 100 steel's worth over six), 34 **15/15, 347 each** (`c275s32`, `c275s34`).
- **C12, the SEARCH skeletons** (ECL1.34 event 12, the room 0-2,6-7, 0x8863): `s` turns SEARCH on (the place line shows
  it; Combat 270's Enter then took the lit SEARCH and turned it off); the copy faces a wall, so LOOK (`l`) runs the square
  again: PILES OF SKELETONS ..., YOUR SEARCHING IS SUCCESSFUL ... (`c275c12c` p04-p08). The fight **24/24**; the original
  **27 each** with five skeletons TURNED (status 3), ours 42 with all killed: (252 - 5 x 18) / 6 = 27, equal by Combat
  268's rule (`c275c12`).
- **F, Jelek's inn** (ECL2.50 0x8105, rest interrupted on an inn room, event 6 at 1,10-1,15; the room's rest script makes
  every 5-minute step interrupt: [7ED3] 100, [7ED2] 1): a copy of `F_f7` at 1,11 with [4C73] 255, [4C7A] 1 and SKYLA's
  files taken out (`F_inn`; the handler adds 1 and 2 is the fight). ENCAMP, REST: the original's menu is **REST DAYS HOURS
  MINS ADD SUBTRACT EXIT** (Curse's columns and hot letters; `c275inn` p02, `c275inn2` p02-p03), ours had Pool's INC DEC
  (A did nothing). **Fixed** (game.json camp_rest.menu): the rest frames 0 px. H, A, A, A, REST: at 04:30 A CRACKLING
  SOUND FILLS THE AIR. ... 'THEY KILLED SKYLA.' (p04; ours equal but the SEARCH word); the fight **14/14, 426 each** in
  both (2559 / 6; `c275inn`).
- Left: no Champions fight in rows C, D, F, L. N's rest spot and the way into Duerghast are pages (main's).

### Compared (Combat 274, 2026-12-30): M's high cleric's chamber, Huerzyd's two draconian fights; L's bridge; F's three fights; D's seven patrols and six fixed fights, J's eleven, Q's random draconians, M/N's and L's random bands

Lab `~/gbr/combat_lab/combat274` (`batchB.sh`, `batchM.sh`, saves `ksv/`; `both.sh` and `k274.py` are Combat 270's and
269's with a longer boot wait, the PC being slow). Huerzyd from main 323's `nT` (slot G, ECL3.81), Sanction from Combat
273's `E_de` (slot E, ECL3.80). No difference.
- **M, the high cleric's chamber** (event 16 at 11,8-13,9, 0x90BA; SEARCH on, [7ECA] 1: `s`, Enter, then the step from
  12,9 W): YOU'VE FOUND A TREASURE HIDDEN IN A SECRET DOOR UNDER THE CLERIC'S BED., TREASURE 0, 0, 0, 0, 0, 3, 2, 130:
  3 gems (750), 2 jewellery (4400) and two random items (list 130), 400 a plus each. **Dice, equal by the rule:** the
  original **991** each in four runs (main 275's and `hc1`-`hc3`: two +1 items, 5950 / 6) and **1058** in `hc4` (one +2,
  6350 / 6); ours 1058 (`o_hc1`), then 991 three times (`o_hc2`-`o_hc4`). Main 275's 858 (5150 / 6) was ours before
  main 325 built Champions' random items: closed.
- **M, event 12** (13,2-14,3, 0x8B3A; [4CB5] bit 8 clear): YOU ARE ATTACKED BY DRACONIANS! (four of monster 1, two of 4,
  three kapaks, two sivaks; SPRITE_START 25, 0, 25): placement **17/17** (`c274m12`), **541 each** in both.
- **M, event 29** (11,0-12,1, 0x9679; [4CB5] bit 4 clear): YOU STUMBLE UPON SOME DRACONIANS IN THE MIDST OF SETTING A
  TRAP. (six of 1, one of 4, one sivak): placement **14/14** (`c274m29`), **337 each** in both.
- **L, the bridge** (ECL3.80's on-move at a map edge, [7ED5] 1: from 0,8 W, the square's event neither 1 nor 10, [4CCA]
  127): WHERE DO YOU WISH TO GO? HUERZYD DUERGHAST, DUERGHAST ([4CF3] 0, [4CCC] bit 128 clear): A BRIDGE OVER A RIVER OF
  LAVA IS GUARDED BY DRACONIANS., ATTACK GUARDS, DRACONIANS RUN TO THE FAR END ... (five kapaks, four sivaks):
  placement **15/15** (`c274br`), **647 each** in both. The keystone's page after the pile not looked at.
- **F, Jelek (ECL2.50)**, from main 272's `f13` (slot F, 10,13 S, Skyla along) and the Player's p379
  `safehouse_rested2` (slot H, MYSELLIA in the party: seven share): **F7's horde** (event 15 at 10,14, 0x967C: the
  escort's lines, A HORDE OF EVIL CHARACTERS ATTACK. A SMALL FIGURE JOINS THE BATTLE ON YOUR SIDE.: MYSELLIA, six of 36,
  four of 46, three of 52) placement **20/20** (`c274f7`), **740 each** in both; **the silver rose** (event 13 at 2,2,
  0x94C6, from 3,2 W; [4C7B] 0: BLACK SHAPES SWIRL DOWN UPON YOU., three black dragons) placement **10/10**
  (`c274ro`; ours' first `cells` came after MYSELLIA's first turn, 28,16: read before it, `o_c274ro2`, 31,14 as the
  original's), **670 each** in both; **F14's bodies** (event 14 at
  2,1, 0x95AA, from 2,2 N with [4C7B] 255; FIGHT: five zombies, two ghasts, two ghouls, TREASURE 12 gems, 5 jewellery,
  ITEM block 51) placement **16/16** (`c274f14`); the share is TURN's dice: the original **2622** twice (`c274f14`,
  `c274f14b`: both ghasts IS TURNED, status 3, gone) and **2582** (`c274f14c`: seven turned), ours **2697** with every
  foe defeated (`autowin`): 18880 / 7, less the two ghasts' 525 = 2622, less the ghouls' and three zombies' 280 more
  = 2582: equal by Combat 268's rule (a turned undead gives nothing).
- **D, Gargath's seven patrols** (ECL2.48 0x84C4 on an event-0 square: RANDOM 99 under 9, then MONSTERS ATTACK! with the
  band by [4C0A] from the tables at 0x9C64, [4C0A] + 1 after each): from the Player's p367 `kr367_d1won_I` (slot I) at
  9,13 E onto 10,13, [4C0A] poked 0-6. **The original's roll forced by its seed** (new: Champions' RandSeed is Turbo
  Pascal's at **DS:0x43AE**, found by two DS dumps around one step of Huerzyd's (one draw: 0xEF8C5DC4 to 0x1C36E4D5);
  k274.py's key `seed=0` makes the step's draw 0); ours by GBR_ROLLS=0. Every placement equal: patrol 0 (four zombies,
  an elvish curate, nine giant rats) **20/20**, 1 **14/14**, 2 **13/13**, 3 **14/14**, 4 **15/15**, 5 **14/14** (`c274p5b`;
  the first run's watch missed the start), 6 **16/16** (`c274p0`-`c274p6`). Won pages: 1 **403**, 2 **376**, 4 **386**, 6
  **385** in both; 5: the original **263** with AXEL GREASE down (1316 / 5), ours 219 with six standing (1316 / 6); 0 and
  3: the original's cleric TURNED undead, which give nothing (Combat 268): 0 the original **83** = (578 - two zombies at
  38) / 6, ours 96 with all killed; 3 the original **82** = (746 - three ghouls at 83) / 6, ours 124 (each figure's worth
  by a lab print in combat267's proj, `o_c274p3x`). Equal by the rules.
- **D, Gargath's fixed fights** (the second event list, [4C5C] 255; from the same save, each beside its square): event 21
  at 1,0 (THE UPPER GATE HOUSE ..., ATTACK) **16/16, 434 each**; 30 at 7,7 (DRACONIAN GUARDS ARE POSTED ..., FIGHT) **13/13,
  192**; 40 at 13,6 (OFFICERS ARE STUDYING PLANS ..., ATTACK; ITEM block 48's pluses in the share) **13/13, 581**; 41 at
  11,10 (SOLDIERS SHARPENING WEAPONS, ATTACK) **19/19, 654**; 43 at 12,1 (A CLERIC ORDERS ZOMBIES AND SNAKES TO ATTACK!, the
  fight at the step; 500 steel, 3 gems, 2 jewellery) **17/17, 1379**; 45 at 4,0 (THIS ROOM IS HEAVILY GUARDED ...) **19/19**,
  the original **572** with SIR LOIN down and a kapak and a baaz got away (status 3): (3081 - 147 - 153 + 2 x (55 - 15
  steel, the two kept their 10 and 5)) / 5 = 572; ours 531 with all killed and six standing (`c274g21`-`c274g45`). Not
  fought: 32 and 34 (behind the secret doors: SEARCH and a roll), 27-29 (pages).
- **J, Neraka (ECL2.64)**, the Player's p388 `neraka_arrive` (slot B, [4C8B] 1: MAYA, monster 23, loaded on the
  party's side in each), each beside its square: a step, one page, the fight. Eleven fights, placement and won pages
  equal (the share over the six members; MAYA's foes count, she takes none): event 4 at 1,8 **17/17, 153**; 5 at 13,8 (THE
  ENTRANCE IS GUARDED.) **11/11, 129**; 6 at 15,11 **14/14, 231**; 8 at 8,12 **13/13, 183**; 9 at 9,10 **12/12, 197**; 12 at
  15,9 **17/17, 313**; 14 at 12,15 **12/12, 237**; 15 at 14,15 (eleven of monster 5) **18/18, 58**; 16 at 13,3 **13/13,
  207**; 19 at 5,9 **14/14, 252**; 22 at 6,12 (a jewel: 2200) **8/8, 775** (`c274j4`-`c274j22`). Not fought: J7's (only
  without MAYA) and the patrols on event-0 squares ([4C07] to 10).
- **Q, MORE DRACONIANS ARRIVE TO BLOCK YOUR WAY.** (ECL3.96 0x9489 on events 3, 5, 8-12: RANDOM 99 under 20 while
  [4C09] is under 8, then 1 + RANDOM 2 baaz and 2 + RANDOM 2 bozaks), from Combat 273's `F_qw2` (slot F) at 9,8 S onto
  9,9: `seed=0` gave the original the draws 0, 1, 2 (two baaz, four bozaks), as `tpseq.py 0 100 3 3` predicts (the
  seed's second look); ours GBR_ROLLS=0,1,2: placement **12/12** (`c274qr`), **245 each** in both.
- **M and N, Huerzyd's random bands** (ECL3.81 0x83B4 on an event-0 square: RANDOM 99 under 6; [4C0A] poked 0, the save's
  255 having ended them): from main 323's `nT` at 10,12 S onto 10,13 with `seed=0` / GBR_ROLLS. YOU ENCOUNTER A PATROL. (the
  five in turn by [4C09], tables at 0x98A7): placement **14/14, 13/13, 12/12, 12/12, 13/13**, won **639, 251, 306, 362, 571**
  each in both (`c274hp0`-`c274hp4`); MOBATS SWOOP DOWN IN RAVENOUS FURY! ([4CB7] 128; 2 + RANDOM 6 mobats: the seed's
  second draw 5, seven, ours GBR_ROLLS=0,5) **13/13, 332** (`c274hmb`).
- **L, Sanction's random bands** (ECL3.80 0x8572 on an event-0 square: RANDOM 99 under 6 while [4C09] isn't 255): from
  Combat 273's `E_de` at 14,10 E onto 15,10, [4C09] poked 0 (the save's 255 having ended them), `seed=0` / GBR_ROLLS.
  SWAGGERING MERCENARIES ARE SPOILING FOR A FIGHT., FIGHT (the eight bands by [4C0A], tables at 0x9D6E): placement **11/11,
  12/12, 13/13, 13/13, 12/12, 12/12, 13/13, 13/13**, won **662, 794, 516, 818, 636, 835, 517, 927** each in the original
  (`c274lm0`-`c274lm7`, band 5 `c274lm5b`: SEARCH is on in this save and the first run's key came before the menu); ours
  the same but band 4, **769** with all killed: the original's party charmed an EVIL CHAMPION, who ended on the party's
  side and counts nothing (4614 - 795 = 3819 / 6 = 636; ours' charm at a fight's end not exercised, `autowin`).
  MINOTAURS ATTACK! ([4CB0] 128; 3 + RANDOM 7: the seed's second draw 0, three) **9/9, 546** (`c274lma`). Not fought: the
  minotaur patrol ([4CB0] 255: the copy loads on an EXIT-only menu that neither Esc nor Enter cleared).
- Not fought: Jelek's inn (0x8398: the rest interrupted a third time without Skyla, a roll; the seed would serve, but a
  rest's interruption wants its own setup).

### Compared (Combat 273, 2026-12-30): L's dark elf, drunk minotaurs and thieves' guild; Q's second wave

Lab `~/gbr/combat_lab/combat273` (`batchQ.sh`, saves `ksv/`), Combat 270's tools (`both.sh`, `place.py`, `events.py`) on
Combat 270's `E_lc` (slot E; [4C3A] 0 and [4CCA] 127: ECL3.80's full search list at 0x84F0). 14,10 and 10,14 sometimes
load on an EXIT-only menu: Esc first (it does nothing at the main menu), then MOVE. No difference.
- **The dark elf** (event 7 at 14,11, 0x8BF5; [4CAE] bit 4 clear, [4CB3] 255): YOU FIND A DARK ELF SURROUNDED BY
  FIGHTERS., WHAT DO YOU DO? LEAVE ATTACK PARLAY, ATTACK (0x8C8F: seven evil champions, an elvish mage): placement
  **14/14** (`c273lde`), **1948 each** to six in ours and in the original's first run (its second: 2922 each to the four
  standing, the same 11688).
- **The drunk minotaurs** (event 15 at 9,9, 0x9381; [4CAE] bit 128 clear): SOME EXTREMELY DRUNK MINOTAURS ...; 3 + RANDOM
  7 minotaurs: the original's ten (the roll 7), ours with GBR_ROLLS=7: placement **16/16** (`c273ldm2`), **1820 each**.
- **The thieves' guild** (event 22 at 10,15, 0x9803; [4CCD] 3 poked: the thief's sign): the two pages, BLUFF LEAVE
  ATTACK, ATTACK (0x990C: five evil champions): placement **11/11** (`c273ltg`), **662 each** in both.
- **Q, the door's second wave** (ECL3.96 event 7 at 6,8 with [4C03] bit 8 set, from Combat 270's `F_q7` poked: 0x8E86):
  ANOTHER WAVE OF ENEMIES ATTACK. DO YOU FLEE?, NO (two sivaks, three red dragons): placement **11/11** (`c273qw2`), **1868
  each** in both. Not fought: the random MORE DRACONIANS ARRIVE squares (RANDOM 99 < 20 at each step; no seed hook in k269).

### Compared (Combat 270, 2026-12-29/30): B's altar; K's mobat rooms, centipedes and rats; L's cell; C's catacombs (eleven); E's keep (six); Q's citadel (five)

Lab `~/gbr/combat_lab/combat270` (archive combat270_lab.tgz). Tools as Combat 269's, with `combat270/tools/both.sh <save>
<tag> "<orig keys>" <opening key> "<ours keys>"`: the original (k269, HP1 HP1ALL HPPARTY, CELLSNEW=<the opening key>),
then ours twice (`cells` after the key; `autowin` before it and the won page's shot). Lab saves by main 324's `krsv.py`
(GEO=2:66 or 3:80) from main's `g323/kr/kD` (slot J) and `lW` (slot E), each beside its square; the squares from the
script's map (the event byte & 63) and the search block's ON_GOTO (`tools/ecl.py dis`). No difference.
- **B5, the altar** (`g324/kr_bA`, slot C, 12,6 S: Enter, up, YOU LOOK DOWN UPON CLERICS ..., THE EGGS SUDDENLY
  EXPLODE ..., A CLERIC SPOTS YOU ...): five baaz, three black robe mages, two clerics, an evil curate; placement
  **17/17** (`ba1`; ours `o_ba1`), **589 each** in both (`o_ba2/w1.png`; seven fled in panic, none got away).
- **K, ECL2.66's search events** (event = the square's byte & 63): 14 at 4,2 (the hanging prisoner, ATTACK: four mobats,
  four evil fighters) **14/14, 410 each**; 16 at 1,4 (THINGS STOP CHEWING ON A CORPSE ...: a mobat, twelve giant rats)
  **19/19, 65 each** (393 / 6); 20 at 6,5 (CREATURES DROP ON YOU FROM ABOVE.: four mobats) **10/10, 190 each**; 21 at 5,7
  (THE ROOM ECHOES WITH THE SCREECHING OF MOBATS ...: six mobats) **12/12, 285 each**; 15 at 0,0 (the man smeared with
  honey, RESCUE: nine centipedes) **15/15, 48 each**; 18 at 2,7 (the cage of rats, ATTACK: three evil fighters, six giant
  rats) **15/15, 174 each** (`k14`-`k21`; ours `o_k14`-`o_k21w`).
- **L, the cell** (event 9 at 9,5, from 8,5 E; [4CAE] bit 8 clear): YOU SPOT A YOUNG WOMAN ... MINOTAURS EMERGE FROM THE
  CELL AND ATTACK! starts the fight at the step (no key); 3 + RANDOM 7 minotaurs: the original's six (the roll 3), ours
  with GBR_ROLLS=3: placement **12/12** (`lc1`; ours `o_lc1`), **1092 each** in both.
- **C, the catacombs (ECL1.34)**, lab copies of the Player's `E_kr361_c2_door_E` (slot E, every catacomb flag clear) by
  `combat270/tools/place.py` (beside the square, facing it); events 21, 22 and 25 fight only once some of event 18's foes
  got away ([4C56] 255, set at 0x8F2C): poked. Eleven fights, every placement equal and every won page equal by ours'
  rules (members down share nothing, foes that got away or were turned away give nothing; the sums by a lab print of each
  figure's worth in combat267's proj):
  event 2 at 8,1 (the cleric destroying papers: a cleric, seven skeletons, four zombies) **18/18, 25 each**: ten undead
  TURNED and gone, the cleric 133 and one skeleton 18 = 151 / 6; event 5 at 4,3 (the argument, ATTACK) **14/14, 209**
  (SIR LOIN down: 1047 / 5); event 6 at 4,2 (the bronze eggshells, ATTACK: seven baaz) **13/13, 190**; event 8 at 9,4
  (giant rats and skeletons boil up) **14/14, 7** (three skeletons turned: five rats of 9 = 45 / 6); event 18 at 7,4 (THERE
  THEY ARE!) **18/18, 174** (four baaz got away: 1698 less four of 163 = 1046 / 6); event 21 at 10,9 (the patrol's ambush)
  **15/15, 209**; event 22 at 10,7 (HOBGOBLINS TRY TO PREVENT YOU ..., the fight at the step) **16/16, 50**; event 25 at
  11,11 (the vague mutterings, ATTACK) **23/23, 243**; event 28 at 3,15 (the mass of hobgoblins and humans, ATTACK)
  **21/21, 241** (AXEL down: 1206 / 5); event 29 at 1,9 (the hobgoblins filing out: two white dragons, seven hobgoblins)
  **15/15, 323**; event 16 at 13,5 (the whirling light, recognised: JERK AWAKE, then the ambush) **21/21, 1772** (the
  TREASURE's six gems, three jewels and ITEM1 block 38's POTION +1 and RING +1 count 8950 with the foes' 1687)
  (`c2`-`c29`; ours `o_c2`-`o_c29w`). Not fought: 7 and 13 (TREASURE only), 12 (SEARCH's skeletons), 17, 26, 27 (pages).
- **E, Gargath Keep (ECL2.49)**, lab copies of the Player's `G_e18_door` (slot G; the flags of events 5, 7, 20-22 and 46
  clear) by `place.py`; the tower top from the save itself (Enter, up, the stairs' UP, YOU ARE AT THE TOP OF THE TOWER
  ..., LARGE, BLACK SHAPES ...). Six fights, placement and won pages equal: event 5 at 10,10 (the practice room: two
  elvish curates, six evil fighters, two thaumaturgists) **16/16, 546**; event 7 at 15,10 (fighters dividing loot, with
  the TREASURE's 500 steel, 3 gems, 2 jewels) **13/13, 1410**; event 20 at 5,14 (the dice game, ATTACK: four elvish
  killers, three evil fighters) **13/13, 355**; event 21 at 9,7 (the kapaks at the door, ATTACK) **10/10, 111**; event 22
  at 11,6 (the crude altar: twelve, and ITEM block 49's two MU scrolls +2) **18/18, 841**; event 46 at 0,15 (MYRTANI
  ESCAPES. BLACK DRAGONS SWOOP DOWN ...: three black dragons) **9/9, 782** (`e5`-`e46`; ours `o_e5`-`o_e46w`).
- **Q, the Second Citadel (ECL3.96)**, lab copies of the Player's `F_q9_door_2_7` (slot F) by `place.py`. Five fights,
  placement and won pages equal: event 2 at 5,14 (a gate tower's contingent: four bozaks, three sivaks) **13/13, 572**;
  event 4 at 8,14 (DRACONIANS SWARM YOU AS YOU ENTER.) **13/13, 572**; event 7 at 6,8 (the door bursts open: a red dragon,
  four sivaks) **11/11, 1046**; event 13 at 11,11 (NEARLY REACHED THE TOP ..., MONSTERS LEAP DOWN FROM THE LADDER.: an
  enchanter, three evil champions) **10/10, 514**; event 25 at 15,10 (the dispirited guards, YES: two evil
  champions, four sivaks) **12/12, 773** (`q2`-`q25`; ours `o_q2`-`o_q25w`). Not fought: the random MORE DRACONIANS
  ARRIVE squares (RANDOM 99 < 20, the counts by the dice) and the second wave at 6,8.

### Compared (Combat 269, 2026-12-29): R's gate waves 2 and 3; H's 'SPIES!' pair, MOROG's pair, the patrol, the barracks, the money's draconians, both assassins' fights, the melee and the draconians' room, R's gate (6); G's crypt door and room 19; K's green dragons; L's warehouse

Lab `~/gbr/combat_lab/combat269` (archive combat269_lab.tgz; tool `combat267/klab/k269.py` = k268 with env HP1ALL, every
foe back to 1 HP at every tick after the first read, and HPPARTY, a standing member under 60 HP back to 90: with k268's
HP1 alone the original lost wave 1 to the bozaks' death blasts and a breath (`w1`), and the weakened party lost wave 2
(`w2`)). The chain from `C_rw` (`g327/kr_rw`): 7,9 N, Enter, up, the page, ATTACK; each won page, EXIT, STILL TREASURE
LEFT? NO, FLEE? NO, the next wave's page; waves 2 and 3 watched with NOLOAD, the cells read at A BATTLE BEGINS (the party
stays on AUTO, no menu).
- **Wave 1** (`w1c`): placement as Combat 268's `rw1o` (25 cells equal), 3929 each.
- **Wave 2** (`w2b`; twelve sivaks, twelve bozaks, six red dragons): placement **36/36**. The original's won page
  **2050 each**: all six red dragons and one bozak fled (status 3 at the end). Ours (autowin, all killed) 5326; less the
  fled (six dragons 2478 and 3 gems each, the bozak 247 and 20 steel) 12301 / 6 = 2050: **equal by ours' rule** (fled foes
  give no experience and no money, combat_screen.gd `defeated`). Second look: Combat 268's `rw1o2` (wave 1, two dragons and
  ten bozaks fled) 23574 less the fled = 14248, the original's page exactly.
- **Wave 3** (`w3`; twelve sivaks, eight bozaks, THE LAST STRAGGLERS TRY DESPERATELY TO STOP YOU.): placement **26/26**
  (ours `o_rw3c`); **1906 each** in both (none fled).
No difference.
- **H, 'SPIES!' and the ogres from the previous room** (`g324/kr_hS`, slot A, 4,8 W: Enter, up, the page, WALK PAST, the
  page, 'SPIES!' SHOUTS AN OGRE.): placement **12/12** and, after VIEW POOL EXIT and THE OGRES FROM THE PREVIOUS ROOM
  RESPOND TO THE NOISE., **12/12** (`sp1c`, `sp2c`; ours `o_sp1`, `o_sp2`); **180 each** for each fight in both. The second
  fight's A BATTLE BEGINS shows too briefly for a screen read: k269's CELLSNEW reads the records as soon as a fresh foe
  list is complete (THAC0 set) and the cells are the same twice running (a first try read a half-built list).
- **H, MOROG's ogres and the divided ogres** (`g331/kr_mt0`, slot A, 8,9 N: Enter, up, GREET, TELL ABOUT ASSASSINS, the
  page): placement **16/16** (ten ogres), then AS YOU FINISH OFF THE OGRES ... DIVIDE INTO TWO SIDES.: **20/20**, six ogres
  against the party and eight on its side (record +0x18A 0; ours' cells list them as party) (`mm1`, `mm2`; ours `o_mm1`,
  `o_mm2`); **300 and 180 each** in both, then THE ASSASSINS HAVE ARRIVED ... (main 331's pages).
- **H, the random patrol** (`g333/kr_pat`, slot A, 14,10 N: MOVE, up until A PATROL APPROACHES.; ATTACK): the original's
  came at the sixth step (14,4 N, 06:10), **ten ogres** (the roll 4, + 6); ours with main 333's lab GBR_ROLLS (now in
  combat267's `sync.sh`: 99 five times, then 4; one roll a step) the same square and clock; placement **16/16** (`pt1`,
  ours `o_pt1`), **300 each** in both (ours `o_pt2`).
- **H, the main barracks' ATTACK** (`g324/kr_hB`, slot A, 6,11 S: Enter, up, ATTACK; main 324 took GREET): twelve ogres,
  placement **18/18** (`hb1`; ours `o_hb1`), **360 each** in both, back on the walking screen at 6,12 S with no page.
- **H, PICK UP MONEY's draconians** (`kr_mt` as Combat 268's: the 27 ogres won (33 cells again), YOU HAVE SLAUGHTERED THE
  OGRE LEADERSHIP ... PICK UP MONEY, THE ASSASSINS ATTACK AS YOU SCRAMBLE FOR THE MONEY.): an aurak, five sivaks, three
  bozaks, six baaz, placement **21/21** (`mp1`, `mp2`; ours `o_mp1`). The original's page **1506 each**: AXEL down, a bozak
  and three baaz fled. Ours (autowin, all killed: aurak 2160 and 2 gems, sivak 512 and a gem, bozak 247 and 20 steel, baaz
  153 and 5 steel; a lab print in combat267's proj) 8309; less the fled 7533, over the five standing **1506**: equal by
  ours' rule (main 331's 2565 against 1384 was the members standing and the fled).
- **H, the assassins after MOROG's pair** (THE ASSASSINS HAVE ARRIVED AND FALL UPON THE DISORGANIZED OGRES.): four sivaks,
  three bozaks and the eight ogres on the party's side, placement **21/21**, the sides equal (`mm3`; ours `o_mm3`); **651
  each** in both (2789 and 1120 in coins, over six).
- **H, TELL ABOUT ASSASSINS with the agreement** (`g328/kr_mt`, slot A, 8,9 N: Enter, up, GREET, TELL, WHEN YOU REVEAL THE
  EVIDENCE ... A MELEE ENSUES.): ten ogres against the party and fourteen on its side, placement **30/30**, the sides equal
  (`ma1`; ours `o_ma1`), **300 each**; then the assassins as on the other path, **21/21** (eight ogres with the party),
  **651 each** (`ma2`; ours `o_ma2`, `o_ma3`).
- **H, the draconians' room** (`g328/kr_dr`, slot A, 7,4 W: Enter, up, DRACONIANS ARE WAITING HERE ...): an aurak, five
  sivaks, two bozaks, six baaz, placement **20/20** (`dr`; ours `o_dr`); the original's **1228 each** with four baaz fled,
  ours 8022 all killed, less the four (153 and 5 steel each) 7370 / 6 = 1228: equal by ours' rule.
- **R, the gate with [4CEB] 6** (`g326/kr_g6`, slot C, 7,9 N: Enter, up, THERE ARE FEWER GUARDS NOW ..., ATTACK): a sivak,
  a red dragon, a bozak, placement **9/9** (`g6`; ours `o_g6`), 712 each (main 326's page).
- **G, the draconians at the crypt door** (`g330/kr_cd2`, slot D, 12,14 S: Enter, up, the page): four kapaks, two
  bozaks, placement **12/12** (`cd2`; ours `o_cd2`), 207 each (main 330's page).
- **G, room 19's spectral minions** (`g330/kr_r20`, slot D, 13,3 E: Enter, up, the page, RIGHT, the sword taken, EXIT;
  Left Up Left Up Right Up to 13,1, NO, 'YOU ARE BEREFT OF HONOR!'): nine minions this time (main 330 saw ten: the count
  is the dice), placement **15/15** (`m19`; ours seeds 12 and 13, nine each), **2085 each** in both (nine of 1390; ours
  `o_m19w`). Ours' seed 11 read 14 cells after the fight had begun (a minion's cell gone): a late read, not a
  difference.
- **K, the green dragons' lair** (`g323/kr/kD`, slot J, 3,13 S: Enter, up, THIS CAVERN IS THE LAIR ...): two green
  dragons, placement **8/8** (`kd`; ours `o_kd`), **1551 each** in both (ours 4908 and two jewelry, 9308 / 6), TAKE POOL
  SHARE EXIT.
- **L, the warehouse's ATTACK** (`g323/kr/lW`, slot E, 5,1 S: Enter, up, THE WAREHOUSE IS CRAWLING WITH MINOTAURS., ATTACK;
  main 323 took LEAVE): three minotaurs, placement **9/9** (`lw`; ours `o_lw`), **546 each** in both (three of 1092), VIEW
  TAKE POOL EXIT.
No difference.

### Compared and built (Combat 268, 2026-12-29): the partly rows' fights O16 (the arena's corpses), O7, O18, H's six ogres and meeting room, R's first wave and hostages

Lab `~/gbr/combat_lab/combat268` (archive combat268_lab.tgz; tools in combat267: `klab/k268.py` = k267.py with env FRAMES,
a shot at every panel change). The original's walking menu wants Enter (MOVE) before the arrows.
- **O16, the arena's corpses** (`G_o16_door`, 2,3 N: Enter, up; two ghasts, four zombies, four skeletal knights, three
  ghouls): placement **18/18** (the 19th figure, the third GHOUL, past k267's 18 cells: ours 23,11). On AUTO the original
  won twice the same way (`o16o`, `o16o2`): BAND AIDA's TURN, SKELETAL KNIGHT and GHAST IS TURNED, the ghouls and (BOO
  BEGONE's TURN) the zombies IS DESTROYED, CONTINUE BATTLE at the first round's end, NO: **66 each** to six = 401 / 6, the
  four zombies (38) and three ghouls (83) alone; VIEW POOL EXIT (no treasure).
  **Difference, fixed (main path): a turned undead leaves the field at once.** GAME.OVR 0x16162 calls the take-out
  routine 0x352E7 (target, status 3): record 0x189 (in play) 0, status 3, the HP kept unless the status isn't 3, its cell
  DS:0x6242 + 4n cleared. Seen: `o16o2` m002-m003, each IS TURNED takes the figure off the field; the end frames with no
  foe left. Ours kept the turned on the field, fleeing, and the party killed them over 9-10 rounds (590 each, seeds 11,
  12); now down and gone as one that got away (combat.gd `_own_turn_undead`; Champions only, `turn_own`): seeds 11 and
  12 ask CONTINUE BATTLE at round 1's end, 401, 66 each.
  **Difference, fixed (display):** at CONTINUE BATTLE the panel keeps the last figure (ZOMBIE, AXEL GREASE; also
  Combat 267's `q9o`, `klo` ends) with no line; ours added Pool's CONTINUE BATTLE: YES NO there (game.json fight_menu
  `continue_prompt`, as Death Knights').
  The load at 2,3 N, Enter, up goes straight into the fight in both (`o16z` s00 1.5 s after the key; ours 2,2 UNDEAD
  ATTACK!); the YOU SEE PILES OF BODIES page is the step into 2,3 (main 321).
- **O7, the Dragonlance's draconians** (`I_o7_door_11_12`, 11,12 E: Enter, right, up, BASH (a strength roll: one run's
  failed), the page; four bozaks, four kapaks): placement **14/14**. On AUTO the original lost (`o7o`: a bozak's
  Lightning Bolt, Slow, two Stinking Clouds, the kapaks' paralysis), ours won seed 11 in 4 rounds (its bozaks cast Charm
  Person and Lightning Bolt too): dice. Every foe poked to 1 HP (`o7h`): **902 each**, VIEW TAKE POOL SHARE EXIT; ours'
  seed 11 902 each, the same menu (main 320's pages after, equal).
- **O18, the blue dragon** (`J_o18_door_2_7_buffed`, 2,7 S: Enter, up, the page): placement **7/7**. Both: SIR LOIN's
  FOOTMAN'S DRAGONLANCE HITTING FOR 88 (his own HP) kills the dragon; the original's breath killed MOONSHINE first (50 HP,
  no save shown), so **1610 each to five = 8050 = ours' 3650 + 2 jewelry 4400** (ours 1341 each to six, seed 11); TAKE POOL
  SHARE EXIT in both. The original asks CONTINUE BATTLE with the dragon dead; ours ends at once (the 2026-11-10 QoL).
- **H, the six ogres** (main's `g327/kr_h6`, slot A, 12,12 N: Enter, up, the page): placement **12/12**; won on AUTO in
  the original (`h6o`) and ours (seeds 11, 12), **180 each** (six ogres of 180) in both.
- **H, the meeting room's ATTACK** (`g331/kr_mt`, slot A, 8,9 N: Enter, up, ATTACK, the page; 27 OGREs): placement
  **33/33**; foes poked to 1 HP (`mto`): 810 each, ours 4860 / 6 = 810 (main 331's pages).
- **R, the gate's first wave** (`g327/kr_rw`, slot C, 7,9 N: Enter, up, the page, ATTACK; a sivak, six red dragons,
  twelve bozaks; k268 reads every record's cell, not 18): placement **25/25**; poked to 1 HP (`rw1o`): 3929 each, as
  main 327 and ours. Waves 2 and 3 not compared (a party left on AUTO skips the fight menu: k268 now reads the cells at A
  BATTLE BEGINS too; the chain's second try lost two members to the poked fight).
- **R, the hostages' red dragons** (`g327/kr_rh`, slot C, 7,6 S: Enter, up, the page): placement **10/10**; on AUTO both
  lost to the breath (`rho`, ours seed 11); main 327's poked win 2152 each.

### Compared and built (Combat 267, 2026-12-29): the partly rows' fights C2, K (the Prison Lord), I11, Q9, P13, Jadefang

Lab `~/gbr/combat_lab/combat267` (archive combat267_lab.tgz): the original by `klab/k267.py` (DOSBox on :85, the
Player's `.lab/stuck/champions-route` save on its own slot letter; the cells DS:0x623F + 4n and the records' side 0x18A,
status 0x188, HP 0x197, THAC0 0x18C, AC 0x18D at the first fight menu; every member on AUTO; env HP1 / CHARMPOKE /
CHARMWIN pokes, AFTER keys for the treasure pages), ours by `ours267.sh` (Xvfb :86, `cells`, `quickall`, `fightend`;
`cmpcells.py`). Each fight run to its end in both, ours over several seeds.
- **C2** (`E_kr361_c2_door_E`, up, Enter; seven warriors, two black robe mages): placement **15/15**; the to-hit needs
  equal to the records' THAC0 and AC (BAND AIDA 16, SIR LOIN 12, AXEL 11, the warriors 21 on AXEL). Won pages: 194, 291
  and 388 each by the members standing (6, 4, 3) in both, 1164 in all.
  **Difference, fixed (main path):** a fight that leaves nobody up on the party's side but a member charmed onto the
  foes' ends as **THE PARTY HAS FLED.**, 0 experience, and the party keeps only the charmed member(s), uncharmed; the
  others are left. Seen three times: `c2o3` (SIR LOIN and AXEL charmed, the four others down: the roster SIR LOIN, AXEL
  GREASE), `c2p1` (AXEL charmed, the others poked to 1 HP: AXEL GREASE alone, STATUS: OKAY, his effect list 0xE5-0xE6
  empty), `c2cw1` (SIR LOIN and MOONSHINE charmed, the foes poked to 1 HP: SIR LOIN alone). Ours ended the game (THE PARTY
  HAS FALLEN) in 3 of 5 seeds. game.json `charmed_count_as_fled`, `fled_removes_fallen`; combat.gd `charmed_members_up`
  (the flag `charm_fled`); main.gd's fled path.
  **Built from the code:** the fight's end takes eleven effects off every member (game.json `after_fight_removed`):
  GAME.OVR 0x6A0E-0x6A32 walks the party (DS:0x609A) and calls the remove-by-type routine 0x34194 with DS:[0x38F + k],
  k = 1..11; DS:0x390 = 03 0B 15 17 1B 23 28 33 34 35 1F (Silver Blades' list, 31 last). Ours had none, so a charm and
  its NPC control outlived a fight.
- **K, the Prison Lord** (`J_k_lord_door`, up, Enter): placement **18/18**. The original won on AUTO three times: 2100,
  2520, 6301 each by those standing, **12602 in all every time**. Ours 13802 with seed 22: the monsters 5052 and the money
  5550 equal, the event's TREASURE after the fight random (main 325): ours' seed 22 a Red MU Scroll +1 and Bracers
  (8 pluses in all), seeds 31 and 32 Plate Mail +1 and a Ring +1, a Spear +1 and a White MU Scroll +1 (5 pluses, 12602).
  Dice, not a rule. The foes FLEE IN PANIC with nine of twelve down (the original), ten (ours).
- **I11, the commandant's fight** (`J_so_i11_door`, up, Enter x3; the sivak, six kapaks, two enchanters, two curates):
  placement **17/17**. On AUTO the original lost (THE MONSTERS REJOICE: HOLD PERSON, LIGHTNING BOLT, CONFUSION); ours
  won seed 41 in 22 rounds. With every foe poked to 1 HP the original won: STEEL 60, GEMS 1 in the pile (ours the same),
  1286 each to three, **3858 in all = ours' 3488 + 370** with every foe defeated.
- **Q9, the uniformed humans** (`F_q9_door_2_7`, up, Enter: YES; five evil champions, two enchanters): placement
  **13/13**. Both won on AUTO: the original 764 each to six (every foe's worth but one EVIL CHAMPION's, 795, still up off
  the field at CONTINUE BATTLE), ours 779 (but one ENCHANTER's, 702, fled): a foe who got away isn't counted in both;
  VIEW TAKE POOL EXIT (no money) in both. BAND AIDA readies her STAFF SLING and puts the shield away with no foe beside
  her in ours (AC -4 to -2), as the original's C2 run (AC 0 to 1, the sling readied at the end).
- **P13, the main tower** (`H_p_courtyard_landed`, up, up, Enter; the sivak, five baaz): placement **12/12**; the
  original's 262 each to six with STEEL 25, GEMS 1 in the pile, ours 1277 + 300 = 1577, 262 each, the same money.
- **I, Jadefang** (`J_p395_jade_door2`, up, Enter for BASH, Enter, Enter; the green dragon and her guards): placement
  **16/16**. On AUTO both lost to her poison breath (three breaths: 36 HP, 18 on a save). With every foe poked to 1 HP
  the original's won page gave 5537 each (`jdh`, B00), ours 5537 with `autowin` (`o_jda/a01.png`); the pile STEEL 500,
  GEMS 23, JEWELRY 8 in both (`jdh` B03-B04).
- **Open (not seen):** a member who ran away from a confusion (ours' Curse fear 142, control 0xB3) keeps the NPC byte
  after a won fight in ours ("SIR LOIN TAKES AND HIDES HIS SHARE.", o_i11w); Champions' list above has no fear id, and no
  original run has shown that case.

### Built (main chat 325, 2026-12-27): random treasure

A TREASURE whose item list is 128 + n now makes n items by Champions' own rules (`scripts/game/treasure_maker.gd`,
rules "champions"; `content/champions/game.json` random_items and start_exe creation). Read from Champions' GAME.OVR
(*code*; no rebuild of a Krynn game exists): the kind at 0x2843 (a d100: 1-20 a weapon by further dice, 21-65 a
magic-user's scroll, 66-70 a cleric's, 71-80 a shield, 81-85 a ring of protection, 86-95 armour by a d20, 96-100 a d6),
the item at 0x2C92B (plus a d10: 1-9 +1, 10 +2; Silver's weights; its own prices; a magic-user's scroll red or white
by a d2, each spell's level a d4 and its spell from START.EXE's row for that robe and level by the row's own die; the
specials from DS 0xB88 with plus and saving plus 1). START.EXE is EXEPACKed: its data segment is paragraph 0xBC6 of
the unpacked image, found by `anchor_bytes` (no creation tables yet, so CreationRules stays off).
**Seen** (klab `tr325`, a lab copy of the Player's `H_p_courtyard_landed` at 13,10 E, the Citadel's cache ECL3.96
0x9B4E, TREASURE list 130): the original 1358 XP each in two runs (RED MU SCROLL and PLATE MAIL; with SEARCH on, WHITE
MU SCROLL and BANDED MAIL; the original's dice repeat from a boot); ours **1358** in two runs (WHITE MU SCROLL and LONG
SWORD; WHITE MU SCROLL and SHIELD), before 1225 and no items. Items' identified names, prices and scroll spells not
compared in DOSBox (read from the code only).

### Built (main chat 276, 2026-12-21)

Kernen and the Southern Outpost along the Player's route, DOSBox (klab) beside ours (krwin.sh), lab `krynn/klab/tr276`
(chat 275's `runk.sh`, `put.py`, `cmp.py`; slots C, D, F, J put back):
- **LOOK's clock:** fixed (game.json `look_line_before_time`, main.gd): LOOK draws the place line with the time before
  its own ten minutes and the line stays until the next redraw. The Player's p418 D at the vault (7,1 N): 20:34, LOOK
  20:34, LOOK 20:44, a turn 20:54 (`ld_o1-3`); F at 4,6 S: YOU FIND A PASSAGE. DO YOU TAKE IT? at 20:42, NO 20:42, LOOK
  20:52, a turn 21:02 (`s5n_o1-6`). Ours (Pool's P67) showed the new time at once. Equal after (`ld`, `s5n`).
- **GIVE_EXP and the knight:** fixed (ecl_vm.gd `_award_experience`): the share divides by all eight class levels, the
  knight's the engine's eighth; a pure knight counted none and got nothing. The outpost's ragged man (ECL2.68 8ADE
  GIVE_EXP 1, 1000; p392's C poked to 8,5 N, `pragged/`), LISTEN: SIR LOIN 101905 -> 102905 in the original; all six
  members equal after (`rv_o2-8`). The split among several classes not seen (the party is single-classed).
- **VIEW's `*`:** fixed (game.json `sheet.changed_mark`, character_sheet.gd: Combat's file, Champions only): a green `*`
  at column 12 where an ability differs from the record's base, or STR's exceptional from its max; AXEL GREASE's STR 21
  over 18 (`rv_o3`, the second sample after main 274's); SIR LOIN 18(00), none. Talonius' Silver Blades' and Pools'
  PrintStat (read only) have the rule.
- **Equal:** S5's lines (LOOK at 4,6, YES: Myrtani's five pages, the fight's start: `s5_o1-5`); the outpost's large
  force with the alarm bit set ([4CA4] bit 0, `pforce/`): RUN AWAY, YOU RUN FOR YOUR LIFE ... YOU LOSE THEM IN AN
  ALLEY. at 10,15 W (`fo_o1-6`); the ragged man's LISTEN (journals 87, 13) and TURN HIM IN (`rl`, `rt`). A street
  square (15,7) gave THE OUTPOST IS QUIET. in the original and A GROUP OF GUARDS in ours: ECL2.68 8385 and 8396 roll
  RANDOM 99 twice (dice, one sample each).
- **Not reached (main 276):** S6's lines and the end (VICTORY ...) follow S5 at once with no save between: each needs S5
  won in both. S5's fight screen as Combat's (the first figure, the view's column). **Reached in main 319:** below.
- **S6 and the end compared** (main chat 319, the Lead's 01:08 note; lab `data/c319/krynn/klab/tr319`): the state made
  by pokes in a lab copy of the Player's save (`pS6/`: S5 done, the party at 4,1 W under the roof; `put.py` lays it on
  slot G of klab's copy). The original: MOVE, Up onto 3,1: THE ROOF HAS BEEN OPENED TO THE SKY ... (`s6_o2`), A BATTLE
  BEGINS (3 RED DRAGON); the dragons' HP poked 0 in DOSBox's memory, AUTO, THE PARTY HAS WON with 6195 XP each
  (`s6g_0`), the treasure menu, EXIT: THERE IS STILL TREASURE LEFT ... YES NO, NO; the nine pages after (VICTORY. YOU
  HAVE SAVED THE GOOD ARMIES. to the flight back to the outpost and the overland, `s6h_0-8`); camp, SAVE (the word
  asked) to G (`afterS6/`). Ours (`ours319.sh pS6 s6`, foehp=1, AUTO for each member; `o_s6/k01-k18`): **the won page,
  the treasure menu and pages 2-9 after equal to the pixel**; the roof page and VICTORY's differ only by our automap box
  (SEARCH a row up, QoL) and VICTORY's time (20:54 there, 20:53 in ours: the fights' lengths differ, the dragons'
  HP poked at different rounds); the fight's first screen is Combat's (placement, the first actor; all six AFRAID in
  ours' log, MOONSHINE shown in the original's frame). **The saves:** every member's XP equal (SIR LOIN +36,195 =
  6,195 + GIVE_EXP 30,000 with no prime bonus, the others +36,814 with 10%; MYSELLIA and STRANGBOURN none), HP, knight
  levels and the items left (DESTROY_ITEM: STF sizes equal for all eight); SAVGAMG.DAT's cells equal but two:
  [4BC7] (the clock, see the time above) and **the save count 0x4C3C: the original asked the copy-protection word and
  wrote 0** (9 before), ours 10. **Fixed:** game.json save `count_wraps_at` 10 (main.gd; Silver Blades' reconstruction's
  camp save, read only, does the same at 30); ours' save from `pS6` now writes 0 (`o_sv`). The bytes past the party's
  names (0x1408-) are stale memory in the original's (main 270's finding).
- **Duerghast's Dragonlance (O7) and Skyla (O10) compared** (main chat 320; lab `data/c320/krynn/klab/tr320`): lab copies
  of main 275's `pd8` (ECL3.82, GEO3 82) poked one step before each event (`pO7` 11,12 S, `pO10` 7,1 W; x, y, facing at
  SAVGAMH.DAT 0x1401-0x1403), the fights won by poking the foes' HP to 0 in DOSBox (`foehp.py 0`; DONE AUTO per member;
  CONTINUE BATTLE: NO) and in ours (`foehp=0`). **O7:** the door at 11,12 S is type 3: the original offers LOCKED. BASH
  EXIT (`o7_o1`, row 24; no member has Knock memorized, MOONSHINE a mage), **ours offered BASH KNOCK EXIT: fixed** (Pool's
  rule, KNOCK to any party with a magic-user at type 3, now Pool's alone: game.json `door_knock_any_mage`; Talonius' Curse
  and Silver Blades explore.pas, read only, offer it only with Knock memorized; after: `o_o7/k01` equal but our automap
  box). DRACONIANS ARE GUARDING THE DRAGONLANCE ..., THE PARTY HAS WON. EACH CHARACTER RECEIVES 902 (0 px), the treasure's
  items FOOTMAN'S DRAGONLANCE, CLOAK, RING (0 px), THERE IS STILL TREASURE LEFT, CONGRATULATIONS THE PARTY GAINS
  EXPERIENCE!: **equal** but the HP (the fights' dice). **O10:** A FAMILIAR FACE ..., SKYLA GRINS ..., 'OH, YOU DIDN'T KNOW
  THAT? ...': **equal** (our box only); the won page's share 1861 there, 1241 in ours (the members still standing: two
  down in the original's fight; 1861 x 4 = 1241 x 6, dice); YOU FIND SKYLA'S ORDERS ... JOURNAL ENTRY 61 equal but HP.
  **Differs (to Combat): the treasure's items after Skyla's fight** (`o10_o22` against `o_o10/k22`): the original lists
  PLATE MAIL, SHIELD, FLAIL, FLAIL, SHIELD, PLATE MAIL, DAGGER, 4 DARTS, 4 DARTS, DAGGER, PLATE MAIL, SHIELD, LONG SWORD, ...
  over more than a page (TAKE NEXT EXIT); ours 13 (PLATE MAIL x6, LONG SWORD x5, a SHIELD; no flail, dagger or darts:
  the priests' and enchanters' gear missing), TAKE EXIT. (Built by Combat 248: `monster_items_all`.)
- **Duerghast's arena (O16) and the dragons' swoop (O18) compared** (main chat 321; lab `data/c321/krynn/klab/tr321`, `runk.sh`
  original-only with `ONLYO=1`, ours `ours321.sh`): from `pAR` (3,10 N) the first step met a wandering fight again once
  (`ar4`, at 3,7) and not once (`ar3`: 3,9, then 3,8's YOU SEE DEAD BODIES BEING TAKEN INTO AN ARENA TO THE NORTH.: **equal**,
  `o_ar3`); a lab copy at 2,6 N (`pA26`, SAVGAMH.DAT 0x1401-0x1403): 2,5's YOU HEAR HORRIFYING GROANS COMING FROM THE DOORS TO
  THE NORTH., 2,4, 2,3's YOU SEE PILES OF BODIES ... SOME OF THE CORPSES COME ALIVE! (`b27` k01-k06): **equal** (our automap box
  only); the corpses' fight Combat's (ECL3.82's search table: events 22-25 the arena, 0x93E3-0x98AC; the walkway and the
  death knight's cry, 0x9901-0x9B99, on no square of this map). **O18** from the Player's `J_o18_door_2_7_buffed` (slot J:
  SAVGAMJ.DAT names its members CHRDATJ1-6, so a copy on another slot loads that slot's stale J files; run on J): 2,8's GIANT
  SHAPES SWOOP DOWN ON YOU! ... ONE, A BLUE, PEELS OFF FROM THE PACK AND ATTACKS! **equal** (`r18` against `o_q18`); the
  fight Combat's. (Ours' first frame there showed THE QUICK SAVE DOESN'T FIT THIS GAME. on row 24: the lab's `load=J` key
  against the lab cfg, not the game.)
- **Door saves of the route compared** (main chat 322; lab `data/c322/krynn/klab/tr322`, `door322.sh <save> <tag>`: the
  Player's `.lab/stuck/champions-route` saves on their own slot letters, the original one step up then Enters, ours the
  same, frame for frame): **I11** (`J_so_i11_door`: the commandant's YOU SEE ... LISTEN, YOU HEAR ..., THE COMMANDANT IS
  REALLY A DRACONIAN!), **C2** (FIGHTERS SURGE FROM AROUND THE CORNER.), **E18** (the circular stairs, the tower top with
  Myrtani, the black shapes), **A13** (YOU SEE A CHAINED FIGURE TO THE SOUTH.), **Jadefang** (LOCKED. BASH EXIT, the green
  dragon, journal 22, THEY ATTACK!), **the Prison Lord** (the barracks' page), **Q's stairway** (DO YOU WISH TO GO DOWN?)
  and **Q9** (the uniformed humans, DO YOU ATTACK?): **equal** up to each fight (our automap box, the place line's SEARCH
  wrap of known-differences line 101 and one PICTURE's animation phase only); the first fight screens differ by initiative
  only (Combat's). Below Q's stairs ours met ECL3.96's wandering castle guards ([4C0B] ten steps, then RANDOM 99) and the
  original didn't; at R's arrival (11,13 W) ours met a wandering DRACONIANS APPROACH, FOOLED BY YOUR DISGUISE.: rolls, one run
  each, not a rule. B10, I22, Throtl's door and P's courtyard didn't step into an event (a wall, or the overland).
- **B, N, P, R: the first events** (main chat 323; lab `data/c323/krynn/klab/tr323`, `walk323.sh <save dir> <slot> <tag>
  "<keys>" [n Enters]`: the original m, the keys, the Enters, a frame after each, ours the same, `<tag>.cmp`; `NOM=1` no m,
  `SKIPO=1` ours only; Champions' facing byte 0x1403 is 0/2/4/6 for N/E/S/W; the event grids by `data/g323/evgrid.py`):
  - **B (ECL1.33, Throtl Temple; the Player's `C_kr357_temple_b11_won_C`, 8,6 E, Right, Up):** B2's cleric at 8,7: YOU HEAR
    ANGRY MUTTERINGS ..., A CLERIC APPROACHES. COMBAT WAIT FLEE ADVANCE, ADVANCE: HE MOTIONS AND OTHER PEOPLE JOIN HIM.,
    PARLAY: THE CLERIC DEMANDS TO KNOW WHO YOU ARE. **Three fixes** (each seen twice, `b2s`, `b2l`, `b2m`): **PARLAY takes
    Enter as its lit word** (MEEK lit: THE CLERIC LETS YOU GO.; Left Left, SLY: THE CLERIC NODS ..., the letter signed by
    Myrtani; ours ignored Enter; game.json `menus.parlay_enter_takes_lit`, main.gd; Curse and Silver keep Enter off there,
    Talonius' eclvm.pas EclParlay `enterOk` False, read only); **the moods menu at column 1** (x 9 of 320; `parlay_col`);
    **PRINT_CLEAR "" then PRINT_RETURN keeps the blank row** (WHAT DO YOU DO? on row 18 over SPEAK TO CLERIC AGAIN LEAVE;
    `text_keeps_leading_return`, as Silver's). Every frame equal after, to LEAVE; COMBAT's fight Combat's.
  - **N (ECL3.81's events 17-28; the conclave and the presence were main 275's, under M):** a lab copy of
    `G_p399_huerzyd_in_G` at 10,12 E ([4C0A] 255, no patrol): Up onto 11,12 (event 22) shows 11,12 E, the next Up 1,14 (the
    link to 0,14, ECL3.81 0x81F5's tables 0x98E1-0x98ED), as the original; the cave's views equal (place line wrap only).
  - **P (ECL3.96; the Player's `I_o18_won_dragonback`, saved resting on the gold dragon, [4C0A] 1):** the load's six pages
    ('I THINK WE'RE GETTING CLOSE ...' to THE MAIN TOWER IS JUST NORTH OF US.) and the courtyard equal; from
    `H_p_courtyard_landed` Up Up (6,13's north door): P13's YOU BURST INTO THE MAIN TOWER ... equal, the fight Combat's.
  - **R (ECL3.97; a copy of `C_r_arrive_12_13` with [4CE5] 7, the patrols spent):** Up, Left, Up to 11,14: YOU SPOT A GROUP
    OF HUMANS ... JOURNAL ENTRY 53., WITH YOUR DISGUISE ... RETREAT TALK ATTACK, TALK: THEY SLIP YOU A MAP ... 81. equal
    (the mini-map's place-line wrap only, known-differences line 101).
- **The partly rows' named gaps** (main chat 323, the same tools; `ORIGONLY=1` the original's half alone):
  - **G (ECL2.67, the tomb; lab copies of `D_p382_tomb_hf`, no patrols there):** 11,13 E, Up: 12,13's A VOICE ECHOES ...
    'WHAT DOES THE MEASURE SAY ON DUELS?', WHO WILL ANSWER? (Enter, SIR LOIN), YOU MAY PASS. (`gd`); 8,13 E, Up: 9,13's
    'HOW SHOULD A KNIGHT ACT DURING A COUNCIL?', YOU SHOW GREAT KNOWLEDGE ..., SIR LOIN GAINS EXPERIENCE, his sheet 53102
    (`gc`): **equal**.
  - **H (ECL3.99; a copy of `A_ogre_entry` at 5,8 E, [4CD7] 8):** Gravnak's offer at 6,8, YES (Enter takes the lit YES), HE
    GOES ON TO EXPLAIN HIS PLANS ... JOURNAL ENTRY 32, out to the overland (YOU ARE NEAR AN OGRE BASE. DO YOU ENTER?) and
    back in: **equal** (the picture's animation phase only; the 5,000 XP printed no page in either, not read off a sheet).
  - **K (ECL2.66; copies of `J_k_lord_door`, [4C04] 5):** 9,11 S with [4C98] 6, Up: 'GOOD WORK, ALL THE SLAVES ARE FREE. ...'
    and SIR LOIN's sheet after (86805, the 5,000) (`ks`); 3,13 S, Up: THIS CAVERN IS THE LAIR OF THE PRISON'S GREEN DRAGONS
    (`kd`, the picture's phase; the fight Combat's): **equal**.
  - **L (ECL3.80; copies of `E_p397_sanction_in_E` with [4CB3] 255, [4C09] 255):** 5,1 S, Up: THE WAREHOUSE IS CRAWLING WITH
    MINOTAURS. ..., then WHAT DO YOU DO? **on row 18** after PRINT_CLEAR "" (a third look at this chat's leading-return
    fix, another block), LEAVE: ANOTHER AGONIZED SCREAM ... (`lw`); 9,5 S, Up: THE WOMAN GASPS HER THANKS ..., 'MEET ME AT
    THE END OF THE SOUTH PIER.', the party's 4,000 and the sheet after (128605) (`lt`): **equal** (the picture's phase and
    the place-line wrap only).
- **The partly rows' remaining gaps** (main chat 324; lab `data/c324/krynn/klab/tr324`, 323's tools as 324; lab copies by
  `data/g324/krsv.py <src> <dst> x y facing [AAAA=V]`, which also writes the wall ahead and the square byte, 0x1404-0x1405,
  from the GEO block; `data/g324/nbr.py <dax> <blk> x y` every open neighbour with its event). Each event entered by one
  step from an empty square; every frame equal up to its fight (the fights' first screens Combat's: placement, first actor)
  but where said:
  - **B (ECL1.33; copies of `C_kr357_temple_b11_won_C`, [4C09] 255 against the 10% wandering roll):** the altar B5 (12,6 S
    to 12,7: YOU LOOK DOWN UPON CLERICS, MAGES AND DRACONIANS ..., THE EGGS SUDDENLY EXPLODE ..., A CLERIC SPOTS YOU ...,
    `bA`); the stench (FLEE: YOU AVOID THE UNCLEAN MONSTERS., ... CARAMON'S PARTY., `b1`), the manuscript cleric (LET HIM GO,
    journal 10, `b3`), the opulent temple behind its LOCKED door (BASH, the two pages, YOU'RE JUMPED BY BAAZ., `b4`), the
    surprised clerics (PARLAY, `b5`), the egg carriers and the zombies' cleric (with [4C61] 255, `b6`, `b7`), the stairs
    (`b8`). **After the altar's fight** (the original only, the foes poked HP 0 and status 6 with `tr324/foest.py`, AUTO,
    CONTINUE BATTLE NO): THE PARTY HAS WON., 589 each, the treasure, then A FEW BAAZ RUN INTO THE TEMPLE ... THE OPPRESSIVE
    ATMOSPHERE LIFTS. ... (`bwr_0`). **Ours (main chat 326, Combat 250's lab key `foesdead`; klab `tr326` `o_bwin3`):**
    THE PARTY HAS WON., 589 each, the treasure's VIEW TAKE POOL SHARE EXIT, EXIT's THERE IS STILL TREASURE LEFT ... NO, the
    baaz's page and EXIT **equal** but the fight's own HP, AC and clock (09:51 against 09:54: the original's fight ran longer).
  - **H (ECL3.99; copies of main 323's `hG`, [4CD7] 8):** the dining room (`hT`), the kitchens' TALK (`hK`), the meat room
    (`hM`), the barracks' GREET with [4CD6] 1 (the sergeant, `hB`), the ogre under the bed (ATTACK: YOU SKEWER ..., `hD`), the
    bodies (`hY`), the table ogres' WALK PAST to 'SPIES!' and its fight (`hS`). **The six ogres' room** (main chat 326,
    `g326/kr_h6`: `hS` at 12,12 N, Up to 12,11; klab `tr326` `h6_*`: the foes poked with `foest.py 0`, DONE's AUTO per member,
    CONTINUE BATTLE NO; ours `o_h6b` with `playout,foesdead`): SIX OGRES ARE GUARDING THIS ROOM ..., THE PARTY HAS WON.,
    180 each, VIEW POOL EXIT, then A SEARCH OF THE ROOM TURNS UP AN AGREEMENT BETWEEN AN OGRE NAMED MOROG ... and EXIT
    **equal** but the fight's own (BAND AIDA hit for 9 in the original; in ours her AC 0 after AUTO took up her staff sling,
    -1 in the original; the clock 06:06 against 06:07). **The meeting room and the draconians** (main chat 328, klab `tr328`;
    lab copies `g328/kr_mt` (`kr_h6` at 8,9 N with [4CDE] 1, the six ogres' agreement) and `kr_dr` (7,4 W); the original by
    `foest.py 0` and AUTO (`kwin.sh`), ours by `foesdead` with DONE / AUTO, again after AURAK GOES MAD!): YOU HAVE ENTERED A
    LARGE MEETING ROOM ..., GREET (I AM GRAVNAK ...), TELL ABOUT ASSASSINS (WHEN YOU REVEAL THE EVIDENCE ...), the melee won
    (300 each), VIEW POOL EXIT, THE ASSASSINS HAVE ARRIVED ..., their fight won, THERE IS STILL TREASURE LEFT ... NO, GRAVNAK
    CLEANS THE BLOOD ... YES, GRAVNAK IS STANDING HERE ... YES, journal 32 and the Ogre Base's map **equal** (`mt1` / `o_omt1`);
    the draconians' room at 6,4 (DRACONIANS ARE WAITING HERE ..., the fight, the treasure; `dr1` / `o_odr3`) **equal** after a
    **fix**: the coin list puts GEMS before STEEL in the original (three looks: `mt1_r_t`, `mt2_coins`, `dr1_p2`); ours listed
    STEEL first (content/champions/game.json `coin_list_high_first`, read by the treasure screen as for Silver Blades). The
    share and the steel are dice: the original gave 603 with 40 steel and 781 with 60 steel for the same fight (ours 651 with
    60); the draconians 1282 with 60 (ours 1337 with 70).
    **The meeting room's ATTACK** (main chat 331, klab `tr331`, `g331/kr_mt` on slot A; the original by `kwin.sh`, ours by
    `playout,foesdead` and DONE / AUTO each member): YOU FALL UPON THEM BEFORE THEY ARE READY., the 27 OGREs' fight won (810
    each), VIEW POOL EXIT, YOU HAVE SLAUGHTERED THE OGRE LEADERSHIP ... PICK UP MONEY ATTACK FLEE; FLEE back to 8,9 N (`ma` /
    `o_ma`); PICK UP MONEY: THE ASSASSINS ATTACK AS YOU SCRAMBLE FOR THE MONEY., the draconians' fight won, VIEW TAKE POOL
    SHARE EXIT, THERE IS STILL TREASURE LEFT ... NO, ALARMS BEGIN TO SOUND THROUGHOUT THE MANOR. (`mp` / `o_mp`) **equal** but
    the fights' own: BAND AIDA's AC 0 after AUTO took up her sling (-1 in the original), the clock (06:06 against 06:07; 06:11
    against 06:18 after the second, where the original's foes cast first and three members fell, so its share went over
    three: 2565 against 1384, the steel's worth dice too). TELL ABOUT ASSASSINS without the agreement (`g331/kr_mt0`, [4CDE]
    0; `mm` / `o_mm`): WHEN YOU FINISH, MOROG YELLS ..., his ogres' fight (300 each), AS YOU FINISH OFF THE OGRES ... DIVIDE
    INTO TWO SIDES., that fight (180 each), THE ASSASSINS HAVE ARRIVED ... (main 328's path on) **equal** but the fights' own
    (HP, AC, the clock). 'SPIES!' and its second wave (`g324/kr_hS` at 4,8 W: the table ogres' WALK PAST, 'SPIES!' SHOUTS AN
    OGRE., the fight (180 each), VIEW POOL EXIT, THE OGRES FROM THE PREVIOUS ROOM RESPOND TO THE NOISE., that fight (180
    each), back on the walking screen at 3,6 W; `sp` / `o_sp`) **equal** but the fights' own (HP, the clock 06:07 against
    06:11) and the ogre's picture frame. The Ogre Base's one draconians' room (6,4) was main 328's.
    **The random patrol** (main chat 333; ECL3.99 0x81F2: a square with no event and its byte under 128, the outer ring;
    [4CD7] up to 7; a roll of 99 at most 15 (45 under the alarm [4CD5]) and, unless SEARCH is on ([7ECA]), at most 5; the
    count is that roll + 6. Lab copy `g333/kr_pat` (`kr_mt` at 14,10 N, [4CD7] 0, [4CD6] 1); the original by
    `g333/kpat/hunt.sh` (MOVE, up and down column 14 until the page: steps 23, 3, 2), ours by `kpat/ourspat.sh` from
    `data/r306/p` with GBR_ROLLS 99, 99, 0 (14,7 N in both)): A PATROL APPROACHES. WHAT DO YOU DO? ATTACK GREET FLEE;
    GREET with the sign: THEY LOOK YOU OVER SUSPICIOUSLY, BUT LET YOU PASS ON. and the PRESS, back on 14,7; FLEE: back on
    14,8 N (the square before, [4BF0] / [4BF1]) with no page; ATTACK: the ogres' fight opens **equal** (7 frames) but the
    clock, the ogre picture's frame (two of the original's own runs differ there too) and the fight's own (the first
    actor; the count is dice).
  - **R (ECL3.97; copies of main 323's `rR`):** the crown in the garbage (YES: TAS PICKS UP THE CROWN., `rC`), the old dragon
    (GREET, journal 57, `rD`), the ogres' greeting (`rO`), the draconian barracks (TALK, the ale, YES: the lantern, `rX`), the
    humans' plot (ENCOURAGE THE PLOT, `rH2`), the gate's menu (MOVE AWAY, `rG3`; with [4CE2] 1 GIVE THEM THE CROWN: THE GUARDS
    SNICKER ..., `rG4`), Gravnak again (`rN`), the trainer (NO, `rT`; YES to the hall's menu equal, then CREATE NEW
    CHARACTER: **ours' PICK RACE empty**, `rT2`, known-differences: creation unbuilt). **The gate taken** (main chat 326,
    `g326/kr_g6`: `rG` with [4CEB] 6, A VERY DIFFICULT FIGHT NOW., ATTACK, one fight; klab `tr326` `g6_*` poked as H's; ours
    `o_g6b`): THE PARTY HAS WON., 712 each, VIEW TAKE POOL SHARE EXIT, THERE IS STILL TREASURE LEFT ... NO, THE GATE TO
    MYRTANI'S BASE IS SECURED. at 7,8 W 03:33 and EXIT **equal** but the fight's own HP. **The waves** (main chat 327,
    `g327/kr_rw` = `kr_g6` with [4CEB] 0; klab `tr327` `rw_*`, ours `o_rw`): THERE ARE TOO MANY ENEMY TO DEFEAT. ..., ATTACK
    (a sivak, six red dragons, twelve bozaks), THE PARTY HAS WON. 3929 each, the treasure's EXIT, THERE IS STILL A HUGE FORCE
    HERE. DO YOU FLEE? NO, ANOTHER WAVE OF ENEMY ATTACK. (12 sivaks, 12 bozaks, 6 red dragons), 5326 each, FLEE? NO, THE LAST
    STRAGGLERS TRY DESPERATELY TO STOP YOU. (12 sivaks, 8 bozaks), 1906 each, THE GATE TO MYRTANI'S BASE IS SECURED. and EXIT
    **equal** but the fights' own HP and clock. **The hostages** (`g327/kr_rh`: 7,6 S with [4CE4] 0, [4CD1] 0, Up to 7,7,
    event 1): YOUR HOSTAGES ESCAPE., four red dragons, 2152 each, the treasure's EXIT, THE HEART OF KERNEN IS IN DISARRAY AS
    RUBBLE FALLS FROM THE SKY. **equal**. Lab note: here `foest.py 0` loses (a RED DRAGON poked to HP 0 and status 6 still
    breathes: HITPOINTS 0, BREATHES FIRE, `rw_a2`); `tr327/kwin2.sh` keeps the foes at HP 1 and the party at 250 until CONTINUE
    BATTLE; its statuses vary (a first run gave wave 2 4788, a dragon short; the second 5326, ours').
  - **P (ECL3.96; copies of `H_p_courtyard_landed`):** the gate towers (`p2`), the swarm (`p4`), the bursting door (`p7`), the
    tower's top (TAS, MONSTERS LEAP DOWN FROM THE LADDER., `p13`), the uniformed humans (`p23`), the citadels over Kernen and
    the dragons' ride (`p24`), the dispirited guards (`p25`). **The treasure cache (`p26`): 1358 each in the original, 1225 in
    ours**: the TREASURE's item list 130 makes two random items in the original (RED MU SCROLL, PLATE MAIL; TAKE: MONEY ITEMS)
    and none in ours (no Champions rules in TreasureMaker; known-differences). **The windcaptain's chamber after the tower's
    fight (P20; main chat 327, `g327/kr_p20` = `p13`'s copy; klab `tr327` `p20_*`: the foes poked with `foest.py 0`, DONE's
    AUTO per member, CONTINUE BATTLE NO; ours `o_p20b` with `foesdead`):** THE PARTY HAS WON., 514 each, VIEW TAKE POOL
    EXIT, THERE IS STILL TREASURE LEFT ... NO, TAS LEADS YOU UP THE LADDER ... HE HANDS IT TO MOONSHINE ..., THE PARCHMENT
    CONTAINS A SINGLE SPELL ... DO YOU? and YES's camp **equal** but the fight's own HP and AC (and ours' mini-map) after a
    **fix**: ECL3.96 0x9B62 hands the parchment to the first member with a magic-user level (window 0xC9) and status 1:
    MOONSHINE in the original; ours gave AXEL GREASE (a human fighter) one, from Silver Blades' earlier-class term reading
    record byte 4 (a letter of his name) where Champions has no old levels (scripts/game/silver_rules.gd old_level: 0 with
    no old_levels_at). The same window term reads R's humans' plot (ECL3.97 0x930E: [7CCC] fighter, [7CD0] ranger).
  - **G (ECL2.67; copies of main 323's `gD`):** the crypt door (`g7`), the test's voice (`g28`), the grating (`g29`), the
    skeletons' roof (`g30`, the damage dice only), the treasure rooms' voice (`g23`), the gems (WHO WILL TAKE SOME?, the
    jewelled serpent, `g24`), the weapons (YES, the spectral minions, 'YOU ARE BEREFT OF HONOR!', `g26`), the steel (the
    spiked pit, the dice only, `g27`). Not seen: the creatures' question (33), the minions' rooms 19-22, the draconians at the
    crypt door. Main 328 (klab tr328 `mn1` against ours `o_omn1`, a lab copy at 9,5 N with 4C9E=0): the minions' rooms
    16-18 (A SPECTRAL SHAPE's TEST OF HONOR, ANOTHER MINION's MONEY ITEMS LIFE ALL THREE NOTHING, 'THE GIFT IS
    SUFFICIENT.' YOUR MONEY DISAPPEARS., SOMETHING POKES ITS HEAD INTO THE ROOM) equal: the text rows equal in all six
    frames; the view differs only in the spectral picture's animation frame and ours' mini-map. Main 329 (klab tr329 against ours
    `o_*`, lab copies of `g328/kr_m16` by `krsv.py`, GEO 2:67; the squares' events from GEO2 67's plane 2, ECL2.67's
    ON_GOTO 0x817A indexed by the event number): **the creatures' question** (33 at 3,15, from 4,15 W; `c33b`/`oc33`):
    'CREATURES WITH NO INTELLIGENCE ARE NOT EVIL ...' ATTACK FLEE, FLEE back to 4,15 W **equal** but the creature's
    animation frame and ours' mini-map; **the swords** (20 at 14,3, from 13,3 E; `r20c`/`or20`, `r20d`/`or20d`): BEFORE YOU
    IS A SPECTRAL MINION FLANKED BY TWO SWORDS ..., LEFT RIGHT BOTH NEITHER, RIGHT: THE PARTY HAS FOUND TREASURE! ... 0
    EXPERIENCE POINTS., VIEW TAKE POOL EXIT, THERE IS STILL TREASURE LEFT ... NO, or TAKE the LONG SWORD +5 and EXIT
    **equal** (eight frames, only the mini-map's box apart); **21** at 11,3 (from 10,3 E; `r21a`/`or21`): SOMETHING SEEMS
    TO BE WATCHING YOU BUT YOU CAN'T SPOT IT. **equal**. Not seen yet: 19 (13,1, the voice: needs the sword, item 63) and
    22 (9,2, the sword test, needs it too): a save with the sword (the original's SAVE asks the code word every tenth).
    Main 330 (klab tr330 against ours `o_*`, both from `g330/kr_r20` (13,3 E), the sword taken and the walk on in the same
    run: klab `enter,w2,up,w4|enter,w3|r,w3|enter,w3|t,w2|t,w3|e,w3`, ours `Enter,Up,Enter,R,Enter,T,T,E`): **19** at 13,1
    (Left Up Left Up Right Up from 14,3 E; `v19a`, `v19b`): A VOICE WHISPERS, 'YOU MUST TURN BACK. THE SWORD CAN ONLY BE USED
    TO COMPLETE THE TEST OF HONOR.' DO YOU TURN BACK? YES NO; YES back to 13,2 N; NO: 'YOU ARE BEREFT OF HONOR!' and the
    fight with ten SPECTRAL MINIONs (0x8539) **equal** (14 and 16 frames) but ours' mini-map, the minion picture's
    animation frame and the fight's first mover (dice); **22** at 9,2 (Left Left Up Up Up (21's SOMETHING SEEMS TO BE
    WATCHING YOU ... on the way) Right Up Left Up Up; `v22a`, `v22b`): THE SPECTRAL FORM WAVES HIS HAND ... A MAN IS
    CORNERED BY A PACK OF DOGS ..., 'THIS MAN WILL DIE WITHOUT A WEAPON ... WILL YOU GIVE HIM THE SWORD WE GAVE YOU?' YES:
    THE SWORD APPEARS NEXT TO THE MAN ... 'YOU HAVE PASSED THE TEST OF HONOR.' THE SHAPE FADES AWAY., back to the walk;
    five members' VIEW after it (the 3000 experience GOSUB 0x9BE1 gives the members passing its two record tests)
    **equal**. Its NO runs 0x8539, the same fight as 19's NO. The minions' rooms 16-22 are all seen now.
    **The draconians at the crypt door** (event 7 at 12,15, ECL2.67 0x8798: the second visit, [4C9C] bit 64 set; a lab
    copy `g330/kr_cd2` at 12,14 S with [4C9C] 65; `cd2`, klab won by `kwin.sh`, ours `playout,foesdead`, six GUARDs, NO):
    A PARTY OF DRACONIANS BARS YOUR WAY ... 'THANKS TO YOU WE WILL TAKE THE TREASURE.' THEY ATTACK. (four KAPAKs, two
    BOZAKs), THE PARTY HAS WON. EACH CHARACTER RECEIVES 207 EXPERIENCE POINTS., VIEW TAKE POOL SHARE EXIT and TAKE's STEEL 80
    (no items) **equal** but the place line's known wrap (line 101) and the party's HP and one AC after the fight (dice).
    (Event 8 at 13,15 is Sir Dargaard's spirit, main 273's; the ON_GOTO counts events from 0.)

### Built (main chat 275, 2026-12-21)

Neraka's base and prison, the Southern Outpost and Sanction along the Player's route, DOSBox (klab) beside ours (krwin.sh)
from the Player's own saves, poked one step before each event (lab `krynn/klab/tr275`: `put.py <save> <slot>` lays a save
over klab's and eng's slot and backs the slot up once to `prev<slot>`, `engprev<slot>`; `put.py back <slot>`; `runk.sh
<save> <name> "<klab keys|...>" "<ours keys>"` with `SL=<the save's own letter>`: a save names its members' files inside, so
it must keep its letter; `cmp.py` the frames):
- **The LOCKED menu (Neraka's prison, the cell 12,2's door from 12,1 S):** fixed (game.json `menus.door_menu_lit`,
  main.gd): Enter takes the lit word (BASH lit: through, twice; and at the Southern Outpost's evil door 3,7), Right then
  Enter stays (EXIT), Left / Right and 4 / 6 move the light, comma and period do nothing. Ours had Pool's (chat 121: Enter
  EXIT; comma and period the light). Every frame equal after.
- **A whole-party DAMAGE rolls once for everyone** (the prison's jewelry, 5,9, YES: SLABS FALL FROM THE CEILING, ECL2.66
  90B4 DAMAGE 208, 4, 6): 16 each, then 23 each (all six) in two runs (and Huerzyd's M9 trap, ECL3.81 8979 DAMAGE 192, 2, 8, in Player 400's play: LUNA 23 to 7, MOONSHINE 37 to 21, 16 each); ours rolled each member (9, 15, 13): Silver Blades'
  `damage_rolls_per_member`, carried over unseen, now off for Champions (content/champions/ecl.json). The single and
  volley forms not seen.
- **Equal:** J7 (8,14: Sir Karl dies, journal 49, Maya flies off; the stairs: A STAIRWAY LEADS DOWN ...; K's dead guards),
  the base's bedroom (8,9), K's events 2, 3 (the note, journal 56), 5 (Tanis, journal 74), 6, 8, 11, 12, 13, 15 and 18's
  texts and menus (Enter took the first word: the fights), 25 (the eggs), the passage up (YES, NERAKA: YES, the decayed
  section); the Southern Outpost's tavern sign, bar (HAVE A DRINK RELAX LEAVE), evil door (BASH, the green dragon's
  journal 22), card players (LEAVE), stable; Sanction's tavern (tale 48, NO YES) and magic shop (NO YES); Duerghast's shadowperson, rich room, scrapes, tobacco, stairs, trumpets; Huerzyd's casks, cells, books (VIEW TAKE POOL EXIT), the conclave, the presence (journal 63; the death knight's picture in another animation phase), statues, inscription. The high cleric's chamber (11,8: 3 gems, 2 jewellery): EACH CHARACTER RECEIVES 991 in the original, 858 in ours: the gems' and jewellery's values are dice, one sample (open). The fight screens
  (TURN QUICK on the menu, placement, DONE on the move line): Combat's, board (main 272, 274). The place line's time or
  SEARCH moves up a row when x has two digits: our automap box (lab cfg, QoL), not the game.

### Built (main chat 274, 2026-12-20)

The Ogre Base along the Player's route, DOSBox (klab) beside ours (krwin.sh) from the Player's own saves laid over klab's and
eng's slots and put back (lab `krynn/klab/tr274`: `prevA`, `prevB`, `prevF`, `engprev*`; the saves `pB` (p385 B poked to
10,12 E), `pF` (p386 F poked to 7,6 E); `bfs.py <block> <from> <to> <GEO n> "<squares to avoid>"` reads any GEO file):
- **H9, the bedroom (11,12, SEARCH on): 8,000 steel.** Fixed: the treasure's experience counts a game's own coins
  against its fourth (spoils.gd money_worth with game.json `money` values: steel 50 / platinum 25 = 2): 2666 each of six,
  3200 each of five (a second run with LUNA TICK removed); ours had Pool's platinum (x5), 6666. Fixed (game.json):
  the treasure menu is Silver Blades' plain menu (`loot.plain_menu`: Up / Down the member, wrapping, Home the first,
  Left / Right the light, comma nothing); the coin list SELECT TYPE OF COIN SELECT EXIT (`coin_menu`); the coin page
  keeps the rope's caps on the pillars at row 16 (`loot.coin_page_caps`, treasure_screen.gd); SHARE's spare coin as
  Curse's (`share_spare_one`: the six's steel then equal, 2483 1348 1020 830 1347 1052). TAKE of all 8,000 for SIR LOIN:
  OVERLOADED in both (the coin's line lit in ours: known-differences). Equal to the pixel after, every frame.
- **The ceiling's colour:** fixed (game.json `start_exe.view.sky_colours_file`, main.gd): Champions' START.EXE isn't
  EXEPACKed, so ours used Pool's sky table; its own (0xC383 in the file: 0 15 4 11 13 2 9 14, twice) draws the Ogre
  Base's indoor 10 dark red as the original (10,12, 15,7, 8,13); ours had light red.
- **The old ogre (15,7, YES), the journal 24 line, the manor guards (8,13: ATTACK RETREAT GREET; GREET with the sign:
  'THE OTHERS ARE GATHERED IN THE NORTH ROOMS ...')** equal (ours met a random patrol at 14,11 on the way: GREET passed).
- **The second outpost (the Player's p387 A at the inn):** COMMANDANT: I AM SIR MATHIAS ... KIDNAPPED ...; MAYA RUSHES
  UP ... DO YOU GO WITH HER? YES NO (Enter took YES); YOU RUSH OUT ... NERAKA; MAYA LEADS YOU TO THE TOWN OF NERAKA;
  WINDING THROUGH THE RUINS ... (15,7 W, ECL2 block 64) equal but Maya's blink frame and our automap box.
- **Camp VIEW TRADE of coins (the Player's p387 I on the overland):** fixed (game.json `menus.trade_to_keeps_lit`,
  `menus.trade_says_overloaded`, `sheet_coin_pick_pad`; character_sheet.gd): TRADE TO? keeps the shared light (EXIT lit:
  Enter went back to the sheet; ours lit SELECT, Pool's); SIR LOIN's 2524 steel to LUNA TICK: OVERLOADED alone on row 24
  for about 0.2 s, the coins unlit (ours refused silently, Pool's); the coin pick's counts left-aligned from column 34
  (STEEL 2524, GEMS 2, BOO BEGONE's STEEL 830; ours right-aligned). Fixed (party_member.gd): the age is the record's word
  (BOO BEGONE 290 YEARS; ours showed the low byte, 34; Pool's creation already wrote a word). Each frame equal after but
  the sheet's race and class lines, then fixed too (game.json `sheet` race, class, class_prefix; character_sheet.gd):
  row 4's race and row 5's class from the record's own bytes and START.EXE's lists (0x5A race, 0x5B class), the
  cleric's god (0x5D: MISHAKAL CLERIC, MAJERE CLERIC) and the mage's robe (0x5E: WHITE MAGE) before the class; all six
  sheets' rows 3-5 equal after (ours had ELF, CLERIC, MAGIC-USER). The coin pick's column only in DROP / TRADE: VIEW's
  page keeps the counts right-aligned (AXEL GREASE's GEMS 1). Left: the STR `*` (known-differences) and the light on
  VIEW's menu after camp EXIT, Down, VIEW (the original ITEMS, ours TRADE: Combat's, board).
- **The meeting (8,6, the Player's F after H15):** YOU HAVE ENTERED A LARGE MEETING ROOM ... ATTACK LEAVE GREET; GREET:
  'I AM GRAVNAK ...' ATTACK FLEE TELL ABOUT ASSASSINS; TELL: WHEN YOU REVEAL THE EVIDENCE ... A MELEE ENSUES. equal but
  our automap box. The melee's screen: Combat's (ground, tables, placement; board Requests, main 272 → combat).

### Built (main chat 273, 2026-12-20)

One content change (game.json `loot`, below). Along the Player's route, DOSBox (klab) beside ours (krwin.sh) from the Player's own saves, laid over
klab's and eng's slots and put back (lab `krynn/klab/tr273`: `prev*`, `engprev*`, the saves `pS`, `pE`, `pH`):
- **Jelek's safehouse** (the Player's p379 G after F7, 10,14, its square poked to 14,1 W: `pS`): W to 13,1, N: LOCKED.
  BASH PICK EXIT; PICK: YOU ARE GREETED BY A LARGE MAN ... FOLLOW ME PLEASE.; DO YOU FOLLOW HIM? NO YES; YES: 'FOLLOW
  ME.' along 14,0, 15,0, 15,1 to 15,3 S, THIS LOOKS LIKE A SAFE PLACE TO REST. Equal to the pixel at each step but our
  automap box (frames `s0-s4`, `t1-t6`), the clock too (02:46 to 02:48). PICK opened at the first try in both.
- **F14** (the Player's p380 E, 2,2 W: `pE`): N to 2,1: THIS ROOM IS STACKED WITH BODIES ... FIGHT LEAVE equal but the
  ghoul picture's animation frame (`e1` vs `v1`); FIGHT: every figure on the Player's brief's squares in ours' field
  log (`f14_ours_win.log`). The fight's screen: Combat's open items again (ground and side panel colours swapped,
  QUICK, MYSELLIA blank; board Requests, main 272 → combat).
- **The Tomb's undead dragons** (the Player's p383 H, 3,15 W: `pH`): N W W N N to 1,12 (the clock 23:42 to 23:47 in
  both): A PACK OF UNDEAD DRAGONS FORMS IN FRONT OF YOU. DO YOU ATTACK OR FLEE? equal to the pixel (`h2` vs `i2`).
  ATTACK: the party fights on AUTO from the save in both. **Difference (Combat's):** the monsters' effect ids run with
  Pool's meanings (no `effects_own` for Champions): in ours SIR LOIN, BOO, LUNA and MOONSHINE never hit the dragons
  (0x60, Pool's wight: magic or silver weapons only); in the original SIR's long sword hits for 7 and 8, BOO 6,
  MOONSHINE's darts 1, LUNA 0 (`auto36/a*.png`, `text.txt`). CONTINUE BATTLE once every dragon is dying in both;
  the original's NO: THE PARTY HAS WON. EACH CHARACTER RECEIVES 1720 EXPERIENCE POINTS. (ours' end not reached:
  the fight runs long).
- **The Tomb's spirit** (the Player's p384 H, the crypt won, 12,15 S: `pH2`): E to 13,15: ANOTHER SPECTRAL MINION
  APPEARS ... THAT I MIGHT REST IN PEACE.' equal (the spirit's picture animates: ours equals one of the original's two
  frames); THE PARTY HAS FOUND TREASURE! EACH CHARACTER RECEIVES 200 EXPERIENCE POINTS. equal to the pixel. **Fixed
  (content):** the treasure menu's picture is the chest, **PIC 60** (as Silver Blades'), not Pool's 1 (in Champions a
  draconian; seen twice: `sp/o3`, after the dragons' fight `h_e2`; the PIC blocks: `pic_sheet.png`, from
  `picdump/picdump.gd`); **Enter at VIEW TAKE POOL EXIT takes the lit word** (VIEW: `o3` to `o4`, `h_e2` to `h_e3`);
  the item list as Curse's: no LOOT title, from row 1 (`q3`; Enter there took the lit SOLAMNIC PLATE, `q4`, ours the
  same already). game.json `loot` {picture 60, enter_takes_lit, title "", first_row 1, rows 22}; ours now equal to the
  pixel at each (`x2`, `x3`, `y3`, `y4`, `z3`, `z4`). TAKE: MONEY ITEMS EXIT not seen (no coins there).
  Main chat 350: Esc from the coin list (SELECT EXIT) now keeps the list's light, as seen in Curse
  (curse-changes, main 350) and Silver; Champions' own not seen.
  **Main chat 352 (seen; one difference, fixed):** the item list straight from the menu (this pile has no coins; klab
  `tr352`, the same save, `m,left,up`, Enter twice): T opens ITEMS: TAKE EXIT at once (SOLAMNIC PLATE, `ch352_o4`);
  **Esc lights VIEW** (`ch352_o5`, second look T Esc again `o9`), **ours lit TAKE**; EXIT lights TAKE (`o7`), as ours.
  Fixed (content): game.json loot `list_exit_keeps_light` (Curse's and Silver's one shared light); ours `tr352/o_t352b`
  o3-o9 pixel-equal to `ch352_o3`-`o9`.
  **Main chat 353 (seen; one difference, fixed): TAKE: MONEY ITEMS EXIT** (a pile with coins and items, no fight: the
  Citadel's treasure cache, ECL3.96 0x9B4E, from `data/g324/kr_p26` (the Player's `H_p_courtyard_landed` at 13,10 E);
  klab `tr353`, `m|up|enter|enter`, then the keys): T lights **ITEMS** (`ca353_o5`; Curse's take_keeps_light, by the
  shared light already ours); I, Esc lights MONEY (`o7`); I, EXIT lights ITEMS (`o9`); M, Esc from SELECT TYPE OF COIN
  SELECT EXIT lights MONEY (`o11`); **Esc from TAKE with MONEY lit lights VIEW** (`o12`, second look `cb353_o10`),
  with ITEMS lit TAKE (`cb353_o6`), with EXIT lit (Right) POOL (`cb353_o13`); TAKE's EXIT lights POOL (`o14`). **Ours
  lit POOL on every Esc from TAKE** (`o_ca353` o12). Fixed: game.json loot `take_esc_keeps_light` (as Curse's, seen the
  same run); ours `o_ca353b`, `o_cb353b` pixel-equal at every frame but the two random items' names (dice: WHITE MU
  SCROLL, SHORT SWORD in the original).
- [4CF8] (THE THIEF GASPS vs Mysellia's offer): no frame this run.

### Built (main chat 272, 2026-12-20)

- **Along the Player's route, Jelek** (the Player's p378/379 save E, ECL2 block 50 at 10,15 E; lab `krynn/klab/tr272`:
  `pE/` the save, `prevE/` and `engprevE/` the slots before, both put back; `w/s*.png` the original's walk, `eng/ours/w_*`
  ours'). The load equal but our automap box (the place line wraps beside it, as at Gargath). 10,15 north is a wall
  in both (F7's square is 10,14, reached by 13,15, 13,11, 10,11: 13 steps). The step script (0x8651) equal where it is
  not the dice: Skyla's countdown ([4C73] 3 in the save) brings SKYLA REAPPEARS at 12,15 in both; 12,11's YOU SEE A
  SHADOWY FIGURE ([4C76]); 10,13's WELL HERE WE ARE; 10,14's escort lines and A HORDE OF EVIL CHARACTERS ATTACK. A
  SMALL FIGURE JOINS THE BATTLE ON YOUR SIDE. Skyla's I'LL BE RIGHT BACK is the wanderers' roll (RANDOM 99 against 10
  with Skyla along, [4C0E] 0 in the save): it came at 11,15 and 10,12 in ours, at 13,12 once and 13,14 twice in the
  original's runs (two others got through), so the dice. A save at 10,13 in the original (slot F, `f13/`, after WELL HERE WE ARE) loaded in both
  for the ambush.
- **A loaded monster's side from its record** (game.json `monster_side_from_record`; main.gd `_record_teams`): the
  record's hostile byte (0x18A, the engine's 0x10E) is 0 for MYSELLIA (MON2CHA 54) and 1 for the fighters, rogues and
  curates loaded with her; the original's curates cast HOLD PERSON on her (frames `auto/a10`, `a13`), so she fights on
  the party's side. Ours had her attack SIR LOIN in round 1; now 0x80 (a script's ally, computer-run): MYSELLIA
  ATTACKS EVIL FIGHTER, IS HELD. The other records with 0: MON1 15 KILDIRF, 34 STRANGBOURN; MON2 23 MAYA, 60 SIR
  RINGWALD, 61 LYN SWIFTFOOT, 62 VARIANNA; MON3 20 OGRE. Talonius' Silver Blades and Curse (read only) leave a loaded
  monster's side to its record; Pool's records are all 1 but MON4 70 EFREETI; Curse's (0x197) 0 for RUSTLE, CYNTHIA, GRENDEL, ALIAS, DRAGONBAIT,
  AKABAR BEL AKAS: not turned on there (the Lead: Curse low). Silver Blades turned on too (docs/silver-blades-changes.md 25).
- **F13** (the Player's save G at 2,3 W, laid over klab's and eng's G and put back, `tr272/pG`, `prevG`, `engprevG`): N to 2,2, YOU HAVE FOUND A
  SILVER ROSE BUSH ... BLACK SHAPES SWIRL DOWN UPON YOU. equal to the pixel (frames `eng/side/jd_o1-3`); the fight's screen: MYSELLIA drawn
  blank in ours at the original's spot (27,14), a red object beside the dragons in ours: Combat's (Requests).
- **Open:** [4CF8] (cleared before the ambush, read after: THE THIEF GASPS OUT THE WORD 'RUMOR' when not 0, else
  Mysellia's offer to join): what sets it (her death?) not seen. The fight's screen (ground, view, menu): Combat's,
  in known-differences.

### Built (main chat 271, 2026-12-20)

- **The mage's spell pick after TRAIN** (`KrynnTraining.learnable`, game.json `krynn_training` `robe_spells`): the robe's
  list in START.EXE's unpacked image, the record's 0x5E choosing it (1 White from **0xFEC3**, 2 Red from **0xFEEB**; the
  good cleric's, 1 3 5 6 8 / 22-28 / 37 39 41-43 / 67 70 58 69, at 0xFE9B before them): 4 levels of 10 spell ids, 0
  ending a level, as the Journal's chart (p.53, R and W). SPELLS TO CHOOSE lists, at each level the mage has a slot at,
  the list's spells not known **in the list's order** (White's second level 29 34 33: DETECT INVISIBILITY, STINKING
  CLOUD, RAY OF ENFEEBLEMENT), the last lit. DOSBox (lab `krynn/klab/tr271`): chat 270's White MOONSHINE (frame
  `eng/side/m270_o2`) and the same record with 0x5E poked to 2 (Red; `red/`, trained in the outpost's HALL, frame `r4`):
  BURNING HANDS, SHIELD, SHOCKING GRASP; DETECT INVISIBILITY, INVISIBILITY, KNOCK, MIRROR IMAGE, STINKING CLOUD, STRENGTH
  lit. Ours on the same record (`ours_r2`): equal to the pixel (the title's word as Curse's: game.json words
  `spells_to_choose`); LEARN: MOONSHINE LEARNS STRENGTH. A third: the Player's own MOONSHINE (p377 save J, White,
  MU4, knows 10 11 12 15 18 21 34) trained to MU5 in the outpost's HALL: FRIENDS, PROTECTION FROM EVIL, SHIELD; DETECT
  INVISIBILITY, RAY OF ENFEEBLEMENT; DISPEL MAGIC ... PROTECTION FROM NORMAL MISSILES (every level with a slot, not only
  the new one; frame `m5b`), ours equal to the pixel (`ours_m5b`).
- **The spell table** (game.json `spell_table`): Champions had none, so ours read Pool's sizes (56 names, the entries
  from the 57th name: wrong classes and levels). Now 107 names from 0xDD00 and 107 entries at 0xEE23, the class byte
  first and the level second (0 cleric, 1 druid, 2 the gods' extra spells at level 0 (101-107), 3 magic-user, 4
  monster: as Silver Blades' map). **Known spells** past 56 (the White mage's fourth level is 81-89) from the game
  record's 107 bytes at 0x63 (game.json `spells_known`; PartyMember._known_list).
- **Along the Player's route** (the Player's p377 save J, Gargath 3,0 S camped, in both; lab `krynn/klab/tr271`): the
  load and the walk to 7,1 equal (place line and time, 10 minutes a step with SEARCH on; frames to 6,0 equal to the pixel
  but for our automap box); LOOK's time shown at once in both (chat 270's stale clock not reproduced). Wanderers came
  at different squares (the original at 11,2, 09:53; ours at 7,1, 09:03): ECL2.48's own roll (a step countdown at
  [4C0E], then RANDOM 99 against 8, or 5 when [4C6A] is set), so the dice; the walk on to the gate (7,15) waits for a
  run that meets none.
- **TRAIN on the Player's records** (p377 save J before, p378 save F after the second outpost: AXEL fighter 5 to 6,
  MOONSHINE and LUNA TICK MU4 to MU5; `krynn/eng/tr/k271/ktr.sh`): ours' records equal the original's in every training
  byte (levels, the cut experience, THAC0, saves, slots) but the HP rolls (AXEL 74 / 72, MOONSHINE 26 / 27, LUNA 25 both)
  and the spell the mages took (Fireball, 0x91); the rest is play after the training (memorized spells, load, money, the
  cached THAC0 and AC, SIR's Rose petition 0x5C 2 to 3).
- **Not settled:** how a cleric memorizes the gods' level-0 spells (BAND AIDA, Mishakal's, knows 104-106; mapped to
  the engine's monster class for now); the creator's first spells (ours has no Champions creator yet; the lists are
  likely the same); a level-4 pick (White 81-89, Red 85 87 83 84) not seen.

### Built (main chat 270, 2026-12-20)

- **TRAIN CHARACTER** (`KrynnTraining`, game.json `krynn_training`; DOSBox, lab `krynn/klab/tr270`: the Player's save D
  with experience poked, TRAIN in Throtl's hall, the hall's SAVE CURRENT GAME to H, the records compared byte by byte).
  Free; **PICK CHARACTER**, then WILL BECOME and DO YOU WISH TO TRAIN? Each class's level table is a row of START.EXE's
  ten (0xF8CD) chosen by the record: the cleric by **the god** (0x5D: 1-4 Paladine, Majere, Kiri-Jolith, Mishakal good,
  row 0; 5-7 Sirrion, Reorx, Shinare neutral, row 1), the mage by **the robe** (0x5E: 1 White row 7, 2 Red row 8), the
  knight by **the order** (0x5C: 1 Crown row 3, 2 Sword 4, 3 Rose 5); fighter 2, ranger 6, thief 9. Silver Blades' plan:
  ready when the next level's experience is reached, **the experience cut to one short of the level after next**
  (AXEL 9,000 to 8,000, BAND AIDA 8,000 to 7,499), one experience point short trains nothing (LUNA TICK 9,999: no
  line caught). Training: **base THAC0** from 0xF4E2 (8 engine classes x 13 levels, 60 - THAC0), the best over every
  class's row with level 0 for a class not held (so 40 is a floor: MOONSHINE, a White mage, kept 40 at level 3 where
  the mage's row says 39; the knight is the engine's eighth class, the monk's slot); **the saves** moved by the change of
  the rows at 0xFCBB (8 engine classes x 12 levels x 5; the fighter's 14 15 16 17 17 to 13 14 15 16 16 at level 3), the
  member's own offsets kept (KILDIRF, a kender thief, poison 16 where the row says 13), **the knight's not at all** (SIR
  LOIN and STRANGBOURN hold 11 10 10 14 11 at knight levels 1 to 4, not the eighth class's rows); **the spell slots**
  worked out from the level as Silver Blades' (1 first-level spell plus each level's gains from the row's five after the
  experience; a cleric's Wisdom bonus: BAND AIDA, WIS 18, 3, 4, 4 4, 5 5 2 at levels 1, 2, 4, 5) into the cleric's list
  (0x11C) or the mage's (0x12B; White mage 3: +1 second level); a mage then picks a spell (MOONSHINE'S SPELLS TO
  CHOOSE: the robe's unknown spells, the last lit, LEARN); **hit points**: the class's die (fighter 7 of d10, the clerics
  8 and 8 of d8, the mage 3 of d4, chat 269's knight 5 of d10) plus Constitution 18's bonus (+4 the fighter and knight,
  +2 the cleric and mage) to max and current HP, the die alone to the rolled HP (0x11B); the highest level (0xD6); the
  cached THAC0 and AC (0x18C-0x18E) unchanged. Ours (`krynn/eng/tr/ktr.sh`, the same poked records): the plans and every
  byte equal but the HP rolls; beside the original (`side2.sh t270`) WILL BECOME A LEVEL 3 FIGHTER equal to the pixel. The Player's own
  training in the original (p373 save I before, p374 save F after: SIR LOIN Sword 3 to 4, BAND AIDA and BOO BEGONE
  cleric 4 to 5): ours' records from I equal F's but for the HP rolls (and SIR's money, the tithe's).
  **Not settled:** one roll or the better of two (ours Silver Blades' two; the clerics' two 8s lean that way); the dice
  and bonuses of the ranger and thief and at other Constitutions (the Journal's); the Sword's and Rose's cleric spells
  (from level 6) taken as the cleric's list; multi-class members (Silver Blades' pass, untried). **Not built:** the
  mage's spell pick (the robe's lists), the class words MAGE and KNIGHT (START.EXE 0xCBBA, 27 bytes a class in the
  engine's order: Cleric, Druid, Fighter, Paladin, Ranger, Mage, Thief, Knight) on the screen (party_menu.gd, Combat's).
- **For the mage's spell pick:** done in main chat 271 (above). LOOK's clock (known-differences): the walking line's time refreshed only at a step.

### Built (main chat 269, 2026-12-20, the Lead's go: "start Champions' engine work")

The pack is `content/champions/` (`GBR_GAME=champions`, also `krynn`, `krynn1` (content/library.json's row), `cok`;
lab only), not `content/krynn/` as item 1 said: Death Knights and Dark Queen are Krynn games too.
- **game.json:** the folder and marker (KRYNN.CFG; Silver Blades' marker_not now lists KRYNN.CFG and DKK.CFG too: a
  library search met "Champions of Krynn" before "Secret of the Silver Blades" and took it for Silver Blades: fixed for
  every game, `GameData.has_marker_not`), the copy (GOG's START.EXE and GAME.OVR), KRYNN.CFG's save line, PROGRAM's
  arms, Silver Blades' saved game, the spell slots (0x11C, four lists of five), the start (`new_game`: ECL1 block 36 at
  7,13 N, "square": the place line shows it; the difficulty 3 and the moons full), the difficulty (cell 0x4AF4 with
  base 1: 1-5), Silver Blades' menus and party menu (vertical at column 9, SELECT), the frame (block 202's 276 bar,
  279-281 the pillar), the moons on the top bar (`moons`: base + phase), VIEW's boxed page.
- **ecl.json:** Silver Blades' with the refresh CALL keyed 0x2E10.
- **record.json:** section 2's map (409 bytes; eight class levels, the knight's into the engine's eighth); the two elves
  and the two dwarves keep their own race byte on writing back (`RecordMap.from_engine`).
- **Seen in DOSBox beside ours** (the Champions lab and `data/c269/krynn/eng/krwin.sh`): the shipped party and the
  Player's p349 save B load with every AC and HP equal; BEGIN ADVENTURING on a game not begun runs block 36 (the inn
  at Solace, Sir Karl), 16, then 17 (escorted to the commandant, the orders, JOURNAL ENTRY 51), text for text, to the
  outpost's menu (INN lit; Enter takes it: WELCOME, WE HAVE PLENTY OF SPACE FOR YOU.), **equal to the pixel but for our
  automap box**; the party menu equal but for its light after a load; VIEW's page: four lines differ
  (docs/known-differences.md, Champions).
- **The outpost's places, side by side** (`data/c269/krynn/eng/side.sh`, the Player's save B in both): COMMANDANT,
  the INN and its camp (PIC 59, no CAMP: label, ALTER with PICS), the VAULT's script and the ARMOURY (open on the
  shared light: ARMOURY taken as the fourth word opens on APPRAISE; the script's text kept; BUY's list 30 wide; a MACE
  bought, VIEW and ITEMS) **equal to the pixel** but for our automap box and the lines below.
- **Money** (game.json `money`): Silver Copper Bronze Platinum Steel Gems Jewelry worth 1, 5, 10, 25, 50 silver,
  prices in steel (`PartyMember.coin_values`, `coin_names`, `price_coin`; CoinPile and the shop's pay, ID and sale).
  DOSBox: SIR LOIN's 4 steel buying a 2-steel MACE leave STEEL 2, ENCUMBRANCE 622 (ours had GOLD 3 PLATINUM 3, 626).
- **The hall** (DOSBox): the party menu plus TRAIN CHARACTER and **KNIGHT CHANGE CLASSES**, the knights' petition
  (*DOSBox*, SIR LOIN's record poked in a lab copy, one run each): "<NAME> / IS PETITIONING TO BECOME A / KNIGHT OF THE
  SWORD" (rows 3, 5, 7), then row 9 "<NAME> IS TOO INEXPERIENCED." (EXIT) or "<NAME> MAY BECOME A / KNIGHT OF THE SWORD"
  (rows 9, 11; CHANGE EXIT). **Crown to Sword: the knight level (0x100) 3 or more and 12,000 XP or more** (level 3 with
  12,000 yes, with 11,999 no; level 2 with 40,000 no; level 1 with 40,000 no; level 4 with 2,500 no): the Sword's
  table's level-3 floor. **CHANGE writes the order byte 0x5C 2** and nothing else (level, XP, HP kept). A non-knight
  picked: nothing, straight back. Sword to Rose (likely level 4 and 27,000) and the ability minimums (the books') not
  tried. **Built (main chat 319):** below.
- **KNIGHT CHANGE CLASSES built** (main chat 319; game.json party_menu `knight_order`, `scripts/ui/knight_order.gd`:
  Death Knights' petition page with Champions' words). DOSBox, the hall with SIR LOIN's record poked (lab
  `data/c319/krynn/eng/pet`: `kpet319.sh` the original, `kours319.sh` ours, `pet319/` both frames): the line after TRAIN
  CHARACTER, then PICK CHARACTER; **Sword to Rose at knight level 4 and 27,000** (26,999: "SIR LOIN IS TOO
  INEXPERIENCED" centred on 20 and **clipped at column 34**, the full stop lost; the Sword's centred on 19 keeps it);
  **the ability minimums** in START.EXE's image at 0xC7DE (Sword 12 9 13 9 10 3) and 0xC7E4 (Rose 15 10 13 12 15 3),
  right after the hit dice: STR 11 at level 3 with 12,000 gives "SIR LOIN DOES NOT QUALIFY." and EXIT alone; **EXIT
  alone whenever the member doesn't qualify** (Death Knights offers CHANGE too); **CHANGE at level 4 with 20,000 XP**:
  a Sword knight of level 3, hit points 28 to 20 (Death Knights' rule: the experience short of the Sword's level-4
  total), KNIGHT CHANGE CLASSES still lit after; a Rose knight: nothing, straight back. Ours equal to the pixel in all
  seven (the page, the menu after CHANGE, VIEW's sheet after).
- **The overland** (DOSBox, LEAVE from Throtl's outpost, then YES back in): ECL1.16 turns the 3D view off, loads no map
  (LOAD_AREA_MAP 127) and shows PICTURE 121 from BIGPIC1 across the top (game.json `big_pictures`: 112 and up, as
  Silver Blades'); the party's place is CURSOR.DAX block 1 (an 8x8 white frame, yellow inside) at the cell
  (1 + [4BC3], 1 + [4BC4]) while [4CF7] isn't 0, steady, no blink (`big_pictures.marker`; 3.5 s of frames).
  YOU ARE NEAR AN OUTPOST. DO YOU ENTER? YES NO: **equal to the pixel** (shot 1, `side.sh lv`).
- **The knights' tithe** on entering an outpost (ECL1.17 9C6D, once while [4C06] is 0 and [4C27] isn't): each member a
  knight (window 0xCD, the knight level, not 0) of the Crown (0x61 = 1) gives a tenth (ROB 0, 10: "SIR LOIN GIVES HIS
  TITHE TO THE KNIGHTHOOD."); another knight with 20 steel or more (0xC3) gives all but 20 ("... DONATES HIS MONEY TO
  THE KNIGHTHOOD."); HIS or HER by 0xD6. ecl.json `window_game` gives those window reads the member's own record bytes
  (0x5C, 0x100, 0x109): **equal to the pixel** then (ours skipped the tithe: the reads gave 0).
- **A saved game at an outpost** (the Player's p351 save D, [4BE6] 0) loads on the outpost's menu at 7,13 E (game.json
  `map_127_none`: LOAD_AREA_MAP 127 keeps the running block; ours had gone to the last map's block, ECL1.32).
- **The overland walk** (game.json `overland_walk`, `main.gd _kov_step`; DOSBox from save D and `side2.sh`): the walking
  menu MOVE ENCAMP (the light shared: after NO, ENCAMP), MOVE's EXIT; an arrow writes the heading (game 0x4BEA: 0 N, 2 E,
  4 S, 6 W) and runs ECL1.16's on-move on the square the party stands on (its water tables by square and heading);
  unless refused (YOU QUICKLY TIRE OF SWIMMING AND RETURN TO SHORE., 255 in 0x7EC9) the marker moves and **12 hours**
  pass (camp SAVE after 1, 4 and 9 steps: 12, 48, 108 hours; the refused step none); then the square's event, refused
  or not (THROTL's YOU ARE NEAR ... DO YOU ENTER?, the wild's encounters). Equal to the pixel: four steps with the
  moons turning, the swimming line and the encounter after it, THROTL's YES into ECL1.32 (7,15 N). The map's edges
  not tried (ours stops at 0-37, 0-14).
- **Throtl in 3D** (the Player's p351 save G, 7,14 N): Silver Blades' walking menu and move mode (game.json `move_mode`):
  MOVE, steps, turns, an encounter's CREATURES RISE OUT OF THE REMAINS. ATTACK LEAVE: equal to the pixel.
- **A save written by ours** (the Player's p351 save G loaded, ENCAMP, SAVE to H) against the original's own (the same
  steps in DOSBox): SAVGAMH.DAT equal to the byte up to the party's file names (the tail after them is stale memory in
  the original's), the records and effects equal but for the far pointers the original itself changes from save to
  save (item links 0x2A-0x2D, record 0x142-0x152, 0x175-0x182). Two fixes: **each save adds 1 to the cell 0x4C3C**
  (game.json save `count_cell`; G 7, H 8, I 9 saved again in the same camp) and the races' standing effects are
  Champions' own (game.json `racial_effects`: the elves 95, the half-elf 18, the dwarves 94 26 47, the kender 92 94;
  ours had written Pool's elf 107 in front of the save's 95).
- **The moons turn** (`GameClock._moons_turn`, game.json moons `days`, `day_cells`): at each new day a moon's count
  goes up and at its phase's length (9, 2, 7) back to 0 with the phase turned; the research's 41 rested days (klab
  `days/`) follow it step for step (d08 to d09 no day passed: the oddity above).
- **The level tables** (*files*, GOG's START.EXE; for TRAIN CHARACTER, not built: the training's per-member table
  choice is new code, the screen party_menu.gd Combat's). In the unpacked image (`Exepack.unpack`; the file's own
  bytes are EXEPACK records around the literal runs) ten rows of **99 bytes** from **0xF8CD**, Silver Blades' layout
  (class_rules exp_at / exp_stride / slot_levels) with Champions' sizes: 11 XP totals as 32-bit words for levels 2-12
  (-1 past the cap), then 11 x 5 spell-slot gains for levels 2-12. Rows in order: good clerics (4,000 ... 160,000),
  neutral clerics (3,000 ... 225,000), fighters (2,001 ... 125,001), Crown (5,000, 10,000, 18,500 ... 220,000),
  Sword (5,000, **12,000**, 24,000 ... 350,000), Rose (5,000, 12,000, **27,000**, 60,000 ... 425,000), rangers (2,251
  ... 90,001), White Robes, Red Robes, thieves (1,251 ... 110,001). The good cleric's gains are the Journal's spells
  (p.57: 1 | 2 | 2/1 | 2/2 | 3/3/1 ...). The Journal agrees but for the Rose's level 5 (printed 66,000). The petition's
  bar is the next order's row at the knight's level (Sword: level 3 and 12,000, as seen). DOSBox (save D, SIR LOIN at
  5,000 XP): TRAIN offers A LEVEL 2 KNIGHT. Also in the image (read, not built): THAC0 as 60 - THAC0, eight rows of
  13 levels (0-12) from **0xF4E2** in the engine's class order (row 2 the fighter's 39, 40, 40, 42 ...; row 7 the
  knight's); the saves, five bytes a level (Pool's order: 10, 13, 14, 16, 15 at the first levels) from **0xFCBB**; the
  thief skills from **0xF571** (Pool's signature 30, 25, 20, 15, 10, 10, 85, 0); class item masks at 0xF54A. The hit
  dice not placed yet. **TRAIN in DOSBox** (save D, SIR LOIN, Crown knight 1 at 5,000 XP, CON 18; YES; the hall's
  SAVE CURRENT GAME to H): **free** (the coins unchanged) and the XP kept; the knight level (0x100) 1 to 2 and the byte
  0xD6 1 to 2; the rolled HP (0x11B) +5 and max and current HP (0x62, 0x197) +9 (the d10's 5 and CON 18's +4); THAC0
  and saves unchanged (level 2's as level 1's in the tables); no CONGRATULATIONS line caught (straight back to the
  menu, TRAIN lit). Silver Blades' kind of training; ours' SilverRules reads Silver's record and seven fixed class
  rows, so Champions needs the row chosen per member (the order, the god, the robe) before it can use it.
- **Next along the Player's route:** the creator (god, order, robe), the caravan fight (Combat), the moons' bonus
  spells (Combat), the temple's prices, the hall's petition page.

## 1. Data files and formats

- **The same DAX container** (*files*: `dax.py check`, 781 blocks, no size mismatch). Files by disk as Curse and
  Silver Blades, disks 1-3 (ECL, GEO, WALLDEF, ITEM, PIC, SPRIT, BIGPIC, CPIC, 8X8D).
- **Monsters by disk, as Curse:** MON1-3 CHA / ITM / SPC (Silver Blades: MON1 only). A MON?CHA record is a Champions
  character record (409 bytes); MON?ITM holds 63-byte items (126, 189: two or three each); MON?SPC 9-byte effects
  (*files*). The monsters include the five draconians (BAAZ, KAPAK, BOZAK, SIVAK, AURAK), dragons by colour, the
  skeletal knights and dragon, and named people (MAYA, SKYLA, MYRTANI, SIR LEBAUM, SIR RINGWALD, LYN SWIFTFOOT,
  VARIANNA, MYSELLIA, KILDIRF, STRANGBOURN) (*files*: the records' names).
- **HEAD2-3, BODY2-3** ship (Silver Blades: none) (*files*); CHEAD and CBODY are Silver Blades' byte for byte (Curse's
  differ) (*files*).
- **Combat tiles:** DUNGCOM (25 tiles, as Curse's count; not byte-equal to Curse's or Silver Blades'), WILDCOM,
  RANDCOM (Silver Blades dropped both) (*files*).
- **Byte for byte the same files:** TILES.DAX = Curse's (the overland's tiles); COMSPR and SKY = Curse's and Silver
  Blades'; CHEAD, CBODY = Silver Blades' (*files*).
- **New:** CURSOR.DAX (one 49-byte block: the mouse pointer, likely), MIDI.DAX (five tunes; no music in the Krynn
  builds, Jeremy 2026-12-19) (*files*). SOUND.DAX one block (Silver Blades' differs).
- **KRYNN.CFG:** Silver Blades' BLADES.CFG byte for byte (text lines: the drive, the save path `C:\SAVE\`, flags)
  (*files*).
- **ITEMS:** the same form (a 2-byte header, 128 base items of 16 bytes, 2,050 bytes); **122 of the 128 records equal
  Silver Blades'** (55 equal Curse's); records 39, 55, 56, 57, 66 and 73 differ from both (*files*). START.EXE's item
  words add **Hoopak** and **Dragonlance!**; "MU Scroll" where Silver Blades says "Mage" (*files*).
- **GEO** blocks are 1,026 bytes as Curse and Silver Blades (*files*).

## 2. The character record

**409 bytes** (Curse 422, Silver Blades 439) (*files*: CHRDATA1-6.SAV, every MON?CHA block). Placed against Silver
Blades' fields (record.json) with the six shipped characters (*save*); **every line below is from the shipped saves
only, to be confirmed on a party made in DOSBox**:

- **0x00-0x1D as Silver Blades:** the name (0x00, length byte first), the six abilities in pairs (0x10), the
  exceptional Strength (0x1C-0x1D: SIR STRONGSWORD 100/100).
- **Memorized spells** from 0x1E to about 0x58 (Silver Blades 0x1E, 75 bytes): the two cleric-mages' spell ids end at
  0x57. Length **open** (59?).
- **0x59 base THAC0** (40 or 42; Silver Blades 0x6A), **0x5A race**, **0x5B class** (Silver Blades 0x6B, 0x6C).
  Race and class are **indexes into START.EXE's lists from 0** on these six: race 0 Silvanesti, 1 Qualinesti,
  2 half-elf, 3 mountain dwarf, 4 hill dwarf, 5 kender, 6 human (7 "Monster"); class 0 cleric, 1 druid, 2 fighter,
  3 paladin, 4 ranger, 5 mage, 6 thief, 7 knight, then the multi-classes 8 cleric/fighter ... 16 mage/thief (the list
  holds druid and paladin though the books offer neither in Champions). SIR STRONGSWORD human knight (6, 7);
  ISTAN HORBIN half-elf ranger (2, 4); GARIN half-elf fighter/mage (2, 13); MOLLY kender fighter/thief (5, 14, the
  small icon); KAL Qualinesti cleric/mage (1, 11, age 350); SIRRION Qualinesti cleric/fighter/mage (1, 9). Every
  value fits the books' race and class rules (*book*: no human multi-class, no kender mage) and the class levels below.
- **Four bytes where Silver Blades has one** (Silver Blades 0x6D, a paladin's Cure Disease uses): 0x5C (1 for the
  knight only: **the order**? Crown 1), 0x5D (0, 0, 0, 0, 4, 2: the clerics only: **the god**, an index into
  START.EXE's None Paladine Majere Kiri-Jolith Mishakal Sirrion Reorx Shinare: KAL Mishakal, SIRRION Majere, both
  good gods), 0x5E (0, 0, 2, 0, 1, 1: the mages only: **the robe**, 1 White, 2 Red: KAL and SIRRION good, so White;
  the books' sample parties pair a cleric of Mishakal with a White Robe, *book* Journal pp.10-11), 0x5F (0). The god
  and robe fit; the order byte has one knight to go on. All four to confirm in DOSBox.
- **0x60 age** (2 bytes: 22 the knight, 34 the kender, 94 and 350-ish the elves), **0x62 max HP** (Silver Blades
  0x6E, 0x70).
- **Known spells** from 0x63 to 0xCD (107 flags; Silver Blades 117 from 0x71) (*save*: the mages' and clerics' 1s
  fall here, the others' none).
- **From 0xCE Silver Blades' fields 24 bytes on:** 0xCE attack level, 0xCF icon size, **0xD0 the five saves**,
  0xD5 movement (12), 0xD6 highest level, **0xDB thief skills** (MOLLY 52 61 47 40 34 22 98), 0xE7 NPC, 0xE8
  "modified" (1 in all six), coins from 0xEB (seven words; all 0 here).
- **0xF9 the class levels: eight** (cleric, druid, fighter, paladin, ranger, mage, thief, **knight**; Silver Blades
  seven at 0x111): the knight 1 at 0x100; every multi-class's levels fall on its classes. Then (0x101-0x108) a second
  array of eight (the former classes', as Silver Blades' 0x118 array: **open**).
- **From 0x109 Silver Blades' fields 22 bytes on:** 0x109 gender (MOLLY 1), 0x10A alignment (the knight 0 lawful
  good), 0x113 base AC (50), 0x114 use Strength, 0x115 random id, **0x116 XP** (4 bytes: 2,500; 2,251; 5,000;
  2,001; 5,000; 5,000), 0x11A class mask, 0x11B rolled HP. The XP and the class levels agree with the books' tables
  (*book*, Journal p.57): 2,500 is Crown level 1, 2,251 ranger 2, 2,001 fighter 2 and thief 2, 5,000 fighter 3,
  mage 2 and good cleric 2; a multi-class's number stands for each class (as Silver Blades').
- **The spell slots, shorter:** from 0x11C (the clerics' 4) to 0x12F; the mages' 2 at 0x12B. Silver Blades has four
  lists of seven levels (0x132-0x14D); 20 bytes here fit **four lists of five** (the mage's list fourth, at 0x12B, as
  Silver Blades'), though no caster in the books goes past spell level 4 (*book*, Journal p.57). **Open:** what the second and third lists are (Silver
  Blades: cleric, druid?, the paladins' and rangers'); Champions adds "Special Spells:" and "Bonus Spells" lines
  (GAME.OVR strings: the gods' special slots and the moons' extra spells), which may be lists of their own.
- **From 0x130 Silver Blades' fields 30 bytes on** (409 + 30 = 439): xp award 0x130, **icon 0x135** (2), 0x137 the
  party slot (0-5), **icon size 0x138** (MOLLY 1, the rest 2), **icon colours 0x139** (6), **items 0x142** (count)
  and the pointers 0x143, the readied slots 0x147, hands 0x17B, save bonus 0x17C, **load 0x17D**, status 0x188,
  **current HP 0x197** (= max HP in all six).

**Items: 63 bytes, Curse's size** (*files*: CHRDATA1.STF 189 = 3 × 63, the others 315, 252; MON?ITM blocks in 63s;
ITEM1-3 blocks in 63s). Silver Blades' 67-byte widening (the scroll bundle's pointer) does not apply. **Effects:**
9 bytes (*files*: .SFX 9, 18, 27).

## 3. The saved game, the character files and the import

- **SAVGAMA.DAT is 5,469 bytes**, Silver Blades' size exactly; its first byte the disk (1); then eight 41-byte
  names (`CHRDATA` + the slot, as Silver Blades) (*files*). So Champions, like Silver Blades, likely reloads the script
  on a resumed save (**open**: Silver Blades' reason was its rebuild; here only the size).
- **Character files** as Silver Blades: a saved game's members are CHRDAT<x><n>.SAV with .STF (items) and .SFX
  (effects) beside them (*files*). The names for a saved character outside a game (Silver Blades' .WHO) **open**.
- **No import into Champions:** it is the first Krynn game (*book*: section 5). Death Knights imports from it.
- **The copy-protection question** (*book*): a word from a page of the books, at the start. **Jeremy 2026-12-19:
  skip it** (as Curse's code wheel). No script asks it (*files*: no 0x3C in the 22 blocks).

## 4. The script machine

The machine is Silver Blades' (*files*: the 22 blocks decode with its table, no errors). From the scripts' use:

- **The banks as Silver Blades and Curse:** the scripts name cells in 0x4BC0-0x4CFF (flags), 0x7B00-0x7BDB (the
  third bank: text buffers), 0x7C00-0x7D1B (the character window), 0x7EA8-0x7FF6 (the character bank's game cells)
  (*files*: `ecl_stats.txt`). The same named cells as Silver Blades: the map 0x4BC3/4, the clock from 0x4BC6, the
  3D-view flag 0x4BE6, the picture sets 0x4BE7/8, the previous script 0x4BF2, no automap 0x4BFB, 0x4C38 (the redraw
  and camp-EXIT hold: **used here**, eight writes; Silver Blades' scripts never set it), the training mask 0x7EA8, the
  move lock 0x7EC9, the temple 0x7EE2, the party size 0x7F3E, DIVIDE's remainder 0x7F3F, the shop 0x7F6C.
- **The difficulty cell 0x4CF4 is never read by a script** (Silver Blades' inits multiply it by 12 and 5) (*files*).
  ALTER's LEVEL (NOVICE SQUIRE VETERAN ADEPT CHAMPION, START.EXE) still sets it: its effect is the engine's only
  (Silver Blades: LOAD MONSTER's HP scale): **open** here.
- **CALL keys:** 0x2E10 the refresh (112 uses: **Curse's key**, Silver Blades 0x2DCB), 0xB203 the sound (15: Silver
  Blades'), 0x6803 (24: Curse's picture-frame call, unused in Silver Blades' scripts), 0xC01E the step (4)
  (*files*). The CALL table is a mix: `ecl.json` lists 0x2E10 and 0xB203 both.
- **0x41 AWARD EXPERIENCE** as Silver Blades: 33 uses (1, 10000 at the outposts; 0, a cell) (*files*).
- **PROGRAM:** 9 (camp) 5 times, 0 (the main menu) 3, 3 once (ECL1.17: the demo's? as Silver Blades' 3, a no-op
  there) (*files*). No PROGRAM 8 (Curse's win): **open** how the game ends.
- **NPC_ADD** (9 uses): ECL1.32 adds monster records 15 KILDIRF, 59 SOLDIER, 34 STRANGBOURN; ECL2.50 44 SKYLA (twice),
  54 MYSELLIA; ECL2.57 60 SIR RINGWALD, 62 VARIANNA, 61 LYN SWIFTFOOT; four NPC_REMOVE (*files*).
- **The character window** reads (*files*): 0x7C00 the name, 0x7C61 (compared with 1 for the tithe: **the knight's
  order**, Crown = 1), 0x7C72 race (compared with 2, 3, 5), 0x7C76 max HP (copied into 0x7D19, current HP: healing),
  0x7CA5-0x7CA7 (PARTY_CHECK: thief skills, as Silver Blades' 0x7CA7 find traps), 0x7CB8 (& 128), 0x7CC3 / 0x7CC4
  (**steel**, written by the tithe and the vault), 0x7CC9 / 0x7CCC / 0x7CCD / 0x7CD0 (compared with 0: class levels;
  **0x7CCD the knight's level**, the tithe's test), 0x7CD6 gender (1 HER), 0x7D00 status, 0x7D0C (128, 129 written),
  0x7D19 current HP, 0x7D1B (PARTY_CHECK key 12).
- **The knights' tithe is a script** (ECL1.17 0x9C6D-0x9D3F, on entering an outpost while 0x4C06 is clear): for each
  member alive with a knight's level, Crown (0x7C61 = 1) gives a tenth (ROB 0, 10); the others with 20 steel or more
  give all (ROB 0, 100) and get 20 steel back (*files*; the book's rule, section 5).
- **The vault is a script** (ECL1.17 0x8839-0x8B70: DEPOSIT, WITHDRAW, VIEW BALANCE; in lots of 100 steel, a 20-steel
  fee; "THE VAULT IS FULL.") (*files*). GAME.OVR also holds "The party makes a withdrawl. A small fee has been
  assessed by the bank." (**open**: an engine bank too?).
- **Unused here:** 0x3C (the copy-protection opcode), DUMP, and Silver Blades' 0x4CFC vault arm of COMBAT (*files*).
- **Blocks:** ECL1: 16 (the overland, PICTURE 121), 17 (the outposts), 18 (a 142-byte router: 0x4C04 once, then
  NEW_ECL 80, 97 or 68), 32-34, 36 (the start: the Inn of the Last Home in Solace, Sir Karl Gaardsen, NEW_ECL 16);
  ECL2: 48-50, 57, 64, 66-68; ECL3: 80-82, 96-99 (*files*: `ecl1_list.txt` ...).
- **The place line's facing cell** (*seen*, main chat 282 for Combat 194's request; code: game.json `facing_cell`,
  main.gd `_shown_facing`): the line shows the party's facing moved on by the script cell 0x4CFF (disassembly; ours'
  0x4AFF), as Silver Blades' status_cells facing, without the square cells (Champions' 0x4AFC-0x4AFE are the moons'
  day counts). ECL3.82's stairs at 0x811B and 0x8147 set it 1 (those at 0x8173 and 0x819F 0): the stair to SIR LEBAUM
  shows "0,15 S" with the party facing E. DOSBox (klab, the Player's p408 save `o17_doorstep_3_5E` at 3,5 E): one step
  E, the page shows 0,15 S with the party byte DS:0x6D87 at 2 (E) and 0x4CFF 1; at 3,5 E 0x4CFF poked 1, 2, 3, then
  ENCAMP: "3,5 S", "W", "N" (lab data/c282/krynn/klab/tr282). Ours at the page after: 0,15 S.

## 5. Rules

From the books (*book*; pages are the printed ones: the Journal's 60 and the Rule Book's 12 sit two to a PDF page;
the lab's `books_digest.md` has every table in full, read from the page images). Each is a rule for our engine to
take from the game's own data or code where it can; the books are the fallback and the DOSBox check.

**Races (Journal pp.4-5, 56).** Seven: hill dwarf, mountain dwarf, Silvanesti, Qualinesti, half-elf, kender, human.
Ability ranges by race and sex (p.56; the human male's INT/WIS/DEX printed "3-8": a misprint, p.5 says 3-18);
exceptional Strength caps by race (human 00, half-elf 90, elves 75, dwarves 99; women none). The one adjustment
printed: dwarves +1 CON (CON 19). Level limits by race, class and prime requisite (p.56): cleric 8 everywhere;
fighter 8 (kender 5-7 by STR); ranger 7 (no mountain dwarf; kender 5-7); **knight 7, humans and half-elves only**;
mage 8 (no dwarf, no kender); thief 9 (mountain dwarf 8; **no Silvanesti**, though p.4's text lists it). Elves
**cannot be raised**. Kender: no fear, the **hoopak** (kender only, any class; melee 3-8 and missile 2-5, p.58), the
taunt. **No infravision** in either book. Humans never multi-class; the allowed multi-class sets are not listed
(START.EXE's list: section 2).

**Classes (Journal pp.7-9, 57).** Cleric, fighter, ranger, **Knight of Solamnia**, mage (**White or Red Robe**),
thief; no paladin, druid or evil characters (p.10; START.EXE still names druid and paladin). **Clerics and knights
start at level 1, the rest with the XP for level 2** (p.7); the starting XP and money are not printed. Training one
level at a time, the XP cut back to one short of the next (p.7), **free** (Rule Book p.3). Ten XP tables (p.57),
each with its hit dice and spells per level: fighter, ranger, thief; **three knights' tables** (Crown from 2,500;
Sword from level 3 at 12,000; Rose from level 4 at 27,000; Sword and Rose get cleric spells from level 6, 1, 2, 2/1);
**two clerics' tables, good and neutral** (good: dearer HP, fewer spells, cheaper levels); **two mages' tables, White
and Red**. Spell levels stop at 4 for everyone. The tables' misprints (Crown 5/6 overlap, Rose's 60,000-65,999 gap)
are for the game's own tables to settle.

**Knights (Journal p.9; Rule Book pp.3, 9).** Start in the Crown with plate, long sword and shield. KNIGHT CHANGE
ORDER in the hall: Sword needs STR 12, INT 9, WIS 13, DEX 9, CON 10; Rose STR 15, INT 10, WIS 13, DEX 12, CON 15;
the level needed is not printed (the tables suggest 3 and 4). Tithes on entering an outpost (Crown 10%, Sword and
Rose all but 20 steel): **a script in Champions** (section 4). XP "for knightly deeds", none for prime requisites.
Never use cleric scrolls.

**Gods (Journal p.17; Rule Book p.2).** CHOOSE GOD for clerics, before the alignment; the god fixes good or neutral.
Good: Paladine (extra spell Protection from Evil 10' Radius), Majere (turns as two levels higher; Silence 15'
Radius), Kiri-Jolith (+1 to hit; Detect Magic), Mishakal (+1 die on healing; Charm Person, Remove Curse, Bless).
Neutral: Sirrion (Burning Hands), Reorx (+1 to hit; dwarves only, and every dwarf cleric), Shinare (Charm Person).
Some extras are mage spells. The extras are the "special" slots (Rule Book p.7; GAME.OVR "Special Spells:").

**The moons (Journal pp.15-16; Rule Book p.4).** Solinari (White), Lunitari (Red), Nuitari (Black, NPCs only), shown
across the top of most screens. Four phases: low sanction (saves -1, no extra spell, level -1), waning (as normal),
waxing (+1 spell), high sanction (saves +1, +2 spells, level +1 for a mage of level 6+ with INT 15+); the extra
spells of any level the mage casts. **No cycle lengths printed.**

**Magic (Journal pp.15-17, 49-54).** White Robes are the good mages, Red the neutral. Each robe's spell list
(p.54, marked R, W or both: e.g. Sleep W, Burning Hands R, Fireball both, Haste R, Hold Person W): a mage memorizes
and scribes only his robe's spells and reads only its scrolls. **Haste ages the target a year.** Memorizing: 15
minutes per spell level plus 4 hours (levels 1-2) or 6 (3-4). Cleric spells 1-4 (no Raise Dead or Cure Critical for
the party; the temple heals). FIX as Silver Blades' description (Cure Light Wounds, Rule Book p.7).

**Money (Rule Book pp.4, 9).** 1 steel = 2 platinum = 2 iron = 5 bronze = 10 copper = 50 silver; no gold. Identify
100 steel; the vault 100-steel lots, a 20-steel fee (the script: section 4); training free.

**Menus (Rule Book pp.1-12).** The hall as Silver Blades' plus KNIGHT CHANGE ORDER (START.EXE: "Knight Change
Classes"); camp SAVE VIEW MAGIC REST ALTER FIX EXIT; **ALTER: ORDER DROP SPEED ICON PICS LEVEL EXIT** (PICS: monsters
and animations on/off); difficulty NOVICE SQUIRE VETERAN (default) ADEPT CHAMPION, harder giving more combat XP (no
numbers); outposts (a script); **the combat menu MOVE VIEW AIM USE CAST TURN YELL DONE**, DONE: GUARD DELAY QUIT
BANDAGE AUTO SPEED EXIT; encounters and PARLAY as Silver Blades'. Six characters and two NPCs. A ready-made party
ships as a saved game (*files*: section 3).

**Combat rules (Journal pp.12-14).** YELL: an active kender; intelligent foes save against magic or rage at the
kender, -2 to hit and +2 AC for the fight. Bleeding to -9, dead at -10 (p.7). Fighters and knights of 7+ attack
twice every other round (rangers from 8: never, at their cap). Fleeing as Curse's.

**Monsters (Journal pp.18-24).** The draconians' deaths: Baaz turns to stone and may hold the killing weapon (back
after the fight unless the party fled); Kapak's hit paralyses, its death leaves acid; Bozak explodes; Aurak
mind-controls levels 7 and below and becomes a ball of energy that fights for some rounds, then explodes; Sivak three
attacks, shape-changes. All somewhat magic-resistant. Dragon fear; breath by colour; Dragonlances (p.25). GAME.OVR's
strings carry the deaths' messages ("dissolves into acid!", "explodes!", "Arises in a new form", "Fires An Energy
Bolt!") (*files*).

**Left open by the books** (the digest's list): the multi-class sets, the knights' alignment and Crown minimums and
the level to change order, the gods' exact alignments, the moons' cycles, starting XP and money, the difficulty's
multipliers, saving throws, THAC0, thief skills and turning tables, the temple's prices. Each from GAME.OVR or
DOSBox.

**The races' to-hit with weapons** (main chat 281, Combat 193's request; *seen*): GAME.OVR 0x365C9 gives Silvanesti and
Qualinesti +1 to hit with item types 0x12, 0x13, 0x16-0x1A and the kender +2 with the hoopak (0x43), to hit only (game.json
`race_hit_bonus`, party_member.gd; Pool's elf rule off). DOSBox (klab save C, AXEL GREASE's race byte 0x5A poked to 0,
long sword): THAC0 14 (15 as a human), ours' sheet the same pixels (lab data/c281/krynn/klab/tr276 re_o1, pElf/); the
kender's +2 not seen (no kender with a hoopak in a party save).

## 6. Open, for the first DOSBox runs

1. **The record's open fields** (section 2): a party made in DOSBox (each race, a knight of each order, a cleric of
   each god, a White and a Red Robe), saved, and read against this map.
2. **The moons:** their cycle lengths and where the game keeps them (the clock cells 0x4BC6-0x4BCC, or a cell of
   their own); watch the three over a few days of rest in DOSBox; *memory*: Dragonlance's Solinari 36 days, Lunitari
   28, Nuitari 8 (unchecked).
3. **The difficulty's effect** (section 4).
4. **How the game ends** (no PROGRAM 8).
5. **Spell slots** (section 2): the four lists' meaning, with a cleric of each god and a mage under each moon phase.

### Research 2 (main chat 268, 2026-12-19, DOSBox)

The Lead's yes (Requests, main 267 → Lead). **The lab:** `~/gbr/lab/data/c268/krynn/klab/` (its own game copy in
`root/`, DOSBox Staging as olab's settings, Xvfb :91; `kl.py start|stop|keys|shot`; `moons.py` reads the three moon
discs; `answer.py` the word prompt; `rest40.sh` rests a day at a time and saves). Not the Player's original_player
(no Krynn entry there; its tools are the Player's).

1. **The record's open fields: confirmed** (*DOSBox*: 16 characters made in the original, each saved as `<name>.WHO`,
   409 bytes; one of each race, a knight, a cleric of each god, a White and a Red mage, one Sirrion cleric NG):
   **0x5A race** (0 Silvanesti ... 6 human, as section 2), **0x5B class** (cleric 0, mage 5, knight 7), **0x5C the
   knight's order** (Crown 1 at creation; Sword and Rose need a level not reached here: open), **0x5D the god**
   (1 Paladine, 2 Majere, 3 Kiri-Jolith, 4 Mishakal, 5 Sirrion, 6 Reorx, 7 Shinare: START.EXE's list), **0x5E the robe**
   (1 White, 2 Red), 0x5F 0 in all; **0x109 gender** (1 female), **0x10A alignment** (Pool's order: 0 LG, 1 LN, 3 NG);
   0x101-0x108 all 0 (no former class). Creation: race, gender, class, then **the god** (clerics), then the alignment
   (its list by class and god: Paladine and Majere LG NG CG; Sirrion LN NG TN CN; a mage's six without evil). **The
   robe is not chosen: good alignment gives White, neutral Red** (the sheet: WHITE MAGE, RED MAGE). Dwarves' clerics get
   Reorx without a choice, a kender's Paladine as the first god. Non-humans save a `.SFX` (9 bytes) with the `.WHO`.
2. **Cleric slots (0x11C, the first list): the neutral gods give one more first-level spell** (*DOSBox*): Sirrion,
   Reorx and Shinare clerics hold 4 at level 1 where Wisdom gives 3 (WIS 14-15; WIS 18 too), Paladine's, Majere's,
   Kiri-Jolith's and Mishakal's 3 (WIS 14-16), 2 at WIS 13; a Sirrion cleric of good alignment (NG) also 4: **the god,
   not the alignment**. Mages' level-2 slots 2 at 0x12B (both robes). The second and third lists stay **open**.
3. **The moons** (*DOSBox*: 45 days rested one at a time in the Throtl outpost's inn, saved after each; the discs on
   the screen's top border, x 64 / 152 / 240, read each day): **Solinari (white) 36 days, Lunitari (red) 8, Nuitari
   (blue) 28**: each moon has **four phases** (a byte: 0 new, 1 waxing, 2 full, 3 waning; all three 2 in the shipped
   save) and a day count within the phase (Solinari 9 days a phase, Lunitari 2, Nuitari 7). **The save's cells:**
   Solinari 0x3F3 (phase) / 0x3F9 (days), Lunitari 0x3F5 / 0x3FB, Nuitari 0x3F7 / 0x3FD; 0x195 the day of the month
   (0-29). Seen twice: the bytes over the whole 36 days (back to Solinari 2/0 on day 36) and the discs' pixels on the
   day each byte changed (Lunitari's disc waning on day 2, new on day 4; Nuitari's on day 7; Solinari's on day 9).
   **Dragonlance's own numbers (memory: Lunitari 28, Nuitari 8) are swapped in the game** (the game's: Lunitari 8,
   Nuitari 28). **A mage's own moon at full gives bonus spells** (*DOSBox*, the two level-2 mages made above, nothing
   memorized, added to the party from save H): on day 45 (Solinari full, Lunitari new) MWH's (White) MEMORIZE shows
   MAGIC-USER SPELLS: 2 and **BONUS SPELLS 2**, MRD's (Red) 2 and no bonus line; on day 49 (Solinari waning, Lunitari
   full) the other way round: MRD 2 + BONUS 2, MWH 2 alone. Waxing, higher levels and Nuitari (black robes: NPCs
   only) still **open**. A cleric's MEMORIZE has three lines: CLERIC SPELLS, **SPECIAL SPELLS** (the god's: SIRRION
   0 left) and MAGIC-USER SPELLS.
4. **The difficulty** (*DOSBox*): camp ALTER, LEVEL (NOVICE SQUIRE VETERAN ADEPT CHAMPION) is **save byte 0x3E9, 1-5**
   (the shipped save 3, VETERAN; Silver Blades' word 0x1F4 holds 0-4). **The monsters' hit points scale as Silver
   Blades'** (game.json difficulty: hp × (level + 2) div 4, level 0-4): from save H (the inn, day 45) each fight's
   foes read on AIM (the original shows HITPOINTS for a foe): at NOVICE five GOBLINs 2 each (MON1CHA record 9: 4 HP),
   at CHAMPION BAAZ 13 each (record 1: 9 HP; 9 × 6 div 4 = 13). The XP side stays **open**: NOVICE's five goblins gave
   104 a character (as Silver Blades': ISTAN's 114 with the 10% bonus; a multi-class splits it: 52 two ways, 34 three),
   CHAMPION's baaz 190; the same foes at two levels are still to compare (random camp fights, so slow to match).
5. **How the game ends** (*files*, ECL3.98 0x8A2F-0x8E3E; not reached in DOSBox): after the three dragons' fight
   (VICTORY. YOU HAVE SAVED THE GOOD ARMIES., 30,000 XP), the knights take the major items (DESTROY_ITEM 63, 60, 69,
   72, 58, 42, 47), give the medallions (the Special Solamnic Order of the Champions of Krynn), Maya thanks the party
   unless [4C8B] = 3, Lord Soth's warning, then **1 → [4C3A]** and the party is flown back to the outpost (map 4, 12;
   NEW_ECL 16): **the game goes on** (no end screen, no PROGRAM); ECL1.16, 1.32, 1.34, 2.48, 3.81 and 3.99 test
   [4C3A] after. For ours: a story end, not a program end (the party then carries to Death Knights).
6. **The word prompt** (*DOSBox*): asked on resting past every tenth day (days 10, 20, 30 and 40 of the 45; the
   first stopped the day-10 rest): WHAT IS WORD # n AFTER THE HEADING "..." (RULE BOOK, PAGE p)?, typed then ENTER;
   a wrong word asks again (two tries seen). Ours asks none (Jeremy).
7. **From the Player's Champions runs** (Players 349-352, 2026-12-19, the original in their lab; board Requests to
   main): the record bytes above confirmed on their own party (Mishakal 4, Majere 2; LG 0, NG 3; 0x62 / 0x197 HP; levels
   from 0xF9, the knight's at 0x100; XP 0x116; abilities as (current, max) pairs from 0x10); **in memory** the party list
   at DS:0x609A (the next record's far pointer at +0x17F), the square x DS:0x6D85, y 0x6D86, the script id 0x8846 (0x11
   in the outpost, 0x10 on the overland); in a fight effect 53 asleep, 67 on every baaz (Magic Missile did no damage to
   one: magic resistance?), 1 Bless, 8 Protection from Evil. **A cleric's SPECIAL list is the god's** (Mishakal: Remove
   Curse, Bless, Charm Person, each once; Majere: Silence 15'). The word prompt also came at a camp SAVE before the slot
   list (Player 352: a save script's slot letter would be typed into it). The orders: the books' Sword from level 3 and
   Rose from 4 (the Strategist's champions.md; not seen in DOSBox).
