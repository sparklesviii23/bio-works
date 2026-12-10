/-
Two-letter labels of helices, and uniqueness of canonical folds.

A structure is a finite set of pairs of natural numbers.  It is canonical if every pair is stacked on a neighbouring pair.
* `unique_core`: if the letters satisfy two local conditions around every loop (`LocalOK`), then every canonical structure that pairs the
  same sites with complementary letters, at distance at least 2, is equal to the target.
* `exists_labels`: every canonical structure in which every loop has at most four helices has letters with these conditions.
Author: Pomirleanu Vlad-Andrei
-/
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Prod
import Mathlib.Data.Finset.Max
import Mathlib.Data.Finset.Lattice.Fold
import Mathlib.Tactic.Linarith
set_option autoImplicit false
namespace Tier1
namespace Canonical
open Finset

abbrev Pair := ℕ × ℕ

/-- Noncrossing matchings. -/
structure Nest (T : Finset Pair) : Prop where
  lt : ∀ {i j}, (i, j) ∈ T → i < j
  left : ∀ {i j k}, (i, j) ∈ T → (i, k) ∈ T → j = k
  right : ∀ {i j k}, (i, k) ∈ T → (j, k) ∈ T → i = j
  mixed : ∀ {i j k}, (i, j) ∈ T → (j, k) ∈ T → False
  cross : ∀ {i j k l}, (i, j) ∈ T → (k, l) ∈ T → i < k → k < j → j < l → False

/-- Every pair is stacked on a pair inside or outside. -/
def Canon (T : Finset Pair) : Prop :=
  ∀ i j, (i, j) ∈ T → (i + 1, j - 1) ∈ T ∨ (1 ≤ i ∧ (i - 1, j + 1) ∈ T)

/-- The site is paired. -/
def Paired (T : Finset Pair) (p : ℕ) : Prop := ∃ q, (p, q) ∈ T ∨ (q, p) ∈ T

/-- Two paired sites with only complete helices between them: they lie on the same loop. -/
structure Facing (T : Finset Pair) (y z : ℕ) : Prop where
  dist : y + 2 ≤ z
  fst : Paired T y
  snd : Paired T z
  ne : (y, z) ∉ T
  inner : ∀ p, y < p → p < z → Paired T p → ∃ q, y < q ∧ q < z ∧ ((p, q) ∈ T ∨ (q, p) ∈ T)

/-- The two conditions on the letters (`true` and `false` are complementary).
`two`: helix ends on the same loop have different two-letter labels.
`one`: if a helix touches its neighbours on both sides, the first letters of these neighbours differ. -/
structure LocalOK (T : Finset Pair) (g : ℕ → Bool) : Prop where
  two : ∀ y z, Facing T y z → 1 ≤ y → Paired T (y - 1) → Paired T (z + 1) → ¬ (g z = !g y ∧ g (z + 1) = !g (y - 1))
  one : ∀ y z, Facing T y z → (y + 1, z - 1) ∈ T → ¬ g z = !g y

/-- **Uniqueness.** -/
theorem unique_core {S T : Finset Pair} (hS : Nest S) (hT : Nest T) (cS : Canon S) {g : ℕ → Bool} (hg : LocalOK T g)
    (span : ∀ i j, (i, j) ∈ S → i + 2 ≤ j) (hp : ∀ i j, (i, j) ∈ S → Paired T i ∧ Paired T j ∧ g j = !g i)
    (cov : ∀ p, Paired T p → Paired S p) : S = T := by
  classical
  have sub : S ⊆ T := by
    by_contra hns
    have hne : (S \ T).Nonempty := by
      rw [Finset.nonempty_iff_ne_empty, ne_eq, Finset.sdiff_eq_empty_iff_subset]; exact hns
    obtain ⟨⟨y, z⟩, hyz, hmin⟩ := Finset.exists_min_image (S \ T) (fun a => a.2 - a.1) hne
    rw [mem_sdiff] at hyz
    have hlt := span y z hyz.1
    have inT : ∀ i j, (i, j) ∈ S → y ≤ i → j ≤ z → (i, j) ≠ (y, z) → (i, j) ∈ T := by
      intro i j h h1 h2 h3
      by_contra h4
      have h5 := hmin (i, j) (mem_sdiff.2 ⟨h, h4⟩)
      have h6 := hS.lt h
      simp only at h5
      exact h3 (by rw [show i = y by omega, show j = z by omega])
    have hface : Facing T y z := by
      refine ⟨hlt, (hp y z hyz.1).1, (hp y z hyz.1).2.1, hyz.2, fun p h1 h2 h3 => ?_⟩
      obtain ⟨q, hq | hq⟩ := cov p h3
      · have h4 := hS.lt hq
        have h5 : q < z := by
          rcases Nat.lt_trichotomy q z with h | h | h
          · exact h
          · subst h; have := hS.right hyz.1 hq; omega
          · exact (hS.cross hyz.1 hq h1 h2 h).elim
        exact ⟨q, by omega, h5, Or.inl (inT p q hq (by omega) (by omega) (by simp; omega))⟩
      · have h4 := hS.lt hq
        have h5 : y < q := by
          rcases Nat.lt_trichotomy q y with h | h | h
          · exact (hS.cross hq hyz.1 h h1 h2).elim
          · subst h; have := hS.left hyz.1 hq; omega
          · exact h
        exact ⟨q, h5, by omega, Or.inr (inT q p hq (by omega) (by omega) (by simp; omega))⟩
    rcases cS y z hyz.1 with h | ⟨h1, h⟩
    · exact hg.one y z hface (inT _ _ h (by omega) (by omega) (by simp)) (hp y z hyz.1).2.2
    · obtain ⟨a1, a2, a3⟩ := hp _ _ h
      refine hg.two y z hface h1 a1 a2 ⟨(hp y z hyz.1).2.2, a3⟩
  refine Finset.Subset.antisymm sub ?_
  rintro ⟨i, j⟩ h
  obtain ⟨q, hq | hq⟩ := cov i ⟨j, Or.inl h⟩
  · rw [hT.left h (sub hq)]; exact hq
  · exact (hT.mixed (sub hq) h).elim

