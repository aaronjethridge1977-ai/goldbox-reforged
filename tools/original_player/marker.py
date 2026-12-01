#!/usr/bin/env python3
"""Player 70: the route's markers (Gold Box Guide 15's docs/strategy/poolrad-markers.md; Jeremy 2026-11-29 09:52,
09:59). Reads a save (the CHRDAT records, the script flags) and the logs of the runs that led to it, and prints PASS /
FAIL for each line of a named marker, then the party summary table (markers rule 3; Jeremy 09:55).

  marker.py <marker: M0..M10> <save dir> [--front=A,B] [--quiet] [--record]
  --record: append the verdict to the lab's markers.txt (the gate reads the PASS lines: player.py, `marker M<n>`)
  marker.py search-areas            the areas the treasure chart marks SEARCH on (one "a:b" a line)

The markers are read from docs/strategy/poolrad-markers.md (the guide's; this tool only parses it): each marker's
table rows (a pile or fight and its proof) and its floor. Proofs:
  flag 0xNNNN = v / >= v / bit b set     the script flag in the save's SAVGAM (ECL cells 0x4900-0x4CFF, a word a
                                          cell, the low byte the value: the same reading as the checkpoints' index)
  flags 0xA = v, 0xB = w / 0xA, 0xB = v   each one
  text "..." ["..."]                      each text in the lineage's logs (player.py's TEXT lines from Player 70; the
                                          plan's answer text on KEY lines before it); "(optional)" never fails
  anything else                           MANUAL: printed, not judged (it doesn't fail the marker; check it by hand)
The lineage: the save's run (logs up to the save's checkpoint line), then the p2start save it started from (the run's
queue.txt: "<run> from <start>"), whose name is <run>_<checkpoint>, and so on back to a save no run made (creation).
Only those tries' logs count: a pile found in a try that was reloaded isn't in the save.

The floor: every single-class member's XP (record 0xAC) at or above it; a multi-class member at half of it (each
class gets the halved share). The grade: grade.py's lines, no FLAG. M0 has its own lines (the party, from the
records): six members and no hireling; CON (0x14) 15+; max HP (0x32) the class's top die at level 1 (a multi-class
the mean of its classes', each with its CON bonus) + the CON bonus; the human fighter's Strength 18/00 (0x10 = 18,
0x16 = 100).
Exit 0 on PASS, 1 on FAIL."""
import glob
import os
import re
import struct
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import grade      # noqa: E402
import ledger     # noqa: E402

REPO = os.path.normpath(os.path.join(HERE, "..", ".."))
MARKERS_MD = os.path.join(REPO, "docs", "strategy", "poolrad-markers.md")
CHART_MD = os.path.join(REPO, "docs", "strategy", "poolrad-treasure-xp.md")
LAB = os.environ.get("OP_LAB", "/home/aaron/gbr/player_lab")
SAVES = os.path.join(LAB, ".lab", "player", "saves")
LOGS = os.path.join(LAB, "logs")

RACES = ["MONSTER", "DWARF", "ELF", "GNOME", "HALF-ELF", "HALFLING", "HALF-ORC", "HUMAN"]
TOP = {"FIGHTER": 10, "PALADIN": 10, "RANGER": 8, "CLERIC": 8, "DRUID": 8, "MAGIC-USER": 4, "THIEF": 6, "MONK": 4}
MU_XP = {1: 0, 2: 2501, 3: 5001, 4: 10001, 5: 22501, 6: 40001, 7: 60001, 8: 90001, 9: 135001}  # Pool's magic-user table
SHORT = {"FIGHTER": "F", "CLERIC": "C", "MAGIC-USER": "MU", "THIEF": "T", "PALADIN": "P", "RANGER": "R",
         "DRUID": "D", "MONK": "Mk"}


