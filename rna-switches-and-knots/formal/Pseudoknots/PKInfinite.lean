/-
An infinite family of H-type pseudoknots with designs: the word `Gᵖ A C^q A Cᵖ A G^q` and the pseudoknot with stems of `p` and `q` pairs and three loops of one site.

* `knot_family`: for all `p, q ≥ 5` the pseudoknot is the unique optimum among all noncrossing structures and all structures with H-type pseudoknots, with energy
  `1670 - 330 (p + q)` and gap exactly 340 dcal/mol (3.4 kcal/mol).  The gap does not depend on the two sizes.
Author: Pomirleanu Vlad-Andrei
-/
import Pseudoknots.PKShort
import Pseudoknots.PKZukerSound
import Switches.Strip
namespace Pseudoknots
open Turner (Base SS site legalGU dots stem allFrom allFrom_spec)
open FullTurner
open Switches (site_rep)

/-- `Gᵖ A C^q A Cᵖ A G^q` -/
def knWord (p q : Nat) : List Base :=
  List.replicate p .G ++ (List.replicate 1 .A ++ (List.replicate q .C ++ (List.replicate 1 .A ++ (List.replicate p .C ++ (List.replicate 1 .A ++
    (List.replicate q .G ++ []))))))

/-- Stems of `p` and `q` pairs, three loops of one site. -/
def knShape (p q : Nat) : Knot := ⟨p, 1, q, 1, 1⟩
def knTarget (p q : Nat) : PS := .knot (knShape p q) .nil

theorem length_kn (p q : Nat) : (knWord p q).length = 2 * p + 2 * q + 3 := by simp [knWord]; omega

section
variable {p q : Nat}

/-- `j` is one of the C's. -/
def isC (p q j : Nat) : Prop := (p + 1 ≤ j ∧ j ≤ p + q) ∨ (p + q + 2 ≤ j ∧ j ≤ 2 * p + q + 1)

theorem site_kn (i : Nat) : site (knWord p q) i = if i < p then .G else if i < p + 1 then .A else if i < p + q + 1 then .C else if i < p + q + 2 then .A
    else if i < 2 * p + q + 2 then .C else if i < 2 * p + q + 3 then .A else if i < 2 * p + 2 * q + 3 then .G else .A := by
  unfold knWord
  simp only [site_rep]
  split_ifs <;> first | rfl | omega

theorem kn_G {i : Nat} (h : i < p) : site (knWord p q) i = .G := by rw [site_kn]; split_ifs; rfl
theorem kn_C {i : Nat} (h : isC p q i) : site (knWord p q) i = .C := by unfold isC at h; rw [site_kn]; split_ifs <;> first | rfl | omega
theorem kn_G' {i : Nat} (h1 : 2 * p + q + 3 ≤ i) (h2 : i ≤ 2 * p + 2 * q + 2) : site (knWord p q) i = .G := by rw [site_kn]; split_ifs <;> first | rfl | omega
theorem kn_A {i : Nat} (h : i = p ∨ i = p + q + 1 ∨ i = 2 * p + q + 2) : site (knWord p q) i = .A := by rw [site_kn]; split_ifs <;> first | rfl | omega
theorem kn_noU (i : Nat) : site (knWord p q) i ≠ .U := by rw [site_kn]; split_ifs <;> simp

