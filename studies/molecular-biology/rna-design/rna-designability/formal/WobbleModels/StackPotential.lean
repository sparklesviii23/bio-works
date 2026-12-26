import WobbleModels.UnweightedKernel
import RNA.NoTie
namespace SixPair.StackPotential
open RNA WeightedGap
variable {n : Nat}

private def mark (w : Sequence n) (x : Nucleotide) (i : Fin n) : Nat :=
  if w i = x then 1 else 0

private theorem eq_pair (a b : Nucleotide) (h : weight a b = 2) :
    (if a = .A then 1 else 0 : Nat) + (if b = .A then 1 else 0) =
    (if a = .U then 1 else 0) + (if b = .U then 1 else 0) := by
  revert h
  cases a <;> cases b <;> decide

def countIn (w : Sequence n) (s : Finset (Fin n)) (x : Nucleotide) :=
  ∑ i : Fin n, if i ∈ s then mark w x i else 0

private theorem terms {w : Sequence n} {R : SecondaryStructure n} (nr : Normal w R)
    (s : Finset (Fin n)) (closed : ∀ a ∈ R.arcs, a.left ∈ s ↔ a.right ∈ s) :
    (∑ a ∈ R.arcs, ((if a.left ∈ s then mark w .A a.left else 0) +
      (if a.right ∈ s then mark w .A a.right else 0))) =
    ∑ a ∈ R.arcs, ((if a.left ∈ s then mark w .U a.left else 0) +
      (if a.right ∈ s then mark w .U a.right else 0)) := by
  apply Finset.sum_congr rfl
  intro a ha
  by_cases h : a.left ∈ s
  · simpa only [if_pos h,if_pos ((closed a ha).mp h),mark] using
      (eq_pair _ _ (nr.1 a ha))
  · simp [h,mt (closed a ha).mpr h]

private theorem balance {w : Sequence n} {R : SecondaryStructure n} (nr : Normal w R)
    (free : ∀ i, ¬ R.positionPaired i → w i = .C)
    (s : Finset (Fin n)) (closed : ∀ a ∈ R.arcs, a.left ∈ s ↔ a.right ∈ s) :
    countIn w s .A = countIn w s .U := by
  unfold countIn
  rw [account R,account R (fun i => if i ∈ s then mark w .U i else 0),terms nr s closed]
  congr 1
  apply Finset.sum_congr rfl
  intro i hi
  simp [mark, free i (Finset.mem_filter.mp hi).2]

private theorem free_C {w : Sequence n} {T R : SecondaryStructure n}
    (nt : Normal w T) (nr : Normal w R) (dots : ∀ i, ¬ T.positionPaired i → w i = .C) :
    ∀ i, ¬ R.positionPaired i → w i = .C := by
  have bal := balance nt dots Finset.univ (by simp)
  unfold countIn at bal
  rw [account R,account R (fun i => if i ∈ Finset.univ then mark w .U i else 0),
    terms nr _ (by simp)] at bal
  simp only [Finset.mem_univ,if_true,Nat.add_right_inj] at bal
  have zeroU : ∀ i ∈ Finset.univ.filter (fun j => ¬ R.positionPaired j), mark w .U i = 0 := by
    intro i hi
    have := nr.2 _ (Finset.mem_filter.mp hi).2
    cases h : w i <;> simp_all [mark,light]
  rw [Finset.sum_eq_zero zeroU] at bal
  intro i hi
  have hA := (Finset.sum_eq_zero_iff_of_nonneg (fun _ _ => Nat.zero_le _)).mp bal i (by simp [hi])
  have := nr.2 _ hi
  cases h : w i <;> simp_all [mark,light]

private theorem compatible_normal {w : Sequence n} {T : SecondaryStructure n}
    (nt : Normal w T) : StructureCompatible w T := by
  have h (x y : Nucleotide) (p : weight x y = 2) : Compatible x y := by
    revert p
    cases x <;> cases y <;> decide
  exact fun a ha => h _ _ (nt.1 a ha)

def interior (a : Arc n) := Finset.univ.filter (StrictlyInside a)

