/-
Integer Turner 2004 nearest-neighbour energies (unit: dcal/mol = 0.01 kcal/mol).
Parameter provenance and scope: ../MODEL.md.
Author: Pomirleanu Vlad-Andrei
-/
namespace Turner

/-! ## Words and secondary structures -/

inductive Base where
  | A | C | G | U
  deriving DecidableEq, Repr

/-- Secondary structures, in the dot-bracket grammar `S → ε | . S | ( S ) S`.
Every balanced dot-bracket string is `render S` for exactly one `S`
(`parse_render`, `render_injective`). -/
inductive SS where
  | nil
  | dot (r : SS)
  | arc (x r : SS)
  deriving DecidableEq, Repr

namespace SS

/-- Number of sites. -/
def size : SS → Nat
  | nil => 0
  | dot r => r.size + 1
  | arc x r => x.size + r.size + 2

/-- Number of base pairs. -/
def pairs : SS → Nat
  | nil => 0
  | dot r => r.pairs
  | arc x r => x.pairs + r.pairs + 1

/-- Dot-bracket rendering. -/
def render : SS → List Char
  | nil => []
  | dot r => '.' :: r.render
  | arc x r => '(' :: (x.render ++ ')' :: r.render)

/-- Concatenation of structures on consecutive intervals. -/
def append : SS → SS → SS
  | nil, t => t
  | dot r, t => dot (r.append t)
  | arc x r, t => arc x (r.append t)

/-- The outermost pairs, each given by its 5' site and the structure inside it;
the first site of the structure is `i`.  The pair `(k, y)` joins the sites `k` and
`k + y.size + 1`. -/
def tops : Nat → SS → List (Nat × SS)
  | _, nil => []
  | i, dot r => tops (i + 1) r
  | i, arc x r => (i, x) :: tops (i + x.size + 2) r

end SS

/-! ## Loop-based energy models -/

/-- A nearest-neighbour model: legal pairs, the least number `theta` of sites between two
paired sites, and one energy function for each loop type.  Pairs are passed 5' letter first. -/
structure Model where
  legal : Base → Base → Bool
  theta : Nat
  /-- number of unpaired sites, closing pair -/
  hairpin : Nat → Base → Base → Int
  /-- unpaired sites on the 5' side and on the 3' side, outer pair, inner pair;
  covers stacks `(0,0)`, bulges and internal loops -/
  interior : Nat → Nat → Base → Base → Base → Base → Int
  /-- closing pair of a multiloop -/
  mlClose : Base → Base → Int
  /-- inner branch of a multiloop -/
  mlBranch : Base → Base → Int
  /-- unpaired site in a multiloop -/
  mlUnp : Int
  /-- outermost pair in the exterior loop -/
  ext : Base → Base → Int

namespace Model
variable (M : Model) (f : Nat → Base)

/-- Branches and unpaired sites of a multiloop with content `x` starting at site `i`. -/
def mlLoop : Nat → SS → Int
  | _, .nil => 0
  | i, .dot r => M.mlUnp + mlLoop (i + 1) r
  | i, .arc x r => M.mlBranch (f i) (f (i + x.size + 1)) + mlLoop (i + x.size + 2) r

/-- The exterior loop. -/
def extLoop : Nat → SS → Int
  | _, .nil => 0
  | i, .dot r => extLoop (i + 1) r
  | i, .arc x r => M.ext (f i) (f (i + x.size + 1)) + extLoop (i + x.size + 2) r

/-- Energy of the loop closed by the pair at site `i` with content `x`:
no inner pair is a hairpin, one is a stack, bulge or internal loop, more is a multiloop. -/
def loop (i : Nat) (x : SS) : Int :=
  let j := i + x.size + 1
  match x.tops (i + 1) with
  | [] => M.hairpin x.size (f i) (f j)
  | [(k, y)] => M.interior (k - (i + 1)) (j - (k + y.size + 2)) (f i) (f j) (f k) (f (k + y.size + 1))
  | _ :: _ :: _ => M.mlClose (f i) (f j) + M.mlLoop f (i + 1) x

/-- Sum of the energies of all loops closed by pairs. -/
def loops : Nat → SS → Int
  | _, .nil => 0
  | i, .dot r => loops (i + 1) r
  | i, .arc x r => M.loop f i x + loops (i + 1) x + loops (i + x.size + 2) r

