"""The Player: plays the original from a save by plan, sending a key only when the original waits for one.

  player.py run <area plan> [--save=G] [--seed=hex] [--run=<id>]   boot, load, play the plan, summary
  player.py drive <area plan> [--run=<id>]                          the same on the running DOSBox

Every key goes to the log with the game state: key number, wait site, square, area, seed, screen line.
"""
import json, os, re, shutil, sys, time
import orig, hooks
import game as G
import screens
import tactics as T
import plans    # Player 32: the reload rule (plans.reload_rule) from the Player's methods

HERE = os.path.dirname(os.path.abspath(__file__))
SAVES = os.environ.get("OP_SAVES", os.path.join(orig.LAB, ".lab", "player", "saves"))
LOGS = os.path.join(orig.LAB, "logs")
REPO = os.path.abspath(os.path.join(HERE, "..", ".."))
GAME_VERSION = "GOG Pool of Radiance 1.3 (START.EXE md5 4c28d37e, GAME.OVR md5 2ac38b4b)" if orig.GAME_NAME == "pool" \
    else "GOG Curse of the Azure Bonds 1.3 (coabroot)"
DOSBOX_VERSION = "DOSBox Staging 0.83.0 (7b400), %s: svga_s3, core normal, cpu_cycles 15000, nosound" % orig.G["conf"]


class Stop(Exception):
    pass


