"""Player 85: the decision core, from docs/strategy/doctrine.md (layers 0-2; each order's `why` starts with the rule ids that chose it).

One function, `decide(snap, member, state)`, returns one member's order for his turn:
  {"do": "cast", "what": SPELL, "cells": [(x, y), ...], "why": "..."}   a spell from memory, aimed at the cells
  {"do": "hold", "cells": [...], "why": ...}     walk onto a fallen troll's square (or beside it while a cloud covers it)
  {"do": "move", "cells": [(x, y)], "why": ...}  walk there (a fighter's sweep cell, a step toward the fight)
  {"do": "attack", "cells": [(x, y)], "why": ...}  strike the figure on that cell (adjacent: one step into it)
  {"do": "guard", "why": ...}                    stay (nothing worth doing; casters out of reach)
  {"do": "weapons", "why": ...}                  strike what is in reach by the tool's AIM (a bow shoots)
`plan_round(snap, state)` gives every member's order (the field file's "doctrine says" section).

The snapshot is the key turn's (tactics._ask's JSON): figs (n, name, hp, max, status, x, y, fx, cl, mu, fi, fp, lv,
race, thac0, ac, att2, dice), party_n, walls, clouds, spells ({n: "Sleep x4 (range 27), ..."}). Pure: no memory reads,
so it runs on old field files (python3 doctrine.py <field dir or json>...). The numbers in the comments are the
doctrine's rules.
"""
import json, os, re, sys

HELPLESS = (0x33, 0x34, 0x35, 0x1F)
# Player 86: effect 95 (FIGHT_ON): a boar fighting on at 0 HP (revived at 6 - overkill HP for 1d4+1 rounds). When the
# timer runs out with it standing, the original frees the effect node twice: "Runtime error 204 at 00B0:013A"
# (original-bugs.md #23; README "Player 86"). A blow kills it safely, so it is the first target in reach (E5).
FIGHT_ON = 95
# Player 92: rule 15's bar between waves (a cure for a member below it); tactics' CONTINUE BATTLE reads it too
WAVEBAR = 0.75
REGEN = ("TROLL",)                       # fallen ones rise at full HP while the fight lasts (Pool notes)
# Player 97 (p97o1: FAELAR's round-1 Fireball scored 8 big on Dracandros' six efreeti and four drow): foes the fire
# doesn't hurt (AD&D: efreeti, salamanders, hell hounds, red dragons) don't count in a Fireball's score
FIRE_IMMUNE = ("EFREET", "SALAMANDER", "HELL HOUND", "RED DRAGON",
               "DRACANDROS")    # (his Minor Globe stops spells of level 3 and under: the Cluebook p.19)
# Player 97: the enemy casters an Ice Storm (MU4, 3d10, no save; passes a Minor Globe) goes for first (the Cluebook p.19:
# Ice Storm to hurt Dracandros through his globe)
CASTERS = ("DRACANDROS", "MAGE", "CLERIC", "PRIEST", "SHAMAN", "WIZARD")
# Player 97 (p97o2: four Magic Missiles into Dracandros' Minor Globe): foes behind a Minor Globe (spells of level 3
# and under stop at it: Magic Missile, Hold Person, Stinking Cloud, Fireball): no such spell is aimed at them
GLOBED = ("DRACANDROS",)
UNDEAD = ("SKELET", "ZOMBIE", "GHOUL", "GHAST", "WIGHT", "WRAITH", "SPECTRE", "MUMMY", "VAMPIRE", "SHADOW", "GHOST",
          "LICH", "UNDEAD")
DRAINERS = ("WIGHT", "WRAITH", "SPECTRE", "VAMPIRE")
MAGES = ("MAGE", "MAGIC", "SHAMAN", "CLERIC", "PRIEST", "ACOLYTE", "COMMANDANT", "AL-HYAM", "MACE", "ENVOY")
LARGE = ("ETTIN", "GIANT", "OGRE", "TROLL", "DRAGON", "BASILISK", "BULETTE", "OWLBEAR", "WYVERN", "TYRANTHRAXUS",
         "SCORPION", "SPIDER", "BEETLE", "WOLF", "WORG", "ELEMENTAL", "BEAR", "LIZARD", "RAT", "BAT", "BOAR")
FOOTPRINT = {1: ((0, 0),), 2: ((0, 0), (0, 1)), 3: ((0, 0), (1, 0)), 4: ((0, 0), (1, 0), (0, 1), (1, 1))}
STEPS = ((0, -1), (1, -1), (1, 0), (1, 1), (0, 1), (-1, 1), (-1, 0), (-1, -1))
FB_REACH = 10                            # a Fireball takes every cell with dx^2 + dy^2 <= 10 from its aim (playbook)


