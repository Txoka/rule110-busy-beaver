#!/usr/bin/env python3
"""Generate kernel proof obligations from a four-piece Rule 110 entry plan.

The JSON plan format is the size-11 travelingPieces object (or size-12 pieces
array). Python is an untrusted proposer: Lean independently checks transition,
phase safety, halo, drift, and entry equality.
"""
import argparse
import json
from math import lcm
from pathlib import Path
import re

TRUTH = "01110110"
HALT = "01101001101000"


def step(a, b, c):
    return TRUTH[4 * int(a) + 2 * int(b) + int(c)]


def advance(row):
    return "".join(step(*row[i:i+3]) for i in range(len(row)-2))


def cyclic(row):
    return advance(row[-1] + row + row[0])


def rotate(w, n):
    i = n % len(w)
    return w[i:]+w[:i]


def phases(info):
    l, mid, r = info["m"]
    b = info["lo"]
    if info["cut"] != b+len(mid) or not l or not r:
        raise ValueError(f"Bad piece extent: {info}")
    t = info["t"]
    pad = 2*t+max(len(l),len(r))+48
    lo = b-pad

    def cell(x):
        j = x-b
        return l[j % len(l)] if j < 0 else mid[j] if j < len(mid) else r[(j-len(mid)) % len(r)]

    row = "".join(cell(x) for x in range(lo, b+len(mid)+pad))
    for k in range(t):
        if HALT in row:
            raise ValueError("Unsafe computational piece phase")
        first = next((lo+i for i,v in enumerate(row) if v != l[(lo+i-b)%len(l)]), None)
        last = next((lo+i+1 for i in reversed(range(len(row))) if row[i] != r[(lo+i-b-len(mid))%len(r)]), None)
        if first is None or last is None:
            raise ValueError(f"Unrepresented degenerate phase lo={b}, t={k}: {first}, {last}")
        last = max(first,last)
        yield (first, rotate(l,first-b), row[first-lo:last-lo], rotate(r,last-b-len(mid)))
        row = advance(row)
        lo += 1
        l,r = cyclic(l),cyclic(r)


def arr(bits):
    return "#["+",".join("true" if b=="1" else "false" for b in bits)+"]"


def cfg(l, c, r):
    packed = int(c[::-1], 2) if c else 0
    return f"⟨{arr(l)},⟨{len(c)},{packed}⟩,{arr(r)}⟩"


def sint(n):
    return f"({n})" if n<0 else str(n)


def phase_cases(n, two=False):
    upto = n-1 if two else n
    if upto <= 0:
        return ["  omega"]
    return ["  have cases : "+" ∨ ".join(f"r = {i}" for i in range(upto))+" := by omega",
            "  rcases cases with "+" | ".join("rfl" for _ in range(upto))]


def write(root, module, imports, lines):
    path = root.joinpath(*module.split(".")).with_suffix(".lean")
    path.parent.mkdir(parents=True,exist_ok=True)
    opts = ["set_option maxHeartbeats 0","set_option maxRecDepth 1000000"]
    path.write_text("\n".join(["import "+x for x in imports]
                  + ["open Rule110 Rule110.SeparatedPieces"] + opts
                  + ["namespace "+module] + lines + ["end "+module])+"\n")


def emit_piece(root, module, info):
    ps = list(phases(info))
    origins = "#["+",".join(sint(a[0]) for a in ps)+"]"
    configs = "#["+",".join(cfg(*a[1:]) for a in ps)+"]"
    t, d = info["t"], info["d"]
    l, _, r = info["m"]
    lines = [
        f"def piece : Piece := ⟨{t},{sint(d)},(fun i => ({configs} : Array Configuration).getD i default),(fun i => ({origins} : Array Int).getD i 0)⟩",
        f"theorem widths (r : Nat) (hr : r < {t}) :",
        f"    (piece.config r).left.size = {len(l)} ∧ (piece.config r).right.size = {len(r)} := by",
    ]+phase_cases(t)+["  all_goals decide +kernel",
        f"theorem phaseSafe (r : Nat) (hr : r < piece.period) : Safe (piece.phaseTape r) := by",
        f"  change r < {t} at hr",
    ]+phase_cases(t)+["  all_goals exact safe_phase_of_check piece _ (by decide +kernel)",
        "theorem beforeWrap (r : Nat) (hr : r+1<piece.period) :",
        "    step (piece.phaseTape r) = piece.phaseTape (r+1) := by",
        f"  change r+1 < {t} at hr",
    ]+phase_cases(t,True)+(["  all_goals exact phase_edge_zero piece _ _ (by decide +kernel)"] if t>1 else [])+[
        "theorem checked : piece.PhasesChecked :=",
        "  ⟨by decide, phaseSafe, beforeWrap, phase_edge_sound piece _ _ _ (by decide +kernel)⟩",
        "theorem good : SafeEvolution piece.stream := piece.checked_stream checked",
    ]
    write(root,module,["Rule110.SeparatedPieces"],lines)
    return ps


