/-
Local changes in the exterior loop, and what they imply for all words and for targets of every size.

* `bulge_undesignable`, `bulge_undesignable_mirror`: an outermost stem of two pairs followed by a bulge of at least seven
  sites excludes a Full Turner 2004 design, whatever stands inside and outside.
* `blunt_bulge_undesignable`, `blunt_bulge_undesignable_mirror`: if the stem closes the whole word, three sites on the 5' side or
  two sites on the 3' side are enough.
* `gap_le_stacked`, `gap_le_blunt`: ceilings for the gap of all words.
Author: Pomirleanu Vlad-Andrei
-/
import FullTurner.ZukerSound
import Turner.Inflate
namespace FullTurner
open Turner (Base SS site legalGU dots stem size_dots tops_dots size_stem)

/-! ## Concatenation -/

namespace Loops
variable (L : Loops)

theorem ok_append (S T : SS) : ∀ i, L.ok i (S.append T) = (L.ok i S && L.ok (i + S.size) T) := by
  induction S with
  | nil => intro i; simp [SS.append, ok, SS.size]
  | dot r ih => intro i; simp only [SS.append, ok, ih, SS.size]; rw [show i + 1 + r.size = i + (r.size + 1) by omega]
  | arc x r _ ihr =>
    intro i
    simp only [SS.append, ok, ihr, SS.size, Bool.and_assoc]
    rw [show i + x.size + 2 + r.size = i + (x.size + r.size + 2) by omega]

theorem forestE_append (c : Ctx) (S T : SS) : ∀ i, L.forestE c i (S.append T) = L.forestE c i S + L.forestE c (i + S.size) T := by
  induction S with
  | nil => intro i; simp [SS.append, forestE, SS.size]
  | dot r ih =>
    intro i
    simp only [SS.append, forestE, ih, SS.size]
    rw [show i + 1 + r.size = i + (r.size + 1) by omega]; omega
  | arc x r _ ihr =>
    intro i
    simp only [SS.append, forestE, ihr, SS.size]
    rw [show i + x.size + 2 + r.size = i + (x.size + r.size + 2) by omega]; omega

theorem ok_dots (n : Nat) : ∀ i, L.ok i (dots n) = true := by
  induction n with
  | zero => intro i; rfl
  | succ n ih => intro i; exact ih (i + 1)

theorem forestE_dots (c : Ctx) (h : c.u = 0) (n : Nat) : ∀ i, L.forestE c i (dots n) = 0 := by
  induction n with
  | zero => intro i; rfl
  | succ n ih => intro i; simp only [dots, forestE, ih (i + 1), h]; rfl

theorem arcE_stack (i : Nat) (y : SS) :
    L.arcE i (.arc y .nil) = L.interior i (i + y.size + 3) (i + 1) (i + y.size + 2) + L.arcE (i + 1) y := by
  have h : (SS.arc y .nil).tops (i + 1) = [(i + 1, y)] := by simp [SS.tops]
  rw [L.arcE_interior h]
  simp only [SS.size, Nat.add_zero]
  rw [show i + (y.size + 2) + 1 = i + y.size + 3 by omega, show i + 1 + y.size + 1 = i + y.size + 2 by omega]

/-- One inner pair, with `a` sites before it and `b` sites after it. -/
theorem arcE_single (i a b : Nat) (y : SS) : L.arcE i ((dots a).append (.arc y (dots b))) =
    L.interior i (i + a + y.size + b + 3) (i + 1 + a) (i + a + y.size + 2) + L.arcE (i + 1 + a) y := by
  have h : ((dots a).append (.arc y (dots b))).tops (i + 1) = [(i + 1 + a, y)] := by
    rw [Turner.tops_append]; simp [SS.tops]
  rw [L.arcE_interior h]
  simp only [SS.size_append, size_dots, SS.size]
  rw [show i + (a + (y.size + b + 2)) + 1 = i + a + y.size + b + 3 by omega,
    show i + 1 + a + y.size + 1 = i + a + y.size + 2 by omega]

