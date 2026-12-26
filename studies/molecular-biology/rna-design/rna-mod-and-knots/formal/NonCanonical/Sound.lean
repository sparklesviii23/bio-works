/-
Kernel soundness of the certificates for both models of section C.

`floppy w` and `typed w` are records of loop energies (`FullTurner.Loops`), so the interval dynamic program
(`FullTurner.unique_of_check`) and the McCaskill inequalities (`FullTurner.prob_ge_of_check`) apply to both: a passing certificate
proves the unique optimum with its gap, and a lower bound for `P(T | w)` in the complete ensemble of secondary structures.
Author: Pomirleanu Vlad-Andrei
-/
import NonCanonical.Energy
import FullTurner.McCaskillCheck
namespace NonCanonical
open Turner (Base SS)
open FullTurner (Loops Cert NCert uniqueCheck probCheck unique_of_check prob_ge_of_check)

/-- `T` is the unique optimum of `L` on `n` sites with energy `E` and gap exactly `gap` (attained by `S`), and `P(T) ≥ p / q`. -/
structure Certified (L : Loops) (n : Nat) (T S : SS) (E gap : Int) (p q : Nat) : Prop where
  energy_eq : L.energy T = E
  unique : L.Unique n T gap
  attained : L.Compat n S ∧ S ≠ T ∧ L.energy S = E + gap
  prob : (p : ℝ) / q ≤ L.prob n T

theorem certified {L : Loops} {n : Nat} {T S : SS} {E gap : Int} {p q : Nat} (c : Cert) (d : NCert)
    (h0 : (decide (L.energy T = E) && decide (L.Compat n S) && decide (S ≠ T) && decide (L.energy S = E + gap)) = true)
    (h1 : uniqueCheck L n T gap c = true) (h2 : probCheck L n T p q d = true) : Certified L n T S E gap p q := by
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h0
  exact ⟨h0.1.1.1, unique_of_check h1, ⟨h0.1.1.2, h0.1.2, h0.2⟩, (prob_ge_of_check h2).2.1⟩

/-- A different structure with energy at most that of `T` excludes `T` as unique optimum. -/
theorem not_unique_of_rival {L : Loops} {n : Nat} {T S : SS} {gap : Int} (hS : L.Compat n S) (hne : S ≠ T)
    (hE : L.energy S ≤ L.energy T) : ¬ L.Unique n T gap := by
  intro h
  have := h.2.2 S hS hne
  have := h.1
  omega

end NonCanonical
