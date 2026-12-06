#!/usr/bin/env python3
"""Generate a Lean-checkable census graph and exhaustive lookup split for Rule 110.

Untrusted discovery reproduces the retained finite halters and recurrence cases;
Lean independently checks every graph node and every raw description lookup.
The remaining descriptions appear in External.json and require explicit Lean
nonhalting proofs before the generated conditional exact statement can be closed.
"""
import argparse
import collections
import itertools
import json
from pathlib import Path
import re
import sys
import time

import generate_certificates as core

ROOT = Path(core.__file__).resolve().parents[1]
NAME = "Rule110.GeneratedArchive"
MODULE = re.compile(r"[A-Za-z_][A-Za-z0-9_]*(\.[A-Za-z_][A-Za-z0-9_]*)*")
BOUNDS = {8: 737, 9: 1098, 10: 1099, 11: 1099, 12: 1694}


def checked_archive(rows, n):
    def valid(m):
        return len(m) == 3 and m[0] and m[2] and all(not (set(s) - {"0", "1"}) for s in m) \
            and sum(map(len, m)) == n
    data = {}
    for row in rows:
        m = tuple(row["machine"])
        if not valid(m) or m in data or row["kind"] not in {"halt", "cycle", "unresolved"}:
            raise ValueError(f"malformed archived row: {m}")
        data[m] = row
    if len(data) != n*(n-1)//2*2**n:
        raise ValueError("archive does not contain every raw description")
    return data


def prepare_graph(data, bound, max_nodes):
    states, indices, nodes = [], {}, []

    def add(m):
        if m not in indices:
            if len(states) >= max_nodes:
                raise RuntimeError("graph node cap reached; no Lean claim created")
            indices[m] = len(states)
            states.append(m)
        return indices[m]

    external = [m for m, r in data.items() if r["kind"] == "unresolved"]
    for m, row in data.items():
        if row["kind"] != "unresolved":
            add(m)

    for current in states:  # Python visits newly appended graph nodes as well.
        hit = core.hit(current)
        if hit is None:
            target, delta = core.successor(current)
            nodes.append([add(target), delta, None, 0])
        else:
            nodes.append([0, 0, 0, hit])
    known = [row[2] == 0 for row in nodes]
    for i in range(len(nodes)):
        trail, visited = [], set()
        while not known[i] and i not in visited:
            trail.append(i)
            visited.add(i)
            i = nodes[i][0]
        label = nodes[i][2] if known[i] else None
        for j in reversed(trail):
            label = None if label is None else label + 1
            nodes[j][2], known[j] = label, True
    witness = None
    for m, index in indices.items():
        row = data.get(m)
        if row is None or row["kind"] == "unresolved":
            continue
        label = nodes[index][2]
        if row["kind"] == "cycle" and label is not None:
            raise ValueError(f"archive cycle disagrees with computed graph: {m}")
        if row["kind"] == "halt":
            if label != row["t"] or label > bound:
                raise ValueError(f"archive halt disagrees with bound/graph: {m}")
            if label == bound and witness is None:
                witness = m
    if witness is None:
        raise ValueError("no archived witness attaining the requested bound")
    return states, indices, nodes, external, witness


def choices(lines, variable, values, leaf, left=0, indent="  "):
    if len(values) == 1:
        lines.extend(f"{indent}{part}" for part in leaf(values[0]))
    else:
        mid = len(values)//2
        lines.append(f"{indent}by_cases h{left}_{len(values)} : {variable} < {left+mid}")
        lines.append(f"{indent}·")
        choices(lines, variable, values[:mid], leaf, left, indent+"  ")
        lines.append(f"{indent}·")
        choices(lines, variable, values[mid:], leaf, left+mid, indent+"  ")


class Writer:
    def __init__(self, base, n):
        self.ns = f"{NAME}.Size{n}"
        self.dest = base / f"Size{n}"
        self.dest.mkdir(parents=True, exist_ok=True)
        self.plan = {}

    def put(self, module, deps, lines, externals=()):
        im = [f"import {d}" if d.startswith("Rule110.") else f"import {self.ns}.{d}" for d in deps]
        im.extend(f"import {d}" for d in externals)
        current = [*im, "set_option maxRecDepth 1000000", "set_option maxHeartbeats 0",
                   f"namespace {self.ns}", "open Rule110 Rule110.Archive",
                   *lines, f"end {self.ns}", ""]
        (self.dest / (module+".lean")).write_text("\n".join(current), encoding="utf-8")
        self.plan[module] = [d for d in deps if not d.startswith("Rule110.")]


