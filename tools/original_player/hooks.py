"""Key-wait hooks in the running original (memory only; nothing on disk changes).

The original reads every key through one routine in START.EXE, GetKey (seg 0x899:0x59, image 0x89E9): it calls
Turbo Pascal's CRT ReadKey (0xA40:0x30F), which waits in the BIOS until a key comes. Polls go through CRT
KeyPressed (0xA40:0x2FD). Three patches, each a far jump to a stub in the unused interrupt vectors C0-EF
(linear 0x300-0x3BF, all zero in DOSBox):

  GetKey entry (0x899:0x59)      enter count += 1, the caller's far return address
  after ReadKey (0x899:0x65)     leave count += 1, the key
  KeyPressed entry (0xA40:0x2FD) poll count += 1, the poll's caller

So the original **waits for a key exactly when enter != leave**, and the caller says which routine is
asking (a menu, a text box's Enter, a yes/no, the walking screen...): see README.md's table.
"""
import struct

import orig

SEG = 0x30                       # linear 0x300
ENTER, LEAVE, CALLER, KEY, READS, POLLS, PCALLER = 0x00, 0x02, 0x04, 0x08, 0x09, 0x0A, 0x0C
BIN, BCALLER = 0x10, 0x12       # Player 130 (Silver Blades): ReadKey's BIOS waits begun, and its caller
CODE = 0x16

