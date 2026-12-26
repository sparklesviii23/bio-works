import HairpinMinimum.BandProjection
namespace RNA.Hairpin.Locality.Segment
variable {n : Nat}

/-- If an arc touches a site strictly inside another arc of the same
structure, both of its endpoints lie strictly inside the latter. -/
theorem inside_arc {S : SecondaryStructure n} {a b : Arc n} (ha : a ∈ S.arcs) (hb : b ∈ S.arcs)
    {i : Fin n} (within : Interior a i) (hit : b.Incident i) :
    Interior a b.left ∧ Interior a b.right := by
  have oa : a.left.val < a.right.val := a.ordered
  have ob : b.left.val < b.right.val := b.ordered
  have cross := S.isNoncrossing ha hb
  have diff : a ≠ b := by
    rintro rfl
    rcases hit with h | h <;> rcases within with ⟨hl,hr⟩ <;> subst i <;> simp_all
  have dis := fun p (hp : a.Incident p) (hq : b.Incident p) =>
    diff (S.isPartialMatching ha hb ⟨p,hp,hq⟩)
  have no (x y : Fin n) (hx : a.Incident x) (hy : b.Incident y) : x.val ≠ y.val :=
    fun h => dis x hx (Fin.ext h ▸ hy)
  have ll := no _ _ a.incident_left b.incident_left
  have rr := no _ _ a.incident_right b.incident_right
  have lr := no _ _ a.incident_left b.incident_right
  have rl := no _ _ a.incident_right b.incident_left
  simp only [Arc.Crosses,Interior,Fin.lt_def] at cross within ⊢
  rcases hit with he | he <;> have := congrArg Fin.val he <;> omega

/-- An interval all of whose possible internal arcs enclose a compulsory
matched site contains no arc. The inner partner forces strict descent. -/
theorem no_internal {S : SecondaryStructure n} (lo hi : Nat)
    (forces : ∀ a ∈ S.arcs, lo ≤ a.left.val → a.right.val < hi →
      ∃ i, Interior a i ∧ ∃ b ∈ S.arcs, b.Incident i)
    (a : Arc n) (ha : a ∈ S.arcs) (hl : lo ≤ a.left.val) (hr : a.right.val < hi) : False := by
  obtain ⟨i,hin,b,hb,hit⟩ := forces a ha hl hr
  obtain ⟨⟨bl,bl'⟩,⟨br,br'⟩⟩ := inside_arc ha hb hin hit
  apply no_internal lo hi forces b hb
  · exact hl.trans (Nat.le_of_lt bl)
  · exact lt_trans br' hr
termination_by a.right.val-a.left.val
decreasing_by
  change a.left.val < b.left.val at bl
  change b.right.val < a.right.val at br'
  have := b.ordered
  change b.left.val < b.right.val at this
  omega

/-- B1 of the proposed bottom-chain argument. Endpoints in a consecutive
alternating C,G run must have opposite parity. Any allowed internal arc
therefore encloses a G, which cannot obtain a partner without a shorter arc. -/
theorem alternating_run {θ} (positive : 0 < θ) {S : SecondaryStructure n}
    (valid : SpanValid θ S) (lo hi : Nat) (phase : Nat) (opposite : ∀ a ∈ S.arcs,
      lo ≤ a.left.val → a.right.val < hi → a.left.val % 2 ≠ a.right.val % 2)
    (sat : ∀ i : Fin n, lo ≤ i.val → i.val < hi → i.val % 2 = phase % 2 →
      ∃ b ∈ S.arcs, b.Incident i) :
    ∀ a ∈ S.arcs, lo ≤ a.left.val → a.right.val < hi → False := by
  apply no_internal
  intro a ha hl hr
  have span := valid a ha
  have par := opposite a ha hl hr
  have width : a.left.val+2 < a.right.val := by omega
  let j := if (a.left.val+1)%2 = phase%2 then a.left.val+1 else a.left.val+2
  have pj : j % 2 = phase % 2 := by dsimp [j]; split <;> omega
  have lt : a.left.val < j ∧ j < a.right.val := by dsimp [j]; split <;> omega
  let i : Fin n := ⟨j,lt.2.trans a.right.isLt⟩
  exact ⟨i,lt,sat i (hl.trans lt.1.le) (lt.2.trans hr) pj⟩

/-- A symmetric partial bijection on positions, read directly from the
existing arc set. -/
def Partners (S : SecondaryStructure n) (i j : Fin n) :=
  ∃ a ∈ S.arcs, (i = a.left ∧ j = a.right) ∨ (i = a.right ∧ j = a.left)

