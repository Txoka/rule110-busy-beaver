import Rule110.GeneratedSeparated.Test12case0.Piece0
import Rule110.GeneratedSeparated.Test12case0.Piece1
open Rule110 Rule110.SeparatedPieces
set_option maxHeartbeats 0
set_option maxRecDepth 1000000
namespace Rule110.GeneratedSeparated.Test12case0.Seam0
abbrev a : Piece := Rule110.GeneratedSeparated.Test12case0.Piece0.piece
abbrev b : Piece := Rule110.GeneratedSeparated.Test12case0.Piece1.piece
def cut (n : Nat) : Int := 102 + a.cutShift n
def periodWord : Array Bool := #[true,false,false,false,true,false,false,true,true,false,true,true,true,true]
theorem divA (n : Nat) : (a.config (n%a.period)).right.size∣periodWord.size := by
  change (Rule110.GeneratedSeparated.Test12case0.Piece0.piece.config (n%4)).right.size∣periodWord.size
  rw [(Rule110.GeneratedSeparated.Test12case0.Piece0.widths _ (Nat.mod_lt n (by decide))).2]
  decide
theorem divB (n : Nat) : (b.config (n%b.period)).left.size∣periodWord.size := by
  change (Rule110.GeneratedSeparated.Test12case0.Piece1.piece.config (n%36)).left.size∣periodWord.size
  rw [(Rule110.GeneratedSeparated.Test12case0.Piece1.widths _ (Nat.mod_lt n (by decide))).1]
  decide
private theorem check0 : geometryCheck a b 102 14 0 30 = true := by decide +kernel
private theorem check30 : geometryCheck a b 102 14 30 6 = true := by decide +kernel
private theorem cycleGeometry (i : Nat) (hi : i<36) :
    a.rightBound i ≤ 102+a.cutShift i-14 ∧ 102+a.cutShift i+14<b.leftBound i := by
  by_cases h0 : i<30
  · exact geometryCheck_sound a b _ _ _ _ check0 i (by omega) h0
  exact geometryCheck_sound a b _ _ _ _ check30 i (by omega) hi
theorem geometry (n : Nat) : a.rightBound n ≤ cut n-14 ∧ cut n+14<b.leftBound n :=
  geometry_from_one_cycle a b 9 1 36 102 14 (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) cycleGeometry n
theorem movement (n : Nat) : cut n-14+1 ≤ cut (n+1) ∧ cut (n+1) ≤ cut n+14-1 :=
  a.cut_move (by decide) 102 14 (by decide) (by decide) (by decide) n
theorem halo (n : Nat) : Halo (a.stream n) (b.stream n) (cut n) 14 := by
  exact halo_of_background a b Rule110.GeneratedSeparated.Test12case0.Piece0.good Rule110.GeneratedSeparated.Test12case0.Piece1.good
    (fun i => periodicWord periodWord (i-102)) periodWord.size (by decide)
    (periodic_background periodWord 102) (a.rightBound 0) (b.leftBound 0)
    (background_right a periodWord 102 (by decide) (divA 0) (by decide +kernel))
    (background_left b periodWord 102 (by decide) (divB 0) (by decide +kernel))
    divA divB n (cut n) _ (geometry n).1 (geometry n).2
end Rule110.GeneratedSeparated.Test12case0.Seam0
