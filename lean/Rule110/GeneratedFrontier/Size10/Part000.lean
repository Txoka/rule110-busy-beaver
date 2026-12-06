import Rule110.FrontierLinks

namespace Rule110.GeneratedFrontier.Size10.Part000
open Rule110.FrontierLinks
set_option maxHeartbeats 0
set_option maxRecDepth 1000000

def m0000 : Meeting := ⟨⟨#[false,false,false,false,false,false,false,true],⟨0,0⟩,#[false,true]⟩,⟨#[false,false,false,false,false,false,true,true],⟨0,0⟩,#[true]⟩,⟨#[false,false,false,false,false,false,true,true],⟨0,0⟩,#[true]⟩,⟨#[false,false,false,false,false,false,true,true],⟨0,0⟩,#[true]⟩,1,0,(0 : Int),(0 : Int),(0 : Int)⟩
theorem checked0000 : Nonhalting m0000.source.tape ↔ Nonhalting m0000.target.tape := m0000.sameNonhalting (by decide +kernel)
def m0001 : Meeting := ⟨⟨#[false,false,false,false,false,false,false,true],⟨0,0⟩,#[true,false]⟩,⟨#[false,false,false,false,false,false,true,true],⟨0,0⟩,#[true]⟩,⟨#[false,false,false,false,false,false,true,true],⟨0,0⟩,#[true]⟩,⟨#[false,false,false,false,false,false,true,true],⟨0,0⟩,#[true]⟩,1,0,(0 : Int),(0 : Int),(0 : Int)⟩
theorem checked0001 : Nonhalting m0001.source.tape ↔ Nonhalting m0001.target.tape := m0001.sameNonhalting (by decide +kernel)
def m0002 : Meeting := ⟨⟨#[false,false,false,false,false,false,true,false],⟨1,0⟩,#[true]⟩,⟨#[false,false,false,false,false,true,false,false],⟨0,0⟩,#[true]⟩,⟨#[false,false,false,false,false,false,true,false],⟨1,0⟩,#[true]⟩,⟨#[false,false,false,false,false,true,false,false],⟨0,0⟩,#[true]⟩,0,0,(0 : Int),(0 : Int),(-1 : Int)⟩
theorem checked0002 : Nonhalting m0002.source.tape ↔ Nonhalting m0002.target.tape := m0002.sameNonhalting (by decide +kernel)
def m0003 : Meeting := ⟨⟨#[false,false,false,false,false,false,true,false],⟨0,0⟩,#[true,false]⟩,⟨#[false,false,false,false,false,false,true,true],⟨0,0⟩,#[true]⟩,⟨#[false,false,false,false,false,false,true,true],⟨0,0⟩,#[true]⟩,⟨#[false,false,false,false,false,false,true,true],⟨0,0⟩,#[true]⟩,1,0,(1 : Int),(0 : Int),(0 : Int)⟩
theorem checked0003 : Nonhalting m0003.source.tape ↔ Nonhalting m0003.target.tape := m0003.sameNonhalting (by decide +kernel)
def m0004 : Meeting := ⟨⟨#[false,false,false,false,false,false,true,true],⟨0,0⟩,#[true,true]⟩,⟨#[false,false,false,false,false,false,true,true],⟨0,0⟩,#[true]⟩,⟨#[false,false,false,false,false,false,true,true],⟨0,0⟩,#[true,true]⟩,⟨#[false,false,false,false,false,false,true,true],⟨0,0⟩,#[true]⟩,0,0,(0 : Int),(0 : Int),(0 : Int)⟩
theorem checked0004 : Nonhalting m0004.source.tape ↔ Nonhalting m0004.target.tape := m0004.sameNonhalting (by decide +kernel)
def m0005 : Meeting := ⟨⟨#[false,false,false,false,false,false,true,true],⟨1,1⟩,#[true]⟩,⟨#[false,false,false,false,false,false,true,true],⟨0,0⟩,#[true]⟩,⟨#[false,false,false,false,false,false,true,true],⟨1,1⟩,#[true]⟩,⟨#[false,false,false,false,false,false,true,true],⟨0,0⟩,#[true]⟩,0,0,(0 : Int),(0 : Int),(0 : Int)⟩
theorem checked0005 : Nonhalting m0005.source.tape ↔ Nonhalting m0005.target.tape := m0005.sameNonhalting (by decide +kernel)
def m0006 : Meeting := ⟨⟨#[false,false,false,false,false,true,false,false],⟨0,0⟩,#[false,true]⟩,⟨#[false,false,false,false,true,true,false,false],⟨0,0⟩,#[true]⟩,⟨#[false,false,false,false,true,true,false,false],⟨0,0⟩,#[true]⟩,⟨#[false,false,false,false,true,true,false,false],⟨0,0⟩,#[true]⟩,1,0,(0 : Int),(0 : Int),(0 : Int)⟩
theorem checked0006 : Nonhalting m0006.source.tape ↔ Nonhalting m0006.target.tape := m0006.sameNonhalting (by decide +kernel)
def m0007 : Meeting := ⟨⟨#[false,false,false,false,false,true,false,false],⟨1,1⟩,#[false]⟩,⟨#[false,false,false,false,false,true,false,false],⟨0,0⟩,#[true]⟩,⟨#[false,false,false,false,false,true,true,false],⟨2,3⟩,#[false]⟩,⟨#[false,false,false,false,false,true,true,false],⟨2,3⟩,#[false]⟩,1,1,(1 : Int),(1 : Int),(0 : Int)⟩
theorem checked0007 : Nonhalting m0007.source.tape ↔ Nonhalting m0007.target.tape := m0007.sameNonhalting (by decide +kernel)
def m0008 : Meeting := ⟨⟨#[false,false,false,false,false,true,false,false],⟨0,0⟩,#[true,true]⟩,⟨#[false,false,false,false,false,true,false,false],⟨0,0⟩,#[true]⟩,⟨#[false,false,false,false,false,true,false,false],⟨0,0⟩,#[true,true]⟩,⟨#[false,false,false,false,false,true,false,false],⟨0,0⟩,#[true]⟩,0,0,(0 : Int),(0 : Int),(0 : Int)⟩
theorem checked0008 : Nonhalting m0008.source.tape ↔ Nonhalting m0008.target.tape := m0008.sameNonhalting (by decide +kernel)
def m0009 : Meeting := ⟨⟨#[false,false,false,false,false,true,false,false],⟨1,1⟩,#[true]⟩,⟨#[false,false,false,false,false,true,false,false],⟨0,0⟩,#[true]⟩,⟨#[false,false,false,false,false,true,false,false],⟨1,1⟩,#[true]⟩,⟨#[false,false,false,false,false,true,false,false],⟨0,0⟩,#[true]⟩,0,0,(0 : Int),(0 : Int),(0 : Int)⟩
theorem checked0009 : Nonhalting m0009.source.tape ↔ Nonhalting m0009.target.tape := m0009.sameNonhalting (by decide +kernel)
def m0010 : Meeting := ⟨⟨#[false,false,false,false,false,true,false,true],⟨0,0⟩,#[false,true]⟩,⟨#[false,false,false,false,true,true,true,true],⟨0,0⟩,#[true]⟩,⟨#[false,false,false,false,true,true,true,true],⟨0,0⟩,#[true]⟩,⟨#[false,false,false,false,true,true,true,true],⟨0,0⟩,#[true]⟩,1,0,(0 : Int),(0 : Int),(0 : Int)⟩
theorem checked0010 : Nonhalting m0010.source.tape ↔ Nonhalting m0010.target.tape := m0010.sameNonhalting (by decide +kernel)
def m0011 : Meeting := ⟨⟨#[false,false,false,false,false,true,false,true],⟨1,0⟩,#[true]⟩,⟨#[false,false,false,false,true,false,true,false],⟨0,0⟩,#[true]⟩,⟨#[false,false,false,false,false,true,false,true],⟨1,0⟩,#[true]⟩,⟨#[false,false,false,false,true,false,true,false],⟨0,0⟩,#[true]⟩,0,0,(0 : Int),(0 : Int),(-1 : Int)⟩
theorem checked0011 : Nonhalting m0011.source.tape ↔ Nonhalting m0011.target.tape := m0011.sameNonhalting (by decide +kernel)
def m0012 : Meeting := ⟨⟨#[false,false,false,false,false,true,false,true],⟨0,0⟩,#[true,false]⟩,⟨#[false,false,false,false,true,true,true,true],⟨0,0⟩,#[true]⟩,⟨#[false,false,false,false,true,true,true,true],⟨0,0⟩,#[true]⟩,⟨#[false,false,false,false,true,true,true,true],⟨0,0⟩,#[true]⟩,1,0,(0 : Int),(0 : Int),(0 : Int)⟩
theorem checked0012 : Nonhalting m0012.source.tape ↔ Nonhalting m0012.target.tape := m0012.sameNonhalting (by decide +kernel)
def m0013 : Meeting := ⟨⟨#[false,false,false,false,false,true,true,false],⟨1,0⟩,#[true]⟩,⟨#[false,false,false,false,true,true,false,false],⟨0,0⟩,#[true]⟩,⟨#[false,false,false,false,false,true,true,false],⟨1,0⟩,#[true]⟩,⟨#[false,false,false,false,true,true,false,false],⟨0,0⟩,#[true]⟩,0,0,(0 : Int),(0 : Int),(-1 : Int)⟩
theorem checked0013 : Nonhalting m0013.source.tape ↔ Nonhalting m0013.target.tape := m0013.sameNonhalting (by decide +kernel)
def m0014 : Meeting := ⟨⟨#[false,false,false,false,false,true,true,true],⟨0,0⟩,#[true,false]⟩,⟨#[true,true,true,true,true,false,true,true],⟨0,0⟩,#[false]⟩,⟨#[true,true,false,false,false,true,true,true],⟨3,6⟩,#[false]⟩,⟨#[true,true,false,false,false,true,true,true],⟨3,6⟩,#[false]⟩,2,3,(2 : Int),(3 : Int),(0 : Int)⟩
theorem checked0014 : Nonhalting m0014.source.tape ↔ Nonhalting m0014.target.tape := m0014.sameNonhalting (by decide +kernel)
def m0015 : Meeting := ⟨⟨#[false,false,false,false,false,true,true,true],⟨1,1⟩,#[false]⟩,⟨#[true,true,true,true,true,false,true,true],⟨0,0⟩,#[false]⟩,⟨#[false,false,false,false,false,true,true,true],⟨1,1⟩,#[false]⟩,⟨#[false,false,false,false,false,true,true,true],⟨1,1⟩,#[false]⟩,0,1,(0 : Int),(1 : Int),(0 : Int)⟩
theorem checked0015 : Nonhalting m0015.source.tape ↔ Nonhalting m0015.target.tape := m0015.sameNonhalting (by decide +kernel)
end Rule110.GeneratedFrontier.Size10.Part000
