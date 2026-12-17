"""Player 30: the tactical mode (Jeremy's standing goal: beat the shortcut fights for real). Instead of QUICK for
everyone, the tool gives the casters their orders by hand, guided by docs/playbook.md: Prayer and Bless before
contact, Hold Person on the enemy magic-users (persons; not on large creatures), Stinking Cloud on bunched enemies away
from the party, Magic Missile on the magic-users, Sleep on low-level persons; anyone with nothing worth casting goes
on QUICK (and stays QUICK for the fight). Player 31 (the Lead's advice): anyone with nothing to cast attacks by hand
instead (helpless enemies first: a blow slays them), or GUARDs when nothing is in reach (README "Player 31").

Plan line `tactics on` / `tactics off` (a step). While on, game.py presses Space at the fight's first poll (the
original hands every QUICK party member back to the player: GAME.OVR 0xBC26, as ours' combat_screen.gd), then each
member's menu comes here.

The original's screens (seen in DOSBox, Player 30, the Stojanow wall from `s28p`):
  menu      MOVE VIEW AIM USE CAST QUICK DONE (CAST only for a caster with spells left; row 1 the member's name)
  CAST      "<NAME>'S SPELLS IN MEMORY": rows of spell names under "1ST LEVEL" ... headers, the lit one white, the rest
            green; it opens on the last; Home moves the light up one, End down one; bottom CHOOSE SPELL: CAST EXIT
  AIM       SPELL:<name> on row 23, AIM:NEXT PREV MANUAL [TARGET] CENTER EXIT; it opens on the caster; NEXT steps
            through the aim list, DS:0x671A (count) and 0x671B (3 bytes an entry: the fight's figure number 1-based,
            distance in half squares, direction), the aimed entry is DS:0xBEFD - 1; TARGET only where the spell may go
  figures   the fight's figure n (1-based) is the record at the far pointer DS:0x65B9 + 4n (name +0, HP +0x11B, status
            +0x10C); its cell is DS:0x5F2B + 4(n - 1) (x, y); the party comes first
"""
import os, re, struct

import doctrine
import orig

# Player 91: the game's numbers (Pool's, or Curse's with OP_GAME=curse): orig.G's record offsets and fight cells
REC = orig.G["rec"]
FIGHT = orig.G["fight"]

MAGES = ("MU", "MAGE", "MAGIC-USER", "MAGIC USER", "WIZARD", "SHAMAN", "CLERIC", "PRIEST")
LARGE = ("ETTIN", "GIANT", "OGRE", "TROLL", "DRAGON", "HILL GIANT", "FIRE GIANT", "BASILISK", "BULETTE", "OWLBEAR",
         "WYVERN", "TYRANTHRAXUS", "SCORPION", "SPIDER", "BEETLE", "WOLF", "WORG", "UNDEAD", "SKELETON", "ZOMBIE",
         "GHOUL", "WIGHT", "SPECTRE", "MUMMY", "VAMPIRE", "ELEMENTAL", "BEAR", "LIZARD", "RAT", "BAT")


def _name(r):
    return r[1:1 + min(r[0], 15)].decode("latin1")


def figures(mem):
    """The fight's figures: [{n, name, hp, status, x, y}] (n 1-based, as the aim list)."""
    out = []
    pos = mem.ds(FIGHT["cells"], 4 * 64)
    for n in range(1, 64):
        off, seg = struct.unpack("<HH", mem.ds(FIGHT["figs"] + 4 * n, 4))
        if not seg:
            if n > 1 and not out:
                continue
            break
        r = mem.far(seg, off, REC["size"])
        # Player 41 (p41c10: Podol's crowd in four waves): records left from an earlier wave, with an empty name or
        # NULs in it ("UARD\0\0", 111 HP), stood among the party as enemies, so nobody went for the four goblins at
        # the map's edge (everyone guarded "in reach of" them): skipped (the numbers of the others stay)
        nm = _name(r)
        # Player 132 (Silver Blades, the Well's fights): the creature table runs on past the last monster into a record
        # of 0xFF bytes (name "ÿÿÿ...", HP 255, status 255, footprint 4, standing on a member's cell): skipped too
        if not nm.strip() or any(ord(c) < 32 or ord(c) == 0xFF for c in nm):
            continue
        R = REC
        out.append({"n": n, "name": nm, "hp": r[R["hp"]], "status": r[R["status"]],
                    "x": pos[4 * (n - 1)], "y": pos[4 * (n - 1) + 1], "fx": effects(mem, r),
                    "cl": r[R["cl"]], "mu": r[R["mu"]], "fi": max(r[i] for i in R["fi"]),
                    "fp": max(1, min(4, r[R["fp"]] & 7)),
                    "max": r[R["hpmax"]], "memo": bytes(r[R["memorized"]:R["memorized"] + R["nmemorized"]]),
                    "lv": r[R["lvhi"]], "race": r[R["race"]],
                    "raw72": bytes(r[R["lvhi"] - 1:R["lvhi"] + 3]).hex(),
                    # Player 84 (the spell gate): the record's current THAC0 and AC (+0x110, +0x111: 60 - value, as
                    # gear.py's sheet_thac0 / sheet_ac), attacks x2 (+0xA1) and damage dice (+0xA3, +0xA5, +0xA7: a
                    # monster's own; a character's are bare hands, its weapon is estimated)
                    "thac0": 60 - r[R["thac0"]], "ac": 60 - r[R["ac"]], "att2": r[R["att"]],
                    "dice": tuple(r[i] for i in R["dice"]),
                    # Player 288: the side byte where the layout has it (Pools, Treasures): allies fight on side 0
                    "side": r[R["side"]] if "side" in R else None})   # Player 62: race (+0x2E, 0 a monster: Sleep's level-5 price)   # Player 35: the footprint (record +0x6C, ours' combat.gd)   # Player 33: cleric and magic-user levels (record +0x96, +0x9B)
    return out


def effects(mem, r):
    """Player 31: a record's standing effects (types): the far pointer at +0x7F, 9-byte entries (type, minutes u16,
    power, ?, next far pointer at +5) (ai-business-ideas research/pool-of-radiance-formats.md; README "Player 31")."""
    out = []
    off, seg = struct.unpack("<HH", r[REC["fx"]:REC["fx"] + 4])
    while seg and len(out) < 24:
        a = mem.far(seg, off, 9)
        out.append(a[0])
        off, seg = struct.unpack("<HH", a[5:9])
    return out


# the effects that leave a figure helpless (any blow slays it; it strikes nobody): snake charm, paralysis (Hold
# Person), sleep, helpless (Stinking Cloud) (DS:0x286C; ours' combat_spells.gd HELD)
HELPLESS = (0x33, 0x34, 0x35, 0x1F)

# Player 43 (Guide 10's (b)): OP_MANUAL=1: spells aimed by MANUAL (else the old NEXT scan)
MANUAL = os.environ.get("OP_MANUAL", "0") != "0"


def helpless(f):
    return f["hp"] > 0 and f["status"] == 0 and any(e in HELPLESS for e in f.get("fx", ()))


_RANGES = None
_NAMES = []          # Player 46: the 56 spell names in START.EXE's order (a memorized id is its index + 1)


def spell_range(spell, f):
    """Player 43: a spell's range in squares for caster f, from START.EXE's spell table (after the 56 names, 16 bytes
    an entry: +2 range (255 touch), +3 per caster level; ours spell_table.gd range_for: touch, or 0 with an area, is
    1); a name both classes have (Hold Person: cleric 6, magic-user 12): the caster's classes, the longer. None if unreadable."""
    global _RANGES
    if _RANGES is None:
        _RANGES = {}
        try:
            lab = os.environ.get("OP_LAB", "/home/aaron/gbr/player_lab")
            import sys
            sys.path.insert(0, lab)
            import unexepack
            if orig.GAME_NAME == "pool":
                img = unexepack.unpack(open(os.path.join(lab, "game", "START.EXE"), "rb").read())
            else:
                img = open(orig.IMG, "rb").read()     # Player 91: Curse's START.EXE, unpacked by main's lab
            i = img.find(b"\x05Bless")
            ns = FIGHT["nspells"]
            st = FIGHT.get("spell_stride", 41)    # Player 131: Silver Blades 35
            for k in range(ns):
                o = i + st * k
                nm = img[o + 1:o + 1 + img[o]].decode("latin1").upper()
                _NAMES.append(nm)
                _RANGES.setdefault(nm, []).append(tuple(img[i + ns * st + 16 * k:i + ns * st + 16 * k + 16]))
        except Exception:
            pass
    out = None
    for e in _RANGES.get(spell.upper(), ()):
        lvl = (f.get("cl", 0) if e[0] == 0 else f.get("mu", 0)) if f else 0
        if f and not lvl and len(_RANGES.get(spell.upper(), ())) > 1:
            continue                     # (CEDRIC's Hold Person is the cleric's: 6, not the magic-user's 12)
        if e[2] == 255:
            r = 1
        else:
            r = e[2] + e[3] * lvl // FIGHT.get("range_div", 1)    # Player 131: Silver Blades' (per level x level) div 4
            if r == 0 and e[6]:
                r = 1
        out = r if out is None else max(out, r)
    return out


