import IsolatedPairs.NestedBase
open RNA Isolated
namespace NestedArm
set_option maxHeartbeats 0
set_option maxRecDepth 32000
set_option synthInstance.maxSize 8192
theorem residualCover : ∀ slot0 slot1 slot2 slot3 : Fin 8, ∀ extra : BitVec 2,
(letterRel (dotCode slot0) (dotCode slot2) ∧ letterRel (dotCode slot0) (dotCode slot2) ∧ letterRel extra (extra ^^^ 1) ∧ letterRel (headCode slot1) (headCode slot1 ^^^ 1) ∧ letterRel (headCode slot3) (headCode slot3 ^^^ 1)) ∨
(letterRel (headCode slot0) (headCode slot0 ^^^ 1) ∧ letterRel extra (headCode slot1) ∧ letterRel (headCode slot1 ^^^ 1) (extra ^^^ 1) ∧ letterRel (headCode slot2) (headCode slot2 ^^^ 1) ∧ letterRel (headCode slot3) (headCode slot3 ^^^ 1)) ∨
(letterRel (headCode slot0) (headCode slot0 ^^^ 1) ∧ letterRel extra (extra ^^^ 1) ∧ letterRel (headCode slot1) (headCode slot1 ^^^ 1) ∧ letterRel (headCode slot2) (headCode slot3 ^^^ 1) ∧ letterRel (headCode slot2 ^^^ 1) (headCode slot3)) ∨
(letterRel (headCode slot0) (headCode slot3 ^^^ 1) ∧ letterRel (headCode slot0 ^^^ 1) (headCode slot3) ∧ letterRel extra (extra ^^^ 1) ∧ letterRel (headCode slot1) (headCode slot1 ^^^ 1) ∧ letterRel (headCode slot2) (headCode slot2 ^^^ 1)) ∨
(letterRel (headCode slot0) (headCode slot0 ^^^ 1) ∧ letterRel extra (headCode slot2 ^^^ 1) ∧ letterRel (headCode slot1) (headCode slot1 ^^^ 1) ∧ letterRel (extra ^^^ 1) (headCode slot2) ∧ letterRel (headCode slot3) (headCode slot3 ^^^ 1)) ∨
(letterRel (headCode slot0) (headCode slot0 ^^^ 1) ∧ letterRel extra (headCode slot3 ^^^ 1) ∧ letterRel (headCode slot1) (headCode slot1 ^^^ 1) ∧ letterRel (extra ^^^ 1) (headCode slot3) ∧ letterRel (headCode slot2) (headCode slot2 ^^^ 1)) ∨
(letterRel (headCode slot0) (extra ^^^ 1) ∧ letterRel (headCode slot0 ^^^ 1) extra ∧ letterRel (headCode slot1) (headCode slot1 ^^^ 1) ∧ letterRel (headCode slot2) (headCode slot2 ^^^ 1) ∧ letterRel (headCode slot3) (headCode slot3 ^^^ 1)) ∨
(letterRel (headCode slot0) (headCode slot2 ^^^ 1) ∧ letterRel (headCode slot0 ^^^ 1) (headCode slot2) ∧ letterRel extra (extra ^^^ 1) ∧ letterRel (headCode slot1) (headCode slot1 ^^^ 1) ∧ letterRel (headCode slot3) (headCode slot3 ^^^ 1)) ∨
(letterRel (dotCode slot0) (headCode slot2 ^^^ 1) ∧ letterRel (headCode slot0 ^^^ 1) (dotCode slot2) ∧ letterRel extra (extra ^^^ 1) ∧ letterRel (headCode slot1) (headCode slot1 ^^^ 1) ∧ letterRel (headCode slot3) (headCode slot3 ^^^ 1)) ∨
(letterRel (headCode slot0) (dotCode slot2) ∧ letterRel (dotCode slot0) (headCode slot2) ∧ letterRel extra (extra ^^^ 1) ∧ letterRel (headCode slot1) (headCode slot1 ^^^ 1) ∧ letterRel (headCode slot3) (headCode slot3 ^^^ 1)) ∨
(letterRel (dotCode slot0) (headCode slot3 ^^^ 1) ∧ letterRel (headCode slot0 ^^^ 1) (dotCode slot3) ∧ letterRel extra (extra ^^^ 1) ∧ letterRel (headCode slot1) (headCode slot1 ^^^ 1) ∧ letterRel (headCode slot2) (headCode slot2 ^^^ 1)) ∨
(letterRel (headCode slot0) (headCode slot0 ^^^ 1) ∧ letterRel extra (extra ^^^ 1) ∧ letterRel (headCode slot1) (headCode slot1 ^^^ 1) ∧ letterRel (dotCode slot2) (headCode slot3 ^^^ 1) ∧ letterRel (headCode slot2 ^^^ 1) (dotCode slot3)) ∨
(letterRel (headCode slot0) (headCode slot0 ^^^ 1) ∧ letterRel extra (extra ^^^ 1) ∧ letterRel (headCode slot1) (headCode slot1 ^^^ 1) ∧ letterRel (headCode slot2) (dotCode slot3) ∧ letterRel (dotCode slot2) (headCode slot3)) ∨
(letterRel (headCode slot0) (dotCode slot3) ∧ letterRel (dotCode slot0) (headCode slot3) ∧ letterRel extra (extra ^^^ 1) ∧ letterRel (headCode slot1) (headCode slot1 ^^^ 1) ∧ letterRel (headCode slot2) (headCode slot2 ^^^ 1)) ∨
(letterRel (dotCode slot0) (dotCode slot3) ∧ letterRel (headCode slot0 ^^^ 1) (dotCode slot2) ∧ letterRel extra (extra ^^^ 1) ∧ letterRel (headCode slot1) (headCode slot1 ^^^ 1) ∧ letterRel (dotCode slot2) (headCode slot3)) ∨
(letterRel (dotCode slot0) (headCode slot3 ^^^ 1) ∧ letterRel (headCode slot0 ^^^ 1) (dotCode slot2) ∧ letterRel extra (extra ^^^ 1) ∧ letterRel (headCode slot1) (headCode slot1 ^^^ 1) ∧ letterRel (dotCode slot2) (dotCode slot3)) ∨
(letterRel (headCode slot0) (headCode slot0 ^^^ 1) ∧ letterRel (headCode slot1) (headCode slot3 ^^^ 1) ∧ letterRel (dotCode slot1) (dotCode slot3) ∧ letterRel (headCode slot1 ^^^ 1) (headCode slot3) ∧ letterRel (headCode slot2) (headCode slot2 ^^^ 1)) ∨
(letterRel (dotCode slot0) (dotCode slot1) ∧ letterRel (headCode slot0 ^^^ 1) (headCode slot1) ∧ letterRel (headCode slot1 ^^^ 1) (headCode slot3 ^^^ 1) ∧ letterRel (extra ^^^ 1) (dotCode slot3) ∧ letterRel (headCode slot2) (headCode slot2 ^^^ 1)) ∨
(letterRel (dotCode slot0) (headCode slot1) ∧ letterRel (dotCode slot0) extra ∧ letterRel (dotCode slot1) (headCode slot3 ^^^ 1) ∧ letterRel (headCode slot1 ^^^ 1) (dotCode slot3) ∧ letterRel (headCode slot2) (headCode slot2 ^^^ 1)) ∨
(letterRel (dotCode slot0) (headCode slot2 ^^^ 1) ∧ letterRel (dotCode slot0) (headCode slot1) ∧ letterRel (dotCode slot1) (dotCode slot2) ∧ letterRel (extra ^^^ 1) (dotCode slot2) ∧ letterRel (headCode slot3) (headCode slot3 ^^^ 1)) ∨
(letterRel (dotCode slot0) (headCode slot2 ^^^ 1) ∧ letterRel (dotCode slot0) (dotCode slot1) ∧ letterRel (headCode slot1 ^^^ 1) (dotCode slot2) ∧ letterRel (extra ^^^ 1) (dotCode slot2) ∧ letterRel (headCode slot3) (headCode slot3 ^^^ 1)) ∨
(letterRel (dotCode slot0) (headCode slot2 ^^^ 1) ∧ letterRel (dotCode slot0) (headCode slot1 ^^^ 1) ∧ letterRel extra (dotCode slot1) ∧ letterRel (extra ^^^ 1) (dotCode slot2) ∧ letterRel (headCode slot3) (headCode slot3 ^^^ 1)) ∨
(letterRel (headCode slot0) (headCode slot0 ^^^ 1) ∧ letterRel (dotCode slot1) (headCode slot2 ^^^ 1) ∧ letterRel (headCode slot1 ^^^ 1) (dotCode slot2) ∧ letterRel (extra ^^^ 1) (dotCode slot2) ∧ letterRel (headCode slot3) (headCode slot3 ^^^ 1)) ∨
(letterRel (headCode slot0) (headCode slot0 ^^^ 1) ∧ letterRel extra (dotCode slot1) ∧ letterRel (headCode slot1 ^^^ 1) (headCode slot3 ^^^ 1) ∧ letterRel (extra ^^^ 1) (dotCode slot3) ∧ letterRel (headCode slot2) (headCode slot2 ^^^ 1)) ∨
(letterRel (headCode slot0) (headCode slot0 ^^^ 1) ∧ letterRel extra (dotCode slot3) ∧ letterRel (headCode slot1) (headCode slot3) ∧ letterRel (dotCode slot1) (extra ^^^ 1) ∧ letterRel (headCode slot2) (headCode slot2 ^^^ 1)) ∨
(letterRel (headCode slot0) (headCode slot1) ∧ letterRel (dotCode slot0) extra ∧ letterRel (dotCode slot1) (extra ^^^ 1) ∧ letterRel (headCode slot2) (headCode slot2 ^^^ 1) ∧ letterRel (headCode slot3) (headCode slot3 ^^^ 1)) ∨
(letterRel (headCode slot0) (dotCode slot2) ∧ letterRel (dotCode slot0) (headCode slot1) ∧ letterRel (dotCode slot0) extra ∧ letterRel (dotCode slot1) (dotCode slot2) ∧ letterRel (headCode slot3) (headCode slot3 ^^^ 1))
 := by decide
