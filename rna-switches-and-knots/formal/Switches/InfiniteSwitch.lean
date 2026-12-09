/-
A two-state family of all sizes in the Full Turner 2004 model: the word `A Gᵖ A⁸ Cᵖ A⁸ Gᵖ A` with the two hairpins that pair the C's with the left G's or
with the right G's.

* `switch_family`: for every `p ≥ 3` the two hairpins have exactly the same energy `620 - 330 p`, and every third structure costs at least 290 dcal/mol more
  (2.9 kcal/mol); the value 290 is exact for all sizes.
* `switch_family_barrier`: for every `p ≥ 3` all paths of single-pair steps between the two hairpins climb at least 580 dcal/mol, in both directions.
Author: Pomirleanu Vlad-Andrei
-/
import Switches.Sound
import Switches.Strip
import FullTurner.InfiniteFamily
namespace Switches
open Turner (Base SS site legalGU dots stem size_dots tops_dots size_stem)
open FullTurner

/-- `A Gᵖ A⁸ Cᵖ A⁸ Gᵖ A` -/
def swWord (p : Nat) : List Base :=
  List.replicate 1 .A ++ (List.replicate p .G ++ (List.replicate 8 .A ++ (List.replicate p .C ++ (List.replicate 8 .A ++ (List.replicate p .G ++
    (List.replicate 1 .A ++ []))))))

/-- The C's pair with the left G's. -/
def swLeft (p : Nat) : SS := .dot ((stem p (dots 8)).append (dots (p + 9)))

/-- The C's pair with the right G's. -/
def swRight (p : Nat) : SS := (dots (p + 9)).append ((stem p (dots 8)).append (dots 1))

theorem length_sw (p : Nat) : (swWord p).length = 3 * p + 18 := by simp [swWord]; omega

theorem size_left (p : Nat) : (swLeft p).size = 3 * p + 18 := by simp [swLeft, SS.size]; omega
theorem size_right (p : Nat) : (swRight p).size = 3 * p + 18 := by simp [swRight]; omega

theorem site_sw (p i : Nat) : site (swWord p) i = if i < 1 then .A else if i < p + 1 then .G else if i < p + 9 then .A else if i < 2 * p + 9 then .C
    else if i < 2 * p + 17 then .A else if i < 3 * p + 17 then .G else .A := by
  unfold swWord
  simp only [site_rep]
  split_ifs <;> first | rfl | omega

section
variable {p : Nat}

theorem sw_G {i : Nat} (h1 : 1 ≤ i) (h2 : i ≤ p) : site (swWord p) i = .G := by rw [site_sw]; split_ifs <;> first | rfl | omega
theorem sw_A {i : Nat} (h1 : p + 1 ≤ i) (h2 : i ≤ p + 8) : site (swWord p) i = .A := by rw [site_sw]; split_ifs <;> first | rfl | omega
theorem sw_C {i : Nat} (h1 : p + 9 ≤ i) (h2 : i ≤ 2 * p + 8) : site (swWord p) i = .C := by rw [site_sw]; split_ifs <;> first | rfl | omega
theorem sw_A' {i : Nat} (h1 : 2 * p + 9 ≤ i) (h2 : i ≤ 2 * p + 16) : site (swWord p) i = .A := by rw [site_sw]; split_ifs <;> first | rfl | omega
theorem sw_G' {i : Nat} (h1 : 2 * p + 17 ≤ i) (h2 : i ≤ 3 * p + 16) : site (swWord p) i = .G := by rw [site_sw]; split_ifs <;> first | rfl | omega
theorem sw_first : site (swWord p) 0 = .A := by rw [site_sw]; rfl
theorem sw_last : site (swWord p) (3 * p + 17) = .A := by rw [site_sw]; split_ifs <;> first | rfl | omega

