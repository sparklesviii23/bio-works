/-
Helices between two blocks of equal letters, in an abstract loop model.

`Strip L x y p α β₁ β₂ β₃`: the sites `x, x-1, …` on the left and `y, y+1, …` on the right (`p` sites each) may pair with each other, and everything inside such
a pair is of the same kind.  Stacks cost -330, all other interior loops at least 50; the hairpin loop of the innermost pair `(x, y)` costs `α`, and the bounds `β`
hold for hairpin loops that contain further sites of the left block, of the right block, or of both.  `Strip.lower` bounds the energy of all helices by the
number of pairs that are possible, `Strip.avoid` the energy of everything that differs from the perfect helix.
Author: Pomirleanu Vlad-Andrei
-/
import FullTurner.Local
import Mathlib.Tactic.SplitIfs
namespace Switches
open Turner (Base SS site dots stem size_dots tops_dots size_stem)
open FullTurner

/-! ## General facts -/

/-- Energy of a structure in a surrounding loop without costs for unpaired sites, as a sum over the outermost pairs. -/
theorem forestE_tops {L : Loops} {c : Ctx} (h : c.u = 0) (S : SS) : ∀ i, L.forestE c i S =
    ((S.tops i).map fun q => c.br q.1 (q.1 + q.2.size + 1) + L.arcE q.1 q.2).sum := by
  induction S with
  | nil => intro i; rfl
  | dot r ih => intro i; simp only [Loops.forestE, SS.tops, ih, h, Int.zero_add]
  | arc x r _ ihr => intro i; simp only [Loops.forestE, SS.tops, List.map_cons, List.sum_cons, ihr]

theorem site_rep (x : Base) (t : List Base) : ∀ a i, site (List.replicate a x ++ t) i = if i < a then x else site t (i - a)
  | 0, i => by simp [site]
  | a + 1, 0 => by simp [site, List.replicate_succ]
  | a + 1, i + 1 => by
    have h := site_rep x t a i
    simp only [site, List.replicate_succ, List.cons_append, List.getD_cons_succ] at h ⊢
    rw [h]
    by_cases hi : i < a
    · rw [ite_eq_left hi, ite_eq_left (by omega)]
    · rw [ite_eq_right hi, ite_eq_right (by omega), show i + 1 - (a + 1) = i - a by omega]

/-! ## Strips -/

structure Strip (L : Loops) (x y p : Nat) (α β₁ β₂ β₃ : Int) : Prop where
  lt : x + 1 < y
  pair : ∀ i j, i ≤ x → x < i + p → y ≤ j → j < y + p → L.pair i j = true
  closed : ∀ i j k l, x < i + p → j < y + p → i < k → k < l → l < j → L.pair k l = true → k ≤ x ∧ y ≤ l
  hairpin : ∀ i j a b, i + a = x → j = y + b → a < p → b < p →
    (a = 0 → b = 0 → L.hairpin i j = α) ∧ (0 < a → b = 0 → β₁ ≤ L.hairpin i j) ∧ (a = 0 → 0 < b → β₂ ≤ L.hairpin i j) ∧
    (0 < a → 0 < b → β₃ ≤ L.hairpin i j)
  stack : ∀ i j, i + 1 ≤ x → x < i + p → y + 1 ≤ j → j < y + p → L.interior i j (i + 1) (j - 1) = -330
  other : ∀ i j k l, x < i + p → j < y + p → i < k → k ≤ x → y ≤ l → l < j → ¬ (k = i + 1 ∧ l + 1 = j) → 50 ≤ L.interior i j k l
  range : (390 ≤ α ∧ α ≤ 550) ∧ (390 ≤ β₁ ∧ β₁ ≤ 550) ∧ (390 ≤ β₂ ∧ β₂ ≤ 550) ∧ 390 ≤ β₃ ∧ α ≤ β₃ + 40

namespace Strip
variable {L : Loops} {x y p : Nat} {α β₁ β₂ β₃ : Int}

