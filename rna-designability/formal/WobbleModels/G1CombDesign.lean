import WobbleModels.G1SideOccurrences
namespace SixPair.Lateral
open RNA Contour BackboneGuard
variable {up : Bool}

private theorem present {xs : List Site} (m : At xs k j t) : t ∈ xs := by
  obtain ⟨i,_,rfl⟩ := m; exact List.get_mem _ _

private theorem edge_gc {p : PathHeight} {flat back : Bool}
    (m : At ((Region.edge e flat back).word p) k j t) (gc : t.base = .G ∨ t.base = .C) :
    flat = true ∧ t.coord = 2*e+1 := by
  cases back <;> cases flat <;> obtain ⟨_,rfl⟩ := at_one.mp m <;>
    simp_all [atom,go,Nucleotide.comp]

/-- Every path-side G has a partner within the same physical occurrence
in every normal rival. This discharges the closure hypothesis of the
lateral induction using only the two row guards and one vacancy per sign. -/
theorem internal_visit {p : PathHeight} (s : Spine p 0) (unique : OnePerSign s)
    {R : SecondaryStructure s.word.length} (nr : Normal (letters s.word) R)
    {v k : Nat} {body : Side} (m : (k,Region.side v up body) ∈ inventory s) :
    Internal ((Region.side v up body).word p) k R := by
  intro j t pos g
  obtain ⟨i,ji,ti⟩ := in_word m pos
  have iv : i.val = j := by simpa using ji
  clear ji
  subst j
  have gi : letters s.word i = .G := (congrArg Site.base ti).trans g
  have paired : R.positionPaired i := by
    by_contra hf
    have H := nr.2 i hf
    rw [gi] at H
    contradiction
  obtain ⟨y,partner⟩ := (positionPaired_iff_exists_partner _ _).mp paired
  obtain ⟨cy,eq⟩ := partner_color_height s.fold.normal s.fold.dots nr gi partner
  have hi := s.trace.physical i
  have hy := s.trace.physical y
  have sameLevel : (s.word.get y).level = t.level := by rw [← ti]; omega
  refine ⟨y,s.word.get y,⟨i,y,rfl,rfl,partner⟩,?_,cy,sameLevel⟩
  have outer := itinerary_valid s _ (number_source m)
  change v ≤ p.length ∧ Guarded p v at outer
  have inside : s.word.get i ∈ (Side.wrap .axial body).render up (2*v) (vertex p v) :=
    ti ▸ present pos
  have ⟨gx,beyond⟩ := attachment_strict _ _ _ _ _ inside (Or.inl gi)
  obtain ⟨kk,slot,occ,sy⟩ := at_inventory s y
  have valid := itinerary_valid s _ (number_source occ)
  cases slot with
  | dot u =>
    obtain ⟨_,tag⟩ := at_one.mp sy
    have gy := (congrArg Site.coord tag).symm
    have same := (rendered_geometry s s.fold.normal s.fold.dots).2 R nr partner gx gy outer.2 valid
    subst u
    have level : (s.word.get y).level = vertex p v := (congrArg Site.level tag).symm
    exfalso
    cases up <;> simp_all <;> omega
  | edge e flat back =>
    obtain ⟨rfl,loc⟩ := edge_gc sy (Or.inr cy)
    obtain ⟨z,zpos,_,forced⟩ := odd_partner s (valid.2 rfl) y loc
    have zi := positionPartner_unique (forced R nr) (positionPartner_symm partner)
    subst z
    omega
  | side u sign other =>
    obtain ⟨rfl,rfl⟩ := same_attachment_key s nr i y partner gi outer.2 valid.1 inside (present sy)
    obtain ⟨rfl,rfl⟩ := unique _ _ _ _ _ _ m occ
    exact sy

/-- Precisely the side syntax supplied by the decorated-tree coloring.
Dot protection is required at branch faces and their immediate children. -/
def ProtectedSides {p : PathHeight} (s : Spine p 0) : Prop :=
  ∀ k v b body, (k,Region.side v b body) ∈ inventory s →
    ∃ t : Contour.DTree, DTree.protectedFaces t ∧ Realizes b .axial t body

theorem rendered_agreement {p : PathHeight} (s : Spine p 0)
    (unique : OnePerSign s) (sides : ProtectedSides s) {R : SecondaryStructure s.word.length}
    (nr : Normal (letters s.word) R) (i j : Fin s.word.length)
    (g : letters s.word i = .G) (pair : PositionPartner R i j) :
    PositionPartner s.fold.target i j := by
  obtain ⟨k,slot,m,pos⟩ := at_inventory s i
  have valid := itinerary_valid s _ (number_source m)
  cases slot with
  | dot v =>
    obtain ⟨_,tag⟩ := at_one.mp pos
    have c := congrArg Site.base tag
    change (s.word.get i).base = .G at g
    exact (by cases c.trans g : False).elim
  | edge e flat back =>
    obtain ⟨rfl,loc⟩ := edge_gc pos (Or.inl g)
    obtain ⟨z,_,p0,lock⟩ := odd_partner s (valid.2 rfl) i loc
    exact positionPartner_unique (lock _ nr) pair ▸ p0
  | side v b body =>
    obtain ⟨t,clean,r⟩ := sides _ _ _ _ m
    obtain ⟨cs,ok⟩ := pack_attachment r clean (2*v) (vertex p v)
    exact partner_of_joined (packed_consensus ok (internal_visit s unique nr m)
      (internal_visit s unique s.fold.normal m) pos g ⟨i,j,rfl,rfl,pair⟩)

theorem rendered_avoids_dots {p : PathHeight} (s : Spine p 0)
    (unique : OnePerSign s) (sides : ProtectedSides s) {R : SecondaryStructure s.word.length}
    (nr : Normal (letters s.word) R) (i : Fin s.word.length) (dot : ¬ s.fold.target.positionPaired i) :
    ¬ R.positionPaired i := by
  intro used
  obtain ⟨j,pair⟩ := (positionPaired_iff_exists_partner _ _).mp used
  have ci := s.fold.dots i dot
  have g : letters s.word j = .G := by
    obtain ⟨a,ha,⟨rfl,rfl⟩ | ⟨rfl,rfl⟩⟩ := pair
    · have h := nr.1 _ ha
      unfold WeightedGap.edge at h
      rw [ci] at h
      revert h; cases letters s.word a.right <;> decide
    · have h := nr.1 _ ha
      unfold WeightedGap.edge at h
      rw [ci] at h
      revert h; cases letters s.word a.left <;> decide
  exact dot (positionPartner_positionPaired_right
    (rendered_agreement s unique sides nr j i g (positionPartner_symm pair)))

theorem rendered_design {p : PathHeight} (s : Spine p 0) (unique : OnePerSign s)
    (sides : ProtectedSides s) (loc : LocallyDistinct s.fold.target (letters s.word)) :
    SixPair.Designs (letters s.word) s.fold.target ∧
      WeightedGap.Designs (letters s.word) s.fold.target :=
  of_partner_consensus s.fold.normal s.fold.dots loc
    (fun _ nr i j g pair => rendered_agreement s unique sides nr i j g pair)

#print axioms internal_visit
#print axioms rendered_avoids_dots
#print axioms rendered_design
end SixPair.Lateral
