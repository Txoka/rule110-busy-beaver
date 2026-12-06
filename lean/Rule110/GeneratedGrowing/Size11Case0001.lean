import Rule110.GrowingWord

namespace Rule110.GeneratedGrowing.Size11Case0001
open Rule110.GrowingWord Rule110.WindowCertificate
set_option maxHeartbeats 0
set_option maxRecDepth 1000000

-- 40 steps to the concretely checked pumping base, with 0 extra copies.
def program : Configuration := ⟨#[false,false,true,false],⟨3,3⟩,#[false,false,false,true]⟩
def f0 : Frame := ⟨⟨#[true,true,false,true],⟨43,7460289807198⟩,#[true,true,true,false]⟩, (34 : Int)⟩
def f1 : Frame := ⟨⟨#[false,true,true,true],⟨44,4314533643251⟩,#[false,true,true,true]⟩, (34 : Int)⟩
def f2 : Frame := ⟨⟨#[true,true,true,false],⟨45,4937438708788⟩,#[true,true,false,true]⟩, (35 : Int)⟩
def f3 : Frame := ⟨⟨#[true,true,false,true],⟨47,119364636953724⟩,#[true,true,true,false]⟩, (36 : Int)⟩
def f4 : Frame := ⟨⟨#[true,false,true,true],⟨45,8629067292104⟩,#[false,true,true,true]⟩, (33 : Int)⟩
def f5 : Frame := ⟨⟨#[false,true,true,true],⟨46,9874877427417⟩,#[true,true,false,true]⟩, (34 : Int)⟩
def f6 : Frame := ⟨⟨#[true,true,true,false],⟨48,238729273931770⟩,#[true,true,true,false]⟩, (35 : Int)⟩
def f7 : Frame := ⟨⟨#[true,true,false,true],⟨50,276130153248798⟩,#[false,true,true,true]⟩, (36 : Int)⟩
def f8 : Frame := ⟨⟨#[false,true,true,true],⟨50,157998038854675⟩,#[true,true,false,true]⟩, (36 : Int)⟩
def f9 : Frame := ⟨⟨#[true,true,true,false],⟨52,3819668382907444⟩,#[true,true,true,false]⟩, (37 : Int)⟩
def f10 : Frame := ⟨⟨#[true,true,false,true],⟨54,4418082451983484⟩,#[false,true,true,true]⟩, (38 : Int)⟩
def f11 : Frame := ⟨⟨#[true,false,true,true],⟨51,315996077709768⟩,#[true,true,false,true]⟩, (35 : Int)⟩
def f12 : Frame := ⟨⟨#[false,true,true,true],⟨53,7639336765815513⟩,#[true,true,true,false]⟩, (36 : Int)⟩
def f13 : Frame := ⟨⟨#[true,true,true,false],⟨55,8836164903968762⟩,#[false,true,true,true]⟩, (37 : Int)⟩
def f14 : Frame := ⟨⟨#[true,true,false,true],⟨56,10111874486706206⟩,#[true,true,false,true]⟩, (38 : Int)⟩
def f15 : Frame := ⟨⟨#[false,true,true,true],⟨57,122229388253048851⟩,#[true,true,true,false]⟩, (38 : Int)⟩
def f16 : Frame := ⟨⟨#[true,true,true,false],⟨59,141378638463496244⟩,#[false,true,true,true]⟩, (39 : Int)⟩
def f17 : Frame := ⟨⟨#[true,true,false,true],⟨60,161789991787311228⟩,#[true,true,false,true]⟩, (40 : Int)⟩
def f18 : Frame := ⟨⟨#[true,false,true,true],⟨58,244458776506099464⟩,#[true,true,true,false]⟩, (37 : Int)⟩
def f19 : Frame := ⟨⟨#[false,true,true,true],⟨60,282757276926995225⟩,#[false,true,true,true]⟩, (38 : Int)⟩
def f20 : Frame := ⟨⟨#[true,true,true,false],⟨61,323579983574630202⟩,#[true,true,false,true]⟩, (39 : Int)⟩
def f21 : Frame := ⟨⟨#[true,true,false,true],⟨63,7822680848195158878⟩,#[true,true,true,false]⟩, (40 : Int)⟩
theorem edge21 : Trail 20 f21 f21 0 := Trail.nil _
theorem edge20 : Trail 20 f20 f21 1 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge21
theorem edge19 : Trail 20 f19 f21 2 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge20
theorem edge18 : Trail 20 f18 f21 3 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge19
theorem edge17 : Trail 20 f17 f21 4 := Trail.cons (-3 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge18
theorem edge16 : Trail 20 f16 f21 5 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge17
theorem edge15 : Trail 20 f15 f21 6 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge16
theorem edge14 : Trail 20 f14 f21 7 := Trail.cons (0 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge15
theorem edge13 : Trail 20 f13 f21 8 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge14
theorem edge12 : Trail 20 f12 f21 9 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge13
theorem edge11 : Trail 20 f11 f21 10 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge12
theorem edge10 : Trail 20 f10 f21 11 := Trail.cons (-3 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge11
theorem edge9 : Trail 20 f9 f21 12 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge10
theorem edge8 : Trail 20 f8 f21 13 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge9
theorem edge7 : Trail 20 f7 f21 14 := Trail.cons (0 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge8
theorem edge6 : Trail 20 f6 f21 15 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge7
theorem edge5 : Trail 20 f5 f21 16 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge6
theorem edge4 : Trail 20 f4 f21 17 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge5
theorem edge3 : Trail 20 f3 f21 18 := Trail.cons (-3 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge4
theorem edge2 : Trail 20 f2 f21 19 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge3
theorem edge1 : Trail 20 f1 f21 20 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge2
theorem edge0 : Trail 20 f0 f21 21 := Trail.cons (0 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge1
theorem pump : Nonhalting f0.state.tape :=
  growing_nonhalting (by decide +kernel) (by decide +kernel) edge0 (by decide +kernel) (by decide +kernel)
def s36 : Configuration := ⟨#[true,true,false,true],⟨40,154294956156⟩,#[true,true,false,true]⟩
def prefix36 : List Edge := [⟨⟨#[true,false,true,true],⟨38,233134057224⟩,#[true,true,true,false]⟩, (-3 : Int)⟩,
⟨⟨#[false,true,true,true],⟨40,269658352409⟩,#[false,true,true,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,true,false],⟨41,308589920058⟩,#[true,true,false,true]⟩, (1 : Int)⟩,
⟨f0.state, (1 : Int)⟩]
theorem nonhalt36 : Nonhalting s36.tape := by
  exact extend_nonhalting (fastPrefix_sound s36 prefix36 (by decide +kernel)) pump
def s24 : Configuration := ⟨#[false,true,true,true],⟨26,9416409⟩,#[true,true,false,true]⟩
def prefix24 : List Edge := [⟨⟨#[true,true,true,false],⟨28,227670010⟩,#[true,true,true,false]⟩, (1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨30,263338014⟩,#[false,true,true,true]⟩, (1 : Int)⟩,
⟨⟨#[false,true,true,true],⟨30,150678547⟩,#[true,true,false,true]⟩, (0 : Int)⟩,
⟨⟨#[true,true,true,false],⟨32,3642719284⟩,#[true,true,true,false]⟩, (1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨34,4213410940⟩,#[false,true,true,true]⟩, (1 : Int)⟩,
⟨⟨#[true,false,true,true],⟨31,301357512⟩,#[true,true,false,true]⟩, (-3 : Int)⟩,
⟨⟨#[false,true,true,true],⟨33,7285439193⟩,#[true,true,true,false]⟩, (1 : Int)⟩,
⟨⟨#[true,true,true,false],⟨35,8426823674⟩,#[false,true,true,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨36,9643434014⟩,#[true,true,false,true]⟩, (1 : Int)⟩,
⟨⟨#[false,true,true,true],⟨37,116567027731⟩,#[true,true,true,false]⟩, (0 : Int)⟩,
⟨⟨#[true,true,true,false],⟨39,134829174836⟩,#[false,true,true,true]⟩, (1 : Int)⟩,
⟨s36, (1 : Int)⟩]
theorem nonhalt24 : Nonhalting s24.tape := by
  exact extend_nonhalting (fastPrefix_sound s24 prefix24 (by decide +kernel)) nonhalt36
def s12 : Configuration := ⟨#[true,true,false,true],⟨16,8222⟩,#[true,true,false,true]⟩
def prefix12 : List Edge := [⟨⟨#[false,true,true,true],⟨17,110611⟩,#[true,true,true,false]⟩, (0 : Int)⟩,
⟨⟨#[true,true,true,false],⟨19,127028⟩,#[false,true,true,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨20,143484⟩,#[true,true,false,true]⟩, (1 : Int)⟩,
⟨⟨#[true,false,true,true],⟨18,222984⟩,#[true,true,true,false]⟩, (-3 : Int)⟩,
⟨⟨#[false,true,true,true],⟨20,256793⟩,#[false,true,true,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,true,false],⟨21,294714⟩,#[true,true,false,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨23,7111518⟩,#[true,true,true,false]⟩, (1 : Int)⟩,
⟨⟨#[false,true,true,true],⟨24,4113395⟩,#[false,true,true,true]⟩, (0 : Int)⟩,
⟨⟨#[true,true,true,false],⟨25,4703284⟩,#[true,true,false,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨27,113822844⟩,#[true,true,true,false]⟩, (1 : Int)⟩,
⟨⟨#[true,false,true,true],⟨25,8232392⟩,#[false,true,true,true]⟩, (-3 : Int)⟩,
⟨s24, (1 : Int)⟩]
theorem nonhalt12 : Nonhalting s12.tape := by
  exact extend_nonhalting (fastPrefix_sound s12 prefix12 (by decide +kernel)) nonhalt24
def prefix0 : List Edge := [⟨⟨#[false,false,true,true],⟨4,7⟩,#[false,false,true,true]⟩, (1 : Int)⟩,
⟨⟨#[true,false,true,true],⟨5,8⟩,#[false,true,true,true]⟩, (1 : Int)⟩,
⟨⟨#[false,true,true,true],⟨6,25⟩,#[true,true,false,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,true,false],⟨8,250⟩,#[true,true,true,false]⟩, (1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨10,30⟩,#[false,true,true,true]⟩, (1 : Int)⟩,
⟨⟨#[false,true,true,true],⟨10,19⟩,#[true,true,false,true]⟩, (0 : Int)⟩,
⟨⟨#[true,true,true,false],⟨12,3124⟩,#[true,true,true,false]⟩, (1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨14,3196⟩,#[false,true,true,true]⟩, (1 : Int)⟩,
⟨⟨#[true,false,true,true],⟨11,456⟩,#[true,true,false,true]⟩, (-3 : Int)⟩,
⟨⟨#[false,true,true,true],⟨13,6873⟩,#[true,true,true,false]⟩, (1 : Int)⟩,
⟨⟨#[true,true,true,false],⟨15,8186⟩,#[false,true,true,true]⟩, (1 : Int)⟩,
⟨s12, (1 : Int)⟩]
theorem nonhalt0 : Nonhalting program.tape := by
  exact extend_nonhalting (fastPrefix_sound program prefix0 (by decide +kernel)) nonhalt12
theorem nonhalting : Nonhalting program.tape := nonhalt0
#print axioms nonhalting
end Rule110.GeneratedGrowing.Size11Case0001
