#!/usr/bin/env python3
"""The arena's interactive mode, answered by the Player's doctrine (Combat Chat 85).

  ask.py <dir> [--quit-after S] [--policy <file.py>]

plan_fight.gd's `ask <dir>` writes the field at each party member's menu as <dir>/f<wave>_r<round>_<NAME>.json (the
Player's field file: tools/original_player/field.py, doctrine.py). This answers each with
tools/original_player/doctrine.py's `decide()` turned into plan lines (scripts/dev/plan_fight.gd's syntax), written
to <same>.orders (via a .tmp renamed, so the game never reads half a file), and logs the order and its `why` to
<dir>/ask.log. A person (or the Player chat) can answer instead by writing the .orders file by hand: the interactive
mode is just "write the orders"; this is the doctrine doing it.

A begun spell's aim (Combat Chat 86): a spell with a casting time (Fireball) goes off at the caster's next turn;
plan_fight then writes <dir>/a<wave>_r<round>_<NAME>.json (the field now, "aim": the spell) and this answers
`NAME R aim @x,y` (the doctrine's aim on the new field, among the foes the aim can light ("aimable"); for a blast already begun, the best square that keeps every one
of ours out, the doctrine's bar for starting one dropped) or `NAME R aim none` (EXIT: ABORT SPELL).

CONTINUE BATTLE? (plan `continue ask`; scenario control "continue": "ask"): <dir>/c<wave>_r<round>.json, answered
`continue yes` while the doctrine's no-foe turn would still cure someone (at most MAX_CONTINUE rounds a wave), else no. Stops when <dir>/STOP exists or after S seconds with
no new field (default 900).
"""
import json, os, re, sys, time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "original_player"))
import doctrine  # noqa: E402  (pure: reads a snapshot, returns an order)

NAME_RE = re.compile(r"^([fa])(\d+)_r(\d+)_(.+)\.json$")
CONT_RE = re.compile(r"^c(\d+)_r(\d+)(_\d+)?\.json$")
MAX_CONTINUE = 12       # CONTINUE rounds a wave at most (a cure walk that never arrives)


def plan_lines(order, who, rnd, me):
    """One doctrine order -> plan_fight lines for this member and round."""
    w = who.replace(" ", "_")
    do = order.get("do")
    cells = [tuple(c) for c in order.get("cells", [])]
    at = lambda c: "@%d,%d" % c
    if do == "cast":
        sp = order["what"].upper()
        pre = ["%s %d move to %d,%d" % (w, rnd, *order["move"])] if order.get("move") else []
        if not cells:
            return pre + ["%s %d cast %s" % (w, rnd, sp)]
        picks = " x%d" % len(cells) if len(cells) > 1 else ""
        return pre + ["%s %d cast %s on %s%s" % (w, rnd, sp, at(cells[0]), picks)]
    if do == "hold":
        return ["%s %d move to %d,%d" % (w, rnd, cells[0][0], cells[0][1]), "%s %d guard" % (w, rnd)]
    if do == "move":
        return ["%s %d move to %d,%d" % (w, rnd, cells[0][0], cells[0][1])]
    if do == "use":         # an item (a wand): `NAME R use ITEM [on @x,y]`, a move first when the policy gives one
        pre = ["%s %d move to %d,%d" % (w, rnd, *order["move"])] if order.get("move") else []
        if not cells:
            return pre + ["%s %d use %s" % (w, rnd, order["what"])]
        return pre + ["%s %d use %s on %s" % (w, rnd, order["what"], at(cells[0]))]
    if do == "throw":       # a missile or thrown weapon at the cell from where it stands (Combat Chat 97): no step first
        return ["%s %d aim %s" % (w, rnd, at(cells[0]))]
    if do == "delay":       # DELAY: the member is asked again at its turn later in the round (Combat Chat 98)
        return ["%s %d delay" % (w, rnd)]
    if do == "done":        # DONE: the turn ends with no guard (Combat Chat 100: an invisible member stays unseen)
        return ["%s %d done" % (w, rnd)]
    if do == "attack":
        c = cells[0]
        if me is not None and max(abs(me["x"] - c[0]), abs(me["y"] - c[1])) > 1:
            return ["%s %d move to %d,%d" % (w, rnd, c[0], c[1]), "%s %d aim %s" % (w, rnd, at(c))]
        return ["%s %d aim %s" % (w, rnd, at(c))]
    return ["%s %d guard" % (w, rnd)]