/-- Every pair is legal and encloses at least `theta` sites. -/
def ok : Nat → SS → Bool
  | _, .nil => true
  | i, .dot r => ok (i + 1) r
  | i, .arc x r =>
      M.legal (f i) (f (i + x.size + 1)) && decide (M.theta ≤ x.size) && ok (i + 1) x && ok (i + x.size + 2) r

end Model

/-- The letter at site `i` (sites start at 0). -/
def site (w : List Base) (i : Nat) : Base := w.getD i .A

/-- `S` is a secondary structure for the word `w` in the model `M`. -/
def Model.Compat (M : Model) (w : List Base) (S : SS) : Prop :=
  S.size = w.length ∧ M.ok (site w) 0 S = true

instance (M : Model) (w : List Base) (S : SS) : Decidable (M.Compat w S) :=
  inferInstanceAs (Decidable (_ ∧ _))

/-- Free energy of `S` on `w`: exterior loop plus all loops closed by pairs. -/
def Model.energy (M : Model) (w : List Base) (S : SS) : Int :=
  M.extLoop (site w) 0 S + M.loops (site w) 0 S

/-- `T` is compatible with `w`, and every other compatible structure costs at least `gap ≥ 1` more. -/
def Model.Unique (M : Model) (w : List Base) (T : SS) (gap : Int) : Prop :=
  1 ≤ gap ∧ M.Compat w T ∧ ∀ S, M.Compat w S → S ≠ T → M.energy w T + gap ≤ M.energy w S

/-- Some word has `T` as its unique optimum. -/
def Model.Designable (M : Model) (T : SS) : Prop := ∃ w gap, M.Unique w T gap

/-! ## The Turner 2004 parameters -/

/-- Watson-Crick and wobble pairs. -/
def legalGU : Base → Base → Bool
  | .A, .U | .U, .A | .C, .G | .G, .C | .G, .U | .U, .G => true
  | _, _ => false

/-- Watson-Crick pairs. -/
def legalWC : Base → Base → Bool
  | .A, .U | .U, .A | .C, .G | .G, .C => true
  | _, _ => false

/-- AU, UA, GU and UG pairs. -/
def weak : Base → Base → Bool
  | .C, .G | .G, .C => false
  | _, _ => true

/-- Stacking energy of 5'-x u-3' / 3'-y v-5' (outer pair `xy`, inner pair `uv`). -/
def stack : Base → Base → Base → Base → Int
  | .A, .U, .A, .U => -93  | .A, .U, .U, .A => -110 | .A, .U, .C, .G => -224
  | .A, .U, .G, .C => -208 | .A, .U, .G, .U => -55  | .A, .U, .U, .G => -136
  | .U, .A, .A, .U => -133 | .U, .A, .U, .A => -93  | .U, .A, .C, .G => -235
  | .U, .A, .G, .C => -211 | .U, .A, .G, .U => -100 | .U, .A, .U, .G => -127
  | .C, .G, .A, .U => -211 | .C, .G, .U, .A => -208 | .C, .G, .C, .G => -326
  | .C, .G, .G, .C => -236 | .C, .G, .G, .U => -141 | .C, .G, .U, .G => -211
  | .G, .C, .A, .U => -235 | .G, .C, .U, .A => -224 | .G, .C, .C, .G => -342
  | .G, .C, .G, .C => -326 | .G, .C, .G, .U => -153 | .G, .C, .U, .G => -251
  | .G, .U, .A, .U => -127 | .G, .U, .U, .A => -136 | .G, .U, .C, .G => -251
  | .G, .U, .G, .C => -211 | .G, .U, .G, .U => -50  | .G, .U, .U, .G => 129
  | .U, .G, .A, .U => -100 | .U, .G, .U, .A => -55  | .U, .G, .C, .G => -153
  | .U, .G, .G, .C => -141 | .U, .G, .G, .U => 30   | .U, .G, .U, .G => -50
  | _, _, _, _ => 0

/-- Hairpin initiation for 3..30 unpaired sites (entries 0..2 are never used: `theta = 3`). -/
def hairpinTable : List Int :=
  [0, 0, 0, 540, 560, 570, 540, 600, 550, 640, 650, 660, 670, 680, 690, 690,
   700, 710, 710, 720, 720, 730, 730, 740, 740, 750, 750, 750, 760, 760, 770]

/-- Bulge initiation for 1..30 unpaired sites. -/
def bulgeTable : List Int :=
  [0, 381, 280, 320, 360, 400, 440, 460, 470, 480, 490, 500, 510, 520, 530, 540,
   540, 550, 550, 560, 570, 570, 580, 580, 580, 590, 590, 600, 600, 600, 610]

