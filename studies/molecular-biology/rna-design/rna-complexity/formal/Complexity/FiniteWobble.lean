import Complexity.Finite

/-!
# The branching window in the two wobble models

The window of a branching face without fillers, for the weight functions of the
wobble models seen through the four automorphisms of Watson--Crick pairing.
-/

set_option autoImplicit false

namespace RNAComplexity

open RNA

theorem br0_wc_pw (a : Nucleotide) : chkBr0 (pw wcWt a) = true := by
  have : pw wcWt a = wcWt := by
    funext x y; cases a <;> cases x <;> cases y <;> rfl
  rw [this]; exact br0_wc

theorem br0_unit : (N4.all fun a => chkBr0 (pw unitWt a)) = true := by decide +kernel
theorem br0_weighted : (N4.all fun a => chkBr0 (pw weightedWt a)) = true := by decide +kernel

theorem br0 {wt : Nucleotide → Nucleotide → ℕ} (hw : wt ∈ W0) (a : Nucleotide) :
    chkBr0 (pw wt a) = true := by
  simp only [W0, List.mem_cons, List.not_mem_nil, or_false] at hw
  rcases hw with rfl | rfl | rfl
  · exact br0_wc_pw a
  · exact List.all_eq_true.1 br0_unit a (mem_N4 a)
  · exact List.all_eq_true.1 br0_weighted a (mem_N4 a)

end RNAComplexity
