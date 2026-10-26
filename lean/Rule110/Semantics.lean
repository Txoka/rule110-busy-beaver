import Std
namespace Rule110
abbrev Tape := Int → Bool

def localRule (a b c : Bool) : Bool := (b || c) && !(a && b && c)
def step (t : Tape) : Tape := fun i => localRule (t (i-1)) (t i) (t (i+1))
def run : Nat → Tape → Tape
  | 0, t => t
  | n+1, t => step (run n t)

def shift (t : Tape) (d : Int) : Tape := fun i => t (i+d)
def ShiftEq (t u : Tape) : Prop := ∃ d : Int, ∀ i, t i = u (i+d)

theorem ShiftEq.refl (t : Tape) : ShiftEq t t := ⟨0,by intro i; simp⟩
theorem ShiftEq.symm {t u : Tape} (h : ShiftEq t u) : ShiftEq u t := by
  rcases h with ⟨d,h⟩
  refine ⟨-d,?_⟩
  intro i
  have hh := h (i + -d)
  have he : i + -d + d = i := by omega
  rw [he] at hh
  exact hh.symm

theorem ShiftEq.trans {t u v : Tape} (h : ShiftEq t u) (g : ShiftEq u v) : ShiftEq t v := by
  rcases h with ⟨d,h⟩
  rcases g with ⟨e,g⟩
  exact ⟨d+e,by intro i; rw [h,g]; congr 1; omega⟩

theorem step_respects {t u : Tape} (h : ShiftEq t u) : ShiftEq (step t) (step u) := by
  rcases h with ⟨d,h⟩
  refine ⟨d,?_⟩
  intro i
  simp only [step,h]
  congr 2 <;> omega

theorem run_respects {t u : Tape} (h : ShiftEq t u) (n : Nat) : ShiftEq (run n t) (run n u) := by
  induction n with
  | zero => exact h
  | succ n ih => exact step_respects ih

theorem run_add (m n : Nat) (t : Tape) : run (m+n) t = run n (run m t) := by
  induction n with
  | zero => simp [run]
  | succ n ih => simp [run,ih]

theorem run_succ_start (n : Nat) (t : Tape) : run (n+1) t = run n (step t) := by
  simpa [Nat.add_comm 1 n,run] using run_add 1 n t

def matchWord (t : Tape) : Int → List Bool → Bool
  | _, [] => true
  | i, b::w => decide (t i = b) && matchWord t (i+1) w

def H : List Bool := [false,true,true,false,true,false,false,true,true,false,true,false,false,false]
def Contains (t : Tape) : Prop := ∃ i : Int, matchWord t i H = true
def Safe (t : Tape) : Prop := ¬ Contains t

theorem match_shift (t u : Tape) (d : Int) (h : ∀ i, t i = u (i+d)) (w : List Bool) (i : Int) :
    matchWord t i w = matchWord u (i+d) w := by
  induction w generalizing i with
  | nil => rfl
  | cons b w ih =>
    simp only [matchWord,h,ih]
    congr 2
    omega

theorem contains_respects {t u : Tape} (h : ShiftEq t u) : Contains t ↔ Contains u := by
  rcases h with ⟨d,h⟩
  constructor
  · rintro ⟨i,hi⟩
    exact ⟨i+d,by rw [← match_shift t u d h H i]; exact hi⟩
  · rintro ⟨i,hi⟩
    refine ⟨i-d,?_⟩
    rw [match_shift t u d h H]
    simpa using hi

def HaltsAt (t : Tape) (n : Nat) : Prop := Contains (run n t) ∧ ∀ m<n, Safe (run m t)
def Nonhalting (t : Tape) : Prop := ∀ n, Safe (run n t)

theorem first_halt_le (t : Tape) (n m : Nat) (hn : Contains (run n t)) (hm : HaltsAt t m) : m≤n := by
  by_cases h : m≤n
  · exact h
  · exact False.elim (hm.2 n (by omega) hn)
end Rule110
