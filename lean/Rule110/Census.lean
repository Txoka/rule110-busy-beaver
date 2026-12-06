import Rule110.Machine
import Rule110.WindowLinks
import Rule110.WindowPrefix

namespace Rule110.Census

open Rule110.WindowCertificate

def Bounded (t : Tape) (bound : Nat) : Prop :=
  ∀ n, HaltsAt t n → n ≤ bound

theorem bounded_of_halt {t : Tape} {n bound : Nat}
    (h : Contains (run n t)) (hn : n ≤ bound) : Bounded t bound := by
  intro m hm
  exact Nat.le_trans (first_halt_le t n m h hm) hn

theorem bounded_of_nonhalting {t : Tape} {bound : Nat}
    (h : Nonhalting t) : Bounded t bound :=
  fun n hn => False.elim (h n hn.1)

theorem halt_of_safe_prefix {s t : Tape} {n : Nat} {pos : Int}
    (path : (∀ i<n, Safe (run i s)) ∧ ShiftEq (run n s) t)
    (hit : matchWord t pos H = true) :
    HaltsAt s n :=
  ⟨(contains_respects path.2).mpr ⟨pos, hit⟩, path.1⟩

theorem halt_of_checked_path {s : Configuration} {es : List Edge} {pos : Int}
    (pathOk : packedPrefixCheck s es = true)
    (hit : matchWord (endpoint s es).tape pos H = true) :
    HaltsAt s.tape es.length :=
  halt_of_safe_prefix (packedPrefix_sound s es pathOk) hit

theorem recurrent_nonhalting {s : Tape} {period : Nat}
    (nonempty : 0 < period)
    (safe : ∀ i<period, Safe (run i s))
    (recurs : ShiftEq (run period s) s) :
    Nonhalting s := by
  intro n
  induction n using Nat.strongRecOn with
  | ind n ih =>
    by_cases h : n < period
    · exact safe n h
    · have hsmall : n - period < n := by omega
      have ex : period + (n - period) = n := by omega
      intro hh
      have hh' : Contains (run (n-period) (run period s)) := by
        rw [← run_add, ex]
        exact hh
      have hbad := (contains_respects (run_respects recurs (n-period))).mp hh'
      exact ih (n-period) hsmall hbad

theorem checked_cycle_nonhalting {s : Configuration} {es : List Edge} {d : Int}
    (nonempty : 0 < es.length)
    (pathOk : packedPrefixCheck s es = true)
    (returnEq : alignmentCheck (endpoint s es) s d = true) :
    Nonhalting s.tape := by
  have ⟨safe, endEq⟩ := packedPrefix_sound s es pathOk
  exact recurrent_nonhalting nonempty safe
    (endEq.trans (alignment_sound (endpoint s es) s d returnEq))

structure Certified (bound : Nat) where
  machine : Machine
  sound : Bounded machine.tape bound

def checkDescription {bound : Nat} (pick : Machine → Option (Certified bound))
    (m : Machine) : Bool :=
  match pick m with
  | none => false
  | some cert => decide (cert.machine = m)

theorem checkDescription_sound {bound : Nat} {pick : Machine → Option (Certified bound)}
    {m : Machine} (h : checkDescription pick m = true) : Bounded m.tape bound := by
  cases hcase : pick m with
  | none => simp [checkDescription, hcase] at h
  | some cert =>
    have eq : cert.machine = m := by simpa [checkDescription, hcase] using h
    rw [← eq]
    exact cert.sound

def checkSplit {bound : Nat} (pick : Machine → Option (Certified bound))
    (n a c : Nat) : Bool :=
  (words n).all (fun w => checkDescription pick (Machine.decode w a c))

theorem upperBound_of_checked_splits {bound n : Nat}
    {pick : Machine → Option (Certified bound)}
    (cover : ∀ a c, 0 < a → a + c < n → checkSplit pick n a c = true) :
    UpperBound n bound := by
  intro m hm hn
  have ha := hm.1
  have hr := hm.2
  have hac : m.left.length + m.center.length < n := by
    unfold Machine.size at hn
    omega
  have hlen : m.encode.length = n := by
    simpa [Machine.encode, Machine.size, Nat.add_assoc] using hn
  have hw : m.encode ∈ words n := by
    rw [← hlen]
    exact mem_words _
  have ok := List.all_eq_true.mp (cover m.left.length m.center.length ha hac) m.encode hw
  rw [Machine.decode_encode] at ok
  exact checkDescription_sound ok

theorem exact_of_checked_splits {bound n : Nat}
    {pick : Machine → Option (Certified bound)}
    (cover : ∀ a c, 0 < a → a + c < n → checkSplit pick n a c = true)
    (m : Machine) (valid : m.Valid) (size : m.size = n)
    (halt : HaltsAt m.tape bound) : ExactValue n bound :=
  ⟨upperBound_of_checked_splits cover, m, valid, size, halt⟩

end Rule110.Census
