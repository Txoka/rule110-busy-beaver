#!/usr/bin/env python3
"""Import the 24 saved Rule 110 size-10 window roots without rerunning search."""
import argparse
import gzip
import json
from pathlib import Path
import re
from export_frontier_links_lean import archive_path, machine
from generate_window_lean import generate, GEN

def load_tables(archive):
    path=archive/"size10-probe"
    names=sorted(f for f in path.iterdir() if re.fullmatch(r"table-\d\d\.json(?:\.gz)?",f.name))
    if len(names)!=24:
        raise ValueError(f"{path}: expected exactly 24 window roots")
    return names

def export(archive, batch=12, prefix_batch=56, index=None):
    rows=[]
    for i,f in enumerate(load_tables(archive)):
        if index is not None and i!=index:
            continue
        opener=gzip.open if f.suffix==".gz" else open
        with opener(f,"rt") as s:
            cert=json.load(s)
        if len(cert["entries"])!=1:
            raise ValueError(f"{f}: expected a single window entry")
        name=f"Tree10W{i:02d}"
        generate(cert,name,batch,prefix_batch,tree=True)
        ns="Rule110.GeneratedWindows."+name
        rows.append({"machine":machine(cert["entries"][0]["machine"]),"module":ns+".Verified",
                     "theorem":ns+".seed0_nonhalting"})
    if not rows:
        raise ValueError("table index not found")
    return rows

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--archive",type=Path)
    parser.add_argument("--index",type=int)
    parser.add_argument("--manifest",type=Path,default=GEN/"Size10-window-roots.json")
    args=parser.parse_args()
    rows=export(archive_path(10,args.archive),index=args.index)
    args.manifest.parent.mkdir(parents=True,exist_ok=True)
    args.manifest.write_text(json.dumps({"size":10,"entries":rows},indent=2)+"\n")
    print(f"Generated {len(rows)} window-root sources; no kernel build has run.")

if __name__=="__main__":
    main()
