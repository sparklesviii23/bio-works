import WobbleModels.G1PhysicalRay
import WobbleModels.G1SelectedCut
namespace SixPair.Planted
open RNA Contour Plane Plane.Grove NativeFaces Presentation BackbonePath

theorem select_on_cut (t : Boundary T) (p : Face T)
    (inventory : {p} + t.vertices = (Finset.univ : Finset (Face T)).val)
    (leaf : degree (t.marks p) p = 1) (quartic : ∀ q, degree (t.marks p) q ≤ 4)
    (nine : (Finset.univ.filter (fun q => 3 ≤ degree (t.marks p) q)).card ≤ 9) : Reaches p t := by
  obtain ⟨x,y,a,d,rfl,v,_,choice⟩ := planted_path t p inventory leaf quartic nine
  exact physical_ray p x y a v choice

/-- The remaining renderer only sees a descending ray, with its physical starting
site order already selected. G1 dot exclusion is transported to that cut. -/
theorem nine_of_ray_colorings
    (color : ∀ n (T : SecondaryStructure n) (v : Visits T none 0 n)
      (p : Face T) (t : Boundary T), Cut none v.plane p t → HasRay t →
      {p} + t.vertices = (Finset.univ : Finset (Face T)).val →
      (∀ q, degree (t.marks p) q ≤ 4) →
      (∀ q u, (∃ i, Mark.dot q i ∈ t.marks p) → 3 ≤ degree (t.marks p) u →
        q ≠ u ∧ ¬ neighbors (t.marks p) q u) →
      Nonempty (ColoredBoundary (p := p) t)) :
    ∀ n (T : SecondaryStructure n), G1 T → branchCount T ≤ 9 → AllCDesign T := by
  apply nine_of_selected_cut
  intro n T a v t cut inv leaf quartic dots nine
  obtain ⟨q,u,recut,ray⟩ := select_on_cut t (some a) inv leaf quartic nine
  have full := cut.trans recut
  exact ⟨q,u,recut,color n T v q u full ray (cut_universe v full)
    (recut.preserves.2 ▸ quartic) (recut.preserves.2 ▸ dots)⟩

#print axioms select_on_cut
#print axioms nine_of_ray_colorings
end SixPair.Planted
