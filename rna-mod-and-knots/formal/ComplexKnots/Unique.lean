/-
Kernel soundness of certificates for unique optima among all structures with complex pseudoknots.

A pass along the target (`avoidForestK`, `avoidArcK`) shows that every structure different from the target costs at least the
threshold: a structure that leaves the target at some element is bounded by the tables; a pseudoknot with the same span but a
different shape by the bound of its shape (`avoidShapes`); a pseudoknot with the same shape but different gap contents by the
pass of `FullTurner.avoidForest` in the first gap that differs (`avoidGaps`).  The result is `uniqueK_of_check`.
Author: Pomirleanu Vlad-Andrei
-/
import ComplexKnots.Check
namespace ComplexKnots
open Turner (Base SS allFrom allFrom_spec)
open FullTurner (Loops Ctx Cert Valid RowValid validCheck valid_of_check avoidForest avoid_sound)

namespace Knot

/-- Type, stem lengths and gap sizes. -/
def params : Knot → List Nat
  | H a b g₁ g₂ g₃ => [0, a, b, g₁.size, g₂.size, g₃.size]
  | K a b c g₁ g₂ g₃ g₄ g₅ => [1, a, b, c, g₁.size, g₂.size, g₃.size, g₄.size, g₅.size]

end Knot

namespace KS

/-- `t` consists of the single helix `(k, l)`. -/
def isOnly (t : List (Nat × KS)) (k l : Nat) : Bool :=
  match t with
  | [(k0, y0)] => k == k0 && l == k0 + y0.size + 1
  | _ => false

end KS

namespace KM
section Avoid
variable (K : KM) (n : Nat) (d : KCert)

/-- Helices `(i, k)`, `k < e`, other than `skip`, followed by anything with at least `m - 1` branches, cost at least `θ`. -/
def arcsGE (c : KCtx) (t : Nat → Nat → Int) (m i e skip : Nat) (θ : Int) : Bool :=
  allFrom (fun k => Nat.beq k skip || !K.pair i k || decide (θ ≤ c.br i k + d.V i k + t (m - 1) (k + 1))) (e - (i + 1)) (i + 1)

/-- Pseudoknots on `[i, q]`, `q < e`, `q ≠ skip`, followed by anything, cost at least `θ`. -/
def knotsGE (c : KCtx) (t : Nat → Nat → Int) (m i e skip : Nat) (θ : Int) : Bool :=
  allFrom (fun q => Nat.beq q skip || decide (θ ≤ c.kn + d.N i q + t (m - 2) (q + 1))) (e - (i + 1)) (i + 1)

/-- All inner pairs except the single one of `t`. -/
def interiorOKK (i j : Nat) (t : List (Nat × KS)) (θ : Int) : Bool :=
  allFrom (fun k => allFrom (fun l => !K.pair k l || KS.isOnly t k l || decide (θ ≤ K.interior i j k l + d.V k l))
    (j - (k + 1)) (k + 1)) (j - (i + 1)) (i + 1)

/-- All shapes on `[i, j]` with parameters different from `skip` cost at least `θ`. -/
def avoidShapes (i j : Nat) (skip : List Nat) (θ : Int) : Bool :=
  allFrom (fun e => !K.pair i e || allFrom (fun s => !K.pair s j ||
    K.stemAll i e (fun a => !decide (i + a ≤ s) || K.stemAll s j (fun b =>
      !(decide (s + b ≤ e - a + 1) && decide (e + 1 ≤ j - b + 1)) ||
      decide ([0, a, b, s - (i + a), e - a + 1 - (s + b), j - b + 1 - (e + 1)] = skip) || decide (θ ≤ K.hLB d i e a s j b))
      (n + 1) 1) (n + 1) 1) (e - (i + 1)) (i + 1)) (j - (i + 1)) (i + 1) &&
  allFrom (fun e => !K.pair i e || allFrom (fun u => !K.pair u j ||
    allFrom (fun s => allFrom (fun t => !K.pair s t ||
      K.stemAll i e (fun a => !decide (i + a ≤ s) || K.stemAll s t (fun b =>
        !decide (s + b ≤ e - a + 1) || K.stemAll u j (fun c =>
          !(decide (u + c ≤ t - b + 1) && decide (t + 1 ≤ j - c + 1)) ||
          decide ([1, a, b, c, s - (i + a), e - a + 1 - (s + b), u - (e + 1), t - b + 1 - (u + c), j - c + 1 - (t + 1)] = skip) ||
          decide (θ ≤ K.kLB d i e a s t b u j c))
          (n + 1) 1) (n + 1) 1) (n + 1) 1) (j - (u + 1)) (u + 1)) (e - (i + 1)) (i + 1)) (j - (e + 1)) (e + 1)) (j - (i + 1)) (i + 1)

/-- Gap contents: every list of contents different from the target's (same positions and sizes) costs at least `θ`. -/
def avoidGaps : List (Nat × SS) → Int → Bool
  | [], _ => true
  | (x, g) :: rest, θ =>
    avoidForest K.toLoops d.c (2 * g.size + 2) K.gapCtx (fun _ i => d.G i (x + g.size)) 0 x g
      (θ - (rest.map fun p => d.G p.1 (p.1 + p.2.size)).sum) &&
    avoidGaps rest (θ - K.gapE x g)

/-- Every pseudoknot with the span of `k` other than `k` costs at least `θ`. -/
def avoidKnotK (i : Nat) (k : Knot) (θ : Int) : Bool :=
  K.avoidShapes n d i (i + k.size - 1) k.params θ &&
  K.avoidGaps d (k.gaps i) (θ - beta₂ * k.nstems - ((k.stems i).map fun s => K.stemE s.2.2 s.1 s.2.1).sum)

mutual
/-- Every content `x' ≠ y` of the helix at site `i` costs at least `θ`. -/
def avoidArcK : Nat → Nat → KS → Int → Bool
  | 0, _, _, _ => false
  | s + 1, i, y, θ =>
    let j := i + y.size + 1
    if y.hasKnot then
      K.interiorOKK d i j [] θ && decide (θ ≤ K.hairpin i j) &&
      avoidForestK s K.mlK (fun m i => d.R m i j) 2 (i + 1) y (θ - K.mlClose i j)
    else
      K.interiorOKK d i j (y.tops (i + 1)) θ &&
      (match y.tops (i + 1) with
      | [] => decide (θ ≤ K.mlClose i j + d.R 2 (i + 1) j)
      | [(k, z)] =>
          decide (θ ≤ K.hairpin i j) && decide (θ ≤ K.mlClose i j + d.R 2 (i + 1) j) &&
          avoidArcK s k z (θ - K.interior i j k (k + z.size + 1))
      | _ :: _ :: _ =>
          decide (θ ≤ K.hairpin i j) &&
          avoidForestK s K.mlK (fun m i => d.R m i j) 2 (i + 1) y (θ - K.mlClose i j))
