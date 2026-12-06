import WobbleModels.G1NineDesign
/-!
# Stack insertion in the class G1

`insertStack T a ha` inserts one pair immediately inside the pair `a` of `T`.
The same target results from an insertion immediately outside `a`.
The insertion adds one face with paired degree two and no unpaired site, so it
preserves `G1` and the branch count.  With `nine_allC`, every expanded target
with at most nine branching faces has a design in both wobble models.
-/
namespace SixPair.StackInsert
open RNA Presentation
variable {n : Nat}

/-- New position of an old site: one place is added after `a.left` and one
place is added before `a.right`. -/
def move (a : Arc n) (i : Fin n) : Fin (n+2) :=
  ⟨i.val + (if a.left < i then 1 else 0) + (if a.right ≤ i then 1 else 0), by
    have := i.isLt; split_ifs <;> omega⟩

theorem move_spec (a : Arc n) (i : Fin n) :
    (i.val ≤ a.left.val ∧ (move a i).val = i.val) ∨
    (a.left.val < i.val ∧ i.val < a.right.val ∧ (move a i).val = i.val+1) ∨
    (a.right.val ≤ i.val ∧ (move a i).val = i.val+2) := by
  have o : a.left.val < a.right.val := a.ordered
  unfold move
  simp only [Fin.lt_def, Fin.le_def]
  split_ifs <;> omega

theorem move_lt (a : Arc n) (i j : Fin n) : move a i < move a j ↔ i < j := by
  have hi := move_spec a i
  have hj := move_spec a j
  have o : a.left.val < a.right.val := a.ordered
  simp only [Fin.lt_def]
  omega

theorem move_injective (a : Arc n) : Function.Injective (move a) := by
  intro i j h
  have h1 := move_lt a i j
  have h2 := move_lt a j i
  rw [h] at h1 h2
  simp only [lt_self_iff_false, false_iff, Fin.lt_def] at h1 h2
  exact Fin.ext (by omega)

def moveArc (a b : Arc n) : Arc (n+2) :=
  ⟨move a b.left, move a b.right, (move_lt a _ _).mpr b.ordered⟩

theorem moveArc_injective (a : Arc n) : Function.Injective (moveArc a) := by
  intro b c h
  exact Arc.ext (move_injective a (congrArg Arc.left h)) (move_injective a (congrArg Arc.right h))

/-- The inserted pair. -/
def newArc (a : Arc n) : Arc (n+2) :=
  ⟨⟨a.left.val+1, by omega⟩, ⟨a.right.val+1, by omega⟩, by
    have o : a.left.val < a.right.val := a.ordered
    simp only [Fin.lt_def]; omega⟩

theorem move_ne_left (a : Arc n) (i : Fin n) : move a i ≠ (newArc a).left := by
  intro h
  have := congrArg Fin.val h
  have s := move_spec a i
  have o : a.left.val < a.right.val := a.ordered
  simp only [newArc] at this
  omega

theorem move_ne_right (a : Arc n) (i : Fin n) : move a i ≠ (newArc a).right := by
  intro h
  have := congrArg Fin.val h
  have s := move_spec a i
  have o : a.left.val < a.right.val := a.ordered
  simp only [newArc] at this
  omega

/-- Every site of the expanded target is an old site or an end of the new pair. -/
theorem site_cases (a : Arc n) (j : Fin (n+2)) :
    (∃ i, j = move a i) ∨ (newArc a).Incident j := by
  have o : a.left.val < a.right.val := a.ordered
  have r := a.right.isLt
  have hj := j.isLt
  by_cases h1 : j.val = a.left.val+1
  · exact Or.inr (Or.inl (Fin.ext h1))
  by_cases h2 : j.val = a.right.val+1
  · exact Or.inr (Or.inr (Fin.ext h2))
  left
  by_cases h3 : j.val ≤ a.left.val
  · refine ⟨⟨j.val, by omega⟩, Fin.ext ?_⟩
    have s := move_spec a ⟨j.val, by omega⟩
    simp only at s; omega
  by_cases h4 : j.val ≤ a.right.val
  · refine ⟨⟨j.val-1, by omega⟩, Fin.ext ?_⟩
    have s := move_spec a ⟨j.val-1, by omega⟩
    simp only at s; omega
  · refine ⟨⟨j.val-2, by omega⟩, Fin.ext ?_⟩
    have s := move_spec a ⟨j.val-2, by omega⟩
    simp only at s; omega

