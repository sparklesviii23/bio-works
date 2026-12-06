import IsolatedPairs.ChainEligibility
import IsolatedPairs.ChartDesigns
open RNA ChainFamily ChainEligibility ChainAntichain
namespace ChainObstructions

/-- No bounded set of fixed cyclic gap patterns characterizes designability
even when the targets are required to be motif-free and to contain an
isolated pair. -/
theorem no_bounded_catalogue
    (forbidden : {n : Nat} → SecondaryStructure n → Prop)
    (b : Nat) (bounded : ∀ {m}, ∀ S : SecondaryStructure m, forbidden S → m ≤ b) :
    ¬ (∀ {n}, ∀ T : SecondaryStructure n, Eligible T →
      (Designable T ↔ ∀ {m}, ∀ S : SecondaryStructure m, forbidden S → ¬ RecutOccurs S T)) :=
  ChainCharts.no_catalogue_of_designs Eligible forbidden
    (fun k => full_eligible _ (by omega))
    (fun k => ⟨prefix_eligible _ (by omega),ChartDesigns.Prefix.designs (k+1)⟩)
    (fun k => ⟨suffix_eligible _ (by omega),ChartDesigns.Suffix.designs (k+1)⟩)
    b bounded

theorem no_finite_catalogue (patterns : Finset ((n : Nat) × SecondaryStructure n)) :
    ¬ (∀ {n}, ∀ T : SecondaryStructure n, Eligible T →
      (Designable T ↔ ∀ {m}, ∀ S : SecondaryStructure m, ⟨m,S⟩ ∈ patterns → ¬ RecutOccurs S T)) :=
  no_bounded_catalogue (fun {_} S => ⟨_,S⟩ ∈ patterns) (patterns.sup Sigma.fst)
    (fun _ within => Finset.le_sup (f := Sigma.fst) within)

#print axioms no_bounded_catalogue
#print axioms no_finite_catalogue
end ChainObstructions
