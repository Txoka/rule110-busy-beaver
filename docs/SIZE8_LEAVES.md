# Rule 110 size-8 nonhalting census leaves

From the repository root:

```sh
python3 tools/export_growing_word_lean.py --size 8 --all --early \
  --cone-prefix --merge-depth 60 --merge-pack
python3 tools/generate_window_lean.py --unified-size8 --bucket-batch 12 --prefix-batch 56
python3 tools/emit_size8_leaf_manifest.py --out /tmp/size8-leaf-manifest.json
(cd lean && lake build Rule110.GeneratedGrowing.Size8Links Rule110.GeneratedWindows.Union8.Verified)
```

The growth exporter finds exact whole-tape mergers (up to translation)
between the archived descriptions. This reduces 247 separate growing-word
checks to 13 independent pumping proofs and 234 finite prefix links.
Each emitted alias still proves nonhalting for its original description,
and the kernel checks both sides of the link. No equality is assumed
because Python found it.

The window exporter aligns the phases of the archived three tables by
overlap and takes their union. It checks all 46,322 windows and each of the
nine original entry tapes. A union of closed tables is not assumed to be
closed. Lean checks the entire proposed union. Balanced membership trees
reduce kernel work; their correctness only uses exact positive membership,
not a promise that the exporter sorted the data.

A successful build verifies these 256 nonhalting leaves. The manifest does
not by itself verify the rest of the 7,168-description census or prove an
exact value. The separate archive checker must validate that coverage and
the census must import the actual checked leaves.
