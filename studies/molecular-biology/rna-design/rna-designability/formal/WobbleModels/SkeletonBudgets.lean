import WobbleModels.UnweightedKernel
import WobbleModels.BudgetSearch
import Mathlib.Order.Preorder.Finite
namespace SkeletonBudget
open RNA WeightedGap

abbrev Budget (b s : Nat) := Fin (b+1) → Fin (s+1)

def counts {b s} (v : Budget b s) (g : Nat) : Nat :=
  if h : g < b+1 then (v ⟨g,h⟩).val else 0

def mass {b s} (v : Budget b s) := ∑ g ∈ Finset.range (b+1), counts v g

def below {b s} (v : Budget b s) (d : Nat → Nat) : Prop :=
  ∀ g : Fin (b+1), (v g).val ≤ d g

-- A computable inverse to the gap-offset formula on actual finite positions.
def decode (d : Nat → Nat) : (b : Nat) → Nat → Site
  | 0, i => .dot 0 i
  | b+1, i => if i < length b d then decode d b i else
      if i = length b d then .boundary b else .dot (b+1) (i - start d (b+1))

private theorem decode_spec (d : Nat → Nat) (b i : Nat) (hi : i < length b d) :
    InLayout b d (decode d b i) ∧ index d (decode d b i) = i := by
  induction b with
  | zero => simpa [decode, InLayout, index, length, start] using hi
  | succ b ih =>
    rw [decode]
    split
    · rename_i h
      obtain ⟨hv,he⟩ := ih h
      refine ⟨?_,he⟩
      cases hz : decode d b i <;> rw [hz] at hv <;> simp only [InLayout] at * <;> omega
    · split
      · rename_i h
        exact ⟨Nat.lt_succ_self _,h.symm⟩
      · simp [InLayout, index, length, start] at *
        omega

theorem decode_chart {b d} (i : Fin (length b d)) : decode d b i = chart b d i :=
  index_inj (decode_spec d b i i.isLt).1 (chart_spec i).1
    ((decode_spec d b i i.isLt).2.trans (chart_spec i).2.symm)

abbrev Label (b : Nat) := (Fin b → Nucleotide) × (Fin (b+1) → Nucleotide)

def extend {k} (f : Fin k → Nucleotide) (g : Nat) : Nucleotide :=
  if h : g < k then f ⟨g,h⟩ else .A

def seq {b} (l : Label b) (d : Nat → Nat) (i : Fin (length b d)) :=
  letter (extend l.1) (extend l.2) (decode d b i)

theorem seq_eq {b} (l : Label b) (d : Nat → Nat) :
    seq l d = word b d (extend l.1) (extend l.2) := by
  funext i
  simp [seq,word,decode_chart]

private theorem at_boundary {b} (l : Label b) (d : Nat → Nat) (i : Fin b) :
    seq l d (boundaries b d i) = l.1 i := by simp [seq_eq,word,letter,extend]

abbrev target {b} (K : SecondaryStructure b) (d : Nat → Nat) := transport (boundaries b d) K

def Bad {b} (K : SecondaryStructure b) (l : Label b) (d : Nat → Nat) : Prop :=
  ∃ R : SecondaryStructure (length b d), legal (seq l d) R ∧
    score l.1 K ≤ score (seq l d) R ∧ ∃ a ∈ R.arcs, a ∉ (target K d).arcs

instance {b} (K : SecondaryStructure b) (l : Label b) (d : Nat → Nat) : Decidable (Bad K l d) := by
  let w := seq l d
  let test := ∃ u ∈ BudgetSearch.folds w, score l.1 K ≤ ∑ a ∈ u, edge w a ∧
    ∃ a ∈ u, a ∉ (target K d).arcs
  apply decidable_of_iff test
  constructor
  · rintro ⟨u,hu,hs,ho⟩
    obtain ⟨R,rfl,hr⟩ := (BudgetSearch.mem_folds w u).mp hu
    exact ⟨R,hr,hs,ho⟩
  · rintro ⟨R,hr,hs,ho⟩
    exact ⟨R.arcs,(BudgetSearch.mem_folds w R.arcs).mpr ⟨R,rfl,hr⟩,hs,ho⟩

