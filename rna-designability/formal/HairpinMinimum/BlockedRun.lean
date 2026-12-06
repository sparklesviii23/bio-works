import HairpinMinimum.MarkedBounds
import Mathlib.Order.Fin.Basic
namespace RNA.Hairpin.Locality
variable {m n θ φ : Nat}

private theorem map_legal (e : Fin m ↪o Fin n) (blocked : Fin n → Bool) (w : Sequence n)
    (S : SecondaryStructure m) (hs : Legal θ (blocked ∘ e) (w ∘ e) S)
    (grow : ∀ a : Arc m, a.left.val + θ < a.right.val →
      (e a.left).val + φ < (e a.right).val) : Legal φ blocked w (S.mapOrderEmbedding e) := by
  refine ⟨⟨?_,(S.structureCompatible_mapOrderEmbedding_iff e w).mpr hs.1.2⟩,?_⟩ <;>
    intro b hb <;> obtain ⟨a,ha,rfl⟩ := (S.mem_mapOrderEmbedding_iff _ _).mp hb
  · exact grow a (hs.1.1 a ha)
  · exact hs.2 _ ha

/-- R1 inheritance at the level of marked structures: omitted sites are
unpaired in the large target, but may be free in competing structures. -/
theorem restrict_marked (e : Fin m ↪o Fin n) (blocked : Fin n → Bool) (w : Sequence n)
    (T : SecondaryStructure m) (validT : SpanValid θ T)
    (grow : ∀ a : Arc m, a.left.val + θ < a.right.val →
      (e a.left).val + φ < (e a.right).val)
    (design : MarkedUnique φ blocked w (T.mapOrderEmbedding e)) :
    MarkedUnique θ (blocked ∘ e) (w ∘ e) T := by
  refine ⟨⟨⟨validT,(T.structureCompatible_mapOrderEmbedding_iff e w).mp design.1.1.2⟩,
    fun a ha => design.1.2 _ ((T.mapOrderEmbedding_mem_iff _ _).mpr ha)⟩,?_⟩
  intro S hs ne
  simpa using design.2 _ (map_legal e blocked w S hs grow)
    (fun h => ne (SecondaryStructure.mapOrderEmbedding_injective e h))

theorem marked_equiv_of_range (e : Fin m ↪o Fin n) (blocked : Fin n → Bool) (w : Sequence n)
    (T : SecondaryStructure m)
    (grow : ∀ a : Arc m, a.left.val + θ < a.right.val →
      (e a.left).val + φ < (e a.right).val)
    (shrink : ∀ a : Arc m, OpenEnds (blocked ∘ e) a →
      (e a.left).val + φ < (e a.right).val → a.left.val + θ < a.right.val)
    (allOpen : ∀ i, blocked i = false → ∃ j, e j = i) :
    MarkedUnique φ blocked w (T.mapOrderEmbedding e) ↔
      MarkedUnique θ (blocked ∘ e) (w ∘ e) T := by
  constructor
  · intro d
    apply restrict_marked e blocked w T _ grow d
    intro a ha
    have mem := (T.mapOrderEmbedding_mem_iff e a).mpr ha
    exact shrink a (d.1.2 _ mem) (d.1.1.1 _ mem)
  · intro d
    refine ⟨map_legal e blocked w T d.1 grow,?_⟩
    intro S hs ne
    have range : SecondaryStructure.ArcsInOrderEmbeddingRange e S := by
      intro a ha
      obtain ⟨l,hl⟩ := allOpen _ (hs.2 a ha).1
      obtain ⟨r,hr⟩ := allOpen _ (hs.2 a ha).2
      have ord : e l < e r := hl.symm ▸ hr.symm ▸ a.ordered
      exact ⟨⟨l,r,e.lt_iff_lt.mp ord⟩,Arc.ext hl hr⟩
    let U := S.pullbackOrderEmbedding e
    have eq := S.mapOrderEmbedding_pullbackOrderEmbedding_of_arcsInRange e range
    have legal : Legal θ (blocked ∘ e) (w ∘ e) U := by
      refine ⟨⟨?_,S.structureCompatible_pullbackOrderEmbedding e w hs.1.2⟩,?_⟩ <;>
        intro a ha <;> have mem := (S.mem_pullbackOrderEmbedding_iff e a).mp ha
      · exact shrink a (hs.2 _ mem) (hs.1.1 _ mem)
      · exact hs.2 _ mem
    have strict := d.2 U legal (fun h => ne (eq.symm.trans (congrArg (·.mapOrderEmbedding e) h)))
    simpa [U,S.pairCount_pullbackOrderEmbedding_of_arcsInRange e range] using strict

