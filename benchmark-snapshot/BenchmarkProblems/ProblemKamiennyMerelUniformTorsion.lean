import Mathlib

namespace ProblemKamiennyMerelUniformTorsion

-- ANCHOR: kamienny_merel_uniform_torsion__kamienny_merel_uniform_torsion
theorem kamienny_merel_uniform_torsion {d : ℕ} (hd : 1 ≤ d) :
    ∃ B : ℕ,
      ∀ (K : Type) [Field K] [DecidableEq K] [NumberField K],
        Module.finrank ℚ K ≤ d →
        ∀ (E : WeierstrassCurve K) [E.IsElliptic],
          Finite {P : E.toAffine.Point // IsOfFinAddOrder P} ∧
          Nat.card {P : E.toAffine.Point // IsOfFinAddOrder P} ≤ B := by
  sorry
-- ANCHOR_END: kamienny_merel_uniform_torsion__kamienny_merel_uniform_torsion

end ProblemKamiennyMerelUniformTorsion