/-- Inside a pair of the strip there is at most one outermost pair. -/
theorem tops_le (h : Strip L x y p α β₁ β₂ β₃) {i : Nat} {z : SS} (h1 : x < i + p) (h2 : i + z.size + 1 < y + p) (hok : L.ok (i + 1) z = true) :
    (z.tops (i + 1)).length ≤ 1 := by
  match ht : z.tops (i + 1) with
  | [] => simp
  | [_] => simp
  | (k, u) :: (k', u') :: t =>
    exfalso
    have ho := Turner.SS.tops_ordered z _ k u k' u' t ht
    have m1 : (k, u) ∈ z.tops (i + 1) := by rw [ht]; simp
    have m2 : (k', u') ∈ z.tops (i + 1) := by rw [ht]; simp
    have r1 := z.tops_range _ _ _ m1
    have r2 := z.tops_range _ _ _ m2
    have c1 := h.closed i (i + z.size + 1) k (k + u.size + 1) h1 h2 (by omega) (by omega) (by omega) (L.ok_tops z _ hok _ _ m1).1
    have c2 := h.closed i (i + z.size + 1) k' (k' + u'.size + 1) h1 h2 (by omega) (by omega) (by omega) (L.ok_tops z _ hok _ _ m2).1
    have := h.lt
    omega

/-- **Lower bounds for a helix** with outermost pair `(x - a, y + b)`. -/
theorem lower (h : Strip L x y p α β₁ β₂ β₃) : ∀ n (z : SS), z.size ≤ n → ∀ i a b, i + a = x → i + z.size + 1 = y + b → a < p → b < p →
    L.ok (i + 1) z = true →
    (a = b → α - 330 * (a : Int) ≤ L.arcE i z) ∧ (b < a → β₁ - 330 * (b : Int) ≤ L.arcE i z) ∧ (a < b → β₂ - 330 * (a : Int) ≤ L.arcE i z) := by
  intro n
  induction n with
  | zero => intro z hz i a b ha hb; have := h.lt; omega
  | succ n ih =>
    intro z hz i a b ha hb hap hbp hok
    have hr := h.range
    have hl := h.tops_le (i := i) (z := z) (by omega) (by omega) hok
    match ht : z.tops (i + 1) with
    | [] =>
      rw [Loops.arcE_hairpin _ ht]
      have hh := h.hairpin i (i + z.size + 1) a b ha hb hap hbp
      rcases Nat.eq_zero_or_pos a with h0 | h0 <;> rcases Nat.eq_zero_or_pos b with h1 | h1
      · have := hh.1 h0 h1; omega
      · have := hh.2.2.1 h0 h1; omega
      · have := hh.2.1 h0 h1; omega
      · have := hh.2.2.2 h0 h1; omega
    | _ :: _ :: _ => rw [ht] at hl; simp at hl
    | [(k, u)] =>
      rw [Loops.arcE_interior _ ht]
      have hm : (k, u) ∈ z.tops (i + 1) := by rw [ht]; exact List.mem_cons_self ..
      have hr' := z.tops_range _ _ _ hm
      obtain ⟨hq, hu⟩ := L.ok_tops z _ hok _ _ hm
      obtain ⟨q1, q2⟩ := h.closed i (i + z.size + 1) k (k + u.size + 1) (by omega) (by omega) (by omega) (by omega) (by omega) hq
      obtain ⟨a', ha'⟩ : ∃ a', k + a' = x := ⟨x - k, by omega⟩
      obtain ⟨b', hb'⟩ : ∃ b', k + u.size + 1 = y + b' := ⟨k + u.size + 1 - y, by omega⟩
      have g := ih u (by omega) k a' b' ha' hb' (by omega) (by omega) hu
      by_cases hs : k = i + 1 ∧ k + u.size + 1 + 1 = i + z.size + 1
      · have e := h.stack i (i + z.size + 1) (by omega) (by omega) (by omega) (by omega)
        rw [show i + z.size + 1 - 1 = k + u.size + 1 by omega, ← hs.1] at e
        omega
      · have e := h.other i (i + z.size + 1) k (k + u.size + 1) (by omega) (by omega) (by omega) q1 q2 (by omega) hs
        omega

