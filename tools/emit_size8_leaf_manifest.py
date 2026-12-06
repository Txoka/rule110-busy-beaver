#!/usr/bin/env python3
"""Describe the 256 leaves for the Rule 110 size-8 Lean census.

The manifest is untrusted metadata. The final Lean census checks each
referenced theorem's actual machine and full coverage before it can conclude
an exact value.
"""
import argparse
import json
from pathlib import Path
from export_growing_word_lean import load_records, merger_plan
from generate_window_lean import union_size8

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out",type=Path,required=True)
    parser.add_argument("--merge-depth",type=int,default=60)
    args=parser.parse_args()
    ct=load_records(8,None)
    plan=merger_plan(ct,args.merge_depth)
    items=[]
    for i,rec in enumerate(ct):
        ns=f"Rule110.GeneratedGrowing.Size8Case{i:04d}"
        module=ns if plan[i] is None else "Rule110.GeneratedGrowing.Size8Links"
        items.append({"machine":rec[0],"module":module,"theorem":ns+".nonhalting"})
    base="Rule110.GeneratedWindows.Union8"
    for i,r in enumerate(union_size8()["entries"]):
        items.append({"machine":r["machine"],"module":base+".Verified","theorem":f"{base}.seed{i}_nonhalting"})
    if len(items)!=256 or len({tuple(e["machine"]) for e in items})!=256:
        raise ValueError("unexpected duplicate or incomplete size-8 frontier")
    args.out.parent.mkdir(parents=True,exist_ok=True)
    args.out.write_text(json.dumps({"size":8,"entries":items},indent=2)+"\n")

if __name__=="__main__":
    main()
