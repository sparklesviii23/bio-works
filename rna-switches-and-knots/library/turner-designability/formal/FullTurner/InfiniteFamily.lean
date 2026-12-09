/-
A family of hairpins of all sizes in the Full Turner 2004 model: the word `Gᵖ A⁸ Cᵖ A` and the target with `p` stacked pairs, a loop of eight
sites and one unpaired site at the 3' end.

* `hp_exact_gap`: for every `p ≥ 3` the target is the unique optimum with gap exactly 370 dcal/mol (3.7 kcal/mol).
Author: Pomirleanu Vlad-Andrei
-/
import FullTurner.Local
import Turner.InfiniteFamily
namespace FullTurner
open Turner (Base SS site legalGU dots stem size_dots tops_dots size_stem)

/-- `Gᵖ A⁸ Cᵖ A` -/
def hpWord (p : Nat) : List Base := List.replicate p .G ++ (List.replicate 8 .A ++ (List.replicate p .C ++ [.A]))

/-- `(ᵖ ........ )ᵖ .` -/
def hp (p : Nat) : SS := (stem p (dots 8)).append (.dot .nil)

theorem length_hpWord (p : Nat) : (hpWord p).length = 2 * p + 9 := by simp [hpWord]; omega

theorem size_hp (p : Nat) : (hp p).size = 2 * p + 9 := by simp [hp, SS.size]

theorem site_hp (p i : Nat) : site (hpWord p) i =
    if i < p then .G else if i < p + 8 then .A else if i < 2 * p + 8 then .C else .A := by
  unfold site hpWord
  rw [List.getD_eq_getElem?_getD]
  by_cases h1 : i < p
  · rw [List.getElem?_append_left (by simpa using h1), List.getElem?_replicate]; simp [h1]
  · rw [List.getElem?_append_right (by simpa using h1), List.length_replicate]
    by_cases h2 : i < p + 8
    · rw [List.getElem?_append_left (by simp only [List.length_replicate]; omega), List.getElem?_replicate]
      simp [h1, h2, show i - p < 8 by omega]
    · rw [List.getElem?_append_right (by simp only [List.length_replicate]; omega), List.length_replicate]
      by_cases h3 : i < 2 * p + 8
      · rw [List.getElem?_append_left (by simp only [List.length_replicate]; omega), List.getElem?_replicate]
        simp only [h1, h2, h3, ite_true, ite_false, show i - p - 8 < p by omega, Option.getD_some]
      · rw [List.getElem?_append_right (by simp only [List.length_replicate]; omega), List.length_replicate]
        simp only [h1, h2, h3, ite_false]
        cases i - p - 8 - p <;> simp

section
variable {p : Nat}

theorem site_G {i : Nat} (h : i < p) : site (hpWord p) i = .G := by rw [site_hp, ite_eq_left h]
theorem site_loop {i : Nat} (h1 : p ≤ i) (h2 : i < p + 8) : site (hpWord p) i = .A := by
  rw [site_hp, ite_eq_right (by omega), ite_eq_left h2]
theorem site_C {i : Nat} (h1 : p + 8 ≤ i) (h2 : i < 2 * p + 8) : site (hpWord p) i = .C := by
  rw [site_hp, ite_eq_right (by omega), ite_eq_right (by omega), ite_eq_left h2]
theorem site_end : site (hpWord p) (2 * p + 8) = .A := by
  rw [site_hp, ite_eq_right (by omega), ite_eq_right (by omega), ite_eq_right (by omega)]

/-- Every pair joins a G of the first block and a C of the second block. -/
theorem pair_hp {i j : Nat} : (full (hpWord p)).pair i j = true ↔ i < p ∧ p + 8 ≤ j ∧ j < 2 * p + 8 := by
  have h0 : (full (hpWord p)).pair i j = true ↔ i + 4 ≤ j ∧ legalGU (site (hpWord p) i) (site (hpWord p) j) = true := by simp [loopsOf]
  rw [h0]
  constructor
  · rintro ⟨h1, h2⟩
    rw [site_hp p i, site_hp p j] at h2
    split at h2
    · split at h2
      · simp [legalGU] at h2
      · split at h2
        · simp [legalGU] at h2
        · split at h2
          · omega
          · simp [legalGU] at h2
    · split at h2
      · split at h2
        · omega
        · split at h2
          · simp [legalGU] at h2
          · split at h2 <;> simp [legalGU] at h2
      · split at h2
        · split at h2
          · omega
          · split at h2
            · omega
            · split at h2 <;> simp [legalGU] at h2
        · split at h2
          · omega
          · split at h2
            · omega
            · split at h2 <;> simp [legalGU] at h2
  · rintro ⟨h1, h2, h3⟩
    exact ⟨by omega, by rw [site_G h1, site_C h2 h3]; rfl⟩

