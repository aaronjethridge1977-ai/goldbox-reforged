#!/usr/bin/env python3
"""Player 64: the party grade (Jeremy's ask 2026-11-28 19:48, "can the Player tell a good party?"; the Lead's spec
2026-11-28 20:00, with Jeremy's 19:58-20:00 spell rules). Each line ok or FLAG; a FLAG holds the stretch until it is
fixed or written off (one line in the run's log: why).

  grade.py <save dir> [--front=A,B] [--room="troll ogre"] [--door] [--plan=<plan file>] [--log=<file>] [--what=<text>]

<save dir>: a checkpoint or p2start save (SAVGAM?.DAT, CHRDAT?n.SAV / .ITM). --front: the members who hold the front
(default: the two best ACs among the fighters and clerics, a fighter first on a tie). --room: the foes' kinds (Hold Person's target test, the
fight's needs). --door: the grade at a hard fight's door (movement 9+, the consumables' plan lines, under-10-HP members
out of reach). --plan: the fight's plan file (its `uses` lines count as the consumables' plan lines). --log appends the
grade to a file (the run's log); --what names the moment (creation, training 2, the trolls' door ...).

The lines (the Lead's spec):
- HP: each member at or above the average for class, level and CON (the 1e dice d10 / d8 / d6 / d4 a level, the CON
  bonus a level: 15 +1, 16 +2, 17 +2 (fighters +3), 18 +2 (fighters +4); a multi-class the mean of its classes); at a
  door no front holder under 10 HP (a note elsewhere), and no member under 10 HP unless out of reach (not in --front).
- AC and THAC0: the front holders at the party's best ACs; each member's base THAC0 (record 0x2D) the level's
  (the game's own table from START.EXE, Player 82; without the game: fighters 21 - level; clerics 20 - 2 every 3
  levels; thieves 20 - 2 every 4; magic-users 20 - 2 every 5; the best).
- Movement: the fight's (ledger.fight_movement: the load word against the allowance, as the original works it out at
  every fight's start; the record's 0x11C is stale after a money move: Player 88); at a door 9+ for every member.
- Gear: no unreadied body armour (a spare: leave it in town); no weapon with a better plus left unreadied; a bow and
  arrows with each fighter-class member who fights from the back; no arrows with a member who can't shoot them (no
  fighter class, or no bow); a missile (darts) with each pure magic-user.
- Spells: a magic-user with level-2 slots knows Stinking Cloud (Jeremy 19:58: the first level-2 spell), unless a scroll
  of it is at hand to SCRIBE (then Knock or another may come first: the Lead's 19:59 correction); Knock not before it;
  Sleep memorized until Stinking Cloud's slots take over; a cleric's Hold Person only where the room has persons
  (the original's test: not undead, a one-square figure of a player race or a person kind; trolls, ogres, giants,
  undead and beasts are not); every slot memorized; magic-user scrolls listed (READ MAGIC and SCRIBE them).
- Consumables: each potion, scroll and wand listed with its carrier and whether readied; at a door, each one wants a
  plan line (`uses <carrier> ...`) or a written-off line.
The Manual of Bodily Health is listed, never flagged (Jeremy 19:45: it stays unread).
"""
import glob
import os
import struct
import sys

import ledger

CLASSES = ["CLERIC", "DRUID", "FIGHTER", "PALADIN", "RANGER", "MAGIC-USER", "THIEF", "MONK"]
DIE = {"CLERIC": 4.5, "DRUID": 4.5, "FIGHTER": 5.5, "PALADIN": 5.5, "RANGER": 4.5, "MAGIC-USER": 2.5, "THIEF": 3.5,
       "MONK": 2.5}
FIGHTERS = ("FIGHTER", "PALADIN", "RANGER")
SC, KNOCK, SLEEP, HOLD, READ = 34, 31, 21, 23, 18
# the 1st-edition persons (Hold Person's list) among Pool's foes; anything else named in --room counts as not a person
PERSONS = ("HUMAN", "DWARF", "ELF", "GNOME", "HALFLING", "HALF-ELF", "HALF-ORC", "ORC", "HOBGOBLIN", "GOBLIN",
           "KOBOLD", "BUGBEAR", "LIZARD", "SAHUAGIN", "BANDIT", "THIEF", "FIGHTER", "CLERIC", "MAGE", "MAGIC-USER",
           "GUARD", "PIRATE", "NOMAD", "BRIGAND", "BUCCANEER", "SOLDIER", "KNIGHT", "HUMANOID", "GNOLL")


