import Rule110.Cone
import Rule110.GrowingWord

namespace Rule110.ConePrefix
open Rule110.WindowCertificate Rule110.GrowingWord

def scan (k expected : Nat) : Nat → Nat → Bool
  | 0, x => decide (x=expected)
  | n+1, x =>
    decide (matchingMask x (k+2*(n+1)) H 0 = 0) &&
    scan k expected n (packedStep (k+H.length+2*n) x)

theorem scan_sound (t : Tape) (p a b lo : Int) (k n expected : Nat)
    (hp : 0 < p) (ab : a-(H.length:Int) ≤ b)
    (left : LeftPeriodic t p a) (right : RightPeriodic t p b)
    (looseL : lo+2*(n:Int) ≤ a-(H.length:Int)-p) (looseR : b+p ≤ lo+k)
    (h : scan k expected n (packed t lo (k+H.length+2*n)) = true) :
    (∀ i<n, Safe (run i t)) ∧ packed (run n t) (lo+n) (k+H.length)=expected := by
  induction n generalizing t a b lo with
  | zero =>
    simp only [scan, Nat.mul_zero, Nat.add_zero] at h
    exact ⟨by omega, by simpa [run] using of_decide_eq_true h⟩
  | succ n ih =>
    simp only [scan, Bool.and_eq_true] at h
    let size := k+2*(n+1)
    have width0 : k+H.length+2*(n+1) = size+H.length := by omega
    have hsafe : Safe t := by
      apply Cone.safe_from_mask t p a b lo size hp ab left right (by omega)
        (by simp [size]; omega)
      rw [← width0]
      exact of_decide_eq_true h.1
    have width1 : k+H.length+2*(n+1) = (k+H.length+2*n)+2 := by omega
    rw [width1, packedStep_sound] at h
    have hs := ih (step t) (a-1) (b+1) (lo+1) (by omega)
      (step_left t p a left) (step_right t p b right) (by omega) (by omega) h.2
    constructor
    · intro m hm
      cases m with
      | zero => exact hsafe
      | succ m => rw [run_succ_start]; exact hs.1 m (by omega)
    · rw [run_succ_start,show lo+((n+1:Nat):Int)=lo+1+n by omega]
      exact hs.2

theorem run_left (t : Tape) (p a : Int) (n : Nat) (h : LeftPeriodic t p a) :
    LeftPeriodic (run n t) p (a-n) := by
  induction n with
  | zero => simpa [run] using h
  | succ n ih =>
    rw [show a-((n+1:Nat):Int)=a-n-1 by omega]
    exact step_left _ _ _ ih

theorem run_right (t : Tape) (p b : Int) (n : Nat) (h : RightPeriodic t p b) :
    RightPeriodic (run n t) p (b+n) := by
  induction n with
  | zero => simpa [run] using h
  | succ n ih =>
    rw [show b+((n+1:Nat):Int)=b+n+1 by omega]
    exact step_right _ _ _ ih

def finalLo (s t : Configuration) (n : Nat) (d : Int) : Int :=
  min (-(n:Int)-(H.length:Int)) (-d) - sharedPeriod s t

def finalHi (s t : Configuration) (n : Nat) (d : Int) : Int :=
  max ((s.center.size:Int)+n) ((t.center.size:Int)-d) + sharedPeriod s t

def check (s t : Configuration) (n : Nat) (d : Int) : Bool :=
  let lo := finalLo s t n d
  let k := (finalHi s t n d - lo).toNat
  decide s.Valid && decide t.Valid &&
  scan k (packed t.tape (lo+d) (k+H.length)) n (packed s.tape (lo-n) (k+H.length+2*n))

theorem sound (s t : Configuration) (n : Nat) (d : Int)
    (h : check s t n d = true) :
    (∀ i<n, Safe (run i s.tape)) ∧ ShiftEq (run n s.tape) t.tape := by
  simp only [check, Bool.and_eq_true] at h
  have hs : s.Valid := of_decide_eq_true h.1.1
  have ht : t.Valid := of_decide_eq_true h.1.2
  obtain ⟨pos,sl,sr,tl,tr⟩ := sharedPeriod_data s t hs ht
  let p := sharedPeriod s t
  have hp : 0<(p:Int) := by exact_mod_cast pos
  let lo := finalLo s t n d
  let hi := finalHi s t n d
  let k := (hi-lo).toNat
  have loL : lo ≤ -(n:Int)-(H.length:Int)-p := by dsimp [lo,finalLo,p]; omega
  have loR : lo ≤ -d-p := by dsimp [lo,finalLo,p]; omega
  have hiL : (s.center.size:Int)+n+p ≤ hi := by dsimp [hi,finalHi,p]; omega
  have hiR : (t.center.size:Int)-d+p ≤ hi := by dsimp [hi,finalHi,p]; omega
  have hc := scan_sound s.tape p 0 s.center.size (lo-n) k n
    (packed t.tape (lo+d) (k+H.length)) hp (by omega)
    (tape_left s p sl) (tape_right s p sr) (by omega)
    (by dsimp [k]; omega) h.2
  have he := hc.2
  rw [show lo-(n:Int)+(n:Int)=lo by omega] at he
  refine ⟨hc.1, ⟨d, ?_⟩⟩
  let a := min (-(n:Int)) (-d)
  let b := max ((s.center.size:Int)+n) ((t.center.size:Int)-d)
  have fL : LeftPeriodic (run n s.tape) p a := fun i hi =>
    run_left s.tape p 0 n (tape_left s p sl) i (by dsimp [a] at hi; omega)
  have fR : RightPeriodic (run n s.tape) p b := fun i hi =>
    run_right s.tape p s.center.size n (tape_right s p sr) i (by dsimp [b] at hi; omega)
  have gL : LeftPeriodic (shift t.tape d) p a := fun i hi =>
    shift_left t.tape p 0 d (tape_left t p tl) i (by dsimp [a] at hi; omega)
  have gR : RightPeriodic (shift t.tape d) p b := fun i hi =>
    shift_right t.tape p t.center.size d (tape_right t p tr) i (by dsimp [b] at hi; omega)
  apply finite_ext (run n s.tape) (shift t.tape d) p a b hp (by dsimp [a,b]; omega)
    fL gL fR gR
  intro i hli hri
  let z := (i-lo).toNat
  have zi : (z:Int)=i-lo := by dsimp [z,a] at *; omega
  have zk : z<k+H.length := by dsimp [z,k,b] at *; omega
  have hx := congrArg (fun x : Nat => Nat.testBit x z) he
  have eq1 : lo+(z:Int)=i := by omega
  have eq2 : lo+d+(z:Int)=i+d := by omega
  simpa [packed_bit,zk,eq1,eq2,shift] using hx

theorem from_later (s t : Configuration) (n : Nat) (d : Int)
    (h : check s t n d = true) (next : Nonhalting t.tape) : Nonhalting s.tape :=
  extend_nonhalting (sound s t n d h) next

end Rule110.ConePrefix
