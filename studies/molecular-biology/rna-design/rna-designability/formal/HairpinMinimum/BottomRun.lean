import HairpinMinimum.SegmentForcing
import HairpinMinimum.MarkedFace
namespace RNA.Hairpin.Locality.BottomRun
/-- Bottom-chain word on its physical backbone. Blocked sites are assigned
C. The intended target is M^d[C] and the threshold is one. -/
def word (d : Nat) : Sequence (7*d+11) := fun i =>
  if i.val = 0 ∨ (i.val < 5*d ∧ i.val%5 = 2) then .A
  else if i.val = 5*d+4 ∨ i.val = 5*d+7 ∨
      (5*d+10 ≤ i.val ∧ i.val < 7*d+10 ∧ i.val%2 = (5*d+10)%2) then .G
  else if (i.val < 5*d ∧ (i.val%5 = 1 ∨ i.val%5 = 4)) ∨
      i.val = 5*d+1 ∨ i.val = 5*d+5 ∨ i.val = 7*d+10 then .U
  else .C

def site (d) (j : Fin (2*d+3)) : Fin (7*d+11) :=
  ⟨if j.val = 0 then 0 else if j.val ≤ d then 5*(j.val-1)+2
    else if j.val = d+1 then 5*d+4 else if j.val = d+2 then 5*d+7
    else 5*d+10+2*(j.val-(d+3)),by
      have := j.isLt
      split <;> (try split) <;> (try split) <;> (try split) <;> omega⟩

theorem covers_pos (d) (i : Fin (7*d+11)) (h : word d i = .A ∨ word d i = .G) :
    ∃ j, site d j = i := by
  by_cases a : i.val = 0 ∨ (i.val < 5*d ∧ i.val%5 = 2)
  · rcases a with z | ⟨lt,rem⟩
    · exact ⟨⟨0,by omega⟩,Fin.ext (by simpa [site] using z.symm)⟩
    · let j : Fin (2*d+3) := ⟨i.val/5+1,by omega⟩
      refine ⟨j,Fin.ext ?_⟩
      simp [site,j,show i.val/5+1 ≤ d by omega]
      omega
  · have g : i.val = 5*d+4 ∨ i.val = 5*d+7 ∨
        (5*d+10 ≤ i.val ∧ i.val < 7*d+10 ∧ i.val%2 = (5*d+10)%2) := by
      by_contra ng
      simp only [word,ite_eq_right a,ite_eq_right ng] at h
      split at h <;> simp at h
    rcases g with h4|h7|⟨hl,hr,p⟩
    · refine ⟨⟨d+1,by omega⟩,Fin.ext ?_⟩
      simpa [site,show ¬d+1 ≤ d by omega] using h4.symm
    · refine ⟨⟨d+2,by omega⟩,Fin.ext ?_⟩
      simpa [site,show ¬d+2 ≤ d by omega] using h7.symm
    · let q := i.val-(5*d+10)
      let j : Fin (2*d+3) := ⟨d+3+q/2,by dsimp [q]; omega⟩
      refine ⟨j,Fin.ext ?_⟩
      change (if d+3+q/2 = 0 then _ else _) = _
      simp [j,show ¬d+3+q/2 ≤ d by omega,show d+3+q/2 ≠ d+1 by omega,show d+3+q/2 ≠ d+2 by omega]
      dsimp [q]
      omega

private theorem in_run (d) (i : Fin (7*d+11)) (hl : 5*d+10 ≤ i.val) (hr : i.val < 7*d+10) :
    word d i = if i.val%2 = (5*d+10)%2 then .G else .C := by
  simp [word,show i.val ≠ 0 by omega, show ¬i.val < 5*d by omega,
    show i.val ≠ 5*d+4 by omega,show i.val ≠ 5*d+7 by omega,hl,hr,
    show i.val ≠ 5*d+1 by omega,show i.val ≠ 5*d+5 by omega,show i.val ≠ 7*d+10 by omega]

private theorem position_cover (d) (S : SecondaryStructure (7*d+11)) (legal : AdmissibleWord 1 (word d) S) :
    ∀ a ∈ S.arcs, ∃ j, a.Incident (site d j) := by
  intro a ha
  have comp := legal.2 a ha
  have side (l r : Nucleotide) (hc : Compatible l r) :
      (l = .A ∨ l = .G) ∨ (r = .A ∨ r = .G) := by revert hc; cases l <;> cases r <;> decide
  rcases side _ _ comp with l | r
  · obtain ⟨j,hj⟩ := covers_pos _ _ l
    exact ⟨j,hj.symm ▸ a.incident_left⟩
  · obtain ⟨j,hj⟩ := covers_pos _ _ r
    exact ⟨j,hj.symm ▸ a.incident_right⟩

theorem score_bound (d) (S : SecondaryStructure (7*d+11)) (legal : AdmissibleWord 1 (word d) S) :
    pairCount S ≤ 2*d+3 := by
  classical
  choose f hit using fun a : ↥S.arcs => position_cover d S legal a.val a.property
  have inj : Function.Injective f := by
    intro a b eq
    exact Subtype.ext (S.isPartialMatching a.property b.property ⟨_,hit a,eq.symm ▸ hit b⟩)
  have bound := Fintype.card_le_of_injective f inj
  rw [Fintype.card_coe,Fintype.card_fin] at bound
  exact bound

theorem saturated (d) (S : SecondaryStructure (7*d+11)) (legal : AdmissibleWord 1 (word d) S)
    (size : pairCount S = 2*d+3) (i : Fin (7*d+11)) (hi : word d i = .A ∨ word d i = .G) :
    ∃ b ∈ S.arcs, b.Incident i := by
  obtain ⟨idx,inc⟩ := index_by_positions S (site d) (position_cover d S legal) size
  obtain ⟨j,rfl⟩ := covers_pos _ _ hi
  exact ⟨(idx j).val,(idx j).property,inc j⟩

/-- Every compatible full-score rival on the bottom-chain candidate word
must export all G partners from its alternating right run. This applies
already with every backbone site available to competitors. -/
theorem right_run (d) (S : SecondaryStructure (7*d+11)) (legal : AdmissibleWord 1 (word d) S)
    (size : pairCount S = 2*d+3) : ∀ a ∈ S.arcs, 5*d+10 ≤ a.left.val →
      a.right.val < 7*d+10 → False := by
  apply Segment.alternating_run (θ := 1) (by decide) legal.1 (phase := 5*d+10)
  · intro a ha hl hr same
    have lt : a.left.val < a.right.val := a.ordered
    have hc := legal.2 a ha
    rw [in_run _ _ hl (by omega),in_run _ _ (by omega) hr,same] at hc
    split at hc <;> contradiction
  · intro i hl hr par
    have gu : word d i = .G := by simp [in_run _ _ hl hr,par]
    exact saturated d S legal size i (.inr gu)

#print axioms right_run
end RNA.Hairpin.Locality.BottomRun
