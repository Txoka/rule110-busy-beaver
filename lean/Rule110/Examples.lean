import Rule110.Graph
namespace Rule110.Examples

theorem local_rule_table : ∀ a b c : Bool,
    localRule a b c = Nat.testBit 110 ((if a then 4 else 0)+(if b then 2 else 0)+(if c then 1 else 0)) := by decide +kernel

theorem halt_word_literal : H = ("01101001101000".toList.map (fun c => decide (c='1'))) := by decide +kernel

def zero : Configuration := ⟨#[false],⟨0,0⟩,#[false]⟩
def ones : Configuration := ⟨#[true],⟨0,0⟩,#[true]⟩
def haltWord : Configuration := ⟨#[false],⟨14,encodeBits H⟩,#[false]⟩
example : safeCheck haltWord = false := by decide +kernel
example : stepCheck zero ones 0 = false := by decide +kernel
example : safeCheck ⟨#[],⟨0,0⟩,#[false]⟩ = false := by decide +kernel

noncomputable def demo : Graph := Graph.ofPages #[#[⟨zero,0,0,none,0⟩,⟨ones,0,0,none,0⟩]] 2
noncomputable def verifiedDemo : VerifiedGraph := { toGraph := demo, valid := by decide +kernel }
theorem zero_never_halts : Nonhalting zero.tape := by
  have h := graph_nonhalting demo verifiedDemo.valid ⟨0,by decide +kernel⟩ (by decide +kernel)
  have he : (demo.node 0).state=zero := by decide +kernel
  rw [he] at h
  exact h

theorem ones_never_halts : Nonhalting ones.tape := by
  have h := graph_nonhalting demo verifiedDemo.valid ⟨1,by decide +kernel⟩ (by decide +kernel)
  have he : (demo.node 1).state=ones := by decide +kernel
  rw [he] at h
  exact h
end Rule110.Examples
