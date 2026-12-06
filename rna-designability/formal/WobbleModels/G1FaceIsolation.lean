import WobbleModels.G1PhysicalRows
namespace SixPair.BackboneGuard
open RNA

/-- An edge coordinate splits the entire two-row contour, including the
excursions on both visits. On either row larger coordinates are inside
the physical path arc. -/
private theorem larger_inside {p : PathHeight} (s : Rows p k n) (i : Fin k)
    (x : Fin n) (larger : 2*s.edge i+1 < s.coord x) :
    s.C i < x ∧ x < s.G i := by
  by_cases row : x.val < s.cut
  · exact ⟨s.fwd (s.first i) row ((s.atC i).symm ▸ larger),by have := s.last i; omega⟩
  · exact ⟨by have := s.first i; omega,
      s.rev (s.last i) (by omega) ((s.atG i).symm ▸ larger)⟩

private theorem smaller_outside {p : PathHeight} (s : Rows p k n) (i : Fin k)
    (x : Fin n) (smaller : s.coord x < 2*s.edge i+1) :
    x < s.C i ∨ s.G i < x := by
  by_cases row : x.val < s.cut
  · exact Or.inl (s.fwd row (s.first i) ((s.atC i).symm ▸ smaller))
  · exact Or.inr (s.rev (by omega) (s.last i) ((s.atG i).symm ▸ smaller))

theorem cannot_straddle {p : PathHeight} (s : Rows p k n) (R : SecondaryStructure n)
    (i : Fin k) (fixed : PositionPartner R (s.C i) (s.G i))
    {x y : Fin n} (left : s.coord x < 2*s.edge i+1) (right : 2*s.edge i+1 < s.coord y)
    (xy : PositionPartner R x y) : False := by
  have cg : s.C i < s.G i := by have := s.first i; have := s.last i; omega
  obtain ⟨a,ha,al,ar⟩ := positionPartner_has_ordered_arc fixed
  rw [min_eq_left cg.le] at al
  rw [max_eq_right cg.le] at ar
  have within : StrictlyInside a y := by
    change a.left < y ∧ y < a.right
    rw [al,ar]; exact larger_inside s i y right
  have stays := positionPartner_strictlyInside_of_enclosing_arc ha within (positionPartner_symm xy)
  change a.left < x ∧ x < a.right at stays
  rw [al,ar] at stays
  rcases smaller_outside s i x left with l | r <;> omega

/-- Once path GC arcs are fixed, a partner at a different vertex cannot
reach any site in a guarded face's visit. This concerns an arbitrary physical
partner and uses no letter or height assumption. -/
theorem guarded_partners_same_face {p : PathHeight} (s : Rows p k n)
    {R : SecondaryStructure n} (fixed : ∀ i, PositionPartner R (s.G i) (s.C i))
    {x y : Fin n} (xy : PositionPartner R x y)
    {v u : Nat} (gx : s.coord x = 2*v) (gy : s.coord y = 2*u)
    (gu : Guarded p v) (hu : u ≤ p.length) : v = u := by
  rcases lt_trichotomy v u with lt | eq | gt
  · obtain ⟨i,hi⟩ := s.covers v (gu.2 (by omega))
    exact (cannot_straddle s R i (positionPartner_symm (fixed i)) (by omega : s.coord x < _)
      (by omega : _ < s.coord y) xy).elim
  · exact eq
  · have step : v-1+1 = v := by omega
    obtain ⟨i,hi⟩ := s.covers (v-1) (gu.1 _ step)
    exact (cannot_straddle s R i (positionPartner_symm (fixed i)) (by omega : s.coord y < _)
      (by omega : _ < s.coord x) (positionPartner_symm xy)).elim

#print axioms guarded_partners_same_face
end SixPair.BackboneGuard
