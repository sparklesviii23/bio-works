import HairpinMinimum.WindowChain
import HairpinMinimum.WindowZero
namespace RNA.Hairpin.Locality.Forest.BandControl
open Windows

/-- The window induction starts at one middle level. The zero-level target
is independently obstructed by its own finite rival cover. -/
theorem bad_zero : Bad 1 (family 0) := by
  refine ⟨by unfold valid; decide,by decide,?_⟩
  intro design
  obtain ⟨w,hw⟩ := (design_iff_word _ _).mp design
  have maskEq : (family 0).mask = Zero.mask :=
    List.ofFn_injective (n := Zero.n) rfl
  have targetEq : (family 0).target = Zero.target := by
    apply geometry_injective
    rw [target_geometry]
    decide
  rw [maskEq,targetEq] at hw
  exact Zero.constraint _ hw

theorem bad_all (k : Nat) : Bad 1 (family k) := by
  cases k with
  | zero => exact bad_zero
  | succ k => exact bad_family _ (by omega)

#print axioms bad_all
end RNA.Hairpin.Locality.Forest.BandControl
