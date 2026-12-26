import HairpinMinimum.SiteDeletion
import HairpinMinimum.BlockedRun
namespace RNA.Hairpin.Locality.Forest

private def both (v : Nat → Nat) (a : Nat × Nat) := (v a.1,v a.2)

private theorem translate (f : Forest) (a b : Nat) (v : Nat → Nat)
    (agree : ∀ j < f.symbols.length, v (a+j) = b+j) :
    (f.endpoints a).map (both v) = f.endpoints b := by
  induction f generalizing a b with
  | nil => rfl
  | dot r ih | blocked r ih =>
    apply ih
    intro j hj
    simpa [Nat.add_assoc,Nat.add_comm 1 j] using agree (1+j) (by simp [symbols]; omega)
  | pair i r ii ir =>
    simp only [symbols,List.length_cons,List.length_append] at agree
    simp only [endpoints,List.cons_append,List.map_cons,List.map_append,both,List.cons.injEq,Prod.mk.injEq]
    refine ⟨⟨by simpa using agree 0 (by omega),by simpa [Nat.add_assoc] using agree (1+i.symbols.length) (by omega)⟩,?_⟩
    congr 1
    · apply ii
      intro j hj
      simpa [Nat.add_assoc] using agree (1+j) (by omega)
    · apply ir
      intro j hj
      simpa [Nat.add_assoc] using agree (2+i.symbols.length+j) (by omega)

private def jump (k j : Nat) := if j < k then j else j+1

private theorem Delete.transport {g k t} (d : Delete g k t) (a b : Nat) (v : Nat → Nat)
    (agree : ∀ j < t.symbols.length, v (a+j) = b+jump k j) :
    (t.endpoints a).map (both v) = g.endpoints b := by
  induction d generalizing a b with
  | dotHead r | blockedHead r =>
    apply translate
    intro j hj
    simpa [jump,Nat.add_comm j 1,Nat.add_assoc] using agree j hj
  | dotTail d ih | blockedTail d ih =>
    apply ih
    intro j hj
    have h := agree (1+j) (by simp [symbols]; omega)
    simp only [jump,Nat.add_assoc] at h ⊢
    split at h <;> split <;> omega
  | @inside i k t r d ih =>
    have sz := d.size
    simp only [symbols,List.length_cons,List.length_append] at agree
    simp only [endpoints,List.cons_append,List.map_cons,List.map_append,both,List.cons.injEq,Prod.mk.injEq]
    refine ⟨⟨by simpa [jump] using agree 0 (by omega),?_⟩,?_⟩
    · have h := agree (1+t.symbols.length) (by omega)
      simp only [jump,Nat.add_assoc] at h
      simp only [Nat.add_assoc]
      split at h <;> omega
    congr 1
    · apply ih
      intro j hj
      have h := agree (1+j) (by omega)
      simp only [jump,Nat.add_assoc] at h ⊢
      split at h <;> split <;> omega
    · apply translate
      intro j hj
      have h := agree (2+t.symbols.length+j) (by omega)
      simp only [jump,Nat.add_assoc] at h
      simp only [Nat.add_assoc]
      split at h <;> omega
  | @rest r k t i d ih =>
    simp only [symbols,List.length_cons,List.length_append] at agree
    simp only [endpoints,List.cons_append,List.map_cons,List.map_append,both,List.cons.injEq,Prod.mk.injEq]
    refine ⟨⟨by simpa [jump,show 0 < i.symbols.length+2+k by omega] using agree 0 (by omega),?_⟩,?_⟩
    · have h := agree (1+i.symbols.length) (by omega)
      simp only [jump,Nat.add_assoc] at h
      simp only [Nat.add_assoc]
      split at h <;> omega
    congr 1
    · apply translate
      intro j hj
      have h := agree (1+j) (by omega)
      simp only [jump,Nat.add_assoc] at h
      simp only [Nat.add_assoc]
      split at h <;> omega
    · apply ih
      intro j hj
      have h := agree (2+i.symbols.length+j) (by omega)
      simp only [jump,Nat.add_assoc] at h ⊢
      split at h <;> split <;> omega

private theorem Delete.erase_symbols {g k t} (d : Delete g k t) :
    t.symbols = g.symbols.eraseIdx k := by
  induction d with
  | dotHead | blockedHead => rfl
  | dotTail _ ih => exact congrArg (List.cons '.') ih
  | blockedTail _ ih => exact congrArg (List.cons 'x') ih
  | inside d ih =>
    simp [symbols,List.eraseIdx_append_of_lt_length d.size.2.2,ih]
  | @rest r k t i d ih =>
    rw [show i.symbols.length+2+k = (i.symbols.length+1+k)+1 by omega]
    simp [symbols,List.eraseIdx_append_of_length_le (by omega : i.symbols.length ≤ i.symbols.length+1+k),
      show i.symbols.length+1+k-i.symbols.length = k+1 by omega,ih]

private theorem jump_strict (k) : StrictMono (jump k) := by
  intro i j h
  simp only [jump]
  split <;> split <;> omega

private def Delete.emb {g k t} (d : Delete g k t) : Fin t.symbols.length ↪o Fin g.symbols.length :=
  OrderEmbedding.ofStrictMono (fun i => ⟨jump k i.val,by
    have := i.isLt
    have := d.size
    unfold jump
    split <;> omega⟩) (fun _ _ h => jump_strict k h)