# -- the markers file -------------------------------------------------------------------------------------------
def parse_markers(path=MARKERS_MD):
    """{name: {"title", "rows": [(what, proof)], "floor": int or None, "search": bool}} from the guide's file."""
    out, cur = {}, None
    for line in open(path, encoding="utf-8"):
        # Player 82: M12-M13's headings are "### M12: ..." and "**M12a: ...**" (a letter for each of a marker's stops)
        m = re.match(r"^(?:#{2,3} |\*\*)(M\d+[a-z]?)\b[:\s]*(.*)", line)
        if m:
            cur = out.setdefault(m.group(1), {"title": m.group(2).strip("* \n"), "rows": [], "floor": None,
                                              "search": False, "text": ""})
        elif line.startswith("#"):
            cur = None
        if cur is None:
            continue
        cur["text"] += line
        if "SEARCH on" in line:
            cur["search"] = True
        if line.startswith("|") and not re.match(r"^\|\s*(Pile|Report|---)", line):
            cells = [c.strip() for c in line.strip().strip("|").split("|")]
            if len(cells) >= 2:
                cur["rows"].append((cells[0], cells[1]))
        f = re.search(r"Floor:\s*\*\*([\d,]+)\*\*", line)
        if f:
            cur["floor"] = int(f.group(1).replace(",", ""))
        else:
            # Player 77: a level floor ("Floor: NESSA at MU5; a multi-class magic-user at half"): the class's XP for
            # that level, judged as an XP floor for that class's members only (multi-class at half: the Lead 12:51)
            f = re.search(r"Floor:.*?\bat MU(\d+)", line)
            if f:
                cur["floor"] = MU_XP[int(f.group(1))]
                cur["floor_class"] = "MAGIC-USER"
    return out


def search_areas(path=CHART_MD):
    """The areas whose rows in the treasure chart say SEARCH on ("2:20", ...)."""
    out = []
    for line in open(path, encoding="utf-8"):
        if "SEARCH on" in line and line.startswith("|"):
            m = re.search(r"\((\d+:\d+)\)", line)
            if m and m.group(1) not in out:
                out.append(m.group(1))
    return out


def parse_proof(proof):
    """A list of checks: ("flag", addr, op, value) / ("text", phrase, optional) / ("manual", proof)."""
    p = re.sub(r"\([^)]*=[^)]*\)", "", proof)          # "(250 = fight won, pile not found)": a gloss
    out = []
    texts = re.findall(r'"([^"]+)"', p)
    if re.search(r"\btext\b", p) and texts:
        opt = "(optional)" in proof
        out += [("text", t, opt) for t in texts]
    m = re.match(r"\s*flags?\s+(.*)", re.sub(r'text\s+".*', "", p))
    if m:
        body = m.group(1)
        # "0xA, 0xB, 0xC = 255": one value for each; "0xA = 1, 0xB = 1": each its own
        shared = re.fullmatch(r"\s*((?:0x[0-9A-Fa-f]+\s*,\s*)+0x[0-9A-Fa-f]+)\s*(=|>=)\s*(\d+)\s*", body)
        if shared:
            for a in re.findall(r"0x[0-9A-Fa-f]+", shared.group(1)):
                out.append(("flag", int(a, 16), shared.group(2), int(shared.group(3))))
        else:
            for a, op, v in re.findall(r"(0x[0-9A-Fa-f]+)\s*(=|>=|bit)\s*(\d+)", body):
                out.append(("flag", int(a, 16), op, int(v)))
    if not out:
        out.append(("manual", proof))
    elif re.search(r"\band the (fight|treasure)", proof):
        out.append(("manual", proof))
    return out


# -- the save ---------------------------------------------------------------------------------------------------
def flag(save_dir, a):
    f = glob.glob(os.path.join(save_dir, "SAVGAM*.DAT"))[0]
    b = open(f, "rb").read()
    return struct.unpack_from("<H", b, 1 + 2 * (a - 0x4900))[0] & 0xFF


def records(save_dir):
    out = []
    for f in sorted(glob.glob(os.path.join(save_dir, "CHRDAT*.SAV"))):
        r = open(f, "rb").read()
        lv = {grade.CLASSES[i]: r[0x96 + i] for i in range(8) if r[0x96 + i]}
        out.append({"file": f, "r": r, "name": r[1:1 + r[0]].decode("latin1"), "levels": lv,
                    "race": RACES[r[0x2E]] if r[0x2E] < len(RACES) else "?", "xp": struct.unpack_from("<I", r, 0xAC)[0],
                    "con": r[0x14], "str": r[0x10], "str18": r[0x16], "hpmax": r[0x32], "hp": r[0x11B],
                    "ac": 60 - r[0x111], "thac0": 60 - r[0x110], "ab": list(r[0x10:0x16])})
    return out


def max_hp1(m):
    """The first level's top: each class's top die + its CON bonus, the mean over the classes (rounded down)."""
    cs = list(m["levels"])
    return sum(TOP[c] + grade.con_bonus(m["con"], c in grade.FIGHTERS) for c in cs) // max(1, len(cs))