/-! ## Loop energies of the family -/

/-- Interior loops between two pairs of the family depend only on the numbers of unpaired sites. -/
def famI (s t : Nat) : Int := interiorT s t 1 0 .G .C .C .G

theorem interior_hp {i j k l : Nat} (h1 : (full (hpWord p)).pair i j = true) (h2 : (full (hpWord p)).pair k l = true)
    (hik : i < k) (hlj : l < j) : (full (hpWord p)).interior i j k l = famI (k - (i + 1)) (j - (l + 1)) := by
  obtain ⟨a1, a2, a3⟩ := pair_hp.1 h1
  obtain ⟨b1, b2, b3⟩ := pair_hp.1 h2
  change interiorE (site (hpWord p)) i j k l = _
  unfold interiorE famI
  rw [site_G a1, site_C a2 a3, site_G b1, site_C b2 b3, site_G (show i + 1 < p by omega), site_C (show p + 8 ≤ j - 1 by omega) (by omega),
    site_C (show p + 8 ≤ l + 1 by omega) (by omega), site_G (show k - 1 < p by omega)]
  rfl

theorem famI_stack : famI 0 0 = -330 := by decide +kernel

theorem internal_ge {l : Nat} (h : 2 ≤ l) : 100 ≤ initiation Params.internal l := le_initiation (lo := 2) (by decide +kernel) (by decide) h
theorem bulge_ge {l : Nat} (h : 2 ≤ l) : 280 ≤ initiation Params.bulge l := le_initiation (lo := 2) (by decide +kernel) (by decide) h

theorem mixed_ge {m : List Nat} {a b t u : Nat} {x y x' y' : Base} (h : 2 ≤ a + b) (hm : 0 ≤ mismatch m t x y + mismatch m u x' y') :
    100 ≤ mixed m a b t u x y x' y' := by
  have h1 := internal_ge h
  have h2 : 0 ≤ Int.ofNat ((a - b) + (b - a)) := Int.natCast_nonneg _
  simp only [mixed, Params.ninioMax, Params.ninio]
  omega

/-- Every loop between two pairs of the family that is not a stack costs at least 50. -/
theorem famI_ge {s t : Nat} (h : ¬ (s = 0 ∧ t = 0)) : 50 ≤ famI s t := by
  unfold famI interiorT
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

theorem hairpin_hp {i j : Nat} (h : (full (hpWord p)).pair i j = true) : (full (hpWord p)).hairpin i j =
    initiation Params.hairpin (j - (i + 1)) + mismatch Params.mismatchH 1 (site (hpWord p) (i + 1)) (site (hpWord p) (j - 1)) := by
  obtain ⟨a1, a2, a3⟩ := pair_hp.1 h
  change hairpinE (site (hpWord p)) i j = _
  unfold hairpinE special
  rw [ite_eq_right (by omega), site_G a1, site_C a2 a3]
  simp only [ite_eq_right (show ¬ j = i + 4 by omega)]
  rfl

