import WobbleModels.G1WeightedPolarity
namespace SixPair.Inflation
open RNA WeightedGap

variable {n m : Nat}
abbrev Ends (n : Nat) := Fin n × Fin n

/-- An equal-or-larger proper rival whose new arcs all belong to the supplied row. -/
def Barrier (T : SecondaryStructure n) (row : List (Ends n)) : Prop :=
  ∃ R : SecondaryStructure n, R ≠ T ∧ T.arcs.card ≤ R.arcs.card ∧
    ∀ a ∈ R.arcs, a ∉ T.arcs → (a.left,a.right) ∈ row ∨ (a.right,a.left) ∈ row

private theorem score_wc (S : SecondaryStructure n) (w : Sequence n)
    (h : ∀ a ∈ S.arcs, edge w a = 2) : score w S = 2*S.arcs.card := by
  unfold score; rw [Finset.sum_congr rfl h]; simp [Nat.mul_comm]

private theorem symmetric (x y : Nucleotide) : weight x y = weight y x := by
  cases x <;> cases y <;> rfl

theorem forbids {T : SecondaryStructure n} {row : List (Ends n)} {w : Sequence n}
    (design : WeightedGap.Designs w T) (wc : ∀ a ∈ T.arcs, edge w a = 2)
    (bar : Barrier T row) : ¬ ∀ p ∈ row, weight (w p.1) (w p.2) = 2 := by
  rintro all
  obtain ⟨R,ne,large,cover⟩ := bar
  have good (a) (ha : a ∈ R.arcs) : edge w a = 2 := by
    by_cases h : a ∈ T.arcs
    · exact wc a h
    · rcases cover a ha h with yes | yes
      · exact all _ yes
      · exact (symmetric _ _).trans (all _ yes)
  have strict := design.2 R (fun a ha => by rw [good a ha]; decide) ne
  rw [score_wc R w good, score_wc T w wc] at strict
  omega

private theorem shared_alphabet (x y a b : Nucleotide) (hab : weight a b = 2)
    (xa : weight x a ≠ 2) (xb : weight x b ≠ 2)
    (ya : weight y a ≠ 2) (yb : weight y b ≠ 2) (xy : weight x y ≠ 2) : x=y := by
  revert hab xa xb ya yb xy
  cases x <;> cases y <;> cases a <;> cases b <;> decide

inductive EqualOnDots (T : SecondaryStructure n) : Fin n → Fin n → Prop where
  | refl (i) : EqualOnDots T i i
  | symm {i j} : EqualOnDots T i j → EqualOnDots T j i
  | trans {i j k} : EqualOnDots T i j → EqualOnDots T j k → EqualOnDots T i k
  | shared (i j) (e : Arc n) (mem : e ∈ T.arcs)
      (il : Barrier T [(i,e.left)]) (ir : Barrier T [(i,e.right)])
      (jl : Barrier T [(j,e.left)]) (jr : Barrier T [(j,e.right)])
      (ij : Barrier T [(i,j)]) : EqualOnDots T i j

theorem equal_sound {T : SecondaryStructure n} {w : Sequence n}
    (design : WeightedGap.Designs w T) (wc : ∀ a ∈ T.arcs, edge w a = 2)
    {i j} (h : EqualOnDots T i j) : w i = w j := by
  have single {a b} (bar : Barrier T [(a,b)]) : weight (w a) (w b) ≠ 2 := by
    intro eq
    exact forbids design wc bar (by simpa using eq)
  induction h with
  | refl => rfl
  | symm _ ih => exact ih.symm
  | trans _ _ left right => exact left.trans right
  | shared i j e mem il ir jl jr ij =>
    exact shared_alphabet _ _ _ _ (wc _ mem) (single il) (single ir)
      (single jl) (single jr) (single ij)

def Separated (T : SecondaryStructure n) (i j : Fin n) : Prop :=
  EqualOnDots T i j ∨ ∃ row, Barrier T row ∧ ∀ p ∈ row,
    (EqualOnDots T i p.1 ∧ EqualOnDots T j p.2) ∨ (EqualOnDots T i p.2 ∧ EqualOnDots T j p.1)

theorem separated_sound {T : SecondaryStructure n} {w : Sequence n}
    (design : WeightedGap.Designs w T) (wc : ∀ a ∈ T.arcs, edge w a = 2)
    {i j} (h : Separated T i j) : weight (w i) (w j) ≠ 2 := by
  rcases h with eq | ⟨row,bar,links⟩
  · rw [equal_sound design wc eq]; cases w j <;> decide
  · intro yes
    apply forbids design wc bar
    intro p hp
    rcases links p hp with ⟨l,r⟩ | ⟨l,r⟩
    · rw [← equal_sound design wc l, ← equal_sound design wc r]; exact yes
    · rw [← equal_sound design wc l, ← equal_sound design wc r, symmetric]; exact yes

theorem no_weighted_of_inflation (f : Fin n ↪o Fin m) (T : SecondaryStructure n)
    (compact : ¬ ∃ w, SixPair.Designs w T)
    (sep : ∀ i j, ¬ T.positionPaired i → ¬ T.positionPaired j →
      Separated (transport f T) (f i) (f j)) :
    ¬ ∃ v, WeightedGap.Designs v (transport f T) := by
  intro candidate
  obtain ⟨w,design,wc⟩ := (WeightedPairs.wc_target_iff _).mp candidate
  apply compact
  apply WeightedPairs.design_of_separated_dots (delete_dots f T w design)
  · intro a ha
    exact wc (arcMap f a) ((target_mem f T a).mpr ha)
  · intro i j hi hj
    exact separated_sound design wc (sep i j hi hj)

#print axioms no_weighted_of_inflation
end SixPair.Inflation
