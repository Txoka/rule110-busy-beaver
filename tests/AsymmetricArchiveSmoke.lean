import Rule110.AsymmetricArchive
namespace Rule110.AsymmetricArchiveSmoke
open Rule110.Archive Rule110.WindowCertificate
set_option maxHeartbeats 0

def fastBlockCheck (g : Graph) (page offset count : Nat) : Bool :=
  (List.range count).all (fun j => fastNodeCheck g (128 * page + offset + j))

-- Actual source node at original graph index 8998; original target 25766.
def from0 : Configuration := ⟨#[false,false,false,false,true],⟨0,0⟩,#[false,true,false,false,false,false,false]⟩
def to0 : Configuration := ⟨#[false,false,false,true,true],⟨0,0⟩,#[true,true,false,false,false,false,false]⟩
def mini0 : Graph := ⟨(fun i => if i = 0 then ⟨from0,1,0,(some 101),0⟩ else ⟨to0,0,0,(some 100),0⟩),2⟩
theorem width0 : asymHi from0 to0 0 - asymLo from0 to0 0 = 14 := by decide +kernel
theorem fast0 : fastBlockCheck mini0 0 0 1 = true :=
  asymBlock_implies_legacy mini0 0 0 1 (by decide +kernel)
theorem wrongShift0 : asymEdgeCheck from0 to0 1 = false := by decide +kernel
#print axioms fast0

-- Actual source node at original graph index 9005; original target 13389.
def from1 : Configuration := ⟨#[false,false,false,false,true,false],⟨0,0⟩,#[true,false,false,false,false,false]⟩
def to1 : Configuration := ⟨#[false,false,false,false,true,true],⟨0,0⟩,#[true,true,false,false,false,false]⟩
def mini1 : Graph := ⟨(fun i => if i = 0 then ⟨from1,1,1,none,0⟩ else ⟨to1,0,0,none,0⟩),2⟩
theorem width1 : asymHi from1 to1 1 - asymLo from1 to1 1 = 14 := by decide +kernel
theorem fast1 : fastBlockCheck mini1 0 0 1 = true :=
  asymBlock_implies_legacy mini1 0 0 1 (by decide +kernel)
theorem wrongShift1 : asymEdgeCheck from1 to1 2 = false := by decide +kernel
#print axioms fast1

end Rule110.AsymmetricArchiveSmoke