theorem not_designable : ¬ Designable nestedTarget := by
  rintro ⟨word, design⟩
  have pos0 := (coded _ _).mpr (design.1 (arc16! 0 3) (by decide))
  change code (word 3) = code (word 0) ^^^ 1 at pos0
  have pos1 := (coded _ _).mpr (design.1 (arc16! 5 7) (by decide))
  change code (word 7) = code (word 5) ^^^ 1 at pos1
  have pos2 := (coded _ _).mpr (design.1 (arc16! 9 12) (by decide))
  change code (word 12) = code (word 9) ^^^ 1 at pos2
  have pos3 := (coded _ _).mpr (design.1 (arc16! 13 15) (by decide))
  change code (word 15) = code (word 13) ^^^ 1 at pos3
  have pos4 := (coded _ _).mpr (design.1 (arc16! 4 8) (by decide))
  change code (word 8) = code (word 4) ^^^ 1 at pos4
  have neg0 := banFive design (arc16! 0 1) (arc16! 5 7) (arc16! 9 12) (arc16! 13 15) (arc16! 4 8) (by five_edges) (by five_edges) (by decide) (by decide) 
  change ¬ (code (word 1) = code (word 0) ^^^ 1 ∧ code (word 7) = code (word 5) ^^^ 1 ∧ code (word 12) = code (word 9) ^^^ 1 ∧ code (word 15) = code (word 13) ^^^ 1 ∧ code (word 8) = code (word 4) ^^^ 1) at neg0
  have neg1 := banFive design (arc16! 0 2) (arc16! 5 7) (arc16! 9 12) (arc16! 13 15) (arc16! 4 8) (by five_edges) (by five_edges) (by decide) (by decide) 
  change ¬ (code (word 2) = code (word 0) ^^^ 1 ∧ code (word 7) = code (word 5) ^^^ 1 ∧ code (word 12) = code (word 9) ^^^ 1 ∧ code (word 15) = code (word 13) ^^^ 1 ∧ code (word 8) = code (word 4) ^^^ 1) at neg1
  have neg2 := banFive design (arc16! 1 3) (arc16! 5 7) (arc16! 9 12) (arc16! 13 15) (arc16! 4 8) (by five_edges) (by five_edges) (by decide) (by decide) 
  change ¬ (code (word 3) = code (word 1) ^^^ 1 ∧ code (word 7) = code (word 5) ^^^ 1 ∧ code (word 12) = code (word 9) ^^^ 1 ∧ code (word 15) = code (word 13) ^^^ 1 ∧ code (word 8) = code (word 4) ^^^ 1) at neg2
  have neg3 := banFive design (arc16! 2 3) (arc16! 5 7) (arc16! 9 12) (arc16! 13 15) (arc16! 4 8) (by five_edges) (by five_edges) (by decide) (by decide) 
  change ¬ (code (word 3) = code (word 2) ^^^ 1 ∧ code (word 7) = code (word 5) ^^^ 1 ∧ code (word 12) = code (word 9) ^^^ 1 ∧ code (word 15) = code (word 13) ^^^ 1 ∧ code (word 8) = code (word 4) ^^^ 1) at neg3
  have neg4 := banFive design (arc16! 1 2) (arc16! 5 7) (arc16! 9 12) (arc16! 13 15) (arc16! 4 8) (by five_edges) (by five_edges) (by decide) (by decide) 
  change ¬ (code (word 2) = code (word 1) ^^^ 1 ∧ code (word 7) = code (word 5) ^^^ 1 ∧ code (word 12) = code (word 9) ^^^ 1 ∧ code (word 15) = code (word 13) ^^^ 1 ∧ code (word 8) = code (word 4) ^^^ 1) at neg4
  have neg5 := banFive design (arc16! 0 3) (arc16! 5 6) (arc16! 9 12) (arc16! 13 15) (arc16! 4 8) (by five_edges) (by five_edges) (by decide) (by decide) 
  change ¬ (code (word 3) = code (word 0) ^^^ 1 ∧ code (word 6) = code (word 5) ^^^ 1 ∧ code (word 12) = code (word 9) ^^^ 1 ∧ code (word 15) = code (word 13) ^^^ 1 ∧ code (word 8) = code (word 4) ^^^ 1) at neg5
  have neg6 := banFive design (arc16! 0 3) (arc16! 6 7) (arc16! 9 12) (arc16! 13 15) (arc16! 4 8) (by five_edges) (by five_edges) (by decide) (by decide) 
  change ¬ (code (word 3) = code (word 0) ^^^ 1 ∧ code (word 7) = code (word 6) ^^^ 1 ∧ code (word 12) = code (word 9) ^^^ 1 ∧ code (word 15) = code (word 13) ^^^ 1 ∧ code (word 8) = code (word 4) ^^^ 1) at neg6
  have neg7 := banFive design (arc16! 0 3) (arc16! 5 7) (arc16! 9 10) (arc16! 13 15) (arc16! 4 8) (by five_edges) (by five_edges) (by decide) (by decide) 
  change ¬ (code (word 3) = code (word 0) ^^^ 1 ∧ code (word 7) = code (word 5) ^^^ 1 ∧ code (word 10) = code (word 9) ^^^ 1 ∧ code (word 15) = code (word 13) ^^^ 1 ∧ code (word 8) = code (word 4) ^^^ 1) at neg7
  have neg8 := banFive design (arc16! 0 3) (arc16! 5 7) (arc16! 9 11) (arc16! 13 15) (arc16! 4 8) (by five_edges) (by five_edges) (by decide) (by decide) 
  change ¬ (code (word 3) = code (word 0) ^^^ 1 ∧ code (word 7) = code (word 5) ^^^ 1 ∧ code (word 11) = code (word 9) ^^^ 1 ∧ code (word 15) = code (word 13) ^^^ 1 ∧ code (word 8) = code (word 4) ^^^ 1) at neg8
  have neg9 := banFive design (arc16! 0 3) (arc16! 5 7) (arc16! 10 12) (arc16! 13 15) (arc16! 4 8) (by five_edges) (by five_edges) (by decide) (by decide) 
  change ¬ (code (word 3) = code (word 0) ^^^ 1 ∧ code (word 7) = code (word 5) ^^^ 1 ∧ code (word 12) = code (word 10) ^^^ 1 ∧ code (word 15) = code (word 13) ^^^ 1 ∧ code (word 8) = code (word 4) ^^^ 1) at neg9
  have neg10 := banFive design (arc16! 0 3) (arc16! 5 7) (arc16! 11 12) (arc16! 13 15) (arc16! 4 8) (by five_edges) (by five_edges) (by decide) (by decide) 
  change ¬ (code (word 3) = code (word 0) ^^^ 1 ∧ code (word 7) = code (word 5) ^^^ 1 ∧ code (word 12) = code (word 11) ^^^ 1 ∧ code (word 15) = code (word 13) ^^^ 1 ∧ code (word 8) = code (word 4) ^^^ 1) at neg10
  have neg11 := banFive design (arc16! 0 3) (arc16! 5 7) (arc16! 10 11) (arc16! 13 15) (arc16! 4 8) (by five_edges) (by five_edges) (by decide) (by decide) 
  change ¬ (code (word 3) = code (word 0) ^^^ 1 ∧ code (word 7) = code (word 5) ^^^ 1 ∧ code (word 11) = code (word 10) ^^^ 1 ∧ code (word 15) = code (word 13) ^^^ 1 ∧ code (word 8) = code (word 4) ^^^ 1) at neg11
  have neg12 := banFive design (arc16! 0 3) (arc16! 5 7) (arc16! 9 12) (arc16! 13 14) (arc16! 4 8) (by five_edges) (by five_edges) (by decide) (by decide) 
  change ¬ (code (word 3) = code (word 0) ^^^ 1 ∧ code (word 7) = code (word 5) ^^^ 1 ∧ code (word 12) = code (word 9) ^^^ 1 ∧ code (word 14) = code (word 13) ^^^ 1 ∧ code (word 8) = code (word 4) ^^^ 1) at neg12
  have neg13 := banFive design (arc16! 0 3) (arc16! 5 7) (arc16! 9 12) (arc16! 14 15) (arc16! 4 8) (by five_edges) (by five_edges) (by decide) (by decide) 
  change ¬ (code (word 3) = code (word 0) ^^^ 1 ∧ code (word 7) = code (word 5) ^^^ 1 ∧ code (word 12) = code (word 9) ^^^ 1 ∧ code (word 15) = code (word 14) ^^^ 1 ∧ code (word 8) = code (word 4) ^^^ 1) at neg13
  have neg14 := banFive design (arc16! 1 11) (arc16! 2 10) (arc16! 4 8) (arc16! 5 7) (arc16! 13 15) (by five_edges) (by five_edges) (by decide) (by decide) 
  change ¬ (code (word 11) = code (word 1) ^^^ 1 ∧ code (word 10) = code (word 2) ^^^ 1 ∧ code (word 8) = code (word 4) ^^^ 1 ∧ code (word 7) = code (word 5) ^^^ 1 ∧ code (word 15) = code (word 13) ^^^ 1) at neg14
  have neg15 := banFive design (arc16! 0 3) (arc16! 4 5) (arc16! 7 8) (arc16! 9 12) (arc16! 13 15) (by five_edges) (by five_edges) (by decide) (by decide) 
  change ¬ (code (word 3) = code (word 0) ^^^ 1 ∧ code (word 5) = code (word 4) ^^^ 1 ∧ code (word 8) = code (word 7) ^^^ 1 ∧ code (word 12) = code (word 9) ^^^ 1 ∧ code (word 15) = code (word 13) ^^^ 1) at neg15
  have neg16 := banFive design (arc16! 0 3) (arc16! 4 8) (arc16! 5 7) (arc16! 9 15) (arc16! 12 13) (by five_edges) (by five_edges) (by decide) (by decide) 
  change ¬ (code (word 3) = code (word 0) ^^^ 1 ∧ code (word 8) = code (word 4) ^^^ 1 ∧ code (word 7) = code (word 5) ^^^ 1 ∧ code (word 15) = code (word 9) ^^^ 1 ∧ code (word 13) = code (word 12) ^^^ 1) at neg16
  have neg17 := banFive design (arc16! 0 15) (arc16! 3 13) (arc16! 4 8) (arc16! 5 7) (arc16! 9 12) (by five_edges) (by five_edges) (by decide) (by decide) 
  change ¬ (code (word 15) = code (word 0) ^^^ 1 ∧ code (word 13) = code (word 3) ^^^ 1 ∧ code (word 8) = code (word 4) ^^^ 1 ∧ code (word 7) = code (word 5) ^^^ 1 ∧ code (word 12) = code (word 9) ^^^ 1) at neg17
  have neg18 := banFive design (arc16! 0 3) (arc16! 4 12) (arc16! 5 7) (arc16! 8 9) (arc16! 13 15) (by five_edges) (by five_edges) (by decide) (by decide) 
  change ¬ (code (word 3) = code (word 0) ^^^ 1 ∧ code (word 12) = code (word 4) ^^^ 1 ∧ code (word 7) = code (word 5) ^^^ 1 ∧ code (word 9) = code (word 8) ^^^ 1 ∧ code (word 15) = code (word 13) ^^^ 1) at neg18
  have neg19 := banFive design (arc16! 0 3) (arc16! 4 15) (arc16! 5 7) (arc16! 8 13) (arc16! 9 12) (by five_edges) (by five_edges) (by decide) (by decide) 
  change ¬ (code (word 3) = code (word 0) ^^^ 1 ∧ code (word 15) = code (word 4) ^^^ 1 ∧ code (word 7) = code (word 5) ^^^ 1 ∧ code (word 13) = code (word 8) ^^^ 1 ∧ code (word 12) = code (word 9) ^^^ 1) at neg19
  have neg20 := banFive design (arc16! 0 8) (arc16! 3 4) (arc16! 5 7) (arc16! 9 12) (arc16! 13 15) (by five_edges) (by five_edges) (by decide) (by decide) 
  change ¬ (code (word 8) = code (word 0) ^^^ 1 ∧ code (word 4) = code (word 3) ^^^ 1 ∧ code (word 7) = code (word 5) ^^^ 1 ∧ code (word 12) = code (word 9) ^^^ 1 ∧ code (word 15) = code (word 13) ^^^ 1) at neg20
  have neg21 := banFive design (arc16! 0 12) (arc16! 3 9) (arc16! 4 8) (arc16! 5 7) (arc16! 13 15) (by five_edges) (by five_edges) (by decide) (by decide) 
  change ¬ (code (word 12) = code (word 0) ^^^ 1 ∧ code (word 9) = code (word 3) ^^^ 1 ∧ code (word 8) = code (word 4) ^^^ 1 ∧ code (word 7) = code (word 5) ^^^ 1 ∧ code (word 15) = code (word 13) ^^^ 1) at neg21
  have neg22 := banFive design (arc16! 1 12) (arc16! 3 11) (arc16! 4 8) (arc16! 5 7) (arc16! 13 15) (by five_edges) (by five_edges) (by decide) (by decide) 
  change ¬ (code (word 12) = code (word 1) ^^^ 1 ∧ code (word 11) = code (word 3) ^^^ 1 ∧ code (word 8) = code (word 4) ^^^ 1 ∧ code (word 7) = code (word 5) ^^^ 1 ∧ code (word 15) = code (word 13) ^^^ 1) at neg22
  have neg23 := banFive design (arc16! 0 11) (arc16! 1 9) (arc16! 4 8) (arc16! 5 7) (arc16! 13 15) (by five_edges) (by five_edges) (by decide) (by decide) 
  change ¬ (code (word 11) = code (word 0) ^^^ 1 ∧ code (word 9) = code (word 1) ^^^ 1 ∧ code (word 8) = code (word 4) ^^^ 1 ∧ code (word 7) = code (word 5) ^^^ 1 ∧ code (word 15) = code (word 13) ^^^ 1) at neg23
  have neg24 := banFive design (arc16! 1 15) (arc16! 3 14) (arc16! 4 8) (arc16! 5 7) (arc16! 9 12) (by five_edges) (by five_edges) (by decide) (by decide) 
  change ¬ (code (word 15) = code (word 1) ^^^ 1 ∧ code (word 14) = code (word 3) ^^^ 1 ∧ code (word 8) = code (word 4) ^^^ 1 ∧ code (word 7) = code (word 5) ^^^ 1 ∧ code (word 12) = code (word 9) ^^^ 1) at neg24
  have neg25 := banFive design (arc16! 0 3) (arc16! 4 8) (arc16! 5 7) (arc16! 10 15) (arc16! 12 14) (by five_edges) (by five_edges) (by decide) (by decide) 
  change ¬ (code (word 3) = code (word 0) ^^^ 1 ∧ code (word 8) = code (word 4) ^^^ 1 ∧ code (word 7) = code (word 5) ^^^ 1 ∧ code (word 15) = code (word 10) ^^^ 1 ∧ code (word 14) = code (word 12) ^^^ 1) at neg25
  have neg26 := banFive design (arc16! 0 3) (arc16! 4 8) (arc16! 5 7) (arc16! 9 14) (arc16! 10 13) (by five_edges) (by five_edges) (by decide) (by decide) 
  change ¬ (code (word 3) = code (word 0) ^^^ 1 ∧ code (word 8) = code (word 4) ^^^ 1 ∧ code (word 7) = code (word 5) ^^^ 1 ∧ code (word 14) = code (word 9) ^^^ 1 ∧ code (word 13) = code (word 10) ^^^ 1) at neg26
  have neg27 := banFive design (arc16! 0 14) (arc16! 1 13) (arc16! 4 8) (arc16! 5 7) (arc16! 9 12) (by five_edges) (by five_edges) (by decide) (by decide) 
  change ¬ (code (word 14) = code (word 0) ^^^ 1 ∧ code (word 13) = code (word 1) ^^^ 1 ∧ code (word 8) = code (word 4) ^^^ 1 ∧ code (word 7) = code (word 5) ^^^ 1 ∧ code (word 12) = code (word 9) ^^^ 1) at neg27
  have neg28 := banFive design (arc16! 1 14) (arc16! 3 10) (arc16! 4 8) (arc16! 5 7) (arc16! 11 13) (by five_edges) (by five_edges) (by decide) (by decide) 
  change ¬ (code (word 14) = code (word 1) ^^^ 1 ∧ code (word 10) = code (word 3) ^^^ 1 ∧ code (word 8) = code (word 4) ^^^ 1 ∧ code (word 7) = code (word 5) ^^^ 1 ∧ code (word 13) = code (word 11) ^^^ 1) at neg28
  have neg29 := banFive design (arc16! 1 15) (arc16! 3 10) (arc16! 4 8) (arc16! 5 7) (arc16! 11 14) (by five_edges) (by five_edges) (by decide) (by decide) 
  change ¬ (code (word 15) = code (word 1) ^^^ 1 ∧ code (word 10) = code (word 3) ^^^ 1 ∧ code (word 8) = code (word 4) ^^^ 1 ∧ code (word 7) = code (word 5) ^^^ 1 ∧ code (word 14) = code (word 11) ^^^ 1) at neg29
  have neg30 := banFive design (arc16! 0 3) (arc16! 5 15) (arc16! 6 14) (arc16! 7 13) (arc16! 9 12) (by five_edges) (by five_edges) (by decide) (by decide) 
  change ¬ (code (word 3) = code (word 0) ^^^ 1 ∧ code (word 15) = code (word 5) ^^^ 1 ∧ code (word 14) = code (word 6) ^^^ 1 ∧ code (word 13) = code (word 7) ^^^ 1 ∧ code (word 12) = code (word 9) ^^^ 1) at neg30
  have neg31 := banFive design (arc16! 1 6) (arc16! 3 5) (arc16! 7 15) (arc16! 8 14) (arc16! 9 12) (by five_edges) (by five_edges) (by decide) (by decide) 
  change ¬ (code (word 6) = code (word 1) ^^^ 1 ∧ code (word 5) = code (word 3) ^^^ 1 ∧ code (word 15) = code (word 7) ^^^ 1 ∧ code (word 14) = code (word 8) ^^^ 1 ∧ code (word 12) = code (word 9) ^^^ 1) at neg31
  have neg32 := banFive design (arc16! 1 5) (arc16! 2 4) (arc16! 6 15) (arc16! 7 14) (arc16! 9 12) (by five_edges) (by five_edges) (by decide) (by decide) 
  change ¬ (code (word 5) = code (word 1) ^^^ 1 ∧ code (word 4) = code (word 2) ^^^ 1 ∧ code (word 15) = code (word 6) ^^^ 1 ∧ code (word 14) = code (word 7) ^^^ 1 ∧ code (word 12) = code (word 9) ^^^ 1) at neg32
  have neg33 := banFive design (arc16! 1 12) (arc16! 2 5) (arc16! 6 11) (arc16! 8 10) (arc16! 13 15) (by five_edges) (by five_edges) (by decide) (by decide) 
  change ¬ (code (word 12) = code (word 1) ^^^ 1 ∧ code (word 5) = code (word 2) ^^^ 1 ∧ code (word 11) = code (word 6) ^^^ 1 ∧ code (word 10) = code (word 8) ^^^ 1 ∧ code (word 15) = code (word 13) ^^^ 1) at neg33
  have neg34 := banFive design (arc16! 1 12) (arc16! 2 6) (arc16! 7 11) (arc16! 8 10) (arc16! 13 15) (by five_edges) (by five_edges) (by decide) (by decide) 
  change ¬ (code (word 12) = code (word 1) ^^^ 1 ∧ code (word 6) = code (word 2) ^^^ 1 ∧ code (word 11) = code (word 7) ^^^ 1 ∧ code (word 10) = code (word 8) ^^^ 1 ∧ code (word 15) = code (word 13) ^^^ 1) at neg34
  have neg35 := banFive design (arc16! 1 12) (arc16! 2 7) (arc16! 4 6) (arc16! 8 11) (arc16! 13 15) (by five_edges) (by five_edges) (by decide) (by decide) 
  change ¬ (code (word 12) = code (word 1) ^^^ 1 ∧ code (word 7) = code (word 2) ^^^ 1 ∧ code (word 6) = code (word 4) ^^^ 1 ∧ code (word 11) = code (word 8) ^^^ 1 ∧ code (word 15) = code (word 13) ^^^ 1) at neg35
  have neg36 := banFive design (arc16! 0 3) (arc16! 6 12) (arc16! 7 11) (arc16! 8 10) (arc16! 13 15) (by five_edges) (by five_edges) (by decide) (by decide) 
  change ¬ (code (word 3) = code (word 0) ^^^ 1 ∧ code (word 12) = code (word 6) ^^^ 1 ∧ code (word 11) = code (word 7) ^^^ 1 ∧ code (word 10) = code (word 8) ^^^ 1 ∧ code (word 15) = code (word 13) ^^^ 1) at neg36
  have neg37 := banFive design (arc16! 0 3) (arc16! 4 6) (arc16! 7 15) (arc16! 8 14) (arc16! 9 12) (by five_edges) (by five_edges) (by decide) (by decide) 
  change ¬ (code (word 3) = code (word 0) ^^^ 1 ∧ code (word 6) = code (word 4) ^^^ 1 ∧ code (word 15) = code (word 7) ^^^ 1 ∧ code (word 14) = code (word 8) ^^^ 1 ∧ code (word 12) = code (word 9) ^^^ 1) at neg37
  have neg38 := banFive design (arc16! 0 3) (arc16! 4 14) (arc16! 5 13) (arc16! 6 8) (arc16! 9 12) (by five_edges) (by five_edges) (by decide) (by decide) 
  change ¬ (code (word 3) = code (word 0) ^^^ 1 ∧ code (word 14) = code (word 4) ^^^ 1 ∧ code (word 13) = code (word 5) ^^^ 1 ∧ code (word 8) = code (word 6) ^^^ 1 ∧ code (word 12) = code (word 9) ^^^ 1) at neg38
  have neg39 := banFive design (arc16! 0 5) (arc16! 1 4) (arc16! 6 8) (arc16! 9 12) (arc16! 13 15) (by five_edges) (by five_edges) (by decide) (by decide) 
  change ¬ (code (word 5) = code (word 0) ^^^ 1 ∧ code (word 4) = code (word 1) ^^^ 1 ∧ code (word 8) = code (word 6) ^^^ 1 ∧ code (word 12) = code (word 9) ^^^ 1 ∧ code (word 15) = code (word 13) ^^^ 1) at neg39
  have neg40 := banFive design (arc16! 0 11) (arc16! 1 5) (arc16! 2 4) (arc16! 6 10) (arc16! 13 15) (by five_edges) (by five_edges) (by decide) (by decide) 
  change ¬ (code (word 11) = code (word 0) ^^^ 1 ∧ code (word 5) = code (word 1) ^^^ 1 ∧ code (word 4) = code (word 2) ^^^ 1 ∧ code (word 10) = code (word 6) ^^^ 1 ∧ code (word 15) = code (word 13) ^^^ 1) at neg40
  have block0 := classify (code (word 0)) (code (word 1)) (code (word 2))
  rw [← pos0] at block0
  obtain ⟨slot0, h0, h1, h2⟩ := block0 (fun test => neg0 ⟨test, pos1, pos2, pos3, pos4⟩) (fun test => neg1 ⟨test, pos1, pos2, pos3, pos4⟩) (fun test => neg2 ⟨test, pos1, pos2, pos3, pos4⟩) (fun test => neg3 ⟨test, pos1, pos2, pos3, pos4⟩) (fun test => neg4 ⟨test, pos1, pos2, pos3, pos4⟩)
  have block1 := FourArm.shortClass (code (word 5)) (code (word 6))
  rw [← pos1] at block1
  obtain ⟨slot1, h5, h6⟩ := block1 (fun test => neg5 ⟨pos0, test, pos2, pos3, pos4⟩) (fun test => neg6 ⟨pos0, test, pos2, pos3, pos4⟩)
  have block2 := classify (code (word 9)) (code (word 10)) (code (word 11))
  rw [← pos2] at block2
  obtain ⟨slot2, h9, h10, h11⟩ := block2 (fun test => neg7 ⟨pos0, pos1, test, pos3, pos4⟩) (fun test => neg8 ⟨pos0, pos1, test, pos3, pos4⟩) (fun test => neg9 ⟨pos0, pos1, test, pos3, pos4⟩) (fun test => neg10 ⟨pos0, pos1, test, pos3, pos4⟩) (fun test => neg11 ⟨pos0, pos1, test, pos3, pos4⟩)
  have block3 := FourArm.shortClass (code (word 13)) (code (word 14))
  rw [← pos3] at block3
  obtain ⟨slot3, h13, h14⟩ := block3 (fun test => neg12 ⟨pos0, pos1, pos2, test, pos4⟩) (fun test => neg13 ⟨pos0, pos1, pos2, test, pos4⟩)
  have clash := residualCover slot0 slot1 slot2 slot3 (code (word 4))
  simp only [pos1,pos4,pos3,h1,h2,h5,h10,h11,h13] at neg14
  simp only [pos0,pos1,pos4,pos2,pos3,h0,h5,h9,h13] at neg15
  simp only [pos0,pos1,pos4,pos2,pos3,h0,h5,h9,h13] at neg16
  simp only [pos0,pos1,pos4,pos2,pos3,h0,h5,h9,h13] at neg17
  simp only [pos0,pos1,pos4,pos2,pos3,h0,h5,h9,h13] at neg18
  simp only [pos0,pos1,pos4,pos2,pos3,h0,h5,h9,h13] at neg19
  simp only [pos0,pos1,pos4,pos2,pos3,h0,h5,h9,h13] at neg20
  simp only [pos0,pos1,pos4,pos2,pos3,h0,h5,h9,h13] at neg21
  simp only [pos0,pos1,pos4,pos2,pos3,h0,h1,h5,h9,h11,h13] at neg22
  simp only [pos1,pos4,pos3,h0,h1,h5,h9,h11,h13] at neg23
  simp only [pos0,pos1,pos4,pos2,pos3,h0,h1,h5,h9,h13,h14] at neg24
  simp only [pos0,pos1,pos4,pos2,pos3,h0,h5,h9,h10,h13,h14] at neg25
  simp only [pos0,pos1,pos4,h0,h5,h9,h10,h13,h14] at neg26
  simp only [pos1,pos4,pos2,h0,h1,h5,h9,h13,h14] at neg27
  simp only [pos0,pos1,pos4,h0,h1,h5,h10,h11,h13,h14] at neg28
  simp only [pos0,pos1,pos4,pos3,h0,h1,h5,h10,h11,h13,h14] at neg29
  simp only [pos0,pos1,pos2,pos3,h0,h5,h6,h9,h13,h14] at neg30
  simp only [pos0,pos1,pos4,pos2,pos3,h0,h1,h5,h6,h9,h13,h14] at neg31
  simp only [pos1,pos2,pos3,h1,h2,h5,h6,h9,h13,h14] at neg32
  simp only [pos4,pos2,pos3,h1,h2,h5,h6,h9,h10,h11,h13] at neg33
  simp only [pos1,pos4,pos2,pos3,h1,h2,h5,h6,h9,h10,h11,h13] at neg34
  simp only [pos1,pos4,pos2,pos3,h1,h2,h5,h6,h9,h11,h13] at neg35
  simp only [pos0,pos1,pos4,pos2,pos3,h0,h5,h6,h9,h10,h11,h13] at neg36
  simp only [pos0,pos1,pos4,pos2,pos3,h0,h5,h6,h9,h13,h14] at neg37
  simp only [pos0,pos4,pos2,h0,h5,h6,h9,h13,h14] at neg38
  simp only [pos4,pos2,pos3,h0,h1,h5,h6,h9,h13] at neg39
  simp only [pos3,h0,h1,h2,h5,h6,h10,h11,h13] at neg40
  rcases clash with hit | hit | hit | hit | hit | hit | hit | hit | hit | hit | hit | hit | hit | hit | hit | hit | hit | hit | hit | hit | hit | hit | hit | hit | hit | hit | hit
  · apply neg14
    simpa only [letterRel] using hit
  · apply neg15
    simpa only [letterRel] using hit
  · apply neg16
    simpa only [letterRel] using hit
  · apply neg17
    simpa only [letterRel] using hit
  · apply neg18
    simpa only [letterRel] using hit
  · apply neg19
    simpa only [letterRel] using hit
  · apply neg20
    simpa only [letterRel] using hit
  · apply neg21
    simpa only [letterRel] using hit
  · apply neg22
    simpa only [letterRel] using hit
  · apply neg23
    simpa only [letterRel] using hit
  · apply neg24
    simpa only [letterRel] using hit
  · apply neg25
    simpa only [letterRel] using hit
  · apply neg26
    simpa only [letterRel] using hit
  · apply neg27
    simpa only [letterRel] using hit
  · apply neg28
    simpa only [letterRel] using hit
  · apply neg29
    simpa only [letterRel] using hit
  · apply neg30
    simpa only [letterRel] using hit
  · apply neg31
    simpa only [letterRel] using hit
  · apply neg32
    simpa only [letterRel] using hit
  · apply neg33
    simpa only [letterRel] using hit
  · apply neg34
    simpa only [letterRel] using hit
  · apply neg35
    simpa only [letterRel] using hit
  · apply neg36
    simpa only [letterRel] using hit
  · apply neg37
    simpa only [letterRel] using hit
  · apply neg38
    simpa only [letterRel] using hit
  · apply neg39
    simpa only [letterRel] using hit
  · apply neg40
    simpa only [letterRel] using hit
theorem eligible_obstruction : MotifFree nestedTarget ∧ IsMaximalHelixRun nestedTarget (arc16! 0 3) 1 ∧ ¬ Designable nestedTarget :=
  ⟨by decide +kernel, by decide +kernel, not_designable⟩
#print axioms eligible_obstruction
end NestedArm
