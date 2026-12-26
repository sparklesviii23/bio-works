/-
Equilibrium probabilities for hairpins of all sizes (Full Turner 2004, dangles -d2, 37 °C).

* `hp_prob_ge`: for every `p ≥ 3` the word `Gᵖ A⁸ Cᵖ A` folds into its hairpin with probability at least `0.97 / 1.0006^(p-1)`; in particular at
  least 95 percent for `3 ≤ p ≤ 35` and at least 90 percent for `3 ≤ p ≤ 125`.
* `long_helix_limit`: for every `ε > 0` there is a length `p₀` such that every target with an outermost helix of at least `p₀` stacked pairs has
  `P(T | w) < ε` for every word `w`.
* `family_separation`: the family has the constant gap 370 for all `p ≥ 3`, and its probability tends to 0.  So a unique optimum with a large
  gap for all sizes does not give a large probability for all sizes, and no choice of the sequence can change this.
Author: Pomirleanu Vlad-Andrei
-/
import FullTurner.Ceiling
import FullTurner.InfiniteFamily
namespace FullTurner
open Turner (Base SS site dots stem size_dots size_stem)

/-! ## Long helices: an upper bound for all words -/

theorem openings_append (A S : SS) : (openings S).length ≤ (openings (A.append S)).length := by
  induction A with
  | nil => exact le_rfl
  | dot r ih => simpa [SS.append, openings] using ih
  | arc x r _ ihr => simp only [SS.append, openings, List.length_append, List.length_map]; omega

theorem openings_stem (x : SS) : ∀ m, m - 1 ≤ (openTop (stem m x)).length + (openings (stem m x)).length
  | 0 => by omega
  | 1 => by omega
  | m + 2 => by
    have ih := openings_stem x (m + 1)
    have h1 : (openTop (stem (m + 2) x)).length = 1 := rfl
    have h2 : (openings (stem (m + 2) x)).length = (openTop (stem (m + 1) x)).length + (openings (stem (m + 1) x)).length := by
      simp [stem, openings]
    omega

/-- A helix with `p` stacked pairs has at least `p - 2` pairs that are stacked on both sides. -/
theorem openings_helix (A B x : SS) (p : Nat) : p - 2 ≤ (openings (A.append ((stem p x).append B))).length := by
  refine le_trans ?_ (openings_append A _)
  cases p with
  | zero => omega
  | succ m =>
    have h := openings_stem x m
    simp only [stem, SS.append, openings, List.length_append, List.length_map]
    omega

/-- **Every word loses long helices.**  If the target has an outermost helix of `p` stacked pairs, whatever stands around it and inside it, then
`P(T | w) ≤ 1 / (1 + (p - 2) e^(-720/RT))` for every word `w`. -/
theorem prob_le_helix (A B x : SS) (p : Nat) {w : List Base} (hT : Compat w (A.append ((stem p x).append B))) :
    P (A.append ((stem p x).append B)) w ≤ 1 / (1 + ((p - 2 : Nat) : ℝ) * boltz 720) := by
  refine le_trans (prob_le_openings true w hT) ?_
  have h : ((p - 2 : Nat) : ℝ) ≤ (openings (A.append ((stem p x).append B))).length := by exact_mod_cast openings_helix A B x p
  have hb := boltz_pos 720
  exact one_div_le_one_div_of_le (by positivity) (by gcongr)

