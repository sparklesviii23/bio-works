import RNA.Structure
import Mathlib.Data.Finset.Card
namespace RNA.Balanced

/-- At positive target score, a distinct compatible fold of at least that
    score contains a distinct compatible subfold of exactly that score. -/
theorem equal_score_subfold {n : Nat} {w : Sequence n} {T S : SecondaryStructure n}
    (hp : 0 < pairCount T) (hle : pairCount T ≤ pairCount S) (hne : S ≠ T)
    (compatible : StructureCompatible w S) :
    ∃ R : SecondaryStructure n, R.arcs ⊆ S.arcs ∧ StructureCompatible w R ∧
      pairCount R = pairCount T ∧ R ≠ T := by
  classical
  have nsub : ¬ S.arcs ⊆ T.arcs := fun h =>
    hne (SecondaryStructure.ext (Finset.eq_of_subset_of_card_le h hle))
  obtain ⟨a, ha, outside⟩ := Finset.not_subset.mp nsub
  have inside : ({a} : Finset (Arc n)) ⊆ S.arcs := Finset.singleton_subset_iff.mpr ha
  have lower : ({a} : Finset (Arc n)).card ≤ pairCount T := by
    simp only [Finset.card_singleton]
    omega
  obtain ⟨s, has, sub, card⟩ := Finset.exists_subsuperset_card_eq inside lower hle
  let R : SecondaryStructure n := {
    arcs := s
    isPartialMatching := fun {_} hx {_} hy => S.isPartialMatching (sub hx) (sub hy)
    isNoncrossing := fun {_} hx {_} hy => S.isNoncrossing (sub hx) (sub hy) }
  refine ⟨R, sub, fun a' h' => compatible a' (sub h'), card, ?_⟩
  have hr : a ∈ R.arcs := has (Finset.mem_singleton_self a)
  exact fun eq => outside (eq ▸ hr)

#print axioms equal_score_subfold
end RNA.Balanced
