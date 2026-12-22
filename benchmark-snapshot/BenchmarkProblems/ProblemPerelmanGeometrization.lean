import TauCeti.LowDimTopology.Geometrization

namespace ProblemPerelmanGeometrization

open scoped ContDiff Manifold

-- ANCHOR: perelman_geometrization__perelman_geometrization
theorem perelman_geometrization (M : Type) [MetricSpace M] [ChartedSpace (EuclideanSpace ℝ (Fin 3)) M]
    [IsManifold (𝓡 3) ∞ M] [CompactSpace M] [ConnectedSpace M]
    [TauCeti.Orientable (𝓡 3) M] (hM : TauCeti.IsSphereBoundsBall M) :
    ∃ (n : ℕ) (T : Fin n → C(Circle × Circle, M)),
      TauCeti.IsGeometricTorusDecomposition T := by
  sorry
-- ANCHOR_END: perelman_geometrization__perelman_geometrization

end ProblemPerelmanGeometrization
