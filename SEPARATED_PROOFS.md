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

The generator also accepts a JSON plan or a JSON array with `--index`
(currently four-component plans). It checks an entry decomposition, not
an arbitrary earlier prefix; connect each prefix separately. It may
refuse plans where its symmetric halo cannot be established. A
successful Lean build, not generation, verifies an exported certificate.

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
