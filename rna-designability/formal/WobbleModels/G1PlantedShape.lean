import WobbleModels.G1FaceMultiplicity
import WobbleModels.G1DecoratedSides
namespace SixPair.Planted
open Plane Plane.Grove Contour BackbonePath
variable {V S : Type}

/-- Immediate children in plane order, with all positional identities kept by the source grove. -/
def kids : Grove V S → List V
  | .nil => []
  | .dot _ t => kids t
  | .edge q _ _ _ t => q :: kids t

def arity (g : Grove V S) := (kids g).length

def cost : Grove V S → Nat
  | .nil => 0
  | .dot _ t => cost t
  | .edge _ _ _ b t => (if 2 ≤ arity b then 1 else 0) + cost b + cost t

def forks (g : Grove V S) := (if 2 ≤ arity g then 1 else 0) + cost g

def rank : DTree → Nat
  | .tip _ => 0
  | .one .. => 1
  | .two .. => 2
  | .three .. => 3

def bump : DTree → DTree
  | .tip k => .tip (k+1)
  | .one k a h => .one (k+1) a h
  | .two k a h b i => .two (k+1) a h b i
  | .three k a h b i c j => .three (k+1) a h b i c j

/-- Prepending a child opens an empty leading dot gap. The old leading gap now
lies between that child and the old first child (or at the end). -/
inductive Prepend (b : DTree) : DTree → DTree → Prop where
  | tip (k) : Prepend b (.tip k) (.one 0 b k)
  | one (k a h) : Prepend b (.one k a h) (.two 0 b k a h)
  | two (k a h c i) : Prepend b (.two k a h c i) (.three 0 b k a h c i)

/-- The index retains each original face and both endpoint labels, including all dot sites. -/
inductive Encodes : Grove V S → DTree → Prop where
  | nil : Encodes .nil (.tip 0)
  | dot (i : S) : Encodes t d → Encodes (.dot i t) (bump d)
  | edge {b t : Grove V S} {db dt d : DTree} (q : V) (l r : S) : Encodes b db → Encodes t dt → Prepend db dt d →
      Encodes (.edge q l r b t) d

theorem Encodes.count {t : Grove V S} {d : DTree} (e : Encodes t d) :
    rank d = arity t ∧ wt d.erase = forks t := by
  induction e with
  | nil => exact ⟨rfl,rfl⟩
  | @dot t d i e ih =>
    change rank (bump d) = arity t ∧ wt (bump d).erase = forks t
    cases d <;> exact ih
  | @edge b t db dt d q l r eb et make ib it =>
    obtain ⟨_,hb⟩ := ib
    obtain ⟨rt,ht⟩ := it
    cases make <;> simp only [rank] at rt ⊢ <;>
      simp only [arity,kids,List.length_cons] at rt ⊢ <;>
      simp [forks,arity,kids,cost,← rt,DTree.erase,wt] at ht ⊢ <;>
      simp only [forks,arity] at hb <;> omega

/-- Only nested face bodies are checked; a forest suffix shares its face with its prefix. -/
def Small : Grove V S → Prop
  | .nil => True
  | .dot _ t => Small t
  | .edge _ _ _ b t => arity b ≤ 3 ∧ Small b ∧ Small t

theorem encode (t : Grove V S) (inner : Small t) (top : arity t ≤ 3) :
    ∃ d, Encodes t d := by
  induction t with
  | nil => exact ⟨_,.nil⟩
  | dot i t ih =>
    obtain ⟨d,e⟩ := ih inner top
    exact ⟨_,.dot i e⟩
  | edge q l r b t ib it =>
    have bound : arity t + 1 ≤ 3 := top
    obtain ⟨db,eb⟩ := ib inner.2.1 inner.1
    obtain ⟨dt,et⟩ := it inner.2.2 (by omega)
    have ht := et.count.1
    cases dt with
    | tip k => exact ⟨_,.edge q l r eb et (.tip k)⟩
    | one k a h => exact ⟨_,.edge q l r eb et (.one k a h)⟩
    | two k a h c i => exact ⟨_,.edge q l r eb et (.two k a h c i)⟩
    | three => simp only [rank] at ht; omega

#print axioms encode
#print axioms Encodes.count
end SixPair.Planted
