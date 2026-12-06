#!/usr/bin/env python3
"""Emit kernel-checkable Lean data and theorems from a window certificate.

The untrusted exporter and this script produce candidate proof inputs. Lean
checks every input-window update, each finite path, and the complete entry
window interval, including periodic tails. Generated files are not proof
receipts: run the printed lake command before making a formal claim.
"""
import argparse
import json
from pathlib import Path
import re
import subprocess

from generate_certificates import config, integer, machine, successor

ROOT = Path(__file__).resolve().parents[1]
BUCKETS = 257  # Rule110.WindowCertificate.bucketCount
OPTS = ["set_option maxRecDepth 1000000", "set_option maxHeartbeats 0"]
GEN = ROOT / "lean/Rule110/GeneratedWindows"


def dispatch(rows, var, start=0):
    """Emit a balanced numeric dispatch tree, not a linear chain of matches."""
    if len(rows) == 1:
        return rows[0]
    split = len(rows) // 2
    return (f"(if {var} < {start + split} then {dispatch(rows[:split], var, start)}"
            f" else {dispatch(rows[split:], var, start + split)})")


def run_export(group, root):
    if group is not None:
        cmd = ["node", str(ROOT / "search" / "verify_bb110_size8.js"), "--lean-group", str(group)]
    else:
        cmd = ["node", str(ROOT / "search" / "verify_bb110_size9.mjs"), "--lean-root", str(root)]
    return json.loads(subprocess.check_output(cmd, cwd=ROOT, text=True))


def bits_le(bits):
    return int(bits[::-1], 2)


def lean_tree(words):
    if not words:
        return ".none"
    mid = len(words)//2
    return f"(.node {words[mid]} {lean_tree(words[:mid])} {lean_tree(words[mid+1:])})"


