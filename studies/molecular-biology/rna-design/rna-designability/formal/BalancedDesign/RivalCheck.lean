import BalancedDesign.RankedCover
namespace RNA.Balanced.Cover
open RNA
variable {n : Nat}
def separate (a b : Arc n) : Prop :=
  a.left ≠ b.left ∧ a.left ≠ b.right ∧ a.right ≠ b.left ∧ a.right ≠ b.right ∧ ¬ a.Crosses b
instance (a b : Arc n) : Decidable (separate a b) := by unfold separate; infer_instance

private theorem ordered_pair {a b : Arc n} (l : List (Arc n)) (val : l.Pairwise separate)
    (ha : a ∈ l) (hb : b ∈ l) (e : a ≠ b) : separate a b ∨ separate b a := by
  induction l with
  | nil => simp at ha
  | cons c l ih =>
    obtain ⟨head,tail⟩ := List.pairwise_cons.mp val
    by_cases ac : a = c
    · subst c
      exact Or.inl (head b ((List.mem_cons.mp hb).resolve_left (Ne.symm e)))
    by_cases bc : b = c
    · subst c
      exact Or.inr (head a ((List.mem_cons.mp ha).resolve_left ac))
    exact ih tail ((List.mem_cons.mp ha).resolve_left ac) ((List.mem_cons.mp hb).resolve_left bc)

def ofArcs (l : List (Arc n)) (h : l.Pairwise separate) : SecondaryStructure n where
  arcs := l.toFinset
  isPartialMatching := by
    intro a ha b hb hit
    by_contra e
    have d := ordered_pair l h (List.mem_toFinset.mp ha) (List.mem_toFinset.mp hb) e
    obtain ⟨x,hx,hy⟩ := hit
    rcases d with d|d <;> rcases d with ⟨d₁,d₂,d₃,d₄,_⟩ <;>
      rcases hx with rfl|rfl <;> rcases hy with eq|eq <;> grind
  isNoncrossing := by
    intro a ha b hb
    by_cases e : a = b
    · simp [e]
    rcases ordered_pair l h (List.mem_toFinset.mp ha) (List.mem_toFinset.mp hb) e with d|d
    · exact d.2.2.2.2
    · exact fun cross => d.2.2.2.2 (Arc.crosses_symm.mp cross)

def enc : Nucleotide → BitVec 2
  | .A => 0
  | .U => 1
  | .C => 2
  | .G => 3
theorem code_pair (x y : Nucleotide) : Compatible x y ↔ enc x ^^^ 1 = enc y := by
  cases x <;> cases y <;> decide
def wt (x : BitVec 2) : BitVec 6 := if x.getLsbD 1 then 1 else 0
theorem code_gc (x : Nucleotide) : (gc x : BitVec 6) = wt (enc x) := by cases x <;> decide

theorem excluded {w : Sequence n} {T : SecondaryStructure n} (design : UniqueDesigns w T)
    (extra kept : List (Arc n)) (valid : (extra++kept).Pairwise separate)
    (inside : ∀ a ∈ kept, a ∈ T.arcs)
    (diff : (extra++kept).toFinset ≠ T.arcs)
    (size : pairCount T ≤ (extra++kept).toFinset.card) :
    ¬ (∀ a ∈ extra, Compatible (w a.left) (w a.right)) := by
  intro hc
  let S := ofArcs (extra++kept) valid
  apply Nat.not_lt_of_ge size
  apply design.2 S _ (fun eq => diff (congrArg SecondaryStructure.arcs eq))
  intro a ha
  rcases List.mem_append.mp (List.mem_toFinset.mp ha) with h|h
  · exact hc a h
  · exact design.1 a (inside a h)

#print axioms excluded
end RNA.Balanced.Cover
