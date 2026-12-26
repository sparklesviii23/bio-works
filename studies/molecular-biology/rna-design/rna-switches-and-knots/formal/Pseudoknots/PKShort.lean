/-
H-type pseudoknots with a short stem have no design, whatever the other lengths and the surroundings are.

If one stem has at most two pairs, it gains at most 3.4 kcal/mol.  Opening it turns the pseudoknot into an ordinary hairpin: the pseudoknot penalty of at least
9.8 kcal/mol disappears, and the hairpin loop costs less than the difference (`hairpin_le`).  So for every word the hairpin is at least as good.
Author: Pomirleanu Vlad-Andrei
-/
import Pseudoknots.PKRefute
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring
namespace Pseudoknots
open Turner (Base SS site legalGU dots stem size_dots size_stem tops_dots allFrom allFrom_spec)
open FullTurner

/-! ## Upper bounds for hairpin loops -/

theorem pow_ten_le : ∀ x : Nat, (30 + x) ^ 10 ≤ 30 ^ 10 * 2 ^ x
  | 0 => by norm_num
  | x + 1 => by
    have ih := pow_ten_le x
    have h1 : ((30 + (x + 1)) * 30) ^ 10 ≤ (31 * (30 + x)) ^ 10 := Nat.pow_le_pow_left (by omega) 10
    rw [Nat.mul_pow, Nat.mul_pow] at h1
    have h2 : (31 : Nat) ^ 10 ≤ 2 * 30 ^ 10 := by norm_num
    have h3 : (30 + (x + 1)) ^ 10 * 30 ^ 10 ≤ (30 ^ 10 * 2 ^ (x + 1)) * 30 ^ 10 := by
      calc (30 + (x + 1)) ^ 10 * 30 ^ 10 ≤ 31 ^ 10 * (30 + x) ^ 10 := h1
        _ ≤ (2 * 30 ^ 10) * (30 ^ 10 * 2 ^ x) := Nat.mul_le_mul h2 ih
        _ = (30 ^ 10 * 2 ^ (x + 1)) * 30 ^ 10 := by rw [Nat.pow_succ]; ring
    exact Nat.le_of_mul_le_mul_right h3 (by norm_num)

set_option exponentiation.threshold 2000 in
/-- The logarithmic extension grows by less than 10 for each site. -/
theorem logExt_le (x : Nat) : logExt (30 + x) ≤ 10 * (x : Int) := by
  have h1 : (30 + x) ^ 1870 ≤ 30 ^ 1870 * 2 ^ (187 * x) := by
    have := Nat.pow_le_pow_left (pow_ten_le x) 187
    rw [Nat.mul_pow, ← Nat.pow_mul, ← Nat.pow_mul, ← Nat.pow_mul] at this
    rwa [Nat.mul_comm 187 x]
  have h2 : (30 + x) ^ 1869 ≤ 30 ^ 1869 * 2 ^ (187 * x) := by
    have h3 : (30 + x) ^ 1869 * 30 ≤ (30 ^ 1869 * 2 ^ (187 * x)) * 30 := by
      calc (30 + x) ^ 1869 * 30 ≤ (30 + x) ^ 1869 * (30 + x) := Nat.mul_le_mul_left _ (by omega)
        _ = (30 + x) ^ 1870 := (Nat.pow_succ ..).symm
        _ ≤ 30 ^ 1870 * 2 ^ (187 * x) := h1
        _ = (30 ^ 1869 * 2 ^ (187 * x)) * 30 := by rw [show (1870 : Nat) = 1869 + 1 from rfl, Nat.pow_succ, Nat.mul_right_comm]
    exact Nat.le_of_mul_le_mul_right h3 (by omega)
  have hpos : 0 < 30 ^ 1869 := Nat.pow_pos (by omega)
  have h4 : (30 + x) ^ 1869 / 30 ^ 1869 ≤ 2 ^ (187 * x) := Nat.div_le_of_le_mul h2
  have h5 : Nat.log2 ((30 + x) ^ 1869 / 30 ^ 1869) < 187 * x + 1 := by
    have hne : (30 + x) ^ 1869 / 30 ^ 1869 ≠ 0 := (Nat.div_pos (Nat.pow_le_pow_left (by omega) _) hpos).ne'
    rw [Nat.log2_lt hne]
    exact Nat.lt_of_le_of_lt h4 (Nat.pow_lt_pow_right (by omega) (by omega))
  unfold logExt
  simp only [Int.ofNat_eq_natCast]
  omega

