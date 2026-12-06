import Rule110.WindowPrefix

namespace Rule110.TreeWindow
open Rule110.WindowCertificate

/-- Kernel reductions follow a tree path without reducing a whole array
    literal or its toList on each individual lookup. Ordering is an exporter
    optimization: successful membership is always justified by exact equality. -/
inductive Tree where
  | none
  | node (key : Nat) (left right : Tree)
  deriving Inhabited

def Tree.has (x : Nat) : Tree → Bool
  | .none => false
  | .node y l r => if x<y then l.has x else if y<x then r.has x else true

def Tree.keys : Tree → List Nat
  | .none => []
  | .node y l r => y :: (l.keys ++ r.keys)

theorem Tree.has_mem {x : Nat} {t : Tree} (h : t.has x = true) : x ∈ t.keys := by
  induction t with
  | none => simp [Tree.has] at h
  | node y l r lh rh =>
    simp only [Tree.has] at h
    split at h
    · simp [Tree.keys, lh h]
    · rename_i hxy
      split at h
      · simp [Tree.keys, rh h]
      · rename_i hyx
        have eq : x=y := by omega
        simp [Tree.keys,eq]

abbrev BTable := Nat → Nat → Tree
def admits (rows : BTable) (phase key : Nat) : Bool := (rows phase (bucket key)).has key

def validWindow (rows : BTable) (k phase : Nat) (t : Tape) : Prop :=
  ∀ i : Int, admits rows phase (packed t i k) = true

def treeRowCheck (rows : BTable) (k period phase key : Nat) : Bool :=
  decide (key % 2^H.length ≠ encodeBits H) &&
    [false,true].all (fun a =>
      [false,true].all (fun b =>
        let w := extendBits key k a b
        if admits rows phase ((w >>> 1) % 2^k) &&
           admits rows phase ((w >>> 2) % 2^k) then
          admits rows ((phase+1)%period) (packedStep k w)
        else true))

def treeBucketCheck (rows : BTable) (k period phase b : Nat) : Bool :=
  (rows phase b).keys.all (treeRowCheck rows k period phase)

def treeBatchCheck (rows : BTable) (k period phase start count : Nat) : Bool :=
  (List.range count).all (fun d => treeBucketCheck rows k period phase (start+d))

theorem treeBatch_sound {rows : BTable} {k period phase start count b : Nat}
    (h : treeBatchCheck rows k period phase start count = true)
    (lo : start≤b) (hi : b<start+count) :
    treeBucketCheck rows k period phase b = true := by
  have he : start + (b-start) = b := by omega
  have h := List.all_eq_true.mp h (b-start) (List.mem_range.mpr (by omega))
  simpa only [he] using h

def TreeChecked (rows : BTable) (k period : Nat) : Prop :=
  ∀ phase : Nat, phase < period → ∀ b : Nat, b < bucketCount →
    treeBucketCheck rows k period phase b = true

theorem tree_checked_word {rows : BTable} {k period phase key : Nat}
    (h : TreeChecked rows k period) (hp : phase<period) (m : admits rows phase key = true) :
    treeRowCheck rows k period phase key = true := by
  have hb : bucket key < bucketCount := Nat.mod_lt _ (by decide)
  exact List.all_eq_true.mp (h phase hp (bucket key) hb) key (Tree.has_mem m)

theorem tree_safety {rows : BTable} {k period phase : Nat} {t : Tape}
    (h : TreeChecked rows k period) (hk : H.length≤k) (hp : phase<period)
    (g : validWindow rows k phase t) : Safe t := by
  rintro ⟨i,hi⟩
  have hc := tree_checked_word h hp (g i)
  have hpre : packed t i H.length = encodeBits H :=
     congrArg encodeBits ((match_word t i H).mp hi)
  have he : packed t i k % 2^H.length = packed t i H.length := by
    simpa using packed_crop t i k H.length 0 (by omega)
  simp [treeRowCheck,he,hpre] at hc

theorem tree_forward {rows : BTable} {k period phase : Nat} {t : Tape}
    (h : TreeChecked rows k period) (hp : phase<period)
    (g : validWindow rows k phase t) :
    validWindow rows k ((phase+1)%period) (step t) := by
  intro i
  let j := i-1
  have hc := tree_checked_word h hp (g j)
  simp only [treeRowCheck, Bool.and_eq_true] at hc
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
  have g1 : admits rows phase (packed t (j+1) k) = true := g (j+1)
  have g2 : admits rows phase (packed t (j+2) k) = true := g (j+2)
  change admits rows ((phase+1)%period) (packed (step t) i k) = true
  simp [h1,h2,hs,g1,g2] at hh
  exact hh

theorem tree_nonhalting {rows : BTable} {k period phase : Nat} {t : Tape}
    (h : TreeChecked rows k period) (hk : H.length≤k) (hp : phase<period)
    (g : validWindow rows k phase t) : Nonhalting t := by
  intro n
  induction n generalizing phase t with
  | zero => exact tree_safety h hk hp g
  | succ n ih =>
    rw [run_succ_start]
    exact ih (Nat.mod_lt _ (by omega)) (tree_forward h hp g)

def treeEntryCheck (rows : BTable) (k phase : Nat) (s : Configuration) : Bool :=
  let p := s.left.size*s.right.size
  let lo := -(k:Int)-(p:Int)
  let hi := (s.center.size:Int)+(p:Int)
  let span := (hi-lo).toNat
  let word := packed s.tape lo (span+k)
  decide s.Valid && (List.range span).all (fun (j : Nat) =>
    admits rows phase ((word >>> j) % 2^k))

theorem treeEntry_sound {rows : BTable} {k phase : Nat} {s : Configuration}
    (h : treeEntryCheck rows k phase s = true) : validWindow rows k phase s.tape := by
  simp only [treeEntryCheck,Bool.and_eq_true] at h
  have hv : s.Valid := of_decide_eq_true h.1
  let p := s.left.size*s.right.size
  have hp : 0<(p:Int) := by exact_mod_cast Nat.mul_pos hv.1 hv.2
  have hl : s.left.size∣p := ⟨s.right.size,rfl⟩
  have hr : s.right.size∣p := ⟨s.left.size,Nat.mul_comm _ _⟩
  let f := fun i => admits rows phase (packed s.tape i k)
  have fl : LeftPeriodic f p (-(k:Int)) := by
    intro i hi
    have eq := window_left s.tape p 0 (tape_left s p hl) k i (by omega)
    simp [f,packed,eq]
  have fr : RightPeriodic f p s.center.size := by
    intro i hi
    have eq := window_right s.tape p s.center.size (tape_right s p hr) k i hi
    simp [f,packed,eq]
  apply finite_ext f (fun _ => true) p (-(k:Int)) s.center.size hp (by omega)
    fl (by intro i hi; rfl) fr (by intro i hi; rfl)
  intro i lo hi
  let start := -(k:Int)-(p:Int)
  let span := ((s.center.size:Int)+p-start).toNat
  let j := (i-start).toNat
  have nj : j<span := by dsimp [j,start,span] at *; omega
  have ji : start+(j:Int)=i := by dsimp [j,start] at *; omega
  have checked := List.all_eq_true.mp h.2 j (List.mem_range.mpr nj)
  change admits rows phase (((packed s.tape start (span+k)) >>> j) % 2^k)=true at checked
  rw [packed_crop s.tape start (span+k) k j (by omega),ji] at checked
  exact checked

end Rule110.TreeWindow
