"""The running original as a game the Player can read and drive.

  state()  which input the original is waiting for (from the key-wait hook in memory), the screen's
           text rows (the game's own 8x8 font, exact), the party's square and facing, the clock.
  press(k) sends one key, only while the original waits for one, and waits until it has taken it.
"""
import os, re, struct, sys, time, json
import orig, hooks

sys.path.insert(0, orig.LAB)


class _Lazy:
    """The lab's keys.py (XTest sender) and lab.py (screen and font) open the X display when imported:
    import them only once this lab's Xvfb runs."""
    def __init__(self, name):
        self.name, self.mod = name, None

    def __getattr__(self, a):
        if self.mod is None:
            self.mod = __import__(self.name)
        return getattr(self.mod, a)


_keys = _Lazy("keys")
_lab = _Lazy("lab")

BLOCK = orig.G["block"]   # the current ECL block (Pool lab: 20 in the Slums -> 18 in Podol Plaza; README.md)
PARTY = orig.G["party"]   # the far pointer to the party's list (then the fight's monsters)
POS = orig.G["pos"]       # the party's square and facing (x, y, facing)
REC = orig.G["rec"]       # a figure's record: size and the offsets the tools read


_GEO = {}


def _geofile(block):
    """Player 90 (Curse): the GEO<n>.DAX holding a map block (Tilverton's 1 is in GEO2)."""
    if not _GEO:
        import dax
        for f in sorted(os.listdir(orig.GAME)):
            m = re.match(r"GEO(\d+)\.DAX$", f.upper())
            if m:
                for b in dax.read_dax(os.path.join(orig.GAME, f)):
                    _GEO[b] = int(m.group(1))
    return _GEO.get(block, 0)


def _backdrop(im):
    """Player 285 (Treasures): its menus and sheets sit on a red stone backdrop inside a brown frame, which lab.text's
    rule (any pixel brighter than 60) reads as ink: those pixels (green and blue under 40; or red > green > blue with
    blue under 110 and red under 200) go black. The text's colours (white, green, cyan, yellow, magenta) are kept."""
    im = im.convert("RGB").copy()
    px = im.load()
    for y in range(im.size[1]):
        for x in range(im.size[0]):
            r, g, b = px[x, y]
            if (g < 40 and b < 40) or (r > g > b and b < 110 and r < 200):
                px[x, y] = (0, 0, 0)
    return im


class Timeout(Exception):
    pass


class Stalemate(Timeout):
    """A fight that draws dice but in which no figure's hit points change for OP_STALE seconds (Player 2)."""


KINDS = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),
                               "waits.json" if orig.GAME_NAME == "pool" else "waits_%s.json" % orig.GAME_NAME)))


