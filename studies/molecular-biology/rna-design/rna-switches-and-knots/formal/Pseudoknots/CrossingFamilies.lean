/-
Explicit families that separate the classes of matchings, for all sizes.

* `perfect_htype`: the H-type pseudoknot with stems of `a` and `b` pairs and no unpaired site is designable among two-page matchings for every `θ ≤ min a b`; for `θ = 3` this
  means `a, b ≥ 3`.  Among all matchings it has no design as soon as `a + b > 2 (2θ + 1)`: more than 2 pairs for `θ = 0`, more than 14 pairs for `θ = 3`.
* `helix_separation`: the helix with `m ≥ 4` pairs and no unpaired site is designable among secondary structures, but not among two-page matchings (`θ = 0`).
Author: Pomirleanu Vlad-Andrei
-/
import Pseudoknots.Motifs
import Turner.InfiniteFamily
namespace Pseudoknots.Crossing
open Turner (Base SS site legalWC stem)

/-! ## Perfect H-type pseudoknots -/

/-- The first and the second stem. -/
def stem₁ (a b : ℕ) : Finset Arc := (Finset.range a).image fun i => (i, 2 * a + b - 1 - i)
def stem₂ (a b : ℕ) : Finset Arc := (Finset.range b).image fun i => (a + i, 2 * a + 2 * b - 1 - i)

/-- `(ᵃ [ᵇ )ᵃ ]ᵇ` -/
def knotSet (a b : ℕ) : Finset Arc := stem₁ a b ∪ stem₂ a b

theorem mem_stem₁ {a b : ℕ} {p : Arc} : p ∈ stem₁ a b ↔ p.1 < a ∧ p.2 = 2 * a + b - 1 - p.1 := by
  simp only [stem₁, Finset.mem_image, Finset.mem_range]
  constructor
  · rintro ⟨i, hi, rfl⟩; exact ⟨hi, rfl⟩
  · rintro ⟨h1, h2⟩; exact ⟨p.1, h1, Prod.ext rfl h2.symm⟩

theorem mem_stem₂ {a b : ℕ} {p : Arc} : p ∈ stem₂ a b ↔ a ≤ p.1 ∧ p.1 < a + b ∧ p.2 = 2 * a + 2 * b - 1 - (p.1 - a) := by
  simp only [stem₂, Finset.mem_image, Finset.mem_range]
  constructor
  · rintro ⟨i, hi, rfl⟩; simp only; omega
  · rintro ⟨h1, h2, h3⟩; exact ⟨p.1 - a, by omega, Prod.ext (by simp only; omega) (by simp only; omega)⟩

theorem card_knotSet (a b : ℕ) : (knotSet a b).card = a + b := by
  have hd : Disjoint (stem₁ a b) (stem₂ a b) := Finset.disjoint_left.2 fun p h1 h2 => by
    have := mem_stem₁.1 h1; have := mem_stem₂.1 h2; omega
  have e1 : (stem₁ a b).card = a := by
    rw [stem₁, Finset.card_image_of_injective _ fun i j h => (Prod.mk.inj h).1, Finset.card_range]
  have e2 : (stem₂ a b).card = b := by
    rw [stem₂, Finset.card_image_of_injective _ fun i j h => by have := (Prod.mk.inj h).1; omega, Finset.card_range]
  rw [knotSet, Finset.card_union_of_disjoint hd, e1, e2]

theorem matching_knotSet (a b : ℕ) : Matching (2 * (a + b)) (knotSet a b) := by
  have key : ∀ p ∈ knotSet a b, (p.1 < a ∧ p.2 = 2 * a + b - 1 - p.1) ∨ (a ≤ p.1 ∧ p.1 < a + b ∧ p.2 = 2 * a + 2 * b - 1 - (p.1 - a)) := fun p hp =>
    (Finset.mem_union.1 hp).imp mem_stem₁.1 mem_stem₂.1
  refine ⟨fun p hp => ?_, fun p hp q hq i h1 h2 => ?_⟩
  · have := key p hp; omega
  · have := key p hp; have := key q hq
    unfold Touch at h1 h2
    have e : p.1 = q.1 := by omega
    exact Prod.ext e (by omega)

