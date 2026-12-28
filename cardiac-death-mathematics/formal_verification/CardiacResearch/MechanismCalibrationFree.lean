import CardiacResearch.MechanismPanel

/-! B11–B14. Calibration-free, scale-free, and bivariate cross-visit identifiability
theorems extending B10, plus exact observational impossibility boundaries.
Every lottery is a finite-support binary probability tree. -/
noncomputable section
namespace CardiacResearch.Mech

/-! ## Support and pushforward helpers -/

def mapLottery {α β : Type} (f : α → β) : Lottery α → Lottery β
| .point x => .point (f x)
| .mix w p q => .mix w (mapLottery f p) (mapLottery f q)

theorem e_mapLottery {α β : Type} (f : α → β) (p : Lottery α) (g : β → ℝ) :
    E (mapLottery f p) g = E p (fun x => g (f x)) := by
  induction p with
  | point _ => rfl
  | mix w _ _ ihp ihq => simp only [mapLottery, E, ihp, ihq]

def inSupport {α : Type} : Lottery α → α → Prop
| .point x, z => z = x
| .mix w p q, z => (0 < w.x ∧ inSupport p z) ∨ (w.x < 1 ∧ inSupport q z)

theorem inSupport_mapLottery {α β : Type} (f : α → β) (p : Lottery α) (y : β) :
    inSupport (mapLottery f p) y ↔ ∃ x, inSupport p x ∧ f x = y := by
  induction p with
  | point x =>
    simp only [mapLottery, inSupport, exists_eq_left]
    exact eq_comm
  | mix w p q ihp ihq =>
    simp only [mapLottery, inSupport, ihp, ihq]
    constructor
    · rintro (⟨hw, x, hx, rfl⟩ | ⟨hw, x, hx, rfl⟩)
      · exact ⟨x, Or.inl ⟨hw, hx⟩, rfl⟩
      · exact ⟨x, Or.inr ⟨hw, hx⟩, rfl⟩
    · rintro ⟨x, ⟨hw, hx⟩ | ⟨hw, hx⟩, rfl⟩
      · exact Or.inl ⟨hw, x, hx, rfl⟩
      · exact Or.inr ⟨hw, x, hx, rfl⟩

theorem e_nonneg_of_support {α : Type} (p : Lottery α) (f : α → ℝ)
    (h : ∀ x, inSupport p x → 0 ≤ f x) : 0 ≤ E p f := by
  induction p with
  | point x => exact h x rfl
  | mix w p q ihp ihq =>
    rw [E]
    have hl : 0 ≤ w.x * E p f := by
      rcases eq_or_lt_of_le w.lo with hw | hw
      · simp [← hw]
      · exact mul_nonneg w.lo (ihp (fun x hx => h x (Or.inl ⟨hw, hx⟩)))
    have hr : 0 ≤ (1 - w.x) * E q f := by
      rcases eq_or_lt_of_le w.hi with hw | hw
      · simp [hw]
      · exact mul_nonneg (sub_nonneg.mpr w.hi) (ihq (fun x hx => h x (Or.inr ⟨hw, hx⟩)))
    exact add_nonneg hl hr

theorem e_eq_zero_iff_support {α : Type} (p : Lottery α) (f : α → ℝ)
    (h : ∀ x, inSupport p x → 0 ≤ f x) :
    E p f = 0 ↔ ∀ x, inSupport p x → f x = 0 := by
  induction p with
  | point x =>
    simp only [E, inSupport, forall_eq]
  | mix w p q ihp ihq =>
    constructor
    · intro hE
      rw [E] at hE
      have hl : 0 ≤ w.x * E p f := by
        rcases eq_or_lt_of_le w.lo with hw | hw
        · simp [← hw]
        · exact mul_nonneg w.lo (e_nonneg_of_support p f (fun x hx => h x (Or.inl ⟨hw, hx⟩)))
      have hr : 0 ≤ (1 - w.x) * E q f := by
        rcases eq_or_lt_of_le w.hi with hw | hw
        · simp [hw]
        · exact mul_nonneg (sub_nonneg.mpr w.hi) (e_nonneg_of_support q f (fun x hx => h x (Or.inr ⟨hw, hx⟩)))
      have hl0 : w.x * E p f = 0 := by linarith
      have hr0 : (1 - w.x) * E q f = 0 := by linarith
      intro x hx
      rcases hx with ⟨hw, hx⟩ | ⟨hw, hx⟩
      · have hp0 : E p f = 0 := (mul_eq_zero.mp hl0).resolve_left hw.ne'
        exact (ihp (fun y hy => h y (Or.inl ⟨hw, hy⟩))).mp hp0 x hx
      · have hq0 : E q f = 0 := (mul_eq_zero.mp hr0).resolve_left (sub_pos.mpr hw).ne'
        exact (ihq (fun y hy => h y (Or.inr ⟨hw, hy⟩))).mp hq0 x hx
    · intro hzero
      rw [E]
      have hl0 : w.x * E p f = 0 := by
        rcases eq_or_lt_of_le w.lo with hw | hw
        · simp [← hw]
        · have hp0 : E p f = 0 :=
            (ihp (fun y hy => h y (Or.inl ⟨hw, hy⟩))).mpr (fun y hy => hzero y (Or.inl ⟨hw, hy⟩))
          simp [hp0]
      have hr0 : (1 - w.x) * E q f = 0 := by
        rcases eq_or_lt_of_le w.hi with hw | hw
        · simp [hw]
        · have hq0 : E q f = 0 :=
            (ihq (fun y hy => h y (Or.inr ⟨hw, hy⟩))).mpr (fun y hy => hzero y (Or.inr ⟨hw, hy⟩))
          simp [hq0]
      linarith

def prodLottery {α β : Type} (p : Lottery α) (k : α → Lottery β) : Lottery (α × β) :=
  match p with
  | .point x => mapLottery (fun y => (x, y)) (k x)
  | .mix w p q => .mix w (prodLottery p k) (prodLottery q k)

theorem e_prodLottery {α β : Type} (p : Lottery α) (k : α → Lottery β) (f : α × β → ℝ) :
    E (prodLottery p k) f = E p (fun x => E (k x) (fun y => f (x, y))) := by
  induction p with
  | point x => simp only [prodLottery, e_mapLottery, E]
  | mix w _ _ ihp ihq => simp only [prodLottery, E, ihp, ihq]

/-! ## B11: Scale-free / affine-invariant panel boundary -/

variable {n : ℕ}

def affinePanelOK (p : Lottery (ReadVec n)) (m α β Vy ρy : ℝ) : Prop :=
  (∀ i, E p (fun y => y i) = α + β * m) ∧
  (∀ i, covAt p (α + β * m) i i ≤ Vy) ∧
  ∀ i j, i ≠ j → |covAt p (α + β * m) i j| ≤ ρy

def affinePanelOverlap (n : ℕ) (w : Share) (α β Vy ρy : ℝ) : Prop :=
  ∃ p q : Lottery (ReadVec n),
    affinePanelOK p 1 α β Vy ρy ∧
    affinePanelOK q 0 α β Vy ρy ∧
    affinePanelOK (.mix w p q) w.x α β Vy ρy

theorem covAt_mapAffine (p : Lottery (ReadVec n)) (a b d : ℝ) (i j : Fin n) :
    covAt (mapLottery (fun y k => a + b * y k) p) (a + b * d) i j = b^2 * covAt p d i j := by
  unfold covAt
  rw [e_mapLottery]
  have he : (fun x : ReadVec n => (a + b * x i - (a + b * d)) * (a + b * x j - (a + b * d))) =
      (fun x => b^2 * ((x i - d) * (x j - d)) + 0 * 0) := by
    funext x; ring
  rw [he, e_lin p (b^2) 0]
  ring

