/-
The energy of structures with complex pseudoknots (unit: dcal/mol = 0.01 kcal/mol), 37 °C.

* Noncrossing loops: Full Turner 2004 with dangles -d2 (`FullTurner.full`).  A loop closed by a pair whose content contains a
  pseudoknot at its top level is a multiloop.
* A pseudoknot in the exterior loop costs `β₁` (`kExt = 960`); in a multiloop `β₁ᵐ` plus the multiloop penalty of the two pairs
  that border the multiloop (`kML = 1500 + 2·(−90) = 1320`).  Its core is
      β₂ · (number of stems) + stems + gaps,
  a stem of `m` pairs costs its `m − 1` stacks and the AU/GU terminal penalties at both ends, and a gap costs `β₃` per unpaired
  site and `β₂ + terminal penalty + Turner 2004 energy` per helix.  Dirks & Pierce (2003): `β₁ = 9.6`, `β₁ᵐ = 15.0`,
  `β₂ = β₃ = 0.1` kcal/mol.  Pseudoknot helices get no dangling ends.  Provenance: ../../PARAMETERS.md, section B.

Everything is stated for an arbitrary record of loop energies with a terminal penalty (`KM`), so the soundness proofs hold
for every such model; `kfull w` is the model of the word `w`.
Author: Pomirleanu Vlad-Andrei
-/
import ComplexKnots.Structures
import FullTurner.Local
namespace ComplexKnots
open Turner (Base SS site legalGU)
open FullTurner (Loops Ctx)

def beta₁ : Int := 960
def beta₁m : Int := 1500
def beta₂ : Int := 10
def beta₃ : Int := 10

/-- A loop model with the parameters of pseudoknots. -/
structure KM extends Loops where
  /-- AU/GU penalty of a helix end at the pair `(i, j)` -/
  term : Nat → Nat → Int
  /-- a pseudoknot in the exterior loop -/
  kExt : Int
  /-- a pseudoknot in a multiloop -/
  kML : Int

namespace KM
variable (K : KM)

/-! ## Stems, gaps, cores -/

def stemOK : Nat → Nat → Nat → Bool
  | 0, _, _ => true
  | m + 1, i, j => K.pair i j && stemOK m (i + 1) (j - 1)

