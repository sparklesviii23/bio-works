/-
Robust McCaskill soundness: one certificate for the worst case bounds the equilibrium probability of the target from below for every table of
loop energies within `±δ` of Turner 2004.

* `robust_shifted`: the partition function relative to the target is largest in the worst case.  In the energy of unpaired sites of multiloops
  it is a convex function, so the two ends `-δ` and `+δ` are enough.
* `robust_prob_ge`: the bound for the probability, for all loop energies of one word within `±δ`.
* `robust_mccaskill`: the statement for `TurnerBall δ` from integer certificates.
Author: Pomirleanu Vlad-Andrei
-/
import Mathlib.Analysis.Convex.SpecificFunctions.Basic
import FullTurner.Robust
namespace FullTurner
open Turner (Base SS site Item)

section
variable {δ : Int} {n : Nat} {L L' : Loops} {T : SS} {b : Item → Bool} {Q : ℝ}

theorem ensemble_congr (h : L'.pair = L.pair) : L'.ensemble n = L.ensemble n := by
  ext S; simp only [Loops.mem_ensemble, compat_congr h]

/-- A convex combination of the two ends bounds every value in between. -/
theorem boltz_between {a c : Int} {x : Int} (h1 : -δ ≤ x) (h2 : x ≤ δ) (h0 : 0 < δ) : boltz (a + x * c) ≤
    ((δ - x : Int) : ℝ) / (2 * δ) * boltz (a + -δ * c) + ((δ + x : Int) : ℝ) / (2 * δ) * boltz (a + δ * c) := by
  have hd : (0 : ℝ) < δ := by exact_mod_cast h0
  have hR := RT_pos.ne'
  have hx1 : (0 : ℝ) ≤ ((δ - x : Int) : ℝ) / (2 * δ) := div_nonneg (by exact_mod_cast (by omega : 0 ≤ δ - x)) (by positivity)
  have hx2 : (0 : ℝ) ≤ ((δ + x : Int) : ℝ) / (2 * δ) := div_nonneg (by exact_mod_cast (by omega : 0 ≤ δ + x)) (by positivity)
  have hs : ((δ - x : Int) : ℝ) / (2 * δ) + ((δ + x : Int) : ℝ) / (2 * δ) = 1 := by push_cast; field_simp; ring
  have key := convexOn_exp.2 (Set.mem_univ (-((a + -δ * c : Int) : ℝ) / RT)) (Set.mem_univ (-((a + δ * c : Int) : ℝ) / RT)) hx1 hx2 hs
  simp only [smul_eq_mul] at key
  refine le_trans (le_of_eq ?_) key
  unfold boltz
  congr 1
  push_cast
  field_simp
  ring

/-- **The worst case of the whole ensemble.**  Bounds for the two extreme cases hold for all loop energies within `±δ`. -/
theorem robust_shifted (hL : Near δ n L L') (hb : MarksOf n T b) (hT : T.size = n)
    (h1 : (shiftBy δ (-δ) b L).shifted n T ≤ Q) (h2 : mlSites T = 0 ∨ (shiftBy δ δ b L).shifted n T ≤ Q) : L'.shifted n T ≤ Q := by
  have hu := hL.item .mlUnp trivial
  simp only [Loops.item] at hu
  have e0 : L'.ensemble n = L.ensemble n := ensemble_congr hL.pair
  have e1 : ∀ u, (shiftBy δ u b L).ensemble n = L.ensemble n := fun u => ensemble_congr rfl
  unfold Loops.shifted at *
  rw [e1] at h1
  rw [e1] at h2
  rw [e0]
  rcases h2 with h2 | h2
  · refine le_trans (Finset.sum_le_sum fun S hS => ?_) h1
    have hs := ((L.mem_ensemble n).1 hS).1
    refine boltz_le_iff.2 ?_
    rcases robust_diff_ends hL hb hT hs with h | ⟨h, _⟩
    · exact h
    · omega
  · by_cases h0 : 0 < δ
    · have hd : (0 : ℝ) < δ := by exact_mod_cast h0
      have hx1 : (0 : ℝ) ≤ ((δ - (L'.mlUnp - L.mlUnp) : Int) : ℝ) / (2 * δ) :=
        div_nonneg (by exact_mod_cast (by omega : 0 ≤ δ - (L'.mlUnp - L.mlUnp))) (by positivity)
      have hx2 : (0 : ℝ) ≤ ((δ + (L'.mlUnp - L.mlUnp) : Int) : ℝ) / (2 * δ) :=
        div_nonneg (by exact_mod_cast (by omega : 0 ≤ δ + (L'.mlUnp - L.mlUnp))) (by positivity)
      have hs : ((δ - (L'.mlUnp - L.mlUnp) : Int) : ℝ) / (2 * δ) + ((δ + (L'.mlUnp - L.mlUnp) : Int) : ℝ) / (2 * δ) = 1 := by
        push_cast; field_simp; ring
      have step : ∑ S ∈ L.ensemble n, Real.exp (-((L'.energy S - L'.energy T : Int) : ℝ) / RT) ≤
          ((δ - (L'.mlUnp - L.mlUnp) : Int) : ℝ) / (2 * δ) *
            ∑ S ∈ L.ensemble n, Real.exp (-(((shiftBy δ (-δ) b L).energy S - (shiftBy δ (-δ) b L).energy T : Int) : ℝ) / RT) +
          ((δ + (L'.mlUnp - L.mlUnp) : Int) : ℝ) / (2 * δ) *
            ∑ S ∈ L.ensemble n, Real.exp (-(((shiftBy δ δ b L).energy S - (shiftBy δ δ b L).energy T : Int) : ℝ) / RT) := by
        rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_add_distrib]
        refine Finset.sum_le_sum fun S hS => ?_
        have hsz := ((L.mem_ensemble n).1 hS).1
        have hdiff := robust_diff hL hb hT hsz
        have ha : ∀ u, (shiftBy δ u b L).energy S - (shiftBy δ u b L).energy T =
            ((shiftBy δ 0 b L).energy S - (shiftBy δ 0 b L).energy T) + u * ((mlSites S : Int) - mlSites T) := by
          intro u; rw [energy_shiftBy δ u b L S, energy_shiftBy δ u b L T]; ring
        rw [ha (L'.mlUnp - L.mlUnp)] at hdiff
        rw [ha (-δ), ha δ]
        refine le_trans (boltz_le_iff.2 hdiff) ?_
        exact boltz_between (δ := δ) (x := L'.mlUnp - L.mlUnp) (by omega) (by omega) h0
      refine step.trans ?_
      calc _ ≤ ((δ - (L'.mlUnp - L.mlUnp) : Int) : ℝ) / (2 * δ) * Q + ((δ + (L'.mlUnp - L.mlUnp) : Int) : ℝ) / (2 * δ) * Q :=
            add_le_add (mul_le_mul_of_nonneg_left h1 hx1) (mul_le_mul_of_nonneg_left h2 hx2)
        _ = Q := by rw [← add_mul, hs, one_mul]
    · refine le_trans (Finset.sum_le_sum fun S hS => ?_) h1
      have hs := ((L.mem_ensemble n).1 hS).1
      have hdiff := robust_diff hL hb hT hs
      have hu' : L'.mlUnp - L.mlUnp = -δ := by omega
      rw [hu'] at hdiff
      exact boltz_le_iff.2 hdiff

/-- **Robust probability**, for loop energies of one word within `±δ`. -/
theorem robust_prob_ge (hL : Near δ n L L') (hb : MarksOf n T b) (hT : L.Compat n T)
    (h1 : (shiftBy δ (-δ) b L).shifted n T ≤ Q) (h2 : mlSites T = 0 ∨ (shiftBy δ δ b L).shifted n T ≤ Q) : 1 / Q ≤ L'.prob n T :=
  Loops.prob_ge ((compat_congr hL.pair).2 hT) (robust_shifted hL hb hT.1 h1 h2)

end

/-- The complete check for the probability of the target for all tables within `±δ`. -/
def robustProbCheck (δ : Int) (w : List Base) (T : SS) (p q A B : Nat) (c : NCert) (c' : Option NCert) : Bool :=
  markCheck w.length T A B && probCheck (shiftBy δ (-δ) (tableMark A B) (full w)) w.length T p q c &&
  match c' with
  | none => Nat.beq (mlSites T) 0
  | some c' => probCheck (shiftBy δ δ (tableMark A B) (full w)) w.length T p q c'

section
variable {δ : Int} {w : List Base} {T : SS} {p q A B : Nat} {c : NCert} {c' : Option NCert}

/-- The target has probability at least `p / q` for all loop energies within `±δ`. -/
def RobustProb (δ : Int) (w : List Base) (T : SS) (x : ℝ) : Prop := ∀ L', Near δ w.length (full w) L' → x ≤ L'.prob w.length T

theorem robustProb_of_check (h : robustProbCheck δ w T p q A B c c' = true) : RobustProb δ w T ((p : ℝ) / q) := by
  simp only [robustProbCheck, Bool.and_eq_true] at h
  intro L' hL
  have hT : (full w).Compat w.length T := by
    have h2 := h.1.2
    simp only [probCheck, Bool.and_eq_true] at h2
    exact (compat_congr (L := full w) (L' := shiftBy δ (-δ) (tableMark A B) (full w)) rfl).1 (of_decide_eq_true h2.1.1)
  have := robust_prob_ge hL (marks_of_check h.1.1) hT (prob_ge_of_check h.1.2).1 (by
    cases c' with
    | none => exact Or.inl (Nat.eq_of_beq_eq_true h.2)
    | some c' => exact Or.inr (prob_ge_of_check h.2).1)
  rwa [one_div_div] at this

theorem RobustProb.ball {x : ℝ} (h : RobustProb δ w T x) {θ : ParamVector} (hθ : θ ∈ TurnerBall δ) : x ≤ PerturbedP θ T w :=
  h _ (near_of_ball hθ w)

/-- **Robust McCaskill soundness.**  If the worst-case certificate is valid, the equilibrium probability of `T` at 37 °C is at least `p / q` for every
table in `TurnerBall δ` at the same time. -/
theorem robust_mccaskill (h : robustProbCheck δ w T p q A B c c' = true) : ∀ θ ∈ TurnerBall δ, (p : ℝ) / q ≤ PerturbedP θ T w :=
  fun _ hθ => (robustProb_of_check h).ball hθ

/-- For a probability above one half the target is the unique optimum for every table in the ball. -/
theorem RobustProb.unique {x : ℝ} (h : RobustProb δ w T x) (hx : 1 / 2 < x) (hT : Compat w T) {θ : ParamVector} (hθ : θ ∈ TurnerBall δ) :
    PerturbedMFE θ w T 1 :=
  Loops.unique_of_prob ((compat_congr (L := full w) (L' := onWord θ w) rfl).2 hT) (lt_of_lt_of_le hx (h.ball hθ))
end

end FullTurner
