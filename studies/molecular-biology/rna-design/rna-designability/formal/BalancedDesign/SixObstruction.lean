import BalancedDesign.RankedCover
namespace RNA.Balanced.Cover
open RNA

/-- This subsumes the identity relabeling and every global WC alphabet symmetry. -/
theorem six_no_relabelled_all_A {w : Sequence 6} (hc : StructureCompatible w six)
    (hb : balanced w) (rename : Nucleotide → Nucleotide) (inj : Function.Injective rename) :
    ¬ ∀ i, ¬ six.positionPaired i → rename (w i) = .A := by
  intro dots
  have eq := (dots 0 (by decide)).trans (dots 3 (by decide)).symm
  exact six_dot_classes hc hb (congrArg gc (inj eq))

#print axioms six_no_relabelled_all_A
end RNA.Balanced.Cover
