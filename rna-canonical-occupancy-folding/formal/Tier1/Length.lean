/-
High occupancy does not bound the length of a word; it bounds the number of pairs.

* `tail_prob`: letters `A` at the 3' end of a word without `U` that ends with `A` do not change any probability.
* `no_maximal_length`: for every length `n ≥ 18` there is a word and a hairpin with six pairs and `P ≥ 0.997`.  So there is no largest length
  with `P ≥ 0.9` or `P ≥ 0.5`, neither for the open chain nor for structures with pairs.
* `certified_range`: what is proved about the number of pairs: helices with 125 pairs and `P ≥ 9/10`, helices with 1,100 pairs and `P ≥ 1/2`,
  and the ceilings of `SharpStem.lean` and `Ceiling.lean`.
Author: Pomirleanu Vlad-Andrei
-/
import Tier1.SharpStem
import FullTurner.BoltzmannDesigns
import FullTurner.FamilyBoltzmann
import Mathlib.Tactic.IntervalCases
namespace Tier1
open Turner (Base SS site legalGU)
open FullTurner Finset

/-! ## Unpaired letters at the 3' end -/

section Tail
variable {c : List Base} {k : Nat}

theorem site_tail (c : List Base) (k : Nat) : site (c ++ List.replicate k Base.A) = site c := by
  funext i
  unfold site
  rw [List.getD_eq_getElem?_getD, List.getD_eq_getElem?_getD, List.getElem?_append]
  split
  · rfl
  · rename_i h
    rw [List.getElem?_eq_none (l := c) (by omega), List.getElem?_replicate]
    split <;> rfl

/-- No letter `U`, and the last letter is `A`. -/
structure Closed (c : List Base) : Prop where
  noU : ∀ i, site c i ≠ .U
  last : ∀ i, c.length ≤ i + 1 → site c i = .A

/-- Pairs of the long word lie in the short word, before its last letter. -/
theorem pair_tail (hc : Closed c) {i j : Nat} (h : (full (c ++ List.replicate k Base.A)).pair i j = true) : j + 1 < c.length := by
  obtain ⟨_, h2⟩ := pair_iff.1 h
  rw [site_tail] at h2
  by_contra hj
  rw [hc.last j (by omega)] at h2
  have := hc.noU i
  cases hi : site c i <;> rw [hi] at h2 this <;> simp_all [legalGU]

