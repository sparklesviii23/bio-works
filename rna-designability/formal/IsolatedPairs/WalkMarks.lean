import IsolatedPairs.PeriodicSites
import RNA.TiedCompetitor
open RNA RegularFold BigOperators

namespace WalkMatching

variable {q n m : Nat} {G : List (Edge q)} {u v z : Fin q} {c d : Int}

def Walk.marked (W : Walk G n) : Nat :=
  ∑ i : Fin n, if (W.edge i).mark ≠ 0 then 1 else 0

theorem Segment.marked_append (A : Segment G n u v c) (B : Segment G m v z d) :
    (A.append B).walk.marked = A.walk.marked + B.walk.marked := by
  unfold Walk.marked
  rw [Fin.sum_univ_add]
  congr 1
  · apply Finset.sum_congr rfl
    intro i _
    rw [Segment.append_edge_left A B _ (show (Fin.castAdd m i).val < n from i.isLt)]
    rfl
  · apply Finset.sum_congr rfl
    intro i _
    rw [Segment.append_edge_right A B _ (show n ≤ (Fin.natAdd n i).val by
      change n ≤ n+i.val
      omega)]
    have hi : (⟨(Fin.natAdd n i).val-n, by change n+i.val-n < m; have := i.isLt; omega⟩ : Fin m) = i := by
      apply Fin.ext
      change n+i.val-n = i.val
      omega
    rw [hi]

theorem Segment.marked_repeat (A : Segment G n u u c) (k : Nat) :
    (A.repeat k).walk.marked = k*A.walk.marked := by
  induction k with
  | zero => simp [Walk.marked]
  | succ k ih =>
    have eq : (A.repeat (k+1)).walk.marked = ((A.repeat k).append A).walk.marked := by
      unfold Walk.marked
      refine Finset.sum_congr rfl ?_
      intro i _
      rw [Segment.repeat_succ_edge]
      rfl
    rw [eq, Segment.marked_append, ih, Nat.succ_mul]

/-- Every expected endpoint is marked, and the total number of marks equals
the number of endpoints. Thus no extra position, including an epsilon, is
marked. -/
theorem dot_of_marked_count (W : Walk G n) (T : SecondaryStructure n)
    (oriented : ∀ a ∈ T.arcs, Oriented W a)
    (count : W.marked = 2*pairCount T)
    (i : Fin n) (dot : ∀ a ∈ T.arcs, ¬ a.Incident i) : (W.edge i).mark = 0 := by
  let paired := Finset.univ.filter T.positionPaired
  let marked := Finset.univ.filter (fun j => (W.edge j).mark ≠ 0)
  have hc : paired.card = 2*pairCount T := by
    have split := Finset.card_filter_add_card_filter_not (s := (Finset.univ : Finset (Fin n))) T.positionPaired
    change paired.card + (unpairedPositionSet T).card = _ at split
    rw [unpairedPositionSet_card_eq_targetUnpairedCount,Finset.card_univ,Fintype.card_fin] at split
    have other := targetUnpairedCount_add_two_mul_pairCount T
    omega
  have hm : marked.card = 2*pairCount T := by
    rw [← count, Walk.marked]
    exact Finset.card_filter _ _
  have sub : paired ⊆ marked := by
    intro j hj
    obtain ⟨a,ha,hl | hr⟩ := (Finset.mem_filter.mp hj).2
    · exact Finset.mem_filter.mpr ⟨Finset.mem_univ _,by rw [hl,(oriented a ha).1]; decide⟩
    · exact Finset.mem_filter.mpr ⟨Finset.mem_univ _,by rw [hr,(oriented a ha).2]; decide⟩
  have eq := Finset.eq_of_subset_of_card_le sub (by rw [hc,hm])
  by_contra hn
  have hi : i ∈ marked := Finset.mem_filter.mpr ⟨Finset.mem_univ _,hn⟩
  rw [← eq] at hi
  obtain ⟨a,ha,hi⟩ := (Finset.mem_filter.mp hi).2
  exact dot a ha hi

theorem designs_from_marked_count {s : Int} (W : Walk G n) (e : Fin m ↪o Fin n)
    (T : SecondaryStructure m) (codes : ∀ i, (W.edge (e i)).base < 4)
    (targetFits : ∀ a ∈ T.arcs, fits (W.edge (e a.left)) (W.edge (e a.right)))
    (tArc : ∀ a ∈ (T.mapOrderEmbedding e).arcs, Oriented W a)
    (marks : W.marked = 2*pairCount T)
    (balance : s * (pairCount T : Int) + W.prefixCharge n - W.prefixCharge 0 = 0)
    (positive : 0 < s)
    (cap : ∀ {w : V}, Fold G s (W.vertex 0) (W.vertex n) w → w.1 < 0 ∨ w = (0,false)) :
    Designable T := by
  have marks' : W.marked = 2*pairCount (T.mapOrderEmbedding e) := by
    rwa [SecondaryStructure.pairCount_mapOrderEmbedding]
  exact designs_from_codes W e T codes targetFits tArc
    (dot_of_marked_count W _ tArc marks') balance positive cap

end WalkMatching

namespace PeriodicSites

namespace Suffix
open PeriodicWalks.Suffix

theorem marks (m : Nat) : (path m m).walk.marked = 2+12*m := by
  have l : leftTurns.walk.marked = 8 := by decide
  have c : center.walk.marked = 2 := by decide
  have r : rightTurns.walk.marked = 4 := by decide
  have f : closing.walk.marked = 0 := by decide
  simp only [path,WalkMatching.Segment.marked_append,WalkMatching.Segment.marked_repeat,l,c,r,f]
  omega

end Suffix

namespace Prefix
open PeriodicWalks.Prefix

theorem marks (m : Nat) : (path m m).walk.marked = 10+12*m := by
  have o : opening.walk.marked = 6 := by decide
  have l : leftTurns.walk.marked = 8 := by decide
  have c : move.walk.marked = 0 := by decide
  have r : rightTurns.walk.marked = 4 := by decide
  have f : closing.walk.marked = 4 := by decide
  simp only [path,WalkMatching.Segment.marked_append,WalkMatching.Segment.marked_repeat,o,l,c,r,f]
  omega

end Prefix

#print axioms WalkMatching.designs_from_marked_count
#print axioms Prefix.marks
#print axioms Suffix.marks
end PeriodicSites
