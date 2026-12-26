/-
Structures with complex pseudoknots: noncrossing helices, H-type pseudoknots and kissing hairpins (K-type), anywhere a helix can
stand — in the exterior loop and in every multiloop, so pseudoknots may be nested inside outer stems — with arbitrary noncrossing
secondary structures in the gaps of a pseudoknot.

    KS   → ε | · KS | ( KS ) KS | Knot KS
    H    = A g₁ B g₂ A' g₃ B'                 (stems A of a pairs, B of b pairs)
    K    = A g₁ B g₂ A' g₃ C g₄ B' g₅ C'       (hairpins A, C; the stem B joins their loops)
    gᵢ   → noncrossing secondary structure

Positions, for a pseudoknot whose first site is `i`:
    H: A = (i + t, e - t), B = (s + t, j - t);  s = i + a + |g₁|, e = s + b + |g₂| + a - 1, j = e + |g₃| + b
    K: A = (i + t, e - t), B = (s + t, t' - t), C = (u + t, j - t);  u = e + 1 + |g₃|, t' = u + c + |g₄| + b - 1
Author: Pomirleanu Vlad-Andrei
-/
import FullTurner.ZukerSound
import Turner.Refute
namespace ComplexKnots
open Turner (Base SS)

/-- A pseudoknot: an H-type or a kissing hairpin, with perfect stems and noncrossing gap contents. -/
inductive Knot where
  | H (a b : Nat) (g₁ g₂ g₃ : SS)
  | K (a b c : Nat) (g₁ g₂ g₃ g₄ g₅ : SS)
  deriving DecidableEq, Repr

namespace Knot

/-- Number of sites. -/
def size : Knot → Nat
  | H a b g₁ g₂ g₃ => 2 * a + 2 * b + g₁.size + g₂.size + g₃.size
  | K a b c g₁ g₂ g₃ g₄ g₅ => 2 * a + 2 * b + 2 * c + g₁.size + g₂.size + g₃.size + g₄.size + g₅.size

/-- The stems `(first site, partner of the first site, number of pairs)`, for the first site `i` of the pseudoknot. -/
def stems (i : Nat) : Knot → List (Nat × Nat × Nat)
  | H a b g₁ g₂ g₃ =>
    let s := i + a + g₁.size
    let e := s + b + g₂.size + a - 1
    [(i, e, a), (s, e + g₃.size + b, b)]
  | K a b c g₁ g₂ g₃ g₄ g₅ =>
    let s := i + a + g₁.size
    let e := s + b + g₂.size + a - 1
    let u := e + 1 + g₃.size
    let t := u + c + g₄.size + b - 1
    [(i, e, a), (s, t, b), (u, t + g₅.size + c, c)]

/-- The gaps `(first site, content)`. -/
def gaps (i : Nat) : Knot → List (Nat × SS)
  | H a b g₁ g₂ g₃ =>
    let s := i + a + g₁.size
    let e := s + b + g₂.size + a - 1
    [(i + a, g₁), (s + b, g₂), (e + 1, g₃)]
  | K a b c g₁ g₂ g₃ g₄ g₅ =>
    let s := i + a + g₁.size
    let e := s + b + g₂.size + a - 1
    let u := e + 1 + g₃.size
    let t := u + c + g₄.size + b - 1
    [(i + a, g₁), (s + b, g₂), (e + 1, g₃), (u + c, g₄), (t + 1, g₅)]

/-- Number of stems: 2 for an H-type, 3 for a kissing hairpin. -/
def nstems : Knot → Nat
  | H .. => 2
  | K .. => 3

/-- All stems have at least one pair. -/
def proper : Knot → Bool
  | H a b .. => Nat.ble 1 a && Nat.ble 1 b
  | K a b c .. => Nat.ble 1 a && Nat.ble 1 b && Nat.ble 1 c

end Knot

/-- Structures with complex pseudoknots. -/
inductive KS where
  | nil
  | dot (r : KS)
  | arc (x r : KS)
  | knot (k : Knot) (r : KS)
  deriving DecidableEq, Repr

namespace KS

def size : KS → Nat
  | nil => 0
  | dot r => r.size + 1
  | arc x r => x.size + r.size + 2
  | knot k r => k.size + r.size

/-- Secondary structures are structures without pseudoknots. -/
def ofSS : SS → KS
  | .nil => nil
  | .dot r => dot (ofSS r)
  | .arc x r => arc (ofSS x) (ofSS r)

theorem size_ofSS (S : SS) : (ofSS S).size = S.size := by
  induction S with
  | nil => rfl
  | dot r ih => simp [ofSS, size, SS.size, ih]
  | arc x r ihx ihr => simp [ofSS, size, SS.size, ihx, ihr]

/-- The outermost helices, with their first sites. -/
def tops : Nat → KS → List (Nat × KS)
  | _, nil => []
  | i, dot r => tops (i + 1) r
  | i, arc x r => (i, x) :: tops (i + x.size + 2) r
  | i, knot k r => tops (i + k.size) r

/-- A pseudoknot stands at the top level. -/
def hasKnot : KS → Bool
  | nil => false
  | dot r => r.hasKnot
  | arc _ r => r.hasKnot
  | knot _ _ => true

/-- Pairs of a stem. -/
def stemArcs : Nat → Nat → Nat → List (Nat × Nat)
  | 0, _, _ => []
  | m + 1, i, j => (i, j) :: stemArcs m (i + 1) (j - 1)

/-- All base pairs. -/
def arcs : Nat → KS → List (Nat × Nat)
  | _, nil => []
  | i, dot r => r.arcs (i + 1)
  | i, arc x r => (i, i + x.size + 1) :: (x.arcs (i + 1) ++ r.arcs (i + x.size + 2))
  | i, knot k r => (k.stems i).flatMap (fun s => stemArcs s.2.2 s.1 s.2.1) ++ ((k.gaps i).flatMap (fun g => g.2.arcs g.1) ++ r.arcs (i + k.size))

end KS
end ComplexKnots
