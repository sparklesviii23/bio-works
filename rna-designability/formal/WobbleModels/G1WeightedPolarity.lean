import WobbleModels.G1WeightedPairs
namespace SixPair.WeightedPairs
open RNA WeightedGap
variable {n : Nat}

/-- Independent reversals of AU and CG preserve all Watson–Crick edges. -/
def flip (au cg : Bool) : Nucleotide → Nucleotide
  | .A => if au then .U else .A
  | .U => if au then .A else .U
  | .C => if cg then .G else .C
  | .G => if cg then .C else .G

theorem flip_wc (au cg : Bool) (x y : Nucleotide) :
    weight (flip au cg x) (flip au cg y) = 2 ↔ weight x y = 2 := by
  cases au <;> cases cg <;> cases x <;> cases y <;> decide

theorem design_of_separated_dots {w : Sequence n} {T : SecondaryStructure n}
    (design : WeightedGap.Designs w T) (wc : ∀ a ∈ T.arcs, edge w a = 2)
    (sep : ∀ i j, ¬ T.positionPaired i → ¬ T.positionPaired j → weight (w i) (w j) ≠ 2) :
    ∃ v, SixPair.Designs v T := by
  classical
  let au := decide (∃ i, ¬ T.positionPaired i ∧ w i = .U)
  let cg := decide (∃ i, ¬ T.positionPaired i ∧ w i = .G)
  let v : Sequence n := fun i => flip au cg (w i)
  have both (S : SecondaryStructure n) (a : Arc n) :
      edge v a = 2 ↔ edge w a = 2 := flip_wc _ _ _ _
  have norm : Normal v T := by
    constructor
    · exact fun a ha => (both T a).mpr (wc a ha)
    · intro i hi
      cases eq : w i with
      | A =>
        have none : ¬ ∃ j, ¬ T.positionPaired j ∧ w j = .U := by
          rintro ⟨j,hj,h⟩
          apply sep i j hi hj
          rw [eq,h]; rfl
        simp [v,eq,au,none,flip,light]
      | C =>
        have none : ¬ ∃ j, ¬ T.positionPaired j ∧ w j = .G := by
          rintro ⟨j,hj,h⟩
          apply sep i j hi hj
          rw [eq,h]; rfl
        simp [v,eq,cg,none,flip,light]
      | U =>
        have yes : ∃ j, ¬ T.positionPaired j ∧ w j = .U := ⟨i,hi,eq⟩
        simp [v,eq,au,yes,flip,light]
      | G =>
        have yes : ∃ j, ¬ T.positionPaired j ∧ w j = .G := ⟨i,hi,eq⟩
        simp [v,eq,cg,yes,flip,light]
  refine ⟨v,fun a ha => by rw [norm.1 a ha]; decide, ?_⟩
  intro R hr ne
  by_contra! hsize
  have saturated := (saturated_iff norm hr).mp hsize
  have wcR : ∀ a ∈ R.arcs, edge w a = 2 := fun a ha => (both R a).mp (saturated.1 a ha)
  have rival := design.2 R (fun a ha => by rw [wcR a ha]; decide) ne
  have points (S : SecondaryStructure n) (h : ∀ a ∈ S.arcs, edge w a = 2) :
      score w S = 2*S.arcs.card := by
    unfold score; rw [Finset.sum_congr rfl h]; simp [Nat.mul_comm]
  rw [points _ wcR, points _ wc] at rival
  omega

#print axioms design_of_separated_dots
end SixPair.WeightedPairs
