import BalancedDesign.Boundary
namespace RNA.Balanced.FaceSearch
open DotKernel
variable {n : Nat} {T : SecondaryStructure n}

/-- Arc slots in opening order; face slots are the distinct occupied dot parents. -/
def arcs (T : SecondaryStructure n) : List (PairedNode T) := Finset.univ.sort
def faces (T : SecondaryStructure n) : List (PairedOrRootNode T) :=
  ((slots T).filterMap fun s => match s with
    | .inl _ => none
    | .inr f => some f)

private theorem address_left (a : PairedNode T) : address T a.val.left = (.inl a,false) := by
  have paired : T.positionPaired a.val.left := ⟨_,a.property,a.val.incident_left⟩
  have same (b : {q : PairedNode T // q.val.Incident a.val.left}) : b.val = a :=
    Subtype.ext (T.eq_of_mem_of_incident b.val.property a.property b.property a.val.incident_left)
  simp [address,paired,same,a.val.left_ne_right]

private theorem address_dot (u : UnpairedPosition T) :
    address T u.val = (.inr (parent T (.inr u)),false) := by simp [address,u.property]

private theorem mem_faces (f : PairedOrRootNode T) :
    f ∈ faces T ↔ ∃ u : UnpairedPosition T, parent T (.inr u) = f := by
  constructor
  · intro h
    obtain ⟨s,hs,eq⟩ := List.mem_filterMap.mp h
    cases s with
    | inl a => contradiction
    | inr face =>
      change some face = some f at eq
      obtain rfl := Option.some.inj eq
      simp only [slots,List.mem_dedup,List.mem_map] at hs
      obtain ⟨i,_,hit⟩ := hs
      by_cases paired : T.positionPaired i
      · simp [address,paired] at hit
      · exact ⟨⟨i,paired⟩,by simpa [address,paired] using hit⟩
  · rintro ⟨u,rfl⟩
    apply List.mem_filterMap.mpr
    refine ⟨.inr (parent T (.inr u)),?_,rfl⟩
    apply List.mem_dedup.mpr
    exact List.mem_map.mpr ⟨u.val,List.mem_finRange _,congrArg Prod.fst (address_dot u)⟩

private theorem has_boundary (positive : 0 < pairCount T) (f : PairedOrRootNode T) :
    ∃ a : PairedNode T, Bounds f a := by
  cases f with
  | some a => exact ⟨a,Or.inl rfl⟩
  | none =>
    obtain ⟨b,hb⟩ := Finset.card_pos.mp positive
    let all : Finset (PairedNode T) := Finset.univ
    have ne : all.Nonempty := ⟨⟨b,hb⟩,Finset.mem_univ _⟩
    let a := all.min' ne
    refine ⟨a,Or.inr ((parent_eq_root_iff T _).mpr ?_)⟩
    intro q hq
    have le : a.val.left ≤ q.val.left := all.min'_le q (Finset.mem_univ _)
    exact (not_lt_of_ge le) hq.1

def palette (T : SecondaryStructure n) (openBase : PairedNode T → Nucleotide)
    (f : PairedOrRootNode T) : List Nucleotide :=
  let incident := (arcs T).filter fun a => decide (Bounds f a)
  if incident.all (fun a => isGC (openBase a)) then [.A,.U]
  else if incident.all (fun a => !(isGC (openBase a))) then [.C,.G] else []

private theorem palette_complete {w : Sequence n} (hu : UniqueDesigns w T) (pos : 0 < pairCount T)
    (u : UnpairedPosition T) :
    w u.val ∈ palette T (fun a => w a.val.left) (parent T (.inr u)) := by
  let f := parent T (.inr u)
  let inc := (arcs T).filter fun a => decide (Bounds f a)
  have bound (a : PairedNode T) : a ∈ inc ↔ Bounds f a := by simp [inc,arcs]
  have h (a : PairedNode T) (ha : a ∈ inc) := boundary_opposite hu u a ((bound a).mp ha)
  obtain ⟨b,hb⟩ := has_boundary pos f
  change _ ∈ (if inc.all (fun a => isGC (w a.val.left)) then _ else
    if inc.all (fun a => !isGC (w a.val.left)) then _ else _)
  cases eq : isGC (w u.val) with
  | false =>
    have yes : inc.all (fun a => isGC (w a.val.left)) = true := by
      apply List.all_eq_true.mpr
      intro a ha
      have := h a ha
      cases e : isGC (w a.val.left) <;> simp_all
    rw [ite_eq_left yes]
    cases e : w u.val <;> simp_all [isGC]
  | true =>
    have no : inc.all (fun a => isGC (w a.val.left)) ≠ true := by
      intro all
      exact h b ((bound b).mpr hb) (eq.trans ((List.all_eq_true.mp all b ((bound b).mpr hb)).symm))
    have yes : inc.all (fun a => !isGC (w a.val.left)) = true := by
      apply List.all_eq_true.mpr
      intro a ha
      have := h a ha
      cases e : isGC (w a.val.left) <;> simp_all
    rw [ite_eq_right no,ite_eq_left yes]
    cases e : w u.val <;> simp_all [isGC]

def enumerate {α : Type} [DecidableEq α] (choices : α → List Nucleotide) :
    List α → List (α → Nucleotide)
  | [] => [fun _ => .A]
  | k :: ks => (choices k).flatMap fun x => (enumerate choices ks).map fun f i =>
      if i = k then x else f i

private theorem enumerate_covers {α : Type} [DecidableEq α] (c : α → List Nucleotide)
    (ks : List α) (f : α → Nucleotide) (valid : ∀ i ∈ ks, f i ∈ c i) :
    ∃ g ∈ enumerate c ks, ∀ i ∈ ks, g i = f i := by
  induction ks with
  | nil => exact ⟨_,List.mem_cons_self,by simp⟩
  | cons k ks ih =>
    obtain ⟨g,hg,ok⟩ := ih (fun i hi => valid i (List.mem_cons_of_mem k hi))
    refine ⟨_,List.mem_flatMap.mpr ⟨f k,valid _ List.mem_cons_self,List.mem_map.mpr ⟨g,hg,rfl⟩⟩,?_⟩
    intro i hi
    by_cases eq : i = k
    · simp [eq]
    · simp [eq,ok i ((List.mem_cons.mp hi).resolve_left eq)]

def alphabet (_ : PairedNode T) : List Nucleotide := [.A,.C,.G,.U]

/-- The outer side of a face reads its closing letter. Its other incident
arcs read their opening letters. This test includes faces without dots. -/
def distinctOpenings (T : SecondaryStructure n) (A : PairedNode T → Nucleotide) : Bool :=
  let letter (f : PairedOrRootNode T) (a : PairedNode T) :=
    if f = some a then (A a).comp else A a
  decide (∀ (f : PairedOrRootNode T) (a b : PairedNode T),
    Bounds f a → Bounds f b → a ≠ b → letter f a ≠ letter f b)

theorem distinctOpenings_of_design {w : Sequence n} (hu : UniqueDesigns w T) :
    distinctOpenings T (fun a => w a.val.left) = true := by
  simp only [distinctOpenings,decide_eq_true_eq]
  intro f a b ha hb ne
  have oriented (q : PairedNode T) :
      (if f = some q then (w q.val.left).comp else w q.val.left) = w (outward f q) := by
    unfold outward
    split <;> first | exact (hu.1 q.val q.property).symm | rfl
  rw [oriented,oriented]
  exact boundary_distinct hu ha hb ne

def faceWords (T : SecondaryStructure n) : List (Sequence n) :=
  if pairCount T = 0 then words T else
    ((enumerate alphabet (arcs T)).filter (distinctOpenings T)).flatMap fun a =>
      (enumerate (palette T a) (faces T)).map fun d => tabulate (expand T (Sum.elim a d))

private theorem flat_bound {α β : Type} (xs : List α) (f : α → List β) (K : Nat)
    (bound : ∀ x, (f x).length ≤ K) : (xs.flatMap f).length ≤ xs.length * K := by
  induction xs with
  | nil => simp
  | cons a xs ih =>
    simp only [List.flatMap_cons,List.length_append,List.length_cons,Nat.succ_mul]
    have := bound a
    omega

private theorem enumerate_bound {α : Type} [DecidableEq α] (c : α → List Nucleotide)
    (ks : List α) (K : Nat) (bound : ∀ k, (c k).length ≤ K) :
    (enumerate c ks).length ≤ K^ks.length := by
  induction ks with
  | nil => simp [enumerate]
  | cons k ks ih =>
    simp only [enumerate,List.length_cons,pow_succ']
    apply (flat_bound (c k) _ _ (fun x => (List.length_map ..).le.trans ih)).trans
    exact Nat.mul_le_mul_right _ (bound k)

theorem faceWords_bound (positive : 0 < pairCount T) :
    (faceWords T).length ≤ 4^(pairCount T) * 2^(faces T).length := by
  simp only [faceWords, Nat.ne_of_gt positive, ite_false]
  apply (flat_bound _ _ (2^(faces T).length) (fun A => ?_)).trans
  · apply Nat.mul_le_mul_right
    apply List.length_filter_le .. |>.trans
    have le := enumerate_bound (@alphabet _ T) (arcs T) 4 (fun _ => le_rfl)
    simpa [arcs,PairedNode,pairCount] using le
  · simp only [List.length_map]
    apply enumerate_bound
    intro f
    dsimp only [palette]
    split <;> first | exact le_rfl | split <;> decide

theorem faceWords_complete {w : Sequence n} (hu : UniqueDesigns w T) : w ∈ faceWords T := by
  unfold faceWords
  split
  · exact words_complete hu
  · rename_i nz
    have pos := Nat.pos_of_ne_zero nz
    obtain ⟨L,hL⟩ := design_expands hu pos
    let A (a : PairedNode T) := w a.val.left
    obtain ⟨a,ha,agreeA⟩ := enumerate_covers alphabet (arcs T) A (by
      intro k _
      unfold A alphabet
      cases w k.val.left <;> simp)
    have ea : a = A := funext fun k => agreeA k (by simp [arcs])
    subst a
    have endpoints (k : PairedNode T) : L (.inl k) = A k := by
      have eq := congrFun hL k.val.left
      simpa [expand,address_left,A] using eq
    have dots (u : UnpairedPosition T) : L (.inr (parent T (.inr u))) = w u.val := by
      have eq := congrFun hL u.val
      simpa [expand,address_dot] using eq
    obtain ⟨d,hd,agreeD⟩ := enumerate_covers (palette T A) (faces T) (fun f => L (.inr f)) (by
      intro f hf
      obtain ⟨u,rfl⟩ := (mem_faces f).mp hf
      rw [dots]
      exact palette_complete hu pos u)
    apply List.mem_flatMap.mpr
    refine ⟨A,List.mem_filter.mpr ⟨ha,distinctOpenings_of_design hu⟩,List.mem_map.mpr ⟨d,hd,?_⟩⟩
    rw [tabulate_eq,← hL]
    funext i
    have hs : (address T i).1 ∈ slots T := by simp [slots]
    have same : (Sum.elim A d) (address T i).1 = L (address T i).1 := by
      cases h : (address T i).1 with
      | inl k => exact (endpoints k).symm
      | inr f => exact agreeD _ (List.mem_filterMap.mpr ⟨.inr f,h ▸ hs,rfl⟩)
    exact congrArg (fun x : Nucleotide => if (address T i).2 then x.comp else x) same

def faceList (T : SecondaryStructure n) (allowed : Nat → Bool) :=
  ((faceWords T).filter (normal T)).filter fun w => allowed (gcCount w) && accepts T w

private theorem mem_faceList {allowed : Nat → Bool} (w : Sequence n) :
    w ∈ faceList T allowed ↔ normal T w = true ∧ allowed (gcCount w) = true ∧ UniqueDesigns w T := by
  simp only [faceList,List.mem_filter,Bool.and_eq_true,accepts_iff]
  exact ⟨fun h => ⟨h.1.2,h.2⟩,fun h => ⟨⟨faceWords_complete h.2.2,h.1⟩,h.2⟩⟩

def faceOptimum (T : SecondaryStructure n) (allowed : Nat → Bool) :=
  selectWord (faceList T allowed)

theorem faceOptimum_spec {allowed : Nat → Bool} {w : Sequence n}
    (picked : faceOptimum T allowed = some w) :
    (normal T w = true ∧ allowed (gcCount w) = true ∧ UniqueDesigns w T) ∧
    ∀ v : Sequence n, allowed (gcCount v) = true → UniqueDesigns v T → longestRun w ≤ longestRun v := by
  rw [faceOptimum,selectWord_eq] at picked
  have eq := List.minOn_eq_of_minOn?_eq_some picked
  refine ⟨(mem_faceList w).mp ?_,?_⟩
  · rw [← eq]; exact List.minOn_mem
  · intro v gc u
    obtain ⟨a,b,h⟩ := normal_representative T v
    have mem := (mem_faceList (flip a b ∘ v)).mpr
      ⟨h,(flip_gc a b v).symm ▸ gc,(flip_design a b v T).mpr u⟩
    rw [← eq,← flip_run a b v]
    exact List.apply_minOn_le_of_mem mem

theorem faceOptimum_none_iff (T : SecondaryStructure n) (allowed : Nat → Bool) :
    faceOptimum T allowed = none ↔ DotKernel.bestDesign T allowed = none := by
  rw [DotKernel.bestDesign_none_iff]
  have no : faceOptimum T allowed = none ↔ ¬ ∃ v, v ∈ faceList T allowed := by
    unfold faceOptimum
    rw [selectWord_eq]
    cases faceList T allowed <;> simp [List.minOn?_cons_eq_some_minOn]
  rw [no]
  apply not_congr
  constructor
  · rintro ⟨w,hm⟩
    exact ⟨w,((mem_faceList w).mp hm).2⟩
  · rintro ⟨v,gc,u⟩
    obtain ⟨a,b,h⟩ := normal_representative T v
    exact ⟨_,(mem_faceList _).mpr ⟨h,(flip_gc a b v).symm ▸ gc,(flip_design a b v T).mpr u⟩⟩

theorem faceOptimum_value (T : SecondaryStructure n) (allowed : Nat → Bool) :
    (faceOptimum T allowed).map longestRun = (bestDesign T allowed).map longestRun := by
  cases a : faceOptimum T allowed with
  | none => rw [(faceOptimum_none_iff T allowed).mp a]
  | some w =>
    cases b : bestDesign T allowed with
    | none => have := (faceOptimum_none_iff T allowed).mpr b; simp_all
    | some v =>
      have A := faceOptimum_spec a
      have B := bestDesign_optimal b
      exact congrArg some (Nat.le_antisymm (A.2 v B.1.1 B.1.2) (B.2 w A.1.2.1 A.1.2.2))

#print axioms faceWords_bound
#print axioms faceWords_complete
#print axioms faceOptimum_spec
#print axioms faceOptimum_none_iff
#print axioms faceOptimum_value
end RNA.Balanced.FaceSearch
