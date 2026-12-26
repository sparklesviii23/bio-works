/-
Theorem NC3: kink-turn motifs that stay undesignable when non-canonical loop pairing is allowed.

The target `(( ·ᵃ (x) ·· ))` closes the whole word with a C-stem of two pairs, followed by an internal loop with `a` sites on the
5' side and two on the 3' side, and an arbitrary inner structure `x`.  The kink-turn motif fixes the letters 5'-G A-3' before the
inner pair on both strands (the tandem sheared G·A, A·G that opens the non-canonical stem); the bulge has `a - 2` sites.

* `nc3_typed`: in the non-canonical-aware model (Full Turner 2004) no word with the motif letters has the target as unique optimum
  when the bulge has at least four sites (`a ≥ 6`), for every inner structure.
* `nc3_floppy`: in the canonical-only model no word at all has it when `a ≥ 5` (bulge of three sites, the classic kink-turn).
* `nc3_sharp`: the bound of `nc3_typed` is sharp: with the classic bulge of three sites the motif has a certified design in the
  non-canonical-aware model (unique optimum, gap 0.80 kcal/mol, `P ≥ 72.30 %`), which the canonical-only model excludes.
In all cases the rival opens both pairs of the C-stem; the energy difference depends on seven letters only.
Author: Pomirleanu Vlad-Andrei
-/
import NonCanonical.CertsNC
import FullTurner.Local
namespace NonCanonical
open Turner (Base SS site dots stem size_dots legalGU)
open FullTurner

/-! ## The energy accounting, for any loop model -/

