import RNA.Structure
import Mathlib.Algebra.BigOperators.Ring.Finset
open RNA
open scoped BigOperators
namespace IntervalBound
variable {n : Nat}

def weight (T : SecondaryStructure n) (a : Arc n) : Nat :=
  (n+1) + if a ∈ T.arcs then 0 else 1

structure Bounds (w : Sequence n) (T : SecondaryStructure n) (F : Nat → Nat → Nat) : Prop where
  skip : ∀ l r : Fin n, l ≤ r → F l r ≤ F l (r.val+1)
  take : ∀ (l : Fin n) (a : Arc n), l ≤ a.left → Compatible (w a.left) (w a.right) →
    F l a.left + F (a.left.val+1) a.right + weight T a ≤ F l (a.right.val+1)

theorem upper {w : Sequence n} {T : SecondaryStructure n} {F : Nat → Nat → Nat}
    (bounds : Bounds w T F) (R : SecondaryStructure n) (fits : StructureCompatible w R)
    (r : Nat) (hr : r ≤ n) (l : Nat) (P : Finset (Arc n)) (sub : P ⊆ R.arcs)
    (inside : ∀ a ∈ P, l ≤ a.left.val ∧ a.right.val < r) :
    ∑ a ∈ P, weight T a ≤ F l r := by
  induction r using Nat.strong_induction_on generalizing l P with
  | h r ih =>
    cases r with
    | zero =>
      have empty : P = ∅ := Finset.eq_empty_iff_forall_notMem.mpr fun a h => by
        have := (inside a h).2
        omega
      simp [empty]
    | succ r =>
      by_cases nonemp : P.Nonempty
      · obtain ⟨first,hfirst⟩ := nonemp
        have low := (inside first hfirst).1
        have high := (inside first hfirst).2
        have ord := first.ordered
        have hl : l ≤ r := by omega
        let start : Fin n := ⟨l,by omega⟩
        by_cases existsEnd : ∃ a ∈ P, a.right.val = r
        · obtain ⟨a,ha,ends⟩ := existsEnd
          let Q := P.erase a
          let L := Q.filter (fun b => b.right < a.left)
          let I := Q.filter (fun b => ¬ b.right < a.left)
          have qmem {b : Arc n} (hb : b ∈ Q) := Finset.mem_erase.mp hb
          have apart {b : Arc n} (hb : b ∈ Q) :
              b.left ≠ a.left ∧ b.right ≠ a.left ∧ b.right ≠ a.right := by
            have distinct := (qmem hb).1
            have match_ := R.isPartialMatching (sub (qmem hb).2) (sub ha)
            exact ⟨fun h => distinct (match_ ⟨_,Or.inl rfl,Or.inl h⟩),
                   fun h => distinct (match_ ⟨_,Or.inr rfl,Or.inl h⟩),
                   fun h => distinct (match_ ⟨_,Or.inr rfl,Or.inr h⟩)⟩
          have pleft : ∀ b ∈ L, l ≤ b.left.val ∧ b.right.val < a.left.val := by
            intro b hb
            exact ⟨(inside b (qmem (Finset.mem_filter.mp hb).1).2).1,(Finset.mem_filter.mp hb).2⟩
          have inner : ∀ b ∈ I, a.left.val+1 ≤ b.left.val ∧ b.right.val < r := by
            intro b hb
            obtain ⟨hq,hright⟩ := Finset.mem_filter.mp hb
            obtain ⟨bl,br,be⟩ := apart hq
            have bend := (inside b (qmem hq).2).2
            have rightLt : b.right < a.right := by
              apply lt_of_le_of_ne _ be
              change b.right.val ≤ a.right.val
              omega
            have nc := R.isNoncrossing (sub (qmem hq).2) (sub ha)
            have leftGt : a.left < b.left := by
              by_contra hn
              have before := lt_of_le_of_ne (le_of_not_gt hn) bl
              exact nc (Or.inl ⟨before,lt_of_le_of_ne (le_of_not_gt hright) (Ne.symm br),rightLt⟩)
            exact ⟨leftGt,by change b.right.val < a.right.val at rightLt; omega⟩
          have splitSum := Finset.sum_filter_add_sum_filter_not Q (fun b => b.right < a.left) (weight T)
          have restore := Finset.sum_erase_add _ (weight T) ha
          have add := bounds.take start a (inside a ha).1 (fits a (sub ha))
          change F l a.left + F (a.left.val+1) a.right + weight T a ≤ F l (a.right.val+1) at add
          rw [ends] at add
          have ri := ih r (by omega) (by omega) (a.left.val+1) I (fun _ h => sub (qmem (Finset.mem_filter.mp h).1).2) inner
          have li := ih a.left.val (by have := a.ordered; omega) (by omega) l L (fun _ h => sub (qmem (Finset.mem_filter.mp h).1).2) pleft
          change (∑ b ∈ L, weight T b) + (∑ b ∈ I, weight T b) = ∑ b ∈ Q, weight T b at splitSum
          change (∑ b ∈ Q, weight T b) + weight T a = ∑ b ∈ P, weight T b at restore
          omega
        · have lim := ih r (by omega) (by omega) l P sub (fun b hb => ⟨(inside b hb).1, by
            have bound := (inside b hb).2
            have neq : b.right.val ≠ r := fun eq => existsEnd ⟨b,hb,eq⟩
            omega⟩)
          exact lim.trans (bounds.skip start ⟨r,by omega⟩ hl)
      · simp [Finset.not_nonempty_iff_eq_empty.mp nonemp]

theorem designs {w : Sequence n} {T : SecondaryStructure n} {F : Nat → Nat → Nat}
    (bounds : Bounds w T F) (fits : StructureCompatible w T)
    (limit : F 0 n ≤ pairCount T * (n+1)) : UniqueDesigns w T := by
  refine ⟨fits, ?_⟩
  intro R comp diff
  have bound := (upper bounds R comp n (by omega) 0 R.arcs (fun _ h => h)
    (fun a _ => ⟨Nat.zero_le _,a.right.isLt⟩)).trans limit
  have sumEq : (∑ a ∈ R.arcs, weight T a) =
      pairCount R * (n+1) + (R.arcs \ T.arcs).card := by
    have boole (a : Arc n) : (if a ∈ T.arcs then 0 else 1 : Nat) = (if a ∉ T.arcs then 1 else 0) := by split <;> simp_all
    have cnt : (∑ a ∈ R.arcs, (if a ∈ T.arcs then 0 else 1 : Nat)) = (R.arcs \ T.arcs).card := calc
      _ = ∑ a ∈ R.arcs, (if a ∉ T.arcs then 1 else 0 : Nat) :=
        Finset.sum_congr rfl (fun a _ => boole a)
      _ = _ := by rw [Finset.sum_boole, Finset.sdiff_eq_filter]; rfl
    unfold weight
    rw [Finset.sum_add_distrib,cnt]
    simp [pairCount, Nat.mul_add]
  rw [sumEq] at bound
  by_contra hn
  have le : pairCount T ≤ pairCount R := Nat.le_of_not_gt hn
  have prod := Nat.mul_le_mul_right (n+1) le
  have empty : R.arcs \ T.arcs = ∅ := Finset.card_eq_zero.mp (by omega)
  have incl : R.arcs ⊆ T.arcs := Finset.sdiff_eq_empty_iff_subset.mp empty
  exact diff (SecondaryStructure.ext (Finset.eq_of_subset_of_card_le incl le))

#print axioms designs
end IntervalBound
