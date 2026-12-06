import RNA.StructureTransport
open RNA
namespace IsolatedGap

variable {small large : Nat} (emb : Fin small ↪o Fin large)
    (frame : SecondaryStructure large)

def GapCondition : Prop :=
  ∀ fixed ∈ frame.arcs,
    (∀ site, fixed.left < emb site ∧ emb site < fixed.right) ∨
    (∀ site, emb site < fixed.left ∨ fixed.right < emb site)

theorem separate (gap : GapCondition emb frame) (arc : Arc small)
    {fixed : Arc large} (member : fixed ∈ frame.arcs) :
    ¬ (arc.mapOrderEmbedding emb).ShareEndpoint fixed ∧
      ¬ (arc.mapOrderEmbedding emb).Crosses fixed := by
  have ordered := emb.strictMono arc.ordered
  have outsideOrder := fixed.ordered
  rcases gap fixed member with inside | outside
  · have left := inside arc.left
    have right := inside arc.right
    constructor
    · rintro ⟨site, first, second⟩
      change site = emb arc.left ∨ site = emb arc.right at first
      unfold Arc.Incident at second
      rcases first with rfl | rfl <;> rcases second with eq | eq <;> omega
    · unfold Arc.Crosses
      simp only [Arc.mapOrderEmbedding_left, Arc.mapOrderEmbedding_right]
      omega
  · have left := outside arc.left
    have right := outside arc.right
    constructor
    · rintro ⟨site, first, second⟩
      change site = emb arc.left ∨ site = emb arc.right at first
      unfold Arc.Incident at second
      rcases first with rfl | rfl <;> rcases second with eq | eq <;> omega
    · unfold Arc.Crosses
      simp only [Arc.mapOrderEmbedding_left, Arc.mapOrderEmbedding_right]
      omega

variable (gap : GapCondition emb frame)
include gap

theorem mapped_separate (source : SecondaryStructure small) {arc fixed : Arc large}
    (member : arc ∈ (source.mapOrderEmbedding emb).arcs) (retained : fixed ∈ frame.arcs) :
    ¬ arc.ShareEndpoint fixed ∧ ¬ arc.Crosses fixed := by
  obtain ⟨orig, _, rfl⟩ := (SecondaryStructure.mem_mapOrderEmbedding_iff emb source arc).mp member
  exact separate emb frame gap orig retained

def glue (gap : GapCondition emb frame) (source : SecondaryStructure small) : SecondaryStructure large where
  arcs := (source.mapOrderEmbedding emb).arcs ∪ frame.arcs
  isPartialMatching := by
    intro first member second other share
    rcases Finset.mem_union.mp member with mapped | fixed <;>
      rcases Finset.mem_union.mp other with mapped' | fixed'
    · exact (source.mapOrderEmbedding emb).isPartialMatching mapped mapped' share
    · exact False.elim ((mapped_separate emb frame gap source mapped fixed').1 share)
    · exact False.elim ((mapped_separate emb frame gap source mapped' fixed).1
        (Arc.shareEndpoint_symm.mp share))
    · exact frame.isPartialMatching fixed fixed' share
  isNoncrossing := by
    intro first member second other cross
    rcases Finset.mem_union.mp member with mapped | fixed <;>
      rcases Finset.mem_union.mp other with mapped' | fixed'
    · exact (source.mapOrderEmbedding emb).isNoncrossing mapped mapped' cross
    · exact (mapped_separate emb frame gap source mapped fixed').2 cross
    · exact (mapped_separate emb frame gap source mapped' fixed).2 (Arc.crosses_symm.mp cross)
    · exact frame.isNoncrossing fixed fixed' cross

theorem no_fixed (arc : Arc small) : arc.mapOrderEmbedding emb ∉ frame.arcs :=
  fun member => (separate emb frame gap arc member).1 (Arc.shareEndpoint_self _)

theorem count_glue (source : SecondaryStructure small) :
    pairCount (glue emb frame gap source) = pairCount source + pairCount frame := by
  have disjoint : Disjoint (source.mapOrderEmbedding emb).arcs frame.arcs := by
    apply Finset.disjoint_left.mpr
    intro arc member other
    exact (mapped_separate emb frame gap source member other).1 (Arc.shareEndpoint_self _)
  change ((source.mapOrderEmbedding emb).arcs ∪ frame.arcs).card = _
  rw [Finset.card_union_of_disjoint disjoint]
  exact congrArg (· + pairCount frame) (SecondaryStructure.pairCount_mapOrderEmbedding emb source)

theorem glue_injective : Function.Injective (glue emb frame gap) := by
  intro source rival equal
  apply SecondaryStructure.ext
  ext arc
  have test := congrArg (fun structure_ : SecondaryStructure large =>
      arc.mapOrderEmbedding emb ∈ structure_.arcs) equal
  simpa only [glue, Finset.mem_union, SecondaryStructure.mapOrderEmbedding_mem_iff,
    no_fixed emb frame gap arc, or_false, eq_iff_iff] using test

theorem restrict_design (target : SecondaryStructure small) {word : Sequence large}
    (design : UniqueDesigns word (glue emb frame gap target)) :
    UniqueDesigns (fun site => word (emb site)) target := by
  constructor
  · apply (SecondaryStructure.structureCompatible_mapOrderEmbedding_iff emb target word).mp
    intro arc member
    exact design.1 arc (Finset.mem_union_left _ member)
  · intro rival fits different
    have fitsMapped := (SecondaryStructure.structureCompatible_mapOrderEmbedding_iff emb rival word).mpr fits
    have fitsBig : StructureCompatible word (glue emb frame gap rival) := by
      intro arc member
      rcases Finset.mem_union.mp member with mapped | fixed
      · exact fitsMapped arc mapped
      · exact design.1 arc (Finset.mem_union_right _ fixed)
    have less := design.2 _ fitsBig (fun eq => different (glue_injective emb frame gap eq))
    rw [count_glue, count_glue] at less
    omega

theorem lift_obstruction (target : SecondaryStructure small) (bad : ¬ Designable target) :
    ¬ Designable (glue emb frame gap target) := by
  rintro ⟨word, design⟩
  exact bad ⟨_, restrict_design emb frame gap target design⟩

end IsolatedGap

#print axioms IsolatedGap.lift_obstruction
