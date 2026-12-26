import WobbleModels.WeightedKernel
namespace SixPair
open RNA WeightedGap
variable {n : Nat}

/-- All six legal pair types have unit score. -/
def Designs (w : Sequence n) (T : SecondaryStructure n) : Prop :=
  legal w T ∧ ∀ R : SecondaryStructure n, legal w R → R ≠ T → R.arcs.card < T.arcs.card

def light : Nucleotide → Nat
  | .G | .U => 1
  | .A | .C => 0

def heavy : Nucleotide → Nucleotide
  | .G => .A
  | .U => .C
  | a => a

def pairedLabel : Nucleotide → Nucleotide → Nucleotide
  | .G, .U => .A
  | a, _ => a

def Normal (w : Sequence n) (T : SecondaryStructure n) : Prop :=
  (∀ a ∈ T.arcs, edge w a = 2) ∧ (∀ i, ¬ T.positionPaired i → light (w i) = 0)

-- The witness is an arc together with the other endpoint's letter.
noncomputable def normalize (T : SecondaryStructure n) (w : Sequence n) (i : Fin n) : Nucleotide :=
  if h : T.positionPaired i then
    let a := h.choose
    pairedLabel (w i) (if i = a.left then w a.right else w a.left)
  else heavy (w i)

private theorem on_arc (T : SecondaryStructure n) (w : Sequence n) (a : Arc n) (ha : a ∈ T.arcs) :
    normalize T w a.left = pairedLabel (w a.left) (w a.right) ∧
    normalize T w a.right = pairedLabel (w a.right) (w a.left) := by
  have h (i) (hi : a.Incident i) : T.positionPaired i := ⟨a,ha,hi⟩
  have eqn (i) (hi : a.Incident i) : (h i hi).choose = a :=
    T.eq_of_mem_of_incident (h i hi).choose_spec.1 ha (h i hi).choose_spec.2 hi
  constructor
  · simp [normalize, h _ a.incident_left, eqn _ a.incident_left]
  · simp [normalize, h _ a.incident_right, eqn _ a.incident_right]

private abbrev contracts (a b : Nucleotide) :=
  b = a ∨ (a = .G ∧ b = .A) ∨ (a = .U ∧ b = .C)

private theorem contract_normalize (T : SecondaryStructure n) (w : Sequence n) (i : Fin n) :
    contracts (w i) (normalize T w i) := by
  unfold normalize
  split
  · have paired (x y : Nucleotide) : contracts x (pairedLabel x y) := by
      cases x <;> cases y <;> decide
    apply paired
  · cases w i <;> decide

private theorem contract_pair (a b x y : Nucleotide) (hx : contracts a x) (hy : contracts b y)
    (h : 0 < weight x y) : 0 < weight a b := by
  revert hx hy h
  cases a <;> cases b <;> cases x <;> cases y <;> decide

theorem normalize_legal_back (T R : SecondaryStructure n) (w : Sequence n)
    (hr : legal (normalize T w) R) : legal w R :=
  fun a ha => contract_pair _ _ _ _ (contract_normalize T w _) (contract_normalize T w _) (hr a ha)

theorem normalize_normal (T : SecondaryStructure n) (w : Sequence n) (ht : legal w T) :
    Normal (normalize T w) T := by
  constructor
  · intro a ha
    obtain ⟨hl,hr⟩ := on_arc T w a ha
    have pos := ht a ha
    unfold edge at *
    rw [hl,hr]
    revert pos
    cases w a.left <;> cases w a.right <;> decide
  · intro i hi
    simp only [normalize, dite_eq_right hi]
    cases w i <;> rfl

theorem normalize_design (T : SecondaryStructure n) (w : Sequence n) (h : Designs w T) :
    Designs (normalize T w) T ∧ Normal (normalize T w) T := by
  have nh := normalize_normal T w h.1
  exact ⟨⟨fun a ha => by rw [nh.1 a ha]; decide,
    fun R hr => h.2 R (normalize_legal_back T R w hr)⟩, nh⟩

private def L (a : Arc n) := a.left
private def H (a : Arc n) := a.right

