import RNA.Structure
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Data.List.OfFn
import Mathlib.Data.Fintype.Prod

/-!
# Combinatorial RNA design: models, structures, and the decision problems

The types `RNA.Nucleotide`, `RNA.Sequence n`, `RNA.Arc n` and
`RNA.SecondaryStructure n` come from the RNA library that the package
`rna-designability` uses.  A `Model` adds a weight for every ordered pair of
letters and a minimum span `θ`: an arc `(i, j)` is legal when its weight is
positive and `θ < j - i`.
-/

set_option autoImplicit false

namespace RNAComplexity

open RNA

/-- Dot-bracket symbols. -/
inductive Br where
  | op | cl | dot
  deriving DecidableEq, Repr

/-- A pairing model: pair weights (`0` means "cannot pair") and a minimum span. -/
structure Model where
  wt : Nucleotide → Nucleotide → ℕ
  θ : ℕ

/-- Watson--Crick pairs with weight one. -/
def wcWt (x y : Nucleotide) : ℕ := if y = x.comp then 1 else 0

theorem wcWt_pos (x y : Nucleotide) : 0 < wcWt x y ↔ Compatible x y := by
  cases x <;> cases y <;> decide

/-- The wobble pairs `GU` and `UG`. -/
def IsGU (x y : Nucleotide) : Prop := (x = .G ∧ y = .U) ∨ (x = .U ∧ y = .G)

instance (x y : Nucleotide) : Decidable (IsGU x y) := by unfold IsGU; infer_instance

/-- Watson--Crick and wobble pairs, all of weight one. -/
def unitWt (x y : Nucleotide) : ℕ := if y = x.comp then 1 else if IsGU x y then 1 else 0

/-- Watson--Crick pairs of weight two and wobble pairs of weight one. -/
def weightedWt (x y : Nucleotide) : ℕ := if y = x.comp then 2 else if IsGU x y then 1 else 0

/-- Strict Watson--Crick model with minimum span `θ`. -/
def wc (θ : ℕ) : Model := ⟨wcWt, θ⟩
/-- Unit wobble model. -/
def unitGU : Model := ⟨unitWt, 0⟩
/-- Weighted wobble model. -/
def weightedGU : Model := ⟨weightedWt, 0⟩

variable {n : ℕ}

/-- Every arc of the structure is a legal pair of the word. -/
def Legal (m : Model) (w : Sequence n) (S : SecondaryStructure n) : Prop :=
  ∀ a ∈ S.arcs, 0 < m.wt (w a.left) (w a.right) ∧ m.θ < a.right.val - a.left.val

/-- Total weight of a structure. -/
def score (m : Model) (w : Sequence n) (S : SecondaryStructure n) : ℕ :=
  ∑ a ∈ S.arcs, m.wt (w a.left) (w a.right)

/-- `w` designs `T`: the target is legal and every other legal structure has a
strictly smaller score. -/
def Designs (m : Model) (w : Sequence n) (T : SecondaryStructure n) : Prop :=
  Legal m w T ∧ ∀ S : SecondaryStructure n, Legal m w S → S ≠ T → score m w S < score m w T

/-- The dot-bracket string of a structure. -/
noncomputable def str (S : SecondaryStructure n) : List Br := by
  classical
  exact List.ofFn fun i : Fin n =>
    if ∃ a ∈ S.arcs, a.left = i then Br.op else if ∃ a ∈ S.arcs, a.right = i then Br.cl else Br.dot

@[simp] theorem str_length (S : SecondaryStructure n) : (str S).length = n := by
  classical
  simp [str]

/-- A design problem: a pairing model and a constraint on the composition of words. -/
structure Variant where
  model : Model
  ok : List Nucleotide → Prop

/-- No constraint on the word. -/
def free (m : Model) : Variant := ⟨m, fun _ => True⟩

/-- Number of `C` and `G` letters. -/
def gc (w : List Nucleotide) : ℕ := w.countP fun x => x = .C ∨ x = .G

/-- No four consecutive equal letters. -/
def RunLe3 (w : List Nucleotide) : Prop :=
  ∀ (p q : List Nucleotide) (x : Nucleotide), w ≠ p ++ x :: x :: x :: x :: q

/-- GC content between 40 and 60 percent, and runs of length at most three. -/
def Balanced (w : List Nucleotide) : Prop :=
  2 * w.length ≤ 5 * gc w ∧ 5 * gc w ≤ 3 * w.length ∧ RunLe3 w

/-- Strict Watson--Crick model with the composition constraints. -/
def balancedWC : Variant := ⟨wc 0, Balanced⟩

/-- **The decision problem.**  The instance is a string over `(`, `)`, `.`.
It is a yes-instance when it is the dot-bracket string of a structure that some
admissible word designs. -/
def Yes (v : Variant) (t : List Br) : Prop :=
  ∃ S : SecondaryStructure t.length, str S = t ∧
    ∃ w : Sequence t.length, v.ok (List.ofFn w) ∧ Designs v.model w S

/-- For `wc 0` the definition agrees with `RNA.UniqueDesigns`. -/
theorem designs_wc_iff (w : Sequence n) (T : SecondaryStructure n) :
    Designs (wc 0) w T ↔ UniqueDesigns w T := by
  have hleg : ∀ S : SecondaryStructure n, Legal (wc 0) w S ↔ StructureCompatible w S := by
    intro S
    constructor
    · intro h a ha
      exact (wcWt_pos _ _).1 (h a ha).1
    · intro h a ha
      have h1 := h a ha
      rw [compatible_iff_eq_comp] at h1
      have h2 := a.ordered
      refine ⟨by simp [wc, wcWt, h1], ?_⟩
      show 0 < _
      have : a.left.val < a.right.val := h2
      omega
  have hsc : ∀ S : SecondaryStructure n, StructureCompatible w S →
      score (wc 0) w S = pairCount S := by
    intro S hS
    unfold score pairCount
    rw [Finset.card_eq_sum_ones]
    refine Finset.sum_congr rfl fun a ha => ?_
    have h1 := hS a ha
    rw [compatible_iff_eq_comp] at h1
    simp [wc, wcWt, h1]
  constructor
  · rintro ⟨h1, h2⟩
    refine ⟨(hleg T).1 h1, fun S hS hne => ?_⟩
    have := h2 S ((hleg S).2 hS) hne
    rwa [hsc S hS, hsc T ((hleg T).1 h1)] at this
  · rintro ⟨h1, h2⟩
    refine ⟨(hleg T).2 h1, fun S hS hne => ?_⟩
    have := h2 S ((hleg S).1 hS) hne
    rwa [hsc S ((hleg S).1 hS), hsc T h1]

end RNAComplexity
