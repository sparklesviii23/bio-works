/-
Targets without any unique-MFE design in the integer Turner 2004 model.

* `bulged17_undesignable`: 17 nt, all stems of length at least two, negative energy reachable.
* `frustrated22`, `frustrated22m`: 22 nt, all stems of length at least two, and *frustrated*: some word
  makes the target strictly better than everything obtained from it by deleting pairs, and still every
  word has a rival that is at least as good.
* `frustrated21`, `frustrated21m`: the same at 21 nt, with one isolated pair.
Author: Pomirleanu Vlad-Andrei
-/
import Turner.Certs
import Turner.Obstruction
namespace Turner
set_option maxRecDepth 100000

/-- All structures obtained from `S` by deleting pairs (including `S` itself). -/
def SS.subs : SS → List SS
  | .nil => [.nil]
  | .dot r => r.subs.map .dot
  | .arc x r => x.subs.flatMap fun x' => r.subs.flatMap fun r' => [.arc x' r', .dot (x'.append (.dot r'))]

/-- On the word `w` the structure `T` is strictly better than every structure obtained from it by
deleting pairs; in particular its energy is negative. -/
def BeatsParts (w : List Base) (T : SS) : Prop :=
  turner2004.Compat w T ∧ ∀ S ∈ T.subs, S ≠ T → energy w T < energy w S

instance (w : List Base) (T : SS) : Decidable (BeatsParts w T) := inferInstanceAs (Decidable (_ ∧ _))

/-- No single deletion explains the failure, and yet there is no design. -/
def Frustrated (T : SS) : Prop := (∃ w, BeatsParts w T) ∧ ¬ TurnerDesignable T

/-! ## 17 nt: a stem of two pairs behind a bulge of four -/

def bulged17 : SS := ss! "((....(((...)))))"
def bulged17m : SS := ss! "(((((...)))....))"

theorem bulged17_undesignable : ¬ TurnerDesignable bulged17 :=
  bulge_undesignable .nil .nil (stem 2 (dots 3)) 4 (by omega)

theorem bulged17m_undesignable : ¬ TurnerDesignable bulged17m :=
  bulge_undesignable_mirror .nil .nil (stem 2 (dots 3)) 4 (by omega)

/-- Negative energies are reachable, so the obstruction is not the sign of the energy. -/
theorem bulged17_negative : turner2004.Compat (rna! "GCAAAAGCCAAAGGCGC") bulged17 ∧
    energy (rna! "GCAAAAGCCAAAGGCGC") bulged17 = -110 := by decide +kernel

/-! ## 22 nt -/

def frustrated22 : SS := ss! "((..((.((.....))..))))"
def frustrated22m : SS := ss! "((((..((.....)).))..))"

theorem frustrated22_undesignable : ¬ TurnerDesignable frustrated22 :=
  undesignable_of_check (free := false) (Ss := Certs.frustrated22_rivals) (t := Certs.frustrated22_tree)
    standard_turner (by simp) (by decide +kernel)

theorem frustrated22m_undesignable : ¬ TurnerDesignable frustrated22m :=
  undesignable_of_check (free := false) (Ss := Certs.frustrated22m_rivals) (t := Certs.frustrated22m_tree)
    standard_turner (by simp) (by decide +kernel)

theorem frustrated22_beatsParts : BeatsParts (rna! "GCAAGCAGCAAAAAGCAAGCGC") frustrated22 := by decide +kernel
theorem frustrated22m_beatsParts : BeatsParts (rna! "GCGCAAGCAAAAAGCAGCAAGC") frustrated22m := by decide +kernel

/-- **Frustrated targets at 22 nt with all stems of length at least two.** -/
theorem frustrated22_spec : Frustrated frustrated22 ∧ Frustrated frustrated22m :=
  ⟨⟨⟨_, frustrated22_beatsParts⟩, frustrated22_undesignable⟩,
   ⟨⟨_, frustrated22m_beatsParts⟩, frustrated22m_undesignable⟩⟩

/-! ## 21 nt -/

def frustrated21 : SS := ss! "(((.....(((...)).))))"
def frustrated21m : SS := ss! "((((.((...))).....)))"

theorem frustrated21_undesignable : ¬ TurnerDesignable frustrated21 :=
  undesignable_of_check (free := false) (Ss := Certs.frustrated21_rivals) (t := Certs.frustrated21_tree)
    standard_turner (by simp) (by decide +kernel)

theorem frustrated21m_undesignable : ¬ TurnerDesignable frustrated21m :=
  undesignable_of_check (free := false) (Ss := Certs.frustrated21m_rivals) (t := Certs.frustrated21m_tree)
    standard_turner (by simp) (by decide +kernel)

/-- **Frustrated targets at 21 nt.** -/
theorem frustrated21_spec : Frustrated frustrated21 ∧ Frustrated frustrated21m :=
  ⟨⟨⟨rna! "GCCAAAAAGCCAAAGGACGGC", by decide +kernel⟩, frustrated21_undesignable⟩,
   ⟨⟨rna! "GCCGACCAAAGGCAAAAAGGC", by decide +kernel⟩, frustrated21m_undesignable⟩⟩

end Turner
