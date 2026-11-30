#!/usr/bin/env python3
"""Player 77: the gear review (Jeremy 2026-11-30 11:59, with Gold Box Guide 15's five changes, 12:05, accepted by the
Lead 12:06). Run at every town step before selling and after any find; its table goes in the route-log.

  gear.py <save dir> [--front=A,B,C,D] [--foes=M11|<MON file>:<NAME>,<NAME>...] [--shop] [--plan=<plan file>]
         [--keep=DURGIN:PLATE,DURGIN:SHIELD +1]

For each member, every item held by anyone (and with --shop, every plain weapon, shield and armour type the shops sell:
Pool's shops have no magic stock) that his classes may use (ITEMS byte 13 against the record's 0xB0):
- **Weapons by expected damage a round**, weapon and shield as one set: the hit chance from the base THAC0 (record
  0x2D), strength (melee weapons, ITEMS byte 14 bit 2; Gauntlets of Ogre Power make it 18/00 while readied), DEX
  (missile weapons, bit 1), the plus (and an elf's +1 with a sword or a bow), times the average damage (the foe's size:
  ITEMS bytes 9-11 against man-sized, 2-4 against large, as the game keeps them), times the attacks (record 0xA1's
  half-attacks for melee; a bow's from ITEMS byte 5), against each of the next marker's foes (their AC, THAC0, damage
  and size from the game's MON<n>CHA.DAX records); AC 5 and AC 0 when no foes are named. "+3 vs Undead" counts +3
  against undead. Wights, wraiths, spectres and vampires take nothing from a weapon without a plus (*book*).
- **Bows for the opening rounds only** (a bow can't fire with an enemy adjacent; Lead 12:06): their own column.
- **Armour and protective items by the AC** worked out as the game does (party_member.gd recalculate: the best body
  armour or bracers, the shield, cloaks and other pluses, the best ring of protection but none with magic armour, DEX),
  checked against the sheet's AC (record 0x111) for what is readied now.
- **Saves beside AC:** the record's five (0x6D-0x71, Pool's VIEW doesn't show them) with a readied Ring of
  Protection's plus taken off (the Lead 12:06: "a Ring of Protection +n: n to saves"; ring plus with magic armour: shown
  as the ring's, not tested in DOSBox).
- **Each item where it adds most** over what the member uses now: a member's value a round is the damage he deals
  less the damage he takes (front line in full, the back line at a third), averaged over the foes; moves are taken
  best first, the front line breaking ties, until none gains (a swap gives the holder the taker's old item back).
- **Never sell a better item or the best spare of a kind:** --plan reads the plan's `sellitems` lines and flags each
  item sold that a member would ready, or that is the best spare of its kind.
- **Identify before readying:** a readied item whose name is still hidden (item byte 53 not 0) is flagged.
The Manual of Bodily Health is never moved, sold or used (Jeremy).
Exit 0 always (a review, not a gate; grade.py's FLAG lines come from `flags()`)."""
import glob
import os
import re
import struct
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import ledger     # noqa: E402

LAB = os.environ.get("OP_LAB", "/home/aaron/gbr/player_lab")
GAME = os.environ.get("OP_GAME", os.path.join(LAB, "game"))
CLASSES = ["CLERIC", "DRUID", "FIGHTER", "PALADIN", "RANGER", "MAGIC-USER", "THIEF", "MONK"]
SHORT = {"CLERIC": "C", "DRUID": "D", "FIGHTER": "F", "PALADIN": "P", "RANGER": "R", "MAGIC-USER": "MU", "THIEF": "T",
         "MONK": "Mk"}
RACES = ["MONSTER", "DWARF", "ELF", "GNOME", "HALF-ELF", "HALFLING", "HALF-ORC", "HUMAN"]
ELF_WEAPONS = (36, 37, 41, 42, 43, 44)
# the shops' plain stock considered by --shop (item type: name; the weapons' names from the saves' items and their
# dice in ITEMS; Pool's shops sell no magic)
SHOP = {8: "Dagger", 12: "Flail", 20: "Hammer", 23: "Mace", 24: "Morning Star", 33: "Quarter Staff",
        34: "Bastard Sword", 35: "Broad Sword", 36: "Long Sword", 37: "Short Sword", 38: "Two-Handed Sword",
        44: "Short Bow", 43: "Long Bow", 55: "Chain Mail", 57: "Banded Mail", 58: "Plate Mail", 59: "Shield"}