# Each game's three places: (seg, off, the bytes there in the unpacked image).
# Player 90, Curse (its START.EXE unpacked, re/curse_start.img; GetKey found by its 0x13 test, as Pool's, and the
# far calls to it): GetKey 0x670:0x112 (image 0x6812) first tests a byte, DS:0x4FD5: when it is set GetKey only
# polls (KeyPressed, then ReadKey only if a key is there, else key 0); when clear it calls ReadKey (0x83F:0x30D) at
# 0x670:0x139 and waits. So Curse's enter hook counts only when DS:0x4FD5 is 0, and its leave hook sits on that one
# blocking call (the call itself moved into the stub; 0x670:0x13E, after it, is a jump target from the poll path).
# The poll path's own ReadKey call (0x670:0x129, taken only when a key is there) counts enter and leave together, so
# a key taken while polling still moves the leave count (press() waits for it) and never shows as a wait.
HOOKS = {
    "pool": dict(getkey=(0x899, 0x59, bytes.fromhex("5589e581ec0201")),        # push bp / mov bp,sp / sub sp,0x102
                 after=(0x899, 0x65, bytes.fromhex("8846fe807efe13")),         # mov [bp-2],al / cmp byte [bp-2],0x13
                 keypressed=(0xA40, 0x2FD, bytes.fromhex("803e018500")),       # cmp byte [0x8501],0
                 pollflag=None, readcall=None),
    "curse": dict(getkey=(0x670, 0x112, bytes.fromhex("5589e581ec0601")),      # push bp / mov bp,sp / sub sp,0x106
                  after=None,
                  keypressed=(0x83F, 0x2FB, bytes.fromhex("803ebf8c00")),      # cmp byte [0x8CBF],0
                  pollflag=0x4FD5,                                              # GetKey polls while this is set
                  readcall=(0x670, 0x139, 0x83F, 0x30D),                        # call far ReadKey (blocking path)
                  pollread=(0x670, 0x129, 0x83F, 0x30D)),                       # call far ReadKey (polling path)
    # Player 130, Silver Blades (re/silver_start.img; GetKey found by its 0x13 test and its three far calls, image
    # 0x7133 = 0x6EF:0x243; the rebuild's key routine, read only, for the paths): a waiting key is read at once
    # (KeyPressed, then ReadKey at 0x6EF:0x258); with a mouse or joystick (DS:0xA64A / 0xA602) it polls them
    # (sb.conf has no DOS mouse, so that path is not taken); in the demo (DS:0x67E9 set) it returns 0; else the
    # blocking ReadKey at 0x6EF:0x2A3. So the enter hook counts when DS:0x67E9 is 0 (as Curse's), and both reads
    # count leave only (the entry already counted the enter): pollread_enter False.
    # The screens that poll (the title, the walking screen...) ask the input poll (0x6EF:0x3A9, image 0x7299), which
    # calls Crt's KeyPressed (0xB79:0x2FA) itself: so the poll hook sits on the input poll's entry, where the caller is
    # the screen's own code; and some of them take the key by Crt's ReadKey directly, never through GetKey (the
    # title: seen), so a fourth hook counts every key ReadKey takes from the BIOS (its int 16h at 0xB79:0x318) in
    # the byte READS: press() takes a polled key as taken when READS moves.
    "silver": dict(getkey=(0x6EF, 0x243, bytes.fromhex("5589e581ec0c01")),    # push bp / mov bp,sp / sub sp,0x10c
                   after=None,
                   keypressed=(0x6EF, 0x3A9, bytes.fromhex("5589e583ec04")),    # the input poll: push bp / ... sub sp,4
                   biosread=(0xB79, 0x318, bytes.fromhex("32e4cd160ac0")),      # xor ah,ah / int 16h / or al,al
                   pollflag=0x67E9,
                   readcall=(0x6EF, 0x2A3, 0xB79, 0x30C),
                   pollread=(0x6EF, 0x258, 0xB79, 0x30C), pollread_enter=False),
    # Player 163, Pools of Darkness (re/pools_game.img: GAME.EXE unpacked): Silver Blades' key routine, three bytes
    # shorter (sub sp,0x0C in its short form): GetKey image 0x6887 = 0x670:0x187 (its 0x13 test, three far calls to
    # 0x670:0x187), the waiting key's ReadKey at 0x670:0x19B, the blocking ReadKey at 0x670:0x1E6 (after the demo
    # flag's test, DS:0x880E); Crt's KeyPressed 0x741:0x2FB, ReadKey 0x741:0x30D, its int 16h at 0x741:0x319; the
    # input poll 0x670:0x277 (image 0x6977: Silver Blades' bytes, its mouse and joystick flags DS:0xC60C / 0xC5C4)
    "pools": dict(getkey=(0x670, 0x187, bytes.fromhex("5589e583ec0c")),        # push bp / mov bp,sp / sub sp,0x0c
                  after=None,
                  keypressed=(0x670, 0x277, bytes.fromhex("5589e583ec04")),     # the input poll
                  biosread=(0x741, 0x319, bytes.fromhex("32e4cd160ac0")),       # xor ah,ah / int 16h / or al,al
                  pollflag=0x880E,
                  readcall=(0x670, 0x1E6, 0x741, 0x30D),
                  pollread=(0x670, 0x19B, 0x741, 0x30D), pollread_enter=False),
    # Player 238, Gateway to the Savage Frontier (re/gateway_game.img: GAME.EXE unpacked; GAME.OVR, Turbo Pascal 6
    # overlays, FBOV): the key routine is not in the root but in an overlay (GAME.OVR 0x540BB, push bp / mov bp,sp /
    # mov ax,0x0C / call StackCheck / sub sp,0x0C; its 0x13 test at 0x54125; the demo flag DS:0x5D8C, then key 0;
    # the mouse flags DS:0xA1B0 / 0xA166), and it takes keys by its own BIOS calls, not Crt's: the key wait
    # (0x53E9B) loops on the input poll (0x53DCD), which asks int 16h ah=1 (0x54341) and reads by ah=0 (0x54338).
    # Overlay code moves and is reloaded from GAME.OVR, so a patch there would not last: the hook sits on the int 16h
    # vector instead (the stub chains to the old handler, kept at 0x30:0xF0). ah=1/0x11 counts a poll; ah=0/0x10
    # counts BIN before and READS after (the key in KEY). Every call records the int's return (CS:IP) and the four
    # far returns up the BP chain (0x30:0xD0..0xE3); Keys.read takes as the poll's site the first return outside the
    # int's own segment (the key unit's caller: the screen). Every wait is a poll (no GetKey enter/leave).
    "gateway": dict(int16=bytes.fromhex(
        "1e505356be30008ede80fc01741180fc11740c80fc00741080fc10740beb2fff060a00e83100eb26fe061000e828005e5b581f9c2e"
        "ff1ef0001e50b830008ed85850a20800fe060900581fca02005e5b581f2eff2ef00089e3368b770a8936d000368b770c8936d20089"
        "eb368b77028936d400368b77048936d600368b1f368b77028936d800368b77048936da00368b1f368b77028936dc00368b77048936"
        "de00368b1f368b77028936e000368b77048936e200c3"), demoflag=0x5D8C),
    # Player 285, Treasures of the Savage Frontier (re/treasures_game.img): Pools' key routine in the root, its
    # prologue 8 bytes longer (mov ax,0x0C / call StackCheck, as Gateway's): GetKey image 0x884D = 0x86B:0x19D (four
    # far calls to it), the waiting key's ReadKey at 0x86B:0x1B9, the blocking one at 0x86B:0x204 (after the demo
    # flag's test, DS:0x7E26); Crt at 0x975 with Pools' offsets (KeyPressed 0x2FB, ReadKey 0x30D, its int 16h 0x319);
    # the input poll 0x86B:0x2A8 (image 0x8958: Pools' bytes after the longer prologue; mouse and joystick flags
    # DS:0xBD02 / 0xBCBA). Each patch's bytes checked in the image; to be seen working in DOSBox.
    "treasures": dict(getkey=(0x86B, 0x19D, bytes.fromhex("5589e5b80c00")),    # push bp / mov bp,sp / mov ax,0x0c
                      after=None,
                      keypressed=(0x86B, 0x2A8, bytes.fromhex("5589e5b80600")),
                      biosread=(0x975, 0x319, bytes.fromhex("32e4cd160ac0")),
                      pollflag=0x7E26,
                      readcall=(0x86B, 0x204, 0x975, 0x30D),
                      pollread=(0x86B, 0x1B9, 0x975, 0x30D), pollread_enter=False),
    # Player 349, Champions of Krynn (re/champions_start.img): Silver Blades' key routine, matched by its bytes (lab
    # p349): GetKey image 0x639B = 0x614:0x25B (three far calls to it), the waiting key's ReadKey at 0x614:0x270, the
    # blocking one at 0x614:0x2BB; the input poll 0x614:0x3C2 (image 0x6502); Crt at 0x962 (ReadKey 0x30F, seven far
    # calls; its int 16h at 0x31B); the demo flag DS:0x4B4B (7 votes from Silver's 0x67E9), mouse/joystick 0x89CE/0x8986.
    "champions": dict(getkey=(0x614, 0x25B, bytes.fromhex("5589e581ec0c01")),
                      after=None,
                      keypressed=(0x614, 0x3C2, bytes.fromhex("5589e583ec04")),
                      biosread=(0x962, 0x31B, bytes.fromhex("32e4cd160ac0")),
                      pollflag=0x4B4B,
                      readcall=(0x614, 0x2BB, 0x962, 0x30F),
                      pollread=(0x614, 0x270, 0x962, 0x30F), pollread_enter=False),
    # Player 420, Death Knights of Krynn (re/deathknights_start.img): Champions' key routine with Pools' short
    # prologue (sub sp,0x0C): GetKey image 0x6C84 = 0x6AB:0x1D4 (three far calls to it), the waiting key's ReadKey at
    # 0x6AB:0x1E8, the blocking one at 0x6AB:0x233 (after the demo flag's test, DS:0x8C50); the input poll 0x6AB:0x316
    # (image 0x6DC6); Crt at 0x923 (ReadKey 0x30F, seven far calls; its int 16h at 0x31B); mouse/joystick 0xDBF2/0xDBAA.
    "deathknights": dict(getkey=(0x6AB, 0x1D4, bytes.fromhex("5589e583ec0c")),
                         after=None,
                         keypressed=(0x6AB, 0x316, bytes.fromhex("5589e583ec04")),
                         biosread=(0x923, 0x31B, bytes.fromhex("32e4cd160ac0")),
                         pollflag=0x8C50,
                         readcall=(0x6AB, 0x233, 0x923, 0x30F),
                         pollread=(0x6AB, 0x1E8, 0x923, 0x30F), pollread_enter=False),
}
H = HOOKS[orig.GAME_NAME]
INT16 = H.get("int16")
GETKEY, KEYPRESSED = H.get("getkey"), H.get("keypressed")
# Gateway: the key wait's return from its poll (GAME.OVR 0x53EAD), as an offset in the key unit's segment (the int
# 16h poll's return, IP 0x5BA, is GAME.OVR 0x54347: the segment starts at 0x53D8D)
KEYWAIT = 0x120
CHAIN, OLD16 = 0xD0, 0xF0       # Gateway: the int's return and four frames' far returns; the old int 16h vector


