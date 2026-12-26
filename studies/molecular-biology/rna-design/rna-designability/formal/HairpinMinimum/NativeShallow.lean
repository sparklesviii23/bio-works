import HairpinMinimum.NativeComparisons
import HairpinMinimum.NativeWindowChain
namespace RNA.Hairpin.Locality.Windows.Native
open Forest

private def spineArc (k : Nat) (j : Fin k) : Arc (host k).symbols.length :=
  have lt := j.isLt
  ⟨⟨(spinePair k 8 j).1,by rw [host_length]; dsimp [spinePair]; omega⟩,
   ⟨(spinePair k 8 j).2,by rw [host_length]; dsimp [spinePair]; omega⟩,
   by change 8+j.val < 8+j.val+9*(k-j.val)+14; omega⟩

private theorem spine_mem (k) (j : Fin k) : spineArc k j ∈ (host k).target.arcs := by
  apply Finset.mem_filter.mpr
  refine ⟨Finset.mem_univ _,?_⟩
  change spinePair k 8 j ∈ (host k).endpoints 0
  exact (host_iff _ _).mpr (.inr (.inr (.inl ⟨j.val,j.isLt.le,rfl⟩)))

private def bigSpine (t k : Nat) (j : Fin k) := (spineArc k j).mapOrderEmbedding (site t k)
private theorem big_inj (t k) : Function.Injective (bigSpine t k) := by
  intro i j h
  have eq := congrArg (fun a : Arc (plainHost t k).symbols.length => a.left.val) h
  change g t (8+i.val) = g t (8+j.val) at eq
  have := (gmono t).injective eq
  exact Fin.ext (by omega)

theorem shallow {t k f} (path : Reaches (2+t) (plainHost t k) f)
    (v : valid (2+t) f) (sh : f.depth<k) : f.Designable (2+t) := by
  obtain ⟨e,h⟩ := reaches_trace path
  have sep (i j) (hi : f.mask i=false) (hj : f.mask j=false)
      (bi : innerLarge t k (e i).val=true) (oj : outerLarge t k (e j).val=true) : False := by
    let K := Finset.univ.image (bigSpine t k)
    have cnt : K.card=k := by simp [K,Finset.card_image_of_injective _ (big_inj t k)]
    have bound := h.separator_count hi hj K (by
      intro b hb
      obtain ⟨z,_,rfl⟩ := Finset.mem_image.mp hb
      have hz := z.isLt
      have hl := gmono t (by omega : 8+z.val<8+k)
      have hr := (gmono t).monotone (by omega : 8+k+15 ≤ 8+z.val+9*(k-z.val)+14)
      have ol := (gmono t).monotone (by omega : 8 ≤ 8+z.val)
      have orr := (gmono t).monotone (by omega : 8+z.val+9*(k-z.val)+14 ≤ 8+9*k+15)
      have bi' := of_decide_eq_true bi
      have oj' := of_decide_eq_true oj
      change g t (8+k) ≤ (e i).val ∧ (e i).val < g t (8+k+15) at bi'
      change (e j).val < g t 8 ∨ g t (8+9*k+15) ≤ (e j).val at oj'
      refine ⟨?_,?_,?_⟩
      · change bigSpine t k z ∈ (PlainSpace.place (g t) (host k) 0).target.arcs
        rw [PlainSpace.target_eq _ (gmono t) (gzero t)]
        exact ((host k).target.mapOrderEmbedding_mem_iff _ _).mpr (spine_mem k z)
      · change g t (8+z.val)<(e i).val ∧ (e i).val<g t (8+z.val+9*(k-z.val)+14)
        omega
      · change ¬ (g t (8+z.val)<(e j).val ∧ (e j).val<g t (8+z.val+9*(k-z.val)+14))
        omega)
    have dep := geometric_depth f f.target (target_geometry _) i
    exact (Nat.not_le_of_lt sh) (cnt ▸ bound.trans dep)
  have cmp := terminals t k
  exact (design_iff_word _ _).mpr (h.two_comparisons _ _ (target_valid v) (target_open _) sep cmp.1 cmp.2)

theorem large_witness (t D : Nat) : ∃ f, Plain f ∧ Bad (2+t) f ∧
    ∀ z, Reaches (2+t) f z → valid (2+t) z → depth z ≤ D → z.Designable (2+t) := by
  refine ⟨plainHost t (D+2),PlainSpace.plain _ _ _,PlainSpace.periodic_bad (bad_host D) t,?_⟩
  exact fun _ path valid sh => shallow path valid (by omega)

#print axioms large_witness
end RNA.Hairpin.Locality.Windows.Native