theorem new_not_share (a b : Arc n) : ¬ (newArc a).ShareEndpoint (moveArc a b) := by
  rintro ⟨p, hp, hq⟩
  rcases hq with rfl | rfl <;> rcases hp with h | h
  · exact move_ne_left a _ h
  · exact move_ne_right a _ h
  · exact move_ne_left a _ h
  · exact move_ne_right a _ h

theorem new_not_cross {T : SecondaryStructure n} {a b : Arc n} (ha : a ∈ T.arcs)
    (hb : b ∈ T.arcs) : ¬ (newArc a).Crosses (moveArc a b) := by
  have l := move_spec a b.left
  have r := move_spec a b.right
  have oa : a.left.val < a.right.val := a.ordered
  have ob : b.left.val < b.right.val := b.ordered
  have lam := pairedNode_laminar T ⟨a,ha⟩ ⟨b,hb⟩
  simp only [Subtype.mk.injEq, Fin.lt_def] at lam
  simp only [Arc.Crosses, newArc, moveArc, Fin.lt_def]
  rcases lam with rfl | lam | lam | lam | lam <;> omega

/-- Insert one pair immediately inside `a`. -/
def insertStack (T : SecondaryStructure n) (a : Arc n) (ha : a ∈ T.arcs) :
    SecondaryStructure (n+2) where
  arcs := insert (newArc a) (T.arcs.map ⟨moveArc a, moveArc_injective a⟩)
  isPartialMatching := by
    intro b hb c hc hit
    rcases Finset.mem_insert.mp hb with rfl | hb <;> rcases Finset.mem_insert.mp hc with rfl | hc
    · rfl
    · obtain ⟨c,_,rfl⟩ := Finset.mem_map.mp hc
      exact (new_not_share a c hit).elim
    · obtain ⟨b,_,rfl⟩ := Finset.mem_map.mp hb
      exact (new_not_share a b (Arc.shareEndpoint_symm.mp hit)).elim
    · obtain ⟨b,mb,rfl⟩ := Finset.mem_map.mp hb
      obtain ⟨c,mc,rfl⟩ := Finset.mem_map.mp hc
      refine congrArg (moveArc a) (T.isPartialMatching mb mc ?_)
      obtain ⟨p,hp,hq⟩ := hit
      rcases hp with rfl | rfl <;> rcases hq with h | h
      · exact ⟨_, Or.inl rfl, Or.inl (move_injective a h)⟩
      · exact ⟨_, Or.inl rfl, Or.inr (move_injective a h)⟩
      · exact ⟨_, Or.inr rfl, Or.inl (move_injective a h)⟩
      · exact ⟨_, Or.inr rfl, Or.inr (move_injective a h)⟩
  isNoncrossing := by
    intro b hb c hc hit
    rcases Finset.mem_insert.mp hb with rfl | hb <;> rcases Finset.mem_insert.mp hc with rfl | hc
    · exact Arc.not_crosses_self _ hit
    · obtain ⟨c,mc,rfl⟩ := Finset.mem_map.mp hc
      exact new_not_cross ha mc hit
    · obtain ⟨b,mb,rfl⟩ := Finset.mem_map.mp hb
      exact new_not_cross ha mb (Arc.crosses_symm.mp hit)
    · obtain ⟨b,mb,rfl⟩ := Finset.mem_map.mp hb
      obtain ⟨c,mc,rfl⟩ := Finset.mem_map.mp hc
      refine T.isNoncrossing mb mc ?_
      change (moveArc a b).Crosses (moveArc a c) at hit
      simpa only [Arc.Crosses, moveArc, move_lt] using hit

section faces
variable (T : SecondaryStructure n) (a : Arc n) (ha : a ∈ T.arcs)

/-- The new pair as a node. -/
def fresh : PairedNode (insertStack T a ha) := ⟨newArc a, Finset.mem_insert_self _ _⟩

/-- An old pair as a node of the expanded target. -/
def keep (b : PairedNode T) : PairedNode (insertStack T a ha) :=
  ⟨moveArc a b.val, Finset.mem_insert_of_mem (Finset.mem_map.mpr ⟨b.val, b.property, rfl⟩)⟩

