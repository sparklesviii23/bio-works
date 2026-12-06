import RNA.StructureOperations
namespace SixPair.Literal
open RNA

inductive Fragment where
  | dot
  | cat (left right : Fragment)
  | wrap (inside : Fragment)

namespace Fragment

def width : Fragment → Nat
  | dot => 1
  | cat a b => a.width + b.width
  | wrap a => a.width + 2

def pairs : Fragment → Nat
  | dot => 0
  | cat a b => a.pairs + b.pairs
  | wrap a => a.pairs + 1

def structureOf : (a : Fragment) → SecondaryStructure a.width
  | dot => SecondaryStructure.empty 1
  | cat a b => a.structureOf.appendConsecutive b.structureOf
  | wrap a => a.structureOf.wrapOuter

theorem count_eq (a : Fragment) : pairCount a.structureOf = a.pairs := by
  induction a with
  | dot => rfl
  | cat a b ha hb =>
    exact (SecondaryStructure.pairCount_appendConsecutive _ _).trans (congrArg₂ Nat.add ha hb)
  | wrap a ha =>
    exact (SecondaryStructure.pairCount_wrapOuter _).trans (congrArg (· + 1) ha)

def render : Fragment → String
  | dot => "."
  | cat a b => a.render ++ b.render
  | wrap a => "(" ++ a.render ++ ")"

end Fragment
open Fragment

private def dotted (a : Fragment) := cat dot (cat a dot)
private def arm := wrap ((fun a => wrap (dotted a))^[17] (wrap dot))
private def fork := wrap (cat arm (cat arm arm))
private def distal := cat arm (cat fork fork)

-- The two outer and two inner faces adjacent to the ends delimit the dotted run.
private def spoke (dottedDepths : Nat) :=
  wrap (wrap ((fun a => dotted (wrap a))^[dottedDepths] (wrap distal)))

def shape := cat (spoke 1) (cat (spoke 4) (cat (spoke 7) arm))

set_option maxRecDepth 8192
set_option maxHeartbeats 8000000
def text : String := include_str "data/g1-y-compact-witness.db"
theorem same_literal : shape.render ++ "\n" = text := by decide
theorem width_eq : shape.width = 1684 := by decide
theorem pairs_eq : shape.pairs = 445 := by decide

def target : SecondaryStructure 1684 := width_eq ▸ shape.structureOf

theorem target_pairCount : pairCount target = 445 := by
  have transport {n m : Nat} (h : n=m) (s : SecondaryStructure n) :
      pairCount (h ▸ s : SecondaryStructure m) = pairCount s := by subst m; rfl
  exact (transport width_eq _).trans ((count_eq _).trans pairs_eq)

#print axioms same_literal
#print axioms target_pairCount
end SixPair.Literal
