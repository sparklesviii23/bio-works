/-
Uniqueness of canonical folds for words over four letters.

`Good T t w` lists the local conditions on the letters `w` of a target `T`: unpaired sites carry `A`, pairs are Watson-Crick, and helix ends on
the same loop have different labels, also if a rival passes over an unpaired or released `A`.  `Good.unique`: a canonical structure that pairs all
letters `C`, `G`, `U` with complementary letters is equal to the target.  The proposition `t` allows pairs of neighbouring sites (minimum span 0).
Author: Pomirleanu Vlad-Andrei
-/
import Tier1.Labels
import Tier1.Rule
set_option autoImplicit false
namespace Tier1
namespace Canonical
open Finset RNA

/-- Two paired sites with only complete helices between them. -/
structure Face (T : Finset Pair) (y z : ℕ) : Prop where
  lt : y < z
  fst : Paired T y
  snd : Paired T z
  ne : (y, z) ∉ T
  inner : ∀ p, y < p → p < z → Paired T p → ∃ q, y < q ∧ q < z ∧ ((p, q) ∈ T ∨ (q, p) ∈ T)

/-- The outermost pair of a helix. -/
def Head (T : Finset Pair) (i j : ℕ) : Prop := (i, j) ∈ T ∧ ¬ (1 ≤ i ∧ (i - 1, j + 1) ∈ T)

/-- A weak pair at the outer end of a helix with exactly two pairs. -/
def WeakFirst (T : Finset Pair) (w : ℕ → Nucleotide) (i j : ℕ) : Prop :=
  (i + 1, j - 1) ∈ T ∧ strong (w (i + 1)) = true ∧ (i + 2, j - 2) ∉ T ∧ ¬ (1 ≤ i ∧ (i - 1, j + 1) ∈ T)

/-- A weak pair as the second pair of a helix. -/
def WeakSecond (T : Finset Pair) (w : ℕ → Nucleotide) (i j : ℕ) : Prop :=
  1 ≤ i ∧ (i - 1, j + 1) ∈ T ∧ strong (w (i - 1)) = true ∧
    (((i + 1, j - 1) ∈ T ∧ w (i + 1) = w (i - 1)) ∨ ∀ p, i < p → p < j → ¬ Paired T p)

/-- The local conditions on the letters. -/
structure Good (T : Finset Pair) (t : Prop) (w : ℕ → Nucleotide) : Prop where
  unp : ∀ p, ¬ Paired T p → w p = .A
  cmp : ∀ i j, (i, j) ∈ T → w j = (w i).comp
  weak : ∀ i j, (i, j) ∈ T → strong (w i) = false → WeakFirst T w i j ∨ WeakSecond T w i j
  touch : ∀ i j, Head T i j → 1 ≤ i → w (j + 1) ≠ (w (i - 1)).comp
  label : ∀ y z, Face T y z → t ∨ y + 2 ≤ z → 1 ≤ y → w z = (w y).comp → w (z + 1) ≠ (w (y - 1)).comp
  passR : ∀ y z q, Face T y z → Head T z q → w z = .A → w (z + 1) ≠ (w y).comp
  passL : ∀ y z p, Face T y z → Head T p y → w y = .A → w (y - 1) ≠ (w z).comp
  passB : ∀ y z p q, Face T y z → Head T p y → Head T z q → w y = .A → w z = .A → w (z + 1) ≠ (w (y - 1)).comp
  gapL : ∀ y z q, Face T y z → Head T z q → ¬ Paired T (y + 1) → w z = .U → w (z + 1) ≠ (w y).comp
  gapR : ∀ y z p, Face T y z → Head T p y → ¬ Paired T (z - 1) → w y = .U → w (y - 1) ≠ (w z).comp

theorem strong_comp (x : Nucleotide) : strong x.comp = strong x := by cases x <;> rfl
theorem strong_ne_A {x : Nucleotide} (h : strong x = true) : x ≠ .A := by rintro rfl; exact absurd h (by decide)
theorem strong_ne_U {x : Nucleotide} (h : strong x = true) : x ≠ .U := by rintro rfl; exact absurd h (by decide)