/-! ## Loops of a structure -/

section Loops
variable (T : Finset Pair)

/-- The pairs around `b`. -/
def up (b : Pair) : Finset Pair := T.filter fun a => a.1 < b.1 ∧ b.2 < a.2

/-- The pairs on the same loop as `b`, the closing pair excluded. -/
def sib (b : Pair) : Finset Pair := T.filter fun s => up T s = up T b

/-- Position of `b` among them, from left to right. -/
def idx (b : Pair) : ℕ := ((sib T b).filter fun s => s.1 < b.1).card

/-- Every loop has at most four helices. -/
def DegreeLe4 : Prop := ∀ b ∈ T, (sib T b).card ≤ if (up T b).Nonempty then 3 else 4

/-- The innermost pair around `b`. -/
noncomputable def par (b : Pair) : Pair :=
  if h : (up T b).Nonempty then (Finset.exists_max_image (up T b) (fun a => a.1) h).choose else (0, 0)

variable {T}

theorem mem_up {a b : Pair} : a ∈ up T b ↔ a ∈ T ∧ a.1 < b.1 ∧ b.2 < a.2 := by simp [up]
theorem mem_sib {a b : Pair} : a ∈ sib T b ↔ a ∈ T ∧ up T a = up T b := by simp [sib]

theorem par_spec {b : Pair} (h : (up T b).Nonempty) : par T b ∈ up T b ∧ ∀ a ∈ up T b, a.1 ≤ (par T b).1 := by
  unfold par
  rw [dite_eq_left h]
  exact (Finset.exists_max_image (up T b) (fun a => a.1) h).choose_spec

/-- A pair around `b` with no other pair between them is the parent. -/
theorem par_eq (hT : Nest T) {a b : Pair} (ha : a ∈ up T b) (h : ∀ c ∈ up T b, c.1 ≤ a.1) : par T b = a := by
  obtain ⟨h1, h2⟩ := par_spec ⟨a, ha⟩
  have h3 := h _ h1
  have h4 := h2 a ha
  have e : (par T b).1 = a.1 := by omega
  have m1 := (mem_up.1 h1).1
  have m2 := (mem_up.1 ha).1
  refine Prod.ext e (hT.left (i := a.1) ?_ m2)
  rw [← e]; exact m1

/-- The pairs around `b` are the parent and the pairs around the parent. -/
theorem up_eq (hT : Nest T) {b : Pair} (hb : b ∈ T) (h : (up T b).Nonempty) : up T b = insert (par T b) (up T (par T b)) := by
  obtain ⟨h1, h2⟩ := par_spec h
  obtain ⟨p1, p2, p3⟩ := mem_up.1 h1
  have hbl : b.1 < b.2 := hT.lt hb
  ext c
  rw [mem_insert]
  constructor
  · intro hc
    obtain ⟨c1, c2, c3⟩ := mem_up.1 hc
    by_cases e : c = par T b
    · exact Or.inl e
    · refine Or.inr (mem_up.2 ⟨c1, ?_⟩)
      have h3 := h2 c hc
      have h4 : c.1 < (par T b).1 := by
        rcases Nat.lt_or_ge c.1 (par T b).1 with h | h
        · exact h
        · exfalso
          have e1 : c.1 = (par T b).1 := by omega
          refine e (Prod.ext e1 (hT.left (i := c.1) c1 ?_))
          rw [e1]; exact p1
      refine ⟨h4, ?_⟩
      rcases Nat.lt_trichotomy (par T b).2 c.2 with h | h | h
      · exact h
      · exfalso
        have := hT.right (i := (par T b).1) (j := c.1) (k := c.2) (by rw [← h]; exact p1) c1
        omega
      · exact (hT.cross (i := c.1) (j := c.2) c1 (k := (par T b).1) (l := (par T b).2) p1 h4 (by omega) h).elim
  · rintro (rfl | hc)
    · exact h1
    · obtain ⟨c1, c2, c3⟩ := mem_up.1 hc
      exact mem_up.2 ⟨c1, by omega, by omega⟩

theorem card_up (hT : Nest T) {b : Pair} (hb : b ∈ T) (h : (up T b).Nonempty) : (up T b).card = (up T (par T b)).card + 1 := by
  rw [up_eq hT hb h, Finset.card_insert_of_notMem]
  intro h1; have := (mem_up.1 h1).2.1; omega

/-- Pairs on the same loop have the same parent. -/
theorem par_congr (hT : Nest T) {b c : Pair} (h : up T b = up T c) (hne : (up T b).Nonempty) : par T b = par T c := by
  obtain ⟨h1, h2⟩ := par_spec (h ▸ hne : (up T c).Nonempty)
  exact par_eq hT (h ▸ h1) (h ▸ h2)

theorem sib_congr {b c : Pair} (h : up T b = up T c) : sib T b = sib T c := by unfold sib; rw [h]

end Loops

/-! ## Choice of the labels -/

/-- Labels of the helices in the exterior loop. -/
def extLab : ℕ → Bool × Bool
  | 0 => (false, false)
  | 1 => (false, true)
  | 2 => (true, false)
  | _ => (true, true)

