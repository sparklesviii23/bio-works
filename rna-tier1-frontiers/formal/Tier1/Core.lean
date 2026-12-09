/-
The dynamic program as executable code (no Mathlib): one cubic-time recurrence for an arbitrary algebra of scores.

* `fill` computes the tables `V`, `M1`, `M0`, `M`, `W` of the grammar in `Grammar.lean`; with the algebra (min, +) this is
  Zuker's algorithm, with (+, ·) it is McCaskill's.
* Interior loops of every size are treated exactly.  Loops with at least two unpaired sites on both sides are collected
  by size in the table `G`, which is updated along `(i, j) ↦ (i + 1, j - 1)` (Lyngsø, Zuker, Pedersen 1999), so
  no bound on the loop size is necessary for a cubic running time.  The bound `B` on the number of unpaired sites in an
  interior loop is a parameter: `B = 30` is the rule of ViennaRNA, `B = n` means no restriction.
* All programs run in the monad `Tick`, which counts steps.  One step is an operation of the algebra, a comparison, an
  arithmetic operation on indices, an access to an array, or the evaluation of a loop parameter.
Author: Pomirleanu Vlad-Andrei
-/
import FullTurner.Model
namespace Tier1
open Turner (Base SS site legalGU)
open FullTurner

/-! ## Counted programs -/

/-- A value together with a number of steps. -/
structure Tick (α : Type) where
  val : α
  steps : Nat

namespace Tick

instance : Monad Tick where
  pure a := ⟨a, 0⟩
  bind x f := let y := f x.val; ⟨y.val, x.steps + y.steps⟩

/-- Spend `n` steps. -/
def tick (n : Nat) : Tick Unit := ⟨(), n⟩

variable {α β : Type}
@[simp] theorem val_pure (a : α) : (pure a : Tick α).val = a := rfl
@[simp] theorem steps_pure (a : α) : (pure a : Tick α).steps = 0 := rfl
@[simp] theorem val_bind (x : Tick α) (f : α → Tick β) : (x >>= f).val = (f x.val).val := rfl
@[simp] theorem steps_bind (x : Tick α) (f : α → Tick β) : (x >>= f).steps = x.steps + (f x.val).steps := rfl
@[simp] theorem val_tick (n : Nat) : (tick n).val = () := rfl
@[simp] theorem steps_tick (n : Nat) : (tick n).steps = n := rfl

end Tick
open Tick

/-! ## Algebras and loop weights -/

/-- The operations that the program uses.  No laws are required for the code. -/
structure Ops (P : Type) where
  zero : P
  one : P
  add : P → P → P
  mul : P → P → P

/-- Weights of the loops of one word.  An interior loop with outer pair `(i, j)` and `a`, `b` unpaired sites has the weight
`init (a + b) · outer i j · (asym |a - b| · inner k l)` if `2 ≤ a`, `2 ≤ b`, `6 ≤ a + b`, and `small i j a b` otherwise. -/
structure Weights (P : Type) where
  pair : Nat → Nat → Bool
  hairpin : Nat → Nat → P
  small : Nat → Nat → Nat → Nat → P
  init : Nat → P
  asym : Nat → P
  outer : Nat → Nat → P
  inner : Nat → Nat → P
  mlClose : Nat → Nat → P
  mlBranch : Nat → Nat → P
  mlUnp : P
  ext : Nat → Nat → P

/-! ## Loops -/

variable {P : Type} (O : Ops P)

/-- `acc + f k + f (k + 1) + … + f (k + c - 1)` -/
def sumM (f : Nat → Tick P) : Nat → Nat → P → Tick P
  | 0, _, acc => pure acc
  | c + 1, k, acc => do
    let x ← f k
    tick 3
    sumM f c (k + 1) (O.add acc x)

/-- Append the entries `f k`, `f (k + 1)`, …, `f (k + c - 1)`; every entry may use the previous ones. -/
def build {α : Type} (f : Nat → Array α → Tick α) : Nat → Nat → Array α → Tick (Array α)
  | 0, _, acc => pure acc
  | c + 1, k, acc => do
    let x ← f k acc
    tick 3
    build f c (k + 1) (acc.push x)

/-! ## The tables

Row `i` of a table has the index `n - i`; the rows are computed for `i = n, n - 1, …, 0`. -/

