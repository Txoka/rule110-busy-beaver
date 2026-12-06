import Rule110.WindowPrefix
import Rule110.FiniteCheck
import Rule110.Pumping

namespace Rule110.GrowingWord

open Rule110.WindowCertificate

/-- Duplicate the block of length p immediately to the left of the cut. -/
def insert (t : Tape) (a p : Int) : Tape := fun i =>
  if i<a then t i else t (i-p)

def insertN (t : Tape) (a p : Int) : Nat → Tape
  | 0 => t
  | k+1 => insert (insertN t a p k) a p

def Band (t : Tape) (p l r : Int) : Prop :=
  ∀ i, l≤i → i<r → t i = t (i-p)

theorem band_insert {t : Tape} {p a l r : Int}
    (hp : 0≤p) (ha : l≤a) (har : a≤r) (h : Band t p l r) :
    Band (insert t a p) p l (r+p) := by
  intro i hi hj
  by_cases h0 : i<a
  · have h1 : i-p<a := by omega
    simpa only [insert,h0,h1,ite_true] using h i hi (by omega)
  · by_cases h1 : i-p<a
    · simp [insert,h0,h1]
    · simpa only [insert,h0,h1,ite_false] using h (i-p) (by omega) (by omega)

theorem band_insertN {t : Tape} {p a l r : Int} (hp : 0≤p)
    (ha : l≤a) (har : a≤r) (h : Band t p l r) (k : Nat) :
    Band (insertN t a p k) p l r := by
  induction k with
  | zero => exact h
  | succ k ih =>
    intro i hi hj
    exact band_insert hp ha har ih i hi (by omega)

theorem insert_move {t : Tape} {a b p : Int}
    (h : Band t p (min a b) (max a b)) : insert t a p = insert t b p := by
  funext i
  by_cases ha : i<a <;> by_cases hb : i<b
  · simp [insert,ha,hb]
  · have he := h i (by omega) (by omega)
    simp [insert,ha,hb,he]
  · have he := h i (by omega) (by omega)
    simp [insert,ha,hb,he]
  · simp [insert,ha,hb]

theorem insertN_move {t : Tape} {a b p : Int} (hp : 0≤p)
    (h : Band t p (min a b) (max a b)) (k : Nat) :
    insertN t a p k = insertN t b p k := by
  induction k with
  | zero => rfl
  | succ k ih =>
    simp only [insertN]
    rw [← ih]
    exact insert_move (band_insertN hp (by omega) (by omega) h k)

