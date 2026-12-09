/-
The integer H-type pseudoknot model (unit: dcal/mol = 0.01 kcal/mol): Full Turner 2004 with dangles -d2 for all noncrossing parts, and the pseudoknot energy of
Dirks and Pierce (2003) for H-type pseudoknots.  Provenance and scope: ../PK_MODEL.md.

A structure (`PS`) is a sequence of elements of the exterior loop: unpaired sites, helices with an arbitrary noncrossing content, and H-type pseudoknots

    S₁ (a pairs)   L₁   S₂ (b pairs)   L₂   S₁'   L₃   S₂'

with perfect stems and unpaired loops `L₁, L₂, L₃` of any length.  In particular every secondary structure is a structure (`PS.ofSS`), with the same energy
(`energy_ofSS`).  The energy of a pseudoknot is

    β₁ + 2 β₂ + β₃ (|L₁| + |L₂| + |L₃|) + stacks of both stems + terminal AU/GU penalties at the four ends of the stems,   β₁ = 960, β₂ = β₃ = 10.
Author: Pomirleanu Vlad-Andrei
-/
import FullTurner.Local
import FullTurner.Refute
namespace Pseudoknots
open Turner (Base SS site legalGU dots stem size_dots)
open FullTurner

/-! ## Structures -/

/-- The shape of an H-type pseudoknot: lengths of the two stems and of the three loops. -/
structure Knot where
  a : Nat
  l₁ : Nat
  b : Nat
  l₂ : Nat
  l₃ : Nat
  deriving DecidableEq, Repr

namespace Knot
/-- Number of sites from the first to the last paired site. -/
def size (k : Knot) : Nat := 2 * k.a + 2 * k.b + k.l₁ + k.l₂ + k.l₃
/-- First site of the second stem; `i` is the first site of the pseudoknot. -/
def s (k : Knot) (i : Nat) : Nat := i + k.a + k.l₁
/-- Partner of the first site. -/
def e (k : Knot) (i : Nat) : Nat := i + k.a + k.l₁ + k.b + k.l₂ + k.a - 1
/-- Last site, the partner of `s`. -/
def j (k : Knot) (i : Nat) : Nat := i + k.size - 1
end Knot

/-- Structures: noncrossing helices and H-type pseudoknots in the exterior loop. -/
inductive PS where
  | nil
  | dot (r : PS)
  | arc (x : SS) (r : PS)
  | knot (k : Knot) (r : PS)
  deriving DecidableEq, Repr

namespace PS
/-- Number of sites. -/
def size : PS → Nat
  | nil => 0
  | dot r => r.size + 1
  | arc x r => x.size + r.size + 2
  | knot k r => k.size + r.size

/-- Secondary structures are structures without pseudoknots. -/
def ofSS : SS → PS
  | .nil => nil
  | .dot r => dot (ofSS r)
  | .arc x r => arc x (ofSS r)

/-- Concatenation. -/
def append : PS → PS → PS
  | nil, t => t
  | dot r, t => dot (r.append t)
  | arc x r, t => arc x (r.append t)
  | knot k r, t => knot k (r.append t)

@[simp] theorem size_ofSS (S : SS) : (ofSS S).size = S.size := by
  induction S with
  | nil => rfl
  | dot r ih => simp [ofSS, size, SS.size, ih]
  | arc x r _ ih => simp [ofSS, size, SS.size, ih]

@[simp] theorem size_append (S T : PS) : (S.append T).size = S.size + T.size := by
  induction S with
  | nil => simp [append, size]
  | dot r ih => simp only [append, size, ih]; omega
  | arc x r ih => simp only [append, size, ih]; omega
  | knot k r ih => simp only [append, size, ih]; omega

theorem ofSS_injective {S T : SS} (h : ofSS S = ofSS T) : S = T := by
  induction S generalizing T with
  | nil => cases T <;> simp [ofSS] at h ⊢
  | dot r ih => cases T <;> simp [ofSS] at h ⊢; exact ih h
  | arc x r _ ih => cases T <;> simp [ofSS] at h ⊢; exact ⟨h.1, ih h.2⟩