theorem keep_injective : Function.Injective (keep T a ha) := fun _ _ h =>
  Subtype.ext (moveArc_injective a (congrArg Subtype.val h))

theorem keep_ne_fresh (b : PairedNode T) : keep T a ha b ≠ fresh T a ha := fun h =>
  move_ne_left a _ (congrArg (fun x => x.val.left) h)

theorem node_cases (c : PairedNode (insertStack T a ha)) :
    c = fresh T a ha ∨ ∃ b, c = keep T a ha b := by
  rcases Finset.mem_insert.mp c.property with h | h
  · exact Or.inl (Subtype.ext h)
  · obtain ⟨b,hb,e⟩ := Finset.mem_map.mp h
    exact Or.inr ⟨⟨b,hb⟩, Subtype.ext e.symm⟩

theorem free_iff (i : Fin n) :
    (insertStack T a ha).positionPaired (move a i) ↔ T.positionPaired i := by
  constructor
  · rintro ⟨b,hb,hi⟩
    rcases Finset.mem_insert.mp hb with rfl | hb
    · rcases hi with h | h
      · exact (move_ne_left a i h).elim
      · exact (move_ne_right a i h).elim
    · obtain ⟨c,hc,rfl⟩ := Finset.mem_map.mp hb
      rcases hi with h | h
      · exact ⟨c,hc,Or.inl (move_injective a h)⟩
      · exact ⟨c,hc,Or.inr (move_injective a h)⟩
  · rintro ⟨c,hc,hi⟩
    refine ⟨moveArc a c, (keep T a ha ⟨c,hc⟩).property, ?_⟩
    rcases hi with rfl | rfl
    · exact Or.inl rfl
    · exact Or.inr rfl

/-- An old child as a child in the expanded target. -/
def lift : NonRootNode T → NonRootNode (insertStack T a ha)
  | .inl b => .inl (keep T a ha b)
  | .inr u => .inr ⟨move a u.val, fun h => u.property ((free_iff T a ha _).mp h)⟩

open Classical in
/-- An old face in the expanded target.  The inner face of `a` is now the
inner face of the new pair. -/
noncomputable def face : PairedOrRootNode T → PairedOrRootNode (insertStack T a ha)
  | none => none
  | some b => if b.val = a then some (fresh T a ha) else some (keep T a ha b)

theorem face_self (h : a ∈ T.arcs) : face T a ha (some ⟨a,h⟩) = some (fresh T a ha) := by
  simp [face]

theorem face_ne {b : PairedNode T} (h : b.val ≠ a) :
    face T a ha (some b) = some (keep T a ha b) := by simp [face, h]