private theorem closed_inside {R : SecondaryStructure n} {a : Arc n} (ha : a ∈ R.arcs) :
    ∀ b ∈ R.arcs, b.left ∈ interior a ↔ b.right ∈ interior a := by
  intro b hb
  simp only [interior,Finset.mem_filter,Finset.mem_univ,true_and]
  constructor
  · intro h
    exact positionPartner_strictlyInside_of_enclosing_arc ha h ⟨b,hb,Or.inl ⟨rfl,rfl⟩⟩
  · intro h
    exact positionPartner_strictlyInside_of_enclosing_arc ha h ⟨b,hb,Or.inr ⟨rfl,rfl⟩⟩

/-- All potential C-dot/G edges have nonzero AU imbalance on their open interval. -/
def SeparatedAU (w : Sequence n) (T : SecondaryStructure n) : Prop :=
  ∀ a : Arc n, ((¬ T.positionPaired a.left ∧ w a.right = .G) ∨
      (¬ T.positionPaired a.right ∧ w a.left = .G)) →
    countIn w (interior a) .A ≠ countIn w (interior a) .U

private theorem designs_of_avoidance {w : Sequence n} {T : SecondaryStructure n}
    (nt : Normal w T) (dots : ∀ i, ¬ T.positionPaired i → w i = .C)
    (loc : LocallyDistinct T w)
    (avoid : ∀ (R : SecondaryStructure n), Normal w R → ∀ a ∈ R.arcs,
      ¬ ((¬ T.positionPaired a.left ∧ w a.right = .G) ∨
         (¬ T.positionPaired a.right ∧ w a.left = .G))) : Designs w T := by
  refine ⟨fun a ha => by rw [nt.1 a ha]; decide, ?_⟩
  intro R hr hne
  by_contra! hsize
  have nr := (saturated_iff nt hr).mp hsize
  have tied : pairCount R = pairCount T := (normal_lights nr).symm.trans (normal_lights nt)
  have noDot : unpairedPositionSet T ⊆ unpairedPositionSet R := by
    intro i hi
    rw [mem_unpairedPositionSet] at hi ⊢
    rintro ⟨a,ha,h | h⟩
    · subst i
      have cp := compatible_normal nr a ha
      rw [compatible_iff_eq_comp,dots _ hi] at cp
      exact avoid R nr a ha (Or.inl ⟨hi,cp⟩)
    · subst i
      have cp := compatible_symm (compatible_normal nr a ha)
      rw [compatible_iff_eq_comp,dots _ hi] at cp
      exact avoid R nr a ha (Or.inr ⟨hi,cp⟩)
  have same : unpairedPositionSet R = unpairedPositionSet T := by
    symm
    apply Finset.eq_of_subset_of_card_le noDot
    rw [unpairedPositionSet_card_eq_targetUnpairedCount,unpairedPositionSet_card_eq_targetUnpairedCount,
      targetUnpairedCount_eq_of_pairCount_eq R T tied]
  apply hne
  apply eq_target_of_competitorPairedRestriction_eq T R same
  apply saturated_unique_of_localDistinctness (targetPairedRestriction T) (pairedRestrictedSequence T w)
  · exact saturatedStructure_targetPairedRestriction T
  · exact structureCompatible_targetPairedRestriction T w (compatible_normal nt)
  · exact locallyDistinct_targetPairedRestriction T w loc
  · exact saturatedStructure_competitorPairedRestriction T R same
  · exact structureCompatible_competitorPairedRestriction T R same w (compatible_normal nr)

theorem designs_of_separatedAU {w : Sequence n} {T : SecondaryStructure n}
    (nt : Normal w T) (dots : ∀ i, ¬ T.positionPaired i → w i = .C)
    (loc : LocallyDistinct T w) (sep : SeparatedAU w T) : Designs w T := by
  apply designs_of_avoidance nt dots loc
  intro R nr a ha candidate
  exact sep a candidate (balance nr (free_C nt nr dots) _ (closed_inside ha))

def exterior (a : Arc n) :=
  Finset.univ.filter (fun i => i < a.left ∨ a.right < i)

private theorem closed_outside {R : SecondaryStructure n} {a : Arc n} (ha : a ∈ R.arcs) :
    ∀ b ∈ R.arcs, b.left ∈ exterior a ↔ b.right ∈ exterior a := by
  intro b hb
  by_cases same : a = b
  · subst b
    simp [exterior,not_lt_of_ge a.ordered.le]
  have away (x : Fin n) (hx : b.Incident x) : ¬ a.Incident x :=
    fun h => same (R.eq_of_mem_of_incident ha hb h hx)
  have hl := away _ b.incident_left
  have hr := away _ b.incident_right
  have eqn := closed_inside ha b hb
  simp only [interior,exterior,Finset.mem_filter,Finset.mem_univ,true_and,StrictlyInside] at eqn ⊢
  unfold Arc.Incident at hl hr
  omega

