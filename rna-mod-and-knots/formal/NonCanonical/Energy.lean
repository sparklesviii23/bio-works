/-
Canonical-only versus non-canonical-aware loop models, in exact integers (dcal/mol), 37 °C.

* `typed w` = `FullTurner.full w`: Full Turner 2004 with dangles -d2.  Its sequence-dependent hairpin and internal-loop parameters
  (the tables int11, int21, int22, the terminal mismatches with the bonuses for G·A, U·U and G·G first mismatches, the special
  hairpin loops) are the measured contributions of non-canonical pairs inside loops.
* `floppy w`: the same model with sequence-blind loops: no special hairpin loops, the hairpin mismatch of an unknown pair of
  letters (`hpNN`, rna_turner2004.par, mismatch_hairpin, entry N N), and every internal loop, also 1 x 1, 1 x 2 and 2 x 2, by the
  generic rule initiation + asymmetry + closure, the closure being the internal-loop mismatch of unknown letters (`ilNN`: 0 for
  CG and GC, 0.7 kcal/mol for the other pairs).  Stacks, bulges, multiloops and the exterior loop are unchanged.

Typed modules (Leontis–Westhof): a first mismatch G·A or A·G is a sheared pair (trans Hoogsteen/sugar edge), U·U, A·A and G·G are
cis Watson–Crick/Watson–Crick pairs (`ncPair`).  `tandemGA` is the 2 x 2 loop with both strands 5'-G A-3'; `kinkTurn` is an
internal loop whose inner pair is preceded on both strands by 5'-G A-3' (the tandem sheared G·A, A·G at the start of the
non-canonical stem) and whose long side has at least three more sites (the bulge).  No energy beyond Turner 2004 is attached to
a module: no primary nearest-neighbour parameters exist for kink-turns or loop E as such (../../PARAMETERS.md, section C).
Author: Pomirleanu Vlad-Andrei
-/
import FullTurner.Boltzmann
namespace NonCanonical
open Turner (Base SS site legalGU)
open FullTurner (Loops ptype initiation terminal interiorE hairpinE stemE extE mismatch)

/-! ## The canonical-only model -/

/-- rna_turner2004.par, mismatch_hairpin, entry [N][N], pair types CG GC GU UG AU UA. -/
def hpNN : List Int := [-80, -50, 20, 0, -10, 0]

/-- rna_turner2004.par, mismatch_internal (also _1n and _23), entry [N][N]. -/
def ilNN : List Int := [0, 0, 70, 70, 70, 70]

/-- Sequence-blind hairpin loop closed by `(i, j)`. -/
def hairpinF (f : Nat → Base) (i j : Nat) : Int :=
  initiation FullTurner.Params.hairpin (j - (i + 1)) +
    if j = i + 4 then terminal (ptype (f i) (f j)) else hpNN.getD (ptype (f i) (f j)) 0

/-- Stacks and bulges as in Turner 2004; every internal loop sequence-blind. -/
def interiorF (f : Nat → Base) (i j k l : Nat) : Int :=
  let a := k - (i + 1)
  let b := j - (l + 1)
  if a = 0 ∨ b = 0 then interiorE f i j k l
  else initiation FullTurner.Params.internal (a + b) + min FullTurner.Params.ninioMax (Int.ofNat ((a - b) + (b - a)) * FullTurner.Params.ninio) +
    ilNN.getD (ptype (f i) (f j)) 0 + ilNN.getD (ptype (f l) (f k)) 0

/-- The canonical-only model of a word. -/
def floppy (w : List Base) : Loops where
  pair := (FullTurner.full w).pair
  hairpin := hairpinF (site w)
  interior := interiorF (site w)
  mlClose := (FullTurner.full w).mlClose
  mlBranch := (FullTurner.full w).mlBranch
  mlUnp := (FullTurner.full w).mlUnp
  ext := (FullTurner.full w).ext

/-- The non-canonical-aware model: Full Turner 2004. -/
abbrev typed (w : List Base) : Loops := FullTurner.full w

abbrev FUnique (w : List Base) (T : SS) (gap : Int) : Prop := (floppy w).Unique w.length T gap
abbrev TUnique (w : List Base) (T : SS) (gap : Int) : Prop := (typed w).Unique w.length T gap
noncomputable abbrev FP (T : SS) (w : List Base) : ℝ := (floppy w).prob w.length T
noncomputable abbrev TP (T : SS) (w : List Base) : ℝ := (typed w).prob w.length T

/-! ## Typed non-canonical modules -/

/-- Leontis–Westhof families of the non-canonical pairs recognised in loops. -/
inductive LW where
  | shearedGA | UU | AA | GG
  deriving DecidableEq, Repr

def ncPair : Base → Base → Option LW
  | .G, .A | .A, .G => some .shearedGA
  | .U, .U => some .UU
  | .A, .A => some .AA
  | .G, .G => some .GG
  | _, _ => none

/-- The internal loop `(i, j)`–`(k, l)` is a tandem sheared G·A: a 2 x 2 loop with both strands 5'-G A-3'. -/
def tandemGA (w : List Base) (i j k l : Nat) : Bool :=
  decide (k = i + 3) && decide (j = l + 3) && site w (i + 1) == .G && site w (i + 2) == .A && site w (j - 2) == .G && site w (j - 1) == .A

/-- The internal loop `(i, j)`–`(k, l)` is kink-turn-like: 5'-G A-3' before the inner pair on both strands, and a bulge of at least
three more sites on one side. -/
def kinkTurn (w : List Base) (i j k l : Nat) : Bool :=
  let a := k - (i + 1)
  let b := j - (l + 1)
  decide (2 ≤ a) && decide (2 ≤ b) && (decide (b + 3 ≤ a) || decide (a + 3 ≤ b)) &&
    site w (k - 2) == .G && site w (k - 1) == .A && site w (l + 1) == .G && site w (l + 2) == .A

/-- The first mismatches of the internal loop are the typed non-canonical pairs `o` (outer) and `n` (inner). -/
def loopPairs (w : List Base) (i j k l : Nat) : Option LW × Option LW :=
  (ncPair (site w (i + 1)) (site w (j - 1)), ncPair (site w (k - 1)) (site w (l + 1)))

end NonCanonical