def party_strength(rs):
    """The original's own figure (our engine's ecl_vm.gd party_strength, GAME.OVR 0x200C): a member's current HP,
    5 for each point of AC below 0, 5 for each point of THAC0 under 21, 8 a magic-user level, 4 a cleric level; each
    member's sum over 10 (rounded down), added up; a byte."""
    t = 0
    for m in rs:
        r = m["r"]
        t += (r[0x96] * 4 + m["hp"] + max(r[0x111] - 60, 0) * 5 + max(r[0x110] - 39, 0) * 5 + r[0x9B] * 8) // 10
    return t & 0xFF


# -- the lineage's logs -----------------------------------------------------------------------------------------
def _split_start(name):
    """A p2start name <run>_<checkpoint> -> (run, checkpoint) where that checkpoint exists, else None."""
    for i, ch in enumerate(name):
        if ch == "_":
            run, cp = name[:i], name[i + 1:]
            if os.path.isdir(os.path.join(SAVES, run, cp)):
                return run, cp
    return None


def _start_of(run):
    q = os.path.join(LOGS, "%s.queue.txt" % run)
    if not os.path.exists(q):
        return None
    for line in open(q, errors="replace"):
        m = re.match(r"\S+ %s from (\S+?),? " % re.escape(run), line)
        if m:
            return m.group(1)
    return None


def lineage(save_dir):
    """[(run, checkpoint or None)] newest first, and the root save's name (no run made it)."""
    d = os.path.normpath(os.path.abspath(save_dir))
    parent, base = os.path.split(d)
    if os.path.basename(parent) == "p2start":
        seg = _split_start(base)
        if seg is None:
            return [], base
    else:
        seg = (os.path.basename(parent), base)
    out, seen = [], set()
    while seg and seg not in seen:
        seen.add(seg)
        out.append(seg)
        start = _start_of(seg[0])
        if start is None:
            return out, "?"
        nxt = _split_start(start)
        if nxt is None:
            return out, start
        seg = nxt
    return out, "?"


def lineage_text(segs):
    """The TEXT and KEY lines of each try up to its checkpoint; and the runs whose logs are missing."""
    lines, missing, old = [], [], []
    for run, cp in segs:
        f = os.path.join(LOGS, "%s.log" % run)
        if not os.path.exists(f):
            missing.append(run)
            continue
        part, has_text = [], False
        for line in open(f, errors="replace"):
            if cp and " NOTE checkpoint " in line and (" | %s | " % cp) in line:
                part.append(line)
                break
            if " TEXT " in line:
                has_text = True
            part.append(line)
        if not has_text:
            old.append(run)
        lines += part
    return lines, missing, old


def norm(s):
    return re.sub(r"\s+", " ", s.upper()).strip()


