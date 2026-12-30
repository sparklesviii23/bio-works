import Mathlib.Analysis.Convex.SpecificFunctions.Basic
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring

/-! A contrast insensitive to individual affine trends. The observations
in the inner interval are compared with two outside intervals. -/
noncomputable section
namespace Separator
open Real

def average (c a b : ℝ) : ℝ := b + c*(b-a)

def contrast (u v w x y z : ℝ) : ℝ :=
  (w-v)*(y-x)+(v-u)*(y-z)

theorem corrected_affine (c a b s t α β : ℝ) :
    average c (a+(α+β*s)) (b+(α+β*t)) =
    average c a b + (α+β*average c s t) := by
  unfold average
  ring

theorem contrast_cancels (u v w x y z α β : ℝ) :
    contrast u v w (x+(α+β*u)) (y+(α+β*v)) (z+(α+β*w)) =
    contrast u v w x y z := by
  unfold contrast
  ring

theorem contrast_ordered {u v w x y z d : ℝ} (hu : u ≤ v) (hw : v ≤ w)
    (hx : x ≤ y) (hz : z ≤ y) (hd : 0 < d) :
    0 ≤ contrast u v w x y z / d := by
  exact div_nonneg (add_nonneg (mul_nonneg (sub_nonneg.mpr hw) (sub_nonneg.mpr hx))
    (mul_nonneg (sub_nonneg.mpr hu) (sub_nonneg.mpr hz))) hd.le

theorem contrast_flat (u v w x : ℝ) : contrast u v w x x x = 0 := by
  simp [contrast]

/-- Simultaneous interpolation of a corrected time and a corrected
reading on any one of the three intervals keeps the contrast affine. -/
theorem interpolate_outer (a u v w x y z b c : ℝ) :
    contrast (a*u+(1-a)*b) v w (a*x+(1-a)*c) y z =
    a*contrast u v w x y z + (1-a)*contrast b v w c y z := by
  unfold contrast
  ring

theorem interpolate_middle (a u v w x y z b c : ℝ) :
    contrast u (a*v+(1-a)*b) w x (a*y+(1-a)*c) z =
    a*contrast u v w x y z + (1-a)*contrast u b w x c z := by
  unfold contrast
  ring

theorem interpolate_last (a u v w x y z b c : ℝ) :
    contrast u v (a*w+(1-a)*b) x y (a*z+(1-a)*c) =
    a*contrast u v w x y z + (1-a)*contrast u v b x y c := by
  unfold contrast
  ring

def evidence (r x : ℝ) : ℝ := 2/(1+exp (r*x))

theorem evidence_pos (r x : ℝ) : 0 < evidence r x := by
  unfold evidence
  positivity

theorem evidence_symmetry (r x : ℝ) : evidence r x + evidence r (-x) = 2 := by
  unfold evidence
  rw [mul_neg, exp_neg]
  have hx := exp_pos (r*x)
  field_simp
  ring

theorem evidence_antitone {r : ℝ} (hr : 0 ≤ r) : Antitone (evidence r) := by
  intro x y h
  exact div_le_div_of_nonneg_left (by norm_num) (by positivity)
    (add_le_add_right (exp_le_exp.mpr (mul_le_mul_of_nonneg_left h hr)) _)

theorem fair_pair {r m : ℝ} (a : ℝ) (hr : 0 ≤ r) (hm : 0 ≤ m) :
    evidence r (m+a) + evidence r (m-a) ≤ 2 := by
  have p := evidence_antitone hr (show a ≤ m+a by linarith)
  have q := evidence_antitone hr (show -a ≤ m-a by linarith)
  exact (add_le_add p q).trans_eq (evidence_symmetry r a)

/-- Exact rejection probability, averaging two independent equally likely
signs for each fixed error magnitude. A row is (true contrast, magnitude). -/
def rejectProb (r T p : ℝ) : List (ℝ × ℝ) → ℝ
  | [] => if T ≤ p then 1 else 0
  | (m,a) :: l =>
    (rejectProb r T (p*evidence r (m+a)) l + rejectProb r T (p*evidence r (m-a)) l)/2