def aim_dist(mem):
    """Player 43: {figure: range in squares} from the aim list (DS:0x671B, its second byte half squares)."""
    n, t = mem.u8(FIGHT["tcount"]), FIGHT["tlist"]
    return {mem.u8(t + 3 * i): mem.u8(t + 3 * i + 1) // 2 for i in range(n)}


def aim_list(mem):
    n, t = mem.u8(FIGHT["tcount"]), FIGHT["tlist"]
    # Curse: no aimed-entry cell known (None): -1, so _aimed goes by the right panel's name and HITPOINTS
    return [mem.u8(t + 3 * i) for i in range(n)], (mem.u8(FIGHT["aimed"]) - 1 if FIGHT["aimed"] else -1)


def _up(f):
    return f["hp"] > 0 and f["status"] == 0


# Player 35: a figure's cells from its corner by footprint (ours' combat.gd FOOTPRINT: 1 one cell, 2 two down, 3 two
# across, 4 a 2x2 block); distance is between the closest pair of cells (p35c2: DORN stopped 2 from an ettin's corner,
# out of reach)
FOOTPRINT = {1: ((0, 0),), 2: ((0, 0), (0, 1)), 3: ((0, 0), (1, 0)), 4: ((0, 0), (1, 0), (0, 1), (1, 1))}


def cells(f):
    return [(f["x"] + dx, f["y"] + dy) for dx, dy in FOOTPRINT.get(f.get("fp", 1), ((0, 0),))]


def _dist(a, b):
    return min(max(abs(p[0] - q[0]), abs(p[1] - q[1])) for p in cells(a) for q in cells(b))


def walls(mem):
    """Player 42 (Guide 9: OP_GOTO pressed DORN into the finale's wall at 27-28,10): the field's cells no figure can
    stand on. The combat map is 50 x 25 ground ids at the far pointer DS:0x6716 + 7 (Combat's trace.py, Combat Chat 1;
    0x1F a fallen figure's square); an id's move cost is the first of its 4 bytes in START.EXE's ground table
    DS:0x2744 (1, or 0xFF impassable; ours battlefield.gd). Returns a set of (x, y); empty if unreadable."""
    try:
        mo, ms = struct.unpack("<HH", mem.ds(FIGHT["arena"], 4))
        grid = mem.far(ms, mo + 7, 50 * 25)
        table = mem.ds(FIGHT["ground"], 4 * 256)
    except Exception:
        return set()
    return {(i % 50, i // 50) for i, g in enumerate(grid) if table[4 * g] != 1}


# Player 63: the combat map's cloud terrains (Talonius' C_TERR: 30 Stinking Cloud, 66 Cloudkill; 31 a corpse). A cloud
# lasts its caster's level in rounds (Magic.LayCloud: caster-level minutes, a round a minute) and is laid in the map's
# cells while it lasts; the tool's own list of cast clouds (self.clouds) never ended (p63a2, a3, a5: the contact troll
# fell inside TAVIN's cloud and nobody could ever walk onto it; it rose)
CLOUD_IDS = FIGHT["clouds"]       # Pool (30, 66); Curse (28, 30): Talonius' Curse C_Terr


def live_clouds(mem):
    """Player 63: the cells holding a cloud now (the map's terrain ids 30, 66), or None if unreadable."""
    try:
        mo, ms = struct.unpack("<HH", mem.ds(FIGHT["arena"], 4))
        grid = mem.far(ms, mo + 7, 50 * 25)
    except Exception:
        return None
    return {(i % 50, i // 50) for i, g in enumerate(grid) if g in CLOUD_IDS}


def _is_mage(f):
    w = f["name"].upper().split()
    return any(m in w for m in MAGES) or any(m in f["name"].upper() for m in ("MAGIC", "MAGE"))


def _is_leader(f):
    """Player 35: an orc leader, a captain, a level-n fighter (the Sokal army's leaders, Stojanow's aides)."""
    u = f["name"].upper()
    return any(w in u for w in ("LEADER", "CAPTAIN", "CHIEF", "LVL", "LEVEL", "SERGEANT", "KING"))


def _sleepable(f):
    """Player 40: a figure Sleep can take (4 hit dice or fewer): no level over 4 in its name ("8TH LVL FIGHTER"),
    no more than 36 HP at full."""
    m = re.search(r"(\d+)(?:ST|ND|RD|TH) L", f["name"].upper())
    # Player 41 (p41d5: LIRA's three Sleeps at Tyranthraxus, 80 HP, 2x2): a foe's record has no "max" (0 passed), so
    # its HP now counts too, and a figure over one square is no small creature
    if m and int(m.group(1)) > 4:
        return False
    # Player 61 (p61k1-m2: the Slums' ogres never slept: 2x2 figures): the original prices Sleep by the highest level
    # alone (record +0x73; Talonius' CharHlp.SleepCost: level 4 costs 6 of the 4d4 pool, 5 a monster's 10, above
    # that 20, never), not by size: so the level where the record has one, else the old guess
    # Player 62 (DOSBox, p62probe1 at the fight's first menu: the ogres' +0x73 reads 5, the trolls' 7): SleepCost
    # makes a level-5 monster (race +0x2E 0) cost 10 of the 4d4 (a Sleep takes one 59% of the time: worth it), a
    # level-5 person or anything higher 20 (never)
    if f.get("lv", 0) > 0:
        return f["lv"] <= 4 or (f["lv"] == 5 and f.get("race", 0) == 0)
    return max(f.get("max", 0), f["hp"]) <= 36 and f.get("fp", 1) == 1


_4D4 = {}
for _a in range(1, 5):
    for _b in range(1, 5):
        for _c in range(1, 5):
            for _d in range(1, 5):
                _4D4[_a + _b + _c + _d] = _4D4.get(_a + _b + _c + _d, 0) + 1


def _sleep_cost(f):
    lv = max(1, f.get("lv", 0))
    return {1: 1, 2: 2, 3: 4, 4: 6}.get(lv, 10 if lv == 5 and f.get("race", 0) == 0 else 20)


def _sleep_ev(group):
    """Player 69: the hit dice (levels, 1 at least) a Sleep on these figures is expected to put down: the 4d4 pool
    spent greedily in the figures' order (Talonius' SleepHandler); a figure the pool left can't pay for is skipped."""
    ev = 0.0
    for pool, n in _4D4.items():
        left, got = pool, 0
        for g in sorted(group, key=lambda g: g["n"]):
            c = _sleep_cost(g)
            if left >= c:
                left -= c
                got += max(1, g.get("lv", 0))
        ev += got * n / 256.0
    return ev


def _is_large(f):
    return any(m in f["name"].upper() for m in LARGE)


def _not_person(f):
    """Player 93: no Hold Person target: a large figure or one of the doctrine's beasts (otyughs, crocodiles)."""
    return _is_large(f) or any(m in f["name"].upper() for m in doctrine.BEASTS)


UNDEAD = ("SKELETON", "ZOMBIE", "GHOUL", "GHAST", "WIGHT", "WRAITH", "SPECTRE", "MUMMY", "VAMPIRE", "SHADOW",
          "GHOST", "LICH", "UNDEAD")
# Player 57: the weak undead the rule leaves to blows (the names as the fight list prints them, "SKELET...")
WEAK_UNDEAD = ("SKELET", "ZOMBIE")


def _is_undead(f):
    return any(m in f["name"].upper() for m in UNDEAD)


DRAINERS = ("WIGHT", "WRAITH", "SPECTRE", "VAMPIRE")
WEAPON_WORDS = ("SWORD", "MACE", "FLAIL", "AXE", "HAMMER", "SPEAR", "DAGGER", "STAFF", "SCIMITAR", "MORNING STAR",
                "HALBERD", "TRIDENT", "CLUB", "PICK", "LANCE")


def _magic_weapon(mem, member):
    """Player 32: a readied weapon with a plus (the member's item list at record +0xC8, loot.py)."""
    import loot
    for (s, o), name, _n, _hp in loot.party(mem):
        if name == member:
            r = mem.far(s, o, REC["size"])
            io, iseg = struct.unpack_from("<HH", r, loot.ITEMS_AT)
            for _a, it in loot.chain(mem, iseg, io):
                i = loot.item(it)
                if it[52] and i["plus"] > 0 and any(w in i["name"].upper() for w in WEAPON_WORDS):
                    return True
            return False
    return True


def _ranged(mem, member):
    """Player 35: a readied bow (or crossbow, sling) with its missiles readied: the member can shoot past melee reach."""
    import loot
    for (s, o), name, _n, _hp in loot.party(mem):
        if name == member:
            r = mem.far(s, o, REC["size"])
            io, iseg = struct.unpack_from("<HH", r, loot.ITEMS_AT)
            names = [loot.item(it)["name"].upper() for _a, it in loot.chain(mem, iseg, io) if it[52]]
            bow = any(("BOW" in n and "ARROW" not in n) or "SLING" in n for n in names)
            return bow and any(w in n for n in names for w in loot.MISSILE_WORDS)
    return False


# Player 35 (Jeremy's line rule, 2026-11-20 13:19, playbook): the fighters GUARD only when no enemy can be reached;
# otherwise they MOVE toward the enemy (the members named in OP_ADVANCE; the casters stay back). The original's MOVE:
# "MOVE/ATTACK, MOVE LEFT = n", the arrows and Home / PgUp / End / PgDn step (a step into an enemy attacks it), Esc
# back to the menu (ours' combat_screen.gd, from the lab).
ADVANCE = [n.strip().upper() for n in os.environ.get("OP_ADVANCE", "ARN,BRAM,DORN").split(",") if n.strip()]
ADVANCE_SET = "OP_ADVANCE" in os.environ    # Player 97: a plan's `advance` line (or OP_ADVANCE) names them
DIRS = (("up", 0, -1), ("pgup", 1, -1), ("right", 1, 0), ("pgdn", 1, 1), ("down", 0, 1), ("end", -1, 1),
        ("left", -1, 0), ("home", -1, -1))


# Player 33: a camp's Bless (effect 1) or Prayer (49, on its caster) still standing (ours' combat_spells.gd
# EFFECT_BLESS, EFFECT_PRAYER) is not cast again
STANDING = {"BLESS": 1, "PRAYER": 49, "HASTE": 39}
# Player 39 (the Lead's answer, 2026-11-21: the throne room with Haste): HASTE first of all while no member is hasted,
# once a fight, aimed at the party member with the most `advance` fighters within 2 squares (the spell takes up to
# the caster's level of figures within 2 of its point: ours' combat_spells.gd); never at an enemy
ONCE = ("PRAYER", "BLESS", "HASTE")


# Player 36: the kobold throne room's Plan 1 (Gold Box Guide 2): `focus TROLL[,...]|none` (plans.py): every blow, arrow and
# MOVE goes to these kinds first (the helpless of them first), Stinking Cloud at the bunch with most of them
FOCUS = []
SPARE = []      # Player 73: spells not cast in fights (the plan's `spare`: kept for the planned fight)
# Player 37: `scrolls <MEMBER> <spell>, ...`: spells to cast from that member's readied scrolls in fights (USE), one a
# turn while a target is worth it (the Kovel Fireball scrolls for the graveyard's spectres)
SCROLLS = {}
# Player 45 (Gold Box Guide 12's step 1 (c): USE in fights of potions, wands, javelins and the Necklace, ordered by the
# loadout review): `uses <MEMBER> <item word> <when> [vs=<word>] [aim=<word>] [swap=<item word>]` (plans.py): at that
# member's first turn from <when> on ("r<n>": round n of a fight or later, with a foe whose name has the vs word
# standing; "cont": a CONTINUE BATTLE round, no foe standing) the member opens USE, readies the item (unreadying the
# swap item first, re-readied at his next turn: a weapon for the Javelin, a shield for a one-handed potion or wand)
# and USEs it; its aim as the spell it casts (the aim word's foes first). Each line once. Our own reading of what the
# items cast (character_sheet.gd item_spell: bytes 61-62; MUST BE READIED; ITEMS' hands): the Necklace of Missiles
# a fireball (no hands), the Wand of Magic Missiles 2d4+2 missiles (a hand), the Javelin of Lightning a bolt (a
# weapon), a potion on the drinker (a hand).
USES = []
REREADY = {}                 # member -> the item word unreadied for a USE, readied again at his next turn
ITEM_SPELL = (("NECKLACE", "FIREBALL"), ("WAND", "MAGIC MISSILE"), ("JAVELIN", "LIGHTNING BOLT"), ("POTION", "POTION"))
# Player 45 (Guide 11's Plan 5 additions (2), Jeremy 19:34): `prep <spell>, ...|none`: in the CONTINUE BATTLE rounds
# (no foe standing) the members cast these from memory once the cures are done (Haste once per caster, Prayer and
# Bless once), the battle continued one round more after the last is begun (it goes off at the caster's next turn)
PREP = []
PREP_IDS = {"HASTE": 48, "PRAYER": 42, "BLESS": 1, "SHIELD": 19}
PER_CASTER = ("HASTE", "SHIELD")      # once per caster; the rest once for the party


def _item_kind(name):
    return next(((k, s) for k, s in ITEM_SPELL if k in name.upper()), (None, None))


def _focus(f):
    return any(w in f["name"].upper() for w in FOCUS)


# Player 40: OP_MOVETEST=<key> (a hand check: which key ends a MOVE with the member where he stepped): see _fight
MOVETEST = os.environ.get("OP_MOVETEST", "")
# Player 43 (Guide 10's Plan 5 for the finale's guards, Jeremy 13:50 / 15:22): OP_PLAN5=1: a member with cleric levels
# Holds Person first (guards in contact with a member first, none helpless, none picked in the last 10 member turns:
# a failed save is held again), a pure magic-user Stinking Clouds first (no cloud overlapping one laid, nobody of ours
# inside); fighters (OP_ADVANCE) strike the standing guards, the others the helpless; a caster next to a standing foe
# steps back first when the spell goes off at the next turn (its delay / 3 above 0: Hold Person, Fireball, Haste)
# Player 48 (Gold Box Guide 13's (3), Jeremy 2026-11-22 09:00): OP_PLAN5 retired; the orders that won the guards
# under the Player chat (Player 47, p47k1/k5) are the general rules in every fight: while 3 or more standing persons
# Sleep can't take are on the field (HARD_PERSONS), a member with cleric levels Holds Person first and a pure
# magic-user Stinking Clouds first; Hold Person on the standing persons in contact with a member first (none
# helpless, none picked in the last 10 member turns); clouds on foes touching our members first, no two overlapping,
# the helpless not counted; each member's blow on a helpless (held or clouded) foe beside him first. Plan 5's step
# back before a delayed spell is dropped (the chat's winning orders cast in contact).
HARD_PERSONS = 3
BOSS = "TYRAN"     # Player 48: the figure casters never strike (Tyranthraxus)
# Player 49 (Jeremy 2026-11-23 07:33, Q34: "never strike him" is a guideline, not a rule: when victory is on the line
# the casters attack, above all in the last fight, where a lucky blow can win): the casters with fighter levels
# (ELWEN F5, LIRA F6; record +0x98-0x9A) walk to him and strike once he is at OP_BOSS_FINISH HP or less (20; 0: off)
# or is the last foe standing; the pure casters (CEDRIC) still stand back
BOSS_FINISH = int(os.environ.get("OP_BOSS_FINISH", "20"))
DELAYED = ("HOLD PERSON", "FIREBALL", "HASTE", "CURE LIGHT WOUNDS", "SLOW", "LIGHTNING BOLT", "PRAYER", "BLESS")
FBCLEAR = int(os.environ.get("OP_FBCLEAR", "4"))
# Player 42 (Plan 3/4's flight from Tyranthraxus): OP_FLIGHT=<name words>: while a foe of that name is on the field,
# every member with MOVE walks the shortest way (8 directions, walls and figures avoided) to the field's edge and
# steps off it (the script: a fled party, 0x6DC7 = 129, is put back on 3,6 and meets him alone at the next try)
FLIGHT = os.environ.get("OP_FLIGHT", "").upper()
# Player 42: OP_QUICKKINDS="STIRGE,..." (members go QUICK when only those kinds stand)
QUICKKINDS = [k.strip().upper() for k in os.environ.get("OP_QUICKKINDS", "").split(",") if k.strip()]
# Player 78 (p78d1: NESSA on QUICK after 9 idle turns chasing turned ghouls; a computer-run member then sat at MOVE/ATTACK
# for 12 minutes, Combat Chat 74's original bug 29): OP_NOQUICK="NESSA,.." guard instead of going QUICK when idle
NOQUICK = [k.strip().upper() for k in os.environ.get("OP_NOQUICK", "").split(",") if k.strip()]
# Player 41: OP_GOTO="x,y;x,y" (see _fight)
GOTO = [tuple(int(v) for v in q.split(",")) for q in os.environ.get("OP_GOTO", "").split(";") if q.strip()]
# Player 46 (Gold Box Guide 12's step 2: the field read and the chat's key turns): `keyturns on [r1] [contact] [every]
# [dir=<path>]` / `keyturns off` (plans.py): at a key turn (a fight's round 1; the first round the two sides touch;
# or every round) the member's menu waits: the field read (field.py) is written to <dir>/f<fight>_r<round>.txt (and
# .json), and the round's orders are read from f<fight>_r<round>.orders once the Player chat writes it (field.py
# ORDER_HELP: cast at cells by MANUAL, use an item at a cell, move to a cell, attack the figure on a cell, guard,
# quick); members not named, and every turn after a key turn's, by the rules. OP_ORDERWAIT seconds (3600) with no
# orders file: the rules. {} = off.
KEYTURNS = {}
# Player 124 (the Lead 2026-12-04 15:10: NESSA casts at Tyranthraxus the moment he is in sight and wounded; a round's
# orders are written at its first menu, before the fighters strike): OP_KEYMENU="NESSA,.." every menu of a named member
# is a key turn of its own (f<fight>_r<round>_<MEMBER><n>.txt); its orders add to the round's, they don't replace them
KEYMENU = [k.strip().upper() for k in os.environ.get("OP_KEYMENU", "").split(",") if k.strip()]

# Player 38 (p38e3: the throne room's second wave began with the party at 49 HP; the tool answered CONTINUE BATTLE NO;
# the book: "between waves, Continue Combat for a round or two to heal"): when the last enemy falls, CONTINUE BATTLE
# YES while a member up is hurt by 4 or more and a member up has Cure Light Wounds in memory (OP_CONTINUE rounds at
# most, default 6); in those rounds the clerics cast it on the most hurt, the dying are bandaged
CLW = 3                       # the cleric spell id (record 0x17-0x2B, the memorized list)
CONTINUE = int(os.environ.get("OP_CONTINUE", "6"))


def _hurt(party):
    # Player 43 (p43f2: DORN and GENHEERIS lay at 0 HP, unconscious (status 4), through three cure rounds after the
    # guards): an unconscious member is healed too, first
    return sorted([f for f in party if (_up(f) or (f["status"] == 4 and f["hp"] == 0)) and f.get("max", 0) - f["hp"] >= 4],
                  key=lambda f: f["hp"] > 0)


def _cure_due(party):
    # Player 92 (the Lead 2026-12-02 11:39; p91b6: six CONTINUE BATTLE rounds of nothing after wave 1, DURGIN 36/42,
    # FAELAR 30/36, GARRET 72/79: hurt by 4 or more, but the doctrine cures between waves only below WAVEBAR): the
    # rounds go on only while a cure would be cast: a member up (or unconscious at 0) below the doctrine's bar
    return [f for f in party if (_up(f) or (f["status"] == 4 and f["hp"] == 0)) and f.get("max", 0)
            and f["hp"] < f["max"] * doctrine.WAVEBAR]


def _is_drainer(f):
    return any(m in f["name"].upper() for m in DRAINERS)


# -- Player 84: the spell gate (the Lead 19:39, Jeremy: "the tool is currently throwing away spells") ---------------
# At each caster's menu: weapons only (no spell) when the fight is cheap. The estimate: (a) the rounds the party's
# weapons need (fighters sweep foes under 1 HD: a blow a fighter level, a hit kills one); (b) the damage the foes deal
# in those rounds (each standing foe's hit chance against the party's mean AC x its damage, the foes thinning out
# evenly); (c) whether the foes touching one member could drop him before his next turn. Weapons only when (b) is
# under GATE_SHARE of the party's HP, (c) is no, and no foe has a special (drain, poison, paralysis, breath, spells:
# GATE_SPECIAL by name). `spare` (the plan's reserve) is never spent either way. OP_GATE=0 turns the gate off.
GATE = os.environ.get("OP_GATE", "1") != "0"
GATE_SHARE = 0.15
GATE_SPECIAL = ("WIGHT", "GHOUL", "SPECTRE", "WRAITH", "VAMPIRE", "WYVERN", "BASILISK", "COCKATRICE", "SPIDER",
                "MEDUSA", "DRAGON", "MAGE", "MAGIC", "CLERIC", "PRIEST", "SHAMAN", "ACOLYTE", "TROLL", "OGRE",
                "GIANT", "MUMMY", "BANSHEE", "WOLFWERE", "WEREWOLF", "WERERAT", "LICH", "BEHOLDER", "ETTIN",
                "HELL HOUND", "CARRION", "OWLBEAR", "DISPLACER", "MINOTAUR", "COMMANDANT", "AL-HYAM", "ENVOY",
                "DUNG", "WYVERN", "BLACK", "BLUE", "GREEN", "RED", "WHITE",
                # Player 97 (p97d1: Burly, the tower's DARK ELF LORD, L12 108 HP, gated "weapons, est 9 HP" and dealt
                # 34 in a round; NESSA guarded the whole fight): Curse's named and leader foes
                "LORD", "EFREET", "DRACANDROS", "OWL BEAR", "DRACOLICH", "SALAMANDER")
GATE_LEVEL = 10     # Player 97: a foe of this level or more is special too (its damage isn't in its record's dice)


def _hit(thac0, ac):
    return max(0.05, min(0.95, (21 - (thac0 - ac)) / 20.0))


def _dice(d):
    n, sides, b = d
    return n * (sides + 1) / 2.0 + (b - 256 if b > 127 else b) if n and sides else 1.5


def _weapon(f):
    """A member's expected damage a hit (v1: by class; the record holds bare hands, not the readied weapon)."""
    if f.get("fi"):
        return 7.0
    if f.get("cl"):
        return 5.0
    return 3.0


def gate(party, foes):
    """(weapons_only, line) for the fight as it stands."""
    up = [a for a in party if _up(a)]
    if not up or not foes:
        return False, ""
    special = [f["name"] for f in foes if any(w in f["name"].upper() for w in GATE_SPECIAL)
               or f.get("lv", 0) >= GATE_LEVEL]
    if special:
        return False, "gate: spells (a special foe: %s)" % special[0]
    php = sum(a["hp"] for a in up)
    pac = sum(a.get("ac", 5) for a in up) / float(len(up))
    trash = [f for f in foes if f.get("lv", 1) == 0 or f["hp"] <= 4]
    big = [f for f in foes if f not in trash]
    fac = sum(f.get("ac", 5) for f in foes) / float(len(foes))
    kill = 0.0      # trash foes killed a round
    dmg = 0.0       # hit points a round on the rest
    for a in up:
        blows = max(1, a.get("att2", 2)) / 2.0
        ph = _hit(a.get("thac0", 20), fac)
        if a.get("fi") and trash:
            kill += a["fi"] * ph
        else:
            kill += blows * ph * (1 if trash else 0)
        dmg += blows * ph * _weapon(a)
    big_hp = sum(f["hp"] for f in big)
    rounds = (len(trash) / kill if trash and kill else 0.0) + (big_hp / dmg if big and dmg else 0.0)
    rounds = max(1.0, rounds)
    per = sum(max(1, f.get("att2", 2)) / 2.0 * _hit(f.get("thac0", 20), pac) * _dice(f.get("dice", (1, 4, 0)))
              for f in foes if not helpless(f))
    taken = per * rounds / 2.0 + per * 0.5
    worst = None
    for a in up:
        near = [f for f in foes if _dist(a, f) <= 1 and not helpless(f)]
        most = sum(max(1, f.get("att2", 2)) / 2.0 * (lambda d: d[0] * d[1] + (d[2] - 256 if d[2] > 127 else d[2]))(
            f.get("dice", (1, 4, 0))) for f in near)
        if near and most >= a["hp"]:
            worst = a["name"]
    ok = taken < GATE_SHARE * php and worst is None
    line = "gate: %s (%.1f rounds, est %d HP of %d%s)" % ("weapons" if ok else "spells", rounds, taken, php,
                                                       "; %s could drop" % worst if worst else "")
    return ok, line


class Tactics:
    def __init__(self, log):
        self.log = log
        self.on = False
        # Player 31: the Lead's advice: members with nothing to cast attack by hand (helpless enemies first);
        # OP_MELEE=0 keeps Player 30's QUICK
        self.melee = os.environ.get("OP_MELEE", "1") != "0"
        self.spells = {}         # member -> the spells seen in their CAST list (kept across fights; refreshed at each look)
        # Player 45: (member, spell) of `prep` spells begun in this run of CONTINUE BATTLE rounds, and the round (the
        # CONTINUE count) the last was begun in; kept across reset() (each continued round is a fight to player.py),
        # cleared at CONTINUE BATTLE NO
        self.prep_cast = set()
        self.prep_round = -1
        self.fight_no = 0        # Player 46: fights seen (key turns' file names)
        self.reset()

    def reset(self):
        """A new fight."""
        self.cast = {}           # spell -> times ordered this fight (Prayer, Bless once)
        self._gate_last = None   # Player 84: the gate's line again in every fight
        self.held = set()        # figures given Hold Person (not tried again)
        self.slept = {}          # Player 35: figure -> Sleeps aimed at it this fight
        self.sleep_aims = []     # Player 58: the squares Sleeps were aimed at this fight
        self.slowed = set()      # Player 33: figures inside a Slow's reach (not aimed at again)
        self.order = None        # [member, spell, pages turned] while CAST's list is up
        self.scan = None         # aim: entries with TARGET seen
        self.refused = set()     # (member, spell) refused this turn (not in the list, nowhere to aim)
        self.unreach = {}        # Player 34: (member, spell) -> the member's turns left to skip it (nowhere to aim)
        self.last_member = None
        self.party_n = 0
        self.reach = {}          # member -> this turn's attack: "none" (nothing in reach), "done", "hit"
        self.idle = {}           # member -> turns in a row with nothing in reach
        self.guard = None        # the member whose DONE asked for GUARD
        self.bandage = None      # Player 34: the member whose DONE asked for BANDAGE
        self.turned = set()      # Player 32: members who tried TURN this fight
        self.move = None         # Player 35: the member walking toward an enemy (MOVE): {member, goal, tries}
        self.moved = set()       # Player 35: members who have walked this turn (one MOVE a turn)
        self.fx_logged = False
        self.fidle = {}          # Player 36: walks to the focus figure this fight, per member
        self.use = None          # Player 37: a scroll USE under way: {member, spell, tried rows}
        # Player 82 (p82f1: 7:17's last scene, Hassad and his guards LOAD_CHARed onto the party's side, ECL7 block 17
        # 0x9A74: DURGIN's blows went to HASSAD, "the weakest", and the game asked ATTACK ALLY twice): a figure the game
        # called an ally, and every figure of its name, is no foe for the rest of the fight
        self.allies, self.ally_names, self.ally_seen, self.ally_refused = set(), set(), {}, {}
        self.fell = set()        # Player 82: the members who fell to 0 HP in this fight (the walk's down rule)
        self.use_off = set()     # Player 37: members whose readied scrolls have none of their spells left (this fight)
        self.holding = set()     # Player 38: members standing on a fallen focus figure's square (OP_HOLDDOWN)
        self.clouds = set()      # Player 42: the cells of this fight's Stinking Clouds (no member walks in)
        self.round = 1           # Player 45: the fight's round (a member's second menu starts the next)
        self.rseen = set()
        self.item_aim = None     # Player 45: an item's aim under way: (spell, aim word)
        self.fight_no = getattr(self, "fight_no", 0) + 1
        self.kt_asked = set()    # Player 46: (fight, round) key turns asked
        self.orders = {}         # Player 46: member -> his order from the last key turn, until used (field.parse_orders)
        self.contact_seen = False
        self.kt_prev = None      # Player 47: (party down, foes held, foes' memorized counts) at the last menu
        self.kt_why = []         # Player 47: key-turn events since the last key turn
        self.kt_r1 = None        # Player 47: the fight's first round with foes
        self.kt_reason = ""
        self.cell_aim = {}       # Player 46: member -> the cells his ordered spell or item aims at, in turn
        self.menus = set()       # Player 46: members whose menus came this fight

    def _edge_path(self, p, me, bad=()):
        """Player 42 (OP_FLIGHT): the shortest walk from the member's cell to any cell on the field's border (x 0 or
        49, y 0 or 24), 8 directions, through no wall and no other figure's cell; [] if none."""
        figs, party, foes = self._sides(p)
        block = walls(p.g.mem) | {c for f in figs if f["name"] != me["name"] and (_up(f) or f["n"] <= self.party_n)
                                  for c in cells(f)} | set(bad) | getattr(self, "clouds", set())
        start = (me["x"], me["y"])
        prev, q = {start: None}, [start]
        for c in q:
            if c != start and (c[0] in (0, 49) or c[1] in (0, 24)):
                path = []
                while c:
                    path.append(c)
                    c = prev[c]
                return path[::-1]
            for _k, dx, dy in DIRS:
                n = (c[0] + dx, c[1] + dy)
                if 0 <= n[0] < 50 and 0 <= n[1] < 25 and n not in prev and n not in block:
                    prev[n] = c
                    q.append(n)
        return []

    # -- reading -------------------------------------------------------------------------------------------
    def _sides(self, p):
        figs = figures(p.g.mem)
        names = [m[0] for m in p.g.party()]
        self.party_n = len(names)
        party = [f for f in figs if f["n"] <= self.party_n]
        al, aln = getattr(self, "allies", set()), getattr(self, "ally_names", set())
        foes = [f for f in figs if f["n"] > self.party_n and _up(f) and f["n"] not in al and f["name"] not in aln]
        return figs, party, foes

    # -- the menu: choose the member's order ----------------------------------------------------------------
    def choose(self, member, p):
        """The spell this member should cast now, or None. Player 85: the doctrine's order (doctrine.py) when it is a
        cast (its cells kept for the MANUAL aim); between waves the camp's `prep` spells first."""
        figs, party, foes = self._sides(p)
        me = next((f for f in party if f["name"] == member), None)
        if me is not None and not foes and PREP:
            self._party = party
            for spell in PREP:
                if PREP_IDS.get(spell) in me.get("memo", b"") and (member, spell) not in self.refused \
                        and self._prep_ok(member, spell):
                    return spell
        if me is None:
            return None
        o = self._doctrine(member, p, figs, party, foes)
        if o["do"] == "cast":
            if o.get("cells"):
                self.cell_aim[member] = [tuple(c) for c in o["cells"]]
            return o["what"]
        return None

    # -- Player 85: the doctrine (docs/strategy/doctrine.md) decides; the rest of this file presses its keys --------
    def _spellbook(self, f):
        """{SPELL: (count, range)} from a figure's memorized ids."""
        spell_range("BLESS", None)
        out = {}
        for b in f.get("memo", b""):
            if 0 < b <= len(_NAMES):
                nm = _NAMES[b - 1]
                c = out.get(nm, (0, spell_range(nm, f) or 0))
                out[nm] = (c[0] + 1, c[1])
        return out

    def _doc_state(self, member, p, figs, party, foes):
        st = {"spells_by_name": {f["name"]: self._spellbook(f) for f in party if _up(f)},
              "spare": list(SPARE) + [s for (m, s) in self.refused if m == member],
              "held_at": getattr(self, "held_at", {}), "mturns": getattr(self, "mturns", 0),
              "allies": sorted(getattr(self, "ally_names", set())),
              # Player 92 (p92a1: a guild THIEF, figure 13, refused twice (an ally by number, not by name: his
              # fellows are the Fire Knives' thieves) stayed a foe to the doctrine: the fighters were ordered onto
              # him round after round and guarded): the ally figures by number too
              "ally_n": sorted(getattr(self, "allies", set())),
              "prayed": bool(self.cast.get("PRAYER")),
              "advance": list(ADVANCE) if ADVANCE_SET else []}
        if GATE and foes:
            ok, line = gate(party, foes)
            if line and line.split(" (")[0] != getattr(self, "_gate_last", None):
                self._gate_last = line.split(" (")[0]
                try:
                    p.note("tactics", line)
                except Exception:
                    pass
            st["cheap"] = ok
        return st

    def _snap(self, figs, p):
        try:
            ws = sorted(walls(p.g.mem))
        except Exception:
            ws = []
        return {"title": "", "figs": figs, "party_n": self.party_n, "walls": ws, "clouds": sorted(self.clouds),
                "spells": {}}

    def _doctrine(self, member, p, figs=None, party=None, foes=None, nospell=False):
        if figs is None:
            figs, party, foes = self._sides(p)
        st = self._doc_state(member, p, figs, party, foes)
        if nospell:
            st["spells_by_name"] = dict(st["spells_by_name"], **{member: {}})
        try:
            st["ranged"] = {member: _ranged(p.g.mem, member)}
        except Exception:
            pass
        o = doctrine.decide(self._snap(figs, p), member, st)
        self.log("DOCTRINE %s: %s %s %s (%s)" % (member, o["do"], o.get("what", ""),
                                                  " ".join("%d,%d" % tuple(c) for c in o.get("cells", ())),
                                                  o.get("why", "")))
        return o

    def _prep_ok(self, member, spell):
        """Player 45: a `prep` spell not begun yet in these CONTINUE rounds (Haste once per caster, the rest once)."""
        if spell in PER_CASTER:
            return (member, spell) not in self.prep_cast
        if spell in STANDING and any(STANDING[spell] in f.get("fx", ()) for f in getattr(self, "_party", ()) if _up(f)):
            return False               # already on the party (a Prayer from the fight still running)
        return not any(s == spell for _, s in self.prep_cast)

    def _prep_left(self, party):
        """Player 45: (member, spell) of `prep` spells an up member still has to begin."""
        self._party = party
        return [(f["name"], s) for f in party if _up(f) for s in PREP
                if PREP_IDS.get(s) in f.get("memo", b"") and (f["name"], s) not in self.refused and self._prep_ok(f["name"], s)]

    def _due_use(self, member, foes, me=None, skip=()):
        """Player 45: this member's first `uses` line due now (see USES), or None (skip: lines passed over this turn)."""
        for u in USES:
            if id(u) in skip:
                continue
            if u["done"] or u["member"] != member or u.get("wait_round") == self.round:
                continue
            if u.get("hurt") and (me is None or me["hp"] > u["hurt"]):
                continue           # `hurt=<hp>`: only once the member is down to that
            if u["when"] == "cont":
                if not foes:
                    return u
                continue
            if not foes or self.round < u["round"]:
                continue
            if u["vs"] and not any(u["vs"] in f["name"].upper() for f in foes):
                continue
            return u
        return None

    def _haste_points(self, party):
        """Player 39: party figures to aim Haste at, the one with most advance fighters (then members) within 2 first."""
        up = [f for f in party if _up(f)]
        fighters = [f for f in up if f["name"].upper() in ADVANCE]
        if not fighters:
            return []
        # Player 45 (`prep`: a Haste per caster): the fighters not hasted yet, when there are any
        fighters = [f for f in fighters if 39 not in f.get("fx", ())] or fighters
        best = []
        for f in up:
            k = sum(1 for g in fighters if _dist(f, g) <= 2)
            m = sum(1 for g in up if _dist(f, g) <= 2)
            if k:
                best.append((-k, -m, f["n"]))
        return [b[-1] for b in sorted(best)]

    def targets(self, spell, me, party, foes):
        """Figures to aim at, best first ([] none worth it; None: on the caster)."""
        # Player 49 (Jeremy 2026-11-23 07:33, his two lessons, playbook as folded by the Lead): Sleep the biggest 3x3
        # and disable the most attacks first both hold; which line comes first depends on whether the enemy's front
        # or back line is the more dangerous. The disablers below (HOLD PERSON: those in contact first; STINKING
        # CLOUD: those touching us first; SLEEP: the biggest bunch) favour the front line; a back line of casters
        # worse than the front would want its own order (no rewrite yet)
        if spell in ("PRAYER", "BLESS", "POTION", "SHIELD"):
            return None
        if spell == "INVISIBILITY, 10' RADIUS":
            # Player 80 (p80b1: "can reach none of its targets": the foes were tried): touch, on the caster (the Lead's
            # 19:11: NESSA casts it off in a band's round 1 to free the slot for a second Fireball)
            return None
        if spell == "HASTE":
            return self._haste_points(party)
        if spell == "CURE LIGHT WOUNDS":   # Player 38: the most hurt members first (touch: the scan finds who is near)
            return [f["n"] for f in sorted(_hurt(party), key=lambda f: f["hp"] - f["max"])]
        mages = sorted([f for f in foes if _is_mage(f)], key=lambda f: f["hp"])
        # Player 41 (p41d5: four Hold Persons at Tyranthraxus, a 2x2 figure): a figure over one square is no person
        persons = [f for f in foes if not _not_person(f) and f.get("fp", 1) == 1]
        if spell in ("HOLD PERSON", "STINKING CLOUD", "SLEEP"):
            # Player 32 (p32a1: Sleep thrown at 4:10's skeletons): the undead take no Sleep, Hold or poison cloud
            foes = [f for f in foes if not _is_undead(f)]
            mages = [f for f in mages if not _is_undead(f)]
            persons = [f for f in persons if not _is_undead(f)]
        if spell == "HOLD PERSON":
            # Player 48 (the guards' rules, from Plan 5): every person, those in contact with a member first, then
            # the mages, then the nearest; not the helpless, nor one picked in the last 10 member turns (its hold not
            # gone off yet, or its save not seen yet)
            mt = getattr(self, "mturns", 0)
            pk = getattr(self, "held_at", {})
            up = [a for a in party if _up(a)]
            ok = [f for f in persons if not helpless(f) and mt - pk.get(f["n"], -99) >= 10]
            # Player 76: a focus kind first (the temple's MACE, a cleric the name test doesn't call a mage)
            return [f["n"] for f in sorted(ok, key=lambda f: (not _focus(f), min((_dist(a, f) for a in up), default=99) > 1,
                                                              not _is_mage(f), _dist(me, f) if me else 0))]
        if spell == "FIREBALL":        # Player 35: the biggest bunch (2 or more), no party member within 2 of it
            best = []
            for f in foes:
                if any(_up(a) and _dist(a, f) <= FBCLEAR - 1 for a in party) or (me and _dist(me, f) > 9):
                    continue
                k = sum(1 for g in foes if _dist(g, f) <= 1)
                # Player 37: two foes or fewer, a focus kind among them (the graveyard's spectres): one is enough
                need = 1 if len(foes) <= 2 and any(_focus(g) for g in foes) else 2
                if k >= need:
                    best.append((-k, f["n"]))
            return [n for _, n in sorted(best)]
        if spell == "STINKING CLOUD":  # the biggest bunch with no party member in its area
            # Player 41 (Guide 6's request): the cloud is 2x2, the aimed square and the squares right, below and
            # below-right (seen, Combat Chat 34), not a 3x3 around it: with a troll beside a member the 3x3 never
            # found a free aim (p38-p39: kobold bunches only)
            best = []
            self.cloud_cell = {}
            for f in foes:
                if me and _dist(me, f) > 6:
                    continue
                # Player 63 (p63d1: OSRIC on the contact troll's lower cell, so its corner's 2x2 was never clear): every
                # cell of the figure is tried as the aim (the cursor must stand on a figure to TARGET), its best kept
                fb = None
                for c in cells(f):
                    area = {(c[0] + dx, c[1] + dy) for dx in (0, 1) for dy in (0, 1)}
                    if any(_up(a) and area & set(cells(a)) for a in party):
                        continue
                    if area & getattr(self, "clouds", set()):
                        continue           # Player 48 (the guards' rules): no two clouds overlapping
                    inside = [g for g in foes if area & set(cells(g)) and not helpless(g)]
                    k = len(inside)
                    kf = sum(1 for g in inside if _focus(g))
                    # Player 48 (the guards' rules): the foes touching our members first
                    kt = sum(1 for g in inside if any(_up(a) and _dist(a, g) <= 1 for a in party))
                    if (k >= 2 or kf) and (fb is None or (-kf, -kt, -k) < fb[:3]):
                        fb = (-kf, -kt, -k, c)
                if fb is not None:
                    self.cloud_cell[f["n"]] = fb[3]
                    best.append(fb[:3] + (f["n"],))
            return [b[-1] for b in sorted(best)]
        if spell == "SLOW":            # Player 33 (spell sheet): no save; the strongest not slowed yet, so its
            # reach (the caster's level in figures nearest the aim point) takes the big hitters
            return [f["n"] for f in sorted(foes, key=lambda f: (not _is_large(f), -f["hp"])) if f["n"] not in self.slowed]
        if spell == "MAGIC MISSILE":   # the mages (weakest first), the drainers (Player 32), then the weakest
            dr = [f["n"] for f in sorted(foes, key=lambda f: f["hp"]) if _is_drainer(f) and not _is_mage(f)]
            return [f["n"] for f in mages] + dr + [f["n"] for f in sorted(foes, key=lambda f: f["hp"])
                                                    if not _is_mage(f) and f["n"] not in dr]
        if spell == "SLEEP":           # (Player 30, the horde) the biggest bunch of small figures, as Stinking Cloud;
            best = []                  # else any person (the wall's aides)
            # Player 40 (p40c1: LIRA's and ELWEN's Sleeps at the finale's 8th-level guards, the horde order's first):
            # Sleep takes nothing above 4 hit dice: a level in the name over 4, or over 36 HP at full (4d8+4)
            # Player 58 (the Lead's 09:35, Jeremy's won army line: Sleeps "aimed deep into the crowd, up to ten squares
            # off, never on the same clump"; p57i8 stacked two): the reach is the spell's (START.EXE: 7 at MU1, 11 at
            # MU2), at most 10, not 6; the sleepers already down neither count in a bunch nor are aimed at; no aim
            # within 2 of a Sleep laid this fight (their 3x3 areas would overlap)
            reach = min(spell_range("SLEEP", me) or 6, 10) if me else 99
            # Player 61: with a level on the record (`_sleepable`), any kind of foe at level 4 or less (the ogres);
            # without one, the small persons as before
            persons = [f for f in foes if (f.get("lv", 0) > 0 or f in persons) and _sleepable(f) and not helpless(f)]
            laid = getattr(self, "sleep_aims", [])
            # Player 61 (p61k1-l2: the Slums' 2x2 ogres touched the line from round 1, so no Sleep was ever aimed): the
            # spell catches every figure within 1 of the aimed cell (the figure's own x,y; Talonius' TargetArea), so a
            # member is kept out of that 3x3 (poolrad.md section 3), not merely away from the figure's whole body
            for f in persons:
                if any(_up(a) and _dist(a, {"x": f["x"], "y": f["y"]}) <= 1 for a in party) \
                        or (me and _dist(me, f) > reach) \
                        or self.slept.get(f["n"], 0) >= 2 \
                        or (f.get("lv", 0) <= 4
                            and any(max(abs(f["x"] - x), abs(f["y"] - y)) <= 2 for x, y in laid)):
                    continue
                # Player 67 (the Lead's 02:18 answer to Player 66, Norris: p66p1's Sleeps went on the kobolds, the
                # 3-attack lizard men stayed up): the bunch with the most hit dice Sleep can take (the levels on
                # the records, summed), the figures' count only on a tie
                # Player 69 (p69d2, m1: MIRA's first Sleep at 4:2's ogre, a level-5 monster costing 10 of the 4d4
                # pool, its hobgoblins left awake): the hit dice the spell is expected to take, the original's pool
                # spent greedily in target order (Talonius' SleepHandler: level 0-1 costs 1, 2 2, 3 4, 4 6, a level-5
                # monster 10, else 20); the figures' order taken as the target order
                hd = _sleep_ev([g for g in persons if _dist(g, f) <= 1])
                k = sum(1 for g in persons if _dist(g, f) <= 1)
                best.append((-hd, -k, f["n"]))
            # Player 35 (p35c3: four Sleeps at one aide, none took): a lone figure at most twice a fight
            return [b[-1] for b in sorted(best)] or [f["n"] for f in persons if not _is_mage(f)
                                                    and self.slept.get(f["n"], 0) < 2]
        return [f["n"] for f in sorted(foes, key=lambda f: _dist(me, f))]

    def answer(self, scr, st, p):
        """One key for a tactical screen, or None (the plan's other rules go on)."""
        b = st["bottom"]
        if b.replace(" ", "").startswith("FLEE:YES") and FLIGHT:
            # Player 42 (p42f4): a step off the field's edge asks FLEE: YES NO (seen in DOSBox)
            self.log("TACTICS %s flees the field" % (self.move or {}).get("member", "?"))
            self.move = None
            return "y", "tactics: flight: FLEE YES"
        if b.startswith("CONTINUE BATTLE"):
            try:
                figs, party, foes = self._sides(p)
            except Exception:
                party, foes = [], [1]
            # Player 89 (p89d1: two guards charmed by NESSA (effect 11; ATTACK ALLY? on a blow) stood when the fight
            # ended; counted as foes, CONTINUE BATTLE went NO and Tyranthraxus came with the party half cured): a
            # charmed figure is on our side
            if foes != [1]:
                foes = [f for f in foes if 11 not in f.get("fx", ())]
            n = getattr(self, "continued", 0)
            dying = any(f["status"] == 5 for f in party)
            cures = any(_up(f) and CLW in f.get("memo", b"") for f in party)
            # Player 45: `prep` spells still to begin, one begun in the round just ended (it goes off at the caster's
            # next turn), or a `uses ... cont` item still to use: on, past CONTINUE's cap by 3 at most
            prep = [] if foes else self._prep_left(party)
            uses = [] if foes else [u for u in USES if not u["done"] and u["when"] == "cont"
                                    and any(_up(f) and f["name"] == u["member"] for f in party)]
            going = self.prep_round == n
            if not foes and self.prep_cast and not prep and not uses and not going and not dying:
                # Player 45 (p45i3: three idle cure rounds after the last prep spell ran Haste down: only ARN was
                # still hasted when Tyranthraxus came): once the prep is cast, on into the next fight
                cures = False
            if not foes and ((n < CONTINUE and (dying or (cures and _cure_due(party))))
                             or (n < CONTINUE + 3 and (prep or uses or going))):
                self.continued = n + 1
                self.log("TACTICS CONTINUE BATTLE YES (%d): %s%s" % (self.continued, ", ".join(
                    "%s %d/%d" % (f["name"], f["hp"], f.get("max", 0)) for f in party),
                    "; prep %s, uses %s%s" % (prep, ["%s %s" % (u["member"], u["item"]) for u in uses],
                                              ", a prep spell going off" if going else "")
                    if (prep or uses or going) else ""))
                return "y", "tactics: CONTINUE BATTLE YES (round %d: cures, bandages, prep)" % self.continued
            self.continued = 0
            if self.prep_cast:
                self.log("TACTICS prep done: %s" % sorted(self.prep_cast))
            self.prep_cast, self.prep_round = set(), -1
            return "n", "tactics: CONTINUE BATTLE NO"
        if b.startswith("ABORT SPELL?"):
            # the original after an aim's EXIT (seen, p30b1): a spell with nowhere to go is given up
            self.scan = None
            return "y", "tactics: ABORT SPELL? YES (no target in reach)"
        if self.use and b.split()[:1] == ["READY"] and "USE" in b.split():
            return self._use_items(st, p)
        if self.use and b.split()[:1] == ["READY"] and "USE" not in b.split() and "EXIT" in b.split():
            # Player 63 (p63c2: VOSS in a Stinking Cloud, effect 30: his items page had no USE and the tool stalled):
            # no item can be used this turn: EXIT; the `uses` line waits for a later round
            u = self.use.get("item") if isinstance(self.use.get("item"), dict) else None
            if u is not None:
                u["wait_round"] = self.round
            self.log("TACTICS %s's items page has no USE: EXIT" % self.use.get("member"))
            self.use = None
            return "e", "tactics: no USE on the items page: EXIT"
        if b.startswith("CHOOSE SPELL:") and self.use and not self.order:
            # (the scroll's page after _spell_list found no such spell on it: EXIT back to the items)
            return "e", "tactics: not on this scroll: EXIT"
        if b.startswith("CHOOSE SPELL:") and self.order:
            return self._spell_list(st, p)
        if b.startswith("AIM:") and not self.order and getattr(self, "shot", None) and "SPELL:" not in st["rows"][23]:
            # Player 35 (p35d3: a bow shoots twice a round): AIM comes back for the second arrow
            self.order, self.far, self.scan = [self.shot, "ATTACK", 0], True, None
            self.shot = None
            self.log("TACTICS %s's second shot" % self.order[0])
        if b.startswith("AIM:") and not self.order and not getattr(self, "blow", None) and not getattr(self, "shot", None) \
                and not getattr(self, "scroll_aim", None) and "SPELL:" not in st["rows"][23]:
            # Player 39 (p39b3: an AIM with no order after DORN's blow; the tool stopped): the attacker is the aim
            # list's first figure (the caster's / attacker's own entry): his blow
            try:
                lst, _ = aim_list(p.g.mem)
                me = next((f for f in figures(p.g.mem) if lst and f["n"] == lst[0]), None)
                if me and me["n"] <= self.party_n:
                    self.blow = me["name"]
            except Exception as e:
                self.log("TACTICS an AIM with no order, unreadable: %s" % e)
        if b.startswith("AIM:") and not self.order and getattr(self, "blow", None) and "SPELL:" not in st["rows"][23]:
            # Player 39 (p39b1: hasted ELWEN's AIM came back after her blow and the tool stopped): a hasted member's
            # second blow, as the bow's second shot
            self.order, self.far, self.scan = [self.blow, "ATTACK", 0], False, None
            self.blow = None
            self.log("TACTICS %s's second blow" % self.order[0])
        if b.startswith("AIM:") and self.order and self.order[1] == "ATTACK" and getattr(self, "ally_no", 0) >= 2:
            member = self.order[0]
            self.order, self.scan, self.ally_no = None, None, 0
            self.reach[member] = "none"
            self.blow = self.shot = None
            return "e", "tactics: %s: the aim twice on a member (ATTACK ALLY): EXIT" % member
        if b.startswith("AIM:") and self.order and self.order[1] == "ATTACK":
            if getattr(self, "far", False):
                return self._aim_shoot(st, p)
            return self._aim_attack(st, p)
        if b.startswith("AIM:") and (self.order or "SPELL:" in st["rows"][23] or getattr(self, "scroll_aim", None)):
            return self._aim(st, p)
        if b.startswith("(USE CURSOR KEYS)") and self.scan:
            return self._aim(st, p)
        if b.startswith("ATTACK ALLY"):
            # Player 43 (p43f5: CEDRIC's TARGET on "figure 8" asked ATTACK ALLY 130 times in one turn: the aim count
            # put a member there): the second in a turn ends the attack's aim (the member guards)
            self.ally_no = getattr(self, "ally_no", 0) + 1
            self.log("TACTICS ATTACK ALLY? NO (%d this turn)" % self.ally_no)
            sc = self.scan or {}
            if sc.get("cand"):
                f = sc["cand"][0][1]
                if not hasattr(self, "allies"):
                    self.allies, self.ally_names = set(), set()
                # Player 87 (p87a1 508.8 s, p87f1 945.5-946.6 s: one refused aim at a kobold, then two at two nomads,
                # made every KOBOLD / NOMAD "no foe" and the fights stalled with foes standing: the game asks ATTACK
                # ALLY when the aim lands on one of ours, not only on a real ally): a figure is an ally only after two
                # refusals on it, a name only once two of its figures are (Player 82's Hassad and his guards)
                refused = getattr(self, "ally_refused", {})
                refused[f["n"]] = refused.get(f["n"], 0) + 1
                self.ally_refused = refused
                if refused[f["n"]] >= 2:
                    self.allies.add(f["n"])
                    seen = getattr(self, "ally_seen", {})
                    seen.setdefault(f["name"], set()).add(f["n"])
                    self.ally_seen = seen
                    # Player 92 (p92a2: two guild THIEFs refused among the Fire Knives' own THIEFs made every THIEF
                    # an ally, and three enemy thieves left standing stalled the fight): not a name whose figures
                    # have fallen in this fight (a name shared with foes)
                    fell = [g for g in figures(p.g.mem) if g["n"] > getattr(self, "party_n", 6)
                            and g["name"] == f["name"] and not _up(g)]
                    if len(seen[f["name"]]) >= 2 and not fell:
                        self.ally_names.add(f["name"])
                self.log("TACTICS figure %d %s refused (%d)%s%s" % (
                    f["n"], f["name"], refused[f["n"]], ": an ally, no foe this fight" if f["n"] in self.allies else "",
                    " (and every %s)" % f["name"] if f["name"] in self.ally_names else ""))
                # (this turn's aim drops the refused figure; a later turn may try it once more)
                sc["cand"] = [c for c in sc["cand"] if c[1]["n"] != f["n"] and c[1]["n"] not in self.allies
                              and c[1]["name"] not in self.ally_names]
                self.ally_no = 0      # (the aim goes on to the next foe, not EXIT)
            return "n", "tactics: ATTACK ALLY: NO"
        if getattr(self, "mt", None) and ("MOVE LEFT" in b or "MOVE/ATTACK" in b):
            return self._move_test(st, p)
        if self.move and ("MOVE LEFT" in b or "MOVE/ATTACK" in b):
            return self._move_step(st, p)
        if b.startswith("MOVE/ATTACK"):
            # Player 35 (p35c2: a MOVE screen the tool didn't open, after LIRA's DONE with a bow): back to the menu
            self.log("TACTICS a MOVE screen not asked for: Esc")
            return "esc", "tactics: MOVE not asked for: Esc"
        if self.bandage and "BANDAGE" in b.split() and ("DELAY" in b.split()):
            # Player 34: DONE's menu ([GUARD] DELAY QUIT [BANDAGE] SPEED EXIT; BANDAGE only with someone dying: the
            # original's, as ours' combat_screen.gd): BANDAGE takes the first dying member
            self.log("TACTICS %s bandages %s" % (self.bandage, self.dying_name))
            self.bandage = None
            return "b", "tactics: BANDAGE"
        if self.bandage and "DELAY" in b.split():
            self.log("TACTICS %s: no BANDAGE in DONE's menu (%s)" % (self.bandage, b))
            self.bandage = None
            return "e", "tactics: no BANDAGE: EXIT"
        if getattr(self, "quitting", None) and "QUIT" in b.split():
            self.log("TACTICS %s quits (ordered)" % self.quitting)
            self.quitting = None
            return "q", "tactics: QUIT"
        if getattr(self, "delaying", None) and "DELAY" in b.split():
            self.log("TACTICS %s delays (ordered)" % self.delaying)
            self.delaying = None
            return "d", "tactics: DELAY"
        if b.startswith("GUARD DELAY") and self.guard:
            self.log("TACTICS %s guards" % self.guard)
            self.guard = None
            return "g", "tactics: GUARD"
        if self.guard and b.startswith("DELAY"):
            # Player 35: no GUARD with a missile weapon (ours' combat_screen.gd, from the lab): DELAY
            # Player 76 (p76l1, the troll room with every troll down: FAELAR's bow turn came back to him after each
            # DELAY, the round never ended): a second DELAY in a row by the same member QUITs (ends his turn)
            last = getattr(self, "_delayed", None)
            self._delayed = self.guard
            if last == self.guard:
                self.log("TACTICS %s quits (his DELAY came back to him)" % self.guard)
                self.guard = None
                self._delayed = None
                return "q", "tactics: QUIT"
            self.log("TACTICS %s delays (no GUARD with a bow)" % self.guard)
            self.guard = None
            return "d", "tactics: DELAY"
        if scr["kind"] != "combat":
            return None
        member = scr.get("member", "")
        if member and member != getattr(self, "_delayed", None):
            self._delayed = None     # Player 76: another member's turn between two DELAYs
        self.order = None
        self.scan = None
        self.shot = None
        self.blow = None
        self.scroll_aim = None
        lc = live_clouds(p.g.mem)
        if lc is not None:
            if lc != self.clouds:
                self.log("TACTICS clouds (the map): %s" % (sorted(lc) or "none"))
            self.clouds = lc         # Player 63: the clouds standing now, not every cloud cast this fight
        try:
            figs, party, foes = self._sides(p)
            self.log("TACTICS state at %s's menu: party %d up %d HP; enemies %d up %d HP (%s)" % (
                member, sum(1 for f in party if _up(f)), sum(f["hp"] for f in party),
                len(foes), sum(f["hp"] for f in foes),
                ", ".join("%d:%s %d @%d,%d/%d" % (f["n"], f["name"][:6], f["hp"], f["x"], f["y"], f["fp"])
                          for f in foes)))
            # Player 62: the foes' highest level (record +0x73: what Sleep's pool is spent by), when it changes
            lline = ", ".join("%d:%s L%d R%d [%s]" % (f["n"], f["name"][:6], f.get("lv", 0), f.get("race", 0),
                                                   f.get("raw72", "")) for f in foes)
            if lline != getattr(self, "lv_logged", None):
                self.lv_logged = lline
                self.log("TACTICS foe levels (+0x73): %s" % lline)
            # Player 50: each member's HP and square when they change (who a breath caught: the original's text isn't logged)
            pline = ", ".join("%s %d @%d,%d" % (f["name"], f["hp"], f["x"], f["y"]) for f in party)
            # Player 82 (p82w1: NESSA fell to 0 under the stirges, a CONTINUE BATTLE cure stood her at 6, and the walk's
            # down rule, which looks after the fight, never saw her): who fell to 0 in this fight
            self.fell = getattr(self, "fell", set()) | {f["name"] for f in party if f["hp"] <= 0}
            if pline != getattr(self, "party_logged", None):
                self.party_logged = pline
                self.log("TACTICS party HP: %s" % pline)
            me = next((f for f in party if f["name"] == member), None)
            if me:
                self.log("TACTICS %s at %d,%d/%d%s" % (member, me["x"], me["y"], me["fp"], (
                    " effects %s" % ",".join("%d" % e for e in me.get("fx", ()))) if USES or PREP else ""))
            if self.cast.get("HASTE"):
                # Player 39: who carries Haste (effect 39) since it was cast
                self.log("TACTICS hasted: %s" % (", ".join(f["name"] for f in party if 39 in f.get("fx", ())) or "none"))
            if not getattr(self, "fx_logged", False):
                # Player 33: the party's standing effects at the fight's first menu (a camp's Bless, Prayer...)
                self.fx_logged = True
                self.log("TACTICS party effects: %s" % "; ".join(
                    "%s %s" % (f["name"], ",".join("%d" % e for e in f.get("fx", ())) or "-") for f in party))
        except Exception as e:
            self.log("TACTICS state unreadable: %s" % e)
        if member != self.last_member:
            # Player 34 (p34e1-e5: ELWEN and CEDRIC began an unreachable Hold Person every turn, then ABORT): a spell
            # with nowhere to aim stays refused for the member's next two turns, not only this one
            self.refused = {r for r in self.refused if r[0] != member or self.unreach.get(r, 0) > 0}
            for r in [r for r in self.unreach if r[0] == member]:
                self.unreach[r] -= 1
            self.reach.pop(member, None)
            self.moved.discard(member)
            self.move = None            # Player 35: a MOVE that ended the turn (a blow struck by a step)
            self.last_member = member
            self.mturns = getattr(self, "mturns", 0) + 1     # Player 43: member turns this fight (Plan 5's holds)
            self.ally_no = 0
            self.stepped = set()
            if member in self.rseen:     # Player 45: a member's second menu: the next round
                self.round += 1
                self.rseen = set()
            self.rseen.add(member)
            self.menus = getattr(self, "menus", set()) | {member}    # Player 46: members whose menus came (the NPC's don't)
            try:
                # Player 85: the turn report's record (turnreport.py): a member's menu, the fight, round, every figure's HP
                import json as _json
                fg = figures(p.g.mem)
                self.log("TURNSTATE " + _json.dumps({
                    "fight": self.fight_no, "round": self.round, "member": member, "party_n": self.party_n,
                    "figs": [[f["n"], f["name"], f["hp"], f["status"], f["x"], f["y"], int(helpless(f))] for f in fg]},
                    separators=(",", ":")))
            except Exception as e:
                self.log("TURNSTATE unreadable: %s" % e)
        items = b.split()
        if KEYTURNS:
            # (p46k3: DORN's Javelin left item_aim set, and LIRA's ordered cloud was aimed as LIGHTNING BOLT: its cells
            # kept out of no walk) a new menu: no item's or scroll's aim under way
            self.use, self.item_aim, self.scroll_aim = None, None, None
            k = self._keyturn(member, items, p)
            if k:
                return k
        if QUICKKINDS and "QUICK" in items:
            # Player 42 (Plan 2's bands: 7:26's stirge swarms took ~6 min each by hand for ~230 XP a member): when every
            # foe standing is of the listed kinds, the member goes QUICK (the computer plays him for the fight)
            try:
                foes = self._sides(p)[2]
            except Exception:
                foes = []
            if foes and all(any(k in f["name"].upper() for k in QUICKKINDS) for f in foes):
                return "q", "tactics: %s on QUICK (only %s left)" % (member, "/".join(sorted({f["name"] for f in foes})))
        if "DONE" in items:
            # Player 34 (p34e1, p34e2: CEDRIC knocked down in Stojanow's west tower bled to death while the fight went
            # on another minute; docs/playbook.md "The dying": bandage the dying at once): a party member dying
            # (status 5) -> this member's turn is DONE, BANDAGE
            try:
                dying = [f for f in self._sides(p)[1] if f["status"] == 5]
            except Exception:
                dying = []
            if dying:
                self.bandage, self.dying_name = member, dying[0]["name"]
                return "d", "tactics: %s will bandage %s: DONE" % (member, dying[0]["name"])
        if "TURN" in items and member not in self.turned:
            # Player 32 (Jeremy, 2026-11-20 01:10): whenever undead are on the field, the clerics turn first (once a
            # fight each)
            try:
                undead = [f for f in self._sides(p)[2] if _is_undead(f)]
            except Exception:
                undead = []
            # Player 57 (the board's standing rule, Jeremy 2026-11-26 16:25: TURN against dangerous undead only;
            # skeletons and zombies are fought, since turned ones run and must be run down): p57i5's TURN on Sokal
            # Keep's skeletons and zombies left the party guarding for 30 rounds while they fled
            if all(any(w in f["name"].upper() for w in WEAK_UNDEAD) for f in undead):
                undead = []
            if undead:
                self.turned.add(member)
                self.log("TACTICS %s turns undead (%s)" % (member, ", ".join(f["name"] for f in undead[:6])))
                return "t", "tactics: %s TURNs undead" % member
        self.use = None
        self.item_aim = None
        if "USE" in items and (REREADY.get(member) or USES):
            try:
                _, party0, foes = self._sides(p)
                me0 = next((f for f in party0 if f["name"] == member), None)
            except Exception:
                foes, me0 = [1], None
            if REREADY.get(member):
                # Player 45: the item unreadied for a USE goes back (READY keeps the turn: the rings, Combat Chat 38)
                self.use = {"member": member, "item": None, "word": REREADY[member], "phase": "reready", "n": 0}
                self.log("TACTICS %s readies %s again" % (member, REREADY[member]))
                return "u", "tactics: %s USE: ready %s again" % (member, REREADY[member])
            u, passed = self._due_use(member, foes, me0), set()
            while u and not u.get("ready"):
                # (p45i1: DORN's Necklace had no clear aim all fight and kept his Javelin from its turn: a line with
                # no aim worth it is passed over this turn, the next due line tried)
                kind, spell = _item_kind(u["item"])
                if spell in ("POTION", None) or not foes:
                    break
                try:
                    fs, party, foes2 = self._sides(p)
                    me = next((f for f in party if f["name"] == member), None)
                    t = self.targets(spell, me, party, foes2) if me else []
                except Exception:
                    t = [1]
                if t:
                    break
                self.log("TACTICS %s's %s: no aim worth it yet (%s)" % (member, u["item"], spell))
                passed.add(id(u))
                u = self._due_use(member, foes, me0, passed)
            if u and u.get("ready"):
                # Player 45 (`uses ... ready`: the guards' Rings of Protection +3 in Tyranthraxus' fight, poolrad.md:
                # USE, the ring lit, READY, EXIT; its AC counts at once and the turn is kept)
                self.use = {"member": member, "item": u, "word": u["item"], "phase": "reready", "n": 0}
                self.log("TACTICS %s readies %s (round %d)" % (member, u["item"], self.round))
                return "u", "tactics: %s USE: ready %s" % (member, u["item"])
            if u:
                if u:
                    self.use = {"member": member, "item": u, "word": u["item"], "phase": "use", "n": 0,
                                "readied": 0, "swapped": False}
                    self.log("TACTICS %s USEs %s (round %d, %s)" % (member, u["item"], self.round, u["when"]))
                    return "u", "tactics: %s USEs %s" % (member, u["item"])
        left = SCROLLS.get(member.upper())
        if "CAST" in items and left:
            # Player 39: a memorized Haste goes before the readied scroll's spell (round 1, the Lead's answer)
            o = self.choose(member, p)
            if o == "HASTE":
                self.order = [member, o, 0]
                self.scan = None
                return "c", "tactics: %s casts %s (before the scroll)" % (member, o)
        if left and "USE" in items and member not in self.use_off and (member, left[0]) not in self.refused:
            try:
                figs, party, foes = self._sides(p)
                me = next((f for f in party if f["name"] == member), None)
                t = self.targets(left[0], me, party, foes) if me else []
            except Exception as e:
                self.log("TACTICS scroll targets unreadable: %s" % e)
                t = []
            if t:
                self.use = {"member": member, "spell": left[0], "tried": set(), "row": None}
                self.log("TACTICS %s uses a scroll: %s (targets %s)" % (member, left[0], t[:4]))
                return "u", "tactics: %s USEs a scroll (%s)" % (member, left[0])
        if "CAST" in items and PREP and not self._sides(p)[2]:
            o = self.choose(member, p)        # the camp's `prep` spells between waves
            if o:
                self.order = [member, o, 0]
                self.scan = None
                return "c", "tactics: %s casts %s" % (member, o)
        if self.melee and ("AIM" in items or "CAST" in items or "MOVE" in items):
            return self._fight(member, items, p)
        return "q", "tactics: %s on QUICK (%s)" % (member, "no spell worth casting" if "CAST" in items else "no CAST")

    def _fight(self, member, items, p):
        """Player 31 (the Lead's advice): a member with nothing to cast attacks by hand: AIM, the aim list scanned for
        the figures TARGET may take (in reach), then the best: a helpless one first (a blow slays it), then the enemy
        magic-users, then the weakest. Nothing in reach: DONE (hold the line, let them come) while an enemy is within
        6 squares, else QUICK (the fight's other figures out of sight: the computer walks to them)."""
        if MOVETEST and not getattr(self, "mt_done", False) and "MOVE" in items:
            # Player 40 (Guide 6's question: does a member stay on a fallen troll's square?): OP_MOVETEST=<key>: the
            # first member with MOVE steps once to a free square, then presses <key>; the logs show where he stands
            figs, party, foes = self._sides(p)
            me = next((f for f in party if f["name"] == member), None)
            taken = {c for f in figs if f is not me and (_up(f) or f["n"] <= self.party_n) for c in cells(f)}
            free = [(min([_dist({"x": me["x"] + dx, "y": me["y"] + dy}, f) for f in foes] or [99]), k, dx, dy)
                    for k, dx, dy in DIRS if (me["x"] + dx, me["y"] + dy) not in taken] if me else []
            if free:
                d, k, dx, dy = max(free)
                self.mt = {"member": member, "step": k, "phase": 0, "from": (me["x"], me["y"]),
                           "to": (me["x"] + dx, me["y"] + dy)}
                self.mt_done = True
                self.log("TACTICS MOVETEST %s at %d,%d: MOVE, %s to %d,%d, then %s" % (
                    member, me["x"], me["y"], k, me["x"] + dx, me["y"] + dy, MOVETEST))
                return "m", "tactics: MOVETEST: %s MOVE" % member
        if FLIGHT and "MOVE" in items and member not in self.moved:
            figs, party, foes = self._sides(p)
            me = next((f for f in party if f["name"] == member), None)
            if me is not None and any(FLIGHT in f["name"].upper() for f in foes):
                path = self._edge_path(p, me)
                self.moved.add(member)
                if path:
                    self.move = {"member": member, "goal": 0, "tries": 0, "blocked": set(), "last": None,
                                 "path": path, "flee": True}
                    self.log("TACTICS %s flees: %d steps to the edge at %d,%d" % (member, len(path) - 1, *path[-1]))
                    return "m", "tactics: %s MOVEs to the field's edge (OP_FLIGHT)" % member
                self.log("TACTICS %s: no way to the field's edge" % member)
        if any(BOSS in f["name"].upper() for f in self._sides(p)[2]):
            # Player 48 (Gold Box Guide 13's (3), Jeremy 2026-11-22 09:00: casters never strike Tyranthraxus; Player
            # 47: ELWEN died in both wins, ordered to strike him): a member with cleric or magic-user levels and
            # nothing to cast steps away from him (the free square within 3 farthest from him), then GUARDs; never AIM
            figs, party, foes = self._sides(p)
            me = next((f for f in party if f["name"] == member), None)
            boss = [f for f in foes if BOSS in f["name"].upper()]
            finish = me is not None and (me.get("cl") or me.get("mu")) and me.get("fi") and BOSS_FINISH > 0 and (
                any(b["hp"] <= BOSS_FINISH for b in boss) or len(foes) == len(boss))
            if finish and "MOVE" in items and member not in self.moved:
                # Player 49 (Q34): the finishing blows: walk to him past the others, strike by stepping in
                goal = min(boss, key=lambda b: (b["hp"], _dist(me, b)))
                self.moved.add(member)
                self.move = {"member": member, "goal": goal["n"], "tries": 0, "blocked": set(), "last": None,
                             "focus": True}
                self.log("TACTICS %s (a caster, fighter levels) goes for %s at %d HP (%d squares, %d foes): "
                         "the finishing blows" % (member, goal["name"], goal["hp"], _dist(me, goal), len(foes)))
                return "m", "tactics: %s MOVEs to strike %s (finishing blows)" % (member, goal["name"])
            if me is not None and (me.get("cl") or me.get("mu")) and not finish:
                if "MOVE" in items and member not in self.moved:
                    taken = {c for f in figs if f is not me and (_up(f) or f["n"] <= self.party_n) for c in cells(f)}
                    bad = taken | walls(p.g.mem) | getattr(self, "clouds", set())
                    here = min(_dist(me, b) for b in boss)
                    opts = []
                    for dx in range(-3, 4):
                        for dy in range(-3, 4):
                            q = (me["x"] + dx, me["y"] + dy)
                            if q in bad or q[0] < 0 or q[1] < 0:
                                continue
                            d = min(_dist({"x": q[0], "y": q[1]}, b) for b in boss)
                            opts.append((d, -max(abs(dx), abs(dy)), q))
                    best = max(opts) if opts else None
                    self.moved.add(member)
                    if best and best[0] > here:
                        q = best[2]
                        self.move = {"member": member, "goal": 0, "tries": 0, "blocked": set(), "last": None,
                                     "square": q, "cells": [q], "flee": True}
                        self.log("TACTICS %s (a caster) steps away from him to %d,%d (%d -> %d squares)" % (
                            member, q[0], q[1], here, best[0]))
                        return "m", "tactics: %s MOVEs away from %s" % (member, boss[0]["name"])
                if "DONE" in items:
                    self.guard = member
                    self.log("TACTICS %s (a caster) guards: no blow sought at him" % member)
                    return "d", "tactics: %s guards (casters never strike him): DONE" % member
        if GOTO and "MOVE" in items and member not in self.moved:
            # Player 41 (Guide 8's Plan 3: the finale's doorway gap and Tyranthraxus by the flight): OP_GOTO="x,y;..."
            # every member with MOVE walks (once a round, no blow on the way) to the nearest free square of the list
            figs, party, foes = self._sides(p)
            me = next((f for f in party if f["name"] == member), None)
            taken = {c for f in figs if f is not me and (_up(f) or f["n"] <= self.party_n) for c in cells(f)}
            free = [q for q in GOTO if q not in taken and q not in walls(p.g.mem)]
            if me is not None and (me["x"], me["y"]) not in GOTO and free:
                q = min(free, key=lambda q: max(abs(q[0] - me["x"]), abs(q[1] - me["y"])))
                self.moved.add(member)
                self.move = {"member": member, "goal": 0, "tries": 0, "blocked": set(), "last": None,
                             "square": q, "cells": [q], "flee": True}
                self.log("TACTICS %s GOTO %d,%d from %d,%d" % (member, q[0], q[1], me["x"], me["y"]))
                return "m", "tactics: %s MOVEs to %d,%d (OP_GOTO)" % (member, q[0], q[1])
        # Player 85: the doctrine decides (doctrine.py); here only its keys. A cast needs CAST on the menu (a caster
        # hit before his turn has none: the doctrine again without spells); a walk needs MOVE and none yet this turn
        if not self.reach.get(member):
            figs, party, foes = self._sides(p)
            nospell = "CAST" not in items
            # Player 144 (Combat 136's dr136b: ALWYN's CAST of CURE LIGHT WOUNDS, 'c' 20 times on an unchanged screen
            # stopped the run): CAST on the menu that three 'c's in a row left unchanged is refused: no spell this turn
            last = getattr(p, "last_sig", None)
            if not nospell and last and last[0] == "c" and getattr(p, "same", 0) >= 2 \
                    and tuple(p.g.last["rows"].values()) == last[1]:
                nospell = True
                self.log("TACTICS %s: CAST refused (3 'c's, the screen unchanged): the doctrine without spells" % member)
            o = self._doctrine(member, p, figs, party, foes, nospell=nospell)
            if o["do"] == "cast":
                self.cast[o["what"]] = self.cast.get(o["what"], 0) + 1
                self.order = [member, o["what"], 0]
                self.scan = None
                if o.get("cells"):
                    self.cell_aim[member] = [tuple(c) for c in o["cells"]]
                return "c", "tactics: %s casts %s (%s)" % (member, o["what"], o.get("why", ""))
            if o["do"] in ("hold", "move", "attack") and "MOVE" in items and member not in self.moved:
                me = next((f for f in party if f["name"] == member), None)
                # Player 86: an attack order waits for AIM only when its target is in reach (a fighter ordered to a
                # boar fighting on walks past the kobolds beside him)
                adj = me is not None and any(_dist(me, f) <= 1 for f in foes
                                             if o["do"] != "attack" or not o.get("cells")
                                             or tuple(o["cells"][0]) in cells(f))
                # (p85e1: GARRET's AIM picked a kobold over the troll the doctrine named) an adjacent target goes to AIM
                # as the preferred figure
                self.want = (member, tuple(o["cells"][0])) if o["do"] == "attack" and o.get("cells") else None
                if not (o["do"] == "attack" and adj):
                    r = self._do_order(member, {"do": o["do"], "what": "", "cells": [tuple(c) for c in o["cells"]],
                                                "near": o.get("near")}, items, p, figs, party, foes)
                    if r:
                        return r
            if o["do"] == "guard" or (o["do"] in ("hold", "move") and member in self.moved):
                if "DONE" in items:
                    self.guard = member
                    return "d", "tactics: %s guards (%s): DONE" % (member, o.get("why", ""))
                return "q", "tactics: %s on QUICK (no DONE)" % member
        if self.reach.get(member) == "none":
            self.reach[member] = "done"
            if "DONE" in items:
                self.guard = member
                return "d", "tactics: %s guards (nothing in reach): DONE" % member
            return "q", "tactics: %s on QUICK (nothing in reach)" % member
        figs, party, foes = self._sides(p)
        me = next((f for f in party if f["name"] == member), None)
        try:
            far = _ranged(p.g.mem, member)
        except Exception as e:
            self.log("TACTICS bow unreadable: %s" % e)
            far = False
        if me is not None and not far and not any(_dist(me, f) <= 2 for f in foes):
            # (p31b1: a 16-key scan found nothing; an enemy's cell is its corner, so a large one 2 away may touch)
            self.reach[member] = "none"
            return self._fight(member, items, p)
        # (Player 32, p32b3: zombies two squares off but never TARGETable kept the count at 0 for 1400 s: it is reset
        # only by a blow, in _aim_attack)
        self.order = [member, "ATTACK", 0]
        self.scan = None
        self.far = far
        return "a", "tactics: %s %s: AIM" % (member, "shoots" if far else "attacks by hand")

    def _use_items(self, st, p):
        """Player 37: the items page after USE (READY USE DROP ... EXIT; rows "YES <item>" for the readied): light the
        next readied scroll not tried this turn and USE it (its page: CHOOSE SPELL: CAST EXIT, then _spell_list);
        none left: EXIT, and the member gives up scrolls for this fight."""
        u = self.use
        rows = {}
        for r in range(5, 23):
            m = re.match(r"(YES|NO)\s+(.*)", st["rows"][r].strip("?\\ "))
            if m:
                rows[r] = (m.group(1), m.group(2).strip().upper())
        if "phase" in u:
            return self._item_page(st, rows)
        if u["row"] is not None:
            u["tried"].add(u["row"])
            u["row"] = None
        cand = [r for r, (y, n) in sorted(rows.items()) if y == "YES" and "SCROLL" in n and r not in u["tried"]]
        lit = [r for r in rows if _white(st["im"], r)]
        if not cand:
            self.log("TACTICS %s: no readied scroll with %s left (rows %s)" % (u["member"], u["spell"],
                                                                             sorted(rows.values())))
            self.use_off.add(u["member"])
            self.use = None
            return "e", "tactics: no scroll with the spell: EXIT"
        if len(lit) == 1 and lit[0] == cand[0]:
            u["row"] = cand[0]
            self.order = [u["member"], u["spell"], 0]
            return "u", "tactics: USE %s" % rows[cand[0]][1]
        if len(lit) != 1:
            self.use_off.add(u["member"])
            self.use = None
            return "e", "tactics: the items page has no single lit row: EXIT"
        return ("end" if cand[0] > lit[0] else "home"), "tactics: light to %s" % rows[cand[0]][1]

    def _item_page(self, st, rows):
        """Player 45 (`uses`): the items page for an item's USE: unready the swap item (when the item isn't readied),
        ready the item, USE it (its aim: _aim, as a scroll's); or ready the swap item again (`reready`). Home / End
        move the light a row (as for scrolls)."""
        u = self.use
        member = u["member"]
        u["n"] += 1
        lit = [r for r in rows if _white(st["im"], r)]

        def row(word, ready=None):
            # (`=WORDS`: the name exactly, e.g. =RING for the unidentified rings, not the RING OF FIRE RESISTANCE)
            hit = (lambda n: n == word[1:]) if word.startswith("=") else (lambda n: word in n)
            return next((r for r, (y, n) in sorted(rows.items()) if hit(n) and (ready is None or y == ready)), None)

        def press(r, key, why):
            if len(lit) != 1:
                return "e", "tactics: the items page has no single lit row: EXIT"
            if lit[0] == r:
                return key, "tactics: %s %s" % (why, rows[r][1])
            return ("end" if r > lit[0] else "home"), "tactics: light to %s" % rows[r][1]

        def give_up(why):
            self.log("TACTICS %s: %s (rows %s)" % (member, why, sorted(rows.values())))
            if u.get("item"):
                u["item"]["done"] = True
            if u["phase"] == "reready":
                REREADY.pop(member, None)
            self.use = None
            return "e", "tactics: %s: EXIT" % why

        # Player 85 (p84q1: TOMAS's wand was 12 rows down a 16-item page: 12 light moves and two READYs passed the
        # old 14): the light moves a row a key, so the limit is the page's rows twice over
        if u["n"] > 2 * len(rows) + 8 or len(lit) != 1:
            return give_up("the item USE ran long or no single lit row")
        word = u["word"]
        if u["phase"] == "reready":
            r = row(word, "NO") if u.get("item") else row(word)
            if u.get("item") and (r is None or u.get("pressed")):
                u["item"]["done"] = True       # `uses ... ready`: one READY of one such item
                self.use = None
                self.log("TACTICS %s: %s %s" % (member, word, "readied" if u.get("pressed") else "none unreadied"))
                return "e", "tactics: %s readied: EXIT" % word
            if u.get("item"):
                k = press(r, "r", "READY")
                u["pressed"] = k[0] == "r"
                return k
            if r is None or rows[r][0] == "YES":
                REREADY.pop(member, None)
                self.use = None
                self.log("TACTICS %s: %s %s" % (member, word, "readied again" if r is not None else "gone"))
                return "e", "tactics: %s ready again: EXIT" % word
            # Player 86 (p86a1 1415-1429 s: ALWYN's Shield +1, unreadied for his potion, wouldn't ready again: 20 READYs
            # on an unchanged page stopped the run while the envoys' wave was being won): two refused READYs, give up
            if u.get("rpress", 0) >= 2:
                return give_up("READY of %s refused twice (hands full?)" % word)
            k = press(r, "r", "READY")
            if k[0] == "r":
                u["rpress"] = u.get("rpress", 0) + 1
            return k
        it = u["item"]
        r = row(word, "YES")
        if r is None:
            r = row(word)
        if r is None:
            return give_up("no %s on the items page" % word)
        if rows[r][0] == "NO":
            sw = it.get("swap")
            if sw and not u["swapped"]:
                s = row(sw, "YES")
                if s is not None:
                    k = press(s, "r", "unready (for %s)" % word)
                    if k[0] == "r":
                        u["swapped"] = True
                        REREADY[member] = sw
                    return k
                u["swapped"] = True
            if u["readied"] >= 1 and not u.get("autoswap"):
                # Player 85 (p84q1: READY on the wand left it NO twice: TOMAS's hands held the mace and the shield):
                # the shield goes (or, with none, the readied weapon), and comes back at the member's next turn
                u["autoswap"] = True
                for w in ("SHIELD", "BOW", "SWORD", "MACE", "HAMMER", "AXE", "FLAIL", "STAFF", "SLING", "SPEAR"):
                    s = next((r2 for r2, (y, n) in sorted(rows.items()) if y == "YES" and w in n and r2 != r), None)
                    if s is not None:
                        k = press(s, "r", "unready (hands free for %s)" % word)
                        if k[0] == "r":
                            REREADY[member] = "=" + rows[s][1] if not rows[s][1][:1].isdigit() else w
                            self.log("TACTICS %s: %s unreadied to ready %s" % (member, rows[s][1], word))
                            u["readied"] = 0
                        else:
                            u["autoswap"] = False
                        return k
            if u["readied"] >= 2:
                return give_up("%s won't ready" % word)
            k = press(r, "r", "READY")
            if k[0] == "r":
                u["readied"] += 1
            return k
        k = press(r, "u", "USE")
        if k[0] == "u":
            kind, spell = _item_kind(rows[r][1])
            it["done"] = True
            self.use = None
            self.scroll_aim = spell or "POTION"
            self.item_aim = (self.scroll_aim, it.get("aim"))
            self.log("TACTICS %s USEs %s (%s; aim %s)" % (member, rows[r][1], self.scroll_aim, it.get("aim") or "-"))
        return k

    def _move_test(self, st, p):
        """Player 40: OP_MOVETEST's step, then its key; the member's square logged before the key."""
        mt = self.mt
        figs, party, foes = self._sides(p)
        me = next((f for f in party if f["name"] == mt["member"]), None)
        pos = (me["x"], me["y"]) if me else None
        if mt["phase"] == 0:
            mt["phase"] = 1
            return mt["step"], "tactics: MOVETEST: %s steps %s" % (mt["member"], mt["step"])
        self.log("TACTICS MOVETEST %s stands at %s before %s (bottom %r)" % (mt["member"], pos, MOVETEST, st["bottom"]))
        self.mt = None
        self.mt_after = mt["member"]
        return MOVETEST, "tactics: MOVETEST: %s" % MOVETEST

    def _move_step(self, st, p):
        """Player 35: one MOVE key toward the goal figure. In the original's MOVE/ATTACK a step into an enemy attacks
        it, so next to an enemy's corner cell (the goal's, or any enemy's: walking off would give it a free blow) the
        step goes into it: the attack. Otherwise the free step that most shortens the distance to the goal's corner
        (no cell another standing figure holds, nor a direction that left the figure where it was). Stuck, or 16 keys:
        Enter, back to the menu. Player 40 (Guide 6's question, seen in DOSBox p40m1/p40m2): **Esc undoes the walk** (the
        figure back where MOVE began, as ours' combat_screen.gd, GAME.OVR 0xA2D2); Enter keeps it. Every OP_HOLDDOWN
        stand of Players 38-39 ended in Esc, so nobody ever stood on a fallen troll. (p35c3: stopping "in reach" by the record's footprint and AIMing found nothing.)"""
        mv = self.move
        figs, party, foes = self._sides(p)
        me = next((f for f in party if f["name"] == mv["member"]), None)
        if mv.get("stepback"):
            mv["tries"] += 1
            if me is None or (me["x"], me["y"]) == mv["stepback"] or mv["tries"] > 1:
                self.move = None
                return "enter", "tactics: stepped back (or refused): Enter"
            return mv["key"], "tactics: %s steps %s back" % (mv["member"], mv["key"])
        goal = next((f for f in foes if f["n"] == mv["goal"]), None)
        if mv.get("square"):
            # Player 38: onto a fallen focus figure's square (OP_HOLDDOWN): past the others, then stop there
            goal = {"n": mv["goal"], "x": mv["square"][0], "y": mv["square"][1], "name": "fallen", "hp": 0}
            if me is not None and (me["x"], me["y"]) in mv.get("cells", [mv["square"]]):
                if mv.get("order"):
                    self.log("TACTICS %s on the ordered square %d,%d" % (mv["member"], me["x"], me["y"]))
                    self.move = None
                    return "enter", "tactics: move: on the ordered square: Enter (keeps the walk)"
                self.holding.add(mv["member"])
                self.log("TACTICS %s stands on fallen figure %d's square %d,%d" % (mv["member"], mv["goal"],
                                                                                  me["x"], me["y"]))
                self.move = None
                return "enter", "tactics: move: on the fallen figure's square: Enter (keeps the walk)"
        mv["tries"] += 1
        if mv.get("route") and me is not None:
            # Player 46: an ordered walk along its route (_route); at its end the old rules (the step into the goal)
            pos, route = (me["x"], me["y"]), mv["route"]
            if mv["last"] and mv["last"][0] == pos or pos not in route or mv["tries"] > 24:
                self.log("TACTICS %s's ordered route left at %d,%d" % (mv["member"], pos[0], pos[1]))
                mv["route"] = []
            elif pos != route[-1]:
                nxt = route[route.index(pos) + 1]
                k = next(k for k, a, b in DIRS if (pos[0] + a, pos[1] + b) == nxt)
                mv["last"] = (pos, k)
                return k, "tactics: %s steps %s to %d,%d (the ordered route)" % (mv["member"], k, nxt[0], nxt[1])
            else:
                mv["route"], mv["last"] = [], None
        if mv.get("path") and me is not None:
            # Player 42 (OP_FLIGHT): along the path; on the border, a step off the field
            pos = (me["x"], me["y"])
            if mv["tries"] > 24:
                self.move = None
                return "enter", "tactics: flight: 24 keys: Enter"
            if pos[0] in (0, 49) or pos[1] in (0, 24):
                dx = -1 if pos[0] == 0 else (1 if pos[0] == 49 else 0)
                dy = -1 if pos[1] == 0 else (1 if pos[1] == 24 else 0)
                k = next(k for k, a, b in DIRS if (a, b) == (dx, dy))
                self.log("TACTICS %s steps off the field at %d,%d (%s)" % (mv["member"], pos[0], pos[1], k))
                return k, "tactics: flight: %s steps %s off the field" % (mv["member"], k)
            path = mv["path"]
            if pos not in path or (mv["last"] and mv["last"][0] == pos):
                if mv["last"] and mv["last"][0] == pos:     # the step was refused: not that cell again
                    k0 = mv["last"][1]
                    mv.setdefault("bad", set()).add(next((pos[0] + a, pos[1] + b) for k, a, b in DIRS if k == k0))
                path = self._edge_path(p, me, mv.get("bad", ()))
                mv["path"] = path
                if not path:
                    self.move = None
                    return "enter", "tactics: flight: no way on: Enter"
            nxt = path[path.index(pos) + 1]
            k = next(k for k, a, b in DIRS if (pos[0] + a, pos[1] + b) == nxt)
            mv["last"] = (pos, k)
            return k, "tactics: flight: %s steps %s to %d,%d" % (mv["member"], k, nxt[0], nxt[1])
        if me is None or not foes:
            self.move = None
            return "enter", "tactics: move: no goal left: Enter"
        pos = (me["x"], me["y"])
        if mv["last"] and mv["last"][0] == pos:
            mv["blocked"].add((pos, mv["last"][1]))
        if mv.get("struck"):
            self.move = None
            return "enter", "tactics: move: the blow was struck: Enter (Esc would undo the walk)"
        # Player 41: next to any of a figure's cells (a troll's second cell too), not only its corner
        adj = [f for f in foes if _dist({"x": pos[0], "y": pos[1]}, f) <= 1]
        if ((mv.get("focus") or mv.get("square")) and goal is not None and not any(f["n"] == goal["n"] for f in adj)
                and not mv.get("nofree")) or mv.get("flee"):
            adj = []         # Player 36: walking to the focus figure: past the others (a blow on them only if stuck)
        if adj:
            # the goal if it is next to us, else a helpless one, else the weakest
            f = next((f for f in adj if goal is not None and f["n"] == goal["n"]), None) or \
                min(adj, key=lambda f: (not _focus(f), not helpless(f), f["hp"]))
            # Player 37 (p37n1: StopIteration: the figure's corner on the mover's own cell, a large one): a step into
            # any of its cells next to us; none: walk on
            k = next((k for k, dx, dy in DIRS if (pos[0] + dx, pos[1] + dy) in cells(f)), None)
            if k is not None and (pos, k) not in mv["blocked"]:
                mv["last"] = (pos, k)
                mv["struck"] = True
                self.reach[mv["member"]], self.idle[mv["member"]] = "hit", 0
                self.log("TACTICS %s attacks figure %d %s (%d HP) by MOVE" % (mv["member"], f["n"], f["name"], f["hp"]))
                return k, "tactics: %s steps %s into figure %d: the attack" % (mv["member"], k, f["n"])
        if goal is None or mv["tries"] > 16:
            self.log("TACTICS %s stops at %d,%d" % (mv["member"], pos[0], pos[1]))
            self.move = None
            return "enter", "tactics: move over: Enter"
        # (p35j2: a step onto a fallen member's square asked ATTACK ALLY: every member's square is taken)
        taken = {c for f in figs if (_up(f) or f["n"] <= self.party_n) and f is not me for c in cells(f)}
        # Player 41 (Guide 8's Plan 2 additions, p39b4 98 of 115 steps, p39c2: ARN 27,13 / 27,14 / 27,13 ... with his
        # troll two squares off): a sideways step (no nearer) was allowed every time, so the walk went back and forth.
        # Now the distance is to the goal's nearest cell (its footprint), no step goes back onto a cell this MOVE has
        # stood on, and two sideways steps at most: then the fighter stands.
        gcells = cells(goal) if "fp" in goal else [(goal["x"], goal["y"])]
        if mv.get("square") and mv.get("cells"):
            gcells = list(mv["cells"])    # Player 63: onto a fallen figure: any of its cells ends the walk
        dist = lambda q: min(max(abs(q[0] - c[0]), abs(q[1] - c[1])) for c in gcells)
        seen = mv.setdefault("visited", set())
        seen.add(pos)
        # Player 42 (Guide 9): no step into the field's walls (p41g1: DORN's keys into 27-28,10 were refused, the log
        # named him on a wall cell, and the turn was lost)
        # Player 63 (p63a2, a3, a5: OSRIC next to a fallen troll's corner 27,11 for 3-6 turns, "can't step nearer",
        # and the troll rose): the cause was the never-ending cloud list (live_clouds); p63d1's log read the corpse's
        # cells as no wall. Kept as a guard: a walk onto a fallen figure may step onto its cells (any one ends it)
        wl = walls(p.g.mem)
        if mv.get("square"):
            fc = set(mv.get("cells") or [mv["square"]])
            if not mv.get("wlogged"):
                mv["wlogged"] = True
                self.log("TACTICS   fallen figure %d's cells %s; read as walls: %s; clouds: %s" % (
                    mv["goal"], sorted(fc), sorted(fc & wl), sorted(fc & getattr(self, "clouds", set()))))
            wl = wl - fc
        taken = taken | wl | getattr(self, "clouds", set())
        here = dist(pos)
        best = None
        for k, dx, dy in DIRS:
            q = (pos[0] + dx, pos[1] + dy)
            if q in taken or (pos, k) in mv["blocked"] or q in seen:
                continue
            # Player 57 (p57h3, 4:21 5,9: SYLVAR stepped from 14,0 to 13,-1 toward a zombie on the field's edge and the
            # original asked FLEE: YES NO): no step off the field (the step-back's bounds)
            if not (0 <= q[0] < 50 and 0 <= q[1] < 25):
                continue
            d = dist(q)
            if best is None or d < best[0]:
                best = (d, k, q)
        if best is not None and best[0] == here:
            mv["side"] = mv.get("side", 0) + 1
            if mv["side"] > 2:
                best = (here + 1,) + best[1:]
        if (best is None or best[0] > here) and (mv.get("focus") or mv.get("square")) and not mv.get("nofree") \
                and not mv.get("flee"):
            mv["nofree"] = True      # Player 36: no free step toward the focus: strike what is next to us instead
            return self._move_step(st, p)
        if best is None or best[0] > here:
            self.log("TACTICS %s can't step nearer figure %d at %d,%d" % (mv["member"], goal["n"], pos[0], pos[1]))
            if mv.get("square"):      # Player 63: why each step was refused (a hold-down walk)
                why = []
                for k, dx, dy in DIRS:
                    q = (pos[0] + dx, pos[1] + dy)
                    r = ("figure" if q in taken - wl - getattr(self, "clouds", set()) else "wall" if q in wl else
                         "cloud" if q in getattr(self, "clouds", set()) else "blocked" if (pos, k) in mv["blocked"]
                         else "seen" if q in seen else "d%d" % dist(q))
                    why.append("%s %d,%d %s" % (k, q[0], q[1], r))
                self.log("TACTICS   steps: %s (goal cells %s)" % ("; ".join(why), gcells))
            self.move = None
            return "enter", "tactics: move: no step nearer: Enter"
        mv["last"] = (pos, best[1])
        return best[1], "tactics: %s steps %s to %d,%d (figure %d at %d,%d)" % (
            mv["member"], best[1], best[2][0], best[2][1], goal["n"], goal["x"], goal["y"])

    def _aim_attack(self, st, p):
        """Player 31: the aim list is sorted by distance (half squares: 2-3 is RANGE 1, in a melee weapon's reach; seen,
        p31a2), so only its first entries can be TARGETed: pick the best of the enemies there and step NEXT straight to
        it (p31c1: a scan of all 55 entries took ~28 s a turn). A weapon's aim doesn't set DS:0xBEFD (p31c2), so the
        place is counted: the aim opens on the member's own entry 0 and NEXT steps one entry on (seen, p31a2)."""
        mem = p.g.mem
        n_ent, t = mem.u8(FIGHT["tcount"]), FIGHT["tlist"]
        ent = [(mem.u8(t + 3 * i), mem.u8(t + 1 + 3 * i)) for i in range(n_ent)]
        figs, party, foes = self._sides(p)
        member = self.order[0]
        can = "TARGET" in st["bottom"].split()
        if self.scan is None or self.scan.get("spell") != (member, "ATTACK"):
            byn = {f["n"]: f for f in foes}
            far = getattr(self, "far", False)
            # Player 42 (Guide 10 (c), p39c2's video: BRAM guarded beside a troll): the aim list's distance runs to a large
            # figure's corner, so a troll touching the member by its other cells counted out of reach: by footprint too
            me = next((f for f in party if f["name"] == member), None)
            cand = [(i, byn[n]) for i, (n, d) in enumerate(ent) if n in byn and (d <= 3 or far or (
                me is not None and _dist(me, byn[n]) <= 1))]
            try:
                plain = not _magic_weapon(mem, member)
            except Exception as e:
                self.log("TACTICS weapon unreadable: %s" % e)
                plain = False
            if plain:
                # Player 32 (p32b8: CEDRIC's plain mace on a wight, 23 HP for five rounds): the drainers take harm
                # only from magic (or silver) weapons
                cand = [c for c in cand if not _is_drainer(c[1])]
            # Player 32: the level drainers next after the helpless (4:10's wights drained three in p32a4)
            if far:
                # Player 35 (Plan 1s, Gold Box Guide 2): a bow shoots the leaders and magic-users first, never a
                # helpless one out of reach (the fighters take those with a blow), then the weakest
                cand = [c for c in cand if not helpless(c[1]) or ent[c[0]][1] <= 3]
                cand.sort(key=lambda c: (not _focus(c[1]), not _is_mage(c[1]), not _is_leader(c[1]), c[1]["hp"]))
            else:
                # (Player 48, the guards' rules: every member, fighters too, the helpless beside him first; Plan 5's
                # fighters on the standing guards retired)
                want = getattr(self, "want", None)
                pref = want[1] if want and want[0] == member else None
                cand.sort(key=lambda c: (pref not in cells(c[1]), not _focus(c[1]), not helpless(c[1]), not _is_drainer(c[1]), not _is_mage(c[1]),
                                         c[1]["hp"]))
            self.scan = {"spell": (member, "ATTACK"), "cand": cand, "steps": 0, "pos": 0}
        sc = self.scan
        sc["steps"] += 1
        at = sc["pos"]
        # (p45i1: ELWEN's NEXT on an unchanged screen 20 times tripped the stall guard: 16 at most)
        if not sc["cand"] or sc["steps"] > min(n_ent + 12, 16):
            self.order = None
            self.reach[member] = "none"
            return "e", "tactics: %s: no enemy in reach: EXIT" % member
        i, f = sc["cand"][0]
        if at == i:
            if not can:
                sc["cand"].pop(0)
                return self._aim_attack_next(st, p)
            why = "helpless" if helpless(f) else ("a drainer" if _is_drainer(f) else (
                "a mage" if _is_mage(f) else "the weakest"))
            self.log("TACTICS %s attacks figure %d %s (%d HP, %s)" % (member, f["n"], f["name"], f["hp"], why))
            self.order = None
            self.reach[member] = "hit"
            self.idle[member] = 0
            if not getattr(self, "far", False):
                self.blow = member      # Player 39: AIM back at once = a second blow (Haste)
            return "t", "tactics: %s attacks figure %d (%s)" % (member, f["n"], why)
        sc["pos"] = (at + 1) % max(n_ent, 1)
        return "n", "tactics: to figure %d (aim entry %d, at %d)" % (f["n"], i, at)

    def _aim_shoot(self, st, p):
        """Player 35: a bow's aim (p35c2: with a missile weapon the aim list's count at DS:0x671A doesn't follow NEXT,
        and DS:0xBEFD isn't set): the right panel's name and HITPOINTS tell the figure aimed at. One round of NEXT
        notes every enemy TARGET takes (by name and HP), then NEXT to the best: magic-users, leaders, the weakest;
        a helpless one last (a fighter's blow takes it)."""
        figs, party, foes = self._sides(p)
        member = self.order[0]
        can = "TARGET" in st["bottom"].split()
        name = st["rows"][1].strip("? ").strip()
        hp = st["rows"][3].strip("? ").split()
        hp = int(hp[-1]) if hp and hp[-1].isdigit() else None
        cur = next((f for f in foes if f["name"] == name and f["hp"] == hp), None)
        sig = (cur["name"], cur["hp"]) if cur else None
        sc = self.scan
        if sc is None or sc.get("spell") != (member, "SHOOT"):
            sc = self.scan = {"spell": (member, "SHOOT"), "ok": {}, "steps": 0, "goal": None,
                              "n": max(p.g.mem.u8(FIGHT["tcount"]), len(figs))}
        sc["steps"] += 1
        if sc["steps"] > 3 * sc["n"] + 10:
            self.order, self.reach[member] = None, "none"
            return "e", "tactics: %s: the shot's aim gave up: EXIT" % member
        if sc["goal"] is None:
            if cur is not None and can:
                sc["ok"][sig] = cur
            if sc["steps"] <= sc["n"]:
                return "n", "tactics: %s's shot, scan %d of %d (at %s)" % (member, sc["steps"], sc["n"], sig)
            want = getattr(self, "want", None)
            pref = want[1] if want and want[0] == member else None
            ok = sorted(sc["ok"].values(), key=lambda f: (pref not in cells(f), helpless(f), not _is_mage(f),
                                                          not _is_leader(f), f["hp"]))
            if not ok:
                self.order, self.reach[member] = None, "none"
                return "e", "tactics: %s: nothing to shoot: EXIT" % member
            sc["goal"] = (ok[0]["name"], ok[0]["hp"])
        if sig == sc["goal"] and can:
            self.log("TACTICS %s shoots figure %d %s (%d HP)" % (member, cur["n"], cur["name"], cur["hp"]))
            self.shot = member
            self.order, self.reach[member], self.idle[member] = None, "hit", 0
            return "t", "tactics: %s shoots figure %d" % (member, cur["n"])
        return "n", "tactics: %s's shot: to %s (at %s)" % (member, sc["goal"], sig)

    def _aim_attack_next(self, st, p):
        sc = self.scan
        if not sc["cand"]:
            self.order = None
            self.reach[self.scan["spell"][0]] = "none"
            return "e", "tactics: no enemy TARGET takes: EXIT"
        sc["pos"] = (sc["pos"] + 1) % max(p.g.mem.u8(FIGHT["tcount"]), 1)
        return "n", "tactics: to figure %d (the last one out of reach)" % sc["cand"][0][1]["n"]

    def _spell_list(self, st, p):
        member, spell = self.order[0], self.order[1]
        rows, im = st["rows"], st["im"]
        items = []
        for r in range(3, 23):
            t = rows[r].strip("? ").strip()
            # Player 91: Curse lists a spell memorized more than once on one line with its count ("CURE LIGHT WOUNDS
            # (3)", p91b3: ALWYN's CAST list), Pool one line each
            t = re.sub(r" \(\d+\)$", "", t)
            if t and not t.endswith(" LEVEL"):
                items.append((r, t))
        names = [t for _, t in items]
        if self.order[2] == 0:
            self.seen_names = set()
        self.seen_names |= set(names)
        lit = [i for i, (r, _) in enumerate(items) if _white(im, r)]
        if spell not in names or not lit:
            if "NEXT" in st["bottom"].split() and self.order[2] < 4:
                self.order[2] += 1
                return "n", "tactics: %s's spells, next page" % member
            if self.use:
                # Player 37: this scroll lacks the spell: back to the items page, the next readied scroll
                self.order = None
                return "e", "tactics: no %s on this scroll (%s): EXIT" % (spell, ", ".join(sorted(self.seen_names)))
            self.spells[member] = set(self.seen_names)
            self.refused.add((member, spell))
            self.order = None
            return "e", "tactics: %s has no %s in memory (%s): EXIT" % (member, spell, ", ".join(sorted(self.seen_names)))
        here = [i for i, t in enumerate(names) if t == spell]
        tgt = min(here, key=lambda i: abs(i - lit[0]))
        d = tgt - lit[0]
        if d == 0:
            self.cast[spell] = self.cast.get(spell, 0) + 1     # Prayer, Bless: once (begun now, aimed when it goes off)
            if spell in PREP and getattr(self, "continued", 0) > 0:
                # Player 45: a `prep` spell begun in a CONTINUE BATTLE round
                self.prep_cast.add((member, spell))
                self.prep_round = self.continued
                self.log("TACTICS %s begins %s in CONTINUE round %d (prep)" % (member, spell, self.continued))
            if self.use:
                left = SCROLLS.get(member.upper(), [])
                if spell in left:
                    left.remove(spell)
                self.log("TACTICS %s casts %s from a scroll (left: %s)" % (member, spell, left))
                self.use = None
                # (p37h1: an item's aim shows no "SPELL:" on row 23: the spell is kept for _aim)
                self.scroll_aim = spell
            self.log("TACTICS %s begins %s" % (member, spell))
            self.order = None
            return "c", "tactics: CAST %s" % spell
        return ("end" if d > 0 else "home"), "tactics: to %s" % spell

    def _aim(self, st, p):
        """The aim of a spell going off (now, or a begun one at a later turn: the caster is the aim list's first).
        Scan the list once (NEXT) for the figures TARGET may take, then go to the best and take it; a spell that picks
        several figures (Hold Person: 3, the magic-user's 4) keeps the aim up: the next best, distinct."""
        lst, at = aim_list(p.g.mem)
        self._mem = p.g.mem
        spell = st["rows"][23].strip("? ").strip()
        spell = spell.split(":", 1)[1].strip() if ":" in spell else spell
        if not spell and getattr(self, "scroll_aim", None):
            spell = self.scroll_aim         # Player 37: a scroll's aim (no SPELL: line)
        if self.item_aim:
            # Player 45 (p45c1: the Necklace's aim shows "SPELL:NECKLACE"; aimed as the nearest foe, its fireball caught
            # CEDRIC's neighbours): an item's aim is the spell it casts
            spell = self.item_aim[0]
        figs, party, foes = self._sides(p)
        can = "TARGET" in st["bottom"].split()
        cur = self._aimed(st, lst, at, figs)
        caster = lst[0] if lst else None
        me = next((f for f in figs if f["n"] == caster), None)
        member = me["name"] if me else "?"
        if member in self.cell_aim and (self.scan is None or self.scan.get("spell") != (caster, spell)):
            # Player 46: an ordered aim (a key turn's `at x,y ...`): MANUAL to each cell
            self.scan = {"spell": (caster, spell), "ok": set(), "steps": 0, "goal": None, "picked": set(),
                         "targets": [], "scan0": 0, "cells": list(self.cell_aim.pop(member)), "cur0": cur}
            self.log("TACTICS %s's %s: ordered at %s" % (member, spell, " ".join("%d,%d" % c for c in self.scan["cells"])))
        if self.scan is not None and self.scan.get("cells") is not None and not self.scan.get("cellfail") \
                and self.scan.get("spell") == (caster, spell) and me:
            self.scan["steps"] += 1
            k = self._manual_cell(st, p, self.scan, me, member, spell, figs)
            if k:
                return k
            self.scan = None              # the ordered cells gave nothing: the rules' aim from here
        if self.scan is None or self.scan.get("spell") != (caster, spell):
            t = self.targets(spell, me, party, foes) if me else []
            if t is None:      # on the caster (Prayer, Bless): the aim opens on the caster; else a party member
                t = [caster] + [f["n"] for f in party if f["n"] != caster]
            near = [f["n"] for f in sorted(foes, key=lambda f: _dist(me, f))] if me else [f["n"] for f in foes]
            if self.item_aim and self.item_aim[1] and t:
                # Player 45 (`uses ... aim=<word>`): that kind first
                w = self.item_aim[1]
                byn = {f["n"]: f for f in foes}
                t = [n for n in t if n in byn and w in byn[n]["name"].upper()] + \
                    [n for n in t if not (n in byn and w in byn[n]["name"].upper())]
            if spell not in ("PRAYER", "BLESS", "HASTE", "POTION", "SHIELD", "INVISIBILITY, 10' RADIUS") \
                    and spell not in ("HOLD PERSON", "FIREBALL", "ICE STORM"):
                # (Hold Person too: its picks must be distinct, the original keeps the aim up on a figure picked
                # again, p30h1; so the persons first, then anyone in reach)
                # Player 108 (p108b3 round 1: FAELAR's ordered Fireball cell had no TARGET, the scan went on to the
                # nearest foe, figure 7 beside GARRET, and the blast took four of ours): a blast spell keeps to the
                # targets' safe picks (none: EXIT)
                t = t + [n for n in near if n not in t]
            self.scan = {"spell": (caster, spell), "ok": set(), "steps": 0, "goal": None, "picked": set(),
                         "targets": t, "scan0": 0}
        sc = self.scan
        sc["steps"] += 1
        if MANUAL and not sc.get("nomanual") and me:
            k = self._manual(st, p, sc, me, member, spell, figs, foes, cur, can)
            if k:
                return k
        # Player 41 (p41a2-a5: Hold Person took 8-12 picks; the entry read at the last pick's place changed at each pick,
        # 9, then 11, 12 ... 19): OP_AIMDEBUG=1 logs the raw aim list, its index and the held enemies at every step
        # p41x1 (OP_AIMDEBUG): DS:0xBEFD stayed 21, out of the 19-entry list, through the whole aim, so _aimed fell back
        # to the panel's name and HP, and twelve unhurt 8TH LVL FIGHTERs all match: it named the first guard not yet
        # picked. NEXT follows the list in order from the caster (entry 0; steps 1-6 and 8 showed the party members at
        # entries 0-5 and 7) and the aim is back on the caster after each pick, so the NEXTs since then name the entry;
        # the list wraps where the panel shows the caster again
        r = sc["steps"] - sc["scan0"]
        if lst and not (0 <= at < len(lst)) and r >= 1:
            name = st["rows"][1].strip("? ").strip()
            pmn = [f["n"] for f in figs if f["n"] <= self.party_n and f["name"] == name]
            if sc.get("k") is None and r > 1 and pmn == [lst[0]]:
                sc["k"] = r - 1
            guess = lst[(r - 1) % (sc.get("k") or len(lst))]
            if pmn and pmn[0] != guess:
                if not sc.get("lost"):
                    sc["lost"] = True
                    self.log("TACTICS aim count lost: the panel shows %d, the count %d" % (pmn[0], guess))
            elif not sc.get("lost"):
                cur = guess
        if os.environ.get("OP_AIMDEBUG"):
            self.log("AIMDEBUG step %d at %d cur %s lst %s held %s" % (sc["steps"], at, cur, lst, sorted(
                f["n"] for f in foes if helpless(f))))
        # Player 35 (Gold Box Guide 2's diagnosis, Jeremy 13:26): the original puts the aim back on the caster after
        # each pick, so the scan starts again from there (scan0: the step of the last pick); before, only the figures
        # seen before the first pick were `ok`, and Hold Person's other two picks were thrown away
        if sc["steps"] - sc["scan0"] > 3 * max(len(lst), 4) + 10:
            p.note("tactics", "%s: %s aim gave up (%d keys)" % (member, spell, sc["steps"]))
            return "e", "tactics: %s %s: the aim gave up: EXIT" % (member, spell)
        if sc["goal"] is None:
            if cur is not None and can:
                sc["ok"].add(cur)
            if cur is not None and cur == next((t for t in sc["targets"] if t not in sc["picked"]), None) and can:
                return self._take(member, spell, cur)
            # Player 119 (p119c13: NESSA's Charm Monsters scroll with nothing in reach: NEXT left the aim on her, so 20
            # unchanged screens stopped the run): eight NEXTs on the same figure end the scan
            sc["same"] = sc.get("same", 0) + 1 if cur is not None and cur == sc.get("last") else 0
            sc["last"] = cur
            if sc["steps"] - sc["scan0"] <= len(lst) and sc["same"] < 8:
                return "n", "tactics: aim scan (%d of %d; at %s)" % (sc["steps"] - sc["scan0"], len(lst), cur)
            ok = [t for t in sc["targets"] if t in sc["ok"] and t not in sc["picked"]]
            if spell == "HOLD PERSON" and not sc["picked"]:
                # (p31b2: picks spent on ettins, which Hold Person never holds: the first pick must be a person)
                persons = {f["n"] for f in foes if not _not_person(f)}
                ok = [t for t in ok if t in persons]
            if not ok and sc["picked"]:
                # Player 35: picks taken and nobody else in reach: EXIT ends the aim with what is picked
                p.note("tactics", "%s: %s: no more targets after %d picks" % (member, spell, len(sc["picked"])))
                return "e", "tactics: %s %s: no more targets: EXIT" % (member, spell)
            if not ok:
                p.note("tactics", "%s: %s can reach none of its targets" % (member, spell))
                self.refused.add((member, spell))
                self.unreach[(member, spell)] = 2
                return "e", "tactics: %s %s: no target in reach: EXIT" % (member, spell)
            sc["goal"] = ok[0]
        if cur == sc["goal"] and can:
            return self._take(member, spell, cur)
        return "n", "tactics: to figure %d (at %s)" % (sc["goal"], cur)

    def _manual_cell(self, st, p, sc, me, member, spell, figs):
        """Player 46 (key turns): the ordered aim: MANUAL, the cursor to each ordered cell in turn, TARGET there (the
        figure on it, or the cell itself for an area spell). The cursor opens where the aim is (the caster at the aim's
        start and after each pick: _manual's reading); on a figure's cell the panel must name it, else the count is
        off. A cell with no TARGET (out of reach or sight) is skipped. Returns None when no cell took (the rules' aim
        goes on) or a key."""
        b = st["bottom"]
        inman = b.startswith("(USE CURSOR KEYS)")
        occ = {}
        for f in figs:
            for c in cells(f):
                if _up(f) or c not in occ:
                    occ[c] = f
        if sc["steps"] > 160:
            sc["cells"] = []
        if not inman:
            if sc.get("min"):
                sc["min"] = False
                # (p46k2: after a Hold Person pick the aim is back on the AIM menu, the caster aimed: on to the next
                # ordered cell, MANUAL again; an EXIT there ended LIRA's aim before her third pick)
                if sc["picked"] and not sc["cells"]:
                    return "e", "tactics: %s %s: the ordered cells done: EXIT" % (member, spell)
                if not sc["picked"]:
                    sc["cellfail"] = True
                    p.note("tactics", "%s: %s: no ordered cell took: the rules' aim" % (member, spell))
                    return None
                sc["cur0"] = None              # after a pick the aim opens on the caster
            if not sc["cells"]:
                if sc["picked"]:
                    return "e", "tactics: %s %s: the ordered cells done: EXIT" % (member, spell)
                sc["cellfail"] = True
                return None
            byn = {f["n"]: f for f in figs}
            start = byn.get(sc.get("cur0")) or me
            sc["cursor"] = (start["x"], start["y"])
            sc["min"] = True
            self.log("TACTICS %s's %s: MANUAL from %d,%d to the ordered %s" % (
                member, spell, sc["cursor"][0], sc["cursor"][1], " ".join("%d,%d" % c for c in sc["cells"])))
            return "m", "tactics: %s %s: MANUAL (ordered cells)" % (member, spell)
        if not sc["cells"]:
            return "e", "tactics: %s %s: MANUAL: the ordered cells done: EXIT" % (member, spell)
        name = st["rows"][1].strip("? ").strip()
        if sc.get("cursor") is None:
            if name == me["name"]:
                sc["cursor"] = (me["x"], me["y"])
            else:
                self.log("TACTICS ordered MANUAL after a pick: the panel shows %r: EXIT" % name)
                sc["cells"] = []
                return "e", "tactics: MANUAL with no cursor count: EXIT"
        cx, cy = sc["cursor"]
        gx, gy = sc["cells"][0]
        dx, dy = (gx > cx) - (gx < cx), (gy > cy) - (gy < cy)
        if (dx, dy) != (0, 0):
            sc["cursor"] = (cx + dx, cy + dy)
            k = next(k for k, a, b2 in DIRS if (a, b2) == (dx, dy))
            return k, "tactics: MANUAL cursor to %d,%d (ordered %d,%d)" % (cx + dx, cy + dy, gx, gy)
        t = occ.get((gx, gy))
        if spell == "STINKING CLOUD" and {(gx + a, gy + c) for a in (0, 1) for c in (0, 1)} & self.clouds:
            # (p46k2: LIRA's ordered cell was out of reach, the rules' aim laid her cloud where ELWEN's was ordered)
            sc["cells"].pop(0)
            p.note("tactics", "%s: the ordered cloud at %d,%d overlaps one laid since: skipped" % (member, gx, gy))
            if sc["cells"]:
                return self._manual_cell(st, p, sc, me, member, spell, figs)
            return "e", "tactics: %s %s: the ordered cloud overlaps: EXIT" % (member, spell)
        if t is not None and name and name not in {f["name"] for f in figs} and sc.get("repoll", 0) < 3:
            sc["repoll"] = sc.get("repoll", 0) + 1
            return "c", "tactics: MANUAL: the panel unread (%r): CENTER and read again" % name
        sc["repoll"] = 0
        if t is not None and name and name != t["name"]:
            self.log("TACTICS ordered MANUAL count off at %d,%d: the panel shows %r, the cell holds %r" % (
                gx, gy, name, t["name"]))
            sc["cells"] = []
            return "e", "tactics: MANUAL count off: EXIT"
        sc["cells"].pop(0)
        if "TARGET" in b.split():
            n = t["n"] if t is not None else 0
            if spell == "STINKING CLOUD":
                self.clouds |= {(gx + a, gy + c) for a in (0, 1) for c in (0, 1)}
            k = self._take(member, spell, n) if n else None
            if k is None:
                sc["picked"].add((gx, gy))
                sc["goal"] = None
                sc["scan0"], sc["ok"] = sc["steps"], set()
                self.log("TACTICS %s's %s at the cell %d,%d" % (member, spell, gx, gy))
                self.order = None
                k = ("t", "tactics: %s %s at %d,%d" % (member, spell, gx, gy))
            sc["cursor"] = None
            return k
        p.note("tactics", "%s: %s: no TARGET at the ordered %d,%d" % (member, spell, gx, gy))
        if sc["cells"]:
            return self._manual_cell(st, p, sc, me, member, spell, figs)
        return "e", "tactics: %s %s: MANUAL: no TARGET at the ordered cells: EXIT" % (member, spell)

    def _keyturn(self, member, items, p):
        """Player 46 (key turns, KEYTURNS): at a key turn the field read is written and the round's orders waited
        for; then this member's order, if any (once: the rest of his turns by the rules). Returns a key or None."""
        import field
        try:
            figs, party, foes = self._sides(p)
        except Exception as e:
            self.log("TACTICS key turn: the field unreadable: %s" % e)
            return None
        # Player 84 (p84r1: the throne room's CONTINUE rounds between the horde and the ballista wave ran on the rules,
        # GARRET left at 13 with cures and potions in hand): with `keyturns on every`, a CONTINUE round with the party
        # hurt is a key turn too (potions, cures aimed by hand)
        if not foes and not ("every" in KEYTURNS.get("when", ()) and _hurt(party)):
            return None
        # (p46k1: the round count ticks at a member's second menu, and BRAM's menu came up twice in his first turn:
        # LIRA's and CEDRIC's orders were wiped with the round) an order holds until that member's next menu uses it
        # or the next key turn's orders replace it
        contact = any(_dist(a, f) <= 1 for a in party if _up(a) for f in foes)
        when = KEYTURNS.get("when", ("r1", "contact"))
        if "default" in when:
            when = tuple(when) + ("r1", "contact", "fall", "wake", "caster")
        key = (self.fight_no, self.round)
        # Player 47 (the Lead's key turns, 2026-11-22: round 1, first contact, and any round after a member falls, a
        # held figure wakes or an enemy caster begins; every round in a fight on the stuck-fights list): `fall`,
        # `wake`, `caster` (an enemy's memorized spells fewer than at the last look), `every@<fight>` (every round of
        # that fight number), `default` (r1 contact fall wake caster); an event marks the next menu not yet asked
        down = {f["n"] for f in party if not _up(f)}
        held = {f["n"] for f in foes if _up(f) and helpless(f)}
        memo = {f["n"]: sum(1 for b in f.get("memo", b"") if b) for f in foes if _up(f)}
        prev = self.kt_prev
        if prev is not None:
            if "fall" in when and down - prev[0]:
                self.kt_why.append("a member fell (%s)" % ", ".join(f["name"] for f in party if f["n"] in down - prev[0]))
            woke = {f["n"] for f in foes if f["n"] in prev[1] and _up(f) and not helpless(f)}
            if "wake" in when and woke:
                self.kt_why.append("a held figure woke (%s)" % ", ".join(f["name"] for f in foes if f["n"] in woke))
            cast = [f["name"] for f in foes if f["n"] in memo and memo[f["n"]] < prev[2].get(f["n"], 0)]
            if "caster" in when and cast:
                self.kt_why.append("an enemy cast (%s)" % ", ".join(cast))
        self.kt_prev = (down, held, memo)
        why = list(self.kt_why)
        if "every" in when or ("every@%d" % self.fight_no) in when:
            why.append("every round")
        # (p46k3: the finale's second fight began with five CONTINUE rounds with no foe: Tyranthraxus came at its
        # round 6) "round 1" is the first round with foes on the field
        if "r1" in when and self.kt_r1 in (None, self.round):
            why.append("round 1")
        if self.kt_r1 is None:
            self.kt_r1 = self.round
        if "contact" in when and contact and not self.contact_seen:
            why.append("first contact")
        if key not in self.kt_asked and why:
            self.kt_asked.add(key)
            self.kt_why = []
            self.contact_seen = self.contact_seen or contact
            self.kt_reason = "; ".join(why)
            # Player 109 (p109e1: the DELAYed members' returning menus opened a new key turn, and their queued
            # next lines were wiped with it): a member's waiting next line stays unless the new orders name him
            kept = {m: o for m, o in self.orders.items() if o.get("cont")}
            self.orders = self._ask(figs, party, foes, member, p)
            for m, o in kept.items():
                self.orders.setdefault(m, o)
        elif member.upper() in KEYMENU:
            self.kt_menu = getattr(self, "kt_menu", 0) + 1
            self.kt_reason = "%s's menu (OP_KEYMENU)" % member
            new = self._ask(figs, party, foes, member, p, suffix="_%s%d" % (member, self.kt_menu))
            self.orders.update(new)
        o = self.orders.pop(member, None)
        if o and o.get("then"):      # Player 98: his next line waits for his next menu
            self.orders[member] = dict(o["then"][0], then=o["then"][1:], cont=True)
        if not o or o["do"] == "rules":
            return None
        return self._do_order(member, o, items, p, figs, party, foes)

    def _memorized(self, f):
        """Player 46: 'NAME xN (range R)' for the spells in a figure's memory (record +0x17-0x2B: ids, START.EXE's
        order + 1), its ranges by spell_range."""
        spell_range("BLESS", None)             # loads _NAMES
        counts = {}
        for b in f.get("memo", b""):
            if 0 < b <= len(_NAMES):
                counts[_NAMES[b - 1]] = counts.get(_NAMES[b - 1], 0) + 1
        out = []
        for nm, k in counts.items():
            r = spell_range(nm, f)
            out.append("%s x%d (%s)" % (nm.title(), k, "touch" if r == 1 else ("range %d" % r if r else "self")))
        return ", ".join(out)

    def _ask(self, figs, party, foes, member, p, suffix=""):
        import field, json, time
        try:
            p.goal_key = p.g.nkeys     # (p46k2: a fight under orders ran past the 300-key stall guard) a key turn is progress
        except Exception:
            pass
        d = KEYTURNS.get("dir") or os.path.join(os.environ.get("OP_LAB", "/home/aaron/gbr/player_lab"), "logs",
                                                "%s.field" % getattr(p, "run", "run"))
        os.makedirs(d, exist_ok=True)
        base = os.path.join(d, "f%02d_r%02d%s" % (self.fight_no, self.round, suffix))
        try:
            ws = sorted(walls(p.g.mem))
        except Exception:
            ws = []
        nomenu = [f["name"] for f in party if _up(f) and f["name"] not in getattr(self, "menus", set())]
        title = "Fight %d, round %d: %s's turn (acted this round: %s)%s%s%s" % (
            self.fight_no, self.round, member, ", ".join(sorted(self.rseen - {member})) or "none",
            "\nkey turn: %s" % self.kt_reason if getattr(self, "kt_reason", "") else "",
            "; in contact" if self.contact_seen else "",
            ("\nno menu seen yet for %s (an NPC is played by the computer: no orders for him)" % ", ".join(nomenu))
            if nomenu and self.round > 1 else "")
        try:
            spells = {f["n"]: self._memorized(f) for f in party if _up(f)}
        except Exception as e:
            spells = {}
            self.log("KEYTURN spells unreadable: %s" % e)
        snap = {"title": title, "figs": [{k: v for k, v in f.items() if k != "memo"} for f in figs],
                "party_n": self.party_n, "walls": ws, "clouds": sorted(self.clouds),
                "spells": {str(k): v for k, v in spells.items()}}
        json.dump(snap, open(base + ".json", "w"))
        try:
            # Player 85: the doctrine's orders for every member (`go` or `rules` takes a member's)
            dst = self._doc_state(member, p, figs, party, foes)
            dline = doctrine.render(doctrine.plan_round(dict(snap, figs=figs), dst)) + "\n"
        except Exception as e:
            dline = "doctrine unreadable: %s\n" % e
        open(base + ".txt", "w").write(field.render(figs, self.party_n, ws, self.clouds, title, spells) + "\n" +
                                       dline + field.ORDER_HELP + "\n")
        self.log("KEYTURN fight %d round %d at %s's menu: the field read %s.txt; waiting for %s.orders" % (
            self.fight_no, self.round, member, base, base))
        p.note("keyturn", "fight %d round %d: %s.txt" % (self.fight_no, self.round, base))
        limit = float(os.environ.get("OP_ORDERWAIT", "3600"))
        t0, seen = time.monotonic(), None
        orders = {}
        while time.monotonic() - t0 < limit:
            if os.path.exists(base + ".orders"):
                m = os.path.getmtime(base + ".orders")
                if m != seen:
                    seen = m
                    time.sleep(1.0)       # the file written whole
                    try:
                        orders = field.parse_orders(open(base + ".orders").read())
                        names = {f["name"] for f in party}
                        bad = [n for n in orders if n not in names]
                        if bad:
                            raise ValueError("not in the party: %s" % ", ".join(bad))
                        break
                    except ValueError as e:
                        open(base + ".error", "w").write("%s\n" % e)
                        self.log("KEYTURN orders refused: %s (write the file again)" % e)
                        orders = {}
            time.sleep(2.0)
        else:
            self.log("KEYTURN no orders in %d s: the rules" % limit)
        try:
            p.g.stale = None          # the wait is no stalemate
        except Exception:
            pass
        self.log("KEYTURN orders: %s" % ("; ".join("%s %s %s %s" % (m, o["do"], o["what"], " ".join(
            "%d,%d" % c for c in o["cells"])) for m, o in orders.items()) or "none (the rules)"))
        return orders

    def _route(self, p, me, goals, nearest=False):
        """Player 46 (p46k3: ELWEN's and CEDRIC's ordered walks went the wrong way round the wall): the shortest walk
        (8 directions; no wall, no other figure's cell, no cloud) from the member's cell to any of the goal cells;
        [] if none (or already there)."""
        figs = figures(p.g.mem)
        block = walls(p.g.mem) | {c for f in figs if f["name"] != me["name"] and (_up(f) or f["n"] <= self.party_n)
                                  for c in cells(f)} | self.clouds
        start = (me["x"], me["y"])
        want = set(goals)
        # Player 85 (p84s1: a fallen troll inside a cloud): a goal is never blocked by a cloud on it (the doctrine
        # sends a holder beside a clouded troll, not into the cloud; an ordered cell is the order)
        goals = want - (block - self.clouds)
        prev, q = {start: None}, [start]
        for c in q:
            if c in goals:
                path = []
                while c:
                    path.append(c)
                    c = prev[c]
                return path[::-1]
            for _k, dx, dy in DIRS:
                n = (c[0] + dx, c[1] + dy)
                if 0 <= n[0] < 50 and 0 <= n[1] < 25 and n not in prev and (n not in block or n in goals):
                    prev[n] = c
                    q.append(n)
        if nearest and want:
            # the reachable cell nearest the goal (then the shorter walk)
            far = lambda c: min(max(abs(c[0] - g[0]), abs(c[1] - g[1])) for g in want)
            c = min(prev, key=lambda c: (far(c), len(q)))
            if far(c) < far(start):
                path = []
                while c:
                    path.append(c)
                    c = prev[c]
                return path[::-1]
        return []

    def _do_order(self, member, o, items, p, figs, party, foes):
        """Player 46: carry out one member's key-turn order (field.parse_orders) at his menu."""
        do, what, cs = o["do"], o["what"], o["cells"]
        self.log("TACTICS %s's order: %s %s %s" % (member, do, what, " ".join("%d,%d" % c for c in cs)))
        if do == "quick" and "QUICK" in items:
            return "q", "tactics: %s on QUICK (ordered)" % member
        if do == "guard" and "DONE" in items:
            self.guard = member
            return "d", "tactics: %s guards (ordered): DONE" % member
        if do == "quit" and "DONE" in items:
            # Player 108 (p108d3: ALWYN's GUARD swung at the minotaur beside him and he turned visible): DONE, QUIT
            self.quitting = member
            return "d", "tactics: %s quits (ordered): DONE" % member
        if do == "delay" and "DONE" in items:
            # Player 108 (the Lead's 19:12, Jeremy's: the strikers DELAY so Dexam spends his action first, then all
            # strike after him in the same round): DONE, then DELAY; his next line waits for the turn's return
            self.delaying = member
            return "d", "tactics: %s delays (ordered): DONE" % member
        me = next((f for f in party if f["name"] == member), None)
        if do in ("move", "hold") and "MOVE" in items:
            # Player 85: `hold` (the doctrine's walk onto a fallen troll's square: holding it once there); a goal
            # that can't be reached (a figure on it, a cloud) is walked to its nearest reachable cell, by the route,
            # never by greedy steps (p84s1: ALWYN to 32,14 for 25,12)
            q = cs[0]
            route = self._route(p, me, cs, nearest=True) if me else []
            if me is not None and len(route) <= 1 and (me["x"], me["y"]) not in cs:
                # Player 109 (p109e1: GARRET's and ALWYN's walks out of the opening were boxed in by the casters;
                # the rules then struck, and they turned visible): his next line, if he has one, at once
                nxt = self.orders.pop(member, None)
                if nxt:
                    if nxt.get("then"):
                        self.orders[member] = dict(nxt["then"][0], then=nxt["then"][1:], cont=True)
                    p.note("tactics", "%s: no walk toward %d,%d: his next line" % (member, q[0], q[1]))
                    return self._do_order(member, nxt, items, p, figs, party, foes)
                p.note("tactics", "%s: no walk toward %d,%d: the rules" % (member, q[0], q[1]))
                return None
            self.moved.add(member)
            end = route[-1] if route else q
            self.move = {"member": member, "goal": 0, "tries": 0, "blocked": set(), "last": None,
                         "square": end, "cells": [end], "flee": True, "order": do == "move",
                         "route": route}
            return "m", "tactics: %s MOVEs to %d,%d (%s)" % (member, end[0], end[1],
                                                           "to hold a fallen troll" if do == "hold" else "ordered")
        if do == "attack" and "MOVE" in items:
            t = next((f for f in foes if cs[0] in cells(f)), None)
            if t is None and what:
                # Player 110 (p110f1: Dexam walked off the ordered cell during the strikers' DELAY and the rules sent
                # them at the medusa): `attack BEHOLDER at x,y` follows the named foe nearest the cell
                named = [f for f in foes if f.get("name", "").upper().startswith(what)]
                t = min(named, key=lambda f: max(abs(f["x"] - cs[0][0]), abs(f["y"] - cs[0][1])), default=None)
            if t is not None:
                self.moved.add(member)
                near = {(c[0] + dx, c[1] + dy) for c in cells(t) for _k, dx, dy in DIRS}
                self.move = {"member": member, "goal": t["n"], "tries": 0, "blocked": set(), "last": None,
                             "focus": True, "route": self._route(p, me, near) if me else []}
                return "m", "tactics: %s MOVEs to strike figure %d at %d,%d (ordered)" % (member, t["n"], *cs[0])
            p.note("tactics", "%s: no standing foe on the ordered %d,%d: the rules" % (member, cs[0][0], cs[0][1]))
            return None
        if do == "cast" and "CAST" in items:
            self.order = [member, what, 0]
            self.scan = None
            if cs:
                self.cell_aim[member] = list(cs)
            return "c", "tactics: %s casts %s (ordered)" % (member, what)
        if do == "use" and "USE" in items:
            u = {"member": member, "item": what, "when": "r", "round": 1, "vs": "", "aim": "", "swap": o.get("swap", ""),
                 "hurt": 0, "ready": False, "done": False}
            self.use = {"member": member, "item": u, "word": what, "phase": "use", "n": 0, "readied": 0,
                        "swapped": False}
            if cs:
                self.cell_aim[member] = list(cs)
            return "u", "tactics: %s USEs %s (ordered)" % (member, what)
        if do == "scroll" and "USE" in items:
            # Player 100: a spell from a readied scroll (the `scrolls` path: each readied scroll's list until one has it)
            self.use = {"member": member, "spell": what, "tried": set(), "row": None}
            if cs:
                self.cell_aim[member] = list(cs)
            self.log("TACTICS %s uses a scroll: %s (ordered)" % (member, what))
            return "u", "tactics: %s USEs a scroll (%s, ordered)" % (member, what)
        if do == "ready" and "USE" in items:
            # Player 100 (the Lead 08:20, Player 99's (b)): READY an item mid-fight (a bow for a helpless efreet out of
            # reach): `uses ... ready`'s path: the items page, READY on the row, EXIT; the turn is kept (his next line)
            u = {"member": member, "item": what, "when": "r", "round": 1, "vs": "", "aim": "", "swap": "",
                 "hurt": 0, "ready": True, "done": False}
            self.use = {"member": member, "item": u, "word": what, "phase": "reready", "n": 0}
            self.log("TACTICS %s readies %s (ordered, round %d)" % (member, what, self.round))
            return "u", "tactics: %s USE: ready %s (ordered)" % (member, what)
        if do == "shoot" and "AIM" in items:
            # Player 100: a bow's AIM at the figure on that cell first, helpless or not (_aim_shoot's `want`)
            self.order, self.far, self.scan = [member, "ATTACK", 0], True, None
            self.want = (member, tuple(cs[0]))
            return "a", "tactics: %s shoots at %d,%d (ordered): AIM" % (member, cs[0][0], cs[0][1])
        p.note("tactics", "%s: the order %s isn't on his menu (%s): the rules" % (member, do, " ".join(items)))
        return None

    def _manual(self, st, p, sc, me, member, spell, figs, foes, cur, can):
        """Player 43 (Gold Box Guide 10's (b), Jeremy 15:22 / 15:46: aim by MANUAL, no NEXT/PREV scans): M, then the
        cursor keys straight to the target's nearest cell, then TARGET. The cursor opens where the aim is (the caster
        at the aim's start and after each pick: Player 35's reading); its cell is counted from there. On the target's
        cell the right panel must show the target's name, else the count is off and the old scan takes over
        (nomanual). No TARGET there: out of reach or sight; the next target. Returns None to hand over to the scan."""
        b = st["bottom"]
        inman = b.startswith("(USE CURSOR KEYS)")
        byn = {f["n"]: f for f in figs}
        left = [t for t in sc["targets"] if t not in sc["picked"] and t not in sc.setdefault("mbad", set())
                and t in byn and (_up(byn[t]) or (spell.startswith("CURE") and byn[t]["status"] == 4))]
        if spell == "HOLD PERSON" and not sc["picked"]:
            persons = {f["n"] for f in foes if not _not_person(f)}
            left = [t for t in left if t in persons]
        # Player 86 (p86a2 round 3: FAELAR's cloud, its ordered cell refused, fell back to figure 15 at 29,12 and its
        # 2x2 took TOMAS at 29,13: he went down helpless and stayed out for the waves): an area spell's fallback never
        # aims where one of ours (up or down) would be inside
        area = {"STINKING CLOUD": lambda a, q: 0 <= q[0] - a[0] <= 1 and 0 <= q[1] - a[1] <= 1,
                "FIREBALL": lambda a, q: (q[0] - a[0]) ** 2 + (q[1] - a[1]) ** 2 <= 10,
                "ICE STORM": lambda a, q: (q[0] - a[0]) ** 2 + (q[1] - a[1]) ** 2 <= 10,   # Player 97: kept as wide
                "SLEEP": lambda a, q: abs(q[0] - a[0]) <= 1 and abs(q[1] - a[1]) <= 1}.get(spell)
        if area is not None:
            pn = getattr(self, "party_n", 0) or 0
            ours = [(f["x"], f["y"]) for f in figs if f["n"] <= pn]
            left = [t for t in left if not any(area((byn[t]["x"], byn[t]["y"]), q) for q in ours)]
        # (p43b2: ELWEN's Cure Light Wounds walked the cursor 6 squares to DORN: touch) only targets in range
        # (Player 45: an item's aim has the item's range, level 6 (ours' DS:0x6DBF reading), not the bearer's: unfiltered;
        # no TARGET out of reach goes to the next target)
        rng = None if self.item_aim else spell_range(spell, me)
        if rng is not None:
            try:
                dist = aim_dist(p.g.mem)
            except Exception:
                dist = {}
            left = [t for t in left if dist.get(t, _dist(me, byn[t])) <= rng]
        if not inman:
            if sc.get("mout"):
                # back on the AIM menu after MANUAL's EXIT
                sc["mout"] = False
                if sc.get("nomanual"):
                    return None                  # the count was off: the scan from here
                if sc["picked"]:
                    return "e", "tactics: %s %s: MANUAL: no more targets: EXIT" % (member, spell)
                p.note("tactics", "%s: %s can reach none of its targets (MANUAL)" % (member, spell))
                self.refused.add((member, spell))
                self.unreach[(member, spell)] = 2
                return "e", "tactics: %s %s: no target in reach: EXIT" % (member, spell)
            if not left:
                return None
            if cur == left[0] and can:
                return self._take(member, spell, cur)      # already on it (Bless, Prayer: the caster)
            start = byn.get(cur) if cur is not None else me
            sc["cursor"] = ((start or me)["x"], (start or me)["y"])
            sc["mgoal"] = left[0]
            self.log("TACTICS %s's %s: MANUAL from %s to figure %d" % (member, spell, sc["cursor"], left[0]))
            return "m", "tactics: %s %s: MANUAL" % (member, spell)
        if sc.get("cursor") is None:
            # after a pick inside MANUAL: on with the count only if the panel shows the caster (names unique)
            if st["rows"][1].strip("? ").strip() == me["name"]:
                sc["cursor"] = (me["x"], me["y"])
            else:
                sc["nomanual"] = True
                sc["mout"] = True
                self.log("TACTICS MANUAL after a pick: the panel shows %r: the scan takes over" % st["rows"][1].strip())
                return "e", "tactics: MANUAL with no cursor count: EXIT to the scan"
        if sc.get("mgoal") not in left:
            if not left:
                sc["mout"] = True
                p.note("tactics", "%s: %s: MANUAL: no target left (%d picked)" % (member, spell, len(sc["picked"])))
                return "e", "tactics: %s %s: MANUAL: no target left: EXIT" % (member, spell)
            sc["mgoal"] = left[0]
        t = byn[sc["mgoal"]]
        cx, cy = sc["cursor"]
        aim = min(cells(t), key=lambda c: max(abs(c[0] - cx), abs(c[1] - cy)))
        if spell == "STINKING CLOUD":
            # Player 63 (p62b1-p63c2, all 12 troll tries: the cloud was aimed at troll 10's lower cell 27,12, nearest
            # the caster, and its 2x2 (the aim, E, SE, S: Talonius' CloudCell; the map's terrain 30 read at 27-28,
            # 12-13 in p63c2) gassed VOSS at 27,13 and GRUM at 28,13): aim at the cell the target test checked, the
            # figure's corner
            aim = getattr(self, "cloud_cell", {}).get(t["n"], (t["x"], t["y"]))
        dx, dy = (aim[0] > cx) - (aim[0] < cx), (aim[1] > cy) - (aim[1] < cy)
        if (dx, dy) != (0, 0):
            if sc["steps"] - sc["scan0"] > 120:
                sc["nomanual"] = True
                sc["mout"] = True
                return "e", "tactics: MANUAL ran long: EXIT to the scan"
            sc["cursor"] = (cx + dx, cy + dy)
            k = next(k for k, a, b2 in DIRS if (a, b2) == (dx, dy))
            return k, "tactics: MANUAL cursor to %d,%d (figure %d at %d,%d)" % (cx + dx, cy + dy, t["n"], aim[0], aim[1])
        name = st["rows"][1].strip("? ").strip()
        if os.environ.get("OP_AIMDEBUG"):
            self.log("AIMDEBUG manual at %s on figure %d %r panel %r bottom %r" % (sc["cursor"], t["n"], t["name"], name,
                                                                                  b))
        if name and name not in {f["name"] for f in figs} and sc.get("repoll", 0) < 3:
            # (p43b2: the panel read '\\' on BRAM's cell: read mid-redraw) CENTER redraws, the cursor stays
            sc["repoll"] = sc.get("repoll", 0) + 1
            return "c", "tactics: MANUAL: the panel unread (%r): CENTER and read again" % name
        sc["repoll"] = 0
        if name and name != t["name"]:
            self.log("TACTICS MANUAL count off: the panel shows %r, figure %d is %r: the scan takes over" % (
                name, t["n"], t["name"]))
            sc["nomanual"] = True
            sc["mout"] = True
            return "e", "tactics: MANUAL count off: EXIT to the scan"
        if "TARGET" in b.split():
            sc["mout"] = False
            k = self._take(member, spell, t["n"])
            sc["cursor"] = None
            return k
        sc["mbad"].add(t["n"])
        p.note("tactics", "%s: %s: MANUAL: no TARGET on figure %d" % (member, spell, t["n"]))
        sc["mgoal"] = None
        return self._manual(st, p, sc, me, member, spell, figs, foes, cur, can)

    def _aimed(self, st, lst, at, figs):
        """The figure aimed at: the aim list's entry DS:0xBEFD - 1; when that is out of the list (p30b2, p30c1: a
        begun spell's aim at a later turn) the right panel's name and HITPOINTS, if one figure only matches."""
        name = st["rows"][1].strip("? ").strip()
        # Player 39 (p39a1: LIRA's begun Haste at her next turn: the aim index stayed on figure 40 through all 53 NEXTs
        # and no party member was ever seen): a party member's name on the panel is unique, so it comes first
        pm = [f["n"] for f in figs if f["n"] <= self.party_n and f["name"] == name]
        if len(pm) == 1:
            return pm[0]
        if 0 <= at < len(lst):
            return lst[at]
        hp = st["rows"][3].strip("? ").split()
        hp = int(hp[-1]) if hp and hp[-1].isdigit() else None
        m = [f["n"] for f in figs if f["name"] == name and (hp is None or f["hp"] == hp)]
        if len(m) == 1:
            return m[0]
        live = [n for n in m if n not in (self.scan or {}).get("picked", set())]
        return live[0] if live else None

    def _take(self, member, spell, target):
        sc = self.scan
        sc["picked"].add(target)
        sc["goal"] = None
        sc["scan0"], sc["ok"] = sc["steps"], set()      # Player 35: the aim is back on the caster: scan again
        if spell == "HOLD PERSON":
            self.held.add(target)
            self.held_at = getattr(self, "held_at", {})
            self.held_at[target] = getattr(self, "mturns", 0)
        if spell == "SLEEP":
            self.slept[target] = self.slept.get(target, 0) + 1
            try:                         # Player 58: the aim square, so no later Sleep this fight overlaps it
                t = {f["n"]: f for f in figures(self._mem)}.get(target)
                if t:
                    self.sleep_aims = getattr(self, "sleep_aims", []) + [(t["x"], t["y"])]
            except Exception:
                pass
        if spell == "STINKING CLOUD":
            # Player 42 (Guide 10 (a): no member inside an area spell): the cloud's 2x2 (aim, right, below, below-right)
            # is kept out of every MOVE walk for the rest of the fight
            try:
                t = {f["n"]: f for f in figures(self._mem)}.get(target)
                if t:
                    cx0, cy0 = getattr(self, "cloud_cell", {}).get(target, (t["x"], t["y"]))
                    self.clouds |= {(cx0 + dx, cy0 + dy) for dx in (0, 1) for dy in (0, 1)}
            except Exception:
                pass
        if spell == "SLOW":
            try:
                figs = {f["n"]: f for f in figures(self._mem)}
                me, t = figs.get(self.scan["spell"][0]), figs.get(target)
                k = max(me["mu"], 1) if me else 1
                foes = sorted((f for f in figs.values() if f["n"] > self.party_n and _up(f)), key=lambda f: _dist(t, f))
                self.slowed |= {f["n"] for f in foes[:k]}
            except Exception:
                self.slowed.add(target)
        self.log("TACTICS %s's %s at figure %d" % (member, spell, target))
        self.order = None
        return "t", "tactics: %s %s at figure %d" % (member, spell, target)


def _white(im, r):
    for x in range(8, 312):
        for y in range(r * 8, r * 8 + 8):
            if im.getpixel((x, y)) == (255, 255, 255):
                return True
    return False