def _jmp(off, seg):
    return b"\xEA" + struct.pack("<HH", off, seg)


def _count_caller(counter, caller, pollflag=None):
    """push ds, bx, ax; [skip while the game's DS:pollflag is set]; ds = 0x30; counter += 1; the caller's far
    return address (ss:[sp+6] IP, ss:[sp+8] CS: 3 words pushed here); pop."""
    body = bytes.fromhex("B830008ED8 FF06" + "%02x00" % counter +
                         "89E3 368B4706 A3" + "%02x00" % caller + " 368B4708 A3" + "%02x00" % (caller + 2))
    skip = b""
    if pollflag is not None:
        skip = bytes.fromhex("803E") + struct.pack("<H", pollflag) + b"\x00" + b"\x75" + bytes([len(body)])
    return bytes.fromhex("1E 53 50") + skip + body + bytes.fromhex("58 5B 1F")


def _count_key(also_enter=False):
    """push ds, ax; ds = 0x30; the key (al); [enter += 1;] leave += 1; pop."""
    return bytes.fromhex("1E 50 B830008ED8 58 50 A2" + "%02x00" % KEY + (" FF06%02x00" % ENTER if also_enter else "") +
                         " FF06" + "%02x00" % LEAVE + "58 1F")


def _room():
    """The stubs' room: vectors C0-EF; Player 130: Silver Blades' five hooks need F0-FF too (zero there, seen)."""
    return 0x100 if H.get("biosread") else 0xC0


