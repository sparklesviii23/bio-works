import BalancedDesign.ReferenceOptimizer
import BalancedDesign.WeightedDecision
import BalancedDesign.FaceDots
import RNA.IntervalTree
namespace RNA.Balanced.FaceSearch
open DotKernel
variable {n : Nat} {T : SecondaryStructure n}

/-- Smallest enclosing target arc, or the exterior, determines every side test. -/
theorem equal_parent_same_face {u v : UnpairedPosition T}
    (eq : parent T (.inr u) = parent T (.inr v)) :
    IsolatedPairs.SameDotFace T u.val v.val := by
  intro e he
  let q : PairedNode T := ⟨e,he⟩
  change PairedNode.StrictlyContains T q (.inr u) ↔ PairedNode.StrictlyContains T q (.inr v)
  cases hu : parent T (.inr u) with
  | none =>
    have hv := eq.symm.trans hu
    exact iff_of_false ((parent_eq_root_iff T _).mp hu q) ((parent_eq_root_iff T _).mp hv q)
  | some a =>
    have hv := eq.symm.trans hu
    have U := parent_pair_smallest T hu
    have V := parent_pair_smallest T hv
    constructor
    · intro h
      rcases U.2 q h with rfl | encloses
      · exact V.1
      · have ends := V.1
        simp only [PairedNode.StrictlyContains] at ends encloses ⊢
        omega
    · intro h
      rcases V.2 q h with rfl | encloses
      · exact U.1
      · have ends := U.1
        simp only [PairedNode.StrictlyContains] at ends encloses ⊢
        omega

abbrev Slot (T : SecondaryStructure n) := PairedNode T ⊕ PairedOrRootNode T

private def incidentPair (T : SecondaryStructure n) (i : Fin n) (h : T.positionPaired i) :
    {a : PairedNode T // a.val.Incident i} :=
  let arcs := Finset.univ.filter fun a : PairedNode T => a.val.Incident i
  have ne : arcs.Nonempty := by
    obtain ⟨a,ha,hit⟩ := h
    exact ⟨⟨a,ha⟩, Finset.mem_filter.mpr ⟨Finset.mem_univ _,hit⟩⟩
  ⟨arcs.min' ne, (Finset.mem_filter.mp (arcs.min'_mem ne)).2⟩

/-- A position reads its arc-opening slot or its face slot. Only closing endpoints flip. -/
def address (T : SecondaryStructure n) (i : Fin n) : Slot T × Bool :=
  if h : T.positionPaired i then
    let a := (incidentPair T i h).val
    (.inl a, decide (i = a.val.right))
  else (.inr (parent T (.inr ⟨i,h⟩)), false)

def slots (T : SecondaryStructure n) : List (Slot T) :=
  ((List.finRange n).map fun i => (address T i).1).dedup

def expand (T : SecondaryStructure n) (labels : Slot T → Nucleotide) : Sequence n := fun i =>
  let (s, flip) := address T i
  if flip then (labels s).comp else labels s

/-- Arbitrary values at unused face slots have no effect on expansion. -/
theorem design_expands {w : Sequence n} (design : UniqueDesigns w T) (positive : 0 < pairCount T) :
    ∃ labels : Slot T → Nucleotide, expand T labels = w := by
  classical
  let F (f : PairedOrRootNode T) : Nucleotide :=
    if h : ∃ u : UnpairedPosition T, parent T (.inr u) = f then w h.choose.val else .A
  let L : Slot T → Nucleotide := Sum.elim (fun a => w a.val.left) F
  refine ⟨L,?_⟩
  funext i
  by_cases h : T.positionPaired i
  · let a := incidentPair T i h
    have hit := a.property
    change i = a.val.val.left ∨ i = a.val.val.right at hit
    change (if (address T i).2 then (L (address T i).1).comp else L (address T i).1) = w i
    simp only [address, dite_eq_left h, decide_eq_true_eq, L, Sum.elim_inl]
    change (if i = a.val.val.right then (w a.val.val.left).comp else w a.val.val.left) = w i
    split
    · rename_i hi
      exact (design.1 a.val.val a.val.property).symm.trans (congrArg w hi.symm)
    · rcases hit with hi | hi
      · exact congrArg w hi.symm
      · contradiction
  · let u : UnpairedPosition T := ⟨i,h⟩
    have existsDot : ∃ v : UnpairedPosition T, parent T (.inr v) = parent T (.inr u) := ⟨u,rfl⟩
    simp only [expand,address,dite_eq_right h,Bool.false_eq_true,ite_false,L,Sum.elim_inr]
    change F (parent T (.inr u)) = w u.val
    rw [show F (parent T (.inr u)) = w existsDot.choose.val by simp only [F,dite_eq_left existsDot]]
    exact IsolatedPairs.same_face_dots_equal design (Finset.card_pos.mp positive)
      existsDot.choose.property u.property (equal_parent_same_face existsDot.choose_spec)

