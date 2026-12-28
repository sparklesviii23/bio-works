import CardiacResearch.ClinicalAnalysis

/-! A9. Joint sharp sensitivity envelope for bounded classification error and selection.
The missing-row low probability is parametrized by an odds tilt, with the continuous
extension at the two probability endpoints. This concerns population laws. -/
namespace CardiacResearch.Clinical
noncomputable section
open Set

def compatibleError (m u f b : ℝ) : Prop :=
  ∃ fp fn : ℝ, fp ∈ Icc 0 f ∧ fn ∈ Icc 0 b ∧ m = (1-fn)*u + fp*(1-u)

def lowerU (m f : ℝ) := max 0 ((m-f)/(1-f))
def upperU (m b : ℝ) := min 1 (m/(1-b))

theorem error_sharp {m f b : ℝ} (hm : m ∈ Icc (0:ℝ) 1) (hf : f ∈ Ico (0:ℝ) 1)
    (hb : b ∈ Ico (0:ℝ) 1) (u : ℝ) :
    (u ∈ Icc (0:ℝ) 1 ∧ compatibleError m u f b) ↔ u ∈ Icc (lowerU m f) (upperU m b) := by
  simp only [lowerU, upperU, mem_Icc, max_le_iff, le_min_iff,
    div_le_iff₀ (sub_pos.mpr hf.2), le_div_iff₀ (sub_pos.mpr hb.2)]
  constructor
  · rintro ⟨⟨hu,hu'⟩, fp,fn, ⟨hp,hp'⟩, ⟨hn,hn'⟩, he⟩
    exact ⟨⟨hu, by nlinarith [mul_nonneg hn hu, mul_nonneg (sub_nonneg.mpr hp') (sub_nonneg.mpr hu')]⟩,
      ⟨hu', by nlinarith [mul_nonneg hp (sub_nonneg.mpr hu'), mul_nonneg (sub_nonneg.mpr hn') hu]⟩⟩
  · rintro ⟨⟨hu,h1⟩, ⟨hu',h2⟩⟩
    refine ⟨⟨hu,hu'⟩, ?_⟩
    rcases lt_trichotomy u m with hl|he|hg
    · have hpos : 0 < 1-u := by linarith [hm.2]
      refine ⟨(m-u)/(1-u), 0, ⟨div_nonneg (by linarith) hpos.le, ?_⟩, ⟨le_rfl, hb.1⟩, ?_⟩
      · rw [div_le_iff₀ hpos]
        linarith
      · rw [div_mul_cancel₀ _ hpos.ne']
        ring
    · exact ⟨0, 0, ⟨le_rfl, hf.1⟩, ⟨le_rfl, hb.1⟩, by simp [he]⟩
    · have hpos : 0 < u := by linarith [hm.1]
      refine ⟨0, (u-m)/u, ⟨le_rfl, hf.1⟩, ⟨div_nonneg (by linarith) hpos.le, ?_⟩, ?_⟩
      · rw [div_le_iff₀ hpos]
        linarith
      · rw [sub_mul, div_mul_cancel₀ _ hpos.ne']
        ring

def tilt (u r : ℝ) := r*u/(1-u+r*u)
def burden (q u r : ℝ) := q*u + (1-q)*tilt u r

theorem tilt_pos {u r : ℝ} (hu : u ∈ Icc (0:ℝ) 1) (hr : 0 < r) : 0 < 1-u+r*u := by
  rcases eq_or_lt_of_le hu.1 with h|h
  · rw [← h]
    norm_num
  · exact add_pos_of_nonneg_of_pos (sub_nonneg.mpr hu.2) (mul_pos hr h)

theorem tilt_mem {u r : ℝ} (hu : u ∈ Icc (0:ℝ) 1) (hr : 0 < r) : tilt u r ∈ Icc (0:ℝ) 1 := by
  have hd := tilt_pos hu hr
  unfold tilt
  exact ⟨div_nonneg (mul_nonneg hr.le hu.1) hd.le,
    (div_le_iff₀ hd).2 (by linarith [hu.2])⟩

theorem burden_mono {q u v r s : ℝ} (hq : q ∈ Icc (0:ℝ) 1)
    (hu : u ∈ Icc (0:ℝ) 1) (hv : v ∈ Icc (0:ℝ) 1) (hr : 0 < r)
    (huv : u ≤ v) (hrs : r ≤ s) : burden q u r ≤ burden q v s := by
  apply add_le_add (mul_le_mul_of_nonneg_left huv hq.1)
  apply mul_le_mul_of_nonneg_left _ (sub_nonneg.mpr hq.2)
  unfold tilt
  rw [div_le_div_iff₀ (tilt_pos hu hr) (tilt_pos hv (hr.trans_le hrs))]
  have h := add_nonneg (mul_nonneg hr.le (sub_nonneg.mpr huv))
    (mul_nonneg (mul_nonneg (sub_nonneg.mpr hrs) hv.1) (sub_nonneg.mpr hu.2))
  linarith

def blend (a d s : ℝ) := a + (d-a)*s
theorem blend_mem {a d s : ℝ} (h : a ≤ d) (hs : s ∈ Icc (0:ℝ) 1) :
    blend a d s ∈ Icc a d := by
  unfold blend
  exact ⟨by linarith [mul_nonneg (sub_nonneg.mpr h) hs.1],
    by linarith [mul_nonneg (sub_nonneg.mpr h) (sub_nonneg.mpr hs.2)]⟩

theorem burden_image {q a d l h : ℝ} (hq : q ∈ Icc (0:ℝ) 1)
    (ha : 0 ≤ a) (had : a ≤ d) (hd : d ≤ 1) (hl : 0 < l) (hlh : l ≤ h) (t : ℝ) :
    (∃ u r, u ∈ Icc a d ∧ r ∈ Icc l h ∧ burden q u r = t) ↔
      t ∈ Icc (burden q a l) (burden q d h) := by
  have hU : ∀ u ∈ Icc a d, u ∈ Icc (0:ℝ) 1 :=
    fun _ hu => ⟨ha.trans hu.1, hu.2.trans hd⟩
  constructor
  · rintro ⟨u,r,hu,hr,rfl⟩
    exact ⟨burden_mono hq (hU a (left_mem_Icc.mpr had)) (hU u hu) hl hu.1 hr.1,
      burden_mono hq (hU u hu) (hU d (right_mem_Icc.mpr had)) (hl.trans_le hr.1) hu.2 hr.2⟩
  · intro ht
    let F : ℝ → ℝ := fun s => burden q (blend a d s) (blend l h s)
    have hcont : ContinuousOn F (Icc 0 1) := by
      unfold F burden tilt
      apply ContinuousOn.add
      · unfold blend
        fun_prop
      · apply ContinuousOn.mul continuousOn_const
        apply ContinuousOn.div
        · unfold blend
          fun_prop
        · unfold blend
          fun_prop
        · exact fun s hs => (tilt_pos (hU _ (blend_mem had hs))
            (hl.trans_le (blend_mem hlh hs).1)).ne'
    have h0 : F 0 = burden q a l := by simp [F, blend]
    have h1 : F 1 = burden q d h := by simp [F, blend]
    rw [← h0, ← h1] at ht
    obtain ⟨s,hs,he⟩ := intermediate_value_Icc zero_le_one hcont ht
    exact ⟨_, _, blend_mem had hs, blend_mem hlh hs, he⟩

theorem joint_sensitivity {q m f b l h : ℝ} (hq : q ∈ Ioc (0:ℝ) 1)
    (hm : m ∈ Icc (0:ℝ) 1) (hf : f ∈ Ico (0:ℝ) 1) (hb : b ∈ Ico (0:ℝ) 1)
    (hl : 0 < l) (hlh : l ≤ h) (t : ℝ) :
    (∃ u r, (u ∈ Icc (0:ℝ) 1 ∧ compatibleError m u f b) ∧ r ∈ Icc l h ∧ burden q u r = t) ↔
      t ∈ Icc (burden q (lowerU m f) l) (burden q (upperU m b) h) := by
  have hm' := (error_sharp hm hf hb m).mp
    ⟨hm, 0, 0, ⟨le_rfl,hf.1⟩, ⟨le_rfl,hb.1⟩, by ring⟩
  simp_rw [error_sharp hm hf hb]
  exact burden_image ⟨hq.1.le, hq.2⟩ (le_max_left _ _) (hm'.1.trans hm'.2)
    (min_le_left _ _) hl hlh t

/-- Each feasible model has a genuine status-by-measurement law and a
conditional true-by-recorded law among those measured. -/
theorem sensitivity_laws {q m f b u r : ℝ} (hq : q ∈ Ioc (0:ℝ) 1)
    (hf : f ∈ Ico (0:ℝ) 1) (hb : b ∈ Ico (0:ℝ) 1) (hu : u ∈ Icc (0:ℝ) 1)
    (hr : 0 < r) (he : compatibleError m u f b) :
    ∃ P R : Joint, P.row = q ∧ P.firstRisk = u ∧ P.event = burden q u r ∧
      R.row = u ∧ R.event = m ∧ R.b ≤ u*b ∧ R.c ≤ (1-u)*f := by
  obtain ⟨fp,fn,hp,hn,hm⟩ := he
  have hq' := And.intro hq.1.le hq.2
  have hv := tilt_mem hu hr
  have ht : 0 ≤ 1-fn ∧ 1-fn ≤ 1 := by constructor <;> linarith [hn.1, hn.2, hb.2]
  have hw := And.intro hp.1 (hp.2.trans hf.2.le)
  have hP := law_margins hq' hu hv
  have hR := law_margins hu ht hw
  refine ⟨law q u _ hq' hu hv, law u _ _ hu ht hw, hP.1, hP.2.2.1 hq.1, hP.2.1, hR.1, ?_, ?_, ?_⟩
  · rw [hR.2.1, hm]
    ring
  · simp only [law, sub_sub_cancel]
    exact mul_le_mul_of_nonneg_left hn.2 hu.1
  · exact mul_le_mul_of_nonneg_left hp.2 (sub_nonneg.mpr hu.2)
/-- At most five percent false positives and false negatives, half to twice the
measured odds among missing cases. These are assumption-dependent shares above threshold. -/
theorem sensitivity_certificate :
    1 - burden (121/714) (upperU (36/121) (1/20)) 2 = 3759599/6825959 ∧
    1 - burden (121/714) (lowerU (36/121) (1/20)) (1/2) = 1326650/1595601 ∧
    1 - burden (716/5869) (upperU (110/716) (1/20)) 2 = 324190061/440579961 ∧
    1 - burden (716/5869) (lowerU (110/716) (1/20)) (1/2) = 671260140/717127241 := by
  norm_num [burden, tilt, upperU, lowerU, min_def, max_def]

def criticalOdds (q u : ℝ) := ((1/2-q*u)*(1-u))/(u*(1/2-q*(1-u)))

/-- The formula applies in the interior with positive denominator. The un-divided
burden inequality remains valid at all boundaries. -/
theorem critical_odds {q u r : ℝ} (hu : u ∈ Ioc (0:ℝ) 1) (hr : 0 < r)
    (hd : 0 < 1/2-q*(1-u)) :
    burden q u r < 1/2 ↔ r < criticalOdds q u := by
  have hpos := tilt_pos ⟨hu.1.le,hu.2⟩ hr
  unfold criticalOdds burden tilt
  rw [← mul_div_assoc, ← lt_sub_iff_add_lt', div_lt_iff₀ hpos, lt_div_iff₀ (mul_pos hu.1 hd)]
  constructor <;> intro H <;> linarith

theorem robust_above {q m f b l h : ℝ} (hq : q ∈ Ioc (0:ℝ) 1)
    (hm : m ∈ Icc (0:ℝ) 1) (hf : f ∈ Ico (0:ℝ) 1) (hb : b ∈ Ico (0:ℝ) 1)
    (hl : 0 < l) (hlh : l ≤ h) :
    (∀ u r, u ∈ Icc (0:ℝ) 1 → compatibleError m u f b → r ∈ Icc l h →
      1/2 < 1-burden q u r) ↔ burden q (upperU m b) h < 1/2 := by
  have hm' := (error_sharp hm hf hb m).mp
    ⟨hm, 0, 0, ⟨le_rfl,hf.1⟩, ⟨le_rfl,hb.1⟩, by ring⟩
  have hw := (error_sharp hm hf hb _).mpr (right_mem_Icc.mpr (hm'.1.trans hm'.2))
  constructor
  · intro H
    linarith [H _ h hw.1 hw.2 (right_mem_Icc.mpr hlh)]
  · intro H u r hu he hr
    have H' := burden_mono ⟨hq.1.le, hq.2⟩ hu hw.1 (hl.trans_le hr.1)
      ((error_sharp hm hf hb u).mp ⟨hu,he⟩).2 hr.2
    linarith

theorem tipping_certificate :
    criticalOdds (121/714) (36/121) = 535/192 ∧
    criticalOdds (716/5869) (110/716) = 1711647/256135 ∧
    criticalOdds (121/714) (upperU (36/121) (1/20)) = 3191159/1248960 ∧
    criticalOdds (716/5869) (upperU (110/716) (1/20)) = 305373461/48786650 := by
  norm_num [criticalOdds, upperU, min_def]

end
end CardiacResearch.Clinical
