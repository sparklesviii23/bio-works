import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity

namespace CardiacResearch.Completion
noncomputable section
/-- Additional events in L and H within known-label budgets p and q,
plus a shared budget u whose labels are unknown. -/
def feasible (p q u x y : ℕ) : Prop :=
  ∃ i j k l : ℕ, i ≤ p ∧ j ≤ q ∧ k+l ≤ u ∧ x = i+k ∧ y = j+l

def share (a b : ℕ) : ℝ := (a:ℝ) / (a+b:ℝ)

theorem monotone {a b c d : ℕ} (h : a ≤ c) (k : d ≤ b)
    (h₁ : 0 < a+b) (h₂ : 0 < c+d) : share a b ≤ share c d := by
  have h₃ : (0:ℝ) < a + (b:ℝ) := by exact_mod_cast h₁
  have h₄ : (0:ℝ) < c + (d:ℝ) := by exact_mod_cast h₂
  unfold share
  rw [div_le_div_iff₀ h₃ h₄]
  have hx : (a:ℝ)*d ≤ (c:ℝ)*b := by exact_mod_cast Nat.mul_le_mul h k
  linarith

theorem sharp_completion (a b p q u : ℕ) (h : 0 < a+b) :
    (∀ x y, feasible p q u x y →
      share a (b+(q+u)) ≤ share (a+x) (b+y) ∧ share (a+x) (b+y) ≤ share (a+(p+u)) b) ∧
    feasible p q u 0 (q+u) ∧ feasible p q u (p+u) 0 := by
  refine ⟨?_,⟨0,q,0,u,by omega⟩,⟨p,0,u,0,by omega⟩⟩
  rintro x y ⟨i,j,k,l,_,_,_,_,_⟩
  constructor <;> apply monotone <;> omega

theorem music_certificate :
    share 10 (28+(1+2)) = 10/41 ∧ share (10+(4+2)) 28 = 4/11 ∧
    share 22 (58+(3+2)) = 22/85 ∧ share (22+(6+2)) 58 = 15/44 ∧
    (4:ℝ)/11 < 1/2 ∧ (15:ℝ)/44 < 1/2 := by norm_num [share]
end
end CardiacResearch.Completion