/-- A left pair joins a left G and a C, a right pair joins a C and a right G.  There are no other pairs. -/
theorem pair_sw {i j : Nat} : (full (swWord p)).pair i j = true ↔
    (1 ≤ i ∧ i ≤ p ∧ p + 9 ≤ j ∧ j ≤ 2 * p + 8) ∨ (p + 9 ≤ i ∧ i ≤ 2 * p + 8 ∧ 2 * p + 17 ≤ j ∧ j ≤ 3 * p + 16) := by
  have h0 : (full (swWord p)).pair i j = true ↔ i + 4 ≤ j ∧ legalGU (site (swWord p) i) (site (swWord p) j) = true := by simp [loopsOf]
  rw [h0]
  constructor
  · rintro ⟨h1, h2⟩
    rw [site_sw p i, site_sw p j] at h2
    split_ifs at h2 <;> first | omega | (simp only [legalGU, Bool.false_eq_true] at h2)
  · rintro (⟨h1, h2, h3, h4⟩ | ⟨h1, h2, h3, h4⟩)
    · exact ⟨by omega, by rw [sw_G h1 h2, sw_C h3 h4]; rfl⟩
    · exact ⟨by omega, by rw [sw_C h1 h2, sw_G' h3 h4]; rfl⟩

/-! ## Loop energies -/

/-- Interior loops between two right pairs. -/
def famJ (s t : Nat) : Int := interiorT s t 0 1 .C .G .G .C

theorem famJ_stack : famJ 0 0 = -330 := by decide +kernel

/-- Every loop between two right pairs that is not a stack costs at least 50. -/
theorem famJ_ge {s t : Nat} (h : ¬ (s = 0 ∧ t = 0)) : 50 ≤ famJ s t := by
  unfold famJ interiorT
  split
  · omega
  · decide +kernel
  · decide +kernel
  · rename_i b
    have := bulge_ge (l := b + 2) (by omega)
    have := terminal_nonneg 1; have := terminal_nonneg 0; omega
  · rename_i a
    have := bulge_ge (l := a + 2) (by omega)
    have := terminal_nonneg 1; have := terminal_nonneg 0; omega
  · decide +kernel
  · decide +kernel
  · decide +kernel
  · rename_i b; exact Int.le_trans (by decide) (mixed_ge (by omega) (by decide +kernel))
  · rename_i a; exact Int.le_trans (by decide) (mixed_ge (by omega) (by decide +kernel))
  · decide +kernel
  · decide +kernel
  · decide +kernel
  · have hs : 2 ≤ s + t := by
      rcases s with _ | _ | s <;> rcases t with _ | _ | t <;> first | omega | simp_all
    exact Int.le_trans (by decide) (mixed_ge hs (by decide +kernel))

theorem interior_left {i j k l : Nat} (h1 : 1 ≤ i) (h2 : i < k) (h3 : k ≤ p) (h4 : p + 9 ≤ l) (h5 : l < j) (h6 : j ≤ 2 * p + 8) :
    (full (swWord p)).interior i j k l = famI (k - (i + 1)) (j - (l + 1)) := by
  change interiorE (site (swWord p)) i j k l = _
  unfold interiorE famI
  rw [sw_G h1 (by omega), sw_C (by omega) h6, sw_G (by omega) h3, sw_C h4 (by omega), sw_G (show 1 ≤ i + 1 by omega) (by omega),
    sw_C (show p + 9 ≤ j - 1 by omega) (by omega), sw_C (show p + 9 ≤ l + 1 by omega) (by omega), sw_G (show 1 ≤ k - 1 by omega) (by omega)]
  rfl

theorem interior_right {i j k l : Nat} (h1 : p + 9 ≤ i) (h2 : i < k) (h3 : k ≤ 2 * p + 8) (h4 : 2 * p + 17 ≤ l) (h5 : l < j) (h6 : j ≤ 3 * p + 16) :
    (full (swWord p)).interior i j k l = famJ (k - (i + 1)) (j - (l + 1)) := by
  change interiorE (site (swWord p)) i j k l = _
  unfold interiorE famJ
  rw [sw_C h1 (by omega), sw_G' (by omega) h6, sw_C (by omega) h3, sw_G' h4 (by omega), sw_C (show p + 9 ≤ i + 1 by omega) (by omega),
    sw_G' (show 2 * p + 17 ≤ j - 1 by omega) (by omega), sw_G' (show 2 * p + 17 ≤ l + 1 by omega) (by omega),
    sw_C (show p + 9 ≤ k - 1 by omega) (by omega)]
  rfl

private theorem h9 {l : Nat} (hl : 9 ≤ l) : 640 ≤ initiation Params.hairpin l := le_initiation (lo := 9) (by decide +kernel) (by decide) hl
private theorem h10 {l : Nat} (hl : 10 ≤ l) : 650 ≤ initiation Params.hairpin l := le_initiation (lo := 10) (by decide +kernel) (by decide) hl

private theorem hairpin_long {w : List Base} {i j : Nat} (h : i + 8 ≤ j) : (full w).hairpin i j =
    initiation Params.hairpin (j - (i + 1)) + mismatch Params.mismatchH (ptype (site w i) (site w j)) (site w (i + 1)) (site w (j - 1)) := by
  change hairpinE (site w) i j = _
  unfold hairpinE special
  rw [ite_eq_right (by omega)]
  simp only [ite_eq_right (show ¬ j = i + 4 by omega)]

/-- The left hairpins form a strip. -/
theorem strip_left : Strip (full (swWord p)) p (p + 9) p 440 390 490 500 where
  lt := by omega
  pair i j h1 h2 h3 h4 := pair_sw.2 (Or.inl ⟨by omega, by omega, by omega, by omega⟩)
  closed i j k l h1 h2 h3 h4 h5 h6 := by rcases pair_sw.1 h6 with h | h <;> omega
  stack i j h1 h2 h3 h4 := by
    rw [interior_left (by omega) (by omega) h1 (by omega) (by omega) (by omega), show i + 1 - (i + 1) = 0 by omega, show j - (j - 1 + 1) = 0 by omega]
    exact famI_stack
  other i j k l h1 h2 h3 h4 h5 h6 h7 := by
    rw [interior_left (by omega) h3 h4 h5 h6 (by omega)]; exact famI_ge (by omega)
  hairpin i j a b h1 h2 h3 h4 := by
    rw [hairpin_long (by omega), sw_G (by omega) (by omega), sw_C (by omega) (by omega)]
    refine ⟨fun a0 b0 => ?_, fun a0 b0 => ?_, fun a0 b0 => ?_, fun a0 b0 => ?_⟩
    · rw [sw_A (by omega) (by omega), sw_A (by omega) (by omega), show j - (i + 1) = 8 by omega]; decide +kernel
    · rw [sw_G (by omega) (by omega), sw_A (by omega) (by omega)]
      have := h9 (l := j - (i + 1)) (by omega)
      have : mismatch Params.mismatchH (ptype .G .C) .G .A = -250 := by decide +kernel
      omega
    · rw [sw_A (by omega) (by omega), sw_C (by omega) (by omega)]
      have := h9 (l := j - (i + 1)) (by omega)
      have : mismatch Params.mismatchH (ptype .G .C) .A .C = -150 := by decide +kernel
      omega
    · rw [sw_G (by omega) (by omega), sw_C (by omega) (by omega)]
      have := h10 (l := j - (i + 1)) (by omega)
      have : mismatch Params.mismatchH (ptype .G .C) .G .C = -150 := by decide +kernel
      omega
  range := by decide

/-- The right hairpins form a strip. -/
theorem strip_right : Strip (full (swWord p)) (2 * p + 8) (2 * p + 17) p 400 540 500 550 where
  lt := by omega
  pair i j h1 h2 h3 h4 := pair_sw.2 (Or.inr ⟨by omega, by omega, by omega, by omega⟩)
  closed i j k l h1 h2 h3 h4 h5 h6 := by rcases pair_sw.1 h6 with h | h <;> omega
  stack i j h1 h2 h3 h4 := by
    rw [interior_right (by omega) (by omega) h1 (by omega) (by omega) (by omega), show i + 1 - (i + 1) = 0 by omega, show j - (j - 1 + 1) = 0 by omega]
    exact famJ_stack
  other i j k l h1 h2 h3 h4 h5 h6 h7 := by
    rw [interior_right (by omega) h3 h4 h5 h6 (by omega)]; exact famJ_ge (by omega)
  hairpin i j a b h1 h2 h3 h4 := by
    rw [hairpin_long (by omega), sw_C (by omega) (by omega), sw_G' (by omega) (by omega)]
    refine ⟨fun a0 b0 => ?_, fun a0 b0 => ?_, fun a0 b0 => ?_, fun a0 b0 => ?_⟩
    · rw [sw_A' (by omega) (by omega), sw_A' (by omega) (by omega), show j - (i + 1) = 8 by omega]; decide +kernel
    · rw [sw_C (by omega) (by omega), sw_A' (by omega) (by omega)]
      have := h9 (l := j - (i + 1)) (by omega)
      have : mismatch Params.mismatchH (ptype .C .G) .C .A = -100 := by decide +kernel
      omega
    · rw [sw_A' (by omega) (by omega), sw_G' (by omega) (by omega)]
      have := h9 (l := j - (i + 1)) (by omega)
      have : mismatch Params.mismatchH (ptype .C .G) .A .G = -140 := by decide +kernel
      omega
    · rw [sw_C (by omega) (by omega), sw_G' (by omega) (by omega)]
      have := h10 (l := j - (i + 1)) (by omega)
      have : mismatch Params.mismatchH (ptype .C .G) .C .G = -100 := by decide +kernel
      omega
  range := by decide

/-- A left helix in the exterior loop. -/
theorem ext_left {i j : Nat} (h1 : 1 ≤ i) (h2 : i ≤ p) (h3 : p + 9 ≤ j) (h4 : j ≤ 2 * p + 8) : (full (swWord p)).ext i j =
    if j = 2 * p + 8 then (if i = 1 then -150 else -140) else -100 := by
  change extE true (swWord p).length (site (swWord p)) i j = _
  rw [extE_eq, length_sw, sw_G h1 h2, sw_C h3 h4, decide_eq_true (show 0 < i by omega), decide_eq_true (show j + 1 < 3 * p + 18 by omega)]
  by_cases hi : i = 1 <;> by_cases hj : j = 2 * p + 8
  · rw [ite_eq_left hj, ite_eq_left hi, show i - 1 = 0 by omega, sw_first, sw_A' (by omega) (by omega)]; decide +kernel
  · rw [ite_eq_right hj, show i - 1 = 0 by omega, sw_first, sw_C (by omega) (by omega)]; decide +kernel
  · rw [ite_eq_left hj, ite_eq_right hi, sw_G (show 1 ≤ i - 1 by omega) (by omega), sw_A' (by omega) (by omega)]; decide +kernel
  · rw [ite_eq_right hj, sw_G (show 1 ≤ i - 1 by omega) (by omega), sw_C (by omega) (by omega)]; decide +kernel

/-- A right helix in the exterior loop. -/
theorem ext_right {i j : Nat} (h1 : p + 9 ≤ i) (h2 : i ≤ 2 * p + 8) (h3 : 2 * p + 17 ≤ j) (h4 : j ≤ 3 * p + 16) : (full (swWord p)).ext i j =
    if i = p + 9 then (if j = 3 * p + 16 then -110 else -160) else -150 := by
  change extE true (swWord p).length (site (swWord p)) i j = _
  rw [extE_eq, length_sw, sw_C h1 h2, sw_G' h3 h4, decide_eq_true (show 0 < i by omega), decide_eq_true (show j + 1 < 3 * p + 18 by omega)]
  by_cases hi : i = p + 9 <;> by_cases hj : j = 3 * p + 16
  · rw [ite_eq_left hi, ite_eq_left hj, sw_A (by omega) (by omega), show j + 1 = 3 * p + 17 by omega, sw_last]; decide +kernel
  · rw [ite_eq_left hi, ite_eq_right hj, sw_A (by omega) (by omega), sw_G' (by omega) (by omega)]; decide +kernel
  · rw [ite_eq_right hi, sw_C (by omega) (by omega), show j + 1 = 3 * p + 17 by omega, sw_last]; decide +kernel
  · rw [ite_eq_right hi, sw_C (by omega) (by omega), sw_G' (by omega) (by omega)]; decide +kernel

/-! ## The two targets -/

theorem tops_left (hp : 1 ≤ p) : (swLeft p).tops 0 = [(1, stem (p - 1) (dots 8))] := by
  obtain ⟨m, rfl⟩ : ∃ m, p = m + 1 := ⟨p - 1, by omega⟩
  simp [swLeft, stem, SS.append, SS.tops]

theorem tops_right (hp : 1 ≤ p) : (swRight p).tops 0 = [(p + 9, stem (p - 1) (dots 8))] := by
  obtain ⟨m, rfl⟩ : ∃ m, p = m + 1 := ⟨p - 1, by omega⟩
  rw [swRight, Turner.tops_append]
  simp [stem, SS.append, SS.tops]

theorem energy_sw (S : SS) : energy (swWord p) S =
    ((S.tops 0).map fun q => (full (swWord p)).ext q.1 (q.1 + q.2.size + 1) + (full (swWord p)).arcE q.1 q.2).sum := by
  have := forestE_tops (L := full (swWord p)) (c := (full (swWord p)).extCtx) rfl S 0
  rw [← Loops.energy_forest] at this
  exact this

theorem energy_left (hp : 1 ≤ p) : energy (swWord p) (swLeft p) = 620 - 330 * (p : Int) := by
  rw [energy_sw, tops_left hp]
  have e := (strip_left (p := p)).stem_energy (p - 1) 1 (by omega) (by omega)
  rw [show p + 9 - p - 1 = 8 by omega] at e
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, size_stem, size_dots, e]
  rw [ext_left (by omega) (by omega) (by omega) (by omega), ite_eq_left (by omega), ite_eq_left rfl]
  omega

theorem energy_right (hp : 1 ≤ p) : energy (swWord p) (swRight p) = 620 - 330 * (p : Int) := by
  rw [energy_sw, tops_right hp]
  have e := (strip_right (p := p)).stem_energy (p - 1) (p + 9) (by omega) (by omega)
  rw [show 2 * p + 17 - (2 * p + 8) - 1 = 8 by omega] at e
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, size_stem, size_dots, e]
  rw [ext_right (by omega) (by omega) (by omega) (by omega), ite_eq_left rfl, ite_eq_left (by omega)]
  omega

theorem compat_left (p : Nat) : Compat (swWord p) (swLeft p) := by
  refine ⟨by rw [size_left, length_sw], ?_⟩
  have e := (strip_left (p := p)).ok_stem p 1 (by omega) (by omega)
  rw [show p + 9 - p - 1 = 8 by omega] at e
  simp only [swLeft, Loops.ok, Loops.ok_append, Loops.ok_dots, Bool.and_true]
  exact e

theorem compat_right (p : Nat) : Compat (swWord p) (swRight p) := by
  refine ⟨by rw [size_right, length_sw], ?_⟩
  have e := (strip_right (p := p)).ok_stem p (p + 9) (by omega) (by omega)
  rw [show 2 * p + 17 - (2 * p + 8) - 1 = 8 by omega] at e
  simp only [swRight, Loops.ok_append, Loops.ok_dots, Bool.and_true, Bool.true_and, size_dots, Nat.zero_add]
  exact e

/-! ## All structures of the word -/

/-- Every structure has no pair, one helix, or a left helix followed by a right helix. -/
theorem shape {S : SS} (hS : Compat (swWord p) S) : S.tops 0 = [] ∨
    (∃ k y, S.tops 0 = [(k, y)] ∧ 1 ≤ k ∧ k ≤ p ∧ p + 9 ≤ k + y.size + 1 ∧ k + y.size + 1 ≤ 2 * p + 8 ∧ (full (swWord p)).ok (k + 1) y = true) ∨
    (∃ k y, S.tops 0 = [(k, y)] ∧ p + 9 ≤ k ∧ k ≤ 2 * p + 8 ∧ 2 * p + 17 ≤ k + y.size + 1 ∧ k + y.size + 1 ≤ 3 * p + 16 ∧
      (full (swWord p)).ok (k + 1) y = true) ∨
    (∃ k y k' y', S.tops 0 = [(k, y), (k', y')] ∧ (1 ≤ k ∧ k ≤ p ∧ p + 9 ≤ k + y.size + 1 ∧ k + y.size + 1 ≤ 2 * p + 8) ∧
      (full (swWord p)).ok (k + 1) y = true ∧ (p + 9 ≤ k' ∧ k' ≤ 2 * p + 8 ∧ 2 * p + 17 ≤ k' + y'.size + 1 ∧ k' + y'.size + 1 ≤ 3 * p + 16) ∧
      (full (swWord p)).ok (k' + 1) y' = true ∧ k + y.size + 1 < k') := by
  have key : ∀ k y, (k, y) ∈ S.tops 0 → _ := fun k y hm => (full (swWord p)).ok_tops S 0 hS.2 k y hm
  match ht : S.tops 0 with
  | [] => exact Or.inl rfl
  | [(k, y)] =>
    obtain ⟨h1, h2⟩ := key k y (by rw [ht]; simp)
    rcases pair_sw.1 h1 with h | h
    · exact Or.inr (Or.inl ⟨k, y, rfl, h.1, h.2.1, h.2.2.1, h.2.2.2, h2⟩)
    · exact Or.inr (Or.inr (Or.inl ⟨k, y, rfl, h.1, h.2.1, h.2.2.1, h.2.2.2, h2⟩))
  | (k, y) :: (k', y') :: t =>
    have ho := Turner.SS.tops_ordered S 0 k y k' y' t ht
    obtain ⟨h1, h2⟩ := key k y (by rw [ht]; simp)
    obtain ⟨h3, h4⟩ := key k' y' (by rw [ht]; simp)
    have e1 := pair_sw.1 h1
    have e3 := pair_sw.1 h3
    match t, ht with
    | [], ht => exact Or.inr (Or.inr (Or.inr ⟨k, y, k', y', rfl, by omega, h2, by omega, h4, by omega⟩))
    | (k'', y'') :: t', ht =>
      exfalso
      have m3 : (k'', y'') ∈ S.tops 0 := by rw [ht]; simp
      have e5 := pair_sw.1 (key k'' y'' m3).1
      have ho' : k' + y'.size + 2 ≤ k'' := by
        have hgen : ∀ (S : SS) i, (S.tops i).Pairwise fun a b => a.1 + a.2.size + 2 ≤ b.1 := by
          intro S
          induction S with
          | nil => intro i; simp [SS.tops]
          | dot r ih => intro i; exact ih (i + 1)
          | arc x r _ ihr =>
            intro i
            simp only [SS.tops, List.pairwise_cons]
            exact ⟨fun b hb => (r.tops_range _ _ _ hb).1, ihr _⟩
        have := hgen S 0
        rw [ht] at this
        simp only [List.pairwise_cons] at this
        exact this.2.1 (k'', y'') (by simp)
      omega

/-- The exact value of the gap is proved from below. -/
theorem third_ge (hp : 3 ≤ p) {S : SS} (hS : Compat (swWord p) S) (h1 : S ≠ swLeft p) (h2 : S ≠ swRight p) : 910 - 330 * (p : Int) ≤ energy (swWord p) S := by
  have hn : S.size = 3 * p + 18 := by rw [hS.1, length_sw]
  rw [energy_sw]
  rcases shape hS with ht | ⟨k, y, ht, a1, a2, a3, a4, hy⟩ | ⟨k, y, ht, a1, a2, a3, a4, hy⟩ | ⟨k, y, k', y', ht, a, hy, b, hy', hlt⟩
  · rw [ht]; simp only [List.map_nil, List.sum_nil]; omega
  · rw [ht]
    simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, Int.add_zero]
    rw [ext_left a1 a2 a3 a4]
    obtain ⟨a, ha⟩ : ∃ a, k + a = p := ⟨p - k, by omega⟩
    obtain ⟨b, hb⟩ : ∃ b, k + y.size + 1 = p + 9 + b := ⟨k + y.size + 1 - (p + 9), by omega⟩
    have h := (strip_left (p := p)).lower _ y (Nat.le_refl _) k a b ha hb (by omega) (by omega) hy
    by_cases hj : k + y.size + 1 = 2 * p + 8
    · rw [ite_eq_left hj]
      by_cases hi : k = 1
      · rw [ite_eq_left hi]
        have hy' : y ≠ stem a (dots (p + 9 - p - 1)) := by
          rintro rfl
          refine h1 (SS.eq_of_tops S _ 0 (by rw [hn, size_left]) ?_)
          rw [ht, tops_left (by omega), hi, show p + 9 - p - 1 = 8 by omega, show a = p - 1 by omega]
        have := (strip_left (p := p)).avoid a y k ha (by omega) (by omega) hy hy'
        omega
      · rw [ite_eq_right hi]
        have := h.2.2 (by omega); omega
    · rw [ite_eq_right hj]
      rcases Nat.lt_trichotomy a b with h0 | h0 | h0
      · have := h.2.2 h0; omega
      · have := h.1 h0; omega
      · have := h.2.1 h0; omega
  · rw [ht]
    simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, Int.add_zero]
    rw [ext_right a1 a2 a3 a4]
    obtain ⟨a, ha⟩ : ∃ a, k + a = 2 * p + 8 := ⟨2 * p + 8 - k, by omega⟩
    obtain ⟨b, hb⟩ : ∃ b, k + y.size + 1 = 2 * p + 17 + b := ⟨k + y.size + 1 - (2 * p + 17), by omega⟩
    have h := (strip_right (p := p)).lower _ y (Nat.le_refl _) k a b ha hb (by omega) (by omega) hy
    by_cases hi : k = p + 9
    · rw [ite_eq_left hi]
      by_cases hj : k + y.size + 1 = 3 * p + 16
      · rw [ite_eq_left hj]
        have hy' : y ≠ stem a (dots (2 * p + 17 - (2 * p + 8) - 1)) := by
          rintro rfl
          refine h2 (SS.eq_of_tops S _ 0 (by rw [hn, size_right]) ?_)
          rw [ht, tops_right (by omega), hi, show 2 * p + 17 - (2 * p + 8) - 1 = 8 by omega, show a = p - 1 by omega]
        have := (strip_right (p := p)).avoid a y k ha (by omega) (by omega) hy hy'
        omega
      · rw [ite_eq_right hj]
        have := h.2.1 (by omega); omega
    · rw [ite_eq_right hi]
      rcases Nat.lt_trichotomy a b with h0 | h0 | h0
      · have := h.2.2 h0; omega
      · have := h.1 h0; omega
      · have := h.2.1 h0; omega
  · rw [ht]
    simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, Int.add_zero]
    obtain ⟨a1, a2, a3, a4⟩ := a
    obtain ⟨b1, b2, b3, b4⟩ := b
    rw [ext_left a1 a2 a3 a4, ext_right b1 b2 b3 b4, ite_eq_right (show ¬ k + y.size + 1 = 2 * p + 8 by omega),
      ite_eq_right (show ¬ k' = p + 9 by omega)]
    obtain ⟨a, ha⟩ : ∃ a, k + a = p := ⟨p - k, by omega⟩
    obtain ⟨b, hb⟩ : ∃ b, k + y.size + 1 = p + 9 + b := ⟨k + y.size + 1 - (p + 9), by omega⟩
    obtain ⟨c, hc⟩ : ∃ c, k' + c = 2 * p + 8 := ⟨2 * p + 8 - k', by omega⟩
    obtain ⟨d, hd⟩ : ∃ d, k' + y'.size + 1 = 2 * p + 17 + d := ⟨k' + y'.size + 1 - (2 * p + 17), by omega⟩
    have g1 := (strip_left (p := p)).lower _ y (Nat.le_refl _) k a b ha hb (by omega) (by omega) hy
    have g2 := (strip_right (p := p)).lower _ y' (Nat.le_refl _) k' c d hc hd (by omega) (by omega) hy'
    have g1' : 390 - 330 * (b : Int) ≤ (full (swWord p)).arcE k y := by
      rcases Nat.lt_trichotomy a b with h0 | h0 | h0
      · have := g1.2.2 h0; omega
      · have := g1.1 h0; omega
      · have := g1.2.1 h0; omega
    have g2' : 400 - 330 * (c : Int) ≤ (full (swWord p)).arcE k' y' := by
      rcases Nat.lt_trichotomy c d with h0 | h0 | h0
      · have := g2.2.2 h0; omega
      · have := g2.1 h0; omega
      · have := g2.2.1 h0; omega
    omega

/-- The two hairpins exclude each other. -/
theorem sw_incompatible (hp : 1 ≤ p) : Incompatible (swLeft p) (swRight p) := by
  have m : ∀ {S : SS} {k y}, (k, y) ∈ S.tops 0 → (k, k + y.size + 1) ∈ S.arcs 0 := by
    have : ∀ (S : SS) i k y, (k, y) ∈ S.tops i → (k, k + y.size + 1) ∈ S.arcs i := by
      intro S
      induction S with
      | nil => intro i k y h; simp [SS.tops] at h
      | dot r ih => intro i k y h; exact ih (i + 1) k y h
      | arc x r _ ihr =>
        intro i k y h
        simp only [SS.tops, List.mem_cons, Prod.mk.injEq] at h
        simp only [SS.arcs, List.mem_cons, List.mem_append]
        rcases h with ⟨rfl, rfl⟩ | h
        · exact Or.inl rfl
        · exact Or.inr (Or.inr (ihr _ k y h))
    exact fun {S k y} h => this S 0 k y h
  refine ⟨_, m (S := swLeft p) (k := 1) (y := stem (p - 1) (dots 8)) (by rw [tops_left hp]; simp), _,
    m (S := swRight p) (k := p + 9) (y := stem (p - 1) (dots 8)) (by rw [tops_right hp]; simp), ?_⟩
  simp only [size_stem, size_dots, Conflict, ne_eq, Prod.mk.injEq]
  omega

/-- **A two-state family of all sizes.**  For every `p ≥ 3` the two hairpins of `A Gᵖ A⁸ Cᵖ A⁸ Gᵖ A` exclude each other, have the same energy `620 - 330 p`, and
every third structure costs at least 290 dcal/mol more; 290 is the exact value for all sizes. -/
theorem switch_family (hp : 3 ≤ p) : Incompatible (swLeft p) (swRight p) ∧
    energy (swWord p) (swLeft p) = 620 - 330 * (p : Int) ∧ energy (swWord p) (swRight p) = 620 - 330 * (p : Int) ∧
    TwoStateMFE (swWord p) (swLeft p) (swRight p) 0 290 ∧ ¬ TwoStateMFE (swWord p) (swLeft p) (swRight p) 0 291 := by
  have hi := sw_incompatible (p := p) (by omega)
  have e1 := energy_left (p := p) (by omega)
  have e2 := energy_right (p := p) (by omega)
  refine ⟨hi, e1, e2, ⟨hi.ne, by decide, compat_left p, compat_right p, by rw [e1, e2]; simp, fun S hS n1 n2 => ?_⟩, fun h => ?_⟩
  · rw [e1, e2, max_self]
    have := third_ge hp hS n1 n2
    omega
  · -- the right helix without its outermost pair
    let R : SS := (dots (p + 10)).append ((stem (p - 1) (dots 8)).append (dots 2))
    have hR : R.tops 0 = [(p + 10, stem (p - 2) (dots 8))] := by
      obtain ⟨m, rfl⟩ : ∃ m, p = m + 2 := ⟨p - 2, by omega⟩
      simp only [R, Turner.tops_append]
      simp [stem, SS.tops]
    have hc : Compat (swWord p) R := by
      refine ⟨by rw [length_sw]; simp [R]; omega, ?_⟩
      have e := (strip_right (p := p)).ok_stem (p - 1) (p + 10) (by omega) (by omega)
      rw [show 2 * p + 17 - (2 * p + 8) - 1 = 8 by omega] at e
      simp only [R, Loops.ok_append, Loops.ok_dots, Bool.and_true, Bool.true_and, size_dots, Nat.zero_add]
      exact e
    have n1 : R ≠ swLeft p := fun e => by
      have := congrArg (fun S => S.tops 0) e
      simp only [hR, tops_left (p := p) (by omega), List.cons.injEq, Prod.mk.injEq] at this; omega
    have n2 : R ≠ swRight p := fun e => by
      have := congrArg (fun S => S.tops 0) e
      simp only [hR, tops_right (p := p) (by omega), List.cons.injEq, Prod.mk.injEq] at this; omega
    have h3 := h.third R hc n1 n2
    rw [e1, e2, max_self, energy_sw, hR] at h3
    have e := (strip_right (p := p)).stem_energy (p - 2) (p + 10) (by omega) (by omega)
    rw [show 2 * p + 17 - (2 * p + 8) - 1 = 8 by omega] at e
    simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, size_stem, size_dots, e] at h3
    rw [ext_right (by omega) (by omega) (by omega) (by omega), ite_eq_right (by omega)] at h3
    omega

/-! ## The barrier for all sizes -/

/-- Marks the left pairs. -/
def leftMark (p : Nat) (i _ : Nat) : Bool := Nat.ble i p

theorem marked_zero (S : SS) : ∀ i, p < i → marked (leftMark p) i S = 0 := by
  induction S with
  | nil => intro i _; rfl
  | dot r ih => intro i h; exact ih (i + 1) (by omega)
  | arc x r ihx ihr =>
    intro i h
    have : leftMark p i (i + x.size + 1) = false := by
      cases hb : leftMark p i (i + x.size + 1)
      · rfl
      · have := Nat.le_of_ble_eq_true hb; omega
    simp only [marked, this, ihx (i + 1) (by omega), ihr _ (show p < i + x.size + 2 by omega), Bool.cond_false]

theorem one_left {i j : Nat} (h : i ≤ p) : one (leftMark p) i j = 1 := by
  have : leftMark p i j = true := Nat.ble_eq_true_of_le h
  simp [one, this]

/-- A structure with exactly one left pair is at least 580 dcal/mol above the two hairpins. -/
theorem level_ge (hp : 3 ≤ p) {S : SS} (hS : Compat (swWord p) S) (h : marked (leftMark p) 0 S = 1) : 1200 - 330 * (p : Int) ≤ energy (swWord p) S := by
  rw [marked_tops] at h
  rw [energy_sw]
  -- the content of the only left pair is empty
  have hempty : ∀ k y, 1 ≤ k → k ≤ p → p + 9 ≤ k + y.size + 1 → k + y.size + 1 ≤ 2 * p + 8 → (full (swWord p)).ok (k + 1) y = true →
      arcCount (leftMark p) k y ≤ 1 → y.tops (k + 1) = [] := by
    intro k y h1 h2 h3 h4 hy hc
    match ht : y.tops (k + 1) with
    | [] => rfl
    | (k', u) :: t =>
      exfalso
      have hm : (k', u) ∈ y.tops (k + 1) := by rw [ht]; simp
      have hr := y.tops_range _ _ _ hm
      have hq := (strip_left (p := p)).closed k (k + y.size + 1) k' (k' + u.size + 1) (by omega) (by omega) (by omega) (by omega) (by omega)
        ((full (swWord p)).ok_tops y _ hy _ _ hm).1
      unfold arcCount at hc
      rw [one_left h2, marked_tops, ht, List.map_cons, List.sum_cons, arcCount, one_left hq.1] at hc
      omega
  have hleft : ∀ k y, 1 ≤ k → k ≤ p → p + 9 ≤ k + y.size + 1 → k + y.size + 1 ≤ 2 * p + 8 → y.tops (k + 1) = [] →
      290 ≤ (full (swWord p)).ext k (k + y.size + 1) + (full (swWord p)).arcE k y := by
    intro k y h1 h2 h3 h4 hy
    rw [Loops.arcE_hairpin _ hy, ext_left h1 h2 h3 h4]
    have hh := (strip_left (p := p)).hairpin k (k + y.size + 1) (p - k) (k + y.size + 1 - (p + 9)) (by omega) (by omega) (by omega) (by omega)
    rcases Nat.eq_zero_or_pos (p - k) with h0 | h0 <;> rcases Nat.eq_zero_or_pos (k + y.size + 1 - (p + 9)) with h5 | h5
    · have := hh.1 h0 h5; rw [ite_eq_right (by omega)]; omega
    · have := hh.2.2.1 h0 h5; split_ifs <;> omega
    · have := hh.2.1 h0 h5; rw [ite_eq_right (by omega)]; omega
    · have := hh.2.2.2 h0 h5; split_ifs <;> omega
  rcases shape hS with ht | ⟨k, y, ht, a1, a2, a3, a4, hy⟩ | ⟨k, y, ht, a1, a2, a3, a4, hy⟩ | ⟨k, y, k', y', ht, a, hy, b, hy', hlt⟩
  · rw [ht] at h; simp at h
  · rw [ht] at h ⊢
    simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, Int.add_zero, Nat.add_zero] at h ⊢
    have := hleft k y a1 a2 a3 a4 (hempty k y a1 a2 a3 a4 hy (by omega))
    omega
  · rw [ht] at h
    simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, Nat.add_zero, arcCount, marked_zero (p := p) y (k + 1) (by omega)] at h
    have : leftMark p k (k + y.size + 1) = false := by
      cases hb : leftMark p k (k + y.size + 1)
      · rfl
      · have := Nat.le_of_ble_eq_true hb; omega
    simp [one, this] at h
  · rw [ht] at h ⊢
    simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, Int.add_zero, Nat.add_zero] at h ⊢
    obtain ⟨a1, a2, a3, a4⟩ := a
    obtain ⟨b1, b2, b3, b4⟩ := b
    have g0 := hleft k y a1 a2 a3 a4 (hempty k y a1 a2 a3 a4 hy (by omega))
    rw [ext_right b1 b2 b3 b4, ite_eq_right (show ¬ k' = p + 9 by omega)]
    obtain ⟨c, hc⟩ : ∃ c, k' + c = 2 * p + 8 := ⟨2 * p + 8 - k', by omega⟩
    obtain ⟨d, hd⟩ : ∃ d, k' + y'.size + 1 = 2 * p + 17 + d := ⟨k' + y'.size + 1 - (2 * p + 17), by omega⟩
    have g2 := (strip_right (p := p)).lower _ y' (Nat.le_refl _) k' c d hc hd (by omega) (by omega) hy'
    have g2' : 400 - 330 * (c : Int) ≤ (full (swWord p)).arcE k' y' := by
      rcases Nat.lt_trichotomy c d with h0 | h0 | h0
      · have := g2.2.2 h0; omega
      · have := g2.1 h0; omega
      · have := g2.2.1 h0; omega
    omega

/-- **A barrier for all sizes.**  For every `p ≥ 3` all paths of single-pair steps between the two hairpins climb at least 580 dcal/mol, in both directions. -/
theorem switch_family_barrier (hp : 3 ≤ p) :
    Crosses (full (swWord p)) (swWord p).length (swLeft p) (swRight p) (620 - 330 * (p : Int) + 580) ∧
    Crosses (full (swWord p)) (swWord p).length (swRight p) (swLeft p) (620 - 330 * (p : Int) + 580) := by
  have key : Crosses (full (swWord p)) (swWord p).length (swLeft p) (swRight p) (620 - 330 * (p : Int) + 580) := by
    intro N γ hγ
    have m1 : 1 ≤ marked (leftMark p) 0 (swLeft p) := by
      rw [marked_tops, tops_left (by omega)]
      simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, arcCount, one_left (show 1 ≤ p by omega)]
      omega
    have m2 : marked (leftMark p) 0 (swRight p) ≤ 1 := by
      rw [marked_tops, tops_right (by omega)]
      simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, arcCount, marked_zero (p := p) _ (p + 9 + 1) (by omega), one]
      cases leftMark p (p + 9) (p + 9 + (stem (p - 1) (dots 8)).size + 1) <;> simp
    obtain ⟨t, ht, hq⟩ := path_level hγ (leftMark p) m1 m2
    refine ⟨t, ht, ?_⟩
    have : 1200 - 330 * (p : Int) ≤ (full (swWord p)).energy (γ t) := level_ge hp (hγ.compat t ht) hq
    omega
  exact ⟨key, crosses_reverse key⟩

end
end Switches
