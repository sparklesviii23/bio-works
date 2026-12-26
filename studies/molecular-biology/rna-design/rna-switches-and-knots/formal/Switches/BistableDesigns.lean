/-
Certified bistable words in the Full Turner 2004 model (dangles -d2) at 37 °C.

Each theorem states for a word `w` and two incompatible structures: the exact (equal) energies, the exact two-state gap to the best third structure, the
equilibrium probabilities of both states in the ensemble of all secondary structures, and a lower bound for the energy barrier of all paths of single-pair
steps between the two states.

* `hairpin26_switch`: two mutually exclusive hairpins, 26 sites.
* `rod35_switch`: two hairpins against one long hairpin, 35 sites.
* `junction43_switch`: a three-way junction against two hairpins, 43 sites.
Author: Pomirleanu Vlad-Andrei
-/
import Switches.CertsBistable
import Switches.CertsJunction
namespace Switches
open Turner (Base SS)
open FullTurner
set_option maxRecDepth 100000

/-- `T₁` and `T₂` both have the energy `E`; the best third structure `S` has the energy `E + gap`; both states have probability at least `p / q`; all
paths between them reach at least the energy `E + B`. -/
structure CertifiedSwitch (w : List Base) (T₁ T₂ S : SS) (E gap : Int) (p q : Nat) (B : Int) : Prop where
  energy₁ : energy w T₁ = E
  energy₂ : energy w T₂ = E
  twoState : TwoStateMFE w T₁ T₂ 0 gap
  attained : Compat w S ∧ S ≠ T₁ ∧ S ≠ T₂ ∧ energy w S = E + gap
  bistable : Bistable w T₁ T₂ ((p : ℝ) / q) ((p : ℝ) / q) B
  rest : restP w T₁ T₂ ≤ 1 - (p : ℝ) / q - (p : ℝ) / q

/-- All parts are checked by evaluation. -/
theorem certifiedSwitch {w : List Base} {T₁ T₂ S : SS} {a b : Nat × Nat} {E gap : Int} {p q : Nat} {B : Int} {c d : Cert} {m : NCert}
    (h0 : balanceCheck w T₁ T₂ a b E E 0 gap gap gap = true) (h1 : uniqueCheck (without (full w) b) w.length T₁ gap c = true)
    (h2 : uniqueCheck (without (full w) a) w.length T₂ gap d = true) (h3 : bothCheck w T₁ T₂ p p q m = true)
    (h4 : (decide (Compat w S) && decide (S ≠ T₁) && decide (S ≠ T₂) && decide (energy w S = E + gap)) = true)
    (h5 : Crosses (full w) w.length T₁ T₂ (E + B) ∨ Crosses (full w) w.length T₂ T₁ (E + B)) : CertifiedSwitch w T₁ T₂ S E gap p q B := by
  obtain ⟨e1, e2, ht⟩ := twoState_of_check h0 h1 h2
  have hm : max (energy w T₁) (energy w T₂) = E := by rw [e1, e2, max_self]
  have hb : Bistable w T₁ T₂ ((p : ℝ) / q) ((p : ℝ) / q) B := bistable_of_check h3 (by rw [hm]; exact h5)
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h4
  exact ⟨e1, e2, ht, ⟨h4.1.1.1, h4.1.1.2, h4.1.2, h4.2⟩, hb, hb.rest_le⟩

/-! ## Two mutually exclusive hairpins -/

def hairpin26_word : List Base := rna! "AGCCAGCCACCGCUGGCAACAGCGGA"
def hairpin26_left : SS := ss! ".((((((....))))))........."
def hairpin26_right : SS := ss! ".........((((((....))))))."

/-- **26 sites**: both hairpins have energy -11.3 kcal/mol and probability at least 49.10 %; the third structure is 2.9 kcal/mol away; every path between
the two hairpins climbs at least 12.5 kcal/mol. -/
theorem hairpin26_switch : CertifiedSwitch hairpin26_word hairpin26_left hairpin26_right (ss! "..........(((((....))))).." ) (-1130) 290 4910 10000 1250 :=
  certifiedSwitch (a := (6, 11)) (b := (11, 22)) (c := Certs.hp26_dp1) (d := Certs.hp26_dp2) (m := Certs.hp26_mc) (by decide +kernel) (by decide +kernel)
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
    (Or.inl (crosses_of_check (mk := inList [(1, 16), (2, 15), (3, 14), (4, 13), (5, 12), (6, 11)]) (Q := 1) (c := Certs.hp26_cut) (by decide +kernel)))

/-! ## Two hairpins against one long hairpin -/

def rod35_word : List Base := rna! "AGGCUCUUAGUGGAGCCAGCCCUCUACUGAGGGCC"
def rod35_two : SS := ss! ".((((((....)))))).((((((....))))))."
def rod35_one : SS := ss! ".((((((((((((((......))))))))))))))"

