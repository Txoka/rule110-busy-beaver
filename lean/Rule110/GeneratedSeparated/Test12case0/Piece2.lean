import Rule110.SeparatedPieces
open Rule110 Rule110.SeparatedPieces
set_option maxHeartbeats 0
set_option maxRecDepth 1000000
namespace Rule110.GeneratedSeparated.Test12case0.Piece2
def piece : Piece := ⟨7,0,(fun i => (#[⟨#[false,false,true,false,false,true,true,false,true,true,true,true,true,false],⟨4,1⟩,#[false,true,true,true,true,true,false,false,false,true,false,false,true,true]⟩,⟨#[false,false,true,true,false,true,true,true,true,true,false,false,false,true],⟨5,3⟩,#[true,true,false,false,false,true,false,false,true,true,false,true,true,true]⟩,⟨#[true,true,true,true,false,false,false,true,false,false,true,true,false,true],⟨4,12⟩,#[true,false,false,true,true,false,true,true,true,true,true,false,false,false]⟩,⟨#[false,false,true,false,false,true,true,false,true,true,true,true,true,false],⟨3,3⟩,#[true,false,true,true,true,true,true,false,false,false,true,false,false,true]⟩,⟨#[false,false,true,true,false,true,true,true,true,true,false,false,false,true],⟨2,3⟩,#[true,true,true,true,true,false,false,false,true,false,false,true,true,false]⟩,⟨#[true,true,true,true,true,false,false,false,true,false,false,true,true,false],⟨2,0⟩,#[false,false,false,true,false,false,true,true,false,true,true,true,true,true]⟩,⟨#[true,true,false,false,false,true,false,false,true,true,false,true,true,true],⟨3,0⟩,#[false,false,true,true,false,true,true,true,true,true,false,false,false,true]⟩] : Array Configuration).getD i default),(fun i => (#[301,300,302,303,302,303,302] : Array Int).getD i 0)⟩
theorem widths (r : Nat) (hr : r < 7) :
    (piece.config r).left.size = 14 ∧ (piece.config r).right.size = 14 := by
  have cases : r = 0 ∨ r = 1 ∨ r = 2 ∨ r = 3 ∨ r = 4 ∨ r = 5 ∨ r = 6 := by omega
  rcases cases with rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals decide +kernel
theorem phaseSafe (r : Nat) (hr : r < piece.period) : Safe (piece.phaseTape r) := by
  change r < 7 at hr
  have cases : r = 0 ∨ r = 1 ∨ r = 2 ∨ r = 3 ∨ r = 4 ∨ r = 5 ∨ r = 6 := by omega
  rcases cases with rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals exact safe_phase_of_check piece _ (by decide +kernel)
theorem beforeWrap (r : Nat) (hr : r+1<piece.period) :
    step (piece.phaseTape r) = piece.phaseTape (r+1) := by
  change r+1 < 7 at hr
  have cases : r = 0 ∨ r = 1 ∨ r = 2 ∨ r = 3 ∨ r = 4 ∨ r = 5 := by omega
  rcases cases with rfl | rfl | rfl | rfl | rfl | rfl
  all_goals exact phase_edge_zero piece _ _ (by decide +kernel)
theorem checked : piece.PhasesChecked :=
  ⟨by decide, phaseSafe, beforeWrap, phase_edge_sound piece _ _ _ (by decide +kernel)⟩
theorem good : SafeEvolution piece.stream := piece.checked_stream checked
end Rule110.GeneratedSeparated.Test12case0.Piece2