def tables {α : Type} [DecidableEq α] : List α → List (α → Nucleotide)
  | [] => [fun _ => .A]
  | s :: ss => [Nucleotide.A,.C,.G,.U].flatMap fun x =>
      (tables ss).map fun f k => if k = s then x else f k

private theorem covers {α : Type} [DecidableEq α] (ss : List α) (f : α → Nucleotide) :
    ∃ t ∈ tables ss, ∀ k ∈ ss, t k = f k := by
  induction ss with
  | nil => exact ⟨_,List.mem_cons_self,by simp⟩
  | cons s ss ih =>
    obtain ⟨t,mem,agrees⟩ := ih
    refine ⟨_,List.mem_flatMap.mpr ⟨f s,by cases f s <;> simp,
      List.mem_map.mpr ⟨t,mem,rfl⟩⟩,?_⟩
    intro k hk
    by_cases eq : k = s
    · simp [eq]
    · simp [eq,agrees k ((List.mem_cons.mp hk).resolve_left eq)]

theorem tables_length {α : Type} [DecidableEq α] (ss : List α) :
    (tables ss).length = 4^ss.length := by
  induction ss with
  | nil => rfl
  | cons s ss ih => simp [tables, ih, pow_succ]; omega

theorem slot_bound (T : SecondaryStructure n) : (slots T).length ≤ 2*pairCount T+1 := by
  have nd : (slots T).Nodup := List.nodup_dedup _
  have h := nd.length_le_card
  simpa [Slot,PairedOrRootNode,PairedNode,Fintype.card_sum,Fintype.card_option,
    pairCount,two_mul,Nat.add_assoc] using h

/-- Store the address tape once and materialize each candidate for repeated
GC, interval and run queries. Lookup is extensionally the original function. -/
def tabulate {α : Type} (f : Fin n → α) : Fin n → α :=
  let v := Vector.ofFn f
  fun i => v[i.val]

@[simp] theorem tabulate_eq {α : Type} (f : Fin n → α) : tabulate f = f := by
  funext i
  simp [tabulate]

private def readLabel (t : Slot T → Nucleotide) (pos : Slot T × Bool) :=
  if pos.2 then (t pos.1).comp else t pos.1

/-- At p=0 mixed complementary-free dot words need their own branch. -/
def words (T : SecondaryStructure n) : List (Sequence n) :=
  if pairCount T = 0 then allWords n else
    let pos := tabulate (address T)
    (tables (slots T)).map fun t => tabulate fun i => readLabel t (pos i)

theorem words_eq (T : SecondaryStructure n) :
    words T = if pairCount T = 0 then allWords n else (tables (slots T)).map (expand T) := by
  simp only [words,tabulate_eq]
  rfl

theorem words_length_bound (T : SecondaryStructure n) (positive : 0 < pairCount T) :
    (words T).length ≤ 4^(2*pairCount T+1) := by
  simp only [words_eq, Nat.ne_of_gt positive, ite_false, List.length_map, tables_length]
  exact Nat.pow_le_pow_right (by decide) (slot_bound T)

private theorem mem_all (w : Sequence n) : w ∈ allWords n := by
  induction n with
  | zero => simp [allWords,Subsingleton.elim w Fin.elim0]
  | succ n ih =>
    exact List.mem_flatMap.mpr ⟨w 0,by cases w 0 <;> simp,
      List.mem_map.mpr ⟨Fin.tail w,ih _,Fin.cons_self_tail w⟩⟩

theorem words_complete {w : Sequence n} (design : UniqueDesigns w T) : w ∈ words T := by
  rw [words_eq]
  split
  · exact mem_all w
  · rename_i nz
    obtain ⟨f,rfl⟩ := design_expands design (Nat.pos_of_ne_zero nz)
    obtain ⟨t,mem,agrees⟩ := covers (slots T) f
    refine List.mem_map.mpr ⟨t,mem,?_⟩
    funext i
    have hi : (address T i).1 ∈ slots T := by simp [slots]
    exact congrArg (fun x : Nucleotide => if (address T i).2 then x.comp else x) (agrees _ hi)

def accepts (T : SecondaryStructure n) (w : Sequence n) : Bool :=
  if pairCount T = 0 then Weighted.acceptsDP w T else
    let cs := cappedTape w T
    match decode cs with
    | none => false
    | some S => Weighted.acceptsDP (word cs) S

