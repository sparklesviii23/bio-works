/-
Canonical designability: the collapse of the hardness gadgets.

In the maximum-pair models of `rna-complexity`, designability is NP-complete, and all targets of the reduction consist of isolated pairs.
Here only canonical structures are allowed, for the target and for its rivals: every pair is stacked on a neighbouring pair.

* `canonical_collapse`: for every minimum span `θ ≥ 1` and for all three pair rules (Watson-Crick, unit wobble, weighted wobble), **every**
  canonical target in which each loop has at most four helices is designable.
* `canonical_decision`: on this class the decision problem is trivial: a target is designable if and only if its pairs respect the
  minimum span.  There is no reduction from an NP-hard problem into this class, unless P = NP.
Author: Pomirleanu Vlad-Andrei
-/
import Tier1.Labels
import Complexity.Model
set_option autoImplicit false
namespace Tier1
namespace Canonical
open Finset RNA RNAComplexity

variable {n : ℕ}

/-- The pairs of a structure as pairs of numbers. -/
def pairs (S : SecondaryStructure n) : Finset Pair := S.arcs.image fun a => (a.left.val, a.right.val)

theorem mem_pairs {S : SecondaryStructure n} {i j : ℕ} :
    (i, j) ∈ pairs S ↔ ∃ a ∈ S.arcs, a.left.val = i ∧ a.right.val = j := by
  simp [pairs]

theorem pairs_inj {S T : SecondaryStructure n} (h : pairs S = pairs T) : S = T := by
  have key : ∀ {S T : SecondaryStructure n}, pairs S = pairs T → S.arcs ⊆ T.arcs := by
    intro S T h a ha
    have : (a.left.val, a.right.val) ∈ pairs T := by rw [← h]; exact mem_pairs.2 ⟨a, ha, rfl, rfl⟩
    obtain ⟨b, hb, h1, h2⟩ := mem_pairs.1 this
    have : b = a := Arc.ext (Fin.ext h1) (Fin.ext h2)
    rw [← this]; exact hb
  have e : S.arcs = T.arcs := Finset.Subset.antisymm (key h) (key h.symm)
  cases S; cases T; simp only at e; subst e; rfl

theorem nest_pairs (S : SecondaryStructure n) : Nest (pairs S) := by
  have share : ∀ {a b : Arc n}, a ∈ S.arcs → b ∈ S.arcs → ∀ p : Fin n, a.Incident p → b.Incident p → a = b :=
    fun ha hb p h1 h2 => S.isPartialMatching ha hb ⟨p, h1, h2⟩
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · intro i j h
    obtain ⟨a, _, rfl, rfl⟩ := mem_pairs.1 h
    exact a.ordered
  · intro i j k h1 h2
    obtain ⟨a, ha, rfl, rfl⟩ := mem_pairs.1 h1
    obtain ⟨b, hb, e, rfl⟩ := mem_pairs.1 h2
    rw [share ha hb a.left (Or.inl rfl) (Or.inl (Fin.ext e.symm))]
  · intro i j k h1 h2
    obtain ⟨a, ha, rfl, rfl⟩ := mem_pairs.1 h1
    obtain ⟨b, hb, rfl, e⟩ := mem_pairs.1 h2
    rw [share ha hb a.right (Or.inr rfl) (Or.inr (Fin.ext e.symm))]
  · intro i j k h1 h2
    obtain ⟨a, ha, rfl, rfl⟩ := mem_pairs.1 h1
    obtain ⟨b, hb, e, rfl⟩ := mem_pairs.1 h2
    have := share ha hb a.right (Or.inr rfl) (Or.inl (Fin.ext e.symm))
    subst this
    exact absurd (Fin.ext e) a.left_ne_right
  · intro i j k l h1 h2 g1 g2 g3
    obtain ⟨a, ha, rfl, rfl⟩ := mem_pairs.1 h1
    obtain ⟨b, hb, rfl, rfl⟩ := mem_pairs.1 h2
    exact S.isNoncrossing ha hb (Or.inl ⟨g1, g2, g3⟩)

/-- Canonical structures: no isolated pairs. -/
def IsCanonical (S : SecondaryStructure n) : Prop := Canon (pairs S)

/-- Every loop has at most four helices; the closing helix counts. -/
def AtMostFour (S : SecondaryStructure n) : Prop := DegreeLe4 (pairs S)

/-- `w` designs `T` among canonical structures: the target is legal and canonical, and every other legal canonical structure has a strictly
smaller score. -/
def CanonicalDesigns (m : Model) (w : Sequence n) (T : SecondaryStructure n) : Prop :=
  Legal m w T ∧ IsCanonical T ∧ ∀ S : SecondaryStructure n, Legal m w S → IsCanonical S → S ≠ T → score m w S < score m w T

