import HairpinMinimum.ContextFrame
namespace RNA.Hairpin.Locality.Forest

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

private def CompatibleIntervals (a b : Nat × Nat) :=
  a = b ∨ a.2 < b.1 ∨ b.2 < a.1 ∨ (a.1 < b.1 ∧ b.2 < a.2) ∨ (b.1 < a.1 ∧ a.2 < b.2)

private theorem intervals (f : Forest) (p) {a b} (ha : a ∈ f.endpoints p) (hb : b ∈ f.endpoints p) :
    CompatibleIntervals a b := by
  induction f generalizing p with
  | nil => simp [endpoints] at ha
  | dot r ih | blocked r ih => exact ih _ ha hb
  | pair i r ii ir =>
    simp only [endpoints,List.mem_cons,List.mem_append,or_assoc] at ha hb
    rcases ha with rfl | ha | ha <;> rcases hb with rfl | hb | hb
    · exact .inl rfl
    · have := bounds i _ hb; unfold CompatibleIntervals; simp; omega
    · have := bounds r _ hb; unfold CompatibleIntervals; simp; omega
    · have := bounds i _ ha; unfold CompatibleIntervals; simp; omega
    · exact ii _ ha hb
    · have := bounds i _ ha; have := bounds r _ hb; unfold CompatibleIntervals; omega
    · have := bounds r _ ha; unfold CompatibleIntervals; simp; omega
    · have := bounds r _ ha; have := bounds i _ hb; unfold CompatibleIntervals; omega
    · exact ir _ ha hb

private def coord {n} (a : Arc n) := (a.left.val,a.right.val)

def target (f : Forest) : SecondaryStructure f.symbols.length where
  arcs := Finset.univ.filter fun a => coord a ∈ f.endpoints 0
  isPartialMatching := by
    intro a ha b hb hit
    have h := intervals _ _ (Finset.mem_filter.mp ha).2 (Finset.mem_filter.mp hb).2
    unfold CompatibleIntervals coord at h
    rcases h with eq | h
    · exact Arc.ext (Fin.ext (congrArg Prod.fst eq)) (Fin.ext (congrArg Prod.snd eq))
    · have oa : a.left.val < a.right.val := a.ordered
      have ob : b.left.val < b.right.val := b.ordered
      rcases hit with ⟨p,hp,hq⟩
      rcases hp with rfl | rfl <;> rcases hq with he | he <;> have := congrArg Fin.val he <;> omega
  isNoncrossing := by
    intro a ha b hb hit
    have h := intervals _ _ (Finset.mem_filter.mp ha).2 (Finset.mem_filter.mp hb).2
    simp only [CompatibleIntervals,coord,Prod.mk.injEq] at h
    simp only [Arc.Crosses,Fin.lt_def] at hit
    omega

private theorem target_mem (f : Forest) (a : Arc f.symbols.length) :
    a ∈ f.target.arcs ↔ coord a ∈ f.endpoints 0 := by simp [target]

theorem target_geometry (f : Forest) : geometry f.target = (f.endpoints 0).toFinset := by
  ext a
  simp only [geometry,Finset.mem_image,List.mem_toFinset]
  constructor
  · rintro ⟨b,hb,rfl⟩
    exact (target_mem _ _).mp hb
  · intro ha
    have h := bounds f 0 ha
    let b : Arc f.symbols.length := ⟨⟨a.1,by omega⟩,⟨a.2,by omega⟩,h.2.1⟩
    exact ⟨b,(target_mem _ _).mpr ha,rfl⟩

private theorem delimiters_at (f : Forest) (p) {a} (ha : a ∈ f.endpoints p) :
    f.symbols[a.1-p]? = some '(' ∧ f.symbols[a.2-p]? = some ')' := by
  induction f generalizing p with
  | nil => simp [endpoints] at ha
  | dot r ih | blocked r ih =>
    have ⟨l,h⟩ := ih (p+1) ha
    have b := bounds r (p+1) ha
    rw [show a.1-p = (a.1-(p+1))+1 by omega,show a.2-p = (a.2-(p+1))+1 by omega]
    exact ⟨l,h⟩
  | pair i r ii ir =>
    simp only [endpoints,List.mem_cons,List.mem_append,or_assoc] at ha
    rcases ha with rfl | ha | ha
    · simp [symbols,show p+1+i.symbols.length-p = i.symbols.length+1 by omega]
    · have ⟨l,h⟩ := ii (p+1) ha
      have b := bounds i (p+1) ha
      rw [show a.1-p = (a.1-(p+1))+1 by omega,show a.2-p = (a.2-(p+1))+1 by omega]
      simpa [symbols,List.getElem?_append_left (by omega : a.1-(p+1) < i.symbols.length),
        List.getElem?_append_left (by omega : a.2-(p+1) < i.symbols.length)] using And.intro l h
    · let q := p+2+i.symbols.length
      have ⟨l,h⟩ := ir q ha
      have b := bounds r q ha
      have one (u : Nat) (hu : q ≤ u) :
          (pair i r).symbols[u-p]? = r.symbols[u-q]? := by
        have eq : u-p = (u-q+1+i.symbols.length)+1 := by unfold q at *; omega
        rw [eq]
        simp [symbols,List.getElem?_append_right (by omega : i.symbols.length ≤ u-q+1+i.symbols.length)]
      exact ⟨(one _ b.1).trans l,(one _ (by omega)).trans h⟩

