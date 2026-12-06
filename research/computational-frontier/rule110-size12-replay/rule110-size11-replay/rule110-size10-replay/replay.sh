#!/bin/sh
set -eu
here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
repo=$(CDPATH= cd -- "${1:?pass the Rule 110 repository checkout path}" && pwd)
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT HUP INT TERM
check_blob() {
    actual=$(git hash-object "$repo/data/$1")
    test "$actual" = "$2" || { echo "unexpected archive blob: $1" >&2; exit 1; }
}
check_blob ca_growth_8.json 01024838864b683b2c4ab5301062a0ff51d2f626
check_blob ca_growth_9.json e1e2fd9e59362cab6f3a8c18a8e70ef840790321
check_blob ca_deep_all_10.json 1178ea83780cbbbc8c370fb01f5b9d48e81ab1b4
(cd "$repo" && node search/verify_bb110_size9.mjs)
ln -s "$repo/data" "$work/data"
ln -s "$here/size10-probe" "$work/size10-probe"
ln -s "$here/size10-cross-time.json" "$work/size10-cross-time.json"
cd "$work"
node "$here/verify-size10-witness.mjs"
node "$here/reuse-size9.mjs" > size10-reuse.json
node "$here/verify-size10-cross-time.mjs"
node "$here/verify-size10-tables.mjs" > result.json
node -e 'const r=require("./result.json");if(r.solved!==1019||r.remaining!==0)throw Error("frontier remains open"); console.log(JSON.stringify({newlyCertified:r.solved,remaining:r.remaining,invariantTables:r.verified.length,transitions:r.verified.reduce((a,x)=>a+x.transitions,0)},null,2))'
