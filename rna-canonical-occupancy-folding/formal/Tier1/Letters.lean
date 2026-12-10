/-
The letters of a canonical target.

The label rule of `Rule.lean` is applied to all loops from the outside to the inside.  `letters_good`: the resulting word satisfies the local
conditions of `Good.lean` whenever every loop fits the rule (`LoopsFit`).
Author: Pomirleanu Vlad-Andrei
-/
import Tier1.Good
set_option autoImplicit false
namespace Tier1
namespace Canonical
open Finset RNA

/-! ## The shape of a loop -/

section Shape
variable (T : Finset Pair)

/-- The helix that starts with the pair `b` has at least three pairs, or it is a hairpin. -/
def Long (b : Pair) : Prop := (b.1 + 2, b.2 - 2) ∈ T ∨ ¬ ∃ s ∈ T, b.1 + 1 < s.1 ∧ s.2 < b.2 - 1

open Classical in
/-- Which helices on the loop of `b` are long. -/
noncomputable def kinds (b : Pair) : List Bool := (List.range (sib T b).card).map fun i => decide (∃ c ∈ sib T b, idx T c = i ∧ Long T c)

open Classical in
/-- Where the loop of `b` has unpaired sites. -/
noncomputable def gaps (b : Pair) : List Bool := decide (¬ (up T b).Nonempty ∨ ¬ Paired T ((par T b).1 + 1)) ::
  (List.range (sib T b).card).map fun i => decide (∃ c ∈ sib T b, idx T c = i ∧ ¬ Paired T (c.2 + 1))

/-- The letters along a helix: this pair, the next one, all others, the previous one; and the restrictions on the inner loop. -/
structure PS where
  cur : Nucleotide
  nxt : Nucleotide
  rst : Nucleotide
  prv : Nucleotide
  e5 : Option Nucleotide
  e3 : Option Nucleotide

def PS.next (s : PS) : PS := ⟨s.nxt, s.rst, s.rst, s.cur, s.e5, s.e3⟩
def PS.cl (s : PS) : Cl := ⟨s.cur.comp, s.prv.comp, s.e5, s.e3⟩

/-- The first pair of helix `k` on a loop. -/
def first (t : Bool) (cl : Option Cl) (g : List Bool) (L : List Lab) (k : ℕ) : PS :=
  ⟨(lab L k).1, (lab L k).2, if strong (lab L k).2 then (lab L k).2 else (lab L k).1, (lab L k).1,
    forb t (lab L k) (lft cl g L k), forb t (lab L k) (rgt cl g L k)⟩

variable (t : Bool)

noncomputable def ps : ℕ → Pair → PS
  | 0, b => first t none (gaps T b) (selectLab t none (kinds T b) (gaps T b)) (idx T b)
  | k + 1, b =>
    let s := ps k (par T b)
    if b = ((par T b).1 + 1, (par T b).2 - 1) then s.next
    else first t (some s.cl) (gaps T b) (selectLab t (some s.cl) (kinds T b) (gaps T b)) (idx T b)

/-- The state of a pair. -/
noncomputable def sp (b : Pair) : PS := ps T t (up T b).card b

open Classical in
/-- The closing helix of the loop of `b`. -/
noncomputable def clo (b : Pair) : Option Cl := if (up T b).Nonempty then some (sp T t (par T b)).cl else none

/-- The labels on the loop of `b`. -/
noncomputable def labs (b : Pair) : List Lab := selectLab t (clo T t b) (kinds T b) (gaps T b)

open Classical in
/-- The letters of the sites. -/
noncomputable def ltr (p : ℕ) : Nucleotide :=
  if h : ∃ q, (p, q) ∈ T then (sp T t (p, h.choose)).cur else if h : ∃ q, (q, p) ∈ T then (sp T t (h.choose, p)).cur.comp else .A

/-- The loops for which the rule has labels. -/
def LoopsFit : Prop := ∀ i j, Head T i j →
  (sib T (i, j)).card ≤ (if (up T (i, j)).Nonempty then (if t then 3 else 4) else (if t then 4 else 5)) ∧
  (t = false → (sib T (i, j)).card = (if (up T (i, j)).Nonempty then 4 else 5) → spread (kinds T (i, j)) (gaps T (i, j)) = false)

end Shape

section Geometry
variable {T : Finset Pair} {t : Bool}

theorem bit_map {f : ℕ → Bool} {n i : ℕ} (h : i < n) : bit ((List.range n).map f) i = f i := by
  unfold bit; rw [List.getD_eq_getElem?_getD, List.getElem?_map, List.getElem?_range h]; rfl

theorem sib_iff {b c : Pair} (hb : b ∈ T) : c ∈ sib T b ↔ c ∈ T ∧ up T c = up T b := by
  have _ := hb; exact mem_sib

theorem idx_inj (hT : Nest T) {b c : Pair} (hb : b ∈ T) (hc : c ∈ T) (h : up T b = up T c) (he : idx T b = idx T c) : b = c := by
  rcases Nat.lt_trichotomy b.1 c.1 with g | g | g
  · have := idx_mono hb h g; omega
  · exact Prod.ext g (hT.left (i := b.1) hb (by rw [g]; exact hc))
  · have := idx_mono hc h.symm g; omega

theorem idx_surj (hT : Nest T) {b : Pair} {k : ℕ} (hk : k < (sib T b).card) : ∃ c ∈ T, up T c = up T b ∧ idx T c = k := by
  have h1 : (sib T b).image (idx T) ⊆ range (sib T b).card := by
    intro x hx
    obtain ⟨c, hc, rfl⟩ := mem_image.1 hx
    obtain ⟨c1, c2⟩ := mem_sib.1 hc
    rw [mem_range, ← sib_congr c2]; exact idx_lt c c1
  have h2 : ((sib T b).image (idx T)).card = (sib T b).card := by
    refine card_image_of_injOn fun c hc d hd he => ?_
    obtain ⟨c1, c2⟩ := mem_sib.1 hc
    obtain ⟨d1, d2⟩ := mem_sib.1 hd
    exact idx_inj hT c1 d1 (c2.trans d2.symm) he
  have h3 := eq_of_subset_of_card_le h1 (by rw [h2, card_range])
  have h4 : k ∈ (sib T b).image (idx T) := by rw [h3]; exact mem_range.2 hk
  obtain ⟨c, hc, e⟩ := mem_image.1 h4
  exact ⟨c, (mem_sib.1 hc).1, (mem_sib.1 hc).2, e⟩

theorem kinds_congr {b c : Pair} (h : up T b = up T c) : kinds T b = kinds T c := by unfold kinds; rw [sib_congr h]

theorem par_congr' {b c : Pair} (h : up T b = up T c) : par T b = par T c := by
  unfold par
  by_cases g : (up T c).Nonempty
  · simp only [h]
  · simp only [h]