# -- the check --------------------------------------------------------------------------------------------------
def check(name, save_dir, front=None):
    mk = parse_markers()
    if name not in mk:
        raise SystemExit("no marker %s in %s" % (name, MARKERS_MD))
    m = mk[name]
    rs = records(save_dir)
    res = []      # (state, what)   state: PASS / FAIL / MANUAL / note

    def put(ok, what):
        res.append(("PASS" if ok else "FAIL", what))

    segs, root = lineage(save_dir)
    text, missing, old = lineage_text(segs)
    blob = norm(" ".join(text))
    res.append(("note", "lineage: %s <- %s" % (" <- ".join("%s/%s" % s for s in segs) or "(none)", root)))
    if missing:
        res.append(("note", "logs missing (their text can't be read): %s" % ", ".join(missing)))
    if old:
        res.append(("note", "logs before Player 70 (no TEXT lines; only the plans' answer text): %s" % ", ".join(old)))

    if name == "M0":
        put(len(rs) == 6, "the party: %d members (six, no hireling): %s" % (len(rs), ", ".join(x["name"] for x in rs)))
        for x in rs:
            put(x["con"] >= 15, "CON %s %d (15 or more)" % (x["name"], x["con"]))
        for x in rs:
            top = max_hp1(x)
            put(x["hpmax"] == top, "HP %s %s: max %d, the first level's top %d" % (
                x["name"], cls(x), x["hpmax"], top))
        hf = [x for x in rs if x["race"] == "HUMAN" and list(x["levels"]) == ["FIGHTER"]]
        put(bool(hf), "a human fighter: %s" % (", ".join(x["name"] for x in hf) or "none"))
        for x in hf:
            put(x["str"] == 18 and x["str18"] == 100, "STR %s %s (18/00)" % (x["name"], strength(x)))

    for what, proof in m["rows"]:
        for c in parse_proof(proof):
            if c[0] == "flag":
                _, a, op, v = c
                have = flag(save_dir, a)
                ok = have == v if op == "=" else have >= v if op == ">=" else bool(have & v)
                put(ok, "%s: flag 0x%04X %s %d (the save: %d)" % (what, a, "has bit" if op == "bit" else op, v, have))
            elif c[0] == "text":
                found = norm(c[1]) in blob
                if c[2] and not found:
                    res.append(("note", "%s: text \"%s\" not in the logs (optional)" % (what, c[1])))
                elif not found and (old or missing):
                    res.append(("UNKNOWN", "%s: text \"%s\" not in the logs, and some of the lineage's logs can't"
                                " show it (fails the marker until checked by hand)" % (what, c[1])))
                else:
                    put(found, "%s: text \"%s\" %s" % (what, c[1], "in the logs" if found else "NOT in the logs"))
            else:
                res.append(("MANUAL", "%s: %s (check by hand)" % (what, c[1])))

    fl = m["floor"]
    if fl:
        for x in rs:
            if m.get("floor_class") and m["floor_class"] not in x["levels"]:
                continue
            need = fl // 2 if len(x["levels"]) > 1 else fl
            put(x["xp"] >= need, "XP %s %s: %d against %d%s" % (
                x["name"], cls(x), x["xp"], need, " (half the floor: multi-class)" if len(x["levels"]) > 1 else ""))
    else:
        res.append(("note", "floor: none"))

    _, glines, _ = grade.grade(save_dir, front=front)
    gflags = [g.strip() for g in glines if g.startswith("FLAG")]
    # Player 71: a max HP under the average is the dice's (nothing in town raises it): written off, as Players 65 and
    # 70 did by hand, listed but not a fail (the Lead may veto: board, 2026-11-29)
    rolls = [g for g in gflags if re.match(r"FLAG HP \S+ .* max \(now .*\) against the average", g)]
    for g in rolls:
        res.append(("note", "written off (the HP roll): " + g[5:]))
    gflags = [g for g in gflags if g not in rolls]
    put(not gflags,"the grade: %d flags%s" % (len(gflags), "".join("\n        " + g for g in gflags)))
    return m, rs, res


def cls(x):
    return "/".join("%s%d" % (SHORT.get(c, c), n) for c, n in x["levels"].items())


def strength(x):
    return "%d/%02d" % (x["str"], x["str18"] % 100) if x["str"] == 18 and x["str18"] else str(x["str"])


def summary(save_dir):
    """The party summary table (markdown): a row a member, then coins, consumables, movement, PARTY STRENGTH."""
    rs = records(save_dir)
    lm = {m["name"]: m for m in ledger.members(save_dir)}
    gm = {m["name"]: m for m in grade.read(save_dir)}
    out = ["| member | race, class | level | XP | HP | AC | THAC0 | STR INT WIS DEX CON CHA | readied | magic items |"
           " spells memorized |", "|---|---|---|---|---|---|---|---|---|---|---|"]
    coins = [0] * 7
    cons, moves = [], []
    for x in rs:
        L, G = lm.get(x["name"], {}), gm.get(x["name"], {})
        its = L.get("items", [])
        ready = ", ".join(i["name"] + ("" if not i["plus"] or "+" in i["name"] else " +%d" % i["plus"])
                          for i in its if i["ready"]) or "-"
        magic = ", ".join(i["name"] + ("" if "+" in i["name"] else " +%d" % i["plus"]) for i in its
                          if i["plus"] and not any(w in i["name"].upper() for w in ledger.CONSUMABLE)) or "-"
        spells = ", ".join(ledger.spell_name(s) for s in G.get("memory", [])) or "-"
        ab = x["ab"]
        abil = "%s %d %d %d %d %d" % (strength(x), ab[1], ab[2], ab[3], ab[4], ab[5])
        out.append("| %s | %s %s | %s | %d | %d/%d | %d | %d | %s | %s | %s | %s |" % (
            x["name"], x["race"].lower(), "/".join(c.lower() for c in x["levels"]), cls(x), x["xp"], x["hp"],
            x["hpmax"], x["ac"], x["thac0"], abil, ready, magic, spells))
        for i, v in enumerate(L.get("coins", [0] * 7)):
            coins[i] += v
        for it in its:
            if any(w in it["name"].upper() for w in ledger.CONSUMABLE[:3] + ("DUST", "NECKLACE")):
                what = ""
                if "SCROLL" in it["name"].upper():
                    ids = [it["charges"]] + list(bytes.fromhex(it["effect"]))
                    what = " (%s)" % ", ".join(ledger.spell_name(i) for i in ids if i)
                elif "WAND" in it["name"].upper():
                    what = " (charges %d)" % it["charges"]
                cons.append("%s: %s%s" % (x["name"], it["name"], what))
        if L:
            moves.append("%s %d" % (x["name"], ledger.movement(L["base"], its, L["load"] - L["allow"])))
    out += ["", "Coins: copper %d, silver %d, electrum %d, gold %d, platinum %d; gems %d, jewellery %d." % tuple(coins),
            "Consumables: %s." % ("; ".join(cons) or "none"),
            "Movement: %s." % ", ".join(moves),
            "PARTY STRENGTH: %d (the original's figure, GAME.OVR 0x200C)." % party_strength(rs)]
    return "\n".join(out)


