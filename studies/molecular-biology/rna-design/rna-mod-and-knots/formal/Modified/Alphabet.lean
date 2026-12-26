/-
The extended alphabet: the four standard nucleotides and four modified ones,

    P = pseudouridine (Ψ),   M = N1-methylpseudouridine (m1Ψ),   S = N6-methyladenosine (m6A),   I = inosine.

Every modified base has a fallback (P, M ↦ U, S ↦ A, I ↦ G) and a list of published pairing partners (ViennaRNA 2.8.0
JSON files, field `pairing_partners`).  Provenance: ../../PARAMETERS.md, section A.
Author: Pomirleanu Vlad-Andrei
-/
import FullTurner.Model
namespace Modified
open Turner (Base SS legalGU)

/-- Nucleotides of the extended alphabet. -/
inductive MBase where
  | A | C | G | U | P | M | S | I
  deriving DecidableEq, Repr

namespace MBase

/-- The unmodified base whose Turner 2004 parameters are used where no modified parameter is published. -/
def fallback : MBase → Base
  | A => .A | C => .C | G => .G | U => .U | P => .U | M => .U | S => .A | I => .G

/-- The standard nucleotides inside the extended alphabet. -/
def ofBase : Base → MBase
  | .A => A | .C => C | .G => G | .U => U

/-- `x` is one of the four modified nucleotides. -/
def isMod : MBase → Bool
  | P | M | S | I => true
  | _ => false

/-- Published pairing partners of a modified nucleotide. -/
def partners : MBase → List Base
  | P => [.A, .G] | M => [.A, .G] | S => [.U] | I => [.U, .C]
  | _ => []

theorem fallback_ofBase (b : Base) : (ofBase b).fallback = b := by cases b <;> rfl

theorem isMod_ofBase (b : Base) : (ofBase b).isMod = false := by cases b <;> rfl

end MBase

/-- The letter at site `i`; `A` outside the word, as in `Turner.site`. -/
def msite (w : List MBase) (i : Nat) : MBase := w.getD i .A

/-- The word of fallback letters. -/
def fallbackWord (w : List MBase) : List Base := w.map MBase.fallback

/-- A word of standard nucleotides, read in the extended alphabet. -/
def unmodified (w : List Base) : List MBase := w.map MBase.ofBase

/-- Replace every `a` by `b` (for example `U ↦ M`: global substitution by N1-methylpseudouridine). -/
def subst (a b : MBase) (w : List MBase) : List MBase := w.map fun c => if c = a then b else c

/-- Replace the letter at site `k`. -/
def setAt (w : List MBase) (k : Nat) (b : MBase) : List MBase := w.set k b

theorem length_fallbackWord (w : List MBase) : (fallbackWord w).length = w.length := List.length_map _

theorem length_unmodified (w : List Base) : (unmodified w).length = w.length := List.length_map _

theorem site_fallbackWord (w : List MBase) (i : Nat) : Turner.site (fallbackWord w) i = (msite w i).fallback := by
  unfold Turner.site msite fallbackWord
  rw [List.getD_eq_getElem?_getD, List.getD_eq_getElem?_getD, List.getElem?_map]
  cases w[i]? <;> rfl

theorem fallbackWord_unmodified (w : List Base) : fallbackWord (unmodified w) = w := by
  simp [fallbackWord, unmodified, List.map_map, Function.comp_def, MBase.fallback_ofBase]

/-- Legal pairs of the extended alphabet: Watson-Crick or wobble pairs of the fallbacks, and every modified base only
with a published partner. -/
def mlegal (x y : MBase) : Bool :=
  legalGU x.fallback y.fallback && (!x.isMod || x.partners.contains y.fallback) && (!y.isMod || y.partners.contains x.fallback)

/-- The partner lists exclude no pair of the fallbacks: the legal pairs are exactly those of the fallback letters. -/
theorem mlegal_eq (x y : MBase) : mlegal x y = legalGU x.fallback y.fallback := by
  cases x <;> cases y <;> rfl

/-- `mrna! "GGGAAMCCC"` is the list of letters of the extended alphabet. -/
macro "mrna!" s:str : term => do
  let cs ← s.getString.toList.mapM fun c => match c with
    | 'A' => `(MBase.A) | 'C' => `(MBase.C) | 'G' => `(MBase.G) | 'U' => `(MBase.U)
    | 'P' => `(MBase.P) | 'M' => `(MBase.M) | 'S' => `(MBase.S) | 'I' => `(MBase.I)
    | _ => Lean.Macro.throwErrorAt s "letters A, C, G, U, P, M, S, I expected"
  `([$(cs.toArray),*])

end Modified