/-- Some word designs `T` among canonical structures. -/
def CanonicalDesignable (m : Model) (T : SecondaryStructure n) : Prop := ∃ w : Sequence n, CanonicalDesigns m w T

/-- The three pair rules. -/
def Rules : Set (Nucleotide → Nucleotide → ℕ) := {wcWt, unitWt, weightedWt}

section Word
variable (T : SecondaryStructure n)

/-- The design: `A` at unpaired sites, `C` or `G` at paired sites. -/
noncomputable def word : Sequence n := fun p => by
  classical
  exact if Paired (pairs T) p.val then (if letters (pairs T) p.val then .C else .G) else .A

variable {T}

theorem word_paired {p : Fin n} (h : Paired (pairs T) p.val) : word T p = if letters (pairs T) p.val then .C else .G := by
  unfold word; rw [ite_eq_left h]

theorem word_unpaired {p : Fin n} (h : ¬ Paired (pairs T) p.val) : word T p = .A := by unfold word; rw [ite_eq_right h]

/-- On the letters `A`, `C`, `G` all rules allow the same pairs, with a constant weight. -/
theorem rule_spec {wt : Nucleotide → Nucleotide → ℕ} (h : wt ∈ Rules) : ∃ ω, 0 < ω ∧
    wt .C .G = ω ∧ wt .G .C = ω ∧ wt .C .C = 0 ∧ wt .G .G = 0 ∧ ∀ x, x ≠ .U → wt .A x = 0 ∧ wt x .A = 0 := by
  simp only [Rules, Set.mem_insert_iff, Set.mem_singleton_iff] at h
  rcases h with rfl | rfl | rfl
  · exact ⟨1, by decide, by decide, by decide, by decide, by decide, fun x hx => by cases x <;> first | exact absurd rfl hx | decide⟩
  · exact ⟨1, by decide, by decide, by decide, by decide, by decide, fun x hx => by cases x <;> first | exact absurd rfl hx | decide⟩
  · exact ⟨2, by decide, by decide, by decide, by decide, by decide, fun x hx => by cases x <;> first | exact absurd rfl hx | decide⟩

theorem word_ne_U (p : Fin n) : word T p ≠ .U := by
  by_cases h : Paired (pairs T) p.val
  · rw [word_paired h]; split <;> simp
  · rw [word_unpaired h]; simp

/-- Legal pairs of the word join paired sites with complementary letters. -/
theorem legal_pair {wt : Nucleotide → Nucleotide → ℕ} (hw : wt ∈ Rules) {p q : Fin n} (h : 0 < wt (word T p) (word T q)) :
    Paired (pairs T) p.val ∧ Paired (pairs T) q.val ∧ letters (pairs T) q.val = !letters (pairs T) p.val := by
  obtain ⟨ω, _, _, _, h3, h4, h5⟩ := rule_spec hw
  by_cases hp : Paired (pairs T) p.val
  · by_cases hq : Paired (pairs T) q.val
    · refine ⟨hp, hq, ?_⟩
      rw [word_paired hp, word_paired hq] at h
      cases h1 : letters (pairs T) p.val <;> cases h2 : letters (pairs T) q.val <;> simp [h1, h2, h3, h4] at h ⊢
    · rw [word_unpaired hq, (h5 _ (word_ne_U p)).2] at h; omega
  · rw [word_unpaired hp, (h5 _ (word_ne_U q)).1] at h; omega

/-- The sites of the target with a given letter (`true` for `C`, `false` for `G`). -/
noncomputable def sites (T : SecondaryStructure n) (b : Bool) : Finset (Fin n) := by
  classical
  exact Finset.univ.filter fun p => Paired (pairs T) p.val ∧ letters (pairs T) p.val = b

theorem mem_sites {b : Bool} {p : Fin n} : p ∈ sites T b ↔ Paired (pairs T) p.val ∧ letters (pairs T) p.val = b := by
  simp [sites]

/-- All arcs of `S` join paired sites of `T` with complementary letters. -/
def Compl (T S : SecondaryStructure n) : Prop := ∀ a ∈ S.arcs, Paired (pairs T) a.left.val ∧ Paired (pairs T) a.right.val ∧
  letters (pairs T) a.right.val = !letters (pairs T) a.left.val

/-- The end of an arc with the letter `b`. -/
noncomputable def pick (T : SecondaryStructure n) (b : Bool) (a : Arc n) : Fin n :=
  if letters (pairs T) a.left.val = b then a.left else a.right

