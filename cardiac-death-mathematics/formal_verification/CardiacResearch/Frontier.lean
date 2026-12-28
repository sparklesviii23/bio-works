import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring

/-! A8. Finite case ledger. a = observed above, b = observed below or equal,
m = missing. u,v count incorrect above, incorrect below, respectively.
k is the number truly above among missing. All feasible strata counts are
realized by relabelling disjoint subsets of the indicated sizes. -/
namespace CardiacResearch.Frontier

def Feasible (a b m e lo hi u v k : ℕ) : Prop :=
  u ≤ a ∧ v ≤ b ∧ u + v ≤ e ∧ lo ≤ k ∧ k ≤ hi ∧ k ≤ m

def Possible (a b m e lo hi x : ℕ) : Prop :=
  ∃ u v k, Feasible a b m e lo hi u v k ∧ x = a - u + v + k

theorem sharp (a b m e lo hi x : ℕ) (hl : lo ≤ hi) (hh : hi ≤ m) :
    Possible a b m e lo hi x ↔ a - e + lo ≤ x ∧ x ≤ a + min e b + hi := by
  constructor
  · rintro ⟨u,v,k,⟨_,_,_,_,_,_⟩,_⟩
    omega
  · intro h
    by_cases h₁ : x < a + lo
    · exact ⟨a + lo - x, 0, lo, by unfold Feasible; omega, by omega⟩
    by_cases h₂ : x ≤ a + hi
    · exact ⟨0, 0, x - a, by unfold Feasible; omega, by omega⟩
    · exact ⟨0, x - a - hi, hi, by unfold Feasible; omega, by omega⟩

theorem robust (a b m e lo hi : ℕ) (hl : lo ≤ hi) (hh : hi ≤ m) :
    (∀ x, Possible a b m e lo hi x → a + b + m < 2*x) ↔
      a + b + m < 2*(a - e + lo) := by
  constructor
  · intro h
    exact h _ ((sharp a b m e lo hi _ hl hh).mpr (by omega))
  · intro h x hposs
    have := (sharp a b m e lo hi x hl hh).mp hposs
    omega

theorem cliff (a b m e lo hi : ℕ) (hl : lo ≤ hi) (hh : hi ≤ m) :
    (∀ x, Possible a b m e lo hi x → 2*x ≤ a + b + m) ↔
      2*(a + min e b + hi) ≤ a + b + m := by
  constructor
  · intro h
    exact h _ ((sharp a b m e lo hi _ hl hh).mpr (by omega))
  · intro h x hposs
    have := (sharp a b m e lo hi x hl hh).mp hposs
    omega

/-- Two states at the same observed counts force a nonzero minimax radius.
The integer version uses real-valued estimators of the count. -/
theorem midpointOptimal (a b m e lo hi : ℕ) (hl : lo ≤ hi) (hh : hi ≤ m)
    (r : ℝ) :
    (∃ z : ℝ, ∀ x, Possible a b m e lo hi x → |(x : ℝ) - z| ≤ r) ↔
      (↑(a + min e b + hi) : ℝ) - ↑(a - e + lo) ≤ 2*r := by
  have h : a - e + lo ≤ a + min e b + hi := by omega
  constructor
  · rintro ⟨z,hz⟩
    have L := abs_le.mp (hz _ ((sharp _ _ _ _ _ _ _ hl hh).mpr ⟨le_rfl,h⟩))
    have U := abs_le.mp (hz _ ((sharp _ _ _ _ _ _ _ hl hh).mpr ⟨h,le_rfl⟩))
    linarith
  · intro hwidth
    refine ⟨((↑(a + min e b + hi) : ℝ) + ↑(a - e + lo))/2, ?_⟩
    intro x hposs
    have hx := (sharp a b m e lo hi x hl hh).mp hposs
    have L : (↑(a-e+lo) : ℝ) ≤ x := Nat.cast_le.mpr hx.1
    have U : (x : ℝ) ≤ ↑(a + min e b + hi) := Nat.cast_le.mpr hx.2
    exact abs_le.mpr (by constructor <;> linarith)

/-- Input certificates concern integer transcriptions only. -/
theorem oregon : (∀ x, Possible 85 36 593 0 273 593 x → 714 < 2*x) ∧
    Possible 85 36 593 0 272 593 357 := by
  exact ⟨(robust 85 36 593 0 273 593 (by decide) (by decide)).mpr (by decide),
    (sharp 85 36 593 0 272 593 357 (by decide) (by decide)).mpr (by decide)⟩

theorem finland : (∀ x, Possible 606 110 5153 0 2329 5153 x → 5869 < 2*x) ∧
    Possible 606 110 5153 0 2328 5153 2934 := by
  exact ⟨(robust 606 110 5153 0 2329 5153 (by decide) (by decide)).mpr (by decide),
    (sharp 606 110 5153 0 2328 5153 2934 (by decide) (by decide)).mpr (by decide)⟩

theorem profid : (1193 / 25058 : ℝ) / (1567 / 107603) > 3.26925 ∧
    (1193 / 25058 : ℝ) / (1567 / 107603) < 3.26935 ∧
    (1567 / 2760 : ℝ) > 0.5677 ∧ (1567 / 2760 : ℝ) < 0.5678 ∧
    107603 * 38 < (25058 : ℕ) * 184 ∧ 107603 * 87 > (25058 : ℕ) * 341 := by
  norm_num

theorem ppv_example :
    let p : ℝ := 54 / 100000
    let x := 0.9*p/(0.9*p+0.1*(1-p))
    0.004835 < x ∧ x < 0.004845 := by
  norm_num

end CardiacResearch.Frontier
