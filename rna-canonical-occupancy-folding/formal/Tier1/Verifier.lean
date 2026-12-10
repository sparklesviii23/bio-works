/-
Executable verifier for designability in the Full Turner 2004 model (no Mathlib): parse the target, evaluate its energy in
linear time, compute the minimum free energy with multiplicity in cubic time, compare.
Author: Pomirleanu Vlad-Andrei
-/
import Tier1.Boltz
namespace Tier1
open Turner (Base SS parseAux parse)
open FullTurner Tick

/-- `Turner.parseAux` with a step count. -/
def parseAuxM : List Char → Tick (Option (SS × List SS))
  | [] => do tick 1; pure (some (.nil, []))
  | c :: cs => do
    let r ← parseAuxM cs
    tick 10
    pure <| match r with
      | none => none
      | some (s, st) =>
        if c = '.' then some (.dot s, st)
        else if c = ')' then some (.nil, s :: st)
        else if c = '(' then
          match st with
          | [] => none
          | r :: st' => some (.arc s r, st')
        else none

/-- What the evaluation of a stretch returns: all pairs allowed, energy of the loops closed by pairs, contributions of the
outermost pairs to a surrounding exterior loop and multiloop, number of outermost pairs (cut off at 2), the first of them,
number of sites. -/
structure Scan where
  ok : Bool
  loops : Int
  ext : Int
  ml : Int
  cnt : Nat
  top : Nat × Nat
  size : Nat

/-- Evaluate a structure that starts at the site `i`. -/
def scanM (L : Loops) : SS → Nat → Tick Scan
  | .nil, _ => do tick 1; pure ⟨true, 0, 0, 0, 0, (0, 0), 0⟩
  | .dot r, i => do
    let b ← scanM L r (i + 1)
    tick 4
    pure { b with ml := L.mlUnp + b.ml, size := b.size + 1 }
  | .arc x r, i => do
    let a ← scanM L x (i + 1)
    let j := i + a.size + 1
    let e := if a.cnt = 0 then L.hairpin i j else if a.cnt = 1 then L.interior i j a.top.1 a.top.2 else L.mlClose i j + a.ml
    let b ← scanM L r (j + 1)
    tick 40
    pure ⟨L.pair i j && a.ok && b.ok, e + a.loops + b.loops, L.ext i j + b.ext, L.mlBranch i j + b.ml,
      if b.cnt = 0 then 1 else 2, (i, j), a.size + b.size + 2⟩

/-- **The verifier.**  Input: a string `t` over `(`, `)`, `.`; witness: a word `w`. -/
def verifyT (w : List Base) (t : List Char) : Tick Bool := do
  let p ← parseAuxM t
  match p with
  | some (T, []) => do
    let s ← scanM (full w) T 0
    let o ← optimumB w.length w
    tick 10
    pure (decide (s.size = w.length) && s.ok && decide (o = some (s.ext + s.loops, 1)))
  | _ => do tick 2; pure false

end Tier1
