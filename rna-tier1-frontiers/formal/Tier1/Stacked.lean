/-
The stacked versions of the hard targets.

`rna-complexity` proves that designability is NP-complete in the maximum-pair models; the targets are `reduce P0 0 φ` for minimum span 0 and
`reduce (Pθ θ) 0 φ` for minimum span `θ ≥ 1`, and they consist of isolated pairs.  Replace every pair by `k ≥ 2` stacked pairs (`rep k`).
* `stacked_zero`, `stacked_theta`: the stacked targets of **all** formulas are designable among canonical structures, satisfiable or not.
* `stacked_contrast`: the same for the formulas of the theorem, next to the equivalence for isolated pairs.
Author: Pomirleanu Vlad-Andrei
-/
import Tier1.Trees
import Complexity.Main
set_option autoImplicit false
namespace Tier1
namespace Canonical
open Finset RNA RNAComplexity

/-! ## Stacking -/

/-- `m` stacked pairs around `c`. -/
def wrap (x : Nucleotide) (c : FT) : ℕ → FT
  | 0 => c
  | m + 1 => .node x (wrap x c m) .nil

/-- Every pair becomes `k` stacked pairs. -/
def stk (k : ℕ) : FT → FT
  | .nil => .nil
  | .dot r => .dot (stk k r)
  | .node x c r => .node x (wrap x (stk k c) (k - 1)) (stk k r)

/-- The same on dot-bracket strings. -/
def rep (k : ℕ) : Br → List Br
  | .dot => [.dot]
  | .op => List.replicate k .op
  | .cl => List.replicate k .cl

