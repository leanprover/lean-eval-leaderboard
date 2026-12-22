import TauCeti.LowDimTopology.DehnSurgery.NontrivialKnot

namespace ProblemGabaiPropertyR

open Metric
open scoped ContDiff Manifold

-- ANCHOR: gabai_property_r__gabai_property_r
theorem gabai_property_r (K : TauCeti.SmoothCircleEmbedding (𝓡 3) (sphere (0 : EuclideanSpace ℝ (Fin 4)) 1))
    (hK : ¬ TauCeti.SmoothEmbedding.SmoothAmbientIsotopic K TauCeti.unknot) :
    TauCeti.HasPropertyR
      (TauCeti.isZero_reducedSingularHomologyFunctor_one_sphere_euclideanSpace_fin_four
        (ModuleCat.of ℤ ℤ))
      (TauCeti.isZero_reducedSingularHomologyFunctor_two_sphere_euclideanSpace_fin_four
        (ModuleCat.of ℤ ℤ))
      K := by
  sorry
-- ANCHOR_END: gabai_property_r__gabai_property_r

end ProblemGabaiPropertyR
