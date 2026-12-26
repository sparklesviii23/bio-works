/-
Designs with three guarantees at the same time.

`TripleCertified w T p q ε x δ`:
1. equilibrium: `P(T | w) ≥ p` at 37 °C in the Full Turner 2004 model;
2. kinetics: after every number `k = 0, …, n` of letters the structures without wrong pairs have together probability at least `q`;
3. uncertain parameters: `T` is the unique optimum for every table in `TurnerBall δ`, and has probability at least `x` for every table in `TurnerBall ε`.
   The radius `δ` is exact if every loop of the molecule has its own error (`RadiusIs`).
Author: Pomirleanu Vlad-Andrei
-/
import FullTurner.RobustSeparation
import FullTurner.KineticSeparation
namespace FullTurner
open Turner (Base SS)
set_option maxRecDepth 100000

structure TripleCertified (w : List Base) (T : SS) (p q : ℝ) (ε : Int) (x : ℝ) (δ : Int) : Prop where
  equilibrium : p ≤ P T w
  kinetics : ∀ k, k ≤ w.length → q ≤ nativeP T w k
  robust_mfe : ∀ θ ∈ TurnerBall δ, PerturbedMFE θ w T 1
  robust_prob : ∀ θ ∈ TurnerBall ε, x ≤ PerturbedP θ T w
  radius : RadiusIs w T δ

theorem triple {w : List Base} {T : SS} {p q x : ℝ} {ε δ : Int} (h1 : PrefixSafe w T p q) (h2 : RobustUnique δ w.length (full w) T 1)
    (h3 : RobustProb ε w T x) (h4 : RadiusIs w T δ) : TripleCertified w T p q ε x δ :=
  ⟨h1.full_length, h1.prefixes, fun _ h => h2.ball h, fun _ h => h3.ball h, h4⟩

/-- For the same tables: unique optimum and high probability together. -/
theorem TripleCertified.both {w : List Base} {T : SS} {p q x : ℝ} {ε δ : Int} (h : TripleCertified w T p q ε x δ) (hε : ε ≤ δ) :
    ∀ θ ∈ TurnerBall ε, PerturbedMFE θ w T 1 ∧ x ≤ PerturbedP θ T w := fun θ hθ => ⟨h.robust_mfe θ (ball_mono hε hθ), h.robust_prob θ hθ⟩

/-- **Hairpin, 18 sites**: `P ≥ 99.69 %`, native ≥ 96.6 % for all prefixes, unique optimum for all tables within 1.26 kcal/mol. -/
theorem hairpin18_triple : TripleCertified hairpin18_word hairpin18T ((9969 : Nat) / (10000 : Nat)) ((966 : Nat) / (1000 : Nat)) 70
    ((9059 : Nat) / (10000 : Nat)) 126 := triple hairpin18_safe hairpin18_robust hairpin18_robust_prob hairpin18_radius

/-- **Bulged stem, 23 sites**: `P ≥ 99.48 %`, native ≥ 95.4 % for all prefixes, unique optimum for all tables within 1.12 kcal/mol. -/
theorem bulge23_triple : TripleCertified bulge23_word bulge23 ((9948 : Nat) / (10000 : Nat)) ((954 : Nat) / (1000 : Nat)) 60
    ((9006 : Nat) / (10000 : Nat)) 112 := triple bulge23_safe bulge23_robust bulge23_robust_prob bulge23_radius

/-- **`1 x 1` internal loop, 24 sites**: `P ≥ 99.18 %`, native ≥ 96.4 % for all prefixes, unique optimum for all tables within 1.08 kcal/mol. -/
theorem loop24_triple : TripleCertified loop24_word loop24 ((9918 : Nat) / (10000 : Nat)) ((964 : Nat) / (1000 : Nat)) 50
    ((9040 : Nat) / (10000 : Nat)) 108 := triple loop24_safe loop24_robust loop24_robust_prob loop24_radius

/-- **`2 x 2` internal loop, 26 sites**: `P ≥ 99.43 %`, native ≥ 95.1 % for all prefixes, unique optimum for all tables within 1.04 kcal/mol. -/
theorem loop26_triple : TripleCertified loop26_word loop26 ((9943 : Nat) / (10000 : Nat)) ((951 : Nat) / (1000 : Nat)) 50
    ((9251 : Nat) / (10000 : Nat)) 104 := triple loop26_safe loop26_robust loop26_robust_prob loop26_radius

/-- **Three-way junction, 43 sites**: `P ≥ 98.53 %`, native ≥ 91.1 % for all prefixes, unique optimum for all tables within 0.50 kcal/mol. -/
theorem junction_triple : TripleCertified junction_word junction43 ((9853 : Nat) / (10000 : Nat)) ((911 : Nat) / (1000 : Nat)) 20
    ((9449 : Nat) / (10000 : Nat)) 50 := triple junction_safe junction_robust junction_robust_prob junction_radius

/-! ## Energies and gaps for Turner 2004 -/

/-- Exact energy and exact gap of a design. -/
structure Nominal (w : List Base) (T S : SS) (E gap : Int) : Prop where
  energy_eq : energy w T = E
  unique : UniqueMFE w T gap
  attained : Compat w S ∧ S ≠ T ∧ energy w S = E + gap

theorem nominal {w : List Base} {T S : SS} {E gap : Int} (c : Cert)
    (h0 : (decide (energy w T = E) && decide (Compat w S) && decide (S ≠ T) && decide (energy w S = E + gap)) = true)
    (h1 : uniqueCheck (full w) w.length T gap c = true) : Nominal w T S E gap := by
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h0
  exact ⟨h0.1.1.1, unique_of_check h1, ⟨h0.1.1.2, h0.1.2, h0.2⟩⟩

theorem hairpin18_nominal : Nominal hairpin18_word hairpin18T (ss! "..(((((....)))))..") (-1400) 380 :=
  nominal Certs.safeHairpin18_dp (by decide +kernel) (by decide +kernel)
theorem bulge23_nominal : Nominal bulge23_word bulge23 (ss! "..(((.((((....)))))))..") (-1300) 380 :=
  nominal Certs.safeBulge23_dp (by decide +kernel) (by decide +kernel)
theorem loop24_nominal : Nominal loop24_word loop24 (ss! ".((((.(((......))).)))).") (-1460) 350 :=
  nominal Certs.safeLoop24_dp (by decide +kernel) (by decide +kernel)
theorem loop26_nominal : Nominal loop26_word loop26 (ss! "..(((..((((....))))..)))..") (-1430) 370 :=
  nominal Certs.safeLoop26_dp (by decide +kernel) (by decide +kernel)
theorem junction_nominal : Nominal junction_word junction43 (ss! "..((((.(((((....))))).(((((....))))).))))..") (-2580) 340 :=
  nominal Certs.safeJunction_dp (by decide +kernel) (by decide +kernel)

end FullTurner
