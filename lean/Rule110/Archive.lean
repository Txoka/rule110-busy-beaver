import Rule110.Machine
import Rule110.WindowPrefix

namespace Rule110.Archive
open Rule110.WindowCertificate

theorem packedSafe_implies_safeCheck (s : Configuration) (h : packedSafeCheck s = true) :
    safeCheck s = true := by
  have hs := packedSafe_sound s h
  simp only [packedSafeCheck, Bool.and_eq_true] at h
  simp only [safeCheck, Bool.and_eq_true, intervalCheck]
  refine ⟨h.1, List.all_eq_true.mpr ?_⟩
  intro j hj
  cases eq : matchWord s.tape (-14-(s.left.size*s.right.size:Int)+j) H with
  | false => rfl
  | true => exact False.elim (hs ⟨_, eq⟩)

theorem packedEdge_implies_stepCheck (s t : Configuration) (d : Int)
    (h : packedEdgeCheck s t d = true) : stepCheck s t d = true := by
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

def fastProgressCheck (g : Graph) (n : Node) (expected : Option Nat) : Bool :=
  packedSafeCheck n.state && decide (n.next < g.count) &&
    packedEdgeCheck n.state (g.node n.next).state n.delta &&
    decide ((g.node n.next).label = expected)

theorem fastProgress_sound (g : Graph) (n : Node) (e : Option Nat)
    (h : fastProgressCheck g n e = true) : progressCheck g n e = true := by
  simp only [fastProgressCheck, Bool.and_eq_true] at h
  simp only [progressCheck, Bool.and_eq_true]
  exact ⟨⟨⟨packedSafe_implies_safeCheck _ h.1.1.1,h.1.1.2⟩,
            packedEdge_implies_stepCheck _ _ _ h.1.2⟩, h.2⟩

def fastNodeCheck (g : Graph) (i : Nat) : Bool :=
  let n := g.node i
  match n.label with
  | none => fastProgressCheck g n none
  | some 0 => decide n.state.Valid && matchWord n.state.tape n.hitPosition H
  | some (k+1) => fastProgressCheck g n (some k)

theorem fastNode_sound (g : Graph) (i : Nat) (h : fastNodeCheck g i = true) :
    nodeCheck g i = true := by
  cases e : (g.node i).label with
  | none =>
    simp only [nodeCheck, e]
    apply fastProgress_sound
    simpa only [fastNodeCheck, e] using h
  | some k =>
    cases k with
    | zero => simpa only [fastNodeCheck, nodeCheck, e] using h
    | succ k =>
      simp only [nodeCheck, e]
      apply fastProgress_sound
      simpa only [fastNodeCheck, e] using h

def fastPageCheck (g : Graph) (page : Nat) : Bool :=
  (List.range (min 128 (g.count-128*page))).all (fun j => fastNodeCheck g (128*page+j))

theorem fastPages_sound (g : Graph)
    (h : ∀ p < (g.count+127)/128, fastPageCheck g p = true) : GraphOK g := by
  intro i
  have hi := i.isLt
  have hp : i.val/128<(g.count+127)/128 := by omega
  have hj : i.val%128<min 128 (g.count-128*(i.val/128)) := by omega
  have hn := List.all_eq_true.mp (h (i.val/128) hp) _ (List.mem_range.mpr hj)
  have he : 128*(i.val/128)+i.val%128=i.val := by omega
  rw [he] at hn
  exact fastNode_sound g i hn

inductive Location
  | graph (index : Nat)
  | leaf (index : Nat)
  deriving Inhabited

def checkCase (g : Graph) (leaves : Array Machine)
    (m : Machine) (p : Location) (bound : Nat) : Bool :=
  match p with
  | .graph i => decide (i < g.count) && decide ((g.node i).state = m.config) &&
      match (g.node i).label with
      | none => true
      | some n => decide (n ≤ bound)
  | .leaf i => decide (i < leaves.size) && decide (leaves[i]? = some m)

