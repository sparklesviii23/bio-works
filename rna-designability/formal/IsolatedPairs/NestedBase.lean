import IsolatedPairs.FourBase
open RNA Isolated
namespace NestedArm

macro "arc16!" left:num right:num : term =>
  `((⟨$left, $right, by decide⟩ : Arc 16))

macro "five_edges" : tactic =>
  `(tactic|
    (intro first memFirst second memSecond
     simp only [Finset.mem_insert, Finset.mem_singleton] at memFirst memSecond
     rcases memFirst with one | one | one | one | one <;>
       rcases memSecond with two | two | two | two | two <;>
       rw [one, two] <;> decide))

def nestedTarget : SecondaryStructure 16 :=
  ⟨{arc16! 0 3, arc16! 5 7, arc16! 9 12, arc16! 13 15, arc16! 4 8}, by five_edges, by five_edges⟩

def joins16 (word : Sequence 16) (arc : Arc 16) :=
  letterRel (code (word arc.left)) (code (word arc.right))

theorem banFive {word : Sequence 16} (design : UniqueDesigns word nestedTarget)
    (first second third fourth fifth : Arc 16)
    (matching : IsPartialMatching {first, second, third, fourth, fifth})
    (planar : IsNoncrossing {first, second, third, fourth, fifth})
    (different : ({first, second, third, fourth, fifth} : Finset _) ≠ nestedTarget.arcs)
    (size : ({first, second, third, fourth, fifth} : Finset _).card = 5) :
    ¬ (joins16 word first ∧ joins16 word second ∧ joins16 word third ∧ joins16 word fourth ∧ joins16 word fifth) := by
  rintro ⟨one, two, three, four, five⟩
  let rival : SecondaryStructure 16 := ⟨_, matching, planar⟩
  have fits : StructureCompatible word rival := by
    intro edge member
    change edge ∈ ({first, second, third, fourth, fifth} : Finset _) at member
    simp only [Finset.mem_insert, Finset.mem_singleton] at member
    rcases member with rfl | rfl | rfl | rfl | rfl
    · exact (coded _ _).mp one
    · exact (coded _ _).mp two
    · exact (coded _ _).mp three
    · exact (coded _ _).mp four
    · exact (coded _ _).mp five
  have lt := design.2 rival fits (fun eq => different (congrArg SecondaryStructure.arcs eq))
  have targetSize : pairCount nestedTarget = 5 := by decide
  change ({first, second, third, fourth, fifth} : Finset _).card < pairCount nestedTarget at lt
  omega

end NestedArm
