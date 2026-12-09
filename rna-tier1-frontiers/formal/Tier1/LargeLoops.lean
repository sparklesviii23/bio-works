/-
Canonical targets with large loops have no designs.

If two helices on a loop start with the same letters, then their outer ends can be exchanged: `h` pairs `(i + r, j - r)` and `(k + r, l - r)` become
`(i + r, l - r)` and `(j - r, k + r)`.  The new structure is canonical and has the same score.  Counting the possible letters gives
* `canonical_degree`: in a target that is designable among canonical structures every loop has at most 504 inner helices (504 helices for the
  exterior loop).  It holds for the three pair rules and for every minimum span.  The bound is not sharp.
Author: Pomirleanu Vlad-Andrei
-/
import Tier1.Trees
import Mathlib.Combinatorics.Pigeonhole
set_option autoImplicit false
namespace Tier1
namespace Canonical
open Finset RNA RNAComplexity

section Swap
variable {T : Finset Pair} {i j k l h : ℕ}

/-- Two helices on the same loop, each with at least `h` pairs. -/
structure Two (T : Finset Pair) (i j k l h : ℕ) : Prop where
  pos : 2 ≤ h
  left : ∀ r, r < h → (i + r, j - r) ∈ T
  right : ∀ r, r < h → (k + r, l - r) ∈ T
  lt : j < k
  same : up T (i, j) = up T (k, l)
  headL : Head T i j
  headR : Head T k l
  /-- The rest of each helix is stacked without its outer end. -/
  restL : (i + h, j - h) ∈ T → (i + h + 1, j - h - 1) ∈ T
  restR : (k + h, l - h) ∈ T → (k + h + 1, l - h - 1) ∈ T

/-- The pairs that are removed. -/
def oldP (i j k l h : ℕ) : Finset Pair := (range h).image (fun r => (i + r, j - r)) ∪ (range h).image fun r => (k + r, l - r)
/-- The pairs that are added. -/
def newP (i j k l h : ℕ) : Finset Pair := (range h).image (fun r => (i + r, l - r)) ∪ (range h).image fun r => (j - r, k + r)
/-- The rival. -/
def swap (T : Finset Pair) (i j k l h : ℕ) : Finset Pair := (T \ oldP i j k l h) ∪ newP i j k l h

theorem mem_old {a : Pair} : a ∈ oldP i j k l h ↔ (∃ r, r < h ∧ a = (i + r, j - r)) ∨ ∃ r, r < h ∧ a = (k + r, l - r) := by
  unfold oldP; simp only [mem_union, mem_image, mem_range, eq_comm]
theorem mem_new {a : Pair} : a ∈ newP i j k l h ↔ (∃ r, r < h ∧ a = (i + r, l - r)) ∨ ∃ r, r < h ∧ a = (j - r, k + r) := by
  unfold newP; simp only [mem_union, mem_image, mem_range, eq_comm]
theorem mem_swap {a : Pair} : a ∈ swap T i j k l h ↔ (a ∈ T ∧ a ∉ oldP i j k l h) ∨ a ∈ newP i j k l h := by
  unfold swap; rw [mem_union, mem_sdiff]

variable (hT : Nest T) (H : Two T i j k l h)
include hT H

theorem Two.bounds : i + 2 * h ≤ j + 1 ∧ k + 2 * h ≤ l + 1 := by
  have h1 := hT.lt (H.left (h - 1) (by have := H.pos; omega))
  have h2 := hT.lt (H.right (h - 1) (by have := H.pos; omega))
  have := H.pos
  omega

