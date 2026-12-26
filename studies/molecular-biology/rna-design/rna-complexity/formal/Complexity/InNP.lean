import Complexity.Fold
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith

/-!
# Membership in NP

The witness for a yes-instance `t` is a word `w` of the same length.  The
verifier computes, by an interval dynamic program, the maximum score of a legal
fold of `w` and whether the maximum is attained once, and compares the result
with the score of `t`.

All programs run in the monad `Tick`, which counts elementary steps.  A step is
one arithmetic operation, one comparison, or one indexed read of the word or of
the table, as on a random-access machine.  `verify_steps` bounds the number of
steps by `100 (n + 1) ^ 3`, where `n` is the length of the input.
-/

set_option autoImplicit false

namespace RNAComplexity

open RNA

attribute [-simp] RNA.Nucleotide.comp

/-! ### Counted programs -/

/-- A value together with a number of steps. -/
structure Tick (α : Type) where
  val : α
  steps : ℕ

namespace Tick

instance : Monad Tick where
  pure a := ⟨a, 0⟩
  bind x f := ⟨(f x.val).val, x.steps + (f x.val).steps⟩

/-- Spend `n` steps. -/
def tick (n : ℕ) : Tick Unit := ⟨(), n⟩

@[simp] theorem val_pure {α : Type} (a : α) : (pure a : Tick α).val = a := rfl
@[simp] theorem steps_pure {α : Type} (a : α) : (pure a : Tick α).steps = 0 := rfl
@[simp] theorem val_bind {α β : Type} (x : Tick α) (f : α → Tick β) : (x >>= f).val = (f x.val).val := rfl
@[simp] theorem steps_bind {α β : Type} (x : Tick α) (f : α → Tick β) :
    (x >>= f).steps = x.steps + (f x.val).steps := rfl
@[simp] theorem val_tick (n : ℕ) : (tick n).val = () := rfl
@[simp] theorem steps_tick (n : ℕ) : (tick n).steps = n := rfl

end Tick

open Tick

/-- The maximum score and its multiplicity, capped at two. -/
abbrev Opt := ℕ × ℕ

def merge (a b : Opt) : Opt :=
  if a.1 < b.1 then b else if b.1 < a.1 then a else (a.1, min 2 (a.2 + b.2))

def comb (s : ℕ) (a b : Opt) : Opt := (s + a.1 + b.1, min 2 (a.2 * b.2))

/-- Loop over the partners `k, k + 1, …` of the site `i`.  One round reads two
letters and two table entries, and performs at most twelve further operations. -/
def loopM (m : Model) (w : List Nucleotide) (rows : List (List Opt)) (i j : ℕ) :
    ℕ → ℕ → Opt → Tick Opt
  | 0, _, acc => pure acc
  | c + 1, k, acc => do
    tick 16
    let a := w.getD i .A
    let b := w.getD k .A
    loopM m w rows i j c (k + 1)
      (if 0 < m.wt a b ∧ m.θ < k - i then
        merge acc (comb (m.wt a b) ((rows.getD 0 []).getD k (0, 1)) ((rows.getD (k - i) []).getD j (0, 1)))
      else acc)

/-- The entry for the sites `i ≤ p < j`; `rows` contains the rows `i + 1, i + 2, …`. -/
def cellM (m : Model) (w : List Nucleotide) (rows : List (List Opt)) (i j : ℕ) : Tick Opt := do
  tick 4
  if j ≤ i then pure (0, 1)
  else loopM m w rows i j (j - (i + 1)) (i + 1) ((rows.getD 0 []).getD j (0, 1))

/-- A row of the table. -/
def rowM (m : Model) (w : List Nucleotide) (rows : List (List Opt)) (i : ℕ) : List ℕ → Tick (List Opt)
  | [] => pure []
  | j :: js => do
    tick 1
    let x ← cellM m w rows i j
    let xs ← rowM m w rows i js
    pure (x :: xs)

/-- The last `s` rows of the table. -/
def tabM (m : Model) (w : List Nucleotide) : ℕ → Tick (List (List Opt))
  | 0 => pure []
  | s + 1 => do
    tick 1
    let rows ← tabM m w s
    let r ← rowM m w rows (w.length - s) (List.range (w.length + 1))
    pure (r :: rows)

/-- The interval dynamic program. -/
def dpM (m : Model) (w : List Nucleotide) : Tick Opt := do
  let t ← tabM m w (w.length + 1)
  tick 2
  pure ((t.getD 0 []).getD w.length (0, 1))

/-- Score of a given structure, with a stack. -/
def scoreM (m : Model) : List Nucleotide → List Br → List (Nucleotide × ℕ) → ℕ → ℕ → Tick (Option ℕ)
  | [], [], [], _, acc => pure (some acc)
  | _ :: w, .dot :: t, st, p, acc => do tick 2; scoreM m w t st (p + 1) acc
  | x :: w, .op :: t, st, p, acc => do tick 3; scoreM m w t ((x, p) :: st) (p + 1) acc
  | y :: w, .cl :: t, (x, q) :: st, p, acc => do
    tick 8
    if 0 < m.wt x y ∧ m.θ < p - q then scoreM m w t st (p + 1) (acc + m.wt x y) else pure none
  | _, _, _, _, _ => pure none

