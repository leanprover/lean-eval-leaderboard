import Mathlib

namespace ProblemNovikovAdianBurnsideOdd

-- ANCHOR: novikov_adian_burnside_odd__novikov_adian_burnside_odd
theorem novikov_adian_burnside_odd {m n : ℕ} (hm : 2 ≤ m) (hodd : Odd n) (hn : 665 ≤ n) :
    ∃ (G : Type) (_ : Group G),
      Infinite G ∧
      (∃ g : Fin m → G, Subgroup.closure (Set.range g) = ⊤) ∧
      ∀ x : G, x ^ n = 1 := by
  sorry
-- ANCHOR_END: novikov_adian_burnside_odd__novikov_adian_burnside_odd

end ProblemNovikovAdianBurnsideOdd