/-- The position of all other pairs. -/
theorem Two.place {a : Pair} (ha : a ∈ T) (hn : a ∉ oldP i j k l h) : (a.1 < i ∧ l < a.2) ∨ a.2 < i ∨ l < a.1 ∨ (j < a.1 ∧ a.2 < k) ∨
    (i + h ≤ a.1 ∧ a.2 + h ≤ j) ∨ (k + h ≤ a.1 ∧ a.2 + h ≤ l) := by
  obtain ⟨b1, b2⟩ := H.bounds hT
  have hp := H.pos
  have hj := H.lt
  have hal : a.1 < a.2 := hT.lt ha
  have hb : (i, j) ∈ T := H.headL.1
  have hc : (k, l) ∈ T := H.headR.1
  -- a pair with a site in common with a helix is removed
  have e1 : ∀ r, r < h → a.1 ≠ i + r ∧ a.2 ≠ i + r ∧ a.1 ≠ j - r ∧ a.2 ≠ j - r := by
    intro r hr
    have key : ∀ p, (p = a.1 ∨ p = a.2) → (p = i + r ∨ p = j - r) → False := fun p p1 p2 => by
      have e := hT.share ha (H.left r hr) p1 p2
      exact hn (mem_old.2 (Or.inl ⟨r, hr, e⟩))
    exact ⟨fun e => key a.1 (Or.inl rfl) (Or.inl e), fun e => key a.2 (Or.inr rfl) (Or.inl e), fun e => key a.1 (Or.inl rfl) (Or.inr e),
      fun e => key a.2 (Or.inr rfl) (Or.inr e)⟩
  have e2 : ∀ r, r < h → a.1 ≠ k + r ∧ a.2 ≠ k + r ∧ a.1 ≠ l - r ∧ a.2 ≠ l - r := by
    intro r hr
    have key : ∀ p, (p = a.1 ∨ p = a.2) → (p = k + r ∨ p = l - r) → False := fun p p1 p2 => by
      have e := hT.share ha (H.right r hr) p1 p2
      exact hn (mem_old.2 (Or.inr ⟨r, hr, e⟩))
    exact ⟨fun e => key a.1 (Or.inl rfl) (Or.inl e), fun e => key a.2 (Or.inr rfl) (Or.inl e), fun e => key a.1 (Or.inl rfl) (Or.inr e),
      fun e => key a.2 (Or.inr rfl) (Or.inr e)⟩
  -- the pair does not cross the helices
  have x1 : ¬ (i < a.1 ∧ a.1 < j ∧ j < a.2) := fun g => hT.cross hb (k := a.1) (l := a.2) ha g.1 g.2.1 g.2.2
  have x2 : ¬ (a.1 < i ∧ i < a.2 ∧ a.2 < j) := fun g => hT.cross (i := a.1) (j := a.2) ha hb g.1 g.2.1 g.2.2
  have x3 : ¬ (k < a.1 ∧ a.1 < l ∧ l < a.2) := fun g => hT.cross hc (k := a.1) (l := a.2) ha g.1 g.2.1 g.2.2
  have x4 : ¬ (a.1 < k ∧ k < a.2 ∧ a.2 < l) := fun g => hT.cross (i := a.1) (j := a.2) ha hc g.1 g.2.1 g.2.2
  have x5 : (a.1 < i ∧ j < a.2) ↔ (a.1 < k ∧ l < a.2) := by
    have := H.same
    constructor
    · intro g
      have g1 : a ∈ up T (i, j) := mem_up.2 ⟨ha, g⟩
      rw [this] at g1; exact (mem_up.1 g1).2
    · intro g
      have g1 : a ∈ up T (k, l) := mem_up.2 ⟨ha, g⟩
      rw [← this] at g1; exact (mem_up.1 g1).2
  have n1 := e1 0 (by omega)
  have n2 := e2 0 (by omega)
  simp only [add_zero, Nat.sub_zero] at n1 n2
  -- inside a helix the pair lies behind all removed pairs
  have inL : i < a.1 → a.2 < j → i + h ≤ a.1 ∧ a.2 + h ≤ j := by
    intro g1 g2
    have step : ∀ r, r < h → i + r < a.1 ∧ a.2 < j - r := by
      intro r
      induction r with
      | zero => intro _; omega
      | succ r ih =>
        intro hr
        have g3 := ih (by omega)
        have g4 := e1 (r + 1) hr
        have g5 := hT.lt (H.left (r + 1) hr)
        omega
    have := step (h - 1) (by omega); omega
  have inR : k < a.1 → a.2 < l → k + h ≤ a.1 ∧ a.2 + h ≤ l := by
    intro g1 g2
    have step : ∀ r, r < h → k + r < a.1 ∧ a.2 < l - r := by
      intro r
      induction r with
      | zero => intro _; omega
      | succ r ih =>
        intro hr
        have g3 := ih (by omega)
        have g4 := e2 (r + 1) hr
        have g5 := hT.lt (H.right (r + 1) hr)
        omega
    have := step (h - 1) (by omega); omega
  by_cases c1 : a.2 < i
  · exact Or.inr (Or.inl c1)
  by_cases c2 : l < a.1
  · exact Or.inr (Or.inr (Or.inl c2))
  by_cases c3 : j < a.1 ∧ a.2 < k
  · exact Or.inr (Or.inr (Or.inr (Or.inl c3)))
  by_cases c4 : i < a.1 ∧ a.2 < j
  · exact Or.inr (Or.inr (Or.inr (Or.inr (Or.inl (inL c4.1 c4.2)))))
  by_cases c5 : k < a.1 ∧ a.2 < l
  · exact Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (inR c5.1 c5.2)))))
  left
  omega