/-- Models that differ only in the exterior loop. -/
theorem same_inside {L L' : Loops} (h1 : L'.pair = L.pair) (h2 : L'.hairpin = L.hairpin) (h3 : L'.interior = L.interior)
    (h4 : L'.mlClose = L.mlClose) (h5 : L'.mlBranch = L.mlBranch) (h6 : L'.mlUnp = L.mlUnp) :
    (∀ (S : SS) i, L'.ok i S = L.ok i S) ∧ ∀ (x : SS) i, L'.arcE i x = L.arcE i x := by
  have ml : ∀ (S : SS) i, L'.mlLoop i S = L.mlLoop i S := by
    intro S
    induction S with
    | nil => intro i; rfl
    | dot r ih => intro i; simp only [Loops.mlLoop, ih, h6]
    | arc x r _ ih => intro i; simp only [Loops.mlLoop, ih, h5]
  have lp : ∀ i x, L'.loop i x = L.loop i x := by
    intro i x
    unfold Loops.loop
    simp only [ml, h2, h3, h4]
  have lps : ∀ (S : SS) i, L'.loops i S = L.loops i S := by
    intro S
    induction S with
    | nil => intro i; rfl
    | dot r ih => intro i; simp only [Loops.loops, ih]
    | arc x r ihx ihr => intro i; simp only [Loops.loops, lp, ihx, ihr]
  refine ⟨fun S => ?_, fun x i => by simp only [Loops.arcE, lp, lps]⟩
  induction S with
  | nil => intro i; rfl
  | dot r ih => intro i; simp only [Loops.ok, ih]
  | arc x r ihx ihr => intro i; simp only [Loops.ok, ihx, ihr, h1]

theorem inside_tail (c : List Base) (k : Nat) : (∀ (S : SS) i, (full (c ++ List.replicate k Base.A)).ok i S = (full c).ok i S) ∧
    ∀ (x : SS) i, (full (c ++ List.replicate k Base.A)).arcE i x = (full c).arcE i x := by
  refine same_inside ?_ ?_ ?_ ?_ ?_ ?_ <;> simp only [loopsOf, site_tail]

theorem arcE_tail (c : List Base) (k : Nat) (x : SS) (i : Nat) :
    (full (c ++ List.replicate k Base.A)).arcE i x = (full c).arcE i x := (inside_tail c k).2 x i

theorem ok_tail (c : List Base) (k : Nat) (S : SS) (i : Nat) :
    (full (c ++ List.replicate k Base.A)).ok i S = (full c).ok i S := (inside_tail c k).1 S i

theorem pair_tail_eq (c : List Base) (k : Nat) (i j : Nat) : (full (c ++ List.replicate k Base.A)).pair i j = (full c).pair i j := by
  simp only [loopsOf, site_tail]

/-- The energy does not change. -/
theorem energy_tail (hc : Closed c) {S : SS} (hS : Compat c S) : energy (c ++ List.replicate k Base.A) (S.append (dots k)) = energy c S := by
  have key : ∀ (S : SS) i, (full c).ok i S = true → (full (c ++ List.replicate k Base.A)).forestE (full (c ++ List.replicate k Base.A)).extCtx i S =
      (full c).forestE (full c).extCtx i S := by
    intro S
    induction S with
    | nil => intro i _; rfl
    | dot r ih => intro i h; simp only [Loops.forestE, ih (i + 1) h]; rfl
    | arc x r _ ih =>
      intro i h
      simp only [Loops.ok, Bool.and_eq_true] at h
      simp only [Loops.forestE, ih _ h.2, arcE_tail]
      have hp : (full (c ++ List.replicate k Base.A)).pair i (i + x.size + 1) = true := by rw [pair_tail_eq]; exact h.1.1
      have hj := pair_tail hc hp
      have e : (full (c ++ List.replicate k Base.A)).extCtx.br i (i + x.size + 1) = (full c).extCtx.br i (i + x.size + 1) := by
        show extE true (c ++ List.replicate k Base.A).length (site (c ++ List.replicate k Base.A)) i (i + x.size + 1) =
          extE true c.length (site c) i (i + x.size + 1)
        rw [site_tail]
        unfold extE
        have h1 : i + x.size + 1 + 1 < (c ++ List.replicate k Base.A).length := by rw [List.length_append]; omega
        simp only [h1, hj, ite_true]
      rw [e]
  rw [energy, energy, Loops.energy_forest, Loops.energy_forest, forestE_append, forestE_dots, key S 0 hS.2]
  show _ + 0 * _ = _
  rw [zero_mul, add_zero]

/-- A structure without pairs behind a site ends with unpaired sites. -/
theorem split_tail (S : SS) : ∀ i N, (∀ p ∈ S.tops i, p.1 + p.2.size + 1 < N) → i ≤ N → N ≤ i + S.size →
    ∃ R : SS, S = R.append (dots (i + S.size - N)) ∧ i + R.size = N := by
  induction S with
  | nil =>
    intro i N _ h1 h2
    simp only [SS.size] at h2 ⊢
    exact ⟨.nil, by rw [show i + 0 - N = 0 by omega]; rfl, by simp only [SS.size]; omega⟩
  | dot r ih =>
    intro i N h h1 h2
    simp only [SS.size] at h2 ⊢
    by_cases e : i = N
    · subst e
      refine ⟨.nil, ?_, by simp [SS.size]⟩
      have hd : r.tops (i + 1) = [] := by
        match ht : r.tops (i + 1) with
        | [] => rfl
        | (k, y) :: t =>
          exfalso
          have hm : (k, y) ∈ r.tops (i + 1) := by rw [ht]; exact List.mem_cons_self ..
          have g := h (k, y) hm
          have := (r.tops_range _ _ _ hm).1
          simp only at g; omega
      rw [show i + (r.size + 1) - i = r.size + 1 by omega]
      show SS.dot r = dots (r.size + 1)
      rw [dots, ← eq_dots_of_tops r _ hd]
    · obtain ⟨R, e1, e2⟩ := ih (i + 1) N h (by omega) (by omega)
      refine ⟨.dot R, ?_, by simp only [SS.size]; omega⟩
      rw [show i + (r.size + 1) - N = i + 1 + r.size - N by omega]
      show SS.dot r = SS.dot (R.append _)
      rw [← e1]
  | arc x r _ ih =>
    intro i N h h1 h2
    simp only [SS.size] at h2 ⊢
    have g := h (i, x) (by simp [SS.tops])
    simp only at g
    obtain ⟨R, e1, e2⟩ := ih (i + x.size + 2) N (fun p hp => h p (by simp [SS.tops, hp])) (by omega) (by omega)
    refine ⟨.arc x R, ?_, by simp only [SS.size]; omega⟩
    rw [show i + (x.size + r.size + 2) - N = i + x.size + 2 + r.size - N by omega]
    show SS.arc x r = SS.arc x (R.append _)
    rw [← e1]

theorem ensemble_tail (hc : Closed c) : (full (c ++ List.replicate k Base.A)).ensemble (c ++ List.replicate k Base.A).length =
    ((full c).ensemble c.length).image fun S => S.append (dots k) := by
  ext S
  rw [Loops.mem_ensemble, mem_image]
  constructor
  · intro h
    have hs : S.size = c.length + k := by rw [h.1, List.length_append, List.length_replicate]
    obtain ⟨R, e1, e2⟩ := split_tail S 0 c.length (fun p hp => by
      have := pair_tail hc ((full (c ++ List.replicate k Base.A)).ok_tops S 0 h.2 p.1 p.2 hp).1
      omega) (by omega) (by omega)
    rw [show 0 + S.size - c.length = k by omega] at e1
    refine ⟨R, (Loops.mem_ensemble _ _).2 ⟨by omega, ?_⟩, e1.symm⟩
    have h2 := h.2
    rw [e1, ok_append, Bool.and_eq_true, ok_tail] at h2
    exact h2.1
  · rintro ⟨R, hR, rfl⟩
    rw [Loops.mem_ensemble] at hR
    refine ⟨by rw [size_append, size_dots, hR.1, List.length_append, List.length_replicate], ?_⟩
    rw [ok_append, ok_dots, ok_tail, hR.2]; rfl

/-- **Unpaired letters `A` at the 3' end do not change probabilities.** -/
theorem tail_prob (hc : Closed c) {T : SS} (hT : Compat c T) : P (T.append (dots k)) (c ++ List.replicate k Base.A) = P T c := by
  have hZ : Z (c ++ List.replicate k Base.A) = Z c := by
    show ∑ S ∈ _, _ = ∑ S ∈ _, _
    rw [ensemble_tail hc, Finset.sum_image]
    · refine Finset.sum_congr rfl fun S hS => ?_
      rw [Loops.mem_ensemble] at hS
      have e : (full (c ++ List.replicate k Base.A)).energy (S.append (dots k)) = (full c).energy S := energy_tail hc hS
      rw [e]
    · intro S _ S' _ h
      have hs : S.size = S'.size := by
        have := congrArg SS.size h
        simp only [size_append, size_dots] at this; omega
      exact Turner.SS.append_inj_right (dots k) hs h
  have e : (full (c ++ List.replicate k Base.A)).energy (T.append (dots k)) = (full c).energy T := energy_tail hc hT
  show Real.exp _ / Z _ = Real.exp _ / Z _
  rw [hZ, e]

end Tail

/-- **No largest length.**  For every `n ≥ 18` some word of length `n` folds into a hairpin with six pairs with probability at least 0.997. -/
theorem no_maximal_length (n : Nat) (hn : 18 ≤ n) : ∃ (w : List Base) (T : SS), w.length = n ∧ Compat w T ∧ T.pairs = 6 ∧ 997 / 1000 ≤ P T w := by
  have hT : Compat (rna! "AGGCCCCGAAAGGGGCCA") (ss! ".((((((....)))))).") := by decide +kernel
  have hc : Closed (rna! "AGGCCCCGAAAGGGGCCA") := by
    constructor
    · intro i
      by_cases h : i < 18
      · interval_cases i <;> decide
      · unfold site; rw [List.getD_eq_getElem?_getD, List.getElem?_eq_none (by simpa using h)]; decide
    · intro i hi
      have hi : 18 ≤ i + 1 := hi
      rcases Nat.eq_or_lt_of_le hi with h | h
      · obtain rfl : i = 17 := by omega
        decide
      · unfold site; rw [List.getD_eq_getElem?_getD, List.getElem?_eq_none (by show 18 ≤ i; omega)]; rfl
  refine ⟨(rna! "AGGCCCCGAAAGGGGCCA") ++ List.replicate (n - 18) Base.A, (ss! ".((((((....)))))).").append (dots (n - 18)), ?_, ?_, ?_, ?_⟩
  · rw [List.length_append, List.length_replicate]; show 18 + (n - 18) = n; omega
  · have h := (Finset.ext_iff.1 (ensemble_tail (k := n - 18) hc) _).2 (mem_image_of_mem _ ((Loops.mem_ensemble _ _).2 hT))
    exact (Loops.mem_ensemble _ _).1 h
  · rw [D.pairs_append, D.pairs_dots]; rfl
  · rw [tail_prob hc hT]
    exact le_trans (by norm_num) gnra18_design.prob

/-! ## The number of pairs -/

/-- Helices `Gᵖ A⁸ Cᵖ A` with up to 1,100 pairs and occupancy at least 1/2. -/
theorem helix_half {p : Nat} (h3 : 3 ≤ p) (h4 : p ≤ 1100) : 1 / 2 ≤ P (FullTurner.hp p) (hpWord p) := by
  refine le_trans ?_ (hp_prob_ge h3)
  rw [le_div_iff₀ (by positivity)]
  have h1 : (1 + 3 / 5000 : ℝ) ^ (p - 1) ≤ (1 + 3 / 5000) ^ 1099 := pow_le_pow_right₀ (by norm_num) (by omega)
  have h2 : (1 + 3 / 5000 : ℝ) ^ 1099 ≤ 194 / 100 := by
    have e : (1 + 3 / 5000 : ℝ) ≤ Real.exp (3 / 5000) := by linarith [Real.add_one_le_exp (3 / 5000 : ℝ)]
    refine (pow_le_pow_left₀ (by norm_num) e 1099).trans ?_
    rw [← Real.exp_nat_mul]
    have h := Real.exp_bound' (x := ((1099 : ℕ) : ℝ) * (3 / 5000)) (by norm_num) (by norm_num) (n := 8) (by norm_num)
    refine h.trans ?_
    simp only [Finset.sum_range_succ, Finset.sum_range_zero, Nat.factorial]
    norm_num
  have h5 := h1.trans h2
  clear h1 h2
  generalize (1 + 3 / 5000 : ℝ) ^ (p - 1) = x at *
  linarith

theorem hp_pairs (p : Nat) : (FullTurner.hp p).pairs = p := by
  have h1 : ∀ n, (Turner.dots n).pairs = 0 := by
    intro n; induction n with
    | zero => rfl
    | succ n ih => exact ih
  have h2 : ∀ q x, (Turner.stem q x).pairs = q + x.pairs := by
    intro q x; induction q with
    | zero => simp [Turner.stem]
    | succ q ih => simp only [Turner.stem, SS.pairs, ih]; omega
  rw [hp_eq, D.pairs_append, D.pairs_append, h2, h1]; simp [SS.pairs]

/-- **What is proved about the largest number of pairs.**
* Some helix with 125 pairs has `P ≥ 9/10`; some helix with 1,100 pairs has `P ≥ 1/2`.
* Every structure with `P ≥ 9/10` has at most 505,730 pairs; every structure with `P ≥ 1/2` has at most 3,327,106 pairs, for every word.
For stems the ceilings are 12,486 and 82,140 pairs (`stem_ninety`, `stem_half`). -/
theorem certified_range :
    (∃ (w : List Base) (T : SS), Compat w T ∧ T.pairs = 125 ∧ 9 / 10 ≤ P T w) ∧
    (∃ (w : List Base) (T : SS), Compat w T ∧ T.pairs = 1100 ∧ 1 / 2 ≤ P T w) ∧
    (∀ (w : List Base) (T : SS), Compat w T → 9 / 10 ≤ P T w → T.pairs ≤ 505730) ∧
    (∀ (w : List Base) (T : SS), Compat w T → 1 / 2 ≤ P T w → T.pairs ≤ 3327106) := by
  refine ⟨⟨_, _, compat_hp 125, hp_pairs 125, ?_⟩, ⟨_, _, compat_hp 1100, hp_pairs 1100, helix_half (by omega) le_rfl⟩, ?_, ?_⟩
  · exact le_trans (by norm_num) ((hp_prob_ranges (p := 125) (by omega)).2 le_rfl)
  · intro w T hT h
    have h1 := pairs_le_of_prob hT (by norm_num) h
    have h2 : Real.log (1 / (9 / 10)) ≤ 0.10536052 := by
      rw [Real.log_le_iff_le_exp (by norm_num)]
      refine le_trans ?_ (Real.sum_le_exp_of_nonneg (x := 0.10536052) (by norm_num) 8)
      simp only [Finset.sum_range_succ, Finset.sum_range_zero, Nat.factorial]
      norm_num
    have h3 : (T.pairs : ℝ) < 505731 := by linarith
    have : T.pairs < 505731 := by exact_mod_cast h3
    omega
  · intro w T hT h
    have h1 := pairs_le_of_prob hT (by norm_num) h
    rw [one_div_one_div] at h1
    have h2 := Real.log_two_lt_d9
    have h3 : (T.pairs : ℝ) < 3327107 := by linarith
    have : T.pairs < 3327107 := by exact_mod_cast h3
    omega

end Tier1