section Core
variable {T : Finset Pair} {t : Prop} {w : ℕ → Nucleotide} {y z : ℕ}

/-- The situation around a pair `(y, z)` of minimal span that is not a pair of the target. -/
structure Conflict (T : Finset Pair) (t : Prop) (w : ℕ → Nucleotide) (y z : ℕ) : Prop where
  lt : y < z
  span : t ∨ y + 2 ≤ z
  ne : (y, z) ∉ T
  cmp : w z = (w y).comp
  inner : ∀ p, y < p → p < z → w p ≠ .A → ∃ q, y < q ∧ q < z ∧ ((p, q) ∈ T ∨ (q, p) ∈ T)
  supp : ∀ i j, (i, j) ∈ T → y < i → j < z → (i + 1, j - 1) ∈ T ∨ (i = y + 1 ∧ z = j + 1) ∨ (y + 1 < i ∧ j + 1 < z ∧ (i - 1, j + 1) ∈ T)
  stack : (y + 1, z - 1) ∈ T ∨ (1 ≤ y ∧ w (z + 1) = (w (y - 1)).comp)

/-- The partner of an inner site with a letter different from `A`. -/
theorem Conflict.left (hT : Nest T) (h : Conflict T t w y z) {p q : ℕ} (hp : (p, q) ∈ T) (h1 : y < p) (h2 : p < z) (h3 : w p ≠ .A) : q < z := by
  obtain ⟨r, r1, r2, hr | hr⟩ := h.inner p h1 h2 h3
  · rw [hT.left hp hr]; exact r2
  · exact (hT.mixed hr hp).elim

theorem Conflict.right (hT : Nest T) (h : Conflict T t w y z) {p q : ℕ} (hp : (p, q) ∈ T) (h1 : y < q) (h2 : q < z) (h3 : w q ≠ .A) : y < p := by
  obtain ⟨r, r1, r2, hr | hr⟩ := h.inner q h1 h2 h3
  · exact (hT.mixed hp hr).elim
  · rw [hT.right hp hr]; exact r1

/-- A pair that starts inside and ends at `z` or behind it: its start is the last site before `z`. -/
theorem Conflict.openR (hT : Nest T) (hg : Good T t w) (h : Conflict T t w y z) {p s : ℕ} (hp : (p, s) ∈ T) (h1 : y < p) (h2 : p < z) (h3 : z ≤ s) :
    p + 1 = z ∧ w p = .A ∧ Head T p s ∧ strong (w z) = true := by
  have hA : w p = .A := by
    by_contra h4; have := h.left hT hp h1 h2 h4; omega
  have hU : w s = .U := by rw [hg.cmp p s hp, hA]; rfl
  rcases hg.weak p s hp (by rw [hA]; rfl) with ⟨a1, a2, a3, a4⟩ | ⟨b0, b1, b2, b3⟩
  · by_cases e : p + 1 = z
    · exact ⟨e, hA, ⟨hp, a4⟩, by rw [← e]; exact a2⟩
    · exfalso
      have g := h.left hT a1 (by omega) (by omega) (strong_ne_A a2)
      obtain rfl : s = z := by omega
      rcases h.supp (p + 1) (s - 1) a1 (by omega) (by omega) with g1 | g1 | g1
      · exact a3 g1
      · omega
      · omega
  · exfalso
    have c1 : p - 1 = y := by
      by_contra e
      have := h.left hT b1 (by omega) (by omega) (strong_ne_A b2); omega
    rw [c1] at b2 b3
    have c2 : strong (w z) = true := by rw [h.cmp, strong_comp]; exact b2
    have c3 : s ≠ z := by rintro rfl; exact strong_ne_U c2 hU
    rcases b3 with ⟨b3, b4⟩ | b3
    · rcases Nat.lt_or_ge (p + 1) z with e | e
      · have := h.left hT b3 (by omega) e (by rw [b4]; exact strong_ne_A b2); omega
      · have e : p + 1 = z := by omega
        rw [e, h.cmp] at b4
        exact Nucleotide.comp_ne_self _ b4
    · exact strong_ne_A c2 (hg.unp z (b3 z h2 (by omega)))