theorem Two.nest : Nest (swap T i j k l h) := by
  obtain ⟨b1, b2⟩ := H.bounds hT
  have hp := H.pos
  have hj := H.lt
  -- every pair of the rival is an old pair in one of six places, or one of the two kinds of new pairs
  have cls : ∀ a ∈ swap T i j k l h, (a ∈ T ∧ ((a.1 < i ∧ l < a.2) ∨ a.2 < i ∨ l < a.1 ∨ (j < a.1 ∧ a.2 < k) ∨
      (i + h ≤ a.1 ∧ a.2 + h ≤ j) ∨ (k + h ≤ a.1 ∧ a.2 + h ≤ l)) ∧ a.1 < a.2) ∨
      (∃ r, r < h ∧ a.1 = i + r ∧ a.2 = l - r) ∨ ∃ r, r < h ∧ a.1 = j - r ∧ a.2 = k + r := by
    intro a ha
    rcases mem_swap.1 ha with ⟨g1, g2⟩ | g
    · exact Or.inl ⟨g1, H.place hT g1 g2, hT.lt g1⟩
    · rcases mem_new.1 g with ⟨r, hr, rfl⟩ | ⟨r, hr, rfl⟩
      · exact Or.inr (Or.inl ⟨r, hr, rfl, rfl⟩)
      · exact Or.inr (Or.inr ⟨r, hr, rfl, rfl⟩)
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · intro x y hm
    rcases cls _ hm with ⟨_, _, g⟩ | ⟨r, hr, e1, e2⟩ | ⟨r, hr, e1, e2⟩
    · exact g
    · simp only at e1 e2; omega
    · simp only at e1 e2; omega
  · intro x y z h1 h2
    rcases cls _ h1 with ⟨m1, p1, q1⟩ | ⟨r, hr, e1, e2⟩ | ⟨r, hr, e1, e2⟩ <;> rcases cls _ h2 with ⟨m2, p2, q2⟩ | ⟨s, hs, f1, f2⟩ | ⟨s, hs, f1, f2⟩
    · exact hT.left m1 m2
    all_goals simp only at *; omega
  · intro x y z h1 h2
    rcases cls _ h1 with ⟨m1, p1, q1⟩ | ⟨r, hr, e1, e2⟩ | ⟨r, hr, e1, e2⟩ <;> rcases cls _ h2 with ⟨m2, p2, q2⟩ | ⟨s, hs, f1, f2⟩ | ⟨s, hs, f1, f2⟩
    · exact hT.right m1 m2
    all_goals simp only at *; omega
  · intro x y z h1 h2
    rcases cls _ h1 with ⟨m1, p1, q1⟩ | ⟨r, hr, e1, e2⟩ | ⟨r, hr, e1, e2⟩ <;> rcases cls _ h2 with ⟨m2, p2, q2⟩ | ⟨s, hs, f1, f2⟩ | ⟨s, hs, f1, f2⟩
    · exact hT.mixed m1 m2
    all_goals simp only at *; omega
  · intro x y z u h1 h2 g1 g2 g3
    rcases cls _ h1 with ⟨m1, p1, q1⟩ | ⟨r, hr, e1, e2⟩ | ⟨r, hr, e1, e2⟩ <;> rcases cls _ h2 with ⟨m2, p2, q2⟩ | ⟨s, hs, f1, f2⟩ | ⟨s, hs, f1, f2⟩
    · exact hT.cross m1 m2 g1 g2 g3
    all_goals simp only at *; omega

