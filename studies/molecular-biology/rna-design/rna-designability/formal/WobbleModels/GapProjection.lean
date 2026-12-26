import Mathlib.Data.Finset.Card
namespace WeightedGap

-- The boundary after each gap is its skeleton site when such a site exists.
inductive Site where
  | dot (gap slot : Nat)
  | boundary (gap : Nat)
  deriving DecidableEq

def gap : Site → Nat
  | .dot g _ | .boundary g => g

def Before (x y : Site) : Prop :=
  gap x < gap y ∨ (gap x = gap y ∧
    match x, y with
    | .dot _ i, .dot _ j => i < j
    | .dot _ _, .boundary _ => True
    | _, _ => False)

def rank (s : Finset Nat) (i : Nat) := (s.filter (· < i)).card

theorem rank_lt {s : Finset Nat} {i j : Nat} (hi : i ∈ s) (hij : i < j) :
    rank s i < rank s j := by
  apply Finset.card_lt_card
  apply Finset.ssubset_iff_subset_ne.mpr
  constructor
  · intro k hk
    simp only [Finset.mem_filter] at *
    exact ⟨hk.1, lt_trans hk.2 hij⟩
  · intro h
    have mem : i ∈ s.filter (· < j) := Finset.mem_filter.mpr ⟨hi, hij⟩
    rw [← h] at mem
    exact (Nat.lt_irrefl i) (Finset.mem_filter.mp mem).2

theorem rank_fits {s : Finset Nat} {i cap : Nat} (hi : i ∈ s) (hc : s.card ≤ cap) :
    rank s i < cap := by
  apply lt_of_lt_of_le _ hc
  apply Finset.card_lt_card
  apply Finset.ssubset_iff_subset_ne.mpr
  refine ⟨Finset.filter_subset _ _, ?_⟩
  intro h
  have mem := hi
  rw [← h] at mem
  exact (Nat.lt_irrefl i) (Finset.mem_filter.mp mem).2

def project (used : Nat → Finset Nat) : Site → Site
  | .dot g i => .dot g (rank (used g) i)
  | .boundary g => .boundary g

def Retained (used : Nat → Finset Nat) : Site → Prop
  | .dot g i => i ∈ used g
  | .boundary _ => True

theorem before_project {used : Nat → Finset Nat} {x y : Site}
    (hx : Retained used x) (h : Before x y) :
    Before (project used x) (project used y) := by
  cases x <;> cases y <;> simp only [Before, gap, project, Retained] at *
  case dot.dot g i k j =>
    rcases h with h | ⟨rfl, hij⟩
    · exact Or.inl h
    · exact Or.inr ⟨rfl, rank_lt hx hij⟩
  all_goals exact h

def TargetEdge (K : Nat → Nat → Prop) : Site → Site → Prop
  | .boundary a, .boundary b => K a b
  | _, _ => False

theorem positional_iff (K : Nat → Nat → Prop) (used : Nat → Finset Nat) (x y : Site) :
    TargetEdge K (project used x) (project used y) ↔ TargetEdge K x y := by
  cases x <;> cases y <;> rfl

#print axioms rank_fits
#print axioms before_project
#print axioms positional_iff
end WeightedGap
