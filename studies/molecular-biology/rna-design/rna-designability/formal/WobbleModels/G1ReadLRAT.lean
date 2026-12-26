import Std.Tactic.BVDecide.LRAT.Checker
import Std.Tactic.BVDecide.LRAT.Parser
open Std.Sat Std.Tactic.BVDecide

/-- Input is DIMACS with a header and one complete clause per line. -/
def loadFormula (filename : String) : IO (CNF Nat) := do
  let src ← IO.FS.Handle.mk filename .read
  let ["p","cnf",v,n] := (← src.getLine).trimAscii.toString.splitOn " "
    | throw (IO.userError "bad header")
  let some bound := v.toNat? | throw (IO.userError "bad variable count")
  let some count := n.toNat? | throw (IO.userError "bad clause count")
  let mut cnf : CNF Nat := .emptyWithCapacity count
  for _ in [:count] do
    let fields := (← src.getLine).trimAscii.toString.splitOn " "
    let "0" :: xs := fields.reverse | throw (IO.userError "bad terminator")
    let mut clause := []
    for x in xs do
      let some lit := x.toInt? | throw (IO.userError "bad literal")
      unless 0 < lit.natAbs && lit.natAbs ≤ bound do
        throw (IO.userError "literal out of range")
      clause := (lit.natAbs-1,decide (lit>0)) :: clause
    cnf := cnf.add clause
  unless (← src.getLine).isEmpty do throw (IO.userError "trailing formula")
  return cnf

def main (args : List String) : IO Unit := do
  let [formula,cert] := args | throw (IO.userError "expected CNF and LRAT paths")
  let cnf ← loadFormula formula
  let proof ← LRAT.loadLRATProof cert
  unless LRAT.check proof cnf do throw (IO.userError "LRAT verification failed")
  IO.println s!"Std LRAT.check accepted {cnf.clauses.size} clauses and {proof.size} proof actions."

#print axioms LRAT.check_sound
