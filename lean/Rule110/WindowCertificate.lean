import Rule110.FiniteCheck

namespace Rule110.WindowCertificate

def window (t : Tape) (i : Int) : Nat → List Bool
  | 0 => []
  | n+1 => t i :: window t (i+1) n

@[simp] theorem window_length (t : Tape) (i : Int) (n : Nat) :
    (window t i n).length = n := by
  induction n generalizing i <;> simp [window, *]

theorem window_add (t : Tape) (i : Int) (n m : Nat) :
    window t i (n+m) = window t i n ++ window t (i+n) m := by
  induction n generalizing i with
  | zero => simp [window]
  | succ n ih =>
    rw [show n+1+m=(n+m)+1 by omega, window, window, List.cons_append, ih]
    have he : i+1+(n:Int) = i+((n+1:Nat):Int) := by omega
    rw [he]

theorem window_drop (t : Tape) (i : Int) (n : Nat) :
    (window t i (n+1)).drop 1 = window t (i+1) n := rfl

theorem window_take (t : Tape) (i : Int) (n k : Nat) (h : k≤n) :
    (window t i n).take k = window t i k := by
  rw [← Nat.add_sub_of_le h, window_add]
  simp

theorem match_word (t : Tape) (i : Int) (v : List Bool) :
    matchWord t i v = true ↔ window t i v.length = v := by
  induction v generalizing i with
  | nil => simp [matchWord, window]
  | cons b v ih => simp [matchWord, window, ih]

def slide : List Bool → List Bool
  | a::b::c::xs => localRule a b c :: slide (b::c::xs)
  | _ => []

theorem slide_window (t : Tape) (i : Int) (n : Nat) :
    slide (window t i (n+2)) = window (step t) (i+1) n := by
  induction n generalizing i with
  | zero => simp [window, slide]
  | succ n ih =>
    change localRule (t i) (t (i+1)) (t (i+1+1)) ::
      slide (window t (i+1) (n+2)) = window (step t) (i+1) (n+1)
    rw [ih, window]
    have a : i+1-1=i := by omega
    simp [step, a]

def decode (x : Nat) : Nat → List Bool
  | 0 => []
  | n+1 => x.testBit 0 :: decode (x/2) n

theorem decode_encode (w : List Bool) : decode (encodeBits w) w.length = w := by
  induction w with
  | nil => rfl
  | cons b w ih =>
    simp only [List.length_cons, decode, encodeBits]
    cases b <;> simp [Nat.testBit_zero, Nat.add_mod, ih]
    rw [show (1+2*encodeBits w)/2=encodeBits w by omega, ih]

/-- Search returns only a candidate index; a separate equality guard authorizes
    membership. Sorted inputs make this fast, but soundness does not assume sorting. -/
def candidate (row : Array Nat) (key : Nat) : Nat → Nat → Nat → Nat
  | 0, lo, _ => lo
  | fuel+1, lo, hi =>
    if lo < hi then
      let mid := (lo+hi)/2
      if row.getD mid 0 < key then candidate row key fuel (mid+1) hi
      else candidate row key fuel lo mid
    else lo

def has (row : Array Nat) (key : Nat) : Bool :=
  row[candidate row key (Nat.log2 (row.size+1)+2) 0 row.size]? == some key

theorem has_sound (row : Array Nat) (key : Nat) (hc : has row key = true) :
    ∃ j : Nat, row[j]? = some key := by
  exact ⟨_, eq_of_beq hc⟩

def bucketCount : Nat := 257
def bucket (key : Nat) : Nat := key % bucketCount

abbrev Table := Nat → Nat → Array Nat
def allowed (rows : Table) (phase key : Nat) : Bool :=
  has (rows phase (bucket key)) key

def good (rows : Table) (k phase : Nat) (t : Tape) : Prop :=
  ∀ i : Int, allowed rows phase (encodeBits (window t i k)) = true

def packed (t : Tape) (i : Int) (n : Nat) : Nat := encodeBits (window t i n)

theorem packed_bit (t : Tape) (i : Int) (n j : Nat) :
    (packed t i n).testBit j = if j<n then t (i+j) else false := by
  induction n generalizing i j with
  | zero => simp [packed, window, encodeBits]
  | succ n ih =>
    cases j with
    | zero => cases h : t i <;> simp [packed, window, encodeBits, h, Nat.testBit_zero, Nat.add_mod]
    | succ j =>
      have he : i+1+(j:Int) = i+((j+1:Nat):Int) := by omega
      change (encodeBits (t i :: window t (i+1) n)).testBit (j+1) = _
      rw [Nat.testBit_succ]
      have hd : encodeBits (t i :: window t (i+1) n)/2 = packed t (i+1) n := by
        cases h : t i <;> simp [encodeBits,packed] <;> omega
      rw [hd, ih, he]
      simp

