import Mathlib.Algebra.Order.Field.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.LinearCombination

/- Algebraic claims for the pulmonary hypertension analysis. -/
namespace PH
variable {K : Type*} [Field K]

section Identities

/-- The equilibrium reading for a single binding class. -/
def signal (T e a x : K) := T * (e + (1-e)/(1+a*x))

theorem signal_secant (T e a x y : K) (hxy : x ≠ y)
    (hx : 1 + a*x ≠ 0) (hy : 1 + a*y ≠ 0) :
    (signal T e a y - signal T e a x)/(x-y) =
      T * (1-e) * a / ((1+a*x)*(1+a*y)) := by
  have hd := sub_ne_zero.mpr hxy
  unfold signal
  field_simp
  ring

theorem signal_ratio (T e a x y z : K) (ht : T ≠ 0) (he : 1-e ≠ 0)
    (ha : a ≠ 0) (hxy : x ≠ y) (hyz : y ≠ z)
    (hx : 1+a*x ≠ 0) (hy : 1+a*y ≠ 0) (hz : 1+a*z ≠ 0) :
    ((signal T e a z - signal T e a y)/(y-z)) /
    ((signal T e a y - signal T e a x)/(x-y)) = (1+a*x)/(1+a*z) := by
  rw [signal_secant _ _ _ _ _ hyz hy hz, signal_secant _ _ _ _ _ hxy hx hy]
  field_simp

theorem signal_inverse (r a x z : K) (h : r*(1+a*z)=1+a*x) (hx : x ≠ z) :
    x - r*z ≠ 0 ∧ (r-1)/(x-r*z)=a := by
  have key : (x-r*z)*(1+a*z) = x-z := by linear_combination -z*h
  have hd : x-r*z ≠ 0 := by
    intro hd
    rw [hd,zero_mul] at key
    exact hx (sub_eq_zero.mp key.symm)
  exact ⟨hd, (div_eq_iff hd).mpr (by linear_combination h)⟩

theorem signal_single (r a e : K) (hx : 1+a ≠ 0) (hr : 1+e*a ≠ 0) :
    signal (r*(1+a)/(1+e*a)) e a 1 = r := by
  unfold signal
  rw [mul_one, div_mul_eq_mul_div]
  apply (div_eq_iff hr).mpr
  field_simp
  ring

theorem exchange_clocks (z v w t u : K) :
    t*u*w + (t+u)*v + z = u*t*w + (u+t)*v + z ∧
    (z+u*v) - (z+t*v) = (u-t)*v := by constructor <;> ring

theorem same_mean (x y r : K) :
    (r*(r*0+(1-r)*x)+(1-r)*y) - (r*(r*0+(1-r)*y)+(1-r)*x)
        = (1-r)^2*(y-x) := by ring

theorem scale_wall (E h s : K) (hs : s ≠ 0) : (E*s)*(h/s)=E*h := by
  field_simp

theorem wall_inverse (e h a b : K) (hab : b ≠ a) :
    (b*(e+h) - (a*e+b*h))/(b-a)=e ∧
    ((a*e+b*h) - a*(e+h))/(b-a)=h := by
  have hba := sub_ne_zero.mpr hab
  constructor <;> apply (div_eq_iff hba).mpr <;> ring

theorem geometric_ratio (d v : K) (hd : d ≠ 0) (hv : v ≠ 0) :
    ((d-v)/d)/(1-(d-v)/d)=(d-v)/v := by
  have h : 1-(d-v)/d=v/d := by field_simp; ring
  rw [h]
  field_simp

theorem forward_coupling (p v v₀ sv r : K) (hp : p ≠ 0) (hv : v ≠ 0)
    (h₀ : v-v₀ ≠ 0) (hs : sv ≠ 0) (hr : 1-r ≠ 0) :
    (p/(v-v₀))/(p/((1-r)*sv))=(sv/v)*(1-r)/(1-v₀/v) := by
  have h : 1-v₀/v=(v-v₀)/v := by field_simp
  rw [h]
  field_simp

theorem single_beat_ratio (p iso sv : K) (hp : p ≠ 0) (hs : sv ≠ 0) :
    ((iso-p)/sv)/(p/sv)=(iso-p)/p := by field_simp

theorem compartment_pressure (q d s u v r b : K) (hr : r+b+s-u-v ≠ 0) :
    (-q*v + (d-v+s)*(q*(u+v)/(r+b+s-u-v)))*(r+b+s-u-v)
      = q*((d+s)*(u+v)-v*(r+b+s)) := by
  field_simp
  ring

theorem fixed_flow_pair (q x y a b : K) :
    (q*x + q*y) - (q*a+q*b) = q*((x+y)-(a+b)) := by ring

theorem label_inverse (p s c : K) (h : s+c-1 ≠ 0) :
    (s*p+(1-c)*(1-p)-(1-c))/(s+c-1)=p := by
  apply (div_eq_iff h).mpr
  ring

