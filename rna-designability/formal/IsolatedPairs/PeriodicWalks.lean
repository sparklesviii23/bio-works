import IsolatedPairs.PeriodTables
import IsolatedPairs.WalkSegments
open RegularFold WalkMatching
namespace PeriodicWalks

private def blockEdge (G : List (Edge q)) (offset : Nat) (len : Nat)
    (bound : offset + len ≤ G.length) (i : Fin len) : Edge q :=
  G[offset + i.val]'(by have := i.isLt; omega)

private def blockVertex (edge : Fin len → Edge q) (last : Fin q)
    (i : Fin (len+1)) : Fin q :=
  if h : i.val < len then (edge ⟨i.val,h⟩).src else last

private def fromGraph (G : List (Edge q)) (offset len : Nat) (bound : offset+len ≤ G.length)
    (pos : 0 < len) (u v : Fin q) (c : Int)
    (start : blockVertex (blockEdge G offset len bound) v 0 = u)
    (next : ∀ i, (blockEdge G offset len bound i).dst =
      blockVertex (blockEdge G offset len bound) v i.succ)
    (charge : ∀ i, (blockEdge G offset len bound i).charge = if i.val+1 = len then c else 0) :
    Segment G len u v c := by
  let e := blockEdge G offset len bound
  let vertex := blockVertex e v
  have stop : vertex (Fin.last len) = v := by simp [vertex,blockVertex]
  have mem (i : Fin len) : e i ∈ G :=
    List.getElem_mem (l := G) (by have := i.isLt; omega)
  have source (i : Fin len) : (e i).src = vertex i.castSucc := by
    simp [vertex,blockVertex,i.isLt]
  let X := Segment.block e vertex c pos mem source next charge
  exact ⟨X.walk, X.first.trans start, X.last.trans stop, X.zero, X.total⟩

local macro "block!" G:ident idx:num len:num u:num v:num cost:term : term =>
  `(fromGraph $G $idx $len (by decide) (by decide) $u $v $cost
    (by decide) (by decide) (by decide))

namespace Prefix

open PeriodTables.Prefix

def opening : Segment graph 9 0 9 0 := block! graph 0 9 0 9 (0)
def leftTurns : Segment graph 10 9 9 (-7) := block! graph 9 10 9 9 (-7)
def move : Segment graph 1 9 19 0 := block! graph 19 1 9 19 (0)
def rightTurns : Segment graph 6 19 19 (-5) := block! graph 20 6 19 19 (-5)
def closing : Segment graph 7 19 31 (-10) := block! graph 26 7 19 31 (-10)

/-- The graph permits independent turn counts. The balanced slice takes
the same number of turns in both phases. -/
def path (i j : Nat) :
    Segment graph ((((9 + 10*i) + 1) + 6*j) + 7) 0 31
      ((((0 + (i : Int)*(-7)) + 0) + (j : Int)*(-5)) + (-10)) :=
  ((((opening.append (leftTurns.repeat i)).append move).append
    (rightTurns.repeat j)).append closing)

/-- The three epsilon edges are the phase exit after each loop and the
final charge edge. -/
def site (m : Nat) : Fin (14+16*m) ↪o Fin ((((9+10*m)+1)+6*m)+7) :=
  OrderEmbedding.ofStrictMono
    (fun i => ⟨if i.val < 9+10*m then i.val else
      if i.val < 9+16*m then i.val+1 else i.val+2, by
      have := i.isLt
      split
      · omega
      · split <;> omega⟩)
    (by intro i j h
        change i.val < j.val at h
        change (if i.val < 9+10*m then i.val else
            if i.val < 9+16*m then i.val+1 else i.val+2) <
          (if j.val < 9+10*m then j.val else
            if j.val < 9+16*m then j.val+1 else j.val+2)
        split_ifs <;> omega)

theorem balanced_charge (m : Nat) :
    2 * (5 + 6*(m : Int)) + (path m m).walk.prefixCharge ((((9+10*m)+1)+6*m)+7) -
        (path m m).walk.prefixCharge 0 = 0 := by
  rw [(path m m).total,(path m m).zero]
  ring

theorem cap (i j : Nat) {x : V}
    (fold : Fold graph 2 ((path i j).walk.vertex 0) ((path i j).walk.vertex ((((9+10*i)+1)+6*j)+7)) x) :
    x.1 < 0 ∨ x = (0,false) := by
  rw [(path i j).first,(path i j).last] at fold
  exact sound fold

end Prefix

namespace Suffix

open PeriodTables.Suffix

def leftTurns : Segment graph 10 0 0 (-3) := block! graph 0 10 0 0 (-3)
def center : Segment graph 5 0 14 0 := block! graph 10 5 0 14 (0)
def rightTurns : Segment graph 6 14 14 (-3) := block! graph 15 6 14 14 (-3)
def closing : Segment graph 2 14 21 (-1) := block! graph 21 2 14 21 (-1)

def path (i j : Nat) :
    Segment graph (((10*i + 5) + 6*j) + 2) 0 21
      ((((i : Int)*(-3) + 0) + (j : Int)*(-3)) + (-1)) :=
  (((leftTurns.repeat i).append center).append (rightTurns.repeat j)).append closing

/-- Only the epsilon edge just before the heavy tip shifts the
participating positions. Both remaining epsilon edges are terminal. -/
def site (m : Nat) : Fin (4+16*m) ↪o Fin (((10*m+5)+6*m)+2) :=
  OrderEmbedding.ofStrictMono
    (fun i => ⟨if i.val < 10*m then i.val else i.val+1, by
      have := i.isLt
      split <;> omega⟩)
    (by intro i j h
        change i.val < j.val at h
        change (if i.val < 10*m then i.val else i.val+1) <
          (if j.val < 10*m then j.val else j.val+1)
        split <;> split <;> omega)

theorem balanced_charge (m : Nat) :
    (1 + 6*(m : Int)) + (path m m).walk.prefixCharge (((10*m+5)+6*m)+2) -
        (path m m).walk.prefixCharge 0 = 0 := by
  rw [(path m m).total,(path m m).zero]
  ring

theorem cap (i j : Nat) {x : V}
    (fold : Fold graph 1 ((path i j).walk.vertex 0) ((path i j).walk.vertex (((10*i+5)+6*j)+2)) x) :
    x.1 < 0 ∨ x = (0,false) := by
  rw [(path i j).first,(path i j).last] at fold
  exact sound fold

end Suffix

#print axioms Prefix.balanced_charge
#print axioms Prefix.cap
#print axioms Suffix.balanced_charge
#print axioms Suffix.cap
end PeriodicWalks
