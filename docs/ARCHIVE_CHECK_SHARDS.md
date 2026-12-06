# Smaller kernel batches for an existing Rule 110 archive

This tool only changes unbuilt generated `Check*.lean` modules and their
build plan. Pause the build first and pass its actual compiled output root.
The original page theorem statements and imported Check module names do not
change. Every block is checked by Lean with `decide +kernel`; the original
theorem then proves that the verified block ranges cover the page. A failed
block prevents the original theorem from compiling.

## Pilot: size 10, Check0132

Run in a copy of the active proof stage, or after pausing and snapshotting it.
Keep the same source and output roots on each command:

```sh
python3 tools/shard_archive_checks.py --root "$SOURCE" --output "$OLEAN" \
  --size 10 --target Check0132 --chunk 16 --plan-only
python3 tools/shard_archive_checks.py --root "$SOURCE" --output "$OLEAN" \
  --size 10 --target Check0132 --chunk 16

python3 tools/build_archive_lean.py --root "$SOURCE" --output "$OLEAN" \
  --size 10 --lean "$LEAN" --jobs 1 --target PageBlock00132_000
python3 tools/build_archive_lean.py --root "$SOURCE" --output "$OLEAN" \
  --size 10 --lean "$LEAN" --jobs 1 --target Check0132 --receipt size10-check132.json
```

The first pilot module checks the first sixteen nodes of page 132. The
wrapper depends on 32 block modules covering original pages 132–135.
If necessary, try `--chunk 8` on a fresh copy. At most one pilot process
should run until its memory peak is known. Each process still imports
`GraphData`, so splitting reduces the size of the kernel computation,
not fixed import memory. No real size-10 peak or successful kernel check
is claimed by the dry-run alone.

Repeat `--target` to select more Check modules. If omitted, all ordinary
unbuilt Check modules are selected. Already checked modules (an existing
`.olean` in the supplied build root) and already split modules are skipped.
Generation does not modify any existing `.olean`. Do not regenerate the
whole archive after splitting if you want to keep those source changes.

## Kernel smoke test

From the repository root:

```sh
python3 tests/smoke_block_checks.py --lean "$LEAN" --compiled-core "$CORE_OLEANS" \
  --driver tools/build_archive_lean.py
```

This checks a 137-node graph. The original, already built, 128-node page
remains byte-identical in both source and OLEAN. An unbuilt nine-node last
page proves through 8+1 blocks. When the ninth node is invalid, Lean rejects
the one-node block; neither the original page proof nor the final graph proof
is produced.