# -- reading the snapshot ------------------------------------------------------------------------------------------
def cells(f):
    return [(f["x"] + dx, f["y"] + dy) for dx, dy in FOOTPRINT.get(f.get("fp", 1), ((0, 0),))]


def dist(a, b):
    ca = cells(a) if isinstance(a, dict) else [a]
    cb = cells(b) if isinstance(b, dict) else [b]
    return min(max(abs(p[0] - q[0]), abs(p[1] - q[1])) for p in ca for q in cb)


def in_range(me, t, rng):
    """Player 86 (p86a2: a Stinking Cloud ordered at 25,11 from 28,14, range 3, got no TARGET; the tool's fallback then
    clouded TOMAS): the game's range measure (Pathing's line walk, read in Talonius' v1.3, read only): a straight step
    costs 2, a diagonal 3, within 2 x range + 1; to any cell of a figure."""
    ta = cells(t) if isinstance(t, dict) else (tuple(t),)
    m = (me["x"], me["y"])
    return any(2 * max(abs(c[0] - m[0]), abs(c[1] - m[1])) + min(abs(c[0] - m[0]), abs(c[1] - m[1])) <= 2 * rng + 1
               for c in ta)


def up(f):
    return f["hp"] > 0 and f["status"] == 0


def helpless(f):
    return up(f) and any(e in HELPLESS for e in f.get("fx", ()))


def named(f, words):
    u = f["name"].upper()
    return any(w in u for w in words)


def trash(f):
    """Rule 7: sweepable (under 1 HD: a fighter gets a blow a level): level 0 on the record, or 4 HP at most."""
    return (f.get("lv", 1) == 0 or f.get("max", f["hp"]) <= 4) and not named(f, MAGES)


def fighting_on(f):
    return up(f) and FIGHT_ON in f.get("fx", ())


# Player 93 (p93g1, Curse's sewers: seven Hold Persons thrown at otyughs, three members down): the beasts the
# Hold Person rule passes by (the book's spell takes humans, demihumans and humanoids), one square or not
BEASTS = ("OTYUGH", "CROCODILE", "DOG", "MONKEY")


def person(f):
    return f.get("fp", 1) == 1 and not named(f, LARGE) and not named(f, UNDEAD) and not named(f, BEASTS)


def danger(f):
    """How much a standing foe threatens us a round (rough): level x attacks; trash a little; helpless none."""
    if not up(f) or helpless(f):
        return 0.0
    if trash(f):
        return 0.3
    w = max(1, f.get("lv", 1)) * max(1, f.get("att2", 2)) / 2.0
    if named(f, MAGES) or named(f, DRAINERS):
        w *= 2
    return w


def spells_of(snap):
    """{member name: {SPELL: (count, range)}} from the snapshot's spell lines."""
    out = {}
    byn = {str(f["n"]): f["name"] for f in snap["figs"]}
    for n, line in snap.get("spells", {}).items():
        d = {}
        for m in re.finditer(r"([A-Za-z' ,]+?) x(\d+) \((touch|self|range (\d+))\)", line):
            nm = m.group(1).strip(" ,").upper()
            rng = 1 if m.group(3) == "touch" else (0 if m.group(3) == "self" else int(m.group(4)))
            d[nm] = (int(m.group(2)), rng)
        out[byn.get(str(n), n)] = d
    return out


