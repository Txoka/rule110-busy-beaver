# Rule 110 Busy Beaver

Private research repository by Asier Cabello (no affiliation).

The complete numerical Lean build and axiom audit passed on 26 October 2026.
Only the standard axioms `propext`, `Classical.choice`, and `Quot.sound` occur.
Code: MIT. Paper and original data: CC BY 4.0. AI assistance is disclosed in
the manuscript. No priority claim is made before independent review.

A machine is `(L,C,R)`, with nonempty binary `L,R` and possibly empty `C`.
The initial tape is `... L L L C R R R ...`, size is the sum of bit lengths,
and halting is the first occurrence anywhere of `01101001101000`, including
time zero. The automaton itself continues evolving after this event.

## Numerical results

| Size | Value | Verification |
|---:|---:|:---|
| 0, 1 | 0 | Empty by convention; Lean proves there are no admissible descriptions |
| 2 | 53 | Lean exact |
| 3 | 54 | Lean exact |
| 4 | 222 | Lean exact |
| 5 | 451 | Lean exact |
| 6 | 453 | Lean exact |
| 7 | 455 | Lean exact |
| 8 | **737** | Computationally exact |
| 9 | **1,098** | Computationally exact |
| 10 | **1,099** | Computationally exact |
| 11 | **1,099** | Computationally exact |
| 12 | **1,694** | Computationally exact |

The Lean endpoint names are `Rule110.Results.exact_2` through `exact_7`.
Theorems `lower_8` through `lower_10` establish witnesses only. The optional
Lean module [`Rule110.ConeWitnesses`](lean/Rule110/ConeWitnesses.lean) checks
witness lower bounds for sizes 11 and 12. The computational upper bounds at
sizes 8–12 have not been formalized in Lean.
Sizes 0 and 1 have no admissible description because both tails must be
nonempty (see [`EmptyCases.lean`](lean/Rule110/EmptyCases.lean)); they have
no attaining witness. The formal build is recorded in
[`REPOSITORY_BUILD_LOG.txt`](REPOSITORY_BUILD_LOG.txt).

| Size | Descriptions | Halt | Never halt | Example maximizing `(L,C,R)` |
|---:|---:|---:|---:|:---|
| 8 | 7,168 | 6,294 | 874 | `(1, empty, 0010100)` |
| 9 | 18,432 | 15,644 | 2,788 | `(0, empty, 00010111)` |
| 10 | 46,080 | 37,770 | 8,310 | `(01, empty, 00000101)` |
| 11 | 112,640 | 89,583 | 23,057 | `(01, 0, 00001010)` |
| 12 | 270,336 | 210,581 | 59,755 | `(01100101010, empty, 1)` |

The size-10 and size-11 witnesses describe the same infinite tape: size
11 counts one more right-tail bit as part of the center.

The [computational replay](research/computational-frontier/README.md)
checks the retained census, the closure of the size-10 frontier, and
the exhaustive size-11 and size-12 classifications. It uses exact shifted
equalities, finite-window invariants, and separated-piece recurrences;
a finite simulation cutoff is never used to prove nonhalting.

To generate kernel-checkable Lean sources for specific finite-window
nonhalting certificates, see [WINDOW_PROOFS.md](WINDOW_PROOFS.md).
An export is not a completed Lean build or an exact-value theorem.

## Build the formal proofs

Install the Lean version in `lean/lean-toolchain` (4.35.0). No Mathlib or
other external Lean package is required. From this repository root:

```sh
python3 tools/build_proofs.py --jobs 2
```

The script checks the graph in bounded concurrent batches, then builds
`Rule110` and `Rule110.Audit`. On a machine with ample CPU and memory, increase
`--jobs`; the default keeps simultaneous checker processes at two.
Completed Lean modules are cached, so running the same command resumes.
`runs/build/` holds detailed logs; REPOSITORY_BUILD_LOG.txt records the run.
An ordinary `cd lean; lake build` also works but can launch many batch checks
at once. Long kernel computations are expected; native evaluation is not
used to replace proof checking. The manual GitHub Actions workflow checks the core by default; its explicit
`full` option also attempts the large numerical build with one process.
A hosted runner may have insufficient RAM for the largest batches. The
complete numerical suite was checked locally, not by a completed remote CI run.
Lower `--jobs` to one when memory is limited.

