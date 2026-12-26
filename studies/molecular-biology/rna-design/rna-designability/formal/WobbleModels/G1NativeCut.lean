import WobbleModels.G1DirectChildren
import WobbleModels.G1Reroot
namespace SixPair.NativeFaces
open RNA Plane Plane.Grove
variable {n : Nat} {T : SecondaryStructure n}

def Visits.plane {p lo hi} : Visits T p lo hi → Grove (PairedOrRootNode T) Nat
  | .nil _ _ => .nil
  | .dot u _ _ next => .dot u.val.val next.plane
  | .pair a _ _ inside next => .edge (some a) (L a) (R a) inside.plane next.plane

private theorem join_ranges (i j k : Nat) (a : i ≤ j) (b : j ≤ k) :
    List.range' i (j-i) ++ List.range' j (k-j) = List.range' i (k-i) := by
  have h := List.range'_append_1 (s := i) (m := j-i) (n := k-j)
  rwa [show i + (j-i) = j by omega, show j-i+(k-j) = k-i by omega] at h

private theorem first_range (i j : Nat) (h : i < j) :
    i :: List.range' (i+1) (j-(i+1)) = List.range' i (j-i) := by
  conv_rhs => rw [show j-i = (j-(i+1))+1 by omega]
  rfl

theorem Visits.trace_plane {p lo hi} (v : Visits T p lo hi) :
    v.plane.trace = List.range' lo (hi-lo) := by
  induction v with
  | nil => simp [plane,trace]
  | @dot p lo hi u site owner next ih =>
    simp only [plane,trace,ih,site]
    exact first_range _ _ next.range
  | @pair p lo hi a site owner inside next il ir =>
    simp only [plane,trace,il,ir,site]
    simp only [List.cons_append]
    rw [first_range (R a) hi next.range,join_ranges (lo+1) (R a) hi inside.range (by have := next.range; omega)]
    exact first_range _ _ (by have := inside.range; have := next.range; omega)

theorem Visits.plane_occurs {p lo hi} (v : Visits T p lo hi) (a : PairedNode T) :
    occurs (some a) v.plane ↔ ∃ face, (face,Sum.inl a) ∈ v.entries := by
  induction v with
  | nil => simp [plane,occurs,entries]
  | dot u site owner next ih => simpa [plane,occurs,entries] using ih
  | pair b site owner inside next il ir =>
    simp [plane,occurs,entries,il,ir]
    aesop

def incidenceList (e : Entry T) : List (Mark (PairedOrRootNode T) Nat) :=
  match e.2 with
  | .inr u => [.dot e.1 u.val.val]
  | .inl a => [.port e.1 (L a) (some a) (R a), .port (some a) (R a) e.1 (L a)]

theorem Visits.marks_entries {p lo hi} (v : Visits T p lo hi) :
    v.plane.marks p = ((v.entries.flatMap incidenceList : List _) : Multiset _) := by
  induction v with
  | nil => rfl
  | dot u site owner next ih =>
    simp [plane,marks,entries,incidenceList,ih]
  | pair a site owner inside next il ir =>
    simp [plane,marks,entries,incidenceList,il,ir,List.flatMap_append]

theorem native_cut (T : SecondaryStructure n) (a : PairedNode T) :
    ∃ (v : Visits T none 0 n) (t : Grove (PairedOrRootNode T) Nat),
      Cut none v.plane (some a) t ∧
      List.IsRotated (List.range n) t.trace ∧ v.plane.marks none = t.marks (some a) := by
  obtain ⟨v⟩ := of_native T
  have found := (v.plane_occurs a).mpr ⟨_,(whole_inventory v _ (.inl a)).mpr rfl⟩
  obtain ⟨t,c,tr,m⟩ := reroot none v.plane found
  exact ⟨v,t,c,by simpa [v.trace_plane,List.range_eq_range'] using tr,m⟩

#print axioms Visits.trace_plane
#print axioms native_cut
end SixPair.NativeFaces