end PS

/-- The pairs `(i, j), (i+1, j-1), …` of a perfect stem with `m` pairs. -/
def stemArcs : Nat → Nat → Nat → List (Nat × Nat)
  | 0, _, _ => []
  | m + 1, i, j => (i, j) :: stemArcs m (i + 1) (j - 1)

/-- All pairs of a structure whose first site is `i`. -/
def PS.arcs : Nat → PS → List (Nat × Nat)
  | _, .nil => []
  | i, .dot r => r.arcs (i + 1)
  | i, .arc x r => (i, i + x.size + 1) :: (x.arcs (i + 1) ++ r.arcs (i + x.size + 2))
  | i, .knot k r => stemArcs k.a i (k.e i) ++ (stemArcs k.b (k.s i) (k.j i) ++ r.arcs (i + k.size))

/-! ## Loop models with H-type pseudoknots -/

/-- A loop model of a word, with the parameters of pseudoknots. -/
structure KLoops extends Loops where
  /-- penalty for the end of a helix at the pair `(i, j)` -/
  term : Nat → Nat → Int
  /-- constant part of a pseudoknot -/
  knotInit : Int
  /-- unpaired site in a pseudoknot -/
  knotUnp : Int

namespace KLoops
variable (K : KLoops)

/-- All pairs of a stem are allowed. -/
def stemOK : Nat → Nat → Nat → Bool
  | 0, _, _ => true
  | m + 1, i, j => K.pair i j && stemOK m (i + 1) (j - 1)

/-- Sum of the stacks of a stem with `m` pairs. -/
def stackE : Nat → Nat → Nat → Int
  | 0, _, _ => 0
  | 1, _, _ => 0
  | m + 2, i, j => K.interior i j (i + 1) (j - 1) + stackE (m + 1) (i + 1) (j - 1)

/-- A stem of a pseudoknot: stacks and the penalties at both ends. -/
def stemE (m i j : Nat) : Int := K.stackE m i j + K.term i j + K.term (i + (m - 1)) (j - (m - 1))

/-- Energy of the pseudoknot `k` with first site `i`. -/
def knotE (i : Nat) (k : Knot) : Int :=
  K.knotInit + K.knotUnp * Int.ofNat (k.l₁ + k.l₂ + k.l₃) + K.stemE k.a i (k.e i) + K.stemE k.b (k.s i) (k.j i)

/-- Both stems exist, and all their pairs are allowed. -/
def knotOK (i : Nat) (k : Knot) : Bool := Nat.ble 1 k.a && Nat.ble 1 k.b && K.stemOK k.a i (k.e i) && K.stemOK k.b (k.s i) (k.j i)

/-- Free energy of a structure whose first site is `i`. -/
def forestPK : Nat → PS → Int
  | _, .nil => 0
  | i, .dot r => forestPK (i + 1) r
  | i, .arc x r => K.ext i (i + x.size + 1) + K.arcE i x + forestPK (i + x.size + 2) r
  | i, .knot k r => K.knotE i k + forestPK (i + k.size) r

/-- All pairs are allowed. -/
def okPK : Nat → PS → Bool
  | _, .nil => true
  | i, .dot r => okPK (i + 1) r
  | i, .arc x r => K.pair i (i + x.size + 1) && K.ok (i + 1) x && okPK (i + x.size + 2) r
  | i, .knot k r => K.knotOK i k && okPK (i + k.size) r

def energyPK (S : PS) : Int := K.forestPK 0 S

/-- `S` is a structure of the word of length `n`. -/
def CompatPK (n : Nat) (S : PS) : Prop := S.size = n ∧ K.okPK 0 S = true

instance (n : Nat) (S : PS) : Decidable (K.CompatPK n S) := inferInstanceAs (Decidable (_ ∧ _))

