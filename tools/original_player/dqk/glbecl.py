#!/usr/bin/env python3
"""glbecl.py dis|list GLB [BLOCK]: tools/ecl.py over DQK's HLIB archive (ECL.GLB: 'HLIB', size, ..., 'DATA', then
little-endian 4-byte offsets at 0x14 up to the first block; blocks are plain ECL, loaded at 0x8000). Player 470.
Limits: ecl.py's opcode table is Curse's; DQK's differs (unknown opcodes 0x82, 0x8A; operand types 0x09, 0x12;
LOAD_MON prints as SPRITE_START), so listings are partial and `list` stops on some blocks; `dis` on block 3 (Palanthas
and Caergoth) decodes the on-move and the dragons' event. Variables print as [ADDR]: the save byte is ADDR - 1 (dqedit --var).
**Add --pools** (Pools of Darkness' table; Rematch 14): DQK's 0x0B then reads `LOAD_MON monster, count, picture`
(ids as dqmon's, 1-based; checked on L10's 23 x7 at 12:A6F2 and four other Luminari fights; ids 82-94 don't match
dqmon's names: open). The PR's true counts were read this way (docs/strategy/darkqueen-pr.md)."""
import struct, sys
import os; sys.path[:0] = [os.path.dirname(os.path.abspath(__file__)), os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')]	# installed: ecl.py and dax.py beside it
import ecl
def read_glb(p):
	d = open(p, 'rb').read(); first = struct.unpack_from('<I', d, 0x14)[0]
	offs = [struct.unpack_from('<I', d, 0x14 + 4 * i)[0] for i in range((first - 0x14) // 4)] + [len(d)]
	return {i: d[offs[i]:offs[i + 1]] for i in range(len(offs) - 1)}
ecl.read_dax = read_glb
sys.exit(ecl.main(sys.argv))
