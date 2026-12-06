import WobbleModels.G1WeightedSemantics
namespace SixPair.WeightedCompact
open RNA WeightedGap LocalRoles Chart WeightedSemantics Std.Sat Std.Tactic.BVDecide
open Chart.Semantics (Descriptor)

private def number (s : String) : Except String Nat := do
  let some i := s.toNat? | throw "bad natural number"
  return i

private def ix (n : Nat) (s : String) : Except String (Fin n) := do
  let k ← number s
  if h : k < n then return ⟨k,h⟩ else throw "bad index"

private def descriptor (s t : String) : Except String (Descriptor 59) := do
  let r ← ix 59 s
  match t with
  | "0" => return (r,.opening)
  | "1" => return (r,.closing)
  | "2" => return (r,.dot)
  | _ => throw "invalid descriptor"

private def atom (s : String) : Except String (Atom 59) := do
  let [r,k,q,t,g] := s.splitOn " " | throw "invalid gate"
  return .gate (← descriptor r k) (← descriptor q t) (← number g)

private def entry (s : String) : Except String (Arc 1684 × Bool) := do
  let [x,y,z] := s.splitOn "," | throw "invalid weighted arc"
  let i ← ix 1684 x
  let j ← ix 1684 y
  if h : i < j then
    match z with
    | "1" => return (⟨i,j,h⟩,false)
    | "2" => return (⟨i,j,h⟩,true)
    | _ => throw "invalid bound"
  else throw "unordered endpoints"

private def reason (s : String) : Except String (Reason 1684 59) := do
  match s.splitOn " " with
  | ["s",r,q,k] => return .small (← ix 59 r) (← ix 59 q) (← number k)
  | "w" :: ps => return .row (← ps.mapM entry)
  | _ => throw "invalid clause reason"

private def dotRoles : Array (Fin 59) := #[1,4,7,9,11,14,16,18,20,23,26,28,30,33,35,37,39,42,45,47,49,52,54,56,58]

def result (v : Nat → Atom 59) (f : CNF Nat) (rs : Array (Reason 1684 59)) (p : Array LRAT.IntAction) :
    Option (PLift (¬ ∃ w, WeightedGap.Designs w Literal.target)) := do
  let c ← WeightedChart.certificate
  if ok : validAll Literal.target c.1 v f rs = true then
    if checked : LRAT.check p f = true then
      return ⟨no_design Literal.target c.1 c.2.down v f rs ok p checked⟩
  none

def run : IO Unit := do
  let f ← loadFormula "compact.cnf"
  let gs ← IO.ofExcept ((← IO.FS.lines "compact.gates").mapM atom)
  let rs ← IO.ofExcept ((← IO.FS.lines "compact.reasons").mapM reason)
  let v (i : Nat) : Atom 59 :=
    if h : i < 59 then .fam ⟨i,h⟩
    else if h : i < 118 then .sign ⟨i-59,by omega⟩
    else if i < 143 then .dot (dotRoles[i-118]?.getD 0)
    else gs[i-143]?.getD (.fam 0)
  if (← (System.FilePath.mk "weighted-sample").pathExists) then
    let c ← IO.ofExcept LiteralChart.chart
    for s in (← IO.FS.lines "weighted-sample") do
      let i ← IO.ofExcept (ix rs.size s)
      let some cl := f.clauses[i.val]? | throw (IO.userError "missing clause")
      unless valid Literal.target c v cl rs[i] do throw (IO.userError s!"bad clause {i.val}")
    IO.println "accepted weighted sample reasons"
  else
    let p ← LRAT.loadLRATProof "compact.lrat"
    unless (result v f rs p).isSome do throw (IO.userError "weighted proof rejected")
    IO.println s!"accepted weighted non-designability of the literal 1684-site target; {f.clauses.size} verified clause reasons and {p.size} LRAT actions"

#print axioms result
end SixPair.WeightedCompact
