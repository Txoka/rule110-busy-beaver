#!/bin/sh
# Replay the retained census in a temporary directory, then check sizes 10–12.
set -eu
here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
repo=$(CDPATH= cd -- "$here/../.." && pwd)
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT HUP INT TERM
mkdir "$work/data" "$work/search"
cp "$repo/search/verify_ca.py" "$work/search/"
for n in 8 9 10; do
    for name in "size_$n.json" "ca_growth_$n.json"; do
        ln -s "$repo/data/$name" "$work/data/$name"
    done
done
python3 -I "$here/check-archive.py" "$repo/data"
python3 -I "$work/search/verify_ca.py"
sh "$here/rule110-size12-replay/replay.sh" "$repo"
