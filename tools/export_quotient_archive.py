#!/usr/bin/env python3
"""Export a complete raw Rule 110 census; preserve all unchecked quotient provenance.

Independent packed search, with exact halt times transferred only after comparing
translation-normalized whole periodic-tail tapes. Known dependencies and cutoff
survivors remain unresolved until checked nonhalting lemmas are supplied.
"""
import argparse
from collections import Counter
import json
from functools import lru_cache
from pathlib import Path
import re
import sys
import time

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--repo', type=Path, default=Path(__file__).resolve().parents[1])
    p.add_argument('--out-dir', type=Path, required=True)
    p.add_argument('--sizes', type=int, nargs='+', default=[11,12])
    a=p.parse_args()
    if set(a.sizes)-{11,12} or len(a.sizes)!=len(set(a.sizes)): p.error('choose distinct sizes 11 and 12')
    prelude=22
    repo=a.repo.resolve()
    sys.path.insert(0,str(repo/'search'))
    import search as ca
    replay=repo/'research/computational-frontier/rule110-size12-replay'
    if not replay.exists(): replay=repo/'rule110-size12-replay'
    dependencies=[tuple(row['machine']) for row in json.loads(
        (repo/'data/ca_deep_all_10.json').read_text())['rows']]
    source=(replay/'sweep.mjs').read_text()
    match=re.search(r'const known11 = (\[.*?\]);',source,re.S)
    if not match: raise ValueError('replay no longer exposes the archived size-11 dependency list')
    known11=json.loads(match[1])
    if len(set(dependencies)) != 1019 or len(dependencies) != 1019:
        raise ValueError('unexpected size-10 dependency census')
    if len(set(map(tuple,known11))) != 741 or len(known11) != 741:
        raise ValueError('unexpected size-11 dependency census')
    a.out_dir.mkdir(parents=True,exist_ok=True)
    @lru_cache(maxsize=16384)
    def empty_key(left, right):
        # A center with no cells can move right through a shared prefix of the
        # two tails. Choose the first genuine departure from the left tail.
        for j in range(len(left)*len(right)):
            if left[j % len(left)] != right[j % len(right)]:
                return ca.rotate(left,j),0,0,ca.rotate(right,j)
        left=min(ca.rotate(left,j) for j in range(len(left)))
        return left,0,0,left

    def index_key(state):
        return state if state[2] else empty_key(state[0],state[3])

    for n in a.sizes:
        start=time.monotonic()
        limit={11:1622,12:1822}[n]
        bound={11:1099,12:1694}[n]
        d=dependencies+(list(map(tuple,known11)) if n==12 else [])
        def trace(m):
            s=ca.canonical(m[0], ca.bits(m[1]), len(m[1]), m[2])
            for t in range(prelude+1):
                yield t,s
                if t<prelude: s=ca.step(s)
        indexed={}
        for m in d:
            for t,s in trace(m):
                if ca.has_h(s): raise ValueError(f'bad nonhalting dependency: {m}, {t}')
                indexed.setdefault(index_key(s), (m,t,True))
        outcomes={}
        rows=[]
        engine=ca.Search(limit-prelude)
        diagnostics=Counter()
        # Preserve archival sweep enumeration order (bits before splits).
        for b in range(2**n):
            w=f'{b:0{n}b}'
            for l in range(1,n):
                for r in range(l,n):
                    m=(w[:l],w[l:r],w[r:])
                    for t,s in trace(m):
                        if ca.has_h(s):
                            row={'kind':'halt','t':t}
                            diagnostics['early_halts']+=1
                            break
                        key=index_key(s)
                        match=indexed.get(key)
                        if match is not None:
                            target,u,smaller=match
                            link={'target':target,'source_time':t,'target_time':u,
                                  'basis':'translation_normalized_tape'}
                            if smaller:
                                row={'kind':'unresolved','quotient':link}
                                diagnostics['smaller_links']+=1
                            else:
                                result=outcomes[target]
                                if result['kind']=='halt':
                                    delay=result['t']-u
                                    if delay<0: raise ValueError('target halts before shared tape')
                                    row={'kind':'halt','t':t+delay,'quotient':link}
                                elif result['kind']=='cycle':
                                    row={'kind':'cycle','quotient':link}
                                else:
                                    row={'kind':'unresolved','quotient':link}
                                diagnostics['same_size_links']+=1
                            break
                        if t==prelude:
                            indexed[key]=(m,t,False)
                            row=engine.run(ca.serial(s))
                            if row['kind']=='halt': row['t']+=t
                            elif row['kind']=='cycle': row['start']+=t
                            else:
                                row={'kind':'unresolved','t':limit}
                            outcomes[m]=row
                            diagnostics['roots']+=1
                    rows.append({'machine':m,**row})
        expected_partitions = {
            11: {'roots':3017,'same_size_links':98495,'smaller_links':3151,'early_halts':7977},
            12: {'roots':6191,'same_size_links':192966,'smaller_links':51216,'early_halts':19963},
        }
        if diagnostics != expected_partitions[n]:
            raise ValueError(f'partition differs from the original replay: {diagnostics}')
        counts=Counter(row['kind'] for row in rows)

        peak=max(row['t'] for row in rows if row['kind']=='halt')
        if len(rows) != n*(n-1)//2*2**n or peak != bound or counts['halt'] != {11:89583,12:210581}[n]:
            raise ValueError(f'census mismatch size={n} rows={len(rows)} max={peak}')
        known={tuple(row['machine']):row for row in rows}
        dependencies_set=set(d)
        # Only replayed roots and earlier dependencies may be link targets.
        for row in rows:
            if 'quotient' not in row: continue
            link=row['quotient']; m=row['machine']; target=link['target']
            t,u=link['source_time'],link['target_time']
            if t>prelude or u>prelude: raise ValueError('invalid link time')
            if target not in dependencies_set and ('quotient' in known[target] or m == target):
                raise ValueError('invalid representative')
        info={'N':n,'counts':dict(counts),'maximum_observed':peak,'limit':limit,
              'prelude':prelude,'witnesses':[row['machine'] for row in rows
              if row['kind']=='halt' and row['t']==peak],
              'representative_counts':dict(Counter(x['kind'] for x in outcomes.values())),
              'quotient_counts':dict(diagnostics),'seconds':round(time.monotonic()-start,3)}
        out=a.out_dir/f'size_{n}.json'
        tmp=out.with_suffix('.tmp')
        tmp.write_text(json.dumps({'summary':info,'rows':rows},separators=(',',':'))+'\n')
        tmp.replace(out)
        print(json.dumps(info),flush=True)

if __name__=='__main__': main()
