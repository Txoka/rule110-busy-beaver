#!/usr/bin/env python3
"""Cook-2009 compilation size upper bound for the pinned K215 machine.
This computes a size bound, not the fully expanded Rule 110 bitstrings.
Python 3 standard library only. See derivation.md for the mathematical argument.
"""
import hashlib,json
from collections import Counter
from pathlib import Path
ROOT=Path(__file__).resolve().parent
TABLE_SHA='fdbcef0825886035c3091c8537a69535bc96f9e265f0ae45863543d40ae70090'

def read_table():
    raw=(ROOT/'k215.tm').read_bytes()
    assert hashlib.sha256(raw).hexdigest()==TABLE_SHA
    rows=[line.split() for line in raw.decode().splitlines() if not line.startswith('#')]
    table={(int(q),int(a)+1):(int(b)+1,d,int(n)) for q,a,b,d,n in rows}
    assert len(rows)==len(table)==430
    assert set(table)=={(q,a) for q in range(215) for a in (1,2)}
    assert all(b in (1,2) and d in ('L','R') and 0<=n<=215 for b,d,n in table.values())
    return table

def tag_rules(table,m):
    # Symbols are tuples; σ1 is blank and σ2 is one. The boundary σ3/σ4
    # rules specialize Cook's formula to period-one blank tails.
    rules={}
    sym=lambda k,q,j=None:(k,q) if j is None else (k,q,j)
    for q in range(m):
        for k in ('H','L','R'):
            rules[sym(k,q)]=[sym(k,q,j) for j in range(1,5)]
        rules[sym('Rstar',q)]=[sym('R',q)]*4
        for j in (1,2):
            write,dest,n=table[q,j]
            if n==m:
                for k in ('H','L','R'):rules[sym(k,q,j)]=[]
            else:
                h=[sym('H',n)]*j
                ext=4*(4-write)
                rules[sym('H',q,j)]=([sym('Rstar',n)]*ext+h if dest=='L'
                                      else h+[sym('L',n)]*ext)
                rules[sym('L',q,j)]=[sym('L',n)]*(1 if dest=='L' else 16)
                rules[sym('R',q,j)]=[sym('R',n)]*(16 if dest=='L' else 1)
        rules[sym('H',q,3)]=[sym('H',q)]*6+[sym('L',q)]*4
        rules[sym('H',q,4)]=[sym('H',q)]*7
        for k in ('L','R'):
            for j in (3,4):rules[sym(k,q,j)]=[sym(k,q)]*4
    assert len(rules)==16*m
    assert all(s in rules for rhs in rules.values() for s in rhs)
    return rules

def main():
    table=read_table();m=215
    rules=tag_rules(table,m)
    lengths=[len(rhs) for rhs in rules.values()]
    # Independent scalar census of all right-hand sides.
    scalar=49*m+sum(0 if n==m else 4*(4-write)+j+17
                    for (q,j),(write,d,n) in table.items())
    S=sum(lengths);assert S==scalar==22867
    assert max(lengths)<=16
    q=6*((len(rules)+5)//6)
    A=sum(n>0 for n in lengths);E=4*q-A
    assert (q,A,E)==(3444,3437,10339)
    initial_tag=[('H',0)]*4+[('L',0)]*4
    assert all(s in rules for s in initial_tag)
    # Each tag symbol becomes q CTS bits, exactly one Y and q-1 Ns.
    Y=S;N=(q-1)*S;T=len(initial_tag)*q
    v=76*Y+80*N+60*A+43*E
    # Right-word block counts. Moving its first K to the end changes no count.
    right_blocks={'I':2*Y+N-A,'J':N,'K':A,'H':A,'L':E}
    bounds=json.loads((ROOT/'block_bounds.json').read_text())
    W={k:r['maximum_row_bits'] for k,r in bounds.items()}
    assert W==dict(zip('ABCDEFGHIJKL',(28,35,146,44,378,348,374,236,222,252,338,273)))
    # Left word repeats three times to close its three-phase seam.
    left=3*((v+36)*W['A']+4*W['B'])
    # A CTS tape bit contributes E/F and D, with its last D replaced by G.
    tape_Y=len(initial_tag);tape_N=T-tape_Y
    center=W['C']+tape_N*W['E']+tape_Y*W['F']+(T-1)*W['D']+W['G']
    # A right-word seam translation acts on Z/30Z; 30 repeats always close it.
    right=30*sum(count*W[k] for k,count in right_blocks.items())
    result={'source_table_sha256':TABLE_SHA,'tm_working_states':m,
      'tag_alphabet_before_padding':len(rules),'tag_alphabet_after_padding':q,
      'tag_total_output_symbols':S,'tag_output_length_histogram':dict(sorted(Counter(lengths).items())),
      'cts_appendants':4*q,'nonempty_appendants':A,'empty_appendants':E,
      'cts_program_Y':Y,'cts_program_N':N,'cts_initial_tape_bits':T,
      'ossifier_spacing_v':v,'right_blocks_per_program_cycle':right_blocks,
      'left_bits_upper_bound':left,'center_bits_upper_bound':center,
      'right_bits_upper_bound':right,'total_bits_upper_bound':left+center+right}
    assert result['total_bits_upper_bound']==1649266676210
    (ROOT/'bound.json').write_text(json.dumps(result,indent=2)+'\n')
    print(json.dumps(result,indent=2))
if __name__=='__main__':main()