/-! ### The score of a structure -/

section score

variable {m : Model}

theorem scoreM_fold {u : List Nucleotide} {s : List Br} {k : ℕ} (h : Fold m u s k) :
    ∀ w t st p acc, (scoreM m (u ++ w) (s ++ t) st p acc).val =
      (scoreM m w t st (p + u.length) (acc + k)).val := by
  induction h with
  | nil => intro w t st p acc; simp
  | dot x _ ih =>
    intro w t st p acc
    simp only [List.cons_append, scoreM, val_bind, ih, List.length_cons]
    congr 2; omega
  | @pair x y u v s t k l hxy hθ _ _ ih1 ih2 =>
    intro w t' st p acc
    simp only [List.cons_append, List.append_assoc, scoreM, val_bind, ih1]
    rw [ite_eq_left ⟨hxy, by omega⟩, ih2]
    simp only [List.length_cons, List.length_append]
    congr 2 <;> omega

/-- What remains to be closed, for a stack of open arcs. -/
def Clo (m : Model) : List (Nucleotide × ℕ) → List Nucleotide → List Br → ℕ → ℕ → Prop
  | [], w, t, _, j => Fold m w t j
  | (x, q) :: st, w, t, p, j => ∃ u y v s t' k₁ j', w = u ++ y :: v ∧ t = s ++ .cl :: t' ∧
      Fold m u s k₁ ∧ 0 < m.wt x y ∧ m.θ < p + u.length - q ∧ Clo m st v t' (p + u.length + 1) j' ∧
      j = k₁ + m.wt x y + j'

