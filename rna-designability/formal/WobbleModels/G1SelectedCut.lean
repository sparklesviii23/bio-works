import WobbleModels.G1CutReduction
import WobbleModels.G1FaceMultiplicity
namespace SixPair.NativeFaces
open RNA Contour Lateral Plane Plane.Grove Presentation

private def arm : BackbonePath.Tree :=
  .two (.two .tip .tip) (.two .tip .tip)

/-- A planting leaf need not be an endpoint of a path with side weight at most two. -/
theorem seven_requires_turn :
    BackbonePath.wt (.two arm arm) = 7 ∧ ¬ BackbonePath.Ray (.two arm arm) ∧
      BackbonePath.Inside 0 (.two arm arm) := by
  have large : 2 < BackbonePath.wt arm := by decide
  have total : BackbonePath.wt (.two arm arm) = 7 := by decide
  have noRay : ¬ BackbonePath.Ray (.two arm arm) := by intro r; cases r <;> omega
  exact ⟨total,noRay,(BackbonePath.backbone_nine _ (by omega)).resolve_left noRay⟩

/-- The selected backbone may start at a different leaf. Allow the renderer
to choose its own cut after reading the planted tree. -/
theorem nine_of_selected_cut
    (color : ∀ n (T : SecondaryStructure n) (a : PairedNode T) (v : Visits T none 0 n)
      (t : Grove (PairedOrRootNode T) Nat), Cut none v.plane (some a) t →
      {some a} + t.vertices = (Finset.univ : Finset (PairedOrRootNode T)).val →
      degree (t.marks (some a)) (some a) = 1 →
      (∀ p, degree (t.marks (some a)) p ≤ 4) →
      (∀ p q, (∃ i, Mark.dot p i ∈ t.marks (some a)) → 3 ≤ degree (t.marks (some a)) q →
        p ≠ q ∧ ¬ neighbors (t.marks (some a)) p q) →
      (Finset.univ.filter (fun p => 3 ≤ degree (t.marks (some a)) p)).card ≤ 9 →
      ∃ (q : PairedOrRootNode T) (u : Grove (PairedOrRootNode T) Nat),
        Cut (some a) t q u ∧ Nonempty (ColoredBoundary (p := q) u)) :
    ∀ n (T : SecondaryStructure n), G1 T → branchCount T ≤ 9 → AllCDesign T := by
  apply nine_of_presentations
  intro n T ok nine any
  obtain ⟨a,v,t,leaf,c,_,degrees,dots⟩ := leaf_cut T any
  have m := c.preserves.2
  obtain ⟨q,u,recut,⟨col⟩⟩ := color n T a v t c (cut_universe v c)
    ((degrees _).trans leaf) (fun p => (degrees p).symm ▸ ok.1 p) (by
      intro p q hd hb
      have g := ok.2 p q ((dots p).mp hd) ((degrees q) ▸ hb)
      exact ⟨g.1,fun h => g.2 ((port_iff v p q).mp (m.symm ▸ h))⟩)
    (by simpa only [degrees,branchCount] using nine)
  exact present_of_cut v (c.trans recut) (Nat.zero_lt_of_lt a.val.right.isLt) col

#print axioms seven_requires_turn
#print axioms nine_of_selected_cut
end SixPair.NativeFaces
