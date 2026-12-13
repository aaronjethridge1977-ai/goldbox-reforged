# The Player's readiness notes

The Coach writes one before each Player run, newest first: the slots, the plan against the primer's section 9, the
buffs timed for the walk, the gear. The Player reads it at the run's start; the tools are in
`~/gbr/player_lab/shared/` (README there).

## Before Player 168 (Pools; Coach 3, 2026-12-13 08:10)

**The tools (if `player_lab/coach3/install.sh` has run: the board's Coach line says so).** Call the shared `rest.py`
directly, no wrapper: Player 163's three Pools fixes are in `camp.py` (a loadout line with a ';' splits on ';'; KEEP
on leaving the grimoire; Pools' free-slot line), and `rest.py` no longer waits 300 s and reports 'broken' after every
Pools FIX and REST (each rest call: ~20-40 s instead of ~325). A `rests.json` from Players 164-165 holds false breaks:
start a fresh `--state` file. `rest.py --reload SLOT` now boots Pools. `door.py learn` finds spells past the CAST
page's first screen; Pools ids added: GLOBE OF INVULNERABILITY 57, PROTECTION EVIL, 10' RADIUS 45 (on the caster
only: `door.py check` should name the caster's buff, not each member's).

**Rests (*code*, to confirm):** a rest shorter than the area's check period makes no roll (`restmap.py ECL1.DAX
<block> --set VAR=VAL` with the save's quest values: `opx.g().mem.ecl(0xVAR, 1)`). Overland: under 480 min; the Keep
before [0123] = 1: under 450 min. When the queue needs longer, two shorter rests. Note it in the ledger's rest row.

**KPI 7:** at each new Cluebook page, `ledger.py start LEDGER page:N`, so the hours split by page.

## Before the first Pools of Darkness run (Coach 2, 2026-12-12 17:20)

**Blocker first:** `tools/original_player/orig.py` has no Pools of Darkness entry (GAMES: pool, curse, silver). The
Player's tools and the shared ones (`opx.py`, `walk.py`, `rest.py`, `door.py`) read every address through it: the
Pools entry (START's NextRand, the data segment, the party list, the record's offsets, the square) comes first, by the
Player or main (board, coach → Lead). Everything below assumes it.

**The party** (`docs/strategy/pools-of-darkness.md` section 1, decided): GARRET, KELVAN, NESSA, TOMAS, ALWYN from
Player 162's final save (`p2start/p162e_16_ending`) and a new human fighter made in Pools carrying DURGIN's Scimitar
+5, Plate Mail +4, Girdle of Giant Strength, Periapt of Health and Stone of Good Luck. VALA can't come (an NPC).
Six members: Pools' Vala's join (block 37) can't hit the eight-member quirk.

**Slots (findings A, B).**
1. Write the stretch's loadout file before the first rest (`NAME: SPELL xN, ...`; one per stretch; the primer's
   section 2 and 9 choose it). Every slot named: `door.py check ... --grimoire` lists free slots the file leaves
   empty (Silver Blades' TOMAS had a 2nd-level slot no list ever filled).
2. **Keep Knock on NESSA** (section 1: the locked doors, the Iron Medallion's chest, Myth Drannor's wall).
3. **Where to rest:** `restmap.py "<Pools>/ECL1.DAX" <block> --squares` lists the quiet squares (Phlan: 12-13,11-13 only;
   everywhere else in Phlan a guard refuses or a wanderer breaks it); confirm at the first rest that the map matches.
4. The import may arrive with empty or different lists: the first camp is `rest.py <file> --full` (one call: FIX, fill,
   REST at the game's own time, read back). Never `R D A R` (a day added): rest only the time the slots need.

**The first camp, once:** learn Pools' buff effect ids (they may differ from Silver Blades'): `door.py learn TOMAS
"BLESS"`, then PRAYER, PROTECTION FROM EVIL, RESIST FIRE, RESIST COLD (TOMAS); HASTE, MIRROR IMAGE, FIRE SHIELD, the
two GLOBES (NESSA). A dozen casts, then one more full rest. After that `door.py check --buffs` names them.

**Buffs timed for the walk (finding C).** Silver Blades' durations, read from memory in the lab: **Bless 6 min**,
Prayer 15, Haste 18, the Globes 15, Protection from Evil 45, Resist Fire and Cold 150. A step is a minute, ten with
SEARCH on. So: Bless, Prayer, Haste and the Globes on the doorstep (SEARCH off), the long ones in camp;
`door.py check <file> --steps N --buffs "..." --plan "$PLAN"` before every set fight's door, and fix what it lists.

**The plan against the primer's section 9.** Before a set fight's first try: the foe sheet from the monster records
(sees invisible, immunities, magic resistance, HP, spells: the Lead's 15:11 lesson) and the section-9 row for each foe.
Pools' first stretches (Phlan, then east: section 2) bring the Bane minions (see invisible; resist charm, fear, poison,
death magic) and the drow (Globe; Prayer and protections first; charge the casters). Area spells: FBSAFE 2 or more
(the door check refuses less).

**Gear (finding H).** DURGIN's five pieces to the new fighter before the first fight; the carried wands (Fireballs:
KELVAN, NESSA; Ice Storm: NESSA, DURGIN's goes to the new fighter or NESSA; Lightning, Paralyzation: TOMAS), the Extra
Healing potions, the Necklace of Missiles (ALWYN), the Scroll of Protection from Dragon Breath (NESSA) listed in the
loadout review. Packs were at 16 items: drop the spare Bracers and the dead weight before the first treasure. After
every treasure: the gear check (rec 6).

**How the run waits (finding L).** A job in the background is waited on with `wait.py --pid ... --log ... --until
"..."`: one call per ten minutes, never `sleep; cat`. Walks: `walk.py X Y` (one call; it stops only at an encounter or
a menu it doesn't know).

**The ledger.** One CSV for the run (`ledger.py start`, `add`, `rest`; `rest.py --ledger` writes the rest rows): the
KPI report after the run (`docs/player-kpi.md`) needs it.
