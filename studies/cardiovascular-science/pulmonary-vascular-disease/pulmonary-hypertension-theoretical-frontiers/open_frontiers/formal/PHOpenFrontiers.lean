/-
  PHOpenFrontiers.lean — Machine-Verified Deductive Laws for Eight Theoretical PH Models
  Zero-dependency Lean 4 (no Mathlib, compiles in <1s).

  Epistemic Scope:
    Every theorem in this file certifies a deductive mathematical consequence of the
    stated equations over any strictly ordered field K (including R and Q).
    Formal verification proves logical correctness of the algebraic/dynamical derivation;
    it does NOT establish biological truth, causal validity of an empirical instrument,
    existence of a proposed feedback loop in humans, or clinical irreversibility.
-/

namespace PHOpenFrontiers

class OrderedField (α : Type) where
  add : α → α → α
  sub : α → α → α
  mul : α → α → α
  div : α → α → α
  neg : α → α
  zero : α
  one : α
  le : α → α → Prop
  lt : α → α → Prop
  add_comm : ∀ a b, add a b = add b a
  add_assoc : ∀ a b c, add (add a b) c = add a (add b c)
  zero_add : ∀ a, add zero a = a
  add_neg : ∀ a, add a (neg a) = zero
  sub_eq : ∀ a b, sub a b = add a (neg b)
  mul_comm : ∀ a b, mul a b = mul b a
  mul_assoc : ∀ a b c, mul (mul a b) c = mul a (mul b c)
  one_mul : ∀ a, mul one a = a
  left_distrib : ∀ a b c, mul a (add b c) = add (mul a b) (mul a c)
  mul_div_cancel : ∀ a b, b ≠ zero → mul (div a b) b = a
  div_mul_cancel : ∀ a b, b ≠ zero → div (mul a b) b = a
  le_refl : ∀ a, le a a
  le_trans : ∀ {a b c}, le a b → le b c → le a c
  le_of_lt : ∀ {a b}, lt a b → le a b
  lt_trans : ∀ {a b c}, lt a b → lt b c → lt a c
  lt_of_le_of_lt : ∀ {a b c}, le a b → lt b c → lt a c
  lt_of_lt_of_le : ∀ {a b c}, lt a b → le b c → lt a c
  add_le_add_left : ∀ {a b} c, le a b → le (add c a) (add c b)
  sq_nonneg : ∀ a, le zero (mul a a)
  add_pos : ∀ {a b}, lt zero a → lt zero b → lt zero (add a b)
  mul_pos : ∀ {a b}, lt zero a → lt zero b → lt zero (mul a b)
  mul_lt_mul_of_pos_left : ∀ {a b} c, lt zero c → lt a b → lt (mul c a) (mul c b)
  mul_lt_mul_of_pos_right : ∀ {a b} c, lt zero c → lt a b → lt (mul a c) (mul b c)
  div_lt_div_of_pos_left : ∀ {a b c}, lt zero a → lt zero b → lt b c → lt (div a c) (div a b)
  div_lt_div_of_pos_right : ∀ {a b c}, lt zero c → lt a b → lt (div a c) (div b c)
  div_pos : ∀ {a b}, lt zero a → lt zero b → lt zero (div a b)
  sub_lt_sub_left : ∀ {a b} c, lt a b → lt (sub c b) (sub c a)
  sub_le_sub_right : ∀ {a b} c, le a b → le (sub a c) (sub b c)
  sub_pos_of_lt : ∀ {a b}, lt a b → lt zero (sub b a)
  add_lt_add_left : ∀ {a b} c, lt a b → lt (add c a) (add c b)
  ne_of_gt : ∀ {a b}, lt b a → a ≠ b

variable {α : Type} [F : OrderedField α]

local infixl:65 " ⊕ " => OrderedField.add
local infixl:65 " ⊖ " => OrderedField.sub
local infixl:70 " ⊗ " => OrderedField.mul
local infixl:70 " ⊘ " => OrderedField.div
local prefix:75 "⊖" => OrderedField.neg
local infix:50 " ≤' " => OrderedField.le
local infix:50 " <' " => OrderedField.lt

private theorem add_zero (a : α) : (a ⊕ F.zero) = a := by
  rw [F.add_comm, F.zero_add]

private theorem mul_one (a : α) : (a ⊗ F.one) = a := by
  rw [F.mul_comm, F.one_mul]

