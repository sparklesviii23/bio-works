/-
Two-page matchings and H-type pseudoknots: strict Watson-Crick designability when crossing arcs are allowed.

* `twoPage_unpaired`: for `θ = 0` a two-page matching with an unpaired site is designable only if it has at most one pair.
* `htype_designable`: an H-type pseudoknot without unpaired sites is designable among all two-page matchings, for every `θ` that its own arcs respect.  Both stems may
  have any length.
* `htype_iff`: for `θ = 0` an H-type pseudoknot is designable among all two-page matchings **if and only if** it has no unpaired site.
Author: Pomirleanu Vlad-Andrei
-/
import Pseudoknots.Crossing
import Mathlib.Data.Finset.Max
namespace Pseudoknots.Crossing
open Turner (Base site legalWC)

/-! ## Matchings on a set of sites with letters of one colour -/

/-- `N` is a matching of complementary letters on the sites of `S`. -/
structure On (S : Finset ℕ) (f : ℕ → Base) (N : Finset Arc) : Prop where
  lt : ∀ p ∈ N, p.1 < p.2
  mem : ∀ p ∈ N, ∀ i, Touch p i → i ∈ S
  one : ∀ p ∈ N, ∀ q ∈ N, ∀ i, Touch p i → Touch q i → p = q
  wc : ∀ p ∈ N, f p.2 = comp (f p.1)

theorem on_empty (S : Finset ℕ) (f : ℕ → Base) : On S f ∅ := ⟨by simp, by simp, by simp, by simp⟩

section
variable {S : Finset ℕ} {f : ℕ → Base}

/-- The sites with the letters A or C, and the others. -/
def plus (f : ℕ → Base) (S : Finset ℕ) : Finset ℕ := S.filter fun i => pos (f i) = true
def minus (f : ℕ → Base) (S : Finset ℕ) : Finset ℕ := S.filter fun i => pos (f i) = false

/-- Two complementary sites without sites of `S` between them. -/
structure Close (S : Finset ℕ) (f : ℕ → Base) (x y : ℕ) : Prop where
  hx : x ∈ plus f S
  hy : y ∈ minus f S
  between : ∀ z ∈ S, ¬ (x < z ∧ z < y) ∧ ¬ (y < z ∧ z < x)

theorem exists_close (h1 : (plus f S).Nonempty) (h2 : (minus f S).Nonempty) : ∃ x y, Close S f x y := by
  obtain ⟨⟨x, y⟩, hm, hmin⟩ := Finset.exists_min_image (plus f S ×ˢ minus f S) (fun p => (p.1 - p.2) + (p.2 - p.1)) (h1.product h2)
  obtain ⟨hx, hy⟩ := Finset.mem_product.1 hm
  refine ⟨x, y, hx, hy, fun z hz => ?_⟩
  simp only at hx hy
  have key : (x < z ∧ z < y) ∨ (y < z ∧ z < x) → False := by
    intro hb
    cases hp : pos (f z)
    · have := hmin (x, z) (Finset.mem_product.2 ⟨hx, Finset.mem_filter.2 ⟨hz, hp⟩⟩); simp only at this; omega
    · have := hmin (z, y) (Finset.mem_product.2 ⟨Finset.mem_filter.2 ⟨hz, hp⟩, hy⟩); simp only at this; omega
  exact ⟨fun h => key (Or.inl h), fun h => key (Or.inr h)⟩

theorem Close.ne {x y : ℕ} (h : Close S f x y) : x ≠ y := by
  rintro rfl
  have h1 := (Finset.mem_filter.1 h.hx).2
  have h2 := (Finset.mem_filter.1 h.hy).2
  rw [h1] at h2; simp at h2

/-- The set without the two sites. -/
def rest (S : Finset ℕ) (x y : ℕ) : Finset ℕ := (S.erase x).erase y

theorem card_rest {x y : ℕ} (h : Close S f x y) : (plus f (rest S x y)).card + 1 = (plus f S).card ∧ (minus f (rest S x y)).card + 1 = (minus f S).card ∧
    (rest S x y).card < S.card := by
  obtain ⟨hxS, hx⟩ := Finset.mem_filter.1 h.hx
  obtain ⟨hyS, hy⟩ := Finset.mem_filter.1 h.hy
  have e1 : plus f (rest S x y) = (plus f S).erase x := by
    ext z
    simp only [plus, rest, Finset.mem_filter, Finset.mem_erase]
    constructor
    · rintro ⟨⟨_, h2, h3⟩, h4⟩; exact ⟨h2, h3, h4⟩
    · rintro ⟨h2, h3, h4⟩; exact ⟨⟨by rintro rfl; rw [hy] at h4; simp at h4, h2, h3⟩, h4⟩
  have e2 : minus f (rest S x y) = (minus f S).erase y := by
    ext z
    simp only [minus, rest, Finset.mem_filter, Finset.mem_erase]
    constructor
    · rintro ⟨⟨h1, _, h3⟩, h4⟩; exact ⟨h1, h3, h4⟩
    · rintro ⟨h1, h3, h4⟩; exact ⟨⟨h1, by rintro rfl; rw [hx] at h4; simp at h4, h3⟩, h4⟩
  have c1 := Finset.card_pos.2 ⟨x, h.hx⟩
  have c2 := Finset.card_pos.2 ⟨y, h.hy⟩
  refine ⟨by rw [e1, Finset.card_erase_of_mem h.hx]; omega, by rw [e2, Finset.card_erase_of_mem h.hy]; omega, ?_⟩
  exact (Finset.card_erase_le).trans_lt (Finset.card_erase_lt_of_mem hxS)

/-- Adding the arc between two close sites: no crossing with it, and different matchings stay different. -/
theorem add_close {x y : ℕ} (h : Close S f x y) (hcol : ∀ i ∈ S, ∀ j ∈ S, col (f i) = col (f j)) {N : Finset Arc} (hN : On (rest S x y) f N) :
    On S f (insert (arc x y) N) ∧ (insert (arc x y) N).card = N.card + 1 ∧ arc x y ∉ N ∧ ∀ p ∈ N, ¬ Cross p (arc x y) ∧ ¬ Cross (arc x y) p := by
  obtain ⟨hxS, hx⟩ := Finset.mem_filter.1 h.hx
  obtain ⟨hyS, hy⟩ := Finset.mem_filter.1 h.hy
  have hsub : ∀ i, i ∈ rest S x y → i ∈ S ∧ i ≠ x ∧ i ≠ y := fun i hi => by
    simp only [rest, Finset.mem_erase] at hi; exact ⟨hi.2.2, hi.2.1, hi.1⟩
  have hout : ∀ p ∈ N, ∀ i, Touch p i → ¬ Touch (arc x y) i := by
    intro p hp i h1 h2
    obtain ⟨_, h3, h4⟩ := hsub i (hN.mem p hp i h1)
    rcases touch_arc.1 h2 with h2 | h2
    · exact h3 h2
    · exact h4 h2
  have hnot : arc x y ∉ N := fun hp => hout _ hp x (touch_arc.2 (Or.inl rfl)) (touch_arc.2 (Or.inl rfl))
  refine ⟨⟨fun p hp => ?_, fun p hp i ht => ?_, fun p hp q hq i h1 h2 => ?_, fun p hp => ?_⟩, Finset.card_insert_of_notMem hnot, hnot, fun p hp => ?_⟩
  · rcases Finset.mem_insert.1 hp with rfl | hp
    · exact (arc_lt (n := x + y + 1) h.ne (by omega) (by omega)).1
    · exact hN.lt p hp
  · rcases Finset.mem_insert.1 hp with rfl | hp
    · rcases touch_arc.1 ht with rfl | rfl
      · exact hxS
      · exact hyS
    · exact (hsub i (hN.mem p hp i ht)).1
  · rcases Finset.mem_insert.1 hp with rfl | hp <;> rcases Finset.mem_insert.1 hq with rfl | hq
    · rfl
    · exact absurd h1 (hout q hq i h2)
    · exact absurd h2 (hout p hp i h1)
    · exact hN.one p hp q hq i h1 h2
  · rcases Finset.mem_insert.1 hp with rfl | hp
    · exact arc_wc (letter_ext (by rw [col_comp]; exact hcol y hyS x hxS) (by rw [pos_comp, hx, hy]; rfl))
    · exact hN.wc p hp
  · have h1 := h.between p.1 (hsub _ (hN.mem p hp p.1 (Or.inl rfl))).1
    have h2 := h.between p.2 (hsub _ (hN.mem p hp p.2 (Or.inr rfl))).1
    unfold arc
    split <;> (unfold Cross; simp only; omega)