def balanced_dispatch(key, values, start=0):
    """Emit a total binary decision tree for contiguous integer addresses."""
    def emit(lo, hi):
        if hi-lo == 1:
            return values[lo]
        mid = (lo+hi)//2
        return (f"(if {key} < {start+mid} then {emit(lo,mid)} "
                f"else {emit(mid,hi)})")
    if not values:
        return "default"
    return f"(if {key} < {start+len(values)} then {emit(0,len(values))} else default)"


def emit_graph(out, data, n, bound, states, indices, nodes, external, witness, group):
    pages = (len(nodes)+127)//128
    page_modules, check_modules = [], []
    for z in range(0, pages, group):
        label, block = f"Data{z:04}", []
        for p in range(z,min(pages,z+group)):
            pieces = []
            for s in range(128*p,min(len(nodes),128*(p+1))):
                nxt,d,halt,at = nodes[s]
                opts = "none" if halt is None else f"(some {halt})"
                pieces.append(f"⟨{core.config(states[s])},{nxt},{core.integer(d)},{opts},{core.integer(at)}⟩")
            block.append(f"noncomputable def page{p} (j : Nat) : Node := "+
                         balanced_dispatch("j",pieces))
        block.append(f"noncomputable def pages{z} (p j : Nat) : Node := "+
                     balanced_dispatch("p",[f"page{i} j" for i in range(z,min(pages,z+group))],z))
        out.put(label, ["Rule110.Archive"], block)
        page_modules.append(label)
    # Group pages with the same divisor that the address lookup uses.
    branches = [f"pages{z} p (i % 128)" for z in range(0,pages,group)]
    graph_args = balanced_dispatch("p / "+str(group),branches)
    out.put("GraphData",page_modules,["noncomputable def nodeAt (i : Nat) : Node :=",
                                      "  let p := i / 128",f"  {graph_args}",
                                      f"noncomputable def graph : Graph := ⟨nodeAt,{len(nodes)}⟩",
                                      f"noncomputable def witness : Machine := {core.machine(witness)}",
                                      f"def witnessIndex : Nat := {indices[witness]}"])
    for z in range(0,pages,group):
        label = f"Check{z:04}"
        out.put(label,["GraphData"],[
            f"theorem page{p}_ok : fastPageCheck graph {p} = true := by decide +kernel"
            for p in range(z,min(pages,z+group))
        ])
        check_modules.append(label)
    proof = ["theorem allPages (p : Nat) (hp : p < (graph.count+127)/128) :",
             "    fastPageCheck graph p = true := by",f"  change p < {pages} at hp"]
    choices(proof,"p",list(range(pages)),lambda p:[
        f"have he : p = {p} := by omega","subst p",f"exact page{p}_ok"])
    proof += ["noncomputable def verified : VerifiedGraph :=",
              "  { toGraph := graph, valid := fastPages_sound graph allPages }"]
    out.put("GraphProof",check_modules,proof)

    leaf_index = {m:i for i,m in enumerate(external)}
    dispatch = ["def pick (m : Machine) : Location := match m.left.length,m.center.length with"]
    locations = []
    splits = collections.defaultdict(list)
    for a in range(1,n):
        for c in range(n-a):
            tab = [""]*(2**n)
            for x in range(2**n):
                w = f"{x:0{n}b}"
                m = w[:a], w[a:a+c], w[a+c:]
                p = (f".leaf {leaf_index[m]}" if m in leaf_index else f".graph {indices[m]}")
                tab[core.engine.bits(w)] = p
            label = f"lookup{a}_{c}"
            locations.append(f"def {label} : Array Location := "+core.array(tab))
            dispatch.append(f"  | {a}, {c} => {label}.getD (encodeBits m.encode) default")
            name = f"Split{a:02}_{c:02}"
            splits[a].append(name)
            out.put(name,["Lookup"],[
                f"theorem split{a}_{c} : checkSplit graph need pick {n} {a} {c} {bound} = true := by decide +kernel"])
    dispatch.append("  | _, _ => default")
    out.put("Lookup",["GraphData"],[
        "def need : Array Machine := "+core.array(core.machine(m) for m in external),
        *locations,*dispatch,
    ])
    split_logic = [f"theorem checked (a c : Nat) (ha : 0 < a) (hc : a + c < {n}) :",
                   f"    checkSplit graph need pick {n} a c {bound} = true := by"]
    def build_a(a):
        lines = [f"have hae : a = {a} := by omega", "subst a",f"have hcc : c < {n-a} := by omega"]
        choices(lines,"c",list(range(n-a)),lambda c:[
            f"have hce : c = {c} := by omega","subst c",f"exact split{a}_{c}"], indent="")
        return lines
    choices(split_logic,"a",list(range(1,n)),build_a,left=1)
    out.put("Coverage",list(itertools.chain.from_iterable(splits.values())),split_logic)

    statement = f"ExactValue {n} {bound}"
    out.put("Conditional",["GraphProof","Coverage"],[
        f"theorem exact_of_leaves (hl : CheckedLeaves need) : {statement} := by",
        f"  exact exact_of_checked_archive verified need pick {n} {bound} checked hl",
        "    witness (by decide) (by decide) ⟨witnessIndex, by decide +kernel⟩",
        "    (by decide +kernel) (by decide +kernel)",
        "#print axioms exact_of_leaves",
    ])
    (out.dest/"External.json").write_text(json.dumps(
        {"size":n,"bound":bound,"entries":[{"machine":m} for m in external]},indent=2)+"\n",encoding="utf-8")


