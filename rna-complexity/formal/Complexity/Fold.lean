import Complexity.Model
import Mathlib.Data.List.GetD
import Mathlib.Data.List.Range

/-!
# Folds as derivations on lists

`Fold m w s k` says that the dot-bracket string `s` is a legal structure of the
word `w` with score `k`.  This file proves that folds and secondary structures
are the same objects, so that designability can be studied on lists.
-/

set_option autoImplicit false

namespace RNAComplexity

open RNA

/-- Legal folds of a word, as dot-bracket strings with a score. -/
inductive Fold (m : Model) : List Nucleotide → List Br → ℕ → Prop
  | nil : Fold m [] [] 0
  | dot (x : Nucleotide) {w s k} : Fold m w s k → Fold m (x :: w) (.dot :: s) k
  | pair (x y : Nucleotide) {u v s t k l} : 0 < m.wt x y → m.θ ≤ u.length →
      Fold m u s k → Fold m v t l →
      Fold m (x :: (u ++ y :: v)) (.op :: (s ++ .cl :: t)) (m.wt x y + k + l)

/-- `w` designs the string `t`, stated with folds. -/
def DesL (m : Model) (w : List Nucleotide) (t : List Br) : Prop :=
  ∃ k, Fold m w t k ∧ ∀ s l, Fold m w s l → s ≠ t → l < k

namespace Fold

variable {m : Model}

theorem length_eq {w : List Nucleotide} {s : List Br} {k : ℕ} (h : Fold m w s k) :
    w.length = s.length := by
  induction h with
  | nil => rfl
  | dot x _ ih => simp [ih]
  | pair x y _ _ _ _ ih1 ih2 => simp [ih1, ih2]