/-- Hairpin energies: `a` G's and `b` C's stand in the loop besides the eight A's. -/
theorem hairpin_ge {i j a b : Nat} (h : (full (hpWord p)).pair i j = true) (ha : i + a + 1 = p) (hb : j = p + 8 + b) :
    (a = 0 → b = 0 → (full (hpWord p)).hairpin i j = 440) ∧ (0 < a → b = 0 → 390 ≤ (full (hpWord p)).hairpin i j) ∧
    (a = 0 → 0 < b → 490 ≤ (full (hpWord p)).hairpin i j) ∧ (0 < a → 0 < b → 500 ≤ (full (hpWord p)).hairpin i j) := by
  have hj := (pair_hp.1 h).2.2
  have e := hairpin_hp h
  have h9 : ∀ {l}, 9 ≤ l → 640 ≤ initiation Params.hairpin l := fun hl => le_initiation (lo := 9) (by decide +kernel) (by decide) hl
  have h10 : ∀ {l}, 10 ≤ l → 650 ≤ initiation Params.hairpin l := fun hl => le_initiation (lo := 10) (by decide +kernel) (by decide) hl
  have mAA : mismatch Params.mismatchH 1 .A .A = -110 := by decide +kernel
  have mAC : mismatch Params.mismatchH 1 .A .C = -150 := by decide +kernel
  have mGA : mismatch Params.mismatchH 1 .G .A = -250 := by decide +kernel
  have mGC : mismatch Params.mismatchH 1 .G .C = -150 := by decide +kernel
  refine ⟨fun h1 h2 => ?_, fun h1 h2 => ?_, fun h1 h2 => ?_, fun h1 h2 => ?_⟩
  · rw [e, site_loop (by omega) (by omega), site_loop (by omega) (by omega), mAA, show j - (i + 1) = 8 by omega]; decide +kernel
  · rw [e, site_G (by omega), site_loop (by omega) (by omega), mGA]
    have := h9 (l := j - (i + 1)) (by omega); omega
  · rw [e, site_loop (by omega) (by omega), site_C (by omega) (by omega), mAC]
    have := h9 (l := j - (i + 1)) (by omega); omega
  · rw [e, site_G (by omega), site_C (by omega) (by omega), mGC]
    have := h10 (l := j - (i + 1)) (by omega); omega

/-- The exterior loop: `i` sites on the left; the pair is blunt on the right up to the final A exactly for `j = 2 p + 7`. -/
theorem ext_hp {i j : Nat} (h : (full (hpWord p)).pair i j = true) : (full (hpWord p)).ext i j =
    if i = 0 then (if j = 2 * p + 7 then -170 else -80) else if j = 2 * p + 7 then -140 else -100 := by
  obtain ⟨a1, a2, a3⟩ := pair_hp.1 h
  change extE true (hpWord p).length (site (hpWord p)) i j = _
  rw [extE_eq, length_hpWord, site_G a1, site_C a2 a3, decide_eq_true (show j + 1 < 2 * p + 9 by omega)]
  by_cases hi : i = 0
  · subst hi
    rw [ite_eq_left rfl]
    by_cases hj : j = 2 * p + 7
    · rw [ite_eq_left hj, show j + 1 = 2 * p + 8 by omega, site_end]
      have : ∀ x, extV false true (ptype .G .C) x .A = -170 := by intro x; cases x <;> decide +kernel
      simpa using this _
    · rw [ite_eq_right hj, site_C (show p + 8 ≤ j + 1 by omega) (by omega)]
      have : ∀ x, extV false true (ptype .G .C) x .C = -80 := by intro x; cases x <;> decide +kernel
      simpa using this _
  · rw [ite_eq_right hi, decide_eq_true (show 0 < i by omega), site_G (show i - 1 < p by omega)]
    by_cases hj : j = 2 * p + 7
    · rw [ite_eq_left hj, show j + 1 = 2 * p + 8 by omega, site_end]; decide +kernel
    · rw [ite_eq_right hj, site_C (show p + 8 ≤ j + 1 by omega) (by omega)]; decide +kernel

/-! ## Structures of the family: at most one outermost pair in every interval -/

theorem tops_hp {S : SS} {i : Nat} (h : (full (hpWord p)).ok i S = true) : (S.tops i).length ≤ 1 := by
  match ht : S.tops i with
  | [] => simp
  | [_] => simp
  | (k, y) :: (k', y') :: t =>
    exfalso
    have h1 := Turner.SS.tops_ordered S i k y k' y' t ht
    have h2 := ((full (hpWord p)).ok_tops S i h k y (by rw [ht]; simp)).1
    have h3 := ((full (hpWord p)).ok_tops S i h k' y' (by rw [ht]; simp)).1
    have := pair_hp.1 h2
    have := pair_hp.1 h3
    omega

/-! ## Lower bounds for energies -/

