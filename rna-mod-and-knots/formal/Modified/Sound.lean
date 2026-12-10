/-
Kernel soundness of the integer certificates for the modified-nucleotide model.

The interval dynamic program of `FullTurner.ZukerSound` and the McCaskill inequalities of `FullTurner.McCaskillCheck`
are proved sound for every record of loop energies (`FullTurner.Loops`).  `modLoops w` is such a record for every word
of the extended alphabet, so a certificate that passes the check proves, for the complete ensemble of secondary
structures of `w` (with Boltzmann weights at the resolution of 1 dcal/mol, `Modified.FineWeights`):

* `munique_of_check`: `T` is the unique minimum-free-energy structure with gap at least `gap`;
* `mprob_of_check`: the equilibrium probability `P(T | w)` at 37 °C is at least `p / q`;
* `certifiedMod`: both, with the exact energy and a structure that attains the gap.
Author: Pomirleanu Vlad-Andrei
-/
import Modified.Energy
import Modified.FineWeights
namespace Modified
open Turner (Base SS)
open FullTurner (Loops Cert NCert uniqueCheck unique_of_check)

theorem munique_of_check {w : List MBase} {T : SS} {gap : Int} {c : Cert}
    (h : uniqueCheck (modLoops w) w.length T gap c = true) : MUniqueMFE w T gap := unique_of_check h

theorem mprob_of_check {w : List MBase} {T : SS} {p q : Nat} {d : NCert}
    (h : probCheckF (modLoops w) w.length T p q d = true) : (p : ℝ) / q ≤ MP T w := (prob_ge_of_checkF h).2.1

/-- `T` is the unique optimum of `w` with energy `E` and gap exactly `gap` (attained by `S`), with `P(T | w) ≥ p / q`. -/
structure CertifiedMod (w : List MBase) (T S : SS) (E gap : Int) (p q : Nat) : Prop where
  energy_eq : menergy w T = E
  unique : MUniqueMFE w T gap
  attained : MCompat w S ∧ S ≠ T ∧ menergy w S = E + gap
  prob : (p : ℝ) / q ≤ MP T w

theorem certifiedMod {w : List MBase} {T S : SS} {E gap : Int} {p q : Nat} (c : Cert) (d : NCert)
    (h0 : (decide (menergy w T = E) && decide (MCompat w S) && decide (S ≠ T) && decide (menergy w S = E + gap)) = true)
    (h1 : uniqueCheck (modLoops w) w.length T gap c = true) (h2 : probCheckF (modLoops w) w.length T p q d = true) :
    CertifiedMod w T S E gap p q := by
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h0
  exact ⟨h0.1.1.1, munique_of_check h1, ⟨h0.1.1.2, h0.1.2, h0.2⟩, mprob_of_check h2⟩

/-- `T` is not the unique optimum of `w`: a different structure `S` has energy at most that of `T`. -/
theorem not_unique_of_rival {w : List MBase} {T S : SS} {gap : Int} (hS : MCompat w S) (hne : S ≠ T)
    (hE : menergy w S ≤ menergy w T) : ¬ MUniqueMFE w T gap := by
  intro h
  have := h.2.2 S hS hne
  have := h.1
  simp only [menergy] at hE
  omega

end Modified
