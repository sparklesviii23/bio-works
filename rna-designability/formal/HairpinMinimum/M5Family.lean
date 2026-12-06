import HairpinMinimum.MarkedFace
namespace RNA.Hairpin.M5Family

abbrev len (q : Nat) := 10 + 5*q

/-- Inflate the five two-endpoint blocks by q interior sites each. -/
def embed (q : Nat) : Fin 10 ↪o Fin (len q) := OrderEmbedding.ofStrictMono
  (fun i => ⟨i.val + ((i.val+1)/2)*q, by
    have h : (i.val+1)/2 ≤ 5 := by omega
    have := Nat.mul_le_mul_right q h
    unfold len
    omega⟩) (by
    intro i j hij
    have h : (i.val+1)/2 ≤ (j.val+1)/2 := by omega
    have := Nat.mul_le_mul_right q h
    change i.val + _ < j.val + _
    omega)

private def stem (i : Fin 5) : Arc 10 :=
  ⟨⟨2*i.val,by omega⟩, ⟨2*i.val+1,by omega⟩, by change 2*i.val < 2*i.val+1; omega⟩

private def baseArcs := Finset.univ.image stem
private def base : SecondaryStructure 10 := ⟨baseArcs, by decide, by decide⟩
def target (q : Nat) := base.mapOrderEmbedding (embed q)

private def A : Fin 4 → Fin 10 := fun i => if i.val = 0 then 0 else if i.val = 1 then 2 else if i.val = 2 then 5 else 7
private def U : Fin 4 → Fin 10 := fun i => if i.val = 0 then 1 else if i.val = 1 then 3 else if i.val = 2 then 4 else 6
private def anchor : Fin 5 → Fin 10 := fun i => if i.val = 0 then 0 else if i.val = 1 then 2 else if i.val = 2 then 5 else if i.val = 3 then 7 else 8
private theorem anchor_A (i : Fin 4) : anchor i.castSucc = A i := by fin_cases i <;> rfl
private theorem distinct (i j : Fin 4) : A i ≠ U j := by
  revert i j
  decide

private def baseWord (i : Fin 10) : Nucleotide :=
  if ∃ j, i = A j then .A else if ∃ j, i = U j then .U else if i = 8 then .G else .C

def word (q : Nat) (i : Fin (len q)) : Nucleotide :=
  if ∃ j, i = embed q (A j) then .A else if ∃ j, i = embed q (U j) then .U
  else if i = embed q 8 then .G else .C

private theorem embedded_letter (q) (i : Fin 10) : word q (embed q i) = baseWord i := by
  simp only [word,baseWord,(embed q).injective.eq_iff]

