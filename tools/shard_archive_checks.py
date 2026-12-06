#!/usr/bin/env python3
"""Split unbuilt Rule 110 Check modules into smaller kernel computations.

Run against a paused, already generated build stage. The new block modules
check strictly smaller consecutive subranges. The original Check module
proves exactly the same pageN_ok statements and remains the import target.
"""
import argparse
import json
from pathlib import Path
import re
import tempfile

SUPPORT = 'import Rule110.Archive\n\nnamespace Rule110.Archive\n\n/-- Recheck a consecutive subsection of an existing graph page. -/\ndef fastBlockCheck (g : Graph) (page offset count : Nat) : Bool :=\n  (List.range count).all (fun j => fastNodeCheck g (128 * page + offset + j))\n\ntheorem fastBlock_sound (g : Graph) (page offset count : Nat)\n    (ok : fastBlockCheck g page offset count = true)\n    (j : Nat) (lo : offset ≤ j) (hi : j < offset + count) :\n    fastNodeCheck g (128 * page + j) = true := by\n  have hoff : j - offset < count := by omega\n  have checked := List.all_eq_true.mp ok (j - offset) (List.mem_range.mpr hoff)\n  have he : 128 * page + offset + (j - offset) = 128 * page + j := by omega\n  rwa [he] at checked\n\nend Rule110.Archive\n'
NAME = re.compile(r"Check[0-9]+")
PAGE = re.compile(r"theorem page([0-9]+)_ok : fastPageCheck graph \1 = true := by decide \+kernel")
COUNT = re.compile(r"(?:noncomputable )?def graph : Graph := [^\n]+,\s*([0-9]+)\s*⟩")


def atomic(path, content):
    with tempfile.NamedTemporaryFile(mode="w",dir=path.parent,delete=False,encoding="utf-8") as file:
        file.write(content)
    Path(file.name).replace(path)


BLOCK_NAME = re.compile(r"PageBlock([0-9]+)_([0-9]+)")
BLOCK_BODY = re.compile(
    r"theorem page([0-9]+)_block([0-9]+)_ok : fastBlockCheck graph \1 \2 ([0-9]+) = true := by decide \+kernel")


def source(ns, deps, body, external=()):
    return "\n".join([*(f"import {ns}.{x}" for x in deps),
                     *("import "+x for x in external),
                     "set_option maxRecDepth 1000000","set_option maxHeartbeats 0",
                     f"namespace {ns}","open Rule110 Rule110.Archive",
                     *body,f"end {ns}",""])


def block_source(ns, deps, p, lo, width, checker):
    theorem=f"page{p}_block{lo}"
    if checker=="legacy":
        return source(ns,deps,[
            f"theorem {theorem}_ok : fastBlockCheck graph {p} {lo} {width} = true := by decide +kernel"])
    return source(ns,deps,[
        f"theorem {theorem}_narrow : asymBlockCheck graph {p} {lo} {width} = true := by decide +kernel",
        f"theorem {theorem}_ok : fastBlockCheck graph {p} {lo} {width} = true := by",
        f"  change (List.range {width}).all (fun j => fastNodeCheck graph (128 * {p} + {lo} + j)) = true",
        f"  exact asymBlock_implies_legacy graph {p} {lo} {width} {theorem}_narrow",
    ],["Rule110.AsymmetricArchive"])


