#!/usr/bin/env python3
"""Untrusted finite graph compilation. Every edge and label is checked by Lean."""
import argparse,gzip,json,sys,time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'search'))
import search as engine

def normalize(l,c,r):
    l=engine.primitive(l);r=engine.primitive(r);i=0
    while i<len(c) and c[i]==l[i%len(l)]:i+=1
    c=c[i:];l=engine.rotate(l,i);offset=i;j=0
    while j<len(c) and c[-1-j]==r[(-1-j)%len(r)]:j+=1
    if j:c=c[:-j];r=engine.rotate(r,-j)
    if not c and l==r:
        index=min(range(len(l)),key=lambda n:engine.rotate(l,n));l=r=engine.rotate(l,index);offset+=index
    return (l,c,r),offset

def successor(s):
    l,c,r=s;k=len(c);v=engine.bits(c)
    x=int(l[-2%len(l)])|(int(l[-1])<<1)|(v<<2)|(int(r[0])<<(k+2))|(int(r[1%len(r)])<<(k+3))
    v=(((x|(x>>1))&~((x<<1)&x&(x>>1)))>>1)&((1<<(k+2))-1)
    target,offset=normalize(engine.rotate(engine.tail_step(l),-1),engine.word(v,k+2),engine.rotate(engine.tail_step(r),1))
    return target,1-offset

