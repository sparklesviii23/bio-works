import WobbleModels.UnweightedKernel
namespace CircularSymmetry
open RNA WeightedGap

variable {n : Nat}

/-- Reflection at the cut k, with output in the original finite linear order. -/
def mirror (k i : Fin n) : Fin n :=
  ⟨if i.val ≤ k.val then k.val-i.val else n+k.val-i.val, by split <;> omega⟩

@[simp] theorem mirror_twice (k i : Fin n) : mirror k (mirror k i) = i := by
  apply Fin.ext
  simp only [mirror]
  split_ifs <;> omega

private theorem inj (k : Fin n) : Function.Injective (mirror k) :=
  Function.LeftInverse.injective (mirror_twice k)

def chord (k : Fin n) (a : Arc n) : Arc n :=
  if h : mirror k a.left < mirror k a.right then
    ⟨mirror k a.left,mirror k a.right,h⟩
  else
    ⟨mirror k a.right,mirror k a.left,lt_of_le_of_ne (le_of_not_gt h)
      (fun he => a.right_ne_left (inj k he))⟩

private theorem ends (k : Fin n) (a : Arc n) :
    ((chord k a).left = mirror k a.left ∧ (chord k a).right = mirror k a.right) ∨
    ((chord k a).left = mirror k a.right ∧ (chord k a).right = mirror k a.left) := by
  unfold chord
  split <;> simp

@[simp] theorem chord_twice (k : Fin n) (a : Arc n) : chord k (chord k a) = a := by
  have ord := a.ordered
  have twice := (chord k (chord k a)).ordered
  rcases ends k a with h|h <;> rcases ends k (chord k a) with g|g <;>
    simp only [h.1,h.2,mirror_twice] at g <;> rw [g.1,g.2] at twice <;>
    first | exact Arc.ext g.1 g.2 | exact False.elim (lt_asymm ord twice)

private def emb (k : Fin n) : Arc n ↪ Arc n :=
  ⟨chord k,Function.LeftInverse.injective (chord_twice k)⟩

theorem incident (k : Fin n) (a : Arc n) (i : Fin n) :
    (chord k a).Incident (mirror k i) ↔ a.Incident i := by
  rcases ends k a with h|h <;>
    simp only [Arc.Incident,h.1,h.2,(inj k).eq_iff]
  tauto

theorem crosses (k : Fin n) (a b : Arc n) :
    (chord k a).Crosses (chord k b) ↔ a.Crosses b := by
  have ha := a.ordered
  have hb := b.ordered
  have ca := (chord k a).ordered
  have cb := (chord k b).ordered
  rcases ends k a with h|h <;> rcases ends k b with g|g <;>
    simp only [Arc.Crosses,h.1,h.2,g.1,g.2,Fin.lt_def,mirror] at * <;>
    split_ifs at * <;> omega

private theorem shared (k : Fin n) (a b : Arc n) :
    (chord k a).ShareEndpoint (chord k b) ↔ a.ShareEndpoint b := by
  constructor
  · rintro ⟨i,hi,hj⟩
    exact ⟨mirror k i,(incident k a _).mp (by simpa using hi),
      (incident k b _).mp (by simpa using hj)⟩
  · rintro ⟨i,hi,hj⟩
    exact ⟨mirror k i,(incident k a _).mpr hi,(incident k b _).mpr hj⟩

def reflect (k : Fin n) (T : SecondaryStructure n) : SecondaryStructure n where
  arcs := T.arcs.map (emb k)
  isPartialMatching := by
    intro x hx y hy hs
    obtain ⟨a,ha,rfl⟩ := Finset.mem_map.mp hx
    obtain ⟨b,hb,rfl⟩ := Finset.mem_map.mp hy
    exact congrArg _ (T.isPartialMatching ha hb ((shared k a b).mp hs))
  isNoncrossing := by
    intro x hx y hy
    obtain ⟨a,ha,rfl⟩ := Finset.mem_map.mp hx
    obtain ⟨b,hb,rfl⟩ := Finset.mem_map.mp hy
    exact fun h => T.isNoncrossing ha hb ((crosses k a b).mp h)

@[simp] theorem reflect_twice (k : Fin n) (T : SecondaryStructure n) :
    reflect k (reflect k T) = T := by
  apply SecondaryStructure.ext
  ext a
  change a ∈ (T.arcs.map (emb k)).map (emb k) ↔ _
  constructor
  · rintro ha
    obtain ⟨b,hb,rfl⟩ := Finset.mem_map.mp ha
    obtain ⟨c,hc,rfl⟩ := Finset.mem_map.mp hb
    simpa [emb] using hc
  · intro ha
    exact Finset.mem_map.mpr ⟨chord k a,Finset.mem_map.mpr ⟨a,ha,rfl⟩,chord_twice k a⟩

