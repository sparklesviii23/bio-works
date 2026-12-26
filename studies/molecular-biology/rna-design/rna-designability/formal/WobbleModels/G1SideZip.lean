import WobbleModels.G1PlantedView
import WobbleModels.G1DecoratedSides
namespace SixPair.Planted
open RNA Plane Plane.Grove Contour BackbonePath
variable {V S : Type}

def siteSpan : DTree → Nat
  | .tip n => n
  | .one l a r => l + siteSpan a + 2 + r
  | .two l a m b r => l + siteSpan a + 2 + m + siteSpan b + 2 + r
  | .three l a m b n c r =>
    l + siteSpan a + 2 + m + siteSpan b + 2 + n + siteSpan c + 2 + r

theorem trace_dotRow (xs : List S) (t : Grove V S) :
    (dotRow xs t).trace = xs ++ t.trace := by
  induction xs <;> simp [dotRow,trace, *]

theorem view_span {t : Grove V S} {d : DTree} (v : View t d) :
    t.trace.length = siteSpan d := by
  induction v <;> simp [trace_dotRow,Child.wrap,trace,siteSpan, *] <;> omega

theorem dots_span (n : Nat) (up : Bool) (x : Nat) (h : Int) :
    ((dots n).render up x h).length = n := by
  induction n <;> simp [dots,Side.render, *]

theorem realized_span {up : Bool} {p : Dir} {d : DTree} {s : Side}
    (r : Realizes up p d s) (x : Nat) (h : Int) :
    (s.render up x h).length = siteSpan d := by
  induction r generalizing h <;> simp [Side.render,siteSpan,dots_span, *] <;> omega

theorem side_zip {t : Grove V S} {d : DTree} {up : Bool} {p : Dir} {s : Side}
    (v : View t d) (r : Realizes up p d s) (x : Nat) (h : Int) :
    let pairs := t.trace.zip (s.render up x h)
    pairs.map Prod.fst = t.trace ∧ pairs.map Prod.snd = s.render up x h := by
  have eq := (view_span v).trans (realized_span r x h).symm
  exact ⟨List.map_fst_zip eq.le,List.map_snd_zip eq.ge⟩

#print axioms side_zip
end SixPair.Planted
