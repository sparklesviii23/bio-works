import IsolatedPairs.WalkSegments
open RegularFold
namespace WalkMatching

variable {q n m : Nat} {G : List (Edge q)} {u v z : Fin q} {c d : Int}

theorem Segment.append_edge_left (A : Segment G n u v c) (B : Segment G m v z d)
    (i : Fin (n+m)) (h : i.val < n) :
    (A.append B).walk.edge i = A.walk.edge ⟨i.val,h⟩ := by
  simp [Segment.append,h]

theorem Segment.append_edge_right (A : Segment G n u v c) (B : Segment G m v z d)
    (i : Fin (n+m)) (h : n ≤ i.val) :
    (A.append B).walk.edge i = B.walk.edge ⟨i.val-n,by have := i.isLt; omega⟩ := by
  simp [Segment.append,not_lt.mpr h]

private theorem Segment.cast_edge {n m : Nat} {c d : Int} (hlen : n = m) (hcost : c = d)
    (e : Segment G n u v c = Segment G m u v d) (X : Segment G n u v c) (i : Fin m) :
    (cast e X).walk.edge i = X.walk.edge ⟨i.val,by rw [hlen]; exact i.isLt⟩ := by
  subst m
  subst d
  rfl

theorem Segment.repeat_succ_edge (A : Segment G n u u c) (k : Nat) (i : Fin (n*(k+1))) :
    (A.repeat (k+1)).walk.edge i =
      ((A.repeat k).append A).walk.edge ⟨i.val,by have := i.isLt; simpa [Nat.mul_succ]⟩ := by
  simp only [Segment.repeat]
  exact Segment.cast_edge (Nat.mul_succ n k).symm (by push_cast; ring) _ _ _

theorem Segment.repeat_edge (A : Segment G n u u c) (positive : 0 < n)
    (k : Nat) (i : Fin (n*k)) :
    (A.repeat k).walk.edge i = A.walk.edge ⟨i.val%n,Nat.mod_lt _ positive⟩ := by
  induction k with
  | zero => have := i.isLt; simp at this
  | succ k ih =>
    rw [Segment.repeat_succ_edge]
    have bound : i.val < n*k+n := by have := i.isLt; simpa [Nat.mul_succ]
    by_cases h : i.val < n*k
    · exact (Segment.append_edge_left _ _ _ h).trans (ih ⟨i.val,h⟩)
    · refine (Segment.append_edge_right (A.repeat k) A ⟨i.val,bound⟩ (Nat.le_of_not_gt h)).trans ?_
      congr 1
      apply Fin.ext
      change i.val-n*k = i.val%n
      have low : n*k ≤ i.val := by omega
      have hlt : i.val-n*k < n := by omega
      calc
        i.val-n*k = (i.val-n*k)%n := (Nat.mod_eq_of_lt hlt).symm
        _ = (i.val-n*k+n*k)%n := (Nat.add_mul_mod_self_left _ _ _).symm
        _ = i.val%n := congrArg (· % n) (Nat.sub_add_cancel low)

open RNA

/-- Only codes below four are emitted at actual backbone sites. Epsilon
edges are omitted by the site embedding. -/
def decode (x : Nat) : Nucleotide :=
  match x with | 0 => .A | 1 => .U | 2 => .C | _ => .G

private theorem finite_compatibility (x y : Fin 4) :
    y.val = x.val ^^^ 1 ↔ Compatible (decode x.val) (decode y.val) := by
  revert x y
  decide

theorem fits_iff_compatible {a b : Edge q} (ha : a.base < 4) (hb : b.base < 4) :
    fits a b ↔ Compatible (decode a.base) (decode b.base) := by
  simp only [fits,ha,true_and]
  exact finite_compatibility ⟨a.base,ha⟩ ⟨b.base,hb⟩

/-- A design certificate can use just walk codes and marks, with the
actual sequence decoded automatically at the embedded sites. -/
theorem designs_from_codes {s : Int} (W : Walk G n) (e : Fin m ↪o Fin n)
    (T : SecondaryStructure m) (codes : ∀ i, (W.edge (e i)).base < 4)
    (targetFits : ∀ a ∈ T.arcs, fits (W.edge (e a.left)) (W.edge (e a.right)))
    (tArc : ∀ a ∈ (T.mapOrderEmbedding e).arcs, Oriented W a)
    (tDot : ∀ i, (∀ a ∈ (T.mapOrderEmbedding e).arcs, ¬ a.Incident i) →
      (W.edge i).mark = 0)
    (balance : s * (pairCount T : Int) + W.prefixCharge n - W.prefixCharge 0 = 0)
    (positive : 0 < s)
    (cap : ∀ {w : V}, Fold G s (W.vertex 0) (W.vertex n) w → w.1 < 0 ∨ w = (0,false)) :
    Designable T := by
  refine ⟨fun i => decode (W.edge (e i)).base, designs W e _ T ?_ ?_ tArc tDot balance positive cap⟩
  · intro a ha
    exact (fits_iff_compatible (codes a.left) (codes a.right)).mpr ha
  · intro a ha
    exact (fits_iff_compatible (codes a.left) (codes a.right)).mp (targetFits a ha)

#print axioms Segment.repeat_edge
#print axioms designs_from_codes
end WalkMatching
