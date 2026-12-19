# The Krynn trilogy: the plan

Krynn Plan 1 (Claude Fable 5.2, a one-off planning run for Jeremy, 2026-12-19 06:09-06:14). No engine code here.

**Summary.** The three Krynn games are three different jobs. **Champions of Krynn** is a small step: its files sit
between Curse and Silver Blades, and our tools already read all of them; the work is the Krynn rules (moons, robes,
gods, knights, kender, draconians), about 5 days to a test build. **Death Knights of Krynn** is a small-to-medium
step: its files are of the Pools of Darkness and Gateway generation, which ours will have by then; about 4 days.
**The Dark Queen of Krynn** is the large one: a new file container, 256 colours, new map, monster and save forms, no
reference rebuild; about 10 days. Likely total: **about 19 working days to three test builds; slow case about 35.**
The party carries through all three, so the order is the release order, and the Player plays each original first
with Jeremy's party. The long pole is Dark Queen's readers: start them early, in a side lane.

Tags, as the change docs: *book* (the game's Rule Book, Journal or Clue Book), *files* (the GOG folder, read only:
names, sizes, and what our own tools made of them), *memory* (mine, unchecked), **open** (not settled). Nothing here
is checked in DOSBox.

Which book is which (*book*): in every game, `Manual` is the Rule Book (menus and commands, 8 pages), `Journal` is
the Adventurer's Journal (races, classes, magic, tables, then the journal entries, 32 pages), `Cluebook` is the Clue
Book, `Codes` is the copy-protection answers (not read into this plan; never to be copied). The file names match their
contents in all three folders.

## 1. Per game

Sizes are against what Curse needed from Pool (5.5 days: the measure for **large** is "more than Curse") and what
Silver Blades needed from Curse (3-4 days). **Small** = hours to a day, inside a lane. **Medium** = a few days, or
both lanes. **Large** = a week or more.

### 1a. Champions of Krynn (1990)

**The same as the engine we have.** The DAX container (781 blocks, every one unpacks to its stated size, *files*). The
script machine: all 22 script blocks of ECL1-3 decode with Curse's and Silver Blades' opcode table at 0x8000, **no
errors** (*files*, `tools/ecl.py list`). The menus are Silver Blades' almost word for word: the party creation and
hall menu, the camp menu with FIX, ALTER with LEVEL (five difficulty levels, here NOVICE SQUIRE VETERAN ADEPT
CHAMPION), the armoury, temple, treasure, encounter and parlay menus, the combat menu with the DONE submenu (*book*).
Training one level at a time with the XP cut-back, the six abilities, HP and death rules, the overland map with a
cursor (as Curse), 3-D and area views (*book*). Six characters and two NPCs (*book*).

**New or different.**

