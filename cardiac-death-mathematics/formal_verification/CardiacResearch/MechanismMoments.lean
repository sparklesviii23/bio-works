import CardiacResearch.Mechanism

/-!
Sharp finite-population moment bounds for a normalized two-component
proxy. The constraints are on observable moments, not the entire observed law.
The lower certificate specializes the Chebyshev–Cantelli bound in Pinelis
(2010, arXiv:1011.6065). No assumption that the real data meet this model.
-/
noncomputable section
namespace CardiacResearch.Mech

def joint (d : Share) : ℝ := d.x * (1-d.x)
def both (d : Share) : ℝ := if 0 < d.x ∧ d.x < 1 then 1 else 0
def feasible (m g : ℝ) : Prop := 0 ≤ m ∧ m ≤ 1 ∧ 0 ≤ g ∧ g ≤ m*(1-m)
def lower (t g : ℝ) : ℝ := if 2*g ≤ t then 4*g else t^2/(t-g)
def upper (g : ℝ) : ℝ := if g = 0 then 0 else 1

/-- B7 feasible moment cone, including the zero variance face. -/
theorem valid_moments (p : Lottery Share) : feasible (E p Share.x) (E p joint) := by
  have h0 := e_mono p (f := fun _ => 0) (g := Share.x) Share.lo
  have h1 := e_mono p (f := Share.x) (g := fun _ => 1) Share.hi
  have h2 := e_mono p (f := fun _ => 0) (g := joint)
    (fun d => mul_nonneg d.lo (sub_nonneg.mpr d.hi))
  rw [e_const] at h0 h1 h2
  refine ⟨h0,h1,h2,?_⟩
  let m := E p Share.x
  have h3 := e_mono p (f := joint)
    (g := fun d => (1-2*m)*d.x + 1*m^2)
    (fun d => by unfold joint; nlinarith [sq_nonneg (d.x-m)])
  rw [e_lin p (1-2*m) 1 Share.x (fun _ => m^2), e_const] at h3
  unfold m at h3
  linarith

/-- Dual polynomial certificate on the whole closed unit interval. -/
theorem dual_quadratic (d : Share) {a : ℝ} (ha : a ≤ 1/2) :
    (2*a - 1)*d.x + 1*joint d ≤ a^2*both d := by
  unfold both joint
  split
  · nlinarith [sq_nonneg (a-d.x)]
  · rename_i h
    rcases eq_or_lt_of_le d.lo with e|e
    · rw [← e]; simp
    · have h1 := le_antisymm d.hi (le_of_not_gt fun t => h ⟨e,t⟩)
      rw [h1]; linarith

theorem dual_moment (p : Lottery Share) {a : ℝ} (ha : a ≤ 1/2) :
    (2*a-1)*E p Share.x + E p joint ≤ a^2*E p both := by
  have z := e_mono p (f := fun d => (2*a - 1)*d.x + 1*joint d)
    (g := fun d => a^2*both d + 0*joint d) (fun d => by simpa using dual_quadratic d ha)
  rw [e_lin p _ _ Share.x joint, e_lin p _ _ both joint] at z
  simpa using z

