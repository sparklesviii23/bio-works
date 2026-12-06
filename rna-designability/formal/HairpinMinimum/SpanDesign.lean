import RNA.StructureTransport
namespace RNA.Hairpin

variable {n : ℕ}

def SpanValid (θ : ℕ) (S : SecondaryStructure n) : Prop :=
  ∀ a ∈ S.arcs, a.left.val + θ < a.right.val

instance (θ : ℕ) (S : SecondaryStructure n) : Decidable (SpanValid θ S) := by
  unfold SpanValid
  infer_instance

def AdmissibleWord (θ : ℕ) (w : Sequence n) (S : SecondaryStructure n) : Prop :=
  SpanValid θ S ∧ StructureCompatible w S

def UniqueAt (θ : ℕ) (w : Sequence n) (T : SecondaryStructure n) : Prop :=
  AdmissibleWord θ w T ∧ ∀ S, AdmissibleWord θ w S → S ≠ T → pairCount S < pairCount T

theorem of_unrestricted {θ : ℕ} {w : Sequence n} {T : SecondaryStructure n}
    (hv : SpanValid θ T) (h : UniqueDesigns w T) : UniqueAt θ w T :=
  ⟨⟨hv, h.1⟩, fun S hs => h.2 S hs.2⟩

theorem monotone {θ φ : ℕ} (hθ : θ ≤ φ) {w : Sequence n} {T : SecondaryStructure n}
    (hv : SpanValid φ T) (h : UniqueAt θ w T) : UniqueAt φ w T := by
  refine ⟨⟨hv, h.1.2⟩, ?_⟩
  intro S hs hn
  apply h.2 S ⟨?_, hs.2⟩ hn
  intro a ha
  exact lt_of_le_of_lt (Nat.add_le_add_left hθ _) (hs.1 a ha)

private def restrictTo (S : SecondaryStructure n) (P : Finset (Arc n)) (h : P ⊆ S.arcs) :
    SecondaryStructure n where
  arcs := P
  isPartialMatching := fun {_} ha {_} hb => S.isPartialMatching (h ha) (h hb)
  isNoncrossing := fun {_} ha {_} hb => S.isNoncrossing (h ha) (h hb)

/-- For nonempty targets, all losses of uniqueness have a same-size witness. -/
theorem equal_size_test {θ : ℕ} {w : Sequence n} {T : SecondaryStructure n}
    (hp : 0 < pairCount T) :
    UniqueAt θ w T ↔ AdmissibleWord θ w T ∧
      ∀ S, AdmissibleWord θ w S → pairCount S = pairCount T → S = T := by
  classical
  constructor
  · intro h
    refine ⟨h.1, ?_⟩
    intro S hs he
    by_contra hn
    exact (Nat.ne_of_lt (h.2 S hs hn)) he
  · rintro ⟨ht, test⟩
    refine ⟨ht, ?_⟩
    intro S hs hn
    by_contra! hle
    have hlt : T.arcs.card < S.arcs.card :=
      lt_of_le_of_ne hle (fun e => hn (test S hs e.symm))
    obtain ⟨a, ha, hnot⟩ : ∃ a ∈ S.arcs, a ∉ T.arcs := by
      by_contra! hall
      exact (Nat.not_le_of_lt hlt) (Finset.card_le_card hall)
    obtain ⟨P, inP, sub, hcard⟩ := Finset.exists_subsuperset_card_eq
      (Finset.singleton_subset_iff.mpr ha) (show ({a} : Finset _).card ≤ pairCount T by rw [Finset.card_singleton]; omega) hle
    let R := restrictTo S P sub
    have hsub : R.arcs ⊆ S.arcs := sub
    have eq := test R ⟨fun b hb => hs.1 b (hsub hb), fun b hb => hs.2 b (hsub hb)⟩ hcard
    have mem : a ∈ R.arcs := inP (Finset.mem_singleton_self a)
    exact hnot (eq ▸ mem)

/-- Obstructions persist when unpaired sites are inserted and every legal
source arc remains legal at the new threshold. -/
theorem restrict_designer {m θ φ : ℕ} (e : Fin n ↪o Fin m) (T : SecondaryStructure n)
    (ht : SpanValid θ T)
    (stretch : ∀ a : Arc n, a.left.val + θ < a.right.val →
      (e a.left).val + φ < (e a.right).val)
    (w : Sequence m) (hw : UniqueAt φ w (T.mapOrderEmbedding e)) :
    UniqueAt θ (fun i => w (e i)) T := by
  refine ⟨⟨ht, (T.structureCompatible_mapOrderEmbedding_iff e w).1 hw.1.2⟩, ?_⟩
  intro S hs ne
  have hv : SpanValid φ (S.mapOrderEmbedding e) := by
    intro b hb
    obtain ⟨a, ha, rfl⟩ := (S.mem_mapOrderEmbedding_iff e b).1 hb
    exact stretch a (hs.1 a ha)
  have hc := (S.structureCompatible_mapOrderEmbedding_iff e w).2 hs.2
  have different : S.mapOrderEmbedding e ≠ T.mapOrderEmbedding e :=
    fun h => ne (SecondaryStructure.mapOrderEmbedding_injective e h)
  simpa using hw.2 _ ⟨hv, hc⟩ different

#print axioms restrict_designer
#print axioms monotone
#print axioms of_unrestricted
#print axioms equal_size_test
end RNA.Hairpin