# -- the record and the gate (Player 70) ----------------------------------------------------------------------------
RECORD = os.path.join(LAB, "markers.txt")


def save_key(save_dir):
    d = os.path.normpath(os.path.abspath(save_dir))
    parent, base = os.path.split(d)
    if os.path.basename(parent) == "p2start":
        seg = _split_start(base)
        return "%s/%s" % seg if seg else "p2start/" + base
    return "%s/%s" % (os.path.basename(parent), base)


def record(name, save_dir, verdict):
    import time
    with open(RECORD, "a") as f:
        f.write("%s | %s | %s | %s | %s\n" % (time.strftime("%Y-%m-%d %H:%M"), name, verdict, save_key(save_dir),
                                              os.path.normpath(os.path.abspath(save_dir))))


def passed(name, save_dir):
    """The key of a save in save_dir's lineage (itself or one it came from) where marker `name` was recorded PASS."""
    segs, root = lineage(save_dir)
    keys = [save_key(save_dir)] + ["%s/%s" % s for s in segs] + ["p2start/" + root]
    if not os.path.exists(RECORD):
        return None
    ok = set()
    for line in open(RECORD):
        f = [x.strip() for x in line.split("|")]
        if len(f) >= 4 and f[1] == name and f[2] == "PASS":
            ok.add(f[3])
    return next((k for k in keys if k in ok), None)


def gate(plan_marker, start_dir):
    """(ok, why) for a plan naming `plan_marker` that starts from start_dir: the marker before it must have passed."""
    m = re.fullmatch(r"M(\d+)", plan_marker or "")
    if not m:
        return False, "marker %r: not M<n>" % plan_marker
    n = int(m.group(1))
    if n == 0:
        return True, "M0: no marker before it"
    prev = "M%d" % (n - 1)
    if not os.path.isdir(start_dir):
        return False, "the start save %s not found" % start_dir
    k = passed(prev, start_dir)
    if k:
        return True, "%s passed at %s (markers.txt)" % (prev, k)
    return False, "%s has no PASS in the start save's lineage (%s): check in first (marker.py %s <save> --record)" % (
        prev, save_key(start_dir), prev)


def main():
    a = [x for x in sys.argv[1:] if not x.startswith("--")]
    o = dict(x[2:].split("=", 1) if "=" in x else (x[2:], "1") for x in sys.argv[1:] if x.startswith("--"))
    if a and a[0] == "search-areas":
        print("\n".join(search_areas()))
        return 0
    if a and a[0] == "gate":       # marker.py gate M1 <start save>: what player.py's gate says
        nm = a[1][:1].upper() + a[1][1:].lower()
        ok, why = gate(nm, a[2])
        print("GATE %s %s: %s" % (nm, "open" if ok else "REFUSED", why))
        return 0 if ok else 1
    if len(a) < 2:
        raise SystemExit(__doc__)
    name, save_dir = a[0][:1].upper() + a[0][1:].lower(), a[1]     # (Player 82: M12b's letter stays small)
    m, rs, res = check(name, save_dir, front=o["front"].split(",") if o.get("front") else None)
    fails = [r for r in res if r[0] in ("FAIL", "UNKNOWN")]
    verdict = "FAIL" if fails else "PASS"
    print("MARKER %s %s: %s (%s)" % (name, verdict, os.path.normpath(save_dir), m["title"][:80]))
    if o.get("record"):
        record(name, save_dir, verdict)
        print("  recorded in %s" % RECORD)
    if not o.get("quiet"):
        for st, what in res:
            print("  %-6s %s" % (st, what))
        print()
        print(summary(save_dir))
    return 1 if fails else 0


if __name__ == "__main__":
    sys.exit(main())