/-- **35 sites**: both folds have energy -22.1 kcal/mol and probability at least 47.35 %; every path between them climbs at least 17.7 kcal/mol. -/
theorem rod35_switch : CertifiedSwitch rod35_word rod35_two rod35_one (ss! ".(((((......))))).((((((....)))))).") (-2210) 180 4735 10000 1770 :=
  certifiedSwitch (a := (6, 11)) (b := (11, 24)) (c := Certs.rod35_dp1) (d := Certs.rod35_dp2) (m := Certs.rod35_mc) (by decide +kernel) (by decide +kernel)
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
    (Or.inl (crosses_of_check (mk := inList [(1, 16), (2, 15), (3, 14), (4, 13), (5, 12), (6, 11), (18, 33), (19, 32), (20, 31), (21, 30), (22, 29), (23, 28)])
      (Q := 2) (c := Certs.rod35_cut) (by decide +kernel)))

/-! ## A three-way junction against two hairpins -/

def junction43_word : List Base := rna! "GGCGGGGGGCGGACUUCCGCCGCGGGCUAAGGCCCGGCCCGCA"
def junction43_three : SS := ss! ".(((((.(((((....))))).(((((....))))).)))))."
def junction43_two : SS := ss! "((((((((.....))))))))(((((((.......)))))))."

private theorem junction43_dp1 : uniqueCheck (without (full junction43_word) (7, 13)) junction43_word.length junction43_three 180 Certs.junction43_dp1 = true := by
  decide +kernel

private theorem junction43_dp2 : uniqueCheck (without (full junction43_word) (11, 16)) junction43_word.length junction43_two 180 Certs.junction43_dp2 = true := by
  decide +kernel

private theorem junction43_mc : bothCheck junction43_word junction43_three junction43_two 4612 4612 10000 Certs.junction43_mc = true := by decide +kernel

private theorem junction43_cut : barrierCheck (full junction43_word) junction43_word.length junction43_two junction43_three
    (inList [(0, 20), (1, 19), (2, 18), (3, 17), (4, 16), (5, 15), (6, 14), (7, 13), (21, 41), (22, 40), (23, 39), (24, 38), (25, 37), (26, 36), (27, 35)]) 1
    (-2870 + 1210) Certs.junction43_cut = true := by decide +kernel

/-- **43 sites**: the junction and the two hairpins have energy -28.7 kcal/mol and probability at least 46.12 %; every path between them climbs at least
12.1 kcal/mol. -/
theorem junction43_switch : CertifiedSwitch junction43_word junction43_three junction43_two (ss! "((((((((.....))))))))((((((.........)))))).") (-2870) 180 4612 10000 1210 :=
  certifiedSwitch (a := (11, 16)) (b := (7, 13)) (by decide +kernel) junction43_dp1 junction43_dp2 junction43_mc (by decide +kernel)
    (Or.inr (crosses_of_check junction43_cut))

/-- **Three certified bistable pairs**, each with at least 45 % in both states and at most 10 % in all other structures together. -/
theorem three_switches :
    (Bistable hairpin26_word hairpin26_left hairpin26_right (45 / 100) (45 / 100) 1250 ∧ restP hairpin26_word hairpin26_left hairpin26_right ≤ 10 / 100) ∧
    (Bistable rod35_word rod35_two rod35_one (45 / 100) (45 / 100) 1770 ∧ restP rod35_word rod35_two rod35_one ≤ 10 / 100) ∧
    (Bistable junction43_word junction43_three junction43_two (45 / 100) (45 / 100) 1210 ∧
      restP junction43_word junction43_three junction43_two ≤ 10 / 100) := by
  have key : ∀ {w T₁ T₂ S E gap p B}, CertifiedSwitch w T₁ T₂ S E gap p 10000 B → 4500 ≤ p →
      Bistable w T₁ T₂ (45 / 100) (45 / 100) B ∧ restP w T₁ T₂ ≤ 10 / 100 := by
    intro w T₁ T₂ S E gap p B h hp
    have hp' : (4500 : ℝ) ≤ p := by exact_mod_cast hp
    have h1 : (45 : ℝ) / 100 ≤ (p : ℝ) / (10000 : Nat) := by rw [div_le_div_iff₀ (by norm_num) (by norm_num)]; push_cast; linarith
    have h2 := h.bistable
    refine ⟨⟨h2.incompatible, h2.compat₁, h2.compat₂, h1.trans h2.prob₁, h1.trans h2.prob₂, h2.forth, h2.back⟩, ?_⟩
    have := h.rest
    linarith
  exact ⟨key hairpin26_switch (by decide), key rod35_switch (by decide), key junction43_switch (by decide)⟩

end Switches
