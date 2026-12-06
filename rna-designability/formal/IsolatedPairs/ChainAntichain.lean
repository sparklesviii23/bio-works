import IsolatedPairs.ChainBarrier
import IsolatedPairs.ChainPeriod
import IsolatedPairs.ChordTransport
open RNA IsolatedGap GapCover GapBasis ChordTransport

namespace ChainAntichain

/-- A gap occurrence with a geometry-preserving relabeling of the pattern. -/
def RecutOccurs (S : SecondaryStructure m) (T : SecondaryStructure n) : Prop :=
  ∃ (p : Equiv.Perm (Fin m)) (geo : Geometric p), Occurs (push p geo S) T

theorem RecutOccurs.inherits {S : SecondaryStructure m} {T : SecondaryStructure n}
    (inside : RecutOccurs S T) (good : Designable T) : Designable S := by
  obtain ⟨p,geo,h⟩ := inside
  exact (ChordTransport.designable_iff p geo S).mp (h.inherits good)

theorem RecutOccurs.size_le {S : SecondaryStructure m} {T : SecondaryStructure n}
    (inside : RecutOccurs S T) : m ≤ n := by
  obtain ⟨_,_,h⟩ := inside
  cases h with
  | refl => exact le_rfl
  | embed e _ _ =>
    simpa using Fintype.card_le_of_injective e e.injective

/-- The factor through a chart is an occurrence, even when its designability
has not been supplied. -/
theorem occurs_in_chart {S : SecondaryStructure m} {T : SecondaryStructure n}
    (e : Fin m ↪o Fin n) (F : SecondaryStructure n) (g : GapCondition e F)
    (eq : T = glue e F g S) (D : Chart n) (inc : ∀ i, ∃ j, D.emb j = e i) :
    Occurs S (T.pullbackOrderEmbedding D.emb) := by
  obtain ⟨f,eqF⟩ := GapCover.through e D.emb inc
  let F' := F.pullbackOrderEmbedding D.emb
  have g' : GapCondition f F' := by
    intro a ha
    obtain inner | outer := g (a.mapOrderEmbedding D.emb)
      ((SecondaryStructure.mem_pullbackOrderEmbedding_iff _ _ _).mp ha)
    · exact .inl (fun i => by
        obtain ⟨l,r⟩ := inner i
        rw [← eqF] at l r
        exact ⟨D.emb.lt_iff_lt.mp l,D.emb.lt_iff_lt.mp r⟩)
    · exact .inr (fun i => by
        have h := outer i
        rw [← eqF] at h
        exact h.imp D.emb.lt_iff_lt.mp D.emb.lt_iff_lt.mp)
  have comp : f.trans D.emb = e := by apply RelEmbedding.ext; exact eqF
  have same : T.pullbackOrderEmbedding D.emb = glue f F' g' S := by
    apply SecondaryStructure.ext
    ext a
    rw [SecondaryStructure.mem_pullbackOrderEmbedding_iff, eq]
    change _ ∈ (S.mapOrderEmbedding e).arcs ∪ F.arcs ↔
      a ∈ (S.mapOrderEmbedding f).arcs ∪ F'.arcs
    simp only [Finset.mem_union, SecondaryStructure.mem_mapOrderEmbedding_iff]
    apply or_congr _ (SecondaryStructure.mem_pullbackOrderEmbedding_iff D.emb F a).symm
    constructor
    · rintro ⟨b,hb,h⟩
      refine ⟨b,hb,Arc.mapOrderEmbedding_injective D.emb ?_⟩
      simpa only [Arc.mapOrderEmbedding_trans,comp] using h
    · rintro ⟨b,hb,rfl⟩
      exact ⟨b,hb,by rw [Arc.mapOrderEmbedding_trans,comp]⟩
  rw [same]
  exact .embed f F' g' S