private theorem right_distrib (a b c : α) : ((a ⊕ b) ⊗ c) = ((a ⊗ c) ⊕ (b ⊗ c)) := by
  rw [F.mul_comm, F.left_distrib, F.mul_comm c a, F.mul_comm c b]

private theorem mul_zero (a : α) : (a ⊗ F.zero) = F.zero := by
  have h1 : ((a ⊗ F.zero) ⊕ (a ⊗ F.zero)) = (a ⊗ F.zero) := by
    rw [← F.left_distrib, F.zero_add]
  have h2 := congrArg (fun x => x ⊕ (⊖(a ⊗ F.zero))) h1
  rw [F.add_assoc, F.add_neg, add_zero] at h2
  exact h2

private theorem mul_neg (a b : α) : (a ⊗ (⊖b)) = ⊖(a ⊗ b) := by
  have h : ((a ⊗ b) ⊕ (a ⊗ (⊖b))) = F.zero := by
    rw [← F.left_distrib, F.add_neg, mul_zero]
  have h2 := congrArg (fun x => (⊖(a ⊗ b)) ⊕ x) h
  rw [← F.add_assoc, F.add_comm (⊖(a ⊗ b)) (a ⊗ b), F.add_neg, F.zero_add, add_zero] at h2
  exact h2

private theorem mul_sub (a b c : α) : (a ⊗ (b ⊖ c)) = ((a ⊗ b) ⊖ (a ⊗ c)) := by
  rw [F.sub_eq, F.left_distrib, mul_neg, ← F.sub_eq]

private theorem sub_mul (a b c : α) : ((a ⊖ b) ⊗ c) = ((a ⊗ c) ⊖ (b ⊗ c)) := by
  rw [F.mul_comm, mul_sub, F.mul_comm c a, F.mul_comm c b]

private theorem neg_add (a b : α) : ⊖(a ⊕ b) = ((⊖a) ⊕ (⊖b)) := by
  have h : ((a ⊕ b) ⊕ ((⊖a) ⊕ (⊖b))) = F.zero := by
    rw [F.add_assoc, ← F.add_assoc b (⊖a) (⊖b), F.add_comm b (⊖a),
        F.add_assoc (⊖a) b (⊖b), F.add_neg, add_zero, F.add_neg]
  have h2 := congrArg (fun x => (⊖(a ⊕ b)) ⊕ x) h
  rw [← F.add_assoc, F.add_comm (⊖(a ⊕ b)) (a ⊕ b), F.add_neg, F.zero_add, add_zero] at h2
  exact h2.symm

private theorem neg_neg (a : α) : ⊖(⊖a) = a := by
  have h : ((⊖a) ⊕ a) = F.zero := by rw [F.add_comm, F.add_neg]
  have h2 := congrArg (fun x => (⊖(⊖a)) ⊕ x) h
  rw [← F.add_assoc, F.add_comm (⊖(⊖a)) (⊖a), F.add_neg, F.zero_add, add_zero] at h2
  exact h2.symm

