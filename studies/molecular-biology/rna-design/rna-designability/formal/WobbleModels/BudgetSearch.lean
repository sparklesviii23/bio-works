import WobbleModels.WeightedTransport
import Mathlib.Algebra.BigOperators.Fin
namespace BudgetSearch
open RNA WeightedGap

/-- Bounded compositions, with unused mass allowed. -/
def vectors (s : Nat) : (k : Nat) → Nat → Finset (Fin k → Fin (s + 1))
  | 0, _ => {Fin.elim0}
  | k+1, fuel =>
    ((Finset.univ : Finset (Fin (s + 1))).filter fun h => h.val ≤ fuel).biUnion fun h =>
      (vectors s k (fuel-h)).image (Fin.cons h)

theorem mem_vectors {s k fuel} (v : Fin k → Fin (s + 1)) :
    v ∈ vectors s k fuel ↔ (∑ i, (v i).val) ≤ fuel := by
  induction k generalizing fuel with
  | zero =>
    simp [vectors, Subsingleton.elim v Fin.elim0]
  | succ k ih =>
    rw [vectors, Fin.sum_univ_succ]
    constructor
    · intro hv
      obtain ⟨h,hh,mem⟩ := Finset.mem_biUnion.mp hv
      obtain ⟨t,ht,rfl⟩ := Finset.mem_image.mp mem
      have hh' := (Finset.mem_filter.mp hh).2
      have ht' := (ih t).mp ht
      simp only [Fin.cons_zero, Fin.cons_succ]
      omega
    · intro hv
      let t := fun i : Fin k => v i.succ
      refine Finset.mem_biUnion.mpr ⟨v 0,Finset.mem_filter.mpr ⟨Finset.mem_univ _,by omega⟩,?_⟩
      refine Finset.mem_image.mpr ⟨t,(ih t).mpr ?_,?_⟩
      · change (∑ i : Fin k, (v i.succ).val) ≤ fuel - (v 0).val
        omega
      · funext i
        refine Fin.cases ?_ (fun _ => ?_) i <;> rfl

private def allArcs (n : Nat) : List (Arc n) :=
  (List.finRange n).flatMap fun i => (List.finRange n).filterMap fun j =>
    if h : i < j then some ⟨i,j,h⟩ else none

private theorem covers {n} (e : Arc n) : e ∈ allArcs n := by
  apply List.mem_flatMap.mpr
  refine ⟨e.left,by simp, List.mem_filterMap.mpr ⟨e.right,by simp,?_⟩⟩
  simp [e.ordered]

private def valid {n} (u : Finset (Arc n)) := IsPartialMatching u ∧ IsNoncrossing u

private instance {n} (u : Finset (Arc n)) : Decidable (valid u) := by
  unfold valid
  infer_instance

-- Every intermediate set already represents a compatible noncrossing matching.
private def grow {n} (w : Sequence n) : List (Arc n) → Finset (Finset (Arc n))
  | [] => {∅}
  | a :: xs =>
    let prev := grow w xs
    if 0 < edge w a then
      prev ∪ ((prev.filter fun t => valid (insert a t)).image (insert a))
    else prev

private theorem grow_spec {n} (w : Sequence n) (xs : List (Arc n)) (u : Finset (Arc n)) :
    u ∈ grow w xs ↔ valid u ∧ ∀ a ∈ u, a ∈ xs ∧ 0 < edge w a := by
  induction xs generalizing u with
  | nil =>
    constructor
    · intro h
      have he : u = ∅ := Finset.mem_singleton.mp h
      subst u
      simp [valid,IsPartialMatching,IsNoncrossing]
    · rintro ⟨_,h⟩
      apply Finset.mem_singleton.mpr
      exact Finset.eq_empty_iff_forall_notMem.mpr fun a ha => List.not_mem_nil (h a ha).1
  | cons a xs ih =>
    have old {t : Finset (Arc n)} (ht : t ∈ grow w xs) :
        valid t ∧ ∀ e ∈ t, e ∈ a :: xs ∧ 0 < edge w e := by
      obtain ⟨v,h⟩ := (ih t).mp ht
      exact ⟨v,fun e he => ⟨List.mem_cons_of_mem _ (h e he).1,(h e he).2⟩⟩
    constructor
    · intro hu
      rw [grow] at hu
      split at hu
      · rename_i pos
        rcases Finset.mem_union.mp hu with hu | hu
        · exact old hu
        obtain ⟨t,ht,rfl⟩ := Finset.mem_image.mp hu
        obtain ⟨mem,hv⟩ := Finset.mem_filter.mp ht
        refine ⟨hv,?_⟩
        intro e he
        rcases Finset.mem_insert.mp he with rfl | he
        · exact ⟨List.mem_cons_self,pos⟩
        · exact (old mem).2 e he
      · exact old hu
    · rintro ⟨hv,hu⟩
      by_cases ha : a ∈ u
      · have pos := (hu a ha).2
        let t := u.erase a
        have sub : t ⊆ u := Finset.erase_subset _ _
        have vt : valid t := ⟨fun {_} hx {_} hy => hv.1 (sub hx) (sub hy),
          fun {_} hx {_} hy => hv.2 (sub hx) (sub hy)⟩
        have mem : t ∈ grow w xs := (ih t).mpr ⟨vt,by
          intro e he
          have hh := hu e (sub he)
          exact ⟨(List.mem_cons.mp hh.1).resolve_left (Finset.mem_erase.mp he).1,hh.2⟩⟩
        have back : insert a t = u := Finset.insert_erase ha
        rw [grow,ite_eq_left pos]
        exact Finset.mem_union_right _ (Finset.mem_image.mpr ⟨t,
          Finset.mem_filter.mpr ⟨mem,back ▸ hv⟩,back⟩)
      · have mem : u ∈ grow w xs := (ih u).mpr ⟨hv,by
          intro e he
          have hh := hu e he
          exact ⟨(List.mem_cons.mp hh.1).resolve_left (fun eq => ha (eq ▸ he)),hh.2⟩⟩
        rw [grow]
        split
        · exact Finset.mem_union_left _ mem
        · exact mem

def folds {n} (w : Sequence n) := grow w (allArcs n)

theorem mem_folds {n} (w : Sequence n) (u : Finset (Arc n)) :
    u ∈ folds w ↔ ∃ R : SecondaryStructure n, R.arcs = u ∧ legal w R := by
  rw [folds,grow_spec]
  constructor
  · rintro ⟨⟨hm,hn⟩,h⟩
    exact ⟨⟨u,hm,hn⟩,rfl,fun a ha => (h a ha).2⟩
  · rintro ⟨R,rfl,h⟩
    exact ⟨⟨R.isPartialMatching,R.isNoncrossing⟩,fun a ha => ⟨covers a,h a ha⟩⟩

end BudgetSearch
