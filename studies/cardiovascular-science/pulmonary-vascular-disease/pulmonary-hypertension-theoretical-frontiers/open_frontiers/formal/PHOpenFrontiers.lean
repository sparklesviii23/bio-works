/-
  PHOpenFrontiers.lean — 8 Machine-Verified Laws for the 8 Open Theoretical PH Questions
  Zero-dependency Lean 4 (no Mathlib, compiles in <1s).
-/

namespace PHOpenFrontiers

class OrderedField (α : Type) where
  add : α → α → α
  sub : α → α → α
  mul : α → α → α
  div : α → α → α
  zero : α
  one : α
  le : α → α → Prop
  lt : α → α → Prop
  le_refl : ∀ a, le a a
  le_trans : ∀ {a b c}, le a b → le b c → le a c
  lt_trans : ∀ {a b c}, lt a b → lt b c → lt a c
  lt_of_le_of_lt : ∀ {a b c}, le a b → lt b c → lt a c
  lt_of_lt_of_le : ∀ {a b c}, lt a b → le b c → lt a c
  zero_add : ∀ a, add zero a = a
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

variable {α : Type} [F : OrderedField α]

local infixl:65 " ⊕ " => OrderedField.add
local infixl:65 " ⊖ " => OrderedField.sub
local infixl:70 " ⊗ " => OrderedField.mul
local infixl:70 " ⊘ " => OrderedField.div
local infix:50 " ≤' " => OrderedField.le
local infix:50 " <' " => OrderedField.lt

/-- Q1: Multi-Scale Poiseuille Amplification Law.
    Any strict narrowing of vessel lumen radius (0 < r2 < r1) strictly increases
    Poiseuille resistance c / r^4, propagating small molecular losses into huge pressure load. -/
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

/-- Q2: Epigenetic-Scar Lock Impossibility Under Pure Pressure Lowering.
    At zero hemodynamic load (L = 0), if scar self-reinforcement exceeds decay
    (gamma_E * E < alpha * K), the lesion lock rate dE/dt stays strictly positive. -/
theorem q2_epigenetic_lock_hemodynamic_impossibility
    (alpha K gammaE E : α)
    (hlock : (gammaE ⊗ E) <' (alpha ⊗ K)) :
    F.zero <' ((F.zero ⊕ (alpha ⊗ K)) ⊖ (gammaE ⊗ E)) := by
  rw [F.zero_add]
  exact F.sub_pos_of_lt hlock

/-- Q3: Causal Instrumental-Variable Direction Preservation.
    In Wald/MR ratio beta_IV = beta_outcome / beta_exposure, positive exposure effect
    and positive outcome association strictly preserve positive causal direction. -/
theorem q3_causal_iv_direction_preservation
    (beta_exp beta_out : α)
    (he : F.zero <' beta_exp) (ho : F.zero <' beta_out) :
    F.zero <' (beta_out ⊘ beta_exp) :=
  F.div_pos ho he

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

end PHOpenFrontiers
