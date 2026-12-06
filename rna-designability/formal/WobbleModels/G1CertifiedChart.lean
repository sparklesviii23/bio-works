import WobbleModels.G1Chart
import WobbleModels.G1Literal
import Lean.Data.Json
namespace SixPair.Chart.LiteralChart
open RNA LocalRoles Lean
abbrev Site := Fin 1684
abbrev Role := Fin 59

private structure Raw where
  sites : Array (List Nat)
  chains : Array (Array (List Nat))
  ports : List (List Nat)
  deriving FromJson

private def bounded (n x : Nat) : Except String (Fin n) :=
  if h : x < n then .ok ⟨x,h⟩ else .error "out-of-range chart index"

private def site : List Nat → Except String (Role × Nat × SiteKind)
  | [r,k,t] => do
    let j ← bounded 59 r
    match t with
    | 0 => return (j,k,.opening)
    | 1 => return (j,k,.closing)
    | 2 => return (j,k,.dot)
    | _ => throw "invalid site kind"
  | _ => .error "expected site triple"

private def entry : List Nat → Except String (Pair 1684 × Site)
  | [a,b,d] => do return ((← bounded 1684 a, ← bounded 1684 b), ← bounded 1684 d)
  | _ => .error "expected chain entry"

private def port : List Nat → Except String (Pair 1684 × Pair 1684)
  | [a,b,c,d] => do return ((← bounded 1684 a, ← bounded 1684 b),
                              (← bounded 1684 c, ← bounded 1684 d))
  | _ => .error "expected port pair"

def chart : Except String (Data 1684 59) := do
  let raw : Raw ← fromJson? (← Json.parse (include_str "data/g1-literal-chart.json"))
  let sites ← raw.sites.mapM site
  let chains ← raw.chains.mapM (fun chain => chain.mapM entry)
  let ports ← raw.ports.mapM port
  if sites.size != 1684 || chains.size != 59 || ports.length != 474 then
    throw "unexpected chart dimensions"
  let atSite (i : Site) := sites[i.val]?.getD (0,0,.opening)
  let chain (r : Role) := chains[r.val]?.getD #[]
  let atEdge (r : Role) (k : Nat) := (chain r)[k]?.getD ((0,0),0)
  return {
    len := fun r => (chain r).size
    pair := fun r k => (atEdge r k).1
    separator := fun r k => (atEdge r k).2
    role := fun i => (atSite i).1
    offset := fun i => (atSite i).2.1
    kind := fun i => (atSite i).2.2
    ports := ports
  }

def certificate : Option {c : Data 1684 59 // chartOK Literal.target c = true} := do
  let c ← chart.toOption
  if h : chartOK Literal.target c = true then return ⟨c,h⟩ else none

theorem literal_roles (accepted : certificate.isSome = true) {w : Sequence 1684}
    (normal : Normal w Literal.target) (design : Designs w Literal.target) :
    let c := (certificate.get accepted).val
    (∃ label : Role → Nucleotide, ∀ i, w i = decode (label (c.role i)) (c.kind i)) ∧
    ∀ pq ∈ c.ports, w pq.1.1 ≠ w pq.2.1 :=
  represents _ (certificate.get accepted).property normal design

#print axioms literal_roles
end SixPair.Chart.LiteralChart
