import WobbleModels.G1DecoratedSides
/-! A side tree with a branch carrying two branch-containing
children cannot be realized. This is the local step of the obstruction to
`nine_of_leaf_colorings`'s premise when the cut leaf is badly placed. -/

namespace SixPair.LeafObstruction
open RNA BackbonePath Contour

theorem two_heavy_unrealizable {up : Bool} {p : Dir} {l m r : Nat} {a b : DTree} {s : Side}
    (ha : 0 < wt a.erase) (hb : 0 < wt b.erase) :
    ¬ Realizes up p (.two l a m b r) s := by
  intro h
  cases h with
  | two ok pa pb _ _ =>
    rcases pa with rfl | pa
    · rcases pb with rfl | pb
      · simp at ok
      · omega
    · omega

theorem three_heavy_unrealizable {up : Bool} {p : Dir} {l m n r : Nat} {a b c : DTree}
    {s : Side} (ha : 0 < wt a.erase) (hb : 0 < wt b.erase) :
    ¬ Realizes up p (.three l a m b n c r) s := by
  intro h
  cases h with
  | three ok pa pb _ _ _ _ =>
    rcases pa with rfl | pa
    · rcases pb with rfl | pb
      · simp at ok
      · omega
    · omega

/-- The cherry side of the witness `()((()())(()()))((()())(()()))`:
a branch whose two children are themselves branches with two leaves. -/
def twig : DTree := .two 0 (.tip 0) 0 (.tip 0) 0
def cherry : DTree := .two 0 twig 0 twig 0

theorem cherry_unrealizable (up : Bool) (p : Dir) (s : Side) :
    ¬ Realizes up p cherry s :=
  two_heavy_unrealizable (by decide) (by decide)

#print axioms two_heavy_unrealizable
#print axioms three_heavy_unrealizable
#print axioms cherry_unrealizable
end SixPair.LeafObstruction