def upgrade(dest, compiled, ns, plan, size, targets, plan_only):
    selected=set()
    candidates={name for name in plan if BLOCK_NAME.fullmatch(name)}
    for name in set(targets or candidates):
        if name in candidates:
            selected.add(name)
        elif NAME.fullmatch(name) and name in plan and plan[name] and all(x in candidates for x in plan[name]):
            selected.update(plan[name])
        else:
            raise ValueError(f"{name}: not a previously split Check or PageBlock module")
    skipped={}
    pending={}
    for name in sorted(selected):
        if (compiled/(name+".olean")).exists():
            skipped[name]="compiled"
            continue
        path=dest/(name+".lean")
        text=path.read_text()
        deps=plan[name]
        if deps != ["GraphData","PageBlockSupport"]:
            raise ValueError(f"{name}: unexpected block dependencies")
        match=next((m for line in text.splitlines() if (m:=BLOCK_BODY.fullmatch(line))),None)
        if match is None:
            prefix=BLOCK_NAME.fullmatch(name)
            page,lo=map(int,prefix.groups())
            widths=[int(x) for x in re.findall(r"^theorem .*_narrow : asymBlockCheck graph [0-9]+ [0-9]+ ([0-9]+) = true",text,re.M)]
            if len(widths)==1 and text==block_source(ns,deps,page,lo,widths[0],"asymmetric"):
                skipped[name]="already asymmetric"
                continue
            raise ValueError(f"{name}: unsupported or modified block source")
        page,lo,width=map(int,match.groups())
        if (page,lo)!=tuple(map(int,BLOCK_NAME.fullmatch(name).groups())) or not 1<=width<=128-lo:
            raise ValueError(f"{name}: invalid page range")
        if text != block_source(ns,deps,page,lo,width,"legacy"):
            raise ValueError(f"{name}: source does not match the ordinary generated block")
        pending[name]=block_source(ns,deps,page,lo,width,"asymmetric")
    if not plan_only:
        for name in pending:
            if (compiled/(name+".olean")).exists():
                raise ValueError(f"{name}: target was compiled while planning; pause the builder first")
        for name,text in pending.items():
            atomic(dest/(name+".lean"),text)
    return {"size":size,"checker":"asymmetric","kernel_checked":False,
            "upgrades":sorted(pending),"skipped":skipped}


