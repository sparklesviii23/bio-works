import HairpinMinimum.NativeWindowChain
import HairpinMinimum.NativeProjection
import HairpinMinimum.NativeSpan
namespace RNA.Hairpin.Locality.Windows.Native

open Forest

private abbrev g (t : Nat) := PeriodicSpacing.position 2 t

def placed (t k : Nat) : Forest := PlainSpace.place (g t) (host k) 0

def into (t k : Nat) : Fin (host k).symbols.length ↪o Fin (placed t k).symbols.length :=
  PlainSpace.embed (g t) (PeriodicSpacing.strict 2 t) (by simp [PeriodicSpacing.position]) (host k)

def innerPlaced (t k x : Nat) :=
  decide (g t (8+k) ≤ x ∧ x < g t (8+k+15))

def outerPlaced (t k x : Nat) :=
  decide (x < g t 8 ∨ g t (8+9*k+15) ≤ x)

private theorem inner_eq (t k) (i : Fin (host k).symbols.length) :
    innerPlaced t k (into t k i).val = inner k i.val := by
  change decide (g t (8+k) ≤ g t i.val ∧ g t i.val < g t (8+k+15)) = _
  simp only [inner, (PeriodicSpacing.strict 2 t).le_iff_le, (PeriodicSpacing.strict 2 t).lt_iff_lt]

private theorem outer_eq (t k) (i : Fin (host k).symbols.length) :
    outerPlaced t k (into t k i).val = outer k i.val := by
  change decide (g t i.val < g t 8 ∨ g t (8+9*k+15) ≤ g t i.val) = _
  simp only [outer, (PeriodicSpacing.strict 2 t).le_iff_le, (PeriodicSpacing.strict 2 t).lt_iff_lt]

private theorem target_place (t k) :
    (placed t k).target = (host k).target.mapOrderEmbedding (into t k) :=
  PlainSpace.target_eq _ (PeriodicSpacing.strict 2 t) (by simp [PeriodicSpacing.position]) _

private theorem map_mask {m n} (e : Fin m ↪o Fin n) (T : SecondaryStructure m)
    (D : Fin n → Bool) :
    Trace.maskedTarget (T.mapOrderEmbedding e) D =
      (Trace.maskedTarget T (D ∘ e)).mapOrderEmbedding e := by
  apply SecondaryStructure.ext
  ext a
  constructor
  · intro hm
    obtain ⟨hit,l,r⟩ := Finset.mem_filter.mp hm
    obtain ⟨b,hb,rfl⟩ := (T.mem_mapOrderEmbedding_iff e a).mp hit
    exact (SecondaryStructure.mem_mapOrderEmbedding_iff _ _ _).mpr
      ⟨b,Finset.mem_filter.mpr ⟨hb,l,r⟩,rfl⟩
  · intro hm
    obtain ⟨b,hb,rfl⟩ := (SecondaryStructure.mem_mapOrderEmbedding_iff _ _ _).mp hm
    obtain ⟨hit,l,r⟩ := Finset.mem_filter.mp hb
    exact Finset.mem_filter.mpr ⟨(T.mapOrderEmbedding_mem_iff _ _).mpr hit,l,r⟩

private theorem map_comp {m n l} (T : SecondaryStructure m)
    (e : Fin m ↪o Fin n) (f : Fin n ↪o Fin l) :
    (T.mapOrderEmbedding e).mapOrderEmbedding f = T.mapOrderEmbedding (e.trans f) := by
  apply SecondaryStructure.ext
  simp only [SecondaryStructure.mapOrderEmbedding,Finset.map_map]
  congr 1

private theorem marked_comparison {t k} (D : Fin (placed t k).symbols.length → Bool)
    {w} (h : UniqueAt (2+t) w (Trace.maskedTarget (placed t k).target D)) :
    MarkedUnique (2+t) (fun i => (placed t k).mask i || D i) w
      (Trace.maskedTarget (placed t k).target D) := by
  refine ⟨⟨h.1,fun a ha => ?_⟩, fun S hs => h.2 S hs.1⟩
  have ends := (Finset.mem_filter.mp ha).2
  have plain : Plain (placed t k) := PlainSpace.plain _ _ _
  exact ⟨by simp [plain_mask plain a.left,ends.1],
    by simp [plain_mask plain a.right,ends.2]⟩

