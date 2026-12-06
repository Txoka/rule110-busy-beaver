#!/usr/bin/env python3
"""Generate and optionally kernel-build a Rule 110 census proof for size N.

The checked catalogue is generic in N. Sizes 8 and 9 have built-in leaf
adapters. For another complete census provide its archive, bound and
nonhalting-theorem manifest in the documented format.
"""
import argparse
import json
from pathlib import Path
import subprocess
import sys

from export_growing_word_lean import load_records, merger_plan
from generate_window_lean import generate, run_export

ROOT=Path(__file__).resolve().parents[1]
TOOLS=ROOT/"tools"
LEAN=ROOT/"lean"
GROW=LEAN/"Rule110"/"GeneratedGrowing"
GENERATED=LEAN/"Rule110"/"GeneratedArchive"


def run_tool(name, *args):
    subprocess.run([sys.executable,str(TOOLS/name),*map(str,args)], cwd=ROOT, check=True)


def automatic_leaves(n, depth, out):
    records=load_records(n,None)
    plan=merger_plan(records,depth)
    run_tool("export_growing_word_lean.py","--size",n,"--all","--early","--cone-prefix",
             "--merge-depth",depth,"--merge-pack","--out",GROW)
    growing_ns="Rule110.GeneratedGrowing"
    entries={}
    for i,rec in enumerate(records):
        machine=tuple(rec[0])
        name=f"{growing_ns}.Size{n}Case{i:04d}"
        module=name if plan[i] is None else f"{growing_ns}.Size{n}Links"
        entries[machine]={"machine":machine,"module":module,"theorem":name+".nonhalting"}

    def window(machine,name,suffix):
        ns=f"Rule110.GeneratedWindows.{name}"
        machine=tuple(machine)
        entries.setdefault(machine,{"machine":machine,"module":ns+".Verified",
                                     "theorem":ns+f".seed{suffix}_nonhalting"})

    if n==8:
        from generate_window_lean import union_size8
        name="Union8"
        cert=union_size8()
        generate(cert,name,12,56,tree=True)
        for i,record in enumerate(cert["entries"]):
            window(record["machine"],name,str(i))
    elif n==9:
        roots=json.loads(subprocess.check_output(
            ["node", str(ROOT/"search"/"verify_bb110_size9.mjs"), "--lean-roots"],
            cwd=ROOT,text=True))
        for root in roots:
            name=f"Tree9R{root}"
            cert=run_export(None,root)
            generate(cert,name,12,56,tree=True)
            for i,record in enumerate(cert["entries"]):
                window(record["machine"],name,str(i))
            for i,link in enumerate(cert.get("links",[])):
                window(link["source"],name,f"link{i}Source")
    original=json.loads((ROOT/"data"/f"ca_growth_{n}.json").read_text())["rows"]
    needed={tuple(r["machine"]) for r in original}
    missing=needed-entries.keys()
    if missing:
        detail=", ".join("/".join(x) for x in sorted(missing)[:10])
        raise ValueError(f"{len(missing)} nonhalting leaf declarations missing: {detail}")
    out.parent.mkdir(parents=True,exist_ok=True)
    out.write_text(json.dumps({"size":n,"entries":[entries[key] for key in sorted(needed)]}, indent=2)+"\n")
    return out


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--size",type=int,required=True)
    parser.add_argument("--archive",type=Path,help="override the default data/size_N.json")
    parser.add_argument("--bound",type=int,help="override the archived claimed maximum")
    parser.add_argument("--manifest",type=Path,help="complete nonhalting leaf manifest; skip auto-discovery")
    parser.add_argument("--coverage-only",action="store_true",help="emit a conditional census, not an exact claim")
    parser.add_argument("--close-only",action="store_true",help="reuse existing generated archive modules")
    parser.add_argument("--merge-depth",type=int,default=60)
    parser.add_argument("--archive-jobs",type=int,help="for --build, bound parallel jobs for the archive stage")
    parser.add_argument("--build",action="store_true",help="actually invoke the Lean kernel")
    parser.add_argument("--receipt",type=Path,help="write JSON proof status here")
    a=parser.parse_args()
    if a.size<2 or a.merge_depth<1 or (a.bound is not None and a.bound<0):
        parser.error("invalid size, bound or merge depth")
    if a.archive_jobs is not None and (a.archive_jobs<1 or not a.build):
        parser.error("--archive-jobs needs --build and a positive job count")
    if a.coverage_only and (a.manifest or a.close_only):
        parser.error("--coverage-only cannot be combined with --manifest or --close-only")
    if not (TOOLS/"generate_archive_lean.py").is_file():
        parser.error("archive export script is missing from this checkout")
    if a.close_only and a.manifest is None:
        parser.error("--close-only needs --manifest")
    manual_leaf_free = False
    if not a.coverage_only and a.manifest is None and (a.size not in (8,9) or a.archive is not None):
        source=a.archive or (ROOT/"data"/f"size_{a.size}.json")
        if not source.is_file():
            parser.error("raw archive missing; supply --archive")
        rows=json.loads(source.read_text())["rows"]
        if any(row["kind"]=="unresolved" for row in rows):
            parser.error("this census needs a complete --manifest (or use --coverage-only)")
        manual_leaf_free=True
    manifest=a.manifest.resolve() if a.manifest else None
    if manifest is not None and not manifest.is_file():
        parser.error("--manifest does not name a file")
    target=f"Rule110.GeneratedArchive.Size{a.size}."+("Conditional" if a.coverage_only else "Exact")
    report={"size":a.size,"module":target,"claim":"conditional" if a.coverage_only else "exact",
            "status":"started","kernel_checked":False}
    def record():
        if a.receipt:
            a.receipt.parent.mkdir(parents=True,exist_ok=True)
            a.receipt.write_text(json.dumps(report,indent=2)+"\n")
    record()
    try:
        if not a.coverage_only and not manifest:
            manifest=GENERATED/f"Size{a.size}.manifest.json"
            if manual_leaf_free:
                manifest.parent.mkdir(parents=True,exist_ok=True)
                manifest.write_text(json.dumps({"size":a.size,"entries":[]})+"\n")
            else:
                manifest=automatic_leaves(a.size,a.merge_depth,manifest)
        opts=["--size",a.size]
        if a.archive is not None: opts+=["--archive",a.archive.resolve()]
        if a.bound is not None: opts+=["--bound",a.bound]
        if manifest is not None: opts+=["--manifest",manifest]
        if a.close_only: opts+=["--close-only"]
        run_tool("generate_archive_lean.py",*opts)
        report["status"]="generated"
        record()
        if a.build:
            if a.archive_jobs is None:
                subprocess.run(["lake","build",target],cwd=LEAN,check=True)
            else:
                subprocess.run(["lake","build","Rule110.Archive"],cwd=LEAN,check=True)
                if manifest:
                    labels=json.loads(manifest.read_text())["entries"]
                    for module in dict.fromkeys(e["module"] for e in labels):
                        subprocess.run(["lake","build",module],cwd=LEAN,check=True)
                run_tool("build_archive_lean.py","--root",LEAN,"--output",
                         LEAN/".lake"/"build"/"lib"/"lean","--size",a.size,
                         "--jobs",a.archive_jobs)
            report["status"]="checked"
            report["kernel_checked"]=True
            record()
            print(f"Kernel build succeeded: {target}.")
        else:
            print(f"Generated only, not verified: (cd lean && lake build {target})")
    except (ValueError,OSError,subprocess.CalledProcessError) as exc:
        report["status"]="failed"
        report["error"]=str(exc)
        record()
        raise SystemExit(f"Census proof not verified: {exc}") from exc


if __name__=="__main__":
    main()
