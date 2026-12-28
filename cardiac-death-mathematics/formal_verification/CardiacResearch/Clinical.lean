import CardiacResearch.PopulationBurden
import CardiacResearch.CompetingAndMissing
import Mathlib.Algebra.BigOperators.Ring.Finset

/-! Binary experiments, classification, measurement, selection, and potential outcomes.
An atom table is a finite probability law on two binary coordinates, in row-major order.
Lean's total division is never interpreted as conditioning on an empty row. -/
namespace CardiacResearch.Clinical
noncomputable section

structure Joint where
  a : ℝ
  b : ℝ
  c : ℝ
  d : ℝ
  ha : 0 ≤ a
  hb : 0 ≤ b
  hc : 0 ≤ c
  hd : 0 ≤ d
  total : a + b + c + d = 1

namespace Joint
variable (P : Joint)
def row : ℝ := P.a + P.b
def event : ℝ := P.a + P.c
def firstRisk : ℝ := P.a / P.row
def secondRisk : ℝ := P.c / (1 - P.row)
def share : ℝ := P.c / P.event

theorem row_mem : 0 ≤ P.row ∧ P.row ≤ 1 := by
  unfold row
  exact ⟨add_nonneg P.ha P.hb, by linarith [P.hc, P.hd, P.total]⟩

theorem second_row : 1 - P.row = P.c + P.d := by
  unfold row
  linarith [P.total]

theorem no_events : P.event = 0 ↔ P.a = 0 ∧ P.c = 0 := by
  unfold event
  constructor
  · intro h
    constructor <;> linarith [P.ha, P.hc]
  · rintro ⟨h, k⟩
    rw [h, k, add_zero]