private theorem target_scores {b} (K : SecondaryStructure b) (l : Label b) (d : Nat → Nat) :
    (legal (seq l d) (target K d) ↔ legal l.1 K) ∧ score (seq l d) (target K d) = score l.1 K :=
  transport_word _ _ _ _ (at_boundary l d)

theorem good_iff {b} (K : SecondaryStructure b) (l : Label b) (d : Nat → Nat) (ok : legal l.1 K) :
    Designs (seq l d) (target K d) ↔ ¬ Bad K l d := by
  have ht := target_scores K l d
  constructor
  · intro hd ⟨R,hr,hs,a,ha,ho⟩
    have low := hd.2 R hr (fun e => ho (e ▸ ha))
    rw [ht.2] at low
    omega
  · intro hb
    refine ⟨ht.1.mpr ok, ?_⟩
    intro R hr hne
    by_contra! h
    exact hb ⟨R,hr,ht.2 ▸ h,outside_of_rival _ _ _ (ht.1.mpr ok) hne h⟩

private theorem bad_mono {b} (K : SecondaryStructure b) (l : Label b) {d e : Nat → Nat}
    (le : ∀ g ≤ b, d g ≤ e g) (ok : legal l.1 K) : Bad K l d → Bad K l e := by
  contrapose!
  rw [← good_iff K l e ok, ← good_iff K l d ok]
  intro hd
  have hh := layout_deletion le K _ hd
  have heq : (fun i => seq l e (inclusion d e le i)) = seq l d := by
    funext i
    simp [seq_eq,word]
  rwa [heq] at hh

-- The value b+1 marks a skeleton boundary, outside the set of gap indices.
private def key (b : Nat) : Site → Nat
  | .dot g _ => g
  | .boundary _ => b+1

private def slot : Site → Nat
  | .dot _ t => t
  | .boundary _ => 0

private def pairedSites {n} (R : SecondaryStructure n) := Finset.univ.filter R.positionPaired

private def fiber {b d} (R : SecondaryStructure (length b d)) (g : Nat) :=
  (pairedSites R).filter fun i : Fin (length b d) => key b (decode d b i) = g

private def used {b d} (R : SecondaryStructure (length b d)) (g : Nat) : Finset Nat :=
  if g ≤ b then (fiber R g).image (fun i : Fin (length b d) => slot (decode d b i)) else ∅

private theorem paired_bound {n} (R : SecondaryStructure n) :
    (pairedSites R).card ≤ 2*R.arcs.card := by
  have sub : pairedSites R ⊆ R.arcs.image Arc.left ∪ R.arcs.image Arc.right := by
    intro i hi
    obtain ⟨a,ha,hl | hr⟩ := (Finset.mem_filter.mp hi).2
    · exact Finset.mem_union_left _ (Finset.mem_image.mpr ⟨a,ha,hl.symm⟩)
    · exact Finset.mem_union_right _ (Finset.mem_image.mpr ⟨a,ha,hr.symm⟩)
  calc
    _ ≤ _ := Finset.card_le_card sub
    _ ≤ _ := Finset.card_union_le _ _
    _ ≤ R.arcs.card + R.arcs.card := Nat.add_le_add Finset.card_image_le Finset.card_image_le
    _ = _ := by omega

private theorem total_used {b d} (R : SecondaryStructure (length b d)) :
    ∑ g ∈ Finset.range (b+1), (used R g).card ≤ 2*R.arcs.card := by
  calc
    _ ≤ ∑ g ∈ Finset.range (b+1), (fiber R g).card := by
      apply Finset.sum_le_sum
      intro g hg
      rw [used, ite_eq_left (Nat.le_of_lt_succ (Finset.mem_range.mp hg))]
      exact Finset.card_image_le
    _ ≤ (pairedSites R).card := by
      unfold fiber
      rw [Finset.sum_card_fiberwise_eq_card_filter]
      exact Finset.card_filter_le _ _
    _ ≤ _ := paired_bound R

