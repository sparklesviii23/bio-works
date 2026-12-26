/-
The modified-nucleotide nearest-neighbour model in exact integers (dcal/mol = 0.01 kcal/mol), 37 °C.

The energy of a structure on a word `w` of the extended alphabet is the Full Turner 2004 energy (dangles -d2,
`FullTurner.full`) on the fallback word, plus, for every modification `x` that occurs in `w`, the corrections of the
modified-base soft constraints of ViennaRNA 2.8.0 (src/ViennaRNA/constraints/sc_cb_mod.c): in every context with a
published parameter the parameter replaces the Turner 2004 value of the fallback letters; every other context keeps the
fallback value.  The contexts are

* stacks, and stacks across a bulge of one site (`stackC`);
* AU-like terminal penalties of a helix end (`termC`);
* terminal mismatches with the neighbours of a pair, and dangling ends at the ends of the word (`mmC`);

applied in hairpin loops, internal loops, multiloops and the exterior loop exactly where ViennaRNA applies them, each
group only if the modification has parameters of that kind.  Provenance, scope, and the three deliberate differences
from the ViennaRNA implementation (exact decimal conversion; the pair type of the reference value; the reversed stack key
also for stacks whose two pairs hold the modification): ../../PARAMETERS.md.
Author: Pomirleanu Vlad-Andrei
-/
import Modified.Alphabet
import Modified.Params
import FullTurner.Boltzmann
namespace Modified
open Turner (Base SS)
open FullTurner (Loops ptype letter terminal mismatch table1)
open Turner (allFrom allFrom_spec)

/-! ## Published tables -/

/-- The published parameters of one modification. -/
structure ModTab where
  stack : List (Nat × Int)
  terminal : List (Nat × Int)
  mismatch : List (Nat × Int)
  dangle5 : List (Nat × Int)
  dangle3 : List (Nat × Int)

def tab : MBase → ModTab
  | .P => ⟨Params.stackP, Params.terminalP, Params.mismatchP, Params.dangle5P, Params.dangle3P⟩
  | .M => ⟨Params.stackM, Params.terminalM, Params.mismatchM, Params.dangle5M, Params.dangle3M⟩
  | .S => ⟨Params.stackS, Params.terminalS, Params.mismatchS, Params.dangle5S, Params.dangle3S⟩
  | .I => ⟨Params.stackI, Params.terminalI, Params.mismatchI, Params.dangle5I, Params.dangle3I⟩
  | _ => ⟨[], [], [], [], []⟩

def hasStack (x : MBase) : Bool := !(tab x).stack.isEmpty
def hasTerm (x : MBase) : Bool := !(tab x).terminal.isEmpty
def hasMM (x : MBase) : Bool := !(tab x).mismatch.isEmpty

/-! ## Contexts, letter by letter -/

section Contexts
variable (x : MBase)

/-- A letter as seen by modification `x`: 4 for `x` itself, otherwise the fallback letter (A C G U = 0..3). -/
def viewL (c : MBase) : Nat := if c = x then 4 else letter c.fallback

/-- The letters `ca`, `cb` form a pair of `x` with a published partner of `x`. -/
def ptL (ca cb : MBase) : Bool :=
  (viewL x ca == 4 && (x.partners.map letter).contains (viewL x cb)) ||
  (viewL x cb == 4 && (x.partners.map letter).contains (viewL x ca))

/-- Correction of the terminal penalty of a helix end with the letters `ca`, `cb`. -/
def termL (ca cb : MBase) : Int :=
  if ptL x ca cb then
    match (tab x).terminal.lookup (5 * viewL x ca + viewL x cb) with
    | some v => v - terminal (ptype ca.fallback cb.fallback)
    | none => 0
  else 0

/-- Correction of the mismatch of a pair `(ca, cb)` with the neighbour `cl` on the 5' side of `ca` and `cr` on the 3' side of
`cb` (ViennaRNA `mismatch(fc, a, b)`).  `hl`, `hr`: the neighbours exist (dangling ends at the ends of the word).  The reference
value is the multiloop mismatch of Turner 2004. -/
def mmL (hl hr : Bool) (cl ca cb cr : MBase) : Int :=
  let t := ptype ca.fallback cb.fallback
  if hl then
    if hr then
      match (tab x).mismatch.lookup (((5 * viewL x cb + viewL x cr) * 5 + viewL x ca) * 5 + viewL x cl) with
      | some v => v - mismatch FullTurner.Params.mismatchM t cl.fallback cr.fallback
      | none => 0
    else
      match (tab x).dangle5.lookup ((5 * viewL x cb + viewL x ca) * 5 + viewL x cl) with
      | some v => v - table1 FullTurner.Params.dangle5 t (letter cl.fallback)
      | none => 0
  else if hr then
    match (tab x).dangle3.lookup ((5 * viewL x cb + viewL x ca) * 5 + viewL x cr) with
    | some v => v - table1 FullTurner.Params.dangle3 t (letter cr.fallback)
    | none => 0
  else 0

