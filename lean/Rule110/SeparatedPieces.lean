import Rule110.WindowLinks
import Rule110.WindowPrefix

namespace Rule110.SeparatedPieces

def splice (a b : Tape) (cut : Int) : Tape := fun i =>
  if i < cut then a i else b i

def Halo (a b : Tape) (cut radius : Int) : Prop :=
  ∀ i, cut-radius ≤ i → i ≤ cut+radius → a i = b i

theorem splice_step (a b : Tape) (x y r : Int)
    (_hr : 1 ≤ r) (hy0 : x-r+1 ≤ y) (hy1 : y ≤ x+r-1)
    (h : Halo a b x r) :
    step (splice a b x) = splice (step a) (step b) y := by
  funext i
  change step (splice a b x) i = (if i < y then step a i else step b i)
  by_cases hi : i < y
  · have hh (j : Int) (h0 : i-1 ≤ j) (h1 : j ≤ i+1) : splice a b x j = a j := by
      by_cases hj : j<x
      · simp [splice,hj]
      · simp [splice,hj, ← h j (by omega) (by omega)]
    simp only [hi,ite_true,step,hh (i-1) (by omega) (by omega),
      hh i (by omega) (by omega), hh (i+1) (by omega) (by omega)]
  · have hh (j : Int) (h0 : i-1 ≤ j) (h1 : j ≤ i+1) : splice a b x j = b j := by
      by_cases hj : j<x
      · simp [splice,hj,h j (by omega) (by omega)]
      · simp [splice,hj]
    simp only [hi,ite_false,step,hh (i-1) (by omega) (by omega),
      hh i (by omega) (by omega), hh (i+1) (by omega) (by omega)]

theorem match_word_congr (a b : Tape) (w : List Bool) (x : Int)
    (h : ∀ i, x ≤ i → i < x+(w.length:Int) → a i = b i) :
    matchWord a x w = matchWord b x w := by
  induction w generalizing x with
  | nil => rfl
  | cons bit w ih =>
    simp only [List.length_cons,Int.natCast_add,Int.natCast_one] at h
    simp only [matchWord,h x (by omega) (by omega)]
    rw [ih _ (by intro i hi hj; exact h i (by omega) (by omega))]

theorem splice_safe (a b : Tape) (cut r : Int) (hr : 14 ≤ r)
    (h : Halo a b cut r) (ha : Safe a) (hb : Safe b) : Safe (splice a b cut) := by
  rintro ⟨i,hi⟩
  have hw : (H.length:Int)=14 := by rfl
  by_cases hx : i+14 ≤ cut
  · have he := match_word_congr (splice a b cut) a H i
        (by intro j hj hk; rw [hw] at hk; simp [splice, show j<cut by omega])
    exact ha ⟨i, he ▸ hi⟩
  · have he := match_word_congr (splice a b cut) b H i (by
      intro j hj hk
      by_cases hl : j<cut
      · simp [splice,hl,h j (by omega) (by omega)]
      · simp [splice,hl])
    exact hb ⟨i, he ▸ hi⟩

abbrev Stream := Nat → Tape

structure SafeEvolution (a : Stream) : Prop where
  forward : ∀ n, step (a n) = a (n+1)
  safe : ∀ n, Safe (a n)

theorem SafeEvolution.nonhalting {a : Stream} (h : SafeEvolution a) :
    Nonhalting (a 0) := by
  have e (n : Nat) : run n (a 0) = a n := by
    induction n with
    | zero => rfl
    | succ n ih => simp only [run, ih, h.forward]
  intro n
  rw [e]
  exact h.safe n

theorem SafeEvolution.splice {a b : Stream} {cut : Nat → Int} {r : Int}
    (ha : SafeEvolution a) (hb : SafeEvolution b) (hr : 14 ≤ r)
    (movement : ∀ n, cut n-r+1 ≤ cut (n+1) ∧ cut (n+1) ≤ cut n+r-1)
    (agreement : ∀ n, Halo (a n) (b n) (cut n) r) :
    SafeEvolution (fun n => splice (a n) (b n) (cut n)) := by
  constructor
  · intro n
    rw [splice_step _ _ _ _ _ (by omega) (movement n).1 (movement n).2 (agreement n),
        ha.forward, hb.forward]
  · intro n
    exact splice_safe _ _ _ _ hr (agreement n) (ha.safe n) (hb.safe n)

