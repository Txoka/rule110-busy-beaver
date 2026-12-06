# Rule 110 computational frontier: sizes 10–12

Under this repository's fixed-rule, periodic-tail convention,
**BB₁₁₀(10) = 1,099**, **BB₁₁₀(11) = 1,099**, and
**BB₁₁₀(12) = 1,694**. These are computational certificate checks, not
Lean exact-value theorems. See the [repository model](../../README.md)
for the size and halting conventions.

From the repository root, with Git, Node.js 24 and Python 3:

```sh
sh research/computational-frontier/replay.sh
```

This first verifies the archived finite halters, cycle certificates and
growing-word certificates using the existing Python checker, in a
temporary copy so its receipt does not change the checkout. The Node
scripts then replay the finite-window bounds at sizes 8–9, all 1,019
previously open size-10 cases, and the complete size-11 and size-12
censuses. Expect several minutes or more, depending on hardware.

- [Size 10: closing the archived frontier](rule110-size12-replay/rule110-size11-replay/rule110-size10-replay/README.md)
- [Size 11: full census and invariant checks](rule110-size12-replay/rule110-size11-replay/README.md)
- [Size 12: full census and separated-piece checks](rule110-size12-replay/README.md)

The per-size directories contain the replay sources and certificate
inputs exactly once. New sweep and link outputs are regenerated in
temporary directories. The archived checkout reference in the per-size
READMEs identifies the original data blobs; the top-level command uses
the matching data in the current checkout. No search timeout establishes
nonhalting. No upstream review or priority is claimed.