private theorem Delete.masks {g k t} (d : Delete g k t) : g.mask ∘ d.emb = t.mask := by
  funext j
  have hj : jump k j.val < g.symbols.length := (d.emb j).isLt
  change (g.symbols[jump k j.val] == 'x') = (t.symbols[j.val] == 'x')
  congr 1
  apply Option.some.inj
  simp only [← List.getElem?_eq_getElem]
  generalize j.val = idx
  rw [d.erase_symbols,List.getElem?_eraseIdx]
  unfold jump
  split <;> rfl

private theorem bounds (f : Forest) (p) {a} (h : a ∈ f.endpoints p) :
    p ≤ a.1 ∧ a.1 < a.2 ∧ a.2 < p+f.symbols.length := by
  induction f generalizing p with
  | nil => simp [endpoints] at h
  | dot r ih | blocked r ih =>
    have := ih (p+1) h
    simp only [symbols,List.length_cons]
    omega
  | pair i r ii ir =>
    simp only [endpoints,List.mem_cons,List.mem_append,or_assoc] at h
    simp only [symbols,List.length_cons,List.length_append]
    rcases h with rfl | h | h
    · simp; omega
    · have := ii _ h; omega
    · have := ir _ h; omega

theorem Delete.restrict_design {θ g k t} (d : Delete g k t) (v : valid θ t)
    (design : Designable θ g) : Designable θ t := by
  obtain ⟨T,geo,w,hw⟩ := design
  let e := d.emb
  have ep : (t.endpoints 0).map (both (jump k)) = g.endpoints 0 :=
    d.transport 0 0 _ (by simp)
  have iffmem (a : Arc g.symbols.length) :
      a ∈ T.arcs ↔ ∃ p ∈ t.endpoints 0, both (jump k) p = (a.left.val,a.right.val) := by
    rw [← List.mem_map,ep]
    have eq : a ∈ T.arcs ↔ (a.left.val,a.right.val) ∈ geometry T := by
      constructor
      · exact fun h => Finset.mem_image_of_mem _ h
      · intro h
        obtain ⟨b,hb,eq⟩ := Finset.mem_image.mp h
        exact (show b = a from Arc.ext (Fin.ext (congrArg Prod.fst eq)) (Fin.ext (congrArg Prod.snd eq))) ▸ hb
    simpa [geo] using eq
  have smallArc (p : Nat × Nat) (hp : p ∈ t.endpoints 0) :
      ∃ b : Arc t.symbols.length, (b.left.val,b.right.val) = p := by
    have h := bounds t 0 hp
    exact ⟨⟨⟨p.1,by omega⟩,⟨p.2,by omega⟩,h.2.1⟩,rfl⟩
  have range : SecondaryStructure.ArcsInOrderEmbeddingRange e T := by
    intro a ha
    obtain ⟨p,hp,eq⟩ := (iffmem a).mp ha
    obtain ⟨b,rfl⟩ := smallArc p hp
    exact ⟨b,Arc.ext (Fin.ext (congrArg Prod.fst eq)) (Fin.ext (congrArg Prod.snd eq))⟩
  let U := T.pullbackOrderEmbedding e
  have targetEq := T.mapOrderEmbedding_pullbackOrderEmbedding_of_arcsInRange e range
  have mem (b : Arc t.symbols.length) : b ∈ U.arcs ↔ (b.left.val,b.right.val) ∈ t.endpoints 0 := by
    rw [T.mem_pullbackOrderEmbedding_iff,iffmem]
    constructor
    · rintro ⟨⟨l,r⟩,hp,eq⟩
      have hl : l = b.left.val := (jump_strict k).injective (congrArg Prod.fst eq : jump k l = jump k b.left.val)
      have hr : r = b.right.val := (jump_strict k).injective (congrArg Prod.snd eq : jump k r = jump k b.right.val)
      simpa only [hl,hr] using hp
    · intro h
      exact ⟨_,h,rfl⟩
  refine ⟨U,?_,w ∘ e,?_⟩
  · ext p
    simp only [geometry,Finset.mem_image,List.mem_toFinset]
    constructor
    · rintro ⟨b,hb,rfl⟩
      exact (mem b).mp hb
    · intro hp
      obtain ⟨b,rfl⟩ := smallArc p hp
      exact ⟨b,(mem b).mpr hp,rfl⟩
  · rw [← d.masks]
    refine restrict_marked (φ := θ) e g.mask w U (fun b hb => v _ ((mem b).mp hb)) ?_ ?_
    · intro b h
      change jump k b.left.val + θ < jump k b.right.val
      unfold jump
      split <;> split <;> omega
    · exact targetEq ▸ hw

theorem finite_marked_cores_iff_bounded_depth (θ : Nat) :
    {f | Core θ f}.Finite ↔ ∃ d, ∀ f, Core θ f → depth f ≤ d :=
  finite_cores_iff_depth_of_R1 θ (fun d => d.restrict_design)

-- A cut inside a pair whose body contains a nested pair, followed by a
-- different sibling, exercises the inside and rest constructors together.
example : Delete (.pair (.pair nil (.blocked nil)) (.dot nil)) 3
    (.pair (.pair nil nil) (.dot nil)) :=
  .inside (.rest (.blockedHead nil))

-- Equal delimiter counts alone do not ensure the shorter target meets θ.
example : valid 1 (.pair (.dot nil) nil) ∧ ¬ valid 1 (.pair nil nil) := by
  unfold valid
  decide

#print axioms Delete.restrict_design
#print axioms finite_marked_cores_iff_bounded_depth

end RNA.Hairpin.Locality.Forest
