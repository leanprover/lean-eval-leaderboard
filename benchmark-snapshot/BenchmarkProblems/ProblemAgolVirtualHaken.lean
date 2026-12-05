import TauCeti.Geometry.Manifold.Riemannian.Hyperbolic.VirtualHaken

namespace ProblemAgolVirtualHaken

open scoped ContDiff Manifold

-- ANCHOR: agol_virtual_haken__agol_virtual_haken
theorem agol_virtual_haken (M : Type) [MetricSpace M] [ChartedSpace (EuclideanSpace ℝ (Fin 3)) M]
    [IsManifold (𝓡 3) ∞ M] [CompactSpace M] [ConnectedSpace M]
    (hM : TauCeti.IsHyperbolic (I := 𝓡 3) (M := M)) :
    TauCeti.IsVirtuallyHaken M := by
  sorry
-- ANCHOR_END: agol_virtual_haken__agol_virtual_haken

end ProblemAgolVirtualHaken
