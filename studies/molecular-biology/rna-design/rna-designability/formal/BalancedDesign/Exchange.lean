import RNA.Structure
import Mathlib.Combinatorics.Enumerative.InclusionExclusion
import Mathlib.Data.Fintype.Lattice
import Mathlib.Data.Fintype.Quotient
import Mathlib.SetTheory.Cardinal.Finite
namespace RNA.IsolatedPairs
open Finset
variable {n : Nat}

def Hits (a b : Arc n) : Prop := a.ShareEndpoint b ∨ a.Crosses b

private theorem hits_comm (a b : Arc n) : Hits a b ↔ Hits b a := by
  simp only [Hits, Arc.shareEndpoint_symm (a := a) (b := b), Arc.crosses_symm (a := a) (b := b)]

noncomputable def neighbors (T R : SecondaryStructure n) : Finset (Arc n) := by
  classical
  exact T.arcs.filter fun a => ∃ b ∈ R.arcs, Hits a b

def IsExchange (T R : SecondaryStructure n) : Prop :=
  R.arcs.Nonempty ∧ Disjoint R.arcs T.arcs ∧ (neighbors T R).card ≤ R.arcs.card

private theorem mem_neighbors {T R : SecondaryStructure n} {a : Arc n} :
    a ∈ neighbors T R ↔ a ∈ T.arcs ∧ ∃ b ∈ R.arcs, Hits a b := by
  classical
  simp [neighbors]

private theorem mixed {T R : SecondaryStructure n} {a b : Arc n}
    (ha : a ∈ T.arcs \ neighbors T R) (hb : b ∈ R.arcs) : ¬ Hits a b := by
  obtain ⟨ht, hn⟩ := mem_sdiff.mp ha
  exact fun h => hn (mem_neighbors.mpr ⟨ht, b, hb, h⟩)

theorem uniqueDesigns_iff_no_exchange (w : Sequence n) (T : SecondaryStructure n) :
    UniqueDesigns w T ↔ StructureCompatible w T ∧
      ∀ R, IsExchange T R → ¬ StructureCompatible w R := by
  classical
  constructor
  · rintro ⟨ht, strict⟩
    refine ⟨ht, ?_⟩
    rintro R ⟨hne,hd,hs⟩ hr
    let K := T.arcs \ neighbors T R
    have hu : Disjoint K R.arcs := hd.symm.mono_left sdiff_subset
    let S : SecondaryStructure n := {
      arcs := K ∪ R.arcs
      isPartialMatching := by
        intro a ha b hb hit
        rcases mem_union.mp ha with h | h <;> rcases mem_union.mp hb with g | g
        · exact T.isPartialMatching (mem_sdiff.mp h).1 (mem_sdiff.mp g).1 hit
        · exact (mixed h g (Or.inl hit)).elim
        · exact (mixed g h ((hits_comm a b).mp (Or.inl hit))).elim
        · exact R.isPartialMatching h g hit
      isNoncrossing := by
        intro a ha b hb hit
        rcases mem_union.mp ha with h | h <;> rcases mem_union.mp hb with g | g
        · exact T.isNoncrossing (mem_sdiff.mp h).1 (mem_sdiff.mp g).1 hit
        · exact mixed h g (Or.inr hit)
        · exact mixed g h ((hits_comm a b).mp (Or.inr hit))
        · exact R.isNoncrossing h g hit }
    have hc : StructureCompatible w S := by
      intro a ha
      rcases mem_union.mp ha with h | h
      · exact ht a (mem_sdiff.mp h).1
      · exact hr a h
    obtain ⟨e,he⟩ := hne
    have heS : e ∈ S.arcs := mem_union_right K he
    have hdiff : S ≠ T := fun h => disjoint_left.mp hd he (h ▸ heS)
    have hlt := strict S hc hdiff
    change (K ∪ R.arcs).card < T.arcs.card at hlt
    rw [card_union_of_disjoint hu] at hlt
    have hn : neighbors T R ⊆ T.arcs := fun _ h => (mem_neighbors.mp h).1
    have hk : K.card + (neighbors T R).card = T.arcs.card := card_sdiff_add_card_eq_card hn
    omega
  · rintro ⟨ht, hx⟩
    refine ⟨ht, ?_⟩
    intro S hs hne
    by_contra! hle
    let R : SecondaryStructure n := {
      arcs := S.arcs \ T.arcs
      isPartialMatching := fun {_} h {_} g => S.isPartialMatching (mem_sdiff.mp h).1 (mem_sdiff.mp g).1
      isNoncrossing := fun {_} h {_} g => S.isNoncrossing (mem_sdiff.mp h).1 (mem_sdiff.mp g).1 }
    have hdis : Disjoint R.arcs T.arcs := disjoint_sdiff_self_left
    have hneR : R.arcs.Nonempty := by
      by_contra! h
      have sub : S.arcs ⊆ T.arcs := by
        intro a ha
        by_contra hab
        have hm : a ∈ R.arcs := mem_sdiff.mpr ⟨ha,hab⟩
        rw [h] at hm
        exact notMem_empty a hm
      exact hne (SecondaryStructure.ext (eq_of_subset_of_card_le sub hle))
    have sub : neighbors T R ⊆ T.arcs \ S.arcs := by
      intro a ha
      obtain ⟨ht',b,hb,hit⟩ := mem_neighbors.mp ha
      obtain ⟨hs',hn⟩ := mem_sdiff.mp hb
      refine mem_sdiff.mpr ⟨ht', ?_⟩
      intro hsa
      rcases hit with h | h
      · exact hn (S.isPartialMatching hsa hs' h ▸ ht')
      · exact S.isNoncrossing hsa hs' h
    have sz : (neighbors T R).card ≤ R.arcs.card :=
      (card_le_card sub).trans (card_sdiff_le_card_sdiff_iff.mpr hle)
    exact hx R ⟨hneR,hdis,sz⟩ (fun a ha => hs a (mem_sdiff.mp ha).1)


