import Rule110.Cone

namespace Rule110.ConeWitnesses

open Rule110.Cone

set_option maxRecDepth 1000000
set_option maxHeartbeats 0

def witness11 : Machine := ⟨[false,true], [false], [false,false,false,false,true,false,true,false]⟩
theorem checked11 : machineConeCheck witness11 1099 (-121) = true := by decide +kernel
theorem lower_11 : ∃ m : Machine, m.Valid ∧ m.size = 11 ∧ HaltsAt m.tape 1099 :=
  ⟨witness11, by decide, by decide, machineConeCheck_sound witness11 1099 (-121) checked11⟩

def witness12 : Machine := ⟨[false,true,true,false,false,true,false,true,false,true,false], [], [true]⟩
theorem checked12 : machineConeCheck witness12 1694 (-222) = true := by decide +kernel
theorem lower_12 : ∃ m : Machine, m.Valid ∧ m.size = 12 ∧ HaltsAt m.tape 1694 :=
  ⟨witness12, by decide, by decide, machineConeCheck_sound witness12 1694 (-222) checked12⟩

#print axioms lower_11
#print axioms lower_12

end Rule110.ConeWitnesses