-- Exact endpoint accounting, including free positions. Valid for any nonnegative site cost.
theorem account (T : SecondaryStructure n) (f : Fin n → Nat) :
    (∑ i, f i) = (∑ a ∈ T.arcs, (f a.left + f a.right)) +
      ∑ i ∈ Finset.univ.filter (fun i => ¬ T.positionPaired i), f i := by
  let lefts := T.arcs.image L
  let rights := T.arcs.image H
  let free := Finset.univ.filter (fun i => ¬ T.positionPaired i)
  have both : Disjoint lefts rights := by
    apply Finset.disjoint_left.mpr
    intro i hi hj
    obtain ⟨a,ha,rfl⟩ := Finset.mem_image.mp hi
    obtain ⟨b,hb,eq⟩ := Finset.mem_image.mp hj
    have e := T.eq_of_mem_of_incident ha hb a.incident_left (Or.inr eq.symm)
    subst b
    exact a.right_ne_left eq
  have paired (i) : i ∈ lefts ∪ rights ↔ T.positionPaired i := by
    simp only [Finset.mem_union, lefts, rights, Finset.mem_image, L, H,
      SecondaryStructure.positionPaired, Arc.Incident]
    constructor
    · rintro (⟨a,ha,rfl⟩ | ⟨a,ha,rfl⟩)
      · exact ⟨a,ha,Or.inl rfl⟩
      · exact ⟨a,ha,Or.inr rfl⟩
    · rintro ⟨a,ha,h | h⟩
      · exact Or.inl ⟨a,ha,h.symm⟩
      · exact Or.inr ⟨a,ha,h.symm⟩
  have dis : Disjoint (lefts ∪ rights) free := Finset.disjoint_left.mpr
    (fun {_} hi hj => (Finset.mem_filter.mp hj).2 ((paired _).mp hi))
  have allsites : (lefts ∪ rights) ∪ free = Finset.univ := by
    ext i
    rw [Finset.mem_union, paired]
    simpa only [free, Finset.mem_filter, Finset.mem_univ, true_and, iff_true] using
      (Classical.em (T.positionPaired i))
  conv_lhs => rw [← allsites, Finset.sum_union dis, Finset.sum_union both]
  change ((∑ i ∈ T.arcs.image L, f i) + ∑ i ∈ T.arcs.image H, f i) + _ = _
  rw [Finset.sum_image, Finset.sum_image, Finset.sum_add_distrib]
  · rfl
  · intro a ha b hb eq
    exact T.eq_of_mem_of_incident ha hb a.incident_right (Or.inr eq)
  · intro a ha b hb eq
    exact T.eq_of_mem_of_incident ha hb a.incident_left (Or.inl eq)

def lights (w : Sequence n) := ∑ i, light (w i)

private theorem cost_pair (x y : Nucleotide) (h : 0 < weight x y) :
    light x + light y = if weight x y = 2 then 1 else 2 := by
  revert h
  cases x <;> cases y <;> decide

theorem normal_lights {w : Sequence n} {T : SecondaryStructure n} (ht : Normal w T) :
    lights w = T.arcs.card := by
  rw [lights, account T]
  have arc (a) (ha : a ∈ T.arcs) : light (w a.left) + light (w a.right) = 1 := by
    have h := ht.1 a ha
    unfold edge at h
    rw [cost_pair _ _ (by omega), ite_eq_left h]
  rw [Finset.sum_congr rfl arc]
  have hf : ∀ i ∈ Finset.univ.filter (fun i => ¬ T.positionPaired i), light (w i) = 0 :=
    fun i hi => ht.2 i (Finset.mem_filter.mp hi).2
  simp [Finset.sum_eq_zero hf]

