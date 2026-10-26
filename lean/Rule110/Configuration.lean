import Rule110.Periodic
namespace Rule110

structure PackedWord where
  size : Nat
  bits : Nat
  deriving DecidableEq, Inhabited, Repr

def encodeBits : List Bool → Nat
  | [] => 0
  | b::w => (if b then 1 else 0) + 2*encodeBits w

def PackedWord.ofList (w : List Bool) : PackedWord := ⟨w.length,encodeBits w⟩
def PackedWord.getD (w : PackedWord) (i : Nat) (fallback : Bool) : Bool :=
  if i<w.size then w.bits.testBit i else fallback

theorem encodeBits_get (w : List Bool) (i : Nat) : (encodeBits w).testBit i = w[i]?.getD false := by
  induction w generalizing i with
  | nil => simp [encodeBits]
  | cons b w ih =>
    cases i with
    | zero => cases b <;> simp [encodeBits,Nat.testBit_zero,Nat.add_mod]
    | succ i =>
      rw [Nat.testBit_succ]
      have he : encodeBits (b::w)/2 = encodeBits w := by cases b <;> simp [encodeBits] <;> omega
      rw [he,ih]
      rfl

@[simp] theorem PackedWord.ofList_size (w : List Bool) : (ofList w).size=w.length := rfl

theorem PackedWord.ofList_get (w : List Bool) (i : Nat) :
    (ofList w).getD i false = w[i]?.getD false := by
  simp only [getD,ofList,encodeBits_get]
  split
  · rfl
  · have hn : w[i]? = none := by simp_all
    simp [hn]

structure Configuration where
  left : Array Bool
  center : PackedWord
  right : Array Bool
  deriving DecidableEq, Inhabited, Repr

def Configuration.Valid (s : Configuration) : Prop := 0<s.left.size ∧ 0<s.right.size
instance (s : Configuration) : Decidable s.Valid := by unfold Configuration.Valid; infer_instance

def periodicWord (a : Array Bool) (i : Int) : Bool := a.getD (i % (a.size:Int)).toNat false

def Configuration.tape (s : Configuration) : Tape := fun i =>
  if i<0 then periodicWord s.left i else
  if i<(s.center.size:Int) then s.center.getD i.toNat false
  else periodicWord s.right (i-(s.center.size:Int))

def Configuration.size (s : Configuration) : Nat := s.left.size+s.center.size+s.right.size

theorem periodicWord_add (a : Array Bool) (n : Nat) (hn : a.size∣n) (i : Int) :
    periodicWord a (i+(n:Int)) = periodicWord a i := by
  rcases hn with ⟨k,hk⟩
  simp [periodicWord,hk,Int.natCast_mul,Int.add_emod,Int.mul_emod_right]

theorem periodicWord_sub (a : Array Bool) (n : Nat) (hn : a.size∣n) (i : Int) :
    periodicWord a (i-(n:Int)) = periodicWord a i := by
  have he : i-(n:Int)+(n:Int)=i := by omega
  have hh := periodicWord_add a n hn (i-(n:Int))
  rw [he] at hh
  exact hh.symm

theorem tape_left (s : Configuration) (n : Nat) (hn : s.left.size∣n) :
    LeftPeriodic s.tape n 0 := by
  intro i hi
  have hj : i-(n:Int)<0 := by omega
  simp only [Configuration.tape,hi,hj,ite_true]
  exact periodicWord_sub s.left n hn i

theorem tape_right (s : Configuration) (n : Nat) (hn : s.right.size∣n) :
    RightPeriodic s.tape n s.center.size := by
  intro i hi
  have h0 : ¬ i<0 := by omega
  have h1 : ¬ i<(s.center.size:Int) := by omega
  have h2 : ¬ i+(n:Int)<0 := by omega
  have h3 : ¬ i+(n:Int)<(s.center.size:Int) := by omega
  simp only [Configuration.tape,h0,h1,h2,h3,ite_false]
  have he : i+(n:Int)-(s.center.size:Int)=i-(s.center.size:Int)+(n:Int) := by omega
  rw [he]
  exact periodicWord_add s.right n hn _

theorem match_left (t : Tape) (p a : Int) (h : LeftPeriodic t p a)
    (w : List Bool) (i : Int) (hi : i+(w.length:Int)≤a) :
    matchWord t (i-p) w = matchWord t i w := by
  induction w generalizing i with
  | nil => rfl
  | cons b w ih =>
    have h0 : i<a := by simp only [List.length_cons,Int.natCast_add,Int.natCast_one] at hi; omega
    have h1 : i+1+(w.length:Int)≤a := by simp only [List.length_cons,Int.natCast_add,Int.natCast_one] at hi; omega
    simp only [matchWord,h i h0]
    have he : i-p+1=i+1-p := by omega
    rw [he,ih (i+1) h1]

theorem match_right (t : Tape) (p b : Int) (h : RightPeriodic t p b)
    (w : List Bool) (i : Int) (hi : b≤i) :
    matchWord t (i+p) w = matchWord t i w := by
  induction w generalizing i with
  | nil => rfl
  | cons bit w ih =>
    simp only [matchWord,h i hi]
    have he : i+p+1=i+1+p := by omega
    rw [he,ih (i+1) (by omega)]

end Rule110
