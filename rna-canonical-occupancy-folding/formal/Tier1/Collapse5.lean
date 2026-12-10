/-
Canonical designability for minimum span 0, and for loops with five helices.

`Collapse.lean` treats minimum span `θ ≥ 1` and loops with at most four helices.  Here:
* `canonical_zero`: for `θ = 0` every canonical target in which each loop has at most four helices is designable.
* `canonical_five`: for `θ ≥ 1` every canonical target in which each loop has at most five helices is designable, except possibly targets with a
  five-helix loop whose inner helices all have exactly two pairs, are no hairpins, and are separated by unpaired sites (`FiveOK`).
Both hold for Watson-Crick pairs, unit wobble pairs and weighted wobble pairs, and the target and its rivals are canonical.
Author: Pomirleanu Vlad-Andrei
-/
import Tier1.LettersGood
import Tier1.Collapse
import Mathlib.Algebra.Order.BigOperators.Group.Finset
set_option autoImplicit false
namespace Tier1
namespace Canonical
open Finset RNA RNAComplexity

/-! ## Counting letters -/

section Count
variable {S T : Finset Pair} {w : ℕ → Nucleotide}

/-- Two pairs with a common site are equal. -/
theorem Nest.share (hS : Nest S) {a b : Pair} (ha : a ∈ S) (hb : b ∈ S) {p : ℕ} (h1 : p = a.1 ∨ p = a.2) (h2 : p = b.1 ∨ p = b.2) : a = b := by
  rcases h1 with h1 | h1 <;> rcases h2 with h2 | h2
  · have e : a.1 = b.1 := by omega
    exact Prod.ext e (hS.left (i := a.1) ha (by rw [e]; exact hb))
  · exact (hS.mixed (i := b.1) (j := p) (k := a.2) (by rw [h2]; exact hb) (by rw [h1]; exact ha)).elim
  · exact (hS.mixed (i := a.1) (j := p) (k := b.2) (by rw [h1]; exact ha) (by rw [h2]; exact hb)).elim
  · have e : a.2 = b.2 := by omega
    exact Prod.ext (hS.right (k := a.2) ha (by rw [e]; exact hb)) e

/-- The wobble pairs as a relation on letters. -/
def Wob (x y : Nucleotide) : Prop := (x = .G ∧ y = .U) ∨ (x = .U ∧ y = .G)

/-- A pair with a letter `C` is a pair of `C` and `G`. -/
theorem cg_of {x y : Nucleotide} (h : y = x.comp ∨ Wob x y) (hc : x = .C ∨ y = .C) : (x = .C ∧ y = .G) ∨ (x = .G ∧ y = .C) := by
  unfold Wob at h
  revert h hc
  cases x <;> cases y <;> simp

/-- The end of a pair with the letter `C` or `U`. -/
def cu (w : ℕ → Nucleotide) (a : Pair) : ℕ := if w a.1 = .C ∨ w a.1 = .U then a.1 else a.2

/-- The end of a pair with the letter `x`. -/
def endOf (w : ℕ → Nucleotide) (x : Nucleotide) (a : Pair) : ℕ := if w a.1 = x then a.1 else a.2

theorem cu_mem (a : Pair) : cu w a = a.1 ∨ cu w a = a.2 := by unfold cu; split <;> simp
theorem endOf_mem (x : Nucleotide) (a : Pair) : endOf w x a = a.1 ∨ endOf w x a = a.2 := by unfold endOf; split <;> simp

theorem cu_letter {a : Pair} (h : w a.2 = (w a.1).comp ∨ Wob (w a.1) (w a.2)) : w (cu w a) = .C ∨ w (cu w a) = .U := by
  unfold cu
  split
  · assumption
  · rename_i g
    rcases h with h | h | h
    · rw [h]
      cases e : w a.1 <;> rw [e] at g <;> simp at g ⊢
    · exact Or.inr h.2
    · exact (g (Or.inr h.1)).elim