/-- Every forest `S ≠ y` on the interval of `y` with at least `m` branches costs at least `θ`. -/
def avoidForestK : Nat → KCtx → (Nat → Nat → Int) → Nat → Nat → KS → Int → Bool
  | 0, _, _, _, _, _, _ => false
  | s + 1, c, t, m, i, y, θ =>
    match y with
    | .nil => true
    | .dot r =>
        K.arcsGE d c t m i (i + r.size + 1) 0 θ && KM.knotsGE d c t m i (i + r.size + 1) 0 θ &&
        avoidForestK s c t m (i + 1) r (θ - c.u)
    | .arc x r =>
        let k0 := i + x.size + 1
        decide (θ ≤ c.u + t m (i + 1)) && K.arcsGE d c t m i (i + x.size + r.size + 2) k0 θ &&
        KM.knotsGE d c t m i (i + x.size + r.size + 2) 0 θ &&
        avoidArcK s i x (θ - c.br i k0 - t (m - 1) (k0 + 1)) &&
        avoidForestK s c t (m - 1) (k0 + 1) r (θ - c.br i k0 - d.V i k0)
    | .knot k r =>
        let q0 := i + k.size - 1
        decide (1 ≤ k.size) && decide (θ ≤ c.u + t m (i + 1)) && K.arcsGE d c t m i (i + k.size + r.size) 0 θ &&
        KM.knotsGE d c t m i (i + k.size + r.size) q0 θ &&
        K.avoidKnotK n d i k (θ - c.kn - t (m - 2) (q0 + 1)) &&
        avoidForestK s c t (m - 2) (q0 + 1) r (θ - c.kn - K.coreE i k)
end

def uniqueCheckK (T : KS) (gap : Int) : Bool :=
  decide (1 ≤ gap) && decide (K.CompatK n T) && K.validCheckK n d &&
  K.avoidForestK n d (2 * n + 2) K.extK (fun _ i => d.W i) 0 0 T (K.energyK T + gap)

end Avoid
end KM

/-! ## Soundness of the parts -/

section Parts
variable {K : KM} {n : Nat} {d : KCert}

theorem arcsGE_spec {c : KM.KCtx} {t : Nat → Nat → Int} {m i e skip : Nat} {θ : Int} (h : K.arcsGE d c t m i e skip θ = true)
    {k : Nat} (h1 : i < k) (h2 : k < e) (hne : k ≠ skip) (hp : K.pair i k = true) : θ ≤ c.br i k + d.V i k + t (m - 1) (k + 1) := by
  have h3 := allFrom_spec h k (by omega) (by omega)
  have hb : Nat.beq k skip = false := Bool.eq_false_iff.2 fun e => hne (Nat.eq_of_beq_eq_true e)
  simpa [hb, hp] using h3

theorem knotsGE_spec {c : KM.KCtx} {t : Nat → Nat → Int} {m i e skip : Nat} {θ : Int} (h : KM.knotsGE d c t m i e skip θ = true)
    {q : Nat} (h1 : i < q) (h2 : q < e) (hne : q ≠ skip) : θ ≤ c.kn + d.N i q + t (m - 2) (q + 1) := by
  have h3 := allFrom_spec h q (by omega) (by omega)
  have hb : Nat.beq q skip = false := Bool.eq_false_iff.2 fun e => hne (Nat.eq_of_beq_eq_true e)
  simpa [hb] using h3

theorem interiorOKK_spec {i j : Nat} {t : List (Nat × KS)} {θ : Int} (h : K.interiorOKK d i j t θ = true) {k l : Nat}
    (hik : i < k) (hkl : k < l) (hlj : l < j) (hp : K.pair k l = true) (hne : KS.isOnly t k l = false) :
    θ ≤ K.interior i j k l + d.V k l := by
  have h1 := allFrom_spec h k (by omega) (by omega)
  have h2 := allFrom_spec h1 l (by omega) (by omega)
  simpa [hp, hne] using h2

/-- The bound of a shape is a lower bound of every pseudoknot of that shape. -/
theorem shape_bound (hv : ValidK K n d) {i : Nat} {k : Knot} (hn : i + k.size ≤ n) (hok : K.knotOK i k = true) :
    (∀ a b g₁ g₂ g₃, k = .H a b g₁ g₂ g₃ →
      K.hLB d i (i + a + g₁.size + b + g₂.size + a - 1) a (i + a + g₁.size) (i + k.size - 1) b ≤ K.coreE i k) ∧
    (∀ a b c g₁ g₂ g₃ g₄ g₅, k = .K a b c g₁ g₂ g₃ g₄ g₅ →
      K.kLB d i (i + a + g₁.size + b + g₂.size + a - 1) a (i + a + g₁.size)
        (i + a + g₁.size + b + g₂.size + a - 1 + 1 + g₃.size + c + g₄.size + b - 1) b
        (i + a + g₁.size + b + g₂.size + a - 1 + 1 + g₃.size) (i + k.size - 1) c ≤ K.coreE i k) := by
  have gb : ∀ {x : Nat} {g : SS}, x + g.size ≤ n → K.ok x g = true → d.G x (x + g.size) ≤ K.gapE x g := gap_bound hv
  have hg := gapOK_of_knot hok
  have hpr : k.proper = true := by simp only [KM.knotOK, Bool.and_eq_true] at hok; exact hok.1.1
  refine ⟨fun a b g₁ g₂ g₃ hk => ?_, fun a b c g₁ g₂ g₃ g₄ g₅ hk => ?_⟩
  · subst hk
    simp only [Knot.proper, Bool.and_eq_true, Nat.ble_eq] at hpr
    simp only [Knot.gaps, List.mem_cons, List.mem_nil_iff, or_false, forall_eq_or_imp, forall_eq] at hg
    simp only [Knot.size] at hn ⊢
    have q1 := gb (x := i + a) (g := g₁) (by omega) hg.1
    have q2 := gb (x := i + a + g₁.size + b) (g := g₂) (by omega) hg.2.1
    have q3 := gb (x := i + a + g₁.size + b + g₂.size + a - 1 + 1) (g := g₃) (by omega) hg.2.2
    rw [show i + a + g₁.size + b + g₂.size = i + a + g₁.size + b + g₂.size + a - 1 - a + 1 by omega] at q2
    rw [show i + a + g₁.size + b + g₂.size + a - 1 + 1 + g₃.size = i + (2 * a + 2 * b + g₁.size + g₂.size + g₃.size) - 1 - b + 1 by omega] at q3
    simp only [KM.coreE, Knot.nstems, Knot.stems, Knot.gaps, List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, KM.hLB]
    rw [show i + a + g₁.size + b + g₂.size + a - 1 + g₃.size + b = i + (2 * a + 2 * b + g₁.size + g₂.size + g₃.size) - 1 by omega]
    omega
  · subst hk
    simp only [Knot.proper, Bool.and_eq_true, Nat.ble_eq] at hpr
    simp only [Knot.gaps, List.mem_cons, List.mem_nil_iff, or_false, forall_eq_or_imp, forall_eq] at hg
    simp only [Knot.size] at hn ⊢
    have q1 := gb (x := i + a) (g := g₁) (by omega) hg.1
    have q2 := gb (x := i + a + g₁.size + b) (g := g₂) (by omega) hg.2.1
    have q3 := gb (x := i + a + g₁.size + b + g₂.size + a - 1 + 1) (g := g₃) (by omega) hg.2.2.1
    have q4 := gb (x := i + a + g₁.size + b + g₂.size + a - 1 + 1 + g₃.size + c) (g := g₄) (by omega) hg.2.2.2.1
    have q5 := gb (x := i + a + g₁.size + b + g₂.size + a - 1 + 1 + g₃.size + c + g₄.size + b - 1 + 1) (g := g₅) (by omega) hg.2.2.2.2
    rw [show i + a + g₁.size + b + g₂.size = i + a + g₁.size + b + g₂.size + a - 1 - a + 1 by omega] at q2
    rw [show i + a + g₁.size + b + g₂.size + a - 1 + 1 + g₃.size + c + g₄.size =
      i + a + g₁.size + b + g₂.size + a - 1 + 1 + g₃.size + c + g₄.size + b - 1 - b + 1 by omega] at q4
    rw [show i + a + g₁.size + b + g₂.size + a - 1 + 1 + g₃.size + c + g₄.size + b - 1 + 1 + g₅.size =
      i + (2 * a + 2 * b + 2 * c + g₁.size + g₂.size + g₃.size + g₄.size + g₅.size) - 1 - c + 1 by omega] at q5
    simp only [KM.coreE, Knot.nstems, Knot.stems, Knot.gaps, List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, KM.kLB]
    rw [show i + a + g₁.size + b + g₂.size + a - 1 + 1 + g₃.size + c + g₄.size + b - 1 + g₅.size + c =
      i + (2 * a + 2 * b + 2 * c + g₁.size + g₂.size + g₃.size + g₄.size + g₅.size) - 1 by omega]
    omega