theorem light_budget (w : Sequence n) (R : SecondaryStructure n) (hr : legal w R) :
    lights w = R.arcs.card + (R.arcs.filter (fun a => edge w a ≠ 2)).card +
      ∑ i ∈ Finset.univ.filter (fun i => ¬ R.positionPaired i), light (w i) := by
  rw [lights, account R]
  congr 1
  have eqn (a) (ha : a ∈ R.arcs) : light (w a.left) + light (w a.right) =
      1 + (if edge w a ≠ 2 then 1 else 0) := by
    rw [cost_pair _ _ (hr a ha)]
    unfold edge
    split <;> simp_all
  rw [Finset.sum_congr rfl eqn, Finset.sum_add_distrib, ← Finset.sum_filter]
  simp

theorem saturated_iff {w : Sequence n} {T R : SecondaryStructure n}
    (ht : Normal w T) (hr : legal w R) :
    T.arcs.card ≤ R.arcs.card ↔ Normal w R := by
  constructor
  · intro h
    have eqn := light_budget w R hr
    rw [normal_lights ht] at eqn
    have zero : (R.arcs.filter (fun a => edge w a ≠ 2)).card = 0 := by omega
    have free : (∑ i ∈ Finset.univ.filter (fun i => ¬ R.positionPaired i), light (w i)) = 0 := by
      omega
    constructor
    · intro a ha
      by_contra hn
      have hh : a ∈ R.arcs.filter (fun a => edge w a ≠ 2) := Finset.mem_filter.mpr ⟨ha, hn⟩
      rw [Finset.card_eq_zero.mp zero] at hh
      exact Finset.notMem_empty a hh
    · intro i hi
      exact (Finset.sum_eq_zero_iff_of_nonneg (fun _ _ => Nat.zero_le _)).mp free i (by simp [hi])
  · intro h
    exact (normal_lights ht).symm.le.trans (normal_lights h).le

-- The unit-score and weighted design predicates coincide on normal words.
theorem normal_models {w : Sequence n} {T : SecondaryStructure n} (ht : Normal w T) :
    Designs w T ↔ WeightedGap.Designs w T := by
  have sc (S : SecondaryStructure n) (h : Normal w S) : score w S = 2*S.arcs.card := by
    unfold score
    rw [Finset.sum_congr rfl h.1]
    simp [Nat.mul_comm]
  have upper (S : SecondaryStructure n) : score w S ≤ 2*S.arcs.card := by
    calc
      _ ≤ ∑ _a ∈ S.arcs, 2 := Finset.sum_le_sum (fun a _ => by
        unfold edge; cases w a.left <;> cases w a.right <;> decide)
      _ = _ := by simp [Nat.mul_comm]
  constructor
  · rintro ⟨hl,hd⟩
    refine ⟨hl, fun R hr hn => ?_⟩
    have := hd R hr hn
    have := upper R
    rw [sc T ht]
    omega
  · rintro ⟨hl,hd⟩
    refine ⟨hl, fun R hr hn => ?_⟩
    by_contra! h
    have := hd R hr hn
    rw [sc T ht, sc R ((saturated_iff ht hr).mp h)] at this
    omega

private theorem symm_weight (x y : Nucleotide) : weight x y = weight y x := by
  cases x <;> cases y <;> rfl

private theorem heavy_zero (x : Nucleotide) : light (heavy x) = 0 := by cases x <;> rfl

private theorem two_heavy {x y : Nucleotide} (hx : light x = 0) (hy : light y = 0) :
    weight x y = 0 := by revert hx hy; cases x <;> cases y <;> decide

private def flipHeavy : Nucleotide → Nucleotide
  | .A => .C
  | _ => .A

private def Miss (b : Nat) (sk : Nat → Nucleotide) (c : Nucleotide) :=
  ∃ k : Fin b, light (sk k) = 1 ∧ weight c (sk k) = 0

private noncomputable def adjust (b : Nat) (sk : Nat → Nucleotide) (c : Nucleotide) := by
  classical
  exact if Miss b sk (heavy c) then heavy c else flipHeavy (heavy c)

private theorem adjust_heavy (b sk c) : light (adjust b sk c) = 0 := by
  classical
  unfold adjust
  split
  · exact heavy_zero _
  · cases c <;> rfl

