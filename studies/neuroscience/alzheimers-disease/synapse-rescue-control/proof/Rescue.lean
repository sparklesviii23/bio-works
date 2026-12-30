import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring
import Mathlib.Tactic.LinearCombination

/-! [SYNTHETIC SINGLE-SYNAPSE ENVIRONMENT — OPTIMAL DESIGN]
Constant-rate segments, flux identifiability and the reduced control model.
-/
noncomputable section
namespace Rescue
open Real Filter Topology

/-- Exact flow of x' = d - l x over a constant-rate segment. -/
def flow (d l x t : ℝ) : ℝ :=
  if l = 0 then x + d*t else d/l + (x-d/l)*exp (-(l*t))

variable {d l x y t θ k f u v a c s : ℝ}

theorem flow_initial (d l x : ℝ) : flow d l x 0 = x := by
  by_cases h : l = 0 <;> simp [flow, h]

theorem flow_derivative (d l x t : ℝ) :
    HasDerivAt (flow d l x) (d - l * flow d l x t) t := by
  unfold flow
  by_cases h : l = 0
  · subst l
    simpa using (((hasDerivAt_id' t).const_mul d).const_add x)
  · have hd := (((((hasDerivAt_id' t).const_mul l).neg).exp).const_mul (x-d/l)).const_add (d/l)
    simp only [ite_eq_right h]
    have eq : d - l*(d/l + (x-d/l)*exp (-(l*t))) =
        (x-d/l)*(exp (-(l*t)) * -(l*1)) := by
      rw [mul_add, mul_div_cancel₀ _ h]
      ring
    rw [eq]
    exact hd

theorem flow_limit (hl : 0 < l) (d x : ℝ) :
    Tendsto (flow d l x) atTop (𝓝 (d/l)) := by
  have ht : Tendsto (fun t : ℝ => -(l*t)) atTop atBot :=
    tendsto_neg_atTop_atBot.comp (Tendsto.const_mul_atTop hl tendsto_id)
  have he : Tendsto (fun t => exp (-(l*t))) atTop (𝓝 0) :=
    Real.tendsto_exp_atBot.comp ht
  unfold flow
  simpa [hl.ne'] using ((he.const_mul (x-d/l)).const_add (d/l))

theorem flow_lower (hl : 0 < l) (hx : θ ≤ x) (hd : θ ≤ d/l) (ht : 0 ≤ t) :
    θ ≤ flow d l x t := by
  have h1 := mul_nonneg (sub_nonneg.mpr hx) (exp_pos (-(l*t))).le
  have h2 := mul_nonneg (sub_nonneg.mpr hd)
    (sub_nonneg.mpr (exp_le_one_iff.mpr (neg_nonpos.mpr (mul_nonneg hl.le ht))))
  rw [flow, ite_eq_right hl.ne']
  linarith

theorem flow_upper (hl : 0 < l) (hx : x < θ) (hd : d/l < θ) (ht : 0 ≤ t) :
    flow d l x t < θ := by
  have h1 := mul_pos (sub_pos.mpr hx) (exp_pos (-(l*t)))
  have h2 := mul_nonneg (sub_nonneg.mpr hd.le)
    (sub_nonneg.mpr (exp_le_one_iff.mpr (neg_nonpos.mpr (mul_nonneg hl.le ht))))
  rw [flow, ite_eq_right hl.ne']
  linarith

/-- Starting at or above the cutoff, a finite strict crossing requires
the asymptote to be strictly lower. -/
theorem crossing (hl : 0 < l) (hx : θ ≤ x) :
    (∃ t : ℝ, 0 ≤ t ∧ flow d l x t < θ) ↔ d/l < θ := by
  constructor
  · rintro ⟨t, ht, h⟩
    exact lt_of_not_ge fun hd => h.not_ge (flow_lower hl hx hd ht)
  · intro hd
    exact ((eventually_ge_atTop (0 : ℝ)).and
      ((flow_limit hl d x).eventually (gt_mem_nhds hd))).exists

/-- Net PS flux. k includes both outward routes. -/
def flux (k f x : ℝ) : ℝ := k*(1-2*x) - f*x

def lipid (k f x t : ℝ) : ℝ := flow k (2*k+f) x t

theorem lipid_derivative (k f x t : ℝ) :
    HasDerivAt (lipid k f x) (flux k f (lipid k f x t)) t := by
  unfold flux lipid
  convert flow_derivative k (2*k+f) x t using 1
  ring

theorem recovery (hk : 0 ≤ k) (hf : 0 ≤ f) (hx : θ ≤ x) :
    (∃ t : ℝ, 0 ≤ t ∧ lipid k f x t < θ) ↔ k*(1-2*θ) < f*θ := by
  rcases (show 0 ≤ 2*k+f by linarith).eq_or_lt with he | hp
  · have h0 : k = 0 := by linarith
    have h1 : f = 0 := by linarith
    simp [lipid, flow, h0, h1, not_lt.mpr hx]
  · unfold lipid
    rw [crossing hp hx, div_lt_iff₀ hp]
    constructor <;> intro h <;> linarith

theorem recovery_with_leak {outward leak : ℝ} (ho : 0 ≤ outward) (hr : 0 ≤ leak)
    (hf : 0 ≤ f) (hx : θ ≤ x) :
    (∃ t : ℝ, 0 ≤ t ∧ lipid (outward + leak) f x t < θ) ↔
      (outward + leak)*(1-2*θ) < f*θ :=
  recovery (add_nonneg ho hr) hf hx

theorem trap (hk : 0 ≤ k) (hf : 0 ≤ f) (hx : θ ≤ x) :
    (∀ t : ℝ, 0 ≤ t → θ ≤ lipid k f x t) ↔ f*θ ≤ k*(1-2*θ) := by
  simpa using not_congr (recovery hk hf hx)

/-- Both exact slopes recover the intercept and the inward rate. -/
theorem inverse_flux (h : x ≠ y) (k f : ℝ) :
    (y*flux k f x - x*flux k f y)/(y-x) = k ∧
    ((1-2*y)*flux k f x - (1-2*x)*flux k f y)/(y-x) = f := by
  unfold flux
  constructor <;> rw [div_eq_iff (sub_ne_zero.mpr (Ne.symm h))] <;> ring

theorem identify_both (h : x ≠ y)
    (hx : flux k f x = flux u v x) (hy : flux k f y = flux u v y) :
    k = u ∧ f = v := by
  have i := inverse_flux h k f
  rw [hx, hy] at i
  have j := inverse_flux h u v
  exact ⟨i.1.symm.trans j.1, i.2.symm.trans j.2⟩

theorem identify_known_leak (h : x ≠ y) (leak : ℝ)
    (hx : flux (k+leak) f x = flux (u+leak) v x)
    (hy : flux (k+leak) f y = flux (u+leak) v y) :
    k = u ∧ f = v := by
  obtain ⟨hk, hf⟩ := identify_both h hx hy
  exact ⟨add_right_cancel hk, hf⟩

theorem leak_alias (outward leak f x δ : ℝ) :
    flux ((outward+δ)+(leak-δ)) f x = flux (outward+leak) f x := by
  unfold flux
  ring

theorem one_slope_alias (k f x δ : ℝ) :
    flux (k-δ*x) f x = flux k (f+δ*(1-2*x)) x := by
  unfold flux
  ring

/-- b is the fraction of engulfment suppressed, z and q are the positive
and negative contributions per unit of suppression. -/
def fixed (d l z q b : ℝ) : ℝ := (d + b*(z-q))/l

variable {b₁ b₂ z q : ℝ}

theorem equilibrium (hl : 0 < l) (d z q b : ℝ) :
    d+b*(z-q)-l*fixed d l z q b = 0 := by
  unfold fixed
  rw [mul_div_cancel₀ _ hl.ne', sub_self]

theorem blockade_sign (hl : 0 < l) (hb : b₁ < b₂) (d z q : ℝ) :
    fixed d l z q b₁ < fixed d l z q b₂ ↔ q < z := by
  unfold fixed
  rw [div_lt_div_iff_of_pos_right hl, add_lt_add_iff_left]
  constructor
  · intro h
    exact lt_of_not_ge fun hn => h.not_ge
      (mul_le_mul_of_nonpos_right hb.le (sub_nonpos.mpr hn))
  · intro h
    exact mul_lt_mul_of_pos_right hb (sub_pos.mpr h)

theorem fleeting_to_sustained (hl : 0 < l) (hb : b₁ < b₂) (hz : q < z)
    (ht : 0 < t) (d x : ℝ) :
    flow (d+b₁*(z-q)) l x t < flow (d+b₂*(z-q)) l x t := by
  have h := (blockade_sign hl hb d z q).mpr hz
  have he := exp_lt_one_iff.mpr (neg_lt_zero.mpr (mul_pos hl ht))
  have p := mul_pos (sub_pos.mpr h) (sub_pos.mpr he)
  unfold fixed at p
  simp only [flow, ite_eq_right hl.ne']
  linarith

theorem cliff (hl : 0 < l) (hz : q < z) (d b : ℝ) :
    0.6 < fixed d l z q b ↔ (0.6*l - d)/(z-q) < b := by
  unfold fixed
  rw [lt_div_iff₀ hl, div_lt_iff₀ (sub_pos.mpr hz)]
  constructor <;> intro h <;> linarith

theorem late_crossing (hl : 0 < l) (h : θ < d/l) (x : ℝ) :
    ∀ᶠ t : ℝ in atTop, θ < flow d l x t :=
  (flow_limit hl d x).eventually (lt_mem_nhds h)

theorem tau_growth {gain burden : ℝ} (hg : 0 < gain) (hb : 0 < burden) (h : ℝ) :
    0 < gain*(h-0.6)*burden ↔ 0.6 < h := by
  rw [mul_pos_iff_of_pos_right hb, mul_pos_iff_of_pos_left hg, sub_pos]

/-- At the threshold the tau growth term vanishes. -/
theorem critical_balance (gain burden : ℝ) :
    gain*(0.6-0.6)*burden = 0 := by ring

/-- A common residual cancels only with correctly scaled subtraction. -/
theorem reference (p lag g : ℝ) : p + g*lag - g*lag = p := by ring

theorem mismatched_reference (p lag g g' : ℝ) :
    p + g*lag - g'*lag = p + (g-g')*lag := by ring

/-- Dimensionless controls on the unit cube. -/
def active (a : ℝ) : ℝ := 0.032*(1-0.65*a)
def scramble (a s : ℝ) : ℝ := active a*(1-0.8*s)+0.002
def inward (a c : ℝ) : ℝ := 0.10+0.06*a+0.025*c
def drive (a s : ℝ) : ℝ := 0.18+0.54*(1-a)+0.42*s
def brake (c s : ℝ) : ℝ := 0.8+0.35*c-0.25*s
def gain (a c s : ℝ) : ℝ := 0.65*a+0.45*c+0.30*s-0.35*c^2-0.55

/-- Uniform vulnerability on [0,1] defines the repairable fraction by length.
Only contacts that also clear the lipid flag in a subcritical circuit qualify. -/
def healthy (a c s : ℝ) : ℝ :=
  if scramble a s*(1-2*0.1) < inward a c*0.1 ∧ drive a s/brake c s < 0.6
  then min 1 (max 0 (gain a c s)) else 0

def repairFloor (a c : ℝ) : ℝ :=
  (0.55-0.65*a-0.45*c+0.35*c^2)/0.30
def lipidFloor (a c : ℝ) : ℝ :=
  ((active a+0.002)*0.8-inward a c*0.1)/(0.64*active a)
def noiseCeiling (a c : ℝ) : ℝ :=
  (0.54*a+0.21*c-0.24)/0.57

theorem untreated : healthy 0 0 0 = 0 := by
  norm_num [healthy, scramble, active, inward]

theorem active_pos (ha : a ≤ 1) : 0 < active a := by
  unfold active
  linarith

theorem positive_brake (hc : 0 ≤ c) (hs : s ≤ 1) : 0 < brake c s := by
  unfold brake
  linarith

theorem effect (a c s : ℝ) :
    healthy 0 0 0 < healthy a c s ↔ 0 < gain a c s ∧
      scramble a s*(1-2*0.1) < inward a c*0.1 ∧ drive a s/brake c s < 0.6 := by
  rw [untreated]
  unfold healthy
  split
  · rename_i h
    simp [h]
  · rename_i h
    simp [h]

theorem lipid_bound (ha : a ≤ 1) (c s : ℝ) :
    scramble a s*(1-2*0.1) < inward a c*0.1 ↔ lipidFloor a c < s := by
  have hp : 0 < 0.64*active a := mul_pos (by norm_num) (active_pos ha)
  unfold scramble lipidFloor
  rw [div_lt_iff₀ hp]
  constructor <;> intro h <;> linarith

theorem circuit_bound (hc : 0 ≤ c) (hs : s ≤ 1) (a : ℝ) :
    drive a s/brake c s < 0.6 ↔ s < noiseCeiling a c := by
  rw [div_lt_iff₀ (positive_brake hc hs)]
  unfold brake drive noiseCeiling
  rw [lt_div_iff₀ (by norm_num : (0 : ℝ) < 0.57)]
  constructor <;> intro h <;> linarith

theorem repair_bound (a c s : ℝ) : 0 < gain a c s ↔ repairFloor a c < s := by
  unfold gain repairFloor
  rw [div_lt_iff₀ (by norm_num : (0 : ℝ) < 0.30)]
  constructor <;> intro h <;> linarith

/-- Exact interval for sparing, at fixed clearance and calming.
Intersect it with [0,1] for the control cube. -/
theorem combination (ha : a ≤ 1) (hc : 0 ≤ c) (hs : s ≤ 1) :
    healthy 0 0 0 < healthy a c s ↔
      max (repairFloor a c) (lipidFloor a c) < s ∧ s < noiseCeiling a c := by
  rw [effect, repair_bound, lipid_bound ha, circuit_bound hc hs,
    max_lt_iff, and_assoc]

/-- Joint interpretation through the two continuous-time dynamics. -/
theorem segment (ha₀ : 0 ≤ a) (ha : a ≤ 1) (hc : 0 ≤ c) (hs : s ≤ 1)
    (hx : 0.1 ≤ x) (hy : y < 0.6) :
    healthy 0 0 0 < healthy a c s ↔
      0 < gain a c s ∧
      (∃ t : ℝ, 0 ≤ t ∧ lipid (scramble a s) (inward a c) x t < 0.1) ∧
      drive a s/brake c s < 0.6 ∧
      (∀ t : ℝ, 0 ≤ t → flow (drive a s) (brake c s) y t < 0.6) := by
  have hk : 0 ≤ scramble a s := by
    unfold scramble
    have hu : 0 < 1-0.8*s := by linarith
    have hp := mul_pos (active_pos ha) hu
    linarith
  have hf : 0 ≤ inward a c := by unfold inward; linarith
  rw [effect, recovery hk hf hx]
  constructor
  · rintro ⟨hg, hp, hn⟩
    exact ⟨hg, hp, hn, fun _ ht => flow_upper (positive_brake hc hs) hy hn ht⟩
  · rintro ⟨hg, hp, hn, _⟩
    exact ⟨hg, hp, hn⟩

theorem example_fraction : healthy 0.8 0.65 0.55 = 0.279625 := by
  norm_num [healthy, scramble, active, inward, drive, brake, gain, min_def, max_def]

theorem example_bounds :
    max (repairFloor 0.8 0.65) (lipidFloor 0.8 0.65) < 0.55 ∧
    (0.55 : ℝ) < noiseCeiling 0.8 0.65 := by
  apply (combination (by norm_num) (by norm_num) (by norm_num)).mp
  rw [untreated, example_fraction]
  norm_num

theorem example_overshoot :
    0 < gain 0.8 0.65 1 ∧ 0.6 < drive 0.8 1/brake 0.65 1 ∧ healthy 0.8 0.65 1 = 0 := by
  norm_num [gain, drive, brake, healthy]

end Rescue
