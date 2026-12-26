/-
Strict Watson-Crick designability with crossing arcs, scoring by the number of pairs.  Definitions, and the exact answer for unrestricted matchings.

A structure on `n` sites is a matching: a finite set of arcs, no two of which share a site.  Arcs join complementary letters at distance greater than `θ`.  A matching `M` is
designable in a class `C` of matchings if for some word it is the only legal matching of maximum size in `C`.
* `unrestricted_bound`: with all crossings allowed, a designable matching has at most `2 (2θ + 1)` pairs, for every length of the word.
* `unrestricted_iff`: for `θ = 0` the designable matchings are exactly those with at most one pair, and those with two pairs on four sites.
Author: Pomirleanu Vlad-Andrei
-/
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Image
import Mathlib.Order.Interval.Finset.Nat
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Tauto
import Turner.Energy
namespace Pseudoknots.Crossing
open Turner (Base site legalWC)

abbrev Arc := ℕ × ℕ

/-! ## Matchings -/

/-- The site `i` is an end of the arc `p`. -/
def Touch (p : Arc) (i : ℕ) : Prop := i = p.1 ∨ i = p.2

/-- The arcs `p` and `q` cross. -/
def Cross (p q : Arc) : Prop := (p.1 < q.1 ∧ q.1 < p.2 ∧ p.2 < q.2) ∨ (q.1 < p.1 ∧ p.1 < q.2 ∧ q.2 < p.2)

/-- A matching on the sites `0, …, n - 1`: no site belongs to two arcs. -/
structure Matching (n : ℕ) (M : Finset Arc) : Prop where
  lt : ∀ p ∈ M, p.1 < p.2 ∧ p.2 < n
  one : ∀ p ∈ M, ∀ q ∈ M, ∀ i, Touch p i → Touch q i → p = q

/-- All arcs join complementary letters at distance greater than `θ`. -/
def Legal (θ : ℕ) (w : List Base) (M : Finset Arc) : Prop := ∀ p ∈ M, p.1 + θ < p.2 ∧ legalWC (site w p.1) (site w p.2) = true

/-- Classes of matchings. -/
abbrev Class := Finset Arc → Prop

/-- All matchings. -/
def unrestricted : Class := fun _ => True

/-- Secondary structures. -/
def noncrossing : Class := fun M => ∀ p ∈ M, ∀ q ∈ M, ¬ Cross p q

/-- The arcs can be drawn on two pages without crossings. -/
def twoPage : Class := fun M => ∃ c : Arc → Bool, ∀ p ∈ M, ∀ q ∈ M, Cross p q → c p ≠ c q

/-- The arcs of a stem are nested. -/
def Nested (S : Finset Arc) : Prop := ∀ p ∈ S, ∀ q ∈ S, p.1 < q.1 → q.2 < p.2

/-- **H-type pseudoknot**: two stems of nested arcs (with or without bulges), and every arc of the first stem crosses every arc of the second one. -/
def HType (M : Finset Arc) : Prop := ∃ S₁ S₂ : Finset Arc, S₁.Nonempty ∧ S₂.Nonempty ∧ M = S₁ ∪ S₂ ∧ Nested S₁ ∧ Nested S₂ ∧
  ∀ p ∈ S₁, ∀ q ∈ S₂, p.1 < q.1 ∧ q.1 < p.2 ∧ p.2 < q.2

/-- Noncrossing structures and H-type pseudoknots. -/
def hClass : Class := fun M => noncrossing M ∨ HType M

/-- For the word `w` the matching `M` is the only legal matching of maximum size in the class. -/
structure UniqueMax (C : Class) (θ n : ℕ) (w : List Base) (M : Finset Arc) : Prop where
  length : w.length = n
  matching : Matching n M
  legal : Legal θ w M
  mem : C M
  max : ∀ M', Matching n M' → Legal θ w M' → C M' → M' ≠ M → M'.card < M.card

/-- Some word has `M` as its unique maximum matching in the class. -/
def DesignableIn (C : Class) (θ n : ℕ) (M : Finset Arc) : Prop := ∃ w, UniqueMax C θ n w M

