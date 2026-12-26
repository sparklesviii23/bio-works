import IsolatedPairs.GapBasis
open RNA IsolatedGap GapCover GapBasis
namespace ChainBarrier

def Misses (D : Chart n) (x : Fin n) : Prop := ∀ p, D.emb p ≠ x

/-- All short restrictions are designable when every restriction escaping both
positive charts must retain too many distinct separating chords. -/
theorem short_good {T : SecondaryStructure n} (A B : Chart n)
    (oa : Designable (T.pullbackOrderEmbedding A.emb))
    (ob : Designable (T.pullbackOrderEmbedding B.emb))
    (wall : Fin h → Arc n) (distinct : Function.Injective fun z => (wall z).left)
    (mem : ∀ z, wall z ∈ T.arcs)
    (sides : ∀ x y, Misses A x → Misses B y → ∀ z,
      (wall z).left < x ∧ x < (wall z).right ∧ (y < (wall z).left ∨ (wall z).right < y))
    {m : Nat} (lt : m < h) (e : Fin m ↪o Fin n) (F : SecondaryStructure n)
    (g : GapCondition e F) (S : SecondaryStructure m) (eq : T = glue e F g S) :
    Designable S := by
  classical
  by_cases ia : ∀ j, ∃ k, A.emb k = e j
  · exact inherit e F g S A.emb ia (eq ▸ oa)
  by_cases ib : ∀ j, ∃ k, B.emb k = e j
  · exact inherit e F g S B.emb ib (eq ▸ ob)
  push Not at ia ib
  obtain ⟨i,hi⟩ := ia
  obtain ⟨j,hj⟩ := ib
  have sources (z : Fin h) : ∃ t : Fin m, e t = (wall z).left := by
    have hw := mem z
    rw [eq] at hw
    rcases Finset.mem_union.mp hw with mapped | fixed
    · obtain ⟨a,_,same⟩ := (SecondaryStructure.mem_mapOrderEmbedding_iff e S _).mp mapped
      exact ⟨a.left,congrArg Arc.left same⟩
    · have lr := sides (e i) (e j) hi hj z
      rcases g (wall z) fixed with allIn | allOut
      · have ji := allIn j
        rcases lr.2.2 with l | r <;> omega
      · rcases allOut i with l | r <;> omega
  let f (z : Fin h) := Classical.choose (sources z)
  have he (z : Fin h) : e (f z) = (wall z).left := Classical.choose_spec (sources z)
  have inj : Function.Injective f := by
    intro i j same
    exact distinct ((he i).symm.trans ((congrArg e same).trans (he j)))
  have count := Fintype.card_le_of_injective f inj
  simp only [Fintype.card_fin] at count
  omega

#print axioms short_good
end ChainBarrier
