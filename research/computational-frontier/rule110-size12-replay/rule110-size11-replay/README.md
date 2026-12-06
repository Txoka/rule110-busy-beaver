# Rule 110 size 11: computational exact-value replay

**BB₁₁₀(11) = 1,099.** Size means `|L| + |C| + |R|`; the nonempty
left and right words repeat outward with their boundaries against the
possibly empty finite center. Halt on the first occurrence anywhere,
including generation zero, of `01101001101000`. This is not a Lean theorem.

## Run

Use Git, Node.js 24 (tested on 24.22.3), and a checkout of
`Txoka/rule110-busy-beaver` at commit
`df6a6813a68d89aee0996c169bc4bc4d6dccacb4`.

```sh
sh replay.sh /path/to/rule110-busy-beaver
```

The replay checks the 1,019 previously open size-10 inputs using the
bundled previous proof, and then checks the exhaustive size-11 census.
The separately implemented witness checker uses the cell-wise truth table.
The witness `("01","0","00001010")` describes the same infinite initial
tape as the size-10 witness `("01","","00000101")`.

## What is checked

- Exhaustive enumeration of the 55 valid tail/center length splits and
  all 2,048 bit strings: 112,640 descriptions. All 89,583 halters stop by
  generation 1,099; all other 23,057 are certified nonhalting.
- The prelude merges shifted equal rows using both periodic tails; a merge
  to a size-11 representative at generation 22 cannot increase its halt
  time. A bounded simulation alone is never used to certify nonhalting.
- The nonhalting checks include exact translated recurrences, 348
  finite-window invariants with 6,771,538 audited local transitions,
  and five symbolic growing-word certificates.
- The last case becomes four recurring pieces on a shared periodic
  background at generation 1,680. The checker verifies every phase
  over their 1,260-generation common period. The shifts are −630, −336,
  −140, 0, so the separating regions can only widen. In those regions
  the pieces agree on the periodic background, including all possible
  halt-word windows crossing the cuts.

## Why the finite checks cover the infinite tape

After generation `t`, only coordinates in `[-t, |C|+t)` can differ
from the respective periodic tail evolutions. The finite simulations keep
enough extra cells to test all phases of either tail and all windows
crossing the central region. A shifted equality compares the common finite
region and enough of both periodic tails to imply equality everywhere.
Since the rule is translation invariant, that equality transfers the
nonhalting result.

A finite-window invariant admits all actual length-`K` windows at
entry and none containing the halt word. The verifier enumerates each
length-`K+2` input whose three overlapping length-`K` windows are all
admitted, evaluates the cell-wise local rule, and checks that the output
is admitted at the next phase. Thus the exclusion persists by induction.
The growing-word checks instead establish a periodic recurrence for the
entire family, with one additional copy of the repeated word per period.
