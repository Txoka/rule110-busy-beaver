# Asymmetric periodic edge checking

Rule 110's exact successor equality only needs a common left period far
to the left, and a common right period far to the right. The checker uses
the least common multiple of the corresponding source/target periods
on each side and retains the old interior boundaries. The rule still
compares every interior cell exactly. The new proof extends agreement
from the finite interval by shifting into it one period at a time; it
proves equality at the same declared shift, not merely some shift.

The optional checker leaves packed halt-word safety, graph indices,
label arithmetic, and the zero-label witness branch unchanged. Existing
`fastNodeCheck` and `fastBlockCheck` statements can remain in place. To
opt in, add `import Rule110.AsymmetricArchive` to an unbuilt generated
block and change its proof (not its statement) to:

```lean
  asymBlock_implies_legacy graph PAGE OFFSET COUNT (by decide +kernel)
```

Use the pinned Lean toolchain and run from the repository root:

```sh
(cd lean && lake build Rule110.AsymmetricArchive && lake env lean ../tests/AsymmetricArchiveSmoke.lean)
```

The smoke module replays two actual size-12
transitions at source indices 8998 and 9005 in two-node stand-in graphs
using the original target configurations and safety/label data. Each
new edge width is checked to be 14 cells and a deliberately wrong shift
is rejected. The output is simultaneously checked at the original
`fastBlockCheck` type. The axioms reported are only
`propext`, `Classical.choice`, and `Quot.sound`.

The synthetic fixtures do not measure memory for importing the actual
size-12 graph. Nor do they say whether the whole size-12 census can be
checked under the same memory cap. Benchmark a copied real block before
restarting parallel workers. This optimization does not change archive
coverage or exact-value status.