private theorem span_stem (q) (i : Fin 5) :
    (embed q (stem i).left).val + q + 1 = (embed q (stem i).right).val := by
  change (2*i.val + ((2*i.val+1)/2)*q) + q + 1 = (2*i.val+1) + ((2*i.val+2)/2)*q
  have h : (2*i.val+1)/2 = i.val := by omega
  have h' : (2*i.val+2)/2 = i.val+1 := by omega
  rw [h,h',Nat.add_mul,Nat.one_mul]
  omega

private theorem size (q) : pairCount (target q) = 5 := by
  rw [target,SecondaryStructure.pairCount_mapOrderEmbedding]
  decide

private theorem admissible (q) : AdmissibleWord q (word q) (target q) := by
  have hc : ∀ i, Compatible (baseWord (stem i).left) (baseWord (stem i).right) := by decide
  constructor <;> intro a ha <;>
    obtain ⟨b,hb,rfl⟩ := (base.mem_mapOrderEmbedding_iff (embed q) _).mp ha <;>
    obtain ⟨i,_,rfl⟩ := Finset.mem_image.mp (show b ∈ baseArcs from hb)
  · exact (span_stem q i) ▸ Nat.lt_succ_self _
  · simpa only [Arc.mapOrderEmbedding_left, Arc.mapOrderEmbedding_right, embedded_letter] using hc i

/-- Candidate A/U arcs indexed by the two occurrences. -/
private def link (i j : Fin 4) : Arc 10 :=
  if h : A i < U j then ⟨A i,U j,h⟩ else ⟨U j,A i,lt_of_le_of_ne (le_of_not_gt h) (distinct i j).symm⟩

private theorem link_inc (i j : Fin 4) :
    (link i j).Incident (A i) ∧ (link i j).Incident (U j) := by
  unfold link
  split <;> exact ⟨by first | exact .inl rfl | exact .inr rfl,
    by first | exact .inl rfl | exact .inr rfl⟩

private theorem same_arc {n} {a b : Arc n} {x y : Fin n} (xy : x ≠ y)
    (ax : a.Incident x) (ay : a.Incident y) (bx : b.Incident x) (by' : b.Incident y) : a = b := by
  have oa := a.ordered
  have ob := b.ordered
  apply Arc.ext <;> apply Fin.ext <;>
    rcases ax with h | h <;> rcases ay with g | g <;> rcases bx with k | k <;> rcases by' with l | l <;>
    simp only [Fin.lt_def, Fin.ext_iff] at * <;> omega

/- On the eight A/U sites, crossing, collisions and the two span-one edges
exclude every reassignment. There are only 4^4 candidate functions. -/
set_option maxRecDepth 8192 in
set_option maxHeartbeats 1500000 in
private theorem four_choices (f : Fin 4 → Fin 4)
    (gaps : ∀ i, ¬ ((i = 1 ∧ f i = 0) ∨ (i = 2 ∧ f i = 3)))
    (geom : ∀ i j, i ≠ j → ¬ (link i (f i)).ShareEndpoint (link j (f j)) ∧
      ¬ (link i (f i)).Crosses (link j (f j))) : ∀ i, f i = i := by
  revert f
  decide

private theorem cover {q} (a : Arc (len q)) (hc : Compatible (word q a.left) (word q a.right)) :
    ∃ i, a.Incident (embed q (anchor i)) := by
  by_contra hn
  have notA (p) (hp : a.Incident p) : ¬ ∃ j, p = embed q (A j) := by
    rintro ⟨j,rfl⟩
    exact hn ⟨j.castSucc, by rwa [anchor_A]⟩
  have notG (p) (hp : a.Incident p) : p ≠ embed q 8 := by
    rintro rfl
    exact hn ⟨4,hp⟩
  simp only [word,ite_eq_right (notA _ a.incident_left),ite_eq_right (notA _ a.incident_right),
    ite_eq_right (notG _ a.incident_left),ite_eq_right (notG _ a.incident_right),Compatible] at hc
  split_ifs at hc <;> contradiction

private theorem partner {q} (i : Fin 4) (a : Arc (len q))
    (inc : a.Incident (embed q (A i))) (hc : Compatible (word q a.left) (word q a.right)) :
    ∃ j, a = (link i j).mapOrderEmbedding (embed q) := by
  have letter : word q (embed q (A i)) = .A := by
    rw [embedded_letter]
    have test : ∀ k, baseWord (A k) = .A := by decide
    exact test i
  have findU (p) (h : word q p = .U) : ∃ j, p = embed q (U j) := by
    unfold word at h
    split_ifs at h
    assumption
  obtain ⟨j,hj⟩ : ∃ j, a.Incident (embed q (U j)) := by
    rcases inc with h | h
    · rw [h] at letter
      have u : word q a.right = .U := (show _ = _ from hc).trans (congrArg Nucleotide.comp letter)
      obtain ⟨j,hj⟩ := findU _ u
      exact ⟨j,.inr hj.symm⟩
    · rw [h] at letter
      have u : word q a.left = .U := (show _ = _ from compatible_symm hc).trans (congrArg Nucleotide.comp letter)
      obtain ⟨j,hj⟩ := findU _ u
      exact ⟨j,.inl hj.symm⟩
  obtain ⟨hA,hU⟩ := link_inc i j
  exact ⟨j,same_arc (fun e => distinct i j ((embed q).injective e)) inc hj
    ((Arc.mapOrderEmbedding_incident_iff _ _ _).mpr hA)
    ((Arc.mapOrderEmbedding_incident_iff _ _ _).mpr hU)⟩

private abbrev lifted (q : Nat) (i : Fin 5) := (stem i).mapOrderEmbedding (embed q)

private theorem fifth {q} (g : Arc (len q)) (inc : g.Incident (embed q 8))
    (sp : g.left.val + q < g.right.val)
    (safe : ∀ i : Fin 4, ¬ g.ShareEndpoint (lifted q i.castSucc) ∧
      ¬ g.Crosses (lifted q i.castSucc)) : g = lifted q 4 := by
  have last := g.right.isLt
  unfold len at last
  rcases inc with h | h
  · have hl := congrArg Fin.val h
    apply Arc.ext h.symm
    apply Fin.ext
    change g.right.val = 9+5*q
    change 8+4*q = g.left.val at hl
    omega
  · have gap (i : Fin 4) : g.left.val < (lifted q i.castSucc).left.val ∨
        (lifted q i.castSucc).right.val < g.left.val := by
      let b := lifted q i.castSucc
      have endLt : b.right < g.right := by
        rw [← h]
        apply (embed q).lt_iff_lt.mpr
        change 2*i.val+1 < 8
        omega
      have nl : g.left ≠ b.left := fun e => (safe i).1 ⟨_,g.incident_left,.inl e⟩
      have nr : g.left ≠ b.right := fun e => (safe i).1 ⟨_,g.incident_left,.inr e⟩
      have cross := (safe i).2
      change ¬ g.Crosses b at cross
      simp only [Arc.Crosses,Fin.lt_def] at cross endLt
      change g.left.val < b.left.val ∨ b.right.val < g.left.val
      omega
    have g0 := gap 0
    have g1 := gap 1
    have g2 := gap 2
    have g3 := gap 3
    have hr := congrArg Fin.val h
    change 8+4*q = g.right.val at hr
    change g.left.val < 0+0*q ∨ 1+1*q < g.left.val at g0
    change g.left.val < 2+1*q ∨ 3+2*q < g.left.val at g1
    change g.left.val < 4+2*q ∨ 5+3*q < g.left.val at g2
    change g.left.val < 6+3*q ∨ 7+4*q < g.left.val at g3
    omega

theorem unique_m5 {q : Nat} (hq : 0 < q) : UniqueAt q (word q) (target q) := by
  apply (unique_iff_indexed (fun i => embed q (anchor i)) (by decide) (size q)
    (fun _ hs a ha => cover a (hs.2 a ha))).mpr
  refine ⟨admissible q,?_⟩
  intro S hs e hi
  let a (i : Fin 5) := (e i).val
  have mem (i) : a i ∈ S.arcs := (e i).property
  have sep {i j : Fin 5} (h : i ≠ j) : ¬ (a i).ShareEndpoint (a j) ∧ ¬ (a i).Crosses (a j) :=
    ⟨fun hit => h (e.injective (Subtype.ext (S.isPartialMatching (mem i) (mem j) hit))),
     S.isNoncrossing (mem i) (mem j)⟩
  have au (i : Fin 4) := partner i (a i.castSucc) (by simpa only [anchor_A] using hi i.castSucc)
    (hs.2 _ (mem _))
  choose f hf using au
  have same := four_choices f (by
    intro i bad
    have sp := hs.1 _ (mem i.castSucc)
    rw [hf] at sp
    rcases bad with ⟨rfl,hf'⟩ | ⟨rfl,hf'⟩ <;> rw [hf'] at sp
    · change 1 + 1*q + q < 2 + 1*q at sp
      omega
    · change 5 + 3*q + q < 6 + 3*q at sp
      omega) (by
    intro i j ne
    have h := sep (i := i.castSucc) (j := j.castSucc) (fun eq => ne (Fin.castSucc_injective _ eq))
    rw [hf,hf] at h
    simpa only [Arc.mapOrderEmbedding_shareEndpoint_iff,Arc.mapOrderEmbedding_crosses_iff] using h)
  have diag : ∀ i : Fin 4, link i i = stem i.castSucc := by decide
  have first (i : Fin 4) : a i.castSucc = lifted q i.castSucc := by rw [hf,same,diag]
  have finalArc := fifth (a 4) (hi 4) (hs.1 _ (mem _)) (by
    intro i
    rw [← first]
    exact sep (by intro eq; have := congrArg Fin.val eq; change 4 = i.val at this; omega))
  have allStem (i : Fin 5) : a i = lifted q i := by
    refine Fin.lastCases ?_ first i
    exact finalArc
  apply SecondaryStructure.ext
  apply Finset.eq_of_subset_of_card_le
  · intro x hx
    obtain ⟨i,he⟩ := e.surjective ⟨x,hx⟩
    change _ ∈ (base.mapOrderEmbedding _).arcs
    rw [← (show a i = x from congrArg Subtype.val he), allStem]
    exact (base.mapOrderEmbedding_mem_iff _ _).mpr (Finset.mem_image_of_mem stem (Finset.mem_univ _))
  · have card := Fintype.card_congr e
    rw [Fintype.card_fin,Fintype.card_coe] at card
    change pairCount (target q) ≤ _
    rw [size]
    exact card.le

theorem has_m5 (q : Nat) : HasM5 (target q) := by
  refine ⟨none,?_⟩
  have lengthEq (a) (ha : a ∈ (target q).arcs) : a.left.val + q + 1 = a.right.val := by
    obtain ⟨b,hb,rfl⟩ := (base.mem_mapOrderEmbedding_iff (embed q) _).mp ha
    obtain ⟨i,_,rfl⟩ := Finset.mem_image.mp (show b ∈ baseArcs from hb)
    exact span_stem q i
  have allRoot : pairedChildren (target q) none = Finset.univ := by
    apply Finset.eq_univ_of_forall
    intro a
    refine Finset.mem_filter.mpr ⟨Finset.mem_univ _,(parent_eq_root_iff _ _).mpr ?_⟩
    intro b hab
    obtain ⟨hl,hr⟩ := hab
    have := lengthEq a.val a.property
    have := lengthEq b.val b.property
    simp only [Fin.lt_def] at hl hr
    omega
  change 4 < (pairedChildren (target q) none).card
  rw [allRoot,Finset.card_univ,Fintype.card_coe]
  change 4 < pairCount (target q)
  rw [size]
  decide

#print axioms unique_m5
#print axioms has_m5
end RNA.Hairpin.M5Family
