/-
Theorem M4: a target that stays undesignable with modified nucleotides.

The target `(( ·ᵇ ( x ) ))` closes the whole word with a stem of two pairs, followed by a bulge of `b` sites on the 5' side and an
arbitrary inner structure `x`.  For every word over all eight letters (A C G U and Ψ, m1Ψ, m6A, I at any sites) and `b ≥ 4`,
the rival that opens both outer pairs is at least as good (`blunt_bulge_mod`), so the target is never the unique optimum
(`m4_undesignable`).  In Full Turner 2004 (four letters) three sites suffice (`FullTurner.blunt_bulge_undesignable` of
../turner-designability); with modified nucleotides three do not suffice for this rival: for `b = 3` the target gains up to
0.21 kcal/mol over the rival with A, C, G, U, I (`IUAAAGAAAUIC`) and up to 0.34 kcal/mol with all eight letters
(`MCAAAGAAAUII`) (tools/m4_local.py).

The energy difference depends only on seven letters (the two outer pairs, the pair behind the bulge, and the last site of the
bulge); its minimum over all letters is checked by the kernel.
Author: Pomirleanu Vlad-Andrei
-/
import Modified.Sound
import FullTurner.Local
import Modified.CertsM4
namespace Modified
open Turner (Base SS dots stem size_dots legalGU)
open FullTurner

/-! ## Finite checks over the letters -/

def allM (p : MBase → Bool) : Bool := p .A && p .C && p .G && p .U && p .P && p .M && p .S && p .I

theorem allM_spec {p : MBase → Bool} (h : allM p = true) (x : MBase) : p x = true := by
  simp only [allM, Bool.and_eq_true] at h
  cases x <;> simp only [h]

/-! ## Corrections letter by letter -/

/-- Terminal corrections of all modifications. -/
def tS (a b : MBase) : Int := (mods.map fun x => if hasTerm x then termL x a b else 0).sum
/-- Stack corrections of all modifications. -/
def sS (a b c d : MBase) : Int := (mods.map fun x => if hasStack x then stackL x a b c d else 0).sum
/-- Mismatch corrections of all modifications. -/
def mS (hl hr : Bool) (l a b r : MBase) : Int := (mods.map fun x => if hasMM x then mmL x hl hr l a b r else 0).sum