/-- `T` is a structure on `n` sites, and every other one, noncrossing or with H-type pseudoknots, costs at least `gap ≥ 1` more. -/
def UniquePK (n : Nat) (T : PS) (gap : Int) : Prop :=
  1 ≤ gap ∧ K.CompatPK n T ∧ ∀ S, K.CompatPK n S → S ≠ T → K.energyPK T + gap ≤ K.energyPK S

/-! ## Secondary structures -/

theorem forest_ofSS (S : SS) (h : K.extCtx.u = 0) : ∀ i, K.forestPK i (.ofSS S) = K.forestE K.extCtx i S := by
  induction S with
  | nil => intro i; rfl
  | dot r ih => intro i; simp only [PS.ofSS, forestPK, Loops.forestE, ih, h, Int.zero_add]
  | arc x r _ ih => intro i; simp only [PS.ofSS, forestPK, Loops.forestE, ih]; rfl

/-- A secondary structure has the same energy in both models. -/
theorem energy_ofSS (S : SS) : K.energyPK (.ofSS S) = K.energy S := by
  rw [energyPK, forest_ofSS K S rfl, ← Loops.energy_forest]

theorem ok_ofSS (S : SS) : ∀ i, K.okPK i (.ofSS S) = K.ok i S := by
  induction S with
  | nil => intro i; rfl
  | dot r ih => intro i; exact ih (i + 1)
  | arc x r _ ih => intro i; simp only [PS.ofSS, okPK, Loops.ok, ih]

theorem compat_ofSS {n : Nat} {S : SS} : K.CompatPK n (.ofSS S) ↔ K.Compat n S := by
  simp [CompatPK, Loops.Compat, ok_ofSS]

/-! ## Concatenation -/

theorem forest_append (S T : PS) : ∀ i, K.forestPK i (S.append T) = K.forestPK i S + K.forestPK (i + S.size) T := by
  induction S with
  | nil => intro i; simp [PS.append, forestPK, PS.size]
  | dot r ih => intro i; simp only [PS.append, forestPK, ih, PS.size]; rw [show i + 1 + r.size = i + (r.size + 1) by omega]
  | arc x r ih =>
    intro i; simp only [PS.append, forestPK, ih, PS.size]
    rw [show i + x.size + 2 + r.size = i + (x.size + r.size + 2) by omega]; omega
  | knot k r ih =>
    intro i; simp only [PS.append, forestPK, ih, PS.size]
    rw [show i + k.size + r.size = i + (k.size + r.size) by omega]; omega

theorem ok_appendPK (S T : PS) : ∀ i, K.okPK i (S.append T) = (K.okPK i S && K.okPK (i + S.size) T) := by
  induction S with
  | nil => intro i; simp [PS.append, okPK, PS.size]
  | dot r ih => intro i; simp only [PS.append, okPK, ih, PS.size]; rw [show i + 1 + r.size = i + (r.size + 1) by omega]
  | arc x r ih =>
    intro i; simp only [PS.append, okPK, ih, PS.size, Bool.and_assoc]
    rw [show i + x.size + 2 + r.size = i + (x.size + r.size + 2) by omega]
  | knot k r ih =>
    intro i; simp only [PS.append, okPK, ih, PS.size, Bool.and_assoc]
    rw [show i + k.size + r.size = i + (k.size + r.size) by omega]

variable {K}

/-- The pairs of a stem, one by one. -/
theorem stemOK_iff {m i j : Nat} : K.stemOK m i j = true ↔ ∀ t, t < m → K.pair (i + t) (j - t) = true := by
  induction m generalizing i j with
  | zero => simp [stemOK]
  | succ m ih =>
    simp only [stemOK, Bool.and_eq_true, ih]
    constructor
    · rintro ⟨h0, h⟩ t ht
      cases t with
      | zero => simpa using h0
      | succ t => have := h t (by omega); rwa [show i + 1 + t = i + (t + 1) by omega, show j - 1 - t = j - (t + 1) by omega] at this
    · intro h
      refine ⟨by simpa using h 0 (by omega), fun t ht => ?_⟩
      have := h (t + 1) (by omega); rwa [show i + 1 + t = i + (t + 1) by omega, show j - 1 - t = j - (t + 1) by omega]

