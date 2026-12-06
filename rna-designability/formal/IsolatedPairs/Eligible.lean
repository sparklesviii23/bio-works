import IsolatedPairs.Witness
import RNA.Helix
import RNA.Motifs
open RNA
namespace Isolated

set_option maxRecDepth 32000
set_option maxHeartbeats 10000000

theorem eligible_obstruction :
    MotifFree target ∧ IsMaximalHelixRun target (edge! 0 3) 1 ∧ ¬ Designable target :=
  ⟨by decide +kernel, by decide +kernel, not_designable⟩

#print axioms eligible_obstruction
end Isolated
