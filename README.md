# Rule 110 Busy Beaver

Research project by Asier Cabello. With Rule 110 fixed, how long can a small initial description run before it first produces a designated halt word?

## Overview

In an ordinary Busy Beaver problem, the transition table changes from one machine to the next. Here every cell applies the same local update, and only the initial tape changes. Two periodic tails and a finite middle encode an infinite tape in finitely many bits. The census asks how much computation those spatial patterns can sustain before a fixed signal appears.

Matthew Cook proved Rule 110 universal in [Universality in Elementary Cellular Automata](https://www.complex-systems.com/abstracts/v15_i01_a01/) (2004). His later [A Concrete View of Rule 110 Computation](https://arxiv.org/abs/0906.3248) (2009) gives an explicit compiler using repeating left and right patterns around a finite middle. Universality explains why this geometry is interesting; it does not establish any of the small exact values below.

<a name="numerical-results"></a>

## Results and verification status

Verification status as of 6 December 2026.

| Size | Value (generations) | Strongest verification |
|---:|---:|:---|
| 0, 1 | 0 | Empty by convention; Lean proves there are no admissible descriptions |
| 2 | 53 | Lean exact |
| 3 | 54 | Lean exact |
| 4 | 222 | Lean exact |
| 5 | 451 | Lean exact |
| 6 | 453 | Lean exact |
| 7 | 455 | Lean exact |
| 8 | **737** | Lean exact |
| 9 | **1,098** | Lean exact |
| 10 | **1,099** | Computationally exact; Lean lower bound |
| 11 | **1,099** | Computationally exact; Lean lower bound |
| 12 | **1,694** | Computationally exact; Lean lower bound |

**Lean exact** means the kernel checked both an attaining witness and an upper bound covering every admissible description. **Computationally exact** means the retained finite certificates are replayable by the Python and Node.js checkers. A **Lean lower bound** verifies the attaining witness, not the matching upper bound.

The closed numerical theorems are `Rule110.Results.exact_2` through `Rule110.Results.exact_7`, plus `Rule110.GeneratedArchive.Size8.exact_8 : ExactValue 8 737` and `Rule110.GeneratedArchive.Size9.exact_9 : ExactValue 9 1098`. The [size-8](research/lean-size8/README.md) and [size-9](research/lean-size9/README.md) receipts record the full builds and fresh axiom audits. The checked witness theorems are `Rule110.Results.lower_8` through `lower_10` and [`Rule110.ConeWitnesses.lower_11` and `lower_12`](lean/Rule110/ConeWitnesses.lean). [`EmptyCases.lean`](lean/Rule110/EmptyCases.lean) handles sizes 0 and 1, which have no attaining witness. The small census build and axiom audit are recorded in [`REPOSITORY_BUILD_LOG.txt`](REPOSITORY_BUILD_LOG.txt).

| Size | Descriptions | Halt | Never halt | Example maximizing `(L, C, R)` |
|---:|---:|---:|---:|:---|
| 8 | 7,168 | 6,294 | 874 | `(1, ε, 0010100)` |
| 9 | 18,432 | 15,644 | 2,788 | `(0, ε, 00010111)` |
| 10 | 46,080 | 37,770 | 8,310 | `(01, ε, 00000101)` |
| 11 | 112,640 | 89,583 | 23,057 | `(01, 0, 00001010)` |
| 12 | 270,336 | 210,581 | 59,755 | `(01100101010, ε, 1)` |

The size-10 and size-11 witnesses describe the same infinite tape: the size-11 description moves one bit from the right tail into the middle and rotates that tail accordingly.

**Formalization in progress:** Archive adapters now emit exact-theorem targets for sizes 8–12. Lean checks the generic census soundness theorems, and individual growing-word, window, shifted-link and separated-piece certificates have kernel-checked examples. The full size-8 and size-9 exact-value targets passed Lean. The full exact-value targets for sizes 10–12 have not been verified. See [the census command](docs/CENSUS_PROOF_COMMAND.md), [the size-8 leaf catalogue](docs/SIZE8_LEAVES.md), and [the later-size certificate adapters](docs/LATER_CENSUS_LEAVES.md). A generated source file, a passing shard or a theorem conditional on nonhalting leaves is not an unconditional exact-value theorem.

## Model and size convention

- A description is `(L, C, R)`: nonempty binary periods `L` and `R`, and a binary middle `C` that may be empty (`ε`). The initial tape is `… L L L C R R R …` and the size is `|L| + |C| + |R|`.
- All cells update simultaneously. For bits `l, c, r` taken from the left neighbor, current cell and right neighbor, the new bit is `(110 >> (4*l + 2*c + r)) & 1`.
- A run halts at the **first** generation in which `01101001101000` occurs anywhere on the infinite tape, including generation 0. This is an observation criterion, not a change to the automaton's evolution.
- The halt marker is the shortest spatial pattern that first appears in the collision producing the F glider in [Cook’s Rule 110 construction (§1)](https://arxiv.org/abs/0906.3248). In that encoding, the marker appears if and only if the simulated Turing machine halts.
- The value at size `N` is the maximum first-halt time over halting descriptions of **exactly** that size. The census counts raw descriptions, not distinct tapes. At every size `N ≥ 2` it enumerates all `2^N` words and `N(N−1)/2` legal splits. Quotienting is a proof optimization, not a different counting convention.

## Reproduce the results

The shared interface in both Busy Beaver repositories is:

```sh
python3 tools/reproduce.py test
python3 tools/reproduce.py core
python3 tools/reproduce.py census --size 8
```

See the [documentation index](docs/README.md) for what each entry point checks. The exact distinction between generated sources, partial checks and audited theorems applies to every command below.

### Which tools are needed?

- **Lean** checks the formal theorems. **Python** generates proof inputs and runs the build and search tools.
- **JavaScript (Node.js)** runs the separate computational certificate replay. **Shell** scripts launch that replay.
- **C** is an optional faster finite simulator. It is not required to check the Lean proofs.
- The [`k215.tm`](zfc/k215.tm) file is a Turing-machine transition table, not a Tcl program.

### Computational replay through size 12

With a complete checkout, Git, Python 3 and Node.js 24, run from the repository root:

```sh
sh research/computational-frontier/replay.sh
```

This replays the archived finite halters, recurrences, growing-word certificates, finite-window bounds and separated-piece proofs. It regenerates quotient sweeps and links in temporary directories, rather than rerunning the exploratory searches used to discover them. See the [replay guide](research/computational-frontier/README.md) and [raw census inputs](docs/QUOTIENT_ARCHIVE_INPUTS.md).

### Lean: existing exact theorems and witness checks

Install the version pinned in [`lean/lean-toolchain`](lean/lean-toolchain). No Mathlib is required. From the repository root:

```sh
python3 tools/build_proofs.py --jobs 1
(cd lean && lake build Rule110.ConeWitnesses)
```

The bounded script builds `Rule110` and `Rule110.Audit` and resumes with completed modules. Use one job on a memory-limited machine. A manual GitHub Actions workflow checks the core and can attempt a full numerical build; the recorded successful small-census audit is from a local run.

### Lean: exact census replay

For the completed size-9 theorem, use the [checked source bundle and replay instructions](research/lean-size9/README.md). The following commands show the generation and verification workflow for size 8.

```sh
python3 tools/reproduce.py census --size 8
# Or request generation and a bounded kernel build:
python3 tools/reproduce.py census --size 8 --build --archive-jobs 1
# Resume with the generated source and get an explicit receipt:
(cd lean && python3 ../tools/build_archive_lean.py --root . \
  --output .lake/build/lib/lean --size 8 --target Exact --jobs 1 \
  --build-imports --receipt /tmp/rule110-size8-build.json)
```

Generation supplies candidates; only a successful kernel build and axiom audit of the closed `Exact` target verifies the corresponding value. The driver can plan without building (`--plan-only`) and resume at a named module or shard. For later sizes and custom manifests, see [`CENSUS_PROOF_COMMAND.md`](docs/CENSUS_PROOF_COMMAND.md), [`ARCHIVE_CENSUS.md`](docs/ARCHIVE_CENSUS.md) and [leaf sharding](docs/ARCHIVE_LEAF_SHARDS.md).

### Explore new trajectories

```sh
python3 search/search.py --sizes 8 --limit 5000
cc -std=c17 -O3 -Wall -Wextra -Wpedantic search/rule110.c -o rule110
./rule110 run 01100101010 '' 1 1694
./rule110 census 12 1694
```

The Python search writes to `runs/search/` by default; use `--out-dir` to choose another destination. The [native C runner](search/RULE110_C.md) is a finite simulator. A cutoff in either runner is not evidence of nonhalting or an upper bound.

## How the proofs work

1. **Finite dynamics and exhaustive enumeration.** Lean formalizes the infinite-tape semantics, periodic configurations and their finite checks. The census enumerates every bitstring and legal split. A certificate checks the first occurrence of the halt word or supplies an invariant showing the tape never produces it.
2. **Exact finite graph labels and shifted recurrence.** A verified graph edge represents one exact update up to translation. A finite halt label decreases by one along a halt-free edge; recurrent components are proved safe at every generation. Separate shifted-equality certificates can transport nonhalting between descriptions, including across sizes.
3. **Growing words and finite windows.** A growing-word certificate checks that a finite segment can be inserted repeatedly while preserving the update relation and halt-word exclusion. A window certificate checks entry and closure of allowed local factors, indexed by time phase and, for spatial certificates, position. The local rule then preserves the invariant indefinitely.
4. **Separated pieces.** Additional long-running configurations split into recurring components whose shared periodic overlap keeps the pieces synchronized and rules out a halt word at a seam.
5. **Archive closure.** The checker verifies the graph, exhaustive split lookups, witness and every nonhalting leaf. A balanced graph lookup and sharded, resumable builds reduce the amount of work per kernel check. The generators propose proof data; they are outside the trusted boundary.

The original small-census graph has 16,873 states and is archived in `data/formal_graph.json.gz`. The numerical audit uses the standard Lean axioms `propext`, `Classical.choice` and `Quot.sound`; native execution is not substituted for kernel proof. See [growing-word proofs](docs/GROWING_WORD_PROOFS.md), [window proofs](docs/WINDOW_PROOFS.md) and [separated-piece proofs](docs/SEPARATED_PROOFS.md).

## Repository layout

| Path | Purpose |
|---|---|
| [`lean/`](lean) | Infinite-tape semantics, certificate checkers and Lean theorem endpoints |
| [`data/`](data/README.md) | Archived descriptions and certificate inputs |
| [`docs/`](docs/README.md) | Proof guides, attribution and release checklist |
| [`research/`](research/README.md) | Computational frontier through size 12 and later proof replays |
| [`tools/`](tools/README.md) | Shared reproduction command and model-specific proof tools |
| [`tests/`](tests/README.md) | Computational regression suite |
| [`zfc/`](zfc/README.md) | Conditional compilation argument and its verification limits |
| [`search/`](search) | Rule 110 discovery, independent replayers and native C simulator |

## Limitations and publication status

- The computational checks are repository replays, not independent external reproduction. This is a private research repository prepared for review, not a public release or a claim of priority. See the [release checklist](docs/RELEASE_CHECKLIST.md).
- Sizes 10–12 have checked computational upper bounds and Lean-checked witnesses; they do not have a completed Lean exactness audit. Generated targets and partial checked batches should be cited as such.
- The separate [ZFC construction](zfc/README.md) gives a **conditional upper size of 261,029,312,438** for a true exact value unprovable in ZFC, assuming consistency of ZFC and the documented source-machine and compiler arguments. It is not the first such size. Lean checks the concrete quotient, preservation of tag execution and halting, unreachable padding, seam arithmetic and summed size. The full Cook compiler and the internal proof-syntax and incompleteness argument remain external. This is not an end-to-end Lean independence theorem.
- The companion [Cyclic Tag Busy Beaver repository](https://github.com/Txoka/cyclic-tag-busy-beaver) uses a different model and size convention. Its values are not directly comparable.

## Citation and license

Cite Asier Cabello, *Finite periodic-tail certificates for small Rule 110 Busy Beaver values* (software and research artifacts, 2026). See [`CITATION.cff`](CITATION.cff) and [related work](docs/RELATED_WORK.md) for attribution and references.

The Lean and Python code specified in [`LICENSE.md`](LICENSE.md) is covered by the [MIT License](LICENSE-CODE.txt). The original manuscript, documentation and certificate/data contributions are licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The license notice also describes the scope and treatment of third-party material.
