/-
Correctness of the program in `Core.lean` for every commutative semiring.

`Rec` collects the recurrences between the exact values.  `total_rel`: if the operations and the weights of the program
represent those of the semiring (relation `ρ`), then the program returns a representation of the exact value.  With
`ρ = (· = ·)` this is exactness; with intervals it gives rigorous bounds; with counts cut off at 2 it decides uniqueness.
Author: Pomirleanu Vlad-Andrei
-/
import Tier1.Core
import Mathlib.Algebra.BigOperators.Intervals
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Tactic.Ring
set_option linter.unusedSectionVars false
namespace Tier1
open Finset Tick

/-! ## The recurrences -/

section Exact
variable {R : Type} [CommSemiring R]

/-- Weight of the interior loop with outer pair `(i, j)` and `a`, `b` unpaired sites. -/
def Weights.inter (A : Weights R) (i j a b : Nat) : R :=
  if 2 ≤ a ∧ 2 ≤ b ∧ 6 ≤ a + b then
    A.init (a + b) * A.outer i j * (A.asym ((a - b) + (b - a)) * A.inner (i + 1 + a) (j - 1 - b))
  else A.small i j a b

/-- The exact values of the tables satisfy the recurrences of the grammar. -/
structure Rec (A : Weights R) (B : Nat) (V M1 M0 M : Nat → Nat → R) (W : Nat → R) : Prop where
  V_pair : ∀ i j, i < j → A.pair i j = true → V i j = A.hairpin i j +
    ∑ s ∈ range (min (B + 1) (j - i - 2)), ∑ a ∈ range (s + 1),
      A.inter i j a (s - a) * V (i + 1 + a) (j - 1 - (s - a)) +
    A.mlClose i j * ∑ k ∈ Ico (i + 1 + 1) j, M (i + 1) k * M1 k j
  V_zero : ∀ i j, ¬ (i < j ∧ A.pair i j = true) → V i j = 0
  M1_step : ∀ i e, i < e → M1 i (e + 1) = A.mlBranch i e * V i e + A.mlUnp * M1 i e
  M1_zero : ∀ i e, e ≤ i + 1 → M1 i e = 0
  M0_step : ∀ i e, i < e → M0 i e = M1 i e + A.mlUnp * M0 (i + 1) e
  M0_zero : ∀ i e, e ≤ i → M0 i e = 0
  M_step : ∀ i e, i < e → M i e = M0 i e + ∑ k ∈ Ico (i + 1) e, M i k * M1 k e
  M_zero : ∀ i e, e ≤ i → M i e = 0
  W_zero : W 0 = 1
  W_step : ∀ e, W (e + 1) = W e + ∑ i ∈ range e, W i * (A.ext i e * V i e)

/-- The exact values of the table for generic interior loops. -/
def genV (A : Weights R) (V : Nat → Nat → R) (i j s : Nat) : R :=
  if 4 ≤ s ∧ s + 2 < j - i then ∑ a ∈ Ico 2 (s - 1),
    A.asym ((a - (s - a)) + ((s - a) - a)) * A.inner (i + 1 + a) (j - 1 - (s - a)) * V (i + 1 + a) (j - 1 - (s - a)) else 0

