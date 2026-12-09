/-
The Full Turner 2004 nearest-neighbour model in exact integers (unit: dcal/mol = 0.01 kcal/mol).

The loop energies are those of ViennaRNA with the parameter file `rna_turner2004.par` at 37 °C:
all stacks, hairpins with terminal mismatches and special loops, bulges, the complete tables for 1 x 1,
1 x 2 and 2 x 2 internal loops, mismatches in all other internal loops, linear multiloops.
Dangling ends: convention `-d2` (default of RNAfold) in `full`, convention `-d0` in `full0`.
Provenance and scope: ../FULL_MODEL.md.
Author: Pomirleanu Vlad-Andrei
-/
import FullTurner.Params
namespace FullTurner
open Turner (Base SS site legalGU)

/-! ## Loop models on a fixed word -/

/-- The loop energies of one word.  All arguments are sites: in contrast to the model of phase 1, the energy of a
loop may depend on every letter in it. -/
structure Loops where
  /-- the sites `i < j` may pair -/
  pair : Nat → Nat → Bool
  /-- hairpin loop closed by `(i, j)` -/
  hairpin : Nat → Nat → Int
  /-- stack, bulge or internal loop with outer pair `(i, j)` and inner pair `(k, l)` -/
  interior : Nat → Nat → Nat → Nat → Int
  /-- closing pair of a multiloop -/
  mlClose : Nat → Nat → Int
  /-- inner branch of a multiloop -/
  mlBranch : Nat → Nat → Int
  /-- unpaired site in a multiloop -/
  mlUnp : Int
  /-- outermost pair, in the exterior loop -/
  ext : Nat → Nat → Int

namespace Loops
variable (L : Loops)

/-- Branches and unpaired sites of a multiloop with content `x` starting at site `i`. -/
def mlLoop : Nat → SS → Int
  | _, .nil => 0
  | i, .dot r => L.mlUnp + mlLoop (i + 1) r
  | i, .arc x r => L.mlBranch i (i + x.size + 1) + mlLoop (i + x.size + 2) r

/-- The exterior loop. -/
def extLoop : Nat → SS → Int
  | _, .nil => 0
  | i, .dot r => extLoop (i + 1) r
  | i, .arc x r => L.ext i (i + x.size + 1) + extLoop (i + x.size + 2) r

/-- Energy of the loop closed by the pair at site `i` with content `x`:
no inner pair is a hairpin, one is a stack, bulge or internal loop, more is a multiloop. -/
def loop (i : Nat) (x : SS) : Int :=
  match x.tops (i + 1) with
  | [] => L.hairpin i (i + x.size + 1)
  | [(k, y)] => L.interior i (i + x.size + 1) k (k + y.size + 1)
  | _ :: _ :: _ => L.mlClose i (i + x.size + 1) + L.mlLoop (i + 1) x

/-- Sum of the energies of all loops closed by pairs. -/
def loops : Nat → SS → Int
  | _, .nil => 0
  | i, .dot r => loops (i + 1) r
  | i, .arc x r => L.loop i x + loops (i + 1) x + loops (i + x.size + 2) r

/-- All pairs are allowed. -/
def ok : Nat → SS → Bool
  | _, .nil => true
  | i, .dot r => ok (i + 1) r
  | i, .arc x r => L.pair i (i + x.size + 1) && ok (i + 1) x && ok (i + x.size + 2) r

/-- Free energy: exterior loop plus all loops closed by pairs. -/
def energy (S : SS) : Int := L.extLoop 0 S + L.loops 0 S

/-- `S` is a secondary structure of the word of length `n`. -/
def Compat (n : Nat) (S : SS) : Prop := S.size = n ∧ L.ok 0 S = true

instance (n : Nat) (S : SS) : Decidable (L.Compat n S) := inferInstanceAs (Decidable (_ ∧ _))

/-- `T` is a structure on `n` sites, and every other one costs at least `gap ≥ 1` more. -/
def Unique (n : Nat) (T : SS) (gap : Int) : Prop :=
  1 ≤ gap ∧ L.Compat n T ∧ ∀ S, L.Compat n S → S ≠ T → L.energy T + gap ≤ L.energy S

end Loops

/-! ## Table access -/

/-- Number of a letter in the tables: A C G U. -/
def letter : Base → Nat
  | .A => 0 | .C => 1 | .G => 2 | .U => 3