/-- A pair that ends inside and starts at `y` or before it: its end is the first site behind `y`. -/
theorem Conflict.openL (hT : Nest T) (hg : Good T t w) (h : Conflict T t w y z) {p s : ℕ} (hp : (s, p) ∈ T) (h1 : y < p) (h2 : p < z) (h3 : s ≤ y) :
    p = y + 1 ∧ w p = .A ∧ Head T s p ∧ strong (w y) = true := by
  have hA : w p = .A := by
    by_contra h4; have := h.right hT hp h1 h2 h4; omega
  have hU : w s = .U := by
    have := hg.cmp s p hp; rw [hA] at this
    cases hs : w s <;> rw [hs] at this <;> simp at this ⊢
  have hcy : w y = (w z).comp := by rw [h.cmp, Nucleotide.comp_comp]
  rcases hg.weak s p hp (by rw [hU]; rfl) with ⟨a1, a2, a3, a4⟩ | ⟨b0, b1, b2, b3⟩
  · have a5 : strong (w (p - 1)) = true := by rw [hg.cmp _ _ a1, strong_comp]; exact a2
    by_cases e : p = y + 1
    · exact ⟨e, hA, ⟨hp, a4⟩, by rw [show y = p - 1 by omega]; exact a5⟩
    · exfalso
      have g := h.right hT a1 (by omega) (by omega) (strong_ne_A a5)
      obtain rfl : s = y := by omega
      rcases h.supp (s + 1) (p - 1) a1 (by omega) (by omega) with g1 | g1 | g1
      · exact a3 g1
      · omega
      · omega
  · exfalso
    have b5 : w (p + 1) = (w (s - 1)).comp := hg.cmp _ _ b1
    have c1 : p + 1 = z := by
      by_contra e
      have := h.right hT b1 (by omega) (by omega) (by rw [b5]; exact strong_ne_A (by rw [strong_comp]; exact b2)); omega
    rw [c1] at b5
    have c2 : w y = w (s - 1) := by rw [hcy, b5, Nucleotide.comp_comp]
    have c3 : s ≠ y := by rintro rfl; exact strong_ne_U b2 (by rw [← c2]; exact hU)
    rcases b3 with ⟨b3, b4⟩ | b3
    · have b6 := hg.cmp _ _ b3
      rw [b4] at b6
      rcases Nat.lt_or_ge y (p - 1) with e | e
      · have := h.right hT b3 e (by omega) (by rw [b6]; exact strong_ne_A (by rw [strong_comp]; exact b2)); omega
      · rw [show p - 1 = y by omega, c2] at b6
        exact Nucleotide.comp_ne_self _ b6.symm
    · exact strong_ne_A b2 (by rw [← c2]; exact hg.unp y (b3 y (by omega) h1))

theorem strong_paired (hg : Good T t w) {p : ℕ} (h : strong (w p) = true) : Paired T p := by
  by_contra h1; exact strong_ne_A h (hg.unp p h1)

