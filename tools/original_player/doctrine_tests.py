#!/usr/bin/env python3
"""Player 85 (the Lead 2026-12-01 20:47, (2)): the doctrine's tests: saved field snapshots (key turns in the original)
with the call a player should make. The core passes them before any try in the original:

  python3 doctrine_tests.py            (exit 1 on a failure)

The snapshots stay in the lab (`~/gbr/player_lab/logs/<run>.field/`, OP_LAB), not in the repo; a missing one is
skipped and said so.
"""
import glob, json, os, sys

import doctrine as D

LAB = os.environ.get("OP_LAB", "/home/aaron/gbr/player_lab")


def snap(run, name):
    p = os.path.join(LAB, "logs", "%s.field" % run, name + ".json")
    return json.load(open(p)) if os.path.exists(p) else None


def check(label, ok, got):
    print("%s %s%s" % ("ok  " if ok else "FAIL", label, "" if ok else "  (got: %s)" % (got,)))
    return ok


def main():
    fails, skipped = 0, 0
    # 1. p84r1 f01_r01: the horde's round 1: both magic-users cloud a troll touching us (E2), nobody hits a troll alone
    s = snap("p84r1", "f01_r01")
    if s:
        o = D.plan_round(s)
        for m in ("NESSA", "FAELAR"):
            ok = o[m]["do"] == "cast" and o[m]["what"] == "STINKING CLOUD" and "TROLL" in o[m]["why"]
            fails += not check("p84r1 r1: %s clouds a troll" % m, ok, o[m])
    else:
        skipped += 1
    # 2. never Hold Person on a kobold (M8, E1: p84t1's TOMAS), in any saved round of Player 84's and 85's runs
    bad = []
    for fn in sorted(glob.glob(os.path.join(LAB, "logs", "p8[45]*.field", "*.json"))):
        s = json.load(open(fn))
        for m, o in D.plan_round(s).items():
            if o["do"] == "cast" and o["what"] in ("HOLD PERSON", "SLEEP") and "KOBOLD" in o["why"] \
                    and "big HD" not in o["why"]:
                bad.append("%s %s %s" % (os.path.basename(os.path.dirname(fn)), os.path.basename(fn), m))
    fails += not check("no Hold Person or Sleep on kobolds alone (%d rounds)" % len(glob.glob(
        os.path.join(LAB, "logs", "p8[45]*.field", "*.json"))), not bad, bad[:5])
    # 3. p84m1 f02_r04: a fallen troll's corner gets a caster (E2)
    s = snap("p84m1", "f02_r04")
    if s:
        o = D.plan_round(s)
        holders = [m for m, x in o.items() if x["do"] == "hold"]
        casters = [m for m in holders if m in ("ALWYN", "TOMAS", "NESSA", "FAELAR")]
        fails += not check("p84m1 f02 r4: a caster holds a fallen troll", bool(casters), holders)
    else:
        skipped += 1
    # 4. p85d1 f02_r07: the ballista wave after the volley: NESSA's cloud on the boars in contact, FAELAR's Fireball
    #    clear of us, a cure on the member under a third
    s = snap("p85d1", "f02_r07")
    if s:
        o = D.plan_round(s)
        fails += not check("p85d1 f2 r7: NESSA clouds the boars", o["NESSA"].get("what") == "STINKING CLOUD"
                           and "BOAR" in o["NESSA"]["why"], o["NESSA"])
        fails += not check("p85d1 f2 r7: FAELAR's Fireball", o["FAELAR"].get("what") == "FIREBALL", o["FAELAR"])
        fails += not check("p85d1 f2 r7: ALWYN cures", o["ALWYN"].get("what") == "CURE LIGHT WOUNDS", o["ALWYN"])
    else:
        skipped += 1
    # 5. Player 86: a boar fighting on (effect 95) is killed before its timer runs out (original-bugs.md #23: the
    #    original crashed in the next foes' turns both times): someone attacks it this round
    for run, name, cell in (("p85c1", "f02_r08", (25, 12)), ("p85d1", "f02_r09", (29, 12))):
        s = snap(run, name)
        if s:
            o = D.plan_round(s)
            def at(x):
                c = x.get("cells") or [()]
                return tuple(c[0]) == cell or (x.get("do") == "move" and tuple(c[-1]) and
                                               max(abs(c[-1][0] - cell[0]), abs(c[-1][1] - cell[1])) <= 1)
            boar = [f for f in s["figs"] if (f["x"], f["y"]) == cell][0]
            near = [f["name"] for f in s["figs"] if f["name"] in o and D.up(f) and D.dist(f, boar) <= 1
                    and o[f["name"]].get("what") != "CURE LIGHT WOUNDS"]   # a cure near death comes first
            hit = [m for m, x in o.items() if x.get("do") in ("attack", "cast", "move") and at(x)]
            fails += not check("%s %s: the boar fighting on at %d,%d: all in reach on it, two at least (%s)" % (
                run, name, cell[0], cell[1], ",".join(hit)), set(near) <= set(hit) and len(hit) >= 2,
                {m: (x.get("do"), x.get("cells"), x.get("why")) for m, x in o.items()})
        else:
            skipped += 1
    # 6. Player 86 (p86a2 f01_r01: FAELAR's cloud ordered at 25,11 from 28,14 got no TARGET: the game's range counts a
    #    diagonal 1.5): every area spell's cell is in the game's range and has none of ours inside
    s = snap("p86a2", "f01_r01")
    if s:
        o = D.plan_round(s)
        ours = [(f["x"], f["y"]) for f in s["figs"][:s.get("party_n", 7)]]
        bad = []
        for m, x in o.items():
            if x.get("what") == "STINKING CLOUD":
                me = [f for f in s["figs"] if f["name"] == m][0]
                c = tuple(x["cells"][0])
                if not D.in_range(me, c, 3) or any(0 <= q[0] - c[0] <= 1 and 0 <= q[1] - c[1] <= 1 for q in ours):
                    bad.append((m, c))
        fails += not check("p86a2 f1 r1: the clouds in the game's range, none of ours inside", not bad, bad)
    else:
        skipped += 1
    # 7. Player 87 (p86a3 f03_r05): the boar fighting on doesn't pull GARRET off the fallen troll he is sent to hold
    #    (25,12); those in reach strike it and one free fighter at most walks to it
    s = snap("p86a3", "f03_r05")
    if s:
        o = D.plan_round(s)
        fails += not check("p86a3 f3 r5: GARRET holds the fallen troll", o["GARRET"]["do"] == "hold"
                           and tuple(o["GARRET"]["cells"][0]) == (25, 12), o["GARRET"])
        walk = [m for m, x in o.items() if "steps (bug #23)" in x.get("why", "")]
        fails += not check("p86a3 f3 r5: one walker at most to the boar (%s)" % ",".join(walk), len(walk) <= 1, walk)
    else:
        skipped += 1
    # 8. Player 87 (E2's fire rule; p86a1 wave 3 missed the trolls): with two trolls a blast can drop standing apart
    #    from the envoys, the Fireball takes the trolls (p86a1 f03_r01 with the trolls moved to 33,8 / 34,8 at 14 HP)
    s = snap("p86a1", "f03_r01")
    if s:
        for f in s["figs"]:
            if f["n"] in (8, 9):
                f["x"], f["y"], f["hp"] = (33 if f["n"] == 8 else 35), 8, 14
        v = D.View(s)
        fb = D.fireball_aim(v, v.me("NESSA"))
        area = D._fb_area(fb[1]) if fb else set()
        ok = fb is not None and all(set(D.cells(f)) & area for f in s["figs"] if f["n"] in (8, 9))
        fails += not check("p86a1 f3 r1 (trolls moved, 14 HP): NESSA's Fireball takes both trolls", ok, fb)
    else:
        skipped += 1
    # 9. Player 87 (the Lead 07:01, rule 9; Combat Chat 87: wave 3's clouds on boars and kobolds): in every saved round
    #    of Player 84-87's runs with an awake troll standing, every Stinking Cloud ordered covers a troll; with
    #    `trolls_ahead` and no troll up, no cloud at all
    bad, n, bad2 = [], 0, []
    for fn in sorted(glob.glob(os.path.join(LAB, "logs", "p8[4-7]*.field", "*.json"))):
        s = json.load(open(fn))
        v = D.View(s)
        up_trolls = [f for f in v.awake if D.named(f, D.REGEN)]
        tcells = {c for f in up_trolls for c in D.cells(f)}
        for m, o in D.plan_round(s).items():
            if o.get("what") != "STINKING CLOUD":
                continue
            n += 1
            c = tuple(o["cells"][0])
            area = {(c[0] + dx, c[1] + dy) for dx in (0, 1) for dy in (0, 1)}
            if up_trolls and not area & tcells:
                bad.append("%s %s %s" % (os.path.basename(os.path.dirname(fn)), os.path.basename(fn), m))
        if not up_trolls:
            for m, o in D.plan_round(s, {"trolls_ahead": True}).items():
                if o.get("what") == "STINKING CLOUD":
                    bad2.append("%s %s %s" % (os.path.basename(os.path.dirname(fn)), os.path.basename(fn), m))
    fails += not check("with a troll up, every cloud on a troll (%d clouds)" % n, not bad, bad[:5])
    fails += not check("trolls ahead and none up: no cloud", not bad2, bad2[:5])
    # 10. Player 97 (the Lead 05:22): the elf barracks' round 1 (p96b2 f01_r01, rebuilt from the TURNSTATE and
    #     p96b1's records): a Fireball on 10 drow outranks a cloud on the one touching DURGIN
    s = snap("p96b2", "f01_r01")
    if s:
        o = D.decide(s, "NESSA", {})
        fails += not check("p96b2 r1: NESSA's Fireball on the drow", o.get("what") == "FIREBALL", o)
    else:
        skipped += 1
    print("%d failed, %d skipped (snapshot missing)" % (fails, skipped))
    return 1 if fails else 0


if __name__ == "__main__":
    sys.exit(main())
