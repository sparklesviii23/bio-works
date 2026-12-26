import IsolatedPairs.PeriodicWalks
import IsolatedPairs.WalkProjection
open RegularFold WalkMatching
namespace PeriodicSites

def sample {q : Nat} (G : List (Edge (q+1))) (i : Nat) : Edge (q+1) :=
  G[i]?.getD ⟨0,0,4,0,0⟩

theorem sample_get {q : Nat} (G : List (Edge (q+1))) (i : Nat) (h : i < G.length) :
    sample G i = G[i] := by simp [sample, List.getElem?_eq_getElem h]

namespace Suffix
open PeriodicWalks.Suffix
local notation "G" => PeriodTables.Suffix.graph

def index (m p : Nat) : Nat :=
  if p < 10*m then p%10 else
  if p < 10*m+5 then 10+(p-10*m) else
  if p < 16*m+5 then 15+(p-(10*m+5))%6 else
    21+(p-(16*m+5))

private theorem left_edge (i : Fin 10) : leftTurns.walk.edge i = sample G i.val := by
  revert i
  decide

private theorem center_edge (i : Fin 5) : center.walk.edge i = sample G (10+i.val) := by
  rw [sample_get _ _ (by have := i.isLt; change _ < 23; omega)]
  rfl

private theorem right_edge (i : Fin 6) : rightTurns.walk.edge i = sample G (15+i.val) := by
  rw [sample_get _ _ (by have := i.isLt; change _ < 23; omega)]
  rfl

private theorem closing_edge (i : Fin 2) : closing.walk.edge i = sample G (21+i.val) := by
  rw [sample_get _ _ (by have := i.isLt; change _ < 23; omega)]
  rfl

theorem edge (m : Nat) (i : Fin (((10*m+5)+6*m)+2)) :
    (path m m).walk.edge i = sample G (index m i.val) := by
  let L := leftTurns.repeat m
  let B := L.append center
  let C := B.append (rightTurns.repeat m)
  change (C.append closing).walk.edge i = _
  have bound := i.isLt
  by_cases hC : i.val < 16*m+5
  · rw [Segment.append_edge_left C closing i (show i.val < (10*m+5)+6*m by omega)]
    change (B.append (rightTurns.repeat m)).walk.edge _ = _
    by_cases hB : i.val < 10*m+5
    · rw [Segment.append_edge_left B (rightTurns.repeat m) ⟨i.val,by omega⟩ hB]
      change (L.append center).walk.edge _ = _
      by_cases hL : i.val < 10*m
      · rw [Segment.append_edge_left L center ⟨i.val,hB⟩ hL]
        rw [Segment.repeat_edge leftTurns (by decide),left_edge]
        simp [index,hL]
      · rw [Segment.append_edge_right L center ⟨i.val,hB⟩ (Nat.le_of_not_gt hL),center_edge]
        simp [index,hL,hB]
    · rw [Segment.append_edge_right B (rightTurns.repeat m) ⟨i.val,by omega⟩ (Nat.le_of_not_gt hB)]
      rw [Segment.repeat_edge rightTurns (by decide),right_edge]
      simp [index,show ¬i.val < 10*m by omega,hB,hC]
  · rw [Segment.append_edge_right C closing i (show (10*m+5)+6*m ≤ i.val by omega),closing_edge]
    simp [index,show ¬i.val < 10*m by omega,show ¬i.val < 10*m+5 by omega,hC]
    have eq : i.val-((10*m+5)+6*m) = i.val-(16*m+5) := by omega
    rw [eq]

@[simp] theorem site_val (m : Nat) (i : Fin (4+16*m)) :
    (site m i).val = (if i.val < 10*m then i.val else i.val+1) := rfl
def actualIndex (m p : Nat) : Nat :=
  if p < 10*m then p%10 else
  if p < 10*m+4 then 11+(p-10*m) else 15+(p-(10*m+4))%6

theorem actual_edge (m : Nat) (i : Fin (4+16*m)) :
    (path m m).walk.edge (site m i) = sample G (actualIndex m i.val) := by
  rw [edge, site_val]
  unfold index actualIndex
  split_ifs <;> (try rfl) <;> congr 1 <;> omega
end Suffix

namespace Prefix
open PeriodicWalks.Prefix
local notation "G" => PeriodTables.Prefix.graph

