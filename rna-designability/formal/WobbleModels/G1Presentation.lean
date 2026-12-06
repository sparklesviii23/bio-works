import WobbleModels.G1CombDesign
import WobbleModels.CircularSymmetry
import RNA.Motifs
namespace SixPair.Presentation
open RNA Lateral Contour BackboneGuard WeightedGap CircularSymmetry

/-- Adjacency in the face tree includes the exterior face (the virtual root).
Unpaired singleton nodes are recorded as dots and do not contribute degree. -/
def Adjacent (T : SecondaryStructure n) (p q : PairedOrRootNode T) : Prop :=
  (∃ c : PairedNode T, p = some c ∧ parent T (.inl c) = q) ∨
  (∃ c : PairedNode T, q = some c ∧ parent T (.inl c) = p)

/-- A dot is forbidden on a branch face and on every face sharing an edge
with it. This is the distance-at-least-two G1 condition. -/
def G1 (T : SecondaryStructure n) : Prop :=
  (∀ p : PairedOrRootNode T, pairedDegree T p ≤ 4) ∧
  ∀ p q : PairedOrRootNode T, HasUnpairedChild T p → 3 ≤ pairedDegree T q →
    p ≠ q ∧ ¬ Adjacent T p q

def branchCount (T : SecondaryStructure n) :=
  (Finset.univ.filter (fun p : PairedOrRootNode T => 3 ≤ pairedDegree T p)).card

def AllCDesign (T : SecondaryStructure n) : Prop :=
  ∃ w : Sequence n, (∀ i, ¬ T.positionPaired i → w i = .C) ∧
    Normal w T ∧ SixPair.Designs w T ∧ WeightedGap.Designs w T

/-- The remaining positional representation obligation. Length transport is
explicit; two cut reflections implement a cyclic change of the starting site. -/
structure Presented (T : SecondaryStructure n) where
  path : PathHeight
  spine : Spine path 0
  uniqueSide : OnePerSign spine
  protectedSides : ProtectedSides spine
  distinct : LocallyDistinct spine.fold.target (letters spine.word)
  size : spine.word.length = n
  identity_or_cut : T = size ▸ spine.fold.target ∨
    ∃ k l : Fin n, T = reflect k (reflect l (size ▸ spine.fold.target))

private theorem chord_weight (k : Fin n) (w : Sequence n) (a : Arc n) :
    edge (w ∘ mirror k) (chord k a) = edge w a := by
  unfold chord
  split
  · simp [edge]
  · simp only [edge, Function.comp_apply,mirror_twice]
    cases w a.left <;> cases w a.right <;> rfl

theorem reflection {T : SecondaryStructure n} (k : Fin n) (d : AllCDesign T) :
    AllCDesign (reflect k T) := by
  obtain ⟨w,dots,nt,du,_⟩ := d
  have dots' := uniform k T w .C dots
  have normal : Normal (w ∘ mirror k) (reflect k T) := by
    constructor
    · intro a ha
      obtain ⟨b,hb,rfl⟩ := Finset.mem_map.mp ha
      exact (chord_weight k w b).trans (nt.1 _ hb)
    · intro i hi
      rw [dots' _ hi]; rfl
  have design := CircularSymmetry.designs k T w du
  exact ⟨_,dots',normal,design,(normal_models normal).mp design⟩

theorem designer_of_presentation {T : SecondaryStructure n} (p : Presented T) : AllCDesign T := by
  let s := p.spine
  obtain ⟨du,dw⟩ := rendered_design s p.uniqueSide p.protectedSides p.distinct
  have d : AllCDesign s.fold.target := ⟨_,s.fold.dots,s.fold.normal,du,dw⟩
  have transfer {m n} (h : m = n) (S : SecondaryStructure m) (hs : AllCDesign S) :
      AllCDesign (h ▸ S : SecondaryStructure n) := by subst n; exact hs
  have onCut := transfer p.size s.fold.target d
  rcases p.identity_or_cut with he | ⟨k,l,he⟩
  · exact he ▸ onCut
  · exact he ▸ reflection k (reflection l onCut)

theorem nine_of_presentations
    (present : ∀ n (T : SecondaryStructure n), G1 T → branchCount T ≤ 9 →
      T.arcs.Nonempty → Nonempty (Presented T)) :
    ∀ n (T : SecondaryStructure n), G1 T → branchCount T ≤ 9 → AllCDesign T := by
  intro n T g nine
  by_cases h : T.arcs.Nonempty
  · obtain ⟨p⟩ := present n T g nine h
    exact designer_of_presentation p
  · have empty := Finset.not_nonempty_iff_eq_empty.mp h
    have d := edgeless T empty
    exact ⟨fun _ => .C,fun _ _ => rfl,
      ⟨fun a ha => (Finset.notMem_empty a (empty ▸ ha)).elim,fun _ _ => rfl⟩,d⟩

#print axioms reflection
#print axioms designer_of_presentation
#print axioms nine_of_presentations
end SixPair.Presentation
