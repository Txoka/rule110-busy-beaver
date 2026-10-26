#!/usr/bin/env python3
"""Exact periodic-tail Rule 110 search using integer finite centers.
State (left period, finite-center bits, center length, right period).
Bit i is the i-th cell from the left. State equality implies tape equality
up to a translation, so an H-free repeated state proves nonhalting.
"""
import argparse,itertools,json,math,time
from functools import lru_cache
from pathlib import Path
from collections import Counter
H='01101001101000'
ROOT=Path(__file__).resolve().parents[1]/'data'

def bits(s):return sum((c=='1')<<i for i,c in enumerate(s))
def word(v,k):return ''.join(str((v>>i)&1) for i in range(k))
@lru_cache(None)
def primitive(s):return next(s[:d] for d in range(1,len(s)+1) if len(s)%d==0 and s[:d]*(len(s)//d)==s)
@lru_cache(None)
def rotate(s,i):
    i%=len(s);return s[i:]+s[:i]
@lru_cache(None)
def tail_step(s):
    p=len(s)
    return primitive(''.join(str((110>>(4*int(s[i-1])+2*int(s[i])+int(s[(i+1)%p])))&1) for i in range(p)))
@lru_cache(maxsize=100000)
def pattern(s,k):
    if not k:return 0
    p=len(s);v=bits(s);size=p
    while size<k:v|=v<<size;size*=2
    return v&((1<<k)-1)
def canonical(l,v,k,r):
    l=primitive(l);r=primitive(r)
    mismatch=v^pattern(l,k)
    trim=(mismatch&-mismatch).bit_length()-1 if mismatch else k
    v>>=trim;k-=trim;l=rotate(l,trim%len(l))
    mismatch=v^pattern(rotate(r,(-k)%len(r)),k)
    keep=mismatch.bit_length()
    r=rotate(r,(-(k-keep))%len(r));k=keep;v&=(1<<k)-1
    if not k and l==r:l=r=min(rotate(l,i) for i in range(len(l)))
    return l,v,k,r

def step(s):
    l,v,k,r=s
    x=int(l[-2%len(l)])|(int(l[-1])<<1)|(v<<2)|(int(r[0])<<(k+2))|(int(r[1%len(r)])<<(k+3))
    v=(((x|(x>>1))&~((x<<1)&x&(x>>1)))>>1)&((1<<(k+2))-1)
    return canonical(rotate(tail_step(l),-1),v,k+2,rotate(tail_step(r),1))

def has_h(s):
    l,v,k,r=s
    a=((13+len(l))//len(l)+1)*len(l)
    b=((13+len(r))//len(r)+1)*len(r)
    x=pattern(l,a)|(v<<a)|(pattern(r,b)<<(a+k))
    match=(1<<(a+k+b-13))-1
    for j,c in enumerate(H):
        match&=(x>>j) if c=='1' else ~(x>>j)
        if not match:return False
    return bool(match)

def machines(n):
    for a in range(1,n):
        for c in range(n-a):
            for value in range(1<<n):
                s=f'{value:0{n}b}';yield s[:a],s[a:a+c],s[a+c:]
def serial(s):return [s[0],word(s[1],s[2]),s[3]]

class Search:
    def __init__(self,limit,cache_cap=300000):
        self.limit=limit;self.cache={};self.cap=cache_cap
    def run(self,m):
        s=canonical(m[0],bits(m[1]),len(m[1]),m[2]);path=[];seen={};terminal=None
        for t in range(self.limit+1):
            if s in self.cache:
                kind,d,p,target=self.cache[s];terminal=(kind,d,p,target);break
            if has_h(s):terminal=('halt',0,0,None);break
            if s in seen:
                j=seen[s];p=t-j
                # Every point on the cycle is already recurrent at time zero.
                for z in path[j:]:
                    if len(self.cache)<self.cap:self.cache[z]=('cycle',0,p,z)
                path=path[:j];terminal=('cycle',0,p,s);break
            if t==self.limit:
                return {'kind':'unresolved','t':t,'core_length':s[2],'state':serial(s)}
            seen[s]=t;path.append(s);s=step(s)
        kind,d,p,target=terminal
        for z in reversed(path):
            d+=1
            if len(self.cache)<self.cap:self.cache[z]=(kind,d,p,target)
        if kind=='halt':return {'kind':kind,'t':d}
        return {'kind':kind,'start':d,'period':p,'state':serial(target)}

def main():
    ap=argparse.ArgumentParser();ap.add_argument('--sizes',nargs='+',type=int,default=[7,8,9,10]);ap.add_argument('--limit',type=int,default=3000);ap.add_argument('--out-dir',type=Path,default=ROOT.parent/'runs/search');args=ap.parse_args();args.out_dir.mkdir(parents=True,exist_ok=True)
    engine=Search(args.limit)
    for n in args.sizes:
        started=time.monotonic();rows=[]
        for m in machines(n):rows.append({'machine':m,**engine.run(m)})
        assert len(rows)==math.comb(n,2)*2**n
        counts=Counter(row['kind'] for row in rows);mx=max((r['t'] for r in rows if r['kind']=='halt'),default=0)
        summary={'N':n,'counts':dict(counts),'maximum_observed':mx,'witnesses':[r['machine'] for r in rows if r['kind']=='halt' and r['t']==mx],
            'max_cycle_entry':max((r['start'] for r in rows if r['kind']=='cycle'),default=0),'max_cycle_period':max((r['period'] for r in rows if r['kind']=='cycle'),default=0),
            'limit':args.limit,'seconds':time.monotonic()-started,'cache_size':len(engine.cache)}
        (args.out_dir/f'size_{n}.json').write_text(json.dumps({'summary':summary,'rows':rows},separators=(',',':'))+'\n')
        print(json.dumps(summary),flush=True)
        if counts['unresolved']:print('First survivors:',[r['machine'] for r in rows if r['kind']=='unresolved'][:20],flush=True)
if __name__=='__main__':main()
