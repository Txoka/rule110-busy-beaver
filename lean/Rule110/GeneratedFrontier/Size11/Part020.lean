import Rule110.FrontierLinks

namespace Rule110.GeneratedFrontier.Size11.Part020
open Rule110.FrontierLinks
set_option maxHeartbeats 0
set_option maxRecDepth 1000000

def m0320 : Meeting := ⟨⟨#[false,false,false,false,false,true],⟨1,0⟩,#[false,false,true,false]⟩,⟨#[false,false,false,false,false,true],⟨1,0⟩,#[false,false,true,false]⟩,⟨#[false,false,false,true,true,true],⟨0,0⟩,#[false,true,true,true]⟩,⟨#[false,false,true,true,true,false],⟨0,0⟩,#[true,true,true,false]⟩,5,2,(-2 : Int),(-1 : Int),(-1 : Int)⟩
theorem checked0320 : Nonhalting m0320.source.tape := m0320.repeats (by decide +kernel)
def m0321 : Meeting := ⟨⟨#[false,false,false,false,false,true,false,false,false,true],⟨0,0⟩,#[false]⟩,⟨#[false,false,false,false,false,true,false,false,false,true],⟨0,0⟩,#[false]⟩,⟨#[false,false,true,true,true,false,true,true,true,false],⟨0,0⟩,#[false]⟩,⟨#[false,true,true,true,false,true,true,true,false,false],⟨0,0⟩,#[false]⟩,17,2,(-1 : Int),(-2 : Int),(-1 : Int)⟩
theorem checked0321 : Nonhalting m0321.source.tape := m0321.repeats (by decide +kernel)
def m0322 : Meeting := ⟨⟨#[false,false,false,false,false,true],⟨1,0⟩,#[false,true,true,false]⟩,⟨#[false,false,false,false,false,true],⟨1,0⟩,#[false,true,true,false]⟩,⟨#[false,false,true,true,false,true],⟨6,15⟩,#[false,true,true,true]⟩,⟨#[false,false,true,true,false,true],⟨6,15⟩,#[false,true,true,true]⟩,9,6,(2 : Int),(4 : Int),(0 : Int)⟩
theorem checked0322 : Nonhalting m0322.source.tape := m0322.repeats (by decide +kernel)
def m0323 : Meeting := ⟨⟨#[false,false,false,false,false,true,false,true,false],⟨1,0⟩,#[true]⟩,⟨#[false,false,false,false,false,true,false,true,false],⟨1,0⟩,#[true]⟩,⟨#[false,true,true,false,false,false,true,false,false],⟨12,2299⟩,#[false]⟩,⟨#[false,true,true,false,false,false,true,false,false],⟨12,2299⟩,#[false]⟩,34,27,(10 : Int),(10 : Int),(0 : Int)⟩
theorem checked0323 : Nonhalting m0323.source.tape := m0323.repeats (by decide +kernel)
def m0324 : Meeting := ⟨⟨#[false,false,false,false,false,true,false,true,true,true],⟨0,0⟩,#[false]⟩,⟨#[false,false,false,false,false,true,false,true,true,true],⟨0,0⟩,#[false]⟩,⟨#[false,true,true,false,false,true,true,true,false,false],⟨0,0⟩,#[false]⟩,⟨#[false,true,true,false,false,true,true,true,false,false],⟨0,0⟩,#[false]⟩,7,2,(-2 : Int),(-2 : Int),(0 : Int)⟩
theorem checked0324 : Nonhalting m0324.source.tape := m0324.repeats (by decide +kernel)
def m0325 : Meeting := ⟨⟨#[false,false,false,false,false,true],⟨1,1⟩,#[false,false,true,false]⟩,⟨#[false,false,false,false,false,true],⟨1,1⟩,#[false,false,true,false]⟩,⟨#[false,false,true,true,false,true],⟨14,4027⟩,#[false,true,true,true]⟩,⟨#[false,false,true,true,false,true],⟨14,4027⟩,#[false,true,true,true]⟩,15,12,(4 : Int),(6 : Int),(0 : Int)⟩
theorem checked0325 : Nonhalting m0325.source.tape := m0325.repeats (by decide +kernel)
def m0326 : Meeting := ⟨⟨#[false,false,false,false,false,true],⟨1,1⟩,#[true,false,false,true]⟩,⟨#[false,false,false,false,false,true],⟨1,1⟩,#[true,false,false,true]⟩,⟨#[false,false,true,true,false,true],⟨20,257167⟩,#[false,true,true,true]⟩,⟨#[false,false,true,true,false,true],⟨20,257167⟩,#[false,true,true,true]⟩,24,21,(4 : Int),(6 : Int),(0 : Int)⟩
theorem checked0326 : Nonhalting m0326.source.tape := m0326.repeats (by decide +kernel)
def m0327 : Meeting := ⟨⟨#[false,false,false,false,true,false],⟨1,0⟩,#[false,true,true,true]⟩,⟨#[false,false,false,false,true,false],⟨1,0⟩,#[false,true,true,true]⟩,⟨#[false,false,true,true,true,false],⟨2,3⟩,#[true,true,true,false]⟩,⟨#[false,false,true,true,true,false],⟨2,3⟩,#[true,true,true,false]⟩,5,2,(-2 : Int),(0 : Int),(0 : Int)⟩
theorem checked0327 : Nonhalting m0327.source.tape := m0327.repeats (by decide +kernel)
def m0328 : Meeting := ⟨⟨#[false,false,false,false,true,false],⟨1,0⟩,#[true,true,false,true]⟩,⟨#[false,false,false,false,true,false],⟨1,0⟩,#[true,true,false,true]⟩,⟨#[false,false,true,true,false,true],⟨10,143⟩,#[true,true,false,true]⟩,⟨#[false,false,true,true,false,true],⟨10,143⟩,#[true,true,false,true]⟩,9,6,(3 : Int),(5 : Int),(0 : Int)⟩
theorem checked0328 : Nonhalting m0328.source.tape := m0328.repeats (by decide +kernel)
def m0329 : Meeting := ⟨⟨#[false,false,false,false,true,false,false,true,true],⟨0,0⟩,#[false,true]⟩,⟨#[false,false,false,false,true,false,false,true,true],⟨0,0⟩,#[false,true]⟩,⟨#[false,true,true,true,true,true,false,false,false],⟨3,7⟩,#[false]⟩,⟨#[false,true,true,true,true,true,false,false,false],⟨3,7⟩,#[false]⟩,19,12,(5 : Int),(5 : Int),(0 : Int)⟩
theorem checked0329 : Nonhalting m0329.source.tape := m0329.repeats (by decide +kernel)
def m0330 : Meeting := ⟨⟨#[false,false,false,false,true,false],⟨1,1⟩,#[true,true,false,false]⟩,⟨#[false,false,false,false,true,false],⟨1,1⟩,#[true,true,false,false]⟩,⟨#[true,true,false,true,true,true],⟨12,574⟩,#[true,true,false,true]⟩,⟨#[true,true,false,true,true,true],⟨12,574⟩,#[true,true,false,true]⟩,19,16,(-1 : Int),(1 : Int),(0 : Int)⟩
theorem checked0330 : Nonhalting m0330.source.tape := m0330.repeats (by decide +kernel)
def m0331 : Meeting := ⟨⟨#[false,false,false,false,true,true],⟨1,1⟩,#[false,false,true,false]⟩,⟨#[false,false,false,false,true,true],⟨1,1⟩,#[false,false,true,false]⟩,⟨#[false,false,true,true,false,true],⟨43,7460276661391⟩,#[true,true,true,false]⟩,⟨#[false,false,true,true,false,true],⟨43,7460276661391⟩,#[true,true,true,false]⟩,53,50,(8 : Int),(10 : Int),(0 : Int)⟩
theorem checked0331 : Nonhalting m0331.source.tape := m0331.repeats (by decide +kernel)
def m0332 : Meeting := ⟨⟨#[false,false,false,true],⟨0,0⟩,#[false,false,false,false,false,false,false]⟩,⟨#[false,false,false,true],⟨0,0⟩,#[false,false,false,false,false,false,false]⟩,⟨#[true,true,true,false],⟨0,0⟩,#[false]⟩,⟨#[true,true,true,false],⟨0,0⟩,#[false]⟩,4,2,(-1 : Int),(-1 : Int),(0 : Int)⟩
theorem checked0332 : Nonhalting m0332.source.tape := m0332.repeats (by decide +kernel)
def m0333 : Meeting := ⟨⟨#[false,false,false,true],⟨0,0⟩,#[false,false,false,false,false,false,true]⟩,⟨#[false,false,false,true],⟨0,0⟩,#[false,false,false,false,false,false,true]⟩,⟨#[true,true,false,true],⟨0,0⟩,#[true,true,false,false,true,true,true]⟩,⟨#[true,true,true,false],⟨0,0⟩,#[false,true,true,true,true,true,false]⟩,16,4,(-2 : Int),(-1 : Int),(-3 : Int)⟩
theorem checked0333 : Nonhalting m0333.source.tape := m0333.repeats (by decide +kernel)
def m0334 : Meeting := ⟨⟨#[false,false,false,true],⟨1,0⟩,#[false,false,false,false,true,false]⟩,⟨#[false,false,false,true],⟨1,0⟩,#[false,false,false,false,true,false]⟩,⟨#[false,true,true,true],⟨0,0⟩,#[false,false,false,true,true,true]⟩,⟨#[true,true,true,false],⟨0,0⟩,#[false,false,true,true,true,false]⟩,5,2,(-2 : Int),(-1 : Int),(-1 : Int)⟩
theorem checked0334 : Nonhalting m0334.source.tape := m0334.repeats (by decide +kernel)
def m0335 : Meeting := ⟨⟨#[false,false,false,true],⟨3,0⟩,#[false,false,true,false]⟩,⟨#[false,false,false,true],⟨3,0⟩,#[false,false,true,false]⟩,⟨#[true,true,true,false],⟨1,0⟩,#[false,true,true,true]⟩,⟨#[true,true,true,false],⟨1,0⟩,#[false,true,true,true]⟩,5,2,(-3 : Int),(-1 : Int),(0 : Int)⟩
theorem checked0335 : Nonhalting m0335.source.tape := m0335.repeats (by decide +kernel)
end Rule110.GeneratedFrontier.Size11.Part020
