import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

open Real
namespace Latency
noncomputable section

/- Elapsed time since founding. For a Yule process started at one, the
   threshold-three CDF is (1-exp(-st))² for t ≥ 0. Take its incidence
   density as input. This is neither a conditional hazard nor a derivation
   of the Yule law from the process generator. -/
def incidence (s t : ℝ) := 2*s*(exp (-s*t) - exp ((-2*s)*t))

theorem curvature (s t : ℝ) :
    deriv (deriv (incidence s)) t =
      2*s^3*exp ((-2*s)*t)*(exp (s*t)-4) := by
  have E (a u : ℝ) : HasDerivAt (fun x => exp (a*x)) (exp (a*u)*a) u := by
    simpa using ((hasDerivAt_id' u).const_mul a).exp
  have D : deriv (incidence s) = fun u =>
      2*s*(exp (-s*u)*(-s) - exp ((-2*s)*u)*(-2*s)) := by
    funext u
    exact (((E (-s) u).sub (E (-2*s) u)).const_mul (2*s)).deriv
  rw [D]
  refine Eq.trans (((((E (-s) t).mul_const (-s)).sub
    ((E (-2*s) t).mul_const (-2*s)))).const_mul (2*s)).deriv ?_
  rw [show -s*t = (-2*s)*t+s*t by ring, exp_add]
  ring

def crossing (s u : ℝ) : Prop :=
  deriv (deriv (incidence s)) u = 0 ∧
  (∀ t : ℝ, t < u → deriv (deriv (incidence s)) t < 0) ∧
  (∀ t : ℝ, u < t → 0 < deriv (deriv (incidence s)) t)

theorem late_crossing_iff {s : ℝ} (hs : 0 < s) (L U : ℝ) :
    (∃ u, L ≤ u ∧ u ≤ U ∧ crossing s u) ↔
      s*L ≤ log 4 ∧ log 4 ≤ s*U := by
  have P (u : ℝ) : 0 < 2*s^3*exp ((-2*s)*u) := by positivity
  have H := exp_log (by norm_num : (0:ℝ) < 4)
  constructor
  · rintro ⟨u, hL, hU, hz, _⟩
    rw [curvature] at hz
    have eq := exp_injective ((sub_eq_zero.mp
      ((mul_eq_zero.mp hz).resolve_left (P u).ne')).trans H.symm)
    rw [← eq]
    exact ⟨mul_le_mul_of_nonneg_left hL hs.le, mul_le_mul_of_nonneg_left hU hs.le⟩
  · rintro ⟨hl,hu⟩
    refine ⟨log 4/s, (le_div_iff₀ hs).mpr (by linarith),
      (div_le_iff₀ hs).mpr (by linarith), ?_, ?_, ?_⟩
    · rw [curvature, mul_div_cancel₀ _ hs.ne', H, sub_self, mul_zero]
    · intro t ht
      rw [curvature]
      apply mul_neg_of_pos_of_neg (P t)
      apply sub_neg.mpr
      exact (exp_lt_exp.mpr (show s*t < log 4 by
        linarith [(lt_div_iff₀ hs).mp ht])).trans_eq H
    · intro t ht
      rw [curvature]
      apply mul_pos (P t)
      apply sub_pos.mpr
      exact H.symm.trans_lt (exp_lt_exp.mpr (by linarith [(div_lt_iff₀ hs).mp ht]))

def vaf (o : ℝ) := o / (2*(1+o))

theorem small_iff {o : ℝ} (ho : 0 ≤ o) : vaf o < 1/100 ↔ o < 1/49 := by
  unfold vaf
  rw [div_lt_div_iff₀ (by positivity) (by norm_num)]
  constructor <;> intro h <;> linarith

/- a = odds at 10, q = exp(20s). Odds > 1 means majority mutant cells. -/
theorem constant_example :
    ∃ a q : ℝ, a = 1/250000 ∧ q > 1 ∧ vaf (a*q^2) < 1/100 ∧ 1 < a*q^3 := by
  exact ⟨1/250000, 65, by norm_num [vaf]⟩

theorem conditional_exclusion {a q : ℝ} (ha : (1/49:ℝ)^3 ≤ a)
    (h : vaf (a*q^2) < 1/100) : a*q^3 < 1 := by
  have pa : 0 < a := lt_of_lt_of_le (by norm_num) ha
  have b := (small_iff (by positivity : 0 ≤ a*q^2)).mp h
  have c := pow_lt_pow_left₀ b (by positivity) (by decide : (3:ℕ) ≠ 0)
  by_contra! hq
  have d : 1 ≤ (a*q^3)^2 := by nlinarith
  have e : a ≤ (a*q^2)^3 := calc
    a = a*1 := by ring
    _ ≤ a*(a*q^3)^2 := mul_le_mul_of_nonneg_left d pa.le
    _ = _ := by ring
  exact (not_lt_of_ge (ha.trans e)) c

/- g = log mutant abundance, n = log background pool. The observation
   model assumes a known coalescent clock with instantaneous rate exp(-n).
   Equality of these ideal rates is stronger than one sampled tree. -/
def observation (g n : ℝ) := vaf (exp (g-n))

theorem same_vaf_iff (g n G N : ℝ) :
    observation g n = observation G N ↔ G-g = N-n := by
  unfold observation vaf
  rw [div_eq_div_iff (by positivity) (by positivity)]
  constructor
  · intro h
    have e : exp (g-n) = exp (G-N) := by nlinarith
    linarith [exp_injective e]
  · intro h
    rw [show g-n = G-N by linarith]

theorem clock_identifies {g n G N : ℝ} (h : observation g n = observation G N)
    (hc : exp (-n) = exp (-N)) : g = G ∧ n = N := by
  have E := (same_vaf_iff g n G N).mp h
  have F := exp_injective hc
  constructor <;> linarith

/- Independent competing mortality, cumulative hazard m, multiplying a
   net density f by survival. The same bound holds for a rate per original
   cohort member. It does not bound selection under dependent censoring. -/
theorem truncation {m f : ℝ} (hm : 0 ≤ m) (hf : 0 ≤ f) :
    0 ≤ f - exp (-m)*f ∧ f - exp (-m)*f ≤ m*f := by
  have H := mul_le_mul_of_nonneg_right (exp_le_one_iff.mpr (neg_nonpos.mpr hm)) hf
  have K := mul_le_mul_of_nonneg_right (add_one_le_exp (-m)) hf
  constructor <;> linarith

/- Discrete quadrature: T contains event times, D independent death or
   censoring horizons, c nonnegative net hazard increments, w horizon masses.
   At time t, lowering fitness by d at age a attenuates clone-driven hazard
   by exp(-d*(t-a)₊). Weights need not be normalized for the comparison. -/
def hazardSum (T : Finset ℝ) (c : ℝ → ℝ) (a d u : ℝ) :=
  ∑ t ∈ T.filter (· ≤ u), c t * exp (-(d*max (t-a) 0))

def lifetime (T D : Finset ℝ) (c w : ℝ → ℝ) (a d : ℝ) :=
  ∑ u ∈ D, w u * (1 - exp (-hazardSum T c a d u))

theorem optimal_window (T D : Finset ℝ) {c w : ℝ → ℝ}
    (hc : ∀ t, 0 ≤ c t) (hw : ∀ u, 0 ≤ w u)
    {a b d e : ℝ} (age : a ≤ b) (dose : e ≤ d) (he : 0 ≤ e) (baseline : ℝ) :
    baseline - lifetime T D c w b e ≤ baseline - lifetime T D c w a d := by
  apply sub_le_sub_left
  apply Finset.sum_le_sum
  intro u _
  apply mul_le_mul_of_nonneg_left _ (hw u)
  apply sub_le_sub_left
  apply exp_le_exp.mpr
  apply neg_le_neg
  apply Finset.sum_le_sum
  intro t _
  apply mul_le_mul_of_nonneg_left _ (hc t)
  apply exp_le_exp.mpr
  apply neg_le_neg
  exact mul_le_mul dose (max_le_max (sub_le_sub_left age t) le_rfl)
    (le_max_right _ _) (he.trans dose)

end
#print axioms curvature
#print axioms late_crossing_iff
#print axioms small_iff
#print axioms constant_example
#print axioms conditional_exclusion
#print axioms same_vaf_iff
#print axioms clock_identifies
#print axioms truncation
#print axioms optimal_window
end Latency
