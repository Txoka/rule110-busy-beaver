#!/usr/bin/env python3
import sys,json,time
from pathlib import Path
from collections import Counter
ROOT=Path(__file__).resolve().parents[1]/'data'
from ca_pumping import find
sys.path.insert(0,str(ROOT.parent/'search'))
from search import bits,word,step,has_h,pattern
cache={}
for n in (8,9,10):
    source=json.loads((ROOT/f'size_{n}.json').read_text())
    original={tuple(r['machine']):r for r in source['rows']}
    growth=json.loads((ROOT/f'ca_growth_{n}.json').read_text())
    left=[r for r in growth['rows'] if r['proof'] is None]
    results=[];counts=Counter();started=time.monotonic()
    for i,row in enumerate(left):
        r=original[tuple(row['machine'])];l,c,rr=r['state'];key=(l,c,rr)
        if key not in cache:
            s=(l,bits(c),len(c),rr);proof=None;seen={}
            for extra in range(50001):
                if has_h(s):proof={'kind':'halt','t':3000+extra};break
                if extra in (0,17000):
                    p=find(s,840)
                    if p:
                        if p['kind']=='growing_word':proof={'kind':'nonhalt','entry':3000+extra,'certificate':p}
                        else:proof={'kind':'halt','t':3000+extra+p['t']}
                        break
                if extra%64==0:
                    if s in seen:
                        proof={'kind':'cycle','entry':3000+seen[s],'period':extra-seen[s], 'state':[s[0],word(s[1],s[2]),s[3]]};break
                    seen[s]=extra
                if extra%2000==0:pattern.cache_clear()
                if extra<50000:s=step(s)
            if proof is None:proof={'kind':'unresolved','t':53000,'core_length':s[2]}
            cache[key]=proof
            print('NEW',n,i+1,'/',len(left),row['machine'],{k:v for k,v in proof.items() if k not in ('certificate','state')},flush=True)
        proof=cache[key];counts[proof['kind']]+=1
        results.append({'machine':row['machine'],**proof})
    (ROOT/f'ca_deep_all_{n}.json').write_text(json.dumps({'counts':dict(counts),'rows':results},separators=(',',':'))+'\n')
    print('COMPLETE',n,dict(counts),'seconds',time.monotonic()-started,flush=True)