end KLoops

/-! ## The Dirks-Pierce parameters on top of Full Turner 2004 -/

/-- Penalty for a pseudoknot in the exterior loop, 9.6 kcal/mol. -/
def beta₁ : Int := 960
/-- Penalty for each pair that borders the interior of a pseudoknot, 0.1 kcal/mol; an H-type pseudoknot has two of them. -/
def beta₂ : Int := 10
/-- Penalty for each unpaired site in a pseudoknot, 0.1 kcal/mol. -/
def beta₃ : Int := 10

/-- The H-type pseudoknot model on the word `w`. -/
def pkFull (w : List Base) : KLoops where
  toLoops := full w
  term i j := terminal (ptype (site w i) (site w j))
  knotInit := beta₁ + 2 * beta₂
  knotUnp := beta₃

/-- `S` is a structure of `w`, noncrossing or with H-type pseudoknots: Watson-Crick and wobble pairs, at distance at least 4. -/
abbrev PKCompat (w : List Base) (S : PS) : Prop := (pkFull w).CompatPK w.length S

/-- Free energy of `S` on `w` in dcal/mol at 37 °C. -/
abbrev pkEnergy (w : List Base) (S : PS) : Int := (pkFull w).energyPK S

/-- `T` is the unique minimum-free-energy structure of `w` among all noncrossing structures and all structures with H-type pseudoknots. -/
abbrev PKUniqueMFE (w : List Base) (T : PS) (gap : Int) : Prop := (pkFull w).UniquePK w.length T gap

/-- `T` is the unique minimum-free-energy structure of some word. -/
def PKDesignable (T : PS) : Prop := ∃ w gap, PKUniqueMFE w T gap

/-- Noncrossing structures keep their Turner 2004 energy. -/
theorem pkEnergy_ofSS (w : List Base) (S : SS) : pkEnergy w (.ofSS S) = energy w S := (pkFull w).energy_ofSS S

theorem pkCompat_ofSS {w : List Base} {S : SS} : PKCompat w (.ofSS S) ↔ Compat w S := (pkFull w).compat_ofSS

/-- A noncrossing target that is designable against pseudoknots is designable in the Full Turner 2004 model. -/
theorem designable_of_pk {T : SS} (h : PKDesignable (.ofSS T)) : Designable T := by
  obtain ⟨w, g, h1, h2, h3⟩ := h
  refine ⟨w, g, h1, pkCompat_ofSS.1 h2, fun S hS hne => ?_⟩
  have := h3 (.ofSS S) (pkCompat_ofSS.2 hS) fun e => hne (PS.ofSS_injective e)
  change pkEnergy w _ + g ≤ pkEnergy w _ at this
  rwa [pkEnergy_ofSS, pkEnergy_ofSS] at this

theorem pair_pk {w : List Base} {i j : Nat} : (pkFull w).pair i j = true ↔ i + 4 ≤ j ∧ legalGU (site w i) (site w j) = true := by
  change (full w).pair i j = true ↔ _; simp [loopsOf]