theorem avoidShapes_spec (hv : ValidK K n d) {i j : Nat} {skip : List Nat} {θ : Int} (h : K.avoidShapes n d i j skip θ = true)
    {k : Knot} (hn : i + k.size ≤ n) (hj : i + k.size - 1 = j) (hok : K.knotOK i k = true) (hne : k.params ≠ skip) :
    θ ≤ K.coreE i k := by
  have hs := stemOK_of_knot hok
  have hpr : k.proper = true := by simp only [KM.knotOK, Bool.and_eq_true] at hok; exact hok.1.1
  have hsb := shape_bound hv hn hok
  simp only [KM.avoidShapes, Bool.and_eq_true] at h
  cases k with
  | H a b g₁ g₂ g₃ =>
    simp only [Knot.proper, Bool.and_eq_true, Nat.ble_eq] at hpr
    simp only [Knot.stems, List.mem_cons, List.mem_nil_iff, or_false, forall_eq_or_imp, forall_eq] at hs
    simp only [Knot.size] at hn hj
    have b1 := hsb.1 a b g₁ g₂ g₃ rfl
    simp only [Knot.size] at b1
    rw [hj] at b1
    have p1 := stemOK_pair hs.1 hpr.1
    have p2 := stemOK_pair hs.2 hpr.2
    rw [show i + a + g₁.size + b + g₂.size + a - 1 + g₃.size + b = j by omega] at hs p2
    have c1 := allFrom_spec h.1 (i + a + g₁.size + b + g₂.size + a - 1) (by omega) (by omega)
    simp only [p1, Bool.not_true, Bool.false_or] at c1
    have c2 := allFrom_spec c1 (i + a + g₁.size) (by omega) (by omega)
    simp only [p2, Bool.not_true, Bool.false_or] at c2
    have c3 := stemAll_spec c2 a (by omega) (by omega) hs.1
    simp only [decide_eq_true (show i + a ≤ i + a + g₁.size by omega), Bool.not_true, Bool.false_or] at c3
    have c4 := stemAll_spec c3 b (by omega) (by omega) hs.2
    simp only [Bool.and_true, decide_eq_true (show i + a + g₁.size + b ≤ i + a + g₁.size + b + g₂.size + a - 1 - a + 1 by omega),
      decide_eq_true (show i + a + g₁.size + b + g₂.size + a - 1 + 1 ≤ j - b + 1 by omega), Bool.not_true, Bool.false_or] at c4
    have hp : [0, a, b, i + a + g₁.size - (i + a), i + a + g₁.size + b + g₂.size + a - 1 - a + 1 - (i + a + g₁.size + b),
        j - b + 1 - (i + a + g₁.size + b + g₂.size + a - 1 + 1)] = (Knot.H a b g₁ g₂ g₃).params := by
      rw [show i + a + g₁.size - (i + a) = g₁.size by omega,
        show i + a + g₁.size + b + g₂.size + a - 1 - a + 1 - (i + a + g₁.size + b) = g₂.size by omega,
        show j - b + 1 - (i + a + g₁.size + b + g₂.size + a - 1 + 1) = g₃.size by omega]; rfl
    rw [hp] at c4
    simp only [decide_eq_true_eq, decide_eq_false hne, Bool.false_or] at c4
    omega
  | K a b c g₁ g₂ g₃ g₄ g₅ =>
    simp only [Knot.proper, Bool.and_eq_true, Nat.ble_eq] at hpr
    simp only [Knot.stems, List.mem_cons, List.mem_nil_iff, or_false, forall_eq_or_imp, forall_eq] at hs
    simp only [Knot.size] at hn hj
    have b1 := hsb.2 a b c g₁ g₂ g₃ g₄ g₅ rfl
    simp only [Knot.size] at b1
    rw [hj] at b1
    have p1 := stemOK_pair hs.1 hpr.1.1
    have p2 := stemOK_pair hs.2.1 hpr.1.2
    have p3 := stemOK_pair hs.2.2 hpr.2
    rw [show i + a + g₁.size + b + g₂.size + a - 1 + 1 + g₃.size + c + g₄.size + b - 1 + g₅.size + c = j by omega] at hs p3
    have c1 := allFrom_spec h.2 (i + a + g₁.size + b + g₂.size + a - 1) (by omega) (by omega)
    simp only [p1, Bool.not_true, Bool.false_or] at c1
    have c2 := allFrom_spec c1 (i + a + g₁.size + b + g₂.size + a - 1 + 1 + g₃.size) (by omega) (by omega)
    simp only [p3, Bool.not_true, Bool.false_or] at c2
    have c3 := allFrom_spec (allFrom_spec c2 (i + a + g₁.size) (by omega) (by omega))
      (i + a + g₁.size + b + g₂.size + a - 1 + 1 + g₃.size + c + g₄.size + b - 1) (by omega) (by omega)
    simp only [p2, Bool.not_true, Bool.false_or] at c3
    have c4 := stemAll_spec c3 a (by omega) (by omega) hs.1
    simp only [decide_eq_true (show i + a ≤ i + a + g₁.size by omega), Bool.not_true, Bool.false_or] at c4
    have c5 := stemAll_spec c4 b (by omega) (by omega) hs.2.1
    simp only [ decide_eq_true (show i + a + g₁.size + b ≤ i + a + g₁.size + b + g₂.size + a - 1 - a + 1 by omega),
      Bool.not_true, Bool.false_or] at c5
    have c6 := stemAll_spec c5 c (by omega) (by omega) hs.2.2
    simp only [Bool.and_true,
      decide_eq_true (show i + a + g₁.size + b + g₂.size + a - 1 + 1 + g₃.size + c ≤
        i + a + g₁.size + b + g₂.size + a - 1 + 1 + g₃.size + c + g₄.size + b - 1 - b + 1 by omega),
      decide_eq_true (show i + a + g₁.size + b + g₂.size + a - 1 + 1 + g₃.size + c + g₄.size + b - 1 + 1 ≤ j - c + 1 by omega),
      Bool.not_true, Bool.false_or] at c6
    have hp : [1, a, b, c, i + a + g₁.size - (i + a), i + a + g₁.size + b + g₂.size + a - 1 - a + 1 - (i + a + g₁.size + b),
        i + a + g₁.size + b + g₂.size + a - 1 + 1 + g₃.size - (i + a + g₁.size + b + g₂.size + a - 1 + 1),
        i + a + g₁.size + b + g₂.size + a - 1 + 1 + g₃.size + c + g₄.size + b - 1 - b + 1 - (i + a + g₁.size + b + g₂.size + a - 1 + 1 + g₃.size + c),
        j - c + 1 - (i + a + g₁.size + b + g₂.size + a - 1 + 1 + g₃.size + c + g₄.size + b - 1 + 1)] = (Knot.K a b c g₁ g₂ g₃ g₄ g₅).params := by
      rw [show i + a + g₁.size - (i + a) = g₁.size by omega,
        show i + a + g₁.size + b + g₂.size + a - 1 - a + 1 - (i + a + g₁.size + b) = g₂.size by omega,
        show i + a + g₁.size + b + g₂.size + a - 1 + 1 + g₃.size - (i + a + g₁.size + b + g₂.size + a - 1 + 1) = g₃.size by omega,
        show i + a + g₁.size + b + g₂.size + a - 1 + 1 + g₃.size + c + g₄.size + b - 1 - b + 1 -
          (i + a + g₁.size + b + g₂.size + a - 1 + 1 + g₃.size + c) = g₄.size by omega,
        show j - c + 1 - (i + a + g₁.size + b + g₂.size + a - 1 + 1 + g₃.size + c + g₄.size + b - 1 + 1) = g₅.size by omega]; rfl
    rw [hp] at c6
    simp only [decide_eq_true_eq, decide_eq_false hne, Bool.false_or] at c6
    omega

