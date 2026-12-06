import IsolatedPairs.WitnessBase
import RNA.Helix
import RNA.Motifs
open RNA Isolated
namespace FourArm

macro "chord!" left:num right:num : term =>
  `((⟨$left, $right, by decide⟩ : Arc 14))

macro "four_edges" : tactic =>
  `(tactic|
    (intro first memFirst second memSecond
     simp only [Finset.mem_insert, Finset.mem_singleton] at memFirst memSecond
     rcases memFirst with one | one | one | one <;>
       rcases memSecond with two | two | two | two <;>
       rw [one, two] <;> decide))

def alternating : SecondaryStructure 14 :=
  ⟨{chord! 0 2, chord! 3 6, chord! 7 9, chord! 10 13}, by four_edges, by four_edges⟩

theorem shortClass : ∀ a b : BitVec 2,
    ¬letterRel a b → ¬letterRel b (a ^^^ 1) →
    ∃ slot : Fin 8, a = headCode slot ∧ b = dotCode slot := by decide

def joins14 (word : Sequence 14) (arc : Arc 14) :=
  letterRel (code (word arc.left)) (code (word arc.right))

theorem banFour {word : Sequence 14} (design : UniqueDesigns word alternating)
    (first second third fourth : Arc 14)
    (matching : IsPartialMatching {first, second, third, fourth})
    (planar : IsNoncrossing {first, second, third, fourth})
    (different : ({first, second, third, fourth} : Finset _) ≠ alternating.arcs)
    (size : ({first, second, third, fourth} : Finset _).card = 4) :
    ¬ (joins14 word first ∧ joins14 word second ∧ joins14 word third ∧ joins14 word fourth) := by
  rintro ⟨one, two, three, four⟩
  let rival : SecondaryStructure 14 := ⟨_, matching, planar⟩
  have fits : StructureCompatible word rival := by
    intro edge member
    change edge ∈ ({first, second, third, fourth} : Finset _) at member
    simp only [Finset.mem_insert, Finset.mem_singleton] at member
    rcases member with rfl | rfl | rfl | rfl
    · exact (coded _ _).mp one
    · exact (coded _ _).mp two
    · exact (coded _ _).mp three
    · exact (coded _ _).mp four
  have lt := design.2 rival fits (fun eq => different (congrArg SecondaryStructure.arcs eq))
  have targetSize : pairCount alternating = 4 := by decide
  change ({first, second, third, fourth} : Finset _).card < pairCount alternating at lt
  omega

end FourArm
