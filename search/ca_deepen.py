#!/usr/bin/env python3
import sys,json,time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]/'data'
from ca_pumping import find
sys.path.insert(0,str(ROOT.parent/'search'))
from search import bits,word,step,has_h
D=json.loads((ROOT/'ca_growth_8.json').read_text());source=json.loads((ROOT/'size_8.json').read_text())
lookup={tuple(r['machine']):r for r in source['rows']}
cache={};out=[]
for row in D['rows']:
    if row['proof']:continue
    r=lookup[tuple(row['machine'])];l,c,rr=r['state'];key=(l,c,rr)
    if key in cache:out.append({'machine':row['machine'],**cache[key]});continue
    s=(l,bits(c),len(c),rr);start=time.monotonic();proof=None
    for extra in range(50001):
        if has_h(s):proof={'kind':'halt','t':3000+extra};break
        if extra in (0,1000,5000,17000,47000):
            p=find(s,420)
            if p and p['kind']=='growing_word':proof={'kind':'nonhalt','entry':3000+extra,'certificate':p};break
            if p and p['kind']=='halt_later':proof={'kind':'halt','t':3000+extra+p['t']};break
        if extra<50000:s=step(s)
    if proof is None:proof={'kind':'unresolved','t':53000,'state':[s[0],word(s[1],s[2]),s[3]]}
    cache[key]=proof;out.append({'machine':row['machine'],**proof})
    print(row['machine'],{k:v for k,v in proof.items() if k not in ('state','certificate')},'seconds',time.monotonic()-start,flush=True)
(ROOT/'ca_deep_8.json').write_text(json.dumps(out,separators=(',',':'))+'\n')
