import Rule110.GeneratedSeparated.Five12Case5.Seam0
import Rule110.GeneratedSeparated.Five12Case5.Seam1
import Rule110.GeneratedSeparated.Five12Case5.Seam2
import Rule110.GeneratedSeparated.Five12Case5.Seam3
open Rule110 Rule110.SeparatedPieces
set_option maxHeartbeats 0
set_option maxRecDepth 1000000
namespace Rule110.GeneratedSeparated.Five12Case5
def entry : Configuration := ⟨#[false,false,true,true,false,true,true,true],⟨696,80629410259231910827649474437965217460830633264345235987823182121809632684888174292371532423135341778101111153751394891209404776327080265353985955244444980895502678677946774998038705380475013750417610580228899⟩,#[false,true,true,true]⟩
abbrev piece0 := Rule110.GeneratedSeparated.Five12Case5.Piece0.piece
abbrev piece1 := Rule110.GeneratedSeparated.Five12Case5.Piece1.piece
abbrev piece2 := Rule110.GeneratedSeparated.Five12Case5.Piece2.piece
abbrev piece3 := Rule110.GeneratedSeparated.Five12Case5.Piece3.piece
abbrev piece4 := Rule110.GeneratedSeparated.Five12Case5.Piece4.piece
def joined0 (t : Nat) : Tape := splice (piece0.stream t) (piece1.stream t) (Rule110.GeneratedSeparated.Five12Case5.Seam0.cut t)
def joined1 (t : Nat) : Tape := splice (joined0 t) (piece2.stream t) (Rule110.GeneratedSeparated.Five12Case5.Seam1.cut t)
def joined2 (t : Nat) : Tape := splice (joined1 t) (piece3.stream t) (Rule110.GeneratedSeparated.Five12Case5.Seam2.cut t)
def joined3 (t : Nat) : Tape := splice (joined2 t) (piece4.stream t) (Rule110.GeneratedSeparated.Five12Case5.Seam3.cut t)
def glued : Nat → Tape := joined3
theorem glued_checked : SafeEvolution glued := by
  have hj0 : SafeEvolution joined0 := SafeEvolution.splice Rule110.GeneratedSeparated.Five12Case5.Piece0.good Rule110.GeneratedSeparated.Five12Case5.Piece1.good (by decide : (14:Int)≤14) Rule110.GeneratedSeparated.Five12Case5.Seam0.movement Rule110.GeneratedSeparated.Five12Case5.Seam0.halo
  have hj1 : SafeEvolution joined1 := by
    apply SafeEvolution.splice hj0 Rule110.GeneratedSeparated.Five12Case5.Piece2.good (by decide : (14:Int)≤14) Rule110.GeneratedSeparated.Five12Case5.Seam1.movement
    intro t
    exact splice_halo_next _ _ _ _ _ _ (cuts_ordered piece1 _ _ _ t (by decide : (0:Int)≤14) (Rule110.GeneratedSeparated.Five12Case5.Seam0.geometry t).2 (Rule110.GeneratedSeparated.Five12Case5.Seam1.geometry t).1) (Rule110.GeneratedSeparated.Five12Case5.Seam1.halo t)
  have hj2 : SafeEvolution joined2 := by
    apply SafeEvolution.splice hj1 Rule110.GeneratedSeparated.Five12Case5.Piece3.good (by decide : (14:Int)≤14) Rule110.GeneratedSeparated.Five12Case5.Seam2.movement
    intro t
    exact splice_halo_next _ _ _ _ _ _ (cuts_ordered piece2 _ _ _ t (by decide : (0:Int)≤14) (Rule110.GeneratedSeparated.Five12Case5.Seam1.geometry t).2 (Rule110.GeneratedSeparated.Five12Case5.Seam2.geometry t).1) (Rule110.GeneratedSeparated.Five12Case5.Seam2.halo t)
  have hj3 : SafeEvolution joined3 := by
    apply SafeEvolution.splice hj2 Rule110.GeneratedSeparated.Five12Case5.Piece4.good (by decide : (14:Int)≤14) Rule110.GeneratedSeparated.Five12Case5.Seam3.movement
    intro t
    exact splice_halo_next _ _ _ _ _ _ (cuts_ordered piece3 _ _ _ t (by decide : (0:Int)≤14) (Rule110.GeneratedSeparated.Five12Case5.Seam2.geometry t).2 (Rule110.GeneratedSeparated.Five12Case5.Seam3.geometry t).1) (Rule110.GeneratedSeparated.Five12Case5.Seam3.halo t)
  exact hj3
theorem entry_eq : glued 0 = entry.tape := by
  apply finiteExtPacked (glued 0) entry.tape 8 0 696 (by decide) (by decide)
  · unfold glued joined3 joined2 joined1 joined0
    apply splice_left_periodic _ _ _ _ _ (by decide) (by decide)
    apply splice_left_periodic _ _ _ _ _ (by decide) (by decide)
    apply splice_left_periodic _ _ _ _ _ (by decide) (by decide)
    apply splice_left_periodic _ _ _ _ _ (by decide) (by decide)
    exact left_shrink _ _ _ _ (by decide) (piece0.left_periodic _ _ (by decide))
  · exact left_shrink _ _ _ _ (by decide) (tape_left entry _ (by decide))
  · unfold glued joined3
    apply splice_right_periodic _ _ _ _ _ (by decide) (by decide)
    exact right_shrink _ _ _ _ (by decide) (piece4.right_periodic _ _ (by decide))
  · exact right_shrink _ _ _ _ (by decide) (tape_right entry _ (by decide))
  · decide +kernel
theorem entry_nonhalting : Nonhalting entry.tape := entry_eq ▸ glued_checked.nonhalting
#print axioms entry_nonhalting
end Rule110.GeneratedSeparated.Five12Case5
