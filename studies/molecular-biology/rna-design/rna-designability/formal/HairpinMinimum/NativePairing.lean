import HairpinMinimum.NativeCut
namespace RNA.Hairpin.Locality.NativeTop
open Segment (Partners)

private theorem partner_eq {n} {S : SecondaryStructure n} {i j k} (h : Partners S i j)
    (g : Partners S i k) : j = k := by
  obtain ⟨a,ha,ea⟩ := h
  obtain ⟨b,hb,eb⟩ := g
  have ab := S.isPartialMatching ha hb ⟨i,ea.elim (fun h => .inl h.1) (fun h => .inr h.1),
    eb.elim (fun h => .inl h.1) (fun h => .inr h.1)⟩
  subst b
  have ne := ne_of_lt a.ordered
  rcases ea with h|h <;> rcases eb with g|g <;> grind

/-- Pair count alone gives saturation on the compressed backbone. -/
theorem saturated {n} (S : SecondaryStructure n) (full : 2*pairCount S=n) :
    ∃ p : Perfect n, ∀ i : Fin n, ∃ j : Fin n, j.val=p.mate i.val ∧ Partners S i j := by
  classical
  let site (u : ↥S.arcs × Bool) := if u.2 then u.1.val.right else u.1.val.left
  have inj : Function.Injective site := by
    rintro ⟨⟨a,ha⟩,x⟩ ⟨⟨b,hb⟩,y⟩ eq
    have same := S.isPartialMatching ha hb (show a.ShareEndpoint b by
      cases x <;> cases y <;> simp only [site,Bool.false_eq_true,ite_true,ite_false] at eq <;>
        first | exact ⟨_,a.incident_left,.inl eq⟩ | exact ⟨_,a.incident_left,.inr eq⟩ |
                exact ⟨_,a.incident_right,.inl eq⟩ | exact ⟨_,a.incident_right,.inr eq⟩)
    subst b
    have ne := ne_of_lt a.ordered
    cases x <;> cases y <;> simp_all [site]
  have surj := ((Fintype.bijective_iff_injective_and_card site).mpr ⟨inj,by
    rw [Fintype.card_prod,Fintype.card_coe,Fintype.card_bool,Fintype.card_fin,Nat.mul_comm]
    exact full⟩).surjective
  have pairs (i : Fin n) : ∃ j, Partners S i j := by
    obtain ⟨⟨⟨a,ha⟩,b⟩,eq⟩ := surj i
    cases b
    · exact ⟨a.right,a,ha,.inl ⟨eq.symm,rfl⟩⟩
    · exact ⟨a.left,a,ha,.inr ⟨eq.symm,rfl⟩⟩
  choose f hf using pairs
  let m (i : Nat) := if h : i<n then (f ⟨i,h⟩).val else i
  have spec (i : Fin n) : m i.val = (f i).val := by simp [m,i.isLt]
  refine ⟨⟨m,fun i hi => (spec ⟨i,hi⟩) ▸ (f ⟨i,hi⟩).isLt,?_,?_,?_⟩,fun i => ⟨f i,(spec i).symm,hf i⟩⟩
  · intro i hi
    let x : Fin n := ⟨i,hi⟩
    rw [spec x,spec (f x)]
    apply congrArg Fin.val (partner_eq (hf (f x)) _ : f (f x) = x)
    obtain ⟨a,ha,h|h⟩ := hf x
    · exact ⟨a,ha,.inr ⟨h.2,h.1⟩⟩
    · exact ⟨a,ha,.inl ⟨h.2,h.1⟩⟩
  · intro i hi e
    let x : Fin n := ⟨i,hi⟩
    have eq : f x = x := Fin.ext ((spec x).symm.trans e)
    have h := hf x
    rw [eq] at h
    obtain ⟨a,_,h|h⟩ := h <;> have := a.ordered <;> grind
  · intro i j ij jm mn
    have hi : i<n := by omega
    let x : Fin n := ⟨i,hi⟩
    let y : Fin n := ⟨j,by omega⟩
    rw [spec x] at jm
    obtain ⟨a,ha,⟨l,r⟩|⟨l,r⟩⟩ := hf x
    · have inner : Interior a y := ⟨by rw [← l]; exact ij,by rw [← r]; exact jm⟩
      obtain ⟨b,hb,⟨u,v⟩|⟨u,v⟩⟩ := hf y
      · have := (Segment.inside_arc ha hb inner (.inl u)).2
        unfold Interior at this
        rw [← v,← l,← r] at this
        rw [spec x,spec y]
        exact this
      · have := (Segment.inside_arc ha hb inner (.inr u)).1
        unfold Interior at this
        rw [← v,← l,← r] at this
        rw [spec x,spec y]
        exact this
    · have ord : f x < x := r ▸ l ▸ a.ordered
      change (f x).val < i at ord
      omega

