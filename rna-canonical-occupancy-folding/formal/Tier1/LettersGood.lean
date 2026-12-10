/-
The word of `Letters.lean` satisfies the local conditions of `Good.lean`.

`letters_good`: for every canonical structure whose loops fit the rule, the letters `ltr` have no conflict.  Together with `Good.unique` the
target is the only canonical structure that pairs all letters `C`, `G`, `U` of its word.
Author: Pomirleanu Vlad-Andrei
-/
import Tier1.Letters
set_option autoImplicit false
namespace Tier1
namespace Canonical
open Finset RNA

variable {T : Finset Pair} {t : Bool} {y z : ℕ}

/-! ## The three kinds of facing sites -/

theorem Face.kinds (hT : Nest T) (hf : Face T y z) : (∃ p q, (y, p) ∈ T ∧ z < p ∧ (z, q) ∈ T) ∨ (∃ p q, (p, y) ∈ T ∧ (z, q) ∈ T) ∨
    (∃ p q, (p, y) ∈ T ∧ q < p ∧ (q, z) ∈ T) := by
  have hd := hf.lt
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

theorem Face.facing (hf : Face T y z) (h : y + 2 ≤ z) : Facing T y z := ⟨h, hf.fst, hf.snd, hf.ne, hf.inner⟩

theorem Face.open (hT : Nest T) (hf : Face T y z) {p q : ℕ} (hp : (y, p) ∈ T) (hzp : z < p) (hq : (z, q) ∈ T) :
    par T (z, q) = (y, p) ∧ (up T (z, q)).Nonempty := by
  have hd := hf.lt
  by_cases h : y + 2 ≤ z
  · exact facing_open hT (hf.facing h) hp hzp hq
  · obtain rfl : z = y + 1 := by omega
    obtain ⟨g1, g2, _⟩ := before_open (c := (y + 1, q)) (q := p) hT hq (by simp only; omega) hp
    exact ⟨g2, g1⟩

theorem Face.close (hT : Nest T) (hf : Face T y z) {p q : ℕ} (hp : (p, y) ∈ T) (hqp : q < p) (hq : (q, z) ∈ T) :
    par T (p, y) = (q, z) ∧ (up T (p, y)).Nonempty := by
  have hd := hf.lt
  by_cases h : y + 2 ≤ z
  · exact facing_close hT (hf.facing h) hp hqp hq
  · obtain rfl : z = y + 1 := by omega
    obtain ⟨g1, g2, _⟩ := after_close (c := (p, y)) (q := q) hT hp hq
    exact ⟨g2, g1⟩

theorem Face.sib (hT : Nest T) (hf : Face T y z) {p q : ℕ} (hp : (p, y) ∈ T) (hq : (z, q) ∈ T) : up T (p, y) = up T (z, q) := by
  have hd := hf.lt
  by_cases h : y + 2 ≤ z
  · exact facing_sib hT (hf.facing h) hp hq
  · obtain rfl : z = y + 1 := by omega
    exact (after_open (c := (p, y)) (q := q) hT hp hq).1

theorem Face.headL (hT : Nest T) (hf : Face T y z) {p q : ℕ} (hp : (p, y) ∈ T) (hq : (z, q) ∈ T) : Head T p y := by
  have hd := hf.lt
  have hpy := hT.lt hp
  refine ⟨hp, fun ⟨h1, h2⟩ => ?_⟩
  by_cases h : y + 1 = z
  · rw [h] at h2; exact hT.mixed h2 hq
  · obtain ⟨r, r1, r2, hr | hr⟩ := hf.inner (y + 1) (by omega) (by omega) ⟨_, Or.inr h2⟩
    · exact hT.mixed h2 hr
    · have := hT.right h2 hr; omega

theorem Face.headR (hT : Nest T) (hf : Face T y z) {p q : ℕ} (hp : (p, y) ∈ T) (hq : (z, q) ∈ T) : Head T z q := by
  have hd := hf.lt
  have hzq := hT.lt hq
  refine ⟨hq, fun ⟨h1, h2⟩ => ?_⟩
  by_cases h : y + 1 = z
  · rw [show z - 1 = y by omega] at h2; exact hT.mixed hp h2
  · obtain ⟨r, r1, r2, hr | hr⟩ := hf.inner (z - 1) (by omega) (by omega) ⟨_, Or.inl h2⟩
    · have := hT.left h2 hr; omega
    · exact hT.mixed hr h2

