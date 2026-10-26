import Rule110.Machine
namespace Rule110

theorem admissible_size_at_least_two (m : Machine) (hm : m.Valid) : 2≤m.size := by
  have hl : 0<m.left.length := hm.1
  have hr : 0<m.right.length := hm.2
  unfold Machine.size
  omega

theorem empty_sizes_upper (n : Nat) (hn : n<2) : UpperBound n 0 := by
  intro m hm hs t ht
  have h := admissible_size_at_least_two m hm
  omega
end Rule110
