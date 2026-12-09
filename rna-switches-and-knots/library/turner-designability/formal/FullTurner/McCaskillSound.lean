/-
McCaskill's recursion for the partition function, proved as an identity over all secondary structures, and the
soundness of rational certificates derived from it.

* `arcZ_eq`, `forestZ_succ`: the exact recursion.  `arcZ i s` is the sum over all contents of the pair `(i, i+s+1)`
  (the table `Qb`); `forestZ c m i s` is the sum over all structures on `s` sites from `i` with at least `m` branches in
  a surrounding loop (the tables `Q` for the exterior loop, `Qm` for `m = 1`, and `Qm · Qm1` for `m = 2`).
* `partition_le_of_upper`, `partition_ge_of_lower`: tables that satisfy the recursion with `≥` (with `≤`) bound the
  partition function from above (from below).
* `prob_ge_of_check`: a finite integer certificate proves `P(T | w) ≥ p / q`.
Author: Pomirleanu Vlad-Andrei
-/
import FullTurner.Boltzmann
namespace FullTurner
open Turner (Base SS site allFrom allFrom_spec)

/-! ## Finite sums -/

/-- `f s + f (s+1) + … + f (s+c-1)` -/
noncomputable def sumR (f : Nat → ℝ) : Nat → Nat → ℝ
  | 0, _ => 0
  | c + 1, s => f s + sumR f c (s + 1)

theorem sumR_congr {f g : Nat → ℝ} : ∀ {c s : Nat}, (∀ k, s ≤ k → k < s + c → f k = g k) → sumR f c s = sumR g c s
  | 0, _, _ => rfl
  | c + 1, s, h => by
    simp only [sumR]
    rw [h s le_rfl (by omega), sumR_congr fun k h1 h2 => h k (by omega) (by omega)]

theorem sumR_le {f g : Nat → ℝ} : ∀ {c s : Nat}, (∀ k, s ≤ k → k < s + c → f k ≤ g k) → sumR f c s ≤ sumR g c s
  | 0, _, _ => le_rfl
  | c + 1, s, h => add_le_add (h s le_rfl (by omega)) (sumR_le fun k h1 h2 => h k (by omega) (by omega))

theorem sumR_nonneg {f : Nat → ℝ} : ∀ {c s : Nat}, (∀ k, s ≤ k → k < s + c → 0 ≤ f k) → 0 ≤ sumR f c s
  | 0, _, _ => le_rfl
  | c + 1, s, h => add_nonneg (h s le_rfl (by omega)) (sumR_nonneg fun k h1 h2 => h k (by omega) (by omega))

theorem sumR_mul (a : ℝ) (f : Nat → ℝ) : ∀ c s, a * sumR f c s = sumR (fun k => a * f k) c s
  | 0, _ => by simp [sumR]
  | c + 1, s => by simp only [sumR, mul_add, sumR_mul a f c (s + 1)]

theorem sumR_shift (f : Nat → ℝ) (d : Nat) : ∀ c s, sumR (fun k => f (k + d)) c s = sumR f c (s + d)
  | 0, _ => rfl
  | c + 1, s => by simp only [sumR, sumR_shift f d c (s + 1)]; rw [show s + 1 + d = s + d + 1 by omega]

/-- Sum over all structures with `n` sites. -/
noncomputable def sumSS (n : Nat) (F : SS → ℝ) : ℝ := ((listSS n).map F).sum

theorem sumSS_eq (n : Nat) (F : SS → ℝ) : sumSS n F = ∑ S ∈ structures n, F S := rfl

theorem sumSS_congr {n : Nat} {F G : SS → ℝ} (h : ∀ S, S.size = n → F S = G S) : sumSS n F = sumSS n G := by
  rw [sumSS_eq, sumSS_eq]; exact Finset.sum_congr rfl fun S hS => h S (mem_structures.1 hS)

