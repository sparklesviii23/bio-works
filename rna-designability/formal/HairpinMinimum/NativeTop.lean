import HairpinMinimum.NativeTopGeometry
import HairpinMinimum.NativePairing
namespace RNA.Hairpin.Locality.NativeTop
private theorem absent {d} (i : Fin (Len d)) (h : ¬∃ j, embed d j = i) : word d i = .C := by
  classical
  unfold word Function.extend
  simp [h]

private theorem in_range {d} (S : SecondaryStructure (Len d)) (hc : StructureCompatible (word d) S) :
    SecondaryStructure.ArcsInOrderEmbeddingRange (embed d) S := by
  classical
  intro a ha
  have cp := hc a ha
  have l : ∃ j, embed d j = a.left := by
    by_contra h
    rw [absent a.left h] at cp
    exact noG _ _ cp
  have r : ∃ j, embed d j = a.right := by
    by_contra h
    rw [absent a.right h] at cp
    have := noG d a.left
    revert cp this
    cases word d a.left <;> decide
  obtain ⟨i,hi⟩ := l
  obtain ⟨j,hj⟩ := r
  exact ⟨⟨i,j,(embed d).lt_iff_lt.mp (hi.symm ▸ hj.symm ▸ a.ordered)⟩,Arc.ext hi hj⟩

private theorem allowed_of_map {d} (S : SecondaryStructure (size d))
    (ok : AdmissibleWord 2 (word d) (S.mapOrderEmbedding (embed d))) : Allowed d S := by
  constructor
  · intro a ha eq
    have c := ok.2 _ ((S.mapOrderEmbedding_mem_iff _ _).mpr ha)
    change Compatible (word d (embed d a.left)) (word d (embed d a.right)) at c
    rw [agrees,agrees] at c
    unfold active at c
    rw [eq] at c
    split at c <;> contradiction
  · intro a ha lo hi bad
    have sp := ok.1 _ ((S.mapOrderEmbedding_mem_iff _ _).mpr ha)
    change position d a.left+2 < position d a.right at sp
    unfold position at sp
    split_ifs at sp <;> omega

theorem top_design (d : Nat) : UniqueAt 2 (word d) (target d) := by
  have sc : pairCount (target d) = Count d := by
    rw [target,SecondaryStructure.pairCount_mapOrderEmbedding,score]
  rw [equal_size_test (by rw [sc]; unfold Count; omega)]
  refine ⟨legal d,?_⟩
  intro S hs he
  let U := S.pullbackOrderEmbedding (embed d)
  have push : U.mapOrderEmbedding (embed d) = S :=
    S.mapOrderEmbedding_pullbackOrderEmbedding_of_arcsInRange _ (in_range S hs.2)
  have ok := allowed_of_map U (push.symm ▸ hs)
  have card : pairCount U = Count d := by
    rw [← SecondaryStructure.pairCount_mapOrderEmbedding (embed d) U,push,he,sc]
  have eq := eq_of_allowed U (compressed d) ok (allowed_of_map _ (legal d))
    (by rw [card]; unfold Count size; omega) (by rw [score]; unfold Count size; omega)
  rw [← push,eq]
  rfl

theorem all_threshold_top (d t : Nat) :
    ∃ v, UniqueAt (2+t) v ((target d).mapOrderEmbedding (PeriodicSpacing.embed 2 t _)) := by
  obtain ⟨v,_,_,hv⟩ := PeriodicSpacing.lift_design (by decide : 0 < 2) t _ (word d)
    (noG d) (top_design d)
  exact ⟨v,hv⟩

#print axioms top_design
#print axioms all_threshold_top
end RNA.Hairpin.Locality.NativeTop
