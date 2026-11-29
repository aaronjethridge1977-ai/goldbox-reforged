"""Player 57: party creation in the original by keys (the training hall's CREATE NEW CHARACTER, ADD, BEGIN).

  create.py <run> <party file> [--seed=<hex>] [--con=<n> [--hp-bonus=<n>] | --modify] [--begin]

A fresh DOSBox (orig.py's display and pids), the title, then for each line of the party file:
CREATE NEW CHARACTER, the race, sex, class and alignment picked by name from the lists (End = next, as the
original's lists), KEEP THIS CHARACTER? NO (a reroll) until the line's need is met, YES, the name, the portrait's
KEEP, the icon's EXIT and YES. Then ADD CHARACTER TO PARTY for each, in the file's order, and (--begin) BEGIN
ADVENTURING. Every key is logged with the seed (logs/<run>.log; the rolls of each try in the log too).

The party file, one member a line (`#` comments):
  <NAME> | <race> | <sex> | <class> | <alignment>[, <alignment>...] | <need>
need: `-` (the first roll the game offers), or tests on the shown scores joined by spaces, all to hold:
  STR>=18/01 (exceptional Strength), WIS>=16, INT>=16 ... (the sheet's numbers: the game's own adjustments in)
Alignments: the first one the game's list offers.

--con=<n> (Player 64; Jeremy 2026-11-28 19:52): after the ADDs, MODIFY CHARACTER raises CON to <n> on every member
below it, nothing else (the roster's cursor: Home up, End down; in MODIFY the cursor starts on STR, Down steps to INT,
WIS, DEX, CON, CHA, HP; Right raises the lit score by 1; KEEP keeps, EXIT drops the changes). **The original doesn't
recount HP for the new CON** (Player 64: max HP 0x32 stays the rolled 0xB1; MODIFY's HP row would allow the rolled HP
plus the new bonus): each member's HP is logged before and after.

--hp-bonus=<n> (Player 65; the Lead's answer (b), 2026-11-28 21:08): with --con, on each member MODIFY raised, Down
twice more from CON (CHA, HP) and Right <n> times on the HP row: the HP the game counts for a roll at the new CON
(CON 15: +1 a level). Each Right is checked to raise HP by 1; then KEEP.

--modify (Player 70; Jeremy 2026-11-29 09:52, 09:59; poolrad-markers.md M0): after the ADDs, MODIFY CHARACTER on
every member: the human fighter's STR Right to 18/00 (the STR row is lit first); CON Right to 15 when below it (4
Downs from STR); HP Right to the first level's top for the class and the new CON (6 Downs from STR: marker.max_hp1:
each class's top die + its CON bonus, a multi-class the mean); nothing else. Every Right is checked to change the
lit value; a value that stops short stops the run (no KEEP). Then KEEP.

The Lead's creation rule (Player 57's post): reroll only until the class's prime need is met; every other score as
rolled. No memory is written (the seed is set once at the start, as every run's).
"""
import os, re, sys, time

import orig
import game
import screens

LAB = orig.LAB


def parse(path):
    out = []
    for ln in open(path):
        ln = ln.split("#", 1)[0].strip()
        if not ln:
            continue
        f = [x.strip() for x in ln.split("|")]
        name, race, sex, cls, al, need = f
        out.append({"name": name.upper(), "race": race.upper(), "sex": sex.upper(), "class": cls.upper(),
                    "align": [a.strip().upper() for a in al.split(",")], "need": need})
    return out


def scores(rows):
    """The sheet's abilities: {'STR': (18, 54), 'INT': (16, 0), ...} from rows 7-12, plus HP and AGE."""
    out = {}
    for r in range(7, 13):
        m = re.match(r"\W*(STR|INT|WIS|DEX|CON|CHA)\s+(\d+)(?:[/(](\d+)\)?)?", rows[r])   # the sheet: STR 18(87)
        if m:
            pc = m.group(3)
            out[m.group(1)] = (int(m.group(2)), 100 if pc == "00" else int(pc or 0))   # 18/00 is the top
    m = re.search(r"HP\s+(\d+)", rows[18])
    out["HP"] = (int(m.group(1)), 0) if m else (0, 0)
    m = re.search(r"AGE\s+(\d+)", rows[3])
    out["AGE"] = (int(m.group(1)), 0) if m else (0, 0)
    return out