def emit_pair(root, module, a, b, ma, mb, cut, radius, pa_data, pb_data):
    p = a["m"][2]
    if p != b["m"][0]:
        raise ValueError("Interfaces need a common periodic word")
    ca = lcm(a["t"], b["t"])
    ka, kb = ca//a["t"], ca//b["t"]
    for i in range(ca):
        x, _, c, _ = pa_data[i%a["t"]]
        right = x+len(c)+(i//a["t"])*a["d"]
        y = pb_data[i%b["t"]][0]+(i//b["t"])*b["d"]
        seam = cut+(i//a["t"])*a["d"]
        if not (right <= seam-radius and seam+radius<y):
            raise ValueError(f"Insufficient halo at phase {i}: right {right}, cut {seam}, left {y}")
    lines = [
        f"abbrev a : Piece := {ma}.piece", f"abbrev b : Piece := {mb}.piece",
        f"def cut (n : Nat) : Int := {cut} + a.cutShift n",
        f"def periodWord : Array Bool := {arr(p)}",
        f"theorem divA (n : Nat) : (a.config (n%a.period)).right.size∣periodWord.size := by",
        f"  change ({ma}.piece.config (n%{a['t']})).right.size∣periodWord.size",
        f"  rw [({ma}.widths _ (Nat.mod_lt n (by decide))).2]",
        "  decide",
        "theorem divB (n : Nat) : (b.config (n%b.period)).left.size∣periodWord.size := by",
        f"  change ({mb}.piece.config (n%{b['t']})).left.size∣periodWord.size",
        f"  rw [({mb}.widths _ (Nat.mod_lt n (by decide))).1]",
        "  decide",
    ]
    # Each finite geometry shard checks actual stored phase extents.
    chunk = 30
    for start in range(0,ca,chunk):
        lines.append(f"private theorem check{start} : geometryCheck a b {cut} {radius} {start} {min(chunk,ca-start)} = true := by decide +kernel")
    lines += [
        f"private theorem cycleGeometry (i : Nat) (hi : i<{ca}) :",
        f"    a.rightBound i ≤ {cut}+a.cutShift i-{radius} ∧ {cut}+a.cutShift i+{radius}<b.leftBound i := by",
    ]
    for start in range(0,ca,chunk):
        n = min(chunk,ca-start)
        if start+n < ca:
            lines += [f"  by_cases h{start} : i<{start+n}",
                      f"  · exact geometryCheck_sound a b _ _ _ _ check{start} i (by omega) h{start}"]
        else:
            lines += [f"  exact geometryCheck_sound a b _ _ _ _ check{start} i (by omega) hi"]
    lines += [
        f"theorem geometry (n : Nat) : a.rightBound n ≤ cut n-{radius} ∧ cut n+{radius}<b.leftBound n :=",
        f"  geometry_from_one_cycle a b {ka} {kb} {ca} {cut} {radius} (by decide) (by decide)",
        "    (by decide) (by decide) (by decide) (by decide) cycleGeometry n",
        f"theorem movement (n : Nat) : cut n-{radius}+1 ≤ cut (n+1) ∧ cut (n+1) ≤ cut n+{radius}-1 :=",
        f"  a.cut_move (by decide) {cut} {radius} (by decide) (by decide) (by decide) n",
        f"theorem halo (n : Nat) : Halo (a.stream n) (b.stream n) (cut n) {radius} := by",
        f"  exact halo_of_background a b {ma}.good {mb}.good",
        f"    (fun i => periodicWord periodWord (i-{cut})) periodWord.size (by decide)",
        f"    (periodic_background periodWord {cut}) (a.rightBound 0) (b.leftBound 0)",
        f"    (background_right a periodWord {cut} (by decide) (divA 0) (by decide +kernel))",
        f"    (background_left b periodWord {cut} (by decide) (divB 0) (by decide +kernel))",
        "    divA divB n (cut n) _ (geometry n).1 (geometry n).2",
    ]
    write(root,module,[ma,mb],lines)


def emit_main(root, module, data, modules, pairs, radius, ps):
    c1,c2,c3 = data["cuts"]
    p = lcm(len(data["l"]),len(data["r"]),len(data["matches"][0]["m"][0]),
            len(data["matches"][3]["m"][2]))
    begin = min(0, ps[0][0][0], *data["cuts"])
    end = max(len(data["w"]), ps[-1][0][0]+len(ps[-1][0][2]), *data["cuts"])
    a,b,c,d=modules
    ab,bc,cd=pairs
    lines = [
        f"def entry : Configuration := {cfg(data['l'],data['w'],data['r'])}",
        f"abbrev a := {a}.piece",
        f"abbrev b := {b}.piece",
        f"abbrev c := {c}.piece",
        f"abbrev d := {d}.piece",
        f"def u (n : Nat) : Tape := splice (a.stream n) (b.stream n) ({ab}.cut n)",
        f"def v (n : Nat) : Tape := splice (u n) (c.stream n) ({bc}.cut n)",
        f"def glued (n : Nat) : Tape := splice (v n) (d.stream n) ({cd}.cut n)",
        "theorem glued_checked : SafeEvolution glued := by",
        f"  have hu : SafeEvolution u := SafeEvolution.splice {a}.good {b}.good (by decide : (14:Int)≤{radius}) {ab}.movement {ab}.halo",
        "  have hv : SafeEvolution v := by",
        f"    apply SafeEvolution.splice hu {c}.good (by decide : (14:Int)≤{radius}) {bc}.movement",
        "    intro n",
        f"    exact splice_halo_next _ _ _ _ _ _ (cuts_ordered b _ _ _ n (by decide : (0:Int)≤{radius}) ({ab}.geometry n).2 ({bc}.geometry n).1) ({bc}.halo n)",
        f"  apply SafeEvolution.splice hv {d}.good (by decide : (14:Int)≤{radius}) {cd}.movement",
        "  intro n",
        f"  exact splice_halo_next _ _ _ _ _ _ (cuts_ordered c _ _ _ n (by decide : (0:Int)≤{radius}) ({bc}.geometry n).2 ({cd}.geometry n).1) ({cd}.halo n)",
        "theorem entry_eq : glued 0 = entry.tape := by",
        f"  apply finiteExtPacked (glued 0) entry.tape {p} {sint(begin)} {end} (by decide) (by decide)",
        "  · unfold glued v u",
        "    apply splice_left_periodic _ _ _ _ _ (by decide) (by decide)",
        "    apply splice_left_periodic _ _ _ _ _ (by decide) (by decide)",
        "    apply splice_left_periodic _ _ _ _ _ (by decide) (by decide)",
        "    exact left_shrink _ _ _ _ (by decide) (a.left_periodic _ _ (by decide))",
        "  · exact left_shrink _ _ _ _ (by decide) (tape_left entry _ (by decide))",
        "  · unfold glued",
        "    apply splice_right_periodic _ _ _ _ _ (by decide) (by decide)",
        "    exact right_shrink _ _ _ _ (by decide) (d.right_periodic _ _ (by decide))",
        "  · exact right_shrink _ _ _ _ (by decide) (tape_right entry _ (by decide))",
        "  · decide +kernel",
        "theorem entry_nonhalting : Nonhalting entry.tape := entry_eq ▸ glued_checked.nonhalting",
        "#print axioms entry_nonhalting",
    ]
    write(root,module,pairs,lines)


def build(root, module, data):
    if len(data["matches"])!=4 or len(data["cuts"])!=3:
        raise ValueError("This emitter expects four components; the core splice theorem is general")
    ms=[module+f".Piece{i}" for i in range(4)]
    raw=data["matches"]
    radius=max(14,1+max(abs(x["d"]) for x in raw[:-1]))
    ps=[emit_piece(root, name, info) for name, info in zip(ms,raw)]
    pair=[module+f".Seam{i}" for i in range(3)]
    for i,name in enumerate(pair):
        emit_pair(root,name,raw[i],raw[i+1],ms[i],ms[i+1],data["cuts"][i],radius,ps[i],ps[i+1])
    emit_main(root,module,data,ms,pair,radius,ps)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("plan", type=Path)
    parser.add_argument("--root", type=Path, default=Path("lean"))
    parser.add_argument("--module", default="Rule110.GeneratedSeparated.Size11")
    parser.add_argument("--index", type=int, default=0)
    args = parser.parse_args()
    raw=args.plan.read_text()
    if args.plan.suffix==".mjs":
        raw=re.search(r"const travelingPieces = (\{.*?\n\});",raw,re.S)[1]
    d=json.loads(raw)
    if isinstance(d,list):
        d=d[args.index]
    build(args.root,args.module,d)


if __name__=="__main__":
    main()
