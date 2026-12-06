import Rule110.GeneratedSeparated.Prefix11
import Rule110.GeneratedSeparated.Size11

namespace Rule110.GeneratedSeparated.Complete11

/-- The actual size-11 description (10000100, 0, 01) never halts. -/
theorem nonhalting : Nonhalting Prefix11.machine.tape :=
  Prefix11.fromEntry Size11.entry_nonhalting

#print axioms nonhalting
end Rule110.GeneratedSeparated.Complete11
