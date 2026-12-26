/-
Base pairs of a structure as a list of pairs of sites: ranges, no repetition.
Author: Pomirleanu Vlad-Andrei
-/
import Mathlib.Data.List.Nodup
import Mathlib.Data.List.Perm.Basic
import Turner.Refute
namespace FullTurner
open Turner (SS)

theorem arcs_range (S : SS) : ∀ i, ∀ p ∈ S.arcs i, i ≤ p.1 ∧ p.1 < p.2 ∧ p.2 < i + S.size := by
  induction S with
  | nil => intro i p h; simp [SS.arcs] at h
  | dot r ih => intro i p h; have := ih (i + 1) p h; simp only [SS.size]; omega
  | arc x r ihx ihr =>
    intro i p h
    simp only [SS.arcs, List.mem_cons, List.mem_append] at h
    simp only [SS.size]
    rcases h with rfl | h | h
    · simp only; omega
    · have := ihx (i + 1) p h; omega
    · have := ihr _ p h; omega

theorem nodup_lefts (S : SS) : ∀ i, ((S.arcs i).map Prod.fst).Nodup := by
  induction S with
  | nil => intro i; simp [SS.arcs]
  | dot r ih => intro i; exact ih (i + 1)
  | arc x r ihx ihr =>
    intro i
    simp only [SS.arcs, List.map_cons, List.map_append, List.nodup_cons, List.mem_append, List.mem_map]
    refine ⟨?_, (ihx _).append (ihr _) ?_⟩
    · rintro (⟨p, hp, e⟩ | ⟨p, hp, e⟩)
      · have := arcs_range x _ p hp; omega
      · have := arcs_range r _ p hp; omega
    · intro a h1 h2
      obtain ⟨p, hp, rfl⟩ := List.mem_map.1 h1
      obtain ⟨q, hq, e⟩ := List.mem_map.1 h2
      have := arcs_range x _ p hp
      have := arcs_range r _ q hq
      omega

theorem nodup_arcs (S : SS) (i : Nat) : (S.arcs i).Nodup := (nodup_lefts S i).of_map

end FullTurner
