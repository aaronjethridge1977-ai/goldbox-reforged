"""The original Pool of Radiance (or, with OP_GAME=curse, Curse of the Azure Bonds) in DOSBox Staging, driven by program (Player lane).

A session is one DOSBox on its own virtual display (default :97; the main lane uses :99). Unlike the lab's
pl.py it only ever stops its own processes (pids kept in $OP_LAB/run/), so it can run beside the main lane.

Memory is read through /proc/<pid>/mem (ptrace_scope must be 0): START.EXE's NextRand code is found in
DOSBox's emulated memory (as the lab's seed.py does), which gives the program image, its PSP and data segment.

  orig.py start | stop | status
  orig.py boot <save letter>     title -> load -> code wheel -> the save
"""
import os, re, struct, subprocess, sys, time

HERE = os.path.dirname(os.path.abspath(__file__))
LAB = os.environ.get("OP_LAB", os.path.expanduser("~/gbr/player_lab"))
DISPLAY = os.environ.get("OP_DISPLAY", ":97")
os.environ["DISPLAY"] = DISPLAY
RUN = os.path.join(LAB, "run")
DOSBOX = os.path.join(LAB, "dosbox-staging-linux-x86_64-0.83.0-7b400", "dosbox")
sys.path.insert(0, LAB)            # the lab's font.json, wheel.json and keys.py (read-only use)