/-- `y` is unpaired. -/
theorem Conflict.gapY (hT : Nest T) (hg : Good T t w) (h : Conflict T t w y z) (hy : ¬ Paired T y) : False := by
  have hA := hg.unp y hy
  have hU : w z = .U := by rw [h.cmp, hA]; rfl
  have hlt := h.lt
  -- no pair leaves the interval
  have e1 : ∀ {p s}, (p, s) ∈ T → y < p → p < z → s < z := by
    intro p s hp h1 h2
    by_contra h3
    exact strong_ne_U (h.openR hT hg hp h1 h2 (by omega)).2.2.2 hU
  have e2 : ∀ {p s}, (s, p) ∈ T → y < p → p < z → y < s := by
    intro p s hp h1 h2
    by_contra h3
    exact strong_ne_A (h.openL hT hg hp h1 h2 (by omega)).2.2.2 hA
  have hz : Paired T z := by
    by_contra h1; rw [hg.unp z h1] at hU; exact absurd hU (by decide)
  obtain ⟨s, hs | hs⟩ := hz
  · have hzs := hT.lt hs
    have hh : Head T z s := by
      refine ⟨hs, fun ⟨_, g⟩ => ?_⟩
      rcases Nat.lt_or_ge y (z - 1) with e | e
      · have := e1 g e (by omega); omega
      · exact hy ⟨_, Or.inl (by rw [show y = z - 1 by omega]; exact g)⟩
    rcases hg.weak z s hs (by rw [hU]; rfl) with ⟨a1, a2, _, _⟩ | ⟨b0, b1, _⟩
    · rcases h.stack with g | ⟨g1, g2⟩
      · refine hg.touch (y + 1) (z - 1) ⟨g, fun ⟨_, g'⟩ => ?_⟩ (by omega) ?_
        · exact hy ⟨_, Or.inl g'⟩
        · have := hT.lt g
          rw [show z - 1 + 1 = z by omega, show y + 1 - 1 = y by omega]; exact h.cmp
      · have g3 : strong (w (y - 1)) = true := by rw [← strong_comp, ← g2]; exact a2
        refine hg.gapL (y - 1) z s ⟨by omega, strong_paired hg g3, ⟨s, Or.inl hs⟩, fun g => ?_, fun p p1 p2 p3 => ?_⟩ hh ?_ hU g2
        · exact hT.mixed g hs
        · obtain ⟨q, hq | hq⟩ := p3
          · have g4 : p ≠ y := by rintro rfl; exact hy ⟨q, Or.inl hq⟩
            have := e1 hq (by omega) p2; have := hT.lt hq
            exact ⟨q, by omega, by omega, Or.inl hq⟩
          · have g4 : p ≠ y := by rintro rfl; exact hy ⟨q, Or.inr hq⟩
            have := e2 hq (by omega) p2; have := hT.lt hq
            exact ⟨q, by omega, by omega, Or.inr hq⟩
        · rw [show y - 1 + 1 = y by omega]; exact hy
    · exact hh.2 ⟨b0, b1⟩
  · have hsz := hT.lt hs
    have hsA : w s = .A := by
      have := hg.cmp s z hs; rw [hU] at this
      cases h1 : w s <;> rw [h1] at this <;> simp at this ⊢
    have hsy : s < y := by
      rcases Nat.lt_trichotomy s y with g | g | g
      · exact g
      · subst g; exact (hy ⟨z, Or.inl hs⟩).elim
      · have := e1 hs g hsz; omega
    have key : ∀ {x}, (s + 1, z - 1) ∈ T → strong (w (s + 1)) = x → False := by
      intro x g _
      have := hT.lt g
      rcases Nat.lt_or_ge y (z - 1) with e | e
      · have := e2 g e (by omega); omega
      · exact hy ⟨_, Or.inr (by rw [show y = z - 1 by omega]; exact g)⟩
    rcases hg.weak s z hs (by rw [hsA]; rfl) with ⟨a1, _⟩ | ⟨b0, b1, b2, ⟨b3, _⟩ | b3⟩
    · exact key a1 rfl
    · exact key b3 rfl
    · rcases h.stack with g | ⟨g1, g2⟩
      · have := hT.lt g
        exact b3 (y + 1) (by omega) (by omega) ⟨_, Or.inl g⟩
      · have g3 : strong (w (y - 1)) = true := by rw [← strong_comp, ← g2, hg.cmp _ _ b1, strong_comp]; exact b2
        rcases Nat.lt_or_ge s (y - 1) with e | e
        · exact b3 (y - 1) e (by omega) (strong_paired hg g3)
        · rw [show y - 1 = s by omega, hsA] at g3; exact absurd g3 (by decide)