private theorem inert {b sk c} (no : ¬ Miss b sk (heavy c)) (k : Fin b) :
    weight (flipHeavy (heavy c)) (sk k) = 0 := by
  have h : ¬ (light (sk k) = 1 ∧ weight (heavy c) (sk k) = 0) := fun h => no ⟨k,h⟩
  revert h
  cases c <;> cases sk k <;> decide

private theorem adjust_miss {b sk} (hl : ∃ k : Fin b, light (sk k) = 1) (c) :
    Miss b sk (adjust b sk c) := by
  classical
  unfold adjust
  split
  · assumption
  · rename_i h
    obtain ⟨k,hk⟩ := hl
    exact ⟨k,hk,inert h k⟩

private theorem adjust_back {b sk} (c) (k : Fin b)
    (h : 0 < weight (adjust b sk c) (sk k)) : 0 < weight c (sk k) := by
  classical
  unfold adjust at h
  split at h
  · revert h
    cases c <;> cases sk k <;> decide
  · rename_i no
    rw [inert no k] at h
    omega

private theorem layout_heavy_back {b d sk dots} (R : SecondaryStructure (length b d))
    (hr : legal (word b d sk (fun g => adjust b sk (dots g))) R) :
    legal (word b d sk dots) R := by
  intro a ha
  have hp := hr a ha
  have vl := (chart_spec a.left).1
  have vr := (chart_spec a.right).1
  unfold edge word at *
  cases hl : chart b d a.left with
  | boundary i =>
    rw [hl] at vl hp
    cases h : chart b d a.right with
    | boundary => simpa only [h, letter] using hp
    | dot g t =>
      rw [h] at hp
      rw [symm_weight] at hp ⊢
      exact adjust_back _ (⟨i,vl⟩ : Fin b) hp
  | dot g t =>
    rw [hl] at hp
    cases h : chart b d a.right with
    | boundary j =>
      rw [h] at vr hp
      exact adjust_back _ (⟨j,vr⟩ : Fin b) hp
    | dot k u =>
      rw [h] at hp
      have hz := two_heavy (adjust_heavy b sk (dots g)) (adjust_heavy b sk (dots k))
      change 0 < weight (adjust b sk (dots g)) (adjust b sk (dots k)) at hp
      omega

private theorem target_wc {b d sk dots} (K : SecondaryStructure b)
    (hn : Normal (word b d sk dots) (transport (boundaries b d) K)) :
    ∀ a ∈ K.arcs, weight (sk a.left) (sk a.right) = 2 := by
  intro a ha
  simpa [edge, word, letter] using hn.1 _ ((target_mem (boundaries b d) K a).mpr ha)

private theorem layout_normal {b sk dots} (d : Nat → Nat) (K : SecondaryStructure b)
    (perfect : ∀ i, K.positionPaired i)
    (wc : ∀ a ∈ K.arcs, weight (sk a.left) (sk a.right) = 2) (heavyDots : ∀ g, light (dots g) = 0) :
    Normal (word b d sk dots) (transport (boundaries b d) K) := by
  constructor
  · intro a ha
    obtain ⟨q,hq,rfl⟩ := Finset.mem_map.mp ha
    simpa [edge, word, letter] using wc q hq
  · intro i hi
    cases h : chart b d i with
    | dot g t => simpa [word, h, letter] using heavyDots g
    | boundary g =>
      have valid := (chart_spec i).1
      rw [h] at valid
      let k : Fin b := ⟨g,valid⟩
      have he : boundaries b d k = i := by
        apply Fin.ext
        change index d (.boundary g) = i.val
        simpa only [h] using (chart_spec i).2
      obtain ⟨a,ha,inc⟩ := perfect k
      exfalso
      apply hi
      refine ⟨_, (target_mem _ K a).mpr ha, ?_⟩
      rw [← he]
      rcases inc with hl | hr
      · exact Or.inl (congrArg (boundaries b d) hl)
      · exact Or.inr (congrArg (boundaries b d) hr)

