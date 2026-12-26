import Complexity.Main
/-! Prints targets of the reduction, for comparison with `tools/emit.cpp`. -/
open RNAComplexity
def ch : Br → Char | .op => '(' | .cl => ')' | .dot => '.'
def sh (t : List Br) : String := String.ofList (t.map ch)
def fs : List NAE3 := [⟨1, [(0,0,0)]⟩, ⟨2, [(0,0,1)]⟩, ⟨3, [(0,1,2)]⟩, ⟨3, [(0,0,1),(1,1,2),(2,2,0)]⟩, ⟨2, [(1,0,0),(0,1,1)]⟩]
def main : IO Unit := do
  for f in fs do
    IO.println (sh (reduce P0 0 f))
    IO.println (sh (reduceBal f))
    for t in [1, 2, 3] do IO.println (sh (reduce (Pθ t) 0 f))
#eval main
