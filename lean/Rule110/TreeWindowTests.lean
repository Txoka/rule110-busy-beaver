import Rule110.TreeWindow

namespace Rule110.TreeWindowTests
open Rule110.WindowCertificate Rule110.TreeWindow

def zeroRows : BTable := fun p b =>
  if p=0 ∧ b=0 then Tree.node 0 Tree.none Tree.none else Tree.none

theorem zeroChecked : TreeChecked zeroRows 14 1 := by
  intro p hp b _
  have ep : p=0 := by omega
  subst p
  by_cases eb : b=0
  · subst b
    decide +kernel
  · simp [treeBucketCheck,zeroRows,eb,Tree.keys]

def zeros : Configuration := ⟨#[false],⟨0,0⟩,#[false]⟩

theorem zeros_nonhalting : Nonhalting zeros.tape :=
  tree_nonhalting zeroChecked (by decide) (by decide : 0<1)
    (treeEntry_sound (by decide +kernel : treeEntryCheck zeroRows 14 0 zeros = true))

def unsafeRows : BTable := fun _ b =>
  if b=bucket (encodeBits H) then Tree.node (encodeBits H) Tree.none Tree.none else Tree.none

theorem rejects_explicit_halt : treeBucketCheck unsafeRows 14 1 0 (bucket (encodeBits H)) = false := by decide +kernel
#print axioms zeros_nonhalting
end Rule110.TreeWindowTests