theorem packed_crop (t : Tape) (i : Int) (n k off : Nat) (h : off+k≤n) :
    ((packed t i n) >>> off) % 2^k = packed t (i+off) k := by
  apply Nat.eq_of_testBit_eq
  intro j
  simp only [Nat.testBit_mod_two_pow,Nat.testBit_shiftRight,packed_bit]
  by_cases hl : j<k
  · have hn : off+j<n := by omega
    simp [hl,hn,Int.add_assoc]
  · simp [hl]

def extendBits (key k : Nat) (a b : Bool) : Nat :=
  (key % 2^k) ||| ((if a then 1 else 0) <<< k) ||| ((if b then 1 else 0) <<< (k+1))

theorem extend_packed (t : Tape) (i : Int) (k : Nat) :
    extendBits (packed t i k) k (t (i+k)) (t (i+k+1)) = packed t i (k+2) := by
  apply Nat.eq_of_testBit_eq
  intro j
  have one (b : Bool) (x : Nat) :
      (if b then 1 else 0 : Nat).testBit x = (b && decide (x=0)) := by
    cases b <;> cases x <;> simp [Nat.testBit_succ]
  simp only [extendBits,Nat.testBit_or,Nat.testBit_mod_two_pow,Nat.testBit_shiftLeft,packed_bit,one]
  by_cases h0 : j<k
  · simp [h0,show ¬ k≤j by omega,show ¬ k+1≤j by omega,show j<k+2 by omega]
  by_cases h1 : j=k
  · subst j
    simp [show ¬ k+1≤k by omega]
  by_cases h2 : j=k+1
  · subst j
    simp [show k+1-k=1 by omega, show ¬k+1<k by omega, Int.add_assoc]
  · simp [h0,show j-k≠0 by omega,show j-(k+1)≠0 by omega,show ¬j<k+2 by omega]

def packedStep (k x : Nat) : Nat :=
  let b := x >>> 1
  let c := x >>> 2
  ((b ||| c) ^^^ (x &&& b &&& c)) % 2^k

theorem packedStep_sound (t : Tape) (i : Int) (k : Nat) :
    packedStep k (packed t i (k+2)) = packed (step t) (i+1) k := by
  apply Nat.eq_of_testBit_eq
  intro j
  simp only [packedStep,Nat.testBit_mod_two_pow,Nat.testBit_xor,Nat.testBit_or,
    Nat.testBit_and,Nat.testBit_shiftRight,packed_bit]
  by_cases hj : j<k
  · have h0 : j<k+2 := by omega
    have h1 : 1+j<k+2 := by omega
    have h2 : 2+j<k+2 := by omega
    have e0 : i+1+(j:Int)-1=i+j := by omega
    have e1 : i+((1+j:Nat):Int)=i+1+(j:Int) := by omega
    have e2 : i+((2+j:Nat):Int)=i+1+(j:Int)+1 := by omega
    simp only [hj,h0,h1,h2,e1,e2,decide_true,ite_true,Bool.true_and,step,e0]
    generalize t (i+(j:Int)) = a
    generalize t (i+1+(j:Int)) = b
    generalize t (i+1+(j:Int)+1) = c
    cases a <;> cases b <;> cases c <;> rfl
  · simp [hj]

def rowCheck (rows : Table) (k period phase key : Nat) : Bool :=
  decide (key % 2^H.length ≠ encodeBits H) &&
    [false,true].all (fun a =>
      [false,true].all (fun b =>
        let w := extendBits key k a b
        if allowed rows phase ((w >>> 1) % 2^k) &&
           allowed rows phase ((w >>> 2) % 2^k) then
          allowed rows ((phase+1)%period) (packedStep k w)
        else true))

def bucketCheck (rows : Table) (k period phase b : Nat) : Bool :=
  (rows phase b).toList.all (rowCheck rows k period phase)

def batchCheck (rows : Table) (k period phase start count : Nat) : Bool :=
  (List.range count).all (fun d => bucketCheck rows k period phase (start+d))