theorem sumSS_add (n : Nat) (F G : SS → ℝ) : sumSS n (fun S => F S + G S) = sumSS n F + sumSS n G := by
  simp only [sumSS_eq, Finset.sum_add_distrib]

theorem sumSS_mul (n : Nat) (a : ℝ) (F : SS → ℝ) : sumSS n (fun S => a * F S) = a * sumSS n F := by
  simp only [sumSS_eq, Finset.mul_sum]

theorem sumSS_nonneg {n : Nat} {F : SS → ℝ} (h : ∀ S, 0 ≤ F S) : 0 ≤ sumSS n F := by
  rw [sumSS_eq]; exact Finset.sum_nonneg fun S _ => h S

theorem sumSS_zero (F : SS → ℝ) : sumSS 0 F = F .nil := by simp [sumSS, listSS]

private theorem sum_finRange (f : Nat → ℝ) : ∀ n, ((List.finRange n).map fun a : Fin n => f a).sum = sumR f n 0
  | 0 => by simp [sumR]
  | n + 1 => by
    rw [List.finRange_succ, List.map_cons, List.sum_cons, List.map_map]
    have := sum_finRange (fun k => f (k + 1)) n
    simp only [sumR]
    rw [← sumR_shift f 1 n 0, ← this]
    simp [Function.comp_def]

private theorem sum_flatMap {α β : Type} (f : α → List β) (g : β → ℝ) :
    ∀ l : List α, ((l.flatMap f).map g).sum = (l.map fun a => ((f a).map g).sum).sum
  | [] => rfl
  | a :: l => by rw [List.flatMap_cons, List.map_append, List.sum_append, sum_flatMap f g l]; rfl

/-- The first site is unpaired, or it is paired and encloses `a` sites. -/
theorem sumSS_succ (n : Nat) (F : SS → ℝ) : sumSS (n + 1) F = sumSS n (fun r => F (.dot r)) +
    sumR (fun a => sumSS a fun x => sumSS (n - 1 - a) fun r => F (.arc x r)) n 0 := by
  rw [← sum_finRange]
  unfold sumSS
  rw [listSS, List.map_append, List.sum_append, List.map_map]
  congr 1
  rw [sum_flatMap]
  congr 1
  refine List.map_congr_left fun a _ => ?_
  rw [sum_flatMap]
  congr 1
  refine List.map_congr_left fun x _ => ?_
  rw [List.map_map]
  rfl

/-! ## Sums over structures with no or one outermost pair -/

/-- There is exactly one structure without pairs. -/
theorem sumSS_unpaired (c : ℝ) : ∀ s i, sumSS s (fun r => if r.tops i = [] then c else 0) = c := by
  intro s
  induction s with
  | zero => intro i; simp [sumSS_zero, SS.tops]
  | succ s ih =>
    intro i
    rw [sumSS_succ]
    have h1 : sumSS s (fun r => if (SS.dot r).tops i = [] then c else 0) = c := ih (i + 1)
    have h2 : sumR (fun a => sumSS a fun x => sumSS (s - 1 - a) fun r => if (SS.arc x r).tops i = [] then c else 0) s 0 = 0 := by
      have : ∀ a, (sumSS a fun x => sumSS (s - 1 - a) fun r => if (SS.arc x r).tops i = [] then c else 0) = 0 := by
        intro a; simp [SS.tops, sumSS_eq]
      rw [sumR_congr (g := fun _ => (0 : ℝ) * 0) fun k _ _ => by rw [this, mul_zero], ← sumR_mul, zero_mul]
    rw [h1, h2, add_zero]

/-- `G k y` if the structure has exactly one outermost pair, which starts at `k` and has content `y`; otherwise 0. -/
noncomputable def single (G : Nat → SS → ℝ) : List (Nat × SS) → ℝ
  | [(k, y)] => G k y
  | _ => 0

