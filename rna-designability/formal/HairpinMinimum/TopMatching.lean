import HairpinMinimum.TopHeights
import HairpinMinimum.MarkedFace
namespace RNA.Hairpin.Locality.Height
abbrev Count (d : Nat) := 2*d+2
abbrev Len (d : Nat) := 7*d+9
def apos (d) (i : Fin (Count d)) : Fin (Len d) :=
  ⟨if i.val ≤ d then 5*i.val else 5*d+3+2*(i.val-d-1),by have := i.isLt; unfold Count Len at *; split <;> omega⟩
def upos (d) (j : Fin (Count d)) : Fin (Len d) :=
  ⟨if j.val < 2*d then 1+5*(j.val/2)+2*(j.val%2) else if j.val = 2*d then 7*d+5 else 7*d+8,
   by have := j.isLt; unfold Count Len at *; split <;> (try split) <;> omega⟩
def uBefore (d) (i : Fin (Count d)) := if i.val ≤ d then 2*i.val else 2*d
def aBefore (d) (j : Fin (Count d)) := if j.val < 2*d then 1+j.val/2 else 2*d+2

theorem a_inc (d) : StrictMono (apos d) := by
  intro i j h
  change i.val < j.val at h
  change (apos d i).val < (apos d j).val
  unfold apos
  dsimp only
  split <;> split <;> omega

theorem u_inc (d) : StrictMono (upos d) := by
  intro i j h
  change i.val < j.val at h
  have bi : i.val < 2*d+2 := i.isLt
  have bj : j.val < 2*d+2 := j.isLt
  change (upos d i).val < (upos d j).val
  unfold upos
  dsimp only
  split <;> (try split) <;> (try split) <;> (try split) <;> omega

private theorem cuts (d) (i j : Fin (Count d)) :
    (upos d j < apos d i ↔ j.val < uBefore d i) ∧
    (apos d i < upos d j ↔ i.val < aBefore d j) ∧ apos d i ≠ upos d j := by
  have bi : i.val < 2*d+2 := i.isLt
  have bj : j.val < 2*d+2 := j.isLt
  simp only [Fin.lt_def,← Fin.val_ne_iff,apos,upos,uBefore,aBefore]
  split <;> (try split) <;> (try split) <;> omega

def mate (d) (i : Fin (Count d)) : Nat :=
  if i.val = 0 then 2*d+1 else if i.val ≤ d then 2*i.val-1
  else if i.val = 2*d+1 then 2*d else 2*(2*d-i.val)

theorem forced_ranks (d) (S : SecondaryStructure (Len d)) (valid : SpanValid 1 S)
    (f : Fin (Count d) ≃ Fin (Count d))
    (matched : ∀ i, Segment.Partners S (apos d i) (upos d (f i))) :
    ∀ i, (f i).val = mate d i := by
  have eq := rank_equation (apos d) (upos d) (a_inc d) (u_inc d) (uBefore d) (aBefore d)
    (fun i => by unfold uBefore Count; split <;> omega)
    (fun j => by unfold aBefore Count; split <;> omega)
    (fun i j => (cuts d i j).1) (fun i j => (cuts d i j).2.1) (fun i j => (cuts d i j).2.2) f matched
  have span (i) : (apos d i).val+1 < (upos d (f i)).val ∨ (upos d (f i)).val+1 < (apos d i).val := by
    obtain ⟨a,ha,e|e⟩ := matched i <;> rcases e with ⟨l,r⟩ <;> rw [l,r]
    · exact .inl (valid a ha)
    · exact .inr (valid a ha)
  have short (i : Fin (Count d)) (le : i.val ≤ d) :
      (f i).val = if i.val = 0 then 2*d+1 else 2*i.val-1 := by
    have e := eq i
    have s := span i
    have b : (f i).val < 2*d+2 := (f i).isLt
    simp only [apos,upos,uBefore,aBefore,le,ite_true] at e s
    split at e <;> (try split at s) <;> (try split at s) <;> split <;> omega
  intro i
  by_cases le : i.val ≤ d
  · simpa [mate,le] using short i le
  have e := eq i
  have b : (f i).val < 2*d+2 := (f i).isLt
  have a : i.val < 2*d+2 := i.isLt
  have noLast : (f i).val ≠ 2*d+1 := by
    intro last
    let z : Fin (Count d) := ⟨0,by unfold Count; omega⟩
    have fz := short z (by dsimp [z]; omega)
    simp [z] at fz
    have same := f.injective (Fin.ext (last.trans fz.symm))
    have ev := congrArg Fin.val same
    dsimp [z] at ev
    omega
  have even (lt : (f i).val < 2*d) : (f i).val % 2 = 0 := by
    by_contra! h
    let t : Fin (Count d) := ⟨(f i).val/2+1,by unfold Count; omega⟩
    have ht : t.val ≤ d := by dsimp [t]; omega
    have ft := short t ht
    simp [t] at ft
    have same := f.injective (Fin.ext (show (f i).val = (f t).val by dsimp [t] at *; omega))
    have ev := congrArg Fin.val same
    omega
  simp only [mate,show i.val ≠ 0 by omega,le,ite_false,uBefore,aBefore] at e ⊢
  split at e <;> split <;> omega

