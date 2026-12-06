# Size-8 exact Lean theorem

On 6 December 2026 the full generated size-8 census passed the Lean 4.35.0 kernel. A fresh Lean process imported the resulting module and checked this literal type:

```lean
Rule110.GeneratedArchive.Size8.exact_8 : Rule110.ExactValue 8 737
```

This proves both the first-halting witness and the upper bound across all **7,168** admissible descriptions. It includes all **256** external nonhalting proofs, all graph checks and all exhaustive coverage splits. The axiom report is `propext`, `Classical.choice`, and `Quot.sound`. See the [build receipt](LEAN_RECEIPT.json) and [independent audit](Audit.lean).

## Reproduce

From the repository root with the pinned Lean and the Python/Node tools installed:

```sh
python3 tools/reproduce.py census --size 8
python3 tools/shard_archive_checks.py --root lean --output lean/.lake/build/lib/lean --size 8 --chunk 16
python3 tools/build_archive_lean.py --root lean --output lean/.lake/build/lib/lean \
  --size 8 --jobs 2 --target Exact --build-imports --receipt runs/size8-exact.json
(cd lean && LEAN_PATH="$PWD/.lake/build/lib/lean" lean ../research/lean-size8/Audit.lean)
```

The recorded build was resumed from independently checked checkpoints, so its plan mixes whole-page checks and smaller blocks. A clean replay with sharding may have a different plan hash and module count. The theorem type, complete coverage and axiom audit are the verification targets. The receipt is for size 8 only.