/-- A larger class has more competitors: a matching of the smaller class that is designable in the larger one is designable in the smaller one. -/
theorem DesignableIn.mono {C C' : Class} {θ n : ℕ} {M : Finset Arc} (h : ∀ M, C M → C' M) (hM : C M) (hd : DesignableIn C' θ n M) : DesignableIn C θ n M := by
  obtain ⟨w, h1, h2, h3, _, h5⟩ := hd
  exact ⟨w, h1, h2, h3, hM, fun M' a b c d => h5 M' a b (h M' c) d⟩

theorem noncrossing_twoPage {M : Finset Arc} (h : noncrossing M) : twoPage M := ⟨fun _ => true, fun p hp q hq hc => absurd hc (h p hp q hq)⟩

/-- H-type pseudoknots are two-page matchings. -/
theorem htype_twoPage {M : Finset Arc} (h : HType M) : twoPage M := by
  classical
  obtain ⟨S₁, S₂, _, _, rfl, n1, n2, hc⟩ := h
  have key : ∀ S : Finset Arc, Nested S → ∀ p ∈ S, ∀ q ∈ S, ¬ Cross p q := by
    intro S hS p hp q hq h
    rcases h with h | h
    · have := hS p hp q hq h.1; omega
    · have := hS q hq p hp h.1; omega
  refine ⟨fun p => decide (p ∈ S₁), fun p hp q hq h => ?_⟩
  by_cases h1 : p ∈ S₁ <;> by_cases h2 : q ∈ S₁
  · exact absurd h (key S₁ n1 p h1 q h2)
  · simp [h1, h2]
  · simp [h1, h2]
  · exact absurd h (key S₂ n2 p ((Finset.mem_union.1 hp).resolve_left h1) q ((Finset.mem_union.1 hq).resolve_left h2))

theorem hClass_twoPage {M : Finset Arc} (h : hClass M) : twoPage M := h.elim noncrossing_twoPage htype_twoPage

/-! ## Letters -/

/-- The complementary letter. -/
def comp : Base → Base
  | .A => .U | .U => .A | .C => .G | .G => .C

/-- `true` for A and U, `false` for C and G. -/
def col : Base → Bool
  | .A | .U => true
  | _ => false

/-- `true` for A and C. -/
def pos : Base → Bool
  | .A | .C => true
  | _ => false

theorem legal_iff {x y : Base} : legalWC x y = true ↔ y = comp x := by cases x <;> cases y <;> simp [legalWC, comp]
@[simp] theorem comp_comp (x : Base) : comp (comp x) = x := by cases x <;> rfl
@[simp] theorem col_comp (x : Base) : col (comp x) = col x := by cases x <;> rfl
@[simp] theorem pos_comp (x : Base) : pos (comp x) = !pos x := by cases x <;> rfl
theorem letter_ext {x y : Base} (h1 : col x = col y) (h2 : pos x = pos y) : x = y := by cases x <;> cases y <;> simp [col, pos] at *

/-- The arc with the ends `a` and `b`. -/
def arc (a b : ℕ) : Arc := if a < b then (a, b) else (b, a)

theorem touch_arc {a b i : ℕ} : Touch (arc a b) i ↔ i = a ∨ i = b := by
  unfold arc Touch
  split
  · rfl
  · exact or_comm

theorem arc_lt {a b n : ℕ} (h : a ≠ b) (ha : a < n) (hb : b < n) : (arc a b).1 < (arc a b).2 ∧ (arc a b).2 < n := by unfold arc; split <;> simp only <;> omega

theorem arc_far {a b θ : ℕ} (h : a + θ < b ∨ b + θ < a) : (arc a b).1 + θ < (arc a b).2 := by unfold arc; split <;> simp only <;> omega

theorem arc_wc {f : ℕ → Base} {a b : ℕ} (h : f b = comp (f a)) : f (arc a b).2 = comp (f (arc a b).1) := by unfold arc; split <;> simp [h]

theorem eq_arc {p : Arc} {a b : ℕ} (hp : p.1 < p.2) (h : a ≠ b) (ha : Touch p a) (hb : Touch p b) : p = arc a b := by
  unfold Touch at ha hb; unfold arc
  split <;> ext <;> simp only <;> omega

/-- The end with the letter A or C. -/
def alpha (f : ℕ → Base) (p : Arc) : ℕ := if pos (f p.1) then p.1 else p.2
/-- The other end. -/
def beta (f : ℕ → Base) (p : Arc) : ℕ := if pos (f p.1) then p.2 else p.1

section
variable {f : ℕ → Base} {p : Arc}

theorem touch_alpha : Touch p (alpha f p) := by unfold alpha Touch; split <;> simp
theorem touch_beta : Touch p (beta f p) := by unfold beta Touch; split <;> simp

theorem letters_ab (h : f p.2 = comp (f p.1)) : pos (f (alpha f p)) = true ∧ f (beta f p) = comp (f (alpha f p)) ∧ col (f (alpha f p)) = col (f p.1) := by
  unfold alpha beta
  by_cases h1 : pos (f p.1) = true
  · rw [ite_eq_left h1, ite_eq_left h1]; exact ⟨h1, h, rfl⟩
  · rw [ite_eq_right h1, ite_eq_right h1, h]
    have h2 : pos (f p.1) = false := by simpa using h1
    simp [h2]
end

/-! ## Counting sites -/

/-- The sites that belong to arcs. -/
def sites (M : Finset Arc) : Finset ℕ := M.image Prod.fst ∪ M.image Prod.snd

theorem mem_sites {M : Finset Arc} {i : ℕ} : i ∈ sites M ↔ ∃ p ∈ M, Touch p i := by
  simp only [sites, Finset.mem_union, Finset.mem_image, Touch]
  constructor
  · rintro (⟨p, hp, rfl⟩ | ⟨p, hp, rfl⟩)
    · exact ⟨p, hp, Or.inl rfl⟩
    · exact ⟨p, hp, Or.inr rfl⟩
  · rintro ⟨p, hp, rfl | rfl⟩
    · exact Or.inl ⟨p, hp, rfl⟩
    · exact Or.inr ⟨p, hp, rfl⟩

theorem card_sites {n : ℕ} {M : Finset Arc} (h : Matching n M) : (sites M).card = 2 * M.card := by
  have i1 : Set.InjOn Prod.fst (M : Set Arc) := fun p hp q hq e => h.one p hp q hq p.1 (Or.inl rfl) (Or.inl e)
  have i2 : Set.InjOn Prod.snd (M : Set Arc) := fun p hp q hq e => h.one p hp q hq p.2 (Or.inr rfl) (Or.inr e)
  have hd : Disjoint (M.image Prod.fst) (M.image Prod.snd) := by
    rw [Finset.disjoint_left]
    intro i h1 h2
    obtain ⟨p, hp, rfl⟩ := Finset.mem_image.1 h1
    obtain ⟨q, hq, e⟩ := Finset.mem_image.1 h2
    have := h.one p hp q hq p.1 (Or.inl rfl) (Or.inr e.symm)
    subst this
    have := (h.lt p hp).1
    omega
  rw [sites, Finset.card_union_of_disjoint hd, Finset.card_image_of_injOn i1, Finset.card_image_of_injOn i2]
  ring

theorem sites_subset {n : ℕ} {M : Finset Arc} (h : Matching n M) : sites M ⊆ Finset.range n := by
  intro i hi
  obtain ⟨p, hp, ht⟩ := mem_sites.1 hi
  have := h.lt p hp
  rw [Finset.mem_range]
  rcases ht with rfl | rfl <;> omega

theorem two_card_le {n : ℕ} {M : Finset Arc} (h : Matching n M) : 2 * M.card ≤ n := by
  rw [← card_sites h]
  exact (Finset.card_le_card (sites_subset h)).trans (Finset.card_range n).le

/-- If not all sites are paired, there is an unpaired site. -/
theorem exists_free {n : ℕ} {M : Finset Arc} (h : Matching n M) (hn : 2 * M.card < n) : ∃ u, u < n ∧ ∀ p ∈ M, ¬ Touch p u := by
  by_contra hc
  push Not at hc
  have : Finset.range n ⊆ sites M := fun i hi => by
    obtain ⟨p, hp, ht⟩ := hc i (Finset.mem_range.1 hi)
    exact mem_sites.2 ⟨p, hp, ht⟩
  have := Finset.card_le_card this
  rw [Finset.card_range, card_sites h] at this
  omega

/-- If the number of arcs is `n / 2`, all sites are paired. -/
theorem covered {n : ℕ} {M : Finset Arc} (h : Matching n M) (hn : n ≤ 2 * M.card) {i : ℕ} (hi : i < n) : ∃ p ∈ M, Touch p i := by
  have : sites M = Finset.range n := Finset.eq_of_subset_of_card_le (sites_subset h) (by rw [Finset.card_range, card_sites h]; exact hn)
  exact mem_sites.1 (this ▸ Finset.mem_range.2 hi)

/-! ## Rerouting along a cycle -/

/-- Every map of a nonempty finite set to itself permutes some nonempty subset. -/
theorem exists_cycle {α : Type} [DecidableEq α] (g : α → α) : ∀ (m : ℕ) (K : Finset α), K.card ≤ m → K.Nonempty → (∀ p ∈ K, g p ∈ K) →
    ∃ D, D ⊆ K ∧ D.Nonempty ∧ D.image g = D
  | 0, K, h, hn, _ => by have := Finset.card_pos.2 hn; omega
  | m + 1, K, h, hn, hg => by
    have hs : K.image g ⊆ K := fun x hx => by obtain ⟨p, hp, rfl⟩ := Finset.mem_image.1 hx; exact hg p hp
    by_cases he : K.image g = K
    · exact ⟨K, Finset.Subset.refl _, hn, he⟩
    · have hlt := Finset.card_lt_card (Finset.ssubset_iff_subset_ne.2 ⟨hs, he⟩)
      obtain ⟨D, h1, h2, h3⟩ := exists_cycle g m (K.image g) (by omega) (hn.image g) fun p hp => Finset.mem_image_of_mem g (hs hp)
      exact ⟨D, h1.trans hs, h2, h3⟩

/-- **One colour has at most `2θ + 1` pairs**: otherwise every arc can be rerouted to another one, and a cycle of reroutings gives a second matching of the same size. -/
theorem color_bound {θ n : ℕ} {w : List Base} {M : Finset Arc} (h : UniqueMax unrestricted θ n w M) (c : Bool) :
    (M.filter fun p => col (site w p.1) = c).card ≤ 2 * θ + 1 := by
  classical
  set f := site w
  set K := M.filter fun p => col (f p.1) = c with hK
  have hKM : ∀ p ∈ K, p ∈ M := fun p hp => (Finset.mem_filter.1 hp).1
  have hwc : ∀ p ∈ M, f p.2 = comp (f p.1) := fun p hp => legal_iff.1 (h.legal p hp).2
  have hone := h.matching.one
  have hrange : ∀ p ∈ M, ∀ i, Touch p i → i < n := fun p hp i ht => by
    have := h.matching.lt p hp
    rcases ht with rfl | rfl <;> omega
  -- letters at the ends
  have lab : ∀ p ∈ K, ∀ q ∈ K, f (alpha f p) = f (alpha f q) ∧ f (beta f q) = comp (f (alpha f p)) := by
    intro p hp q hq
    obtain ⟨a1, a2, a3⟩ := letters_ab (hwc p (hKM p hp))
    obtain ⟨b1, b2, b3⟩ := letters_ab (hwc q (hKM q hq))
    have e : f (alpha f p) = f (alpha f q) := letter_ext (by rw [a3, b3, (Finset.mem_filter.1 hp).2, (Finset.mem_filter.1 hq).2]) (by rw [a1, b1])
    exact ⟨e, by rw [b2, e]⟩
  have hab : ∀ p ∈ K, ∀ q ∈ K, alpha f p ≠ beta f q := by
    intro p hp q hq e
    have h1 := (letters_ab (hwc p (hKM p hp))).1
    have h2 := (lab p hp q hq).2
    rw [← e] at h2
    have := congrArg pos h2
    rw [pos_comp, h1] at this
    simp at this
  by_contra hcard
  -- every arc has a partner that is far enough
  have hg : ∀ p, ∃ q, p ∈ K → q ∈ K ∧ q ≠ p ∧ (alpha f p + θ < beta f q ∨ beta f q + θ < alpha f p) := by
    intro p
    by_cases hp : p ∈ K
    · by_contra hn
      push Not at hn
      have hsub : (K.erase p).image (beta f) ⊆ (Finset.Icc (alpha f p - θ) (alpha f p + θ)).erase (alpha f p) := by
        intro x hx
        obtain ⟨q, hq, rfl⟩ := Finset.mem_image.1 hx
        obtain ⟨hq1, hq2⟩ := Finset.mem_erase.1 hq
        obtain ⟨_, h2⟩ := hn q
        have h2 := h2 hq2 hq1
        exact Finset.mem_erase.2 ⟨(hab p hp q hq2).symm, Finset.mem_Icc.2 (by omega)⟩
      have hinj : Set.InjOn (beta f) (K.erase p : Set Arc) := by
        intro q hq r hr e
        have hq := hKM _ (Finset.mem_of_mem_erase (Finset.mem_coe.1 hq))
        have hr := hKM _ (Finset.mem_of_mem_erase (Finset.mem_coe.1 hr))
        exact hone q hq r hr _ touch_beta (by rw [e]; exact touch_beta)
      have h1 := Finset.card_le_card hsub
      rw [Finset.card_image_of_injOn hinj, Finset.card_erase_of_mem hp, Finset.card_erase_of_mem (Finset.mem_Icc.2 (by omega)), Nat.card_Icc] at h1
      omega
    · exact ⟨p, fun h => absurd h hp⟩
  choose g hg using hg
  obtain ⟨D, hDK, hDne, hD⟩ := exists_cycle g K.card K le_rfl (Finset.card_pos.1 (by omega)) fun p hp => (hg p hp).1
  have hgD : ∀ p ∈ D, g p ∈ D := fun p hp => by rw [← hD]; exact Finset.mem_image_of_mem g hp
  have hginj : Set.InjOn g (D : Set Arc) := Finset.injOn_of_card_image_eq (by rw [hD])
  have hDM : ∀ p ∈ D, p ∈ M := fun p hp => hKM p (hDK hp)
  let φ : Arc → Arc := fun p => arc (alpha f p) (beta f (g p))
  -- new arcs that touch a common site are equal
  have hφ : ∀ p ∈ D, ∀ q ∈ D, ∀ i, Touch (φ p) i → Touch (φ q) i → p = q := by
    intro p hp q hq i h1 h2
    rcases touch_arc.1 h1 with h1 | h1 <;> rcases touch_arc.1 h2 with h2 | h2
    · exact hone p (hDM p hp) q (hDM q hq) i (by rw [h1]; exact touch_alpha) (by rw [h2]; exact touch_alpha)
    · exact absurd (h1.symm.trans h2) (hab p (hDK hp) (g q) (hDK (hgD q hq)))
    · exact absurd (h2.symm.trans h1) (hab q (hDK hq) (g p) (hDK (hgD p hp)))
    · exact hginj hp hq (hone (g p) (hDM _ (hgD p hp)) (g q) (hDM _ (hgD q hq)) i (by rw [h1]; exact touch_beta) (by rw [h2]; exact touch_beta))
  -- new arcs do not touch old arcs outside the cycle
  have hold : ∀ p ∈ D, ∀ x ∈ M, ∀ i, Touch (φ p) i → Touch x i → x ∈ D := by
    intro p hp x hx i h1 h2
    rcases touch_arc.1 h1 with h1 | h1
    · have := hone p (hDM p hp) x hx i (by rw [h1]; exact touch_alpha) h2; rwa [← this]
    · have := hone (g p) (hDM _ (hgD p hp)) x hx i (by rw [h1]; exact touch_beta) h2; rw [← this]; exact hgD p hp
  have hinjφ : Set.InjOn φ (D : Set Arc) := fun p hp q hq e => hφ p hp q hq (alpha f p) (touch_arc.2 (Or.inl rfl)) (by rw [← e]; exact touch_arc.2 (Or.inl rfl))
  have hdis : Disjoint (M \ D) (D.image φ) := by
    rw [Finset.disjoint_left]
    intro x h1 h2
    obtain ⟨p, hp, rfl⟩ := Finset.mem_image.1 h2
    obtain ⟨h3, h4⟩ := Finset.mem_sdiff.1 h1
    exact h4 (hold p hp _ h3 (alpha f p) (touch_arc.2 (Or.inl rfl)) (touch_arc.2 (Or.inl rfl)))
  have hcard' : (M \ D ∪ D.image φ).card = M.card := by
    rw [Finset.card_union_of_disjoint hdis, Finset.card_image_of_injOn hinjφ]
    exact Finset.card_sdiff_add_card_eq_card fun p hp => hDM p hp
  have hmatch : Matching n (M \ D ∪ D.image φ) := by
    refine ⟨fun x hx => ?_, fun x hx y hy i h1 h2 => ?_⟩
    · rcases Finset.mem_union.1 hx with hx | hx
      · exact h.matching.lt x (Finset.mem_sdiff.1 hx).1
      · obtain ⟨p, hp, rfl⟩ := Finset.mem_image.1 hx
        exact arc_lt (hab p (hDK hp) (g p) (hDK (hgD p hp))) (hrange p (hDM p hp) _ touch_alpha) (hrange (g p) (hDM _ (hgD p hp)) _ touch_beta)
    · rcases Finset.mem_union.1 hx with hx | hx <;> rcases Finset.mem_union.1 hy with hy | hy
      · exact hone x (Finset.mem_sdiff.1 hx).1 y (Finset.mem_sdiff.1 hy).1 i h1 h2
      · obtain ⟨q, hq, rfl⟩ := Finset.mem_image.1 hy
        exact absurd (hold q hq x (Finset.mem_sdiff.1 hx).1 i h2 h1) (Finset.mem_sdiff.1 hx).2
      · obtain ⟨p, hp, rfl⟩ := Finset.mem_image.1 hx
        exact absurd (hold p hp y (Finset.mem_sdiff.1 hy).1 i h1 h2) (Finset.mem_sdiff.1 hy).2
      · obtain ⟨p, hp, rfl⟩ := Finset.mem_image.1 hx
        obtain ⟨q, hq, rfl⟩ := Finset.mem_image.1 hy
        rw [hφ p hp q hq i h1 h2]
  have hlegal : Legal θ w (M \ D ∪ D.image φ) := by
    intro x hx
    rcases Finset.mem_union.1 hx with hx | hx
    · exact h.legal x (Finset.mem_sdiff.1 hx).1
    · obtain ⟨p, hp, rfl⟩ := Finset.mem_image.1 hx
      exact ⟨arc_far (hg p (hDK hp)).2.2, legal_iff.2 (arc_wc (f := f) (lab p (hDK hp) (g p) (hDK (hgD p hp))).2)⟩
  have hne : M \ D ∪ D.image φ ≠ M := by
    intro e
    obtain ⟨p, hp⟩ := hDne
    have h1 : φ p ∈ M := by rw [← e]; exact Finset.mem_union_right _ (Finset.mem_image_of_mem φ hp)
    have h2 := hone (φ p) h1 p (hDM p hp) (alpha f p) (touch_arc.2 (Or.inl rfl)) touch_alpha
    have h3 := hone (φ p) h1 (g p) (hDM _ (hgD p hp)) (beta f (g p)) (touch_arc.2 (Or.inr rfl)) touch_beta
    exact (hg p (hDK hp)).2.1 (h3.symm.trans h2)
  have := h.max _ hmatch hlegal trivial hne
  omega

/-- **Unrestricted crossings, every `θ`**: a designable matching has at most `2 (2θ + 1)` pairs, however long the word is. -/
theorem unrestricted_bound {θ n : ℕ} {M : Finset Arc} (h : DesignableIn unrestricted θ n M) : M.card ≤ 2 * (2 * θ + 1) := by
  obtain ⟨w, h⟩ := h
  have h1 := color_bound h true
  have h2 := color_bound h false
  have h3 := Finset.card_filter_add_card_filter_not (s := M) fun p => col (site w p.1) = true
  simp only [Bool.not_eq_true] at h3
  omega

/-! ## An unpaired site -/

/-- Replace the arc `p` by the arc from an unpaired site `u` to the end `z` of `p`. -/
theorem swap_free {θ n : ℕ} {w : List Base} {M : Finset Arc} (hm : Matching n M) (hl : Legal θ w M) {u z : ℕ} {p : Arc} (hu : u < n) (hf : ∀ q ∈ M, ¬ Touch q u)
    (hp : p ∈ M) (hz : Touch p z) (hc : site w z = comp (site w u)) (hfar : u + θ < z ∨ z + θ < u) :
    Matching n (insert (arc u z) (M.erase p)) ∧ Legal θ w (insert (arc u z) (M.erase p)) ∧ (insert (arc u z) (M.erase p)).card = M.card ∧
    insert (arc u z) (M.erase p) ≠ M := by
  have hzn : z < n := by have := hm.lt p hp; rcases hz with rfl | rfl <;> omega
  have huz : u ≠ z := by omega
  have htu : Touch (arc u z) u := touch_arc.2 (Or.inl rfl)
  have hnot : arc u z ∉ M := fun h => hf _ h htu
  have hout : ∀ q ∈ M.erase p, ∀ i, Touch q i → ¬ Touch (arc u z) i := by
    intro q hq i h1 h2
    obtain ⟨h3, h4⟩ := Finset.mem_erase.1 hq
    rcases touch_arc.1 h2 with rfl | rfl
    · exact hf q h4 h1
    · exact h3 (hm.one q h4 p hp _ h1 hz)
  refine ⟨⟨fun q hq => ?_, fun x hx y hy i h1 h2 => ?_⟩, fun q hq => ?_, ?_, fun e => hnot (e ▸ Finset.mem_insert_self _ _)⟩
  · rcases Finset.mem_insert.1 hq with rfl | hq
    · exact arc_lt huz hu hzn
    · exact hm.lt q (Finset.mem_of_mem_erase hq)
  · rcases Finset.mem_insert.1 hx with rfl | hx <;> rcases Finset.mem_insert.1 hy with rfl | hy
    · rfl
    · exact absurd h1 (hout y hy i h2)
    · exact absurd h2 (hout x hx i h1)
    · exact hm.one x (Finset.mem_of_mem_erase hx) y (Finset.mem_of_mem_erase hy) i h1 h2
  · rcases Finset.mem_insert.1 hq with rfl | hq
    · exact ⟨arc_far hfar, legal_iff.2 (arc_wc (f := site w) hc)⟩
    · exact hl q (Finset.mem_of_mem_erase hq)
  · rw [Finset.card_insert_of_notMem fun h => hnot (Finset.mem_of_mem_erase h), Finset.card_erase_of_mem hp]
    have := Finset.card_pos.2 ⟨p, hp⟩; omega

/-- An arc with the colour of the letter `x` has an end with the complementary letter. -/
theorem end_of_color {f : ℕ → Base} {p : Arc} (h : f p.2 = comp (f p.1)) {x : Base} (hc : col (f p.1) = col x) : ∃ z, Touch p z ∧ f z = comp x := by
  by_cases hx : f p.1 = x
  · exact ⟨p.2, Or.inr rfl, by rw [h, hx]⟩
  · refine ⟨p.1, Or.inl rfl, letter_ext (by rw [hc, col_comp]) ?_⟩
    rw [pos_comp]
    cases h1 : pos (f p.1) <;> cases h2 : pos x <;> simp
    · exact hx (letter_ext hc (by rw [h1, h2]))
    · exact hx (letter_ext hc (by rw [h1, h2]))

/-! ## The exact answer for `θ = 0` -/

/-- The word with the letters `f 0, …, f (n - 1)`. -/
def word (n : ℕ) (f : ℕ → Base) : List Base := (List.range n).map f

theorem length_word (n : ℕ) (f : ℕ → Base) : (word n f).length = n := by simp [word]
theorem site_word {n : ℕ} {f : ℕ → Base} {i : ℕ} (h : i < n) : site (word n f) i = f i := by
  simp [site, word, List.getD_eq_getElem?_getD, h]

/-- If all legal arcs of a word belong to `M`, then `M` is its unique maximum matching, in every class. -/
theorem uniqueMax_of_all {C : Class} {θ n : ℕ} {f : ℕ → Base} {M : Finset Arc} (hm : Matching n M) (hl : ∀ p ∈ M, p.1 + θ < p.2 ∧ f p.2 = comp (f p.1)) (hC : C M)
    (h : ∀ p : Arc, p.1 < p.2 → p.2 < n → f p.2 = comp (f p.1) → p ∈ M) : UniqueMax C θ n (word n f) M := by
  refine ⟨length_word n f, hm, fun p hp => ?_, hC, fun M' h1 h2 _ hne => ?_⟩
  · have := hm.lt p hp
    rw [site_word (by omega), site_word (by omega)]; exact ⟨(hl p hp).1, legal_iff.2 (hl p hp).2⟩
  · refine Finset.card_lt_card (Finset.ssubset_iff_subset_ne.2 ⟨fun p hp => ?_, hne⟩)
    have h3 := h1.lt p hp
    have h4 := (h2 p hp).2
    rw [site_word (by omega), site_word (by omega)] at h4
    exact h p h3.1 h3.2 (legal_iff.1 h4)

/-- **Unrestricted crossings, `θ = 0`, exact characterization**: designable are the matchings with at most one pair, and those with two pairs on four sites.  All
other matchings, with or without crossings, have no design. -/
theorem unrestricted_iff {n : ℕ} {M : Finset Arc} (hm : Matching n M) : DesignableIn unrestricted 0 n M ↔ M.card ≤ 1 ∨ (M.card = 2 ∧ n = 4) := by
  classical
  constructor
  · intro hd
    have h2 := unrestricted_bound hd
    by_contra hc
    push Not at hc
    have hM : M.card = 2 := by omega
    have hn := hc.2 hM
    have hn' := two_card_le hm
    obtain ⟨w, h⟩ := hd
    obtain ⟨u, hu, hf⟩ := exists_free hm (by omega)
    have h3 := Finset.card_filter_add_card_filter_not (s := M) fun p => col (site w p.1) = col (site w u)
    have h4 := color_bound h (col (site w u))
    have h5 := color_bound h (!col (site w u))
    have e : (M.filter fun p => ¬ col (site w p.1) = col (site w u)) = M.filter fun p => col (site w p.1) = !col (site w u) := by
      refine Finset.filter_congr fun p _ => ?_
      cases col (site w p.1) <;> cases col (site w u) <;> simp
    rw [e] at h3
    obtain ⟨p, hp⟩ := Finset.card_pos.1 (show 0 < (M.filter fun p => col (site w p.1) = col (site w u)).card by omega)
    obtain ⟨hp, hcol⟩ := Finset.mem_filter.1 hp
    obtain ⟨z, hz, hz'⟩ := end_of_color (legal_iff.1 (h.legal p hp).2) hcol
    have huz : u ≠ z := fun e => hf p hp (e ▸ hz)
    obtain ⟨s1, s2, s3, s4⟩ := swap_free hm h.legal hu hf hp hz hz' (by omega)
    have := h.max _ s1 s2 trivial s4
    omega
  · intro h
    have h' : M.card = 0 ∨ M.card = 1 ∨ (M.card = 2 ∧ n = 4) := by omega
    clear h
    rcases h' with h | h | ⟨h, rfl⟩
    · obtain rfl := Finset.card_eq_zero.1 h
      exact ⟨_, uniqueMax_of_all (f := fun _ => .A) hm (by simp) trivial (by simp [comp])⟩
    · obtain ⟨p, rfl⟩ := Finset.card_eq_one.1 h
      have hp := hm.lt p (Finset.mem_singleton_self p)
      refine ⟨_, uniqueMax_of_all (f := fun i => if i = p.1 then .A else if i = p.2 then .U else .C) hm ?_ trivial ?_⟩
      · intro q hq
        obtain rfl := Finset.mem_singleton.1 hq
        refine ⟨by omega, ?_⟩
        rw [ite_eq_left rfl, ite_eq_right (by omega), ite_eq_left rfl]; rfl
      · intro q h1 _ h3
        rw [Finset.mem_singleton]
        split_ifs at h3 <;> simp [comp] at h3 <;> (ext <;> omega)
    · obtain ⟨p, q, hpq, rfl⟩ := Finset.card_eq_two.1 h
      have hp := hm.lt p (by simp)
      have hq := hm.lt q (by simp)
      have hdis : ∀ i, Touch p i → ¬ Touch q i := fun i h1 h2 => hpq (hm.one p (by simp) q (by simp) i h1 h2)
      have d1 := hdis p.1 (Or.inl rfl)
      have d2 := hdis p.2 (Or.inr rfl)
      unfold Touch at d1 d2
      push Not at d1 d2
      refine ⟨_, uniqueMax_of_all (f := fun i => if i = p.1 then .A else if i = p.2 then .U else if i = q.1 then .C else .G) hm ?_ trivial ?_⟩
      · intro r hr
        rcases Finset.mem_insert.1 hr with rfl | hr
        · refine ⟨by omega, ?_⟩
          rw [ite_eq_left rfl, ite_eq_right (by omega), ite_eq_left rfl]; rfl
        · obtain rfl := Finset.mem_singleton.1 hr
          refine ⟨by omega, ?_⟩
          rw [ite_eq_right d1.1.symm, ite_eq_right d2.1.symm, ite_eq_left rfl, ite_eq_right d1.2.symm, ite_eq_right d2.2.symm, ite_eq_right (by omega)]; rfl
      · intro r h1 h2 h3
        rw [Finset.mem_insert, Finset.mem_singleton]
        split_ifs at h3 <;> simp [comp] at h3 <;> first | (left; ext <;> omega) | (right; ext <;> omega)

end Pseudoknots.Crossing