theorem affine_panel_iff (w : Share) (α β Vy ρy : ℝ) (hn : 2 ≤ n)
    (hβ : β ≠ 0) (hV : 0 < Vy) :
    affinePanelOverlap n w α β Vy ρy ↔
      (β^2 * joint w) / Vy ≤ 2 * (ρy / Vy) ∧
      (β^2 * joint w) / Vy + ((n : ℝ) - 1) * max 0 ((β^2 * joint w) / Vy - ρy / Vy) ≤ 1 := by
  have hb2 : 0 < β^2 := sq_pos_of_ne_zero hβ
  have heq : affinePanelOverlap n w α β Vy ρy ↔ panelOverlap n w (Vy / β^2) (ρy / β^2) := by
    constructor
    · rintro ⟨p, q, hp, hq, hm⟩
      let inv : ReadVec n → ReadVec n := fun y k => (-α / β) + (1 / β) * y k
      have hcov : ∀ (r : Lottery (ReadVec n)) (d : ℝ) (i j : Fin n),
          covAt (mapLottery inv r) d i j = covAt r (α + β * d) i j / β^2 := by
        intro r d i j
        have hd : (-α / β) + (1 / β) * (α + β * d) = d := by field_simp; ring
        have h := covAt_mapAffine r (-α / β) (1 / β) (α + β * d) i j
        change covAt (mapLottery inv r) ((-α / β) + (1 / β) * (α + β * d)) i j = _ at h
        rw [hd] at h
        rw [h]
        ring
      have hmean : ∀ (r : Lottery (ReadVec n)) (d : ℝ) (i : Fin n),
          E r (fun y => y i) = α + β * d → E (mapLottery inv r) (fun y => y i) = d := by
        intro r d i hE
        rw [e_mapLottery]
        have he : (fun x : ReadVec n => inv x i) =
            (fun x => (1 / β) * x i + (-α / β) * (1 : ℝ)) := by
          funext x; simp only [inv]; ring
        rw [he, e_lin r (1 / β) (-α / β) (fun x => x i) (fun _ => 1), hE, e_const]
        field_simp
        ring
      refine ⟨mapLottery inv p, mapLottery inv q, ⟨?_, ?_, ?_⟩, ⟨?_, ?_, ?_⟩, ?_, ?_, ?_⟩
      · intro i; exact hmean p 1 i (hp.1 i)
      · intro i; rw [hcov p 1 i i]; exact div_le_div_of_nonneg_right (hp.2.1 i) hb2.le
      · intro i j hne; rw [hcov p 1 i j, abs_div, abs_of_pos hb2]
        exact div_le_div_of_nonneg_right (hp.2.2 i j hne) hb2.le
      · intro i; exact hmean q 0 i (hq.1 i)
      · intro i; rw [hcov q 0 i i]; exact div_le_div_of_nonneg_right (hq.2.1 i) hb2.le
      · intro i j hne; rw [hcov q 0 i j, abs_div, abs_of_pos hb2]
        exact div_le_div_of_nonneg_right (hq.2.2 i j hne) hb2.le
      · intro i
        change w.x * E (mapLottery inv p) (fun y => y i) +
          (1 - w.x) * E (mapLottery inv q) (fun y => y i) = w.x
        rw [hmean p 1 i (hp.1 i), hmean q 0 i (hq.1 i)]
        ring
      · intro i
        have hmix : Lottery.mix w (mapLottery inv p) (mapLottery inv q) =
            mapLottery inv (.mix w p q) := rfl
        rw [hmix, hcov (.mix w p q) w.x i i]
        exact div_le_div_of_nonneg_right (hm.2.1 i) hb2.le
      · intro i j hne
        have hmix : Lottery.mix w (mapLottery inv p) (mapLottery inv q) =
            mapLottery inv (.mix w p q) := rfl
        rw [hmix, hcov (.mix w p q) w.x i j, abs_div, abs_of_pos hb2]
        exact div_le_div_of_nonneg_right (hm.2.2 i j hne) hb2.le
    · rintro ⟨p, q, hp, hq, hm⟩
      let fwd : ReadVec n → ReadVec n := fun y k => α + β * y k
      have hmean : ∀ (r : Lottery (ReadVec n)) (d : ℝ) (i : Fin n),
          E r (fun y => y i) = d → E (mapLottery fwd r) (fun y => y i) = α + β * d := by
        intro r d i hE
        rw [e_mapLottery]
        have he : (fun x : ReadVec n => fwd x i) =
            (fun x => β * x i + α * (1 : ℝ)) := by
          funext x; simp only [fwd]; ring
        rw [he, e_lin r β α (fun x => x i) (fun _ => 1), hE, e_const]
        ring
      refine ⟨mapLottery fwd p, mapLottery fwd q, ⟨?_, ?_, ?_⟩, ⟨?_, ?_, ?_⟩, ?_, ?_, ?_⟩
      · intro i; exact hmean p 1 i (hp.1 i)
      · intro i; rw [covAt_mapAffine]
        have h := (le_div_iff₀' hb2).mp (hp.2.1 i)
        linarith
      · intro i j hne; rw [covAt_mapAffine, abs_mul, abs_of_pos hb2]
        have h := (le_div_iff₀' hb2).mp (hp.2.2 i j hne)
        linarith
      · intro i; exact hmean q 0 i (hq.1 i)
      · intro i; rw [covAt_mapAffine]
        have h := (le_div_iff₀' hb2).mp (hq.2.1 i)
        linarith
      · intro i j hne; rw [covAt_mapAffine, abs_mul, abs_of_pos hb2]
        have h := (le_div_iff₀' hb2).mp (hq.2.2 i j hne)
        linarith
      · intro i
        change w.x * E (mapLottery fwd p) (fun y => y i) +
          (1 - w.x) * E (mapLottery fwd q) (fun y => y i) = α + β * w.x
        rw [hmean p 1 i (hp.1 i), hmean q 0 i (hq.1 i)]
        ring
      · intro i
        have hmix : Lottery.mix w (mapLottery fwd p) (mapLottery fwd q) =
            mapLottery fwd (.mix w p q) := rfl
        rw [hmix, covAt_mapAffine]
        have h := (le_div_iff₀' hb2).mp (hm.2.1 i)
        linarith
      · intro i j hne
        have hmix : Lottery.mix w (mapLottery fwd p) (mapLottery fwd q) =
            mapLottery fwd (.mix w p q) := rfl
        rw [hmix, covAt_mapAffine, abs_mul, abs_of_pos hb2]
        have h := (le_div_iff₀' hb2).mp (hm.2.2 i j hne)
        linarith
  rw [heq, panel_iff w (Vy / β^2) (ρy / β^2) hn]
  have hmax : max 0 ((β^2 * joint w) / Vy - ρy / Vy) =
      (β^2 / Vy) * max 0 (joint w - ρy / β^2) := by
    rw [mul_max_of_nonneg 0 _ (div_nonneg hb2.le hV.le), mul_zero]
    congr 1; field_simp
  have hscale : ∀ x y : ℝ, x ≤ y ↔ (β^2 / Vy) * x ≤ (β^2 / Vy) * y := fun x y =>
    (mul_le_mul_iff_right₀ (div_pos hb2 hV)).symm
  constructor
  · rintro ⟨h1, h2⟩
    refine ⟨?_, ?_⟩
    · rw [hscale] at h1
      have hl : β^2 / Vy * joint w = β^2 * joint w / Vy := by ring
      have hr : β^2 / Vy * (2 * (ρy / β^2)) = 2 * (ρy / Vy) := by field_simp
      linarith
    · rw [hscale] at h2
      rw [hmax]
      have hl : β^2 / Vy * (joint w + ((n : ℝ) - 1) * max 0 (joint w - ρy / β^2)) =
          β^2 * joint w / Vy + ((n : ℝ) - 1) * (β^2 / Vy * max 0 (joint w - ρy / β^2)) := by ring
      have hr : β^2 / Vy * (Vy / β^2) = 1 := by field_simp
      linarith
  · rintro ⟨h1, h2⟩
    refine ⟨?_, ?_⟩
    · rw [hscale]
      have hl : β^2 / Vy * joint w = β^2 * joint w / Vy := by ring
      have hr : β^2 / Vy * (2 * (ρy / β^2)) = 2 * (ρy / Vy) := by field_simp
      linarith
    · rw [hscale]
      rw [hmax] at h2
      have hl : β^2 / Vy * (joint w + ((n : ℝ) - 1) * max 0 (joint w - ρy / β^2)) =
          β^2 * joint w / Vy + ((n : ℝ) - 1) * (β^2 / Vy * max 0 (joint w - ρy / β^2)) := by ring
      have hr : β^2 / Vy * (Vy / β^2) = 1 := by field_simp
      linarith

theorem icc_excludes_constant {p : Lottery (ReadVec n)} {m α β Vy ρy r : ℝ}
    (hp : affinePanelOK p m α β Vy ρy) {i j : Fin n} (hne : i ≠ j)
    (hpos : 0 < covAt p (α + β * m) i i)
    (hr : ρy ≤ r * covAt p (α + β * m) i i) :
    covAt p (α + β * m) i j / covAt p (α + β * m) i i ≤ r := by
  rw [div_le_iff₀ hpos]
  exact ((abs_le.mp (hp.2.2 i j hne)).2).trans hr

theorem min_repeats_persistence (w : Share) (α β Vy ρy : ℝ) (hn : 2 ≤ n)
    (hβ : β ≠ 0) (hV : 0 < Vy)
    (hηρ : (β^2 * joint w) / Vy ≤ ρy / Vy)
    (hη1 : (β^2 * joint w) / Vy ≤ 1) :
    affinePanelOverlap n w α β Vy ρy := by
  rw [affine_panel_iff w α β Vy ρy hn hβ hV]
  have hη0 : 0 ≤ (β^2 * joint w) / Vy :=
    div_nonneg (mul_nonneg (sq_nonneg β) (mul_nonneg w.lo (sub_nonneg.mpr w.hi))) hV.le
  refine ⟨by linarith, ?_⟩
  rw [max_eq_left (sub_nonpos.mpr hηρ), mul_zero, add_zero]
  exact hη1

theorem b11_certificate (α β : ℝ) (hβ : β ≠ 0) :
    affinePanelOverlap 2 halfS α β (3 * β^2 / 8) (β^2 / 8) ∧
    ¬affinePanelOverlap 3 halfS α β (3 * β^2 / 8) (β^2 / 8) := by
  have hV : 0 < 3 * β^2 / 8 := by positivity
  rw [affine_panel_iff halfS α β _ _ (by decide : 2 ≤ 2) hβ hV,
      affine_panel_iff halfS α β _ _ (by decide : 2 ≤ 3) hβ hV]
  have hb2 : β^2 ≠ 0 := pow_ne_zero 2 hβ
  have h1 : β^2 * joint halfS / (3 * β^2 / 8) = 2/3 := by unfold joint halfS; field_simp; norm_num
  have h2 : (β^2 / 8) / (3 * β^2 / 8) = 1/3 := by field_simp
  rw [h1, h2]
  norm_num [max_def]

/-! ## B12: Calibration-free, forward-map-free 4-repeat discriminant Δ₄ -/

def meanL (p : Lottery ℝ) : ℝ := E p id
def cm2 (p : Lottery ℝ) : ℝ := E p (fun z => (z - meanL p)^2)
def cm3 (p : Lottery ℝ) : ℝ := E p (fun z => (z - meanL p)^3)
def cm4 (p : Lottery ℝ) : ℝ := E p (fun z => (z - meanL p)^4)
def delta4 (p : Lottery ℝ) : ℝ := cm4 p * cm2 p - (cm3 p)^2 - (cm2 p)^3

theorem delta4_quad_identity (p : Lottery ℝ) :
    E p (fun z => (cm2 p * (z - meanL p)^2 - cm3 p * (z - meanL p) - (cm2 p)^2)^2) =
      cm2 p * delta4 p := by
  set μ := meanL p
  set m2 := cm2 p
  set m3 := cm3 p
  set m4 := cm4 p
  have h1 : E p (fun z => z - μ) = 0 := by
    rw [e_sub, show E p (fun z => z) = μ from rfl, e_const]; ring
  have h2 : E p (fun z => (z - μ)^2) = m2 := rfl
  have h3 : E p (fun z => (z - μ)^3) = m3 := rfl
  have h4 : E p (fun z => (z - μ)^4) = m4 := rfl
  have he : (fun z : ℝ => (m2 * (z - μ)^2 - m3 * (z - μ) - m2^2)^2) =
      (fun z => (m2^2 * (z - μ)^4 + (-2 * m2 * m3) * (z - μ)^3) +
                ((m3^2 - 2 * m2^3) * (z - μ)^2 + (2 * m2^2 * m3) * (z - μ)) +
                m2^4) := by
    funext z; ring
  rw [he, e_add, e_add, e_lin, e_lin, e_const, h4, h3, h2, h1]
  unfold delta4
  ring

theorem delta4_nonneg (p : Lottery ℝ) : 0 ≤ delta4 p := by
  have hm2 : 0 ≤ cm2 p :=
    (e_const p 0).symm.le.trans (e_mono p (fun z => sq_nonneg (z - meanL p)))
  rcases eq_or_lt_of_le hm2 with h0 | hpos
  · unfold delta4
    have hcm3 : cm3 p = 0 := by
      have hsup : ∀ z, inSupport p z → (z - meanL p)^2 = 0 :=
        (e_eq_zero_iff_support p _ (fun z _ => sq_nonneg _)).mp h0.symm
      exact (e_eq_zero_iff_support p (fun z => (z - meanL p)^3) (fun z hz => by
        have hz0 : z - meanL p = 0 := sq_eq_zero_iff.mp (hsup z hz)
        simp [hz0])).mpr (fun z hz => by
        have hz0 : z - meanL p = 0 := sq_eq_zero_iff.mp (hsup z hz)
        simp [hz0])
    rw [← h0, hcm3]; norm_num
  · have hq : 0 ≤ cm2 p * delta4 p := by
      rw [← delta4_quad_identity]
      exact (e_const p 0).symm.le.trans (e_mono p (fun _ => sq_nonneg _))
    exact nonneg_of_mul_nonneg_right hq hpos

theorem delta4_eq_zero_iff_two_point (p : Lottery ℝ) :
    delta4 p = 0 ↔ ∃ a b : ℝ, ∀ z, inSupport p z → z = a ∨ z = b := by
  set μ := meanL p
  set m2 := cm2 p
  set m3 := cm3 p
  have hm2 : 0 ≤ m2 :=
    (e_const p 0).symm.le.trans (e_mono p (fun z => sq_nonneg (z - μ)))
  constructor
  · intro hd
    rcases eq_or_lt_of_le hm2 with h0 | hpos
    · have hsup : ∀ z, inSupport p z → (z - μ)^2 = 0 :=
        (e_eq_zero_iff_support p _ (fun z _ => sq_nonneg _)).mp h0.symm
      exact ⟨μ, μ, fun z hz => Or.inl (sub_eq_zero.mp (sq_eq_zero_iff.mp (hsup z hz)))⟩
    · have hE0 : E p (fun z => (m2 * (z - μ)^2 - m3 * (z - μ) - m2^2)^2) = 0 := by
        rw [delta4_quad_identity, hd, mul_zero]
      have hroot : ∀ z, inSupport p z → m2 * (z - μ)^2 - m3 * (z - μ) - m2^2 = 0 :=
        fun z hz => sq_eq_zero_iff.mp
          ((e_eq_zero_iff_support p _ (fun _ _ => sq_nonneg _)).mp hE0 z hz)
      have hdisc_nn : 0 ≤ m3^2 + 4 * m2^3 := by positivity
      let s := Real.sqrt (m3^2 + 4 * m2^3)
      have hs : s^2 = m3^2 + 4 * m2^3 := Real.sq_sqrt hdisc_nn
      refine ⟨μ + (m3 - s) / (2 * m2), μ + (m3 + s) / (2 * m2), fun z hz => ?_⟩
      have hr := hroot z hz
      have hfac : (2 * m2 * (z - μ) - (m3 - s)) * (2 * m2 * (z - μ) - (m3 + s)) = 0 := by
        calc _ = 4 * m2 * (m2 * (z - μ)^2 - m3 * (z - μ) - m2^2) + (m3^2 + 4 * m2^3 - s^2) := by ring
          _ = 0 := by rw [hr, hs]; ring
      rcases mul_eq_zero.mp hfac with hl | hr'
      · left; field_simp [hpos.ne']; linarith
      · right; field_simp [hpos.ne']; linarith
  · rintro ⟨a, b, hsup⟩
    rcases eq_or_lt_of_le hm2 with h0 | hpos
    · have hs : ∀ z, inSupport p z → (z - μ)^2 = 0 :=
        (e_eq_zero_iff_support p _ (fun z _ => sq_nonneg _)).mp h0.symm
      have hcm3 : m3 = 0 :=
        (e_eq_zero_iff_support p (fun z => (z - μ)^3) (fun z hz => by
          simp [sq_eq_zero_iff.mp (hs z hz)])).mpr (fun z hz => by
          simp [sq_eq_zero_iff.mp (hs z hz)])
      unfold delta4; rw [show cm2 p = m2 from rfl, show cm3 p = m3 from rfl, ← h0, hcm3]; norm_num
    · have hprod : ∀ z, inSupport p z → (z - a) * (z - b) = 0 := by
        intro z hz; rcases hsup z hz with rfl | rfl <;> ring
      set α := a - μ
      set β := b - μ
      have hpoly : ∀ z, inSupport p z → (z - μ)^2 - (α + β) * (z - μ) + α * β = 0 := by
        intro z hz
        calc _ = (z - a) * (z - b) := by simp only [α, β]; ring
          _ = 0 := hprod z hz
      have hm1 : E p (fun z => z - μ) = 0 := by
        rw [e_sub, show E p (fun z => z) = μ from rfl, e_const]; ring
      have hEpoly : E p (fun z => (z - μ)^2 - (α + β) * (z - μ) + α * β) = 0 :=
        (e_eq_zero_iff_support p _ (fun z hz => le_of_eq (hpoly z hz).symm)).mpr hpoly
      have hαβ : α * β = -m2 := by
        have hlin : E p (fun z => (α + β) * (z - μ)) = (α + β) * E p (fun z => z - μ) := by
          simpa using e_lin p (α + β) 0 (fun z => z - μ) (fun _ => 0)
        rw [e_add, e_sub, hlin, hm1, e_const] at hEpoly
        change m2 - (α + β) * 0 + α * β = 0 at hEpoly
        linarith
      have hE3 : E p (fun z => (z - μ) * ((z - μ)^2 - (α + β) * (z - μ) + α * β)) = 0 := by
        have hzero : ∀ z, inSupport p z →
            (z - μ) * ((z - μ)^2 - (α + β) * (z - μ) + α * β) = 0 := by
          intro z hz; rw [hpoly z hz, mul_zero]
        exact (e_eq_zero_iff_support p _ (fun z hz => le_of_eq (hzero z hz).symm)).mpr hzero
      have hαpb : m3 = (α + β) * m2 := by
        have he : (fun z : ℝ => (z - μ) * ((z - μ)^2 - (α + β) * (z - μ) + α * β)) =
            (fun z => (1 * (z - μ)^3 + (-(α + β)) * (z - μ)^2) + (α * β) * (z - μ)) := by
          funext z; ring
        have hlin1 : E p (fun z => (α * β) * (z - μ)) = (α * β) * E p (fun z => z - μ) := by
          simpa using e_lin p (α * β) 0 (fun z => z - μ) (fun _ => 0)
        rw [he, e_add, e_lin p 1 (-(α + β)) (fun z => (z - μ)^3) (fun z => (z - μ)^2),
            hlin1, hm1] at hE3
        change 1 * m3 + -(α + β) * m2 + α * β * 0 = 0 at hE3
        linarith
      have hq0 : ∀ z, inSupport p z → m2 * (z - μ)^2 - m3 * (z - μ) - m2^2 = 0 := by
        intro z hz
        have hmul : m2 * ((z - μ)^2 - (α + β) * (z - μ) + α * β) = 0 := by
          rw [hpoly z hz, mul_zero]
        rw [hαpb]
        nlinarith [hmul, hαβ]
      have hE0 : E p (fun z => (m2 * (z - μ)^2 - m3 * (z - μ) - m2^2)^2) = 0 :=
        (e_eq_zero_iff_support p _ (fun _ _ => sq_nonneg _)).mpr (fun z hz => by simp [hq0 z hz])
      rw [delta4_quad_identity] at hE0
      exact (mul_eq_zero.mp hE0).resolve_left hpos.ne'

theorem delta4_affine_invariant (α β : ℝ) (p : Lottery ℝ) :
    delta4 (mapLottery (fun z => α + β * z) p) = β^6 * delta4 p := by
  have hm : meanL (mapLottery (fun z => α + β * z) p) = α + β * meanL p := by
    unfold meanL
    rw [e_mapLottery]
    have he : (fun x : ℝ => id (α + β * x)) = (fun x => β * id x + α * (1 : ℝ)) := by funext x; simp [id]; ring
    rw [he, e_lin p β α id (fun _ => 1), e_const]
    ring
  have hpow : ∀ k : ℕ, E (mapLottery (fun z => α + β * z) p)
      (fun z => (z - (α + β * meanL p))^k) = β^k * E p (fun z => (z - meanL p)^k) := by
    intro k
    rw [e_mapLottery]
    have he : (fun x : ℝ => (α + β * x - (α + β * meanL p))^k) =
        (fun x => β^k * (x - meanL p)^k + 0 * 0) := by
      funext x; rw [show α + β * x - (α + β * meanL p) = β * (x - meanL p) by ring, mul_pow]; ring
    rw [he, e_lin p (β^k) 0]; ring
  unfold delta4 cm2 cm3 cm4
  rw [hm, hpow 2, hpow 3, hpow 4]
  ring

def panel4 (p : Lottery ℝ) (e0 e1 e2 e3 : ℝ → Lottery ℝ) : Lottery (Fin 4 → ℝ) :=
  mapLottery
    (fun ⟨z, ⟨ε0, ⟨ε1, ⟨ε2, ε3⟩⟩⟩⟩ => ![z + ε0, z + ε1, z + ε2, z + ε3])
    (prodLottery p (fun z =>
      prodLottery (e0 z) (fun _ =>
        prodLottery (e1 z) (fun _ =>
          prodLottery (e2 z) (fun _ => e3 z)))))

private theorem panel4_eval (p : Lottery ℝ) (e0 e1 e2 e3 : ℝ → Lottery ℝ)
    (f : (Fin 4 → ℝ) → ℝ) :
    E (panel4 p e0 e1 e2 e3) f =
      E p (fun z => E (e0 z) (fun ε0 => E (e1 z) (fun ε1 =>
        E (e2 z) (fun ε2 => E (e3 z) (fun ε3 => f ![z + ε0, z + ε1, z + ε2, z + ε3]))))) := by
  unfold panel4
  simp only [e_mapLottery, e_prodLottery]

private theorem e_shift_zero (r : Lottery ℝ) (hr : E r id = 0) (z μ c : ℝ) :
    E r (fun ε => c * (z + ε - μ)) = c * (z - μ) := by
  have he : (fun ε : ℝ => c * (z + ε - μ)) = (fun ε => c * id ε + (c * (z - μ)) * (1 : ℝ)) := by
    funext ε; simp [id]; ring
  rw [he, e_lin r c (c * (z - μ)) id (fun _ => 1), hr, e_const]; ring

theorem panel4_mean (p : Lottery ℝ) (e0 e1 e2 e3 : ℝ → Lottery ℝ)
    (h0 : ∀ z, E (e0 z) id = 0) :
    E (panel4 p e0 e1 e2 e3) (fun y => y 0) = meanL p := by
  rw [panel4_eval]
  unfold meanL
  congr 1; funext z
  simp only [Matrix.cons_val_zero, e_const]
  rw [e_add, e_const, show E (e0 z) (fun ε0 => ε0) = E (e0 z) id from rfl, h0 z, add_zero]
  rfl

theorem panel4_cm2 (p : Lottery ℝ) (e0 e1 e2 e3 : ℝ → Lottery ℝ)
    (h0 : ∀ z, E (e0 z) id = 0) (h1 : ∀ z, E (e1 z) id = 0) :
    E (panel4 p e0 e1 e2 e3) (fun y => (y 0 - meanL p) * (y 1 - meanL p)) = cm2 p := by
  rw [panel4_eval]
  unfold cm2
  congr 1; funext z
  simp only [Matrix.cons_val_zero, Matrix.cons_val_one, e_const]
  simp_rw [e_shift_zero (e1 z) (h1 z) z (meanL p)]
  rw [show (fun ε0 => (z + ε0 - meanL p) * (z - meanL p)) =
      (fun ε0 => (z - meanL p) * (z + ε0 - meanL p)) by funext; ring,
      e_shift_zero (e0 z) (h0 z) z (meanL p)]
  ring

theorem panel4_cm3 (p : Lottery ℝ) (e0 e1 e2 e3 : ℝ → Lottery ℝ)
    (h0 : ∀ z, E (e0 z) id = 0) (h1 : ∀ z, E (e1 z) id = 0) (h2 : ∀ z, E (e2 z) id = 0) :
    E (panel4 p e0 e1 e2 e3) (fun y => (y 0 - meanL p) * (y 1 - meanL p) * (y 2 - meanL p)) =
      cm3 p := by
  rw [panel4_eval]
  unfold cm3
  congr 1; funext z
  simp only [Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val, e_const]
  simp_rw [e_shift_zero (e2 z) (h2 z) z (meanL p)]
  have h1' : ∀ ε0, E (e1 z) (fun ε1 => (z + ε0 - meanL p) * (z + ε1 - meanL p) * (z - meanL p)) =
      (z + ε0 - meanL p) * (z - meanL p) * (z - meanL p) := by
    intro ε0
    rw [show (fun ε1 => (z + ε0 - meanL p) * (z + ε1 - meanL p) * (z - meanL p)) =
        (fun ε1 => ((z + ε0 - meanL p) * (z - meanL p)) * (z + ε1 - meanL p)) by funext; ring,
        e_shift_zero (e1 z) (h1 z) z (meanL p)]
  simp_rw [h1']
  rw [show (fun ε0 => (z + ε0 - meanL p) * (z - meanL p) * (z - meanL p)) =
      (fun ε0 => ((z - meanL p) * (z - meanL p)) * (z + ε0 - meanL p)) by funext; ring,
      e_shift_zero (e0 z) (h0 z) z (meanL p)]
  ring

theorem panel4_cm4 (p : Lottery ℝ) (e0 e1 e2 e3 : ℝ → Lottery ℝ)
    (h0 : ∀ z, E (e0 z) id = 0) (h1 : ∀ z, E (e1 z) id = 0)
    (h2 : ∀ z, E (e2 z) id = 0) (h3 : ∀ z, E (e3 z) id = 0) :
    E (panel4 p e0 e1 e2 e3)
      (fun y => (y 0 - meanL p) * (y 1 - meanL p) * (y 2 - meanL p) * (y 3 - meanL p)) =
      cm4 p := by
  rw [panel4_eval]
  unfold cm4
  congr 1; funext z
  simp only [Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val]
  simp_rw [e_shift_zero (e3 z) (h3 z) z (meanL p)]
  have h2' : ∀ ε0 ε1, E (e2 z) (fun ε2 =>
      (z + ε0 - meanL p) * (z + ε1 - meanL p) * (z + ε2 - meanL p) * (z - meanL p)) =
      (z + ε0 - meanL p) * (z + ε1 - meanL p) * (z - meanL p) * (z - meanL p) := by
    intro ε0 ε1
    rw [show (fun ε2 => (z + ε0 - meanL p) * (z + ε1 - meanL p) * (z + ε2 - meanL p) * (z - meanL p)) =
      (fun ε2 => ((z + ε0 - meanL p) * (z + ε1 - meanL p) * (z - meanL p)) * (z + ε2 - meanL p))
      by funext; ring, e_shift_zero (e2 z) (h2 z) z (meanL p)]
  simp_rw [h2']
  have h1' : ∀ ε0, E (e1 z) (fun ε1 =>
      (z + ε0 - meanL p) * (z + ε1 - meanL p) * (z - meanL p) * (z - meanL p)) =
      (z + ε0 - meanL p) * (z - meanL p) * (z - meanL p) * (z - meanL p) := by
    intro ε0
    rw [show (fun ε1 => (z + ε0 - meanL p) * (z + ε1 - meanL p) * (z - meanL p) * (z - meanL p)) =
      (fun ε1 => ((z + ε0 - meanL p) * (z - meanL p) * (z - meanL p)) * (z + ε1 - meanL p))
      by funext; ring, e_shift_zero (e1 z) (h1 z) z (meanL p)]
  simp_rw [h1']
  rw [show (fun ε0 => (z + ε0 - meanL p) * (z - meanL p) * (z - meanL p) * (z - meanL p)) =
    (fun ε0 => ((z - meanL p) * (z - meanL p) * (z - meanL p)) * (z + ε0 - meanL p))
    by funext; ring, e_shift_zero (e0 z) (h0 z) z (meanL p)]; ring

/-- B12: Four conditionally independent unbiased repeats recover Δ₄ identically,
with no variance bound, no error-shape assumption, and no knowledge of the scale. -/
theorem delta4_four_repeats_recovery (p : Lottery ℝ) (e0 e1 e2 e3 : ℝ → Lottery ℝ)
    (h0 : ∀ z, E (e0 z) id = 0) (h1 : ∀ z, E (e1 z) id = 0)
    (h2 : ∀ z, E (e2 z) id = 0) (h3 : ∀ z, E (e3 z) id = 0) :
    let q := panel4 p e0 e1 e2 e3
    let μ := E q (fun y => y 0)
    let m2 := E q (fun y => (y 0 - μ) * (y 1 - μ))
    let m3 := E q (fun y => (y 0 - μ) * (y 1 - μ) * (y 2 - μ))
    let m4 := E q (fun y => (y 0 - μ) * (y 1 - μ) * (y 2 - μ) * (y 3 - μ))
    m4 * m2 - m3^2 - m2^3 = delta4 p := by
  dsimp only
  rw [panel4_mean p e0 e1 e2 e3 h0,
      panel4_cm2 p e0 e1 e2 e3 h0 h1,
      panel4_cm3 p e0 e1 e2 e3 h0 h1 h2,
      panel4_cm4 p e0 e1 e2 e3 h0 h1 h2 h3]
  rfl

theorem delta4_refutes_two_subgroups (p : Lottery Share) (f : Share → ℝ)
    (hpure : ∀ s, inSupport p s → s.x = 0 ∨ s.x = 1) :
    delta4 (mapLottery f p) = 0 := by
  rw [delta4_eq_zero_iff_two_point]
  refine ⟨f zeroS, f oneS, fun y hy => ?_⟩
  obtain ⟨s, hs, rfl⟩ := (inSupport_mapLottery f p y).mp hy
  rcases hpure s hs with h0 | h1
  · left
    have hse : s = zeroS := by cases s; simp only at h0; subst h0; rfl
    rw [hse]
  · right
    have hse : s = oneS := by cases s; simp only at h1; subst h1; rfl
    rw [hse]

theorem b12_three_point_certificate :
    let w1 : Share := ⟨1/3, by norm_num, by norm_num⟩
    let p3 : Lottery ℝ := .mix w1 (.point 0) (.mix halfS (.point (1/2)) (.point 1))
    let p2 : Lottery ℝ := .mix halfS (.point 0) (.point 1)
    delta4 p3 = 1/432 ∧ delta4 p2 = 0 := by
  dsimp only
  unfold delta4 cm4 cm3 cm2 meanL
  norm_num [E, halfS, id]

/-! ## B13: Bivariate cross-visit rank & coexistence-sign theorem -/

def cov2 {α : Type} (p : Lottery α) (f g : α → ℝ) : ℝ :=
  E p (fun x => (f x - E p f) * (g x - E p g))

theorem cov2_const_left {α : Type} (p : Lottery α) (c : ℝ) (g : α → ℝ) :
    cov2 p (fun x => c + g x) = cov2 p g := by
  funext h
  unfold cov2
  have hm : E p (fun x => c + g x) = c + E p g := by rw [e_add, e_const]
  rw [hm]
  congr 1; funext x; ring

theorem cov2_linear_expand {α : Type} (p : Lottery α) (f1 f2 g1 g2 : α → ℝ)
    (a b c d : ℝ) :
    cov2 p (fun x => a * f1 x + b * f2 x) (fun x => c * g1 x + d * g2 x) =
      a * c * cov2 p f1 g1 + a * d * cov2 p f1 g2 +
      b * c * cov2 p f2 g1 + b * d * cov2 p f2 g2 := by
  unfold cov2
  have hm1 : E p (fun x => a * f1 x + b * f2 x) = a * E p f1 + b * E p f2 := e_lin p a b f1 f2
  have hm2 : E p (fun x => c * g1 x + d * g2 x) = c * E p g1 + d * E p g2 := e_lin p c d g1 g2
  rw [hm1, hm2]
  have he : (fun x => (a * f1 x + b * f2 x - (a * E p f1 + b * E p f2)) *
        (c * g1 x + d * g2 x - (c * E p g1 + d * E p g2))) =
      (fun x =>
        (a * c * ((f1 x - E p f1) * (g1 x - E p g1)) +
         a * d * ((f1 x - E p f1) * (g2 x - E p g2))) +
        (b * c * ((f2 x - E p f2) * (g1 x - E p g1)) +
         b * d * ((f2 x - E p f2) * (g2 x - E p g2)))) := by
    funext x; ring
  rw [he, e_add, e_lin, e_lin]
  ring

def bivarPanel2 (p : Lottery (ℝ × ℝ))
    (e1 e2 : (ℝ × ℝ) → Lottery (ℝ × ℝ)) : Lottery ((ℝ × ℝ) × (ℝ × ℝ)) :=
  mapLottery
    (fun t : (ℝ × ℝ) × ((ℝ × ℝ) × (ℝ × ℝ)) =>
      ((t.1.1 + t.2.1.1, t.1.2 + t.2.1.2), (t.1.1 + t.2.2.1, t.1.2 + t.2.2.2)))
    (prodLottery p (fun uv =>
      prodLottery (e1 uv) (fun _ => e2 uv)))

private theorem bivarPanel2_eval (p : Lottery (ℝ × ℝ))
    (e1 e2 : (ℝ × ℝ) → Lottery (ℝ × ℝ)) (f : ((ℝ × ℝ) × (ℝ × ℝ)) → ℝ) :
    E (bivarPanel2 p e1 e2) f =
      E p (fun uv => E (e1 uv) (fun ε1 => E (e2 uv) (fun ε2 =>
        f ((uv.1 + ε1.1, uv.2 + ε1.2), (uv.1 + ε2.1, uv.2 + ε2.2))))) := by
  unfold bivarPanel2
  simp only [e_mapLottery, e_prodLottery]

/-- B13 (part 1): Cross-visit covariance cancels arbitrary same-visit error variances
and arbitrary same-visit fiducial timing covariance between the two channels. -/
theorem bivariate_cross_visit_cancellation (p : Lottery (ℝ × ℝ))
    (e1 e2 : (ℝ × ℝ) → Lottery (ℝ × ℝ))
    (h1a : ∀ uv, E (e1 uv) Prod.fst = 0) (h1b : ∀ uv, E (e1 uv) Prod.snd = 0)
    (h2a : ∀ uv, E (e2 uv) Prod.fst = 0) (h2b : ∀ uv, E (e2 uv) Prod.snd = 0)
    (αA αR βA γA γR βR : ℝ) :
    let q := bivarPanel2 p e1 e2
    let A1 := fun z : (ℝ × ℝ) × (ℝ × ℝ) => αA + βA * z.1.1 + γA * z.1.2
    let R1 := fun z : (ℝ × ℝ) × (ℝ × ℝ) => αR + γR * z.1.1 + βR * z.1.2
    let A2 := fun z : (ℝ × ℝ) × (ℝ × ℝ) => αA + βA * z.2.1 + γA * z.2.2
    let R2 := fun z : (ℝ × ℝ) × (ℝ × ℝ) => αR + γR * z.2.1 + βR * z.2.2
    let LA := fun uv : ℝ × ℝ => αA + βA * uv.1 + γA * uv.2
    let LR := fun uv : ℝ × ℝ => αR + γR * uv.1 + βR * uv.2
    cov2 q A1 A2 = cov2 p LA LA ∧
    cov2 q R1 R2 = cov2 p LR LR ∧
    cov2 q A1 R2 = cov2 p LA LR := by
  dsimp only
  have hmean1 : ∀ (c1 c2 c0 : ℝ),
      E (bivarPanel2 p e1 e2) (fun z => c0 + c1 * z.1.1 + c2 * z.1.2) =
      E p (fun uv => c0 + c1 * uv.1 + c2 * uv.2) := by
    intro c1 c2 c0
    rw [bivarPanel2_eval]
    congr 1; funext uv
    simp only [e_const]
    have he : (fun ε1 : ℝ × ℝ => c0 + c1 * (uv.1 + ε1.1) + c2 * (uv.2 + ε1.2)) =
        (fun ε1 => (c1 * ε1.1 + c2 * ε1.2) + (c0 + c1 * uv.1 + c2 * uv.2) * 1) := by
      funext ε1; ring
    rw [he, e_add, e_lin _ c1 c2 Prod.fst Prod.snd, h1a uv, h1b uv, e_const]; ring
  have hmean2 : ∀ (c1 c2 c0 : ℝ),
      E (bivarPanel2 p e1 e2) (fun z => c0 + c1 * z.2.1 + c2 * z.2.2) =
      E p (fun uv => c0 + c1 * uv.1 + c2 * uv.2) := by
    intro c1 c2 c0
    rw [bivarPanel2_eval]
    congr 1; funext uv
    have he : (fun ε2 : ℝ × ℝ => c0 + c1 * (uv.1 + ε2.1) + c2 * (uv.2 + ε2.2)) =
        (fun ε2 => (c1 * ε2.1 + c2 * ε2.2) + (c0 + c1 * uv.1 + c2 * uv.2) * (1 : ℝ)) := by
      funext ε2; ring
    have hin : E (e2 uv) (fun ε2 : ℝ × ℝ => c0 + c1 * (uv.1 + ε2.1) + c2 * (uv.2 + ε2.2)) =
        c0 + c1 * uv.1 + c2 * uv.2 := by
      rw [he, e_add, e_lin _ c1 c2 Prod.fst Prod.snd, h2a uv, h2b uv, e_const]; ring
    simp_rw [hin]
    exact e_const _ _
  have hcross : ∀ (a0 a1 a2 b0 b1 b2 : ℝ),
      cov2 (bivarPanel2 p e1 e2)
        (fun z => a0 + a1 * z.1.1 + a2 * z.1.2)
        (fun z => b0 + b1 * z.2.1 + b2 * z.2.2) =
      cov2 p (fun uv => a0 + a1 * uv.1 + a2 * uv.2) (fun uv => b0 + b1 * uv.1 + b2 * uv.2) := by
    intro a0 a1 a2 b0 b1 b2
    unfold cov2
    rw [hmean1 a1 a2 a0, hmean2 b1 b2 b0, bivarPanel2_eval]
    congr 1; funext uv
    set mA := E p (fun uv => a0 + a1 * uv.1 + a2 * uv.2)
    set mB := E p (fun uv => b0 + b1 * uv.1 + b2 * uv.2)
    have hinner2 : ∀ ε1 : ℝ × ℝ,
        E (e2 uv) (fun ε2 => (a0 + a1 * (uv.1 + ε1.1) + a2 * (uv.2 + ε1.2) - mA) *
          (b0 + b1 * (uv.1 + ε2.1) + b2 * (uv.2 + ε2.2) - mB)) =
        (a0 + a1 * (uv.1 + ε1.1) + a2 * (uv.2 + ε1.2) - mA) *
          (b0 + b1 * uv.1 + b2 * uv.2 - mB) := by
      intro ε1
      set c := a0 + a1 * (uv.1 + ε1.1) + a2 * (uv.2 + ε1.2) - mA
      have he : (fun ε2 : ℝ × ℝ => c * (b0 + b1 * (uv.1 + ε2.1) + b2 * (uv.2 + ε2.2) - mB)) =
          (fun ε2 => (c * b1 * ε2.1 + c * b2 * ε2.2) +
            (c * (b0 + b1 * uv.1 + b2 * uv.2 - mB)) * 1) := by funext ε2; ring
      rw [he, e_add, e_lin _ (c * b1) (c * b2) Prod.fst Prod.snd, h2a uv, h2b uv, e_const]; ring
    simp_rw [hinner2]
    set d := b0 + b1 * uv.1 + b2 * uv.2 - mB
    have he1 : (fun ε1 : ℝ × ℝ => (a0 + a1 * (uv.1 + ε1.1) + a2 * (uv.2 + ε1.2) - mA) * d) =
        (fun ε1 => (d * a1 * ε1.1 + d * a2 * ε1.2) +
          ((a0 + a1 * uv.1 + a2 * uv.2 - mA) * d) * 1) := by funext ε1; ring
    rw [he1, e_add, e_lin _ (d * a1) (d * a2) Prod.fst Prod.snd, h1a uv, h1b uv, e_const]; ring
  exact ⟨hcross αA βA γA αA βA γA, hcross αR γR βR αR γR βR, hcross αA βA γA αR γR βR⟩

/-- B13 (part 2): Any single-mechanism latent law has rank-1 (zero determinant)
under arbitrary affine cross-talk. -/
theorem single_mechanism_det_zero (p : Lottery (ℝ × ℝ)) (αA αR βA γA γR βR : ℝ)
    (h1 : (∃ c : ℝ, ∀ uv, inSupport p uv → uv.2 = c * uv.1) ∨
          (∀ uv, inSupport p uv → uv.1 = 0)) :
    let LA := fun uv : ℝ × ℝ => αA + βA * uv.1 + γA * uv.2
    let LR := fun uv : ℝ × ℝ => αR + γR * uv.1 + βR * uv.2
    cov2 p LA LA * cov2 p LR LR - (cov2 p LA LR)^2 = 0 := by
  dsimp only
  have hdet_col : ∀ (a b : ℝ) (f : ℝ × ℝ → ℝ),
      cov2 p (fun uv => a * f uv) (fun uv => a * f uv) *
        cov2 p (fun uv => b * f uv) (fun uv => b * f uv) -
      (cov2 p (fun uv => a * f uv) (fun uv => b * f uv))^2 = 0 := by
    intro a b f
    have hL : ∀ x y : ℝ, cov2 p (fun uv => x * f uv) (fun uv => y * f uv) =
        x * y * cov2 p f f := by
      intro x y
      simpa using cov2_linear_expand p f (fun _ => 0) f (fun _ => 0) x 0 y 0
    rw [hL a a, hL b b, hL a b]; ring
  have hshift : ∀ (αA' αR' : ℝ) (g h : ℝ × ℝ → ℝ),
      cov2 p (fun uv => αA' + g uv) (fun uv => αR' + h uv) = cov2 p g h := by
    intro αA' αR' g h
    have he1 : cov2 p (fun uv => αA' + g uv) (fun uv => αR' + h uv) =
        cov2 p g (fun uv => αR' + h uv) := congrFun (cov2_const_left p αA' g) _
    rw [he1]
    unfold cov2
    rw [show E p (fun uv => αR' + h uv) = αR' + E p h by rw [e_add, e_const]]
    congr 1; funext uv; ring
  have hcov_eq : ∀ (f1 f2 g1 g2 : ℝ × ℝ → ℝ),
      (∀ uv, inSupport p uv → f1 uv = f2 uv) →
      (∀ uv, inSupport p uv → g1 uv = g2 uv) →
      cov2 p f1 g1 = cov2 p f2 g2 := by
    intro f1 f2 g1 g2 hf hg
    have hmf : E p f1 = E p f2 := by
      have : E p (fun x => (f1 x - f2 x)^2) = 0 :=
        (e_eq_zero_iff_support p _ (fun _ _ => sq_nonneg _)).mpr (fun x hx => by simp [hf x hx])
      have hd : E p (fun x => f1 x - f2 x) = 0 :=
        (e_eq_zero_iff_support p _ (fun x hx => le_of_eq (sub_eq_zero.mpr (hf x hx)).symm)).mpr
          (fun x hx => sub_eq_zero.mpr (hf x hx))
      rw [e_sub] at hd; linarith
    have hmg : E p g1 = E p g2 := by
      have hd : E p (fun x => g1 x - g2 x) = 0 :=
        (e_eq_zero_iff_support p _ (fun x hx => le_of_eq (sub_eq_zero.mpr (hg x hx)).symm)).mpr
          (fun x hx => sub_eq_zero.mpr (hg x hx))
      rw [e_sub] at hd; linarith
    unfold cov2
    rw [hmf, hmg]
    have hd : E p (fun x => (f1 x - E p f2) * (g1 x - E p g2) -
        (f2 x - E p f2) * (g2 x - E p g2)) = 0 :=
      (e_eq_zero_iff_support p _ (fun x hx => by rw [hf x hx, hg x hx]; ring_nf; rfl)).mpr
        (fun x hx => by rw [hf x hx, hg x hx]; ring)
    rw [e_sub] at hd; linarith
  rcases h1 with ⟨c, hc⟩ | h0
  · rw [show (fun uv : ℝ × ℝ => αA + βA * uv.1 + γA * uv.2) =
          (fun uv => αA + (βA * uv.1 + γA * uv.2)) by funext; ring,
        show (fun uv : ℝ × ℝ => αR + γR * uv.1 + βR * uv.2) =
          (fun uv => αR + (γR * uv.1 + βR * uv.2)) by funext; ring,
        hshift αA αA, hshift αR αR, hshift αA αR]
    rw [hcov_eq (fun uv => βA * uv.1 + γA * uv.2) (fun uv => (βA + γA * c) * uv.1)
          (fun uv => βA * uv.1 + γA * uv.2) (fun uv => (βA + γA * c) * uv.1)
          (fun uv h => by rw [hc uv h]; ring) (fun uv h => by rw [hc uv h]; ring),
        hcov_eq (fun uv => γR * uv.1 + βR * uv.2) (fun uv => (γR + βR * c) * uv.1)
          (fun uv => γR * uv.1 + βR * uv.2) (fun uv => (γR + βR * c) * uv.1)
          (fun uv h => by rw [hc uv h]; ring) (fun uv h => by rw [hc uv h]; ring),
        hcov_eq (fun uv => βA * uv.1 + γA * uv.2) (fun uv => (βA + γA * c) * uv.1)
          (fun uv => γR * uv.1 + βR * uv.2) (fun uv => (γR + βR * c) * uv.1)
          (fun uv h => by rw [hc uv h]; ring) (fun uv h => by rw [hc uv h]; ring)]
    exact hdet_col (βA + γA * c) (γR + βR * c) Prod.fst
  · rw [show (fun uv : ℝ × ℝ => αA + βA * uv.1 + γA * uv.2) =
          (fun uv => αA + (βA * uv.1 + γA * uv.2)) by funext; ring,
        show (fun uv : ℝ × ℝ => αR + γR * uv.1 + βR * uv.2) =
          (fun uv => αR + (γR * uv.1 + βR * uv.2)) by funext; ring,
        hshift αA αA, hshift αR αR, hshift αA αR]
    rw [hcov_eq (fun uv => βA * uv.1 + γA * uv.2) (fun uv => γA * uv.2)
          (fun uv => βA * uv.1 + γA * uv.2) (fun uv => γA * uv.2)
          (fun uv h => by rw [h0 uv h]; ring) (fun uv h => by rw [h0 uv h]; ring),
        hcov_eq (fun uv => γR * uv.1 + βR * uv.2) (fun uv => βR * uv.2)
          (fun uv => γR * uv.1 + βR * uv.2) (fun uv => βR * uv.2)
          (fun uv h => by rw [h0 uv h]; ring) (fun uv h => by rw [h0 uv h]; ring),
        hcov_eq (fun uv => βA * uv.1 + γA * uv.2) (fun uv => γA * uv.2)
          (fun uv => γR * uv.1 + βR * uv.2) (fun uv => βR * uv.2)
          (fun uv h => by rw [h0 uv h]; ring) (fun uv h => by rw [h0 uv h]; ring)]
    exact hdet_col γA βR Prod.snd

/-- B13 (part 3): Pure disjoint subgroups with arbitrary person-level severity
have strictly nonpositive latent cross-covariance when cross-talk vanishes. -/
theorem pure_subgroups_cov_nonpos (p : Lottery (ℝ × ℝ)) (αA αR βA βR : ℝ)
    (hβA : 0 ≤ βA) (hβR : 0 ≤ βR)
    (hpure : ∀ uv, inSupport p uv → 0 ≤ uv.1 ∧ 0 ≤ uv.2 ∧ uv.1 * uv.2 = 0) :
    cov2 p (fun uv => αA + βA * uv.1) (fun uv => αR + βR * uv.2) =
      -(βA * βR * E p Prod.fst * E p Prod.snd) ∧
    cov2 p (fun uv => αA + βA * uv.1) (fun uv => αR + βR * uv.2) ≤ 0 := by
  have hprod0 : E p (fun uv => uv.1 * uv.2) = 0 :=
    (e_eq_zero_iff_support p _ (fun uv h => le_of_eq (hpure uv h).2.2.symm)).mpr
      (fun uv h => (hpure uv h).2.2)
  have heq : cov2 p (fun uv => αA + βA * uv.1) (fun uv => αR + βR * uv.2) =
      -(βA * βR * E p Prod.fst * E p Prod.snd) := by
    unfold cov2
    have hm1 : E p (fun uv => αA + βA * uv.1) = αA + βA * E p Prod.fst := by
      rw [e_add, e_const]; simpa using congrArg (αA + ·) (e_lin p βA 0 Prod.fst (fun _ => 0))
    have hm2 : E p (fun uv => αR + βR * uv.2) = αR + βR * E p Prod.snd := by
      rw [e_add, e_const]; simpa using congrArg (αR + ·) (e_lin p βR 0 Prod.snd (fun _ => 0))
    rw [hm1, hm2]
    have he : (fun uv : ℝ × ℝ => (αA + βA * uv.1 - (αA + βA * E p Prod.fst)) *
          (αR + βR * uv.2 - (αR + βR * E p Prod.snd))) =
        (fun uv => βA * βR * (uv.1 * uv.2) +
          (-(βA * βR * E p Prod.snd)) * uv.1 +
          (-(βA * βR * E p Prod.fst)) * uv.2 +
          (βA * βR * E p Prod.fst * E p Prod.snd)) := by funext uv; ring
    rw [he, e_add, e_add, e_const, e_lin p (βA * βR) (-(βA * βR * E p Prod.snd)),
        show E p (fun uv => (-(βA * βR * E p Prod.fst)) * uv.2) =
          (-(βA * βR * E p Prod.fst)) * E p Prod.snd by
          simpa using e_lin p (-(βA * βR * E p Prod.fst)) 0 Prod.snd (fun _ => 0),
        hprod0]
    ring
  refine ⟨heq, ?_⟩
  rw [heq]
  have h1 : 0 ≤ E p Prod.fst := e_nonneg_of_support p Prod.fst (fun uv h => (hpure uv h).1)
  have h2 : 0 ≤ E p Prod.snd := e_nonneg_of_support p Prod.snd (fun uv h => (hpure uv h).2.1)
  have : 0 ≤ βA * βR * E p Prod.fst * E p Prod.snd := by positivity
  linarith

theorem cross_visit_coexistence_witness (p : Lottery (ℝ × ℝ)) (αA αR βA βR : ℝ)
    (hβA : 0 ≤ βA) (hβR : 0 ≤ βR)
    (hnn : ∀ uv, inSupport p uv → 0 ≤ uv.1 ∧ 0 ≤ uv.2)
    (hpos : 0 < cov2 p (fun uv => αA + βA * uv.1) (fun uv => αR + βR * uv.2)) :
    ∃ uv, inSupport p uv ∧ 0 < uv.1 ∧ 0 < uv.2 := by
  by_contra hnone
  have hpure : ∀ uv, inSupport p uv → 0 ≤ uv.1 ∧ 0 ≤ uv.2 ∧ uv.1 * uv.2 = 0 := by
    intro uv huv
    refine ⟨(hnn uv huv).1, (hnn uv huv).2, ?_⟩
    rcases eq_or_lt_of_le (hnn uv huv).1 with h1 | h1
    · simp [← h1]
    · rcases eq_or_lt_of_le (hnn uv huv).2 with h2 | h2
      · simp [← h2]
      · exfalso; exact hnone ⟨uv, huv, h1, h2⟩
  linarith [(pure_subgroups_cov_nonpos p αA αR βA βR hβA hβR hpure).2]

/-! ## B14: Exact fundamental impossibility boundaries -/

/-- B14a: With arbitrary unbounded person-level severity S, a pure 50/50 binary
subgroup mixture (zero coexistence) induces the EXACT same distribution as any
finite-support law q (including any continuous-coexistence distribution). -/
theorem severity_mimics_any_law (q : Lottery ℝ) :
    ∃ p_pure : Lottery (Share × ℝ),
      (∀ ds, inSupport p_pure ds → ds.1.x = 0 ∨ ds.1.x = 1) ∧
      ∀ f : ℝ → ℝ, E (mapLottery (fun ds => ds.2 * (2 * ds.1.x - 1)) p_pure) f = E q f := by
  refine ⟨.mix halfS (mapLottery (fun z => (oneS, z)) q)
                     (mapLottery (fun z => (zeroS, -z)) q), ?_, ?_⟩
  · intro ds hds
    rcases hds with ⟨_, h1⟩ | ⟨_, h2⟩
    · obtain ⟨z, _, rfl⟩ := (inSupport_mapLottery _ q ds).mp h1
      right; rfl
    · obtain ⟨z, _, rfl⟩ := (inSupport_mapLottery _ q ds).mp h2
      left; rfl
  · intro f
    simp only [mapLottery, E, e_mapLottery, oneS, zeroS, halfS]
    have h1 : (fun x : ℝ => f (x * (2 * (1:ℝ) - 1))) = f := by funext x; congr 1; ring
    have h2 : (fun x : ℝ => f ((-x) * (2 * (0:ℝ) - 1))) = f := by funext x; congr 1; ring
    rw [h1, h2]; ring

/-- B14b: Under unknown 2×2 channel cross-talk, ANY strictly positive-definite
2×2 covariance matrix is reproduced identically by BOTH a pure disjoint-subgroup
law (u·v ≡ 0) and a 100%-coexistence law (u > 0 ∧ v > 0). -/
theorem unknown_crosstalk_cov_equivalence (s11 s12 s22 : ℝ)
    (h11 : 0 < s11) (hdet : 0 < s11 * s22 - s12^2) :
    ∃ (p_pure p_coex : Lottery (ℝ × ℝ))
      (a11 a12 a21 a22 b11 b12 b21 b22 : ℝ),
      (∀ uv, inSupport p_pure uv → 0 ≤ uv.1 ∧ 0 ≤ uv.2 ∧ uv.1 * uv.2 = 0) ∧
      (∀ uv, inSupport p_coex uv → 0 < uv.1 ∧ 0 < uv.2) ∧
      cov2 p_pure (fun uv => a11 * uv.1 + a12 * uv.2) (fun uv => a11 * uv.1 + a12 * uv.2) = s11 ∧
      cov2 p_pure (fun uv => a11 * uv.1 + a12 * uv.2) (fun uv => a21 * uv.1 + a22 * uv.2) = s12 ∧
      cov2 p_pure (fun uv => a21 * uv.1 + a22 * uv.2) (fun uv => a21 * uv.1 + a22 * uv.2) = s22 ∧
      cov2 p_coex (fun uv => b11 * uv.1 + b12 * uv.2) (fun uv => b11 * uv.1 + b12 * uv.2) = s11 ∧
      cov2 p_coex (fun uv => b11 * uv.1 + b12 * uv.2) (fun uv => b21 * uv.1 + b22 * uv.2) = s12 ∧
      cov2 p_coex (fun uv => b21 * uv.1 + b22 * uv.2) (fun uv => b21 * uv.1 + b22 * uv.2) = s22 := by
  let L11 := Real.sqrt s11
  let L21 := s12 / L11
  let L22 := Real.sqrt (s22 - s12^2 / s11)
  have hL11 : L11^2 = s11 := Real.sq_sqrt h11.le
  have hsub_pos : 0 < s22 - s12^2 / s11 := by
    rw [sub_pos, div_lt_iff₀ h11]; linarith
  have hL22 : L22^2 = s22 - s12^2 / s11 := Real.sq_sqrt hsub_pos.le
  have hL11_ne : L11 ≠ 0 := (Real.sqrt_pos.mpr h11).ne'
  -- Pure law on {(0,0), (2,0), (0,2)} with weights (1/2, 1/4, 1/4):
  -- Var(u) = 3/4, Var(v) = 3/4, Cov(u,v) = -1/4.
  -- Inverse Cholesky of [[3/4, -1/4], [-1/4, 3/4]]: [[2/√3, 0], [1/√6, √(3/2)]].
  let p_pure : Lottery (ℝ × ℝ) :=
    .mix halfS (.point (0, 0)) (.mix halfS (.point (2, 0)) (.point (0, 2)))
  let p_coex : Lottery (ℝ × ℝ) :=
    .mix halfS (.mix halfS (.point (1, 1)) (.point (1, 2)))
               (.mix halfS (.point (2, 1)) (.point (2, 2)))
  let r3 := Real.sqrt 3
  let r2 := Real.sqrt 2
  have hr3 : r3^2 = 3 := Real.sq_sqrt (by norm_num)
  have hr2 : r2^2 = 2 := Real.sq_sqrt (by norm_num)
  have hr3_ne : r3 ≠ 0 := (Real.sqrt_pos.mpr (by norm_num)).ne'
  have hr2_ne : r2 ≠ 0 := (Real.sqrt_pos.mpr (by norm_num)).ne'
  let q11 := 2 / r3
  let q21 := 1 / (r2 * r3)
  let q22 := r3 / r2
  refine ⟨p_pure, p_coex,
    L11 * q11, 0,
    L21 * q11 + L22 * q21, L22 * q22,
    2 * L11, 0,
    2 * L21, 2 * L22, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro uv huv
    rcases huv with ⟨_, rfl⟩ | ⟨_, ⟨_, rfl⟩ | ⟨_, rfl⟩⟩ <;> norm_num
  · intro uv huv
    rcases huv with ⟨_, ⟨_, rfl⟩ | ⟨_, rfl⟩⟩ | ⟨_, ⟨_, rfl⟩ | ⟨_, rfl⟩⟩ <;> norm_num
  · have hu : cov2 p_pure Prod.fst Prod.fst = 3/4 := by unfold cov2; norm_num [p_pure, E, halfS]
    rw [cov2_linear_expand, hu]
    dsimp only [q11]; field_simp [hr3_ne]
    nlinarith [hL11, hr3]
  · have hu : cov2 p_pure Prod.fst Prod.fst = 3/4 := by unfold cov2; norm_num [p_pure, E, halfS]
    have huv : cov2 p_pure Prod.fst Prod.snd = -1/4 := by unfold cov2; norm_num [p_pure, E, halfS]
    rw [cov2_linear_expand, hu, huv]
    simp only [zero_mul, add_zero]
    dsimp only [q11, q21, q22, L21]
    field_simp [hr3_ne, hr2_ne, hL11_ne]
    rw [hr3]; ring
  · have hu : cov2 p_pure Prod.fst Prod.fst = 3/4 := by unfold cov2; norm_num [p_pure, E, halfS]
    have hv : cov2 p_pure Prod.snd Prod.snd = 3/4 := by unfold cov2; norm_num [p_pure, E, halfS]
    have huv : cov2 p_pure Prod.fst Prod.snd = -1/4 := by unfold cov2; norm_num [p_pure, E, halfS]
    have hvu : cov2 p_pure Prod.snd Prod.fst = -1/4 := by unfold cov2; norm_num [p_pure, E, halfS]
    rw [cov2_linear_expand, hu, hv, huv, hvu]
    dsimp only [q11, q21, q22, L21]
    field_simp [hr3_ne, hr2_ne, hL11_ne]
    have h4 : L11^2 * L22^2 = s11 * s22 - s12^2 := by
      rw [hL11, hL22]; field_simp [h11.ne']
    have hcalc : (s12 * 2 * r2 + L11 * L22) * ((s12 * 2 * r2 + L11 * L22) * 3 + -(L11 * 3 * L22) + -(L11 * 3 * L22)) +
        L11 ^ 2 * 9 * L22 ^ 2 * 3 = 12 * r2 ^ 2 * s12 ^ 2 + 24 * L11 ^ 2 * L22 ^ 2 := by ring
    rw [show r3^4 = (r3^2)^2 by ring, hr3]
    norm_num
    rw [hcalc, hr2, mul_assoc 24, h4, hL11]
    ring
  · have hu : cov2 p_coex Prod.fst Prod.fst = 1/4 := by unfold cov2; norm_num [p_coex, E, halfS]
    rw [cov2_linear_expand, hu]
    nlinarith [hL11]
  · have hu : cov2 p_coex Prod.fst Prod.fst = 1/4 := by unfold cov2; norm_num [p_coex, E, halfS]
    have huv : cov2 p_coex Prod.fst Prod.snd = 0 := by unfold cov2; norm_num [p_coex, E, halfS]
    rw [cov2_linear_expand, hu, huv]
    simp only [mul_zero, zero_mul, add_zero]
    dsimp only [L21]; field_simp [hL11_ne]; ring
  · have hu : cov2 p_coex Prod.fst Prod.fst = 1/4 := by unfold cov2; norm_num [p_coex, E, halfS]
    have hv : cov2 p_coex Prod.snd Prod.snd = 1/4 := by unfold cov2; norm_num [p_coex, E, halfS]
    have huv : cov2 p_coex Prod.fst Prod.snd = 0 := by unfold cov2; norm_num [p_coex, E, halfS]
    have hvu : cov2 p_coex Prod.snd Prod.fst = 0 := by unfold cov2; norm_num [p_coex, E, halfS]
    rw [cov2_linear_expand, hu, hv, huv, hvu]
    dsimp only [L21]; field_simp [hL11_ne]
    have h4 : L11^2 * L22^2 = s11 * s22 - s12^2 := by
      rw [hL11, hL22]; field_simp [h11.ne']
    nlinarith [h4]

theorem b14_pos_cov_certificate :
    ∃ (p_pure p_coex : Lottery (ℝ × ℝ))
      (a11 a12 a21 a22 b11 b12 b21 b22 : ℝ),
      (∀ uv, inSupport p_pure uv → 0 ≤ uv.1 ∧ 0 ≤ uv.2 ∧ uv.1 * uv.2 = 0) ∧
      (∀ uv, inSupport p_coex uv → 0 < uv.1 ∧ 0 < uv.2) ∧
      cov2 p_pure (fun uv => a11 * uv.1 + a12 * uv.2) (fun uv => a11 * uv.1 + a12 * uv.2) = 1 ∧
      cov2 p_pure (fun uv => a11 * uv.1 + a12 * uv.2) (fun uv => a21 * uv.1 + a22 * uv.2) = 1/2 ∧
      cov2 p_pure (fun uv => a21 * uv.1 + a22 * uv.2) (fun uv => a21 * uv.1 + a22 * uv.2) = 1 ∧
      cov2 p_coex (fun uv => b11 * uv.1 + b12 * uv.2) (fun uv => b11 * uv.1 + b12 * uv.2) = 1 ∧
      cov2 p_coex (fun uv => b11 * uv.1 + b12 * uv.2) (fun uv => b21 * uv.1 + b22 * uv.2) = 1/2 ∧
      cov2 p_coex (fun uv => b21 * uv.1 + b22 * uv.2) (fun uv => b21 * uv.1 + b22 * uv.2) = 1 :=
  unknown_crosstalk_cov_equivalence 1 (1/2) 1 (by norm_num) (by norm_num)

end CardiacResearch.Mech