/-- Replacing one segment of the exterior loop changes the energy by the difference of the segments. -/
theorem replace_spec {L : Loops} {n : Nat} {A P P' B : SS} (hT : L.Compat n (A.append (P.append B)))
    (hs : P'.size = P.size) (hok : L.ok A.size P' = true) : L.Compat n (A.append (P'.append B)) ∧
    L.energy (A.append (P'.append B)) - L.energy (A.append (P.append B)) =
      L.forestE L.extCtx A.size P' - L.forestE L.extCtx A.size P := by
  have h := hT.2
  simp only [ok_append, Bool.and_eq_true, Nat.zero_add] at h
  refine ⟨⟨by rw [← hT.1]; simp [hs], ?_⟩, ?_⟩
  · simp only [ok_append, Bool.and_eq_true, Nat.zero_add]
    exact ⟨h.1, hok, by rw [hs]; exact h.2.2⟩
  · simp only [energy_forest, forestE_append, hs, Nat.zero_add]; omega

theorem unique_replace {L : Loops} {n : Nat} {A P P' B : SS} {g : Int} (h : L.Unique n (A.append (P.append B)) g)
    (hs : P'.size = P.size) (hne : P' ≠ P) (hok : L.ok A.size P' = true) :
    L.forestE L.extCtx A.size P + g ≤ L.forestE L.extCtx A.size P' := by
  obtain ⟨h1, h2⟩ := replace_spec h.2.1 hs hok
  have := h.2.2 _ h1 fun e => hne (Turner.SS.append_inj_right B hs (Turner.SS.append_inj A e))
  omega

end Loops

/-! ## Bounds for loop energies -/

theorem logExt_nonneg (l : Nat) : 0 ≤ logExt l := Int.natCast_nonneg _

/-- Loop initiation is at least `c` from `lo` sites on, if this holds in the table. -/
theorem le_initiation {t : List Int} {c : Int} {lo : Nat}
    (h : Turner.allFrom (fun l => decide (c ≤ t.getD l 0)) (31 - lo) lo = true) (h30 : c ≤ t.getD 30 0) {l : Nat} (hl : lo ≤ l) :
    c ≤ initiation t l := by
  unfold initiation
  split
  · exact of_decide_eq_true (Turner.allFrom_spec h l hl (by omega))
  · have := logExt_nonneg l; omega

theorem terminal_nonneg (t : Nat) : 0 ≤ terminal t := by unfold terminal Params.terminalAU; split <;> decide

/-- Energy of a helix in the exterior loop, by the presence of a left and of a right neighbour. -/
def extV (l r : Bool) (t : Nat) (a c : Base) : Int :=
  terminal t + if l then (if r then mismatch Params.mismatchExt t a c else table1 Params.dangle5 t (letter a))
    else if r then table1 Params.dangle3 t (letter c) else 0

theorem extE_eq (n : Nat) (f : Nat → Base) (i j : Nat) :
    extE true n f i j = extV (decide (0 < i)) (decide (j + 1 < n)) (ptype (f i) (f j)) (f (i - 1)) (f (j + 1)) := by
  unfold extE extV
  by_cases h1 : 0 < i <;> by_cases h2 : j + 1 < n <;> simp [h1, h2]

/-- `extV` for all neighbours is at least this value, by pair type. -/
def extMin (t : Nat) : Int := [-160, -170, -60, -50, -70, -50].getD t 0

theorem extMin_le (l r : Bool) (a c x y : Base) (h : legalGU x y = true) : extMin (ptype x y) ≤ extV l r (ptype x y) a c := by
  have key : allPair (fun x y => allB fun a => allB fun c =>
      decide (extMin (ptype x y) ≤ extV false false (ptype x y) a c) && decide (extMin (ptype x y) ≤ extV false true (ptype x y) a c) &&
      decide (extMin (ptype x y) ≤ extV true false (ptype x y) a c) && decide (extMin (ptype x y) ≤ extV true true (ptype x y) a c)) = true := by
    decide +kernel
  have := allB_spec (allB_spec (allPair_spec key h) a) c
  simp only [Bool.and_eq_true, decide_eq_true_eq] at this
  cases l <;> cases r <;> simp only [this]

theorem interiorE_stack (f : Nat → Base) {i j k l : Nat} (hk : k = i + 1) (hl : j = l + 1) :
    interiorE f i j k l = table1 Params.stack (ptype (f i) (f j)) (ptype (f l) (f k)) := by
  unfold interiorE
  rw [show k - (i + 1) = 0 by omega, show j - (l + 1) = 0 by omega]; rfl

theorem interiorE_bulge_left (f : Nat → Base) {i j k l b : Nat} (hb : 2 ≤ b) (hk : k = i + 1 + b) (hl : j = l + 1) :
    interiorE f i j k l = initiation Params.bulge b + terminal (ptype (f i) (f j)) + terminal (ptype (f l) (f k)) := by
  unfold interiorE
  obtain ⟨c, rfl⟩ : ∃ c, b = c + 2 := ⟨b - 2, by omega⟩
  rw [show k - (i + 1) = c + 2 by omega, show j - (l + 1) = 0 by omega]; rfl

theorem interiorE_bulge_right (f : Nat → Base) {i j k l b : Nat} (hb : 2 ≤ b) (hk : k = i + 1) (hl : j = l + 1 + b) :
    interiorE f i j k l = initiation Params.bulge b + terminal (ptype (f i) (f j)) + terminal (ptype (f l) (f k)) := by
  unfold interiorE
  obtain ⟨c, rfl⟩ : ∃ c, b = c + 2 := ⟨b - 2, by omega⟩
  rw [show k - (i + 1) = 0 by omega, show j - (l + 1) = c + 2 by omega]; rfl

/-! ## Opening an outermost stacked pair -/

/-- Cost of opening an outermost pair `(a, a')` that is stacked on `(b, b')`; `l`, `r` are the neighbours outside. -/
theorem fray_cost (hl hr : Bool) (l r a a' b b' : Base) (h1 : legalGU a a' = true) (h2 : legalGU b b' = true) :
    extV true true (ptype b b') a a' ≤ extV hl hr (ptype a a') l r + table1 Params.stack (ptype a a') (ptype b' b) +
      if hl || hr then 410 else 240 := by
  have key : allPair (fun a a' => allPair fun b b' => allB fun l => allB fun r =>
      decide (extV true true (ptype b b') a a' ≤ extV false false (ptype a a') l r + table1 Params.stack (ptype a a') (ptype b' b) + 240) &&
      decide (extV true true (ptype b b') a a' ≤ extV false true (ptype a a') l r + table1 Params.stack (ptype a a') (ptype b' b) + 410) &&
      decide (extV true true (ptype b b') a a' ≤ extV true false (ptype a a') l r + table1 Params.stack (ptype a a') (ptype b' b) + 410) &&
      decide (extV true true (ptype b b') a a' ≤ extV true true (ptype a a') l r + table1 Params.stack (ptype a a') (ptype b' b) + 410)) = true := by
    decide +kernel
  have := allB_spec (allB_spec (allPair_spec (allPair_spec key h1) h2) l) r
  simp only [Bool.and_eq_true, decide_eq_true_eq] at this
  cases hl <;> cases hr <;> simp [this]

section
variable {w : List Base}

theorem pair_spec {d2 : Bool} {i j : Nat} (h : (loopsOf d2 w).pair i j = true) :
    i + 4 ≤ j ∧ legalGU (site w i) (site w j) = true := by simpa [loopsOf] using h

/-- The structure with the outermost pair of a stem opened, and its cost. -/
theorem fray_spec (A B x : SS) (hT : Compat w (A.append ((stem 2 x).append B))) :
    Compat w (A.append ((SS.dot (.arc x (.dot .nil))).append B)) ∧
    (full w).energy (A.append ((SS.dot (.arc x (.dot .nil))).append B)) ≤ (full w).energy (A.append ((stem 2 x).append B)) +
      if A.size = 0 ∧ B.size = 0 then 240 else 410 := by
  have h := hT.2
  simp only [Loops.ok_append, Bool.and_eq_true, stem, Loops.ok, Bool.and_true, Nat.zero_add] at h
  obtain ⟨-, ⟨h1, h2, h3⟩, -⟩ := h
  obtain ⟨hc, he⟩ := Loops.replace_spec (P' := .dot (.arc x (.dot .nil))) hT (by simp [stem, SS.size])
    (by simp only [Loops.ok, Bool.and_true, Bool.and_eq_true]; exact ⟨h2, h3⟩)
  refine ⟨hc, ?_⟩
  have hn := hT.1
  simp only [SS.size_append, stem, SS.size, Nat.add_zero] at hn h1 h2
  simp only [stem, Loops.forestE, Loops.arcE_stack, SS.size, Nat.add_zero] at he
  have hf := fray_cost (decide (0 < A.size)) (decide (A.size + (x.size + 2) + 1 + 1 < w.length)) (site w (A.size - 1))
    (site w (A.size + (x.size + 2) + 1 + 1)) _ _ _ _ (pair_spec h1).2 (pair_spec h2).2
  have e1 : (full w).extCtx.br A.size (A.size + (x.size + 2) + 1) = extV (decide (0 < A.size))
      (decide (A.size + (x.size + 2) + 1 + 1 < w.length)) (ptype (site w A.size) (site w (A.size + (x.size + 2) + 1)))
      (site w (A.size - 1)) (site w (A.size + (x.size + 2) + 1 + 1)) := extE_eq ..
  have e2 : (full w).extCtx.br (A.size + 1) (A.size + 1 + x.size + 1) = extV true true
      (ptype (site w (A.size + 1)) (site w (A.size + 1 + x.size + 1))) (site w A.size) (site w (A.size + (x.size + 2) + 1)) := by
    refine (extE_eq ..).trans ?_
    rw [show A.size + 1 + x.size + 1 + 1 = A.size + (x.size + 2) + 1 by omega]
    have : A.size + (x.size + 2) + 1 < w.length := by omega
    simp [this]
  have e3 : (full w).interior A.size (A.size + x.size + 3) (A.size + 1) (A.size + x.size + 2) =
      table1 Params.stack (ptype (site w A.size) (site w (A.size + (x.size + 2) + 1)))
        (ptype (site w (A.size + 1 + x.size + 1)) (site w (A.size + 1))) := by
    refine (interiorE_stack (site w) rfl (by omega)).trans ?_
    rw [show A.size + x.size + 3 = A.size + (x.size + 2) + 1 by omega, show A.size + x.size + 2 = A.size + 1 + x.size + 1 by omega]
  have hu : (full w).extCtx.u = 0 := rfl
  rw [e1, e2, e3, hu] at he
  have hb : (decide (0 < A.size) || decide (A.size + (x.size + 2) + 1 + 1 < w.length)) = !decide (A.size = 0 ∧ B.size = 0) := by
    by_cases ha : A.size = 0 <;> by_cases hB : B.size = 0 <;> simp [ha, hB] <;> omega
  rw [hb] at hf
  by_cases hab : A.size = 0 ∧ B.size = 0
  · rw [ite_eq_left hab]
    rw [ite_eq_right (by simp [hab])] at hf
    simp only [stem]; omega
  · rw [ite_eq_right hab]
    rw [ite_eq_left (by simp [hab])] at hf
    simp only [stem]; omega

theorem fray_ne (A B x : SS) : A.append ((SS.dot (.arc x (.dot .nil))).append B) ≠ A.append ((stem 2 x).append B) := by
  intro e; have := Turner.SS.append_inj A e; simp [stem, SS.append] at this

/-- **Gap ceiling.**  If an outermost pair is stacked on an inner pair, no word has a gap above 410 dcal/mol. -/
theorem gap_le_stacked (A B x : SS) {g : Int} (h : UniqueMFE w (A.append ((stem 2 x).append B)) g) : g ≤ 410 := by
  obtain ⟨h1, h2⟩ := fray_spec A B x h.2.1
  have := h.2.2 _ h1 (fray_ne A B x)
  split at h2 <;> omega

/-- **Gap ceiling for blunt ends.**  If a stem closes the whole word, no word has a gap above 240 dcal/mol. -/
theorem gap_le_blunt (x : SS) {g : Int} (h : UniqueMFE w (stem 2 x) g) : g ≤ 240 := by
  have e : stem 2 x = SS.nil.append ((stem 2 x).append .nil) := by rw [Turner.SS.append_nil]; rfl
  rw [e] at h
  obtain ⟨h1, h2⟩ := fray_spec .nil .nil x h.2.1
  have := h.2.2 _ h1 (fray_ne .nil .nil x)
  simp only [SS.size, and_self, ite_true] at h2
  omega

/-! ## Two pairs in front of a bulge -/

/-- The part of the cost that does not depend on the size of the bulge, for a bulge on the 5' side.  `(a, a')` and `(b, b')` are the
two stacked pairs, `(c, c')` is the pair behind the bulge, `z` is the last site of the bulge. -/
theorem bulge_cost_left (a a' b b' c c' z : Base) (h1 : legalGU a a' = true) (h2 : legalGU b b' = true) (h3 : legalGU c c' = true) :
    -460 ≤ extMin (ptype a a') + table1 Params.stack (ptype a a') (ptype b' b) + terminal (ptype b b') + terminal (ptype c' c) -
      extV true true (ptype c c') z b' ∧
    -290 ≤ terminal (ptype a a') + table1 Params.stack (ptype a a') (ptype b' b) + terminal (ptype b b') + terminal (ptype c' c) -
      extV true true (ptype c c') z b' := by
  have key : allPair (fun a a' => allPair fun b b' => allPair fun c c' => allB fun z =>
      decide (-460 ≤ extMin (ptype a a') + table1 Params.stack (ptype a a') (ptype b' b) + terminal (ptype b b') + terminal (ptype c' c) -
        extV true true (ptype c c') z b') &&
      decide (-290 ≤ terminal (ptype a a') + table1 Params.stack (ptype a a') (ptype b' b) + terminal (ptype b b') + terminal (ptype c' c) -
        extV true true (ptype c c') z b')) = true := by decide +kernel
  simpa using allB_spec (allPair_spec (allPair_spec (allPair_spec key h1) h2) h3) z

/-- The same for a bulge on the 3' side; `z` is its first site. -/
theorem bulge_cost_right (a a' b b' c c' z : Base) (h1 : legalGU a a' = true) (h2 : legalGU b b' = true) (h3 : legalGU c c' = true) :
    -450 ≤ extMin (ptype a a') + table1 Params.stack (ptype a a') (ptype b' b) + terminal (ptype b b') + terminal (ptype c' c) -
      extV true true (ptype c c') b z ∧
    -280 ≤ terminal (ptype a a') + table1 Params.stack (ptype a a') (ptype b' b) + terminal (ptype b b') + terminal (ptype c' c) -
      extV true true (ptype c c') b z := by
  have key : allPair (fun a a' => allPair fun b b' => allPair fun c c' => allB fun z =>
      decide (-450 ≤ extMin (ptype a a') + table1 Params.stack (ptype a a') (ptype b' b) + terminal (ptype b b') + terminal (ptype c' c) -
        extV true true (ptype c c') b z) &&
      decide (-280 ≤ terminal (ptype a a') + table1 Params.stack (ptype a a') (ptype b' b) + terminal (ptype b b') + terminal (ptype c' c) -
        extV true true (ptype c c') b z)) = true := by decide +kernel
  simpa using allB_spec (allPair_spec (allPair_spec (allPair_spec key h1) h2) h3) z

/-- The outermost stem of two pairs before a bulge on the 5' side costs more than it returns. -/
theorem bulge_not_unique (A B x : SS) (b : Nat) (hb : 3 ≤ b) (h7 : A.size = 0 ∧ B.size = 0 ∨ 7 ≤ b) {g : Int} :
    ¬ UniqueMFE w (A.append ((stem 2 ((dots b).append (.arc x .nil))).append B)) g := by
  intro h
  have hg := h.1
  have hT := h.2.1
  have hn := hT.1
  have hok := hT.2
  simp only [Loops.ok_append, Bool.and_eq_true, stem, Loops.ok, Loops.ok_dots, Bool.true_and, Bool.and_true, size_dots,
    Nat.zero_add, SS.size_append, SS.size, Nat.add_zero] at hok hn
  obtain ⟨-, ⟨h1, h2, h3, h4⟩, -⟩ := hok
  have h0 := Loops.unique_replace (P' := (dots (b + 2)).append (.arc x (dots 2))) h (by simp [SS.size]; omega)
    (by rw [show b + 2 = (b + 1) + 1 by omega]; simp [stem, dots, SS.append])
    (by
      simp only [Loops.ok_append, Loops.ok_dots, Bool.true_and, size_dots, Loops.ok, Bool.and_true, Bool.and_eq_true]
      rw [show A.size + (b + 2) = A.size + 1 + 1 + b by omega]; exact ⟨h3, h4⟩)
  have hu : (full w).extCtx.u = 0 := rfl
  have es := (full w).arcE_single (A.size + 1) b 0 x
  simp only [dots] at es
  simp only [stem, Loops.forestE_append, Loops.forestE_dots _ _ hu, Loops.forestE, Loops.arcE_stack, size_dots, SS.size_append, SS.size,
    Nat.add_zero, Int.add_zero, Int.zero_add, es] at h0
  have hc := bulge_cost_left _ _ _ _ _ _ (site w (A.size + 1 + b)) (pair_spec h1).2 (pair_spec h2).2 (pair_spec h3).2
  have hm := extMin_le (decide (0 < A.size)) (decide (A.size + (b + (x.size + 2) + 2) + 1 + 1 < w.length)) (site w (A.size - 1))
    (site w (A.size + (b + (x.size + 2) + 2) + 1 + 1)) _ _ (pair_spec h1).2
  have e1 : (full w).extCtx.br A.size (A.size + (b + (x.size + 2) + 2) + 1) = extV (decide (0 < A.size))
      (decide (A.size + (b + (x.size + 2) + 2) + 1 + 1 < w.length)) (ptype (site w A.size) (site w (A.size + (b + (x.size + 2) + 2) + 1)))
      (site w (A.size - 1)) (site w (A.size + (b + (x.size + 2) + 2) + 1 + 1)) := extE_eq ..
  have e2 : (full w).extCtx.br (A.size + (b + 2)) (A.size + (b + 2) + x.size + 1) = extV true true
      (ptype (site w (A.size + 1 + 1 + b)) (site w (A.size + 1 + 1 + b + x.size + 1))) (site w (A.size + 1 + b))
      (site w (A.size + 1 + (b + (x.size + 2)) + 1)) := by
    refine (extE_eq ..).trans ?_
    have t1 : 0 < A.size + (b + 2) := by omega
    have t2 : A.size + (b + 2) + x.size + 1 + 1 < w.length := by omega
    rw [decide_eq_true t1, decide_eq_true t2, show A.size + (b + 2) = A.size + 1 + 1 + b by omega,
      show A.size + 1 + 1 + b - 1 = A.size + 1 + b by omega,
      show A.size + 1 + 1 + b + x.size + 1 + 1 = A.size + 1 + (b + (x.size + 2)) + 1 by omega]
  have e3 : (full w).interior A.size (A.size + (b + (x.size + 2)) + 3) (A.size + 1) (A.size + (b + (x.size + 2)) + 2) =
      table1 Params.stack (ptype (site w A.size) (site w (A.size + (b + (x.size + 2) + 2) + 1)))
        (ptype (site w (A.size + 1 + (b + (x.size + 2)) + 1)) (site w (A.size + 1))) := by
    refine (interiorE_stack (site w) rfl (by omega)).trans ?_
    rw [show A.size + (b + (x.size + 2)) + 3 = A.size + (b + (x.size + 2) + 2) + 1 by omega,
      show A.size + (b + (x.size + 2)) + 2 = A.size + 1 + (b + (x.size + 2)) + 1 by omega]
  have e4 : (full w).interior (A.size + 1) (A.size + 1 + b + x.size + 3) (A.size + 1 + 1 + b) (A.size + 1 + b + x.size + 2) =
      initiation Params.bulge b + terminal (ptype (site w (A.size + 1)) (site w (A.size + 1 + (b + (x.size + 2)) + 1))) +
        terminal (ptype (site w (A.size + 1 + 1 + b + x.size + 1)) (site w (A.size + 1 + 1 + b))) := by
    refine (interiorE_bulge_left (site w) (b := b) (by omega) (by omega) (by omega)).trans ?_
    rw [show A.size + 1 + b + x.size + 3 = A.size + 1 + (b + (x.size + 2)) + 1 by omega,
      show A.size + 1 + b + x.size + 2 = A.size + 1 + 1 + b + x.size + 1 by omega]
  rw [show A.size + (b + 2) = A.size + 1 + 1 + b by omega] at h0 e2
  rw [e1, e2, e3, e4] at h0
  have b3 : 320 ≤ initiation Params.bulge b := le_initiation (lo := 3) (by decide +kernel) (by decide) hb
  rcases h7 with ⟨ha, hB⟩ | h7
  · have t1 : ¬ 0 < A.size := by omega
    have t2 : ¬ A.size + (b + (x.size + 2) + 2) + 1 + 1 < w.length := by omega
    rw [decide_eq_false t1, decide_eq_false t2] at h0
    have e5 : ∀ t a c, extV false false t a c = terminal t := fun t a c => by simp [extV]
    rw [e5] at h0
    omega
  · have b7 : 460 ≤ initiation Params.bulge b := le_initiation (lo := 7) (by decide +kernel) (by decide) h7
    omega

/-- The mirror image: the bulge on the 3' side. -/
theorem bulge_not_unique_mirror (A B x : SS) (b : Nat) (hb : 2 ≤ b) (h7 : A.size = 0 ∧ B.size = 0 ∨ 7 ≤ b) {g : Int} :
    ¬ UniqueMFE w (A.append ((stem 2 (.arc x (dots b))).append B)) g := by
  intro h
  have hg := h.1
  have hT := h.2.1
  have hn := hT.1
  have hok := hT.2
  simp only [Loops.ok_append, Bool.and_eq_true, stem, Loops.ok, Loops.ok_dots, Bool.and_true, size_dots,
    Nat.zero_add, SS.size_append, SS.size, Nat.add_zero] at hok hn
  obtain ⟨-, ⟨h1, h2, h3, h4⟩, -⟩ := hok
  have h0 := Loops.unique_replace (P' := (dots 2).append (.arc x (dots (b + 2)))) h (by simp [SS.size]; omega)
    (by simp [stem, dots, SS.append])
    (by
      simp only [Loops.ok_append, Loops.ok_dots, Bool.true_and, size_dots, Loops.ok, Bool.and_true, Bool.and_eq_true]
      exact ⟨h3, h4⟩)
  have hu : (full w).extCtx.u = 0 := rfl
  have es := (full w).arcE_single (A.size + 1) 0 b x
  simp only [dots, SS.append, Nat.add_zero] at es
  simp only [stem, Loops.forestE_append, Loops.forestE_dots _ _ hu, Loops.forestE, Loops.arcE_stack, size_dots, SS.size,
    Nat.add_zero, Int.add_zero, Int.zero_add, es] at h0
  have hc := bulge_cost_right _ _ _ _ _ _ (site w (A.size + 1 + 1 + x.size + 2)) (pair_spec h1).2 (pair_spec h2).2 (pair_spec h3).2
  have hm := extMin_le (decide (0 < A.size)) (decide (A.size + (x.size + b + 2 + 2) + 1 + 1 < w.length)) (site w (A.size - 1))
    (site w (A.size + (x.size + b + 2 + 2) + 1 + 1)) _ _ (pair_spec h1).2
  have e1 : (full w).extCtx.br A.size (A.size + (x.size + b + 2 + 2) + 1) = extV (decide (0 < A.size))
      (decide (A.size + (x.size + b + 2 + 2) + 1 + 1 < w.length)) (ptype (site w A.size) (site w (A.size + (x.size + b + 2 + 2) + 1)))
      (site w (A.size - 1)) (site w (A.size + (x.size + b + 2 + 2) + 1 + 1)) := extE_eq ..
  have e2 : (full w).extCtx.br (A.size + 2) (A.size + 2 + x.size + 1) = extV true true
      (ptype (site w (A.size + 1 + 1)) (site w (A.size + 1 + 1 + x.size + 1))) (site w (A.size + 1)) (site w (A.size + 1 + 1 + x.size + 2)) := by
    refine (extE_eq ..).trans ?_
    have t1 : 0 < A.size + 2 := by omega
    have t2 : A.size + 2 + x.size + 1 + 1 < w.length := by omega
    rw [decide_eq_true t1, decide_eq_true t2, show A.size + 2 - 1 = A.size + 1 by omega]
  have e3 : (full w).interior A.size (A.size + (x.size + b + 2) + 3) (A.size + 1) (A.size + (x.size + b + 2) + 2) =
      table1 Params.stack (ptype (site w A.size) (site w (A.size + (x.size + b + 2 + 2) + 1)))
        (ptype (site w (A.size + 1 + (x.size + b + 2) + 1)) (site w (A.size + 1))) := by
    refine (interiorE_stack (site w) rfl (by omega)).trans ?_
    rw [show A.size + (x.size + b + 2) + 3 = A.size + (x.size + b + 2 + 2) + 1 by omega,
      show A.size + (x.size + b + 2) + 2 = A.size + 1 + (x.size + b + 2) + 1 by omega]
  have e4 : (full w).interior (A.size + 1) (A.size + 1 + x.size + b + 3) (A.size + 1 + 1) (A.size + 1 + x.size + 2) =
      initiation Params.bulge b + terminal (ptype (site w (A.size + 1)) (site w (A.size + 1 + (x.size + b + 2) + 1))) +
        terminal (ptype (site w (A.size + 1 + 1 + x.size + 1)) (site w (A.size + 1 + 1))) := by
    refine (interiorE_bulge_right (site w) (b := b) (by omega) (by omega) (by omega)).trans ?_
    rw [show A.size + 1 + x.size + b + 3 = A.size + 1 + (x.size + b + 2) + 1 by omega,
      show A.size + 1 + x.size + 2 = A.size + 1 + 1 + x.size + 1 by omega]
  rw [e1, e2, e3, e4] at h0
  have b2 : 280 ≤ initiation Params.bulge b := le_initiation (lo := 2) (by decide +kernel) (by decide) hb
  rw [show A.size + 2 = A.size + 1 + 1 by omega] at h0
  rcases h7 with ⟨ha, hB⟩ | h7
  · have t1 : ¬ 0 < A.size := by omega
    have t2 : ¬ A.size + (x.size + b + 2 + 2) + 1 + 1 < w.length := by omega
    rw [decide_eq_false t1, decide_eq_false t2] at h0
    have e5 : ∀ t a c, extV false false t a c = terminal t := fun t a c => by simp [extV]
    rw [e5] at h0
    omega
  · have b7 : 460 ≤ initiation Params.bulge b := le_initiation (lo := 7) (by decide +kernel) (by decide) h7
    omega

end

/-- **Bulges.**  An outermost stem of two pairs followed by a bulge of at least seven sites excludes a design, whatever stands
inside (`x`) and outside (`A`, `B`). -/
theorem bulge_undesignable (A B x : SS) (b : Nat) (hb : 7 ≤ b) :
    ¬ Designable (A.append ((stem 2 ((dots b).append (.arc x .nil))).append B)) := by
  rintro ⟨w, g, h⟩; exact bulge_not_unique A B x b (by omega) (Or.inr hb) h

theorem bulge_undesignable_mirror (A B x : SS) (b : Nat) (hb : 7 ≤ b) :
    ¬ Designable (A.append ((stem 2 (.arc x (dots b))).append B)) := by
  rintro ⟨w, g, h⟩; exact bulge_not_unique_mirror A B x b (by omega) (Or.inr hb) h

/-- **Bulges at a blunt end.**  If the stem of two pairs closes the whole word, a bulge of three sites on the 5' side is enough. -/
theorem blunt_bulge_undesignable (x : SS) (b : Nat) (hb : 3 ≤ b) : ¬ Designable (stem 2 ((dots b).append (.arc x .nil))) := by
  rintro ⟨w, g, h⟩
  refine bulge_not_unique .nil .nil x b hb (Or.inl ⟨rfl, rfl⟩) (w := w) (g := g) ?_
  rw [Turner.SS.append_nil]; exact h

/-- On the 3' side two sites are enough. -/
theorem blunt_bulge_undesignable_mirror (x : SS) (b : Nat) (hb : 2 ≤ b) : ¬ Designable (stem 2 (.arc x (dots b))) := by
  rintro ⟨w, g, h⟩
  refine bulge_not_unique_mirror .nil .nil x b hb (Or.inl ⟨rfl, rfl⟩) (w := w) (g := g) ?_
  rw [Turner.SS.append_nil]; exact h

end FullTurner