private theorem placed_design {n t k} (e : Fin n ↪o Fin (host k).symbols.length)
    (offset : Nat) (he : ∀ i, (e i).val = offset + i.val)
    (T : SecondaryStructure n) {w} (ng : ∀ i, w i ≠ .G) (h : UniqueAt 2 w T) :
    ∃ v, UniqueAt (2+t) v ((T.mapOrderEmbedding e).mapOrderEmbedding (into t k)) := by
  let E := e.trans (into t k)
  have span (a : Arc n) :
      (E a.left).val+(2+t) < (E a.right).val ↔ a.left.val+2 < a.right.val := by
    change g t (e a.left).val+(2+t) < g t (e a.right).val ↔ _
    rw [PeriodicSpacing.span_iff (by decide : 0 < 2), he, he]
    omega
  rw [map_comp]
  exact ⟨_, NativeSpan.fillC_along E w (fun _ => false) (by simp) ng T h
    (fun a => (span a).mpr) (fun a _ => (span a).mp)⟩

private theorem lower_cmp (t k) :
    ∃ w, MarkedUnique (2+t) (fun i => (placed t k).mask i || outerPlaced t k i.val) w
      (Trace.maskedTarget (placed t k).target (fun i => outerPlaced t k i.val)) := by
  have he (i) : (lowerEmb k i).val = 8+i.val := rfl
  have ng (i) : NativeBottom.word (k+1) i ≠ .G := by
    unfold NativeBottom.word
    split <;> (try split) <;> decide
  obtain ⟨w,hw⟩ := placed_design (t := t) (lowerEmb k) 8 he _ ng (NativeBottom.bottom_design (k+1))
  refine ⟨w,marked_comparison _ ?_⟩
  rw [target_place,map_mask,
    show ((fun i => outerPlaced t k i.val) ∘ into t k) =
      (fun i => outer k i.val) from funext (outer_eq t k),lower_projection]
  exact hw

private theorem upper_cmp (t k) :
    ∃ w, MarkedUnique (2+t) (fun i => (placed t k).mask i || innerPlaced t k i.val) w
      (Trace.maskedTarget (placed t k).target (fun i => innerPlaced t k i.val)) := by
  obtain ⟨v,ng,_,hv⟩ := NativeTop.expanded k 13
  obtain ⟨w,hw⟩ := placed_design (t := t) (castTop k) 0 (fun i => (Nat.zero_add i.val).symm) _ ng hv
  refine ⟨w,marked_comparison _ ?_⟩
  rw [target_place,map_mask,
    show ((fun i => innerPlaced t k i.val) ∘ into t k) =
      (fun i => inner k i.val) from funext (inner_eq t k),upper_projection]
  rw [map_comp _ (NativeTop.expand k 13) (castTop k)] at hw
  exact hw

private def spineArc (k : Nat) (j : Fin k) : Arc (host k).symbols.length :=
  ⟨⟨8+j.val, by rw [host_length]; have := j.isLt; omega⟩,
   ⟨(spinePair k 8 j.val).2, by rw [host_length]; dsimp [spinePair]; have := j.isLt; omega⟩,
   by change 8+j.val < (spinePair k 8 j.val).2; unfold spinePair; omega⟩

private theorem spine_mem (k : Nat) (j : Fin k) : spineArc k j ∈ (host k).target.arcs := by
  have hp : spinePair k 8 j.val ∈ (host k).endpoints 0 :=
    (host_iff _ _).mpr (.inr (.inr (.inl ⟨j.val,j.isLt.le,rfl⟩)))
  have co : ((spineArc k j).left.val,(spineArc k j).right.val) ∈ geometry (host k).target := by
    rw [target_geometry,List.mem_toFinset]
    exact hp
  obtain ⟨a,ha,eq⟩ := Finset.mem_image.mp co
  have same : a = spineArc k j :=
    Arc.ext (Fin.ext (congrArg Prod.fst eq)) (Fin.ext (congrArg Prod.snd eq))
  rwa [← same]

private theorem sep_inside (t k) (j : Fin k) {x : Fin (placed t k).symbols.length}
    (hi : innerPlaced t k x.val = true) :
    Interior ((spineArc k j).mapOrderEmbedding (into t k)) x := by
  have hj := j.isLt
  have hx : g t (8+k) ≤ x.val ∧ x.val < g t (8+k+15) := of_decide_eq_true hi
  change g t (8+j.val) < x.val ∧ x.val < g t (spinePair k 8 j.val).2
  exact ⟨((PeriodicSpacing.strict 2 t) (by omega : 8+j.val < 8+k)).trans_le hx.1,
    hx.2.trans_le ((PeriodicSpacing.strict 2 t).monotone (by dsimp [spinePair]; omega))⟩

