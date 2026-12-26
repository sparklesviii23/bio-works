import IsolatedPairs.Gap
open RNA IsolatedGap
namespace GapCover

structure Chart (n : Nat) where
  size : Nat
  emb : Fin size ↪o Fin n

theorem through {m n k} (e : Fin m ↪o Fin n) (D : Fin k ↪o Fin n)
    (inc : ∀ i, ∃ j, D j = e i) :
    ∃ f : Fin m ↪o Fin k, ∀ i, D (f i) = e i := by
  let f i := Classical.choose (inc i)
  have he i : D (f i) = e i := Classical.choose_spec (inc i)
  refine ⟨OrderEmbedding.ofStrictMono f ?_,he⟩
  intro i j h
  apply D.lt_iff_lt.mp
  rw [he,he]
  exact e.strictMono h

theorem inherit {m n k} (e : Fin m ↪o Fin n) (frame : SecondaryStructure n)
    (gap : GapCondition e frame) (S : SecondaryStructure m) (D : Fin k ↪o Fin n)
    (inc : ∀ i, ∃ j, D j = e i)
    (ok : Designable ((glue e frame gap S).pullbackOrderEmbedding D)) : Designable S := by
  obtain ⟨f,eq⟩ := through e D inc
  let F := frame.pullbackOrderEmbedding D
  have g : GapCondition f F := by
    intro a ha
    obtain inner | outer := gap (a.mapOrderEmbedding D) ((SecondaryStructure.mem_pullbackOrderEmbedding_iff _ _ _).mp ha)
    · left
      intro i
      obtain ⟨l,r⟩ := inner i
      rw [← eq] at l r
      exact ⟨D.lt_iff_lt.mp l,D.lt_iff_lt.mp r⟩
    · right
      intro i
      rcases outer i with l | r
      · left; apply D.lt_iff_lt.mp; rw [eq]; exact l
      · right; apply D.lt_iff_lt.mp; rw [eq]; exact r
  have comp : f.trans D = e := by apply RelEmbedding.ext; exact eq
  have same : (glue e frame gap S).pullbackOrderEmbedding D = glue f F g S := by
    apply SecondaryStructure.ext
    ext a
    rw [SecondaryStructure.mem_pullbackOrderEmbedding_iff]
    change _ ∈ (S.mapOrderEmbedding e).arcs ∪ frame.arcs ↔
      a ∈ (S.mapOrderEmbedding f).arcs ∪ F.arcs
    simp only [Finset.mem_union,SecondaryStructure.mem_mapOrderEmbedding_iff]
    apply or_congr _ (SecondaryStructure.mem_pullbackOrderEmbedding_iff D frame a).symm
    constructor
    · rintro ⟨b,hb,h⟩
      refine ⟨b,hb,Arc.mapOrderEmbedding_injective D ?_⟩
      simpa only [Arc.mapOrderEmbedding_trans,comp] using h
    · rintro ⟨b,hb,rfl⟩
      exact ⟨b,hb,by rw [Arc.mapOrderEmbedding_trans,comp]⟩
  rw [same] at ok
  obtain ⟨w,d⟩ := ok
  exact ⟨_,restrict_design f F g _ d⟩

def ProperGood (T : SecondaryStructure n) : Prop :=
  ∀ (m : Nat) (e : Fin m ↪o Fin n) (frame : SecondaryStructure n) (gap : GapCondition e frame)
    (S : SecondaryStructure m), T = glue e frame gap S → ¬ Function.Surjective e → Designable S

def Covers (D : Chart n) (p : Fin n → Prop) : Prop := ∀ j, p j → ∃ k, D.emb k = j

theorem from_charts {ι : Type} (T : SecondaryStructure n) (D : ι → Chart n)
    (ok : ∀ u, Designable (T.pullbackOrderEmbedding (D u).emb))
    (cover : ∀ i : Fin n, (∃ u, Covers (D u) (· ≠ i)) ∨
      ∃ a ∈ T.arcs, a.Incident i ∧
        (∃ u, Covers (D u) (fun j => a.left < j ∧ j < a.right)) ∧
        (∃ u, Covers (D u) (fun j => j < a.left ∨ a.right < j))) :
    ProperGood T := by
  intro m e frame gap S same proper
  obtain ⟨i,miss⟩ := Classical.not_forall.mp proper
  have applyChart (u : ι) (fits : ∀ j, ∃ k, (D u).emb k = e j) : Designable S := by
    apply inherit e frame gap S (D u).emb fits
    rw [← same]
    exact ok u
  rcases cover i with ⟨u,h⟩ | ⟨a,ha,incident,⟨u,inner⟩,⟨v,outer⟩⟩
  · exact applyChart u (fun j => h _ (fun eq => miss ⟨j,eq⟩))
  · rw [same] at ha
    rcases Finset.mem_union.mp ha with mapped | fixed
    · obtain ⟨b,_,rfl⟩ := (SecondaryStructure.mem_mapOrderEmbedding_iff _ _ _).mp mapped
      obtain ⟨j,_,eq⟩ := (Arc.mapOrderEmbedding_incident_iff_exists e b i).mp incident
      exact False.elim (miss ⟨j,eq.symm⟩)
    · rcases gap a fixed with h | h
      · exact applyChart u (fun j => inner _ (h j))
      · exact applyChart v (fun j => outer _ (h j))

#print axioms from_charts
end GapCover
