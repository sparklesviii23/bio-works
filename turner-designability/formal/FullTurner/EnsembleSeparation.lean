/-
Unique minimum free energy does not imply a high equilibrium probability.

* `crowd43_separation`: for the Y-shaped target with 43 sites there is a word whose unique optimum is the target with gap 250 (2.5 kcal/mol),
  and `P(T | w) < 1/2`: 308 explicit rivals together outweigh the target, although none of them has more than 1.8 percent of its weight.
  Another word for the same target has `P ≥ 99.08 %`.
* `crowd18_separation`: the same for a hairpin with 18 sites (19 rivals); the repaired word has `P ≥ 99.70 %`.
* `crowd27_separation`: a word whose unique optimum is the open chain with gap 310, and `P < 1/2`.  At least 153 rivals are needed for this, and
  the bound comes from a lower McCaskill table for the whole ensemble.
* `gap_does_not_order`: a word with gap 250 has `P < 1/2`, a word with the smaller gap 230 has `P > 97 %`.
Author: Pomirleanu Vlad-Andrei
-/
import FullTurner.BoltzmannDesigns
import FullTurner.CertsEnsemble
namespace FullTurner
open Turner (Base SS)
set_option maxRecDepth 100000

/-- `T` is the unique optimum of `w` with the given gap, and still the ensemble outvotes it: `P(T | w) < 1/2`. -/
def Outvoted (w : List Base) (T : SS) (gap : Int) : Prop := UniqueMFE w T gap ∧ P T w < 1 / 2

