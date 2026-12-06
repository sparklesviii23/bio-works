import HairpinMinimum.BandControl
namespace RNA.Hairpin.Locality
open Finset
variable {m n l θ : Nat}

def Interior (a : Arc n) (i : Fin n) : Prop := a.left < i ∧ i < a.right

/-- An omitted target arc avoids every available endpoint; its interior
contains either all or none of the available image sites. -/
def Passive (e : Fin m ↪o Fin n) (A : Fin m → Bool) (a : Arc n) : Prop :=
  (∀ i, A i = false → ¬ a.Incident (e i)) ∧
  ∀ i j, A i = false → A j = false → (Interior a (e i) ↔ Interior a (e j))

structure Trace (e : Fin m ↪o Fin n) (A : Fin m → Bool) (B : Fin n → Bool)
    (U : SecondaryStructure m) (T : SecondaryStructure n) : Prop where
  available : ∀ i, A i = false → B (e i) = false
  retained : (U.mapOrderEmbedding e).arcs ⊆ T.arcs
  lost : ∀ b ∈ T.arcs, b ∉ (U.mapOrderEmbedding e).arcs → Passive e A b

namespace Trace
variable {e : Fin m ↪o Fin n} {A : Fin m → Bool} {B : Fin n → Bool}
  {U : SecondaryStructure m} {T : SecondaryStructure n}

theorem trans {f : Fin n ↪o Fin l} {C : Fin l → Bool} {V : SecondaryStructure l}
    (h : Trace e A B U T) (g : Trace f B C T V) : Trace (e.trans f) A C U V := by
  constructor
  · exact fun i hi => g.available _ (h.available i hi)
  · intro a ha
    obtain ⟨b,hb,rfl⟩ := (U.mem_mapOrderEmbedding_iff _ _).mp ha
    exact g.retained ((T.mapOrderEmbedding_mem_iff _ _).mpr
      (h.retained ((U.mapOrderEmbedding_mem_iff _ _).mpr hb)))
  · intro a ha miss
    by_cases keep : a ∈ (T.mapOrderEmbedding f).arcs
    · obtain ⟨b,hb,rfl⟩ := (T.mem_mapOrderEmbedding_iff _ _).mp keep
      have nb : b ∉ (U.mapOrderEmbedding e).arcs := by
        intro hb'
        obtain ⟨c,hc,rfl⟩ := (U.mem_mapOrderEmbedding_iff _ _).mp hb'
        exact miss ((U.mapOrderEmbedding_mem_iff _ _).mpr hc)
      obtain ⟨dis,side⟩ := h.lost b hb nb
      refine ⟨fun i hi hit => dis i hi ((Arc.mapOrderEmbedding_incident_iff _ _ _).mp hit),?_⟩
      intro i j hi hj
      change Interior (b.mapOrderEmbedding f) (f (e i)) ↔ Interior (b.mapOrderEmbedding f) (f (e j))
      simpa only [Interior,Arc.mapOrderEmbedding_left,Arc.mapOrderEmbedding_right,f.lt_iff_lt] using side i j hi hj
    · obtain ⟨dis,side⟩ := g.lost a ha keep
      exact ⟨fun i hi => dis _ (h.available i hi),fun i j hi hj =>
        side _ _ (h.available i hi) (h.available j hj)⟩

/-- Keep any subset of source arcs containing all surviving arcs. All
available child sites must still be available in the comparison. -/
theorem project (h : Trace e A B U T) {P : SecondaryStructure n} {C : Fin n → Bool}
    (sub : P.arcs ⊆ T.arcs) (keep : (U.mapOrderEmbedding e).arcs ⊆ P.arcs)
    (openC : ∀ i, A i = false → C (e i) = false) : Trace e A C U P :=
  ⟨openC,keep,fun b hb => h.lost b (sub hb)⟩

theorem separated_retained (h : Trace e A B U T) {b : Arc n} (hb : b ∈ T.arcs)
    {i j : Fin m} (hi : A i = false) (hj : A j = false)
    (inside : Interior b (e i)) (outside : ¬ Interior b (e j)) :
    b ∈ (U.mapOrderEmbedding e).arcs := by
  by_contra miss
  exact outside (((h.lost b hb miss).2 i j hi hj).mp inside)

private theorem apart {b : Arc n} {a : Arc m} (pass : Passive e A b) (op : OpenEnds A a) :
    ¬ (a.mapOrderEmbedding e).ShareEndpoint b ∧ ¬ (a.mapOrderEmbedding e).Crosses b := by
  constructor
  · rintro ⟨p,hp,hb⟩
    rcases hp with rfl | rfl
    · exact pass.1 _ op.1 hb
    · exact pass.1 _ op.2 hb
  · have eq := pass.2 a.left a.right op.1 op.2
    change (b.left < e a.left ∧ e a.left < b.right) ↔ (b.left < e a.right ∧ e a.right < b.right) at eq
    change ¬ ((e a.left < b.left ∧ b.left < e a.right ∧ e a.right < b.right) ∨
      (b.left < e a.left ∧ e a.left < b.right ∧ b.right < e a.right))
    rintro (⟨h,i,j⟩|⟨h,i,j⟩)
    · exact (lt_asymm h (eq.mpr ⟨i,j⟩).1)
    · exact (lt_asymm j (eq.mp ⟨h,i⟩).2)

