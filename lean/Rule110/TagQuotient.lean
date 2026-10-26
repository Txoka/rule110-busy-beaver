import Std
namespace Rule110.Tag

def step {α : Type} (d : Nat) (p : α → List α) (w : List α) : List α :=
  if w.length < d then w else
  match w with
  | [] => []
  | a::_ => w.drop d ++ p a

def run {α : Type} (d : Nat) (p : α → List α) : Nat → List α → List α
  | 0, w => w
  | n+1, w => step d p (run d p n w)

/-- A length-preserving symbol quotient commutes with every tag step. -/
theorem map_step {α β : Type} (h : α → β) (d : Nat)
    (p : α → List α) (q : β → List β)
    (hom : ∀ a, (p a).map h = q (h a)) (w : List α) :
    (step d p w).map h = step d q (w.map h) := by
  cases w with
  | nil => simp [step]
  | cons a w =>
    simp only [step, List.length_cons, List.length_map, List.map_cons]
    split <;> simp_all [List.map_append, List.map_drop]

theorem map_run {α β : Type} (h : α → β) (d : Nat)
    (p : α → List α) (q : β → List β)
    (hom : ∀ a, (p a).map h = q (h a)) (w : List α) (n : Nat) :
    (run d p n w).map h = run d q n (w.map h) := by
  induction n with
  | zero => rfl
  | succ n ih => simp only [run, map_step h d p q hom, ih]

theorem halting_preserved {α β : Type} (h : α → β) (d : Nat)
    (p : α → List α) (q : β → List β)
    (hom : ∀ a, (p a).map h = q (h a)) (w : List α) (n : Nat) :
    (run d p n w).length < d ↔ (run d q n (w.map h)).length < d := by
  rw [← map_run h d p q hom w n, List.length_map]

end Rule110.Tag
