#!/usr/bin/env python3
"""mon.py ID...: DQK MONCHA.GLB monster record ID (1-based) decoded (4-byte header, then RLE: n<128 copy n+1, else
repeat the next byte 256-n times). Player 489."""
import struct,sys
d=open(__import__('os').environ.get('DQ_ROOT', __import__('os').path.expanduser('~/gbr/player_lab/dqroot')) + '/DISK2/MONCHA.GLB','rb').read()
n=struct.unpack_from('<H',d,8)[0]
offs=[struct.unpack_from('<I',d,0x14+4*i)[0] for i in range(n)]+[len(d)]
def dec(b):
	o=bytearray();i=0
	while i<len(b):
		c=b[i]; i+=1
		if c<128: o+=b[i:i+c+1]; i+=c+1
		else: o+=bytes([b[i]])*(256-c); i+=1
	return o
def rec(k): return dec(d[offs[k-1]+4:offs[k]])
if __name__=='__main__':
	for a in sys.argv[1:]:
		o=rec(int(a)); print(a,len(o))
		for j in range(0,len(o),16): print('%04x'%j,o[j:j+16].hex(' '))
