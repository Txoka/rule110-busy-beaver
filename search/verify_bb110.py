#!/usr/bin/env python3
"""Independent finite-cone verifier of results.json (no bb110 import).
Bit i is coordinate lo+i. Outer cells are discarded on every update.
"""
import json, math, collections, csv
from pathlib import Path
H='01101001101000'
# No evolved tail of spatial period <=5 can contain H.
assert all(any(H[i]!=H[i%d] for i in range(d,len(H))) for d in range(1,6))

def initial(m,T):
    l,c,r=m;lo=-2*T-24; hi=2*T+len(c)+24
    value=0
    for p in range(lo,hi):
        bit=l[p%len(l)] if p<0 else c[p] if p<len(c) else r[(p-len(c))%len(r)]
        value |= int(bit) << (p-lo)
    return value,lo,hi-lo

def matches(x,w):
    mask=(1<<(w-len(H)+1))-1
    for j,bit in enumerate(H):
        mask &= (x>>j) if bit=='1' else ~(x>>j)
    return mask

def target(x,lo,w):
    if x==0:return 'zero',None
    last=lo+x.bit_length()-1
    for l in ('1101','1110'):
        for b in range(last+1,last+5):
            z=sum((int(l[(p-b)%4]) << (p-lo)) for p in range(lo,min(b,lo+w)))
            if z==x:return l,b
    raise AssertionError('Nonhalting certificate has unexpected shape')

def main():
    data=json.loads((Path(__file__).resolve().parents[1]/'data/results_2_6.json').read_text())
    # Independently check the two recurrent infinite-tape types. A boundary at
    # b means l[(p-b)%4] for p<b and zero for p>=b.
    def cell(l,b,p): return int(l[(p-b)%4]) if p<b else 0
    for l,next_l,shift in [('1101','1110',1),('1110','1101',-1)]:
        sample=''.join(str(cell(l,0,p)) for p in range(-64,64))
        assert H not in sample
        for p in range(-60,60):
            a,b,c=[cell(l,0,q) for q in (p-1,p,p+1)]
            assert ((110>>(4*a+2*b+c))&1)==cell(next_l,shift,p)
    # The check covers both periodic far fields and every boundary neighborhood.
    summaries={}; certificates=[]
    for n,rows in data.items():
        N=int(n);assert len(rows)==math.comb(N,2)*2**N
        assert len({tuple(r['machine']) for r in rows})==len(rows)
        assert all(sum(map(len,r['machine']))==N and r['machine'][0] and r['machine'][2] for r in rows)
        count=collections.Counter();witnesses=[]
        maximum=max(r['t'] for r in rows if r['kind']=='halt')
        for row in rows:
            assert row['kind'] in ('halt','cycle')
            end=row['t'] if row['kind']=='halt' else row['start']
            x,lo,w=initial(row['machine'],max(end,1))
            for t in range(end+1):
                hits=matches(x,w)
                if hits:
                    assert row['kind']=='halt' and t==end
                    if t==maximum:
                        positions=[]
                        while hits:
                            k=(hits&-hits).bit_length()-1;positions.append(lo+k);hits &= hits-1
                        witnesses.append({'machine':row['machine'],'time':t,'positions':positions})
                    break
                assert t<end or row['kind']=='cycle'
                if t==end:
                    shape,boundary=target(x,lo,w)
                    count[shape]+=1
                    certificates.append({'N':N,'L':row['machine'][0],
                        'C':row['machine'][1],'R':row['machine'][2],
                        'entry_time':t,'shape':shape,'boundary':boundary})
                else:
                    # Rule 110: (center OR right) AND NOT(left AND center AND right).
                    x=(((x | (x>>1)) & ~((x<<1)&x&(x>>1)))>>1)&((1<<(w-2))-1)
                    lo+=1;w-=2
            count[row['kind']]+=1
        summaries[n]={'counts':dict(count),'maximum':maximum,'witnesses':witnesses}
        print(n,summaries[n],flush=True)
    with (Path(__file__).resolve().parents[1]/'data/nonhalting_certificates.csv').open('w') as out:
        writer=csv.DictWriter(out,fieldnames=['N','L','C','R','entry_time','shape','boundary'])
        writer.writeheader();writer.writerows(certificates)
    (Path(__file__).resolve().parents[1]/'data/verified_summary.json').write_text(json.dumps(summaries,indent=2)+'\n')
if __name__=='__main__': main()