/-- The quotient by edges forgets their orientation and includes isolated positions. -/
def EdgeRel (E : Finset (Arc n)) (i j : Fin n) : Prop :=
  ∃ e ∈ E, e.left = i ∧ e.right = j

def Satisfies (E : Finset (Arc n)) (w : Sequence n) : Prop :=
  ∀ e ∈ E, Compatible (w e.left) (w e.right)

def IsBipartition (E : Finset (Arc n)) (b : Fin n → Bool) : Prop :=
  ∀ e ∈ E, b e.left ≠ b e.right

private def flip (b : Bool) (x : Nucleotide) : Nucleotide := if b then x.comp else x

@[simp] private theorem flip_twice (b : Bool) (x : Nucleotide) : flip b (flip b x) = x := by
  cases b <;> cases x <;> rfl

private theorem colors_iff {a b : Bool} (hd : a ≠ b) (x y : Nucleotide) :
    Compatible x y ↔ flip a x = flip b y := by
  cases a <;> cases b <;> cases x <;> cases y <;> first | contradiction | decide

private def graphEquiv (E : Finset (Arc n)) (s : Fin n → Bool) (hs : IsBipartition E s) :
    {w : Sequence n // Satisfies E w} ≃ (Quot (EdgeRel E) → Nucleotide) where
  toFun w := Quot.lift (fun i => flip (s i) (w.val i)) (by
    rintro i j ⟨e,he,rfl,rfl⟩
    exact (colors_iff (hs e he) _ _).mp (w.property e he))
  invFun f := ⟨fun i => flip (s i) (f (Quot.mk _ i)), by
    intro e he
    apply (colors_iff (hs e he) _ _).mpr
    simp only [flip_twice]
    exact congrArg f (Quot.sound (show EdgeRel E e.left e.right from ⟨e,he,rfl,rfl⟩))⟩
  left_inv w := by
    apply Subtype.ext
    funext i
    exact flip_twice _ _
  right_inv f := by
    funext v
    induction v using Quot.inductionOn with
    | _ i => exact flip_twice _ _

private def polarity : Nucleotide → Bool
  | .A | .C => true
  | .U | .G => false

private theorem polarity_diff {x y : Nucleotide} (h : Compatible x y) :
    polarity x ≠ polarity y := by
  obtain rfl := h
  cases x <;> decide

/-- All input to this integer is geometry: bipartiteness and the number of components. -/
noncomputable def graphWeight (E : Finset (Arc n)) : ℕ := by
  classical
  exact if ∃ b, IsBipartition E b then 4 ^ Nat.card (Quot (EdgeRel E)) else 0

theorem graphWeight_eq_count (E : Finset (Arc n)) :
    graphWeight E = Nat.card {w : Sequence n // Satisfies E w} := by
  classical
  unfold graphWeight
  split_ifs with h
  · obtain ⟨s,hs⟩ := h
    rw [Nat.card_congr (graphEquiv E s hs), Nat.card_fun]
    have hn : Nat.card Nucleotide = 4 := by rw [Nat.card_eq_fintype_card]; decide
    rw [hn]
  · have : IsEmpty {w : Sequence n // Satisfies E w} := ⟨fun w =>
      h ⟨fun i => polarity (w.val i), fun e he => polarity_diff (w.property e he)⟩⟩
    simp


noncomputable def exchangeFamily (T : SecondaryStructure n) : Finset (SecondaryStructure n) := by
  classical
  exact univ.filter (IsExchange T)

noncomputable def designIndex (T : SecondaryStructure n) : ℤ :=
  ∑ A ∈ (exchangeFamily T).powerset, (-1 : ℤ) ^ A.card *
    graphWeight (T.arcs ∪ A.biUnion SecondaryStructure.arcs)

private abbrev WordFor (T : SecondaryStructure n) := {w : Sequence n // StructureCompatible w T}

private noncomputable def event (T R : SecondaryStructure n) : Finset (WordFor T) := by
  classical
  exact univ.filter fun w => StructureCompatible w.val R

private noncomputable def jointEquiv (T : SecondaryStructure n) (A : Finset (SecondaryStructure n)) :
    ↥(A.inf (event T)) ≃ {w : Sequence n // Satisfies (T.arcs ∪ A.biUnion SecondaryStructure.arcs) w} where
  toFun w := ⟨w.val.val, by
    intro e he
    rcases mem_union.mp he with ht | h
    · exact w.val.property e ht
    · obtain ⟨R,hr,he⟩ := mem_biUnion.mp h
      have hw : StructureCompatible w.val.val R := by
        simpa [event] using (Finset.mem_inf.mp w.property R hr)
      exact hw e he⟩
  invFun w := ⟨⟨w.val, fun e he => w.property e (mem_union_left _ he)⟩, by
    apply Finset.mem_inf.mpr
    intro R hr
    simp only [event, mem_filter, mem_univ, true_and]
    exact fun e he => w.property e (mem_union_right _ (mem_biUnion.mpr ⟨R,hr,he⟩))⟩
  left_inv _ := rfl
  right_inv _ := rfl

private noncomputable def avoidEquiv (T : SecondaryStructure n) :
    ↥((exchangeFamily T).inf fun R => (event T R)ᶜ) ≃ {w : Sequence n // UniqueDesigns w T} where
  toFun w := ⟨w.val.val, by
    apply (uniqueDesigns_iff_no_exchange _ _).mpr
    refine ⟨w.val.property, ?_⟩
    intro R hr
    have hm : R ∈ exchangeFamily T := by simpa [exchangeFamily] using hr
    simpa [event] using Finset.mem_inf.mp w.property R hm⟩
  invFun w := ⟨⟨w.val,w.property.1⟩, by
    apply Finset.mem_inf.mpr
    intro R hr
    have h := (uniqueDesigns_iff_no_exchange _ _).mp w.property
    have hx : IsExchange T R := by simpa [exchangeFamily] using hr
    simpa [event] using h.2 R hx⟩
  left_inv _ := rfl
  right_inv _ := rfl

/-- A target-only signed sum counts every designing word, including at score zero. -/
theorem designIndex_eq_card (T : SecondaryStructure n) :
    designIndex T = (Nat.card {w : Sequence n // UniqueDesigns w T} : ℤ) := by
  classical
  rw [← Nat.card_congr (avoidEquiv T), Nat.card_eq_fintype_card, Fintype.card_coe,
    inclusion_exclusion_card_inf_compl]
  unfold designIndex
  apply sum_congr rfl
  intro A _
  have h := Nat.card_congr (jointEquiv T A)
  rw [Nat.card_eq_fintype_card, Fintype.card_coe, ← graphWeight_eq_count] at h
  rw [h]

theorem designable_iff_designIndex_pos (T : SecondaryStructure n) :
    Designable T ↔ 0 < designIndex T := by
  classical
  rw [designIndex_eq_card, Int.natCast_pos, Nat.card_eq_fintype_card, Fintype.card_pos_iff]
  exact ⟨fun ⟨w,h⟩ => ⟨⟨w,h⟩⟩, fun ⟨⟨w,h⟩⟩ => ⟨w,h⟩⟩

/-- The same geometric sum restricted to a selected family of competitors. -/
noncomputable def indexOver (T : SecondaryStructure n) (F : Finset (SecondaryStructure n)) : ℤ :=
  ∑ A ∈ F.powerset, (-1 : ℤ) ^ A.card * graphWeight (T.arcs ∪ A.biUnion SecondaryStructure.arcs)

/-- A subfamily is sufficient when its events cover all compatible exchange events. -/
theorem indexOver_eq_designIndex_of_cover (T : SecondaryStructure n)
    (F : Finset (SecondaryStructure n)) (sound : ∀ Q ∈ F, IsExchange T Q)
    (cover : ∀ (w : Sequence n), StructureCompatible w T → ∀ R, IsExchange T R →
      StructureCompatible w R → ∃ Q ∈ F, StructureCompatible w Q) :
    indexOver T F = designIndex T := by
  classical
  have heq : F.inf (fun Q => (event T Q)ᶜ) =
      (exchangeFamily T).inf (fun Q => (event T Q)ᶜ) := by
    ext w
    simp only [Finset.mem_inf, mem_compl, event, mem_filter, mem_univ, true_and,
      exchangeFamily]
    constructor
    · intro avoid R hr hw
      obtain ⟨Q,hQ,hc⟩ := cover w.val w.property R hr hw
      exact avoid Q hQ hc
    · intro avoid Q hQ
      exact avoid Q (sound Q hQ)
  have evaluate (G : Finset (SecondaryStructure n)) :
      ((G.inf (fun Q => (event T Q)ᶜ)).card : ℤ) = indexOver T G := by
    rw [inclusion_exclusion_card_inf_compl]
    apply sum_congr rfl
    intro A _
    have h := Nat.card_congr (jointEquiv T A)
    rw [Nat.card_eq_fintype_card, Fintype.card_coe, ← graphWeight_eq_count] at h
    rw [h]
  change indexOver T F = indexOver T (exchangeFamily T)
  rw [← evaluate, ← evaluate, heq]

#print axioms designIndex_eq_card
#print axioms designable_iff_designIndex_pos
end RNA.IsolatedPairs