theorem gaps_congr {b c : Pair} (h : up T b = up T c) : gaps T b = gaps T c := by unfold gaps; rw [sib_congr h, par_congr' h, h]

theorem clo_congr {b c : Pair} (h : up T b = up T c) : clo T t b = clo T t c := by unfold clo; rw [par_congr' h, h]

theorem labs_congr {b c : Pair} (h : up T b = up T c) : labs T t b = labs T t c := by
  unfold labs; rw [clo_congr h, kinds_congr h, gaps_congr h]

theorem kinds_length (b : Pair) : (kinds T b).length = (sib T b).card := by simp [kinds]
theorem gaps_length (b : Pair) : (gaps T b).length = (sib T b).card + 1 := by simp [gaps]

theorem bit_kinds (hT : Nest T) {c : Pair} (hc : c ∈ T) : bit (kinds T c) (idx T c) = true ↔ Long T c := by
  classical
  unfold kinds
  rw [bit_map (idx_lt c hc), decide_eq_true_eq]
  constructor
  · rintro ⟨d, d1, d2, d3⟩
    obtain ⟨d4, d5⟩ := mem_sib.1 d1
    rw [← idx_inj hT d4 hc d5 d2]; exact d3
  · exact fun h => ⟨c, mem_sib.2 ⟨hc, rfl⟩, rfl, h⟩

theorem bit_gaps (hT : Nest T) {c : Pair} (hc : c ∈ T) : bit (gaps T c) (idx T c + 1) = true ↔ ¬ Paired T (c.2 + 1) := by
  classical
  have : bit (gaps T c) (idx T c + 1) = bit ((List.range (sib T c).card).map fun i => decide (∃ d ∈ sib T c, idx T d = i ∧ ¬ Paired T (d.2 + 1))) (idx T c) := by
    unfold gaps bit; rw [List.getD_cons_succ]
  rw [this, bit_map (idx_lt c hc), decide_eq_true_eq]
  constructor
  · rintro ⟨d, d1, d2, d3⟩
    obtain ⟨d4, d5⟩ := mem_sib.1 d1
    rw [← idx_inj hT d4 hc d5 d2]; exact d3
  · exact fun h => ⟨c, mem_sib.2 ⟨hc, rfl⟩, rfl, h⟩

theorem bit_zero (b : Pair) : bit (gaps T b) 0 = true ↔ ¬ (up T b).Nonempty ∨ ¬ Paired T ((par T b).1 + 1) := by
  classical
  unfold gaps bit; rw [List.getD_cons_zero, decide_eq_true_eq]

/-- The helix directly behind `c`. -/
theorem after_open (hT : Nest T) {c : Pair} {q : ℕ} (hc : c ∈ T) (h : (c.2 + 1, q) ∈ T) :
    up T c = up T (c.2 + 1, q) ∧ idx T (c.2 + 1, q) = idx T c + 1 := by
  have h0 : c.1 < c.2 := hT.lt hc
  have h1 := hT.lt h
  have hu : up T c = up T (c.2 + 1, q) := by
    ext s
    rw [mem_up, mem_up]
    simp only
    constructor
    · rintro ⟨s1, s2, s3⟩
      have g : s.2 ≠ c.2 + 1 := fun e => hT.mixed (i := s.1) (j := s.2) (k := q) s1 (by rw [e]; exact h)
      refine ⟨s1, by omega, ?_⟩
      rcases Nat.lt_trichotomy s.2 q with g' | g' | g'
      · exact (hT.cross (i := s.1) (j := s.2) s1 h (by omega) (by omega) g').elim
      · have := hT.right (i := s.1) (j := c.2 + 1) (k := q) (by rw [← g']; exact s1) h; omega
      · exact g'
    · rintro ⟨s1, s2, s3⟩
      have g : s.1 ≠ c.2 := fun e => hT.mixed (i := c.1) (j := c.2) (k := s.2) hc (by rw [← e]; exact s1)
      refine ⟨s1, ?_, by omega⟩
      rcases Nat.lt_trichotomy s.1 c.1 with g' | g' | g'
      · exact g'
      · have := hT.left (i := c.1) (j := c.2) (k := s.2) hc (by rw [← g']; exact s1); omega
      · exact (hT.cross (i := c.1) (j := c.2) hc (k := s.1) (l := s.2) s1 g' (by omega) (by omega)).elim
  refine ⟨hu, idx_next hT hc hu (by simp only; omega) fun s hs s1 s2 => ?_⟩
  simp only at s2
  have hs' : s.1 < s.2 := hT.lt hs
  have g : s.1 ≠ c.2 := fun e => hT.mixed (i := c.1) (j := c.2) (k := s.2) hc (by rw [← e]; exact hs)
  refine mem_up.2 ⟨hc, s1, ?_⟩
  rcases Nat.lt_trichotomy s.2 c.2 with g' | g' | g'
  · exact g'
  · have := hT.right (i := s.1) (j := c.1) (k := c.2) (by rw [← g']; exact hs) hc; omega
  · exact (hT.cross (i := c.1) (j := c.2) hc (k := s.1) (l := s.2) hs s1 (by omega) g').elim

/-- The loop ends directly behind `c`. -/
theorem after_close (hT : Nest T) {c : Pair} {q : ℕ} (hc : c ∈ T) (h : (q, c.2 + 1) ∈ T) :
    (up T c).Nonempty ∧ par T c = (q, c.2 + 1) ∧ (sib T c).card = idx T c + 1 := by
  have h0 : c.1 < c.2 := hT.lt hc
  have h1 := hT.lt h
  have hq : q < c.1 := by
    rcases Nat.lt_trichotomy q c.1 with g | g | g
    · exact g
    · have := hT.left (i := q) (j := c.2) (k := c.2 + 1) (by rw [g]; exact hc) h; omega
    · have g' : q ≠ c.2 := fun e => hT.mixed (i := c.1) (j := c.2) (k := c.2 + 1) hc (by rw [e] at h; exact h)
      exact (hT.cross (i := c.1) (j := c.2) hc h g (by omega) (by omega)).elim
  have hm : (q, c.2 + 1) ∈ up T c := mem_up.2 ⟨h, by simp only; omega, by simp only; omega⟩
  refine ⟨⟨_, hm⟩, par_eq hT hm fun s hs => ?_, idx_last (k := c.1) (l := c.2) hT h hc rfl hq⟩
  obtain ⟨s1, s2, s3⟩ := mem_up.1 hs
  simp only
  by_contra g
  rcases Nat.lt_or_ge s.2 (c.2 + 1) with g' | g'
  · omega
  · rcases Nat.lt_or_ge (c.2 + 1) s.2 with g2 | g2
    · exact hT.cross h (k := s.1) (l := s.2) s1 (by omega) (by omega) g2
    · have := hT.right (i := s.1) (j := q) (k := c.2 + 1) (by rw [show c.2 + 1 = s.2 by omega]; exact s1) h; omega

/-- The helix directly before `c`. -/
theorem before_close (hT : Nest T) {c : Pair} {q : ℕ} (hc : c ∈ T) (h1 : 1 ≤ c.1) (h : (q, c.1 - 1) ∈ T) :
    up T (q, c.1 - 1) = up T c ∧ idx T c = idx T (q, c.1 - 1) + 1 := by
  have e : ((((q, c.1 - 1) : Pair).2 + 1, c.2) : Pair) = c := by
    refine Prod.ext ?_ rfl; simp only; omega
  have := after_open (c := (q, c.1 - 1)) (q := c.2) hT h (by rw [e]; exact hc)
  rw [e] at this
  exact this

/-- The loop starts directly before `c`. -/
theorem before_open (hT : Nest T) {c : Pair} {q : ℕ} (hc : c ∈ T) (h1 : 1 ≤ c.1) (h : (c.1 - 1, q) ∈ T) :
    (up T c).Nonempty ∧ par T c = (c.1 - 1, q) ∧ idx T c = 0 := by
  have h0 : c.1 < c.2 := hT.lt hc
  have h2 := hT.lt h
  have hq : c.2 < q := by
    rcases Nat.lt_trichotomy c.2 q with g | g | g
    · exact g
    · have := hT.right (i := c.1) (j := c.1 - 1) (k := q) (by rw [← g]; exact hc) h; omega
    · have g' : q ≠ c.1 := fun e => hT.mixed (i := c.1 - 1) (j := q) (k := c.2) h (by rw [e]; exact hc)
      exact (hT.cross h (k := c.1) (l := c.2) hc (by omega) (by omega) g).elim
  have hm : (c.1 - 1, q) ∈ up T c := mem_up.2 ⟨h, by simp only; omega, hq⟩
  refine ⟨⟨_, hm⟩, par_eq hT hm fun s hs => ?_, idx_first (k := c.1) (l := c.2) hT h hc (by omega) hq⟩
  have := (mem_up.1 hs).2.1
  simp only; omega

/-- Unpaired sites before a helix. -/
theorem bit_before (hT : Nest T) {c : Pair} (hc : c ∈ T) : bit (gaps T c) (idx T c) = false ↔ 1 ≤ c.1 ∧ Paired T (c.1 - 1) := by
  constructor
  · intro h
    by_cases h0 : idx T c = 0
    · rw [h0] at h
      have h1 := mt (bit_zero (T := T) c).2 (by rw [h]; decide)
      simp only [not_or, not_not] at h1
      obtain ⟨h1, h2⟩ := h1
      obtain ⟨m1, m2⟩ := par_spec h1
      obtain ⟨a1, a2, a3⟩ := mem_up.1 m1
      have hcl : c.1 < c.2 := hT.lt hc
      generalize par T c = a at *
      obtain ⟨q, hq | hq⟩ := h2
      · have g1 := hT.lt hq
        have g2 : q < a.2 := by
          rcases Nat.lt_trichotomy q a.2 with g | g | g
          · exact g
          · have := hT.right (i := a.1) (j := a.1 + 1) (k := a.2) a1 (by rw [← g]; exact hq); omega
          · exact (hT.cross (i := a.1) (j := a.2) a1 hq (by omega) (by omega) g).elim
        have g3 : a.1 + 1 = c.1 := by
          by_contra g
          have g4 : up T (a.1 + 1, q) = up T c := by
            ext s
            rw [mem_up]
            simp only
            constructor
            · rintro ⟨s1, s2, s3⟩
              refine mem_up.2 ⟨s1, by omega, ?_⟩
              by_contra g5
              rcases Nat.lt_trichotomy s.1 a.1 with g6 | g6 | g6
              · rcases Nat.lt_trichotomy s.2 a.2 with g7 | g7 | g7
                · exact hT.cross (i := s.1) (j := s.2) s1 (k := a.1) (l := a.2) a1 g6 (by omega) g7
                · omega
                · omega
              · have := hT.left (i := a.1) (j := a.2) (k := s.2) a1 (by rw [← g6]; exact s1); omega
              · omega
            · intro hs
              obtain ⟨s1, s2, s3⟩ := mem_up.1 hs
              have := m2 s hs
              refine ⟨s1, by omega, ?_⟩
              rcases Nat.lt_trichotomy q s.2 with g6 | g6 | g6
              · exact g6
              · have := hT.right (i := s.1) (j := a.1 + 1) (k := q) (by rw [g6]; exact s1) hq; omega
              · exact (hT.cross (i := s.1) (j := s.2) s1 hq (by omega) (by omega) g6).elim
          have := idx_mono (b := (a.1 + 1, q)) (c := c) hq g4 (by simp only; omega)
          omega
        exact ⟨by omega, a.2, Or.inl (by rw [show c.1 - 1 = a.1 by omega]; exact a1)⟩
      · exfalso
        have g1 := hT.lt hq
        rcases Nat.lt_or_ge q a.1 with g | g
        · exact hT.cross hq (k := a.1) (l := a.2) a1 g (by omega) (by omega)
        · have := hT.left (i := a.1) (j := a.2) (k := a.1 + 1) a1 (by rw [show a.1 = q by omega]; rw [show a.1 = q by omega] at hq; exact hq); omega
    · obtain ⟨d, d1, d2, d3⟩ := idx_surj (T := T) (b := c) (k := idx T c - 1) hT (by have := idx_lt c hc; omega)
      have h1 := mt (bit_gaps hT d1).2 (by rw [gaps_congr d2, d3, show idx T c - 1 + 1 = idx T c by omega, h]; decide)
      rw [not_not] at h1
      obtain ⟨q, hq | hq⟩ := h1
      · obtain ⟨g1, g2⟩ := after_open hT d1 hq
        have := idx_inj hT hq hc (g1.symm.trans d2) (by omega)
        rw [← this]
        simp only
        exact ⟨by omega, d.1, Or.inr (by rw [show d.2 + 1 - 1 = d.2 by omega]; exact d1)⟩
      · have := (after_close hT d1 hq).2.2
        rw [sib_congr d2] at this
        have := idx_lt c hc; omega
  · rintro ⟨h1, q, hq | hq⟩
    · obtain ⟨g1, g2, g3⟩ := before_open hT hc h1 hq
      rw [g3, Bool.eq_false_iff]
      intro h
      rcases (bit_zero (T := T) c).1 h with h | h
      · exact h g1
      · refine h ⟨c.2, Or.inl ?_⟩
        rw [g2, show c.1 - 1 + 1 = c.1 by omega]; exact hc
    · obtain ⟨g1, g2⟩ := before_close hT hc h1 hq
      rw [Bool.eq_false_iff]
      intro h
      rw [g2, ← gaps_congr g1] at h
      refine (bit_gaps hT hq).1 h ⟨c.2, Or.inl ?_⟩
      simp only
      rw [show c.1 - 1 + 1 = c.1 by omega]; exact hc

/-- A pair is stacked on its parent exactly if it is not the outermost pair of a helix. -/
theorem head_iff (hT : Nest T) {b : Pair} (hb : b ∈ T) :
    Head T b.1 b.2 ↔ ¬ ((up T b).Nonempty ∧ b = ((par T b).1 + 1, (par T b).2 - 1)) := by
  have hl : b.1 < b.2 := hT.lt hb
  constructor
  · rintro ⟨_, h⟩ ⟨h1, h2⟩
    obtain ⟨a1, a2, a3⟩ := mem_up.1 (par_spec h1).1
    have e1 := congrArg Prod.fst h2
    have e2 := congrArg Prod.snd h2
    simp only at e1 e2
    refine h ⟨by omega, ?_⟩
    rw [show b.1 - 1 = (par T b).1 by omega, show b.2 + 1 = (par T b).2 by omega]; exact a1
  · refine fun h => ⟨hb, fun ⟨h1, h2⟩ => h ?_⟩
    obtain ⟨g1, g2, _⟩ := before_open hT hb h1 h2
    refine ⟨g1, ?_⟩
    rw [g2]
    refine Prod.ext ?_ ?_ <;> simp only <;> omega

end Geometry

/-! ## What the check says -/

section Spec
variable {t : Bool} {cl : Option Cl} {K g : List Bool} {L : List Lab}

theorem chk_spec (h : chk t cl K g L = true) : L.length = K.length ∧ ends cl g L = true ∧
    ∀ j, j < L.length → one t cl K g L j = true ∧ ∀ i, i < j → two t g L i j = true := by
  unfold chk at h
  simp only [Bool.and_eq_true, beq_iff_eq, List.all_eq_true, List.mem_range] at h
  exact ⟨h.1.1, h.1.2, h.2⟩

theorem one_long {j : ℕ} (h : one t cl K g L j = true) (hK : bit K j = true) :
    strong (lab L j).1 = true ∧ (t = true → (lab L j).2 ≠ (lab L j).1.comp) := by
  unfold one at h
  rw [hK] at h
  simp only [ite_true, Bool.and_eq_true, Bool.not_eq_true', Bool.and_eq_false_iff, beq_eq_false_iff_ne] at h
  refine ⟨h.1.1.1, fun ht => ?_⟩
  rcases h.1.1.2 with g | g
  · rw [ht] at g; exact absurd g (by decide)
  · exact g

theorem one_short {j : ℕ} (h : one t cl K g L j = true) (hK : bit K j = false) : strong (lab L j).2 = true ∧
    allowed t ⟨(lab L j).2.comp, (lab L j).1.comp, forb t (lab L j) (lft cl g L j), forb t (lab L j) (rgt cl g L j)⟩ = true := by
  unfold one at h
  rw [hK] at h
  simp only [Bool.false_eq_true, ite_false, Bool.and_eq_true] at h
  exact h.1.1

theorem one_closed {j : ℕ} {s : Cl} (h : one t (some s) K g L j = true) :
    lab L j ≠ (s.a, s.b) ∧ (strong (lab L j).1 = false → (lab L j).2 ≠ s.a) := by
  unfold one at h
  simp only [Bool.and_eq_true, Bool.not_eq_true', beq_eq_false_iff_ne, Bool.or_eq_true] at h
  refine ⟨h.1.2.1, fun g => ?_⟩
  rcases h.1.2.2 with g' | g'
  · rw [g] at g'; exact absurd g' (by decide)
  · exact g'

theorem one_touch {j : ℕ} (h : one t cl K g L j = true) : rgt cl g L j ≠ (lft cl g L j).comp := by
  unfold one at h
  simp only [Bool.and_eq_true, Bool.not_eq_true', beq_eq_false_iff_ne] at h
  exact h.2

theorem two_spec {i j : ℕ} (h : two t g L i j = true) :
    ((t = true ∨ j ≠ i + 1 ∨ bit g j = true) → lab L i ≠ lab L j) ∧
    ((lab L j).1 = .A → (lab L i).1 ≠ (lab L j).2 ∧ ((lab L i).1 = .U → (lab L i).2 ≠ (lab L j).2)) ∧
    ((lab L i).1 = .U → (lab L j).1 ≠ (lab L i).2) ∧
    (bit g (i + 1) = true → (lab L j).1 = .U → (lab L j).2 ≠ (lab L i).1) ∧
    (bit g j = true → (lab L i).1 = .A → (lab L i).2 ≠ (lab L j).1) := by
  unfold two at h
  simp only [Bool.and_eq_true, Bool.or_eq_true, Bool.not_eq_true', Bool.and_eq_false_iff, Bool.or_eq_false_iff, beq_eq_false_iff_ne,
    Bool.not_eq_false', beq_iff_eq] at h
  obtain ⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩ := h
  refine ⟨fun g => ?_, fun g => ?_, fun g => ?_, fun g g' => ?_, fun g g' => ?_⟩
  · rcases h1 with ⟨⟨a, b⟩, c⟩ | h1
    · rcases g with g | g | g
      · rw [g] at a; exact absurd a (by decide)
      · exact absurd b g
      · rw [g] at c; exact absurd c (by decide)
    · exact h1
  · rcases h2 with h2 | ⟨a, b⟩
    · exact absurd g h2
    · exact ⟨a, fun g' => b.resolve_left fun x => x g'⟩
  · exact h3.resolve_left fun x => x g
  · rcases h4 with (a | a) | a
    · rw [g] at a; exact absurd a (by decide)
    · exact absurd g' a
    · exact a
  · rcases h5 with (a | a) | a
    · rw [g] at a; exact absurd a (by decide)
    · exact absurd g' a
    · exact a

end Spec

/-! ## States and letters -/

section Labels
variable {T : Finset Pair} {t : Bool}

theorem sp_head (hT : Nest T) {b : Pair} (h : Head T b.1 b.2) :
    sp T t b = first t (clo T t b) (gaps T b) (labs T t b) (idx T b) := by
  have hb : b ∈ T := h.1
  have h1 := (head_iff hT hb).1 h
  by_cases hne : (up T b).Nonempty
  · have e : clo T t b = some (sp T t (par T b)).cl := by unfold clo; rw [ite_eq_left hne]
    unfold labs
    rw [e]
    unfold sp
    rw [card_up hT hb hne]
    simp only [ps]
    rw [ite_eq_right fun e => h1 ⟨hne, e⟩]
  · have e : clo T t b = none := by unfold clo; rw [ite_eq_right hne]
    unfold labs
    rw [e]
    unfold sp
    rw [Finset.not_nonempty_iff_eq_empty] at hne
    rw [hne]; rfl

theorem sp_stack (hT : Nest T) {i j : ℕ} (ha : (i, j) ∈ T) (hb : (i + 1, j - 1) ∈ T) : sp T t (i + 1, j - 1) = (sp T t (i, j)).next := by
  have h1 := hT.lt hb
  have hm : (i, j) ∈ up T (i + 1, j - 1) := mem_up.2 ⟨ha, by simp, by simp; omega⟩
  have hp : par T (i + 1, j - 1) = (i, j) := by
    refine par_eq hT hm fun c hc => ?_
    have := (mem_up.1 hc).2.1
    simp only at this ⊢; omega
  unfold sp
  rw [card_up hT hb ⟨_, hm⟩, hp]
  simp only [ps, hp, ite_true]

theorem card_stack (hT : Nest T) {i j : ℕ} (ha : (i, j) ∈ T) (hb : (i + 1, j - 1) ∈ T) : (up T (i + 1, j - 1)).card = (up T (i, j)).card + 1 := by
  have h1 := hT.lt hb
  have hm : (i, j) ∈ up T (i + 1, j - 1) := mem_up.2 ⟨ha, by simp, by simp; omega⟩
  have hp : par T (i + 1, j - 1) = (i, j) := by
    refine par_eq hT hm fun c hc => ?_
    have := (mem_up.1 hc).2.1
    simp only at this ⊢; omega
  rw [card_up hT hb ⟨_, hm⟩, hp]

theorem ltr_left (hT : Nest T) {i j : ℕ} (h : (i, j) ∈ T) : ltr T t i = (sp T t (i, j)).cur := by
  classical
  unfold ltr
  have h1 : ∃ q, (i, q) ∈ T := ⟨j, h⟩
  rw [dite_eq_left h1, hT.left h1.choose_spec h]

theorem ltr_right (hT : Nest T) {i j : ℕ} (h : (i, j) ∈ T) : ltr T t j = (ltr T t i).comp := by
  classical
  rw [ltr_left hT h]
  unfold ltr
  have h1 : ¬ ∃ q, (j, q) ∈ T := fun ⟨q, hq⟩ => hT.mixed h hq
  have h2 : ∃ q, (q, j) ∈ T := ⟨i, h⟩
  rw [dite_eq_right h1, dite_eq_left h2, hT.right h2.choose_spec h]

theorem ltr_unpaired {p : ℕ} (h : ¬ Paired T p) : ltr T t p = .A := by
  classical
  unfold ltr
  rw [dite_eq_right fun ⟨q, hq⟩ => h ⟨q, Or.inl hq⟩, dite_eq_right fun ⟨q, hq⟩ => h ⟨q, Or.inr hq⟩]

/-- The outermost pair of a helix is stacked inside. -/
theorem Head.inner (cT : Canon T) {i j : ℕ} (h : Head T i j) : (i + 1, j - 1) ∈ T := (cT i j h.1).resolve_right h.2

/-- The label of a helix. -/
theorem ltr_label (hT : Nest T) (cT : Canon T) {i j : ℕ} (h : Head T i j) :
    (ltr T t i, ltr T t (i + 1)) = lab (labs T t (i, j)) (idx T (i, j)) := by
  have h1 := h.inner cT
  rw [ltr_left hT h.1, ltr_left hT h1, sp_stack hT h.1 h1, sp_head (b := (i, j)) hT h]
  rfl

/-- A pair that closes a loop with other helices. -/
def Opens (T : Finset Pair) (a : Pair) : Prop := (a.1 + 1, a.2 - 1) ∉ T ∧ ∃ s ∈ T, a.1 < s.1 ∧ s.2 < a.2

theorem Opens.out (cT : Canon T) {a : Pair} (ha : a ∈ T) (h : Opens T a) : 1 ≤ a.1 ∧ (a.1 - 1, a.2 + 1) ∈ T :=
  (cT a.1 a.2 ha).resolve_left h.1

theorem par_opens (hT : Nest T) {c : Pair} (h : Head T c.1 c.2) (hne : (up T c).Nonempty) : par T c ∈ T ∧ Opens T (par T c) := by
  have hc : c ∈ T := h.1
  have h1 := (head_iff hT hc).1 h
  obtain ⟨m1, m2⟩ := par_spec hne
  obtain ⟨a1, a2, a3⟩ := mem_up.1 m1
  refine ⟨a1, fun g => ?_, c, hc, a2, a3⟩
  have hl : c.1 < c.2 := hT.lt hc
  by_cases e : ((par T c).1 + 1, (par T c).2 - 1) ∈ up T c
  · have := m2 _ e; simp only at this; omega
  · refine h1 ⟨hne, ?_⟩
    have g1 : ¬ ((par T c).1 + 1 < c.1 ∧ c.2 < (par T c).2 - 1) := fun g' => e (mem_up.2 ⟨g, g'⟩)
    rcases Nat.lt_or_ge ((par T c).1 + 1) c.1 with g2 | g2
    · exfalso
      have := hT.right (i := c.1) (j := (par T c).1 + 1) (k := c.2) hc (by rw [show c.2 = (par T c).2 - 1 by omega]; exact g); omega
    · have e1 : c.1 = (par T c).1 + 1 := by omega
      exact Prod.ext e1 (hT.left (i := c.1) hc (by rw [e1]; exact g))

/-- The closing helix and the letters of its two inner pairs. -/
theorem clo_spec (hT : Nest T) (cT : Canon T) {c : Pair} (h : Head T c.1 c.2) (hne : (up T c).Nonempty) :
    clo T t c = some (sp T t (par T c)).cl ∧ (sp T t (par T c)).cl.a = (ltr T t (par T c).1).comp ∧
      (sp T t (par T c)).cl.b = (ltr T t ((par T c).1 - 1)).comp := by
  obtain ⟨p1, p2⟩ := par_opens hT h hne
  obtain ⟨o1, o2⟩ := p2.out cT p1
  refine ⟨by unfold clo; rw [ite_eq_left hne], ?_, ?_⟩
  · have : ltr T t (par T c).1 = (sp T t (par T c)).cur := ltr_left (j := (par T c).2) hT p1
    rw [this]; rfl
  · have e : (((par T c).1 - 1 + 1, (par T c).2 + 1 - 1) : Pair) = par T c := by
      refine Prod.ext ?_ ?_ <;> simp only <;> omega
    have := sp_stack (t := t) hT o2 (by rw [e]; exact p1)
    rw [e] at this
    have g : ltr T t ((par T c).1 - 1) = (sp T t ((par T c).1 - 1, (par T c).2 + 1)).cur := ltr_left hT o2
    rw [g, this]; rfl

/-! ## Every loop satisfies the conditions -/

/-- The state of the third pair of a helix and of all pairs inside it. -/
def Tail (t : Bool) (s : PS) : Prop :=
  strong s.cur = true ∧ s.nxt = s.cur ∧ s.rst = s.cur ∧ s.e5 = none ∧ s.e3 = none ∧ (t = true → s.prv ≠ s.cur.comp)

theorem Tail.next {s : PS} (h : Tail t s) : Tail t s.next := by
  obtain ⟨h1, h2, h3, h4, h5, _⟩ := h
  refine ⟨by rw [PS.next, h2]; exact h1, by rw [PS.next, h2, h3], by rw [PS.next, h2, h3], h4, h5, fun _ => ?_⟩
  rw [PS.next, h2]; exact (Nucleotide.comp_ne_self _).symm

theorem Tail.allowed {s : PS} (h : Tail t s) : allowed t s.cl = true := by
  obtain ⟨h1, _, _, h4, h5, h6⟩ := h
  unfold Canonical.allowed PS.cl
  rw [h4, h5]
  simp only [strong_comp, h1, Bool.true_and, Nucleotide.comp_comp]
  by_cases g : t = true
  · have := h6 g
    have e : (s.prv.comp == s.cur) = false := by
      rw [beq_eq_false_iff_ne]; intro e; exact this (by rw [← e, Nucleotide.comp_comp])
    rw [e, Bool.and_false]; rfl
  · rw [Bool.not_eq_true] at g
    rw [g]; rfl

/-- The third pair of a long helix. -/
theorem tail_first {cl : Option Cl} {K g : List Bool} {L : List Lab} {k : ℕ} (h : one t cl K g L k = true) (hK : bit K k = true) :
    Tail t (first t cl g L k).next.next := by
  obtain ⟨h1, h2⟩ := one_long h hK
  have hf : ∀ x, forb t (lab L k) x = none := by
    intro x
    unfold forb
    by_cases g : t = true
    · have : ((lab L k).2 == (lab L k).1.comp) = false := by rw [beq_eq_false_iff_ne]; exact h2 g
      rw [this, Bool.and_false]; rfl
    · rw [Bool.not_eq_true] at g; rw [g]; rfl
  unfold first PS.next
  simp only
  by_cases hs : strong (lab L k).2 = true
  · simp only [hs, ite_true]
    exact ⟨hs, rfl, rfl, hf _, hf _, fun _ => (Nucleotide.comp_ne_self _).symm⟩
  · simp only [hs]
    refine ⟨h1, rfl, rfl, hf _, hf _, fun _ e => hs ?_⟩
    simp only at e
    rw [e, strong_comp]; exact h1

/-- The loop of a helix fits the rule. -/
theorem fits_of (hT : Nest T) (hf : LoopsFit T t) {b : Pair} (h : Head T b.1 b.2)
    (ha : (up T b).Nonempty → allowed t (sp T t (par T b)).cl = true) : fits t (clo T t b) (kinds T b) (gaps T b) = true := by
  classical
  have hb : b ∈ T := h.1
  have hi := idx_lt b hb
  obtain ⟨f1, f2⟩ := hf b.1 b.2 h
  have f1 : (sib T b).card ≤ (if (up T b).Nonempty then (if t then 3 else 4) else (if t then 4 else 5)) := f1
  have f2 : t = false → (sib T b).card = (if (up T b).Nonempty then 4 else 5) → spread (kinds T b) (gaps T b) = false := f2
  unfold fits
  rw [kinds_length, gaps_length]
  simp only [Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq]
  refine ⟨⟨by omega, trivial⟩, ?_⟩
  by_cases hne : (up T b).Nonempty
  · rw [ite_eq_left hne] at f1 f2
    have e : clo T t b = some (sp T t (par T b)).cl := by unfold clo; rw [ite_eq_left hne]
    rw [e]
    simp only [Bool.and_eq_true, decide_eq_true_eq, Bool.not_eq_true', Bool.or_eq_true, Bool.and_eq_false_iff, beq_eq_false_iff_ne]
    refine ⟨⟨⟨ha hne, ?_⟩, f1⟩, ?_⟩
    · by_cases h1 : (sib T b).card = 1
      · by_contra h2
        have i0 : idx T b = 0 := by omega
        obtain ⟨b1, b2⟩ : bit (gaps T b) 0 = false ∧ bit (gaps T b) 1 = false := by
          revert h2
          rcases bit (gaps T b) 0 <;> rcases bit (gaps T b) 1 <;> simp
        rw [← i0] at b1
        obtain ⟨c1, q, hq⟩ := (bit_before hT hb).1 b1
        have c2 : Paired T (b.2 + 1) := by
          by_contra g
          have := (bit_gaps hT hb).2 g
          rw [i0, b2] at this; exact absurd this (by decide)
        obtain ⟨r, hr⟩ := c2
        rcases hq with hq | hq
        · rcases hr with hr | hr
          · obtain ⟨g1, g2⟩ := after_open hT hb hr
            have := idx_lt _ hr
            rw [← sib_congr g1] at this; omega
          · have g1 := (before_open hT hb c1 hq).2.1
            have g2 := (after_close hT hb hr).2.1
            refine h.2 ⟨c1, ?_⟩
            rw [g1] at g2
            have g3 : q = b.2 + 1 := congrArg Prod.snd g2
            rw [← g3]; exact hq
        · have := (before_close hT hb c1 hq).2; omega
      · simp [h1]
    · by_cases ht : t = true
      · exact Or.inl ht
      · right
        rw [Bool.not_eq_true] at ht
        by_cases g : (sib T b).card = 4
        · exact Or.inr (f2 ht g)
        · exact Or.inl g
  · rw [ite_eq_right hne] at f1 f2
    have e : clo T t b = none := by unfold clo; rw [ite_eq_right hne]
    rw [e]
    simp only [Bool.and_eq_true, decide_eq_true_eq, Bool.not_eq_true', Bool.or_eq_true, Bool.and_eq_false_iff, beq_eq_false_iff_ne]
    refine ⟨⟨⟨(bit_zero b).2 (Or.inl hne), ?_⟩, f1⟩, ?_⟩
    · obtain ⟨c, c1, c2, c3⟩ := idx_surj (T := T) (b := b) (k := (sib T b).card - 1) hT (by omega)
      have : ¬ Paired T (c.2 + 1) := by
        rintro ⟨q, hq | hq⟩
        · obtain ⟨g1, g2⟩ := after_open hT c1 hq
          have := idx_lt _ hq
          rw [← sib_congr g1, sib_congr c2] at this; omega
        · exact hne (c2 ▸ (after_close hT c1 hq).1)
      have := (bit_gaps hT c1).2 this
      rw [gaps_congr c2, c3, show (sib T b).card - 1 + 1 = (sib T b).card by omega] at this
      exact this
    · by_cases ht : t = true
      · exact Or.inl ht
      · right
        rw [Bool.not_eq_true] at ht
        by_cases g : (sib T b).card = 5
        · exact Or.inr (f2 ht g)
        · exact Or.inl g

/-- **All loops are labelled without conflict.** -/
theorem loops_ok (hT : Nest T) (cT : Canon T) (hf : LoopsFit T t) : ∀ n, ∀ b ∈ T, (up T b).card = n →
    (Head T b.1 b.2 → chk t (clo T t b) (kinds T b) (gaps T b) (labs T t b) = true) ∧
    ((2 ≤ b.1 ∧ (b.1 - 1, b.2 + 1) ∈ T ∧ (b.1 - 2, b.2 + 2) ∈ T) → Tail t (sp T t b)) ∧
    (Opens T b → allowed t (sp T t b).cl = true) := by
  intro n
  induction n using Nat.strong_induction_on with
  | _ n ih =>
    intro b hb hn
    have out : 1 ≤ b.1 → (b.1 - 1, b.2 + 1) ∈ T → sp T t b = (sp T t (b.1 - 1, b.2 + 1)).next ∧ (up T (b.1 - 1, b.2 + 1)).card < n := by
      intro h1 h2
      have e : ((b.1 - 1 + 1, b.2 + 1 - 1) : Pair) = b := by refine Prod.ext ?_ ?_ <;> simp only <;> omega
      have g1 := sp_stack (t := t) hT h2 (by rw [e]; exact hb)
      have g2 := card_stack hT h2 (by rw [e]; exact hb)
      rw [e] at g1 g2
      exact ⟨g1, by omega⟩
    have A : Head T b.1 b.2 → chk t (clo T t b) (kinds T b) (gaps T b) (labs T t b) = true := by
      intro h
      refine selectLab_ok (fits_of hT hf h fun hne => ?_)
      obtain ⟨p1, p2⟩ := par_opens hT h hne
      exact (ih _ (by rw [← hn, card_up hT hb hne]; omega) _ p1 rfl).2.2 p2
    have B : (2 ≤ b.1 ∧ (b.1 - 1, b.2 + 1) ∈ T ∧ (b.1 - 2, b.2 + 2) ∈ T) → Tail t (sp T t b) := by
      rintro ⟨h1, h2, h3⟩
      obtain ⟨g1, g2⟩ := out (by omega) h2
      have e : ((b.1 - 2 + 1, b.2 + 2 - 1) : Pair) = (b.1 - 1, b.2 + 1) := by refine Prod.ext ?_ ?_ <;> simp only <;> omega
      have g3 := sp_stack (t := t) hT h3 (by rw [e]; exact h2)
      have g4 := card_stack hT h3 (by rw [e]; exact h2)
      rw [e] at g3 g4
      by_cases hh : Head T (b.1 - 2) (b.2 + 2)
      · have k1 := (ih _ (by omega) _ h3 rfl).1 hh
        obtain ⟨l1, _, l3⟩ := chk_spec k1
        have k2 := (l3 (idx T (b.1 - 2, b.2 + 2)) (by rw [l1, kinds_length]; exact idx_lt _ h3)).1
        rw [g1, g3, sp_head (b := (b.1 - 2, b.2 + 2)) hT hh]
        refine tail_first k2 ((bit_kinds hT h3).2 (Or.inl ?_))
        simp only
        rw [show b.1 - 2 + 2 = b.1 by omega, show b.2 + 2 - 2 = b.2 by omega]; exact hb
      · have k1 : 1 ≤ b.1 - 2 ∧ (b.1 - 2 - 1, b.2 + 2 + 1) ∈ T := by
          by_contra g; exact hh ⟨h3, g⟩
        rw [g1]
        refine ((ih _ g2 _ h2 rfl).2.1 ⟨by simp only; omega, ?_, ?_⟩).next
        · simp only; rw [show b.1 - 1 - 1 = b.1 - 2 by omega]; exact h3
        · simp only; rw [show b.1 - 1 - 2 = b.1 - 2 - 1 by omega]; exact k1.2
    refine ⟨A, B, fun h => ?_⟩
    obtain ⟨h1, h2⟩ := h.out cT hb
    obtain ⟨g1, g2⟩ := out h1 h2
    by_cases hh : Head T (b.1 - 1) (b.2 + 1)
    · have k1 := (ih _ g2 _ h2 rfl).1 hh
      obtain ⟨l1, _, l3⟩ := chk_spec k1
      have k2 := (l3 (idx T (b.1 - 1, b.2 + 1)) (by rw [l1, kinds_length]; exact idx_lt _ h2)).1
      have k3 : bit (kinds T (b.1 - 1, b.2 + 1)) (idx T (b.1 - 1, b.2 + 1)) = false := by
        rw [Bool.eq_false_iff]
        intro g
        rcases (bit_kinds hT h2).1 g with g | g
        · refine h.1 ?_
          simp only at g
          rw [show b.1 - 1 + 2 = b.1 + 1 by omega, show b.2 + 1 - 2 = b.2 - 1 by omega] at g; exact g
        · refine g ?_
          obtain ⟨s, s1, s2, s3⟩ := h.2
          exact ⟨s, s1, by simp only; omega, by simp only; omega⟩
      rw [g1, sp_head (b := (b.1 - 1, b.2 + 1)) hT hh]
      exact (one_short k2 k3).2
    · have k1 : 1 ≤ b.1 - 1 ∧ (b.1 - 1 - 1, b.2 + 1 + 1) ∈ T := by
        by_contra g; exact hh ⟨h2, g⟩
      exact (B ⟨by omega, h2, k1.2⟩).allowed

/-! ## The sites next to a helix -/

theorem sib_head (hT : Nest T) {c d : Pair} (h : Head T c.1 c.2) (hd : d ∈ T) (hu : up T d = up T c) : Head T d.1 d.2 := by
  rw [head_iff hT hd]
  rintro ⟨h1, h2⟩
  obtain ⟨_, g1, _⟩ := par_opens hT h (hu ▸ h1)
  rw [par_congr' hu] at h2
  exact g1 (h2 ▸ hd)

theorem ltr_lab (hT : Nest T) (cT : Canon T) {c d : Pair} (h : Head T c.1 c.2) (hd : d ∈ T) (hu : up T d = up T c) :
    ltr T t d.1 = (lab (labs T t c) (idx T d)).1 ∧ ltr T t (d.1 + 1) = (lab (labs T t c) (idx T d)).2 := by
  have g : (ltr T t d.1, ltr T t (d.1 + 1)) = lab (labs T t d) (idx T d) := ltr_label (i := d.1) (j := d.2) hT cT (sib_head hT h hd hu)
  rw [labs_congr hu] at g
  exact ⟨congrArg Prod.fst g, congrArg Prod.snd g⟩

/-- The second letters of a helix on both strands. -/
theorem ltr_in (hT : Nest T) (cT : Canon T) {i j : ℕ} (h : Head T i j) : ltr T t (j - 1) = (ltr T t (i + 1)).comp := ltr_right hT (h.inner cT)

theorem rgt_eq (hT : Nest T) (cT : Canon T) {c : Pair} (h : Head T c.1 c.2) (hl : (labs T t c).length = (sib T c).card) :
    ltr T t (c.2 + 1) = rgt (clo T t c) (gaps T c) (labs T t c) (idx T c) := by
  have hc : c ∈ T := h.1
  unfold rgt
  by_cases hp : Paired T (c.2 + 1)
  · have hb : bit (gaps T c) (idx T c + 1) = false := by
      rw [Bool.eq_false_iff]; intro g; exact (bit_gaps hT hc).1 g hp
    rw [hb]
    simp only [Bool.false_eq_true, ite_false]
    obtain ⟨q, hq | hq⟩ := hp
    · obtain ⟨g1, g2⟩ := after_open hT hc hq
      have g3 := idx_lt _ hq
      rw [← sib_congr g1] at g3
      rw [ite_eq_left (by rw [hl, ← g2]; exact g3), ← g2]
      exact (ltr_lab (d := (c.2 + 1, q)) hT cT h hq g1.symm).1
    · obtain ⟨g1, g2, g3⟩ := after_close hT hc hq
      rw [ite_eq_right (by omega)]
      obtain ⟨k1, k2, _⟩ := clo_spec (t := t) hT cT h g1
      rw [k1]
      simp only
      rw [k2, g2, ltr_right hT hq]
  · rw [(bit_gaps hT hc).2 hp, ltr_unpaired hp]; rfl

theorem lft_succ (cl : Option Cl) (g : List Bool) (L : List Lab) (k : ℕ) :
    lft cl g L (k + 1) = if bit g (k + 1) then .A else (lab L k).1.comp := rfl

theorem lft_eq (hT : Nest T) (cT : Canon T) {c : Pair} (h : Head T c.1 c.2) (h1 : 1 ≤ c.1) :
    ltr T t (c.1 - 1) = lft (clo T t c) (gaps T c) (labs T t c) (idx T c) := by
  have hc : c ∈ T := h.1
  by_cases hp : Paired T (c.1 - 1)
  · have hb := (bit_before hT hc).2 ⟨h1, hp⟩
    obtain ⟨q, hq | hq⟩ := hp
    · obtain ⟨g1, g2, g3⟩ := before_open hT hc h1 hq
      obtain ⟨k1, k2, _⟩ := clo_spec (t := t) hT cT h g1
      rw [g3] at hb ⊢
      unfold lft
      rw [hb, k1]
      simp only [Bool.false_eq_true, ite_false]
      rw [k2, g2, Nucleotide.comp_comp]
    · obtain ⟨g1, g2⟩ := before_close hT hc h1 hq
      rw [g2] at hb ⊢
      rw [lft_succ, hb]
      simp only [Bool.false_eq_true, ite_false]
      rw [ltr_right hT hq, ← (ltr_lab (d := (q, c.1 - 1)) hT cT h hq g1).1]
  · have hb : bit (gaps T c) (idx T c) = true := by
      rw [← Bool.not_eq_false]; intro g; exact hp ((bit_before hT hc).1 g).2
    rw [ltr_unpaired hp]
    generalize idx T c = k at *
    cases k with
    | zero => unfold lft; rw [hb]; rfl
    | succ k => rw [lft_succ, hb]; rfl

/-- The first site of a closed loop. -/
theorem first_site (hT : Nest T) (cT : Canon T) {c : Pair} (h : Head T c.1 c.2) (hne : (up T c).Nonempty) :
    ltr T t ((par T c).1 + 1) = if bit (gaps T c) 0 then .A else (lab (labs T t c) 0).1 := by
  have hc : c ∈ T := h.1
  have hcl : c.1 < c.2 := hT.lt hc
  obtain ⟨a1, a2, a3⟩ := mem_up.1 (par_spec hne).1
  by_cases hp : Paired T ((par T c).1 + 1)
  · have hb : bit (gaps T c) 0 = false := by
      rw [Bool.eq_false_iff]; intro g
      rcases (bit_zero c).1 g with g | g
      · exact g hne
      · exact g hp
    rw [hb]
    simp only [Bool.false_eq_true, ite_false]
    obtain ⟨q, hq | hq⟩ := hp
    · have e : (((par T c).1 + 1 - 1, (par T c).2) : Pair) = par T c := Prod.ext (by simp only; omega) rfl
      obtain ⟨g1, g2, g3⟩ := before_open (c := ((par T c).1 + 1, q)) (q := (par T c).2) hT hq (by simp only; omega) (by simp only; rw [e]; exact a1)
      simp only at g2
      rw [e] at g2
      have hu : up T ((par T c).1 + 1, q) = up T c := by rw [up_eq hT hq g1, up_eq hT hc hne, g2]
      have := (ltr_lab (t := t) (d := ((par T c).1 + 1, q)) hT cT h hq hu).1
      rw [g3] at this; exact this
    · exfalso
      have g1 := hT.lt hq
      rcases Nat.lt_or_ge q (par T c).1 with g | g
      · exact hT.cross hq (k := (par T c).1) (l := (par T c).2) a1 g (by omega) (by omega)
      · have g2 : q = (par T c).1 := by omega
        have := hT.left (i := q) (j := (par T c).1 + 1) (k := (par T c).2) hq (by rw [g2]; exact a1); omega
  · rw [(bit_zero c).2 (Or.inr hp), ltr_unpaired hp]; rfl

/-- The last site of a closed loop. -/
theorem last_site (hT : Nest T) (cT : Canon T) {c : Pair} (h : Head T c.1 c.2) (hne : (up T c).Nonempty) (hl : (labs T t c).length = (sib T c).card) :
    ltr T t ((par T c).2 - 1) = if bit (gaps T c) (labs T t c).length then .A else (lab (labs T t c) ((labs T t c).length - 1)).1.comp := by
  have hc : c ∈ T := h.1
  have hcl : c.1 < c.2 := hT.lt hc
  have hi := idx_lt c hc
  obtain ⟨a1, a2, a3⟩ := mem_up.1 (par_spec hne).1
  rw [hl]
  obtain ⟨l, l1, l2, l3⟩ := idx_surj (T := T) (b := c) (k := (sib T c).card - 1) hT (by omega)
  have l4 : idx T l + 1 = (sib T c).card := by omega
  have hb := bit_gaps hT l1
  rw [gaps_congr l2, l4] at hb
  by_cases hp : Paired T (l.2 + 1)
  · have hb' : bit (gaps T c) (sib T c).card = false := by rw [Bool.eq_false_iff]; intro g; exact hb.1 g hp
    rw [hb']
    simp only [Bool.false_eq_true, ite_false]
    obtain ⟨q, hq | hq⟩ := hp
    · exfalso
      obtain ⟨g1, g2⟩ := after_open hT l1 hq
      have := idx_lt _ hq
      rw [← sib_congr g1, sib_congr l2] at this; omega
    · have g2 := (after_close hT l1 hq).2.1
      rw [par_congr' l2] at g2
      rw [g2]
      simp only
      rw [show l.2 + 1 - 1 = l.2 by omega, ← l3, ← (ltr_lab (t := t) hT cT h l1 l2).1]
      exact ltr_right (i := l.1) (j := l.2) hT l1
  · rw [hb.2 hp]
    simp only [ite_true]
    refine ltr_unpaired ?_
    rintro ⟨q, hq | hq⟩
    · have g1 := hT.lt hq
      rcases Nat.lt_or_ge (par T c).2 q with g | g
      · exact hT.cross (i := (par T c).1) (j := (par T c).2) a1 hq (by omega) (by omega) g
      · have g2 : q = (par T c).2 := by omega
        have := hT.right (i := (par T c).2 - 1) (j := (par T c).1) (k := q) hq (by rw [g2]; exact a1); omega
    · have e : (((par T c).1, (par T c).2 - 1 + 1) : Pair) = par T c := Prod.ext rfl (by simp only; omega)
      obtain ⟨g1, g2, g3⟩ := after_close (c := (q, (par T c).2 - 1)) (q := (par T c).1) hT hq (by simp only; rw [e]; exact a1)
      simp only at g2
      rw [e] at g2
      have hu : up T (q, (par T c).2 - 1) = up T c := by rw [up_eq hT hq g1, up_eq hT hc hne, g2]
      rw [sib_congr hu] at g3
      have g4 := idx_inj hT l1 hq (l2.trans hu.symm) (by omega)
      refine hp ⟨(par T c).1, Or.inr ?_⟩
      rw [g4]
      simp only
      rw [e]; exact a1

/-- A pair that closes a loop has an inner helix. -/
theorem open_child (hT : Nest T) {a : Pair} (ha : a ∈ T) (h : Opens T a) : ∃ c, Head T c.1 c.2 ∧ (up T c).Nonempty ∧ par T c = a := by
  obtain ⟨h1, s, s1, s2, s3⟩ := h
  have hne : (T.filter fun c => a.1 < c.1 ∧ c.2 < a.2).Nonempty := ⟨s, mem_filter.2 ⟨s1, s2, s3⟩⟩
  obtain ⟨c, c1, c2⟩ := Finset.exists_min_image _ (fun c : Pair => c.1) hne
  obtain ⟨c3, c4, c5⟩ := mem_filter.1 c1
  have hcl : c.1 < c.2 := hT.lt c3
  have hm : a ∈ up T c := mem_up.2 ⟨ha, c4, c5⟩
  have hp : par T c = a := by
    refine par_eq hT hm fun e he => ?_
    obtain ⟨e1, e2, e3⟩ := mem_up.1 he
    by_contra g
    have g1 : e.2 < a.2 := by
      rcases Nat.lt_trichotomy e.2 a.2 with g' | g' | g'
      · exact g'
      · have := hT.right (i := e.1) (j := a.1) (k := a.2) (by rw [← g']; exact e1) ha; omega
      · exact (hT.cross (i := a.1) (j := a.2) ha (k := e.1) (l := e.2) e1 (by omega) (by omega) g').elim
    have := c2 e (mem_filter.2 ⟨e1, by omega, g1⟩)
    omega
  refine ⟨c, (head_iff hT c3).2 fun ⟨_, g⟩ => h1 ?_, ⟨a, hm⟩, hp⟩
  rw [hp] at g; rw [← g]; exact c3

end Labels
end Canonical
end Tier1