/-- A lower constraint on g suffices, even if the exact second moment is unknown. -/
theorem one_side_bound (p : Lottery Share) {g : ℝ} (hg : g ≤ E p joint) :
    lower (E p Share.x) g ≤ E p both := by
  unfold lower
  split
  · linarith [dual_moment p (a := 1/2) le_rfl]
  · rename_i h
    obtain ⟨hm, _, _, hmax⟩ := valid_moments p
    have hm' : 0 < E p Share.x := by nlinarith
    have hden : 0 < E p Share.x - g := by nlinarith [sq_pos_of_pos hm']
    have ha : (E p Share.x - g)/E p Share.x ≤ 1/2 := by
      rw [div_le_iff₀ hm']; linarith
    have z := dual_moment p ha
    have z' : (2*((E p Share.x - g)/E p Share.x)-1)*E p Share.x + g ≤
        ((E p Share.x - g)/E p Share.x)^2*E p both := by linarith
    have hmul := (mul_le_mul_iff_right₀ (sq_pos_of_pos hm')).mpr z'
    field_simp at hmul
    rw [div_le_iff₀ hden]
    apply (mul_le_mul_iff_right₀ hden).mp
    linarith only [hmul]

def flip (d : Share) : Share :=
  ⟨1-d.x, sub_nonneg.mpr d.hi, by linarith [d.lo]⟩

def flipped : Lottery Share → Lottery Share
| .point d => .point (flip d)
| .mix w p q => .mix w (flipped p) (flipped q)

theorem swap_moments (p : Lottery Share) :
    E (flipped p) Share.x = 1 - E p Share.x ∧
    E (flipped p) joint = E p joint ∧ E (flipped p) both = E p both := by
  induction p with
  | point d =>
    simp only [flipped,E,flip,joint,both,sub_sub_cancel]
    have h : (0 < 1-d.x ∧ 1-d.x < 1) ↔ (0 < d.x ∧ d.x < 1) := by
      constructor <;> rintro ⟨u,v⟩ <;> constructor <;> linarith
    exact ⟨trivial, by ring, by simp only [h]⟩
  | mix w _ _ a b =>
    simp only [flipped,E,a.1,a.2.1,a.2.2,b.1,b.2.1,b.2.2]
    exact ⟨by ring,trivial,trivial⟩

theorem lower_bound (p : Lottery Share) {g : ℝ} (hg : g ≤ E p joint) :
    lower (min (E p Share.x) (1-E p Share.x)) g ≤ E p both := by
  rcases le_total (E p Share.x) (1-E p Share.x) with h|h
  · rw [min_eq_left h]; exact one_side_bound p hg
  · rw [min_eq_right h]
    obtain ⟨h1,h2,h3⟩ := swap_moments p
    rw [← h1, ← h3]
    exact one_side_bound _ (hg.trans_eq h2.symm)

theorem zero_joint (p : Lottery Share) (h : E p joint = 0) : E p both = 0 := by
  induction p with
  | point d =>
    simp only [E, joint, mul_eq_zero] at h
    rcases h with e|e
    · simp [E,both,e]
    · have h1 : d.x = 1 := by linarith
      simp [E,both,h1]
  | mix w p q a b =>
    rw [E] at h ⊢
    have ha := mul_nonneg w.lo (valid_moments p).2.2.1
    have hb := mul_nonneg (sub_nonneg.mpr w.hi) (valid_moments q).2.2.1
    have hl : w.x * E p both = 0 := by
      rcases mul_eq_zero.mp (show w.x * E p joint = 0 by linarith) with e|e
      · rw [e, zero_mul]
      · rw [a e, mul_zero]
    have hr : (1-w.x) * E q both = 0 := by
      rcases mul_eq_zero.mp (show (1-w.x) * E q joint = 0 by linarith) with e|e
      · rw [e, zero_mul]
      · rw [b e, mul_zero]
    rw [hl,hr,add_zero]

theorem upper_bound (p : Lottery Share) : E p both ≤ upper (E p joint) := by
  unfold upper
  split
  · rename_i h; exact (zero_joint p h).le
  · rw [← e_const p 1]
    exact e_mono p (fun d => by unfold both; split <;> norm_num)

def realizes (m g c : ℝ) : Prop :=
  ∃ p : Lottery Share, E p Share.x = m ∧ E p joint = g ∧ E p both = c

theorem balanced_witness {m g : ℝ} (h : feasible m g) (ht : m ≤ 1-m)
    (hmid : 2*g ≤ m) : realizes m g (4*g) := by
  have hw : 4*g ≤ 1 := by linarith
  let w : Share := ⟨4*g,by linarith [h.2.2.1],hw⟩
  by_cases he : 4*g = 1
  · exact ⟨.point halfS, by simp only [E,halfS]; linarith,
      by simp only [E,joint,halfS]; linarith, by norm_num [E,both,halfS,he]⟩
  have hd : 0 < 1-4*g := sub_pos.mpr (lt_of_le_of_ne hw he)
  let z : Share := ⟨(m-2*g)/(1-4*g), div_nonneg (by linarith) hd.le,
    by rw [div_le_iff₀ hd]; linarith⟩
  refine ⟨.mix w (.point halfS) (.mix z (.point oneS) (.point zeroS)),?_,?_,?_⟩
  · simp only [E,w,halfS,z,oneS,zeroS]
    field_simp
    ring
  · norm_num [E,w,halfS,z,oneS,zeroS,joint]; ring
  · norm_num [E,w,halfS,z,oneS,zeroS,both]

theorem tilted_witness {m g : ℝ} (h : feasible m g) (ht : m < 2*g) :
    realizes m g (m^2/(m-g)) := by
  obtain ⟨hm,_,hg,hmg⟩ := h
  have hp : 0 < m := by nlinarith
  have hd : 0 < m-g := by nlinarith [sq_pos_of_pos hp]
  have ha : (m-g)/m < 1 := by rw [div_lt_iff₀ hp]; linarith
  have ha' := div_pos hd hp
  let a : Share := ⟨(m-g)/m,ha'.le,ha.le⟩
  let w : Share := ⟨m^2/(m-g),div_nonneg (sq_nonneg _) hd.le,
    by rw [div_le_iff₀ hd]; linarith⟩
  refine ⟨.mix w (.point a) (.point zeroS),?_,?_,?_⟩
  · simp only [E,w,a,zeroS,mul_zero,add_zero]
    field_simp
  · simp only [E,w,a,zeroS,joint,zero_mul,mul_zero,add_zero]
    field_simp
    ring
  · simp [E,both,a,w,zeroS,ha,ha']

theorem lower_attained {m g : ℝ} (h : feasible m g) :
    realizes m g (lower (min m (1-m)) g) := by
  have small : ∀ t : ℝ, feasible t g → t ≤ 1-t → realizes t g (lower t g) := by
    intro t ht hs
    unfold lower
    split
    · exact balanced_witness ht hs ‹_›
    · exact tilted_witness ht (by linarith)
  rcases le_total m (1-m) with hs|hs
  · rw [min_eq_left hs]; exact small m h hs
  · rw [min_eq_right hs]
    have hf : feasible (1-m) g := by
      obtain ⟨a,b,c,d⟩ := h; exact ⟨by linarith,by linarith,c,by linarith⟩
    obtain ⟨p,h1,h2,h3⟩ := small _ hf (by linarith)
    obtain ⟨u,v,z⟩ := swap_moments p
    exact ⟨flipped p,by linarith,v.trans h2,z.trans h3⟩

theorem upper_attained {m g : ℝ} (h : feasible m g) : realizes m g (upper g) := by
  obtain ⟨hm,hm',hg,hmg⟩ := h
  unfold upper
  split
  · rename_i e; subst g
    refine ⟨.mix ⟨m,hm,hm'⟩ (.point oneS) (.point zeroS),?_,?_,?_⟩ <;>
      norm_num [E,oneS,zeroS,joint,both]
  · rename_i e
    have hg' := lt_of_le_of_ne hg (Ne.symm e)
    have hmp : 0 < m := by nlinarith
    have hm1 : m < 1 := by nlinarith
    let a := g / (2*(1-m))
    have ha0 : 0 < a := div_pos hg' (by linarith)
    have hag : 2*a*(1-m) = g := by
      unfold a
      have hh : 0 < 1-m := by linarith
      field_simp
    have ham : a < m := by
      apply lt_of_mul_lt_mul_right _ (by linarith : 0 ≤ 1-m)
      linarith
    have ha1 : a < 1 := ham.trans hm1
    let b := (m-g-a*m)/(m-a)
    have hma : 0 < m-a := by linarith
    have hmb : m ≤ b := by unfold b; rw [le_div_iff₀ hma]; linarith
    have hb0 := hmp.trans_le hmb
    have hb1 : b < 1 := by unfold b; rw [div_lt_iff₀ hma]; linarith
    have hbg : b*(m-a) = m-g-a*m := div_mul_cancel₀ _ hma.ne'
    have hba : 0 < b-a := by linarith
    let w : Share := ⟨(b-m)/(b-a),div_nonneg (by linarith) hba.le,
      by rw [div_le_iff₀ hba]; linarith⟩
    let x : Share := ⟨a,ha0.le,ha1.le⟩
    let y : Share := ⟨b,hb0.le,hb1.le⟩
    refine ⟨.mix w (.point x) (.point y),?_,?_,?_⟩
    · simp only [E,w,x,y]
      field_simp
      ring
    · simp only [E,w,x,y,joint]
      field_simp
      linarith only [congrArg (fun z : ℝ => z*(b-a)) hbg]
    · simp [E,both,x,y,ha0,ha1,hb0,hb1]

theorem between_realized {m g l u c : ℝ} (hl : realizes m g l) (hu : realizes m g u)
    (hc : l ≤ c ∧ c ≤ u) : realizes m g c := by
  rcases eq_or_lt_of_le hc.1 with h|h
  · rw [← h]; exact hl
  obtain ⟨p,hp1,hp2,hp3⟩ := hl
  obtain ⟨q,hq1,hq2,hq3⟩ := hu
  have hd : 0 < u-l := by linarith [hc.2]
  let w : Share := ⟨(u-c)/(u-l),div_nonneg (sub_nonneg.mpr hc.2) hd.le,
    by rw [div_le_iff₀ hd]; linarith⟩
  refine ⟨.mix w p q,?_,?_,?_⟩
  · rw [E,hp1,hq1]; ring
  · rw [E,hp2,hq2]; ring
  · rw [E,hp3,hq3]
    unfold w
    dsimp
    field_simp
    ring

/-- B7 exact identified set from the two moments. The only possible
mass is zero at g=0. With g>0 even a fully coupled population is possible. -/
theorem sharp_moments (m g c : ℝ) :
    realizes m g c ↔ feasible m g ∧ lower (min m (1-m)) g ≤ c ∧ c ≤ upper g := by
  constructor
  · rintro ⟨p,rfl,rfl,rfl⟩
    exact ⟨valid_moments p,lower_bound p le_rfl,upper_bound p⟩
  · rintro ⟨h,hl,hu⟩
    exact between_realized (lower_attained h) (upper_attained h) ⟨hl,hu⟩

/-- Conditional finite error laws, possibly different for each latent share.
The readings themselves are real-valued, not constrained to [0,1]. -/
abbrev Errors := Share → Lottery (ℝ × ℝ)
def cross (e : ℝ × ℝ) : ℝ := e.1*e.2
def calibrated (K : Errors) (ρ : ℝ) : Prop :=
  ∀ d, E (K d) Prod.fst = 0 ∧ E (K d) Prod.snd = 0 ∧ |E (K d) cross| ≤ ρ
def firstRead (K : Errors) (d : Share) : ℝ := E (K d) (fun e => d.x+e.1)
def crossRead (K : Errors) (d : Share) : ℝ :=
  E (K d) (fun e => (d.x+e.1)*(1-(d.x+e.2)))

theorem repeated_identity {K : Errors} {ρ : ℝ} (h : calibrated K ρ) (p : Lottery Share) :
    E p (firstRead K) = E p Share.x ∧
    E p (crossRead K) = E p joint - E p (fun d => E (K d) cross) ∧
    |E p (fun d => E (K d) cross)| ≤ ρ := by
  have a : firstRead K = Share.x := by
    funext d
    unfold firstRead
    rw [e_add (K d) (fun _ => d.x) Prod.fst,e_const,(h d).1,add_zero]
  have b : crossRead K = fun d => joint d - E (K d) cross := by
    funext d
    have hc : (fun e : ℝ × ℝ => (d.x+e.1)*(1-(d.x+e.2))) =
        (fun e => (joint d + ((1-d.x)*e.1 + (-d.x)*e.2)) - cross e) := by
      funext e; unfold joint cross; ring
    unfold crossRead
    rw [hc,e_sub,e_add,e_const,e_lin (K d) _ _ Prod.fst Prod.snd,(h d).1,(h d).2.1]
    ring
  rw [a,b,e_sub]
  have lo := e_mono p (f := fun _ => -ρ) (g := fun d => E (K d) cross)
    (fun d => (abs_le.mp (h d).2.2).1)
  have hi := e_mono p (f := fun d => E (K d) cross) (g := fun _ => ρ)
    (fun d => (abs_le.mp (h d).2.2).2)
  rw [e_const] at lo hi
  exact ⟨rfl,rfl, abs_le.mpr ⟨lo,hi⟩⟩

def sharedError (κ : ℝ) : Errors :=
  fun _ => .mix halfS (.point (1,κ)) (.point (-1,-κ))

theorem shared_calibrated {κ ρ : ℝ} (h : |κ| ≤ ρ) :
    calibrated (sharedError κ) ρ ∧ ∀ d, E (sharedError κ d) cross = κ := by
  have hc : ∀ d, E (sharedError κ d) cross = κ := by
    intro d; simp only [sharedError,E,halfS,cross]; ring
  refine ⟨fun d => ⟨?_,?_,by rw [hc]; exact h⟩,hc⟩ <;>
    simp only [sharedError,E,halfS] <;> ring

def observed (m s c ρ : ℝ) : Prop :=
  ∃ (p : Lottery Share) (K : Errors), calibrated K ρ ∧ E p (firstRead K) = m ∧
    E p (crossRead K) = s ∧ E p both = c

/-- B7 attenuation/sensitivity extension. An exact projection over the possible
true joint moments. Conditional error covariance need not be constant. -/
theorem sharp_repeats (m s c ρ : ℝ) :
    observed m s c ρ ↔ ∃ g, |g-s| ≤ ρ ∧ feasible m g ∧
      lower (min m (1-m)) g ≤ c ∧ c ≤ upper g := by
  constructor
  · rintro ⟨p,K,h,h1,h2,h3⟩
    obtain ⟨u,v,z⟩ := repeated_identity h p
    have e : E p joint - s = E p (fun d => E (K d) cross) := by linarith
    refine ⟨E p joint,by rw [e]; exact z,?_⟩
    exact (sharp_moments _ _ _).mp ⟨p,u.symm.trans h1,rfl,h3⟩
  · rintro ⟨g,hg,h⟩
    obtain ⟨p,h1,h2,h3⟩ := (sharp_moments _ _ _).mpr h
    obtain ⟨hc,he⟩ := shared_calibrated hg
    obtain ⟨u,v,_⟩ := repeated_identity hc p
    refine ⟨p,sharedError (g-s),hc,u.trans h1,?_,h3⟩
    simp only [v,h2,he,e_const]
    ring

/-- The worst-case lower bound can be computed without optimizing a grid. -/
theorem sharp_sensitivity {m s ρ : ℝ} (h : ∃ c, observed m s c ρ) :
    (∀ c, observed m s c ρ → lower (min m (1-m)) (max 0 (s-ρ)) ≤ c) ∧
    observed m s (lower (min m (1-m)) (max 0 (s-ρ))) ρ := by
  have aux : ∀ g, |g-s| ≤ ρ → feasible m g → max 0 (s-ρ) ≤ g := by
    intro g he hf
    exact max_le hf.2.2.1 (by linarith [(abs_le.mp he).1])
  constructor
  · intro c hc
    obtain ⟨g,he,hf⟩ := (sharp_repeats _ _ _ _).mp hc
    obtain ⟨p,u,v,z⟩ := (sharp_moments _ _ _).mpr hf
    have hb := lower_bound p (g := max 0 (s-ρ)) ((aux g he hf.1).trans_eq v.symm)
    rw [u,z] at hb; exact hb
  · obtain ⟨c,hc⟩ := h
    obtain ⟨g,he,hf,_⟩ := (sharp_repeats _ _ _ _).mp hc
    have hl := aux g he hf
    have hf' : feasible m (max 0 (s-ρ)) := ⟨hf.1,hf.2.1,le_max_left _ _,hl.trans hf.2.2.2⟩
    apply (sharp_repeats _ _ _ _).mpr
    exact ⟨_,abs_le.mpr ⟨by linarith [le_max_right (0:ℝ) (s-ρ)], by linarith [(abs_le.mp he).2]⟩,
      (sharp_moments _ _ _).mp (lower_attained hf')⟩

/-- Same exact observable means, opposite latent interpretations at the
sensitivity boundary. These are unitless worked examples, not human data. -/
theorem moment_certificate :
    observed (1/4) (3/16) 1 0 ∧ ¬ observed (1/4) (3/16) 0 0 ∧
    observed (1/4) (3/16) 0 (3/16) := by
  simp only [sharp_repeats]
  refine ⟨⟨3/16,?_⟩,?_,⟨0,?_⟩⟩
  · norm_num [feasible,lower,upper,min_def]
  · rintro ⟨g,h,_,hl,_⟩
    have hg : g = 3/16 := by linarith [(abs_le.mp h).1,(abs_le.mp h).2]
    rw [hg] at hl; norm_num [lower,min_def] at hl
  · norm_num [feasible,lower,upper,min_def]

/-- For feasible observations the entire sharp set is a single closed interval.
This includes the boundary where 0 and positive joint moments are both possible. -/
theorem repeat_interval {m s ρ : ℝ} (h : ∃ c, observed m s c ρ) (c : ℝ) :
    observed m s c ρ ↔ lower (min m (1-m)) (max 0 (s-ρ)) ≤ c ∧
      c ≤ upper (min (m*(1-m)) (s+ρ)) := by
  let l := max 0 (s-ρ)
  let u := min (m*(1-m)) (s+ρ)
  obtain ⟨c₀,h₀⟩ := h
  obtain ⟨g₀,hg₀,hf₀,_⟩ := (sharp_repeats _ _ _ _).mp h₀
  have lg : l ≤ g₀ := max_le hf₀.2.2.1 (by linarith [(abs_le.mp hg₀).1])
  have gu : g₀ ≤ u := le_min hf₀.2.2.2 (by linarith [(abs_le.mp hg₀).2])
  have hl : 0 ≤ l := le_max_left _ _
  have hlu := lg.trans gu
  have feasibleBetween : ∀ g, l ≤ g → g ≤ u → |g-s| ≤ ρ ∧ feasible m g := by
    intro g a b
    have h1 : s-ρ ≤ g := (le_max_right _ _).trans a
    have h2 : g ≤ s+ρ := b.trans (min_le_right _ _)
    exact ⟨abs_le.mpr ⟨by linarith, by linarith⟩,hf₀.1,hf₀.2.1,hl.trans a,
      b.trans (min_le_left _ _)⟩
  have ⟨hl1,hl2⟩ := feasibleBetween l le_rfl hlu
  have ⟨hu1,hu2⟩ := feasibleBetween u hlu le_rfl
  change _ ↔ lower (min m (1-m)) l ≤ c ∧ c ≤ upper u
  constructor
  · intro hc
    refine ⟨(sharp_sensitivity ⟨c₀,h₀⟩).1 c hc,?_⟩
    obtain ⟨g,he,hf,_,hhi⟩ := (sharp_repeats _ _ _ _).mp hc
    have hgu : g ≤ u := le_min hf.2.2.2 (by linarith [(abs_le.mp he).2])
    by_cases hz : u = 0
    · have hgz : g = u := by linarith [hf.2.2.1]
      rwa [hgz] at hhi
    · unfold upper at *
      split at hhi <;> simp only [ite_eq_right hz] <;> linarith
  · rintro ⟨a,b⟩
    apply (sharp_repeats _ _ _ _).mpr
    by_cases h0 : l = 0
    · by_cases hu : u = 0
      · exact ⟨l,hl1,hl2,a,by rwa [h0,← hu]⟩
      have hmin : 0 ≤ min m (1-m) := le_min hf₀.1 (sub_nonneg.mpr hf₀.2.1)
      have hc0 : 0 ≤ c := by simpa [lower,h0,hmin] using a
      have hc1 : c ≤ 1 := by simpa [upper,hu] using b
      let w : Share := ⟨c,hc0,hc1⟩
      obtain ⟨p,hp1,hp2,hp3⟩ := upper_attained hu2
      obtain ⟨q,hq1,hq2,hq3⟩ := upper_attained hl2
      have hcu := mul_le_mul_of_nonneg_right hc1 hu2.2.2.1
      refine ⟨c*u,(feasibleBetween _ (by rw [h0]; exact mul_nonneg hc0 hu2.2.2.1)
        (by linarith)).1,(sharp_moments _ _ _).mp ⟨.mix w p q,?_,?_,?_⟩⟩
      · rw [E,hp1,hq1]; ring
      · simp [E,w,hp2,hq2,h0]
      · simp [E,w,hp3,hq3,h0,upper,hu]
    · have hu : u ≠ 0 := by intro e; exact h0 (by linarith)
      exact ⟨l,hl1,hl2,a,by simpa [upper,h0,hu] using b⟩

/-- Explicit feasibility check and closed interval in one assertion. -/
theorem interval_repeats (m s c ρ : ℝ) :
    let l := max 0 (s-ρ)
    let u := min (m*(1-m)) (s+ρ)
    observed m s c ρ ↔ 0 ≤ m ∧ m ≤ 1 ∧ l ≤ u ∧
      lower (min m (1-m)) l ≤ c ∧ c ≤ upper u := by
  intro l u
  constructor
  · intro h
    obtain ⟨g,he,hf,_⟩ := (sharp_repeats _ _ _ _).mp h
    have hl : l ≤ g := max_le hf.2.2.1 (by linarith [(abs_le.mp he).1])
    have hu : g ≤ u := le_min hf.2.2.2 (by linarith [(abs_le.mp he).2])
    exact ⟨hf.1,hf.2.1,hl.trans hu,(repeat_interval ⟨c,h⟩ c).mp h⟩
  · rintro ⟨hm,h1,hle,hr⟩
    have hf : feasible m l := ⟨hm,h1,le_max_left _ _,hle.trans (min_le_left _ _)⟩
    have he : |l-s| ≤ ρ := abs_le.mpr ⟨by linarith [show s-ρ ≤ l from le_max_right _ _],
      by linarith [show u ≤ s+ρ from min_le_right _ _]⟩
    have h : ∃ t, observed m s t ρ := ⟨_,(sharp_repeats _ _ _ _).mpr
      ⟨l,he,(sharp_moments _ _ _).mp (lower_attained hf)⟩⟩
    exact (repeat_interval h c).mpr hr

end CardiacResearch.Mech
