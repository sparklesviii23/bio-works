import IsolatedPairs.WalkMatching
import IsolatedPairs.PeriodTables
open RNA RegularFold WalkMatching PeriodTables.Prefix
namespace PrefixWalk

-- Index the 33 precomputed graph edges, with 10- and 6-edge repeat phases.
def len (m : Nat) := 16*m+17
def idx (m t : Nat) :=
  if t < 9 then t else if t < 9+10*m then 9+(t-9)%10 else
  if t = 9+10*m then 19 else if t < 10+16*m then 20+(t-(10+10*m))%6
  else 26+(t-(10+16*m))

def lookup (j : Fin 33) : Edge 32 := graph[j.val]'(by change j.val < 33; exact j.isLt)
def src (j : Nat) := if j < 19 then j else if j = 19 then 9 else
  if j < 26 then j-1 else if j = 26 then 19 else j-2
def dst (j : Nat) := if j < 18 then j+1 else if j = 18 then 9 else
  if j < 25 then j else if j = 25 then 19 else j-1
def cost (j : Nat) : Int := if j = 18 then -7 else if j = 25 then -5 else
  if j = 32 then -10 else 0

private theorem table : ∀ j : Fin 33,
    (lookup j).src.val = src j.val ∧ (lookup j).dst.val = dst j.val ∧
    (lookup j).charge = cost j.val := by decide

def vertex (m t : Nat) :=
  if t ≤ 9 then t else if t ≤ 9+10*m then 9+(t-9)%10 else
  if t ≤ 10+16*m then 19+(t-(10+10*m))%6 else 24+(t-(10+16*m))
def charge (m t : Nat) : Int :=
  -7*(↑(min (t-9) (10*m) / 10) : Int) - 5*(↑(min (t-(10+10*m)) (6*m) / 6) : Int)
    - (if 16*m+17 ≤ t then 10 else 0)

def index (m : Nat) (i : Fin (len m)) : Fin 33 :=
  ⟨idx m i.val,by have := i.isLt; unfold len at this; unfold idx; split_ifs <;> omega⟩

set_option maxHeartbeats 1500000 in
private theorem next (m t : Nat) (ht : t < len m) :
    src (idx m t) = vertex m t ∧ dst (idx m t) = vertex m (t+1) := by
  unfold len at ht
  unfold idx
  constructor
  · split_ifs <;> unfold src vertex <;> split_ifs <;> omega
  · split_ifs <;> unfold dst vertex <;> split_ifs <;> omega

set_option maxHeartbeats 1500000 in
private theorem delta (m t : Nat) (ht : t < len m) :
    cost (idx m t) = charge m (t+1) - charge m t := by
  unfold len at ht
  unfold idx
  split_ifs <;> unfold cost charge <;> simp only [Nat.min_def] <;> split_ifs <;> omega

def walk (m : Nat) : Walk graph (len m) where
  vertex := fun t => ⟨min (vertex m t) 31, by omega⟩
  edge := fun i => lookup (index m i)
  prefixCharge := charge m
  mem := fun _ => List.getElem_mem _
  src := by
    intro i
    apply Fin.ext
    have eq := (table (index m i)).1.trans (next m i i.isLt).1
    change _ = min (vertex m i.val) 31
    have := (lookup (index m i)).src.isLt
    omega
  dst := by
    intro i
    apply Fin.ext
    have eq := (table (index m i)).2.1.trans (next m i i.isLt).2
    change _ = min (vertex m (i.val+1)) 31
    have := (lookup (index m i)).dst.isLt
    omega
  charge := fun i => (table (index m i)).2.2.trans (delta m i i.isLt)

theorem endpoints (m : Nat) :
    (walk m).vertex 0 = 0 ∧ (walk m).vertex (len m) = 31 := by
  constructor <;> apply Fin.ext <;> simp [walk,vertex,len] <;> split_ifs <;> omega

theorem balance (m : Nat) :
    2*(5+6*(m : Int)) + (walk m).prefixCharge (len m) - (walk m).prefixCharge 0 = 0 := by
  change _ + charge _ _ - charge _ _ = _
  unfold charge len
  simp only [Nat.min_def]
  split_ifs <;> omega

def walkSite (m p : Nat) := if p < 9+10*m then p else
  if p < 9+16*m then p+1 else p+2

def site (m : Nat) : Fin (14+8*(2*m)) ↪o Fin (len m) :=
  OrderEmbedding.ofStrictMono
    (fun p => ⟨walkSite m p.val,by have := p.isLt; unfold walkSite len; split_ifs <;> omega⟩)
    (by intro a b h
        change a.val < b.val at h
        change walkSite m a.val < walkSite m b.val
        unfold walkSite; split_ifs <;> omega)

#print axioms walk
#print axioms balance
end PrefixWalk