/-- Label of the helix with number `k` among `d ≤ 3` helices in a loop; `c` is the label of the closing helix seen from the loop. -/
def cho (c : Bool × Bool) (d k : ℕ) : Bool × Bool :=
  if d ≤ 1 then (!c.1, false)
  else if d = 2 then (!c.1, decide (k = 1))
  else if k = 0 then (c.1, !c.2) else (!c.1, decide (k = 2))

theorem cho_ne (c : Bool × Bool) (d k : ℕ) : cho c d k ≠ c := by
  obtain ⟨a, b⟩ := c
  unfold cho
  split
  · cases a <;> simp
  · split
    · cases a <;> simp
    · split <;> cases a <;> cases b <;> simp

theorem cho_inj (c : Bool × Bool) {d k l : ℕ} (hd : d ≤ 3) (hk : k < l) (hl : l < d) : cho c d k ≠ cho c d l := by
  obtain ⟨a, b⟩ := c
  have : (d = 2 ∧ k = 0 ∧ l = 1) ∨ (d = 3 ∧ k = 0 ∧ l = 1) ∨ (d = 3 ∧ k = 0 ∧ l = 2) ∨ (d = 3 ∧ k = 1 ∧ l = 2) := by omega
  rcases this with ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ <;> cases a <;> cases b <;> decide

theorem extLab_inj {k l : ℕ} (hk : k < l) (hl : l < 4) : extLab k ≠ extLab l := by
  have : (k = 0 ∧ l = 1) ∨ (k = 0 ∧ l = 2) ∨ (k = 0 ∧ l = 3) ∨ (k = 1 ∧ l = 2) ∨ (k = 1 ∧ l = 3) ∨ (k = 2 ∧ l = 3) := by omega
  rcases this with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ <;> decide

section Build
variable (T : Finset Pair)

/-- The state of a pair: its letter, the letter of a pair stacked inside it, the letter of the pair outside it. -/
noncomputable def state : ℕ → Pair → Bool × Bool × Bool
  | 0, b => let t := extLab (idx T b); (t.1, t.2, t.1)
  | k + 1, b =>
    let s := state k (par T b)
    if b = ((par T b).1 + 1, (par T b).2 - 1) then (s.2.1, s.2.1, s.1)
    else let t := cho (!s.1, !s.2.2) (sib T b).card (idx T b); (t.1, t.2, t.1)

/-- The state of a pair of `T`. -/
noncomputable def st (b : Pair) : Bool × Bool × Bool := state T (up T b).card b

variable {T}

theorem st_ext {b : Pair} (h : ¬ (up T b).Nonempty) :
    st T b = ((extLab (idx T b)).1, (extLab (idx T b)).2, (extLab (idx T b)).1) := by
  unfold st
  rw [Finset.not_nonempty_iff_eq_empty] at h
  rw [h]; rfl

theorem st_stack (hT : Nest T) {i j : ℕ} (ha : (i, j) ∈ T) (hb : (i + 1, j - 1) ∈ T) :
    st T (i + 1, j - 1) = ((st T (i, j)).2.1, (st T (i, j)).2.1, (st T (i, j)).1) := by
  have h1 := hT.lt hb
  have hm : (i, j) ∈ up T (i + 1, j - 1) := mem_up.2 ⟨ha, by simp, by simp; omega⟩
  have hp : par T (i + 1, j - 1) = (i, j) := by
    refine par_eq hT hm fun c hc => ?_
    have := (mem_up.1 hc).2.1
    simp only at this ⊢; omega
  unfold st
  rw [card_up hT hb ⟨_, hm⟩, hp]
  simp only [state, hp, ite_true]

theorem st_child (hT : Nest T) {a b : Pair} (hb : b ∈ T) (hne : (up T b).Nonempty) (hp : par T b = a) (h : b ≠ (a.1 + 1, a.2 - 1)) :
    ((st T b).1, (st T b).2.1) = cho (!(st T a).1, !(st T a).2.2) (sib T b).card (idx T b) := by
  unfold st
  rw [card_up hT hb hne, hp]
  simp only [state, hp]
  rw [ite_eq_right h]

/-- The letters of the sites. -/
noncomputable def letters (T : Finset Pair) (p : ℕ) : Bool := by
  classical
  exact if h : ∃ q, (p, q) ∈ T then (st T (p, h.choose)).1 else if h : ∃ q, (q, p) ∈ T then !(st T (h.choose, p)).1 else false

theorem letters_left (hT : Nest T) {i j : ℕ} (h : (i, j) ∈ T) : letters T i = (st T (i, j)).1 := by
  classical
  unfold letters
  have h1 : ∃ q, (i, q) ∈ T := ⟨j, h⟩
  rw [dite_eq_left h1, hT.left h1.choose_spec h]

theorem letters_right (hT : Nest T) {i j : ℕ} (h : (i, j) ∈ T) : letters T j = !(st T (i, j)).1 := by
  classical
  unfold letters
  have h1 : ¬ ∃ q, (j, q) ∈ T := fun ⟨q, hq⟩ => hT.mixed h hq
  have h2 : ∃ q, (q, j) ∈ T := ⟨i, h⟩
  rw [dite_eq_right h1, dite_eq_left h2, hT.right h2.choose_spec h]

/-! ## The three kinds of facing helix ends -/

variable {y z : ℕ}