/-- Internal loop initiation for 2..30 unpaired sites. -/
def internalTable : List Int :=
  [0, 0, 100, 100, 110, 200, 200, 210, 230, 240, 250, 260, 270, 280, 290, 290,
   300, 310, 310, 320, 330, 330, 340, 340, 350, 350, 350, 360, 360, 370, 370]

/-- Exact logarithmic extension beyond 30 sites: `⌊75 · log₂ (l / 30)⌋`. -/
def logExt (l : Nat) : Int := Int.ofNat (Nat.log2 (l ^ 75 / 30 ^ 75))

/-- Table lookup up to 30, logarithmic extension above. -/
def initiation (t : List Int) (last : Int) (l : Nat) : Int :=
  if l ≤ 30 then t.getD l 0 else last + logExt l

def hairpinInit (l : Nat) : Int := initiation hairpinTable 770 l
def bulgeInit (l : Nat) : Int := initiation bulgeTable 610 l
def internalInit (l : Nat) : Int := initiation internalTable 370 l

/-- Terminal AU/GU penalty, per helix end. -/
def terminal (x y : Base) : Int := if weak x y then 45 else 0

/-- AU/GU closure of an internal loop; it replaces the terminal penalty there. -/
def internalClosure (x y : Base) : Int := if weak x y then 70 else 0

