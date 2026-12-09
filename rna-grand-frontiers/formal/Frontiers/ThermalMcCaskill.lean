/-
McCaskill's recursion for weights that depend on two energies, and certified probabilities at temperatures different from 37 °C.

At the temperature `t` the Boltzmann weight of a structure is `e^(-ΔG / RT37) · e^(-κ ΔH)` with `κ = (1 / t - 1 / T37) / R` (`weightAt_eq`).  The recursion of
`McCaskillSound.lean` holds for every weight `ω ΔG ΔH` that turns sums into products.  As there, natural numbers in units of `2^-64` that satisfy the recursion
with `≥` bound the partition function from above, and the kernel checks them in integer arithmetic (`probAt_of_check`).
Author: Pomirleanu Vlad-Andrei
-/
import FullTurner.McCaskillCheck
import Frontiers.Thermal
import Frontiers.Parts
namespace Frontiers
open FullTurner
open Turner (Base SS site allFrom allFrom_spec)

/-- A weight that turns sums of energies into products. -/
structure Mult (ω : Int → Int → ℝ) : Prop where
  pos : ∀ g h, 0 < ω g h
  add : ∀ g g' h h', ω (g + g') (h + h') = ω g h * ω g' h'

/-! ## The exact recursion -/

section
variable (L M : Loops) (ω : Int → Int → ℝ)

/-- Weight of a structure on the sites from `i` on, if it has at least `m` branches. -/
noncomputable def forestW2 (c d : Ctx) (m i : Nat) (S : SS) : ℝ :=
  if L.ok i S = true ∧ m ≤ (S.tops i).length then ω (L.forestE c i S) (M.forestE d i S) else 0

/-- Weight of the content `x` of the pair at site `i`. -/
noncomputable def arcW2 (i : Nat) (x : SS) : ℝ := if L.ok (i + 1) x = true then ω (L.arcE i x) (M.arcE i x) else 0

noncomputable def forestZ2 (c d : Ctx) (m i s : Nat) : ℝ := sumSS s (forestW2 L M ω c d m i)

noncomputable def arcZ2 (i s : Nat) : ℝ := sumSS s (arcW2 L M ω i)
end

section
variable {L M : Loops} {ω : Int → Int → ℝ} (hω : Mult ω)
include hω