/-- Number of a pair in the tables: CG GC GU UG AU UA.  The value 6 stands for "no pair". -/
def ptype : Base → Base → Nat
  | .C, .G => 0 | .G, .C => 1 | .G, .U => 2 | .U, .G => 3 | .A, .U => 4 | .U, .A => 5
  | _, _ => 6

/-- Entry `k` of a packed row. -/
def entry (row k : Nat) : Int := Int.ofNat (row >>> (12 * k) % 4096) - 2048

def table1 (t : List (List Int)) (a b : Nat) : Int := (t.getD a []).getD b 0

/-- Mismatch tables: pair type and two letters. -/
def mismatch (t : List Nat) (a : Nat) (x y : Base) : Int := entry (t.getD a 0) (4 * letter x + letter y)

def int11 (a b : Nat) (x y : Base) : Int :=
  entry ((Params.int11.getD a []).getD b 0) (4 * letter x + letter y)
def int21 (a b : Nat) (x y z : Base) : Int :=
  entry ((Params.int21.getD a []).getD b 0) (16 * letter x + 4 * letter y + letter z)
def int22 (a b : Nat) (x y z u : Base) : Int :=
  entry ((Params.int22.getD a []).getD b 0) (64 * letter x + 16 * letter y + 4 * letter z + letter u)

/-- `p` holds for all four letters. -/
def allB (p : Base → Bool) : Bool := p .A && (p .C && (p .G && p .U))

theorem allB_spec {p : Base → Bool} (h : allB p = true) (x : Base) : p x = true := by
  simp only [allB, Bool.and_eq_true] at h
  cases x <;> simp only [h]

/-- `p` holds for all pairs. -/
def allPair (p : Base → Base → Bool) : Bool :=
  p .A .U && (p .U .A && (p .C .G && (p .G .C && (p .G .U && p .U .G))))

theorem allPair_spec {p : Base → Base → Bool} (h : allPair p = true) {x y : Base} (hp : legalGU x y = true) :
    p x y = true := by
  simp only [allPair, Bool.and_eq_true] at h
  cases x <;> cases y <;> first | (simp only [h]; done) | simp [legalGU] at hp

/-! ## Loop energies -/

/-- Extension beyond 30 sites: `⌊⌊1869 · log₂ (l / 30)⌋ / 25⌋`.  For `31 ≤ l ≤ 5198` this is the value
`(int)(107.856 · ln (l / 30))` of ViennaRNA. -/
def logExt (l : Nat) : Int := Int.ofNat (Nat.log2 (l ^ 1869 / 30 ^ 1869) / 25)

/-- Loop initiation: table up to 30 sites, logarithmic extension above. -/
def initiation (t : List Int) (l : Nat) : Int := if l ≤ 30 then t.getD l 0 else t.getD 30 0 + logExt l

/-- Penalty for a helix end with an AU, UA, GU or UG pair. -/
def terminal (t : Nat) : Int := if 2 ≤ t then Params.terminalAU else 0

/-- The letters of the sites `i, …, i + c - 1`. -/
def letters (f : Nat → Base) : Nat → Nat → List Base
  | 0, _ => []
  | c + 1, i => f i :: letters f c (i + 1)

/-- Special hairpin loops: triloops, tetraloops and hexaloops, with the closing pair. -/
def special (f : Nat → Base) (i j : Nat) : Option Int :=
  if j = i + 4 ∨ j = i + 5 ∨ j = i + 7 then Params.special.lookup (letters f (j + 1 - i) i) else none

/-- Hairpin loop closed by `(i, j)`.  Loops of three sites have the terminal penalty and no mismatch. -/
def hairpinE (f : Nat → Base) (i j : Nat) : Int :=
  match special f i j with
  | some e => e
  | none =>
    initiation Params.hairpin (j - (i + 1)) +
      if j = i + 4 then terminal (ptype (f i) (f j)) else mismatch Params.mismatchH (ptype (f i) (f j)) (f (i + 1)) (f (j - 1))

/-- Energy of a general internal loop with `a` and `b` sites: initiation, asymmetry, and one mismatch for each pair.
`t` and `u` are the types of the two pairs, both read from inside the loop. -/
def mixed (m : List Nat) (a b t u : Nat) (x y x' y' : Base) : Int :=
  initiation Params.internal (a + b) + min Params.ninioMax (Int.ofNat ((a - b) + (b - a)) * Params.ninio) +
    mismatch m t x y + mismatch m u x' y'