/-- The content `x` of the pair `(i, p + 8 + b)` with `i + a + 1 = p`. -/
theorem arc_lower : ∀ n (x : SS), x.size ≤ n → ∀ i a b, i + a + 1 = p → i + x.size + 1 = p + 8 + b → b < p →
    (full (hpWord p)).ok (i + 1) x = true →
    (a = b → 440 - 330 * (a : Int) ≤ (full (hpWord p)).arcE i x) ∧ (b < a → 390 - 330 * (b : Int) ≤ (full (hpWord p)).arcE i x) ∧
    (a < b → 490 - 330 * (a : Int) ≤ (full (hpWord p)).arcE i x) := by
  intro n
  induction n with
  | zero => intro x hx i a b ha hb; omega
  | succ n ih =>
    intro x hx i a b ha hb hbp hok
    have hp : (full (hpWord p)).pair i (i + x.size + 1) = true := pair_hp.2 ⟨by omega, by omega, by omega⟩
    have hl := tops_hp hok
    match ht : x.tops (i + 1) with
    | [] =>
      rw [Loops.arcE_hairpin _ ht]
      have hh := hairpin_ge hp ha hb
      refine ⟨fun e => ?_, fun e => ?_, fun e => ?_⟩
      · rcases Nat.eq_zero_or_pos a with h0 | h0
        · have := hh.1 h0 (by omega); omega
        · have := hh.2.2.2 h0 (by omega); omega
      · rcases Nat.eq_zero_or_pos b with h0 | h0
        · have := hh.2.1 (by omega) h0; omega
        · have := hh.2.2.2 (by omega) h0; omega
      · rcases Nat.eq_zero_or_pos a with h0 | h0
        · have := hh.2.2.1 h0 (by omega); omega
        · have := hh.2.2.2 h0 (by omega); omega
    | _ :: _ :: _ => rw [ht] at hl; simp at hl
    | [(k, y)] =>
      rw [Loops.arcE_interior _ ht]
      have hm : (k, y) ∈ x.tops (i + 1) := by rw [ht]; exact List.mem_cons_self ..
      have hr := x.tops_range _ _ _ hm
      obtain ⟨hq, hy⟩ := (full (hpWord p)).ok_tops x _ hok _ _ hm
      obtain ⟨q1, q2, q3⟩ := pair_hp.1 hq
      rw [interior_hp hp hq (by omega) (by omega)]
      obtain ⟨a', ha'⟩ : ∃ a', k + a' + 1 = p := ⟨p - 1 - k, by omega⟩
      obtain ⟨b', hb'⟩ : ∃ b', k + y.size + 1 = p + 8 + b' := ⟨k + y.size + 1 - (p + 8), by omega⟩
      have h := ih y (by omega) k a' b' ha' hb' (by omega) hy
      by_cases hs : k - (i + 1) = 0 ∧ i + x.size + 1 - (k + y.size + 1 + 1) = 0
      · rw [hs.1, hs.2, famI_stack]
        refine ⟨fun e => ?_, fun e => ?_, fun e => ?_⟩
        · have := h.1 (by omega); omega
        · have := h.2.1 (by omega); omega
        · have := h.2.2 (by omega); omega
      · have hI := famI_ge hs
        refine ⟨fun e => ?_, fun e => ?_, fun e => ?_⟩ <;>
        · rcases Nat.lt_trichotomy a' b' with h0 | h0 | h0
          · have := h.2.2 h0; omega
          · have := h.1 h0; omega
          · have := h.2.1 h0; omega

