#!/usr/bin/env python3
"""Independent finite-cone and symbolic-template check of the CA proofs.
Truth-table bit masks replace the search engine's Boolean expression.
No imports from either CA search or pumping discovery implementation.
"""
import json,math,time,sys
from pathlib import Path
from collections import Counter
ROOT=Path(__file__).resolve().parents[1]/'data'
H='01101001101000'

def update(x,w):
    a=x>>2;b=x>>1;c=x;y=0
    for i in (1,2,3,5,6):y|=(a if i&4 else ~a)&(b if i&2 else ~b)&(c if i&1 else ~c)
    return y&((1<<(w-2))-1)
def hit(x,w):
    m=(1<<(w-13))-1
    for j,c in enumerate(H[::-1]):
        m&=(x>>j) if c=='1' else ~(x>>j)
        if not m:return False
    return bool(m)
def periodic(s,start,length):
    start%=len(s)
    return (s*((start+length+len(s)-1)//len(s)))[start:start+length]
def match_target(row,lo,m,T,target):
    l,c,r=target;cl=len(c)
    pad=2*max(len(l),len(r))
    low=-T-pad;high=len(m[1])+T-cl+pad
    start=max(0,low-lo)
    while True:
        j=row.find(c,start)
        if j<0 or j+lo>high:return False
        b=lo+j
        if row[:j]==periodic(l,lo-b,j) and row[j+cl:]==periodic(r,0,len(row)-j-cl):return True
        start=j+1

def root_key(m):
    # Normalize only the tiny *initial* description, using literal strings.
    l,c,r=m
    def prim(s):return next(s[:d] for d in range(1,len(s)+1) if len(s)%d==0 and s[:d]*(len(s)//d)==s)
    l=prim(l);r=prim(r)
    while c and c[0]==l[0]:c=c[1:];l=l[1:]+l[:1]
    while c and c[-1]==r[-1]:c=c[:-1];r=r[-1:]+r[:-1]
    if not c and l==r:l=r=min(l[i:]+l[:i] for i in range(len(l)))
    return l,c,r
reached=set()
def reaches(m,T,target=None,halts=False):
    key=(root_key(m),T,tuple(target) if target else None,halts)
    if key in reached:return
    margin=128;lo=-2*T-margin;hi=2*T+len(m[1])+margin
    l,c,r=m
    row=''.join(l[p%len(l)] if p<0 else c[p] if p<len(c) else r[(p-len(c))%len(r)] for p in range(lo,hi))
    x=int(row,2);w=len(row)
    assert all(any(H[i]!=H[i%d] for i in range(d,14)) for d in range(1,max(len(l),len(r))+1))
    for t in range(T+1):
        h=hit(x,w)
        if halts and t==T:assert h
        else:assert not h
        if t<T:x=update(x,w);w-=2;lo+=1
    if target:
        assert match_target(format(x,f'0{w}b'),lo,m,T,target),(m,T,target[:1],len(target[1]))
    reached.add(key)

def prim(s):return next(s[:d] for d in range(1,len(s)+1) if len(s)%d==0 and s[:d]*(len(s)//d)==s)
def rot(s,i):
    i%=len(s);return s[i:]+s[:i]
def periodic_update(s):
    return ''.join(str((110>>(4*int(s[i-1])+2*int(s[i])+int(s[(i+1)%len(s)])))&1) for i in range(len(s)))
def template_step(s):
    l,u,v,w,r=s
    assert u and w and u[-1]==v[-1] and w[0]==v[0]
    pad=periodic(l,-2,2)+u+w+periodic(r,0,2)
    raw=format(update(int(pad,2),len(pad)),f'0{len(pad)-2}b')
    ll=rot(prim(periodic_update(l)),-1);rr=rot(prim(periodic_update(r)),1)
    left=raw[:len(u)+1];right=raw[len(u)+1:]
    i=0
    while i<len(left) and left[i]==ll[i%len(ll)]:i+=1
    assert i<len(left)
    j=0
    while j<len(right) and right[-j-1]==rr[(-j-1)%len(rr)]:j+=1
    assert j<len(right)
    return rot(ll,i),left[i:],periodic_update(v),right[:-j] if j else right,rot(rr,-j)

def template_safe(s):
    l,u,v,w,r=s
    for k in range(math.ceil(13/len(v))+2):
        test=l*(2+14//len(l))+u+v*k+w+r*(2+14//len(r))
        assert H not in test

growth_checked=set();cycles_checked=set()
def growth(p):
    key=(p['period'],tuple(p['template']))
    if key in growth_checked:return
    s=tuple(p['template']);l,u,v,w,r=s
    template_safe(s)
    for _ in range(p['period']):s=template_step(s);template_safe(s)
    ll,uu,vv,ww,rr=s
    base=u+v+w
    assert (l,r)==(ll,rr) and uu+ww==base
    a,x,b,y=len(uu),vv,len(u),v
    if a>b:a,x,b,y=b,y,a,x
    assert len(x)==len(y) and x+base[a:b]==base[a:b]+y
    growth_checked.add(key)

def main():
    output={}
    for n in (8,9,10):
        started=time.monotonic()
        base=json.loads((ROOT/f'size_{n}.json').read_text())['rows']
        grow=json.loads((ROOT/f'ca_growth_{n}.json').read_text())['rows']
        lookup={tuple(r['machine']):r for r in base};counts=Counter()
        assert len(base)==math.comb(n,2)*2**n and len(lookup)==len(base)
        for row in base:
            m=tuple(row['machine'])
            assert sum(map(len,m))==n and m[0] and m[2] and all(set(s)<={'0','1'} for s in m)
            if row['kind']=='halt':reaches(m,row['t'],halts=True);counts['halt']+=1
            elif row['kind']=='cycle':
                state=tuple(row['state']);reaches(m,row['start'],target=state)
                key=(state,row['period'])
                if key not in cycles_checked:
                    reaches(state,row['period'],target=state);cycles_checked.add(key)
                counts['nonhalt']+=1
        for j,row in enumerate(grow):
            original=lookup[tuple(row['machine'])];assert original['kind']=='unresolved'
            p=row['proof']
            if p:
                assert p['kind']=='growing_word'
                growth(p)
                l,u,v,w,r=p['template']
                reaches(tuple(row['machine']),row['entry'],target=(l,u+w,r))
                counts['nonhalt']+=1
            else:counts['unresolved']+=1
        assert sum(counts.values())==len(base)
        output[n]={'counts':dict(counts),'verified_maximum_witness':max(r['t'] for r in base if r['kind']=='halt'),
                   'unique_growth_certificates_checked_total':len(growth_checked),'seconds':time.monotonic()-started}
        print('VERIFIED CA',n,output[n],flush=True)
    (ROOT/'ca_verified.json').write_text(json.dumps(output,indent=2)+'\n')
if __name__=='__main__':main()