/-- **A rival with as many pairs as the target uses all letters `C`, `G`, `U`, and only Watson-Crick pairs.** -/
theorem saturate (hS : Nest S) (hT : Nest T) (cT : ∀ i j, (i, j) ∈ T → w j = (w i).comp) (uT : ∀ p, w p ≠ .A → Paired T p)
    (lS : ∀ i j, (i, j) ∈ S → w j = (w i).comp ∨ Wob (w i) (w j)) (hc : T.card ≤ S.card) :
    (∀ i j, (i, j) ∈ S → w j = (w i).comp) ∧ ∀ p, w p ≠ .A → Paired S p := by
  classical
  have inj : ∀ {R : Finset Pair} (f : Pair → ℕ), Nest R → (∀ a, f a = a.1 ∨ f a = a.2) → Set.InjOn f R := by
    intro R f hR hf a ha b hb e
    exact hR.share ha hb (hf a) (by have := hf b; rw [← e] at this; exact this)
  -- sites with the letters `C` and `U`
  have hT1 : ∀ p, (w p = .C ∨ w p = .U) → p ∈ T.image (cu w) := by
    intro p hp
    obtain ⟨q, hq | hq⟩ := uT p (by rcases hp with h | h <;> rw [h] <;> decide)
    · refine mem_image.2 ⟨_, hq, ?_⟩
      unfold cu; rw [ite_eq_left hp]
    · refine mem_image.2 ⟨_, hq, ?_⟩
      have := cT q p hq
      unfold cu
      rw [ite_eq_right]
      intro g
      simp only at g
      rw [this] at hp
      rcases g with g | g <;> rw [g] at hp <;> simp at hp
  have sub : S.image (cu w) ⊆ T.image (cu w) := by
    intro p hp
    obtain ⟨a, ha, rfl⟩ := mem_image.1 hp
    exact hT1 _ (cu_letter (lS a.1 a.2 ha))
  have eq1 : S.image (cu w) = T.image (cu w) := by
    refine eq_of_subset_of_card_le sub ?_
    rw [card_image_of_injOn (inj _ hT cu_mem), card_image_of_injOn (inj _ hS cu_mem)]; exact hc
  have covCU : ∀ p, (w p = .C ∨ w p = .U) → ∃ a ∈ S, cu w a = p := by
    intro p hp
    have := hT1 p hp
    rw [← eq1] at this
    exact mem_image.1 this
  -- pairs with the letter `C`
  have key : ∀ {R : Finset Pair}, (∀ i j, (i, j) ∈ R → w j = (w i).comp ∨ Wob (w i) (w j)) → ∀ a ∈ R.filter (fun a => w a.1 = .C ∨ w a.2 = .C),
      w (endOf w .C a) = .C ∧ w (endOf w .G a) = .G := by
    intro R hR a ha
    obtain ⟨a1, a2⟩ := mem_filter.1 ha
    unfold endOf
    rcases cg_of (hR a.1 a.2 a1) a2 with ⟨g1, g2⟩ | ⟨g1, g2⟩
    · rw [ite_eq_left g1, ite_eq_right (by rw [g1]; decide)]; exact ⟨g1, g2⟩
    · rw [ite_eq_left g1, ite_eq_right (by rw [g1]; decide)]; exact ⟨g2, g1⟩
  have lT : ∀ i j, (i, j) ∈ T → w j = (w i).comp ∨ Wob (w i) (w j) := fun i j h => Or.inl (cT i j h)
  have c1 : (T.filter fun a => w a.1 = .C ∨ w a.2 = .C).card ≤ (S.filter fun a => w a.1 = .C ∨ w a.2 = .C).card := by
    rw [← card_image_of_injOn ((inj (endOf w .C) hT (endOf_mem .C)).mono (by intro a ha; exact (mem_filter.1 ha).1)),
      ← card_image_of_injOn ((inj (endOf w .C) hS (endOf_mem .C)).mono (by intro a ha; exact (mem_filter.1 ha).1))]
    refine card_le_card fun p hp => ?_
    obtain ⟨a, ha, rfl⟩ := mem_image.1 hp
    have h1 := (key lT a ha).1
    obtain ⟨b, hb, e⟩ := covCU _ (Or.inl h1)
    have h2 : w b.1 = .C ∨ w b.2 = .C := by
      rcases cu_mem (w := w) b with g | g
      · left; rw [← g, e]; exact h1
      · right; rw [← g, e]; exact h1
    refine mem_image.2 ⟨b, mem_filter.2 ⟨hb, h2⟩, ?_⟩
    rw [← e]
    unfold endOf cu
    rcases cg_of (lS b.1 b.2 hb) h2 with ⟨g1, g2⟩ | ⟨g1, g2⟩
    · rw [ite_eq_left g1, ite_eq_left (Or.inl g1)]
    · rw [ite_eq_right (by rw [g1]; decide), ite_eq_right (by rw [g1]; decide)]
  have eq2 : (S.filter fun a => w a.1 = .C ∨ w a.2 = .C).image (endOf w .G) = (T.filter fun a => w a.1 = .C ∨ w a.2 = .C).image (endOf w .G) := by
    refine eq_of_subset_of_card_le (fun p hp => ?_) ?_
    · obtain ⟨a, ha, rfl⟩ := mem_image.1 hp
      have h1 := (key lS a ha).2
      generalize endOf w .G a = p at *
      obtain ⟨q, hq | hq⟩ := uT p (by rw [h1]; decide)
      · have := cT p q hq
        refine mem_image.2 ⟨(p, q), mem_filter.2 ⟨hq, Or.inr (by rw [this, h1]; rfl)⟩, ?_⟩
        unfold endOf; simp only; rw [ite_eq_left h1]
      · have := cT q p hq
        have h2 : w q = .C := by rw [← Nucleotide.comp_comp (w q), ← this, h1]; rfl
        refine mem_image.2 ⟨(q, p), mem_filter.2 ⟨hq, Or.inl h2⟩, ?_⟩
        unfold endOf; simp only; rw [ite_eq_right (by rw [h2]; decide)]
    · rw [card_image_of_injOn ((inj (endOf w .G) hT (endOf_mem .G)).mono (by intro a ha; exact (mem_filter.1 ha).1)),
        card_image_of_injOn ((inj (endOf w .G) hS (endOf_mem .G)).mono (by intro a ha; exact (mem_filter.1 ha).1))]
      exact c1
  have covG : ∀ p, w p = .G → ∃ a ∈ S, (w a.1 = .C ∨ w a.2 = .C) ∧ (p = a.1 ∨ p = a.2) := by
    intro p hp
    have : p ∈ (T.filter fun a => w a.1 = .C ∨ w a.2 = .C).image (endOf w .G) := by
      obtain ⟨q, hq | hq⟩ := uT p (by rw [hp]; decide)
      · have := cT p q hq
        refine mem_image.2 ⟨(p, q), mem_filter.2 ⟨hq, Or.inr (by rw [this, hp]; rfl)⟩, ?_⟩
        unfold endOf; simp only; rw [ite_eq_left hp]
      · have := cT q p hq
        have h2 : w q = .C := by rw [← Nucleotide.comp_comp (w q), ← this, hp]; rfl
        refine mem_image.2 ⟨(q, p), mem_filter.2 ⟨hq, Or.inl h2⟩, ?_⟩
        unfold endOf; simp only; rw [ite_eq_right (by rw [h2]; decide)]
    rw [← eq2] at this
    obtain ⟨a, ha, e⟩ := mem_image.1 this
    obtain ⟨a1, a2⟩ := mem_filter.1 ha
    refine ⟨a, a1, a2, ?_⟩
    rw [← e]; exact endOf_mem .G a
  refine ⟨fun i j h => (lS i j h).resolve_right fun g => ?_, fun p hp => ?_⟩
  · have : ∃ p, w p = .G ∧ (p = i ∨ p = j) := by
      rcases g with g | g
      · exact ⟨i, g.1, Or.inl rfl⟩
      · exact ⟨j, g.2, Or.inr rfl⟩
    obtain ⟨p, p1, p2⟩ := this
    obtain ⟨a, a1, a2, a3⟩ := covG p p1
    have e := hS.share a1 h a3 p2
    rw [e] at a2
    simp only at a2
    rcases g with g | g <;> rw [g.1, g.2] at a2 <;> simp at a2
  · have paired : ∀ a ∈ S, p = a.1 ∨ p = a.2 → Paired S p := by
      rintro a ha (rfl | rfl)
      · exact ⟨a.2, Or.inl ha⟩
      · exact ⟨a.1, Or.inr ha⟩
    cases e : w p with
    | A => exact (hp e).elim
    | C =>
      obtain ⟨a, ha, h1⟩ := covCU p (Or.inl e)
      exact paired a ha (by rw [← h1]; exact cu_mem a)
    | U =>
      obtain ⟨a, ha, h1⟩ := covCU p (Or.inr e)
      exact paired a ha (by rw [← h1]; exact cu_mem a)
    | G =>
      obtain ⟨a, ha, _, h1⟩ := covG p e
      exact paired a ha h1

