import Rule110.ConePrefix
namespace Rule110.GeneratedSeparated.Test12Prefix0
open Rule110
set_option maxHeartbeats 0
set_option maxRecDepth 1000000
def machine : Configuration := ⟨#[false,false,false,false,false,false,true,true],⟨0,0⟩,#[false,true,false,false]⟩
def entry : Configuration := ⟨#[false,false,true,false,false,true,true,false],⟨700,4461306741867463216939117037332563499226147321017396128775475379853508715373126901255532962313196089226571955823511953511779183229254377392944096169593595201185835224500294301445466832404635352298097591099840799⟩,#[true,true,true,false]⟩
def s56 : Configuration := ⟨#[false,false,true,false,false,true,true,false],⟨65,5177203774628787679⟩,#[true,true,false,true]⟩
def s112 : Configuration := ⟨#[false,false,true,false,false,true,true,false],⟨131,667645510731041077312909798744336619807⟩,#[false,true,true,true]⟩
def s168 : Configuration := ⟨#[false,false,true,false,false,true,true,false],⟨196,85181301215355360276870701615549167067014366525303091091743⟩,#[true,true,true,false]⟩
def s224 : Configuration := ⟨#[false,false,true,false,false,true,true,false],⟨261,519965355613189151249543442905399011472219366680728700525249780963165996570911⟩,#[true,true,false,true]⟩
def s280 : Configuration := ⟨#[false,false,true,false,false,true,true,false],⟨327,67054060704527115852779664504048424021768256526040160359841907742067222280766450361817947292817695⟩,#[false,true,true,true]⟩
def s336 : Configuration := ⟨#[false,false,true,false,false,true,true,false],⟨392,8555067098902443380063603681927781940934214866249041668283722971029343128942321951997154335674914683715868568398059807⟩,#[true,true,true,false]⟩
def s392 : Configuration := ⟨#[false,false,true,false,false,true,true,false],⟨457,52222006976968035377093478751100255223906427514418228709065417540935136322217785716996942375287336821252137046985687964258129358933711135⟩,#[true,true,false,true]⟩
def s448 : Configuration := ⟨#[false,false,true,false,false,true,true,false],⟨523,6734482573009775946968754785011057302566951360794921842140500318380641521306667159232973051901845898881308982019559437898322833898332918735175409450183285023⟩,#[false,true,true,true]⟩
def s504 : Configuration := ⟨#[false,false,true,false,false,true,true,false],⟨588,859216424525920381075304623152689898180080741759045508143916965722191615573164021582250749233199155721487698164125354067352684679478449704572360673147633423967015896546917472543⟩,#[true,true,true,false]⟩
def s560 : Configuration := ⟨#[false,false,true,false,false,true,true,false],⟨653,5244845609928022487231788466591510238697108521897276847039590368073268151639458118808493584079049811363137417055994185086497045213950047055333763122302418100577158648344475172409528199521088559391⟩,#[true,true,false,true]⟩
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
  ConePrefix.from_later machine s56 56 (29 : Int) (by decide +kernel) (bridge56 h)
theorem fromEntry (h : Nonhalting entry.tape) : Nonhalting machine.tape := bridge0 h
#print axioms fromEntry
end Rule110.GeneratedSeparated.Test12Prefix0