class Game:
    def __init__(self, log=None):
        self.mem = orig.Mem()
        hooks.install(self.mem)
        self.keys = hooks.Keys(self.mem)
        self.where = hooks.Locator(self.mem, orig.GAME, orig.IMG)
        self.log = log or (lambda *a: None)
        self.nkeys = 0
        self.last = None
        self.unknown_sites = set()
        # Player 15: OP_MAGIC=1: Alt-M once a fight, at its first computer turn (QUICK members cast only with MAGIC
        # ON, off at every fight's start: GAME.OVR 0xE457, Combat's combat_screen.gd toggle_magic); player.py clears
        # magic_sent when the fight is over
        self.auto_magic = os.environ.get("OP_MAGIC") == "1"
        self.magic_sent = False
        # Player 30: `tactics on`: Space at the fight's first poll hands the party's QUICK members back to the player
        # (GAME.OVR 0xBC26); player.py clears control_sent when the fight is over, as magic_sent
        self.take_control = False
        self.control_sent = False
        # Player 27: `shortcutwin <area> <x,y>` (Q27 (a), main's bot's logged shortcut win): ((area), (x, y)) armed by
        # the plan; at the first poll of the next fight there, every monster's HP and status are set to 0 / dead
        self.shortcut = None
        self.shortcut_note = None
        # Player 29: `shortcutwin <area> <x,y> <n>`: the next n fights there (5:7 3,8: the two guards, then
        # Tyranthraxus after the vote); re-armed once the last one's figures are gone from the list
        self.shortcut_more = 0
        self.shortcut_rearm = None
        self.shortcut_sig = None
        self.party_size = 0
        self.beat = time.monotonic()
        self.stale = None         # (the figures' hit points, since when) while dice are drawn
        self.stale_limit = float(os.environ.get("OP_STALE", "600"))

    # -- reading ------------------------------------------------------------------------------------------
    def wait_kind(self, dt=0.06):
        """('key', site) while GetKey waits, ('poll', site) while a loop keeps polling KeyPressed,
        ('busy', None) otherwise."""
        a = self.keys.read()
        if a["waiting"]:
            return "key", self.where(*a["caller"])
        time.sleep(dt)
        b = self.keys.read()
        if b["waiting"]:
            return "key", self.where(*b["caller"])
        if b["bioswait"] and a["bioswait"]:
            # Player 130: Silver Blades' text prompts (a name) wait in Crt's ReadKey, not GetKey: the site is its caller
            return "key", self.where(*b["bcaller"])
        if b["polls"] != a["polls"] and b["pcaller"] == a["pcaller"]:
            return "poll", self.where(*b["pcaller"])
        if b["polls"] != a["polls"]:
            # Player 24: an animated picture (7:23's fountain, p24b2) polls the keyboard from its own loop between the
            # screen's waits, so the two reads can name different callers: a known input site among them is the wait.
            for s in (self.where(*b["pcaller"]), self.where(*a["pcaller"])):
                if s in KINDS:
                    return "poll", s
        return "busy", None

    def rows(self, im=None):
        im = im or _lab.screen()
        if orig.GAME_NAME in ("pools", "gateway", "treasures") and not getattr(Game, "_font_set", False):
            # Player 163: Pools draws its own 8x8 glyphs (8X8D0.DAX block 201: glyph n at 8n, n = the character's
            # code & 0x3F, as Pool's); the lab builds $OP_LAB/font_pools.json from it (game data: never in the repo)
            _lab.FONT.clear()
            # Player 237: Gateway's 8X8D1.DAX block 201 holds the same 62 glyphs: font_gateway.json, built the same way
            # Player 285: Treasures draws its text in a font of its own (upright, serifs; not 8X8D0 block 201, which is
            # Pools' byte for byte, nor anywhere in GAME.EXE/OVR as plain bits): font_treasures.json is built from
            # screenshots with known text (lab p285/ts285/mkfont.py), read after _backdrop below
            _lab.FONT.update(json.load(open(os.path.join(orig.LAB, "font_%s.json" % orig.GAME_NAME))))
            Game._font_set = True
        if orig.GAME_NAME == "treasures":
            im = _backdrop(im)
        rows = {r: _lab.text(im, r) for r in range(25)}
        if orig.GAME_NAME == "treasures":
            # Player 285: Treasures' text box (the story's lines under the picture) is off the 8-pixel grid: its lines
            # start at y = 138 + 9k (seen on the opening's pages, up to 5 lines). Line k is read there and stands as
            # row 17 + k when it reads better (more known glyphs) than the grid's row.
            def score(s):
                return sum(ch.isalnum() for ch in s) - 2 * s.count("?")
            for k in range(6):
                y = 138 + 9 * k
                if y + 8 > im.size[1] or 17 + k > 23:
                    break
                strip = im.copy()
                strip.paste(im.crop((0, y, im.size[0], y + 8)), (0, (17 + k) * 8))
                t = _lab.text(strip, 17 + k)
                if score(t) > score(rows[17 + k]):
                    rows[17 + k] = t
        if orig.GAME_NAME != "pool":
            # Player 90: Curse draws row 24's prompt ("PRESS <ENTER>/<RETURN> TO CONTINUE"), a menu's lit item
            # ("CAMP: SAVE VIEW ...": SAVE) and a list's lit line (MEMORIZE's spells) in inverse video, black on
            # white: on a row with a cell whose bottom pixel line is (nearly) all white and its top line not (a glyph's
            # bottom line is blank; the white chain frames are white at the top), every bottom-white cell is read
            # inverted
            from PIL import ImageOps
            inv = None
            for r in range(25):
                if "?" not in rows[r] and "\\" not in rows[r]:
                    continue
                white = [c for c in range(40)      # (6 of 8: a G's or an S's foot reaches the cell's bottom line)
                         if sum(im.getpixel((c * 8 + x, r * 8 + 7))[:3] == (255, 255, 255) for x in range(8)) >= 6]
                glyph = [c for c in white
                         if not all(im.getpixel((c * 8 + x, r * 8))[:3] == (255, 255, 255) for x in range(8))]
                n = 0
                if glyph:                # an inverse glyph on the row: every bottom-white cell there (its spaces too)
                    for c in white:
                        box = (c * 8, r * 8, c * 8 + 8, r * 8 + 8)
                        if inv is None:
                            inv = im.copy().convert("RGB")
                        inv.paste(ImageOps.invert(inv.crop(box)), box[:2])
                        n += 1
                if n:
                    rows[r] = _lab.text(inv, r)
            if rows[24].startswith("CAMP:") and not rows[24].startswith("CAMP: "):
                rows[24] = "CAMP: " + rows[24][5:]       # Pool's camp menu reads "CAMP: SAVE ..." (its space)
        return rows, im

    def area(self):
        """(data set, block): the data set is ECL 0x6E12 (words at [DS:0x49D6] + 2 x addr + 0x2A00). Curse: (the 3D
        map's id, ECL 0x4BC5; the script id, DS:0x8B78)."""
        if orig.GAME_NAME != "pool":
            # Player 90: (the GEO file, the map's block in it): the walks' map, as Pool's (data set, block); the
            # script id (DS:0x8B78) is script()
            mid = self.mem.ecl(orig.G["geo"])[0]
            return _geofile(mid), mid
        s, o = self.mem.farptr(0x49D6)
        ds_ = self.mem.far(s, (o + 0x6E12 * 2 + 0x2A00) & 0xFFFF, 1)[0]
        return ds_, self.mem.u8(BLOCK)

    def script(self):
        """The current ECL script (Pool: the block, area()[1]; Curse: DS:0x8B78)."""
        return self.mem.u8(BLOCK)

    def searching(self):
        """Player 70: SEARCH mode, the scripts' 0x6DCA (1 while searching): the same buffer as the area's cell (seen:
        3:0 0,4, S toggled it 0 -> 1 -> 0 there; DS:0x6DCA and the 0x49D2 buffer stayed 0)."""
        if orig.GAME_NAME == "curse":
            # Player 94: Curse's scripts test SEARCH at ECL 0x7ECA (ECL2.4: Kybor's desk, the storage room, the
            # random patrols' 10% -> 30%): the area bank (zone1, 0x7C00-0x7FFF, words) at the far pointer DS:0x4FB6,
            # the next after the global bank's 0x4FB2 (Talonius' gdvars.pas order, read only); seen: S on the walking
            # screen toggles it 0 -> 1 -> 0 (p94 by hand, the hideout 11,0)
            s, o = self.mem.farptr(0x4FB6)
            return self.mem.far(s, (o + (0x7ECA - 0x7C00) * 2) & 0xFFFF, 1)[0]
        if orig.GAME_NAME != "pool":
            raise NotImplementedError("searching(): not mapped for %s yet" % orig.GAME_NAME)
        s, o = self.mem.farptr(0x49D6)
        return self.mem.far(s, (o + 0x6DCA * 2 + 0x2A00) & 0xFFFF, 1)[0]

    def party(self):
        """[(name, level, hp, max hp)] from the party's records: a list from the far pointer DS:0x5D96, each
        record's next at +0x104; name +0 (length first), max HP +0x32, HP +0x11B, levels +0x96..+0x9D,
        status +0x10C (README.md). Curse: orig.G's offsets."""
        out = []
        s, o = self.mem.farptr(PARTY)
        while s and len(out) < 8:
            r = self.mem.far(s, o, REC["size"])
            name = r[1:1 + min(r[0], 15)].decode("latin1")
            lv = "/".join(str(v) for v in r[REC["levels"]:REC["levels"] + 8] if v)
            out.append((name, lv, r[REC["hp"]], r[REC["hpmax"]]))
            if self.party_size and len(out) >= self.party_size:
                break
            o, s = struct.unpack_from("<HH", r, REC["next"])
        return out

    def figures(self, limit=90):
        """[(name, hp, status)] for the whole list from DS:0x5D96: the party, and in fights the monsters after
        it (README.md). Player 2: read at every heartbeat to tell a fight that goes on from one that stalls."""
        out = []
        s, o = self.mem.farptr(PARTY)
        while s and len(out) < limit:
            r = self.mem.far(s, o, REC["size"])
            out.append((r[1:1 + min(r[0], 15)].decode("latin1"), r[REC["hp"]], r[REC["status"]]))
            o, s = struct.unpack_from("<HH", r, REC["next"])
        return out

    def _shortcut_win(self, site):        # Pool only (shortcut wins are retired: "No shortcut wins ever")
        """Player 27: the logged shortcut win (Q27 (a)): every figure after the party in DS:0x5D96's list gets HP 0
        (+0x11B), status 6, dead (+0x10C), out of the fight (+0x10D 0), no blows or spells, at the fight's first
        poll, if the party stands where the plan armed it."""
        (area, xy), here = self.shortcut, (self.area(), tuple(self.mem.ds(0x6AAD, 2)))
        if here != (area, xy):
            return
        n = len(self.party())
        out, i = [], 0
        s, o = self.mem.farptr(0x5D96)
        while s and i < 90:
            r = self.mem.far(s, o, 0x120)
            if i >= n:
                out.append("%s %d" % (r[1:1 + min(r[0], 15)].decode("latin1"), r[0x11B]))
                # HP 0, status dead, out of the fight (+0x10D: START.EXE 0xBA:0x23DB's count of enemies left; the
                # turn order skips figures not in it); p27c1 showed HP and status alone don't stop a monster that
                # already has its initiative, so its blows (cached dice +0x115-0x11A) and memorized spells
                # (+0x17-0x2B) are emptied too for the rest of the round
                self.mem.wlin(s * 16 + o + 0x11B, bytes([0]))
                self.mem.wlin(s * 16 + o + 0x10C, bytes([6]))
                self.mem.wlin(s * 16 + o + 0x10D, bytes([0]))
                self.mem.wlin(s * 16 + o + 0x115, bytes(6))
                self.mem.wlin(s * 16 + o + 0x17, bytes(21))
            o, s = struct.unpack_from("<HH", r, 0x104)
            i += 1
        self.shortcut = None
        self.shortcut_sig = self._monster_sig()
        if self.shortcut_more > 0:
            self.shortcut_more -= 1
            self.shortcut_rearm = (area, xy)
        self.shortcut_note = "SHORTCUT win at %d:%d %d,%d (Q27 (a), as main's bot's): %d monsters set to HP 0, dead, at %s: %s" % (
            area + xy + (len(out), site, ", ".join(out)))
        self.log(self.shortcut_note)

    def _monster_sig(self):
        """Player 29: the figures after the party in DS:0x5D96's list, by name (a new fight's monsters differ)."""
        n, out, i = len(self.party()), [], 0
        s, o = self.mem.farptr(PARTY)
        while s and i < 90:
            r = self.mem.far(s, o, REC["size"])
            if i >= n:
                out.append(r[1:1 + min(r[0], 15)].decode("latin1"))
            o, s = struct.unpack_from("<HH", r, REC["next"])
            i += 1
        return tuple(out)

    def _nfigures(self):
        try:
            return len(self.figures())
        except Exception:
            return 0

    def fight_beat(self):
        """The heartbeat's look at the fight: a log line (figures, standing, hit points) and the stalemate
        clock: Stalemate once no figure's hit points or status changed for stale_limit seconds."""
        try:
            f = self.figures()
        except Exception as e:     # the list is rebuilt between fights
            self.log("BEAT figures unreadable: %s" % e)
            return
        sig = tuple((h, st) for _, h, st in f)
        up = sum(1 for _, h, st in f if h > 0 and st == 0)
        self.log("BEAT figures %d standing %d hp %d" % (len(f), up, sum(h for _, h, _ in f)))
        now = time.monotonic()
        if self.stale is None or self.stale[0] != sig:
            self.stale = (sig, now)
        elif now - self.stale[1] > self.stale_limit:
            names = {}
            for n, h, st in f[self.party_size or 0:]:
                if h > 0 and st == 0:
                    names[n] = names.get(n, 0) + 1
            raise Stalemate("stalemate: no hit point or status changed for %d s while the fight drew dice "
                            "(%d figures, %d standing; monsters standing: %s)" % (
                                now - self.stale[1], len(f), up,
                                ", ".join("%s x%d" % kv for kv in names.items()) or "none"))

    def status(self):
        s, o = self.mem.farptr(PARTY)
        out = []
        while s and len(out) < 8:
            r = self.mem.far(s, o, REC["size"])
            out.append(r[REC["status"]])
            o, s = struct.unpack_from("<HH", r, REC["next"])
        return out

    def state(self):
        kind, site = self.wait_kind()
        rows, im = self.rows()
        name = KINDS.get(site, "?") if site else None
        return {"wait": kind, "site": site, "screen": name, "bottom": rows[24].strip("? "),
                "rows": rows, "im": im}

    def settled(self, timeout=60):
        """Waits until the original waits for input at a known site (a GetKey wait counts always) and the
        screen reads the same twice; returns the state (also kept as self.last)."""
        t = time.monotonic()
        prev = None
        mark = None
        near = 0
        while time.monotonic() - t < timeout:
            now = (self.mem.seed(), self.mem.ds(POS, 3))
            if now != mark:            # dice drawn or the party moved: the game is working, not stuck
                mark, t = now, time.monotonic()
                if time.monotonic() - self.beat > 30:     # the watchdog's heartbeat while a fight plays itself
                    self.beat = time.monotonic()
                    self.log("BEAT seed %08x" % now[0])
                    self.fight_beat()
            kind, site = self.wait_kind()
            if kind == "key" or (kind == "poll" and site in KINDS):
                self.stale = None
                rows, im = self.rows()
                box = [rows[r] for r in range(17, 25)]
                if prev is not None and site == prev[1] and (rows == prev[0] or (box == prev[2] and near >= 5)):
                    # (Player 24: or the text box and the site the same over five reads while an animated picture
                    # keeps the other rows changing: 7:23's fountain)
                    self.last = {"wait": kind, "site": site, "rows": rows, "im": im,
                                 "bottom": rows[24].strip("? ")}
                    return self.last
                near = near + 1 if prev is not None and site == prev[1] and box == prev[2] else 0
                prev = (rows, site, box)
                time.sleep(0.05)
                continue
            if kind == "poll" and site not in KINDS and str(site).startswith("OVR:") and self.shortcut_rearm \
                    and len(self.party()) < self._nfigures() and self._monster_sig() != self.shortcut_sig:
                self.shortcut, self.shortcut_rearm = self.shortcut_rearm, None
                self.log("SHORTCUT re-armed at %d:%d %d,%d (%d more after this)" % (
                    self.shortcut[0] + self.shortcut[1] + (self.shortcut_more,)))
            if kind == "poll" and site not in KINDS and str(site).startswith("OVR:") and self.shortcut \
                    and len(self.party()) < self._nfigures():
                self._shortcut_win(site)
            if kind == "poll" and site not in KINDS and str(site).startswith("OVR:") and self.auto_magic \
                    and not self.magic_sent \
                    and len(self.party()) < self._nfigures():
                self.magic_sent = True
                _keys.key("alt+m")
                self.log("MAGIC alt+m (MAGIC ON for the party's QUICK members) at %s" % site)
            elif kind == "poll" and site not in KINDS and str(site).startswith("OVR:") and self.take_control \
                    and not self.control_sent and len(self.party()) < self._nfigures():
                self.control_sent = True
                _keys.key("space")
                self.log("CONTROL space (the party's QUICK members handed back for the tactical mode) at %s" % site)
            if kind == "poll" and site not in self.unknown_sites:
                self.unknown_sites.add(site)
                self.log("SITE polled (not an input wait):", site)
            if kind == "busy" and time.monotonic() - t > 15:
                # Player 24: 7:23's fountain (p24b2, p24b3): its picture animates while the text box waits, and the
                # original's key reads come from no caller we know; after 15 s busy, a text box asking for RETURN that
                # reads the same twice is that wait (the menu site's, OVR:2ce3a, as every text box).
                rows, im = self.rows()
                if "PRESS BUTTON OR <RETURN> TO CONTINUE" in rows[24]:
                    box = [rows[r] for r in range(17, 25)]    # the text box only: the picture's rows animate
                    if prev is not None and box == prev[0] and prev[1] == "busy-enter":
                        self.log("BUSY text box asks for RETURN: taken as the menu's wait")
                        self.last = {"wait": "poll", "site": "OVR:2ce3a", "rows": rows, "im": im,
                                     "bottom": rows[24].strip("? ")}
                        return self.last
                    prev = (box, "busy-enter")
                    time.sleep(0.3)
                    continue
            prev = None
            time.sleep(0.1)
        return None

    # -- driving ------------------------------------------------------------------------------------------
    def until_waiting(self, timeout=60, step=0.1):
        t = time.monotonic()
        while time.monotonic() - t < timeout:
            kind, site = self.wait_kind()
            if kind != "busy":
                return kind, site
            time.sleep(step)
        return None, None

    def press(self, k, timeout=60):
        """Sends k once the original waits for a key; returns when it has taken it (GetKey's leave count
        moves, or the BIOS buffer empties for polled input)."""
        kind, site = self.until_waiting(timeout)
        if kind is None:
            raise Timeout("the original never waited for a key (before %r)" % k)
        # Player 27: OP_KEYDELAY=<s>: wait that long before each key (a film for a person: texts stay readable)
        if os.environ.get("OP_KEYDELAY"):
            time.sleep(float(os.environ["OP_KEYDELAY"]))
        before = self.keys.read()
        self.nkeys += 1
        self.log("KEY %d %s at %s %s" % (self.nkeys, k, kind, site))
        _keys.key(k)
        t = time.monotonic()
        while time.monotonic() - t < 5:
            now = self.keys.read()
            if now["leave"] != before["leave"]:
                return kind, site
            # Player 130: Silver Blades' polled screens take some keys by Crt's ReadKey, not GetKey (hooks.py READS)
            if "biosread" in hooks.H and now["reads"] != before["reads"]:
                return kind, site
            time.sleep(0.02)
        raise Timeout("key %r not taken at %s %s" % (k, kind, site))