end Count

/-! ## The word of a target -/

variable {n : ℕ}

theorem card_pairs (S : SecondaryStructure n) : (pairs S).card = S.arcs.card := by
  unfold pairs
  refine card_image_of_injOn fun a _ b _ e => ?_
  have e : (a.left.val, a.right.val) = (b.left.val, b.right.val) := e
  rw [Prod.mk.injEq] at e
  exact Arc.ext (Fin.ext e.1) (Fin.ext e.2)

/-- The three rules: Watson-Crick pairs have the largest weight, and wobble pairs are the only other pairs. -/
theorem rule_spec4 {wt : Nucleotide → Nucleotide → ℕ} (h : wt ∈ Rules) : ∃ ω, 0 < ω ∧ (∀ x, wt x x.comp = ω) ∧ (∀ x y, wt x y ≤ ω) ∧
    ∀ x y, 0 < wt x y → y = x.comp ∨ Wob x y := by
  simp only [Rules, Set.mem_insert_iff, Set.mem_singleton_iff] at h
  unfold Wob
  rcases h with rfl | rfl | rfl
  · exact ⟨1, by decide, by decide, by decide, by decide⟩
  · exact ⟨1, by decide, by decide, by decide, by decide⟩
  · exact ⟨2, by decide, by decide, by decide, by decide⟩