/-! ## The conditions for each kind -/

section Cases
variable (hT : Nest T) (cT : Canon T) (hF : LoopsFit T t)
include hT cT hF

theorem chk_at {c : Pair} (h : Head T c.1 c.2) : chk t (clo T t c) (kinds T c) (gaps T c) (labs T t c) = true :=
  (loops_ok hT cT hF _ c h.1 rfl).1 h

theorem len_at {c : Pair} (h : Head T c.1 c.2) : (labs T t c).length = (Canonical.sib T c).card := by
  rw [(chk_spec (chk_at hT cT hF h)).1, kinds_length]

theorem one_at {c : Pair} (h : Head T c.1 c.2) : one t (clo T t c) (kinds T c) (gaps T c) (labs T t c) (idx T c) = true :=
  ((chk_spec (chk_at hT cT hF h)).2.2 _ (by rw [len_at hT cT hF h]; exact idx_lt c h.1)).1

/-- A helix and the closing helix of its loop. -/
theorem closed_at {c : Pair} (h : Head T c.1 c.2) (hne : (up T c).Nonempty) :
    ¬ (ltr T t c.1 = (ltr T t (par T c).1).comp ∧ ltr T t (c.1 + 1) = (ltr T t ((par T c).1 - 1)).comp) ∧
    (strong (ltr T t c.1) = false → ltr T t (c.1 + 1) ≠ (ltr T t (par T c).1).comp) := by
  obtain ⟨k1, k2, k3⟩ := clo_spec (t := t) hT cT h hne
  have h1 := one_at hT cT hF h
  rw [k1] at h1
  obtain ⟨g1, g2⟩ := one_closed h1
  obtain ⟨l1, l2⟩ := ltr_lab (t := t) hT cT h h.1 rfl
  have l1 : ltr T t c.1 = (lab (labs T t c) (idx T c)).1 := l1
  have l2 : ltr T t (c.1 + 1) = (lab (labs T t c) (idx T c)).2 := l2
  rw [k2, k3] at g1
  rw [k2] at g2
  rw [l1, l2]
  exact ⟨fun ⟨e1, e2⟩ => g1 (Prod.ext e1 e2), g2⟩