private theorem used_keep {b d} (R : SecondaryStructure (length b d))
    (i : Fin (length b d)) (hi : R.positionPaired i) : Retained (used R) (chart b d i) := by
  have hv := (chart_spec i).1
  cases h : chart b d i with
  | boundary => trivial
  | dot g t =>
    rw [h] at hv
    change t ∈ used R g
    simp only [used, ite_eq_left hv.1]
    refine Finset.mem_image.mpr ⟨i,Finset.mem_filter.mpr
      ⟨Finset.mem_filter.mpr ⟨Finset.mem_univ _,hi⟩,
      ?_⟩,?_⟩ <;> simp [decode_chart,h,key,slot]

private theorem local_used {b d} (R : SecondaryStructure (length b d)) (l : Label b)
    (hr : legal (seq l d) R) (g : Nat) : (used R g).card ≤ min (d g) R.arcs.card := by
  by_cases hg : g ≤ b
  · rw [used, ite_eq_left hg]
    have site (i : Fin (length b d)) (h : key b (decode d b i) = g) :
        decode d b i = .dot g (slot (decode d b i)) := by
      cases eqn : decode d b i with
      | boundary => simp [eqn,key] at h; omega
      | dot k t => simp only [eqn,key] at h; subst k; rfl
    apply le_min
    · have sub : (fiber R g).image (fun i : Fin (length b d) => slot (decode d b i)) ⊆
          Finset.range (d g) := by
        intro t ht
        obtain ⟨i,hi,rfl⟩ := Finset.mem_image.mp ht
        have h := site i (Finset.mem_filter.mp hi).2
        have hv := (decode_spec d b i i.isLt).1
        exact Finset.mem_range.mpr (show InLayout b d (.dot g (slot (decode d b i))) from h ▸ hv).2
      simpa using Finset.card_le_card sub
    · let G := Finset.univ.filter fun i : Fin (length b d) => key b (decode d b i) = g
      have sub : fiber R g ⊆ touched G R := by
        intro i hi
        obtain ⟨h₁,h₂⟩ := Finset.mem_filter.mp hi
        exact Finset.mem_filter.mpr ⟨Finset.mem_filter.mpr ⟨Finset.mem_univ _,h₂⟩,
          (Finset.mem_filter.mp h₁).2⟩
      apply Finset.card_image_le.trans ((Finset.card_le_card sub).trans ?_)
      apply touched_card G (seq l d) R hr (extend l.2 g)
      intro i hi
      unfold seq
      rw [site i (Finset.mem_filter.mp hi).2]
      rfl
  · simp [used,hg]