/-- Stack, bulge or internal loop with `a` sites on the 5' side and `b` sites on the 3' side.
`x`, `y` are the neighbours of the outer pair in the loop, `x'`, `y'` those of the inner pair
(`y'` on the 5' side). -/
def interiorT (a b t u : Nat) (x y x' y' : Base) : Int :=
  match a, b with
  | 0, 0 => table1 Params.stack t u
  | 0, 1 => initiation Params.bulge 1 + table1 Params.stack t u
  | 1, 0 => initiation Params.bulge 1 + table1 Params.stack t u
  | 0, b + 2 => initiation Params.bulge (b + 2) + terminal t + terminal u
  | a + 2, 0 => initiation Params.bulge (a + 2) + terminal t + terminal u
  | 1, 1 => int11 t u x y
  | 1, 2 => int21 t u x x' y
  | 2, 1 => int21 u t x' x y'
  | 1, b + 3 => mixed Params.mismatch1nI 1 (b + 3) t u x y x' y'
  | a + 3, 1 => mixed Params.mismatch1nI (a + 3) 1 t u x y x' y'
  | 2, 2 => int22 t u x y' x' y
  | 2, 3 => mixed Params.mismatch23I 2 3 t u x y x' y'
  | 3, 2 => mixed Params.mismatch23I 3 2 t u x y x' y'
  | a, b => mixed Params.mismatchI a b t u x y x' y'

/-- Stack, bulge or internal loop with outer pair `(i, j)` and inner pair `(k, l)`. -/
def interiorE (f : Nat → Base) (i j k l : Nat) : Int :=
  interiorT (k - (i + 1)) (j - (l + 1)) (ptype (f i) (f j)) (ptype (f l) (f k)) (f (i + 1)) (f (j - 1)) (f (l + 1)) (f (k - 1))

/-- A helix in a multiloop: `t` is its type read from outside, `x` and `y` are the neighbours on the 5' and 3' side.
With `d2 = false` the neighbours are ignored. -/
def stemE (d2 : Bool) (t : Nat) (x y : Base) : Int :=
  Params.mlIntern + terminal t + if d2 then mismatch Params.mismatchM t x y else 0

/-- A helix in the exterior loop of a word of length `n`. -/
def extE (d2 : Bool) (n : Nat) (f : Nat → Base) (i j : Nat) : Int :=
  let t := ptype (f i) (f j)
  terminal t +
    if d2 then
      if 0 < i then
        if j + 1 < n then mismatch Params.mismatchExt t (f (i - 1)) (f (j + 1))
        else table1 Params.dangle5 t (letter (f (i - 1)))
      else if j + 1 < n then table1 Params.dangle3 t (letter (f (j + 1))) else 0
    else 0

/-- The Full Turner 2004 model on the word `w`. -/
def loopsOf (d2 : Bool) (w : List Base) : Loops where
  pair i j := decide (i + 4 ≤ j) && legalGU (site w i) (site w j)
  hairpin := hairpinE (site w)
  interior := interiorE (site w)
  mlClose i j := Params.mlClosing + stemE d2 (ptype (site w j) (site w i)) (site w (j - 1)) (site w (i + 1))
  mlBranch i j := stemE d2 (ptype (site w i) (site w j)) (site w (i - 1)) (site w (j + 1))
  mlUnp := Params.mlUnpaired
  ext := extE d2 w.length (site w)

/-- Full Turner 2004 with dangles `-d2` (RNAfold default). -/
abbrev full (w : List Base) : Loops := loopsOf true w

/-- Full Turner 2004 with dangles `-d0`. -/
abbrev full0 (w : List Base) : Loops := loopsOf false w

/-- `S` is a secondary structure of `w`: same length, Watson-Crick and wobble pairs only, at least three sites in
every hairpin loop.  (The dangle convention plays no role.) -/
abbrev Compat (w : List Base) (S : SS) : Prop := (full w).Compat w.length S

/-- Free energy of `S` on `w` in dcal/mol at 37 °C. -/
abbrev energy (w : List Base) (S : SS) : Int := (full w).energy S

/-- `T` is the unique minimum-free-energy structure of `w`; every other structure costs at least `gap ≥ 1` more. -/
abbrev UniqueMFE (w : List Base) (T : SS) (gap : Int) : Prop := (full w).Unique w.length T gap

/-- `T` is the unique minimum-free-energy structure of some word. -/
def Designable (T : SS) : Prop := ∃ w gap, UniqueMFE w T gap

end FullTurner
