# Exhaustive raw census input for sizes 10–12

The original size-10 inputs are already versioned as
`data/size_10.json` and `data/ca_growth_10.json`. Use a normal checkout
rather than the GitHub file preview, which may omit large files.
The raw file records 37,770 halters, 3,433 direct recurrences and 4,877
cutoff cases; the second file contains growing-word certificates for
3,858 of those cutoff cases. The remaining 1,019 use the separate
[computational frontier replay](../research/computational-frontier/README.md).

The later replays use a quotient census to avoid simulating every raw
description separately. Expand those censuses to the archive-generator
format, with an independent packed implementation:

```sh
python3 tools/export_quotient_archive.py --out-dir runs/quotient
python3 tools/generate_census_proof.py --size 10 --coverage-only
python3 tools/generate_census_proof.py --size 11 --coverage-only --archive runs/quotient/size_11.json
python3 tools/generate_archive_lean.py --size 12 --archive runs/quotient/size_12.json --max-nodes 1500000
```

| Size | Raw descriptions | Halts | Recurrences | Unresolved in this input | Max observed |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 10 | 46,080 | 37,770 | 3,433 | 4,877 | 1,099 |
| 11 | 112,640 | 89,583 | 8,170 | 14,887 | 1,099 |
| 12 | 270,336 | 210,581 | 3,895 | 55,860 | 1,694 |

Each linked row records a target machine and the source and target
generation of equality up to translation. `kind: unresolved` includes
convergences to archived representatives whose Lean proofs are not part
of this input. It does not mean those descriptions are unresolved in
the computational replay. A bounded simulation alone is never labelled
as nonhalting. A halt transferred through a link uses the actual first
halt time, adjusted by the difference in generations.

The archive generator can ignore the discovery-only links: it independently
reconstructs the direct graph for every reported halt and recurrence.
The generated theorem is conditional until the kernel has checked the
exhaustive graph and every external nonhalting lemma. The current direct
graphs have 164,866, 367,628 and 833,837 nodes, respectively. No new
unconditional Lean result is claimed here.