theorem bad_small {b} (K : SecondaryStructure b) (l : Label b) (d : Nat → Nat)
    (pos : 0 < score l.1 K) (hbad : Bad K l d) :
    ∃ v : Budget b (score l.1 K), below v d ∧ mass v ≤ 2 * score l.1 K ∧ Bad K l (counts v) := by
  classical
  let s := score l.1 K
  let T := target K d
  let w := seq l d
  have ts : score w T = s := (target_scores K l d).2
  obtain ⟨R,hr,high,a,ha,out⟩ := hbad
  obtain ⟨Q,_,hqa,_,hq,hs,size⟩ :=
    short_rival w T R hr (ts.symm ▸ pos) (ts.symm ▸ high) a ha out
  have size' : Q.arcs.card ≤ s := size.trans ts.le
  let v : Budget b s := fun g => ⟨(used Q g).card, Nat.lt_succ_of_le
    (((local_used Q l hq g).trans (min_le_right _ _)).trans size')⟩
  have count (g : Nat) : counts v g = (used Q g).card := by
    by_cases h : g < b+1
    · simp [counts,h,v]
    · have h' : ¬ g ≤ b := by omega
      simp [counts,h,used,h']
  refine ⟨v, fun g => (local_used Q l hq g).trans (min_le_left _ _), ?_, ?_⟩
  · simpa only [mass,count] using (total_used Q).trans (Nat.mul_le_mul_left 2 size')
  let U := pairedSites Q
  let src := U.orderEmbOfFin rfl
  obtain ⟨dst,hp⟩ := place_retained U (chart b d) (chart b (counts v)) b d (counts v) (used Q)
    (fun i _ => (chart_spec i).1) (fun i hi => used_keep Q i (Finset.mem_filter.mp hi).2)
    (fun g => (count g).ge) (fun _ hx => chart_covers hx) (fun i j => (chart_order i j).mpr)
    (fun i j => (chart_order i j).mp)
  have agree (i : Fin U.card) : seq l (counts v) (dst i) = w (src i) := by
    simp only [w,seq_eq,word,hp]
    cases chart b d (src i) <;> rfl
  have support : Supported src Q := by
    intro e he
    have ran : Set.range src = (U : Set _) := U.range_orderEmbOfFin rfl
    constructor
    · change e.left ∈ Set.range src
      rw [ran]
      exact Finset.mem_filter.mpr ⟨Finset.mem_univ _,e,he,e.incident_left⟩
    · change e.right ∈ Set.range src
      rw [ran]
      exact Finset.mem_filter.mpr ⟨Finset.mem_univ _,e,he,e.incident_right⟩
  obtain ⟨Q',hl,eqs,ho⟩ := transfer_rival src dst Q T (target K (counts v)) w _ agree
    (chart_target src dst _ _ _ (skeletonEdge K) _ _ (layout_target K) (layout_target K) hp)
    support hq ⟨a,hqa,out⟩
  exact ⟨Q',hl,ts.ge.trans (hs.trans eqs.ge),ho⟩

def accepted {b} (K : SecondaryStructure b) (l : Label b) : Finset (Budget b (score l.1 K)) :=
  (BudgetSearch.vectors (score l.1 K) (b+1) (2 * score l.1 K)).filter fun v => Bad K l (counts v)

private theorem mem_accepted {b} (K : SecondaryStructure b) (l : Label b)
    (v : Budget b (score l.1 K)) :
    v ∈ accepted K l ↔ mass v ≤ 2 * score l.1 K ∧ Bad K l (counts v) := by
  rw [accepted,Finset.mem_filter,BudgetSearch.mem_vectors]
  have eqn : (∑ i, (v i).val) = mass v := by
    unfold mass
    rw [← Fin.sum_univ_eq_sum_range]
    exact Finset.sum_congr rfl fun i _ => by simp [counts,i.isLt]
  rw [eqn]

private instance {b s} (u v : Budget b s) : Decidable (u ≤ v) :=
  inferInstanceAs (Decidable (∀ i, u i ≤ v i))

def minima {b s} (A : Finset (Budget b s)) :=
  A.filter fun v => ∀ u ∈ A, u ≤ v → v ≤ u

theorem incomparable {b s} {A : Finset (Budget b s)} {u v} (hu : u ∈ minima A)
    (hv : v ∈ minima A) (le : u ≤ v) : u = v :=
  le_antisymm le ((Finset.mem_filter.mp hv).2 u (Finset.mem_filter.mp hu).1 le)

theorem minimal_below {b s} (A : Finset (Budget b s)) {v} (h : v ∈ A) :
    ∃ u ∈ minima A, u ≤ v := by
  obtain ⟨u,hu,hm⟩ := exists_minimal_le_of_wellFoundedLT (fun u => u ∈ A) v h
  exact ⟨u,Finset.mem_filter.mpr ⟨hm.1,fun j hj => hm.2 hj⟩,hu⟩

theorem fixed_profile {b} (K : SecondaryStructure b) (l : Label b) (d : Nat → Nat)
    (ok : legal l.1 K) (pos : 0 < score l.1 K) :
    Bad K l d ↔ ∃ v ∈ minima (accepted K l), below v d := by
  constructor
  · intro hb
    obtain ⟨v,hv,m,bad⟩ := bad_small K l d pos hb
    have ha : v ∈ accepted K l := (mem_accepted K l v).mpr ⟨m,bad⟩
    obtain ⟨u,hu,le⟩ := minimal_below _ ha
    exact ⟨u,hu,fun i => (Fin.le_def.mp (le i)).trans (hv i)⟩
  · rintro ⟨v,hv,le⟩
    apply bad_mono K l (d := counts v) _ ok ((mem_accepted K l v).mp (Finset.mem_filter.mp hv).1).2
    intro g hg
    simpa [counts,Nat.lt_succ_of_le hg] using le ⟨g,Nat.lt_succ_of_le hg⟩

-- Minimality is global: even an arbitrary smaller layout cannot contain a rival.
theorem minimal_global {b} (K : SecondaryStructure b) (l : Label b)
    (ok : legal l.1 K) (pos : 0 < score l.1 K) (v : Budget b (score l.1 K))
    (hv : v ∈ minima (accepted K l))
    (d : Nat → Nat) (le : ∀ i : Fin (b+1), d i ≤ (v i).val) (bad : Bad K l d) :
    ∀ i : Fin (b+1), d i = (v i).val := by
  obtain ⟨u,hu,low⟩ := (fixed_profile K l d ok pos).mp bad
  have eqn : u = v := incomparable hu hv
    (fun i => (low i).trans (le i))
  subst u
  exact fun i => Nat.le_antisymm (le i) (low i)

inductive Model where
  | weighted
  | unit
  deriving DecidableEq

def Designed {n} : Model → Sequence n → SecondaryStructure n → Prop
  | .weighted => Designs
  | .unit => SixPair.Designs

def Allowed {b} (K : SecondaryStructure b) (l : Label b) : Model → Prop
  | .weighted => legal l.1 K
  | .unit => (∀ a ∈ K.arcs, edge l.1 a = 2) ∧ (∀ g, SixPair.light (l.2 g) = 0)

instance {b} (K : SecondaryStructure b) (l : Label b) (m : Model) : Decidable (Allowed K l m) := by
  cases m <;> unfold Allowed <;> try unfold legal
  all_goals infer_instance

private theorem allowed_legal {b K l m} (h : Allowed (b := b) K l m) : legal l.1 K := by
  cases m with
  | weighted => exact h
  | unit => exact fun a ha => by rw [h.1 a ha]; decide

private theorem dot_free {b d g t} (K : SecondaryStructure b) {i : Fin (length b d)}
    (hi : chart b d i = .dot g t) : ¬ (target K d).positionPaired i := by
  rintro ⟨a,ha,inc⟩
  obtain ⟨e,_,rfl⟩ := Finset.mem_map.mp ha
  rcases inc with rfl | rfl <;> simp at hi

private theorem normal_layout {b} (K : SecondaryStructure b) (perf : ∀ i, K.positionPaired i)
    (l : Label b) (d : Nat → Nat) (ok : Allowed K l .unit) :
    SixPair.Normal (seq l d) (target K d) := by
  constructor
  · intro a ha
    obtain ⟨e,he,rfl⟩ := Finset.mem_map.mp ha
    simpa only [edge,mapped_left,mapped_right,at_boundary] using ok.1 e he
  · intro i hi
    have hv := (chart_spec i).1
    cases h : chart b d i with
    | dot g t =>
      rw [h] at hv
      have hg := Nat.lt_succ_of_le hv.1
      simpa [seq_eq,word,h,letter,extend,hg] using ok.2 ⟨g,hg⟩
    | boundary g =>
      rw [h] at hv
      let k : Fin b := ⟨g,hv⟩
      have he : boundaries b d k = i := by
        apply Fin.ext
        change index d (.boundary g) = i.val
        simpa only [h] using (chart_spec i).2
      obtain ⟨a,ha,inc⟩ := perf k
      exfalso
      apply hi
      refine ⟨_,(target_mem _ K a).mpr ha,?_⟩
      rw [← he]
      rcases inc with hl | hr
      · exact Or.inl (congrArg (boundaries b d) hl)
      · exact Or.inr (congrArg (boundaries b d) hr)

private theorem restrict_word {b} (d : Nat → Nat) (sk dots : Nat → Nucleotide) :
    seq (⟨fun i => sk i,fun g => dots g⟩ : Label b) d = word b d sk dots := by
  funext i
  have hv := (chart_spec i).1
  cases h : chart b d i with
  | boundary g =>
    rw [h] at hv
    simp [seq_eq,word,h,letter,extend,show g < b from hv]
  | dot g t =>
    rw [h] at hv
    simp [seq_eq,word,h,letter,extend,Nat.lt_succ_of_le hv.1]

private theorem label_equiv {b} (K : SecondaryStructure b) (perf : ∀ i, K.positionPaired i)
    (ne : K.arcs.Nonempty) (d : Nat → Nat) (m : Model) :
    (∃ w, Designed m w (target K d)) ↔ ∃ l : Label b, Allowed K l m ∧
      Designs (seq l d) (target K d) := by
  constructor
  · rintro ⟨w,hw⟩
    cases m with
    | weighted =>
      obtain ⟨sk,dots,eqw⟩ := factor_word w (designer_homogeneous K perf ne w hw)
      let l : Label b := ⟨fun i => sk i, fun g => dots g⟩
      have he : seq l d = w := (restrict_word d sk dots).trans eqw.symm
      have hd : Designs (seq l d) (target K d) := he ▸ hw
      exact ⟨l,(target_scores K l d).1.mp hd.1,hd⟩
    | unit =>
      obtain ⟨hd,hn⟩ := SixPair.normalize_design _ _ hw
      have wd := (SixPair.normal_models hn).mp hd
      obtain ⟨sk,dots,eqw⟩ := factor_word _ (designer_homogeneous K perf ne _ wd)
      rw [eqw] at hn wd
      let l : Label b := ⟨fun i => sk i, fun g => SixPair.heavy (dots g)⟩
      have he : seq l d = word b d sk dots := by
        rw [show seq l d = word b d sk (fun g => SixPair.heavy (dots g)) from
          restrict_word (b := b) d sk (fun g => SixPair.heavy (dots g))]
        funext i
        cases h : chart b d i with
        | boundary => simp [word,h,letter]
        | dot g t =>
          have hh := hn.2 i (dot_free K h)
          simp only [word,h,letter] at hh ⊢
          revert hh
          cases dots g <;> decide
      have norm : SixPair.Normal (seq l d) (target K d) := he ▸ hn
      refine ⟨l,⟨?_,?_⟩,he ▸ wd⟩
      · intro a ha
        simpa only [edge,mapped_left,mapped_right,at_boundary] using
          norm.1 _ ((target_mem _ K a).mpr ha)
      · intro g
        change SixPair.light (SixPair.heavy (dots g)) = 0
        cases dots g <;> rfl
  · rintro ⟨l,ok,hd⟩
    refine ⟨seq l d,?_⟩
    cases m with
    | weighted => exact hd
    | unit => exact (SixPair.normal_models (normal_layout K perf l d ok)).mpr hd

private instance {b s} (v : Budget b s) (d : Nat → Nat) : Decidable (below v d) := by
  unfold below
  infer_instance

/-- Precompute one finite antichain per whole labeling, then query by dominance. -/
def wins {b} (K : SecondaryStructure b) (l : Label b) (d : Nat → Nat) : Bool :=
  decide (¬ ∃ v ∈ minima (accepted K l), below v d)

def decideDesign {b} (m : Model) (K : SecondaryStructure b) (d : Nat → Nat) : Bool :=
  if K.arcs = ∅ then true else decide (∃ l : Label b, Allowed K l m ∧ wins K l d = true)

theorem decideDesign_correct {b} (m : Model) (K : SecondaryStructure b)
    (perf : ∀ i, K.positionPaired i) (d : Nat → Nat) :
    decideDesign m K d = true ↔ ∃ w, Designed m w (target K d) := by
  by_cases ne : K.arcs.Nonempty
  · rw [label_equiv K perf ne d m]
    simp only [decideDesign,ite_eq_right ne.ne_empty,decide_eq_true_eq]
    apply exists_congr
    intro l
    apply and_congr_right
    intro ok
    have hl := allowed_legal ok
    obtain ⟨a,ha⟩ := ne
    have pos : 0 < score l.1 K :=
      (hl a ha).trans_le (Finset.single_le_sum (fun _ _ => Nat.zero_le _) ha)
    rw [good_iff K l d hl,fixed_profile K l d hl pos]
    simp [wins]
  · have empty := Finset.not_nonempty_iff_eq_empty.mp ne
    have emp : (target K d).arcs = ∅ := by simp [target,transport,empty]
    have hh := all_A_empty (target K d) emp
    have nh : SixPair.Normal (fun _ => .A) (target K d) := by
      refine ⟨?_,fun _ _ => rfl⟩
      intro a ha
      rw [emp] at ha
      exact False.elim (Finset.notMem_empty _ ha)
    have yes : decideDesign m K d = true := by simp [decideDesign,empty]
    refine iff_of_true yes ⟨fun _ => .A,?_⟩
    cases m with
    | weighted => exact hh
    | unit => exact (SixPair.normal_models nh).mpr hh

abbrev Row (b : Nat) := Label b × (Σ s : Nat, Finset (Budget b s))

private def row {b} (K : SecondaryStructure b) (l : Label b) : Row b :=
  (l, ⟨score l.1 K, minima (accepted K l)⟩)

/-- Materialize whole-label rows once. An empty antichain accepts all input budgets. -/
def compile {b} (m : Model) (K : SecondaryStructure b) : Finset (Row b) :=
  if K.arcs = ∅ then {((fun _ => .A, fun _ => .A), ⟨0, ∅⟩)}
  else (Finset.univ.filter (fun l : Label b => Allowed K l m)).image (row K)

def query {b} (table : Finset (Row b)) (d : Nat → Nat) : Bool :=
  decide (∃ r ∈ table, ¬ ∃ v ∈ r.2.2, below v d)

theorem query_correct {b} (m : Model) (K : SecondaryStructure b)
    (perf : ∀ i, K.positionPaired i) (d : Nat → Nat) :
    query (compile m K) d = true ↔ ∃ w, Designed m w (target K d) := by
  rw [← decideDesign_correct m K perf d]
  by_cases h : K.arcs = ∅
  · simp [query,compile,decideDesign,h]
  · unfold compile
    rw [ite_eq_right h]
    simp only [query,decideDesign,ite_eq_right h,decide_eq_true_eq]
    constructor
    · rintro ⟨r,hr,hw⟩
      obtain ⟨l,hl,rfl⟩ := Finset.mem_image.mp hr
      exact ⟨l,(Finset.mem_filter.mp hl).2,decide_eq_true hw⟩
    · rintro ⟨l,hl,hw⟩
      exact ⟨row K l,Finset.mem_image.mpr ⟨l,Finset.mem_filter.mpr ⟨Finset.mem_univ _,hl⟩,rfl⟩,
        of_decide_eq_true hw⟩

/-- Clipping is valid for the existential query, including unit-score cap zero at one pair. -/
def cap {b} (m : Model) (K : SecondaryStructure b) : Nat :=
  match m with
  | .weighted => 2 * K.arcs.card
  | .unit => K.arcs.card - 1

theorem clipped_query_correct {b} (m : Model) (K : SecondaryStructure b)
    (perf : ∀ i, K.positionPaired i) (d : Nat → Nat) :
    query (compile m K) (clipped d (cap m K)) = true ↔ ∃ w, Designed m w (target K d) := by
  rw [query_correct m K perf]
  cases m with
  | weighted => exact (weighted_gap_kernel K perf d).symm
  | unit => exact (SixPair.unweighted_gap_kernel K perf d).symm

-- Runtime controls on a single GU arc with A at every dot. A single dot in
-- any gap introduces AU; no smaller budget can contain an outside edge.
private def one : SecondaryStructure 2 where
  arcs := {⟨0,1,by decide⟩}
  isPartialMatching := by
    intro x hx y hy _
    exact (Finset.mem_singleton.mp hx).trans (Finset.mem_singleton.mp hy).symm
  isNoncrossing := by
    intro x hx y hy
    rw [Finset.mem_singleton.mp hx,Finset.mem_singleton.mp hy]
    exact Arc.not_crosses_self _

private def gu : Label 2 := (fun i => if i = 0 then .G else .U, fun _ => .A)
private def guCheck : Bool :=
  (minima (accepted one gu)).card == 3 && wins one gu (fun _ => 0) &&
    !(wins one gu (fun g => if g = 2 then 7 else 0))

set_option linter.hashCommand false in
#guard guCheck

-- On AAU a rival ties the target. Requiring strict improvement misses it.
private def au : Label 2 := (fun i => if i = 0 then .A else .U, fun _ => .A)
private def leading (g : Nat) : Nat := if g = 0 then 1 else 0
set_option linter.hashCommand false in
#guard decide (Bad one au leading)
set_option linter.hashCommand false in
#guard decide (¬ ∃ u ∈ BudgetSearch.folds (seq au leading),
  score au.1 one < ∑ a ∈ u, edge (seq au leading) a)

-- Mixing rows would incorrectly accept (1,1) by choosing a new label for
-- each coordinate obstruction. No single row avoids both dominated budgets.
private def unitCost (k : Fin 2) : Budget 1 1 := fun i => if i = k then 1 else 0
private def twoRows : Finset (Row 1) :=
  {((fun _ => .A,fun _ => .C),⟨1,{unitCost 0}⟩),
   ((fun _ => .G,fun _ => .U),⟨1,{unitCost 1}⟩)}
set_option linter.hashCommand false in
#guard !query twoRows (fun _ => 1)
set_option linter.hashCommand false in
#guard query twoRows (fun g => if g = 0 then 1 else 0)
set_option linter.hashCommand false in
#guard query twoRows (fun g => if g = 1 then 1 else 0)

-- Exercise full materialization once per model, then query the same cached table.
private def winningRows (table : Finset (Row 2)) (d : Nat → Nat) : Nat :=
  (table.filter (fun r => ¬ ∃ v ∈ r.2.2, below v d)).card

private def oneStats (m : Model) : Nat × Bool × Bool × Nat × Nat :=
  let table := compile m one
  (table.card, query table (fun _ => 0), query table (fun _ => 20),
    winningRows table (fun g => if g = 0 then 1 else if g = 2 then 2 else 0),
    winningRows table (fun g => if g = 0 then 2 else 1))

set_option linter.hashCommand false in
#guard oneStats .weighted == (384,true,true,32,8)
set_option linter.hashCommand false in
#guard oneStats .unit == (32,true,true,8,4)
set_option linter.hashCommand false in
#guard query (compile .weighted (SecondaryStructure.empty 0)) (fun _ => 50)

#print axioms BudgetSearch.mem_vectors
#print axioms BudgetSearch.mem_folds
#print axioms minimal_global
#print axioms clipped_query_correct
#print axioms query_correct
#print axioms bad_small
#print axioms incomparable
#print axioms fixed_profile
#print axioms decideDesign_correct
end SkeletonBudget