theorem empty_first (h : P.row = 0) (he : 0 < P.event) : P.share = 1 := by
  have ha : P.a = 0 := by unfold row at h; linarith [P.ha, P.hb]
  have hc : P.c = P.event := by simp [event, ha]
  unfold share
  rw [hc, div_self he.ne']

theorem empty_second (h : P.row = 1) : P.share = 0 := by
  have hc : P.c = 0 := by linarith [P.second_row, P.hc, P.hd]
  simp [share, hc]

theorem first_atom (h : 0 < P.row) : P.row * P.firstRisk = P.a := by
  unfold firstRisk
  field_simp

theorem second_atom (h : P.row < 1) : (1 - P.row) * P.secondRisk = P.c := by
  unfold secondRisk
  have hp : 0 < 1 - P.row := sub_pos.mpr h
  field_simp

/-- A1. Conditioning on the event in a nonempty two-row risk experiment. -/
theorem share_formula (h : 0 < P.row) (k : P.row < 1) (_he : 0 < P.event) :
    P.share = lowRiskEventFraction P.row P.firstRisk P.secondRisk := by
  unfold lowRiskEventFraction
  rw [P.first_atom h, P.second_atom k]
  rfl

theorem majority (he : 0 < P.event) :
    (1 / 2 < P.share ↔ P.a < P.c) ∧ (P.share = 1 / 2 ↔ P.a = P.c) := by
  unfold share
  rw [lt_div_iff₀ he, div_eq_iff he.ne']
  unfold event
  constructor <;> constructor <;> intro H <;> linarith

theorem majority_ratio (h : 0 < P.row) (k : P.row < 1)
    (he : 0 < P.event) (hl : 0 < P.secondRisk) :
    1 / 2 < P.share ↔ P.firstRisk / P.secondRisk < (1 - P.row) / P.row := by
  rw [(P.majority he).1, div_lt_div_iff₀ hl h, mul_comm P.firstRisk,
      P.first_atom h, P.second_atom k]

/-- A2. Row = disease, event = positive test, a = true positive mass. -/
theorem bayes (h : 0 < P.row) (k : P.row < 1) (_he : 0 < P.event) :
    P.a / P.event = ppv P.row P.firstRisk (1 - P.secondRisk) := by
  unfold ppv
  rw [sub_sub_cancel, mul_comm P.firstRisk, mul_comm P.secondRisk,
      P.first_atom h, P.second_atom k]
  rfl

end Joint

/-- Build a joint law, including when a row is empty, from a mixture and kernels. -/
def law (q u v : ℝ) (hq : 0 ≤ q ∧ q ≤ 1) (hu : 0 ≤ u ∧ u ≤ 1)
    (hv : 0 ≤ v ∧ v ≤ 1) : Joint where
  a := q * u
  b := q * (1 - u)
  c := (1 - q) * v
  d := (1 - q) * (1 - v)
  ha := mul_nonneg hq.1 hu.1
  hb := mul_nonneg hq.1 (sub_nonneg.mpr hu.2)
  hc := mul_nonneg (sub_nonneg.mpr hq.2) hv.1
  hd := mul_nonneg (sub_nonneg.mpr hq.2) (sub_nonneg.mpr hv.2)
  total := by ring

/-- A2. The exact equality cases include perfect specificity and degenerate prevalence. -/
theorem ppv_bound {p s c : ℝ} (hp : 0 ≤ p ∧ p ≤ 1) (hs : 0 ≤ s ∧ s ≤ 1)
    (hc : 0 ≤ c ∧ c ≤ 1) (hd : 0 < s*p + (1-c)*(1-p)) :
    ppv p s c ≤ p / (p + (1-c)*(1-p)) ∧
    (ppv p s c = p / (p + (1-c)*(1-p)) ↔ s = 1 ∨ p = 0 ∨ c = 1 ∨ p = 1) := by
  have hb : 0 < p + (1-c)*(1-p) := by nlinarith [hp.1, hs.2]
  have hx : p * (s*p + (1-c)*(1-p)) - s*p * (p + (1-c)*(1-p)) =
      (1-s) * p * (1-c) * (1-p) := by ring
  unfold ppv
  rw [div_le_div_iff₀ hd hb, div_eq_div_iff hd.ne' hb.ne']
  constructor
  · have hh := mul_nonneg (mul_nonneg (mul_nonneg (sub_nonneg.mpr hs.2) hp.1)
      (sub_nonneg.mpr hc.2)) (sub_nonneg.mpr hp.2)
    linarith
  · rw [eq_comm, ← sub_eq_zero, hx]
    simp only [mul_eq_zero, sub_eq_zero, or_assoc, eq_comm (a := (1 : ℝ))]

/-- A3. Each pair gets half credit on a tie. -/
def concordance (x y : ℝ) : ℝ := if y < x then 1 else if x = y then 1/2 else 0

def auc {I J : Type*} [Fintype I] [Fintype J] (x : I → ℝ) (y : J → ℝ)
    (w : I → ℝ) (v : J → ℝ) : ℝ :=
  ∑ i, ∑ j, w i * v j * concordance (x i) (y j)

theorem auc_mono {I J : Type*} [Fintype I] [Fintype J] (x : I → ℝ) (y : J → ℝ)
    (w : I → ℝ) (v : J → ℝ) (g : ℝ → ℝ) (hg : StrictMono g) :
    auc (g ∘ x) (g ∘ y) w v = auc x y w v := by
  simp only [auc, Function.comp_apply, concordance, hg.lt_iff_lt, hg.injective.eq_iff]

/-- One prediction bin, one case and one control of equal mass. -/
theorem calibration_witness :
    StrictMono (fun x : ℝ => x / 2) ∧
    (1 : ℝ) / (1 + 1) = 1 / 2 ∧ (1 : ℝ) / (1 + 1) ≠ (1 / 2) / 2 := by
  refine ⟨fun _ _ h => div_lt_div_of_pos_right h (by norm_num), ?_⟩
  norm_num

/-- A5. In a case-only law take the first row as measured, the first column as low LVEF. -/
theorem missing_decomposition (P : Joint) (h : 0 < P.row) (k : P.row < 1) :
    P.event = P.row * P.firstRisk + (1 - P.row) * P.secondRisk := by
  rw [P.first_atom h, P.second_atom k]
  rfl

/-- A5. The restriction on an absent row imposes zero mass, not a conditional risk. -/
theorem selection_sharp {q u l r : ℝ} (hq : 0 ≤ q ∧ q ≤ 1) (hu : 0 ≤ u ∧ u ≤ 1)
    (hl : 0 ≤ l) (hr : r ≤ 1) (t : ℝ) :
    (∃ P : Joint, P.row = q ∧ P.a = q*u ∧ (1-q)*l ≤ P.c ∧ P.c ≤ (1-q)*r ∧ P.event = t) ↔
      q*u + (1-q)*l ≤ t ∧ t ≤ q*u + (1-q)*r := by
  constructor
  · rintro ⟨P, _, h, h1, h2, rfl⟩
    unfold Joint.event
    rw [h]
    exact ⟨add_le_add_right h1 _, add_le_add_right h2 _⟩
  · rintro ⟨h1, h2⟩
    let P : Joint := ⟨q*u, q*(1-u), t-q*u, (1-q)-(t-q*u), mul_nonneg hq.1 hu.1,
      mul_nonneg hq.1 (sub_nonneg.mpr hu.2),
      by linarith [mul_nonneg (sub_nonneg.mpr hq.2) hl],
      by linarith [mul_nonneg (sub_nonneg.mpr hq.2) (sub_nonneg.mpr hr)], by ring⟩
    refine ⟨P, ?_, rfl, ?_, ?_, ?_⟩ <;> simp only [P, Joint.row, Joint.event] <;> linarith

theorem missing_sharp {q u : ℝ} (hq : 0 ≤ q ∧ q ≤ 1) (hu : 0 ≤ u ∧ u ≤ 1) (t : ℝ) :
    (∃ P : Joint, P.row = q ∧ P.a = q*u ∧ P.event = t) ↔
      q*u ≤ t ∧ t ≤ q*u + (1-q) := by
  constructor
  · rintro ⟨P, h, ha, rfl⟩
    unfold Joint.event
    constructor <;> linarith [P.second_row, P.hc, P.hd]
  · intro ht
    obtain ⟨P, h, ha, _, _, he⟩ :=
      (selection_sharp hq hu (le_refl 0) (le_refl 1) t).2 (by simpa using ht)
    exact ⟨P, h, ha, he⟩

theorem missing_none (t : ℝ) :
    (∃ P : Joint, P.row = 0 ∧ P.event = t) ↔ 0 ≤ t ∧ t ≤ 1 := by
  constructor
  · rintro ⟨P, _, rfl⟩
    unfold Joint.event
    exact ⟨add_nonneg P.ha P.hc, by linarith [P.total, P.hb, P.hd]⟩
  · intro ht
    obtain ⟨P, h, _, he⟩ := (missing_sharp (q := 0) (u := 0) (by norm_num)
      (by norm_num) t).2 (by simpa using ht)
    exact ⟨P, h, he⟩

theorem missing_complete (P : Joint) (h : P.row = 1) : P.event = P.firstRisk := by
  have hc : P.c = 0 := by linarith [P.second_row, P.hc, P.hd]
  simp [Joint.event, Joint.firstRisk, h, hc]

theorem above_sharp {q u : ℝ} (hq : 0 ≤ q ∧ q ≤ 1) (hu : 0 ≤ u ∧ u ≤ 1) (s : ℝ) :
    (∃ P : Joint, P.row = q ∧ P.a = q*u ∧ 1-P.event = s) ↔
      q*(1-u) ≤ s ∧ s ≤ 1-q*u := by
  rw [← show (∃ P : Joint, P.row = q ∧ P.a = q*u ∧ P.event = 1-s) ↔
      (∃ P : Joint, P.row = q ∧ P.a = q*u ∧ 1-P.event = s) by
        apply exists_congr
        intro P
        exact and_congr_right (fun _ => and_congr_right (fun _ => by constructor <;> intro H <;> linarith))]
  rw [missing_sharp hq hu]
  constructor <;> rintro ⟨h1, h2⟩ <;> constructor <;> linarith

/-- A7. Coupling of two potential outcomes. In both groups no person is harmed.
Rows indicate untreated events, columns indicate treated events. -/
def groupOne : Joint :=
  ⟨18/100, 2/100, 0, 80/100, by norm_num, by norm_num, by norm_num, by norm_num, by norm_num⟩

def groupTwo : Joint :=
  ⟨5/100, 5/100, 0, 90/100, by norm_num, by norm_num, by norm_num, by norm_num, by norm_num⟩

theorem potential_reversal :
    groupOne.row = 20/100 ∧ groupOne.event = 18/100 ∧
    groupTwo.row = 10/100 ∧ groupTwo.event = 5/100 ∧
    groupTwo.row < groupOne.row ∧
    groupOne.row - groupOne.event < groupTwo.row - groupTwo.event := by
  norm_num [groupOne, groupTwo, Joint.row, Joint.event]

/-- Positive test probability holds precisely when one kind of positive has positive mass. -/
theorem test_domain {p s c : ℝ} (hp : 0 ≤ p ∧ p ≤ 1) (hs : 0 ≤ s ∧ s ≤ 1)
    (hc : 0 ≤ c ∧ c ≤ 1) :
    0 < s*p + (1-c)*(1-p) ↔ (0 < s ∧ 0 < p) ∨ (c < 1 ∧ p < 1) := by
  have hx := mul_nonneg hs.1 hp.1
  have hy := mul_nonneg (sub_nonneg.mpr hc.2) (sub_nonneg.mpr hp.2)
  constructor
  · intro h
    rcases lt_or_ge 0 (s*p) with h1|h1
    · exact Or.inl ⟨pos_of_mul_pos_left h1 hp.1, pos_of_mul_pos_right h1 hs.1⟩
    · have h2 : 0 < (1-c)*(1-p) := by linarith
      exact Or.inr ⟨sub_pos.mp (pos_of_mul_pos_left h2 (sub_nonneg.mpr hp.2)),
        sub_pos.mp (pos_of_mul_pos_right h2 (sub_nonneg.mpr hc.2))⟩
  · rintro (⟨h1,h2⟩|⟨h1,h2⟩)
    · exact add_pos_of_pos_of_nonneg (mul_pos h1 h2) hy
    · exact add_pos_of_nonneg_of_pos hx (mul_pos (sub_pos.mpr h1) (sub_pos.mpr h2))

/-- The measured and unmeasured margins of the constructed law have their intended meanings. -/
theorem law_margins {q u v : ℝ} (hq : 0 ≤ q ∧ q ≤ 1) (hu : 0 ≤ u ∧ u ≤ 1)
    (hv : 0 ≤ v ∧ v ≤ 1) :
    let P := law q u v hq hu hv
    P.row = q ∧ P.event = q*u + (1-q)*v ∧
    (0 < q → P.firstRisk = u) ∧ (q < 1 → P.secondRisk = v) := by
  intro P
  have hr : P.row = q := by simp only [P, Joint.row, law]; ring
  refine ⟨hr, rfl, fun h => ?_, fun h => ?_⟩
  · unfold Joint.firstRisk
    rw [hr]
    change q*u/q = u
    field_simp
  · unfold Joint.secondRisk
    rw [hr]
    change (1-q)*v/(1-q) = v
    have := sub_pos.mpr h
    field_simp

/-- Finite-sample sharpness in count space. k of the unmeasured cases can be above threshold. -/
theorem possible_counts (above missing totalAbove : ℕ) :
    (∃ k j : ℕ, k + j = missing ∧ above + k = totalAbove) ↔
      above ≤ totalAbove ∧ totalAbove ≤ above + missing := by
  constructor
  · rintro ⟨k, j, hk, ha⟩
    omega
  · rintro ⟨h1, h2⟩
    exact ⟨totalAbove - above, missing - (totalAbove - above), by omega, by omega⟩

/-- A one-bin forecast is calibrated iff its value equals the event fraction in that bin.
The row is actual outcome and the first column is the single observed bin. -/
def calibratedBin (P : Joint) (risk : ℝ) : Prop := 0 < P.event ∧ P.a / P.event = risk

theorem calibrated_then_not :
    ∃ P : Joint, P.event = 1 ∧ calibratedBin P (1/2) ∧ ¬ calibratedBin P ((1/2)/2) := by
  refine ⟨⟨1/2, 0, 1/2, 0, by norm_num, by norm_num, by norm_num, by norm_num, by norm_num⟩, ?_⟩
  norm_num [calibratedBin, Joint.event]

/-- Exact calculations on supplied counts, with no inference about source quality. -/
theorem profid_certificate :
    (1193 / 25058 : ℝ) / (1567 / 107603) = 128370379 / 39265886 ∧
    lowRiskEventFraction (25058/132661) (1193/25058) (1567/107603) = 1567/2760 ∧
    (1 / 2 : ℝ) < 1567 / 2760 := by
  norm_num [lowRiskEventFraction]

theorem ppv_certificate :
    ppv (54/100000) (9/10) (9/10) = 243 / 50216 ∧
    ppv (54/100000) 1 (9/10) = 270 / 50243 := by
  norm_num [ppv]

theorem above_certificate :
    (121/714 : ℝ)*(1-36/121) = 85/714 ∧ 1-(121/714 : ℝ)*(36/121) = 678/714 ∧
    (716/5869 : ℝ)*(1-110/716) = 606/5869 ∧ 1-(716/5869 : ℝ)*(110/716) = 5759/5869 ∧
    (∀ k : ℕ, 714 < 2*(85+k) ↔ 273 ≤ k) ∧ (∀ k : ℕ, 5869 < 2*(606+k) ↔ 2329 ≤ k) := by
  norm_num
  constructor <;> intro k <;> omega


/-- Same number and distribution of events, different risk denominators. -/
theorem case_only :
    ∃ P Q : Joint, P.event = Q.event ∧ 0 < P.event ∧ P.share = Q.share ∧
      0 < P.row ∧ P.row < 1 ∧ 0 < Q.row ∧ Q.row < 1 ∧
      P.firstRisk > P.secondRisk ∧ Q.firstRisk < Q.secondRisk := by
  refine ⟨⟨1/10,0,1/10,8/10,by norm_num,by norm_num,by norm_num,by norm_num,by norm_num⟩,
    ⟨1/10,8/10,1/10,0,by norm_num,by norm_num,by norm_num,by norm_num,by norm_num⟩, ?_⟩
  norm_num [Joint.share, Joint.firstRisk, Joint.secondRisk, Joint.event, Joint.row]

/-- Changing only the treated potential outcome law can eliminate benefit. -/
theorem untreated_not_benefit :
    ∃ P : Joint, P.row = groupOne.row ∧ P.row - P.event = 0 ∧
      0 < groupOne.row - groupOne.event := by
  refine ⟨⟨2/10,0,0,8/10,by norm_num,by norm_num,by norm_num,by norm_num,by norm_num⟩, ?_⟩
  norm_num [Joint.row, Joint.event, groupOne]

end
end CardiacResearch.Clinical
