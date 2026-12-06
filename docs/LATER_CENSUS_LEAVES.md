# Connecting the later Rule 110 censuses

The per-size command imports the retained computational witnesses and
census, emits Lean inputs, and lets the kernel check the exact coverage:

```sh
python3 tools/generate_census_proof.py --size 10
python3 tools/generate_census_proof.py --size 11
python3 tools/generate_census_proof.py --size 12
```

Add `--build` for Lean verification. These sizes can produce many thousands
of source modules. Generation is not verification. The new adapters were
tested by assembling all 4,877, 14,887, and 55,860 external leaf assignments,
respectively, and emitting the exact theorem targets. **Those full targets
have not been kernel-checked.** Use a normal checkout containing the
historical large size-10 JSON archives. Sizes 11/12 can reconstruct their
annotated raw quotients; see [QUOTIENT_ARCHIVE_INPUTS.md](QUOTIENT_ARCHIVE_INPUTS.md).

Earlier generated proof sources are reused by the next size. Use
`--earlier-manifest` to point to a compatible earlier manifest. For size
12, the full size-11 closure manifest is under
`lean/Rule110/GeneratedFrontier/Size11/manifest.json`; this includes
required intermediate certificates, not just the leaves exposed by the
size-11 exact-value theorem. The annotated quotients are discovery data.
Lean still checks their finite prefixes and exact whole-tape alignment.

## Checked examples

`FrontierLinks.lean` proves that two halt-free finite prefixes meeting
on exactly equal shifted tapes transport nonhalting in both directions.
A meeting between two different generations of the same machine proves
unconditional nonhalting by induction. The replay exporter emits 1,809
size-10, 407 size-11, and 504 size-12 archived link/recurrence theorems
before adding the larger raw quotient. The five committed sample modules
were kernel-checked, covering 80 real archive records.

```sh
python3 tools/export_frontier_links_lean.py --size 11 --resolve
python3 tools/export_spatial_windows_lean.py --size 11 --index 345
python3 tools/export_spatial_windows_lean.py --size 12 --index 95
(cd lean && lake build Rule110.GeneratedSpatial.Size11.Case0345.Verified \
  Rule110.GeneratedSpatial.Size12.Case0095.Verified)
```

The two spatial-window examples were kernel-checked, including the
finite prefix and the exact, position-dependent entry window condition.
The size-11 example checks two spatial phases, and size-12 uses one.
For a window plan the untrusted generator supplies candidate sets;
`SpatialWindow.lean` checks the local evolution, position shifts,
periodic tails, and halt-word exclusion. Use `--all --resume` to produce
the rest of the archived window modules incrementally.

The later exact-value targets still require a complete kernel build
of the graph, exhaustive lookups, witness and imported leaves. A
conditional theorem, or generation of a manifest, is not that build.
