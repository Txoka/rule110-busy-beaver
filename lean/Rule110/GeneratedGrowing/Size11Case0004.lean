import Rule110.GrowingWord

namespace Rule110.GeneratedGrowing.Size11Case0004
open Rule110.GrowingWord Rule110.WindowCertificate
set_option maxHeartbeats 0
set_option maxRecDepth 1000000

-- 68 steps to the concretely checked pumping base, with 0 extra copies.
def program : Configuration := ⟨#[false,true,true,false],⟨3,5⟩,#[false,true,false,false]⟩
def f0 : Frame := ⟨⟨#[true,true,true,false],⟨57,20223452199531020⟩,#[true,true,false,true]⟩, (47 : Int)⟩
def f1 : Frame := ⟨⟨#[true,true,false,true],⟨59,488916691280754204⟩,#[true,true,true,false]⟩, (48 : Int)⟩
def f2 : Frame := ⟨⟨#[true,false,true,true],⟨57,35344859042270178⟩,#[false,true,true,true]⟩, (45 : Int)⟩
def f3 : Frame := ⟨⟨#[false,true,true,true],⟨58,40446904399223911⟩,#[true,true,false,true]⟩, (46 : Int)⟩
def f4 : Frame := ⟨⟨#[true,true,true,false],⟨60,977833382561967336⟩,#[true,true,true,false]⟩, (47 : Int)⟩
def f5 : Frame := ⟨⟨#[true,true,false,true],⟨62,1131035489351007608⟩,#[false,true,true,true]⟩, (48 : Int)⟩
def f6 : Frame := ⟨⟨#[true,true,true,false],⟨61,323575235193873382⟩,#[true,true,false,true]⟩, (47 : Int)⟩
def f7 : Frame := ⟨⟨#[true,true,false,true],⟨63,7822667060495279214⟩,#[true,true,true,false]⟩, (48 : Int)⟩
def f8 : Frame := ⟨⟨#[false,true,true,true],⟨64,4524141957404718715⟩,#[false,true,true,true]⟩, (48 : Int)⟩
def f9 : Frame := ⟨⟨#[true,true,true,false],⟨65,5177203763103710876⟩,#[true,true,false,true]⟩, (49 : Int)⟩
def f10 : Frame := ⟨⟨#[true,true,false,true],⟨67,125162672967927056300⟩,#[true,true,true,false]⟩, (50 : Int)⟩
def f11 : Frame := ⟨⟨#[false,true,true,true],⟨64,4524141957404948047⟩,#[false,true,true,true]⟩, (46 : Int)⟩
def f12 : Frame := ⟨⟨#[true,true,true,false],⟨65,5177203763102891728⟩,#[true,true,false,true]⟩, (47 : Int)⟩
def f13 : Frame := ⟨⟨#[true,true,false,true],⟨67,125162672967927220208⟩,#[true,true,true,false]⟩, (48 : Int)⟩
def f14 : Frame := ⟨⟨#[true,true,true,false],⟨67,36193135659239354892⟩,#[false,true,true,true]⟩, (47 : Int)⟩
def f15 : Frame := ⟨⟨#[true,true,false,true],⟨68,41417630104823821852⟩,#[true,true,false,true]⟩, (48 : Int)⟩
def f16 : Frame := ⟨⟨#[true,false,true,true],⟨66,62581336483963718626⟩,#[true,true,true,false]⟩, (45 : Int)⟩
def f17 : Frame := ⟨⟨#[false,true,true,true],⟨68,72386271318478871655⟩,#[false,true,true,true]⟩, (46 : Int)⟩
def f18 : Frame := ⟨⟨#[true,true,true,false],⟨69,82835260209648102632⟩,#[true,true,false,true]⟩, (47 : Int)⟩
def f19 : Frame := ⟨⟨#[true,true,false,true],⟨71,2002602767486837357944⟩,#[true,true,true,false]⟩, (48 : Int)⟩
def f20 : Frame := ⟨⟨#[true,true,true,false],⟨71,579090170547831055334⟩,#[false,true,true,true]⟩, (47 : Int)⟩
def f21 : Frame := ⟨⟨#[true,true,false,true],⟨72,662682081677184361582⟩,#[true,true,false,true]⟩, (48 : Int)⟩
def f22 : Frame := ⟨⟨#[false,true,true,true],⟨73,8010411069947350120059⟩,#[true,true,true,false]⟩, (48 : Int)⟩
def f23 : Frame := ⟨⟨#[true,true,true,false],⟨75,9265442728765298622108⟩,#[false,true,true,true]⟩, (49 : Int)⟩
def f24 : Frame := ⟨⟨#[true,true,false,true],⟨76,10602913306834952374188⟩,#[true,true,false,true]⟩, (50 : Int)⟩
def f25 : Frame := ⟨⟨#[false,true,true,true],⟨73,8010411069947350349391⟩,#[true,true,true,false]⟩, (46 : Int)⟩
def f26 : Frame := ⟨⟨#[true,true,true,false],⟨75,9265442728765297802960⟩,#[false,true,true,true]⟩, (47 : Int)⟩
def f27 : Frame := ⟨⟨#[true,true,false,true],⟨76,10602913306834952538096⟩,#[true,true,false,true]⟩, (48 : Int)⟩
def f28 : Frame := ⟨⟨#[true,true,true,false],⟨76,64083288559578802565644⟩,#[true,true,true,false]⟩, (47 : Int)⟩
def f29 : Frame := ⟨⟨#[true,true,false,true],⟨78,74123541830122383111708⟩,#[false,true,true,true]⟩, (48 : Int)⟩
def f30 : Frame := ⟨⟨#[true,false,true,true],⟨75,5301456653417476377570⟩,#[true,true,false,true]⟩, (45 : Int)⟩
def f31 : Frame := ⟨⟨#[false,true,true,true],⟨77,128166577119157605293159⟩,#[true,true,true,false]⟩, (46 : Int)⟩
def f32 : Frame := ⟨⟨#[true,true,true,false],⟨79,148247083660244766682344⟩,#[false,true,true,true]⟩, (47 : Int)⟩
def f33 : Frame := ⟨⟨#[true,true,false,true],⟨80,169646612909359242444152⟩,#[true,true,false,true]⟩, (48 : Int)⟩
def f34 : Frame := ⟨⟨#[true,true,true,false],⟨80,1025332616953260842427366⟩,#[true,true,true,false]⟩, (47 : Int)⟩
def f35 : Frame := ⟨⟨#[true,true,false,true],⟨82,1185976669281958132999278⟩,#[false,true,true,true]⟩, (48 : Int)⟩
def f36 : Frame := ⟨⟨#[false,true,true,true],⟨82,678586451637436970464891⟩,#[true,true,false,true]⟩, (48 : Int)⟩
def f37 : Frame := ⟨⟨#[true,true,true,false],⟨84,16405321871252173480574620⟩,#[true,true,true,false]⟩, (49 : Int)⟩
def f38 : Frame := ⟨⟨#[true,true,false,true],⟨86,18975626708511330130577324⟩,#[false,true,true,true]⟩, (50 : Int)⟩
def f39 : Frame := ⟨⟨#[false,true,true,true],⟨82,678586451637436970694223⟩,#[true,true,false,true]⟩, (46 : Int)⟩
def f40 : Frame := ⟨⟨#[true,true,true,false],⟨84,16405321871252173479755472⟩,#[true,true,true,false]⟩, (47 : Int)⟩
def f41 : Frame := ⟨⟨#[true,true,false,true],⟨86,18975626708511330130741232⟩,#[false,true,true,true]⟩, (48 : Int)⟩
def f42 : Frame := ⟨⟨#[true,true,true,false],⟨85,5428691613099495765324300⟩,#[true,true,false,true]⟩, (47 : Int)⟩
theorem edge42 : Trail 28 f42 f42 0 := Trail.nil _
theorem edge41 : Trail 28 f41 f42 1 := Trail.cons (-1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge42
theorem edge40 : Trail 28 f40 f42 2 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge41
theorem edge39 : Trail 28 f39 f42 3 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge40
theorem edge38 : Trail 28 f38 f42 4 := Trail.cons (-4 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge39
theorem edge37 : Trail 28 f37 f42 5 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge38
theorem edge36 : Trail 28 f36 f42 6 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge37
theorem edge35 : Trail 28 f35 f42 7 := Trail.cons (0 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge36
theorem edge34 : Trail 28 f34 f42 8 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge35
theorem edge33 : Trail 28 f33 f42 9 := Trail.cons (-1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge34
theorem edge32 : Trail 28 f32 f42 10 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge33
theorem edge31 : Trail 28 f31 f42 11 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge32
theorem edge30 : Trail 28 f30 f42 12 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge31
theorem edge29 : Trail 28 f29 f42 13 := Trail.cons (-3 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge30
theorem edge28 : Trail 28 f28 f42 14 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge29
theorem edge27 : Trail 28 f27 f42 15 := Trail.cons (-1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge28
theorem edge26 : Trail 28 f26 f42 16 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge27
theorem edge25 : Trail 28 f25 f42 17 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge26
theorem edge24 : Trail 28 f24 f42 18 := Trail.cons (-4 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge25
theorem edge23 : Trail 28 f23 f42 19 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge24
theorem edge22 : Trail 28 f22 f42 20 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge23
theorem edge21 : Trail 28 f21 f42 21 := Trail.cons (0 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge22
theorem edge20 : Trail 28 f20 f42 22 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge21
theorem edge19 : Trail 28 f19 f42 23 := Trail.cons (-1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge20
theorem edge18 : Trail 28 f18 f42 24 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge19
theorem edge17 : Trail 28 f17 f42 25 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge18
theorem edge16 : Trail 28 f16 f42 26 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge17
theorem edge15 : Trail 28 f15 f42 27 := Trail.cons (-3 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge16
theorem edge14 : Trail 28 f14 f42 28 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge15
theorem edge13 : Trail 28 f13 f42 29 := Trail.cons (-1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge14
theorem edge12 : Trail 28 f12 f42 30 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge13
theorem edge11 : Trail 28 f11 f42 31 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge12
theorem edge10 : Trail 28 f10 f42 32 := Trail.cons (-4 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge11
theorem edge9 : Trail 28 f9 f42 33 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge10
theorem edge8 : Trail 28 f8 f42 34 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge9
theorem edge7 : Trail 28 f7 f42 35 := Trail.cons (0 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge8
theorem edge6 : Trail 28 f6 f42 36 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge7
theorem edge5 : Trail 28 f5 f42 37 := Trail.cons (-1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge6
theorem edge4 : Trail 28 f4 f42 38 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge5
theorem edge3 : Trail 28 f3 f42 39 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge4
theorem edge2 : Trail 28 f2 f42 40 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge3
theorem edge1 : Trail 28 f1 f42 41 := Trail.cons (-3 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge2
theorem edge0 : Trail 28 f0 f42 42 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge1
theorem pump : Nonhalting f0.state.tape :=
  growing_nonhalting (by decide +kernel) (by decide +kernel) edge0 (by decide +kernel) (by decide +kernel)
def s60 : Configuration := ⟨#[true,true,true,false],⟨52,3819661650568166⟩,#[true,true,true,false]⟩
def prefix60 : List Edge := [⟨⟨#[true,true,false,true],⟨54,4418107380098158⟩,#[false,true,true,true]⟩, (1 : Int)⟩,
⟨⟨#[false,true,true,true],⟨54,2527931524740731⟩,#[true,true,false,true]⟩, (0 : Int)⟩,
⟨⟨#[true,true,true,false],⟨56,61114586410827420⟩,#[true,true,true,false]⟩, (1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨58,70689718084159404⟩,#[false,true,true,true]⟩, (1 : Int)⟩,
⟨⟨#[false,true,true,true],⟨54,2527931524970063⟩,#[true,true,false,true]⟩, (-4 : Int)⟩,
⟨⟨#[true,true,true,false],⟨56,61114586410008272⟩,#[true,true,true,false]⟩, (1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨58,70689718084323312⟩,#[false,true,true,true]⟩, (1 : Int)⟩,
⟨f0.state, (-1 : Int)⟩]
theorem nonhalt60 : Nonhalting s60.tape := by
  exact extend_nonhalting (fastPrefix_sound s60 prefix60 (by decide +kernel)) pump
def s48 : Configuration := ⟨#[false,true,true,true],⟨45,29841106433659⟩,#[true,true,true,false]⟩
def prefix48 : List Edge := [⟨⟨#[true,true,true,false],⟨47,34516464615068⟩,#[false,true,true,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨48,39498929784748⟩,#[true,true,false,true]⟩, (1 : Int)⟩,
⟨⟨#[false,true,true,true],⟨45,29841106662991⟩,#[true,true,true,false]⟩, (-4 : Int)⟩,
⟨⟨#[true,true,true,false],⟨47,34516463795920⟩,#[false,true,true,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨48,39498929948656⟩,#[true,true,false,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,true,false],⟨48,238728853074444⟩,#[true,true,true,false]⟩, (-1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨50,276131711055388⟩,#[false,true,true,true]⟩, (1 : Int)⟩,
⟨⟨#[true,false,true,true],⟨47,19749465082850⟩,#[true,true,false,true]⟩, (-3 : Int)⟩,
⟨⟨#[false,true,true,true],⟨49,477457706310759⟩,#[true,true,true,false]⟩, (1 : Int)⟩,
⟨⟨#[true,true,true,false],⟨51,552263422569704⟩,#[false,true,true,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨52,631982881013112⟩,#[true,true,false,true]⟩, (1 : Int)⟩,
⟨s60, (-1 : Int)⟩]
theorem nonhalt48 : Nonhalting s48.tape := by
  exact extend_nonhalting (fastPrefix_sound s48 prefix48 (by decide +kernel)) nonhalt60
def s36 : Configuration := ⟨#[true,true,false,true],⟨39,466266998700⟩,#[true,true,true,false]⟩
def prefix36 : List Edge := [⟨⟨#[false,true,true,true],⟨36,16853759567⟩,#[false,true,true,true]⟩, (-4 : Int)⟩,
⟨⟨#[true,true,true,false],⟨37,19286474448⟩,#[true,true,false,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨39,466267162608⟩,#[true,true,true,false]⟩, (1 : Int)⟩,
⟨⟨#[true,true,true,false],⟨39,134829847052⟩,#[false,true,true,true]⟩, (-1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨40,154292483612⟩,#[true,true,false,true]⟩, (1 : Int)⟩,
⟨⟨#[true,false,true,true],⟨38,233133689826⟩,#[true,true,true,false]⟩, (-3 : Int)⟩,
⟨⟨#[false,true,true,true],⟨40,269659855975⟩,#[false,true,true,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,true,false],⟨41,308585426152⟩,#[true,true,false,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨43,7460276436344⟩,#[true,true,true,false]⟩, (1 : Int)⟩,
⟨⟨#[true,true,true,false],⟨43,2157278929894⟩,#[false,true,true,true]⟩, (-1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨44,2468682949742⟩,#[true,true,false,true]⟩, (1 : Int)⟩,
⟨s48, (0 : Int)⟩]
theorem nonhalt36 : Nonhalting s36.tape := by
  exact extend_nonhalting (fastPrefix_sound s36 prefix36 (by decide +kernel)) nonhalt48
def s24 : Configuration := ⟨#[false,true,true,true],⟨25,28456903⟩,#[true,true,true,false]⟩
def prefix24 : List Edge := [⟨⟨#[true,true,true,false],⟨27,32929992⟩,#[false,true,true,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨28,37657048⟩,#[true,true,false,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,true,false],⟨28,227667646⟩,#[true,true,true,false]⟩, (-1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨30,263354310⟩,#[false,true,true,true]⟩, (1 : Int)⟩,
⟨⟨#[false,true,true,true],⟨30,150690919⟩,#[true,true,false,true]⟩, (0 : Int)⟩,
⟨⟨#[true,true,true,false],⟨32,3642748136⟩,#[true,true,true,false]⟩, (1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨34,4213210488⟩,#[false,true,true,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,true,false],⟨33,1205347302⟩,#[true,true,false,true]⟩, (-1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨35,29141525614⟩,#[true,true,true,false]⟩, (1 : Int)⟩,
⟨⟨#[false,true,true,true],⟨36,16853530235⟩,#[false,true,true,true]⟩, (0 : Int)⟩,
⟨⟨#[true,true,true,false],⟨37,19287293596⟩,#[true,true,false,true]⟩, (1 : Int)⟩,
⟨s36, (1 : Int)⟩]
theorem nonhalt24 : Nonhalting s24.tape := by
  exact extend_nonhalting (fastPrefix_sound s24 prefix24 (by decide +kernel)) nonhalt36
def s12 : Configuration := ⟨#[false,true,true,true],⟨13,6771⟩,#[true,true,true,false]⟩
def prefix12 : List Edge := [⟨⟨#[true,true,true,false],⟨15,7860⟩,#[false,true,true,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨16,10236⟩,#[true,true,false,true]⟩, (1 : Int)⟩,
⟨⟨#[true,false,true,true],⟨14,13952⟩,#[true,true,true,false]⟩, (-3 : Int)⟩,
⟨⟨#[false,true,true,true],⟨16,16257⟩,#[false,true,true,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,true,false],⟨17,16770⟩,#[true,true,false,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨19,443270⟩,#[true,true,true,false]⟩, (1 : Int)⟩,
⟨⟨#[false,true,true,true],⟨20,254663⟩,#[false,true,true,true]⟩, (0 : Int)⟩,
⟨⟨#[true,true,true,false],⟨21,288712⟩,#[true,true,false,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨23,7137496⟩,#[true,true,true,false]⟩, (1 : Int)⟩,
⟨⟨#[true,true,true,false],⟨23,2055806⟩,#[false,true,true,true]⟩, (-1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨24,2352774⟩,#[true,true,false,true]⟩, (1 : Int)⟩,
⟨s24, (0 : Int)⟩]
theorem nonhalt12 : Nonhalting s12.tape := by
  exact extend_nonhalting (fastPrefix_sound s12 prefix12 (by decide +kernel)) nonhalt24
def prefix0 : List Edge := [⟨⟨#[false,true,true,true],⟨4,15⟩,#[true,true,false,false]⟩, (1 : Int)⟩,
⟨⟨#[true,true,true,false],⟨6,0⟩,#[true,false,true,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨7,64⟩,#[true,true,true,false]⟩, (1 : Int)⟩,
⟨⟨#[true,true,true,false],⟨7,48⟩,#[false,true,true,true]⟩, (-1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨8,112⟩,#[true,true,false,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,true,false],⟨8,236⟩,#[true,true,true,false]⟩, (-1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨10,124⟩,#[false,true,true,true]⟩, (1 : Int)⟩,
⟨⟨#[true,false,true,true],⟨7,8⟩,#[true,true,false,true]⟩, (-3 : Int)⟩,
⟨⟨#[false,true,true,true],⟨9,409⟩,#[true,true,true,false]⟩, (1 : Int)⟩,
⟨⟨#[true,true,true,false],⟨11,442⟩,#[false,true,true,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨12,990⟩,#[true,true,false,true]⟩, (1 : Int)⟩,
⟨s12, (0 : Int)⟩]
theorem nonhalt0 : Nonhalting program.tape := by
  exact extend_nonhalting (fastPrefix_sound program prefix0 (by decide +kernel)) nonhalt12
theorem nonhalting : Nonhalting program.tape := nonhalt0
#print axioms nonhalting
end Rule110.GeneratedGrowing.Size11Case0004
