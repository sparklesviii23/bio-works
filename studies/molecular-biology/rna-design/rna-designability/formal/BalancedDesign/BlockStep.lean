import BalancedDesign.ScoreSlice
import RNA.StructureTransport
import Mathlib.Order.Fin.Basic
import Mathlib.Tactic
namespace RNA.Balanced
open Finset
variable {n : Nat}

private abbrev skip (q : Fin (n+1)) := Fin.succAboveOrderEmb q

/-- Each compatible arc accounts for at most one position in a constant set. -/
private theorem some_unused {w : Sequence n} {R : SecondaryStructure n}
    (comp : StructureCompatible w R) (B : Finset (Fin n)) (x : Nucleotide)
    (constant : ∀ i ∈ B, w i = x) (large : pairCount R < B.card) :
    ∃ i ∈ B, ¬ R.positionPaired i := by
  classical
  by_contra! h
  let pick (a : Arc n) := if a.left ∈ B then a.left else a.right
  have sub : B ⊆ R.arcs.image pick := by
    intro i hi
    obtain ⟨a, ha, hit⟩ := h i hi
    refine Finset.mem_image.mpr ⟨a, ha, ?_⟩
    rcases hit with hleft | hright
    · subst i
      simp [pick, hi]
    · subst i
      have hl : a.left ∉ B := by
        intro hl
        have hc := comp a ha
        change w a.right = (w a.left).comp at hc
        rw [constant _ hi, constant _ hl] at hc
        exact x.self_ne_comp hc
      simp [pick, hl]
  exact (Nat.not_lt_of_le ((card_le_card sub).trans card_image_le)) large

private theorem retained {S : SecondaryStructure (n+1)} {q : Fin (n+1)}
    (unused : ¬ S.positionPaired q) :
    SecondaryStructure.ArcsInOrderEmbeddingRange (skip q) S := by
  intro a ha
  have left : a.left ≠ q := fun h => unused ⟨a,ha,h ▸ a.incident_left⟩
  have right : a.right ≠ q := fun h => unused ⟨a,ha,h ▸ a.incident_right⟩
  obtain ⟨i,hi⟩ := Fin.exists_succAbove_eq left
  obtain ⟨j,hj⟩ := Fin.exists_succAbove_eq right
  change skip q i = a.left at hi
  change skip q j = a.right at hj
  have lt : skip q i < skip q j := hi ▸ hj ▸ a.ordered
  exact ⟨⟨i,j,(skip q).lt_iff_lt.mp lt⟩, Arc.ext hi hj⟩

private theorem same_or_in_block {lo hi q r : Fin (n+1)}
    (hq : q ∈ Finset.Icc lo hi) (hr : r ∈ Finset.Icc lo hi) (i : Fin n) :
    skip q i = skip r i ∨
      (skip q i ∈ Finset.Icc lo hi ∧ skip r i ∈ Finset.Icc lo hi) := by
  change q.succAbove i = r.succAbove i ∨
      (q.succAbove i ∈ Finset.Icc lo hi ∧ r.succAbove i ∈ Finset.Icc lo hi)
  simp only [Finset.mem_Icc, Fin.succAbove] at *
  have hv : i.castSucc.val + 1 = i.succ.val := rfl
  split <;> split <;> first | exact Or.inl rfl | right; omega

private theorem same_pullback {lo hi q r : Fin (n+1)} {T : SecondaryStructure (n+1)}
    (dots : ∀ i ∈ Finset.Icc lo hi, ¬ T.positionPaired i)
    (hq : q ∈ Finset.Icc lo hi) (hr : r ∈ Finset.Icc lo hi) :
    T.pullbackOrderEmbedding (skip q) = T.pullbackOrderEmbedding (skip r) := by
  have direction (u v : Fin (n+1)) (hu : u ∈ Finset.Icc lo hi) (hv : v ∈ Finset.Icc lo hi)
      (a : Arc n) (ha : a.mapOrderEmbedding (skip u) ∈ T.arcs) :
      a.mapOrderEmbedding (skip v) ∈ T.arcs := by
    have same (i : Fin n) (hh : T.positionPaired (skip u i)) : skip u i = skip v i :=
      (same_or_in_block hu hv i).resolve_right (fun h => dots _ h.1 hh)
    have eq : a.mapOrderEmbedding (skip u) = a.mapOrderEmbedding (skip v) := by
      apply Arc.ext
      · exact same a.left ⟨_,ha,Or.inl rfl⟩
      · exact same a.right ⟨_,ha,Or.inr rfl⟩
    exact eq ▸ ha
  apply SecondaryStructure.ext
  apply Finset.ext
  intro a
  rw [SecondaryStructure.mem_pullbackOrderEmbedding_iff, SecondaryStructure.mem_pullbackOrderEmbedding_iff]
  exact ⟨direction q r hq hr a, direction r q hr hq a⟩