# Player 90: the game is a setting (OP_GAME=pool, the default, or curse); everything per game lives here and in
# hooks.py's HOOKS; the rest of the tools stay game-neutral. Curse's numbers: its START.EXE is EXEPACKed, unpacked
# by main's lab (re/curse/start.img, copied to $OP_LAB/re/curse_start.img); NextRand, the data segment and RandSeed
# as main's seed.py (chat 166).
GAMES = {
    "pool": dict(dir=os.path.join(LAB, "root", "POOLRAD"), conf="por.conf", img="start.img",
                 code="a128448b1e2a448bc82ef7264512", code_off=0xC18F, ds_seg=0xC7C, seed=0x4428, ecl=0x49D2,
                 ecl_base=0x4900, party=0x5D96, selected=0x5D92, pos=0x6AAD, block=0x84DC,
                 rec=dict(size=0x120, hp=0x11B, hpmax=0x32, levels=0x96, status=0x10C, next=0x104, items=0xC8,
                          memorized=0x17, nmemorized=21, known=0x33, drained=0x74, abil=0x10, abil_step=1,
                          coins=0x88, fx=0x7F, cl=0x96, mu=0x9B, fi=(0x98, 0x99, 0x9A), fp=0x6C, lvhi=0x73, race=0x2E,
                          thac0=0x110, ac=0x111, att=0xA1, dice=(0xA3, 0xA5, 0xA7),
                          load=0x102, mvbase=0x72, str=0x10, strx=0x16, itm=".ITM"),
                 # the fight (Player 30-63): the figures' far pointers (n 1-based at + 4n), their cells (x, y at
                 # + 4(n - 1)), the combat map's far pointer (+7: 50 x 25 ground ids), the aim list's count and entries,
                 # the aimed entry, the ground table (4 bytes an id), the loot's item list, the spell table's size
                 fight=dict(figs=0x65B9, cells=0x5F2B, arena=0x6716, tcount=0x671A, tlist=0x671B, aimed=0xBEFD,
                            ground=0x2744, loot=0x6810, nspells=56, clouds=(30, 66))),
    "curse": dict(dir=os.path.join(LAB, "coabroot"), saves=os.path.join(LAB, "coabroot", "SAVE"),
                  conf="coab.conf", img="curse_start.img",
                  code="a1f0478b1ef2478bc82ef726", code_off=0xA5A9, ds_seg=0xABE, seed=0x47F0,
                  # Player 90 (DOSBox, Tilverton's inn, save A): the scripts' variables 0x4B00-0x4EFF are words in the
                  # far buffer [DS:0x4FB2] (the 3D map's id at 0x4BC5 = 1, the square 0x4BF0 / 0x4BF1 = 7, 13), the
                  # current script id DS:0x8B78 (1), the party's list DS:0x6524 (ALWYN's record, next at +0x189, the
                  # .SAV's 422 bytes: max HP +0x78, levels +0x109..+0x110, status +0x195, HP +0x1A4; DS:0x6520 is the
                  # selected member: both ALWYN at the start, TOMAS / ALWYN once TOMAS was lit in camp), the square and
                  # facing DS:0x7229 (7, 13, 2 = E; 0 after a turn to N). Found by the code that reads them (les
                  # di,[4FB2] ... es:[di+0x1CC], VIEW_3D; mov al,[8B78] ... zone0 PREV_SCRIPT) and by the bytes.
                  ecl=0x4FB2, ecl_base=0x4B00, party=0x6524, selected=0x6520, pos=0x7229, block=0x8B78, geo=0x4BC5,
                  # the record's fields as Talonius' TCreature lays them out (offsets counted, checked on ALWYN's
                  # bytes: 300 pp at +0x103, XP 178,405 at +0x127, AC 10 as 50 at +0x124, female at +0x119);
                  # abilities in (permanent, current) pairs: abil_step 2 from +0x11 reads the current ones
                  rec=dict(size=0x1A6, hp=0x1A4, hpmax=0x78, levels=0x109, status=0x195, next=0x189, items=0x14D,
                           memorized=0x1E, nmemorized=84, known=0x79, drained=0xE7, abil=0x11, abil_step=2,
                           coins=0xFB, fx=0xF2, cl=0x109, mu=0x10E, fi=(0x10B, 0x10C, 0x10D), fp=0xDE, lvhi=0xE5,
                           race=0x74, thac0=0x199, ac=0x19A, att=0x11C, dice=(0x11E, 0x120, 0x122),
                           # Player 92 (the ledger; p92c2_g4b_memorized): the load word +0x187 (GARRET 742, DURGIN
                           # 804, FAELAR 809: their sheets' ENCUMBRANCE), the base movement +0xE4 (12: Pool's +0x72
                           # beside its highest level +0x73, as Curse's +0xE5), STR +0x11 and its percentile +0x1D
                           # (GARRET 18/00, FAELAR 18/27: the sheets), the items in CHRDAT<x><n>.SWG (Pool's 63-byte
                           # records: Banded Mail +1's plus at 50, readied 52, weight 300 at 55, price 3000 at 58)
                           load=0x187, mvbase=0xE4, str=0x11, strx=0x1D, itm=".SWG"),
                  # Player 91: the fight's cells, found in Curse's GAME.OVR by the code that reads them, matched to
                  # Pool's (the same instruction forms, the same counts: les/mov di,[di+0x6D4F] 7 + 22 times = Pool's
                  # 0x65B9; les di,[0x6EAC] 116 = Pool's 0x6716; mov al,[0x6EB0] 16 = Pool's [0x671A] 15; the ground
                  # table read by shl di,2 / mov al,[di+0x26A4] 18 = Pool's 0x2744 11; les di,[0x6FA6] 14 = Pool's
                  # 0x6810 14); the order between them is Talonius' GDVars (arenaSlots, ..., combatCreatures,
                  # downedCharacters, downedCount, combatArena, targetCount, targetList; ..., treasureItems), the
                  # same gaps as Pool's. Pool's aimed entry 0xBEFD has no Curse match: None (the panel decides).
                  # 100 spells in START.EXE's table (Bless first, 41 bytes a name; the ranges after them)
                  fight=dict(figs=0x6D4F, cells=0x66C1, arena=0x6EAC, tcount=0x6EB0, tlist=0x6EB1, aimed=None,
                             ground=0x26A4, loot=0x6FA6, nspells=100, clouds=(28, 30)),
                  list_row0=1),
    # Player 130: Silver Blades (GOG; its START.EXE is EXEPACKed, unpacked by the lab's unexepack.py to
    # $OP_LAB/re/silver_start.img): NextRand at image 0xD2FE (Curse's bytes with RandSeed DS:0x599C), the data
    # segment 0x0DE2 (System init at image 0xC5D0: mov dx,0DE2 / mov ds,dx / mov [5996],es, PrefixSeg 6 below
    # RandSeed as Curse's 0x47EA / 0x47F0). The rest is filled in as it is found in DOSBox (see README, Player 130).
    "silver": dict(dir=os.path.join(LAB, "sbroot"), saves=os.path.join(LAB, "sbroot", "SAVE"),
                   conf="sb.conf", img="silver_start.img",
                   code="a19c598b1e9e598bc82ef726", code_off=0xD2FE, ds_seg=0xDE2, seed=0x599C,
                   # Player 130 (DOSBox, party A imported, New Verdigris' mayor's house 3,3): the four script banks are
                   # far pointers DS:0x67C6 (the global bank 0x4B00-0x4EFF, words: the 3D map's id 0x4BC5 = 16, GEO1
                   # block 16, the town), 0x67CA (the area bank 0x7C00-), 0x67CE (0x7A00-), 0x67D2 (the script code:
                   # ECL1 block 16 seen there) in the rebuild's order (read only); the selected member DS:0x7D38 and
                   # the party's list DS:0x7D3C (GARRET's record, next at +0x19D: the list walked in party A's order;
                   # the camp's Down moved 0x7D38 to DURGIN, 0x7D3C stayed), the square and facing DS:0x89D7 (3, 3, 4 =
                   # S; 2 after MOVE, Left); the script id DS:0xA4C2 (16; its code: five reads, three writes, as
                   # Curse's 0x8B78's five and two; to be seen changing at the first area change)
                   ecl=0x67C6, ecl_base=0x4B00, party=0x7D3C, selected=0x7D38, pos=0x89D7, block=0xA4C2, geo=0x4BC5,
                   # the record (439 bytes, as the .SAV and the import's .WHO; the rebuild's record, offsets counted and
                   # checked on GARRET's bytes: STR (18, 18) and 100 at +0x1C/+0x1D, max HP 90 at +0x70, fighter 9 at
                   # +0x113, XP 408,380 at +0x12C after the mayor's 2,500 + 10%, AC 10 as 50 at +0x129 / +0x1AB, HP +0x1B5)
                   rec=dict(size=0x1B7, hp=0x1B5, hpmax=0x70, levels=0x111, status=0x1A6, next=0x19D, items=0x161,
                            memorized=0x1E, nmemorized=75, known=0x71, drained=0xF0, abil=0x11, abil_step=2,
                            coins=0x103, fx=0xFB, cl=0x111, mu=0x116, fi=(0x113, 0x114, 0x115), fp=0xE7, lvhi=0xEE,
                            race=0x6B, thac0=0x1AA, ac=0x1AB, att=0x1AD, dice=(0x1AF, 0x1B1, 0x1B3),
                            load=0x19B, mvbase=0xED, str=0x11, strx=0x1D, itm=".STF"),
                   # Player 131: the fight's cells, found in Silver Blades' GAME.OVR by the instruction forms Player 91
                   # matched in Curse (lab p131/scanovr.py): les di,[0x86CE] 132 times with mov al,[0x86D2] 18 (Curse
                   # 0x6EAC 116 / 0x6EB0 16): arenaPtr, targetCount, targets after it; les di,[di+0x8571] 8 (the
                   # creatures[] table, 1-based: creatures[1] at 0x8575), 349 bytes before the arena as in Curse; the
                   # arenaLoc table read by shl di,2 / mov al,[di+0x7EDF..0x7EE2] (x of figure 1 at 0x7EE3); the loot
                   # (treasureItems) les di,[0x87C8] 15, at arena+0xFA as Curse's 0x6FA6, vaultCur 0x87CE after the two
                   # teamCount bytes; the ground table shl di,2 / mov al,[di+0x1A9E] 8 (Curse 0x26A4 8). The order is
                   # Talonius' Silver Blades GDVars (arenaLoc, gridX, gridY, creatureIndexGrid 25 x 50, creatures,
                   # downed, downedCount, arenaPtr, targetCount, targets; treasureMoney, treasureItems), the sizes
                   # adding up (read only). Seen in DOSBox: the ground table's 4-byte entries equal the rebuild's
                   # terrainInfo (1: 255,1,2,0 ... 12); the rest at the first fight and treasure (README Player 131).
                   # 117 spell names of 35 bytes (String[34]) in START.EXE, then the 16-byte range records as Curse's;
                   # clouds: terrain 29 (Stinking Cloud), 27 (Cloudkill) (Talonius' Silver CbtMap.ProbeDirection); a spell's
                   # range is base + (per level x level) div 4 (its CalcSpellRange; Curse's per level is a quarter of it)
                   fight=dict(figs=0x8571, cells=0x7EE3, arena=0x86CE, tcount=0x86D2, tlist=0x86D3, aimed=None,
                              ground=0x1A9E, loot=0x87C8, nspells=117, spell_stride=35, range_div=4,
                              clouds=(29, 27)),
                   list_row0=1),
    # Player 163: Pools of Darkness (GOG 1.1; START.BAT runs STARTUP.EXE, then CONTROL.EXE, which runs GAME.EXE:
    # the game is GAME.EXE, EXEPACKed, unpacked by the lab's unexepack.py to $OP_LAB/re/pools_game.img). NextRand at
    # image 0x9836 (Silver Blades' bytes with RandSeed DS:0x7DD8); the data segment 0x09E7 (System init at image
    # 0x8250: mov dx,09E7 / mov ds,dx / mov [7DD2],es, PrefixSeg 6 below RandSeed as Silver Blades'). The record is
    # the .SAV's 510 bytes; offsets counted from the rebuild's record (read only) and checked on the party's bytes in
    # DOSBox (README, Player 163); the DS addresses found in DOSBox the same way as Silver Blades'.
    "pools": dict(dir=os.path.join(LAB, "pdroot"), saves=os.path.join(LAB, "pdroot", "SAVE"),
                  conf="pd.conf", img="pools_game.img",
                  code="a1d87d8b1eda7d8bc82ef726", code_off=0x9836, ds_seg=0x9E7, seed=0x7DD8,
                  # Found in DOSBox (the party imported, then walking in Phlan): the party's list DS:0x9CF2 (KELVAN's
                  # record, next at +0x1E3), the selected member DS:0x9CEE (before it, as Silver Blades'); the square
                  # and facing DS:0xA9F3 (3, 6, 6 = W; 4 after a turn Left); the script id DS:0xC580 (16 in Phlan;
                  # found by the script loader's two constant stores, 4 and 16, in GAME.OVR); the scripts' global bank
                  # is BYTES, not words: the far pointer DS:0x87F8 (the rebuild's VM bank record, 22 bytes before the
                  # demo flag DS:0x880E that GetKey tests), a script address A is byte A - 1 (main's decoded ECL1 16:
                  # [0011] the speed 3 at byte 0x10, [0016] the area script 16 at byte 0x15); the 3D map's id is
                  # address 0x13 (16 in Phlan, GEO1 block 16)
                  ecl=0x87F8, ecl_base=1, ecl_stride=1, party=0x9CF2, selected=0x9CEE, pos=0xA9F3, block=0xC580,
                  geo=0x13,
                  rec=dict(size=0x1FE, hp=0x1FC, hpmax=0xB2, levels=0x151, status=0x1ED, next=0x1E3, items=0x1A7,
                           memorized=0x1E, nmemorized=141, known=0xB3, drained=0x15F, abil=0x11, abil_step=2,
                           coins=0x14B, ncoins=3, fx=0x143, cl=0x151, mu=0x156, fi=(0x153, 0x154, 0x155), fp=0x131,
                           lvhi=0x130, race=0xAD, thac0=0x1F1, ac=0x1F2, att=0x1F4, dice=(0x1F6, 0x1F8, 0x1FA),
                           load=0x1E1, mvbase=0x137, str=0x11, strx=0x1C, xp=0x172, itm=".THG", fxf=".EFX",
                           # Player 288: the figure's side in a fight (0 the party's, 1 the hostiles'), two
                           # after status (format from the Pools rebuild's record, read only; checked live in Treasures)
                           side=0x1EF),
                  # Player 164: the fight's cells, found in Pools' GAME.OVR by Player 131's instruction forms
                  # (p131/scanovr.py): les di,[0xA6E0] 132 times with mov al,[0xA6E4] 17 (Silver 0x86CE 132 / 18):
                  # arenaPtr, then the target count and list; les di,[di+0xA583] 6 (the creatures table, 1-based),
                  # 349 bytes before the arena as in Silver; the cells read by shl di,2 / mov al,[di+0x9EF1..0x9EF4]
                  # (x of figure 1 at 0x9EF5); the ground table shl di,2 / mov al,[di+0x3EBA] 8 (Silver 0x1A9E 8);
                  # the loot les di,[0xA7CA] 16 (Silver 0x87C8 15; arena + 0xEA: Pools' money pool is longer). The order
                  # is the Pools rebuild's GDVars (read only); clouds: terrain 29 (Stinking Cloud), 28 (Cloudkill)
                  # (its C_Terr). The 126 spell names, 35 bytes each (String[34]), at image 0xF260 in GAME.EXE.
                  # Seen in DOSBox (the first fight, 8 wights and a vampire thief W of Hulburg): the six members and nine
                  # foes with names, HP, AC and cells, the aim count 15, the loot's Short Sword +2 read at 0xA7CA; the
                  # table runs on into an earlier fight's records (status 9: skip them). The ground table not yet checked.
                  fight=dict(figs=0xA583, cells=0x9EF5, arena=0xA6E0, tcount=0xA6E4, tlist=0xA6E5, aimed=None,
                             ground=0x3EBA, loot=0xA7CA, nspells=126, spell_stride=35, range_div=4, clouds=(29, 28)),
                  list_row0=1),
    # Player 237: Gateway to the Savage Frontier (GO.BAT runs GAME.EXE, EXEPACKed, unpacked by the lab's
    # unexepack.py to $OP_LAB/re/gateway_game.img; the Lead's prep, $OP_LAB/gateway_prep.md): NextRand at image
    # 0x463D (Silver Blades' bytes with RandSeed DS:0x5458), the data segment 0x04C7 (System init at image 0x3430,
    # PrefixSeg 0x5452). No reconstruction exists for this engine: the rest is found in DOSBox (README, Player 237).
    "gateway": dict(dir=os.path.join(LAB, "gwroot"), saves=os.path.join(LAB, "gwroot", "SAVE"),
                    conf="gw.conf", img="gateway_game.img",
                    code="a158548b1e5a548bc82ef726", code_off=0x463D, ds_seg=0x4C7, seed=0x5458,
                    # Player 237 (DOSBox, the new party at the start menu): the party's list DS:0x77C4 (SIR
                    # CUMFERENCE's record, next at +0x189 as Curse's, the six walked in order), the selected member
                    # DS:0x77C0 (MISSILE TOE, the last modified), the only far pointers to the records in DS. The
                    # record is Curse's 422 bytes, field for field as far as checked (the .SAV and memory: name, STR
                    # 18 and 100 at +0x11/+0x1D, max HP +0x78, HP +0x1A4, XP 3,000 at +0x127, AC 10 as 50 at +0x124)
                    # the square and facing DS:0x8500 (x, y, facing 0/2/4/6 = N/E/S/W as Curse's: (1,10) E -> 2 after a
                    # turn; (0,10) after a step W; no other copy of the square changed, so no word bank as Curse's).
                    # Player 238: the script id DS:0x9E86 (the loader's constant stores, GAME.OVR 0x4832 'c6 06 86 9e
                    # 52', 0x4839 '... 01', 0x1DAF0 '... 63': blocks 82, 1, 99 of ECL2/ECL5; 1 in Yartar); the scripts'
                    # bank Curse's form: words at the far pointer DS:0x5D68 from 0x4B00 (the first of four: 2 KB,
                    # 2 KB, 1 KB, then the block's code at DS:0x5D74, ECL2 block 1's bytes from its third, seen); the
                    # 3D map's id the bank's 0x4BC5 (1 in Yartar: GEO2 block 1 in memory, seen).
                    # Player 239: the fight's tables, found in GAME.OVR by Player 131's instruction forms
                    # (p131/scanovr.py): les di,[0x814E] 132 times with mov al,[0x8152] 16 (Silver 0x86CE 132 / 18):
                    # arenaPtr, then the target count and list; les di,[di+0x7FF0] 8 (the creatures table, 1-based;
                    # Silver 0x8571 8); the cells read by shl di,2 / mov al,[di+0x795E/F, 0x7961] 12/12/8 (x of figure
                    # 1 at 0x7962: 0x68E below the figures, as Curse's and Silver's); the ground table shl di,2 / mov
                    # al,[di+0x31AC] 8 (Silver 0x1A9E 8); the loot les di,[0x8248] 15 (arena + 0xFA, as Curse's and
                    # Silver's). The spells: 100 names of 41 bytes from 'Bless' at image 0x7FDA (Curse's form, empty
                    # slots included), the 16-byte range records after them. Clouds Curse's (unchecked).
                    fight=dict(figs=0x7FF0, cells=0x7962, arena=0x814E, tcount=0x8152, tlist=0x8153, aimed=None,
                               ground=0x31AC, loot=0x8248, nspells=100, clouds=(28, 30)),
                    ecl=0x5D68, ecl_base=0x4B00, block=0x9E86, geo=0x4BC5,
                    party=0x77C4, selected=0x77C0, pos=0x8500,
                    list_row0=1),
    # Player 285: Treasures of the Savage Frontier (START.BAT runs STARTUP, then CONTROL, which runs GAME.EXE,
    # EXEPACKed, unpacked by the lab's unexepack.py to $OP_LAB/re/treasures_game.img; the Lead's prep,
    # $OP_LAB/gateway_prep.md): NextRand at image 0xBDA9 (Silver Blades' bytes with RandSeed DS:0x708E), the data
    # segment 0x0C3E (System init at image 0xA770, PrefixSeg 0x7088). Its engine is Pools' rather than Gateway's: the
    # saves are Pools' 510-byte records with .THG/.EFX (the folder's CHRDATA files read with Pools' offsets: HP = max HP,
    # levels, STR and percentile at +0x11/+0x1C), the spell table Pools' byte for byte (126 names of 35 bytes at image
    # 0x10A40, the ranges after them), the font Pools' (8X8D0.DAX block 201, the same bytes: font_treasures.json is
    # font_pools.json). The DS addresses carried from Pools by the code that uses them (lab p285/ts285/xmatch.py: each
    # use of the address in Pools' GAME.EXE/GAME.OVR, its opcode and a 44-byte window matched in Treasures' and the
    # address there voted; Gateway's addresses carried the same way agree): the party 0x930C (66 votes), selected 0x9308
    # (446), the square 0xA0C2 (19), the script id 0xBC76 (10), the scripts' byte bank 0x7E10 (176; 22 below the demo
    # flag 0x7E26, as Pools'), the arena 0x9D24 (119), its target count 0x9D28 (20), the creatures 0x9BC6 (38), the
    # cells 0x9534.. (17; x of figure 1 at 0x9538, 0x68E below the figures), the ground table 0x43F8 (16), the loot
    # 0x9E0E (40; arena + 0xEA as Pools'). To be seen in DOSBox at the first walk and fight (README, Player 285).
    "treasures": dict(dir=os.path.join(LAB, "tsroot"), saves=os.path.join(LAB, "tsroot", "SAVE"),
                      conf="ts.conf", img="treasures_game.img",
                      code="a18e708b1e90708bc82ef726", code_off=0xBDA9, ds_seg=0xC3E, seed=0x708E,
                      ecl=0x7E10, ecl_base=1, ecl_stride=1, party=0x930C, selected=0x9308, pos=0xA0C2,
                      block=0xBC76, geo=0x13,
                      fight=dict(figs=0x9BC6, cells=0x9538, arena=0x9D24, tcount=0x9D28, tlist=0x9D29, aimed=None,
                                 ground=0x43F8, loot=0x9E0E, nspells=126, spell_stride=35, range_div=4,
                                 clouds=(29, 28)),       # Pools' (unchecked)
                      list_row0=1),
    # Player 349: Champions of Krynn (START.EXE, EXEPACKed, unpacked by the lab's unexepack.py to
    # $OP_LAB/re/champions_start.img; GAME.OVR beside it, as Silver Blades'): NextRand at image 0xB628 (Silver Blades'
    # bytes with RandSeed DS:0x43AE), the data segment 0x0BC6 (System init at image 0xA460, PrefixSeg 0x43A8). Its
    # engine is Silver Blades' (main's research, docs/champions-changes.md): the DS addresses carried from Silver Blades
    # by the code that uses them (lab p349/xmatch.py, Player 285's method): the party 0x609A (5 votes), selected
    # 0x6096 (303), the square 0x6D85 (29), the script id 0x8846 (9), the four script banks 0x4B28/2C/30/34 (88, 114,
    # 8, 11), the creatures 0x68D1 (15), the cells 0x623F.. (16; x of figure 1 at 0x6243), the arena 0x6A2E (128),
    # its target count 0x6A32 (13), the ground table 0x1EE4 (15), the loot 0x6B28 (6). Seen in DOSBox: README, Player 349.
    "champions": dict(dir=os.path.join(LAB, "krroot"), saves=os.path.join(LAB, "krroot", "SAVE"),
                      conf="kr.conf", img="champions_start.img",
                      code="a1ae438b1eb0438bc82ef726", code_off=0xB628, ds_seg=0xBC6, seed=0x43AE,
                      ecl=0x4B28, ecl_base=0x4B00, party=0x609A, selected=0x6096, pos=0x6D85, block=0x8846,
                      geo=0x4BC5,
                      # the record: 409 bytes (main's map, champions-changes.md section 2): Silver Blades' fields moved
                      # -14 (HP max, known spells), -24 (from 0xCE), eight class levels at 0xF9 (the knight last), -22
                      # (from 0x109), -30 (from 0x130)
                      rec=dict(size=0x199, hp=0x197, hpmax=0x62, levels=0xF9, status=0x188, next=0x17F, items=0x143,
                               memorized=0x1E, nmemorized=59, known=0x63, drained=0xD8, abil=0x11, abil_step=2,
                               coins=0xEB, fx=0xE3, cl=0xF9, mu=0xFE, fi=(0xFB, 0xFC, 0xFD), fp=0xCF, lvhi=0xD6,
                               race=0x5A, thac0=0x18C, ac=0x18D, att=0x18F, dice=(0x191, 0x193, 0x195),
                               load=0x17D, mvbase=0xD5, str=0x11, strx=0x1D, itm=".STF", kn=0x100),
                      fight=dict(figs=0x68D1, cells=0x6243, arena=0x6A2E, tcount=0x6A32, tlist=0x6A33, aimed=None,
                                 ground=0x1EE4, loot=0x6B28, nspells=117, spell_stride=35, range_div=4,
                                 clouds=(29, 27)),      # Silver Blades' (unchecked)
                      list_row0=1),
    # Player 419: Death Knights of Krynn (START.EXE, EXEPACKed, unpacked by the lab's unexepack.py to
    # $OP_LAB/re/deathknights_start.img; GAME.OVR beside it): NextRand at image 0xB6AB (seed DS:0x84AC), the data
    # segment 0x0BCE (three System inits). The DS addresses carried by p419/xmatch.py from Pools AND from Champions,
    # both voting the same: party 0xA2C6 (64/64), selected 0xA2C2 (255/211), square 0xC073 (15/16), script id
    # 0xDB6C (7/7), script banks 0x8C2D (3/25; 0x23 below the demo flag 0x8C50, Champions' spacing), creatures
    # 0xBC1D (32/36), arena 0xBD7A (123/111), its target count 0xBD7E (16/17), ground 0x4420 (14/16), loot 0xBE64
    # (34/35); the cells 0x68E below the creatures (Pools' and Champions' spacing). SEEN in DOSBox: party and selected
    # (5857:0000 = SIR LOIN's record at the party menu, his abilities in pairs 18/18 from +0x10); the rest not yet; the
    # record (.GAM 216 + .WIZ 220 on disk) not found: Pools' map stands in until it is (README, Player 419).
    "deathknights": dict(dir=os.path.join(LAB, "dkroot"), saves=os.path.join(LAB, "dkroot", "SAVE"),
                         conf="dk.conf", img="deathknights_start.img",
                         code="a1ac848b1eae848bc82ef726", code_off=0xB6AB, ds_seg=0xBCE, seed=0x84AC,
                         ecl=0x8C2D, ecl_base=0x4B00, party=0xA2C6, selected=0xA2C2, pos=0xC073, block=0xDB6C,
                         geo=0x4BC5,
                         fight=dict(figs=0xBC1D, cells=0xB58F, arena=0xBD7A, tcount=0xBD7E, tlist=0xBD7F, aimed=None,
                                    ground=0x4420, loot=0xBE64, nspells=117, spell_stride=35, range_div=4,
                                    clouds=(29, 27)),   # Champions' (unchecked)
                         # Player 421, SEEN in the opening fight: figs DS:0xBC1D (far pointers, 1-based, 216-byte
                         # records, the party then foes then allies) and cells DS:0xB58F (x, y, n, 1 or 3 for the
                         # 2-wide NIGHTMAREs); HP 0xD6 and status 0xC7 (5 dead, 6 gone, 4 down) right through. The
                         # record's fx pointer is not Pools' (tactics.effects fails): fight.py can't run on DKK yet.
                         list_row0=1),
}
GAME_NAME = os.environ.get("OP_GAME", "pool").lower()
if GAME_NAME not in GAMES:
    raise SystemExit("OP_GAME: %s (pool, curse, silver, pools, gateway, treasures, champions or deathknights)" % GAME_NAME)