private theorem skipped_val (cut : Fin (m+1)) (i : Fin m) :
    (cut.succAboveOrderEmb i).val = if i.val < cut.val then i.val else i.val+1 := by
  change (cut.succAbove i).val = _
  unfold Fin.succAbove
  split <;> rename_i h
  · exact (ite_eq_left (show i.val < cut.val from h)).symm
  · exact (ite_eq_right (show ¬ i.val < cut.val from h)).symm

/-- Delete any site of a blocked interval [lo,hi) of length at least θ+1.
All legal competitors correspond, including when the run touches either end. -/
theorem blocked_run (cut : Fin (m+1)) (lo hi : Nat) (inRun : lo ≤ cut.val ∧ cut.val < hi)
    (long : θ < hi-lo) (_inBounds : hi ≤ m+1) (blocked : Fin (m+1) → Bool)
    (run : ∀ i, lo ≤ i.val → i.val < hi → blocked i = true)
    (w : Sequence (m+1)) (T : SecondaryStructure m) :
    MarkedUnique θ blocked w (T.mapOrderEmbedding cut.succAboveOrderEmb) ↔
      MarkedUnique θ (blocked ∘ cut.succAboveOrderEmb) (w ∘ cut.succAboveOrderEmb) T := by
  apply marked_equiv_of_range
  · intro a h
    simp only [skipped_val]
    split <;> split <;> omega
  · intro a openA h
    have outside (i : Fin m) (hopen : blocked (cut.succAboveOrderEmb i) = false) :
        (cut.succAboveOrderEmb i).val < lo ∨ hi ≤ (cut.succAboveOrderEmb i).val := by
      by_contra! h
      have bad := run _ h.1 h.2
      exact Bool.noConfusion (hopen.symm.trans bad)
    have ol := outside a.left openA.1
    have or' := outside a.right openA.2
    simp only [skipped_val] at h ol or'
    by_cases hl : a.left.val < cut.val <;> by_cases hr : a.right.val < cut.val <;>
      simp only [hl,hr,ite_true,ite_false] at ol or' h <;> omega
  · intro i hopen
    apply Fin.exists_succAbove_eq
    intro eq
    exact Bool.noConfusion (hopen.symm.trans (eq ▸ run cut inRun.1 inRun.2))

theorem blocked_run_designable (cut : Fin (m+1)) (lo hi : Nat) (inRun : lo ≤ cut.val ∧ cut.val < hi)
    (long : θ < hi-lo) (bounds : hi ≤ m+1) (blocked : Fin (m+1) → Bool)
    (run : ∀ i, lo ≤ i.val → i.val < hi → blocked i = true) (T : SecondaryStructure m) :
    (∃ w, MarkedUnique θ blocked w (T.mapOrderEmbedding cut.succAboveOrderEmb)) ↔
      ∃ v, MarkedUnique θ (blocked ∘ cut.succAboveOrderEmb) v T := by
  constructor
  · rintro ⟨w,hw⟩
    exact ⟨_,(blocked_run cut lo hi inRun long bounds blocked run w T).mp hw⟩
  · rintro ⟨v,hv⟩
    let e := cut.succAboveOrderEmb
    let w := Function.extend e v (fun _ => Nucleotide.A)
    have eq : w ∘ e = v := Function.extend_comp e.injective _ _
    exact ⟨w,(blocked_run cut lo hi inRun long bounds blocked run w T).mpr (eq.symm ▸ hv)⟩

section Controls

private def small : SecondaryStructure 2 :=
  ⟨{(⟨0,1,by decide⟩ : Arc 2)},by decide,by decide⟩
private def mask (i : Fin 3) := decide (i.val = 1)
private def letters (i : Fin 3) : Nucleotide := if i.val = 2 then .U else .A

/-- At θ=1 the single blocked site in (x) cannot be removed:
the target arc has span two before deletion and span one afterwards. -/
theorem one_short_fails :
    MarkedUnique 1 mask letters (small.mapOrderEmbedding (Fin.succAboveOrderEmb 1)) ∧
    ¬ MarkedUnique 1 (mask ∘ Fin.succAboveOrderEmb 1) (letters ∘ Fin.succAboveOrderEmb 1) small := by
  constructor
  · let a : Arc 3 := ⟨0,2,by decide⟩
    refine of_capacity [a] ?_ (by decide) (by decide)
    exact ⟨⟨by decide,by decide⟩,by unfold OpenEnds; decide⟩
  · exact fun h => (by decide : ¬ SpanValid 1 small) h.1.1.1

end Controls
#print axioms one_short_fails
#print axioms blocked_run_designable
#print axioms restrict_marked
#print axioms marked_equiv_of_range
#print axioms blocked_run
end RNA.Hairpin.Locality