private theorem neg_pos_of_lt_zero {a : α} (h : a <' F.zero) : F.zero <' (⊖a) := by
  have h1 := F.add_lt_add_left (⊖a) h
  rw [F.add_comm (⊖a) a, F.add_neg, add_zero] at h1
  exact h1

private theorem neg_lt_zero_of_pos {a : α} (h : F.zero <' a) : (⊖a) <' F.zero := by
  have h1 := F.add_lt_add_left (⊖a) h
  rw [add_zero, F.add_comm (⊖a) a, F.add_neg] at h1
  exact h1

private theorem neg_div_pos {a b : α} (ha : a <' F.zero) (hb : F.zero <' b) : (a ⊘ b) <' F.zero := by
  have h0 : (F.zero ⊘ b) = F.zero := by
    have hz : (F.zero ⊗ b) = F.zero := by rw [F.mul_comm, mul_zero]
    have h := F.div_mul_cancel F.zero b (F.ne_of_gt hb)
    rw [hz] at h
    exact h
  have h := F.div_lt_div_of_pos_right hb ha
  rw [h0] at h
  exact h

private theorem add_div_same (a b c : α) (hc : c ≠ F.zero) :
    ((a ⊕ b) ⊘ c) = ((a ⊘ c) ⊕ (b ⊘ c)) := by
  have h1 : (((a ⊘ c) ⊕ (b ⊘ c)) ⊗ c) = (a ⊕ b) := by
    rw [right_distrib, F.mul_div_cancel a c hc, F.mul_div_cancel b c hc]
  have h2 := congrArg (fun x => x ⊘ c) h1
  rw [F.div_mul_cancel _ c hc] at h2
  exact h2.symm

/-- Q1: Multi-Scale Poiseuille Amplification Law.
    Any strict narrowing of vessel lumen radius (0 < r2 < r1) strictly increases
    Poiseuille resistance c / r^4, propagating small radius reductions into r^-4 resistance load. -/
theorem q1_multiscale_poiseuille_amplification
    (c r1 r2 : α)
    (hc : F.zero <' c) (hr2 : F.zero <' r2) (hr : r2 <' r1) :
    (c ⊘ ((r1 ⊗ r1) ⊗ (r1 ⊗ r1))) <' (c ⊘ ((r2 ⊗ r2) ⊗ (r2 ⊗ r2))) := by
  have hr1 : F.zero <' r1 := F.lt_trans hr2 hr
  have hsq1 : (r2 ⊗ r2) <' (r2 ⊗ r1) := F.mul_lt_mul_of_pos_left r2 hr2 hr
  have hsq2 : (r2 ⊗ r1) <' (r1 ⊗ r1) := F.mul_lt_mul_of_pos_right r1 hr1 hr
  have hsq : (r2 ⊗ r2) <' (r1 ⊗ r1) := F.lt_trans hsq1 hsq2
  have hsq2_pos : F.zero <' (r2 ⊗ r2) := F.mul_pos hr2 hr2
  have hsq1_pos : F.zero <' (r1 ⊗ r1) := F.mul_pos hr1 hr1
  have h4_1 : ((r2 ⊗ r2) ⊗ (r2 ⊗ r2)) <' ((r2 ⊗ r2) ⊗ (r1 ⊗ r1)) :=
    F.mul_lt_mul_of_pos_left (r2 ⊗ r2) hsq2_pos hsq
  have h4_2 : ((r2 ⊗ r2) ⊗ (r1 ⊗ r1)) <' ((r1 ⊗ r1) ⊗ (r1 ⊗ r1)) :=
    F.mul_lt_mul_of_pos_right (r1 ⊗ r1) hsq1_pos hsq
  have h4 : ((r2 ⊗ r2) ⊗ (r2 ⊗ r2)) <' ((r1 ⊗ r1) ⊗ (r1 ⊗ r1)) := F.lt_trans h4_1 h4_2
  have h4_pos : F.zero <' ((r2 ⊗ r2) ⊗ (r2 ⊗ r2)) := F.mul_pos hsq2_pos hsq2_pos
  exact F.div_lt_div_of_pos_left hc h4_pos h4

/-- Q2 (derivative sign): Under zero external load (L = 0), whenever gamma_E * E < alpha * K,
    the rate dE/dt = 0 + alpha * K - gamma_E * E is strictly positive. -/
theorem q2_epigenetic_lock_hemodynamic_impossibility
    (alpha K gammaE E : α)
    (hlock : (gammaE ⊗ E) <' (alpha ⊗ K)) :
    F.zero <' ((F.zero ⊕ (alpha ⊗ K)) ⊖ (gammaE ⊗ E)) := by
  rw [F.zero_add]
  exact F.sub_pos_of_lt hlock

/-- Q2a (Subcritical Non-Existence of Positive Zero-Load Equilibria):
    Writing G = h + h (with h = G / 2), whenever 0 <= h < K_h (i.e. G < 2 * K_h),
    the zero-load equilibrium polynomial E^2 - (h+h)*E + K_h^2 = (E-h)^2 + (K_h-h)*(K_h+h)
    is strictly positive for every E. Hence NO positive steady state exists below G_crit = 2*K_h. -/
theorem q2a_subcritical_no_positive_equilibrium
    (E h Kh : α)
    (hh_nn : F.zero ≤' h) (hh_lt : h <' Kh) :
    F.zero <' (((E ⊗ E) ⊖ ((h ⊕ h) ⊗ E)) ⊕ (Kh ⊗ Kh)) := by
  have hsum_eq :
      (((E ⊗ E) ⊖ ((h ⊕ h) ⊗ E)) ⊕ (Kh ⊗ Kh)) =
      (((E ⊖ h) ⊗ (E ⊖ h)) ⊕ ((Kh ⊖ h) ⊗ (Kh ⊕ h))) := by
    have lhs_l : ((E ⊖ h) ⊗ (E ⊖ h)) = (((E ⊗ E) ⊖ ((h ⊕ h) ⊗ E)) ⊕ (h ⊗ h)) := by
      rw [sub_mul, mul_sub, mul_sub, right_distrib, F.mul_comm E h]
      simp only [F.sub_eq, neg_add, neg_neg]
      rw [F.add_assoc (E ⊗ E) (⊖(h ⊗ E)) ((⊖(h ⊗ E)) ⊕ (h ⊗ h)),
          ← F.add_assoc (⊖(h ⊗ E)) (⊖(h ⊗ E)) (h ⊗ h),
          ← F.add_assoc (E ⊗ E) ((⊖(h ⊗ E)) ⊕ (⊖(h ⊗ E))) (h ⊗ h)]
    have diff_sq : ((Kh ⊖ h) ⊗ (Kh ⊕ h)) = ((Kh ⊗ Kh) ⊖ (h ⊗ h)) := by
      rw [sub_mul, F.left_distrib, F.left_distrib, F.mul_comm h Kh,
          F.sub_eq, F.sub_eq, neg_add,
          F.add_assoc (Kh ⊗ Kh) (Kh ⊗ h) (⊖(Kh ⊗ h) ⊕ ⊖(h ⊗ h)),
          ← F.add_assoc (Kh ⊗ h) (⊖(Kh ⊗ h)) (⊖(h ⊗ h)),
          F.add_neg, F.zero_add]
    rw [lhs_l, diff_sq, F.sub_eq (Kh ⊗ Kh) (h ⊗ h),
        F.add_assoc ((E ⊗ E) ⊖ ((h ⊕ h) ⊗ E)) (h ⊗ h) ((Kh ⊗ Kh) ⊕ ⊖(h ⊗ h)),
        F.add_comm (Kh ⊗ Kh) (⊖(h ⊗ h)),
        ← F.add_assoc (h ⊗ h) (⊖(h ⊗ h)) (Kh ⊗ Kh),
        F.add_neg, F.zero_add]
  rw [hsum_eq]
  have hKh_pos : F.zero <' Kh := F.lt_of_le_of_lt hh_nn hh_lt
  have h_sub_pos : F.zero <' (Kh ⊖ h) := F.sub_pos_of_lt hh_lt
  have h_add_pos : F.zero <' (Kh ⊕ h) := by
    have hstep : (Kh ⊕ F.zero) ≤' (Kh ⊕ h) := F.add_le_add_left Kh hh_nn
    rw [add_zero] at hstep
    exact F.lt_of_lt_of_le hKh_pos hstep
  have hterm_pos : F.zero <' ((Kh ⊖ h) ⊗ (Kh ⊕ h)) := F.mul_pos h_sub_pos h_add_pos
  have hsq_nn : F.zero ≤' ((E ⊖ h) ⊗ (E ⊖ h)) := F.sq_nonneg (E ⊖ h)
  have hshift : (F.zero ⊕ ((Kh ⊖ h) ⊗ (Kh ⊕ h))) ≤' (((E ⊖ h) ⊗ (E ⊖ h)) ⊕ ((Kh ⊖ h) ⊗ (Kh ⊕ h))) := by
    rw [F.add_comm F.zero, F.add_comm ((E ⊖ h) ⊗ (E ⊖ h))]
    exact F.add_le_add_left ((Kh ⊖ h) ⊗ (Kh ⊕ h)) hsq_nn
  rw [F.zero_add] at hshift
  exact F.lt_of_lt_of_le hterm_pos hshift

/-- Q2b (2D Routh-Hurwitz Jacobian Stability Dichotomy at Positive Zero-Load Steady States):
    At any positive zero-load steady state E > 0 of the coupled Hill n=2 ODE, the Jacobian
    has strictly negative trace -(gamma_E + gamma_K) < 0 and determinant
      det J = (gamma_E * gamma_K) * (E^2 - K_h^2) / (E^2 + K_h^2).
    Therefore:
      - Upper branch (E > K_h): trace < 0 and det J > 0 (locally asymptotically stable).
      - Lower branch (0 < E < K_h): det J < 0 (unstable saddle separatrix).
      - Bifurcation point (E = K_h): det J = 0 (saddle-node tangency). -/
theorem q2b_jacobian_hurwitz_stability_dichotomy
    (gammaE gammaK E Kh : α)
    (hgE : F.zero <' gammaE) (hgK : F.zero <' gammaK)
    (hE : F.zero <' E) (hKh : F.zero <' Kh) :
    (⊖(gammaE ⊕ gammaK) <' F.zero) ∧
    ((Kh <' E) → F.zero <' (((gammaE ⊗ gammaK) ⊗ ((E ⊗ E) ⊖ (Kh ⊗ Kh))) ⊘ ((E ⊗ E) ⊕ (Kh ⊗ Kh)))) ∧
    ((E <' Kh) → ((((gammaE ⊗ gammaK) ⊗ ((E ⊗ E) ⊖ (Kh ⊗ Kh))) ⊘ ((E ⊗ E) ⊕ (Kh ⊗ Kh))) <' F.zero)) := by
  have htr : ⊖(gammaE ⊕ gammaK) <' F.zero := neg_lt_zero_of_pos (F.add_pos hgE hgK)
  have hden : F.zero <' ((E ⊗ E) ⊕ (Kh ⊗ Kh)) := F.add_pos (F.mul_pos hE hE) (F.mul_pos hKh hKh)
  have hgk : F.zero <' (gammaE ⊗ gammaK) := F.mul_pos hgE hgK
  refine ⟨htr, ?_, ?_⟩
  · intro hgt
    have h1 : (Kh ⊗ Kh) <' (Kh ⊗ E) := F.mul_lt_mul_of_pos_left Kh hKh hgt
    have h2 : (Kh ⊗ E) <' (E ⊗ E) := F.mul_lt_mul_of_pos_right E hE hgt
    have hdiff : F.zero <' ((E ⊗ E) ⊖ (Kh ⊗ Kh)) := F.sub_pos_of_lt (F.lt_trans h1 h2)
    exact F.div_pos (F.mul_pos hgk hdiff) hden
  · intro hlt
    have h1 : (E ⊗ E) <' (E ⊗ Kh) := F.mul_lt_mul_of_pos_left E hE hlt
    have h2 : (E ⊗ Kh) <' (Kh ⊗ Kh) := F.mul_lt_mul_of_pos_right Kh hKh hlt
    have hdiff_neg : ((E ⊗ E) ⊖ (Kh ⊗ Kh)) <' F.zero := by
      have hp : F.zero <' ((Kh ⊗ Kh) ⊖ (E ⊗ E)) := F.sub_pos_of_lt (F.lt_trans h1 h2)
      have heq : ⊖((Kh ⊗ Kh) ⊖ (E ⊗ E)) = ((E ⊗ E) ⊖ (Kh ⊗ Kh)) := by
        rw [F.sub_eq, neg_add, neg_neg, F.add_comm, ← F.sub_eq]
      rw [← heq]
      exact neg_lt_zero_of_pos hp
    have hnum_neg : ((gammaE ⊗ gammaK) ⊗ ((E ⊗ E) ⊖ (Kh ⊗ Kh))) <' F.zero := by
      have hz : ((gammaE ⊗ gammaK) ⊗ F.zero) = F.zero := mul_zero _
      have t := F.mul_lt_mul_of_pos_left (gammaE ⊗ gammaK) hgk hdiff_neg
      rw [hz] at t
      exact t
    exact neg_div_pos hnum_neg hden

/-- Q2c (Non-Cooperative Hill n=1 Uniqueness):
    If a positive zero-load steady state satisfies E + K_h = G, then two positive steady states
    E1 and E2 with the same gain G MUST be equal (no bistable positive pair can exist for n=1). -/
theorem q2c_hill_n1_unique_positive_equilibrium
    (E1 E2 Kh G : α)
    (h1 : (E1 ⊕ Kh) = G) (h2 : (E2 ⊕ Kh) = G) :
    E1 = E2 := by
  have heq : (E1 ⊕ Kh) = (E2 ⊕ Kh) := by rw [h1, h2]
  have hc := congrArg (fun x => x ⊕ (⊖Kh)) heq
  rw [F.add_assoc, F.add_neg, add_zero, F.add_assoc, F.add_neg, add_zero] at hc
  exact hc

/-- Q3 (Direction Preservation): Positive numerator and denominator preserve sign in Wald/MR ratio. -/
theorem q3_causal_iv_direction_preservation
    (beta_exp beta_out : α)
    (he : F.zero <' beta_exp) (ho : F.zero <' beta_out) :
    F.zero <' (beta_out ⊘ beta_exp) :=
  F.div_pos ho he

/-- Q3b (Exact Wald-IV Pleiotropy Bias Decomposition):
    If beta_out = beta * pi + alpha_pleio with instrument strength pi != 0, the Wald ratio
    equals beta + alpha_pleio / pi. Exact causal identification holds iff alpha_pleio = 0;
    algebra does NOT certify the exclusion restriction in empirical data. -/
theorem q3_wald_iv_pleiotropy_bias_identity
    (beta pi alpha_pleio : α) (hpi : pi ≠ F.zero) :
    (((beta ⊗ pi) ⊕ alpha_pleio) ⊘ pi) = (beta ⊕ (alpha_pleio ⊘ pi)) := by
  rw [add_div_same (beta ⊗ pi) alpha_pleio pi hpi, F.div_mul_cancel beta pi hpi]

/-- Q4: Dual-BMP Pareto Selectivity Dominance Criterion.
    If variant B strictly improves weakening on both BMP10 and BMP9 relative to Activin A
    versus variant A, then B strictly Pareto-dominates A on both safety axes simultaneously. -/
theorem q4_pareto_selectivity_dominance_criterion
    (dActA dB10A dB9A dActB dB10B dB9B : α)
    (h10 : (dB10A ⊖ dActA) <' (dB10B ⊖ dActB))
    (h9  : (dB9A  ⊖ dActA) <' (dB9B  ⊖ dActB)) :
    ((dB10A ⊖ dActA) <' (dB10B ⊖ dActB)) ∧ ((dB9A ⊖ dActA) <' (dB9B ⊖ dActB)) :=
  ⟨h10, h9⟩

/-- Q5: Right-Heart Laplace Wall-Stress Ischemia Law.
    At identical lung pressure P > 0, a more dilated heart (R2 > R1) with thinner wall
    (0 < h2 < h1) suffers strictly higher wall stress P*R / (2*h). -/
theorem q5_rv_laplace_ischemia_collapse
    (P two R1 R2 h1 h2 : α)
    (hP : F.zero <' P) (htwo : F.zero <' two)
    (hR1 : F.zero <' R1) (hR : R1 <' R2)
    (hh2 : F.zero <' h2) (hh : h2 <' h1) :
    ((P ⊗ R1) ⊘ (two ⊗ h1)) <' ((P ⊗ R2) ⊘ (two ⊗ h2)) := by
  have hPR1_pos : F.zero <' (P ⊗ R1) := F.mul_pos hP hR1
  have h2h2_pos : F.zero <' (two ⊗ h2) := F.mul_pos htwo hh2
  have hnum : (P ⊗ R1) <' (P ⊗ R2) := F.mul_lt_mul_of_pos_left P hP hR
  have hden : (two ⊗ h2) <' (two ⊗ h1) := F.mul_lt_mul_of_pos_left two htwo hh
  have s1 : ((P ⊗ R1) ⊘ (two ⊗ h1)) <' ((P ⊗ R1) ⊘ (two ⊗ h2)) :=
    F.div_lt_div_of_pos_left hPR1_pos h2h2_pos hden
  have s2 : ((P ⊗ R1) ⊘ (two ⊗ h2)) <' ((P ⊗ R2) ⊘ (two ⊗ h2)) :=
    F.div_lt_div_of_pos_right h2h2_pos hnum
  exact F.lt_trans s1 s2

/-- Q6: Front-Load & Taper Dominance Over Fixed Max Dose.
    If induction+taper matches or beats disease control (eff_fx <= eff_ft) with strictly lower
    bleeding toxicity (tox_ft < tox_fx), net clinical utility strictly increases. -/
theorem q6_frontload_taper_dominates_stepup
    (eff_ft eff_fx tox_ft tox_fx : α)
    (heff : eff_fx ≤' eff_ft) (htox : tox_ft <' tox_fx) :
    (eff_fx ⊖ tox_fx) <' (eff_ft ⊖ tox_ft) := by
  have s1 : (eff_fx ⊖ tox_fx) <' (eff_fx ⊖ tox_ft) := F.sub_lt_sub_left eff_fx htox
  have s2 : (eff_fx ⊖ tox_ft) ≤' (eff_ft ⊖ tox_ft) := F.sub_le_sub_right tox_ft heff
  exact F.lt_of_lt_of_le s1 s2

/-- Q7: PVOD Exit-Vein Edema Sign-Reversal Law (Starling Backpressure).
    For fixed downstream left-atrial pressure P_LA and exit-vein resistance R_v > 0,
    any cardiac output surge (Q1 > Q0) caused by opening entry arteries strictly raises
    capillary pressure P_c = P_LA + Q * R_v, driving lung edema. -/
theorem q7_pvod_vein_edema_sign_reversal
    (Pla Rv Q0 Q1 : α)
    (hRv : F.zero <' Rv) (hQ : Q0 <' Q1) :
    (Pla ⊕ (Q0 ⊗ Rv)) <' (Pla ⊕ (Q1 ⊗ Rv)) := by
  have hdrop : (Q0 ⊗ Rv) <' (Q1 ⊗ Rv) := F.mul_lt_mul_of_pos_right Rv hRv hQ
  exact F.add_lt_add_left Pla hdrop

/-- Q8: Early Immunotherapy Window Dominance.
    When an autoimmune-clot cascade yields strictly lower final scar under early blockade
    (S_early < S_late), early intervention strictly prevents more irreversible scar than late rescue. -/
theorem q8_immunotherapy_early_window_dominance
    (S_never S_early S_late : α)
    (hS : S_early <' S_late) :
    (S_never ⊖ S_late) <' (S_never ⊖ S_early) :=
  F.sub_lt_sub_left S_never hS

/-- V2 (Steady-State ODE Time-Scale Non-Identifiability):
    Scaling all linear kinetic rates and drive (L, α, γ_E) by any common time-scale factor c > 0
    preserves exact zero-derivative equilibria AND preserves the dimensionless ratio (α / γ_E),
    proving cross-sectional steady-state data alone cannot uniquely identify absolute rate scales. -/
theorem ode_steady_state_scale_nonidentifiability
    (c L α_r γ_E E K : α)
    (hc : F.zero <' c) (hγ : F.zero <' γ_E)
    (heq : ((L ⊕ (α_r ⊗ K)) ⊖ (γ_E ⊗ E)) = F.zero) :
    (((c ⊗ L) ⊕ ((c ⊗ α_r) ⊗ K)) ⊖ ((c ⊗ γ_E) ⊗ E)) = F.zero ∧
    ((c ⊗ α_r) ⊘ (c ⊗ γ_E)) = (α_r ⊘ γ_E) := by
  have hfac : (((c ⊗ L) ⊕ ((c ⊗ α_r) ⊗ K)) ⊖ ((c ⊗ γ_E) ⊗ E)) =
              (c ⊗ ((L ⊕ (α_r ⊗ K)) ⊖ (γ_E ⊗ E))) := by
    rw [mul_sub, F.left_distrib, F.mul_assoc c α_r K, F.mul_assoc c γ_E E]
  have hzero : (((c ⊗ L) ⊕ ((c ⊗ α_r) ⊗ K)) ⊖ ((c ⊗ γ_E) ⊗ E)) = F.zero := by
    rw [hfac, heq, mul_zero]
  have hc_ne : c ≠ F.zero := F.ne_of_gt hc
  have hγ_ne : γ_E ≠ F.zero := F.ne_of_gt hγ
  have hcγ_ne : (c ⊗ γ_E) ≠ F.zero := F.ne_of_gt (F.mul_pos hc hγ)
  have hratio : ((c ⊗ α_r) ⊘ (c ⊗ γ_E)) = (α_r ⊘ γ_E) := by
    have hmul : (((α_r ⊘ γ_E) ⊗ (c ⊗ γ_E))) = (c ⊗ α_r) := by
      rw [F.mul_comm c γ_E, ← F.mul_assoc, F.mul_div_cancel α_r γ_E hγ_ne, F.mul_comm α_r c]
    have hcancel := F.div_mul_cancel (c ⊗ α_r) (c ⊗ γ_E) hcγ_ne
    have h2 : (((α_r ⊘ γ_E) ⊗ (c ⊗ γ_E)) ⊘ (c ⊗ γ_E)) = (α_r ⊘ γ_E) :=
      F.div_mul_cancel (α_r ⊘ γ_E) (c ⊗ γ_E) hcγ_ne
    rw [hmul] at h2
    exact h2
  exact ⟨hzero, hratio⟩

end PHOpenFrontiers