class View:
    """The field as the doctrine reads it."""

    def __init__(self, snap, state=None):
        self.snap, self.state = snap, state or {}
        self.figs = snap["figs"]
        self.pn = snap["party_n"]
        self.party = [f for f in self.figs if f["n"] <= self.pn]
        self.us = [f for f in self.party if up(f)]
        allies = set(self.state.get("allies", ()))
        ally_n = set(self.state.get("ally_n", ()))      # Player 92: allies by figure number (tactics' refusals)
        self.foes = [f for f in self.figs if f["n"] > self.pn and up(f) and f["name"] not in allies
                     and f["n"] not in ally_n]
        self.fallen = [f for f in self.figs if f["n"] > self.pn and not up(f) and named(f, REGEN)]
        self.walls = {tuple(c) for c in snap.get("walls", ())}
        self.clouds = {tuple(c) for c in snap.get("clouds", ())}
        self.spells = spells_of(snap) if "spells_by_name" not in self.state else self.state["spells_by_name"]
        self.spare = set(self.state.get("spare", ()))
        self.awake = [f for f in self.foes if not helpless(f)]
        self.big = [f for f in self.awake if not trash(f)]

    def me(self, name):
        return next((f for f in self.party if f["name"] == name), None)

    def caster(self, f):
        return bool(f.get("cl") or f.get("mu"))

    def has(self, name, spell):
        c = self.spells.get(name, {}).get(spell)
        return c is not None and c[0] > 0 and spell not in self.spare

    def rng(self, name, spell):
        return self.spells.get(name, {}).get(spell, (0, 0))[1]

    def blocked(self, mover):
        """Cells a walk can't enter: walls, clouds, every other figure standing (and our fallen: ATTACK ALLY)."""
        b = set(self.walls) | set(self.clouds)
        for f in self.figs:
            if f is mover:
                continue
            if up(f) or f["n"] <= self.pn:
                b |= set(cells(f))
        return b

    def route(self, me, goals, through_enemy_reach=False):
        """The shortest 8-way walk to any goal cell (a goal may be a cloud cell only if `goals` says so); [] none.
        Not through cells beside an awake foe (a step away from one draws its free blow, rule 6) unless allowed."""
        start = (me["x"], me["y"])
        occupied = {c for f in self.figs if f is not me and (up(f) or f["n"] <= self.pn) for c in cells(f)}
        goals = set(goals) - occupied - set(self.state.get("taken", ()))
        block = (self.blocked(me) | set(self.state.get("taken", ()))) - goals
        reach = set()
        if not through_enemy_reach:
            for f in self.awake:
                for c in cells(f):
                    for dx, dy in STEPS:
                        reach.add((c[0] + dx, c[1] + dy))
        prev, q = {start: None}, [start]
        for c in q:
            if c in goals:
                path = []
                while c is not None:
                    path.append(c)
                    c = prev[c]
                return path[::-1]
            if c != start and c in reach:
                continue                   # may end next to a foe (the goal), not walk on past it
            for dx, dy in STEPS:
                n = (c[0] + dx, c[1] + dy)
                if 0 <= n[0] < 50 and 0 <= n[1] < 25 and n not in prev and n not in block:
                    prev[n] = c
                    q.append(n)
        return []


# -- the spells ----------------------------------------------------------------------------------------------------
def _fb_area(c):
    return {(c[0] + dx, c[1] + dy) for dx in range(-3, 4) for dy in range(-3, 4) if dx * dx + dy * dy <= FB_REACH}


def fireball_aim(v, me):
    """Rule 12: the foe cell where the blast does the most HP (trash counts a quarter, rule 7), no member of ours
    (nor the caster) inside. (score, cell, line) or None."""
    if not v.has(me["name"], "FIREBALL"):
        return None
    lvl = max(1, me.get("mu", 1))
    hit = lvl * 3.5 * 0.75                 # d6 a level, half on a save
    rng = v.rng(me["name"], "FIREBALL") or 16
    ours = {c for f in v.us for c in cells(f)}
    best = None
    for f in v.foes:
        for c in cells(f):
            if not in_range(me, c, rng):
                continue
            area = _fb_area(c)
            if area & ours:
                continue
            inside = [g for g in v.foes if area & set(cells(g)) and not named(g, FIRE_IMMUNE)]
            big = sum(min(g["hp"], hit) for g in inside if not trash(g))
            small = sum(min(g["hp"], hit) for g in inside if trash(g))
            nbig = sum(1 for g in inside if not trash(g) and not helpless(g))
            # Player 87 (E2's fire rule, *code* + *seen* p86a3 f01_r03): a troll the blast can drop stays down (no
            # return timer): worth its whole HP again (a holder saved), so it outweighs a caster's HP elsewhere
            # (p86a1 wave 3: the blast went to the envoys and missed the trolls)
            burn = [g for g in inside if named(g, REGEN) and g["hp"] <= hit]
            score = big + small / 4.0 + sum(g.get("max", g["hp"]) for g in burn)
            if (nbig >= 2 or big >= 25 or burn) and (best is None or score > best[0]):
                best = (score, c, "[M6 E5%s] Fireball on %d,%d: %d big (%d HP) and %d small%s" % (
                    " E2" if burn else "", c[0], c[1], nbig, big, len(inside) - nbig,
                    ", %d troll(s) finished by fire" % len(burn) if burn else ""))
    return best


