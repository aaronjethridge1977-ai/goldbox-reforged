#!/usr/bin/env python3
"""The arena's interactive mode, answered by the Player's doctrine (Combat Chat 85).

  ask.py <dir> [--quit-after S]

plan_fight.gd's `ask <dir>` writes the field at each party member's menu as <dir>/f<wave>_r<round>_<NAME>.json (the
Player's field file: tools/original_player/field.py, doctrine.py). This answers each with
tools/original_player/doctrine.py's `decide()` turned into plan lines (scripts/dev/plan_fight.gd's syntax), written
to <same>.orders (via a .tmp renamed, so the game never reads half a file), and logs the order and its `why` to
<dir>/ask.log. A person (or the Player chat) can answer instead by writing the .orders file by hand: the interactive
mode is just "write the orders"; this is the doctrine doing it. Stops when <dir>/STOP exists or after S seconds with
no new field (default 900).
"""
import json, os, re, sys, time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "original_player"))
import doctrine  # noqa: E402  (pure: reads a snapshot, returns an order)

NAME_RE = re.compile(r"f(\d+)_r(\d+)_(.+)\.json$")


def plan_lines(order, who, rnd, me):
    """One doctrine order -> plan_fight lines for this member and round."""
    w = who.replace(" ", "_")
    do = order.get("do")
    cells = [tuple(c) for c in order.get("cells", [])]
    at = lambda c: "@%d,%d" % c
    if do == "cast":
        sp = order["what"].upper()
        if not cells:
            return ["%s %d cast %s" % (w, rnd, sp)]
        picks = " x%d" % len(cells) if len(cells) > 1 else ""
        return ["%s %d cast %s on %s%s" % (w, rnd, sp, at(cells[0]), picks)]
    if do == "hold":
        return ["%s %d move to %d,%d" % (w, rnd, cells[0][0], cells[0][1]), "%s %d guard" % (w, rnd)]
    if do == "move":
        return ["%s %d move to %d,%d" % (w, rnd, cells[0][0], cells[0][1])]
    if do == "attack":
        c = cells[0]
        if me is not None and max(abs(me["x"] - c[0]), abs(me["y"] - c[1])) > 1:
            return ["%s %d move to %d,%d" % (w, rnd, c[0], c[1]), "%s %d aim %s" % (w, rnd, at(c))]
        return ["%s %d aim %s" % (w, rnd, at(c))]
    return ["%s %d guard" % (w, rnd)]


def answer(path, log, state):
    m = NAME_RE.search(os.path.basename(path))
    wave, rnd, who = int(m.group(1)), int(m.group(2)), m.group(3).replace("_", " ")
    try:
        snap = json.load(open(path))
    except ValueError:      # still being written: the next pass
        return False
    me = next((f for f in snap["figs"] if f["name"] == who and f["n"] <= snap["party_n"]), None)
    st = state.setdefault(wave, {})
    try:
        order = doctrine.decide(snap, who, st)
    except Exception as e:      # a doctrine error: QUICK for this turn, logged
        order = {"do": "quick", "why": "doctrine error: %r" % e}
    lines = [] if order.get("do") == "quick" else plan_lines(order, who, rnd, me)
    if order.get("do") == "cast" and order.get("what", "").upper() == "PRAYER":
        st["prayed"] = True
    tmp = path[:-5] + ".orders.tmp"
    with open(tmp, "w") as f:
        f.write("# doctrine: %s\n" % order.get("why", ""))
        for l in lines:
            f.write(l + "\n")
    os.rename(tmp, path[:-5] + ".orders")
    log.write(json.dumps({"wave": wave, "round": rnd, "member": who, "order": order, "lines": lines}) + "\n")
    log.flush()
    return True


def main():
    d = sys.argv[1]
    quit_after = 900
    if "--quit-after" in sys.argv:
        quit_after = int(sys.argv[sys.argv.index("--quit-after") + 1])
    os.makedirs(d, exist_ok=True)
    state = {}
    last = time.time()
    with open(os.path.join(d, "ask.log"), "a") as log:
        while not os.path.exists(os.path.join(d, "STOP")) and time.time() - last < quit_after:
            todo = sorted(f for f in os.listdir(d) if NAME_RE.search(f)
                          and not os.path.exists(os.path.join(d, f[:-5] + ".orders")))
            for f in todo:
                if answer(os.path.join(d, f), log, state):
                    last = time.time()
            time.sleep(0.2)


if __name__ == "__main__":
    main()
