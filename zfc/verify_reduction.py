#!/usr/bin/env python3
"""Check the exported tag homomorphism, dummy isolation, and size arithmetic.
Does not run partition refinement or import reduce_bound.py.
"""
import json
from pathlib import Path
from bound import read_table,tag_rules
P=Path(__file__).resolve().parent
c=json.loads((P/'reduced_tag.json').read_text())
r=tag_rules(read_table(),215)
h={tuple(x):v for x,v in c['original_to_quotient']}
assert len(h)==len(c['original_to_quotient'])==3270
Q=c['productions'];q=len(Q)
assert q==c['alphabet_size']==2310 and c['deletion_number']==4
initial=[('H',0)]*4+[('L',0)]*4
assert [h[x] for x in initial]==c['initial']
seen=set(initial)
while True:
    new=seen|{y for x in seen for y in r[x]}
    if new==seen:break
    seen=new
assert seen==set(h)
for x in seen:
    assert [h[y] for y in r[x]]==Q[h[x]]
assert set(h.values())==set(range(2304))
assert all(y<2304 for rhs in Q for y in rhs)
assert Q[2304]==[0]*4 and all(not rhs for rhs in Q[2305:])
S=sum(map(len,Q));a=sum(bool(rhs) for rhs in Q);e=4*q-a
I=(q+1)*S-a;J=(q-1)*S
# Directly extracted seam shifts: I 22, J 16, K 0, H 8, L 1.
assert (22*I+16*J+8*a+e)%30==0
v=(80*q-4)*S+60*a+43*e
L=84*(v+36)+420
T=8*q
C=146+378*(T-8)+348*8+44*(T-1)+374
R=222*I+252*J+(338+236)*a+273*e
assert L+C+R==261029312438
print('Verified: production homomorphism, unchanged deletion/initial tape, unreachable padding, closed right seam.')
print('Upper bound:',L+C+R)
