# Rule 110 size 12: computational exact-value replay

**BB₁₁₀(12) = 1,694.** The nonempty binary periods `L` and `R` repeat
outward from the possibly empty center `C`, and size is `|L|+|C|+|R|`.
The halt condition is the first occurrence of `01101001101000` anywhere
on that tape, including at generation zero. This is not a Lean theorem.

Use Git, Node.js 24 (tested on 24.22.3), and a checkout of
`Txoka/rule110-busy-beaver` at commit
`df6a6813a68d89aee0996c169bc4bc4d6dccacb4`.

```sh
sh replay.sh /path/to/rule110-busy-beaver
```

The bundle replays the earlier nonhalting proofs and verifies that the
size-12 scripts use only certified dependency cases. It then enumerates
all 4,096 words and 66 legal left, center and right splits. Of 270,336
descriptions, 210,581 halt and 59,755 never halt. The maximizing witness
`("01100101010","","1")` first hits at generation 1,694, at coordinate
−222 when the right tail starts at zero.

The upper bound uses exact shifted equalities, recurrences, 471
finite-window invariants with 8,120,350 audited local transitions,
and 16 separated-piece proofs. Finite simulation alone never certifies
nonhalting. In the last case the tape at generation 5,000 splits into
four recurring components inside three periodic overlap regions. The
first region widens by 586 cells in every common period of 840
generations. The second keeps its width, the third widens, and the
checked overlaps keep all components apart indefinitely. Every phase
checks that the components agree near the cuts and cannot hide a halt
word there.
