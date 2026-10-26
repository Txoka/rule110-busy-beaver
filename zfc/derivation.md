# A numerical ZFC-unprovability bound for BB_110

Assuming ZFC is consistent, the first size whose true BB_110 value is
unprovable in ZFC is at most

**1,649,266,676,210**.

Together with the finite exhaustive proofs through size 6, this gives

    7 <= first unprovable size <= 1,649,266,676,210.

This is a conservative compilation-size bound. It is not the exact threshold
or the measured length of fully expanded compiled strings. The construction
is specified by Cook's algorithm applied to the pinned machine below; its
trillion-bit output need not be expanded to prove this size bound.

## Inputs and proof dependencies

1. The [K215 machine](https://github.com/VladimirReshetnikov/ProveIt/blob/c9dc79323429112c698100f3226a6e4d56c8b782/Computability/BusyBeaver/Research/ZFC/candidate-k215/README.md),
   with [verification records](https://github.com/VladimirReshetnikov/ProveIt/blob/c9dc79323429112c698100f3226a6e4d56c8b782/Computability/BusyBeaver/Research/ZFC/k225-formal/verification/k215/README.md).
   It starts on a blank binary tape and halts iff ZFC has a finite refutation.
   Its 215 working states include initialization. The separate halt is 215.
   The downloaded table's SHA-256 matches the published value:
   `fdbcef0825886035c3091c8537a69535bc96f9e265f0ae45863543d40ae70090`.
   The source reports completed Lean and Rocq checks. Those proof-assistant
   builds were not rerun here. Its ordinary proof explicitly states the
   equivalence as provable in ZFC; the supplied formal endpoints are external
   theorems, not a derivation encoded in ZFC's own proof syntax.
2. [Matthew Cook, A Concrete View of Rule 110 Computation (2009), section 1](https://arxiv.org/pdf/0906.3248).
   We rely on his compiler correctness theorem, including exact detection by
   H = 01101001101000. No new proof-assistant verification of Cook's compiler
   is claimed here.
3. The standard consistency assumption and second incompleteness theorem.

The calculation below and its implementation are new work in this chat.
They are an ordinary computer-assisted size proof using those dependencies.

## Tag and cyclic-tag census

Use Cook's section 1.2 construction with t=2, s=t+2=4, and m=215.
The transition that enters the separate halt is treated as an immediate
halt action. This changes the final TM step but preserves whether it halts;
it does not require a 216th working state.

The tag alphabet has 4m+3ms = 3,440 symbols, padded to q=3,444, a multiple of
six. The generated tag rules have a total of S=22,867 output symbols.
Exactly a=3,437 rules have nonempty output.

The initial tag tape is H_start^4 L_start^4: eight symbols. We put H_start
first in the tag alphabet, as in Cook's ordering, so the first cyclic
appendant is nonempty, as required by his central G block.

Each tag symbol is encoded as q cyclic-tag bits containing one Y. Thus:

| Quantity | Value |
|---|---:|
| Cyclic appendants, 4q | 13,776 |
| Nonempty appendants, a | 3,437 |
| Empty appendants, e=4q-a | 10,339 |
| Ys across appendants, S | 22,867 |
| Ns across appendants, (q-1)S | 78,731,081 |
| Initial cyclic tape length, 8q | 27,552 |

The complete tag right-hand sides are generated as lists of symbol tuples by
`bound.py`; their census is also checked against a separate scalar formula.

## Bit-width certificate

The original PDF embeds Cook's figures 1 and 2 as twelve pixel-exact rasters,
with one pixel per CA cell. Black and white pixels encode bits, gray is
outside the block, and the marked initial-time line is a distinct gray.
`extract_block_bounds.py` extracts them and checks their three- or thirty-row
periodicity. Taking the largest occupied row of each block gives:

| Block | A | B | C | D | E | F | G | H | I | J | K | L |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Bits per row, at most | 28 | 35 | 146 | 44 | 378 | 348 | 374 | 236 | 222 | 252 | 338 | 273 |

The bound on C deliberately takes its largest row, rather than just the
marked initial row, so it also overcounts. The other bounds cover every
seam phase.

Cook's left spacing parameter is

    v = 76*S + 80*(q-1)*S + 60*a + 43*e
      = 6,300,875,169.

Its block word is A^v B A^13 B A^11 B A^12 B. Three repetitions close the
left seam phase. Therefore

    |L| <= 3*[28*(v+36) + 4*35]
        = 529,273,517,640.

The initial cyclic tape contains eight Ys and 27,544 Ns. Each becomes F or E,
respectively, followed by D, except that the last D is replaced by G; C is
prepended. Therefore

    |C| <= 146 + 8*348 + 27544*378 + 27551*44 + 374
        = 11,627,180.

The right program word has block counts

    I: 2*S + (q-1)*S - a = 78,773,378
    J: (q-1)*S           = 78,731,081
    K: a                = 3,437
    H: a                = 3,437
    L: e                = 10,339.

These follow by replacing Y with II, N with IJ, replacing the first I of
each nonempty appendant with KH, and using L for each empty appendant.
Moving the first K to the end leaves the census unchanged. Each block seam
acts by a fixed translation on its thirty vertical phases, so thirty whole
program repetitions always close the phase. Hence

    |R| <= 30*[222*78773378 + 252*78731081
               + (338+236)*3437 + 273*10339]
        = 1,119,981,531,390.

Adding these three bounds gives 1,649,266,676,210.

## Why an upper size bound suffices

Let M be the compiled tape, of actual description size k no greater than the
bound K above. It reaches H iff ZFC is inconsistent.

For every individual finite time b, occurrence or absence of H up to b is a
finite, decidable calculation on the finite center and periodic tails.
Assuming consistency, absence through any concrete b can be proved by that
calculation. If ZFC could prove the true value BB_110(k)=b, it could conclude
that M never reaches H, proving its own consistency, a contradiction.

To reach exact size K, increase the center by K-k bits taken from the right
periodic tail, rotating the right period accordingly. This is the identical
infinite tape with a longer finite description. Thus the same argument
applies at exact size K and at every larger size. No monotonicity assumption
about arbitrary descriptions is needed.

## Reproduction

Run `python3 bound.py` in this directory (or invoke it by absolute path).
It verifies the pinned transition-table hash, generates the tag rules, checks
the independent census, and reproduces `bound.json`. Standard library only.

To independently recreate `block_bounds.json`, run
`python3 extract_block_bounds.py` first. It needs Pillow and Poppler's
`pdfimages`; the included original `cook2009.pdf` is hash-checked.

Neither script simulates proof enumeration, runs the compiled computation,
or expands its enormous periodic bitstrings. Those operations are unnecessary
for this conservative upper bound.
