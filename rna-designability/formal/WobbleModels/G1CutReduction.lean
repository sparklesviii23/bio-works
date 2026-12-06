import WobbleModels.G1CutTransport
import WobbleModels.G1CutIncidence
import WobbleModels.G1Presentation
namespace SixPair.NativeFaces
open RNA Contour Lateral Plane Plane.Grove Presentation CircularSymmetry
variable {n : Nat} {T : SecondaryStructure n}

/-- Remaining coloring obligation on the extracted plane boundary. Its site-pair
test uses original site labels, so it is insensitive to the choice of cut. -/
structure ColoredBoundary {p : PairedOrRootNode T} (t : Grove (PairedOrRootNode T) Nat) where
  path : BackboneGuard.PathHeight
  spine : Spine path 0
  uniqueSide : OnePerSign spine
  protectedSides : ProtectedSides spine
  distinct : LocallyDistinct spine.fold.target (letters spine.word)
  size : spine.word.length = n
  ports : ∀ i j : Fin n,
    PositionPartner (size ▸ spine.fold.target : SecondaryStructure n) i j ↔
      ∃ x y f g, t.trace[i.val]? = some x ∧ t.trace[j.val]? = some y ∧
        Mark.port f x g y ∈ t.marks p

private theorem eq_of_partners (A B : SecondaryStructure n)
    (same : ∀ i j, PositionPartner A i j ↔ PositionPartner B i j) : A = B := by
  have recover (S : SecondaryStructure n) (a : Arc n) :
      a ∈ S.arcs ↔ PositionPartner S a.left a.right := by
    constructor
    · exact fun h => ⟨a,h,Or.inl ⟨rfl,rfl⟩⟩
    · rintro ⟨b,hb,⟨l,r⟩ | ⟨l,r⟩⟩
      · exact (Arc.ext l r).symm ▸ hb
      · have bad := b.ordered
        rw [← l,← r] at bad
        exact (lt_asymm a.ordered bad).elim
  apply SecondaryStructure.ext
  ext a
  exact (recover A a).trans ((same _ _).trans (recover B a).symm)

theorem present_of_cut {p : PairedOrRootNode T} {t : Grove (PairedOrRootNode T) Nat}
    (v : Visits T none 0 n) (c : Cut none v.plane p t) (pos : 0 < n)
    (col : ColoredBoundary (p := p) t) : Nonempty (Presented T) := by
  obtain ⟨S,k,z,idSite,test⟩ := realized_cut v c pos
  have eq := eq_of_partners S (col.size ▸ col.spine.fold.target)
    (fun i j => (test i j).trans (col.ports i j).symm)
  exact ⟨⟨col.path,col.spine,col.uniqueSide,col.protectedSides,col.distinct,col.size,
    Or.inr ⟨k,z,eq ▸ idSite⟩⟩⟩

/-- It suffices to color the marked contour at a degree-one root. The marked
degree, adjacency, dot and branch constraints use the original face identities. -/
theorem nine_of_leaf_colorings
    (color : ∀ n (T : SecondaryStructure n) (a : PairedNode T) (v : Visits T none 0 n)
      (t : Grove (PairedOrRootNode T) Nat), Cut none v.plane (some a) t →
      degree (t.marks (some a)) (some a) = 1 →
      (∀ p, degree (t.marks (some a)) p ≤ 4) →
      (∀ p q, (∃ i, Mark.dot p i ∈ t.marks (some a)) → 3 ≤ degree (t.marks (some a)) q →
        p ≠ q ∧ ¬ neighbors (t.marks (some a)) p q) →
      (Finset.univ.filter (fun p => 3 ≤ degree (t.marks (some a)) p)).card ≤ 9 →
      Nonempty (ColoredBoundary (p := some a) t)) :
    ∀ n (T : SecondaryStructure n), G1 T → branchCount T ≤ 9 → AllCDesign T := by
  apply nine_of_presentations
  intro n T ok nine any
  obtain ⟨a,v,t,leaf,c,_,degrees,dots⟩ := leaf_cut T any
  have marksEq := c.preserves.2
  obtain ⟨col⟩ := color n T a v t c ((degrees _).trans leaf)
    (fun p => (degrees p).symm ▸ ok.1 p) (by
      intro p q hd hb
      have g := ok.2 p q ((dots p).mp hd) ((degrees q) ▸ hb)
      exact ⟨g.1,fun h => g.2 ((port_iff v p q).mp (marksEq.symm ▸ h))⟩)
    (by simpa only [degrees,branchCount] using nine)
  exact present_of_cut v c (Nat.zero_lt_of_lt a.val.right.isLt) col

#print axioms present_of_cut
#print axioms nine_of_leaf_colorings
end SixPair.NativeFaces