theorem htype_knotSet {a b : ℕ} (ha : 1 ≤ a) (hb : 1 ≤ b) : HType (knotSet a b) := by
  refine ⟨stem₁ a b, stem₂ a b, ⟨(0, 2 * a + b - 1), mem_stem₁.2 ⟨by simp only; omega, by simp only; omega⟩⟩,
    ⟨(a, 2 * a + 2 * b - 1), mem_stem₂.2 ⟨le_rfl, by simp only; omega, by simp only; omega⟩⟩, rfl, fun p hp q hq h => ?_, fun p hp q hq h => ?_, fun p hp q hq => ?_⟩
  · have := mem_stem₁.1 hp; have := mem_stem₁.1 hq; omega
  · have := mem_stem₂.1 hp; have := mem_stem₂.1 hq; omega
  · have := mem_stem₁.1 hp; have := mem_stem₂.1 hq; omega

/-- **Perfect H-type pseudoknots, all sizes and all `θ`**: designable on two pages, undesignable among all matchings beyond a fixed number of pairs. -/
theorem perfect_htype {a b θ : ℕ} (ha : 1 ≤ a) (hb : 1 ≤ b) (hθa : θ ≤ a) (hθb : θ ≤ b) :
    DesignableIn twoPage θ (2 * (a + b)) (knotSet a b) ∧ DesignableIn hClass θ (2 * (a + b)) (knotSet a b) ∧
    (2 * (2 * θ + 1) < a + b → ¬ DesignableIn unrestricted θ (2 * (a + b)) (knotSet a b)) := by
  have hH := htype_knotSet ha hb
  have hd : DesignableIn twoPage θ (2 * (a + b)) (knotSet a b) := by
    refine htype_designable (matching_knotSet a b) hH (fun p hp => ?_) (by rw [card_knotSet])
    rcases Finset.mem_union.1 hp with hp | hp
    · have := mem_stem₁.1 hp; omega
    · have := mem_stem₂.1 hp; omega
  refine ⟨hd, hd.mono (fun _ => hClass_twoPage) (Or.inr hH), fun h hu => ?_⟩
  have := unrestricted_bound hu
  rw [card_knotSet] at this; omega

/-- The case `θ = 3`: designable on two pages for all stems with at least three pairs, undesignable among all matchings if there are 15 pairs or more. -/
theorem perfect_htype_three {a b : ℕ} (ha : 3 ≤ a) (hb : 3 ≤ b) : DesignableIn twoPage 3 (2 * (a + b)) (knotSet a b) ∧
    (15 ≤ a + b → ¬ DesignableIn unrestricted 3 (2 * (a + b)) (knotSet a b)) := by
  have h := perfect_htype (θ := 3) (by omega) (by omega) ha hb
  exact ⟨h.1, fun h15 => h.2.2 (by omega)⟩

/-! ## Helices -/

theorem mem_helix (m : ℕ) : ∀ b p, p ∈ (stem m .nil).arcs b ↔ b ≤ p.1 ∧ p.1 < b + m ∧ p.1 + p.2 + 1 = 2 * b + 2 * m := by
  induction m with
  | zero => intro b p; simp only [stem, SS.arcs, List.not_mem_nil, false_iff]; omega
  | succ m ih =>
    intro b p
    have e : (stem m SS.nil).size = 2 * m := by rw [Turner.size_stem]; rfl
    simp only [stem, SS.arcs, List.append_nil, List.mem_cons, ih, e]
    constructor
    · rintro (rfl | h)
      · simp only; omega
      · omega
    · intro h
      by_cases h0 : p.1 = b
      · exact Or.inl (Prod.ext h0 (by simp only; omega))
      · right; omega

theorem pairs_stem (m : ℕ) : (stem m SS.nil).pairs = m := by
  induction m with
  | zero => rfl
  | succ m ih => simp only [stem, SS.pairs, ih, Nat.add_zero]

theorem size_helix (m : ℕ) : (stem m SS.nil).size = 2 * m := by rw [Turner.size_stem]; rfl