theorem wrap_str (x : Nucleotide) (c : FT) : ∀ m, (wrap x c m).str = List.replicate m .op ++ c.str ++ List.replicate m .cl
  | 0 => by simp [wrap]
  | m + 1 => by
    rw [wrap, FT.str, wrap_str x c m, List.replicate_succ, List.replicate_succ' (a := Br.cl)]
    simp [FT.str]

theorem stk_str {k : ℕ} (hk : 1 ≤ k) : ∀ F : FT, (stk k F).str = F.str.flatMap (rep k)
  | .nil => rfl
  | .dot r => by simp [stk, FT.str, rep, stk_str hk r]
  | .node x c r => by
    obtain ⟨m, rfl⟩ : ∃ m, k = m + 1 := ⟨k - 1, by omega⟩
    simp only [stk, FT.str, Nat.add_sub_cancel, wrap_str, stk_str hk c, stk_str hk r, List.flatMap_cons, List.flatMap_append, rep]
    rw [List.replicate_succ, List.replicate_succ' (a := Br.cl)]
    simp

theorem len_wrap (x : Nucleotide) (c : FT) (m : ℕ) : len (wrap x c m) = len c + 2 * m := by
  unfold len; rw [wrap_str]; simp; omega

theorem mem_wrap (x : Nucleotide) (c : FT) : ∀ (m s : ℕ) (a : Pair), a ∈ prs s (wrap x c m) ↔
    (∃ i, i < m ∧ a = (s + i, s + len c + 2 * m - 1 - i)) ∨ a ∈ prs (s + m) c
  | 0, s, a => by simp [wrap]
  | m + 1, s, a => by
    rw [wrap, mem_node, mem_wrap x c m (s + 1) a, len_wrap]
    simp only [prs, Finset.notMem_empty, or_false]
    rw [show s + 1 + m = s + (m + 1) by omega]
    constructor
    · rintro (rfl | ⟨i, hi, rfl⟩ | h)
      · left; exact ⟨0, by omega, Prod.ext (by simp) (by simp only; omega)⟩
      · left; exact ⟨i + 1, by omega, Prod.ext (by simp only; omega) (by simp only; omega)⟩
      · exact Or.inr h
    · rintro (⟨i, hi, rfl⟩ | h)
      · cases i with
        | zero => left; exact Prod.ext (by simp) (by simp only; omega)
        | succ i => right; left; exact ⟨i, by omega, Prod.ext (by simp only; omega) (by simp only; omega)⟩
      · exact Or.inr (Or.inr h)

/-- **Stacked trees are canonical.** -/
theorem stk_canon {k : ℕ} (hk : 2 ≤ k) : ∀ (F : FT) (s : ℕ), Canon (prs s (stk k F))
  | .nil, s => fun i j h => by simp [stk, prs] at h
  | .dot r, s => stk_canon hk r (s + 1)
  | .node x c r, s => by
    have hm : ∀ a : Pair, a ∈ prs s (stk k (.node x c r)) ↔ (∃ i, i < k ∧ a = (s + i, s + len (stk k c) + 2 * k - 1 - i)) ∨
        a ∈ prs (s + k) (stk k c) ∨ a ∈ prs (s + len (stk k c) + 2 * k) (stk k r) := by
      intro a
      have g := mem_wrap x (stk k c) k s a
      obtain ⟨m, rfl⟩ : ∃ m, k = m + 1 := ⟨k - 1, by omega⟩
      rw [wrap, mem_node] at g
      simp only [prs, Finset.notMem_empty, or_false] at g
      rw [stk, mem_node, ← or_assoc, Nat.add_sub_cancel, g, or_assoc, len_wrap, show s + (len (stk (m + 1) c) + 2 * m) + 2 =
        s + len (stk (m + 1) c) + 2 * (m + 1) by omega]
    intro i j h
    rcases (hm _).1 h with ⟨l, hl, e⟩ | h | h
    · rw [Prod.mk.injEq] at e
      by_cases g : l + 1 < k
      · left; refine (hm _).2 (Or.inl ⟨l + 1, g, Prod.ext (by simp only; omega) (by simp only; omega)⟩)
      · right; exact ⟨by omega, (hm _).2 (Or.inl ⟨l - 1, by omega, Prod.ext (by simp only; omega) (by simp only; omega)⟩)⟩
    · rcases stk_canon hk c _ i j h with g | ⟨g0, g⟩
      · exact Or.inl ((hm _).2 (Or.inr (Or.inl g)))
      · exact Or.inr ⟨g0, (hm _).2 (Or.inr (Or.inl g))⟩
    · rcases stk_canon hk r _ i j h with g | ⟨g0, g⟩
      · exact Or.inl ((hm _).2 (Or.inr (Or.inr g)))
      · exact Or.inr ⟨g0, (hm _).2 (Or.inr (Or.inr g))⟩

theorem deg_stk (k : ℕ) : ∀ F : FT, deg (stk k F) = deg F
  | .nil => rfl
  | .dot r => deg_stk k r
  | .node _ _ r => by simp [stk, deg, deg_stk k r]

theorem tch_stk (k : ℕ) : ∀ F : FT, tch F → tch (stk k F)
  | .nil, h => h
  | .dot r, h => tch_stk k r h
  | .node _ _ (.node _ _ _), _ => trivial
  | .node _ _ (.dot r), h => tch_stk k r h
  | .node _ _ .nil, h => h

theorem few_wrap {N : ℕ} {f : Prop} (hN : 2 ≤ N) (x : Nucleotide) {c : FT} (h1 : deg c ≤ N ∧ (f → deg c = N → tch c)) (h2 : Few N f c) :
    ∀ m, (deg (wrap x c m) ≤ N ∧ (f → deg (wrap x c m) = N → tch (wrap x c m))) ∧ Few N f (wrap x c m)
  | 0 => ⟨h1, h2⟩
  | m + 1 => by
    obtain ⟨g1, g2⟩ := few_wrap hN x h1 h2 m
    have e : deg (wrap x c (m + 1)) = 1 := rfl
    exact ⟨⟨by omega, fun _ h => by omega⟩, g1, g2, trivial⟩

theorem few_stk {N : ℕ} {f : Prop} (hN : 2 ≤ N) (k : ℕ) : ∀ F : FT, Few N f F → Few N f (stk k F)
  | .nil, _ => trivial
  | .dot r, h => few_stk hN k r h
  | .node x c r, h => by
    obtain ⟨g1, g2⟩ := few_wrap hN x (c := stk k c) ⟨by rw [deg_stk]; exact h.1.1, fun hf e => tch_stk k c (h.1.2 hf (by rw [← deg_stk k c]; exact e))⟩
      (few_stk hN k c h.2.1) (k - 1)
    exact ⟨g1, g2, few_stk hN k r h.2.2⟩

theorem len_stk (k : ℕ) : ∀ F : FT, len F ≤ len (stk k F)
  | .nil => le_rfl
  | .dot r => by rw [stk, len_dot, len_dot]; have := len_stk k r; omega
  | .node x c r => by rw [stk, len_node, len_node, len_wrap]; have := len_stk k c; have := len_stk k r; omega

theorem span_wrap {θ : ℕ} (x : Nucleotide) {c : FT} (h1 : θ ≤ len c) (h2 : Span θ c) : ∀ m, Span θ (wrap x c m)
  | 0 => h2
  | m + 1 => by
    refine ⟨?_, span_wrap x h1 h2 m, trivial⟩
    rw [← FT.length_str]
    have := len_wrap x c m
    unfold len at this h1; omega

theorem span_stk {θ : ℕ} (k : ℕ) : ∀ F : FT, Span θ F → Span θ (stk k F)
  | .nil, _ => trivial
  | .dot r, h => span_stk k r h
  | .node x c r, h => by
    have h1 : θ ≤ len c := by have := h.1; rw [← FT.length_str] at this; exact this
    have h2 := h1.trans (len_stk k c)
    refine ⟨?_, span_wrap x h2 (span_stk k c h.2.1) _, span_stk k r h.2.2⟩
    rw [← FT.length_str]
    have := len_wrap x (stk k c) (k - 1)
    unfold len at this h2; omega

/-! ## Loops of the hard targets -/

theorem deg_dots (k : ℕ) (r : FT) : deg (.dots k r) = deg r := by
  induction k with
  | zero => rfl
  | succ k ih => exact ih

theorem few_dots {N : ℕ} {f : Prop} (k : ℕ) {r : FT} (h : Few N f r) : Few N f (.dots k r) := by
  induction k with
  | zero => exact h
  | succ k ih => exact ih

section Lines
variable {P : Par} {N : ℕ} {f : Prop}

theorem few_hp (hN : 1 ≤ N) (z : Nucleotide) {k : FT} (h : Few N f k) : Few N f (hp P z k) := by
  unfold hp; split
  · have e : deg (.dots P.l .nil) = 0 := by rw [deg_dots]; rfl
    exact ⟨⟨by omega, fun _ g => by omega⟩, few_dots _ trivial, h⟩
  · exact h

theorem deg_hp (z : Nucleotide) (k : FT) : deg (hp P z k) = deg k + if P.fill then 1 else 0 := by
  unfold hp; split <;> rfl

theorem deg_fr (x : Nucleotide) (L : LLn) (k : FT) : deg (fr P x L k) ≤ deg k + 1 := by
  cases L with
  | nil => rw [fr]; omega
  | dot R => exact le_rfl
  | br o s u d R => exact le_rfl

/-- **The loops of the hard targets**: at most three inner helices without fillers, at most four with fillers, and then two of them touch. -/
theorem few_fr (hN : N = if P.fill then 4 else 3) : ∀ (L : LLn) (x : Nucleotide) (k : FT), Few N f k → Few N f (fr P x L k) := by
  have hN1 : 3 ≤ N := by rw [hN]; split <;> omega
  intro L
  induction L with
  | nil => intro x k hk; exact hk
  | dot R ih =>
    intro x k hk
    have e0 : deg (.dots (R.rc P) .nil) = 0 := by rw [deg_dots]; rfl
    have e1 := deg_fr (P := P) x R (.dots (R.rc P) .nil)
    rw [fr]
    refine ⟨⟨by rw [deg_dots]; omega, fun _ g => by rw [deg_dots] at g; omega⟩, few_dots _ (ih x _ (few_dots _ trivial)), hk⟩
  | br o s u d R ihu ihd ihR =>
    intro x k hk
    rw [fr]
    have z0 : deg .nil = 0 := rfl
    -- the loop inside the bridge
    have a1 := deg_hp (P := P) (dir x s).comp .nil
    have a2 := deg_fr (P := P) (dir x s).comp d (hp P (dir x s).comp .nil)
    have a3 := deg_fr (P := P) (dir x s) u (fr P (dir x s).comp d (hp P (dir x s).comp .nil))
    have a4 := deg_hp (P := P) (dir x s) (fr P (dir x s) u (fr P (dir x s).comp d (hp P (dir x s).comp .nil)))
    have b1 := few_hp (P := P) (N := N) (f := f) (by omega) (dir x s) (ihu (dir x s) _ (ihd (dir x s).comp _ (few_hp (P := P) (k := .nil) (by omega) (dir x s).comp trivial)))
    have t1 : deg (hp P (dir x s) (fr P (dir x s) u (fr P (dir x s).comp d (hp P (dir x s).comp .nil)))) = N →
        tch (hp P (dir x s) (fr P (dir x s) u (fr P (dir x s).comp d (hp P (dir x s).comp .nil)))) := by
      intro g
      by_cases hf : P.fill = true
      · rw [ite_eq_left hf] at hN a1 a4
        have hu : u ≠ .nil := by rintro rfl; rw [fr] at a4 g; omega
        unfold hp; rw [ite_eq_left hf]
        cases u with
        | nil => exact absurd rfl hu
        | dot u' => exact trivial
        | br _ _ _ _ _ => exact trivial
      · rw [ite_eq_right hf] at hN a1 a4; omega
    -- the loop around the bridge
    have c1 := deg_fr (P := P) x R .nil
    have c2 := deg_hp (P := P) x (fr P x R .nil)
    have c3 := deg_hp (P := P) x.comp (.node (bl o) (hp P (dir x s) (fr P (dir x s) u (fr P (dir x s).comp d (hp P (dir x s).comp .nil)))) (hp P x (fr P x R .nil)))
    have c4 : deg (.node (bl o) (hp P (dir x s) (fr P (dir x s) u (fr P (dir x s).comp d (hp P (dir x s).comp .nil)))) (hp P x (fr P x R .nil))) =
        deg (hp P x (fr P x R .nil)) + 1 := rfl
    have t2 : deg (hp P x.comp (.node (bl o) (hp P (dir x s) (fr P (dir x s) u (fr P (dir x s).comp d (hp P (dir x s).comp .nil)))) (hp P x (fr P x R .nil)))) = N →
        tch (hp P x.comp (.node (bl o) (hp P (dir x s) (fr P (dir x s) u (fr P (dir x s).comp d (hp P (dir x s).comp .nil)))) (hp P x (fr P x R .nil)))) := by
      intro g
      by_cases hf : P.fill = true
      · unfold hp; rw [ite_eq_left hf]; exact trivial
      · rw [ite_eq_right hf] at hN c2 c3; omega
    refine ⟨⟨?_, fun _ => t2⟩, few_hp (by omega) _ ⟨⟨?_, fun _ => t1⟩, b1, few_hp (by omega) _ (ihR x _ trivial)⟩, hk⟩
    · by_cases hf : P.fill = true
      · rw [ite_eq_left hf] at hN c2 c3; omega
      · rw [ite_eq_right hf] at hN c2 c3; omega
    · by_cases hf : P.fill = true
      · rw [ite_eq_left hf] at hN a1 a4; omega
      · rw [ite_eq_right hf] at hN a1 a4; omega

end Lines

/-! ## The stacked targets are designable -/

/-- The targets of the reduction with parameters `P`, stacked `k` times. -/
theorem stacked_yes {m : Model} (hm : m.wt ∈ Rules) {P : Par} (hP : P.fill = true ↔ 1 ≤ m.θ) (hl : m.θ ≤ P.l) {k : ℕ} (hk : 2 ≤ k) (φ : NAE3) :
    CanonicalYes m ((reduce P 0 φ).flatMap (rep k)) := by
  have hA : Alt φ.spine.lab.erase := by rw [Ln.erase_lab]; exact φ.alt_spine
  rw [← final_str P 0 (φ := φ) (L := φ.spine.lab) (Ln.erase_lab _), ← stk_str (by omega)]
  have e : final P 0 φ.spine.lab = whole P .C φ.spine.lab := rfl
  rw [e]
  have hN : (if m.θ = 0 then 3 else 4) = if P.fill then 4 else 3 := by
    by_cases h : P.fill = true
    · have := hP.1 h; rw [ite_eq_left h, ite_eq_right (by omega)]
    · have h' : ¬ 1 ≤ m.θ := fun g => h (hP.2 g)
      rw [ite_eq_right h, ite_eq_left (by omega)]
  have hN3 : 3 ≤ if m.θ = 0 then 3 else 4 := by split <;> omega
  have hd : deg (stk k (whole P .C φ.spine.lab)) ≤ 1 := by
    rw [deg_stk, whole, deg_dots]; exact deg_fr .C _ .nil
  have hF := few_dots (N := if m.θ = 0 then 3 else 4) (f := 1 ≤ m.θ) P.l (few_fr hN φ.spine.lab .C .nil trivial)
  refine tree_yes hm (stk_canon hk _ 0) (span_stk k _ (span_dots (span_fr hl _ hA .C .nil trivial))) rfl (few_stk (by omega) k _ hF) (by omega)
    fun _ g => by omega

/-- **Minimum span 0**: the stacked targets of all not-all-equal formulas are designable among canonical structures. -/
theorem stacked_zero {m : Model} (hm : m.wt ∈ Rules) (h0 : m.θ = 0) {k : ℕ} (hk : 2 ≤ k) (φ : NAE3) :
    CanonicalYes m ((reduce P0 0 φ).flatMap (rep k)) :=
  stacked_yes hm (by rw [h0]; simp [P0]) (by omega) hk φ

/-- **Minimum span at least 1**: the same for the targets with filler hairpins, which have loops with five helices. -/
theorem stacked_theta {m : Model} (hm : m.wt ∈ Rules) (hθ : 1 ≤ m.θ) {k : ℕ} (hk : 2 ≤ k) (φ : NAE3) :
    CanonicalYes m ((reduce (Pθ m.θ) 0 φ).flatMap (rep k)) :=
  stacked_yes hm (by simp [Pθ, hθ]) (by show m.θ ≤ clen m.θ (m.θ + 3); unfold clen; omega) hk φ

/-- **Isolated pairs against stacked pairs** (Watson-Crick, every `θ ≥ 1`): the target of a formula is designable exactly if the formula is satisfiable,
and its stacked versions are always designable among canonical structures. -/
theorem stacked_contrast (θ : ℕ) (hθ : 1 ≤ θ) (φ : NAE3) : (φ.Sat ↔ Yes (free (wc θ)) (reduce (Pθ θ) 0 φ)) ∧
    ∀ k, 2 ≤ k → CanonicalYes (wc θ) ((reduce (Pθ θ) 0 φ).flatMap (rep k)) :=
  ⟨nae_hairpin θ hθ φ, fun _ hk => stacked_theta (m := wc θ) (Or.inl rfl) hθ hk φ⟩

/-- The same for `θ = 0`. -/
theorem stacked_contrast_zero (φ : NAE3) : (φ.Sat ↔ Yes (free (wc 0)) (reduce P0 0 φ)) ∧
    ∀ k, 2 ≤ k → CanonicalYes (wc 0) ((reduce P0 0 φ).flatMap (rep k)) :=
  ⟨nae_wc φ, fun _ hk => stacked_zero (m := wc 0) (Or.inl rfl) rfl hk φ⟩

end Canonical
end Tier1