/-- The arcs of a fold, as a relation on positions. -/
theorem exists_rel {w : List Nucleotide} {s : List Br} {k : ℕ} (h : Fold m w s k) :
    ∃ R : ℕ → ℕ → Prop,
      (∀ i j, R i j → i < j ∧ j < w.length ∧ m.θ < j - i ∧
        0 < m.wt (w.getD i .A) (w.getD j .A)) ∧
      (∀ i j i' j', R i j → R i' j' → (i = i' ∨ i = j' ∨ j = i' ∨ j = j') → i = i' ∧ j = j') ∧
      (∀ i j i' j', R i j → R i' j' → ¬ (i < i' ∧ i' < j ∧ j < j')) ∧
      (∀ i, i < w.length → (s.getD i .dot = .op ↔ ∃ j, R i j)) ∧
      (∀ i, i < w.length → (s.getD i .dot = .cl ↔ ∃ j, R j i)) := by
  induction h with
  | nil => exact ⟨fun _ _ => False, by simp, by simp, by simp, by simp, by simp⟩
  | @dot x w s k _ ih =>
    obtain ⟨R, h1, h2, h3, h4, h5⟩ := ih
    refine ⟨fun i j => ∃ i' j', i = i' + 1 ∧ j = j' + 1 ∧ R i' j', ?_, ?_, ?_, ?_, ?_⟩
    · rintro _ _ ⟨i, j, rfl, rfl, h⟩
      obtain ⟨a, b, c, d⟩ := h1 i j h
      refine ⟨by omega, by simp; omega, by omega, by simpa using d⟩
    · rintro _ _ _ _ ⟨i, j, rfl, rfl, h⟩ ⟨i', j', rfl, rfl, h'⟩ hs
      have := h2 i j i' j' h h' (by omega)
      omega
    · rintro _ _ _ _ ⟨i, j, rfl, rfl, h⟩ ⟨i', j', rfl, rfl, h'⟩ hs
      exact h3 i j i' j' h h' (by omega)
    · rintro (_ | i) hi
      · simp
      · have := h4 i (by simpa using hi)
        simp only [List.getD_cons_succ, this]
        constructor
        · rintro ⟨j, hj⟩; exact ⟨j + 1, i, j, rfl, rfl, hj⟩
        · rintro ⟨_, i', j', hi', rfl, hj⟩
          obtain rfl : i = i' := by omega
          exact ⟨j', hj⟩
    · rintro (_ | i) hi
      · simp
      · have := h5 i (by simpa using hi)
        simp only [List.getD_cons_succ, this]
        constructor
        · rintro ⟨j, hj⟩; exact ⟨j + 1, j, i, rfl, rfl, hj⟩
        · rintro ⟨_, i', j', rfl, hi', hj⟩
          obtain rfl : i = j' := by omega
          exact ⟨i', hj⟩
  | @pair x y u v s t k l hw hθ hu hv ih1 ih2 =>
    obtain ⟨R, h1, h2, h3, h4, h5⟩ := ih1
    obtain ⟨Q, g1, g2, g3, g4, g5⟩ := ih2
    have lu := hu.length_eq
    have lv := hv.length_eq
    set N := u.length with hN
    have getW1 : ∀ i, i < N → (x :: (u ++ y :: v)).getD (i + 1) .A = u.getD i .A := by
      intro i hi
      simp only [List.getD_cons_succ]
      rw [List.getD_append _ _ _ _ (by omega)]
    have getW2 : ∀ i, (x :: (u ++ y :: v)).getD (i + N + 2) .A = v.getD i .A := by
      intro i
      simp only [List.getD_cons_succ]
      rw [List.getD_append_right _ _ _ _ (by omega), show i + N + 1 - u.length = i + 1 by omega,
        List.getD_cons_succ]
    have getWy : (x :: (u ++ y :: v)).getD (N + 1) .A = y := by
      simp only [List.getD_cons_succ]
      rw [List.getD_append_right _ _ _ _ (by omega)]
      simp [hN]
    have getS1 : ∀ i, i < N → (Br.op :: (s ++ .cl :: t)).getD (i + 1) .dot = s.getD i .dot := by
      intro i hi
      simp only [List.getD_cons_succ]
      rw [List.getD_append _ _ _ _ (by omega)]
    have getS2 : ∀ i, (Br.op :: (s ++ .cl :: t)).getD (i + N + 2) .dot = t.getD i .dot := by
      intro i
      simp only [List.getD_cons_succ]
      rw [List.getD_append_right _ _ _ _ (by omega), show i + N + 1 - s.length = i + 1 by omega,
        List.getD_cons_succ]
    have getSy : (Br.op :: (s ++ .cl :: t)).getD (N + 1) .dot = .cl := by
      simp only [List.getD_cons_succ]
      rw [List.getD_append_right _ _ _ _ (by omega)]
      simp [lu]
    have hlen : (x :: (u ++ y :: v)).length = N + v.length + 2 := by simp; omega
    refine ⟨fun i j => (i = 0 ∧ j = N + 1) ∨ (∃ i' j', i = i' + 1 ∧ j = j' + 1 ∧ R i' j') ∨
      (∃ i' j', i = i' + N + 2 ∧ j = j' + N + 2 ∧ Q i' j'), ?_, ?_, ?_, ?_, ?_⟩
    · rintro i j (⟨rfl, rfl⟩ | ⟨i, j, rfl, rfl, h⟩ | ⟨i, j, rfl, rfl, h⟩)
      · refine ⟨by omega, by omega, by omega, ?_⟩
        rw [getWy]; simpa using hw
      · obtain ⟨a, b, c, d⟩ := h1 i j h
        refine ⟨by omega, by omega, by omega, ?_⟩
        rw [getW1 i (by omega), getW1 j b]; exact d
      · obtain ⟨a, b, c, d⟩ := g1 i j h
        refine ⟨by omega, by omega, by omega, ?_⟩
        rw [getW2 i, getW2 j]; exact d
    · rintro i j i' j' (⟨rfl, rfl⟩ | ⟨i, j, rfl, rfl, h⟩ | ⟨i, j, rfl, rfl, h⟩)
        (⟨rfl, rfl⟩ | ⟨i', j', rfl, rfl, h'⟩ | ⟨i', j', rfl, rfl, h'⟩) hs
      · exact ⟨rfl, rfl⟩
      · have := h1 _ _ h'; omega
      · omega
      · have := h1 _ _ h; omega
      · have := h2 i j i' j' h h' (by omega); omega
      · have := h1 _ _ h; have := g1 _ _ h'; omega
      · omega
      · have := h1 _ _ h'; have := g1 _ _ h; omega
      · have := g2 i j i' j' h h' (by omega); omega
    · rintro i j i' j' (⟨rfl, rfl⟩ | ⟨i, j, rfl, rfl, h⟩ | ⟨i, j, rfl, rfl, h⟩)
        (⟨rfl, rfl⟩ | ⟨i', j', rfl, rfl, h'⟩ | ⟨i', j', rfl, rfl, h'⟩) hs
      · omega
      · have := h1 _ _ h'; omega
      · omega
      · have := h1 _ _ h; omega
      · exact h3 i j i' j' h h' (by omega)
      · have := h1 _ _ h; have := g1 _ _ h'; omega
      · omega
      · have := h1 _ _ h'; have := g1 _ _ h; omega
      · exact g3 i j i' j' h h' (by omega)
    · intro i hi
      rw [hlen] at hi
      rcases Nat.lt_trichotomy i (N + 1) with hlt | rfl | hgt
      · rcases i with _ | i
        · simp
        · rw [getS1 i (by omega), h4 i (by omega)]
          constructor
          · rintro ⟨j, hj⟩; exact ⟨j + 1, Or.inr (Or.inl ⟨i, j, rfl, rfl, hj⟩)⟩
          · rintro ⟨_, ⟨h0, _⟩ | ⟨i', j', hi', _, hj⟩ | ⟨i', j', hi', _, hj⟩⟩
            · omega
            · obtain rfl : i = i' := by omega
              exact ⟨j', hj⟩
            · omega
      · rw [getSy]
        simp only [reduceCtorEq, false_iff, not_exists]
        rintro j (⟨h0, _⟩ | ⟨i', j', hi', _, hj⟩ | ⟨i', j', hi', _, hj⟩)
        · omega
        · have := h1 _ _ hj; omega
        · omega
      · obtain ⟨i, rfl⟩ : ∃ i', i = i' + N + 2 := ⟨i - N - 2, by omega⟩
        rw [getS2 i, g4 i (by omega)]
        constructor
        · rintro ⟨j, hj⟩; exact ⟨j + N + 2, Or.inr (Or.inr ⟨i, j, rfl, rfl, hj⟩)⟩
        · rintro ⟨_, ⟨h0, _⟩ | ⟨i', j', hi', _, hj⟩ | ⟨i', j', hi', _, hj⟩⟩
          · omega
          · have := h1 _ _ hj; omega
          · obtain rfl : i = i' := by omega
            exact ⟨j', hj⟩
    · intro i hi
      rw [hlen] at hi
      rcases Nat.lt_trichotomy i (N + 1) with hlt | rfl | hgt
      · rcases i with _ | i
        · simp only [List.getD_cons_zero, reduceCtorEq, false_iff, not_exists]
          rintro j (⟨h0, h0'⟩ | ⟨i', j', _, hj', hj⟩ | ⟨i', j', _, hj', hj⟩) <;> omega
        · rw [getS1 i (by omega), h5 i (by omega)]
          constructor
          · rintro ⟨j, hj⟩; exact ⟨j + 1, Or.inr (Or.inl ⟨j, i, rfl, rfl, hj⟩)⟩
          · rintro ⟨_, ⟨_, h0⟩ | ⟨i', j', _, hi', hj⟩ | ⟨i', j', _, hi', hj⟩⟩
            · omega
            · obtain rfl : i = j' := by omega
              exact ⟨i', hj⟩
            · omega
      · rw [getSy]
        simp only [true_iff]
        exact ⟨0, Or.inl (by simp)⟩
      · obtain ⟨i, rfl⟩ : ∃ i', i = i' + N + 2 := ⟨i - N - 2, by omega⟩
        rw [getS2 i, g5 i (by omega)]
        constructor
        · rintro ⟨j, hj⟩; exact ⟨j + N + 2, Or.inr (Or.inr ⟨j, i, rfl, rfl, hj⟩)⟩
        · rintro ⟨_, ⟨_, h0⟩ | ⟨i', j', _, hi', hj⟩ | ⟨i', j', _, hi', hj⟩⟩
          · omega
          · have := h1 _ _ hj; omega
          · obtain rfl : i = j' := by omega
            exact ⟨i', hj⟩

end Fold

section Bridge

variable {n : ℕ} {m : Model}

/-- Arcs of a structure as a relation on natural numbers. -/
def ArcN (S : SecondaryStructure n) (i j : ℕ) : Prop :=
  ∃ a ∈ S.arcs, a.left.val = i ∧ a.right.val = j

theorem ArcN.lt {S : SecondaryStructure n} {i j : ℕ} (h : ArcN S i j) : i < j ∧ j < n := by
  obtain ⟨a, _, rfl, rfl⟩ := h
  exact ⟨a.ordered, a.right.isLt⟩

theorem ArcN.share {S : SecondaryStructure n} {i j i' j' : ℕ} (h : ArcN S i j) (h' : ArcN S i' j')
    (hs : i = i' ∨ i = j' ∨ j = i' ∨ j = j') : i = i' ∧ j = j' := by
  obtain ⟨a, ha, rfl, rfl⟩ := h
  obtain ⟨b, hb, rfl, rfl⟩ := h'
  have hab : a = b := by
    apply S.eq_of_mem_of_shareEndpoint ha hb
    rcases hs with hs | hs | hs | hs
    · exact ⟨a.left, Or.inl rfl, Or.inl (Fin.ext hs)⟩
    · exact ⟨a.left, Or.inl rfl, Or.inr (Fin.ext hs)⟩
    · exact ⟨a.right, Or.inr rfl, Or.inl (Fin.ext hs)⟩
    · exact ⟨a.right, Or.inr rfl, Or.inr (Fin.ext hs)⟩
  subst hab
  exact ⟨rfl, rfl⟩

theorem ArcN.noncross {S : SecondaryStructure n} {i j i' j' : ℕ} (h : ArcN S i j)
    (h' : ArcN S i' j') : ¬ (i < i' ∧ i' < j ∧ j < j') := by
  obtain ⟨a, ha, rfl, rfl⟩ := h
  obtain ⟨b, hb, rfl, rfl⟩ := h'
  intro hc
  exact S.not_crossing ha hb (Or.inl hc)

theorem str_getD (S : SecondaryStructure n) {i : ℕ} (hi : i < n) :
    ((str S).getD i .dot = .op ↔ ∃ j, ArcN S i j) ∧
    ((str S).getD i .dot = .cl ↔ ∃ j, ArcN S j i) := by
  classical
  have h1 : (str S).getD i .dot = if ∃ a ∈ S.arcs, a.left = (⟨i, hi⟩ : Fin n) then Br.op
      else if ∃ a ∈ S.arcs, a.right = (⟨i, hi⟩ : Fin n) then Br.cl else Br.dot := by
    rw [List.getD_eq_getElem _ _ (by simpa using hi)]
    simp [str]
  have e1 : (∃ a ∈ S.arcs, a.left = (⟨i, hi⟩ : Fin n)) ↔ ∃ j, ArcN S i j := by
    constructor
    · rintro ⟨a, ha, h⟩; exact ⟨a.right.val, a, ha, by rw [h], rfl⟩
    · rintro ⟨j, a, ha, h, _⟩; exact ⟨a, ha, Fin.ext h⟩
  have e2 : (∃ a ∈ S.arcs, a.right = (⟨i, hi⟩ : Fin n)) ↔ ∃ j, ArcN S j i := by
    constructor
    · rintro ⟨a, ha, h⟩; exact ⟨a.left.val, a, ha, rfl, by rw [h]⟩
    · rintro ⟨j, a, ha, _, h⟩; exact ⟨a, ha, Fin.ext h⟩
  rw [h1]
  by_cases p : ∃ j, ArcN S i j
  · have q : ¬ ∃ j, ArcN S j i := by
      rintro ⟨j, hj⟩
      obtain ⟨j', hj'⟩ := p
      have := hj.share hj' (by omega)
      have := hj.lt
      omega
    rw [ite_eq_left (e1.2 p)]
    simp [p, q]
  · rw [ite_eq_right (fun h => p (e1.1 h))]
    by_cases q : ∃ j, ArcN S j i
    · rw [ite_eq_left (e2.2 q)]
      simp [p, q]
    · rw [ite_eq_right (fun h => q (e2.1 h))]
      simp [p, q]

/-- The string of a structure determines the structure. -/
theorem arcN_of_str_eq {S S' : SecondaryStructure n} (h : str S = str S') :
    ∀ d i j, j - i ≤ d → (ArcN S i j → ArcN S' i j) ∧ (ArcN S' i j → ArcN S i j) := by
  -- one direction, given the statement for shorter arcs
  have key : ∀ (P Q : SecondaryStructure n), str P = str Q → ∀ d,
      (∀ i j, j - i < d → (ArcN P i j → ArcN Q i j) ∧ (ArcN Q i j → ArcN P i j)) →
      ∀ i j, j - i = d → ArcN P i j → ArcN Q i j := by
    intro P Q hPQ d ih i j hd hij
    have hlt := hij.lt
    have hop := (str_getD P (i := i) (by omega)).1.2 ⟨j, hij⟩
    rw [hPQ] at hop
    obtain ⟨j', hj'⟩ := (str_getD Q (i := i) (by omega)).1.1 hop
    have hlt' := hj'.lt
    rcases Nat.lt_trichotomy j j' with hjj | rfl | hjj
    · have hcl := (str_getD P (i := j) (by omega)).2.2 ⟨i, hij⟩
      rw [hPQ] at hcl
      obtain ⟨c, hc⟩ := (str_getD Q (i := j) (by omega)).2.1 hcl
      have hclt := hc.lt
      have hci : i < c := by
        by_contra hci
        rcases Nat.lt_or_ge c i with h1 | h1
        · exact hc.noncross hj' ⟨h1, by omega, hjj⟩
        · have := hc.share hj' (by omega)
          omega
      have := (ih c j (by omega)).2 hc
      have := this.share hij (by omega)
      omega
    · exact hj'
    · have := (ih i j' (by omega)).2 hj'
      have := this.share hij (by omega)
      omega
  intro d
  induction d using Nat.strong_induction_on with
  | _ d ih =>
    intro i j hd
    have ih' : ∀ i' j', j' - i' < j - i →
        (ArcN S i' j' → ArcN S' i' j') ∧ (ArcN S' i' j' → ArcN S i' j') :=
      fun i' j' h' => ih (j' - i') (by omega) i' j' le_rfl
    exact ⟨key S S' h (j - i) ih' i j rfl,
      key S' S h.symm (j - i) (fun i' j' h' => ⟨(ih' i' j' h').2, (ih' i' j' h').1⟩) i j rfl⟩

theorem str_injective {S S' : SecondaryStructure n} (h : str S = str S') : S = S' := by
  apply SecondaryStructure.ext
  ext a
  have := arcN_of_str_eq h _ a.left.val a.right.val le_rfl
  have aux : ∀ P : SecondaryStructure n, a ∈ P.arcs ↔ ArcN P a.left.val a.right.val := by
    intro P
    constructor
    · intro ha; exact ⟨a, ha, rfl, rfl⟩
    · rintro ⟨b, hb, h1, h2⟩
      obtain rfl : b = a := Arc.ext (Fin.ext h1) (Fin.ext h2)
      exact hb
  rw [aux, aux]
  exact ⟨this.1, this.2⟩

/-- The word as a function on natural numbers. -/
def wordN (w : Sequence n) (i : ℕ) : Nucleotide := if h : i < n then w ⟨i, h⟩ else .A

theorem fold_segment (w : Sequence n) (S : SecondaryStructure n) (hS : Legal m w S) :
    ∀ len i, i + len ≤ n →
      (∀ a b, ArcN S a b → ((i ≤ a ∧ a < i + len) ↔ (i ≤ b ∧ b < i + len))) →
      Fold m ((List.range' i len).map (wordN w)) ((List.range' i len).map fun p => (str S).getD p .dot)
        (∑ a ∈ S.arcs with i ≤ a.left.val ∧ a.left.val < i + len,
          m.wt (w a.left) (w a.right)) := by
  intro len
  induction len using Nat.strong_induction_on with
  | _ len ih =>
    intro i hi hcl
    rcases len with _ | len
    · have : (S.arcs.filter fun a => i ≤ a.left.val ∧ a.left.val < i + 0) = ∅ := by
        rw [Finset.filter_eq_empty_iff]
        intro a _ h
        omega
      rw [this]
      simpa using Fold.nil
    · have hin : i < n := by omega
      obtain ⟨hop, hc⟩ := str_getD S hin
      rw [List.range'_succ, List.map_cons, List.map_cons]
      by_cases p : ∃ j, ArcN S i j
      · obtain ⟨j, hj⟩ := p
        rw [hop.2 ⟨j, hj⟩]
        have hlt := hj.lt
        have hjr : j < i + (len + 1) := ((hcl i j hj).1 (by omega)).2
        obtain ⟨u, v, rfl, huv⟩ : ∃ u v, j = i + 1 + u ∧ len = u + (v + 1) :=
          ⟨j - i - 1, len - (j - i), by omega, by omega⟩
        subst huv
        have hsplit : List.range' (i + 1) (u + (v + 1)) =
            List.range' (i + 1) u ++ (i + 1 + u) :: List.range' (i + 1 + u + 1) v := by
          rw [← List.range'_succ, ← List.range'_append_1]
        have hjn : i + 1 + u < n := by omega
        have hjc := (str_getD S hjn).2.2 ⟨i, hj⟩
        rw [hsplit, List.map_append, List.map_append, List.map_cons, List.map_cons, hjc]
        have F1 := ih u (by omega) (i + 1) (by omega) (by
          intro a b hab
          have h1 := hcl a b hab
          have h2 := hab.lt
          by_cases hs : a = i ∨ a = i + 1 + u ∨ b = i ∨ b = i + 1 + u
          · have := hab.share hj (by omega)
            omega
          · have h3 := hab.noncross hj
            have h4 := hj.noncross hab
            omega)
        have F2 := ih v (by omega) (i + 1 + u + 1) (by omega) (by
          intro a b hab
          have h1 := hcl a b hab
          have h2 := hab.lt
          by_cases hs : a = i ∨ a = i + 1 + u ∨ b = i ∨ b = i + 1 + u
          · have := hab.share hj (by omega)
            omega
          · have h3 := hab.noncross hj
            have h4 := hj.noncross hab
            omega)
        obtain ⟨a₀, ha₀, hl, hr⟩ := hj
        have wl : wordN w i = w a₀.left := by
          unfold wordN; rw [dite_eq_left hin]; congr 1; exact Fin.ext hl.symm
        have wr : wordN w (i + 1 + u) = w a₀.right := by
          unfold wordN; rw [dite_eq_left hjn]; congr 1; exact Fin.ext hr.symm
        have hL := hS a₀ ha₀
        have := Fold.pair (wordN w i) (wordN w (i + 1 + u)) (by rw [wl, wr]; exact hL.1)
          (by simp; omega) F1 F2
        convert this using 1
        rw [wl, wr]
        classical
        have hset : (S.arcs.filter fun a => i ≤ a.left.val ∧ a.left.val < i + (u + (v + 1) + 1)) =
            insert a₀ ((S.arcs.filter fun a => i + 1 ≤ a.left.val ∧ a.left.val < i + 1 + u) ∪
              (S.arcs.filter fun a => i + 1 + u + 1 ≤ a.left.val ∧
                a.left.val < i + 1 + u + 1 + v)) := by
          ext a
          simp only [Finset.mem_filter, Finset.mem_insert, Finset.mem_union]
          constructor
          · rintro ⟨ha, h1, h2⟩
            by_cases e : a = a₀
            · exact Or.inl e
            · right
              have hne1 : a.left.val ≠ i := by
                intro h
                exact e (S.eq_of_mem_of_shareEndpoint ha ha₀
                  ⟨a.left, Or.inl rfl, Or.inl (Fin.ext (by omega))⟩)
              have hne2 : a.left.val ≠ i + 1 + u := by
                intro h
                exact e (S.eq_of_mem_of_shareEndpoint ha ha₀
                  ⟨a.left, Or.inl rfl, Or.inr (Fin.ext (by omega))⟩)
              by_cases h3 : a.left.val < i + 1 + u
              · exact Or.inl ⟨ha, by omega, h3⟩
              · exact Or.inr ⟨ha, by omega, by omega⟩
          · rintro (rfl | ⟨ha, h1, h2⟩ | ⟨ha, h1, h2⟩)
            · exact ⟨ha₀, by omega, by omega⟩
            · exact ⟨ha, by omega, by omega⟩
            · exact ⟨ha, by omega, by omega⟩
        rw [hset, Finset.sum_insert, Finset.sum_union]
        · omega
        · rw [Finset.disjoint_left]
          intro a h1 h2
          simp only [Finset.mem_filter] at h1 h2
          omega
        · simp only [Finset.mem_union, Finset.mem_filter, not_or, not_and]
          omega
      · have hset : (S.arcs.filter fun a => i ≤ a.left.val ∧ a.left.val < i + (len + 1)) =
            (S.arcs.filter fun a => i + 1 ≤ a.left.val ∧ a.left.val < i + 1 + len) := by
          ext a
          simp only [Finset.mem_filter]
          constructor
          · rintro ⟨ha, h1, h2⟩
            have : a.left.val ≠ i := fun h => p ⟨a.right.val, a, ha, h, rfl⟩
            exact ⟨ha, by omega, by omega⟩
          · rintro ⟨ha, h1, h2⟩
            exact ⟨ha, by omega, by omega⟩
        have q : ¬ ∃ j, ArcN S j i := by
          rintro ⟨j, hj⟩
          have h1 := hcl j i hj
          have h2 := hj.lt
          omega
        have hd : (str S).getD i .dot = .dot := by
          rcases hx : (str S).getD i .dot with _ | _ | _
          · exact absurd (hop.1 hx) p
          · exact absurd (hc.1 hx) q
          · rfl
        rw [hd, hset]
        refine Fold.dot _ (ih len (by omega) (i + 1) (by omega) ?_)
        intro a b hab
        have h1 := hcl a b hab
        have h2 : a ≠ i := fun h => p ⟨b, h ▸ hab⟩
        have h3 : b ≠ i := fun h => q ⟨a, h ▸ hab⟩
        omega

theorem ofFn_eq_map (w : Sequence n) : List.ofFn w = (List.range' 0 n).map (wordN w) := by
  apply List.ext_getElem
  · simp
  · intro i h1 h2
    simp at h1
    simp [wordN, h1]

theorem list_eq_map_getD {α : Type*} (s : List α) (d : α) :
    s = (List.range' 0 s.length).map fun p => s.getD p d := by
  apply List.ext_getElem
  · simp
  · intro i h1 h2
    simp [h1]

theorem fold_of_structure (w : Sequence n) (S : SecondaryStructure n) (hS : Legal m w S) :
    Fold m (List.ofFn w) (str S) (score m w S) := by
  have h := fold_segment w S hS n 0 (by omega) (by
    intro a b hab
    have := hab.lt
    omega)
  rw [ofFn_eq_map]
  have e := list_eq_map_getD (str S) .dot
  rw [str_length] at e
  rw [e]
  have hf : (S.arcs.filter fun a => 0 ≤ a.left.val ∧ a.left.val < 0 + n) = S.arcs := by
    rw [Finset.filter_eq_self]
    intro a _
    have := a.left.isLt
    omega
  rw [hf] at h
  exact h

/-- Balanced strings have a unique parse at the first closing bracket. -/
theorem Fold.split_unique {w₁ w₂ : List Nucleotide} {s₁ s₂ t₁ t₂ : List Br} {k₁ k₂ : ℕ}
    {m₁ m₂ : Model} (h₁ : Fold m₁ w₁ s₁ k₁) (h₂ : Fold m₂ w₂ s₂ k₂)
    (h : s₁ ++ .cl :: t₁ = s₂ ++ .cl :: t₂) : s₁ = s₂ ∧ t₁ = t₂ := by
  induction h₁ generalizing w₂ s₂ t₁ t₂ k₂ with
  | nil =>
    cases h₂ with
    | nil => simpa using h
    | dot x _ => simp at h
    | pair x y _ _ _ _ => simp at h
  | dot x _ ih =>
    cases h₂ with
    | nil => simp at h
    | dot x' h' =>
      simp only [List.cons_append, List.cons.injEq, true_and] at h
      obtain ⟨rfl, rfl⟩ := ih h' h
      exact ⟨rfl, rfl⟩
    | pair x' y _ _ _ _ => simp at h
  | pair x y _ _ _ _ ih1 ih2 =>
    cases h₂ with
    | nil => simp at h
    | dot x' h' => simp at h
    | pair x' y' _ _ a b =>
      simp only [List.cons_append, List.cons.injEq, true_and, List.append_assoc] at h
      obtain ⟨rfl, h'⟩ := ih1 a h
      obtain ⟨rfl, rfl⟩ := ih2 b h'
      exact ⟨rfl, rfl⟩

/-- The score is determined by the word and the string. -/
theorem Fold.score_unique {w : List Nucleotide} {s : List Br} {k l : ℕ} (h : Fold m w s k)
    (h' : Fold m w s l) : k = l := by
  have aux : ∀ {w s k}, Fold m w s k → ∀ {w' s' l}, Fold m w' s' l → w = w' → s = s' → k = l := by
    intro w s k h
    induction h with
    | nil => rintro _ _ _ h' rfl rfl; cases h'; rfl
    | dot x _ ih =>
      intro w' s' l h' hw hs
      cases h' with
      | nil => simp at hw
      | dot x' h' =>
        injection hw with _ hw
        injection hs with _ hs
        exact ih h' hw hs
      | pair x' y _ _ _ _ => simp at hs
    | pair x y _ _ hu hv ih1 ih2 =>
      intro w' s' l h' hw hs
      cases h' with
      | nil => simp at hw
      | dot x' h' => simp at hs
      | pair x' y' _ _ a b =>
        injection hw with hx hw
        injection hs with _ hs
        subst hx
        obtain ⟨e1, e2⟩ := hu.split_unique a hs
        have hlen := hu.length_eq.trans ((congrArg List.length e1).trans a.length_eq.symm)
        obtain ⟨e3, e4⟩ := List.append_inj hw hlen
        injection e4 with hy e5
        subst hy
        rw [ih1 a e3 e1, ih2 b e5 e2]
  exact aux h h' rfl rfl

/-- Every fold is the string of a legal structure. -/
theorem structure_of_fold {w : Sequence n} {s : List Br} {k : ℕ} (h : Fold m (List.ofFn w) s k) :
    ∃ S : SecondaryStructure n, str S = s ∧ Legal m w S ∧ score m w S = k := by
  classical
  obtain ⟨R, h1, h2, h3, h4, h5⟩ := h.exists_rel
  have hlen := h.length_eq
  simp only [List.length_ofFn] at h1 h4 h5 hlen
  let S : SecondaryStructure n :=
    { arcs := Finset.univ.filter fun a => R a.left.val a.right.val
      isPartialMatching := by
        intro a ha b hb hs
        simp only [Finset.mem_filter, Finset.mem_univ, true_and] at ha hb
        obtain ⟨p, hp, hq⟩ := hs
        have := h2 _ _ _ _ ha hb (by
          rcases hp with rfl | rfl <;> rcases hq with hq | hq <;> simp [hq])
        exact Arc.ext (Fin.ext this.1) (Fin.ext this.2)
      isNoncrossing := by
        intro a ha b hb hc
        simp only [Finset.mem_filter, Finset.mem_univ, true_and] at ha hb
        rcases hc with hc | hc
        · exact h3 _ _ _ _ ha hb hc
        · exact h3 _ _ _ _ hb ha hc }
  have hR : ∀ i j, ArcN S i j ↔ R i j := by
    intro i j
    constructor
    · rintro ⟨a, ha, rfl, rfl⟩
      simpa [S] using ha
    · intro hij
      have hb := h1 i j hij
      exact ⟨⟨⟨i, by omega⟩, ⟨j, hb.2.1⟩, hb.1⟩, by simpa [S] using hij, rfl, rfl⟩
  have hstr : str S = s := by
    apply List.ext_getElem
    · simp [hlen]
    · intro i hi hi'
      simp only [str_length] at hi
      obtain ⟨e1, e2⟩ := str_getD S hi
      have e3 := h4 i hi
      have e4 := h5 i hi
      rw [← List.getD_eq_getElem _ Br.dot, ← List.getD_eq_getElem _ Br.dot]
      simp only [hR] at e1 e2
      rcases hx : (str S).getD i .dot with _ | _ | _
      · exact (e3.2 (e1.1 hx)).symm
      · exact (e4.2 (e2.1 hx)).symm
      · rcases hy : s.getD i .dot with _ | _ | _
        · rw [e1.2 (e3.1 hy)] at hx; exact absurd hx (by simp)
        · rw [e2.2 (e4.1 hy)] at hx; exact absurd hx (by simp)
        · rfl
  have hleg : Legal m w S := by
    intro a ha
    have : R a.left.val a.right.val := by simpa [S] using ha
    obtain ⟨_, _, c, d⟩ := h1 _ _ this
    refine ⟨?_, c⟩
    simpa using d
  refine ⟨S, hstr, hleg, ?_⟩
  have := fold_of_structure w S hleg
  rw [hstr] at this
  exact this.score_unique h

/-- Designs in the sense of structures and designs in the sense of folds agree. -/
theorem designs_iff (w : Sequence n) (T : SecondaryStructure n) :
    Designs m w T ↔ DesL m (List.ofFn w) (str T) := by
  constructor
  · rintro ⟨h1, h2⟩
    refine ⟨_, fold_of_structure w T h1, fun s l hs hne => ?_⟩
    obtain ⟨S, rfl, hS, rfl⟩ := structure_of_fold hs
    exact h2 S hS fun h => hne (h ▸ rfl)
  · rintro ⟨k, h1, h2⟩
    obtain ⟨S, hS, hleg, hk⟩ := structure_of_fold h1
    obtain rfl := str_injective hS
    refine ⟨hleg, fun S' hS' hne => ?_⟩
    rw [hk]
    exact h2 _ _ (fold_of_structure w S' hS') fun h => hne (str_injective h)

/-- The decision problem on lists. -/
theorem yes_iff (v : Variant) (t : List Br) :
    Yes v t ↔ ∃ w : List Nucleotide, v.ok w ∧ DesL v.model w t := by
  constructor
  · rintro ⟨S, hS, w, hok, hd⟩
    refine ⟨List.ofFn w, hok, ?_⟩
    have := (designs_iff w S).1 hd
    rwa [hS] at this
  · rintro ⟨w, hok, k, h1, h2⟩
    have hlen := h1.length_eq
    obtain ⟨w', rfl⟩ : ∃ w' : Sequence t.length, List.ofFn w' = w := by
      refine ⟨fun i => w[i.val]'(by rw [hlen]; exact i.isLt), ?_⟩
      apply List.ext_getElem
      · simp [hlen]
      · intro i _ _
        simp
    obtain ⟨S, hS, _, _⟩ := structure_of_fold h1
    refine ⟨S, hS, w', hok, (designs_iff w' S).2 ?_⟩
    rw [hS]
    exact ⟨k, h1, h2⟩

end Bridge

end RNAComplexity
