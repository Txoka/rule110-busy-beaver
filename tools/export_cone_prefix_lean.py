#!/usr/bin/env python3
"""Emit a finite, halt-free Rule 110 prefix linking an input to a proved tail."""
import argparse
import json
from pathlib import Path
import re
import sys
from export_growing_word_lean import trace, lit

def render(machine, steps, module, width, expected=None):
    if steps<0 or width<1 or not machine[0] or not machine[2]:
        raise ValueError("nonempty tails, nonnegative steps and positive chunk required")
    if any(re.fullmatch(r"[01]*",word) is None for word in machine):
        raise ValueError("binary words required")
    if re.fullmatch(r"[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z][A-Za-z0-9_]*)*",module) is None:
        raise ValueError("invalid module namespace")
    frames, deltas = trace(machine, steps)
    if expected is not None and tuple(expected)!=frames[-1]:
        raise ValueError("computed entry disagrees with supplied certificate")
    rows=["import Rule110.ConePrefix",f"namespace {module}","open Rule110",
          "set_option maxHeartbeats 0","set_option maxRecDepth 1000000"]
    add=rows.append
    add(f"def machine : Configuration := {lit(frames[0])}")
    add(f"def entry : Configuration := {lit(frames[-1])}")
    if not steps:
        add("theorem fromEntry (h : Nonhalting entry.tape) : Nonhalting machine.tape := h")
    else:
        cutoffs=list(range(0,steps,width))
        for i in cutoffs[1:]:
            add(f"def s{i} : Configuration := {lit(frames[i])}")
        for i in reversed(cutoffs):
            j=min(i+width,steps)
            start="machine" if i==0 else f"s{i}"
            end="entry" if j==steps else f"s{j}"
            hypothesis="h" if j==steps else f"bridge{j} h"
            add(f"theorem bridge{i} (h : Nonhalting entry.tape) : Nonhalting {start}.tape :=")
            add(f"  ConePrefix.from_later {start} {end} {j-i} ({sum(deltas[i:j])} : Int) (by decide +kernel) ({hypothesis})")
        add("theorem fromEntry (h : Nonhalting entry.tape) : Nonhalting machine.tape := bridge0 h")
    add("#print axioms fromEntry")
    add(f"end {module}")
    return "\n".join(rows)+"\n"

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("left")
    parser.add_argument("center")
    parser.add_argument("right")
    parser.add_argument("steps",type=int)
    parser.add_argument("--chunk",type=int,default=56)
    parser.add_argument("--expected",type=Path,help="JSON array [left, center, right] at end")
    parser.add_argument("--module",required=True)
    parser.add_argument("--out",type=Path,required=True)
    a=parser.parse_args()
    if hasattr(sys, "set_int_max_str_digits"):
        sys.set_int_max_str_digits(0)
    exp=json.loads(a.expected.read_text()) if a.expected else None
    content=render((a.left,a.center,a.right),a.steps,a.module,a.chunk,exp)
    a.out.parent.mkdir(parents=True,exist_ok=True)
    a.out.write_text(content)

if __name__=="__main__":
    main()