/-- A pair that covers one of two facing sites covers both, or ends there. -/
theorem facing_cover (hT : Nest T) (hf : Facing T y z) {a : Pair} (ha : a ∈ T) (h1 : a.1 ≠ y) (h2 : a.1 ≠ z) (h3 : a.2 ≠ y) (h4 : a.2 ≠ z) :
    (a.1 < y ∧ y < a.2) ↔ (a.1 < z ∧ z < a.2) := by
  have hd := hf.dist
  have hl : a.1 < a.2 := hT.lt ha
  constructor
  · rintro ⟨g1, g2⟩
    refine ⟨by omega, ?_⟩
    by_contra h
    obtain ⟨q, q1, q2, hq | hq⟩ := hf.inner a.2 g2 (by omega) ⟨a.1, Or.inr ha⟩
    · exact hT.mixed ha hq
    · have := hT.right ha hq; omega
  · rintro ⟨g1, g2⟩
    refine ⟨?_, by omega⟩
    by_contra h
    obtain ⟨q, q1, q2, hq | hq⟩ := hf.inner a.1 (by omega) (by omega) ⟨a.2, Or.inl ha⟩
    · have := hT.left ha hq; omega
    · exact hT.mixed hq ha

/-- The closing pair opens at `y`, a helix inside the loop starts at `z`. -/
theorem facing_open (hT : Nest T) (hf : Facing T y z) {p q : ℕ} (hp : (y, p) ∈ T) (hzp : z < p) (hq : (z, q) ∈ T) :
    par T (z, q) = (y, p) ∧ (up T (z, q)).Nonempty := by
  have hd := hf.dist
  have hzq := hT.lt hq
  have hqp : q < p := by
    rcases Nat.lt_trichotomy q p with h | h | h
    · exact h
    · subst h; have := hT.right hp hq; omega
    · exact (hT.cross hp hq (by omega) hzp h).elim
  have hm : (y, p) ∈ up T (z, q) := mem_up.2 ⟨hp, by simp only; omega, by simp only; omega⟩
  refine ⟨par_eq hT hm fun c hc => ?_, ⟨_, hm⟩⟩
  obtain ⟨c1, c2, c3⟩ := mem_up.1 hc
  simp only at c2 c3 ⊢
  by_contra h
  have := (facing_cover hT hf c1 (by omega) (by omega) (by omega) (by omega)).2 ⟨c2, by omega⟩
  omega

/-- A helix inside the loop ends at `y`, the closing pair ends at `z`. -/
theorem facing_close (hT : Nest T) (hf : Facing T y z) {p q : ℕ} (hp : (p, y) ∈ T) (hqp : q < p) (hq : (q, z) ∈ T) :
    par T (p, y) = (q, z) ∧ (up T (p, y)).Nonempty := by
  have hd := hf.dist
  have hpy := hT.lt hp
  have hm : (q, z) ∈ up T (p, y) := mem_up.2 ⟨hq, by simp only; omega, by simp only; omega⟩
  refine ⟨par_eq hT hm fun c hc => ?_, ⟨_, hm⟩⟩
  obtain ⟨c1, c2, c3⟩ := mem_up.1 hc
  simp only at c2 c3 ⊢
  by_contra h
  have h4 : c.2 ≠ z := by
    intro e
    have := hT.right (i := c.1) (j := q) (k := z) (by rw [← e]; exact c1) hq; omega
  have := (facing_cover hT hf c1 (by omega) (by omega) (by omega) h4).1 ⟨by omega, c3⟩
  exact hT.cross (i := q) (j := z) hq (k := c.1) (l := c.2) c1 (by omega) (by omega) this.2

/-- A helix ends at `y`, the next one starts at `z`: the same loop. -/
theorem facing_sib (hT : Nest T) (hf : Facing T y z) {p q : ℕ} (hp : (p, y) ∈ T) (hq : (z, q) ∈ T) : up T (p, y) = up T (z, q) := by
  have hd := hf.dist
  have hpy := hT.lt hp
  have hzq := hT.lt hq
  ext c
  rw [mem_up, mem_up]
  simp only
  constructor
  · rintro ⟨c1, c2, c3⟩
    have n4 : c.2 ≠ z := fun e => hT.mixed (i := c.1) (j := z) (k := q) (by rw [← e]; exact c1) hq
    have g := (facing_cover hT hf c1 (by omega) (by omega) (by omega) n4).1 ⟨by omega, c3⟩
    refine ⟨c1, by omega, ?_⟩
    rcases Nat.lt_trichotomy c.2 q with h | h | h
    · exact (hT.cross (i := c.1) (j := c.2) c1 hq (by omega) g.2 h).elim
    · exfalso
      have := hT.right (i := c.1) (j := z) (k := q) (by rw [← h]; exact c1) hq; omega
    · exact h
  · rintro ⟨c1, c2, c3⟩
    have n1 : c.1 ≠ y := fun e => hT.mixed (i := p) (j := y) (k := c.2) hp (by rw [← e]; exact c1)
    have g := (facing_cover hT hf c1 n1 (by omega) (by omega) (by omega)).2 ⟨c2, by omega⟩
    refine ⟨c1, ?_, by omega⟩
    rcases Nat.lt_trichotomy c.1 p with h | h | h
    · exact h
    · exfalso
      have := hT.left (i := p) (j := c.2) (k := y) (by rw [← h]; exact c1) hp; omega
    · exact (hT.cross hp (k := c.1) (l := c.2) c1 h g.1 g.2).elim

theorem idx_lt (b : Pair) (hb : b ∈ T) : idx T b < (sib T b).card := by
  unfold idx
  refine Finset.card_lt_card ?_
  rw [Finset.filter_ssubset]
  exact ⟨b, mem_sib.2 ⟨hb, rfl⟩, by simp⟩

theorem idx_mono {b c : Pair} (hb : b ∈ T) (h : up T b = up T c) (hlt : b.1 < c.1) : idx T b < idx T c := by
  unfold idx
  rw [sib_congr h]
  refine Finset.card_lt_card ⟨fun s hs => ?_, fun hs => ?_⟩
  · rw [mem_filter] at hs ⊢; exact ⟨hs.1, by omega⟩
  · have := hs (mem_filter.2 ⟨mem_sib.2 ⟨hb, h⟩, hlt⟩)
    rw [mem_filter] at this; omega

