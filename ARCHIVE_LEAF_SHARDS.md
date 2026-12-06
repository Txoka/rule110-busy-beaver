# Shard the exhaustive archive’s nonhalting proof layer

For a generated conditional Rule 110 archive and its complete nonhalting
manifest, the standard closure command emits one `Exact.lean` file. The
optional manifest sharder instead emits many independent checks, so a failed
or interrupted check does not discard the other leaf proofs.

From the repository root, using the Lean version pinned in `lean/lean-toolchain`:

```sh
python3 tools/shard_archive_leaves.py --root lean --size 9 \
  --manifest /path/to/size9-leaf-manifest.json --chunk 128
```

The archive's `BuildPlan.json` and `External.json` must already exist.
The manifest is in the same format as `generate_archive_lean.py --close-only`.
The sharder changes only the `Exact` layer and the build plan. If
`Exact.lean` already exists, add `--replace` to replace that layer
explicitly without rebuilding the generated graph, lookup or coverage
sources. `--chunk` sets the positive maximum number of leaves per part
(default: 128).

The certificate modules referenced by the manifest must be built and
available in Lean's library path before building the leaf layer. For
example, after building those certificate imports and the shared archive
dependency, compile a named leaf part or resume the final theorem with:

```sh
python3 tools/build_archive_lean.py --root lean --output lean/.lake/build/lib/lean \
  --size 9 --jobs 1 --target LeafPart0000 --receipt runs/size9-leaf-part.json
python3 tools/build_archive_lean.py --root lean --output lean/.lake/build/lib/lean \
  --size 9 --jobs 1 --target Exact --receipt runs/size9-archive.json
```

Use the pinned Lean executable on PATH or pass it to the build driver with
`--lean`. The normal `lake build Rule110.GeneratedArchive.Size9.Exact`
workflow can also build transitive imports.

Each `LeafPart` checks that an array of typed nonhalting proofs matches
the corresponding slice of the archive's required machine descriptions.
The `Leaves` module proves those ranges cover every required index. Only
the final `Exact` theorem combines those checked leaves with the checked
conditional census. The generator and intermediate shard receipts are not
evidence of an exact theorem.
