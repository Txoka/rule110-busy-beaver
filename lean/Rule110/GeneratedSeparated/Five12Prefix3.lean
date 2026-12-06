import Rule110.ConePrefix
namespace Rule110.GeneratedSeparated.Five12Prefix3
open Rule110
set_option maxHeartbeats 0
set_option maxRecDepth 1000000
def machine : Configuration := ⟨#[false,false,false,false,true,false,true,true],⟨0,0⟩,#[false,true,false,false]⟩
def entry : Configuration := ⟨#[true,false,true,true,true,true,true,false],⟨702,17845226967552495172278406928309162724371622446330175237110011699541627418332717931594235386808703327195552514909866641232316857057688837737932374918424205310655523412363629145414180877377162175369202699205156708⟩,#[true,true,true,false]⟩
def s56 : Configuration := ⟨#[true,false,true,true,true,true,true,false],⟨67,20708815051629238236⟩,#[true,true,false,true]⟩
def s112 : Configuration := ⟨#[true,false,true,true,true,true,true,false],⟨133,2670582042955211419252177948887280590692⟩,#[false,true,true,true]⟩
def s168 : Configuration := ⟨#[true,false,true,true,true,true,true,false],⟨198,340725204862999359740279547646175935958562195365231425298276⟩,#[true,true,true,false]⟩
def s224 : Configuration := ⟨#[true,false,true,true,true,true,true,false],⟨263,2079861422374517961017034174576021471166250556998802425294363474770347762982756⟩,#[true,true,false,true]⟩
def s280 : Configuration := ⟨#[true,false,true,true,true,true,true,false],⟨329,268216242821226637301371559431209316193248043170311780800907877428636059358353958228968324103479140⟩,#[false,true,true,true]⟩
def s336 : Configuration := ⟨#[true,false,true,true,true,true,true,false],⟨394,34220268395768249612866053172039505954147380972684697801370817421738235215214273781262949249975239723869903537709850468⟩,#[true,true,true,false]⟩
def s392 : Configuration := ⟨#[true,false,true,true,true,true,true,false],⟨459,208888027900014350661840922196271733132682912155196862276061811134175431833254190483489094859038226770761384399618423072177177150927478628⟩,#[true,true,false,true]⟩
def s448 : Configuration := ⟨#[true,false,true,true,true,true,true,false],⟨525,26937930292352273303678921938806378185626041943555213334662611351003558497610146338568216077604953131626052811319896642971976121165426163016418745186818531172⟩,#[false,true,true,true]⟩
def s504 : Configuration := ⟨#[true,false,true,true,true,true,true,false],⟨590,3436865698119597853196415548876793885634421546876940289876128962790561823464299344425488220488404917702371354445167292749423821739068122583740061355096406423335286741904964263780⟩,#[true,true,true,false]⟩
def s560 : Configuration := ⟨#[true,false,true,true,true,true,true,false],⟨655,20979382438922903507981908675050038932962614217391363356390726594898539831354933691471502873632335394048226410630378131023194617944411241903619538884263583985278316360473258957477036860986600529764⟩,#[true,true,false,true]⟩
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
  ConePrefix.from_later machine s56 56 (31 : Int) (by decide +kernel) (bridge56 h)
theorem fromEntry (h : Nonhalting entry.tape) : Nonhalting machine.tape := bridge0 h
#print axioms fromEntry
end Rule110.GeneratedSeparated.Five12Prefix3