private theorem Partners.symm {S : SecondaryStructure n} {i j : Fin n} (h : Partners S i j) :
    Partners S j i := by
  obtain ⟨a,ha,e|e⟩ := h
  · exact ⟨a,ha,.inr e.symm⟩
  · exact ⟨a,ha,.inl e.symm⟩

private theorem Partners.unique {S : SecondaryStructure n} {i j k : Fin n}
    (h : Partners S i j) (g : Partners S i k) : j = k := by
  obtain ⟨a,ha,ea⟩ := h
  obtain ⟨b,hb,eb⟩ := g
  have eq : a = b := S.isPartialMatching ha hb ⟨i,ea.elim (fun h => .inl h.1) (fun h => .inr h.1),
    eb.elim (fun h => .inl h.1) (fun h => .inr h.1)⟩
  subst b
  have ne := ne_of_lt a.ordered
  rcases ea with h|h <;> rcases eb with e|e <;> grind

private theorem Partners.within {S : SecondaryStructure n} {a : Arc n} (ha : a ∈ S.arcs)
    {i j : Fin n} (hi : Interior a i) (h : Partners S i j) : Interior a j := by
  obtain ⟨b,hb,e|e⟩ := h
  · exact e.2.symm ▸ (inside_arc ha hb hi (.inl e.1)).2
  · exact e.2.symm ▸ (inside_arc ha hb hi (.inr e.1)).1

/-- On any interval enclosed by a rival arc, all saturated sites from X
pair injectively into sites from Y. The converse inequality may lose only
as many sites as are unmatched globally. X and Y can be individual bases
or unions of classes, and can already exclude blocked positions. -/
theorem inside_counts {S : SecondaryStructure n} {a : Arc n} (ha : a ∈ S.arcs)
    (X Y : Finset (Fin n)) (sat : ∀ i ∈ X, ∃ j ∈ Y, Partners S i j) :
    let inner (P : Finset (Fin n)) := P.filter (fun i => a.left < i ∧ i < a.right)
    (inner X).card ≤ (inner Y).card ∧ (inner Y).card ≤ (inner X).card+(Y.card-X.card) := by
  classical
  dsimp only
  let f (i : Fin n) := if h : i ∈ X then (sat i h).choose else i
  have which (i) (hi : i ∈ X) : f i ∈ Y ∧ Partners S i (f i) := by
    simpa [f,hi] using (sat i hi).choose_spec
  have inj : Set.InjOn f (↑X : Set (Fin n)) := by
    intro i hi j hj eq
    exact (which i hi).2.symm.unique (eq.symm ▸ (which j hj).2.symm)
  let XI := X.filter (fun i => a.left < i ∧ i < a.right)
  let YI := Y.filter (fun i => a.left < i ∧ i < a.right)
  have incl : X.image f ⊆ Y := by
    intro j hj
    obtain ⟨i,hi,rfl⟩ := Finset.mem_image.mp hj
    exact (which i hi).1
  have innerSub : XI.image f ⊆ YI := by
    intro j hj
    obtain ⟨i,hi,rfl⟩ := Finset.mem_image.mp hj
    obtain ⟨hx,inside⟩ := Finset.mem_filter.mp hi
    exact Finset.mem_filter.mpr ⟨(which i hx).1, (which i hx).2.within ha inside⟩
  have lostSub : YI \ (XI.image f) ⊆ Y \ (X.image f) := by
    intro j hj
    obtain ⟨hy,miss⟩ := Finset.mem_sdiff.mp hj
    obtain ⟨hy',inside⟩ := Finset.mem_filter.mp hy
    refine Finset.mem_sdiff.mpr ⟨hy',?_⟩
    rintro hit
    obtain ⟨i,hi,rfl⟩ := Finset.mem_image.mp hit
    have pr := (which i hi).2.symm
    exact miss (Finset.mem_image_of_mem f (Finset.mem_filter.mpr ⟨hi,pr.within ha inside⟩))
  have card := Finset.card_image_of_injOn inj
  have cardI : (XI.image f).card = XI.card := Finset.card_image_of_injOn (inj.mono (Finset.filter_subset _ _))
  have le := Finset.card_le_card innerSub
  have lost := Finset.card_le_card lostSub
  rw [Finset.card_sdiff_of_subset innerSub,Finset.card_sdiff_of_subset incl,card,cardI] at lost
  rw [cardI] at le
  exact ⟨le,by change YI.card ≤ XI.card+_; omega⟩

#print axioms inside_counts

#print axioms alternating_run
end RNA.Hairpin.Locality.Segment
