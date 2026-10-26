import Rule110.Examples
import Rule110.EmptyCases
import Rule110.Pumping
import Rule110.ZFCBound
import Rule110.Results
#print axioms Rule110.finite_ext
#print axioms Rule110.safeCheck_sound
#print axioms Rule110.stepCheck_sound
#print axioms Rule110.graph_nonhalting
#print axioms Rule110.graph_halts
#print axioms Rule110.checkBound_sound
#print axioms Rule110.checkAll_sound
#print axioms Rule110.Results.exact_2
#print axioms Rule110.Results.exact_3
#print axioms Rule110.Results.exact_4
#print axioms Rule110.Results.exact_5
#print axioms Rule110.Results.exact_6
#print axioms Rule110.Results.exact_7
#print axioms Rule110.Results.lower_8
#print axioms Rule110.Results.lower_9
#print axioms Rule110.Results.lower_10

#print axioms Rule110.family_nonhalting
#print axioms Rule110.power_commutes
#print axioms Rule110.ZFCQuotient.hom
#print axioms Rule110.ZFCBound.padding_preserves_halting
#print axioms Rule110.ZFCBound.total_bits
#print axioms Rule110.ZFCBound.seam_closes
#print axioms Rule110.ZFCBound.size_of_part_bounds

#print axioms Rule110.admissible_size_at_least_two
#print axioms Rule110.empty_sizes_upper

example : Rule110.ExactValue 2 53 := Rule110.Results.exact_2

example : Rule110.ExactValue 3 54 := Rule110.Results.exact_3

example : Rule110.ExactValue 4 222 := Rule110.Results.exact_4

example : Rule110.ExactValue 5 451 := Rule110.Results.exact_5

example : Rule110.ExactValue 6 453 := Rule110.Results.exact_6

example : Rule110.ExactValue 7 455 := Rule110.Results.exact_7

#print axioms Rule110.Examples.local_rule_table
#print axioms Rule110.Examples.halt_word_literal
