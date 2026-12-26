import WobbleModels.UnweightedKernel
namespace SixPair.WeightedPairs
open RNA WeightedGap
variable {n : Nat}

/-- Change only the G endpoint of each target wobble. -/
noncomputable def word (T : SecondaryStructure n) (w : Sequence n) (i : Fin n) : Nucleotide :=
  if T.positionPaired i then normalize T w i else w i

private def step (x y : Nucleotide) : Prop := x = y ∨ (x = .G ∧ y = .A)
private instance (x y : Nucleotide) : Decidable (step x y) := by unfold step; infer_instance
private def charge (x y : Nucleotide) := if x = y then 0 else 1

private theorem each (T : SecondaryStructure n) (w : Sequence n) (i : Fin n) :
    step (w i) (word T w i) := by
  by_cases h : T.positionPaired i
  · simp only [word, ite_eq_left h, normalize, dite_eq_left h]
    generalize (if i = h.choose.left then w h.choose.right else w h.choose.left) = b
    cases w i <;> cases b <;> decide
  · simp [word,h,step]

private theorem budget (x y a b : Nucleotide) (ha : step x a) (hb : step y b) :
    (0 < weight a b → 0 < weight x y) ∧
    weight a b ≤ weight x y + (charge x a + charge y b) ∧
    (weight a b = 2 → weight a b = weight x y + (charge x a + charge y b)) := by
  revert ha hb
  cases x <;> cases y <;> cases a <;> cases b <;> decide

theorem on_target (T : SecondaryStructure n) (w : Sequence n) (ht : legal w T)
    (a : Arc n) (ha : a ∈ T.arcs) : edge (word T w) a = 2 := by
  have l : T.positionPaired a.left := ⟨a,ha,a.incident_left⟩
  have r : T.positionPaired a.right := ⟨a,ha,a.incident_right⟩
  simpa only [edge,word,ite_eq_left l,ite_eq_left r] using (normalize_normal T w ht).1 a ha

theorem preserves (T : SecondaryStructure n) (w : Sequence n) (design : WeightedGap.Designs w T) :
    WeightedGap.Designs (word T w) T := by
  let v := word T w
  let cost := fun i => charge (w i) (v i)
  let inc := fun (a : Arc n) => cost a.left + cost a.right
  have bound (a : Arc n) := budget _ _ _ _ (each T w a.left) (each T w a.right)
  have increase (a : Arc n) (ha : a ∈ T.arcs) : edge v a = edge w a + inc a :=
    (bound a).2.2 (on_target T w design.1 a ha)
  have freeZero : ∀ i ∈ Finset.univ.filter (fun i => ¬ T.positionPaired i), cost i = 0 := by
    intro i hi
    simp [cost,v,word,(Finset.mem_filter.mp hi).2,charge]
  have target : score v T = score w T + ∑ i, cost i := by
    rw [account T cost, Finset.sum_eq_zero freeZero, add_zero]
    unfold score
    rw [Finset.sum_congr rfl increase, Finset.sum_add_distrib]
  refine ⟨fun a ha => by rw [on_target T w design.1 a ha]; decide, ?_⟩
  intro R legalV different
  have legalW : legal w R := fun a ha => (bound a).1 (legalV a ha)
  have original := design.2 R legalW different
  have accounted := account R cost
  have limiting : score v R ≤ score w R + ∑ a ∈ R.arcs, inc a := by
    unfold score
    rw [← Finset.sum_add_distrib]
    exact Finset.sum_le_sum (fun a _ => (bound a).2.1)
  change (∑ i, cost i) = (∑ a ∈ R.arcs, inc a) + _ at accounted
  change score v R < score v T
  omega

theorem wc_target_iff (T : SecondaryStructure n) :
    (∃ w, WeightedGap.Designs w T) ↔
    ∃ v, WeightedGap.Designs v T ∧ ∀ a ∈ T.arcs, edge v a = 2 := by
  constructor
  · rintro ⟨w,h⟩
    exact ⟨word T w,preserves T w h,on_target T w h.1⟩
  · rintro ⟨v,h,_⟩; exact ⟨v,h⟩

#print axioms wc_target_iff
end SixPair.WeightedPairs