theorem kn_class (i : Nat) : (i < p ∧ site (knWord p q) i = .G) ∨ (isC p q i ∧ site (knWord p q) i = .C) ∨
    ((2 * p + q + 3 ≤ i ∧ i ≤ 2 * p + 2 * q + 2) ∧ site (knWord p q) i = .G) ∨ site (knWord p q) i = .A := by
  by_cases h1 : i < p
  · exact Or.inl ⟨h1, kn_G h1⟩
  · by_cases h2 : isC p q i
    · exact Or.inr (Or.inl ⟨h2, kn_C h2⟩)
    · by_cases h3 : 2 * p + q + 3 ≤ i ∧ i ≤ 2 * p + 2 * q + 2
      · exact Or.inr (Or.inr (Or.inl ⟨h3, kn_G' h3.1 h3.2⟩))
      · refine Or.inr (Or.inr (Or.inr ?_))
        unfold isC at h2
        rw [site_kn]; split_ifs <;> first | rfl | omega

/-- Left pairs join a G of the first block and a C, right pairs a C and a G of the last block. -/
theorem pair_kn {i j : Nat} : (pkFull (knWord p q)).pair i j = true ↔ i + 4 ≤ j ∧ ((i < p ∧ isC p q j) ∨ (isC p q i ∧ 2 * p + q + 3 ≤ j ∧ j ≤ 2 * p + 2 * q + 2)) := by
  rw [pair_pk]
  refine and_congr_right fun h1 => ⟨fun h2 => ?_, ?_⟩
  · rcases kn_class (p := p) (q := q) i with ⟨a1, a2⟩ | ⟨a1, a2⟩ | ⟨a1, a2⟩ | a2 <;> rcases kn_class (p := p) (q := q) j with ⟨b1, b2⟩ | ⟨b1, b2⟩ | ⟨b1, b2⟩ | b2 <;>
      rw [a2, b2] at h2 <;> first
        | (simp only [legalGU, Bool.false_eq_true] at h2; done)
        | exact Or.inl ⟨a1, b1⟩
        | exact Or.inr ⟨a1, b1⟩
        | (exfalso; unfold isC at a1; omega)
        | (exfalso; unfold isC at b1; omega)
  · rintro (⟨h2, h3⟩ | ⟨h2, h3, h4⟩)
    · rw [kn_G h2, kn_C h3]; rfl
    · rw [kn_C h2, kn_G' h3 h4]; rfl

/-! ## Loop energies -/

/-- Every interior loop between two G-C pairs of the same orientation costs at least as much as a stack, for all letters in the loop. -/
theorem interiorT_ge {t u : Nat} (h : t = 1 ∧ u = 0 ∨ t = 0 ∧ u = 1) (a b : Nat) (x y x' y' : Base) : -330 ≤ interiorT a b t u x y x' y' := by
  have mm : ∀ m, m = Params.mismatch1nI ∨ m = Params.mismatch23I ∨ m = Params.mismatchI → ∀ x y, -120 ≤ mismatch m t x y ∧ -120 ≤ mismatch m u x y := by
    have key : allB (fun x => allB fun y => [Params.mismatch1nI, Params.mismatch23I, Params.mismatchI].all fun m =>
      decide (-120 ≤ mismatch m 0 x y) && decide (-120 ≤ mismatch m 1 x y)) = true := by decide +kernel
    intro m hm x y
    have h1 := allB_spec (allB_spec key x) y
    have h2 := List.all_eq_true.1 h1 m (by simpa using hm)
    simp only [Bool.and_eq_true, decide_eq_true_eq] at h2
    rcases h with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
    · exact ⟨h2.2, h2.1⟩
    · exact ⟨h2.1, h2.2⟩
  have mix : ∀ m, m = Params.mismatch1nI ∨ m = Params.mismatch23I ∨ m = Params.mismatchI → ∀ a b, -330 ≤ mixed m a b t u x y x' y' := by
    intro m hm a b
    have h1 := (mm m hm x y).1
    have h2 := (mm m hm x' y').2
    have h3 : 0 ≤ initiation Params.internal (a + b) := le_initiation (lo := 0) (by decide +kernel) (by decide) (Nat.zero_le _)
    have h4 : 0 ≤ Int.ofNat ((a - b) + (b - a)) := Int.natCast_nonneg _
    simp only [mixed, Params.ninioMax, Params.ninio]
    omega
  have hb : ∀ l, 0 ≤ initiation Params.bulge l := fun l => le_initiation (lo := 0) (by decide +kernel) (by decide) (Nat.zero_le _)
  have s1 : table1 Params.stack t u = -330 := by rcases h with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ <;> decide +kernel
  have t0 := terminal_nonneg t
  have t1 := terminal_nonneg u
  have k11 : allB (fun x => allB fun y => decide (-330 ≤ int11 1 0 x y) && decide (-330 ≤ int11 0 1 x y)) = true := by decide +kernel
  have k21 : allB (fun x => allB fun y => allB fun z => decide (-330 ≤ int21 1 0 x y z) && decide (-330 ≤ int21 0 1 x y z)) = true := by decide +kernel
  have k22 : allB (fun x => allB fun y => allB fun z => allB fun v => decide (-330 ≤ int22 1 0 x y z v) && decide (-330 ≤ int22 0 1 x y z v)) = true := by
    decide +kernel
  have g11 : ∀ x y, -330 ≤ int11 t u x y := fun x y => by
    have := allB_spec (allB_spec k11 x) y
    simp only [Bool.and_eq_true, decide_eq_true_eq] at this
    rcases h with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
    · exact this.1
    · exact this.2
  have g21 : ∀ x y z, -330 ≤ int21 t u x y z ∧ -330 ≤ int21 u t x y z := fun x y z => by
    have := allB_spec (allB_spec (allB_spec k21 x) y) z
    simp only [Bool.and_eq_true, decide_eq_true_eq] at this
    rcases h with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
    · exact this
    · exact this.symm
  have g22 : ∀ x y z v, -330 ≤ int22 t u x y z v := fun x y z v => by
    have := allB_spec (allB_spec (allB_spec (allB_spec k22 x) y) z) v
    simp only [Bool.and_eq_true, decide_eq_true_eq] at this
    rcases h with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
    · exact this.1
    · exact this.2
  unfold interiorT
  split
  · omega
  · have := hb 1; omega
  · have := hb 1; omega
  · rename_i b; have := hb (b + 2); omega
  · rename_i a; have := hb (a + 2); omega
  · exact g11 _ _
  · exact (g21 _ _ _).1
  · exact (g21 _ _ _).2
  · exact mix _ (by simp) _ _
  · exact mix _ (by simp) _ _
  · exact g22 _ _ _ _
  · exact mix _ (by simp) _ _
  · exact mix _ (by simp) _ _
  · exact mix _ (by simp) _ _

theorem interior_kn {i j k l : Nat} (h1 : (pkFull (knWord p q)).pair i j = true) (h2 : (pkFull (knWord p q)).pair k l = true) (hik : i < k) (hlj : l < j) :
    -330 ≤ (pkFull (knWord p q)).interior i j k l := by
  change -330 ≤ interiorE (site (knWord p q)) i j k l
  unfold interiorE
  obtain ⟨_, h1⟩ := pair_kn.1 h1
  obtain ⟨_, h2⟩ := pair_kn.1 h2
  unfold isC at h1 h2
  rcases h1 with ⟨a1, a2⟩ | ⟨a1, a2, a3⟩
  · have hk : k < p ∧ isC p q l := by unfold isC; omega
    rw [kn_G a1, kn_C a2, kn_G hk.1, kn_C hk.2]
    exact interiorT_ge (Or.inl ⟨rfl, rfl⟩) _ _ _ _ _ _
  · have hk : isC p q k ∧ 2 * p + q + 3 ≤ l ∧ l ≤ 2 * p + 2 * q + 2 := by unfold isC; omega
    rw [kn_C a1, kn_G' a2 a3, kn_C hk.1, kn_G' hk.2.1 hk.2.2]
    exact interiorT_ge (Or.inr ⟨rfl, rfl⟩) _ _ _ _ _ _

theorem init_ge {l : Nat} (h : 3 ≤ l) : 540 ≤ initiation Params.hairpin l := le_initiation (lo := 3) (by decide +kernel) (by decide) h

/-- Hairpin loops that are not special. -/
theorem hairpin_plain {f : Nat → Base} {i j : Nat} (h : special f i j = none) : hairpinE f i j = initiation Params.hairpin (j - (i + 1)) +
    if j = i + 4 then terminal (ptype (f i) (f j)) else mismatch Params.mismatchH (ptype (f i) (f j)) (f (i + 1)) (f (j - 1)) := by
  unfold hairpinE; rw [h]

/-- Entries of the table of special loops, from the letters of the loop. -/
theorem special_mem {f : Nat → Base} {i j : Nat} {e : Int} (h : special f i j = some e) : (j = i + 4 ∨ j = i + 5 ∨ j = i + 7) ∧ (letters f (j + 1 - i) i, e) ∈ Params.special := by
  unfold special at h
  split at h
  · rename_i hj; exact ⟨hj, mem_of_lookup h⟩
  · simp at h

/-- Lower bounds for the hairpin loops of left pairs: `L` sites in the loop. -/
theorem hairpin_left {i j : Nat} (hij : i + 4 ≤ j) (h1 : i < p) (h2 : isC p q j) : 290 ≤ (pkFull (knWord p q)).hairpin i j ∧
    (i + 1 = p → 390 ≤ (pkFull (knWord p q)).hairpin i j) ∧ (j = i + 4 → 540 ≤ (pkFull (knWord p q)).hairpin i j) ∧
    (j = i + 5 → 310 ≤ (pkFull (knWord p q)).hairpin i j) := by
  have hs : special (site (knWord p q)) i j = none := by
    cases hs : special (site (knWord p q)) i j with
    | none => rfl
    | some e =>
      exfalso
      obtain ⟨hj, hm⟩ := special_mem hs
      have key : Params.special.all (fun x => !decide (x.1.getD 0 .A = .G) || decide (x.1.getD 1 .A = .U)) = true := by decide +kernel
      have hk := List.all_eq_true.1 key _ hm
      obtain ⟨c, hc⟩ : ∃ c, j + 1 - i = c + 2 := ⟨j - 1 - i, by omega⟩
      rw [hc] at hk
      simp only [letters, List.getD_cons_zero, List.getD_cons_succ, kn_G h1, decide_true, Bool.not_true, Bool.false_or, decide_eq_true_eq] at hk
      exact kn_noU _ hk
  have e0 : (pkFull (knWord p q)).hairpin i j = hairpinE (site (knWord p q)) i j := rfl
  rw [e0, hairpin_plain hs, kn_G h1, kn_C h2]
  have hi := init_ge (l := j - (i + 1)) (by omega)
  have h4 : j = i + 5 → initiation Params.hairpin (j - (i + 1)) = 560 := fun h => by rw [show j - (i + 1) = 4 by omega]; decide +kernel
  have ht : terminal (ptype .G .C) = 0 := by decide
  by_cases hj : j = i + 4
  · rw [ite_eq_left hj, ht]; omega
  · rw [ite_eq_right hj]
    have key : allB (fun x => allB fun y => decide (x = .U) || decide (y = .U) || decide (y = .G) || decide (x = .C) ||
      (decide (-250 ≤ mismatch Params.mismatchH (ptype .G .C) x y) && (!decide (x = .A) || decide (-150 ≤ mismatch Params.mismatchH (ptype .G .C) x y)))) = true := by
      decide +kernel
    have hk := allB_spec (allB_spec key (site (knWord p q) (i + 1))) (site (knWord p q) (j - 1))
    have x1 : site (knWord p q) (i + 1) ≠ .C := by rw [site_kn]; split_ifs <;> first | omega | simp
    have y1 : site (knWord p q) (j - 1) ≠ .G := by unfold isC at h2; rw [site_kn]; split_ifs <;> first | omega | simp
    simp only [kn_noU, x1, y1, decide_false, Bool.false_or, Bool.and_eq_true, decide_eq_true_eq] at hk
    have hA : i + 1 = p → site (knWord p q) (i + 1) = .A := fun h => kn_A (Or.inl h)
    refine ⟨by omega, fun h => ?_, fun h => absurd h hj, fun h => by have := h4 h; omega⟩
    have := hk.2
    rw [hA h] at this ⊢
    simp only [decide_true, Bool.not_true, Bool.false_or, decide_eq_true_eq] at this
    omega

/-- Lower bounds for the hairpin loops of right pairs. -/
theorem hairpin_right {i j : Nat} (hij : i + 4 ≤ j) (h1 : isC p q i) (h2 : 2 * p + q + 3 ≤ j) (h3 : j ≤ 2 * p + 2 * q + 2) :
    (390 ≤ (pkFull (knWord p q)).hairpin i j ∨ (j = i + 5 ∧ 2 * p + q + 4 ≤ j ∧ 330 ≤ (pkFull (knWord p q)).hairpin i j)) ∧
    (j = i + 4 → 540 ≤ (pkFull (knWord p q)).hairpin i j) := by
  have e0 : (pkFull (knWord p q)).hairpin i j = hairpinE (site (knWord p q)) i j := rfl
  rw [e0]
  cases hs : special (site (knWord p q)) i j with
  | some e =>
    have hv : hairpinE (site (knWord p q)) i j = e := by unfold hairpinE; rw [hs]
    rw [hv]
    obtain ⟨hj, hm⟩ := special_mem hs
    have key : Params.special.all (fun x => !decide (x.1.getD 0 .A = .C) || decide (x.1.getD 1 .A = .U) || decide (x.1.getD 2 .A = .U) || decide (x.1.getD 3 .A = .U) ||
      ((Nat.beq x.1.length 5 && decide (540 ≤ x.2)) || (Nat.beq x.1.length 6 && decide (330 ≤ x.2) && decide (x.1.getD 4 .A = .G)))) = true := by decide +kernel
    have hk := List.all_eq_true.1 key _ hm
    obtain ⟨c, hc⟩ : ∃ c, j + 1 - i = c + 5 := ⟨j - 4 - i, by omega⟩
    simp only [length_letters] at hk
    rw [hc] at hk
    simp only [letters, List.getD_cons_zero, List.getD_cons_succ, kn_C h1, kn_noU, decide_true, decide_false, Bool.not_true, Bool.false_or, Bool.or_eq_true,
      Bool.and_eq_true, decide_eq_true_eq] at hk
    rcases hk with ⟨h5, h6⟩ | ⟨⟨h5, h6⟩, h7⟩
    · have h5 := Nat.eq_of_beq_eq_true h5
      exact ⟨Or.inl (by omega), fun _ => h6⟩
    · have h5 := Nat.eq_of_beq_eq_true h5
      refine ⟨Or.inr ⟨by omega, ?_, h6⟩, fun h => by omega⟩
      by_contra h8
      have : i + 1 + 1 + 1 + 1 = 2 * p + q + 2 := by omega
      rw [this, kn_A (Or.inr (Or.inr rfl))] at h7
      simp at h7
  | none =>
    rw [hairpin_plain hs, kn_C h1, kn_G' h2 h3]
    have hi := init_ge (l := j - (i + 1)) (by omega)
    have ht : terminal (ptype .C .G) = 0 := by decide
    by_cases hj : j = i + 4
    · rw [ite_eq_left hj, ht]; exact ⟨Or.inl (by omega), fun _ => by omega⟩
    · rw [ite_eq_right hj]
      have key : allB (fun x => allB fun y => decide (x = .U) || decide (y = .U) || decide (y = .C) || decide (x = .G) ||
        decide (-150 ≤ mismatch Params.mismatchH (ptype .C .G) x y)) = true := by decide +kernel
      have hk := allB_spec (allB_spec key (site (knWord p q) (i + 1))) (site (knWord p q) (j - 1))
      have x1 : site (knWord p q) (i + 1) ≠ .G := by unfold isC at h1; rw [site_kn]; split_ifs <;> first | omega | simp
      have y1 : site (knWord p q) (j - 1) ≠ .C := by rw [site_kn]; split_ifs <;> first | omega | simp
      simp only [kn_noU, x1, y1, decide_false, Bool.false_or, decide_eq_true_eq] at hk
      exact ⟨Or.inl (by omega), fun h => absurd h hj⟩

/-- Helices in the exterior loop. -/
theorem ext_kn {i j : Nat} (h : (pkFull (knWord p q)).pair i j = true) :
    (i < p → -170 ≤ (pkFull (knWord p q)).ext i j ∧ (0 < i → -160 ≤ (pkFull (knWord p q)).ext i j)) ∧
    (p ≤ i → -160 ≤ (pkFull (knWord p q)).ext i j ∧ (j = 2 * p + 2 * q + 2 → -50 ≤ (pkFull (knWord p q)).ext i j)) := by
  have e0 : (pkFull (knWord p q)).ext i j = extE true (knWord p q).length (site (knWord p q)) i j := rfl
  rw [e0, extE_eq, length_kn]
  have key : allB (fun x => allB fun y => (decide (-170 ≤ extV false true 1 x y) && (decide (-170 ≤ extV false false 1 x y) && (decide (-160 ≤ extV true true 1 x y) &&
    decide (-160 ≤ extV true false 1 x y)))) && ((decide (-160 ≤ extV true true 0 x y) && decide (-50 ≤ extV true false 0 x y)))) = true := by decide +kernel
  have hk := allB_spec (allB_spec key (site (knWord p q) (i - 1))) (site (knWord p q) (j + 1))
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hk
  obtain ⟨⟨k1, k2, k3, k4⟩, k5, k6⟩ := hk
  obtain ⟨h0, h | ⟨h1, h2, h3⟩⟩ := pair_kn.1 h
  · refine ⟨fun _ => ?_, fun h' => by omega⟩
    rw [kn_G h.1, kn_C h.2, show ptype .G .C = 1 from rfl]
    by_cases hi : 0 < i <;> by_cases hj : j + 1 < 2 * p + 2 * q + 3
    · rw [decide_eq_true hi, decide_eq_true hj]; exact ⟨by omega, fun _ => k3⟩
    · rw [decide_eq_true hi, decide_eq_false hj]; exact ⟨by omega, fun _ => k4⟩
    · rw [decide_eq_false hi, decide_eq_true hj]; exact ⟨k1, fun h => absurd h hi⟩
    · rw [decide_eq_false hi, decide_eq_false hj]; exact ⟨k2, fun h => absurd h hi⟩
  · refine ⟨fun h' => by unfold isC at h1; omega, fun _ => ?_⟩
    rw [kn_C h1, kn_G' h2 h3, show ptype .C .G = 0 from rfl, decide_eq_true (show 0 < i by unfold isC at h1; omega)]
    by_cases hj : j + 1 < 2 * p + 2 * q + 3
    · rw [decide_eq_true hj]; exact ⟨k5, fun h => by omega⟩
    · rw [decide_eq_false hj]; exact ⟨by omega, fun _ => k6⟩

/-! ## Helices -/

/-- The number of C's up to the site `j`. -/
def cUp (p q j : Nat) : Nat := if j ≤ p + q + 1 then j - p - (if j = p + q + 1 then 1 else 0) else j - p - 1

/-- The number of C's from the site `i` on. -/
def cFrom (p q i : Nat) : Nat := if i ≤ p then p + q else if i ≤ p + q + 1 then 2 * p + q + 1 - i + (if i = p + q + 1 then 0 else 0) else 2 * p + q + 2 - i

/-- Inside a pair there is at most one outermost pair. -/
theorem tops_kn {i : Nat} {z : SS} (hp : (pkFull (knWord p q)).pair i (i + z.size + 1) = true) (hok : (pkFull (knWord p q)).ok (i + 1) z = true) :
    (z.tops (i + 1)).length ≤ 1 := by
  match ht : z.tops (i + 1) with
  | [] => simp
  | [_] => simp
  | (k, u) :: (k', u') :: t =>
    exfalso
    have ho := Turner.SS.tops_ordered z _ k u k' u' t ht
    have m1 : (k, u) ∈ z.tops (i + 1) := by rw [ht]; simp
    have m2 : (k', u') ∈ z.tops (i + 1) := by rw [ht]; simp
    have r1 := z.tops_range _ _ _ m1
    have r2 := z.tops_range _ _ _ m2
    have c0 := (pair_kn.1 hp).2
    have c1 := (pair_kn.1 ((pkFull (knWord p q)).ok_tops z _ hok _ _ m1).1).2
    have c2 := (pair_kn.1 ((pkFull (knWord p q)).ok_tops z _ hok _ _ m2).1).2
    unfold isC at c0 c1 c2
    omega

/-- **Left helices**, bounded by the number of G's and by the number of all letters G and C that they can use. -/
theorem left_lower (hq : 5 ≤ q) : ∀ n (z : SS), z.size ≤ n → ∀ i, i < p → isC p q (i + z.size + 1) → i + 4 ≤ i + z.size + 1 → (pkFull (knWord p q)).ok (i + 1) z = true →
    720 - 330 * ((p - i : Nat) : Int) ≤ (pkFull (knWord p q)).arcE i z ∧
    1135 - 165 * (((p - i) + cUp p q (i + z.size + 1) : Nat) : Int) ≤ (pkFull (knWord p q)).arcE i z := by
  intro n
  induction n with
  | zero => intro z hz i _ _ h; omega
  | succ n ih =>
    intro z hz i hi hj h4 hok
    have hp : (pkFull (knWord p q)).pair i (i + z.size + 1) = true := pair_kn.2 ⟨h4, Or.inl ⟨hi, hj⟩⟩
    have hl := tops_kn hp hok
    match ht : z.tops (i + 1) with
    | [] =>
      rw [Loops.arcE_hairpin _ ht]
      have hh := hairpin_left h4 hi hj
      unfold isC at hj
      unfold cUp
      refine ⟨?_, ?_⟩
      · by_cases h1 : i + 1 = p
        · have := hh.2.1 h1; omega
        · have := hh.1; omega
      · split_ifs <;> omega
    | _ :: _ :: _ => rw [ht] at hl; simp at hl
    | [(k, u)] =>
      rw [Loops.arcE_interior _ ht]
      have hm : (k, u) ∈ z.tops (i + 1) := by rw [ht]; exact List.mem_cons_self ..
      have hr := z.tops_range _ _ _ hm
      obtain ⟨hq', hu⟩ := (pkFull (knWord p q)).ok_tops z _ hok _ _ hm
      have hI := interior_kn hp hq' (by omega) (by omega)
      obtain ⟨c4, c⟩ := pair_kn.1 hq'
      have hk : k < p ∧ isC p q (k + u.size + 1) := by unfold isC at *; omega
      have g := ih u (by omega) k hk.1 hk.2 c4 hu
      have hk2 := hk.2
      unfold isC at hj hk2
      have hc : cUp p q (k + u.size + 1) + 1 ≤ cUp p q (i + z.size + 1) := by unfold cUp; split_ifs <;> omega
      omega

/-- **Right helices.** -/
theorem right_lower (hp5 : 5 ≤ p) : ∀ n (z : SS), z.size ≤ n → ∀ i, isC p q i → 2 * p + q + 3 ≤ i + z.size + 1 → i + z.size + 1 ≤ 2 * p + 2 * q + 2 →
    i + 4 ≤ i + z.size + 1 → (pkFull (knWord p q)).ok (i + 1) z = true →
    720 - 330 * ((i + z.size + 1 - (2 * p + q + 2) : Nat) : Int) ≤ (pkFull (knWord p q)).arcE i z ∧
    1155 - 165 * ((cFrom p q i + (i + z.size + 1 - (2 * p + q + 2)) : Nat) : Int) ≤ (pkFull (knWord p q)).arcE i z := by
  intro n
  induction n with
  | zero => intro z hz i _ _ _ h; omega
  | succ n ih =>
    intro z hz i hi hj hj' h4 hok
    have hp : (pkFull (knWord p q)).pair i (i + z.size + 1) = true := pair_kn.2 ⟨h4, Or.inr ⟨hi, hj, hj'⟩⟩
    have hl := tops_kn hp hok
    match ht : z.tops (i + 1) with
    | [] =>
      rw [Loops.arcE_hairpin _ ht]
      obtain ⟨h1, h2⟩ := hairpin_right h4 hi hj hj'
      unfold isC at hi
      unfold cFrom
      refine ⟨?_, ?_⟩
      · rcases h1 with h1 | ⟨_, h1, h3⟩ <;> omega
      · by_cases a1 : i + z.size + 1 = i + 4
        · have := h2 a1; split_ifs <;> omega
        · rcases h1 with h1 | ⟨h0, h1, h3⟩ <;> split_ifs <;> omega
    | _ :: _ :: _ => rw [ht] at hl; simp at hl
    | [(k, u)] =>
      rw [Loops.arcE_interior _ ht]
      have hm : (k, u) ∈ z.tops (i + 1) := by rw [ht]; exact List.mem_cons_self ..
      have hr := z.tops_range _ _ _ hm
      obtain ⟨hq', hu⟩ := (pkFull (knWord p q)).ok_tops z _ hok _ _ hm
      have hI := interior_kn hp hq' (by omega) (by omega)
      obtain ⟨c4, c⟩ := pair_kn.1 hq'
      have hk : isC p q k ∧ 2 * p + q + 3 ≤ k + u.size + 1 := by unfold isC at *; omega
      have g := ih u (by omega) k hk.1 hk.2 (by omega) c4 hu
      have hk2 := hk.1
      unfold isC at hi hk2
      have hc : cFrom p q k + 1 ≤ cFrom p q i := by unfold cFrom; split_ifs <;> omega
      omega

/-! ## Pseudoknots -/

/-- A run of C's lies in one of the two blocks. -/
theorem block_C {m i : Nat} (hm : 1 ≤ m) (h : ∀ t, t < m → isC p q (i + t)) : (p + 1 ≤ i ∧ i + m ≤ p + q + 1) ∨ (p + q + 2 ≤ i ∧ i + m ≤ 2 * p + q + 2) := by
  have h0 := h 0 (by omega)
  have h1 := h (m - 1) (by omega)
  by_cases hs : i ≤ p + q + 1 ∧ p + q + 1 < i + m
  · have := h (p + q + 1 - i) (by omega)
    unfold isC at *; omega
  · unfold isC at *; omega

theorem stack_lower : ∀ m i j, (pkFull (knWord p q)).stemOK m i j = true → -330 * ((m - 1 : Nat) : Int) ≤ (pkFull (knWord p q)).stackE m i j
  | 0, _, _, _ => by simp [KLoops.stackE]
  | 1, _, _, _ => by simp [KLoops.stackE]
  | m + 2, i, j, h => by
    simp only [KLoops.stemOK, Bool.and_eq_true] at h
    have h1 := stack_lower (m + 1) (i + 1) (j - 1) (by simp only [KLoops.stemOK, Bool.and_eq_true]; exact h.2)
    have h0 := (pair_kn.1 h.1).1
    have h2 := interior_kn h.1 h.2.1 (by omega) (by omega)
    simp only [KLoops.stackE]
    push_cast at h1 ⊢
    omega

/-- Lower bound for every pseudoknot of the word, by its numbers of pairs and of unpaired sites. -/
theorem knot_lower {i : Nat} {k : Knot} (h : (pkFull (knWord p q)).knotOK i k = true) :
    1640 + 10 * ((k.l₁ + k.l₂ + k.l₃ : Nat) : Int) - 330 * ((k.a + k.b : Nat) : Int) ≤ (pkFull (knWord p q)).knotE i k := by
  simp only [KLoops.knotOK, Bool.and_eq_true] at h
  have ha := Nat.le_of_ble_eq_true h.1.1.1
  have hb := Nat.le_of_ble_eq_true h.1.1.2
  have s1 := stack_lower _ _ _ h.1.2
  have s2 := stack_lower _ _ _ h.2
  have t : ∀ i j, 0 ≤ (pkFull (knWord p q)).term i j := fun i j => (terminal_range _).1
  have t1 := t i (k.e i)
  have t2 := t (i + (k.a - 1)) (k.e i - (k.a - 1))
  have t3 := t (k.s i) (k.j i)
  have t4 := t (k.s i + (k.b - 1)) (k.j i - (k.b - 1))
  have i1 : (pkFull (knWord p q)).knotInit = 980 := rfl
  have i2 : (pkFull (knWord p q)).knotUnp = 10 := rfl
  simp only [KLoops.knotE, KLoops.stemE, i1, i2, Int.ofNat_eq_natCast]
  push_cast at s1 s2 ⊢
  omega

/-! ## All structures of the word -/

/-- No pairs are left behind the first G of the last block. -/
theorem forest_end (S : PS) : ∀ i, 2 * p + q + 3 ≤ i → (pkFull (knWord p q)).okPK i S = true → (pkFull (knWord p q)).forestPK i S = 0 := by
  induction S with
  | nil => intro i _ _; rfl
  | dot r ih => intro i h1 h2; exact ih (i + 1) (by omega) h2
  | arc x r _ =>
    intro i h1 h2
    simp only [KLoops.okPK, Bool.and_eq_true] at h2
    have := (pair_kn.1 h2.1.1).2; unfold isC at this; omega
  | knot k r _ =>
    intro i h1 h2
    simp only [KLoops.okPK, KLoops.knotOK, Bool.and_eq_true] at h2
    have ha := Nat.le_of_ble_eq_true h2.1.1.1.1
    have := (pair_kn.1 (by simpa using KLoops.stemOK_iff.1 h2.1.1.2 0 (by omega))).2; unfold isC at this; omega

/-- Structures without the first block: nothing, or a right helix or pseudoknot. -/
theorem forest_right (hp5 : 5 ≤ p) (S : PS) : ∀ i, p ≤ i → i + S.size = 2 * p + 2 * q + 3 → (pkFull (knWord p q)).okPK i S = true →
    0 ≤ (pkFull (knWord p q)).forestPK i S ∨ (670 - 330 * (q : Int) ≤ (pkFull (knWord p q)).forestPK i S ∧
      1105 - 165 * ((cFrom p q i + q : Nat) : Int) ≤ (pkFull (knWord p q)).forestPK i S) := by
  induction S with
  | nil => intro i _ _ _; left; simp [KLoops.forestPK]
  | dot r ih =>
    intro i h1 hn h2
    simp only [PS.size] at hn
    have hc : cFrom p q (i + 1) ≤ cFrom p q i := by unfold cFrom; split_ifs <;> omega
    have := ih (i + 1) (by omega) (by omega) h2
    simp only [KLoops.forestPK]
    omega
  | arc x r _ =>
    intro i h1 hn h2
    simp only [PS.size] at hn
    simp only [KLoops.okPK, Bool.and_eq_true] at h2
    obtain ⟨⟨hp, hx⟩, hr⟩ := h2
    obtain ⟨c4, c⟩ := pair_kn.1 hp
    obtain ⟨c1, c2, c3⟩ := c.resolve_left (by omega)
    have e := (ext_kn hp).2 h1
    have g := right_lower hp5 _ x (Nat.le_refl _) i c1 c2 c3 c4 hx
    have f := forest_end r (i + x.size + 2) (by omega) hr
    right
    simp only [KLoops.forestPK, f]
    by_cases hj : i + x.size + 1 = 2 * p + 2 * q + 2
    · have := e.2 hj; omega
    · have := e.1; omega
  | knot k r _ =>
    intro i h1 hn h2
    simp only [PS.size] at hn
    simp only [KLoops.okPK, Bool.and_eq_true] at h2
    obtain ⟨hk, hr⟩ := h2
    have hl := knot_lower hk
    simp only [KLoops.knotOK, Bool.and_eq_true] at hk
    have ha := Nat.le_of_ble_eq_true hk.1.1.1
    have hb := Nat.le_of_ble_eq_true hk.1.1.2
    have s1 := KLoops.stemOK_iff.1 hk.1.2
    have s2 := KLoops.stemOK_iff.1 hk.2
    have e1 : k.e i = i + k.a + k.l₁ + k.b + k.l₂ + k.a - 1 := rfl
    have e2 : k.s i = i + k.a + k.l₁ := rfl
    have e3 : k.j i = i + k.size - 1 := rfl
    have e4 : k.size = 2 * k.a + 2 * k.b + k.l₁ + k.l₂ + k.l₃ := rfl
    have c1 : ∀ t, t < k.a → isC p q (i + t) ∧ 2 * p + q + 3 ≤ k.e i - t ∧ k.e i - t ≤ 2 * p + 2 * q + 2 := fun t ht =>
      (pair_kn.1 (s1 t ht)).2.resolve_left (by omega)
    have c2 : ∀ t, t < k.b → isC p q (k.s i + t) ∧ 2 * p + q + 3 ≤ k.j i - t ∧ k.j i - t ≤ 2 * p + 2 * q + 2 := fun t ht =>
      (pair_kn.1 (s2 t ht)).2.resolve_left (by omega)
    have b1 := block_C ha fun t ht => (c1 t ht).1
    have b2 := block_C hb fun t ht => (c2 t ht).1
    have d1 := (c1 (k.a - 1) (by omega)).2
    have d2 := (c2 0 (by omega)).2
    have f := forest_end r (i + k.size) (by omega) hr
    have hab : k.a + k.b ≤ q := by omega
    have hc : k.a + k.b ≤ cFrom p q i := by unfold cFrom; split_ifs <;> omega
    right
    simp only [KLoops.forestPK, f]
    omega

/-- **Every structure except the target** costs at least 340 more. -/
theorem forest_all (hp5 : 5 ≤ p) (hq5 : 5 ≤ q) (S : PS) : ∀ i, i + S.size = 2 * p + 2 * q + 3 → (pkFull (knWord p q)).okPK i S = true →
    (i = 0 ∧ S = knTarget p q) ∨ 2010 - 330 * ((p + q : Nat) : Int) ≤ (pkFull (knWord p q)).forestPK i S := by
  -- everything to the right of the first block
  have hright : ∀ S i, p ≤ i → i + PS.size S = 2 * p + 2 * q + 3 → (pkFull (knWord p q)).okPK i S = true →
      2010 - 330 * ((p + q : Nat) : Int) ≤ (pkFull (knWord p q)).forestPK i S := fun S i h1 h2 h3 => by
    rcases forest_right hp5 S i h1 h2 h3 with h | h <;> omega
  -- a left helix or left pseudoknot followed by anything
  have hleft : ∀ (i j : Nat) (r : PS) (E : Int), i < p → isC p q j → j + 1 + r.size = 2 * p + 2 * q + 3 → (pkFull (knWord p q)).okPK (j + 1) r = true →
      550 - 330 * ((p - i : Nat) : Int) ≤ E → (0 < i → 560 - 330 * ((p - i : Nat) : Int) ≤ E) → 965 - 165 * (((p - i) + cUp p q j : Nat) : Int) ≤ E →
      2010 - 330 * ((p + q : Nat) : Int) ≤ E + (pkFull (knWord p q)).forestPK (j + 1) r := by
    intro i j r E hi hj hn hr h1 h1' h2
    unfold isC at hj
    have hc : cUp p q j + cFrom p q (j + 1) ≤ p + q := by unfold cUp cFrom; split_ifs <;> omega
    rcases forest_right hp5 r (j + 1) (by omega) hn hr with h | h <;> omega
  induction S with
  | nil => intro i _ _; right; simp only [KLoops.forestPK]; omega
  | dot r ih =>
    intro i hn h
    simp only [PS.size] at hn
    right
    rcases ih (i + 1) (by omega) h with ⟨h0, _⟩ | h0
    · omega
    · exact h0
  | arc x r _ =>
    intro i hn h
    right
    by_cases hi : p ≤ i
    · exact hright _ i hi hn h
    · simp only [PS.size] at hn
      simp only [KLoops.okPK, Bool.and_eq_true] at h
      obtain ⟨⟨hp, hx⟩, hr⟩ := h
      obtain ⟨c4, c⟩ := pair_kn.1 hp
      have c := c.resolve_right (by unfold isC; omega)
      have e := (ext_kn hp).1 c.1
      have g := left_lower hq5 _ x (Nat.le_refl _) i c.1 c.2 c4 hx
      rw [show i + x.size + 2 = i + x.size + 1 + 1 by omega] at hr
      have := hleft i (i + x.size + 1) r ((pkFull (knWord p q)).ext i (i + x.size + 1) + (pkFull (knWord p q)).arcE i x) c.1 c.2 (by omega) hr
        (by have := e.1; omega) (fun h0 => by have := e.2 h0; omega) (by have := e.1; omega)
      simp only [KLoops.forestPK]
      rwa [show i + x.size + 2 = i + x.size + 1 + 1 by omega]
  | knot k r _ =>
    intro i hn h
    by_cases hi : p ≤ i
    · exact Or.inr (hright _ i hi hn h)
    · simp only [PS.size] at hn
      simp only [KLoops.okPK, Bool.and_eq_true] at h
      obtain ⟨hk, hr⟩ := h
      have hl := knot_lower hk
      simp only [KLoops.knotOK, Bool.and_eq_true] at hk
      have ha := Nat.le_of_ble_eq_true hk.1.1.1
      have hb := Nat.le_of_ble_eq_true hk.1.1.2
      have s1 := KLoops.stemOK_iff.1 hk.1.2
      have s2 := KLoops.stemOK_iff.1 hk.2
      have e1 : k.e i = i + k.a + k.l₁ + k.b + k.l₂ + k.a - 1 := rfl
      have e2 : k.s i = i + k.a + k.l₁ := rfl
      have e3 : k.j i = i + k.size - 1 := rfl
      have e4 : k.size = 2 * k.a + 2 * k.b + k.l₁ + k.l₂ + k.l₃ := rfl
      have p1 := (pair_kn.1 (s1 0 (by omega))).2
      have hC : isC p q (k.e i) := by unfold isC at *; omega
      -- the first stem joins the first block and C's
      have c1 : ∀ t, t < k.a → i + t < p ∧ isC p q (k.e i - t) := fun t ht => by
        have := (pair_kn.1 (s1 t ht)).2
        unfold isC at *; omega
      have q1 := (c1 (k.a - 1) (by omega)).1
      have b1 := block_C (m := k.a) (i := k.e i - (k.a - 1)) ha fun t ht => by
        have := (c1 (k.a - 1 - t) (by omega)).2
        rwa [show k.e i - (k.a - 1 - t) = k.e i - (k.a - 1) + t by omega] at this
      have p2 := (pair_kn.1 (s2 0 (by omega))).2
      by_cases hs : k.s i < p
      · -- both stems start in the first block
        right
        have hJ : isC p q (k.j i) := by unfold isC at *; omega
        have c2 : ∀ t, t < k.b → k.s i + t < p ∧ isC p q (k.j i - t) := fun t ht => by
          have := (pair_kn.1 (s2 t ht)).2
          unfold isC at *; omega
        have q2 := (c2 (k.b - 1) (by omega)).1
        have b2 := block_C (m := k.b) (i := k.j i - (k.b - 1)) hb fun t ht => by
          have := (c2 (k.b - 1 - t) (by omega)).2
          rwa [show k.j i - (k.b - 1 - t) = k.j i - (k.b - 1) + t by omega] at this
        have h1 : k.a + k.b ≤ p - i := by omega
        have h2 : k.a + k.b ≤ cUp p q (k.j i) := by unfold cUp; split_ifs <;> omega
        have hj : k.j i + 1 = i + k.size := by omega
        rw [← hj] at hr
        have := hleft i (k.j i) r ((pkFull (knWord p q)).knotE i k) (by omega) hJ (by omega) hr (by omega) (fun _ => by omega) (by omega)
        simp only [KLoops.forestPK]
        rwa [← hj]
      · -- the second stem joins C's and the last block
        have c2 : ∀ t, t < k.b → isC p q (k.s i + t) ∧ 2 * p + q + 3 ≤ k.j i - t ∧ k.j i - t ≤ 2 * p + 2 * q + 2 := fun t ht => by
          have := (pair_kn.1 (s2 t ht)).2
          unfold isC at *; omega
        have b2 := block_C hb fun t ht => (c2 t ht).1
        have d1 := (c2 (k.b - 1) (by omega)).2
        have d2 := (c2 0 (by omega)).2
        have f := forest_end r (i + k.size) (by omega) hr
        by_cases hab : k.a + k.b = p + q
        · -- all G's are paired: this is the target
          left
          have hap : k.a = p ∧ k.b = q := by omega
          refine ⟨by omega, ?_⟩
          have hk' : k = knShape p q := by
            have : k.l₁ = 1 ∧ k.l₂ = 1 ∧ k.l₃ = 1 := by omega
            cases k
            simp only at hap this
            simp only [knShape, Knot.mk.injEq]
            omega
          have hr0 : r.size = 0 := by omega
          have hrn : r = .nil := by
            cases r with
            | nil => rfl
            | dot r => simp [PS.size] at hr0
            | arc x r => simp [PS.size] at hr0
            | knot k'' r' =>
              simp only [KLoops.okPK, Bool.and_eq_true] at hr
              have := knot_pos hr.1
              simp only [PS.size] at hr0; omega
          rw [hk', hrn]; rfl
        · right
          simp only [KLoops.forestPK, f]
          omega

/-! ## The target -/

theorem stack_exact {i j : Nat} (h1 : (pkFull (knWord p q)).pair i j = true) (h2 : (pkFull (knWord p q)).pair (i + 1) (j - 1) = true) :
    (pkFull (knWord p q)).interior i j (i + 1) (j - 1) = -330 := by
  obtain ⟨h0, h1⟩ := pair_kn.1 h1
  obtain ⟨_, h2⟩ := pair_kn.1 h2
  change interiorE (site (knWord p q)) i j (i + 1) (j - 1) = _
  rw [interiorE_stack _ rfl (by omega)]
  rcases h1 with ⟨a1, a2⟩ | ⟨a1, a2, a3⟩
  · have hk : i + 1 < p ∧ isC p q (j - 1) := by unfold isC at *; omega
    rw [kn_G a1, kn_C a2, kn_G hk.1, kn_C hk.2]; decide +kernel
  · have hk : isC p q (i + 1) ∧ 2 * p + q + 3 ≤ j - 1 := by unfold isC at *; omega
    rw [kn_C a1, kn_G' a2 a3, kn_C hk.1, kn_G' hk.2 (by omega)]; decide +kernel

theorem stackE_exact : ∀ m i j, (pkFull (knWord p q)).stemOK m i j = true → (pkFull (knWord p q)).stackE m i j = -330 * ((m - 1 : Nat) : Int)
  | 0, _, _, _ => by simp [KLoops.stackE]
  | 1, _, _, _ => by simp [KLoops.stackE]
  | m + 2, i, j, h => by
    simp only [KLoops.stemOK, Bool.and_eq_true] at h
    have h1 := stackE_exact (m + 1) (i + 1) (j - 1) (by simp only [KLoops.stemOK, Bool.and_eq_true]; exact h.2)
    simp only [KLoops.stackE, stack_exact h.1 h.2.1, h1]
    push_cast; omega

/-- Energy of a pseudoknot of the word that consists of G-C pairs only. -/
theorem knot_exact {i : Nat} {k : Knot} (h : (pkFull (knWord p q)).knotOK i k = true) :
    (pkFull (knWord p q)).knotE i k = 1640 + 10 * ((k.l₁ + k.l₂ + k.l₃ : Nat) : Int) - 330 * ((k.a + k.b : Nat) : Int) := by
  simp only [KLoops.knotOK, Bool.and_eq_true] at h
  have ha := Nat.le_of_ble_eq_true h.1.1.1
  have hb := Nat.le_of_ble_eq_true h.1.1.2
  have t : ∀ i j, (pkFull (knWord p q)).pair i j = true → (pkFull (knWord p q)).term i j = 0 := fun i j hp => by
    change terminal (ptype (site (knWord p q) i) (site (knWord p q) j)) = 0
    obtain ⟨_, ⟨a1, a2⟩ | ⟨a1, a2, a3⟩⟩ := pair_kn.1 hp
    · rw [kn_G a1, kn_C a2]; decide
    · rw [kn_C a1, kn_G' a2 a3]; decide
  have s1 := KLoops.stemOK_iff.1 h.1.2
  have s2 := KLoops.stemOK_iff.1 h.2
  have i1 : (pkFull (knWord p q)).knotInit = 980 := rfl
  have i2 : (pkFull (knWord p q)).knotUnp = 10 := rfl
  simp only [KLoops.knotE, KLoops.stemE, i1, i2, Int.ofNat_eq_natCast, stackE_exact _ _ _ h.1.2, stackE_exact _ _ _ h.2,
    t _ _ (by simpa using s1 0 (by omega)), t _ _ (by simpa using s2 0 (by omega)), t _ _ (s1 (k.a - 1) (by omega)), t _ _ (s2 (k.b - 1) (by omega))]
  push_cast; omega

theorem ok_target (hp : 1 ≤ p) (hq : 1 ≤ q) (h3 : 3 ≤ p + q) : (pkFull (knWord p q)).knotOK 0 (knShape p q) = true := by
  simp only [KLoops.knotOK, Bool.and_eq_true, KLoops.stemOK_iff]
  refine ⟨⟨⟨Nat.ble_eq_true_of_le hp, Nat.ble_eq_true_of_le hq⟩, fun t ht => ?_⟩, fun t ht => ?_⟩ <;>
    simp only [knShape, Knot.e, Knot.s, Knot.j, Knot.size] at ht ⊢ <;> refine pair_kn.2 ⟨by omega, ?_⟩ <;> unfold isC <;> omega

/-- **An infinite family of designed H-type pseudoknots.**  For all `p, q ≥ 5` the pseudoknot with stems of `p` and `q` pairs and three loops of one site is the unique optimum of
`Gᵖ A C^q A Cᵖ A G^q` among all noncrossing structures and all structures with H-type pseudoknots.  The energy is `1670 - 330 (p + q)`, and the gap is exactly 340 for all
sizes. -/
theorem knot_family (hp : 5 ≤ p) (hq : 5 ≤ q) : pkEnergy (knWord p q) (knTarget p q) = 1670 - 330 * ((p + q : Nat) : Int) ∧
    PKUniqueMFE (knWord p q) (knTarget p q) 340 ∧ ¬ PKUniqueMFE (knWord p q) (knTarget p q) 341 := by
  have hok := ok_target (p := p) (q := q) (by omega) (by omega) (by omega)
  have hE : pkEnergy (knWord p q) (knTarget p q) = 1670 - 330 * ((p + q : Nat) : Int) := by
    change (pkFull (knWord p q)).knotE 0 (knShape p q) + 0 = _
    rw [knot_exact hok]; simp only [knShape]; push_cast; omega
  have hc : PKCompat (knWord p q) (knTarget p q) := by
    refine ⟨by rw [length_kn]; simp only [knTarget, knShape, PS.size, Knot.size], ?_⟩
    simp only [knTarget, KLoops.okPK, hok, Bool.and_true]
  refine ⟨hE, ⟨by decide, hc, fun S hS hne => ?_⟩, fun h => ?_⟩
  · have h1 := (forest_all hp hq S 0 (by rw [Nat.zero_add, hS.1, length_kn]) hS.2).resolve_left fun h => hne h.2
    change pkEnergy _ _ + 340 ≤ (pkFull (knWord p q)).forestPK 0 S
    rw [hE]; omega
  · -- the target without the outermost pair of the first stem
    have hr : (pkFull (knWord p q)).knotOK 1 ⟨p - 1, 1, q, 1, 2⟩ = true := by
      simp only [KLoops.knotOK, Bool.and_eq_true, KLoops.stemOK_iff]
      refine ⟨⟨⟨Nat.ble_eq_true_of_le (by omega), Nat.ble_eq_true_of_le (by omega)⟩, fun t ht => ?_⟩, fun t ht => ?_⟩ <;>
        simp only [Knot.e, Knot.s, Knot.j, Knot.size] at ht ⊢ <;> refine pair_kn.2 ⟨by omega, ?_⟩ <;> unfold isC <;> omega
    have hc' : PKCompat (knWord p q) (.dot (.knot ⟨p - 1, 1, q, 1, 2⟩ .nil)) := by
      refine ⟨by rw [length_kn]; simp only [PS.size, Knot.size]; omega, ?_⟩
      simp only [KLoops.okPK, Nat.zero_add, hr, Bool.and_true]
    have h1 := h.2.2 _ hc' (by simp [knTarget])
    change pkEnergy _ _ + 341 ≤ (pkFull (knWord p q)).knotE 1 ⟨p - 1, 1, q, 1, 2⟩ + 0 at h1
    rw [hE, knot_exact hr] at h1
    simp only at h1
    push_cast at h1
    omega

/-- The symmetric case, and the statement about designability. -/
theorem knot_family_designable (hp : 5 ≤ p) (hq : 5 ≤ q) : PKDesignable (.knot ⟨p, 1, q, 1, 1⟩ .nil) ∧ PKDesignable (.knot ⟨p, 1, p, 1, 1⟩ .nil) :=
  ⟨⟨_, _, (knot_family hp hq).2.1⟩, ⟨_, _, (knot_family hp hp).2.1⟩⟩

end
end Pseudoknots
