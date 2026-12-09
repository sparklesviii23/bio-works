import Complexity.Fold
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith

/-!
# Saturated folds

If every unpaired letter of a word-structure pair is `A` and every pair is a
Watson--Crick pair, then the structure has maximum score, because every legal
pair uses a letter `G` or `U`.  Ties are exactly the other folds of this kind.
This holds in the Watson--Crick model and in both wobble models.
-/

set_option autoImplicit false

namespace RNAComplexity

open RNA

/-- Watson--Crick folds whose unpaired letters are all `A`. -/
inductive Full (θ : ℕ) : List Nucleotide → List Br → Prop
  | nil : Full θ [] []
  | dot {w s} : Full θ w s → Full θ (.A :: w) (.dot :: s)
  | pair (x : Nucleotide) {u v s t} : θ ≤ u.length → Full θ u s → Full θ v t →
      Full θ (x :: (u ++ x.comp :: v)) (.op :: (s ++ .cl :: t))

/-- The properties of the pairing weights that the proofs use. -/
structure Adm (m : Model) (ω : ℕ) : Prop where
  pos : 0 < ω
  wc : ∀ x, m.wt x x.comp = ω
  le : ∀ x y, m.wt x y ≤ ω
  gu : ∀ x y, 0 < m.wt x y → y = x.comp ∨ IsGU x y

theorem adm_wc (θ : ℕ) : Adm (wc θ) 1 :=
  ⟨by decide, by intro x; cases x <;> rfl,
    by intro x y; show wcWt x y ≤ 1; cases x <;> cases y <;> decide,
    by intro x y; show 0 < wcWt x y → _; cases x <;> cases y <;> decide⟩

theorem adm_unit : Adm unitGU 1 :=
  ⟨by decide, by intro x; cases x <;> rfl, by intro x y; cases x <;> cases y <;> decide,
    by intro x y; cases x <;> cases y <;> decide⟩

theorem adm_weighted : Adm weightedGU 2 :=
  ⟨by decide, by intro x; cases x <;> rfl, by intro x y; cases x <;> cases y <;> decide,
    by intro x y; cases x <;> cases y <;> decide⟩

/-- Indicator of the letters `G` and `U`. -/
def hv : Nucleotide → ℕ
  | .G => 1
  | .U => 1
  | _ => 0

/-- Number of letters `G` and `U`. -/
def heavy : List Nucleotide → ℕ
  | [] => 0
  | x :: w => hv x + heavy w

@[simp] theorem heavy_append (u v : List Nucleotide) : heavy (u ++ v) = heavy u + heavy v := by
  induction u with
  | nil => simp [heavy]
  | cons x u ih => simp [heavy, ih, Nat.add_assoc]

/-- Excess of `C` over `G`. -/
def net : List Nucleotide → ℤ
  | [] => 0
  | .C :: w => net w + 1
  | .G :: w => net w - 1
  | _ :: w => net w

@[simp] theorem net_append (u v : List Nucleotide) : net (u ++ v) = net u + net v := by
  induction u with
  | nil => simp [net]
  | cons x u ih => cases x <;> simp [net, ih] <;> ring

namespace Full

variable {θ : ℕ}

theorem length_eq {w : List Nucleotide} {s : List Br} (h : Full θ w s) : w.length = s.length := by
  induction h with
  | nil => rfl
  | dot _ ih => simp [ih]
  | pair x _ _ _ ih1 ih2 => simp [ih1, ih2]

theorem net_eq {w : List Nucleotide} {s : List Br} (h : Full θ w s) : net w = 0 := by
  induction h with
  | nil => rfl
  | dot _ ih => simpa [net] using ih
  | pair x _ _ _ ih1 ih2 => cases x <;> simp [net, ih1, ih2]

