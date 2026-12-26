/-
Anti-dimer designs: the statement with strand concentrations, and two concentrations.
Author: Pomirleanu Vlad-Andrei
-/
import Frontiers.DimerCheck
namespace Frontiers
open FullTurner
open Turner (Base SS site)

/-- **Anti-dimer design up to the strand concentration `c₀`**: at every concentration `c ≤ c₀` (mol/l) each structure with a pair between the strands has a free energy of at least
`2 E(T) + gap`. -/
def AntiDimerAt (c₀ : ℝ) (w : List Base) (T : SS) (gap : ℝ) : Prop :=
  ∀ c, 0 < c → c ≤ c₀ → ∀ S, Intermolecular w S → 2 * (energy w T : ℝ) + gap ≤ (dimerEnergy w S : ℝ) + dilution c

/-- 1 µmol/l -/
noncomputable def micromolar : ℝ := 1 / 10 ^ 6
/-- 1 nmol/l -/
noncomputable def nanomolar : ℝ := 1 / 10 ^ 9

/-- At 1 µmol/l a dimer loses at least 8.51 kcal/mol of association free energy. -/
theorem micromolar_le : micromolar ≤ boltz 851 := by
  obtain ⟨R, h1, h2⟩ : ∃ R : Nat, (R : ℝ) ≤ boltz 851 * unit ∧ unit ≤ 10 ^ 6 * R := ⟨rawLB 851, rawLB_spec 851, by decide +kernel⟩
  have h3 : (unit : ℝ) ≤ 10 ^ 6 * R := by exact_mod_cast h2
  unfold micromolar
  rw [div_le_iff₀ (by positivity)]
  refine le_of_mul_le_mul_right ?_ unit_pos
  calc (1 : ℝ) * unit ≤ 10 ^ 6 * R := by rw [one_mul]; exact h3
    _ ≤ 10 ^ 6 * (boltz 851 * unit) := mul_le_mul_of_nonneg_left h1 (by positivity)
    _ = _ := by ring

/-- At 1 nmol/l a dimer loses at most 12.78 kcal/mol. -/
theorem le_nanomolar : boltz 1278 ≤ nanomolar := by
  obtain ⟨R, h1, h2⟩ : ∃ R : Nat, boltz 1278 * unit ≤ (R : ℝ) ∧ 10 ^ 9 * R ≤ unit := ⟨rawUB 1278, rawUB_spec 1278, by decide +kernel⟩
  have h3 : 10 ^ 9 * (R : ℝ) ≤ unit := by exact_mod_cast h2
  unfold nanomolar
  rw [le_div_iff₀ (by positivity)]
  refine le_of_mul_le_mul_right ?_ unit_pos
  calc boltz 1278 * 10 ^ 9 * (unit : ℝ) = 10 ^ 9 * (boltz 1278 * unit) := by ring
    _ ≤ 10 ^ 9 * (R : ℝ) := mul_le_mul_of_nonneg_left h1 (by positivity)
    _ ≤ 1 * (unit : ℝ) := by rw [one_mul]; exact h3

/-- A bound at the standard concentration gives a bound for all concentrations up to 1 µmol/l. -/
theorem antidimer_of_gap {w : List Base} {T : SS} {g : Int} {gap : ℝ} (h : DimerGap w T g) (hg : gap ≤ g + 851) : AntiDimerAt micromolar w T gap := by
  intro c hc hc0 S hS
  have h1 : (2 * (energy w T : ℝ)) + g ≤ dimerEnergy w S := by exact_mod_cast h S hS
  have h2 := dilution_ge (d := 851) hc (hc0.trans micromolar_le)
  push_cast at h2
  linarith

end Frontiers
