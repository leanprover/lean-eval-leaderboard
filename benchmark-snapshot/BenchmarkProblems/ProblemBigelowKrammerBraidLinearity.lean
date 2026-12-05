import Mathlib.Analysis.Complex.Basic
import Mathlib.LinearAlgebra.Matrix.GeneralLinearGroup.Defs
import TauCeti.GroupTheory.SpecificGroups.Braid.Basic

namespace ProblemBigelowKrammerBraidLinearity

-- ANCHOR: bigelow_krammer_braid_linearity__bigelow_krammer_braid_linearity
theorem bigelow_krammer_braid_linearity (n : ℕ) :
    ∃ (d : ℕ) (ρ : TauCeti.BraidGroup n →* Matrix.GeneralLinearGroup (Fin d) ℂ),
      Function.Injective ρ := by
  sorry
-- ANCHOR_END: bigelow_krammer_braid_linearity__bigelow_krammer_braid_linearity

end ProblemBigelowKrammerBraidLinearity
