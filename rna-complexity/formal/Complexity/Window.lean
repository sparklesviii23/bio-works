import Complexity.Full

/-!
# Local windows

`Rel m w t` is a weak form of "`w` designs `t`": the span condition is imposed
on the competitors only.  It is inherited by pieces: one may delete a balanced
piece of the target together with its letters, or keep only such a piece.

A window is a finite word in which some sites are spacers.  A spacer stands for
at least `θ` unpaired sites with arbitrary letters.  Rivals of a window are
checked by evaluation, and lift to the target.
-/

set_option autoImplicit false

namespace RNAComplexity

open RNA

/-- The model without the span condition. -/
def Model.noSpan (m : Model) : Model := ⟨m.wt, 0⟩

def Rel (m : Model) (w : List Nucleotide) (t : List Br) : Prop :=
  ∃ k, Fold m.noSpan w t k ∧ ∀ s l, Fold m w s l → s ≠ t → l < k

variable {m : Model}

theorem Fold.relax {w : List Nucleotide} {s : List Br} {k : ℕ} (h : Fold m w s k) :
    Fold m.noSpan w s k := by
  induction h with
  | nil => exact .nil
  | dot x _ ih => exact .dot x ih
  | pair x y hw _ _ _ ih1 ih2 => exact .pair x y hw (Nat.zero_le _) ih1 ih2

theorem DesL.rel {w : List Nucleotide} {t : List Br} (h : DesL m w t) : Rel m w t := by
  obtain ⟨k, h1, h2⟩ := h
  exact ⟨k, h1.relax, h2⟩

