import RNA.MatchingPartner
import WobbleModels.G1NativeCut
import WobbleModels.CircularSymmetry
namespace SixPair.NativeFaces
open RNA RNA.SecondaryStructure CircularSymmetry Plane Plane.Grove
variable {n : Nat} {T : SecondaryStructure n}

/-- Physical site labels of a cyclic trace equal the two-reflection index map. -/
theorem cut_indices {xs : List Nat} (pos : 0 < n) (h : List.IsRotated (List.range n) xs) :
    ∃ k z : Fin n, ∀ i : Fin n, xs[i.val]? = some (mirror k (mirror z i)).val := by
  obtain ⟨shift,rfl⟩ := h
  let k : Fin n := ⟨shift % n,Nat.mod_lt _ pos⟩
  let z : Fin n := ⟨0,pos⟩
  refine ⟨k,z,fun i => ?_⟩
  have b : i.val < ((List.range n).rotate shift).length := by simpa using i.isLt
  rw [List.getElem?_eq_getElem b,List.getElem_rotate,List.getElem_range]
  simp only [List.length_range,Option.some.injEq]
  rw [← Nat.add_mod_mod]
  change (i.val + k.val) % n = _
  have small := k.isLt
  have sm := i.isLt
  by_cases lt : i.val + k.val < n
  · rw [Nat.mod_eq_of_lt lt]
    simp only [mirror,z]; split_ifs <;> omega
  · rw [Nat.mod_eq_sub_mod (by omega),Nat.mod_eq_of_lt (by omega)]
    simp only [mirror,z]; split_ifs <;> omega

private theorem send_partner {i j : Fin n} (s : Fin n) (p : PositionPartner T i j) :
    PositionPartner (reflect s T) (mirror s i) (mirror s j) := by
  obtain ⟨a,ha,⟨rfl,rfl⟩ | ⟨rfl,rfl⟩⟩ := p
  all_goals
    refine ⟨chord s a,Finset.mem_map.mpr ⟨a,ha,rfl⟩,?_⟩
    unfold chord
    split <;> simp

theorem reflected_partner (k : Fin n) (S : SecondaryStructure n) (i j : Fin n) :
    PositionPartner (reflect k S) i j ↔ PositionPartner S (mirror k i) (mirror k j) :=
  ⟨fun h => by simpa using send_partner k h,fun h => by simpa using send_partner k h⟩

theorem site_pair (v : Visits T none 0 n) (i j : Fin n) :
    (∃ p q, Mark.port p i.val q j.val ∈ v.plane.marks none) ↔ PositionPartner T i j := by
  rw [v.marks_entries]
  simp only [Multiset.mem_coe,List.mem_flatMap]
  constructor
  · rintro ⟨p,q,⟨f,c⟩,_,h⟩
    cases c with
    | inr u => simp [incidenceList] at h
    | inl a =>
      simp only [incidenceList,List.mem_cons,List.not_mem_nil,or_false,Mark.port.injEq] at h
      rcases h with ⟨_,l,_,r⟩ | ⟨_,r,_,l⟩
      · exact ⟨a.val,a.property,Or.inl ⟨Fin.ext l,Fin.ext r⟩⟩
      · exact ⟨a.val,a.property,Or.inr ⟨Fin.ext r,Fin.ext l⟩⟩
  · intro h
    obtain ⟨a,ha,⟨rfl,rfl⟩ | ⟨rfl,rfl⟩⟩ := h
    all_goals
      let b : PairedNode T := ⟨a,ha⟩
      have m := (whole_inventory v _ (.inl b)).mpr rfl
      first
      | exact ⟨_,_,⟨_,.inl b⟩,m,List.mem_cons_self⟩
      | exact ⟨_,_,⟨_,.inl b⟩,m,List.mem_cons_of_mem _ List.mem_cons_self⟩

/-- At the new cut, the marked site pairs are exactly the pairs of a concrete
native matching. Two reflections return this matching to the original target. -/
theorem realized_cut (v : Visits T none 0 n) {p : PairedOrRootNode T}
    {t : Grove (PairedOrRootNode T) Nat} (c : Cut none v.plane p t) (pos : 0 < n) :
    ∃ (S : SecondaryStructure n) (k z : Fin n), T = reflect k (reflect z S) ∧
      ∀ i j : Fin n, PositionPartner S i j ↔
        ∃ x y f g, t.trace[i.val]? = some x ∧ t.trace[j.val]? = some y ∧
          Mark.port f x g y ∈ t.marks p := by
  obtain ⟨tr,m⟩ := c.preserves
  have rot : List.IsRotated (List.range n) t.trace := by
    simpa [v.trace_plane,List.range_eq_range'] using tr
  obtain ⟨k,z,idx⟩ := cut_indices pos rot
  refine ⟨reflect z (reflect k T),k,z,by simp,fun i j => ?_⟩
  rw [reflected_partner,reflected_partner,← site_pair v,← m,idx,idx]
  simp

#print axioms cut_indices
#print axioms realized_cut
end SixPair.NativeFaces
