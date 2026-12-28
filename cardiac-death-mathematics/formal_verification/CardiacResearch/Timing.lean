import Mathlib.Probability.Moments.Covariance
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

/-! Supplemental timing and matched-table calculations for Paper B.
Published inputs in literature/brs/paired_input.csv (A22, Table 2 total, change)
and evidence_matrix.csv (PMID 40512212). Certificates check consequences of
those transcriptions, not whether the sets of people or anatomical sites match. -/
namespace CardiacResearch.Timing
noncomputable section
open MeasureTheory ProbabilityTheory

def reconstructed (a r t : ℝ) : ℝ := (t^2 - a^2 - r^2)/(2*a*r)

section Population
variable {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω} [IsProbabilityMeasure μ]
variable {A R u v : Ω → ℝ}

/-- T is total recovery time and R the residual interval T−A. -/
theorem sum_covariance (hA : MemLp A 2 μ) (hR : MemLp R 2 μ) :
    cov[A+R,A+R; μ] = cov[A,A; μ] + cov[R,R; μ] + 2*cov[A,R; μ] ∧
    cov[A,A+R; μ] = cov[A,A; μ] + cov[A,R; μ] := by
  rw [covariance_add_left hA hR (hA.add hR),covariance_add_right hA hA hR,
    covariance_add_right hR hA hR,covariance_comm R A]
  exact ⟨by ring,rfl⟩

/-- Any common positive variance/covariance normalization, including the
usual paired-sample correction n/(n−1) on an empirical probability measure. -/
theorem recover_correlations (hA : MemLp A 2 μ) (hR : MemLp R 2 μ)
    {k a r t : ℝ} (_hk : 0 < k) (ha : 0 < a) (hr : 0 < r) (ht : 0 < t)
    (sa : k*cov[A,A; μ] = a^2) (sr : k*cov[R,R; μ] = r^2)
    (st : k*cov[A+R,A+R; μ] = t^2) :
    k*cov[A,R; μ]/(a*r) = reconstructed a r t ∧
    k*cov[A,A+R; μ]/(a*t) = (t^2+a^2-r^2)/(2*a*t) := by
  obtain ⟨x,y⟩ := sum_covariance hA hR
  rw [x] at st
  rw [y]
  unfold reconstructed
  constructor <;> field_simp <;> linarith

/-- The measured residual is (A+R+v)−(A+u) = R+v−u. Only the displayed
three cross-orthogonalities are needed. u and v may be dependent. -/
theorem timing_error (hA : MemLp A 2 μ) (hR : MemLp R 2 μ)
    (hu : MemLp u 2 μ) (hv : MemLp v 2 μ)
    (hAu : cov[A,u; μ] = 0) (hAv : cov[A,v; μ] = 0) (huR : cov[u,R; μ] = 0) :
    (A+R+v)-(A+u) = R+v-u ∧
    cov[A+u,R+v-u; μ] = cov[A,R; μ] + cov[u,v; μ] - cov[u,u; μ] := by
  constructor
  · funext i; simp only [Pi.sub_apply,Pi.add_apply]; ring
  · rw [covariance_add_left hA hu ((hR.add hv).sub hu),
      covariance_sub_right hA (hR.add hv) hu,covariance_sub_right hu (hR.add hv) hu,
      covariance_add_right hA hR hv,covariance_add_right hu hR hv,hAu,hAv,huR]
    ring

theorem independent_timing_error (hA : MemLp A 2 μ) (hR : MemLp R 2 μ)
    (hu : MemLp u 2 μ) (hv : MemLp v 2 μ)
    (hAu : IndepFun A u μ) (hAv : IndepFun A v μ) (huR : IndepFun u R μ) :
    cov[A+u,(A+R+v)-(A+u); μ] = cov[A,R; μ] + cov[u,v; μ] - cov[u,u; μ] := by
  obtain ⟨x,y⟩ := timing_error hA hR hu hv (hAu.covariance_eq_zero hA hu)
    (hAv.covariance_eq_zero hA hv) (huR.covariance_eq_zero hu hR)
  rw [x,y]

end Population

