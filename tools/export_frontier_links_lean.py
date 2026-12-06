#!/usr/bin/env python3
"""Emit kernel-checked exact tape meetings and recurrences from Rule 110 replay data."""
import argparse
from collections import defaultdict, deque
from functools import lru_cache
import json
from math import lcm
from pathlib import Path
import re
import sys
from export_growing_word_lean import advance, at, lit

ROOT=Path(__file__).resolve().parents[1]
MODULE=re.compile(r"[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z][A-Za-z0-9_]*)*")


def array(path, name):
    s=path.read_text()
    m=re.search(r"^const "+re.escape(name)+r" = (\[.*?\n\]);",s,re.M|re.S)
    if not m:
        raise ValueError(f"{path}: missing array {name}")
    return json.loads(re.sub(r",\s*(?=\])","",m[1]))


def archive_path(n, supplied):
    if supplied is not None:
        return supplied
    local=f"rule110-size{n}-replay"
    tree=ROOT/"research"/"computational-frontier"/"rule110-size12-replay"
    if n==12: choice=tree
    elif n==11: choice=tree/local
    else: choice=tree/"rule110-size11-replay"/local
    return choice if choice.is_dir() else ROOT/local


def records(n, data):
    if n==10:
        return [(x,False) for x in array(data/"reuse-size9.mjs","links")] + [
            (x,False) for x in json.loads((data/"size10-cross-time.json").read_text())["edges"]]
    result=[]
    files=[(data/"early-links.mjs","links","repeats")]
    if n==11:
        files.append((data/"window-replay.mjs","lateLinks","lateRepeats"))
    for path, links, repeats in files:
        result.extend((x,False) for x in array(path,links))
        result.extend((x,True) for x in array(path,repeats))
    return result


@lru_cache(maxsize=50000)
def endpoint(machine, steps):
    delta=0
    for _ in range(steps):
        machine,d=advance(machine)
        delta+=d
    return machine,delta


def machine(w):
    if (len(w)!=3 or not w[0] or not w[2] or
          any(re.fullmatch(r"[01]*",word) is None for word in w)):
        raise ValueError("invalid binary Rule 110 description")
    return tuple(w)


def heading(imports, module):
    return [*(f"import {m}" for m in imports),"",
            f"namespace {module}","open Rule110.FrontierLinks",
            "set_option maxHeartbeats 0","set_option maxRecDepth 1000000",""]


def save(root, module, lines):
    path=root.joinpath(*module.split(".")).with_suffix(".lean")
    path.parent.mkdir(parents=True,exist_ok=True)
    path.write_text("\n".join(lines+[f"end {module}",""]))


def proposed_alignment(a, b):
    """Find a shift between normalized endpoint descriptions (Lean checks it)."""
    if a==b:
        return 0
    p=lcm(len(a[0]),len(a[2]),len(b[0]),len(b[2]))
    stop=max(len(a[1]),len(b[1]))+p+4
    for m in range(0,stop+1):
        for d in ((0,) if m==0 else (m,-m)):
            lo=min(0,-d)-p
            hi=max(len(a[1]),len(b[1])-d)+p
            if all(at(a,i)==at(b,i+d) for i in range(lo,hi)):
                return d
    raise ValueError(f"unmatched normalized endpoints: {a} versus {b}")


def quotient_rows(path,n):
    raw=json.loads(path.read_text())
    rows=[]
    for r in raw["rows"]:
        q=r.get("quotient")
        if r["kind"]=="unresolved" and q:
            if sum(map(len,r["machine"])) != n:
                raise ValueError("quotient archive size does not match request")
            rows.append(([r["machine"],q["source_time"],q["target"],q["target_time"],None],False))
    return rows


def leaf(row, is_repeat, i, module):
    src,t,dst,u,shift,*tail=row
    src,dst=machine(src),machine(dst)
    if (type(t) is not int or type(u) is not int or (shift is not None and type(shift) is not int) or
          t<0 or u<0 or (is_repeat and (src!=dst or not u<t))):
        raise ValueError(f"invalid record {i}: {row}")
    a,da=endpoint(src,t);b,db=endpoint(dst,u)
    # The archive stores source(x) = target(x-shift) in the original
    # coordinates. The normalized endpoint indices include da and db.
    d=proposed_alignment(a,b) if shift is None else db-da-shift
    k=f"m{i:04d}"; theorem=f"checked{i:04d}"
    out=[f"def {k} : Meeting := ⟨{lit(src)},{lit(dst)},{lit(a)},{lit(b)},"
         f"{t},{u},({da} : Int),({db} : Int),({d} : Int)⟩"]
    if is_repeat:
        out.append(f"theorem {theorem} : Nonhalting {k}.source.tape := {k}.repeats (by decide +kernel)")
    else:
        out.append(f"theorem {theorem} : Nonhalting {k}.source.tape ↔ Nonhalting {k}.target.tape := "
                   f"{k}.sameNonhalting (by decide +kernel)")
    return out, {"machine":src,"other":dst,"kind":"recurrence" if is_repeat else "meeting",
                 "promised_size":sum(map(len,src)),"module":module,"theorem":f"{module}.{theorem}"}


