import WobbleModels.GapLayout
namespace WeightedGap
open RNA

def letter (skeleton dots : Nat → Nucleotide) : Site → Nucleotide
  | .boundary g => skeleton g
  | .dot g _ => dots g

noncomputable def word (b : Nat) (d : Nat → Nat) (skeleton dots : Nat → Nucleotide) :
    Sequence (length b d) := fun i => letter skeleton dots (chart b d i)

private def dotGap : Site → Option Nat
  | .dot g _ => some g
  | .boundary _ => none

private def slot : Site → Nat
  | .dot _ t => t
  | .boundary _ => 0

private noncomputable def gapSites (b : Nat) (d : Nat → Nat) (g : Nat) :=
  Finset.univ.filter fun i => dotGap (chart b d i) = some g

private noncomputable def slots {b d} (Q : SecondaryStructure (length b d)) (g : Nat) :=
  (touched (gapSites b d g) Q).image fun i => slot (chart b d i)

private theorem slots_fit {b d} (Q : SecondaryStructure (length b d)) (g : Nat)
    (sk dots : Nat → Nucleotide) (hq : legal (word b d sk dots) Q) :
    (slots Q g).card ≤ min (d g) Q.arcs.card := by
  apply le_min
  · have sub : slots Q g ⊆ Finset.range (d g) := by
      intro t ht
      obtain ⟨i,hi,rfl⟩ := Finset.mem_image.mp ht
      have hg := (Finset.mem_filter.mp (Finset.mem_filter.mp hi).1).2
      have hv := (chart_spec i).1
      cases he : chart b d i with
      | boundary => simp [he, dotGap] at hg
      | dot k u =>
        have eqg : k = g := Option.some.inj (by simpa only [he, dotGap] using hg)
        subst k
        rw [he] at hv
        exact Finset.mem_range.mpr hv.2
    simpa using Finset.card_le_card sub
  · apply Finset.card_image_le.trans
    apply touched_card _ _ Q hq (dots g)
    intro i hi
    have hg := (Finset.mem_filter.mp hi).2
    cases he : chart b d i with
    | boundary => simp [he, dotGap] at hg
    | dot k t =>
      simp [he, dotGap] at hg
      simp [word, he, letter, hg]

private theorem slots_keep {b d} (Q : SecondaryStructure (length b d))
    (i : Fin (length b d)) (hi : Q.positionPaired i) :
    Retained (slots Q) (chart b d i) := by
  cases he : chart b d i with
  | boundary => trivial
  | dot g t =>
    apply Finset.mem_image.mpr
    refine ⟨i, Finset.mem_filter.mpr ⟨Finset.mem_filter.mpr ⟨Finset.mem_univ _, ?_⟩, hi⟩, ?_⟩
    · simp [he, dotGap]
    · simp [he, slot]

abbrev clipped (d : Nat → Nat) (s g : Nat) := min (d g) s

theorem clip_rival {b : Nat} (d : Nat → Nat) (s : Nat) (K : SecondaryStructure b)
    (sk dots : Nat → Nucleotide) (Q : SecondaryStructure (length b d))
    (hq : legal (word b d sk dots) Q) (bound : Q.arcs.card ≤ s)
    (out : ∃ a ∈ Q.arcs, a ∉ (transport (boundaries b d) K).arcs) :
    ∃ R : SecondaryStructure (length b (clipped d s)),
      legal (word b (clipped d s) sk dots) R ∧
      score (word b (clipped d s) sk dots) R = score (word b d sk dots) Q ∧
      ∃ a ∈ R.arcs, a ∉ (transport (boundaries b (clipped d s)) K).arcs := by
  classical
  let U := Finset.univ.filter fun i => Q.positionPaired i
  let src := U.orderEmbOfFin rfl
  have fits (g : Nat) : (slots Q g).card ≤ clipped d s g :=
    (slots_fit Q g sk dots hq).trans (min_le_min_left _ bound)
  obtain ⟨dst, hd⟩ := place_retained U (chart b d) (chart b (clipped d s)) b d
    (clipped d s) (slots Q) (fun i _ => (chart_spec i).1)
    (fun i hi => slots_keep Q i (Finset.mem_filter.mp hi).2) fits
    (fun _ hx => chart_covers hx) (fun i j => (chart_order i j).mpr)
    (fun i j => (chart_order i j).mp)
  apply transfer_rival src dst _ _ _ _ _ _ _ _ hq out
  · intro i
    unfold word
    rw [hd]
    cases chart b d (src i) <;> rfl
  · exact chart_target src dst _ _ _ (skeletonEdge K) _ _
      (layout_target K) (layout_target K) hd
  · intro a ha
    have range_eq : Set.range src = (U : Set _) := U.range_orderEmbOfFin rfl
    constructor
    · change a.left ∈ Set.range src
      rw [range_eq]
      exact Finset.mem_filter.mpr ⟨Finset.mem_univ _, a, ha, a.incident_left⟩
    · change a.right ∈ Set.range src
      rw [range_eq]
      exact Finset.mem_filter.mpr ⟨Finset.mem_univ _, a, ha, a.incident_right⟩