/-- Contents of a pair on the diagonal that differ from the stem cost at least 370 more. -/
theorem arc_avoid : ∀ a (x : SS) i, i + a + 1 = p → x.size = 2 * a + 8 → (full (hpWord p)).ok (i + 1) x = true →
    x ≠ stem a (dots 8) → 810 - 330 * (a : Int) ≤ (full (hpWord p)).arcE i x := by
  intro a
  induction a with
  | zero =>
    intro x i ha hx hok hne
    exfalso
    refine hne ?_
    have ht : x.tops (i + 1) = [] := by
      match ht : x.tops (i + 1) with
      | [] => rfl
      | (k, y) :: t =>
        have hm : (k, y) ∈ x.tops (i + 1) := by rw [ht]; exact List.mem_cons_self ..
        have hr := x.tops_range _ _ _ hm
        have := pair_hp.1 ((full (hpWord p)).ok_tops x _ hok _ _ hm).1
        omega
    have := Turner.eq_dots ht
    rw [hx] at this; exact this
  | succ a ih =>
    intro x i ha hx hok hne
    have hp : (full (hpWord p)).pair i (i + x.size + 1) = true := pair_hp.2 ⟨by omega, by omega, by omega⟩
    have hl := tops_hp hok
    match ht : x.tops (i + 1) with
    | [] =>
      rw [Loops.arcE_hairpin _ ht]
      have := (hairpin_ge (a := a + 1) (b := a + 1) hp (by omega) (by omega)).2.2.2 (by omega) (by omega)
      omega
    | _ :: _ :: _ => rw [ht] at hl; simp at hl
    | [(k, y)] =>
      rw [Loops.arcE_interior _ ht]
      have hm : (k, y) ∈ x.tops (i + 1) := by rw [ht]; exact List.mem_cons_self ..
      have hr := x.tops_range _ _ _ hm
      obtain ⟨hq, hy⟩ := (full (hpWord p)).ok_tops x _ hok _ _ hm
      obtain ⟨q1, q2, q3⟩ := pair_hp.1 hq
      rw [interior_hp hp hq (by omega) (by omega)]
      obtain ⟨a', ha'⟩ : ∃ a', k + a' + 1 = p := ⟨p - 1 - k, by omega⟩
      obtain ⟨b', hb'⟩ : ∃ b', k + y.size + 1 = p + 8 + b' := ⟨k + y.size + 1 - (p + 8), by omega⟩
      by_cases hs : k - (i + 1) = 0 ∧ i + x.size + 1 - (k + y.size + 1 + 1) = 0
      · rw [hs.1, hs.2, famI_stack]
        have hk : k = i + 1 := by omega
        have hy' : y ≠ stem a (dots 8) := by
          rintro rfl
          refine hne (SS.eq_of_tops x _ (i + 1) (by simp [hx]) ?_)
          rw [ht, hk]; simp [stem, SS.tops]
        have := ih y k (by omega) (by omega) hy hy'
        omega
      · have hI := famI_ge hs
        have h := arc_lower _ y (Nat.le_refl _) k a' b' ha' hb' (by omega) hy
        rcases Nat.lt_trichotomy a' b' with h0 | h0 | h0
        · have := h.2.2 h0; omega
        · have := h.1 h0; omega
        · have := h.2.1 h0; omega

/-! ## Energies of stems -/

/-- A stem of `m + 1` pairs around a loop with the energy `H`. -/
theorem stem_energy (L : Nat) : ∀ m i, (full (hpWord p)).pair i (i + (2 * m + L) + 1) = true →
    (full (hpWord p)).pair (i + m) (i + m + L + 1) = true →
    (full (hpWord p)).arcE i (stem m (dots L)) = (full (hpWord p)).hairpin (i + m) (i + m + L + 1) - 330 * (m : Int) := by
  intro m
  induction m with
  | zero =>
    intro i _ _
    simp only [stem]
    rw [Loops.arcE_hairpin _ (by simp)]
    simp
  | succ m ih =>
    intro i h1 h2
    obtain ⟨a1, a2, a3⟩ := pair_hp.1 h1
    obtain ⟨b1, b2, b3⟩ := pair_hp.1 h2
    have h3 : (full (hpWord p)).pair (i + 1) (i + 1 + (2 * m + L) + 1) = true := pair_hp.2 ⟨by omega, by omega, by omega⟩
    simp only [stem, Loops.arcE_stack, size_stem, size_dots]
    have e : i + (2 * m + L) + 2 = i + 1 + (2 * m + L) + 1 := by omega
    rw [show i + (2 * (m + 1) + L) + 1 = i + (2 * m + L) + 3 by omega] at h1
    rw [interior_hp h1 (by rw [e]; exact h3) (by omega) (by omega), show i + 1 - (i + 1) = 0 by omega,
      show i + (2 * m + L) + 3 - (i + (2 * m + L) + 2 + 1) = 0 by omega, famI_stack,
      ih (i + 1) h3 (by rw [show i + 1 + m = i + (m + 1) by omega]; exact h2), show i + 1 + m = i + (m + 1) by omega]
    omega

theorem ok_stem (L : Nat) : ∀ m i, i + m ≤ p → p + 8 ≤ i + m + L → i + 2 * m + L ≤ 2 * p + 8 →
    (full (hpWord p)).ok i (stem m (dots L)) = true := by
  intro m
  induction m with
  | zero => intro i _ _ _; exact Loops.ok_dots _ _ _
  | succ m ih =>
    intro i h1 h2 h3
    simp only [stem, Loops.ok, size_stem, size_dots, Bool.and_true, Bool.and_eq_true]
    exact ⟨pair_hp.2 ⟨by omega, by omega, by omega⟩, ih (i + 1) (by omega) (by omega) (by omega)⟩

