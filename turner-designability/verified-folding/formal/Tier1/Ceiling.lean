/-
The universal thermodynamic ceiling: the equilibrium probability of every secondary structure decays exponentially in its number
of base pairs, for every word (Full Turner 2004, `-d2`, 37 °C).

* `prob_le_opens`: `P(T | w) ≤ (1 + e^(-720/RT))^(-m)` with the number `m` of independent openings of `T`, for both dangle
  conventions.
* `universal_ceiling`: `P(T | w)^38 ≤ (1 + e^(-720/RT))^(-p)` for every word `w` and **every** structure `T` with `p` pairs: helices with
  bulges and internal loops, trees, combs, multiloops of any degree.
* `universal_exp`: `P(T | w) ≤ exp(-p / 4800000)`.
* `occupancy_vanishes`: along every sequence of targets whose number of pairs tends to infinity, the largest probability over all
  words tends to 0.
Author: Pomirleanu Vlad-Andrei
-/
import Tier1.Variants
import Tier1.Zuker
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Algebra.Order.LiminfLimsup
namespace Tier1
open Turner (Base SS site)
open FullTurner Filter Topology

/-- Number of independent openings of a structure. -/
def openings (T : SS) : Nat := (D.parseW T).opens

/-- The weight of one opening. -/
noncomputable def δ : ℝ := boltz 720

theorem δ_pos : 0 < δ := boltz_pos _

/-- **Ceiling by openings**, for both dangle conventions. -/
theorem prob_le_opens (d2 : Bool) (w : List Base) {T : SS} (hT : (loopsOf d2 w).Compat w.length T) :
    (loopsOf d2 w).prob w.length T ≤ 1 / (1 + δ) ^ openings T := by
  let t := D.parseW T
  have ht : t.toSS = T := D.toSS_parseW T
  have hs : t.size = w.length := by rw [← D.size_toSS, ht]; exact hT.1
  have hg : t.good (loopsOf d2 w) w.length 0 = true := by
    rw [D.goodSpec (k := .W) t 0, D.valid_W, ht, hT.2, loopsLe_of_size T (le_of_eq hT.1)]; rfl
  have hv := D.vars_spec t 0 (le_of_eq hs) hg
  let Rs := (D.vars t).map fun p => p.1.toSS
  have hd : Rs.Nodup := by
    show ((D.vars t).map (D.toSS ∘ Prod.fst)).Nodup
    rw [← List.map_map]
    exact (D.nodup_vars t).map fun a b h => D.toSS_inj a b h
  have hc : ∀ S ∈ Rs, (loopsOf d2 w).Compat w.length S := by
    intro S hS
    obtain ⟨p, hp, rfl⟩ := List.mem_map.1 hS
    have h1 := (hv p hp).1
    rw [D.goodSpec (k := .W) p.1 0, D.valid_W, Bool.and_eq_true] at h1
    exact ⟨by rw [D.size_toSS, D.size_vars t p hp, hs], h1.1⟩
  have h1 := Loops.shifted_ge_of_list (T := T) hd hc
  have hδ := δ_pos
  refine Loops.prob_le (by positivity) (le_trans ?_ h1)
  rw [show (1 + δ) ^ openings T = (1 + δ) ^ t.opens from rfl, ← D.sum_vars δ t, List.map_map]
  refine List.sum_le_sum fun p hp => ?_
  have h2 := (hv p hp).2
  rw [D.cost_W, D.cost_W, ht] at h2
  show boltz 720 ^ p.2 ≤ boltz ((loopsOf d2 w).energy p.1.toSS - (loopsOf d2 w).energy T)
  rw [← boltz_mul_nat]
  exact boltz_le_iff.2 (by omega)

/-- The open chain bounds the probability of structures with positive energy. -/
theorem prob_le_energy (w : List Base) (T : SS) : P T w ≤ boltz (energy w T) := by
  have hZ : 1 ≤ Z w := by
    have h := Finset.single_le_sum (f := fun S => Real.exp (-(energy w S : ℝ) / RT)) (fun S _ => (Real.exp_pos _).le)
      ((Loops.mem_ensemble (full w) w.length).2 (compat_dots w))
    have e : energy w (dots w.length) = 0 := by
      rw [energy, Loops.energy_forest, forestE_dots]; exact zero_mul _
    simp only [e, Int.cast_zero, neg_zero, zero_div, Real.exp_zero] at h
    exact h
  exact div_le_self (Real.exp_pos _).le hZ

