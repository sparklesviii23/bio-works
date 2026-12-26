import IsolatedPairs.WalkMatching
open RegularFold
namespace WalkMatching

variable {q n m : Nat} {G : List (Edge q)} {u v z : Fin q}

/-- Walk with distinguished endpoints and a normalized total charge. -/
structure Segment (G : List (Edge q)) (n : Nat) (u v : Fin q) (cost : Int) where
  walk : Walk G n
  first : walk.vertex 0 = u
  last : walk.vertex n = v
  zero : walk.prefixCharge 0 = 0
  total : walk.prefixCharge n = cost

def Segment.nil (u : Fin q) : Segment G 0 u u 0 where
  walk := ⟨fun _ => u, Fin.elim0, fun _ => 0, (fun i => i.elim0),
    (fun i => i.elim0), (fun i => i.elim0), (fun i => i.elim0)⟩
  first := rfl
  last := rfl
  zero := rfl
  total := rfl

/-- Concatenation preserves adjacency, and charges add after shifting the
second segment's running charge by the first segment's total. -/
def Segment.append {c d : Int} (A : Segment G n u v c) (B : Segment G m v z d) :
    Segment G (n+m) u z (c+d) := by
  let vertex : Nat → Fin q := fun i =>
    if i < n then A.walk.vertex i else B.walk.vertex (i-n)
  let charge : Nat → Int := fun i =>
    if i < n then A.walk.prefixCharge i else c + B.walk.prefixCharge (i-n)
  let edge : Fin (n+m) → Edge q := fun i =>
    if h : i.val < n then A.walk.edge ⟨i.val,h⟩
    else B.walk.edge ⟨i.val-n,by have := i.isLt; omega⟩
  have vA {i : Nat} (h : i ≤ n) : vertex i = A.walk.vertex i := by
    obtain lt | rfl := lt_or_eq_of_le h
    · simp [vertex,lt]
    · simp [vertex,B.first,A.last]
  have cA {i : Nat} (h : i ≤ n) : charge i = A.walk.prefixCharge i := by
    obtain lt | rfl := lt_or_eq_of_le h
    · simp [charge,lt]
    · simp [charge,B.zero,A.total]
  have vB {i : Nat} (h : n ≤ i) : vertex i = B.walk.vertex (i-n) :=
    by simp [vertex,not_lt.mpr h]
  have cB {i : Nat} (h : n ≤ i) : charge i = c + B.walk.prefixCharge (i-n) :=
    by simp [charge,not_lt.mpr h]
  have step {i : Nat} (h : n ≤ i) : i + 1 - n = i - n + 1 := by omega
  refine ⟨⟨vertex,edge,charge,?_,?_,?_,?_⟩,?_,?_,?_,?_⟩
  · intro i
    dsimp [edge]
    split <;> first | exact A.walk.mem _ | exact B.walk.mem _
  · intro i
    dsimp [edge]
    split
    · rw [vA (by omega)]
      exact A.walk.src _
    · rw [vB (by omega)]
      exact B.walk.src _
  · intro i
    dsimp [edge]
    split
    · rw [vA (by omega)]
      exact A.walk.dst _
    · rw [vB (by omega), step (by omega)]
      exact B.walk.dst _
  · intro i
    dsimp [edge]
    split
    · rw [cA (by omega), cA (by omega)]
      exact A.walk.charge _
    · rw [cB (by omega), cB (by omega), step (by omega)]
      have h := B.walk.charge ⟨i.val-n,by have := i.isLt; omega⟩
      change _ = B.walk.prefixCharge (i.val-n+1) - B.walk.prefixCharge (i.val-n) at h
      rw [h]
      omega
  · change vertex 0 = u
    rw [vA (Nat.zero_le _), A.first]
  · change vertex (n+m) = z
    rw [vB (by omega), show n+m-n=m by omega, B.last]
  · change charge 0 = 0
    rw [cA (Nat.zero_le _), A.zero]
  · change charge (n+m) = c+d
    rw [cB (by omega), show n+m-n=m by omega, B.total]

def Segment.repeat {c : Int} (loop : Segment G n u u c) :
    (k : Nat) → Segment G (n*k) u u ((k : Int)*c)
  | 0 => by simpa using Segment.nil (G := G) u
  | k+1 => by
    simpa [Nat.mul_succ, Int.natCast_succ, add_mul] using (loop.repeat k).append loop

/-- Build a segment from a small explicit block of edges. Its only nonzero
charge may be the charge on its last edge. -/
def Segment.block {G : List (Edge q)} {n : Nat} (edge : Fin n → Edge q)
    (vertex : Fin (n+1) → Fin q) (cost : Int)
    (positive : 0 < n)
    (mem : ∀ i, edge i ∈ G)
    (src : ∀ i, (edge i).src = vertex i.castSucc)
    (dst : ∀ i, (edge i).dst = vertex i.succ)
    (charge : ∀ i, (edge i).charge = if i.val+1 = n then cost else 0) :
    Segment G n (vertex 0) (vertex (Fin.last n)) cost := by
  let v : Nat → Fin q := fun i => if h : i < n+1 then vertex ⟨i,h⟩ else vertex 0
  let c : Nat → Int := fun i => if i = n then cost else 0
  refine ⟨⟨v,edge,c,mem,?_,?_,?_⟩,?_,?_,?_,?_⟩
  · intro i
    change (edge i).src = v i.val
    rw [src i]
    unfold v
    rw [dif_pos (by have := i.isLt; omega)]
    exact congrArg vertex (Fin.ext (by simp))
  · intro i
    change (edge i).dst = v (i.val+1)
    rw [dst i]
    unfold v
    rw [dif_pos (by have := i.isLt; omega)]
    exact congrArg vertex (Fin.ext (by simp))
  · intro i
    simp [c, charge, Nat.ne_of_lt i.isLt]
  · simp [v]
  · change v n = vertex (Fin.last n)
    exact dif_pos (by omega)
  · simp [c, Nat.ne_of_lt positive]
  · simp [c]

#print axioms Segment.append
#print axioms Segment.repeat
end WalkMatching
