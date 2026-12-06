#!/usr/bin/env python3
"""Build a generated archive plan with bounded concurrency."""
import argparse
from concurrent.futures import FIRST_COMPLETED, ThreadPoolExecutor, wait
import json
import os
from pathlib import Path
import subprocess
import time


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--root", type=Path, required=True, help="Lean source root directory")
    ap.add_argument("--size", type=int, required=True)
    ap.add_argument("--lean", default="lean", help="pinned Lean executable")
    ap.add_argument("--output", type=Path, required=True, help="root of generated .olean files")
    ap.add_argument("--jobs", type=int, default=2)
    ap.add_argument("--redo", action="store_true", help="recheck all modules even if already built")
    args = ap.parse_args()
    if args.jobs < 1:
        ap.error("jobs must be positive")
    root, dest = args.root.resolve(), args.output.resolve()
    module = Path("Rule110", "GeneratedArchive", f"Size{args.size}")
    plan = json.loads((root / module / "BuildPlan.json").read_text())
    target = "Exact" if "Exact" in plan else "Conditional"
    wanted = set()

    def include(name):
        if name not in wanted:
            wanted.add(name)
            for d in plan[name]:
                include(d)
    include(target)

    logs = dest / "archive-logs" / f"Size{args.size}"
    logs.mkdir(parents=True, exist_ok=True)
    (dest / module).mkdir(parents=True, exist_ok=True)
    env = dict(os.environ)
    env["LEAN_PATH"] = os.pathsep.join(x for x in (str(dest),env.get("LEAN_PATH","")) if x)

    def outfile(name):
        return dest / module / (name+".olean")

    def build(name):
        src = root / module / (name+".lean")
        obj = outfile(name)
        deps = [outfile(d) for d in plan[name]]
        for line in src.read_text().splitlines():
            if not line.startswith("import "):
                break
            imported = Path(*line[len("import "):].split(".")).with_suffix(".olean")
            direct = next((Path(p)/imported for p in env["LEAN_PATH"].split(os.pathsep)
                           if (Path(p)/imported).exists()), None)
            if direct is not None:
                deps.append(direct)
            else:
                deps.append(dest/imported)
        if not args.redo and obj.exists() and all(
            x.exists() and obj.stat().st_mtime_ns >= x.stat().st_mtime_ns for x in (src,*deps)
        ):
            return name, True, 0.0
        start = time.monotonic()
        op = subprocess.run([args.lean,"--root="+str(root),"-j1","-o",str(obj),str(src)],
                            cwd=root,env=env,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
        (logs/(name+".log")).write_text(op.stdout)
        if op.returncode:
            obj.unlink(missing_ok=True)
        return name, not op.returncode, time.monotonic()-start

    waitlist = set(wanted)
    done = set()
    jobs = {}
    with ThreadPoolExecutor(max_workers=args.jobs) as pool:
        while waitlist or jobs:
            ready = [n for n in sorted(waitlist) if set(plan[n]) <= done]
            for n in ready[:args.jobs-len(jobs)]:
                waitlist.remove(n)
                jobs[pool.submit(build,n)] = n
            if not jobs:
                raise RuntimeError("no ready build module; check the DAG")
            complete, _ = wait(jobs,return_when=FIRST_COMPLETED)
            for future in complete:
                jobs.pop(future)
                name, ok, elapsed = future.result()
                print(f"{name}: {'PASS' if ok else 'FAIL'} {elapsed:.2f}s",flush=True)
                if not ok:
                    print((logs/(name+".log")).read_text(),flush=True)
                    raise SystemExit(1)
                done.add(name)
    print(f"{target} kernel build passed ({len(done)} modules).",flush=True)
    target_log = logs/(target+".log")
    if target_log.exists():
        print(target_log.read_text(),end="",flush=True)


if __name__ == "__main__":
    main()
