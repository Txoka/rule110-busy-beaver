#!/usr/bin/env python3
"""Independent finite-cone checks: full proof at size 7; frontier witnesses."""
import sys,json,math
from pathlib import Path
from collections import Counter
ROOT=Path(__file__).resolve().parents[1]/'data'
sys.path.insert(0,str(ROOT.parent/'search'))
from verify_bb110 import initial,matches,target
H='01101001101000'

def evolve(x,w):return (((x|(x>>1))&~((x<<1)&x&(x>>1)))>>1)&((1<<(w-2))-1)
def verify(row,n):
    end=row['t'] if row['kind']=='halt' else row['start']
    # Tails have period at most n-1 and cannot contain H for n<=13.
    assert n<=13
    assert all(any(H[i]!=H[i%d] for i in range(d,len(H))) for d in range(1,n))
    # Margins must also suffice to compare period-4 target tails with all
    # original periods <=n-1. 24 >= lcm(4,p) for p<=6 (size 7).
    if row['kind']=='cycle':assert n<=7
    x,lo,w=initial(row['machine'],max(end,1))
    for t in range(end+1):
        hit=matches(x,w)
        if hit:
            assert row['kind']=='halt' and t==end
            return {'time':t,'first_position':lo+(hit&-hit).bit_length()-1}
        assert t<end or row['kind']=='cycle'
        if t==end:return {'type':target(x,lo,w)[0]}
        x=evolve(x,w);lo+=1;w-=2

def main():
    data=json.loads((ROOT/'size_7.json').read_text());rows=data['rows']
    assert len(rows)==math.comb(7,2)*2**7==2688
    assert len({tuple(r['machine']) for r in rows})==len(rows)
    counts=Counter()
    for row in rows:
        assert row['kind'] in ('halt','cycle')
        assert all(set(s)<={'0','1'} for s in row['machine'])
        assert row['machine'][0] and row['machine'][2] and sum(map(len,row['machine']))==7
        result=verify(row,7);counts[row['kind']]+=1
        if row['kind']=='cycle':counts[result['type']]+=1
    output={'7':{'counts':dict(counts),'exact':455}}
    print('Size 7 fully verified',dict(counts),flush=True)
    for n in (7,8,9,10):
        path=ROOT/f'size_{n}.json'
        if not path.exists():continue
        d=json.loads(path.read_text());mx=d['summary']['maximum_observed'];verified=[]
        for r in d['rows']:
            if r['kind']=='halt' and r['t']==mx:verified.append({'machine':r['machine'],**verify(r,n)})
        output.setdefault(str(n),{})['verified_maximum_witnesses']=verified
        print(n,'verified witness time',mx,'witnesses',len(verified),flush=True)
    (ROOT/'independent_verification.json').write_text(json.dumps(output,indent=2)+'\n')
if __name__=='__main__':main()
