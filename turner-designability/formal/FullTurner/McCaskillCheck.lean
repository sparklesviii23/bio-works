/-
Integer certificates for bounds on the partition function.

All tables hold natural numbers in units of `2^-64`.  `wUB e` and `wLB e` are the Boltzmann weight of `e` in this unit,
rounded up and down.  The kernel checks the McCaskill inequalities in integer arithmetic; `upper_of_check` and
`lower_of_check` transfer them to the real numbers.
Author: Pomirleanu Vlad-Andrei
-/
import FullTurner.McCaskillSound
import FullTurner.Weights
namespace FullTurner
open Turner (Base SS site allFrom allFrom_spec)

/-! ## Weights as integers -/

/-- The unit of all tables is `1 / unit`. -/
def unit : Nat := 18446744073709551616

theorem unit_pos : (0 : ℝ) < unit := by unfold unit; norm_num

/-- Boltzmann weight of `e`, rounded up. -/
def rawUB (e : Int) : Nat :=
  if 0 ≤ e then unit * 2 ^ (100 * e.toNat) / stepNum ^ e.toNat + 1
  else unit * (stepNum + 1) ^ (-e).toNat / 2 ^ (100 * (-e).toNat) + 1

/-- Boltzmann weight of `e`, rounded down. -/
def rawLB (e : Int) : Nat :=
  if 0 ≤ e then unit * 2 ^ (100 * e.toNat) / (stepNum + 1) ^ e.toNat
  else unit * stepNum ^ (-e).toNat / 2 ^ (100 * (-e).toNat)

private theorem div_up (a b : Nat) (hb : 0 < b) : (a : ℝ) / b ≤ (a / b + 1 : Nat) := by
  rw [div_le_iff₀ (by exact_mod_cast hb), mul_comm]
  exact_mod_cast (Nat.lt_mul_div_succ a hb).le

private theorem div_down (a b : Nat) (hb : 0 < b) : ((a / b : Nat) : ℝ) ≤ (a : ℝ) / b := by
  rw [le_div_iff₀ (by exact_mod_cast hb)]
  exact_mod_cast Nat.div_mul_le_self a b

theorem rawUB_spec (e : Int) : boltz e * unit ≤ rawUB e := by
  refine le_trans (mul_le_mul_of_nonneg_right (boltz_le_UB e) unit_pos.le) ?_
  unfold rawUB boltzUB
  split
  · refine le_trans (le_of_eq ?_) (div_up _ _ (pow_pos (by decide) _))
    unfold stepLo; push_cast; rw [div_pow, inv_div, ← pow_mul]; ring
  · refine le_trans (le_of_eq ?_) (div_up _ _ (pow_pos (by decide) _))
    unfold stepHi; push_cast; rw [div_pow, ← pow_mul]; ring

theorem rawLB_spec (e : Int) : rawLB e ≤ boltz e * unit := by
  refine le_trans ?_ (mul_le_mul_of_nonneg_right (boltz_ge_LB e) unit_pos.le)
  unfold rawLB boltzLB
  split
  · refine le_trans (div_down _ _ (pow_pos (by decide) _)) (le_of_eq ?_)
    unfold stepHi; push_cast; rw [div_pow, inv_div, ← pow_mul]; ring
  · refine le_trans (div_down _ _ (pow_pos (by decide) _)) (le_of_eq ?_)
    unfold stepLo; push_cast; rw [div_pow, ← pow_mul]; ring

/-- Table lookup. -/
def weight (q : Nat) : Nat := weightTable.getD (q / 16) 0 >>> (96 * (q % 16)) % 79228162514264337593543950336

set_option maxRecDepth 100000 in
theorem weight_spec : ∀ q : Nat, q < 208 → rawUB (10 * q - 600) ≤ weight q ∧ weight q ≤ rawLB (10 * q - 600) + 1 := by
  have h : allFrom (fun q : Nat => decide (rawUB (10 * q - 600) ≤ weight q) && decide (weight q ≤ rawLB (10 * q - 600) + 1)) 208 0 = true := by
    decide +kernel
  intro q hq
  simpa using allFrom_spec h q (by omega) (by omega)