/-- Correction of the stack of the pairs `(ci, cj)` (outer) and `(ck, cl)` (inner).  The published key is read first in
the orientation of the outer pair, `5'-ci ck-3'/3'-cj cl-5'`, and, when it is not listed, from the other strand,
`5'-cl cj-3'/3'-ck ci-5'` (the same doublet; no table lists both orientations of a non-palindromic key).  This is how
ViennaRNA 2.8.0 finds a stack whose modified base lies only in the inner pair (`sc_cb_mod_parser.c` `parse_stacks` stores
a key under the pair that holds the modified base; `sc_cb_mod.c` `sc_PAIR_IL_stack` reads the inner pair when the outer one
holds none); ../../PARAMETERS.md, section A. -/
def stackL (ci cj ck cl : MBase) : Int :=
  if ptL x ci cj || ptL x cl ck then
    match (tab x).stack.lookup (((5 * viewL x ci + viewL x ck) * 5 + viewL x cj) * 5 + viewL x cl) <|>
        (tab x).stack.lookup (((5 * viewL x cl + viewL x cj) * 5 + viewL x ck) * 5 + viewL x ci) with
    | some v => v - table1 FullTurner.Params.stack (ptype ci.fallback cj.fallback) (ptype cl.fallback ck.fallback)
    | none => 0
  else 0

end Contexts

section Sites
variable (x : MBase) (w : List MBase)

def termC (a b : Nat) : Int := termL x (msite w a) (msite w b)

/-- Mismatch correction of the pair at the sites `(a, b)` in a word of length `n`. -/
def mmC (n a b : Nat) : Int := mmL x (decide (0 < a)) (decide (b + 1 < n)) (msite w (a - 1)) (msite w a) (msite w b) (msite w (b + 1))

def stackC (i j k l : Nat) : Int := stackL x (msite w i) (msite w j) (msite w k) (msite w l)

end Sites

/-- The four modifications. -/
def mods : List MBase := [MBase.P, .M, .S, .I]

section Loops
variable (w : List MBase) (n : Nat)

/-- Correction of a hairpin loop, and of the closing pair of a multiloop, closed by `(i, j)`. -/
def hpC (i j : Nat) : Int :=
  (mods.map fun x => (if hasMM x then mmC x w n j i else 0) + (if hasTerm x then termC x w i j else 0)).sum

/-- Correction of a stack, bulge or internal loop with outer pair `(i, j)` and inner pair `(k, l)`. -/
def ilC (i j k l : Nat) : Int :=
  (mods.map fun x =>
    (if hasStack x && Nat.ble ((k - (i + 1)) + (j - (l + 1))) 1 then stackC x w i j k l else 0) +
    (if hasMM x && Nat.blt (i + 1) k && Nat.blt (l + 1) j then mmC x w n j i + mmC x w n k l else 0) +
    (if hasTerm x && (Nat.blt (i + 2) k || Nat.blt (l + 2) j) then termC x w i j + termC x w l k else 0)).sum

/-- Correction of a helix `(k, l)` in a multiloop or in the exterior loop. -/
def stemC (k l : Nat) : Int :=
  (mods.map fun x => (if hasMM x then mmC x w n k l else 0) + (if hasTerm x then termC x w k l else 0)).sum

end Loops

/-! ## The model -/

/-- The loop energies of a word of the extended alphabet. -/
def modLoops (w : List MBase) : Loops where
  pair := (FullTurner.full (fallbackWord w)).pair
  hairpin i j := (FullTurner.full (fallbackWord w)).hairpin i j + hpC w w.length i j
  interior i j k l := (FullTurner.full (fallbackWord w)).interior i j k l + ilC w w.length i j k l
  mlClose i j := (FullTurner.full (fallbackWord w)).mlClose i j + hpC w w.length i j
  mlBranch i j := (FullTurner.full (fallbackWord w)).mlBranch i j + stemC w w.length i j
  mlUnp := (FullTurner.full (fallbackWord w)).mlUnp
  ext i j := (FullTurner.full (fallbackWord w)).ext i j + stemC w w.length i j