/-- Structures with one outermost pair are determined by this pair `(k, l)` and its content. -/
theorem sumSS_single (G : Nat → SS → ℝ) : ∀ s i, sumSS s (fun x => single G (x.tops i)) =
    sumR (fun k => sumR (fun l => sumSS (l - (k + 1)) (G k)) (i + s - (k + 1)) (k + 1)) s i := by
  intro s
  induction s with
  | zero => intro i; simp [sumSS_zero, SS.tops, single, sumR]
  | succ s ih =>
    intro i
    rw [sumSS_succ]
    have h1 : sumSS s (fun r => single G ((SS.dot r).tops i)) =
        sumR (fun k => sumR (fun l => sumSS (l - (k + 1)) (G k)) (i + (s + 1) - (k + 1)) (k + 1)) s (i + 1) := by
      refine (ih (i + 1)).trans (sumR_congr fun k _ _ => ?_)
      rw [show i + 1 + s - (k + 1) = i + (s + 1) - (k + 1) by omega]
    have h2 : ∀ a, (sumSS a fun x => sumSS (s - 1 - a) fun r => single G ((SS.arc x r).tops i)) = sumSS a (G i) := by
      intro a
      refine sumSS_congr fun x _ => ?_
      refine Eq.trans ?_ (sumSS_unpaired (G i x) (s - 1 - a) (i + x.size + 2))
      refine sumSS_congr fun r _ => ?_
      simp only [SS.tops]
      cases r.tops (i + x.size + 2) <;> simp [single]
    rw [h1, sumR_congr (g := fun a => sumSS a (G i)) fun a _ _ => h2 a, add_comm]
    simp only [sumR]
    congr 1
    have h3 := sumR_shift (fun l => sumSS (l - (i + 1)) (G i)) (i + 1) s 0
    simp only [Nat.add_sub_cancel, Nat.zero_add] at h3
    rw [h3, show i + (s + 1) - (i + 1) = s by omega]

/-! ## The exact recursion -/

namespace Loops
variable (L : Loops)

/-- Weight of a structure on the sites from `i` on, in the loop `c`, if it has at least `m` branches. -/
noncomputable def forestW (c : Ctx) (m i : Nat) (S : SS) : ℝ :=
  if L.ok i S = true ∧ m ≤ (S.tops i).length then boltz (L.forestE c i S) else 0

/-- Weight of the content `x` of the pair at site `i`. -/
noncomputable def arcW (i : Nat) (x : SS) : ℝ := if L.ok (i + 1) x = true then boltz (L.arcE i x) else 0

/-- Partition function of `s` sites from `i` on, in the loop `c`, with at least `m` branches. -/
noncomputable def forestZ (c : Ctx) (m i s : Nat) : ℝ := sumSS s (L.forestW c m i)

/-- Partition function of the inside of the pair `(i, i + s + 1)`. -/
noncomputable def arcZ (i s : Nat) : ℝ := sumSS s (L.arcW i)

variable {L}

theorem forestZ_nonneg (c : Ctx) (m i s : Nat) : 0 ≤ L.forestZ c m i s :=
  sumSS_nonneg fun S => by unfold forestW; split <;> simp [boltz_nonneg]

theorem arcZ_nonneg (i s : Nat) : 0 ≤ L.arcZ i s :=
  sumSS_nonneg fun S => by unfold arcW; split <;> simp [boltz_nonneg]

theorem forestZ_zero (c : Ctx) (m i : Nat) : L.forestZ c m i 0 = if m = 0 then 1 else 0 := by
  simp [forestZ, sumSS_zero, forestW, ok, SS.tops, forestE]