/-- Stacks, bulges and internal loops.  A bulge of one site keeps the stack across it. -/
def interiorEnergy (a b : Nat) (x y u v : Base) : Int :=
  match a, b with
  | 0, 0 => stack x y u v
  | 0, b' + 1 => if b' = 0 then 381 + stack x y u v else bulgeInit (b' + 1) + terminal x y + terminal u v
  | a' + 1, 0 => if a' = 0 then 381 + stack x y u v else bulgeInit (a' + 1) + terminal x y + terminal u v
  | a' + 1, b' + 1 =>
      internalInit (a' + b' + 2) + 60 * Int.ofNat ((a' - b') + (b' - a')) + internalClosure x y + internalClosure u v

/-- The integer Turner 2004 model. -/
def turner2004 : Model where
  legal := legalGU
  theta := 3
  hairpin l x y := hairpinInit l + terminal x y
  interior := interiorEnergy
  mlClose x y := 925 + (-63) + terminal x y
  mlBranch x y := (-63) + terminal x y
  mlUnp := 0
  ext := terminal

/-- Free energy in the integer Turner 2004 model, in dcal/mol. -/
abbrev energy (w : List Base) (S : SS) : Int := turner2004.energy w S

/-- `T` is the unique minimum-free-energy structure of `w`, with energy gap at least `gap ≥ 1`. -/
abbrev UniqueMFE (w : List Base) (T : SS) (gap : Int) : Prop := turner2004.Unique w T gap

/-- `T` is the unique minimum-free-energy structure of some word. -/
abbrev TurnerDesignable (T : SS) : Prop := turner2004.Designable T

/-! ## Combinatorial models: one unit per pair -/

/-- Base-pair counting with the given legal pairs and minimum hairpin size. -/
def counting (legal : Base → Base → Bool) (theta : Nat) : Model where
  legal := legal
  theta := theta
  hairpin _ _ _ := -1
  interior _ _ _ _ _ _ := -1
  mlClose _ _ := -1
  mlBranch _ _ := 0
  mlUnp := 0
  ext _ _ := 0

/-- Strict Watson-Crick base-pair maximization. -/
abbrev wcModel (theta : Nat) : Model := counting legalWC theta

/-- Base-pair maximization with wobble pairs. -/
abbrev wobbleModel (theta : Nat) : Model := counting legalGU theta

/-! ## Reading words and structures from strings -/

/-- Parser for dot-bracket strings.  The stack holds the structures still open on the left,
reading from right to left. -/
def parseAux : List Char → Option (SS × List SS)
  | [] => some (.nil, [])
  | c :: cs =>
    match parseAux cs with
    | none => none
    | some (s, st) =>
      if c = '.' then some (.dot s, st)
      else if c = ')' then some (.nil, s :: st)
      else if c = '(' then
        match st with
        | [] => none
        | r :: st' => some (.arc s r, st')
      else none

/-- Parse a dot-bracket string. -/
def parse (s : List Char) : Option SS :=
  match parseAux s with
  | some (S, []) => some S
  | _ => none

theorem parseAux_render_append (S : SS) : ∀ (cs : List Char) (R : SS) (st : List SS),
    parseAux cs = some (R, st) → parseAux (S.render ++ cs) = some (S.append R, st) := by
  induction S with
  | nil => intro cs R st h; simpa [SS.render, SS.append] using h
  | dot r ih =>
    intro cs R st h
    simp [SS.render, SS.append, parseAux, ih cs R st h]
  | arc x r ihx ihr =>
    intro cs R st h
    have h1 := ihr cs R st h
    have h2 : parseAux (')' :: (r.render ++ cs)) = some (.nil, r.append R :: st) := by
      simp [parseAux, h1]
    have h3 := ihx _ _ _ h2
    have hx : x.append .nil = x := by
      clear h3 ihx
      induction x with
      | nil => rfl
      | dot r ih => simp [SS.append, ih]
      | arc a b _ ihb => simp [SS.append, ihb]
    simp [SS.render, SS.append, parseAux, h3, hx]

theorem SS.append_nil (S : SS) : S.append .nil = S := by
  induction S with
  | nil => rfl
  | dot r ih => simp [SS.append, ih]
  | arc a b _ ihb => simp [SS.append, ihb]

/-- Parsing recovers the structure from its dot-bracket string. -/
theorem parse_render (S : SS) : parse S.render = some S := by
  have h := parseAux_render_append S [] .nil [] rfl
  rw [List.append_nil, SS.append_nil] at h
  simp [parse, h]

/-- Distinct structures have distinct dot-bracket strings. -/
theorem render_injective {S S' : SS} (h : S.render = S'.render) : S = S' := by
  have := parse_render S
  rw [h, parse_render S'] at this
  exact (Option.some.inj this).symm

/-- Text of the structures still open on the left. -/
private def glue : List SS → List Char
  | [] => []
  | r :: st => ')' :: (r.render ++ glue st)

/-- Every string that parses is the rendering of its parse: balanced strings and structures
are in bijection. -/
theorem render_parse {s : List Char} {S : SS} (h : parse s = some S) : S.render = s := by
  have key : ∀ (s : List Char) (S : SS) (st : List SS),
      parseAux s = some (S, st) → S.render ++ glue st = s := by
    intro s
    induction s with
    | nil =>
      intro S st h
      simp only [parseAux, Option.some.injEq, Prod.mk.injEq] at h
      obtain ⟨rfl, rfl⟩ := h
      rfl
    | cons c cs ih =>
      intro S st h
      simp only [parseAux] at h
      split at h
      · exact absurd h (by simp)
      · rename_i R st0 hR
        have e := ih R st0 hR
        split at h
        · rename_i hc
          simp only [Option.some.injEq, Prod.mk.injEq] at h
          obtain ⟨rfl, rfl⟩ := h
          simp [SS.render, hc, e]
        · split at h
          · rename_i hc
            simp only [Option.some.injEq, Prod.mk.injEq] at h
            obtain ⟨rfl, rfl⟩ := h
            simp [SS.render, glue, hc, e]
          · split at h
            · rename_i hc
              split at h
              · exact absurd h (by simp)
              · rename_i r st'
                simp only [Option.some.injEq, Prod.mk.injEq] at h
                obtain ⟨rfl, rfl⟩ := h
                simp only [glue] at e
                simp [SS.render, hc, e]
            · exact absurd h (by simp)
  unfold parse at h
  split at h
  · rename_i S0 h0
    have e := key _ _ _ h0
    simp only [Option.some.injEq] at h
    subst h
    simpa [glue] using e
  · exact absurd h (by simp)

/-- `rna! "GGGAAACCC"` is the list of bases. -/
macro "rna!" s:str : term => do
  let cs ← s.getString.toList.mapM fun c => match c with
    | 'A' => `(Base.A) | 'C' => `(Base.C) | 'G' => `(Base.G) | 'U' => `(Base.U)
    | _ => Lean.Macro.throwErrorAt s "letters A, C, G, U expected"
  `([$(cs.toArray),*])

/-- `ss! "(((...)))"` is the structure with this dot-bracket string. -/
macro "ss!" s:str : term => do
  let rec go : SS → Lean.MacroM Lean.Term
    | .nil => `(SS.nil)
    | .dot r => do `(SS.dot $(← go r))
    | .arc x r => do `(SS.arc $(← go x) $(← go r))
  match parse s.getString.toList with
  | some S => go S
  | none => Lean.Macro.throwErrorAt s "unbalanced dot-bracket string"

end Turner