class Player:
    def __init__(self, plan, run_id, log_path):
        self.plan = plan
        self.run = run_id
        self.logf = open(log_path, "a")
        self.g = G.Game(log=self.log)
        self.tactics = T.Tactics(self.log)     # Player 30: the tactical mode (`tactics on`)
        self.events = []          # (kind, text) for the summary
        self.t0 = time.monotonic()
        self.goal = 0
        self.last_progress = time.monotonic()
        self.fights = 0
        self.in_fight = False
        self.slot_sent = False
        self.shared = False
        self.take = {}            # Player 10: the TAKE policy's state (plans.py `_take`)
        self.same, self.last_sig = 0, None
        self.goal_key = 0
        self.prev_kind = None
        self.seen_kinds = set()
        self.saving = None        # the Checkpoint being saved
        self.snapped = set()      # snap answers done (plans.py)
        self.answer_counts = {}   # Player 19: counted answers given (plans.py `<choice>*<n>`)
        self.start_names = []     # the party's names at the first walking screen
        self.slot = os.environ.get("OP_SLOT", "H")   # the original's save slot for checkpoints (lab slots only)

    def save_step(self, scr):
        """Camp and save-slot screens: SAVE to the slot while a checkpoint is pending, else leave camp."""
        if scr["kind"] == "saveslot":
            self.slot_sent = True
            return self.slot.lower(), "checkpoint %s: slot %s" % (self.saving.name, self.slot)
        if self.saving is not None and not self.saving.done:
            if self.slot_sent:
                self.slot_sent = False
                self.saved()
                return "e", "checkpoint saved: leave camp"
            return "s", "checkpoint %s: SAVE" % self.saving.name
        return "e", "leave camp"

    # -- log ----------------------------------------------------------------------------------------------
    def log(self, *a):
        s = "%7.1f %s" % (time.monotonic() - self.t0, " ".join(str(x) for x in a))
        self.logf.write(s + "\n")
        self.logf.flush()
        if os.environ.get("OP_ECHO"):
            print(s, flush=True)

    def note(self, kind, text):
        self.events.append((kind, text))
        self.log("NOTE", kind, text)

    # -- state --------------------------------------------------------------------------------------------
    def on_band(self):
        """Player 10: on a wilderness band the view DS:0x49FA is 2-4 (6:25, 7:26, 8:27; 1 in a 3D area).
        Player 90, Curse: no bands mapped yet (its overland is a map screen, not Pool's bands): never."""
        if orig.GAME_NAME != "pool":
            return False
        return self.g.mem.u8(0x49FA) in (2, 3, 4)

    def where(self):
        x, y, f = self.g.mem.ds(G.POS, 3)
        if self.on_band():
            # Player 10 (lab, p1d/exit on 7:26): the band's square is ECL 0x49C3/0x49C4 (ours' OVERLAND_X/Y), x
            # counted from the band's left edge (the screen shows x + 13 on 7:26: 12,27 -> "25,27"); the 3D
            # square stays put, the facing DS:0x6AAF follows the last arrow.
            x, y = self.g.mem.ecl(0x49C3, 2)
        return x, y, "NESW"[(f // 2) & 3]

    def area(self):
        return self.g.area()

    def saved(self):
        """After the original wrote SAVGAM<slot>.DAT: copy it with its character files, add the index line."""
        cp = self.saving
        cp.done = True
        d = os.path.join(SAVES, self.run, cp.name)
        os.makedirs(d, exist_ok=True)
        # Player 3: only the character files this save wrote: an older save in the slot with a larger party leaves
        # its CHRDAT<slot>7.* behind (the original doesn't delete them), and statediff read them as party members.
        t0 = os.path.getmtime(os.path.join(orig.SAVES, "SAVGAM%s.DAT" % self.slot)) - 30
        for f in os.listdir(orig.SAVES):
            p = os.path.join(orig.SAVES, f)
            if f.upper() == "SAVGAM%s.DAT" % self.slot or (f.upper().startswith("CHRDAT%s" % self.slot)
                                                          and os.path.getmtime(p) >= t0):
                shutil.copy(p, d)
        x, y, f = self.where()
        a = self.area()
        line = index_line(self, cp.name, a, x, y, f, d)
        open(os.path.join(SAVES, "index.txt"), "a").write(line + "\n")
        self.note("checkpoint", line)
        try:      # Player 44 (Guide 12's step 1 (a)): the party ledger beside every checkpoint
            import ledger
            open(os.path.join(d, "LEDGER.txt"), "w").write(ledger.ledger(d))
            self.last_cp_dir = d       # Player 48: the door review's ledger
        except Exception as e:
            self.log("NOTE ledger not written: %s" % e)
        if "~w" not in cp.name:
            self.last_cp_name = cp.name     # Player 65: fightcheck's names count from the plan's checkpoints
        self.saving = None
        if plans.RELOAD_RULE:
            self.rule_base = plans.rule_state(self)    # Player 32: the reload rule counts from the last checkpoint

    def key(self, k, why):
        st = self.g.last
        sig = (k, tuple(st["rows"].values()))
        self.same = self.same + 1 if sig == self.last_sig else 0
        self.last_sig = sig
        # Player 18: a heal goal (heal, prepare, innwait, innheal, cure) of a badly hurt party takes rounds of casts,
        # memorizing and rests: 300 keys stopped two that were going well (p18a2, p18b5); OP_STUCK_KEYS for others.
        goal = self.plan.goals[min(self.goal, len(self.plan.goals) - 1)]
        limit = int(os.environ.get("OP_STUCK_KEYS", "300"))
        if type(goal).__name__ == "Heal":
            limit *= 4
        if self.g.nkeys - self.goal_key > limit:
            raise Stop("stuck: no goal done in %d keys (goal: %s)" % (limit, goal))
        if self.same >= 20:
            raise Stop("loop: %r sent 20 times on an unchanged screen (%s)" % (k, st["bottom"] or why))
        x, y, f = self.where()
        self.log("KEY #%d %-6s | %s:%d %d,%d %s | seed %08x | %s %s | %s | %s" % (
            self.g.nkeys + 1, k, *self.area(), x, y, f, self.g.mem.seed(), st["wait"], st["site"],
            st["bottom"], why))
        self.g.press(k)

    # -- play ---------------------------------------------------------------------------------------------
    def step(self):
        """One decision: read the screen, send at most one key. Returns False when the plan is done."""
        st = self.g.settled()
        if st is None:
            raise Stop("no input wanted for 60 s (busy)")
        scr = screens.classify(st)
        st["kind"] = scr["kind"]
        # Player 70 (markers rule 2: piles proved by their text): the game's text box (rows 17-22) as it changes,
        # outside fights, so marker.py can find each pile's message in the logs
        if scr.get("text") and scr["text"] != getattr(self, "last_text", None) and not self.in_fight \
                and scr["kind"] not in ("combat",):
            self.log("TEXT", scr["text"])
        self.last_text = scr.get("text")
        if self.g.shortcut_note:       # Player 27: a shortcut win, in the summary's findings
            self.note("report", self.g.shortcut_note)
            self.g.shortcut_note = None
        if scr["kind"] == "combat" and self.prev_kind not in ("combat",):
            if not self.in_fight:
                self.fights += 1
                self.in_fight = True
                self.note("fight", "fight %d begins at %d,%d %s (seed %08x)" % ((self.fights,) + self.where() + (self.g.mem.seed(),)))
        elif scr["kind"] == "continue" and not self.in_fight and self.prev_kind != "continue":
            # Player 10: with every member already on QUICK the original shows no combat menu at all (the
            # goblins' second to fourth fights, p10f1): the fight is seen only at its CONTINUE BATTLE.
            self.fights += 1
            self.note("fight", "fight %d ended at %d,%d %s, all on QUICK (no menu seen)" % ((self.fights,) + self.where()))
        if not self.g.party_size and not self.in_fight and scr["kind"] not in ("combat", "walking"):
            # Player 95 (p95b2: Curse's overland has no walking screen; the size stayed unread and the tactics took the
            # first two hippogriffs for party members 7 and 8): the first screen before any fight reads it (the record
            # list holds only the party there)
            self.g.party_size = len(self.g.party())
            self.start_names = [m[0] for m in self.g.party()]
            self.log("NOTE party size %d read off the walking screen (%s)" % (self.g.party_size, scr["kind"]))
        if scr["kind"] in ("walking", "treasure", "continue"):   # Player 2: waves fought back to back
            if self.in_fight and os.environ.get("OP_FIGHTDEATH") == "1":
                # Player 43 (Plan 5's (c), decision 2026-11-20 10:22: a death in the finale's guards' fight is a
                # reload, not a march into Tyranthraxus short-handed; the guards, the vote and he come in one step,
                # with no walking screen between): a member dead at a fight's end stops the run as a reload
                ms = plans.members(self.g.mem)
                # (p43f1: the record list ran on into a guard's: only the party's own)
                own = set(getattr(self, "start_names", None) or [m[0] for m in self.g.party()])
                ms = [m for m in ms if m["name"] in own]
                self.note("fight", "fight %d over: %s" % (self.fights, ", ".join(
                    "%s %d/%d%s" % (m["name"], m["hp"], m["max"], "" if m["status"] < 5 else " status %d" % m["status"])
                    for m in ms)))
                dead = [m["name"] for m in ms if m["status"] >= 6]
                try:
                    import tactics as _t
                    boss = any("TYRAN" in f["name"].upper() for f in _t.figures(self.g.mem))
                except Exception:
                    boss = False
                if dead and boss:
                    # Player 45 (p45i3: Tyranthraxus fell to ARN's blow, BRAM and ELWEN dead in his fight, and the run
                    # stopped as a reload at the CONTINUE BATTLE before the script's win, 0x4ABA = 254): the death rule is
                    # for the guards' fight (Plan 5 (c)); in his fight a death ends the run as won (Player 29's rule)
                    self.note("fight", "fight %d: %s dead in Tyranthraxus' fight: no reload (Player 29's rule)" % (
                        self.fights, ", ".join(dead)))
                    dead = []
                    self.boss_down = True      # plans.reload_rule: no reload until the script writes the win
                if dead:
                    raise Stop("RELOAD: %s dead in fight %d (a death in the fight is a reload)" % (", ".join(dead),
                                                                                                    self.fights))
                down = [m["name"] for m in ms if m["hp"] <= 0 and m["status"] < 6]
                nd = int(os.environ.get("OP_DOWNRELOAD", "0") or 0)
                if nd and len(down) >= nd and not boss:
                    # Player 65 (reload as a tactic, Jeremy 2026-11-26 19:48; p65d1's fight 10 in the Slums: four of
                    # six at 0 HP, and the rests after it drew band after band): OP_DOWNRELOAD=<n>, a fight that ends
                    # with n or more members down is a reload, as a player reloads it
                    raise Stop("RELOAD: %s down in fight %d (OP_DOWNRELOAD=%d: reload as a tactic)" % (
                        ", ".join(down), self.fights, nd))
            self.in_fight = False
            self.g.magic_sent = False      # Player 15: OP_MAGIC: the next fight gets its Alt-M
            if self.g.control_sent:
                self.g.control_sent = False    # Player 30: the next fight gets its Space
                self.tactics.reset()
            if scr["kind"] == "walking":
                # Player 36 (p36n1: Princess Fatima joined as the seventh and the tactics took her for an enemy): the
                # party is read again at every walking screen (no monsters in the list there), an NPC who joins counts
                # (the count from ECL cell 0x6E3E, the party size Fatima's event compares with 8; the record list
                # can run on into a fight's leftovers)
                first = not self.g.party_size
                # Player 90: Curse's party count cell isn't mapped: the record list's length at the walking screen
                n = self.g.mem.ecl(0x6E3E)[0] if orig.GAME_NAME == "pool" else len(self.g.party())
                if first or not 1 <= n <= 8:
                    self.g.party_size = 0
                    self.g.party_size = len(self.g.party())
                if 1 <= n <= 8 and n != self.g.party_size:
                    self.log("NOTE party size %d -> %d (ECL 0x6E3E)" % (self.g.party_size, n))
                    self.g.party_size = n
                if first:
                    self.start_names = [m[0] for m in self.g.party()]   # Player 11: members lost show in the summary
        if scr["kind"] not in self.seen_kinds:
            self.seen_kinds.add(scr["kind"])
            shot = os.path.join(LOGS, "%s_screen_%s.png" % (self.run, scr["kind"]))
            st["im"].save(shot)
            self.log("NEW SCREEN", scr["kind"], shot)
        self.prev_kind = scr["kind"]
        if os.environ.get("OP_STOPAT") and scr["kind"] in os.environ["OP_STOPAT"].split(","):
            # Player 30: a probe stops at the first screen of a kind (DOSBox left running for k.py)
            raise Stop("OP_STOPAT: screen %s (%s)" % (scr["kind"], st["bottom"]))
        if scr["kind"] == "walking":
            if plans.RELOAD_RULE:
                plans.reload_rule(self)       # Player 32: Jeremy's reload rule (plans.py)
            k = self.autosearch()
            if k:
                self.key(k[0], k[1])
                return True
            if plans.BANDS["on"] and self.on_band():
                kw = plans.band_spokesman(self)      # Player 36: the band rule's spokesman, lit before the step
                if kw:
                    self.key(kw[0], kw[1])
                    return True
            else:
                plans.BANDS["lit_tries"] = 0
            return self.walk(st)
        if scr["kind"] == "wiped":
            self.note("loss", "the party was destroyed at %d,%d %s" % self.where())
            raise Stop("the party was destroyed (a loss: reload from the last checkpoint)")
        # Player 95 (p95b1: Curse's overland, a plan with no walking screen: its `tactics on` never ran and the party
        # fought on QUICK): the plan's settings at the head of its goals (no key, no walking screen needed) run now
        goals = self.plan.goals
        while self.goal < len(goals) and isinstance(goals[self.goal], plans.SETTINGS):
            goals[self.goal].next(self)
            self.log("GOAL done (a setting, off the walking screen):", goals[self.goal])
            self.goal += 1
        k, why = self.plan.answer(scr, st, self)
        if k is None and scr["kind"] == "hmenu" and self.tactics.on and getattr(self, "blank_polls", 0) < 10:
            # Player 39 (p39b1, p39b3: the throne room, a hasted member's blow, then a menu no rule took; the AIM was
            # on screen a moment later): an unanswered menu in a tactics fight is polled again (10 times, 0.3 s apart)
            self.blank_polls = getattr(self, "blank_polls", 0) + 1
            self.log("NOTE no rule for the menu %r: polled again (%d)" % (st["bottom"], self.blank_polls))
            time.sleep(0.3)
            return True
        self.blank_polls = 0
        if k is None:
            raise Stop("no rule for screen %s: %s (bottom %r)" % (scr["kind"], scr.get("text", st["bottom"]), st["bottom"]))
        for kk in (k if isinstance(k, list) else [k]):
            self.key(kk, why)
        return True

    def autosearch(self):
        """Player 70 (markers rule 4; Jeremy 2026-11-29 09:52): SEARCH on in every area the treasure chart marks (its
        hidden finds show only to a searching party: the scripts test 0x6DCA = 1; game.searching()). On the walking
        screen of such an area with the flag 0, press SEARCH (S). OP_AUTOSEARCH=0 turns it off. Three presses with no
        effect stop it."""
        if os.environ.get("OP_AUTOSEARCH", "1") == "0" or self.on_band():
            return None
        if not hasattr(self, "search_areas"):
            import marker as MK
            self.search_areas = set(MK.search_areas())
            self.search_tries = 0
        a = "%s:%d" % self.area()
        # Player 84 (the Lead 19:30: p84's runs walked 8:27 and the caves with SEARCH on from 2:20's autosearch, 1 in 20
        # a step for the caves' kobolds instead of 1 in 60, ECL8 block 13 0xB3AB): SEARCH turned on here goes off again
        # on the first walking screen of an area the chart doesn't mark (a plan's own `search on` is left alone)
        auto = getattr(self, "auto_search_area", None)
        if auto and a != auto and a not in self.search_areas:
            if self.g.searching() != 1:
                self.auto_search_area = None
                self.search_tries = 0
                return None
            self.search_tries += 1
            if self.search_tries > 3:
                if self.search_tries == 4:
                    self.note("report", "SEARCH off: 3 presses left 0x6DCA at %d in %s (given up)" % (
                        self.g.searching(), a))
                return None
            self.searching = False
            return "s", "SEARCH off (%s: left %s, the chart's SEARCH area)" % (a, auto)
        if a not in self.search_areas or self.g.searching() == 1:
            self.search_tries = 0
            return None
        if self.search_tries >= 3:
            if self.search_tries == 3:
                self.note("report", "SEARCH on: 3 presses left 0x6DCA at %d in %s (given up)" % (
                    self.g.searching(), a))
                self.search_tries += 1
            return None
        self.search_tries += 1
        self.searching = True
        self.auto_search_area = a
        return "s", "SEARCH on (%s: the treasure chart's hidden finds)" % a

    def walk(self, st):
        goals = self.plan.goals
        while self.goal < len(goals):
            gl = goals[self.goal]
            done, k, why = gl.next(self)
            if done:
                self.log("GOAL done:", gl)
                self.goal += 1
                self.goal_key = self.g.nkeys
                self.last_progress = time.monotonic()
                continue
            if k is None:
                return True
            self.key(k, why)
            return True
        return False


def index_line(p, event, a, x, y, f, path):
    """plans/player-lane.md: game, area, square, facing, event, story flags, party levels and HP, seed, position
    in the key list, run id."""
    m = p.g.mem
    if orig.GAME_NAME == "pool":
        fb = m.ecl(0x4A20, 0xE0)
        flags = " ".join("%04X=%d" % (0x4A20 + i, v) for i, v in enumerate(fb) if v)
    else:
        flags = "(not mapped for %s; script %d)" % (orig.GAME_NAME, m.u8(G.BLOCK))   # Player 90
    party = p.g.party()
    return orig.GAME_NAME + " %d:%d %d,%d %s | %s | flags %s | party %s | seed %08x | key %d | run %s | %s" % (
        a[0], a[1], x, y, f, event, flags, " ".join("%s L%s %d/%d" % pm for pm in party), m.seed(), p.g.nkeys,
        p.run, path)


def run(plan_path, save, seed, run_id, boot=True, after=None):
    import plans
    os.makedirs(LOGS, exist_ok=True)
    log_path = os.path.join(LOGS, "%s.log" % run_id)
    plan = plans.load(plan_path)
    if plan.marker:
        # Player 70 (Jeremy 2026-11-29 09:52: "the player can't just ignore the route"; poolrad-markers.md rule 1):
        # a plan naming its marker starts only from a save whose lineage passed the marker before it; an override only
        # by an `approved <who> <time>` line (the Lead's or Jeremy's, on the board)
        import marker as MK
        start = MK._start_of(run_id)
        sd = os.path.join(SAVES, "p2start", start) if start else ""
        ok, why = MK.gate(plan.marker, sd)
        with open(log_path, "a") as f:
            f.write("    0.0 GATE %s %s from %s: %s%s\n" % (plan.marker, "open" if ok else "REFUSED", start, why,
                    "; overridden: approved %s" % plan.approved if not ok and plan.approved else ""))
        if not ok and not plan.approved:
            with open(os.path.join(LOGS, "%s.summary.txt" % run_id), "w") as f:
                f.write("%s: refused by the gate: %s\n" % (run_id, why))
            raise SystemExit("GATE %s REFUSED: %s" % (plan.marker, why))
    if boot:
        G.boot(save)
    p = Player(plan, run_id, log_path)
    p.log("RUN", run_id, "plan", plan_path, "save", save, "seed", "%08x" % seed if seed is not None else None,
          "after", after)
    # Player 11: the log's times are CLOCK_MONOTONIC seconds since this start (WSL steps the wall clock); a film
    # records its own start on the same clock (lab p11/film.sh) to line its video up with the log exactly.
    p.log("CLOCK monotonic %.3f" % p.t0)
    if after:      # resumed by the watchdog from a checkpoint: its goals and the ones before it are done
        import plans
        names = [g.name for g in plan.goals if isinstance(g, plans.Checkpoint)]
        walk_i = None
        if "~w" in after:      # Player 65: a fightcheck checkpoint: resume at its walk (the plan line w<n>)
            after, _, rest = after.partition("~w")
            walk_i = int(rest.split("f")[0])
        p.last_cp_name = after
        # Player 66 (p66d2): a fight checkpoint taken before the plan's first checkpoint is named "start~w..."
        # (plans.py Walk): resume it from the plan's top, no checkpoint passed
        top = after == "start" and walk_i is not None and "start" not in names
        if after not in names and not top:
            raise SystemExit("no checkpoint %r in the plan" % after)
        while not top and not (isinstance(plan.goals[p.goal], plans.Checkpoint) and plan.goals[p.goal].name == after):
            # Player 57 (p57b2: resumed from e07 with `tactics on` before it, the party fought on QUICK): the plan's
            # setting lines before the checkpoint (no keys: tactics, advance, focus, scrolls, uses, prep, keyturns,
            # bands, lightloot, noshare, answerfrom) are applied again, in order
            g = plan.goals[p.goal]
            if type(g).__name__ in ("TacticsStep", "Advance", "Focus", "ScrollsStep", "UsesStep", "PrepStep",
                                    "KeyturnsStep", "BandsStep", "LightLoot", "NoShare", "AnswerFrom"):
                g.next(p)
            p.goal += 1
        # Player 17: the `sell` and `buy` visits before the checkpoint are done too (p17a3 sold again at the next shop)
        if not top:
            p.sell_visit, p.buy_visit = getattr(plan.goals[p.goal], "shops", (0, 0))
            p.buy_pending, p.buy_pages, p.buy_dir = None, 0, "n"
            p.goal += 1
        while walk_i is not None and p.goal < walk_i:
            g = plan.goals[p.goal]     # the lines between the checkpoint and the walk: settings again, the rest done
            if type(g).__name__ in ("TacticsStep", "Advance", "Focus", "ScrollsStep", "UsesStep", "PrepStep",
                                    "KeyturnsStep", "BandsStep", "LightLoot", "NoShare", "AnswerFrom"):
                g.next(p)
            p.goal += 1
        if walk_i is not None and type(plan.goals[p.goal]).__name__ not in ("Walk", "Wander"):
            raise SystemExit("--after: plan line %d is not a walk" % walk_i)
    p.log("VERSIONS", GAME_VERSION, "|", DOSBOX_VERSION)
    speed = int(os.environ.get("OP_SPEED", "0"))
    if orig.GAME_NAME == "pool":
        p.log("SPEED was %d, set %d (the game's own speed setting, DS:0x49E2 x 225 ms per message; no dice)" % (
            p.g.mem.u8(0x49E2), speed))
        p.g.mem.wds(0x49E2, bytes([speed]))
    else:
        p.log("SPEED left as the save has it (%s's setting not mapped yet)" % orig.GAME_NAME)
    if seed is not None:
        p.g.mem.set_seed(seed)
        p.log("SEED set %08x" % seed)
    reader = None
    if os.environ.get("OP_TRACE"):     # every dice draw with its caller (the lab's trace.py, this lab's DOSBox)
        import subprocess
        env = dict(os.environ, DISPLAY=orig.DISPLAY)
        subprocess.run([sys.executable, "trace.py", "install"], cwd=orig.LAB, env=env, check=True)
        reader = subprocess.Popen([sys.executable, "trace.py", "run", "36000"], cwd=orig.LAB, env=env,
                                  stdout=open(os.path.join(LOGS, "%s.trace.txt" % run_id), "w"),
                                  stderr=subprocess.STDOUT)
        time.sleep(1.5)
        p.log("TRACE reader started:", os.path.join(LOGS, "%s.trace.txt" % run_id))
    result = "done"
    try:
        while p.step():
            pass
    except Stop as e:
        result = "stopped: %s" % e
    except G.Timeout as e:
        result = "stopped: %s" % e
    if reader is not None:
        reader.terminate()
    if result != "done":
        try:
            shot = os.path.join(LOGS, "%s_stop.png" % run_id)
            G._lab.screen().save(shot)
            p.log("STOP SCREEN", shot)
        except Exception as e:
            p.log("no stop screen:", e)
    p.log("END", result)
    summary(p, result, plan_path, save, seed)
    return p, result


def summary(p, result, plan_path, save, seed):
    """The short numbered summary a chat reads instead of the log."""
    try:
        party = p.g.party()
        x, y, f = p.where()
        a = p.area()
        where = "%d:%d %d,%d %s" % (a + (x, y, f))
    except Exception as e:      # DOSBox gone
        party, where = [], "unknown (%s)" % e
    lines = [
        "Player run %s: %s" % (p.run, result),
        "1. Plan %s from save %s, seed %s; goals done %d of %d; ended at %s." % (
            os.path.basename(plan_path), save, "%08x" % seed if seed is not None else "as loaded", p.goal,
            len(p.plan.goals), where),
        "2. Keys sent: %d; fights: %d; time %.0f s." % (p.g.nkeys, p.fights, time.monotonic() - p.t0),
        "3. Party: %s%s." % (", ".join("%s L%s %d/%d" % m for m in party),
                            "; gone since the start: " + ", ".join(n for n in p.start_names
                                                                 if n not in [m[0] for m in party])
                            if party and set(p.start_names) - set(m[0] for m in party) else ""),
        "4. Checkpoints: %s." % ("; ".join(t.split(" | ")[1] + " (" + t.split(" | ")[0] + ")" for k, t in p.events
                                          if k == "checkpoint") or "none"),
        "5. Screens seen: %s; polls that were not waits: %s." % (", ".join(sorted(p.seen_kinds)),
                                                                ", ".join(sorted(p.g.unknown_sites)) or "none"),
        "6. Findings / reports for Jeremy: %s." % ("; ".join(t for k, t in p.events if k in ("finding", "report"))
                                                  or "none"),
        "7. Tool faults: %s." % ("none" if result == "done" else result),
        "8. Versions: %s | %s." % (GAME_VERSION, DOSBOX_VERSION),
    ]
    path = os.path.join(LOGS, "%s.summary.txt" % p.run)
    open(path, "w").write("\n".join(lines) + "\n")
    p.log("SUMMARY", path)


if __name__ == "__main__":
    a = dict(x[2:].split("=", 1) for x in sys.argv[3:] if x.startswith("--") and "=" in x)
    rid = a.get("run", time.strftime("r%m%d-%H%M%S"))
    seed = int(a["seed"], 16) if "seed" in a else None
    p, res = run(sys.argv[2], a.get("save", "G"), seed, rid, boot=sys.argv[1] == "run", after=a.get("after"))
    print(res)
