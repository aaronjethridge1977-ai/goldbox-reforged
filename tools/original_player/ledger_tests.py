#!/usr/bin/env python3
"""Player 88: ledger.movement against the original's rule (Talonius v1.3 charhlp.pas RecalcStats / EncumbranceAdjust,
read only): the fight's movement. The save's 0x11C byte goes stale after a money move (money.pas PoolMoney, ShareMoney,
TradeMoney change only the load word) until a VIEW, a fight's start or a turn works it out again.
Usage: python3 ledger_tests.py (needs the lab's saves)."""
import os
import sys

import ledger

SAVES = os.path.expanduser("~/gbr/player_lab/.lab/player/saves")
fails = 0


def check(name, got, want):
    global fails
    ok = got == want
    fails += not ok
    print("%s %s: got %r, want %r" % ("PASS" if ok else "FAIL", name, got, want))


def fight_moves(d):
    return {m["name"]: ledger.fight_movement(m) for m in ledger.members(d)}


# 1. p87q1's t87home (after the shop's pool): the byte says TOMAS 3 and NESSA 9 (stale); the rule says 6 and 3
check("t87home", fight_moves(os.path.join(SAVES, "p2start/p87q1_t87home")),
      {"DURGIN": 3, "ALWYN": 6, "GARRET": 6, "TOMAS": 6, "FAELAR": 6, "NESSA": 3})
# 2. a stack weighs its count times its weight (v1.3 RecalcStats: quantity * weight): DURGIN's 20 arrows weigh 200
its = ledger.members(os.path.join(SAVES, "p2start/p87q1_t87home"))[0]["items"]
check("stack weight", [ledger.item_weight(i) for i in its if i["name"] == "20 Arrows"], [200])
# 3. the bands: over 512 keeps, 513-768 9, 769-1024 6, more 3; magic plate (450) 6 + 3 = 9
plate2 = [{"ready": 1, "type": 0, "weight": 450, "plus": 2, "count": 0}]
check("bands", [ledger.movement(12, [], o) for o in (512, 513, 768, 769, 1024, 1025)], [12, 9, 9, 6, 6, 3])
sys.exit(1 if fails else 0)