def icestorm_aim(v, me):
    """Player 97: Ice Storm (MU4, 3d10 a foe, no save, through a Minor Globe), aimed as a Fireball (the same area kept
    clear of ours): the cell with the most HP, an enemy caster inside counting its whole HP twice. (score, cell, line,
    tier) or None; tier 5 with a caster inside or 4 big foes, else 2."""
    if not v.has(me["name"], "ICE STORM"):
        return None
    hit = 16.5
    rng = v.rng(me["name"], "ICE STORM") or 9
    ours = {c for f in v.us for c in cells(f)}
    best = None
    for f in v.foes:
        for c in cells(f):
            if not in_range(me, c, rng):
                continue
            area = _fb_area(c)
            if area & ours:
                continue
            inside = [g for g in v.foes if area & set(cells(g))]
            cast = [g for g in inside if named(g, CASTERS) and not helpless(g)]
            nbig = sum(1 for g in inside if not trash(g) and not helpless(g))
            score = sum(min(g["hp"], hit) for g in inside) + sum(2 * g["hp"] for g in cast)
            if (cast or nbig >= 2) and (best is None or score > best[0]):
                best = (score, c, "[E4 M6] Ice Storm on %d,%d: %d big%s" % (
                    c[0], c[1], nbig, ", the caster %s" % cast[0]["name"] if cast else ""),
                    5 if cast or nbig >= 4 else 2)
    return best


def cloud_aim(v, me):
    """Rule 9: Stinking Cloud (2x2 from the aim: right, below, below-right) on the most danger, none of ours inside,
    no cloud there; a big foe in it. (score, cell, line) or None."""
    if not v.has(me["name"], "STINKING CLOUD"):
        return None
    rng = v.rng(me["name"], "STINKING CLOUD") or 3
    ours = {c for f in v.us for c in cells(f)}
    # Player 87 (the Lead 07:01, rule 9 and the Pool troll note, Jeremy's: the clouds are for the trolls; Combat Chat
    # 87's arena: the throne room's wave-3 clouds went on boars and kobolds, both trolls left up): with a troll
    # standing, the cloud's cells must hold one; with trolls still to come (state "trolls_ahead": the throne room's
    # waves 1-2 before the envoys), no cloud on anything else
    trolls = [g for g in v.awake if named(g, REGEN)]
    if not trolls and v.state.get("trolls_ahead"):
        return None
    best = None
    for f in v.awake:
        for c in cells(f):
            if not in_range(me, c, rng):
                continue
            area = {(c[0] + dx, c[1] + dy) for dx in (0, 1) for dy in (0, 1)}
            if area & ours or area & v.clouds:
                continue
            inside = [g for g in v.awake if area & set(cells(g))]
            if not any(not trash(g) for g in inside):
                continue
            if trolls and not any(named(g, REGEN) for g in inside):
                continue
            score = sum(danger(g) for g in inside)
            if best is None or score > best[0]:
                best = (score, c, "[E2 P1] Stinking Cloud on %d,%d: %s" % (c[0], c[1], ", ".join(g["name"] for g in inside)))
    return best


def hold_aims(v, me):
    """Rule 10: Hold Person on the dangerous persons (not trash, not undead), those touching us first, then casters;
    up to three cells. (score, cells, line) or None."""
    if not v.has(me["name"], "HOLD PERSON"):
        return None
    rng = v.rng(me["name"], "HOLD PERSON") or 6
    tried = v.state.get("held_at", {})
    turn = v.state.get("mturns", 0)
    ok = [f for f in v.awake if person(f) and not trash(f) and in_range(me, f, rng) and not named(f, GLOBED)
          and turn - tried.get(f["n"], -99) >= 10]
    if not ok:
        return None
    ok.sort(key=lambda f: (min((dist(a, f) for a in v.us), default=99) > 1, not named(f, MAGES), -danger(f)))
    pick = ok[:3]
    return (sum(danger(f) for f in pick), [(f["x"], f["y"]) for f in pick],
            "[M8 E4] Hold Person on %s" % ", ".join(f["name"] for f in pick))


def _sleep_cost(f):
    lv = max(1, f.get("lv", 0))
    return {1: 1, 2: 2, 3: 4, 4: 6}.get(lv, 10 if lv == 5 and f.get("race", 0) == 0 else 99)


