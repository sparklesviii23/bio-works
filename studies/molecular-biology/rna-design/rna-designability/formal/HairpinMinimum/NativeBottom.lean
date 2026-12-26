import HairpinMinimum.TopMatching
import HairpinMinimum.PeriodicSpacing
namespace RNA.Hairpin.Locality.NativeBottom

abbrev Count (m : Nat) := 2*m+1
abbrev Len (m : Nat) := 9*m+6

def apos (m) (i : Fin (Count m)) : Fin (Len m) :=
  ⟨if i.val < m then i.val else if i.val = m then m+2 else m+11+8*(i.val-m-1),
   by have := i.isLt; unfold Count Len at *; split <;> (try split) <;> omega⟩
def upos (m) (j : Fin (Count m)) : Fin (Len m) :=
  ⟨if j.val = 0 then m+5 else m+8+8*((j.val-1)/2)+5*((j.val-1)%2),
   by have := j.isLt; unfold Count Len at *; split <;> omega⟩
def uBefore (m) (i : Fin (Count m)) := if i.val ≤ m then 0 else 2*(i.val-m)
def aBefore (m) (j : Fin (Count m)) := m+1+j.val/2

private theorem a_inc (m) : StrictMono (apos m) := by
  intro i j h
  change i.val < j.val at h
  simp only [Fin.lt_def,apos]
  split_ifs <;> omega

private theorem u_inc (m) : StrictMono (upos m) := by
  intro i j h
  change i.val < j.val at h
  simp only [Fin.lt_def,upos]
  split_ifs <;> omega

private theorem cuts (m) (i j : Fin (Count m)) :
    (upos m j < apos m i ↔ j.val < uBefore m i) ∧
    (apos m i < upos m j ↔ i.val < aBefore m j) ∧ apos m i ≠ upos m j := by
  simp only [Fin.lt_def,← Fin.val_ne_iff,apos,upos,uBefore,aBefore]
  split_ifs <;> omega

def mate (m i : Nat) := if i ≤ m then 2*(m-i) else 2*(i-m)-1

theorem forced_ranks (m) (S : SecondaryStructure (Len m)) (valid : SpanValid 2 S)
    (f : Fin (Count m) ≃ Fin (Count m))
    (matched : ∀ i, Segment.Partners S (apos m i) (upos m (f i))) :
    ∀ i, (f i).val = mate m i.val := by
  have eq := Height.rank_equation (apos m) (upos m) (a_inc m) (u_inc m) (uBefore m) (aBefore m)
    (fun i => by have := i.isLt; unfold uBefore Count at *; split <;> omega)
    (fun j => by have := j.isLt; unfold aBefore Count at *; omega)
    (fun i j => (cuts m i j).1) (fun i j => (cuts m i j).2.1) (fun i j => (cuts m i j).2.2) f matched
  have tail (i : Fin (Count m)) (hi : m < i.val) : (f i).val = 2*(i.val-m)-1 := by
    have e := eq i
    have s : (apos m i).val+2 < (upos m (f i)).val ∨ (upos m (f i)).val+2 < (apos m i).val := by
      obtain ⟨a,ha,e|e⟩ := matched i <;> rcases e with ⟨l,r⟩ <;> rw [l,r]
      · exact .inl (valid a ha)
      · exact .inr (valid a ha)
    simp [uBefore,aBefore,apos,upos,show ¬ i.val ≤ m by omega,
      show ¬ i.val < m by omega,show i.val ≠ m by omega] at e s
    have bi : i.val < 2*m+1 := i.isLt
    unfold Count at *
    split at s
    · rename_i hz
      have z : (f i).val = 0 := by simp [hz]
      omega
    · omega
  intro i
  unfold mate
  split
  · rename_i hi
    have e := eq i
    simp [uBefore,aBefore,hi] at e
    by_contra h
    have b : (f i).val < 2*m+1 := (f i).isLt
    let j : Fin (Count m) := ⟨m+((f i).val+1)/2,by unfold Count; omega⟩
    have g := tail j (by dsimp [j]; omega)
    have jj : j.val = m+((f i).val+1)/2 := rfl
    have odd : (f i).val % 2 = 1 := by omega
    have same := f.injective (Fin.ext (show (f j).val = (f i).val by omega))
    have ev := congrArg Fin.val same
    dsimp [j] at ev
    omega
  · exact tail i (by omega)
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

