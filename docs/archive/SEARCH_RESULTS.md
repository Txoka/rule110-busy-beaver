# Proof attempt through size 10: outcome

> Historical research note. For current results and proof status, see the [repository README](../../README.md).
>
> Legacy file names below refer to the layout at the time of this note.

## Cyclic tags: complete

For N=|W|+k+sum|P_i|, variable finite W, the exact values at N=1,...,10 are:

    0, 1, 2, 4, 6, 9, 12, 16, 36, 717.

All 86,526 descriptions through size 10 have checked halting/nonhalting
certificates. No cutoff is used to declare nonhalting. See TAG_PROOFS.md,
verify_tag.py, and tag_verified.json.

| N | Halt | Nonhalt | Exact BB |
|---|---:|---:|---:|
| 7 | 1,741 | 318 | 12 |
| 8 | 5,286 | 1,019 | 16 |
| 9 | 15,998 | 3,173 | 36 |
| 10 | 48,362 | 9,663 | 717 |

Witnesses (W; cyclic appendants):

- N=7: (111;000), also (1111;00).
- N=8: (1111;000).
- N=9: (11;110,1,empty).
- N=10: (1;1011,00,empty).

The same checked census restricted to W=1 gives the established community
size convention through size 9, including the candidate exact results
BBCT(8)=28 and BBCT(9)=717. Their halting champions were already known; the
potential new contribution is nonhalting proofs for all remaining cases.
The public repository's one size-8 and 17 size-9 holdouts are all covered.
Public priority remains to be checked with the community.

## Rule 110: partial

Values through N=7 remain exact. The new attempts do not establish exact
values at N=8,9,10:

| N | Halt proved | Nonhalt proved | Still unresolved | BB lower bound |
|---|---:|---:|---:|---:|
| 8 | 6,294 | 865 | 9 | 737 |
| 9 | 15,644 | 2,557 | 231 | 1,098 |
| 10 | 37,770 | 7,291 | 1,019 | 1,099 |

All remaining cases were simulated to generation 53,000 with no halt word.
That is a search bound, not an upper bound or a proof of nonhalting.
The retained unresolved sets and search results are ca_deep_all_N.json.

The new nonhalting method is a symbolic growing-word certificate. It proves
identities for all k>=0 in the infinite family

    left_period^infinity U V^k W right_period^infinity.

At each step, matching endpoint bits allow the repeated block to evolve
independently; fixed defects on both sides prevent trimming from consuming
an unknown number of copies. After a finite period, an extra block has been
inserted. A finite word commutation identity aligns the insertion positions.
Checking all halt-word windows requires only finitely many copy counts.
This is an induction over an explicitly verified family, rather than an
extrapolation from its apparent growth.

verify_ca.py uses truth-table bit masks rather than the search engine's
Boolean expression, exact shrinking dependency cones for the original
machines, and a separate symbolic-template implementation. It checked all
reported halts and recurrence/growth certificates at sizes 8--10. Its
results are in ca_verified.json. The deeper 53,000-step searches themselves
were not separately rerun by that checker.

The independent-checker terminology means a second implementation written
in this chat, not an external reviewer or a proof-assistant formalization.

## ZFC lower thresholds

With these finite proofs, the first true value unprovable in ZFC is at least
11 for our variable-input cyclic tags, and at least 8 for our Rule 110
version. Under the previously stated correctness/consistency assumptions,
the prior upper-size bounds remain 36,202,752 and 261,029,312,438 respectively.
These are not exact independence thresholds.