def sleep_aim(v, me):
    """Rule 11: Sleep on the 3x3 with the most hit dice it can take (big foes; trash counts only in a mass the
    fighters can't sweep), the aim two squares from the caster, none of ours in the 3x3."""
    if not v.has(me["name"], "SLEEP"):
        return None
    rng = min(v.rng(me["name"], "SLEEP") or 10, 10)
    ours = [f for f in v.us]
    sweep = sum(a.get("fi", 0) for a in v.us)          # kills a round the fighters' sweeps give
    mass = sum(1 for f in v.awake if trash(f)) > 3 * max(1, sweep)
    best = None
    for f in v.awake:
        if named(f, UNDEAD) or _sleep_cost(f) > 10 or not in_range(me, f, rng) or dist(me, (f["x"], f["y"])) < 2:
            continue
        c = (f["x"], f["y"])
        if any(dist(a, c) <= 1 for a in ours):
            continue
        group = [g for g in v.awake if dist(g, c) <= 1 and _sleep_cost(g) <= 10 and not named(g, UNDEAD)]
        hd_big = sum(max(1, g.get("lv", 1)) for g in group if not trash(g))
        n_small = sum(1 for g in group if trash(g))
        score = hd_big + (0.5 * n_small if mass else 0)
        if score >= 3 and (best is None or score > best[0]):
            best = (score, c, "[M6 E1] Sleep on %d,%d: %d big HD, %d small" % (c[0], c[1], hd_big, n_small))
    return best


def missile_aim(v, me):
    """Rule 13: Magic Missile on an enemy caster, a drainer, else the most dangerous big foe in range."""
    if not v.has(me["name"], "MAGIC MISSILE") or me.get("mu", 0) < 2:
        return None
    rng = v.rng(me["name"], "MAGIC MISSILE") or 12
    ok = [f for f in v.big if in_range(me, f, rng) and not named(f, GLOBED)]
    if not ok:
        return None
    f = max(ok, key=lambda f: (named(f, MAGES), named(f, DRAINERS), danger(f), -f["hp"]))
    return (danger(f), [(f["x"], f["y"])], "[P4 E4] Magic Missile on %s at %d,%d" % (f["name"], f["x"], f["y"]))


def patient(v, me, bar=0.5):
    """Rule 15: the most hurt member below `bar` of his HP within touch (the dying too), or None."""
    hurt = [a for a in v.party if (up(a) or (a["status"] == 4 and a["hp"] == 0)) and a.get("max")
            and a["hp"] < a["max"] * bar and dist(me, a) <= 1]
    return min(hurt, key=lambda a: a["hp"] / float(a["max"])) if hurt else None


# -- the hold-down (Pool notes: a caster on each fallen troll's square) -------------------------------------------
def holders(v):
    """{fallen figure n: the member standing on it}."""
    out = {}
    for t in v.fallen:
        tc = {(t["x"], t["y"])}
        for a in v.us:
            if (a["x"], a["y"]) in tc:
                out[t["n"]] = a["name"]
    return out


def hold_assign(v):
    """Each unheld fallen troll -> the nearest free caster that can walk there (fighters only when no caster can):
    {member: (troll, goal cells, beside)}; `beside` when a cloud covers it (stand next to it until the cloud lifts)."""
    held = holders(v)
    busy = set(held.values())
    out = {}
    for t in sorted(v.fallen, key=lambda t: t["n"]):
        if t["n"] in held:
            continue
        occ = {c for f in v.figs if up(f) for c in cells(f)}
        # the corner square only: a troll rises on its corner (x, y) even with its second cell held (p40t1)
        tc = [c for c in [(t["x"], t["y"])] if c not in v.walls and c not in occ]
        if not tc:
            continue                       # a standing figure on it (it can't rise there either)
        free = [c for c in tc if c not in v.clouds]
        beside = not free
        goals = free or [(c[0] + dx, c[1] + dy) for c in tc for dx, dy in STEPS
                         if (c[0] + dx, c[1] + dy) not in v.clouds and (c[0] + dx, c[1] + dy) not in v.walls]
        best = None
        for a in v.us:
            if a["name"] in busy or a["name"] in out:
                continue
            path = v.route(a, goals)
            if not path:
                continue
            k = (not v.caster(a), len(path))
            if k[1] - 1 <= 8 and (best is None or k < best[0]):
                best = (k, a, path[-1])
        if best:
            out[best[1]["name"]] = (t, [best[2]], beside)
            busy.add(best[1]["name"])
    return out