/-- The next helix on a loop. -/
theorem idx_next (hT : Nest T) {b c : Pair} (hb : b ∈ T) (h : up T b = up T c) (hlt : b.1 < c.1)
    (hbet : ∀ s ∈ T, b.1 < s.1 → s.1 < c.1 → b ∈ up T s) : idx T c = idx T b + 1 := by
  have _ := hT
  unfold idx
  rw [sib_congr h, ← Finset.card_insert_of_notMem (a := b) (by rw [mem_filter]; simp)]
  congr 1
  ext s
  rw [mem_insert, mem_filter, mem_filter]
  constructor
  · rintro ⟨h1, h2⟩
    rcases Nat.lt_trichotomy s.1 b.1 with g | g | g
    · exact Or.inr ⟨h1, g⟩
    · left
      refine Prod.ext g (hT.left (i := s.1) (mem_sib.1 h1).1 ?_)
      rw [g]; exact hb
    · exfalso
      have g1 := hbet s (mem_sib.1 h1).1 g h2
      rw [(mem_sib.1 h1).2, ← h] at g1
      have := (mem_up.1 g1).2.1; omega
  · rintro (rfl | ⟨h1, h2⟩)
    · exact ⟨mem_sib.2 ⟨hb, h⟩, hlt⟩
    · exact ⟨h1, by omega⟩

/-- The first helix of a loop, directly after the closing pair. -/
theorem idx_first (hT : Nest T) {i j k l : ℕ} (ha : (i, j) ∈ T) (hb : (k, l) ∈ T) (hk : k = i + 1) (hl : l < j) : idx T (k, l) = 0 := by
  unfold idx
  rw [Finset.card_eq_zero, Finset.filter_eq_empty_iff]
  intro s hs h
  have h1 := (mem_sib.1 hs).2
  have h2 : (i, j) ∈ up T (k, l) := mem_up.2 ⟨ha, by simp only; omega, by simp only; omega⟩
  rw [← h1] at h2
  have := (mem_up.1 h2).2.1
  have _ := hT; have _ := hb
  simp only at this h; omega

