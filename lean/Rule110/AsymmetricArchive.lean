import Rule110.Archive

namespace Rule110.Archive
open Rule110.WindowCertificate

/-- Left and right tails may require different common periods. -/
theorem finite_ext_asymmetric (f g : Int → Bool) (p q a b : Int) (hp : 0<p) (hq : 0<q) (hab : a≤b)
    (fl : LeftPeriodic f p a) (gl : LeftPeriodic g p a)
    (fr : RightPeriodic f q b) (gr : RightPeriodic g q b)
    (inside : ∀ i, a-p≤i → i<b+q → f i = g i) : ∀ i, f i = g i := by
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
      by_cases hnear : i<b+q
      · exact inside i (by omega) hnear
      · have hj : b≤i-q := by omega
        have hsmall : ((i-q)-b).toNat<n := by omega
        have hh := ih _ hsmall (i-q) rfl hj
        have hf := fr (i-q) hj
        have hg := gr (i-q) hj
        have hs : i-q+q=i := by omega
        rw [hs] at hf hg
        exact hf.trans (hh.trans hg.symm)
  intro i
  by_cases hl : i<a
  · exact left _ i rfl hl
  · by_cases hr : i<b
    · exact inside i (by omega) (by omega)
    · exact right _ i rfl (by omega)

/-- The two pairs of tails have independent least common periods. -/
def leftPeriod (s t : Configuration) : Nat := Nat.lcm s.left.size t.left.size
def rightPeriod (s t : Configuration) : Nat := Nat.lcm s.right.size t.right.size
def asymLo (s t : Configuration) (d : Int) : Int := min (-1) (-d) - (leftPeriod s t : Int)
def asymHi (s t : Configuration) (d : Int) : Int :=
  max ((s.center.size : Int)+1) ((t.center.size : Int)-d) + (rightPeriod s t : Int)

def asymEdgeCheck (s t : Configuration) (d : Int) : Bool :=
  let lo := asymLo s t d
  let k := (asymHi s t d - lo).toNat
  decide s.Valid && decide t.Valid &&
    decide (packedStep k (packed s.tape (lo-1) (k+2)) = packed t.tape (lo+d) k)

theorem asymEdge_equality (s t : Configuration) (d : Int)
    (h : asymEdgeCheck s t d = true) : ∀ i, step s.tape i = t.tape (i+d) := by
  simp only [asymEdgeCheck, Bool.and_eq_true] at h
  have hs : s.Valid := of_decide_eq_true h.1.1
  have ht : t.Valid := of_decide_eq_true h.1.2
  let p := leftPeriod s t
  let q := rightPeriod s t
  have hp0 : 0 < p := Nat.lcm_pos hs.1 ht.1
  have hq0 : 0 < q := Nat.lcm_pos hs.2 ht.2
  have hp : 0 < (p : Int) := by omega
  have hq : 0 < (q : Int) := by omega
  let a : Int := min (-1) (-d)
  let b : Int := max ((s.center.size:Int)+1) ((t.center.size:Int)-d)
  have ha : a≤(-1) ∧ a≤(-d) := by omega
  have hb : (s.center.size:Int)+1≤b ∧ (t.center.size:Int)-d≤b := by omega
  have fl : LeftPeriodic (step s.tape) p a := by
    intro i hi
    exact step_left s.tape p 0 (tape_left s p (Nat.dvd_lcm_left _ _)) i (by omega)
  have fr : RightPeriodic (step s.tape) q b := by
    intro i hi
    exact step_right s.tape q s.center.size (tape_right s q (Nat.dvd_lcm_left _ _)) i (by omega)
  have gl : LeftPeriodic (shift t.tape d) p a := by
    intro i hi
    exact shift_left t.tape p 0 d (tape_left t p (Nat.dvd_lcm_right _ _)) i (by omega)
  have gr : RightPeriodic (shift t.tape d) q b := by
    intro i hi
    exact shift_right t.tape q t.center.size d (tape_right t q (Nat.dvd_lcm_right _ _)) i (by omega)
  apply finite_ext_asymmetric (step s.tape) (shift t.tape d) p q a b hp hq (by omega) fl gl fr gr
  intro i hi hj
  let lo := asymLo s t d
  let k := (asymHi s t d - lo).toNat
  change lo ≤ i at hi
  change i < asymHi s t d at hj
  have he : packedStep k (packed s.tape (lo-1) (k+2)) = packed t.tape (lo+d) k :=
    of_decide_eq_true h.2
  rw [packedStep_sound,show lo-1+1=lo by omega] at he
  let j := (i-lo).toNat
  have hidx : lo+(j:Int)=i := by omega
  have hjk : j < k := by omega
  have hw := congrArg (fun z : Nat => z.testBit j) he
  have idx : lo+d+(j:Int)=i+d := by omega
  simpa only [packed_bit, hjk, hidx, idx, shift, ite_true] using hw

