import WobbleModels.UnweightedKernel
namespace SixPair.GapRestriction
open RNA WeightedGap
variable {n m : Nat}

/-- Every restored arc is internal to one gap of the ordered retained sites. -/
def Internal (f : Fin n ↪o Fin m) (B : SecondaryStructure m) : Prop :=
  ∀ b ∈ B.arcs, ∀ i, f i < b.left ∨ b.right < f i

private theorem compatible {f : Fin n ↪o Fin m} {B : SecondaryStructure m}
    (h : Internal f B) (a : Arc n) {b : Arc m} (hb : b ∈ B.arcs) :
    ¬ (arcMap f a).ShareEndpoint b ∧ ¬ (arcMap f a).Crosses b := by
  have l := h b hb a.left
  have r := h b hb a.right
  have order := b.ordered
  constructor
  · rintro ⟨p,hp,hq⟩
    simp only [Arc.Incident,mapped_left,mapped_right] at hp hq
    omega
  · simp only [Arc.Crosses,mapped_left,mapped_right]
    omega

private theorem separate {f : Fin n ↪o Fin m} {B : SecondaryStructure m}
    (h : Internal f B) (a : Arc n) : arcMap f a ∉ B.arcs := by
  intro ha
  exact (compatible h a ha).1 (Arc.shareEndpoint_self _)

def restore (f : Fin n ↪o Fin m) (B : SecondaryStructure m) (h : Internal f B)
    (S : SecondaryStructure n) : SecondaryStructure m where
  arcs := (transport f S).arcs ∪ B.arcs
  isPartialMatching := by
    intro a ha b hb hit
    rcases Finset.mem_union.mp ha with ha|ha <;> rcases Finset.mem_union.mp hb with hb|hb
    · exact (transport f S).isPartialMatching ha hb hit
    · obtain ⟨x,_,rfl⟩ := Finset.mem_map.mp ha
      exact False.elim ((compatible h x hb).1 hit)
    · obtain ⟨x,_,rfl⟩ := Finset.mem_map.mp hb
      exact False.elim ((compatible h x ha).1 (Arc.shareEndpoint_symm.mp hit))
    · exact B.isPartialMatching ha hb hit
  isNoncrossing := by
    intro a ha b hb hit
    rcases Finset.mem_union.mp ha with ha|ha <;> rcases Finset.mem_union.mp hb with hb|hb
    · exact (transport f S).isNoncrossing ha hb hit
    · obtain ⟨x,_,rfl⟩ := Finset.mem_map.mp ha
      exact (compatible h x hb).2 hit
    · obtain ⟨x,_,rfl⟩ := Finset.mem_map.mp hb
      exact (compatible h x ha).2 (Arc.crosses_symm.mp hit)
    · exact B.isNoncrossing ha hb hit

variable (f : Fin n ↪o Fin m) (B : SecondaryStructure m) (h : Internal f B)
include h

theorem restore_injective : Function.Injective (restore f B h) := by
  intro R T eq
  apply SecondaryStructure.ext
  ext a
  have test := congrArg (fun S : SecondaryStructure m => arcMap f a ∈ S.arcs) eq
  have mem (S : SecondaryStructure n) : arcMap f a ∈ (restore f B h S).arcs ↔ a ∈ S.arcs := by
    change arcMap f a ∈ (transport f S).arcs ∪ B.arcs ↔ _
    rw [Finset.mem_union, target_mem]
    simp only [separate h a,or_false]
  exact (mem R).symm.trans ((Iff.of_eq test).trans (mem T))

private theorem disjoint (S : SecondaryStructure n) : Disjoint (transport f S).arcs B.arcs := by
  apply Finset.disjoint_left.mpr
  intro a ha
  obtain ⟨x,_,rfl⟩ := Finset.mem_map.mp ha
  exact separate h x

theorem restore_legal (w : Sequence m) (S : SecondaryStructure n) :
    legal w (restore f B h S) ↔ legal (fun i => w (f i)) S ∧ legal w B := by
  rw [← (transport_word f S (fun i => w (f i)) w (fun _ => rfl)).1]
  constructor
  · intro l
    exact ⟨fun a ha => l a (Finset.mem_union_left _ ha),fun a ha => l a (Finset.mem_union_right _ ha)⟩
  · rintro ⟨left,right⟩ a ha
    exact (Finset.mem_union.mp ha).elim (left a) (right a)

theorem restore_score (w : Sequence m) (S : SecondaryStructure n) :
    score w (restore f B h S) = score (fun i => w (f i)) S + score w B := by
  rw [← (transport_word f S (fun i => w (f i)) w (fun _ => rfl)).2]
  exact Finset.sum_union (disjoint f B h S)

theorem restore_card (S : SecondaryStructure n) :
    (restore f B h S).arcs.card = S.arcs.card+B.arcs.card := by
  rw [show (restore f B h S).arcs=(transport f S).arcs ∪ B.arcs from rfl,
    Finset.card_union_of_disjoint (disjoint f B h S)]
  simp [transport]

theorem restrict_weighted {w : Sequence m} {T : SecondaryStructure n}
    (d : WeightedGap.Designs w (restore f B h T)) : WeightedGap.Designs (fun i => w (f i)) T := by
  obtain ⟨ltar,lb⟩ := (restore_legal f B h w T).mp d.1
  refine ⟨ltar,?_⟩
  intro R lr ne
  have strict := d.2 _ ((restore_legal f B h w R).mpr ⟨lr,lb⟩)
    (fun eq => ne (restore_injective f B h eq))
  simpa only [restore_score,add_lt_add_iff_right] using strict

theorem restrict_unweighted {w : Sequence m} {T : SecondaryStructure n}
    (d : SixPair.Designs w (restore f B h T)) : SixPair.Designs (fun i => w (f i)) T := by
  obtain ⟨ltar,lb⟩ := (restore_legal f B h w T).mp d.1
  refine ⟨ltar,?_⟩
  intro R lr ne
  have strict := d.2 _ ((restore_legal f B h w R).mpr ⟨lr,lb⟩)
    (fun eq => ne (restore_injective f B h eq))
  simpa only [restore_card,add_lt_add_iff_right] using strict

#print axioms restrict_weighted
#print axioms restrict_unweighted
end SixPair.GapRestriction
