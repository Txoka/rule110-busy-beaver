import Rule110.Semantics
namespace Rule110

/-- A reusable pumping-family principle. Concrete template checks must discharge its hypotheses. -/
theorem family_nonhalting (family : Nat → Tape) (period : Nat) (hp : 0<period)
    (safe : ∀ k i, i<period → Safe (run i (family k)))
    (advance : ∀ k, ShiftEq (run period (family k)) (family (k+1))) :
    ∀ k, Nonhalting (family k) := by
  have hall : ∀ n k, Safe (run n (family k)) := by
    intro n
    induction n using Nat.strongRecOn with
    | ind n ih =>
      intro k
      by_cases h : n<period
      · exact safe k n h
      · have hsmall : n-period<n := by omega
        have hs := ih (n-period) hsmall (k+1)
        have he : period+(n-period)=n := by omega
        have hr : run n (family k)=run (n-period) (run period (family k)) := by
          simpa only [he] using run_add period (n-period) (family k)
        rw [hr]
        intro hh
        exact hs ((contains_respects (run_respects (advance k) (n-period))).mp hh)
  intro k n
  exact hall n k

def wordPower (v : List Bool) : Nat → List Bool
  | 0 => []
  | k+1 => v++wordPower v k

/-- The finite commutation check used to align repeated-block insertion positions. -/
theorem power_commutes (v w bridge : List Bool) (h : v++bridge=bridge++w) (k : Nat) :
    wordPower v k++bridge=bridge++wordPower w k := by
  induction k with
  | zero => simp [wordPower]
  | succ k ih =>
    simp only [wordPower,List.append_assoc]
    rw [ih,← List.append_assoc,h,List.append_assoc]
end Rule110