theorem insert_shift (t : Tape) (a p d : Int) :
    insert (shift t d) a p = shift (insert t (a+d) p) d := by
  funext i
  simp only [insert,shift]
  by_cases h : i<a
  · have h' : i+d<a+d := by omega
    simp [h,h']
  · have h' : ¬ i+d<a+d := by omega
    simp only [h,h',ite_false]
    congr 1
    omega

theorem insertN_shift (t : Tape) (a p d : Int) (k : Nat) :
    insertN (shift t d) a p k = shift (insertN t (a+d) p k) d := by
  induction k with
  | zero => rfl
  | succ k ih => simp only [insertN,ih,insert_shift]

theorem step_insert {t : Tape} {a p : Int}
    (h : Band t p (a-1) (a+1)) :
    step (insert t a p) = insert (step t) a p := by
  funext i
  by_cases h₁ : i<a
  · have h₀ : i-1<a := by omega
    by_cases h₂ : i+1<a
    · simp [step,insert,h₀,h₁,h₂]
    · have hi : i+1=a := by omega
      have he := h (i+1) (by omega) (by omega)
      simp [step,insert,h₀,h₁,h₂,← he]
  · have h₂ : ¬ i+1<a := by omega
    have e₀ : i-1-p=i-p-1 := by omega
    have e₂ : i+1-p=i-p+1 := by omega
    by_cases h₀ : i-1<a
    · have he := h (i-1) (by omega) (by omega)
      simp [step,insert,h₀,h₁,h₂,e₀,e₂,he]
    · simp [step,insert,h₀,h₁,h₂,e₀,e₂]

theorem step_insertN {t : Tape} {a p : Int} (hp : 0≤p)
    (h : Band t p (a-1) (a+1)) (k : Nat) :
    step (insertN t a p k) = insertN (step t) a p k := by
  induction k with
  | zero => rfl
  | succ k ih =>
    simp only [insertN]
    rw [step_insert (band_insertN hp (by omega) (by omega) h k),ih]

theorem match_agree (s t : Tape) (w : List Bool) (x : Int)
    (h : ∀ i, x≤i → i<x+w.length → s i=t i) :
    matchWord s x w = matchWord t x w := by
  induction w generalizing x with
  | nil => rfl
  | cons b w ih =>
    have hh := h x (by omega) (by simp; omega)
    simp only [matchWord,hh]
    congr 1
    apply ih
    intro i hi hj
    apply h i (by omega)
    simp at *
    omega

theorem safe_insert {t : Tape} {a p : Int}
    (h : Band t p a (a+14)) (hs : Safe t) : Safe (insert t a p) := by
  rintro ⟨i,hi⟩
  apply hs
  by_cases hl : i<a
  · refine ⟨i,?_⟩
    rwa [match_agree (insert t a p) t H i] at hi
    intro j hj hk
    by_cases ha : j<a
    · simp [insert,ha]
    · have := h j (by omega) (by simp [H] at hk; omega)
      simp [insert,ha,← this]
  · refine ⟨i-p,?_⟩
    have ht : matchWord (insert t a p) i H = matchWord (shift t (-p)) i H := by
      apply match_agree
      intro j hj _
      have hj' : ¬ j<a := by omega
      simp [insert,shift,hj',Int.sub_eq_add_neg]
    rw [ht,match_shift (shift t (-p)) t (-p) (by intro j; rfl) H i] at hi
    simpa [Int.sub_eq_add_neg] using hi

theorem safe_insertN {t : Tape} {a p : Int} (hp : 0≤p)
    (h : Band t p a (a+14)) (hs : Safe t) (k : Nat) :
    Safe (insertN t a p k) := by
  induction k with
  | zero => exact hs
  | succ k ih => exact safe_insert (band_insertN hp (by omega) (by omega) h k) ih

theorem insertN_succ_first (t : Tape) (a p : Int) (k : Nat) :
    insertN (insert t a p) a p k = insertN t a p (k+1) := by
  induction k with
  | zero => rfl
  | succ k ih => simp only [insertN,ih]


/-- Use a common tail period without multiplying repeated periods together. -/
def sharedPeriod (s t : Configuration) : Nat :=
  Nat.lcm (Nat.lcm s.left.size s.right.size) (Nat.lcm t.left.size t.right.size)

theorem sharedPeriod_data (s t : Configuration) (hs : s.Valid) (ht : t.Valid) :
    0 < sharedPeriod s t ∧ s.left.size ∣ sharedPeriod s t ∧
    s.right.size ∣ sharedPeriod s t ∧ t.left.size ∣ sharedPeriod s t ∧
    t.right.size ∣ sharedPeriod s t := by
  let L := Nat.lcm s.left.size s.right.size
  let R := Nat.lcm t.left.size t.right.size
  have dl : L ∣ sharedPeriod s t := Nat.dvd_lcm_left L R
  have dr : R ∣ sharedPeriod s t := Nat.dvd_lcm_right L R
  exact ⟨Nat.lcm_pos (Nat.lcm_pos hs.1 hs.2) (Nat.lcm_pos ht.1 ht.2),
    Nat.dvd_trans (Nat.dvd_lcm_left _ _) dl, Nat.dvd_trans (Nat.dvd_lcm_right _ _) dl,
    Nat.dvd_trans (Nat.dvd_lcm_left _ _) dr, Nat.dvd_trans (Nat.dvd_lcm_right _ _) dr⟩

def exactLo (s t : Configuration) (d : Int) : Int := min (-1) (-d) - sharedPeriod s t
def exactHi (s t : Configuration) (d : Int) : Int :=
  max ((s.center.size:Int)+1) ((t.center.size:Int)-d) + sharedPeriod s t
def exactStepCheck (s t : Configuration) (d : Int) : Bool :=
  decide s.Valid && decide t.Valid && intervalCheck (exactLo s t d) (exactHi s t d)
    (fun i => decide (step s.tape i = t.tape (i+d)))

def fastEdgeCheck (s t : Configuration) (d : Int) : Bool :=
  let lo := exactLo s t d
  let k := (exactHi s t d - lo).toNat
  decide s.Valid && decide t.Valid &&
    decide (packedStep k (packed s.tape (lo-1) (k+2)) = packed t.tape (lo+d) k)

theorem step_exact (s t : Configuration) (d : Int) (h : exactStepCheck s t d = true) :
    step s.tape = shift t.tape d := by
  simp only [exactStepCheck,Bool.and_eq_true] at h
  have hs : s.Valid := of_decide_eq_true h.1.1
  have ht : t.Valid := of_decide_eq_true h.1.2
  let p := sharedPeriod s t
  obtain ⟨pos,sl,sr,tl,tr⟩ := sharedPeriod_data s t hs ht
  have hp : 0<(p:Int) := by exact_mod_cast pos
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
  funext i
  have hall := finite_ext (step s.tape) (shift t.tape d) p a b hp (by omega) fl gl fr gr
  refine hall ?_ i
  intro i hi hj
  exact of_decide_eq_true (intervalCheck_sound _ _ _ h.2 i hi hj)

theorem fastEdge_implies_exactStepCheck (s t : Configuration) (d : Int) (h : fastEdgeCheck s t d = true) : exactStepCheck s t d = true := by
  simp only [fastEdgeCheck,Bool.and_eq_true] at h
  simp only [exactStepCheck,Bool.and_eq_true]
  refine ⟨h.1, ?_⟩
  let lo := exactLo s t d
  let k := (exactHi s t d - lo).toNat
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

def bandCheck (t : Tape) (p l r : Int) : Bool :=
  intervalCheck l r (fun i => decide (t i = t (i-p)))

theorem band_sound {t : Tape} {p l r : Int} (h : bandCheck t p l r = true) :
    Band t p l r := fun i hl hr =>
  of_decide_eq_true (intervalCheck_sound _ _ _ h i hl hr)

structure Frame where
  state : Configuration
  cut : Int

def BandFrame (f : Frame) (p : Int) : Bool :=
  bandCheck f.state.tape p (f.cut-1) (f.cut+14)

def inflated (f : Frame) (p : Int) (k : Nat) : Tape :=
  insertN f.state.tape f.cut p k

theorem inflated_safe {f : Frame} {p : Int} (hp : 0≤p)
    (hs : WindowCertificate.packedSafeCheck f.state = true) (hb : BandFrame f p = true)
    (k : Nat) : Safe (inflated f p k) :=
  safe_insertN hp (fun i hi hj => band_sound hb i (by omega) hj)
    (WindowCertificate.packedSafe_sound _ hs) k

theorem inflated_edge {s t : Frame} {p d : Int} (hp : 0≤p)
    (hb : BandFrame s p = true)
    (he : fastEdgeCheck s.state t.state d = true)
    (hd : s.cut+d=t.cut) (k : Nat) :
    ShiftEq (step (inflated s p k)) (inflated t p k) := by
  refine ⟨d,?_⟩
  have ha : Band s.state.tape p (s.cut-1) (s.cut+1) :=
    fun i hi hj => band_sound hb i hi (by omega)
  have he := step_exact _ _ _ (fastEdge_implies_exactStepCheck _ _ _ he)
  intro i
  simp only [inflated,step_insertN hp ha,he,insertN_shift,hd,shift]

/-- Every checked edge applies to arbitrarily many inserted copies. -/
inductive Trail (p : Int) : Frame → Frame → Nat → Prop
  | nil (s : Frame) : Trail p s s 0
  | cons {s t u : Frame} {n : Nat} (d : Int)
      (hs : WindowCertificate.packedSafeCheck s.state = true)
      (hb : BandFrame s p = true)
      (he : fastEdgeCheck s.state t.state d = true)
      (hd : s.cut+d=t.cut) (tail : Trail p t u n) : Trail p s u (n+1)

theorem trail_sound {p : Int} (hp : 0≤p) {s t : Frame} {n : Nat}
    (h : Trail p s t n) (k : Nat) :
    (∀ i<n, Safe (run i (inflated s p k))) ∧
    ShiftEq (run n (inflated s p k)) (inflated t p k) := by
  induction h with
  | nil s => exact ⟨by omega,ShiftEq.refl _⟩
  | @cons s v t n d hs hb he hd _ ih =>
    have e := inflated_edge hp hb he hd k
    constructor
    · intro i hi
      cases i with
      | zero => exact inflated_safe hp hs hb k
      | succ i =>
        rw [run_succ_start]
        intro hit
        exact ih.1 i (by omega) ((contains_respects (run_respects e i)).mp hit)
    · rw [run_succ_start]
      exact (run_respects e n).trans ih.2

def spliceLo (s t : Configuration) (cut : Int) : Int :=
  min 0 cut - sharedPeriod s t

def spliceHi (s t : Configuration) (cut p : Int) : Int :=
  max (max cut ((s.center.size : Int)+p)) (t.center.size : Int) + sharedPeriod s t

def spliceCheck (s t : Configuration) (cut p : Int) : Bool :=
  decide s.Valid && decide t.Valid && decide (0≤p) &&
  intervalCheck (spliceLo s t cut) (spliceHi s t cut p)
    (fun i => decide (insert s.tape cut p i = t.tape i))

theorem splice_sound {s t : Configuration} {a p : Int}
    (h : spliceCheck s t a p = true) : insert s.tape a p = t.tape := by
  simp only [spliceCheck,Bool.and_eq_true] at h
  have hs : s.Valid := of_decide_eq_true h.1.1.1
  have ht : t.Valid := of_decide_eq_true h.1.1.2
  have hp : 0≤p := of_decide_eq_true h.1.2
  let period := sharedPeriod s t
  obtain ⟨pos,sl,sr,tl,tr⟩ := sharedPeriod_data s t hs ht
  have hpos : 0<(period:Int) := by exact_mod_cast pos
  let lo := min 0 a
  let hi := max (max a ((s.center.size : Int)+p)) (t.center.size : Int)
  funext i
  apply finite_ext (insert s.tape a p) t.tape period lo hi hpos (by dsimp [lo,hi]; omega) _ _ _ _ _ i
  · intro j hj
    have ja : j<a := by dsimp [lo] at hj; omega
    have jb : j-(period:Int)<a := by omega
    simp only [insert,ja,jb,ite_true]
    exact tape_left s period sl j (by dsimp [lo] at hj; omega)
  · intro j hj
    exact tape_left t period tl j (by dsimp [lo] at hj; omega)
  · intro j hj
    have ja : ¬ j<a := by dsimp [hi] at hj; omega
    have jb : ¬ j+(period:Int)<a := by omega
    simp only [insert,ja,jb,ite_false]
    rw [show j+(period:Int)-p=(j-p)+(period:Int) by omega]
    exact tape_right s period sr (j-p) (by dsimp [hi] at hj; omega)
  · intro j hj
    exact tape_right t period tr j (by dsimp [hi] at hj; omega)
  · intro j hj hk
    exact of_decide_eq_true (intervalCheck_sound _ _ _ h.2 j hj hk)

theorem growing_nonhalting {s t : Frame} {p : Int} {n : Nat}
    (hp : 0≤p) (hn : 0<n) (path : Trail p s t n)
    (move : bandCheck t.state.tape p (min t.cut s.cut) (max t.cut s.cut) = true)
    (close : spliceCheck s.state t.state s.cut p = true) :
    Nonhalting s.state.tape := by
  refine family_nonhalting (inflated s p) n hn
    (fun k => (trail_sound hp path k).1) ?advance 0
  · intro k
    refine (trail_sound hp path k).2.trans ?_
    have he := insertN_move hp (band_sound move) k
    simp only [inflated]
    rw [he,← splice_sound close,insertN_succ_first]
    exact ShiftEq.refl _

def fastPrefixCheck (s : Configuration) : List Edge → Bool
  | [] => true
  | e::es => packedSafeCheck s && fastEdgeCheck s e.target e.delta && fastPrefixCheck e.target es

theorem fastPrefix_sound (s : Configuration) (es : List Edge)
    (h : fastPrefixCheck s es = true) :
    (∀ n<es.length, Safe (run n s.tape)) ∧
    ShiftEq (run es.length s.tape) (endpoint s es).tape := by
  induction es generalizing s with
  | nil =>
    constructor
    · intro n hn
      simp at hn
    · exact ShiftEq.refl _
  | cons e es ih =>
    simp only [fastPrefixCheck, Bool.and_eq_true] at h
    obtain ⟨hs, he⟩ := ih e.target h.2
    have ex := step_exact s e.target e.delta (fastEdge_implies_exactStepCheck _ _ _ h.1.2)
    have st : ShiftEq (step s.tape) e.target.tape := ⟨e.delta, fun i => congrFun ex i⟩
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


end Rule110.GrowingWord
