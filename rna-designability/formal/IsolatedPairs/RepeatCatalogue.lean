import IsolatedPairs.ChainAntichain
import IsolatedPairs.PrefixDesign
import IsolatedPairs.ChartEligibility
open RNA RepeatWall GapBasis ChainAntichain ChartEligibility
namespace RepeatCatalogue

theorem cyclic_antichain :
    ∃ (size : Nat → Nat) (family : ∀ k, SecondaryStructure (size k)),
      StrictMono size ∧ (∀ k, Minimal (family k)) ∧
      ∀ i j, i ≠ j → ¬ RecutOccurs (family i) (family j) := by
  obtain ⟨seq,grows,_⟩ := PrefixDesign.antichain
  apply indexed_antichain
  intro b
  have large (j : Nat) : j ≤ (seq j).n := by
    induction j with
    | zero => omega
    | succ j ih =>
      have lt := grows (Nat.lt_succ_self j)
      change (seq j).n < (seq (j+1)).n at lt
      omega
  exact ⟨_,lt_of_lt_of_le (Nat.lt_succ_self b) (large (b+1)),_,(seq (b+1)).minimal⟩

/-- No bounded catalogue of fixed re-cut gap patterns characterizes the
original motif-free domain with at least one maximal helix of length one. -/
theorem no_bounded (forbidden : {m : Nat} → SecondaryStructure m → Prop)
    (b : Nat) (bounded : ∀ {m}, ∀ S : SecondaryStructure m, forbidden S → m ≤ b) :
    ¬ (∀ {n}, ∀ T : SecondaryStructure n, Eligible T →
      (Designable T ↔ ∀ {m}, ∀ S : SecondaryStructure m, forbidden S → ¬ RecutOccurs S T)) := by
  apply no_bounded_catalogue Eligible forbidden _ b bounded
  intro bound
  let r := 2*(bound+1)
  have size : 2 ≤ r := by dsimp [r]; omega
  have neg : ¬ Designable (target r) := by
    simpa only [r,Nat.mul_succ] using RepeatWindows.undesignable (2*bound)
  have posA := PrefixDesign.chart (bound+1)
  have posB := SuffixDesign.chart (bound+1)
  let W := wall (target r) neg posA posB shell_mem
  refine ⟨_,target r,ChartEligibility.full r size,neg,?_⟩
  intro m small S occurrence
  have wide : bound < r := by dsimp [r]; omega
  have factor := short_factors (T := target r) (omitCenter r) (omitExterior r)
    (shell (r := r)) W.distinct shell_mem W.separates wide small occurrence
  rcases factor with first | second
  · exact ⟨_,_,ChartEligibility.prefixChart r size,posA,first⟩
  · exact ⟨_,_,ChartEligibility.suffixChart r size,posB,second⟩

#print axioms cyclic_antichain
#print axioms no_bounded
end RepeatCatalogue
