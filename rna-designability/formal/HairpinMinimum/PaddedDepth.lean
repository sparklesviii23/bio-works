import HairpinMinimum.PaddedForest
import HairpinMinimum.WindowBoundary
namespace RNA.Hairpin.Locality.Forest

private theorem gap_pairs (t) (f : Forest) : (gap t f).pairs = f.pairs := by
  induction t with
  | zero => rfl
  | succ t ih => exact ih

theorem padded_pairs (t) (f : Forest) : (padded t f).pairs = f.pairs := by
  induction f <;> simp_all [padded,pairs,gap_pairs]

private theorem pad_span (t) (f : Forest) (a : Arc f.symbols.length) :
    a.left.val + 1 < a.right.val ↔
    (padEmb t f a.left).val+(t+1) < (padEmb t f a.right).val := by
  change _ ↔ a.left.val*(t+1)+(t+1) < a.right.val*(t+1)
  rw [show a.left.val*(t+1)+(t+1) = (a.left.val+1)*(t+1) by simp [Nat.add_mul]]
  exact (Nat.mul_lt_mul_right (show 0 < t+1 by omega)).symm

theorem padded_bad (t) {f} (bad : Bad 1 f) : Bad (t+1) (padded t f) := by
  refine ⟨?_,by rw [padded_pairs]; exact bad.2.1,?_⟩
  · intro a ha
    rw [show 0 = 0*(t+1) by simp,padded_ep,List.mem_map] at ha
    obtain ⟨b,hb,rfl⟩ := ha
    have grow := Nat.mul_lt_mul_of_pos_right (bad.1 b (by simpa using hb)) (show 0 < t+1 by omega)
    simpa [scaled,Nat.add_mul] using grow
  · intro des
    obtain ⟨w,hw⟩ := (design_iff_word _ _).mp des
    rw [padded_target] at hw
    have old := (marked_equiv_of_range (padEmb t f) _ w f.target
      (fun a => (pad_span t f a).mp) (fun a _ => (pad_span t f a).mpr) (pad_range t f)).mp hw
    rw [pad_agrees] at old
    exact bad.2.2 ((design_iff_word _ _).mpr ⟨_,old⟩)

def paddedRegion (t : Nat) (R : Nat → Bool) (x : Nat) := R (x/(t+1))
private theorem region_image (t) (f : Forest) (R) (i : Fin f.symbols.length) :
    paddedRegion t R (padEmb t f i).val = R i.val := by
  change R (i.val*(t+1)/(t+1)) = R i.val
  simp

private theorem cut_map {m n} (e : Fin m ↪o Fin n) (T : SecondaryStructure m) (D : Fin n → Bool) :
    (Trace.maskedTarget T (D ∘ e)).mapOrderEmbedding e = Trace.maskedTarget (T.mapOrderEmbedding e) D := by
  apply SecondaryStructure.ext
  ext a
  rw [SecondaryStructure.mem_mapOrderEmbedding_iff]
  constructor
  · rintro ⟨b,hb,rfl⟩
    obtain ⟨ht,hl,hr⟩ := Finset.mem_filter.mp hb
    exact Finset.mem_filter.mpr ⟨(T.mapOrderEmbedding_mem_iff _ _).mpr ht,hl,hr⟩
  · rintro h
    obtain ⟨ht,hl,hr⟩ := Finset.mem_filter.mp h
    obtain ⟨b,hb,rfl⟩ := (T.mem_mapOrderEmbedding_iff _ _).mp ht
    exact ⟨b,Finset.mem_filter.mpr ⟨hb,hl,hr⟩,rfl⟩