## Proof architecture

- `Semantics.lean`: the local rule, infinite evolution, translation, and first-occurrence halting.
- `Configuration.lean`: exact periodic-tail representation and proved packed-bit lookup.
- `Periodic.lean`: finite agreement determines infinite periodic-tail functions.
- `FiniteCheck.lean`: sound finite transition and halt-word absence checks.
- `Graph.lean`: finite graph certificates, exact times, nonhalting, and checker soundness.
- `Machine.lean`: the stated bitstring input model and exhaustive enumeration coverage.
- [`Archive.lean`](ARCHIVE_CENSUS.md): checked census graphs, exhaustive split lookup, and separate nonhalting-leaf manifests.
- `Generated/`: untrusted graph data and kernel-checked batch certificates.
- `Pumping.lean`: general pumping-family and word-commutation lemmas; concrete growing-word certificates are not yet exported to Lean.
- `ZFCQuotient.lean`, `ZFCBound.lean`: concrete tag quotient, unreachable padding, and conditional bound arithmetic.

The graph contains 16,873 states. `data/formal_graph.json.gz` preserves it;
`python3 tools/generate_certificates.py` regenerates the Lean literals.
The generator is outside the trusted proof boundary. No `sorry`, custom
axioms, or `native_decide` are used. Standard Lean logical axioms are reported
in the audit log.

## Search and computational checks

For the full computational replay through size 12, use Git, Node.js 24 and Python 3:

```sh
sh research/computational-frontier/replay.sh
```

The earlier checkers can also be run separately:

```sh
python3 search/verify_bb110.py
python3 search/verify_frontier.py
python3 search/verify_ca.py
node search/verify_bb110_size8.js
node search/verify_bb110_size9.mjs
```

These separately implemented checks cover the retained finite cases and
recurrence/growing-word certificates. They are not independent external
reproduction. The growing-word census at sizes 8–10 remains Python checked,
not a Lean endpoint theorem. The deeper 53,000-step searches were not separately
reproduced by that checker.

The standalone size-8 Node checker matches all nine remaining size-8 cases
to the retained census. The size-9 checker covers those cases plus the 231
open size-9 cases, verifying 218 shifted configuration equalities from
[`data/ca_size9_equalities.json`](data/ca_size9_equalities.json) to reduce
the 240 descriptions to 22 representative trajectories. It verifies
halt-free prefixes and entry into sets of allowed 150-bit factors indexed
by time modulo 12. For every 152-bit input with three allowed overlapping
factors, the update must be allowed at the next phase; no allowed factor
contains the halt word. Together with the Python census checks, these
dependency-free Node checks give computational upper bounds at sizes 8
and 9. The original census JSON files remain unchanged historical inputs.

For a new search (outputs are written under `runs/search/`):

```sh
python3 search/search.py --sizes 8 --limit 5000
```

Use `--out-dir` to choose another destination. The retained certificates
under `data/` are not overwritten by the default search. The exploratory
growth/deepening scripts still operate on the retained data and should be
used in a separate checkout. The CA search has no checkpoint/resume
interface comparable to the CT finder.

### Native C runner

To replay one trajectory or screen a complete size with a finite cutoff:

```sh
cc -std=c17 -O3 -Wall -Wextra -Wpedantic search/rule110.c -o rule110
./rule110 run 01100101010 '' 1 1694
./rule110 census 12 1694
```

A `cutoff` is not a nonhalting certificate or an upper bound.
See [native runner usage and tests](search/RULE110_C.md) for output format,
coordinate conventions, and verification.

## ZFC bound

The conditional constructed upper size is **261,029,312,438**. It is not the
exact first unprovable size. `zfc/` contains the pinned K215 source table,
compiler-size calculation, quotient certificate, seam checks and full
derivations. See `zfc/README.md` for the precise proof boundary.

Lean proves the concrete quotient homomorphism and its tag-execution/halting
preservation, safety of the unreachable padding, seam sum, numerical part
sizes, and their total. The complete Cook glider compiler and the internal
ZFC proof-syntax/independence argument remain external dependencies. Do not
advertise this bound as an end-to-end Lean theorem about ZFC.

The separate CT repository is https://github.com/Txoka/cyclic-tag-busy-beaver .
Its checkpointed finder and instructions are in FINDER.md there.
