/-
Certified masked switches in the Full Turner 2004 model (dangles -d2) at 37 °C: the free word folds into `Ta`; if the sites of a window are forced to be
unpaired (for example because another molecule is bound there), the same word folds into the incompatible structure `Tb`.

* `mask26_switch`: two hairpins, 26 sites, window of 6 sites: `P(Ta | w) ≥ 99.43 %`, `P(Tb | w, mask) ≥ 99.33 %`.
* `mask43_switch`: a three-way junction and two hairpins, 43 sites, window of 5 sites: 97.83 % and 97.75 %.
Author: Pomirleanu Vlad-Andrei
-/
import Switches.CertsMasked
import Switches.CertsMaskedJunction
namespace Switches
open Turner (Base SS)
open FullTurner
set_option maxRecDepth 100000

def mask26_word : List Base := rna! "AGCCACCGCGAGGUGGCAACAUCUCA"

/-- **Masked switch, 26 sites**, mask: the sites 1 to 6. -/
theorem mask26_switch : MaskedSwitch mask26_word (ss! ".((((((....)))))).........") (ss! ".........((((((....)))))).") (Finset.Ico 1 7)
    ((9943 : Nat) / (10000 : Nat)) ((9933 : Nat) / (10000 : Nat)) :=
  maskedSwitch_of_check (c := Certs.maskHp26_free) (d := Certs.maskHp26_bound) (by decide) (by decide) (by decide +kernel) (by decide +kernel)

def mask43_word : List Base := rna! "AGCCCCAGGCGCCUCGGCGCCGGUCUCUGGUGAGACAGGGGCC"
def mask43_free : SS := ss! ".(((((.(((((....))))).(((((....))))).)))))."
def mask43_bound : SS := ss! ".......(((((....)))))((((((((......))))))))"

private theorem mask43_mc : probCheck (full mask43_word) mask43_word.length mask43_free 9783 10000 Certs.maskJunction43_free = true := by decide +kernel
private theorem mask43_mc' : probCheck (windowed mask43_word 1 6) mask43_word.length mask43_bound 9775 10000 Certs.maskJunction43_bound = true := by
  decide +kernel

/-- **Masked switch, 43 sites**, mask: the sites 1 to 5, the 5' strand of the closing stem. -/
theorem mask43_switch : MaskedSwitch mask43_word mask43_free mask43_bound (Finset.Ico 1 6) ((9783 : Nat) / (10000 : Nat)) ((9775 : Nat) / (10000 : Nat)) :=
  maskedSwitch_of_check (by decide) (by decide) mask43_mc mask43_mc'

/-- Both switches exceed 95 % in both states. -/
theorem masked_switches_95 :
    MaskedSwitch mask26_word (ss! ".((((((....)))))).........") (ss! ".........((((((....)))))).") (Finset.Ico 1 7) (95 / 100) (95 / 100) ∧
    MaskedSwitch mask43_word mask43_free mask43_bound (Finset.Ico 1 6) (95 / 100) (95 / 100) := by
  have h1 := mask26_switch
  have h2 := mask43_switch
  exact ⟨⟨h1.sites, h1.incompatible, le_trans (by norm_num) h1.free, le_trans (by norm_num) h1.bound⟩,
    ⟨h2.sites, h2.incompatible, le_trans (by norm_num) h2.free, le_trans (by norm_num) h2.bound⟩⟩

end Switches
