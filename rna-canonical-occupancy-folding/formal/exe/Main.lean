/-
Command line front end of the verified programs; used for the comparison with C++ and ViennaRNA reference output.
Reads words from standard input.
  mfe      word, MFE without loop bound, MFE with loop bound 30, optimal structure, number of optima (cut off at 2)
  dos      word, density of states
  z        word, bounds m1 e1 m2 e2 with m1 2^e1 <= Z <= m2 2^e2 (no loop bound), then the same for loop bound 30
  steps    word length, number of steps of table and traceback
Author: Pomirleanu Vlad-Andrei
-/
import Tier1.Trace
import Tier1.Verifier
open Turner Tier1

def parseBase : Char → Option Base
  | 'A' => some .A | 'C' => some .C | 'G' => some .G | 'U' => some .U | _ => none

def showCost : Cost → String
  | none => "inf"
  | some e => toString e

partial def loop (f : String → List Base → String) : IO Unit := do
  let line ← (← IO.getStdin).getLine
  if line.isEmpty then return
  let s := line.trimAscii.toString
  match s.toList.mapM parseBase with
  | some w => if w ≠ [] then IO.println (f s w)
  | none => pure ()
  loop f

def main (args : List String) : IO Unit := do
  match args with
  | ["mfe"] => loop fun s w =>
    let r := (zukerFoldB w.length w).val
    let o := match (optimumB w.length w).val with | some (e, c) => s!"{e}x{c}" | none => "none"
    s!"{s} {showCost r.1} {showCost (zukerB 30 w).val} {String.ofList r.2.render} {o}"
  | ["dos"] => loop fun s w => (densityOfStates w).foldl (fun t x => t ++ s!" {x.1}:{x.2}") s
  | ["z"] => loop fun s w =>
    let a := mccaskillI true w.length w
    let b := mccaskillI true 30 w
    s!"{s} {a.lo.m} {a.lo.e} {a.hi.m} {a.hi.e} {b.lo.m} {b.lo.e} {b.hi.m} {b.hi.e}"
  | ["steps"] => loop fun _ w => s!"{w.length} {(zukerFoldB w.length w).steps}"
  | _ => IO.eprintln "usage: tier1dp mfe|dos|z|steps < words"
