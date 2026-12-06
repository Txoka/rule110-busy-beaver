#!/usr/bin/env python3
"""Regenerate archived phase- and position-dependent Rule 110 window proofs."""
import argparse
import json
from pathlib import Path
import subprocess
from export_frontier_links_lean import archive_path, array, endpoint, heading as link_heading, machine, MODULE
from export_growing_word_lean import lit, bits
from generate_window_lean import BUCKETS, lean_tree

ROOT=Path(__file__).resolve().parents[1]
TOOLS=ROOT/"tools"

def heading(imports, mod):
    return [line if line != "open Rule110.FrontierLinks" else "open Rule110"
            for line in link_heading(imports,mod)]

def save(root, module, lines):
    ns = next(line.removeprefix("namespace ") for line in lines if line.startswith("namespace "))
    p = root.joinpath(*module.split(".")).with_suffix(".lean")
    p.parent.mkdir(parents=True, exist_ok=True)
    p.write_text("\n".join(lines + [f"end {ns}", ""]))

def lookup(pairs, var, fallback):
    if not pairs:
        return fallback
    i=len(pairs)//2
    k,value=pairs[i]
    left=lookup(pairs[:i],var,fallback)
    right=lookup(pairs[i+1:],var,fallback)
    return f"(if {var} < {k} then {left} else if {var} = {k} then {value} else {right})"