/-- Energy of one hairpin with the 5' end at the first site. -/
theorem energy_stem (L m r : Nat) (h1 : m + 1 ≤ p) (h2 : p + 8 ≤ m + 1 + L) (h3 : 2 * (m + 1) + L ≤ 2 * p + 8) :
    (full (hpWord p)).energy ((stem (m + 1) (dots L)).append (dots r)) =
      (if 2 * m + L + 1 = 2 * p + 7 then -170 else -80) + (full (hpWord p)).hairpin m (m + L + 1) - 330 * (m : Int) := by
  have p1 : (full (hpWord p)).pair 0 (0 + (2 * m + L) + 1) = true := pair_hp.2 ⟨by omega, by omega, by omega⟩
  have p2 : (full (hpWord p)).pair (0 + m) (0 + m + L + 1) = true := pair_hp.2 ⟨by omega, by omega, by omega⟩
  have hu : (full (hpWord p)).extCtx.u = 0 := rfl
  rw [Loops.energy_forest, Loops.forestE_append, Loops.forestE_dots _ _ hu]
  simp only [stem, Loops.forestE, size_stem, size_dots, stem_energy L m 0 p1 p2]
  have e : (full (hpWord p)).extCtx.br 0 (0 + (2 * m + L) + 1) = if 2 * m + L + 1 = 2 * p + 7 then -170 else -80 := by
    refine (ext_hp p1).trans ?_
    rw [ite_eq_left rfl, show 0 + (2 * m + L) + 1 = 2 * m + L + 1 by omega]
  rw [e, Nat.zero_add]
  omega

/-- The target has energy `600 - 330 p`. -/
theorem energy_hp (hp1 : 1 ≤ p) : energy (hpWord p) (hp p) = 600 - 330 * (p : Int) := by
  obtain ⟨m, rfl⟩ : ∃ m, p = m + 1 := ⟨p - 1, by omega⟩
  have h := energy_stem (p := m + 1) 8 m 1 (by omega) (by omega) (by omega)
  rw [ite_eq_left (by omega), (hairpin_ge (p := m + 1) (a := 0) (b := 0) (pair_hp.2 ⟨by omega, by omega, by omega⟩) (by omega) (by omega)).1 rfl rfl] at h
  change (full (hpWord (m + 1))).energy ((stem (m + 1) (dots 8)).append (dots 1)) = _
  omega

theorem compat_hp (p : Nat) : Compat (hpWord p) (hp p) := by
  refine ⟨by rw [size_hp, length_hpWord], ?_⟩
  simp only [hp, Loops.ok_append, Loops.ok, Bool.and_true]
  exact ok_stem 8 p 0 (by omega) (by omega) (by omega)