/-- A stem of `m` pairs contains the stems of fewer pairs from the same outer pair. -/
theorem stemOK_le : ∀ (m' m i j : Nat), m' ≤ m → K.stemOK m i j = true → K.stemOK m' i j = true
  | 0, _, _, _, _, _ => rfl
  | _ + 1, 0, _, _, h, _ => absurd h (by omega)
  | m' + 1, m + 1, i, j, h, hs => by
    simp only [stemOK, Bool.and_eq_true] at hs ⊢
    exact ⟨hs.1, stemOK_le m' m (i + 1) (j - 1) (by omega) hs.2⟩

theorem stemOK_false {a b i j : Nat} (hab : a ≤ b) (h : K.stemOK a i j = false) : K.stemOK b i j = false := by
  cases hb : K.stemOK b i j
  · rfl
  · rw [K.stemOK_le a b i j hab hb] at h; exact h

def stackE : Nat → Nat → Nat → Int
  | 0, _, _ => 0
  | 1, _, _ => 0
  | m + 2, i, j => K.interior i j (i + 1) (j - 1) + stackE (m + 1) (i + 1) (j - 1)

/-- A stem of `m` pairs from the pair `(i, j)` inwards: stacks and the penalties at both ends. -/
def stemE (m i j : Nat) : Int := K.stackE m i j + K.term i j + K.term (i + (m - 1)) (j - (m - 1))

/-- Unpaired sites and helices inside a pseudoknot. -/
def gapCtx : Ctx := ⟨beta₃, fun i j => beta₂ + K.term i j⟩

/-- Energy of the gap content `g` with first site `x`. -/
def gapE (x : Nat) (g : SS) : Int := K.forestE K.gapCtx x g

/-- Core energy of the pseudoknot `k` with first site `i`. -/
def coreE (i : Nat) (k : Knot) : Int :=
  beta₂ * k.nstems + ((k.stems i).map fun s => K.stemE s.2.2 s.1 s.2.1).sum + ((k.gaps i).map fun g => K.gapE g.1 g.2).sum

/-- All stems exist with legal pairs and all gap contents are secondary structures. -/
def knotOK (i : Nat) (k : Knot) : Bool :=
  k.proper && (k.stems i).all (fun s => K.stemOK s.2.2 s.1 s.2.1) && (k.gaps i).all (fun g => K.ok g.1 g.2)

/-! ## Structures -/

/-- Contributions of the elements of a multiloop. -/
def mlLoopK : Nat → KS → Int
  | _, .nil => 0
  | i, .dot r => K.mlUnp + mlLoopK (i + 1) r
  | i, .arc x r => K.mlBranch i (i + x.size + 1) + mlLoopK (i + x.size + 2) r
  | i, .knot k r => K.kML + mlLoopK (i + k.size) r

/-- Contributions of the elements of the exterior loop. -/
def extLoopK : Nat → KS → Int
  | _, .nil => 0
  | i, .dot r => extLoopK (i + 1) r
  | i, .arc x r => K.ext i (i + x.size + 1) + extLoopK (i + x.size + 2) r
  | i, .knot k r => K.kExt + extLoopK (i + k.size) r

/-- Energy of the loop closed by the pair at site `i` with content `x`. -/
def loopK (i : Nat) (x : KS) : Int :=
  if x.hasKnot then K.mlClose i (i + x.size + 1) + K.mlLoopK (i + 1) x else
  match x.tops (i + 1) with
  | [] => K.hairpin i (i + x.size + 1)
  | [(k, y)] => K.interior i (i + x.size + 1) k (k + y.size + 1)
  | _ :: _ :: _ => K.mlClose i (i + x.size + 1) + K.mlLoopK (i + 1) x

/-- All loops closed by pairs, and all pseudoknot cores. -/
def loopsK : Nat → KS → Int
  | _, .nil => 0
  | i, .dot r => loopsK (i + 1) r
  | i, .arc x r => K.loopK i x + loopsK (i + 1) x + loopsK (i + x.size + 2) r
  | i, .knot k r => K.coreE i k + loopsK (i + k.size) r

def okK : Nat → KS → Bool
  | _, .nil => true
  | i, .dot r => okK (i + 1) r
  | i, .arc x r => K.pair i (i + x.size + 1) && okK (i + 1) x && okK (i + x.size + 2) r
  | i, .knot k r => K.knotOK i k && okK (i + k.size) r

def energyK (S : KS) : Int := K.extLoopK 0 S + K.loopsK 0 S

def CompatK (n : Nat) (S : KS) : Prop := S.size = n ∧ K.okK 0 S = true

instance (n : Nat) (S : KS) : Decidable (K.CompatK n S) := inferInstanceAs (Decidable (_ ∧ _))

def UniqueK (n : Nat) (T : KS) (gap : Int) : Prop :=
  1 ≤ gap ∧ K.CompatK n T ∧ ∀ S, K.CompatK n S → S ≠ T → K.energyK T + gap ≤ K.energyK S

/-! ## Energy as a sum over the elements of a loop -/

/-- Costs of the elements of a loop: unpaired sites, helices, pseudoknots. -/
structure KCtx where
  u : Int
  br : Nat → Nat → Int
  kn : Int

def mlK : KCtx := ⟨K.mlUnp, K.mlBranch, K.kML⟩
def extK : KCtx := ⟨0, K.ext, K.kExt⟩

/-- Energy of a helix with first site `i` and content `x`, including everything inside. -/
def arcEK (i : Nat) (x : KS) : Int := K.loopK i x + K.loopsK (i + 1) x

def forestK (c : KCtx) : Nat → KS → Int
  | _, .nil => 0
  | i, .dot r => c.u + forestK c (i + 1) r
  | i, .arc x r => c.br i (i + x.size + 1) + K.arcEK i x + forestK c (i + x.size + 2) r
  | i, .knot k r => c.kn + K.coreE i k + forestK c (i + k.size) r

theorem ml_splitK (S : KS) : ∀ i, K.mlLoopK i S + K.loopsK i S = K.forestK K.mlK i S := by
  induction S with
  | nil => intro i; simp [mlLoopK, loopsK, forestK]
  | dot r ih => intro i; have := ih (i + 1); simp only [mlLoopK, loopsK, forestK, mlK] at *; omega
  | arc x r _ ihr =>
    intro i; have := ihr (i + x.size + 2)
    simp only [mlLoopK, loopsK, forestK, mlK, arcEK] at *; omega
  | knot k r ih =>
    intro i; have := ih (i + k.size)
    simp only [mlLoopK, loopsK, forestK, mlK] at *; omega

theorem ext_splitK (S : KS) : ∀ i, K.extLoopK i S + K.loopsK i S = K.forestK K.extK i S := by
  induction S with
  | nil => intro i; simp [extLoopK, loopsK, forestK]
  | dot r ih => intro i; have := ih (i + 1); simp only [extLoopK, loopsK, forestK, extK] at *; omega
  | arc x r _ ihr =>
    intro i; have := ihr (i + x.size + 2)
    simp only [extLoopK, loopsK, forestK, extK, arcEK] at *; omega
  | knot k r ih =>
    intro i; have := ih (i + k.size)
    simp only [extLoopK, loopsK, forestK, extK] at *; omega

theorem energy_forestK (S : KS) : K.energyK S = K.forestK K.extK 0 S := K.ext_splitK S 0

end KM

/-! ## The model of a word -/

/-- Full Turner 2004 (-d2) with the pseudoknot energies of Dirks and Pierce. -/
def kfull (w : List Base) : KM where
  toLoops := FullTurner.full w
  term i j := FullTurner.terminal (FullTurner.ptype (site w i) (site w j))
  kExt := beta₁
  kML := beta₁m + 2 * FullTurner.Params.mlIntern

abbrev KCompat (w : List Base) (S : KS) : Prop := (kfull w).CompatK w.length S
abbrev kenergy (w : List Base) (S : KS) : Int := (kfull w).energyK S
abbrev KUniqueMFE (w : List Base) (T : KS) (gap : Int) : Prop := (kfull w).UniqueK w.length T gap
def KDesignable (T : KS) : Prop := ∃ w gap, KUniqueMFE w T gap

end ComplexKnots
