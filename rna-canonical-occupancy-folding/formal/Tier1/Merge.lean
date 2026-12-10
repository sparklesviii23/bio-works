/-
Opening one pair between two loops costs at most 720 dcal/mol in the Full Turner 2004 model, for all letters and all loop
sizes.

* `merge_interior`: two interior loops (stacks, bulges, internal loops) that share a pair, against the interior loop after
  opening this pair.
* `merge_hairpin`: an interior loop and the hairpin loop inside it, against the larger hairpin loop.
The constant is attained by two stacks (`FullTurner.open_cost`).  Energies of loops are bounded by sizes and by the number of
AU, UA, GU, UG pairs; the pairs of shapes where this is not enough are treated with all letters.
Author: Pomirleanu Vlad-Andrei
-/
import FullTurner.Ceiling
import FullTurner.Local
set_option exponentiation.threshold 2000
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
namespace Tier1
open FullTurner
open Turner (Base SS site legalGU allFrom allFrom_spec)

/-! ## Loop initiation for growing loops -/

theorem logExt_mono {l m : Nat} (h : l ≤ m) : logExt l ≤ logExt m := by
  unfold logExt
  have h1 : l ^ 1869 / 30 ^ 1869 ≤ m ^ 1869 / 30 ^ 1869 := Nat.div_le_div_right (Nat.pow_le_pow_left h _)
  generalize l ^ 1869 / 30 ^ 1869 = x at *
  generalize m ^ 1869 / 30 ^ 1869 = y at *
  have h2 : Nat.log2 x ≤ Nat.log2 y := by
    by_cases hx : x = 0
    · subst hx; simp
    · exact (Nat.le_log2 (by omega)).2 ((Nat.log2_self_le hx).trans h1)
  simp only [Int.ofNat_eq_natCast]
  omega

theorem logExt_double {l : Nat} (hl : 31 ≤ l) : logExt (2 * l) ≤ logExt l + 75 := by
  unfold logExt
  have key : ∀ e b : Nat, 0 < b → b ≤ l ^ e → Nat.log2 ((2 * l) ^ e / b) ≤ e + 1 + Nat.log2 (l ^ e / b) := by
    intro e b hb hle
    have hA : 1 ≤ l ^ e / b := (Nat.one_le_div_iff hb).2 hle
    have h1 : l ^ e / b < 2 ^ (Nat.log2 (l ^ e / b) + 1) := (Nat.log2_lt (by omega)).1 (Nat.lt_succ_self _)
    have h2 : (2 * l) ^ e / b < 2 ^ (e + 1 + Nat.log2 (l ^ e / b) + 1) := by
      rw [Nat.div_lt_iff_lt_mul hb, Nat.mul_pow]
      have h3 : l ^ e < (l ^ e / b + 1) * b := Nat.lt_mul_of_div_lt (Nat.lt_succ_self _) hb
      have h4 : l ^ e / b + 1 ≤ 2 ^ (Nat.log2 (l ^ e / b) + 1) := h1
      calc 2 ^ e * l ^ e < 2 ^ e * ((l ^ e / b + 1) * b) := Nat.mul_lt_mul_of_pos_left h3 (Nat.pow_pos (by decide))
        _ ≤ 2 ^ e * (2 ^ (Nat.log2 (l ^ e / b) + 1) * b) := Nat.mul_le_mul_left _ (Nat.mul_le_mul_right _ h4)
        _ = 2 ^ (e + (Nat.log2 (l ^ e / b) + 1)) * b := by rw [Nat.pow_add 2 e, Nat.mul_assoc]
        _ ≤ 2 ^ (e + 1 + Nat.log2 (l ^ e / b) + 1) * b := Nat.mul_le_mul_right _ (Nat.pow_le_pow_right (by decide) (by omega))
    by_cases h0 : (2 * l) ^ e / b = 0
    · rw [h0]; simp
    · have := (Nat.log2_lt h0).2 h2; omega
  have h := key 1869 (30 ^ 1869) (Nat.pow_pos (by decide)) (Nat.pow_le_pow_left (by omega) _)
  generalize Nat.log2 ((2 * l) ^ 1869 / 30 ^ 1869) = u at *
  generalize Nat.log2 (l ^ 1869 / 30 ^ 1869) = v at *
  simp only [Int.ofNat_eq_natCast]
  omega

/-- Initiation of an internal loop. -/
abbrev ini (l : Nat) : Int := initiation Params.internal l
/-- Initiation of a hairpin loop. -/
abbrev inh (l : Nat) : Int := initiation Params.hairpin l

theorem ini_big {l : Nat} (h : 31 ≤ l) : ini l = 370 + logExt l := by
  unfold ini initiation; rw [ite_eq_right (by omega)]; rfl
theorem inh_big {l : Nat} (h : 31 ≤ l) : inh l = 770 + logExt l := by
  unfold inh initiation; rw [ite_eq_right (by omega)]; rfl

/-- Comparison of a small loop with a loop of at most four times the size, in one pass through the tables. -/
private def upTo4 (p : Nat → Nat → Bool) (lo : Nat) : Bool := allFrom (fun l => allFrom (fun m => p l m) (3 * l + 1) l) (31 - lo) lo

private theorem upTo4_spec {p : Nat → Nat → Bool} {lo l m : Nat} (h : upTo4 p lo = true) (h1 : lo ≤ l) (h2 : l ≤ 30) (h3 : l ≤ m)
    (h4 : m ≤ 4 * l) : p l m = true := allFrom_spec (allFrom_spec h l h1 (by omega)) m h3 (by omega)

private theorem log4 {l m : Nat} (hl : 31 ≤ l) (hm : m ≤ 4 * l) : logExt m ≤ logExt l + 150 := by
  have h1 := logExt_mono hm
  have h2 := logExt_double (l := 2 * l) (by omega)
  have h3 := logExt_double hl
  rw [show 2 * (2 * l) = 4 * l by omega] at h2
  omega

theorem ini_grow {l m : Nat} (h6 : 6 ≤ l) (h1 : l ≤ m) (h2 : m ≤ 4 * l) : ini m ≤ ini l + 160 := by
  by_cases h : l ≤ 30
  · have key : upTo4 (fun l m => decide (ini m ≤ ini l + 160)) 6 = true := by decide +kernel
    exact of_decide_eq_true (upTo4_spec key h6 h h1 h2)
  · rw [ini_big (by omega), ini_big (by omega)]; have := log4 (by omega) h2; omega