/-- **Helices without unpaired sites are designable among secondary structures**, for every number of pairs, by `Aᵐ Uᵐ`. -/
theorem helix_designable (m : ℕ) : DesignableIn noncrossing 0 (2 * m) (arcSet (stem m .nil)) := by
  have hm := matching_arcSet (stem m .nil)
  rw [size_helix] at hm
  have hmem : ∀ p, p ∈ arcSet (stem m .nil) ↔ p.1 < m ∧ p.1 + p.2 + 1 = 2 * m := fun p => by
    rw [arcSet, List.mem_toFinset, mem_helix]; omega
  let f : ℕ → Base := fun i => if i < m then .A else .U
  have f1 : ∀ i, i < m → f i = .A := fun i h => ite_eq_left h
  have f2 : ∀ i, ¬ i < m → f i = .U := fun i h => ite_eq_right h
  refine ⟨word (2 * m) f, length_word _ _, hm, fun p hp => ?_, noncrossing_arcSet _, fun M' h1 h2 h3 hne => ?_⟩
  · have := (hmem p).1 hp
    rw [site_word (by omega), site_word (by omega), f1 p.1 (by omega), f2 p.2 (by omega)]
    exact ⟨by omega, rfl⟩
  · by_contra hge
    have hcard : (arcSet (stem m SS.nil)).card = m := by rw [card_arcSet, pairs_stem]
    have hk : ∀ p ∈ M', p.1 < m ∧ m ≤ p.2 := fun p hp => by
      have hlt := h1.lt p hp
      have hw := (h2 p hp).2
      rw [site_word (by omega), site_word (by omega)] at hw
      have hw := legal_iff.1 hw
      by_cases a : p.1 < m <;> by_cases b : p.2 < m
      · rw [f1 _ a, f1 _ b] at hw; simp [comp] at hw
      · omega
      · omega
      · rw [f2 _ a, f2 _ b] at hw; simp [comp] at hw
    have hcov : ∀ i, i < 2 * m → ∃ p ∈ M', Touch p i := fun i hi => covered h1 (by omega) hi
    have N' : Nested M' := fun p hp q hq hlt => by
      by_contra hge
      have hne2 : p.2 ≠ q.2 := fun e => by have := h1.one p hp q hq p.2 (Or.inr rfl) (Or.inr e); rw [this] at hlt; omega
      have := hk p hp; have := hk q hq
      exact h3 p hp q hq (Or.inl ⟨hlt, by omega, by omega⟩)
    have hu := nested_unique (X := arcSet (stem m SS.nil)) (X' := M') hm.one h1.one (fun p hp q hq h => by have := (hmem p).1 hp; have := (hmem q).1 hq; omega) N'
      (fun p hp => ⟨(p.1, 2 * m - 1 - p.1), (hmem _).2 (by have := hk p hp; simp only; omega), rfl⟩)
      (fun p hp => by
        have := (hmem p).1 hp
        obtain ⟨q, hq, ht⟩ := hcov p.1 (by omega)
        have := hk q hq
        exact ⟨q, hq, by unfold Touch at ht; omega⟩)
      (fun p hp => ⟨(2 * m - 1 - p.2, p.2), (hmem _).2 (by have := hk p hp; have := h1.lt p hp; simp only; omega), rfl⟩)
      (fun p hp => by
        have := (hmem p).1 hp
        obtain ⟨q, hq, ht⟩ := hcov p.2 (by omega)
        have := hk q hq
        exact ⟨q, hq, by unfold Touch at ht; omega⟩)
    exact hne (Finset.eq_of_subset_of_card_le (fun p hp => hu p.1 p le_rfl hp) (by omega))

/-- **Crossing arcs destroy every longer helix**: designable among secondary structures, not designable on two pages. -/
theorem helix_separation {m : ℕ} (hm : 4 ≤ m) : DesignableIn noncrossing 0 (2 * m) (arcSet (stem m .nil)) ∧ ¬ DesignableIn twoPage 0 (2 * m) (arcSet (stem m .nil)) := by
  refine ⟨helix_designable m, ?_⟩
  have := four_pairs_undesignable (stem m .nil) (by rw [pairs_stem]; exact hm)
  rwa [size_helix] at this

end Pseudoknots.Crossing