def index (m p : Nat) : Nat :=
  if p < 9 then p else
  if p < 9+10*m then 9+(p-9)%10 else
  if p < 10+10*m then 19 else
  if p < 10+16*m then 20+(p-(10+10*m))%6 else
    26+(p-(10+16*m))

private theorem opening_edge (i : Fin 9) : opening.walk.edge i = sample G i.val := by
  revert i
  decide

private theorem left_edge (i : Fin 10) : leftTurns.walk.edge i = sample G (9+i.val) := by
  rw [sample_get _ _ (by have := i.isLt; change _ < 33; omega)]
  rfl

private theorem move_edge (i : Fin 1) : move.walk.edge i = sample G 19 := by
  have eq : i = 0 := Fin.ext (by simp)
  subst i
  rfl

private theorem right_edge (i : Fin 6) : rightTurns.walk.edge i = sample G (20+i.val) := by
  rw [sample_get _ _ (by have := i.isLt; change _ < 33; omega)]
  rfl

private theorem closing_edge (i : Fin 7) : closing.walk.edge i = sample G (26+i.val) := by
  rw [sample_get _ _ (by have := i.isLt; change _ < 33; omega)]
  rfl

theorem edge (m : Nat) (i : Fin ((((9+10*m)+1)+6*m)+7)) :
    (path m m).walk.edge i = sample G (index m i.val) := by
  let A := opening.append (leftTurns.repeat m)
  let B := A.append move
  let C := B.append (rightTurns.repeat m)
  change (C.append closing).walk.edge i = _
  have bound := i.isLt
  by_cases hC : i.val < 10+16*m
  · rw [Segment.append_edge_left C closing i (show i.val < ((9+10*m)+1)+6*m by omega)]
    change (B.append (rightTurns.repeat m)).walk.edge _ = _
    by_cases hB : i.val < 10+10*m
    · rw [Segment.append_edge_left B (rightTurns.repeat m) ⟨i.val,by omega⟩ (by change i.val < (9+10*m)+1; omega)]
      change (A.append move).walk.edge _ = _
      by_cases hA : i.val < 9+10*m
      · rw [Segment.append_edge_left A move ⟨i.val,by omega⟩ hA]
        change (opening.append (leftTurns.repeat m)).walk.edge _ = _
        by_cases h0 : i.val < 9
        · rw [Segment.append_edge_left opening (leftTurns.repeat m) ⟨i.val,hA⟩ h0,opening_edge]
          simp [index,h0]
        · rw [Segment.append_edge_right opening (leftTurns.repeat m) ⟨i.val,hA⟩ (Nat.le_of_not_gt h0)]
          rw [Segment.repeat_edge leftTurns (by decide),left_edge]
          simp [index,h0,hA]
      · rw [Segment.append_edge_right A move ⟨i.val,by omega⟩ (Nat.le_of_not_gt hA),move_edge]
        simp [index,show ¬i.val < 9 by omega,hA,hB]
    · rw [Segment.append_edge_right B (rightTurns.repeat m) ⟨i.val,by omega⟩ (by change (9+10*m)+1 ≤ i.val; omega)]
      rw [Segment.repeat_edge rightTurns (by decide),right_edge]
      simp [index,show ¬i.val < 9 by omega,show ¬i.val < 9+10*m by omega,hB,hC]
      congr 1
      omega
  · rw [Segment.append_edge_right C closing i (show ((9+10*m)+1)+6*m ≤ i.val by omega),closing_edge]
    simp [index,show ¬i.val < 9 by omega,show ¬i.val < 9+10*m by omega,show ¬i.val < 10+10*m by omega,hC]
    congr 1
    omega

@[simp] theorem site_val (m : Nat) (i : Fin (14+16*m)) :
    (site m i).val = (if i.val < 9+10*m then i.val else
      if i.val < 9+16*m then i.val+1 else i.val+2) := rfl
def actualIndex (m p : Nat) : Nat :=
  if p < 9 then p else
  if p < 9+10*m then 9+(p-9)%10 else
  if p < 9+16*m then 20+(p-(9+10*m))%6 else 27+(p-(9+16*m))

theorem actual_edge (m : Nat) (i : Fin (14+16*m)) :
    (path m m).walk.edge (site m i) = sample G (actualIndex m i.val) := by
  rw [edge, site_val]
  unfold index actualIndex
  split_ifs <;> (try rfl) <;> congr 1 <;> omega
end Prefix

#print axioms Prefix.edge
#print axioms Suffix.edge
end PeriodicSites
