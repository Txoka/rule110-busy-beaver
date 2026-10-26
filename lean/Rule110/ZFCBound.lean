import Rule110.Machine
import Rule110.ZFCQuotient
namespace Rule110.ZFCBound

noncomputable def paddedProduction (i : Nat) : List Nat :=
  if i<2304 then ZFCQuotient.q i else if i=2304 then [0,0,0,0] else []

theorem padded_hom (x : Fin 3270) : (ZFCQuotient.p x).map ZFCQuotient.h = paddedProduction (ZFCQuotient.h x) := by
  rw [paddedProduction,ite_eq_left (ZFCQuotient.class_range x)]
  exact ZFCQuotient.hom x

theorem padding_preserves_halting (w : List (Fin 3270)) (n : Nat) :
    (Tag.run 4 ZFCQuotient.p n w).length<4 ↔
      (Tag.run 4 paddedProduction n (w.map ZFCQuotient.h)).length<4 :=
  Tag.halting_preserved ZFCQuotient.h 4 ZFCQuotient.p paddedProduction padded_hom w n

def q : Nat := 2310
def outputSymbols : Nat := 15705
def nonemptyRules : Nat := 2304
def emptyRules : Nat := 4*q-nonemptyRules
def iBlocks : Nat := (q+1)*outputSymbols-nonemptyRules
def jBlocks : Nat := (q-1)*outputSymbols
def spacing : Nat := (80*q-4)*outputSymbols+60*nonemptyRules+43*emptyRules

def leftBits : Nat := 3*(28*(spacing+36)+4*35)
def centerBits : Nat := 146+378*(8*q-8)+348*8+44*(8*q-1)+374
def rightBits : Nat := 222*iBlocks+252*jBlocks+574*nonemptyRules+273*emptyRules

theorem seam_closes : (22*iBlocks+16*jBlocks+8*nonemptyRules+emptyRules)%30=0 := by decide +kernel
theorem left_bits : leftBits=243823247556 := by decide +kernel
theorem center_bits : centerBits=7798796 := by decide +kernel
theorem right_bits : rightBits=17198266086 := by decide +kernel
theorem total_bits : leftBits+centerBits+rightBits=261029312438 := by decide +kernel

/-- Conditional dimension bound; this does not prove the Rule 110 compiler correct. -/
theorem size_of_part_bounds (m : Machine) (hl : m.left.length≤leftBits)
    (hc : m.center.length≤centerBits) (hr : m.right.length≤rightBits) : m.size≤261029312438 := by
  rw [left_bits] at hl
  rw [center_bits] at hc
  rw [right_bits] at hr
  unfold Machine.size
  omega
end Rule110.ZFCBound