theorem append {u v : List Nucleotide} {s t : List Br} (h : Full θ u s) (h' : Full θ v t) :
    Full θ (u ++ v) (s ++ t) := by
  induction h with
  | nil => simpa using h'
  | dot _ ih => exact .dot ih
  | pair x hθ hu _ _ ih2 =>
    have := Full.pair x hθ hu ih2
    simpa using this

theorem dots (k : ℕ) : Full θ (List.replicate k .A) (List.replicate k .dot) := by
  induction k with
  | zero => exact .nil
  | succ k ih => exact .dot ih

/-- A pair around a fold. -/
theorem wrap (x : Nucleotide) {u : List Nucleotide} {s : List Br} (hθ : θ ≤ u.length)
    (h : Full θ u s) : Full θ (x :: (u ++ [x.comp])) (.op :: (s ++ [.cl])) :=
  .pair x hθ h .nil

/-- Insertion of a balanced piece at any place. -/
theorem insert {u : List Nucleotide} {t : List Br} (hu : Full θ u t) :
    ∀ {w s}, Full θ w s → ∀ {a b sa sb}, w = a ++ b → s = sa ++ sb → a.length = sa.length →
      Full θ (a ++ (u ++ b)) (sa ++ (t ++ sb)) := by
  intro w s h
  induction h with
  | nil =>
    intro a b sa sb hw hs _
    simp only [List.nil_eq, List.append_eq_nil_iff] at hw hs
    obtain ⟨rfl, rfl⟩ := hw
    obtain ⟨rfl, rfl⟩ := hs
    simpa using hu
  | @dot w s h ih =>
    intro a b sa sb hw hs hl
    rcases a with _ | ⟨x, a⟩
    · rcases sa with _ | ⟨y, sa⟩
      · simp only [List.nil_append] at hw hs ⊢
        rw [← hw, ← hs]
        exact hu.append (.dot h)
      · simp at hl
    · rcases sa with _ | ⟨y, sa⟩
      · simp at hl
      · injection hw with h1 h2
        injection hs with h3 h4
        subst h1; subst h3
        exact .dot (ih h2 h4 (by simpa using hl))
  | @pair x u' v s' t' hθ h1 h2 ih1 ih2 =>
    intro a b sa sb hw hs hl
    rcases a with _ | ⟨y, a⟩
    · rcases sa with _ | ⟨y, sa⟩
      · simp only [List.nil_append] at hw hs ⊢
        rw [← hw, ← hs]
        exact hu.append (.pair x hθ h1 h2)
      · simp at hl
    · rcases sa with _ | ⟨z, sa⟩
      · simp at hl
      · injection hw with e1 e2
        injection hs with e3 e4
        subst e1; subst e3
        have hlen := h1.length_eq
        simp only [List.length_cons, Nat.add_right_cancel_iff] at hl
        rcases List.append_eq_append_iff.1 e2 with ⟨a', rfl, hb⟩ | ⟨c', rfl, rfl⟩
        · rcases List.append_eq_append_iff.1 e4 with ⟨sa', rfl, hsb⟩ | ⟨d', rfl, rfl⟩
          · rcases a' with _ | ⟨p, a'⟩
            · rcases sa' with _ | ⟨q, sa'⟩
              · simp only [List.nil_append] at hb hsb
                have := ih1 (a := u') (b := []) (sa := s') (sb := []) (by simp) (by simp) hlen
                subst hb; subst hsb
                have := Full.pair x (θ := θ) (by simp; omega) this h2
                simpa using this
              · simp at hl; omega
            · rcases sa' with _ | ⟨q, sa'⟩
              · simp at hl; omega
              · injection hb with f1 f2
                injection hsb with f3 f4
                subst f1; subst f3
                have := ih2 f2 f4 (by simp at hl; omega)
                have := Full.pair x hθ h1 this
                simpa using this
          · simp at hl hlen
            obtain rfl : a' = [] := List.length_eq_zero_iff.1 (by omega)
            obtain rfl : d' = [] := List.length_eq_zero_iff.1 (by simp at hl; omega)
            simp only [List.nil_append, List.append_nil] at hb hl ⊢ hlen h1 ih1
            have := ih1 (a := u') (b := []) (sa := sa) (sb := []) (by simp) (by simp) hlen
            subst hb
            have := Full.pair x (θ := θ) (by simp; omega) this h2
            simpa using this
        · rcases List.append_eq_append_iff.1 e4 with ⟨sa', rfl, hsb⟩ | ⟨d', rfl, rfl⟩
          · simp at hl hlen
            obtain rfl : c' = [] := List.length_eq_zero_iff.1 (by omega)
            obtain rfl : sa' = [] := List.length_eq_zero_iff.1 (by omega)
            simp only [List.nil_append, List.append_nil] at hsb hl ⊢ hlen h1 ih1
            have := ih1 (a := a) (b := []) (sa := s') (sb := []) (by simp) (by simp) hlen
            subst hsb
            have := Full.pair x (θ := θ) (by simp at hθ ⊢; omega) this h2
            simpa using this
          · have := ih1 rfl rfl hl
            have := Full.pair x (θ := θ) (by simp at hθ ⊢; omega) this h2
            simpa using this

end Full

variable {m : Model} {ω : ℕ}

theorem Full.fold (ha : Adm m ω) {w : List Nucleotide} {s : List Br} (h : Full m.θ w s) :
    Fold m w s (ω * heavy w) := by
  induction h with
  | nil => exact .nil
  | dot _ ih => simpa [heavy, hv] using ih.dot .A
  | @pair x u v s t hθ _ _ ih1 ih2 =>
    have := Fold.pair x x.comp (by rw [ha.wc]; exact ha.pos) hθ ih1 ih2
    convert this using 1
    rw [ha.wc]
    cases x <;> simp [heavy, hv] <;> ring

theorem Fold.saturated (ha : Adm m ω) {w : List Nucleotide} {s : List Br} {k : ℕ}
    (h : Fold m w s k) :
    k ≤ ω * heavy w ∧ (k = ω * heavy w → 0 ≤ net w ∧ (net w = 0 → Full m.θ w s)) := by
  have hω := ha.pos
  induction h with
  | nil => exact ⟨by simp, fun _ => ⟨le_rfl, fun _ => .nil⟩⟩
  | @dot x w s k _ ih =>
    obtain ⟨h1, h2⟩ := ih
    cases x with
    | A =>
      refine ⟨by simpa [heavy, hv] using h1, fun hk => ?_⟩
      obtain ⟨h3, h4⟩ := h2 (by simpa [heavy, hv] using hk)
      exact ⟨by simpa [net] using h3, fun hn => .dot (h4 (by simpa [net] using hn))⟩
    | C =>
      refine ⟨by simpa [heavy, hv] using h1, fun hk => ?_⟩
      obtain ⟨h3, h4⟩ := h2 (by simpa [heavy, hv] using hk)
      simp only [net]
      exact ⟨by omega, fun hn => by omega⟩
    | G =>
      have e : ω * heavy (.G :: w) = ω + ω * heavy w := by simp [heavy, hv]; ring
      rw [e]
      exact ⟨by omega, fun hk => by omega⟩
    | U =>
      have e : ω * heavy (.U :: w) = ω + ω * heavy w := by simp [heavy, hv]; ring
      rw [e]
      exact ⟨by omega, fun hk => by omega⟩
  | @pair x y u v s t k l hw hθ _ _ ih1 ih2 =>
    obtain ⟨h1, h2⟩ := ih1
    obtain ⟨h3, h4⟩ := ih2
    rcases ha.gu x y hw with rfl | hgu
    · have e : ω * heavy (x :: (u ++ x.comp :: v)) = ω + ω * heavy u + ω * heavy v := by
        cases x <;> simp [heavy, hv] <;> ring
      have en : net (x :: (u ++ x.comp :: v)) = net u + net v := by
        cases x <;> simp [net] <;> ring
      rw [e, ha.wc, en]
      refine ⟨by omega, fun hk => ?_⟩
      obtain ⟨a1, a2⟩ := h2 (by omega)
      obtain ⟨b1, b2⟩ := h4 (by omega)
      exact ⟨by omega, fun hn => .pair x hθ (a2 (by omega)) (b2 (by omega))⟩
    · have e : ω * heavy (x :: (u ++ y :: v)) = 2 * ω + ω * heavy u + ω * heavy v := by
        rcases hgu with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ <;> simp [heavy, hv] <;> ring
      have := ha.le x y
      rw [e]
      exact ⟨by omega, fun hk => by omega⟩

/-- A saturated fold that is the only saturated fold is a design. -/
theorem desL_of_unique (ha : Adm m ω) {w : List Nucleotide} {t : List Br} (ht : Full m.θ w t)
    (hu : ∀ s, Full m.θ w s → s = t) : DesL m w t := by
  refine ⟨_, ht.fold ha, fun s l hs hne => ?_⟩
  obtain ⟨h1, h2⟩ := hs.saturated ha
  rcases Nat.lt_or_ge l (ω * heavy w) with h | h
  · exact h
  · exact absurd (hu s ((h2 (by omega)).2 ht.net_eq)) hne

/-- Two different saturated folds exclude each other as designs. -/
theorem not_desL_of_two (ha : Adm m ω) {w : List Nucleotide} {s t : List Br} (ht : Full m.θ w t)
    (hs : Full m.θ w s) (hne : s ≠ t) : ¬ DesL m w t := by
  rintro ⟨k, h1, h2⟩
  have := h2 s _ (hs.fold ha) hne
  rw [h1.score_unique (ht.fold ha)] at this
  omega

end RNAComplexity
