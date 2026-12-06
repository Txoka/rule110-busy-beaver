# Generating Rule 110 window proofs

These tools generate **nonhalting proofs for the previously open frontier cases**.
They do not yet generate Lean exact-value theorems for sizes 8–12.
The census bridge below allows checked descriptions to be combined into an
exhaustive upper bound, but the complete older growing-word certificates and
all newer proof families are not yet represented in a checked census.

Use Python 3, Node, and the Lean version in `lean/lean-toolchain`. From the
repository root:

```sh
# Generate a single size-8 group and check one candidate end to end.
python3 tools/generate_window_lean.py --size8-group 0 --entry-index 0
(cd lean && lake build Rule110.GeneratedWindows.Size8G0.Verified)

# Generate all three groups, covering the nine size-8 frontier descriptions.
python3 tools/generate_window_lean.py --all-size8
(cd lean && lake build Rule110.GeneratedWindows.Size8)

# Generate one linked component of the size-9 frontier proof.
node search/verify_bb110_size9.mjs --lean-roots
python3 tools/generate_window_lean.py --size9-root 0
(cd lean && lake build Rule110.GeneratedWindows.Size9R0.Verified)

# Generate the complete size-9 frontier: 22 roots and 218 linked cases.
python3 tools/generate_window_lean.py --all-size9
(cd lean && lake build Rule110.GeneratedWindows.Size9)
```

Generated source goes into `lean/Rule110/GeneratedWindows/` (ignored by Git).
The scripts print the relevant build target. A successful export is not a
successful Lean build. Build `...CheckP00`, `...Entry00`, or, where present,
`...Link000` to check a phase, entry and prefix, or linked pair in isolation.
The full build is materially more expensive than the Node verifier and
may require substantial time and memory. Build groups or phases separately
if needed; Lake caches compiled modules. The generator accepts
`--bucket-batch` and `--prefix-batch` to split large kernel reductions into
smaller checks. Reducing the batch sizes does not remove any checks.

## What the kernel checks

- The exporter gathers 150-bit phase-indexed factors. A packed checker audits
  all four two-bit extensions of every stored factor. Whenever the three
  overlapping factors are allowed, their Rule 110 image is allowed at the
  next phase. The checker also forbids the halt word at every possible start.
- Entries are checked on a finite interval that includes both periodic tails.
  Each preceding configuration is checked safe, and each transition is
  independently verified up to spatial translation.
- For a linked case, the two finite prefixes and a tail-aware shifted
  equality transfer the representative's proof to the original machine.
- The generators, hash bucketing, and search are outside the trust boundary.
  Every positive lookup is checked against the actual data. Proofs use
  `decide +kernel`; the generated endpoint files print the axioms.

The small positive and negative integration tests can be replayed with
`python3 tools/test_window_lean.py`. They check an end-to-end nonhalting proof
with a shifted link, and require Lean to reject a table containing the halt word.

## Stored size-10 window tables

The window exporter reads `--input` in JSON or gzip-compressed JSON format.
Replay the stored proof inputs for all 24 size-10 window tables with:

```sh
python3 tools/generate_window_lean.py --all-size10
(cd lean && lake build Rule110.GeneratedWindows.Size10Tables)
```

This emits the 24 root-window proofs only. It does not import the size-10
shifted equality forests, close the older census, or claim a completed
kernel build. The generated outputs may be large.

## Finite paths and census integration

`Rule110.Census` proves that a checked catalogue entry is a valid per-machine
upper bound only when its machine description is the one requested. If
`checkSplit` succeeds for each admissible pair of tail/center cuts, the
catalogue yields the universal upper bound. Combine it with a witness to
obtain `ExactValue`. A kernel test regenerated the complete size-2 result
using this interface and rejected a catalogue with two entries swapped.

The Python finite-path exporter writes candidate Lean source to stdout
for archived halting and recurrence rows. Use the existing window exporter
for bounded-window input instead.

```sh
(cd lean && lake build Rule110.Census Rule110.Cone)
python3 tools/generate_census_paths.py --size 8 --case 0 --bound 737 > /tmp/Rule110Case.lean
(cd lean && lake env lean /tmp/Rule110Case.lean)
python3 tools/generate_census_paths.py --size 12 --champion --packed-cone > /tmp/Rule110Witness.lean
(cd lean && lake env lean /tmp/Rule110Witness.lean)
```

`Rule110.Cone` proves that a shrinking finite packed cone checks every
earlier generation for absence of the halt word and confirms the claimed
first hit. Adequate padding covers the full active region as well as a
common period on each infinite tail. The formal witness lower bounds for
sizes 11 and 12 are in `Rule110.ConeWitnesses`; they can be checked with:

```sh
(cd lean && lake build Rule110.ConeWitnesses)
```

These witnesses do not establish maximum halting times. Missing formal work
includes the full archive's growing-word family certificates, the remaining
shifted-link and separated-piece proof inputs, and the complete exhaustive
Lean census at sizes 8–12.
