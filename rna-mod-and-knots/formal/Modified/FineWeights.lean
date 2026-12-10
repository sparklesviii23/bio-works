/-
McCaskill certificates with Boltzmann weights at the resolution of 1 dcal/mol.

The weight table of `FullTurner.McCaskillCheck` has one entry for every 10 dcal/mol, which is exact for the Turner 2004
parameters (all multiples of 10) but loses up to a factor e^(9/RT) per loop for the modified-nucleotide parameters
(for example −253).  Here the weight of `e = 10 q − 600 + r` (0 ≤ r < 10) is bounded by the table entry `q` times the
exact upper bound of e^(−r/RT), rounded up: `wUBf`.  Everything else is the check of `FullTurner.McCaskillCheck`.
Author: Pomirleanu Vlad-Andrei
-/
import FullTurner.McCaskillCheck
namespace Modified
open FullTurner
open Turner (SS allFrom allFrom_spec)

/-- Upper bound for `boltz e · unit` with the remainder modulo 10 bounded exactly. -/
def wUBf (e : Int) : Nat :=
  if -600 ≤ e ∧ e < 1480 then weight ((e + 600).toNat / 10) * rawUB ((e + 600).toNat % 10 : Nat) / unit + 1 else rawUB e

private theorem div_up' (a b : Nat) (hb : 0 < b) : (a : ℝ) / b ≤ (a / b + 1 : Nat) := by
  rw [div_le_iff₀ (by exact_mod_cast hb), mul_comm]
  exact_mod_cast (Nat.lt_mul_div_succ a hb).le

