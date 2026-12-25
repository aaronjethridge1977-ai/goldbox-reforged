#!/usr/bin/env python3
"""walkin.py ID: the member whose turn it is walks to foe #ID and attacks (fight.step_to); prints the result."""
import sys, os
sys.path.insert(0, os.environ['DQ_TOOLS']); import fight
m = fight.Mem(); cs = fight.combatants(m)
me = fight.actor(m); me = next(w for w in cs if w.id == me.id)
foe = next(w for w in cs if w.id == int(sys.argv[1]))
print('me', me.name if me else None, '->', foe.name)
print(fight.step_to(m, me, foe))