structure Allowed (d : Nat) (S : SecondaryStructure (size d)) : Prop where
  colors : ∀ a ∈ S.arcs, sign d a.left ≠ sign d a.right
  gaps : ∀ a ∈ S.arcs, 2 ≤ a.left.val → a.right.val < cut d → a.right.val ≠ a.left.val+1

private theorem matching_of_allowed {d} (S : SecondaryStructure (size d))
    (ok : Allowed d S) (full : 2*pairCount S = size d) :
    ∃ p : TopMatching d, ∀ i : Fin (size d), ∃ j : Fin (size d), j.val=p.mate i.val ∧ Partners S i j := by
  obtain ⟨p,hp⟩ := saturated S full
  refine ⟨⟨p,?_,?_⟩,hp⟩
  · intro i hi
    obtain ⟨j,hj,a,ha,⟨l,r⟩|⟨l,r⟩⟩ := hp ⟨i,hi⟩
    · have h := ok.colors a ha
      rw [← l,← r] at h
      exact hj ▸ h
    · have h := (ok.colors a ha).symm
      rw [← l,← r] at h
      exact hj ▸ h
  · intro i li h eq
    have hi : i < size d := by unfold size cut at *; omega
    obtain ⟨j,hj,a,ha,⟨l,r⟩|⟨l,r⟩⟩ := hp ⟨i,hi⟩
    · have le := congrArg Fin.val l
      have re := congrArg Fin.val r
      change i = a.left.val at le
      change j.val = p.mate i at hj
      change j.val = a.right.val at re
      change p.mate i = i+1 at eq
      exact ok.gaps a ha (by omega) (by omega) (by omega)
    · have ord := a.ordered
      rw [← l,← r] at ord
      change j.val < i at ord
      change j.val = p.mate i at hj
      omega

/-- At most one saturated structure satisfies these compressed color and span constraints. -/
theorem eq_of_allowed {d} (S T : SecondaryStructure (size d)) (hs : Allowed d S) (ht : Allowed d T)
    (fs : 2*pairCount S=size d) (ft : 2*pairCount T=size d) : S=T := by
  obtain ⟨s,hp⟩ := matching_of_allowed S hs fs
  obtain ⟨t,hq⟩ := matching_of_allowed T ht ft
  apply SecondaryStructure.ext
  apply Finset.eq_of_subset_of_card_le _ (by change pairCount T ≤ pairCount S; omega)
  intro a ha
  obtain ⟨j,hj,h⟩ := hp a.left
  have eq := partner_eq h (show Partners S a.left a.right from ⟨a,ha,.inl ⟨rfl,rfl⟩⟩)
  obtain ⟨k,hk,h'⟩ := hq a.left
  have sk := s.mate_unique t a.left.val a.left.isLt
  have kr : k = a.right := Fin.ext (hk.trans (sk.symm.trans (hj.symm.trans (congrArg Fin.val eq))))
  rw [kr] at h'
  obtain ⟨b,hb,⟨l,r⟩|⟨l,r⟩⟩ := h'
  · exact (Arc.ext l r) ▸ hb
  · have := a.ordered
    have := b.ordered
    grind

#print axioms eq_of_allowed
end RNA.Hairpin.Locality.NativeTop