def meets(sc, need):
    if need in ("", "-"):
        return True
    for t in need.split():
        m = re.match(r"(STR|INT|WIS|DEX|CON|CHA)>=(\d+)(?:/(\d+))?$", t)
        if not m:
            raise SystemExit("bad need %r" % t)
        v = sc.get(m.group(1), (0, 0))
        want = (int(m.group(2)), int(m.group(3) or 0))
        if v < want:
            return False
    return True


class Creator:
    def __init__(self, run):
        self.run = run
        self.logf = open(os.path.join(LAB, "logs", run + ".log"), "a")
        self.g = None
        self.cons = {}

    def log(self, *a):
        s = "%s %s" % (time.strftime("%H:%M:%S"), " ".join(str(x) for x in a))
        self.logf.write(s + "\n")
        self.logf.flush()
        print(s)

    def st(self):
        st = self.g.settled()
        if st is None:
            raise game.Timeout("no input wanted")
        return st

    def key(self, k, why=""):
        self.g.press(k)
        st = self.st()
        self.log("KEY %s seed %08x | %s | %s" % (k, self.g.mem.seed(), st["bottom"][:60], why))
        return st

    def lit(self, st, r0=1, r1=23):
        """(row, text) of each list line and the white (lit) one."""
        lines, hl = [], None
        for r in range(r0, r1):
            t = st["rows"][r].strip("? \\").strip()
            if not t:
                continue
            lines.append((r, t))
            if screens._rowcol(st["im"], r) == screens.WHITE:
                hl = t
        return lines, hl

    def pick(self, st, wants, what):
        """End until a wanted line is lit, then Enter (the lists step on End; they wrap)."""
        lines, hl = self.lit(st)
        names = [t for _, t in lines]
        want = next((w for w in wants if w in names), None)
        if want is None:
            raise SystemExit("%s: none of %s offered (%s)" % (what, wants, names))
        for _ in range(len(names) + 1):
            if hl == want:
                return self.key("enter", "%s %s" % (what, want))
            st = self.key("end", "%s: to %s" % (what, want))
            _, hl = self.lit(st)
        raise SystemExit("%s: could not light %s" % (what, want))

    def menu(self, st, item):
        """The hall's menu (CHOOSE A FUNCTION): hot keys, each item's white first letter."""
        names = [t for _, t in self.lit(st)[0]]
        if item not in names:
            raise SystemExit("menu: %s not offered (%s)" % (item, names))
        return self.key(item[0].lower(), "menu " + item)

    def create(self, m):
        st = self.menu(self.st(), "CREATE NEW CHARACTER")
        st = self.pick(st, [m["race"]], "race")
        st = self.pick(st, [m["sex"]], "sex")
        st = self.pick(st, [m["class"]], "class")
        st = self.pick(st, m["align"], "alignment")
        tries = 1
        while True:
            if "KEEP THIS CHARACTER" not in st["bottom"]:
                raise SystemExit("not at KEEP THIS CHARACTER: %r" % st["bottom"])
            sc = scores(st["rows"])
            line = " ".join("%s %d%s" % (k, v[0], "/%02d" % (v[1] % 100) if v[1] else "") for k, v in sc.items())
            self.log("ROLL %s try %d: %s" % (m["name"], tries, line))
            if meets(sc, m["need"]):
                break
            st = self.key("n", "reroll (%s)" % m["need"])
            tries += 1
        self.log("KEPT %s after %d tries: %s" % (m["name"], tries, line))
        self.cons[m["name"]] = sc["CON"][0]
        st = self.key("y", "keep")
        for ch in m["name"]:
            st = self.key("space" if ch == " " else ch.lower(), "name")
        st = self.key("enter", "name done")
        # the portrait page (HEAD BODY KEEP), the icon page (... EXIT), IS THIS ICON OK? YES
        for _ in range(6):
            b = st["bottom"]
            if "CHOOSE A FUNCTION" in b or "CHOOSE A FUNCTION" in " ".join(st["rows"].values()):
                break
            if "KEEP" in b.split() and "HEAD" in b:
                st = self.key("k", "portrait kept")
            elif "YES" in b.split() and "ICON" in b:
                st = self.key("y", "icon ok")
            elif "EXIT" in b.split():
                st = self.key("e", "icon page")
            else:
                raise SystemExit("after the name: %r" % b)
        return tries

    def add(self, names):
        for n in names:
            st = self.menu(self.st(), "ADD CHARACTER TO PARTY")
            st = self.pick(st, [n], "add")
            self.log("ADDED %s | %s" % (n, st["bottom"]))
            if "EXIT" in st["bottom"].split() and "CHOOSE A FUNCTION" not in st["bottom"]:
                st = self.key("e", "back to the menu")

    def roster(self, st):
        """[(row, name)] of the party list (rows 4-9) and the lit name."""
        lines, hl = self.lit(st, 4, 10)
        return [(r, t.split()[0]) for r, t in lines], (hl.split()[0] if hl else None)

    def modify_con(self, name, con, hp_bonus=0):
        st = self.st()
        names, hl = self.roster(st)
        order = [n for _, n in names]
        if name not in order:
            raise SystemExit("modify: %s not in the party (%s)" % (name, order))
        for _ in range(len(order) + 1):
            if hl == name:
                break
            k = "home" if hl in order and order.index(hl) > order.index(name) else "end"
            st = self.key(k, "roster to %s" % name)
            _, hl = self.roster(st)
        if hl != name:
            raise SystemExit("modify: could not light %s" % name)
        st = self.menu(st, "MODIFY CHARACTER")
        if "MODIFY CHARACTER" not in st["bottom"] or name not in st["rows"][1]:
            raise SystemExit("modify: not at %s's MODIFY page: %r" % (name, st["bottom"]))
        sc = scores(st["rows"])
        self.log("MODIFY %s before: CON %d HP %d" % (name, sc["CON"][0], sc["HP"][0]))
        for _ in range(4):
            st = self.key("down", "to CON")
        while scores(st["rows"])["CON"][0] < con:
            was = scores(st["rows"])["CON"][0]
            st = self.key("right", "CON up")
            if scores(st["rows"])["CON"][0] != was + 1:
                raise SystemExit("modify: Right did not raise CON (%d -> %d)" % (was, scores(st["rows"])["CON"][0]))
        if hp_bonus:
            for _ in range(2):
                st = self.key("down", "to HP")
            for _ in range(hp_bonus):
                was = scores(st["rows"])["HP"][0]
                st = self.key("right", "HP up")
                if scores(st["rows"])["HP"][0] != was + 1:
                    raise SystemExit("modify: Right did not raise HP (%d -> %d)" % (was, scores(st["rows"])["HP"][0]))
        sc = scores(st["rows"])
        self.log("MODIFY %s after: CON %d HP %d (kept)" % (name, sc["CON"][0], sc["HP"][0]))
        st = self.key("k", "keep")
        return st


    def modify_full(self, m, con=15):
        """Player 70 (--modify): STR 18/00 for the human fighter, CON to 15, HP to the first level's top."""
        import marker
        name = m["name"]
        st = self.st()
        names, hl = self.roster(st)
        order = [n for _, n in names]
        if name not in order:
            raise SystemExit("modify: %s not in the party (%s)" % (name, order))
        for _ in range(len(order) + 1):
            if hl == name:
                break
            k = "home" if hl in order and order.index(hl) > order.index(name) else "end"
            st = self.key(k, "roster to %s" % name)
            _, hl = self.roster(st)
        if hl != name:
            raise SystemExit("modify: could not light %s" % name)
        st = self.menu(st, "MODIFY CHARACTER")
        if "MODIFY CHARACTER" not in st["bottom"] or name not in st["rows"][1]:
            raise SystemExit("modify: not at %s's MODIFY page: %r" % (name, st["bottom"]))
        sc = scores(st["rows"])
        self.log("MODIFY %s before: %s" % (name, " ".join("%s %d%s" % (k, v[0], "/%02d" % (v[1] % 100) if v[1] else "")
                                                           for k, v in sc.items())))
        row = 0      # 0 STR, 1 INT, 2 WIS, 3 DEX, 4 CON, 5 CHA, 6 HP

        def to(r):
            nonlocal st, row
            while row < r:
                st = self.key("down", "to row %d" % (row + 1))
                row += 1

        def up(what, done, limit):
            nonlocal st
            for _ in range(limit):
                if done(scores(st["rows"])[what]):
                    return
                was = scores(st["rows"])[what]
                st = self.key("right", "%s up (%s)" % (what, was))
                if scores(st["rows"])[what] == was:
                    raise SystemExit("modify: Right did not change %s %s (%s)" % (name, what, was))
            if not done(scores(st["rows"])[what]):
                raise SystemExit("modify: %s %s short after %d Rights: %s" % (name, what, limit,
                                                                            scores(st["rows"])[what]))
        if m["race"] == "HUMAN" and m["class"] == "FIGHTER":
            up("STR", lambda v: v == (18, 100), 120)
        to(4)
        up("CON", lambda v: v[0] >= con, 10)
        n = scores(st["rows"])["CON"][0]
        levels = {c: 1 for c in m["class"].split("/")}
        top = marker.max_hp1({"levels": levels, "con": n})
        to(6)
        up("HP", lambda v: v[0] >= top, 20)
        sc = scores(st["rows"])
        self.log("MODIFY %s after: %s (the top %d; kept)" % (name, " ".join(
            "%s %d%s" % (k, v[0], "/%02d" % (v[1] % 100) if v[1] else "") for k, v in sc.items()), top))
        st = self.key("k", "keep")
        return st


