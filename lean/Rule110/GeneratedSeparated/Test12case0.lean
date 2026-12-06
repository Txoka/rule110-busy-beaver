import Rule110.GeneratedSeparated.Test12case0.Seam0
import Rule110.GeneratedSeparated.Test12case0.Seam1
import Rule110.GeneratedSeparated.Test12case0.Seam2
open Rule110 Rule110.SeparatedPieces
set_option maxHeartbeats 0
set_option maxRecDepth 1000000
namespace Rule110.GeneratedSeparated.Test12case0
def entry : Configuration := ⟨#[false,false,true,false,false,true,true,false],⟨700,4461306741867463216939117037332563499226147321017396128775475379853508715373126901255532962313196089226571955823511953511779183229254377392944096169593595201185835224500294301445466832404635352298097591099840799⟩,#[true,true,true,false]⟩
abbrev a := Rule110.GeneratedSeparated.Test12case0.Piece0.piece
abbrev b := Rule110.GeneratedSeparated.Test12case0.Piece1.piece
abbrev c := Rule110.GeneratedSeparated.Test12case0.Piece2.piece
abbrev d := Rule110.GeneratedSeparated.Test12case0.Piece3.piece
def u (n : Nat) : Tape := splice (a.stream n) (b.stream n) (Rule110.GeneratedSeparated.Test12case0.Seam0.cut n)
def v (n : Nat) : Tape := splice (u n) (c.stream n) (Rule110.GeneratedSeparated.Test12case0.Seam1.cut n)
def glued (n : Nat) : Tape := splice (v n) (d.stream n) (Rule110.GeneratedSeparated.Test12case0.Seam2.cut n)
theorem glued_checked : SafeEvolution glued := by
  have hu : SafeEvolution u := SafeEvolution.splice Rule110.GeneratedSeparated.Test12case0.Piece0.good Rule110.GeneratedSeparated.Test12case0.Piece1.good (by decide : (14:Int)≤14) Rule110.GeneratedSeparated.Test12case0.Seam0.movement Rule110.GeneratedSeparated.Test12case0.Seam0.halo
  have hv : SafeEvolution v := by
    apply SafeEvolution.splice hu Rule110.GeneratedSeparated.Test12case0.Piece2.good (by decide : (14:Int)≤14) Rule110.GeneratedSeparated.Test12case0.Seam1.movement
    intro n
    exact splice_halo_next _ _ _ _ _ _ (cuts_ordered b _ _ _ n (by decide : (0:Int)≤14) (Rule110.GeneratedSeparated.Test12case0.Seam0.geometry n).2 (Rule110.GeneratedSeparated.Test12case0.Seam1.geometry n).1) (Rule110.GeneratedSeparated.Test12case0.Seam1.halo n)
  apply SafeEvolution.splice hv Rule110.GeneratedSeparated.Test12case0.Piece3.good (by decide : (14:Int)≤14) Rule110.GeneratedSeparated.Test12case0.Seam2.movement
  intro n
  exact splice_halo_next _ _ _ _ _ _ (cuts_ordered c _ _ _ n (by decide : (0:Int)≤14) (Rule110.GeneratedSeparated.Test12case0.Seam1.geometry n).2 (Rule110.GeneratedSeparated.Test12case0.Seam2.geometry n).1) (Rule110.GeneratedSeparated.Test12case0.Seam2.halo n)
theorem entry_eq : glued 0 = entry.tape := by
  apply finiteExtPacked (glued 0) entry.tape 8 0 704 (by decide) (by decide)
  · unfold glued v u
    apply splice_left_periodic _ _ _ _ _ (by decide) (by decide)
    apply splice_left_periodic _ _ _ _ _ (by decide) (by decide)
    apply splice_left_periodic _ _ _ _ _ (by decide) (by decide)
    exact left_shrink _ _ _ _ (by decide) (a.left_periodic _ _ (by decide))
  · exact left_shrink _ _ _ _ (by decide) (tape_left entry _ (by decide))
  · unfold glued
    apply splice_right_periodic _ _ _ _ _ (by decide) (by decide)
    exact right_shrink _ _ _ _ (by decide) (d.right_periodic _ _ (by decide))
  · exact right_shrink _ _ _ _ (by decide) (tape_right entry _ (by decide))
  · decide +kernel
theorem entry_nonhalting : Nonhalting entry.tape := entry_eq ▸ glued_checked.nonhalting
#print axioms entry_nonhalting
end Rule110.GeneratedSeparated.Test12case0
