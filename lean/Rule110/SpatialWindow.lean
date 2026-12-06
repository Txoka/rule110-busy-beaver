import Rule110.TreeWindow

namespace Rule110.SpatialWindow
open Rule110.WindowCertificate Rule110.TreeWindow

def residue (x : Int) (s : Nat) : Nat := (x % (s:Int)).toNat

theorem residue_lt (x : Int) {s : Nat} (hs : 0<s) : residue x s < s := by
  have hp : (0:Int)<(s:Int) := by omega
  have h := Int.emod_lt_of_pos x hp
  have nonneg := Int.emod_nonneg x (by omega : (s:Int)≠0)
  unfold residue
  omega

theorem residue_add (x : Int) (j : Nat) {s : Nat} (hs : 0<s) :
    (residue x s+j)%s=residue (x+j) s := by
  have f : ∀ a : Int, ((residue a s : Nat):Int)=a%(s:Int) := by
    intro a
    exact Int.toNat_of_nonneg (Int.emod_nonneg a (by omega))
  apply Int.ofNat_inj.mp
  rw [← Int.ofNat_mod_ofNat,Int.natCast_add,f,f,Int.add_emod,Int.emod_emod,← Int.add_emod]

theorem residue_period (x : Int) (s p : Nat) (h : s∣p) :
    residue (x+(p:Int)) s=residue x s := by
  rcases h with ⟨i,hi⟩
  simp [residue,hi,Int.natCast_mul,Int.add_emod,Int.mul_emod_right]

theorem residue_period_sub (x : Int) (s p : Nat) (h : s∣p) :
    residue (x-(p:Int)) s=residue x s := by
  have e := residue_period (x-(p:Int)) s p h
  rw [show x-(p:Int)+(p:Int)=x by omega] at e
  exact e.symm

def admit (rows : BTable) (s time pos key : Nat) : Bool :=
  admits rows (time*s+pos) key

def Good (rows : BTable) (w s time : Nat) (offset : Int) (t : Tape) : Prop :=
  ∀ i, admit rows s time (residue (i+offset) s) (packed t i w) = true

def rowCheck (rows : BTable) (w period s time pos key : Nat) : Bool :=
  decide (key % 2^H.length ≠ encodeBits H) &&
    [false,true].all (fun a =>
      [false,true].all (fun b =>
        let q := extendBits key w a b
        if admit rows s time ((pos+1)%s) ((q >>> 1) % 2^w) &&
           admit rows s time ((pos+2)%s) ((q >>> 2) % 2^w)
        then admit rows s ((time+1)%period) ((pos+1)%s) (packedStep w q)
        else true))

def bucketCheck (rows : BTable) (w period s time pos bucketNo : Nat) : Bool :=
  (rows (time*s+pos) bucketNo).keys.all (rowCheck rows w period s time pos)

def batchCheck (rows : BTable) (w period s time pos start count : Nat) : Bool :=
  (List.range count).all (fun d => SpatialWindow.bucketCheck rows w period s time pos (start+d))

theorem batch_sound {rows : BTable} {w period s time pos start count b : Nat}
    (h : SpatialWindow.batchCheck rows w period s time pos start count = true)
    (lo : start≤b) (hi : b<start+count) :
    SpatialWindow.bucketCheck rows w period s time pos b = true := by
  have e : start+(b-start)=b := by omega
  simpa only [e] using List.all_eq_true.mp h (b-start) (List.mem_range.mpr (by omega))

def Checked (rows : BTable) (w period s : Nat) : Prop :=
  ∀ time<period, ∀ pos<s, ∀ b<bucketCount,
    SpatialWindow.bucketCheck rows w period s time pos b = true

theorem checked_word {rows : BTable} {w period s time pos key : Nat}
    (h : SpatialWindow.Checked rows w period s) (ht : time<period) (hs : pos<s)
    (m : admit rows s time pos key = true) :
    SpatialWindow.rowCheck rows w period s time pos key = true := by
  have hb : bucket key < bucketCount := Nat.mod_lt _ (by decide)
  exact List.all_eq_true.mp (h time ht pos hs (bucket key) hb) key (Tree.has_mem m)

theorem safety {rows : BTable} {w period s time : Nat} {offset : Int} {t : Tape}
    (h : SpatialWindow.Checked rows w period s) (hw : H.length≤w)
    (hp : time<period) (hs : 0<s) (g : Good rows w s time offset t) : Safe t := by
  rintro ⟨i,hi⟩
  have hc := SpatialWindow.checked_word h hp (residue_lt _ hs) (g i)
  have he : packed t i w % 2^H.length = packed t i H.length := by
    simpa using packed_crop t i w H.length 0 (by omega)
  have hpre : packed t i H.length = encodeBits H :=
     congrArg encodeBits ((match_word t i H).mp hi)
  simp [SpatialWindow.rowCheck,he,hpre] at hc

