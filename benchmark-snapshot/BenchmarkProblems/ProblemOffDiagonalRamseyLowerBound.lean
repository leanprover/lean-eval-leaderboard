import Mathlib

namespace ProblemOffDiagonalRamseyLowerBound

set_option autoImplicit false

-- ANCHOR: off_diagonal_ramsey_lower_bound__off_diagonal_ramsey_lower_bound
theorem off_diagonal_ramsey_lower_bound (C p : ℝ) (hC : 1 < C)
    (hp0 : 0 < p) (hp1 : p < 1 / 2)
    (hCp : C = Real.log p / Real.log (1 - p)) :
    ∃ ε : ℝ, 0 < ε ∧ ∃ ℓ₀ : ℕ, ∀ ℓ : ℕ, ℓ₀ ≤ ℓ →
      ∀ n : ℕ, (n : ℝ) < (p ^ (-(1 / 2 : ℝ)) + ε) ^ ℓ →
        ∃ G : SimpleGraph (Fin n), G.CliqueFree ℓ ∧ Gᶜ.CliqueFree ⌈C * (ℓ : ℝ)⌉₊ := by
  sorry
-- ANCHOR_END: off_diagonal_ramsey_lower_bound__off_diagonal_ramsey_lower_bound

end ProblemOffDiagonalRamseyLowerBound
