import Rule110.ConePrefix
import Rule110.WindowLinks

namespace Rule110.FrontierLinks

/-- Two proposed finite prefixes and an exact translation at their ends. -/
structure Meeting where
  source : Configuration
  target : Configuration
  sourceEnd : Configuration
  targetEnd : Configuration
  sourceTime : Nat
  targetTime : Nat
  sourceShift : Int
  targetShift : Int
  meetingShift : Int

def Meeting.check (m : Meeting) : Bool :=
  ConePrefix.check m.source m.sourceEnd m.sourceTime m.sourceShift &&
  ConePrefix.check m.target m.targetEnd m.targetTime m.targetShift &&
  ConePrefix.check m.sourceEnd m.targetEnd 0 m.meetingShift

/-- A nonhalting proof transfers both ways if both finite prefixes are safe
    and their endpoints represent exactly the same infinite tape up to shift. -/
theorem Meeting.sameNonhalting (m : Meeting) (h : m.check = true) :
    Nonhalting m.source.tape ↔ Nonhalting m.target.tape := by
  simp only [Meeting.check,Bool.and_eq_true] at h
  have hs := ConePrefix.sound _ _ _ _ h.1.1
  have ht := ConePrefix.sound _ _ _ _ h.1.2
  have he := (ConePrefix.sound _ _ _ _ h.2).2
  change ShiftEq m.sourceEnd.tape m.targetEnd.tape at he
  exact ⟨WindowCertificate.aligned_nonhalting ht hs.2 he.symm,
         WindowCertificate.aligned_nonhalting hs ht.2 he⟩

/-- A genuine recurrence can occur at two different nonzero entry times.
    Translate the later state back and use strong induction on generations. -/
theorem recurrence {t : Tape} {later earlier : Nat} (order : earlier < later)
    (preSafe : ∀ i<later, Safe (run i t))
    (same : ShiftEq (run later t) (run earlier t)) : Nonhalting t := by
  intro n
  induction n using Nat.strongRecOn with
  | ind n ih =>
    by_cases h : n<later
    · exact preSafe n h
    · let k := n-later
      have e : later+k=n := by dsimp [k]; omega
      have small : earlier+k<n := by omega
      have e1 := run_add later k t
      rw [e] at e1
      have e2 := run_add earlier k t
      intro bad
      rw [e1] at bad
      exact ih (earlier+k) small (by rw [e2]; exact (contains_respects (run_respects same k)).mp bad)

def Meeting.checkRecurrence (m : Meeting) : Bool :=
  decide (m.source=m.target) && decide (m.targetTime<m.sourceTime) && m.check

theorem Meeting.repeats (m : Meeting) (h : m.checkRecurrence = true) :
    Nonhalting m.source.tape := by
  simp only [Meeting.checkRecurrence,Meeting.check,Bool.and_eq_true] at h
  have hm : m.source=m.target := of_decide_eq_true h.1.1
  have order : m.targetTime<m.sourceTime := of_decide_eq_true h.1.2
  have hs := ConePrefix.sound _ _ _ _ h.2.1.1
  have ht := (ConePrefix.sound _ _ _ _ h.2.1.2).2
  have he := (ConePrefix.sound _ _ _ _ h.2.2).2
  change ShiftEq m.sourceEnd.tape m.targetEnd.tape at he
  rw [← hm] at ht
  exact recurrence order hs.1 (hs.2.trans (he.trans ht.symm))

end Rule110.FrontierLinks