/-- Delete any one position from a constant unpaired interval longer than the
positive target score. This equivalence can be iterated down to the score. -/
theorem unique_iff_erase_long_dot {T : SecondaryStructure (n+1)} {w : Sequence (n+1)}
    {lo hi q : Fin (n+1)} {x : Nucleotide}
    (positive : 0 < pairCount T) (large : pairCount T < (Finset.Icc lo hi).card)
    (dots : ∀ i ∈ Finset.Icc lo hi, ¬ T.positionPaired i)
    (constant : ∀ i ∈ Finset.Icc lo hi, w i = x) (hq : q ∈ Finset.Icc lo hi) :
    UniqueDesigns w T ↔
      UniqueDesigns (fun i => w (skip q i)) (T.pullbackOrderEmbedding (skip q)) := by
  have untouched := retained (dots q hq)
  have size := SecondaryStructure.pairCount_pullbackOrderEmbedding_of_arcsInRange _ T untouched
  have restore := SecondaryStructure.mapOrderEmbedding_pullbackOrderEmbedding_of_arcsInRange _ T untouched
  constructor
  · intro h
    refine ⟨SecondaryStructure.structureCompatible_pullbackOrderEmbedding _ _ _ h.1, ?_⟩
    intro S hs ne
    have hc := (SecondaryStructure.structureCompatible_mapOrderEmbedding_iff (skip q) S w).2 hs
    have diff : S.mapOrderEmbedding (skip q) ≠ T := by
      intro eq
      exact ne (by rw [← eq, SecondaryStructure.pullbackOrderEmbedding_mapOrderEmbedding])
    have lt := h.2 _ hc diff
    simpa [size] using lt
  · intro short
    have comp := (SecondaryStructure.structureCompatible_mapOrderEmbedding_iff (skip q) _ w).2 short.1
    refine ⟨restore ▸ comp, ?_⟩
    intro S hs ne
    by_contra! le
    obtain ⟨R,_,hr,count,diff⟩ := equal_score_subfold positive le ne hs
    obtain ⟨r,hrB,unused⟩ := some_unused hr _ x constant (count ▸ large)
    have seqeq : (fun i => w (skip q i)) = (fun i => w (skip r i)) := by
      funext i
      rcases same_or_in_block hq hrB i with eq | ⟨a,b⟩
      · rw [eq]
      · exact (constant _ a).trans (constant _ b).symm
    rw [seqeq, same_pullback dots hq hrB] at short
    have rr := retained unused
    have tr := retained (dots r hrB)
    have distinct : R.pullbackOrderEmbedding (skip r) ≠ T.pullbackOrderEmbedding (skip r) := by
      intro eq
      have mapped := congrArg (SecondaryStructure.mapOrderEmbedding (skip r)) eq
      rw [SecondaryStructure.mapOrderEmbedding_pullbackOrderEmbedding_of_arcsInRange _ _ rr,
          SecondaryStructure.mapOrderEmbedding_pullbackOrderEmbedding_of_arcsInRange _ _ tr] at mapped
      exact diff mapped
    have lt := short.2 _ (SecondaryStructure.structureCompatible_pullbackOrderEmbedding _ _ _ hr) distinct
    rw [SecondaryStructure.pairCount_pullbackOrderEmbedding_of_arcsInRange _ _ rr,
        SecondaryStructure.pairCount_pullbackOrderEmbedding_of_arcsInRange _ _ tr,count] at lt
    exact Nat.lt_irrefl _ lt

#print axioms unique_iff_erase_long_dot
end RNA.Balanced
