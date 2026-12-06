import Rule110.GrowingWord

namespace Rule110.GeneratedGrowing.Size11Case0002
open Rule110.GrowingWord Rule110.WindowCertificate
set_option maxHeartbeats 0
set_option maxRecDepth 1000000

-- 81 steps to the concretely checked pumping base, with 0 extra copies.
def program : Configuration := ⟨#[false,false,true,false],⟨3,3⟩,#[false,true,true,true]⟩
def f0 : Frame := ⟨⟨#[true,true,false,true],⟨82,1185976669281958169403768⟩,#[false,true,true,true]⟩, (62 : Int)⟩
def f1 : Frame := ⟨⟨#[true,true,true,false],⟨81,339293225818718511634662⟩,#[true,true,false,true]⟩, (61 : Int)⟩
def f2 : Frame := ⟨⟨#[true,true,false,true],⟨83,8202660935626086642563438⟩,#[true,true,true,false]⟩, (62 : Int)⟩
def f3 : Frame := ⟨⟨#[false,true,true,true],⟨84,4743906677127832677625339⟩,#[false,true,true,true]⟩, (62 : Int)⟩
def f4 : Frame := ⟨⟨#[true,true,true,false],⟨85,5428691613099496186183196⟩,#[true,true,false,true]⟩, (63 : Int)⟩
def f5 : Frame := ⟨⟨#[true,true,false,true],⟨87,131242574970017386280912428⟩,#[true,true,true,false]⟩, (64 : Int)⟩
def f6 : Frame := ⟨⟨#[false,true,true,true],⟨84,4743906677127832677625971⟩,#[false,true,true,true]⟩, (60 : Int)⟩
def f7 : Frame := ⟨⟨#[true,true,true,false],⟨85,5428691613099496186179764⟩,#[true,true,false,true]⟩, (61 : Int)⟩
def f8 : Frame := ⟨⟨#[true,true,false,true],⟨87,131242574970017386280923644⟩,#[true,true,true,false]⟩, (62 : Int)⟩
def f9 : Frame := ⟨⟨#[true,false,true,true],⟨85,9487813354255665355253536⟩,#[false,true,true,true]⟩, (59 : Int)⟩
def f10 : Frame := ⟨⟨#[false,true,true,true],⟨86,10857383226198992372362081⟩,#[true,true,false,true]⟩, (60 : Int)⟩
def f11 : Frame := ⟨⟨#[true,true,true,false],⟨88,262485149940034772561854434⟩,#[true,true,true,false]⟩, (61 : Int)⟩
def f12 : Frame := ⟨⟨#[true,true,false,true],⟨90,303610027336181291368087654⟩,#[false,true,true,true]⟩, (62 : Int)⟩
def f13 : Frame := ⟨⟨#[false,true,true,true],⟨90,173718131619183877957795959⟩,#[true,true,false,true]⟩, (62 : Int)⟩
def f14 : Frame := ⟨⟨#[true,true,true,false],⟨92,4199762399040556360989655224⟩,#[true,true,true,false]⟩, (63 : Int)⟩
def f15 : Frame := ⟨⟨#[true,true,false,true],⟨94,4857760437378900661889450456⟩,#[false,true,true,true]⟩, (64 : Int)⟩
def f16 : Frame := ⟨⟨#[true,true,true,false],⟨93,1389745052953471023662395582⟩,#[true,true,false,true]⟩, (63 : Int)⟩
def f17 : Frame := ⟨⟨#[true,true,false,true],⟨95,33598099192324450887917285830⟩,#[true,true,true,false]⟩, (64 : Int)⟩
def f18 : Frame := ⟨⟨#[false,true,true,true],⟨96,19431041749515602647557863783⟩,#[false,true,true,true]⟩, (64 : Int)⟩
def f19 : Frame := ⟨⟨#[true,true,true,false],⟨97,22235920847255536378598136808⟩,#[true,true,false,true]⟩, (65 : Int)⟩
def f20 : Frame := ⟨⟨#[true,true,false,true],⟨99,537569587077191214206676647032⟩,#[true,true,true,false]⟩, (66 : Int)⟩
def f21 : Frame := ⟨⟨#[true,true,true,false],⟨99,155448333996124821180462863142⟩,#[false,true,true,true]⟩, (65 : Int)⟩
def f22 : Frame := ⟨⟨#[true,true,false,true],⟨100,177887366778044291028785248110⟩,#[true,true,false,true]⟩, (66 : Int)⟩
def f23 : Frame := ⟨⟨#[false,true,true,true],⟨101,2150278348308764856826706771451⟩,#[true,true,true,false]⟩, (66 : Int)⟩
def f24 : Frame := ⟨⟨#[true,true,true,false],⟨103,2487173343937997138887406112284⟩,#[false,true,true,true]⟩, (67 : Int)⟩
def f25 : Frame := ⟨⟨#[true,true,false,true],⟨104,2846197868448708656460564715052⟩,#[true,true,false,true]⟩, (68 : Int)⟩
def f26 : Frame := ⟨⟨#[false,true,true,true],⟨101,2150278348308764856826706673651⟩,#[true,true,true,false]⟩, (64 : Int)⟩
def f27 : Frame := ⟨⟨#[true,true,true,false],⟨103,2487173343937997138887406141492⟩,#[false,true,true,true]⟩, (65 : Int)⟩
def f28 : Frame := ⟨⟨#[true,true,false,true],⟨104,2846197868448708656460564709500⟩,#[true,true,false,true]⟩, (66 : Int)⟩
def f29 : Frame := ⟨⟨#[true,false,true,true],⟨102,4300556696617529713653413346312⟩,#[true,true,true,false]⟩, (63 : Int)⟩
def f30 : Frame := ⟨⟨#[false,true,true,true],⟨104,4974346687875994277774812285977⟩,#[false,true,true,true]⟩, (64 : Int)⟩
def f31 : Frame := ⟨⟨#[true,true,true,false],⟨105,5692395736897417312921129425978⟩,#[true,true,false,true]⟩, (65 : Int)⟩
def f32 : Frame := ⟨⟨#[true,true,false,true],⟨107,137617814291760950836909227093086⟩,#[true,true,true,false]⟩, (66 : Int)⟩
def f33 : Frame := ⟨⟨#[false,true,true,true],⟨108,79589547006015908444396996591219⟩,#[false,true,true,true]⟩, (66 : Int)⟩
def f34 : Frame := ⟨⟨#[true,true,true,false],⟨109,91078331790358677006738070767284⟩,#[true,true,false,true]⟩, (67 : Int)⟩
def f35 : Frame := ⟨⟨#[true,true,false,true],⟨111,2201885028668175213390547633508348⟩,#[true,true,true,false]⟩, (68 : Int)⟩
def f36 : Frame := ⟨⟨#[true,false,true,true],⟨109,159179094012031816888793993179392⟩,#[false,true,true,true]⟩, (65 : Int)⟩
def f37 : Frame := ⟨⟨#[false,true,true,true],⟨110,182156663580717354013476141544193⟩,#[true,true,false,true]⟩, (66 : Int)⟩
def f38 : Frame := ⟨⟨#[true,true,true,false],⟨112,4403770057336350426781095267038978⟩,#[true,true,true,false]⟩, (67 : Int)⟩
def f39 : Frame := ⟨⟨#[true,true,false,true],⟨114,5093731008385018140441407781780230⟩,#[false,true,true,true]⟩, (68 : Int)⟩
def f40 : Frame := ⟨⟨#[false,true,true,true],⟨114,2914506617291477664215618264756103⟩,#[true,true,false,true]⟩, (68 : Int)⟩
def f41 : Frame := ⟨⟨#[true,true,true,false],⟨116,70460320917381606828497524272427400⟩,#[true,true,true,false]⟩, (69 : Int)⟩
def f42 : Frame := ⟨⟨#[true,true,false,true],⟨118,81499696134160290247062524508550040⟩,#[false,true,true,true]⟩, (70 : Int)⟩
def f43 : Frame := ⟨⟨#[true,true,true,false],⟨117,23316052938331821313724946118049134⟩,#[true,true,false,true]⟩, (69 : Int)⟩
def f44 : Frame := ⟨⟨#[true,true,false,true],⟨119,563682567339052854627980194179420150⟩,#[true,true,true,false]⟩, (70 : Int)⟩
def f45 : Frame := ⟨⟨#[false,true,true,true],⟨120,325998784536641160988250098034198559⟩,#[false,true,true,true]⟩, (70 : Int)⟩
def f46 : Frame := ⟨⟨#[true,true,true,false],⟨121,373056847013309141019599137888786464⟩,#[true,true,false,true]⟩, (71 : Int)⟩
def f47 : Frame := ⟨⟨#[true,true,false,true],⟨123,9018921077424845674047683106870720608⟩,#[true,true,true,false]⟩, (72 : Int)⟩
def f48 : Frame := ⟨⟨#[true,true,true,false],⟨123,2607990276293129287906000784273589816⟩,#[false,true,true,true]⟩, (71 : Int)⟩
def f49 : Frame := ⟨⟨#[true,true,false,true],⟨124,2984454776106473128156793103110295128⟩,#[true,true,false,true]⟩, (72 : Int)⟩
def f50 : Frame := ⟨⟨#[true,true,true,false],⟨124,18037842154849691348095366213741442494⟩,#[true,true,true,false]⟩, (71 : Int)⟩
def f51 : Frame := ⟨⟨#[true,true,false,true],⟨126,20863922210345034303248006274188722118⟩,#[false,true,true,true]⟩, (72 : Int)⟩
def f52 : Frame := ⟨⟨#[false,true,true,true],⟨126,11937819104425892512627172412441174119⟩,#[true,true,false,true]⟩, (72 : Int)⟩
def f53 : Frame := ⟨⟨#[true,true,true,false],⟨128,288605474477595061569525859419863081192⟩,#[true,true,true,false]⟩, (73 : Int)⟩
def f54 : Frame := ⟨⟨#[true,true,false,true],⟨130,333822755365520548851968100387019547000⟩,#[false,true,true,true]⟩, (74 : Int)⟩
theorem edge54 : Trail 48 f54 f54 0 := Trail.nil _
theorem edge53 : Trail 48 f53 f54 1 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge54
theorem edge52 : Trail 48 f52 f54 2 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge53
theorem edge51 : Trail 48 f51 f54 3 := Trail.cons (0 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge52
theorem edge50 : Trail 48 f50 f54 4 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge51
theorem edge49 : Trail 48 f49 f54 5 := Trail.cons (-1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge50
theorem edge48 : Trail 48 f48 f54 6 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge49
theorem edge47 : Trail 48 f47 f54 7 := Trail.cons (-1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge48
theorem edge46 : Trail 48 f46 f54 8 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge47
theorem edge45 : Trail 48 f45 f54 9 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge46
theorem edge44 : Trail 48 f44 f54 10 := Trail.cons (0 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge45
theorem edge43 : Trail 48 f43 f54 11 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge44
theorem edge42 : Trail 48 f42 f54 12 := Trail.cons (-1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge43
theorem edge41 : Trail 48 f41 f54 13 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge42
theorem edge40 : Trail 48 f40 f54 14 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge41
theorem edge39 : Trail 48 f39 f54 15 := Trail.cons (0 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge40
theorem edge38 : Trail 48 f38 f54 16 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge39
theorem edge37 : Trail 48 f37 f54 17 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge38
theorem edge36 : Trail 48 f36 f54 18 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge37
theorem edge35 : Trail 48 f35 f54 19 := Trail.cons (-3 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge36
theorem edge34 : Trail 48 f34 f54 20 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge35
theorem edge33 : Trail 48 f33 f54 21 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge34
theorem edge32 : Trail 48 f32 f54 22 := Trail.cons (0 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge33
theorem edge31 : Trail 48 f31 f54 23 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge32
theorem edge30 : Trail 48 f30 f54 24 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge31
theorem edge29 : Trail 48 f29 f54 25 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge30
theorem edge28 : Trail 48 f28 f54 26 := Trail.cons (-3 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge29
theorem edge27 : Trail 48 f27 f54 27 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge28
theorem edge26 : Trail 48 f26 f54 28 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge27
theorem edge25 : Trail 48 f25 f54 29 := Trail.cons (-4 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge26
theorem edge24 : Trail 48 f24 f54 30 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge25
theorem edge23 : Trail 48 f23 f54 31 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge24
theorem edge22 : Trail 48 f22 f54 32 := Trail.cons (0 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge23
theorem edge21 : Trail 48 f21 f54 33 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge22
theorem edge20 : Trail 48 f20 f54 34 := Trail.cons (-1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge21
theorem edge19 : Trail 48 f19 f54 35 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge20
theorem edge18 : Trail 48 f18 f54 36 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge19
theorem edge17 : Trail 48 f17 f54 37 := Trail.cons (0 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge18
theorem edge16 : Trail 48 f16 f54 38 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge17
theorem edge15 : Trail 48 f15 f54 39 := Trail.cons (-1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge16
theorem edge14 : Trail 48 f14 f54 40 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge15
theorem edge13 : Trail 48 f13 f54 41 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge14
theorem edge12 : Trail 48 f12 f54 42 := Trail.cons (0 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge13
theorem edge11 : Trail 48 f11 f54 43 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge12
theorem edge10 : Trail 48 f10 f54 44 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge11
theorem edge9 : Trail 48 f9 f54 45 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge10
theorem edge8 : Trail 48 f8 f54 46 := Trail.cons (-3 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge9
theorem edge7 : Trail 48 f7 f54 47 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge8
theorem edge6 : Trail 48 f6 f54 48 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge7
theorem edge5 : Trail 48 f5 f54 49 := Trail.cons (-4 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge6
theorem edge4 : Trail 48 f4 f54 50 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge5
theorem edge3 : Trail 48 f3 f54 51 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge4
theorem edge2 : Trail 48 f2 f54 52 := Trail.cons (0 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge3
theorem edge1 : Trail 48 f1 f54 53 := Trail.cons (1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge2
theorem edge0 : Trail 48 f0 f54 54 := Trail.cons (-1 : Int) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) edge1
theorem pump : Nonhalting f0.state.tape :=
  growing_nonhalting (by decide +kernel) (by decide +kernel) edge0 (by decide +kernel) (by decide +kernel)
def s72 : Configuration := ⟨#[false,true,true,true],⟨72,1158180341095662274591⟩,#[false,true,true,true]⟩
def prefix72 : List Edge := [⟨⟨#[true,true,true,false],⟨73,1325364163354369185824⟩,#[true,true,false,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨75,32041644279789400946784⟩,#[true,true,true,false]⟩, (1 : Int)⟩,
⟨⟨#[true,true,true,false],⟨75,9265442728765298198072⟩,#[false,true,true,true]⟩, (-1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨76,10602913306834953490008⟩,#[true,true,false,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,true,false],⟨76,64083288559578801894846⟩,#[true,true,true,false]⟩, (-1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨78,74123541830122385588166⟩,#[false,true,true,true]⟩, (1 : Int)⟩,
⟨⟨#[false,true,true,true],⟨78,42411653227339813953639⟩,#[true,true,false,true]⟩, (0 : Int)⟩,
⟨⟨#[true,true,true,false],⟨80,1025332616953260830318824⟩,#[true,true,true,false]⟩, (1 : Int)⟩,
⟨f0.state, (1 : Int)⟩]
theorem nonhalt72 : Nonhalting s72.tape := by
  exact extend_nonhalting (fastPrefix_sound s72 prefix72 (by decide +kernel)) pump
def s60 : Configuration := ⟨#[false,true,true,true],⟨60,282758872337809011⟩,#[false,true,true,true]⟩
def prefix60 : List Edge := [⟨⟨#[true,true,true,false],⟨61,323575235193931444⟩,#[true,true,false,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨63,7822667060495454204⟩,#[true,true,true,false]⟩, (1 : Int)⟩,
⟨⟨#[true,false,true,true],⟨61,565517744675614976⟩,#[false,true,true,true]⟩, (-3 : Int)⟩,
⟨⟨#[false,true,true,true],⟨62,647150470387872513⟩,#[true,true,false,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,true,false],⟨64,15645334120990930690⟩,#[true,true,true,false]⟩, (1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨66,18096567829619718918⟩,#[false,true,true,true]⟩, (1 : Int)⟩,
⟨⟨#[false,true,true,true],⟨66,10354407526206009223⟩,#[true,true,false,true]⟩, (0 : Int)⟩,
⟨⟨#[true,true,true,false],⟨68,250325345935854694792⟩,#[true,true,true,false]⟩, (1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨70,289545085273915569048⟩,#[false,true,true,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,true,false],⟨69,82835260209648074094⟩,#[true,true,false,true]⟩, (-1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨71,2002602767486837559286⟩,#[true,true,true,false]⟩, (1 : Int)⟩,
⟨s72, (0 : Int)⟩]
theorem nonhalt60 : Nonhalting s60.tape := by
  exact extend_nonhalting (fastPrefix_sound s60 prefix60 (by decide +kernel)) nonhalt72
def s48 : Configuration := ⟨#[true,true,true,false],⟨51,552263422513958⟩,#[false,true,true,true]⟩
def prefix48 : List Edge := [⟨⟨#[true,true,false,true],⟨52,631982881191790⟩,#[true,true,false,true]⟩, (1 : Int)⟩,
⟨⟨#[false,true,true,true],⟨53,7639323301363195⟩,#[true,true,true,false]⟩, (0 : Int)⟩,
⟨⟨#[true,true,true,false],⟨55,8836214760525340⟩,#[false,true,true,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨56,10111726099813932⟩,#[true,true,false,true]⟩, (1 : Int)⟩,
⟨⟨#[false,true,true,true],⟨53,7639323301265395⟩,#[true,true,true,false]⟩, (-4 : Int)⟩,
⟨⟨#[true,true,true,false],⟨55,8836214760554548⟩,#[false,true,true,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨56,10111726099808380⟩,#[true,true,false,true]⟩, (1 : Int)⟩,
⟨⟨#[true,false,true,true],⟨54,15278646602529800⟩,#[true,true,true,false]⟩, (-3 : Int)⟩,
⟨⟨#[false,true,true,true],⟨56,17672429521112089⟩,#[false,true,true,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,true,false],⟨57,20223452199623738⟩,#[true,true,false,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨59,488916691280964702⟩,#[true,true,true,false]⟩, (1 : Int)⟩,
⟨s60, (0 : Int)⟩]
theorem nonhalt48 : Nonhalting s48.tape := by
  exact extend_nonhalting (fastPrefix_sound s48 prefix48 (by decide +kernel)) nonhalt60
def s36 : Configuration := ⟨#[true,false,true,true],⟨37,33707484960⟩,#[false,true,true,true]⟩
def prefix36 : List Edge := [⟨⟨#[false,true,true,true],⟨38,38573173601⟩,#[true,true,false,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,true,false],⟨40,932534583266⟩,#[true,true,true,false]⟩, (1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨42,1078639493222⟩,#[false,true,true,true]⟩, (1 : Int)⟩,
⟨⟨#[false,true,true,true],⟨42,617170780279⟩,#[true,true,false,true]⟩, (0 : Int)⟩,
⟨⟨#[true,true,true,false],⟨44,14920553316536⟩,#[true,true,true,false]⟩, (1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨46,17258231939544⟩,#[false,true,true,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,true,false],⟨45,4937366270142⟩,#[true,true,false,true]⟩, (-1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨47,119364426576326⟩,#[true,true,true,false]⟩, (1 : Int)⟩,
⟨⟨#[false,true,true,true],⟨48,69032927820135⟩,#[false,true,true,true]⟩, (0 : Int)⟩,
⟨⟨#[true,true,true,false],⟨49,78997860129768⟩,#[true,true,false,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨51,1909830825294968⟩,#[true,true,true,false]⟩, (1 : Int)⟩,
⟨s48, (-1 : Int)⟩]
theorem nonhalt36 : Nonhalting s36.tape := by
  exact extend_nonhalting (fastPrefix_sound s36 prefix36 (by decide +kernel)) nonhalt48
def s24 : Configuration := ⟨#[true,true,false,true],⟨30,263339974⟩,#[false,true,true,true]⟩
def prefix24 : List Edge := [⟨⟨#[false,true,true,true],⟨30,150675559⟩,#[true,true,false,true]⟩, (0 : Int)⟩,
⟨⟨#[true,true,true,false],⟨32,3642712296⟩,#[true,true,true,false]⟩, (1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨34,4213432696⟩,#[false,true,true,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,true,false],⟨33,1205410022⟩,#[true,true,false,true]⟩, (-1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨35,29141711214⟩,#[true,true,true,false]⟩, (1 : Int)⟩,
⟨⟨#[false,true,true,true],⟨36,16853741051⟩,#[false,true,true,true]⟩, (0 : Int)⟩,
⟨⟨#[true,true,true,false],⟨37,19286588956⟩,#[true,true,false,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨39,466267276844⟩,#[true,true,true,false]⟩, (1 : Int)⟩,
⟨⟨#[false,true,true,true],⟨36,16853741683⟩,#[false,true,true,true]⟩, (-4 : Int)⟩,
⟨⟨#[true,true,true,false],⟨37,19286585524⟩,#[true,true,false,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨39,466267288060⟩,#[true,true,true,false]⟩, (1 : Int)⟩,
⟨s36, (-3 : Int)⟩]
theorem nonhalt24 : Nonhalting s24.tape := by
  exact extend_nonhalting (fastPrefix_sound s24 prefix24 (by decide +kernel)) nonhalt36
def s12 : Configuration := ⟨#[true,true,false,true],⟨18,65254⟩,#[false,true,true,true]⟩
def prefix12 : List Edge := [⟨⟨#[false,true,true,true],⟨18,33719⟩,#[true,true,false,true]⟩, (0 : Int)⟩,
⟨⟨#[true,true,true,false],⟨20,886264⟩,#[true,true,true,false]⟩, (1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨22,1019416⟩,#[false,true,true,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,true,false],⟨21,288142⟩,#[true,true,false,true]⟩, (-1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨23,7139222⟩,#[true,true,true,false]⟩, (1 : Int)⟩,
⟨⟨#[false,true,true,true],⟨24,4110559⟩,#[false,true,true,true]⟩, (0 : Int)⟩,
⟨⟨#[true,true,true,false],⟨25,4708832⟩,#[true,true,false,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨27,113834592⟩,#[true,true,true,false]⟩, (1 : Int)⟩,
⟨⟨#[true,true,true,false],⟨27,32917432⟩,#[false,true,true,true]⟩, (-1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨28,37669336⟩,#[true,true,false,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,true,false],⟨28,227669694⟩,#[true,true,true,false]⟩, (-1 : Int)⟩,
⟨s24, (1 : Int)⟩]
theorem nonhalt12 : Nonhalting s12.tape := by
  exact extend_nonhalting (fastPrefix_sound s12 prefix12 (by decide +kernel)) nonhalt24
def prefix0 : List Edge := [⟨⟨#[false,false,true,true],⟨4,7⟩,#[true,true,false,true]⟩, (1 : Int)⟩,
⟨⟨#[true,false,true,true],⟨6,56⟩,#[true,true,true,false]⟩, (1 : Int)⟩,
⟨⟨#[false,true,true,true],⟨8,25⟩,#[false,true,true,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,true,false],⟨9,58⟩,#[true,true,false,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨11,1630⟩,#[true,true,true,false]⟩, (1 : Int)⟩,
⟨⟨#[false,true,true,true],⟨12,883⟩,#[false,true,true,true]⟩, (0 : Int)⟩,
⟨⟨#[true,true,true,false],⟨13,1972⟩,#[true,true,false,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,false,true],⟨15,27132⟩,#[true,true,true,false]⟩, (1 : Int)⟩,
⟨⟨#[true,false,true,true],⟨13,1952⟩,#[false,true,true,true]⟩, (-3 : Int)⟩,
⟨⟨#[false,true,true,true],⟨14,2529⟩,#[true,true,false,true]⟩, (1 : Int)⟩,
⟨⟨#[true,true,true,false],⟨16,55906⟩,#[true,true,true,false]⟩, (1 : Int)⟩,
⟨s12, (1 : Int)⟩]
theorem nonhalt0 : Nonhalting program.tape := by
  exact extend_nonhalting (fastPrefix_sound program prefix0 (by decide +kernel)) nonhalt12
theorem nonhalting : Nonhalting program.tape := nonhalt0
#print axioms nonhalting
end Rule110.GeneratedGrowing.Size11Case0002
