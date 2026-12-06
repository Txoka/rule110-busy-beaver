import Rule110.WindowCertificate

namespace Rule110.WindowCertificate

/-- Pack the comparison interval once and apply the proved parallel local rule.
    This checks exactly the same finite interval as `stepCheck`. -/
def packedEdgeCheck (s t : Configuration) (d : Int) : Bool :=
  let lo := stepLo s t d
  let k := (stepHi s t d - lo).toNat
  decide s.Valid && decide t.Valid &&
    decide (packedStep k (packed s.tape (lo-1) (k+2)) = packed t.tape (lo+d) k)

theorem packedEdge_sound (s t : Configuration) (d : Int) (h : packedEdgeCheck s t d = true) :
    ShiftEq (step s.tape) t.tape := by
  apply stepCheck_sound
  simp only [packedEdgeCheck,Bool.and_eq_true] at h
  simp only [stepCheck,Bool.and_eq_true]
  refine ⟨h.1, ?_⟩
  let lo := stepLo s t d
  let k := (stepHi s t d - lo).toNat
  have he : packedStep k (packed s.tape (lo-1) (k+2)) = packed t.tape (lo+d) k :=
    of_decide_eq_true h.2
  rw [packedStep_sound,show lo-1+1=lo by omega] at he
  unfold intervalCheck
  apply List.all_eq_true.mpr
  intro j hj
  have hj : j<k := List.mem_range.mp hj
  have hw := congrArg (fun z : Nat => z.testBit j) he
  have idx : lo+d+(j:Int)=lo+j+d := by omega
  have hw : step s.tape (lo+j) = t.tape (lo+j+d) := by
    simpa [packed_bit, hj, idx] using hw
  exact decide_eq_true hw

def matchingMask (x k : Nat) : List Bool → Nat → Nat
  | [], _ => 2^k-1
  | b::w, off =>
    let bit := x >>> off
    (if b then bit else (2^k-1) ^^^ bit) &&& matchingMask x k w (off+1)

theorem matchingMask_sound (t : Tape) (a : Int) (n k j : Nat)
    (hj : j<k) (w : List Bool) (off : Nat) (hn : k+off+w.length≤n) :
    (matchingMask (packed t a n) k w off).testBit j =
      matchWord t (a+((off+j:Nat):Int)) w := by
  induction w generalizing off with
  | nil => simp [matchingMask, matchWord, hj]
  | cons b w ih =>
    have on : off+j<n := by simp at hn; omega
    have o1 : k+(off+1)+w.length≤n := by simp at hn; omega
    have e : a+((off+1+j:Nat):Int)=a+((off+j:Nat):Int)+1 := by omega
    simp only [matchingMask,Nat.testBit_and,ih (off+1) o1,e,matchWord]
    cases b <;> cases ht : t (a+((off+j:Nat):Int)) <;> rw [Int.natCast_add] at ht <;>
      simp [packed_bit, on, hj, ht]

def packedSafeCheck (s : Configuration) : Bool :=
  let p := s.left.size*s.right.size
  let lo := -14-(p:Int)
  let hi := (s.center.size:Int)+(p:Int)
  let k := (hi-lo).toNat
  decide s.Valid && decide (matchingMask (packed s.tape lo (k+H.length)) k H 0 = 0)

theorem packedSafe_sound (s : Configuration) (h : packedSafeCheck s = true) : Safe s.tape := by
  apply safeCheck_sound
  simp only [packedSafeCheck,Bool.and_eq_true] at h
  simp only [safeCheck,Bool.and_eq_true]
  refine ⟨h.1, ?_⟩
  let p := s.left.size*s.right.size
  let lo := -14-(p:Int)
  let hi := (s.center.size:Int)+(p:Int)
  let k := (hi-lo).toNat
  have he : matchingMask (packed s.tape lo (k+H.length)) k H 0 = 0 := of_decide_eq_true h.2
  unfold intervalCheck
  apply List.all_eq_true.mpr
  intro j hj
  have hj : j<k := List.mem_range.mp hj
  have hb := congrArg (fun z : Nat => z.testBit j) he
  rw [matchingMask_sound s.tape lo (k+H.length) k j hj H 0 (by omega)] at hb
  simpa [lo,p] using hb

def packedPrefixCheck (s : Configuration) : List Edge → Bool
  | [] => true
  | e::es => packedSafeCheck s && packedEdgeCheck s e.target e.delta && packedPrefixCheck e.target es

theorem packedPrefix_sound (s : Configuration) (es : List Edge)
    (h : packedPrefixCheck s es = true) :
    (∀ n<es.length, Safe (run n s.tape)) ∧
    ShiftEq (run es.length s.tape) (endpoint s es).tape := by
  induction es generalizing s with
  | nil =>
    constructor
    · intro n hn
      simp at hn
    · exact ShiftEq.refl _
  | cons e es ih =>
    simp only [packedPrefixCheck, Bool.and_eq_true] at h
    obtain ⟨hs, he⟩ := ih e.target h.2
    have st := packedEdge_sound s e.target e.delta h.1.2
    constructor
    · intro n hn
      cases n with
      | zero => exact packedSafe_sound s h.1.1
      | succ n =>
        rw [run_succ_start]
        intro contra
        exact hs n (by simp at hn; omega) ((contains_respects (run_respects st n)).mp contra)
    · simp only [List.length_cons, endpoint, run_succ_start]
      exact (run_respects st es.length).trans he

/-- Sample the padded entry tape once; shift and mask that packed sample to
    test all overlapping windows without resampling the tape at each start. -/
def packedEntryCheck (rows : Table) (k phase : Nat) (s : Configuration) : Bool :=
  let p := s.left.size*s.right.size
  let lo := -(k:Int)-(p:Int)
  let hi := (s.center.size:Int)+(p:Int)
  let span := (hi-lo).toNat
  let word := packed s.tape lo (span+k)
  decide s.Valid && (List.range span).all (fun (j : Nat) =>
    allowed rows phase ((word >>> j) % 2^k))

theorem packedEntry_sound {rows : Table} {k phase : Nat} {s : Configuration}
    (h : packedEntryCheck rows k phase s = true) : good rows k phase s.tape := by
  apply entry_sound
  simp only [packedEntryCheck,Bool.and_eq_true] at h
  simp only [entryCheck,Bool.and_eq_true,intervalCheck]
  refine ⟨h.1, List.all_eq_true.mpr ?_⟩
  let p := s.left.size*s.right.size
  let lo := -(k:Int)-(p:Int)
  let hi := (s.center.size:Int)+(p:Int)
  let span := (hi-lo).toNat
  intro j hj
  have hjn : j<span := List.mem_range.mp hj
  have h0 := List.all_eq_true.mp h.2 j hj
  change allowed rows phase (((packed s.tape lo (span+k)) >>> j) % 2^k) = true at h0
  rw [packed_crop s.tape lo (span+k) k j (by omega)] at h0
  exact h0

end Rule110.WindowCertificate