/-- Two helices on the same loop. -/
theorem sib_at (hf : Face T y z) {p q : ℕ} (hp : (p, y) ∈ T) (hq : (z, q) ∈ T) :
    (t = true ∨ y + 2 ≤ z → ¬ (ltr T t p = ltr T t z ∧ ltr T t (p + 1) = ltr T t (z + 1))) ∧
    (ltr T t z = .A → ltr T t p ≠ ltr T t (z + 1) ∧ (ltr T t p = .U → ltr T t (p + 1) ≠ ltr T t (z + 1))) ∧
    (ltr T t p = .U → ltr T t z ≠ ltr T t (p + 1)) ∧
    (¬ Paired T (y + 1) → ltr T t z = .U → ltr T t (z + 1) ≠ ltr T t p) ∧
    (¬ Paired T (z - 1) → ltr T t p = .A → ltr T t (p + 1) ≠ ltr T t z) := by
  have hd := hf.lt
  have hpy := hT.lt hp
  have hu := hf.sib hT hp hq
  have h1 : Head T p y := hf.headL hT hp hq
  have h2 : Head T z q := hf.headR hT hp hq
  have hi := idx_mono hp hu (by simp only; omega)
  have hl := len_at hT cT hF (c := (z, q)) h2
  have h3 := ((chk_spec (chk_at hT cT hF (c := (z, q)) h2)).2.2 (idx T (z, q)) (by rw [hl]; exact idx_lt _ hq)).2 _ hi
  obtain ⟨a1, a2, a3, a4, a5⟩ := two_spec h3
  obtain ⟨l1, l2⟩ := ltr_lab (t := t) (c := (z, q)) (d := (p, y)) hT cT h2 hp hu
  obtain ⟨l3, l4⟩ := ltr_lab (t := t) (c := (z, q)) (d := (z, q)) hT cT h2 hq rfl
  simp only at l1 l2 l3 l4
  rw [l1, l2, l3, l4]
  refine ⟨fun g ⟨e1, e2⟩ => a1 ?_ (Prod.ext e1 e2), a2, a3, fun g => a4 ?_, fun g => a5 ?_⟩
  · rcases g with g | g
    · exact Or.inl g
    · right
      by_contra g'
      simp only [not_or, not_not, Bool.not_eq_true] at g'
      obtain ⟨c1, r, hr | hr⟩ := (bit_before hT hq).1 g'.2
      · have := (before_open hT hq c1 hr).2.2; omega
      · obtain ⟨c2, c3⟩ := before_close hT hq c1 hr
        have := idx_inj hT hr hp (c2.trans hu.symm) (by omega)
        have := congrArg Prod.snd this
        simp only at this; omega
  · have := (bit_gaps hT hp).2 g
    rw [gaps_congr hu] at this; exact this
  · rw [← Bool.not_eq_false]
    intro g'
    exact g ((bit_before hT hq).1 g').2

/-- Complementary neighbours in a strand occur only in short helices, and their inner loop starts and ends with suitable letters. -/
theorem window (ht : t = true) {i j : ℕ} (ha : (i, j) ∈ T) (hb : (i + 1, j - 1) ∈ T) (hc : ltr T t (i + 1) = (ltr T t i).comp) :
    (1 ≤ i → ltr T t (i + 2) ≠ (ltr T t (i - 1)).comp) ∧ ltr T t (j + 1) ≠ (ltr T t (j - 2)).comp := by
  have hlt := hT.lt hb
  have s1 := sp_stack (t := t) hT ha hb
  by_cases hh : Head T i j
  · have o1 := one_at hT cT hF (c := (i, j)) hh
    obtain ⟨l1, l2⟩ := ltr_lab (t := t) (c := (i, j)) (d := (i, j)) hT cT hh ha rfl
    simp only at l1 l2
    have e : (lab (labs T t (i, j)) (idx T (i, j))).2 = (lab (labs T t (i, j)) (idx T (i, j))).1.comp := by rw [← l1, ← l2]; exact hc
    have hK : bit (Canonical.kinds T (i, j)) (idx T (i, j)) = false := by
      rw [Bool.eq_false_iff]; intro g
      exact (one_long o1 g).2 ht e
    have hS : ¬ Long T (i, j) := fun g => by rw [(bit_kinds hT ha).2 g] at hK; exact absurd hK (by decide)
    unfold Long at hS
    simp only [not_or, not_not] at hS
    have hO : Opens T (i + 1, j - 1) := by
      refine ⟨fun g => hS.1 ?_, ?_⟩
      · simp only at g; rw [show j - 2 = j - 1 - 1 by omega]; exact g
      · exact hS.2
    obtain ⟨c, c1, c2, c3⟩ := open_child hT hb hO
    have k := chk_at hT cT hF c1
    have hl := len_at hT cT hF c1
    obtain ⟨_, k1, _⟩ := chk_spec k
    obtain ⟨m1, _, _⟩ := clo_spec (t := t) hT cT c1 c2
    rw [m1] at k1
    unfold ends at k1
    simp only [Bool.and_eq_true, Bool.not_eq_true', beq_eq_false_iff_ne] at k1
    rw [← first_site hT cT c1 c2, ← last_site hT cT c1 c2 hl, c3, s1, sp_head (b := (i, j)) hT hh] at k1
    obtain ⟨n1, n2⟩ := k1
    have f : ∀ x, forb t (lab (labs T t (i, j)) (idx T (i, j))) x = some x.comp := by
      intro x; unfold forb; rw [e]; simp [ht]
    have n1 : forb t (lab (labs T t (i, j)) (idx T (i, j))) (lft (clo T t (i, j)) (gaps T (i, j)) (labs T t (i, j)) (idx T (i, j))) ≠
      some (ltr T t (i + 1 + 1)) := n1
    have n2 : forb t (lab (labs T t (i, j)) (idx T (i, j))) (rgt (clo T t (i, j)) (gaps T (i, j)) (labs T t (i, j)) (idx T (i, j))) ≠
      some (ltr T t (j - 1 - 1)) := n2
    rw [f, ← rgt_eq (c := (i, j)) hT cT hh (len_at hT cT hF (c := (i, j)) hh)] at n2
    refine ⟨fun h1 g => ?_, fun g => n2 ?_⟩
    · rw [f, ← lft_eq (c := (i, j)) hT cT hh h1] at n1
      refine n1 ?_
      rw [show i + 1 + 1 = i + 2 by omega, g]
    · simp only
      rw [g, Nucleotide.comp_comp, show j - 1 - 1 = j - 2 by omega]
  · exfalso
    have k1 : 1 ≤ i ∧ (i - 1, j + 1) ∈ T := by by_contra g; exact hh ⟨ha, g⟩
    -- the pair inside belongs to the tail of a long helix
    have k2 := (loops_ok hT cT hF _ _ hb rfl).2.1 ⟨by simp only; omega, by
      simp only; rw [show i + 1 - 1 = i by omega, show j - 1 + 1 = j by omega]; exact ha, by
      simp only; rw [show i + 1 - 2 = i - 1 by omega, show j - 1 + 2 = j + 1 by omega]; exact k1.2⟩
    have k3 := k2.2.2.2.2.2 ht
    refine k3 ?_
    have e1 : (sp T t (i + 1, j - 1)).prv = ltr T t i := by rw [s1, ltr_left hT ha]; rfl
    have e2 : (sp T t (i + 1, j - 1)).cur = ltr T t (i + 1) := (ltr_left hT hb).symm
    rw [e1, e2, hc, Nucleotide.comp_comp]

/-- **The letters have no conflict.** -/
theorem letters_good : Good T (t = true) (ltr T t) where
  unp := fun _ h => ltr_unpaired h
  cmp := fun _ _ h => ltr_right hT h
  weak := by
    intro i j h hw
    by_cases hh : Head T i j
    · left
      have o1 := one_at hT cT hF (c := (i, j)) hh
      obtain ⟨l1, l2⟩ := ltr_lab (t := t) (c := (i, j)) (d := (i, j)) hT cT hh h rfl
      simp only at l1 l2
      have hK : bit (Canonical.kinds T (i, j)) (idx T (i, j)) = false := by
        rw [Bool.eq_false_iff]; intro g
        have := (one_long o1 g).1
        rw [← l1, hw] at this; exact absurd this (by decide)
      refine ⟨hh.inner cT, by rw [l2]; exact (one_short o1 hK).1, fun g => ?_, hh.2⟩
      rw [(bit_kinds hT h).2 (Or.inl g)] at hK; exact absurd hK (by decide)
    · right
      have k1 : 1 ≤ i ∧ (i - 1, j + 1) ∈ T := by by_contra g; exact hh ⟨h, g⟩
      have e : ((i - 1 + 1, j + 1 - 1) : Pair) = (i, j) := by rw [show i - 1 + 1 = i by omega, show j + 1 - 1 = j by omega]
      have hc : Head T (i - 1) (j + 1) := by
        refine ⟨k1.2, fun ⟨g1, g2⟩ => ?_⟩
        have := ((loops_ok hT cT hF _ _ h rfl).2.1 ⟨by simp only; omega, k1.2, by
          simp only; rw [show i - 2 = i - 1 - 1 by omega]; exact g2⟩).1
        rw [← ltr_left hT h, hw] at this; exact absurd this (by decide)
      have o1 := one_at hT cT hF (c := (i - 1, j + 1)) hc
      obtain ⟨l1, l2⟩ := ltr_lab (t := t) (c := (i - 1, j + 1)) (d := (i - 1, j + 1)) hT cT hc k1.2 rfl
      simp only at l1 l2
      rw [show i - 1 + 1 = i by omega] at l2
      have hK : bit (Canonical.kinds T (i - 1, j + 1)) (idx T (i - 1, j + 1)) = true := by
        rw [← Bool.not_eq_false]; intro g
        have := (one_short o1 g).1
        rw [← l2, hw] at this; exact absurd this (by decide)
      have hL := (bit_kinds hT k1.2).1 hK
      refine ⟨k1.1, k1.2, by rw [l1]; exact (one_long o1 hK).1, ?_⟩
      unfold Long at hL
      simp only at hL
      rw [show i - 1 + 2 = i + 1 by omega, show j + 1 - 2 = j - 1 by omega, show i - 1 + 1 = i by omega, show j + 1 - 1 = j by omega] at hL
      rcases hL with g | g
      · refine Or.inl ⟨g, ?_⟩
        have s1 := sp_stack (t := t) hT k1.2 (by rw [e]; exact h)
        rw [e] at s1
        rw [ltr_left hT g, sp_stack hT h g, s1, sp_head (b := (i - 1, j + 1)) hT hc, l1]
        have : strong (lab (labs T t (i - 1, j + 1)) (idx T (i - 1, j + 1))).2 = false := by rw [← l2]; exact hw
        unfold first PS.next
        simp [this]
      · refine Or.inr fun p p1 p2 p3 => g ?_
        obtain ⟨q, hq | hq⟩ := p3
        · have g1 := hT.lt hq
          refine ⟨_, hq, p1, ?_⟩
          rcases Nat.lt_trichotomy q j with g' | g' | g'
          · exact g'
          · subst g'; have := hT.right h hq; omega
          · exact (hT.cross h hq p1 p2 g').elim
        · have g1 := hT.lt hq
          refine ⟨_, hq, ?_, p2⟩
          rcases Nat.lt_trichotomy i q with g' | g' | g'
          · exact g'
          · subst g'; have := hT.left h hq; omega
          · exact (hT.cross hq h g' p1 p2).elim
  touch := by
    intro i j hh h1
    have := one_touch (one_at hT cT hF (c := (i, j)) hh)
    rw [← rgt_eq (c := (i, j)) hT cT hh (len_at hT cT hF (c := (i, j)) hh), ← lft_eq (c := (i, j)) hT cT hh h1] at this
    exact this
  label := by
    intro y z hf hs hy e1 e2
    have hd := hf.lt
    rcases hf.kinds hT with ⟨p, q, hp, hzp, hq⟩ | ⟨p, q, hp, hq⟩ | ⟨p, q, hp, hqp, hq⟩
    · obtain ⟨o1, o2⟩ := hf.open hT hp hzp hq
      by_cases hh : Head T z q
      · refine (closed_at hT cT hF (c := (z, q)) hh o2).1 ?_
        rw [o1]; exact ⟨e1, e2⟩
      · have k1 : 1 ≤ z ∧ (z - 1, q + 1) ∈ T := by by_contra g; exact hh ⟨hq, g⟩
        have g := (before_open (c := (z, q)) hT hq k1.1 k1.2).2.1
        rw [o1] at g
        have g1 : y = z - 1 := congrArg Prod.fst g
        have g2 : p = q + 1 := congrArg Prod.snd g
        have ht : t = true := hs.resolve_right (by omega)
        obtain rfl : z = y + 1 := by omega
        obtain rfl : q = p - 1 := by omega
        exact (window hT cT hF ht hp hq e1).1 hy e2
    · have g := (sib_at hT cT hF hf hp hq).1 hs
      have hh := hf.headL hT hp hq
      refine g ⟨?_, ?_⟩
      · rw [e1, ltr_right hT hp, Nucleotide.comp_comp]
      · rw [e2, ltr_in hT cT hh, Nucleotide.comp_comp]
    · obtain ⟨o1, o2⟩ := hf.close hT hp hqp hq
      have c1 := ltr_right (t := t) hT hp
      have c2 := ltr_right (t := t) hT hq
      by_cases hh : Head T p y
      · have k := (par_opens (c := (p, y)) hT hh o2).2
        rw [o1] at k
        have k1 := k.out cT hq
        have c3 := ltr_right (t := t) hT k1.2
        refine (closed_at hT cT hF (c := (p, y)) hh o2).1 ?_
        rw [o1]
        simp only
        constructor
        · rw [← c2, e1, c1, Nucleotide.comp_comp]
        · simp only at c3
          rw [← c3, e2, ltr_in hT cT hh, Nucleotide.comp_comp]
      · have k1 : 1 ≤ p ∧ (p - 1, y + 1) ∈ T := by by_contra g; exact hh ⟨hp, g⟩
        have g := (before_open (c := (p, y)) hT hp k1.1 k1.2).2.1
        rw [o1] at g
        have g1 : q = p - 1 := congrArg Prod.fst g
        have g2 : z = y + 1 := congrArg Prod.snd g
        have ht : t = true := hs.resolve_right (by omega)
        obtain rfl : p = q + 1 := by omega
        subst g2
        have hc : ltr T t (q + 1) = (ltr T t q).comp := by rw [← c2, e1, c1, Nucleotide.comp_comp]
        refine (window hT cT hF ht hq (by simpa using hp) hc).2 ?_
        rw [e2]; rfl
  passR := by
    intro y z q hf hh hA e
    rcases hf.kinds hT with ⟨p, r, hp, hzp, hr⟩ | ⟨p, r, hp, hr⟩ | ⟨p, r, hp, hqp, hr⟩
    · obtain ⟨o1, o2⟩ := hf.open hT hp hzp hh.1
      refine (closed_at hT cT hF (c := (z, q)) hh o2).2 (by simp only; rw [hA]; rfl) ?_
      rw [o1]; exact e
    · refine ((sib_at hT cT hF hf hp hr).2.1 hA).1 ?_
      rw [e, ltr_right hT hp, Nucleotide.comp_comp]
    · exact hT.mixed hr hh.1
  passL := by
    intro y z p hf hh hA e
    have hU : ltr T t p = .U := by
      have := ltr_right (t := t) hT hh.1; rw [hA] at this
      cases h1 : ltr T t p <;> rw [h1] at this <;> simp at this ⊢
    have e' : ltr T t (p + 1) = ltr T t z := by
      have := ltr_in (t := t) hT cT hh; rw [e] at this
      rw [← Nucleotide.comp_comp (ltr T t (p + 1)), ← this, Nucleotide.comp_comp]
    rcases hf.kinds hT with ⟨r, q, hr, hzp, hq⟩ | ⟨r, q, hr, hq⟩ | ⟨r, q, hr, hqp, hq⟩
    · exact hT.mixed hh.1 hr
    · exact (sib_at hT cT hF hf hh.1 hq).2.2.1 hU e'.symm
    · have hrp := hT.right hr hh.1
      subst hrp
      obtain ⟨o1, o2⟩ := hf.close hT hh.1 hqp hq
      refine (closed_at hT cT hF (c := (r, y)) hh o2).2 (by simp only; rw [hU]; rfl) ?_
      rw [o1]
      simp only
      rw [e', ltr_right hT hq]
  passB := by
    intro y z p q hf h1 h2 hA hB e
    have hU : ltr T t p = .U := by
      have := ltr_right (t := t) hT h1.1; rw [hA] at this
      cases h1 : ltr T t p <;> rw [h1] at this <;> simp at this ⊢
    refine ((sib_at hT cT hF hf h1.1 h2.1).2.1 hB).2 hU ?_
    rw [e, ltr_in hT cT h1, Nucleotide.comp_comp]
  gapL := by
    intro y z q hf hh hg hU e
    rcases hf.kinds hT with ⟨p, r, hp, hzp, hr⟩ | ⟨p, r, hp, hr⟩ | ⟨p, r, hp, hqp, hr⟩
    · obtain ⟨o1, o2⟩ := hf.open hT hp hzp hh.1
      refine (closed_at hT cT hF (c := (z, q)) hh o2).2 (by simp only; rw [hU]; rfl) ?_
      rw [o1]; exact e
    · refine (sib_at hT cT hF hf hp hr).2.2.2.1 hg hU ?_
      rw [e, ltr_right hT hp, Nucleotide.comp_comp]
    · exact hT.mixed hr hh.1
  gapR := by
    intro y z p hf hh hg hU e
    have hA : ltr T t p = .A := by
      have := ltr_right (t := t) hT hh.1; rw [hU] at this
      cases h1 : ltr T t p <;> rw [h1] at this <;> simp at this ⊢
    have e' : ltr T t (p + 1) = ltr T t z := by
      have := ltr_in (t := t) hT cT hh; rw [e] at this
      rw [← Nucleotide.comp_comp (ltr T t (p + 1)), ← this, Nucleotide.comp_comp]
    rcases hf.kinds hT with ⟨r, q, hr, hzp, hq⟩ | ⟨r, q, hr, hq⟩ | ⟨r, q, hr, hqp, hq⟩
    · exact hT.mixed hh.1 hr
    · exact (sib_at hT cT hF hf hh.1 hq).2.2.2.2 hg hA e'
    · have hrp := hT.right hr hh.1
      subst hrp
      obtain ⟨o1, o2⟩ := hf.close hT hh.1 hqp hq
      refine (closed_at hT cT hF (c := (r, y)) hh o2).2 (by simp only; rw [hA]; rfl) ?_
      rw [o1]
      simp only
      rw [e', ltr_right hT hq]

end Cases
end Canonical
end Tier1