theorem splice_halo_next (a b c : Tape) (oldCut newCut r : Int)
    (hp : oldCut ≤ newCut-r) (h : Halo b c newCut r) :
    Halo (splice a b oldCut) c newCut r := by
  intro i hi hj
  rw [show splice a b oldCut i = b i by simp [splice, show ¬ i<oldCut by omega]]
  exact h i hi hj


theorem step_shift (t : Tape) (d : Int) :
    step (shift t d) = shift (step t) d := by
  funext i
  simp only [step,shift,show i-1+d=i+d-1 by omega,show i+1+d=i+d+1 by omega]

theorem shift_shift (t : Tape) (x y : Int) :
    shift (shift t x) y = shift t (y+x) := by
  funext i
  simp [shift,Int.add_assoc]

theorem safe_shift {t : Tape} (s : Safe t) (d : Int) : Safe (shift t d) := by
  intro h
  exact s ((contains_respects (t := shift t d) (u := t) ⟨d,fun _ => rfl⟩).mp h)

theorem stream_eq_run {a : Stream} (h : ∀ n, step (a n) = a (n+1)) (n : Nat) :
    a n = run n (a 0) := by
  induction n with
  | zero => rfl
  | succ n ih => rw [run,← ih,h]

theorem run_same_right (a b : Tape) (c : Int) (h : ∀ x, c ≤ x → a x = b x)
    (n : Nat) (i : Int) (hi : c+(n:Int) ≤ i) : run n a i = run n b i := by
  induction n generalizing i with
  | zero => exact h i (by omega)
  | succ n ih =>
    simp only [run,step,ih (i-1) (by omega),ih i (by omega),ih (i+1) (by omega)]

theorem run_same_left (a b : Tape) (c : Int) (h : ∀ x, x < c → a x = b x)
    (n : Nat) (i : Int) (hi : i < c-(n:Int)) : run n a i = run n b i := by
  induction n generalizing i with
  | zero => exact h i (by omega)
  | succ n ih =>
    simp only [run,step,ih (i-1) (by omega),ih i (by omega),ih (i+1) (by omega)]

def FullPeriodic (t : Tape) (p : Int) : Prop := ∀ i, t (i+p) = t i

theorem run_full_periodic (a : Tape) (p : Int) (h : FullPeriodic a p)
    (n : Nat) : FullPeriodic (run n a) p := by
  induction n with
  | zero => exact h
  | succ n ih =>
    intro i
    simp only [run,step,show i+p-1=i-1+p by omega,show i+p+1=i+1+p by omega,ih (i-1),ih i,ih (i+1)]

theorem right_from_far {a b : Tape} {p near far : Int} (hp : 0 < p)
    (ha : RightPeriodic a p near) (hb : FullPeriodic b p)
    (hf : ∀ x, far ≤ x → a x = b x) :
    ∀ x, near ≤ x → a x = b x := by
  have far_enough (n : Nat) (i : Int) (hin : near ≤ i) (hif : far ≤ i+(n:Int)) : a i = b i := by
    induction n generalizing i with
    | zero => exact hf i (by omega)
    | succ n ih =>
      have he := ih (i+p) (by omega) (by omega)
      rwa [ha i hin,hb i] at he
  intro i hi
  exact far_enough (far-i).toNat i hi (by omega)

theorem left_from_far {a b : Tape} {p near far : Int} (hp : 0 < p)
    (ha : LeftPeriodic a p near) (hb : FullPeriodic b p)
    (hf : ∀ x, x < far → a x = b x) :
    ∀ x, x < near → a x = b x := by
  have far_enough (n : Nat) (i : Int) (hin : i < near) (hif : i-(n:Int) < far) : a i = b i := by
    induction n generalizing i with
    | zero => exact hf i (by omega)
    | succ n ih =>
      have he := ih (i-p) (by omega) (by omega)
      rwa [ha i hin,show b (i-p) = b i by simpa using (hb (i-p)).symm] at he
  intro i hi
  exact far_enough ((i-far+1).toNat) i hi (by omega)

/-- A finite family of phases with an explicitly certified endpoint translation. -/
structure Piece where
  period : Nat
  drift : Int
  config : Nat → Configuration
  origin : Nat → Int