/-- The word of the label rule. -/
noncomputable def word4 (t : Bool) (T : SecondaryStructure n) : Sequence n := fun p => ltr (pairs T) t p.val

/-- **Designability of canonical targets whose loops fit the label rule.** -/
theorem canonical_design {m : Model} (hm : m.wt ∈ Rules) {T : SecondaryStructure n} (hc : IsCanonical T)
    (hs : ∀ a ∈ T.arcs, m.θ < a.right.val - a.left.val) (hF : LoopsFit (pairs T) (decide (m.θ = 0))) : CanonicalDesignable m T := by
  have hN := nest_pairs T
  have hG := letters_good hN hc hF
  obtain ⟨ω, hω, o1, o2, o3⟩ := rule_spec4 hm
  have hwc : ∀ a ∈ T.arcs, word4 (decide (m.θ = 0)) T a.right = (word4 (decide (m.θ = 0)) T a.left).comp := fun a ha =>
    hG.cmp _ _ (mem_pairs.2 ⟨a, ha, rfl, rfl⟩)
  have hlegT : Legal m (word4 (decide (m.θ = 0)) T) T := fun a ha => ⟨by rw [hwc a ha, o1]; exact hω, hs a ha⟩
  have hT : score m (word4 (decide (m.θ = 0)) T) T = T.arcs.card * ω := Finset.sum_const_nat fun a ha => by rw [hwc a ha, o1]
  refine ⟨_, hlegT, hc, fun S hS hcS hne => ?_⟩
  by_contra hge
  have h1 : score m (word4 (decide (m.θ = 0)) T) S ≤ S.arcs.card * ω := by
    exact Finset.sum_le_card_nsmul _ _ _ fun a _ => o2 _ _
  rw [hT, not_lt] at hge
  have hcard := Nat.le_of_mul_le_mul_right (hge.trans h1) hω
  obtain ⟨g1, g2⟩ := saturate (w := ltr (pairs T) (decide (m.θ = 0))) (nest_pairs S) hN hG.cmp
    (fun p hp => by by_contra h; exact hp (hG.unp p h)) (fun i j h => by
      obtain ⟨a, ha, rfl, rfl⟩ := mem_pairs.1 h
      exact o3 _ _ (hS a ha).1) (by rw [card_pairs, card_pairs]; exact hcard)
  refine hne (pairs_inj (hG.unique (nest_pairs S) hN hcS (fun i j h => ?_) g1 g2))
  obtain ⟨a, ha, rfl, rfl⟩ := mem_pairs.1 h
  have := (hS a ha).2
  by_cases g : m.θ = 0
  · exact Or.inl (by rw [g]; rfl)
  · right; omega

/-! ## The two classes of targets -/

