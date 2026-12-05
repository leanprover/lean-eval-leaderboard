import TauCeti.LowDimTopology.DehnSurgery.NontrivialKnot

namespace ProblemKronheimerMrowkaPropertyP

open Metric
open scoped ContDiff Manifold

-- ANCHOR: kronheimer_mrowka_property_p__kronheimer_mrowka_property_p
theorem kronheimer_mrowka_property_p (K : TauCeti.SmoothCircleEmbedding (𝓡 3) (sphere (0 : EuclideanSpace ℝ (Fin 4)) 1))
    (hK : ¬ TauCeti.SmoothEmbedding.SmoothAmbientIsotopic K TauCeti.unknot) :
    TauCeti.HasPropertyP K := by
  sorry
-- ANCHOR_END: kronheimer_mrowka_property_p__kronheimer_mrowka_property_p

end ProblemKronheimerMrowkaPropertyP
