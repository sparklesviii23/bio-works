/-
Executable algebras for Boltzmann weights (no Mathlib).

* `Dos`: density of states, a list of pairs (energy, number of structures).  Exact.
* `Ival`: intervals with floating-point end points `m · 2 ^ e` and outward rounding to 64 bits.  Rigorous bounds.
* `OptN`: minimum free energy and the number of optimal structures, cut off at 2.
Author: Pomirleanu Vlad-Andrei
-/
import Tier1.Core
namespace Tier1
open Turner (Base SS)
open FullTurner

/-! ## Density of states -/

/-- Number of structures for each energy. -/
abbrev Dos := List (Int × Nat)

namespace Dos

/-- Merge two lists that are sorted by energy. -/
def merge : Nat → Dos → Dos → Dos
  | 0, p, q => p ++ q
  | _ + 1, [], q => q
  | _ + 1, p, [] => p
  | f + 1, (a, c) :: p, (b, d) :: q =>
    if a < b then (a, c) :: merge f p ((b, d) :: q)
    else if b < a then (b, d) :: merge f ((a, c) :: p) q
    else (a, c + d) :: merge f p q

def add (p q : Dos) : Dos := merge (p.length + q.length) p q

def scale (a : Int) (c : Nat) (q : Dos) : Dos := q.map fun x => (a + x.1, c * x.2)

def mul : Dos → Dos → Dos
  | [], _ => []
  | (a, c) :: p, q => add (scale a c q) (mul p q)

def ops : Ops Dos := ⟨[], [(0, 1)], add, mul⟩

end Dos

/-- **The density of states of a word**: all energies of secondary structures with their multiplicities. -/
def densityOfStates (w : List Base) : Dos := (total Dos.ops (turnerW (fun e => [(e, 1)]) true w) w.length w.length).val

/-! ## Intervals -/

/-- The number `m · 2 ^ e`. -/
structure Fl where
  m : Nat
  e : Int
  deriving Repr, DecidableEq

namespace Fl

/-- Number of bits that rounding removes. -/
def cut (x : Fl) : Nat := Nat.log2 x.m + 1 - 64

def down (x : Fl) : Fl := ⟨x.m / 2 ^ x.cut, x.e + x.cut⟩
def up (x : Fl) : Fl := if x.cut = 0 then x else ⟨x.m / 2 ^ x.cut + 1, x.e + x.cut⟩

/-- Exact sum. -/
def add (x y : Fl) : Fl :=
  let e := min x.e y.e
  ⟨x.m * 2 ^ (x.e - e).toNat + y.m * 2 ^ (y.e - e).toNat, e⟩

/-- Exact product. -/
def mul (x y : Fl) : Fl := ⟨x.m * y.m, x.e + y.e⟩

/-- For printing only. -/
def toFloat (x : Fl) : Float := x.m.toFloat * Float.exp2 (Float.ofInt x.e)

end Fl

structure Ival where
  lo : Fl
  hi : Fl
  deriving Repr, DecidableEq

namespace Ival

def zero : Ival := ⟨⟨0, 0⟩, ⟨0, 0⟩⟩
def one : Ival := ⟨⟨1, 0⟩, ⟨1, 0⟩⟩
def add (x y : Ival) : Ival :=
  if x.hi.m = 0 then y else if y.hi.m = 0 then x else ⟨(x.lo.add y.lo).down, (x.hi.add y.hi).up⟩
def mul (x y : Ival) : Ival := ⟨(x.lo.mul y.lo).down, (x.hi.mul y.hi).up⟩
def ops : Ops Ival := ⟨zero, one, add, mul⟩

/-- Power by repeated squaring; `f` bounds the number of bits of the exponent. -/
def pow (b : Ival) : Nat → Nat → Ival
  | 0, k => if k = 0 then one else ⟨⟨0, 0⟩, ⟨0, 0⟩⟩
  | f + 1, k =>
    if k = 0 then one else
      let r := pow b f (k / 2)
      if k % 2 = 1 then (r.mul r).mul b else r.mul r

/-- `e^(1/RT)` -/
def stepNeg : Ival := ⟨⟨1288386400712620341909075216461, -100⟩, ⟨1288386400712620341909075216462, -100⟩⟩

/-- `e^(-1/RT)` -/
def stepPos : Ival :=
  ⟨⟨2 ^ 200 / 1288386400712620341909075216462, -100⟩, ⟨2 ^ 200 / 1288386400712620341909075216461 + 1, -100⟩⟩

/-- The Boltzmann weight of the energy `e`. -/
def boltz (e : Int) : Ival :=
  if 0 ≤ e then pow stepPos (Nat.log2 e.toNat + 1) e.toNat else pow stepNeg (Nat.log2 (-e).toNat + 1) (-e).toNat

/-- `boltz` with a table for `-2048 ≤ e < 2048`. -/
def table : Array Ival := (Array.range 4096).map fun k => boltz (Int.ofNat k - 2048)

def boltzT (t : Array Ival) (e : Int) : Ival :=
  if -2048 ≤ e ∧ e < 2048 ∧ t.size = 4096 then t.getD (e + 2048).toNat zero else boltz e

end Ival

/-- **Rigorous bounds for the partition function** of a word. -/
def mccaskillI (d2 : Bool) (B : Nat) (w : List Base) : Ival :=
  let t := Ival.table
  (total Ival.ops (turnerW (Ival.boltzT t) d2 w) w.length B).val

/-! ## Optimum with multiplicity -/

/-- An energy and a number of structures; `none` stands for the empty set. -/
abbrev OptC := Option (Int × Nat)

namespace OptC

/-- Counts are cut off at 2. -/
def add : OptC → OptC → OptC
  | none, y => y
  | x, none => x
  | some (a, c), some (b, d) => if a < b then some (a, c) else if b < a then some (b, d) else some (a, min 2 (c + d))

def mul : OptC → OptC → OptC
  | some (a, c), some (b, d) => some (a + b, min 2 (c * d))
  | _, _ => none

def ops : Ops OptC := ⟨none, some (0, 1), add, mul⟩

end OptC

/-- The minimum free energy, and the number of optimal structures cut off at 2. -/
def optimumB (B : Nat) (w : List Base) : Tick OptC := total OptC.ops (turnerW (fun e => some (e, 1)) true w) w.length B

end Tier1
