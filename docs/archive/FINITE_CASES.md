# Exact BB_110(5) and BB_110(6)

> Historical research note. For current results and proof status, see the [repository README](../../README.md).
>
> Legacy file names below refer to the layout at the time of this note.

With generation 0 equal to the initial tape, and first occurrence of
`H=01101001101000` anywhere as the halt condition:

**BB_110(5)=451 and BB_110(6)=453.**

These are computer-assisted exhaustive proofs, checked by two separate
implementations using different tape representations. No simulation cutoff
is used to declare nonhalting.

## Enumeration and results

There are binomial(N,2) * 2^N raw machines of exact size N. Descriptions that
encode the same tape are deliberately counted separately.

| N | Machines | Halt | Reach all zeros | Reach period-two interface | BB_110(N) |
|---|---:|---:|---:|---:|---:|
| 2 | 4 | 2 | 2 | 0 | 53 |
| 3 | 24 | 18 | 6 | 0 | 54 |
| 4 | 96 | 81 | 15 | 0 | 222 |
| 5 | 320 | 270 | 32 | 18 | **451** |
| 6 | 960 | 837 | 59 | 64 | **453** |

For N=0,1 no machine satisfies the definition; the value 0 requires the
stated empty-class convention.

All maximizing size-5 descriptions are:

- `(0, epsilon, 0001)`
- `(0, epsilon, 0010)`
- `(0, epsilon, 0100)`
- `(0, epsilon, 1000)`

Both maximizing size-6 descriptions are:

- `(0, 1, 0010)`
- `(10, epsilon, 0111)`

The previously proposed `(1, epsilon, 0011)` first halts at 265, but does not
maximize size 5.

Taking the center to occupy coordinates 0 through |C|-1, the witness
`(0,epsilon,0001)` first contains H at time 451, starting at coordinate -121.
Both size-6 witnesses first contain H at time 453, starting at -126.

## Nonhalting certificates

Define A_b to have `(1101)` repeated to the left of coordinate b and all
zeros from b onward, with the repeated word aligned to end at b-1.
Define B_b in the same way using `(1110)`.

The Rule 110 local table gives the exact infinite-tape identities

    F(A_b) = B_(b+1)
    F(B_b) = A_(b-1).

Consequently F^2(A_b)=A_b and F^2(B_b)=B_b. Neither phase contains H.
This last assertion is a finite check: check one full period of starts in
each far field and the 13 possible starts crossing the interface. The
all-zero tape is fixed and also excludes H.

Every enumerated nonhalting machine reaches one of these configurations
within 37 steps. Every preceding generation is checked to exclude H.
Thus the 50 size-5 and 123 size-6 nonhalters are proved nonhalting, rather
than merely observed for a long time. Individual entry times, phases and
absolute interface coordinates are in `nonhalting_certificates.csv`.

## Why the infinite-tape checks are exact

The first implementation, `bb110.py`, represents the entire tape by two
periodic tails and a finite center. A radius-one update extends the finite
center by one cell at each end and independently updates the periodic
tails. Cells agreeing with a tail can be absorbed back into that tail.
An occurrence test checks the finite center, both interfaces and all
periodic-tail phases. A repeated representation proves recurrence up to
translation; translation preserves occurrence of H.

The independent verifier, `verify_bb110.py`, does not import the first
implementation. It uses an integer to store an explicitly indexed finite
interval and applies the equivalent Boolean rule

    next = (center OR right) AND NOT(left AND center AND right).

For an inspection horizon T it starts with coordinates
`[-2T-24, 2T+|C|+24)` and discards both outer cells after each update.
Every retained cell is therefore exact by the radius-one dependency cone.
At every inspected time the retained interval contains the entire affected
region `[-t,|C|+t)` plus more than 14 cells of each periodic far field.

Each original tail has spatial period at most 5 for N<=6. A uniform local
rule preserves that period (or reduces it), and H has none of the periods
1 through 5. Thus an occurrence cannot be missed in the omitted far fields.

For nonhalting certificates, the verifier compares the exact retained row
against all zeros or A_b/B_b at the listed entry time. Its retained far-field
margins are at least 24 cells; this exceeds lcm(4,p) for each p<=5. Agreement
there proves equality of the infinite periodic extensions. It also checks
the two interface update identities and exclusion of H directly.

Every halting machine is checked at every generation through its claimed
first occurrence. All descriptions of sizes 2 through 6 are covered.
This establishes both the lower and upper bounds, giving the exact maxima.

## Reproduction

Python 3, standard library only. From any working directory, run the two
saved scripts by their absolute paths, in this order:

    python3 /path/to/bb110.py --limit 500
    python3 /path/to/verify_bb110.py

The first writes `results.json` next to the scripts; the second verifies it
and writes `verified_summary.json` and `nonhalting_certificates.csv` there.
