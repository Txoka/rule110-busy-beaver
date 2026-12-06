# Exhaustive Rule 110 census in Lean

The archive generator connects the retained finite halting and recurrence
cases to a checked graph, and connects every raw description to either a
graph node or an explicit nonhalting proof. Generating source is not proof
verification. The latest exact Lean results are stated separately in the
[repository README](../README.md#numerical-results).

## Generate and check the conditional archive

Use Python 3 and the Lean version pinned in `lean/lean-toolchain`. From
the repository root:

```sh
python3 tools/generate_archive_lean.py --size 8
(cd lean && lake build Rule110.Archive)
python3 tools/build_archive_lean.py --root lean --output lean/.lake/build/lib/lean --size 8 --jobs 2
```

The build script's `--lean` option can select the same executable used
by Lake. The first run may take substantial time and memory. The bounded
builder expects imported base modules to be compiled in `--output` (the
usual Lake library directory above). It records a log for every module in
that directory's `archive-logs` subdirectory.

The size-8 export has 7,168 raw descriptions. Its 6,294 archived halters
and 618 recurrence cases reach a 33,124-state finite graph. The remaining
256 descriptions must be supplied as Lean nonhalting lemmas: 247 archived
growing-word cases and nine finite-window cases. See
[`GROWING_WORD_PROOFS.md`](GROWING_WORD_PROOFS.md) and
[`WINDOW_PROOFS.md`](WINDOW_PROOFS.md) for proof input exporters.

The conditional theorem `Rule110.GeneratedArchive.Size8.exact_of_leaves`
assumes nonhalting for those exact descriptions. It is not a theorem
asserting the exact value without those hypotheses.

## Compose an unconditional endpoint

Generate the external modules independently first. Supply a complete JSON
manifest, matching the generated `External.json`, with entries like:

```json
{
  "size": 8,
  "entries": [
    {
      "machine": ["1", "0", "001011"],
      "module": "Rule110.GeneratedWindows.Union8.Verified",
      "theorem": "Rule110.GeneratedWindows.Union8.seed0_nonhalting"
    }
  ]
}
```

The example shows one entry; the actual manifest must cover every required
description exactly once. Once the proof modules are built:

```sh
python3 tools/generate_archive_lean.py --size 8 --close-only --manifest /path/to/manifest.json
python3 tools/build_archive_lean.py --root lean --output lean/.lake/build/lib/lean --size 8 --jobs 2
```

This checks the manifest proof terms, exact machine identity, the remaining
archive obligations, and the witness together. Only a successful build
and axiom audit of `Rule110.GeneratedArchive.Size8.Exact` validates
`exact_8`. A separate size-2 regression regenerated the known value 53
using one external nonhalting proof and all four raw descriptions.

The exporter also accepts other retained raw censuses of the same JSON
format, with `--size`, `--archive`, and `--bound`. Later computational
proof families still need their own complete Lean exports and manifests.

## What is trusted

The untrusted Python generator proposes states, edges, labels, and lookup
tables. Lean checks the halt word at positive witnesses, safety and exact
shifted one-step evolution at every retained graph edge, induction over
nonhalting graph components, and exact lookup coverage over every binary
word and every legal split. Phase-wise packed bit operations are justified
by proved lemmas before the checks are used. Externally supplied lemmas are
checked as ordinary Lean proof terms. No native evaluator, search timeout,
or generator assertion substitutes for a proof.