# -- a member's turn -----------------------------------------------------------------------------------------------
def decide(snap, member, state=None):
    v = View(snap, state)
    me = v.me(member)
    if me is None or not up(me):
        return {"do": "guard", "why": "not up"}
    cheap = (state or {}).get("cheap", False)
    holding = {nm for nm in holders(v).values()}
    assign = hold_assign(v)
    adj = [f for f in v.foes if dist(me, f) <= 1]
    adj_awake = [f for f in adj if not helpless(f)]

    if not v.foes:
        # CONTINUE rounds between waves (rule 15): cure a member below half; a holder stays
        # (p85e1: the envoys' wave began at 106 HP after CONTINUE rounds that cured only below half) before a known
        # next wave (X2) the bar is three quarters; the most hurt first
        bar = float(v.state.get("wavebar", WAVEBAR))
        if v.has(member, "CURE LIGHT WOUNDS"):
            pt = patient(v, me, bar)
            if pt is None:
                far = [a for a in v.party if up(a) and a.get("max") and a["hp"] < a["max"] * bar]
                if far and member not in holding:
                    a = min(far, key=lambda a: a["hp"] / float(a["max"]))
                    return {"do": "move", "cells": [(a["x"], a["y"])], "near": True,
                            "why": "[E9] to %s (%d/%d) with a cure" % (a["name"], a["hp"], a["max"])}
            else:
                return {"do": "cast", "what": "CURE LIGHT WOUNDS", "cells": [(pt["x"], pt["y"])],
                        "why": "[E9] cure between waves: %s %d/%d" % (pt["name"], pt["hp"], pt["max"])}
        if member in assign:
            t, goal, beside = assign[member]
            return {"do": "hold", "cells": goal, "why": "[E2] hold a fallen %s at %d,%d%s" % (
                t["name"], t["x"], t["y"], " (beside: a cloud on it)" if beside else "")}
        return {"do": "guard", "why": "[M12] no foe"}

    is_caster = v.caster(me)
    # 1. a member near death in touch: cure first (rule 15, before the disablers when at a third or less)
    if v.has(member, "CURE LIGHT WOUNDS"):
        pt = patient(v, me, 1 / 3.0)
        if pt is not None:
            return {"do": "cast", "what": "CURE LIGHT WOUNDS", "cells": [(pt["x"], pt["y"])],
                    "why": "[X2] cure: %s at %d/%d" % (pt["name"], pt["hp"], pt["max"])}
    # 1b. Player 86: a foe fighting on (effect 95, a boar at 1-6 HP) dies before its 1d4+1 rounds run out: when the
    #     timer ends with it standing the original crashes (original-bugs.md #23). Whoever touches it strikes it; a
    #     fighter with only weak or helpless foes beside him walks (4 steps at most) to strike it; a magic-user fires
    #     a Magic Missile (it never misses), cheap fight or not: a crash costs the whole try
    fo = [f for f in v.foes if fighting_on(f)]
    if fo:
        t = min(fo, key=lambda f: dist(me, f))
        if dist(me, t) <= 1:
            return {"do": "attack", "cells": [(t["x"], t["y"])], "why": "[E5] in reach: %s fighting on, %d HP "
                    "(kill before its timer: bug #23)" % (t["name"], t["hp"])}
        if v.has(member, "MAGIC MISSILE") and me.get("mu", 0) >= 2 and member not in assign and \
                in_range(me, t, v.rng(member, "MAGIC MISSILE") or 12):
            return {"do": "cast", "what": "MAGIC MISSILE", "cells": [(t["x"], t["y"])],
                    "why": "[E5] Magic Missile on %s fighting on at %d,%d (bug #23)" % (t["name"], t["x"], t["y"])}
        # Player 87 (p86a3 f03_r05: GARRET, sent to hold a fallen troll, was sent to the boar instead): only one free
        # fighter walks, the nearest one not holding nor sent to hold; the rest stay at their work
        walker = _fo_walker(v, t, holding, assign)
        if walker is not None and walker[0] == member:
            return {"do": "attack", "cells": [(t["x"], t["y"])], "why": "[E5] to %s fighting on at %d,%d, "
                    "%d steps (bug #23)" % (t["name"], t["x"], t["y"], len(walker[1]) - 1)}
    # 2. the spells, unless the fight is cheap (rule 7, the gate)
    if not cheap and is_caster:
        opts = []
        c = cloud_aim(v, me)
        if c:
            opts.append((3, c[0], "STINKING CLOUD", [c[1]], c[2]))
        h = hold_aims(v, me)
        if h:
            opts.append((3, h[0], "HOLD PERSON", h[1], h[2]))
        fb = fireball_aim(v, me)
        if fb:
            # Player 97 (the Lead 2026-12-03 05:22; p96b2 r1, p96c4: the elf barracks' 12 dark elf fighters, three
            # losses, no Fireball in round 1): a cloud on the one drow touching DURGIN (tier 3, +1 in contact) beat a
            # Fireball on 10 (236 HP) whatever the scores. A blast taking 4 or more big awake foes now ranks above
            # the disablers (tier 5); fewer stay tier 2
            area = _fb_area(fb[1])
            nbig = sum(1 for g in v.big if area & set(cells(g)))
            opts.append((5 if nbig >= 4 else 2, fb[0] / 5.0, "FIREBALL", [fb[1]], fb[2]))
        ic = icestorm_aim(v, me)
        if ic:
            opts.append((ic[3], ic[0] / 5.0 + 1, "ICE STORM", [ic[1]], ic[2]))
        s = sleep_aim(v, me)
        if s:
            opts.append((2, s[0], "SLEEP", [s[1]], s[2]))
        # Prayer once a fight before the save spells land (M5: the foes' saves -1; p85c1, p85d1 round 1), when big
        # foes stand and nobody of ours has it yet (effect 49)
        if v.has(member, "PRAYER") and v.big and not any(49 in a.get("fx", ()) for a in v.us) \
                and not v.state.get("prayed"):
            opts.append((2, 1, "PRAYER", [], "[M5 P1] Prayer: the foes' saves -1 before the clouds"))
        # rule 8: the disablers on the dangerous first: a big awake foe touching one of ours makes them rank first;
        # otherwise the area spells on the most danger
        contact_big = [f for f in v.big if any(dist(a, f) <= 1 for a in v.us)]
        if opts:
            def key(o):
                tier = o[0] + (1 if o[2] in ("STINKING CLOUD", "HOLD PERSON") and contact_big else 0)
                return (tier, o[1])
            o = max(opts, key=key)
            return {"do": "cast", "what": o[2], "cells": o[3], "why": o[4]}
    # 3. the fallen trolls held down (Pool notes) by the casters (fighters stay free to sweep)
    if member in assign:
        t, goal, beside = assign[member]
        return {"do": "hold", "cells": goal, "why": "[E2] hold a fallen %s at %d,%d%s" % (
            t["name"], t["x"], t["y"], " (beside it: a cloud on it)" if beside else "")}
    # 4. a cure below half (rule 15), once the dangerous are handled
    if v.has(member, "CURE LIGHT WOUNDS"):
        pt = patient(v, me, 0.5)
        if pt is not None and (cheap or not v.big):
            return {"do": "cast", "what": "CURE LIGHT WOUNDS", "cells": [(pt["x"], pt["y"])],
                    "why": "[X2] cure: %s at %d/%d" % (pt["name"], pt["hp"], pt["max"])}
    # 5. a missile rather than idle (rule 13)
    if not cheap and is_caster and not adj_awake:
        m = missile_aim(v, me)
        if m:
            return {"do": "cast", "what": "MAGIC MISSILE", "cells": m[1], "why": m[2]}
    # 6. blows: the helpless big ones first (rule 14), then what is in reach
    if adj:
        t = min(adj, key=lambda f: (not fighting_on(f), not (helpless(f) and not trash(f)), trash(f),
                                    not helpless(f), f["hp"]))
        if fighting_on(t):
            return {"do": "attack", "cells": [(t["x"], t["y"])], "why": "[E5] in reach: %s fighting on, %d HP "
                    "(kill before its timer: bug #23)" % (t["name"], t["hp"])}
        return {"do": "attack", "cells": [(t["x"], t["y"])], "why": "[P2 M7] in reach: %s %d HP%s" % (
            t["name"], t["hp"], " (helpless)" if helpless(t) else "")}
    if member in holding:
        return {"do": "guard", "why": "[E2] holding a fallen troll's square"}
    if is_caster and not me.get("fi"):
        return {"do": "weapons" if state and state.get("ranged", {}).get(member) else "guard",
                "why": "[P3 M1] a caster out of first reach"}
    # 7. fighters (and fighter-casters): the cell with the most sweep, or the helpless, within a short walk (rule 4)
    return fighter_move(v, me)


