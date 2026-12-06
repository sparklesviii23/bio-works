import WobbleModels.StackPotential
namespace SixPair.Backbone
open RNA

/-- On the return row an innermost matching arc cannot have to surround
another saturated G. The predicate g designates the occupied G positions. -/
theorem excludes_return {n : Nat} (R : SecondaryStructure n) (cut : Nat)
    (g : Fin n → Prop) (sat : ∀ j, g j → R.positionPaired j)
    (guard : ∀ a ∈ R.arcs, cut ≤ a.left.val → (g a.left ∨ g a.right) →
      ∃ j, g j ∧ StrictlyInside a j) :
    ∀ a ∈ R.arcs, cut ≤ a.left.val → ¬ (g a.left ∨ g a.right) := by
  have aux (d : Nat) : ∀ a ∈ R.arcs, a.right.val - a.left.val = d →
      cut ≤ a.left.val → ¬ (g a.left ∨ g a.right) := by
    induction d using Nat.strong_induction_on with
    | h d ih =>
      intro a ha hd hc hg
      obtain ⟨j,hj,hpos⟩ := guard a ha hc hg
      obtain ⟨b,hb,inc⟩ := sat j hj
      have ends : StrictlyInside a b.left ∧ StrictlyInside a b.right := by
        rcases inc with e | e
        · exact ⟨e ▸ hpos,positionPartner_strictlyInside_of_enclosing_arc ha hpos
            ⟨b,hb,Or.inl ⟨e,rfl⟩⟩⟩
        · exact ⟨positionPartner_strictlyInside_of_enclosing_arc ha hpos
            ⟨b,hb,Or.inr ⟨e,rfl⟩⟩,e ▸ hpos⟩
      have ltL : a.left.val < b.left.val := ends.1.1
      have ltR : b.right.val < a.right.val := ends.2.2
      have ord : b.left.val < b.right.val := b.ordered
      apply ih (b.right.val-b.left.val) (by omega) b hb rfl (by omega)
      rcases inc with e | e
      · exact Or.inl (e ▸ hj)
      · exact Or.inr (e ▸ hj)
  exact fun a ha => aux _ a ha rfl

/-- An increasing selection from a linearly ordered row is rigid if every
displacement reaches at least the neighboring target position. -/
theorem ordered_rigid {k : Nat} {α : Type*} [LinearOrder α]
    (target selected : Fin k → α) (mono : StrictMono selected)
    (right : ∀ i, target i < selected i → ∃ j, i < j ∧ target j ≤ selected i)
    (left : ∀ i, selected i < target i → ∃ j, j < i ∧ selected i ≤ target j) :
    selected = target := by
  classical
  have noR : ∀ i, ¬ target i < selected i := by
    intro i hi
    let s := Finset.univ.filter (fun j => target j < selected j)
    have mem : i ∈ s := Finset.mem_filter.mpr ⟨Finset.mem_univ _,hi⟩
    let m := s.max' ⟨i,mem⟩
    have hm : m ∈ s := Finset.max'_mem _ _
    obtain ⟨j,hj,h⟩ := right m (Finset.mem_filter.mp hm).2
    have newMem : j ∈ s := Finset.mem_filter.mpr ⟨Finset.mem_univ _,h.trans_lt (mono hj)⟩
    exact (not_lt_of_ge (Finset.le_max' _ _ newMem)) hj
  funext i
  apply le_antisymm (le_of_not_gt (noR i))
  by_contra! hi
  let s := Finset.univ.filter (fun j => selected j < target j)
  have mem : i ∈ s := Finset.mem_filter.mpr ⟨Finset.mem_univ _,hi⟩
  let m := s.min' ⟨i,mem⟩
  have hm : m ∈ s := Finset.min'_mem _ _
  obtain ⟨j,hj,h⟩ := left m (Finset.mem_filter.mp hm).2
  have newMem : j ∈ s := Finset.mem_filter.mpr ⟨Finset.mem_univ _,(mono hj).trans_le h⟩
  exact (not_lt_of_ge (Finset.min'_le _ _ newMem)) hj

#print axioms excludes_return
#print axioms ordered_rigid
end SixPair.Backbone
