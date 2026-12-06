import BalancedDesign.Optimizer
open RNA RNA.Balanced.DotKernel RNA.Balanced.FaceSearch

private def parsed (cs : List Cell) := (decode cs).getD (SecondaryStructure.empty cs.length)
private def loop : List Cell := [⟨.G, some 0⟩, ⟨.G, some 1⟩,
  ⟨.A, none⟩, ⟨.A, none⟩, ⟨.A, none⟩, ⟨.A, none⟩, ⟨.C, some 1⟩, ⟨.C, some 0⟩]
private def short := cappedTape (word loop) (parsed loop)
private def mixed : List Cell := [⟨.A,none⟩, ⟨.C,some 1⟩, ⟨.A,some 2⟩, ⟨.C,none⟩,
  ⟨.U,some 2⟩, ⟨.G,some 1⟩]
private def tie : List Cell := [⟨.A,some 0⟩, ⟨.U,some 0⟩, ⟨.A,some 1⟩, ⟨.U,some 1⟩]

private def balance (n g : Nat) : Bool := decide (0 < n ∧ 2*n ≤ 5*g ∧ 5*g ≤ 3*n)

#guard pairCount (parsed loop) == 2
#guard short.length == 6
#guard accepts (parsed loop) (word loop)
#guard gcCount (word loop : Sequence 8) == 4
#guard gcCount (word short : Sequence 6) == 4
#guard longestRun (word loop : Sequence 8) == 4
#guard longestRun (word short : Sequence 6) == 2
#guard balance 8 4 && !(balance 6 4)
#guard ((faceOptimum (parsed loop) (balance 8)).map longestRun) == some 4
#guard accepts (parsed mixed) (word mixed)
#guard ((faceOptimum (parsed mixed) (balance 6)).map longestRun) == some 1
#guard !(accepts (parsed tie) (word tie))
#guard ((faceOptimum (parsed loop) (· == 1)).map longestRun).isNone
#guard ((faceOptimum (SecondaryStructure.empty 0) (· == 0)).map longestRun) == some 0
#guard RNA.Balanced.Weighted.splitChecks 6 == 70

open RNA.Balanced.Compressed

#guard ((optimizeBalanced (parsed loop)).map longestRun) == some 4
#guard ((optimizeBalanced (parsed mixed)).map longestRun) == some 1
#guard ((optimize (SecondaryStructure.empty 0) (· == 0)).map longestRun) == some 0
#guard (optimizeBalanced (SecondaryStructure.empty 0)).isNone
#guard ((optimize (SecondaryStructure.empty 4) (· == 2)).map longestRun) == some 1
#guard ((optimize (SecondaryStructure.empty 5) (· == 1)).map longestRun) == some 2
#guard ((optimize (SecondaryStructure.empty 6) (· == 6)).map longestRun) == some 6
#guard (optimize (SecondaryStructure.empty 4) (· == 5)).isNone
#guard (RNA.Balanced.PairFree.words 30).length == 31