def Piece.phaseTape (a : Piece) (n : Nat) : Tape :=
  shift (a.config n).tape (-a.origin n)

def Piece.cutShift (a : Piece) (n : Nat) : Int := (n/a.period : Nat) * a.drift

def Piece.stream (a : Piece) (n : Nat) : Tape :=
  shift (a.phaseTape (n%a.period)) (-a.cutShift n)

def Piece.leftBound (a : Piece) (n : Nat) : Int :=
  a.origin (n%a.period) + a.cutShift n

def Piece.rightBound (a : Piece) (n : Nat) : Int :=
  a.leftBound n + ((a.config (n%a.period)).center.size:Int)

def Piece.PhasesChecked (a : Piece) : Prop :=
  0<a.period ∧ (∀ r<a.period, Safe (a.phaseTape r)) ∧
  (∀ r, r+1<a.period → step (a.phaseTape r) = a.phaseTape (r+1)) ∧
  step (a.phaseTape (a.period-1)) = shift (a.phaseTape 0) (-a.drift)

theorem mod_div_next (n p : Nat) (hp : 0 < p) :
    (n%p+1 < p ∧ (n+1)%p = n%p+1 ∧ (n+1)/p = n/p) ∨
    (n%p = p-1 ∧ (n+1)%p = 0 ∧ (n+1)/p = n/p+1) := by
  have hf := Nat.mod_add_div n p
  have hr := Nat.mod_lt n hp
  by_cases h : n%p+1<p
  · have e : n+1 = (n%p+1)+p*(n/p) := by omega
    refine Or.inl ⟨h, ?_, ?_⟩
    · rw [e,Nat.add_mul_mod_self_left,Nat.mod_eq_of_lt h]
    · rw [e,Nat.add_mul_div_left _ _ hp,Nat.div_eq_of_lt h,Nat.zero_add]
  · have e : n+1 = p*(n/p+1) := by rw [Nat.mul_succ]; omega
    refine Or.inr ⟨by omega,?_,?_⟩
    · rw [e,Nat.mul_mod_right]
    · rw [e,Nat.mul_div_cancel_left _ hp]

theorem Piece.checked_stream (a : Piece) (h : a.PhasesChecked) : SafeEvolution a.stream := by
  rcases h with ⟨hp,hs,hm,hw⟩
  constructor
  · intro n
    rcases mod_div_next n a.period hp with ⟨hr, hmod, hdiv⟩ | ⟨hr, hmod, hdiv⟩
    · have hshift : a.cutShift (n+1) = a.cutShift n := by simp only [Piece.cutShift,hdiv]
      simp only [stream,step_shift,hm _ hr,hshift,hmod]
    · have hshift : a.cutShift (n+1) = a.cutShift n + a.drift := by
        simp only [cutShift,hdiv,Int.natCast_add,Int.natCast_one,Int.add_mul,Int.one_mul]
      simp only [stream,step_shift,hr,hw,hshift,hmod,shift_shift]
      congr 1
      omega
  · intro n
    exact safe_shift (hs _ (Nat.mod_lt _ hp)) _

theorem Piece.left_periodic (a : Piece) (p : Nat) (n : Nat)
    (hp : (a.config (n%a.period)).left.size∣p) :
    LeftPeriodic (a.stream n) p (a.leftBound n) := by
  unfold stream phaseTape leftBound
  rw [shift_shift]
  have h := shift_left _ p 0 (-(a.cutShift n)+ -a.origin (n%a.period))
    (tape_left _ p hp)
  intro i hi
  exact h i (by omega)

theorem Piece.right_periodic (a : Piece) (p : Nat) (n : Nat)
    (hp : (a.config (n%a.period)).right.size∣p) :
    RightPeriodic (a.stream n) p (a.rightBound n) := by
  unfold stream phaseTape rightBound leftBound
  rw [shift_shift]
  have h := shift_right _ p (a.config (n%a.period)).center.size
    (-(a.cutShift n)+ -a.origin (n%a.period)) (tape_right _ p hp)
  intro i hi
  exact h i (by omega)