theorem target_open (f : Forest) (a : Arc f.symbols.length) (ha : a ∈ f.target.arcs) : OpenEnds f.mask a := by
  have ⟨l,r⟩ := delimiters_at _ _ ((target_mem f a).mp ha)
  simp only [coord,Nat.sub_zero,List.getElem?_eq_getElem a.left.isLt,List.getElem?_eq_getElem a.right.isLt,
    Option.some.injEq] at l r
  change (f.symbols[a.left.val] == 'x') = false ∧ (f.symbols[a.right.val] == 'x') = false
  rw [l,r]; decide

theorem target_valid {f θ} (h : valid θ f) : SpanValid θ f.target :=
  fun a ha => h _ ((target_mem _ a).mp ha)

theorem design_iff_word (f : Forest) (θ) : f.Designable θ ↔ ∃ w, MarkedUnique θ f.mask w f.target := by
  constructor
  · rintro ⟨T,gt,w,hw⟩
    exact ⟨w,geometry_injective (gt.trans f.target_geometry.symm) ▸ hw⟩
  · rintro ⟨w,hw⟩
    exact ⟨_,f.target_geometry,w,hw⟩

def TraceExists (g f : Forest) := ∃ e, Trace e f.mask g.mask f.target g.target

theorem edit_trace {g f} (ed : Edit g f) : TraceExists g f := by
  cases ed with
  | dropDot c | dropBlocked c | dropBlock c _ _ | replace c _ _ _ _ _ | markDot c =>
    first
    | exact ⟨_,c.slot_trace _ 0 (Nat.zero_le _) _ _ (target_geometry _) (target_geometry _)⟩
    | exact ⟨_,c.slot_trace _ _ (by assumption) _ _ (target_geometry _) (target_geometry _)⟩
    | exact ⟨_,c.slot_trace (.dot .nil) 1 (by decide) _ _ (target_geometry _) (target_geometry _)⟩
  | restrict c b _ => exact ⟨_,c.crop_trace _ _ _ (target_geometry _) (target_geometry _)⟩

theorem reaches_trace {θ g f} (path : Reaches θ g f) : TraceExists g f := by
  induction path with
  | refl f =>
    refine ⟨(OrderIso.refl _).toOrderEmbedding,fun i hi => hi,?_,?_⟩
    · intro a ha
      obtain ⟨b,hb,rfl⟩ := (f.target.mem_mapOrderEmbedding_iff _ _).mp ha
      exact hb
    · intro a ha miss
      exact (miss ((f.target.mapOrderEmbedding_mem_iff _ a).mpr ha)).elim
  | cons st _ ih =>
    obtain ⟨e,he⟩ := edit_trace st.1
    obtain ⟨u,hu⟩ := ih
    exact ⟨_,hu.trans he⟩

theorem step_design {θ g f} (st : Step θ g f) (hg : Designable θ g) : Designable θ f := by
  obtain ⟨e,he⟩ := edit_trace st.1
  obtain ⟨w,hw⟩ := (design_iff_word _ _).mp hg
  exact (design_iff_word _ _).mpr ⟨_,he.restrict_unique (target_valid st.2.1) (target_open f) hw⟩

private theorem pairs_nonincreasing {g f} (ed : Edit g f) : f.pairs ≤ g.pairs := by
  have app (a b : Forest) : (a.append b).pairs = a.pairs+b.pairs := by
    induction a <;> simp_all [append,pairs]; omega
  have fill (c : Context) (b : Forest) : (c.fill b).pairs = (c.fill .nil).pairs+b.pairs := by
    induction c <;> simp_all [Context.fill,pairs] <;> omega
  have blk (k : Nat) : (blocks k).pairs = 0 := by induction k <;> simp_all [blocks,pairs]
  cases ed with
  | dropDot c => rw [fill c (.dot .nil)]; simp [pairs]
  | dropBlocked c => rw [fill c (.blocked .nil)]; simp [pairs]
  | dropBlock c b _ => rw [fill c b]; omega
  | restrict c _ _ => rw [fill c _]; omega
  | replace c b k _ _ _ => rw [fill c (blocks k),fill c b,blk]; omega
  | markDot c => rw [fill c (.blocked .nil),fill c (.dot .nil)]; simp [pairs]

theorem marked_basis_iff_bounded_depth (θ : Nat) :
    (∃ F, Basis θ F) ↔ ∃ d, ∀ f, Core θ f → depth f ≤ d := by
  apply Iff.trans (basis_iff_finite_cores θ ?_) (finite_marked_cores_iff_bounded_depth θ)
  intro g f st vg bad
  exact ⟨vg,lt_of_lt_of_le bad.2.1 (pairs_nonincreasing st.1),fun hg => bad.2.2 (step_design st hg)⟩

#print axioms reaches_trace
#print axioms marked_basis_iff_bounded_depth
end RNA.Hairpin.Locality.Forest
