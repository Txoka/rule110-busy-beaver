import Rule110.SeparatedPieces
open Rule110 Rule110.SeparatedPieces
set_option maxHeartbeats 0
set_option maxRecDepth 1000000
namespace Rule110.GeneratedSeparated.Five12Case5.Piece0
def piece : Piece := ⟨4,(-2),(fun i => (#[⟨#[false,false,true,true,false,true,true,true],⟨0,0⟩,#[true,true,false,false,false,true,false,false,true,true,false,true,true,true]⟩,⟨#[true,false,true,true,true,true,true,false],⟨0,0⟩,#[false,false,true,false,false,true,true,false,true,true,true,true,true,false]⟩,⟨#[true,true,true,true,false,false,false,true],⟨0,0⟩,#[false,false,true,true,false,true,true,true,true,true,false,false,false,true]⟩,⟨#[false,false,true,false,false,true,true,false],⟨0,0⟩,#[true,true,true,true,true,false,false,false,true,false,false,true,true,false]⟩] : Array Configuration).getD i default),(fun i => (#[0,(-1),(-2),(-1)] : Array Int).getD i 0)⟩
theorem widths (r : Nat) (hr : r < 4) :
    (piece.config r).left.size = 8 ∧ (piece.config r).right.size = 14 := by
  have cases : r = 0 ∨ r = 1 ∨ r = 2 ∨ r = 3 := by omega
  rcases cases with rfl | rfl | rfl | rfl
  all_goals decide +kernel
theorem phaseSafe (r : Nat) (hr : r < piece.period) : Safe (piece.phaseTape r) := by
  change r < 4 at hr
  have cases : r = 0 ∨ r = 1 ∨ r = 2 ∨ r = 3 := by omega
  rcases cases with rfl | rfl | rfl | rfl
  all_goals exact safe_phase_of_check piece _ (by decide +kernel)
theorem beforeWrap (r : Nat) (hr : r+1<piece.period) :
    step (piece.phaseTape r) = piece.phaseTape (r+1) := by
  change r+1 < 4 at hr
  have cases : r = 0 ∨ r = 1 ∨ r = 2 := by omega
  rcases cases with rfl | rfl | rfl
  all_goals exact phase_edge_zero piece _ _ (by decide +kernel)
theorem checked : piece.PhasesChecked :=
  ⟨by decide, phaseSafe, beforeWrap, phase_edge_sound piece _ _ _ (by decide +kernel)⟩
theorem good : SafeEvolution piece.stream := piece.checked_stream checked
end Rule110.GeneratedSeparated.Five12Case5.Piece0