/-- `S` is a secondary structure of `w`. -/
abbrev MCompat (w : List MBase) (S : SS) : Prop := (modLoops w).Compat w.length S

/-- Free energy of `S` on `w`. -/
abbrev menergy (w : List MBase) (S : SS) : Int := (modLoops w).energy S

/-- `T` is the unique minimum-free-energy structure of `w`, with gap at least `gap ≥ 1`. -/
abbrev MUniqueMFE (w : List MBase) (T : SS) (gap : Int) : Prop := (modLoops w).Unique w.length T gap

/-- Equilibrium probability of `T` in the ensemble of all secondary structures of `w` at 37 °C. -/
noncomputable abbrev MP (T : SS) (w : List MBase) : ℝ := (modLoops w).prob w.length T

/-- Some word over the letters `alph` has `T` as its unique minimum-free-energy structure. -/
def MDesignable (alph : List MBase) (T : SS) : Prop := ∃ w gap, (∀ c ∈ w, c ∈ alph) ∧ MUniqueMFE w T gap

/-! ## The model extends Full Turner 2004 -/

/-! ## The model extends Full Turner 2004 -/

/-- No key without the modified base occurs in the tables. -/
theorem lookup_std (x : MBase) : ∀ a b c d : Nat, a < 4 → b < 4 → c < 4 → d < 4 →
    (tab x).stack.lookup (((5 * a + b) * 5 + c) * 5 + d) = none ∧ (tab x).mismatch.lookup (((5 * a + b) * 5 + c) * 5 + d) = none ∧
    (tab x).terminal.lookup (5 * a + b) = none ∧ (tab x).dangle5.lookup ((5 * a + b) * 5 + c) = none ∧
    (tab x).dangle3.lookup ((5 * a + b) * 5 + c) = none := by
  have h : ∀ y : MBase, allFrom (fun a => allFrom (fun b => allFrom (fun c => allFrom (fun d =>
      ((tab y).stack.lookup (((5 * a + b) * 5 + c) * 5 + d)).isNone && ((tab y).mismatch.lookup (((5 * a + b) * 5 + c) * 5 + d)).isNone &&
      ((tab y).terminal.lookup (5 * a + b)).isNone && ((tab y).dangle5.lookup ((5 * a + b) * 5 + c)).isNone &&
      ((tab y).dangle3.lookup ((5 * a + b) * 5 + c)).isNone) 4 0) 4 0) 4 0) 4 0 = true := by
    intro y; cases y <;> decide +kernel
  intro a b c d ha hb hc hd
  have := allFrom_spec (allFrom_spec (allFrom_spec (allFrom_spec (h x) a (by omega) (by omega)) b (by omega) (by omega)) c (by omega) (by omega)) d (by omega) (by omega)
  simp only [Bool.and_eq_true, Option.isNone_iff_eq_none] at this
  exact ⟨this.1.1.1.1, this.1.1.1.2, this.1.1.2, this.1.2, this.2⟩

theorem viewL_std (x : MBase) (hx : x.isMod = true) (b : Base) : viewL x (MBase.ofBase b) < 4 := by
  cases b <;> cases x <;> simp_all [viewL, MBase.ofBase, MBase.isMod, letter, MBase.fallback]

theorem msite_unmodified (w : List Base) (i : Nat) : msite (unmodified w) i = MBase.ofBase (Turner.site w i) := by
  unfold msite unmodified Turner.site
  rw [List.getD_eq_getElem?_getD, List.getD_eq_getElem?_getD, List.getElem?_map]
  cases w[i]? <;> rfl

theorem mods_isMod : ∀ x ∈ mods, x.isMod = true := by decide

theorem ptL_std {x : MBase} (hx : x.isMod = true) (a b : Base) : ptL x (.ofBase a) (.ofBase b) = false := by
  have h1 := viewL_std x hx a; have h2 := viewL_std x hx b
  have e1 : (viewL x (.ofBase a) == 4) = false := by simp; omega
  have e2 : (viewL x (.ofBase b) == 4) = false := by simp; omega
  simp only [ptL, e1, e2, Bool.false_and, Bool.or_false]

