import Rule110.GeneratedSeparated.Size11.Piece1
import Rule110.GeneratedSeparated.Size11.Piece2
open Rule110 Rule110.SeparatedPieces
set_option maxHeartbeats 0
set_option maxRecDepth 1000000
namespace Rule110.GeneratedSeparated.Size11.Seam1
abbrev a : Piece := Rule110.GeneratedSeparated.Size11.Piece1.piece
abbrev b : Piece := Rule110.GeneratedSeparated.Size11.Piece2.piece
def cut (n : Nat) : Int := 510 + a.cutShift n
def periodWord : Array Bool := #[true,false,false,true,true,false,true,true,true,true,true,false,false,false]
theorem divA (n : Nat) : (a.config (n%a.period)).right.size∣periodWord.size := by
  change (Rule110.GeneratedSeparated.Size11.Piece1.piece.config (n%30)).right.size∣periodWord.size
  rw [(Rule110.GeneratedSeparated.Size11.Piece1.widths _ (Nat.mod_lt n (by decide))).2]
  decide
theorem divB (n : Nat) : (b.config (n%b.period)).left.size∣periodWord.size := by
  change (Rule110.GeneratedSeparated.Size11.Piece2.piece.config (n%36)).left.size∣periodWord.size
  rw [(Rule110.GeneratedSeparated.Size11.Piece2.widths _ (Nat.mod_lt n (by decide))).1]
  decide
private theorem check0 : geometryCheck a b 510 14 0 30 = true := by decide +kernel
private theorem check30 : geometryCheck a b 510 14 30 30 = true := by decide +kernel
private theorem check60 : geometryCheck a b 510 14 60 30 = true := by decide +kernel
private theorem check90 : geometryCheck a b 510 14 90 30 = true := by decide +kernel
private theorem check120 : geometryCheck a b 510 14 120 30 = true := by decide +kernel
private theorem check150 : geometryCheck a b 510 14 150 30 = true := by decide +kernel
private theorem cycleGeometry (i : Nat) (hi : i<180) :
    a.rightBound i ≤ 510+a.cutShift i-14 ∧ 510+a.cutShift i+14<b.leftBound i := by
  by_cases h0 : i<30
  · exact geometryCheck_sound a b _ _ _ _ check0 i (by omega) h0
  by_cases h30 : i<60
  · exact geometryCheck_sound a b _ _ _ _ check30 i (by omega) h30
  by_cases h60 : i<90
  · exact geometryCheck_sound a b _ _ _ _ check60 i (by omega) h60
  by_cases h90 : i<120
  · exact geometryCheck_sound a b _ _ _ _ check90 i (by omega) h90
  by_cases h120 : i<150
  · exact geometryCheck_sound a b _ _ _ _ check120 i (by omega) h120
  exact geometryCheck_sound a b _ _ _ _ check150 i (by omega) hi
theorem geometry (n : Nat) : a.rightBound n ≤ cut n-14 ∧ cut n+14<b.leftBound n :=
  geometry_from_one_cycle a b 6 5 180 510 14 (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) cycleGeometry n
theorem movement (n : Nat) : cut n-14+1 ≤ cut (n+1) ∧ cut (n+1) ≤ cut n+14-1 :=
  a.cut_move (by decide) 510 14 (by decide) (by decide) (by decide) n
theorem halo (n : Nat) : Halo (a.stream n) (b.stream n) (cut n) 14 := by
  exact halo_of_background a b Rule110.GeneratedSeparated.Size11.Piece1.good Rule110.GeneratedSeparated.Size11.Piece2.good
    (fun i => periodicWord periodWord (i-510)) periodWord.size (by decide)
    (periodic_background periodWord 510) (a.rightBound 0) (b.leftBound 0)
    (background_right a periodWord 510 (by decide) (divA 0) (by decide +kernel))
    (background_left b periodWord 510 (by decide) (divB 0) (by decide +kernel))
    divA divB n (cut n) _ (geometry n).1 (geometry n).2
end Rule110.GeneratedSeparated.Size11.Seam1
