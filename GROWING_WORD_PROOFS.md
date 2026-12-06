# Kernel-checked growing-word certificates

This is the Lean version of the computational growing-word check. It proves
nonhalting for the **infinite tape**, not just for a prefix or window cutoff.

For one certified phase, pick a cut inside the repeated word. Inserting a
copy just to the left of the cut commutes with the Rule 110 step if the
two pairs of cells at the new seam agree. If the overlap also covers the
14-cell halt-word test, the insertion cannot create a new halt across the
cut. Lean proves both statements for any number of copies. It checks the
concrete seams, their shifts, the lack of halts in each phase, and the
return to the starting tape with one extra copy. Induction over the
checked period then proves nonhalting. A packed finite prefix links the
original description to the pumping family. Neither Python's verdict nor
its simulation is an assumption in the Lean theorem.

## Replay the generated Lean certs

Use the toolchain pinned in `lean/lean-toolchain`. From the repository root:

```sh
python3 tools/export_growing_word_lean.py --size 8 --index 30 --early
python3 tools/export_growing_word_lean.py --size 9 --index 120 --early
python3 tools/export_growing_word_lean.py --size 11 --all --early
cd lean
lake build Rule110.GeneratedGrowing.Size8Case0030 Rule110.GeneratedGrowing.Size9Case0120 \
  Rule110.GeneratedGrowing.Size11Case0000 Rule110.GeneratedGrowing.Size11Case0001 \
  Rule110.GeneratedGrowing.Size11Case0002 Rule110.GeneratedGrowing.Size11Case0003 \
  Rule110.GeneratedGrowing.Size11Case0004
```

These modules conclude `Nonhalting program.tape` for their actual initial
descriptions. For example, size-11 `0010 / 110 / 0001` enters a family
after 40 generations that adds a 20-cell copy every 21 generations.

Pass `--all` instead of `--index` to generate every archived growing-word
candidate, or use `--size 10` with its existing growth archive in a full
checkout. Candidate generation is not a Lean build. The exporter checks
the archive entry and searches for a cut; the optional `--early` asks it to
look for a shorter prefix, whose own steps and seams Lean still checks.
It fails rather than asserting a theorem if it cannot represent the case.

This only covers growing-word certificates. It does not convert the
separated-component certificates used by the later sizes or establish an
exhaustive Lean upper bound by itself.
