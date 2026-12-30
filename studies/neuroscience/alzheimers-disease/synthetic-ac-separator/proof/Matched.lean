import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

/-! Cross-period products. Coordinates are cosine plus i times sine. -/
noncomputable section
namespace Separator

open scoped ComplexConjugate

/-- An unknown phase disappears from the cross-product. -/
theorem personal_phase (p h : ℂ) (g : ℝ) :
    conj p * ((g:ℂ)*h*p) = (‖p‖^2:ℝ)*(g:ℂ)*h := by
  rw [Complex.sq_norm, Complex.normSq_apply]
  apply Complex.ext <;> simp [Complex.mul_re,Complex.mul_im] <;> ring

/-- Only cross-repeat errors remain after expanding one product. -/
theorem repeat_expansion (p y e f : ℂ) :
    conj (p+e)*(y+f) = conj p*y + conj p*f + conj e*y + conj e*f := by
  rw [map_add]
  ring

/-- Two independent sign assignments remove any fixed additive cross-repeat
error when the distribution of that error ignores the assignments. -/
theorem signed_repeats (p y e f : ℂ) :
    conj (p+e)*(y+f) + conj (p+e)*(y-f) +
    conj (p-e)*(y+f) + conj (p-e)*(y-f) = 4*(conj p*y) := by
  rw [map_add,map_sub]
  ring

/-- The worst quadrature over a reciprocal interval occurs at either end. -/
theorem reciprocal_interval {a x : ℝ} (lower : a ≤ x) (upper : a*x ≤ 1) :
    a/(1+a^2) ≤ x/(1+x^2) := by
  apply (div_le_div_iff₀ (by positivity) (by positivity)).2
  nlinarith only [mul_nonneg (sub_nonneg.mpr lower) (sub_nonneg.mpr upper)]

/-- True aggregate lag has a margin in two projections, even for mixed speeds. -/
theorem mixed_phase {ι : Type} (s : Finset ι) (r g α β : ι → ℝ)
    {l m : ℝ} (hl : 0 < l) (hm : 0 < m)
    (hr : ∀ i ∈ s, 0 ≤ r i) (hg : ∀ i ∈ s, m ≤ g i)
    (ha : ∀ i ∈ s, α i ≤ 1) (hb : ∀ i ∈ s, 2*l ≤ β i) :
    2*l*m*(∑ i ∈ s, r i) ≤ (∑ i ∈ s, β i*g i*r i) ∧
    l*m*(∑ i ∈ s, r i) ≤ (∑ i ∈ s, β i*g i*r i) - l*(∑ i ∈ s, α i*g i*r i) := by
  constructor
  · rw [Finset.mul_sum]
    apply Finset.sum_le_sum
    intro i hi
    have h := mul_le_mul (hb i hi) (hg i hi) hm.le (le_trans (by positivity) (hb i hi))
    exact mul_le_mul_of_nonneg_right h (hr i hi)
  rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_sub_distrib]
  apply Finset.sum_le_sum
  intro i hi
  have one : l*α i ≤ l := by simpa using mul_le_mul_of_nonneg_left (ha i hi) hl.le
  have h : l ≤ β i - l*α i := by linarith [hb i hi]
  have z := mul_le_mul h (hg i hi) hm.le (hl.le.trans h)
  have w := mul_le_mul_of_nonneg_right z (hr i hi)
  linarith only [w]

/-- Class A is 0, B is 1, C is 2. -/
def phaseDecision (v a b : ℝ) : ℕ :=
  if max a b ≤ 0 then 1 else if 0 < v then 0 else 2

/-- Robust decision under a positive underlying lag. -/
theorem matched_lag {v a v' a' d : ℝ} (b' : ℝ)
    (hv : d ≤ v) (ha : d ≤ a) (ev : |v'-v| < d) (ea : |a'-a| < d) :
    phaseDecision v' a' b' = 0 := by
  have p : 0 < v' := by linarith [(abs_lt.mp ev).1]
  have q : 0 < a' := by linarith [(abs_lt.mp ea).1]
  have w : ¬ max a' b' ≤ 0 := by linarith [le_max_left a' b']
  simp [phaseDecision,w,p]

/-- A direct response with sufficiently large positive gain. -/
theorem matched_direct {l m r d v' b' : ℝ} (a' : ℝ)
    (hl : 0 < l) (hd : m*r ≤ d)
    (ev : |v'-(-l*d)| < l*m*r) (eb : |b'-2*l*(d-m*r/2)| < l*m*r) :
    phaseDecision v' a' b' = 2 := by
  have h := mul_le_mul_of_nonneg_left hd hl.le
  have p : ¬ 0 < v' := by linarith [(abs_lt.mp ev).2]
  have q : 0 < b' := by linarith [(abs_lt.mp eb).1]
  have w : ¬ max a' b' ≤ 0 := by linarith [le_max_right a' b']
  simp [phaseDecision,w,p]

/-- A retained constant has no time-varying harmonic. -/
theorem matched_retained {a' b' d : ℝ} (v' : ℝ)
    (ea : |a'+d| < d) (eb : |b'+d| < d) :
    phaseDecision v' a' b' = 1 := by
  have h : max a' b' ≤ 0 := max_le (by linarith [(abs_lt.mp ea).2])
                                    (by linarith [(abs_lt.mp eb).2])
  simp [phaseDecision,h]

end Separator
