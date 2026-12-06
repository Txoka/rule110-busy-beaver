# Generate and verify a census theorem by size

From the repository root, use the Lean toolchain in `lean/lean-toolchain`:

```sh
python3 tools/generate_census_proof.py --size 8 --build --receipt /tmp/rule110-size8.json
```

This one command proposes the finite graph, the exact nonhalting leaves
and the entire raw-description coverage table, generates the exact-value
goal, and asks Lean to check it. Omit `--build` to emit source without a
proof receipt. A receipt with `kernel_checked: true` only follows a
successful build. `--archive-jobs 2` selects the bounded archive builder
instead of an unrestricted Lake build.

The census soundness proof is independent of size. Sizes 8–12 have
adapters for the retained computational archives. Sizes 11 and 12 can
reconstruct their raw quotients. The later sizes also need earlier
nonhalting proofs, and their full kernel builds are **not verified**.
See [LATER_CENSUS_LEAVES.md](LATER_CENSUS_LEAVES.md) for what was built.

For a different complete census of the same format, use:

```sh
python3 tools/generate_census_proof.py --size N --archive census.json \
  --bound B --manifest nonhalting.json --build
```

Omit the manifest only if there are no external leaves. A manifest entry
points to a Lean theorem for the exact initial description. See
[`ARCHIVE_CENSUS.md`](ARCHIVE_CENSUS.md) for the formats. Use
`--coverage-only` to deliberately generate the conditional statement
when some leaves are missing. It is not an exact result. Use
`--close-only --manifest …` to reuse an already generated archive.

One proof of enumeration suffices for arbitrary N. A new complete census
still needs its own checked witnesses and coverage data; generating those
files does not change which exact values have actually built.