def _fo_walker(v, t, holding, assign):
    """The one free fighter who walks (4 steps at most) to a foe fighting on: not in reach of it already, not holding a
    fallen troll nor sent to hold one, only weak or helpless foes beside him; the nearest by path. (name, path) or None."""
    ring = [(c[0] + dx, c[1] + dy) for c in cells(t) for dx, dy in STEPS]
    best = None
    for a in v.us:
        if not a.get("fi") or a["name"] in holding or a["name"] in assign or dist(a, t) <= 1:
            continue
        if not all(trash(f) or helpless(f) for f in v.foes if dist(a, f) <= 1):
            continue
        path = v.route(a, ring)
        if path and len(path) - 1 <= 4 and (best is None or len(path) < len(best[1])):
            best = (a["name"], path)
    return best


def fighter_move(v, me):
    goals = {}
    lvl = max(1, me.get("fi", 1))
    casters = [a for a in v.us if v.caster(a) and not a.get("fi")]
    for f in v.foes:
        for c in cells(f):
            for dx, dy in STEPS:
                q = (c[0] + dx, c[1] + dy)
                if q in goals or q in v.walls or q in v.clouds:
                    continue
                around = [g for g in v.foes if dist(g, q) <= 1]
                hb = sum(1 for g in around if helpless(g) and not trash(g))
                sb = min(lvl, sum(1 for g in around if trash(g) and not helpless(g)))
                bb = sum(1 for g in around if not trash(g) and not helpless(g))
                fo = sum(1 for g in around if fighting_on(g))
                # the line: not far out from the casters it shields
                out = min((dist(a, q) for a in casters), default=0)
                goals[q] = 4 * hb + sb + 2 * bb + 8 * fo - (2 if out > 3 else 0)
    if not goals:
        return {"do": "guard", "why": "no cell beside a foe"}
    path_to = {}
    best = None
    # Player 97 (p97e1, p97g1: DURGIN walked out alone to a far wyvern and was stung dead twice): with the plan's
    # `advance` list set, a fighter not on it steps at most 2 squares and never walks out toward a far foe
    adv = [n.upper() for n in v.state.get("advance", ())]
    held = bool(adv) and me["name"].upper() not in adv
    for q, sc in sorted(goals.items(), key=lambda kv: -kv[1])[:30]:
        path = v.route(me, [q])
        if not path or len(path) - 1 > (2 if held else 6):
            continue
        k = (sc, -(len(path) - 1))
        if best is None or k > best[0]:
            best = (k, q, path)
    if best is None:
        near = min(v.foes, key=lambda f: dist(me, f))
        if dist(me, near) <= 2:
            return {"do": "guard", "why": "[M2] foes close: let them come"}
        if held:
            return {"do": "guard", "why": "[P3] held back (not on the advance list): let them come"}
        return {"do": "move", "cells": [(near["x"], near["y"])], "near": True,
                "why": "toward %s at %d,%d (no short walk)" % (near["name"], near["x"], near["y"])}
    q = best[1]
    return {"do": "move", "cells": [q], "why": "[M4] the sweep cell %d,%d (score %d, %d steps)" % (
        q[0], q[1], best[0][0], -best[0][1])}


