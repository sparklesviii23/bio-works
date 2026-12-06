import BalancedDesign.Exchange
import Mathlib.Data.Finset.Max
namespace RNA.IsolatedPairs
open Finset
variable {n : Nat}

def IsMinimalExchange (T R : SecondaryStructure n) : Prop :=
  IsExchange T R ∧ ∀ Q, Q.arcs ⊂ R.arcs → ¬ IsExchange T Q

noncomputable def minimalFamily (T : SecondaryStructure n) : Finset (SecondaryStructure n) := by
  classical
  exact univ.filter (IsMinimalExchange T)

theorem contains_minimal_exchange {T R : SecondaryStructure n} (hr : IsExchange T R) :
    ∃ Q, IsMinimalExchange T Q ∧ Q.arcs ⊆ R.arcs := by
  classical
  let candidates := (exchangeFamily T).filter fun Q => Q.arcs ⊆ R.arcs
  have inside (Q : SecondaryStructure n) :
      Q ∈ candidates ↔ IsExchange T Q ∧ Q.arcs ⊆ R.arcs := by
    simp [candidates, exchangeFamily]
  obtain ⟨Q,hq,small⟩ := candidates.exists_min_image (fun S => S.arcs.card)
    ⟨R, (inside R).mpr ⟨hr, Subset.rfl⟩⟩
  obtain ⟨hex,hsub⟩ := (inside Q).mp hq
  refine ⟨Q, ⟨hex, ?_⟩, hsub⟩
  intro P hp hP
  exact (not_lt_of_ge (small P ((inside P).mpr ⟨hP, (Finset.ssubset_iff_subset_ne.mp hp).1.trans hsub⟩)))
    (card_lt_card hp)

theorem minimal_index_eq_designIndex (T : SecondaryStructure n) :
    indexOver T (minimalFamily T) = designIndex T := by
  classical
  apply indexOver_eq_designIndex_of_cover
  · intro Q hQ
    exact (show IsMinimalExchange T Q by simpa [minimalFamily] using hQ).1
  · intro w _ R hr hw
    obtain ⟨Q,hq,hsub⟩ := contains_minimal_exchange hr
    exact ⟨Q, by simpa [minimalFamily] using hq, fun e he => hw e (hsub he)⟩

theorem minimal_exchange_tight {T R : SecondaryStructure n} (hr : IsMinimalExchange T R)
    (hsize : 1 < R.arcs.card) : (neighbors T R).card = R.arcs.card := by
  classical
  obtain ⟨a,ha⟩ := hr.1.1
  let Q : SecondaryStructure n := {
    arcs := R.arcs.erase a
    isPartialMatching := fun {_} h {_} g => R.isPartialMatching (mem_of_mem_erase h) (mem_of_mem_erase g)
    isNoncrossing := fun {_} h {_} g => R.isNoncrossing (mem_of_mem_erase h) (mem_of_mem_erase g) }
  have sub : Q.arcs ⊂ R.arcs := erase_ssubset ha
  have weak : Q.arcs ⊆ R.arcs := erase_subset _ _
  have cm : Q.arcs.card = R.arcs.card - 1 := card_erase_of_mem ha
  have nonempty : Q.arcs.Nonempty := card_pos.mp (by omega)
  have ns : neighbors T Q ⊆ neighbors T R := by
    intro b hb
    obtain ⟨ht,c,hc,hit⟩ := mem_filter.mp hb
    exact mem_filter.mpr ⟨ht,c,weak hc,hit⟩
  have big : Q.arcs.card < (neighbors T Q).card := by
    by_contra! h
    exact hr.2 Q sub ⟨nonempty,hr.1.2.1.mono_left weak,h⟩
  have h1 := card_le_card ns
  have h2 := hr.1.2.2
  omega

theorem minimal_exchange_size_bound {T R : SecondaryStructure n} (hr : IsMinimalExchange T R) :
    R.arcs.card ≤ max 1 T.arcs.card := by
  classical
  by_cases h : 1 < R.arcs.card
  · rw [← minimal_exchange_tight hr h]
    exact (card_le_card (filter_subset _ _)).trans (le_max_right _ _)
  · exact (Nat.le_of_not_gt h).trans (le_max_left _ _)

#print axioms minimal_index_eq_designIndex
#print axioms minimal_exchange_tight
#print axioms minimal_exchange_size_bound
end RNA.IsolatedPairs
