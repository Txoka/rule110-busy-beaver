#!/usr/bin/env python3
"""Shard the nonhalting proof manifest of an existing Rule 110 archive.

The proof modules must already be generated, just as for --close-only.
This rewrites only the Exact layer and its build plan; graph/data/lookup
modules and their checked .oleans are left unchanged.
"""
import argparse
import json
from pathlib import Path
import re
import tempfile

import generate_certificates as core

NAME = r"[A-Za-z_][A-Za-z0-9_]*(\.[A-Za-z_][A-Za-z0-9_]*)*"
SUPPORT = "import Rule110.Archive\n\nnamespace Rule110.Archive\n\ntheorem leaf_range (need : Array Machine) (lo hi : Nat) (ps : Array NonhaltingCase)\n    (agrees : ps.map NonhaltingCase.machine = need.extract lo hi)\n    (i : Fin need.size) (l : lo ≤ i.val) (u : i.val < hi) : Nonhalting need[i.val].tape := by\n  let j := i.val - lo\n  have he : lo + j = i.val := Nat.add_sub_of_le l\n  have hj : j < min hi need.size - lo := by\n    have h := i.isLt\n    omega\n  have hp : j < ps.size := by\n    have e := congrArg Array.size agrees\n    rw [Array.size_map, Array.size_extract] at e\n    omega\n  have h := congrArg (fun arr : Array Machine => arr[j]?) agrees\n  rw [Array.getElem?_map, Array.getElem?_eq_getElem hp, Array.getElem?_extract_of_lt hj] at h\n  have eq := Option.some.inj h\n  have eq' : (ps[j]'hp).machine = need[i.val] := by\n    simpa only [Nat.add_comm j lo, he] using eq\n  rw [← eq']\n  exact (ps[j]'hp).sound\n\nend Rule110.Archive\n"
BATCH = re.compile(r"LeafPart[0-9]+|LeafRange|Leaves")


def atomic(path, content):
    with tempfile.NamedTemporaryFile(mode="w", dir=path.parent, delete=False, encoding="utf-8") as f:
        f.write(content)
    Path(f.name).replace(path)


def render(out, size, manifest, chunk, replace):
    plan_path = out/"BuildPlan.json"
    plan = json.loads(plan_path.read_text())
    external = json.loads((out/"External.json").read_text())
    seeds = json.loads(manifest.read_text())
    if not all(x["size"] == size for x in (external,seeds)) or "Conditional" not in plan:
        raise ValueError("the archive, manifest, and requested size must match")
    if (out/"Exact.lean").exists() and not replace:
        raise ValueError("Exact.lean exists; pass --replace to replace only its manifest layer")
    required = [tuple(row["machine"]) for row in external["entries"]]
    if len(set(required)) != len(required):
        raise ValueError("the archive repeats an external machine")
    proof_for = {}
    for row in seeds["entries"]:
        m = tuple(row["machine"])
        if m in proof_for or not all(re.fullmatch(NAME,row[k]) for k in ("module","theorem")):
            raise ValueError("duplicate machine or malformed module/theorem in manifest")
        proof_for[m] = row
    if proof_for.keys() != set(required):
        raise ValueError("manifest must supply exactly the archive external machines")
    plan = {key:deps for key,deps in plan.items() if not BATCH.fullmatch(key)}
    namespace = f"Rule110.GeneratedArchive.Size{size}"
    def put(module, dependencies, lines, imported=()):
        if any(dependency not in plan for dependency in dependencies):
            raise ValueError(f"{module} references a missing local build dependency")
        text = [f"import {namespace}.{dependency}" for dependency in dependencies]
        text += ["import "+item for item in dict.fromkeys(imported)]
        text += ["set_option maxRecDepth 1000000", "set_option maxHeartbeats 0",
                 f"namespace {namespace}", "open Rule110 Rule110.Archive",
                 *lines, f"end {namespace}", ""]
        atomic(out/(module+".lean"),"\n".join(text))
        plan[module] = dependencies

    atomic(out/"LeafRange.lean",SUPPORT)
    plan["LeafRange"]=[]
    names=[]
    for a in range(0,len(required),chunk):
        b=min(a+chunk,len(required))
        module=f"LeafPart{len(names):04d}"
        names.append((module,a,b))
        proofs=[]
        imports=[]
        for m in required[a:b]:
            row=proof_for[m]
            proof=row["theorem"]
            proofs.append(f"  ⟨{core.machine(m)}, by first | exact {proof} | rw [← Machine.config_tape]; exact {proof}⟩")
            imports.append(row["module"])
        put(module,["Lookup","LeafRange"],[
            f"namespace {module}",
            "noncomputable def proofs : Array NonhaltingCase := #[",
            ",\n".join(proofs),
            "]",
            f"theorem agrees : proofs.map NonhaltingCase.machine = need.extract {a} {b} := by decide +kernel",
            f"theorem checked (i : Fin need.size) (l : {a} ≤ i.val) (u : i.val < {b}) :",
            "    Nonhalting need[i.val].tape := leaf_range need _ _ proofs agrees i l u",
            f"end {module}",
        ],imports)

    lines=[f"theorem leafCount : need.size = {len(required)} := by decide +kernel",
           "theorem checked_leaves : CheckedLeaves need := by",
           "  intro i",
           f"  have ih : i.val < {len(required)} := Nat.lt_of_lt_of_le i.isLt (Nat.le_of_eq leafCount)",
           "  change Nonhalting need[i.val].tape"]
    def branch(intervals, indent):
        if len(intervals)==1:
            return [f"{indent}exact {intervals[0][0]}.checked i (by omega) (by omega)"]
        q=len(intervals)//2
        return [f"{indent}by_cases h_{intervals[q][1]} : i.val < {intervals[q][1]}",
                indent+"·",*branch(intervals[:q],indent+"  "),
                indent+"·",*branch(intervals[q:],indent+"  ")]
    lines += branch(names,"  ") if names else ["  omega"]
    put("Leaves",["Lookup",*[module for module,_,_ in names]],lines)
    bound=external["bound"]
    put("Exact",["Conditional","Leaves"],[
        f"theorem exact_{size} : ExactValue {size} {bound} := exact_of_leaves checked_leaves",
        f"#print axioms exact_{size}",
    ])
    atomic(plan_path,json.dumps(plan,indent=2)+"\n")
    return len(required),len(names)


def main():
    cli=argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--root",type=Path,required=True,help="Lean source root of an existing generated archive")
    cli.add_argument("--size",type=int,required=True)
    cli.add_argument("--manifest",type=Path,required=True)
    cli.add_argument("--chunk",type=int,default=128)
    cli.add_argument("--replace",action="store_true",help="replace an existing Exact manifest layer")
    args=cli.parse_args()
    if args.size<2 or args.chunk<1: cli.error("size must be at least 2 and chunk positive")
    count,parts=render(args.root/"Rule110"/"GeneratedArchive"/f"Size{args.size}",
                       args.size,args.manifest,args.chunk,args.replace)
    print(json.dumps({"size":args.size,"leaves":count,"shards":parts,
                      "kernel_checked":False}))


if __name__=="__main__":
    main()