def plan_round(snap, state=None):
    """Every member's order, in the party's order; each walk's end and each cloud claimed for the next member."""
    st = dict(state or {})
    st["taken"] = []
    snap = dict(snap, clouds=list(snap.get("clouds", ())))
    out = {}
    for a in View(snap, st).us:
        o = decide(snap, a["name"], st)
        out[a["name"]] = o
        if o["do"] in ("move", "hold") and o.get("cells"):
            st["taken"].append(tuple(o["cells"][-1]))
        if o["do"] == "cast" and o["what"] == "PRAYER":
            st["prayed"] = True
        if o["do"] == "cast" and o["what"] == "STINKING CLOUD":
            c = o["cells"][0]
            snap["clouds"] += [(c[0] + dx, c[1] + dy) for dx in (0, 1) for dy in (0, 1)]
    return out


def render(orders):
    out = ["doctrine says (docs/strategy/doctrine.md; `go` takes these, a line overrides one member):"]
    for m, o in orders.items():
        cs = " ".join("%d,%d" % tuple(c) for c in o.get("cells", ()))
        out.append("  %-16s %-6s %-18s %-12s %s" % (m, o["do"], o.get("what", ""), cs, o.get("why", "")))
    return "\n".join(out)


if __name__ == "__main__":
    for a in sys.argv[1:]:
        fs = sorted(os.path.join(a, x) for x in os.listdir(a) if x.endswith(".json")) if os.path.isdir(a) else [a]
        for fn in fs:
            snap = json.load(open(fn))
            print("==", fn, "|", snap["title"].splitlines()[0])
            print(render(plan_round(snap)))
