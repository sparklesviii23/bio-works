import RNA.StructureOperations
namespace SixPair.Physical
open RNA

variable {n : Nat}

-- Bounded tests must range over the supplied row, even when Arc n is finite.
attribute [-instance] Fintype.decidableForallFintype in
private instance rowForall (A : Finset (Arc n)) (p : Arc n → Prop)
    [DecidablePred p] : Decidable (∀ a ∈ A, p a) := Finset.decidableDforallFinset

attribute [local instance 2000] rowForall

/-- Strict disjointness or strict containment; endpoints cannot coincide. -/
def Clear (a b : Arc n) : Prop :=
  a.right < b.left ∨ b.right < a.left ∨
    (a.left < b.left ∧ b.right < a.right) ∨ (b.left < a.left ∧ a.right < b.right)
instance (a b : Arc n) : Decidable (Clear a b) := by unfold Clear; infer_instance

private theorem clear_spec {a b : Arc n} (h : Clear a b) :
    ¬ a.ShareEndpoint b ∧ ¬ a.Crosses b := by
  have ha := a.ordered
  have hb := b.ordered
  constructor
  · rintro ⟨p,hp,hq⟩
    rcases hp with rfl|rfl <;> rcases hq with hq|hq <;> unfold Clear at h <;> omega
  · unfold Arc.Crosses Clear at *
    omega

def kept (T : SecondaryStructure n) (A : Finset (Arc n)) :=
  T.arcs.filter fun b => ∀ a ∈ A, Clear b a

private theorem assemble (T : SecondaryStructure n) (A : Finset (Arc n))
    (ok : ∀ a ∈ A, ∀ b ∈ A, a ≠ b → Clear a b) :
    IsPartialMatching (kept T A ∪ A) ∧ IsNoncrossing (kept T A ∪ A) := by
  constructor
  · intro a ha b hb hit
    rcases Finset.mem_union.mp ha with ha|ha <;> rcases Finset.mem_union.mp hb with hb|hb
    · exact T.isPartialMatching (Finset.mem_filter.mp ha).1 (Finset.mem_filter.mp hb).1 hit
    · exact False.elim ((clear_spec ((Finset.mem_filter.mp ha).2 b hb)).1 hit)
    · exact False.elim ((clear_spec ((Finset.mem_filter.mp hb).2 a ha)).1
        (Arc.shareEndpoint_symm.mp hit))
    · by_contra ne
      exact (clear_spec (ok a ha b hb ne)).1 hit
  · intro a ha b hb
    rcases Finset.mem_union.mp ha with ha|ha <;> rcases Finset.mem_union.mp hb with hb|hb
    · exact T.isNoncrossing (Finset.mem_filter.mp ha).1 (Finset.mem_filter.mp hb).1
    · exact (clear_spec ((Finset.mem_filter.mp ha).2 b hb)).2
    · exact fun h => (clear_spec ((Finset.mem_filter.mp hb).2 a ha)).2 (Arc.crosses_symm.mp h)
    · by_cases eq : a=b
      · subst b; exact Arc.not_crosses_self a
      · exact (clear_spec (ok a ha b hb eq)).2

structure Checked (T : SecondaryStructure n) (A : Finset (Arc n)) where
  rival : SecondaryStructure n
  different : rival ≠ T
  sameCard : rival.arcs.card = T.arcs.card
  added : rival.arcs \ T.arcs = A

/-- Acceptance constructs a proof of row propriety and identifies every new arc. -/
def check (T : SecondaryStructure n) (A : Finset (Arc n)) : Option (Checked T A) := do
  if h : A.Nonempty ∧ (∀ a ∈ A, a ∉ T.arcs) ∧
      (∀ a ∈ A, ∀ b ∈ A, a ≠ b → Clear a b) ∧ (kept T A ∪ A).card = T.arcs.card then
    let hgeom := assemble T A h.2.2.1
    let R : SecondaryStructure n := ⟨kept T A ∪ A,hgeom.1,hgeom.2⟩
    have hex : R.arcs \ T.arcs = A := by
      ext a
      constructor
      · intro hm
        obtain ⟨hm,hn⟩ := Finset.mem_sdiff.mp hm
        exact (Finset.mem_union.mp hm).resolve_left (fun hk => hn (Finset.mem_filter.mp hk).1)
      · intro ha
        exact Finset.mem_sdiff.mpr ⟨Finset.mem_union_right _ ha,h.2.1 a ha⟩
    return ⟨R,by
      intro eq
      obtain ⟨a,ha⟩ := h.1
      have hm : a ∈ R.arcs := Finset.mem_union_right _ ha
      exact h.2.1 a ha (eq ▸ hm),h.2.2.2,hex⟩
  else none

#print axioms check
end SixPair.Physical