theorem loop_accounting (L : Loops) (n a : Nat) (x : SS) (g : Int) (h : L.Unique n (stem 2 ((dots a).append (.arc x (dots 2)))) g) :
    L.ext 0 (a + x.size + 7) + L.interior 0 (a + x.size + 7) 1 (a + x.size + 6) +
        L.interior 1 (a + x.size + 6) (a + 2) (a + x.size + 3) + g ≤ L.ext (a + 2) (a + x.size + 3) ∧
    L.pair 0 (a + x.size + 7) = true ∧ L.pair 1 (a + x.size + 6) = true ∧ L.pair (a + 2) (a + x.size + 3) = true ∧
    n = a + x.size + 8 ∧ 1 ≤ g := by
  have hg := h.1
  have hT := h.2.1
  have hn := hT.1
  have hok := hT.2
  simp only [stem, Loops.ok, Loops.ok_append, Loops.ok_dots, Bool.true_and, Bool.and_true, size_dots, Bool.and_eq_true,
    SS.size_append, SS.size, Nat.zero_add, Nat.add_zero] at hok hn
  obtain ⟨h1, h2, h3, h4⟩ := hok
  have h' : L.Unique n (SS.nil.append ((stem 2 ((dots a).append (.arc x (dots 2)))).append .nil)) g := by
    simpa [Turner.SS.append_nil, SS.append] using h
  have h0 := Loops.unique_replace (P' := (dots (a + 2)).append (.arc x (dots 4))) h' (by simp [SS.size, stem]; omega)
    (by intro e; have := congrArg (fun S => SS.size S) e; simp [SS.size, stem] at this; revert e; rw [show a + 2 = (a + 1) + 1 by omega];
        simp [stem, dots, SS.append])
    (by
      simp only [Loops.ok_append, Loops.ok_dots, Bool.true_and, size_dots, Loops.ok, Bool.and_true, Bool.and_eq_true, SS.size]
      rw [show 0 + (a + 2) = 0 + 1 + 1 + a by omega]; exact ⟨h3, h4⟩)
  have hu : L.extCtx.u = 0 := rfl
  have es := L.arcE_single (0 + 1) a 2 x
  simp only [stem, Loops.forestE_append, Loops.forestE_dots _ _ hu, Loops.forestE, Loops.arcE_stack, size_dots, SS.size_append, SS.size,
    Nat.add_zero, Int.add_zero, Int.zero_add, es] at h0
  simp only [Loops.extCtx] at h0
  refine ⟨?_, ?_, ?_, ?_, by omega, hg⟩
  · ring_nf at h0 ⊢; linarith
  · rw [show a + x.size + 7 = a + (x.size + 2 + 2) + 2 + 1 by omega]; exact h1
  · rw [show a + x.size + 6 = 1 + (a + (x.size + 2 + 2)) + 1 by omega]; exact h2
  · rw [show a + x.size + 3 = 1 + 1 + a + x.size + 1 by omega, show a + 2 = 1 + 1 + a by omega]; exact h3

/-! ## Loop energies -/

theorem interiorE_long (f : Nat → Base) {i j k l a : Nat} (ha : 6 ≤ a) (hk : k = i + 1 + a) (hl : j = l + 3) :
    interiorE f i j k l = initiation Params.internal (a + 2) + min Params.ninioMax (Int.ofNat ((a - 2) + (2 - a)) * Params.ninio) +
      mismatch Params.mismatchI (ptype (f i) (f j)) (f (i + 1)) (f (j - 1)) + mismatch Params.mismatchI (ptype (f l) (f k)) (f (l + 1)) (f (k - 1)) := by
  unfold interiorE
  obtain ⟨c, rfl⟩ : ∃ c, a = c + 6 := ⟨a - 6, by omega⟩
  rw [show k - (i + 1) = c + 6 by omega, show j - (l + 1) = 2 by omega]; rfl

theorem pair_full {w : List Base} {i j : Nat} (h : (FullTurner.full w).pair i j = true) : legalGU (site w i) (site w j) = true := by
  have : (decide (i + 4 ≤ j) && legalGU (site w i) (site w j)) = true := h
  simp only [Bool.and_eq_true] at this; exact this.2

/-- The letter check of the non-canonical-aware model: `a0 a0'` outer pair, `p p'` the next pair, `c c'` the inner pair, `x` the
first site of the bulge; the motif letters are fixed. -/
theorem typed_check : allPair (fun a0 a0' => allPair fun p p' => allPair fun c c' => allB fun x =>
    decide (0 ≤ terminal (ptype a0 a0') + table1 Params.stack (ptype a0 a0') (ptype p' p) + 230 + 240 +
      mismatch Params.mismatchI (ptype p p') x .A + mismatch Params.mismatchI (ptype c' c) .G .A -
      (terminal (ptype c c') + mismatch Params.mismatchExt (ptype c c') .A .G))) = true := by decide +kernel

/-- **NC3, non-canonical-aware model.** -/
theorem nc3_typed (x : SS) (a : Nat) (ha : 6 ≤ a) (w : List Base)
    (hm : site w a = .G ∧ site w (a + 1) = .A ∧ site w (a + x.size + 4) = .G ∧ site w (a + x.size + 5) = .A) (g : Int) :
    ¬ TUnique w (stem 2 ((dots a).append (.arc x (dots 2)))) g := by
  intro h
  obtain ⟨h0, h1, h2, h3, hn, hg⟩ := loop_accounting _ _ a x g h
  have e1 : (FullTurner.full w).ext 0 (a + x.size + 7) = terminal (ptype (site w 0) (site w (a + x.size + 7))) := by
    show extE true w.length (site w) _ _ = _
    rw [extE_eq]; simp [extV, show ¬ a + x.size + 7 + 1 < w.length by omega]
  have e2 : (FullTurner.full w).ext (a + 2) (a + x.size + 3) =
      terminal (ptype (site w (a + 2)) (site w (a + x.size + 3))) + mismatch Params.mismatchExt (ptype (site w (a + 2)) (site w (a + x.size + 3))) .A .G := by
    show extE true w.length (site w) _ _ = _
    rw [extE_eq]; simp only [extV, show 0 < a + 2 by omega, show a + x.size + 3 + 1 < w.length by omega, decide_true, ite_true]
    rw [show a + 2 - 1 = a + 1 by omega, show a + x.size + 3 + 1 = a + x.size + 4 by omega, hm.2.1, hm.2.2.1]
  have e3 : (FullTurner.full w).interior 0 (a + x.size + 7) 1 (a + x.size + 6) =
      table1 Params.stack (ptype (site w 0) (site w (a + x.size + 7))) (ptype (site w (a + x.size + 6)) (site w 1)) :=
    interiorE_stack _ rfl (by omega)
  have e4 : (FullTurner.full w).interior 1 (a + x.size + 6) (a + 2) (a + x.size + 3) =
      initiation Params.internal (a + 2) + min Params.ninioMax (Int.ofNat ((a - 2) + (2 - a)) * Params.ninio) +
      mismatch Params.mismatchI (ptype (site w 1) (site w (a + x.size + 6))) (site w 2) .A +
      mismatch Params.mismatchI (ptype (site w (a + x.size + 3)) (site w (a + 2))) .G .A := by
    show interiorE (site w) _ _ _ _ = _
    rw [interiorE_long _ (a := a) ha (by omega) (by omega)]
    rw [show a + x.size + 6 - 1 = a + x.size + 5 by omega, show a + x.size + 3 + 1 = a + x.size + 4 by omega,
      show a + 2 - 1 = a + 1 by omega, hm.2.1, hm.2.2.1, hm.2.2.2]
  rw [e1, e2, e3, e4] at h0
  have k := allB_spec (allPair_spec (allPair_spec (allPair_spec typed_check (pair_full h1)) (pair_full h2)) (pair_full h3)) (site w 2)
  simp only [decide_eq_true_eq] at k
  have i8 : 230 ≤ initiation Params.internal (a + 2) := le_initiation (lo := 8) (by decide +kernel) (by decide) (by omega)
  have asym : 240 ≤ min Params.ninioMax (Int.ofNat ((a - 2) + (2 - a)) * Params.ninio) := by
    unfold Params.ninioMax Params.ninio; rw [show (2 - a) = 0 by omega]; simp; omega
  omega

/-! ## The canonical-only model -/

theorem floppy_check : allPair (fun a0 a0' => allPair fun p p' => allPair fun c c' => allB fun z => allB fun y =>
    decide (0 ≤ terminal (ptype a0 a0') + table1 Params.stack (ptype a0 a0') (ptype p' p) + 210 + 180 +
      ilNN.getD (ptype p p') 0 + ilNN.getD (ptype c' c) 0 - (terminal (ptype c c') + mismatch Params.mismatchExt (ptype c c') z y))) = true := by
  decide +kernel

/-- **NC3, canonical-only model**: with sequence-blind loops no word has the target when `a ≥ 5`. -/
theorem nc3_floppy (x : SS) (a : Nat) (ha : 5 ≤ a) (w : List Base) (g : Int) :
    ¬ FUnique w (stem 2 ((dots a).append (.arc x (dots 2)))) g := by
  intro h
  obtain ⟨h0, h1, h2, h3, hn, hg⟩ := loop_accounting _ _ a x g h
  have e1 : (floppy w).ext 0 (a + x.size + 7) = terminal (ptype (site w 0) (site w (a + x.size + 7))) := by
    rw [show (floppy w).ext = (FullTurner.full w).ext from rfl]
    show extE true w.length (site w) _ _ = _
    rw [extE_eq]; simp [extV, show ¬ a + x.size + 7 + 1 < w.length by omega]
  have e2 : (floppy w).ext (a + 2) (a + x.size + 3) =
      terminal (ptype (site w (a + 2)) (site w (a + x.size + 3))) +
        mismatch Params.mismatchExt (ptype (site w (a + 2)) (site w (a + x.size + 3))) (site w (a + 1)) (site w (a + x.size + 4)) := by
    rw [show (floppy w).ext = (FullTurner.full w).ext from rfl]
    show extE true w.length (site w) _ _ = _
    rw [extE_eq]; simp only [extV, show 0 < a + 2 by omega, show a + x.size + 3 + 1 < w.length by omega, decide_true, ite_true]
    rw [show a + 2 - 1 = a + 1 by omega, show a + x.size + 3 + 1 = a + x.size + 4 by omega]
  have e3 : (floppy w).interior 0 (a + x.size + 7) 1 (a + x.size + 6) =
      table1 Params.stack (ptype (site w 0) (site w (a + x.size + 7))) (ptype (site w (a + x.size + 6)) (site w 1)) := by
    rw [show (floppy w).interior = interiorF (site w) from rfl]
    unfold interiorF
    rw [if_pos (by omega)]; exact interiorE_stack _ rfl (by omega)
  have e4 : (floppy w).interior 1 (a + x.size + 6) (a + 2) (a + x.size + 3) =
      initiation Params.internal (a + 2) + min Params.ninioMax (Int.ofNat ((a - 2) + (2 - a)) * Params.ninio) +
      ilNN.getD (ptype (site w 1) (site w (a + x.size + 6))) 0 + ilNN.getD (ptype (site w (a + x.size + 3)) (site w (a + 2))) 0 := by
    rw [show (floppy w).interior = interiorF (site w) from rfl]
    unfold interiorF
    rw [if_neg (by omega), show a + 2 - (1 + 1) = a by omega, show a + x.size + 6 - (a + x.size + 3 + 1) = 2 by omega]
  rw [e1, e2, e3, e4] at h0
  have q1 : (FullTurner.full w).pair 0 (a + x.size + 7) = true := h1
  have q2 : (FullTurner.full w).pair 1 (a + x.size + 6) = true := h2
  have q3 : (FullTurner.full w).pair (a + 2) (a + x.size + 3) = true := h3
  have k := allB_spec (allB_spec (allPair_spec (allPair_spec (allPair_spec floppy_check (pair_full q1)) (pair_full q2)) (pair_full q3))
    (site w (a + 1))) (site w (a + x.size + 4))
  simp only [decide_eq_true_eq] at k
  have i7 : 210 ≤ initiation Params.internal (a + 2) := le_initiation (lo := 7) (by decide +kernel) (by decide) (by omega)
  have asym : 180 ≤ min Params.ninioMax (Int.ofNat ((a - 2) + (2 - a)) * Params.ninio) := by
    unfold Params.ninioMax Params.ninio; rw [show (2 - a) = 0 by omega]; simp; omega
  omega

/-! ## Sharpness -/

def kt3Word : List Base := rna! "GCGAAGAGCCCGCCUCGGCGGGUGAGC"
def kt3Target : SS := ss! "((.....((((((....))))))..))"

theorem kt3_shape : kt3Target = stem 2 ((dots 5).append (.arc (ss! "(((((....)))))") (dots 2))) := by decide

/-- **NC3, sharpness.**  The classic kink-turn (bulge of three sites) behind a C-stem of two pairs: a certified design with
non-canonical stabilization, excluded with sequence-blind loops. -/
theorem nc3_sharp :
    kinkTurn kt3Word 1 25 7 22 = true ∧
    Certified (typed kt3Word) kt3Word.length kt3Target (ss! ".......((((((....))))))....") (-1320) 80 7230 10000 ∧
    ∀ g, ¬ FUnique kt3Word kt3Target g := by
  refine ⟨by decide, certified Certs.nc3_kt3_dp Certs.nc3_kt3_mc (by decide +kernel) (by decide +kernel) (by decide +kernel), fun g => ?_⟩
  rw [kt3_shape]; exact nc3_floppy _ 5 (le_refl 5) kt3Word g

end NonCanonical
