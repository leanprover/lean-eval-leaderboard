import TauCeti.Geometry.Manifold.Riemannian.Hyperbolic.VirtualFibering

namespace ProblemAgolVirtualFibering

open scoped ContDiff Manifold

-- ANCHOR: agol_virtual_fibering__agol_virtual_fibering
theorem agol_virtual_fibering (M : Type) [MetricSpace M] [ChartedSpace (EuclideanSpace ℝ (Fin 3)) M]
    [IsManifold (𝓡 3) ∞ M] [CompactSpace M] [ConnectedSpace M]
    (hM : TauCeti.IsHyperbolic (I := 𝓡 3) (M := M)) :
    TauCeti.IsVirtuallyFibered M := by
  sorry
-- ANCHOR_END: agol_virtual_fibering__agol_virtual_fibering

end ProblemAgolVirtualFibering