if GAME_NAME == "gateway":                 # Player 237: Curse's record until a field differs
    GAMES["gateway"].setdefault("rec", dict(GAMES["curse"]["rec"]))
if GAME_NAME == "treasures":               # Player 285: Pools' record (the saves' 510 bytes)
    GAMES["treasures"].setdefault("rec", dict(GAMES["pools"]["rec"]))
if GAME_NAME == "deathknights":            # Player 419: Pools' record until DKK's is found (unchecked)
    # Player 420, seen live (DKK's camp, the six records walked from DS:0xA2C6): the record is 216 bytes (the .GAM's
    # size; the heap's next block follows); the name at 0, abilities in pairs from 0x10 (STR % at 0x1C), HP max 0x28,
    # the item list 0x7D (Pools' item records in DS: name, next at 42, type 46, plus 50, readied 53, weight 55,
    # count 57), the next member 0xB9 (GetKey's ^Z walk uses +0xB9), status 0xC7 (MOONSHINE 4 = UNCONSCIOUS on her
    # sheet, the rest 0), a far pointer at 0xC2 to the casters' spell block (AXEL none), HP 0xD6. The rest is Pools'
    # map and wrong until found.
    GAMES["deathknights"].setdefault("rec", dict(GAMES["pools"]["rec"], size=0xD8, hp=0xD6, hpmax=0x28, next=0xB9,
                                                 status=0xC7, items=0x7D,
                                                 # Coach 33, seen live (coach3, the opening fight from B): the
                                                 # effects' far pointer at 0x3A (Pools' 9-byte chain); SIR and
                                                 # AXEL null until our Stinking Cloud, then 0x1E / 0x6C; BAND and
                                                 # a NIGHTMARE gained 0x1F. THAC0 0xCB, AC 0xCC, attacks 0xCE
                                                 # (Player 421, seen)
                                                 fx=0x3A, thac0=0xCB, ac=0xCC, att=0xCE,
                                                 dice=(0xD0, 0xD2, 0xD4), side=0xC9,
                                                 # Coach 33, the same dumps: class levels from 0x45 in Champions'
                                                 # order (cleric 0x45, fighter 0x47, mage 0x4A, knight 0x4C: SIR K7,
                                                 # AXEL F8, BAND C8, MOONSHINE M7), the highest level 0x30, race 0x20
                                                 # (humans 6, elves 1, monsters 7: not Pools' 0), class 0x21, the
                                                 # footprint 0x29 (NIGHTMARE 0x83: 3, two squares wide). Spells sit in
                                                 # a block (the pointer at 0xC2), not the record: none read here.
                                                 cl=0x45, fi=(0x47, 0x48, 0x49), mu=0x4A, kn=0x4C, lvhi=0x30, race=0x20,
                                                 fp=0x29, memorized=0x1E, nmemorized=0,
                                                 mvbase=0x2F))   # Coach 33: move 12 ours and the knights, 6 skeletons, 36 nightmares; beside lvhi as in Champions   # Coach 33: as Champions' tail (-0xC1); skeleton 1d12+3 = 1, 12, 3; side 0 ours and the knights, 1 the foes
