#!/bin/sh
set -eu
here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
repo=$(CDPATH= cd -- "${1:?pass the Rule 110 repository checkout path}" && pwd)
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT HUP INT TERM
sh "$here/rule110-size11-replay/replay.sh" "$repo" "$work/sweep11.json"
cd "$repo"
test "$(git hash-object data/ca_deep_all_10.json)" = 1178ea83780cbbbc8c370fb01f5b9d48e81ab1b4
node "$here/verify-dependencies.mjs" "$here/sweep.mjs" "$here/early-links.mjs" "$work/sweep11.json" "$here/pieces.json"
node "$here/sweep.mjs" > "$work/sweep.json"
node "$here/early-links.mjs" "$work/sweep.json" > "$work/links.json"
node "$here/certificates.mjs" "$work/sweep.json" "$work/links.json" "$here/pieces.json" > "$work/replay.json"
node -e 'const s=require(process.argv[1]),r=require(process.argv[2]); if(s.scanned!==270336||s.haltingDescriptions!==210581||s.witnessResult[1]!==-222||r.exactValue!==1694||r.unresolvedDescriptions!==0||r.windowCertificates!==471||r.transitions!==8120350||r.pieceCertificates!==16) throw Error("unexpected proof summary"); console.log(JSON.stringify({scanned:s.scanned,halters:s.haltingDescriptions,nonhalters:s.scanned-s.haltingDescriptions,...r},null,2));' "$work/sweep.json" "$work/replay.json"
