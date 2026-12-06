import HairpinMinimum.WindowInduction
import HairpinMinimum.WindowBase
import HairpinMinimum.WindowTop
import HairpinMinimum.WindowMid
import HairpinMinimum.WindowBot
namespace RNA.Hairpin.Locality.Forest.BandControl
open Windows

private theorem base {w} (h : WindowFull (family 1) w) : False := by
  have maskEq : (family 1).mask = Base.mask :=
    List.ofFn_injective (n := Base.n) rfl
  have targetEq : (family 1).target = Base.target := by
    apply geometry_injective
    rw [target_geometry]
    decide
  unfold WindowFull at h
  rw [maskEq,targetEq] at h
  exact Base.constraint _ h

private theorem top_rule {w} (h : WindowFull (windowTopSlot.fill (blocks 1)) w) : w 2 = w 14 := by
  let f := windowTopSlot.fill (blocks 1)
  have maskEq : f.mask = Top.mask :=
    List.ofFn_injective (n := Top.n) rfl
  have targetEq : f.target = Top.target := by apply geometry_injective; rw [target_geometry]; decide
  change MarkedUnique 1 f.mask _ f.target at h
  rw [maskEq,targetEq] at h
  exact Top.constraint _ h

private theorem mid_rule {w} (h : WindowFull ((windowNest 3).fill (blocks 1)) w) :
    w 1 = w 20 → w 6 = w 18 := by
  let f := (windowNest 3).fill (blocks 1)
  have maskEq : f.mask = Mid.mask :=
    List.ofFn_injective (n := Mid.n) rfl
  have targetEq : f.target = Mid.target := by apply geometry_injective; rw [target_geometry]; decide
  change MarkedUnique 1 f.mask _ f.target at h
  rw [maskEq,targetEq] at h
  exact Mid.constraint _ h

private theorem bot_rule {w} (h : WindowFull (chain 2) w) : w 1 ≠ w 23 := by
  have maskEq : (chain 2).mask = Bot.mask :=
    List.ofFn_injective (n := Bot.n) rfl
  have targetEq : (chain 2).target = Bot.target := by apply geometry_injective; rw [target_geometry]; decide
  unfold WindowFull at h
  rw [maskEq,targetEq] at h
  exact Bot.constraint _ h

theorem bad_family (k : Nat) (pos : 0 < k) : Bad 1 (family k) :=
  bad_of_window_constraints base top_rule mid_rule bot_rule k pos

theorem no_basis_of_one_sided
    (top : ∀ k, 0 < k → (topChain k).Designable 1)
    (bot : ∀ k, 0 < k → (chain k).Designable 1) :
    (∀ d, ∃ f, Core 1 f ∧ d < depth f) ∧ ¬ ∃ F, Basis 1 F :=
  no_basis_of_chains bad_family top bot

#print axioms bad_family
#print axioms no_basis_of_one_sided
end RNA.Hairpin.Locality.Forest.BandControl