theorem forward {rows : BTable} {w period s time : Nat} {offset : Int} {t : Tape}
    (h : SpatialWindow.Checked rows w period s) (hp : time<period) (hs : 0<s)
    (g : Good rows w s time offset t) :
    Good rows w s ((time+1)%period) offset (step t) := by
  intro i
  let j := i-1
  let x := residue (j+offset) s
  have hc := SpatialWindow.checked_word h hp (residue_lt _ hs) (g j)
  simp only [SpatialWindow.rowCheck, Bool.and_eq_true] at hc
  let b := t (j+w)
  let c := t (j+w+1)
  have hh := List.all_eq_true.mp (List.all_eq_true.mp hc.2 b (by cases b <;> simp))
    c (by cases c <;> simp)
  have hw : extendBits (packed t j w) w b c = packed t j (w+2) := extend_packed t j w
  rw [hw] at hh
  have h1 := packed_crop t j (w+2) w 1 (by omega)
  have h2 := packed_crop t j (w+2) w 2 (by omega)
  have stepEq : packedStep w (packed t j (w+2)) = packed (step t) i w := by
    rw [packedStep_sound]
    congr 1
    omega
  have x1 : (x+1)%s=residue (j+1+offset) s := by
    change (residue (j+offset) s+1)%s=_
    rw [residue_add _ 1 hs, show j+offset+((1:Nat):Int)=j+1+offset by omega]
  have x2 : (x+2)%s=residue (j+2+offset) s := by
    change (residue (j+offset) s+2)%s=_
    rw [residue_add _ 2 hs, show j+offset+((2:Nat):Int)=j+2+offset by omega]
  have g1 := g (j+1)
  have g2 := g (j+2)
  change admit rows s ((time+1)%period) (residue (i+offset) s) (packed (step t) i w) = true
  change admit rows s time (residue (j+1+offset) s) (packed t (j+1) w)=true at g1
  change admit rows s time (residue (j+2+offset) s) (packed t (j+2) w)=true at g2
  change (if admit rows s time ((x+1)%s) (((packed t j (w+2)) >>> 1) % 2^w) = true ∧
             admit rows s time ((x+2)%s) (((packed t j (w+2)) >>> 2) % 2^w) = true
           then admit rows s ((time+1)%period) ((x+1)%s) (packedStep w (packed t j (w+2)))
           else true)=true at hh
  rw [h1,h2,stepEq,x1,x2] at hh
  simp only [show ((1:Nat):Int)=1 by rfl,show ((2:Nat):Int)=2 by rfl,g1,g2,true_and,ite_true] at hh
  simpa [show j+1=i by omega] using hh

theorem nonhalting {rows : BTable} {w period s time : Nat} {offset : Int} {t : Tape}
    (h : SpatialWindow.Checked rows w period s) (hw : H.length≤w)
    (hp : time<period) (hs : 0<s) (g : Good rows w s time offset t) : Nonhalting t := by
  intro n
  induction n generalizing time t with
  | zero => exact SpatialWindow.safety h hw hp hs g
  | succ n ih =>
    rw [run_succ_start]
    exact ih (Nat.mod_lt _ (by omega)) (SpatialWindow.forward h hp hs g)

def entryCheck (rows : BTable) (w s time : Nat) (offset : Int) (c : Configuration) : Bool :=
  let p := c.left.size*c.right.size*s
  let lo := -(w:Int)-(p:Int)
  let hi := (c.center.size:Int)+(p:Int)
  let n := (hi-lo).toNat
  let word := packed c.tape lo (n+w)
  decide c.Valid && decide (0<s) && (List.range n).all (fun (j : Nat) =>
    admit rows s time (residue (lo+j+offset) s) ((word >>> j)%2^w))

theorem entry_sound {rows : BTable} {w s time : Nat} {offset : Int} {c : Configuration}
    (h : SpatialWindow.entryCheck rows w s time offset c = true) :
    Good rows w s time offset c.tape := by
  simp only [SpatialWindow.entryCheck,Bool.and_eq_true] at h
  have hc : c.Valid := of_decide_eq_true h.1.1
  have hs : 0<s := of_decide_eq_true h.1.2
  let p := c.left.size*c.right.size*s
  have hp : 0<(p:Int) := by exact_mod_cast Nat.mul_pos (Nat.mul_pos hc.1 hc.2) hs
  have hl : c.left.size∣p := ⟨c.right.size*s,by simp [p,Nat.mul_assoc]⟩
  have hr : c.right.size∣p := ⟨c.left.size*s,by simp [p,Nat.mul_left_comm,Nat.mul_comm]⟩
  have hsp : s∣p := ⟨c.left.size*c.right.size,Nat.mul_comm _ _⟩
  let f := fun i => admit rows s time (residue (i+offset) s) (packed c.tape i w)
  have fl : LeftPeriodic f p (-(w:Int)) := by
    intro i hi
    have eq := window_left c.tape p 0 (tape_left c p hl) w i (by omega)
    simp only [f,packed,eq,show i-(p:Int)+offset=i+offset-p by omega, residue_period_sub _ _ _ hsp]
  have fr : RightPeriodic f p c.center.size := by
    intro i hi
    have eq := window_right c.tape p c.center.size (tape_right c p hr) w i hi
    simp only [f,packed,eq,show i+(p:Int)+offset=i+offset+p by omega, residue_period _ _ _ hsp]
  intro i
  apply finite_ext f (fun _ => true) p (-(w:Int)) c.center.size hp (by omega)
    fl (by intro j hj; rfl) fr (by intro j hj; rfl) _ i
  intro j lo hi
  let start := -(w:Int)-(p:Int)
  let n := ((c.center.size:Int)+p-start).toNat
  let k := (j-start).toNat
  have hk : k<n := by dsimp [k,start,n] at *; omega
  have e : start+(k:Int)=j := by dsimp [k,start] at *; omega
  have checked := List.all_eq_true.mp h.2 k (List.mem_range.mpr hk)
  change admit rows s time (residue (start+k+offset) s)
    (((packed c.tape start (n+w)) >>> k) % 2^w)=true at checked
  rw [packed_crop c.tape start (n+w) w k (by omega),e] at checked
  exact checked

end Rule110.SpatialWindow
