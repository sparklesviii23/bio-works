import BalancedDesign.Stack
/-!
Exact balanced-design theorem for the p-stack, built on the definitions `stack`,
`stackArc` and `stackWord` of `Stack.lean`.
* `stack_gc_total`: every compatible word of the p-stack has GC = 2 * (GC on the 5' strand).
* `stack_unbalanced`: a compatible balanced (40–60% GC) word forces p ∉ {1,3}.
* `stack_exact`: a balanced, run-1 unique design exists iff p ∉ {1,3}
  (the converse direction is `stack_balanced_design`).
-/
namespace RNA.Balanced.Cover
open RNA

theorem gc_comp (x : Nucleotide) : gc x.comp = gc x := by cases x <;> rfl

/-- GC indicator of `w` extended by zero to all naturals. -/
def gcExt (p : Nat) (w : Sequence (p+p)) (i : Nat) : Nat :=
  if h : i < p+p then gc (w ⟨i,h⟩) else 0

theorem sum_eq_range (p : Nat) (w : Sequence (p+p)) :
    ∑ i, gc (w i) = ∑ i ∈ Finset.range (p+p), gcExt p w i := by
  rw [← Fin.sum_univ_eq_sum_range]
  apply Finset.sum_congr rfl
  intro i _
  simp [gcExt, i.isLt]

theorem gc_partner {p : Nat} {w : Sequence (p+p)} (hc : StructureCompatible w (stack p))
    (i : Nat) (hi : i < p) : gcExt p w (p+p-1-i) = gcExt p w i := by
  have h := hc (stackArc p ⟨i,hi⟩) (Finset.mem_image.mpr ⟨_, Finset.mem_univ _, rfl⟩)
  simp only [compatible_iff_eq_comp, stackArc] at h
  simp only [gcExt, show p+p-1-i < p+p by omega, show i < p+p by omega, dite_true, h, gc_comp]

theorem stack_gc_total {p : Nat} {w : Sequence (p+p)} (hc : StructureCompatible w (stack p)) :
    ∑ i, gc (w i) = 2 * ∑ i ∈ Finset.range p, gcExt p w i := by
  have hrefl : ∑ x ∈ Finset.range p, gcExt p w (p + x) = ∑ x ∈ Finset.range p, gcExt p w x := by
    rw [← Finset.sum_range_reflect (fun x => gcExt p w (p + x)) p]
    apply Finset.sum_congr rfl
    intro j hj
    have hj := Finset.mem_range.mp hj
    show gcExt p w (p + (p - 1 - j)) = gcExt p w j
    rw [show p + (p - 1 - j) = p+p-1-j by omega]
    exact gc_partner hc j hj
  rw [sum_eq_range, Finset.sum_range_add, hrefl, two_mul]

/-- Structural obstruction: balanced compatible words of the p-stack force p ∉ {1,3}. -/
theorem stack_unbalanced {p : Nat} {w : Sequence (p+p)} (hc : StructureCompatible w (stack p))
    (hb : balanced w) : p ≠ 1 ∧ p ≠ 3 := by
  unfold balanced at hb
  rw [stack_gc_total hc] at hb
  omega

/-- Exact stack theorem: balanced, run-1 unique design exists iff p ∉ {1,3}. -/
theorem stack_exact (p : Nat) :
    (∃ w, UniqueDesigns w (stack p) ∧ balanced w ∧ runOne w) ↔ p ≠ 1 ∧ p ≠ 3 := by
  constructor
  · rintro ⟨w, hu, hb, -⟩
    exact stack_unbalanced hu.1 hb
  · rintro ⟨h1, h3⟩
    exact ⟨_, stack_balanced_design p (by omega)⟩

/-- Even without uniqueness or run constraints, p ∈ {1,3} stacks have no balanced word. -/
theorem stack_balanced_iff (p : Nat) :
    (∃ w, StructureCompatible w (stack p) ∧ balanced w) ↔ p ≠ 1 ∧ p ≠ 3 :=
  ⟨fun ⟨_, hc, hb⟩ => stack_unbalanced hc hb,
   fun h => let ⟨w, hu, hb, _⟩ := (stack_exact p).2 h; ⟨w, hu.1, hb⟩⟩

#print axioms stack_gc_total
#print axioms stack_unbalanced
#print axioms stack_exact
#print axioms stack_balanced_iff
end RNA.Balanced.Cover