/-- The last helix of a loop, directly before the end of the closing pair. -/
theorem idx_last (hT : Nest T) {i j k l : ℕ} (ha : (i, j) ∈ T) (hb : (k, l) ∈ T) (hl : l + 1 = j) (hk : i < k) :
    (sib T (k, l)).card = idx T (k, l) + 1 := by
  unfold idx
  rw [← Finset.card_insert_of_notMem (a := ((k, l) : Pair)) (by rw [mem_filter]; simp)]
  congr 1
  ext s
  rw [mem_insert, mem_filter]
  constructor
  · intro h1
    have h2 := (mem_sib.1 h1).2
    have hs := (mem_sib.1 h1).1
    rcases Nat.lt_trichotomy s.1 k with g | g | g
    · exact Or.inr ⟨h1, g⟩
    · left; exact Prod.ext g (hT.left (i := s.1) hs (by rw [g]; exact hb))
    · exfalso
      have h3 : (i, j) ∈ up T (k, l) := mem_up.2 ⟨ha, by simp only; omega, by simp only; omega⟩
      rw [← h2] at h3
      have h4 := (mem_up.1 h3).2.2
      simp only at h4
      have hkl := hT.lt hb
      have hs' : s.1 < s.2 := hT.lt hs
      rcases Nat.lt_trichotomy s.2 l with g' | g' | g'
      · have h5 : (k, l) ∈ up T s := mem_up.2 ⟨hb, by simp only; omega, by simp only; omega⟩
        rw [h2] at h5
        have := (mem_up.1 h5).2.1; omega
      · have := hT.right (i := s.1) (j := k) (k := l) (by rw [← g']; exact hs) hb; omega
      · omega
  · rintro (rfl | ⟨h1, _⟩)
    · exact mem_sib.2 ⟨hb, rfl⟩
    · exact h1

/-- **Existence of labels** for canonical structures with at most four helices in every loop. -/
theorem exists_labels (hT : Nest T) (cT : Canon T) (hd : DegreeLe4 T) : LocalOK T (letters T) := by
  -- the pair at a site on a loop is stacked on the side away from the loop
  have openIn : ∀ {y z q}, Facing T y z → (z, q) ∈ T → (z + 1, q - 1) ∈ T := by
    intro y z q hf hq
    rcases cT z q hq with h | ⟨_, h⟩
    · exact h
    · exfalso
      have hd := hf.dist
      obtain ⟨r, r1, r2, hr | hr⟩ := hf.inner (z - 1) (by omega) (by omega) ⟨_, Or.inl h⟩
      · have := hT.left h hr; have := hT.lt hq; omega
      · exact hT.mixed hr h
  have closeIn : ∀ {y z p}, Facing T y z → (p, y) ∈ T → (p + 1, y - 1) ∈ T := by
    intro y z p hf hp
    rcases cT p y hp with h | ⟨_, h⟩
    · exact h
    · exfalso
      have hd := hf.dist
      obtain ⟨r, r1, r2, hr | hr⟩ := hf.inner (y + 1) (by omega) (by omega) ⟨_, Or.inr h⟩
      · exact hT.mixed h hr
      · have := hT.right h hr; have := hT.lt hp; omega
  have openOut : ∀ {y z p}, Facing T y z → (y, p) ∈ T → z < p → 1 ≤ y ∧ (y - 1, p + 1) ∈ T := by
    intro y z p hf hp hzp
    rcases cT y p hp with h | h
    · exfalso
      have hd := hf.dist
      obtain ⟨r, r1, r2, hr | hr⟩ := hf.inner (y + 1) (by omega) (by omega) ⟨_, Or.inl h⟩
      · have := hT.left h hr
        obtain rfl : p = z := by omega
        omega
      · exact hT.mixed hr h
    · exact h
  have closeOut : ∀ {y z q}, Facing T y z → (q, z) ∈ T → q < y → 1 ≤ q ∧ (q - 1, z + 1) ∈ T := by
    intro y z q hf hq hqy
    rcases cT q z hq with h | h
    · exfalso
      have hd := hf.dist
      obtain ⟨r, r1, r2, hr | hr⟩ := hf.inner (z - 1) (by omega) (by omega) ⟨_, Or.inr h⟩
      · exact hT.mixed h hr
      · have := hT.right h hr; omega
    · exact h
  -- the kinds of facing sites
  have kinds : ∀ {y z}, Facing T y z → (∃ p q, (y, p) ∈ T ∧ z < p ∧ (z, q) ∈ T) ∨ (∃ p q, (p, y) ∈ T ∧ (z, q) ∈ T) ∨
      (∃ p q, (p, y) ∈ T ∧ q < p ∧ (q, z) ∈ T) := by
    intro y z hf
    have hd := hf.dist
    obtain ⟨p, hp⟩ := hf.fst
    obtain ⟨q, hq⟩ := hf.snd
    rcases hp with hp | hp
    · have h1 := hT.lt hp
      have h2 : z < p := by
        rcases Nat.lt_trichotomy p z with h | h | h
        · exfalso
          obtain ⟨r, r1, r2, hr | hr⟩ := hf.inner p h1 h ⟨_, Or.inr hp⟩
          · exact hT.mixed hp hr
          · have := hT.right hp hr; omega
        · subst h; exact (hf.ne hp).elim
        · exact h
      rcases hq with hq | hq
      · exact Or.inl ⟨p, q, hp, h2, hq⟩
      · exfalso
        have h3 := hT.lt hq
        rcases Nat.lt_trichotomy q y with h | h | h
        · exact hT.cross hq hp h (by omega) h2
        · subst h; exact hf.ne hq
        · obtain ⟨r, r1, r2, hr | hr⟩ := hf.inner q h h3 ⟨_, Or.inl hq⟩
          · have := hT.left hq hr; omega
          · exact hT.mixed hr hq
    · rcases hq with hq | hq
      · exact Or.inr (Or.inl ⟨p, q, hp, hq⟩)
      · refine Or.inr (Or.inr ⟨p, q, hp, ?_, hq⟩)
        have h3 := hT.lt hq
        have h1 := hT.lt hp
        have h5 : q < y := by
          rcases Nat.lt_trichotomy q y with h | h | h
          · exact h
          · subst h; exact (hT.mixed hp hq).elim
          · exfalso
            obtain ⟨r, r1, r2, hr | hr⟩ := hf.inner q h h3 ⟨_, Or.inl hq⟩
            · have := hT.left hq hr; omega
            · exact hT.mixed hr hq
        rcases Nat.lt_trichotomy q p with h | h | h
        · exact h
        · subst h; have := hT.left hq hp; omega
        · exact (hT.cross hp hq h h5 (by omega)).elim
  constructor
  · -- two-letter labels
    rintro y z hf _ _ _ ⟨e1, e2⟩
    have hdist := hf.dist
    rcases kinds hf with ⟨p, q, hp, hzp, hq⟩ | ⟨p, q, hp, hq⟩ | ⟨p, q, hp, hqp, hq⟩
    · obtain ⟨hpar, hne⟩ := facing_open hT hf hp hzp hq
      have hin := openIn hf hq
      obtain ⟨hy1, hout⟩ := openOut hf hp hzp
      have s1 := st_stack hT hq hin
      have s2 := st_stack hT hout (by rw [show y - 1 + 1 = y by omega, show p + 1 - 1 = p by omega]; exact hp)
      rw [show y - 1 + 1 = y by omega, show p + 1 - 1 = p by omega] at s2
      have hc := st_child hT hq hne hpar (by simp only [ne_eq, Prod.mk.injEq, not_and]; omega)
      rw [letters_left hT hq, letters_left hT hp] at e1
      rw [letters_left hT hin, letters_left hT hout, s1] at e2
      refine cho_ne _ _ _ (hc.symm.trans ?_)
      rw [e1]
      simp only at e2
      rw [e2, s2]
    · have hu := facing_sib hT hf hp hq
      have hin := openIn hf hq
      have hcl := closeIn hf hp
      have s1 := st_stack hT hq hin
      have s2 := st_stack hT hp hcl
      rw [letters_left hT hq, letters_right hT hp, Bool.not_not] at e1
      rw [letters_left hT hin, letters_right hT hcl, Bool.not_not, s1, s2] at e2
      simp only at e2
      have hlt : ((p, y) : Pair).1 < ((z, q) : Pair).1 := by have := hT.lt hp; simp only; omega
      have hi := idx_mono hp hu hlt
      have hi2 := idx_lt (z, q) hq
      have hdeg := hd _ hq
      by_cases hne : (up T (z, q)).Nonempty
      · rw [ite_eq_left hne] at hdeg
        have hne' : (up T (p, y)).Nonempty := by rw [hu]; exact hne
        have hpar := par_congr hT hu hne'
        have pm := (par_spec hne).1
        obtain ⟨pm1, pm2, pm3⟩ := mem_up.1 pm
        simp only at pm2 pm3
        have pm' : par T (z, q) ∈ up T (p, y) := by rw [hu]; exact pm
        obtain ⟨_, pn2, pn3⟩ := mem_up.1 pm'
        simp only at pn2 pn3
        have c1 := st_child hT hq hne rfl (by
          intro e; have := congrArg Prod.fst e; simp only at this; have := hT.lt hp; omega)
        have c2 := st_child hT hp hne' hpar (by
          intro e; have := congrArg Prod.snd e; simp only at this; have := hT.lt hq; omega)
        rw [sib_congr hu] at c2
        refine cho_inj _ hdeg hi hi2 (c2.symm.trans (Eq.trans ?_ c1))
        rw [e1, e2]
      · rw [ite_eq_right hne] at hdeg
        have c1 := st_ext hne
        have c2 := st_ext (T := T) (b := (p, y)) (by rw [hu]; exact hne)
        refine extLab_inj hi (by omega) ?_
        rw [c1, c2] at e1 e2
        exact Prod.ext e1.symm e2.symm
    · obtain ⟨hpar, hne⟩ := facing_close hT hf hp hqp hq
      have hcl := closeIn hf hp
      obtain ⟨hq1, hout⟩ := closeOut hf hq (by have := hT.lt hp; omega)
      have s1 := st_stack hT hp hcl
      have s2 := st_stack hT hout (by rw [show q - 1 + 1 = q by omega, show z + 1 - 1 = z by omega]; exact hq)
      rw [show q - 1 + 1 = q by omega, show z + 1 - 1 = z by omega] at s2
      have hc := st_child hT hp hne hpar (by simp only [ne_eq, Prod.mk.injEq, not_and]; omega)
      rw [letters_right hT hq, letters_right hT hp, Bool.not_not] at e1
      rw [letters_right hT hout, letters_right hT hcl, Bool.not_not, s1] at e2
      refine cho_ne _ _ _ (hc.symm.trans ?_)
      simp only at e2
      rw [← e1, ← e2, s2]
  · -- a helix that touches both neighbours
    rintro y z hf hm e1
    have hdist := hf.dist
    have hml := hT.lt hm
    have hbet : ∀ {c : Pair}, c.1 = z → ∀ s ∈ T, y + 1 < s.1 → s.1 < c.1 → (y + 1, z - 1) ∈ up T s := by
      intro c hc s hs h1 h2
      have hs' : s.1 < s.2 := hT.lt hs
      refine mem_up.2 ⟨hm, h1, ?_⟩
      simp only
      have g1 : s.1 ≠ z - 1 := fun e => hT.mixed (i := y + 1) (j := z - 1) (k := s.2) hm (by rw [← e]; exact hs)
      rcases Nat.lt_trichotomy s.2 (z - 1) with h | h | h
      · exact h
      · have := hT.right (i := s.1) (j := y + 1) (k := z - 1) (by rw [← h]; exact hs) hm; omega
      · exact (hT.cross hm (k := s.1) (l := s.2) hs h1 (by omega) h).elim
    rcases kinds hf with ⟨p, q, hp, hzp, hq⟩ | ⟨p, q, hp, hq⟩ | ⟨p, q, hp, hqp, hq⟩
    · -- first helix of the loop, then the helix at `z`
      obtain ⟨hpar, hne⟩ := facing_open hT hf hp hzp hq
      have hmup : (y, p) ∈ up T (y + 1, z - 1) := mem_up.2 ⟨hp, by simp, by simp only; omega⟩
      have hmpar : par T (y + 1, z - 1) = (y, p) := par_eq hT hmup fun c hc => by
        have := (mem_up.1 hc).2.1; simp only at this ⊢; omega
      have hu : up T (y + 1, z - 1) = up T (z, q) := by rw [up_eq hT hm ⟨_, hmup⟩, up_eq hT hq hne, hmpar, hpar]
      have i1 := idx_first hT hp hm rfl (by omega)
      have i2 := idx_next hT hm hu (by simp only; omega) (hbet rfl)
      have i3 := idx_lt (z, q) hq
      have hdeg := hd _ hq
      rw [ite_eq_left hne] at hdeg
      have hc := st_child hT hq hne hpar (by simp only [ne_eq, Prod.mk.injEq, not_and]; omega)
      rw [letters_left hT hq, letters_left hT hp] at e1
      have hc1 := congrArg Prod.fst hc
      simp only at hc1
      rw [i2, i1] at hc1 i3
      have : (sib T (z, q)).card = 2 ∨ (sib T (z, q)).card = 3 := by omega
      rcases this with h | h <;> rw [h, e1] at hc1 <;> simp [cho] at hc1
    · -- three consecutive helices
      have hu := facing_sib hT hf hp hq
      have hpy := hT.lt hp
      have hmu : up T (p, y) = up T (y + 1, z - 1) := by
        ext c
        rw [mem_up, mem_up]
        simp only
        constructor
        · rintro ⟨c1, c2, c3⟩
          have : c ∈ up T (z, q) := by rw [← hu]; exact mem_up.2 ⟨c1, c2, c3⟩
          have g := (mem_up.1 this).2
          have := hT.lt hq
          simp only at g
          exact ⟨c1, by omega, by omega⟩
        · rintro ⟨c1, c2, c3⟩
          have n1 : c.1 ≠ y := fun e => hT.mixed (i := p) (j := y) (k := c.2) hp (by rw [← e]; exact c1)
          have n4 : c.2 ≠ z := fun e => hT.mixed (i := c.1) (j := z) (k := q) (by rw [← e]; exact c1) hq
          refine ⟨c1, ?_, by omega⟩
          rcases Nat.lt_trichotomy c.1 p with h | h | h
          · exact h
          · have := hT.left (i := p) (j := c.2) (k := y) (by rw [← h]; exact c1) hp; omega
          · exact (hT.cross hp (k := c.1) (l := c.2) c1 h (by omega) (by omega)).elim
      have i1 := idx_next hT hp hmu (by simp only; omega) (by
        intro s hs h1 h2
        simp only at h1 h2
        have hs' : s.1 < s.2 := hT.lt hs
        refine mem_up.2 ⟨hp, h1, ?_⟩
        simp only
        have g1 : s.1 ≠ y := fun e => hT.mixed (i := p) (j := y) (k := s.2) hp (by rw [← e]; exact hs)
        rcases Nat.lt_trichotomy s.2 y with h | h | h
        · exact h
        · have := hT.right (i := s.1) (j := p) (k := y) (by rw [← h]; exact hs) hp; omega
        · exact (hT.cross hp (k := s.1) (l := s.2) hs h1 (by omega) h).elim)
      have i2 := idx_next hT hm (hmu.symm.trans hu) (by simp only; omega) (hbet rfl)
      have i3 := idx_lt (z, q) hq
      have hdeg := hd _ hq
      rw [letters_left hT hq, letters_right hT hp, Bool.not_not] at e1
      by_cases hne : (up T (z, q)).Nonempty
      · rw [ite_eq_left hne] at hdeg
        have hne' : (up T (p, y)).Nonempty := by rw [hu]; exact hne
        have hpar := par_congr hT hu hne'
        have pm := (par_spec hne).1
        obtain ⟨_, _, pm3⟩ := mem_up.1 pm
        have pm' : par T (z, q) ∈ up T (p, y) := by rw [hu]; exact pm
        obtain ⟨_, pn2, _⟩ := mem_up.1 pm'
        simp only at pm3 pn2
        have c1 := congrArg Prod.fst (st_child hT hq hne rfl (by
          intro e; have := congrArg Prod.fst e; simp only at this; omega))
        have c2 := congrArg Prod.fst (st_child hT hp hne' hpar (by
          intro e; have := congrArg Prod.snd e; simp only at this; have := hT.lt hq; omega))
        rw [sib_congr hu] at c2
        have k0 : idx T (p, y) = 0 := by omega
        have k2 : idx T (z, q) = 2 := by omega
        have kd : (sib T (z, q)).card = 3 := by omega
        simp only [k2, kd, cho] at c1
        simp only [k0, kd, cho] at c2
        rw [e1] at c1
        rw [c1] at c2
        simp at c2
      · rw [ite_eq_right hne] at hdeg
        have c1 := st_ext hne
        have c2 := st_ext (T := T) (b := (p, y)) (by rw [hu]; exact hne)
        rw [c1, c2] at e1
        have : (idx T (p, y) = 0 ∧ idx T (z, q) = 2) ∨ (idx T (p, y) = 1 ∧ idx T (z, q) = 3) := by omega
        rcases this with ⟨h1, h2⟩ | ⟨h1, h2⟩ <;> rw [h1, h2] at e1 <;> simp [extLab] at e1
    · -- the last two helices of the loop
      obtain ⟨hpar, hne⟩ := facing_close hT hf hp hqp hq
      have hpy := hT.lt hp
      have hmup : (q, z) ∈ up T (y + 1, z - 1) := mem_up.2 ⟨hq, by simp only; omega, by simp only; omega⟩
      have hmpar : par T (y + 1, z - 1) = (q, z) := par_eq hT hmup fun c hc => by
        obtain ⟨c1, c2, c3⟩ := mem_up.1 hc
        simp only at c2 c3 ⊢
        by_contra h
        have hc' : c.1 < c.2 := hT.lt c1
        rcases Nat.lt_trichotomy c.2 z with g | g | g
        · omega
        · have := hT.right (i := c.1) (j := q) (k := z) (by rw [← g]; exact c1) hq; omega
        · exact hT.cross hq (k := c.1) (l := c.2) c1 (by omega) (by omega) g
      have hu : up T (p, y) = up T (y + 1, z - 1) := by rw [up_eq hT hm ⟨_, hmup⟩, up_eq hT hp hne, hmpar, hpar]
      have i1 := idx_next hT hp hu (by simp only; omega) (by
        intro s hs h1 h2
        simp only at h1 h2
        have hs' : s.1 < s.2 := hT.lt hs
        refine mem_up.2 ⟨hp, h1, ?_⟩
        simp only
        have g1 : s.1 ≠ y := fun e => hT.mixed (i := p) (j := y) (k := s.2) hp (by rw [← e]; exact hs)
        rcases Nat.lt_trichotomy s.2 y with h | h | h
        · exact h
        · have := hT.right (i := s.1) (j := p) (k := y) (by rw [← h]; exact hs) hp; omega
        · exact (hT.cross hp (k := s.1) (l := s.2) hs h1 (by omega) h).elim)
      have i2 := idx_last hT hq hm (by omega) (by omega)
      have hdeg := hd _ hp
      rw [ite_eq_left hne] at hdeg
      rw [← sib_congr hu] at i2
      have hc := st_child hT hp hne hpar (by simp only [ne_eq, Prod.mk.injEq, not_and]; omega)
      rw [letters_right hT hq, letters_right hT hp, Bool.not_not] at e1
      have hc1 := congrArg Prod.fst hc
      simp only at hc1
      rw [← e1] at hc1
      have : (idx T (p, y) = 0 ∧ (sib T (p, y)).card = 2) ∨ (idx T (p, y) = 1 ∧ (sib T (p, y)).card = 3) := by omega
      rcases this with ⟨h1, h2⟩ | ⟨h1, h2⟩ <;> rw [h1, h2] at hc1 <;> simp [cho] at hc1

end Build
end Canonical
end Tier1
