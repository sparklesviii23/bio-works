import BalancedDesign.RivalCheck
namespace RNA.Balanced.Table
/-- Each row index encodes an assignment. The new head variable selects the
upper or lower half. Doubling a column preserves all older variables. -/
def width : Nat → Nat
  | 0 => 1
  | k+1 => width k + width k

def column : (k : Nat) → Nat → BitVec (width k)
  | 0, _ => 0
  | k+1, 0 => BitVec.allOnes (width k) ++ (0 : BitVec (width k))
  | k+1, i+1 => column k i ++ column k i

private theorem low {w} {t : Nat} (a b : BitVec w) (h : t < w) :
    (a ++ b).getLsbD t = b.getLsbD t := by rw [BitVec.getLsbD_append, if_pos h]
private theorem high {w} (t : Nat) (a b : BitVec w) :
    (a ++ b).getLsbD (w+t) = a.getLsbD t := by simp [BitVec.getLsbD_append]

theorem row (xs : List Bool) : ∃ t < width xs.length,
    ∀ j (h : j < xs.length), (column xs.length j).getLsbD t = xs[j] := by
  induction xs with
  | nil => exact ⟨0,by decide,by simp⟩
  | cons x xs ih =>
    obtain ⟨t,ht, cols⟩ := ih
    refine ⟨if x then width xs.length+t else t, ?_, ?_⟩
    · cases x <;> simp only [List.length_cons,width, Bool.false_eq_true,ite_false,ite_true] <;> omega
    · intro j hj
      cases j with
      | zero =>
        cases x
        · exact (low _ _ ht).trans (BitVec.getLsbD_zero)
        · exact (high t _ _).trans (by simp [ht])
      | succ j =>
        have hj' : j < xs.length := by simpa using hj
        cases x
        · exact (low _ _ ht).trans (cols j hj')
        · exact (high t _ _).trans (cols j hj')

end RNA.Balanced.Table
