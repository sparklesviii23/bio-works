import IsolatedPairs.WitnessBase
open RNA
namespace Isolated
set_option maxHeartbeats 0
set_option maxRecDepth 8192
theorem residualCover : ∀ one two three : Fin 8,
(letterRel (headCode one) (headCode one ^^^ 1) ∧ letterRel (headCode two) (dotCode three) ∧ letterRel (dotCode two) (headCode three)) ∨
(letterRel (headCode one) (headCode one ^^^ 1) ∧ letterRel (headCode two) (headCode three ^^^ 1) ∧ letterRel (headCode two ^^^ 1) (headCode three)) ∨
(letterRel (headCode one) (headCode one ^^^ 1) ∧ letterRel (dotCode two) (dotCode three) ∧ letterRel (dotCode two) (dotCode three)) ∨
(letterRel (headCode one) (headCode one ^^^ 1) ∧ letterRel (dotCode two) (headCode three ^^^ 1) ∧ letterRel (headCode two ^^^ 1) (dotCode three)) ∨
(letterRel (headCode one) (dotCode two) ∧ letterRel (dotCode one) (headCode two) ∧ letterRel (headCode three) (headCode three ^^^ 1)) ∨
(letterRel (headCode one) (headCode two ^^^ 1) ∧ letterRel (headCode one ^^^ 1) (headCode two) ∧ letterRel (headCode three) (headCode three ^^^ 1)) ∨
(letterRel (headCode one) (dotCode three) ∧ letterRel (dotCode one) (headCode three) ∧ letterRel (headCode two) (headCode two ^^^ 1)) ∨
(letterRel (headCode one) (headCode three ^^^ 1) ∧ letterRel (headCode one ^^^ 1) (headCode three) ∧ letterRel (headCode two) (headCode two ^^^ 1)) ∨
(letterRel (dotCode one) (dotCode two) ∧ letterRel (dotCode one) (dotCode two) ∧ letterRel (headCode three) (headCode three ^^^ 1)) ∨
(letterRel (dotCode one) (dotCode three) ∧ letterRel (dotCode one) (dotCode three) ∧ letterRel (headCode two) (headCode two ^^^ 1)) ∨
(letterRel (dotCode one) (headCode two ^^^ 1) ∧ letterRel (headCode one ^^^ 1) (dotCode two) ∧ letterRel (headCode three) (headCode three ^^^ 1)) ∨
(letterRel (dotCode one) (headCode three ^^^ 1) ∧ letterRel (headCode one ^^^ 1) (dotCode three) ∧ letterRel (headCode two) (headCode two ^^^ 1))
 := by decide