/-- **Recursion for a loop**: the first site is unpaired, or it opens a branch. -/
theorem forestZ_succ (c : Ctx) (m i s : Nat) : L.forestZ c m i (s + 1) = boltz c.u * L.forestZ c m (i + 1) s +
    sumR (fun k => if L.pair i k = true then
      boltz (c.br i k) * L.arcZ i (k - (i + 1)) * L.forestZ c (m - 1) (k + 1) (i + s - k) else 0) s (i + 1) := by
  unfold forestZ
  rw [sumSS_succ, ← sumSS_mul]
  congr 1
  · refine sumSS_congr fun r _ => ?_
    simp only [forestW, ok, SS.tops, forestE, boltz_add]
    split <;> simp
  · have h3 := sumR_shift (fun k => if L.pair i k = true then
      boltz (c.br i k) * L.arcZ i (k - (i + 1)) * sumSS (i + s - k) (L.forestW c (m - 1) (k + 1)) else 0) (i + 1) s 0
    rw [Nat.zero_add] at h3
    rw [← h3]
    refine sumR_congr fun a _ ha => ?_
    rw [show a + (i + 1) - (i + 1) = a by omega, show i + s - (a + (i + 1)) = s - 1 - a by omega]
    have e : ∀ x : SS, x.size = a → (sumSS (s - 1 - a) fun r => L.forestW c m i (.arc x r)) =
        if L.pair i (a + (i + 1)) = true then
          (boltz (c.br i (a + (i + 1))) * sumSS (s - 1 - a) (L.forestW c (m - 1) (a + (i + 1) + 1))) * L.arcW i x else 0 := by
      intro x hx
      have e1 : i + x.size + 1 = a + (i + 1) := by omega
      have e2 : i + x.size + 2 = a + (i + 1) + 1 := by omega
      by_cases hp : L.pair i (a + (i + 1)) = true
      · rw [ite_eq_left hp, mul_assoc, mul_comm (sumSS _ _), ← mul_assoc, ← sumSS_mul]
        refine sumSS_congr fun r _ => ?_
        simp only [forestW, arcW, ok, SS.tops, forestE, List.length_cons, e1, e2, hp, Bool.true_and, Bool.and_eq_true]
        by_cases h1 : L.ok (i + 1) x = true
        · by_cases h2 : L.ok (a + (i + 1) + 1) r = true
          · by_cases h4 : m ≤ (r.tops (a + (i + 1) + 1)).length + 1
            · rw [ite_eq_left ⟨⟨h1, h2⟩, h4⟩, ite_eq_left h1, ite_eq_left ⟨h2, by omega⟩, boltz_add, boltz_add]
            · rw [ite_eq_right fun h => h4 h.2, ite_eq_right (fun h : _ ∧ _ => h4 (by omega)), mul_zero]
          · rw [ite_eq_right fun h => h2 h.1.2, ite_eq_right (fun h : _ ∧ _ => h2 h.1), mul_zero]
        · rw [ite_eq_right fun h => h1 h.1.1, ite_eq_right h1]; simp
      · rw [ite_eq_right hp]
        have : ∀ r, L.forestW c m i (.arc x r) = 0 * 0 := by
          intro r
          simp only [forestW, ok, e1]
          rw [ite_eq_right (by simp [hp]), mul_zero]
        rw [sumSS_congr fun r _ => this r, sumSS_mul, zero_mul]
    rw [sumSS_congr e]
    split
    · rw [sumSS_mul]; unfold arcZ; ring
    · rw [sumSS_congr (G := fun _ => (0 : ℝ) * 0) fun _ _ => (mul_zero _).symm, sumSS_mul, zero_mul]

theorem ok_eq_all (S : SS) : ∀ i, L.ok i S = true ↔
    ∀ p ∈ S.tops i, L.pair p.1 (p.1 + p.2.size + 1) = true ∧ L.ok (p.1 + 1) p.2 = true := by
  induction S with
  | nil => intro i; simp [ok, SS.tops]
  | dot r ih => intro i; simpa [ok, SS.tops] using ih (i + 1)
  | arc x r _ ihr =>
    intro i
    simp only [ok, SS.tops, Bool.and_eq_true, List.mem_cons, forall_eq_or_imp, ihr]