def render(stage, build, size, chunk, targets, plan_only, checker="legacy", upgrade_unbuilt=False):
    rel=Path("Rule110","GeneratedArchive",f"Size{size}")
    dest,compiled=stage/rel,build/rel
    ns=".".join(rel.parts)
    plan_path=dest/"BuildPlan.json"
    plan=json.loads(plan_path.read_text())
    if upgrade_unbuilt:
        return upgrade(dest,compiled,ns,plan,size,targets,plan_only)
    graph=(dest/"GraphData.lean").read_text()
    count=COUNT.search(graph)
    if count is None:
        raise ValueError("could not identify the generated graph node count")
    count=int(count[1])
    target_names=sorted(set(targets) if targets else {x for x in plan if NAME.fullmatch(x)})
    skipped={}
    transforms={}
    pages_seen=set()
    for name in target_names:
        if not NAME.fullmatch(name) or name not in plan:
            raise ValueError(f"{name}: not a generated Check module")
        if (compiled/(name+".olean")).exists():
            skipped[name]="compiled"
            continue
        if plan[name] != ["GraphData"]:
            if plan[name] and all(x.startswith("PageBlock") for x in plan[name]):
                skipped[name]="already split"
                continue
            raise ValueError(f"{name}: unexpected build dependencies")
        text=(dest/(name+".lean")).read_text()
        lines=text.splitlines()
        page_lines=[line for line in lines if line.startswith("theorem page")]
        matches=[PAGE.fullmatch(line) for line in page_lines]
        if not matches or not all(matches):
            raise ValueError(f"{name}: unsupported generated theorem syntax")
        pages=[int(m[1]) for m in matches]
        expected=[f"import {ns}.GraphData","set_option maxRecDepth 1000000",
                  "set_option maxHeartbeats 0",f"namespace {ns}",
                  "open Rule110 Rule110.Archive",*page_lines,f"end {ns}"]
        if lines != expected:
            raise ValueError(f"{name}: source does not match the ordinary generated Check module")
        if any(0 <= 128*p < count and p in pages_seen for p in pages) or len(set(pages))!=len(pages):
            raise ValueError(f"{name}: duplicate page numbers")
        if any(128*p>=count for p in pages):
            raise ValueError(f"{name}: page outside the graph")
        pages_seen.update(pages)
        transforms[name]=[(p,min(128,count-128*p)) for p in pages]

    info={"size":size,"chunk":chunk,"checker":checker,"kernel_checked":False,"skipped":skipped,
          "targets":{name:{"pages":[p for p,_ in pages],"blocks":sum((n+chunk-1)//chunk for _,n in pages)}
                     for name,pages in transforms.items()}}
    if plan_only or not transforms:
        return info
    for name in transforms:
        if (compiled/(name+".olean")).exists():
            raise ValueError(f"{name}: target was compiled while planning; pause the builder first")

    # Compose every file in memory first; publish the plan last.
    pending={}
    support=dest/"PageBlockSupport.lean"
    if support.exists() and support.read_text()!=SUPPORT:
        raise ValueError("existing PageBlockSupport.lean does not match")
    if not support.exists():
        pending[support]=SUPPORT
    plan["PageBlockSupport"]=[]
    for name,pages in transforms.items():
        page_blocks=[]
        proofs=[]
        for p,n in pages:
            blocks=[]
            for lo in range(0,n,chunk):
                width=min(chunk,n-lo)
                mod=f"PageBlock{p:05}_{lo:03}"
                if mod in plan or (dest/(mod+".lean")).exists():
                    raise ValueError(f"{mod}: generated name already exists")
                deps=["GraphData","PageBlockSupport"]
                theorem=f"page{p}_block{lo}_ok"
                pending[dest/(mod+".lean")]=block_source(ns,deps,p,lo,width,checker)
                plan[mod]=deps
                blocks.append((lo,width,theorem))
                page_blocks.append(mod)
            proofs += [f"theorem page{p}_ok : fastPageCheck graph {p} = true := by",
                       "  unfold fastPageCheck", "  apply List.all_eq_true.mpr",
                       "  intro j hj",
                       f"  have count : min 128 (graph.count - 128 * {p}) = {n} := by decide +kernel",
                       f"  have h : j < {n} := Nat.lt_of_lt_of_le (List.mem_range.mp hj) (Nat.le_of_eq count)"]
            def branch(blocks, indent):
                if len(blocks)==1:
                    lo,width,theorem=blocks[0]
                    return [f"{indent}exact fastBlock_sound graph {p} {lo} {width} {theorem} j (by omega) (by omega)"]
                k=len(blocks)//2
                cut=blocks[k][0]
                return [f"{indent}by_cases h_{cut} : j < {cut}",indent+"·",
                        *branch(blocks[:k],indent+"  "),indent+"·",
                        *branch(blocks[k:],indent+"  ")]
            proofs+=branch(blocks,"  ")
        plan[name]=page_blocks
        pending[dest/(name+".lean")]=source(ns,page_blocks,proofs)
    for path,text in pending.items():
        atomic(path,text)
    atomic(plan_path,json.dumps(plan,indent=2)+"\n")
    return info


def main():
    cli=argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--root",type=Path,required=True,help="generated Lean source root")
    cli.add_argument("--output",type=Path,required=True,help="existing .olean output root")
    cli.add_argument("--size",type=int,required=True)
    cli.add_argument("--chunk",type=int,default=16)
    cli.add_argument("--target",action="append",default=[],help="unbuilt Check module; repeatable; default all")
    cli.add_argument("--plan-only",action="store_true",help="list changes; write nothing")
    cli.add_argument("--checker",choices=("legacy","asymmetric"),default="legacy")
    cli.add_argument("--upgrade-unbuilt",action="store_true",
                     help="rewrite existing unbuilt legacy PageBlocks without changing their size or plan")
    args=cli.parse_args()
    if args.upgrade_unbuilt and args.checker!="asymmetric":
        cli.error("--upgrade-unbuilt requires --checker asymmetric")
    if args.size<2 or not 1<=args.chunk<128: cli.error("need size ≥ 2 and 1 ≤ chunk < 128")
    try:
        info=render(args.root,args.output,args.size,args.chunk,args.target,args.plan_only,args.checker,args.upgrade_unbuilt)
    except (OSError,ValueError) as error:
        cli.error(str(error))
    print(json.dumps(info,indent=2))


if __name__=="__main__":
    main()