theorem short_factors {b h : Nat} {T : SecondaryStructure n} (A B : Chart n)
    (wall : Fin h → Arc n) (distinct : Function.Injective fun z => (wall z).left)
    (mem : ∀ z, wall z ∈ T.arcs)
    (sides : ∀ x y, ChainBarrier.Misses A x → ChainBarrier.Misses B y → ∀ z,
      (wall z).left < x ∧ x < (wall z).right ∧
        (y < (wall z).left ∨ (wall z).right < y))
    (wide : b < h) {m : Nat} (small : m ≤ b) {S : SecondaryStructure m}
    (inside : RecutOccurs S T) :
    RecutOccurs S (T.pullbackOrderEmbedding A.emb) ∨
      RecutOccurs S (T.pullbackOrderEmbedding B.emb) := by
  classical
  have large : h ≤ n := by simpa using Fintype.card_le_of_injective _ distinct
  obtain ⟨p,geo,inside⟩ := inside
  cases inside with
  | refl => omega
  | embed e F g =>
    by_cases ia : ∀ j, ∃ k, A.emb k = e j
    · exact .inl ⟨p,geo,occurs_in_chart e F g rfl A ia⟩
    by_cases ib : ∀ j, ∃ k, B.emb k = e j
    · exact .inr ⟨p,geo,occurs_in_chart e F g rfl B ib⟩
    push Not at ia ib
    obtain ⟨i,hi⟩ := ia
    obtain ⟨j,hj⟩ := ib
    have sources (z : Fin h) : ∃ t : Fin m, e t = (wall z).left := by
      rcases Finset.mem_union.mp (mem z) with mapped | fixed
      · obtain ⟨a,_,same⟩ := (SecondaryStructure.mem_mapOrderEmbedding_iff e _ _).mp mapped
        exact ⟨a.left,congrArg Arc.left same⟩
      · have lr := sides (e i) (e j) hi hj z
        rcases g (wall z) fixed with allIn | allOut
        · have ji := allIn j
          rcases lr.2.2 with l | r <;> omega
        · rcases allOut i with l | r <;> omega
    let f (z : Fin h) := Classical.choose (sources z)
    have he (z : Fin h) : e (f z) = (wall z).left := Classical.choose_spec (sources z)
    have inj : Function.Injective f := by
      intro i j same
      exact distinct ((he i).symm.trans ((congrArg e same).trans (he j)))
    have count := Fintype.card_le_of_injective f inj
    simp only [Fintype.card_fin] at count
    omega

/-- The window and separator hypotheses give a negative whose bounded
restrictions all have designs, including arbitrary re-cuts. -/
theorem bounded_negative {b h k : Nat} (T : SecondaryStructure n) (head : Nat → Fin n)
    (start : ChainPeriod.Window T ChainPrefix.target 9 14 (head 0) (head 1))
    (steps : ∀ i < k, ChainPeriod.Window T ChainMiddle.target 0 10 (head i) (head (i + 2)))
    (stop : ChainPeriod.Window T ChainSuffix.target 0 5 (head k) (head (k + 1)))
    (A B : Chart n)
    (oa : Designable (T.pullbackOrderEmbedding A.emb))
    (ob : Designable (T.pullbackOrderEmbedding B.emb))
    (wall : Fin h → Arc n) (distinct : Function.Injective fun z => (wall z).left)
    (mem : ∀ z, wall z ∈ T.arcs)
    (sides : ∀ x y, ChainBarrier.Misses A x → ChainBarrier.Misses B y → ∀ z,
      (wall z).left < x ∧ x < (wall z).right ∧
        (y < (wall z).left ∨ (wall z).right < y))
    (wide : b < h) :
    ¬ Designable T ∧
      ∀ {m}, m ≤ b → ∀ {S : SecondaryStructure m}, RecutOccurs S T → Designable S := by
  refine ⟨ChainPeriod.conflict T head k start steps stop, ?_⟩
  intro m small S inside
  rcases short_factors A B wall distinct mem sides wide small inside with pos | pos
  · exact pos.inherits oa
  · exact pos.inherits ob

