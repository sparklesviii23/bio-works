/-
Theorem NC1: two-way separation of the canonical-only and the non-canonical-aware models.

(a) `nc1a`: a target with a tandem sheared G·A internal loop is a certified design of the non-canonical-aware model
    (`P ≥ 98.13 %`) and is not even the unique optimum of the canonical-only model.
(b) `nc1b`: a hairpin that is a certified design of the canonical-only model (`P ≥ 95.24 %`) is broken in the
    non-canonical-aware model: the unique optimum there contains a 2 x 2 internal loop whose first mismatches are a U·U pair
    and a sheared G·A pair; in the canonical-only model this rival is exactly the second-best structure.
Author: Pomirleanu Vlad-Andrei
-/
import NonCanonical.CertsNC
namespace NonCanonical
open Turner (Base SS)
set_option maxRecDepth 100000

def nc1aWord : List Base := rna! "CGAUUGACUCCUCCGGGAGGAGAUCA"
def nc1aTarget : SS := ss! ".((((..((((....))))..))))."

/-- The internal loop of the target, closed by `(4, 21)` and `(7, 18)`, is a tandem sheared G·A. -/
theorem nc1a_module : tandemGA nc1aWord 4 21 7 18 = true ∧ loopPairs nc1aWord 4 21 7 18 = (some .shearedGA, some .shearedGA) := by decide

/-- **NC1 (a).** -/
theorem nc1a :
    Certified (typed nc1aWord) nc1aWord.length nc1aTarget (ss! "....(((((((((...)))))).)))") (-1260) 310 9813 10000 ∧
    ∀ g, ¬ FUnique nc1aWord nc1aTarget g :=
  ⟨certified Certs.nc1a_T_dp Certs.nc1a_T_mc (by decide +kernel) (by decide +kernel) (by decide +kernel),
   fun _ => not_unique_of_rival (S := ss! "....(((((((((...)))))).)))") (by decide +kernel) (by decide) (by decide +kernel)⟩

def nc1bWord : List Base := rna! "AGCGUACUCGGGUACGCGAGGUCGU"
def nc1bTarget : SS := ss! ".((((((....))))))........"
def nc1bRival : SS := ss! ".(((..((((......))))..)))"

/-- The internal loop of the rival, closed by `(3, 22)` and `(6, 19)`: first mismatches U·U (outer) and sheared G·A (inner). -/
theorem nc1b_module : loopPairs nc1bWord 3 22 6 19 = (some .UU, some .shearedGA) := by decide

/-- **NC1 (b).** -/
theorem nc1b :
    Certified (floppy nc1bWord) nc1bWord.length nc1bTarget nc1bRival (-810) 250 9524 10000 ∧
    Certified (typed nc1bWord) nc1bWord.length nc1bRival (ss! "..((..((((......))))..)).") (-990) 120 7982 10000 ∧
    ∀ g, ¬ TUnique nc1bWord nc1bTarget g :=
  ⟨certified Certs.nc1b_F_dp Certs.nc1b_F_mc (by decide +kernel) (by decide +kernel) (by decide +kernel),
   certified Certs.nc1b_T_dp Certs.nc1b_T_mc (by decide +kernel) (by decide +kernel) (by decide +kernel),
   fun _ => not_unique_of_rival (S := nc1bRival) (by decide +kernel) (by decide) (by decide +kernel)⟩

/-- **Theorem NC1 (two-way separation).** -/
theorem nc1_two_way :
    (TUnique nc1aWord nc1aTarget 310 ∧ (9813 : ℝ) / 10000 ≤ TP nc1aTarget nc1aWord ∧ ∀ g, ¬ FUnique nc1aWord nc1aTarget g) ∧
    (FUnique nc1bWord nc1bTarget 250 ∧ (9524 : ℝ) / 10000 ≤ FP nc1bTarget nc1bWord ∧ ∀ g, ¬ TUnique nc1bWord nc1bTarget g) := by
  refine ⟨⟨nc1a.1.unique, ?_, nc1a.2⟩, ⟨nc1b.1.unique, ?_, nc1b.2.2⟩⟩
  · have := nc1a.1.prob; push_cast at this; exact this
  · have := nc1b.1.prob; push_cast at this; exact this

end NonCanonical