/-- Entry `(i, j)` of a table with rows `n, n - 1, …`. -/
def look (n : Nat) (T : Array (Array P)) (i j : Nat) : P := (T.getD (n - i) #[]).getD j O.zero

variable (A : Weights P) (n B : Nat)

/-- The part of a generic loop that depends on the inner pair `(k, l)`. -/
def genTerm (V : Array (Array P)) (d k l : Nat) : P :=
  if A.pair k l then O.mul (O.mul (A.asym d) (A.inner k l)) (look O n V k l) else O.zero

/-- `G i j s`: sum over all inner pairs with `a + b = s` unpaired sites, `2 ≤ a`, `2 ≤ b`, without the factor that depends
only on `(i, j)` and `s`.  `prev` is the row `i + 1` of `G`. -/
def genCell (V prev : Array (Array P)) (i j s : Nat) : Tick P := do
  tick 30
  pure <|
    if 4 ≤ s ∧ s + 2 < j - i then
      let x := O.add ((prev.getD (j - 1) #[]).getD (s - 2) O.zero) (genTerm O A n V (s - 4) (i + 3) (j - 1 - (s - 2)))
      if s = 4 then x else O.add x (genTerm O A n V (s - 4) (i + 1 + (s - 2)) (j - 3))
    else O.zero

/-- An interior loop with `a` and `b` unpaired sites, evaluated directly, together with everything inside. -/
def smallTerm (V : Array (Array P)) (i j a b : Nat) : P :=
  if A.pair (i + 1 + a) (j - 1 - b) then O.mul (A.small i j a b) (look O n V (i + 1 + a) (j - 1 - b)) else O.zero

/-- All interior loops with outer pair `(i, j)` and `s` unpaired sites.  `g` is the row `i` of `G`. -/
def sizeCell (V g : Array (Array P)) (i j s : Nat) : Tick P :=
  if s < 6 then do
    tick 1
    sumM O (fun a => do tick 12; pure (smallTerm O A n V i j a (s - a))) (s + 1) 0 O.zero
  else do
    tick 70
    pure <| O.add (O.add (O.add (smallTerm O A n V i j 0 s) (smallTerm O A n V i j 1 (s - 1)))
        (O.add (smallTerm O A n V i j (s - 1) 1) (smallTerm O A n V i j s 0)))
      (O.mul (O.mul (A.init s) (A.outer i j)) ((g.getD j #[]).getD s O.zero))

/-- Two or more branches on `[i, e)`: the last one starts at `k`.  `m` is the row `i` of `M`. -/
def multiCell (M1 : Array (Array P)) (m : Array P) (i e : Nat) : Tick P :=
  sumM O (fun k => do tick 6; pure (O.mul (m.getD k O.zero) (look O n M1 k e))) (e - (i + 1)) (i + 1) O.zero

/-- `V i j`: the pair `(i, j)` with everything inside. -/
def vCell (V M1 M g : Array (Array P)) (i j : Nat) : Tick P :=
  if i < j ∧ A.pair i j = true then do
    tick 20
    let x ← sumM O (sizeCell O A n V g i j) (min (B + 1) (j - i - 2)) 0 (A.hairpin i j)
    let y ← multiCell O n M1 (M.getD (n - (i + 1)) #[]) (i + 1) j
    pure (O.add x (O.mul (A.mlClose i j) y))
  else do tick 3; pure O.zero

/-- `M1 i e`: one branch that starts at `i`, then unpaired sites up to `e`.  `v` is the row `i` of `V`. -/
def m1Cell (v : Array P) (i e : Nat) (acc : Array P) : Tick P := do
  tick 12
  pure <| if i + 1 < e then
    O.add (O.mul (A.mlBranch i (e - 1)) (v.getD (e - 1) O.zero)) (O.mul A.mlUnp (acc.getD (e - 1) O.zero)) else O.zero

/-- `M0 i e`: exactly one branch on `[i, e)`. -/
def m0Cell (M0 : Array (Array P)) (m1 : Array P) (i e : Nat) : Tick P := do
  tick 8
  pure <| if i < e then O.add (m1.getD e O.zero) (O.mul A.mlUnp (look O n M0 (i + 1) e)) else O.zero

/-- `M i e`: at least one branch on `[i, e)`. -/
def mCell (M1 : Array (Array P)) (m0 : Array P) (i e : Nat) (acc : Array P) : Tick P :=
  if i < e then do
    tick 4
    let y ← multiCell O n M1 acc i e
    pure (O.add (m0.getD e O.zero) y)
  else do tick 1; pure O.zero

/-- All tables; `g` is the last row of `G`. -/
structure Tab (P : Type) where
  V : Array (Array P)
  M1 : Array (Array P)
  M0 : Array (Array P)
  M : Array (Array P)
  g : Array (Array P)

/-- Compute the row `i`. -/
def rowM (i : Nat) (T : Tab P) : Tick (Tab P) := do
  let g ← build (fun j _ => build (fun s _ => genCell O A n T.V T.g i j s) (B + 1) 0 #[]) (n + 1) 0 #[]
  let v ← build (fun j _ => vCell O A n B T.V T.M1 T.M g i j) (n + 1) 0 #[]
  let m1 ← build (fun e acc => m1Cell O A v i e acc) (n + 1) 0 #[]
  let m0 ← build (fun e _ => m0Cell O A n T.M0 m1 i e) (n + 1) 0 #[]
  let m ← build (fun e acc => mCell O n T.M1 m0 i e acc) (n + 1) 0 #[]
  tick 10
  pure ⟨T.V.push v, T.M1.push m1, T.M0.push m0, T.M.push m, g⟩

/-- The rows `n, n - 1, …`, `c` of them. -/
def rowsM : Nat → Tick (Tab P)
  | 0 => pure ⟨#[], #[], #[], #[], #[]⟩
  | c + 1 => do
    let T ← rowsM c
    tick 3
    rowM O A n B (n - c) T

/-- `W e`: all structures on the first `e` sites. -/
def wCell (V : Array (Array P)) (e : Nat) (acc : Array P) : Tick P :=
  match e with
  | 0 => do tick 1; pure O.one
  | e + 1 => do
    tick 4
    sumM O (fun i => do tick 10; pure (O.mul (acc.getD i O.zero) (O.mul (A.ext i e) (look O n V i e)))) e 0 (acc.getD e O.zero)

/-- The table for the exterior loop. -/
def wRow (V : Array (Array P)) : Tick (Array P) := build (wCell O A n V) (n + 1) 0 #[]

/-- All tables for the word. -/
def fill : Tick (Tab P × Array P) := do
  let T ← rowsM O A n B (n + 1)
  let W ← wRow O A n T.V
  pure (T, W)

/-- The value of the recurrence for the whole word. -/
def total : Tick P := do
  let r ← fill O A n B
  tick 2
  pure (r.2.getD n O.zero)

/-! ## Weights of the Full Turner 2004 model -/

/-- The weights of the Full Turner 2004 model for the word `w`; `h` turns an energy in dcal/mol into a weight. -/
def turnerW (h : Int → P) (d2 : Bool) (w : List Base) : Weights P :=
  let letters := w.toArray
  let f := fun i => letters.getD i .A
  let N := w.length
  let sizes := (Array.range (N + 1)).map fun s => h (initiation Params.internal s)
  let diffs := (Array.range (N + 1)).map fun d => h (min Params.ninioMax (Int.ofNat d * Params.ninio))
  { pair := fun i j => decide (i + 4 ≤ j) && legalGU (f i) (f j)
    hairpin := fun i j => h (hairpinE f i j)
    small := fun i j a b => h (interiorE f i j (i + 1 + a) (j - 1 - b))
    init := fun s => if s ≤ N then sizes.getD s (h 0) else h (initiation Params.internal s)
    asym := fun d => if d ≤ N then diffs.getD d (h 0) else h (min Params.ninioMax (Int.ofNat d * Params.ninio))
    outer := fun i j => h (mismatch Params.mismatchI (ptype (f i) (f j)) (f (i + 1)) (f (j - 1)))
    inner := fun k l => h (mismatch Params.mismatchI (ptype (f l) (f k)) (f (l + 1)) (f (k - 1)))
    mlClose := fun i j => h (Params.mlClosing + stemE d2 (ptype (f j) (f i)) (f (j - 1)) (f (i + 1)))
    mlBranch := fun i j => h (stemE d2 (ptype (f i) (f j)) (f (i - 1)) (f (j + 1)))
    mlUnp := h Params.mlUnpaired
    ext := fun i j => h (extE d2 N f i j) }

/-! ## The algebra (min, +) -/

/-- Energies; `none` stands for `+∞`. -/
abbrev Cost := Option Int

namespace Cost

def add : Cost → Cost → Cost
  | none, y => y
  | x, none => x
  | some a, some b => some (min a b)

def mul : Cost → Cost → Cost
  | some a, some b => some (a + b)
  | _, _ => none

def ops : Ops Cost := ⟨none, some 0, add, mul⟩

end Cost

/-- **Zuker's algorithm**: the minimum free energy of the word over all structures with at most `B` unpaired sites in
every interior loop. -/
def zukerB (B : Nat) (w : List Base) : Tick Cost := total Cost.ops (turnerW some true w) w.length B

/-- **Zuker's algorithm** without a bound on interior loops: the minimum free energy of the word, in dcal/mol. -/
def zukerMFE (w : List Base) : Int := ((zukerB w.length w).val).getD 0

end Tier1
