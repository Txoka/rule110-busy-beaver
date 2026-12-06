import Rule110.FiniteCheck
namespace Rule110

structure Node where
  state : Configuration
  next : Nat
  delta : Int
  label : Option Nat
  hitPosition : Int := 0
  deriving Inhabited

/-- The proof only needs indexed access, not an array representation. A generated
    balanced dispatcher lets the kernel reduce one path instead of a full array. -/
structure Graph where
  node : Nat → Node
  count : Nat
  deriving Inhabited

def Graph.ofPages (pages : Array (Array Node)) (count : Nat) : Graph :=
  ⟨fun i => (pages.getD (i/128) #[]).getD (i%128) default, count⟩

def progressCheck (g : Graph) (n : Node) (expected : Option Nat) : Bool :=
  safeCheck n.state && decide (n.next<g.count) &&
    stepCheck n.state (g.node n.next).state n.delta && decide ((g.node n.next).label=expected)

def nodeCheck (g : Graph) (i : Nat) : Bool :=
  let n := g.node i
  match n.label with
  | none => progressCheck g n none
  | some 0 => decide n.state.Valid && matchWord n.state.tape n.hitPosition H
  | some (k+1) => progressCheck g n (some k)

def GraphOK (g : Graph) : Prop := ∀ i : Fin g.count, nodeCheck g i.val = true
instance (g : Graph) : Decidable (GraphOK g) := by unfold GraphOK; infer_instance

def pageCheck (g : Graph) (page : Nat) : Bool :=
  (List.range (min 128 (g.count-128*page))).all (fun j => nodeCheck g (128*page+j))

def graphCheck (g : Graph) : Bool :=
  (List.range ((g.count+127)/128)).all (pageCheck g)

theorem graphCheck_sound (g : Graph) (h : graphCheck g = true) : GraphOK g := by
  intro i
  have hi := i.isLt
  have hp : i.val/128<(g.count+127)/128 := by omega
  have hj : i.val%128<min 128 (g.count-128*(i.val/128)) := by omega
  have hpage := List.all_eq_true.mp h _ (List.mem_range.mpr hp)
  have hnode := List.all_eq_true.mp hpage _ (List.mem_range.mpr hj)
  have he : 128*(i.val/128)+i.val%128=i.val := by omega
  simpa only [he] using hnode

structure VerifiedGraph extends Graph where
  valid : GraphOK toGraph

theorem progressCheck_sound (g : Graph) (n : Node) (expected : Option Nat)
    (h : progressCheck g n expected = true) :
    Safe n.state.tape ∧ n.next<g.count ∧
      ShiftEq (step n.state.tape) (g.node n.next).state.tape ∧ (g.node n.next).label=expected := by
  simp only [progressCheck,Bool.and_eq_true] at h
  exact ⟨safeCheck_sound _ h.1.1.1,of_decide_eq_true h.1.1.2,stepCheck_sound _ _ _ h.1.2,of_decide_eq_true h.2⟩

theorem graph_nonhalting (g : Graph) (hg : GraphOK g) (i : Fin g.count)
    (hl : (g.node i.val).label=none) : Nonhalting (g.node i.val).state.tape := by
  have hall : ∀ n (i : Fin g.count), (g.node i.val).label=none → Safe (run n (g.node i.val).state.tape) := by
    intro n
    induction n with
    | zero =>
      intro i hl
      have hp := progressCheck_sound g (g.node i.val) none (by simpa only [nodeCheck,hl] using hg i)
      exact hp.1
    | succ n ih =>
      intro i hl
      have hp := progressCheck_sound g (g.node i.val) none (by simpa only [nodeCheck,hl] using hg i)
      have ht := ih ⟨(g.node i.val).next,hp.2.1⟩ hp.2.2.2
      rw [run_succ_start]
      intro hh
      exact ht ((contains_respects (run_respects hp.2.2.1 n)).mp hh)
  intro n
  exact hall n i hl

theorem graph_halts (g : Graph) (hg : GraphOK g) (time : Nat)
    (i : Fin g.count) (hl : (g.node i.val).label=some time) : HaltsAt (g.node i.val).state.tape time := by
  induction time generalizing i with
  | zero =>
    have hh : matchWord (g.node i.val).state.tape (g.node i.val).hitPosition H = true := by
      have h := hg i
      simp only [nodeCheck,hl,Bool.and_eq_true] at h
      exact h.2
    exact ⟨⟨(g.node i.val).hitPosition,hh⟩,by intro m hm; omega⟩
  | succ n ih =>
    have hp := progressCheck_sound g (g.node i.val) (some n) (by simpa only [nodeCheck,hl] using hg i)
    have ht := ih ⟨(g.node i.val).next,hp.2.1⟩ hp.2.2.2
    refine ⟨?_,?_⟩
    · rw [run_succ_start]
      exact (contains_respects (run_respects hp.2.2.1 n)).mpr ht.1
    · intro m hm
      cases m with
      | zero => exact hp.1
      | succ m =>
        rw [run_succ_start]
        intro hh
        exact ht.2 m (by omega) ((contains_respects (run_respects hp.2.2.1 m)).mp hh)

/-- Every label is an independently justified upper bound or nonhalting proof. -/
def checkBound (g : VerifiedGraph) (s : Configuration) (index bound : Nat) : Bool :=
  decide (index<g.count) && decide ((g.node index).state=s) &&
    match (g.node index).label with
    | none => true
    | some n => decide (n≤bound)

theorem checkBound_sound (g : VerifiedGraph) (s : Configuration) (index bound : Nat)
    (h : checkBound g s index bound = true) : ∀ n, HaltsAt s.tape n → n≤bound := by
  simp only [checkBound,Bool.and_eq_true] at h
  have hi : index<g.count := of_decide_eq_true h.1.1
  have hs : (g.node index).state=s := of_decide_eq_true h.1.2
  cases hl : (g.node index).label with
  | none =>
    have hn := graph_nonhalting g.toGraph g.valid ⟨index,hi⟩ hl
    rw [hs] at hn
    intro n hh
    exact False.elim (hn n hh.1)
  | some t =>
    have hb : t≤bound := of_decide_eq_true (by simpa only [hl] using h.2)
    have ht := graph_halts g.toGraph g.valid t ⟨index,hi⟩ hl
    rw [hs] at ht
    intro n hn
    exact Nat.le_trans (first_halt_le s.tape t n ht.1 hn) hb
end Rule110
