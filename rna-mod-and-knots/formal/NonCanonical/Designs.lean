/-
Theorem NC2: certified designs with 3D-compatible non-canonical loop modules (non-canonical-aware model = Full Turner 2004).

* `nc2_tandemGA`: a helix interrupted by a tandem sheared G·A (2 x 2 loop, both strands 5'-G A-3'): unique optimum, `P ≥ 99.74 %`.
* `nc2_kinkTurn`: a kink-turn-like 5 x 2 internal loop (bulge of three sites, then the tandem sheared G·A, A·G that opens the
  non-canonical stem): unique optimum, `P ≥ 99.57 %`.
Author: Pomirleanu Vlad-Andrei
-/
import NonCanonical.CertsNC
namespace NonCanonical
open Turner (Base SS)
set_option maxRecDepth 100000

def gaWord : List Base := rna! "AGGCGGACCGCCUCGGCGGGACGCCA"
def gaTarget : SS := ss! ".((((..((((....))))..))))."

def ktWord : List Base := rna! "AGGGCGAAGACCGCUACGGCGGGAGCCCA"
def ktTarget : SS := ss! ".((((.....((((....))))..))))."

theorem nc2_modules : tandemGA gaWord 4 21 7 18 = true ∧ kinkTurn ktWord 4 24 10 21 = true := by decide

/-- **NC2, tandem sheared G·A.** -/
theorem nc2_tandemGA : Certified (typed gaWord) gaWord.length gaTarget (ss! "..(((..((((....))))..)))..") (-1980) 380 9974 10000 :=
  certified Certs.nc2_ga_dp Certs.nc2_ga_mc (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-- **NC2, kink-turn-like loop.** -/
theorem nc2_kinkTurn : Certified (typed ktWord) ktWord.length ktTarget (ss! "..(((.....((((....))))..)))..") (-1590) 380 9957 10000 :=
  certified Certs.nc2_kt_dp Certs.nc2_kt_mc (by decide +kernel) (by decide +kernel) (by decide +kernel)

end NonCanonical
