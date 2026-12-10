/-
Theorem K3: kissing hairpins with short stems have no design.

`kiss_short_stems`: a kissing hairpin that spans the word, whose three stems have at most two pairs each and whose gaps hold at
least three elements (unpaired sites or helices), is never the unique optimum, for every word.  The rival keeps the gap contents
and opens the three stems.  A stem of at most two pairs gains at most 3.4 kcal/mol, so the three gain at most 10.2; the
pseudoknot pays β₁ + 3 β₂ = 9.9; every element of a gap pays 0.1 more inside the pseudoknot than in the exterior loop (β₃ for a
site, β₂ for a helix, and dangling ends only lower the energy of an exterior helix).

`kiss26_undesignable`: an explicit non-trivial instance — stems of two pairs, a hairpin of three pairs in the gap between the two
hairpins — whose energy is negative for some word (`kiss26_negative`), so the impossibility is not a matter of a positive energy.
Author: Pomirleanu Vlad-Andrei
-/
import ComplexKnots.Unique
namespace ComplexKnots
open Turner (Base SS site legalGU dots)
open FullTurner (Loops Ctx ptype terminal table1 extE extE_eq extV allPair allPair_spec allB allB_spec)

/-! ## Secondary structures inside the class -/

namespace KS

theorem hasKnot_ofSS (S : SS) : (ofSS S).hasKnot = false := by
  induction S with
  | nil => rfl
  | dot r ih => exact ih
  | arc x r _ ih => exact ih

theorem tops_ofSS (S : SS) : ∀ i, (ofSS S).tops i = (S.tops i).map fun p => (p.1, ofSS p.2) := by
  induction S with
  | nil => intro i; rfl
  | dot r ih => intro i; exact ih (i + 1)
  | arc x r _ ih => intro i; simp only [ofSS, tops, SS.tops, List.map_cons, size_ofSS, ih]

end KS

namespace KM
variable (K : KM)

theorem mlLoopK_ofSS (S : SS) : ∀ i, K.mlLoopK i (KS.ofSS S) = K.mlLoop i S := by
  induction S with
  | nil => intro i; rfl
  | dot r ih => intro i; simp only [KS.ofSS, mlLoopK, Loops.mlLoop, ih]
  | arc x r _ ih => intro i; simp only [KS.ofSS, mlLoopK, Loops.mlLoop, KS.size_ofSS, ih]

theorem extLoopK_ofSS (S : SS) : ∀ i, K.extLoopK i (KS.ofSS S) = K.extLoop i S := by
  induction S with
  | nil => intro i; rfl
  | dot r ih => intro i; simp only [KS.ofSS, extLoopK, Loops.extLoop, ih]
  | arc x r _ ih => intro i; simp only [KS.ofSS, extLoopK, Loops.extLoop, KS.size_ofSS, ih]

theorem loopK_ofSS (i : Nat) (x : SS) : K.loopK i (KS.ofSS x) = K.loop i x := by
  unfold loopK Loops.loop
  rw [if_neg (by simp [KS.hasKnot_ofSS]), KS.tops_ofSS, KS.size_ofSS]
  match x.tops (i + 1) with
  | [] => rfl
  | [(k, y)] => simp [KS.size_ofSS]
  | a :: b :: t => simp only [List.map_cons, mlLoopK_ofSS]

theorem loopsK_ofSS (S : SS) : ∀ i, K.loopsK i (KS.ofSS S) = K.loops i S := by
  induction S with
  | nil => intro i; rfl
  | dot r ih => intro i; simp only [KS.ofSS, loopsK, Loops.loops, ih]
  | arc x r ihx ihr => intro i; simp only [KS.ofSS, loopsK, Loops.loops, KS.size_ofSS, ihx, ihr, loopK_ofSS]

theorem okK_ofSS (S : SS) : ∀ i, K.okK i (KS.ofSS S) = K.ok i S := by
  induction S with
  | nil => intro i; rfl
  | dot r ih => intro i; simp only [KS.ofSS, okK, Loops.ok, ih]
  | arc x r ihx ihr => intro i; simp only [KS.ofSS, okK, Loops.ok, KS.size_ofSS, ihx, ihr]

/-- Secondary structures keep their Full Turner 2004 energy. -/
theorem energyK_ofSS (S : SS) : K.energyK (KS.ofSS S) = K.energy S := by
  unfold energyK Loops.energy; rw [extLoopK_ofSS, loopsK_ofSS]

end KM

/-! ## Bounds for the model of a word -/

section
variable {w : List Base}

/-- Dangling ends never cost energy. -/
theorem ext_le_term (i j : Nat) (hl : legalGU (site w i) (site w j) = true) : (kfull w).ext i j ≤ (kfull w).term i j := by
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

/-- Number of elements of a secondary structure at its top level: unpaired sites and outermost helices. -/
def elems : SS → Nat
  | .nil => 0
  | .dot r => elems r + 1
  | .arc _ r => elems r + 1