theorem inh_grow {l m : Nat} (h6 : 7 ≤ l) (h1 : l ≤ m) (h2 : m ≤ 4 * l) : inh m ≤ inh l + 240 := by
  by_cases h : l ≤ 30
  · have key : upTo4 (fun l m => decide (inh m ≤ inh l + 240)) 7 = true := by decide +kernel
    exact of_decide_eq_true (upTo4_spec key h6 h h1 h2)
  · rw [inh_big (by omega), inh_big (by omega)]; have := log4 (by omega) h2; omega

theorem inh_ini {l m : Nat} (h6 : 6 ≤ l) (h1 : l ≤ m) (h2 : m ≤ 4 * l) : inh m ≤ ini l + 560 := by
  by_cases h : l ≤ 30
  · have key : upTo4 (fun l m => decide (inh m ≤ ini l + 560)) 6 = true := by decide +kernel
    exact of_decide_eq_true (upTo4_spec key h6 h h1 h2)
  · rw [inh_big (by omega), ini_big (by omega)]; have := log4 (by omega) h2; omega

theorem inh_step {l s : Nat} (h7 : 7 ≤ l) (hs : 2 ≤ s) (hs7 : s ≤ 7) : inh (l + s) ≤ inh l + (if s = 2 then 100 else 150) := by
  by_cases h : l ≤ 30
  · have key : allFrom (fun l => allFrom (fun s => decide (inh (l + s) ≤ inh l + (if s = 2 then 100 else 150))) 6 2) 24 7 = true := by
      decide +kernel
    exact of_decide_eq_true (allFrom_spec (allFrom_spec key l h7 (by omega)) s hs (by omega))
  · rw [inh_big (by omega), inh_big (by omega)]
    have h1 := logExt_mono (show l + s ≤ 2 * l by omega)
    have h2 := logExt_double (l := l) (by omega)
    split <;> omega

theorem ini_ge {l : Nat} (h : 6 ≤ l) : 200 ≤ ini l := le_initiation (lo := 6) (by decide +kernel) (by decide) h
theorem inh_ge {l : Nat} (h : 3 ≤ l) : 540 ≤ inh l := le_initiation (lo := 3) (by decide +kernel) (by decide) h

/-! ## Bounds by the types of the pairs -/

/-- 1 for AU, UA, GU, UG and 0 for CG, GC. -/
def weak (t : Nat) : Int := if 2 ≤ t then 1 else 0

theorem weak_nonneg (t : Nat) : 0 ≤ weak t := by unfold weak; split <;> decide
theorem weak_le (t : Nat) : weak t ≤ 1 := by unfold weak; split <;> decide

theorem weak_swap {x y : Base} (h : legalGU x y = true) : weak (ptype y x) = weak (ptype x y) := by
  cases x <;> cases y <;> first | rfl | simp [legalGU] at h

theorem legal_swap {x y : Base} (h : legalGU x y = true) : legalGU y x = true := by
  cases x <;> cases y <;> first | rfl | simp [legalGU] at h

theorem terminal_eq (t : Nat) : terminal t = 50 * weak t := by
  unfold terminal weak Params.terminalAU; split <;> rfl

theorem mmI_bound {p q : Base} (h : legalGU p q = true) (x y : Base) :
    -100 + 70 * weak (ptype p q) ≤ mismatch Params.mismatchI (ptype p q) x y ∧
    mismatch Params.mismatchI (ptype p q) x y ≤ 70 * weak (ptype p q) := by
  have key : allPair (fun p q => allB fun x => allB fun y =>
      decide (-100 + 70 * weak (ptype p q) ≤ mismatch Params.mismatchI (ptype p q) x y) &&
      decide (mismatch Params.mismatchI (ptype p q) x y ≤ 70 * weak (ptype p q))) = true := by decide +kernel
  simpa using allB_spec (allB_spec (allPair_spec key h) x) y

theorem mm23_bound {p q : Base} (h : legalGU p q = true) (x y : Base) :
    -120 + 70 * weak (ptype p q) ≤ mismatch Params.mismatch23I (ptype p q) x y ∧
    mismatch Params.mismatch23I (ptype p q) x y ≤ 70 * weak (ptype p q) := by
  have key : allPair (fun p q => allB fun x => allB fun y =>
      decide (-120 + 70 * weak (ptype p q) ≤ mismatch Params.mismatch23I (ptype p q) x y) &&
      decide (mismatch Params.mismatch23I (ptype p q) x y ≤ 70 * weak (ptype p q))) = true := by decide +kernel
  simpa using allB_spec (allB_spec (allPair_spec key h) x) y

theorem mm1n_eq {p q : Base} (h : legalGU p q = true) (x y : Base) :
    mismatch Params.mismatch1nI (ptype p q) x y = 70 * weak (ptype p q) := by
  have key : allPair (fun p q => allB fun x => allB fun y =>
      decide (mismatch Params.mismatch1nI (ptype p q) x y = 70 * weak (ptype p q))) = true := by decide +kernel
  exact of_decide_eq_true (allB_spec (allB_spec (allPair_spec key h) x) y)

theorem stack_ge {p q r s : Base} (h1 : legalGU p q = true) (h2 : legalGU r s = true) :
    -340 + 90 * (weak (ptype p q) + weak (ptype r s)) ≤ table1 Params.stack (ptype p q) (ptype r s) := by
  have key : allPair (fun p q => allPair fun r s =>
      decide (-340 + 90 * (weak (ptype p q) + weak (ptype r s)) ≤ table1 Params.stack (ptype p q) (ptype r s))) = true := by
    decide +kernel
  exact of_decide_eq_true (allPair_spec (allPair_spec key h1) h2)

theorem int11_bound {p q r s : Base} (h1 : legalGU p q = true) (h2 : legalGU r s = true) (x y : Base) :
    -230 + 80 * (weak (ptype p q) + weak (ptype r s)) ≤ int11 (ptype p q) (ptype r s) x y ∧
    int11 (ptype p q) (ptype r s) x y ≤ 220 := by
  have key : allPair (fun p q => allPair fun r s => allB fun x => allB fun y =>
      decide (-230 + 80 * (weak (ptype p q) + weak (ptype r s)) ≤ int11 (ptype p q) (ptype r s) x y) &&
      decide (int11 (ptype p q) (ptype r s) x y ≤ 220)) = true := by decide +kernel
  simpa using allB_spec (allB_spec (allPair_spec (allPair_spec key h1) h2) x) y