theorem pick_spec {S : SecondaryStructure n} (h : Compl T S) (b : Bool) {a : Arc n} (ha : a ∈ S.arcs) :
    pick T b a ∈ sites T b ∧ a.Incident (pick T b a) := by
  obtain ⟨h1, h2, h3⟩ := h a ha
  unfold pick
  split
  · rename_i e; exact ⟨mem_sites.2 ⟨h1, e⟩, Or.inl rfl⟩
  · rename_i e
    refine ⟨mem_sites.2 ⟨h2, ?_⟩, Or.inr rfl⟩
    rw [h3]; cases b <;> cases hl : letters (pairs T) a.left.val <;> simp_all

theorem pick_inj {S : SecondaryStructure n} (h : Compl T S) (b : Bool) : Set.InjOn (pick T b) S.arcs := by
  intro a ha a' ha' e
  exact S.isPartialMatching ha ha' ⟨pick T b a, (pick_spec h b ha).2, e ▸ (pick_spec h b ha').2⟩

theorem card_le_sites {S : SecondaryStructure n} (h : Compl T S) (b : Bool) : S.arcs.card ≤ (sites T b).card :=
  Finset.card_le_card_of_injOn (pick T b) (fun _ ha => (pick_spec h b ha).1) (pick_inj h b)

theorem compl_self : Compl T T := by
  intro a ha
  have hp : (a.left.val, a.right.val) ∈ pairs T := mem_pairs.2 ⟨a, ha, rfl, rfl⟩
  exact ⟨⟨_, Or.inl hp⟩, ⟨_, Or.inr hp⟩, by rw [letters_right (nest_pairs T) hp, letters_left (nest_pairs T) hp]⟩

/-- The target uses every letter `C` and every letter `G`. -/
theorem card_sites (b : Bool) : (sites T b).card = T.arcs.card := by
  classical
  refine le_antisymm ?_ (card_le_sites compl_self b)
  rw [← Finset.card_image_of_injOn (pick_inj (compl_self (T := T)) b)]
  refine Finset.card_le_card fun p hp => ?_
  obtain ⟨⟨q, hq⟩, hl⟩ := mem_sites.1 hp
  rcases hq with hq | hq
  · obtain ⟨a, ha, e, _⟩ := mem_pairs.1 hq
    refine Finset.mem_image.2 ⟨a, ha, ?_⟩
    unfold pick
    rw [e, hl, ite_eq_left rfl]; exact Fin.ext e
  · obtain ⟨a, ha, _, e⟩ := mem_pairs.1 hq
    refine Finset.mem_image.2 ⟨a, ha, ?_⟩
    have h3 := (compl_self a ha).2.2
    rw [e, hl] at h3
    unfold pick
    rw [ite_eq_right (by rw [h3]; simp)]; exact Fin.ext e

/-- A structure with as many pairs as the target pairs the same sites. -/
theorem paired_of_card {S : SecondaryStructure n} (h : Compl T S) (hc : T.arcs.card ≤ S.arcs.card) {p : ℕ}
    (hp : Paired (pairs T) p) : Paired (pairs S) p := by
  classical
  obtain ⟨r, rfl⟩ : ∃ r : Fin n, r.val = p := by
    obtain ⟨q, hq | hq⟩ := hp
    · obtain ⟨a, _, e, _⟩ := mem_pairs.1 hq; exact ⟨_, e⟩
    · obtain ⟨a, _, _, e⟩ := mem_pairs.1 hq; exact ⟨_, e⟩
  have himg : S.arcs.image (pick T (letters (pairs T) r.val)) = sites T (letters (pairs T) r.val) := by
    refine Finset.eq_of_subset_of_card_le (fun q hq => ?_) ?_
    · obtain ⟨a, ha, rfl⟩ := Finset.mem_image.1 hq; exact (pick_spec h _ ha).1
    · rw [Finset.card_image_of_injOn (pick_inj h _), card_sites]; exact hc
  have hr : r ∈ sites T (letters (pairs T) r.val) := mem_sites.2 ⟨hp, rfl⟩
  rw [← himg] at hr
  obtain ⟨a, ha, e⟩ := Finset.mem_image.1 hr
  rcases (pick_spec h (letters (pairs T) r.val) ha).2 with g | g
  · rw [← e, g]; exact ⟨_, Or.inl (mem_pairs.2 ⟨a, ha, rfl, rfl⟩)⟩
  · rw [← e, g]; exact ⟨_, Or.inr (mem_pairs.2 ⟨a, ha, rfl, rfl⟩)⟩

end Word