def checkSplit (g : Graph) (leaves : Array Machine)
    (pick : Machine → Location) (n a c bound : Nat) : Bool :=
  (words n).all (fun w =>
    let m := Machine.decode w a c
    checkCase g leaves m (pick m) bound)

def CheckedLeaves (leaves : Array Machine) : Prop :=
  ∀ i : Fin leaves.size, Nonhalting leaves[i].tape

structure NonhaltingCase where
  machine : Machine
  sound : Nonhalting machine.tape

theorem checkedLeaves_of_match (leaves : Array Machine) (proofs : Array NonhaltingCase)
    (matchProofs : proofs.map NonhaltingCase.machine = leaves) : CheckedLeaves leaves := by
  intro i
  have hp : i.val < proofs.size := by
    have sz := congrArg Array.size matchProofs
    rw [Array.size_map] at sz
    exact sz.symm ▸ i.isLt
  have hh := congrArg (fun arr : Array Machine => arr[i.val]?) matchProofs
  rw [Array.getElem?_map, Array.getElem?_eq_getElem hp, Array.getElem?_eq_getElem i.isLt] at hh
  have eq : (proofs[i.val]'hp).machine = leaves[i] := Option.some.inj hh
  rw [← eq]
  exact proofs[i.val].sound

theorem checkCase_sound (g : VerifiedGraph) (leaves : Array Machine)
    (hl : CheckedLeaves leaves) (m : Machine) (p : Location) (b : Nat)
    (h : checkCase g.toGraph leaves m p b = true) : ∀ t, HaltsAt m.tape t → t ≤ b := by
  cases p with
  | graph i =>
    have h' : checkBound g m.config i b = true := h
    have hh := checkBound_sound g m.config i b h'
    rw [Machine.config_tape] at hh
    exact hh
  | leaf i =>
    simp only [checkCase, Bool.and_eq_true] at h
    have hi : i < leaves.size := of_decide_eq_true h.1
    have hm : leaves[i]? = some m := of_decide_eq_true h.2
    rw [Array.getElem?_eq_getElem hi] at hm
    have he : leaves[i] = m := Option.some.inj hm
    intro t ht
    have hnone : Nonhalting leaves[i].tape := hl ⟨i,hi⟩
    rw [he] at hnone
    exact False.elim (hnone t ht.1)

theorem upper_of_checked_splits (g : VerifiedGraph) (leaves : Array Machine)
    (pick : Machine → Location) (n b : Nat)
    (cover : ∀ a c, 0 < a → a + c < n → checkSplit g.toGraph leaves pick n a c b = true)
    (hl : CheckedLeaves leaves) : UpperBound n b := by
  intro m hm hn
  have ha := hm.1
  have hr := hm.2
  have hac : m.left.length + m.center.length < n := by
    unfold Machine.size at hn
    omega
  have hlen : m.encode.length = n := by
    simpa [Machine.encode, Machine.size, Nat.add_assoc] using hn
  have hw : m.encode ∈ words n := by rw [← hlen]; exact mem_words _
  have ok := List.all_eq_true.mp (cover m.left.length m.center.length ha hac) m.encode hw
  rw [Machine.decode_encode] at ok
  exact checkCase_sound g leaves hl m (pick m) b ok

theorem exact_of_checked_archive (g : VerifiedGraph) (leaves : Array Machine)
    (pick : Machine → Location) (n b : Nat)
    (cover : ∀ a c, 0 < a → a + c < n → checkSplit g.toGraph leaves pick n a c b = true)
    (hl : CheckedLeaves leaves) (w : Machine) (wv : w.Valid) (wn : w.size = n)
    (i : Fin g.count) (isWitness : (g.node i.val).state = w.config)
    (haltsAtBound : (g.node i.val).label = some b) : ExactValue n b := by
  refine ⟨upper_of_checked_splits g leaves pick n b cover hl, w, wv, wn, ?_⟩
  have ht := graph_halts g.toGraph g.valid b i haltsAtBound
  rw [isWitness, Machine.config_tape] at ht
  exact ht

end Rule110.Archive
