import WobbleModels.G1InflationTransfer
import WobbleModels.G1Chart
namespace SixPair.Inflation
open RNA

variable {n : Nat}

private def apart (b a : Arc n) : Prop := ¬ b.ShareEndpoint a ∧ ¬ b.Crosses a

private instance (b a : Arc n) : Decidable (apart b a) := by
  have eq : b.ShareEndpoint a ↔ a.Incident b.left ∨ a.Incident b.right := by
    constructor
    · rintro ⟨p,h,q⟩
      rcases h with rfl | rfl
      · exact Or.inl q
      · exact Or.inr q
    · rintro (h|h)
      · exact ⟨_,b.incident_left,h⟩
      · exact ⟨_,b.incident_right,h⟩
  exact decidable_of_iff (¬ (a.Incident b.left ∨ a.Incident b.right) ∧ ¬ b.Crosses a)
    (and_congr (not_congr eq.symm) Iff.rfl)

private def insertArc (S : SecondaryStructure n) (a : Arc n) : SecondaryStructure n where
  arcs := insert a (S.arcs.filter fun b => apart b a)
  isPartialMatching := by
    intro x hx y hy share
    rcases Finset.mem_insert.mp hx with rfl | hx <;> rcases Finset.mem_insert.mp hy with rfl | hy
    · rfl
    · exact False.elim ((Finset.mem_filter.mp hy).2.1 (Arc.shareEndpoint_symm.mp share))
    · exact False.elim ((Finset.mem_filter.mp hx).2.1 share)
    · exact S.isPartialMatching (Finset.mem_filter.mp hx).1 (Finset.mem_filter.mp hy).1 share
  isNoncrossing := by
    intro x hx y hy
    rcases Finset.mem_insert.mp hx with rfl | hx <;> rcases Finset.mem_insert.mp hy with rfl | hy
    · exact Arc.not_crosses_self _
    · exact fun h => (Finset.mem_filter.mp hy).2.2 (Arc.crosses_symm.mp h)
    · exact (Finset.mem_filter.mp hx).2.2
    · exact S.isNoncrossing (Finset.mem_filter.mp hx).1 (Finset.mem_filter.mp hy).1

private def rebuild (T : SecondaryStructure n) (row : List (Ends n)) : SecondaryStructure n :=
  row.foldr (fun p s => match Chart.arc? p with
    | none => s
    | some a => insertArc s a) T

private theorem oriented {p : Ends n} {a : Arc n} (h : Chart.arc? p = some a) :
    (a.left,a.right) = p ∨ (a.right,a.left) = p := by
  unfold Chart.arc? at h
  split at h
  · cases h; exact Or.inl rfl
  · split at h
    · cases h; exact Or.inr rfl
    · contradiction

private theorem cover (T : SecondaryStructure n) (row : List (Ends n)) (a : Arc n)
    (fresh : a ∉ T.arcs) (mem : a ∈ (rebuild T row).arcs) :
    (a.left,a.right) ∈ row ∨ (a.right,a.left) ∈ row := by
  induction row with
  | nil => exact False.elim (fresh mem)
  | cons p tail ih =>
    simp only [rebuild, List.foldr_cons] at mem
    cases h : Chart.arc? p with
    | none =>
      rw [h] at mem
      exact (ih mem).imp (List.mem_cons_of_mem _) (List.mem_cons_of_mem _)
    | some b =>
      rw [h] at mem
      rcases Finset.mem_insert.mp mem with rfl | kept
      · rcases oriented h with eq | eq
        · exact Or.inl (List.mem_cons.mpr (.inl eq))
        · exact Or.inr (List.mem_cons.mpr (.inl eq))
      · exact (ih (Finset.mem_filter.mp kept).1).imp (List.mem_cons_of_mem _) (List.mem_cons_of_mem _)

def barrierOK (T : SecondaryStructure n) (row : List (Ends n)) : Bool :=
  let R := rebuild T row
  decide (T.arcs.card ≤ R.arcs.card) && row.any (fun p => (Chart.arc? p).any
    (fun a => decide (a ∈ R.arcs ∧ a ∉ T.arcs)))

theorem barrier_of_ok {T : SecondaryStructure n} {row : List (Ends n)}
    (ok : barrierOK T row = true) : Barrier T row := by
  let R := rebuild T row
  obtain ⟨le,hit⟩ := Bool.and_eq_true_iff.mp ok
  obtain ⟨p,_,hp⟩ := List.any_eq_true.mp hit
  cases h : Chart.arc? p with
  | none => simp [h] at hp
  | some a =>
    have diff : a ∈ R.arcs ∧ a ∉ T.arcs := by simpa [R,h] using hp
    exact ⟨R,fun eq => diff.2 (eq ▸ diff.1),of_decide_eq_true le,
      fun b hb hn => cover T row b hn hb⟩

#print axioms barrier_of_ok
end SixPair.Inflation