private theorem sep_outside (t k) (j : Fin k) {x : Fin (placed t k).symbols.length}
    (ho : outerPlaced t k x.val = true) :
    ¬ Interior ((spineArc k j).mapOrderEmbedding (into t k)) x := by
  have hj := j.isLt
  have hx : x.val < g t 8 ∨ g t (8+9*k+15) ≤ x.val := of_decide_eq_true ho
  change ¬ (g t (8+j.val) < x.val ∧ x.val < g t (spinePair k 8 j.val).2)
  rintro ⟨l,r⟩
  rcases hx with h|h
  · exact (not_lt_of_ge ((PeriodicSpacing.strict 2 t).monotone (by omega : 8 ≤ 8+j.val)))
      (l.trans h)
  · exact (not_lt_of_ge ((PeriodicSpacing.strict 2 t).monotone
      (by dsimp [spinePair]; omega : (spinePair k 8 j.val).2 ≤ 8+9*k+15))) (h.trans_lt r)

theorem shallow {t k : Nat} {f : Forest}
    (path : Reaches (2+t) (placed t k) f) (valid : Forest.valid (2+t) f)
    (bound : f.depth < k) : f.Designable (2+t) := by
  classical
  obtain ⟨e,he⟩ := reaches_trace path
  have sep (i j) (hi : f.mask i = false) (hj : f.mask j = false)
      (hin : innerPlaced t k (e i).val = true) (hout : outerPlaced t k (e j).val = true) : False := by
    let a (j : Fin k) := (spineArc k j).mapOrderEmbedding (into t k)
    have inj : Function.Injective a := by
      intro i j eq
      have same := Arc.mapOrderEmbedding_injective (into t k) eq
      have l := congrArg (fun u : Arc (host k).symbols.length => u.left.val) same
      change 8+i.val = 8+j.val at l
      exact Fin.ext (by omega)
    have cnt := he.separator_count hi hj (Finset.univ.image a) (by
      intro b hb
      obtain ⟨j,_,rfl⟩ := Finset.mem_image.mp hb
      refine ⟨?_,sep_inside t k j hin,sep_outside t k j hout⟩
      rw [target_place]
      exact ((host k).target.mapOrderEmbedding_mem_iff _ _).mpr (spine_mem _ _))
    rw [Finset.card_image_of_injective _ inj,Finset.card_univ,Fintype.card_fin] at cnt
    have d := geometric_depth f f.target (target_geometry _) i
    omega
  exact (design_iff_word _ _).mpr (he.two_comparisons _ _ (target_valid valid)
    (target_open _) sep (upper_cmp t k) (lower_cmp t k))

theorem plain_witness_two_add (t D : Nat) :
    ∃ f, Plain f ∧ Bad (2+t) f ∧
      ∀ z, Reaches (2+t) f z → Forest.valid (2+t) z → z.depth ≤ D → z.Designable (2+t) := by
  refine ⟨placed t (D+2),PlainSpace.plain _ _ _,PlainSpace.periodic_bad (bad_host D) t,?_⟩
  exact fun _ path valid sh => shallow path valid (by omega)

theorem no_plain_forbidden_cover (q : Nat) (hq : 2 ≤ q) (F : Finset Forest)
    (bad : ∀ z ∈ F, Bad q z) :
    ∃ f, Plain f ∧ Bad q f ∧ ∀ z ∈ F, ¬ Reaches q f z := by
  obtain ⟨t,rfl⟩ := Nat.exists_eq_add_of_le hq
  obtain ⟨f,plain,h,sh⟩ := plain_witness_two_add t (F.sup depth)
  refine ⟨f,plain,h,fun z hz path => ?_⟩
  exact (bad z hz).2.2 (sh z path (bad z hz).1 (Finset.le_sup hz))

theorem unbounded_cores (q : Nat) (hq : 2 ≤ q) :
    (∀ D, ∃ f, Core q f ∧ D < f.depth) ∧ ¬ ∃ F, Basis q F := by
  obtain ⟨t,rfl⟩ := Nat.exists_eq_add_of_le hq
  apply BandControl.no_basis_of_shallow_exclusion (fun d => placed t (d+2))
    (fun d => PlainSpace.periodic_bad (bad_host d) t)
  exact fun d f path core le => core.1.2.2 (shallow path core.1.1 (by omega))

#print axioms no_plain_forbidden_cover
#print axioms unbounded_cores
end RNA.Hairpin.Locality.Windows.Native
