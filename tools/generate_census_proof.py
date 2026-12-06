#!/usr/bin/env python3
"""Generate and optionally kernel-build a Rule 110 census proof for size N.

The checked catalogue is generic in N. Sizes 8 through 12 have leaf adapters; sizes 11 and 12 can reconstruct their
annotated quotient archives. For a different complete census provide its archive, bound and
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


def growing_leaves(n, depth, archive=None):
    records=load_records(n,archive)
    plan=merger_plan(records,depth)
    args=["--size",n,"--all","--early","--cone-prefix",
          "--merge-depth",depth,"--merge-pack","--out",GROW]
    if archive is not None:
        args+=["--source",archive]
    run_tool("export_growing_word_lean.py",*args)
    growing_ns="Rule110.GeneratedGrowing"
    entries={}
    for i,rec in enumerate(records):
        machine=tuple(rec[0])
        name=f"{growing_ns}.Size{n}Case{i:04d}"
        module=name if plan[i] is None else f"{growing_ns}.Size{n}Links"
        entries[machine]={"machine":machine,"module":module,"theorem":name+".nonhalting"}
    return entries


def automatic_leaves(n, depth, out):
    entries=growing_leaves(n,depth)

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


def size10_leaves(depth,out,raw,growth,earlier_paths):
    from export_frontier_links_lean import archive_path,array
    from export_depth10_windows_lean import export
    archive=archive_path(10,None)
    wanted={tuple(r["machine"]) for r in json.loads(raw.read_text())["rows"] if r["kind"]=="unresolved"}
    old_targets={tuple(r[2]) for r in array(archive/"reuse-size9.mjs","links")}
    known={}
    for n in (8,9):
        destination=GENERATED/f"Size{n}.manifest.json"
        if n in earlier_paths:
            destination=earlier_paths[n]
        elif not destination.is_file():
            automatic_leaves(n,depth,destination)
        rows=json.loads(destination.read_text())["entries"]
        known.update({tuple(r["machine"]):r for r in rows})
    if not old_targets<=known.keys():
        raise ValueError(f"earlier manifests omit {len(old_targets-known.keys())} required targets")
    entries=growing_leaves(10,depth,growth)
    roots=export(archive)
    deep=LEAN/"Rule110"/"GeneratedFrontier"/"Size10"
    deep.mkdir(parents=True,exist_ok=True)
    seeds=[known[t] for t in sorted(old_targets)]+roots
    seed_file=deep/"seeds.json"
    seed_file.write_text(json.dumps({"entries":seeds},indent=2)+"\n")
    run_tool("export_frontier_links_lean.py","--size",10,"--root",LEAN,"--resolve","--seeds",seed_file)
    resolved=json.loads((deep/"manifest.json").read_text())["entries"]
    for row in resolved:
        entries.setdefault(tuple(row["machine"]),row)
    missing=wanted-entries.keys()
    if missing:
        detail=", ".join("/".join(x) for x in sorted(missing)[:10])
        raise ValueError(f"{len(missing)} nonhalting assignments still missing: {detail}")
    out.parent.mkdir(parents=True,exist_ok=True)
    out.write_text(json.dumps({"size":10,"entries":[entries[key] for key in sorted(wanted)]},indent=2)+"\n")
    return out


def ensure_quotient(n):
    archived=ROOT/"data"/f"size_{n}.json"
    if archived.is_file():
        return archived
    directory=GENERATED/"Raw"
    target=directory/f"size_{n}.json"
    if not target.is_file():
        run_tool("export_quotient_archive.py","--sizes",n,"--out-dir",directory)
    return target


def later_leaves(size,out,raw,earlier_paths,window_manifest):
    from export_frontier_links_lean import archive_path, quotient_rows, records
    if not raw.is_file():
        raise ValueError(f"{raw}: generate the annotated quotient archive or supply --archive")
    seek={tuple(r["machine"]) for r in json.loads(raw.read_text())["rows"] if r["kind"]=="unresolved"}
    data=archive_path(size,None)
    archived=records(size,data)
    quotient=quotient_rows(raw,size)
    if not quotient:
        raise ValueError("later automatic adapter needs a raw archive with quotient annotations")
    older={}
    for n in (10,11):
        if n>=size:break
        where=earlier_paths.get(n)
        if where is None:
            where=(LEAN/"Rule110"/"GeneratedFrontier"/"Size11"/"manifest.json"
                   if n==11 else GENERATED/"Size10.manifest.json")
        if not where.is_file():
            if n==10:
                size10_leaves(60,where,ROOT/"data"/"size_10.json",ROOT/"data"/"ca_growth_10.json",{})
            else:
                earlier_out=GENERATED/"Size11.manifest.json"
                later_leaves(11,earlier_out,ensure_quotient(11),{},None)
        entries=json.loads(where.read_text())
        if entries["size"]!=n:
            raise ValueError(f"earlier manifest {where} has the wrong size")
        older.update({tuple(row["machine"]):row for row in entries["entries"]})
    old_targets={tuple(r[2]) for r,_ in [*archived,*quotient] if sum(map(len,r[2]))<size}
    if not old_targets<=older.keys():
        raise ValueError(f"earlier proof manifests omit {len(old_targets-older.keys())} targets")
    seeds=[older[key] for key in sorted(old_targets)]
    if window_manifest is None:
        run_tool("export_spatial_windows_lean.py","--all","--resume","--root",LEAN,"--size",size)
        window_manifest=LEAN/"Rule110"/"GeneratedSpatial"/f"Size{size}"/"manifest.json"
    window=json.loads(window_manifest.read_text())
    if window["size"]!=size:
        raise ValueError("spatial-window manifest has the wrong size")
    seeds.extend(window["entries"])
    if size==11:
        seeds.extend(growing_leaves(11,60).values())
        mod="Rule110.GeneratedSeparated.Complete11"
        seeds.append({"machine":["10000100","0","01"],"module":mod,"theorem":mod+".nonhalting"})
    else:
        mod="Rule110.GeneratedSeparated.Auto12"
        run_tool("generate_separated_lean.py", data/"pieces.json", "--root",LEAN,"--module",mod,"--all","--complete")
        for i,row in enumerate(json.loads((data/"pieces.json").read_text())):
            one=f"{mod}.Case{i:04d}.Complete"
            seeds.append({"machine":row["machine"],"module":one,"theorem":one+".nonhalting"})
    deep=LEAN/"Rule110"/"GeneratedFrontier"/f"Size{size}"
    deep.mkdir(parents=True,exist_ok=True)
    seed_file=deep/"seeds.json"
    seed_file.write_text(json.dumps({"entries":seeds},indent=2)+"\n")
    run_tool("export_frontier_links_lean.py","--size",size,"--root",LEAN,"--resolve",
             "--quotient",raw,"--seeds",seed_file)
    resolved=json.loads((deep/"manifest.json").read_text())["entries"]
    by_machine={tuple(row["machine"]):row for row in resolved}
    missing=seek-by_machine.keys()
    if missing:
        detail=", ".join("/".join(x) for x in sorted(missing)[:10])
        raise ValueError(f"{len(missing)} nonhalting assignments still missing: {detail}")
    out.parent.mkdir(parents=True,exist_ok=True)
    out.write_text(json.dumps({"size":size,"entries":[by_machine[key] for key in sorted(seek)]},indent=2)+"\n")
    return out


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--size",type=int,required=True)
    parser.add_argument("--archive",type=Path,help="override the default data/size_N.json")
    parser.add_argument("--bound",type=int,help="override the archived claimed maximum")
    parser.add_argument("--growth-archive",type=Path,help="size-10 growing-word archive override")
    parser.add_argument("--earlier-manifest",type=Path,action="append",default=[],
                        help="reuse a generated earlier-size manifest for a later census")
    parser.add_argument("--window-manifest",type=Path,help="reuse already exported spatial windows for size 11 or 12")
    parser.add_argument("--max-nodes",type=int,help="override finite archive graph cap")
    parser.add_argument("--manifest",type=Path,help="complete nonhalting leaf manifest; skip auto-discovery")
    parser.add_argument("--coverage-only",action="store_true",help="emit a conditional census, not an exact claim")
    parser.add_argument("--close-only",action="store_true",help="reuse existing generated archive modules")
    parser.add_argument("--merge-depth",type=int,default=60)
    parser.add_argument("--archive-jobs",type=int,help="for --build, bound parallel jobs for the archive stage")
    parser.add_argument("--build",action="store_true",help="actually invoke the Lean kernel")
    parser.add_argument("--receipt",type=Path,help="write JSON proof status here")
    a=parser.parse_args()
    if a.growth_archive and a.size!=10:
        parser.error("growth archive override is for size 10")
    if a.earlier_manifest and a.size not in (10,11,12):
        parser.error("earlier manifests are for sizes 10 through 12")
    if a.window_manifest is not None and a.size not in (11,12):
        parser.error("window-manifest override is for sizes 11 and 12")
    if a.max_nodes is not None and a.max_nodes<1:
        parser.error("--max-nodes must be positive")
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
    if not a.coverage_only and a.manifest is None and (a.size not in (8,9,10,11,12) or (a.archive is not None and a.size in (8,9))):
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
    raw_input=(a.archive.resolve() if a.archive is not None else
               (ensure_quotient(a.size) if a.size in (11,12) and not a.close_only else None))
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
                if a.size in (10,11,12):
                    earlier={}
                    allowed={10:(8,9),11:(10,),12:(10,11)}[a.size]
                    for file in a.earlier_manifest:
                        old=json.loads(file.read_text())["size"]
                        if old not in allowed or old in earlier:
                            raise ValueError(f"earlier manifests must be distinct sizes from {allowed}")
                        earlier[old]=file.resolve()
                    raw=raw_input or ROOT/"data"/f"size_{a.size}.json"
                    if a.size==10:
                        manifest=size10_leaves(a.merge_depth,manifest,raw,
                            a.growth_archive or (ROOT/"data"/"ca_growth_10.json"),earlier)
                    else:
                        manifest=later_leaves(a.size,manifest,raw,earlier,a.window_manifest)
                else:
                    manifest=automatic_leaves(a.size,a.merge_depth,manifest)
        opts=["--size",a.size]
        if raw_input is not None: opts+=["--archive",raw_input]
        if a.bound is not None: opts+=["--bound",a.bound]
        if manifest is not None: opts+=["--manifest",manifest]
        if a.close_only: opts+=["--close-only"]
        if a.max_nodes is not None or a.size>=12:
            opts+=["--max-nodes",a.max_nodes or 1_500_000]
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