private theorem matching (d) (S : SecondaryStructure (Len d)) (legal : AdmissibleWord 2 (word d) S)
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
    (legal : AdmissibleWord 2 (word d) T) (sz : pairCount T = Count d) : UniqueAt 2 (word d) T := by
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

def left (m i : Nat) := if i < m then i else if i = m then m+2 else m+8+8*(i-m-1)
def right (m i : Nat) := if i < m then m+13+8*(m-i-1) else if i = m then m+5 else m+11+8*(i-m-1)
def arc (m) (i : Fin (Count m)) : Arc (Len m) :=
  have b : i.val < 2*m+1 := i.isLt
  ⟨⟨left m i,by unfold left Len; split_ifs <;> omega⟩,
   ⟨right m i,by unfold right Len; split_ifs <;> omega⟩,
   by simp only [Fin.lt_def,left,right]; split_ifs <;> omega⟩

private theorem left_inj (m) : Function.Injective (fun i : Fin (Count m) => left m i) := by
  intro i j h
  apply Fin.ext
  dsimp only [left] at h
  split_ifs at h <;> omega

def target (m) : SecondaryStructure (Len m) where
  arcs := Finset.univ.image (arc m)
  isPartialMatching := by
    rintro a ha b hb ⟨p,hp,hq⟩
    obtain ⟨i,_,rfl⟩ := Finset.mem_image.mp ha
    obtain ⟨j,_,rfl⟩ := Finset.mem_image.mp hb
    apply congrArg (arc m)
    apply Fin.ext
    rcases hp with h|h <;> rcases hq with g|g <;> have eq := congrArg Fin.val (h.symm.trans g) <;>
      dsimp only [arc,left,right] at eq <;> split_ifs at eq <;> omega
  isNoncrossing := by
    intro a ha b hb
    obtain ⟨i,_,rfl⟩ := Finset.mem_image.mp ha
    obtain ⟨j,_,rfl⟩ := Finset.mem_image.mp hb
    simp only [Arc.Crosses,Fin.lt_def,arc,left,right]
    split_ifs <;> omega

theorem bottom_design (m : Nat) : UniqueAt 2 (word m) (target m) := by
  apply unique_of_full
  · constructor
    · intro a ha
      obtain ⟨i,_,rfl⟩ := Finset.mem_image.mp ha
      dsimp only [arc,left,right]
      split_ifs <;> omega
    · intro a ha
      obtain ⟨i,_,rfl⟩ := Finset.mem_image.mp ha
      let j : Fin (Count m) := ⟨mate m i,by have := i.isLt; unfold Count mate at *; split <;> omega⟩
      by_cases h : i.val ≤ m
      · have l : (arc m i).left = apos m i := by
          apply Fin.ext; dsimp [arc,left,apos]; split_ifs <;> omega
        have r : (arc m i).right = upos m j := by
          apply Fin.ext; dsimp [arc,right,upos,j,mate]; split_ifs <;> omega
        rw [l,r,at_A,at_U]; decide
      · have l : (arc m i).left = upos m j := by
          apply Fin.ext; dsimp [arc,left,upos,j,mate]; split_ifs <;> omega
        have r : (arc m i).right = apos m i := by
          apply Fin.ext; dsimp [arc,right,apos]; split_ifs <;> omega
        rw [l,r,at_U,at_A]; decide
  · change (Finset.univ.image (arc m)).card = _
    rw [Finset.card_image_of_injective]
    · simp
    · intro i j h
      exact left_inj m (congrArg (fun a : Arc (Len m) => a.left.val) h)

theorem all_threshold_bottom (m t : Nat) :
    ∃ v, UniqueAt (2+t) v ((target m).mapOrderEmbedding (PeriodicSpacing.embed 2 t _)) := by
  obtain ⟨v,_,_,hv⟩ := PeriodicSpacing.lift_design (by decide : 0 < 2) t _ (word m)
    (fun i => by unfold word; split_ifs <;> decide) (bottom_design m)
  exact ⟨v,hv⟩

#print axioms bottom_design
#print axioms all_threshold_bottom
end RNA.Hairpin.Locality.NativeBottom