/-- **Recursion for a pair**: hairpin loop, interior loop with inner pair `(k, l)`, or multiloop. -/
theorem arcZ_eq (i s : Nat) : L.arcZ i s = boltz (L.hairpin i (i + s + 1)) +
    sumR (fun k => sumR (fun l => if L.pair k l = true then
      boltz (L.interior i (i + s + 1) k l) * L.arcZ k (l - (k + 1)) else 0) (i + s + 1 - (k + 1)) (k + 1)) s (i + 1) +
    boltz (L.mlClose i (i + s + 1)) * L.forestZ L.mlCtx 2 (i + 1) s := by
  have hs := sumSS_single (fun k y => if L.pair k (k + y.size + 1) = true then
    boltz (L.interior i (i + s + 1) k (k + y.size + 1)) * L.arcW k y else 0) s (i + 1)
  have h1 : sumR (fun k => sumR (fun l => if L.pair k l = true then
      boltz (L.interior i (i + s + 1) k l) * L.arcZ k (l - (k + 1)) else 0) (i + s + 1 - (k + 1)) (k + 1)) s (i + 1) =
      sumSS s fun x => single (fun k y => if L.pair k (k + y.size + 1) = true then
        boltz (L.interior i (i + s + 1) k (k + y.size + 1)) * L.arcW k y else 0) (x.tops (i + 1)) := by
    rw [hs]
    refine sumR_congr fun k _ _ => ?_
    rw [show i + 1 + s - (k + 1) = i + s + 1 - (k + 1) by omega]
    refine sumR_congr fun l hl _ => ?_
    have e : ∀ y : SS, y.size = l - (k + 1) → (if L.pair k (k + y.size + 1) = true then
        boltz (L.interior i (i + s + 1) k (k + y.size + 1)) * L.arcW k y else 0) =
        (if L.pair k l = true then boltz (L.interior i (i + s + 1) k l) else 0) * L.arcW k y := by
      intro y hy
      rw [show k + y.size + 1 = l by omega]
      split <;> simp
    rw [sumSS_congr e, sumSS_mul]
    unfold arcZ
    split <;> simp
  have h2 := sumSS_unpaired (boltz (L.hairpin i (i + s + 1))) s (i + 1)
  rw [h1, ← h2]
  unfold arcZ forestZ
  rw [← sumSS_mul, ← sumSS_add, ← sumSS_add]
  refine sumSS_congr fun x hx => ?_
  subst hx
  have hok := L.ok_eq_all x (i + 1)
  match ht : x.tops (i + 1) with
  | [] =>
    have h : L.ok (i + 1) x = true := hok.2 (by simp [ht])
    simp [arcW, forestW, h, ht, single, L.arcE_hairpin ht]
  | [(k, y)] =>
    rw [ht] at hok
    simp only [List.mem_singleton, forall_eq] at hok
    simp only [arcW, forestW, ht, single, List.length_singleton, reduceCtorEq, ite_false, zero_add,
      show ¬ (2 ≤ 1) by omega, and_false, mul_zero, add_zero]
    by_cases hp : L.pair k (k + y.size + 1) = true
    · rw [ite_eq_left hp]
      by_cases hy : L.ok (k + 1) y = true
      · rw [ite_eq_left (hok.2 ⟨hp, hy⟩), ite_eq_left hy, L.arcE_interior ht, boltz_add]
      · rw [ite_eq_right fun h => hy (hok.1 h).2, ite_eq_right hy, mul_zero]
    · rw [ite_eq_right hp, ite_eq_right fun h => hp (hok.1 h).1]
  | a :: b :: t =>
    have hl : 2 ≤ (x.tops (i + 1)).length := by rw [ht]; simp
    have e := L.arcE_multi hl
    rw [← ht]
    simp only [arcW, forestW, hl, and_true]
    have e1 : (if x.tops (i + 1) = [] then boltz (L.hairpin i (i + x.size + 1)) else 0) = 0 := by rw [ht]; simp
    have e2 : ∀ G, single G (x.tops (i + 1)) = 0 := fun G => by rw [ht]; rfl
    rw [e1, e2, zero_add, zero_add]
    split
    · rw [e, boltz_add]
    · rw [mul_zero]

