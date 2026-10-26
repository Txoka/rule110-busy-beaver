#!/usr/bin/env python3
"""Build the large certificate checks with bounded concurrent Lean processes."""
import argparse,concurrent.futures,gzip,json,shutil,subprocess,threading,time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
def main():
    ap=argparse.ArgumentParser();ap.add_argument('--jobs',type=int,default=2);ap.add_argument('--lake',default=shutil.which('lake'));args=ap.parse_args()
    if not args.lake:ap.error('lake not found; install the pinned Lean toolchain or pass --lake')
    if args.jobs<1:ap.error('--jobs must be positive')
    lake=str(Path(args.lake).resolve());folder=ROOT/'runs/build';folder.mkdir(parents=True,exist_ok=True)
    meta=json.loads(gzip.decompress((ROOT/'data/formal_graph.json.gz').read_bytes()));stop=threading.Event();lock=threading.Lock()
    log=(ROOT/'REPOSITORY_BUILD_LOG.txt').open('w');log.write('Lean 4.35.0, bounded proof build\n');log.flush()
    def build(target):
        if stop.is_set():return False
        started=time.monotonic();p=subprocess.run([lake,'-d',str(ROOT/'lean'),'build',target],stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
        (folder/(target.replace('.','_')+'.log')).write_text(p.stdout)
        line=f'{target}: {"PASS" if p.returncode==0 else "FAIL"} {time.monotonic()-started:.2f}s\n'
        with lock:
            log.write(line)
            if target.endswith('.Audit'):log.write(p.stdout)
            log.flush();print(line,end='',flush=True)
            if p.returncode:log.write(p.stdout);log.flush();print(p.stdout,flush=True);stop.set()
        return p.returncode==0
    if not build('Rule110.Generated.Data'):raise SystemExit(1)
    with concurrent.futures.ThreadPoolExecutor(max_workers=args.jobs) as pool:
        results=list(pool.map(build,[f'Rule110.Generated.Check{j:03d}' for j in range(meta['pages'])]))
    if not all(results):raise SystemExit(1)
    for target in ['Rule110','Rule110.Audit']:
        if not build(target):raise SystemExit(1)
    log.write('ALL TARGETS PASS\n');log.close();print('ALL TARGETS PASS',flush=True)
if __name__=='__main__':main()