private theorem padded_comparison (t) (f : Forest) (R : Nat → Bool)
    (des : ∃ w, MarkedUnique 1 (fun i => f.mask i || R i.val) w
      (Trace.maskedTarget f.target (fun i => R i.val))) :
    let F := padded t f
    let D (i : Fin F.symbols.length) := paddedRegion t R i.val
    ∃ w, MarkedUnique (t+1) (fun i => F.mask i || D i) w (Trace.maskedTarget F.target D) := by
  dsimp only
  let e := padEmb t f
  let D (i : Fin (padded t f).symbols.length) := paddedRegion t R i.val
  let M (i : Fin (padded t f).symbols.length) := (padded t f).mask i || D i
  have mask_eq : M ∘ e = fun i => f.mask i || R i.val := by
    funext i
    exact congrArg₂ Bool.or (congrFun (pad_agrees t f) i) (region_image t f R i)
  have region_eq : D ∘ e = fun i => R i.val := funext (region_image t f R)
  have range (i) (hi : M i = false) := pad_range t f i (Bool.or_eq_false_iff.mp hi).1
  obtain ⟨v,hv⟩ := des
  let w := Function.extend e v (fun _ => Nucleotide.A)
  have agree : w ∘ e = v := Function.extend_comp e.injective _ _
  refine ⟨w,?_⟩
  change MarkedUnique (t+1) M w (Trace.maskedTarget (padded t f).target D)
  rw [padded_target,← cut_map]
  apply (marked_equiv_of_range e M w _ (fun a => (pad_span t f a).mp)
    (fun a _ => (pad_span t f a).mpr) range).mpr
  rw [agree,mask_eq,region_eq]
  exact hv

namespace BandControl

theorem padded_shallow (t k) (hk : 0 < k) {f} (path : Reaches (t+1) (padded t (family k)) f)
    (v : valid (t+1) f) (sh : f.depth < k) : f.Designable (t+1) := by
  obtain ⟨e,h⟩ := reaches_trace path
  let F := family k
  let E := padEmb t F
  let D (i : Fin (padded t F).symbols.length) := paddedRegion t (bottomRegion k) i.val
  let O (i : Fin (padded t F).symbols.length) := paddedRegion t (outerRegion k) i.val
  have sep (i j) (hi : f.mask i = false) (hj : f.mask j = false)
      (bi : D (e i) = true) (oj : O (e j) = true) : False := by
    obtain ⟨x,hx⟩ := pad_range t F (e i) (h.available i hi)
    obtain ⟨y,hy⟩ := pad_range t F (e j) (h.available j hj)
    change E x = e i at hx
    change E y = e j at hy
    have bx : bottomRegion k x.val = true := (region_image _ F _ x).symm.trans (hx ▸ bi : D (E x) = true)
    have oy : outerRegion k y.val = true := (region_image _ F _ y).symm.trans (hy ▸ oj : O (E y) = true)
    obtain ⟨K,cnt,inside⟩ := spine_separators (T := F.target)
      (fun l hl => (target_geometry F) ▸ List.mem_toFinset.mpr (family_spine k l hl)) bx oy
    have bound := h.separator_count hi hj (K.map (Arc.mapOrderEmbeddingEmbedding E)) (by
      intro a ha
      obtain ⟨b,hb,rfl⟩ := Finset.mem_map.mp ha
      obtain ⟨ht,bin,bout⟩ := inside b hb
      refine ⟨?_,?_,?_⟩
      · rw [padded_target]
        exact (F.target.mapOrderEmbedding_mem_iff E b).mpr ht
      · rw [← hx]
        exact ⟨E.lt_iff_lt.mpr bin.1,E.lt_iff_lt.mpr bin.2⟩
      · rw [← hy]
        exact fun h => bout ⟨E.lt_iff_lt.mp h.1,E.lt_iff_lt.mp h.2⟩)
    rw [Finset.card_map,cnt] at bound
    have := geometric_depth f f.target (target_geometry _) i
    omega
  have cmp := comparisons k (Height.top_designable k) (BottomRun.bottom_designable k hk)
  obtain ⟨w,hw⟩ := h.two_comparisons D O (target_valid v) (target_open _) sep
    (padded_comparison t F _ (cmp _ (List.Mem.head _)))
    (padded_comparison t F _ (cmp _ (List.Mem.tail _ (List.Mem.head _))))
  exact (design_iff_word _ _).mpr ⟨w,hw⟩

theorem all_positive_marked_depth (q : Nat) (hq : 0 < q) :
    (∀ D, ∃ f, Core q f ∧ D < depth f) ∧ ¬ ∃ F, Basis q F := by
  obtain ⟨t,rfl⟩ := Nat.exists_eq_succ_of_ne_zero (Nat.ne_of_gt hq)
  apply no_basis_of_shallow_exclusion (fun D => padded t (family (D+1)))
    (fun D => padded_bad t (bad_all (D+1)))
  exact fun D f path core sh => core.1.2.2 (padded_shallow t (D+1) (by omega) path core.1.1 (by omega))

#print axioms all_positive_marked_depth
end BandControl
end RNA.Hairpin.Locality.Forest
