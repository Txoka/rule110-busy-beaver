import Rule110.GeneratedSeparated.Test12Prefix0
import Rule110.GeneratedSeparated.Test12case0
namespace Rule110.GeneratedSeparated.Complete12Case0

/-- The actual size-12 description (00000011, empty, 0100) never halts. -/
theorem nonhalting : Nonhalting Test12Prefix0.machine.tape :=
  Test12Prefix0.fromEntry Test12case0.entry_nonhalting

#print axioms nonhalting
end Rule110.GeneratedSeparated.Complete12Case0
