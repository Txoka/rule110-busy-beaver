import Rule110.GeneratedSeparated.Five12Case3.Piece2
import Rule110.GeneratedSeparated.Five12Case3.Piece3
open Rule110 Rule110.SeparatedPieces
set_option maxHeartbeats 0
set_option maxRecDepth 1000000
namespace Rule110.GeneratedSeparated.Five12Case3.Seam2
abbrev a : Piece := Rule110.GeneratedSeparated.Five12Case3.Piece2.piece
abbrev b : Piece := Rule110.GeneratedSeparated.Five12Case3.Piece3.piece
def cut (n : Nat) : Int := 426 + a.cutShift n
def periodWord : Array Bool := #[false,true,true,false,true,true,true,true,true,false,false,false,true,false]
theorem divA (n : Nat) : (a.config (n%a.period)).right.size∣periodWord.size := by
  change (Rule110.GeneratedSeparated.Five12Case3.Piece2.piece.config (n%7)).right.size∣periodWord.size
  rw [(Rule110.GeneratedSeparated.Five12Case3.Piece2.widths _ (Nat.mod_lt n (by decide))).2]
  decide
theorem divB (n : Nat) : (b.config (n%b.period)).left.size∣periodWord.size := by
  change (Rule110.GeneratedSeparated.Five12Case3.Piece3.piece.config (n%3)).left.size∣periodWord.size
  rw [(Rule110.GeneratedSeparated.Five12Case3.Piece3.widths _ (Nat.mod_lt n (by decide))).1]
  decide
private theorem check0 : geometryCheck a b 426 14 0 21 = true := by decide +kernel
private theorem cycleGeometry (i : Nat) (hi : i<21) :
    a.rightBound i ≤ 426+a.cutShift i-14 ∧ 426+a.cutShift i+14<b.leftBound i := by
  exact geometryCheck_sound a b _ _ _ _ check0 i (by omega) hi
theorem geometry (n : Nat) : a.rightBound n ≤ cut n-14 ∧ cut n+14<b.leftBound n :=
  geometry_from_one_cycle a b 3 7 21 426 14 (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) cycleGeometry n
theorem movement (n : Nat) : cut n-14+1 ≤ cut (n+1) ∧ cut (n+1) ≤ cut n+14-1 :=
  a.cut_move (by decide) 426 14 (by decide) (by decide) (by decide) n
theorem halo (n : Nat) : Halo (a.stream n) (b.stream n) (cut n) 14 := by
  exact halo_of_background a b Rule110.GeneratedSeparated.Five12Case3.Piece2.good Rule110.GeneratedSeparated.Five12Case3.Piece3.good
    (fun i => periodicWord periodWord (i-426)) periodWord.size (by decide)
    (periodic_background periodWord 426) (a.rightBound 0) (b.leftBound 0)
    (background_right a periodWord 426 (by decide) (divA 0) (by decide +kernel))
    (background_left b periodWord 426 (by decide) (divB 0) (by decide +kernel))
    divA divB n (cut n) _ (geometry n).1 (geometry n).2
end Rule110.GeneratedSeparated.Five12Case3.Seam2
