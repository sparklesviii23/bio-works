import IsolatedPairs.ChainBarrier
open RNA GapBasis GapCover
namespace WallAntichain

/-- Two designable charts on a negative target. Missing both forces a restriction
to retain at least h distinct left endpoints. -/
structure Wall (h : Nat) where
  n : Nat
  target : SecondaryStructure n
  bad : ¬ Designable target
  A : Chart n
  B : Chart n
  goodA : Designable (target.pullbackOrderEmbedding A.emb)
  goodB : Designable (target.pullbackOrderEmbedding B.emb)
  chord : Fin h → Arc n
  distinct : Function.Injective fun z => (chord z).left
  member : ∀ z, chord z ∈ target.arcs
  separates : ∀ x y, ChainBarrier.Misses A x → ChainBarrier.Misses B y → ∀ z,
    (chord z).left < x ∧ x < (chord z).right ∧
    (y < (chord z).left ∨ (chord z).right < y)

structure Core where
  n : Nat
  target : SecondaryStructure n
  minimal : Minimal target

theorem core_above (w : Wall h) : ∃ c : Core, h ≤ c.n := by
  obtain ⟨m,S,minimal,occ⟩ := extract w.target w.bad
  refine ⟨⟨m,S,minimal⟩, ?_⟩
  change h ≤ m
  by_contra! small
  have good : ∀ {n} (T : SecondaryStructure n), Occurs S T →
      ∀ (eqn : n = w.n), eqn ▸ T = w.target → Designable S := by
    intro n T occ
    cases occ with
    | refl =>
      intro eqn _
      have bound := Fintype.card_le_of_injective _ w.distinct
      simp only [Fintype.card_fin] at bound
      omega
    | embed e F g =>
      intro eqn eq
      subst n
      exact ChainBarrier.short_good w.A w.B w.goodA w.goodB w.chord w.distinct
        w.member w.separates small e F g S eq.symm
  exact minimal.1 (good _ occ rfl rfl)

private theorem size_le {S : SecondaryStructure m} {T : SecondaryStructure n}
    (inside : Occurs S T) : m ≤ n := by
  cases inside with
  | refl => exact Nat.le_refl _
  | embed e _ _ => simpa using Fintype.card_le_of_injective e e.injective

theorem antichain (walls : ∀ h, Nonempty (Wall h)) :
    ∃ seq : Nat → Core, StrictMono (fun i => (seq i).n) ∧
      ∀ i j, i ≠ j → ¬ Occurs (seq i).target (seq j).target := by
  classical
  have supply (h : Nat) := core_above (Classical.choice (walls h))
  let pick (h : Nat) := Classical.choose (supply h)
  have bound (h : Nat) : h ≤ (pick h).n := Classical.choose_spec (supply h)
  let seq : Nat → Core := Nat.rec (pick 0) (fun _ prev => pick (prev.n+1))
  have mono : StrictMono (fun i => (seq i).n) :=
    strictMono_nat_of_lt_succ fun i => bound ((seq i).n+1)
  refine ⟨seq,mono,?_⟩
  intro i j diff
  rcases lt_or_gt_of_ne diff with lt | gt
  · exact minimal_excludes_smaller (mono lt) (seq i).minimal.1 (seq j).minimal
  · exact fun inside => (Nat.not_le_of_lt (mono gt)) (size_le inside)

#print axioms antichain
end WallAntichain
