import BalancedDesign.RivalCheck
namespace RNA.Balanced.Cover
open RNA
def addPrefix (f : Nat → BitVec 6) : Nat → BitVec 6
  | 0 => 0
  | k+1 => addPrefix f k + f k

theorem prefix_eq (f : Nat → Nucleotide) (k : Nat) :
    addPrefix (fun i => wt (enc (f i))) k = ((∑ i : Fin k, gc (f i.val) : Nat) : BitVec 6) := by
  induction k with
  | zero => simp [addPrefix]
  | succ k ih =>
    rw [addPrefix, Fin.sum_univ_castSucc, ih, ← code_gc]
    exact (BitVec.ofNat_add _ _).symm

theorem count49 (w : Sequence 49) :
    addPrefix (fun j => wt (enc (w ⟨j%49, Nat.mod_lt _ (by decide)⟩))) 49 =
      ((∑ i, gc (w i) : Nat) : BitVec 6) := by
  rw [prefix_eq]
  congr 1
end RNA.Balanced.Cover