theorem batch_sound {rows : Table} {k period phase start count b : Nat}
    (h : batchCheck rows k period phase start count = true)
    (lo : start≤b) (hi : b<start+count) :
    bucketCheck rows k period phase b = true := by
  have he : start + (b-start) = b := by omega
  have h := List.all_eq_true.mp h (b-start) (List.mem_range.mpr (by omega))
  simpa only [he] using h

/-- Proofs of all hash buckets can be assembled from arbitrary independent
    kernel-check batches. Soundness only uses positive membership, so hash
    collisions or incorrect sorting cannot cause an invalid proof to pass. -/
def Checked (rows : Table) (k period : Nat) : Prop :=
  ∀ phase : Nat, phase < period → ∀ b : Nat, b < bucketCount →
    bucketCheck rows k period phase b = true

theorem checked_word {rows : Table} {k period phase key : Nat}
    (h : Checked rows k period) (hp : phase<period)
    (hc : allowed rows phase key = true) :
    rowCheck rows k period phase key = true := by
  obtain ⟨j,hj⟩ := has_sound _ _ hc
  have hb : bucket key < bucketCount := Nat.mod_lt _ (by decide)
  have he := h phase hp (bucket key) hb
  apply List.all_eq_true.mp he key
  simpa using Array.mem_of_getElem? hj

theorem safety {rows : Table} {k period phase : Nat} {t : Tape}
    (h : Checked rows k period) (hk : H.length≤k) (hp : phase<period)
    (g : good rows k phase t) : Safe t := by
  rintro ⟨i,hi⟩
  have hc := checked_word h hp (g i)
  change rowCheck rows k period phase (packed t i k) = true at hc
  have hpre : packed t i H.length = encodeBits H :=
     congrArg encodeBits ((match_word t i H).mp hi)
  have he : packed t i k % 2^H.length = packed t i H.length := by
    simpa using packed_crop t i k H.length 0 (by omega)
  simp [rowCheck,he,hpre] at hc

theorem forward {rows : Table} {k period phase : Nat} {t : Tape}
    (h : Checked rows k period) (hp : phase<period)
    (g : good rows k phase t) :
    good rows k ((phase+1)%period) (step t) := by
  intro i
  let j := i-1
  have hc := checked_word h hp (g j)
  change rowCheck rows k period phase (packed t j k) = true at hc
  simp only [rowCheck, Bool.and_eq_true] at hc
  let b := t (j+k)
  let c := t (j+k+1)
  have hh := List.all_eq_true.mp (List.all_eq_true.mp hc.2 b (by cases b <;> simp))
    c (by cases c <;> simp)
  have hw : extendBits (packed t j k) k b c = packed t j (k+2) := extend_packed t j k
  rw [hw] at hh
  have h1 := packed_crop t j (k+2) k 1 (by omega)
  have h2 := packed_crop t j (k+2) k 2 (by omega)
  have hs : packedStep k (packed t j (k+2)) = packed (step t) i k := by
    rw [packedStep_sound]
    congr 1
    omega
  have g1 : allowed rows phase (packed t (j+1) k) = true := g (j+1)
  have g2 : allowed rows phase (packed t (j+2) k) = true := g (j+2)
  change allowed rows ((phase+1)%period) (packed (step t) i k) = true
  simp [h1,h2,hs,g1,g2] at hh
  exact hh


theorem nonhalting {rows : Table} {k period phase : Nat} {t : Tape}
    (h : Checked rows k period) (hk : H.length≤k) (hp : phase<period)
    (g : good rows k phase t) : Nonhalting t := by
  intro n
  induction n generalizing phase t with
  | zero => exact safety h hk hp g
  | succ n ih =>
    rw [run_succ_start]
    exact ih (Nat.mod_lt _ (by omega)) (forward h hp g)

theorem window_left (t : Tape) (p a : Int) (h : LeftPeriodic t p a)
    (k : Nat) (i : Int) (hi : i+k≤a) : window t (i-p) k = window t i k := by
  induction k generalizing i with
  | zero => rfl
  | succ k ih =>
    simp only [window, h i (by omega : i<a)]
    have he : i-p+1=i+1-p := by omega
    rw [he, ih (i+1) (by omega)]

theorem window_right (t : Tape) (p b : Int) (h : RightPeriodic t p b)
    (k : Nat) (i : Int) (hi : b≤i) : window t (i+p) k = window t i k := by
  induction k generalizing i with
  | zero => rfl
  | succ k ih =>
    simp only [window, h i hi]
    have he : i+p+1=i+1+p := by omega
    rw [he, ih (i+1) (by omega)]