theorem noncrossing_insert {x y : ℕ} {N : Finset Arc} (h : noncrossing N) (hc : ∀ p ∈ N, ¬ Cross p (arc x y) ∧ ¬ Cross (arc x y) p) : noncrossing (insert (arc x y) N) := by
  intro p hp q hq
  rcases Finset.mem_insert.1 hp with rfl | hp <;> rcases Finset.mem_insert.1 hq with rfl | hq
  · unfold Cross; omega
  · exact (hc q hq).2
  · exact (hc p hp).1
  · exact h p hp q hq

theorem twoPage_insert {x y : ℕ} {N : Finset Arc} (h : twoPage N) (hc : ∀ p ∈ N, ¬ Cross p (arc x y) ∧ ¬ Cross (arc x y) p) : twoPage (insert (arc x y) N) := by
  obtain ⟨c, h⟩ := h
  refine ⟨c, fun p hp q hq hx => ?_⟩
  rcases Finset.mem_insert.1 hp with rfl | hp <;> rcases Finset.mem_insert.1 hq with rfl | hq
  · unfold Cross at hx; omega
  · exact absurd hx (hc q hq).2
  · exact absurd hx (hc p hp).1
  · exact h p hp q hq hx

theorem insert_ne {a : Arc} {N N' : Finset Arc} (h1 : a ∉ N) (h2 : a ∉ N') (h : N ≠ N') : insert a N ≠ insert a N' := fun e => h (by
  have := congrArg (fun M => M.erase a) e
  simpa [Finset.erase_insert h1, Finset.erase_insert h2] using this)

/-- **Noncrossing matchings reach the trivial upper bound.** -/
theorem exists_nc : ∀ (m : ℕ) (S : Finset ℕ), S.card ≤ m → (∀ i ∈ S, ∀ j ∈ S, col (f i) = col (f j)) →
    ∃ N, On S f N ∧ noncrossing N ∧ N.card = min (plus f S).card (minus f S).card
  | 0, S, h, _ => by
    obtain rfl := Finset.card_eq_zero.1 (Nat.le_zero.1 h)
    exact ⟨∅, on_empty _ _, fun p hp => by simp at hp, by simp [plus, minus]⟩
  | m + 1, S, h, hc => by
    by_cases h1 : (plus f S).Nonempty
    · by_cases h2 : (minus f S).Nonempty
      · obtain ⟨x, y, hxy⟩ := exists_close h1 h2
        obtain ⟨c1, c2, c3⟩ := card_rest hxy
        have hsub : ∀ i ∈ rest S x y, i ∈ S := fun i hi => by simp only [rest, Finset.mem_erase] at hi; exact hi.2.2
        obtain ⟨N, n1, n2, n3⟩ := exists_nc m (rest S x y) (by omega) fun i hi j hj => hc i (hsub i hi) j (hsub j hj)
        obtain ⟨a1, a2, _, a4⟩ := add_close hxy hc n1
        exact ⟨_, a1, noncrossing_insert n2 a4, by rw [a2, n3]; omega⟩
      · rw [Finset.not_nonempty_iff_eq_empty] at h2
        exact ⟨∅, on_empty _ _, fun p hp => by simp at hp, by simp [h2]⟩
    · rw [Finset.not_nonempty_iff_eq_empty] at h1
      exact ⟨∅, on_empty _ _, fun p hp => by simp at hp, by simp [h1]⟩

theorem on_single {a b : ℕ} (hc : ∀ i ∈ S, ∀ j ∈ S, col (f i) = col (f j)) (ha : a ∈ plus f S) (hb : b ∈ minus f S) : On S f {arc a b} := by
  obtain ⟨haS, ha⟩ := Finset.mem_filter.1 ha
  obtain ⟨hbS, hb⟩ := Finset.mem_filter.1 hb
  have hne : a ≠ b := by rintro rfl; rw [ha] at hb; simp at hb
  refine ⟨fun p hp => ?_, fun p hp i ht => ?_, fun p hp q hq _ _ _ => ?_, fun p hp => ?_⟩
  · obtain rfl := Finset.mem_singleton.1 hp; exact (arc_lt (n := a + b + 1) hne (by omega) (by omega)).1
  · obtain rfl := Finset.mem_singleton.1 hp
    rcases touch_arc.1 ht with rfl | rfl
    · exact haS
    · exact hbS
  · rw [Finset.mem_singleton.1 hp, Finset.mem_singleton.1 hq]
  · obtain rfl := Finset.mem_singleton.1 hp
    exact arc_wc (letter_ext (by rw [col_comp]; exact hc b hbS a haS) (by rw [pos_comp, ha, hb]; rfl))

theorem arc_inj_left {a b b' : ℕ} (_ : b ≠ a) (_ : b' ≠ a) (h : arc a b = arc a b') : b = b' := by
  unfold arc at h; split_ifs at h <;> simp only [Prod.mk.injEq] at h <;> omega

theorem arc_comm' (a b : ℕ) : arc a b = arc b a ∨ a = b := by unfold arc; split_ifs <;> first | (left; rfl) | omega

/-- **Two different noncrossing matchings of maximum size**, if the two letters occur with different positive frequencies. -/
theorem two_nc : ∀ (m : ℕ) (S : Finset ℕ), S.card ≤ m → (∀ i ∈ S, ∀ j ∈ S, col (f i) = col (f j)) → (plus f S).Nonempty → (minus f S).Nonempty →
    (plus f S).card ≠ (minus f S).card → ∃ N N', N ≠ N' ∧ (On S f N ∧ noncrossing N ∧ N.card = min (plus f S).card (minus f S).card) ∧
      (On S f N' ∧ noncrossing N' ∧ N'.card = min (plus f S).card (minus f S).card)
  | 0, S, h, _, h1, _, _ => by
    obtain rfl := Finset.card_eq_zero.1 (Nat.le_zero.1 h); simp [plus] at h1
  | m + 1, S, h, hc, h1, h2, hne => by
    have p1 := Finset.card_pos.2 h1
    have p2 := Finset.card_pos.2 h2
    have hsing : ∀ a : Arc, noncrossing {a} := fun a p hp q hq => by
      rw [Finset.mem_singleton.1 hp, Finset.mem_singleton.1 hq]; unfold Cross; omega
    have hdiff : ∀ a ∈ plus f S, ∀ b ∈ minus f S, b ≠ a := by
      rintro a ha _ hb rfl
      have h1 := (Finset.mem_filter.1 ha).2
      rw [(Finset.mem_filter.1 hb).2] at h1; simp at h1
    by_cases hs : (plus f S).card = 1 ∨ (minus f S).card = 1
    · -- one of the letters occurs once
      rcases (by omega : (plus f S).card = 1 ∧ 2 ≤ (minus f S).card ∨ (minus f S).card = 1 ∧ 2 ≤ (plus f S).card) with ⟨e, g⟩ | ⟨e, g⟩
      · obtain ⟨a, ha⟩ := h1
        obtain ⟨b, hb, b', hb', hbb⟩ := Finset.one_lt_card.1 g
        refine ⟨{arc a b}, {arc a b'}, fun h => hbb (arc_inj_left (hdiff a ha b hb) (hdiff a ha b' hb') (Finset.singleton_inj.1 h)),
          ⟨on_single hc ha hb, hsing _, by rw [Finset.card_singleton]; omega⟩, ⟨on_single hc ha hb', hsing _, by rw [Finset.card_singleton]; omega⟩⟩
      · obtain ⟨b, hb⟩ := h2
        obtain ⟨a, ha, a', ha', haa⟩ := Finset.one_lt_card.1 g
        refine ⟨{arc a b}, {arc a' b}, fun h => haa ?_, ⟨on_single hc ha hb, hsing _, by rw [Finset.card_singleton]; omega⟩,
          ⟨on_single hc ha' hb, hsing _, by rw [Finset.card_singleton]; omega⟩⟩
        have h := Finset.singleton_inj.1 h
        rw [(arc_comm' a b).resolve_right (hdiff a ha b hb).symm, (arc_comm' a' b).resolve_right (hdiff a' ha' b hb).symm] at h
        exact arc_inj_left (hdiff a ha b hb).symm (hdiff a' ha' b hb).symm h
    · obtain ⟨x, y, hxy⟩ := exists_close h1 h2
      obtain ⟨c1, c2, c3⟩ := card_rest hxy
      have hsub : ∀ i ∈ rest S x y, i ∈ S := fun i hi => by simp only [rest, Finset.mem_erase] at hi; exact hi.2.2
      obtain ⟨N, N', hd, ⟨n1, n2, n3⟩, ⟨m1, m2, m3⟩⟩ := two_nc m (rest S x y) (by omega) (fun i hi j hj => hc i (hsub i hi) j (hsub j hj))
        (Finset.card_pos.1 (by omega)) (Finset.card_pos.1 (by omega)) (by omega)
      obtain ⟨a1, a2, a3, a4⟩ := add_close hxy hc n1
      obtain ⟨b1, b2, b3, b4⟩ := add_close hxy hc m1
      exact ⟨_, _, insert_ne a3 b3 hd, ⟨a1, noncrossing_insert n2 a4, by rw [a2, n3]; omega⟩, ⟨b1, noncrossing_insert m2 b4, by rw [b2, m3]; omega⟩⟩

/-- **Two different two-page matchings without unpaired sites**, if both letters occur equally often, and at least twice. -/
theorem two_tp : ∀ (m : ℕ) (S : Finset ℕ), S.card ≤ m → (∀ i ∈ S, ∀ j ∈ S, col (f i) = col (f j)) → (plus f S).card = (minus f S).card → 2 ≤ (plus f S).card →
    ∃ N N', N ≠ N' ∧ (On S f N ∧ twoPage N ∧ N.card = (plus f S).card) ∧ (On S f N' ∧ twoPage N' ∧ N'.card = (plus f S).card)
  | 0, S, h, _, _, h2 => by
    obtain rfl := Finset.card_eq_zero.1 (Nat.le_zero.1 h); simp [plus] at h2
  | m + 1, S, h, hc, he, h2 => by
    by_cases hk : (plus f S).card = 2
    · obtain ⟨a, ha, a', ha', haa⟩ := Finset.one_lt_card.1 (show 1 < (plus f S).card by omega)
      obtain ⟨b, hb, b', hb', hbb⟩ := Finset.one_lt_card.1 (show 1 < (minus f S).card by omega)
      have hdiff : ∀ a ∈ plus f S, ∀ b ∈ minus f S, b ≠ a := by
        rintro a ha _ hb rfl
        have h1 := (Finset.mem_filter.1 ha).2
        rw [(Finset.mem_filter.1 hb).2] at h1; simp at h1
      have hpair : ∀ a ∈ plus f S, ∀ a' ∈ plus f S, ∀ b ∈ minus f S, ∀ b' ∈ minus f S, a ≠ a' → b ≠ b' →
          On S f {arc a b, arc a' b'} ∧ twoPage {arc a b, arc a' b'} ∧ ({arc a b, arc a' b'} : Finset Arc).card = 2 := by
        intro a ha a' ha' b hb b' hb' _ _
        have s1 := on_single hc ha hb
        have s2 := on_single hc ha' hb'
        have hsep : ∀ i, Touch (arc a b) i → ¬ Touch (arc a' b') i := by
          intro i t1 t2
          have := hdiff a ha b' hb'; have := hdiff a' ha' b hb
          rcases touch_arc.1 t1 with rfl | rfl <;> rcases touch_arc.1 t2 with t2 | t2 <;> omega
        have hne : arc a b ≠ arc a' b' := fun e => hsep a (touch_arc.2 (Or.inl rfl)) (e ▸ touch_arc.2 (Or.inl rfl))
        refine ⟨⟨fun p hp => ?_, fun p hp => ?_, fun p hp q hq i t1 t2 => ?_, fun p hp => ?_⟩, ⟨fun p => decide (p = arc a b), fun p hp q hq hx => ?_⟩, Finset.card_pair hne⟩
        · rcases Finset.mem_insert.1 hp with rfl | hp
          · exact s1.lt _ (Finset.mem_singleton_self _)
          · exact s2.lt p hp
        · rcases Finset.mem_insert.1 hp with rfl | hp
          · exact s1.mem _ (Finset.mem_singleton_self _)
          · exact s2.mem p hp
        · rcases Finset.mem_insert.1 hp with rfl | hp <;> rcases Finset.mem_insert.1 hq with rfl | hq
          · rfl
          · rw [Finset.mem_singleton.1 hq] at t2; exact absurd t2 (hsep i t1)
          · rw [Finset.mem_singleton.1 hp] at t1; exact absurd t1 (hsep i t2)
          · rw [Finset.mem_singleton.1 hp, Finset.mem_singleton.1 hq]
        · rcases Finset.mem_insert.1 hp with rfl | hp
          · exact s1.wc _ (Finset.mem_singleton_self _)
          · exact s2.wc p hp
        · have hself : ∀ p, ¬ Cross p p := fun p h => by unfold Cross at h; omega
          rcases Finset.mem_insert.1 hp with rfl | hp <;> rcases Finset.mem_insert.1 hq with rfl | hq
          · exact absurd hx (hself _)
          · rw [Finset.mem_singleton.1 hq]; simp [hne.symm]
          · rw [Finset.mem_singleton.1 hp]; simp [hne.symm]
          · rw [Finset.mem_singleton.1 hp, Finset.mem_singleton.1 hq] at hx; exact absurd hx (hself _)
      obtain ⟨u1, u2, u3⟩ := hpair a ha a' ha' b hb b' hb' haa hbb
      obtain ⟨v1, v2, v3⟩ := hpair a ha a' ha' b' hb' b hb haa hbb.symm
      refine ⟨_, _, fun e => ?_, ⟨u1, u2, by rw [u3, hk]⟩, ⟨v1, v2, by rw [v3, hk]⟩⟩
      have hm : arc a b ∈ ({arc a b', arc a' b} : Finset Arc) := by rw [← e]; exact Finset.mem_insert_self _ _
      rcases Finset.mem_insert.1 hm with h | h
      · exact hbb (arc_inj_left (hdiff a ha b hb) (hdiff a ha b' hb') h)
      · have h := Finset.mem_singleton.1 h
        have t : Touch (arc a' b) a := h ▸ touch_arc.2 (Or.inl rfl)
        have := hdiff a ha b hb
        rcases touch_arc.1 t with t | t <;> omega
    · obtain ⟨x, y, hxy⟩ := exists_close (S := S) (f := f) (Finset.card_pos.1 (by omega)) (Finset.card_pos.1 (by omega))
      obtain ⟨c1, c2, c3⟩ := card_rest hxy
      have hsub : ∀ i ∈ rest S x y, i ∈ S := fun i hi => by simp only [rest, Finset.mem_erase] at hi; exact hi.2.2
      obtain ⟨N, N', hd, ⟨n1, n2, n3⟩, ⟨m1, m2, m3⟩⟩ := two_tp m (rest S x y) (by omega) (fun i hi j hj => hc i (hsub i hi) j (hsub j hj)) (by omega) (by omega)
      obtain ⟨a1, a2, a3, a4⟩ := add_close hxy hc n1
      obtain ⟨b1, b2, b3, b4⟩ := add_close hxy hc m1
      exact ⟨_, _, insert_ne a3 b3 hd, ⟨a1, twoPage_insert n2 a4, by rw [a2, n3]; omega⟩, ⟨b1, twoPage_insert m2 b4, by rw [b2, m3]; omega⟩⟩

end

/-! ## Both colours together -/

section
variable {n : ℕ} {w : List Base} {M : Finset Arc}

/-- The sites with letters of one colour. -/
def colored (w : List Base) (n : ℕ) (c : Bool) : Finset ℕ := (Finset.range n).filter fun i => col (site w i) = c

theorem colored_same (c : Bool) : ∀ i ∈ colored w n c, ∀ j ∈ colored w n c, col (site w i) = col (site w j) := fun i hi j hj => by
  rw [(Finset.mem_filter.1 hi).2, (Finset.mem_filter.1 hj).2]

/-- Matchings of the two colours can be put together. -/
theorem join {N₁ N₂ : Finset Arc} (c : Bool) (h1 : On (colored w n c) (site w) N₁) (h2 : On (colored w n !c) (site w) N₂) :
    Matching n (N₁ ∪ N₂) ∧ Legal 0 w (N₁ ∪ N₂) ∧ (N₁ ∪ N₂).card = N₁.card + N₂.card ∧ (N₁ ∪ N₂).filter (fun p => col (site w p.1) = c) = N₁ := by
  have k1 : ∀ p ∈ N₁, ∀ i, Touch p i → i < n ∧ col (site w i) = c := fun p hp i ht => by
    have := Finset.mem_filter.1 (h1.mem p hp i ht); exact ⟨Finset.mem_range.1 this.1, this.2⟩
  have k2 : ∀ p ∈ N₂, ∀ i, Touch p i → i < n ∧ col (site w i) = !c := fun p hp i ht => by
    have := Finset.mem_filter.1 (h2.mem p hp i ht); exact ⟨Finset.mem_range.1 this.1, this.2⟩
  have hsep : ∀ p ∈ N₁, ∀ q ∈ N₂, ∀ i, Touch p i → ¬ Touch q i := fun p hp q hq i t1 t2 => by
    have a := (k1 p hp i t1).2; rw [(k2 q hq i t2).2] at a; cases c <;> simp at a
  have hd : Disjoint N₁ N₂ := Finset.disjoint_left.2 fun p hp hq => hsep p hp p hq p.1 (Or.inl rfl) (Or.inl rfl)
  refine ⟨⟨fun p hp => ?_, fun p hp q hq i t1 t2 => ?_⟩, fun p hp => ?_, Finset.card_union_of_disjoint hd, ?_⟩
  · rcases Finset.mem_union.1 hp with hp | hp
    · exact ⟨h1.lt p hp, (k1 p hp p.2 (Or.inr rfl)).1⟩
    · exact ⟨h2.lt p hp, (k2 p hp p.2 (Or.inr rfl)).1⟩
  · rcases Finset.mem_union.1 hp with hp | hp <;> rcases Finset.mem_union.1 hq with hq | hq
    · exact h1.one p hp q hq i t1 t2
    · exact absurd t2 (hsep p hp q hq i t1)
    · exact absurd t1 (hsep q hq p hp i t2)
    · exact h2.one p hp q hq i t1 t2
  · rcases Finset.mem_union.1 hp with hp | hp
    · exact ⟨by have := h1.lt p hp; omega, legal_iff.2 (h1.wc p hp)⟩
    · exact ⟨by have := h2.lt p hp; omega, legal_iff.2 (h2.wc p hp)⟩
  · ext p
    simp only [Finset.mem_filter, Finset.mem_union]
    constructor
    · rintro ⟨hp | hp, hc⟩
      · exact hp
      · have := (k2 p hp p.1 (Or.inl rfl)).2; rw [hc] at this; cases c <;> simp at this
    · exact fun hp => ⟨Or.inl hp, (k1 p hp p.1 (Or.inl rfl)).2⟩

/-- Two noncrossing matchings of different colours use two pages. -/
theorem join_twoPage {N₁ N₂ : Finset Arc} {c : Bool} (h1 : On (colored w n c) (site w) N₁) (h2 : On (colored w n !c) (site w) N₂) (n1 : noncrossing N₁)
    (n2 : noncrossing N₂) : twoPage (N₁ ∪ N₂) := by
  refine ⟨fun p => col (site w p.1), fun p hp q hq hx => ?_⟩
  have e1 : ∀ p ∈ N₁, col (site w p.1) = c := fun p hp => (Finset.mem_filter.1 (h1.mem p hp p.1 (Or.inl rfl))).2
  have e2 : ∀ p ∈ N₂, col (site w p.1) = !c := fun p hp => (Finset.mem_filter.1 (h2.mem p hp p.1 (Or.inl rfl))).2
  rcases Finset.mem_union.1 hp with hp | hp <;> rcases Finset.mem_union.1 hq with hq | hq
  · exact absurd hx (n1 p hp q hq)
  · simp only [e1 p hp, e2 q hq]; cases c <;> simp
  · simp only [e2 p hp, e1 q hq]; cases c <;> simp
  · exact absurd hx (n2 p hp q hq)

/-- The arcs of one colour use the two letters of this colour. -/
theorem color_le (hm : Matching n M) (hl : Legal 0 w M) (c : Bool) {u : ℕ} (hu : ∀ p ∈ M, ¬ Touch p u) :
    (M.filter fun p => col (site w p.1) = c).card ≤ ((plus (site w) (colored w n c)).erase u).card ∧
    (M.filter fun p => col (site w p.1) = c).card ≤ ((minus (site w) (colored w n c)).erase u).card := by
  have hwc : ∀ p ∈ M, site w p.2 = comp (site w p.1) := fun p hp => legal_iff.1 (hl p hp).2
  have hr : ∀ p ∈ M, ∀ i, Touch p i → i < n := fun p hp i ht => by
    have := hm.lt p hp
    rcases ht with rfl | rfl <;> omega
  constructor
  · refine Finset.card_le_card_of_injOn (alpha (site w)) (fun p hp => ?_) fun p hp q hq e => ?_
    · obtain ⟨hp, hc⟩ := Finset.mem_filter.1 (Finset.mem_coe.1 hp)
      obtain ⟨a1, _, a3⟩ := letters_ab (hwc p hp)
      exact Finset.mem_coe.2 (Finset.mem_erase.2 ⟨fun e => hu p hp (e ▸ touch_alpha), Finset.mem_filter.2
        ⟨Finset.mem_filter.2 ⟨Finset.mem_range.2 (hr p hp _ touch_alpha), by rw [a3, hc]⟩, a1⟩⟩)
    · exact hm.one p (Finset.mem_filter.1 (Finset.mem_coe.1 hp)).1 q (Finset.mem_filter.1 (Finset.mem_coe.1 hq)).1 (alpha (site w) p) touch_alpha (by rw [e]; exact touch_alpha)
  · refine Finset.card_le_card_of_injOn (beta (site w)) (fun p hp => ?_) fun p hp q hq e => ?_
    · obtain ⟨hp, hc⟩ := Finset.mem_filter.1 (Finset.mem_coe.1 hp)
      obtain ⟨a1, a2, a3⟩ := letters_ab (hwc p hp)
      exact Finset.mem_coe.2 (Finset.mem_erase.2 ⟨fun e => hu p hp (e ▸ touch_beta), Finset.mem_filter.2
        ⟨Finset.mem_filter.2 ⟨Finset.mem_range.2 (hr p hp _ touch_beta), by rw [a2, col_comp, a3, hc]⟩, by rw [a2, pos_comp, a1]; rfl⟩⟩)
    · exact hm.one p (Finset.mem_filter.1 (Finset.mem_coe.1 hp)).1 q (Finset.mem_filter.1 (Finset.mem_coe.1 hq)).1 (beta (site w) p) touch_beta (by rw [e]; exact touch_beta)

/-- **Two-page matchings with an unpaired site have no design if they have two or more pairs** (`θ = 0`). -/
theorem twoPage_unpaired (hd : DesignableIn twoPage 0 n M) (hn : 2 * M.card < n) : M.card ≤ 1 := by
  obtain ⟨w, h⟩ := hd
  obtain ⟨u, hu, hf⟩ := exists_free h.matching hn
  have hfilter : ∀ c : Bool, (M.filter fun p => col (site w p.1) = c).card + (M.filter fun p => col (site w p.1) = !c).card = M.card := by
    intro c
    rw [← Finset.card_filter_add_card_filter_not (s := M) fun p => col (site w p.1) = c]
    congr 2
    refine Finset.filter_congr fun p _ => ?_
    cases col (site w p.1) <;> cases c <;> simp
  -- the colour of the unpaired site
  set c := col (site w u) with hc
  obtain ⟨N₂, b1, b2, b3⟩ := exists_nc (f := site w) _ (colored w n !c) le_rfl (colored_same _)
  obtain ⟨N₁, a1, a2, a3⟩ := exists_nc (f := site w) _ (colored w n c) le_rfl (colored_same _)
  have hle : ∀ c : Bool, (M.filter fun p => col (site w p.1) = c).card ≤ min (plus (site w) (colored w n c)).card (minus (site w) (colored w n c)).card := fun c => by
    have := color_le h.matching h.legal c hf
    exact le_min (this.1.trans Finset.card_erase_le) (this.2.trans Finset.card_erase_le)
  have l1 := hle c
  have l2 := hle !c
  have l3 := hfilter c
  -- every combination of noncrossing maximum matchings is `M`
  have hall : ∀ N N', On (colored w n c) (site w) N → On (colored w n !c) (site w) N' → twoPage (N ∪ N') → M.card ≤ N.card + N'.card → N ∪ N' = M := by
    intro N N' h1 h2 h3 h4
    obtain ⟨j1, j2, j3, _⟩ := join c h1 h2
    by_contra hne
    have := h.max _ j1 j2 h3 hne
    omega
  have hM := hall N₁ N₂ a1 b1 (join_twoPage a1 b1 a2 b2) (by omega)
  have hcardM : M.card = N₁.card + N₂.card := by rw [← hM]; exact (join c a1 b1).2.2.1
  -- the colour of the unpaired site has no pair
  have hzero : N₁.card = 0 := by
    by_contra hz
    have p1 : (plus (site w) (colored w n c)).Nonempty := Finset.card_pos.1 (by omega)
    have p2 : (minus (site w) (colored w n c)).Nonempty := Finset.card_pos.1 (by omega)
    by_cases he : (plus (site w) (colored w n c)).card = (minus (site w) (colored w n c)).card
    · have hmem : u ∈ colored w n c := Finset.mem_filter.2 ⟨Finset.mem_range.2 hu, rfl⟩
      have hb := color_le h.matching h.legal c hf
      cases hp : pos (site w u)
      · have hmem' : u ∈ minus (site w) (colored w n c) := Finset.mem_filter.2 ⟨hmem, hp⟩
        have := hb.2; rw [Finset.card_erase_of_mem hmem'] at this; omega
      · have hmem' : u ∈ plus (site w) (colored w n c) := Finset.mem_filter.2 ⟨hmem, hp⟩
        have := hb.1; rw [Finset.card_erase_of_mem hmem'] at this; omega
    · obtain ⟨N, N', hne, ⟨n1, n2, n3⟩, ⟨m1, m2, m3⟩⟩ := two_nc (f := site w) _ (colored w n c) le_rfl (colored_same _) p1 p2 he
      have e1 := hall N N₂ n1 b1 (join_twoPage n1 b1 n2 b2) (by omega)
      have e2 := hall N' N₂ m1 b1 (join_twoPage m1 b1 m2 b2) (by omega)
      refine hne ?_
      rw [← (join c n1 b1).2.2.2, ← (join c m1 b1).2.2.2, e1, e2]
  by_contra hgt
  -- the other colour has two different matchings
  have hun : ∀ N, (∅ : Finset Arc) ∪ N = N := fun N => by simp
  have hgen : ∀ N N', N ≠ N' → On (colored w n !c) (site w) N → On (colored w n !c) (site w) N' → twoPage N → twoPage N' → M.card ≤ N.card → M.card ≤ N'.card → False := by
    intro N N' hne h1 h2 h3 h4 h5 h6
    have e1 := hall ∅ N (on_empty _ _) h1 (by rw [hun]; exact h3) (by simpa using h5)
    have e2 := hall ∅ N' (on_empty _ _) h2 (by rw [hun]; exact h4) (by simpa using h6)
    rw [hun] at e1 e2
    exact hne (e1.trans e2.symm)
  by_cases he : (plus (site w) (colored w n !c)).card = (minus (site w) (colored w n !c)).card
  · obtain ⟨N, N', hne, ⟨n1, n2, n3⟩, ⟨m1, m2, m3⟩⟩ := two_tp (f := site w) _ (colored w n !c) le_rfl (colored_same _) he (by omega)
    exact hgen N N' hne n1 m1 n2 m2 (by omega) (by omega)
  · obtain ⟨N, N', hne, ⟨n1, n2, n3⟩, ⟨m1, m2, m3⟩⟩ := two_nc (f := site w) _ (colored w n !c) le_rfl (colored_same _) (Finset.card_pos.1 (by omega))
      (Finset.card_pos.1 (by omega)) he
    exact hgen N N' hne n1 m1 (noncrossing_twoPage n2) (noncrossing_twoPage m2) (by omega) (by omega)
end

/-! ## H-type pseudoknots without unpaired sites -/

/-- Two nested matchings with the same left ends and the same right ends are equal. -/
theorem nested_unique {X X' : Finset Arc} (h1 : ∀ p ∈ X, ∀ q ∈ X, ∀ i, Touch p i → Touch q i → p = q) (h2 : ∀ p ∈ X', ∀ q ∈ X', ∀ i, Touch p i → Touch q i → p = q)
    (n1 : Nested X) (n2 : Nested X') (l1 : ∀ p ∈ X', ∃ q ∈ X, q.1 = p.1) (l2 : ∀ p ∈ X, ∃ q ∈ X', q.1 = p.1) (r1 : ∀ p ∈ X', ∃ q ∈ X, q.2 = p.2)
    (r2 : ∀ p ∈ X, ∃ q ∈ X', q.2 = p.2) : ∀ (m : ℕ) (p : Arc), p.1 ≤ m → p ∈ X' → p ∈ X := by
  intro m
  induction m using Nat.strong_induction_on with
  | _ m ih =>
    intro p hm hp
    have ih' : ∀ q ∈ X', q.1 < p.1 → q ∈ X := fun q hq hlt => ih q.1 (by omega) q le_rfl hq
    obtain ⟨q, hq, e⟩ := l1 p hp
    rcases Nat.lt_trichotomy p.2 q.2 with hlt | heq | hlt
    · obtain ⟨r, hr, er⟩ := r2 q hq
      have hrp : r.1 < p.1 := by
        by_contra hge
        rcases Nat.lt_or_ge p.1 r.1 with h | h
        · have := n2 p hp r hr h; omega
        · have := h2 p hp r hr p.1 (Or.inl rfl) (Or.inl (by omega)); rw [this] at hlt; omega
      have := h1 r (ih' r hr hrp) q hq q.2 (Or.inr er.symm) (Or.inr rfl)
      rw [this] at hrp; omega
    · have : p = q := Prod.ext e.symm heq
      rw [this]; exact hq
    · obtain ⟨r, hr, er⟩ := r1 p hp
      have hrq : r.1 < q.1 := by
        by_contra hge
        rcases Nat.lt_or_ge q.1 r.1 with h | h
        · have := n1 q hq r hr h; omega
        · have := h1 q hq r hr q.1 (Or.inl rfl) (Or.inl (by omega)); rw [this] at hlt; omega
      obtain ⟨s, hs, es⟩ := l2 r hr
      have hs' := ih' s hs (by omega)
      have e1 := h1 s hs' r hr r.1 (Or.inl es.symm) (Or.inl rfl)
      have e2 := h2 s hs p hp p.2 (Or.inr (by rw [e1, er])) (Or.inr rfl)
      rw [e2] at es; omega

open Classical in
/-- **H-type pseudoknots without unpaired sites are designable among all two-page matchings**, for every `θ` that their own arcs respect.  The word has A and U on the first
stem, C and G on the second one. -/
theorem htype_designable {θ n : ℕ} {M : Finset Arc} (hm : Matching n M) (hH : HType M) (hθ : ∀ p ∈ M, p.1 + θ < p.2) (hn : n = 2 * M.card) : DesignableIn twoPage θ n M := by
  have htp := htype_twoPage hH
  obtain ⟨S₁, S₂, ⟨p₀, hp₀⟩, ⟨q₀, hq₀⟩, hM, n1, n2, hc⟩ := hH
  have m1 : ∀ p ∈ S₁, p ∈ M := fun p hp => by rw [hM]; exact Finset.mem_union_left _ hp
  have m2 : ∀ p ∈ S₂, p ∈ M := fun p hp => by rw [hM]; exact Finset.mem_union_right _ hp
  -- the four kinds of sites
  let L₁ : ℕ → Prop := fun i => ∃ p ∈ S₁, p.1 = i
  let R₁ : ℕ → Prop := fun i => ∃ p ∈ S₁, p.2 = i
  let L₂ : ℕ → Prop := fun i => ∃ p ∈ S₂, p.1 = i
  let R₂ : ℕ → Prop := fun i => ∃ p ∈ S₂, p.2 = i
  have o1 : ∀ i j, L₁ i → L₂ j → i < j := by rintro _ _ ⟨p, hp, rfl⟩ ⟨q, hq, rfl⟩; exact (hc p hp q hq).1
  have o2 : ∀ i j, L₂ i → R₁ j → i < j := by rintro _ _ ⟨q, hq, rfl⟩ ⟨p, hp, rfl⟩; exact (hc p hp q hq).2.1
  have o3 : ∀ i j, R₁ i → R₂ j → i < j := by rintro _ _ ⟨p, hp, rfl⟩ ⟨q, hq, rfl⟩; exact (hc p hp q hq).2.2
  have o4 : ∀ i j, L₁ i → R₁ j → i < j := fun i j h1 h2 => (o1 i q₀.1 h1 ⟨q₀, hq₀, rfl⟩).trans (o2 _ j ⟨q₀, hq₀, rfl⟩ h2)
  have o5 : ∀ i j, L₂ i → R₂ j → i < j := fun i j h1 h2 => (o2 i p₀.2 h1 ⟨p₀, hp₀, rfl⟩).trans (o3 _ j ⟨p₀, hp₀, rfl⟩ h2)
  have o6 : ∀ i j, L₁ i → R₂ j → i < j := fun i j h1 h2 => (o4 i p₀.2 h1 ⟨p₀, hp₀, rfl⟩).trans (o3 _ j ⟨p₀, hp₀, rfl⟩ h2)
  let f : ℕ → Base := fun i => if L₁ i then .A else if R₁ i then .U else if L₂ i then .C else .G
  have f1 : ∀ i, L₁ i → f i = .A := fun i h => ite_eq_left h
  have f2 : ∀ i, R₁ i → f i = .U := fun i h => by
    have : ¬ L₁ i := fun h' => absurd (o4 i i h' h) (lt_irrefl i)
    simp only [f, this, h, ite_true, ite_false]
  have f3 : ∀ i, L₂ i → f i = .C := fun i h => by
    have a : ¬ L₁ i := fun h' => absurd (o1 i i h' h) (lt_irrefl i)
    have b : ¬ R₁ i := fun h' => absurd (o2 i i h h') (lt_irrefl i)
    simp only [f, a, b, h, ite_true, ite_false]
  have f4 : ∀ i, R₂ i → f i = .G := fun i h => by
    have a : ¬ L₁ i := fun h' => absurd (o6 i i h' h) (lt_irrefl i)
    have b : ¬ R₁ i := fun h' => absurd (o3 i i h' h) (lt_irrefl i)
    have c : ¬ L₂ i := fun h' => absurd (o5 i i h' h) (lt_irrefl i)
    simp only [f, a, b, c, ite_false]
  have kind : ∀ i, i < n → L₁ i ∨ R₁ i ∨ L₂ i ∨ R₂ i := fun i hi => by
    obtain ⟨p, hp, ht⟩ := covered hm hn.le hi
    rw [hM] at hp
    rcases Finset.mem_union.1 hp with hp | hp <;> rcases ht with rfl | rfl
    · exact Or.inl ⟨p, hp, rfl⟩
    · exact Or.inr (Or.inl ⟨p, hp, rfl⟩)
    · exact Or.inr (Or.inr (Or.inl ⟨p, hp, rfl⟩))
    · exact Or.inr (Or.inr (Or.inr ⟨p, hp, rfl⟩))
  refine ⟨word n f, length_word n f, hm, fun p hp => ?_, htp, fun M' h1 h2 h3 hne => ?_⟩
  · have hlt := hm.lt p hp
    rw [site_word (by omega), site_word (by omega)]
    refine ⟨hθ p hp, legal_iff.2 ?_⟩
    rw [hM] at hp
    rcases Finset.mem_union.1 hp with hp | hp
    · rw [f1 p.1 ⟨p, hp, rfl⟩, f2 p.2 ⟨p, hp, rfl⟩]; rfl
    · rw [f3 p.1 ⟨p, hp, rfl⟩, f4 p.2 ⟨p, hp, rfl⟩]; rfl
  · by_contra hge
    have hn' : n ≤ 2 * M'.card := by omega
    -- arcs of the rival join the two ends of the same stem
    have hk : ∀ p ∈ M', (L₁ p.1 ∧ R₁ p.2) ∨ (L₂ p.1 ∧ R₂ p.2) := by
      intro p hp
      have hlt := h1.lt p hp
      have hw := (h2 p hp).2
      rw [site_word (by omega), site_word (by omega)] at hw
      have hw := legal_iff.1 hw
      rcases kind p.1 (by omega) with a | a | a | a <;> rcases kind p.2 (by omega) with b | b | b | b <;>
        simp only [f1 _, f2 _, f3 _, f4 _, a, b, comp, reduceCtorEq] at hw
      · exact Or.inl ⟨a, b⟩
      · exact absurd (o4 _ _ b a) (by omega)
      · exact Or.inr ⟨a, b⟩
      · exact absurd (o5 _ _ b a) (by omega)
    obtain ⟨col, hcol⟩ := h3
    have hcross : ∀ p ∈ M', ∀ q ∈ M', L₁ p.1 → R₁ p.2 → L₂ q.1 → R₂ q.2 → col p ≠ col q := fun p hp q hq a b c d =>
      hcol p hp q hq (Or.inl ⟨o1 _ _ a c, o2 _ _ c b, o3 _ _ b d⟩)
    -- the arcs of each kind
    let X₁ := M'.filter fun p => L₁ p.1
    let X₂ := M'.filter fun p => L₂ p.1
    have k1 : ∀ p ∈ X₁, p ∈ M' ∧ L₁ p.1 ∧ R₁ p.2 := fun p hp => by
      obtain ⟨hp, hL⟩ := Finset.mem_filter.1 hp
      rcases hk p hp with h | h
      · exact ⟨hp, h⟩
      · exact absurd (o1 _ _ hL h.1) (lt_irrefl _)
    have k2 : ∀ p ∈ X₂, p ∈ M' ∧ L₂ p.1 ∧ R₂ p.2 := fun p hp => by
      obtain ⟨hp, hL⟩ := Finset.mem_filter.1 hp
      rcases hk p hp with h | h
      · exact absurd (o1 _ _ h.1 hL) (lt_irrefl _)
      · exact ⟨hp, h⟩
    have hmem : ∀ i, (∃ p ∈ M, Touch p i) → i < n := fun i ⟨p, hp, ht⟩ => by
      have := hm.lt p hp; rcases ht with rfl | rfl <;> omega
    -- every site is used by the rival
    have g1 : ∀ i, L₁ i → ∃ q ∈ X₁, q.1 = i := by
      rintro _ ⟨p, hp, rfl⟩
      obtain ⟨q, hq, ht⟩ := covered h1 hn' (hmem p.1 ⟨p, m1 p hp, Or.inl rfl⟩)
      have hL : L₁ p.1 := ⟨p, hp, rfl⟩
      rcases hk q hq with ⟨a, b⟩ | ⟨a, b⟩ <;> rcases ht with e | e
      · exact ⟨q, Finset.mem_filter.2 ⟨hq, a⟩, e.symm⟩
      · rw [← e] at b; exact absurd (o4 _ _ hL b) (lt_irrefl _)
      · rw [← e] at a; exact absurd (o1 _ _ hL a) (lt_irrefl _)
      · rw [← e] at b; exact absurd (o6 _ _ hL b) (lt_irrefl _)
    have g2 : ∀ i, R₁ i → ∃ q ∈ X₁, q.2 = i := by
      rintro _ ⟨p, hp, rfl⟩
      obtain ⟨q, hq, ht⟩ := covered h1 hn' (hmem p.2 ⟨p, m1 p hp, Or.inr rfl⟩)
      have hR : R₁ p.2 := ⟨p, hp, rfl⟩
      rcases hk q hq with ⟨a, b⟩ | ⟨a, b⟩ <;> rcases ht with e | e
      · rw [← e] at a; exact absurd (o4 _ _ a hR) (lt_irrefl _)
      · exact ⟨q, Finset.mem_filter.2 ⟨hq, a⟩, e.symm⟩
      · rw [← e] at a; exact absurd (o2 _ _ a hR) (lt_irrefl _)
      · rw [← e] at b; exact absurd (o3 _ _ hR b) (lt_irrefl _)
    have g3 : ∀ i, L₂ i → ∃ q ∈ X₂, q.1 = i := by
      rintro _ ⟨p, hp, rfl⟩
      obtain ⟨q, hq, ht⟩ := covered h1 hn' (hmem p.1 ⟨p, m2 p hp, Or.inl rfl⟩)
      have hL : L₂ p.1 := ⟨p, hp, rfl⟩
      rcases hk q hq with ⟨a, b⟩ | ⟨a, b⟩ <;> rcases ht with e | e
      · rw [← e] at a; exact absurd (o1 _ _ a hL) (lt_irrefl _)
      · rw [← e] at b; exact absurd (o2 _ _ hL b) (lt_irrefl _)
      · exact ⟨q, Finset.mem_filter.2 ⟨hq, a⟩, e.symm⟩
      · rw [← e] at b; exact absurd (o5 _ _ hL b) (lt_irrefl _)
    have g4 : ∀ i, R₂ i → ∃ q ∈ X₂, q.2 = i := by
      rintro _ ⟨p, hp, rfl⟩
      obtain ⟨q, hq, ht⟩ := covered h1 hn' (hmem p.2 ⟨p, m2 p hp, Or.inr rfl⟩)
      have hR : R₂ p.2 := ⟨p, hp, rfl⟩
      rcases hk q hq with ⟨a, b⟩ | ⟨a, b⟩ <;> rcases ht with e | e
      · rw [← e] at a; exact absurd (o6 _ _ a hR) (lt_irrefl _)
      · rw [← e] at b; exact absurd (o3 _ _ b hR) (lt_irrefl _)
      · rw [← e] at a; exact absurd (o5 _ _ a hR) (lt_irrefl _)
      · exact ⟨q, Finset.mem_filter.2 ⟨hq, a⟩, e.symm⟩
    obtain ⟨y₁, hy₁, _⟩ := g1 p₀.1 ⟨p₀, hp₀, rfl⟩
    obtain ⟨y₂, hy₂, _⟩ := g3 q₀.1 ⟨q₀, hq₀, rfl⟩
    have tri : ∀ a b c : Bool, a ≠ c → b ≠ c → a = b := by decide
    -- the arcs of each kind are nested, otherwise three arcs cross each other
    have N1 : Nested X₁ := fun p hp q hq hlt => by
      obtain ⟨p1, p2, p3⟩ := k1 p hp
      obtain ⟨q1, q2, q3⟩ := k1 q hq
      obtain ⟨r1, r2, r3⟩ := k2 y₂ hy₂
      by_contra hge
      have hne2 : p.2 ≠ q.2 := fun e => by have := h1.one p p1 q q1 p.2 (Or.inr rfl) (Or.inr e); rw [this] at hlt; omega
      exact hcol p p1 q q1 (Or.inl ⟨hlt, o4 _ _ q2 p3, by omega⟩) (tri _ _ _ (hcross p p1 y₂ r1 p2 p3 r2 r3) (hcross q q1 y₂ r1 q2 q3 r2 r3))
    have N2 : Nested X₂ := fun p hp q hq hlt => by
      obtain ⟨p1, p2, p3⟩ := k2 p hp
      obtain ⟨q1, q2, q3⟩ := k2 q hq
      obtain ⟨r1, r2, r3⟩ := k1 y₁ hy₁
      by_contra hge
      have hne2 : p.2 ≠ q.2 := fun e => by have := h1.one p p1 q q1 p.2 (Or.inr rfl) (Or.inr e); rw [this] at hlt; omega
      exact hcol p p1 q q1 (Or.inl ⟨hlt, o5 _ _ q2 p3, by omega⟩) (tri _ _ _ (hcross y₁ r1 p p1 r2 r3 p2 p3).symm (hcross y₁ r1 q q1 r2 r3 q2 q3).symm)
    have u1 := nested_unique (X := S₁) (X' := X₁) (fun p hp q hq => hm.one p (m1 p hp) q (m1 q hq)) (fun p hp q hq => h1.one p (k1 p hp).1 q (k1 q hq).1) n1 N1
      (fun p hp => (k1 p hp).2.1) (fun p hp => g1 p.1 ⟨p, hp, rfl⟩) (fun p hp => (k1 p hp).2.2) (fun p hp => g2 p.2 ⟨p, hp, rfl⟩)
    have u2 := nested_unique (X := S₂) (X' := X₂) (fun p hp q hq => hm.one p (m2 p hp) q (m2 q hq)) (fun p hp q hq => h1.one p (k2 p hp).1 q (k2 q hq).1) n2 N2
      (fun p hp => (k2 p hp).2.1) (fun p hp => g3 p.1 ⟨p, hp, rfl⟩) (fun p hp => (k2 p hp).2.2) (fun p hp => g4 p.2 ⟨p, hp, rfl⟩)
    have hsub : M' ⊆ M := fun p hp => by
      rcases hk p hp with ⟨a, _⟩ | ⟨a, _⟩
      · exact m1 p (u1 p.1 p le_rfl (Finset.mem_filter.2 ⟨hp, a⟩))
      · exact m2 p (u2 p.1 p le_rfl (Finset.mem_filter.2 ⟨hp, a⟩))
    exact hne (Finset.eq_of_subset_of_card_le hsub (by omega))

theorem htype_card {M : Finset Arc} (h : HType M) : 2 ≤ M.card := by
  obtain ⟨S₁, S₂, ⟨p, hp⟩, ⟨q, hq⟩, rfl, _, _, hc⟩ := h
  refine Finset.one_lt_card.2 ⟨p, Finset.mem_union_left _ hp, q, Finset.mem_union_right _ hq, fun e => ?_⟩
  have := (hc p hp q hq).1; rw [e] at this; omega

/-- **Exact characterization of H-type pseudoknots** (`θ = 0`, competitors: all two-page matchings): designable if and only if no site is unpaired.  Both stems may have any
length, and bulges cannot occur without unpaired sites. -/
theorem htype_iff {n : ℕ} {M : Finset Arc} (hm : Matching n M) (hH : HType M) : DesignableIn twoPage 0 n M ↔ n = 2 * M.card := by
  have h1 := two_card_le hm
  have h2 := htype_card hH
  constructor
  · intro hd
    by_contra hne
    have := twoPage_unpaired hd (by omega)
    omega
  · exact htype_designable hm hH fun p hp => by have := hm.lt p hp; omega

/-- **Separation**: an H-type pseudoknot without unpaired sites and with at least three pairs is designable among two-page matchings, and also among noncrossing structures and
H-type pseudoknots, but not among all matchings. -/
theorem htype_separation {n : ℕ} {M : Finset Arc} (hm : Matching n M) (hH : HType M) (hn : n = 2 * M.card) (h3 : 3 ≤ M.card) :
    DesignableIn twoPage 0 n M ∧ DesignableIn hClass 0 n M ∧ ¬ DesignableIn unrestricted 0 n M := by
  have h := (htype_iff hm hH).2 hn
  refine ⟨h, h.mono (fun _ => hClass_twoPage) (Or.inr hH), fun hd => ?_⟩
  have := (unrestricted_iff hm).1 hd
  omega

end Pseudoknots.Crossing