/-- Every element of a gap pays at least 0.1 kcal/mol more inside a pseudoknot than in the exterior loop. -/
theorem gap_ext (g : SS) : ∀ x, (kfull w).ok x g = true →
    (kfull w).forestE (kfull w).extCtx x g + 10 * (elems g : Int) ≤ (kfull w).gapE x g := by
  induction g with
  | nil => intro x _; simp [elems, Loops.forestE, KM.gapE]
  | dot r ih =>
    intro x h
    have := ih (x + 1) (by simpa [Loops.ok] using h)
    simp only [KM.gapE, Loops.forestE, elems, Loops.extCtx, KM.gapCtx, beta₃] at this ⊢
    push_cast; omega
  | arc y r _ ihr =>
    intro x h
    simp only [Loops.ok, Bool.and_eq_true] at h
    have := ihr _ h.2
    have hp : legalGU (site w x) (site w (x + y.size + 1)) = true := by
      have : (decide (x + 4 ≤ x + y.size + 1) && legalGU (site w x) (site w (x + y.size + 1))) = true := h.1.1
      simp only [Bool.and_eq_true] at this; exact this.2
    have he := ext_le_term (w := w) x (x + y.size + 1) hp
    simp only [KM.gapE, Loops.forestE, elems, Loops.extCtx, KM.gapCtx, beta₂] at this he ⊢
    push_cast; omega

/-- A stem of one or two legal pairs gains at most 3.4 kcal/mol. -/
theorem stem_ge {m i j : Nat} (h1 : 1 ≤ m) (h2 : m ≤ 2) (hs : (kfull w).stemOK m i j = true) : -340 ≤ (kfull w).stemE m i j := by
  have t0 : ∀ p q, 0 ≤ (kfull w).term p q := fun p q => by
    show 0 ≤ terminal _; unfold terminal FullTurner.Params.terminalAU; split <;> decide
  have lg : ∀ {p q}, (kfull w).pair p q = true → legalGU (site w p) (site w q) = true := fun h => by
    have : (decide (_ + 4 ≤ _) && legalGU _ _) = true := h
    simp only [Bool.and_eq_true] at this; exact this.2
  rcases (by omega : m = 1 ∨ m = 2) with rfl | rfl
  · simp only [KM.stemE, KM.stackE, Nat.sub_self, Nat.add_zero, Nat.sub_zero]
    have := t0 i j; omega
  · simp only [KM.stemOK, Bool.and_eq_true, Bool.and_true] at hs
    have key : allPair (fun x y => allPair fun x' y' => decide (-340 ≤ table1 FullTurner.Params.stack (ptype x y) (ptype y' x'))) = true := by
      decide +kernel
    have k := allPair_spec (allPair_spec key (lg hs.1)) (lg hs.2)
    have e : (kfull w).interior i j (i + 1) (j - 1) = FullTurner.interiorE (site w) i j (i + 1) (j - 1) := rfl
    have hst : FullTurner.interiorE (site w) i j (i + 1) (j - 1) =
        table1 FullTurner.Params.stack (ptype (site w i) (site w j)) (ptype (site w (j - 1)) (site w (i + 1))) := by
      have hj : 1 ≤ j := by
        have := hs.1; have : (decide (i + 4 ≤ j) && _) = true := this; simp only [Bool.and_eq_true, decide_eq_true_eq] at this; omega
      exact FullTurner.interiorE_stack _ rfl (by omega)
    simp only [KM.stemE, KM.stackE, e, hst, show 2 - 1 = 1 from rfl]
    have := t0 i j; have := t0 (i + 1) (j - 1); simp only [decide_eq_true_eq] at k; omega
end

/-! ## The law -/

theorem ofSS_ne_knot (R : SS) (k : Knot) (r : KS) : KS.ofSS R ≠ .knot k r := by cases R <;> simp [KS.ofSS]

/-- The rival: the gap contents stay, the sites of the stems are unpaired. -/
def openKiss (a b c : Nat) (g₁ g₂ g₃ g₄ g₅ : SS) : SS :=
  (dots a).append (g₁.append ((dots b).append (g₂.append ((dots a).append (g₃.append ((dots c).append (g₄.append
    ((dots b).append (g₅.append (dots c))))))))))

