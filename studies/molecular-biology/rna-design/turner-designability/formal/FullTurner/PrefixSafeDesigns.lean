/-
Certified co-transcriptionally safe designs in the Full Turner 2004 model at 37 °C.

For each word `w` and target `T` the theorem `PrefixSafe w T p q` states: the target has probability at least `p` at full length, and for every
`k = 0, …, n` the structures of the transcribed prefix `w[0..k-1]` whose pairs all belong to `T` have together probability at least `q`.  Every wrong structure
therefore stays below `1 - q` during the whole synthesis (`PrefixSafe.no_trap`).

The junction is the target with the strongest conflict between the two demands, see `../KINETICS_AND_ROBUST_RESULTS.md`; its certificate is in
`PrefixSafeJunction.lean`.
Author: Pomirleanu Vlad-Andrei
-/
import FullTurner.CertsSafe
import FullTurner.PrefixSafeJunction
namespace FullTurner
open Turner (Base SS)
set_option maxRecDepth 100000

def hairpin18T : SS := ss! ".((((((....))))))."
def bulge23 : SS := ss! ".((((.((((....))))))))."
def loop24 : SS := ss! ".((((.((((....)))).))))."
def loop26 : SS := ss! ".((((..((((....))))..))))."

def hairpin18_word : List Base := rna! "AGCGGCCGAAAGGCCGCA"
def bulge23_word : List Base := rna! "AGCUGAGUCCUAAUGGACCAGCA"
def loop24_word : List Base := rna! "AGCCGGGAUCAAUAGAUCGCGGCA"
def loop26_word : List Base := rna! "AGAUCUUGGCCUUAUGGCCUUGAUCA"

/-- Hairpin with a GNRA tetraloop, 18 sites: `P ≥ 99.69 %`, native structures at least 96.6 % for all prefixes. -/
theorem hairpin18_safe : PrefixSafe hairpin18_word hairpin18T ((9969 : Nat) / (10000 : Nat)) ((966 : Nat) / (1000 : Nat)) :=
  prefixSafe_of_check (c := Certs.safeHairpin18_mc) (b := 104) (l := Certs.safeHairpin18_ladder) (by decide +kernel) (by decide) (by decide +kernel)

/-- Stem with a bulge, 23 sites: `P ≥ 99.48 %`, native structures at least 95.4 % for all prefixes. -/
theorem bulge23_safe : PrefixSafe bulge23_word bulge23 ((9948 : Nat) / (10000 : Nat)) ((954 : Nat) / (1000 : Nat)) :=
  prefixSafe_of_check (c := Certs.safeBulge23_mc) (b := 96) (l := Certs.safeBulge23_ladder) (by decide +kernel) (by decide) (by decide +kernel)

/-- `1 x 1` internal loop, 24 sites: `P ≥ 99.18 %`, native structures at least 96.4 % for all prefixes. -/
theorem loop24_safe : PrefixSafe loop24_word loop24 ((9918 : Nat) / (10000 : Nat)) ((964 : Nat) / (1000 : Nat)) :=
  prefixSafe_of_check (c := Certs.safeLoop24_mc) (b := 104) (l := Certs.safeLoop24_ladder) (by decide +kernel) (by decide) (by decide +kernel)

/-- `2 x 2` internal loop, 26 sites: `P ≥ 99.43 %`, native structures at least 95.1 % for all prefixes. -/
theorem loop26_safe : PrefixSafe loop26_word loop26 ((9943 : Nat) / (10000 : Nat)) ((951 : Nat) / (1000 : Nat)) :=
  prefixSafe_of_check (c := Certs.safeLoop26_mc) (b := 104) (l := Certs.safeLoop26_ladder) (by decide +kernel) (by decide) (by decide +kernel)

end FullTurner
