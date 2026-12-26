import WobbleModels.G1WeightedChart
import WobbleModels.ShortChart
namespace SixPair.ShortWeightedChart
open RNA WeightedGap LocalRoles Chart WeightedChart
abbrev Claim (c : Data 1420 59) := ∀ w : Sequence 1420,
    WeightedGap.Designs w ShortLiteral.target → TargetWC w ShortLiteral.target →
    (∃ f d, ∀ i, describes c f d w i) ∧ ∀ pq ∈ c.ports, w pq.1.1 ≠ w pq.2.1

def certificate : Option (Σ c : Data 1420 59, PLift (Claim c)) := do
  let c ← ShortChart.certificate
  let positions := Array.ofFn fun r : Fin 59 => (List.finRange 1420).filter fun i =>
    c.val.kind i == .dot && c.val.role i == r
  let dots (r : Fin 59) := positions[r.val]?.getD []
  let root (r : Fin 59) := (dots r).head?.getD 0
  let prev (i : Fin 1420) := ((dots (c.val.role i)).filter (· < i)).getLast?.getD i
  if h : (List.finRange 1420).all (dotOKAt (T:=ShortLiteral.target) c.val root prev) = true then
    return ⟨c.val,⟨fun _ des wc => weighted_roles c.val c.property root prev
      (fun i => List.all_eq_true.mp h i (List.mem_finRange i)) des wc⟩⟩
  else none

#print axioms certificate
end SixPair.ShortWeightedChart
