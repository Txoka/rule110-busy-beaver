import Rule110.Generated.Data
set_option maxRecDepth 1000000
set_option maxHeartbeats 0
namespace Rule110.Generated
theorem page3_ok : pageCheck graph 3 = true := by decide +kernel
end Rule110.Generated