theorem cell_average (w u v z : K) (h : 1-w ≠ 0) :
    w*(u+z)+(1-w)*(v-w*z/(1-w))=w*u+(1-w)*v := by
  field_simp
  ring

theorem covariance_switch (x y u v : K) :
    (x*u+y*v)-(x*v+y*u)=(x-y)*(u-v) := by ring

theorem censored_difference (a b y : K) :
    (a-y)^2-(b-y)^2 = a^2-b^2-2*y*(a-b) := by ring

theorem site_mean_change (w v x y a b : K) :
    (w*x+(1-w)*y)-(v*a+(1-v)*b) =
      w*(x-a)+(1-w)*(y-b)+(w-v)*(a-b) := by ring

theorem pooled_score (x y a b t : K) :
    (x+y)*t-(a+b) = (x*t-a)+(y*t-b) := by ring

theorem receptor_sign_factor (r d x y a b : K) :
    (1+a*d)*(r*(x*a+y*b))-r*a*(1+x*(1+a*d)+y*(1+b*d)) =
      r*(y*(b-a)-a) := by ring

end Identities

section Inequalities
variable [LinearOrder K] [IsStrictOrderedRing K]

/-- At fixed x, a decrease in the response forces b below a. -/
theorem decreasing_leg (s a b x y z : K) (hb : s ≤ b) (hx : 0 ≤ x)
    (hy : 0 ≤ y) (hyz : y < z)
    (h : (s+a*x+b*z)/(1+x+z) < (s+a*x+b*y)/(1+x+y)) : b < a := by
  have hz : 0 ≤ z := le_trans hy hyz.le
  have h' := (div_lt_div_iff₀ (by positivity : 0 < 1+x+z)
    (by positivity : 0 < 1+x+y)).mp h
  by_contra! hba
  have g : 0 ≤ b-s+(b-a)*x :=
    add_nonneg (sub_nonneg.mpr hb) (mul_nonneg (sub_nonneg.mpr hba) hx)
  have f : 0 ≤ (z-y)*(b-s+(b-a)*x) := mul_nonneg (sub_nonneg.mpr hyz.le) g
  linarith

theorem no_opposing_drops (s a b x y j k u v : K)
    (ha : s ≤ a) (hb : s ≤ b) (hx : 0 ≤ x) (hy : 0 ≤ y)
    (hj : 0 ≤ j) (hjk : j < k) (hu : 0 ≤ u) (huv : u < v)
    (f : (s+a*x+b*k)/(1+x+k) < (s+a*x+b*j)/(1+x+j))
    (g : (s+b*y+a*v)/(1+y+v) < (s+b*y+a*u)/(1+y+u)) : False :=
  (decreasing_leg s a b x j k hb hx hj hjk f).asymm
    (decreasing_leg s b a y u v ha hy hu huv g)

theorem repair_lower_bound (l r u e x y z : K)
    (hl : l-e ≤ x) (hr : r-e ≤ z) (hu : y ≤ u+e) (hy : min x z ≤ y) :
    min l r - u ≤ 2*e := by
  rcases le_total x z with left|right
  · rw [min_eq_left left] at hy
    linarith [min_le_left l r]
  · rw [min_eq_right right] at hy
    linarith [min_le_right l r]

theorem path_contraction (p q a b f g : K)
    (hf : a*p ≤ q) (hg : q ≤ a*p+1-a)
    (hb : 0 ≤ b) (hl : b*q ≤ f) (hr : f ≤ b*q+1-b)
    (he : g = a*b) : g*p ≤ f ∧ f ≤ g*p+1-g := by
  subst g
  constructor
  · linarith [mul_le_mul_of_nonneg_left hf hb]
  · linarith [mul_le_mul_of_nonneg_left hg hb]

