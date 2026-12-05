#!/usr/bin/env python3
"""The arena / fight school's runner (Combat Chat 85; Jeremy 2026-12-01 20:30). Lab only: changes nothing in play.

  arena.py run <scenario.json> [--seeds S] [--jobs N] [--out DIR] [--keep] [--checkout DIR]
  arena.py report <out dir>              the summary again from a run's folder
  arena.py check <scenario.json>         the scenario's checks only (fields, files, the trust list)

A scenario (format "gbr-arena-scenario/1", README.md here) names a party (a save), a fight (staged: monster records
and counts at a start distance; or script: the keys that walk into an area's own fight) and who decides (QUICK, or a
plan file in scripts/dev/plan_fight.gd's format), then runs it in ours, headless, once per seed with the original's
dice (tpseed=), and writes into the out folder:
  results.jsonl   one line a seed: outcome, rounds, hp, lost, down, dead, spells and items spent, per-fight lines
  turns.jsonl     one line a party member's turn, the shared turn format (tools/original_player/turnreport.py's,
                  source "arena")
  summary.txt     the table, the pass marks and the scenario's trust line
  logs/           each seed's game log and arena log (gbr-arena-log/1, scripts/combat/arena_watch.gd)
"""
import argparse, glob, json, os, re, shutil, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor

HOME = os.path.expanduser("~")
HERE = os.path.dirname(os.path.abspath(__file__))
GODOT = os.environ.get("ARENA_GODOT", HOME + "/gbr/checks/bin/godot")
GAME_DIRS = {"poolrad": HOME + "/gbr/checks/data/game", "curse": HOME + "/gbr/checks/data/game-curse"}
# ours' start cfg a game (as a differential check's ours.cfg: without one ours waits at its first screen); Curse's from
# sealed check 685 (Combat Chat 91: the arena's first Curse fight, Mogion's altar)
CFGS = {"poolrad": HOME + "/gbr/checks/data/38/ours.cfg", "curse": HOME + "/gbr/checks/data/685/ours.cfg"}
CFG = os.environ.get("ARENA_CFG")
GBR_GAMES = {"poolrad": "pool", "curse": "curse"}    # ours' GBR_GAME (as diffcheck.sh's: Curse reads content/curse)
QOL_OFF = ["rememorize", "fix", "magic_menu", "aim_skips_party", "start_memorized", "quick_bandages", "smart_quick",
           "smart_monsters"]
STATUS = ["OKAY", "ANIMATED", "TEMP GONE", "RUNNING", "UNCONSCIOUS", "DYING", "DEAD", "STONED", "GONE"]
DOWN = {4, 5, 6, 7, 8}       # unconscious, dying, dead, stoned, gone
DEAD = {6, 7, 8}


def die(msg):
    sys.exit("arena: " + msg)


def load_scenario(path):
    sc = json.load(open(path))
    base = os.path.dirname(os.path.abspath(path))
    if sc.get("format") != "gbr-arena-scenario/1":
        die("%s: format must be gbr-arena-scenario/1" % path)
    for k in ("name", "game", "party", "fight"):
        if k not in sc:
            die("%s: no %s" % (path, k))
    rel = lambda p: p if os.path.isabs(os.path.expanduser(p)) else os.path.join(base, p)
    sc["party"]["save"] = os.path.expanduser(rel(sc["party"]["save"]))
    if not os.path.isdir(sc["party"]["save"]):
        die("party save folder not found: " + sc["party"]["save"])
    ctl = sc.setdefault("control", {"quick": True, "magic": True})
    if ctl.get("plan"):
        ctl["plan"] = os.path.expanduser(rel(ctl["plan"]))
        if not os.path.isfile(ctl["plan"]):
            die("plan not found: " + ctl["plan"])
    if ctl.get("policy"):     # a policy file answers the turns instead of the doctrine (ask.py --policy)
        ctl["policy"] = os.path.expanduser(rel(ctl["policy"]))
        if not os.path.isfile(ctl["policy"]):
            die("policy not found: " + ctl["policy"])
    kind = sc["fight"].get("kind")
    if kind not in ("staged", "script"):
        die("fight.kind must be staged or script")
    if kind == "staged" and not sc["fight"].get("foes"):
        die("a staged fight needs foes")
    if kind == "script" and not (ctl.get("plan") or ctl.get("ask")):
        die("a script fight needs control.plan or control.ask (a plan with only `waves <n>` plays every turn on QUICK)")
    sc["_path"] = os.path.abspath(path)
    return sc


