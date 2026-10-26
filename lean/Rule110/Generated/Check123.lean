import Rule110.Generated.Data
set_option maxRecDepth 1000000
set_option maxHeartbeats 0
namespace Rule110.Generated
theorem page123_ok : pageCheck graph 123 = true := by decide +kernel
end Rule110.Generated
