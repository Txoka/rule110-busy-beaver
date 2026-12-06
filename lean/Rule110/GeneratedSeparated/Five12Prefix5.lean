import Rule110.ConePrefix
namespace Rule110.GeneratedSeparated.Five12Prefix5
open Rule110
set_option maxHeartbeats 0
set_option maxRecDepth 1000000
def machine : Configuration := ⟨#[false,false,false,true,false,true,true,true],⟨0,0⟩,#[false,false,true,false]⟩
def entry : Configuration := ⟨#[false,false,true,true,false,true,true,true],⟨696,80629410259231910827649474437965217460830633264345235987823182121809632684888174292371532423135341778101111153751394891209404776327080265353985955244444980895502678677946774998038705380475013750417610580228899⟩,#[false,true,true,true]⟩
def s56 : Configuration := ⟨#[false,false,true,true,false,true,true,true],⟨61,1955666765123449319⟩,#[true,true,true,false]⟩
def s112 : Configuration := ⟨#[false,false,true,true,false,true,true,true],⟨126,11937819104441051309037183888546921251⟩,#[true,true,false,true]⟩
def s168 : Configuration := ⟨#[false,false,true,true,false,true,true,true],⟨192,1539485733552847823212262309200786372252177758152871705379⟩,#[false,true,true,true]⟩
def s224 : Configuration := ⟨#[false,false,true,true,false,true,true,true],⟨257,196414707923114887375428885920215542486360994903053028904592029774017330740003⟩,#[true,true,true,false]⟩
def s280 : Configuration := ⟨#[false,false,true,true,false,true,true,true],⟨322,1198958480275507110192321184838296231223836657257580184192714104937709374419287805045380953471779⟩,#[true,true,false,true]⟩
def s336 : Configuration := ⟨#[false,false,true,true,false,true,true,true],⟨388,154616137115001892874258892875912563334452613312197763436144621359068148864321976082141622475637445230717597171383075⟩,#[false,true,true,true]⟩
def s392 : Configuration := ⟨#[false,false,true,true,false,true,true,true],⟨453,19726641663354439926990844825767270734742009566758367345508468684095119876636575077504282679991918516121945982818510694188393458987236131⟩,#[true,true,true,false]⟩
def s448 : Configuration := ⟨#[false,false,true,true,false,true,true,true],⟨518,120415749715103410245654173588579570868285142357490716032854219748506318538249580081294006141978299974417564628167714430057270108757301559714202314210868003⟩,#[true,true,false,true]⟩
def s504 : Configuration := ⟨#[false,false,true,true,false,true,true,true],⟨584,15528659561653813796644203456825239656437287945603869036103609736314823621329211975807976379589964483139330620562692728639712858025641473096071318787414386414773400906146315043⟩,#[false,true,true,true]⟩
def s560 : Configuration := ⟨#[false,false,true,true,false,true,true,true],⟨649,1981218185894293658431492925007765129176610366604713516649073827202652174886177407187093154251620233470998588287858398282098136611374965813182525658970444130667454748827441391812131645255026539299⟩,#[true,true,true,false]⟩
theorem bridge560 (h : Nonhalting entry.tape) : Nonhalting s560.tape :=
  ConePrefix.from_later s560 entry 40 (20 : Int) (by decide +kernel) (h)
theorem bridge504 (h : Nonhalting entry.tape) : Nonhalting s504.tape :=
  ConePrefix.from_later s504 s560 56 (28 : Int) (by decide +kernel) (bridge560 h)
theorem bridge448 (h : Nonhalting entry.tape) : Nonhalting s448.tape :=
  ConePrefix.from_later s448 s504 56 (28 : Int) (by decide +kernel) (bridge504 h)
theorem bridge392 (h : Nonhalting entry.tape) : Nonhalting s392.tape :=
  ConePrefix.from_later s392 s448 56 (28 : Int) (by decide +kernel) (bridge448 h)
theorem bridge336 (h : Nonhalting entry.tape) : Nonhalting s336.tape :=
  ConePrefix.from_later s336 s392 56 (28 : Int) (by decide +kernel) (bridge392 h)
theorem bridge280 (h : Nonhalting entry.tape) : Nonhalting s280.tape :=
  ConePrefix.from_later s280 s336 56 (28 : Int) (by decide +kernel) (bridge336 h)
theorem bridge224 (h : Nonhalting entry.tape) : Nonhalting s224.tape :=
  ConePrefix.from_later s224 s280 56 (28 : Int) (by decide +kernel) (bridge280 h)
theorem bridge168 (h : Nonhalting entry.tape) : Nonhalting s168.tape :=
  ConePrefix.from_later s168 s224 56 (28 : Int) (by decide +kernel) (bridge224 h)
theorem bridge112 (h : Nonhalting entry.tape) : Nonhalting s112.tape :=
  ConePrefix.from_later s112 s168 56 (28 : Int) (by decide +kernel) (bridge168 h)
theorem bridge56 (h : Nonhalting entry.tape) : Nonhalting s56.tape :=
  ConePrefix.from_later s56 s112 56 (28 : Int) (by decide +kernel) (bridge112 h)
theorem bridge0 (h : Nonhalting entry.tape) : Nonhalting machine.tape :=
  ConePrefix.from_later machine s56 56 (25 : Int) (by decide +kernel) (bridge56 h)
theorem fromEntry (h : Nonhalting entry.tape) : Nonhalting machine.tape := bridge0 h
#print axioms fromEntry
end Rule110.GeneratedSeparated.Five12Prefix5
