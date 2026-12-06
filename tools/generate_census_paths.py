#!/usr/bin/env python3
"""Generate Lean-checked finite halting and recurrence paths on stdout.

This is not an exhaustive-census exporter: growing-word, open-window,
shifted-link and separated-piece certificates use other proof paths or
still require Lean integration. Generation is not proof verification.
"""
import argparse
import json
import re
from pathlib import Path

import generate_certificates as core

ROOT = Path(core.__file__).resolve().parents[1]
CHAMPIONS = {
    8: (("1", "", "0010100"), 737),
    9: (("0", "", "00010111"), 1098),
    10: (("01", "", "00000101"), 1099),
    11: (("01", "0", "00001010"), 1099),
    12: (("01100101010", "", "1"), 1694),
}


def shifted_equal(source, target, delta):
    period = len(source[0]) * len(source[2]) * len(target[0]) * len(target[2])
    lo = min(0, -delta) - period
    hi = max(len(source[1]), len(target[1]) - delta) + period
    return all(core.at(source, i) == core.at(target, i + delta) for i in range(lo, hi))


def alignment(source, target, max_distance):
    guess = [0]
    for d in range(1, max_distance + 1):
        guess.extend((d, -d))
    for d in guess:
        if shifted_equal(source, target, d):
            return d
    raise ValueError("no returning shifted configuration found")