/-- **Energy against pairs and openings.** -/
theorem energy_ge (w : List Base) {T : SS} (hT : Compat w T) : 22 * (T.pairs : Int) - 816 * openings T ≤ energy w T := by
  let t := D.parseW T
  have ht : t.toSS = T := D.toSS_parseW T
  have hg : t.good (full w) w.length 0 = true := by
    rw [D.goodSpec (k := .W) t 0, D.valid_W, ht, hT.2, loopsLe_of_size T (le_of_eq hT.1)]; rfl
  have h := D.costGe (w := w) (B := w.length) t 0 hg
  rw [D.cost_W, ht, D.npairs_eq, ht] at h
  exact h

set_option exponentiation.threshold 2000 in
theorem δ_bounds : (8 / 1000000 : ℝ) ≤ δ ∧ δ ≤ 1 / 100000 := by
  have e : δ = (boltz (-1) ^ 720)⁻¹ := boltz_nat 720
  have h1 : boltz (-1) ^ 720 ≤ 125000 := by
    refine le_trans (pow_le_pow_left₀ (boltz_nonneg _) (le_stepHi.trans (?_ : (stepHi : ℝ) ≤ 10164 / 10000)) _) ?_
    · unfold stepHi stepNum; norm_num
    · norm_num
  have h2 : (100000 : ℝ) ≤ boltz (-1) ^ 720 := by
    refine le_trans ?_ (pow_le_pow_left₀ (by norm_num) ((?_ : (10163 / 10000 : ℝ) ≤ (stepLo : ℝ)).trans stepLo_le) _)
    · norm_num
    · unfold stepLo stepNum; norm_num
  rw [e]
  constructor
  · rw [show (8 / 1000000 : ℝ) = (125000 : ℝ)⁻¹ by norm_num]
    exact inv_anti₀ (by linarith) h1
  · rw [show (1 / 100000 : ℝ) = (100000 : ℝ)⁻¹ by norm_num]
    exact inv_anti₀ (by norm_num) h2

/-- A lower bound for the decay per opening. -/
theorem log_delta : (7.9999 / 1000000 : ℝ) ≤ Real.log (1 + δ) := by
  rw [Real.le_log_iff_exp_le (by linarith [δ_pos])]
  have h := Real.exp_bound' (x := 7.9999 / 1000000) (by norm_num) (by norm_num) (n := 2) (by norm_num)
  refine h.trans ?_
  simp only [Finset.sum_range_succ, Finset.sum_range_zero, Nat.factorial]
  have := δ_bounds.1
  norm_num at this ⊢
  linarith

/-- **Universal thermodynamic ceiling.**  For every word and every secondary structure with `p` pairs, the 38th power of the equilibrium
probability is at most `(1 + δ)^(-p)` with `δ = e^(-720/RT)`. -/
theorem universal_ceiling (w : List Base) {T : SS} (hT : Compat w T) : P T w ^ 38 ≤ 1 / (1 + δ) ^ T.pairs := by
  have hδ := δ_pos
  have h1δ : 1 ≤ 1 + δ := by linarith
  have hP : 0 ≤ P T w := Loops.prob_nonneg _
  rcases Nat.lt_or_ge (38 * openings T) T.pairs with h | h
  · -- few openings: the energy is positive
    have hE := energy_ge w hT
    have hE2 : (T.pairs : Int) ≤ 2 * energy w T := by omega
    have h1 : P T w ≤ boltz (energy w T) := prob_le_energy w T
    have h2 : P T w ^ 2 ≤ boltz T.pairs := by
      refine le_trans (pow_le_pow_left₀ hP h1 2) ?_
      rw [← boltz_mul_nat]; exact boltz_le_iff.2 (by push_cast; omega)
    have h3 : P T w ≤ 1 := h1.trans (by rw [← boltz_zero]; exact boltz_le_iff.2 (by omega))
    have h4 : P T w ^ 38 ≤ P T w ^ 2 := pow_le_pow_of_le_one hP h3 (by norm_num)
    refine h4.trans (h2.trans ?_)
    rw [boltz_nat, one_div]
    refine inv_anti₀ (by positivity) (pow_le_pow_left₀ (by linarith) ?_ _)
    have := δ_bounds.2
    refine le_trans (by linarith : 1 + δ ≤ 101 / 100) ((?_ : (101 / 100 : ℝ) ≤ (stepLo : ℝ)).trans stepLo_le)
    unfold stepLo stepNum; norm_num
  · have h1 : P T w ≤ 1 / (1 + δ) ^ openings T := prob_le_opens true w hT
    have h2 := pow_le_pow_left₀ hP h1 38
    refine h2.trans ?_
    rw [one_div, inv_pow, ← pow_mul, one_div]
    exact inv_anti₀ (by positivity) (pow_le_pow_right₀ h1δ (by omega))

