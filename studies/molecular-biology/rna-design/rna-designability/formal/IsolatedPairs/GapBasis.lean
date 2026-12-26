import IsolatedPairs.GapCover
open RNA IsolatedGap GapCover
namespace GapBasis

inductive Occurs : {m n : Nat} → SecondaryStructure m → SecondaryStructure n → Prop
  | refl (S : SecondaryStructure m) : Occurs S S
  | embed (e : Fin m ↪o Fin n) (F : SecondaryStructure n) (g : GapCondition e F)
      (S : SecondaryStructure m) : Occurs S (glue e F g S)

theorem compose_gap (e : Fin m ↪o Fin n) (d : Fin n ↪o Fin k)
    {F : SecondaryStructure n} {G : SecondaryStructure k}
    (h : GapCondition e F) (g : GapCondition d G) :
    GapCondition (e.trans d) (glue d G g F) := by
  intro a ha
  rcases Finset.mem_union.mp ha with mapped | fixed
  · obtain ⟨b,hb,rfl⟩ := (SecondaryStructure.mem_mapOrderEmbedding_iff d F a).mp mapped
    rcases h b hb with inner | outer
    · exact Or.inl (fun j => ⟨d.strictMono (inner j).1,d.strictMono (inner j).2⟩)
    · exact Or.inr (fun j => (outer j).imp (fun lt => d.strictMono lt) (fun lt => d.strictMono lt))
  · rcases g a fixed with inner | outer
    · exact Or.inl (fun j => inner (e j))
    · exact Or.inr (fun j => outer (e j))

theorem compose_glue (e : Fin m ↪o Fin n) (d : Fin n ↪o Fin k)
    {F : SecondaryStructure n} {G : SecondaryStructure k}
    (h : GapCondition e F) (g : GapCondition d G) (S : SecondaryStructure m) :
    glue d G g (glue e F h S) =
      glue (e.trans d) (glue d G g F) (compose_gap e d h g) S := by
  apply SecondaryStructure.ext
  ext a
  change (a ∈ ((glue e F h S).mapOrderEmbedding d).arcs ∪ G.arcs) ↔
    a ∈ (S.mapOrderEmbedding (e.trans d)).arcs ∪ ((F.mapOrderEmbedding d).arcs ∪ G.arcs)
  simp only [Finset.mem_union, SecondaryStructure.mem_mapOrderEmbedding_iff]
  constructor
  · rintro (⟨b,hb,rfl⟩ | fixed)
    · rcases Finset.mem_union.mp hb with mapped | frame
      · obtain ⟨c,hc,rfl⟩ := (SecondaryStructure.mem_mapOrderEmbedding_iff e S b).mp mapped
        exact Or.inl ⟨c,hc,Arc.mapOrderEmbedding_trans e d c⟩
      · exact Or.inr (Or.inl ⟨b,frame,rfl⟩)
    · exact Or.inr (Or.inr fixed)
  · rintro (⟨c,hc,rfl⟩ | ⟨b,hb,rfl⟩ | fixed)
    · exact Or.inl ⟨c.mapOrderEmbedding e, Finset.mem_union_left _
        ((SecondaryStructure.mem_mapOrderEmbedding_iff e S _).mpr ⟨c,hc,rfl⟩),
        Arc.mapOrderEmbedding_trans e d c⟩
    · exact Or.inl ⟨b,Finset.mem_union_right _ hb,rfl⟩
    · exact Or.inr fixed

theorem Occurs.trans {S : SecondaryStructure m} {T : SecondaryStructure n}
    {U : SecondaryStructure k} (a : Occurs S T) (b : Occurs T U) : Occurs S U := by
  cases b with
  | refl => exact a
  | embed d G g =>
    cases a with
    | refl => exact .embed d G g _
    | embed e F h =>
      rw [compose_glue e d h g]
      exact .embed _ _ _ _

theorem Occurs.inherits {S : SecondaryStructure m} {T : SecondaryStructure n}
    (a : Occurs S T) (ok : Designable T) : Designable S := by
  cases a with
  | refl => exact ok
  | embed e F h S =>
    obtain ⟨w,good⟩ := ok
    exact ⟨_,restrict_design e F h S good⟩

def Minimal (S : SecondaryStructure m) := ¬ Designable S ∧ ProperGood S

theorem extract (T : SecondaryStructure n) (bad : ¬ Designable T) :
    ∃ m, ∃ S : SecondaryStructure m, Minimal S ∧ Occurs S T := by
  classical
  induction n using Nat.strong_induction_on with
  | h n ih =>
    by_cases good : ProperGood T
    · exact ⟨n,T,⟨bad,good⟩,.refl T⟩
    · unfold ProperGood at good
      push Not at good
      obtain ⟨m,e,F,g,S,eq,proper,neg⟩ := good
      have lt : m < n := by
        simpa using Fintype.card_lt_of_injective_not_surjective e e.injective proper
      obtain ⟨j,P,minimum,inner⟩ := ih m lt S neg
      exact ⟨j,P,minimum,eq ▸ inner.trans (.embed e F g S)⟩

theorem designable_iff_avoids (T : SecondaryStructure n) :
    Designable T ↔ ∀ m, ∀ S : SecondaryStructure m, Minimal S → ¬ Occurs S T := by
  constructor
  · exact fun d _ _ minimal inside => minimal.1 (inside.inherits d)
  · intro avoids
    by_contra neg
    obtain ⟨m,S,minimal,inside⟩ := extract T neg
    exact avoids m S minimal inside

theorem minimal_excludes_smaller {S : SecondaryStructure m} {T : SecondaryStructure n}
    (small : m < n) (bad : ¬ Designable S) (minimal : Minimal T) : ¬ Occurs S T := by
  intro inside
  cases inside with
  | refl => omega
  | embed e F g =>
    have proper : ¬ Function.Surjective e := by
      intro onto
      have bound := Fintype.card_le_of_surjective e onto
      simp only [Fintype.card_fin] at bound
      omega
    exact bad (minimal.2 _ e F g _ rfl proper)

#print axioms minimal_excludes_smaller
#print axioms designable_iff_avoids
end GapBasis
