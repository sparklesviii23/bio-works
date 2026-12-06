import HairpinMinimum.StarWitnesses
import HairpinMinimum.P1Obstruction
import HairpinMinimum.P2Obstruction
namespace RNA.Hairpin.Locality
namespace P1
def full : Forest := (.pair (.pair (.dot .nil) (.pair (.dot .nil) (.pair (.dot .nil) (.pair (.dot (.dot .nil)) (.dot .nil))))) (.dot (.dot .nil)))
theorem refutation : ¬ full.Designable 1 ∧ ∀ g ∈ full.stars false, g.Designable 1 := by
  constructor
  · rintro ⟨T,ht,w,hw⟩
    have eq : Forest.geometry target = (full.endpoints 0).toFinset := by decide
    have same := Forest.geometry_injective (ht.trans eq.symm)
    subst T
    have hm : full.mask = fun _ => false := by decide
    rw [hm] at hw
    exact no_design w (unblocked hw)
  · have contains : ∀ g ∈ full.stars false, g = Star0.shape ∨ g = Star1.shape := by decide
    intro g hg
    rcases contains g hg with rfl | rfl
    · exact Star0.designs
    · exact Star1.designs
#print axioms refutation
end P1
namespace P2
def full : Forest := (.dot (.pair (.dot .nil) (.dot (.pair (.dot .nil) (.pair (.dot (.dot (.pair (.dot .nil) (.dot (.pair (.dot .nil) .nil))))) .nil)))))
theorem refutation : ¬ full.Designable 1 ∧ ∀ g ∈ full.stars true, g.Designable 1 := by
  constructor
  · rintro ⟨T,ht,w,hw⟩
    have eq : Forest.geometry target = (full.endpoints 0).toFinset := by decide
    have same := Forest.geometry_injective (ht.trans eq.symm)
    subst T
    have hm : full.mask = fun _ => false := by decide
    rw [hm] at hw
    exact no_design w (unblocked hw)
  · have contains : ∀ g ∈ full.stars true, g = Star2.shape ∨ g = Star3.shape ∨ g = Star4.shape := by decide
    intro g hg
    rcases contains g hg with rfl | rfl | rfl
    · exact Star2.designs
    · exact Star3.designs
    · exact Star4.designs
#print axioms refutation
end P2
end RNA.Hairpin.Locality
