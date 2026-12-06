#!/usr/bin/env python3
"""Compare the C runner to an independent scalar light-cone oracle."""
import argparse
from itertools import product
import json
from pathlib import Path
import random
import shlex
import os
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]
H = "01101001101000"
TRUTH = "01110110"


def scalar(l, c, r, horizon):
    # Start with a deliberately larger fixed cone and shrink it. The C
    # runner instead grows its retained row using evolved periodic ghost cells.
    pl, pr = len(l) + len(H) - 1, len(r) + len(H) - 1
    origin = -pl - 2 * horizon
    end = len(c) + pr + 2 * horizon
    q = [int(l[i % len(l)] if i < 0 else c[i] if i < len(c)
             else r[(i - len(c)) % len(r)]) for i in range(origin, end)]
    target = bytes(map(int, H))
    for t in range(horizon + 1):
        lo, hi = -t - pl, len(c) + t + pr
        starts = bytes(q[lo - origin : hi - origin]).find(target)
        if starts >= 0:
            return ("halt", t, lo + starts)
        if t < horizon:
            q = [int(TRUTH[4*a+2*b+d]) for a,b,d in zip(q, q[1:], q[2:])]
            origin += 1
    return ("cutoff", horizon, None)


def summarize(row):
    return row["status"], row["steps"], row["position"]


def verify(run):
    rng = random.Random(110)
    trials = [
        ("0", "", "1", 0), ("01", "", "01", 100), (H, "", "0", 0),
        ("0", "", H, 31), ("0", ("0"*49)+H+("0"*4), "0", 0),
        ("0"*63+"1", H[:7], H[7:]+"1"*60, 16),
    ]
    for _ in range(90):
        l = "".join(rng.choices("01", k=rng.randrange(1,76)))
        c = "".join(rng.choices("01", k=rng.choice([0,1,13,31,34,60,61,63,64,65,123])))
        r = "".join(rng.choices("01", k=rng.randrange(1,76)))
        trials.append((l,c,r,rng.choice([0,1,8,31,63,64,65,99])))
    for l,c,r,t in trials:
        output = json.loads(run("run",l,c,r,t).stdout)
        assert output["machine"] == [l,c,r]
        assert summarize(output) == scalar(l,c,r,t), (output, scalar(l,c,r,t))

    for n in range(7):
        t = 25
        output = run("census",n,t,"--rows").stdout
        live = {}
        for line in output.splitlines():
            row = json.loads(line)
            m = tuple(row["machine"])
            assert m not in live
            live[m] = summarize(row)
        exact = {}
        for bits in product("01", repeat=n):
            w = "".join(bits)
            for a in range(1,n):
                for b in range(a,n):
                    m = w[:a],w[a:b],w[b:]
                    exact[m] = scalar(*m,t)
        assert live == exact, n

    # Compare every archived size-8 result at the proven maximum. The
    # simulator itself calls every other description a cutoff, not a proof.
    archived = json.loads((ROOT/"data"/"size_8.json").read_text())["rows"]
    archive = {tuple(r["machine"]):r["t"] if r["kind"]=="halt" else None for r in archived}
    rows = [json.loads(x) for x in run("census",8,737,"--rows").stdout.splitlines()]
    result = {tuple(r["machine"]):r["steps"] if r["status"]=="halt" else None for r in rows}
    assert len(rows) == len(result) == len(archive) == 7168
    assert result == archive

    for m,t,pos in [
        (("01","","00000101"),1099,-121),
        (("01","0","00001010"),1099,-121),
        (("01100101010","","1"),1694,-222),
    ]:
        assert summarize(json.loads(run("run",*m,t-1).stdout)) == ("cutoff",t-1,None)
        assert summarize(json.loads(run("run",*m,t).stdout)) == ("halt",t,pos)
    for args in [("run","","","1",2),("run","0","2","1",3),("run","0","","1",-1),
                 ("census",21,8),("census",4,9,"--typo")]:
        assert run(*args,check=False).returncode == 2, args
    print("C runner: scalar cases, small enumerations, all 7,168 size-8 rows, and witnesses passed.")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--runner", type=Path, help="use a prebuilt executable instead of compiling")
    args = parser.parse_args()
    with tempfile.TemporaryDirectory() as tmp:
        exe = args.runner.resolve() if args.runner else Path(tmp)/"rule110"
        if args.runner is None:
            subprocess.run([*shlex.split(os.environ.get("CC","cc")), "-std=c17", "-O3",
                            "-Wall", "-Wextra", "-Wpedantic",
                            str(ROOT/"search"/"rule110.c"), "-o", str(exe)],check=True)
        def run(*a,check=True):
            return subprocess.run([str(exe),*map(str,a)],check=check,
                                  capture_output=True,text=True)
        verify(run)


if __name__ == "__main__":
    main()
