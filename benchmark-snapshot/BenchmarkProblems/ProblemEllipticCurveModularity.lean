import Mathlib.AlgebraicGeometry.EllipticCurve.LFunction
import TauCeti.NumberTheory.ModularForms.Newforms.Coefficient

namespace ProblemEllipticCurveModularity

open UpperHalfPlane

-- ANCHOR: elliptic_curve_modularity__elliptic_curve_modularity
theorem elliptic_curve_modularity (E : WeierstrassCurve ℚ) [E.IsElliptic] :
    ∃ (N : ℕ) (_ : NeZero N) (f : HeckeRing.GL2.Newform N 2),
      f.χ = 1 ∧
      ∀ n : ℕ, (qExpansion 1 f.toCuspForm).coeff n =
        (E.LFunction n : ℂ) := by
  sorry
-- ANCHOR_END: elliptic_curve_modularity__elliptic_curve_modularity

end ProblemEllipticCurveModularity
