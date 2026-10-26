# Conditional Rule 110 ZFC bound

The constructed upper-size bound is **261,029,312,438**, not an exact
provability threshold. Under consistency of ZFC and the cited source-machine
and Cook-compiler correctness arguments, a size no larger than this has a
true exact Busy Beaver value unprovable in ZFC.

## What Lean proves here

- The concrete source-tag to 2,304-symbol quotient commutes with every tag step.
- Tag execution and short-queue halting are preserved by that quotient.
- The added six symbols remain irrelevant to source trajectories through the proved padded homomorphism.
- The numerical seam sum closes modulo 30.
- The left/center/right bounds sum to 261,029,312,438.
- If the compiler produces words satisfying those part-size bounds, their total size satisfies the bound.

These statements are in `Rule110.ZFCQuotient` and `Rule110.ZFCBound`.
The numerical exact-size results at small N use a separate proved checker;
they do not rely on this compiler argument.

## External dependencies

The pinned K215 machine's ZFC-refutation equivalence, Cook's complete
TM → tag → cyclic tag → Rule 110 simulation, the geometric glider correctness
argument, and the internal ZFC proof-syntax/incompleteness argument are not
end-to-end formalized in this repository. The ordinary mathematical
construction and assumptions are documented in `derivation.md` and
`optimized_derivation.md`. Do not describe the compiler bound as a fully
Lean-certified ZFC-independence theorem.

The source tag model halts below deletion length, whereas cyclic tags halt
on the empty queue. The canonical source configuration and terminal-draining
arguments matter; a generic one-hot encoding alone is insufficient.

## Reproduce the finite calculations

Standard library only:

```sh
python3 zfc/verify_reduction.py
```

For source-raster and seam checks, install Pillow in the Python environment
and Poppler's `pdfimages` on the system. The original paper is downloaded
separately and excluded from Git; its hash is pinned.

```sh
python3 zfc/download_source.py
python3 zfc/extract_block_bounds.py
python3 zfc/verify_seams.py
python3 zfc/bound.py
python3 zfc/reduce_bound.py
python3 zfc/verify_reduction.py
```

`verify_seams.py` checks 2,430 finite local seam cases. This is useful evidence
for the size construction and is not a replacement for the compiler theorem.
The generated `reduced_tag.json` includes the original-to-quotient map,
initial tag tape, quotient productions, and the six unreachable padding rules.

The source table SHA-256 is
`fdbcef0825886035c3091c8537a69535bc96f9e265f0ae45863543d40ae70090`.
The pinned PDF SHA-256 is
`1a0688c4231bd905a60ebdf42bdd719878db2d2533cccf9980ce81742b5fa1e2`.
