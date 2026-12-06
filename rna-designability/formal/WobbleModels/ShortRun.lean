import WobbleModels.ShortSemantics
import WobbleModels.ShortWeightedChart
import WobbleModels.G1ResidualCover
namespace SixPair.ShortRun
open RNA WeightedGap LocalRoles Chart ShortSemantics Std.Sat Std.Tactic.BVDecide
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

private def entry (s : String) : Except String (Arc 1420 × Bool) := do
  let [x,y,z] := s.splitOn "," | throw "invalid weighted arc"
  let i ← ix 1420 x
  let j ← ix 1420 y
  if h : i < j then
    match z with
    | "1" => return (⟨i,j,h⟩,false)
    | "2" => return (⟨i,j,h⟩,true)
    | _ => throw "invalid bound"
  else throw "unordered endpoints"

private def reason (s : String) : Except String (Reason 1420 59) := do
  match s.splitOn " " with
  | ["s",r,q,k] => return .small (← ix 59 r) (← ix 59 q) (← number k)
  | "w" :: ps => return .row (← ps.mapM entry)
  | _ => throw "invalid clause reason"

private def dotRoles : Array (Fin 59) := #[1,4,7,9,11,14,16,18,20,23,26,28,30,33,35,37,39,42,45,47,49,52,54,56,58]

open ResidualCover

abbrev NoDesign := (¬ ∃ w, WeightedGap.Designs w ShortLiteral.target) ∧
  (¬ ∃ w, SixPair.Designs w ShortLiteral.target)

private def certifiedTarget (f : CNF Nat) (rs : Array (Reason 1420 59))
    (v : Nat → Atom 59) (unsat : f.Unsat) :
    Option (PLift NoDesign) := do
  let c ← ShortWeightedChart.certificate
  if ok : validAll ShortLiteral.target c.1 v f rs = true then
    have hw := no_design_of_unsat ShortLiteral.target c.1 c.2.down v f rs ok unsat
    return ⟨hw,fun hu => hw (unweighted_to_weighted _ hu)⟩
  none

def certificate : IO (PLift NoDesign) := do
  let base ← loadFormula "compact.cnf"
  let src ← loadFormula "source.cnf"
  let gs ← IO.ofExcept ((← IO.FS.lines "compact.gates").mapM atom)
  let v (i : Nat) : Atom 59 :=
    if h : i < 59 then .fam ⟨i,h⟩
    else if h : i < 118 then .sign ⟨i-59,by omega⟩
    else if i < 143 then .dot (dotRoles[i-118]?.getD 0)
    else gs[i-143]?.getD (.fam 0)
  let bound := 143 + gs.size
  let rows := (Array.finRange src.clauses.size).filterMap fun i =>
    if base.clauses[i.val]? == some src.clauses[i] then none else some src.clauses[i]
  let sourceProof ← LRAT.loadLRATProof "source.lrat"
  if sourceOK : LRAT.check sourceProof src = true then
    IO.println s!"source LRAT accepted, checking {rows.size} residual clauses"
    (← IO.getStdout).flush
    if hb : base.clauses.all (bounded bound) = true then
      let mut known : Σ cs : List ResidualCover.Clause, PLift (Consequence base cs) :=
        ⟨[],⟨by intro a ha c hc; simp at hc⟩⟩
      for i in [:((rows.size+11)/12)] do
        let group := rows.extract (12*i) (12*i+12)
        let proof ← LRAT.loadLRATProof (toString i ++ ".lrat")
        let some checked := certified base bound group hb proof
          | throw (IO.userError s!"invalid residual proof {i}")
        known := ⟨group.toList ++ known.1, ⟨join checked.down known.2.down⟩⟩
        if (i+1)%10 == 0 then
          IO.println s!"accepted {i+1} residual groups"
          (← IO.getStdout).flush
      let some closed := close base src known.1 known.2.down (LRAT.check_sound _ _ sourceOK)
        | throw (IO.userError "incomplete source coverage")
      IO.println s!"source and {rows.size} residual clauses joined; checking literal chart and {base.clauses.size} reasons"
      (← IO.getStdout).flush
      let rs ← IO.ofExcept ((← IO.FS.lines "compact.reasons").mapM reason)
      let some result := certifiedTarget base rs v closed.down
        | throw (IO.userError "short chart or physical reasons rejected")
      return result
    else throw (IO.userError "selector bound overlaps common variables")
  else throw (IO.userError "invalid source LRAT")

#print axioms certifiedTarget
def run : IO Unit := do
  let _ ← certificate
  IO.println "accepted weighted and unweighted non-designability of the literal 1420-site length-16 target"

#print axioms certificate
end SixPair.ShortRun
