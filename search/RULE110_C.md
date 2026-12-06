# Native Rule 110 runner

```sh
cc -std=c17 -O3 -Wall -Wextra -Wpedantic search/rule110.c -o rule110
./rule110 run 01100101010 '' 1 1694
./rule110 census 12 1694
./rule110 census 8 737 --rows
python3 search/test_rule110_c.py --runner ./rule110
```

`run L C R LIMIT` accepts binary words, with nonempty left and right
periods. Pass `''` for an empty center. An output row includes the
description, `status`, `steps`, and `position`. At generation zero,
`C` begins at coordinate zero and `R` begins at coordinate `|C|`.
A position denotes the start of one matching halt word in the finite
scan. It need not be a globally leftmost occurrence if a periodic
tail contains the word.

The limit is inclusive: generation zero is always checked. `halt`
reports the first generation containing `01101001101000`; `cutoff`
means only that the word did not appear through the given limit and
has a null position. Both are successful simulation outcomes. Invalid
arguments or allocation failure exit with code 2.

`census SIZE LIMIT` enumerates every raw description at that size
(0–20 accepted; sizes 0 and 1 are empty). It reports the counts of
halts and cutoffs, the largest observed first-hit time, and an
attaining witness if one was found. With `--rows`, it emits one JSON
line per description instead. High sizes and long cutoffs can take
substantial time; the description count grows exponentially with
size, and the run scans a cone that widens linearly with time.

## Method and verification

The simulator updates 64 adjacent cells at once using
`(b | c) & ~(a & b & c)`. At time `t`, the cells left of `-t` and
at or right of `|C|+t` are exactly the independent periodic-tail
evolutions. The runner retains the entire region between those cuts,
one full period on each side, and enough extra cells to test every
halt-word window crossing a cut. It evolves both tail periods to
supply packed ghost cells at the new edges. No finite-width wrapping
is applied to the center.

The test compares exact times and coordinates to a scalar truth-table
implementation, checks complete small enumerations and all 7,168
archived size-8 rows, and tests the size-10, size-11 and size-12
witnesses at the first hit and one generation before. When run at the
known halting maxima, the native censuses matched the recorded numbers
of halting descriptions at sizes 8–12:

| Size | Limit | Descriptions | Halt by limit | Cutoff |
|---:|---:|---:|---:|---:|
| 8 | 737 | 7,168 | 6,294 | 874 |
| 9 | 1,098 | 18,432 | 15,644 | 2,788 |
| 10 | 1,099 | 46,080 | 37,770 | 8,310 |
| 11 | 1,099 | 112,640 | 89,583 | 23,057 |
| 12 | 1,694 | 270,336 | 210,581 | 59,755 |

For a same-cutoff comparison on one Linux cloud run (GCC `-O3`), the
native size-8 screen took 0.29 s versus 1.95 s with the existing
Python `Search` engine; size 9 took 0.76 s versus 19.43 s. Both found the
same halt counts and maxima. The Python engine also has cycle detection;
these timings compare finite first-hit screening, not proof checking.

The runner does not check nonhalting certificates and does not
replace the [computational proof replay](../research/computational-frontier/README.md)
or the Lean artifact.
