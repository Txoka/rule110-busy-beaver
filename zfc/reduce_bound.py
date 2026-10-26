#!/usr/bin/env python3
"""Smaller BB_110 unprovability size bound; no expanded CA strings required.
Prune unreachable tag symbols, quotient by a production congruence, and use
an unreachable dummy production to close the right seam in one program cycle.
"""
import json,math
from pathlib import Path
from bound import read_table,tag_rules
ROOT=Path(__file__).resolve().parent

def reduce(rules,initial):
    reachable=set(initial)
    while True:
        new=reachable|{y for x in reachable for y in rules[x]}
        if new==reachable:break
        reachable=new
    rules={x:rhs for x,rhs in rules.items() if x in reachable}
    classes={x:0 for x in rules}
    rounds=0
    while True:
        signatures={};new={}
        for x,rhs in rules.items():
            sig=tuple(classes[y] for y in rhs)
            new[x]=signatures.setdefault(sig,len(signatures))
        rounds+=1
        if new==classes:break
        classes=new
    reduced={}
    for x,rhs in rules.items():
        image=[classes[y] for y in rhs]
        if classes[x] in reduced:assert reduced[classes[x]]==image
        reduced[classes[x]]=image
    init=[classes[x] for x in initial]
    # Independent local certificate: h(P(x)) = Q(h(x)) for every reachable x.
    assert len(reduced)==len(set(classes.values()))
    for x,rhs in rules.items():assert [classes[y] for y in rhs]==reduced[classes[x]]
    return rules,classes,reduced,init,rounds

def main():
    source=tag_rules(read_table(),215)
    original_initial=[('H',0)]*4+[('L',0)]*4
    reachable,classes,reduced,initial,rounds=reduce(source,original_initial)
    assert len(reachable)==3270 and len(reduced)==2304
    assert sum(map(len,reduced.values()))==15701
    # Index 0 is H_start's class; its rule is nonempty, as Cook requires.
    assert initial[0]==0 and reduced[0]
    original_classes=len(reduced)
    q=6*((original_classes+5)//6)
    if q==original_classes:q+=6
    # Add six unused symbols. One has four copies of existing symbol 0 as its
    # RHS. This production is never used, but tunes the geometric program phase.
    for x in range(original_classes,q):reduced[x]=[]
    reduced[original_classes]=[0]*4
    assert all(y<original_classes for rhs in reduced.values() for y in rhs)
    assert all(x<original_classes for x in initial)
    S=sum(map(len,reduced.values()));a=sum(bool(rhs) for rhs in reduced.values());e=4*q-a
    assert (q,S,a,e)==(2310,15705,2304,6936)
    Y=S;N=(q-1)*S
    blocks={'I':2*Y+N-a,'J':N,'K':a,'H':a,'L':e}
    seam=json.loads((ROOT/'seam_certificate.json').read_text())
    assert seam['pair_phase_checks']==2430
    delta=seam['seam_phase_shifts_mod_30']
    phase=sum(blocks[k]*delta[k] for k in blocks)%30
    repeats=30//math.gcd(30,phase)
    assert phase==0 and repeats==1
    widths={k:r['maximum_row_bits'] for k,r in json.loads((ROOT/'block_bounds.json').read_text()).items()}
    assert all(widths[k]==v for k,v in seam['standard_block_max_widths'].items())
    v=76*Y+80*N+60*a+43*e
    left=3*((v+36)*widths['A']+4*widths['B'])
    T=len(initial)*q
    center=widths['C']+(T-len(initial))*widths['E']+len(initial)*widths['F']+(T-1)*widths['D']+widths['G']
    right=repeats*sum(blocks[k]*widths[k] for k in blocks)
    result={'reachable_tag_symbols':len(reachable),'quotient_symbols':original_classes,
        'refinement_rounds':rounds,'padded_alphabet':q,'tag_output_symbols':S,
        'nonempty_appendants':a,'empty_appendants':e,'spacing_v':v,
        'right_block_counts':blocks,'right_phase_shift':phase,'right_program_repeats':repeats,
        'left_bits_upper_bound':left,'center_bits_upper_bound':center,
        'right_bits_upper_bound':right,'total_bits_upper_bound':left+center+right,
        'previous_bound':1649266676210,'reduction_factor':1649266676210/(left+center+right)}
    assert result['total_bits_upper_bound']==261029312438
    cert={'deletion_number':4,'alphabet_size':q,'initial':initial,
        'original_to_quotient':[[list(x),c] for x,c in classes.items()],
        'productions':[reduced[x] for x in range(q)]}
    (ROOT/'reduced_tag.json').write_text(json.dumps(cert,separators=(',',':'))+'\n')
    (ROOT/'optimized_bound.json').write_text(json.dumps(result,indent=2)+'\n')
    print(json.dumps(result,indent=2))
if __name__=='__main__':main()