/-- **The step that avoids the quartic loop**: from `(i + 1, j - 1)` with `s - 2` unpaired sites to `(i, j)` with `s`. -/
theorem genV_step (A : Weights R) (V : Nat → Nat → R) (i j s : Nat) (h : 4 ≤ s ∧ s + 2 < j - i) :
    genV A V i j s = genV A V (i + 1) (j - 1) (s - 2) +
      A.asym (s - 4) * A.inner (i + 3) (j - 1 - (s - 2)) * V (i + 3) (j - 1 - (s - 2)) +
      (if s = 4 then 0 else A.asym (s - 4) * A.inner (i + 1 + (s - 2)) (j - 3) * V (i + 1 + (s - 2)) (j - 3)) := by
  obtain ⟨t, rfl⟩ : ∃ t, s = t + 4 := ⟨s - 4, by omega⟩
  have e0 : genV A V i j (t + 4) = ∑ a ∈ Ico 2 (t + 3),
      A.asym ((a - (t + 4 - a)) + ((t + 4 - a) - a)) * A.inner (i + 1 + a) (j - 1 - (t + 4 - a)) *
        V (i + 1 + a) (j - 1 - (t + 4 - a)) := by
    rw [genV, ite_eq_left h]; rfl
  rw [e0, Finset.sum_eq_sum_Ico_succ_bot (by omega)]
  have e1 : (2 - (t + 4 - 2)) + ((t + 4 - 2) - 2) = t + 4 - 4 := by omega
  rw [e1, show i + 1 + 2 = i + 3 by omega]
  rcases Nat.eq_zero_or_pos t with rfl | ht
  · simp [genV]
  · rw [ite_eq_right (by omega), show t + 3 = (t + 2) + 1 by omega, Finset.sum_Ico_succ_top (by omega)]
    have e2 : (t + 2 - (t + 4 - (t + 2))) + ((t + 4 - (t + 2)) - (t + 2)) = t + 4 - 4 := by omega
    rw [e2, show t + 4 - 2 = t + 2 by omega, show j - 1 - (t + 4 - (t + 2)) = j - 3 by omega]
    have e3 : genV A V (i + 1) (j - 1) (t + 2) = ∑ a ∈ Ico (2 + 1) (t + 2),
        A.asym ((a - (t + 4 - a)) + ((t + 4 - a) - a)) * A.inner (i + 1 + a) (j - 1 - (t + 4 - a)) *
          V (i + 1 + a) (j - 1 - (t + 4 - a)) := by
      rw [← Finset.sum_Ico_add' _ 2 (t + 1) 1]
      rcases Nat.lt_or_ge (t + 2) 4 with h4 | h4
      · rw [genV, ite_eq_right (by omega), Finset.Ico_eq_empty (by omega), Finset.sum_empty]
      · rw [genV, ite_eq_left (by omega), show t + 2 - 1 = t + 1 by omega]
        refine Finset.sum_congr rfl fun a ha => ?_
        rw [Finset.mem_Ico] at ha
        rw [show (a - (t + 2 - a)) + ((t + 2 - a) - a) = (a + 1 - (t + 4 - (a + 1))) + ((t + 4 - (a + 1)) - (a + 1)) by omega,
          show i + 1 + 1 + a = i + 1 + (a + 1) by omega, show j - 1 - 1 - (t + 2 - a) = j - 1 - (t + 4 - (a + 1)) by omega]
    rw [e3]; ring

/-- Loops with `s ≥ 6` unpaired sites: four of them are special, the others come from the table. -/
theorem sum_size (A : Weights R) (V : Nat → Nat → R) (i j s : Nat) (h6 : 6 ≤ s) (hs : s + 2 < j - i) :
    ∑ a ∈ range (s + 1), A.inter i j a (s - a) * V (i + 1 + a) (j - 1 - (s - a)) =
      (A.small i j 0 s * V (i + 1 + 0) (j - 1 - s) + A.small i j 1 (s - 1) * V (i + 1 + 1) (j - 1 - (s - 1))) +
      (A.small i j (s - 1) 1 * V (i + 1 + (s - 1)) (j - 1 - 1) + A.small i j s 0 * V (i + 1 + s) (j - 1 - 0)) +
      A.init s * A.outer i j * genV A V i j s := by
  have hg : genV A V i j s = ∑ a ∈ Ico 2 (s - 1),
      A.asym ((a - (s - a)) + ((s - a) - a)) * A.inner (i + 1 + a) (j - 1 - (s - a)) * V (i + 1 + a) (j - 1 - (s - a)) := by
    rw [genV, ite_eq_left ⟨by omega, hs⟩]
  have hm : A.init s * A.outer i j * genV A V i j s =
      ∑ a ∈ Ico 2 (s - 1), A.inter i j a (s - a) * V (i + 1 + a) (j - 1 - (s - a)) := by
    rw [hg, Finset.mul_sum]
    refine Finset.sum_congr rfl fun a ha => ?_
    rw [Finset.mem_Ico] at ha
    rw [Weights.inter, ite_eq_left (by omega), show a + (s - a) = s by omega]; ring
  rw [hm, Finset.range_eq_Ico, show s + 1 = (s - 1) + 1 + 1 by omega, Finset.sum_Ico_succ_top (by omega),
    Finset.sum_Ico_succ_top (by omega), Finset.sum_eq_sum_Ico_succ_bot (by omega), Finset.sum_eq_sum_Ico_succ_bot (by omega)]
  have i0 : A.inter i j 0 (s - 0) = A.small i j 0 s := by rw [Weights.inter, ite_eq_right (by omega), Nat.sub_zero]
  have i1 : A.inter i j (0 + 1) (s - (0 + 1)) = A.small i j 1 (s - 1) := by rw [Weights.inter, ite_eq_right (by omega)]
  have i2 : A.inter i j (s - 1) (s - (s - 1)) = A.small i j (s - 1) 1 := by
    rw [Weights.inter, ite_eq_right (by omega), show s - (s - 1) = 1 by omega]
  have i3 : A.inter i j (s - 1 + 1) (s - (s - 1 + 1)) = A.small i j s 0 := by
    rw [Weights.inter, ite_eq_right (by omega), show s - 1 + 1 = s by omega, Nat.sub_self]
  rw [i0, i1, i2, i3, show s - (s - 1) = 1 by omega, show s - 1 + 1 = s by omega, Nat.sub_self, Nat.sub_zero,
    show 0 + 1 = 1 by rfl, show 1 + 1 = 2 by rfl]
  ring

end Exact

/-! ## Representation of semiring elements by values of the program -/

/-- `ρ p x`: the value `p` of the program represents the element `x` of the semiring. -/
structure Repr {P R : Type} [CommSemiring R] (O : Ops P) (ρ : P → R → Prop) : Prop where
  zero : ρ O.zero 0
  one : ρ O.one 1
  add : ∀ {p q x y}, ρ p x → ρ q y → ρ (O.add p q) (x + y)
  mul : ∀ {p q x y}, ρ p x → ρ q y → ρ (O.mul p q) (x * y)

/-- The operations of a semiring. -/
def Ops.ofR (R : Type) [CommSemiring R] : Ops R := ⟨0, 1, (· + ·), (· * ·)⟩

theorem Ops.of_repr (R : Type) [CommSemiring R] : Repr (Ops.ofR R) (fun (p x : R) => p = x) :=
  ⟨rfl, rfl, fun h1 h2 => by rw [h1, h2]; rfl, fun h1 h2 => by rw [h1, h2]; rfl⟩

/-- The weights `A` represent the weights `A'`. -/
structure WRepr {P R : Type} (ρ : P → R → Prop) (A : Weights P) (A' : Weights R) : Prop where
  pair : ∀ i j, A.pair i j = A'.pair i j
  hairpin : ∀ i j, ρ (A.hairpin i j) (A'.hairpin i j)
  small : ∀ i j a b, ρ (A.small i j a b) (A'.small i j a b)
  init : ∀ s, ρ (A.init s) (A'.init s)
  asym : ∀ d, ρ (A.asym d) (A'.asym d)
  outer : ∀ i j, ρ (A.outer i j) (A'.outer i j)
  inner : ∀ i j, ρ (A.inner i j) (A'.inner i j)
  mlClose : ∀ i j, ρ (A.mlClose i j) (A'.mlClose i j)
  mlBranch : ∀ i j, ρ (A.mlBranch i j) (A'.mlBranch i j)
  mlUnp : ρ A.mlUnp A'.mlUnp
  ext : ∀ i j, ρ (A.ext i j) (A'.ext i j)

section Loops
variable {P R : Type} [CommSemiring R] {O : Ops P} {ρ : P → R → Prop}

theorem sumM_rel (hO : Repr O ρ) {f : Nat → Tick P} {g : Nat → R} : ∀ c k {acc : P} {x : R}, ρ acc x →
    (∀ m, k ≤ m → m < k + c → ρ (f m).val (g m)) → ρ (sumM O f c k acc).val (x + ∑ m ∈ Ico k (k + c), g m)
  | 0, k, acc, x, h, _ => by simpa [sumM] using h
  | c + 1, k, acc, x, h, hf => by
    simp only [sumM, val_bind]
    have := sumM_rel hO c (k + 1) (hO.add h (hf k le_rfl (by omega))) fun m h1 h2 => hf m (by omega) (by omega)
    rw [Finset.sum_eq_sum_Ico_succ_bot (by omega), ← add_assoc]
    rwa [show k + 1 + c = k + (c + 1) by omega] at this

/-- Induction principle for tables that are built entry by entry. -/
theorem build_ind {α : Type} {f : Nat → Array α → Tick α} {d : α} {Good : Nat → α → Prop} : ∀ c k (acc : Array α),
    acc.size = k → (∀ m, m < k → Good m (acc.getD m d)) →
    (∀ m acc, m < k + c → acc.size = m → (∀ l, l < m → Good l (acc.getD l d)) → Good m (f m acc).val) →
    (build f c k acc).val.size = k + c ∧ ∀ m, m < k + c → Good m ((build f c k acc).val.getD m d)
  | 0, k, acc, h1, h2, _ => ⟨h1, h2⟩
  | c + 1, k, acc, h1, h2, h3 => by
    simp only [build, val_bind]
    have := build_ind (Good := Good) (d := d) (f := f) c (k + 1) (acc.push (f k acc).val) (by simp [h1]) (by
      intro m hm
      rcases Nat.lt_or_ge m k with h | h
      · have := h2 m h
        rwa [Array.getD_eq_getD_getElem?, Array.getElem?_push_lt (by omega), ← Array.getElem?_eq_getElem,
          ← Array.getD_eq_getD_getElem?]
      · obtain rfl : m = k := by omega
        have := h3 m acc (by omega) h1 h2
        rw [Array.getD_eq_getD_getElem?, ← h1, Array.getElem?_push_size]
        simpa [h1] using this) fun m acc hm => h3 m acc (by omega)
    rwa [show k + 1 + c = k + (c + 1) by omega] at this

/-- Version for a table that starts empty. -/
theorem build_spec {α : Type} {f : Nat → Array α → Tick α} {d : α} (Good : Nat → α → Prop) (c : Nat)
    (h : ∀ m acc, m < c → acc.size = m → (∀ l, l < m → Good l (acc.getD l d)) → Good m (f m acc).val) :
    (build f c 0 #[]).val.size = c ∧ ∀ m, m < c → Good m ((build f c 0 #[]).val.getD m d) := by
  have := build_ind (f := f) (d := d) (Good := Good) c 0 #[] rfl (fun m h => by omega)
    (fun m acc hm => h m acc (by omega))
  simpa using this

/-! ## The tables of the program -/

theorem getD_push_lt {α : Type} (a : Array α) (x d : α) {m : Nat} (h : m < a.size) : (a.push x).getD m d = a.getD m d := by
  simp [Array.getD_eq_getD_getElem?, Array.getElem?_push, h, Nat.ne_of_lt h]

theorem getD_push_eq {α : Type} (a : Array α) (x d : α) {m : Nat} (h : m = a.size) : (a.push x).getD m d = x := by
  simp [Array.getD_eq_getD_getElem?, h]

variable (O ρ) in
/-- The row `z 0, …, z n`. -/
def RowRel (n : Nat) (row : Array P) (z : Nat → R) : Prop := ∀ j, j < n + 1 → ρ (row.getD j O.zero) (z j)

variable (O ρ) in
/-- The rows `n, n - 1, …, n - c + 1` of the table `Z`. -/
def TabRel (n c : Nat) (T : Array (Array P)) (Z : Nat → Nat → R) : Prop :=
  T.size = c ∧ ∀ r, r < c → RowRel O ρ n (T.getD r #[]) (Z (n - r))

theorem TabRel.look {n c : Nat} {T : Array (Array P)} {Z : Nat → Nat → R} (h : TabRel O ρ n c T Z) {i j : Nat}
    (h1 : n < i + c) (h2 : i ≤ n) (h3 : j ≤ n) : ρ (look O n T i j) (Z i j) := by
  have := h.2 (n - i) (by omega) j (by omega)
  rwa [show n - (n - i) = i by omega] at this

theorem TabRel.push {n c : Nat} {T : Array (Array P)} {Z : Nat → Nat → R} (h : TabRel O ρ n c T Z) {row : Array P}
    (hr : RowRel O ρ n row (Z (n - c))) : TabRel O ρ n (c + 1) (T.push row) Z := by
  refine ⟨by simp [h.1], fun r hrc => ?_⟩
  rcases Nat.lt_or_ge r c with h1 | h1
  · rw [getD_push_lt _ _ _ (by rw [h.1]; exact h1)]; exact h.2 r h1
  · obtain rfl : r = c := by omega
    rw [getD_push_eq _ _ _ h.1.symm]; exact hr

variable {A : Weights P} {A' : Weights R} {n B : Nat} {V M1 M0 M : Nat → Nat → R} {W : Nat → R}

/-- Values without a pair are zero, so it is enough to look at pairs. -/
theorem pair_rel (hO : Repr O ρ) (hA : WRepr ρ A A') (hV : ∀ i j, ¬ (i < j ∧ A'.pair i j = true) → V i j = 0)
    {c k l : Nat} {T : Array (Array P)} (hT : TabRel O ρ n c T V) (h1 : n < k + c) (h2 : k ≤ n) (h3 : l ≤ n)
    {p : P} {x : R} (hp : ρ p x) :
    ρ (if A.pair k l then O.mul p (look O n T k l) else O.zero) (x * V k l) := by
  split
  · exact hO.mul hp (hT.look h1 h2 h3)
  · rename_i h
    rw [hA.pair] at h
    rw [hV k l fun h' => h h'.2, mul_zero]; exact hO.zero

theorem genCell_rel (hO : Repr O ρ) (hA : WRepr ρ A A') (hR : Rec A' B V M1 M0 M W) {c i j s : Nat}
    {T prev : Array (Array P)} (hT : TabRel O ρ n c T V) (hi : i + c = n) (hj : j ≤ n)
    (hp : ∀ j s, i + 1 < j → j ≤ n → s ≤ B → ρ ((prev.getD j #[]).getD s O.zero) (genV A' V (i + 1) j s)) (hs : s ≤ B) :
    ρ (genCell O A n T prev i j s).val (genV A' V i j s) := by
  simp only [genCell, val_bind, val_pure]
  by_cases h : 4 ≤ s ∧ s + 2 < j - i
  · rw [ite_eq_left h, genV_step _ _ _ _ _ h]
    have h1 := hp (j - 1) (s - 2) (by omega) (by omega) (by omega)
    have h2 := pair_rel (A := A) hO hA hR.V_zero hT (k := i + 3) (l := j - 1 - (s - 2)) (by omega) (by omega) (by omega)
      (hO.mul (hA.asym (s - 4)) (hA.inner (i + 3) (j - 1 - (s - 2))))
    have h12 := hO.add h1 h2
    split
    · rw [add_zero]; exact h12
    · exact hO.add h12 (pair_rel (A := A) hO hA hR.V_zero hT (by omega) (by omega) (by omega)
        (hO.mul (hA.asym (s - 4)) (hA.inner (i + 1 + (s - 2)) (j - 3))))
  · rw [ite_eq_right h, genV, ite_eq_right h]; exact hO.zero

theorem smallTerm_rel (hO : Repr O ρ) (hA : WRepr ρ A A') (hR : Rec A' B V M1 M0 M W) {c i j a b : Nat}
    {T : Array (Array P)} (hT : TabRel O ρ n c T V) (hi : i + c = n) (hj : j ≤ n) (h : a + b + 2 < j - i) :
    ρ (smallTerm O A n T i j a b) (A'.small i j a b * V (i + 1 + a) (j - 1 - b)) :=
  pair_rel hO hA hR.V_zero hT (by omega) (by omega) (by omega) (hA.small i j a b)

theorem sizeCell_rel (hO : Repr O ρ) (hA : WRepr ρ A A') (hR : Rec A' B V M1 M0 M W) {c i j s : Nat}
    {T g : Array (Array P)} (hT : TabRel O ρ n c T V) (hi : i + c = n) (hj : j ≤ n)
    (hg : ∀ j s, i < j → j ≤ n → s ≤ B → ρ ((g.getD j #[]).getD s O.zero) (genV A' V i j s)) (hs : s ≤ B)
    (h : s + 2 < j - i) : ρ (sizeCell O A n T g i j s).val
      (∑ a ∈ range (s + 1), A'.inter i j a (s - a) * V (i + 1 + a) (j - 1 - (s - a))) := by
  unfold sizeCell
  split
  · rename_i h6
    simp only [val_bind]
    have := sumM_rel (f := fun a => do tick 12; pure (smallTerm O A n T i j a (s - a)))
      (g := fun a => A'.inter i j a (s - a) * V (i + 1 + a) (j - 1 - (s - a))) hO (s + 1) 0 hO.zero (by
        intro a _ ha
        simp only [val_bind, val_pure]
        rw [Weights.inter, ite_eq_right (by omega)]
        exact smallTerm_rel hO hA hR hT hi hj (by omega))
    rwa [zero_add, Nat.zero_add, ← Finset.range_eq_Ico] at this
  · rename_i h6
    simp only [val_bind, val_pure]
    rw [sum_size _ _ _ _ _ (by omega) h]
    have t := fun a b (hab : a + b = s) => smallTerm_rel (a := a) (b := b) hO hA hR hT hi hj (by omega)
    exact hO.add (hO.add (hO.add (t 0 s (by omega)) (t 1 (s - 1) (by omega)))
      (hO.add (t (s - 1) 1 (by omega)) (t s 0 (by omega))))
      (hO.mul (hO.mul (hA.init s) (hA.outer i j)) (hg j s (by omega) hj hs))

theorem multiCell_rel (hO : Repr O ρ) {c i e : Nat} {T : Array (Array P)} (hT : TabRel O ρ n c T M1) (hi : n < i + 1 + c)
    (he : e ≤ n) {m : Array P} (hm : ∀ k, i < k → k < e → ρ (m.getD k O.zero) (M i k)) :
    ρ (multiCell O n T m i e).val (∑ k ∈ Ico (i + 1) e, M i k * M1 k e) := by
  have := sumM_rel (f := fun k => do tick 6; pure (O.mul (m.getD k O.zero) (look O n T k e)))
    (g := fun k => M i k * M1 k e) hO (e - (i + 1)) (i + 1) hO.zero (by
      intro k h1 h2
      simp only [val_bind, val_pure]
      exact hO.mul (hm k (by omega) (by omega)) (hT.look (by omega) (by omega) he))
  rw [zero_add] at this
  rcases Nat.lt_or_ge (i + 1) e with h | h
  · rwa [show i + 1 + (e - (i + 1)) = e by omega] at this
  · rw [show i + 1 + (e - (i + 1)) = i + 1 by omega, Finset.Ico_self] at this
    rwa [Finset.Ico_eq_empty (by omega)]

theorem vCell_rel (hO : Repr O ρ) (hA : WRepr ρ A A') (hR : Rec A' B V M1 M0 M W) {c i j : Nat}
    {TV T1 TM g : Array (Array P)} (hV : TabRel O ρ n c TV V) (h1 : TabRel O ρ n c T1 M1) (hM : TabRel O ρ n c TM M)
    (hi : i + c = n) (hj : j ≤ n)
    (hg : ∀ j s, i < j → j ≤ n → s ≤ B → ρ ((g.getD j #[]).getD s O.zero) (genV A' V i j s)) :
    ρ (vCell O A n B TV T1 TM g i j).val (V i j) := by
  unfold vCell
  split
  · rename_i h
    rw [hA.pair] at h
    simp only [val_bind, val_pure]
    rw [hR.V_pair i j h.1 h.2]
    refine hO.add ?_ (hO.mul (hA.mlClose i j) ?_)
    · have := sumM_rel (f := sizeCell O A n TV g i j)
        (g := fun s => ∑ a ∈ range (s + 1), A'.inter i j a (s - a) * V (i + 1 + a) (j - 1 - (s - a)))
        hO (min (B + 1) (j - i - 2)) 0 (hA.hairpin i j) fun s _ hs =>
          sizeCell_rel hO hA hR hV hi hj hg (by omega) (by omega)
      rwa [Nat.zero_add, ← Finset.range_eq_Ico] at this
    · refine multiCell_rel hO h1 (by omega) hj fun k hk hkj => ?_
      exact hM.look (i := i + 1) (by omega) (by omega) (by omega)
  · rename_i h
    rw [hA.pair] at h
    simp only [val_bind, val_pure]
    rw [hR.V_zero i j h]; exact hO.zero

/-- The state after `c` rows. -/
structure StateRel (O : Ops P) (ρ : P → R → Prop) (A' : Weights R) (n B : Nat) (V M1 M0 M : Nat → Nat → R) (c : Nat)
    (T : Tab P) : Prop where
  tV : TabRel O ρ n c T.V V
  t1 : TabRel O ρ n c T.M1 M1
  t0 : TabRel O ρ n c T.M0 M0
  tM : TabRel O ρ n c T.M M
  tg : ∀ i j s, i + c = n + 1 → i < j → j ≤ n → s ≤ B → ρ ((T.g.getD j #[]).getD s O.zero) (genV A' V i j s)

theorem rowM_rel (hO : Repr O ρ) (hA : WRepr ρ A A') (hR : Rec A' B V M1 M0 M W) {c i : Nat} (hi : i + c = n) {T : Tab P}
    (hT : StateRel O ρ A' n B V M1 M0 M c T) : StateRel O ρ A' n B V M1 M0 M (c + 1) (rowM O A n B i T).val := by
  have hni : n - c = i := by omega
  simp only [rowM, val_bind, val_pure]
  -- generic loops
  have hg := build_spec (f := fun j _ => build (fun s _ => genCell O A n T.V T.g i j s) (B + 1) 0 #[]) (d := #[])
    (fun j row => ∀ s, s ≤ B → ρ (row.getD s O.zero) (genV A' V i j s)) (n + 1) (by
      intro j _ hj _ _ s hs
      exact (build_spec (f := fun s _ => genCell O A n T.V T.g i j s) (d := O.zero)
        (fun s p => ρ p (genV A' V i j s)) (B + 1) (fun s _ hs _ _ =>
          genCell_rel hO hA hR hT.tV hi (by omega) (fun j s h1 h2 h3 => hT.tg (i + 1) j s (by omega) h1 h2 h3) (by omega))).2 s
        (by omega))
  generalize (build (fun j _ => build (fun s _ => genCell O A n T.V T.g i j s) (B + 1) 0 #[]) (n + 1) 0 #[]).val = g at hg ⊢
  have hg' : ∀ j s, i < j → j ≤ n → s ≤ B → ρ ((g.getD j #[]).getD s O.zero) (genV A' V i j s) :=
    fun j s _ h2 h3 => hg.2 j (by omega) s h3
  -- pairs
  have hv := build_spec (f := fun j _ => vCell O A n B T.V T.M1 T.M g i j) (d := O.zero) (fun j p => ρ p (V i j)) (n + 1)
    (fun j _ hj _ _ => vCell_rel hO hA hR hT.tV hT.t1 hT.tM hi (by omega) hg')
  generalize (build (fun j _ => vCell O A n B T.V T.M1 T.M g i j) (n + 1) 0 #[]).val = v at hv ⊢
  -- one branch at the first site
  have h1 := build_spec (f := fun e acc => m1Cell O A v i e acc) (d := O.zero) (fun e p => ρ p (M1 i e)) (n + 1) (by
    intro e acc he _ hacc
    simp only [m1Cell, val_bind, val_pure]
    split
    · rename_i h
      obtain ⟨e, rfl⟩ : ∃ e', e = e' + 1 := ⟨e - 1, by omega⟩
      rw [hR.M1_step i e (by omega), Nat.add_sub_cancel]
      exact hO.add (hO.mul (hA.mlBranch i e) (hv.2 e (by omega))) (hO.mul hA.mlUnp (hacc e (by omega)))
    · rw [hR.M1_zero i e (by omega)]; exact hO.zero)
  generalize (build (fun e acc => m1Cell O A v i e acc) (n + 1) 0 #[]).val = m1 at h1 ⊢
  -- exactly one branch
  have h0 := build_spec (f := fun e _ => m0Cell O A n T.M0 m1 i e) (d := O.zero) (fun e p => ρ p (M0 i e)) (n + 1) (by
    intro e _ he _ _
    simp only [m0Cell, val_bind, val_pure]
    split
    · rename_i h
      rw [hR.M0_step i e h]
      exact hO.add (h1.2 e he) (hO.mul hA.mlUnp (hT.t0.look (by omega) (by omega) (by omega)))
    · rw [hR.M0_zero i e (by omega)]; exact hO.zero)
  generalize (build (fun e _ => m0Cell O A n T.M0 m1 i e) (n + 1) 0 #[]).val = m0 at h0 ⊢
  -- at least one branch
  have hm := build_spec (f := fun e acc => mCell O n T.M1 m0 i e acc) (d := O.zero) (fun e p => ρ p (M i e)) (n + 1) (by
    intro e acc he _ hacc
    unfold mCell
    split
    · rename_i h
      simp only [val_bind, val_pure]
      rw [hR.M_step i e h]
      exact hO.add (h0.2 e he) (multiCell_rel hO hT.t1 (by omega) (by omega) fun k _ hk => hacc k hk)
    · simp only [val_bind, val_pure]
      rw [hR.M_zero i e (by omega)]; exact hO.zero)
  generalize (build (fun e acc => mCell O n T.M1 m0 i e acc) (n + 1) 0 #[]).val = m at hm ⊢
  exact ⟨hT.tV.push (hni ▸ hv.2), hT.t1.push (hni ▸ h1.2), hT.t0.push (hni ▸ h0.2), hT.tM.push (hni ▸ hm.2), by
    intro i' j s h1 h2 h3 h4
    obtain rfl : i' = i := by omega
    exact hg' j s h2 h3 h4⟩

theorem rowsM_rel (hO : Repr O ρ) (hA : WRepr ρ A A') (hR : Rec A' B V M1 M0 M W) : ∀ c, c ≤ n + 1 →
    StateRel O ρ A' n B V M1 M0 M c (rowsM O A n B c).val
  | 0, _ => ⟨⟨rfl, fun _ h => by omega⟩, ⟨rfl, fun _ h => by omega⟩, ⟨rfl, fun _ h => by omega⟩,
      ⟨rfl, fun _ h => by omega⟩, fun i j s h1 h2 h3 _ => by omega⟩
  | c + 1, h => by
    simp only [rowsM, val_bind]
    exact rowM_rel hO hA hR (by omega) (rowsM_rel hO hA hR c (by omega))

theorem wRow_rel (hO : Repr O ρ) (hA : WRepr ρ A A') (hR : Rec A' B V M1 M0 M W) {T : Array (Array P)}
    (hT : TabRel O ρ n (n + 1) T V) : RowRel O ρ n (wRow O A n T).val W := by
  refine (build_spec (f := wCell O A n T) (d := O.zero) (fun e p => ρ p (W e)) (n + 1) ?_).2
  intro e acc he _ hacc
  cases e with
  | zero => simp only [wCell, val_bind, val_pure]; rw [hR.W_zero]; exact hO.one
  | succ e =>
    simp only [wCell, val_bind]
    rw [hR.W_step e]
    have := sumM_rel (f := fun i => do tick 10; pure (O.mul (acc.getD i O.zero) (O.mul (A.ext i e) (look O n T i e))))
      (g := fun i => W i * (A'.ext i e * V i e)) hO e 0 (hacc e (by omega)) (by
        intro i _ hi
        simp only [val_bind, val_pure]
        exact hO.mul (hacc i (by omega)) (hO.mul (hA.ext i e) (hT.look (by omega) (by omega) (by omega))))
    rwa [Nat.zero_add, ← Finset.range_eq_Ico] at this

/-- **Correctness of all tables.** -/
theorem fill_rel (hO : Repr O ρ) (hA : WRepr ρ A A') (hR : Rec A' B V M1 M0 M W) :
    StateRel O ρ A' n B V M1 M0 M (n + 1) (fill O A n B).val.1 ∧ RowRel O ρ n (fill O A n B).val.2 W := by
  simp only [fill, val_bind, val_pure]
  have h := rowsM_rel (n := n) hO hA hR (n + 1) le_rfl
  exact ⟨h, wRow_rel hO hA hR h.tV⟩

/-- **Correctness of the program.** -/
theorem total_rel (hO : Repr O ρ) (hA : WRepr ρ A A') (hR : Rec A' B V M1 M0 M W) : ρ (total O A n B).val (W n) := by
  simp only [total, val_bind, val_pure]
  exact (fill_rel hO hA hR).2 n (by omega)

end Loops
end Tier1
