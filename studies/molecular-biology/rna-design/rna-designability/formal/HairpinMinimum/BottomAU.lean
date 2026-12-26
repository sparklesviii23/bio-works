import HairpinMinimum.BottomNesting
namespace RNA.Hairpin.Locality.BottomRun

private theorem mate_A (d) (S : SecondaryStructure (7*d+11))
    (legal : Legal 1 (chainMask d) (word d) S) (size : pairCount S = 2*d+3)
    (i : Fin (7*d+11)) (wi : word d i = .A) :
    ∃ (j : Fin (7*d+11)) (a : Arc (7*d+11)), a ∈ S.arcs ∧ word d j = .U ∧
      ((a.left = i ∧ a.right = j) ∨ (a.left = j ∧ a.right = i)) ∧
      (∀ b ∈ S.arcs, Interior b i ↔ Interior b j) := by
  obtain ⟨a,ha,hit⟩ := saturated d S legal.1 size i (.inl wi)
  have cp := legal.1.2 a ha
  have inside (b) (hb : b ∈ S.arcs) : Interior b a.left ↔ Interior b a.right :=
    ⟨fun h => (Segment.inside_arc hb ha h a.incident_left).2,
     fun h => (Segment.inside_arc hb ha h a.incident_right).1⟩
  rcases hit with h|h <;> subst i
  · rw [wi] at cp
    exact ⟨a.right,a,ha,cp,.inl ⟨rfl,rfl⟩,inside⟩
  · rw [wi] at cp
    have u : word d a.left = .U := by revert cp; cases word d a.left <;> decide
    exact ⟨a.left,a,ha,u,.inr ⟨rfl,rfl⟩,fun b hb => (inside b hb).symm⟩

private theorem U_sites (d) (j : Fin (7*d+11)) (h : word d j = .U) :
    (j.val < 5*d ∧ (j.val%5 = 1 ∨ j.val%5 = 4)) ∨
    j.val = 5*d+1 ∨ j.val = 5*d+5 ∨ j.val = 7*d+10 := by
  unfold word at h
  split at h <;> try contradiction
  split at h <;> try contradiction
  split at h <;> first | assumption | contradiction

/-- All short A–U hairpins except the outermost are confined between two
consecutive C–G arcs. The only other local U is backbone-adjacent. -/
theorem middle_AU (d) (hd : 0 < d) (S : SecondaryStructure (7*d+11))
    (legal : Legal 1 (chainMask d) (word d) S) (size : pairCount S = 2*d+3)
    (k : Nat) (hk : k < d) (pos : 0 < k) :
    ∃ a ∈ S.arcs, a.left.val = 5*k+2 ∧ a.right.val = 5*k+4 := by
  let i : Fin (7*d+11) := ⟨5*k+2,by omega⟩
  have wi : word d i = .A := by simp [word,i,show 5*k+2 < 5*d by omega]
  obtain ⟨j,a,ha,wj,ends,region⟩ := mate_A d S legal size i wi
  have us := U_sites _ _ wj
  obtain ⟨b,hb,bl,br⟩ := nested_CG d hd S legal size ⟨k-1,by omega⟩
  obtain ⟨c,hc,cl,cr⟩ := nested_CG d hd S legal size ⟨k,by omega⟩
  simp only [leftC,rightG,show k-1 < d by omega,hk,ite_true] at bl br cl cr
  have inner : Interior b i := by change b.left.val < 5*k+2 ∧ 5*k+2 < b.right.val; omega
  have outer : ¬ Interior c i := by change ¬ (c.left.val < 5*k+2 ∧ 5*k+2 < c.right.val); omega
  have ⟨jl,jr⟩ := (region b hb).mp inner
  have outside := mt (region c hc).mpr outer
  simp only [Interior,Fin.lt_def] at outside
  change b.left.val < j.val at jl
  change j.val < b.right.val at jr
  have sp := legal.1.1 a ha
  rcases ends with ⟨e,f⟩|⟨e,f⟩ <;> rw [e,f] at sp <;> dsimp [i] at sp
  · exact ⟨a,ha,congrArg Fin.val e,(congrArg Fin.val f).trans (by omega)⟩
  · omega

/-- The two outer A sites must split the two admissible exterior U sites.
One of the two assignments crosses. -/
theorem outer_AU (d) (hd : 0 < d) (S : SecondaryStructure (7*d+11))
    (legal : Legal 1 (chainMask d) (word d) S) (size : pairCount S = 2*d+3) :
    (∃ a ∈ S.arcs, a.left.val = 0 ∧ a.right.val = 7*d+10) ∧
    (∃ a ∈ S.arcs, a.left.val = 2 ∧ a.right.val = 4) := by
  obtain ⟨b,hb,bl,br⟩ := nested_CG d hd S legal size ⟨0,by omega⟩
  simp [leftC,rightG,hd] at bl br
  have choices (v : Nat) (hv : v = 0 ∨ v = 2) :
      ∃ a ∈ S.arcs, a.left.val = v ∧ (a.right.val = 4 ∨ a.right.val = 7*d+10) := by
    let i : Fin (7*d+11) := ⟨v,by omega⟩
    have w : word d i = .A := by
      rcases hv with rfl|rfl <;> simp [word,i,show 2 < 5*d by omega]
    obtain ⟨j,a,ha,wj,ends,region⟩ := mate_A d S legal size i w
    have us := U_sites _ _ wj
    have outside : ¬ Interior b j := by
      intro hi
      have := ((region b hb).mpr hi).1
      change b.left.val < v at this
      omega
    change ¬ (b.left.val < j.val ∧ j.val < b.right.val) at outside
    have sp := legal.1.1 a ha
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

#print axioms middle_AU
#print axioms outer_AU
end RNA.Hairpin.Locality.BottomRun