private theorem labels {b d} (K : SecondaryStructure b) (perfect : ∀ i, K.positionPaired i)
    (ne : K.arcs.Nonempty) (w : Sequence (length b d))
    (hd : Designs w (transport (boundaries b d) K)) :
    ∃ sk dots : Nat → Nucleotide,
      (∀ a ∈ K.arcs, weight (sk a.left) (sk a.right) = 2) ∧
      (∀ g, light (dots g) = 0) ∧ (∀ g, Miss b sk (dots g)) ∧
      Designs (word b d sk dots) (transport (boundaries b d) K) := by
  obtain ⟨des,norm⟩ := normalize_design _ _ hd
  have hom := designer_homogeneous K perfect ne _ ((normal_models norm).mp des)
  obtain ⟨sk,old,eqw⟩ := factor_word _ hom
  rw [eqw] at des norm
  have wc := target_wc K norm
  have hl : ∃ k : Fin b, light (sk k) = 1 := by
    obtain ⟨a,ha⟩ := ne
    have hh := wc a ha
    have h : light (sk a.left) = 1 ∨ light (sk a.right) = 1 := by
      revert hh
      cases sk a.left <;> cases sk a.right <;> decide
    exact h.elim (fun h => ⟨_,h⟩) (fun h => ⟨_,h⟩)
  let dots g := adjust b sk (old g)
  have he (g) : light (dots g) = 0 := adjust_heavy _ _ _
  refine ⟨sk,dots,wc,he,fun _ => adjust_miss hl _, ?_, ?_⟩
  · intro a ha
    rw [(layout_normal d K perfect wc he).1 a ha]
    decide
  · intro R hr
    exact des.2 R (layout_heavy_back R hr)

private def siteGap : Site → Option Nat
  | .dot g _ => some g
  | .boundary _ => none

private def siteSlot : Site → Nat
  | .dot _ t => t
  | .boundary _ => 0

private noncomputable def gapSet (b : Nat) (d : Nat → Nat) (g : Nat) :=
  Finset.univ.filter fun i => siteGap (chart b d i) = some g

private theorem slot_spec {b d g} {i : Fin (length b d)} (hi : i ∈ gapSet b d g) :
    chart b d i = .dot g (siteSlot (chart b d i)) := by
  have hh := (Finset.mem_filter.mp hi).2
  cases h : chart b d i with
  | boundary => simp [h, siteGap] at hh
  | dot k t =>
    have he : k = g := Option.some.inj (by simpa only [h, siteGap] using hh)
    subst k
    rfl

private noncomputable def used {b d} (R : SecondaryStructure (length b d)) (g : Nat) :=
  (touched (gapSet b d g) R).image fun i => siteSlot (chart b d i)

private theorem used_keep {b d} (R : SecondaryStructure (length b d))
    (i : Fin (length b d)) (hi : R.positionPaired i) : Retained (used R) (chart b d i) := by
  cases h : chart b d i with
  | boundary => trivial
  | dot g t =>
    apply Finset.mem_image.mpr
    exact ⟨i, Finset.mem_filter.mpr ⟨Finset.mem_filter.mpr ⟨Finset.mem_univ _, by simp [h,siteGap]⟩,
      hi⟩, by simp [h,siteSlot]⟩

