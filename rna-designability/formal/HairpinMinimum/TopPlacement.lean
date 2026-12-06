import HairpinMinimum.NativeTop
namespace RNA.Hairpin.Locality.NativeTop

/-- An arbitrary physical placement, including expansion or phase-shifted spacing
inside a host. Only the short bonds on the left of the cut matter. -/
theorem placement {d n q} (e : Fin (size d) ↪o Fin n)
    (legalArcs : SpanValid q ((compressed d).mapOrderEmbedding e))
    (short : ∀ a : Arc (size d), 2 ≤ a.left.val → a.right.val < cut d →
      a.right.val = a.left.val+1 → (e a.right).val ≤ (e a.left).val+q) :
    ∃ v, (∀ i, v i ≠ .G) ∧ v ∘ e = active d ∧ UniqueAt q v ((compressed d).mapOrderEmbedding e) := by
  classical
  let v : Sequence n := Function.extend e (active d) (fun _ => .C)
  have agree : v ∘ e = active d := Function.extend_comp e.injective _ _
  have ng (i) : v i ≠ .G := by
    unfold v Function.extend
    split
    · unfold active; split <;> decide
    · exact (by decide : Nucleotide.C ≠ .G)
  have range (S : SecondaryStructure n) (ok : StructureCompatible v S) :
      SecondaryStructure.ArcsInOrderEmbeddingRange e S := by
    intro a ha
    have cp := ok a ha
    have absent (i) (h : ¬∃ j, e j=i) : v i=.C := by simp [v,h]
    have l : ∃ j, e j=a.left := by
      by_contra h; rw [absent _ h] at cp; exact ng _ cp
    have r : ∃ j, e j=a.right := by
      by_contra h
      rw [absent _ h] at cp
      have := ng a.left
      revert cp this
      cases v a.left <;> decide
    obtain ⟨i,hi⟩ := l
    obtain ⟨j,hj⟩ := r
    exact ⟨⟨i,j,e.lt_iff_lt.mp (hi.symm ▸ hj.symm ▸ a.ordered)⟩,Arc.ext hi hj⟩
  have allowed (S : SecondaryStructure (size d)) (ok : AdmissibleWord q v (S.mapOrderEmbedding e)) :
      Allowed d S := by
    constructor
    · intro a ha eq
      have cp := (S.structureCompatible_mapOrderEmbedding_iff e v).mp ok.2 a ha
      change Compatible ((v ∘ e) a.left) ((v ∘ e) a.right) at cp
      rw [agree] at cp
      unfold active at cp
      rw [eq] at cp
      split at cp <;> contradiction
    · intro a ha l r eq
      have := ok.1 _ ((S.mapOrderEmbedding_mem_iff e a).mpr ha)
      exact (Nat.not_lt_of_ge (short a l r eq)) this
  have comp : StructureCompatible (active d) (compressed d) := by
    have h := ((compressed d).structureCompatible_mapOrderEmbedding_iff (embed d) (word d)).mp (legal d).2
    simpa only [agrees] using h
  have ok : AdmissibleWord q v ((compressed d).mapOrderEmbedding e) := ⟨legalArcs,
    ((compressed d).structureCompatible_mapOrderEmbedding_iff e v).mpr (by change StructureCompatible (v ∘ e) _; rwa [agree])⟩
  have sc := score d
  have fs : 2*pairCount (compressed d)=size d := by rw [sc]; unfold Count size; omega
  refine ⟨v,ng,agree,(equal_size_test (by rw [SecondaryStructure.pairCount_mapOrderEmbedding,sc]; unfold Count; omega)).mpr ⟨ok,?_⟩⟩
  intro S hs he
  let U := S.pullbackOrderEmbedding e
  have push : U.mapOrderEmbedding e=S := S.mapOrderEmbedding_pullbackOrderEmbedding_of_arcsInRange _ (range S hs.2)
  have card : pairCount U=pairCount (compressed d) := by
    rw [← SecondaryStructure.pairCount_mapOrderEmbedding e U,push,he,SecondaryStructure.pairCount_mapOrderEmbedding]
  have eq := eq_of_allowed U _ (allowed U (push.symm ▸ hs)) (allowed _ ok) (card.symm ▸ fs) fs
  rw [← push,eq]

#print axioms placement

def expand (d extra : Nat) : Fin (size d) ↪o Fin (Len d + extra) :=
  OrderEmbedding.ofStrictMono (fun i =>
    ⟨(embed d i).val + (if i.val < cut d then 0 else extra),by
      have := (embed d i).isLt; split <;> omega⟩) (by
    intro i j h
    have old : (embed d i).val < (embed d j).val := (embed d).strictMono h
    change i.val < j.val at h
    simp only [Fin.lt_def]
    split_ifs <;> omega)

/-- Replace the two central C sites by 2+extra C sites, for any depth. -/
theorem expanded (d extra : Nat) : ∃ v, (∀ i, v i ≠ .G) ∧ v ∘ expand d extra = active d ∧
    UniqueAt 2 v ((compressed d).mapOrderEmbedding (expand d extra)) := by
  apply placement
  · intro a ha
    obtain ⟨b,hb,rfl⟩ := ((compressed d).mem_mapOrderEmbedding_iff _ a).mp ha
    have old := (legal d).1 _ (((compressed d).mapOrderEmbedding_mem_iff (embed d) b).mpr hb)
    change (embed d b.left).val+2 < (embed d b.right).val at old
    have ord : b.left.val < b.right.val := b.ordered
    change (embed d b.left).val + (if b.left.val < cut d then 0 else extra) + 2 <
      (embed d b.right).val + (if b.right.val < cut d then 0 else extra)
    split_ifs <;> omega
  · intro a lo hi next
    have ord : a.left.val < a.right.val := a.ordered
    change position d a.right + (if a.right.val < cut d then 0 else extra) ≤
      position d a.left + (if a.left.val < cut d then 0 else extra) + 2
    simp only [position]
    split_ifs <;> omega

theorem expanded_all_threshold (d extra t : Nat) : ∃ v,
    UniqueAt (2+t) v (((compressed d).mapOrderEmbedding (expand d extra)).mapOrderEmbedding
      (PeriodicSpacing.embed 2 t _)) := by
  obtain ⟨v,ng,_,hv⟩ := expanded d extra
  obtain ⟨w,_,_,hw⟩ := PeriodicSpacing.lift_design (by decide : 0<2) t _ v ng hv
  exact ⟨w,hw⟩

#print axioms expanded_all_threshold
end RNA.Hairpin.Locality.NativeTop
