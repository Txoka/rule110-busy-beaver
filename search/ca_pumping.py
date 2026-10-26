#!/usr/bin/env python3
"""Exact one-parameter growing-word certificates for Rule 110.
Families are L^infinity U V^k W R^infinity, k>=0. Every step is a
symbolic identity; no extrapolation from a simulation cutoff is used.
"""
import sys,json,argparse,time
from pathlib import Path
from collections import Counter
ROOT=Path(__file__).resolve().parents[1]/'data'
sys.path.insert(0,str(ROOT.parent/'search'))
from search import bits,word,primitive,rotate,tail_step,pattern,step,canonical,has_h

def raw_step(l,c,r):
    v=bits(c);k=len(c)
    x=int(l[-2%len(l)])|(int(l[-1])<<1)|(v<<2)|(int(r[0])<<(k+2))|(int(r[1%len(r)])<<(k+3))
    value=(((x|(x>>1))&~((x<<1)&x&(x>>1)))>>1)&((1<<(k+2))-1)
    return rotate(tail_step(l),-1),word(value,k+2),rotate(tail_step(r),1)

def periodic_full(v):
    return ''.join(str((110>>(4*int(v[i-1])+2*int(v[i])+int(v[(i+1)%len(v)])))&1) for i in range(len(v)))

def template_step(s):
    l,u,v,w,r=s
    if not u or not w or u[-1]!=v[-1] or w[0]!=v[0]:return None
    ll,c,rr=raw_step(l,u+w,r)
    a,b=c[:len(u)+1],c[len(u)+1:]
    # A defect in each fixed part prevents trimming from eating a variable
    # number of repeated blocks. Therefore both trims are independent of k.
    i=0
    while i<len(a) and a[i]==ll[i%len(ll)]:i+=1
    if i==len(a):return None
    j=0
    while j<len(b) and b[-1-j]==rr[(-1-j)%len(rr)]:j+=1
    if j==len(b):return None
    return (rotate(ll,i%len(ll)),a[i:],periodic_full(v),b[:-j] if j else b,rotate(rr,(-j)%len(rr)))

def safe(s):
    l,u,v,w,r=s
    # Every H-window through a variable run is represented after at most
    # ceil((|H|-1)/|V|)+1 copies. Check the shorter boundary interactions too.
    for k in range((13+len(v)-1)//len(v)+2):
        c=u+v*k+w
        if has_h((l,bits(c),len(c),r)):return False
    return True

def same_insertions(base,a,x,b,y):
    if len(x)!=len(y):return False
    if a>b:a,x,b,y=b,y,a,x
    middle=base[a:b]
    # x middle = middle y implies x^k middle = middle y^k for every k.
    return x+middle==middle+y

def certify(initial,T):
    if not safe(initial):return None
    s=initial
    for j in range(T):
        s=template_step(s)
        if s is None or not safe(s):return None
    l,u,v,w,r=initial;ll,uu,vv,ww,rr=s
    desired=u+v+w
    if (l,r)!=(ll,rr) or uu+ww!=desired:return None
    if not same_insertions(desired,len(uu),vv,len(u),v):return None
    return {'kind':'growing_word','period':T,'template':list(initial)}

def insertion(a,b):
    l,va,ka,r=a;ll,vb,kb,rr=b
    p=kb-ka
    if (l,r)!=(ll,rr) or p<=0:return None
    mask=(1<<ka)-1
    d=(va^vb)&mask
    prefix=(d&-d).bit_length()-1 if d else ka
    d=va^(vb>>p)
    suffix=ka-d.bit_length()
    lo=ka-suffix;hi=prefix
    if lo>hi:return None
    cut=(lo+hi)//2
    c=word(va,ka);v=word((vb>>cut)&((1<<p)-1),p)
    if c[:cut]+v+c[cut:]!=word(vb,kb):return None
    if not cut or cut==ka:return None
    return (l,c[:cut],v,c[cut:],r)

def find(s,max_period=210):
    original=s
    for T in range(1,max_period+1):
        s=step(s)
        if has_h(s):return {'kind':'halt_later','t':T}
        initial=insertion(original,s)
        if initial:
            proof=certify(initial,T)
            if proof:return proof
    return None

def main():
    ap=argparse.ArgumentParser();ap.add_argument('--sizes',nargs='+',type=int,default=[8]);ap.add_argument('--period',type=int,default=210);args=ap.parse_args()
    cache={}
    for n in args.sizes:
        source=json.loads((ROOT/f'size_{n}.json').read_text())
        results=[];counts=Counter();started=time.monotonic()
        survivors=[r for r in source['rows'] if r['kind']=='unresolved']
        for i,row in enumerate(survivors):
            l,c,r=row['state'];key=(l,c,r)
            if key not in cache:cache[key]=find((l,bits(c),len(c),r),args.period)
            proof=cache[key]
            result={'machine':row['machine'],'entry':row['t'],'proof':proof}
            results.append(result);counts[proof['kind'] if proof else 'unresolved']+=1
            if (i+1)%100==0:print(n,i+1,'of',len(survivors),dict(counts),'seconds',time.monotonic()-started,flush=True)
        (ROOT/f'ca_growth_{n}.json').write_text(json.dumps({'counts':dict(counts),'rows':results},separators=(',',':'))+'\n')
        print('COMPLETE',n,dict(counts),'seconds',time.monotonic()-started,flush=True)
if __name__=='__main__':main()
