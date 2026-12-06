import WobbleModels.ShortLiteral
import WobbleModels.SeamWordCheck
namespace SixPair.Seam12Witness

open RNA ShortLiteral
open Fragment

/-- All unchanged brackets and dots surrounding the changed stack. -/
inductive Context
  | hole
  | catLeft (c : Context) (b : Fragment)
  | catRight (a : Fragment) (c : Context)
  | wrap (c : Context)

def Context.fill : Context → Fragment → Fragment
  | .hole, a => a
  | .catLeft c b, a => .cat (c.fill a) b
  | .catRight b c, a => .cat b (c.fill a)
  | .wrap c, a => .wrap (c.fill a)

structure Placement (target : Fragment) where
  context : Context
  body : Fragment
  expanded : context.fill (.wrap (.wrap body)) = target

/-- Locate a stack together with a proof of the expanded structure. -/
private def liftWrap {a : Fragment} (found : Option (Placement a)) :
    Option (Placement (.wrap a)) :=
  found.map fun p => ⟨.wrap p.context, p.body, congrArg Fragment.wrap p.expanded⟩

def locate (left right : Nat) : (target : Fragment) → Nat → Option (Placement target)
  | .dot, _ => none
  | .cat a b, start =>
      match locate left right a start with
      | some found =>
          some ⟨.catLeft found.context b, found.body,
            congrArg (fun x => Fragment.cat x b) found.expanded⟩
      | none => (locate left right b (start + a.width)).map fun found =>
          ⟨.catRight a found.context, found.body, congrArg (Fragment.cat a) found.expanded⟩
  | .wrap (.wrap inner), start =>
      if start + 1 == left && start + inner.width + 2 == right then
        some ⟨.hole, inner, rfl⟩
      else liftWrap (locate left right (.wrap inner) (start + 1))
  | .wrap (.cat a b), start => liftWrap (locate left right (.cat a b) (start + 1))
  | .wrap .dot, _ => none

abbrev Positive := ∃ p : Placement ShortLiteral.shape,
  let source := (p.context.fill (.wrap p.body)).structureOf
  ∃ w, SixPair.Designs w source ∧ WeightedGap.Designs w source

abbrev Negative := (¬ ∃ w, WeightedGap.Designs w ShortLiteral.target) ∧
  (¬ ∃ w, SixPair.Designs w ShortLiteral.target)

theorem compose (pos : Positive) (neg : Negative) : Positive ∧ Negative := ⟨pos, neg⟩

def certificate : IO (PLift Positive) := do
  let some marked := locate 515 573 ShortLiteral.shape 0
    | throw (IO.userError "the designated inner chord is not an immediate stack")
  let fragment := marked.context.fill (.wrap marked.body)
  unless fragment.render == (← IO.FS.readFile "seam12-source.db") do
    throw (IO.userError "the literal contracted target does not match the proof geometry")
  let design ← WordBound.verify fragment.structureOf
    (← IO.FS.readFile "seam12-word.txt") (← IO.FS.readBinFile "seam12-bounds.bin")
  return ⟨⟨marked, design.down⟩⟩

#print axioms locate
#print axioms compose
#print axioms certificate

end SixPair.Seam12Witness
