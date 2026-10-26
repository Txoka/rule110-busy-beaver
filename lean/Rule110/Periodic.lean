import Rule110.Semantics
namespace Rule110

def LeftPeriodic (f : Int → Bool) (p a : Int) : Prop := ∀ i<a, f (i-p) = f i
def RightPeriodic (f : Int → Bool) (p b : Int) : Prop := ∀ i≥b, f (i+p) = f i

/-- Agreement on a finite interval determines two tapes with equal tail periods. -/
theorem finite_ext (f g : Int → Bool) (p a b : Int) (hp : 0<p) (hab : a≤b)
    (fl : LeftPeriodic f p a) (gl : LeftPeriodic g p a)
    (fr : RightPeriodic f p b) (gr : RightPeriodic g p b)
    (inside : ∀ i, a-p≤i → i<b+p → f i = g i) : ∀ i, f i = g i := by
  have left : ∀ n : Nat, ∀ i : Int, (a-i).toNat = n → i<a → f i = g i := by
    intro n
    induction n using Nat.strongRecOn with
    | ind n ih =>
      intro i hn hi
      by_cases hnear : a-p≤i
      · exact inside i hnear (by omega)
      · have hj : i+p<a := by omega
        have hsmall : (a-(i+p)).toNat<n := by omega
        have hh := ih _ hsmall (i+p) rfl hj
        have hf := fl (i+p) hj
        have hg := gl (i+p) hj
        have hs : i+p-p=i := by omega
        rw [hs] at hf hg
        exact hf.trans (hh.trans hg.symm)
  have right : ∀ n : Nat, ∀ i : Int, (i-b).toNat = n → b≤i → f i = g i := by
    intro n
    induction n using Nat.strongRecOn with
    | ind n ih =>
      intro i hn hi
      by_cases hnear : i<b+p
      · exact inside i (by omega) hnear
      · have hj : b≤i-p := by omega
        have hsmall : ((i-p)-b).toNat<n := by omega
        have hh := ih _ hsmall (i-p) rfl hj
        have hf := fr (i-p) hj
        have hg := gr (i-p) hj
        have hs : i-p+p=i := by omega
        rw [hs] at hf hg
        exact hf.trans (hh.trans hg.symm)
  intro i
  by_cases hl : i<a
  · exact left _ i rfl hl
  · by_cases hr : i<b
    · exact inside i (by omega) (by omega)
    · exact right _ i rfl (by omega)

/-- A convenient finite interval checker. -/
def intervalCheck (lo hi : Int) (test : Int → Bool) : Bool :=
  (List.range (hi-lo).toNat).all (fun j => test (lo+j))

theorem intervalCheck_sound (lo hi : Int) (test : Int → Bool)
    (h : intervalCheck lo hi test = true) (i : Int) (hl : lo≤i) (hh : i<hi) : test i = true := by
  have hm : (i-lo).toNat ∈ List.range (hi-lo).toNat := by
    apply List.mem_range.mpr
    omega
  have he := List.all_eq_true.mp h _ hm
  have hx : lo+((i-lo).toNat:Int)=i := by omega
  simpa only [hx] using he

end Rule110
