import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.Calculus.Deriv.Pow
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring
import Mathlib.Tactic.LinearCombination

/-! Frequency response in a rotating unit basis. Time is continuous. -/
noncomputable section
namespace Separator
open Set MeasureTheory Real

def inPhase (k ω : ℝ) : ℝ := k^2 / (k^2 + ω^2)
def outPhase (k ω : ℝ) : ℝ := k*ω / (k^2 + ω^2)

def harmonic (m R α β : ℝ) (c s : ℝ → ℝ) (t : ℝ) : ℝ :=
  m + R*(α*c t + β*s t)

variable {c s : ℝ → ℝ} {a b k ω : ℝ}

/-- c and s are any quadrature basis with c' = -ωs, s' = ωc. -/
theorem harmonic_lag (hk : 0 < k) (m R t : ℝ)
    (hc : HasDerivAt c (-ω*s t) t) (hs : HasDerivAt s (ω*c t) t) :
    let x := harmonic m R (inPhase k ω) (outPhase k ω) c s
    HasDerivAt x (k * ((m + R*c t) - x t)) t := by
  dsimp only
  apply ((((hc.const_mul (inPhase k ω)).fun_add
    (hs.const_mul (outPhase k ω))).const_mul R).const_add m).congr_deriv
  unfold harmonic inPhase outPhase
  have hp : 0 < k^2 + ω^2 := by positivity
  field_simp [hp.ne']
  ring

/-- An exact primitive for −x u' on a circle, allowing a constant offset. -/
theorem harmonic_area (hab : a ≤ b) (m R α β : ℝ)
    (hc : ∀ t ∈ Icc a b, HasDerivAt c (-ω*s t) t)
    (hs : ∀ t ∈ Icc a b, HasDerivAt s (ω*c t) t)
    (unit : ∀ t ∈ Icc a b, c t ^ 2 + s t ^ 2 = 1)
    (cc : c b = c a) (ss : s b = s a) :
    -(∫ t in a..b, harmonic m R α β c s t * (R * (-ω*s t))) =
    R^2*β*ω*(b-a)/2 := by
  have dc : ContinuousOn c (Icc a b) :=
    fun t ht => (hc t ht).continuousAt.continuousWithinAt
  have ds : ContinuousOn s (Icc a b) :=
    fun t ht => (hs t ht).continuousAt.continuousWithinAt
  have dx : ContinuousOn (harmonic m R α β c s) (Icc a b) :=
    continuousOn_const.add (((dc.const_mul α).add (ds.const_mul β)).const_mul R)
  have hc' : ContinuousOn (fun t => -(harmonic m R α β c s t * (R * (-ω*s t)))) (Icc a b) :=
    (dx.mul ((ds.const_mul (-ω)).const_mul R)).neg
  have hd : ∀ t ∈ uIcc a b, HasDerivAt (fun z =>
      -m*R*c z + R^2*α*(s z)^2/2 + R^2*β*(ω*z - s z*c z)/2)
      (-(harmonic m R α β c s t * (R * (-ω*s t)))) t := by
    rw [uIcc_of_le hab]
    intro t ht
    have d₁ := (hc t ht).const_mul (-m*R)
    have d₂ := (((hs t ht).fun_pow 2).const_mul (R^2*α)).div_const 2
    have d₃ := ((((hasDerivAt_id' t).const_mul ω).fun_sub
      ((hs t ht).fun_mul (hc t ht))).const_mul (R^2*β)).div_const 2
    apply ((d₁.fun_add d₂).fun_add d₃).congr_deriv
    unfold harmonic
    linear_combination (-R^2*β*ω/2) * unit t ht
  rw [← intervalIntegral.integral_neg,
      intervalIntegral.integral_eq_sub_of_hasDerivAt hd
        (hc'.intervalIntegrable_of_Icc hab), cc, ss]
  ring

theorem harmonic_norm (hk : 0 < k) (ω : ℝ) :
    inPhase k ω ^ 2 + outPhase k ω ^ 2 = inPhase k ω := by
  unfold inPhase outPhase
  have hp : 0 < k^2 + ω^2 := by positivity
  field_simp [hp.ne']

/-- The area per cycle peaks at ω = k, uniquely. -/
theorem frequency_max (hk : 0 < k) (hw : 0 < ω) :
    0 < outPhase k ω ∧ outPhase k ω ≤ 1/2 ∧
    (outPhase k ω = 1/2 ↔ ω = k) := by
  unfold outPhase
  have hp : 0 < k^2 + ω^2 := by positivity
  refine ⟨by positivity, (div_le_iff₀ hp).mpr ?_, ?_⟩
  · nlinarith [sq_nonneg (k-ω)]
  · rw [div_eq_iff hp.ne']
    constructor
    · intro he
      by_contra hn
      nlinarith [sq_pos_of_ne_zero (sub_ne_zero.mpr hn)]
    · intro he
      rw [he]
      ring

/-- At a single frequency two distinct speeds can give the same area. -/
theorem frequency_ambiguity (hk : 0 < k) (hw : 0 < ω) :
    outPhase (ω^2/k) ω = outPhase k ω := by
  unfold outPhase
  have h₁ : 0 < (ω^2/k)^2 + ω^2 := by positivity
  have h₂ : 0 < k^2 + ω^2 := by positivity
  rw [div_eq_div_iff h₁.ne' h₂.ne']
  field_simp
  ring

/-- The ratio of lower- to higher-frequency responses decreases with speed. -/
theorem frequency_order {l : ℝ} (hk : 0 < k) (hl : k < l)
    (ha : 0 < a) (hb : a < b) :
    outPhase k a * outPhase l b > outPhase k b * outPhase l a := by
  have hp : 0 < l := hk.trans hl
  have hq : 0 < b := ha.trans hb
  unfold outPhase
  field_simp
  nlinarith only [mul_pos
    (show 0 < l^2-k^2 by nlinarith) (show 0 < b^2-a^2 by nlinarith)]

end Separator
