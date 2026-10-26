import Rule110.Configuration
namespace Rule110

def safeCheck (s : Configuration) : Bool :=
  decide s.Valid && intervalCheck (-14-(s.left.size*s.right.size:Int))
    ((s.center.size:Int)+(s.left.size*s.right.size:Int))
    (fun i => !(matchWord s.tape i H))

theorem safeCheck_sound (s : Configuration) (h : safeCheck s = true) : Safe s.tape := by
  simp only [safeCheck,Bool.and_eq_true] at h
  have hv : s.Valid := of_decide_eq_true h.1
  let p := s.left.size*s.right.size
  have hp : 0<(p:Int) := by have := Nat.mul_pos hv.1 hv.2; omega
  have hl : s.left.size∣p := ⟨s.right.size,rfl⟩
  have hr : s.right.size∣p := ⟨s.left.size,Nat.mul_comm _ _⟩
  have fl : LeftPeriodic (fun i => matchWord s.tape i H) p (-14) := by
    intro i hi
    exact match_left s.tape p 0 (tape_left s p hl) H i (by simp [H]; omega)
  have fr : RightPeriodic (fun i => matchWord s.tape i H) p s.center.size := by
    intro i hi
    exact match_right s.tape p s.center.size (tape_right s p hr) H i hi
  have inside : ∀ i : Int, -14-(p:Int)≤i → i<(s.center.size:Int)+p → matchWord s.tape i H = false := by
    intro i hi hj
    have hh := intervalCheck_sound _ _ _ h.2 i hi hj
    cases he : matchWord s.tape i H <;> simp_all
  have hall := finite_ext (fun i => matchWord s.tape i H) (fun _ => false)
    p (-14) s.center.size hp (by omega) fl (by intro i hi; rfl) fr (by intro i hi; rfl) inside
  rintro ⟨i,hi⟩
  rw [hall i] at hi
  contradiction

theorem step_left (t : Tape) (p a : Int) (h : LeftPeriodic t p a) :
    LeftPeriodic (step t) p (a-1) := by
  intro i hi
  have h0 := h (i-1) (by omega)
  have h1 := h i (by omega)
  have h2 := h (i+1) (by omega)
  have he : i-p-1=i-1-p := by omega
  have hf : i-p+1=i+1-p := by omega
  simp only [step,he,hf,h0,h1,h2]

theorem step_right (t : Tape) (p b : Int) (h : RightPeriodic t p b) :
    RightPeriodic (step t) p (b+1) := by
  intro i hi
  have h0 := h (i-1) (by omega)
  have h1 := h i (by omega)
  have h2 := h (i+1) (by omega)
  have he : i+p-1=i-1+p := by omega
  have hf : i+p+1=i+1+p := by omega
  simp only [step,he,hf,h0,h1,h2]

theorem shift_left (t : Tape) (p a d : Int) (h : LeftPeriodic t p a) :
    LeftPeriodic (shift t d) p (a-d) := by
  intro i hi
  have he : i-p+d=i+d-p := by omega
  simp only [shift,he]
  exact h (i+d) (by omega)

theorem shift_right (t : Tape) (p b d : Int) (h : RightPeriodic t p b) :
    RightPeriodic (shift t d) p (b-d) := by
  intro i hi
  have he : i+p+d=i+d+p := by omega
  simp only [shift,he]
  exact h (i+d) (by omega)

def comparisonPeriod (s t : Configuration) : Nat := s.left.size*s.right.size*t.left.size*t.right.size
def stepLo (s t : Configuration) (d : Int) : Int := min (-1) (-d) - (comparisonPeriod s t:Int)
def stepHi (s t : Configuration) (d : Int) : Int := max ((s.center.size:Int)+1) ((t.center.size:Int)-d) + (comparisonPeriod s t:Int)
def stepCheck (s t : Configuration) (d : Int) : Bool :=
  decide s.Valid && decide t.Valid && intervalCheck (stepLo s t d) (stepHi s t d)
    (fun i => decide (step s.tape i = t.tape (i+d)))

theorem stepCheck_sound (s t : Configuration) (d : Int) (h : stepCheck s t d = true) :
    ShiftEq (step s.tape) t.tape := by
  simp only [stepCheck,Bool.and_eq_true] at h
  have hs : s.Valid := of_decide_eq_true h.1.1
  have ht : t.Valid := of_decide_eq_true h.1.2
  let p := comparisonPeriod s t
  have hp : 0<(p:Int) := by
    have := Nat.mul_pos (Nat.mul_pos (Nat.mul_pos hs.1 hs.2) ht.1) ht.2
    change 0<(comparisonPeriod s t:Int)
    unfold comparisonPeriod
    omega
  have sl : s.left.size∣p := ⟨s.right.size*t.left.size*t.right.size,by simp [p,comparisonPeriod,Nat.mul_assoc]⟩
  have sr : s.right.size∣p := ⟨s.left.size*t.left.size*t.right.size,by simp [p,comparisonPeriod,Nat.mul_left_comm,Nat.mul_comm]⟩
  have tl : t.left.size∣p := ⟨s.left.size*s.right.size*t.right.size,by simp [p,comparisonPeriod,Nat.mul_left_comm,Nat.mul_comm]⟩
  have tr : t.right.size∣p := ⟨s.left.size*s.right.size*t.left.size,by simp [p,comparisonPeriod,Nat.mul_comm]⟩
  let a : Int := min (-1) (-d)
  let b : Int := max ((s.center.size:Int)+1) ((t.center.size:Int)-d)
  have ha : a≤(-1) ∧ a≤(-d) := by omega
  have hb : (s.center.size:Int)+1≤b ∧ (t.center.size:Int)-d≤b := by omega
  have fl : LeftPeriodic (step s.tape) p a := by
    intro i hi
    exact step_left s.tape p 0 (tape_left s p sl) i (by omega)
  have fr : RightPeriodic (step s.tape) p b := by
    intro i hi
    exact step_right s.tape p s.center.size (tape_right s p sr) i (by omega)
  have gl : LeftPeriodic (shift t.tape d) p a := by
    intro i hi
    exact shift_left t.tape p 0 d (tape_left t p tl) i (by omega)
  have gr : RightPeriodic (shift t.tape d) p b := by
    intro i hi
    exact shift_right t.tape p t.center.size d (tape_right t p tr) i (by omega)
  refine ⟨d,?_⟩
  have hall := finite_ext (step s.tape) (shift t.tape d) p a b hp (by omega) fl gl fr gr
  apply hall
  intro i hi hj
  exact of_decide_eq_true (intervalCheck_sound _ _ _ h.2 i hi hj)
end Rule110
