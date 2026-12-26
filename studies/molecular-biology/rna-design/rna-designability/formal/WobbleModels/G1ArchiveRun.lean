import WobbleModels.G1CertifiedChart
import WobbleModels.G1CheckReasons
import WobbleModels.G1ReadLRAT
namespace SixPair.Chart.Archive
open RNA LocalRoles LiteralChart Semantics Std.Sat Std.Tactic.BVDecide

private def number (s : String) : Except String Nat := match s.toNat? with
  | some k => .ok k
  | none => .error "invalid natural number"

private def index (n : Nat) (s : String) : Except String (Fin n) := do
  let k ← number s
  if h : k < n then return ⟨k,h⟩ else throw "index out of range"

private def descriptor (s t : String) : Except String (Descriptor 59) := do
  let r ← index 59 s
  match t with
  | "0" => return (r,.opening)
  | "1" => return (r,.closing)
  | "2" => return (r,.dot)
  | _ => throw "invalid descriptor"

private def atom (s : String) : Except String (Atom 59) := do
  let [r,k,q,t] := s.splitOn " " | throw "bad gate"
  return .gate (← descriptor r k) (← descriptor q t)

private def reason (s : String) : Except String (Reason 1684 59) := do
  match s.splitOn " " with
  | ["s",r,q,k] => return .small (← index 59 r) (← index 59 q) (← number k)
  | "w" :: ps =>
    return .row (← ps.mapM fun pair => do
      let [i,j] := pair.splitOn "," | throw "bad endpoints"
      return (← index 1684 i, ← index 1684 j))
  | _ => throw "bad clause reason"

private def result (v : Nat → Atom 59) (f : CNF Nat) (rs : Array (Reason 1684 59))
    (p : Array LRAT.IntAction) : Option (PLift (¬ ∃ w, Designs w Literal.target)) := do
  let c ← certificate
  if ok : allReasons Literal.target c.val v f rs = true then
    if checked : LRAT.check p f = true then
      return ⟨concrete_exclusion _ _ c.property _ _ _ ok _ checked⟩
  none

def run : IO Unit := do
  let chart ← IO.ofExcept chart
  let f ← loadFormula "full.cnf"
  let lines ← IO.FS.lines "reasons"
  unless lines.size == 7924 + f.clauses.size do throw (IO.userError "bad reason count")
  let gates ← IO.ofExcept ((lines.extract 0 7924).mapM atom)
  let rs ← IO.ofExcept ((lines.extract 7924 lines.size).mapM reason)
  let bases := #[Nucleotide.A,.C,.G,.U]
  let v (i : Nat) : Atom 59 :=
    if h : i < 236 then .base ⟨i/4,by omega⟩ (bases[i%4]?.getD .A)
    else gates[i-236]?.getD (.base 0 .A)
  IO.println s!"read {gates.size} WC gates and {rs.size} clause reasons"
  if (← (System.FilePath.mk "sample").pathExists) then
    let ids := (← IO.FS.lines "sample").toList
    for s in ids do
      let i ← IO.ofExcept (index rs.size s)
      let some cl := f.clauses[i.val]? | throw (IO.userError "clause absent")
      unless validReason Literal.target chart v cl rs[i] do
        throw (IO.userError s!"invalid reason at {i.val}")
    IO.println s!"accepted {ids.length} selected clause reasons"
  else
    let p ← LRAT.loadLRATProof "full.lrat"
    unless (result v f rs p).isSome do throw (IO.userError "joint certificate rejected")
    IO.println s!"joint certificate accepted on the literal target, {f.clauses.size} clauses and {p.size} LRAT actions"

end SixPair.Chart.Archive