theorem finite_sign_risk (l : List (ℝ × ℝ)) {r T : ℝ}
    (hr : 0 ≤ r) (h : ∀ i ∈ l, 0 ≤ i.1) (p : ℝ) (hp : 0 ≤ p) :
    T * rejectProb r T p l ≤ p := by
  induction l generalizing p with
  | nil =>
    simp only [rejectProb]
    split <;> simp_all
  | cons row l ih =>
    obtain ⟨m,a⟩ := row
    have hm : 0 ≤ m := h (m,a) (List.mem_cons_self ..)
    have ht : ∀ i ∈ l, 0 ≤ i.1 := fun i hi => h i (List.mem_cons_of_mem _ hi)
    have left := ih ht _ (mul_nonneg hp (evidence_pos r (m+a)).le)
    have right := ih ht _ (mul_nonneg hp (evidence_pos r (m-a)).le)
    have pair := mul_le_mul_of_nonneg_left (fair_pair a hr hm) hp
    rw [rejectProb]
    linarith only [left,right,pair]

theorem half_percent (l : List (ℝ × ℝ)) (h : ∀ i ∈ l, 0 ≤ i.1) :
    rejectProb (1/4) 200 1 l ≤ 1/200 := by
  have h1 := finite_sign_risk l (T:=200) (r:=1/4) (by norm_num) h 1 (by norm_num)
  linarith only [h1]

/-- Reciprocals of the products of evidence factors along a line. -/
def inverseProduct (r t : ℝ) : List (ℝ × ℝ) → ℝ
  | [] => 1
  | (x,y) :: l => (1+exp (r*(t*x+(1-t)*y)))/2 * inverseProduct r t l

def capital (r t : ℝ) : List (ℝ × ℝ) → ℝ
  | [] => 1
  | (x,y) :: l => evidence r (t*x+(1-t)*y) * capital r t l

theorem inverse_positive (l : List (ℝ × ℝ)) (r t : ℝ) :
    0 < inverseProduct r t l := by
  induction l with
  | nil => simp [inverseProduct]
  | cons row l ih =>
    obtain ⟨x,y⟩ := row
    rw [inverseProduct]
    exact mul_pos (by positivity) ih

theorem exact_reciprocal (l : List (ℝ × ℝ)) (r t : ℝ) :
    capital r t l * inverseProduct r t l = 1 := by
  induction l with
  | nil => simp [capital,inverseProduct]
  | cons row l ih =>
    obtain ⟨x,y⟩ := row
    rw [capital,inverseProduct,mul_mul_mul_comm,ih,mul_one]
    unfold evidence
    field_simp

/-- Each reciprocal is a sum of exponentials of affine functions. The
additional exponent lets the induction proceed without a powerset sum. -/
theorem inverse_convex (l : List (ℝ × ℝ)) (r : ℝ) {a : ℝ} (ha : 0 ≤ a)
    (ha1 : a ≤ 1) (p q : ℝ) :
    exp (a*p+(1-a)*q)*inverseProduct r a l ≤
    a*(exp p*inverseProduct r 1 l)+(1-a)*(exp q*inverseProduct r 0 l) := by
  induction l generalizing p q with
  | nil =>
    simp only [inverseProduct,mul_one]
    exact convexOn_exp.2 (Set.mem_univ p) (Set.mem_univ q) ha
      (sub_nonneg.mpr ha1) (by ring)
  | cons row l ih =>
    obtain ⟨x,y⟩ := row
    have left := ih p q
    have right := ih (p+r*x) (q+r*y)
    rw [show a*(p+r*x)+(1-a)*(q+r*y) = a*p+(1-a)*q+r*(a*x+(1-a)*y) by ring,
        exp_add, exp_add p, exp_add q] at right
    simp only [inverseProduct,sub_self,zero_mul,add_zero,one_mul,sub_zero,zero_add]
    linarith only [left,right]

/-- Passing both endpoint thresholds certifies the entire line segment.
Apply successively to the three carryover coordinates. -/
theorem inside_threshold (l : List (ℝ × ℝ)) (r : ℝ) {a T : ℝ}
    (ha : 0 ≤ a) (ha1 : a ≤ 1) (ht : 0 ≤ T)
    (h1 : T ≤ capital r 1 l) (h0 : T ≤ capital r 0 l) :
    T ≤ capital r a l := by
  have one := (mul_le_mul_of_nonneg_right h1 (inverse_positive l r 1).le).trans_eq
    (exact_reciprocal l r 1)
  have zero := (mul_le_mul_of_nonneg_right h0 (inverse_positive l r 0).le).trans_eq
    (exact_reciprocal l r 0)
  have base := inverse_convex l r ha ha1 0 0
  simp only [mul_zero,add_zero,exp_zero,one_mul] at base
  have bd := add_le_add (mul_le_mul_of_nonneg_left one ha)
    (mul_le_mul_of_nonneg_left zero (sub_nonneg.mpr ha1))
  apply le_of_mul_le_mul_right _ (inverse_positive l r a)
  rw [exact_reciprocal]
  linarith only [bd,mul_le_mul_of_nonneg_left base ht]

end Separator