/-- **Collapse of the hardness gadgets.**  Let `θ ≥ 1`, with Watson-Crick pairs, unit wobble pairs or weighted wobble pairs.  Every canonical
target whose pairs have span larger than `θ` and whose loops have at most four helices is designable among canonical structures. -/
theorem canonical_collapse {m : Model} (hm : m.wt ∈ Rules) (hθ : 1 ≤ m.θ) {T : SecondaryStructure n} (hc : IsCanonical T)
    (hd : AtMostFour T) (hs : ∀ a ∈ T.arcs, m.θ < a.right.val - a.left.val) : CanonicalDesignable m T := by
  have hN := nest_pairs T
  have hL := exists_labels hN hc hd
  obtain ⟨ω, hω, o1, o2, _, _, _⟩ := rule_spec hm
  have hwt : ∀ {S : SecondaryStructure n}, Compl T S → ∀ a ∈ S.arcs, m.wt (word T a.left) (word T a.right) = ω := by
    intro S h a ha
    obtain ⟨h1, h2, h3⟩ := h a ha
    rw [word_paired h1, word_paired h2, h3]
    cases letters (pairs T) a.left.val <;> simp [o1, o2]
  have hcompl : ∀ S : SecondaryStructure n, Legal m (word T) S → Compl T S := fun S hS a ha => legal_pair hm (hS a ha).1
  have hlegT : Legal m (word T) T := fun a ha => ⟨by rw [hwt compl_self a ha]; exact hω, hs a ha⟩
  have hscore : ∀ S : SecondaryStructure n, Legal m (word T) S → score m (word T) S = S.arcs.card * ω := fun S hS =>
    Finset.sum_const_nat (hwt (hcompl S hS))
  refine ⟨word T, hlegT, hc, fun S hS hcS hne => ?_⟩
  by_contra hge
  rw [hscore S hS, hscore T hlegT, not_lt] at hge
  have hcard := Nat.le_of_mul_le_mul_right hge hω
  refine hne (pairs_inj (unique_core (nest_pairs S) hN hcS hL ?_ ?_ fun p hp => paired_of_card (hcompl S hS) hcard hp))
  · intro i j h
    obtain ⟨a, ha, rfl, rfl⟩ := mem_pairs.1 h
    have := (hS a ha).2; omega
  · intro i j h
    obtain ⟨a, ha, rfl, rfl⟩ := mem_pairs.1 h
    exact hcompl S hS a ha

/-- **The decision problem is trivial on this class.** -/
theorem canonical_decision {m : Model} (hm : m.wt ∈ Rules) (hθ : 1 ≤ m.θ) {T : SecondaryStructure n} (hd : AtMostFour T) :
    CanonicalDesignable m T ↔ IsCanonical T ∧ ∀ a ∈ T.arcs, m.θ < a.right.val - a.left.val :=
  ⟨fun ⟨_, h1, h2, _⟩ => ⟨h2, fun a ha => (h1 a ha).2⟩, fun h => canonical_collapse hm hθ h.1 hd h.2⟩

/-- Watson-Crick pairs, every minimum span `θ ≥ 1`. -/
theorem canonical_wc (θ : ℕ) (hθ : 1 ≤ θ) {T : SecondaryStructure n} (hd : AtMostFour T) :
    CanonicalDesignable (wc θ) T ↔ IsCanonical T ∧ ∀ a ∈ T.arcs, θ < a.right.val - a.left.val :=
  canonical_decision (Or.inl rfl) hθ hd

/-- Unit wobble pairs, every minimum span `θ ≥ 1`. -/
theorem canonical_unit (θ : ℕ) (hθ : 1 ≤ θ) {T : SecondaryStructure n} (hd : AtMostFour T) :
    CanonicalDesignable ⟨unitWt, θ⟩ T ↔ IsCanonical T ∧ ∀ a ∈ T.arcs, θ < a.right.val - a.left.val :=
  canonical_decision (m := ⟨unitWt, θ⟩) (Or.inr (Or.inl rfl)) hθ hd

/-- Weighted wobble pairs, every minimum span `θ ≥ 1`. -/
theorem canonical_weighted (θ : ℕ) (hθ : 1 ≤ θ) {T : SecondaryStructure n} (hd : AtMostFour T) :
    CanonicalDesignable ⟨weightedWt, θ⟩ T ↔ IsCanonical T ∧ ∀ a ∈ T.arcs, θ < a.right.val - a.left.val :=
  canonical_decision (m := ⟨weightedWt, θ⟩) (Or.inr (Or.inr rfl)) hθ hd

end Canonical
end Tier1