/-- Upper bound for the Boltzmann weight, from the table (energies are rounded down to multiples of 10). -/
def wUB (e : Int) : Nat := if -600 ≤ e ∧ e < 1480 then weight ((e + 600).toNat / 10) else rawUB e

/-- Lower bound for the Boltzmann weight, from the table (energies are rounded up to multiples of 10). -/
def wLB (e : Int) : Nat := if -600 ≤ e ∧ e < 1470 then weight ((e + 609).toNat / 10) - 1 else rawLB e

theorem wUB_spec (e : Int) : boltz e * unit ≤ wUB e := by
  unfold wUB
  split
  · rename_i h
    obtain ⟨k, hk⟩ := Int.eq_ofNat_of_zero_le (show 0 ≤ e + 600 by omega)
    rw [hk, Int.toNat_natCast]
    have h1 := (weight_spec (k / 10) (by omega)).1
    have h2 := rawUB_spec (10 * (k / 10 : Nat) - 600)
    have h3 : boltz e ≤ boltz (10 * (k / 10 : Nat) - 600) := boltz_le_iff.2 (by omega)
    exact (mul_le_mul_of_nonneg_right h3 unit_pos.le).trans (h2.trans (by exact_mod_cast h1))
  · exact rawUB_spec e

theorem wLB_spec (e : Int) : wLB e ≤ boltz e * unit := by
  unfold wLB
  split
  · rename_i h
    obtain ⟨k, hk⟩ := Int.eq_ofNat_of_zero_le (show 0 ≤ e + 609 by omega)
    rw [hk, Int.toNat_natCast]
    have h1 := (weight_spec (k / 10) (by omega)).2
    have h2 := rawLB_spec (10 * (k / 10 : Nat) - 600)
    have h3 : boltz (10 * (k / 10 : Nat) - 600) ≤ boltz e := boltz_le_iff.2 (by omega)
    have h4 : weight (k / 10) - 1 ≤ rawLB (10 * (k / 10 : Nat) - 600) := by omega
    exact ((by exact_mod_cast h4 : ((weight (k / 10) - 1 : Nat) : ℝ) ≤ _).trans h2).trans
      (mul_le_mul_of_nonneg_right h3 unit_pos.le)
  · exact rawLB_spec e

/-! ## Integer tables -/

/-- Tables in units of `1 / unit`. -/
structure NCert where
  V : Nat → Nat → Nat
  R : Nat → Nat → Nat → Nat
  W : Nat → Nat

/-- `f s + … + f (s+c-1)`, evaluated by the kernel. -/
def sumN (f : Nat → Nat) : Nat → Nat → Nat
  | 0, _ => 0
  | c + 1, s => f s + sumN f c (s + 1)

theorem sumN_cast (f : Nat → Nat) : ∀ c s, ((sumN f c s : Nat) : ℝ) = sumR (fun k => (f k : ℝ)) c s
  | 0, _ => by simp [sumN, sumR]
  | c + 1, s => by simp only [sumN, sumR, Nat.cast_add, sumN_cast f c (s + 1)]

/-- Right-hand side of the recursion for a pair, in units of `1 / unit²`. -/
def pairSum (w : Int → Nat) (L : Loops) (c : NCert) (i j : Nat) : Nat :=
  w (L.hairpin i j) * unit +
  sumN (fun k => sumN (fun l => bif L.pair k l then w (L.interior i j k l) * c.V k l else 0) (j - (k + 1)) (k + 1))
    (j - (i + 1)) (i + 1) +
  w (L.mlClose i j) * c.R 2 (i + 1) j