/-- **The family is designed for all sizes.**  For every `p ≥ 3` the hairpin with `p` pairs is the unique optimum of `Gᵖ A⁸ Cᵖ A`, and every other
structure costs at least 370 dcal/mol more. -/
theorem hp_unique (hp3 : 3 ≤ p) : UniqueMFE (hpWord p) (hp p) 370 := by
  refine ⟨by decide, compat_hp p, fun S hS hne => ?_⟩
  have hE : (full (hpWord p)).energy (hp p) = 600 - 330 * (p : Int) := energy_hp (by omega)
  rw [hE, Loops.energy_forest]
  have hn : S.size = 2 * p + 9 := by rw [hS.1, length_hpWord]
  have hl := tops_hp hS.2
  have hf : ∀ S : SS, ∀ i, (full (hpWord p)).forestE (full (hpWord p)).extCtx i S =
      ((S.tops i).map fun q => (full (hpWord p)).ext q.1 (q.1 + q.2.size + 1) + (full (hpWord p)).arcE q.1 q.2).sum := by
    intro S
    induction S with
    | nil => intro i; rfl
    | dot r ih =>
      intro i
      have := ih (i + 1)
      simp only [Loops.forestE, SS.tops]
      rw [this]; exact Int.zero_add _
    | arc x r _ ihr => intro i; simp only [Loops.forestE, SS.tops, List.map_cons, List.sum_cons, ihr]; rfl
  rw [hf]
  match ht : S.tops 0 with
  | [] => simp only [List.map_nil, List.sum_nil]; omega
  | _ :: _ :: _ => rw [ht] at hl; simp at hl
  | [(k, y)] =>
    simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, Int.add_zero]
    have hm : (k, y) ∈ S.tops 0 := by rw [ht]; exact List.mem_cons_self ..
    have hr := S.tops_range _ _ _ hm
    obtain ⟨hq, hy⟩ := (full (hpWord p)).ok_tops S _ hS.2 _ _ hm
    obtain ⟨q1, q2, q3⟩ := pair_hp.1 hq
    rw [ext_hp hq]
    obtain ⟨a, ha⟩ : ∃ a, k + a + 1 = p := ⟨p - 1 - k, by omega⟩
    obtain ⟨b, hb⟩ : ∃ b, k + y.size + 1 = p + 8 + b := ⟨k + y.size + 1 - (p + 8), by omega⟩
    have h := arc_lower _ y (Nat.le_refl _) k a b ha hb (by omega) hy
    by_cases hk : k = 0
    · rw [ite_eq_left hk]
      by_cases hj : k + y.size + 1 = 2 * p + 7
      · rw [ite_eq_left hj]
        have hy' : y ≠ stem a (dots 8) := by
          rintro rfl
          refine hne (SS.eq_of_tops S (hp p) 0 (by rw [hn, size_hp]) ?_)
          rw [ht, hk, show p = a + 1 by omega]
          simp [hp, stem, SS.append, SS.tops]
        have := arc_avoid a y k ha (by omega) hy hy'
        omega
      · rw [ite_eq_right hj]
        have := h.2.1 (by omega); omega
    · rw [ite_eq_right hk]
      by_cases hj : k + y.size + 1 = 2 * p + 7
      · rw [ite_eq_left hj]
        have := h.2.2 (by omega); omega
      · rw [ite_eq_right hj]
        rcases Nat.lt_trichotomy a b with h0 | h0 | h0
        · have := h.2.2 h0; omega
        · have := h.1 h0; omega
        · have := h.2.1 h0; omega

/-- **Exact gap for all sizes**: 370 is attained, for every `p ≥ 3`. -/
theorem hp_exact_gap (hp3 : 3 ≤ p) : UniqueMFE (hpWord p) (hp p) 370 ∧ ¬ UniqueMFE (hpWord p) (hp p) 371 := by
  refine ⟨hp_unique hp3, fun h => ?_⟩
  obtain ⟨m, rfl⟩ : ∃ m, p = m + 2 := ⟨p - 2, by omega⟩
  have hc : Compat (hpWord (m + 2)) ((stem (m + 1) (dots 9)).append (dots 2)) := by
    refine ⟨by rw [length_hpWord]; simp; omega, ?_⟩
    simp only [Loops.ok_append, Loops.ok_dots, Bool.and_true]
    exact ok_stem 9 (m + 1) 0 (by omega) (by omega) (by omega)
  have hne : (stem (m + 1) (dots 9)).append (dots 2) ≠ hp (m + 2) := by
    intro e
    have e1 : (stem (m + 1) (dots 9)).size = (stem (m + 1) (dots 8)).size := by
      simp only [hp, stem, SS.append, SS.arc.injEq] at e
      have := congrArg SS.size e.1
      simp only [size_stem, size_dots, SS.size] at this
      omega
    simp at e1
  have h1 := h.2.2 _ hc hne
  have hE : (full (hpWord (m + 2))).energy (hp (m + 2)) = 600 - 330 * ((m + 2 : Nat) : Int) := energy_hp (by omega)
  rw [hE, energy_stem (p := m + 2) 9 m 2 (by omega) (by omega) (by omega), ite_eq_right (by omega)] at h1
  have hq : (full (hpWord (m + 2))).pair m (m + 9 + 1) = true := pair_hp.2 ⟨by omega, by omega, by omega⟩
  have hH : (full (hpWord (m + 2))).hairpin m (m + 9 + 1) = 390 := by
    rw [hairpin_hp hq, site_G (by omega), site_loop (by omega) (by omega), show m + 9 + 1 - (m + 1) = 9 by omega]; decide +kernel
  rw [hH] at h1
  omega

end

end FullTurner
