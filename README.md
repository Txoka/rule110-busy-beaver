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

| Size | Value/status |
|---:|---:|
| 0, 1 | 0 by the empty-class convention |
| 2 | 53 |
| 3 | 54 |
| 4 | 222 |
| 5 | 451 |
| 6 | 453 |
| 7 | 455 |
| 8 | **737** (computational certificate; not Lean-formalized) |
| 9 | **1,098** (computational certificate; not Lean-formalized) |
| 10 | at least 1099 |

The Lean endpoint names are `Rule110.Results.exact_2` through `exact_7`,
and witness theorems `lower_8` through `lower_10`. Completed verification
status is recorded in REPOSITORY_BUILD_LOG.txt. A generated theorem source
is not itself a successful build receipt.

The larger witnesses are `(1,empty,0010100)`, `(0,empty,00010111)`, and
`(01,empty,00000101)`. The finite-window checkers below complete the size-8
and size-9 censuses:

| Size | Descriptions | Halting | Cycles | Growing-word | Closed by finite windows |
|---:|---:|---:|---:|---:|---:|
| 8 | 7,168 | 6,294 | 618 | 247 | 9 |
| 9 | 18,432 | 15,644 | 1,392 | 1,165 | 231 |

The Lean results at sizes 8 and 9 remain the lower bounds `lower_8` and
`lower_9`. Size 10 still has 1,019 unresolved raw descriptions. Their
retained trajectories were searched to 53,000 generations; this is a search
limit, never an upper bound.

To generate kernel-checkable Lean sources for the finite-window nonhalting
certificates, see [WINDOW_PROOFS.md](WINDOW_PROOFS.md). An export is not a
completed Lean build or an exact-value theorem for size 8 or 9.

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
- `Generated/`: untrusted graph data and kernel-checked batch certificates.
- `Pumping.lean`: general pumping-family and word-commutation lemmas; concrete growing-word certificates are not yet exported to Lean.
- `ZFCQuotient.lean`, `ZFCBound.lean`: concrete tag quotient, unreachable padding, and conditional bound arithmetic.

The graph contains 16,873 states. `data/formal_graph.json.gz` preserves it;
`python3 tools/generate_certificates.py` regenerates the Lean literals.
The generator is outside the trusted proof boundary. No `sorry`, custom
axioms, or `native_decide` are used. Standard Lean logical axioms are reported
in the audit log.

## Search and computational checks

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
