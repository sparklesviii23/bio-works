import HairpinMinimum.PlainBottomCG
namespace RNA.Hairpin.Locality.BottomRun
open Hybrid

private theorem plain_sat (d) (S : SecondaryStructure (7*d+11))
    (legal : AdmissibleWord 1 (plainWord d) S) (size : pairCount S = 2*d+3)
    (i : Fin (7*d+11)) (hi : plainWord d i = .A ∨ plainWord d i = .G) :
    ∃ b ∈ S.arcs, b.Incident i := by
  have onSite (j : Fin (7*d+11)) (h : plainWord d j = .A ∨ plainWord d j = .G) :=
    covers_pos d j (h.imp plain_A.mp plain_G.mp)
  have cover (a) (ha : a ∈ S.arcs) : ∃ j, a.Incident (site d j) := by
    have cp := legal.2 a ha
    have side (l r : Nucleotide) (hc : Compatible l r) :
        (l = .A ∨ l = .G) ∨ (r = .A ∨ r = .G) := by revert hc; cases l <;> cases r <;> decide
    rcases side _ _ cp with h|h
    · obtain ⟨j,e⟩ := onSite _ h
      exact ⟨j,.inl e⟩
    · obtain ⟨j,e⟩ := onSite _ h
      exact ⟨j,.inr e⟩
  obtain ⟨idx,inc⟩ := index_by_positions S _ cover size
  obtain ⟨j,rfl⟩ := onSite i hi
  exact ⟨(idx j).val,(idx j).property,inc j⟩

private theorem plain_U_sites (d) (i : Fin (7*d+11)) (u : plainWord d i = .U) :
    (i.val < 5*d ∧ (i.val%5 = 1 ∨ i.val%5 = 3 ∨ i.val%5 = 4)) ∨
    (5*d < i.val ∧ i.val < 5*d+10) ∨ i.val = 7*d+10 := by
  unfold plainWord fillU at u
  split at u
  · rename_i h
    have := (mask_sites _ _).mp h
    omega
  · unfold word at u
    split at u <;> try contradiction
    split at u <;> try contradiction
    split at u <;> first | omega | contradiction

private theorem plain_mate (d) (S : SecondaryStructure (7*d+11))
    (legal : AdmissibleWord 1 (plainWord d) S) (size : pairCount S = 2*d+3)
    (i : Fin (7*d+11)) (wi : plainWord d i = .A) :
    ∃ (j : Fin (7*d+11)) (a : Arc (7*d+11)), a ∈ S.arcs ∧ plainWord d j = .U ∧
      ((a.left = i ∧ a.right = j) ∨ (a.left = j ∧ a.right = i)) ∧
      (∀ b ∈ S.arcs, Interior b i ↔ Interior b j) := by
  obtain ⟨a,ha,hit⟩ := plain_sat d S legal size i (.inl wi)
  have cp := legal.2 a ha
  have inside (b) (hb : b ∈ S.arcs) : Interior b a.left ↔ Interior b a.right :=
    ⟨fun h => (Segment.inside_arc hb ha h a.incident_left).2,
     fun h => (Segment.inside_arc hb ha h a.incident_right).1⟩
  rcases hit with h|h <;> subst i
  · rw [wi] at cp
    exact ⟨a.right,a,ha,cp,.inl ⟨rfl,rfl⟩,inside⟩
  · rw [wi] at cp
    have u : plainWord d a.left = .U := by revert cp; cases plainWord d a.left <;> decide
    exact ⟨a.left,a,ha,u,.inr ⟨rfl,rfl⟩,fun b hb => (inside b hb).symm⟩