def main():
    a = [x for x in sys.argv[1:] if not x.startswith("--")]
    opts = dict(x[2:].split("=", 1) if "=" in x else (x[2:], "1") for x in sys.argv[1:] if x.startswith("--"))
    run, pf = a[0], a[1]
    party = parse(pf)
    c = Creator(run)
    c.log("CREATE run %s party %s (%s)" % (run, pf, ", ".join(m["name"] for m in party)))
    if "attach" not in opts:
        orig.start()
        t = time.monotonic()
        while True:
            try:
                mem = orig.Mem()
                break
            except (RuntimeError, SystemExit):
                if time.monotonic() - t > 30:
                    raise
                time.sleep(0.05)
        import hooks
        hooks.install(mem)
    c.g = game.Game(log=c.log)
    st = c.st()
    if screens.classify(st)["kind"] == "title":
        if "seed" in opts:
            c.g.mem.set_seed(int(opts["seed"], 16))
            c.log("SEED set %s at the title" % opts["seed"])
        st = c.key("enter", "title")
    elif "seed" in opts:
        c.g.mem.set_seed(int(opts["seed"], 16))
        c.log("SEED set %s" % opts["seed"])
    total = 0
    for m in party:
        if m.get("skip"):
            continue
        total += c.create(m)
    c.add([m["name"] for m in party])
    if "modify" in opts:
        for m in party:
            c.modify_full(m)
    elif "con" in opts:
        for m in party:
            if c.cons.get(m["name"], 99) < int(opts["con"]):
                c.modify_con(m["name"], int(opts["con"]), int(opts.get("hp-bonus", 0)))
    if "begin" in opts:
        c.key("b", "BEGIN ADVENTURING")
    c.log("END created %d, %d rolls in all" % (len(party), total))


if __name__ == "__main__":
    main()