def st_names(st):
    import screens
    return screens.classify(st).get("names")


def boot(save, log=print):
    """A fresh DOSBox: the hook goes in before the title, then title -> LOAD SAVED GAME -> the save (and the
    code word whenever it is asked). Returns at the save's first walking menu."""
    import screens
    orig.start()
    t = time.monotonic()
    while True:
        try:
            m = orig.Mem()
            break
        except (RuntimeError, SystemExit):
            if time.monotonic() - t > 30:
                raise Timeout("START.EXE never appeared in DOSBox's memory")
            time.sleep(0.05)
    hooks.install(m)
    g = Game(log=log)
    for _ in range(30):
        st = g.settled()
        if st is None:
            raise Timeout("boot: no input wanted")
        k = screens.classify(st)["kind"]
        if k == "walking":
            return g
        if k == "wheel" and orig.GAME_NAME == "curse":
            # Player 90: Curse's code wheel: main's cwheel.py sets every answer to A in this DOSBox's memory only
            sys.path.insert(0, os.path.expanduser("~/gbr/lab"))
            import cwheel
            cwheel.seed.pid = orig.pid
            log("BOOT code wheel patched (%d), answer A" % cwheel.patch())
            g.press("a")
            g.press("enter")
            continue
        if k == "wheel":
            log("BOOT code word: %s" % _keys.solve_wheel(log))
            time.sleep(0.5)
            continue
        if k == "mainmenu" and orig.GAME_NAME == "curse" and st_names(st):
            # Curse: the loaded party's menu: BEGIN ADVENTURING; the save's first screen is the Player's
            g.press("b")
            return g
        key = {"title": "enter", "mainmenu": "l", "load": save.lower()}.get(k)
        if key is None:
            # Player 2: a save the original refuses stops on a DOS line ("Unable to load wallset in
            # LoadWallSet."): keep the picture and every row of text.
            shot = os.path.join(orig.LAB, "logs", "boot_stop_%s.png" % time.strftime("%H%M%S"))
            st["im"].save(shot)
            text = " / ".join(r.strip() for r in st["rows"].values() if r.strip())
            raise Timeout("boot: unexpected screen %s %r (screen text: %s; %s)" % (k, st["bottom"], text, shot))
        g.press(key)
    raise Timeout("boot: never reached the walking screen")
