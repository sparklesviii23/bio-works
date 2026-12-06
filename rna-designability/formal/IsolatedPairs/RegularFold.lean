import Mathlib.Tactic
namespace RegularFold

/-- Weight and the presence of a bracket different from the target annotation. -/
abbrev V := Int × Bool

def key (a : V) := 2*a.1 + (if a.2 then 1 else 0 : Int)
def add (a b : V) : V := (a.1+b.1, a.2 || b.2)
def le (a b : Option V) : Bool := match a,b with
  | none,_ => true
  | some _,none => false
  | some x,some y => decide (key x ≤ key y)
def join (a b : Option V) : Option V := do return add (← a) (← b)

theorem monotone {x y u v : V} (h : key x ≤ key y) (g : key u ≤ key v) :
    key (add x u) ≤ key (add y v) := by
  rcases x with ⟨x,a⟩; rcases y with ⟨y,b⟩; rcases u with ⟨u,c⟩; rcases v with ⟨v,d⟩
  cases a <;> cases b <;> cases c <;> cases d <;> simp [key,add] at * <;> omega

structure Edge (n : Nat) where
  src : Fin n
  dst : Fin n
  /-- Codes 0,1,2,3 stand for A,U,C,G, and 4 for epsilon. -/
  base : Nat
  /-- 0 for an unpaired/epsilon edge, 1 for an opening, 2 for a closing. -/
  mark : Nat
  charge : Int
deriving DecidableEq

def fits (a b : Edge n) := a.base < 4 ∧ b.base = a.base ^^^ 1
instance (a b : Edge n) : Decidable (fits a b) := by unfold fits; infer_instance

def skip (a : Edge n) : V := (a.charge,decide (a.mark ≠ 0))
def take (scale : Int) (a b : Edge n) : V :=
  (scale+a.charge+b.charge, decide (a.mark ≠ 1 ∨ b.mark ≠ 2))

inductive Fold (G : List (Edge n)) (scale : Int) : Fin n → Fin n → V → Prop
  | empty (i) : Fold G scale i i (0,false)
  | unpaired (a) (ha : a ∈ G) : Fold G scale a.src a.dst (skip a)
  | cat : Fold G scale i j u → Fold G scale j k v → Fold G scale i k (add u v)
  | pair (a b) (ha : a ∈ G) (hb : b ∈ G) (ok : fits a b) :
      Fold G scale a.dst b.src v → Fold G scale a.src b.dst (add (take scale a b) v)

structure Bounds (G : List (Edge n)) (s : Int) (T : Fin n → Fin n → Option V) : Prop where
  empty : ∀ i, le (some (0,false)) (T i i)
  skip : ∀ a ∈ G, le (some (RegularFold.skip a)) (T a.src a.dst)
  cat : ∀ i j k, le (join (T i j) (T j k)) (T i k)
  pair : ∀ a ∈ G, ∀ b ∈ G, fits a b →
    le (join (some (take s a b)) (T a.dst b.src)) (T a.src b.dst)

theorem one {x : V} {v : Option V} (h : le (some x) v) :
    ∃ y, v = some y ∧ key x ≤ key y := by
  cases v with
  | none => simp [le] at h
  | some y => exact ⟨y,rfl,by simpa [le] using h⟩

theorem upper {G : List (Edge n)} {s : Int} {T : Fin n → Fin n → Option V}
    (c : Bounds G s T) (fold : Fold G s i j x) :
    ∃ y, T i j = some y ∧ key x ≤ key y := by
  induction fold with
  | empty i => exact one (c.empty i)
  | unpaired a ha => exact one (c.skip a ha)
  | @cat i j u k v _ _ ih jh =>
    obtain ⟨a,ha,la⟩ := ih
    obtain ⟨b,hb,lb⟩ := jh
    have H := c.cat i j k
    rw [ha,hb] at H
    obtain ⟨y,hy,ly⟩ := one H
    exact ⟨y,hy,(monotone la lb).trans ly⟩
  | pair a b ha hb ok _ ih =>
    obtain ⟨v,hv,lv⟩ := ih
    have H := c.pair a ha b hb ok
    rw [hv] at H
    obtain ⟨y,hy,ly⟩ := one H
    exact ⟨y,hy,(monotone (le_refl _) lv).trans ly⟩

theorem accepted {G : List (Edge n)} {s : Int} {T : Fin n → Fin n → Option V}
    (c : Bounds G s T) (cap : T i j = some (0,false)) (f : Fold G s i j x) :
    x.1 < 0 ∨ x = (0,false) := by
  obtain ⟨y,hy,le⟩ := upper c f
  rw [cap] at hy
  cases hy
  rcases x with ⟨v,b⟩; cases b <;> simp [key] at * <;> omega
#print axioms accepted
end RegularFold