def reaim(snap, who, spell):
    """A begun spell's aim on the field at the turn it goes off: (cell or None, why)."""
    sp = spell.upper()
    have = doctrine.spells_of(snap)
    have.setdefault(who, {})[sp] = (1, have.get(who, {}).get(sp, (0, 0))[1])   # the spell is begun: no longer memorized
    v = doctrine.View(snap, {"spells_by_name": have})
    me = v.me(who)
    if me is None or not doctrine.up(me):
        return None, "not up"
    if "aimable" in snap:       # only the foes the aim can light (range and sight): ours' aim list
        ok = set(snap["aimable"])
        v.foes = [f for f in v.foes if f["n"] in ok]
        v.awake = [f for f in v.awake if f["n"] in ok]
        v.big = [f for f in v.big if f["n"] in ok]
    aim = {"FIREBALL": doctrine.fireball_aim, "STINKING CLOUD": doctrine.cloud_aim,
           "SLEEP": doctrine.sleep_aim}.get(sp)
    got = aim(v, me) if aim else None
    if got:
        return tuple(got[1]), got[2]
    if sp == "FIREBALL":
        # begun already: any square the blast keeps ours out of, the most foe HP in it (the doctrine's bar is for
        # starting one, rule 12)
        ours = {c for f in v.us for c in doctrine.cells(f)}
        best = None
        for f in v.foes:
            c = (f["x"], f["y"])
            area = doctrine._fb_area(c)
            if area & ours:
                continue
            hp = sum(g["hp"] for g in v.foes if area & set(doctrine.cells(g)))
            if best is None or hp > best[0]:
                best = (hp, c)
        if best:
            return best[1], "[M6 E5] Fireball (begun) on %d,%d: %d foe HP in it, none of ours" % (best[1] + (best[0],))
    return None, "no square for the %s that keeps ours out: ABORT" % sp


def answer_continue(path, log, state):
    """CONTINUE BATTLE? (no foe standing): YES while the doctrine's no-foe turn (rule 15, between waves) would still
    cure someone (cast, or walk to him with a cure), at most MAX_CONTINUE rounds a wave; else NO."""
    m = CONT_RE.search(os.path.basename(path))
    wave, rnd = int(m.group(1)), int(m.group(2))
    try:
        snap = json.load(open(path))
    except ValueError:
        return False
    if wave not in state:
        state[wave] = initial_state(os.path.dirname(path), wave)
    st = state[wave]
    n = st.get("continues", 0)
    why = "no one to cure: NO"
    yes = False
    if n >= MAX_CONTINUE:
        why = "%d CONTINUE rounds: NO" % n
    else:
        for f in snap["figs"]:
            if f["n"] > snap["party_n"] or not doctrine.up(f):
                continue
            try:
                o = doctrine.decide(reserved(snap, os.path.dirname(path), wave), f["name"], dict(st))
            except Exception as e:
                o = {"do": "guard", "why": "doctrine error: %r" % e}
            if (o.get("do") == "cast" and "CURE" in o.get("what", "").upper()) or \
                    (o.get("do") == "move" and "cure" in o.get("why", "")):
                yes, why = True, "%s: %s" % (f["name"], o.get("why", ""))
                break
    if yes:
        st["continues"] = n + 1
    tmp = path[:-5] + ".orders.tmp"
    with open(tmp, "w") as f:
        f.write("# doctrine: %s\ncontinue %s\n" % (why, "yes" if yes else "no"))
    os.rename(tmp, path[:-5] + ".orders")
    log.write(json.dumps({"wave": wave, "round": rnd, "continue": yes, "why": why}) + "\n")
    log.flush()
    return True


def fixed_lines(d, wave, who, rnd):
    """The scenario's fixed orders for this turn (`<d>/fixed.orders`, from control.fixed: `<wave> <plan line>`, e.g.
    `1 NESSA 1 cast FIREBALL on @24,10`): they replace the doctrine's for that member, wave and round (Combat Chat 87:
    a hand opening, as the Player's key turns in the original, with the doctrine for the rest)."""
    out = []
    try:
        rows = open(os.path.join(d, "fixed.orders")).read().splitlines()
    except OSError:
        return out
    for row in rows:
        w = row.split()
        if len(w) >= 4 and w[0].isdigit() and int(w[0]) == wave and w[1].replace("_", " ") == who and w[2] == str(rnd):
            out.append(" ".join(w[1:]))
    return out


