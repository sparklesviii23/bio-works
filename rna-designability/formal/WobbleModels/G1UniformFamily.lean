import Mathlib.Tactic
import WobbleModels.ShortLiteral
import WobbleModels.G1GapRestriction
namespace SixPair.UniformY
open ShortLiteral (Fragment)
open ShortLiteral.Fragment

def dotted (s : Fragment) := cat dot (cat s dot)
def layer (s : Fragment) := wrap (dotted s)
def arm (k : Nat) := wrap (layer^[k] (wrap dot))
def fork (k : Nat) := wrap (cat (arm k) (cat (arm k) (arm k)))
def distal (k : Nat) := cat (arm k) (cat (fork k) (fork k))
def spoke (k d : Nat) :=
  wrap (wrap ((fun s => dotted (wrap s))^[d] (wrap (distal k))))
def shape (k : Nat) := cat (spoke k 1) (cat (spoke k 4) (cat (spoke k 7) (arm k)))

theorem length16_shape : shape 14 = ShortLiteral.shape := rfl

/-- Each local replacement inserts the contiguous closed fragment "(.) ." (without the space)
after the old central dot. The index counts the replaced tips. -/
inductive TipInsertion : Nat → Fragment → Fragment → Prop where
  | keep (s) : TipInsertion 0 s s
  | tip : TipInsertion 1 (wrap dot) (layer (wrap dot))
  | enclose : TipInsertion n a b → TipInsertion n (wrap a) (wrap b)
  | append : TipInsertion n a b → TipInsertion m c d → TipInsertion (n+m) (cat a c) (cat b d)

private theorem flank (h : TipInsertion n a b) : TipInsertion n (dotted a) (dotted b) := by
  simpa [dotted] using TipInsertion.append (.keep dot) (TipInsertion.append h (.keep dot))

private theorem grow_arm (k) : TipInsertion 1 (arm k) (arm (k+1)) := by
  apply TipInsertion.enclose
  induction k with
  | zero => exact .tip
  | succ k ih =>
    rw [Function.iterate_succ_apply' layer (k+1),Function.iterate_succ_apply' layer k]
    rw [Function.iterate_succ_apply' layer k] at ih
    exact .enclose (flank ih)

private theorem grow_fork (k) : TipInsertion 3 (fork k) (fork (k+1)) :=
  .enclose (.append (grow_arm k) (.append (grow_arm k) (grow_arm k)))
private theorem grow_distal (k) : TipInsertion 7 (distal k) (distal (k+1)) :=
  .append (grow_arm k) (.append (grow_fork k) (grow_fork k))
private theorem grow_spoke (k d) : TipInsertion 7 (spoke k d) (spoke (k+1) d) := by
  apply TipInsertion.enclose
  apply TipInsertion.enclose
  induction d with
  | zero => exact .enclose (grow_distal k)
  | succ d ih =>
    simp only [Function.iterate_succ_apply']
    exact flank (.enclose ih)

theorem grow (k) : TipInsertion 22 (shape k) (shape (k+1)) :=
  .append (grow_spoke k 1) (.append (grow_spoke k 4) (.append (grow_spoke k 7) (grow_arm k)))

theorem change {a b} (h : TipInsertion n a b) :
    b.width = a.width + 4*n ∧ b.pairs = a.pairs+n := by
  induction h with
  | keep => simp
  | tip => decide
  | enclose _ ih => simp only [width,pairs]; omega
  | append _ _ ih₁ ih₂ => simp only [width,pairs]; omega

theorem dimensions (k : Nat) :
    (shape k).width = 188+88*k ∧ (shape k).pairs=71+22*k := by
  induction k with
  | zero => decide
  | succ k ih => have := change (grow k); omega

/-- The old sites of the local three-site tip survive at offsets 0, 1, 6.
The restored pair occupies offsets 2 and 4 in the four-site inserted block. -/
def tipMap : Fin 3 ↪o Fin 7 := OrderEmbedding.ofStrictMono ![0,1,6] (by
  intro i j h
  fin_cases i <;> fin_cases j <;> first | decide | contradiction)

def tipPair : RNA.Arc 7 := ⟨2,4,by decide⟩
def addedTip : RNA.SecondaryStructure 7 where
  arcs := {tipPair}
  isPartialMatching := by intro a ha b hb _; simp_all
  isNoncrossing := by
    intro a ha b hb
    simp only [Finset.mem_singleton] at ha hb
    subst a; subst b
    exact RNA.Arc.not_crosses_self _

theorem tip_internal : GapRestriction.Internal tipMap addedTip := by
  intro a ha i
  have eq : a=tipPair := Finset.mem_singleton.mp ha
  subst a
  fin_cases i <;> decide

theorem tip_restore :
    GapRestriction.restore tipMap addedTip tip_internal (wrap dot).structureOf =
      (layer (wrap dot)).structureOf := by
  apply RNA.SecondaryStructure.ext
  decide

#print axioms tip_restore
#print axioms length16_shape
#print axioms grow
#print axioms dimensions
end SixPair.UniformY