def close_external(out, n, bound, manifest, relevant):
    data = json.loads(manifest.read_text())
    if data["size"] != n:
        raise ValueError("external proof manifest is for another size")
    entries = {}
    imports = []
    for row in data["entries"]:
        m = tuple(row["machine"]); path, lemma = row["module"], row["theorem"]
        if m in entries or not MODULE.fullmatch(path) or not MODULE.fullmatch(lemma):
            raise ValueError("malformed external manifest")
        entries[m] = lemma
        imports.append(path)
    if set(entries) != set(relevant):
        raise ValueError("manifest must supply exactly the required external descriptions")
    literals = []
    for m in relevant:
        literals.append(f"  ⟨{core.machine(m)}, by first | exact {entries[m]} | rw [← Machine.config_tape]; exact {entries[m]}⟩")
    out.put("Exact",["Conditional"],[
        "noncomputable def proofs : Array NonhaltingCase := #[",",\n".join(literals),"]",
        "theorem pathsMatch : proofs.map NonhaltingCase.machine = need := by decide +kernel",
        f"theorem exact_{n} : ExactValue {n} {bound} :=",
        "  exact_of_leaves (checkedLeaves_of_match need proofs pathsMatch)",
        f"#print axioms exact_{n}",
    ],externals=dict.fromkeys(imports))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--size",type=int,required=True)
    parser.add_argument("--bound",type=int)
    parser.add_argument("--archive",type=Path)
    parser.add_argument("--output",type=Path,default=ROOT/"lean"/"Rule110"/"GeneratedArchive")
    parser.add_argument("--manifest",type=Path,
                        help="JSON manifest supplying one Lean Nonhalting lemma per external machine")
    parser.add_argument("--close-only", action="store_true",
                        help="wrap existing generated archive with a complete external manifest")
    parser.add_argument("--group-pages",type=int,default=4)
    parser.add_argument("--max-nodes",type=int,default=500_000)
    args = parser.parse_args()
    n = args.size
    bound = BOUNDS.get(n) if args.bound is None else args.bound
    if n < 2 or bound is None or bound < 0 or args.group_pages < 1 or args.max_nodes < 1:
        parser.error("expected a valid size, bound, and positive batching limits")
    out = Writer(args.output,n)
    if args.close_only:
        if args.manifest is None:
            parser.error("--close-only requires --manifest")
        plan = out.dest/"BuildPlan.json"
        existing = json.loads((out.dest/"External.json").read_text())
        if existing["size"] != n or existing.get("bound") != bound:
            raise ValueError("the existing conditional build is for another size or bound")
        out.plan = json.loads(plan.read_text())
        close_external(out,n,bound,args.manifest,[tuple(r["machine"]) for r in existing["entries"]])
        plan.write_text(json.dumps(out.plan,indent=2)+"\n",encoding="utf-8")
        print("cd lean && lake build "+out.ns+".Exact")
        return
    archive = args.archive or (ROOT/"data"/f"size_{n}.json")
    data = checked_archive(json.loads(archive.read_text())["rows"],n)
    start = time.monotonic()
    g = prepare_graph(data,bound,args.max_nodes)
    emit_graph(out,data,n,bound,*g,args.group_pages)
    if args.manifest is not None:
        close_external(out,n,bound,args.manifest,g[3])
    (out.dest/"BuildPlan.json").write_text(json.dumps(out.plan,indent=2)+"\n",encoding="utf-8")
    print(json.dumps({"size":n, "raw":len(data), "graph_nodes":len(g[0]),
        "external_leaves":len(g[3]), "witness":g[4], "seconds":round(time.monotonic()-start,3)}))
    print("cd lean && lake build "+out.ns+(".Conditional" if args.manifest is None else ".Exact"))


if __name__ == "__main__":
    main()