theorem int21_bound {p q r s : Base} (h1 : legalGU p q = true) (h2 : legalGU r s = true) (x y z : Base) :
    80 + 20 * (weak (ptype p q) + weak (ptype r s)) ≤ int21 (ptype p q) (ptype r s) x y z ∧
    int21 (ptype p q) (ptype r s) x y z ≤ 370 := by
  have key : allPair (fun p q => allPair fun r s => allB fun x => allB fun y => allB fun z =>
      decide (80 + 20 * (weak (ptype p q) + weak (ptype r s)) ≤ int21 (ptype p q) (ptype r s) x y z) &&
      decide (int21 (ptype p q) (ptype r s) x y z ≤ 370)) = true := by decide +kernel
  simpa using allB_spec (allB_spec (allB_spec (allPair_spec (allPair_spec key h1) h2) x) y) z

/-- 2 × 2 loops: lower and upper bound, and the comparison with the mismatches of the two pairs. -/
theorem int22_bound {p q r s : Base} (h1 : legalGU p q = true) (h2 : legalGU r s = true) (x y' x' y : Base) :
    (-260 + 130 * (weak (ptype p q) + weak (ptype r s)) ≤ int22 (ptype p q) (ptype r s) x y' x' y ∧
    int22 (ptype p q) (ptype r s) x y' x' y ≤ 430) ∧
    mismatch Params.mismatchI (ptype p q) x y ≤ int22 (ptype p q) (ptype r s) x y' x' y + 160 ∧
    mismatch Params.mismatchI (ptype r s) x' y' ≤ int22 (ptype p q) (ptype r s) x y' x' y + 160 := by
  have key : allPair (fun p q => allPair fun r s => allB fun x => allB fun y' => allB fun x' => allB fun y =>
      (decide (-260 + 130 * (weak (ptype p q) + weak (ptype r s)) ≤ int22 (ptype p q) (ptype r s) x y' x' y) &&
      decide (int22 (ptype p q) (ptype r s) x y' x' y ≤ 430)) &&
      (decide (mismatch Params.mismatchI (ptype p q) x y ≤ int22 (ptype p q) (ptype r s) x y' x' y + 160) &&
      decide (mismatch Params.mismatchI (ptype r s) x' y' ≤ int22 (ptype p q) (ptype r s) x y' x' y + 160))) = true := by
    decide +kernel
  simpa using allB_spec (allB_spec (allB_spec (allB_spec (allPair_spec (allPair_spec key h1) h2) x) y') x') y

/-! ## Interior loops by shape -/

/-- The asymmetry term. -/
def asy (a b : Nat) : Int := min Params.ninioMax (Int.ofNat ((a - b) + (b - a)) * Params.ninio)

theorem asy_eq (a b : Nat) : asy a b = min 300 (60 * (((a - b) + (b - a) : Nat) : Int)) := by
  unfold asy Params.ninioMax Params.ninio; rw [Int.ofNat_eq_natCast, Int.mul_comm]

theorem asy_add (a b c d : Nat) : asy (a + c + 1) (b + d + 1) ≤ asy a b + asy c d := by
  simp only [asy_eq]; omega

theorem asy_nonneg (a b : Nat) : 0 ≤ asy a b := by rw [asy_eq]; omega

/-- Lower bound for interior loops by shape, without asymmetry and without the types of the pairs. -/
def low (a b : Nat) : Int :=
  if 6 ≤ a + b then ini (a + b) - 200 else
  match a, b with
  | 0, 0 => -340
  | 0, 1 | 1, 0 => -20
  | 1, 1 => -230
  | 1, 2 | 2, 1 => -80
  | 2, 2 => -260
  | 2, 3 | 3, 2 => -40
  | _, _ => 0

section Shapes
variable {p q r s : Base}

theorem bulge_low {l : Nat} (h : 2 ≤ l) : (if 6 ≤ l then ini l - 200 else 0) + min 300 (60 * (l : Int)) + 40 ≤ initiation Params.bulge l := by
  by_cases h' : l ≤ 30
  · have key : allFrom (fun l => decide ((if 6 ≤ l then ini l - 200 else 0) + min 300 (60 * (l : Int)) + 40 ≤
      initiation Params.bulge l)) 29 2 = true := by decide +kernel
    exact of_decide_eq_true (allFrom_spec key l h (by omega))
  · rw [ite_eq_left (by omega), ini_big (by omega)]
    have : initiation Params.bulge l = 610 + logExt l := by unfold initiation; rw [ite_eq_right h']; rfl
    rw [this]; omega

/-- **Lower bound for all interior loops.** -/
theorem inter_ge (h1 : legalGU p q = true) (h2 : legalGU r s = true) (a b : Nat) (x y x' y' : Base) :
    low a b + asy a b + 70 * (weak (ptype p q) + weak (ptype r s)) ≤ interiorT a b (ptype p q) (ptype r s) x y x' y' := by
  have k1 := weak_nonneg (ptype p q)
  have k2 := weak_nonneg (ptype r s)
  have k3 := weak_le (ptype p q)
  have k4 := weak_le (ptype r s)
  have hbu : ∀ l, 2 ≤ l → (low 0 l = if 6 ≤ l then ini l - 200 else 0) ∧ (low l 0 = if 6 ≤ l then ini l - 200 else 0) := by
    intro l hl
    unfold low
    simp only [Nat.zero_add, Nat.add_zero]
    split
    · exact ⟨rfl, rfl⟩
    · constructor
      · split <;> first | rfl | omega
      · split <;> first | rfl | omega
  match a, b with
  | 0, 0 =>
    have := stack_ge h1 h2
    have e : low 0 0 + asy 0 0 = -340 := by decide +kernel
    show _ ≤ table1 Params.stack (ptype p q) (ptype r s)
    omega
  | 0, 1 =>
    have := stack_ge h1 h2
    have e : low 0 1 + asy 0 1 = 40 := by decide +kernel
    have e' : initiation Params.bulge 1 = 380 := by decide +kernel
    show _ ≤ initiation Params.bulge 1 + table1 Params.stack (ptype p q) (ptype r s)
    omega
  | 1, 0 =>
    have := stack_ge h1 h2
    have e : low 1 0 + asy 1 0 = 40 := by decide +kernel
    have e' : initiation Params.bulge 1 = 380 := by decide +kernel
    show _ ≤ initiation Params.bulge 1 + table1 Params.stack (ptype p q) (ptype r s)
    omega
  | 0, b + 2 =>
    have := bulge_low (l := b + 2) (by omega)
    show _ ≤ initiation Params.bulge (b + 2) + terminal (ptype p q) + terminal (ptype r s)
    rw [(hbu (b + 2) (by omega)).1, terminal_eq, terminal_eq, asy_eq, show (0 - (b + 2)) + (b + 2 - 0) = b + 2 by omega]
    omega
  | a + 2, 0 =>
    have := bulge_low (l := a + 2) (by omega)
    show _ ≤ initiation Params.bulge (a + 2) + terminal (ptype p q) + terminal (ptype r s)
    rw [(hbu (a + 2) (by omega)).2, terminal_eq, terminal_eq, asy_eq, show (a + 2 - 0) + (0 - (a + 2)) = a + 2 by omega]
    omega
  | 1, 1 =>
    have := (int11_bound h1 h2 x y).1
    have e : low 1 1 + asy 1 1 = -230 := by decide +kernel
    show _ ≤ int11 (ptype p q) (ptype r s) x y
    omega
  | 1, 2 =>
    have := (int21_bound h1 h2 x x' y).1
    have e : low 1 2 + asy 1 2 = -20 := by decide +kernel
    show _ ≤ int21 (ptype p q) (ptype r s) x x' y
    omega
  | 2, 1 =>
    have := (int21_bound h2 h1 x' x y').1
    have e : low 2 1 + asy 2 1 = -20 := by decide +kernel
    show _ ≤ int21 (ptype r s) (ptype p q) x' x y'
    omega
  | 1, b + 3 =>
    have e : low 1 (b + 3) ≤ ini (1 + (b + 3)) := by
      unfold low
      split
      · omega
      · have : b = 0 ∨ b = 1 := by omega
        rcases this with rfl | rfl <;> decide +kernel
    show _ ≤ mixed Params.mismatch1nI 1 (b + 3) (ptype p q) (ptype r s) x y x' y'
    unfold mixed
    rw [mm1n_eq h1, mm1n_eq h2]
    show _ ≤ ini (1 + (b + 3)) + asy 1 (b + 3) + _ + _
    omega
  | a + 3, 1 =>
    have e : low (a + 3) 1 ≤ ini (a + 3 + 1) := by
      unfold low
      split
      · omega
      · have : a = 0 ∨ a = 1 := by omega
        rcases this with rfl | rfl <;> decide +kernel
    show _ ≤ mixed Params.mismatch1nI (a + 3) 1 (ptype p q) (ptype r s) x y x' y'
    unfold mixed
    rw [mm1n_eq h1, mm1n_eq h2]
    show _ ≤ ini (a + 3 + 1) + asy (a + 3) 1 + _ + _
    omega
  | 2, 2 =>
    have := (int22_bound h1 h2 x y' x' y).1.1
    have e : low 2 2 + asy 2 2 = -260 := by decide +kernel
    show _ ≤ int22 (ptype p q) (ptype r s) x y' x' y
    omega
  | 2, 3 =>
    have g1 := (mm23_bound h1 x y).1
    have g2 := (mm23_bound h2 x' y').1
    have e : low 2 3 = -40 := by decide +kernel
    have e' : ini (2 + 3) = 200 := by decide +kernel
    show _ ≤ ini (2 + 3) + asy 2 3 + mismatch Params.mismatch23I (ptype p q) x y + mismatch Params.mismatch23I (ptype r s) x' y'
    omega
  | 3, 2 =>
    have g1 := (mm23_bound h1 x y).1
    have g2 := (mm23_bound h2 x' y').1
    have e : low 3 2 = -40 := by decide +kernel
    have e' : ini (3 + 2) = 200 := by decide +kernel
    show _ ≤ ini (3 + 2) + asy 3 2 + mismatch Params.mismatch23I (ptype p q) x y + mismatch Params.mismatch23I (ptype r s) x' y'
    omega
  | 2, b + 4 =>
    have g1 := (mmI_bound h1 x y).1
    have g2 := (mmI_bound h2 x' y').1
    have e : low 2 (b + 4) = ini (2 + (b + 4)) - 200 := by unfold low; rw [ite_eq_left (by omega)]
    show _ ≤ ini (2 + (b + 4)) + asy 2 (b + 4) + mismatch Params.mismatchI (ptype p q) x y + mismatch Params.mismatchI (ptype r s) x' y'
    omega
  | a + 4, 2 =>
    have g1 := (mmI_bound h1 x y).1
    have g2 := (mmI_bound h2 x' y').1
    have e : low (a + 4) 2 = ini (a + 4 + 2) - 200 := by unfold low; rw [ite_eq_left (by omega)]
    show _ ≤ ini (a + 4 + 2) + asy (a + 4) 2 + mismatch Params.mismatchI (ptype p q) x y + mismatch Params.mismatchI (ptype r s) x' y'
    omega
  | a + 3, b + 3 =>
    have g1 := (mmI_bound h1 x y).1
    have g2 := (mmI_bound h2 x' y').1
    have e : low (a + 3) (b + 3) = ini (a + 3 + (b + 3)) - 200 := by unfold low; rw [ite_eq_left (by omega)]
    have e2 : interiorT (a + 3) (b + 3) (ptype p q) (ptype r s) x y x' y' = ini (a + 3 + (b + 3)) + asy (a + 3) (b + 3) +
        mismatch Params.mismatchI (ptype p q) x y + mismatch Params.mismatchI (ptype r s) x' y' := by
      unfold interiorT; split <;> first | omega | rfl
    rw [e2]; omega

/-- The internal loops with a formula instead of a table, in exact form. -/
theorem generic_eq {a b : Nat} (ha : 3 ≤ a) (hb : 3 ≤ b) (t u : Nat) (x y x' y' : Base) :
    interiorT a b t u x y x' y' = ini (a + b) + asy a b + mismatch Params.mismatchI t x y + mismatch Params.mismatchI u x' y' := by
  unfold interiorT; split <;> first | omega | rfl

/-- **Upper bound for internal loops** with unpaired sites on both sides. -/
theorem inter_le (h1 : legalGU p q = true) (h2 : legalGU r s = true) {a b : Nat} (ha : 1 ≤ a) (hb : 1 ≤ b) (hab : 3 < a + b)
    (h22 : ¬ (a = 2 ∧ b = 2)) (x y x' y' : Base) : interiorT a b (ptype p q) (ptype r s) x y x' y' ≤
      ini (a + b) + asy a b + 70 * (weak (ptype p q) + weak (ptype r s)) := by
  have g1 := (mmI_bound h1 x y).2
  have g2 := (mmI_bound h2 x' y').2
  have f1 := (mm23_bound h1 x y).2
  have f2 := (mm23_bound h2 x' y').2
  have e1 := mm1n_eq h1 x y
  have e2 := mm1n_eq h2 x' y'
  have key : ∀ m, mismatch m (ptype p q) x y ≤ 70 * weak (ptype p q) → mismatch m (ptype r s) x' y' ≤ 70 * weak (ptype r s) →
      mixed m a b (ptype p q) (ptype r s) x y x' y' ≤ ini (a + b) + asy a b + 70 * (weak (ptype p q) + weak (ptype r s)) := by
    intro m a1 a2
    show ini (a + b) + asy a b + _ + _ ≤ _
    omega
  have k1 := key _ e1.le e2.le
  have k2 := key _ f1 f2
  have k3 := key _ g1 g2
  unfold interiorT
  split <;> first | omega | assumption

/-- Upper bounds for the loops with complete tables. -/
theorem inter_le3 (h1 : legalGU p q = true) (h2 : legalGU r s = true) {a b : Nat} (ha : 1 ≤ a) (hb : 1 ≤ b) (hab : a + b = 3)
    (x y x' y' : Base) : interiorT a b (ptype p q) (ptype r s) x y x' y' ≤ 370 := by
  rcases (show (a = 1 ∧ b = 2) ∨ (a = 2 ∧ b = 1) by omega) with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
  · exact (int21_bound h1 h2 x x' y).2
  · exact (int21_bound h2 h1 x' x y').2

theorem inter_le22 (h1 : legalGU p q = true) (h2 : legalGU r s = true) {a b : Nat} (ha : a = 2) (hb : b = 2)
    (x y x' y' : Base) : interiorT a b (ptype p q) (ptype r s) x y x' y' ≤ 430 := by
  subst ha hb; exact (int22_bound h1 h2 x y' x' y).1.2

theorem low_bulge1 {a b c d : Nat} (h : a + b + (c + d) = 1) : -300 ≤ low a b + asy a b + (low c d + asy c d) := by
  rcases (show (a = 1 ∧ b = 0 ∧ c = 0 ∧ d = 0) ∨ (a = 0 ∧ b = 1 ∧ c = 0 ∧ d = 0) ∨ (a = 0 ∧ b = 0 ∧ c = 1 ∧ d = 0) ∨
    (a = 0 ∧ b = 0 ∧ c = 0 ∧ d = 1) by omega) with ⟨rfl, rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl, rfl⟩ <;>
    decide +kernel

theorem low_bulges {a b c d : Nat} (h : (a = 1 ∧ b = 0 ∧ c = 0 ∧ d = 1) ∨ (a = 0 ∧ b = 1 ∧ c = 1 ∧ d = 0)) :
    0 ≤ low a b + asy a b + (low c d + asy c d) := by
  rcases h with ⟨rfl, rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl, rfl⟩ <;> decide +kernel

end Shapes

/-! ## Two interior loops -/

/-- The comparison by sizes. -/
theorem low_low {a b c d : Nat} (h1 : ¬ (a + b = 0 ∧ c + d = 0)) (h2 : ¬ (a + b = 0 ∧ c = 2 ∧ d = 2))
    (h3 : ¬ (c + d = 0 ∧ a = 2 ∧ b = 2)) (h4 : ¬ (a = 2 ∧ b = 2 ∧ c = 2 ∧ d = 2)) :
    ini (a + c + 1 + (b + d + 1)) ≤ low a b + low c d + 720 := by
  have big : ∀ a b, 6 ≤ a + b → low a b = ini (a + b) - 200 := by intro a b h; unfold low; rw [ite_eq_left h]
  have small : ∀ a b, a + b < 6 → -340 ≤ low a b := by
    intro a b h
    have key : allFrom (fun a => allFrom (fun b => decide (-340 ≤ low a b)) 6 0) 6 0 = true := by decide +kernel
    exact of_decide_eq_true (allFrom_spec (allFrom_spec key a (by omega) (by omega)) b (by omega) (by omega))
  rw [show a + c + 1 + (b + d + 1) = a + b + (c + d) + 2 by omega]
  by_cases g1 : 6 ≤ a + b
  · have e1 := big a b g1
    by_cases g2 : 6 ≤ c + d
    · have e2 := big c d g2
      have i1 := ini_ge g1
      have i2 := ini_ge g2
      rcases Nat.le_total (a + b) (c + d) with h | h
      · have := ini_grow g2 (show c + d ≤ a + b + (c + d) + 2 by omega) (by omega); omega
      · have := ini_grow g1 (show a + b ≤ a + b + (c + d) + 2 by omega) (by omega); omega
    · have e2 := small c d (by omega)
      have := ini_grow g1 (show a + b ≤ a + b + (c + d) + 2 by omega) (by omega); omega
  · by_cases g2 : 6 ≤ c + d
    · have e1 := small a b (by omega)
      have e2 := big c d g2
      have := ini_grow g2 (show c + d ≤ a + b + (c + d) + 2 by omega) (by omega); omega
    · have key : allFrom (fun a => allFrom (fun b => allFrom (fun c => allFrom (fun d =>
        decide (6 ≤ a + b) || decide (6 ≤ c + d) || (decide (a + b = 0) && decide (c + d = 0)) ||
        (decide (a + b = 0) && decide (c = 2) && decide (d = 2)) || (decide (c + d = 0) && decide (a = 2) && decide (b = 2)) ||
        (decide (a = 2) && decide (b = 2) && decide (c = 2) && decide (d = 2)) ||
        decide (ini (a + b + (c + d) + 2) ≤ low a b + low c d + 720)) 6 0) 6 0) 6 0) 6 0 = true := by decide +kernel
      have := allFrom_spec (allFrom_spec (allFrom_spec (allFrom_spec key a (by omega) (by omega)) b (by omega) (by omega)) c
        (by omega) (by omega)) d (by omega) (by omega)
      simp only [Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq] at this
      omega

section Merge
variable {p p' q q' r r' : Base}

/-- A stack next to a 1 × 1 loop. -/
theorem stack_11 (h1 : legalGU p p' = true) (h2 : legalGU q q' = true) (h3 : legalGU r r' = true) (x y : Base) :
    int22 (ptype p p') (ptype r' r) q x y q' ≤ table1 Params.stack (ptype p p') (ptype q' q) + int11 (ptype q q') (ptype r' r) x y + 720 ∧
    int22 (ptype p p') (ptype r' r) x q q' y ≤ int11 (ptype p p') (ptype q' q) x y + table1 Params.stack (ptype q q') (ptype r' r) + 720 := by
  have key : allPair (fun p p' => allPair fun q q' => allPair fun r r' => allB fun x => allB fun y =>
      decide (int22 (ptype p p') (ptype r' r) q x y q' ≤
        table1 Params.stack (ptype p p') (ptype q' q) + int11 (ptype q q') (ptype r' r) x y + 720) &&
      decide (int22 (ptype p p') (ptype r' r) x q q' y ≤
        int11 (ptype p p') (ptype q' q) x y + table1 Params.stack (ptype q q') (ptype r' r) + 720)) = true := by decide +kernel
  simpa using allB_spec (allB_spec (allPair_spec (allPair_spec (allPair_spec key h1) h2) h3) x) y

/-- The mismatch of a pair with the letters of the next pair, against the stack. -/
theorem mm_stack (h1 : legalGU p p' = true) (h2 : legalGU q q' = true) :
    mismatch Params.mismatchI (ptype p p') q q' ≤ table1 Params.stack (ptype p p') (ptype q' q) + 340 ∧
    mismatch Params.mismatchI (ptype p p') q q' ≤ table1 Params.stack (ptype q' q) (ptype p p') + 340 := by
  have key : allPair (fun p p' => allPair fun q q' =>
      decide (mismatch Params.mismatchI (ptype p p') q q' ≤ table1 Params.stack (ptype p p') (ptype q' q) + 340) &&
      decide (mismatch Params.mismatchI (ptype p p') q q' ≤ table1 Params.stack (ptype q' q) (ptype p p') + 340)) = true := by
    decide +kernel
  simpa using allPair_spec (allPair_spec key h1) h2

end Merge

variable {f : Nat → Base}

/-- The letter of an internal loop next to a pair. -/
theorem interiorE_shape (f : Nat → Base) {i j k l a b : Nat} (hk : k = i + 1 + a) (hj : j = l + 1 + b) :
    interiorE f i j k l = interiorT a b (ptype (f i) (f j)) (ptype (f l) (f k)) (f (i + 1)) (f (j - 1)) (f (l + 1)) (f (k - 1)) := by
  unfold interiorE
  rw [show k - (i + 1) = a by omega, show j - (l + 1) = b by omega]

set_option maxHeartbeats 1000000 in
/-- **Opening the pair between two interior loops costs at most 720 dcal/mol.** -/
theorem merge_interior (f : Nat → Base) {i j k l k' l' : Nat} (h1 : i < k) (h2 : k < k') (h3 : k' < l') (h4 : l' < l) (h5 : l < j)
    (p1 : legalGU (f i) (f j) = true) (p2 : legalGU (f k) (f l) = true) (p3 : legalGU (f k') (f l') = true) :
    interiorE f i j k' l' ≤ interiorE f i j k l + interiorE f k l k' l' + 720 := by
  obtain ⟨a, rfl⟩ : ∃ a, k = i + 1 + a := ⟨k - (i + 1), by omega⟩
  obtain ⟨b, rfl⟩ : ∃ b, j = l + 1 + b := ⟨j - (l + 1), by omega⟩
  obtain ⟨c, rfl⟩ : ∃ c, k' = i + 1 + a + 1 + c := ⟨k' - (i + 1 + a + 1), by omega⟩
  obtain ⟨d, rfl⟩ : ∃ d, l = l' + 1 + d := ⟨l - (l' + 1), by omega⟩
  rw [interiorE_shape f (a := a) (b := b) rfl rfl, interiorE_shape f (a := c) (b := d) rfl rfl,
    interiorE_shape f (a := a + c + 1) (b := b + d + 1) (by omega) (by omega)]
  have q2 := legal_swap p2
  have q3 := legal_swap p3
  by_cases s0 : a + b = 0 ∧ c + d = 0
  · obtain ⟨rfl, rfl, rfl, rfl⟩ : a = 0 ∧ b = 0 ∧ c = 0 ∧ d = 0 := by omega
    exact open_cost _ _ _ _ _ _ p1 p2 p3
  by_cases s1 : a + b = 0 ∧ c = 1 ∧ d = 1
  · obtain ⟨rfl, rfl, rfl, rfl⟩ : a = 0 ∧ b = 0 ∧ c = 1 ∧ d = 1 := by omega
    exact (stack_11 p1 p2 p3 _ _).1
  by_cases s2 : c + d = 0 ∧ a = 1 ∧ b = 1
  · obtain ⟨rfl, rfl, rfl, rfl⟩ : a = 1 ∧ b = 1 ∧ c = 0 ∧ d = 0 := by omega
    exact (stack_11 p1 p2 p3 _ _).2
  by_cases s3 : a + b = 0 ∧ c = 2 ∧ d = 2
  · obtain ⟨rfl, rfl, rfl, rfl⟩ : a = 0 ∧ b = 0 ∧ c = 2 ∧ d = 2 := by omega
    rw [generic_eq (by omega) (by omega)]
    have m1 := (mm_stack p1 p2).1
    have m2 := (int22_bound p2 q3 (f (i + 1 + 0 + 1)) (f (i + 1 + 0 + 1 + 2 - 1)) (f (l' + 1)) (f (l' + 1 + 2 - 1))).2.2
    have e : ini (0 + 2 + 1 + (0 + 2 + 1)) + asy (0 + 2 + 1) (0 + 2 + 1) = 200 := by decide +kernel
    rw [e]
    show 200 + mismatch Params.mismatchI _ (f (i + 1)) (f (l' + 1 + 2)) + mismatch Params.mismatchI _ (f (l' + 1)) (f (i + 1 + 0 + 1 + 1)) ≤
      table1 Params.stack _ _ + int22 _ _ _ _ _ _ + 720
    have m1' : mismatch Params.mismatchI (ptype (f i) (f (l' + 1 + 2 + 1 + 0))) (f (i + 1)) (f (l' + 1 + 2)) ≤ _ := m1
    have m2' : mismatch Params.mismatchI (ptype (f l') (f (i + 1 + 0 + 1 + 2))) (f (l' + 1)) (f (i + 1 + 0 + 1 + 1)) ≤ _ := m2
    omega
  by_cases s4 : c + d = 0 ∧ a = 2 ∧ b = 2
  · obtain ⟨rfl, rfl, rfl, rfl⟩ : a = 2 ∧ b = 2 ∧ c = 0 ∧ d = 0 := by omega
    rw [generic_eq (by omega) (by omega)]
    have m1 := (mm_stack q3 q2).2
    have m2 := (int22_bound p1 q2 (f (i + 1)) (f (i + 1 + 2 - 1)) (f (l' + 1 + 0 + 1)) (f (l' + 1 + 0 + 1 + 2 - 1))).2.1
    have e : ini (2 + 0 + 1 + (2 + 0 + 1)) + asy (2 + 0 + 1) (2 + 0 + 1) = 200 := by decide +kernel
    rw [e]
    show 200 + mismatch Params.mismatchI _ (f (i + 1)) (f (l' + 1 + 0 + 1 + 1)) + mismatch Params.mismatchI _ (f (l' + 1)) (f (i + 1 + 2)) ≤
      int22 _ _ _ _ _ _ + table1 Params.stack _ _ + 720
    have m1' : mismatch Params.mismatchI (ptype (f l') (f (i + 1 + 2 + 1 + 0))) (f (l' + 1)) (f (i + 1 + 2)) ≤ _ := m1
    have m2' : mismatch Params.mismatchI (ptype (f i) (f (l' + 1 + 0 + 1 + 2))) (f (i + 1)) (f (l' + 1 + 0 + 1 + 1)) ≤ _ := m2
    omega
  by_cases s5 : a = 2 ∧ b = 2 ∧ c = 2 ∧ d = 2
  · obtain ⟨rfl, rfl, rfl, rfl⟩ := s5
    rw [generic_eq (by omega) (by omega)]
    have m1 := (int22_bound p1 q2 (f (i + 1)) (f (i + 1 + 2 - 1)) (f (l' + 1 + 2 + 1)) (f (l' + 1 + 2 + 1 + 2 - 1))).2.1
    have m2 := (int22_bound p2 q3 (f (i + 1 + 2 + 1)) (f (i + 1 + 2 + 1 + 2 - 1)) (f (l' + 1)) (f (l' + 1 + 2 - 1))).2.2
    have e : ini (2 + 2 + 1 + (2 + 2 + 1)) + asy (2 + 2 + 1) (2 + 2 + 1) = 250 := by decide +kernel
    rw [e]
    show 250 + mismatch Params.mismatchI _ (f (i + 1)) (f (l' + 1 + 2 + 1 + 1)) + mismatch Params.mismatchI _ (f (l' + 1)) (f (i + 1 + 2 + 1 + 1)) ≤
      int22 _ _ _ _ _ _ + int22 _ _ _ _ _ _ + 720
    have m1' : mismatch Params.mismatchI (ptype (f i) (f (l' + 1 + 2 + 1 + 2))) (f (i + 1)) (f (l' + 1 + 2 + 1 + 1)) ≤ _ := m1
    have m2' : mismatch Params.mismatchI (ptype (f l') (f (i + 1 + 2 + 1 + 2))) (f (l' + 1)) (f (i + 1 + 2 + 1 + 1)) ≤ _ := m2
    omega
  -- the other shapes: bounds by sizes
  have g1 := inter_ge p1 q2 a b (f (i + 1)) (f (l' + 1 + d + 1 + b - 1)) (f (l' + 1 + d + 1)) (f (i + 1 + a - 1))
  have g2 := inter_ge p2 q3 c d (f (i + 1 + a + 1)) (f (l' + 1 + d - 1)) (f (l' + 1)) (f (i + 1 + a + 1 + c - 1))
  have w1 := weak_nonneg (ptype (f i) (f (l' + 1 + d + 1 + b)))
  have w2 := weak_nonneg (ptype (f (l' + 1 + d)) (f (i + 1 + a)))
  have w3 := weak_nonneg (ptype (f (i + 1 + a)) (f (l' + 1 + d)))
  have w4 := weak_nonneg (ptype (f l') (f (i + 1 + a + 1 + c)))
  by_cases t1 : a + c + 1 + (b + d + 1) = 3
  · -- stack and bulge of one site
    have hb := inter_le3 p1 q3 (a := a + c + 1) (b := b + d + 1) (by omega) (by omega) t1 (f (i + 1)) (f (l' + 1 + d + 1 + b - 1))
      (f (l' + 1)) (f (i + 1 + a + 1 + c - 1))
    have hl := low_bulge1 (a := a) (b := b) (c := c) (d := d) (by omega)
    omega
  by_cases t2 : a + c + 1 = 2 ∧ b + d + 1 = 2
  · -- two bulges of one site on different sides
    have hb := inter_le22 p1 q3 t2.1 t2.2 (f (i + 1)) (f (l' + 1 + d + 1 + b - 1)) (f (l' + 1)) (f (i + 1 + a + 1 + c - 1))
    have hl := low_bulges (a := a) (b := b) (c := c) (d := d) (by omega)
    omega
  have hu := inter_le p1 q3 (a := a + c + 1) (b := b + d + 1) (by omega) (by omega) (by omega) t2 (f (i + 1))
    (f (l' + 1 + d + 1 + b - 1)) (f (l' + 1)) (f (i + 1 + a + 1 + c - 1))
  have hll := low_low (a := a) (b := b) (c := c) (d := d) s0 s3 s4 s5
  have has := asy_add a b c d
  omega

/-! ## An interior loop and a hairpin loop -/

theorem lookup_mem {α β : Type} [BEq α] [LawfulBEq α] : ∀ {l : List (α × β)} {a : α} {b : β}, l.lookup a = some b → (a, b) ∈ l
  | [], _, _, h => by simp at h
  | (x, y) :: l, a, b, h => by
    rw [List.lookup_cons] at h
    split at h
    · rename_i e
      obtain rfl := beq_iff_eq.1 e
      simp only [Option.some.injEq] at h
      subst h; exact List.mem_cons_self ..
    · exact List.mem_cons_of_mem _ (lookup_mem h)

theorem letters_length (f : Nat → Base) : ∀ c i, (letters f c i).length = c
  | 0, _ => rfl
  | c + 1, i => by simp [letters, letters_length f c]

theorem letters_get (f : Nat → Base) : ∀ c i k, k < c → (letters f c i).getD k .A = f (i + k)
  | 0, _, _, h => by omega
  | c + 1, i, 0, _ => by simp [letters]
  | c + 1, i, k + 1, h => by
    simp only [letters, List.getD_cons_succ]
    rw [letters_get f c (i + 1) k (by omega), show i + 1 + k = i + (k + 1) by omega]

theorem mmH_bound {p q : Base} (h : legalGU p q = true) (x y : Base) :
    -250 + 100 * weak (ptype p q) ≤ mismatch Params.mismatchH (ptype p q) x y ∧ mismatch Params.mismatchH (ptype p q) x y ≤ 20 := by
  have key : allPair (fun p q => allB fun x => allB fun y =>
      decide (-250 + 100 * weak (ptype p q) ≤ mismatch Params.mismatchH (ptype p q) x y) &&
      decide (mismatch Params.mismatchH (ptype p q) x y ≤ 20)) = true := by decide +kernel
  simpa using allB_spec (allB_spec (allPair_spec key h) x) y

/-- Special loops, by their closing pair. -/
theorem special_bound {i j : Nat} (h4 : i + 4 ≤ j) {e : Int} (h : special f i j = some e) :
    250 - 70 * weak (ptype (f i) (f j)) ≤ e ∧ e ≤ inh (j - (i + 1)) + 150 ∧ (j = i + 7 → e ≤ 360) ∧ j ≤ i + 7 := by
  have key : Params.special.all (fun s => decide (250 - 70 * weak (ptype (s.1.getD 0 .A) (s.1.getD (s.1.length - 1) .A)) ≤ s.2) &&
      decide (s.2 ≤ inh (s.1.length - 2) + 150) && decide (s.1.length = 8 → s.2 ≤ 360)) = true := by decide +kernel
  unfold special at h
  split at h
  · rename_i hj
    have := List.all_eq_true.1 key _ (lookup_mem h)
    simp only [Bool.and_eq_true, decide_eq_true_eq, letters_length] at this
    rw [letters_get f _ _ _ (by omega), letters_get f _ _ _ (by omega), Nat.add_zero, show i + (j + 1 - i - 1) = j by omega,
      show j + 1 - i - 2 = j - (i + 1) by omega] at this
    exact ⟨this.1.1, this.1.2, fun hj => this.2 (by omega), by omega⟩
  · simp at h

/-- **Bounds for hairpin loops.** -/
theorem hairpin_bound {i j : Nat} (h4 : i + 4 ≤ j) (hp : legalGU (f i) (f j) = true) :
    250 - 70 * weak (ptype (f i) (f j)) ≤ hairpinE f i j ∧ (i + 8 ≤ j → inh (j - (i + 1)) - 250 ≤ hairpinE f i j) ∧
    (i + 6 ≤ j → hairpinE f i j ≤ inh (j - (i + 1)) + 20) := by
  have hw := weak_nonneg (ptype (f i) (f j))
  have hw' := weak_le (ptype (f i) (f j))
  unfold hairpinE
  split
  · rename_i e he
    obtain ⟨h1, h2, h3, h5⟩ := special_bound h4 he
    refine ⟨h1, fun h => by omega, fun h => ?_⟩
    have hs : j = i + 7 := by
      unfold special at he
      split at he
      · omega
      · simp at he
    have := h3 hs
    have := inh_ge (l := j - (i + 1)) (by omega)
    omega
  · have hi := inh_ge (l := j - (i + 1)) (by omega)
    have hm := mmH_bound hp (f (i + 1)) (f (j - 1))
    have ht := terminal_eq (ptype (f i) (f j))
    have e0 : initiation Params.hairpin (j - (i + 1)) = inh (j - (i + 1)) := rfl
    refine ⟨?_, fun h => ?_, fun h => ?_⟩
    · split <;> omega
    · rw [ite_eq_right (by omega)]; omega
    · rw [ite_eq_right (by omega)]; omega

/-- **Opening the closing pair of a hairpin loop inside an interior loop costs at most 720 dcal/mol.** -/
theorem merge_hairpin (f : Nat → Base) {i j k l : Nat} (h1 : i < k) (h2 : k + 4 ≤ l) (h3 : l < j)
    (p1 : legalGU (f i) (f j) = true) (p2 : legalGU (f k) (f l) = true) :
    hairpinE f i j ≤ interiorE f i j k l + hairpinE f k l + 720 := by
  obtain ⟨a, rfl⟩ : ∃ a, k = i + 1 + a := ⟨k - (i + 1), by omega⟩
  obtain ⟨b, rfl⟩ : ∃ b, j = l + 1 + b := ⟨j - (l + 1), by omega⟩
  obtain ⟨h, rfl⟩ : ∃ h, l = i + 1 + a + 1 + h := ⟨l - (i + 1 + a + 1), by omega⟩
  rw [interiorE_shape f (a := a) (b := b) rfl rfl]
  have q2 := legal_swap p2
  have hu := (hairpin_bound (f := f) (i := i) (j := i + 1 + a + 1 + h + 1 + b) (by omega) p1).2.2 (by omega)
  obtain ⟨hl1, hl2, _⟩ := hairpin_bound (f := f) (i := i + 1 + a) (j := i + 1 + a + 1 + h) (by omega) p2
  have g1 := inter_ge p1 q2 a b (f (i + 1)) (f (i + 1 + a + 1 + h + 1 + b - 1)) (f (i + 1 + a + 1 + h + 1)) (f (i + 1 + a - 1))
  rw [weak_swap p2] at g1
  have w1 := weak_nonneg (ptype (f i) (f (i + 1 + a + 1 + h + 1 + b)))
  have w2 := weak_nonneg (ptype (f (i + 1 + a)) (f (i + 1 + a + 1 + h)))
  have has := asy_nonneg a b
  rw [show i + 1 + a + 1 + h + 1 + b - (i + 1) = a + b + h + 2 by omega] at hu
  rw [show i + 1 + a + 1 + h - (i + 1 + a + 1) = h by omega] at hl2
  by_cases h7 : 7 ≤ h
  · have hl2 := hl2 (by omega)
    have hh := inh_ge (l := h) (by omega)
    suffices H : inh (a + b + h + 2) ≤ low a b + inh h + 450 by omega
    by_cases h6 : 6 ≤ a + b
    · have e1 : low a b = ini (a + b) - 200 := by unfold low; rw [ite_eq_left h6]
      have i1 := ini_ge h6
      rcases Nat.le_total (a + b) h with hc | hc
      · have := inh_grow h7 (show h ≤ a + b + h + 2 by omega) (by omega); omega
      · have := inh_ini h6 (show a + b ≤ a + b + h + 2 by omega) (by omega); omega
    · have := inh_step (l := h) (s := a + b + 2) h7 (by omega) (by omega)
      rw [show h + (a + b + 2) = a + b + h + 2 by omega] at this
      have key : allFrom (fun a => allFrom (fun b => decide (6 ≤ a + b) ||
        decide ((if a + b + 2 = 2 then 100 else 150) ≤ low a b + 450)) 6 0) 6 0 = true := by decide +kernel
      have := allFrom_spec (allFrom_spec key a (by omega) (by omega)) b (by omega) (by omega)
      simp only [Bool.or_eq_true, decide_eq_true_eq] at this
      omega
  · suffices H : inh (a + b + h + 2) ≤ low a b + 950 by omega
    by_cases h6 : 6 ≤ a + b
    · have e1 : low a b = ini (a + b) - 200 := by unfold low; rw [ite_eq_left h6]
      have := inh_ini h6 (show a + b ≤ a + b + h + 2 by omega) (by omega); omega
    · have key : allFrom (fun a => allFrom (fun b => allFrom (fun h => decide (6 ≤ a + b) ||
        decide (inh (a + b + h + 2) ≤ low a b + 950)) 4 3) 6 0) 6 0 = true := by decide +kernel
      have := allFrom_spec (allFrom_spec (allFrom_spec key a (by omega) (by omega)) b (by omega) (by omega)) h (by omega) (by omega)
      simp only [Bool.or_eq_true, decide_eq_true_eq] at this
      omega

end Tier1