/-- **Exponential decay in the number of base pairs**, for every word and every structure. -/
theorem universal_exp (w : List Base) {T : SS} (hT : Compat w T) : P T w ≤ Real.exp (-(T.pairs : ℝ) / 4800000) := by
  have hδ := δ_bounds.1
  have hP : 0 ≤ P T w := Loops.prob_nonneg _
  have h1 : Real.exp (38 / 4800000) ≤ 1 + δ := by
    have h := Real.exp_bound' (x := 38 / 4800000) (by norm_num) (by norm_num) (n := 2) (by norm_num)
    refine h.trans ?_
    simp only [Finset.sum_range_succ, Finset.sum_range_zero, Nat.factorial]
    norm_num
    linarith
  have h2 := universal_ceiling w hT
  have e : Real.exp (-(T.pairs : ℝ) / 4800000) ^ 38 = (Real.exp (38 / 4800000) ^ T.pairs)⁻¹ := by
    rw [← Real.exp_nat_mul, ← Real.exp_nat_mul, ← Real.exp_neg]; congr 1; push_cast; ring
  have h3 : P T w ^ 38 ≤ Real.exp (-(T.pairs : ℝ) / 4800000) ^ 38 := by
    refine h2.trans ?_
    rw [e, one_div]
    exact inv_anti₀ (pow_pos (Real.exp_pos _) _) (pow_le_pow_left₀ (Real.exp_pos _).le h1 _)
  exact le_of_pow_le_pow_left₀ (by norm_num) (Real.exp_pos _).le h3

/-! ## The largest probability over all words -/

/-- The largest equilibrium probability of a target over all words. -/
noncomputable def Pmax (T : SS) : ℝ := ⨆ w : {w : List Base // Compat w T}, P T w.1

theorem Pmax_nonneg (T : SS) : 0 ≤ Pmax T := Real.iSup_nonneg fun _ => Loops.prob_nonneg _

/-- **Ceiling for the best word.** -/
theorem Pmax_le (T : SS) : Pmax T ≤ Real.exp (-(T.pairs : ℝ) / 4800000) :=
  Real.iSup_le (fun w => universal_exp w.1 w.2) (Real.exp_pos _).le

/-- **Occupancy vanishes**: along every sequence of targets whose number of pairs tends to infinity, the largest probability over all
words tends to 0.  No assumption on the topology is needed. -/
theorem occupancy_vanishes {T : ℕ → SS} (h : Tendsto (fun n => (T n).pairs) atTop atTop) :
    Tendsto (fun n => Pmax (T n)) atTop (𝓝 0) := by
  have h1 : Tendsto (fun n => Real.exp (-((T n).pairs : ℝ) / 4800000)) atTop (𝓝 0) := by
    refine Real.tendsto_exp_atBot.comp ?_
    have h2 : Tendsto (fun n => ((T n).pairs : ℝ) / 4800000) atTop atTop :=
      (tendsto_natCast_atTop_atTop.comp h).atTop_div_const (by norm_num)
    refine (tendsto_neg_atTop_atBot.comp h2).congr fun n => ?_
    simp only [Function.comp, neg_div]
  exact squeeze_zero (fun n => Pmax_nonneg _) (fun n => Pmax_le _) h1

/-- **High occupancy bounds the number of base pairs**: `P ≥ q` implies `p ≤ 4800000 · ln (1 / q)`. -/
theorem pairs_le_of_prob {w : List Base} {T : SS} (hT : Compat w T) {q : ℝ} (hq : 0 < q) (h : q ≤ P T w) :
    (T.pairs : ℝ) ≤ 4800000 * Real.log (1 / q) := by
  have h1 := h.trans (universal_exp w hT)
  have h2 := Real.log_le_log hq h1
  rw [Real.log_exp] at h2
  rw [one_div, Real.log_inv]
  linarith

/-- The same statement with openings, which is sharper for most structures. -/
theorem openings_le_of_prob {w : List Base} {T : SS} (hT : Compat w T) {q : ℝ} (hq : 0 < q) (h : q ≤ P T w) :
    (openings T : ℝ) * Real.log (1 + δ) ≤ Real.log (1 / q) := by
  have hδ := δ_pos
  have h1 : q ≤ 1 / (1 + δ) ^ openings T := h.trans (prob_le_opens true w hT)
  have h2 := Real.log_le_log hq h1
  rw [one_div, Real.log_inv, Real.log_pow] at h2
  rw [one_div, Real.log_inv]
  linarith

end Tier1