def _stubs(load):
    """Returns [(stub offset, code)] and the patches [(linear, bytes)]."""
    out, patches = [], []
    off = CODE
    # 1. GetKey's entry: count, caller
    s, o, code0 = GETKEY
    c = _count_caller(ENTER, CALLER, H["pollflag"]) + code0 + _jmp(o + len(code0), load + s)
    out.append((off, c))
    patches.append(((load + s) * 16 + o, _jmp(off, SEG) + b"\x90" * (len(code0) - 5)))
    off += len(c)
    # 2. after ReadKey: count, key in al
    if H["after"]:
        s, o, code0 = H["after"]
        c = _count_key() + code0 + _jmp(o + len(code0), load + s)
        patches.append(((load + s) * 16 + o, _jmp(off, SEG) + b"\x90" * (len(code0) - 5)))
    else:                       # Curse: the blocking far call to ReadKey, moved into the stub, then the count
        s, o, rs, ro = H["readcall"]
        c = b"\x9A" + struct.pack("<HH", ro, load + rs) + _count_key() + _jmp(o + 5, load + s)
        patches.append(((load + s) * 16 + o, _jmp(off, SEG)))
    out.append((off, c))
    off += len(c)
    # 3. KeyPressed: count, caller
    s, o, code0 = KEYPRESSED
    c = _count_caller(POLLS, PCALLER) + code0 + _jmp(o + len(code0), load + s)
    out.append((off, c))
    patches.append(((load + s) * 16 + o, _jmp(off, SEG) + b"\x90" * (len(code0) - 5)))
    off += len(c)
    # 4. Curse: the polling path's ReadKey: the call moved into the stub, then enter and leave both counted
    if H.get("pollread"):
        s, o, rs, ro = H["pollread"]
        c = b"\x9A" + struct.pack("<HH", ro, load + rs) + _count_key(H.get("pollread_enter", True)) + \
            _jmp(o + 5, load + s)
        out.append((off, c))
        patches.append(((load + s) * 16 + o, _jmp(off, SEG)))
        off += len(c)
    # 5. Player 130, Silver Blades: Crt ReadKey's BIOS read: the moved code (xor ah,ah / int 16h), READS += 1 (a
    # byte), then its or al,al (the flags its jne tests) and back
    if H.get("biosread"):
        s, o, code0 = H["biosread"]
        # before the int 16h: BIN += 1 and ReadKey's caller (ss:[sp+4], [sp+6] after the two pushes; ReadKey keeps
        # no frame); after it READS += 1: BIN != READS while ReadKey waits in the BIOS
        c = bytes.fromhex("1E 50 B830008ED8 FE06%02x00 89E3 368B4704 A3%02x00 368B4706 A3%02x00 58 1F" %
                          (BIN, BCALLER, BCALLER + 2)) + code0[:4] + \
            bytes.fromhex("1E 50 B830008ED8 FE06%02x00 58 1F" % READS) + code0[4:] + _jmp(o + len(code0), load + s)
        out.append((off, c))
        patches.append(((load + s) * 16 + o, _jmp(off, SEG) + b"\x90" * (len(code0) - 5)))
        off += len(c)
    assert off <= _room(), hex(off)
    return out, patches


def _expected(load):
    """[(seg, off, bytes)] the code each patch overwrites, as it stands in memory (far calls relocated)."""
    exp = [GETKEY, KEYPRESSED]
    if H["after"]:
        exp.append(H["after"])
    else:
        s, o, rs, ro = H["readcall"]
        exp.append((s, o, b"\x9A" + struct.pack("<HH", ro, load + rs)))
    if H.get("pollread"):
        s, o, rs, ro = H["pollread"]
        exp.append((s, o, b"\x9A" + struct.pack("<HH", ro, load + rs)))
    if H.get("biosread"):
        exp.append(H["biosread"])
    return exp