/-- The partition function is the sum for the exterior loop. -/
theorem partition_eq (n : Nat) : L.partition n = L.forestZ L.extCtx 0 0 n := by
  unfold partition ensemble forestZ
  rw [sumSS_eq, Finset.sum_filter]
  refine Finset.sum_congr rfl fun S hS => ?_
  simp only [Compat, mem_structures.1 hS, true_and, forestW, Nat.zero_le, and_true, ← L.energy_forest]
  rfl

end Loops

/-! ## Upper and lower tables -/

/-- `t m i` bounds the sums over `[i, e)` with at least `m ≤ M` branches in the loop `c` from above. -/
structure RowUpper (L : Loops) (V : Nat → Nat → ℝ) (c : Ctx) (M : Nat) (t : Nat → Nat → ℝ) (e : Nat) : Prop where
  stop : 1 ≤ t 0 e
  nonneg : ∀ m i, m ≤ M → i ≤ e → 0 ≤ t m i
  step : ∀ m i, m ≤ M → i < e → boltz c.u * t m (i + 1) +
    sumR (fun k => if L.pair i k = true then boltz (c.br i k) * V i k * t (m - 1) (k + 1) else 0) (e - (i + 1)) (i + 1) ≤ t m i

/-- The McCaskill inequalities for upper bounds: `V` is `Qb`, `R` is `Qm` with at least 0, 1, 2 branches, `W` is `Q`. -/
structure Upper (L : Loops) (n : Nat) (V : Nat → Nat → ℝ) (R : Nat → Nat → Nat → ℝ) (W : Nat → ℝ) : Prop where
  pair : ∀ i j, i < j → j < n → L.pair i j = true → boltz (L.hairpin i j) +
    sumR (fun k => sumR (fun l => if L.pair k l = true then boltz (L.interior i j k l) * V k l else 0) (j - (k + 1)) (k + 1))
      (j - (i + 1)) (i + 1) + boltz (L.mlClose i j) * R 2 (i + 1) j ≤ V i j
  inner : ∀ e, e ≤ n → RowUpper L V L.mlCtx 2 (fun m i => R m i e) e
  outer : RowUpper L V L.extCtx 0 (fun _ i => W i) n

/-- `t m i` bounds the sums over `[i, e)` with at least `m ≤ M` branches in the loop `c` from below. -/
structure RowLower (L : Loops) (V : Nat → Nat → ℝ) (c : Ctx) (M : Nat) (t : Nat → Nat → ℝ) (e : Nat) : Prop where
  stop : t 0 e ≤ 1
  stop' : ∀ m, 0 < m → m ≤ M → t m e ≤ 0
  nonneg : ∀ m i, m ≤ M → i ≤ e → 0 ≤ t m i
  step : ∀ m i, m ≤ M → i < e → t m i ≤ boltz c.u * t m (i + 1) +
    sumR (fun k => if L.pair i k = true then boltz (c.br i k) * V i k * t (m - 1) (k + 1) else 0) (e - (i + 1)) (i + 1)

/-- The McCaskill inequalities for lower bounds. -/
structure Lower (L : Loops) (n : Nat) (V : Nat → Nat → ℝ) (R : Nat → Nat → Nat → ℝ) (W : Nat → ℝ) : Prop where
  pair : ∀ i j, i < j → j < n → L.pair i j = true → V i j ≤ boltz (L.hairpin i j) +
    sumR (fun k => sumR (fun l => if L.pair k l = true then boltz (L.interior i j k l) * V k l else 0) (j - (k + 1)) (k + 1))
      (j - (i + 1)) (i + 1) + boltz (L.mlClose i j) * R 2 (i + 1) j
  inner : ∀ e, e ≤ n → RowLower L V L.mlCtx 2 (fun m i => R m i e) e
  outer : RowLower L V L.extCtx 0 (fun _ i => W i) n