/-- **Everything else costs at least 290 more than the perfect helix.** -/
theorem avoid (h : Strip L x y p α β₁ β₂ β₃) : ∀ a (z : SS) i, i + a = x → i + z.size + 1 = y + a → a < p → L.ok (i + 1) z = true →
    z ≠ stem a (dots (y - x - 1)) → α + 290 - 330 * (a : Int) ≤ L.arcE i z := by
  intro a
  have hlt := h.lt
  induction a with
  | zero =>
    intro z i ha hz _ hok hne
    exfalso
    refine hne ?_
    have ht : z.tops (i + 1) = [] := by
      match ht : z.tops (i + 1) with
      | [] => rfl
      | (k, u) :: t =>
        have hm : (k, u) ∈ z.tops (i + 1) := by rw [ht]; exact List.mem_cons_self ..
        have hr := z.tops_range _ _ _ hm
        have := h.closed i (i + z.size + 1) k (k + u.size + 1) (by omega) (by omega) (by omega) (by omega) (by omega) (L.ok_tops z _ hok _ _ hm).1
        omega
    have := Turner.eq_dots ht
    rw [show z.size = y - x - 1 by omega] at this; exact this
  | succ a ih =>
    intro z i ha hz hap hok hne
    have hr := h.range
    have hl := h.tops_le (i := i) (z := z) (by omega) (by omega) hok
    match ht : z.tops (i + 1) with
    | [] =>
      rw [Loops.arcE_hairpin _ ht]
      have := (h.hairpin i (i + z.size + 1) (a + 1) (a + 1) ha hz hap hap).2.2.2 (by omega) (by omega)
      omega
    | _ :: _ :: _ => rw [ht] at hl; simp at hl
    | [(k, u)] =>
      rw [Loops.arcE_interior _ ht]
      have hm : (k, u) ∈ z.tops (i + 1) := by rw [ht]; exact List.mem_cons_self ..
      have hr' := z.tops_range _ _ _ hm
      obtain ⟨hq, hu⟩ := L.ok_tops z _ hok _ _ hm
      obtain ⟨q1, q2⟩ := h.closed i (i + z.size + 1) k (k + u.size + 1) (by omega) (by omega) (by omega) (by omega) (by omega) hq
      by_cases hs : k = i + 1 ∧ k + u.size + 1 + 1 = i + z.size + 1
      · have e := h.stack i (i + z.size + 1) (by omega) (by omega) (by omega) (by omega)
        rw [show i + z.size + 1 - 1 = k + u.size + 1 by omega, ← hs.1] at e
        have hu' : u ≠ stem a (dots (y - x - 1)) := by
          rintro rfl
          refine hne (SS.eq_of_tops z _ (i + 1) (by simp only [size_stem, size_dots] at hs ⊢; omega) ?_)
          rw [ht, hs.1]; simp [stem, SS.tops]
        have := ih u k (by omega) (by omega) (by omega) hu hu'
        omega
      · obtain ⟨a', ha'⟩ : ∃ a', k + a' = x := ⟨x - k, by omega⟩
        obtain ⟨b', hb'⟩ : ∃ b', k + u.size + 1 = y + b' := ⟨k + u.size + 1 - y, by omega⟩
        have g := h.lower _ u (Nat.le_refl _) k a' b' ha' hb' (by omega) (by omega) hu
        have e := h.other i (i + z.size + 1) k (k + u.size + 1) (by omega) (by omega) (by omega) q1 q2 (by omega) hs
        omega

/-- The perfect helix. -/
theorem stem_energy (h : Strip L x y p α β₁ β₂ β₃) : ∀ a i, i + a = x → a < p → L.arcE i (stem a (dots (y - x - 1))) = α - 330 * (a : Int) := by
  have hlt := h.lt
  intro a
  induction a with
  | zero =>
    intro i ha hap
    simp only [stem]
    rw [Loops.arcE_hairpin _ (by simp), size_dots]
    have := (h.hairpin i (i + (y - x - 1) + 1) 0 0 ha (by omega) hap hap).1 rfl rfl
    omega
  | succ a ih =>
    intro i ha hap
    simp only [stem, Loops.arcE_stack, size_stem, size_dots, ih (i + 1) (by omega) (by omega)]
    have e := h.stack i (i + (2 * a + (y - x - 1)) + 3) (by omega) (by omega) (by omega) (by omega)
    rw [show i + (2 * a + (y - x - 1)) + 3 - 1 = i + (2 * a + (y - x - 1)) + 2 by omega] at e
    rw [e]
    omega

theorem ok_stem (h : Strip L x y p α β₁ β₂ β₃) : ∀ a i, i + a = x + 1 → a ≤ p → L.ok i (stem a (dots (y - x - 1))) = true := by
  have hlt := h.lt
  intro a
  induction a with
  | zero => intro i _ _; exact Loops.ok_dots _ _ _
  | succ a ih =>
    intro i ha hap
    simp only [stem, Loops.ok, size_stem, size_dots, Bool.and_true, Bool.and_eq_true]
    exact ⟨h.pair _ _ (by omega) (by omega) (by omega) (by omega), ih (i + 1) (by omega) (by omega)⟩

end Strip
end Switches