theorem boltz_le_of {e : Int} {a b : Nat} (hb : 0 < b) (h : wUB e * b ≤ a * unit) : boltz e ≤ (a : ℝ) / b := by
  have hb' : (0 : ℝ) < b := by exact_mod_cast hb
  have h' : (wUB e : ℝ) * b ≤ a * unit := by exact_mod_cast h
  rw [le_div_iff₀ hb']
  refine le_of_mul_le_mul_right ?_ unit_pos
  have := mul_le_mul_of_nonneg_right (wUB_spec e) hb'.le
  linarith

theorem boltz_ge_of {e : Int} {a b : Nat} (hb : 0 < b) (h : a * unit ≤ wLB e * b) : (a : ℝ) / b ≤ boltz e := by
  have hb' : (0 : ℝ) < b := by exact_mod_cast hb
  have h' : (a : ℝ) * unit ≤ wLB e * b := by exact_mod_cast h
  rw [div_le_iff₀ hb']
  refine le_of_mul_le_mul_right ?_ unit_pos
  have := mul_le_mul_of_nonneg_right (wLB_spec e) hb'.le
  linarith

/-- One open pair inside a helix has at least the relative weight `1 / 118449`, for all letters. -/
theorem boltz_720 : 1 / 118449 ≤ boltz 720 := by
  have := boltz_ge_of (e := 720) (a := 1) (b := 118449) (by norm_num) (by decide +kernel)
  exact_mod_cast this

/-- With more than 118451 stacked pairs the probability is below one half for every word. -/
theorem long_helix_half (A B x : SS) {p : Nat} (hp : 118451 < p) {w : List Base} (hT : Compat w (A.append ((stem p x).append B))) :
    P (A.append ((stem p x).append B)) w < 1 / 2 := by
  refine lt_of_le_of_lt (prob_le_helix A B x p hT) ?_
  have h1 : (118450 : ℝ) ≤ ((p - 2 : Nat) : ℝ) := by exact_mod_cast (by omega : 118450 ≤ p - 2)
  have h2 := boltz_720
  have h3 : (118450 : ℝ) * (1 / 118449) ≤ ((p - 2 : Nat) : ℝ) * boltz 720 := mul_le_mul h1 h2 (by norm_num) (by positivity)
  refine one_div_lt_one_div_of_lt (by norm_num) ?_
  have : (1 : ℝ) < 118450 * (1 / 118449) := by norm_num
  linarith

/-- **Long helices vanish in equilibrium**, uniformly in the sequence and in the rest of the target. -/
theorem long_helix_limit {ε : ℝ} (hε : 0 < ε) : ∃ p₀, ∀ p, p₀ ≤ p → ∀ (A B x : SS) (w : List Base),
    Compat w (A.append ((stem p x).append B)) → P (A.append ((stem p x).append B)) w < ε := by
  obtain ⟨k, hk⟩ := exists_nat_gt (118449 / ε)
  refine ⟨k + 2, fun p hp A B x w hT => lt_of_le_of_lt (prob_le_helix A B x p hT) ?_⟩
  have h1 : (k : ℝ) ≤ ((p - 2 : Nat) : ℝ) := by exact_mod_cast (by omega : k ≤ p - 2)
  have h3 : (k : ℝ) * (1 / 118449) ≤ ((p - 2 : Nat) : ℝ) * boltz 720 := mul_le_mul h1 boltz_720 (by norm_num) (by positivity)
  have h4 : 1 / ε < (k : ℝ) * (1 / 118449) := by
    rw [div_lt_iff₀ hε] at hk
    rw [div_lt_iff₀ hε]
    linarith
  have h5 : 0 < 1 / ε := by positivity
  rw [div_lt_iff₀ (by linarith)]
  have h6 : 1 = ε * (1 / ε) := by field_simp
  have h7 : ε * (1 / ε) < ε * (1 + ((p - 2 : Nat) : ℝ) * boltz 720) := mul_lt_mul_of_pos_left (by linarith) hε
  linarith

/-! ## Finite geometric sums -/

theorem sumR_add (f g : Nat → ℝ) : ∀ c s, sumR (fun k => f k + g k) c s = sumR f c s + sumR g c s
  | 0, _ => by simp [sumR]
  | c + 1, s => by simp only [sumR, sumR_add f g c (s + 1)]; ring

theorem sumR_one {D : ℝ} (hD : 0 ≤ D) (k0 : Nat) : ∀ c s, sumR (fun k => if k = k0 then D else 0) c s ≤ if s ≤ k0 then D else 0
  | 0, s => by simp only [sumR]; split <;> simp [hD]
  | c + 1, s => by
    have ih := sumR_one hD k0 c (s + 1)
    simp only [sumR]
    by_cases h1 : s = k0
    · rw [ite_eq_left h1, ite_eq_left (by omega)]; rw [ite_eq_right (by omega)] at ih; linarith
    · rw [ite_eq_right h1]
      by_cases h2 : s ≤ k0
      · rw [ite_eq_left h2]; rw [ite_eq_left (by omega)] at ih; linarith
      · rw [ite_eq_right h2]; rw [ite_eq_right (by omega)] at ih; linarith

theorem sumR_single {D : ℝ} (hD : 0 ≤ D) (k0 c s : Nat) : sumR (fun k => if k = k0 then D else 0) c s ≤ D :=
  (sumR_one hD k0 c s).trans (by split <;> simp [hD])

/-- Ascending geometric sum from `k0` on. -/
theorem geo_up {r : ℝ} (h0 : 0 ≤ r) (h1 : r < 1) (k0 : Nat) : ∀ c s,
    sumR (fun k => if k0 ≤ k then r ^ (k - k0) else 0) c s ≤ r ^ (s - k0) / (1 - r)
  | 0, s => by simp only [sumR]; have : 0 < 1 - r := by linarith
               positivity
  | c + 1, s => by
    have hr : 0 < 1 - r := by linarith
    have ih := geo_up h0 h1 k0 c (s + 1)
    simp only [sumR]
    split
    · rename_i h
      rw [show s + 1 - k0 = (s - k0) + 1 by omega] at ih
      refine le_trans (add_le_add le_rfl ih) (le_of_eq ?_)
      rw [pow_succ]; field_simp; ring
    · rename_i h
      rw [show s + 1 - k0 = s - k0 by omega] at ih
      linarith

/-- Descending geometric sum up to `M`. -/
theorem geo_down {r : ℝ} (h0 : 0 ≤ r) (h1 : r < 1) (M : Nat) : ∀ c s,
    sumR (fun k => if k ≤ M then r ^ (M - k) else 0) c s ≤ if s ≤ M then (1 - r ^ (M + 1 - s)) / (1 - r) else 0
  | 0, s => by
    have hr : 0 < 1 - r := by linarith
    simp only [sumR]
    split
    · have := pow_le_one₀ h0 h1.le (n := M + 1 - s); exact div_nonneg (by linarith) hr.le
    · exact le_rfl
  | c + 1, s => by
    have hr : 0 < 1 - r := by linarith
    have ih := geo_down h0 h1 M c (s + 1)
    simp only [sumR]
    by_cases h : s ≤ M
    · rw [ite_eq_left h, ite_eq_left h]
      by_cases h2 : s + 1 ≤ M
      · rw [ite_eq_left h2] at ih
        refine le_trans (add_le_add le_rfl ih) (le_of_eq ?_)
        rw [show M + 1 - (s + 1) = M - s by omega, show M + 1 - s = (M - s) + 1 by omega, pow_succ]; field_simp; ring
      · rw [ite_eq_right h2] at ih
        obtain rfl : s = M := by omega
        refine le_trans (add_le_add le_rfl ih) (le_of_eq ?_)
        simp only [Nat.sub_self, pow_zero, add_zero, show s + 1 - s = 1 by omega, pow_one]; field_simp
    · rw [ite_eq_right h, ite_eq_right h]; rw [ite_eq_right (by omega)] at ih; linarith

theorem geo_down' {r : ℝ} (h0 : 0 ≤ r) (h1 : r < 1) (M c s : Nat) :
    sumR (fun k => if k ≤ M then r ^ (M - k) else 0) c s ≤ 1 / (1 - r) := by
  have hr : 0 < 1 - r := by linarith
  refine (geo_down h0 h1 M c s).trans ?_
  split
  · exact div_le_div_of_nonneg_right (by have := pow_nonneg h0 (M + 1 - s); linarith) hr.le
  · positivity

theorem geo_up' {r : ℝ} (h0 : 0 ≤ r) (h1 : r < 1) (k0 c s : Nat) :
    sumR (fun k => if k0 ≤ k then r ^ (k - k0) else 0) c s ≤ 1 / (1 - r) := by
  have hr : 0 < 1 - r := by linarith
  exact (geo_up h0 h1 k0 c s).trans (div_le_div_of_nonneg_right (pow_le_one₀ h0 h1.le) hr.le)

/-! ## Partition functions of words with at most one pair per interval -/

/-- Energy of the exterior loop as a sum over the outermost pairs. -/
theorem forestE_tops {L : Loops} {c : Ctx} (hu : c.u = 0) (S : SS) : ∀ i, L.forestE c i S =
    ((S.tops i).map fun q => c.br q.1 (q.1 + q.2.size + 1) + L.arcE q.1 q.2).sum := by
  induction S with
  | nil => intro i; rfl
  | dot r ih => intro i; simp only [Loops.forestE, SS.tops, hu, ih (i + 1), zero_add]
  | arc x r _ ihr => intro i; simp only [Loops.forestE, SS.tops, List.map_cons, List.sum_cons, ihr]

theorem partition_one {L : Loops} (h1 : ∀ S i, L.ok i S = true → (S.tops i).length ≤ 1) (n : Nat) : L.partition n = 1 +
    sumR (fun k => sumR (fun l => if L.pair k l = true then boltz (L.ext k l) * L.arcZ k (l - (k + 1)) else 0) (n - (k + 1)) (k + 1)) n 0 := by
  have hu : L.extCtx.u = 0 := rfl
  have hs := sumSS_single (fun k y => if L.pair k (k + y.size + 1) = true then boltz (L.ext k (k + y.size + 1)) * L.arcW k y else 0) n 0
  have h2 : sumR (fun k => sumR (fun l => if L.pair k l = true then boltz (L.ext k l) * L.arcZ k (l - (k + 1)) else 0) (n - (k + 1)) (k + 1)) n 0 =
      sumSS n fun x => single (fun k y => if L.pair k (k + y.size + 1) = true then boltz (L.ext k (k + y.size + 1)) * L.arcW k y else 0) (x.tops 0) := by
    rw [hs]
    refine sumR_congr fun k _ _ => ?_
    rw [Nat.zero_add]
    refine sumR_congr fun l hl _ => ?_
    have e : ∀ y : SS, y.size = l - (k + 1) → (if L.pair k (k + y.size + 1) = true then
        boltz (L.ext k (k + y.size + 1)) * L.arcW k y else 0) = (if L.pair k l = true then boltz (L.ext k l) else 0) * L.arcW k y := by
      intro y hy
      rw [show k + y.size + 1 = l by omega]
      split <;> simp
    rw [sumSS_congr e, sumSS_mul]
    unfold Loops.arcZ
    split <;> simp
  rw [Loops.partition_eq, h2]
  have h3 := sumSS_unpaired (1 : ℝ) n 0
  rw [← h3]
  unfold Loops.forestZ
  rw [← sumSS_add]
  refine sumSS_congr fun x _ => ?_
  have hok := L.ok_eq_all x 0
  match ht : x.tops 0 with
  | [] =>
    have h : L.ok 0 x = true := hok.2 (by simp [ht])
    simp [Loops.forestW, h, single, forestE_tops hu, ht]
  | [(k, y)] =>
    rw [ht] at hok
    simp only [List.mem_singleton, forall_eq] at hok
    simp only [Loops.forestW, single, Nat.zero_le, and_true, reduceCtorEq, ite_false, zero_add, forestE_tops hu, ht, List.map_cons, List.map_nil,
      List.sum_cons, List.sum_nil, add_zero, boltz_add, Loops.arcW]
    by_cases hp : L.pair k (k + y.size + 1) = true
    · by_cases hy : L.ok (k + 1) y = true
      · simp only [hok.2 ⟨hp, hy⟩, hp, hy, ite_true]; rfl
      · rw [ite_eq_right fun h => hy (hok.1 h).2, ite_eq_left hp, ite_eq_right hy, mul_zero]
    · rw [ite_eq_right hp, ite_eq_right fun h => hp (hok.1 h).1]
  | a :: b :: t =>
    have hn : ¬ L.ok 0 x = true := fun h => by have := h1 x 0 h; rw [ht] at this; simp at this
    simp [Loops.forestW, hn, single]

theorem arcZ_one {L : Loops} (h1 : ∀ S i, L.ok i S = true → (S.tops i).length ≤ 1) (i s : Nat) : L.arcZ i s = boltz (L.hairpin i (i + s + 1)) +
    sumR (fun k => sumR (fun l => if L.pair k l = true then
      boltz (L.interior i (i + s + 1) k l) * L.arcZ k (l - (k + 1)) else 0) (i + s + 1 - (k + 1)) (k + 1)) s (i + 1) := by
  rw [Loops.arcZ_eq]
  have : L.forestZ L.mlCtx 2 (i + 1) s = 0 := by
    unfold Loops.forestZ
    rw [sumSS_congr (G := fun _ => (0 : ℝ) * 0) fun S _ => ?_, sumSS_mul, zero_mul]
    unfold Loops.forestW
    rw [ite_eq_right fun h => by have := h1 S (i + 1) h.1; omega, mul_zero]
  rw [this, mul_zero, add_zero]

/-! ## The majorant -/

/-- Weight of a stack, increased by the factor 1.0006. -/
noncomputable def lam : ℝ := boltz (-330) * (1 + 3 / 5000)

theorem sigma_ge : 2115 / 10 ≤ boltz (-330) := by
  have := boltz_ge_of (e := -330) (a := 2115) (b := 10) (by norm_num) (by decide +kernel)
  exact_mod_cast this

theorem lam_ge : 2115 / 10 ≤ lam := by
  unfold lam; have := sigma_ge; nlinarith

theorem lam_pos : 0 < lam := lt_of_lt_of_le (by norm_num) lam_ge

/-- `Λ^min(a,b) · 5^|a-b|` -/
noncomputable def maj (a b : Nat) : ℝ := lam ^ min a b * 5 ^ ((a - b) + (b - a))

theorem maj_pos (a b : Nat) : 0 < maj a b := by have := lam_pos; unfold maj; positivity

theorem maj_comm (a b : Nat) : maj a b = maj b a := by unfold maj; rw [min_comm, add_comm]

theorem maj_succ (a b : Nat) : maj (a + 1) (b + 1) = lam * maj a b := by
  unfold maj
  rw [show min (a + 1) (b + 1) = min a b + 1 by omega, show (a + 1 - (b + 1)) + (b + 1 - (a + 1)) = (a - b) + (b - a) by omega, pow_succ]; ring

theorem one_le_maj (a b : Nat) : 1 ≤ maj a b := by
  have h1 : 1 ≤ lam ^ min a b := one_le_pow₀ (by have := lam_ge; linarith)
  have h2 : (1 : ℝ) ≤ 5 ^ ((a - b) + (b - a)) := one_le_pow₀ (by norm_num)
  unfold maj; nlinarith

/-- The majorant after removing `s` sites on one side and `t` on the other. -/
theorem maj_step {a b s t : Nat} (h : b + t ≤ a + s) : maj a b ≤ maj (a + s) (b + t) * ((5 / lam) ^ t * (1 / 5) ^ s) := by
  have hl := lam_pos
  have e : maj (a + s) (b + t) * ((5 / lam) ^ t * (1 / 5) ^ s) = maj (a + s) (b + t) * 5 ^ t / (lam ^ t * 5 ^ s) := by
    rw [div_pow, div_pow, one_pow]; field_simp
  rw [e, le_div_iff₀ (by positivity)]
  unfold maj
  rw [show min (a + s) (b + t) = b + t by omega, show b + t - (a + s) = 0 by omega, add_zero]
  rcases Nat.lt_or_ge a b with hab | hab
  · obtain ⟨r, rfl⟩ : ∃ r, b = a + r := ⟨b - a, by omega⟩
    obtain ⟨u, rfl⟩ : ∃ u, s = r + t + u := ⟨s - r - t, by omega⟩
    rw [show min a (a + r) = a by omega, show a - (a + r) + (a + r - a) = r by omega, show a + (r + t + u) - (a + r + t) = u by omega]
    have h25 : (5 : ℝ) ^ r * 5 ^ r ≤ lam ^ r := by
      rw [← mul_pow]; exact pow_le_pow_left₀ (by norm_num) (by have := lam_ge; linarith) r
    calc lam ^ a * 5 ^ r * (lam ^ t * 5 ^ (r + t + u)) = (lam ^ a * lam ^ t * 5 ^ t * 5 ^ u) * (5 ^ r * 5 ^ r) := by rw [pow_add, pow_add]; ring
      _ ≤ (lam ^ a * lam ^ t * 5 ^ t * 5 ^ u) * lam ^ r := mul_le_mul_of_nonneg_left h25 (by positivity)
      _ = lam ^ (a + r + t) * 5 ^ u * 5 ^ t := by rw [pow_add, pow_add]; ring
  · obtain ⟨r, rfl⟩ : ∃ r, a = b + r := ⟨a - b, by omega⟩
    obtain ⟨u, hu⟩ : ∃ u, r + s = t + u := ⟨r + s - t, by omega⟩
    rw [show min (b + r) b = b by omega, show b + r - b + (b - (b + r)) = r by omega, show b + r + s - (b + t) = u by omega]
    refine le_of_eq ?_
    calc lam ^ b * 5 ^ r * (lam ^ t * 5 ^ s) = lam ^ (b + t) * 5 ^ (r + s) := by rw [pow_add, pow_add]; ring
      _ = lam ^ (b + t) * 5 ^ u * 5 ^ t := by rw [hu, pow_add]; ring

/-! ## Upper bounds for the family -/

/-- Ratio of the geometric sums on the side that loses pairs. -/
noncomputable def ratio : ℝ := 5 / lam

theorem ratio_pos : 0 < ratio := div_pos (by norm_num) lam_pos

theorem ratio_le : ratio ≤ 5 / (2115 / 10) := div_le_div_of_nonneg_left (by norm_num) (by norm_num) lam_ge

theorem ratio_lt : ratio < 1 := lt_of_le_of_lt ratio_le (by norm_num)

/-- `∑ ratio^t (1/5)^s` over all `s`, `t`. -/
noncomputable def total2 : ℝ := 1 / (1 - ratio) * (1 / (1 - 1 / 5))

theorem total2_ge : 1 ≤ total2 := by
  unfold total2
  have h1 := ratio_lt
  have h2 := ratio_pos
  have h3 : 1 ≤ 1 / (1 - ratio) := by rw [le_div_iff₀ (by linarith)]; linarith
  have h4 : (1 : ℝ) ≤ 1 / (1 - 1 / 5) := by norm_num
  nlinarith

theorem boltz_50 : boltz 50 ≤ 4444 / 10000 := by
  have := boltz_le_of (e := 50) (a := 4444) (b := 10000) (by norm_num) (by decide +kernel)
  exact_mod_cast this

/-- All interior loops that are not stacks together weigh less than the increase from the stack weight to `lam`. -/
theorem interior_budget : boltz 50 * (total2 - 1) ≤ lam - boltz (-330) := by
  have h1 := ratio_le
  have h2 := ratio_lt
  have h3 : total2 ≤ 12803 / 10000 := by
    unfold total2
    have : 1 / (1 - ratio) ≤ 1 / (1 - 5 / (2115 / 10)) := one_div_le_one_div_of_le (by norm_num) (by linarith)
    calc 1 / (1 - ratio) * (1 / (1 - 1 / 5)) ≤ 1 / (1 - 5 / (2115 / 10)) * (1 / (1 - 1 / 5)) := mul_le_mul_of_nonneg_right this (by norm_num)
      _ ≤ 12803 / 10000 := by norm_num
  have h4 := total2_ge
  have h5 : boltz 50 * (total2 - 1) ≤ 4444 / 10000 * (12803 / 10000 - 1) :=
    mul_le_mul boltz_50 (by linarith) (by linarith) (by norm_num)
  have h6 := sigma_ge
  have h7 : lam - boltz (-330) = boltz (-330) * (3 / 5000) := by unfold lam; ring
  rw [h7]
  have h8 : (4444 / 10000 * (12803 / 10000 - 1) : ℝ) ≤ 2115 / 10 * (3 / 5000) := by norm_num
  linarith

theorem hairpin_budget : boltz 500 ≤ boltz 440 * ((boltz (-330) - 1) * (19 / 10000)) := by
  have h1 : boltz 500 = boltz 440 * boltz 60 := by rw [← boltz_add]; rfl
  have h2 : boltz 60 ≤ 378 / 1000 := by
    have := boltz_le_of (e := 60) (a := 378) (b := 1000) (by norm_num) (by decide +kernel)
    exact_mod_cast this
  have h3 := sigma_ge
  rw [h1]
  refine mul_le_mul_of_nonneg_left ?_ (boltz_nonneg _)
  nlinarith

section Family
variable {p : Nat}

theorem one_top : ∀ (S : SS) (i : Nat), (full (hpWord p)).ok i S = true → (S.tops i).length ≤ 1 := fun _ _ h => tops_hp h

/-- Sum over all pairs `(k, l)` of a product majorant, with an extra term for one pair. -/
theorem double_sum {M D u v : ℝ} (hM : 0 ≤ M) (hD : 0 ≤ D) (hu : 0 ≤ u) (hu1 : u < 1) (hv : 0 ≤ v) (hv1 : v < 1) {f : Nat → Nat → ℝ}
    {k0 l0 c s e : Nat} (h : ∀ k l, s ≤ k → k < s + c → k < l → l < e → f k l ≤
      M * ((if l ≤ l0 then u ^ (l0 - l) else 0) * (if k0 ≤ k then v ^ (k - k0) else 0)) + if k = k0 then (if l = l0 then D else 0) else 0) :
    sumR (fun k => sumR (f k) (e - (k + 1)) (k + 1)) c s ≤ M * (1 / (1 - u) * (1 / (1 - v))) + D := by
  have hu' : 0 < 1 - u := by linarith
  have hv' : 0 < 1 - v := by linarith
  have step : ∀ k, s ≤ k → k < s + c → sumR (f k) (e - (k + 1)) (k + 1) ≤
      M * (1 / (1 - u)) * (if k0 ≤ k then v ^ (k - k0) else 0) + if k = k0 then D else 0 := by
    intro k h1 h2
    have hg : 0 ≤ if k0 ≤ k then v ^ (k - k0) else 0 := by split <;> positivity
    refine (sumR_le fun l h3 h4 => h k l h1 h2 (by omega) (by omega)).trans ?_
    rw [sumR_add]
    refine add_le_add ?_ ?_
    · have e1 : ∀ l, M * ((if l ≤ l0 then u ^ (l0 - l) else 0) * (if k0 ≤ k then v ^ (k - k0) else 0)) =
          (M * (if k0 ≤ k then v ^ (k - k0) else 0)) * (if l ≤ l0 then u ^ (l0 - l) else 0) := fun l => by ring
      rw [sumR_congr fun l _ _ => e1 l, ← sumR_mul]
      have := geo_down' hu hu1 l0 (e - (k + 1)) (k + 1)
      calc M * (if k0 ≤ k then v ^ (k - k0) else 0) * sumR (fun l => if l ≤ l0 then u ^ (l0 - l) else 0) (e - (k + 1)) (k + 1)
          ≤ M * (if k0 ≤ k then v ^ (k - k0) else 0) * (1 / (1 - u)) := mul_le_mul_of_nonneg_left this (mul_nonneg hM hg)
        _ = _ := by ring
    · by_cases hk : k = k0
      · simp only [hk, ite_true]; exact sumR_single hD l0 _ _
      · simp only [hk, ite_false]
        rw [sumR_congr (g := fun _ => (0 : ℝ) * 0) fun _ _ _ => (mul_zero _).symm, ← sumR_mul, zero_mul]
  refine (sumR_le step).trans ?_
  rw [sumR_add]
  refine add_le_add ?_ (sumR_single hD k0 _ _)
  rw [← sumR_mul]
  calc M * (1 / (1 - u)) * sumR (fun k => if k0 ≤ k then v ^ (k - k0) else 0) c s
      ≤ M * (1 / (1 - u)) * (1 / (1 - v)) := mul_le_mul_of_nonneg_left (geo_up' hv hv1 k0 c s) (by positivity)
    _ = _ := by ring

/-- **Upper bound for every pair of the family.**  `a` and `b` are the numbers of G's and C's inside the pair. -/
theorem arcZ_hp_le : ∀ s i a b, i + a + 1 = p → i + s + 1 = p + 8 + b → b < p →
    (full (hpWord p)).arcZ i s ≤ boltz 440 * ((1 + 19 / 10000) * maj a b - 19 / 10000) := by
  intro s
  induction s using Nat.strong_induction_on with
  | _ s ih =>
    intro i a b ha hb hbp
    have hp : (full (hpWord p)).pair i (i + s + 1) = true := pair_hp.2 ⟨by omega, by omega, by omega⟩
    have hh := hairpin_ge hp ha hb
    have h440 := boltz_pos 440
    rw [arcZ_one one_top]
    rcases Nat.eq_zero_or_pos (min a b) with h0 | h0
    · -- no pair fits inside
      have hz : sumR (fun k => sumR (fun l => if (full (hpWord p)).pair k l = true then
          boltz ((full (hpWord p)).interior i (i + s + 1) k l) * (full (hpWord p)).arcZ k (l - (k + 1)) else 0) (i + s + 1 - (k + 1)) (k + 1)) s (i + 1) = 0 := by
        rw [sumR_congr (g := fun _ => (0 : ℝ) * 0), ← sumR_mul, zero_mul]
        intro k h1 h2
        rw [mul_zero, sumR_congr (g := fun _ => (0 : ℝ) * 0), ← sumR_mul, zero_mul]
        intro l h3 h4
        rw [ite_eq_right, mul_zero]
        intro hq
        have := pair_hp.1 hq
        omega
      rw [hz, add_zero]
      by_cases hab : a = 0 ∧ b = 0
      · rw [hh.1 hab.1 hab.2, hab.1, hab.2]
        simp [maj]
      · have h1 : 390 ≤ (full (hpWord p)).hairpin i (i + s + 1) := by
          rcases Nat.eq_zero_or_pos a with ha0 | ha0
          · have := hh.2.2.1 ha0 (by omega); omega
          · exact hh.2.1 ha0 (by omega)
        refine (boltz_le_iff.2 h1).trans ?_
        have h2 : boltz 390 = boltz 440 * boltz (-50) := by rw [← boltz_add]; rfl
        have h3 : boltz (-50) ≤ 23 / 10 := by
          have := boltz_le_of (e := -50) (a := 23) (b := 10) (by norm_num) (by decide +kernel)
          exact_mod_cast this
        have h4 : 5 ≤ maj a b := by
          unfold maj
          rw [h0, pow_zero, one_mul]
          calc (5 : ℝ) = 5 ^ 1 := (pow_one _).symm
            _ ≤ 5 ^ ((a - b) + (b - a)) := pow_le_pow_right₀ (by norm_num) (by omega)
        rw [h2]
        refine mul_le_mul_of_nonneg_left ?_ h440.le
        linarith
    · obtain ⟨a, rfl⟩ : ∃ a', a = a' + 1 := ⟨a - 1, by omega⟩
      obtain ⟨b, rfl⟩ : ∃ b', b = b' + 1 := ⟨b - 1, by omega⟩
      have hm := one_le_maj a b
      have hσ := sigma_ge
      have h50 := boltz_50
      have h50' := boltz_pos 50
      set M : ℝ := boltz 440 * ((1 + 19 / 10000) * maj a b) with hMdef
      have hMpos : 0 < M := by have := maj_pos a b; positivity
      set D : ℝ := boltz (-330) * (boltz 440 * ((1 + 19 / 10000) * maj a b - 19 / 10000)) - boltz 50 * M with hDdef
      have hD : 0 ≤ D := by
        have h1 : boltz 50 * ((1 + 19 / 10000) * maj a b) ≤ boltz (-330) * ((1 + 19 / 10000) * maj a b - 19 / 10000) := by nlinarith
        have h2 := mul_le_mul_of_nonneg_left h1 h440.le
        rw [hDdef, hMdef]; nlinarith
      -- one term of the double sum
      have term : ∀ k l, i + 1 ≤ k → k < i + 1 + s → k < l → l < i + s + 1 → ∀ u v : ℝ, 0 ≤ u → 0 ≤ v →
          (∀ a' b' s' t', a' + s' = a → b' + t' = b → maj a' b' ≤ maj a b * (u ^ t' * v ^ s')) →
          (if (full (hpWord p)).pair k l = true then boltz ((full (hpWord p)).interior i (i + s + 1) k l) * (full (hpWord p)).arcZ k (l - (k + 1)) else 0) ≤
          boltz 50 * M * ((if l ≤ i + s then u ^ (i + s - l) else 0) * (if i + 1 ≤ k then v ^ (k - (i + 1)) else 0)) +
            if k = i + 1 then (if l = i + s then D else 0) else 0 := by
        intro k l h1 h2 h3 h4 u v hu hv hstep
        rw [ite_eq_left (show l ≤ i + s by omega), ite_eq_left h1]
        have hnn : 0 ≤ if k = i + 1 then (if l = i + s then D else 0) else 0 := by split <;> [split <;> simp [hD]; simp]
        have hprod : 0 ≤ boltz 50 * M * (u ^ (i + s - l) * v ^ (k - (i + 1))) := by positivity
        split
        · rename_i hq
          obtain ⟨q1, q2, q3⟩ := pair_hp.1 hq
          obtain ⟨a', ha'⟩ : ∃ a', k + a' + 1 = p := ⟨p - 1 - k, by omega⟩
          obtain ⟨b', hb'⟩ : ∃ b', l = p + 8 + b' := ⟨l - (p + 8), by omega⟩
          have hz := ih (l - (k + 1)) (by omega) k a' b' ha' (by omega) (by omega)
          rw [interior_hp hp hq (by omega) (by omega)]
          by_cases hst : k = i + 1 ∧ l = i + s
          · obtain ⟨rfl, rfl⟩ := hst
            obtain rfl : a' = a := by omega
            obtain rfl : b' = b := by omega
            rw [show i + 1 - (i + 1) = 0 by omega, show i + s + 1 - (i + s + 1) = 0 by omega, famI_stack, ite_eq_left rfl, ite_eq_left rfl, Nat.sub_self]
            have := mul_le_mul_of_nonneg_left hz (boltz_nonneg (-330))
            rw [hDdef]; simp only [pow_zero, mul_one]; linarith
          · have hI : 50 ≤ famI (k - (i + 1)) (i + s + 1 - (l + 1)) := famI_ge (by omega)
            have h5 := hstep a' b' (k - (i + 1)) (i + s - l) (by omega) (by omega)
            have hz' : (full (hpWord p)).arcZ k (l - (k + 1)) ≤ M * (u ^ (i + s - l) * v ^ (k - (i + 1))) := by
              refine hz.trans ?_
              have h6 : (1 + 19 / 10000) * maj a' b' - 19 / 10000 ≤ (1 + 19 / 10000) * (maj a b * (u ^ (i + s - l) * v ^ (k - (i + 1)))) := by linarith
              refine (mul_le_mul_of_nonneg_left h6 h440.le).trans (le_of_eq ?_)
              rw [hMdef]; ring
            have h7 := mul_le_mul (boltz_le_iff.2 hI) hz' (Loops.arcZ_nonneg _ _) (boltz_nonneg 50)
            linarith
        · linarith
      have hsum : sumR (fun k => sumR (fun l => if (full (hpWord p)).pair k l = true then
          boltz ((full (hpWord p)).interior i (i + s + 1) k l) * (full (hpWord p)).arcZ k (l - (k + 1)) else 0) (i + s + 1 - (k + 1)) (k + 1)) s (i + 1) ≤
          boltz 50 * M * total2 + D := by
        rcases Nat.le_total b a with hab | hab
        · exact double_sum (M := boltz 50 * M) (u := ratio) (v := 1 / 5) (by positivity) hD ratio_pos.le ratio_lt (by norm_num) (by norm_num)
            fun k l h1 h2 h3 h4 => term k l h1 h2 h3 h4 ratio (1 / 5) ratio_pos.le (by norm_num) fun a' b' s' t' e1 e2 => by
              rw [← e1, ← e2]; exact maj_step (by omega)
        · have := double_sum (M := boltz 50 * M) (u := 1 / 5) (v := ratio) (by positivity) hD (by norm_num) (by norm_num) ratio_pos.le ratio_lt
            fun k l h1 h2 h3 h4 => term k l h1 h2 h3 h4 (1 / 5) ratio (by norm_num) ratio_pos.le fun a' b' s' t' e1 e2 => by
              rw [← e1, ← e2, maj_comm a' b', maj_comm (a' + s')]
              refine (maj_step (a := b') (b := a') (s := t') (t := s') (by omega)).trans (le_of_eq ?_)
              unfold ratio; ring
          refine this.trans (le_of_eq ?_)
          unfold total2; ring
      have hhp : boltz ((full (hpWord p)).hairpin i (i + s + 1)) ≤ boltz 500 := boltz_le_iff.2 (hh.2.2.2 (by omega) (by omega))
      refine (add_le_add (hhp.trans hairpin_budget) hsum).trans ?_
      rw [maj_succ]
      have hb := mul_le_mul_of_nonneg_left interior_budget hMpos.le
      rw [hDdef]
      have e1 : boltz 440 * ((1 + 19 / 10000) * (lam * maj a b) - 19 / 10000) = M * lam - boltz 440 * (19 / 10000) := by rw [hMdef]; ring
      rw [e1]
      have e2 : boltz (-330) * (boltz 440 * ((1 + 19 / 10000) * maj a b - 19 / 10000)) = M * boltz (-330) - boltz (-330) * boltz 440 * (19 / 10000) := by rw [hMdef]; ring
      rw [e2]
      nlinarith

theorem maj_diag (m : Nat) : maj m m = lam ^ m := by simp [maj]

/-- Upper bound for the weight of one outermost pair `(k, l)`, relative to `N = e^(-440/RT) · 1.0019 · Λ^(p-1)`. -/
theorem outer_term {k l : Nat} (hq : (full (hpWord p)).pair k l = true) :
    boltz ((full (hpWord p)).ext k l) * (full (hpWord p)).arcZ k (l - (k + 1)) ≤
    boltz 440 * (1 + 19 / 10000) * lam ^ (p - 1) * (if k = 0 then (if l = 2 * p + 7 then boltz (-170) else boltz (-80) * ratio ^ (2 * p + 7 - l))
      else if l = 2 * p + 7 then boltz (-140) * ratio ^ k else boltz (-100) * (ratio ^ (2 * p + 7 - l) * (1 / 5) ^ k)) := by
  obtain ⟨q1, q2, q3⟩ := pair_hp.1 hq
  obtain ⟨a, ha⟩ : ∃ a, k + a + 1 = p := ⟨p - 1 - k, by omega⟩
  obtain ⟨b, hb⟩ : ∃ b, l = p + 8 + b := ⟨l - (p + 8), by omega⟩
  have hz := arcZ_hp_le (l - (k + 1)) k a b ha (by omega) (by omega)
  have h440 := boltz_pos 440
  have hz' : (full (hpWord p)).arcZ k (l - (k + 1)) ≤ boltz 440 * (1 + 19 / 10000) * maj a b := hz.trans (by nlinarith)
  have m1 : maj a b ≤ lam ^ (p - 1) * (ratio ^ (2 * p + 7 - l) * (1 / 5) ^ k) := by
    have := maj_step (a := a) (b := b) (s := k) (t := 2 * p + 7 - l) (by omega)
    rwa [show a + k = p - 1 by omega, show b + (2 * p + 7 - l) = p - 1 by omega, maj_diag] at this
  have m2 : maj a b ≤ lam ^ (p - 1) * (ratio ^ k * (1 / 5) ^ (2 * p + 7 - l)) := by
    have := maj_step (a := b) (b := a) (s := 2 * p + 7 - l) (t := k) (by omega)
    rwa [show a + k = p - 1 by omega, show b + (2 * p + 7 - l) = p - 1 by omega, maj_diag, maj_comm b a] at this
  have hN : 0 ≤ boltz 440 * (1 + 19 / 10000) := by positivity
  rw [ext_hp hq]
  by_cases hk : k = 0
  · rw [ite_eq_left hk, ite_eq_left hk]
    by_cases hl : l = 2 * p + 7
    · rw [ite_eq_left hl, ite_eq_left hl]
      rw [hk, hl, Nat.sub_self, pow_zero, pow_zero, mul_one, mul_one] at m1
      calc boltz (-170) * (full (hpWord p)).arcZ k (l - (k + 1)) ≤ boltz (-170) * (boltz 440 * (1 + 19 / 10000) * lam ^ (p - 1)) :=
            mul_le_mul_of_nonneg_left (hz'.trans (mul_le_mul_of_nonneg_left m1 hN)) (boltz_nonneg _)
        _ = _ := by ring
    · rw [ite_eq_right hl, ite_eq_right hl]
      rw [hk, pow_zero, mul_one] at m1
      calc boltz (-80) * (full (hpWord p)).arcZ k (l - (k + 1)) ≤ boltz (-80) * (boltz 440 * (1 + 19 / 10000) * (lam ^ (p - 1) * ratio ^ (2 * p + 7 - l))) :=
            mul_le_mul_of_nonneg_left (hz'.trans (mul_le_mul_of_nonneg_left m1 hN)) (boltz_nonneg _)
        _ = _ := by ring
  · rw [ite_eq_right hk, ite_eq_right hk]
    by_cases hl : l = 2 * p + 7
    · rw [ite_eq_left hl, ite_eq_left hl]
      rw [hl, Nat.sub_self, pow_zero, mul_one] at m2
      calc boltz (-140) * (full (hpWord p)).arcZ k (l - (k + 1)) ≤ boltz (-140) * (boltz 440 * (1 + 19 / 10000) * (lam ^ (p - 1) * ratio ^ k)) :=
            mul_le_mul_of_nonneg_left (hz'.trans (mul_le_mul_of_nonneg_left m2 hN)) (boltz_nonneg _)
        _ = _ := by ring
    · rw [ite_eq_right hl, ite_eq_right hl]
      calc boltz (-100) * (full (hpWord p)).arcZ k (l - (k + 1)) ≤
            boltz (-100) * (boltz 440 * (1 + 19 / 10000) * (lam ^ (p - 1) * (ratio ^ (2 * p + 7 - l) * (1 / 5) ^ k))) :=
            mul_le_mul_of_nonneg_left (hz'.trans (mul_le_mul_of_nonneg_left m1 hN)) (boltz_nonneg _)
        _ = _ := by ring

/-- Sum over the right ends that are not the last C. -/
theorem sum_right (B : ℝ) (hB : 0 ≤ B) (c s : Nat) :
    sumR (fun l => if l ≤ 2 * p + 6 then B * ratio ^ (2 * p + 7 - l) else 0) c s ≤ B * (ratio / (1 - ratio)) := by
  have hr := ratio_pos
  have e : ∀ l, (if l ≤ 2 * p + 6 then B * ratio ^ (2 * p + 7 - l) else 0) = (B * ratio) * (if l ≤ 2 * p + 6 then ratio ^ (2 * p + 6 - l) else 0) := by
    intro l
    split
    · rw [show 2 * p + 7 - l = (2 * p + 6 - l) + 1 by omega, pow_succ]; ring
    · rw [mul_zero]
  rw [sumR_congr fun l _ _ => e l, ← sumR_mul]
  calc B * ratio * sumR (fun l => if l ≤ 2 * p + 6 then ratio ^ (2 * p + 6 - l) else 0) c s ≤ B * ratio * (1 / (1 - ratio)) :=
        mul_le_mul_of_nonneg_left (geo_down' hr.le ratio_lt _ _ _) (by positivity)
    _ = _ := by ring

/-- **Upper bound for the partition function of the family.** -/
theorem partition_hp_le : (full (hpWord p)).partition (hpWord p).length ≤ 1 + boltz 440 * (1 + 19 / 10000) * lam ^ (p - 1) *
    (boltz (-170) + (boltz (-80) + boltz (-140) + boltz (-100) * (1 / 4)) * (ratio / (1 - ratio))) := by
  have hr := ratio_pos
  have hr1 := ratio_lt
  have hx : 0 < ratio / (1 - ratio) := div_pos hr (by linarith)
  have b80 := boltz_pos (-80); have b100 := boltz_pos (-100); have b140 := boltz_pos (-140); have b170 := boltz_pos (-170)
  set N : ℝ := boltz 440 * (1 + 19 / 10000) * lam ^ (p - 1) with hN
  have hNpos : 0 ≤ N := by have := boltz_pos 440; have := lam_pos; positivity
  rw [partition_one one_top]
  refine add_le_add le_rfl ?_
  -- the sum over the right ends for a fixed left end
  have inner : ∀ k c s, sumR (fun l => if (full (hpWord p)).pair k l = true then
      boltz ((full (hpWord p)).ext k l) * (full (hpWord p)).arcZ k (l - (k + 1)) else 0) c s ≤
      (if k = 0 then N * (boltz (-170) + boltz (-80) * (ratio / (1 - ratio))) else 0) +
      ((N * boltz (-140) * ratio) * (if 1 ≤ k then ratio ^ (k - 1) else 0) +
       (N * boltz (-100) * (ratio / (1 - ratio)) * (1 / 5)) * (if 1 ≤ k then (1 / 5) ^ (k - 1) else 0)) := by
    intro k c s
    by_cases hk : k = 0
    · rw [ite_eq_left hk, ite_eq_right (by omega), ite_eq_right (by omega), mul_zero, mul_zero, add_zero, add_zero]
      have h1 : ∀ l, (if (full (hpWord p)).pair k l = true then boltz ((full (hpWord p)).ext k l) * (full (hpWord p)).arcZ k (l - (k + 1)) else 0) ≤
          (if l = 2 * p + 7 then N * boltz (-170) else 0) + if l ≤ 2 * p + 6 then (N * boltz (-80)) * ratio ^ (2 * p + 7 - l) else 0 := by
        intro l
        split
        · rename_i hq
          have h2 := outer_term hq
          rw [ite_eq_left hk] at h2
          have hl := (pair_hp.1 hq).2.2
          by_cases hl7 : l = 2 * p + 7
          · rw [ite_eq_left hl7, ite_eq_right (by omega), add_zero]; rw [ite_eq_left hl7] at h2; exact h2
          · rw [ite_eq_right hl7, ite_eq_left (by omega), zero_add]; rw [ite_eq_right hl7] at h2
            refine h2.trans (le_of_eq ?_); ring
        · refine add_nonneg ?_ ?_ <;> split <;> positivity
      refine (sumR_le fun l _ _ => h1 l).trans ?_
      rw [sumR_add]
      refine (add_le_add (sumR_single (by positivity) _ _ _) (sum_right _ (by positivity) _ _)).trans (le_of_eq ?_)
      ring
    · rw [ite_eq_right hk, ite_eq_left (by omega), ite_eq_left (by omega), zero_add]
      have hpow : ∀ x : ℝ, x * x ^ (k - 1) = x ^ k := fun x => by rw [← pow_succ', show k - 1 + 1 = k by omega]
      have h1 : ∀ l, (if (full (hpWord p)).pair k l = true then boltz ((full (hpWord p)).ext k l) * (full (hpWord p)).arcZ k (l - (k + 1)) else 0) ≤
          (if l = 2 * p + 7 then N * boltz (-140) * ratio ^ k else 0) +
            if l ≤ 2 * p + 6 then (N * boltz (-100) * (1 / 5) ^ k) * ratio ^ (2 * p + 7 - l) else 0 := by
        intro l
        split
        · rename_i hq
          have h2 := outer_term hq
          rw [ite_eq_right hk] at h2
          have hl := (pair_hp.1 hq).2.2
          by_cases hl7 : l = 2 * p + 7
          · rw [ite_eq_left hl7, ite_eq_right (by omega), add_zero]; rw [ite_eq_left hl7] at h2
            refine h2.trans (le_of_eq ?_); ring
          · rw [ite_eq_right hl7, ite_eq_left (by omega), zero_add]; rw [ite_eq_right hl7] at h2
            refine h2.trans (le_of_eq ?_); ring
        · refine add_nonneg ?_ ?_ <;> split <;> positivity
      refine (sumR_le fun l _ _ => h1 l).trans ?_
      rw [sumR_add]
      refine (add_le_add (sumR_single (by positivity) _ _ _) (sum_right _ (by positivity) _ _)).trans (le_of_eq ?_)
      rw [← hpow ratio, ← hpow (1 / 5)]; ring
  refine (sumR_le fun k _ _ => inner k _ _).trans ?_
  rw [sumR_add, sumR_add, ← sumR_mul, ← sumR_mul]
  have g1 := sumR_single (D := N * (boltz (-170) + boltz (-80) * (ratio / (1 - ratio)))) (by positivity) 0 (hpWord p).length 0
  have g2 := mul_le_mul_of_nonneg_left (geo_up' hr.le hr1 1 (hpWord p).length 0) (show 0 ≤ N * boltz (-140) * ratio by positivity)
  have g3 := mul_le_mul_of_nonneg_left (geo_up' (show (0 : ℝ) ≤ 1 / 5 by norm_num) (by norm_num) 1 (hpWord p).length 0)
    (show 0 ≤ N * boltz (-100) * (ratio / (1 - ratio)) * (1 / 5) by positivity)
  refine (add_le_add g1 (add_le_add g2 g3)).trans (le_of_eq ?_)
  have e1 : (1 : ℝ) / (1 - 1 / 5) = 5 / 4 := by norm_num
  rw [e1]; ring

/-- **All-size Boltzmann bound.**  For every `p ≥ 3` the hairpin with `p` pairs has equilibrium probability at least `0.97 / 1.0006^(p-1)` for the
word `Gᵖ A⁸ Cᵖ A`. -/
theorem hp_prob_ge (hp3 : 3 ≤ p) : 97 / 100 / (1 + 3 / 5000) ^ (p - 1) ≤ P (hp p) (hpWord p) := by
  have hr := ratio_pos
  have hr1 := ratio_lt
  have hZ := partition_hp_le (p := p)
  have hZpos : 0 < (full (hpWord p)).partition (hpWord p).length := Loops.partition_pos (compat_hp p)
  have hE : (full (hpWord p)).energy (hp p) = 600 - 330 * (p : Int) := energy_hp (by omega)
  have b170 := boltz_pos (-170); have b440 := boltz_pos 440; have bσ := boltz_pos (-330)
  -- the weight of the target
  have hT : boltz ((full (hpWord p)).energy (hp p)) * (1 + 3 / 5000) ^ (p - 1) = boltz (-170) * boltz 440 * lam ^ (p - 1) := by
    have e : (600 - 330 * (p : Int)) = -170 + 440 + (-330) * ((p - 1 : Nat) : Int) := by omega
    rw [hE, e, boltz_add, boltz_add, boltz_mul_nat]
    unfold lam
    rw [mul_pow]; ring
  -- numerical values relative to `e^(170/RT)`
  have r80 : boltz (-80) = boltz (-170) * boltz 90 := by rw [← boltz_add]; rfl
  have r140 : boltz (-140) = boltz (-170) * boltz 30 := by rw [← boltz_add]; rfl
  have r100 : boltz (-100) = boltz (-170) * boltz 70 := by rw [← boltz_add]; rfl
  have v90 : boltz 90 ≤ 2323 / 10000 := by
    have := boltz_le_of (e := 90) (a := 2323) (b := 10000) (by norm_num) (by decide +kernel); exact_mod_cast this
  have v30 : boltz 30 ≤ 6147 / 10000 := by
    have := boltz_le_of (e := 30) (a := 6147) (b := 10000) (by norm_num) (by decide +kernel); exact_mod_cast this
  have v70 : boltz 70 ≤ 3213 / 10000 := by
    have := boltz_le_of (e := 70) (a := 3213) (b := 10000) (by norm_num) (by decide +kernel); exact_mod_cast this
  have hx : ratio / (1 - ratio) ≤ 243 / 10000 := by
    have h1 := ratio_le
    rw [div_le_iff₀ (by linarith)]
    have : (5 / (2115 / 10) : ℝ) * (1 + 243 / 10000) ≤ 243 / 10000 := by norm_num
    nlinarith
  have hx0 : 0 ≤ ratio / (1 - ratio) := div_nonneg hr.le (by linarith)
  set Y : ℝ := boltz (-170) * boltz 440 * lam ^ (p - 1) with hY
  have hYpos : 0 < Y := by have := lam_pos; positivity
  -- for three or more pairs the target outweighs the open chain
  have hY500 : 500 ≤ Y := by
    have h1 : lam ^ 2 ≤ lam ^ (p - 1) := pow_le_pow_right₀ (by have := lam_ge; linarith) (by omega)
    have h2 : boltz (-330) ^ 2 ≤ lam ^ 2 := pow_le_pow_left₀ bσ.le (by unfold lam; nlinarith) 2
    have h3 : boltz (-170) * boltz 440 * boltz (-330) ^ 2 = boltz (-390) := by
      rw [pow_two, ← mul_assoc, ← boltz_add, ← boltz_add, ← boltz_add]; rfl
    have h4 : 500 ≤ boltz (-390) := by
      have := boltz_ge_of (e := -390) (a := 500) (b := 1) (by norm_num) (by decide +kernel); simpa using this
    rw [hY, ← h3] at *
    exact h4.trans (mul_le_mul_of_nonneg_left (h2.trans h1) (by positivity))
  have hZY : (full (hpWord p)).partition (hpWord p).length ≤ 1 + (1 + 19 / 10000) * Y * (1 + (boltz 90 + boltz 30 + boltz 70 * (1 / 4)) * (ratio / (1 - ratio))) := by
    refine hZ.trans (le_of_eq ?_)
    rw [r80, r140, r100, hY]; ring
  have hc : (boltz 90 + boltz 30 + boltz 70 * (1 / 4)) * (ratio / (1 - ratio)) ≤ 2255 / 100000 := by
    calc (boltz 90 + boltz 30 + boltz 70 * (1 / 4)) * (ratio / (1 - ratio)) ≤ (2323 / 10000 + 6147 / 10000 + 3213 / 10000 * (1 / 4)) * (243 / 10000) :=
          mul_le_mul (by linarith) hx hx0 (by norm_num)
      _ ≤ 2255 / 100000 := by norm_num
  have hfin : 97 / 100 * (full (hpWord p)).partition (hpWord p).length ≤ Y := by
    have h1 : (full (hpWord p)).partition (hpWord p).length ≤ 1 + (1 + 19 / 10000) * Y * (1 + 2255 / 100000) := by
      refine hZY.trans (add_le_add le_rfl (mul_le_mul_of_nonneg_left (by linarith) (by positivity)))
    nlinarith
  change _ ≤ boltz ((full (hpWord p)).energy (hp p)) / (full (hpWord p)).partition (hpWord p).length
  have hρ : (0 : ℝ) < (1 + 3 / 5000) ^ (p - 1) := by positivity
  rw [div_le_div_iff₀ hρ hZpos, hT]
  exact hfin

/-- At least 95 percent for `3 ≤ p ≤ 35`, at least 90 percent for `3 ≤ p ≤ 125`. -/
theorem hp_prob_ranges (hp3 : 3 ≤ p) : (p ≤ 35 → 95 / 100 ≤ P (hp p) (hpWord p)) ∧ (p ≤ 125 → 90 / 100 ≤ P (hp p) (hpWord p)) := by
  have h := hp_prob_ge hp3
  refine ⟨fun hp => le_trans ?_ h, fun hp => le_trans ?_ h⟩
  · rw [le_div_iff₀ (by positivity)]
    have h1 : (1 + 3 / 5000 : ℝ) ^ (p - 1) ≤ (1 + 3 / 5000) ^ 34 := pow_le_pow_right₀ (by norm_num) (by omega)
    have h2 : (95 / 100 : ℝ) * (1 + 3 / 5000) ^ 34 ≤ 97 / 100 := by norm_num
    linarith
  · rw [le_div_iff₀ (by positivity)]
    have h1 : (1 + 3 / 5000 : ℝ) ^ (p - 1) ≤ (1 + 3 / 5000) ^ 124 := pow_le_pow_right₀ (by norm_num) (by omega)
    have h2 : (90 / 100 : ℝ) * (1 + 3 / 5000) ^ 124 ≤ 97 / 100 := by norm_num
    linarith

end Family

/-! ## Gap and probability of the family for all sizes -/

theorem hp_eq (p : Nat) : hp p = SS.nil.append ((stem p (dots 8)).append (.dot .nil)) := rfl

/-- **Constant gap, vanishing probability.**  For all `p ≥ 3` the word `Gᵖ A⁸ Cᵖ A` has the hairpin with `p` pairs as its unique optimum with the exact
gap 370.  Nevertheless its probability tends to 0, and the same is true for every other choice of words `w p`. -/
theorem family_separation :
    (∀ p, 3 ≤ p → UniqueMFE (hpWord p) (hp p) 370 ∧ ¬ UniqueMFE (hpWord p) (hp p) 371) ∧
    (∀ p, 118451 < p → P (hp p) (hpWord p) < 1 / 2) ∧
    (∀ ε : ℝ, 0 < ε → ∃ p₀, ∀ p, p₀ ≤ p → ∀ w, Compat w (hp p) → P (hp p) w < ε) := by
  refine ⟨fun p h => hp_exact_gap h, fun p h => ?_, fun ε hε => ?_⟩
  · have := long_helix_half .nil (.dot .nil) (dots 8) h (w := hpWord p) (by rw [← hp_eq]; exact compat_hp p)
    rwa [← hp_eq] at this
  · obtain ⟨p₀, h⟩ := long_helix_limit hε
    refine ⟨p₀, fun p hp w hw => ?_⟩
    have := h p hp .nil (.dot .nil) (dots 8) w (by rw [← hp_eq]; exact hw)
    rwa [← hp_eq] at this

/-! ## Ceilings for targets with a stacked outermost pair -/

/-- **Probability ceiling.**  If an outermost pair is stacked on an inner pair, every word has `P(T | w) ≤ 1 / (1 + e^(-410/RT)) < 0.9988`. -/
theorem prob_le_stacked (A B x : SS) {w : List Base} (hT : Compat w (A.append ((stem 2 x).append B))) :
    P (A.append ((stem 2 x).append B)) w ≤ 1 / (1 + boltz 410) ∧ P (A.append ((stem 2 x).append B)) w < 9988 / 10000 := by
  obtain ⟨h1, h2⟩ := fray_spec A B x hT
  have hne := fray_ne A B x
  have h3 := Loops.shifted_ge_of_list (L := full w) (n := w.length) (T := A.append ((stem 2 x).append B))
    (Rs := [A.append ((stem 2 x).append B), A.append ((SS.dot (.arc x (.dot .nil))).append B)])
    (by simp [hne.symm]) (by intro S hS; simp only [List.mem_cons, List.not_mem_nil, or_false] at hS; rcases hS with rfl | rfl; exacts [hT, h1])
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, add_zero, sub_self, boltz_zero] at h3
  have h4 : boltz 410 ≤ boltz ((full w).energy (A.append ((SS.dot (.arc x (.dot .nil))).append B)) - (full w).energy (A.append ((stem 2 x).append B))) := by
    refine boltz_le_iff.2 ?_
    split at h2 <;> omega
  have hb := boltz_pos 410
  have h5 := Loops.prob_le (L := full w) (n := w.length) (T := A.append ((stem 2 x).append B)) (Q := 1 + boltz 410) (by positivity) (by linarith)
  refine ⟨h5, lt_of_le_of_lt h5 ?_⟩
  have h6 : 129 / 100000 ≤ boltz 410 := by
    have := boltz_ge_of (e := 410) (a := 129) (b := 100000) (by norm_num) (by decide +kernel)
    exact_mod_cast this
  rw [div_lt_iff₀ (by positivity)]
  linarith

end FullTurner