private theorem used_fits {b d sk dots} (R : SecondaryStructure (length b d)) (g : Nat)
    (hr : legal (word b d sk dots) R) (nr : Normal (word b d sk dots) R)
    (he : light (dots g) = 0) (hm : Miss b sk (dots g)) :
    (used R g).card ≤ min (d g) (R.arcs.card - 1) := by
  apply le_min
  · have sub : used R g ⊆ Finset.range (d g) := by
      intro t ht
      obtain ⟨i,hi,rfl⟩ := Finset.mem_image.mp ht
      have hh := slot_spec (Finset.mem_filter.mp hi).1
      have hv := (chart_spec i).1
      exact Finset.mem_range.mpr (show InLayout b d (.dot g (siteSlot (chart b d i))) from
        hh ▸ hv).2
    simpa using Finset.card_le_card sub
  · obtain ⟨k,hl,hzero⟩ := hm
    let j := boundaries b d k
    let w := word b d sk dots
    have hj : w j = sk k := by simp [w, j, word, letter]
    have paired : R.positionPaired j := by
      by_contra hn
      have hz := nr.2 j hn
      change light (w j) = 0 at hz
      rw [hj, hl] at hz
      contradiction
    obtain ⟨a,ha,inc⟩ := paired
    let G := gapSet b d g
    have val (i : Fin (length b d)) (hi : i ∈ G) : w i = dots g := by
      unfold w word
      rw [slot_spec hi]
      rfl
    have avoids (i : Fin (length b d)) (hi : i ∈ G) : ¬ a.Incident i := by
      intro ha'
      have hl' : light (w j) = 1 := hj ▸ hl
      have hi' : light (w i) = 0 := val i hi ▸ he
      have pos := hr a ha
      change 0 < weight (w a.left) (w a.right) at pos
      have z : weight (w i) (w j) = 0 := by rw [val i hi, hj]; exact hzero
      have z' : weight (w j) (w i) = 0 := (symm_weight _ _).trans z
      rcases inc with h | h <;> rcases ha' with h' | h' <;>
        rw [h] at hl' z z' <;> rw [h'] at hi' z z' <;> omega
    let P := R.arcs.erase a
    have sub : P ⊆ R.arcs := Finset.erase_subset _ _
    let Q : SecondaryStructure _ := ⟨P, fun {_} hx {_} hy => R.isPartialMatching (sub hx) (sub hy),
      fun {_} hx {_} hy => R.isNoncrossing (sub hx) (sub hy)⟩
    have shr : touched G R ⊆ touched G Q := by
      intro i hi
      obtain ⟨hg,e,hen,hinc⟩ := Finset.mem_filter.mp hi
      have neq : e ≠ a := fun eq => avoids i hg (eq ▸ hinc)
      exact Finset.mem_filter.mpr ⟨hg,e,Finset.mem_erase.mpr ⟨neq,hen⟩,hinc⟩
    calc
      (used R g).card ≤ (touched G R).card := Finset.card_image_le
      _ ≤ (touched G Q).card := Finset.card_le_card shr
      _ ≤ Q.arcs.card := touched_card G w Q (fun e h => hr e (sub h)) _ val
      _ = _ := Finset.card_erase_of_mem ha

private theorem score_normal {w : Sequence n} {R : SecondaryStructure n} (nr : Normal w R) :
    score w R = 2 * R.arcs.card := by
  unfold score
  rw [Finset.sum_congr rfl nr.1]
  simp [Nat.mul_comm]

private theorem expanded_card {b d} (K : SecondaryStructure b) :
    (transport (boundaries b d) K).arcs.card = K.arcs.card := Finset.card_map _

private theorem extend_labels {b d sk dots} (K : SecondaryStructure b)
    (perfect : ∀ i, K.positionPaired i)
    (wc : ∀ a ∈ K.arcs, weight (sk a.left) (sk a.right) = 2) (he : ∀ g, light (dots g) = 0)
    (hm : ∀ g, Miss b sk (dots g))
    (hd : Designs (word b (clipped d (K.arcs.card - 1)) sk dots)
      (transport (boundaries b (clipped d (K.arcs.card - 1))) K)) :
    Designs (word b d sk dots) (transport (boundaries b d) K) := by
  classical
  let c := clipped d (K.arcs.card - 1)
  let T := transport (boundaries b d) K
  let T' := transport (boundaries b c) K
  let w := word b d sk dots
  let v := word b c sk dots
  have nt : Normal w T := layout_normal d K perfect wc he
  have nt' : Normal v T' := layout_normal c K perfect wc he
  have ltg : legal w T := fun a ha => by rw [nt.1 a ha]; decide
  refine ⟨ltg, ?_⟩
  intro R hr hne
  by_contra! hsize
  have nr := (saturated_iff nt hr).mp hsize
  have eqsize : R.arcs.card = K.arcs.card :=
    (normal_lights nr).symm.trans ((normal_lights nt).trans (expanded_card K))
  have eqs : score w R = score w T := by rw [score_normal nr,score_normal nt,eqsize,expanded_card]
  have outside := outside_of_rival w T R ltg hne eqs.symm.le
  let U := Finset.univ.filter fun i => R.positionPaired i
  let src := U.orderEmbOfFin rfl
  have fits (g : Nat) : (used R g).card ≤ c g := by
    simpa only [eqsize] using used_fits R g hr nr (he g) (hm g)
  obtain ⟨dst,hp⟩ := place_retained U (chart b d) (chart b c) b d c (used R)
    (fun i _ => (chart_spec i).1) (fun i hi => used_keep R i (Finset.mem_filter.mp hi).2)
    fits (fun _ hx => chart_covers hx) (fun i j => (chart_order i j).mpr)
    (fun i j => (chart_order i j).mp)
  have agree (i : Fin U.card) : v (dst i) = w (src i) := by
    unfold v w word
    rw [hp]
    cases chart b d (src i) <;> rfl
  have support : Supported src R := by
    intro a ha
    have range_eq : Set.range src = (U : Set _) := U.range_orderEmbOfFin rfl
    constructor
    · change a.left ∈ Set.range src
      rw [range_eq]
      exact Finset.mem_filter.mpr ⟨Finset.mem_univ _,a,ha,a.incident_left⟩
    · change a.right ∈ Set.range src
      rw [range_eq]
      exact Finset.mem_filter.mpr ⟨Finset.mem_univ _,a,ha,a.incident_right⟩
  obtain ⟨Q,hq,scoreQ,e,hen,hout⟩ := transfer_rival src dst R T T' w v agree
    (chart_target src dst _ _ _ (skeletonEdge K) _ _ (layout_target K) (layout_target K) hp)
    support hr outside
  have hlt := ((normal_models nt').mp hd).2 Q hq (fun eq => hout (eq ▸ hen))
  rw [scoreQ,score_normal nr,score_normal nt',eqsize,expanded_card] at hlt
  exact (lt_irrefl _) hlt

private theorem restrict_design {n m} (f : Fin n ↪o Fin m) (T : SecondaryStructure n)
    (w : Sequence m) (h : Designs w (transport f T)) : Designs (fun i => w (f i)) T := by
  have tr (S : SecondaryStructure n) := (transport_word f S _ w (fun _ => rfl)).1
  refine ⟨(tr T).mp h.1, ?_⟩
  intro R hr hn
  have ne : transport f R ≠ transport f T := by
    intro eq
    apply hn
    apply SecondaryStructure.ext
    ext a
    rw [← target_mem f R a, eq, target_mem]
  simpa [transport] using h.2 _ ((tr R).mpr hr) ne

theorem unweighted_gap_kernel {b} (K : SecondaryStructure b) (perfect : ∀ j, K.positionPaired j)
    (d : Nat → Nat) :
    (∃ w, Designs w (transport (boundaries b d) K)) ↔
    ∃ v, Designs v (transport (boundaries b (clipped d (K.arcs.card - 1))) K) := by
  let c := clipped d (K.arcs.card - 1)
  have sub (g : Nat) (_ : g ≤ b) : c g ≤ d g := min_le_left _ _
  constructor
  · rintro ⟨w, hw⟩
    rw [← inclusion_target sub K] at hw
    exact ⟨_, restrict_design _ _ w hw⟩
  · rintro ⟨v,hv⟩
    by_cases ne : K.arcs.Nonempty
    · obtain ⟨sk,dots,wc,he,hm,hd⟩ := labels K perfect ne v hv
      exact ⟨_,extend_labels K perfect wc he hm hd⟩
    · let T := transport (boundaries b d) K
      have empty : T.arcs = ∅ := by simp [T,transport,Finset.not_nonempty_iff_eq_empty.mp ne]
      have nh : Normal (fun _ => .A) T := by
        refine ⟨?_,fun _ _ => rfl⟩
        intro a ha
        rw [empty] at ha
        exact False.elim (Finset.notMem_empty a ha)
      exact ⟨_, (normal_models nh).mpr (all_A_empty T empty)⟩

theorem unweighted_to_weighted (T : SecondaryStructure n) (h : ∃ w, Designs w T) :
    ∃ v, WeightedGap.Designs v T := by
  obtain ⟨w,hw⟩ := h
  obtain ⟨hd,hn⟩ := normalize_design T w hw
  exact ⟨normalize T w,(normal_models hn).mp hd⟩

-- With one target arc there is an explicit designer on the original positions.
theorem one_pair_designable (T : SecondaryStructure n) (one : T.arcs.card = 1) :
    ∃ w, Designs w T := by
  obtain ⟨a,hs⟩ := Finset.card_eq_one.mp one
  let w (i : Fin n) : Nucleotide := if i = a.left then .A else if i = a.right then .U else .C
  have only (e : Arc n) (pos : 0 < edge w e) : e = a := by
    unfold edge w at pos
    have ord := e.ordered
    have ord' := a.ordered
    repeat' split at pos
    all_goals first | (apply Arc.ext <;> assumption) | (simp [weight] at pos)
    all_goals omega
  refine ⟨w, ?_, ?_⟩
  · intro e he
    rw [hs, Finset.mem_singleton] at he
    subst e
    simp [edge,w,weight]
  · intro R hr hne
    apply Finset.card_lt_card
    apply Finset.ssubset_iff_subset_ne.mpr
    refine ⟨?_, fun he => hne (SecondaryStructure.ext he)⟩
    intro e he
    rw [hs, Finset.mem_singleton]
    exact only e (hr e he)

theorem clipped_size {b} (K : SecondaryStructure b) (d : Nat → Nat) :
    length b (clipped d (K.arcs.card - 1)) ≤ b + (b+1) * (K.arcs.card - 1) := by
  let s := K.arcs.card - 1
  have bound (g : Nat) : start (clipped d s) g ≤ g + g*s := by
    induction g with
    | zero => simp [start]
    | succ g ih =>
      rw [start, Nat.succ_mul]
      have hcap : clipped d s g ≤ s := min_le_right _ _
      omega
  change start (clipped d s) b + clipped d s b ≤ b + (b+1)*s
  have hcap : clipped d s b ≤ s := min_le_right _ _
  rw [Nat.succ_mul]
  have := bound b
  omega

#print axioms unweighted_to_weighted
#print axioms one_pair_designable
#print axioms clipped_size
#print axioms unweighted_gap_kernel
-- Changing both endpoints of GU by the free-site rule destroys a legal target edge.
example : weight .G .U = 1 ∧ weight (heavy .G) (heavy .U) = 0 ∧
    weight (pairedLabel .G .U) (pairedLabel .U .G) = 2 := by decide

private def single (a : Arc n) : SecondaryStructure n where
  arcs := {a}
  isPartialMatching := by
    intro x hx y hy _
    exact (Finset.mem_singleton.mp hx).trans (Finset.mem_singleton.mp hy).symm
  isNoncrossing := by
    intro x hx y hy
    rw [Finset.mem_singleton.mp hx, Finset.mem_singleton.mp hy]
    exact Arc.not_crosses_self _

-- Cap zero at p=1 is existential. Extending AU by a leading A creates a tie.
example : ¬ Designs (fun i : Fin 3 => if i = 2 then .U else .A)
    (single ⟨1,2,by decide⟩) := by
  intro hd
  let r : Arc 3 := ⟨0,2,by decide⟩
  have hr : legal (fun i : Fin 3 => if i = 2 then .U else .A) (single r) := by
    intro a ha
    obtain rfl := Finset.mem_singleton.mp ha
    decide
  have ne : single r ≠ single (⟨1,2,by decide⟩ : Arc 3) := by
    intro eq
    have h := congrArg SecondaryStructure.arcs eq
    change ({r} : Finset (Arc 3)) = {⟨1,2,by decide⟩} at h
    have hh := Finset.singleton_inj.mp h
    exact (by decide : (0 : Fin 3) ≠ 1) (congrArg Arc.left hh)
  have := hd.2 (single r) hr ne
  simp [single] at this

#print axioms normalize_design
#print axioms light_budget
#print axioms saturated_iff
#print axioms normal_models
end SixPair