/-- The outer pair `(a, a')` at the ends of the word and its stack on `(p, p')`. -/
def f1 (a a' p p' : MBase) : Int :=
  terminal (ptype a.fallback a'.fallback) + tS a a' + table1 Params.stack (ptype a.fallback a'.fallback) (ptype p'.fallback p.fallback) + sS a a' p p'

/-- The terminal penalties of the bulge closed by `(p, p')` and `(c, c')`, minus the terminal part of `(c, c')` as an exterior helix. -/
def f2 (p p' c c' : MBase) : Int :=
  terminal (ptype p.fallback p'.fallback) + terminal (ptype c'.fallback c.fallback) + tS p p' + tS c' c -
    terminal (ptype c.fallback c'.fallback) - tS c c'

/-- Minus the mismatch of `(c, c')` as an exterior helix with the neighbours `z` and `p'`. -/
def f3 (z c c' p' : MBase) : Int :=
  -(mismatch Params.mismatchExt (ptype c.fallback c'.fallback) z.fallback p'.fallback) - mS true true z c c' p'

/-- Index of a letter. -/
def idx : MBase → Nat
  | .A => 0 | .C => 1 | .G => 2 | .U => 3 | .P => 4 | .M => 5 | .S => 6 | .I => 7

def B1 (p p' : MBase) : Int := CertsM4.b1.getD (8 * idx p + idx p') 0
def B3 (c c' p' : MBase) : Int := CertsM4.b3.getD (64 * idx c + 8 * idx c' + idx p') 0

def lg (a b : MBase) : Bool := legalGU a.fallback b.fallback

theorem check1 : (allM fun p => allM fun p' => allM fun a => allM fun a' => !(lg p p' && lg a a') || decide (B1 p p' ≤ f1 a a' p p')) = true := by
  decide +kernel
theorem check3 : (allM fun c => allM fun c' => allM fun p' => allM fun z => !lg c c' || decide (B3 c c' p' ≤ f3 z c c' p')) = true := by
  decide +kernel
theorem check2 : (allM fun p => allM fun p' => allM fun c => allM fun c' =>
    !(lg p p' && lg c c') || decide (-360 ≤ B1 p p' + f2 p p' c c' + B3 c c' p')) = true := by
  decide +kernel

theorem key_ineq {a a' p p' c c' : MBase} (z : MBase) (h1 : legalGU a.fallback a'.fallback = true) (h2 : legalGU p.fallback p'.fallback = true)
    (h3 : legalGU c.fallback c'.fallback = true) : -360 ≤ f1 a a' p p' + f2 p p' c c' + f3 z c c' p' := by
  have k1 := allM_spec (allM_spec (allM_spec (allM_spec check1 p) p') a) a'
  have k2 := allM_spec (allM_spec (allM_spec (allM_spec check2 p) p') c) c'
  have k3 := allM_spec (allM_spec (allM_spec (allM_spec check3 c) c') p') z
  have l1 : lg a a' = true := h1
  have l2 : lg p p' = true := h2
  have l3 : lg c c' = true := h3
  simp only [l1, l2, l3, Bool.and_self, Bool.not_true, Bool.false_or, decide_eq_true_eq] at k1 k2 k3
  omega

/-! ## Loop energies of the model, by letters -/

theorem has_vals : hasStack .P = true ∧ hasStack .M = true ∧ hasStack .S = true ∧ hasStack .I = true ∧
    hasTerm .P = true ∧ hasTerm .M = false ∧ hasTerm .S = true ∧ hasTerm .I = true ∧
    hasMM .P = false ∧ hasMM .M = true ∧ hasMM .S = true ∧ hasMM .I = false := by decide

theorem blt_false {a b : Nat} (h : b ≤ a) : Nat.blt a b = false := by
  rw [Bool.eq_false_iff]; intro e; rw [Nat.blt_eq] at e; omega
theorem blt_true {a b : Nat} (h : a < b) : Nat.blt a b = true := by rw [Nat.blt_eq]; exact h
theorem ble_false {a b : Nat} (h : b < a) : Nat.ble a b = false := by
  rw [Bool.eq_false_iff]; intro e; rw [Nat.ble_eq] at e; omega

section
variable (w : List MBase)

theorem fb_eq (i : Nat) : Turner.site (fallbackWord w) i = (msite w i).fallback := site_fallbackWord w i

theorem stemC_eq (n i j : Nat) : stemC w n i j =
    mS (decide (0 < i)) (decide (j + 1 < n)) (msite w (i - 1)) (msite w i) (msite w j) (msite w (j + 1)) + tS (msite w i) (msite w j) := by
  simp only [stemC, mS, tS, mmC, termC, mods, List.map_cons, List.map_nil, List.sum_cons, List.sum_nil]
  ring

theorem ext_mod (i j : Nat) : (modLoops w).ext i j =
    extV (decide (0 < i)) (decide (j + 1 < w.length)) (ptype (msite w i).fallback (msite w j).fallback) (msite w (i - 1)).fallback
      (msite w (j + 1)).fallback +
    mS (decide (0 < i)) (decide (j + 1 < w.length)) (msite w (i - 1)) (msite w i) (msite w j) (msite w (j + 1)) + tS (msite w i) (msite w j) := by
  show extE true (fallbackWord w).length (Turner.site (fallbackWord w)) i j + stemC w w.length i j = _
  rw [extE_eq, length_fallbackWord, fb_eq, fb_eq, fb_eq, fb_eq, stemC_eq]; ring

theorem mS_none (l a b r : MBase) : mS false false l a b r = 0 := by
  simp [mS, mmL, mods]

theorem stack_mod {i j k l : Nat} (hk : k = i + 1) (hl : j = l + 1) : (modLoops w).interior i j k l =
    table1 Params.stack (ptype (msite w i).fallback (msite w j).fallback) (ptype (msite w l).fallback (msite w k).fallback) +
    sS (msite w i) (msite w j) (msite w k) (msite w l) := by
  show interiorE (Turner.site (fallbackWord w)) i j k l + ilC w w.length i j k l = _
  rw [interiorE_stack _ hk hl, fb_eq, fb_eq, fb_eq, fb_eq]
  have e1 : Nat.ble ((k - (i + 1)) + (j - (l + 1))) 1 = true := by rw [Nat.ble_eq]; omega
  have e2 : Nat.blt (i + 1) k = false := blt_false (by omega)
  have e3 : Nat.blt (i + 2) k = false := blt_false (by omega)
  have e4 : Nat.blt (l + 2) j = false := blt_false (by omega)
  obtain ⟨s1, s2, s3, s4, t1, t2, t3, t4, m1, m2, m3, m4⟩ := has_vals
  simp only [ilC, e1, e2, e3, e4, sS, stackC, mods, List.map_cons, List.map_nil, List.sum_cons, List.sum_nil,
    s1, s2, s3, s4, t1, t2, t3, t4, m1, m2, m3, m4, Bool.and_true, Bool.and_false, Bool.false_and, Bool.or_false,
    Bool.false_eq_true, ite_false, ite_true]
  ring

theorem bulge_mod {i j k l b : Nat} (hb : 4 ≤ b) (hk : k = i + 1 + b) (hl : j = l + 1) : (modLoops w).interior i j k l =
    initiation Params.bulge b + terminal (ptype (msite w i).fallback (msite w j).fallback) + terminal (ptype (msite w l).fallback (msite w k).fallback) +
    tS (msite w i) (msite w j) + tS (msite w l) (msite w k) := by
  show interiorE (Turner.site (fallbackWord w)) i j k l + ilC w w.length i j k l = _
  rw [interiorE_bulge_left _ (b := b) (by omega) hk hl, fb_eq, fb_eq, fb_eq, fb_eq]
  have e1 : Nat.ble ((k - (i + 1)) + (j - (l + 1))) 1 = false := ble_false (by omega)
  have e2 : Nat.blt (l + 1) j = false := blt_false (by omega)
  have e3 : Nat.blt (i + 2) k = true := blt_true (by omega)
  obtain ⟨s1, s2, s3, s4, t1, t2, t3, t4, m1, m2, m3, m4⟩ := has_vals
  simp only [ilC, e1, e2, e3, tS, termC, mods, List.map_cons, List.map_nil, List.sum_cons, List.sum_nil,
    s1, s2, s3, s4, t1, t2, t3, t4, m1, m2, m3, m4, Bool.and_true, Bool.and_false, Bool.false_and, Bool.true_or, Bool.or_false,
    Bool.false_eq_true, ite_false, ite_true]
  ring

end

/-! ## The theorem -/

/-- The energy accounting for any loop model: if the blunt target were the unique optimum, the four loop terms that differ from
the rival with both outer pairs open would beat it. -/
theorem blunt_accounting (L : Loops) (n b : Nat) (x : SS) (g : Int) (hb : 2 ≤ b) (h : L.Unique n (stem 2 ((dots b).append (.arc x .nil))) g) :
    L.ext 0 (b + x.size + 5) + L.interior 0 (b + x.size + 5) 1 (b + x.size + 4) + L.interior 1 (b + x.size + 4) (b + 2) (b + x.size + 3) + g ≤
      L.ext (b + 2) (b + x.size + 3) ∧
    L.pair 0 (b + x.size + 5) = true ∧ L.pair 1 (b + x.size + 4) = true ∧ L.pair (b + 2) (b + x.size + 3) = true ∧ n = b + x.size + 6 ∧ 1 ≤ g := by
  have hg := h.1
  have hT := h.2.1
  have hn := hT.1
  have hok := hT.2
  simp only [stem, Loops.ok, Loops.ok_append, Loops.ok_dots, Bool.true_and, Bool.and_true, size_dots, Bool.and_eq_true,
    SS.size_append, SS.size, Nat.zero_add, Nat.add_zero] at hok hn
  obtain ⟨h1, h2, h3, h4⟩ := hok
  have h' : L.Unique n (SS.nil.append ((stem 2 ((dots b).append (.arc x .nil))).append .nil)) g := by
    simpa [Turner.SS.append_nil, SS.append] using h
  have h0 := Loops.unique_replace (P' := (dots (b + 2)).append (.arc x (dots 2))) h' (by simp [SS.size, stem]; omega)
    (by rw [show b + 2 = (b + 1) + 1 by omega]; simp [stem, dots, SS.append])
    (by
      simp only [Loops.ok_append, Loops.ok_dots, Bool.true_and, size_dots, Loops.ok, Bool.and_true, Bool.and_eq_true, SS.size]
      rw [show 0 + (b + 2) = 0 + 1 + 1 + b by omega]; exact ⟨h3, h4⟩)
  have hu : L.extCtx.u = 0 := rfl
  have es := L.arcE_single (0 + 1) b 0 x
  simp only [dots] at es
  simp only [stem, Loops.forestE_append, Loops.forestE_dots _ _ hu, Loops.forestE, Loops.arcE_stack, size_dots, SS.size_append, SS.size,
    Nat.add_zero, Int.add_zero, Int.zero_add, es, SS.size] at h0
  simp only [Loops.extCtx] at h0
  refine ⟨?_, ?_, ?_, ?_, by omega, hg⟩
  · ring_nf at h0 ⊢; linarith
  · rw [show b + x.size + 5 = b + (x.size + 2) + 2 + 1 by omega]; exact h1
  · rw [show b + x.size + 4 = 1 + (b + (x.size + 2)) + 1 by omega]; exact h2
  · rw [show b + x.size + 3 = 1 + 1 + b + x.size + 1 by omega, show b + 2 = 1 + 1 + b by omega]; exact h3

/-- **The rival with both outer pairs open is never worse**, for every word of the extended alphabet and every inner structure. -/
theorem blunt_bulge_mod (x : SS) (b : Nat) (hb : 4 ≤ b) (w : List MBase) (g : Int) :
    ¬ MUniqueMFE w (stem 2 ((dots b).append (.arc x .nil))) g := by
  intro h
  obtain ⟨h0, h1, h2, h3, hn, hg⟩ := blunt_accounting (modLoops w) w.length b x g (by omega) h
  have lg : ∀ {i j : Nat}, (modLoops w).pair i j = true → legalGU (msite w i).fallback (msite w j).fallback = true := by
    intro i j hp
    have : (decide (i + 4 ≤ j) && legalGU (Turner.site (fallbackWord w) i) (Turner.site (fallbackWord w) j)) = true := hp
    simp only [Bool.and_eq_true, fb_eq] at this
    exact this.2
  rw [ext_mod, ext_mod, stack_mod w (by omega) (by omega), bulge_mod w hb (by omega) (by omega)] at h0
  have d1 : decide (0 < 0) = false := by decide
  have d2 : decide (b + x.size + 5 + 1 < w.length) = false := by simp; omega
  have d3 : decide (0 < b + 2) = true := by simp
  have d4 : decide (b + x.size + 3 + 1 < w.length) = true := by simp; omega
  rw [d1, d2, d3, d4, mS_none] at h0
  have e3 : b + 2 - 1 = b + 1 := by omega
  have e4 : b + x.size + 3 + 1 = b + x.size + 4 := by omega
  rw [e3, e4] at h0
  have key := key_ineq (msite w (b + 1)) (lg h1) (lg h2) (lg h3)
  have hb4 : 360 ≤ initiation Params.bulge b := le_initiation (lo := 4) (by decide +kernel) (by decide) hb
  simp only [f1, f2, f3, extV, e3, e4, Bool.false_eq_true, ite_false, ite_true, Int.add_zero] at key h0
  omega

/-- **Theorem M4.**  No word over the eight letters A C G U Ψ m1Ψ m6A I has the blunt target `(( ·ᵇ (x) ))` as its unique optimum
when the bulge has at least four sites, for every inner structure `x`. -/
theorem m4_undesignable (x : SS) (b : Nat) (hb : 4 ≤ b) :
    ¬ MDesignable [.A, .C, .G, .U, .P, .M, .S, .I] (stem 2 ((dots b).append (.arc x .nil))) := by
  rintro ⟨w, g, -, h⟩
  exact blunt_bulge_mod x b hb w g h

/-- A concrete instance: `((....(...)))`, 13 sites. -/
theorem m4_example : ¬ MDesignable [.A, .C, .G, .U, .P, .M, .S, .I] (ss! "((....(...)))") := by
  have : (ss! "((....(...)))") = stem 2 ((dots 4).append (.arc (dots 3) .nil)) := by decide
  rw [this]; exact m4_undesignable _ 4 (le_refl 4)

end Modified
