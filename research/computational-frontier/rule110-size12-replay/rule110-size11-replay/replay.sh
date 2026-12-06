#!/bin/sh
set -eu
here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
repo=$(CDPATH= cd -- "${1:?pass the Rule 110 repository checkout path}" && pwd)
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT HUP INT TERM
sh "$here/rule110-size10-replay/replay.sh" "$repo"
cd "$repo"
test "$(git hash-object data/ca_deep_all_10.json)" = 1178ea83780cbbbc8c370fb01f5b9d48e81ab1b4
node "$here/verify-witness.mjs"
node "$here/sweep.mjs" > "$work/sweep.json"
node "$here/early-links.mjs" "$work/sweep.json" > "$work/links.json"
node "$here/window-replay.mjs" "$work/sweep.json" "$work/links.json" > "$work/replay.json"
node -e 'const s=require(process.argv[1]),r=require(process.argv[2]); if(s.scanned!==112640||s.haltingDescriptions!==89583||r.exactValue!==1099||r.unresolvedDescriptions!==0||r.windowCertificates!==348||r.transitions!==6771538||r.growingWordCertificates!==5) throw Error("unexpected proof summary"); console.log(JSON.stringify({scanned:s.scanned,halters:s.haltingDescriptions,nonhalters:s.scanned-s.haltingDescriptions,...r},null,2));' "$work/sweep.json" "$work/replay.json"
if [ "$#" -ge 2 ]; then cp "$work/sweep.json" "$2"; fi
