import HairpinMinimum.SegmentForcing
import Mathlib.Order.Interval.Finset.Nat
namespace RNA.Hairpin.Locality.Height

private theorem index_count (n l r : Nat) (bound : r ≤ n) :
    (Finset.univ.filter (fun i : Fin n => l ≤ i.val ∧ i.val < r)).card = r-l := by
  rw [← Nat.card_Ico l r]
  apply Finset.card_bij (fun i _ => i.val)
  · intro i hi
    exact Finset.mem_Ico.mpr (Finset.mem_filter.mp hi).2
  · intro i _ j _ eq
    exact Fin.ext eq
  · intro j hj
    have mem := Finset.mem_Ico.mp hj
    exact ⟨⟨j,by omega⟩,Finset.mem_filter.mpr ⟨Finset.mem_univ _,mem⟩,rfl⟩

/-- In a noncrossing perfect bipartite matching the interior of every
edge contains equally many sites of the two kinds. Index cuts give the
height equation without materializing a list of backbone charges. -/
theorem rank_equation {n m} {S : SecondaryStructure n}
    (A U : Fin m → Fin n) (incA : StrictMono A) (incU : StrictMono U)
    (uBefore aBefore : Fin m → Nat) (uBound : ∀ i, uBefore i ≤ m) (aBound : ∀ j, aBefore j ≤ m)
    (uCut : ∀ i j, U j < A i ↔ j.val < uBefore i)
    (aCut : ∀ i j, A i < U j ↔ i.val < aBefore j)
    (apart : ∀ i j, A i ≠ U j) (f : Fin m ≃ Fin m)
    (matched : ∀ i, Segment.Partners S (A i) (U (f i))) :
    ∀ i, i.val+(f i).val+1 = uBefore i + aBefore (f i) := by
  classical
  intro i
  obtain ⟨b,hb,ends⟩ := matched i
  have within (t) : Interior b (A t) ↔ Interior b (U (f t)) := by
    obtain ⟨c,hc,e|e⟩ := matched t
    · rcases e with ⟨e,g⟩
      rw [e,g]
      exact ⟨fun h => (Segment.inside_arc hb hc h c.incident_left).2,
        fun h => (Segment.inside_arc hb hc h c.incident_right).1⟩
    · rcases e with ⟨e,g⟩
      rw [e,g]
      exact ⟨fun h => (Segment.inside_arc hb hc h c.incident_right).1,
        fun h => (Segment.inside_arc hb hc h c.incident_left).2⟩
  let X := Finset.univ.filter (fun t => Interior b (A t))
  let Y := Finset.univ.filter (fun t => Interior b (U t))
  have card : X.card = Y.card := by
    apply Finset.card_bij (fun t _ => f t)
    · intro t h
      simpa only [X,Y,Finset.mem_filter,Finset.mem_univ,true_and,← within] using h
    · exact fun _ _ _ _ eq => f.injective eq
    · intro j hj
      refine ⟨f.symm j,?_,f.apply_symm_apply _⟩
      simpa only [X,Y,Finset.mem_filter,Finset.mem_univ,true_and,within,f.apply_symm_apply] using hj
  have uGe (t j) : A t < U j ↔ uBefore t ≤ j.val := by
    rw [← not_lt,← uCut,not_lt]; exact (lt_iff_le_and_ne).trans (and_iff_left (apart t j))
  have aGe (t j) : U j < A t ↔ aBefore j ≤ t.val := by
    rw [← not_lt,← aCut,not_lt]; exact (lt_iff_le_and_ne).trans (and_iff_left (apart t j).symm)
  rcases ends with ⟨e,g⟩|⟨e,g⟩
  · have xeq : X = Finset.univ.filter (fun t : Fin m => i.val+1 ≤ t.val ∧ t.val < aBefore (f i)) := by
      ext t; simp only [Finset.mem_filter,Finset.mem_univ,true_and,X,Interior,← e,← g,incA.lt_iff_lt,aCut,Fin.lt_def,Nat.add_one_le_iff]
    have yeq : Y = Finset.univ.filter (fun t : Fin m => uBefore i ≤ t.val ∧ t.val < (f i).val) := by
      ext t; simp only [Finset.mem_filter,Finset.mem_univ,true_and,Y,Interior,← e,← g,incU.lt_iff_lt,uGe,Fin.lt_def]
    rw [xeq,yeq,index_count _ _ _ (aBound _),index_count _ _ _ (Nat.le_of_lt (f i).isLt)] at card
    have order : A i < U (f i) := e ▸ g ▸ b.ordered
    have := (aCut _ _).mp order
    have := (uGe _ _).mp order
    omega
  · have xeq : X = Finset.univ.filter (fun t : Fin m => aBefore (f i) ≤ t.val ∧ t.val < i.val) := by
      ext t; simp only [Finset.mem_filter,Finset.mem_univ,true_and,X,Interior,← e,← g,incA.lt_iff_lt,aGe,Fin.lt_def]
    have yeq : Y = Finset.univ.filter (fun t : Fin m => (f i).val+1 ≤ t.val ∧ t.val < uBefore i) := by
      ext t; simp only [Finset.mem_filter,Finset.mem_univ,true_and,Y,Interior,← e,← g,incU.lt_iff_lt,uCut,Fin.lt_def,Nat.add_one_le_iff]
    rw [xeq,yeq,index_count _ _ _ (Nat.le_of_lt i.isLt),index_count _ _ _ (uBound _)] at card
    have order : U (f i) < A i := g ▸ e ▸ b.ordered
    have := (uCut _ _).mp order
    have := (aGe _ _).mp order
    omega

#print axioms rank_equation
end RNA.Hairpin.Locality.Height
