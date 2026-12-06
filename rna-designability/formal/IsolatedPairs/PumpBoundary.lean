import IsolatedPairs.NestedWitness
import IsolatedPairs.RivalList
import IsolatedPairs.IntervalBound
open RNA
namespace PumpBoundary
set_option maxHeartbeats 0
set_option maxRecDepth 32000

-- (..)(((.)))(..)(.)
def long : SecondaryStructure 18 := RivalList.make
  [⟨0,3,by decide⟩, ⟨4,10,by decide⟩, ⟨5,9,by decide⟩,
   ⟨6,8,by decide⟩, ⟨11,14,by decide⟩, ⟨15,17,by decide⟩] (by decide)

def word : Sequence 18 := fun i =>
  (#[.A,.C,.C,.U,.G,.A,.A,.C,.U,.U,.C,.C,.U,.U,.G,.U,.G,.A] : Array Nucleotide)[i.val]?.getD .A
def table : Array (Array Nat) := #[
  #[0,0,0,0,19,20,20,20,39,40,60,76,77,78,80,95,100,100,114],
  #[0,0,0,0,0,20,20,20,20,40,58,58,58,60,60,80,80,100,100],
  #[0,0,0,0,0,20,20,20,20,40,58,58,58,60,60,78,80,97,99],
  #[0,0,0,0,0,0,20,20,20,39,40,57,58,58,58,76,76,79,98],
  #[0,0,0,0,0,0,0,0,20,20,38,57,58,58,58,76,76,77,95],
  #[0,0,0,0,0,0,0,0,0,20,38,38,38,40,40,58,60,77,79],
  #[0,0,0,0,0,0,0,0,0,19,20,20,20,20,20,40,40,59,78],
  #[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,20,20,40,59],
  #[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,20,20,39,59],
  #[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,20,20,39,59],
  #[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,20,20,39,39],
  #[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,19,19,20,38],
  #[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,20],
  #[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,20],
  #[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,19],
  #[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,19],
  #[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0],
  #[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0],
  #[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]]
def lookup (i j : Nat) := (table[i]?.getD #[])[j]?.getD 0

theorem certificate : UniqueDesigns word long := by
  apply IntervalBound.designs (F := lookup)
  · constructor <;> decide +kernel
  · decide +kernel
  · decide +kernel

-- Inclusion of the surviving sites after removing the innermost pair (6,8).
def keep (i : Fin 16) : Fin 18 :=
  ⟨if i.val < 6 then i.val else if i.val = 6 then 7 else i.val+2, by split <;> (try split) <;> omega⟩

theorem increasing : StrictMono keep := by decide +kernel

def liftArc (a : Arc 16) : Arc 18 :=
  ⟨keep a.left, keep a.right, increasing a.ordered⟩

theorem deletion :
    long.arcs = insert ⟨6,8,by decide⟩ (NestedArm.nestedTarget.arcs.image liftArc) := by
  decide +kernel

theorem omitted : ∀ i : Fin 18, (¬ ∃ j, keep j = i) ↔ i = 6 ∨ i = 8 := by decide +kernel

theorem boundary :
    MotifFree long ∧ IsMaximalHelixRun long ⟨4,10,by decide⟩ 3 ∧
    IsMaximalHelixRun long ⟨0,3,by decide⟩ 1 ∧ Designable long ∧
    MotifFree NestedArm.nestedTarget ∧
    IsMaximalHelixRun NestedArm.nestedTarget ⟨4,8,by decide⟩ 2 ∧
    IsMaximalHelixRun NestedArm.nestedTarget ⟨0,3,by decide⟩ 1 ∧
    ¬ Designable NestedArm.nestedTarget :=
  ⟨by decide +kernel, by decide +kernel, by decide +kernel, ⟨word, certificate⟩,
   NestedArm.eligible_obstruction.1, by decide +kernel, NestedArm.eligible_obstruction.2⟩

#print axioms boundary
#print axioms deletion
#print axioms omitted
end PumpBoundary
