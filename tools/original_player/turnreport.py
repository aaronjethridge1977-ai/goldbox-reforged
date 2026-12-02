#!/usr/bin/env python3
"""Player 85: the turn report (Jeremy through the Lead, 2026-12-01 20:31: read it before any retry).

  turnreport.py <run log> [--fight=N]

From a run's log (tactics.py's TURNSTATE line at each member's menu, the KEY line's order, DOCTRINE and the spell's
"at figure" lines) writes, next to the log:
  <log>.turns.txt     a round-by-round table per fight: each member's action (spell and target), HP dealt, HP taken
  <log>.turns.jsonl   the same, one JSON object a member turn (the shared format; Combat's arena writes it too):
    {"game": "poolrad", "source": "original", "run": "p85a1", "fight": 1, "round": 2, "member": "ALWYN",
     "action": "cast", "spell": "HOLD PERSON", "targets": ["TROLL@25,12"], "dealt": 12, "taken": 5,
     "hp": [36, 41], "why": "the doctrine's reason or the order's", "foes_up": 31, "party_up": 7}
  `action` is one of cast, use, attack, move, guard, quick, turn, bandage, other. `dealt`: the foes' HP lost from this
  member's menu to the next menu (a delayed spell lands in a later window: Fireball and Hold Person are credited to
  the member whose turn they go off in, read the `why`); `taken`: this member's HP lost from his menu this round to
  his menu the next (healing shows as a negative number); `hp`: [now, max] at his menu.
"""
import json, os, re, sys

KEY_RE = re.compile(r"KEY #\d+ \S+\s*\|.*\| tactics: (.*)$")


def parse(path):
    turns, cur = [], None
    gate = ""
    for line in open(path, errors="replace"):
        line = line.rstrip("\n")
        g = line.find("NOTE tactics gate: ")
        if g >= 0:
            gate = line[g + 19:].split(" ")[0]
        i = line.find("TURNSTATE ")
        if i >= 0:
            try:
                st = json.loads(line[i + 10:])
            except ValueError:
                continue
            cur = {"st": st, "order": None, "doctrine": None, "targets": [], "gate": gate}
            turns.append(cur)
            continue
        if cur is None:
            continue
        m = KEY_RE.search(line)
        if m and cur["order"] is None and cur["st"]["member"] in m.group(1):
            cur["order"] = m.group(1)
        j = line.find("DOCTRINE ")
        if j >= 0 and cur["doctrine"] is None:
            cur["doctrine"] = line[j + 9:]
        k = re.search(r"TACTICS (.+?)'s (.+?) at figure (\d+)", line)
        if k and k.group(1) == cur["st"]["member"]:
            cur["targets"].append(int(k.group(3)))
    return turns


def kind(order):
    o = (order or "").lower()
    for w, k in (("casts", "cast"), ("uses", "use"), ("use:", "use"), ("attacks", "attack"), ("to strike", "attack"), ("moves", "move"),
                 ("guards", "guard"), ("quick", "quick"), ("turns undead", "turn"), ("bandage", "bandage")):
        if w in o:
            return k
    return "other" if o else "none"


