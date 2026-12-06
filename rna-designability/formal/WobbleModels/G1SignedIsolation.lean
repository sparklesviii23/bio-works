import WobbleModels.G1ContourFold
namespace SixPair.Contour
open RNA BackboneGuard

/-- All GC sites in the full signed attachment, including its WC boundary,
lie strictly past the entering step. The boundary itself is axial. -/
theorem attachment_strict (up : Bool) (x : Nat) (h : Int) (body : Side)
    (a : Site) (mem : a ∈ (Side.wrap .axial body).render up x h)
    (gc : a.base = .G ∨ a.base = .C) :
    a.coord = x ∧ (if up then h < a.level else a.level < h) := by
  refine ⟨(Side.bound _ _ _ _ _ mem).1,?_⟩
  simp only [Side.render,List.singleton_append,List.mem_append,List.mem_cons,
    List.not_mem_nil,or_false] at mem
  rcases mem with (rfl | m) | rfl
  · cases up <;> simp [atom,enter] at gc
  · have hb := (Side.bound _ _ _ _ _ m).2
    cases up <;> simp [beyond,stride,step,enter] at hb ⊢ <;> omega
  · cases up <;> simp [atom,enter,Nucleotide.comp] at gc

/-- If two GC sites in rendered signed side intervals are paired by a
competitive rival, both their face and their side sign coincide. With one
vacancy per sign at each face this determines their attachment uniquely. -/
theorem same_attachment_key {p : PathHeight} (s : Spine p 0) {R : SecondaryStructure s.word.length}
    (nr : Normal (letters s.word) R) (x y : Fin s.word.length) (partner : PositionPartner R x y)
    (g : letters s.word x = .G)
    {v u : Nat} (guard : Guarded p v) (bound : u ≤ p.length)
    {up₁ up₂ : Bool} {a b : Side}
    (mx : s.word.get x ∈ (Side.wrap .axial a).render up₁ (2*v) (vertex p v))
    (my : s.word.get y ∈ (Side.wrap .axial b).render up₂ (2*u) (vertex p u)) :
    v = u ∧ up₁ = up₂ := by
  have ⟨cy,eq⟩ := partner_color_height s.fold.normal s.fold.dots nr g partner
  have ⟨posX,levX⟩ := attachment_strict _ _ _ _ _ mx (Or.inl g)
  have ⟨posY,levY⟩ := attachment_strict _ _ _ _ _ my (Or.inr cy)
  have same := (rendered_geometry s s.fold.normal s.fold.dots).2 R nr partner posX posY guard bound
  subst u
  have hx := s.trace.physical x
  have hy := s.trace.physical y
  exact ⟨rfl,by cases up₁ <;> cases up₂ <;> simp_all <;> omega⟩

#print axioms same_attachment_key
end SixPair.Contour
