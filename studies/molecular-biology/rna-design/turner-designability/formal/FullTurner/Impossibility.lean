/-
Targets without any design in the Full Turner 2004 model (dangles -d2).

* `bulge_family_undesignable`: for every `b ≥ 3` and every `x`, the target `((.^b(x)))` has no design; on the 3' side `b ≥ 2` is enough.
  The undesignable 17-nt targets of phase 1 are the case `b = 4`.
* `frustrated13_spec`: two targets with only 13 sites that some word makes strictly better than everything obtained from them by deleting
  pairs, and that still have no design.  In the core model the smallest such targets have 21 sites.
* `frustrated22_still`, `frustrated21_still`: the frustrated targets of phase 1 stay undesignable.
Author: Pomirleanu Vlad-Andrei
-/
import FullTurner.TreesSmall
import FullTurner.TreesLarge
import FullTurner.TreesHexaloop
import FullTurner.Local
import Turner.Impossibility
namespace FullTurner
open Turner (Base SS dots stem bulged17 bulged17m frustrated21 frustrated21m frustrated22 frustrated22m)
set_option maxRecDepth 100000

/-! ## Frustrated targets -/

/-- On the word `w` the structure `T` is strictly better than every structure obtained from it by deleting pairs. -/
def BeatsParts (w : List Base) (T : SS) : Prop := Compat w T ∧ ∀ S ∈ T.subs, S ≠ T → energy w T < energy w S

instance (w : List Base) (T : SS) : Decidable (BeatsParts w T) := inferInstanceAs (Decidable (_ ∧ _))

/-- No deletion of pairs explains the failure, and yet there is no design. -/
def Frustrated (T : SS) : Prop := (∃ w, BeatsParts w T) ∧ ¬ Designable T

/-- 13 sites: two pairs, a `1 x 2` internal loop, and a tetraloop closed by a single pair. -/
def frustrated13 : SS := ss! "((.(....)..))"

theorem frustrated13_undesignable : ¬ Designable frustrated13 := Trees.frustrated13

/-- 13 sites: two single pairs, a `1 x 1` internal loop, and a hexaloop. -/
def frustrated13hex : SS := ss! ".(.(......).)"

theorem frustrated13hex_undesignable : ¬ Designable frustrated13hex := Trees.frustrated13hex

/-- **Frustrated targets with 13 sites.**  The witnesses use the special tetraloop `C(CUCG)G` and the special hexaloop `A(CAGUGU)U`. -/
theorem frustrated13_spec : Frustrated frustrated13 ∧ Frustrated frustrated13hex :=
  ⟨⟨⟨rna! "GCACCUCGGGAGC", by decide +kernel⟩, frustrated13_undesignable⟩,
   ⟨⟨rna! "ACGACAGUGUUGG", by decide +kernel⟩, frustrated13hex_undesignable⟩⟩

/-! ## The targets of phase 1 -/

/-- The bulge targets with 17 sites stay undesignable. -/
theorem bulged17_still : ¬ Designable bulged17 ∧ ¬ Designable bulged17m :=
  ⟨blunt_bulge_undesignable (stem 2 (dots 3)) 4 (by omega), blunt_bulge_undesignable_mirror (stem 2 (dots 3)) 4 (by omega)⟩

/-- A negative energy is reachable, so the sign of the energy is not the obstruction. -/
theorem bulged17_negative : Compat (rna! "GCAAAAGCCAAAGGCGC") bulged17 ∧ energy (rna! "GCAAAAGCCAAAGGCGC") bulged17 < 0 := by decide +kernel

/-- The frustrated targets with 22 sites stay undesignable: neither the tables for small internal loops nor terminal mismatches
rescue them. -/
theorem frustrated22_still : ¬ Designable frustrated22 ∧ ¬ Designable frustrated22m :=
  ⟨Trees.frustrated22, Trees.frustrated22m⟩

theorem frustrated21_still : ¬ Designable frustrated21 ∧ ¬ Designable frustrated21m :=
  ⟨Trees.frustrated21, Trees.frustrated21m⟩

/-! ## Two infinite families -/

/-- **Bulges at a blunt end, all sizes.**  Two pairs that close the word, a bulge of `b` sites, and an arbitrary structure `(x)`
behind it: undesignable for `b ≥ 3` on the 5' side and for `b ≥ 2` on the 3' side. -/
theorem bulge_family_undesignable (x : SS) (b : Nat) :
    (3 ≤ b → ¬ Designable (stem 2 ((dots b).append (.arc x .nil)))) ∧ (2 ≤ b → ¬ Designable (stem 2 (.arc x (dots b)))) :=
  ⟨blunt_bulge_undesignable x b, blunt_bulge_undesignable_mirror x b⟩

end FullTurner