theorem Two.canon (cT : Canon T) : Canon (swap T i j k l h) := by
  obtain ⟨b1, b2⟩ := H.bounds hT
  have hp := H.pos
  have hj := H.lt
  intro x y hm
  rcases mem_swap.1 hm with ⟨g1, g2⟩ | g
  · have hxy := hT.lt g1
    have pl := H.place hT g1 g2
    simp only at pl
    rcases cT x y g1 with c | ⟨c0, c⟩
    · left
      refine mem_swap.2 (Or.inl ⟨c, fun o => ?_⟩)
      have hc := hT.lt c
      rcases mem_old.1 o with ⟨r, hr, e⟩ | ⟨r, hr, e⟩
      · rw [Prod.mk.injEq] at e
        cases r with
        | zero => exact H.headL.2 ⟨by omega, by rw [show i - 1 = x by omega, show j + 1 = y by omega]; exact g1⟩
        | succ r => exact g2 (mem_old.2 (Or.inl ⟨r, by omega, Prod.ext (by simp only; omega) (by simp only; omega)⟩))
      · rw [Prod.mk.injEq] at e
        cases r with
        | zero => exact H.headR.2 ⟨by omega, by rw [show k - 1 = x by omega, show l + 1 = y by omega]; exact g1⟩
        | succ r => exact g2 (mem_old.2 (Or.inr ⟨r, by omega, Prod.ext (by simp only; omega) (by simp only; omega)⟩))
    · by_cases o : (x - 1, y + 1) ∈ oldP i j k l h
      · -- the pair was stacked on a removed pair
        left
        rcases mem_old.1 o with ⟨r, hr, e⟩ | ⟨r, hr, e⟩
        · rw [Prod.mk.injEq] at e
          have hr' : r + 1 = h := by
            by_contra g
            exact g2 (mem_old.2 (Or.inl ⟨r + 1, by omega, Prod.ext (by simp only; omega) (by simp only; omega)⟩))
          have ex : x = i + h := by omega
          have ey : y = j - h := by omega
          subst ex ey
          have c' := H.restL g1
          refine mem_swap.2 (Or.inl ⟨c', fun o' => ?_⟩)
          have hc := hT.lt c'
          rcases mem_old.1 o' with ⟨s, hs, e'⟩ | ⟨s, hs, e'⟩ <;> rw [Prod.mk.injEq] at e' <;> omega
        · rw [Prod.mk.injEq] at e
          have hr' : r + 1 = h := by
            by_contra g
            exact g2 (mem_old.2 (Or.inr ⟨r + 1, by omega, Prod.ext (by simp only; omega) (by simp only; omega)⟩))
          have ex : x = k + h := by omega
          have ey : y = l - h := by omega
          subst ex ey
          have c' := H.restR g1
          refine mem_swap.2 (Or.inl ⟨c', fun o' => ?_⟩)
          have hc := hT.lt c'
          rcases mem_old.1 o' with ⟨s, hs, e'⟩ | ⟨s, hs, e'⟩ <;> rw [Prod.mk.injEq] at e' <;> omega
      · exact Or.inr ⟨c0, mem_swap.2 (Or.inl ⟨c, o⟩)⟩
  · rcases mem_new.1 g with ⟨r, hr, e⟩ | ⟨r, hr, e⟩
    · rw [Prod.mk.injEq] at e
      by_cases g' : r + 1 < h
      · left; exact mem_swap.2 (Or.inr (mem_new.2 (Or.inl ⟨r + 1, g', Prod.ext (by simp only; omega) (by simp only; omega)⟩)))
      · right; exact ⟨by omega, mem_swap.2 (Or.inr (mem_new.2 (Or.inl ⟨r - 1, by omega, Prod.ext (by simp only; omega) (by simp only; omega)⟩)))⟩
    · rw [Prod.mk.injEq] at e
      by_cases g' : r + 1 < h
      · right; exact ⟨by omega, mem_swap.2 (Or.inr (mem_new.2 (Or.inr ⟨r + 1, g', Prod.ext (by simp only; omega) (by simp only; omega)⟩)))⟩
      · left; exact mem_swap.2 (Or.inr (mem_new.2 (Or.inr ⟨r - 1, by omega, Prod.ext (by simp only; omega) (by simp only; omega)⟩)))

theorem Two.ne : swap T i j k l h ≠ T := by
  obtain ⟨b1, b2⟩ := H.bounds hT
  have hp := H.pos
  have hj := H.lt
  intro e
  have : (i, l) ∈ T := by
    rw [← e]; exact mem_swap.2 (Or.inr (mem_new.2 (Or.inl ⟨0, by omega, rfl⟩)))
  have := hT.left H.headL.1 this
  omega

/-- **The exchange does not change sums** of symmetric weights, if the letters agree. -/
theorem Two.sum {w : ℕ → Nucleotide} {f : Nucleotide → Nucleotide → ℕ} (hf : ∀ x y, f x y = f y x)
    (e1 : ∀ r, r < h → w (k + r) = w (i + r)) (e2 : ∀ r, r < h → w (l - r) = w (j - r)) :
    ∑ a ∈ swap T i j k l h, f (w a.1) (w a.2) = ∑ a ∈ T, f (w a.1) (w a.2) := by
  obtain ⟨b1, b2⟩ := H.bounds hT
  have hp := H.pos
  have hj := H.lt
  have sub : oldP i j k l h ⊆ T := by
    intro a ha
    rcases mem_old.1 ha with ⟨r, hr, rfl⟩ | ⟨r, hr, rfl⟩
    · exact H.left r hr
    · exact H.right r hr
  have dis : Disjoint (T \ oldP i j k l h) (newP i j k l h) := by
    rw [Finset.disjoint_left]
    intro a ha hb
    rw [mem_sdiff] at ha
    have := H.place hT ha.1 ha.2
    rcases mem_new.1 hb with ⟨r, hr, rfl⟩ | ⟨r, hr, rfl⟩ <;> simp only at this <;> omega
  have d1 : Disjoint ((range h).image fun r => ((i + r, j - r) : Pair)) ((range h).image fun r => (k + r, l - r)) := by
    rw [Finset.disjoint_left]
    intro a ha hb
    obtain ⟨r, hr, rfl⟩ := mem_image.1 ha
    obtain ⟨s, hs, e⟩ := mem_image.1 hb
    rw [mem_range] at hr hs; rw [Prod.mk.injEq] at e; omega
  have d2 : Disjoint ((range h).image fun r => ((i + r, l - r) : Pair)) ((range h).image fun r => (j - r, k + r)) := by
    rw [Finset.disjoint_left]
    intro a ha hb
    obtain ⟨r, hr, rfl⟩ := mem_image.1 ha
    obtain ⟨s, hs, e⟩ := mem_image.1 hb
    rw [mem_range] at hr hs; rw [Prod.mk.injEq] at e; omega
  have inj : ∀ g : ℕ → Pair, (∀ r s, r < h → s < h → g r = g s → r = s) → Set.InjOn g (range h) := fun g hg r hr s hs e =>
    hg r s (by simpa using hr) (by simpa using hs) e
  have so : ∑ a ∈ oldP i j k l h, f (w a.1) (w a.2) = ∑ r ∈ range h, (f (w (i + r)) (w (j - r)) + f (w (k + r)) (w (l - r))) := by
    unfold oldP
    rw [sum_union d1, sum_image (inj _ fun r s _ _ e => by rw [Prod.mk.injEq] at e; omega),
      sum_image (inj _ fun r s _ _ e => by rw [Prod.mk.injEq] at e; omega), sum_add_distrib]
  have sn : ∑ a ∈ newP i j k l h, f (w a.1) (w a.2) = ∑ r ∈ range h, (f (w (i + r)) (w (l - r)) + f (w (j - r)) (w (k + r))) := by
    unfold newP
    rw [sum_union d2, sum_image (inj _ fun r s _ _ e => by rw [Prod.mk.injEq] at e; omega),
      sum_image (inj _ fun r s _ _ e => by rw [Prod.mk.injEq] at e; omega), sum_add_distrib]
  unfold swap
  rw [sum_union dis, ← sum_sdiff sub, so, sn]
  congr 1
  refine sum_congr rfl fun r hr => ?_
  rw [mem_range] at hr
  rw [e1 r hr, e2 r hr, hf (w (j - r)) (w (i + r))]

end Swap

/-! ## The bound -/

variable {n : ℕ}

/-- Two different helices on a loop start with outermost pairs. -/
theorem head_of_two {T : Finset Pair} (hT : Nest T) {b d : Pair} (hb : b ∈ T) (hd : d ∈ T) (hu : up T d = up T b) (hne : d ≠ b) : Head T b.1 b.2 := by
  refine ⟨hb, fun ⟨h1, h2⟩ => ?_⟩
  have h3 : (b.1 - 1, b.2 + 1) ∈ up T d := by
    rw [hu]; exact mem_up.2 ⟨h2, by simp only; omega, by simp only; omega⟩
  obtain ⟨_, h4, h5⟩ := mem_up.1 h3
  simp only at h4 h5
  have hbl : b.1 < b.2 := hT.lt hb
  have hdl : d.1 < d.2 := hT.lt hd
  have g1 : d.1 ≠ b.1 := fun e => hne (hT.share hd hb (p := d.1) (Or.inl rfl) (Or.inl e))
  have g2 : d.2 ≠ b.2 := fun e => hne (hT.share hd hb (p := d.2) (Or.inr rfl) (Or.inr e))
  have h6 : b ∈ up T d := mem_up.2 ⟨hb, by omega, by omega⟩
  rw [hu] at h6
  have := (mem_up.1 h6).2.1; omega

/-- Pairs of letters that can pair under some rule. -/
def legalL : Finset (Nucleotide × Nucleotide) := {(.A, .U), (.U, .A), (.C, .G), (.G, .C), (.G, .U), (.U, .G)}

/-- The outer ends of helices: two pairs, or three pairs for helices with exactly three pairs. -/
def codes : Finset (Bool × (Nucleotide × Nucleotide) × (Nucleotide × Nucleotide) × (Nucleotide × Nucleotide)) :=
  ({false} ×ˢ legalL ×ˢ legalL ×ˢ {(.A, .U)}) ∪ ({true} ×ˢ legalL ×ˢ legalL ×ˢ legalL)

theorem card_codes : codes.card = 252 := by decide +kernel

theorem rules_symm {wt : Nucleotide → Nucleotide → ℕ} (h : wt ∈ Rules) : ∀ x y, wt x y = wt y x := by
  simp only [Rules, Set.mem_insert_iff, Set.mem_singleton_iff] at h
  rcases h with rfl | rfl | rfl <;> decide

theorem rules_legal {wt : Nucleotide → Nucleotide → ℕ} (h : wt ∈ Rules) : ∀ x y, 0 < wt x y → (x, y) ∈ legalL := by
  simp only [Rules, Set.mem_insert_iff, Set.mem_singleton_iff] at h
  rcases h with rfl | rfl | rfl <;> decide

/-- The word as a function on numbers. -/
def ext (w : Sequence n) (p : ℕ) : Nucleotide := if h : p < n then w ⟨p, h⟩ else .A

theorem ext_val (w : Sequence n) (p : Fin n) : ext w p.val = w p := by unfold ext; rw [dite_eq_left p.isLt]

theorem score_pairs (m : Model) (w : Sequence n) (S : SecondaryStructure n) : score m w S = ∑ a ∈ pairs S, m.wt (ext w a.1) (ext w a.2) := by
  unfold score pairs
  rw [sum_image]
  · refine sum_congr rfl fun a _ => ?_
    simp only [ext_val]
  · intro a _ b _ e
    have e : (a.left.val, a.right.val) = (b.left.val, b.right.val) := e
    rw [Prod.mk.injEq] at e
    exact Arc.ext (Fin.ext e.1) (Fin.ext e.2)

/-- **Large loops are undesignable.**  In a target that is designable among canonical structures, at most 504 helices start on every loop. -/
theorem canonical_degree {m : Model} (hm : m.wt ∈ Rules) {T : SecondaryStructure n} (h : CanonicalDesignable m T) :
    ∀ b ∈ pairs T, (sib (pairs T) b).card ≤ 504 := by
  classical
  obtain ⟨w, hl, hc, hu⟩ := h
  intro b hb
  by_contra hbig
  rw [not_le] at hbig
  have hT := nest_pairs T
  have hc : Canon (pairs T) := hc
  have leg : ∀ x y, (x, y) ∈ pairs T → 0 < m.wt (ext w x) (ext w y) ∧ m.θ < y - x := by
    intro x y hxy
    obtain ⟨a, ha, rfl, rfl⟩ := mem_pairs.1 hxy
    rw [ext_val, ext_val]; exact hl a ha
  have heads : ∀ c ∈ sib (pairs T) b, Head (pairs T) c.1 c.2 := by
    intro c hcs
    obtain ⟨c1, c2⟩ := mem_sib.1 hcs
    obtain ⟨d, d1, d2⟩ : ∃ d ∈ sib (pairs T) b, d ≠ c := by
      by_contra g
      push Not at g
      have : (sib (pairs T) b).card ≤ 1 := card_le_one.2 fun x hx y hy => (g x hx).trans (g y hy).symm
      omega
    obtain ⟨d3, d4⟩ := mem_sib.1 d1
    exact head_of_two hT c1 d3 (d4.trans c2.symm) d2
  -- the code of a helix
  let three : Pair → Bool := fun c => decide ((c.1 + 2, c.2 - 2) ∈ pairs T ∧ (c.1 + 3, c.2 - 3) ∉ pairs T)
  let L : ℕ → Pair → Nucleotide × Nucleotide := fun r c => (ext w (c.1 + r), ext w (c.2 - r))
  let code : Pair → Bool × (Nucleotide × Nucleotide) × (Nucleotide × Nucleotide) × (Nucleotide × Nucleotide) := fun c =>
    (three c, L 0 c, L 1 c, if three c then L 2 c else (.A, .U))
  have maps : ∀ c ∈ sib (pairs T) b, code c ∈ codes := by
    intro c hcs
    have hh := heads c hcs
    have l0 : L 0 c ∈ legalL := rules_legal hm _ _ (leg _ _ hh.1).1
    have l1 : L 1 c ∈ legalL := rules_legal hm _ _ (leg _ _ (hh.inner hc)).1
    simp only [codes, code, mem_union, mem_product, mem_singleton]
    by_cases g : three c = true
    · right
      rw [ite_eq_left g]
      exact ⟨g, l0, l1, rules_legal hm _ _ (leg _ _ (of_decide_eq_true g).1).1⟩
    · left
      rw [ite_eq_right g]
      exact ⟨by simpa using g, l0, l1, rfl⟩
  obtain ⟨y, _, hy⟩ := exists_lt_card_fiber_of_mul_lt_card_of_maps_to maps (n := 2) (by rw [card_codes]; omega)
  obtain ⟨b', hb', c', hc', d', hd', n1, n2, n3⟩ := two_lt_card.1 hy
  -- the leftmost and the rightmost of three helices
  obtain ⟨b1, c1, d1, hb1, hc1, hd1, o1, o2⟩ : ∃ b1 c1 d1 : Pair, b1 ∈ (sib (pairs T) b).filter (fun c => code c = y) ∧
      c1 ∈ (sib (pairs T) b).filter (fun c => code c = y) ∧ d1 ∈ (sib (pairs T) b).filter (fun c => code c = y) ∧ b1.1 < c1.1 ∧ c1.1 < d1.1 := by
    have ne : ∀ {x z : Pair}, x ∈ (sib (pairs T) b).filter (fun c => code c = y) → z ∈ (sib (pairs T) b).filter (fun c => code c = y) → x ≠ z → x.1 ≠ z.1 :=
      fun hx hz hxz e => hxz (hT.share (mem_sib.1 (mem_filter.1 hx).1).1 (mem_sib.1 (mem_filter.1 hz).1).1 (Or.inl rfl) (Or.inl e))
    have m1 := ne hb' hc' n1
    have m2 := ne hb' hd' n2
    have m3 := ne hc' hd' n3
    rcases Nat.lt_or_gt_of_ne m1 with g1 | g1 <;> rcases Nat.lt_or_gt_of_ne m2 with g2 | g2 <;> rcases Nat.lt_or_gt_of_ne m3 with g3 | g3
    · exact ⟨b', c', d', hb', hc', hd', g1, g3⟩
    · exact ⟨b', d', c', hb', hd', hc', g2, g3⟩
    · omega
    · exact ⟨d', b', c', hd', hb', hc', g2, g1⟩
    · exact ⟨c', b', d', hc', hb', hd', g1, g2⟩
    · omega
    · exact ⟨c', d', b', hc', hd', hb', g3, g2⟩
    · exact ⟨d', c', b', hd', hc', hb', g3, g1⟩
  obtain ⟨sb, eb⟩ := mem_filter.1 hb1
  obtain ⟨sc, ec⟩ := mem_filter.1 hc1
  obtain ⟨sd, ed⟩ := mem_filter.1 hd1
  obtain ⟨tb, ub⟩ := mem_sib.1 sb
  obtain ⟨tc, uc⟩ := mem_sib.1 sc
  obtain ⟨td, ud⟩ := mem_sib.1 sd
  have apart : ∀ {x z : Pair}, x ∈ pairs T → z ∈ pairs T → up (pairs T) x = up (pairs T) z → x.1 < z.1 → x.2 < z.1 := by
    intro x z hx hz hxz hlt
    have hxl : x.1 < x.2 := hT.lt hx
    have hzl : z.1 < z.2 := hT.lt hz
    by_contra g
    have g1 : x.2 ≠ z.1 := fun e => hT.mixed (i := x.1) (j := x.2) (k := z.2) hx (by rw [e]; exact hz)
    have g2 : z.2 < x.2 := by
      rcases Nat.lt_trichotomy z.2 x.2 with g' | g' | g'
      · exact g'
      · have := congrArg Prod.fst (hT.share hx hz (p := x.2) (Or.inr rfl) (Or.inr g'.symm)); omega
      · exact (hT.cross (i := x.1) (j := x.2) hx (k := z.1) (l := z.2) hz hlt (by omega) g').elim
    have g3 : x ∈ up (pairs T) z := mem_up.2 ⟨hx, hlt, g2⟩
    rw [← hxz] at g3
    have := (mem_up.1 g3).2.1; omega
  have a1 := apart tb tc (ub.trans uc.symm) o1
  have a2 := apart tc td (uc.trans ud.symm) o2
  have spc := (leg _ _ tc).2
  have hbd : code b1 = code d1 := eb.trans ed.symm
  have q1 : three b1 = three d1 := congrArg Prod.fst hbd
  have q2 : L 0 b1 = L 0 d1 := congrArg (fun x => x.2.1) hbd
  have q3 : L 1 b1 = L 1 d1 := congrArg (fun x => x.2.2.1) hbd
  have q4 : (if three b1 then L 2 b1 else (.A, .U)) = if three d1 then L 2 d1 else (.A, .U) := congrArg (fun x => x.2.2.2) hbd
  have hhb := heads b1 sb
  have hhd := heads d1 sd
  -- the exchange of `h` pairs gives a contradiction
  have fin : ∀ h, Two (pairs T) b1.1 b1.2 d1.1 d1.2 h → (∀ r, r < h → L r b1 = L r d1) → False := by
    intro h H hL
    obtain ⟨z1, z2⟩ := H.bounds hT
    have hp := H.pos
    have hN := H.nest hT
    have hbound : ∀ a ∈ swap (pairs T) b1.1 b1.2 d1.1 d1.2 h, a.2 < n := by
      have hd2 : d1.2 < n := by
        obtain ⟨a, _, _, e⟩ := mem_pairs.1 (show (d1.1, d1.2) ∈ pairs T from td)
        rw [← e]; exact a.right.isLt
      intro a ha
      rcases mem_swap.1 ha with ⟨g1, _⟩ | g
      · obtain ⟨x, _, _, e⟩ := mem_pairs.1 (show (a.1, a.2) ∈ pairs T from g1)
        rw [← e]; exact x.right.isLt
      · rcases mem_new.1 g with ⟨r, hr, rfl⟩ | ⟨r, hr, rfl⟩ <;> simp only <;> omega
    have hP := pairs_ofNest hN hbound
    have e1 : ∀ r, r < h → ext w (d1.1 + r) = ext w (b1.1 + r) := fun r hr => (congrArg Prod.fst (hL r hr)).symm
    have e2 : ∀ r, r < h → ext w (d1.2 - r) = ext w (b1.2 - r) := fun r hr => (congrArg Prod.snd (hL r hr)).symm
    have hs : score m w (ofNest hN n) = score m w T := by
      rw [score_pairs, score_pairs, hP]
      exact H.sum hT (rules_symm hm) e1 e2
    have hleg : Legal m w (ofNest hN n) := by
      intro a ha
      have hm' : (a.left.val, a.right.val) ∈ swap (pairs T) b1.1 b1.2 d1.1 d1.2 h := by rw [← hP]; exact mem_pairs.2 ⟨a, ha, rfl, rfl⟩
      rw [← ext_val w a.left, ← ext_val w a.right]
      rcases mem_swap.1 hm' with ⟨g1, _⟩ | g
      · exact leg _ _ g1
      · rcases mem_new.1 g with ⟨r, hr, e⟩ | ⟨r, hr, e⟩
        · rw [Prod.mk.injEq] at e
          have := leg _ _ (H.left r hr)
          rw [e.1, e.2, e2 r hr]
          exact ⟨this.1, by omega⟩
        · rw [Prod.mk.injEq] at e
          have := leg _ _ (H.left r hr)
          rw [e.1, e.2, e1 r hr, rules_symm hm]
          exact ⟨this.1, by omega⟩
    have hcan : IsCanonical (ofNest hN n) := by unfold IsCanonical; rw [hP]; exact H.canon hT hc
    have hne : ofNest hN n ≠ T := fun e => H.ne hT (by rw [← hP, e])
    have := hu _ hleg hcan hne
    omega
  have base : ∀ h, 2 ≤ h → (∀ r, r < h → (b1.1 + r, b1.2 - r) ∈ pairs T) → (∀ r, r < h → (d1.1 + r, d1.2 - r) ∈ pairs T) →
      ((b1.1 + h, b1.2 - h) ∈ pairs T → (b1.1 + h + 1, b1.2 - h - 1) ∈ pairs T) →
      ((d1.1 + h, d1.2 - h) ∈ pairs T → (d1.1 + h + 1, d1.2 - h - 1) ∈ pairs T) → Two (pairs T) b1.1 b1.2 d1.1 d1.2 h :=
    fun h p l r rl rr => ⟨p, l, r, by omega, ub.trans ud.symm, hhb, hhd, rl, rr⟩
  by_cases g : three b1 = true
  · have g' : three d1 = true := by rw [← q1]; exact g
    rw [ite_eq_left g, ite_eq_left g'] at q4
    obtain ⟨x1, x2⟩ := of_decide_eq_true g
    obtain ⟨x3, x4⟩ := of_decide_eq_true g'
    refine fin 3 (base 3 (by omega) (fun r hr => ?_) (fun r hr => ?_) (fun f => (x2 f).elim) fun f => (x4 f).elim) fun r hr => ?_
    · have : r = 0 ∨ r = 1 ∨ r = 2 := by omega
      rcases this with rfl | rfl | rfl
      exacts [tb, hhb.inner hc, x1]
    · have : r = 0 ∨ r = 1 ∨ r = 2 := by omega
      rcases this with rfl | rfl | rfl
      exacts [td, hhd.inner hc, x3]
    · have : r = 0 ∨ r = 1 ∨ r = 2 := by omega
      rcases this with rfl | rfl | rfl
      exacts [q2, q3, q4]
  · have g' : ¬ three d1 = true := by rw [← q1]; exact g
    have rest : ∀ c : Pair, ¬ three c = true → (c.1 + 2, c.2 - 2) ∈ pairs T → (c.1 + 2 + 1, c.2 - 2 - 1) ∈ pairs T := by
      intro c f1 f2
      by_contra f3
      exact f1 (decide_eq_true ⟨f2, by rw [show c.2 - 3 = c.2 - 2 - 1 by omega]; exact f3⟩)
    refine fin 2 (base 2 le_rfl (fun r hr => ?_) (fun r hr => ?_) (rest b1 g) (rest d1 g')) fun r hr => ?_
    · have : r = 0 ∨ r = 1 := by omega
      rcases this with rfl | rfl
      exacts [tb, hhb.inner hc]
    · have : r = 0 ∨ r = 1 := by omega
      rcases this with rfl | rfl
      exacts [td, hhd.inner hc]
    · have : r = 0 ∨ r = 1 := by omega
      rcases this with rfl | rfl
      exacts [q2, q3]

end Canonical
end Tier1