theorem asymEdge_implies_stepCheck (s t : Configuration) (d : Int)
    (h : asymEdgeCheck s t d = true) : stepCheck s t d = true := by
  have equality := asymEdge_equality _ _ _ h
  simp only [asymEdgeCheck, Bool.and_eq_true] at h
  simp only [stepCheck, Bool.and_eq_true, intervalCheck]
  exact ⟨h.1, List.all_eq_true.mpr (fun j _ => decide_eq_true (equality _))⟩

def asymProgressCheck (g : Graph) (n : Node) (expected : Option Nat) : Bool :=
  packedSafeCheck n.state && decide (n.next < g.count) &&
    asymEdgeCheck n.state (g.node n.next).state n.delta &&
    decide ((g.node n.next).label = expected)

theorem asymProgress_sound (g : Graph) (n : Node) (e : Option Nat)
    (h : asymProgressCheck g n e = true) : progressCheck g n e = true := by
  simp only [asymProgressCheck, Bool.and_eq_true] at h
  simp only [progressCheck, Bool.and_eq_true]
  exact ⟨⟨⟨packedSafe_implies_safeCheck _ h.1.1.1,h.1.1.2⟩,
            asymEdge_implies_stepCheck _ _ _ h.1.2⟩, h.2⟩

def asymNodeCheck (g : Graph) (i : Nat) : Bool :=
  let n := g.node i
  match n.label with
  | none => asymProgressCheck g n none
  | some 0 => decide n.state.Valid && matchWord n.state.tape n.hitPosition H
  | some (k+1) => asymProgressCheck g n (some k)

theorem asymNode_sound (g : Graph) (i : Nat) (h : asymNodeCheck g i = true) :
    nodeCheck g i = true := by
  cases e : (g.node i).label with
  | none =>
    simp only [nodeCheck, e]
    apply asymProgress_sound
    simpa only [asymNodeCheck, e] using h
  | some k =>
    cases k with
    | zero => simpa only [asymNodeCheck, nodeCheck, e] using h
    | succ k =>
      simp only [nodeCheck, e]
      apply asymProgress_sound
      simpa only [asymNodeCheck, e] using h



/-- Legacy packed checker implication allows the shorter checks to use the
same page-level theorem and keeps existing checked pages reusable. -/
theorem asymEdge_implies_packedEdgeCheck (s t : Configuration) (d : Int)
    (h : asymEdgeCheck s t d = true) : packedEdgeCheck s t d = true := by
  have equality := asymEdge_equality _ _ _ h
  simp only [asymEdgeCheck, Bool.and_eq_true] at h
  simp only [packedEdgeCheck, Bool.and_eq_true]
  refine ⟨h.1, decide_eq_true ?_⟩
  let lo := stepLo s t d
  let k := (stepHi s t d - lo).toNat
  change packedStep k (packed s.tape (lo-1) (k+2)) = packed t.tape (lo+d) k
  rw [packedStep_sound,show lo-1+1=lo by omega]
  apply Nat.eq_of_testBit_eq
  intro j
  have index : lo+d+(j:Int) = lo+j+d := by omega
  by_cases hj : j < k
  · simpa only [packed_bit, hj, ite_true, index] using equality (lo+j)
  · simp only [packed_bit, hj, ite_false]

theorem asymProgress_implies_fastProgress (g : Graph) (n : Node) (e : Option Nat)
    (h : asymProgressCheck g n e = true) : fastProgressCheck g n e = true := by
  simp only [asymProgressCheck, Bool.and_eq_true] at h
  simp only [fastProgressCheck, Bool.and_eq_true]
  exact ⟨⟨⟨h.1.1.1,h.1.1.2⟩,asymEdge_implies_packedEdgeCheck _ _ _ h.1.2⟩,h.2⟩

theorem asymNode_implies_fastNode (g : Graph) (i : Nat) (h : asymNodeCheck g i = true) :
    fastNodeCheck g i = true := by
  cases e : (g.node i).label with
  | none =>
    simp only [fastNodeCheck, e]
    apply asymProgress_implies_fastProgress
    simpa only [asymNodeCheck, e] using h
  | some k =>
    cases k with
    | zero => simpa only [asymNodeCheck, fastNodeCheck, e] using h
    | succ k =>
      simp only [fastNodeCheck, e]
      apply asymProgress_implies_fastProgress
      simpa only [asymNodeCheck, e] using h

#print axioms asymNode_sound
#print axioms asymNode_implies_fastNode


def asymBlockCheck (g : Graph) (page offset count : Nat) : Bool :=
  (List.range count).all (fun j => asymNodeCheck g (128 * page + offset + j))

/-- The conclusion unfolds to the already generated fastBlockCheck goal. -/
theorem asymBlock_implies_legacy (g : Graph) (page offset count : Nat)
    (h : asymBlockCheck g page offset count = true) :
    (List.range count).all (fun j => fastNodeCheck g (128 * page + offset + j)) = true := by
  apply List.all_eq_true.mpr
  intro j hj
  exact asymNode_implies_fastNode _ _ (List.all_eq_true.mp h j hj)

#print axioms asymBlock_implies_legacy

end Rule110.Archive