def reserved(snap, d, wave):
    """The field with the scenario's reserved spells taken out of the spell lists (`<d>/reserve.json`, control.reserve:
    [{"waves": [2], "spell": "FIREBALL", "keep": 0}]: in those waves the doctrine doesn't see the spell while the
    party's count of it is at or under `keep`, or at all when `keep` is 0) (Combat Chat 87: holding spells for the
    throne room's third fight, the Lead's 2026-12-02 06:03 question)."""
    try:
        rules = json.load(open(os.path.join(d, "reserve.json")))
    except (OSError, ValueError):
        return snap
    sp = dict(snap.get("spells", {}))
    for r in rules:
        if wave not in r.get("waves", []):
            continue
        name = r["spell"].upper()
        pat = re.compile(r"%s x(\d+)" % re.escape(name), re.I)
        total = sum(int(m.group(1)) for v in sp.values() for m in pat.finditer(v or ""))
        keep = int(r.get("keep", 0))
        if keep and total > keep:
            continue
        for k, v in sp.items():
            sp[k] = ", ".join(x for x in (v or "").split(", ") if not x.upper().startswith(name + " X"))
    out = dict(snap)
    out["spells"] = sp
    return out


def initial_state(d, wave):
    """The scenario's doctrine state for a wave (`<d>/state.json`, control.state: {"1": {"trolls_ahead": true}}): the
    keys doctrine.decide() reads from its state (Player 87's rule 9: no cloud without a troll while trolls are still to
    come; Combat Chat 89)."""
    try:
        return dict(json.load(open(os.path.join(d, "state.json"))).get(str(wave), {}))
    except (OSError, ValueError):
        return {}


def answer(path, log, state):
    if CONT_RE.search(os.path.basename(path)):
        return answer_continue(path, log, state)
    m = NAME_RE.search(os.path.basename(path))
    kind, wave, rnd, who = m.group(1), int(m.group(2)), int(m.group(3)), m.group(4).replace("_", " ")
    try:
        snap = json.load(open(path))
    except ValueError:      # still being written: the next pass
        return False
    if kind == "a":
        cell, why = REAIM(snap, who, snap.get("aim", ""))
        line = "%s %d aim %s" % (who.replace(" ", "_"), rnd, "@%d,%d" % cell if cell else "none")
        tmp = path[:-5] + ".orders.tmp"
        with open(tmp, "w") as f:
            f.write("# doctrine (the aim of a begun %s): %s\n%s\n" % (snap.get("aim", ""), why, line))
        os.rename(tmp, path[:-5] + ".orders")
        log.write(json.dumps({"wave": wave, "round": rnd, "member": who, "aim": snap.get("aim", ""), "why": why,
                              "lines": [line]}) + "\n")
        log.flush()
        return True
    me = next((f for f in snap["figs"] if f["name"] == who and f["n"] <= snap["party_n"]), None)
    if wave not in state:
        state[wave] = initial_state(os.path.dirname(path), wave)
    st = state[wave]
    fixed = fixed_lines(os.path.dirname(path), wave, who, rnd)
    if fixed:
        order = {"do": "fixed", "why": "the scenario's fixed order (control.fixed)"}
        lines = fixed
    else:
        try:
            order = DECIDE(reserved(snap, os.path.dirname(path), wave), who, st)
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


DECIDE = doctrine.decide
REAIM = reaim


def main():
    global DECIDE, REAIM
    d = sys.argv[1]
    if "--policy" in sys.argv:
        # A policy file instead of the doctrine (Combat Chat 91: the altar's plans): a module with
        # decide(snap, who, state) -> an order as the doctrine's ({"do": cast / use / move / attack / hold / guard /
        # quick, "what", "cells", optional "move": [x, y] before a cast or use, "why"}).
        import importlib.util
        p = sys.argv[sys.argv.index("--policy") + 1]
        spec = importlib.util.spec_from_file_location("policy", p)
        mod = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(mod)
        DECIDE = mod.decide
        REAIM = getattr(mod, "reaim", reaim)     # its own aim for a begun spell (cell or None, why), else the doctrine's
    quit_after = 900
    if "--quit-after" in sys.argv:
        quit_after = int(sys.argv[sys.argv.index("--quit-after") + 1])
    os.makedirs(d, exist_ok=True)
    state = {}
    last = time.time()
    with open(os.path.join(d, "ask.log"), "a") as log:
        while not os.path.exists(os.path.join(d, "STOP")) and time.time() - last < quit_after:
            todo = sorted(f for f in os.listdir(d) if (NAME_RE.search(f) or CONT_RE.search(f))
                          and not os.path.exists(os.path.join(d, f[:-5] + ".orders")))
            for f in todo:
                if answer(os.path.join(d, f), log, state):
                    last = time.time()
            time.sleep(0.2)


if __name__ == "__main__":
    main()