/-- `z` is unpaired and `y` is paired. -/
theorem Conflict.gapZ (hT : Nest T) (hg : Good T t w) (h : Conflict T t w y z) (hz : ¬ Paired T z) : False := by
  have hA := hg.unp z hz
  have hlt := h.lt
  have hU : w y = .U := by
    have := h.cmp; rw [hA] at this
    cases h1 : w y <;> rw [h1] at this <;> simp at this ⊢
  have e1 : ∀ {p s}, (p, s) ∈ T → y < p → p < z → s < z := by
    intro p s hp h1 h2
    by_contra h3
    exact strong_ne_A (h.openR hT hg hp h1 h2 (by omega)).2.2.2 hA
  have e2 : ∀ {p s}, (s, p) ∈ T → y < p → p < z → y < s := by
    intro p s hp h1 h2
    by_contra h3
    exact strong_ne_U (h.openL hT hg hp h1 h2 (by omega)).2.2.2 hU
  have hy : Paired T y := by
    by_contra h1; rw [hg.unp y h1] at hU; exact absurd hU (by decide)
  obtain ⟨s, hs | hs⟩ := hy
  · have hys := hT.lt hs
    have hzs : z < s := by
      rcases Nat.lt_trichotomy s z with g | g | g
      · have := e2 hs hys g; omega
      · subst g; exact (hz ⟨y, Or.inr hs⟩).elim
      · exact g
    have key : (y + 1, s - 1) ∈ T → False := by
      intro g
      have := hT.lt g
      rcases Nat.lt_or_ge (y + 1) z with e | e
      · have := e1 g (by omega) e
        exact hz ⟨_, Or.inr (by rw [show z = s - 1 by omega]; exact g)⟩
      · exact hz ⟨_, Or.inl (by rw [show z = y + 1 by omega]; exact g)⟩
    rcases hg.weak y s hs (by rw [hU]; rfl) with ⟨a1, _⟩ | ⟨b0, b1, b2, ⟨b3, _⟩ | b3⟩
    · exact key a1
    · exact key b3
    · rcases h.stack with g | ⟨g1, g2⟩
      · have := hT.lt g
        exact b3 (y + 1) (by omega) (by omega) ⟨_, Or.inl g⟩
      · have g3 : strong (w (z + 1)) = true := by rw [g2, strong_comp]; exact b2
        rcases Nat.lt_or_ge (z + 1) s with e | e
        · exact b3 (z + 1) (by omega) e (strong_paired hg g3)
        · rw [show z + 1 = s by omega, hg.cmp _ _ hs, hU] at g3; exact absurd g3 (by decide)
  · have hsy := hT.lt hs
    have hsA : w s = .A := by
      have := hg.cmp s y hs; rw [hU] at this
      cases h1 : w s <;> rw [h1] at this <;> simp at this ⊢
    have hh : Head T s y := by
      refine ⟨hs, fun ⟨_, g⟩ => ?_⟩
      rcases Nat.lt_or_ge (y + 1) z with e | e
      · have := e2 g (by omega) e; omega
      · exact hz ⟨_, Or.inr (by rw [show z = y + 1 by omega]; exact g)⟩
    rcases hg.weak s y hs (by rw [hsA]; rfl) with ⟨a1, a2, _, _⟩ | ⟨b0, b1, _⟩
    · have a3 : strong (w (y - 1)) = true := by rw [hg.cmp _ _ a1, strong_comp]; exact a2
      rcases h.stack with g | ⟨g1, g2⟩
      · refine hg.touch (y + 1) (z - 1) ⟨g, fun ⟨_, g'⟩ => ?_⟩ (by omega) ?_
        · have := hT.lt g
          exact hz ⟨_, Or.inr (by rw [show z = z - 1 + 1 by omega]; exact g')⟩
        · have := hT.lt g
          rw [show z - 1 + 1 = z by omega, show y + 1 - 1 = y by omega]; exact h.cmp
      · have g3 : strong (w (z + 1)) = true := by rw [g2, strong_comp]; exact a3
        refine hg.gapR y (z + 1) s ⟨by omega, ⟨s, Or.inr hs⟩, strong_paired hg g3, fun g => ?_, fun p p1 p2 p3 => ?_⟩ hh ?_ hU ?_
        · exact hT.mixed hs g
        · obtain ⟨q, hq | hq⟩ := p3
          · have g4 : p ≠ z := by rintro rfl; exact hz ⟨q, Or.inl hq⟩
            have := e1 hq p1 (by omega); have := hT.lt hq
            exact ⟨q, by omega, by omega, Or.inl hq⟩
          · have g4 : p ≠ z := by rintro rfl; exact hz ⟨q, Or.inr hq⟩
            have := e2 hq p1 (by omega); have := hT.lt hq
            exact ⟨q, by omega, by omega, Or.inr hq⟩
        · rw [show z + 1 - 1 = z by omega]; exact hz
        · rw [g2, Nucleotide.comp_comp]
    · exact hh.2 ⟨b0, b1⟩

/-- **There is no conflict.** -/
theorem Conflict.false (hT : Nest T) (hg : Good T t w) (h : Conflict T t w y z) : False := by
  by_cases hy : Paired T y
  swap; · exact h.gapY hT hg hy
  by_cases hz : Paired T z
  swap; · exact h.gapZ hT hg hz
  have hlt := h.lt
  -- does the letter before `z` belong to a pair that ends behind `z`, and likewise at `y`?
  by_cases hR : ∃ s, (z - 1, s) ∈ T ∧ y < z - 1 ∧ z ≤ s
  · obtain ⟨s, s1, s2, s3⟩ := hR
    obtain ⟨_, r1, r2, r3⟩ := h.openR hT hg s1 s2 (by omega) s3
    have rz : z - 1 + 1 = z := by omega
    by_cases hL : ∃ s, (s, y + 1) ∈ T ∧ y + 1 < z ∧ s ≤ y
    · obtain ⟨u, u1, u2, u3⟩ := hL
      obtain ⟨_, l1, l2, l3⟩ := h.openL hT hg u1 (by omega) u2 u3
      have hne : y + 1 ≠ z - 1 := fun e => hT.mixed u1 (by rw [e]; exact s1)
      refine hg.passB (y + 1) (z - 1) u s ⟨by omega, ⟨u, Or.inr u1⟩, ⟨s, Or.inl s1⟩, fun g => hT.mixed u1 g, fun p p1 p2 p3 => ?_⟩ l2 r2 l1 r1 ?_
      · obtain ⟨q, hq | hq⟩ := p3
        · have g : q < z := by
            by_contra g; have := (h.openR hT hg hq (by omega) (by omega) (by omega)).1; omega
          have g' : q ≠ z - 1 := by rintro rfl; exact hT.mixed hq s1
          have := hT.lt hq
          exact ⟨q, by omega, by omega, Or.inl hq⟩
        · have g : y < q := by
            by_contra g; have := (h.openL hT hg hq (by omega) (by omega) (by omega)).1; omega
          have g' : q ≠ y + 1 := by rintro rfl; exact hT.mixed u1 hq
          have := hT.lt hq
          exact ⟨q, by omega, by omega, Or.inr hq⟩
      · rw [rz, show y + 1 - 1 = y by omega]; exact h.cmp
    · refine hg.passR y (z - 1) s ⟨by omega, hy, ⟨s, Or.inl s1⟩, fun g => ?_, fun p p1 p2 p3 => ?_⟩ r2 r1 ?_
      · exact hT.mixed g s1
      · obtain ⟨q, hq | hq⟩ := p3
        · have g : q < z := by
            by_contra g; have := (h.openR hT hg hq (by omega) (by omega) (by omega)).1; omega
          have g' : q ≠ z - 1 := by rintro rfl; exact hT.mixed hq s1
          have := hT.lt hq
          exact ⟨q, by omega, by omega, Or.inl hq⟩
        · have g : y < q := by
            by_contra g
            have e := (h.openL hT hg hq (by omega) (by omega) (by omega)).1
            exact hL ⟨q, by rw [← e]; exact hq, by omega, by omega⟩
          have := hT.lt hq
          exact ⟨q, by omega, by omega, Or.inr hq⟩
      · rw [rz]; exact h.cmp
  · have e1 : ∀ {p s}, (p, s) ∈ T → y < p → p < z → s < z := by
      intro p s hp h1 h2
      by_contra h3
      have e := (h.openR hT hg hp h1 h2 (by omega)).1
      exact hR ⟨s, by rw [show z - 1 = p by omega]; exact hp, by omega, by omega⟩
    by_cases hL : ∃ s, (s, y + 1) ∈ T ∧ y + 1 < z ∧ s ≤ y
    · obtain ⟨u, u1, u2, u3⟩ := hL
      obtain ⟨_, l1, l2, l3⟩ := h.openL hT hg u1 (by omega) u2 u3
      refine hg.passL (y + 1) z u ⟨u2, ⟨u, Or.inr u1⟩, hz, fun g => hT.mixed u1 g, fun p p1 p2 p3 => ?_⟩ l2 l1 ?_
      · obtain ⟨q, hq | hq⟩ := p3
        · have := e1 hq (by omega) p2; have := hT.lt hq
          exact ⟨q, by omega, by omega, Or.inl hq⟩
        · have g : y < q := by
            by_contra g; have := (h.openL hT hg hq (by omega) (by omega) (by omega)).1; omega
          have g' : q ≠ y + 1 := by rintro rfl; exact hT.mixed u1 hq
          have := hT.lt hq
          exact ⟨q, by omega, by omega, Or.inr hq⟩
      · rw [show y + 1 - 1 = y by omega, h.cmp, Nucleotide.comp_comp]
    · have e2 : ∀ {p s}, (s, p) ∈ T → y < p → p < z → y < s := by
        intro p s hp h1 h2
        by_contra h3
        have e := (h.openL hT hg hp h1 h2 (by omega)).1
        exact hL ⟨s, by rw [← e]; exact hp, by omega, by omega⟩
      rcases h.stack with g | ⟨g1, g2⟩
      · refine hg.touch (y + 1) (z - 1) ⟨g, fun ⟨_, g'⟩ => ?_⟩ (by omega) ?_
        · have := hT.lt g
          refine h.ne ?_
          rw [show z = z - 1 + 1 by omega]; exact g'
        · have := hT.lt g
          rw [show z - 1 + 1 = z by omega, show y + 1 - 1 = y by omega]; exact h.cmp
      · refine hg.label y z ⟨hlt, hy, hz, h.ne, fun p p1 p2 p3 => ?_⟩ h.span g1 h.cmp g2
        obtain ⟨q, hq | hq⟩ := p3
        · have := e1 hq p1 p2; have := hT.lt hq
          exact ⟨q, by omega, by omega, Or.inl hq⟩
        · have := e2 hq p1 p2; have := hT.lt hq
          exact ⟨q, by omega, by omega, Or.inr hq⟩

/-- **Uniqueness.** -/
theorem Good.unique {S : Finset Pair} (hS : Nest S) (hT : Nest T) (cS : Canon S) (hg : Good T t w) (span : ∀ i j, (i, j) ∈ S → t ∨ i + 2 ≤ j)
    (hp : ∀ i j, (i, j) ∈ S → w j = (w i).comp) (cov : ∀ p, w p ≠ .A → Paired S p) : S = T := by
  classical
  -- every pair of the target has an end with a letter that is not `A`
  have hit : ∀ {i j}, (i, j) ∈ T → w i ≠ .A ∨ w j ≠ .A := by
    intro i j h
    have := hg.cmp i j h
    by_cases g : w i = .A
    · right; rw [this, g]; decide
    · exact Or.inl g
  have sub : S ⊆ T := by
    by_contra hns
    have hne : (S \ T).Nonempty := by
      rw [Finset.nonempty_iff_ne_empty, ne_eq, Finset.sdiff_eq_empty_iff_subset]; exact hns
    obtain ⟨⟨y, z⟩, hyz, hmin⟩ := Finset.exists_min_image (S \ T) (fun a => a.2 - a.1) hne
    rw [mem_sdiff] at hyz
    have hlt := hS.lt hyz.1
    have inT : ∀ i j, (i, j) ∈ S → y ≤ i → j ≤ z → (i, j) ≠ (y, z) → (i, j) ∈ T := by
      intro i j h h1 h2 h3
      by_contra h4
      have h5 := hmin (i, j) (mem_sdiff.2 ⟨h, h4⟩)
      have h6 := hS.lt h
      simp only at h5
      exact h3 (by rw [show i = y by omega, show j = z by omega])
    have inner : ∀ p, y < p → p < z → w p ≠ .A → ∃ q, y < q ∧ q < z ∧ (((p, q) ∈ T ∧ (p, q) ∈ S) ∨ ((q, p) ∈ T ∧ (q, p) ∈ S)) := by
      intro p h1 h2 h3
      obtain ⟨q, hq | hq⟩ := cov p h3
      · have h4 := hS.lt hq
        have h5 : q < z := by
          rcases Nat.lt_trichotomy q z with h | h | h
          · exact h
          · subst h; have := hS.right hyz.1 hq; omega
          · exact (hS.cross hyz.1 hq h1 h2 h).elim
        exact ⟨q, by omega, h5, Or.inl ⟨inT p q hq (by omega) (by omega) (by simp; omega), hq⟩⟩
      · have h4 := hS.lt hq
        have h5 : y < q := by
          rcases Nat.lt_trichotomy q y with h | h | h
          · exact (hS.cross hq hyz.1 h h1 h2).elim
          · subst h; have := hS.left hyz.1 hq; omega
          · exact h
        exact ⟨q, h5, by omega, Or.inr ⟨inT q p hq (by omega) (by omega) (by simp; omega), hq⟩⟩
    refine Conflict.false hT hg (y := y) (z := z) ⟨hlt, span _ _ hyz.1, hyz.2, hp _ _ hyz.1, fun p h1 h2 h3 => ?_, fun i j h h1 h2 => ?_, ?_⟩
    · obtain ⟨q, q1, q2, hq | hq⟩ := inner p h1 h2 h3
      · exact ⟨q, q1, q2, Or.inl hq.1⟩
      · exact ⟨q, q1, q2, Or.inr hq.1⟩
    · -- the pair belongs to the rival, and is stacked there
      have hij := hT.lt h
      have hm : (i, j) ∈ S := by
        rcases hit h with g | g
        · obtain ⟨q, _, _, hq | hq⟩ := inner i h1 (by omega) g
          · rw [hT.left h hq.1]; exact hq.2
          · exact (hT.mixed hq.1 h).elim
        · obtain ⟨q, _, _, hq | hq⟩ := inner j (by omega) h2 g
          · exact (hT.mixed h hq.1).elim
          · rw [hT.right h hq.1]; exact hq.2
      rcases cS i j hm with g | ⟨g0, g⟩
      · exact Or.inl (inT _ _ g (by omega) (by omega) (by simp; omega))
      · right
        by_cases e1 : i = y + 1
        · left
          rw [show i - 1 = y by omega] at g
          exact ⟨e1, hS.left hyz.1 g⟩
        · by_cases e2 : z = j + 1
          · exfalso
            rw [← e2] at g
            have := hS.right hyz.1 g; omega
          · exact Or.inr ⟨by omega, by omega, inT _ _ g (by omega) (by omega) (by simp; omega)⟩
    · rcases cS y z hyz.1 with h | ⟨h1, h⟩
      · exact Or.inl (inT _ _ h (by omega) (by omega) (by simp))
      · exact Or.inr ⟨h1, hp _ _ h⟩
  refine Finset.Subset.antisymm sub ?_
  rintro ⟨i, j⟩ h
  rcases hit h with g | g
  · obtain ⟨q, hq | hq⟩ := cov i g
    · rw [hT.left h (sub hq)]; exact hq
    · exact (hT.mixed (sub hq) h).elim
  · obtain ⟨q, hq | hq⟩ := cov j g
    · exact (hT.mixed h (sub hq)).elim
    · rw [hT.right h (sub hq)]; exact hq

end Core
end Canonical
end Tier1
