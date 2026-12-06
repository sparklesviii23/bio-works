import WobbleModels.G1TipEmbedding
import WobbleModels.ShortRun
namespace SixPair.UniformY
open RNA ShortLiteral

abbrev Excluded {n : Nat} (T : SecondaryStructure n) :=
  (¬ ∃ w, WeightedGap.Designs w T) ∧ (¬ ∃ w, SixPair.Designs w T)

private theorem uncast {n m : Nat} (eq : n=m) (S : SecondaryStructure n) :
    Excluded (eq ▸ S : SecondaryStructure m) → Excluded S := by subst m; exact id

/-- k extra layers above terminal length 16; the shape parameter starts at length two. -/
theorem upper_of_literal (closed : ShortRun.NoDesign) (k : Nat) :
    Excluded (UniformY.shape (14+k)).structureOf := by
  induction k with
  | zero =>
    exact uncast ShortLiteral.width_eq ShortLiteral.shape.structureOf closed
  | succ k ih =>
    exact ⟨fun design => ih.1 (weighted_step _ design),
      fun design => ih.2 (unweighted_step _ design)⟩

def upperCertificate : IO (PLift (∀ k : Nat, Excluded (UniformY.shape (14+k)).structureOf)) := do
  let base ← ShortRun.certificate
  return ⟨upper_of_literal base.down⟩

#print axioms upper_of_literal
#print axioms upperCertificate
end SixPair.UniformY