/-- **Kissing hairpins with stems of at most two pairs and at least three gap elements have no design.** -/
theorem kiss_short_stems (w : List Base) {a b c : Nat} {g₁ g₂ g₃ g₄ g₅ : SS} (ha : a ≤ 2) (hb : b ≤ 2) (hc : c ≤ 2)
    (he : 3 ≤ elems g₁ + elems g₂ + elems g₃ + elems g₄ + elems g₅) (gap : Int) :
    ¬ KUniqueMFE w (.knot (.K a b c g₁ g₂ g₃ g₄ g₅) .nil) gap := by
  intro h
  obtain ⟨hg, ⟨hsz, hok⟩, hall⟩ := h
  simp only [KM.okK, Bool.and_true] at hok
  have hs := stemOK_of_knot hok
  have hgp := gapOK_of_knot hok
  have hpr : (Knot.K a b c g₁ g₂ g₃ g₄ g₅).proper = true := by simp only [KM.knotOK, Bool.and_eq_true] at hok; exact hok.1.1
  simp only [Knot.proper, Bool.and_eq_true, Nat.ble_eq] at hpr
  simp only [Knot.stems, Knot.gaps, List.mem_cons, List.mem_nil_iff, or_false, forall_eq_or_imp, forall_eq, Nat.zero_add] at hs hgp
  simp only [KS.size, Knot.size, Nat.add_zero] at hsz
  -- the positions of the gaps
  have e3 : a + g₁.size + b + g₂.size + a - 1 + 1 = a + g₁.size + b + g₂.size + a := by omega
  have e5 : a + g₁.size + b + g₂.size + a + g₃.size + c + g₄.size + b - 1 + 1 = a + g₁.size + b + g₂.size + a + g₃.size + c + g₄.size + b := by omega
  have e5' : a + g₁.size + b + g₂.size + a - 1 + 1 + g₃.size + c + g₄.size + b - 1 + 1 = a + g₁.size + b + g₂.size + a + g₃.size + c + g₄.size + b := by omega
  have e4 : a + g₁.size + b + g₂.size + a - 1 + 1 + g₃.size + c = a + g₁.size + b + g₂.size + a + g₃.size + c := by omega
  rw [e3, e5] at hgp
  have hR : KM.CompatK (kfull w) w.length (KS.ofSS (openKiss a b c g₁ g₂ g₃ g₄ g₅)) := by
    refine ⟨by rw [KS.size_ofSS, ← hsz]; simp [openKiss, Turner.size_dots]; omega, ?_⟩
    rw [KM.okK_ofSS]
    simp only [openKiss, Loops.ok_append, Loops.ok_dots, Bool.true_and, Bool.and_true, Turner.SS.size_append, Turner.size_dots,
      Nat.zero_add, ← Nat.add_assoc, hgp.1, hgp.2.1, hgp.2.2.1, hgp.2.2.2.1, hgp.2.2.2.2]
  have h1 := hall _ hR (ofSS_ne_knot _ _ _)
  rw [KM.energyK_ofSS, Loops.energy_forest] at h1
  have hu : (kfull w).extCtx.u = 0 := rfl
  simp only [openKiss, Loops.forestE_append, Loops.forestE_dots _ _ hu, Turner.SS.size_append, Turner.size_dots, Int.zero_add,
    Int.add_zero, Nat.zero_add, ← Nat.add_assoc] at h1
  have q1 := gap_ext (w := w) g₁ _ hgp.1
  have q2 := gap_ext (w := w) g₂ _ hgp.2.1
  have q3 := gap_ext (w := w) g₃ _ hgp.2.2.1
  have q4 := gap_ext (w := w) g₄ _ hgp.2.2.2.1
  have q5 := gap_ext (w := w) g₅ _ hgp.2.2.2.2
  have s1 := stem_ge (w := w) hpr.1.1 ha hs.1
  have s2 := stem_ge (w := w) hpr.1.2 hb hs.2.1
  have s3 := stem_ge (w := w) hpr.2 hc hs.2.2
  have eT : KM.energyK (kfull w) (.knot (.K a b c g₁ g₂ g₃ g₄ g₅) .nil) = beta₁ + KM.coreE (kfull w) 0 (.K a b c g₁ g₂ g₃ g₄ g₅) := by
    simp [KM.energyK, KM.extLoopK, KM.loopsK, kfull]
  rw [eT] at h1
  simp only [KM.coreE, Knot.nstems, Knot.stems, Knot.gaps, List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, Nat.zero_add,
    Int.add_zero, e3, e4, e5, e5'] at h1
  simp only [beta₁, beta₂] at h1
  simp only [e3, e4, e5, e5'] at s1 s2 s3
  push_cast at h1
  omega

/-- The kissing hairpin `((.[[.))(((....)))((.]].))`: stems of two pairs, a hairpin of three pairs between the two hairpins. -/
def kiss26 : KS := .knot (.K 2 2 2 (ss! ".") (ss! ".") (ss! "(((....)))") (ss! ".") (ss! ".")) .nil

/-- Its energy is negative for some word (−3.00 kcal/mol). -/
theorem kiss26_negative : KCompat (rna! "GGAGGACCGGGGAAACCCGGACCACC") kiss26 ∧ kenergy (rna! "GGAGGACCGGGGAAACCCGGACCACC") kiss26 = -300 := by
  decide +kernel

/-- **Theorem K3.**  No word has `kiss26` as its unique optimum among all structures with complex pseudoknots. -/
theorem kiss26_undesignable : ¬ KDesignable kiss26 := by
  rintro ⟨w, g, h⟩
  exact kiss_short_stems w (Nat.le_refl 2) (Nat.le_refl 2) (Nat.le_refl 2) (by decide) g h

end ComplexKnots
