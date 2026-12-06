#!/usr/bin/env python3
"""Build a generated archive plan with bounded concurrency."""
import argparse
from concurrent.futures import FIRST_COMPLETED, ThreadPoolExecutor, wait
import json
import os
from pathlib import Path
import subprocess
import time
import re
import signal
import tempfile


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--root", type=Path, required=True, help="Lean source root directory")
    ap.add_argument("--size", type=int, required=True)
    ap.add_argument("--lean", default="lean", help="pinned Lean executable")
    ap.add_argument("--output", type=Path, required=True, help="root of generated .olean files")
    ap.add_argument("--jobs", type=int, default=2)
    ap.add_argument("--redo", action="store_true", help="recheck all modules even if already built")
    selection = ap.add_mutually_exclusive_group()
    selection.add_argument("--target", action="append", metavar="MODULE",
                           help="build a named module and its dependencies; repeatable")
    selection.add_argument("--shard", metavar="I/N",
                           help="build one 1-based check shard; selects Check and Split modules")
    ap.add_argument("--receipt", type=Path, help="write a JSON checkpoint for this selection")
    ap.add_argument("--plan-only", action="store_true", help="show selected modules without invoking Lean")
    args = ap.parse_args()
    if args.jobs < 1:
        ap.error("jobs must be positive")
    root, dest = args.root.resolve(), args.output.resolve()
    module = Path("Rule110", "GeneratedArchive", f"Size{args.size}")
    plan = json.loads((root / module / "BuildPlan.json").read_text())
    if not isinstance(plan, dict) or not all(
        re.fullmatch(r"[A-Za-z][A-Za-z0-9_]*", name) and isinstance(deps, list)
        and all(isinstance(dep, str) and dep in plan for dep in deps)
        for name, deps in plan.items()
    ):
        ap.error("invalid module names or dependency references in BuildPlan.json")

    target = "Exact" if "Exact" in plan else "Conditional"
    if args.target:
        targets = sorted(set(args.target))
        unknown = set(targets)-plan.keys()
        if unknown:
            ap.error("unknown archive target(s): "+", ".join(sorted(unknown)))
    elif args.shard:
        index = re.fullmatch(r"([1-9][0-9]*)/([1-9][0-9]*)", args.shard)
        if not index:
            ap.error("shard must be I/N with 1 <= I <= N")
        i,n = map(int,index.groups())
        checks = sorted(name for name in plan if re.fullmatch(r"(?:Check|Split)[0-9_]+",name))
        if not 1 <= i <= n <= len(checks):
            ap.error("shard must be nonempty and satisfy 1 <= I <= N <= number of checks")
        targets = checks[i-1::n]
    else:
        targets = [target]
        if target not in plan:
            ap.error("build plan contains neither Exact nor Conditional")
    wanted = set()
    visiting = set()

    def include(name):
        if name in visiting:
            ap.error("dependency cycle involving "+name)
        if name not in wanted:
            visiting.add(name)
            for d in plan[name]:
                include(d)
            visiting.remove(name)
            wanted.add(name)
    for name in targets:
        include(name)

    status = {"size": args.size, "targets":targets, "module_count":len(wanted),
              "checked":[], "reused":[], "failed":{}, "status":"started",
              "full_exact":False}

    def checkpoint():
        if args.receipt is None:
            return
        path=args.receipt.resolve()
        path.parent.mkdir(parents=True,exist_ok=True)
        with tempfile.NamedTemporaryFile(mode="w",dir=path.parent,delete=False) as f:
            json.dump(status,f,indent=2,sort_keys=True)
            f.write("\n")
        os.replace(f.name,path)

    if args.plan_only:
        status["status"]="planned"
        checkpoint()
        print(json.dumps({**status,"planned":sorted(wanted)},indent=2))
        return
    checkpoint()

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
            return name, 0, 0.0, True
        start = time.monotonic()
        # Lean writes into a private destination so another interrupted build
        # can never leave a partial .olean behind under the cache name.
        with tempfile.TemporaryDirectory(prefix=f".{name}-",dir=obj.parent) as tmp:
            candidate=Path(tmp)/obj.name
            log = logs/(name+".log")
            with tempfile.NamedTemporaryFile(mode="w",dir=logs,delete=False) as f:
                diagnostic=Path(f.name)
                try:
                    op = subprocess.run([args.lean,"--root="+str(root),"-j1","-o",str(candidate),str(src)],
                                        cwd=root,env=env,stdout=f,stderr=subprocess.STDOUT,text=True)
                    rc=op.returncode
                except OSError as exc:
                    f.write(str(exc)+"\n")
                    rc=127
                if rc<0:
                    f.write(f"Lean interrupted by signal {-rc} ({signal.strsignal(-rc)}).\n")
                elif rc:
                    f.write(f"Lean exited with status {rc}.\n")
                elif not candidate.is_file():
                    f.write("Lean exited successfully but did not produce an .olean.\n")
                    rc=1
            os.replace(diagnostic,log)
            if rc==0:
                os.replace(candidate,obj)
        return name, rc, time.monotonic()-start, False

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
            for future in sorted(complete,key=jobs.get):
                jobs.pop(future)
                name, rc, elapsed, reused = future.result()
                label = "FAIL" if rc else "REUSE" if reused else "PASS"
                print(f"{name}: {label} {elapsed:.2f}s",flush=True)
                if rc:
                    print((logs/(name+".log")).read_text(),flush=True)
                    status["failed"][name]=rc
                else:
                    status["reused" if reused else "checked"].append(name)
                    done.add(name)
                checkpoint()
            if status["failed"]:
                # Do not begin more work. Let siblings finish and preserve
                # their valid .oleans and diagnostics for the next run.
                waitlist.clear()
    if status["failed"]:
        status["status"]="failed"
        checkpoint()
        raise SystemExit(1)
    status["status"]="passed"
    status["full_exact"]="Exact" in targets
    checkpoint()
    if len(targets)==1:
        print(f"{targets[0]} kernel build passed ({len(done)} modules).",flush=True)
        target_log = logs/(targets[0]+".log")
        if target_log.exists():
            print(target_log.read_text(),end="",flush=True)
    else:
        print(f"{len(targets)} selected archive targets passed ({len(done)} modules).",flush=True)


if __name__ == "__main__":
    main()