theorem gaps_le_list (hv : ValidK K n d) : ∀ (L L' : List (Nat × SS)), L'.map Prod.fst = L.map Prod.fst →
    L'.map (fun p => p.2.size) = L.map (fun p => p.2.size) → (∀ p ∈ L, p.1 + p.2.size ≤ n) → (∀ p ∈ L', K.ok p.1 p.2 = true) →
    (L.map fun p => d.G p.1 (p.1 + p.2.size)).sum ≤ (L'.map fun p => K.gapE p.1 p.2).sum
  | [], [], _, _, _, _ => Int.le_refl _
  | [], _ :: _, h, _, _, _ => by simp at h
  | _ :: _, [], h, _, _, _ => by simp at h
  | (x, g) :: L, (x', g') :: L', h1, h2, hn, h3 => by
    simp only [List.map_cons, List.cons.injEq] at h1 h2
    have hb := hn (x, g) (List.mem_cons_self ..)
    have q := gap_bound hv (x := x') (g := g') (by simp only at hb; omega) (h3 (x', g') (List.mem_cons_self ..))
    rw [h1.1, h2.1] at q
    have ih := gaps_le_list hv L L' h1.2 h2.2 (fun p hp => hn p (List.mem_cons_of_mem _ hp)) (fun p hp => h3 p (List.mem_cons_of_mem _ hp))
    simp only [List.map_cons, List.sum_cons]
    rw [h1.1]
    omega

theorem avoidGaps_spec (hv : ValidK K n d) : ∀ (L : List (Nat × SS)) (θ : Int), K.avoidGaps d L θ = true →
    (∀ p ∈ L, p.1 + p.2.size ≤ n) → ∀ L' : List (Nat × SS), L'.map Prod.fst = L.map Prod.fst →
    L'.map (fun p => p.2.size) = L.map (fun p => p.2.size) → (∀ p ∈ L', K.ok p.1 p.2 = true) → L' ≠ L →
    θ ≤ (L'.map fun p => K.gapE p.1 p.2).sum
  | [], _, _, _, [], _, _, _, hne => absurd rfl hne
  | [], _, _, _, _ :: _, h, _, _, _ => by simp at h
  | _ :: _, _, _, _, [], h, _, _, _ => by simp at h
  | (x, g) :: L, θ, h, hn, (x', g') :: L', h1, h2, h3, hne => by
    simp only [KM.avoidGaps, Bool.and_eq_true] at h
    simp only [List.map_cons, List.cons.injEq] at h1 h2
    obtain ⟨rfl, h1⟩ := h1
    have hxg := hn (x', g) (List.mem_cons_self ..)
    simp only [List.map_cons, List.sum_cons]
    by_cases hg : g' = g
    · subst hg
      have hne' : L' ≠ L := fun e => hne (by rw [e])
      have := avoidGaps_spec hv L _ h.2 (fun p hp => hn p (List.mem_cons_of_mem _ hp)) L' h1 h2.2
        (fun p hp => h3 p (List.mem_cons_of_mem _ hp)) hne'
      omega
    · have hok := h3 (x', g') (List.mem_cons_self ..)
      have a1 := (avoid_sound hv.ss _).2 K.gapCtx (fun _ i => d.G i (x' + g.size)) 0 x' g _ g' h.1 (hv.gap _ hxg) h2.1 hxg hok hg
        (by omega) (by omega)
      have a2 := gaps_le_list hv L L' h1 h2.2 (fun p hp => hn p (List.mem_cons_of_mem _ hp)) (fun p hp => h3 p (List.mem_cons_of_mem _ hp))
      simp only [KM.gapE] at a1 a2 ⊢
      omega

/-- Knots with the same parameters differ at most in their gap contents. -/
theorem params_eq {k k' : Knot} (h : k'.params = k.params) (i : Nat) :
    k'.nstems = k.nstems ∧ k'.stems i = k.stems i ∧ (k'.gaps i).map Prod.fst = (k.gaps i).map Prod.fst ∧
    (k'.gaps i).map (fun p => p.2.size) = (k.gaps i).map (fun p => p.2.size) ∧ (k' ≠ k → k'.gaps i ≠ k.gaps i) ∧ k'.size = k.size := by
  cases k <;> cases k' <;> simp only [Knot.params, List.cons.injEq, reduceCtorEq, false_and, and_false] at h
  · obtain ⟨-, rfl, rfl, h1, h2, h3, -⟩ := h
    refine ⟨rfl, ?_, ?_, ?_, ?_, ?_⟩
    · simp only [Knot.stems, h1, h2, h3]
    · simp only [Knot.gaps, List.map_cons, List.map_nil, h1, h2]
    · simp only [Knot.gaps, List.map_cons, List.map_nil, h1, h2, h3]
    · intro hne he
      simp only [Knot.gaps, List.cons.injEq, Prod.mk.injEq, and_true] at he
      exact hne (by rw [he.1.2, he.2.1.2, he.2.2.2])
    · simp only [Knot.size, h1, h2, h3]
  · obtain ⟨-, rfl, rfl, rfl, h1, h2, h3, h4, h5, -⟩ := h
    refine ⟨rfl, ?_, ?_, ?_, ?_, ?_⟩
    · simp only [Knot.stems, h1, h2, h3, h4, h5]
    · simp only [Knot.gaps, List.map_cons, List.map_nil, h1, h2, h3, h4]
    · simp only [Knot.gaps, List.map_cons, List.map_nil, h1, h2, h3, h4, h5]
    · intro hne he
      simp only [Knot.gaps, List.cons.injEq, Prod.mk.injEq, and_true] at he
      exact hne (by rw [he.1.2, he.2.1.2, he.2.2.1.2, he.2.2.2.1.2, he.2.2.2.2.2])
    · simp only [Knot.size, h1, h2, h3, h4, h5]

theorem gaps_bound_of_knot {i : Nat} {k : Knot} (hn : i + k.size ≤ n) (hpr : k.proper = true) : ∀ p ∈ k.gaps i, p.1 + p.2.size ≤ n := by
  cases k with
  | H a b g₁ g₂ g₃ =>
    simp only [Knot.proper, Bool.and_eq_true, Nat.ble_eq] at hpr
    simp only [Knot.size] at hn
    simp only [Knot.gaps, List.mem_cons, List.mem_nil_iff, or_false, forall_eq_or_imp, forall_eq]
    omega
  | K a b c g₁ g₂ g₃ g₄ g₅ =>
    simp only [Knot.proper, Bool.and_eq_true, Nat.ble_eq] at hpr
    simp only [Knot.size] at hn
    simp only [Knot.gaps, List.mem_cons, List.mem_nil_iff, or_false, forall_eq_or_imp, forall_eq]
    omega

/-- **Every other pseudoknot with the same span costs at least the threshold.** -/
theorem avoidKnotK_spec (hv : ValidK K n d) {i : Nat} {k : Knot} {θ : Int} (h : K.avoidKnotK n d i k θ = true)
    (hn : i + k.size ≤ n) (hok : K.knotOK i k = true) {k' : Knot} (hs : k'.size = k.size) (hok' : K.knotOK i k' = true)
    (hne : k' ≠ k) : θ ≤ K.coreE i k' := by
  simp only [KM.avoidKnotK, Bool.and_eq_true] at h
  by_cases hp : k'.params = k.params
  · obtain ⟨e1, e2, e3, e4, e5, -⟩ := params_eq hp i
    have hpr : k.proper = true := by simp only [KM.knotOK, Bool.and_eq_true] at hok; exact hok.1.1
    have := avoidGaps_spec hv (k.gaps i) _ h.2 (gaps_bound_of_knot hn hpr) (k'.gaps i) e3 e4 (gapOK_of_knot hok') (e5 hne)
    simp only [KM.coreE, e1, e2]
    omega
  · exact avoidShapes_spec hv h.1 (by omega) (by omega) hok' hp

end Parts

namespace KS

theorem size_pos_of_ok {K : KM} : ∀ {S : KS} {i : Nat}, K.okK i S = true → S ≠ nil → 1 ≤ S.size
  | nil, _, _, h => absurd rfl h
  | dot r, _, _, _ => by simp [size]
  | arc x r, _, _, _ => by simp only [size]; omega
  | knot k r, _, hok, _ => by
    simp only [KM.okK, Bool.and_eq_true, KM.knotOK] at hok
    have := Knot.size_ge hok.1.1.1; simp only [size]; omega

/-- Two structures without pseudoknots at the top level, of equal size and with the same outermost helices, are equal. -/
theorem eq_of_tops : ∀ (x y : KS) (i : Nat), x.size = y.size → x.hasKnot = false → y.hasKnot = false → x.tops i = y.tops i → x = y
  | nil, nil, _, _, _, _, _ => rfl
  | nil, dot r, _, h, _, _, _ => by simp [size] at h
  | nil, arc x r, _, h, _, _, _ => by simp [size] at h
  | nil, knot _ _, _, _, _, h, _ => by simp [hasKnot] at h
  | dot r, nil, _, h, _, _, _ => by simp [size] at h
  | knot _ _, _, _, _, h, _, _ => by simp [hasKnot] at h
  | _, knot _ _, _, _, _, h, _ => by simp [hasKnot] at h
  | arc x r, nil, _, h, _, _, _ => by simp [size] at h
  | dot r, dot r', i, h, h1, h2, h3 => by
    simp only [size, hasKnot, tops] at h h1 h2 h3
    rw [eq_of_tops r r' (i + 1) (by omega) h1 h2 h3]
  | arc x r, arc x' r', i, h, h1, h2, h3 => by
    simp only [size, hasKnot, tops, List.cons.injEq, Prod.mk.injEq] at h h1 h2 h3
    obtain ⟨⟨-, rfl⟩, h3⟩ := h3
    rw [eq_of_tops r r' (i + x.size + 2) (by omega) h1 h2 h3]
  | dot r, arc x' r', i, h, h1, h2, h3 => by
    simp only [size, hasKnot, tops] at h h1 h2 h3
    cases ht : r.tops (i + 1) with
    | nil => rw [ht] at h3; simp at h3
    | cons p t =>
      rw [ht] at h3
      obtain ⟨hp, -⟩ := List.cons.inj h3
      have := (KS.tops_range r (i + 1) p.1 p.2 (by rw [ht]; exact List.mem_cons_self ..)).1
      have h4 : p.1 = i := by rw [hp]
      exact absurd this (by omega)
  | arc x r, dot r', i, h, h1, h2, h3 => by
    simp only [size, hasKnot, tops] at h h1 h2 h3
    cases ht : r'.tops (i + 1) with
    | nil => rw [ht] at h3; simp at h3
    | cons p t =>
      rw [ht] at h3
      obtain ⟨hp, -⟩ := List.cons.inj h3
      have := (KS.tops_range r' (i + 1) p.1 p.2 (by rw [ht]; exact List.mem_cons_self ..)).1
      have h4 : p.1 = i := by rw [← hp]
      exact absurd this (by omega)

end KS

section AvoidSound
variable {K : KM} {n : Nat} {d : KCert}

theorem okK_tops_mem {S : KS} {i : Nat} (h : K.okK i S = true) {k : Nat} {y : KS} (hm : (k, y) ∈ S.tops i) : K.okK (k + 1) y = true :=
  (K.ok_topsK S i h k y hm).2

/-- **Every structure different from the target costs at least the threshold.** -/
theorem avoid_soundK (hv : ValidK K n d) : ∀ s : Nat,
    (∀ i y θ x', K.avoidArcK n d s i y θ = true → x'.size = y.size → i + y.size + 1 < n → K.okK (i + 1) y = true →
      K.okK (i + 1) x' = true → x' ≠ y → θ ≤ K.arcEK i x') ∧
    (∀ c t m i y θ S, K.avoidForestK n d s c t m i y θ = true → RowValidK K d.V d.N c t (i + y.size) →
      S.size = y.size → i + y.size ≤ n → K.okK i y = true → K.okK i S = true → S ≠ y → m ≤ 2 → m ≤ S.branches →
      θ ≤ K.forestK c i S) := by
  intro s
  induction s with
  | zero => exact ⟨fun _ _ _ _ h => by simp [KM.avoidArcK] at h, fun _ _ _ _ _ _ _ h => by simp [KM.avoidForestK] at h⟩
  | succ s ih =>
    obtain ⟨ihA, ihF⟩ := ih
    refine ⟨?_, ?_⟩
    · intro i y θ x' h hs hn hoky hok hne
      have hb0 : i + 1 + x'.size ≤ n := by rw [hs]; omega
      have hV := arcs_boundK hv x' (i + 1) hb0 hok
      have hrow : RowValidK K d.V d.N K.mlK (fun m q => d.R m q (i + y.size + 1)) (i + 1 + y.size) := by
        rw [show i + 1 + y.size = i + y.size + 1 by omega]; exact hv.inner _ (by omega)
      -- the competitor is a multiloop and the target loop is not: bounded by `R 2`
      have hml : decide (θ ≤ K.mlClose i (i + y.size + 1) + d.R 2 (i + 1) (i + y.size + 1)) = true →
          (x'.hasKnot = true ∨ 2 ≤ (x'.tops (i + 1)).length) → θ ≤ K.arcEK i x' := by
        intro hd hl
        rw [K.arcEK_multi hl, hs]
        have hb : 2 ≤ x'.branches := by
          rcases hl with hl | hl
          · exact KS.two_le_branches hl
          · exact Nat.le_trans hl (KS.tops_le_branches x' _)
        have h2 := forest_boundK hv rfl (hv.inner (i + y.size + 1) (by omega)) x' (i + 1) 2 (by omega) hok hV (by omega) hb (by omega)
        have h3 := of_decide_eq_true hd
        omega
      by_cases hyk : y.hasKnot = true
      · simp only [KM.avoidArcK, hyk, ite_true, Bool.and_eq_true] at h
        obtain ⟨⟨hint, hhp⟩, hf⟩ := h
        by_cases hxk : x'.hasKnot = true
        · rw [K.arcEK_multi (Or.inl hxk), hs]
          have := ihF K.mlK _ 2 (i + 1) y _ x' hf hrow hs (by omega) hoky hok hne (by omega) (KS.two_le_branches hxk)
          omega
        · have hxk' : x'.hasKnot = false := by simpa using hxk
          match hx : x'.tops (i + 1) with
          | [] => rw [K.arcEK_hairpin hxk' hx, hs]; exact of_decide_eq_true hhp
          | [(k, z')] =>
            have hm : (k, z') ∈ x'.tops (i + 1) := by rw [hx]; exact List.mem_cons_self ..
            have hr := x'.tops_range _ _ _ hm
            have hk := K.ok_topsK x' _ hok _ _ hm
            rw [K.arcEK_interior hxk' hx, hs]
            have h1 := interiorOKK_spec hint (k := k) (l := k + z'.size + 1) (by omega) (by omega) (by omega) hk.1 (by simp [KS.isOnly])
            have h2 := hV k z' hm
            omega
          | a :: b :: t =>
            have hl : 2 ≤ (x'.tops (i + 1)).length := by rw [hx]; simp
            rw [K.arcEK_multi (Or.inr hl), hs]
            have hb : 2 ≤ x'.branches := Nat.le_trans hl (KS.tops_le_branches x' _)
            have := ihF K.mlK _ 2 (i + 1) y _ x' hf hrow hs (by omega) hoky hok hne (by omega) hb
            omega
      · have hyk' : y.hasKnot = false := by simpa using hyk
        simp only [KM.avoidArcK, hyk', Bool.false_eq_true, ite_false, Bool.and_eq_true] at h
        obtain ⟨hint, h⟩ := h
        by_cases hxk : x'.hasKnot = true
        · match hy : y.tops (i + 1) with
          | [] => rw [hy] at h; exact hml h (Or.inl hxk)
          | [(k, z)] => rw [hy] at h; simp only [Bool.and_eq_true] at h; exact hml h.1.2 (Or.inl hxk)
          | a' :: b' :: t' =>
            rw [hy] at h; simp only [Bool.and_eq_true] at h
            rw [K.arcEK_multi (Or.inl hxk), hs]
            have := ihF K.mlK _ 2 (i + 1) y _ x' h.2 hrow hs (by omega) hoky hok hne (by omega) (KS.two_le_branches hxk)
            omega
        · have hxk' : x'.hasKnot = false := by simpa using hxk
          match hx : x'.tops (i + 1) with
          | [] =>
            rw [K.arcEK_hairpin hxk' hx, hs]
            match hy : y.tops (i + 1) with
            | [] => exact absurd (KS.eq_of_tops x' y (i + 1) hs hxk' hyk' (by rw [hx, hy])) hne
            | [(k, z)] => rw [hy] at h; simp only [Bool.and_eq_true] at h; exact of_decide_eq_true h.1.1
            | a :: b :: t => rw [hy] at h; simp only [Bool.and_eq_true] at h; exact of_decide_eq_true h.1
          | [(k, z')] =>
            have hm : (k, z') ∈ x'.tops (i + 1) := by rw [hx]; exact List.mem_cons_self ..
            have hr := x'.tops_range _ _ _ hm
            have hk := K.ok_topsK x' _ hok _ _ hm
            rw [K.arcEK_interior hxk' hx, hs]
            by_cases ho : KS.isOnly (y.tops (i + 1)) k (k + z'.size + 1) = true
            · match hy : y.tops (i + 1) with
              | [] => rw [hy] at ho; simp [KS.isOnly] at ho
              | a :: b :: t => rw [hy] at ho; simp [KS.isOnly] at ho
              | [(k0, z)] =>
                rw [hy] at ho h
                simp only [KS.isOnly, Bool.and_eq_true, beq_iff_eq] at ho
                obtain ⟨rfl, hz⟩ := ho
                have hz : z'.size = z.size := by omega
                simp only [Bool.and_eq_true] at h
                have hzne : z' ≠ z := by
                  rintro rfl
                  exact hne (KS.eq_of_tops x' y (i + 1) hs hxk' hyk' (by rw [hx, hy]))
                have hokz : K.okK (k + 1) z = true := okK_tops_mem hoky (by rw [hy]; exact List.mem_cons_self ..)
                have := ihA k z _ z' h.2 hz (by omega) hokz hk.2 hzne
                rw [hz]
                omega
            · have h1 := interiorOKK_spec hint (k := k) (l := k + z'.size + 1) (by omega) (by omega) (by omega) hk.1 (by simpa using ho)
              have h2 := hV k z' hm
              omega
          | a :: b :: t =>
            have hl : 2 ≤ (x'.tops (i + 1)).length := by rw [hx]; simp
            match hy : y.tops (i + 1) with
            | [] => rw [hy] at h; exact hml h (Or.inr hl)
            | [(k, z)] => rw [hy] at h; simp only [Bool.and_eq_true] at h; exact hml h.1.2 (Or.inr hl)
            | a' :: b' :: t' =>
              rw [hy] at h; simp only [Bool.and_eq_true] at h
              rw [K.arcEK_multi (Or.inr hl), hs]
              have hb : 2 ≤ x'.branches := Nat.le_trans hl (KS.tops_le_branches x' _)
              have := ihF K.mlK _ 2 (i + 1) y _ x' h.2 hrow hs (by omega) hoky hok hne (by omega) hb
              omega
    · intro c t m i y θ S h hrow hs hn hoky hok hne h2 hm
      have hV := arcs_boundK hv S i (by omega) hok
      -- common bounds for a competitor that starts with a helix or a pseudoknot
      have harc : ∀ {x r}, S = .arc x r → (i + x.size + 1 < i + y.size → θ ≤ c.br i (i + x.size + 1) + d.V i (i + x.size + 1) + t (m - 1) (i + x.size + 1 + 1)) →
          θ ≤ K.forestK c i S := by
        intro x r hS hb
        subst hS
        have hp := K.ok_topsK (.arc x r) i hok i x (by simp [KS.tops])
        simp only [KS.size] at hs
        simp only [KS.branches] at hm
        simp only [KM.okK, Bool.and_eq_true] at hok
        have h3 := hb (by omega)
        have h4 := hV i x (by simp [KS.tops])
        have h5 := forest_boundK hv rfl hrow r (i + x.size + 2) (m - 1) (by omega) hok.2
          (fun k y h => hV k y (by simp [KS.tops, h])) (by omega) (by omega) (by omega)
        rw [show i + x.size + 1 + 1 = i + x.size + 2 by omega] at h3
        simp only [KM.forestK]; omega
      have hknot : ∀ {k r}, S = .knot k r → (i + k.size - 1 < i + y.size → i < i + k.size - 1 → θ ≤ c.kn + d.N i (i + k.size - 1) + t (m - 2) (i + k.size - 1 + 1)) →
          θ ≤ K.forestK c i S := by
        intro k r hS hb
        subst hS
        simp only [KS.size] at hs
        simp only [KS.branches] at hm
        simp only [KM.okK, Bool.and_eq_true] at hok
        have hsz := Knot.size_ge (by simp only [KM.knotOK, Bool.and_eq_true] at hok; exact hok.1.1.1)
        have h3 := hb (by omega) (by omega)
        have h4 := hv.knot i k (by omega) hok.1
        have h5 := forest_boundK hv rfl hrow r (i + k.size) (m - 2) (by omega) hok.2
          (fun kk y h => hV kk y (by simpa [KS.tops] using h)) (by omega) (by omega) (by omega)
        rw [show i + k.size - 1 + 1 = i + k.size by omega] at h3
        simp only [KM.forestK]; omega
      have hdot : ∀ {r}, S = .dot r → θ ≤ c.u + t m (i + 1) → θ ≤ K.forestK c i S := by
        intro r hS hb
        subst hS
        simp only [KS.size] at hs
        simp only [KS.branches] at hm
        have h5 := forest_boundK hv rfl hrow r (i + 1) m (by omega) (by simpa [KM.okK] using hok) hV h2 hm (by omega)
        simp only [KM.forestK]; omega
      cases y with
      | nil =>
        have := KS.size_pos_of_ok hok (fun e => hne e)
        simp only [KS.size] at hs; omega
      | dot r =>
        simp only [KM.avoidForestK, Bool.and_eq_true] at h
        obtain ⟨⟨ha, hk⟩, hr⟩ := h
        simp only [KS.size] at hs hn hrow
        cases S with
        | nil => simp [KS.size] at hs
        | dot r' =>
          simp only [KS.size] at hs
          have hrow' : RowValidK K d.V d.N c t (i + 1 + r.size) := by rw [show i + 1 + r.size = i + (r.size + 1) by omega]; exact hrow
          have := ihF c t m (i + 1) r _ r' hr hrow' (by omega) (by omega) (by simpa [KM.okK] using hoky) (by simpa [KM.okK] using hok)
            (fun e => hne (by rw [e])) h2 (by simpa [KS.branches] using hm)
          simp only [KM.forestK]; omega
        | arc x' r' =>
          have hp := K.ok_topsK (.arc x' r') i hok i x' (by simp [KS.tops])
          exact harc rfl fun hlt => by simp only [KS.size] at hlt hs; exact arcsGE_spec ha (by omega) (by omega) (by omega) hp.1
        | knot k' r' => exact hknot rfl fun hlt hgt => by simp only [KS.size] at hlt hs; exact knotsGE_spec hk hgt (by omega) (by omega)
      | arc x r =>
        simp only [KM.avoidForestK, Bool.and_eq_true] at h
        obtain ⟨⟨⟨⟨hu, ha⟩, hk⟩, hx⟩, hr⟩ := h
        simp only [KS.size] at hs hn hrow
        simp only [KM.okK, Bool.and_eq_true] at hoky
        cases S with
        | nil => simp [KS.size] at hs
        | dot r' => exact hdot rfl (of_decide_eq_true hu)
        | knot k' r' => exact hknot rfl fun hlt hgt => by simp only [KS.size] at hlt hs; exact knotsGE_spec hk hgt (by omega) (by omega)
        | arc x' r' =>
          have hp := K.ok_topsK (.arc x' r') i hok i x' (by simp [KS.tops])
          simp only [KS.size] at hs
          simp only [KS.branches] at hm
          simp only [KM.okK, Bool.and_eq_true] at hok
          have h4 := hV i x' (by simp [KS.tops])
          have e1 : i + x'.size + 1 + 1 = i + x'.size + 2 := by omega
          have h5 := forest_boundK hv rfl hrow r' (i + x'.size + 2) (m - 1) (by omega) hok.2
            (fun k y h => hV k y (by simp [KS.tops, h])) (by omega) (by omega) (by omega)
          by_cases hxs : x'.size = x.size
          · by_cases hxx : x' = x
            · subst hxx
              have hrr : r' ≠ r := fun e => hne (by rw [e])
              have hrow' : RowValidK K d.V d.N c t (i + x'.size + 1 + 1 + r.size) := by
                rw [show i + x'.size + 1 + 1 + r.size = i + (x'.size + r.size + 2) by omega]; exact hrow
              have := ihF c t (m - 1) (i + x'.size + 1 + 1) r _ r' hr hrow' (by omega) (by omega)
                (by rw [e1]; exact hoky.2) (by rw [e1]; exact hok.2) hrr (by omega) (by omega)
              rw [e1] at this
              simp only [KM.forestK]; omega
            · have := ihA i x _ x' hx hxs (by omega) hoky.1.2 hp.2 hxx
              rw [show i + x.size + 1 + 1 = i + x.size + 2 by omega] at this
              rw [hxs] at h5
              simp only [KM.forestK]
              rw [hxs]; omega
          · have h3 := arcsGE_spec ha (k := i + x'.size + 1) (by omega) (by omega) (by omega) hp.1
            rw [e1] at h3
            simp only [KM.forestK]; omega
      | knot k r =>
        simp only [KM.avoidForestK, Bool.and_eq_true] at h
        obtain ⟨⟨⟨⟨⟨h0, hu⟩, ha⟩, hk⟩, hkk⟩, hr⟩ := h
        simp only [KS.size] at hs hn hrow
        simp only [KM.okK, Bool.and_eq_true] at hoky
        cases S with
        | nil => simp only [KS.size] at hs; have := of_decide_eq_true h0; omega
        | dot r' => exact hdot rfl (of_decide_eq_true hu)
        | arc x' r' =>
          have hp := K.ok_topsK (.arc x' r') i hok i x' (by simp [KS.tops])
          exact harc rfl fun hlt => by simp only [KS.size] at hlt hs; exact arcsGE_spec ha (by omega) (by omega) (by omega) hp.1
        | knot k' r' =>
          simp only [KS.size] at hs
          simp only [KS.branches] at hm
          simp only [KM.okK, Bool.and_eq_true] at hok
          have hszk := Knot.size_ge (by simp only [KM.knotOK, Bool.and_eq_true] at hoky; exact hoky.1.1.1)
          have hszk' := Knot.size_ge (by simp only [KM.knotOK, Bool.and_eq_true] at hok; exact hok.1.1.1)
          by_cases hks : k'.size = k.size
          · by_cases hkk' : k' = k
            · subst hkk'
              have hrr : r' ≠ r := fun e => hne (by rw [e])
              have hrow' : RowValidK K d.V d.N c t (i + k'.size - 1 + 1 + r.size) := by
                rw [show i + k'.size - 1 + 1 + r.size = i + (k'.size + r.size) by omega]; exact hrow
              have e1 : i + k'.size - 1 + 1 = i + k'.size := by omega
              have := ihF c t (m - 2) (i + k'.size - 1 + 1) r _ r' hr hrow' (by omega) (by omega)
                (by rw [e1]; exact hoky.2) (by rw [e1]; exact hok.2) hrr (by omega) (by omega)
              rw [e1] at this
              simp only [KM.forestK]; omega
            · have h1 := avoidKnotK_spec hv hkk (by omega) hoky.1 hks hok.1 hkk'
              have h5 := forest_boundK hv rfl hrow r' (i + k'.size) (m - 2) (by omega) hok.2
                (fun kk y h => hV kk y (by simpa [KS.tops] using h)) (by omega) (by omega) (by omega)
              rw [show i + k.size - 1 + 1 = i + k'.size by omega] at h1
              simp only [KM.forestK]; omega
          · exact hknot rfl fun hlt hgt => by simp only [KS.size] at hlt hs; exact knotsGE_spec hk hgt (by omega) (by omega)

/-- **Soundness of the certificate check for unique optima among all structures with complex pseudoknots.** -/
theorem uniqueK_of_check {T : KS} {gap : Int} (h : K.uniqueCheckK n d T gap = true) : K.UniqueK n T gap := by
  simp only [KM.uniqueCheckK, Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨⟨⟨hg, hT⟩, hv⟩, ha⟩ := h
  have hv' := validK_of_check hv
  refine ⟨hg, hT, fun S hS hne => ?_⟩
  have e1 := K.energy_forestK T
  have e2 := K.energy_forestK S
  have := (avoid_soundK hv' _).2 K.extK (fun _ i => d.W i) 0 0 T _ S ha (by rw [Nat.zero_add, hT.1]; exact hv'.outer)
    (by rw [hS.1, hT.1]) (by rw [Nat.zero_add, hT.1]; exact Nat.le_refl n) hT.2 hS.2 hne (by omega) (Nat.zero_le _)
  omega

end AvoidSound



end ComplexKnots