/-- All short A–U hairpins except the outermost are confined between two
consecutive C–G arcs. The only other local U is backbone-adjacent. -/
theorem plain_middle (d) (hd : 0 < d) (S : SecondaryStructure (7*d+11))
    (legal : AdmissibleWord 1 (plainWord d) S) (size : pairCount S = 2*d+3)
    (nest : ∀ i, ∃ a ∈ S.arcs, a.left.val = leftC d i ∧ a.right.val = rightG d i)
    (k : Nat) (hk : k < d) (pos : 0 < k) :
    ∃ a ∈ S.arcs, a.left.val = 5*k+2 ∧ a.right.val = 5*k+4 := by
  let i : Fin (7*d+11) := ⟨5*k+2,by omega⟩
  have wi : plainWord d i = .A := by apply plain_A.mpr; simp [word,i,show 5*k+2 < 5*d by omega]
  obtain ⟨j,a,ha,wj,ends,region⟩ := plain_mate d S legal size i wi
  have us := plain_U_sites _ _ wj
  obtain ⟨b,hb,bl,br⟩ := nest ⟨k-1,by omega⟩
  obtain ⟨c,hc,cl,cr⟩ := nest ⟨k,by omega⟩
  simp only [leftC,rightG,show k-1 < d by omega,hk,ite_true] at bl br cl cr
  have inner : Interior b i := by change b.left.val < 5*k+2 ∧ 5*k+2 < b.right.val; omega
  have outer : ¬ Interior c i := by change ¬ (c.left.val < 5*k+2 ∧ 5*k+2 < c.right.val); omega
  have ⟨jl,jr⟩ := (region b hb).mp inner
  have outside := mt (region c hc).mpr outer
  simp only [Interior,Fin.lt_def] at outside
  change b.left.val < j.val at jl
  change j.val < b.right.val at jr
  have sp := legal.1 a ha
  rcases ends with ⟨e,f⟩|⟨e,f⟩ <;> rw [e,f] at sp <;> dsimp [i] at sp
  · exact ⟨a,ha,congrArg Fin.val e,(congrArg Fin.val f).trans (by omega)⟩
  · omega

/-- The two outer A sites must split the two admissible exterior U sites.
One of the two assignments crosses. -/
theorem plain_outer (d) (hd : 0 < d) (S : SecondaryStructure (7*d+11))
    (legal : AdmissibleWord 1 (plainWord d) S) (size : pairCount S = 2*d+3)
    (nest : ∀ i, ∃ a ∈ S.arcs, a.left.val = leftC d i ∧ a.right.val = rightG d i) :
    (∃ a ∈ S.arcs, a.left.val = 0 ∧ a.right.val = 7*d+10) ∧
    (∃ a ∈ S.arcs, a.left.val = 2 ∧ a.right.val = 4) := by
  obtain ⟨b,hb,bl,br⟩ := nest ⟨0,by omega⟩
  simp [leftC,rightG,hd] at bl br
  have choices (v : Nat) (hv : v = 0 ∨ v = 2) :
      ∃ a ∈ S.arcs, a.left.val = v ∧ ((v = 0 ∧ a.right.val = 3) ∨ a.right.val = 4 ∨ a.right.val = 7*d+10) := by
    let i : Fin (7*d+11) := ⟨v,by omega⟩
    have w : plainWord d i = .A := by
      apply plain_A.mpr
      rcases hv with rfl|rfl <;> simp [word,i,show 2 < 5*d by omega]
    obtain ⟨j,a,ha,wj,ends,region⟩ := plain_mate d S legal size i w
    have us := plain_U_sites _ _ wj
    have outside : ¬ Interior b j := by
      intro hi
      have := ((region b hb).mpr hi).1
      change b.left.val < v at this
      omega
    change ¬ (b.left.val < j.val ∧ j.val < b.right.val) at outside
    have sp := legal.1 a ha
    rcases ends with ⟨e,f⟩|⟨e,f⟩ <;> rw [e,f] at sp <;> dsimp [i] at sp
    · exact ⟨a,ha,congrArg Fin.val e,by have := congrArg Fin.val f; omega⟩
    · omega
  obtain ⟨a,ha,al,ar⟩ := choices 0 (.inl rfl)
  obtain ⟨c,hc,cl,cr⟩ := choices 2 (.inr rfl)
  have ne : a.right.val ≠ c.right.val := by
    intro eq
    have same := S.isPartialMatching ha hc ⟨a.right,.inr rfl,.inr (Fin.ext eq)⟩
    subst c
    omega
  have cross := S.isNoncrossing ha hc
  simp only [Arc.Crosses,Fin.lt_def] at cross
  exact ⟨⟨a,ha,al,by omega⟩,⟨c,hc,cl,by omega⟩⟩

#print axioms plain_outer
end RNA.Hairpin.Locality.BottomRun