# the next marker's foes (the game's monster files)
FOES = {"M11": (4, ["SKELETON", "ZOMBIE", "GHOUL", "WIGHT", "MUMMY", "SPECTRE", "VAMPIRE"])}
UNDEAD = ("SKELETON", "ZOMBIE", "GHOUL", "GHAST", "WIGHT", "WRAITH", "MUMMY", "SPECTRE", "VAMPIRE", "SHADOW",
          "GIANT SKELETON", "JUJU ZOMBIE")
HALF_EDGED = ("SKELETON",)   # take half from weapons not blunt (ITEMS byte 7 != 128; GAME.OVR's effect 0x73, item_types.gd)
# level drainers (*book*; poolrad.md: a spectre's hit drains two): a hit taken costs the levels' worth, counted here as
# DRAIN_COST hit points a level (Player 77: p77D1-D3, four wights drained GARRET 6 -> 3 while the review, weighing a
# wight's 1d4 alone, had traded his shield for the two-hander)
DRAINS = {"WIGHT": 1, "WRAITH": 1, "SPECTRE": 2, "VAMPIRE": 2}
DRAIN_COST = 15
MAGIC_ONLY = ("WIGHT", "WRAITH", "SPECTRE", "VAMPIRE")      # *book*: hit only by magic (or silver) weapons
CONSUMABLE = ledger.CONSUMABLE
NEVER = ("MANUAL",)
MIN_GAIN = 0.25    # a move must gain this much a round (each costs a trade and a ready in the game)


# -- the game's tables ---------------------------------------------------------------------------------------------
_T = None


