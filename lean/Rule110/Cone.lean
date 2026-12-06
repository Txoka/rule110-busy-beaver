import Rule110.WindowPrefix
import Rule110.Machine

namespace Rule110.Cone

open Rule110.WindowCertificate

def scan (k j : Nat) : Nat → Nat → Bool
  | 0, x => decide (j < k) && (matchingMask x k H 0).testBit j
  | n+1, x =>
    decide (matchingMask x (k+2*(n+1)) H 0 = 0) &&
      scan k j n (packedStep (k+H.length+2*n) x)

theorem safe_from_mask (t : Tape) (p a b lo : Int) (k : Nat) (hp : 0 < p)
    (ab : a-(H.length:Int) ≤ b)
    (left : LeftPeriodic t p a) (right : RightPeriodic t p b)
    (looseL : lo ≤ a-(H.length:Int)-p) (looseR : b+p ≤ lo+k)
    (h : matchingMask (packed t lo (k+H.length)) k H 0 = 0) : Safe t := by
  let f := fun i : Int => matchWord t i H
  have fl : LeftPeriodic f p (a-(H.length:Int)) := by
    intro i hi
    exact match_left t p a left H i (by omega)
  have fr : RightPeriodic f p b := by
    intro i hi
    exact match_right t p b right H i hi
  have all := finite_ext f (fun _ => false) p (a-(H.length:Int)) b hp ab
    fl (by intro i hi; rfl) fr (by intro i hi; rfl) (by
      intro i hi hj
      let z := (i-lo).toNat
      have hz : (z:Int) = i-lo := by omega
      have hzk : z<k := by omega
      have hh := congrArg (fun x : Nat => x.testBit z) h
      rw [matchingMask_sound t lo (k+H.length) k z hzk H 0 (by omega)] at hh
      simp only [Nat.zero_add] at hh
      have hw : lo+(z:Int)=i := by omega
      simpa [f,hw] using hh)
  rintro ⟨i,hi⟩
  have eq := all i
  simp [f,hi] at eq

theorem scan_sound (t : Tape) (p a b lo : Int) (k j n : Nat)
    (hp : 0 < p) (ab : a-(H.length:Int) ≤ b)
    (left : LeftPeriodic t p a) (right : RightPeriodic t p b)
    (looseL : lo+2*(n:Int) ≤ a-(H.length:Int)-p) (looseR : b+p ≤ lo+k)
    (h : scan k j n (packed t lo (k+H.length+2*n)) = true) : HaltsAt t n := by
  induction n generalizing t a b lo with
  | zero =>
    simp only [scan, Nat.mul_zero, Nat.add_zero, Bool.and_eq_true] at h
    have hj : j<k := of_decide_eq_true h.1
    have hit := h.2
    rw [matchingMask_sound t lo (k+H.length) k j hj H 0 (by omega)] at hit
    exact ⟨⟨lo+j, by simpa [run] using hit⟩, by intro m hm; omega⟩
  | succ n ih =>
    simp only [scan, Bool.and_eq_true] at h
    let size := k+2*(n+1)
    have width0 : k+H.length+2*(n+1) = size+H.length := by omega
    have hsafe : Safe t := by
      apply safe_from_mask t p a b lo size hp ab left right (by omega)
        (by simp [size]; omega)
      rw [← width0]
      exact of_decide_eq_true h.1
    have width1 : k+H.length+2*(n+1) = (k+H.length+2*n)+2 := by omega
    rw [width1, packedStep_sound] at h
    have hs := ih (step t) (a-1) (b+1) (lo+1) (by omega)
      (step_left t p a left) (step_right t p b right) (by omega) (by omega) h.2
    constructor
    · simpa only [run_succ_start] using hs.1
    · intro m hm
      cases m with
      | zero => exact hsafe
      | succ m =>
        rw [run_succ_start]
        exact hs.2 m (by omega)

def machineConeCheck (m : Machine) (time : Nat) (position : Int) : Bool :=
  let c := m.config
  let p := c.left.size*c.right.size
  let lo := -2*(time:Int)-(H.length:Int)-(p:Int)
  let k := (c.center.size+p-lo).toNat
  let j := position-(lo+(time:Int))
  decide c.Valid && decide (0≤j) &&
    scan k j.toNat time (packed c.tape lo (k+H.length+2*time))

theorem machineConeCheck_sound (m : Machine) (time : Nat) (position : Int)
    (h : machineConeCheck m time position = true) : HaltsAt m.tape time := by
  let c := m.config
  let p := c.left.size*c.right.size
  let lo := -2*(time:Int)-(H.length:Int)-(p:Int)
  let k := (c.center.size+(p:Int)-lo).toNat
  let j := position-(lo+(time:Int))
  simp only [machineConeCheck, Bool.and_eq_true] at h
  have hc : c.Valid := of_decide_eq_true h.1.1
  have pp : 0 < (p:Int) := by
    exact_mod_cast Nat.mul_pos hc.1 hc.2
  have hl : c.left.size ∣ p := ⟨c.right.size, rfl⟩
  have hr : c.right.size ∣ p := ⟨c.left.size, Nat.mul_comm _ _⟩
  have hscan := h.2
  change scan k j.toNat time (packed c.tape lo (k+H.length+2*time)) = true at hscan
  rw [← Machine.config_tape]
  apply scan_sound c.tape p 0 c.center.size lo k j.toNat time pp (by omega)
    (tape_left c p hl) (tape_right c p hr) (by dsimp [lo]; omega) ?_ hscan
  simp [k, lo]
  omega

end Rule110.Cone
