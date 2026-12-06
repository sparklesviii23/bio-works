import HairpinMinimum.BottomSaturation
import Mathlib.Order.Preorder.Finite
namespace RNA.Hairpin.Locality.BottomRun

/-- Two separated endpoint lists in opposite orders admit a unique complete
noncrossing matching. Every opener having a partner in the other list suffices. -/
theorem nested_matching {n k : Nat} (S : SecondaryStructure n) (L R : Fin k → Nat)
    (inc : StrictMono L) (dec : StrictAnti R) (sep : ∀ i j, L i < R j)
    (hits : ∀ i, ∃ j, ∃ a ∈ S.arcs, a.left.val = L i ∧ a.right.val = R j) :
    ∀ i, ∃ a ∈ S.arcs, a.left.val = L i ∧ a.right.val = R i := by
  classical
  choose f arcs mem left right using hits
  have mono : StrictMono f := by
    intro i j ij
    have ll := inc ij
    have different : arcs i ≠ arcs j := by
      intro eq
      rw [← left i,← left j,eq] at ll
      omega
    by_contra! rev
    rcases lt_or_eq_of_le rev with lt|eq
    · have cross := S.isNoncrossing (mem i) (mem j)
      apply cross
      left
      change ((arcs i).left.val < (arcs j).left.val) ∧ (arcs j).left.val < (arcs i).right.val ∧ (arcs i).right.val < (arcs j).right.val
      exact ⟨by simpa only [left] using ll,by simpa only [left,right] using sep j (f i),
        by simpa only [right] using dec lt⟩
    · apply different
      apply S.isPartialMatching (mem i) (mem j)
      exact ⟨(arcs i).right,.inr rfl,.inr (Fin.ext (by rw [right,right,eq]))⟩
  have fid := mono.eq_id
  exact fun i => ⟨arcs i,mem i,left i,by simpa [fid] using right i⟩

def leftC (d) (i : Fin (d+1)) := if i.val < d then 5*(i.val+1) else 5*d+2
def rightG (d) (i : Fin (d+1)) := if i.val < d then 7*d+8-2*i.val else 5*d+4

theorem nested_CG (d) (hd : 0 < d) (S : SecondaryStructure (7*d+11))
    (legal : Legal 1 (chainMask d) (word d) S) (size : pairCount S = 2*d+3) :
    ∀ i, ∃ a ∈ S.arcs, a.left.val = leftC d i ∧ a.right.val = rightG d i := by
  apply nested_matching
  · intro i j ij
    change i.val < j.val at ij
    have := j.isLt
    unfold leftC
    split <;> split <;> omega
  · intro i j ij
    change i.val < j.val at ij
    have := j.isLt
    unfold rightG
    split <;> split <;> omega
  · intro i j
    unfold leftC rightG
    split <;> split <;> omega
  intro i
  have ile := i.isLt
  let k : Fin (2*d+3) := ⟨d+i.val+1,by omega⟩
  have pos : (coverSite d k).val = leftC d i := by
    unfold coverSite k leftC
    dsimp only
    split <;> (try split) <;> (try split) <;> (try split) <;> (try split) <;> omega
  have wc : word d (coverSite d k) = .C := by
    unfold word
    rw [pos]
    unfold leftC
    split <;> (repeat' split) <;> first | rfl | omega
  obtain ⟨a,ha,hit⟩ := cover_saturated d hd S legal size k
  have comp := legal.1.2 a ha
  have ord : a.left.val < a.right.val := a.ordered
  have upper : leftC d i ≤ 5*d+2 := by unfold leftC; split <;> omega
  have lower (x : Fin (7*d+11)) (hx : word d x = .G) : 5*d+4 ≤ x.val := by
    unfold word at hx
    split at hx <;> try contradiction
    split at hx
    · omega
    · split at hx <;> contradiction
  rcases hit with h|h
  · have l : a.left.val = leftC d i := h ▸ pos
    rw [← h,wc] at comp
    change word d a.right = .G at comp
    obtain ⟨b,hb,bl,br⟩ := forced_inner_pair d hd S legal size
    have miss : a.right.val ≠ 5*d+7 := by
      intro r
      have eq := S.isPartialMatching ha hb ⟨a.right,.inr rfl,.inl (Fin.ext (r.trans bl.symm))⟩
      subst b
      omega
    have cases' : a.right.val = 5*d+4 ∨
        (5*d+10 ≤ a.right.val ∧ a.right.val < 7*d+10 ∧ a.right.val%2 = (5*d+10)%2) := by
      unfold word at comp
      split at comp <;> try contradiction
      split at comp
      · tauto
      · split at comp <;> contradiction
    rcases cases' with r|⟨lo,hi,par⟩
    · exact ⟨⟨d,by omega⟩,a,ha,l,by simpa [rightG] using r⟩
    · let j : Fin (d+1) := ⟨(7*d+8-a.right.val)/2,by omega⟩
      refine ⟨j,a,ha,l,?_⟩
      simp only [rightG,j,show (7*d+8-a.right.val)/2 < d by omega,ite_true]
      omega
  · have r : a.right.val = leftC d i := h ▸ pos
    rw [← h,wc] at comp
    have g : word d a.left = .G := by revert comp; cases word d a.left <;> decide
    have := lower _ g
    omega

#print axioms nested_matching
#print axioms nested_CG
end RNA.Hairpin.Locality.BottomRun
