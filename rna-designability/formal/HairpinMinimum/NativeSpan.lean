import HairpinMinimum.BlockedRun
namespace RNA.Hairpin.Locality.NativeSpan

def site (p i : Nat) : Nat := i + p * (i / 3)

theorem site_strictMono (p : Nat) : StrictMono (site p) := by
  intro i j h
  have hd : i / 3 ≤ j / 3 := by omega
  have hm := Nat.mul_le_mul_left p hd
  unfold site
  omega

theorem site_three (p i : Nat) : site p (i + 3) = site p i + (p + 3) := by
  have hd : (i + 3) / 3 = i / 3 + 1 := by omega
  simp [site, hd, Nat.mul_add]
  omega

theorem site_span (p i j : Nat) :
    i + 2 < j ↔ site p i + (p + 2) < site p j := by
  have h : i + 3 ≤ j ↔ site p (i + 3) ≤ site p j :=
    (site_strictMono p).le_iff_le.symm
  rw [site_three] at h
  omega

def emb (p n : Nat) : Fin n ↪o Fin (site p n) :=
  OrderEmbedding.ofStrictMono
    (fun i => ⟨site p i.val, site_strictMono p i.isLt⟩)
    (fun _ _ h => site_strictMono p h)

noncomputable def mask {n : Nat} (p : Nat) (A : Fin n → Bool) : Fin (site p n) → Bool :=
  Function.extend (emb p n) A (fun _ => true)

noncomputable def fillC {n : Nat} (p : Nat) (w : Sequence n) : Sequence (site p n) :=
  Function.extend (emb p n) w (fun _ => Nucleotide.C)

theorem marked_word_iff {n : Nat} (p : Nat) (A : Fin n → Bool)
    (T : SecondaryStructure n) (w : Sequence (site p n)) :
    MarkedUnique (p + 2) (mask p A) w (T.mapOrderEmbedding (emb p n)) ↔
      MarkedUnique 2 A (w ∘ emb p n) T := by
  have agree : mask p A ∘ emb p n = A := Function.extend_comp (emb p n).injective _ _
  have openRange (i : Fin (site p n)) (h : mask p A i = false) :
      ∃ j, emb p n j = i := by
    by_contra miss
    have eq := Function.extend_apply' A (fun _ => true) i miss
    exact Bool.noConfusion (h.symm.trans eq)
  have eq := marked_equiv_of_range (emb p n) (mask p A) w T
    (θ := 2) (φ := p + 2) (fun a => (site_span p a.left.val a.right.val).mp)
    (fun a _ => (site_span p a.left.val a.right.val).mpr) openRange
  rwa [agree] at eq

/-- Transfer a G-free ordinary design along an embedding. The artificial
    source mask may mark any C sites. Those sites and newly inserted C sites
    are inert even though the resulting target is ordinary. -/
theorem fillC_along {m n θ φ : Nat} (e : Fin m ↪o Fin n) (w : Sequence m)
    (A : Fin m → Bool) (onlyC : ∀ i, A i = true → w i = .C)
    (noG : ∀ i, w i ≠ .G) (T : SecondaryStructure m) (design : UniqueAt θ w T)
    (grow : ∀ a : Arc m, a.left.val + θ < a.right.val →
      (e a.left).val + φ < (e a.right).val)
    (shrink : ∀ a : Arc m, OpenEnds A a →
      (e a.left).val + φ < (e a.right).val → a.left.val + θ < a.right.val) :
    UniqueAt φ (Function.extend e w (fun _ => Nucleotide.C)) (T.mapOrderEmbedding e) := by
  classical
  let W := Function.extend e w (fun _ => Nucleotide.C)
  let M := Function.extend e A (fun _ => true)
  have agree : W ∘ e = w := Function.extend_comp e.injective _ _
  have maskAgree : M ∘ e = A := Function.extend_comp e.injective _ _
  have open_of_compat {k} (m : Fin k → Bool) (u : Sequence k)
      (oc : ∀ i, m i = true → u i = .C) (ng : ∀ i, u i ≠ .G)
      (a : Arc k) (ok : Compatible (u a.left) (u a.right)) : OpenEnds m a := by
    constructor
    · apply Bool.eq_false_iff.mpr
      intro hm
      rw [oc _ hm] at ok
      exact ng _ ok
    · apply Bool.eq_false_iff.mpr
      intro hm
      rw [oc _ hm] at ok
      have hn := ng a.left
      revert ok hn
      cases u a.left <;> decide
  have sm : MarkedUnique θ A w T :=
    ⟨⟨design.1, fun a ha => open_of_compat A w onlyC noG a (design.1.2 a ha)⟩,
      fun S h => design.2 S h.1⟩
  have openRange (i : Fin n) (hi : M i = false) : ∃ j, e j = i := by
    by_contra miss
    have eq : M i = true := Function.extend_apply' A (fun _ => true) i miss
    exact Bool.noConfusion (hi.symm.trans eq)
  have large := (marked_equiv_of_range e M W T grow
    (fun a h => shrink a (maskAgree ▸ h)) openRange).mpr
    (by rw [agree,maskAgree]; exact sm)
  have outside (i : Fin n) (miss : ¬ ∃ j, e j = i) : W i = .C :=
    Function.extend_apply' w (fun _ => .C) i miss
  have ng (i : Fin n) : W i ≠ .G := by
    by_cases h : ∃ j, e j = i
    · obtain ⟨j, rfl⟩ := h
      rw [show W (e j) = w j from congrFun agree j]
      exact noG j
    · rw [outside i h]
      decide
  have absent (i : Fin n) (hi : M i = true) : W i = .C := by
    by_cases h : ∃ j, e j = i
    · obtain ⟨j,rfl⟩ := h
      rw [show W (e j) = w j from congrFun agree j]
      exact onlyC j ((congrFun maskAgree j).symm.trans hi)
    · exact outside i h
  exact ⟨large.1.1, fun S legal => large.2 S
    ⟨legal, fun a ha => open_of_compat M W absent ng a (legal.2 a ha)⟩⟩