G =GAMES[GAME_NAME]
GAME = G["dir"]                    # the game's folder (Pool: its saves beside it)
SAVES = G.get("saves", GAME)       # where SAVGAM<x>.DAT lives
IMG = os.path.join(LAB, "re", G["img"])
CODE = bytes.fromhex(G["code"])    # START.EXE NextRand
CODE_OFF = G["code_off"]           # its place in the unpacked image
DS_SEG = G["ds_seg"]               # the data segment, image-relative
if GAME_NAME != "pool":
    os.environ.setdefault("POOLRAD", GAME + "/")   # the lab's route.py reads the maps (GEO<n>.DAX) from there


# ---- processes -------------------------------------------------------------------------------------------

def _pidfile(name):
    return os.path.join(RUN, name + ".pid")


def _alive(pid):
    try:
        os.kill(pid, 0)
        return True
    except OSError:
        return False


def pid(name="dosbox"):
    try:
        p = int(open(_pidfile(name)).read())
    except (OSError, ValueError):
        return None
    return p if _alive(p) else None


def conf():
    """por.conf (coab.conf for Curse) with the lab's paths (the original's settings: S3, normal core, fixed 15000
    cycles)."""
    src = open(os.path.join(LAB, G["conf"])).read().replace("/home/claude/lab", LAB)
    if os.environ.get("OP_CYCLES"):     # Player 36: the speed test (cpu_cycles = N or max for this run only)
        src = re.sub(r"(?m)^cpu_cycles\s*=.*$", "cpu_cycles = " + os.environ["OP_CYCLES"], src)
    path = os.path.join(RUN, "op.conf")
    open(path, "w").write(src)
    return path