theorem halo_of_background (a b : Piece) (ha : SafeEvolution a.stream)
    (hb : SafeEvolution b.stream) (common : Tape) (p : Nat) (hp : 0 < p)
    (hper : FullPeriodic common p) (L R : Int)
    (hleft : ∀ i, L ≤ i → a.stream 0 i = common i)
    (hright : ∀ i, i < R → b.stream 0 i = common i)
    (divA : ∀ n, (a.config (n%a.period)).right.size∣p)
    (divB : ∀ n, (b.config (n%b.period)).left.size∣p)
    (n : Nat) (cut r : Int)
    (hA : a.rightBound n ≤ cut-r) (hB : cut+r < b.leftBound n) :
    Halo (a.stream n) (b.stream n) cut r := by
  intro i hi hj
  have hpos : (0:Int) < p := by omega
  have hbg := run_full_periodic common p hper n
  have hl := right_from_far hpos (a.right_periodic p n (divA n)) hbg
    (far := L+n) (by intro j hj; rw [stream_eq_run ha.forward n]; exact run_same_right _ _ _ hleft _ _ hj) i (by omega)
  have hr := left_from_far hpos (b.left_periodic p n (divB n)) hbg
    (far := R-n) (by intro j hj; rw [stream_eq_run hb.forward n]; exact run_same_left _ _ _ hright _ _ hj) i (by omega)
  exact hl.trans hr.symm


theorem Piece.cut_move (a : Piece) (periodPos : 0 < a.period)
    (cut r : Int) (hr : 14 ≤ r) (hd0 : 1-r ≤ a.drift) (hd1 : a.drift≤r-1) (n : Nat) :
    cut+a.cutShift n-r+1 ≤ cut+a.cutShift (n+1) ∧
      cut+a.cutShift (n+1) ≤ cut+a.cutShift n+r-1 := by
  rcases mod_div_next n a.period periodPos with ⟨_,_,hd⟩ | ⟨_,_,hd⟩
  · simp only [cutShift,hd]
    omega
  · simp only [cutShift,hd,Int.natCast_add,Int.natCast_one,Int.add_mul,Int.one_mul]
    omega

theorem Piece.shift_blocks (a : Piece) (count : Nat) (hc : 0 < a.period)
    (n j : Nat) :
    a.cutShift (n+(a.period*count)*j) = a.cutShift n + (j:Int)*((count:Int)*a.drift) := by
  have he : (n+(a.period*count)*j)/a.period = n/a.period + count*j := by
    rw [Nat.mul_assoc,Nat.add_mul_div_left _ _ hc]
  simp only [cutShift,he,Int.natCast_add,Int.natCast_mul,Int.add_mul]
  rw [Int.mul_comm (count:Int),Int.mul_assoc]

theorem Piece.left_blocks (a : Piece) (count : Nat) (hc : 0 < a.period)
    (n j : Nat) :
    a.leftBound (n+(a.period*count)*j) = a.leftBound n + (j:Int)*((count:Int)*a.drift) := by
  have he : (n+(a.period*count)*j)%a.period = n%a.period := by
    rw [Nat.mul_assoc,Nat.add_mul_mod_self_left]
  simp [leftBound,he,shift_blocks a count hc,Int.add_assoc]

theorem Piece.right_blocks (a : Piece) (count : Nat) (hc : 0 < a.period)
    (n j : Nat) :
    a.rightBound (n+(a.period*count)*j) = a.rightBound n + (j:Int)*((count:Int)*a.drift) := by
  have he : (n+(a.period*count)*j)%a.period = n%a.period := by
    rw [Nat.mul_assoc,Nat.add_mul_mod_self_left]
  simp only [rightBound,he,left_blocks a count hc]
  omega

/-- It suffices to check a single common phase cycle. The two sides move apart
    thereafter; the cut moves with the component on the left. -/