def trust(sc):
    """(trusted, lines): a scenario is trusted only when every mechanic it relies on is checked against the original
    (Jeremy, Decisions 2026-12-01 20:50)."""
    rel = sc.get("relies_on", [])
    lines = []
    for r in rel:
        lines.append("  %s %s%s" % ("checked  " if r.get("checked") else "UNCHECKED", r.get("mechanic", "?"),
                                    " (" + r["where"] + ")" if r.get("where") else ""))
    ok = bool(rel) and all(r.get("checked") for r in rel)
    return ok, lines


def seeds_of(spec):
    if spec.startswith("n:"):
        a = spec.split(":")
        cnt = int(a[1])
        first = int(a[2], 16) if len(a) > 2 else 0x50010001
        return ["%08x" % (first + i) for i in range(cnt)]
    return spec.split()


def save_files(src, slot):
    """The save's files renamed to slot G (ours' load=G), as tools/lab/planfight.sh wants them."""
    out = []
    for f in sorted(os.listdir(src)):
        m = re.fullmatch(r"(CHRDAT|SAVGAM)([A-J])(.*)", f, re.I)
        if not m:
            continue
        if slot and m.group(2).upper() != slot.upper():
            continue
        out.append((os.path.join(src, f), m.group(1).upper() + "G" + m.group(3).upper()))
    return out


def keys_for(sc, seed, log, plan):
    fight, ctl = sc["fight"], sc["control"]
    k = ["load=G", "wait", "tpseed=" + seed, "arena=" + log]
    if plan:
        k.append("planprep=" + plan)
    if fight["kind"] == "staged":
        # a staged fight may walk first (Combat Chat 86): the foes are placed around the square it stands on
        k += [x for x in fight.get("prelude", "").split(",") if x]
        rows = ";".join("%dx%d" % (int(f["mon"]), int(f.get("count", 1))) for f in fight["foes"])
        k += ["b", "stage=" + rows]
        if "distance" in fight:
            k.append("stagedist=%d" % int(fight["distance"]))
        k.append("f")
    else:
        k += [x for x in fight.get("prelude", "").split(",") if x]
    if plan:
        k += ["planfight=" + plan, "wait", "wait"]
    else:
        k.append("quickall")
        if ctl.get("magic", True):
            k.append("magic")
        # fightend stops at CONTINUE BATTLE? (every foe down, not all dead): answered by control.continue (default
        # NO, as plan_fight's), then to the end; the waits let the recorder see the result before the replay quits.
        ans = "y" if str(ctl.get("continue", "no")).lower() == "yes" else "n"
        k += ["fightend", ans, "wait", "fightend", "outcome", "wait", "wait"]
    return ",".join(k)