theorem not_designable : ¬ Designable target := by
  rintro ⟨word, design⟩
  have pos0 := (coded _ _).mpr (design.1 (edge! 0 3) (by decide))
  change code (word 3) = code (word 0) ^^^ 1 at pos0
  have pos1 := (coded _ _).mpr (design.1 (edge! 4 7) (by decide))
  change code (word 7) = code (word 4) ^^^ 1 at pos1
  have pos2 := (coded _ _).mpr (design.1 (edge! 8 11) (by decide))
  change code (word 11) = code (word 8) ^^^ 1 at pos2
  have neg0 := ban design (edge! 0 1) (edge! 4 7) (edge! 8 11) (by three_edges) (by three_edges) (by decide) (by decide) 
  change ¬ (code (word 1) = code (word 0) ^^^ 1 ∧ code (word 7) = code (word 4) ^^^ 1 ∧ code (word 11) = code (word 8) ^^^ 1) at neg0
  have neg1 := ban design (edge! 0 2) (edge! 4 7) (edge! 8 11) (by three_edges) (by three_edges) (by decide) (by decide) 
  change ¬ (code (word 2) = code (word 0) ^^^ 1 ∧ code (word 7) = code (word 4) ^^^ 1 ∧ code (word 11) = code (word 8) ^^^ 1) at neg1
  have neg2 := ban design (edge! 0 3) (edge! 4 5) (edge! 8 11) (by three_edges) (by three_edges) (by decide) (by decide) 
  change ¬ (code (word 3) = code (word 0) ^^^ 1 ∧ code (word 5) = code (word 4) ^^^ 1 ∧ code (word 11) = code (word 8) ^^^ 1) at neg2
  have neg3 := ban design (edge! 0 3) (edge! 4 6) (edge! 8 11) (by three_edges) (by three_edges) (by decide) (by decide) 
  change ¬ (code (word 3) = code (word 0) ^^^ 1 ∧ code (word 6) = code (word 4) ^^^ 1 ∧ code (word 11) = code (word 8) ^^^ 1) at neg3
  have neg4 := ban design (edge! 0 3) (edge! 4 7) (edge! 8 9) (by three_edges) (by three_edges) (by decide) (by decide) 
  change ¬ (code (word 3) = code (word 0) ^^^ 1 ∧ code (word 7) = code (word 4) ^^^ 1 ∧ code (word 9) = code (word 8) ^^^ 1) at neg4
  have neg5 := ban design (edge! 0 3) (edge! 4 7) (edge! 8 10) (by three_edges) (by three_edges) (by decide) (by decide) 
  change ¬ (code (word 3) = code (word 0) ^^^ 1 ∧ code (word 7) = code (word 4) ^^^ 1 ∧ code (word 10) = code (word 8) ^^^ 1) at neg5
  have neg6 := ban design (edge! 0 3) (edge! 4 7) (edge! 9 10) (by three_edges) (by three_edges) (by decide) (by decide) 
  change ¬ (code (word 3) = code (word 0) ^^^ 1 ∧ code (word 7) = code (word 4) ^^^ 1 ∧ code (word 10) = code (word 9) ^^^ 1) at neg6
  have neg7 := ban design (edge! 0 3) (edge! 4 7) (edge! 9 11) (by three_edges) (by three_edges) (by decide) (by decide) 
  change ¬ (code (word 3) = code (word 0) ^^^ 1 ∧ code (word 7) = code (word 4) ^^^ 1 ∧ code (word 11) = code (word 9) ^^^ 1) at neg7
  have neg8 := ban design (edge! 0 3) (edge! 4 7) (edge! 10 11) (by three_edges) (by three_edges) (by decide) (by decide) 
  change ¬ (code (word 3) = code (word 0) ^^^ 1 ∧ code (word 7) = code (word 4) ^^^ 1 ∧ code (word 11) = code (word 10) ^^^ 1) at neg8
  have neg9 := ban design (edge! 0 3) (edge! 4 9) (edge! 6 8) (by three_edges) (by three_edges) (by decide) (by decide) 
  change ¬ (code (word 3) = code (word 0) ^^^ 1 ∧ code (word 9) = code (word 4) ^^^ 1 ∧ code (word 8) = code (word 6) ^^^ 1) at neg9
  have neg10 := ban design (edge! 0 3) (edge! 4 11) (edge! 7 8) (by three_edges) (by three_edges) (by decide) (by decide) 
  change ¬ (code (word 3) = code (word 0) ^^^ 1 ∧ code (word 11) = code (word 4) ^^^ 1 ∧ code (word 8) = code (word 7) ^^^ 1) at neg10
  have neg11 := ban design (edge! 0 3) (edge! 5 6) (edge! 8 11) (by three_edges) (by three_edges) (by decide) (by decide) 
  change ¬ (code (word 3) = code (word 0) ^^^ 1 ∧ code (word 6) = code (word 5) ^^^ 1 ∧ code (word 11) = code (word 8) ^^^ 1) at neg11
  have neg12 := ban design (edge! 0 3) (edge! 5 7) (edge! 8 11) (by three_edges) (by three_edges) (by decide) (by decide) 
  change ¬ (code (word 3) = code (word 0) ^^^ 1 ∧ code (word 7) = code (word 5) ^^^ 1 ∧ code (word 11) = code (word 8) ^^^ 1) at neg12
  have neg13 := ban design (edge! 0 3) (edge! 5 10) (edge! 6 9) (by three_edges) (by three_edges) (by decide) (by decide) 
  change ¬ (code (word 3) = code (word 0) ^^^ 1 ∧ code (word 10) = code (word 5) ^^^ 1 ∧ code (word 9) = code (word 6) ^^^ 1) at neg13
  have neg14 := ban design (edge! 0 3) (edge! 6 7) (edge! 8 11) (by three_edges) (by three_edges) (by decide) (by decide) 
  change ¬ (code (word 3) = code (word 0) ^^^ 1 ∧ code (word 7) = code (word 6) ^^^ 1 ∧ code (word 11) = code (word 8) ^^^ 1) at neg14
  have neg15 := ban design (edge! 0 3) (edge! 6 11) (edge! 7 9) (by three_edges) (by three_edges) (by decide) (by decide) 
  change ¬ (code (word 3) = code (word 0) ^^^ 1 ∧ code (word 11) = code (word 6) ^^^ 1 ∧ code (word 9) = code (word 7) ^^^ 1) at neg15
  have neg16 := ban design (edge! 0 5) (edge! 2 4) (edge! 8 11) (by three_edges) (by three_edges) (by decide) (by decide) 
  change ¬ (code (word 5) = code (word 0) ^^^ 1 ∧ code (word 4) = code (word 2) ^^^ 1 ∧ code (word 11) = code (word 8) ^^^ 1) at neg16
  have neg17 := ban design (edge! 0 7) (edge! 3 4) (edge! 8 11) (by three_edges) (by three_edges) (by decide) (by decide) 
  change ¬ (code (word 7) = code (word 0) ^^^ 1 ∧ code (word 4) = code (word 3) ^^^ 1 ∧ code (word 11) = code (word 8) ^^^ 1) at neg17
  have neg18 := ban design (edge! 0 9) (edge! 2 8) (edge! 4 7) (by three_edges) (by three_edges) (by decide) (by decide) 
  change ¬ (code (word 9) = code (word 0) ^^^ 1 ∧ code (word 8) = code (word 2) ^^^ 1 ∧ code (word 7) = code (word 4) ^^^ 1) at neg18
  have neg19 := ban design (edge! 0 11) (edge! 3 8) (edge! 4 7) (by three_edges) (by three_edges) (by decide) (by decide) 
  change ¬ (code (word 11) = code (word 0) ^^^ 1 ∧ code (word 8) = code (word 3) ^^^ 1 ∧ code (word 7) = code (word 4) ^^^ 1) at neg19
  have neg20 := ban design (edge! 1 2) (edge! 4 7) (edge! 8 11) (by three_edges) (by three_edges) (by decide) (by decide) 
  change ¬ (code (word 2) = code (word 1) ^^^ 1 ∧ code (word 7) = code (word 4) ^^^ 1 ∧ code (word 11) = code (word 8) ^^^ 1) at neg20
  have neg21 := ban design (edge! 1 3) (edge! 4 7) (edge! 8 11) (by three_edges) (by three_edges) (by decide) (by decide) 
  change ¬ (code (word 3) = code (word 1) ^^^ 1 ∧ code (word 7) = code (word 4) ^^^ 1 ∧ code (word 11) = code (word 8) ^^^ 1) at neg21
  have neg22 := ban design (edge! 1 6) (edge! 2 5) (edge! 8 11) (by three_edges) (by three_edges) (by decide) (by decide) 
  change ¬ (code (word 6) = code (word 1) ^^^ 1 ∧ code (word 5) = code (word 2) ^^^ 1 ∧ code (word 11) = code (word 8) ^^^ 1) at neg22
  have neg23 := ban design (edge! 1 10) (edge! 2 9) (edge! 4 7) (by three_edges) (by three_edges) (by decide) (by decide) 
  change ¬ (code (word 10) = code (word 1) ^^^ 1 ∧ code (word 9) = code (word 2) ^^^ 1 ∧ code (word 7) = code (word 4) ^^^ 1) at neg23
  have neg24 := ban design (edge! 2 3) (edge! 4 7) (edge! 8 11) (by three_edges) (by three_edges) (by decide) (by decide) 
  change ¬ (code (word 3) = code (word 2) ^^^ 1 ∧ code (word 7) = code (word 4) ^^^ 1 ∧ code (word 11) = code (word 8) ^^^ 1) at neg24
  have neg25 := ban design (edge! 2 7) (edge! 3 5) (edge! 8 11) (by three_edges) (by three_edges) (by decide) (by decide) 
  change ¬ (code (word 7) = code (word 2) ^^^ 1 ∧ code (word 5) = code (word 3) ^^^ 1 ∧ code (word 11) = code (word 8) ^^^ 1) at neg25
  have neg26 := ban design (edge! 2 11) (edge! 3 9) (edge! 4 7) (by three_edges) (by three_edges) (by decide) (by decide) 
  change ¬ (code (word 11) = code (word 2) ^^^ 1 ∧ code (word 9) = code (word 3) ^^^ 1 ∧ code (word 7) = code (word 4) ^^^ 1) at neg26
  have block0 := classify (code (word 0)) (code (word 1)) (code (word 2))
  rw [← pos0] at block0
  obtain ⟨slot0, h0, h1, h2⟩ := block0 (fun test => neg0 ⟨test, pos1, pos2⟩) (fun test => neg1 ⟨test, pos1, pos2⟩) (fun test => neg21 ⟨test, pos1, pos2⟩) (fun test => neg24 ⟨test, pos1, pos2⟩) (fun test => neg20 ⟨test, pos1, pos2⟩)
  have block1 := classify (code (word 4)) (code (word 5)) (code (word 6))
  rw [← pos1] at block1
  obtain ⟨slot1, h4, h5, h6⟩ := block1 (fun test => neg2 ⟨pos0, test, pos2⟩) (fun test => neg3 ⟨pos0, test, pos2⟩) (fun test => neg12 ⟨pos0, test, pos2⟩) (fun test => neg14 ⟨pos0, test, pos2⟩) (fun test => neg11 ⟨pos0, test, pos2⟩)
  have block2 := classify (code (word 8)) (code (word 9)) (code (word 10))
  rw [← pos2] at block2
  obtain ⟨slot2, h8, h9, h10⟩ := block2 (fun test => neg4 ⟨pos0, pos1, test⟩) (fun test => neg5 ⟨pos0, pos1, test⟩) (fun test => neg7 ⟨pos0, pos1, test⟩) (fun test => neg8 ⟨pos0, pos1, test⟩) (fun test => neg6 ⟨pos0, pos1, test⟩)
  have clash := residualCover slot0 slot1 slot2
  simp only [pos0,h0,h4,h6,h8,h9] at neg9
  simp only [pos0,pos1,pos2,h0,h4,h8] at neg10
  simp only [pos0,h0,h5,h6,h9,h10] at neg13
  simp only [pos0,pos1,pos2,h0,h4,h6,h8,h9] at neg15
  simp only [pos2,h0,h2,h4,h5,h8] at neg16
  simp only [pos0,pos1,pos2,h0,h4,h8] at neg17
  simp only [pos1,h0,h2,h4,h8,h9] at neg18
  simp only [pos0,pos1,pos2,h0,h4,h8] at neg19
  simp only [pos2,h1,h2,h5,h6,h8] at neg22
  simp only [pos1,h1,h2,h4,h9,h10] at neg23
  simp only [pos0,pos1,pos2,h0,h2,h4,h5,h8] at neg25
  simp only [pos0,pos1,pos2,h0,h2,h4,h8,h9] at neg26
  rcases clash with hit | hit | hit | hit | hit | hit | hit | hit | hit | hit | hit | hit
  · apply neg9
    simpa only [letterRel] using hit
  · apply neg10
    simpa only [letterRel] using hit
  · apply neg13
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
  · apply neg22
    simpa only [letterRel] using hit
  · apply neg23
    simpa only [letterRel] using hit
  · apply neg25
    simpa only [letterRel] using hit
  · apply neg26
    simpa only [letterRel] using hit
#print axioms not_designable
end Isolated