theorem init_le {l : Nat} (h : 4 ≤ l) : initiation Params.hairpin l + 20 ≤ 640 + 10 * ((l : Int) - 2) := by
  unfold initiation
  split
  · rename_i h30
    have : allFrom (fun l => decide (Params.hairpin.getD l 0 + 20 ≤ 640 + 10 * ((l : Int) - 2))) 27 4 = true := by decide +kernel
    exact of_decide_eq_true (allFrom_spec this l h (by omega))
  · obtain ⟨x, rfl⟩ : ∃ x, l = 30 + x := ⟨l - 30, by omega⟩
    have := logExt_le x
    have e : Params.hairpin.getD 30 0 = 770 := by decide
    rw [e]; push_cast; omega

/-- A or U. -/
def weakB (x : Base) : Bool := match x with | .A | .U => true | _ => false

theorem mem_of_lookup {k : List Base} {v : Int} : ∀ {l : List (List Base × Int)}, l.lookup k = some v → (k, v) ∈ l
  | [], h => by simp at h
  | (k', v') :: l, h => by
    rw [List.lookup_cons] at h
    by_cases hk : (k == k') = true
    · rw [hk] at h
      simp only [Option.some.injEq] at h
      rw [← h, beq_iff_eq.1 hk]; exact List.mem_cons_self ..
    · simp only [hk] at h
      exact List.mem_cons_of_mem _ (mem_of_lookup h)

theorem length_letters (f : Nat → Base) : ∀ c i, (letters f c i).length = c
  | 0, _ => rfl
  | c + 1, i => by simp [letters, length_letters f c (i + 1)]

/-- **Upper bound for hairpin loops.**  The only loops above the line `640 + 10 (l - 2)` (plus terminal penalty) are the two special triloops, and the first two
letters of these are A or U. -/
theorem hairpin_le (f : Nat → Base) {i j : Nat} (h : i + 4 ≤ j) (hl : legalGU (f i) (f j) = true) :
    hairpinE f i j ≤ 640 + 10 * (((j - (i + 1) : Nat) : Int) - 2) + terminal (ptype (f i) (f j)) ∨
    (j = i + 4 ∧ hairpinE f i j ≤ 690 ∧ weakB (f (i + 1)) = true ∧ weakB (f (i + 2)) = true) := by
  have ht := (terminal_range (ptype (f i) (f j))).1
  unfold hairpinE
  cases hs : special f i j with
  | none =>
    left
    simp only
    by_cases h4 : j = i + 4
    · rw [ite_eq_left h4, show j - (i + 1) = 3 by omega]
      have : initiation Params.hairpin 3 = 540 := by decide +kernel
      rw [this]; push_cast; omega
    · rw [ite_eq_right h4]
      have h1 := init_le (l := j - (i + 1)) (by omega)
      have h2 : mismatch Params.mismatchH (ptype (f i) (f j)) (f (i + 1)) (f (j - 1)) ≤ 20 := by
        have : allPair (fun p q => allB fun x => allB fun y => decide (mismatch Params.mismatchH (ptype p q) x y ≤ 20)) = true := by decide +kernel
        exact of_decide_eq_true (allB_spec (allB_spec (allPair_spec this hl) _) _)
      omega
  | some e =>
    simp only
    unfold special at hs
    split at hs
    · rename_i hj
      have hm := mem_of_lookup hs
      have key : Params.special.all (fun q => (Nat.beq q.1.length 5 && decide (q.2 ≤ 690) && weakB (q.1.getD 1 .C) && weakB (q.1.getD 2 .C)) ||
        (Nat.ble 6 q.1.length && decide (q.2 ≤ 550))) = true := by decide +kernel
      have hk := List.all_eq_true.1 key _ hm
      simp only [length_letters, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq] at hk
      rcases hk with ⟨⟨⟨h5, h6⟩, h7⟩, h8⟩ | ⟨h5, h6⟩
      · have h5 := Nat.eq_of_beq_eq_true h5
        right
        rw [h5] at h7 h8
        exact ⟨by omega, h6, h7, h8⟩
      · have h5 := Nat.le_of_ble_eq_true h5
        left; omega
    · simp at hs

/-! ## Lower bounds for short stems -/

theorem stack_ge (f : Nat → Base) {i j : Nat} (hj : 1 ≤ j) (h1 : legalGU (f i) (f j) = true) (h2 : legalGU (f (i + 1)) (f (j - 1)) = true) :
    -340 ≤ interiorE f i j (i + 1) (j - 1) ∧
    (weakB (f i) = true ∨ weakB (f (i + 1)) = true ∨ weakB (f j) = true ∨ weakB (f (j - 1)) = true → -250 ≤ interiorE f i j (i + 1) (j - 1)) := by
  rw [interiorE_stack f rfl (by omega)]
  have key : allPair (fun p q => allPair fun r s => decide (-340 ≤ table1 Params.stack (ptype p q) (ptype s r)) &&
      (!(weakB p || weakB r || weakB q || weakB s) || decide (-250 ≤ table1 Params.stack (ptype p q) (ptype s r)))) = true := by decide +kernel
  have h := allPair_spec (allPair_spec key h1) h2
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  refine ⟨h.1, fun hw => ?_⟩
  have : (weakB (f i) || weakB (f (i + 1)) || weakB (f j) || weakB (f (j - 1))) = true := by
    simp only [Bool.or_eq_true]; tauto
  simpa [this] using h.2

section
variable {w : List Base}

/-- A stem with one or two pairs gains at most 340, and at most 250 if one of its letters at `i + 1`, `j - 1` is A or U. -/
theorem short_stem_ge {m i j : Nat} (h1 : 1 ≤ m) (h2 : m ≤ 2) (hj : 1 ≤ j) (hs : (pkFull w).stemOK m i j = true) :
    -340 ≤ (pkFull w).stemE m i j ∧ (weakB (site w i) = true ∨ weakB (site w (j - 1)) = true → -250 ≤ (pkFull w).stemE m i j) ∧
    (m = 1 → 0 ≤ (pkFull w).stemE m i j) := by
  have ht : ∀ i j, 0 ≤ (pkFull w).term i j := fun i j => (terminal_range _).1
  have t1 := ht i j
  have t2 := ht (i + (m - 1)) (j - (m - 1))
  rw [KLoops.stemOK_iff] at hs
  rcases (by omega : m = 1 ∨ m = 2) with rfl | rfl
  · simp only [KLoops.stemE, KLoops.stackE]
    exact ⟨by omega, fun _ => by omega, fun _ => by omega⟩
  · have p1 := (pair_pk.1 (hs 0 (by omega))).2
    have p2 := (pair_pk.1 (hs 1 (by omega))).2
    simp only [Nat.add_zero, Nat.sub_zero] at p1
    have h := stack_ge (site w) hj p1 p2
    have e : (pkFull w).interior i j (i + 1) (j - 1) = interiorE (site w) i j (i + 1) (j - 1) := rfl
    simp only [KLoops.stemE, KLoops.stackE, e]
    exact ⟨by omega, fun hw => by have := h.2 (by tauto); omega, fun h => by omega⟩

/-- Dangling ends never cost energy. -/
theorem ext_le (i j : Nat) (hl : legalGU (site w i) (site w j) = true) : (pkFull w).ext i j ≤ (pkFull w).term i j := by
  change extE true w.length (site w) i j ≤ terminal (ptype (site w i) (site w j))
  rw [extE_eq]
  have key : allPair (fun p q => allB fun x => allB fun y => decide (extV true true (ptype p q) x y ≤ terminal (ptype p q)) &&
      (decide (extV true false (ptype p q) x y ≤ terminal (ptype p q)) && (decide (extV false true (ptype p q) x y ≤ terminal (ptype p q)) &&
      decide (extV false false (ptype p q) x y ≤ terminal (ptype p q))))) = true := by decide +kernel
  have h := allB_spec (allB_spec (allPair_spec key hl) (site w (i - 1))) (site w (j + 1))
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  cases decide (0 < i) <;> cases decide (j + 1 < w.length)
  · exact h.2.2.2
  · exact h.2.2.1
  · exact h.2.1
  · exact h.1

/-! ## The hairpin that remains -/

/-- `m` unpaired sites in front of a structure. -/
def skip : Nat → PS → PS
  | 0, r => r
  | m + 1, r => .dot (skip m r)

@[simp] theorem size_skip (m : Nat) (r : PS) : (skip m r).size = m + r.size := by
  induction m with
  | zero => simp [skip]
  | succ m ih => simp only [skip, PS.size, ih]; omega

theorem forest_skip (K : KLoops) (m : Nat) (r : PS) : ∀ i, K.forestPK i (skip m r) = K.forestPK (i + m) r := by
  induction m with
  | zero => intro i; rfl
  | succ m ih => intro i; simp only [skip, KLoops.forestPK, ih]; rw [show i + 1 + m = i + (m + 1) by omega]

theorem ok_skip (K : KLoops) (m : Nat) (r : PS) : ∀ i, K.okPK i (skip m r) = K.okPK (i + m) r := by
  induction m with
  | zero => intro i; rfl
  | succ m ih => intro i; simp only [skip, KLoops.okPK, ih]; rw [show i + 1 + m = i + (m + 1) by omega]

/-- A perfect helix with `m + 1` pairs around a hairpin loop of `L` sites. -/
theorem arcE_stem (K : KLoops) (L : Nat) : ∀ m i, K.arcE i (stem m (dots L)) = K.stackE (m + 1) i (i + 2 * m + L + 1) + K.hairpin (i + m) (i + m + L + 1)
  | 0, i => by
    simp only [stem, KLoops.stackE]
    rw [Loops.arcE_hairpin _ (by simp), size_dots]; simp
  | m + 1, i => by
    simp only [stem, Loops.arcE_stack, size_stem, size_dots, arcE_stem K L m (i + 1), KLoops.stackE]
    rw [show i + (2 * m + L) + 3 = i + 2 * (m + 1) + L + 1 by omega, show i + (2 * m + L) + 2 = i + 2 * (m + 1) + L + 1 - 1 by omega,
      show i + 1 + 2 * m + L + 1 = i + 2 * (m + 1) + L + 1 - 1 by omega, show i + 1 + m = i + (m + 1) by omega]
    omega

theorem ok_stemArc (K : KLoops) (L : Nat) : ∀ m i, K.stemOK m i (i + 2 * m + L - 1) = true → K.ok i (stem m (dots L)) = true
  | 0, i, _ => K.ok_dots L i
  | m + 1, i, h => by
    simp only [KLoops.stemOK, Bool.and_eq_true] at h
    simp only [stem, Loops.ok, size_stem, size_dots, Bool.and_true, Bool.and_eq_true]
    refine ⟨?_, ok_stemArc K L m (i + 1) ?_⟩
    · rw [show i + (2 * m + L) + 1 = i + 2 * (m + 1) + L - 1 by omega]; exact h.1
    · rw [show i + 1 + 2 * m + L - 1 = i + 2 * (m + 1) + L - 1 - 1 by omega]; exact h.2

/-- Replacing the pseudoknot by a structure of the same size that is not more expensive contradicts uniqueness. -/
theorem replace_knot {X Y R : PS} {k : Knot} {g : Int} (h : PKUniqueMFE w (X.append (.knot k Y)) g) (hs : R.size = k.size + Y.size) (hne : R ≠ .knot k Y)
    (hok : (pkFull w).okPK (X.size + k.size) Y = true → (pkFull w).knotOK X.size k = true → (pkFull w).okPK X.size R = true)
    (hE : (pkFull w).knotOK X.size k = true → (pkFull w).forestPK X.size R ≤ (pkFull w).knotE X.size k + (pkFull w).forestPK (X.size + k.size) Y) : False := by
  obtain ⟨hg, ⟨h1, h2⟩, h3⟩ := h
  rw [KLoops.ok_appendPK, Bool.and_eq_true, Nat.zero_add] at h2
  have h4 := h2.2
  simp only [KLoops.okPK, Bool.and_eq_true] at h4
  have hc : PKCompat w (X.append R) := by
    refine ⟨?_, ?_⟩
    · rw [PS.size_append] at h1 ⊢; simp only [PS.size] at h1; omega
    · rw [KLoops.ok_appendPK, Bool.and_eq_true, Nat.zero_add]; exact ⟨h2.1, hok h4.2 h4.1⟩
  have hn : X.append R ≠ X.append (.knot k Y) := by
    clear h1 h2 h3 h4 hc hok hE
    induction X with
    | nil => exact hne
    | dot r ih => simp only [PS.append, ne_eq, PS.dot.injEq]; exact ih
    | arc x r ih => simp only [PS.append, ne_eq, PS.arc.injEq, true_and]; exact ih
    | knot k' r ih => simp only [PS.append, ne_eq, PS.knot.injEq, true_and]; exact ih
  have h5 := h3 _ hc hn
  simp only [KLoops.energyPK, KLoops.forest_append, Nat.zero_add, KLoops.forestPK] at h5
  have := hE h4.1
  omega

/-- **No design if one stem has at most two pairs**, for all lengths of the other stem and of the loops, and for all structures `X`, `Y` on both sides. -/
theorem short_stem_undesignable (X Y : PS) (k : Knot) (h : k.a ≤ 2 ∨ k.b ≤ 2) : ¬ PKDesignable (X.append (.knot k Y)) := by
  rintro ⟨w, g, hw⟩
  have e1 : k.e X.size = X.size + k.a + k.l₁ + k.b + k.l₂ + k.a - 1 := rfl
  have e2 : k.s X.size = X.size + k.a + k.l₁ := rfl
  have e3 : k.j X.size = X.size + k.size - 1 := rfl
  have e4 : k.size = 2 * k.a + 2 * k.b + k.l₁ + k.l₂ + k.l₃ := rfl
  have i1 : (pkFull w).knotInit = 980 := rfl
  have i2 : (pkFull w).knotUnp = 10 := rfl
  have hpair : ∀ m i j, 1 ≤ m → (pkFull w).stemOK m i j = true → legalGU (site w i) (site w j) = true ∧
      i + (m - 1) + 4 ≤ j - (m - 1) ∧ legalGU (site w (i + (m - 1))) (site w (j - (m - 1))) = true := by
    intro m i j hm hs
    rw [KLoops.stemOK_iff] at hs
    have p0 := (pair_pk.1 (hs 0 (by omega))).2
    have p1 := pair_pk.1 (hs (m - 1) (by omega))
    simp only [Nat.add_zero, Nat.sub_zero] at p0
    exact ⟨p0, p1⟩
  by_cases hb : k.b ≤ 2
  · -- open the second stem
    have key : (pkFull w).knotOK X.size k = true → 1 ≤ k.a ∧ 1 ≤ k.b ∧ (pkFull w).stemOK k.a X.size (k.e X.size) = true ∧
        (pkFull w).stemOK k.b (k.s X.size) (k.j X.size) = true := fun h => by
      simp only [KLoops.knotOK, Bool.and_eq_true] at h
      exact ⟨Nat.le_of_ble_eq_true h.1.1.1, Nat.le_of_ble_eq_true h.1.1.2, h.1.2, h.2⟩
    refine replace_knot (R := .arc (stem (k.a - 1) (dots (k.l₁ + k.b + k.l₂))) (skip (k.l₃ + k.b) Y)) hw ?_ (by simp) ?_ ?_
    · have : (pkFull w).knotOK X.size k = true := by
        have h2 := hw.2.1.2
        rw [KLoops.ok_appendPK, Bool.and_eq_true, Nat.zero_add] at h2
        have h4 := h2.2
        simp only [KLoops.okPK, Bool.and_eq_true] at h4
        exact h4.1
      obtain ⟨ha, hb1, -, -⟩ := key this
      simp only [PS.size, size_stem, size_dots, size_skip]; omega
    · intro hY hk
      obtain ⟨ha, hb1, s1, s2⟩ := key hk
      obtain ⟨m, hm⟩ : ∃ m, k.a = m + 1 := ⟨k.a - 1, by omega⟩
      rw [hm] at s1
      simp only [KLoops.stemOK, Bool.and_eq_true] at s1
      simp only [KLoops.okPK, Bool.and_eq_true, size_stem, size_dots, ok_skip]
      refine ⟨⟨?_, ok_stemArc _ _ _ _ ?_⟩, ?_⟩
      · rw [show X.size + (2 * (k.a - 1) + (k.l₁ + k.b + k.l₂)) + 1 = k.e X.size by omega]; exact s1.1
      · rw [show k.a - 1 = m by omega, show X.size + 1 + 2 * m + (k.l₁ + k.b + k.l₂) - 1 = k.e X.size - 1 by omega]; exact s1.2
      · rw [show X.size + (2 * (k.a - 1) + (k.l₁ + k.b + k.l₂)) + 2 + (k.l₃ + k.b) = X.size + k.size by omega]; exact hY
    · intro hk
      obtain ⟨ha, hb1, s1, s2⟩ := key hk
      obtain ⟨q1, q2, q3⟩ := hpair _ _ _ ha s1
      have hx := ext_le (w := w) X.size (k.e X.size) q1
      have hh := hairpin_le (site w) q2 q3
      have hs := short_stem_ge hb1 hb (by omega) s2
      have eH : (pkFull w).hairpin (X.size + (k.a - 1)) (k.e X.size - (k.a - 1)) = hairpinE (site w) (X.size + (k.a - 1)) (k.e X.size - (k.a - 1)) := rfl
      have eT : (pkFull w).term (X.size + (k.a - 1)) (k.e X.size - (k.a - 1)) =
        terminal (ptype (site w (X.size + (k.a - 1))) (site w (k.e X.size - (k.a - 1)))) := rfl
      have ht := (terminal_range (ptype (site w (X.size + (k.a - 1))) (site w (k.e X.size - (k.a - 1))))).1
      simp only [KLoops.forestPK, size_stem, size_dots, forest_skip, arcE_stem, KLoops.knotE, i1, i2]
      rw [show X.size + (2 * (k.a - 1) + (k.l₁ + k.b + k.l₂)) + 1 = k.e X.size by omega,
        show X.size + 2 * (k.a - 1) + (k.l₁ + k.b + k.l₂) + 1 = k.e X.size by omega, show k.a - 1 + 1 = k.a by omega,
        show X.size + (k.a - 1) + (k.l₁ + k.b + k.l₂) + 1 = k.e X.size - (k.a - 1) by omega,
        show X.size + (2 * (k.a - 1) + (k.l₁ + k.b + k.l₂)) + 2 + (k.l₃ + k.b) = X.size + k.size by omega, eH]
      have eS : (pkFull w).stemE k.a X.size (k.e X.size) = (pkFull w).stackE k.a X.size (k.e X.size) + (pkFull w).term X.size (k.e X.size) +
        (pkFull w).term (X.size + (k.a - 1)) (k.e X.size - (k.a - 1)) := rfl
      rw [eS, eT]
      simp only [Int.ofNat_eq_natCast]
      rcases hh with hh | ⟨h5, h6, h7, h8⟩
      · have := hs.1; omega
      · by_cases h1 : k.b = 1
        · have := hs.2.2 h1; omega
        · have hw' : weakB (site w (k.s X.size)) = true := by
            rcases (by omega : k.s X.size = X.size + (k.a - 1) + 1 ∨ k.s X.size = X.size + (k.a - 1) + 2) with e | e
            · rw [e]; exact h7
            · rw [e]; exact h8
          have := hs.2.1 (Or.inl hw'); omega
  · -- open the first stem
    have ha2 : k.a ≤ 2 := h.resolve_right hb
    have hk : (pkFull w).knotOK X.size k = true := by
      have h2 := hw.2.1.2
      rw [KLoops.ok_appendPK, Bool.and_eq_true, Nat.zero_add] at h2
      have h4 := h2.2
      simp only [KLoops.okPK, Bool.and_eq_true] at h4
      exact h4.1
    have key : 1 ≤ k.a ∧ 1 ≤ k.b ∧ (pkFull w).stemOK k.a X.size (k.e X.size) = true ∧ (pkFull w).stemOK k.b (k.s X.size) (k.j X.size) = true := by
      simp only [KLoops.knotOK, Bool.and_eq_true] at hk
      exact ⟨Nat.le_of_ble_eq_true hk.1.1.1, Nat.le_of_ble_eq_true hk.1.1.2, hk.1.2, hk.2⟩
    obtain ⟨ha, hb1, s1, s2⟩ := key
    refine replace_knot (R := skip (k.a + k.l₁) (.arc (stem (k.b - 1) (dots (k.l₂ + k.a + k.l₃))) Y)) hw ?_ ?_ ?_ ?_
    · simp only [PS.size, size_stem, size_dots, size_skip]; omega
    · obtain ⟨m, hm⟩ : ∃ m, k.a + k.l₁ = m + 1 := ⟨k.a + k.l₁ - 1, by omega⟩
      rw [hm]; simp [skip]
    · intro hY _
      obtain ⟨m, hm⟩ : ∃ m, k.b = m + 1 := ⟨k.b - 1, by omega⟩
      rw [hm] at s2
      simp only [KLoops.stemOK, Bool.and_eq_true] at s2
      simp only [ok_skip, KLoops.okPK, Bool.and_eq_true, size_stem, size_dots]
      refine ⟨⟨?_, ok_stemArc _ _ _ _ ?_⟩, ?_⟩
      · rw [show X.size + (k.a + k.l₁) + (2 * (k.b - 1) + (k.l₂ + k.a + k.l₃)) + 1 = k.j X.size by omega,
          show X.size + (k.a + k.l₁) = k.s X.size by omega]; exact s2.1
      · rw [show k.b - 1 = m by omega, show X.size + (k.a + k.l₁) + 1 + 2 * m + (k.l₂ + k.a + k.l₃) - 1 = k.j X.size - 1 by omega,
          show X.size + (k.a + k.l₁) + 1 = k.s X.size + 1 by omega]; exact s2.2
      · rw [show X.size + (k.a + k.l₁) + (2 * (k.b - 1) + (k.l₂ + k.a + k.l₃)) + 2 = X.size + k.size by omega]; exact hY
    · intro _
      obtain ⟨q1, q2, q3⟩ := hpair _ _ _ hb1 s2
      have hx := ext_le (w := w) (k.s X.size) (k.j X.size) q1
      have hh := hairpin_le (site w) q2 q3
      have hs := short_stem_ge ha ha2 (by omega) s1
      have eH : (pkFull w).hairpin (k.s X.size + (k.b - 1)) (k.j X.size - (k.b - 1)) = hairpinE (site w) (k.s X.size + (k.b - 1)) (k.j X.size - (k.b - 1)) := rfl
      have eT : (pkFull w).term (k.s X.size + (k.b - 1)) (k.j X.size - (k.b - 1)) =
        terminal (ptype (site w (k.s X.size + (k.b - 1))) (site w (k.j X.size - (k.b - 1)))) := rfl
      have ht := (terminal_range (ptype (site w (k.s X.size + (k.b - 1))) (site w (k.j X.size - (k.b - 1))))).1
      simp only [forest_skip, KLoops.forestPK, size_stem, size_dots, arcE_stem, KLoops.knotE, i1, i2]
      rw [show X.size + (k.a + k.l₁) = k.s X.size by omega, show k.s X.size + (2 * (k.b - 1) + (k.l₂ + k.a + k.l₃)) + 1 = k.j X.size by omega,
        show k.s X.size + 2 * (k.b - 1) + (k.l₂ + k.a + k.l₃) + 1 = k.j X.size by omega, show k.b - 1 + 1 = k.b by omega,
        show k.s X.size + (k.b - 1) + (k.l₂ + k.a + k.l₃) + 1 = k.j X.size - (k.b - 1) by omega,
        show k.s X.size + (2 * (k.b - 1) + (k.l₂ + k.a + k.l₃)) + 2 = X.size + k.size by omega, eH]
      have eS : (pkFull w).stemE k.b (k.s X.size) (k.j X.size) = (pkFull w).stackE k.b (k.s X.size) (k.j X.size) + (pkFull w).term (k.s X.size) (k.j X.size) +
        (pkFull w).term (k.s X.size + (k.b - 1)) (k.j X.size - (k.b - 1)) := rfl
      rw [eS, eT]
      simp only [Int.ofNat_eq_natCast]
      rcases hh with hh | ⟨h5, h6, h7, h8⟩
      · have := hs.1; omega
      · by_cases h1 : k.a = 1
        · have := hs.2.2 h1; omega
        · have hw' : weakB (site w (k.e X.size - 1)) = true := by
            rcases (by omega : k.e X.size - 1 = k.s X.size + (k.b - 1) + 1 ∨ k.e X.size - 1 = k.s X.size + (k.b - 1) + 2) with e | e
            · rw [e]; exact h7
            · rw [e]; exact h8
          have := hs.2.1 (Or.inr hw'); omega

end
end Pseudoknots
