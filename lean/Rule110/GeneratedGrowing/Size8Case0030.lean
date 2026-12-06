import Rule110.GrowingWord

namespace Rule110.GeneratedGrowing.Size8Case0030
open Rule110.GrowingWord Rule110.WindowCertificate
set_option maxHeartbeats 0
set_option maxRecDepth 1000000

-- 37 steps to the concretely checked pumping base, with 0 extra copies.
def program : Configuration := ⟨#[false,true,true,false],⟨0,0⟩,#[true,true,false,true]⟩
def f0 : Frame := ⟨⟨#[true,true,false,true],⟨36,58283514118⟩,#[true,true,true,false]⟩, (27 : Int)⟩
def f1 : Frame := ⟨⟨#[false,true,true,true],⟨37,33707294087⟩,#[false,true,true,true]⟩, (27 : Int)⟩
def f2 : Frame := ⟨⟨#[true,true,true,false],⟨38,38573739912⟩,#[true,true,false,true]⟩, (28 : Int)⟩
def f3 : Frame := ⟨⟨#[true,true,false,true],⟨40,932536226200⟩,#[true,true,true,false]⟩, (29 : Int)⟩
def f4 : Frame := ⟨⟨#[true,true,true,false],⟨40,269658352878⟩,#[false,true,true,true]⟩, (28 : Int)⟩
def f5 : Frame := ⟨⟨#[true,true,false,true],⟨41,308589919606⟩,#[true,true,false,true]⟩, (29 : Int)⟩
def f6 : Frame := ⟨⟨#[false,true,true,true],⟨42,3730144905183⟩,#[true,true,true,false]⟩, (29 : Int)⟩
def f7 : Frame := ⟨⟨#[true,true,true,false],⟨44,4314533644512⟩,#[false,true,true,true]⟩, (30 : Int)⟩
def f8 : Frame := ⟨⟨#[true,true,false,true],⟨45,4937438714208⟩,#[true,true,false,true]⟩, (31 : Int)⟩
def f9 : Frame := ⟨⟨#[true,true,true,false],⟨45,29841159241464⟩,#[true,true,true,false]⟩, (30 : Int)⟩
def f10 : Frame := ⟨⟨#[true,true,false,true],⟨47,34516269156120⟩,#[false,true,true,true]⟩, (31 : Int)⟩
def f11 : Frame := ⟨⟨#[true,true,true,false],⟨46,9874877428430⟩,#[true,true,false,true]⟩, (30 : Int)⟩
def f12 : Frame := ⟨⟨#[true,true,false,true],⟨48,238729273931734⟩,#[true,true,true,false]⟩, (31 : Int)⟩
def f13 : Frame := ⟨⟨#[false,true,true,true],⟨49,138065076624511⟩,#[false,true,true,true]⟩, (31 : Int)⟩
def f14 : Frame := ⟨⟨#[true,true,true,false],⟨50,157998038854784⟩,#[true,true,false,true]⟩, (32 : Int)⟩
def f15 : Frame := ⟨⟨#[true,true,false,true],⟨52,3819668382907776⟩,#[true,true,true,false]⟩, (33 : Int)⟩
def f16 : Frame := ⟨⟨#[true,true,true,false],⟨52,1104520612996064⟩,#[false,true,true,true]⟩, (32 : Int)⟩
def f17 : Frame := ⟨⟨#[true,true,false,true],⟨53,1263984310838368⟩,#[true,true,false,true]⟩, (33 : Int)⟩
def f18 : Frame := ⟨⟨#[true,true,true,false],⟨53,7639336765815608⟩,#[true,true,true,false]⟩, (32 : Int)⟩
def f19 : Frame := ⟨⟨#[true,true,false,true],⟨55,8836164903968600⟩,#[false,true,true,true]⟩, (33 : Int)⟩
def f20 : Frame := ⟨⟨#[true,true,true,false],⟨54,2527968621676798⟩,#[true,true,false,true]⟩, (32 : Int)⟩
def f21 : Frame := ⟨⟨#[true,true,false,true],⟨56,61114694126524678⟩,#[true,true,true,false]⟩, (33 : Int)⟩
theorem edge21 : Trail 20 f21 f21 0 := Trail.nil _
theorem edge20 : Trail 20 f20 f21 1 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge21
theorem edge19 : Trail 20 f19 f21 2 := Trail.cons (-1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge20
theorem edge18 : Trail 20 f18 f21 3 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge19
theorem edge17 : Trail 20 f17 f21 4 := Trail.cons (-1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge18
theorem edge16 : Trail 20 f16 f21 5 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge17
theorem edge15 : Trail 20 f15 f21 6 := Trail.cons (-1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge16
theorem edge14 : Trail 20 f14 f21 7 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge15
theorem edge13 : Trail 20 f13 f21 8 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge14
theorem edge12 : Trail 20 f12 f21 9 := Trail.cons (0 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge13
theorem edge11 : Trail 20 f11 f21 10 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge12
theorem edge10 : Trail 20 f10 f21 11 := Trail.cons (-1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge11
theorem edge9 : Trail 20 f9 f21 12 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge10
theorem edge8 : Trail 20 f8 f21 13 := Trail.cons (-1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge9
theorem edge7 : Trail 20 f7 f21 14 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge8
theorem edge6 : Trail 20 f6 f21 15 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge7
theorem edge5 : Trail 20 f5 f21 16 := Trail.cons (0 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge6
theorem edge4 : Trail 20 f4 f21 17 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge5
theorem edge3 : Trail 20 f3 f21 18 := Trail.cons (-1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge4
theorem edge2 : Trail 20 f2 f21 19 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge3
theorem edge1 : Trail 20 f1 f21 20 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge2
theorem edge0 : Trail 20 f0 f21 21 := Trail.cons (0 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge1
theorem pump : Nonhalting f0.state.tape :=
  growing_nonhalting (by decide +kernel) (by decide +kernel) edge0 (by decide +kernel) (by decide +kernel)
def s36 : Configuration := ⟨#[true,true,true,false],⟨34,2410858750⟩,#[true,true,false,true]⟩
def prefix36 : List Edge := [⟨f0.state, (1 : Int)⟩]
theorem nonhalt36 : Nonhalting s36.tape := by
  exact extend_nonhalting (fastPrefix_sound s36 prefix36 (by decide +kernel)) pump
def s24 : Configuration := ⟨#[true,true,false,true],⟨25,4708704⟩,#[true,true,false,true]⟩
def prefix24 : List Edge := [⟨⟨#[true,true,true,false],⟨25,28458744⟩,#[true,true,true,false]⟩, (-1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨27,32917272⟩,#[false,true,true,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,true,false],⟨26,9417422⟩,#[true,true,false,true]⟩, (-1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨28,227669974⟩,#[true,true,true,false]⟩, (1 : Int)⟩,
⟨⟨#[false,true,true,true],⟨29,131669119⟩,#[false,true,true,true]⟩, (0 : Int)⟩,
⟨⟨#[true,true,true,false],⟨30,150678656⟩,#[true,true,false,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨32,3642719616⟩,#[true,true,true,false]⟩, (1 : Int)⟩,
⟨⟨#[true,true,true,false],⟨32,1053352928⟩,#[false,true,true,true]⟩, (-1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨33,1205429344⟩,#[true,true,false,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,true,false],⟨33,7285439288⟩,#[true,true,true,false]⟩, (-1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨35,8426823512⟩,#[false,true,true,true]⟩, (1 : Int)⟩,
⟨s36, (-1 : Int)⟩]
theorem nonhalt24 : Nonhalting s24.tape := by
  exact extend_nonhalting (fastPrefix_sound s24 prefix24 (by decide +kernel)) nonhalt36
def s12 : Configuration := ⟨#[true,true,false,true],⟨13,1120⟩,#[true,true,false,true]⟩
def prefix12 : List Edge := [⟨⟨#[true,true,true,false],⟨13,6968⟩,#[true,true,true,false]⟩, (-1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨15,8024⟩,#[false,true,true,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,true,false],⟨14,2302⟩,#[true,true,false,true]⟩, (-1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨16,55558⟩,#[true,true,true,false]⟩, (1 : Int)⟩,
⟨⟨#[false,true,true,true],⟨17,32135⟩,#[false,true,true,true]⟩, (0 : Int)⟩,
⟨⟨#[true,true,true,false],⟨18,36744⟩,#[true,true,false,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨20,889240⟩,#[true,true,true,false]⟩, (1 : Int)⟩,
⟨⟨#[true,true,true,false],⟨20,257262⟩,#[false,true,true,true]⟩, (-1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨21,294262⟩,#[true,true,false,true]⟩, (1 : Int)⟩,
⟨⟨#[false,true,true,true],⟨22,3557343⟩,#[true,true,true,false]⟩, (0 : Int)⟩,
⟨⟨#[true,true,true,false],⟨24,4114656⟩,#[false,true,true,true]⟩, (1 : Int)⟩,
⟨s24, (1 : Int)⟩]
theorem nonhalt12 : Nonhalting s12.tape := by
  exact extend_nonhalting (fastPrefix_sound s12 prefix12 (by decide +kernel)) nonhalt24
def prefix0 : List Edge := [⟨⟨#[false,true,true,true],⟨2,3⟩,#[true,true,true,false]⟩, (1 : Int)⟩,
⟨⟨#[true,true,true,false],⟨4,0⟩,#[false,true,true,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨5,0⟩,#[true,true,false,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,true,false],⟨5,24⟩,#[true,true,true,false]⟩, (-1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨7,24⟩,#[false,true,true,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,true,false],⟨6,14⟩,#[true,true,false,true]⟩, (-1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨8,214⟩,#[true,true,true,false]⟩, (1 : Int)⟩,
⟨⟨#[false,true,true,true],⟨9,127⟩,#[false,true,true,true]⟩, (0 : Int)⟩,
⟨⟨#[true,true,true,false],⟨10,128⟩,#[true,true,false,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨12,3456⟩,#[true,true,true,false]⟩, (1 : Int)⟩,
⟨⟨#[true,true,true,false],⟨12,992⟩,#[false,true,true,true]⟩, (-1 : Int)⟩,
⟨s12, (1 : Int)⟩]
theorem nonhalt0 : Nonhalting program.tape := by
  exact extend_nonhalting (fastPrefix_sound program prefix0 (by decide +kernel)) nonhalt12
theorem nonhalting : Nonhalting program.tape := nonhalt0
#print axioms nonhalting
end Rule110.GeneratedGrowing.Size8Case0030
