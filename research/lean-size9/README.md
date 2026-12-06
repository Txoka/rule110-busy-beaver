# Size-9 exact Lean theorem

On 6 December 2026 the full generated size-9 census passed Lean 4.35.0. A fresh Lean process imported the resulting module and checked:

```lean
Rule110.GeneratedArchive.Size9.exact_9 : Rule110.ExactValue 9 1098
```

This proves the first-halting witness and the upper bound across all **18,432** admissible descriptions. It closes **1,396** external nonhalting obligations and all 36 coverage splits. The axiom audit reports only `propext`, `Classical.choice`, and `Quot.sound`. See the [build receipt](LEAN_RECEIPT.json) and [audit](Audit.lean).

## Reproduce from the checked source

The [source archive](LEAN_SOURCES.tar.gz) contains the exact generated modules, census data, coverage proofs, and nonhalting proof modules used in the verification, including the sharded window/link imports. It contains no compiled Lean objects. Run these commands from the repository root with Python 3, Elan, and the pinned Lean toolchain installed:

```sh
ROOT=$(pwd)
D=$(mktemp -d)
LEAN=$(cd lean && elan which lean)
(cd research/lean-size9 && sha256sum -c SHA256SUMS)
tar -xzf research/lean-size9/LEAN_SOURCES.tar.gz -C "$D"
python3 tools/build_archive_lean.py --root "$D" --output "$D/build" \
  --size 9 --lean "$LEAN" --jobs 1 --target Exact --build-imports \
  --receipt "$D/size9-exact.json"
(cd "$D" && LEAN_PATH="$D/build" "$LEAN" --stdin < "$ROOT/research/lean-size9/Audit.lean")
```

The recorded build resumed checked checkpoints. A clean replay checks all 6,123 modules; the literal type and standard axiom report are the verification targets. A single worker keeps memory use below a parallel run.
