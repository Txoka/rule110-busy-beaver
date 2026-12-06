import Rule110.WindowCertificate

namespace Rule110.WindowCertificate

def alignLo (s t : Configuration) (d : Int) : Int := min 0 (-d) - comparisonPeriod s t
def alignHi (s t : Configuration) (d : Int) : Int :=
  max (s.center.size : Int) ((t.center.size : Int)-d) + comparisonPeriod s t

def alignmentCheck (s t : Configuration) (d : Int) : Bool :=
  decide s.Valid && decide t.Valid && intervalCheck (alignLo s t d) (alignHi s t d)
    (fun i => decide (s.tape i = t.tape (i+d)))

theorem alignment_sound (s t : Configuration) (d : Int) (h : alignmentCheck s t d = true) :
    ShiftEq s.tape t.tape := by
  simp only [alignmentCheck,Bool.and_eq_true] at h
  have hs : s.Valid := of_decide_eq_true h.1.1
  have ht : t.Valid := of_decide_eq_true h.1.2
  let p := comparisonPeriod s t
  have hp : 0<(p:Int) := by
    have := Nat.mul_pos (Nat.mul_pos (Nat.mul_pos hs.1 hs.2) ht.1) ht.2
    exact_mod_cast this
  have sl : s.left.size∣p := ⟨s.right.size*t.left.size*t.right.size,by simp [p,comparisonPeriod,Nat.mul_assoc]⟩
  have sr : s.right.size∣p := ⟨s.left.size*t.left.size*t.right.size,by simp [p,comparisonPeriod,Nat.mul_left_comm,Nat.mul_comm]⟩
  have tl : t.left.size∣p := ⟨s.left.size*s.right.size*t.right.size,by simp [p,comparisonPeriod,Nat.mul_left_comm,Nat.mul_comm]⟩
  have tr : t.right.size∣p := ⟨s.left.size*s.right.size*t.left.size,by simp [p,comparisonPeriod,Nat.mul_comm]⟩
  let a : Int := min 0 (-d)
  let b : Int := max (s.center.size : Int) ((t.center.size:Int)-d)
  have ha : a≤0 ∧ a≤(-d) := by omega
  have hb : (s.center.size:Int)≤b ∧ (t.center.size:Int)-d≤b := by omega
  have fl : LeftPeriodic s.tape p a := by
    intro i hi
    exact tape_left s p sl i (by omega)
  have fr : RightPeriodic s.tape p b := by
    intro i hi
    exact tape_right s p sr i (by omega)
  have gl : LeftPeriodic (shift t.tape d) p a := by
    intro i hi
    exact shift_left t.tape p 0 d (tape_left t p tl) i (by omega)
  have gr : RightPeriodic (shift t.tape d) p b := by
    intro i hi
    exact shift_right t.tape p t.center.size d (tape_right t p tr) i (by omega)
  refine ⟨d, ?_⟩
  apply finite_ext s.tape (shift t.tape d) p a b hp (by omega) fl gl fr gr
  intro i hi hj
  exact of_decide_eq_true (intervalCheck_sound _ _ _ h.2 i hi hj)

theorem aligned_nonhalting {s u v w : Configuration} {ns nt : Nat}
    (source : (∀ i<ns, Safe (run i s.tape)) ∧ ShiftEq (run ns s.tape) v.tape)
    (target : ShiftEq (run nt u.tape) w.tape)
    (alignment : ShiftEq v.tape w.tape) (h : Nonhalting u.tape) :
    Nonhalting s.tape := by
  apply extend_nonhalting source
  intro i hi
  have hres := run_respects (alignment.trans target.symm) i
  have hw := (contains_respects hres).mp hi
  rw [← run_add] at hw
  exact h (nt+i) hw

end Rule110.WindowCertificate