theorem wUBf_spec (e : Int) : boltz e * unit ≤ wUBf e := by
  unfold wUBf
  split
  · rename_i h
    obtain ⟨k, hk⟩ := Int.eq_ofNat_of_zero_le (show 0 ≤ e + 600 by omega)
    rw [hk, Int.toNat_natCast]
    have hu := unit_pos
    have h1 := (weight_spec (k / 10) (by omega)).1
    have h2 := rawUB_spec (10 * (k / 10 : Nat) - 600)
    have h3 := rawUB_spec ((k % 10 : Nat) : Int)
    have he : e = (10 * (k / 10 : Nat) - 600 : Int) + ((k % 10 : Nat) : Int) := by omega
    have hq : boltz (10 * (k / 10 : Nat) - 600) * unit ≤ (weight (k / 10) : ℝ) := h2.trans (by exact_mod_cast h1)
    have key : boltz e * unit * unit ≤ (weight (k / 10) : ℝ) * rawUB ((k % 10 : Nat) : Int) := by
      rw [he, boltz_add]
      calc boltz (10 * (k / 10 : Nat) - 600) * boltz ((k % 10 : Nat) : Int) * unit * unit
          = (boltz (10 * (k / 10 : Nat) - 600) * unit) * (boltz ((k % 10 : Nat) : Int) * unit) := by ring
        _ ≤ (weight (k / 10) : ℝ) * rawUB ((k % 10 : Nat) : Int) :=
            mul_le_mul hq h3 (by have := boltz_nonneg ((k % 10 : Nat) : Int); positivity) (Nat.cast_nonneg _)
    have h4 : boltz e * unit ≤ ((weight (k / 10) * rawUB ((k % 10 : Nat) : Int) : Nat) : ℝ) / unit := by
      rw [le_div_iff₀ hu]; push_cast; exact key
    exact h4.trans (div_up' _ _ (by unfold unit; norm_num))
  · exact rawUB_spec e

/-- The McCaskill inequalities for upper bounds, with the fine weights. -/
def upperCheckF (L : Loops) (n : Nat) (c : NCert) : Bool :=
  allFrom (fun i => allFrom (fun j => !L.pair i j || Nat.ble (pairSum wUBf L c i j) (c.V i j * unit)) (n - (i + 1)) (i + 1)) n 0 &&
  (allFrom (fun e => Nat.ble unit (c.R 0 e e) && allFrom (fun i => allFrom (fun m =>
    Nat.ble (rowSum wUBf L c.V L.mlCtx (fun m i => c.R m i e) e m i) (c.R m i e * (unit * unit))) 3 0) e 0) (n + 1) 0 &&
  (Nat.ble unit (c.W n) && allFrom (fun i =>
    Nat.ble (rowSum wUBf L c.V L.extCtx (fun _ i => c.W i) n 0 i) (c.W i * (unit * unit))) n 0))

section Sound
variable {L : Loops} {n : Nat} {c : NCert}

private theorem term2 (x : ℝ) (v : Nat) : x * real v = x * unit * v / (unit * unit) := by
  unfold real; field_simp [unit_pos.ne']

theorem pair_upperF {i j : Nat} (h : pairSum wUBf L c i j ≤ c.V i j * unit) : boltz (L.hairpin i j) +
    sumR (fun k => sumR (fun l => if L.pair k l = true then boltz (L.interior i j k l) * real (c.V k l) else 0) (j - (k + 1)) (k + 1))
      (j - (i + 1)) (i + 1) + boltz (L.mlClose i j) * real (c.R 2 (i + 1) j) ≤ real (c.V i j) := by
  have hu := unit_pos
  have h' : ((pairSum wUBf L c i j : Nat) : ℝ) ≤ (c.V i j : ℝ) * unit := by exact_mod_cast h
  have h2 : real (c.V i j) = (c.V i j : ℝ) * unit / (unit * unit) := by unfold real; field_simp [hu.ne']
  rw [h2]
  refine le_trans ?_ (div_le_div_of_nonneg_right h' (mul_nonneg hu.le hu.le))
  unfold pairSum
  push_cast
  rw [sumN_cast, add_div, add_div]
  refine add_le_add (add_le_add ?_ ?_) ?_
  · have := wUBf_spec (L.hairpin i j)
    rw [mul_div_mul_right _ _ hu.ne', le_div_iff₀ hu]; exact this
  · rw [div_eq_inv_mul, sumR_mul]
    refine sumR_le fun k _ _ => ?_
    rw [sumN_cast, sumR_mul]
    refine sumR_le fun l _ _ => ?_
    by_cases hp : L.pair k l = true
    · simp only [hp, ite_true, Bool.cond_true]
      rw [term2, ← div_eq_inv_mul]
      push_cast
      exact div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_right (wUBf_spec _) (Nat.cast_nonneg _)) (mul_nonneg hu.le hu.le)
    · simp [hp]
  · rw [term2]
    exact div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_right (wUBf_spec _) (Nat.cast_nonneg _)) (mul_nonneg hu.le hu.le)

private theorem row_castF (w : Int → Nat) (V : Nat → Nat → Nat) (d : Ctx) (t : Nat → Nat → Nat) (e m i : Nat) :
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

theorem row_upperF {V : Nat → Nat → Nat} {d : Ctx} {t : Nat → Nat → Nat} {e m i : Nat}
    (h : rowSum wUBf L V d t e m i ≤ t m i * (unit * unit)) : boltz d.u * real (t m (i + 1)) +
    sumR (fun k => if L.pair i k = true then boltz (d.br i k) * real (V i k) * real (t (m - 1) (k + 1)) else 0)
      (e - (i + 1)) (i + 1) ≤ real (t m i) := by
  have hu := unit_pos
  have h' : ((rowSum wUBf L V d t e m i : Nat) : ℝ) ≤ (t m i : ℝ) * (unit * unit) := by exact_mod_cast h
  have h2 : real (t m i) = (t m i : ℝ) * (unit * unit) / (unit * unit * unit) := by unfold real; field_simp [hu.ne']
  have hb : ∀ e, boltz e ≤ (wUBf e : ℝ) / unit := fun e => (le_div_iff₀ hu).2 (wUBf_spec e)
  rw [h2]
  refine le_trans ?_ (div_le_div_of_nonneg_right h' (by positivity))
  rw [row_castF]
  refine add_le_add (mul_le_mul_of_nonneg_right (hb _) (real_nonneg _)) (sumR_le fun k _ _ => ?_)
  split
  · exact mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_right (hb _) (real_nonneg _)) (real_nonneg _)
  · exact le_rfl

private theorem one_le_realF {a : Nat} (h : unit ≤ a) : 1 ≤ real a := by
  unfold real; rw [le_div_iff₀ unit_pos, one_mul]; exact_mod_cast h

theorem upper_of_checkF (h : upperCheckF L n c = true) :
    Upper L n (fun i j => real (c.V i j)) (fun m i e => real (c.R m i e)) (fun i => real (c.W i)) := by
  simp only [upperCheckF, Bool.and_eq_true] at h
  obtain ⟨hp, hr, hw, ho⟩ := h
  refine ⟨fun i j hij hj hq => ?_, fun e he => ⟨?_, fun m i _ _ => real_nonneg _, fun m i hm hi => ?_⟩,
    one_le_realF (Nat.le_of_ble_eq_true hw), fun m i _ _ => real_nonneg _, fun m i hm hi => ?_⟩
  · have h1 := allFrom_spec (allFrom_spec hp i (by omega) (by omega)) j (by omega) (by omega)
    simp only [hq, Bool.not_true, Bool.false_or] at h1
    exact pair_upperF (Nat.le_of_ble_eq_true h1)
  · have h1 := allFrom_spec hr e (by omega) (by omega)
    simp only [Bool.and_eq_true] at h1
    exact one_le_realF (Nat.le_of_ble_eq_true h1.1)
  · have h1 := allFrom_spec hr e (by omega) (by omega)
    simp only [Bool.and_eq_true] at h1
    exact row_upperF (t := fun m i => c.R m i e)
      (Nat.le_of_ble_eq_true (allFrom_spec (allFrom_spec h1.2 i (by omega) (by omega)) m (by omega) (by omega)))
  · obtain rfl : m = 0 := by omega
    exact row_upperF (t := fun _ i => c.W i) (Nat.le_of_ble_eq_true (allFrom_spec ho i (by omega) (by omega)))

/-- The complete check for `P(T) ≥ p / q` with the fine weights. -/
def probCheckF (L : Loops) (n : Nat) (T : SS) (p q : Nat) (c : NCert) : Bool :=
  decide (L.Compat n T) && probGE (L.energy T) (c.W 0) p q && upperCheckF L n c

/-- **Certified probability** (fine weights): `P(T) ≥ p / q` and the ensemble defect is at most `n (1 - p / q)`. -/
theorem prob_ge_of_checkF {T : SS} {p q : Nat} (h : probCheckF L n T p q c = true) :
    L.shifted n T ≤ (q : ℝ) / p ∧ (p : ℝ) / q ≤ L.prob n T ∧ L.defect n T ≤ n * (1 - (p : ℝ) / q) := by
  simp only [probCheckF, Bool.and_eq_true] at h
  obtain ⟨⟨hT, hE⟩, hU⟩ := h
  have hT := of_decide_eq_true hT
  have h1 := partition_le_of_upper (upper_of_checkF hU)
  have h2 := probGE_spec hE
  have h3 : L.shifted n T ≤ (q : ℝ) / p := by
    rw [Loops.shifted_eq]
    exact (div_le_div_of_nonneg_right h1 (boltz_nonneg _)).trans h2.1
  have h4 := Loops.prob_ge hT h3
  rw [one_div_div] at h4
  refine ⟨h3, h4, (Loops.defect_le hT).trans (mul_le_mul_of_nonneg_left (by linarith) (Nat.cast_nonneg _))⟩

end Sound
end Modified
