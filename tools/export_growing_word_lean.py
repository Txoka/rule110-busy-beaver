#!/usr/bin/env python3
"""Find splice cuts and emit complete Lean nonhalting proofs from growing-word records."""
import argparse
import functools
import json
from pathlib import Path

import sys

ROOT = Path(__file__).resolve().parents[1]
RULE = "01110110"


def bits(w):
    return int(w[::-1] or "0", 2)


def arr(w):
    return "#[" + ",".join("true" if b == "1" else "false" for b in w) + "]"


def lit(conf):
    l, c, r = conf
    return f"⟨{arr(l)},⟨{len(c)},{bits(c)}⟩,{arr(r)}⟩"


def rotate(w, j):
    i = j % len(w)
    return w[i:] + w[:i]


def primitive(w):
    return next(w[:i] for i in range(1, len(w)+1)
                if len(w) % i == 0 and w[:i] * (len(w)//i) == w)


@functools.lru_cache(maxsize=None)
def tail(w):
    return primitive("".join(RULE[int(w[i-1]+c+w[(i+1)%len(w)], 2)]
                             for i, c in enumerate(w)))


def at(conf, i):
    l, c, r = conf
    if i < 0:
        return l[i % len(l)]
    return c[i] if i < len(c) else r[(i-len(c)) % len(r)]


def advance(conf):
    l, c, r = conf
    x = bits(c) << 2 | int(l[-1]) << 1 | int(l[-2 % len(l)])
    x |= int(r[0]) << (len(c)+2) | int(r[1 % len(r)]) << (len(c)+3)
    v = (((x | (x>>1)) & ~((x<<1)&x&(x>>1)))>>1) & ((1<<(len(c)+2))-1)
    w = format(v, f"0{len(c)+2}b")[::-1]
    l, r = rotate(tail(l), -1), rotate(tail(r), 1)
    a, b = 0, len(w)
    while a < b and w[a] == l[a % len(l)]:
        a += 1
    while b > a and w[b-1] == r[(b-1-len(w)) % len(r)]:
        b -= 1
    return (rotate(l, a), w[a:b], rotate(r, b-len(w))), 1-a


def band(conf, period, start, stop):
    return all(at(conf, i) == at(conf, i-period) for i in range(start, stop))


def trace(conf, n):
    frames, deltas = [tuple(conf)], []
    for _ in range(n):
        node, d = advance(frames[-1])
        frames.append(node)
        deltas.append(d)
    return frames, deltas


def find_cut(frames, deltas, p):
    l, start, r = frames[0]
    lf, finish, rf = frames[-1]
    if (lf, rf) != (l, r) or len(finish) != len(start)+p:
        return None
    acc = [0]
    for d in deltas:
        acc.append(acc[-1] + d)
    # A splice cannot be to the right of the first differing cell or
    # to the left of the matching right suffix. This avoids quadratic
    # candidate scans on long archived templates.
    common = next((i for i, (x, y) in enumerate(zip(start, finish))
                   if x != y), len(start))
    suffix = next((i for i, (x, y) in enumerate(zip(reversed(start), reversed(finish)))
                   if x != y), len(start))
    for a in range(max(p, len(start)-suffix), common+1):
        if start[a-p:a] != finish[a:a+p]:
            continue
        cuts = [a+d for d in acc]
        if all(band(s, p, j-1, j+14) for s, j in zip(frames[:-1],cuts)):
            if band(frames[-1],p,min(cuts[-1],a),max(cuts[-1],a)):
                return cuts
    return None


def choose(machine, entry, period, template, max_extra, early=False):
    l, u, v, w, r = template
    p = len(v)
    if not p or period < 1:
        raise ValueError("empty repeat or nonpositive time period")
    pre, pre_delta = trace(machine, entry)
    if pre[-1] != (l, u+w, r):
        raise ValueError(f"{machine}: normalized archive entry mismatch")
    if early:
        for t in range(entry-period+1):
            if len(pre[t+period][1]) != len(pre[t][1])+p:
                continue
            frames, delta = pre[t:t+period+1], pre_delta[t:t+period]
            cuts = find_cut(frames, delta, p)
            if cuts is not None:
                return pre[:t+1], pre_delta[:t], frames, delta, cuts, p, 0
    for copies in range(max_extra+1):
        start = (l, u+v*copies+w, r)
        if pre[-1] != start:
            raise ValueError(f"{machine}: repetition recurrence mismatch at {copies}")
        frames, deltas = trace(start, period)
        cuts = find_cut(frames, deltas, p)
        if cuts is not None:
            return pre, pre_delta, frames, deltas, cuts, p, copies
        pre.extend(frames[1:])
        pre_delta.extend(deltas)
    raise ValueError(f"{machine}: no compatible splice cut with {max_extra} extra copies")


def render(data, name, chunk, cone_prefix=False):
    pre, pre_delta, frames, delta, cuts, p, extra = data
    imports = "Rule110.ConePrefix" if cone_prefix else "Rule110.GrowingWord"
    L = [f"import {imports}", "", "namespace Rule110.GeneratedGrowing." + name,
         "open Rule110.GrowingWord Rule110.WindowCertificate",
         "set_option maxHeartbeats 0", "set_option maxRecDepth 1000000", ""]
    add = L.append
    add(f"-- {len(pre)-1} steps to the concretely checked pumping base, with {extra} extra copies.")
    add(f"def program : Configuration := {lit(pre[0])}")
    for i, (s, a) in enumerate(zip(frames,cuts)):
        add(f"def f{i} : Frame := ⟨{lit(s)}, ({a} : Int)⟩")
    n = len(delta)
    add(f"theorem edge{n} : Trail {p} f{n} f{n} 0 := Trail.nil _")
    for i in reversed(range(n)):
        add(f"theorem edge{i} : Trail {p} f{i} f{n} {n-i} := "
            f"Trail.cons ({delta[i]} : Int) (by decide +kernel) (by decide +kernel)"
            f" (by decide +kernel) (by decide +kernel) edge{i+1}")
    add("theorem pump : Nonhalting f0.state.tape :=")
    add("  growing_nonhalting (by decide +kernel) (by decide +kernel) edge0"
        " (by decide +kernel) (by decide +kernel)")
    starts = list(range(0,len(pre_delta),chunk))
    for j in reversed(starts):
        end = min(j+chunk,len(pre_delta))
        a = "program" if j == 0 else f"s{j}"
        if j: add(f"def {a} : Configuration := {lit(pre[j])}")
        next_proof = "pump" if end == len(pre_delta) else f"nonhalt{end}"
        target = "f0.state" if end == len(pre_delta) else f"s{end}"
        if cone_prefix:
            add(f"theorem nonhalt{j} : Nonhalting {a}.tape :=")
            d = sum(pre_delta[j:end])
            add(f"  Rule110.ConePrefix.from_later {a} {target} {end-j} ({d} : Int) (by decide +kernel) {next_proof}")
        else:
            items = [f"⟨{lit(pre[i+1])}, ({pre_delta[i]} : Int)⟩"
                     if i+1 < end else f"⟨{target}, ({pre_delta[i]} : Int)⟩"
                     for i in range(j,end)]
            add(f"def prefix{j} : List Edge := ["+",\n".join(items)+"]")
            add(f"theorem nonhalt{j} : Nonhalting {a}.tape := by")
            add(f"  exact extend_nonhalting (fastPrefix_sound {a} prefix{j} (by decide +kernel)) {next_proof}")
    if starts:
        add("theorem nonhalting : Nonhalting program.tape := nonhalt0")
    else:
        add("theorem nonhalting : Nonhalting program.tape := pump")
    add("#print axioms nonhalting")
    add("end Rule110.GeneratedGrowing." + name)
    return "\n".join(L)+"\n"


def merger_plan(records, depth):
    """Untrusted discovery; the emitted ConePrefix checks verify each link."""
    if depth<1:
        raise ValueError("merge depth must be positive")
    seen, plan = {}, []
    for i, record in enumerate(records):
        s = tuple(record[0])
        delta = 0
        pred = None
        for t in range(depth+1):
            other = seen.get(s)
            if other is not None and other[0]!=i:
                pred = (*other, t, delta, s)
                break
            seen[s] = i,t,delta
            s,d = advance(s)
            delta += d
        plan.append(pred)
    return plan


def render_alias(machine, name, target, link):
    _, u, du, t, dt, shared = link
    mod = "Rule110.GeneratedGrowing."
    return "\n".join([
        "import Rule110.ConePrefix", "import Rule110.WindowLinks", f"import {mod}{target}",
        f"namespace {mod}{name}",
        "open Rule110 Rule110.WindowCertificate",
        "set_option maxHeartbeats 0", "set_option maxRecDepth 1000000",
        f"def program : Configuration := {lit(machine)}",
        f"def meeting : Configuration := {lit(shared)}",
        f"theorem nonhalting : Nonhalting program.tape := by",
        f"  exact aligned_nonhalting (Rule110.ConePrefix.sound program meeting {t} ({dt} : Int) (by decide +kernel))",
        f"    (Rule110.ConePrefix.sound {mod}{target}.program meeting {u} ({du} : Int) (by decide +kernel)).2",
        f"    (ShiftEq.refl _) {mod}{target}.nonhalting",
        "#print axioms nonhalting", f"end {mod}{name}", "",
    ])


def load_records(size, source):
    if size in (8,9,10):
        archive = source or ROOT / "data" / f"ca_growth_{size}.json"
        rows = json.loads(archive.read_text())["rows"]
        return [(x["machine"], x["entry"], x["proof"]["period"], x["proof"]["template"])
                for x in rows if (x["proof"] or {}).get("kind") == "growing_word"]
    if size==11:
        rows=json.loads((source or ROOT/"data"/"ca_growing_11.json").read_text())
        return [(x["machine"], x["hit"][0], x["hit"][1],x["hit"][2:]) for x in rows]
    raise ValueError("no growing-word archive in this format for the requested size")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--size",type=int,required=True,choices=(8,9,10,11))
    mode=parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--index",type=int)
    mode.add_argument("--all",action="store_true")
    parser.add_argument("--source",type=Path)
    parser.add_argument("--out",type=Path,default=ROOT/"lean"/"Rule110"/"GeneratedGrowing")
    parser.add_argument("--max-extra",type=int,default=15)
    parser.add_argument("--early",action="store_true",help="look for a shorter earlier checked entry")
    parser.add_argument("--merge-pack",action="store_true",help="emit linked theorems together in one SizeNLinks module")
    parser.add_argument("--merge-depth",type=int,help="seek and formally check earlier exact trajectory merges (requires --all)")
    parser.add_argument("--cone-prefix",action="store_true",help="verify the finite prefix in packed causal blocks")
    parser.add_argument("--chunk",type=int,help="prefix chunk size (12 stepwise or 56 for cone mode by default)")
    args=parser.parse_args()
    chunk = args.chunk if args.chunk is not None else (56 if args.cone_prefix else 12)
    if chunk<1:parser.error("--chunk must be positive")
    args.out.mkdir(parents=True,exist_ok=True)
    records=load_records(args.size,args.source)
    indices=range(len(records)) if args.all else (args.index,)
    if args.merge_pack and args.merge_depth is None:
        parser.error("--merge-pack requires --merge-depth")
    linked_sources = []
    if args.merge_depth is not None and not args.all:
        parser.error("--merge-depth requires --all")
    plan = merger_plan(records,args.merge_depth) if args.merge_depth is not None else None
    if plan is not None:
        deps=[None if link is None else link[0] for link in plan]
        (args.out/"build-plan.json").write_text(json.dumps({"size":args.size,"dependsOn":deps},indent=2)+"\n")
    if hasattr(sys, "set_int_max_str_digits"):
        sys.set_int_max_str_digits(0)
    for i in indices:
        if not 0<=i<len(records):
            parser.error(f"index must be between 0 and {len(records)-1}")
        name=f"Size{args.size}Case{i:04d}"
        if plan is not None and plan[i] is not None:
            link=plan[i]
            target=f"Size{args.size}Case{link[0]:04d}"
            alias = render_alias(records[i][0],name,target,link)
            if args.merge_pack:
                lines = [line for line in alias.splitlines()
                         if not line.startswith(("import ","#print axioms"))]
                linked_sources.append("\n".join(lines))
            else:
                (args.out/(name+".lean")).write_text(alias)
            print(f"Rule110.GeneratedGrowing.{name}: {records[i][0]}, linked to {target}",flush=True)
            continue
        data=choose(*records[i],args.max_extra,args.early)
        (args.out/(name+".lean")).write_text(render(data,name,chunk,args.cone_prefix))
        print(f"Rule110.GeneratedGrowing.{name}: {records[i][0]}, entry {len(data[0])-1}, "
              f"period {len(data[3])}, copies added to archive entry {data[-1]}", flush=True)

    if args.merge_pack:
        root_modules = [
            f"import Rule110.GeneratedGrowing.Size{args.size}Case{i:04d}"
            for i, link in enumerate(plan) if link is None
        ]
        header = ["import Rule110.ConePrefix", "import Rule110.WindowLinks", *root_modules]
        path = args.out/f"Size{args.size}Links.lean"
        path.write_text("\n".join(header)+"\n\n"+"\n\n".join(linked_sources)+"\n")
        print(f"Rule110.GeneratedGrowing.Size{args.size}Links: {len(linked_sources)} checked alias obligations")

if __name__=="__main__":
    main()