def report(path, only=None):
    turns = parse(path)
    run = os.path.basename(path).split(".")[0]
    rows = []
    for i, t in enumerate(turns):
        st = t["st"]
        if only and st["fight"] != only:
            continue
        pn = st["party_n"]
        figs = {f[0]: f for f in st["figs"]}
        nxt = turns[i + 1]["st"] if i + 1 < len(turns) and turns[i + 1]["st"]["fight"] == st["fight"] else None
        dealt = 0
        if nxt:
            later = {f[0]: f for f in nxt["figs"]}
            dealt = sum(max(0, f[2] - later[n][2]) for n, f in figs.items() if n > pn and n in later)
        me = next((f for f in st["figs"] if f[1] == st["member"]), None)
        # this member's next menu (the next round) for HP taken
        taken = None
        for u in turns[i + 1:]:
            if u["st"]["fight"] != st["fight"]:
                break
            if u["st"]["member"] == st["member"]:
                you = next((f for f in u["st"]["figs"] if f[1] == st["member"]), None)
                if me and you:
                    taken = me[2] - you[2]
                break
        order = t["order"] or ""
        spell = None
        m = re.search(r"casts ([A-Z' ,]+?)(?: \(|$)", order)
        if m:
            spell = m.group(1).strip()
        tg = ["%s@%d,%d" % (figs[n][1], figs[n][4], figs[n][5]) for n in t["targets"] if n in figs]
        why = ""
        if t["doctrine"]:
            why = t["doctrine"].split(": ", 1)[-1]
        mx = None
        rows.append({"game": "poolrad", "source": "original", "run": run, "fight": st["fight"], "round": st["round"],
                     "member": st["member"], "action": kind(order), "spell": spell, "targets": tg, "dealt": dealt,
                     "taken": taken, "hp": [me[2] if me else None, mx], "why": why or order,
                     "gate": t.get("gate", ""),
                     "foes_up": sum(1 for f in st["figs"] if f[0] > pn and f[2] > 0 and f[3] == 0),
                     "party_up": sum(1 for f in st["figs"] if f[0] <= pn and f[2] > 0 and f[3] == 0)})
    with open(path + ".turns.jsonl", "w") as fo:
        for r in rows:
            fo.write(json.dumps(r) + "\n")
    out = []
    fight = rnd = None
    for r in rows:
        if r["fight"] != fight:
            fight, rnd = r["fight"], None
            out.append("\n== fight %d ==" % fight)
        if r["round"] != rnd:
            rnd = r["round"]
            out.append("round %d  (foes up %d, party up %d)" % (rnd, r["foes_up"], r["party_up"]))
            out.append("  %-16s %4s  %-7s %-18s %-26s %5s %5s" % ("member", "HP", "action", "spell", "target",
                                                                 "dealt", "taken"))
        out.append("  %-16s %4s  %-7s %-18s %-26s %5s %5s" % (
            r["member"][:16], r["hp"][0] if r["hp"][0] is not None else "?", r["action"], (r["spell"] or "")[:18],
            ", ".join(r["targets"])[:26], r["dealt"], "" if r["taken"] is None else r["taken"]))
    # the scorecard (the Lead 2026-12-01 20:50, (7)): a fight's rounds, the party's HP lost, members down, spells
    # cast while the gate called the fight cheap (weapons)
    card = ["", "SCORECARD %s" % run]
    for fno in sorted({r["fight"] for r in rows}):
        fr = [r for r in rows if r["fight"] == fno]
        if not any(r["foes_up"] for r in fr):
            continue
        first = {}
        last = {}
        for r in fr:
            first.setdefault(r["member"], r["hp"][0])
            last[r["member"]] = r["hp"][0]
        lost = sum(max(0, (first[m] or 0) - (last[m] or 0)) for m in first)
        cheap = sum(1 for r in fr if r["action"] == "cast" and r["gate"] == "weapons"
                    and (r["spell"] or "") != "CURE LIGHT WOUNDS")
        down = sorted({f[1] for t in turns if t["st"]["fight"] == fno for f in t["st"]["figs"]
                       if f[0] <= t["st"]["party_n"] and f[2] <= 0})
        card.append("  fight %d: %d rounds, party HP lost %d (first to last menu), down: %s, spells on a cheap fight: %d" % (
            fno, max(r["round"] for r in fr) - min(r["round"] for r in fr) + 1, lost, ", ".join(down) or "none", cheap))
    out += card
    txt = "Turn report %s (turnreport.py; dealt: foes' HP lost in the member's window, delayed spells land later)\n" % (
        run) + "\n".join(out) + "\n"
    open(path + ".turns.txt", "w").write(txt)
    return txt, rows


if __name__ == "__main__":
    a = [x for x in sys.argv[1:] if not x.startswith("--")]
    o = dict(x[2:].split("=", 1) for x in sys.argv[1:] if x.startswith("--") and "=" in x)
    txt, rows = report(a[0], int(o["fight"]) if "fight" in o else None)
    print(txt if len(txt) < 6000 else txt[:6000] + "\n... (%d member turns; the rest in %s.turns.txt)" % (len(rows), a[0]))
