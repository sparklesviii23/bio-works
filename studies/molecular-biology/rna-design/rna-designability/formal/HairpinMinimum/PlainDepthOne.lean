import HairpinMinimum.PlainForest
import HairpinMinimum.WindowBoundary
namespace RNA.Hairpin.Locality.Forest.BandControl
open BottomRun (ordinary_bottom ordinary_top)

private theorem ctx_idem (c : Context) : c.unmark.unmark = c.unmark := by
  induction c <;> simp_all [Context.unmark]

private theorem comparisons_plain (k) (hk : 0 < k) :
    ∀ R ∈ [bottomRegion k,outerRegion k], ∃ w,
      MarkedUnique 1 (fun i : Fin (family k).unmark.symbols.length => (family k).unmark.mask i || R i.val) w
        (Trace.maskedTarget (family k).unmark.target (fun i => R i.val)) := by
  intro R mem
  simp only [List.mem_cons,List.mem_nil_iff,or_false] at mem
  rcases mem with rfl|rfl
  · let c := (topCtx k).unmark
    have comp : (c.fill (blocks 1)).Designable 1 := by
      apply marked_of_ordinary (same_ordinary (f := topChain k) _ (ordinary_top k))
      simp [topChain,Context.unmark_fill,c,ctx_idem]
    have hh := c.bottom_comparison bottom.unmark (by decide) comp
    have src : c.fill bottom.unmark = (family k).unmark := by rw [← top_fill,Context.unmark_fill]
    have same : c.inSlot bottom.unmark = bottomRegion k := by
      funext i
      simp only [c,Context.inSlot,bottomRegion,Context.unmark_before,top_before,unmark_len]
      rfl
    dsimp only at hh
    rwa [same,src] at hh
  · let c := outerCtx.unmark
    have comp : (chain k).unmark.Designable 1 := marked_of_ordinary
      (same_ordinary (unmark_idem _).symm (ordinary_bottom k hk))
    have hh := c.exterior_comparison 1 (chain k).unmark comp
    have src : c.fill (chain k).unmark = (family k).unmark := by rw [← outer_fill,Context.unmark_fill]
    have same (i : Nat) : (!(c.inSlot (chain k).unmark i)) = outerRegion k i := by
      simp only [c,Context.inSlot,Context.unmark_before,outer_before,unmark_len,chain_length,outerRegion]
      by_cases inside : 1 ≤ i ∧ i < 1+(7*k+11)
      · simp [inside,show ¬i < 1 by omega,show ¬1+7*k+11 ≤ i by omega]
      · simp [inside]; omega
    dsimp only at hh
    simp only [same] at hh
    rw [← src]
    exact hh

theorem plain_shallow {k f} (hk : 0 < k) (path : Reaches 1 (family k).unmark f)
    (v : valid 1 f) (sh : f.depth < k) : f.Designable 1 := by
  obtain ⟨e,h⟩ := reaches_trace path
  have cmp := comparisons_plain k hk
  obtain ⟨w,hw⟩ := h.two_comparisons (fun i => bottomRegion k i.val)
    (fun i => outerRegion k i.val) (target_valid v) (target_open _) (fun _ _ =>
      shallow_of_spine (target_geometry _) (fun j hj => by
        rw [target_geometry,unmark_ep,List.mem_toFinset]; exact family_spine _ j hj) h sh)
    (cmp _ (List.Mem.head _)) (cmp _ (List.Mem.tail _ (List.Mem.head _)))
  exact (design_iff_word _ _).mpr ⟨w,hw⟩

/-- Each depth bound has an ordinary input on which every valid shallow
reduction, including a marked reduction, is designable. -/
theorem plain_witness (D : Nat) : ∃ f, Plain f ∧ Bad 1 f ∧
    ∀ z, Reaches 1 f z → valid 1 z → depth z ≤ D → z.Designable 1 := by
  refine ⟨(family (D+1)).unmark,plain_unmark _,unmark_bad (bad_all _),?_⟩
  exact fun _ path valid sh => plain_shallow (by omega) path valid (by omega)

/-- No finite list of intrinsically undesignable motifs covers even the
ordinary bad inputs. The motifs themselves may have blocked positions. -/
theorem no_plain_forbidden_cover (F : Finset Forest) (bad : ∀ z ∈ F, Bad 1 z) :
    ∃ f, Plain f ∧ Bad 1 f ∧ ∀ z ∈ F, ¬ Reaches 1 f z := by
  obtain ⟨f,plain,h,shallow⟩ := plain_witness (F.sup depth)
  refine ⟨f,plain,h,fun z hz path => ?_⟩
  exact (bad z hz).2.2 (shallow z path (bad z hz).1 (Finset.le_sup hz))

#print axioms plain_witness
#print axioms no_plain_forbidden_cover
end RNA.Hairpin.Locality.Forest.BandControl