@[simp] theorem paired (k : Fin n) (T : SecondaryStructure n) (i : Fin n) :
    (reflect k T).positionPaired (mirror k i) ↔ T.positionPaired i := by
  constructor
  · rintro ⟨b,hb,hit⟩
    obtain ⟨a,ha,rfl⟩ := Finset.mem_map.mp hb
    exact ⟨a,ha,(incident k a i).mp hit⟩
  · rintro ⟨a,ha,h⟩
    exact ⟨chord k a,Finset.mem_map.mpr ⟨a,ha,rfl⟩,(incident k a i).mpr h⟩

private theorem legal_iff (k : Fin n) (T : SecondaryStructure n) (w : Sequence n) :
    legal (w ∘ mirror k) (reflect k T) ↔ legal w T := by
  have edgeEq (a : Arc n) : edge (w ∘ mirror k) (chord k a) = edge w a := by
    rcases ends k a with h|h <;> simp only [edge,h.1,h.2,Function.comp_apply,mirror_twice]
    cases w a.left <;> cases w a.right <;> rfl
  constructor
  · exact fun legal a ha => edgeEq a ▸ legal (chord k a) (Finset.mem_map.mpr ⟨a,ha,rfl⟩)
  · intro legal a ha
    obtain ⟨b,hb,rfl⟩ := Finset.mem_map.mp ha
    exact (edgeEq b).symm ▸ legal b hb

theorem designs (k : Fin n) (T : SecondaryStructure n) (w : Sequence n)
    (h : SixPair.Designs w T) : SixPair.Designs (w ∘ mirror k) (reflect k T) := by
  refine ⟨(legal_iff k T w).mpr h.1,?_⟩
  intro R ok ne
  have ok' := (legal_iff k (reflect k R) w).mp (by simpa using ok)
  have ne' : reflect k R ≠ T := fun eq => ne (by simpa using congrArg (reflect k) eq)
  simpa [reflect] using h.2 _ ok' ne'

theorem uniform (k : Fin n) (T : SecondaryStructure n) (w : Sequence n) (d : Nucleotide)
    (h : ∀ i, ¬ T.positionPaired i → w i = d) :
    ∀ j, ¬ (reflect k T).positionPaired j → (w ∘ mirror k) j = d := by
  intro j hj
  apply h
  intro hit
  apply hj
  simpa using (paired k T (mirror k j)).mpr hit

/-- The ordinary positive cyclic shift is the composition of two cut reflections. -/
theorem shift_val (k i : Fin (n + 1)) :
    (mirror k (mirror 0 i)).val =
      if k.val+i.val < n+1 then k.val+i.val else k.val+i.val-(n+1) := by
  have hi := i.isLt
  have hk := k.isLt
  by_cases z : i.val = 0
  · simp [mirror,z,hk]
  · have nz : ¬ i.val ≤ 0 := by omega
    by_cases small : k.val+i.val < n+1
    · have h : ¬ n+1-i.val ≤ k.val := by omega
      simp only [mirror,Fin.val_zero,nz,if_false,Nat.add_zero,h,small,if_true]
      omega
    · have h : n+1-i.val ≤ k.val := by omega
      simp only [mirror,Fin.val_zero,nz,if_false,Nat.add_zero,h,small,if_true]
      omega

def Separates (T : SecondaryStructure n) : Prop :=
  (∃ w, SixPair.Designs w T) ∧
  ¬ ∃ (w : Sequence n) (d : Nucleotide), SixPair.Designs w T ∧
    ∀ i, ¬ T.positionPaired i → w i = d

private theorem forward (k : Fin n) (T : SecondaryStructure n) (h : Separates T) :
    Separates (reflect k T) := by
  obtain ⟨⟨w,hw⟩,no⟩ := h
  refine ⟨⟨_,designs k T w hw⟩,?_⟩
  rintro ⟨v,d,hv,hu⟩
  apply no
  refine ⟨v ∘ mirror k,d,?_,?_⟩
  · simpa using designs k _ v hv
  · simpa using uniform k _ v d hu

theorem reflection_iff (k : Fin n) (T : SecondaryStructure n) :
    Separates (reflect k T) ↔ Separates T :=
  ⟨fun h => by simpa using forward k _ h, forward k T⟩

theorem rotation_iff (k : Fin (n + 1)) (T : SecondaryStructure (n + 1)) :
    Separates (reflect k (reflect 0 T)) ↔ Separates T :=
  (reflection_iff _ _).trans (reflection_iff _ _)

#print axioms shift_val
#print axioms reflection_iff
#print axioms rotation_iff
#print axioms crosses
#print axioms designs
#print axioms uniform
end CircularSymmetry