| Feature | What the books say | Size |
|---|---|---|
| The three moons | Shown at the top of most screens. Each has its own cycle and four phases. A mage's moon gives: low phase, -1 on saves and -1 effective level; middle phases, normal, the waxing one +1 spell; high sanction, +1 on saves, +2 spells, +1 effective level (the level only for a mage of level 6+ with Intelligence 15+). The extra spells may be of any level he can cast. Solinari for White Robes, Lunitari for Red, Nuitari for Black. | Medium: a clock (three cycles: lengths **open**, from the game), a drawing, and a hook in saves, spell slots and caster level. |
| Robes | Good mages are White Robes, neutral are Red; Black Robes are NPCs only. The spell list is split by robe (the Journal's spell table marks each spell). A mage uses and scribes only his robe's scrolls. | Small to medium: a column in the spell data, a check in scribe, use and the level-up pick. |
| Gods and clerics | CHOOSE GOD at creation; the god fixes the alignments allowed. Each god gives a power and extra "special" spell slots: Paladine, Majere (turns as two levels higher), Kiri-Jolith (+1 to hit), Mishakal (+1 die on healing); neutral: Sirrion, Reorx (dwarves only, all dwarf clerics), Shinare. | Small to medium: one new creation step, a per-god table, a "special" row in the memorize list. |
| Knights of Solamnia | A class in three orders (Crown, Sword, Rose), each with its own XP table. Starts with plate, long sword and shield. Tithes on entering an outpost (Crown 10%; Sword and Rose all but 20 steel). Sword and Rose cast cleric spells from level 6. KNIGHT CHANGE ORDER in the hall, with ability minimums. XP for knightly deeds, none for prime requisites. Never uses cleric scrolls. | Medium: a class with three tables, the tithe hook, the hall command. The leadership roll the party doc counts on is not in the Rule Book or Journal pages read here: **open**, from the game. |
| Races | Seven: Silvanesti elf, Qualinesti elf, half-elf, hill dwarf, mountain dwarf, kender, human. No gnomes, halflings or half-orcs. **Minotaurs and draconians are monsters, not player races** (a correction to what was expected). Level limits by race, class and prime requisite; this game tops out at about level 8 (knights lower). | Small: tables. Silver Blades already renumbered the races once. |
| Kender | YELL in the combat menu: a taunt. Intelligent foes save against magic or attack the kender in a rage at -2 to hit and +2 AC for the fight. The hoopak (staff and sling in one, kender only). | Small to medium: one combat command and its effect on the foes' targeting. Not on Jeremy's party's path (no kender), but NPC kender join. |
| Draconians | Five kinds with death effects: Baaz turns to stone and may trap the killing weapon (it comes back after the fight unless the party fled); Kapak dissolves into acid, and its hit can paralyse; Bozak casts spells and explodes; Aurak becomes a ball of energy that attacks for some rounds and then explodes, and mind-controls characters of level 7 and below; Sivak has three attacks and changes shape. All have some magic resistance. | Medium, Combat lane: the first monsters that act after death. |
| Dragons | Dragon fear, breath weapons by colour, good dragons as allies. Dragonlances as items. | Small to medium: Curse and Silver Blades have dragons; fear and the lance are the new parts. |
| Money | Steel is the standard: 1 steel = 2 platinum = 2 iron = 5 bronze = 10 copper = 50 silver. Training is free. ID costs 100 steel. | Small: coin names and rates in the game's data. |
| Outposts | A place menu (HALL TEMPLE BAR ... NEXT PREV LEAVE); the commandant's office; a vault that takes deposits of 100 steel and charges 20. | Small: scripts and one screen. |
| Starting level | Most new characters start with enough XP for level 2; clerics and knights at level 1. | Small. |
| The copy-protection word | Asked at the start: a word from a given page of the Rule Book or Journal. | Small. Precedent: at Curse's code wheel ours asks nothing (known-differences). Recommended: the same here. |

**Overall: small to medium.** Less format work than Silver Blades needed; more rules work, because Krynn's rules are
new and there is no rebuild of this game to read them from.

### 1b. Death Knights of Krynn (1991)

**The same.** The DAX container (631 blocks, all unpack, *files*). The script machine is the later one: all 25 script
blocks decode with **Pools of Darkness' opcode table**, no errors; with Curse's table they fail (*files*). The Krynn
rules of Champions carry over: moons (same table), robes, gods, knights, kender, draconians (*book*). The seven races
are the same (*book*).

**New or different.**

| Feature | What the books say | Size |
|---|---|---|
| The engine generation | The files are those of Pools of Darkness and Gateway: SAVGAMA.PTY, VAULTA.DAT, SKYGRND, BACK1-5, MUSIC.DAX, ITEM0, one MON1 set, a combat menu in one row (MOVE AIM USE CAST TURN GUARD QUICK DELAY BANDAGE YELL VIEW SPEED END), REST re-memorizes the spells used (*files*, *book*). Still 16 colours (the config says E). | Small if Pools of Darkness and Gateway are in ours by then; medium if not. |
| The character on disk | Split in two files, .GAM (216 bytes) and .WIZ (220), with .JNK for items (63-byte items, as Curse) and .EFF for effects. Abilities are stored in pairs. | Small to medium: a new record map; no rebuild to read it from. |
| Paladins | A new class: lawful good, immune to disease, turns undead as a cleric two levels lower, Protection from Evil 10' always on, heals 2 HP a level once a day, Cure Disease by the week, cleric spells from level 9. | Small: Curse and Silver Blades have paladins. |
| Rangers | Druid spells from level 8, mage spells from 9; never use scrolls. | Small to medium: the druid list (Pools of Darkness has it, *memory*). |
| Higher levels | Limits rise to about 14 for most classes, thieves 18 (the Journal's table; the OCR is poor there: reread from the PDF). Spells to match. | Small: tables, if the spells exist from Pools of Darkness. |
| The Champions import | LOAD SAVED GAME, then CHAMPIONS (preferred), or ADD CHARACTER with ADD FROM WHERE: DEATH / CHAMPIONS. A party brought over before finishing Champions "may lose some items". | Medium: as the Curse import was for Silver Blades (a day there). |
| Undead | The game is full of them; new kinds (undead beast, dragon, roc); death knights that can't be turned, reflect magic, gate in monsters, cause fear and cast a great fireball once a day. | Medium, Combat lane. |
| Services | Temples are free. A bank at Gargath Outpost stores money and (on some systems) items. | Small. |
| Copy protection | The same word question at the start. | Small: as Champions. |

**Overall: small to medium**, on the condition that the Pools of Darkness generation is done first.

### 1c. The Dark Queen of Krynn (1992)

**The same.** Still a Borland Pascal program (*files*: the runtime's strings in DQK.EXE), so the same family, not a
rewrite. The scripts are stored unpacked and begin with the same five entry jumps at 0x8000 (*files*: 47 script
blocks in ECL.GLB), so the script machine is ours with a later opcode table (**open**: which one; try Pools of
Darkness' first). ITEMS.DAT is 2,048 bytes, as Pools of Darkness' and Treasures' ITEMS (*files*). The rules carry
over: moons, robes, gods, knights, kender, the seven races, paladins, the one-row combat menu (*book*).

**New or different.**

| Feature | What the files and books say | Size |
|---|---|---|
| The container | No DAX. Everything is in "HLIB" libraries: .GLB for data (scripts, maps, monsters, sounds) and .TLB for pictures, some nested (a library of libraries). The form is simple: a count, a table of offsets, then an id list (*files*: read with ten lines of Python). | Small for the container itself. |
| Pictures | 256 colours. Every picture file is new: walls, backdrops, big pictures, sprites, combat tiles and bodies, the frame, the font (GAME.FON), the title and the finale. | **Large**: the biggest single item. Pools of Darkness' and Treasures' VGA work helps with the drawing side only. |
| Maps | GEO.GLB's 20 blocks vary from 408 to 3,144 bytes (*files*): not the fixed-size map of the earlier games. | Medium: a new reader. |
| Monsters | MONCHA.GLB: 98 short records of 90-324 bytes with the name inside (*files*): a new, compact form. | Medium. |
| The save | One file a slot, SAVGAMA.QSV (7,965 bytes), with the whole party inside; a vault file beside it (*files*). | Medium. |
| The Death Knights import | LOAD SAVED GAME, then DKK, or ADD CHARACTER from DKK (*book*). | Medium. |
| Levels and spells | The Journal's limit table says only "Max" for humans and for elf clerics, rangers and mages. Its spell tables run to **level 29** for clerics and mages; knights' and others' XP tables end with "each level after 18th requires 500,000 XP". Mage spells to 9th level (Meteor Swarm, Power Word Kill), cleric to 7th (*book*). The real cap is a number in the program: **open**. | Medium: Pools of Darkness brings the high spells. |
| Sound | XMI music with drivers for AdLib, Roland, Tandy and the PC speaker; a .VOC of sound effects (*files*). | Medium if we play music at all (ours has not started Silver Blades' SOUND.DAX). A decision, not a blocker. |
| Interface | Mouse throughout; LOAD in the camp menu; a bank that stores items (VIEW TAKE POOL MONEY ITEMS); new knights start with +2 gear (the party doc). | Small to medium. |
| Copy protection | The same word question ("do not count section headings"). | Small. |

**Overall: large.** More than Curse needed. Closer to a small Pool: new readers for almost every file, with the
rules already in place.

## 2. Data formats

| | Champions | Death Knights | Dark Queen |
|---|---|---|---|
| Program | START.EXE + GAME.OVR (269 KB) | START.EXE + GAME.OVR (252 KB) | DQK.EXE (450 KB), no overlay |
| Container | DAX: ours reads it | DAX: ours reads it | HLIB (.GLB, .TLB): **new reader** |
| Scripts | ECL1-3, Curse's table: ours reads them | ECL1-3, Pools of Darkness' table: ours reads them | ECL.GLB, 47 blocks, unpacked: likely ours with a later table |
| Maps | GEO1-3, WALLDEF1-3, by disk, as Silver Blades | GEO1-3, WALLDEF1-5, BACK1-5, SKYGRND | GEO.GLB: **new reader** |
| Character | .SAV 409 bytes (Curse 422, Silver Blades 439); .STF items of 63 bytes (Curse's size); .SFX effects of 9 | .GAM 216 + .WIZ 220; .JNK items of 63; .EFF effects of 9 | inside the .QSV: **new** |
| Saved game | SAVGAMA.DAT, 5,469 bytes: Silver Blades' size exactly | SAVGAMA.PTY (2,913; Pools of Darkness' is 1,364) + VAULTA.DAT | SAVGAMA.QSV (7,965) + VAULTA.DAT |
| Monsters | MON1-3 CHA/SPC/ITM by disk (as Curse) | MON1 CHA/SPC/ITM (as Silver Blades) + MON1WIZ | MONCHA.GLB: **new reader** |
| Items | ITEMS (2,050, as Curse and Silver Blades), ITEM1-3 | ITEMS (2,050), ITEM0 | ITEMS.DAT (2,048), ITEM.DAT |
| Pictures | PIC, BIGPIC, SPRIT, CPIC 1-3, HEAD2-3, BODY2-3, TITLE, 8X8D1-3: EGA, as Curse | PIC1-7, BIGPIC, SPRIT, CPIC1, TITLE, 8X8D1-5: EGA | .TLB libraries, 256 colours: **new readers** |
| Combat tiles | DUNGCOM, WILDCOM, RANDCOM, COMSPR | DUNGCOM, WILDCOM, COMSPR | DUNGCOM.TLB, WILDCOM.TLB, COMSPR.TLB |
| Overland | TILES.DAX + the big pictures (Curse's way) | **open** (no TILES file) | TOPVIEW.TLB and BIGPIC.TLB: **open** |
| Sound | SOUND.DAX, MIDI.DAX | SOUND.DAX (the same size as Champions'), MUSIC.DAX | XMI, .ADV drivers, .VOC |
| Config | KRYNN.CFG, 64 bytes: Silver Blades' size | DKK.CFG, text lines | DQK.CFG |

What this suggests:

- **Champions is Silver Blades' close sibling**, a few months older: the saved game is the same size, the config is
  the same size, the menus match. It keeps some of Curse's ways that Silver Blades dropped (monsters by disk, HEAD and
  BODY files, RANDCOM, the overland). New for it: a `record.json` for the 409-byte character (from the saves and
  DOSBox), CURSOR.DAX and MIDI.DAX (small or not needed). **No new reader is expected.**
- **Death Knights sits with Gateway and Pools of Darkness.** New for it: the two-file character record, the .PTY
  layout, MON1WIZ (likely the monsters' spell half, as .WIZ is the characters': **open**). No new container or
  picture reader is expected.
- **Dark Queen needs new readers for the container, every picture kind, the maps, the monsters and the save.** The
  scripts and the item table look like ours.
- *memory*, to confirm: the HLIB libraries are the form Unlimited Adventures uses. If so, Dark Queen's readers are
  also the first step of the modules stage that CLAUDE.md puts last.

**Reference code.** Talonius' rebuilds cover Pool, Curse, Silver Blades and Pools of Darkness: **none of the Krynn
games.** For Champions, the Silver Blades rebuild is the nearest reading (same generation); for Death Knights, the
Pools of Darkness one. They tell us how the shared parts work, not the Krynn rules. Those come from the books, from
GAME.OVR read in our own lab, and from DOSBox. Same rule as ever: read, copy nothing, check in DOSBox.

## 3. Order of work

**Release order: Champions, Death Knights, Dark Queen.** The party is carried through, each import needs the game
before it, and each game's engine is the base of the next.

The method is the one that worked for Curse and Silver Blades. For each game:

1. **A changes doc first** (`docs/champions-changes.md` and so on, in the form of `docs/silver-blades-changes.md`):
   files, the character record, the save and the import, the script machine, the rules, each line tagged. Research
   only, one or two runs. Champions' can be written now: it needs nothing from the lanes.
2. **The Player plays the original** in DOSBox with Jeremy's party (`docs/strategy/krynn-party.md`), ahead of the
   engine work, as Gateway now. It gives the saves the checks start from, the strategy file, the fight notes, and
   the answers to the party doc's open questions (the XP each game gives, the levels at each finale). It does the
   two transfers in the real games, which shows what each import keeps.
3. **The engine work, main path first**: the game's `content/<id>/` pack and `game.json`, the record map, a new
   game's start, the first town, then on along the Player's route. The original in DOSBox beside ours at every step.
4. **Differential checks** sealed as each stretch lands, in the game's own group under `~/gbr/checks`, run by the
   push gate as now.
5. **A test build** when the main path's first stretch plays; Jeremy plays it; his notes come back as items.
6. **Sign-off** when he has finished the game in ours. The next game's research and Player run start before that.

Where the lanes sit:

- **Player:** Champions in the original as soon as Treasures is done; then Death Knights; then Dark Queen. Its tools
  (fight.py and the rest) will need each game's screens: the Coach's work, as for Treasures now.
- **Main:** the pack, the record, the save, the import, the scripts, the outposts.
- **Combat:** the moons' effect on spells, robes, gods, knights, the kender taunt, draconian deaths, dragon fear;
  then Death Knights' undead and paladins.
- **A side lane, early:** Dark Queen's readers (the HLIB container, the 256-colour pictures, the maps, the monsters).
  They depend on nothing else and are the trilogy's longest job. Started while Champions is built, they take Dark
  Queen's slow case down by days.
- **Guide and Strategist:** `docs/strategy/krynn.md` (one file for the three, as savage-frontier.md) and the set
  fights' plans, moon timing included.

Before Death Knights starts, **Pools of Darkness' generation must be in ours** (its script table, the .PTY save, the
one-row combat menu). If Krynn were to start before Pools of Darkness and the Savage Frontier are done, do Champions
only: it needs nothing from them.

## 4. Estimate

Working days from the first research run to a test build, with the lanes we run now. Sign-off comes later and
depends on Jeremy's playing (Curse: test build 5 Dec, beaten 16 Dec).

| Game | Likely | Slow case | Scaled from |
|---|---|---|---|
| Champions | **5 days** | 9 days | Silver Blades (3-4 days) for the files and menus, which are its sibling's; plus 1-2 days for the Krynn rules, which have no rebuild to read. That lands on Curse's 5.5 days. Slow: the rules must be dug out of GAME.OVR one by one. |
| Death Knights | **4 days** | 7 days | Silver Blades (3-4 days): a variation on a game we have, with an import. Slow: the two-file record and the .PTY save take longer without a rebuild, or Pools of Darkness' generation isn't finished. |
| Dark Queen | **10 days** | 19 days | About twice Curse (5.5 days): the rules are in place, but every reader but the scripts' is new. Slow: Pool's 19 days, the one time we built the readers from nothing. Readers started early in a side lane pull this toward 7. |
| **All three** | **19 days** | **35 days** | |

In lane runs, at Curse's rate (77 runs in 5.5 days, 14 a day): about 70 for Champions, 55 for Death Knights, 140 for
Dark Queen. Usage in weekly-window points is the Lead's to rank; the plan adds no new kind of run.

Not in these numbers: the Player's time in the originals (it runs beside the engine work, not before it), and
music for any of the three.

## 5. Risks and open questions

**The party doc's four open questions, as far as the books settle them.**

1. *Dark Queen's real top level.* Not in the book as a number. The tables run to level 29 (clerics, mages), and past
   18 for the fighting classes at 500,000 XP a level. The cap itself is in DQK.EXE: **open**, a first-day item of
   Dark Queen's changes doc.
2. *The XP each game offers.* Not in the books. Champions stops at about level 8, Death Knights at about 14 (thieves
   18), by their limit tables. The totals come from the Player's runs.
3. *What each import keeps.* The books give the two ways in (load the old save; add the characters) and one hint:
   leaving Champions unfinished "may" cost items, so a finished party keeps at least some. Dark Queen's book says
   nothing on items or money. **Open**: the Player's two transfers settle it. Finish each game before moving the party.
4. *The NPCs who join.* From the Clue Books, not a full list: in Champions, kender and knight NPCs join for a stretch
   and leave with Caramon, the ones picked up at Throtl leave, and one woman joins after an ambush and rejoins later (her name is unclear in the OCR). In Death Knights: a rescued prisoner, a princess, a
   copper dragon who asks to join, Maya, Lenore (briefly), a woman pursued by knights. In Dark Queen: Selias, a dwarf
   ally, a guide who rejoins. The Strategist's file should list them with their classes from the Player's saves.

**Corrections to what was expected.** Minotaurs and draconians are monsters only. Black Robes are NPCs only. Paladins
arrive in Death Knights, not Champions. "The Dark Queen's later engine" is two steps: Death Knights moves to Pools of
Darkness' generation; Dark Queen then changes the files, not the program family.

**Risks.**

- **No rebuild for any Krynn game.** Curse's and Silver Blades' pace leaned on Talonius' code. *Recommendation:* the
  Lead checks github.com/talonius for new releases before the work starts; without one, read the sibling rebuilds for
  the shared parts and budget the slow case for the Krynn rules.
- **Dark Queen's pictures.** The largest unknown. *Recommendation:* the side lane above, started early, with one
  picture of each kind shown to Jeremy beside DOSBox before the rest is built.
- **Godot and the .GLB files.** Dark Queen's data files end in .GLB, which Godot takes for 3-D models: three
  `.GLB.import` files already sit in the game's folder on D: (the folder is inside the project there). They are not
  game data and not ours to commit. *Recommendation:* a `.gdignore` in each game folder inside a project, and the
  launcher's reader opens them as plain files; the gate's `git status` check stays as it is.
- **The moons' clock.** The cycle lengths and how the game's time drives them aren't in the books. A wrong clock
  shows in every mage's spell count. *Recommendation:* an early differential check on the moon cells across a long
  rest, before any spell work.
- **The save folders.** The GOG copies ship sample saves for all three (Champions and Death Knights: six
  characters; Dark Queen: one .QSV). Good first test data; never committed.

**Questions for Jeremy** (each ready to answer).

1. **The copy-protection word at the start: ask it or skip it?** The original asks for a word from the books in all
   three. Ours asks nothing at Curse's code wheel. *Recommendation:* skip it, and list it in known-differences.
2. **Start Krynn's research before the Savage Frontier is done?** Champions' changes doc and the Dark Queen readers
   cost the main lanes nothing. *Recommendation:* yes: one research run for Champions now, and the side lane for
   Dark Queen's readers when a lane is free.
3. **One test build a game, or the trilogy at once?** *Recommendation:* one a game, as Curse and Silver Blades: you
   carry the same party forward, and each import is tested by your own save.
4. **Music.** Champions and Death Knights have music files; Dark Queen has a full score. Ours plays none yet.
   *Recommendation:* leave it out of all three test builds, and decide on music once for the whole library after
   Krynn.
5. **Dark Queen in 256 colours only?** If the original also has a 16-colour mode (**open**, *memory*),
   *recommendation:* 256 only: it is what every player of the GOG copy sees.