def hit(s):
    l,c,r=s;a=((14+len(l)-1)//len(l)+1)*len(l);b=((14+len(r)-1)//len(r)+1)*len(r)
    j=(l*(a//len(l))+c+r*(b//len(r))).find(engine.H)
    return None if j<0 else j-a

def at(s,i):
    l,c,r=s
    return int(l[i%len(l)] if i<0 else c[i] if i<len(c) else r[(i-len(c))%len(r)])

def verify_edge(s,t,d):
    p=len(s[0])*len(s[2])*len(t[0])*len(t[2]);lo=min(-1,-d)-p;hi=max(len(s[1])+1,len(t[1])-d)+p
    assert all(((110>>(4*at(s,i-1)+2*at(s,i)+at(s,i+1)))&1)==at(t,i+d) for i in range(lo,hi))

def array(xs):return '#['+','.join(xs)+']'
def word(s):return '['+','.join('true' if b=='1' else 'false' for b in s)+']'
def config(s):return '⟨'+array('true' if b=='1' else 'false' for b in s[0])+f',⟨{len(s[1])},{engine.bits(s[1])}⟩,'+array('true' if b=='1' else 'false' for b in s[2])+'⟩'
def machine(s):return '⟨'+','.join(word(x) for x in s)+'⟩'
def integer(n):return str(n) if n>=0 else f'({n})'

def main():
    ap=argparse.ArgumentParser();ap.add_argument('--max-size',type=int,default=7);ap.add_argument('--skip-python-edge-check',action='store_true');args=ap.parse_args()
    started=time.monotonic();states=[];indices={};nodes=[];machines={};witnesses={}
    def add(s):
        s=tuple(s)
        if s not in indices:indices[s]=len(states);states.append(s)
        return indices[s]
    for n in range(2,args.max_size+1):
        machines[n]=[tuple(m) for m in engine.machines(n)]
        for m in machines[n]:add(m)
    if args.max_size>=7:
        for n in (8,9,10):
            d=json.loads((ROOT/f'data/size_{n}.json').read_text());witnesses[n]=tuple(d['summary']['witnesses'][0]);add(witnesses[n])
    i=0
    while i<len(states):
        s=states[i];pos=hit(s)
        if pos is not None:nodes.append({'next':0,'delta':0,'label':0,'hit':pos})
        else:
            t,delta=successor(s)
            if not args.skip_python_edge_check:verify_edge(s,t,delta)
            nodes.append({'next':add(t),'delta':delta,'label':None,'hit':0})
        i+=1
        if len(states)>250000:raise RuntimeError('finite graph discovery limit; no proof claimed')
    assigned={i for i,n in enumerate(nodes) if n['label']==0}
    for start in range(len(nodes)):
        trail=[];seen=set();i=start
        while i not in assigned and i not in seen:
            seen.add(i);trail.append(i);i=nodes[i]['next']
        value=nodes[i]['label'] if i in assigned else None
        for j in reversed(trail):
            value=None if value is None else value+1;nodes[j]['label']=value;assigned.add(j)
    assert len(assigned)==len(nodes)
    out=ROOT/'lean/Rule110/Generated';out.mkdir(parents=True,exist_ok=True);imports=[]
    for page,start in enumerate(range(0,len(nodes),128)):
        name=f'Page{page:03d}';imports.append('Rule110.Generated.'+name)
        lines=['import Rule110.Machine','namespace Rule110.Generated']
        for i in range(start,min(start+128,len(nodes))):
            n=nodes[i];label='none' if n['label'] is None else f'(some {n["label"]})'
            lines += [f'noncomputable def state{i} : Configuration := {config(states[i])}',f'noncomputable def node{i} : Node := ⟨state{i},{n["next"]},{integer(n["delta"])},{label},{integer(n["hit"])}⟩']
        lines += [f'noncomputable def page{page} : Array Node := '+array(f'node{i}' for i in range(start,min(start+128,len(nodes)))),'end Rule110.Generated']
        (out/(name+'.lean')).write_text('\n'.join(lines)+'\n')
    (out/'Data.lean').write_text('\n'.join(['import '+x for x in imports]+['namespace Rule110.Generated','noncomputable def graph : Graph := Graph.ofPages '+array(f'page{i}' for i in range(len(imports)))+f' {len(nodes)}','end Rule110.Generated'])+'\n')
    proofs=[]
    for j in range(len(imports)):
        name=f'Check{j:03d}';proofs.append('Rule110.Generated.'+name)
        (out/(name+'.lean')).write_text('import Rule110.Generated.Data\nset_option maxRecDepth 1000000\nset_option maxHeartbeats 0\nnamespace Rule110.Generated\n'+f'theorem page{j}_ok : pageCheck graph {j} = true := by decide +kernel\nend Rule110.Generated\n')
    expression='true'
    for j in reversed(range(len(imports))):expression=f'(pageCheck graph {j} && {expression})'
    (out/'Verified.lean').write_text('\n'.join(['import '+x for x in proofs]+['namespace Rule110.Generated','theorem checked : graphCheck graph = true := by',f'  change {expression} = true','  simp only ['+', '.join(f'page{j}_ok' for j in range(len(imports)))+', Bool.true_and]','noncomputable def verifiedGraph : VerifiedGraph := { toGraph := graph, valid := graphCheck_sound graph checked }','end Rule110.Generated'])+'\n')
    lines=['import Rule110.Generated.Verified','set_option maxRecDepth 1000000','set_option maxHeartbeats 0','namespace Rule110.Results','open Generated']
    values={}
    for n,ms in machines.items():
        bound=max(nodes[indices[m]]['label'] or 0 for m in ms);witness=next(m for m in ms if nodes[indices[m]]['label']==bound);values[n]=bound
        for a in range(1,n):
            for c in range(n-a):
                ids=[indices[(f'{b:0{n}b}'[:a],f'{b:0{n}b}'[a:a+c],f'{b:0{n}b}'[a+c:])] for b in range(2**n)]
                # encodeBits stores the first character in the least significant bit.
                ordered=[0]*(2**n)
                for b,index in enumerate(ids):ordered[engine.bits(f'{b:0{n}b}')]=index
                lines.append(f'noncomputable def lookup{n}_{a}_{c} : Array Nat := '+array(map(str,ordered)))
        lines.append(f'noncomputable def pick{n} (m : Machine) : Nat := match m.left.length,m.center.length with')
        for a in range(1,n):
            for c in range(n-a):lines.append(f'  | {a},{c} => lookup{n}_{a}_{c}.getD (encodeBits m.encode) 0')
        lines.append('  | _,_ => 0')
        lines += [f'theorem all{n} : checkAll verifiedGraph pick{n} {n} {bound} = true := by decide +kernel',f'theorem exact_{n} : ExactValue {n} {bound} :=',f'  exactValue_of_checks verifiedGraph pick{n} {n} {bound} all{n} {machine(witness)}',f'    (by decide) (by decide) ⟨{indices[witness]},by decide⟩ (by decide +kernel) (by decide +kernel)',f'#print axioms exact_{n}']
    for n,m in witnesses.items():
        i=indices[m];bound=nodes[i]['label'];assert bound is not None
        lines += [f'theorem lower_{n} : ∃ m : Machine, m.Valid ∧ m.size={n} ∧ HaltsAt m.tape {bound} := by',f'  refine ⟨{machine(m)},by decide,by decide,?_⟩',f'  have h := graph_halts graph verifiedGraph.valid {bound} ⟨{i},by decide⟩ (by decide +kernel)',f'  have he : (graph.node {i}).state = ({machine(m)} : Machine).config := by decide +kernel','  rw [he,Machine.config_tape] at h','  exact h']
    lines.append('end Rule110.Results');(ROOT/'lean/Rule110/Results.lean').write_text('\n'.join(lines)+'\n');(ROOT/'lean/Rule110.lean').write_text('import Rule110.Results\nimport Rule110.Pumping\nimport Rule110.ZFCBound\nimport Rule110.EmptyCases\nimport Rule110.Examples\n')
    record={'max_size':args.max_size,'states':len(states),'pages':len(imports),'exact_values':values,'witnesses':{n:[list(m),nodes[indices[m]]['label']] for n,m in witnesses.items()},'nodes':[{'state':s,**x} for s,x in zip(states,nodes)]}
    (ROOT/'data/formal_graph.json.gz').write_bytes(gzip.compress(json.dumps(record,separators=(',',':')).encode(),mtime=0))
    print(json.dumps({k:v for k,v in record.items() if k!='nodes'}),flush=True);print('Generated in',time.monotonic()-started,'seconds',flush=True)
if __name__=='__main__':main()