def types():
    global _T
    if _T is None:
        d = open(os.path.join(GAME, "ITEMS"), "rb").read()
        _T = [d[2 + 16 * i:18 + 16 * i] for i in range((len(d) - 2) // 16)]
    return _T


def trec(t):
    return types()[t] if 0 <= t < len(types()) else bytes(16)


def signed(b):
    return b - 256 if b > 127 else b


def dice_avg(n, s, b):
    return n * (s + 1) / 2 + signed(b) if n and s else 0


def read_dax(path):
    d = open(path, "rb").read()
    hlen = struct.unpack_from("<H", d, 0)[0]
    out = {}
    for i in range(0, hlen, 9):
        rid, off, raw, comp = struct.unpack_from("<BiHH", d, 2 + i)
        src, o, j = d[2 + hlen + off:2 + hlen + off + comp], bytearray(), 0
        while j < len(src) and len(o) < raw:
            n = signed(src[j])
            j += 1
            if n >= 0:
                o += src[j:j + n + 1]
                j += n + 1
            else:
                o += bytes([src[j]]) * (-n)
                j += 1
        out[rid] = bytes(o)
    return out


def foes(spec):
    """[(name, ac, thac0, avg damage a round, large)] from the game's monster records; AC 5 and AC 0 by default."""
    if not spec:
        return [("AC 5", 5, 15, 5.0, False), ("AC 0", 0, 13, 6.0, False)]
    if spec in FOES:
        mon, want = FOES[spec]
    else:
        f, rest = spec.split(":", 1)
        mon, want = int(f), [w.strip().upper() for w in rest.split(",")]
    recs = read_dax(os.path.join(GAME, "MON%dCHA.DAX" % mon))
    out = []
    for w in want:
        for r in recs.values():
            if r[1:1 + r[0]].decode("latin1") == w:
                ha = r[0xA1] / 2.0 + r[0xA2] / 2.0
                avg = dice_avg(r[0xA3], r[0xA5], r[0xA7]) * max(r[0xA1], 1) / 2.0
                out.append((w, 60 - r[0xA9], 60 - r[0x2D], avg if ha else 0.0, r[0x6C] > 0x80 or (r[0x6C] & 7) > 1))
                break
    return out


# -- the party -----------------------------------------------------------------------------------------------------
def strength_group(s, e):
    if s < 18:
        return s
    if s > 18:
        return s + 5
    return 18 if e == 0 else 19 if e <= 50 else 20 if e <= 75 else 21 if e <= 90 else 22 if e <= 99 else 23


def str_hit(g):
    return -3 if g <= 3 else -2 if g <= 5 else -1 if g <= 7 else 0 if g <= 16 else 1 if g <= 19 else 2 if g <= 22 \
        else 3 if g <= 25 else 4 if g <= 27 else g - 23


def str_dmg(g):
    return -2 if g <= 2 else -1 if g <= 5 else 0 if g <= 15 else 1 if g == 16 else g - 16 if g <= 19 \
        else g - 17 if g <= 29 else 14


def dex_ac(x):
    return 0 if x <= 0 or x > 25 else -4 if x <= 3 else x - 7 if x <= 6 else 0 if x <= 14 else x - 14 if x <= 18 \
        else 4 if x <= 20 else 5


def dex_missile(x):
    return -4 if x <= 2 else x - 6 if x <= 5 else 0 if x <= 15 else x - 15 if x <= 18 else 3


def natural_strength(save_dir, name):
    """The member's own STR: the record's, unless he wears the Gauntlets; then the first save of the run's lineage
    (marker.py's) that has him without them."""
    try:
        import marker
        segs, root = marker.lineage(save_dir)
        dirs = [os.path.join(LAB, ".lab/player/saves/p2start", root)] + [
            os.path.join(LAB, ".lab/player/saves", r, c) for r, c in reversed(segs) if c]
    except Exception:
        dirs = []
    for d in dirs:
        for f in glob.glob(os.path.join(d, "CHRDAT*.SAV")):
            r = open(f, "rb").read()
            if r[1:1 + r[0]].decode("latin1") == name:
                its = ledger.items(f[:-4] + ".ITM")
                if not any("GAUNTLETS" in i["name"].upper() and i["ready"] for i in its):
                    return r[0x10], r[0x16]
    return None


def party(save_dir):
    ms = []
    for f in sorted(glob.glob(os.path.join(save_dir, "CHRDAT*.SAV"))):
        r = open(f, "rb").read()
        lv = {CLASSES[i]: r[0x96 + i] for i in range(8) if r[0x96 + i]}
        its = ledger.items(f[:-4] + ".ITM")
        for i, it in enumerate(its):
            it["id"] = (os.path.basename(f), i)
        m = {"name": r[1:1 + r[0]].decode("latin1"), "levels": lv, "race": RACES[r[0x2E]] if r[0x2E] < 8 else "?",
             "str": (r[0x10], r[0x16]), "dex": r[0x13], "base_hit": r[0x2D], "base_ac": r[0xA9], "half": r[0xA1],
             "str_applies": r[0xAA] != 0, "cf": r[0xB0], "saves": list(r[0x6D:0x72]), "sheet_ac": 60 - r[0x111],
             "sheet_thac0": 60 - r[0x110], "items": its}
        if any("GAUNTLETS" in i["name"].upper() and i["ready"] for i in its):
            m["natural"] = natural_strength(save_dir, m["name"])
        ms.append(m)
    return ms


def cls(m):
    return "/".join("%s%d" % (SHORT[c], n) for c, n in m["levels"].items())


def slot(it):
    return trec(it["type"])[0]


def kind(it):
    """weapon / shield / body / ring / other-ac / gauntlets / ammo / None (not gear)."""
    n = it["name"].upper()
    if any(w in n for w in CONSUMABLE + NEVER) or "KEY" in n:
        return None
    t = trec(it["type"])
    if "GAUNTLETS OF OGRE" in n:
        return "gauntlets"
    if t[0] == 0 and (t[9] or t[2]):
        return "weapon"
    if t[0] == 10 and it["type"] in (28, 73):
        return "ammo"
    if t[6] & 0x80:
        a = t[6] & 0x7F
        if t[0] == 1:
            return "shield"
        if a:
            return "body"
        return "ring" if t[0] == 9 else "other"
    return None


def usable(m, it):
    return bool(trec(it["type"])[13] & m["cf"]) or trec(it["type"])[13] == 0


def ac_of(m, kit):
    """The AC with the kit readied (party_member.gd recalculate)."""
    ring = other = body = sh = 0
    magic_armor = False
    for it in kit:
        t = trec(it["type"])
        if not t[6] & 0x80:
            continue
        a = t[6] & 0x7F
        if t[0] == 1:
            sh = a + it["plus"]
        elif a == 0:
            if t[0] == 9:
                ring = max(ring, it["plus"])
            else:
                other += it["plus"]
        elif a + it["plus"] > body:
            body = a + it["plus"]
            magic_armor = it["plus"] > 0 and t[0] == 2
    if magic_armor:
        ring = 0
    return 60 - (max(body, m["base_ac"]) + sh + other + ring + dex_ac(m["dex"]))


def strength(m, kit):
    if any(kind(i) == "gauntlets" for i in kit):
        return (18, 100)
    if "natural" in m and m["natural"]:
        return m["natural"]
    return m["str"]


def weapon_line(m, kit, foe, w=None):
    """(hit chance, damage a hit, attacks) of the kit's weapon (or w) against one foe."""
    name, fac, _, _, large = foe
    w = w or next((i for i in kit if kind(i) == "weapon"), None)
    hit = m["base_hit"]
    g = strength_group(*strength(m, kit))
    if w is None:
        n, s, b = 1, 2, 0
        dmg = dice_avg(n, s, b)
        melee, dexb, plus, half = True, False, 0, m["half"]
    else:
        t = trec(w["type"])
        n, s, b = (t[2], t[3], t[4]) if large else (t[9], t[10], t[11])
        dmg = dice_avg(n, s, b)
        melee, dexb = bool(t[14] & 0x04), bool(t[14] & 0x02)
        plus = w["plus"]
        if "VS UNDEAD" in w["name"].upper() and name in UNDEAD:
            m3 = re.search(r"\+(\d+) VS UNDEAD", w["name"].upper())
            plus = int(m3.group(1)) if m3 else plus
        half = t[5] if t[5] else m["half"]
        if t[14] & 0x08:      # a launcher: its ammunition's plus
            ammo = [i for i in m["items"] if kind(i) == "ammo"]
            plus += max([a["plus"] for a in ammo], default=0)
        if m["race"] == "ELF" and w["type"] in ELF_WEAPONS:
            hit += 1
        if name in MAGIC_ONLY and w["plus"] <= 0:
            return 0.0, 0.0, half / 2.0
    if melee and m["str_applies"]:
        hit += str_hit(g)
        dmg += str_dmg(g)
    if dexb:
        hit += dex_missile(m["dex"])
    hit += plus
    dmg += plus
    if name in HALF_EDGED and w is not None and trec(w["type"])[7] != 128:
        dmg /= 2.0
    thac0 = 60 - hit
    p = min(0.95, max(0.05, (21 - (thac0 - fac)) / 20.0))
    return p, max(dmg, 1.0), half / 2.0


def value(m, kit, fs, front):
    """Damage dealt less damage taken a round, averaged over the foes (the back line takes a third)."""
    ac = ac_of(m, kit)
    tot = 0.0
    for f in fs:
        p, d, a = weapon_line(m, kit, f)
        taken = min(0.95, max(0.05, (21 - (f[2] - ac)) / 20.0)) * (f[3] + DRAIN_COST * DRAINS.get(f[0], 0))
        tot += p * d * a - (1.0 if front else 1 / 3.0) * taken
    return tot / max(1, len(fs))


def dealt(m, kit, fs):
    return [weapon_line(m, kit, f) for f in fs]


def readied(m):
    return [i for i in m["items"] if i["ready"] and kind(i)]


def fits(kit, it):
    """The kit with `it` readied in its place (a two-hander drops the shield; a shield drops a two-hander)."""
    k = kind(it)
    out = [i for i in kit if i is not it]
    if k in ("weapon", "body", "shield", "gauntlets"):
        out = [i for i in out if kind(i) != k]
    if k == "ring":
        rings = [i for i in out if kind(i) == "ring"]
        if len(rings) >= 2:
            out.remove(min(rings, key=lambda i: i["plus"]))
    if k == "weapon" and trec(it["type"])[1] >= 2:
        out = [i for i in out if kind(i) != "shield"]
    if k == "shield":
        out = [i for i in out if not (kind(i) == "weapon" and trec(i["type"])[1] >= 2)]
    return out + [it]


def review(save_dir, front=None, foe_spec=None, shop=False, keep=()):
    """keep: [(member, item words)] a standing rule holds readied (Jeremy: DURGIN in plate and Shield +1)."""
    ms = party(save_dir)
    fs = foes(foe_spec)
    front = [f.upper() for f in (front or [])]
    order = sorted(ms, key=lambda m: (m["name"] not in front, front.index(m["name"]) if m["name"] in front else 0))
    kits = {m["name"]: readied(m) for m in ms}
    holder = {}
    pool = []
    for m in ms:
        for it in m["items"]:
            if kind(it) in ("weapon", "shield", "body", "ring", "other", "gauntlets"):
                pool.append(it)
                holder[id(it)] = m["name"]
    if shop:
        for t, n in SHOP.items():
            it = {"name": n + " (shop)", "type": t, "plus": 0, "ready": 0, "flags": 0, "weight": 0, "shop": True}
            pool.append(it)
            holder[id(it)] = "shop"
    by = {m["name"]: m for m in ms}
    start = {n: value(by[n], k, fs, n in front) for n, k in kits.items()}

    def climb(kits, first=None):
        moves = []
        for step in range(30):
            best, cands = None, []
            for m in order:
                cur = kits[m["name"]]
                v0 = value(m, cur, fs, m["name"] in front)
                for it in pool:
                    if it in cur or not usable(m, it):
                        continue
                    new = fits(cur, it)
                    if any(n2 in kits and not any(w in i["name"].upper() for i in (new if n2 == m["name"] else kits[n2]))
                           for n2, w in keep if n2 == m["name"] or it in kits.get(n2, [])):
                        continue                       # a kept item would come off
                    if it.get("flags") and not it.get("shop"):
                        continue                       # identify first
                    if kind(it) == "weapon" and trec(it["type"])[14] & 0x08:
                        continue                       # bows: the opening rounds' column, not the melee set
                    gain = value(m, new, fs, m["name"] in front) - v0
                    h = next((n for n, k in kits.items() if it in k), None)
                    back = None
                    if h and h != m["name"]:
                        hk = kits[h]
                        out = [i for i in cur if i not in new]
                        swap = next((i for i in out if kind(i) == kind(it) and usable(by[h], i)), None)
                        hk2 = [i for i in hk if i is not it]
                        if swap:
                            hk2 = fits(hk2, swap)
                        if kind(it) == "weapon" and not swap:
                            spare = [i for i in pool if kind(i) == "weapon" and holder[id(i)] == h and
                                     not any(i in k for k in kits.values()) and usable(by[h], i) and not i.get("flags")]
                            if spare:
                                hk2 = max((fits(hk2, i) for i in spare), key=lambda k: value(by[h], k, fs, h in front))
                        gain += value(by[h], hk2, fs, h in front) - value(by[h], hk, fs, h in front)
                        back = (h, hk2)
                    if gain > MIN_GAIN:
                        cands.append((gain, m["name"], it, new, back))
                    if gain > MIN_GAIN and (best is None or gain > best[0] + 1e-9):
                        best = (gain, m["name"], it, new, back)
            if step == 0 and first is not None:
                cands.sort(key=lambda c: -c[0])
                if first >= len(cands):
                    return None
                best = cands[first]
            if not best:
                break
            gain, n, it, new, back = best
            kits[n] = new
            if back:
                kits[back[0]] = back[1]
            moves.append((n, it, gain, back[0] if back else holder[id(it)]))
        return kits, moves

    def total(k):
        return sum(value(by[n], kk, fs, n in front) for n, kk in k.items())

    tries = [climb(dict(kits))] + [climb(dict(kits), i) for i in range(6)]
    kits, moves = max([t for t in tries if t], key=lambda t: total(t[0]))
    return ms, fs, front, kits, start, moves, pool, holder


def saves_line(m, kit):
    ring = max([i["plus"] for i in readied(m) if kind(i) == "ring" and "PROTECTION" in i["name"].upper()], default=0)
    base = [s + ring for s in m["saves"]]       # the record's, with today's ring taken off (lower is better)
    ring2 = max([i["plus"] for i in kit if kind(i) == "ring" and "PROTECTION" in i["name"].upper()], default=0)
    return "/".join(str(s) for s in base), "/".join(str(s - ring2) for s in base)


def bow_line(m, fs):
    bows = [i for i in m["items"] if kind(i) == "weapon" and trec(i["type"])[14] & 0x08 and usable(m, i)]
    ammo = sum(i["count"] or 1 for i in m["items"] if kind(i) == "ammo")
    if not bows:
        return "-"
    b = max(bows, key=lambda i: i["plus"])
    d = sum(p * dm * a for p, dm, a in dealt(m, [b], fs)) / max(1, len(fs))
    return "%s %.1f (%d arrows)" % (b["name"], d, ammo)


def _bow_type(r):
    # (ITEMS: the bows, 41-44 and 94-96, are two-handed (byte 1 = 2) with byte 14 11 or 15; bit 3 alone also covers
    # slings, darts and the like)
    return r[0] == 0 and r[1] == 2 and r[14] in (11, 15)


def is_bow(it):
    return kind(it) == "weapon" and _bow_type(trec(it["type"]))


def bow_capable(m):
    """Player 78: some bow type in ITEMS that the member's classes may use (a bow: ITEMS byte 14 bit 3, as bow_line)."""
    for t in range(len(types())):
        r = trec(t)
        if _bow_type(r) and r[13] & m["cf"]:
            return True
    return False


def has_bow(m):
    return any(is_bow(i) and usable(m, i) for i in m["items"]) and any(kind(i) == "ammo" for i in m["items"])


def parse_keep(text):
    return [(k.split(":", 1)[0].upper(), k.split(":", 1)[1].upper()) for k in (text or "").split(",") if ":" in k]


def flags(save_dir, front=None, foe_spec=None, plan=None, keep=()):
    """grade.py's lines: a member using a worse item than an unused one he holds; a readied unidentified item; a sale
    (the plan's `sellitems`) of an item someone would ready or of the best spare of its kind."""
    ms, fs, front, kits, start, moves, pool, holder = review(save_dir, front, foe_spec, True, keep)
    out = []
    for n, it, gain, frm in moves:
        if frm == n:
            out.append(("FLAG", "GEAR %s uses a worse item than his unused %s (+%.2f a round: gear.py)" % (
                n, it["name"], gain)))
    for m in ms:
        for it in m["items"]:
            if it["ready"] and it["flags"]:
                out.append(("note", "GEAR %s has %s readied unidentified (identify first)" % (m["name"], it["name"])))
    # Player 78 (Jeremy's standing rule, the Lead 2026-11-30 16:23; Decisions, every Gold Box game): everyone whose class
    # can use a bow carries one with arrows, magic first; a magic bow or magic arrows are never sold while someone who
    # can use them lacks a bow
    lack = [m["name"] for m in ms if bow_capable(m) and not has_bow(m)]
    for n in lack:
        out.append(("FLAG", "GEAR %s can use a bow and carries no bow with arrows (Jeremy's bow rule)" % n))
    if plan and os.path.exists(plan):
        for ln in open(plan):
            w = ln.split("#", 1)[0].split(None, 2)
            if len(w) < 3 or w[0] != "sellitems":
                continue
            who = w[1].upper()
            for words in w[2].split(","):
                words = words.strip().upper()
                for it in [i for i in pool if holder[id(i)] == who and words and words in i["name"].upper()]:
                    used = [k for k, kit in kits.items() if it in kit]
                    same = [i for i in pool if kind(i) == kind(it) and i is not it and not i.get("shop") and
                            not any(i in kit for kit in kits.values())]
                    best_spare = kind(it) and not any(i["plus"] >= it["plus"] for i in same) and it["plus"] > 0
                    if lack and it["plus"] > 0 and (is_bow(it) or kind(it) == "ammo"):
                        out.append(("FLAG", "GEAR the plan sells %s's magic %s while %s lack a bow (Jeremy's bow "
                                            "rule)" % (who, it["name"], ", ".join(lack))))
                    if used:
                        out.append(("FLAG", "GEAR the plan sells %s's %s, which %s would ready" % (
                            who, it["name"], used[0])))
                    elif best_spare:
                        out.append(("FLAG", "GEAR the plan sells %s's %s, the best spare %s" % (
                            who, it["name"], kind(it))))
    return out


def main():
    a = [x for x in sys.argv[1:] if not x.startswith("--")]
    o = dict(x[2:].split("=", 1) if "=" in x else (x[2:], "1") for x in sys.argv[1:] if x.startswith("--"))
    front = o["front"].split(",") if o.get("front") else None
    keep = parse_keep(o.get("keep"))
    ms, fs, front, kits, start, moves, pool, holder = review(a[0], front, o.get("foes"), "shop" in o, keep)
    by = {m["name"]: m for m in ms}
    print("GEAR %s; foes: %s; front %s" % (os.path.basename(os.path.normpath(a[0])),
                                           ", ".join("%s AC %d%s" % (f[0], f[1], " L" if f[4] else "") for f in fs),
                                           ",".join(front) or "-"))
    print()
    print("| member | class | readied now | AC (sheet) | saves now | damage a round now (each foe) | value now |"
          " review's kit | AC | saves | damage a round | value | bow (opening rounds) |")
    print("|---|---|---|---|---|---|---|---|---|---|---|---|---|")
    for m in ms:
        n = m["name"]
        cur = readied(m)
        new = kits[n]
        s0, s1 = saves_line(m, new)
        d0 = " ".join("%.1f" % (p * d * at) for p, d, at in dealt(m, cur, fs))
        d1 = " ".join("%.1f" % (p * d * at) for p, d, at in dealt(m, new, fs))
        print("| %s | %s | %s | %d (%d) | %s | %s | %.2f | %s | %d | %s | %s | %.2f | %s |" % (
            n, cls(m), ", ".join(i["name"] for i in cur), ac_of(m, cur), m["sheet_ac"], s0, d0,
            value(m, cur, fs, n in front), ", ".join(i["name"] for i in new) if new != cur else "(the same)",
            ac_of(m, new), s1, d1, value(m, new, fs, n in front), bow_line(m, fs)))
    print()
    print("Moves (best first; the gain a round, the giver's change counted):")
    for n, it, gain, frm in moves:
        print("- %s readies %s (from %s): +%.2f" % (n, it["name"], frm, gain))
    if not moves:
        print("- none: every member uses the best item he can have")
    used = {id(i) for k in kits.values() for i in k}
    spares = [(holder[id(i)], i) for i in pool if id(i) not in used and not i.get("shop")]
    print()
    print("Spares (keep the best of each kind; sell the rest only after this review): " + "; ".join(
        "%s's %s%s" % (h, i["name"], " (unidentified)" if i["flags"] else "") for h, i in spares))
    cons = [(m["name"], i) for m in ms for i in m["items"] if any(w in i["name"].upper() for w in CONSUMABLE)]
    print()
    print("Consumables: " + "; ".join("%s: %s%s" % (h, i["name"], " (unidentified)" if i["flags"] else "")
                                      for h, i in cons))
    for kind_, line in flags(a[0], front, o.get("foes"), o.get("plan"), keep):
        print("%s %s" % (kind_, line))


if __name__ == "__main__":
    main()
