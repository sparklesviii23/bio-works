import BalancedDesign.WeightedInterval
namespace RNA.Balanced.Weighted

variable {n : Nat}

def wc (w : Sequence n) (i j : Nat) : Bool :=
  if h : i < n ∧ j < n then decide (Compatible (w ⟨i,h.1⟩) (w ⟨j,h.2⟩)) else false

def edgeCost (T : SecondaryStructure n) (i j : Nat) : Nat :=
  let k := pairCount T + 1
  if h : i < j ∧ j < n then
    let a : Arc n := ⟨⟨i,by omega⟩,⟨j,h.2⟩,h.1⟩
    k + (if a ∈ T.arcs then 0 else 1)
  else 0

private theorem wc_arc (w : Sequence n) (a : Arc n) :
    wc w a.left.val a.right.val = true ↔ Compatible (w a.left) (w a.right) := by
  simp [wc,a.left.isLt,a.right.isLt]

private theorem at_arc (T : SecondaryStructure n) (a : Arc n) :
    edgeCost T a.left.val a.right.val = (pairCount T + 1) + (if a ∈ T.arcs then 0 else 1) := by
  cases a with
  | mk l r h => simp [edgeCost, show l.val < r.val from h,r.isLt]

private theorem legal_full (w : Sequence n) (S : SecondaryStructure n) :
    Legal (wc w) 0 n S.arcs ↔ StructureCompatible w S := by
  constructor
  · intro h a ha
    exact (wc_arc w a).mp (h.region a ha).2.2
  · intro hc
    exact ⟨S.isPartialMatching,S.isNoncrossing,fun a ha =>
      ⟨Nat.zero_le _,a.right.isLt,(wc_arc w a).mpr (hc a ha)⟩⟩

private theorem score_eq (T S : SecondaryStructure n) :
    score (edgeCost T) S.arcs = pairCount S * (pairCount T + 1) +
      (S.arcs.filter fun a => a ∉ T.arcs).card := by
  simp only [score,at_arc,Finset.sum_add_distrib, Finset.sum_const, smul_eq_mul, pairCount]
  congr 1
  · ring
  · have swap (a : Arc n) : (if a ∈ T.arcs then 0 else 1 : Nat) =
      (if a ∉ T.arcs then 1 else 0) := by by_cases h : a ∈ T.arcs <;> simp [h]
    simp_rw [swap]
    exact Finset.sum_boole _ _

/-- Every tied rival has a foreign arc. The bonus can never make a lower-score
fold exceed the full target weight, even on an empty target. -/
theorem unique_iff_weight_bound (w : Sequence n) (T : SecondaryStructure n) :
    UniqueDesigns w T ↔ StructureCompatible w T ∧
      ∀ S : SecondaryStructure n, StructureCompatible w S →
        score (edgeCost T) S.arcs ≤ pairCount T * (pairCount T+1) := by
  constructor
  · intro h
    refine ⟨h.1,?_⟩
    intro S hs
    rw [score_eq]
    by_cases eq : S = T
    · subst S; simp
    · have lt := h.2 S hs eq
      have card := Finset.card_le_card (Finset.filter_subset (fun a => a ∉ T.arcs) S.arcs)
      change _ ≤ pairCount S at card
      calc
        _ ≤ pairCount S * (pairCount T + 1) + (pairCount T + 1) := by omega
        _ = (pairCount S + 1) * (pairCount T + 1) := by rw [Nat.succ_mul]
        _ ≤ _ := Nat.mul_le_mul_right _ lt
  · rintro ⟨hc,bound⟩
    refine ⟨hc,?_⟩
    intro S hs ne
    by_contra! hle
    have ns : ¬ S.arcs ⊆ T.arcs := fun sub =>
      ne (SecondaryStructure.ext (Finset.eq_of_subset_of_card_le sub hle))
    obtain ⟨a,ha,notin⟩ := Finset.not_subset.mp ns
    have pos := Finset.card_pos.mpr (show (S.arcs.filter fun b => b ∉ T.arcs).Nonempty from
      ⟨a,Finset.mem_filter.mpr ⟨ha,notin⟩⟩)
    have h := bound S hs
    rw [score_eq] at h
    have mul := Nat.mul_le_mul_right (pairCount T + 1) hle
    omega

def acceptsDP (w : Sequence n) (T : SecondaryStructure n) :=
  decide (StructureCompatible w T) && decide
    (optimum n (wc w) (edgeCost T) ≤ pairCount T * (pairCount T + 1))

theorem acceptsDP_iff (w : Sequence n) (T : SecondaryStructure n) :
    acceptsDP w T = true ↔ UniqueDesigns w T := by
  rw [unique_iff_weight_bound]
  simp only [acceptsDP,Bool.and_eq_true,decide_eq_true_eq]
  have opt := optimum_best n (wc w) (edgeCost T)
  constructor
  · rintro ⟨hc,cap⟩
    exact ⟨hc,fun S h => (opt.1 S.arcs ((legal_full w S).mpr h)).trans cap⟩
  · rintro ⟨hc,bound⟩
    obtain ⟨P,hP,eq⟩ := opt.2
    let S : SecondaryStructure n := ⟨P,hP.matching,hP.planar⟩
    have ok := (legal_full w S).mp hP
    exact ⟨hc,eq ▸ bound S ok⟩

#print axioms acceptsDP_iff
end RNA.Balanced.Weighted