theorem one_step_input (p q a : K) (ha : a < 1) :
    a*p ≤ q ∧ q ≤ a*p+1-a ↔
      ∃ u : K, 0 ≤ u ∧ u ≤ 1 ∧ q = a*p+(1-a)*u := by
  constructor
  · rintro ⟨hl,hu⟩
    have d : 0 < 1-a := sub_pos.mpr ha
    refine ⟨(q-a*p)/(1-a), div_nonneg (sub_nonneg.mpr hl) d.le, ?_, ?_⟩
    · apply (div_le_iff₀ d).mpr
      linarith
    · rw [mul_div_cancel₀ _ d.ne']
      ring
  · rintro ⟨u,h0,h1,hu⟩
    constructor
    · linarith [mul_nonneg (sub_nonneg.mpr ha.le) h0]
    · linarith [mul_nonneg (sub_nonneg.mpr ha.le) (sub_nonneg.mpr h1)]

theorem residual_bounds (r₀ r₁ b m f eps : K)
    (h₁ : b ≤ r₁) (hf' : f ≤ 1) (he : 0 ≤ eps) :
    (0 ≤ m ∧ m ≤ r₀-b ∧ r₀-r₁-eps ≤ m ∧ f*m ≤ r₀-r₁+eps) ↔
      (0 ≤ m ∧ ∃ c d δ : K,
        0 ≤ d ∧ 0 ≤ d+δ ∧ f*m ≤ c ∧ c ≤ m ∧ -eps ≤ δ ∧ δ ≤ eps ∧
        r₀ = b+m+d ∧ r₁ = b+m-c+d+δ) := by
  constructor
  · rintro ⟨hm,h0,h2,h3⟩
    let c := min m (r₀-r₁+eps)
    have h4 : f*m ≤ c := le_min (by nlinarith) h3
    have h5 : c ≤ m := min_le_left _ _
    have h6 : c ≤ r₀-r₁+eps := min_le_right _ _
    have h7 : r₀-r₁-eps ≤ c := le_min h2 (by linarith)
    have h8 : m-r₁+b ≤ c := le_min (by linarith) (by linarith)
    exact ⟨hm,c,r₀-b-m,c-r₀+r₁,by linarith,by linarith,h4,h5,by linarith,
      by linarith,by ring,by ring⟩
  · rintro ⟨hm,c,d,δ,hd,_,h2,h3,h4,h5,h6,h7⟩
    exact ⟨hm,by linarith,by linarith,by linarith⟩

theorem risk_interval (a w p : K) (hw : 0 < w) (hs : w < 1) :
    (0 ≤ a ∧ a ≤ 1 ∧ (p+w-1)/w ≤ a ∧ a ≤ p/w) ↔
      (0 ≤ a ∧ a ≤ 1 ∧ ∃ b : K, 0 ≤ b ∧ b ≤ 1 ∧ p=w*a+(1-w)*b) := by
  rw [div_le_iff₀ hw,le_div_iff₀ hw]
  have d : 0 < 1-w := sub_pos.mpr hs
  constructor
  · rintro ⟨h0,h1,h2,h3⟩
    refine ⟨h0,h1,(p-w*a)/(1-w),div_nonneg (by linarith) d.le,?_,?_⟩
    · apply (div_le_iff₀ d).mpr
      linarith
    · rw [mul_div_cancel₀ _ d.ne']
      ring
  · rintro ⟨h0,h1,b,h2,h3,h4⟩
    exact ⟨h0,h1,by linarith [mul_nonneg d.le (sub_nonneg.mpr h3)],
      by linarith [mul_nonneg d.le h2]⟩

theorem joint_binary (a b x : K) :
    max 0 (a+b-1) ≤ x ∧ x ≤ min a b ↔
    0 ≤ x ∧ 0 ≤ a-x ∧ 0 ≤ b-x ∧ 0 ≤ 1-a-b+x := by
  rw [max_le_iff, le_min_iff]
  constructor
  · rintro ⟨⟨h1,h2⟩,h3,h4⟩
    exact ⟨h1, by linarith, by linarith, by linarith⟩
  · rintro ⟨h1,h2,h3,h4⟩
    exact ⟨⟨h1,by linarith⟩,by linarith,by linarith⟩

theorem missing_loss_extrema (a b y : K) (h0 : 0 ≤ y) (h1 : y ≤ 1) :
    min (a^2-b^2) ((a-1)^2-(b-1)^2) ≤ (a-y)^2-(b-y)^2 ∧
    (a-y)^2-(b-y)^2 ≤ max (a^2-b^2) ((a-1)^2-(b-1)^2) := by
  rcases le_total a b with h|h
  · constructor
    · apply le_trans (min_le_left _ _)
      nlinarith
    · apply le_trans _ (le_max_right _ _)
      nlinarith [mul_nonneg (sub_nonneg.mpr h) (sub_nonneg.mpr h1)]
  · constructor
    · apply le_trans (min_le_right _ _)
      nlinarith [mul_nonneg (sub_nonneg.mpr h) (sub_nonneg.mpr h1)]
    · apply le_trans _ (le_max_left _ _)
      nlinarith

theorem receptor_increase (r d u x y a b : K)
    (hr : 0 < r) (hd : 0 ≤ d) (hx : 0 ≤ x) (hy : 0 ≤ y)
    (ha : 0 < a) (hb : 0 < b)
    (hu : u*(1+x*(1+a*d)+y*(1+b*d))=r*(x*a+y*b)) :
    0 < (1+a*d)*u-r*a ↔ a < y*(b-a) := by
  let D := 1+x*(1+a*d)+y*(1+b*d)
  have hp : 0 < D := by unfold D; positivity
  have eq : ((1+a*d)*u-r*a)*D=r*(y*(b-a)-a) := by
    rw [← receptor_sign_factor r d x y a b]
    unfold D
    linear_combination (1+a*d)*hu
  rw [← mul_pos_iff_of_pos_right hp, eq, mul_pos_iff_of_pos_left hr, sub_pos]

end Inequalities
end PH