private def join (P T : SecondaryStructure n) (K : Finset (Arc n)) (sub : K ⊆ T.arcs)
    (sep : ∀ a ∈ P.arcs, ∀ b ∈ K, ¬ a.ShareEndpoint b ∧ ¬ a.Crosses b) : SecondaryStructure n where
  arcs := P.arcs ∪ K
  isPartialMatching := by
    intro a ha b hb hit
    rcases mem_union.mp ha with ha | ha <;> rcases mem_union.mp hb with hb | hb
    · exact P.isPartialMatching ha hb hit
    · exact ((sep a ha b hb).1 hit).elim
    · exact ((sep b hb a ha).1 (Arc.shareEndpoint_symm.mp hit)).elim
    · exact T.isPartialMatching (sub ha) (sub hb) hit
  isNoncrossing := by
    intro a ha b hb hit
    rcases mem_union.mp ha with ha | ha <;> rcases mem_union.mp hb with hb | hb
    · exact P.isNoncrossing ha hb hit
    · exact (sep a ha b hb).2 hit
    · exact (sep b hb a ha).2 (Arc.crosses_symm.mp hit)
    · exact T.isNoncrossing (sub ha) (sub hb) hit

private theorem grow (e : Fin m ↪o Fin n) {i j : Fin m} (h : i.val + θ < j.val) :
    (e i).val + θ < (e j).val := by
  induction θ generalizing j with
  | zero => exact e.strictMono (show i < j from h)
  | succ k ih =>
    let j' : Fin m := ⟨j.val-1,by have := j.isLt; omega⟩
    have lj : j' < j := by change j.val-1 < j.val; omega
    have h' := ih (j := j') (by change i.val+k < j.val-1; omega)
    have lt : (e j').val < (e j).val := e.strictMono lj
    omega

theorem restrict_unique (h : Trace e A B U T) (v : SpanValid θ U)
    (opU : ∀ a ∈ U.arcs, OpenEnds A a) {w : Sequence n} (hw : MarkedUnique θ B w T) :
    MarkedUnique θ A (w ∘ e) U := by
  have incl (a) (ha : a ∈ U.arcs) := h.retained ((U.mapOrderEmbedding_mem_iff e a).mpr ha)
  refine ⟨⟨⟨v,fun a ha => hw.1.1.2 _ (incl a ha)⟩,opU⟩,?_⟩
  intro S hs ne
  let K := T.arcs \ (U.mapOrderEmbedding e).arcs
  let P := S.mapOrderEmbedding e
  have sep (a) (ha : a ∈ P.arcs) (b) (hb : b ∈ K) : ¬ a.ShareEndpoint b ∧ ¬ a.Crosses b := by
    obtain ⟨a',ha',rfl⟩ := (S.mem_mapOrderEmbedding_iff e _).mp ha
    exact apart (h.lost _ (mem_sdiff.mp hb).1 (mem_sdiff.mp hb).2) (hs.2 _ ha')
  let V := join P T K sdiff_subset sep
  have dis : Disjoint P.arcs K := disjoint_left.mpr (fun a ha hk => (sep a ha a hk).1 (Arc.shareEndpoint_self a))
  have card : pairCount V = pairCount S + K.card := by
    change (P.arcs ∪ K).card = _
    rw [card_union_of_disjoint dis]
    simp [P,pairCount,SecondaryStructure.mapOrderEmbedding]
  have size := card_sdiff_add_card_eq_card h.retained
  have diff : V ≠ T := by
    intro eq
    have sides : P.arcs ∪ K = T.arcs := congrArg SecondaryStructure.arcs eq
    have peq : P.arcs = (U.mapOrderEmbedding e).arcs := by
      ext a
      constructor
      · intro hp
        by_contra miss
        exact disjoint_left.mp dis hp (mem_sdiff.mpr ⟨sides ▸ mem_union_left _ hp,miss⟩)
      · intro ha
        rcases mem_union.mp (sides.symm ▸ h.retained ha) with hp | hk
        · exact hp
        · exact ((mem_sdiff.mp hk).2 ha).elim
    exact ne (SecondaryStructure.mapOrderEmbedding_injective e (SecondaryStructure.ext peq))
  have legal : Legal θ B w V := by
    have parts (a) (ha : a ∈ V.arcs) :
        a.left.val + θ < a.right.val ∧ Compatible (w a.left) (w a.right) ∧ OpenEnds B a := by
      rcases mem_union.mp ha with hp | hk
      · obtain ⟨b,hb,rfl⟩ := (S.mem_mapOrderEmbedding_iff e _).mp hp
        exact ⟨grow e (hs.1.1 _ hb),hs.1.2 _ hb,h.available _ (hs.2 _ hb).1,h.available _ (hs.2 _ hb).2⟩
      · have ht := (mem_sdiff.mp hk).1
        exact ⟨hw.1.1.1 _ ht,hw.1.1.2 _ ht,hw.1.2 _ ht⟩
    exact ⟨⟨fun a ha => (parts a ha).1,fun a ha => (parts a ha).2.1⟩,fun a ha => (parts a ha).2.2⟩
  have lt := hw.2 V legal diff
  change _ + (U.mapOrderEmbedding e).arcs.card = T.arcs.card at size
  have cu : (U.mapOrderEmbedding e).arcs.card = pairCount U := SecondaryStructure.pairCount_mapOrderEmbedding _ _
  change pairCount V < T.arcs.card at lt
  change K.card + _ = _ at size
  omega

/-- Block an arbitrary region, keeping precisely the target arcs having
both ends outside it. A discarded enclosing pair can leave descendants. -/
def maskedTarget (T : SecondaryStructure n) (D : Fin n → Bool) : SecondaryStructure n where
  arcs := T.arcs.filter fun a => D a.left = false ∧ D a.right = false
  isPartialMatching := by intro a ha b hb; exact T.isPartialMatching (mem_filter.mp ha).1 (mem_filter.mp hb).1
  isNoncrossing := by intro a ha b hb; exact T.isNoncrossing (mem_filter.mp ha).1 (mem_filter.mp hb).1

theorem mask_unused (h : Trace e A B U T) (D : Fin n → Bool)
    (unused : ∀ i, A i = false → D (e i) = false) (op : ∀ a ∈ U.arcs, OpenEnds A a) :
    Trace e A (fun i => B i || D i) U (maskedTarget T D) := by
  apply h.project (Finset.filter_subset _ _)
  · intro a ha
    obtain ⟨b,hb,rfl⟩ := (U.mem_mapOrderEmbedding_iff _ _).mp ha
    exact mem_filter.mpr ⟨h.retained ((U.mapOrderEmbedding_mem_iff _ _).mpr hb),
      unused _ (op _ hb).1,unused _ (op _ hb).2⟩
  · intro i hi
    simp [h.available i hi,unused i hi]

/-- Every distinct separator is a distinct child arc enclosing the same
site. Thus the number of separators is bounded by the local nesting depth. -/
theorem separator_count (h : Trace e A B U T) {i j : Fin m}
    (hi : A i = false) (hj : A j = false) (K : Finset (Arc n))
    (sep : ∀ a ∈ K, a ∈ T.arcs ∧ Interior a (e i) ∧ ¬ Interior a (e j)) :
    K.card ≤ (U.arcs.filter (fun b => b.left < i ∧ i < b.right)).card := by
  let L := U.arcs.filter (fun b => b.left < i ∧ i < b.right)
  have incl : K ⊆ L.map (Arc.mapOrderEmbeddingEmbedding e) := by
    intro a ha
    obtain ⟨ht,hle,hr⟩ := sep a ha
    obtain ⟨b,hb,rfl⟩ := (U.mem_mapOrderEmbedding_iff _ _).mp (h.separated_retained ht hi hj hle hr)
    apply Finset.mem_map.mpr
    exact ⟨b,mem_filter.mpr ⟨hb,e.lt_iff_lt.mp hle.1,e.lt_iff_lt.mp hle.2⟩,rfl⟩
  simpa [L] using card_le_card incl

/-- Two designable same-length comparisons suffice whenever a trace of a
shallow target cannot retain available sites in both deleted regions. -/
theorem two_comparisons (h : Trace e A B U T) (D F : Fin n → Bool)
    (v : SpanValid θ U) (op : ∀ a ∈ U.arcs, OpenEnds A a)
    (noBoth : ∀ i j, A i = false → A j = false → D (e i) = true → F (e j) = true → False)
    (dD : ∃ w, MarkedUnique θ (fun i => B i || D i) w (maskedTarget T D))
    (dF : ∃ w, MarkedUnique θ (fun i => B i || F i) w (maskedTarget T F)) :
    ∃ w, MarkedUnique θ A w U := by
  by_cases hit : ∃ i, A i = false ∧ D (e i) = true
  · obtain ⟨i,hi,hu⟩ := hit
    obtain ⟨w,hw⟩ := dF
    exact ⟨_,(h.mask_unused F (fun j hj => Bool.eq_false_iff.mpr (noBoth i j hi hj hu)) op).restrict_unique v op hw⟩
  · obtain ⟨w,hw⟩ := dD
    exact ⟨_,(h.mask_unused D (fun i hi => Bool.eq_false_iff.mpr (fun x => hit ⟨i,hi,x⟩)) op).restrict_unique v op hw⟩

#print axioms trans
#print axioms restrict_unique
#print axioms two_comparisons

end Trace
end RNA.Hairpin.Locality
