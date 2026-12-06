#!/usr/bin/env python3
"""Exercise full/short pages, already-checked OLEAN retention and invalid data."""
import argparse
import hashlib
import json
from pathlib import Path
import subprocess
import tempfile


def main():
    cli=argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--lean",required=True)
    cli.add_argument("--compiled-core",required=True,type=Path)
    cli.add_argument("--driver",required=True,type=Path)
    cli.add_argument("--asymmetric",action="store_true",help="also test already compiled AsymmetricArchive.olean")
    args=cli.parse_args()
    tool=Path(__file__).resolve().parents[1]/"tools"/"shard_archive_checks.py"
    rel=Path("Rule110/GeneratedArchive/Size2")
    ns="Rule110.GeneratedArchive.Size2"
    with tempfile.TemporaryDirectory(prefix="block-smoke-") as directory:
        w=Path(directory)
        for mode,tag in (("legacy","good"),("legacy","bad"),("asymmetric","good"),
                         ("asymmetric","bad"),("upgrade","good"),("upgrade","bad")):
            if mode!="legacy" and not args.asymmetric:
                continue
            stage=w/mode/tag/"src"; out=w/mode/tag/"compiled"
            source=stage/rel; source.mkdir(parents=True)
            (out/"Rule110").mkdir(parents=True)
            for x in args.compiled_core.joinpath("Rule110").glob("*.olean"):
                (out/"Rule110"/x.name).symlink_to(x.resolve())
            def put(name,imports,body):
                (source/(name+".lean")).write_text("".join(f"import {m}\n" for m in imports)+
                    f"set_option maxRecDepth 1000000\nset_option maxHeartbeats 0\nnamespace {ns}\n"+
                    "open Rule110 Rule110.Archive\n"+body+f"\nend {ns}\n")
            tail="if i = 136 then bogus else good" if tag=="bad" else "good"
            put("GraphData",["Rule110.Archive"],"""
def still : Machine := ⟨[false], [], [false]⟩
def good : Node := ⟨still.config,0,0,none,0⟩
def bogus : Node := ⟨still.config,0,0,some 0,0⟩
"""+f"noncomputable def nodeAt (i : Nat) : Node := {tail}\n"+
            "noncomputable def graph : Graph := ⟨nodeAt,137⟩")
            for p in (0,1):
                put(f"Check{p:04}",[f"{ns}.GraphData"],
                    f"theorem page{p}_ok : fastPageCheck graph {p} = true := by decide +kernel")
            put("Conditional",[f"{ns}.Check0000",f"{ns}.Check0001"],"""
theorem graphValidated : GraphOK graph := by
  apply fastPages_sound
  intro p h
  change p < 2 at h
  by_cases z : p = 0
  · subst p
    exact page0_ok
  · have one : p = 1 := by omega
    subst p
    exact page1_ok
#print axioms graphValidated
""")
            (source/"BuildPlan.json").write_text(json.dumps({"GraphData":[],"Check0000":["GraphData"],
              "Check0001":["GraphData"],"Conditional":["Check0000","Check0001"]}))
            def build(*more):
                return subprocess.run(["python3",str(args.driver),"--root",str(stage),
                    "--output",str(out),"--lean",args.lean,"--size","2","--jobs","1",*more],
                    capture_output=True,text=True)
            result=build("--target","Check0000")
            assert result.returncode==0,result.stdout+result.stderr
            source_hash=hashlib.sha256((source/"Check0000.lean").read_bytes()).digest()
            obj=out/rel/"Check0000.olean"; obj_hash=hashlib.sha256(obj.read_bytes()).digest()
            def shard(*extra):
                return json.loads(subprocess.check_output(["python3",str(tool),"--root",str(stage),
                    "--output",str(out),"--size","2","--chunk","8",*extra],text=True))
            info=shard("--checker", "asymmetric" if mode=="asymmetric" else "legacy")
            assert info["skipped"]=={"Check0000":"compiled"},info
            assert info["targets"]=={"Check0001":{"pages":[1],"blocks":2}},info
            assert (source/"PageBlock00001_008.lean").read_text().count("fastBlockCheck graph 1 8 1 = true")==1
            if mode=="upgrade":
                preserved="PageBlock00001_000"
                assert build("--target",preserved).returncode==0
                protected=source/(preserved+".lean")
                artifact=out/rel/(preserved+".olean")
                hashes=protected.read_bytes(),artifact.read_bytes()
                plan=(source/"BuildPlan.json").read_bytes()
                target="PageBlock00001_008"
                pending=source/(target+".lean")
                before=pending.read_bytes()
                flags=("--checker","asymmetric","--upgrade-unbuilt","--target","Check0001")
                preview=shard(*flags,"--plan-only")
                assert preview["upgrades"]==[target] and pending.read_bytes()==before
                receipt=shard(*flags)
                assert receipt["skipped"]=={preserved:"compiled"} and receipt["upgrades"]==[target]
                assert "theorem page1_block8_narrow" in pending.read_text()
                assert shard(*flags)["skipped"][target]=="already asymmetric"
                assert hashes==(protected.read_bytes(),artifact.read_bytes())
                assert plan==(source/"BuildPlan.json").read_bytes()
            result=build()
            print(mode, tag, result.stdout,sep="\n",flush=True)
            assert source_hash==hashlib.sha256((source/"Check0000.lean").read_bytes()).digest()
            assert obj_hash==hashlib.sha256(obj.read_bytes()).digest()
            if tag=="good":
                assert result.returncode==0,result.stderr
                assert (out/rel/"Conditional.olean").is_file()
            else:
                assert result.returncode!=0 and "PageBlock00001_008: FAIL" in result.stdout,result.stderr
                assert not (out/rel/"Check0001.olean").exists()
                assert not (out/rel/"Conditional.olean").exists()
    print("Kernel-backed block sharder smoke cases passed.")


if __name__=="__main__":
    main()