def emit(out,mod,plan,batch):
    seed,width,time,space,first,last,expected=plan
    k=machine(seed)
    q=json.loads(subprocess.check_output(
        ["node",str(TOOLS/"spatial_window_rows.mjs")],input=json.dumps(plan),text=True,cwd=ROOT))
    if len(q["rows"])!=time*space or q["count"]!=expected:
        raise ValueError(f"{seed}: replay does not match archive plan")
    final,delta=endpoint(k,first)
    data_mod=[]; checked_mod=[]
    for ix, words in enumerate(q["rows"]):
        bins={}
        for w in words:
            z=bits(w)
            bins.setdefault(z%BUCKETS,set()).add(z)
        bucket={k:f"data_{ix}_{k}" for k in sorted(bins)}
        body=[f"def {bucket[k]} : TreeWindow.Tree := {lean_tree(sorted(bins[k]))}" for k in sorted(bins)]
        body.append(f"def data{ix} (b : Nat) : TreeWindow.Tree := {lookup(list(bucket.items()),'b','.none')}")
        name=f"{mod}.Data{ix:03d}";data_mod.append(name)
        save(out,name,heading(["Rule110.SpatialWindow"],mod)+body)
    body=[f"def rows (p b : Nat) : TreeWindow.Tree := "
          +lookup([(i,f"data{i} b") for i in range(len(data_mod))],"p",".none")]
    save(out,mod+".Data",heading(data_mod,mod)+body)
    for i in range(len(data_mod)):
        phase,pos=divmod(i,space)
        body=[]
        ranges=[(b,min(batch,BUCKETS-b)) for b in range(0,BUCKETS,batch)]
        for b,n in ranges:
            body.append(f"theorem pass_{i}_{b} : SpatialWindow.batchCheck rows {width} {time} {space} {phase} {pos} {b} {n} = true := by decide +kernel")
        body += [f"theorem phase_{i} (b : Nat) (hb : b<WindowCertificate.bucketCount) :",
                 f"    SpatialWindow.bucketCheck rows {width} {time} {space} {phase} {pos} b = true := by",
                 "  change b<257 at hb"]
        for b,n in ranges[:-1]:
            body += [f"  by_cases hx : b<{b+n}",
                     f"  · exact SpatialWindow.batch_sound pass_{i}_{b} (by omega) hx"]
        b,_=ranges[-1]
        body.append(f"  exact SpatialWindow.batch_sound pass_{i}_{b} (by omega) (by omega)")
        name=f"{mod}.Check{i:03d}";checked_mod.append(name)
        save(out,name,heading([mod+".Data"],mod)+body)
    body=[f"theorem closed : SpatialWindow.Checked rows {width} {time} {space} := by",
          "  intro t ht x hx b hb",
          f"  have indexBound : t*{space}+x<{time*space} := by omega"]
    for i in range(len(data_mod)-1):
        phase,pos=divmod(i,space)
        body += [f"  by_cases he : t*{space}+x={i}",
                 f"  · have et : t={phase} := by omega",
                 f"    have ex : x={pos} := by omega",
                 f"    rw [et,ex]",
                 f"    exact phase_{i} b hb"]
    i=len(data_mod)-1; phase,pos=divmod(i,space)
    body += [f"  have et : t={phase} := by omega",f"  have ex : x={pos} := by omega",
             "  rw [et,ex]",f"  exact phase_{i} b hb"]
    save(out,mod+".Closure",heading(checked_mod,mod)+body)
    body=[
        f"def program : Configuration := {lit(k)}",
        f"def entry : Configuration := {lit(final)}",
        "theorem goodEntry : Nonhalting entry.tape :=",
        f"  SpatialWindow.nonhalting closed (by decide) (by decide : {first%time}<{time}) (by decide : 0<{space})",
        f"    (SpatialWindow.entry_sound (by decide +kernel : SpatialWindow.entryCheck rows {width} {space} {first%time} ({-delta} : Int) entry = true))",
        "theorem nonhalting : Nonhalting program.tape :=",
        f"  ConePrefix.from_later program entry {first} ({delta} : Int) (by decide +kernel) goodEntry",
        "#print axioms nonhalting",
    ]
    save(out,mod+".Verified",heading([mod+".Closure","Rule110.ConePrefix"],mod)+body)
    return {"machine":k,"module":mod+".Verified","theorem":mod+".nonhalting",
            "audited_transitions":q["count"],"spatial_period":space}


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--size",type=int,required=True,choices=(11,12))
    parser.add_argument("--archive",type=Path)
    parser.add_argument("--root",type=Path,default=ROOT/"lean")
    parser.add_argument("--module")
    mode=parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--index",type=int)
    mode.add_argument("--all",action="store_true")
    parser.add_argument("--resume",action="store_true",help="reuse complete generated cases with matching plan metadata")
    parser.add_argument("--batch",type=int,default=20)
    a=parser.parse_args()
    base=a.module or f"Rule110.GeneratedSpatial.Size{a.size}"
    if not MODULE.fullmatch(base) or a.batch<1:
        parser.error("invalid Lean module or batch size")
    root=archive_path(a.size,a.archive)
    if a.size==11:
        file=root/"window-replay.mjs"
        plans=[[m,w,12,1,first,last,n] for m,w,first,last,n in array(file,"temporalPlans")]
        plans+=array(file,"spatialPlans")
    else:
        plans=array(root/"certificates.mjs","windows")
    if a.index is not None and not 0<=a.index<len(plans):
        parser.error("index outside archive")
    selected=range(len(plans)) if a.all else [a.index]
    entries=[]
    for i in selected:
        mod=base+f".Case{i:04d}"
        directory=a.root.joinpath(*mod.split("."))
        receipt=directory/"generated.json"
        previous=json.loads(receipt.read_text()) if a.resume and receipt.is_file() else {}
        if previous.get("plan")==plans[i] and previous.get("batch")==a.batch and (directory/"Verified.lean").is_file():
            entry=previous["entry"]
        else:
            entry=emit(a.root,mod,plans[i],a.batch)
            receipt.write_text(json.dumps({"plan":plans[i],"batch":a.batch,"entry":entry},indent=2)+"\n")
        entries.append(entry)
        print(f"Generated {mod}.Verified ({entry['audited_transitions']} computational transitions; Lean not run)",flush=True)
    (a.root.joinpath(*base.split("."))/"manifest.json").write_text(
        json.dumps({"size":a.size,"entries":entries},indent=2)+"\n")

if __name__=="__main__":
    main()