def resolve(root,module,index,seeds,group,wanted_size):
    """Emit only proofs reachable from a genuine recurrence or supplied Lean seed."""
    adjacency=defaultdict(list)
    first={}
    for x in index:
        s,q=tuple(x["machine"]),tuple(x["other"])
        if x["kind"]=="recurrence":
            first.setdefault(s,x)
        else:
            adjacency[s].append((q,x,"mp"))
            adjacency[q].append((s,x,"mpr"))
    for e in seeds:
        if not MODULE.fullmatch(e["module"]) or not MODULE.fullmatch(e["theorem"]):
            raise ValueError("invalid Lean name in seed manifest")
        first.setdefault(machine(e["machine"]),e)
    pending=deque(first)
    seen=set(first)
    chain=[(s,None,v,None) for s,v in first.items()]
    while pending:
        parent=pending.popleft()
        for child,e,direction in adjacency[parent]:
            if child not in seen:
                seen.add(child);pending.append(child)
                chain.append((child,parent,e,direction))
    names={}
    manifest=[]
    for j in range(0,len(chain),group):
        current=module+f".Resolved{j//group:03d}"
        parents=set()
        body=[]
        for i,(src,parent,e,direction) in enumerate(chain[j:j+group],j):
            # Maintain both a useful local lemma and the ordinary catalogue
            # universe of machine strings. Type checking connects them.
            local=f"case{i:04d}"; qualified=f"{current}.{local}"
            if parent:
                parent_module, parent_lemma=names[parent]
                if parent_module != current:
                    parents.add(parent_module)
                term=f"({e['theorem']}).{direction} {parent_lemma.removeprefix(current+'.')}"
            else:
                term=e["theorem"]
            parents.add(e["module"])
            body += [f"def cfg{i:04d} : Configuration := {lit(src)}",
                     f"theorem {local} : Nonhalting cfg{i:04d}.tape := by",
                     f"  have proof := {term}",
                     "  first | exact proof | rw [← Machine.config_tape] at proof; exact proof"]
            names[src]=current,qualified
            if sum(map(len,src))==wanted_size:
                manifest.append({"machine":src,"module":current,"theorem":qualified})
        path_imports=sorted(parents | {"Rule110.FrontierLinks","Rule110.Machine"})
        save(root,current,heading(path_imports,current)+body)
    return manifest


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--size",type=int,required=True,choices=(10,11,12))
    parser.add_argument("--archive",type=Path,help="directory with the replay source inputs")
    parser.add_argument("--quotient",type=Path,help="include annotated raw unresolved quotient rows")
    parser.add_argument("--quotient-only",action="store_true",help="omit the separate archived frontier records")
    parser.add_argument("--root",type=Path,default=ROOT/"lean")
    parser.add_argument("--module")
    parser.add_argument("--batch",type=int,default=16)
    parser.add_argument("--limit",type=int,help="only emit a small sample of each certificate class")
    parser.add_argument("--resolve",action="store_true",help="also derive nonhalting through verified meetings")
    parser.add_argument("--seeds",type=Path,help="Lean nonhalting seed manifest for --resolve")
    args=parser.parse_args()
    base=args.module or f"Rule110.GeneratedFrontier.Size{args.size}"
    if not MODULE.fullmatch(base) or args.batch<1 or (args.limit is not None and args.limit<1):
        parser.error("invalid module, batch or limit")
    if args.seeds and not args.resolve:
        parser.error("--seeds requires --resolve")
    if hasattr(sys, "set_int_max_str_digits"):
        sys.set_int_max_str_digits(0)
    if args.quotient_only and args.quotient is None:
        parser.error("--quotient-only requires --quotient")
    rows=[] if args.quotient_only else records(args.size,archive_path(args.size,args.archive))
    if args.quotient:
        rows.extend(quotient_rows(args.quotient,args.size))
    if args.limit is not None:
        rows=[x for x in rows if not x[1]][:args.limit]+[x for x in rows if x[1]][:args.limit]
    index=[]
    for start in range(0,len(rows),args.batch):
        module=base+f".Part{start//args.batch:03d}"
        out=heading(["Rule110.FrontierLinks"],module)
        for i,(row,repeat) in enumerate(rows[start:start+args.batch],start):
            body,entry=leaf(row,repeat,i,module)
            index.append(entry)
            out+=body
        save(args.root,module,out)
    root=args.root.joinpath(*base.split("."))
    destination=root/"index.json"
    destination.write_text(json.dumps({"size":args.size,"entries":index},indent=2)+"\n")
    print(f"Generated {len(index)} certificate theorems under {base}. No kernel build has run.")
    if args.resolve:
        seeds=json.loads(args.seeds.read_text())["entries"] if args.seeds else []
        proofs=resolve(args.root,base,index,seeds,args.batch,args.size)
        (root/"manifest.json").write_text(json.dumps({"size":args.size,"entries":proofs},indent=2)+"\n")
        print(f"Generated {len(proofs)} nonhalting consequences of supplied seeds and recurrences.")

if __name__=="__main__":
    main()