theorem accepts_iff (w : Sequence n) (T : SecondaryStructure n) :
    accepts T w = true ↔ UniqueDesigns w T := by
  unfold accepts
  split
  · exact Weighted.acceptsDP_iff w T
  · rename_i nz
    obtain ⟨S,hs,_,eq⟩ := cappedTape_correct w T (Nat.pos_of_ne_zero nz)
    simpa only [hs] using (Weighted.acceptsDP_iff _ S).trans eq.symm

def candidates (T : SecondaryStructure n) (allowed : Nat → Bool) :=
  (words T).filter fun w => allowed (gcCount w) && accepts T w

theorem candidate_iff {allowed : Nat → Bool} (w : Sequence n) :
    w ∈ candidates T allowed ↔ allowed (gcCount w) = true ∧ UniqueDesigns w T := by
  simp only [candidates,List.mem_filter,Bool.and_eq_true,accepts_iff]
  exact ⟨fun h => h.2, fun h => ⟨words_complete h.2,h⟩⟩

private def scored (w : Sequence n) := (longestRun w, w)

/-- Compare stored integers. This also prevents a function-valued minimum from
recomputing earlier comparisons on every subsequent nucleotide lookup. -/
def selectWord (xs : List (Sequence n)) : Option (Sequence n) :=
  ((xs.map scored).minOn? Prod.fst).map Prod.snd

private theorem scored_fold (xs : List (Sequence n)) (w : Sequence n) :
    (xs.map scored).foldl (minOn Prod.fst) (scored w) =
      scored (xs.foldl (minOn longestRun) w) := by
  induction xs generalizing w with
  | nil => rfl
  | cons v xs ih =>
    simp only [List.map_cons,List.foldl_cons]
    have step : minOn Prod.fst (scored w) (scored v) = scored (minOn longestRun w v) := by
      unfold minOn scored
      split <;> rfl
    rw [step,ih]

theorem selectWord_eq (xs : List (Sequence n)) :
    selectWord xs = xs.minOn? longestRun := by
  cases xs with
  | nil => rfl
  | cons w ws =>
    change some (((ws.map scored).foldl (minOn Prod.fst) (scored w)).2) =
      some (ws.foldl (minOn longestRun) w)
    rw [scored_fold]
    rfl

def optimum (T : SecondaryStructure n) (allowed : Nat → Bool) :=
  selectWord (candidates T allowed)

theorem optimum_none_iff (T : SecondaryStructure n) (allowed : Nat → Bool) :
    optimum T allowed = none ↔ bestDesign T allowed = none := by
  rw [bestDesign_none_iff]
  simp only [← candidate_iff]
  unfold optimum
  rw [selectWord_eq]
  cases h : candidates T allowed with
  | nil => simp
  | cons x xs => simp [List.minOn?_cons_eq_some_minOn]

theorem optimum_spec {allowed : Nat → Bool} {w : Sequence n}
    (picked : optimum T allowed = some w) :
    (allowed (gcCount w) = true ∧ UniqueDesigns w T) ∧
    ∀ v : Sequence n, allowed (gcCount v) = true → UniqueDesigns v T → longestRun w ≤ longestRun v := by
  let xs := candidates T allowed
  rw [optimum,selectWord_eq] at picked
  change xs.minOn? longestRun = some w at picked
  have eq := List.minOn_eq_of_minOn?_eq_some picked
  refine ⟨(candidate_iff w).mp ?_,?_⟩
  · rw [← eq]; exact List.minOn_mem
  · intro v gc u
    rw [← eq]
    exact List.apply_minOn_le_of_mem ((candidate_iff v).mpr ⟨gc,u⟩)

theorem optimum_value (T : SecondaryStructure n) (allowed : Nat → Bool) :
    (optimum T allowed).map longestRun = (bestDesign T allowed).map longestRun := by
  cases a : optimum T allowed with
  | none => rw [(optimum_none_iff T allowed).mp a]
  | some w =>
    cases b : bestDesign T allowed with
    | none => have := (optimum_none_iff T allowed).mpr b; simp_all
    | some v =>
      have A := optimum_spec a
      have B := bestDesign_optimal b
      exact congrArg some (Nat.le_antisymm (A.2 v B.1.1 B.1.2) (B.2 w A.1.1 A.1.2))

#print axioms design_expands
#print axioms tables_length
#print axioms slot_bound
#print axioms optimum_spec
#print axioms optimum_value
end RNA.Balanced.FaceSearch