section Bounds
variable {L : Loops} {n : Nat} {V : Nat → Nat → ℝ} {R : Nat → Nat → Nat → ℝ} {W : Nat → ℝ}

/-- Upper bound for one loop, if the pairs in it are bounded. -/
theorem forestZ_le {c : Ctx} {M e : Nat} {t : Nat → Nat → ℝ} (h : RowUpper L V c M t e) : ∀ s i m, m ≤ M → i + s = e →
    (∀ i' a, i ≤ i' → i' + a + 1 < e → L.pair i' (i' + a + 1) = true → L.arcZ i' a ≤ V i' (i' + a + 1)) →
    L.forestZ c m i s ≤ t m i := by
  intro s
  induction s using Nat.strong_induction_on with
  | _ s ih =>
    intro i m hm he hV
    cases s with
    | zero =>
      obtain rfl : i = e := by omega
      rw [Loops.forestZ_zero]
      split
      · rename_i h0; subst h0; exact h.stop
      · exact h.nonneg m i hm le_rfl
    | succ s =>
      rw [Loops.forestZ_succ]
      refine le_trans (add_le_add (mul_le_mul_of_nonneg_left (ih s (by omega) (i + 1) m hm (by omega)
        fun i' a h1 => hV i' a (by omega)) (boltz_nonneg _)) ?_) (h.step m i hm (by omega))
      rw [show e - (i + 1) = s by omega]
      refine sumR_le fun k h1 h2 => ?_
      split
      · rename_i hp
        have e1 : i + (k - (i + 1)) + 1 = k := by omega
        have h3 := hV i (k - (i + 1)) le_rfl (by omega) (by rw [e1]; exact hp)
        rw [e1] at h3
        have h4 := ih (i + s - k) (by omega) (k + 1) (m - 1) (by omega) (by omega) fun i' a h1 => hV i' a (by omega)
        exact mul_le_mul (mul_le_mul_of_nonneg_left h3 (boltz_nonneg _)) h4 (Loops.forestZ_nonneg _ _ _ _)
          (mul_nonneg (boltz_nonneg _) ((Loops.arcZ_nonneg _ _).trans h3))
      · exact le_rfl

/-- Upper bound for every pair. -/
theorem arcZ_le (h : Upper L n V R W) : ∀ s i, i + s + 1 < n → L.pair i (i + s + 1) = true →
    L.arcZ i s ≤ V i (i + s + 1) := by
  intro s
  induction s using Nat.strong_induction_on with
  | _ s ih =>
    intro i hn hp
    rw [Loops.arcZ_eq]
    have h0 := h.pair i (i + s + 1) (by omega) hn hp
    rw [show i + s + 1 - (i + 1) = s by omega] at h0
    refine le_trans (add_le_add (add_le_add le_rfl ?_) ?_) h0
    · refine sumR_le fun k h1 h2 => sumR_le fun l h3 h4 => ?_
      split
      · rename_i hq
        have e1 : k + (l - (k + 1)) + 1 = l := by omega
        have := ih (l - (k + 1)) (by omega) k (by omega) (by rw [e1]; exact hq)
        rw [e1] at this
        exact mul_le_mul_of_nonneg_left this (boltz_nonneg _)
      · exact le_rfl
    · refine mul_le_mul_of_nonneg_left ?_ (boltz_nonneg _)
      exact forestZ_le (h.inner (i + s + 1) (by omega)) s (i + 1) 2 le_rfl (by omega)
        fun i' a h1 h2 hq => ih a (by omega) i' (by omega) hq

/-- **McCaskill soundness, upper bound**: `Z ≤ W 0`. -/
theorem partition_le_of_upper (h : Upper L n V R W) : L.partition n ≤ W 0 := by
  rw [Loops.partition_eq]
  exact forestZ_le h.outer n 0 0 le_rfl (by omega) fun i' a _ h2 hq => arcZ_le h a i' h2 hq