theorem clo_of_scoreM : ∀ (w : List Nucleotide) (t : List Br) (st : List (Nucleotide × ℕ))
    (p acc k : ℕ), (scoreM m w t st p acc).val = some k → ∃ j, Clo m st w t p j ∧ k = acc + j := by
  intro w
  induction w with
  | nil =>
    intro t st p acc k h
    rcases t with _ | ⟨b, t⟩
    · rcases st with _ | ⟨q, st⟩
      · simp only [scoreM, val_pure, Option.some.injEq] at h
        exact ⟨0, .nil, by omega⟩
      · simp [scoreM] at h
    · simp [scoreM] at h
  | cons x w ih =>
    intro t st p acc k h
    rcases t with _ | ⟨b, t⟩
    · simp [scoreM] at h
    cases b with
    | dot =>
      simp only [scoreM, val_bind] at h
      obtain ⟨j, h1, h2⟩ := ih _ _ _ _ _ h
      refine ⟨j, ?_, h2⟩
      cases st with
      | nil => exact .dot x h1
      | cons q st =>
        obtain ⟨u, y, v, s, t', k₁, j', rfl, rfl, a1, a2, a3, a4, a5⟩ := h1
        refine ⟨x :: u, y, v, .dot :: s, t', k₁, j', rfl, rfl, .dot x a1, a2, by simp; omega, ?_, a5⟩
        simpa [Nat.add_assoc, Nat.add_comm 1] using a4
    | op =>
      simp only [scoreM, val_bind] at h
      obtain ⟨j, h1, h2⟩ := ih _ _ _ _ _ h
      obtain ⟨u, y, v, s, t', k₁, j', rfl, rfl, a1, a2, a3, a4, a5⟩ := h1
      refine ⟨j, ?_, h2⟩
      have hθ : m.θ ≤ u.length := by omega
      cases st with
      | nil =>
        have := Fold.pair x y a2 hθ a1 a4
        have e : j = m.wt x y + k₁ + j' := by omega
        rw [e]; exact this
      | cons q st =>
        obtain ⟨u', y', v', s', t'', k₂, j'', rfl, rfl, b1, b2, b3, b4, b5⟩ := a4
        refine ⟨x :: (u ++ y :: u'), y', v', .op :: (s ++ .cl :: s'), t'', _, j'', by simp, by simp,
          Fold.pair x y a2 hθ a1 b1, b2, by simp; omega, ?_, by omega⟩
        have e : p + (x :: (u ++ y :: u')).length + 1 = p + 1 + u.length + 1 + u'.length + 1 := by
          simp; omega
        rw [e]; exact b4
    | cl =>
      rcases st with _ | ⟨⟨z, q⟩, st⟩
      · simp [scoreM] at h
      · simp only [scoreM, val_bind] at h
        split at h
        · rename_i hc
          obtain ⟨j, h1, h2⟩ := ih _ _ _ _ _ h
          exact ⟨m.wt z x + j, ⟨[], x, w, [], t, 0, j, rfl, rfl, .nil, hc.1, by simpa using hc.2,
            by simpa using h1, by omega⟩, by omega⟩
        · simp at h

theorem scoreM_iff {w : List Nucleotide} {t : List Br} {k : ℕ} :
    (scoreM m w t [] 0 0).val = some k ↔ Fold m w t k := by
  constructor
  · intro h
    obtain ⟨j, h1, h2⟩ := clo_of_scoreM _ _ _ _ _ _ h
    rw [show k = j by omega]; exact h1
  · intro h
    have := scoreM_fold h [] [] [] 0 0
    simpa [scoreM] using this

theorem scoreM_steps : ∀ (w : List Nucleotide) (t : List Br) (st : List (Nucleotide × ℕ)) (p acc : ℕ),
    (scoreM m w t st p acc).steps ≤ 8 * w.length := by
  intro w
  induction w with
  | nil =>
    intro t st p acc
    rcases t with _ | ⟨b, t⟩ <;> rcases st with _ | ⟨q, st⟩ <;> simp [scoreM]
  | cons x w ih =>
    intro t st p acc
    rcases t with _ | ⟨b, t⟩
    · simp [scoreM]
    cases b with
    | dot => simp only [scoreM, steps_bind, steps_tick, List.length_cons]; have := ih t st (p + 1) acc; omega
    | op =>
      simp only [scoreM, steps_bind, steps_tick, List.length_cons]
      have := ih t ((x, p) :: st) (p + 1) acc; omega
    | cl =>
      rcases st with _ | ⟨⟨z, q⟩, st⟩
      · simp [scoreM]
      · simp only [scoreM, steps_bind, steps_tick, List.length_cons]
        have := ih t st (p + 1) (acc + m.wt z x)
        split
        · omega
        · simp

end score

/-! ### Correctness of the dynamic program -/

/-- `V` is the maximum of the scores in `S`, with multiplicity one exactly when it is
attained once. -/
def Rep (S : List Br → ℕ → Prop) (V : Opt) : Prop :=
  (∃ s, S s V.1) ∧ (∀ s k, S s k → k ≤ V.1) ∧ 1 ≤ V.2 ∧
    (V.2 = 1 ↔ ∀ s s', S s V.1 → S s' V.1 → s = s')

theorem Rep.merge {S T : List Br → ℕ → Prop} {a b : Opt} (ha : Rep S a) (hb : Rep T b)
    (hd : ∀ s k l, S s k → T s l → False) : Rep (fun s k => S s k ∨ T s k) (merge a b) := by
  obtain ⟨⟨s₁, a1⟩, a2, a3, a4⟩ := ha
  obtain ⟨⟨s₂, b1⟩, b2, b3, b4⟩ := hb
  unfold RNAComplexity.merge
  split
  · rename_i h
    refine ⟨⟨s₂, Or.inr b1⟩, ?_, b3, ?_⟩
    · rintro s k (h1 | h1)
      · have := a2 s k h1; omega
      · exact b2 s k h1
    · rw [b4]
      constructor
      · rintro h1 s s' (h2 | h2) (h3 | h3)
        · have := a2 _ _ h2; omega
        · have := a2 _ _ h2; omega
        · have := a2 _ _ h3; omega
        · exact h1 s s' h2 h3
      · intro h1 s s' h2 h3; exact h1 s s' (Or.inr h2) (Or.inr h3)
  · split
    · rename_i h
      refine ⟨⟨s₁, Or.inl a1⟩, ?_, a3, ?_⟩
      · rintro s k (h1 | h1)
        · exact a2 s k h1
        · have := b2 s k h1; omega
      · rw [a4]
        constructor
        · rintro h1 s s' (h2 | h2) (h3 | h3)
          · exact h1 s s' h2 h3
          · have := b2 _ _ h3; omega
          · have := b2 _ _ h2; omega
          · have := b2 _ _ h2; omega
        · intro h1 s s' h2 h3; exact h1 s s' (Or.inl h2) (Or.inl h3)
    · rename_i h1 h2
      have e : a.1 = b.1 := by omega
      refine ⟨⟨s₁, Or.inl a1⟩, ?_, by simp; omega, ?_⟩
      · rintro s k (h3 | h3)
        · exact a2 s k h3
        · have := b2 s k h3; simp only; omega
      · simp only
        constructor
        · intro h3; omega
        · intro h3
          exfalso
          have := h3 s₁ s₂ (Or.inl a1) (Or.inr (e ▸ b1))
          subst this
          exact hd _ _ _ a1 b1

section dp

variable {m : Model} {w : List Nucleotide}

/-- The sites `i ≤ p < j` of the word. -/
def seg (w : List Nucleotide) (i j : ℕ) : List Nucleotide := (w.drop i).take (j - i)

theorem seg_cons {i j : ℕ} (hij : i < j) (hj : j ≤ w.length) :
    seg w i j = w.getD i .A :: seg w (i + 1) j := by
  have hi : i < w.length := by omega
  unfold seg
  rw [List.drop_eq_getElem_cons hi, show j - i = (j - (i + 1)) + 1 by omega, List.take_succ_cons,
    List.getD_eq_getElem _ _ hi]

theorem seg_length {i j : ℕ} (hj : j ≤ w.length) : (seg w i j).length = j - i := by
  unfold seg; simp; omega

theorem seg_split {i k j : ℕ} (hik : i ≤ k) (hkj : k < j) (hj : j ≤ w.length) :
    seg w i j = seg w i k ++ w.getD k .A :: seg w (k + 1) j := by
  rw [← seg_cons hkj hj]
  unfold seg
  rw [show j - i = (k - i) + (j - k) by omega, List.take_add, List.drop_drop,
    show i + (k - i) = k by omega]

/-- Folds of a segment. -/
def SF (m : Model) (w : List Nucleotide) (i j : ℕ) (s : List Br) (k : ℕ) : Prop :=
  Fold m (seg w i j) s k

/-- Folds in which the first site pairs with the site `k`. -/
def SP (m : Model) (w : List Nucleotide) (i k j : ℕ) (s : List Br) (l : ℕ) : Prop :=
  ∃ s₁ s₂ k₁ k₂, s = .op :: (s₁ ++ .cl :: s₂) ∧ SF m w (i + 1) k s₁ k₁ ∧ SF m w (k + 1) j s₂ k₂ ∧
    l = m.wt (w.getD i .A) (w.getD k .A) + k₁ + k₂

theorem Rep.comb {i k j : ℕ} (hk : k < w.length) {a b : Opt} (ha : Rep (SF m w (i + 1) k) a)
    (hb : Rep (SF m w (k + 1) j) b) :
    Rep (SP m w i k j) (comb (m.wt (w.getD i .A) (w.getD k .A)) a b) := by
  obtain ⟨⟨s₁, a1⟩, a2, a3, a4⟩ := ha
  obtain ⟨⟨s₂, b1⟩, b2, b3, b4⟩ := hb
  unfold RNAComplexity.comb
  refine ⟨⟨_, s₁, s₂, _, _, rfl, a1, b1, rfl⟩, ?_, ?_, ?_⟩
  · rintro _ _ ⟨t₁, t₂, k₁, k₂, rfl, h1, h2, rfl⟩
    have := a2 _ _ h1; have := b2 _ _ h2; simp only; omega
  · have : 1 ≤ a.2 * b.2 := Nat.mul_pos a3 b3
    simp only; omega
  · simp only
    have hmul : min 2 (a.2 * b.2) = 1 ↔ a.2 = 1 ∧ b.2 = 1 := by
      constructor
      · intro h
        have h1 : a.2 * b.2 = 1 := by omega
        exact ⟨Nat.eq_one_of_mul_eq_one_right h1, Nat.eq_one_of_mul_eq_one_left h1⟩
      · rintro ⟨h1, h2⟩; rw [h1, h2]; rfl
    rw [hmul, a4, b4]
    constructor
    · rintro ⟨h1, h2⟩ _ _ ⟨t₁, t₂, k₁, k₂, rfl, c1, c2, c3⟩ ⟨u₁, u₂, l₁, l₂, rfl, d1, d2, d3⟩
      have := a2 _ _ c1; have := b2 _ _ c2; have := a2 _ _ d1; have := b2 _ _ d2
      obtain rfl : k₁ = a.1 := by omega
      obtain rfl : k₂ = b.1 := by omega
      obtain rfl : l₁ = a.1 := by omega
      obtain rfl : l₂ = b.1 := by omega
      rw [h1 _ _ c1 d1, h2 _ _ c2 d2]
    · intro h
      constructor
      · intro t t' h1 h2
        have := h _ _ ⟨t, s₂, _, _, rfl, h1, b1, rfl⟩ ⟨t', s₂, _, _, rfl, h2, b1, rfl⟩
        simp only [List.cons.injEq, true_and] at this
        exact (h1.split_unique h2 this).1
      · intro t t' h1 h2
        have := h _ _ ⟨s₁, t, _, _, rfl, a1, h1, rfl⟩ ⟨s₁, t', _, _, rfl, a1, h2, rfl⟩
        simp only [List.cons.injEq, true_and, List.append_cancel_left_eq] at this
        exact this

/-- Legal partners of the first site. -/
def Lg (m : Model) (w : List Nucleotide) (i k : ℕ) : Prop :=
  0 < m.wt (w.getD i .A) (w.getD k .A) ∧ m.θ < k - i

/-- Folds of a segment by the role of the first site, restricted to partners below `k`. -/
def Upto (m : Model) (w : List Nucleotide) (i j k : ℕ) (s : List Br) (l : ℕ) : Prop :=
  (∃ s', s = .dot :: s' ∧ SF m w (i + 1) j s' l) ∨
  (∃ p, i < p ∧ p < k ∧ Lg m w i p ∧ SP m w i p j s l)

theorem SF_iff {i j : ℕ} (hij : i < j) (hj : j ≤ w.length) (s : List Br) (l : ℕ) :
    SF m w i j s l ↔ Upto m w i j j s l := by
  unfold SF
  rw [seg_cons hij hj]
  constructor
  · intro h
    generalize hw' : w.getD i .A :: seg w (i + 1) j = w' at h
    cases h with
    | nil => simp at hw'
    | dot x h =>
      injection hw' with h1 h2
      subst h2
      exact Or.inl ⟨_, rfl, h⟩
    | @pair x y u v s₁ s₂ k₁ k₂ hxy hθ a b =>
      injection hw' with h1 h2
      subst h1
      right
      have hlen := congrArg List.length h2
      rw [seg_length hj] at hlen
      simp only [List.length_append, List.length_cons] at hlen
      have hp : i + 1 + u.length < j := by omega
      have hs := seg_split (w := w) (i := i + 1) (k := i + 1 + u.length) (by omega) hp hj
      rw [hs] at h2
      obtain ⟨e1, e2⟩ := List.append_inj h2 (by rw [seg_length (by omega)]; omega)
      injection e2 with e2 e3
      refine ⟨i + 1 + u.length, by omega, hp, ⟨by rw [e2]; exact hxy, by omega⟩, s₁, s₂, k₁, k₂, rfl, ?_,
        ?_, by rw [e2]⟩
      · unfold SF; rw [e1]; exact a
      · unfold SF; rw [e3]; exact b
  · rintro (⟨s', rfl, h⟩ | ⟨p, h1, h2, ⟨h3, h4⟩, s₁, s₂, k₁, k₂, rfl, a, b, rfl⟩)
    · exact .dot _ h
    · rw [seg_split (i := i + 1) (k := p) (by omega) h2 hj]
      exact .pair _ _ h3 (by rw [seg_length (by omega)]; omega) a b

theorem loopM_rep {rows : List (List Opt)} {i j : ℕ} (hj : j ≤ w.length)
    (hr : ∀ r c, i + 1 + r ≤ w.length → c ≤ w.length →
      Rep (SF m w (i + 1 + r) c) ((rows.getD r []).getD c (0, 1))) :
    ∀ c k acc, k + c = j → i < k → Rep (Upto m w i j k) acc →
      Rep (Upto m w i j j) (loopM m w rows i j c k acc).val := by
  intro c
  induction c with
  | zero =>
    intro k acc hk _ h
    obtain rfl : k = j := by omega
    exact h
  | succ c ih =>
    intro k acc hk hik h
    simp only [loopM, val_bind]
    refine ih (k + 1) _ (by omega) (by omega) ?_
    have hkw : k < w.length := by omega
    split
    · rename_i hlg
      have h1 := hr 0 k (by omega) (by omega)
      have h2 := hr (k - i) j (by omega) hj
      rw [Nat.add_zero] at h1
      rw [show i + 1 + (k - i) = k + 1 by omega] at h2
      have := h.merge (Rep.comb hkw h1 h2) (by
        rintro s l l' (⟨s', rfl, _⟩ | ⟨p, p1, p2, _, s₁, s₂, _, _, rfl, a, _⟩)
          ⟨t₁, t₂, _, _, e, b, _⟩
        · simp at e
        · simp only [List.cons.injEq, true_and] at e
          have e1 := (a.split_unique b e).1
          have l1 := a.length_eq
          have l2 := b.length_eq
          rw [seg_length (by omega)] at l1 l2
          rw [e1] at l1
          omega)
      have e : (fun s l => Upto m w i j k s l ∨ SP m w i k j s l) = Upto m w i j (k + 1) := by
        funext s l
        apply propext
        constructor
        · rintro ((h | ⟨p, p1, p2, p3⟩) | h)
          · exact Or.inl h
          · exact Or.inr ⟨p, p1, by omega, p3⟩
          · exact Or.inr ⟨k, hik, by omega, hlg, h⟩
        · rintro (h | ⟨p, p1, p2, p3⟩)
          · exact Or.inl (Or.inl h)
          · rcases Nat.lt_or_ge p k with h | h
            · exact Or.inl (Or.inr ⟨p, p1, h, p3⟩)
            · obtain rfl : p = k := by omega
              exact Or.inr p3.2
      rw [← e]
      exact this
    · rename_i hlg
      have e : Upto m w i j k = Upto m w i j (k + 1) := by
        funext s l
        apply propext
        constructor
        · rintro (h | ⟨p, p1, p2, p3⟩)
          · exact Or.inl h
          · exact Or.inr ⟨p, p1, by omega, p3⟩
        · rintro (h | ⟨p, p1, p2, p3⟩)
          · exact Or.inl h
          · rcases Nat.lt_or_ge p k with h | h
            · exact Or.inr ⟨p, p1, h, p3⟩
            · obtain rfl : p = k := by omega
              exact absurd p3.1 hlg
      rw [← e]; exact h

theorem rep_empty {i j : ℕ} (hij : j ≤ i) : Rep (SF m w i j) (0, 1) := by
  have : seg w i j = [] := by unfold seg; simp [show j - i = 0 by omega]
  have key : ∀ s k, SF m w i j s k → s = [] ∧ k = 0 := by
    intro s k h
    unfold SF at h
    rw [this] at h
    cases h
    exact ⟨rfl, rfl⟩
  refine ⟨⟨[], ?_⟩, fun s k h => (key s k h).2.le, le_rfl, ?_⟩
  · unfold SF; rw [this]; exact .nil
  · simp only [true_iff]
    intro s s' h h'
    rw [(key _ _ h).1, (key _ _ h').1]

theorem cellM_rep {rows : List (List Opt)} {i j : ℕ} (hj : j ≤ w.length)
    (hr : ∀ r c, i + 1 + r ≤ w.length → c ≤ w.length →
      Rep (SF m w (i + 1 + r) c) ((rows.getD r []).getD c (0, 1))) :
    Rep (SF m w i j) (cellM m w rows i j).val := by
  simp only [cellM, val_bind]
  split
  · rename_i h; exact rep_empty h
  · rename_i h
    have hij : i < j := by omega
    have e : SF m w i j = Upto m w i j j := by
      funext s l; exact propext (SF_iff hij hj s l)
    rw [e]
    refine loopM_rep hj hr _ _ _ (by omega) (by omega) ?_
    have h0 := hr 0 j (by omega) hj
    rw [Nat.add_zero] at h0
    have key : ∀ s l, Upto m w i j (i + 1) s l ↔ ∃ s', s = .dot :: s' ∧ SF m w (i + 1) j s' l := by
      intro s l
      constructor
      · rintro (h | ⟨p, p1, p2, _⟩)
        · exact h
        · omega
      · exact Or.inl
    obtain ⟨⟨s, a1⟩, a2, a3, a4⟩ := h0
    refine ⟨⟨_, (key _ _).2 ⟨s, rfl, a1⟩⟩, ?_, a3, ?_⟩
    · intro s l h
      obtain ⟨s', _, h⟩ := (key _ _).1 h
      exact a2 _ _ h
    · rw [a4]
      constructor
      · intro h1 s s' h2 h3
        obtain ⟨t, rfl, h2'⟩ := (key _ _).1 h2
        obtain ⟨t', rfl, h3'⟩ := (key _ _).1 h3
        rw [h1 _ _ h2' h3']
      · intro h1 s s' h2 h3
        have := h1 _ _ ((key _ _).2 ⟨s, rfl, h2⟩) ((key _ _).2 ⟨s', rfl, h3⟩)
        simpa using this

theorem rowM_get {rows : List (List Opt)} {i : ℕ} : ∀ (js : List ℕ) (c : ℕ), c < js.length →
    (rowM m w rows i js).val.getD c (0, 1) = (cellM m w rows i (js.getD c 0)).val := by
  intro js
  induction js with
  | nil => intro c h; simp at h
  | cons j js ih =>
    intro c h
    simp only [rowM, val_bind, val_pure]
    rcases c with _ | c
    · simp
    · simp only [List.getD_cons_succ]
      exact ih c (by simpa using h)

theorem tabM_rep : ∀ s, s ≤ w.length + 1 → ∀ r c, w.length + 1 - s + r ≤ w.length → c ≤ w.length →
    Rep (SF m w (w.length + 1 - s + r) c) (((tabM m w s).val.getD r []).getD c (0, 1)) := by
  intro s
  induction s with
  | zero => intro _ r c h _; omega
  | succ s ih =>
    intro hs r c hr hc
    simp only [tabM, val_bind, val_pure]
    rcases r with _ | r
    · simp only [List.getD_cons_zero, Nat.add_zero]
      rw [rowM_get _ _ (by simp; omega)]
      have : (List.range (w.length + 1)).getD c 0 = c := by
        rw [List.getD_eq_getElem _ _ (by simp; omega)]; simp
      rw [this, show w.length + 1 - (s + 1) = w.length - s by omega]
      refine cellM_rep hc ?_
      intro r c' h1 h2
      have := ih (by omega) r c' (by omega) h2
      rwa [show w.length + 1 - s + r = w.length - s + 1 + r by omega] at this
    · simp only [List.getD_cons_succ]
      have := ih (by omega) r c (by omega) hc
      rwa [show w.length + 1 - s + r = w.length + 1 - (s + 1) + (r + 1) by omega] at this

/-- The dynamic program returns the maximum score and whether it is attained once. -/
theorem dpM_rep : Rep (fun s k => Fold m w s k) (dpM m w).val := by
  have := tabM_rep (m := m) (w := w) (w.length + 1) le_rfl 0 w.length (by omega) le_rfl
  simp only [Nat.sub_self, Nat.add_zero] at this
  simp only [dpM, val_bind, val_pure]
  have e : (fun s k => Fold m w s k) = SF m w 0 w.length := by
    funext s k; unfold SF seg; simp
  rw [e]; exact this

/-! ### Step counts -/

theorem loopM_steps {rows : List (List Opt)} {i j : ℕ} : ∀ c k acc,
    (loopM m w rows i j c k acc).steps = 16 * c := by
  intro c
  induction c with
  | zero => intro k acc; rfl
  | succ c ih => intro k acc; simp only [loopM, steps_bind, steps_tick, ih]; omega

theorem cellM_steps {rows : List (List Opt)} {i j : ℕ} (hj : j ≤ w.length) :
    (cellM m w rows i j).steps ≤ 4 + 16 * w.length := by
  simp only [cellM, steps_bind, steps_tick]
  split
  · simp
  · rw [loopM_steps]; omega

theorem rowM_steps {rows : List (List Opt)} {i : ℕ} : ∀ js : List ℕ, (∀ j ∈ js, j ≤ w.length) →
    (rowM m w rows i js).steps ≤ js.length * (5 + 16 * w.length) := by
  intro js
  induction js with
  | nil => intro _; simp [rowM]
  | cons j js ih =>
    intro h
    have h1 := cellM_steps (m := m) (rows := rows) (i := i) (h j (by simp))
    have h2 := ih fun j hj => h j (by simp [hj])
    simp only [rowM, steps_bind, steps_tick, steps_pure, List.length_cons, Nat.add_mul, Nat.one_mul]
    rw [Nat.mul_add] at h2
    nlinarith

theorem tabM_steps : ∀ s, (tabM m w s).steps ≤ s * (1 + (w.length + 1) * (5 + 16 * w.length)) := by
  intro s
  induction s with
  | zero => simp [tabM]
  | succ s ih =>
    have h1 := rowM_steps (m := m) (w := w) (rows := (tabM m w s).val) (i := w.length - s)
      (List.range (w.length + 1)) (by intro j hj; simp at hj; omega)
    simp only [List.length_range] at h1
    simp only [tabM, steps_bind, steps_tick, steps_pure, Nat.add_mul, Nat.one_mul] at ih ⊢
    nlinarith

theorem dpM_steps : (dpM m w).steps ≤ 24 * (w.length + 1) ^ 3 := by
  have h := tabM_steps (m := m) (w := w) (w.length + 1)
  simp only [dpM, steps_bind, steps_tick, steps_pure]
  generalize w.length = n at h ⊢
  nlinarith [Nat.zero_le n, Nat.zero_le (n ^ 2), Nat.zero_le (n ^ 3)]

end dp

/-! ### The verifiers -/

/-- A test of the composition constraint with a linear number of steps. -/
structure Test (ok : List Nucleotide → Prop) where
  run : List Nucleotide → Tick Bool
  correct : ∀ w, (run w).val = true ↔ ok w
  steps : ∀ w, (run w).steps ≤ 20 * (w.length + 1)

/-- The verifier. -/
def verify (v : Variant) (T : Test v.ok) (w : List Nucleotide) (t : List Br) : Tick Bool := do
  let b ← T.run w
  let s ← scoreM v.model w t [] 0 0
  let V ← dpM v.model w
  tick 4
  pure (b && decide (s = some V.1) && decide (V.2 = 1))

theorem verify_iff (v : Variant) (T : Test v.ok) (w : List Nucleotide) (t : List Br) :
    (verify v T w t).val = true ↔ v.ok w ∧ DesL v.model w t := by
  simp only [verify, val_bind, val_pure, Bool.and_eq_true, decide_eq_true_eq, T.correct, scoreM_iff]
  obtain ⟨_, a2, _, a4⟩ := dpM_rep (m := v.model) (w := w)
  constructor
  · rintro ⟨⟨h1, h2⟩, h3⟩
    refine ⟨h1, _, h2, fun s l hs hne => ?_⟩
    have := a2 s l hs
    rcases Nat.lt_or_ge l (dpM v.model w).val.1 with h | h
    · exact h
    · obtain rfl : l = (dpM v.model w).val.1 := by omega
      exact absurd (a4.1 h3 _ _ hs h2) hne
  · rintro ⟨h1, k, h2, h3⟩
    obtain ⟨⟨s, hs⟩, _⟩ := dpM_rep (m := v.model) (w := w)
    have hk := a2 _ _ h2
    have e : s = t := by
      by_contra hne
      have := h3 s _ hs hne
      omega
    subst e
    obtain rfl := h2.score_unique hs
    refine ⟨⟨h1, h2⟩, a4.2 fun s₁ s₂ b1 b2 => ?_⟩
    have key : ∀ s', Fold v.model w s' (dpM v.model w).val.1 → s' = s := by
      intro s' h
      by_contra hne
      exact absurd (h3 _ _ h hne) (lt_irrefl _)
    rw [key _ b1, key _ b2]

theorem verify_steps (v : Variant) (T : Test v.ok) (w : List Nucleotide) (t : List Br) :
    (verify v T w t).steps ≤ 100 * (w.length + 1) ^ 3 := by
  have h1 := T.steps w
  have h2 := scoreM_steps (m := v.model) w t [] 0 0
  have h3 := dpM_steps (m := v.model) (w := w)
  simp only [verify, steps_bind, steps_tick, steps_pure]
  generalize w.length = n at *
  nlinarith [Nat.zero_le n, Nat.zero_le (n ^ 2), Nat.zero_le (n ^ 3)]

/-- No constraint. -/
def freeTest (m : Model) : Test (free m).ok :=
  ⟨fun _ => pure true, fun _ => by simp [free], fun _ => by simp⟩

/-- Number of `C` and `G`, counted. -/
def gcM : List Nucleotide → ℕ → Tick ℕ
  | [], acc => pure acc
  | x :: w, acc => do tick 3; gcM w (if x = .C ∨ x = .G then acc + 1 else acc)

/-- No four consecutive equal letters, counted. -/
def runM : List Nucleotide → Tick Bool
  | x :: y :: z :: u :: w => do
    tick 7
    let b ← runM (y :: z :: u :: w)
    pure (!(decide (x = y) && decide (y = z) && decide (z = u)) && b)
  | _ => pure true

theorem gcM_val : ∀ (w : List Nucleotide) (acc : ℕ), (gcM w acc).val = acc + gc w
  | [], acc => by simp [gcM, gc]
  | x :: w, acc => by
    simp only [gcM, val_bind, gcM_val w]
    cases x <;> simp [gc, List.countP_cons] <;> omega

theorem gcM_steps : ∀ (w : List Nucleotide) (acc : ℕ), (gcM w acc).steps = 3 * w.length
  | [], acc => rfl
  | x :: w, acc => by simp only [gcM, steps_bind, steps_tick, gcM_steps w, List.length_cons]; omega

theorem runM_val : ∀ w : List Nucleotide, (runM w).val = true ↔ RunLe3 w
  | x :: y :: z :: u :: w => by
    simp only [runM, val_bind, val_pure, Bool.and_eq_true, runM_val (y :: z :: u :: w)]
    constructor
    · rintro ⟨h1, h2⟩ p q a h
      rcases p with _ | ⟨b, p⟩
      · simp only [List.nil_append, List.cons.injEq] at h
        obtain ⟨rfl, rfl, rfl, rfl, _⟩ := h
        simp at h1
      · injection h with _ h
        exact h2 p q a h
    · intro h
      refine ⟨?_, fun p q a h' => h (x :: p) q a (by rw [h']; rfl)⟩
      by_contra hc
      simp only [Bool.not_eq_true', Bool.not_eq_false, Bool.and_eq_true, decide_eq_true_eq] at hc
      obtain ⟨⟨rfl, rfl⟩, rfl⟩ := hc
      exact h [] w x rfl
  | [] => by simp [runM, RunLe3]
  | [x] => by
    simp only [runM, val_pure, true_iff]
    intro p q a h; have := congrArg List.length h; simp at this; omega
  | [x, y] => by
    simp only [runM, val_pure, true_iff]
    intro p q a h; have := congrArg List.length h; simp at this; omega
  | [x, y, z] => by
    simp only [runM, val_pure, true_iff]
    intro p q a h; have := congrArg List.length h; simp at this; omega

theorem runM_steps : ∀ w : List Nucleotide, (runM w).steps ≤ 7 * w.length
  | x :: y :: z :: u :: w => by
    have := runM_steps (y :: z :: u :: w)
    simp only [runM, steps_bind, steps_tick, steps_pure, List.length_cons] at *
    omega
  | [] => by simp [runM]
  | [x] => by simp [runM]
  | [x, y] => by simp [runM]
  | [x, y, z] => by simp [runM]

/-- The test of the balanced model. -/
def balancedTest : Test balancedWC.ok where
  run w := do
    let g ← gcM w 0
    let r ← runM w
    tick (w.length + 8)
    pure (decide (2 * w.length ≤ 5 * g) && decide (5 * g ≤ 3 * w.length) && r)
  correct w := by
    simp only [val_bind, val_pure, gcM_val, Nat.zero_add, Bool.and_eq_true, decide_eq_true_eq, runM_val,
      balancedWC, Balanced, and_assoc]
  steps w := by
    have := runM_steps w
    simp only [steps_bind, steps_tick, steps_pure, gcM_steps]
    omega

/-- **Membership in NP.**  A string is a yes-instance exactly when some word of the same length
passes the verifier, and the verifier makes at most `100 (n + 1) ^ 3` steps. -/
theorem in_NP (v : Variant) (T : Test v.ok) (t : List Br) :
    (Yes v t ↔ ∃ w : List Nucleotide, w.length = t.length ∧ (verify v T w t).val = true) ∧
    ∀ w : List Nucleotide, w.length = t.length →
      (verify v T w t).steps ≤ 100 * (t.length + 1) ^ 3 := by
  refine ⟨?_, fun w hw => hw ▸ verify_steps v T w t⟩
  rw [yes_iff]
  constructor
  · rintro ⟨w, h⟩
    obtain ⟨_, _, hf, _⟩ := id h
    exact ⟨w, hf.length_eq, (verify_iff v T w t).2 h⟩
  · rintro ⟨w, _, h⟩
    exact ⟨w, (verify_iff v T w t).1 h⟩

end RNAComplexity