def generate(cert, name, batch, prefix_batch, selected=None, tree=False):
    if not re.fullmatch(r"[A-Z][A-Za-z0-9_]*", name):
        raise ValueError("use a Lean module name beginning with a capital letter")
    if batch<1 or prefix_batch<1:
        raise ValueError("batches must be positive")
    k, period = cert["width"], cert["period"]
    table, entries = cert["table"], cert["entries"]
    if not isinstance(k, int) or k<14 or not isinstance(period, int) or period<1 or len(table)!=period:
        raise ValueError("invalid width or phase count")
    if not entries:
        raise ValueError("no entry configurations")
    if selected is not None and not 0 <= selected < len(entries):
        raise ValueError("entry index out of range")
    folder = GEN / name
    folder.mkdir(parents=True, exist_ok=True)
    ns = f"Rule110.GeneratedWindows.{name}"

    names = {
        "batchCheck": "treeBatchCheck", "bucketCheck": "treeBucketCheck",
        "batch_sound": "treeBatch_sound", "Checked": "TreeChecked",
        "packedEntryCheck": "treeEntryCheck", "packedEntry_sound": "treeEntry_sound",
        "nonhalting closed": "tree_nonhalting closed",
    }
    substitutions = re.compile("|".join(r"\b"+re.escape(x)+r"\b" for x in names))
    typ = "Tree" if tree else "Array Nat"
    empty = ".none" if tree else "#[]"

    def write(file, imports, body):
        header = [*(f"import {imp}" for imp in imports), *OPTS, f"namespace {ns}",
                  "open Rule110 Rule110.WindowCertificate" + (" Rule110.TreeWindow" if tree else "")]
        if tree:
            body = [substitutions.sub(lambda m: names[m.group()], line) for line in body]
        (folder/f"{file}.lean").write_text("\n".join([*header, *body, f"end {ns}", ""]), encoding="utf-8")

    modules = []
    for phase, words in enumerate(table):
        bins = [set() for _ in range(BUCKETS)]
        for w in words:
            if len(w)!=k or set(w)-set("01"):
                raise ValueError("malformed window")
            x = bits_le(w)
            bins[x % BUCKETS].add(x)
        data = [lean_tree(sorted(xs)) if tree else "#["+",".join(map(str,sorted(xs)))+"]" for xs in bins]
        mod = f"DataP{phase:02}"
        modules.append(f"{ns}.{mod}")
        expression = dispatch([f"bucket{phase}_{b}" for b in range(BUCKETS)], "b")
        write(mod, ["Rule110.TreeWindow" if tree else "Rule110.WindowCertificate"],
              [*(f"def bucket{phase}_{b} : {typ} := {ws}" for b, ws in enumerate(data)),
               f"def phase{phase} (b : Nat) : {typ} := if b < {BUCKETS} then {expression} else {empty}"])
    expression = dispatch([f"phase{p} b" for p in range(period)], "p")
    write("Data", modules, [f"def rows (p b : Nat) : {typ} := if p < {period} then {expression} else {empty}"])

    phases = []
    for phase in range(period):
        mod = f"CheckP{phase:02}"
        phases.append(f"{ns}.{mod}")
        blocks = [(b, min(batch, BUCKETS-b)) for b in range(0,BUCKETS,batch)]
        body = [f"theorem batch{phase}_{b} : batchCheck rows {k} {period} {phase} {b} {length} = true := by decide +kernel"
                for b,length in blocks]
        body += [f"theorem phase{phase}_ok (b : Nat) (hb : b<bucketCount) :",
                 f"    bucketCheck rows {k} {period} {phase} b = true := by",
                 "  change b < 257 at hb"]
        indent = "  "
        for b,length in blocks[:-1]:
            body += [f"{indent}by_cases h : b < {b+length}",
                     f"{indent}· exact batch_sound batch{phase}_{b} (by omega) h",
                     f"{indent}·"]
            indent += "  "
        b,_ = blocks[-1]
        body += [f"{indent}exact batch_sound batch{phase}_{b} (by omega) (by omega)"]
        # The target uses windows of concrete width, the same fixed phase
        # period as the exporter, and the collision-checked membership code.
        write(mod, [f"{ns}.Data"], body)
    body = [f"theorem closed : Checked rows {k} {period} := by",
            "  intro p hp b hb"]
    indent = "  "
    for phase in range(period-1):
        body += [f"{indent}by_cases h : p = {phase}",
                 f"{indent}· subst p; exact phase{phase}_ok b hb",
                 f"{indent}·"]
        indent += "  "
    body += [f"{indent}have h : p = {period-1} := by omega",
             f"{indent}subst p; exact phase{period-1}_ok b hb"]
    write("Closure", phases, body)

    def emit_path(seed, n, idx):
        if len(seed)!=3 or not seed[0] or not seed[-1] or any(set(w)-set("01") for w in seed):
            raise ValueError("invalid machine description")
        if not isinstance(n,int) or n<0:
            raise ValueError("invalid prefix length")
        states = [seed]
        deltas = []
        for _ in range(n):
            new, d = successor(states[-1])
            states.append(new)
            deltas.append(d)
        decl = [f"def seed{idx} : Machine := {machine(seed)}"]
        # Use the existing machine configuration definition at time zero.
        decl += [f"def state{idx}_0 : Configuration := seed{idx}.config"]
        starts = list(range(0,n,prefix_batch))
        for end in [min(n,b+prefix_batch) for b in starts]:
            decl += [f"def state{idx}_{end} : Configuration := {config(states[end])}"]
        for b in starts:
            end = min(n,b+prefix_batch)
            if tree:
                state = f"state{idx}_{b}"
                target = f"state{idx}_{end}"
                d = integer(sum(deltas[b:end]))
                decl += [
                    f"theorem part{idx}_{b} : (∀ m : Nat, m<{end-b} → Safe (run m {state}.tape)) ∧",
                    f"    ShiftEq (run {end-b} {state}.tape) {target}.tape :=",
                    f"  Rule110.ConePrefix.sound {state} {target} {end-b} {d} (by decide +kernel)",
                ]
            else:
                edges = ",".join(
                    f"⟨{(f'state{idx}_{j}' if j==end else config(states[j]))},{integer(deltas[j-1])}⟩"
                    for j in range(b+1,end+1)
                )
                state = f"state{idx}_{b}"
                decl += [
                    f"def path{idx}_{b} : List Edge := [{edges}]",
                    f"theorem path{idx}_{b}_ok : packedPrefixCheck {state} path{idx}_{b} = true := by decide +kernel",
                    f"theorem part{idx}_{b} : (∀ m : Nat, m<{end-b} → Safe (run m {state}.tape)) ∧",
                    f"    ShiftEq (run {end-b} {state}.tape) state{idx}_{end}.tape :=",
                    f"  packedPrefix_sound {state} path{idx}_{b} path{idx}_{b}_ok",
                ]
        if n==0:
            pre = "⟨by intro m hm; omega, ShiftEq.refl _⟩"
        else:
            pre=f"part{idx}_0"
            for b in starts[1:]:
                pre=f"(prefix_join {pre} part{idx}_{b})"
        decl += [
            f"theorem prefix{idx}_ok : (∀ m : Nat, m<{n} → Safe (run m state{idx}_0.tape)) ∧",
            f"    ShiftEq (run {n} state{idx}_0.tape) state{idx}_{n}.tape :=",
            f"  {pre}",
        ]
        return decl, sum(deltas)

    present = {}
    finals = []
    for idx, record in enumerate(entries):
        if selected is not None and idx!=selected:
            continue
        seed = tuple(record["machine"])
        n, phase = record["time"], record["phase"]
        if not isinstance(phase,int) or not 0<=phase<period:
            raise ValueError("invalid entry phase")
        decl, _ = emit_path(seed, n, str(idx))
        decl += [
            f"theorem entry{idx}_ok : packedEntryCheck rows {k} {phase} state{idx}_{n} = true := by decide +kernel",
        ]
        write(f"Entry{idx:02}", [f"{ns}.Data","Rule110.Machine","Rule110.WindowPrefix"] + (["Rule110.ConePrefix"] if tree else []), decl)
        finals.append((idx,n,phase))
        present[seed] = str(idx)
    linkmods, link_finals = [], []
    if selected is None:
        for i, certlink in enumerate(cert.get("links", [])):
            source, target = tuple(certlink["source"]), tuple(certlink["target"])
            if source in present or target not in present:
                raise ValueError("equality links must be ordered from the verified root")
            n,u,d = certlink["time"],certlink["targetTime"],certlink["shift"]
            if not isinstance(d,int):
                raise ValueError("invalid equality shift")
            a,b = f"link{i}Source", f"link{i}Target"
            ds,delta_src = emit_path(source,n,a)
            dt,delta_dst = emit_path(target,u,b)
            shift = integer(delta_dst-delta_src-d)
            module = f"Link{i:03}"
            linkmods.append(f"{ns}.{module}")
            write(module, ["Rule110.WindowLinks","Rule110.WindowPrefix","Rule110.Machine"] + (["Rule110.ConePrefix"] if tree else []), ds+dt+[
                f"theorem link{i}_ok : alignmentCheck state{a}_{n} state{b}_{u} {shift} = true := by decide +kernel"])
            link_finals += [
                f"theorem seed{a}_nonhalting : Nonhalting seed{a}.tape := by",
                f"  rw [← Machine.config_tape]",
                f"  have ht : Nonhalting state{b}_0.tape := by",
                f"    rw [show state{b}_0.tape = seed{b}.tape from Machine.config_tape _]",
                f"    exact seed{present[target]}_nonhalting",
                f"  exact aligned_nonhalting prefix{a}_ok prefix{b}_ok.2",
                f"    (alignment_sound _ _ _ link{i}_ok) ht",
                f"#print axioms seed{a}_nonhalting",
            ]
            present[source]=a
    imports = [f"{ns}.Closure",*(f"{ns}.Entry{idx:02}" for idx,_,_ in finals),*linkmods]
    body = []
    for idx,n,phase in finals:
        body += [f"theorem seed{idx}_nonhalting : Nonhalting seed{idx}.tape := by",
                 f"  rw [← Machine.config_tape]",
                 f"  exact extend_nonhalting prefix{idx}_ok",
                 f"    (nonhalting closed (by decide) (by decide : {phase}<{period}) (packedEntry_sound entry{idx}_ok))",
                 f"#print axioms seed{idx}_nonhalting"]
    write("Verified", imports, body+link_finals)
    print(f"cd lean && lake build {ns}.Verified")


