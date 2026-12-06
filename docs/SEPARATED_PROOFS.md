# Separated traveling pieces in Lean

The saved size-11 final case `(10000100, 0, 01)` is formalized by
`Rule110.GeneratedSeparated.Complete11.nonhalting`. This is a theorem for
one description, not an exact size-11 Busy Beaver theorem.

```sh
cd lean
lake build Rule110.GeneratedSeparated.Complete11
```

The complete proof has two parts:

1. `Prefix11` checks the halt-free 1,680-step prefix and the exact
   normalized entry configuration, up to translation.
2. `Size11` proves that entry is a splice of four safe traveling pieces.
   Each piece's phase table checks all one-step transitions and the exact
   translation across its period. In a shared periodic background, the
   tapes agree on a halo about the moving cut. Lean proves that both the
   radius-one update and all windows for the 14-cell halt word respect the
   splice. The finite checks cover one joint cycle at each seam, and an
   ordered-velocity lemma extends the separation to every future cycle.

The generator is outside the proof trust base. To regenerate the
checked phase and seam modules from the archived computational plan,
run from the repository root:

```sh
python3 tools/generate_separated_lean.py \
  research/computational-frontier/rule110-size12-replay/rule110-size11-replay/window-replay.mjs
(cd lean && lake build Rule110.GeneratedSeparated.Complete11)
```

The generator accepts a JSON plan or array and composes any number of
pieces (at least two). Use `--complete` to also generate the halt-free
prefix and original-machine nonhalting theorem. A successful Lean build,
not generation, verifies an exported certificate. In particular, a plan
may fail Lean's checks if its proposed halos are too narrow.

## Size-12 example

The first archived size-12 plan, `(00000011, "", 0100)`, is also
kernel-checked, from its original initial configuration through the safe
600-step prefix and the perpetual four-piece continuation. Run
`(cd lean && lake build Rule110.GeneratedSeparated.Complete12Case0)`.
The theorem is `Rule110.GeneratedSeparated.Complete12Case0.nonhalting`.

The entry modules can be regenerated with:

```sh
python3 tools/generate_separated_lean.py \
  research/computational-frontier/rule110-size12-replay/pieces.json \
  --index 0 --module Rule110.GeneratedSeparated.Test12case0
```

## Generate all archived size-12 certificates

```sh
python3 tools/generate_separated_lean.py \
  research/computational-frontier/rule110-size12-replay/pieces.json \
  --module Rule110.GeneratedSeparated.Auto12 --all --complete
(cd lean && lake build Rule110.GeneratedSeparated.Auto12.Case0003.Complete)
```

This produces full source for all 16 cases, including both five-piece
plans. It does not claim that all 16 exports were kernel-built. Omit
`--all` and use `--index` to generate one case instead. For a plan
without prefix metadata, supply `--machine LEFT CENTER RIGHT` and
`--entry-time N` along with `--complete`.

Both five-piece plans also have checked original-machine theorems, for
archive indices 3 and 5:

```sh
(cd lean && lake build Rule110.GeneratedSeparated.Five12Full3 Rule110.GeneratedSeparated.Five12Full5)
```