def prepare(checkout, work):
    proj = os.path.join(work, "proj")
    os.makedirs(os.path.join(proj, "tools"))
    for x in ("project.godot", "icon.svg"):
        shutil.copy(os.path.join(checkout, x), proj)
    for d in ("scenes", "scripts", "content"):
        if os.path.isdir(os.path.join(checkout, d)):
            shutil.copytree(os.path.join(checkout, d), os.path.join(proj, d))
    for g in glob.glob(os.path.join(checkout, "tools", "*.gd")):
        shutil.copy(g, os.path.join(proj, "tools"))
    env = dict(os.environ, XDG_DATA_HOME=os.path.join(work, "xdg"))
    subprocess.run(["timeout", "300", GODOT, "--headless", "--path", ".", "--import"], cwd=proj, env=env,
                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    return proj


def ready_item(game, who, what):
    """party.ready (Combat Chat 91): ready a member's item in the copied save, as the player does at the door (the
    Curse door save's wands were not readied, and USE takes a readied item): the item record's byte 52 set to 1 in
    the member's item file (.SWG in Curse, .ITM in Pool; 63-byte records, the name text in the first 42 bytes)."""
    for sav in glob.glob(os.path.join(game, "CHRDATG*.SAV")):
        d = open(sav, "rb").read()
        if d[1:1 + d[0]].decode("latin1").strip().upper() != who.upper():
            continue
        for ext in (".SWG", ".ITM"):
            itm = sav[:-4] + ext
            if not os.path.exists(itm):
                continue
            b = bytearray(open(itm, "rb").read())
            for o in range(0, len(b) - 62, 63):
                if what.upper() in b[o:o + 42].decode("latin1").upper():
                    b[o + 52] = 1
                    open(itm, "wb").write(bytes(b))
                    return
    die("party.ready: no %s with %s in the save" % (who, what))


def run_one(sc, proj, work, outdir, seed, tmo):
    w = os.path.join(work, "w_" + seed)
    ud = os.path.join(w, "xdg", "godot", "app_userdata", "Gold Box Reforged")
    os.makedirs(ud)
    with open(os.path.join(ud, "settings.cfg"), "w") as f:
        f.write("[qol]\n\n" + "".join("%s=false\n" % q for q in QOL_OFF))
    game = os.path.join(w, "game")
    shutil.copytree(sc.get("game_dir") or GAME_DIRS[sc["game"]], game, symlinks=False)
    for f in glob.glob(os.path.join(game, "CHRDATG*")) + glob.glob(os.path.join(game, "SAVGAMG.*")):
        os.remove(f)
    for src, name in save_files(sc["party"]["save"], sc["party"].get("slot")):
        if name.startswith("SAVGAM"):   # the character files' names inside it follow the slot (main's c50/slot.py)
            d = open(src, "rb").read()
            m = re.search(rb"CHRDAT([A-J])", d)
            if m:
                d = d.replace(b"CHRDAT" + m.group(1), b"CHRDATG")
            open(os.path.join(game, name), "wb").write(d)
        else:
            shutil.copy(src, os.path.join(game, name))
    for who, what in sc["party"].get("ready", []):
        ready_item(game, who, what)
    shutil.copy(CFG or CFGS[sc["game"]], os.path.join(w, "ours.cfg"))
    alog = os.path.join(outdir, "logs", seed + ".arena.jsonl")
    glog = os.path.join(outdir, "logs", seed + ".log")
    plan = sc["control"].get("plan")
    asker = None
    if sc["control"].get("ask"):
        # the interactive mode answered by the doctrine (ask.py): a plan of only `ask <dir>`, the waves and CONTINUE
        ad = os.path.join(outdir, "ask", seed)
        os.makedirs(ad, exist_ok=True)
        plan = os.path.join(w, "ask.plan")
        with open(plan, "w") as f:
            f.write("ask %s %d\nwaves %d\ncontinue %s\n" % (ad, int(sc["control"].get("ask_wait", 120)),
                    int(sc["fight"].get("waves", 1)), sc["control"].get("continue", "no")))
            if sc["control"].get("magic"):
                f.write("magic on\n")
        if sc["control"].get("fixed"):     # fixed orders for some turns, the doctrine for the rest (ask.py)
            with open(os.path.join(ad, "fixed.orders"), "w") as f:
                f.write("\n".join(sc["control"]["fixed"]) + "\n")
        if sc["control"].get("reserve"):   # spells held back in some waves (ask.py's reserved)
            with open(os.path.join(ad, "reserve.json"), "w") as f:
                json.dump(sc["control"]["reserve"], f)
        if sc["control"].get("state"):     # the doctrine's state keys per wave, e.g. {"1": {"trolls_ahead": true}}
            with open(os.path.join(ad, "state.json"), "w") as f:
                json.dump(sc["control"]["state"], f)
        if sc["control"]["ask"] == "doctrine":
            pol = ["--policy", sc["control"]["policy"]] if sc["control"].get("policy") else []
            asker = subprocess.Popen([sys.executable, os.path.join(HERE, "ask.py"), ad, "--quit-after", str(tmo)] + pol)
    keys = keys_for(sc, seed, alog, plan)
    env = dict(os.environ, XDG_DATA_HOME=os.path.join(w, "xdg"), GBR_GAME=GBR_GAMES[sc["game"]])
    cap = int(sc.get("max_rounds", 100))
    stalled = False
    with open(glog, "w") as out:
        p = subprocess.Popen(["timeout", str(tmo), GODOT, "--headless", "--path", proj, "--", "--game-path=" + game,
                              "--save=" + os.path.join(w, "ours.cfg"), "--fast", "--seed=1", "--keys=" + keys],
                             stdout=out, stderr=subprocess.STDOUT, env=env, start_new_session=True)
        while p.poll() is None:
            try:
                p.wait(timeout=3)
            except subprocess.TimeoutExpired:
                pass
            if _last_round(alog) > cap:      # a fight that never ends (foes cornered in panic, the party guarding)
                stalled = True
                try:
                    os.killpg(p.pid, 15)
                except ProcessLookupError:      # it ended between the poll and the kill (Combat Chat 96)
                    pass
                p.wait()
    if asker is not None:
        asker.terminate()
        asker.wait()
    if stalled:
        with open(alog, "a") as f:
            f.write(json.dumps({"t": "stalled", "max_rounds": cap}) + "\n")
    shutil.rmtree(w, ignore_errors=True)
    return seed


def _last_round(path):
    """The round of the arena log's last line (0 if none): read from its tail."""
    try:
        with open(path, "rb") as f:
            f.seek(0, 2)
            f.seek(max(0, f.tell() - 4096))
            tail = f.read().decode("utf-8", "replace").splitlines()
        for line in reversed(tail):
            m = re.search(r'"round":\s*(\d+)', line)
            if m:
                return int(m.group(1))
    except OSError:
        pass
    return 0


def read_log(path):
    rows = []
    if os.path.exists(path):
        for line in open(path, errors="replace"):
            try:
                rows.append(json.loads(line))
            except ValueError:
                pass
    return rows


def spent(before, after):
    """{member: {spell or item: n}} of what the start's party has and the last fight's end hasn't."""
    out = {}
    aft = {m["name"]: m for m in after}
    for m in before:
        a = aft.get(m["name"])
        if a is None:
            continue
        for kind in ("spells", "items"):
            for k, n in m[kind].items():
                d = n - a[kind].get(k, 0)
                if d > 0:
                    out.setdefault(m["name"], {})[k] = d
    return out


def result_of(sc, seed, rows):
    start = next((r for r in rows if r["t"] == "start"), None)
    ends = [r for r in rows if r["t"] == "end"]
    fights = [r for r in rows if r["t"] == "fight"]
    waves = int(sc["fight"].get("waves", 1))
    res = {"scenario": sc["name"], "seed": seed, "fights": len(fights), "waves": waves}
    if start is None or not (ends or any(r["t"] == "stalled" for r in rows)):
        res["outcome"] = "none"     # no fight recorded, or the replay ended before the fight did (see the log)
        return res
    if any(r["t"] == "stalled" for r in rows):
        ends = ends + [{"fight": len(fights), "outcome": "stalled",
                        "rounds": max((r["round"] for r in rows if r["t"] == "turn" and r["fight"] == len(fights)), default=0),
                        "party": ends[-1]["party"] if ends else start["party"]}]
    last = ends[-1]
    won_all = len(ends) >= waves and all(e["outcome"] == "won" for e in ends[:waves])
    res["outcome"] = "won" if won_all else (last["outcome"] if last["outcome"] != "won" else "short")
    res["rounds"] = sum(e["rounds"] for e in ends)
    names = [m["name"] for m in start["party"]]
    endp = {m["name"]: m for m in last["party"]}
    hp0 = sum(m["hp"] for m in start["party"])
    hp1 = sum(endp[n]["hp"] if n in endp else 0 for n in names)
    res["hp"] = [hp0, hp1]
    res["lost"] = hp0 - hp1
    res["down"] = [n for n in names if n in endp and endp[n]["status"] in DOWN - DEAD]
    res["dead"] = [n for n in names if n in endp and endp[n]["status"] in DEAD]
    fell = set()
    for r in rows:      # who fell at any time (a member cured or raised later still counts)
        if r["t"] in ("turn", "end"):
            for f in r["figs"]:
                if f[6] == 0 and (f[7] or f[3] in DOWN):
                    fell.add(f[1])
    res["fell"] = sorted(fell)
    res["spent"] = spent(start["party"], last["party"])
    res["per_fight"] = [{"fight": e["fight"], "outcome": e["outcome"], "rounds": e["rounds"]} for e in ends]
    # the foes each fight placed (Combat Chat 86: a staged fight at a cramped square places fewer than it asks)
    res["placed"] = []
    for fr in fights:
        cnt = {}
        for f in fr["figs"]:
            if f[6] != 0:
                cnt[f[1]] = cnt.get(f[1], 0) + 1
        res["placed"].append(cnt)
    # Where the original stops and ours goes on (docs/original-bugs.md): a run past one is one the original never plays
    crash = [r["text"] for r in rows if r["t"] == "msg" and r["text"].endswith("FALLS DEAD")]
    if crash:
        res["original_crashes"] = "%s (original-bugs.md 23: Runtime error 204)" % crash[0]
        # The Lead (2026-12-02 05:16): a run that leaves a risen boar standing when its fight-on rounds end is a LOSS in
        # the drills (the original crashes there), so a player learns to finish risen boars
        if sc.get("crash_is_loss", True):
            res["ours_outcome"] = res["outcome"]
            res["outcome"] = "lost"
            res["lost_by"] = "the original's crash"
    return res


ACTIONS = (("CASTS", "cast"), ("SPELL:", "cast"), ("BEGINS CASTING", "cast"), ("USES", "use"), ("DRINKS", "use"),
           ("BANDAGES", "bandage"), ("TURNS", "turn"), ("GUARDING", "guard"), ("ATTACKS", "attack"), ("HITS", "attack"),
           ("MISSES", "attack"), ("FIRES", "attack"), ("THROWS", "attack"))


def turns_of(sc, seed, rows):
    """The shared turn format, one line a party member's turn: dealt = the foes' HP lost from his turn to the next
    turn of anyone on his side or the round's end; taken = his HP lost from this turn to his next."""
    out = []
    turns = [r for r in rows if r["t"] == "turn"]
    msgs = [r for r in rows if r["t"] == "msg"]
    for i, t in enumerate(turns):
        if t["team"] != 0:
            continue
        me = next((f for f in t["figs"] if f[1] == t["who"] and f[6] == 0), None)
        nxt = turns[i + 1] if i + 1 < len(turns) else None
        foes_hp = lambda figs: sum(max(f[2], 0) for f in figs if f[6] != 0)
        dealt = foes_hp(t["figs"]) - foes_hp(nxt["figs"]) if nxt and nxt["fight"] == t["fight"] else None
        later = next((u for u in turns[i + 1:] if u["who"] == t["who"] and u["team"] == 0 and u["fight"] == t["fight"]), None)
        taken = None
        if later and me:
            m2 = next((f for f in later["figs"] if f[1] == t["who"] and f[6] == 0), None)
            taken = me[2] - m2[2] if m2 else None
        texts = [m["text"] for m in msgs if m["fight"] == t["fight"] and m["round"] == t["round"] and m["who"] == t["who"]]
        action, spell = "other", None
        for a, k in ACTIONS:
            hit = next((x for x in texts if a in x), None)
            if hit:
                action = k
                if k == "cast":
                    s = next((re.search(r"SPELL:\s*(.+)$", x) for x in texts if "SPELL:" in x), None)
                    spell = s.group(1).strip() if s else None
                break
        out.append({"game": sc["game"], "source": "arena", "run": "%s_%s" % (sc["name"], seed), "fight": t["fight"],
                    "round": t["round"], "member": t["who"], "action": action, "spell": spell, "targets": [],
                    "dealt": dealt, "taken": taken, "hp": [me[2] if me else None, None], "why": " / ".join(texts[:3]),
                    "gate": "", "foes_up": sum(1 for f in t["figs"] if f[6] != 0 and not f[7]),
                    "party_up": sum(1 for f in t["figs"] if f[6] == 0 and not f[7])})
    return out


def summary(sc, results):
    n = len(results)
    won = [r for r in results if r["outcome"] == "won"]
    mean = lambda xs: sum(xs) / len(xs) if xs else 0.0
    lines = ["arena: %s (%s, %s fight, control %s)" % (sc["name"], sc["game"], sc["fight"]["kind"],
                                                        "plan " + os.path.basename(sc["control"]["plan"]) if sc["control"].get("plan") else
                                                        ("ask: " + sc["control"]["ask"]) if sc["control"].get("ask") else "QUICK"),
             "runs %d, won %d (%.0f%%), rounds %.1f, HP lost %.1f (wins %.1f)" % (
                 n, len(won), 100.0 * len(won) / n if n else 0, mean([r.get("rounds", 0) for r in results]),
                 mean([r.get("lost", 0) for r in results]), mean([r.get("lost", 0) for r in won]))]
    fell = {}
    for r in results:
        for x in r.get("fell", []):
            fell[x] = fell.get(x, 0) + 1
    lines.append("fell (runs): " + (", ".join("%s %d" % kv for kv in sorted(fell.items(), key=lambda kv: -kv[1])) or "none"))
    outc = {}
    for r in results:
        outc[r["outcome"]] = outc.get(r["outcome"], 0) + 1
    lines.append("outcomes: " + ", ".join("%s %d" % kv for kv in sorted(outc.items())))
    if sc["fight"]["kind"] == "staged" and results:
        asked = sum(int(f.get("count", 1)) for f in sc["fight"]["foes"])
        got = [sum(r["placed"][0].values()) for r in results if r.get("placed")]
        if got and min(got) < asked:
            lines.append("PLACED FEWER FOES than asked (%d): %d-%d (the square's room: a staged fight places by the "
                         "game's rules around the save's square)" % (asked, min(got), max(got)))
    nc = sum(1 for r in results if r.get("original_crashes"))
    if nc:
        lines.append("ORIGINAL WOULD CRASH in %d run(s) (a risen wild boar FALLS DEAD: docs/original-bugs.md 23)%s" % (
            nc, ": counted LOST" if sc.get("crash_is_loss", True) else ""))
    p = sc.get("pass", {})
    if p:
        ok = True
        rate = len(won) / n if n else 0
        checks = []
        if "win_rate" in p:
            checks.append(("win rate %.2f >= %.2f" % (rate, p["win_rate"]), rate >= p["win_rate"]))
        if "max_mean_hp_lost" in p:
            v = mean([r.get("lost", 0) for r in won]) if won else 1e9
            checks.append(("mean HP lost in wins %.1f <= %d" % (v, p["max_mean_hp_lost"]), v <= p["max_mean_hp_lost"]))
        if "max_fell" in p:
            v = mean([len(r.get("fell", [])) for r in won]) if won else 1e9
            checks.append(("mean members fallen in wins %.2f <= %s" % (v, p["max_fell"]), v <= p["max_fell"]))
        for txt, good in checks:
            ok = ok and good
            lines.append("  %s %s" % ("pass" if good else "FAIL", txt))
        lines.append("PASS MARK: " + ("met" if ok else "NOT MET"))
    t, tl = trust(sc)
    lines.append("TRUST: " + ("trusted (every mechanic it relies on is checked against the original)" if t else
                              "UNTRUSTED until every mechanic below is checked in DOSBox (docs/combat-tests.md, docs/known-differences.md)"))
    lines += tl
    return "\n".join(lines)


def cmd_run(a):
    sc = load_scenario(a.scenario)
    checkout = os.path.abspath(a.checkout)
    out = os.path.abspath(a.out or os.path.join("arena_out", sc["name"]))
    os.makedirs(os.path.join(out, "logs"), exist_ok=True)
    with open(os.path.join(out, "scenario.json"), "w") as f:     # with its paths resolved, for `report`
        json.dump({k: v for k, v in sc.items() if k != "_path"}, f, indent=1)
    seeds = seeds_of(a.seeds or sc.get("seeds", "n:10"))
    work = tempfile.mkdtemp(prefix="arena.")
    try:
        proj = prepare(checkout, work)
        tmo = int(sc.get("timeout", 900))
        with ThreadPoolExecutor(max_workers=a.jobs) as ex:
            for s in ex.map(lambda s: run_one(sc, proj, work, out, s, tmo), seeds):
                print("arena: seed %s done" % s, flush=True)
    finally:
        if not a.keep:
            shutil.rmtree(work, ignore_errors=True)
    if not report(out, sc):
        sys.exit(3)


ORDER_RE = re.compile(r"PLANFIGHT \w \(round (\d+) ([A-Z][A-Z' ]*?): \S+ \d+ cast ([A-Z][A-Z' ]*?)(?: on [^)]*)?\)")
REFUSED_RE = re.compile(r"PLANFIGHT \w \((no (.+?) to cast: EXIT|(.+?) not reached on the page: EXIT)\)")
START_RE = re.compile(r"PLANFIGHT FIELD party (.+?) \(\d+, \d+\) HP \d+(?: spells (.*))?$")


def spell_guard(out):
    """Combat Chat 102 (Jeremy, the Lead's 21:23 (1): the arena's Curse casts fell to QUICK unseen in Combat 92-101): per
    set, the casts each member was ordered (by spell) and the casts made ("<NAME> CASTS A SPELL"); a run where an ordered
    spell the member held at the start was refused by the menu ("no X to cast", "not reached on the page": the driver's
    defect, not the fight's) fails the set. Returns (lines, failed)."""
    orders, made, bad = {}, {}, []
    for p in sorted(glob.glob(os.path.join(out, "logs", "*.log"))):
        seed = os.path.basename(p).split(".")[0]
        held, last = {}, None
        for line in open(p, errors="replace"):
            m = START_RE.search(line)
            if m:
                if m.group(1) not in held:
                    held[m.group(1)] = {re.sub(r" \(\d+\)$", "", x.strip()).upper()
                                        for x in (m.group(2) or "").split(",") if x.strip()}
                continue
            m = ORDER_RE.search(line)
            if m:
                last = (m.group(2), m.group(3).strip())
                k = "%s %s" % last
                orders[k] = orders.get(k, 0) + 1
                continue
            m = REFUSED_RE.search(line)
            if m and last:
                sp = (m.group(2) or m.group(3) or "").strip().upper()
                if sp in held.get(last[0], set()):
                    bad.append("%s %s %s" % (seed, last[0], sp))
                continue
            m = re.match(r"([A-Z][A-Z' ]*?) CASTS A SPELL", line)
            if m:
                made[m.group(1)] = made.get(m.group(1), 0) + 1
    lines = ["casts ordered (all runs): " + (", ".join("%s %d" % kv for kv in sorted(orders.items())) or "none"),
             "casts made (all runs, '<NAME> CASTS A SPELL'): " + (", ".join("%s %d" % kv for kv in sorted(made.items())) or "none")]
    if bad:
        lines.append("SPELL GUARD: FAILED: an ordered spell the member held was refused by the menu in %d order(s): %s"
                     % (len(bad), "; ".join(bad[:8])))
    else:
        lines.append("SPELL GUARD: ok (no ordered spell the member held was refused)")
    return lines, bool(bad)


def report(out, sc=None):
    sc = sc or load_scenario(os.path.join(out, "scenario.json"))
    results, turns = [], []
    for p in sorted(glob.glob(os.path.join(out, "logs", "*.arena.jsonl"))):
        seed = os.path.basename(p).split(".")[0]
        rows = read_log(p)
        results.append(result_of(sc, seed, rows))
        turns += turns_of(sc, seed, rows)
    with open(os.path.join(out, "results.jsonl"), "w") as f:
        for r in results:
            f.write(json.dumps(r) + "\n")
    with open(os.path.join(out, "turns.jsonl"), "w") as f:
        for t in turns:
            f.write(json.dumps(t) + "\n")
    s = summary(sc, results)
    gl, failed = spell_guard(out)
    s += "\n" + "\n".join(gl)
    open(os.path.join(out, "summary.txt"), "w").write(s + "\n")
    for r in results:
        print("%s %-6s rounds %-3s hp %s fell %s spent %s" % (r["seed"], r["outcome"], r.get("rounds", "-"),
                                                             r.get("hp", "-"), ",".join(r.get("fell", [])) or "-",
                                                             json.dumps(r.get("spent", {}))))
    print(s)
    return not failed


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sp = ap.add_subparsers(dest="cmd", required=True)
    r = sp.add_parser("run")
    r.add_argument("scenario")
    r.add_argument("--seeds")
    r.add_argument("--jobs", type=int, default=int(os.environ.get("ARENA_JOBS", 4)))
    r.add_argument("--out")
    r.add_argument("--keep", action="store_true")
    r.add_argument("--checkout", default=os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
    p = sp.add_parser("report")
    p.add_argument("out")
    c = sp.add_parser("check")
    c.add_argument("scenario")
    a = ap.parse_args()
    if a.cmd == "run":
        cmd_run(a)
    elif a.cmd == "report":
        report(os.path.abspath(a.out))
    else:
        sc = load_scenario(a.scenario)
        print("ok: %s; save files: %s" % (sc["name"], ", ".join(n for _, n in save_files(sc["party"]["save"], sc["party"].get("slot")))))
        print("\n".join([("TRUSTED" if trust(sc)[0] else "UNTRUSTED")] + trust(sc)[1]))


if __name__ == "__main__":
    main()