def union_size8():
    """Untrusted proposal: align time phases by overlap, then take the union.
    Lean independently checks the larger table's closure and every entry.
    A union of closed tables is not assumed to be closed.
    """
    certs = [run_export(i, None) for i in range(3)]
    p, k = certs[0]["period"], certs[0]["width"]
    if any((c["period"], c["width"]) != (p,k) for c in certs):
        raise ValueError("the frontier tables have incompatible widths or periods")
    sets = [[set(words) for words in cert["table"]] for cert in certs]
    out = [set() for _ in range(p)]
    entries = []
    for cert, rows in zip(certs, sets):
        shift = max(range(p), key=lambda d: sum(len(s & sets[0][(i+d)%p])
                                                  for i,s in enumerate(rows)))
        for i, words in enumerate(rows):
            out[(i+shift)%p].update(words)
        entries.extend(dict(e,phase=(e["phase"]+shift)%p) for e in cert["entries"])
    return dict(width=k,period=p,table=[sorted(t) for t in out],entries=entries)


def aggregate(args):
    if args.name or args.entry_index is not None:
        raise ValueError("--all-size8 and --all-size9 do not take --name or --entry-index")
    if args.all_size8:
        names = [f"{'Tree' if args.tree else 'Size'}8G{i}" for i in range(3)]
        for i, name in enumerate(names):
            generate(run_export(i,None),name,args.bucket_batch,args.prefix_batch,tree=args.tree)
        total = "Tree8" if args.tree else "Size8"
    else:
        roots = json.loads(subprocess.check_output(
            ["node", str(ROOT/"search/verify_bb110_size9.mjs"), "--lean-roots"],
            cwd=ROOT, text=True))
        names = [f"{'Tree' if args.tree else 'Size'}9R{i}" for i in roots]
        for i, name in zip(roots,names):
            generate(run_export(None,i),name,args.bucket_batch,args.prefix_batch,tree=args.tree)
        total = "Tree9" if args.tree else "Size9"
    (GEN/f"{total}.lean").write_text(
        "".join(f"import Rule110.GeneratedWindows.{name}.Verified\n" for name in names),
        encoding="utf-8")
    print(f"cd lean && lake build Rule110.GeneratedWindows.{total}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    source = parser.add_mutually_exclusive_group(required=True)
    source.add_argument("--unified-size8", action="store_true", help="emit the whole size-8 frontier with one shared Lean-checked table")
    source.add_argument("--all-size8", action="store_true", help="emit all nine size-8 frontier proofs")
    source.add_argument("--all-size9", action="store_true", help="emit all size-9 components, including their size-8 roots")
    source.add_argument("--size8-group", type=int, choices=range(3))
    source.add_argument("--size9-root", type=int, help="representative ID from the archived equality forest")
    source.add_argument("--input", type=Path, help="custom JSON with width, period, table and entry records")
    parser.add_argument("--name", help="generated module name (required with --input)")
    parser.add_argument("--bucket-batch", type=int, default=16)
    parser.add_argument("--prefix-batch", type=int, default=16)
    parser.add_argument("--tree",action="store_true",help="use kernel-friendly membership trees and cone prefixes")
    parser.add_argument("--entry-index", type=int, help="emit only this entry proof for a faster checkpoint")
    args = parser.parse_args()
    if args.unified_size8:
        if args.entry_index is not None:
            parser.error("--unified-size8 checks all nine entries")
        generate(union_size8(), args.name or "Union8", args.bucket_batch, args.prefix_batch,
                 tree=True)
        return
    if args.all_size8 or args.all_size9:
        aggregate(args)
        return
    if args.input and not args.name:
        parser.error("--input requires --name")
    data = json.loads(args.input.read_text()) if args.input else run_export(args.size8_group,args.size9_root)
    name = args.name or (f"Size8G{args.size8_group}" if args.size8_group is not None else f"Size9R{args.size9_root}")
    generate(data,name,args.bucket_batch,args.prefix_batch,args.entry_index,tree=args.tree)


if __name__ == "__main__":
    main()