/-- A monotonicity certificate from a difference of two ratios.
The condition r² ≤ t²+a·b matters. Monotonicity is not global. -/
theorem sd_first {a b r t : ℝ} (ha : 0 < a) (hab : a ≤ b) (hr : 0 < r)
    (h : r^2 ≤ t^2+a*b) : reconstructed b r t ≤ reconstructed a r t := by
  have hb := ha.trans_le hab
  unfold reconstructed
  rw [div_le_div_iff₀ (by positivity) (by positivity)]
  have he := mul_nonneg (mul_nonneg (by positivity : 0 ≤ 2*r) (sub_nonneg.mpr hab))
    (sub_nonneg.mpr h)
  linarith only [he]

theorem sd_swap (a r t : ℝ) : reconstructed a r t = reconstructed r a t := by
  unfold reconstructed
  rw [show t^2-a^2-r^2 = t^2-r^2-a^2 by ring, show 2*a*r=2*r*a by ring]

theorem sd_total {a r t u : ℝ} (ha : 0 < a) (hr : 0 < r) (ht : 0 ≤ t) (htu : t ≤ u) :
    reconstructed a r t ≤ reconstructed a r u := by
  unfold reconstructed
  exact div_le_div_of_nonneg_right (by nlinarith) (by positivity)

/-- Closed ±0.05 ms rounding box for the three reported SDs. Both
extremal corners are members of the box. -/
theorem sd_box {a r t : ℝ} (ha : 35.05 ≤ a ∧ a ≤ 35.15)
    (hr : 39.05 ≤ r ∧ r ≤ 39.15) (ht : 24.75 ≤ t ∧ t ≤ 24.85) :
    reconstructed 35.15 39.15 24.75 ≤ reconstructed a r t ∧
    reconstructed a r t ≤ reconstructed 35.05 39.05 24.85 := by
  obtain ⟨a1,a2⟩ := ha
  obtain ⟨r1,r2⟩ := hr
  obtain ⟨t1,t2⟩ := ht
  have pa : 0 < a := by linarith
  have pr : 0 < r := by linarith
  have pt : 0 < t := by linarith
  constructor
  · calc
      _ ≤ reconstructed 35.15 39.15 t := sd_total (by norm_num) (by norm_num) (by norm_num) t1
      _ ≤ reconstructed a 39.15 t := sd_first pa a2 (by norm_num) (by nlinarith)
      _ ≤ reconstructed a r t := by
        rw [sd_swap a 39.15,sd_swap a r]
        exact sd_first pr r2 pa (by nlinarith)
  · calc
      _ ≤ reconstructed a r 24.85 := sd_total pa pr pt.le t2
      _ ≤ reconstructed 35.05 r 24.85 := sd_first (by norm_num) a1 pr (by nlinarith)
      _ ≤ reconstructed 35.05 39.05 24.85 := by
        rw [sd_swap 35.05 r,sd_swap 35.05 39.05]
        exact sd_first (by norm_num) r1 (by norm_num) (by nlinarith)

theorem timing_certificate :
    -0.7825 < reconstructed 35.1 39.1 24.8 ∧ reconstructed 35.1 39.1 24.8 < -0.7815 ∧
    0.1825 < ((24.8:ℝ)^2+35.1^2-39.1^2)/(2*35.1*24.8) ∧
    ((24.8:ℝ)^2+35.1^2-39.1^2)/(2*35.1*24.8) < 0.1835 ∧
    -0.783255 < reconstructed 35.15 39.15 24.75 ∧
    reconstructed 35.15 39.15 24.75 < -0.783245 ∧
    -0.780265 < reconstructed 35.05 39.05 24.85 ∧
    reconstructed 35.05 39.05 24.85 < -0.780255 := by
  norm_num [reconstructed]

/-- Joint table for the SAME n subjects at each measurement. -/
def gains (n pre post gain : ℕ) : Prop :=
  ∃ stable loss neither : ℕ, stable+loss = pre ∧ stable+gain = post ∧
    stable+loss+gain+neither = n

theorem gains_iff (n pre post gain : ℕ) :
    gains n pre post gain ↔ post-pre ≤ gain ∧ gain ≤ post ∧ pre+gain ≤ n := by
  constructor
  · rintro ⟨stable,loss,neither,h1,h2,h3⟩; omega
  · intro h
    exact ⟨post-gain,pre-(post-gain),n-(pre+gain),by omega,by omega,by omega⟩

theorem paired_certificate (g : ℕ) : gains 20 11 19 g ↔ g = 8 ∨ g = 9 := by
  rw [gains_iff]; omega

end
end CardiacResearch.Timing