theorem termL_std {x : MBase} (hx : x.isMod = true) (a b : Base) : termL x (.ofBase a) (.ofBase b) = 0 := by
  simp [termL, ptL_std hx]

theorem stackL_std {x : MBase} (hx : x.isMod = true) (a b c d : Base) : stackL x (.ofBase a) (.ofBase b) (.ofBase c) (.ofBase d) = 0 := by
  have h1 := viewL_std x hx a; have h2 := viewL_std x hx b; have h3 := viewL_std x hx c; have h4 := viewL_std x hx d
  simp only [stackL]
  split
  · rw [(lookup_std x _ _ _ _ h1 h3 h2 h4).1, (lookup_std x _ _ _ _ h4 h2 h3 h1).1]; rfl
  · rfl

theorem mmL_std {x : MBase} (hx : x.isMod = true) (hl hr : Bool) (a b c d : Base) : mmL x hl hr (.ofBase a) (.ofBase b) (.ofBase c) (.ofBase d) = 0 := by
  have h1 := viewL_std x hx a; have h2 := viewL_std x hx b; have h3 := viewL_std x hx c; have h4 := viewL_std x hx d
  simp only [mmL]
  cases hl <;> cases hr <;> simp only [Bool.false_eq_true, ite_false, ite_true]
  · rw [(lookup_std x _ _ _ 0 h3 h2 h4 (by omega)).2.2.2.2]
  · rw [(lookup_std x _ _ _ 0 h3 h2 h1 (by omega)).2.2.2.1]
  · rw [(lookup_std x _ _ _ _ h3 h4 h2 h1).2.1]

/-- **Conservativity.**  On words without modified nucleotides the model is exactly Full Turner 2004 (-d2). -/
theorem modLoops_unmodified (w : List Base) : modLoops (unmodified w) = FullTurner.full w := by
  have z : ∀ x ∈ mods, ∀ (n i j k l : Nat), termC x (unmodified w) i j = 0 ∧ stackC x (unmodified w) i j k l = 0 ∧ mmC x (unmodified w) n i j = 0 := by
    intro x hx n i j k l
    have h := mods_isMod x hx
    simp only [termC, stackC, mmC, msite_unmodified]
    exact ⟨termL_std h _ _, stackL_std h _ _ _ _, mmL_std h _ _ _ _ _ _⟩
  have hz : ∀ (f : MBase → Int), (∀ x ∈ mods, f x = 0) → (mods.map f).sum = 0 := by
    intro f hf; simp only [mods, List.map_cons, List.map_nil, List.sum_cons, List.sum_nil]
    rw [hf .P (by decide), hf .M (by decide), hf .S (by decide), hf .I (by decide)]; rfl
  unfold modLoops
  rw [fallbackWord_unmodified, length_unmodified]
  have e1 : ∀ i j, hpC (unmodified w) w.length i j = 0 := fun i j =>
    hz _ fun x hx => by rw [(z x hx w.length j i 0 0).2.2, (z x hx w.length i j 0 0).1]; simp
  have e2 : ∀ i j k l, ilC (unmodified w) w.length i j k l = 0 := fun i j k l =>
    hz _ fun x hx => by
      rw [(z x hx w.length i j k l).2.1, (z x hx w.length j i 0 0).2.2, (z x hx w.length k l 0 0).2.2,
        (z x hx w.length i j 0 0).1, (z x hx w.length l k 0 0).1]; simp
  have e3 : ∀ i j, stemC (unmodified w) w.length i j = 0 := fun i j =>
    hz _ fun x hx => by rw [(z x hx w.length i j 0 0).2.2, (z x hx w.length i j 0 0).1]; simp
  simp only [e1, e2, e3, Int.add_zero]

theorem menergy_unmodified (w : List Base) (S : SS) : menergy (unmodified w) S = FullTurner.energy w S := by
  simp [menergy, modLoops_unmodified, FullTurner.energy]

theorem mcompat_unmodified (w : List Base) (S : SS) : MCompat (unmodified w) S ↔ FullTurner.Compat w S := by
  simp [MCompat, modLoops_unmodified, length_unmodified, FullTurner.Compat]

theorem munique_unmodified (w : List Base) (T : SS) (gap : Int) : MUniqueMFE (unmodified w) T gap ↔ FullTurner.UniqueMFE w T gap := by
  simp [MUniqueMFE, modLoops_unmodified, length_unmodified, FullTurner.UniqueMFE]

end Modified
