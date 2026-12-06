# Rule 110: closing the size-10 frontier

Under the repository's fixed-Rule-110 convention, the initial tape is
`...LLLCRRR...`; the two periodic tails are nonempty, size is the total
bit length of `(L,C,R)`, and a run halts at the first occurrence of
`01101001101000`, including at time zero.

**BB110(10) = 1,099 computationally, conditional on the repository's
previously checked census being replayed or accepted.** The new replay
independently checks the 1,099-step witness and proves nonhalting for
every one of the 1,019 previously unresolved size-10 descriptions.
It is not a Lean theorem and makes no priority claim.

Run `sh replay.sh /path/to/rule110-busy-beaver` with Node and Git.
The archived files match private main at df6a6813a68d89aee0996c169bc4bc4d6dccacb4.
The replay does not edit the checkout. The previous census verifier,
`python3 search/verify_ca.py` from the checkout, checks the other 45,061
size-10 descriptions (37,770 halters; 7,291 nonhalters); its recorded
verification is in `data/ca_verified.json`. That separate command writes
a local verification receipt, so run it in a disposable checkout if preserving
the receipt byte-for-byte matters.

The new replay checks 836 links to smaller proved seeds, 973 shifted
whole-tape equalities within size 10, and finite-window invariants for the
remaining unanchored components. Every link checks a halt-free prefix and all
cells up to a common period on each tail; equality beyond the finite light
cone follows by periodicity. Each new table is checked against all local
Rule 110 updates admitted by three overlapping windows and its actual
entry configuration. Closure and absence of the halt word give
nonhalting by induction, independently of any search cutoff.