/-- Every loop has at most five helices; the closing helix counts. -/
def AtMostFive (S : SecondaryStructure n) : Prop :=
  ∀ b ∈ pairs S, (sib (pairs S) b).card ≤ if (up (pairs S) b).Nonempty then 4 else 5

/-- Every loop with five helices has an inner helix with at least three pairs, or a hairpin, or two inner helices without unpaired sites between them. -/
def FiveOK (S : SecondaryStructure n) : Prop :=
  ∀ b ∈ pairs S, (sib (pairs S) b).card = (if (up (pairs S) b).Nonempty then 4 else 5) →
    ∃ c ∈ sib (pairs S) b, Long (pairs S) c ∨ ∃ d ∈ sib (pairs S) b, d.1 = c.2 + 1

theorem fit_zero {T : SecondaryStructure n} (hd : AtMostFour T) : LoopsFit (pairs T) true := by
  intro i j h
  refine ⟨?_, fun h => absurd h (by decide)⟩
  have := hd (i, j) h.1
  simpa using this

theorem fit_five {T : SecondaryStructure n} (hd : AtMostFive T) (h5 : FiveOK T) : LoopsFit (pairs T) false := by
  have hT := nest_pairs T
  intro i j h
  refine ⟨by simpa using hd (i, j) h.1, fun _ hc => ?_⟩
  obtain ⟨c, c1, c2⟩ := h5 (i, j) h.1 hc
  obtain ⟨c3, c4⟩ := mem_sib.1 c1
  rw [← kinds_congr c4, ← gaps_congr c4, Bool.eq_false_iff]
  intro hsp
  unfold spread at hsp
  rw [List.all_eq_true] at hsp
  rcases c2 with c2 | ⟨d, d1, d2⟩
  · have := hsp (idx (pairs T) c) (List.mem_range.2 (by rw [kinds_length]; exact idx_lt c c3))
    rw [(bit_kinds hT c3).2 c2] at this; exact absurd this (by simp)
  · obtain ⟨d3, d4⟩ := mem_sib.1 d1
    have e : up (pairs T) d = up (pairs T) c := d4.trans c4.symm
    have hcl : c.1 < c.2 := hT.lt c3
    have h1 := idx_mono c3 e.symm (by omega)
    have h2 := hsp (idx (pairs T) d) (List.mem_range.2 (by rw [kinds_length, ← sib_congr e]; exact idx_lt d d3))
    have h3 : bit (gaps (pairs T) d) (idx (pairs T) d) = false := (bit_before hT d3).2 ⟨by omega, c.1, Or.inr (by
      rw [show d.1 - 1 = c.2 by omega]; exact c3)⟩
    rw [gaps_congr e] at h3
    rw [h3] at h2
    simp only [Bool.or_false, Bool.and_eq_true, beq_iff_eq] at h2
    omega

/-- **Minimum span 0**: a target in which every loop has at most four helices is designable among canonical structures exactly if it is canonical. -/
theorem canonical_zero {m : Model} (hm : m.wt ∈ Rules) (h0 : m.θ = 0) {T : SecondaryStructure n} (hd : AtMostFour T) :
    CanonicalDesignable m T ↔ IsCanonical T := by
  refine ⟨fun ⟨_, _, h, _⟩ => h, fun h => canonical_design hm h (fun a _ => ?_) ?_⟩
  · have : a.left.val < a.right.val := a.ordered
    omega
  · rw [h0]; exact fit_zero hd

/-- **Five helices**: for minimum span at least 1, a target with at most five helices in every loop that satisfies `FiveOK` is designable among
canonical structures exactly if it is canonical and its pairs respect the minimum span. -/
theorem canonical_five {m : Model} (hm : m.wt ∈ Rules) (hθ : 1 ≤ m.θ) {T : SecondaryStructure n} (hd : AtMostFive T) (h5 : FiveOK T) :
    CanonicalDesignable m T ↔ IsCanonical T ∧ ∀ a ∈ T.arcs, m.θ < a.right.val - a.left.val := by
  refine ⟨fun ⟨_, h1, h2, _⟩ => ⟨h2, fun a ha => (h1 a ha).2⟩, fun h => canonical_design hm h.1 h.2 ?_⟩
  rw [decide_eq_false (by omega)]; exact fit_five hd h5

end Canonical
end Tier1