/-- A negative host with two eligible positive charts rules out every
forbidden catalogue bounded below the separator width. The patterns
themselves need not satisfy the host eligibility predicate. -/
theorem no_bounded_catalogue (eligible forbidden : {n : Nat} → SecondaryStructure n → Prop)
    (hosts : ∀ b : Nat, ∃ n, ∃ T : SecondaryStructure n, eligible T ∧ ¬ Designable T ∧
      ∀ {m}, m ≤ b → ∀ {S : SecondaryStructure m}, RecutOccurs S T →
        ∃ k, ∃ U : SecondaryStructure k, eligible U ∧ Designable U ∧ RecutOccurs S U)
    (b : Nat) (bounded : ∀ {m}, ∀ S : SecondaryStructure m, forbidden S → m ≤ b) :
    ¬ (∀ {n}, ∀ T : SecondaryStructure n, eligible T →
      (Designable T ↔ ∀ {m}, ∀ S : SecondaryStructure m, forbidden S → ¬ RecutOccurs S T)) := by
  intro characterization
  obtain ⟨n,T,eligibleT,bad,controls⟩ := hosts b
  apply bad
  apply (characterization T eligibleT).mpr
  intro m S inList inside
  obtain ⟨k,U,eligibleU,good,there⟩ := controls (bounded S inList) inside
  exact (characterization U eligibleU).mp good S inList there

/-- A family with bounded restrictions positive yields arbitrarily large
minimal obstructions under gap restriction. -/
theorem unbounded_minima
    (hosts : ∀ b : Nat, ∃ n, ∃ T : SecondaryStructure n, ¬ Designable T ∧
      ∀ {m}, m ≤ b → ∀ {S : SecondaryStructure m}, Occurs S T → Designable S) :
    ∀ b : Nat, ∃ n > b, ∃ S : SecondaryStructure n, Minimal S := by
  intro b
  obtain ⟨n,T,bad,small⟩ := hosts b
  obtain ⟨m,S,minimal,inside⟩ := GapBasis.extract T bad
  exact ⟨m,lt_of_not_ge (fun bound => minimal.1 (small bound inside)),S,minimal⟩

private theorem minimal_excludes_recut_smaller {m n : Nat} {S : SecondaryStructure m}
    {T : SecondaryStructure n} (small : m < n) (bad : ¬ Designable S)
    (minimal : Minimal T) : ¬ RecutOccurs S T := by
  rintro ⟨p,geo,h⟩
  exact GapBasis.minimal_excludes_smaller small
    (fun good => bad ((ChordTransport.designable_iff p geo S).mp good)) minimal h

/-- Increasing obstruction sizes sharpen unbounded minima to an indexed
antichain, even when occurrences allow circular re-cuts of the pattern. -/
theorem indexed_antichain
    (unbounded : ∀ b : Nat, ∃ n > b, ∃ S : SecondaryStructure n, Minimal S) :
    ∃ (size : Nat → Nat) (family : ∀ k, SecondaryStructure (size k)),
      StrictMono size ∧ (∀ k, Minimal (family k)) ∧
      ∀ i j, i ≠ j → ¬ RecutOccurs (family i) (family j) := by
  classical
  let next : (b : Nat) → {n : Nat // b < n ∧ ∃ S : SecondaryStructure n, Minimal S} :=
    fun b => ⟨Classical.choose (unbounded b), Classical.choose_spec (unbounded b)⟩
  let bounds : Nat → Nat := fun k => Nat.rec 0 (fun _ b => (next b).val) k
  let size (k : Nat) := (next (bounds k)).val
  let family (k : Nat) : SecondaryStructure (size k) :=
    Classical.choose (next (bounds k)).property.2
  have growth : StrictMono size := strictMono_nat_of_lt_succ fun k => (next (bounds (k+1))).property.1
  have good (k) : Minimal (family k) := Classical.choose_spec (next (bounds k)).property.2
  refine ⟨size,family,growth,good,?_⟩
  intro i j ne
  rcases lt_or_gt_of_ne ne with lt | gt
  · exact minimal_excludes_recut_smaller (growth lt) (good i).1 (good j)
  · exact fun h => (not_le_of_gt (growth gt)) h.size_le

#print axioms bounded_negative
#print axioms short_factors
#print axioms no_bounded_catalogue
#print axioms indexed_antichain
end ChainAntichain