/-- Lower bound for one loop, if the pairs in it are bounded. -/
theorem forestZ_ge {c : Ctx} {M e : Nat} {t : Nat → Nat → ℝ} (h : RowLower L V c M t e) : ∀ s i m, m ≤ M → i + s = e →
    (∀ i' a, i ≤ i' → i' + a + 1 < e → L.pair i' (i' + a + 1) = true → V i' (i' + a + 1) ≤ L.arcZ i' a) →
    t m i ≤ L.forestZ c m i s := by
  intro s
  induction s using Nat.strong_induction_on with
  | _ s ih =>
    intro i m hm he hV
    cases s with
    | zero =>
      obtain rfl : i = e := by omega
      rw [Loops.forestZ_zero]
      split
      · rename_i h0; subst h0; exact h.stop
      · exact h.stop' m (by omega) hm
    | succ s =>
      rw [Loops.forestZ_succ]
      refine le_trans (h.step m i hm (by omega)) (add_le_add (mul_le_mul_of_nonneg_left (ih s (by omega) (i + 1) m hm (by omega)
        fun i' a h1 => hV i' a (by omega)) (boltz_nonneg _)) ?_)
      rw [show e - (i + 1) = s by omega]
      refine sumR_le fun k h1 h2 => ?_
      split
      · rename_i hp
        have e1 : i + (k - (i + 1)) + 1 = k := by omega
        have h3 := hV i (k - (i + 1)) le_rfl (by omega) (by rw [e1]; exact hp)
        rw [e1] at h3
        have h4 := ih (i + s - k) (by omega) (k + 1) (m - 1) (by omega) (by omega) fun i' a h1 => hV i' a (by omega)
        exact mul_le_mul (mul_le_mul_of_nonneg_left h3 (boltz_nonneg _)) h4 (h.nonneg _ _ (by omega) (by omega))
          (mul_nonneg (boltz_nonneg _) (Loops.arcZ_nonneg _ _))
      · exact le_rfl

/-- Lower bound for every pair. -/
theorem arcZ_ge (h : Lower L n V R W) : ∀ s i, i + s + 1 < n → L.pair i (i + s + 1) = true →
    V i (i + s + 1) ≤ L.arcZ i s := by
  intro s
  induction s using Nat.strong_induction_on with
  | _ s ih =>
    intro i hn hp
    rw [Loops.arcZ_eq]
    have h0 := h.pair i (i + s + 1) (by omega) hn hp
    rw [show i + s + 1 - (i + 1) = s by omega] at h0
    refine le_trans h0 (add_le_add (add_le_add le_rfl ?_) ?_)
    · refine sumR_le fun k h1 h2 => sumR_le fun l h3 h4 => ?_
      split
      · rename_i hq
        have e1 : k + (l - (k + 1)) + 1 = l := by omega
        have := ih (l - (k + 1)) (by omega) k (by omega) (by rw [e1]; exact hq)
        rw [e1] at this
        exact mul_le_mul_of_nonneg_left this (boltz_nonneg _)
      · exact le_rfl
    · refine mul_le_mul_of_nonneg_left ?_ (boltz_nonneg _)
      exact forestZ_ge (h.inner (i + s + 1) (by omega)) s (i + 1) 2 le_rfl (by omega)
        fun i' a h1 h2 hq => ih a (by omega) i' (by omega) hq

/-- **McCaskill soundness, lower bound**: `W 0 ≤ Z`. -/
theorem partition_ge_of_lower (h : Lower L n V R W) : W 0 ≤ L.partition n := by
  rw [Loops.partition_eq]
  exact forestZ_ge h.outer n 0 0 le_rfl (by omega) fun i' a _ h2 hq => arcZ_ge h a i' h2 hq

end Bounds

end FullTurner
