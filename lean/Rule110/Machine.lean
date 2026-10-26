import Rule110.Graph
namespace Rule110

structure Machine where
  left : List Bool
  center : List Bool
  right : List Bool
  deriving DecidableEq, Inhabited, Repr

def Machine.Valid (m : Machine) : Prop := 0<m.left.length ∧ 0<m.right.length
instance (m : Machine) : Decidable m.Valid := by unfold Machine.Valid; infer_instance

def Machine.size (m : Machine) : Nat := m.left.length+m.center.length+m.right.length

def Machine.config (m : Machine) : Configuration := ⟨m.left.toArray,PackedWord.ofList m.center,m.right.toArray⟩

def Machine.tape (m : Machine) : Tape := fun i =>
  if i<0 then periodicWord m.left.toArray i else
  if i<(m.center.length:Int) then m.center[i.toNat]?.getD false
  else periodicWord m.right.toArray (i-(m.center.length:Int))

theorem Machine.config_tape (m : Machine) : m.config.tape=m.tape := by
  funext i
  simp only [Machine.config,Configuration.tape,Machine.tape,PackedWord.ofList_size,PackedWord.ofList_get]

def Machine.encode (m : Machine) : List Bool := m.left++m.center++m.right

def Machine.decode (w : List Bool) (a c : Nat) : Machine :=
  ⟨w.take a,(w.drop a).take c,w.drop (a+c)⟩

theorem Machine.decode_encode (m : Machine) : decode m.encode m.left.length m.center.length=m := by
  cases m with
  | mk l c r =>
    simp [decode,encode,List.drop_append]

def words : Nat → List (List Bool)
  | 0 => [[]]
  | n+1 => (words n).flatMap (fun w => [false::w,true::w])

theorem mem_words (w : List Bool) : w∈words w.length := by
  induction w with
  | nil => simp [words]
  | cons b w ih =>
    simp only [List.length_cons,words,List.mem_flatMap]
    refine ⟨w,ih,?_⟩
    cases b <;> simp

def checkAll (g : VerifiedGraph) (pick : Machine → Nat) (n bound : Nat) : Bool :=
  (List.range n).all (fun a => (List.range (n-a)).all (fun c =>
    (words n).all (fun w => if a=0 then true else
      let m := Machine.decode w a c
      checkBound g m.config (pick m) bound)))

def UpperBound (n bound : Nat) : Prop := ∀ m : Machine, m.Valid → m.size=n → ∀ t, HaltsAt m.tape t → t≤bound

theorem checkAll_sound (g : VerifiedGraph) (pick : Machine → Nat) (n bound : Nat)
    (h : checkAll g pick n bound = true) : UpperBound n bound := by
  intro m hm hn t ht
  have hr : 0<m.right.length := hm.2
  have hl : m.left.length<n := by unfold Machine.size at hn; omega
  have hc : m.center.length<n-m.left.length := by unfold Machine.size at hn; omega
  have hlen : m.encode.length=n := by simpa [Machine.encode,Machine.size,Nat.add_assoc] using hn
  have hw : m.encode∈words n := by rw [← hlen]; exact mem_words _
  have ha := List.all_eq_true.mp h _ (List.mem_range.mpr hl)
  have hb := List.all_eq_true.mp ha _ (List.mem_range.mpr hc)
  have hh := List.all_eq_true.mp hb _ hw
  have h0 : ¬ m.left.length=0 := by have := hm.1; omega
  simp only [h0,ite_false,Machine.decode_encode] at hh
  have hout := checkBound_sound g m.config (pick m) bound hh t
  rw [Machine.config_tape] at hout
  exact hout ht

def ExactValue (n bound : Nat) : Prop := UpperBound n bound ∧ ∃ m : Machine, m.Valid ∧ m.size=n ∧ HaltsAt m.tape bound

theorem exactValue_of_checks (g : VerifiedGraph) (pick : Machine → Nat) (n bound : Nat)
    (h : checkAll g pick n bound = true) (m : Machine) (hm : m.Valid) (hs : m.size=n)
    (i : Fin g.count) (hi : (g.node i.val).state=m.config) (hl : (g.node i.val).label=some bound) : ExactValue n bound := by
  refine ⟨checkAll_sound g pick n bound h,m,hm,hs,?_⟩
  have hh := graph_halts g.toGraph g.valid bound i hl
  rw [hi,Machine.config_tape] at hh
  exact hh
end Rule110