private theorem gc_budget {w : Sequence n} {R : SecondaryStructure n} (nr : Normal w R)
    (s : Finset (Fin n)) (closed : ∀ a ∈ R.arcs, a.left ∈ s ↔ a.right ∈ s) :
    countIn w s .G ≤ countIn w s .C := by
  have gc (a b : Nucleotide) (h : weight a b = 2) :
      (if a = .G then 1 else 0 : Nat) + (if b = .G then 1 else 0) =
      (if a = .C then 1 else 0) + (if b = .C then 1 else 0) := by
    revert h
    cases a <;> cases b <;> decide
  unfold countIn
  rw [account R,account R (fun i => if i ∈ s then mark w .C i else 0)]
  apply Nat.add_le_add
  · apply Finset.sum_le_sum
    intro a ha
    by_cases h : a.left ∈ s
    · simp only [if_pos h,if_pos ((closed a ha).mp h)]
      exact (gc _ _ (nr.1 a ha)).le
    · simp [h,mt (closed a ha).mpr h]
  · apply Finset.sum_le_sum
    intro i hi
    have := nr.2 _ (Finset.mem_filter.mp hi).2
    by_cases h : i ∈ s <;> cases hw : w i <;> simp_all [mark,light]

/-- Every putative dot/G chord has at least one open side that cannot be saturated. -/
def PC2 (w : Sequence n) (T : SecondaryStructure n) : Prop :=
  ∀ a : Arc n, ((¬ T.positionPaired a.left ∧ w a.right = .G) ∨
      (¬ T.positionPaired a.right ∧ w a.left = .G)) →
    ∃ s ∈ [interior a,exterior a],
      countIn w s .A ≠ countIn w s .U ∨ countIn w s .C < countIn w s .G

theorem designs_of_PC2 {w : Sequence n} {T : SecondaryStructure n}
    (nt : Normal w T) (dots : ∀ i, ¬ T.positionPaired i → w i = .C)
    (loc : LocallyDistinct T w) (pc : PC2 w T) : Designs w T := by
  apply designs_of_avoidance nt dots loc
  intro R nr a ha candidate
  obtain ⟨s,hs,conflict⟩ := pc a candidate
  have close : ∀ b ∈ R.arcs, b.left ∈ s ↔ b.right ∈ s := by
    simp only [List.mem_cons,List.mem_nil_iff,or_false] at hs
    rcases hs with rfl | rfl
    · exact closed_inside ha
    · exact closed_outside ha
  exact conflict.elim (fun h => h (balance nr (free_C nt nr dots) _ close))
    (Nat.not_lt_of_ge (gc_budget nr _ close))

/-- Transfer a necessary predicate on rival G chords to a design certificate. -/
theorem designs_of_G_filter {w : Sequence n} {T : SecondaryStructure n}
    (nt : Normal w T) (dots : ∀ i, ¬ T.positionPaired i → w i = .C)
    (loc : LocallyDistinct T w) (P : Arc n → Prop)
    (keep : ∀ (R : SecondaryStructure n), Normal w R →
      ∀ a ∈ R.arcs, (w a.left = .G ∨ w a.right = .G) → P a)
    (safe : ∀ a, P a → T.positionPaired a.left ∧ T.positionPaired a.right) :
    Designs w T := by
  apply designs_of_avoidance nt dots loc
  intro R nr a ha cand
  rcases cand with ⟨hl,hr⟩ | ⟨hr,hl⟩
  · exact hl (safe a (keep R nr a ha (Or.inr hr))).1
  · exact hr (safe a (keep R nr a ha (Or.inl hl))).2

theorem balanced_rival_arc {w : Sequence n} {T R : SecondaryStructure n}
    (nt : Normal w T) (dots : ∀ i, ¬ T.positionPaired i → w i = .C)
    (nr : Normal w R) {a : Arc n} (ha : a ∈ R.arcs) :
    countIn w (interior a) .A = countIn w (interior a) .U :=
  balance nr (free_C nt nr dots) _ (closed_inside ha)

#print axioms designs_of_separatedAU
#print axioms designs_of_PC2
end SixPair.StackPotential