def installed(mem):
    if INT16:
        return struct.unpack("<HH", mem.lin(0x58, 4)) == (CODE, SEG)
    s, o, code0 = GETKEY
    return mem.lin((mem.load_seg + s) * 16 + o, 1) == b"\xEA"


def install(mem):
    if installed(mem):
        return False
    if INT16:                   # Player 238, Gateway: the int 16h vector -> the stub, the old vector kept
        assert mem.lin(0x300, 0x100) == bytes(0x100), "vectors C0-FF in use"
        assert CODE + len(INT16) <= CHAIN
        mem.wlin(SEG * 16 + OLD16, mem.lin(0x58, 4))
        mem.wlin(SEG * 16 + CODE, INT16)
        mem.wlin(0x58, struct.pack("<HH", CODE, SEG))
        return True
    for s, o, code0 in _expected(mem.load_seg):
        cur = mem.lin((mem.load_seg + s) * 16 + o, len(code0))
        assert cur == code0, "unexpected code at %x:%x: %s" % (s, o, cur.hex())
    assert mem.lin(0x300, _room()) == bytes(_room()), "vectors C0-%X in use" % (0xBF + _room() // 4)
    stubs, patches = _stubs(mem.load_seg)
    for off, code in stubs:
        mem.wlin(SEG * 16 + off, code)
    for a, b in patches:
        mem.wlin(a, b)
    return True


class Keys:
    """The hook's counters."""

    def __init__(self, mem):
        self.mem = mem

    def read(self):
        b = self.mem.lin(SEG * 16, CODE)
        enter, leave, cip, ccs = struct.unpack_from("<4H", b, 0)
        key = b[KEY]
        polls, pip, pcs = struct.unpack_from("<3H", b, POLLS)
        bip, bcs = struct.unpack_from("<2H", b, BCALLER)
        if INT16:               # Gateway: the poll's site, the first far return outside the int's own segment
            ch = struct.unpack("<10H", self.mem.lin(SEG * 16 + CHAIN, 20))
            pcs, pip = ch[3], ch[2]
            for i in range(2, 10, 2):
                if ch[i + 1] != ch[1]:
                    pcs, pip = ch[i + 1], ch[i]
                    break
            bcs, bip = pcs, pip
            if ch[3] == ch[1] and ch[2] == KEYWAIT:     # the poll's caller is the key wait's loop: GetKey waits
                return {"enter": 1, "leave": 0, "waiting": True, "caller": (pcs, pip), "key": key, "polls": polls,
                        "pcaller": (pcs, pip), "reads": b[READS], "bioswait": False, "bcaller": (bcs, bip)}
        return {"enter": enter, "leave": leave, "waiting": enter != leave, "caller": (ccs, cip),
                "key": key, "polls": polls, "pcaller": (pcs, pip), "reads": b[READS],
                "bioswait": "biosread" in H and b[BIN] != b[READS], "bcaller": (bcs, bip)}


class Locator:
    """Caller (cs, ip) -> 'EXE:<image offset>' or 'OVR:<GAME.OVR file offset>' of the return address.
    Overlay code moves (the overlay buffer), so it is found by its bytes, far calls' segments wildcarded."""

    def __init__(self, mem, game_dir, img_path):
        import os
        self.mem = mem
        self.ovr = open(os.path.join(game_dir, "GAME.OVR"), "rb").read()
        self.exe = open(img_path, "rb").read()
        self.known = {}

    def __call__(self, cs, ip):
        import re
        if (cs, ip) == (0, 0):
            return "-"
        k = (cs, ip)
        if k in self.known:
            return self.known[k]
        rel = (cs - self.mem.load_seg) * 16 + ip
        if 0 <= rel < len(self.exe) and cs - self.mem.load_seg < 0x1000 and \
                self.mem.lin(cs * 16 + ip - 16, 32)[:5] == self.exe[rel - 16:rel - 11]:
            r = "EXE:%05x" % rel
        else:
            code = self.mem.lin(cs * 16 + ip - 16, 32)
            pat, i = b"", 0
            while i < len(code):
                if code[i] == 0x9A and i + 4 < len(code):
                    pat += re.escape(code[i:i + 3]) + b".."
                    i += 5
                else:
                    pat += re.escape(code[i:i + 1])
                    i += 1
            hits = [m.start() + 16 for m in re.compile(pat, re.S).finditer(self.ovr)]
            r = ("OVR:%05x" % hits[0]) if len(hits) == 1 else ("OVR?%s" % ",".join("%05x" % h for h in hits[:3]))
        self.known[k] = r
        return r