def con_bonus(con, fighter):
    if con <= 14:
        return 0
    if con == 15:
        return 1
    if con in (16, 17) and not fighter:
        return 2
    if con == 16:
        return 2
    if con == 17:
        return 3
    return 4 if fighter else 2


_TABLE = []


def _game_table():
    """Player 82: the game's own base-THAC0 table (START.EXE; found as scripts/formats/class_tables.gd finds it, by the
    fighter-class row's 60-based run), read at run time, never copied here. MU6 is 19 there (NESSA's record), not the
    formula's 18; thieves 5-8 are 19, not 18. None when the game isn't at hand (the formula below then)."""
    if not _TABLE:
        f = os.environ.get("OP_START_EXE", os.path.expanduser("~/gbr/player_lab/game/START.EXE"))
        try:
            b = open(f, "rb").read()
        except OSError:
            _TABLE.append(None)
            return None
        i = b.find(bytes([40, 40, 40, 40, 42, 42, 42, 44, 44, 44, 46, 40]))
        _TABLE.append(None if i < 0 else [[60 - x for x in b[i + c * 11:i + c * 11 + 11]] for c in range(8)])
    return _TABLE[0]


def thac0_for(cls, lv):
    t = _game_table()
    if t:
        return t[CLASSES.index(cls)][min(max(lv, 0), 10)]
    if cls in FIGHTERS:
        return 21 - lv
    step = {"CLERIC": 3, "DRUID": 3, "MONK": 3, "THIEF": 4, "MAGIC-USER": 5}[cls]
    return 20 - 2 * ((lv - 1) // step)


def read(save_dir):
    out = []
    for m, f in zip(ledger.members(save_dir), sorted(glob.glob(os.path.join(save_dir, "CHRDAT*.SAV")))):
        r = open(f, "rb").read()
        lv = {CLASSES[i]: r[0x96 + i] for i in range(8) if r[0x96 + i]}
        m.update({"levels": lv, "con": r[0x14], "hpmax": r[0x32], "ac": 60 - r[0x111],
                  "thac0_base": 60 - r[0x2D], "move": r[0x11C], "known": {i + 1 for i in range(56) if r[0x33 + i]},
                  "memory": [x for x in r[0x17:0x2C] if x], "mu_slots": list(r[0xB5:0xB8]),
                  "cl_slots": list(r[0xB2:0xB5])})
        # Player 88: the fight's movement (ledger.fight_movement), not 0x11C (stale after a money move); the byte kept
        m["move_byte"], m["move"] = m["move"], ledger.fight_movement(m)
        out.append(m)
    return out


def is_ammo(n):
    return "ARROW" in n.upper()


def is_bow(n):
    return "BOW" in n.upper() and "ARROW" not in n.upper()


def grade(save_dir, front=None, room=(), door=False, plan=None):
    ms = read(save_dir)
    lines = []

    def put(ok, what):
        lines.append(("ok   " if ok else "FLAG ") + what)

    fighters_or_clerics = [m for m in ms if any(c in m["levels"] for c in FIGHTERS + ("CLERIC",))]
    if not front:
        front = [m["name"] for m in sorted(fighters_or_clerics, key=lambda m: (
            m["ac"], not any(c in m["levels"] for c in FIGHTERS), -m["hpmax"]))[:2]]
    front = [f.upper() for f in front]
    room = [x.upper() for x in room]
    plan_text = open(plan).read().upper() if plan and os.path.exists(plan) else ""
    mu_scrolls = []
    for m in ms:
        for it in m["items"]:
            if "SCROLL" in it["name"].upper() and "CLERICAL" not in it["name"].upper():
                ids = [it["charges"]] + list(bytes.fromhex(it["effect"]))
                mu_scrolls.append((m["name"], it, [i for i in ids if i]))
    sc_scroll = any(SC in ids for _, _, ids in mu_scrolls)

    # HP
    for m in ms:
        lv = m["levels"]
        avg = sum(n * (DIE[c] + con_bonus(m["con"], c in FIGHTERS)) for c, n in lv.items()) / max(1, len(lv))
        cls = "/".join("%s %d" % (c[0] if c != "MAGIC-USER" else "MU", n) for c, n in lv.items())
        put(m["hpmax"] >= avg, "HP %s %s CON %d: %d max (now %s) against the average %.1f" % (
            m["name"], cls, m["con"], m["hpmax"], m["hp"], avg))
        if m["name"] in front and m["hpmax"] < 10 and not door:
            lines.append("note HP %s holds the front with %d max HP (under 10)" % (m["name"], m["hpmax"]))
        elif m["name"] in front and m["hpmax"] < 10:
            put(False, "HP %s holds the front with %d max HP (under 10: one big blow drops him)" % (m["name"], m["hpmax"]))
        elif door and m["hpmax"] < 10:
            lines.append("note HP %s under 10 (%d): keep out of reach (not a front holder here)" % (m["name"], m["hpmax"]))
    # AC and THAC0
    acs = sorted(m["ac"] for m in ms)
    for f in front:
        m = next((x for x in ms if x["name"] == f), None)
        if m is None:
            put(False, "AC front holder %s not in the party" % f)
            continue
        put(m["ac"] <= acs[len(front) - 1], "AC front %s AC %d (the party's best %s)" % (f, m["ac"], acs[:len(front)]))
    for m in ms:
        want = min(thac0_for(c, n) for c, n in m["levels"].items())
        put(m["thac0_base"] <= want, "THAC0 %s base %d against the level's %d" % (m["name"], m["thac0_base"], want))
    # movement
    for m in ms:
        over = m["load"] - m["allow"]
        why = "load %d, allowance %d" % (m["load"], m["allow"])
        coins = sum(m["coins"][:5])
        if coins >= 100:
            why += ", %d coins" % coins
        if door:
            put(m["move"] >= 9, "MOVE %s %d (%s)%s" % (m["name"], m["move"], why, "" if m["move"] >= 9 else
                                                        ": pool the coins, leave spares in town"))
        else:
            # Player 74 (the Lead 2026-11-29 21:39, Jeremy 21:14): a movement flag that comes from readied body armour
            # is waived (low AC first); junk weight still flags
            # (p74b1: TOMAS, STR 15, allowance 200: his shield and flail alone pass it, so the readied gear counts)
            armour = sum(it["weight"] for it in m["items"] if it["ready"] and ledger._slot(it["type"]) == 2)
            gear = sum(it["weight"] for it in m["items"] if it["ready"])
            # Player 76 (the Lead 2026-11-30 10:03, (a)): coins that leave the member's real movement as it is without
            # them pass (ledger.movement with and without the coins' weight, one a coin); junk weight still flags
            # (p75h2_m8final: ALWYN, plate, 381 pp: movement 6 either way)
            coin_w = sum(m["coins"][:5])
            same = ledger.movement(m["base"], m["items"], over) == ledger.movement(m["base"], m["items"], over - coin_w)
            if m["move"] < 9 and over > 0 and armour and over - gear <= 0:
                lines.append("note MOVE %s %d (%s): from body armour and readied gear (%d), waived" % (
                    m["name"], m["move"], why, gear))
            elif m["move"] < 9 and over > 0 and armour and over - gear - coin_w <= 0 and same:
                lines.append("note MOVE %s %d (%s): the coins leave movement unchanged (%d without them), waived" % (
                    m["name"], m["move"], why, ledger.movement(m["base"], m["items"], over - coin_w)))
            else:
                put(m["move"] >= 9 or over <= 0, "MOVE %s %d (%s)" % (m["name"], m["move"], why))
    # gear
    for m in ms:
        fighter = any(c in m["levels"] for c in FIGHTERS)
        its = m["items"]
        for it in its:
            if not it["ready"] and ledger._slot(it["type"]) == 2:
                put(False, "GEAR %s carries a spare %s (%d): leave it in town" % (m["name"], it["name"], it["weight"]))
        rw = [it for it in its if it["ready"] and ledger._slot(it["type"]) == 0 and not is_bow(it["name"])]
        best = max((it["plus"] for it in rw), default=0)
        for it in its:
            if (not it["ready"] and ledger._slot(it["type"]) == 0 and not is_bow(it["name"]) and it["plus"] > best
                    and not is_ammo(it["name"])):
                put(False, "GEAR %s's %s +%d unreadied (readied +%d)" % (m["name"], it["name"], it["plus"], best))
        bows = [it for it in its if is_bow(it["name"])]
        ammo = sum(it["count"] or 1 for it in its if is_ammo(it["name"]))
        back = m["name"] not in front
        if ammo and (not fighter or not bows):
            put(False, "GEAR %s carries %d arrows and %s" % (m["name"], ammo, "can't shoot (no fighter class)"
                                                               if not fighter else "no bow"))
        if fighter and back:
            if not bows or not ammo:
                put(False, "GEAR %s fights from the back without %s" % (m["name"], "a bow" if not bows else "arrows"))
            elif door and not any(b["ready"] for b in bows):
                put(False, "GEAR %s fights from the back with the bow unreadied" % m["name"])
            else:
                put(True, "GEAR %s bow and %d arrows%s" % (m["name"], ammo, ", readied" if any(b["ready"] for b in bows)
                                                           else ""))
        if list(m["levels"]) == ["MAGIC-USER"] and not any("DART" in it["name"].upper() for it in its):
            put(False, "GEAR %s (magic-user) has no darts" % m["name"])
    # spells
    persons = [k for k in room if any(p in k for p in PERSONS)]
    for m in ms:
        names = [ledger.spell_name(i) for i in m["memory"]]
        if m["mu_slots"][0]:
            if m["mu_slots"][1]:
                if SC not in m["known"] and not sc_scroll:
                    put(False, "SPELLS %s has level-2 slots and no Stinking Cloud (the first level-2 spell; no scroll "
                               "of it to SCRIBE)" % m["name"])
                if KNOCK in m["known"] and SC not in m["known"] and not sc_scroll:
                    put(False, "SPELLS %s knows Knock before Stinking Cloud" % m["name"])
            if SLEEP not in m["memory"] and SC not in m["memory"]:
                put(False, "SPELLS %s memorizes neither Sleep nor Stinking Cloud" % m["name"])
            free = sum(m["mu_slots"]) - sum(1 for i in m["memory"] if 9 <= i <= 22 or 29 <= i <= 35 or 45 <= i <= 55)
            if free > 0:
                put(False, "SPELLS %s has %d magic-user slots unmemorized" % (m["name"], free))
        if m["cl_slots"][0]:
            if room and HOLD in m["memory"] and not persons:
                put(False, "SPELLS %s memorizes Hold Person x%d; the room (%s) has no persons: Spiritual Hammer or "
                           "Cure" % (m["name"], m["memory"].count(HOLD), " ".join(room)))
            used = sum(1 for i in m["memory"] if i <= 8 or 23 <= i <= 28 or 36 <= i <= 44 or i == 56)
            if sum(m["cl_slots"]) > used:
                put(False, "SPELLS %s has %d cleric slots unmemorized" % (m["name"], sum(m["cl_slots"]) - used))
        if names:
            lines.append("note SPELLS %s memorized: %s" % (m["name"], ", ".join(names)))
    l2_caster = any(m["mu_slots"][0] and m["mu_slots"][1] for m in ms)
    for who, it, ids in mu_scrolls:
        if SC in ids and not l2_caster:
            # Player 71 (the Lead, 2026-11-29 13:22): the Stinking Cloud scroll is kept for the first magic-user with
            # a level-2 slot (NESSA at MU3) and SCRIBEd then; until one has, it isn't a flag
            lines.append("note SPELLS magic-user scroll with %s (%s): kept for SCRIBE at the first level-2 slot" % (
                who, ", ".join(ledger.spell_name(i) for i in ids)))
            continue
        if not any(READ in m["known"] for m in ms if m["mu_slots"][0]):
            # Player 74 (the Lead 2026-11-29 21:39): with no magic-user knowing READ MAGIC the scrolls are written off
            # until one learns it at the next magic-user training
            lines.append("note SPELLS magic-user scroll with %s (%s): waits for READ MAGIC (next magic-user training)"
                         % (who, ", ".join(ledger.spell_name(i) for i in ids)))
            continue
        # Player 74 (p74b1): only a spell some magic-user can SCRIBE now flags: unknown to him and of a level he has
        # slots for (Fireball and Blink wait for MU5; a known Mirror Image stays on the scroll)
        lvl = lambda i: 1 if 9 <= i <= 22 else 2 if 29 <= i <= 35 else 3 if 45 <= i <= 55 else 0
        if not any(lvl(i) and m["mu_slots"][lvl(i) - 1] and i not in m["known"] for i in ids for m in ms):
            lines.append("note SPELLS magic-user scroll with %s (%s): nothing to SCRIBE yet (known, or above every "
                         "magic-user's levels)" % (who, ", ".join(ledger.spell_name(i) for i in ids)))
            continue
        put(False,"SPELLS magic-user scroll with %s (%s): READ MAGIC and SCRIBE it" % (
            who, ", ".join(ledger.spell_name(i) for i in ids)))
    # consumables
    for m in ms:
        for it in m["items"]:
            n = it["name"].upper()
            if n.startswith("MANUAL"):
                lines.append("note CONSUMABLE %s carries the Manual (unread: Jeremy 19:45)" % m["name"])
                continue
            if not any(w in n for w in ("POTION", "SCROLL", "WAND", "DUST", "OIL", "ELIXIR", "PHILTER")):
                continue
            kind = next(w for w in ("POTION", "SCROLL", "WAND", "DUST", "OIL", "ELIXIR", "PHILTER") if w in n)
            tag = "%s (effect %s)" % (it["name"], it["effect"])
            if door:
                pl = [ln.strip() for ln in plan_text.splitlines()]
                users = {m["name"]} | {ln.split("|", 1)[1].split()[0] for ln in pl
                                       if ln.startswith("TRADE %s " % m["name"]) and kind in ln and "|" in ln}
                planned = any(ln.startswith("USES %s " % u) and kind in ln for ln in pl for u in users)
                put(planned, "CONSUMABLE %s's %s%s: %s" % (m["name"], tag, ", readied" if it["ready"] else "",
                                                          "a plan line" if planned else "no plan line"))
            else:
                lines.append("note CONSUMABLE %s's %s%s" % (m["name"], tag, ", readied" if it["ready"] else ""))
    # Player 77: the gear review's flags (Jeremy 11:59): a member using a worse item than an unused one he holds; a
    # plan's sale of an item someone would ready or of the best spare of its kind; a readied unidentified item (a note)
    try:
        import gear
        for k, ln in gear.flags(save_dir, front, None, plan, gear.parse_keep("DURGIN:PLATE,DURGIN:SHIELD")):
            lines.append(("FLAG " if k == "FLAG" else "note ") + ln)
    except Exception as e:      # the review must never stop the grade
        lines.append("note GEAR review failed: %s" % e)
    flags = sum(1 for ln in lines if ln.startswith("FLAG"))
    head = "GRADE %s: %d flags; front %s; room %s%s" % (os.path.basename(os.path.normpath(save_dir)), flags,
                                                       ",".join(front), " ".join(room) or "-", "; at the door" if door else "")
    return head, lines, flags


def main():
    a = [x for x in sys.argv[1:] if not x.startswith("--")]
    o = dict(x[2:].split("=", 1) if "=" in x else (x[2:], "1") for x in sys.argv[1:] if x.startswith("--"))
    head, lines, flags = grade(a[0], o["front"].split(",") if o.get("front") else None, o.get("room", "").split(),
                               "door" in o, o.get("plan"))
    if o.get("what"):
        head += " (%s)" % o["what"]
    text = head + "\n" + "\n".join("  " + ln for ln in lines) + "\n"
    sys.stdout.write(text)
    if o.get("log"):
        with open(o["log"], "a") as f:
            f.write(text)
    sys.exit(1 if flags else 0)


if __name__ == "__main__":
    main()