theorem ordinary_fillC {n : Nat} (p : Nat) (w : Sequence n)
    (noG : ∀ i, w i ≠ .G) (T : SecondaryStructure n) (design : UniqueAt 2 w T) :
    UniqueAt (p + 2) (fillC p w) (T.mapOrderEmbedding (emb p n)) :=
  fillC_along (emb p n) w (fun _ => false) (by simp) noG T design
    (fun a => (site_span p a.left.val a.right.val).mp)
    (fun a _ => (site_span p a.left.val a.right.val).mpr)

/-- Insert an inert run just before the cut site. -/
def gapEmb (n cut pad : Nat) : Fin n ↪o Fin (n+pad) :=
  OrderEmbedding.ofStrictMono
    (fun i => ⟨if i.val < cut then i.val else i.val+pad,
      by have := i.isLt; split <;> omega⟩)
    (fun i j lt => by
      have h : i.val < j.val := lt
      change (if i.val < cut then i.val else i.val+pad) <
        (if j.val < cut then j.val else j.val+pad)
      split <;> split <;> omega)

/-- A run of θ inert sites just before the cut permits arbitrary gap
    expansion. Every active pair across the cut already has legal span. -/
theorem fillC_gap {n θ : Nat} (cut pad : Nat) (w : Sequence n)
    (noG : ∀ i, w i ≠ .G)
    (gapC : ∀ i : Fin n, i.val < cut → cut ≤ i.val+θ → w i = .C)
    (T : SecondaryStructure n) (design : UniqueAt θ w T) :
    UniqueAt θ (Function.extend (gapEmb n cut pad) w (fun _ => Nucleotide.C))
      (T.mapOrderEmbedding (gapEmb n cut pad)) := by
  let maskC (i : Fin n) : Bool := decide (i.val < cut ∧ cut ≤ i.val+θ)
  refine fillC_along (gapEmb n cut pad) w maskC ?_ noG T design ?_ ?_
  · intro i hi
    have hm := of_decide_eq_true hi
    exact gapC i hm.1 hm.2
  · intro a ha
    change (if a.left.val < cut then a.left.val else a.left.val+pad) + θ <
      (if a.right.val < cut then a.right.val else a.right.val+pad)
    split <;> split <;> omega
  · intro a ho hs
    have ord : a.left.val < a.right.val := a.ordered
    have hl : ¬ (a.left.val < cut ∧ cut ≤ a.left.val+θ) := by
      have hl := ho.1
      simpa only [maskC, decide_eq_false_iff_not] using hl
    change (if a.left.val < cut then a.left.val else a.left.val+pad) + θ <
      (if a.right.val < cut then a.right.val else a.right.val+pad) at hs
    split at hs <;> split at hs <;> omega

/-- A design of the larger plain target would also design it with any mask
    avoiding its target endpoints, including inserted padding and old blockers. -/
theorem plain_bad_of_marked_bad {n : Nat} (p : Nat) (A : Fin n → Bool)
    (T : SecondaryStructure n) (openT : ∀ a ∈ T.arcs, OpenEnds A a)
    (bad : ¬ ∃ w, MarkedUnique 2 A w T) :
    ¬ ∃ w, UniqueAt (p + 2) w (T.mapOrderEmbedding (emb p n)) := by
  rintro ⟨w, hw⟩
  have agree : mask p A ∘ emb p n = A := Function.extend_comp (emb p n).injective _ _
  have md : MarkedUnique (p + 2) (mask p A) w (T.mapOrderEmbedding (emb p n)) := by
    refine ⟨⟨hw.1, ?_⟩, fun S h => hw.2 S h.1⟩
    intro b hb
    obtain ⟨a, ha, rfl⟩ := (T.mem_mapOrderEmbedding_iff _ _).mp hb
    have old := openT a ha
    change OpenEnds (mask p A ∘ emb p n) a
    rwa [agree]
  exact bad ⟨_, (marked_word_iff p A T w).mp md⟩

#print axioms site_span
#print axioms marked_word_iff
#print axioms fillC_along
#print axioms ordinary_fillC
#print axioms fillC_gap
#print axioms plain_bad_of_marked_bad
end RNA.Hairpin.Locality.NativeSpan
