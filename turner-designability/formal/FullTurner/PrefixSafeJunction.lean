/-
A co-transcriptionally safe word for the three-way junction with 43 sites.  (Separate module, to keep the memory of the kernel small.)
Author: Pomirleanu Vlad-Andrei
-/
import FullTurner.CertsSafeJunction
import FullTurner.BoltzmannDesigns
namespace FullTurner
open Turner (Base SS)
set_option maxRecDepth 100000

def junction_word : List Base := rna! "ACACCCAGCCACGAAAGUGGCAGCACCGAAAGGUGCAGGGUGG"

private theorem junction_full : probCheck (full junction_word) junction_word.length junction43 9853 10000 Certs.safeJunction_mc = true := by decide +kernel

private theorem junction_prefixes : ladderCheck junction_word junction43 911 1000 128 Certs.safeJunction_mc.V 0 Certs.safeJunction_ladder = true := by decide +kernel

/-- The three-way junction: at full length `P ≥ 98.53 %`, and native structures have at least 91.1 % after every number of letters. -/
theorem junction_safe : PrefixSafe junction_word junction43 ((9853 : Nat) / (10000 : Nat)) ((911 : Nat) / (1000 : Nat)) :=
  prefixSafe_of_check junction_full (by decide) junction_prefixes

/-- `P(T | w) ≥ 98.53 %`. -/
theorem junction_prob : (9853 : ℝ) / 10000 ≤ P junction43 junction_word := by have := junction_safe.full_length; norm_num at this ⊢; exact this

end FullTurner
