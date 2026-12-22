import TauCeti.Geometry.Manifold.Riemannian.Scaling
import TauCeti.Geometry.Manifold.VectorBundle.Riemannian.Basic

namespace ProblemYamabeProblem

open scoped ContDiff Manifold

-- ANCHOR: yamabe_problem__yamabe_problem
theorem yamabe_problem {E : Type} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
    {H : Type} [TopologicalSpace H] {I : ModelWithCorners ℝ E H} [I.Boundaryless]
    {M : Type} [TopologicalSpace M] [T2Space M] [CompactSpace M] [ConnectedSpace M]
    [ChartedSpace H M] [IsManifold I ∞ M]
    (hdim : 3 ≤ Module.finrank ℝ E)
    (g : Bundle.ContMDiffRiemannianMetric I ∞ E (fun x : M ↦ TangentSpace I x)) :
    ∃ (f : M → ℝ) (hf : ContMDiff I 𝓘(ℝ) ∞ f) (hf_pos : ∀ x, 0 < f x) (c : ℝ),
      ∀ x : M, (g.rescale f hf hf_pos).scalarCurvature x = c := by
  sorry
-- ANCHOR_END: yamabe_problem__yamabe_problem

end ProblemYamabeProblem
