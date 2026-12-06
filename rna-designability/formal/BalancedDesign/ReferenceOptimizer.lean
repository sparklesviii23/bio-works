import BalancedDesign.KernelBridge
namespace RNA.Balanced.DotKernel

def gcCount {n : Nat} (w : Sequence n) : Nat :=
  (Finset.univ.filter fun i => w i = .G ∨ w i = .C).card

/-- Largest cardinality of a constant interval, with value zero on the empty word. -/
def longestRun {n : Nat} (w : Sequence n) : Nat :=
  Finset.univ.sup fun i : Fin n => Finset.univ.sup fun j : Fin n =>
    if ∀ k ∈ Finset.Icc i j, w k = w i then (Finset.Icc i j).card else 0

def allWords : (n : Nat) → List (Sequence n)
  | 0 => [Fin.elim0]
  | n+1 => [Nucleotide.A, .C, .G, .U].flatMap fun x => (allWords n).map (Fin.cons x)

private theorem allWords_complete {n : Nat} (w : Sequence n) : w ∈ allWords n := by
  induction n with
  | zero => simp [allWords, Subsingleton.elim w Fin.elim0]
  | succ n ih =>
    apply List.mem_flatMap.mpr
    refine ⟨w 0, by cases w 0 <;> simp, List.mem_map.mpr ⟨Fin.tail w, ih _, ?_⟩⟩
    exact Fin.cons_self_tail w

private def accepts {n : Nat} (T : SecondaryStructure n) (w : Sequence n) :=
  if pairCount T = 0 then decide (UniqueDesigns w T) else capAccepts w T

private theorem accepts_iff {n : Nat} (T : SecondaryStructure n) (w : Sequence n) :
    accepts T w = true ↔ UniqueDesigns w T := by
  unfold accepts
  split
  · simp
  · exact capAccepts_iff w T (by omega)

def candidateList {n : Nat} (T : SecondaryStructure n) (allowed : Nat → Bool) :=
  (allWords n).filter fun w => allowed (gcCount w) && accepts T w

private theorem candidate_iff {n : Nat} {T : SecondaryStructure n} {allowed : Nat → Bool}
    (w : Sequence n) :
    w ∈ candidateList T allowed ↔ allowed (gcCount w) = true ∧ UniqueDesigns w T := by
  simp [candidateList, allWords_complete, accepts_iff]

/-- Exponential reference search. The GC predicate can select one count or a window. -/
def bestDesign {n : Nat} (T : SecondaryStructure n) (allowed : Nat → Bool) :=
  (candidateList T allowed).minOn? longestRun

theorem bestDesign_none_iff {n : Nat} (T : SecondaryStructure n) (allowed : Nat → Bool) :
    bestDesign T allowed = none ↔ ¬ ∃ w : Sequence n, allowed (gcCount w) = true ∧ UniqueDesigns w T := by
  simp only [← candidate_iff]
  unfold bestDesign
  cases h : candidateList T allowed with
  | nil => simp
  | cons x xs => simp [List.minOn?_cons_eq_some_minOn]

theorem bestDesign_optimal {n : Nat} {T : SecondaryStructure n} {allowed : Nat → Bool} {w : Sequence n}
    (picked : bestDesign T allowed = some w) :
    (allowed (gcCount w) = true ∧ UniqueDesigns w T) ∧
      ∀ v : Sequence n, allowed (gcCount v) = true → UniqueDesigns v T → longestRun w ≤ longestRun v := by
  let xs := candidateList T allowed
  change xs.minOn? longestRun = some w at picked
  have eq := List.minOn_eq_of_minOn?_eq_some picked
  refine ⟨(candidate_iff w).mp ?_, ?_⟩
  · rw [← eq]; exact List.minOn_mem
  · intro v gc u
    rw [← eq]
    exact List.apply_minOn_le_of_mem ((candidate_iff v).mpr ⟨gc,u⟩)

#print axioms bestDesign_none_iff
#print axioms bestDesign_optimal
end RNA.Balanced.DotKernel