private theorem target_word {b} (d : Nat → Nat) (K : SecondaryStructure b)
    (sk dots : Nat → Nucleotide) :
    (legal (word b d sk dots) (transport (boundaries b d) K) ↔ legal (fun i => sk i) K) ∧
    score (word b d sk dots) (transport (boundaries b d) K) = score (fun i => sk i) K :=
  transport_word _ _ _ _ (fun i => by simp [word, letter])

-- s may be the exact target score or a larger uniform upper bound.
theorem fixed_label_kernel {b} (d : Nat → Nat) (s : Nat) (K : SecondaryStructure b)
    (sk dots : Nat → Nucleotide) (pos : 0 < score (fun i => sk i) K)
    (upper : score (fun i => sk i) K ≤ s) :
    Designs (word b d sk dots) (transport (boundaries b d) K) ↔
    Designs (word b (clipped d s) sk dots) (transport (boundaries b (clipped d s)) K) := by
  let e := clipped d s
  have sub (g : Nat) (_ : g ≤ b) : e g ≤ d g := min_le_left _ _
  constructor
  · intro h
    have hh := layout_deletion sub K _ h
    have eqw : (fun i => word b d sk dots (inclusion e d sub i)) = word b e sk dots := by
      funext i
      simp [word]
    rwa [eqw] at hh
  · intro h
    have large := target_word d K sk dots
    have small := target_word e K sk dots
    have hl := large.1.mpr (small.1.mp h.1)
    refine ⟨hl, ?_⟩
    intro R hr hne
    by_contra! hscore
    obtain ⟨a, ha, hout⟩ := outside_of_rival _ _ _ hl hne hscore
    obtain ⟨Q, _, hqa, _, hq, enough, size⟩ :=
      short_rival _ _ _ hr (large.2.symm ▸ pos) hscore a ha hout
    obtain ⟨R',hr',eqs,a',ha',hout'⟩ :=
      clip_rival d s K sk dots Q hq (size.trans (large.2 ▸ upper)) ⟨a,hqa,hout⟩
    have ne : R' ≠ transport (boundaries b e) K := fun he => hout' (he ▸ ha')
    have low := h.2 R' hr' ne
    rw [eqs, small.2] at low
    rw [large.2] at enough
    exact (not_lt_of_ge enough) low

theorem fixed_label_twice_pairs {b} (d : Nat → Nat) (K : SecondaryStructure b)
    (sk dots : Nat → Nucleotide) (hk : K.arcs.Nonempty) :
    Designs (word b d sk dots) (transport (boundaries b d) K) ↔
    Designs (word b (clipped d (2 * K.arcs.card)) sk dots)
      (transport (boundaries b (clipped d (2 * K.arcs.card))) K) := by
  by_cases hl : legal (fun i => sk i) K
  · have pos : 0 < score (fun i => sk i) K := by
      obtain ⟨a, ha⟩ := hk
      exact (hl a ha).trans_le (Finset.single_le_sum (fun i _ => Nat.zero_le _) ha)
    apply fixed_label_kernel _ _ _ _ _ pos
    calc
      _ ≤ ∑ _a ∈ K.arcs, 2 := by
        apply Finset.sum_le_sum
        intro a _
        change weight (sk a.left) (sk a.right) ≤ 2
        cases sk a.left <;> cases sk a.right <;> decide
      _ = _ := by simp [Nat.mul_comm]
  · have fails (e : Nat → Nat) : ¬ Designs (word b e sk dots) (transport (boundaries b e) K) :=
      fun h => hl ((target_word e K sk dots).1.mp h.1)
    exact iff_of_false (fails _) (fails _)

-- An empty arc set always has an existential designer, even at length zero.
theorem all_A_empty {n} (T : SecondaryStructure n) (empty : T.arcs = ∅) :
    Designs (fun _ => .A) T := by
  constructor
  · intro a ha
    rw [empty] at ha
    exact False.elim (Finset.notMem_empty a ha)
  · intro R hr hne
    exfalso
    apply hne
    apply SecondaryStructure.ext
    rw [empty]
    apply Finset.eq_empty_iff_forall_notMem.mpr
    intro a ha
    have := hr a ha
    exact (by decide : ¬ 0 < weight .A .A) this

def Homogeneous {b d} (w : Sequence (length b d)) : Prop :=
  ∀ g, ∃ c, ∀ i t, chart b d i = .dot g t → w i = c

theorem factor_word {b d} (w : Sequence (length b d)) (h : Homogeneous w) :
    ∃ sk dots, w = word b d sk dots := by
  classical
  let sk (g : Nat) : Nucleotide := if hg : g < b then w (boundaries b d ⟨g,hg⟩) else .A
  refine ⟨sk, fun g => (h g).choose, ?_⟩
  funext i
  cases he : chart b d i with
  | dot g t => simpa only [word, he, letter] using (h g).choose_spec i t he
  | boundary g =>
    have hv := (chart_spec i).1
    rw [he] at hv
    have hg : g < b := hv
    have hi : boundaries b d ⟨g,hg⟩ = i := by
      apply Fin.ext
      change index d (.boundary g) = i.val
      simpa only [he] using (chart_spec i).2
    simp [word, he, letter, sk, hg, hi]

-- Only clipped designers need the gap lemma. The forward direction accepts any word.
theorem existential_kernel_of_homogeneity {b} (d : Nat → Nat) (K : SecondaryStructure b)
    (hom : K.arcs.Nonempty → ∀ w,
      Designs w (transport (boundaries b (clipped d (2 * K.arcs.card))) K) →
      Homogeneous w) :
    (∃ w, Designs w (transport (boundaries b d) K)) ↔
    ∃ v, Designs v (transport (boundaries b (clipped d (2 * K.arcs.card))) K) := by
  constructor
  · rintro ⟨w, hw⟩
    exact ⟨_, layout_deletion (d := clipped d (2 * K.arcs.card))
      (fun _ _ => min_le_left _ _) K w hw⟩
  · rintro ⟨v,hv⟩
    by_cases hk : K.arcs.Nonempty
    · obtain ⟨sk,dots,rfl⟩ := factor_word v (hom hk v hv)
      exact ⟨_, (fixed_label_twice_pairs d K sk dots hk).mpr hv⟩
    · exact ⟨_, all_A_empty _ (by simp [transport, Finset.not_nonempty_iff_eq_empty.mp hk])⟩

-- Local alphabet conclusion once geometric edge exchanges give strict inequalities.
theorem equal_dots_of_no_exchanges (a b x y : Nucleotide)
    (xa : weight x a < weight a b) (xb : weight x b < weight a b)
    (ya : weight y a < weight a b) (yb : weight y b < weight a b)
    (xy : weight x y = 0) : x = y := by
  revert xa xb ya yb xy
  cases a <;> cases b <;> cases x <;> cases y <;> decide

-- Dropping the dot-dot test would incorrectly force C = G next to an AU edge.
example : weight .C .A < weight .A .U ∧ weight .C .U < weight .A .U ∧
    weight .G .A < weight .A .U ∧ weight .G .U < weight .A .U ∧
    weight .C .G = 2 ∧ Nucleotide.C ≠ .G := by decide

#print axioms equal_dots_of_no_exchanges
#print axioms factor_word
#print axioms existential_kernel_of_homogeneity
#print axioms all_A_empty
#print axioms fixed_label_twice_pairs
#print axioms fixed_label_kernel
#print axioms clip_rival
end WeightedGap