theorem geometry_from_one_cycle (a b : Piece) (pa pb common : Nat) (cut r : Int)
    (hap : 0 < a.period) (hbp : 0 < b.period) (hc : 0 < common)
    (ha : common=a.period*pa) (hb : common=b.period*pb)
    (horder : (pa:Int)*a.drift ≤ (pb:Int)*b.drift)
    (checked : ∀ h<common, a.rightBound h ≤ cut+a.cutShift h-r ∧
       cut+a.cutShift h+r < b.leftBound h) (n : Nat) :
     a.rightBound n ≤ cut+a.cutShift n-r ∧ cut+a.cutShift n+r < b.leftBound n := by
  let h := n%common
  let j := n/common
  have hn : n=h+common*j := (Nat.mod_add_div n common).symm
  have hamove : a.cutShift n = a.cutShift h + (j:Int)*((pa:Int)*a.drift) := by
    rw [show n=h+(a.period*pa)*j by rw [← ha]; exact hn,Piece.shift_blocks a pa hap]
  have haright : a.rightBound n = a.rightBound h + (j:Int)*((pa:Int)*a.drift) := by
    rw [show n=h+(a.period*pa)*j by rw [← ha]; exact hn,Piece.right_blocks a pa hap]
  have hbleft : b.leftBound n = b.leftBound h + (j:Int)*((pb:Int)*b.drift) := by
    rw [show n=h+(b.period*pb)*j by rw [← hb]; exact hn,Piece.left_blocks b pb hbp]
  have hstep := checked h (Nat.mod_lt n hc)
  have hmono := Int.mul_le_mul_of_nonneg_left horder (Int.natCast_nonneg j)
  rw [hamove,haright,hbleft]
  omega

theorem cuts_ordered (b : Piece) (i j r : Int) (n : Nat) (hr : 0 ≤ r)
    (ha : i+r < b.leftBound n) (hb : b.rightBound n ≤ j-r) :
    i ≤ j-r := by
  have hz : b.leftBound n ≤ b.rightBound n := by unfold Piece.rightBound; omega
  omega

def geometryCheck (a b : Piece) (cut r : Int) (base count : Nat) : Bool :=
  (List.range count).all (fun i =>
    let h := base+i
    decide (a.rightBound h ≤ cut+a.cutShift h-r ∧ cut+a.cutShift h+r < b.leftBound h))

theorem geometryCheck_sound (a b : Piece) (cut r : Int) (base count : Nat)
    (ok : geometryCheck a b cut r base count = true)
    (h : Nat) (lo : base ≤ h) (hi : h < base+count) :
    a.rightBound h ≤ cut+a.cutShift h-r ∧ cut+a.cutShift h+r < b.leftBound h := by
  have hk := List.all_eq_true.mp ok (h-base) (List.mem_range.mpr (by omega))
  rw [show base+(h-base)=h by omega] at hk
  exact of_decide_eq_true hk


