import BalancedDesign.PairFree
namespace RNA.Balanced.Compressed
open DotKernel
variable {n : Nat}

/-- Encode the pair-free formula or use the capped weighted interval DP and
face-pruned candidates. GC and run are evaluated on original-length words. -/
def optimize (T : SecondaryStructure n) (allowed : Nat → Bool) : Option (Sequence n) :=
  if pairCount T = 0 then PairFree.optimum n allowed else FaceSearch.faceOptimum T allowed

private theorem eq_empty {T : SecondaryStructure n} (h : pairCount T = 0) :
    T = SecondaryStructure.empty n :=
  SecondaryStructure.ext (Finset.card_eq_zero.mp h)

theorem optimize_value (T : SecondaryStructure n) (allowed : Nat → Bool) :
    (optimize T allowed).map longestRun = (bestDesign T allowed).map longestRun := by
  unfold optimize
  split
  · rename_i h
    rw [eq_empty h]
    exact PairFree.optimum_value n allowed
  · exact FaceSearch.faceOptimum_value T allowed

theorem optimize_none_iff (T : SecondaryStructure n) (allowed : Nat → Bool) :
    optimize T allowed = none ↔
      ¬ ∃ w : Sequence n, allowed (gcCount w) = true ∧ UniqueDesigns w T := by
  rw [← bestDesign_none_iff]
  have h := optimize_value T allowed
  cases ho : optimize T allowed <;> cases hb : bestDesign T allowed <;> simp_all

theorem optimize_spec {T : SecondaryStructure n} {allowed : Nat → Bool} {v : Sequence n}
    (picked : optimize T allowed = some v) :
    (allowed (gcCount v) = true ∧ UniqueDesigns v T) ∧
      ∀ w : Sequence n, allowed (gcCount w) = true → UniqueDesigns w T →
        longestRun v ≤ longestRun w := by
  unfold optimize at picked
  split at picked
  · rename_i h
    rw [eq_empty h]
    exact PairFree.optimum_spec picked
  · obtain ⟨⟨_, gc, unique⟩, minimal⟩ := FaceSearch.faceOptimum_spec picked
    exact ⟨⟨gc, unique⟩, minimal⟩

theorem optimize_run_cap_iff (T : SecondaryStructure n) (allowed : Nat → Bool) (r : Nat) :
    ((optimize T allowed).map longestRun).any (fun c => decide (c ≤ r)) = true ↔
      ∃ w : Sequence n, allowed (gcCount w) = true ∧ UniqueDesigns w T ∧ longestRun w ≤ r := by
  cases h : optimize T allowed with
  | none =>
    have impossible := (optimize_none_iff T allowed).mp h
    simp only [Option.map_none, Option.any_none, Bool.false_eq_true, false_iff]
    rintro ⟨w, gc, unique, _⟩
    exact impossible ⟨w, gc, unique⟩
  | some v =>
    have spec := optimize_spec h
    simp only [Option.map_some, Option.any_some, decide_eq_true_eq]
    exact ⟨fun run => ⟨v, spec.1.1, spec.1.2, run⟩,
      fun ⟨w, gc, unique, run⟩ => (spec.2 w gc unique).trans run⟩

/-- 40–60% inclusive, with the density test restricted to nonempty words. -/
def balanced (n g : Nat) : Bool := decide (0 < n ∧ 2*n ≤ 5*g ∧ 5*g ≤ 3*n)

def optimizeBalanced (T : SecondaryStructure n) := optimize T (balanced n)

#print axioms optimize_value
#print axioms optimize_none_iff
#print axioms optimize_spec
#print axioms optimize_run_cap_iff
end RNA.Balanced.Compressed
