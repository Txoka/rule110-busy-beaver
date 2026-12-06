# Release checklist

## Claims

- [x] The [README](../README.md) separates exact Lean theorems, whole-census computational certificates, and finite observations or open cases.
- [ ] Have an independent reviewer replay the numerical results from a clean checkout pinned to the intended release commit. Retain the toolchain version, theorem names, axiom report, and source/hash checks needed to reproduce each claim.
- [x] Match the manuscript abstract and status table to the README: Lean-exact through size 9, computationally exact at sizes 10–12.
- [ ] Match the announcement to that status table and audit cited prior work before making a priority claim.
- [ ] Do not label sizes 10–12 exact in Lean until each full archive theorem builds and its literal type and axioms are checked. The standalone lower-bound witnesses and nonhalting checks do not imply the exact endpoint.
- [ ] Keep the ZFC construction conditional unless the entire logical reduction has been verified; a finite compilation or checked quotient does not settle that claim.

## Distribution

- [ ] Confirm the [license](../LICENSE.md) explicitly covers the files being released. Existing grants are scoped; in particular, confirm terms for `search/rule110.c`, the JavaScript and shell replay tools, the archived machine input, and code distributed under `research/` (including the size-9 proof bundle), or leave material without confirmed terms out of the release.
- [ ] Review the release file list, remove or leave out private drafts, and confirm any third-party attribution and redistribution terms.
- [ ] Select the release commit and citation metadata. Do not treat the date of a historical build as a public release announcement.
- [ ] Publish or contact the community only after the release scope is confirmed.