theorem face_injective : Function.Injective (face T a ha) := by
  intro p q h
  rcases p with _ | p <;> rcases q with _ | q
  · rfl
  · by_cases e : q.val = a <;> simp [face, e] at h
  · by_cases e : p.val = a <;> simp [face, e] at h
  · by_cases e : p.val = a <;> by_cases e' : q.val = a
    · exact congrArg some (Subtype.ext (e.trans e'.symm))
    · rw [face, face, ite_eq_left e, ite_eq_right e'] at h
      exact (keep_ne_fresh T a ha q (Option.some.inj h).symm).elim
    · rw [face, face, ite_eq_right e, ite_eq_left e'] at h
      exact (keep_ne_fresh T a ha p (Option.some.inj h)).elim
    · rw [face, face, ite_eq_right e, ite_eq_right e'] at h
      exact congrArg some (keep_injective T a ha (Option.some.inj h))

/-- The only new face lies between `a` and the new pair. -/
theorem face_cases (q : PairedOrRootNode (insertStack T a ha)) :
    q = some (keep T a ha ⟨a,ha⟩) ∨ ∃ p, q = face T a ha p := by
  rcases q with _ | q
  · exact Or.inr ⟨none, rfl⟩
  rcases node_cases T a ha q with rfl | ⟨b,rfl⟩
  · exact Or.inr ⟨some ⟨a,ha⟩, (face_self T a ha ha).symm⟩
  · by_cases e : b.val = a
    · exact Or.inl (by congr 2; exact Subtype.ext e)
    · exact Or.inr ⟨some b, (face_ne T a ha e).symm⟩

theorem middle_ne_face (p : PairedOrRootNode T) :
    some (keep T a ha ⟨a,ha⟩) ≠ face T a ha p := by
  intro h
  rcases p with _ | p
  · simp [face] at h
  by_cases e : p.val = a
  · rw [face, ite_eq_left e] at h
    exact keep_ne_fresh T a ha _ (Option.some.inj h)
  · rw [face, ite_eq_right e] at h
    exact e (congrArg Subtype.val (keep_injective T a ha (Option.some.inj h))).symm

theorem contains_lift (b : PairedNode T) (c : NonRootNode T) :
    PairedNode.StrictlyContains _ (keep T a ha b) (lift T a ha c) ↔
      PairedNode.StrictlyContains T b c := by
  rcases c with c | c <;>
    simp only [PairedNode.StrictlyContains, lift, keep, moveArc, move_lt]

theorem fresh_contains_lift (c : NonRootNode T) :
    PairedNode.StrictlyContains _ (fresh T a ha) (lift T a ha c) ↔
      PairedNode.StrictlyContains T ⟨a,ha⟩ c := by
  have oa : a.left.val < a.right.val := a.ordered
  rcases c with c | c
  · have l := move_spec a c.val.left
    have r := move_spec a c.val.right
    have oc : c.val.left.val < c.val.right.val := c.val.ordered
    simp only [PairedNode.StrictlyContains, lift, keep, fresh, moveArc, newArc, Fin.lt_def]
    omega
  · have l := move_spec a c.val
    simp only [PairedNode.StrictlyContains, lift, fresh, newArc, Fin.lt_def]
    omega

theorem contains_fresh (b : PairedNode T) :
    PairedNode.StrictlyContains _ (keep T a ha b) (.inl (fresh T a ha)) ↔
      b = ⟨a,ha⟩ ∨ PairedNode.StrictlyContains T b (.inl ⟨a,ha⟩) := by
  have l := move_spec a b.val.left
  have r := move_spec a b.val.right
  have oa : a.left.val < a.right.val := a.ordered
  have ob : b.val.left.val < b.val.right.val := b.val.ordered
  rcases pairedNode_laminar T b ⟨a,ha⟩ with rfl | h
  · simp only [true_or, iff_true, PairedNode.StrictlyContains, keep, fresh, moveArc, newArc,
      Fin.lt_def] at *
    omega
  · have ne : b ≠ ⟨a,ha⟩ := by
      rintro rfl
      simp only [Fin.lt_def] at h
      omega
    simp only [ne, false_or, PairedNode.StrictlyContains, keep, fresh, moveArc, newArc,
      Fin.lt_def] at *
    omega

theorem parent_lift (c : NonRootNode T) :
    parent _ (lift T a ha c) = face T a ha (parent T c) := by
  rw [parent_eq_iff_isParent]
  have spec := parent_isParent T c
  cases hp : parent T c with
  | none =>
      rw [hp] at spec
      intro q hq
      rcases node_cases T a ha q with rfl | ⟨b,rfl⟩
      · exact spec _ ((fresh_contains_lift T a ha c).mp hq)
      · exact spec _ ((contains_lift T a ha b c).mp hq)
  | some p =>
      rw [hp] at spec
      obtain ⟨inside, least⟩ := spec
      by_cases e : p = ⟨a,ha⟩
      · subst e
        rw [face_self]
        refine ⟨(fresh_contains_lift T a ha c).mpr inside, ?_⟩
        intro q hq
        rcases node_cases T a ha q with rfl | ⟨b,rfl⟩
        · exact Or.inl rfl
        · exact Or.inr ((contains_fresh T a ha b).mpr
            (least b ((contains_lift T a ha b c).mp hq)))
      · rw [face_ne T a ha (fun h => e (Subtype.ext h))]
        refine ⟨(contains_lift T a ha p c).mpr inside, ?_⟩
        intro q hq
        rcases node_cases T a ha q with rfl | ⟨b,rfl⟩
        · rcases least _ ((fresh_contains_lift T a ha c).mp hq) with h | h
          · exact (e h.symm).elim
          · exact Or.inr ((fresh_contains_lift T a ha (.inl p)).mpr h)
        · rcases least _ ((contains_lift T a ha b c).mp hq) with h | h
          · exact Or.inl (congrArg _ h)
          · exact Or.inr ((contains_lift T a ha b (.inl p)).mpr h)

theorem parent_fresh :
    parent _ (.inl (fresh T a ha)) = some (keep T a ha ⟨a,ha⟩) := by
  rw [parent_eq_iff_isParent]
  refine ⟨(contains_fresh T a ha _).mpr (Or.inl rfl), ?_⟩
  intro q hq
  rcases node_cases T a ha q with rfl | ⟨b,rfl⟩
  · exact (lt_irrefl _ hq.1).elim
  · rcases (contains_fresh T a ha b).mp hq with h | h
    · exact Or.inl (congrArg _ h)
    · exact Or.inr ((contains_lift T a ha b (.inl ⟨a,ha⟩)).mpr h)

theorem childCount_face (p : PairedOrRootNode T) :
    pairedChildCount _ (face T a ha p) = pairedChildCount T p := by
  have e : pairedChildren _ (face T a ha p) =
      (pairedChildren T p).map ⟨keep T a ha, keep_injective T a ha⟩ := by
    ext c
    simp only [pairedChildren, Finset.mem_filter, Finset.mem_univ, true_and, Finset.mem_map,
      Function.Embedding.coeFn_mk]
    constructor
    · intro h
      rcases node_cases T a ha c with rfl | ⟨b,rfl⟩
      · rw [parent_fresh] at h
        exact (middle_ne_face T a ha p h).elim
      · exact ⟨b, face_injective T a ha ((parent_lift T a ha (.inl b)).symm.trans h), rfl⟩
    · rintro ⟨b,h,rfl⟩
      exact (parent_lift T a ha (.inl b)).trans (congrArg _ h)
  rw [pairedChildCount, e, Finset.card_map]
  rfl

theorem degree_face (p : PairedOrRootNode T) :
    pairedDegree _ (face T a ha p) = pairedDegree T p := by
  have h := childCount_face T a ha p
  rcases p with _ | p
  · exact h
  · by_cases e : p.val = a
    · rw [face, ite_eq_left e] at h ⊢
      exact congrArg (1 + ·) h
    · rw [face, ite_eq_right e] at h ⊢
      exact congrArg (1 + ·) h

theorem degree_middle : pairedDegree _ (some (keep T a ha ⟨a,ha⟩)) = 2 := by
  have e : pairedChildren _ (some (keep T a ha ⟨a,ha⟩)) = {fresh T a ha} := by
    ext c
    simp only [pairedChildren, Finset.mem_filter, Finset.mem_univ, true_and, Finset.mem_singleton]
    constructor
    · intro h
      rcases node_cases T a ha c with rfl | ⟨b,rfl⟩
      · rfl
      · exact (middle_ne_face T a ha _ (h.symm.trans (parent_lift T a ha (.inl b)))).elim
    · rintro rfl
      exact parent_fresh T a ha
  rw [pairedDegree, pairedChildCount, e, Finset.card_singleton]

/-- A face with an unpaired site is an old face with an unpaired site. -/
theorem dotted (q : PairedOrRootNode (insertStack T a ha)) (h : HasUnpairedChild _ q) :
    ∃ p, q = face T a ha p ∧ HasUnpairedChild T p := by
  obtain ⟨u,hu⟩ := h
  simp only [unpairedChildren, Finset.mem_filter, Finset.mem_univ, true_and] at hu
  rcases site_cases a u.val with ⟨i,hi⟩ | h
  · have free : ¬ T.positionPaired i := fun h =>
      u.property (hi ▸ (free_iff T a ha i).mpr h)
    refine ⟨parent T (.inr ⟨i,free⟩), ?_, ⟨i,free⟩, by simp [unpairedChildren]⟩
    rw [← hu, ← parent_lift]
    exact congrArg (fun x => parent _ (.inr x)) (Subtype.ext hi)
  · exact (u.property ⟨newArc a, Finset.mem_insert_self _ _, h⟩).elim

private theorem child_face {p q : PairedOrRootNode T}
    (h : ∃ c : PairedNode (insertStack T a ha), face T a ha p = some c ∧
      parent _ (.inl c) = face T a ha q) :
    ∃ c : PairedNode T, p = some c ∧ parent T (.inl c) = q := by
  obtain ⟨c,hc,hq⟩ := h
  rcases node_cases T a ha c with rfl | ⟨b,rfl⟩
  · rw [parent_fresh] at hq
    exact (middle_ne_face T a ha q hq).elim
  · have hb : b.val ≠ a := by
      intro e
      have : b = ⟨a,ha⟩ := Subtype.ext e
      subst this
      exact middle_ne_face T a ha p hc.symm
    refine ⟨b, face_injective T a ha (hc.trans (face_ne T a ha hb).symm), ?_⟩
    exact face_injective T a ha ((parent_lift T a ha (.inl b)).symm.trans hq)

/-- The insertion does not make two old faces adjacent. -/
theorem adjacent_face {p q : PairedOrRootNode T}
    (h : Adjacent _ (face T a ha p) (face T a ha q)) : Adjacent T p q :=
  h.imp (child_face T a ha) (child_face T a ha)

theorem g1_insert (g : G1 T) : G1 (insertStack T a ha) := by
  constructor
  · intro q
    rcases face_cases T a ha q with rfl | ⟨p,rfl⟩
    · rw [degree_middle]; decide
    · rw [degree_face]; exact g.1 p
  · intro p q dots branch
    obtain ⟨p,rfl,old⟩ := dotted T a ha p dots
    rcases face_cases T a ha q with rfl | ⟨q,rfl⟩
    · rw [degree_middle] at branch; omega
    · rw [degree_face] at branch
      obtain ⟨ne,far⟩ := g.2 p q old branch
      exact ⟨fun e => ne (face_injective T a ha e), fun h => far (adjacent_face T a ha h)⟩

theorem branchCount_insert : branchCount (insertStack T a ha) = branchCount T := by
  have e : Finset.univ.filter (fun q => 3 ≤ pairedDegree (insertStack T a ha) q) =
      (Finset.univ.filter (fun p => 3 ≤ pairedDegree T p)).map
        ⟨face T a ha, face_injective T a ha⟩ := by
    ext q
    simp only [Finset.mem_filter, Finset.mem_univ, true_and, Finset.mem_map,
      Function.Embedding.coeFn_mk]
    constructor
    · intro h
      rcases face_cases T a ha q with rfl | ⟨p,rfl⟩
      · rw [degree_middle] at h; omega
      · exact ⟨p, (degree_face T a ha p) ▸ h, rfl⟩
    · rintro ⟨p,h,rfl⟩
      rwa [degree_face]
  rw [branchCount, e, Finset.card_map]
  rfl

/-- Stack insertion preserves designability for targets in `G1` with at most
nine branching faces.  One word designs the expanded target in both models. -/
theorem nine_insert (g : G1 T) (nine : branchCount T ≤ 9) :
    AllCDesign (insertStack T a ha) :=
  Planted.nine_allC _ _ (g1_insert T a ha g) ((branchCount_insert T a ha).trans_le nine)

end faces

/-- Targets that result from `T` by a finite sequence of stack insertions. -/
inductive Expands : {m n : Nat} → SecondaryStructure m → SecondaryStructure n → Prop
  | refl {n : Nat} (T : SecondaryStructure n) : Expands T T
  | step {m n : Nat} {S : SecondaryStructure m} {T : SecondaryStructure n}
      (e : Expands S T) (a : Arc n) (ha : a ∈ T.arcs) : Expands S (insertStack T a ha)

theorem expands_invariant {m n : Nat} {S : SecondaryStructure m} {T : SecondaryStructure n}
    (e : Expands S T) (g : G1 S) : G1 T ∧ branchCount T = branchCount S := by
  induction e with
  | refl => exact ⟨g, rfl⟩
  | step _ a ha ih =>
      exact ⟨g1_insert _ a ha (ih g).1, (branchCount_insert _ a ha).trans (ih g).2⟩

/-- Any number of stack insertions preserves designability in this class. -/
theorem nine_expands {m n : Nat} {S : SecondaryStructure m} {T : SecondaryStructure n}
    (e : Expands S T) (g : G1 S) (nine : branchCount S ≤ 9) : AllCDesign T :=
  have h := expands_invariant e g
  Planted.nine_allC _ _ h.1 (h.2.trans_le nine)

#print axioms g1_insert
#print axioms branchCount_insert
#print axioms nine_insert
#print axioms nine_expands
end SixPair.StackInsert