open WindowCertificate in
theorem finiteExtPacked (a b : Tape) (p l r : Int) (hp : 0 < p) (h : l≤r)
    (al : LeftPeriodic a p l) (bl : LeftPeriodic b p l)
    (ar : RightPeriodic a p r) (br : RightPeriodic b p r)
    (eq : packed a (l-p) (r-l+p+p).toNat = packed b (l-p) (r-l+p+p).toNat) :
    a = b := by
  funext i
  apply finite_ext a b p l r hp h al bl ar br
  intro j hj hk
  let k := (j-(l-p)).toNat
  have hk' : k < (r-l+p+p).toNat := by omega
  have he := congrArg (fun x : Nat => x.testBit k) eq
  simp only [packed_bit, hk', ite_true, show l-p+(k:Int)=j by omega] at he
  exact he

def edgePeriod (s t : Configuration) : Nat :=
  Nat.lcm (Nat.lcm s.left.size s.right.size) (Nat.lcm t.left.size t.right.size)

def edgeLeft (d : Int) : Int := min (-1) (-d)
def edgeRight (s t : Configuration) (d : Int) : Int :=
  max ((s.center.size:Int)+1) ((t.center.size:Int)-d)

open WindowCertificate in
def exactEdgeCheck (s t : Configuration) (d : Int) : Bool :=
  let p := (edgePeriod s t:Int)
  let l := edgeLeft d
  let r := edgeRight s t d
  let len := (r-l+p+p).toNat
  decide s.Valid && decide t.Valid &&
  decide (packedStep len (packed s.tape (l-p-1) (len+2)) =
    packed (shift t.tape d) (l-p) len)

open WindowCertificate in
theorem exact_edge_sound (s t : Configuration) (d : Int)
    (h : exactEdgeCheck s t d = true) : step s.tape = shift t.tape d := by
  simp only [exactEdgeCheck,Bool.and_eq_true] at h
  have hs : s.Valid := of_decide_eq_true h.1.1
  have ht : t.Valid := of_decide_eq_true h.1.2
  let p := edgePeriod s t
  have hp0 : 0<p := Nat.lcm_pos (Nat.lcm_pos hs.1 hs.2) (Nat.lcm_pos ht.1 ht.2)
  have hp : (0:Int)<p := by omega
  have sl : s.left.size∣p := Nat.dvd_trans (Nat.dvd_lcm_left _ _) (Nat.dvd_lcm_left _ _)
  have sr : s.right.size∣p := Nat.dvd_trans (Nat.dvd_lcm_right _ _) (Nat.dvd_lcm_left _ _)
  have tl : t.left.size∣p := Nat.dvd_trans (Nat.dvd_lcm_left _ _) (Nat.dvd_lcm_right _ _)
  have tr : t.right.size∣p := Nat.dvd_trans (Nat.dvd_lcm_right _ _) (Nat.dvd_lcm_right _ _)
  let a := edgeLeft d
  let b := edgeRight s t d
  have ha : a≤(-1) ∧ a≤(-d) := by unfold a edgeLeft; omega
  have hb : (s.center.size:Int)+1≤b ∧ (t.center.size:Int)-d≤b := by unfold b edgeRight; omega
  have he : a ≤ b := by omega
  apply finiteExtPacked (step s.tape) (shift t.tape d) p a b hp he
  · intro i hi
    exact step_left _ _ _ (tape_left s p sl) i (by omega)
  · intro i hi
    exact shift_left _ _ _ _ (tape_left t p tl) i (by omega)
  · intro i hi
    exact step_right _ _ _ (tape_right s p sr) i (by omega)
  · intro i hi
    exact shift_right _ _ _ _ (tape_right t p tr) i (by omega)
  have eq : packedStep (b-a+p+p).toNat (packed s.tape (a-p-1) ((b-a+p+p).toNat+2)) =
      packed (shift t.tape d) (a-p) (b-a+p+p).toNat := of_decide_eq_true h.2
  rw [packedStep_sound,show a-(p:Int)-1+1=a-p by omega] at eq
  exact eq

theorem phase_edge_sound (a : Piece) (n m : Nat) (move : Int)
    (h : exactEdgeCheck (a.config n) (a.config m) (a.origin n-a.origin m-move) = true) :
    step (a.phaseTape n) = shift (a.phaseTape m) (-move) := by
  simp only [Piece.phaseTape,step_shift,exact_edge_sound _ _ _ h,shift_shift]
  congr 1
  omega

theorem phase_edge_zero (a : Piece) (n m : Nat)
    (h : exactEdgeCheck (a.config n) (a.config m) (a.origin n-a.origin m) = true) :
    step (a.phaseTape n) = a.phaseTape m := by
  have hz : shift (a.phaseTape m) (-(0:Int)) = a.phaseTape m := by
    funext i
    simp [shift]
  rw [← hz]
  exact phase_edge_sound a n m 0 (by simpa using h)

theorem safe_phase_of_check (a : Piece) (r : Nat)
    (h : WindowCertificate.packedSafeCheck (a.config r) = true) :
    Safe (a.phaseTape r) :=
  safe_shift (WindowCertificate.packedSafe_sound _ h) _

theorem periodic_background (w : Array Bool) (origin : Int) :
    FullPeriodic (fun i => periodicWord w (i-origin)) w.size := by
  intro i
  change periodicWord w (i+(w.size:Int)-origin) = periodicWord w (i-origin)
  rw [show i+(w.size:Int)-origin=(i-origin)+w.size by omega]
  exact periodicWord_add w w.size (Nat.dvd_refl _) (i-origin)

theorem right_from_strip {a b : Tape} {p near : Int} (hp : 0 < p)
    (ha : RightPeriodic a p near) (hb : FullPeriodic b p)
    (strip : ∀ i, near ≤ i → i < near+p → a i = b i) :
    ∀ x, near ≤ x → a x = b x := by
  have main : ∀ (n : Nat) (i : Int), (i-near).toNat=n → near≤i → a i = b i := by
    intro n i hn hi
    induction n using Nat.strongRecOn generalizing i with
    | ind n ih =>
      by_cases h : i<near+p
      · exact strip _ hi h
      · have hsmall : ((i-p)-near).toNat < n := by omega
        have hh := ih _ hsmall (i-p) rfl (by omega)
        have xa := ha (i-p) (by omega)
        have xb := hb (i-p)
        rw [show i-p+p=i by omega] at xa xb
        exact xa.trans (hh.trans xb.symm)
  exact fun i hi => main _ i rfl hi

theorem left_from_strip {a b : Tape} {p near : Int} (hp : 0 < p)
    (ha : LeftPeriodic a p near) (hb : FullPeriodic b p)
    (strip : ∀ i, near-p ≤ i → i < near → a i = b i) :
    ∀ x, x < near → a x = b x := by
  have main : ∀ (n : Nat) (i : Int), (near-i).toNat=n → i<near → a i = b i := by
    intro n i hn hi
    induction n using Nat.strongRecOn generalizing i with
    | ind n ih =>
      by_cases h : near-p≤i
      · exact strip _ h hi
      · have hsmall : (near-(i+p)).toNat < n := by omega
        have hh := ih _ hsmall (i+p) rfl (by omega)
        have xa := ha (i+p) (by omega)
        have xb := hb i
        rw [show i+p-p=i by omega] at xa
        exact xa.trans (hh.trans xb)
  exact fun i hi => main _ i rfl hi

def agreeCheck (a b : Tape) (l r : Int) : Bool :=
  decide (WindowCertificate.packed a l (r-l).toNat = WindowCertificate.packed b l (r-l).toNat)

theorem agreeCheck_sound (a b : Tape) (l r : Int)
    (h : agreeCheck a b l r = true) (i : Int) (hi : l ≤ i) (hj : i < r) : a i = b i := by
  let j := (i-l).toNat
  have h0 : WindowCertificate.packed a l (r-l).toNat = WindowCertificate.packed b l (r-l).toNat :=
    of_decide_eq_true h
  have h1 := congrArg (fun n : Nat => n.testBit j) h0
  simpa only [WindowCertificate.packed_bit,show j<(r-l).toNat by omega,ite_true,
    show l+(j:Int)=i by omega] using h1

theorem background_right (a : Piece) (w : Array Bool) (origin : Int)
    (hp : 0<w.size) (div : (a.config (0%a.period)).right.size∣w.size)
    (h : agreeCheck (a.stream 0) (fun i => periodicWord w (i-origin))
        (a.rightBound 0) (a.rightBound 0+w.size) = true) :
    ∀ i, a.rightBound 0 ≤ i → a.stream 0 i = periodicWord w (i-origin) := by
  apply right_from_strip (p := w.size) (by omega)
  · exact a.right_periodic _ _ div
  · exact periodic_background w origin
  · exact agreeCheck_sound _ _ _ _ h

theorem background_left (b : Piece) (w : Array Bool) (origin : Int)
    (hp : 0<w.size) (div : (b.config (0%b.period)).left.size∣w.size)
    (h : agreeCheck (b.stream 0) (fun i => periodicWord w (i-origin))
        (b.leftBound 0-w.size) (b.leftBound 0) = true) :
    ∀ i, i < b.leftBound 0 → b.stream 0 i = periodicWord w (i-origin) := by
  apply left_from_strip (p := w.size) (by omega)
  · exact b.left_periodic _ _ div
  · exact periodic_background w origin
  · exact agreeCheck_sound _ _ _ _ h


theorem splice_left_periodic (a b : Tape) (cut x p : Int) (hp : 0 < p) (hcut : x≤cut)
    (h : LeftPeriodic a p x) : LeftPeriodic (splice a b cut) p x := by
  intro i hi
  simp only [splice,show i-p<cut by omega,show i<cut by omega,ite_true]
  exact h i hi

theorem splice_right_periodic (a b : Tape) (cut x p : Int) (hp : 0 < p) (hcut : cut≤x)
    (h : RightPeriodic b p x) : RightPeriodic (splice a b cut) p x := by
  intro i hi
  simp only [splice,show ¬i+p<cut by omega,show ¬i<cut by omega,ite_false]
  exact h i hi

theorem left_shrink (a : Tape) (p l l' : Int) (h : l'≤l)
    (per : LeftPeriodic a p l) : LeftPeriodic a p l' :=
  fun i hi => per i (by omega)

theorem right_shrink (a : Tape) (p r r' : Int) (h : r≤r')
    (per : RightPeriodic a p r) : RightPeriodic a p r' :=
  fun i hi => per i (by omega)

end Rule110.SeparatedPieces