/-- Right-hand side of the recursion for a loop, in units of `1 / unit³`. -/
def rowSum (w : Int → Nat) (L : Loops) (V : Nat → Nat → Nat) (d : Ctx) (t : Nat → Nat → Nat) (e m i : Nat) : Nat :=
  w d.u * t m (i + 1) * unit +
  sumN (fun k => bif L.pair i k then w (d.br i k) * V i k * t (m - 1) (k + 1) else 0) (e - (i + 1)) (i + 1)

/-- The McCaskill inequalities for upper bounds. -/
def upperCheck (L : Loops) (n : Nat) (c : NCert) : Bool :=
  allFrom (fun i => allFrom (fun j => !L.pair i j || Nat.ble (pairSum wUB L c i j) (c.V i j * unit)) (n - (i + 1)) (i + 1)) n 0 &&
  (allFrom (fun e => Nat.ble unit (c.R 0 e e) && allFrom (fun i => allFrom (fun m =>
    Nat.ble (rowSum wUB L c.V L.mlCtx (fun m i => c.R m i e) e m i) (c.R m i e * (unit * unit))) 3 0) e 0) (n + 1) 0 &&
  (Nat.ble unit (c.W n) && allFrom (fun i =>
    Nat.ble (rowSum wUB L c.V L.extCtx (fun _ i => c.W i) n 0 i) (c.W i * (unit * unit))) n 0))

/-- The McCaskill inequalities for lower bounds. -/
def lowerCheck (L : Loops) (n : Nat) (c : NCert) : Bool :=
  allFrom (fun i => allFrom (fun j => !L.pair i j || Nat.ble (c.V i j * unit) (pairSum wLB L c i j)) (n - (i + 1)) (i + 1)) n 0 &&
  (allFrom (fun e => Nat.ble (c.R 0 e e) unit && Nat.ble (c.R 1 e e + c.R 2 e e) 0 && allFrom (fun i => allFrom (fun m =>
    Nat.ble (c.R m i e * (unit * unit)) (rowSum wLB L c.V L.mlCtx (fun m i => c.R m i e) e m i)) 3 0) e 0) (n + 1) 0 &&
  (Nat.ble (c.W n) unit && allFrom (fun i =>
    Nat.ble (c.W i * (unit * unit)) (rowSum wLB L c.V L.extCtx (fun _ i => c.W i) n 0 i)) n 0))

section Sound
variable {L : Loops} {n : Nat} {c : NCert}

/-- A table entry as a real number. -/
noncomputable def real (a : Nat) : ℝ := (a : ℝ) / unit

theorem real_nonneg (a : Nat) : 0 ≤ real a := div_nonneg (Nat.cast_nonneg _) unit_pos.le

