import WobbleModels.G1SideCandidates
import WobbleModels.G1PackSide
namespace SixPair.Lateral
open RNA Contour BackboneGuard StackPotential
variable {up : Bool}

theorem internal_whole {xs : List Site} (trace : Trace h xs q)
    (fold : Fold (letters xs)) {R : SecondaryStructure xs.length} (nr : Normal (letters xs) R) :
    Internal xs 0 R := by
  rintro j s ⟨i,ji,rfl⟩ g
  have paired : R.positionPaired i := by
    by_contra hf
    have := nr.2 i hf
    change light (xs.get i).base = 0 at this
    rw [g] at this; contradiction
  obtain ⟨k,p⟩ := (positionPaired_iff_exists_partner R i).mp paired
  obtain ⟨c,eq⟩ := partner_color_height fold.normal fold.dots nr (i := i) g p
  refine ⟨k,xs.get k,⟨i,k,by simpa using ji,rfl,p⟩,⟨k,by simp,rfl⟩,c,?_⟩
  have hi := trace.physical i
  have hk := trace.physical k
  omega

theorem partner_of_joined {R : SecondaryStructure n} {i j : Fin n} (p : Joined R i.val j.val) :
    PositionPartner R i j := by
  obtain ⟨x,y,hx,hy,h⟩ := p
  exact Fin.ext hx ▸ Fin.ext hy ▸ h

theorem of_partner_consensus {w : Sequence n} (nt : Normal w T)
    (dots : ∀ i, ¬ T.positionPaired i → w i = .C)
    (loc : LocallyDistinct T w)
    (agree : ∀ R : SecondaryStructure n, Normal w R → ∀ i j, w i = .G →
      PositionPartner R i j → PositionPartner T i j) :
    SixPair.Designs w T ∧ WeightedGap.Designs w T := by
  have des : SixPair.Designs w T := by
    apply designs_of_G_filter nt dots loc (fun a => T.positionPaired a.left ∧ T.positionPaired a.right)
    · intro R nr a ha g
      have p : PositionPartner R a.left a.right := ⟨a,ha,Or.inl ⟨rfl,rfl⟩⟩
      have t : PositionPartner T a.left a.right := by
        rcases g with g | g
        · exact agree R nr _ _ g p
        · exact positionPartner_symm (agree R nr _ _ g (positionPartner_symm p))
      exact ⟨positionPartner_positionPaired_left t,positionPartner_positionPaired_right t⟩
    · exact fun _ h => h
  exact ⟨des,(normal_models nt).mp des⟩

/-- On an entire standalone axial attachment all competitive G partners
are their canonical target partners, independently of local distinctness. -/
theorem standalone_agreement {t : Contour.DTree} {s : Side} (r : Realizes up p t s)
    (clear : DTree.protectedFaces t) (x : Nat) (h : Int) :
    let side := Side.wrap .axial s
    let xs := side.render up x h
    let fold := side.fold up x h
    ∀ R : SecondaryStructure xs.length, Normal (letters xs) R → ∀ i j,
      letters xs i = .G → PositionPartner R i j → PositionPartner fold.target i j := by
  dsimp only
  intro R nr i j g pair
  obtain ⟨cs,ok⟩ := pack_attachment r clear x h
  let f := (Side.wrap .axial s).fold up x h
  have tr := (Side.wrap .axial s).trace up x h
  apply partner_of_joined
  exact packed_consensus (o := 0) ok (internal_whole tr f nr) (internal_whole tr f f.normal)
    ⟨i,by simp,rfl⟩ g ⟨i,j,rfl,rfl,pair⟩

#print axioms standalone_agreement
end SixPair.Lateral
