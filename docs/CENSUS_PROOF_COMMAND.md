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
nonhalting proofs, and the full exact-value builds for sizes 10–12 are **not verified**. The size-8 and size-9 exact theorems passed. See the [size-8 receipt](../research/lean-size8/README.md) and [size-9 receipt and checked source](../research/lean-size9/README.md).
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

## Resume a long kernel replay

Once the graph and external leaf modules have been generated, the
bounded driver can resume existing checks without regenerating the proof
source. Run it from the Lean project, so that `lean` resolves the pinned
toolchain:

```sh
cd lean
python3 ../tools/build_archive_lean.py --root . --output .lake/build/lib/lean \
  --size 8 --jobs 1 --receipt /tmp/rule110-size8-build.json
```

Compile the external leaf imports first. Use `--target Check0052` to
diagnose a graph check, or `--shard 1/8` to run a slice of the graph and
coverage checks. Run the default target afterwards; a passing slice is
not an exact theorem. Start with one job on a memory-limited machine.

The archive generator uses balanced indexed graph lookups rather than
repeatedly reducing large array literals. The original small-census
sources keep their array layout via `Graph.ofPages`; both layouts use
the same soundness theorems. Neither uses native evaluation as an axiom.