def word (d) (p : Fin (Len d)) : Nucleotide :=
  if ∃ i, apos d i = p then .A else if ∃ j, upos d j = p then .U else .C

theorem at_A (d i) : word d (apos d i) = .A := by simp [word]
theorem at_U (d j) : word d (upos d j) = .U := by
  have no : ¬∃ i, apos d i = upos d j := fun ⟨i,e⟩ => (cuts d i j).2.2 e
  simp [word,no]

private theorem oriented (d) (a : Arc (Len d)) (cp : Compatible (word d a.left) (word d a.right)) :
    ∃ i j, (apos d i = a.left ∧ upos d j = a.right) ∨ (apos d i = a.right ∧ upos d j = a.left) := by
  classical
  unfold word at cp
  split at cp <;> (try split at cp) <;> (try split at cp) <;> (try split at cp) <;>
    first | contradiction | grind

private theorem matching (d) (S : SecondaryStructure (Len d)) (legal : AdmissibleWord 1 (word d) S)
    (size : pairCount S = Count d) :
    ∃ f : Fin (Count d) ≃ Fin (Count d), ∀ i, Segment.Partners S (apos d i) (upos d (f i)) := by
  have Acover (a) (ha : a ∈ S.arcs) : ∃ i, a.Incident (apos d i) := by
    obtain ⟨i,j,e|e⟩ := oriented d a (legal.2 a ha)
    · exact ⟨i,.inl e.1⟩
    · exact ⟨i,.inr e.1⟩
  have Ucover (a) (ha : a ∈ S.arcs) : ∃ j, a.Incident (upos d j) := by
    obtain ⟨i,j,e|e⟩ := oriented d a (legal.2 a ha)
    · exact ⟨j,.inr e.2⟩
    · exact ⟨j,.inl e.2⟩
  obtain ⟨A,hA⟩ := index_by_positions S _ Acover size
  obtain ⟨U,hU⟩ := index_by_positions S _ Ucover size
  refine ⟨A.trans U.symm,fun i => ?_⟩
  let j := U.symm (A i)
  have au : apos d i ≠ upos d j := (cuts _ i j).2.2
  have hu : (A i).val.Incident (upos d j) := by simpa [j] using hU j
  refine ⟨(A i).val,(A i).property,?_⟩
  change (_ ∧ upos d j = _) ∨ (_ ∧ upos d j = _)
  rcases hA i with l|r <;> rcases hu with x|y <;> grind

/-- Compatibility and the target pair count suffice to certify a physical
target for this word; the height and strict-span conditions force every mate. -/
theorem unique_of_full (d) (T : SecondaryStructure (Len d))
    (legal : AdmissibleWord 1 (word d) T) (sz : pairCount T = Count d) : UniqueAt 1 (word d) T := by
  rw [equal_size_test (by rw [sz]; unfold Count; omega)]
  refine ⟨legal,fun S hs he => ?_⟩
  obtain ⟨f,hf⟩ := matching d S hs (he.trans sz)
  obtain ⟨g,hg⟩ := matching d T legal sz
  have eq (i) : f i = g i := Fin.ext ((forced_ranks d S hs.1 f hf i).trans (forced_ranks d T legal.1 g hg i).symm)
  apply SecondaryStructure.ext
  apply Finset.eq_of_subset_of_card_le _ he.ge
  intro a ha
  obtain ⟨i,j,ends⟩ := oriented _ _ (hs.2 a ha)
  obtain ⟨b,hb,hit⟩ := hf i
  have ab := S.isPartialMatching ha hb ⟨apos d i,ends.elim (fun h => .inl h.1) (fun h => .inr h.1),
    hit.elim (fun h => .inl h.1) (fun h => .inr h.1)⟩
  subst b
  obtain ⟨c,hc,entry⟩ := hg i
  rw [← eq i] at entry
  have same : a = c := by
    have oa := a.ordered
    have oc := c.ordered
    rcases hit with h|h <;> rcases entry with t|t <;> apply Arc.ext <;> grind
  exact same ▸ hc

#print axioms unique_of_full
#print axioms forced_ranks
end RNA.Hairpin.Locality.Height