def start():
    stop()
    os.makedirs(RUN, exist_ok=True)
    n = DISPLAY.lstrip(":")
    for f in ("/tmp/.X%s-lock" % n, "/tmp/.X11-unix/X%s" % n):
        if os.path.exists(f) and not pid("xvfb"):
            os.remove(f)
    x = subprocess.Popen(["Xvfb", DISPLAY, "-screen", "0", "800x600x24"], start_new_session=True,
                         stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, stdin=subprocess.DEVNULL)
    open(_pidfile("xvfb"), "w").write(str(x.pid))
    for _ in range(50):
        if os.path.exists("/tmp/.X11-unix/X%s" % n):
            break
        time.sleep(0.1)
    env = dict(os.environ, DISPLAY=DISPLAY, SDL_AUDIODRIVER="dummy")
    d = subprocess.Popen([DOSBOX, "-conf", conf()], start_new_session=True, env=env, cwd=RUN,
                         stdout=open(os.path.join(RUN, "dosbox.log"), "w"), stderr=subprocess.STDOUT,
                         stdin=subprocess.DEVNULL)
    open(_pidfile("dosbox"), "w").write(str(d.pid))
    return d.pid


def stop():
    for name in ("dosbox", "xvfb"):
        p = pid(name)
        if p:
            try:
                os.kill(p, 9)
            except OSError:
                pass
        try:
            os.remove(_pidfile(name))
        except OSError:
            pass
    time.sleep(0.3)


