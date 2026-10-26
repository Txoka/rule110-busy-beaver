# Reduced bound: 261,029,312,438

Under the same consistency assumption and published proof dependencies as
[the first derivation](derivation.md), the new upper bound is

    7 <= first ZFC-unprovable BB_110 size <= 261,029,312,438.

This is 6.3183 times smaller than 1,649,266,676,210 (an 84.17% reduction).
It is still a conservative bit-size bound, not a claim of the minimal witness
or a fully expanded compiled description.

## 1. An exact reduction of the tag system

Start with Cook's deletion-4 tag system for the pinned K215 machine.
Syntactic reachability from the initial eight symbols removes 170 symbols,
leaving 3,270. This is safe because every symbol appearing in a reachable
production is included in the closure.

Find a production congruence h: symbols x and y may be merged if their
replacement strings become identical under h. Refinement stabilizes at
2,304 classes. The resulting rules have 15,701 output symbols in total,
and exactly 2,303 rules are nonempty.

The exported certificate verifies, for every reachable original symbol x,

    h(P(x)) = Q(h(x)).

Here h acts independently on each symbol of a string. It preserves string
length, concatenation, and deletion of four symbols. Thus every original
step maps to precisely one quotient step; a direct induction proves that
the entire trajectory, tape length, and use of empty productions are
preserved. The quotient does not change the machine's halting behavior.
The initial tag tape remains eight symbols.

On a nonhalting source computation every processed tag production is
nonempty. That property also survives the quotient. In the one-hot cyclic
encoding, each full cycle of 4q appendants processes a nonempty production.
This supplies Cook's condition for a periodic left supply pattern.

## 2. Phase alignment using unused rules

Pad to q=2,310 tag symbols. Of the six extra symbols, give one the production
consisting of four copies of class 0; the other five have empty productions.
No extra symbol occurs in the initial tape or any production output.
Consequently none can ever be processed. These rules alter the geometry of
the cyclic program without altering the computation. All encoded appendant
lengths remain multiples of six, as required by Cook's construction.

The final tag/cyclic census is:

| Quantity | Value |
|---|---:|
| Padded alphabet q | 2,310 |
| Total tag output symbols S | 15,705 |
| Nonempty appendants a | 2,304 |
| Empty appendants e=4q-a | 6,936 |
| Left spacing v=(80q-4)S+60a+43e | 2,902,657,668 |

The right program contains I=(q+1)S-a=36,291,951 I-blocks,
J=(q-1)S=36,262,845 J-blocks, a copies each of K and H, and e copies of L.

Direct extraction from Cook's PDF gives seam shifts modulo 30:

    I:22, J:16, K:0, H:8, L:1.

Their sum for one whole program is

    22*I + 16*J + 8*a + e = 0 (mod 30).

Thus a single program copy closes the seam. Thirty copies are unnecessary.
Moving the first K to the end preserves this sum. The conclusion holds for
every incoming phase, not just a specially chosen starting phase.

`verify_seams.py` independently extracts the seam tips and checks all 9*9*30
standard block-pair/phase combinations against the Rule 110 local table.
The source PDF's time direction is upwards and its black pixels encode 1;
the check explicitly uses those conventions. The next block's phase is
set by the preceding block's right seam.

## 3. Numerical bound

Use the same checked maximum row widths as in the first derivation.
The left word still uses three repetitions; the right word now uses one.

| Part | Upper bound in bits |
|---|---:|
| L: 3*[28*(v+36)+4*35] | 243,823,247,556 |
| C: 146+378*(8q-8)+348*8+44*(8q-1)+374 | 7,798,796 |
| R: 222*I+252*J+574*a+273*e | 17,198,266,086 |
| Total | **261,029,312,438** |

As before, if the actual compiler output is shorter than this bound, taking
extra bits of the right tail into the center pads the description to this
exact size without changing the infinite tape. The existing consistency
argument therefore proves unprovability of the true BB_110 value at this
size (and every larger size), assuming consistency of ZFC and the stated
compiler/source-machine correctness results.

## Reproduction and boundaries

Run, in order:

    python3 verify_seams.py
    python3 reduce_bound.py
    python3 verify_reduction.py

Only the first needs Pillow and Poppler. The other two use the standard
library. `reduced_tag.json` contains the actual quotient rules, dummy rules,
initial tape, and original-to-quotient map. `verify_reduction.py` checks this
certificate without importing or rerunning the minimization algorithm.

The reduction and seam checks were run successfully. The inherited K215
proof-assistant builds and a formalization of Cook's complete compiler were
not run here; this remains an ordinary mathematical size proof relying on
those published results, not a new end-to-end proof-assistant theorem.

The left supply now accounts for 93.4% of the bound. Orders-of-magnitude
further gains will likely require a smaller tag/proof-search program or a
better encoding, rather than merely removing phase overcounting.
