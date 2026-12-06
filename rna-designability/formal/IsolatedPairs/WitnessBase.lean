import RNA.Structure
import Std.Tactic.BVDecide
open RNA
namespace Isolated

macro "edge!" left:num right:num : term =>
  `((⟨$left, $right, by decide⟩ : Arc 12))

macro "three_edges" : tactic =>
  `(tactic|
    (intro first memFirst second memSecond
     simp only [Finset.mem_insert, Finset.mem_singleton] at memFirst memSecond
     rcases memFirst with one | one | one <;>
       rcases memSecond with two | two | two <;>
       rw [one, two] <;> decide))

def target : SecondaryStructure 12 :=
  ⟨{edge! 0 3, edge! 4 7, edge! 8 11}, by three_edges, by three_edges⟩

def code : Nucleotide → BitVec 2
  | .A => 0
  | .U => 1
  | .C => 2
  | .G => 3

theorem coded (left right : Nucleotide) :
    (code right = code left ^^^ 1) ↔ Compatible left right := by
  cases left <;> cases right <;> decide

def joins (word : Sequence 12) (edge : Arc 12) :=
  code (word edge.right) = code (word edge.left) ^^^ 1

abbrev letterRel (left right : BitVec 2) := right = left ^^^ 1

def headCode (slot : Fin 8) : BitVec 2 := BitVec.ofNat 2 (slot.val / 2)
def dotCode (slot : Fin 8) : BitVec 2 :=
  BitVec.ofNat 2 ((1 - slot.val / 4) * 2 + slot.val % 2)

theorem classify : ∀ a b c : BitVec 2,
    ¬letterRel a b → ¬letterRel a c →
    ¬letterRel b (a ^^^ 1) → ¬letterRel c (a ^^^ 1) → ¬letterRel b c →
    ∃ slot : Fin 8, a = headCode slot ∧ b = dotCode slot ∧ c = dotCode slot := by
  decide

theorem ban {word : Sequence 12} (design : UniqueDesigns word target)
    (first second third : Arc 12)
    (matching : IsPartialMatching {first, second, third})
    (planar : IsNoncrossing {first, second, third})
    (different : ({first, second, third} : Finset _) ≠ target.arcs)
    (size : ({first, second, third} : Finset _).card = 3) :
    ¬ (joins word first ∧ joins word second ∧ joins word third) := by
  rintro ⟨one, two, three⟩
  let rival : SecondaryStructure 12 := ⟨_, matching, planar⟩
  have fits : StructureCompatible word rival := by
    intro edge member
    change edge ∈ ({first, second, third} : Finset _) at member
    simp only [Finset.mem_insert, Finset.mem_singleton] at member
    rcases member with rfl | rfl | rfl
    · exact (coded _ _).mp one
    · exact (coded _ _).mp two
    · exact (coded _ _).mp three
  have lt := design.2 rival fits (fun eq => different (congrArg SecondaryStructure.arcs eq))
  have targetSize : pairCount target = 3 := by decide
  change ({first, second, third} : Finset _).card < pairCount target at lt
  omega

end Isolated
