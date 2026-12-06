# Related work and attribution

- **Radó, 1962.** [On non-computable functions](https://doi.org/10.1002/j.1538-7305.1962.tb00480.x) introduced the classical Busy Beaver setting. This artifact varies the description of the initial configuration for one fixed local rule, rather than varying Turing-machine transition tables.
- **Cook, 2004.** [Universality in Elementary Cellular Automata](https://www.complex-systems.com/abstracts/v15_i01_a01/) establishes Rule 110's computational universality by simulating cyclic tag systems.
- **Cook, 2009.** [A Concrete View of Rule 110 Computation](https://arxiv.org/abs/0906.3248) makes the repeating-left, finite-middle, repeating-right compiler explicit.
- **Neary and Woods, 2006.** [P-completeness of Cellular Automaton Rule 110](https://mural.maynoothuniversity.ie/id/eprint/15737/) establishes a polynomial-time simulation and the complexity of Rule 110 prediction.
- **Companion artifact.** [Cyclic-tag Busy Beaver](https://github.com/Txoka/cyclic-tag-busy-beaver) enumerates another size convention, with a different halting condition and time unit. Its numerical results do not transfer by the fact of simulation alone.

The numerical claims in this artifact are scoped to the exact encoding and first-hit convention in the [README](../README.md). These references establish context and attribution. They do not establish priority for this census or imply that the two Busy Beaver variants agree at any given size.

See the [manuscript](../manuscript/main.tex) and [ZFC construction notes](../zfc/README.md) for attribution and limits of the conditional bound.