theorem Fold.append {u v : List Nucleotide} {s t : List Br} {k l : ℕ} (h : Fold m u s k)
    (h' : Fold m v t l) : Fold m (u ++ v) (s ++ t) (k + l) := by
  induction h with
  | nil => simpa using h'
  | dot x _ ih => exact .dot x ih
  | pair x y hw hθ hu _ _ ih2 =>
    have := Fold.pair x y hw hθ hu ih2
    simpa [Nat.add_assoc] using this

theorem Fold.dots (w : List Nucleotide) : Fold m w (List.replicate w.length .dot) 0 := by
  induction w with
  | nil => exact .nil
  | cons x w ih => exact .dot x ih

/-- Insertion of a fold at any place. -/
theorem Fold.insert {u : List Nucleotide} {t : List Br} {ku : ℕ} (hu : Fold m u t ku) :
    ∀ {w s k}, Fold m w s k → ∀ {a b sa sb}, w = a ++ b → s = sa ++ sb → a.length = sa.length →
      Fold m (a ++ (u ++ b)) (sa ++ (t ++ sb)) (k + ku) := by
  intro w s k h
  induction h with
  | nil =>
    intro a b sa sb hw hs _
    simp only [List.nil_eq, List.append_eq_nil_iff] at hw hs
    obtain ⟨rfl, rfl⟩ := hw
    obtain ⟨rfl, rfl⟩ := hs
    simpa using hu
  | @dot x w s k h ih =>
    intro a b sa sb hw hs hl
    rcases a with _ | ⟨x', a⟩
    · rcases sa with _ | ⟨y, sa⟩
      · simp only [List.nil_append] at hw hs ⊢
        rw [← hw, ← hs, Nat.add_comm]
        exact hu.append (.dot x h)
      · simp at hl
    · rcases sa with _ | ⟨y, sa⟩
      · simp at hl
      · injection hw with h1 h2
        injection hs with h3 h4
        subst h1; subst h3
        exact .dot _ (ih h2 h4 (by simpa using hl))
  | @pair x y u' v s' t' k l hxy hθ h1 h2 ih1 ih2 =>
    intro a b sa sb hw hs hl
    rcases a with _ | ⟨x', a⟩
    · rcases sa with _ | ⟨_, sa⟩
      · simp only [List.nil_append] at hw hs ⊢
        rw [← hw, ← hs, Nat.add_comm]
        exact hu.append (.pair x y hxy hθ h1 h2)
      · simp at hl
    · rcases sa with _ | ⟨z, sa⟩
      · simp at hl
      · injection hw with e1 e2
        injection hs with e3 e4
        subst e1; subst e3
        have hlen := h1.length_eq
        simp only [List.length_cons, Nat.add_right_cancel_iff] at hl
        by_cases hc : a.length ≤ u'.length
        · obtain ⟨c', rfl⟩ : ∃ c', u' = a ++ c' := by
            rcases List.append_eq_append_iff.1 e2 with ⟨a', rfl, _⟩ | ⟨c', rfl, _⟩
            · simp at hc; subst hc; exact ⟨[], by simp⟩
            · exact ⟨c', rfl⟩
          obtain ⟨d', rfl⟩ : ∃ d', s' = sa ++ d' := by
            rcases List.append_eq_append_iff.1 e4 with ⟨a', rfl, _⟩ | ⟨c', rfl, _⟩
            · simp at hl hlen
              obtain rfl : a' = [] := List.length_eq_zero_iff.1 (by omega)
              exact ⟨[], by simp⟩
            · exact ⟨c', rfl⟩
          rw [List.append_assoc] at e2 e4
          obtain rfl := List.append_cancel_left e2
          obtain rfl := List.append_cancel_left e4
          have := Fold.pair x y hxy (by simp at hθ ⊢; omega) (ih1 rfl rfl hl) h2
          convert this using 1
          · simp
          · simp
          · omega
        · obtain ⟨p, a', rfl, hv⟩ : ∃ p a', a = u' ++ p :: a' ∧ y :: v = p :: a' ++ b := by
            rcases List.append_eq_append_iff.1 e2 with ⟨a', rfl, h⟩ | ⟨c', rfl, _⟩
            · rcases a' with _ | ⟨p, a'⟩
              · simp at hc
              · exact ⟨p, a', rfl, h⟩
            · simp at hc
          obtain ⟨q, sa', rfl, ht⟩ : ∃ q sa', sa = s' ++ q :: sa' ∧ Br.cl :: t' = q :: sa' ++ sb := by
            rcases List.append_eq_append_iff.1 e4 with ⟨a', rfl, h⟩ | ⟨c', rfl, _⟩
            · rcases a' with _ | ⟨p, a'⟩
              · simp at hl; omega
              · exact ⟨p, a', rfl, h⟩
            · simp at hl hlen; omega
          injection hv with f1 f2
          injection ht with f3 f4
          subst f1; subst f3
          have := Fold.pair x y hxy hθ h1 (ih2 f2 f4 (by simp at hl; omega))
          convert this using 1
          · simp
          · simp
          · omega

theorem Rel.delete {a u b : List Nucleotide} {ta tu tb : List Br} {ku : ℕ}
    (h : Rel m (a ++ (u ++ b)) (ta ++ (tu ++ tb))) (hl : a.length = ta.length)
    (hu : Fold m u tu ku) (hab : ∃ k, Fold m.noSpan (a ++ b) (ta ++ tb) k) :
    Rel m (a ++ b) (ta ++ tb) := by
  obtain ⟨k, h1, h2⟩ := h
  obtain ⟨k', hk'⟩ := hab
  have e := (hu.relax.insert hk' rfl rfl hl).score_unique h1
  refine ⟨k', hk', fun s l hs hne => ?_⟩
  have hlen := hs.length_eq
  obtain ⟨sa, sb, rfl, h3⟩ : ∃ sa sb, s = sa ++ sb ∧ a.length = sa.length := by
    refine ⟨s.take a.length, s.drop a.length, (List.take_append_drop _ _).symm, ?_⟩
    simp at hlen ⊢; omega
  have := h2 _ _ (hu.insert hs rfl rfl h3) (by
    intro he
    apply hne
    obtain ⟨e1, e2⟩ := List.append_inj he (h3.symm.trans hl)
    rw [e1, List.append_cancel_left e2])
  omega

theorem Rel.inside {a u b : List Nucleotide} {ta tu tb : List Br} {kab : ℕ}
    (h : Rel m (a ++ (u ++ b)) (ta ++ (tu ++ tb))) (hl : a.length = ta.length)
    (hab : Fold m (a ++ b) (ta ++ tb) kab) (hu : ∃ k, Fold m.noSpan u tu k) :
    Rel m u tu := by
  obtain ⟨k, h1, h2⟩ := h
  obtain ⟨k', hk'⟩ := hu
  have e := (hk'.insert hab.relax rfl rfl hl).score_unique h1
  refine ⟨k', hk', fun s l hs hne => ?_⟩
  have := h2 _ _ (hs.insert hab rfl rfl hl) (by
    intro he
    apply hne
    have := List.append_cancel_left he
    exact List.append_cancel_right this)
  omega

/-! ### Evaluation of rivals -/

/-- Shapes of structures. -/
inductive RT
  | nil
  | dot (r : RT)
  | node (c r : RT)

namespace RT

def str : RT → List Br
  | nil => []
  | dot r => .dot :: r.str
  | node c r => .op :: (c.str ++ .cl :: r.str)

end RT

/-- Parse of a reversed dot-bracket string written with `0 = (`, `1 = )`, `2 = .`.
The result is only used as a candidate rival. -/
def parse : List ℕ → List RT → RT → RT
  | [], _, acc => acc
  | 1 :: s, st, acc => parse s (acc :: st) .nil
  | 0 :: s, r :: st, acc => parse s st (.node acc r)
  | _ :: s, st, acc => parse s st (.dot acc)

/-- Symbols of a window: a letter, a gap of at least `θ` unpaired sites with
unknown letters, or a folded block that stays folded in all competitors. -/
inductive Sym
  | lt (x : Nucleotide)
  | gap
  | blk

/-- Evaluation of a shape on a window.  The result is the score, the number of
gaps, and the remaining window. -/
def ev (wt : Nucleotide → Nucleotide → ℕ) (need : Bool) : RT → List Sym →
    Option (ℕ × ℕ × List Sym)
  | .nil, w => some (0, 0, w)
  | .dot r, .lt _ :: w => ev wt need r w
  | .dot r, .blk :: w => ev wt need r w
  | .dot r, .gap :: w => match ev wt need r w with
    | some (k, z, w') => some (k, z + 1, w')
    | none => none
  | .node c r, .lt x :: w => match ev wt need c w with
    | some (k₁, z₁, .lt y :: w₁) =>
      if wt x y = 0 then none else if need && z₁ == 0 then none else
      match ev wt need r w₁ with
      | some (k₂, z₂, w₂) => some (wt x y + k₁ + k₂, z₁ + z₂, w₂)
      | none => none
    | _ => none
  | _, _ => none

/-- A segment: its letters and its string in the target. -/
abbrev Seg := List Nucleotide × List Br

/-- Expansion of a window; `b` is the total score of the blocks. -/
inductive Ex (m : Model) : List Sym → List Seg → ℕ → Prop
  | nil : Ex m [] [] 0
  | lt (x : Nucleotide) {w e b} : Ex m w e b → Ex m (.lt x :: w) (([x], [.dot]) :: e) b
  | gap (v : List Nucleotide) {w e b} : m.θ ≤ v.length → Ex m w e b →
      Ex m (.gap :: w) ((v, List.replicate v.length .dot) :: e) b
  | blk {v t k w e b} : Fold m v t k → Ex m w e b → Ex m (.blk :: w) ((v, t) :: e) (k + b)

/-- The letters of a list of segments. -/
def ws : List Seg → List Nucleotide
  | [] => []
  | g :: e => g.1 ++ ws e

theorem ws_append (e f : List Seg) : ws (e ++ f) = ws e ++ ws f := by
  induction e with
  | nil => rfl
  | cons g e ih => simp [ws, ih]

/-- Expansion of a string along a list of segments. -/
def xs : List Br → List Seg → List Br
  | .dot :: s, g :: e => g.2 ++ xs s e
  | b :: s, _ :: e => b :: xs s e
  | _, _ => []

theorem xs_append : ∀ (s : List Br) (e : List Seg) (t : List Br)
    (f : List Seg), s.length = e.length → xs (s ++ t) (e ++ f) = xs s e ++ xs t f
  | [], [], t, f, _ => by simp [xs]
  | b :: s, v :: e, t, f, h => by
    have ih := xs_append s e t f (by simpa using h)
    cases b <;> simp [xs, ih]
  | [], _ :: _, _, _, h => by simp at h
  | _ :: _, [], _, _, h => by simp at h

/-- The string pairs letters only. -/
inductive Fit : List Sym → List Br → Prop
  | nil : Fit [] []
  | lt (x : Nucleotide) (b : Br) {w s} : Fit w s → Fit (.lt x :: w) (b :: s)
  | gap {w s} : Fit w s → Fit (.gap :: w) (.dot :: s)
  | blk {w s} : Fit w s → Fit (.blk :: w) (.dot :: s)

theorem Fit.append {w v : List Sym} {s t : List Br} (h : Fit w s) (h' : Fit v t) :
    Fit (w ++ v) (s ++ t) := by
  induction h with
  | nil => exact h'
  | lt x b _ ih => exact .lt x b ih
  | gap _ ih => exact .gap ih
  | blk _ ih => exact .blk ih

theorem ev_sound {need : Bool} (hn : need = false → m.θ = 0) :
    ∀ (r : RT) (w : List Sym) (e : List Seg) (b : ℕ), Ex m w e b →
    ∀ k z w', ev m.wt need r w = some (k, z, w') →
    ∃ w₁ e₁ e₂ b₁ b₂, w = w₁ ++ w' ∧ e = e₁ ++ e₂ ∧ b = b₁ + b₂ ∧ Ex m w₁ e₁ b₁ ∧ Ex m w' e₂ b₂ ∧
      Fit w₁ r.str ∧ r.str.length = e₁.length ∧
      Fold m (ws e₁) (xs r.str e₁) (k + b₁) ∧ z * m.θ ≤ (ws e₁).length := by
  intro r
  induction r with
  | nil =>
    intro w e b he k z w' h
    simp only [ev, Option.some.injEq, Prod.mk.injEq] at h
    obtain ⟨rfl, rfl, rfl⟩ := h
    exact ⟨[], [], e, 0, b, rfl, rfl, by simp, .nil, he, .nil, rfl, .nil, by simp⟩
  | dot r ih =>
    intro w e b he k z w' h
    cases he with
    | nil => simp [ev] at h
    | lt x he =>
      simp only [ev] at h
      obtain ⟨w₁, e₁, e₂, b₁, b₂, rfl, rfl, rfl, h0, h1, hf, h2, h3, h4⟩ := ih _ _ _ he k z w' h
      refine ⟨.lt x :: w₁, _ :: e₁, e₂, b₁, b₂, rfl, rfl, rfl, .lt x h0, h1, .lt x .dot hf,
        by simp [RT.str, h2], ?_, ?_⟩
      · simpa [RT.str, xs, ws] using Fold.dot x h3
      · simp only [ws, List.length_append]; omega
    | gap v hv he =>
      simp only [ev] at h
      split at h
      · rename_i k' z' w'' heq
        simp only [Option.some.injEq, Prod.mk.injEq] at h
        obtain ⟨rfl, rfl, rfl⟩ := h
        obtain ⟨w₁, e₁, e₂, b₁, b₂, rfl, rfl, rfl, h0, h1, hf, h2, h3, h4⟩ := ih _ _ _ he _ _ _ heq
        refine ⟨.gap :: w₁, _ :: e₁, e₂, b₁, b₂, rfl, rfl, rfl, .gap v hv h0, h1, .gap hf,
          by simp [RT.str, h2], ?_, ?_⟩
        · have := (Fold.dots (m := m) v).append h3
          simpa [RT.str, xs, ws] using this
        · simp only [ws, List.length_append]
          rw [Nat.add_mul, Nat.one_mul]; omega
      · simp at h
    | @blk v t kb w e b hv he =>
      simp only [ev] at h
      obtain ⟨w₁, e₁, e₂, b₁, b₂, rfl, rfl, rfl, h0, h1, hf, h2, h3, h4⟩ := ih _ _ _ he k z w' h
      refine ⟨.blk :: w₁, _ :: e₁, e₂, kb + b₁, b₂, rfl, rfl, by omega, .blk hv h0, h1, .blk hf,
        by simp [RT.str, h2], ?_, ?_⟩
      · have := hv.append h3
        rw [show k + (kb + b₁) = kb + (k + b₁) by omega]
        simpa [RT.str, xs, ws] using this
      · simp only [ws, List.length_append]; omega
  | node c r ih1 ih2 =>
    intro w e b he k z w' h
    cases he with
    | nil => simp [ev] at h
    | gap v hv he => simp [ev] at h
    | blk hv he => simp [ev] at h
    | @lt x w e b he =>
      simp only [ev] at h
      split at h
      · rename_i k₁ z₁ y w₁ heq
        split at h
        · simp at h
        · rename_i hwt
          split at h
          · simp at h
          · rename_i hz
            split at h
            · rename_i k₂ z₂ w₂ heq2
              simp only [Option.some.injEq, Prod.mk.injEq] at h
              obtain ⟨rfl, rfl, rfl⟩ := h
              obtain ⟨v₁, e₁, e₂, b₁, b₂, rfl, rfl, rfl, h0, h1, hf, h2, h3, h4⟩ :=
                ih1 _ _ _ he _ _ _ heq
              cases h1 with
              | @lt _ _ e₂ _ h1 =>
              obtain ⟨v₂, e₃, e₄, b₃, b₄, rfl, rfl, rfl, h5, h5', hf', h6, h7, h8⟩ :=
                ih2 _ _ _ h1 _ _ _ heq2
              have hjoin : ∀ {a : List Sym} {f : List Seg} {p : ℕ}, Ex m a f p →
                  ∀ {a' f' p'}, Ex m a' f' p' → Ex m (a ++ a') (f ++ f') (p + p') := by
                intro a f p ha
                induction ha with
                | nil => intro a' f' p' h; simpa using h
                | lt x _ ih => intro a' f' p' h; exact .lt x (ih h)
                | gap v hv _ ih => intro a' f' p' h; exact .gap v hv (ih h)
                | blk hv _ ih =>
                  intro a' f' p' h
                  rw [Nat.add_assoc]; exact .blk hv (ih h)
              refine ⟨.lt x :: (v₁ ++ .lt y :: v₂), ([x], [.dot]) :: (e₁ ++ ([y], [.dot]) :: e₃), e₄,
                b₁ + b₃, b₄, by simp, by simp, by omega, .lt x (hjoin h0 (.lt y h5)), h5',
                .lt x .op (hf.append (.lt y .cl hf')), ?_, ?_, ?_⟩
              · simp [RT.str, h2, h6]
              · have hθ : m.θ ≤ (ws e₁).length := by
                  cases need
                  · rw [hn rfl]; omega
                  · simp only [Bool.true_and, beq_iff_eq] at hz
                    have : 1 * m.θ ≤ z₁ * m.θ := Nat.mul_le_mul_right _ (by omega)
                    omega
                have := Fold.pair x y (Nat.pos_of_ne_zero hwt) hθ h3 h7
                rw [show m.wt x y + k₁ + k₂ + (b₁ + b₃) = m.wt x y + (k₁ + b₁) + (k₂ + b₃) by omega]
                simpa [RT.str, xs, ws, ws_append, xs_append _ _ _ _ h2] using this
              · simp only [ws, ws_append, List.length_append]
                rw [Nat.add_mul]; omega
            · simp at h
      · simp at h

/-- Strings with the same expansion agree. -/
theorem xs_inj : ∀ {w : List Sym} {s t : List Br} {e : List Seg} {b : ℕ}, Ex m w e b →
    Fit w s → Fit w t → xs s e = xs t e → s = t := by
  intro w s t e b he
  induction he generalizing s t with
  | nil => intro h1 h2 _; cases h1; cases h2; rfl
  | lt x _ ih =>
    intro h1 h2 h
    cases h1 with
    | lt _ b h1 =>
    cases h2 with
    | lt _ c h2 =>
    have ih := ih h1 h2
    cases b <;> cases c <;> simp [xs] at h <;> simp [ih h]
  | gap v _ _ ih =>
    intro h1 h2 h
    cases h1 with
    | gap h1 =>
    cases h2 with
    | gap h2 =>
    simp only [xs, List.append_cancel_left_eq] at h
    rw [ih h1 h2 h]
  | blk _ _ ih =>
    intro h1 h2 h
    cases h1 with
    | blk h1 =>
    cases h2 with
    | blk h2 =>
    simp only [xs, List.append_cancel_left_eq] at h
    rw [ih h1 h2 h]

theorem Ex.relax {w : List Sym} {e : List Seg} {b : ℕ} (h : Ex m w e b) : Ex m.noSpan w e b := by
  induction h with
  | nil => exact .nil
  | lt x _ ih => exact .lt x ih
  | gap v _ _ ih => exact .gap v (Nat.zero_le _) ih
  | blk hv _ ih => exact .blk hv.relax ih

theorem Ex.score_unique {w : List Sym} {e : List Seg} {b b' : ℕ} (h : Ex m w e b)
    (h' : Ex m w e b') : b = b' := by
  induction h generalizing b' with
  | nil => cases h'; rfl
  | lt x _ ih => cases h' with | lt _ h' => exact ih h'
  | gap v _ _ ih => cases h' with | gap _ _ h' => exact ih h'
  | blk hv _ ih => cases h' with | blk hv' h' => rw [hv.score_unique hv', ih h']

/-- The target and all rivals are tested on the window. -/
def okW (wt : Nucleotide → Nucleotide → ℕ) (need : Bool) (T : RT) (R : List RT)
    (w : List Sym) : Bool :=
  match ev wt false T w with
  | some (k, _, []) => R.all fun r =>
      match ev wt need r w with
      | some (l, _, []) => decide (l < k) || decide (r.str = T.str)
      | _ => true
  | _ => true

/-- A design passes every window test. -/
theorem Rel.okW {need : Bool} (hn : need = false → m.θ = 0) {T : RT}
    (R : List RT) {w : List Sym} {e : List Seg} {b : ℕ} (he : Ex m w e b)
    (h : Rel m (ws e) (xs T.str e)) : okW m.wt need T R w = true := by
  unfold RNAComplexity.okW
  split
  · rename_i k z heq
    rw [List.all_eq_true]
    intro r _
    split
    · rename_i l z' heq'
      by_contra hc
      simp only [Bool.or_eq_true, decide_eq_true_eq, not_or, not_lt] at hc
      obtain ⟨w₁, e₁, e₂, b₁, b₂, h0, rfl, rfl, h1, h1', hf, h2, h3, _⟩ := ev_sound hn r w e b he _ _ _ heq'
      cases h1'
      simp only [List.append_nil, Nat.add_zero] at h he h0
      subst h0
      obtain ⟨w₂, e₃, e₄, b₃, b₄, h4', h4, h4'', h5, h5', hf', h6, h7, _⟩ :=
        ev_sound (m := m.noSpan) (need := false) (fun _ => rfl) T w e₁ b₁ he.relax _ _ _ heq
      cases h5'
      simp only [List.append_nil, Nat.add_zero] at h4 h4' h4''
      subst h4; subst h4'; subst h4''
      obtain ⟨k', a1, a2⟩ := h
      obtain rfl := a1.score_unique h7
      have := a2 _ _ h3 (fun hx => hc.2 (xs_inj he hf hf' hx))
      omega
    · rfl
  · rfl

end RNAComplexity
