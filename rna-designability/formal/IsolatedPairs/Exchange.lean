import IsolatedPairs.PositiveCheck
open RNA IsolatedPositive
namespace Exchange
variable {n : Nat}

def survivors (T X : SecondaryStructure n) : Finset (Arc n) :=
  T.arcs.filter fun a => ∀ b ∈ X.arcs, apart a b = true

def neighbors (T X : SecondaryStructure n) := T.arcs \ survivors T X

private theorem survivor_mem {T X : SecondaryStructure n} {a : Arc n}
    (h : a ∈ survivors T X) : a ∈ T.arcs ∧ ∀ b ∈ X.arcs, apart a b = true :=
  Finset.mem_filter.mp h

def replace (T X : SecondaryStructure n) : SecondaryStructure n where
  arcs := survivors T X ∪ X.arcs
  isPartialMatching := by
    intro a ha b hb share
    rcases Finset.mem_union.mp ha with h | h <;> rcases Finset.mem_union.mp hb with g | g
    · exact T.isPartialMatching (survivor_mem h).1 (survivor_mem g).1 share
    · exact False.elim ((apart_safe ((survivor_mem h).2 _ g)).1 share)
    · exact False.elim ((apart_safe ((survivor_mem g).2 _ h)).1 (Arc.shareEndpoint_symm.mp share))
    · exact X.isPartialMatching h g share
  isNoncrossing := by
    intro a ha b hb cross
    rcases Finset.mem_union.mp ha with h | h <;> rcases Finset.mem_union.mp hb with g | g
    · exact T.isNoncrossing (survivor_mem h).1 (survivor_mem g).1 cross
    · exact (apart_safe ((survivor_mem h).2 _ g)).2 cross
    · exact (apart_safe ((survivor_mem g).2 _ h)).2 (Arc.crosses_symm.mp cross)
    · exact X.isNoncrossing h g cross

theorem count_replace (T X : SecondaryStructure n) :
    pairCount (replace T X) + (neighbors T X).card = pairCount T + pairCount X := by
  have dis : Disjoint (survivors T X) X.arcs := Finset.disjoint_left.mpr fun a h g =>
    (apart_safe ((survivor_mem h).2 a g)).1 (Arc.shareEndpoint_self a)
  have incl : survivors T X ⊆ T.arcs := fun _ h => (survivor_mem h).1
  have sizes := Finset.card_sdiff_add_card_eq_card incl
  change (survivors T X ∪ X.arcs).card + (T.arcs \ survivors T X).card = T.arcs.card + X.arcs.card
  rw [Finset.card_union_of_disjoint dis]
  omega

def newPart (T R : SecondaryStructure n) : SecondaryStructure n where
  arcs := R.arcs \ T.arcs
  isPartialMatching := by
    intro a h b g
    exact R.isPartialMatching (Finset.mem_sdiff.mp h).1 (Finset.mem_sdiff.mp g).1
  isNoncrossing := by
    intro a h b g
    exact R.isNoncrossing (Finset.mem_sdiff.mp h).1 (Finset.mem_sdiff.mp g).1

def StrictHall (w : Sequence n) (T : SecondaryStructure n) : Prop :=
  ∀ X : SecondaryStructure n, X.arcs.Nonempty → Disjoint X.arcs T.arcs →
    StructureCompatible w X → pairCount X < (neighbors T X).card

theorem strictHall_iff (w : Sequence n) (T : SecondaryStructure n) :
    UniqueDesigns w T ↔ StructureCompatible w T ∧ StrictHall w T := by
  constructor
  · intro d
    refine ⟨d.1, ?_⟩
    intro X used dis fits
    obtain ⟨a,ha⟩ := used
    have diff : replace T X ≠ T := by
      intro eq
      have h : a ∈ (replace T X).arcs := Finset.mem_union_right _ ha
      rw [eq] at h
      exact Finset.disjoint_left.mp dis ha h
    have compatible : StructureCompatible w (replace T X) := by
      intro b hb
      rcases Finset.mem_union.mp hb with h | h
      · exact d.1 _ (survivor_mem h).1
      · exact fits _ h
    have bound := d.2 _ compatible diff
    have count := count_replace T X
    omega
  · rintro ⟨fits,hall⟩
    refine ⟨fits, ?_⟩
    intro R compatible diff
    by_cases incl : R.arcs ⊆ T.arcs
    · change R.arcs.card < T.arcs.card
      exact Finset.card_lt_card (Finset.ssubset_iff_subset_ne.mpr ⟨incl, fun eq => diff (SecondaryStructure.ext eq)⟩)
    · obtain ⟨a,ha,absent⟩ := Finset.not_subset.mp incl
      let X := newPart T R
      have readX {b : Arc n} (h : b ∈ X.arcs) : b ∈ R.arcs ∧ b ∉ T.arcs := Finset.mem_sdiff.mp h
      have small := hall X ⟨a, Finset.mem_sdiff.mpr ⟨ha,absent⟩⟩
        (Finset.disjoint_left.mpr fun _ h g => (readX h).2 g)
        (fun _ h => compatible _ (readX h).1)
      have covered : R.arcs ⊆ (replace T X).arcs := by
        intro b hb
        by_cases ht : b ∈ T.arcs
        · apply Finset.mem_union_left
          apply Finset.mem_filter.mpr
          refine ⟨ht, fun c hc => apart_of_members hb (readX hc).1 ?_⟩
          rintro rfl
          exact (readX hc).2 ht
        · exact Finset.mem_union_right _ (Finset.mem_sdiff.mpr ⟨hb,ht⟩)
      have sizes : pairCount R ≤ pairCount (replace T X) := Finset.card_le_card covered
      have count := count_replace T X
      omega

#print axioms strictHall_iff
end Exchange
