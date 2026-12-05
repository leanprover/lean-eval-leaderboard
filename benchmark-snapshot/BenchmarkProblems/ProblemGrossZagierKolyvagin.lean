import TauCeti.AlgebraicGeometry.EllipticCurve.BirchSwinnertonDyer.Statement

namespace ProblemGrossZagierKolyvagin

-- ANCHOR: gross_zagier_kolyvagin__gross_zagier_kolyvagin
theorem gross_zagier_kolyvagin (E : WeierstrassCurve ℚ) [E.IsElliptic]
    {F : ℂ → ℂ} {U : Set ℂ}
    (hF : LSeries.IsContinuationOn ((↑) ∘ E.LFunction) F U) (h₁ : 1 ∈ U)
    (hord : analyticOrderAt F 1 ≤ 1) :
    analyticOrderAt F 1 = (Module.finrank ℤ E.toAffine.Point : ℕ∞) ∧ Finite E.sha := by
  sorry
-- ANCHOR_END: gross_zagier_kolyvagin__gross_zagier_kolyvagin

end ProblemGrossZagierKolyvagin