def source(row, batch, module, bound, use_cone=False):
    seed = tuple(row["machine"])
    if len(seed) != 3 or not seed[0] or not seed[2] or any(set(w) - {"0", "1"} for w in seed):
        raise ValueError("invalid Rule 110 machine")
    if row["kind"] == "halt":
        stop = row["t"]
        split = stop
    elif row["kind"] == "cycle":
        split = row["start"]
        if row["period"] < 1:
            raise ValueError("recurrence period must be positive")
        stop = split + row["period"]
    else:
        raise ValueError("no Lean finite-path certificate for this case kind")
    if split < 0:
        raise ValueError("negative prefix")
    states = [seed]
    shifts = []
    for _ in range(stop):
        after, delta = core.successor(states[-1])
        states.append(after)
        shifts.append(delta)
    if use_cone:
        if row["kind"] != "halt":
            raise ValueError("--packed-cone is only for halting records")
        pos = core.hit(states[stop])
        if pos is None:
            raise ValueError("generated last state does not contain the halt word")
        absolute_pos = core.integer(pos - sum(shifts))
        out = [
            "import Rule110.Census",
            "import Rule110.Cone",
            "set_option maxRecDepth 1000000",
            "set_option maxHeartbeats 0",
            f"namespace {module}",
            "open Rule110 Rule110.Census Rule110.Cone",
            f"def description : Machine := {core.machine(seed)}",
            f"theorem coneOk : machineConeCheck description {stop} {absolute_pos} = true := by decide +kernel",
            f"theorem halts : HaltsAt description.tape {stop} :=",
            f"  machineConeCheck_sound description {stop} {absolute_pos} coneOk",
            f"theorem lower_bound_witness : ∃ m : Machine, m.Valid ∧ m.size = {sum(map(len, seed))}"
            f" ∧ HaltsAt m.tape {stop} := ⟨description, by decide, by decide, halts⟩",
        ]
        if bound is not None:
            if stop > bound:
                raise ValueError("actual halt witness exceeds requested upper bound")
            out.append(f"def certified : Certified {bound} := "
                       f"⟨description, bounded_of_halt halts.1 (by decide)⟩")
        return "\n".join((*out, "#print axioms lower_bound_witness", f"end {module}", ""))
    out = [
        "import Rule110.Census",
        "set_option maxRecDepth 1000000",
        "set_option maxHeartbeats 0",
        f"namespace {module}",
        "open Rule110 Rule110.Census Rule110.WindowCertificate",
        f"def description : Machine := {core.machine(seed)}",
        "def s0 : Configuration := description.config",
    ]
    ends = set()

    def emit_prefix(key, start, end):
        def ty(i, j):
            return (
                f"(∀ k : Nat, k<{j-i} → Safe (run k s{i}.tape)) ∧ "
                f"ShiftEq (run {j-i} s{i}.tape) s{j}.tape"
            )

        if start == end:
            out.append(f"theorem {key} : {ty(start, end)} := "
                       "⟨by intro k hk; omega, ShiftEq.refl _⟩")
            return
        names = []
        for i in range(start, end, batch):
            j = min(i + batch, end)
            if j not in ends:
                out.append(f"def s{j} : Configuration := {core.config(states[j])}")
                ends.add(j)
            edges = ", ".join(
                f"⟨{(f's{k}' if k == j else core.config(states[k]))},"
                f"{core.integer(shifts[k-1])}⟩"
                for k in range(i + 1, j + 1)
            )
            e = f"edge{i}"
            block = f"block{i}"
            out.append(f"def {e} : List Edge := [{edges}]")
            out.append(f"theorem {e}Ok : packedPrefixCheck s{i} {e} = true := by decide +kernel")
            out.append(f"theorem {block} : {ty(i, j)} := "
                       f"packedPrefix_sound s{i} {e} {e}Ok")
            names.append(block)
        while len(names) > 1:
            names = [
                f"(prefix_join {names[i]} {names[i+1]})" if i + 1 < len(names) else names[i]
                for i in range(0, len(names), 2)
            ]
        out.append(f"theorem {key} : {ty(start, end)} := {names[0]}")

    emit_prefix("checkedPrefix", 0, split)
    if row["kind"] == "halt":
        pos = core.hit(states[stop])
        if pos is None:
            raise ValueError("generated last state does not contain the halt word")
        pos = core.integer(pos)
        out.extend((
            f"theorem matchAtEnd : matchWord s{stop}.tape {pos} H = true := by decide +kernel",
            f"theorem halts : HaltsAt description.tape {stop} := by",
            "  rw [← Machine.config_tape]",
            "  exact halt_of_safe_prefix checkedPrefix matchAtEnd",
            f"theorem lower_bound_witness : ∃ m : Machine, m.Valid ∧ m.size = {sum(map(len, seed))}"
            f" ∧ HaltsAt m.tape {stop} := ⟨description, by decide, by decide, halts⟩",
        ))
        if bound is not None:
            if stop > bound:
                raise ValueError("actual halt witness exceeds requested upper bound")
            out.append(f"def certified : Certified {bound} := "
                       f"⟨description, bounded_of_halt halts.1 (by decide)⟩")
        out.append("#print axioms lower_bound_witness")
    else:
        emit_prefix("checkedCycle", split, stop)
        d = alignment(states[stop], states[split], 4 * (len(states[stop][1]) +
                      len(states[split][1]) + stop + 64))
        d = core.integer(d)
        out.extend((
            f"theorem cycleAlignment : alignmentCheck s{stop} s{split} {d} = true := by decide +kernel",
            f"theorem later : Nonhalting s{split}.tape := by",
            f"  exact recurrent_nonhalting (period := {row['period']}) (by decide) checkedCycle.1",
            f"    (checkedCycle.2.trans (alignment_sound s{stop} s{split} {d} cycleAlignment))",
            "theorem neverHalts : Nonhalting description.tape := by",
            "  rw [← Machine.config_tape]",
            "  exact extend_nonhalting checkedPrefix later",
        ))
        if bound is not None:
            out.append(f"def certified : Certified {bound} := "
                       "⟨description, bounded_of_nonhalting neverHalts⟩")
        out.append("#print axioms neverHalts")
    return "\n".join((*out, f"end {module}", ""))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--size", type=int, required=True, choices=range(8, 13))
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--champion", action="store_true")
    mode.add_argument("--case", type=int, help="zero-based row index in data/size_N.json (sizes 8–10)")
    mode.add_argument("--machine", nargs=3, metavar=("L", "C", "R"),
                      help="explicit witness; use an empty argument for an empty center")
    parser.add_argument("--halt-time", type=int, help="claimed first hit for an explicit --machine")
    parser.add_argument("--batch", type=int, default=16)
    parser.add_argument("--packed-cone", action="store_true", help="use shrinking packed cones for halters")
    parser.add_argument("--bound", type=int, help="also export a typed per-machine bound")
    parser.add_argument("--namespace", default="Rule110.GeneratedCensus")
    args = parser.parse_args()
    if args.batch < 1:
        parser.error("--batch must be positive")
    if args.bound is not None and args.bound < 0:
        parser.error("--bound must be nonnegative")
    if re.fullmatch(r"[A-Z][A-Za-z0-9_]*(\.[A-Z][A-Za-z0-9_]*)*", args.namespace) is None:
        parser.error("invalid Lean namespace")
    if args.champion:
        m, t = CHAMPIONS[args.size]
        row = dict(machine=m, kind="halt", t=t)
    elif args.machine is not None:
        if args.halt_time is None or args.halt_time < 0:
            parser.error("--machine requires nonnegative --halt-time")
        row = dict(machine=args.machine, kind="halt", t=args.halt_time)
    else:
        if args.size > 10 or args.case < 0:
            parser.error("--case requires a retained census (size 8, 9 or 10) and a nonnegative index")
        case = json.loads((ROOT / "data" / f"size_{args.size}.json").read_text())["rows"]
        if args.case >= len(case):
            parser.error("--case beyond end of archived rows")
        row = case[args.case]
    if sum(map(len, row["machine"])) != args.size:
        parser.error("machine description does not have requested size")
    print(source(row, args.batch, args.namespace, args.bound, args.packed_cone), end="")


if __name__ == "__main__":
    main()