def entryCheck (rows : Table) (k phase : Nat) (s : Configuration) : Bool :=
  let p := s.left.size*s.right.size
  decide s.Valid && intervalCheck (-(k:Int)-(p:Int)) (s.center.size+(p:Int))
    (fun i => allowed rows phase (encodeBits (window s.tape i k)))

theorem entry_sound {rows : Table} {k phase : Nat} {s : Configuration}
    (h : entryCheck rows k phase s = true) : good rows k phase s.tape := by
  simp only [entryCheck, Bool.and_eq_true] at h
  have hv : s.Valid := of_decide_eq_true h.1
  let p := s.left.size*s.right.size
  have hp : 0<(p:Int) := by
    have := Nat.mul_pos hv.1 hv.2
    exact_mod_cast this
  have hl : s.left.size∣p := ⟨s.right.size, rfl⟩
  have hr : s.right.size∣p := ⟨s.left.size, Nat.mul_comm _ _⟩
  let f := fun i => allowed rows phase (encodeBits (window s.tape i k))
  have fl : LeftPeriodic f p (-(k:Int)) := by
    intro i hi
    have he := window_left s.tape p 0 (tape_left s p hl) k i (by omega)
    simp [f, he]
  have fr : RightPeriodic f p s.center.size := by
    intro i hi
    have he := window_right s.tape p s.center.size (tape_right s p hr) k i hi
    simp [f, he]
  exact finite_ext f (fun _ => true) p (-(k:Int)) s.center.size hp (by omega)
    fl (by intro i hi; rfl) fr (by intro i hi; rfl)
    (fun i hi hj => intervalCheck_sound _ _ _ h.2 i hi hj)

structure Edge where
  target : Configuration
  delta : Int

def endpoint (s : Configuration) : List Edge → Configuration
  | [] => s
  | e::es => endpoint e.target es

def prefixCheck (s : Configuration) : List Edge → Bool
  | [] => true
  | e::es => safeCheck s && stepCheck s e.target e.delta && prefixCheck e.target es

theorem prefix_sound (s : Configuration) (es : List Edge) (h : prefixCheck s es = true) :
    (∀ n<es.length, Safe (run n s.tape)) ∧
    ShiftEq (run es.length s.tape) (endpoint s es).tape := by
  induction es generalizing s with
  | nil =>
    constructor
    · intro n hn
      simp at hn
    · exact ShiftEq.refl _
  | cons e es ih =>
    simp only [prefixCheck, Bool.and_eq_true] at h
    obtain ⟨hs, he⟩ := ih e.target h.2
    have st := stepCheck_sound s e.target e.delta h.1.2
    constructor
    · intro n hn
      cases n with
      | zero => exact safeCheck_sound s h.1.1
      | succ n =>
        rw [run_succ_start]
        intro contra
        exact hs n (by simp at hn; omega) ((contains_respects (run_respects st n)).mp contra)
    · simp only [List.length_cons, endpoint, run_succ_start]
      exact (run_respects st es.length).trans he

theorem prefix_join {s u : Configuration} {a b : Nat}
    (h : (∀ n<a, Safe (run n s.tape)) ∧ ShiftEq (run a s.tape) u.tape)
    {t : Configuration}
    (j : (∀ n<b, Safe (run n u.tape)) ∧ ShiftEq (run b u.tape) t.tape) :
    (∀ n<a+b, Safe (run n s.tape)) ∧ ShiftEq (run (a+b) s.tape) t.tape := by
  constructor
  · intro n hn
    by_cases small : n<a
    · exact h.1 n small
    · have eq : n = a+(n-a) := by omega
      intro contra
      rw [eq, run_add] at contra
      exact j.1 (n-a) (by omega) ((contains_respects (run_respects h.2 (n-a))).mp contra)
  · rw [run_add]
    exact (run_respects h.2 b).trans j.2

theorem extend_nonhalting {s u : Configuration} {n : Nat}
    (pre : (∀ j<n, Safe (run j s.tape)) ∧ ShiftEq (run n s.tape) u.tape)
    (later : Nonhalting u.tape) : Nonhalting s.tape := by
  intro j
  by_cases small : j<n
  · exact pre.1 j small
  · have eq : j = n+(j-n) := by omega
    intro contra
    rw [eq, run_add] at contra
    exact later (j-n) ((contains_respects (run_respects pre.2 (j-n))).mp contra)

end Rule110.WindowCertificate
