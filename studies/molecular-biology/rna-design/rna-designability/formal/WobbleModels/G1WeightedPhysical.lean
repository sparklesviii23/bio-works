import WobbleModels.G1Physical
import WobbleModels.G1WeightedPairs
namespace SixPair.WeightedPhysical
open RNA WeightedGap Physical

variable {n : Nat}

private theorem clear {a b : Arc n} (h : Clear a b) :
    ¬ a.ShareEndpoint b ∧ ¬ a.Crosses b := by
  have ha := a.ordered
  have hb := b.ordered
  constructor
  · rintro ⟨p,hp,hq⟩
    rcases hp with rfl|rfl <;> rcases hq with hq|hq <;> unfold Clear at h <;> omega
  · unfold Arc.Crosses Clear at *; omega

private def rival (T : SecondaryStructure n) (A : Finset (Arc n))
    (ok : ∀ a ∈ A, ∀ b ∈ A, a ≠ b → Clear a b) : SecondaryStructure n where
  arcs := kept T A ∪ A
  isPartialMatching := by
    intro a ha b hb hit
    rcases Finset.mem_union.mp ha with ha|ha <;> rcases Finset.mem_union.mp hb with hb|hb
    · exact T.isPartialMatching (Finset.mem_filter.mp ha).1 (Finset.mem_filter.mp hb).1 hit
    · exact False.elim ((clear ((Finset.mem_filter.mp ha).2 b hb)).1 hit)
    · exact False.elim ((clear ((Finset.mem_filter.mp hb).2 a ha)).1 (Arc.shareEndpoint_symm.mp hit))
    · by_contra ne
      exact (clear (ok a ha b hb ne)).1 hit
  isNoncrossing := by
    intro a ha b hb
    rcases Finset.mem_union.mp ha with ha|ha <;> rcases Finset.mem_union.mp hb with hb|hb
    · exact T.isNoncrossing (Finset.mem_filter.mp ha).1 (Finset.mem_filter.mp hb).1
    · exact (clear ((Finset.mem_filter.mp ha).2 b hb)).2
    · exact fun h => (clear ((Finset.mem_filter.mp hb).2 a ha)).2 (Arc.crosses_symm.mp h)
    · by_cases eq : a=b
      · subst b; exact Arc.not_crosses_self a
      · exact (clear (ok a ha b hb eq)).2

attribute [-instance] Fintype.decidableForallFintype in
private instance rowForall (A : Finset (Arc n)) (p : Arc n → Prop)
    [DecidablePred p] : Decidable (∀ a ∈ A, p a) := Finset.decidableDforallFinset

attribute [local instance 2000] rowForall

def lower (B : Finset (Arc n)) (a : Arc n) : Nat := if a ∈ B then 2 else 1

def accepted (T : SecondaryStructure n) (A B : Finset (Arc n)) : Bool :=
  decide (A.Nonempty ∧ (∀ a ∈ A, a ∉ T.arcs) ∧ (∀ a ∈ A, ∀ b ∈ A, a ≠ b → Clear a b) ∧
    2*T.arcs.card ≤ 2*(kept T A).card + ∑ a ∈ A, lower B a)

theorem blocks {T : SecondaryStructure n} {A B : Finset (Arc n)} (ok : accepted T A B = true)
    {w : Sequence n} (wc : ∀ a ∈ T.arcs, edge w a = 2) (design : WeightedGap.Designs w T) :
    ¬ ∀ a ∈ A, lower B a ≤ edge w a := by
  intro gains
  obtain ⟨fresh,absent,clearRows,large⟩ := of_decide_eq_true ok
  let R := rival T A clearRows
  have neq : R ≠ T := by
    obtain ⟨a,ha⟩ := fresh
    have mem : a ∈ R.arcs := Finset.mem_union_right _ ha
    intro eq
    exact absent a ha (eq ▸ mem)
  have keptWC (a) (h : a ∈ kept T A) := wc a (Finset.mem_filter.mp h).1
  have legalR : legal w R := by
    intro a ha
    rcases Finset.mem_union.mp ha with hk|hn
    · rw [keptWC a hk]; decide
    · have h := gains a hn
      unfold lower at h
      split at h <;> omega
  have dis : Disjoint (kept T A) A := Finset.disjoint_left.mpr
    (fun a hk ha => absent a ha (Finset.mem_filter.mp hk).1)
  have sumT : score w T = 2 * T.arcs.card := by
    unfold score; rw [Finset.sum_congr rfl wc]; simp [Nat.mul_comm]
  have sumK : (∑ a ∈ kept T A, edge w a) = 2*(kept T A).card := by
    rw [Finset.sum_congr rfl keptWC]; simp [Nat.mul_comm]
  have sumR : score w R = 2*(kept T A).card + ∑ a ∈ A, edge w a := by
    change (∑ a ∈ kept T A ∪ A, edge w a) = _
    rw [Finset.sum_union dis,sumK]
  have bound := Finset.sum_le_sum gains
  have strict := design.2 R legalR neq
  rw [sumT,sumR] at strict
  omega

#print axioms blocks
end SixPair.WeightedPhysical
