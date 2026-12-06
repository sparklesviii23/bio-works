import IsolatedPairs.WalkMatching
import IsolatedPairs.PeriodTables
open RNA RegularFold WalkMatching PeriodTables.Suffix
namespace SuffixWalk

-- Index the 23 precomputed graph edges, with 10- and 6-edge repeat phases.
def len (m : Nat) := 16*m+7
def idx (m t : Nat) :=
  if t < 10*m then t%10 else
  if t < 10*m+5 then 10+(t-10*m) else
  if t < 16*m+5 then 15+(t-(10*m+5))%6 else 21+(t-(16*m+5))

def lookup (j : Fin 23) : Edge 22 := graph[j.val]'(by change j.val < 23; exact j.isLt)
def src (j : Nat) := if j < 10 then j else if j = 10 then 0 else
  if j < 21 then j-1 else if j = 21 then 14 else 20
def dst (j : Nat) := if j < 9 then j+1 else if j = 9 then 0 else
  if j < 20 then j else if j = 20 then 14 else j-1
def cost (j : Nat) : Int := if j = 9 ∨ j = 20 then -3 else if j = 22 then -1 else 0
private theorem table : ∀ j : Fin 23,
    (lookup j).src.val = src j.val ∧ (lookup j).dst.val = dst j.val ∧
    (lookup j).charge = cost j.val := by decide

def vertex (m t : Nat) :=
  if t ≤ 10*m then t%10 else
  if t ≤ 10*m+5 then 9+(t-10*m) else
  if t ≤ 16*m+5 then 14+(t-(10*m+5))%6 else 19+(t-(16*m+5))
def charge (m t : Nat) : Int :=
  -3*(↑(min t (10*m) / 10) : Int) - 3*(↑(min (t-(10*m+5)) (6*m) / 6) : Int)
    - (if 16*m+7 ≤ t then 1 else 0)

def index (m : Nat) (i : Fin (len m)) : Fin 23 :=
  ⟨idx m i.val,by have := i.isLt; unfold len at this; unfold idx; split_ifs <;> omega⟩

set_option maxHeartbeats 1500000 in
private theorem next (m t : Nat) (ht : t < len m) :
    src (idx m t) = vertex m t ∧ dst (idx m t) = vertex m (t+1) := by
  unfold len at ht
  unfold idx
  constructor
  · split_ifs <;> unfold src vertex <;> split_ifs <;> omega
  · split_ifs <;> unfold dst vertex <;> split_ifs <;> omega

private theorem delta (m t : Nat) (ht : t < len m) :
    cost (idx m t) = charge m (t+1) - charge m t := by
  unfold len at ht
  unfold idx
  split_ifs <;> unfold cost charge <;> simp only [Nat.min_def] <;> split_ifs <;> omega

def walk (m : Nat) : Walk graph (len m) where
  vertex := fun t => ⟨min (vertex m t) 21, by omega⟩
  edge := fun i => lookup (index m i)
  prefixCharge := charge m
  mem := fun _ => List.getElem_mem _
  src := by
    intro i
    apply Fin.ext
    have eq := (table (index m i)).1.trans (next m i i.isLt).1
    change _ = min (vertex m i.val) 21
    have := (lookup (index m i)).src.isLt
    omega
  dst := by
    intro i
    apply Fin.ext
    have eq := (table (index m i)).2.1.trans (next m i i.isLt).2
    change _ = min (vertex m (i.val+1)) 21
    have := (lookup (index m i)).dst.isLt
    omega
  charge := fun i => (table (index m i)).2.2.trans (delta m i i.isLt)

theorem endpoints (m : Nat) :
    (walk m).vertex 0 = 0 ∧ (walk m).vertex (len m) = 21 := by
  constructor <;> apply Fin.ext <;> simp [walk,vertex,len] <;> split_ifs <;> omega

theorem balance (m : Nat) :
    (1+6*(m : Int)) + (walk m).prefixCharge (len m) - (walk m).prefixCharge 0 = 0 := by
  change _ + charge _ _ - charge _ _ = _
  unfold charge len
  simp only [Nat.min_def]
  split_ifs <;> omega

def site (m : Nat) : Fin (4+8*(2*m)) ↪o Fin (len m) :=
  OrderEmbedding.ofStrictMono
    (fun p => ⟨if p.val < 10*m then p.val else p.val+1,by
      have := p.isLt; unfold len; split <;> omega⟩)
    (by intro a b h
        change a.val < b.val at h
        change (if a.val < 10*m then a.val else a.val+1) <
               (if b.val < 10*m then b.val else b.val+1)
        split_ifs <;> omega)

#print axioms walk
#print axioms balance
end SuffixWalk