# ---- memory ----------------------------------------------------------------------------------------------

class Mem:
    """The running original's memory. Addresses: lin(linear guest address), ds(offset), far(seg, off)."""

    def __init__(self, p=None):
        self.p = p or pid()
        if not self.p:
            raise SystemExit("no DOSBox running in this lab")
        self.m = open("/proc/%d/mem" % self.p, "r+b", 0)
        self.img = self._find()
        hdr = self.read_host(self.img - 0x110, 16)            # the program's MCB
        self.psp_seg = struct.unpack_from("<H", hdr, 1)[0]
        self.load_seg = self.psp_seg + 0x10
        self.base = self.img - self.load_seg * 16              # host address of guest linear 0
        self.ds_seg = self.load_seg + DS_SEG

    def _find(self):
        for l in open("/proc/%d/maps" % self.p).read().splitlines():
            a, perm = l.split()[:2]
            if "rw" not in perm:
                continue
            lo, hi = (int(v, 16) for v in a.split("-"))
            if hi - lo < 0x100000 or hi - lo > 0x40000000:
                continue
            try:
                self.m.seek(lo)
                buf = self.m.read(hi - lo)
            except OSError:
                continue
            i = buf.find(CODE)
            if i >= 0:
                return lo + i - CODE_OFF
        raise RuntimeError("START.EXE's code not found in DOSBox's memory (not loaded yet?)")

    def read_host(self, a, n):
        self.m.seek(a)
        return self.m.read(n)

    def lin(self, a, n=1):
        return self.read_host(self.base + a, n)

    def wlin(self, a, data):
        self.m.seek(self.base + a)
        self.m.write(data)

    def ds(self, off, n=1):
        return self.lin(self.ds_seg * 16 + off, n)

    def wds(self, off, data):
        self.wlin(self.ds_seg * 16 + off, data)

    def far(self, seg, off, n=1):
        return self.lin(seg * 16 + off, n)

    def u8(self, off):
        return self.ds(off)[0]

    def u16(self, off):
        return struct.unpack("<H", self.ds(off, 2))[0]

    def farptr(self, off):
        o, s = struct.unpack("<HH", self.ds(off, 4))
        return s, o

    def ecl(self, a, n=1):
        """ECL memory 0x4900-0x4CFF (words in the far buffer [DS:0x49D2]; the low byte is the value); Curse's
        0x4B00-0x4EFF in [DS:0x4FB2]."""
        s, o = self.farptr(G["ecl"])
        k = G.get("ecl_stride", 2)        # Player 163: Pools' bank is bytes
        raw = self.far(s, (o + (a - G["ecl_base"]) * k) & 0xFFFF, k * n)
        return bytes(raw[0::k])

    def seed(self):
        return struct.unpack("<I", self.ds(G["seed"], 4))[0]

    def set_seed(self, v):
        self.wds(G["seed"], struct.pack("<I", v))


if __name__ == "__main__":
    cmd = sys.argv[1] if len(sys.argv) > 1 else "status"
    if cmd == "start":
        print("dosbox pid", start())
    elif cmd == "stop":
        stop()
    elif cmd == "status":
        print("dosbox", pid(), "xvfb", pid("xvfb"))