/-- The two stems of a pseudoknot cross: the structure is not a secondary structure. -/
theorem knot_crosses {w : List Base} {i : Nat} {k : Knot} (h : (pkFull w).knotOK i k = true) :
    (i, k.e i) ∈ stemArcs k.a i (k.e i) ∧ (k.s i, k.j i) ∈ stemArcs k.b (k.s i) (k.j i) ∧ i < k.s i ∧ k.s i < k.e i ∧ k.e i < k.j i := by
  simp only [KLoops.knotOK, Bool.and_eq_true] at h
  have ha := Nat.le_of_ble_eq_true h.1.1.1
  have hb := Nat.le_of_ble_eq_true h.1.1.2
  obtain ⟨a, ha'⟩ : ∃ a, k.a = a + 1 := ⟨k.a - 1, by omega⟩
  obtain ⟨b, hb'⟩ : ∃ b, k.b = b + 1 := ⟨k.b - 1, by omega⟩
  refine ⟨by rw [ha']; exact List.mem_cons_self .., by rw [hb']; exact List.mem_cons_self .., ?_, ?_, ?_⟩ <;> simp only [Knot.s, Knot.e, Knot.j, Knot.size] <;> omega

/-! ## Reading structures from strings -/

/-- Split a string such as `"..(((.[[[.))).]]]."` into elements.  Round brackets outside a pseudoknot are read as secondary structure. -/
def parsePK : Nat → List Char → Option PS
  | 0, _ => none
  | _ + 1, [] => some .nil
  | f + 1, '.' :: cs => (parsePK f cs).map .dot
  | f + 1, '(' :: cs =>
    let all := '(' :: cs
    -- a pseudoknot: `(ᵃ .. [ᵇ .. )ᵃ .. ]ᵇ`
    let a := (all.takeWhile (· == '(')).length
    let r₁ := all.drop a
    let l₁ := (r₁.takeWhile (· == '.')).length
    let r₂ := r₁.drop l₁
    let b := (r₂.takeWhile (· == '[')).length
    let r₃ := r₂.drop b
    let l₂ := (r₃.takeWhile (· == '.')).length
    let r₄ := r₃.drop l₂
    let r₅ := r₄.drop a
    let l₃ := (r₅.takeWhile (· == '.')).length
    let r₆ := r₅.drop l₃
    if 0 < b && (r₄.take a == List.replicate a ')') && (r₆.take b == List.replicate b ']') then (parsePK f (r₆.drop b)).map (.knot ⟨a, l₁, b, l₂, l₃⟩)
    else
      let rec close : Nat → Nat → List Char → Option Nat
        | _, _, [] => none
        | d, n, c :: cs => if c == '(' then close (d + 1) (n + 1) cs else if c == ')' then (if d = 1 then some n else close (d - 1) (n + 1) cs)
          else if c == '.' then close d (n + 1) cs else none
      match close 1 0 cs with
      | none => none
      | some m => match Turner.parse (cs.take m), parsePK f (cs.drop (m + 1)) with
        | some x, some r => some (.arc x r)
        | _, _ => none
  | _ + 1, _ => none

/-- `pk! "((.[[[.)).]]]"` is the structure with this string; the second stem of a pseudoknot has square brackets. -/
macro "pk!" s:str : term => do
  let rec ss : SS → Lean.MacroM Lean.Term
    | .nil => `(SS.nil)
    | .dot r => do `(SS.dot $(← ss r))
    | .arc x r => do `(SS.arc $(← ss x) $(← ss r))
  let num (n : Nat) : Lean.TSyntax `num := Lean.Syntax.mkNatLit n
  let rec go : PS → Lean.MacroM Lean.Term
    | .nil => `(PS.nil)
    | .dot r => do `(PS.dot $(← go r))
    | .arc x r => do `(PS.arc $(← ss x) $(← go r))
    | .knot k r => do `(PS.knot ⟨$(num k.a), $(num k.l₁), $(num k.b), $(num k.l₂), $(num k.l₃)⟩ $(← go r))
  match parsePK (s.getString.length + 1) s.getString.toList with
  | some S => go S
  | none => Lean.Macro.throwErrorAt s "not a structure with H-type pseudoknots"

example : pk! ".((.[[[..))...]]].((...))" = .dot (.knot ⟨2, 1, 3, 2, 3⟩ (.dot (.arc (.arc (dots 3) .nil) .nil))) := by decide

end Pseudoknots