private theorem below {x : ℝ} {p q : Nat} (h : x ≤ (p : ℝ) / q) (hq : 0 < q) (hpq : 2 * p < q) : x < 1 / 2 := by
  have hq' : (0 : ℝ) < q := by exact_mod_cast hq
  refine lt_of_le_of_lt h ?_
  rw [div_lt_div_iff₀ hq' (by norm_num)]
  have : (2 * p : ℝ) < q := by exact_mod_cast hpq
  linarith

/-! ## The three-way junction -/

def crowd43_word : List Base := rna! "GGCUUGGGAGGCAUAUGUUUCGCCCGCGGGAGCGGGGCGAGCG"

private theorem crowd43_check : uniqueCheck (full crowd43_word) crowd43_word.length junction43 250 Certs.crowd43_dp = true := by decide +kernel

private theorem crowd43_rivals : rivalCheck (full crowd43_word) crowd43_word.length junction43 499 1000 Certs.crowd43_rivals = true := by decide +kernel

theorem crowd43_outvoted : Outvoted crowd43_word junction43 250 :=
  ⟨unique_of_check crowd43_check, below (prob_le_of_rivals crowd43_rivals) (by norm_num) (by norm_num)⟩

/-- **MFE against Boltzmann.**  Two words for the same target with 43 sites, both with a unique optimum: one is outvoted by its ensemble, the
other one has equilibrium probability at least 99 percent. -/
theorem crowd43_separation :
    (UniqueMFE crowd43_word junction43 250 ∧ P junction43 crowd43_word < 1 / 2) ∧
    (UniqueMFE junction43_word junction43 380 ∧ 99 / 100 ≤ P junction43 junction43_word) := by
  refine ⟨crowd43_outvoted, junction43_design.unique, le_trans ?_ junction43_design.prob⟩
  norm_num

/-! ## A hairpin with 18 sites -/

def crowd18_word : List Base := rna! "GGGUCUCUCCUGGGGUCA"
def hairpin18 : SS := ss! ".((((((....))))))."

theorem crowd18_outvoted : Outvoted crowd18_word hairpin18 140 :=
  ⟨unique_of_check (c := Certs.crowd18_dp) (by decide +kernel),
   below (prob_le_of_rivals (p := 499) (q := 1000) (Rs := Certs.crowd18_rivals) (by decide +kernel)) (by norm_num) (by norm_num)⟩

/-- The same separation for a hairpin with 18 sites. -/
theorem crowd18_separation :
    (UniqueMFE crowd18_word hairpin18 140 ∧ P hairpin18 crowd18_word < 1 / 2) ∧
    (UniqueMFE (rna! "AGGCCCCGAAAGGGGCCA") hairpin18 380 ∧ 997 / 1000 ≤ P hairpin18 (rna! "AGGCCCCGAAAGGGGCCA")) := by
  refine ⟨crowd18_outvoted, gnra18_design.unique, le_trans ?_ gnra18_design.prob⟩
  norm_num

/-! ## The open chain -/

def crowd27_word : List Base := rna! "UCACACAUUUAUUAAGGGGGGGGGGGA"
def open27 : SS := ss! "..........................."

theorem crowd27_outvoted : Outvoted crowd27_word open27 310 :=
  ⟨unique_of_check (c := Certs.crowd27_dp) (by decide +kernel),
   below (prob_le_of_check (p := 477) (q := 1000) (c := Certs.crowd27_lo) (by decide +kernel)) (by norm_num) (by norm_num)⟩

/-- **Many small rivals.**  Every rival of the open chain costs at least 310 dcal/mol, so it has less than 0.66 percent of the weight of the open
chain.  Nevertheless the rivals together outweigh it, and there must be at least 153 of them. -/
theorem crowd27_separation :
    UniqueMFE crowd27_word open27 310 ∧ P open27 crowd27_word < 1 / 2 ∧ 153 ≤ (((full crowd27_word).ensemble 27).erase open27).card := by
  refine ⟨crowd27_outvoted.1, crowd27_outvoted.2, ?_⟩
  have h := Loops.card_rivals_ge crowd27_outvoted.1 crowd27_outvoted.2.le
  have hb : boltz 310 ≤ 2 / 305 := by
    have h1 := wUB_spec 310
    have h2 : (wUB 310 : ℝ) * 305 ≤ 2 * unit := by
      have : wUB 310 * 305 ≤ 2 * unit := by decide +kernel
      exact_mod_cast this
    refine le_of_mul_le_mul_right ?_ unit_pos
    linarith
  by_contra hc
  have hc : ((((full crowd27_word).ensemble 27).erase open27).card : ℝ) ≤ 152 := by exact_mod_cast (by omega : _ ≤ 152)
  have h4 : (1 : ℝ) ≤ 152 * (2 / 305) :=
    h.trans (mul_le_mul hc hb (boltz_nonneg _) (by norm_num))
  norm_num at h4

/-! ## The gap does not order the probabilities -/

/-- **A larger gap with a smaller probability.**  The junction word above has gap 250 and probability below one half; the hairpin
`GGCGGCCUCGGCCGCC` has the exact gap 230 and probability above 97 percent. -/
theorem gap_does_not_order :
    (UniqueMFE crowd43_word junction43 250 ∧ P junction43 crowd43_word < 1 / 2) ∧
    (UniqueMFE (rna! "GGCGGCCUCGGCCGCC") (ss! "((((((....))))))") 230 ∧ ¬ UniqueMFE (rna! "GGCGGCCUCGGCCGCC") (ss! "((((((....))))))") 231 ∧
      97 / 100 ≤ P (ss! "((((((....))))))") (rna! "GGCGGCCUCGGCCGCC")) := by
  refine ⟨crowd43_outvoted, blunt16_design.unique, fun h => ?_, le_trans ?_ blunt16_design.prob⟩
  · obtain ⟨h1, h2, h3⟩ := blunt16_design.attained
    have h4 := h.2.2 _ h1 h2
    have h5 := blunt16_design.energy_eq
    simp only [energy] at h3 h5
    omega
  · norm_num

/-- The converse direction is always true: more than half of the mass implies a unique optimum. -/
theorem unique_of_majority {w : List Base} {T : SS} (hT : Compat w T) (h : 1 / 2 < P T w) : UniqueMFE w T 1 := Loops.unique_of_prob hT h

end FullTurner