private theorem term2 (x : ℝ) (v : Nat) : x * real v = x * unit * v / (unit * unit) := by
  unfold real; field_simp [unit_pos.ne']

private theorem term3 (x : ℝ) (v t : Nat) : x * real v * real t = x * unit * v * t / (unit * unit * unit) := by
  unfold real; field_simp [unit_pos.ne']

theorem pair_upper {i j : Nat} (h : pairSum wUB L c i j ≤ c.V i j * unit) : boltz (L.hairpin i j) +
    sumR (fun k => sumR (fun l => if L.pair k l = true then boltz (L.interior i j k l) * real (c.V k l) else 0) (j - (k + 1)) (k + 1))
      (j - (i + 1)) (i + 1) + boltz (L.mlClose i j) * real (c.R 2 (i + 1) j) ≤ real (c.V i j) := by
  have hu := unit_pos
  have h' : ((pairSum wUB L c i j : Nat) : ℝ) ≤ (c.V i j : ℝ) * unit := by exact_mod_cast h
  have h2 : real (c.V i j) = (c.V i j : ℝ) * unit / (unit * unit) := by unfold real; field_simp [hu.ne']
  rw [h2]
  refine le_trans ?_ (div_le_div_of_nonneg_right h' (mul_nonneg hu.le hu.le))
  unfold pairSum
  push_cast
  rw [sumN_cast, add_div, add_div]
  refine add_le_add (add_le_add ?_ ?_) ?_
  · have := wUB_spec (L.hairpin i j)
    rw [mul_div_mul_right _ _ hu.ne', le_div_iff₀ hu]; exact this
  · rw [div_eq_inv_mul, sumR_mul]
    refine sumR_le fun k _ _ => ?_
    rw [sumN_cast, sumR_mul]
    refine sumR_le fun l _ _ => ?_
    by_cases hp : L.pair k l = true
    · simp only [hp, ite_true, Bool.cond_true]
      rw [term2, ← div_eq_inv_mul]
      push_cast
      exact div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_right (wUB_spec _) (Nat.cast_nonneg _)) (mul_nonneg hu.le hu.le)
    · simp [hp]
  · rw [term2]
    exact div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_right (wUB_spec _) (Nat.cast_nonneg _)) (mul_nonneg hu.le hu.le)

theorem pair_lower {i j : Nat} (h : c.V i j * unit ≤ pairSum wLB L c i j) : real (c.V i j) ≤ boltz (L.hairpin i j) +
    sumR (fun k => sumR (fun l => if L.pair k l = true then boltz (L.interior i j k l) * real (c.V k l) else 0) (j - (k + 1)) (k + 1))
      (j - (i + 1)) (i + 1) + boltz (L.mlClose i j) * real (c.R 2 (i + 1) j) := by
  have hu := unit_pos
  have h' : (c.V i j : ℝ) * unit ≤ ((pairSum wLB L c i j : Nat) : ℝ) := by exact_mod_cast h
  have h2 : real (c.V i j) = (c.V i j : ℝ) * unit / (unit * unit) := by unfold real; field_simp [hu.ne']
  rw [h2]
  refine le_trans (div_le_div_of_nonneg_right h' (mul_nonneg hu.le hu.le)) ?_
  unfold pairSum
  push_cast
  rw [sumN_cast, add_div, add_div]
  refine add_le_add (add_le_add ?_ ?_) ?_
  · have := wLB_spec (L.hairpin i j)
    rw [mul_div_mul_right _ _ hu.ne', div_le_iff₀ hu]; exact this
  · rw [div_eq_inv_mul, sumR_mul]
    refine sumR_le fun k _ _ => ?_
    rw [sumN_cast, sumR_mul]
    refine sumR_le fun l _ _ => ?_
    by_cases hp : L.pair k l = true
    · simp only [hp, ite_true, Bool.cond_true]
      rw [term2, ← div_eq_inv_mul]
      push_cast
      exact div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_right (wLB_spec _) (Nat.cast_nonneg _)) (mul_nonneg hu.le hu.le)
    · simp [hp]
  · rw [term2]
    exact div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_right (wLB_spec _) (Nat.cast_nonneg _)) (mul_nonneg hu.le hu.le)

private theorem row_cast (w : Int → Nat) (V : Nat → Nat → Nat) (d : Ctx) (t : Nat → Nat → Nat) (e m i : Nat) :
    ((rowSum w L V d t e m i : Nat) : ℝ) / (unit * unit * unit) =
    (w d.u : ℝ) / unit * real (t m (i + 1)) + sumR (fun k => if L.pair i k = true then
      (w (d.br i k) : ℝ) / unit * real (V i k) * real (t (m - 1) (k + 1)) else 0) (e - (i + 1)) (i + 1) := by
  have hu := unit_pos
  unfold rowSum
  push_cast
  rw [sumN_cast, add_div]
  congr 1
  · unfold real; field_simp [hu.ne']
  · rw [div_eq_inv_mul, sumR_mul]
    refine sumR_congr fun k _ _ => ?_
    by_cases hp : L.pair i k = true
    · simp only [hp, ite_true, Bool.cond_true]; unfold real; push_cast; field_simp [hu.ne']
    · simp [hp]

theorem row_upper {V : Nat → Nat → Nat} {d : Ctx} {t : Nat → Nat → Nat} {e m i : Nat}
    (h : rowSum wUB L V d t e m i ≤ t m i * (unit * unit)) : boltz d.u * real (t m (i + 1)) +
    sumR (fun k => if L.pair i k = true then boltz (d.br i k) * real (V i k) * real (t (m - 1) (k + 1)) else 0)
      (e - (i + 1)) (i + 1) ≤ real (t m i) := by
  have hu := unit_pos
  have h' : ((rowSum wUB L V d t e m i : Nat) : ℝ) ≤ (t m i : ℝ) * (unit * unit) := by exact_mod_cast h
  have h2 : real (t m i) = (t m i : ℝ) * (unit * unit) / (unit * unit * unit) := by unfold real; field_simp [hu.ne']
  have hb : ∀ e, boltz e ≤ (wUB e : ℝ) / unit := fun e => (le_div_iff₀ hu).2 (wUB_spec e)
  rw [h2]
  refine le_trans ?_ (div_le_div_of_nonneg_right h' (by positivity))
  rw [row_cast]
  refine add_le_add (mul_le_mul_of_nonneg_right (hb _) (real_nonneg _)) (sumR_le fun k _ _ => ?_)
  split
  · exact mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_right (hb _) (real_nonneg _)) (real_nonneg _)
  · exact le_rfl

theorem row_lower {V : Nat → Nat → Nat} {d : Ctx} {t : Nat → Nat → Nat} {e m i : Nat}
    (h : t m i * (unit * unit) ≤ rowSum wLB L V d t e m i) : real (t m i) ≤ boltz d.u * real (t m (i + 1)) +
    sumR (fun k => if L.pair i k = true then boltz (d.br i k) * real (V i k) * real (t (m - 1) (k + 1)) else 0)
      (e - (i + 1)) (i + 1) := by
  have hu := unit_pos
  have h' : (t m i : ℝ) * (unit * unit) ≤ ((rowSum wLB L V d t e m i : Nat) : ℝ) := by exact_mod_cast h
  have h2 : real (t m i) = (t m i : ℝ) * (unit * unit) / (unit * unit * unit) := by unfold real; field_simp [hu.ne']
  have hb : ∀ e, (wLB e : ℝ) / unit ≤ boltz e := fun e => (div_le_iff₀ hu).2 (wLB_spec e)
  rw [h2]
  refine le_trans (div_le_div_of_nonneg_right h' (by positivity)) ?_
  rw [row_cast]
  refine add_le_add (mul_le_mul_of_nonneg_right (hb _) (real_nonneg _)) (sumR_le fun k _ _ => ?_)
  split
  · exact mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_right (hb _) (real_nonneg _)) (real_nonneg _)
  · exact le_rfl

private theorem one_le_real {a : Nat} (h : unit ≤ a) : 1 ≤ real a := by
  unfold real; rw [le_div_iff₀ unit_pos, one_mul]; exact_mod_cast h

private theorem real_le_one {a : Nat} (h : a ≤ unit) : real a ≤ 1 := by
  unfold real; rw [div_le_iff₀ unit_pos, one_mul]; exact_mod_cast h

/-- The integer check implies the McCaskill inequalities over the reals. -/
theorem upper_of_check (h : upperCheck L n c = true) :
    Upper L n (fun i j => real (c.V i j)) (fun m i e => real (c.R m i e)) (fun i => real (c.W i)) := by
  simp only [upperCheck, Bool.and_eq_true] at h
  obtain ⟨hp, hr, hw, ho⟩ := h
  refine ⟨fun i j hij hj hq => ?_, fun e he => ⟨?_, fun m i _ _ => real_nonneg _, fun m i hm hi => ?_⟩,
    one_le_real (Nat.le_of_ble_eq_true hw), fun m i _ _ => real_nonneg _, fun m i hm hi => ?_⟩
  · have h1 := allFrom_spec (allFrom_spec hp i (by omega) (by omega)) j (by omega) (by omega)
    simp only [hq, Bool.not_true, Bool.false_or] at h1
    exact pair_upper (Nat.le_of_ble_eq_true h1)
  · have h1 := allFrom_spec hr e (by omega) (by omega)
    simp only [Bool.and_eq_true] at h1
    exact one_le_real (Nat.le_of_ble_eq_true h1.1)
  · have h1 := allFrom_spec hr e (by omega) (by omega)
    simp only [Bool.and_eq_true] at h1
    exact row_upper (t := fun m i => c.R m i e)
      (Nat.le_of_ble_eq_true (allFrom_spec (allFrom_spec h1.2 i (by omega) (by omega)) m (by omega) (by omega)))
  · obtain rfl : m = 0 := by omega
    exact row_upper (t := fun _ i => c.W i) (Nat.le_of_ble_eq_true (allFrom_spec ho i (by omega) (by omega)))

theorem lower_of_check (h : lowerCheck L n c = true) :
    Lower L n (fun i j => real (c.V i j)) (fun m i e => real (c.R m i e)) (fun i => real (c.W i)) := by
  simp only [lowerCheck, Bool.and_eq_true] at h
  obtain ⟨hp, hr, hw, ho⟩ := h
  refine ⟨fun i j hij hj hq => ?_, fun e he => ⟨?_, fun m h0 hm => ?_, fun m i _ _ => real_nonneg _, fun m i hm hi => ?_⟩,
    real_le_one (Nat.le_of_ble_eq_true hw), fun m _ _ => by omega, fun m i _ _ => real_nonneg _, fun m i hm hi => ?_⟩
  · have h1 := allFrom_spec (allFrom_spec hp i (by omega) (by omega)) j (by omega) (by omega)
    simp only [hq, Bool.not_true, Bool.false_or] at h1
    exact pair_lower (Nat.le_of_ble_eq_true h1)
  · have h1 := allFrom_spec hr e (by omega) (by omega)
    simp only [Bool.and_eq_true] at h1
    exact real_le_one (Nat.le_of_ble_eq_true h1.1.1)
  · have h1 := allFrom_spec hr e (by omega) (by omega)
    simp only [Bool.and_eq_true] at h1
    have h2 := Nat.le_of_ble_eq_true h1.1.2
    have h3 : c.R m e e = 0 := by
      rcases (by omega : m = 1 ∨ m = 2) with rfl | rfl <;> omega
    simp [h3, real]
  · have h1 := allFrom_spec hr e (by omega) (by omega)
    simp only [Bool.and_eq_true] at h1
    exact row_lower (t := fun m i => c.R m i e)
      (Nat.le_of_ble_eq_true (allFrom_spec (allFrom_spec h1.2 i (by omega) (by omega)) m (by omega) (by omega)))
  · obtain rfl : m = 0 := by omega
    exact row_lower (t := fun _ i => c.W i) (Nat.le_of_ble_eq_true (allFrom_spec ho i (by omega) (by omega)))

/-! ## Probabilities -/

/-- `p / q ≤ e^(-E/RT) · unit / W`, for the weight `W / unit` of the whole ensemble and the energy `E` of the target. -/
def probGE (E : Int) (W p q : Nat) : Bool :=
  Nat.ble 1 p && if 0 ≤ E then Nat.ble (p * W * (stepNum + 1) ^ E.toNat) (q * unit * 2 ^ (100 * E.toNat))
  else Nat.ble (p * W * 2 ^ (100 * (-E).toNat)) (q * unit * stepNum ^ (-E).toNat)

/-- `e^(-E/RT) · unit / W ≤ p / q` -/
def probLE (E : Int) (W p q : Nat) : Bool :=
  Nat.ble 1 W && Nat.ble 1 q && if 0 ≤ E then Nat.ble (q * unit * 2 ^ (100 * E.toNat)) (p * W * stepNum ^ E.toNat)
  else Nat.ble (q * unit * (stepNum + 1) ^ (-E).toNat) (p * W * 2 ^ (100 * (-E).toNat))

theorem probGE_spec {E : Int} {W p q : Nat} (h : probGE E W p q = true) : real W / boltz E ≤ (q : ℝ) / p ∧ 1 ≤ p := by
  simp only [probGE, Bool.and_eq_true] at h
  have hp : 1 ≤ p := Nat.le_of_ble_eq_true h.1
  have hp' : (0 : ℝ) < p := by exact_mod_cast hp
  have hu := unit_pos
  refine ⟨?_, hp⟩
  have key : (p : ℝ) * W ≤ q * unit * (boltzLB E : ℝ) := by
    have h2 := h.2
    unfold boltzLB
    split at h2
    · rename_i h0
      rw [ite_eq_left h0]
      have := Nat.le_of_ble_eq_true h2
      have : (p : ℝ) * W * (stepNum + 1) ^ E.toNat ≤ q * unit * 2 ^ (100 * E.toNat) := by exact_mod_cast this
      unfold stepHi; push_cast
      rw [div_pow, inv_div, ← pow_mul, mul_div_assoc', le_div_iff₀ (by positivity)]
      exact this
    · rename_i h0
      rw [ite_eq_right h0]
      have := Nat.le_of_ble_eq_true h2
      have : (p : ℝ) * W * 2 ^ (100 * (-E).toNat) ≤ q * unit * stepNum ^ (-E).toNat := by exact_mod_cast this
      unfold stepLo; push_cast
      rw [div_pow, ← pow_mul, mul_div_assoc', le_div_iff₀ (by positivity)]
      exact this
  have hb : (boltzLB E : ℝ) ≤ boltz E := boltz_ge_LB E
  rw [div_le_div_iff₀ (boltz_pos E) hp', real, div_mul_eq_mul_div, div_le_iff₀ hu]
  calc (W : ℝ) * p = p * W := mul_comm _ _
    _ ≤ q * unit * (boltzLB E : ℝ) := key
    _ ≤ q * unit * boltz E := mul_le_mul_of_nonneg_left hb (by positivity)
    _ = q * boltz E * unit := by ring

theorem probLE_spec {E : Int} {W p q : Nat} (h : probLE E W p q = true) : boltz E / real W ≤ (p : ℝ) / q := by
  simp only [probLE, Bool.and_eq_true] at h
  have hW : (0 : ℝ) < W := by exact_mod_cast Nat.le_of_ble_eq_true h.1.1
  have hq : (0 : ℝ) < q := by exact_mod_cast Nat.le_of_ble_eq_true h.1.2
  have hu := unit_pos
  have key : (q : ℝ) * unit * (boltzUB E : ℝ) ≤ p * W := by
    have h2 := h.2
    unfold boltzUB
    split at h2
    · rename_i h0
      rw [ite_eq_left h0]
      have := Nat.le_of_ble_eq_true h2
      have : (q : ℝ) * unit * 2 ^ (100 * E.toNat) ≤ p * W * stepNum ^ E.toNat := by exact_mod_cast this
      have hs : (0 : ℝ) < stepNum := by unfold stepNum; norm_num
      unfold stepLo; push_cast
      rw [div_pow, inv_div, ← pow_mul, mul_div_assoc', div_le_iff₀ (by positivity)]
      exact this
    · rename_i h0
      rw [ite_eq_right h0]
      have := Nat.le_of_ble_eq_true h2
      have : (q : ℝ) * unit * (stepNum + 1) ^ (-E).toNat ≤ p * W * 2 ^ (100 * (-E).toNat) := by exact_mod_cast this
      unfold stepHi; push_cast
      rw [div_pow, ← pow_mul, mul_div_assoc', div_le_iff₀ (by positivity)]
      exact this
  have hb : boltz E ≤ (boltzUB E : ℝ) := boltz_le_UB E
  rw [real, div_div_eq_mul_div, div_le_div_iff₀ hW hq]
  calc boltz E * unit * q = q * unit * boltz E := by ring
    _ ≤ q * unit * (boltzUB E : ℝ) := mul_le_mul_of_nonneg_left hb (by positivity)
    _ ≤ p * W := key

/-- The complete check for `P(T) ≥ p / q`. -/
def probCheck (L : Loops) (n : Nat) (T : SS) (p q : Nat) (c : NCert) : Bool :=
  decide (L.Compat n T) && probGE (L.energy T) (c.W 0) p q && upperCheck L n c

/-- **Certified probability.**  If the integer tables satisfy the McCaskill inequalities, the shifted partition function
is at most `q / p`, the equilibrium probability of `T` is at least `p / q`, and the ensemble defect is at most
`n (1 - p / q)`. -/
theorem prob_ge_of_check {T : SS} {p q : Nat} (h : probCheck L n T p q c = true) :
    L.shifted n T ≤ (q : ℝ) / p ∧ (p : ℝ) / q ≤ L.prob n T ∧ L.defect n T ≤ n * (1 - (p : ℝ) / q) := by
  simp only [probCheck, Bool.and_eq_true] at h
  obtain ⟨⟨hT, hE⟩, hU⟩ := h
  have hT := of_decide_eq_true hT
  have h1 := partition_le_of_upper (upper_of_check hU)
  have h2 := probGE_spec hE
  have h3 : L.shifted n T ≤ (q : ℝ) / p := by
    rw [Loops.shifted_eq]
    exact (div_le_div_of_nonneg_right h1 (boltz_nonneg _)).trans h2.1
  have h4 := Loops.prob_ge hT h3
  rw [one_div_div] at h4
  refine ⟨h3, h4, (Loops.defect_le hT).trans (mul_le_mul_of_nonneg_left (by linarith) (Nat.cast_nonneg _))⟩

/-- The complete check for `P(T) ≤ p / q` from lower tables. -/
def probCheckLE (L : Loops) (n : Nat) (T : SS) (p q : Nat) (c : NCert) : Bool :=
  probLE (L.energy T) (c.W 0) p q && lowerCheck L n c

/-- **Certified upper bound for a probability**, from tables that satisfy the reverse inequalities. -/
theorem prob_le_of_check {T : SS} {p q : Nat} (h : probCheckLE L n T p q c = true) : L.prob n T ≤ (p : ℝ) / q := by
  simp only [probCheckLE, Bool.and_eq_true] at h
  have h1 := partition_ge_of_lower (lower_of_check h.2)
  have h0 := h.1
  simp only [probLE, Bool.and_eq_true] at h0
  have hW : (0 : ℝ) < real (c.W 0) := div_pos (by exact_mod_cast Nat.le_of_ble_eq_true h0.1.1) unit_pos
  exact (div_le_div_of_nonneg_left (boltz_nonneg _) hW h1).trans (probLE_spec h.1)

end Sound

/-! ## Packed tables -/

/-- Entry `j - i` of row `i`, with `b` bits per entry. -/
def bigCell (b : Nat) (rows : List Nat) (i j : Nat) : Nat := rows.getD i 0 >>> (b * (j - i)) % 2 ^ b

/-- Integer tables from packed rows with `b` bits per entry. -/
def npacked (b : Nat) (V R0 R1 R2 : List Nat) (W : Nat) : NCert where
  V := bigCell b V
  R m := match m with
    | 0 => bigCell b R0
    | 1 => bigCell b R1
    | _ => bigCell b R2
  W i := W >>> (b * i) % 2 ^ b

end FullTurner
