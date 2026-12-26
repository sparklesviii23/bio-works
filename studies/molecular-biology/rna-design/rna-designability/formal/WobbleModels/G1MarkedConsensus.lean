import WobbleModels.G1ProtectedTrack
namespace SixPair.Planted
open RNA Lateral Contour NativeFaces Presentation WeightedGap CircularSymmetry Plane Plane.Grove
variable {n : Nat} {T : SecondaryStructure n}

/-- The statement about the word is independent of the choice of a normal target. -/
def Consensus (w : Sequence n) : Prop :=
  ∀ (A B : SecondaryStructure n), Normal w A → Normal w B → ∀ i j, w i = .G →
    PositionPartner A i j → PositionPartner B i j

theorem spine_consensus {p : BackboneGuard.PathHeight} (s : Spine p 0) (u : OnePerSign s)
    (clean : ProtectedSides s) : Consensus (letters s.word) := by
  intro A B na nb i j g pair
  have bi : B.positionPaired i := by
    by_contra h
    have := nb.2 i h
    rw [g] at this; contradiction
  obtain ⟨k,pk⟩ := (positionPaired_iff_exists_partner B i).mp bi
  have aj := rendered_agreement s u clean na i j g pair
  have bk := rendered_agreement s u clean nb i k g pk
  exact (positionPartner_unique aj bk).symm ▸ pk

private theorem normal_reflect (w : Sequence n) (k : Fin n) (A : SecondaryStructure n) (h : Normal w A) :
    Normal (w ∘ mirror k) (reflect k A) := by
  constructor
  · intro a ha
    obtain ⟨b,hb,rfl⟩ := Finset.mem_map.mp ha
    have weight : WeightedGap.edge (w ∘ mirror k) (chord k b) = WeightedGap.edge w b := by
      unfold chord
      split
      · simp [WeightedGap.edge]
      · simp only [WeightedGap.edge, Function.comp_apply,mirror_twice]
        cases w b.left <;> cases w b.right <;> rfl
    exact weight.trans (h.1 _ hb)
  · intro i hi
    apply h.2
    exact fun m => hi (by simpa using (paired k A (mirror k i)).mpr m)

theorem consensus_reflect {w : Sequence n} (k : Fin n) (cons : Consensus w) : Consensus (w ∘ mirror k) := by
  intro A B a b i j g pair
  have undo (C : SecondaryStructure n) (h : Normal (w ∘ mirror k) C) : Normal w (reflect k C) := by
    have eq : (w ∘ mirror k) ∘ mirror k = w := funext (fun x => by simp)
    exact eq ▸ normal_reflect (w ∘ mirror k) k C h
  have pa := (reflected_partner k (reflect k A) i j).mp (by simpa using pair)
  have pb := cons _ _ (undo A a) (undo B b) _ _ g pa
  simpa using (reflected_partner k (reflect k B) i j).mpr pb

structure MarkColor (M : Marks T) (w : Sequence n) : Prop where
  dots : ∀ p (i : Fin n), Mark.dot p i.val ∈ M → w i = .C
  wc : ∀ p q (i j : Fin n), Mark.port p i.val q j.val ∈ M → w j = (w i).comp
  injective : ∀ p q r (i j k l : Fin n), Mark.port p i.val q j.val ∈ M →
    Mark.port p k.val r l.val ∈ M → w i = w k → i = k

private theorem native_ports (v : Visits T none 0 n) (b : PairedNode T) :
    let p := parent T (.inl b)
    Mark.port p (L b) (some b) (R b) ∈ v.plane.marks none ∧
    Mark.port (some b) (R b) p (L b) ∈ v.plane.marks none := by
  dsimp only
  rw [v.marks_entries]
  simp only [Multiset.mem_coe,List.mem_flatMap]
  have e := (whole_inventory v _ (.inl b)).mpr rfl
  exact ⟨⟨_,e,List.mem_cons_self⟩,⟨_,e,List.mem_cons_of_mem _ List.mem_cons_self⟩⟩

theorem marked_design {w : Sequence n} (v : Visits T none 0 n)
    (colors : MarkColor (v.plane.marks none) w) (cons : Consensus w) : AllCDesign T := by
  have dots (i : Fin n) (dot : ¬ T.positionPaired i) : w i = .C := by
    let u : UnpairedPosition T := ⟨i,dot⟩
    apply colors.dots (parent T (.inr u)) i
    rw [v.marks_entries]
    exact List.mem_flatMap.mpr ⟨_,(whole_inventory v _ (.inr u)).mpr rfl,List.mem_cons_self⟩
  have nt : Normal w T := by
    constructor
    · intro a ha
      have cp := colors.wc _ _ _ _ (native_ports v ⟨a,ha⟩).1
      change w a.right = (w a.left).comp at cp
      unfold WeightedGap.edge
      rw [cp]; cases w a.left <;> rfl
    · intro i ui; rw [dots i ui]; rfl
  have siblings (p : PairedOrRootNode T) : ChildLeftLettersDistinct T w p := by
    intro a b ha hb eq
    have oa := (Finset.mem_filter.mp ha).2
    have ob := (Finset.mem_filter.mp hb).2
    have aa := (native_ports v a).1
    have bb := (native_ports v b).1
    rw [oa] at aa
    rw [ob] at bb
    exact PairedNode.left_injective T (colors.injective _ _ _ _ _ _ _ aa bb eq)
  have loc : LocallyDistinct T w := by
    refine ⟨siblings _,fun p => ⟨siblings _,?_⟩⟩
    intro a ha eq
    have aa := (native_ports v a).1
    rw [(Finset.mem_filter.mp ha).2] at aa
    have same := colors.injective _ _ _ _ _ _ _ aa (native_ports v p).2 eq
    have inner := (parent_pair_contains T (Finset.mem_filter.mp ha).2).2
    exact (not_lt_of_ge (le_of_eq same.symm)) (lt_trans a.val.ordered inner)
  exact ⟨w,dots,nt,of_partner_consensus nt dots loc (fun R h => cons R T h nt)⟩

#print axioms spine_consensus
#print axioms marked_design
end SixPair.Planted