theorem Mult.zero : ω 0 0 = 1 := by
  have h := hω.add 0 0 0 0
  simp only [add_zero] at h
  exact (mul_eq_left₀ (hω.pos 0 0).ne').1 h.symm

theorem forestZ2_nonneg (c d : Ctx) (m i s : Nat) : 0 ≤ forestZ2 L M ω c d m i s :=
  sumSS_nonneg fun S => by unfold forestW2; split <;> simp [(hω.pos _ _).le]

theorem arcZ2_nonneg (i s : Nat) : 0 ≤ arcZ2 L M ω i s :=
  sumSS_nonneg fun S => by unfold arcW2; split <;> simp [(hω.pos _ _).le]

theorem forestZ2_zero (c d : Ctx) (m i : Nat) : forestZ2 L M ω c d m i 0 = if m = 0 then 1 else 0 := by
  simp [forestZ2, sumSS_zero, forestW2, FullTurner.Loops.ok, SS.tops, FullTurner.Loops.forestE, hω.zero]

/-- **Recursion for a loop**: the first site is unpaired, or it opens a branch. -/
theorem forestZ2_succ (c d : Ctx) (m i s : Nat) : forestZ2 L M ω c d m i (s + 1) = ω c.u d.u * forestZ2 L M ω c d m (i + 1) s +
    sumR (fun k => if L.pair i k = true then
      ω (c.br i k) (d.br i k) * arcZ2 L M ω i (k - (i + 1)) * forestZ2 L M ω c d (m - 1) (k + 1) (i + s - k) else 0) s (i + 1) := by
  unfold forestZ2
  rw [sumSS_succ, ← sumSS_mul]
  congr 1
  · refine sumSS_congr fun r _ => ?_
    simp only [forestW2, FullTurner.Loops.ok, SS.tops, FullTurner.Loops.forestE, hω.add]
    split <;> simp
  · have h3 := sumR_shift (fun k => if L.pair i k = true then
      ω (c.br i k) (d.br i k) * arcZ2 L M ω i (k - (i + 1)) * sumSS (i + s - k) (forestW2 L M ω c d (m - 1) (k + 1)) else 0) (i + 1) s 0
    rw [Nat.zero_add] at h3
    rw [← h3]
    refine sumR_congr fun a _ ha => ?_
    rw [show a + (i + 1) - (i + 1) = a by omega, show i + s - (a + (i + 1)) = s - 1 - a by omega]
    have e : ∀ x : SS, x.size = a → (sumSS (s - 1 - a) fun r => forestW2 L M ω c d m i (.arc x r)) =
        if L.pair i (a + (i + 1)) = true then
          (ω (c.br i (a + (i + 1))) (d.br i (a + (i + 1))) * sumSS (s - 1 - a) (forestW2 L M ω c d (m - 1) (a + (i + 1) + 1))) * arcW2 L M ω i x else 0 := by
      intro x hx
      have e1 : i + x.size + 1 = a + (i + 1) := by omega
      have e2 : i + x.size + 2 = a + (i + 1) + 1 := by omega
      by_cases hp : L.pair i (a + (i + 1)) = true
      · rw [ite_eq_left hp, mul_assoc, mul_comm (sumSS _ _), ← mul_assoc, ← sumSS_mul]
        refine sumSS_congr fun r _ => ?_
        simp only [forestW2, arcW2, FullTurner.Loops.ok, SS.tops, FullTurner.Loops.forestE, List.length_cons, e1, e2, hp, Bool.true_and, Bool.and_eq_true]
        by_cases h1 : L.ok (i + 1) x = true
        · by_cases h2 : L.ok (a + (i + 1) + 1) r = true
          · by_cases h4 : m ≤ (r.tops (a + (i + 1) + 1)).length + 1
            · rw [ite_eq_left ⟨⟨h1, h2⟩, h4⟩, ite_eq_left h1, ite_eq_left ⟨h2, by omega⟩, hω.add, hω.add]
            · rw [ite_eq_right fun h => h4 h.2, ite_eq_right (fun h : _ ∧ _ => h4 (by omega)), mul_zero]
          · rw [ite_eq_right fun h => h2 h.1.2, ite_eq_right (fun h : _ ∧ _ => h2 h.1), mul_zero]
        · rw [ite_eq_right fun h => h1 h.1.1, ite_eq_right h1]; simp
      · rw [ite_eq_right hp]
        have : ∀ r, forestW2 L M ω c d m i (.arc x r) = 0 * 0 := by
          intro r
          simp only [forestW2, FullTurner.Loops.ok, e1]
          rw [ite_eq_right (by simp [hp]), mul_zero]
        rw [sumSS_congr fun r _ => this r, sumSS_mul, zero_mul]
    rw [sumSS_congr e]
    split
    · rw [sumSS_mul]; unfold arcZ2; ring
    · rw [sumSS_congr (G := fun _ => (0 : ℝ) * 0) fun _ _ => (mul_zero _).symm, sumSS_mul, zero_mul]

/-- **Recursion for a pair**: hairpin loop, interior loop with inner pair `(k, l)`, or multiloop. -/
theorem arcZ2_eq (i s : Nat) : arcZ2 L M ω i s = ω (L.hairpin i (i + s + 1)) (M.hairpin i (i + s + 1)) +
    sumR (fun k => sumR (fun l => if L.pair k l = true then
      ω (L.interior i (i + s + 1) k l) (M.interior i (i + s + 1) k l) * arcZ2 L M ω k (l - (k + 1)) else 0) (i + s + 1 - (k + 1)) (k + 1)) s (i + 1) +
    ω (L.mlClose i (i + s + 1)) (M.mlClose i (i + s + 1)) * forestZ2 L M ω L.mlCtx M.mlCtx 2 (i + 1) s := by
  have hs := sumSS_single (fun k y => if L.pair k (k + y.size + 1) = true then
    ω (L.interior i (i + s + 1) k (k + y.size + 1)) (M.interior i (i + s + 1) k (k + y.size + 1)) * arcW2 L M ω k y else 0) s (i + 1)
  have h1 : sumR (fun k => sumR (fun l => if L.pair k l = true then
      ω (L.interior i (i + s + 1) k l) (M.interior i (i + s + 1) k l) * arcZ2 L M ω k (l - (k + 1)) else 0) (i + s + 1 - (k + 1)) (k + 1)) s (i + 1) =
      sumSS s fun x => single (fun k y => if L.pair k (k + y.size + 1) = true then
        ω (L.interior i (i + s + 1) k (k + y.size + 1)) (M.interior i (i + s + 1) k (k + y.size + 1)) * arcW2 L M ω k y else 0) (x.tops (i + 1)) := by
    rw [hs]
    refine sumR_congr fun k _ _ => ?_
    rw [show i + 1 + s - (k + 1) = i + s + 1 - (k + 1) by omega]
    refine sumR_congr fun l hl _ => ?_
    have e : ∀ y : SS, y.size = l - (k + 1) → (if L.pair k (k + y.size + 1) = true then
        ω (L.interior i (i + s + 1) k (k + y.size + 1)) (M.interior i (i + s + 1) k (k + y.size + 1)) * arcW2 L M ω k y else 0) =
        (if L.pair k l = true then ω (L.interior i (i + s + 1) k l) (M.interior i (i + s + 1) k l) else 0) * arcW2 L M ω k y := by
      intro y hy
      rw [show k + y.size + 1 = l by omega]
      split <;> simp
    rw [sumSS_congr e, sumSS_mul]
    unfold arcZ2
    split <;> simp
  have h2 := sumSS_unpaired (ω (L.hairpin i (i + s + 1)) (M.hairpin i (i + s + 1))) s (i + 1)
  rw [h1, ← h2]
  unfold arcZ2 forestZ2
  rw [← sumSS_mul, ← sumSS_add, ← sumSS_add]
  refine sumSS_congr fun x hx => ?_
  subst hx
  have hok := L.ok_eq_all x (i + 1)
  match ht : x.tops (i + 1) with
  | [] =>
    have h : L.ok (i + 1) x = true := hok.2 (by simp [ht])
    simp [arcW2, forestW2, h, ht, single, L.arcE_hairpin ht, M.arcE_hairpin ht]
  | [(k, y)] =>
    rw [ht] at hok
    simp only [List.mem_singleton, forall_eq] at hok
    simp only [arcW2, forestW2, ht, single, List.length_singleton, reduceCtorEq, ite_false, zero_add,
      show ¬ (2 ≤ 1) by omega, and_false, mul_zero, add_zero]
    by_cases hp : L.pair k (k + y.size + 1) = true
    · rw [ite_eq_left hp]
      by_cases hy : L.ok (k + 1) y = true
      · rw [ite_eq_left (hok.2 ⟨hp, hy⟩), ite_eq_left hy, L.arcE_interior ht, M.arcE_interior ht, hω.add]
      · rw [ite_eq_right fun h => hy (hok.1 h).2, ite_eq_right hy, mul_zero]
    · rw [ite_eq_right hp, ite_eq_right fun h => hp (hok.1 h).1]
  | a :: b :: t =>
    have hl : 2 ≤ (x.tops (i + 1)).length := by rw [ht]; simp
    have e := L.arcE_multi hl
    have e' := M.arcE_multi hl
    rw [← ht]
    simp only [arcW2, forestW2, hl, and_true]
    have e1 : (if x.tops (i + 1) = [] then ω (L.hairpin i (i + x.size + 1)) (M.hairpin i (i + x.size + 1)) else 0) = 0 := by rw [ht]; simp
    have e2 : ∀ G, single G (x.tops (i + 1)) = 0 := fun G => by rw [ht]; rfl
    rw [e1, e2, zero_add, zero_add]
    split
    · rw [e, e', hω.add]
    · rw [mul_zero]
end

/-! ## Upper tables -/

structure RowUpper2 (L : Loops) (ω : Int → Int → ℝ) (V : Nat → Nat → ℝ) (c d : Ctx) (K : Nat) (t : Nat → Nat → ℝ) (e : Nat) : Prop where
  stop : 1 ≤ t 0 e
  nonneg : ∀ m i, m ≤ K → i ≤ e → 0 ≤ t m i
  step : ∀ m i, m ≤ K → i < e → ω c.u d.u * t m (i + 1) +
    sumR (fun k => if L.pair i k = true then ω (c.br i k) (d.br i k) * V i k * t (m - 1) (k + 1) else 0) (e - (i + 1)) (i + 1) ≤ t m i

structure Upper2 (L M : Loops) (ω : Int → Int → ℝ) (n : Nat) (V : Nat → Nat → ℝ) (R : Nat → Nat → Nat → ℝ) (W : Nat → ℝ) : Prop where
  pair : ∀ i j, i < j → j < n → L.pair i j = true → ω (L.hairpin i j) (M.hairpin i j) +
    sumR (fun k => sumR (fun l => if L.pair k l = true then ω (L.interior i j k l) (M.interior i j k l) * V k l else 0) (j - (k + 1)) (k + 1))
      (j - (i + 1)) (i + 1) + ω (L.mlClose i j) (M.mlClose i j) * R 2 (i + 1) j ≤ V i j
  inner : ∀ e, e ≤ n → RowUpper2 L ω V L.mlCtx M.mlCtx 2 (fun m i => R m i e) e
  outer : RowUpper2 L ω V L.extCtx M.extCtx 0 (fun _ i => W i) n

section
variable {L M : Loops} {ω : Int → Int → ℝ} {n : Nat} {V : Nat → Nat → ℝ} {R : Nat → Nat → Nat → ℝ} {W : Nat → ℝ} (hω : Mult ω)
include hω

theorem forestZ2_le {c d : Ctx} {K e : Nat} {t : Nat → Nat → ℝ} (h : RowUpper2 L ω V c d K t e) : ∀ s i m, m ≤ K → i + s = e →
    (∀ i' a, i ≤ i' → i' + a + 1 < e → L.pair i' (i' + a + 1) = true → arcZ2 L M ω i' a ≤ V i' (i' + a + 1)) →
    forestZ2 L M ω c d m i s ≤ t m i := by
  intro s
  induction s using Nat.strong_induction_on with
  | _ s ih =>
    intro i m hm he hV
    cases s with
    | zero =>
      obtain rfl : i = e := by omega
      rw [forestZ2_zero hω]
      split
      · rename_i h0; subst h0; exact h.stop
      · exact h.nonneg m i hm le_rfl
    | succ s =>
      rw [forestZ2_succ hω]
      refine le_trans (add_le_add (mul_le_mul_of_nonneg_left (ih s (by omega) (i + 1) m hm (by omega)
        fun i' a h1 => hV i' a (by omega)) (hω.pos _ _).le) ?_) (h.step m i hm (by omega))
      rw [show e - (i + 1) = s by omega]
      refine sumR_le fun k h1 h2 => ?_
      split
      · rename_i hp
        have e1 : i + (k - (i + 1)) + 1 = k := by omega
        have h3 := hV i (k - (i + 1)) le_rfl (by omega) (by rw [e1]; exact hp)
        rw [e1] at h3
        have h4 := ih (i + s - k) (by omega) (k + 1) (m - 1) (by omega) (by omega) fun i' a h1 => hV i' a (by omega)
        exact mul_le_mul (mul_le_mul_of_nonneg_left h3 (hω.pos _ _).le) h4 (forestZ2_nonneg hω _ _ _ _ _)
          (mul_nonneg (hω.pos _ _).le ((arcZ2_nonneg hω _ _).trans h3))
      · exact le_rfl

theorem arcZ2_le (h : Upper2 L M ω n V R W) : ∀ s i, i + s + 1 < n → L.pair i (i + s + 1) = true → arcZ2 L M ω i s ≤ V i (i + s + 1) := by
  intro s
  induction s using Nat.strong_induction_on with
  | _ s ih =>
    intro i hn hp
    rw [arcZ2_eq hω]
    have h0 := h.pair i (i + s + 1) (by omega) hn hp
    rw [show i + s + 1 - (i + 1) = s by omega] at h0
    refine le_trans (add_le_add (add_le_add le_rfl ?_) ?_) h0
    · refine sumR_le fun k h1 h2 => sumR_le fun l h3 h4 => ?_
      split
      · rename_i hq
        have e1 : k + (l - (k + 1)) + 1 = l := by omega
        have := ih (l - (k + 1)) (by omega) k (by omega) (by rw [e1]; exact hq)
        rw [e1] at this
        exact mul_le_mul_of_nonneg_left this (hω.pos _ _).le
      · exact le_rfl
    · refine mul_le_mul_of_nonneg_left ?_ (hω.pos _ _).le
      exact forestZ2_le hω (h.inner (i + s + 1) (by omega)) s (i + 1) 2 le_rfl (by omega)
        fun i' a h1 h2 hq => ih a (by omega) i' (by omega) hq

/-- **Upper bound for the partition function** with two energies: `∑ ω (E₁ S) (E₂ S) ≤ W 0`. -/
theorem partition2_le (h : Upper2 L M ω n V R W) : ∑ S ∈ L.ensemble n, ω (L.energy S) (M.energy S) ≤ W 0 := by
  have e : ∑ S ∈ L.ensemble n, ω (L.energy S) (M.energy S) = forestZ2 L M ω L.extCtx M.extCtx 0 0 n := by
    unfold FullTurner.Loops.ensemble forestZ2
    rw [sumSS_eq, Finset.sum_filter]
    refine Finset.sum_congr rfl fun S hS => ?_
    simp only [FullTurner.Loops.Compat, mem_structures.1 hS, true_and, forestW2, Nat.zero_le, and_true, ← L.energy_forest, ← M.energy_forest]
  rw [e]
  exact forestZ2_le hω h.outer n 0 0 le_rfl (by omega) fun i' a _ h2 hq => arcZ2_le hω h a i' h2 hq
end

/-! ## Integer tables -/

def pairSum2 (w : Int → Int → Nat) (L M : Loops) (c : NCert) (i j : Nat) : Nat :=
  w (L.hairpin i j) (M.hairpin i j) * unit +
  sumN (fun k => sumN (fun l => bif L.pair k l then w (L.interior i j k l) (M.interior i j k l) * c.V k l else 0) (j - (k + 1)) (k + 1))
    (j - (i + 1)) (i + 1) +
  w (L.mlClose i j) (M.mlClose i j) * c.R 2 (i + 1) j

def rowSum2 (w : Int → Int → Nat) (L : Loops) (V : Nat → Nat → Nat) (d d' : Ctx) (t : Nat → Nat → Nat) (e m i : Nat) : Nat :=
  w d.u d'.u * t m (i + 1) * unit +
  sumN (fun k => bif L.pair i k then w (d.br i k) (d'.br i k) * V i k * t (m - 1) (k + 1) else 0) (e - (i + 1)) (i + 1)

/-- The pairs with 5' site `a, …, a + m - 1` satisfy their inequality. -/
def pairsCheck2 (w : Int → Int → Nat) (L M : Loops) (n : Nat) (c : NCert) (a m : Nat) : Bool :=
  allFrom (fun i => allFrom (fun j => !L.pair i j || Nat.ble (pairSum2 w L M c i j) (c.V i j * unit)) (n - (i + 1)) (i + 1)) m a

def rowsCheck2 (w : Int → Int → Nat) (L M : Loops) (n : Nat) (c : NCert) : Bool :=
  allFrom (fun e => Nat.ble unit (c.R 0 e e) && allFrom (fun i => allFrom (fun m =>
    Nat.ble (rowSum2 w L c.V L.mlCtx M.mlCtx (fun m i => c.R m i e) e m i) (c.R m i e * (unit * unit))) 3 0) e 0) (n + 1) 0 &&
  (Nat.ble unit (c.W n) && allFrom (fun i =>
    Nat.ble (rowSum2 w L c.V L.extCtx M.extCtx (fun _ i => c.W i) n 0 i) (c.W i * (unit * unit))) n 0)

section
variable {L M : Loops} {n : Nat} {c : NCert} {ω : Int → Int → ℝ} {w : Int → Int → Nat} (hw : ∀ g h, ω g h * unit ≤ w g h)
include hw

private theorem weight_le (g h : Int) : ω g h ≤ (w g h : ℝ) / unit := (le_div_iff₀ unit_pos).2 (hw g h)

theorem pair_upper2 {i j : Nat} (h : pairSum2 w L M c i j ≤ c.V i j * unit) : ω (L.hairpin i j) (M.hairpin i j) +
    sumR (fun k => sumR (fun l => if L.pair k l = true then ω (L.interior i j k l) (M.interior i j k l) * real (c.V k l) else 0) (j - (k + 1)) (k + 1))
      (j - (i + 1)) (i + 1) + ω (L.mlClose i j) (M.mlClose i j) * real (c.R 2 (i + 1) j) ≤ real (c.V i j) := by
  have hu := unit_pos
  have h' : ((pairSum2 w L M c i j : Nat) : ℝ) ≤ (c.V i j : ℝ) * unit := by exact_mod_cast h
  have h2 : real (c.V i j) = (c.V i j : ℝ) * unit / (unit * unit) := by unfold real; field_simp [hu.ne']
  have t2 : ∀ (x : ℝ) (v : Nat), x * real v = x * unit * v / (unit * unit) := fun x v => by unfold real; field_simp [hu.ne']
  rw [h2]
  refine le_trans ?_ (div_le_div_of_nonneg_right h' (mul_nonneg hu.le hu.le))
  unfold pairSum2
  push_cast
  rw [sumN_cast, add_div, add_div]
  refine add_le_add (add_le_add ?_ ?_) ?_
  · rw [mul_div_mul_right _ _ hu.ne', le_div_iff₀ hu]; exact hw _ _
  · rw [div_eq_inv_mul, sumR_mul]
    refine sumR_le fun k _ _ => ?_
    rw [sumN_cast, sumR_mul]
    refine sumR_le fun l _ _ => ?_
    by_cases hp : L.pair k l = true
    · simp only [hp, ite_true, Bool.cond_true]
      rw [t2, ← div_eq_inv_mul]
      push_cast
      exact div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_right (hw _ _) (Nat.cast_nonneg _)) (mul_nonneg hu.le hu.le)
    · simp [hp]
  · rw [t2]
    exact div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_right (hw _ _) (Nat.cast_nonneg _)) (mul_nonneg hu.le hu.le)

theorem row_upper2 {V : Nat → Nat → Nat} {d d' : Ctx} {t : Nat → Nat → Nat} {e m i : Nat}
    (h : rowSum2 w L V d d' t e m i ≤ t m i * (unit * unit)) : ω d.u d'.u * real (t m (i + 1)) +
    sumR (fun k => if L.pair i k = true then ω (d.br i k) (d'.br i k) * real (V i k) * real (t (m - 1) (k + 1)) else 0)
      (e - (i + 1)) (i + 1) ≤ real (t m i) := by
  have hu := unit_pos
  have h' : ((rowSum2 w L V d d' t e m i : Nat) : ℝ) ≤ (t m i : ℝ) * (unit * unit) := by exact_mod_cast h
  have h2 : real (t m i) = (t m i : ℝ) * (unit * unit) / (unit * unit * unit) := by unfold real; field_simp [hu.ne']
  have hb := weight_le hw
  rw [h2]
  refine le_trans ?_ (div_le_div_of_nonneg_right h' (by positivity))
  have hc : ((rowSum2 w L V d d' t e m i : Nat) : ℝ) / (unit * unit * unit) =
      (w d.u d'.u : ℝ) / unit * real (t m (i + 1)) + sumR (fun k => if L.pair i k = true then
        (w (d.br i k) (d'.br i k) : ℝ) / unit * real (V i k) * real (t (m - 1) (k + 1)) else 0) (e - (i + 1)) (i + 1) := by
    unfold rowSum2
    push_cast
    rw [sumN_cast, add_div]
    congr 1
    · unfold real; field_simp [hu.ne']
    · rw [div_eq_inv_mul, sumR_mul]
      refine sumR_congr fun k _ _ => ?_
      by_cases hp : L.pair i k = true
      · simp only [hp, ite_true, Bool.cond_true]; unfold real; push_cast; field_simp [hu.ne']
      · simp [hp]
  rw [hc]
  refine add_le_add (mul_le_mul_of_nonneg_right (hb _ _) (real_nonneg _)) (sumR_le fun k _ _ => ?_)
  split
  · exact mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_right (hb _ _) (real_nonneg _)) (real_nonneg _)
  · exact le_rfl

theorem upper2_of_check (hp : pairsCheck2 w L M n c 0 n = true) (hr : rowsCheck2 w L M n c = true) :
    Upper2 L M ω n (fun i j => real (c.V i j)) (fun m i e => real (c.R m i e)) (fun i => real (c.W i)) := by
  simp only [rowsCheck2, Bool.and_eq_true] at hr
  obtain ⟨hr, hW, ho⟩ := hr
  have one : ∀ {a : Nat}, unit ≤ a → 1 ≤ real a := fun h => by unfold real; rw [le_div_iff₀ unit_pos, one_mul]; exact_mod_cast h
  refine ⟨fun i j hij hj hq => ?_, fun e he => ⟨?_, fun m i _ _ => real_nonneg _, fun m i hm hi => ?_⟩,
    one (Nat.le_of_ble_eq_true hW), fun m i _ _ => real_nonneg _, fun m i hm hi => ?_⟩
  · have h1 := allFrom_spec (allFrom_spec hp i (by omega) (by omega)) j (by omega) (by omega)
    simp only [hq, Bool.not_true, Bool.false_or] at h1
    exact pair_upper2 hw (Nat.le_of_ble_eq_true h1)
  · have h1 := allFrom_spec hr e (by omega) (by omega)
    simp only [Bool.and_eq_true] at h1
    exact one (Nat.le_of_ble_eq_true h1.1)
  · have h1 := allFrom_spec hr e (by omega) (by omega)
    simp only [Bool.and_eq_true] at h1
    exact row_upper2 hw (t := fun m i => c.R m i e)
      (Nat.le_of_ble_eq_true (allFrom_spec (allFrom_spec h1.2 i (by omega) (by omega)) m (by omega) (by omega)))
  · obtain rfl : m = 0 := by omega
    exact row_upper2 hw (t := fun _ i => c.W i) (Nat.le_of_ble_eq_true (allFrom_spec ho i (by omega) (by omega)))
end

/-- Long checks are split into parts, to keep the memory of the kernel small. -/
theorem pairs2_append {w : Int → Int → Nat} {L M : Loops} {n : Nat} {c : NCert} {a m b m' : Nat} (h1 : pairsCheck2 w L M n c a m = true) (hb : b = a + m)
    (h2 : pairsCheck2 w L M n c b m' = true) : pairsCheck2 w L M n c a (m + m') = true := allFrom_append h1 hb h2

/-! ## The weights of an enthalpy -/

/-- Two integers that enclose `2^100 · e^(10 |κ|)`, and the sign of `κ`. -/
structure Step where
  num : Nat
  neg : Bool

/-- The step belongs to the factor `κ`. -/
structure StepOK (s : Step) (κ : ℝ) : Prop where
  sign : if s.neg then κ ≤ 0 else 0 ≤ κ
  lo : (s.num : ℝ) / 2 ^ 100 ≤ Real.exp (10 * |κ|)
  hi : Real.exp (10 * |κ|) ≤ (s.num + 1 : ℝ) / 2 ^ 100
  pos : 0 < s.num

/-- Upper bound for `e^(-|κ| k) · unit`. -/
def upH (s : Step) (k : Int) : Nat :=
  if 0 ≤ k then unit * 2 ^ (100 * (k.toNat / 10)) / s.num ^ (k.toNat / 10) + 1
  else unit * (s.num + 1) ^ (((-k).toNat + 9) / 10) / 2 ^ (100 * (((-k).toNat + 9) / 10)) + 1

/-- Lower bound for `e^(-|κ| k) · unit`. -/
def downH (s : Step) (k : Int) : Nat :=
  if 0 ≤ k then unit * 2 ^ (100 * ((k.toNat + 9) / 10)) / (s.num + 1) ^ ((k.toNat + 9) / 10)
  else unit * s.num ^ ((-k).toNat / 10) / 2 ^ (100 * ((-k).toNat / 10))

private theorem div_up (a b : Nat) (hb : 0 < b) : (a : ℝ) / b ≤ (a / b + 1 : Nat) := by
  rw [div_le_iff₀ (by exact_mod_cast hb), mul_comm]
  exact_mod_cast (Nat.lt_mul_div_succ a hb).le

private theorem div_down (a b : Nat) (hb : 0 < b) : ((a / b : Nat) : ℝ) ≤ (a : ℝ) / b := by
  rw [le_div_iff₀ (by exact_mod_cast hb)]
  exact_mod_cast Nat.div_mul_le_self a b

section
variable {s : Step} {κ : ℝ} (hs : StepOK s κ)
include hs

theorem upH_spec (k : Int) : Real.exp (-(|κ| * k)) * unit ≤ upH s k := by
  have hn : (0 : ℝ) < s.num := by exact_mod_cast hs.pos
  have hK : 0 ≤ |κ| := abs_nonneg κ
  unfold upH
  split
  · rename_i h
    obtain ⟨m, rfl⟩ := Int.eq_ofNat_of_zero_le h
    simp only [Int.toNat_natCast, Int.cast_natCast]
    refine le_trans ?_ (div_up _ _ (pow_pos hs.pos _))
    have h1 : Real.exp (-(|κ| * m)) ≤ (Real.exp (10 * |κ|) ^ (m / 10))⁻¹ := by
      rw [← Real.exp_nat_mul, ← Real.exp_neg, Real.exp_le_exp, neg_le_neg_iff]
      have : ((m / 10 : Nat) : ℝ) * 10 ≤ m := by exact_mod_cast Nat.div_mul_le_self m 10
      calc ((m / 10 : Nat) : ℝ) * (10 * |κ|) = |κ| * (((m / 10 : Nat) : ℝ) * 10) := by ring
        _ ≤ |κ| * m := mul_le_mul_of_nonneg_left this hK
    have h2 : (Real.exp (10 * |κ|) ^ (m / 10))⁻¹ ≤ (((s.num : ℝ) / 2 ^ 100) ^ (m / 10))⁻¹ :=
      inv_anti₀ (pow_pos (by positivity) _) (pow_le_pow_left₀ (by positivity) hs.lo _)
    refine (mul_le_mul_of_nonneg_right (h1.trans h2) unit_pos.le).trans (le_of_eq ?_)
    push_cast; rw [div_pow, inv_div, ← pow_mul]; ring
  · rename_i h
    obtain ⟨m, hm⟩ := Int.eq_ofNat_of_zero_le (show 0 ≤ -k by omega)
    obtain rfl : k = -(m : Int) := by omega
    simp only [neg_neg, Int.toNat_natCast, Int.cast_neg, Int.cast_natCast, mul_neg]
    refine le_trans ?_ (div_up _ _ (pow_pos (by decide) _))
    have h1 : Real.exp (|κ| * m) ≤ Real.exp (10 * |κ|) ^ ((m + 9) / 10) := by
      rw [← Real.exp_nat_mul, Real.exp_le_exp]
      have : (m : ℝ) ≤ (((m + 9) / 10 : Nat) : ℝ) * 10 := by exact_mod_cast (by omega : m ≤ (m + 9) / 10 * 10)
      calc |κ| * m ≤ |κ| * ((((m + 9) / 10 : Nat) : ℝ) * 10) := mul_le_mul_of_nonneg_left this hK
        _ = _ := by ring
    have h2 : Real.exp (10 * |κ|) ^ ((m + 9) / 10) ≤ ((s.num + 1 : ℝ) / 2 ^ 100) ^ ((m + 9) / 10) := pow_le_pow_left₀ (Real.exp_pos _).le hs.hi _
    refine (mul_le_mul_of_nonneg_right (h1.trans h2) unit_pos.le).trans (le_of_eq ?_)
    push_cast; rw [div_pow, ← pow_mul]; ring

theorem downH_spec (k : Int) : downH s k ≤ Real.exp (-(|κ| * k)) * unit := by
  have hn : (0 : ℝ) < s.num := by exact_mod_cast hs.pos
  have hK : 0 ≤ |κ| := abs_nonneg κ
  unfold downH
  split
  · rename_i h
    obtain ⟨m, rfl⟩ := Int.eq_ofNat_of_zero_le h
    simp only [Int.toNat_natCast, Int.cast_natCast]
    refine (div_down _ _ (pow_pos (by omega) _)).trans ?_
    have h1 : (Real.exp (10 * |κ|) ^ ((m + 9) / 10))⁻¹ ≤ Real.exp (-(|κ| * m)) := by
      rw [← Real.exp_nat_mul, ← Real.exp_neg, Real.exp_le_exp, neg_le_neg_iff]
      have : (m : ℝ) ≤ (((m + 9) / 10 : Nat) : ℝ) * 10 := by exact_mod_cast (by omega : m ≤ (m + 9) / 10 * 10)
      calc |κ| * m ≤ |κ| * ((((m + 9) / 10 : Nat) : ℝ) * 10) := mul_le_mul_of_nonneg_left this hK
        _ = _ := by ring
    have h2 : (((s.num + 1 : ℝ) / 2 ^ 100) ^ ((m + 9) / 10))⁻¹ ≤ (Real.exp (10 * |κ|) ^ ((m + 9) / 10))⁻¹ :=
      inv_anti₀ (pow_pos (Real.exp_pos _) _) (pow_le_pow_left₀ (Real.exp_pos _).le hs.hi _)
    refine le_trans (le_of_eq ?_) (mul_le_mul_of_nonneg_right (h2.trans h1) unit_pos.le)
    push_cast; rw [div_pow, inv_div, ← pow_mul]; ring
  · rename_i h
    obtain ⟨m, hm⟩ := Int.eq_ofNat_of_zero_le (show 0 ≤ -k by omega)
    obtain rfl : k = -(m : Int) := by omega
    simp only [neg_neg, Int.toNat_natCast, Int.cast_neg, Int.cast_natCast, mul_neg]
    refine (div_down _ _ (pow_pos (by decide) _)).trans ?_
    have h1 : Real.exp (10 * |κ|) ^ (m / 10) ≤ Real.exp (|κ| * m) := by
      rw [← Real.exp_nat_mul, Real.exp_le_exp]
      have : ((m / 10 : Nat) : ℝ) * 10 ≤ m := by exact_mod_cast Nat.div_mul_le_self m 10
      calc ((m / 10 : Nat) : ℝ) * (10 * |κ|) = |κ| * (((m / 10 : Nat) : ℝ) * 10) := by ring
        _ ≤ |κ| * m := mul_le_mul_of_nonneg_left this hK
    have h2 : ((s.num : ℝ) / 2 ^ 100) ^ (m / 10) ≤ Real.exp (10 * |κ|) ^ (m / 10) := pow_le_pow_left₀ (by positivity) hs.lo _
    refine le_trans (le_of_eq ?_) (mul_le_mul_of_nonneg_right (h2.trans h1) unit_pos.le)
    push_cast; rw [div_pow, ← pow_mul]; ring
end

/-- `h` with the sign of `κ`. -/
def signed (s : Step) (h : Int) : Int := if s.neg then -h else h

theorem signed_spec {s : Step} {κ : ℝ} (hs : StepOK s κ) (h : Int) : |κ| * (signed s h : Int) = κ * h := by
  have := hs.sign
  unfold signed
  cases hn : s.neg <;> simp only [hn, ite_true, ite_false, Bool.false_eq_true] at this ⊢
  · rw [abs_of_nonneg this]
  · rw [abs_of_nonpos this]; push_cast; ring

/-- Weight of a loop with free energy `g` and enthalpy `h`, rounded up. -/
def wUp (s : Step) (g h : Int) : Nat := wUB g * upH s (signed s h) / unit + 1

/-- The weight `e^(-g / RT37 - κ h)`. -/
noncomputable def omega (κ : ℝ) (g h : Int) : ℝ := boltz g * Real.exp (-(κ * h))

theorem mult_omega (κ : ℝ) : Mult (omega κ) where
  pos g h := mul_pos (boltz_pos g) (Real.exp_pos _)
  add g g' h h' := by
    unfold omega
    have : Real.exp (-(κ * ((h + h' : Int) : ℝ))) = Real.exp (-(κ * h)) * Real.exp (-(κ * h')) := by rw [← Real.exp_add]; congr 1; push_cast; ring
    rw [boltz_add, this]; ring

theorem wUp_spec {s : Step} {κ : ℝ} (hs : StepOK s κ) (g h : Int) : omega κ g h * unit ≤ wUp s g h := by
  have hu := unit_pos
  have h1 := wUB_spec g
  have h2 := upH_spec hs (signed s h)
  rw [signed_spec hs] at h2
  unfold wUp omega
  have hU : 0 < unit := by unfold unit; decide
  refine le_trans ?_ (div_up _ _ hU)
  rw [le_div_iff₀ hu]
  push_cast
  calc boltz g * Real.exp (-(κ * h)) * unit * unit = (boltz g * unit) * (Real.exp (-(κ * h)) * unit) := by ring
    _ ≤ _ := mul_le_mul h1 h2 (mul_nonneg (Real.exp_pos _).le hu.le) (Nat.cast_nonneg _)

/-! ## Probabilities at a temperature -/

/-- The factor of the enthalpy in the exponent. -/
noncomputable def kappa (t : ℝ) : ℝ := (1 / t - 1 / T37) / gasR

theorem weightAt_eq {t : ℝ} (ht : 0 < t) (w : List Base) (S : SS) : weightAt t w S = omega (kappa t) (energy w S) (dH w S) := by
  have h : gasR * T37 = RT := by unfold gasR T37 RT; norm_num
  unfold weightAt omega boltz kappa energyAt
  rw [← Real.exp_add, ← h]
  congr 1
  field_simp [ht.ne', gasR_pos.ne', T37_pos.ne']
  ring

/-- The last part of the check: `p / q ≤ (lower bound for the weight of T) / W 0`. -/
def finalCheck (s : Step) (g h : Int) (W p q : Nat) : Bool :=
  Nat.ble 1 p && Nat.ble (p * W * unit) (q * (rawLB g * downH s (signed s h)))

/-- **Certified probability at the temperature `t`.** -/
theorem probAt_of_check {t : ℝ} (ht : 0 < t) {s : Step} (hs : StepOK s (kappa t)) {w : List Base} {T : SS} {c : NCert} {p q : Nat} (hT : Compat w T)
    (h1 : pairsCheck2 (wUp s) (full w) (enthalpy w) w.length c 0 w.length = true) (h2 : rowsCheck2 (wUp s) (full w) (enthalpy w) w.length c = true)
    (h3 : finalCheck s (energy w T) (dH w T) (c.W 0) p q = true) : (p : ℝ) / q ≤ PAt t T w := by
  have hu := unit_pos
  have hZ := partition2_le (mult_omega (kappa t)) (upper2_of_check (wUp_spec hs) h1 h2)
  have hZ' : ZAt t w ≤ real (c.W 0) := by
    unfold ZAt
    rw [Finset.sum_congr rfl fun S _ => weightAt_eq ht w S]
    exact hZ
  simp only [finalCheck, Bool.and_eq_true] at h3
  have hp : (0 : ℝ) < p := by exact_mod_cast Nat.le_of_ble_eq_true h3.1
  have h4 : (p : ℝ) * c.W 0 * unit ≤ q * (rawLB (energy w T) * downH s (signed s (dH w T))) := by exact_mod_cast Nat.le_of_ble_eq_true h3.2
  have h5 := rawLB_spec (energy w T)
  have h6 := downH_spec hs (signed s (dH w T))
  rw [signed_spec hs] at h6
  have hposZ := ZAt_pos (t := t) hT
  have hq : (0 : ℝ) < q := by
    by_contra hcon
    have h0 : (q : ℝ) = 0 := le_antisymm (not_lt.1 hcon) (Nat.cast_nonneg _)
    rw [h0, zero_mul] at h4
    have : 0 < real (c.W 0) := hposZ.trans_le hZ'
    have hW : (0 : ℝ) < c.W 0 := by unfold real at this; exact (div_pos_iff_of_pos_right hu).1 this
    have := mul_pos (mul_pos hp hW) hu
    linarith
  unfold PAt
  rw [div_le_div_iff₀ hq hposZ, weightAt_eq ht]
  have h7 : (rawLB (energy w T) : ℝ) * downH s (signed s (dH w T)) ≤ omega (kappa t) (energy w T) (dH w T) * (unit * unit) := by
    unfold omega
    calc (rawLB (energy w T) : ℝ) * downH s (signed s (dH w T)) ≤ (boltz (energy w T) * unit) * (Real.exp (-(kappa t * dH w T)) * unit) :=
          mul_le_mul h5 h6 (Nat.cast_nonneg _) (mul_nonneg (boltz_nonneg _) hu.le)
      _ = _ := by ring
  refine le_of_mul_le_mul_right ?_ (mul_pos hu hu)
  calc (p : ℝ) * ZAt t w * (unit * unit) ≤ p * real (c.W 0) * (unit * unit) :=
        mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left hZ' hp.le) (mul_pos hu hu).le
    _ = p * c.W 0 * unit := by unfold real; field_simp [hu.ne']
    _ ≤ q * (rawLB (energy w T) * downH s (signed s (dH w T))) := h4
    _ ≤ q * (omega (kappa t) (energy w T) (dH w T) * (unit * unit)) := mul_le_mul_of_nonneg_left h7 hq.le
    _ = _ := by ring

/-! ## The two ends of the interval -/

/-- 20 °C in Kelvin. -/
noncomputable def T20 : ℝ := 293.15
/-- 42 °C in Kelvin. -/
noncomputable def T42 : ℝ := 315.15

/-- `⌊2^100 e^(10 κ)⌋` at 20 °C. -/
def step20 : Step := ⟨1279634455716284123440813498026, false⟩
/-- `⌊2^100 e^(10 |κ|)⌋` at 42 °C. -/
def step42 : Step := ⟨1270918017170854734529917394383, true⟩

private theorem enclose {x : ℝ} (hx0 : 0 ≤ x) (hx1 : x ≤ 1) {N : Nat} (h1 : (N : ℝ) / 2 ^ 100 ≤ ∑ k ∈ Finset.range 12, x ^ k / k.factorial)
    (h2 : ∑ k ∈ Finset.range 12, x ^ k / k.factorial + x ^ 12 * (12 + 1) / (Nat.factorial 12 * 12) ≤ (N + 1 : ℝ) / 2 ^ 100) :
    (N : ℝ) / 2 ^ 100 ≤ Real.exp x ∧ Real.exp x ≤ (N + 1 : ℝ) / 2 ^ 100 :=
  ⟨h1.trans (Real.sum_le_exp_of_nonneg hx0 12), (Real.exp_bound' hx0 hx1 (n := 12) (by norm_num)).trans (by exact_mod_cast h2)⟩

theorem kappa20 : 10 * |kappa T20| = 10 * ((310.15 - 293.15) / (293.15 * 310.15) / 0.198717) := by
  have h : kappa T20 = (310.15 - 293.15) / (293.15 * 310.15) / 0.198717 := by unfold kappa T20 T37 gasR; norm_num
  rw [h, abs_of_nonneg (by norm_num)]

theorem kappa42 : 10 * |kappa T42| = 10 * ((315.15 - 310.15) / (315.15 * 310.15) / 0.198717) := by
  have h : kappa T42 = -((315.15 - 310.15) / (315.15 * 310.15) / 0.198717) := by unfold kappa T42 T37 gasR; norm_num
  rw [h, abs_neg, abs_of_nonneg (by norm_num)]

theorem step20_ok : StepOK step20 (kappa T20) := by
  have h := enclose (x := 10 * ((310.15 - 293.15) / (293.15 * 310.15) / 0.198717)) (by norm_num) (by norm_num) (N := step20.num)
    (by unfold step20; simp only [Finset.sum_range_succ, Finset.sum_range_zero, Nat.factorial]; norm_num)
    (by unfold step20; simp only [Finset.sum_range_succ, Finset.sum_range_zero, Nat.factorial]; norm_num)
  refine ⟨?_, by rw [kappa20]; exact h.1, by rw [kappa20]; exact h.2, by decide⟩
  simp only [step20, Bool.false_eq_true, ite_false]; unfold kappa T20 T37 gasR; norm_num

theorem step42_ok : StepOK step42 (kappa T42) := by
  have h := enclose (x := 10 * ((315.15 - 310.15) / (315.15 * 310.15) / 0.198717)) (by norm_num) (by norm_num) (N := step42.num)
    (by unfold step42; simp only [Finset.sum_range_succ, Finset.sum_range_zero, Nat.factorial]; norm_num)
    (by unfold step42; simp only [Finset.sum_range_succ, Finset.sum_range_zero, Nat.factorial]; norm_num)
  refine ⟨?_, by rw [kappa42]; exact h.1, by rw [kappa42]; exact h.2, by decide⟩
  simp only [step42, ite_true]; unfold kappa T42 T37 gasR; norm_num

end Frontiers
