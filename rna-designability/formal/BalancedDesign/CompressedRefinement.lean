import BalancedDesign.BoundarySearch
namespace RNA.Balanced.DotKernel

private def AgreeOnDots (a b : Cell) : Prop :=
  a.label = none → b.label = none → a.base = b.base

private def capBudget (p : Nat) (bs : List Chunk) : Nat :=
  (bs.map fun b => match b with | .endpoint .. => 1 | .dots .. => p).sum

private def endpoints (cs : List Cell) : Nat := cs.countP (fun c => c.label.isSome)

private def startsWithDot : List Cell → Nat
  | ⟨_,none⟩ :: _ => 1
  | _ => 0

private theorem pack_starts_dot (x : Nucleotide) (cs : List Cell) :
    ∃ d bs, pack (⟨x, none⟩ :: cs) = .dots x d :: bs := by
  rw [pack.eq_3]
  cases h : pack cs with
  | nil => exact ⟨1, [], rfl⟩
  | cons b bs =>
    cases b with
    | endpoint y k => exact ⟨1, _, rfl⟩
    | dots y d =>
      cases x <;> cases y <;> first | exact ⟨d+1, bs, rfl⟩ | exact ⟨1, _, rfl⟩

private theorem pack_budget (p : Nat) (cs : List Cell) (h : cs.IsChain AgreeOnDots) :
    capBudget p (pack cs) ≤ (p+1) * endpoints cs + p * startsWithDot cs := by
  induction cs with
  | nil => simp [pack, capBudget, endpoints, startsWithDot]
  | cons a cs ih =>
    obtain ⟨x, tag⟩ := a
    obtain ⟨adj, chain⟩ := List.isChain_cons.mp h
    specialize ih chain
    cases tag with
    | some k =>
      simp only [pack.eq_2, capBudget, List.map_cons, List.sum_cons, endpoints,
        List.countP_cons, Option.isSome_some, ite_true, startsWithDot, Nat.mul_zero,
        Nat.add_zero, Nat.mul_add, Nat.mul_one]
      change 1 + capBudget p (pack cs) ≤ (p+1) * endpoints cs + (p+1)
      have hb : p * startsWithDot cs ≤ p := by
        cases cs with
        | nil => simp [startsWithDot]
        | cons a rest => obtain ⟨x, t⟩ := a; cases t <;> simp [startsWithDot]
      omega
    | none =>
      cases cs with
      | nil =>
        rw [show pack [⟨x, none⟩] = [.dots x 1] from rfl]
        simp [capBudget, endpoints, startsWithDot]
      | cons b rest =>
        obtain ⟨y, tag⟩ := b
        cases tag with
        | some k =>
          have eq : pack (⟨x,none⟩ :: ⟨y,some k⟩ :: rest) =
              .dots x 1 :: pack (⟨y,some k⟩ :: rest) := by
            rw [pack.eq_3, pack.eq_2]
            rfl
          simpa [eq, capBudget, endpoints, startsWithDot, Nat.add_comm] using Nat.add_le_add_right ih p
        | none =>
          have same : x = y := adj _ rfl rfl rfl
          subst y
          obtain ⟨d, bs, he⟩ := pack_starts_dot x rest
          have eq : pack (⟨x,none⟩ :: ⟨x,none⟩ :: rest) = .dots x (d+1) :: bs := by
            rw [pack.eq_3, he]
            cases x <;> rfl
          simpa [eq, he, capBudget, endpoints, startsWithDot] using ih

private theorem tape_cap_le (p : Nat) (bs : List Chunk) :
    (tape (bs.map (Chunk.cap p))).length ≤ capBudget p bs := by
  induction bs with
  | nil => simp [tape, capBudget]
  | cons b bs ih =>
    cases b with
    | endpoint x k => simpa [tape, Chunk.cap, Chunk.cells, capBudget, Nat.add_comm] using
        Nat.add_le_add_left ih 1
    | dots x d => simpa [tape, Chunk.cap, Chunk.cells, capBudget] using
        Nat.add_le_add (Nat.min_le_right d p) ih

private theorem count_endpoints {n : Nat} (w : Sequence n) (T : SecondaryStructure n) :
    endpoints (annotate w T) ≤ 2 * pairCount T := by
  have eq : endpoints (annotate w T) = (Finset.univ.filter T.positionPaired).card := by
    simp only [endpoints, annotate, List.ofFn_eq_map, List.countP_map]
    rw [List.countP_eq_length_filter]
    rw [← List.toFinset_card_of_nodup ((List.nodup_finRange n).filter _),
      List.toFinset_filter, List.toFinset_finRange]
    congr 1
    ext i
    by_cases h : T.positionPaired i <;> simp [targetLabel, h]
  let L := T.arcs.image Arc.left
  let R := T.arcs.image Arc.right
  have h : Finset.univ.filter T.positionPaired = L ∪ R := by
    ext i
    simp only [Finset.mem_filter, Finset.mem_univ, true_and, Finset.mem_union, L, R, Finset.mem_image]
    constructor
    · rintro ⟨a, ha, rfl | rfl⟩
      · exact Or.inl ⟨a, ha, rfl⟩
      · exact Or.inr ⟨a, ha, rfl⟩
    · rintro (⟨a, ha, rfl⟩ | ⟨a, ha, rfl⟩)
      · exact ⟨a, ha, a.incident_left⟩
      · exact ⟨a, ha, a.incident_right⟩
  rw [eq, h, two_mul]
  exact (Finset.card_union_le L R).trans (Nat.add_le_add Finset.card_image_le Finset.card_image_le)

/-- The capped length bound uses only homogeneity across adjacent dots. -/
theorem cappedTape_length_le {n : Nat} (w : Sequence n) (T : SecondaryStructure n)
    (uniform : (annotate w T).IsChain AgreeOnDots) :
    (cappedTape w T).length ≤ 2 * pairCount T + pairCount T * (2 * pairCount T + 1) := by
  let p := pairCount T
  have head : startsWithDot (annotate w T) ≤ 1 := by
    cases annotate w T with
    | nil => simp [startsWithDot]
    | cons a cs => obtain ⟨x,t⟩ := a; cases t <;> simp [startsWithDot]
  calc
    _ ≤ capBudget p (pack (annotate w T)) := tape_cap_le p _
    _ ≤ (p+1) * endpoints (annotate w T) + p * startsWithDot (annotate w T) := pack_budget p _ uniform
    _ ≤ (p+1) * (2*p) + p * 1 := Nat.add_le_add
      (Nat.mul_le_mul_left _ (count_endpoints w T)) (Nat.mul_le_mul_left _ head)
    _ = _ := by change (p+1) * (2*p) + p * 1 = 2*p + p * (2*p+1); ring

end RNA.Balanced.DotKernel

namespace RNA.Balanced.FaceSearch
open DotKernel
variable {n : Nat} {T : SecondaryStructure n}

/-- Adjacent unpaired positions have exactly the same enclosing arcs. -/
theorem parent_eq_of_adjacent_dots (u v : UnpairedPosition T)
    (adj : u.val.val + 1 = v.val.val) :
    parent T (.inr u) = parent T (.inr v) := by
  have enclosure (a : PairedNode T) : PairedNode.StrictlyContains T a (.inr u) ↔
      PairedNode.StrictlyContains T a (.inr v) := by
    have hu : u.val ≠ a.val.left := fun e => u.property ⟨_, a.property, Or.inl e⟩
    have hv : v.val ≠ a.val.right := fun e => v.property ⟨_, a.property, Or.inr e⟩
    simp only [PairedNode.StrictlyContains]
    omega
  have same : enclosingPairs T (.inr u) = enclosingPairs T (.inr v) := by
    ext a
    simpa [enclosingPairs] using enclosure a
  unfold parent
  simp only [same]

private theorem uniform_expansion (L : Slot T → Nucleotide) :
    (annotate (expand T L) T).IsChain AgreeOnDots := by
  rw [List.isChain_iff_getElem]
  intro i hi
  simp only [annotate, List.length_ofFn] at hi
  simp only [annotate, List.getElem_ofFn]
  let a : Fin n := ⟨i, by omega⟩
  let b : Fin n := ⟨i+1, hi⟩
  change AgreeOnDots ⟨expand T L a, targetLabel T a⟩ ⟨expand T L b, targetLabel T b⟩
  intro ha hb
  have ua : ¬ T.positionPaired a := by
    intro paired
    simp [targetLabel, paired] at ha
  have ub : ¬ T.positionPaired b := by
    intro paired
    simp [targetLabel, paired] at hb
  have parents := parent_eq_of_adjacent_dots (⟨a,ua⟩ : UnpairedPosition T) ⟨b,ub⟩ rfl
  change expand T L a = expand T L b
  simp [expand, address, ua, ub, parents]

theorem cappedTape_faceWords_length (positive : 0 < pairCount T) {w : Sequence n}
    (mem : w ∈ faceWords T) :
    (cappedTape w T).length ≤ 2 * pairCount T + pairCount T * (2 * pairCount T + 1) := by
  unfold faceWords at mem
  simp only [Nat.ne_of_gt positive, ite_false, List.mem_flatMap, List.mem_map, tabulate_eq] at mem
  obtain ⟨A, _, D, _, rfl⟩ := mem
  exact cappedTape_length_le _ _ (uniform_expansion _)

end RNA.Balanced.FaceSearch

namespace RNA.Balanced.Weighted

/-- Split tests in the column loops. In column j+1 exactly j+1 rows invoke
step, and each invocation scans the j entries in range j. -/
def splitChecks : Nat → Nat
  | 0 => 0
  | j+1 => splitChecks j + (j+1) * (Finset.range j).card

private theorem splitChecks_self_le (m : Nat) : splitChecks m ≤ m*m*m := by
  induction m with
  | zero => simp [splitChecks]
  | succ j ih =>
    simp only [splitChecks, Finset.card_range]
    calc
      _ ≤ j*j*j + (j+1)*j := Nat.add_le_add_right ih _
      _ ≤ _ := by nlinarith

theorem splitChecks_le (m k : Nat) (h : m ≤ k) :
    splitChecks m ≤ k * k * k :=
  (splitChecks_self_le m).trans (Nat.mul_le_mul (Nat.mul_le_mul h h) h)

end RNA.Balanced.Weighted

namespace RNA.Balanced.FaceSearch
open DotKernel
variable {n : Nat}

private theorem sum_map_le {α : Type} (xs : List α) (cost : α → Nat) (B : Nat)
    (bound : ∀ x ∈ xs, cost x ≤ B) :
    (xs.map cost).sum ≤ xs.length * B := by
  induction xs with
  | nil => simp
  | cons a xs ih =>
    simpa [Nat.succ_mul, Nat.add_comm] using Nat.add_le_add (bound a (by simp))
      (ih (fun x hx => bound x (List.mem_cons_of_mem _ hx)))

theorem faces_length_le (T : SecondaryStructure n) :
    (faces T).length ≤ pairCount T + 1 := by
  have nodup : (faces T).Nodup := by
    unfold faces
    apply List.Nodup.filterMap _ (List.nodup_dedup _)
    intro a b f ha hb
    cases a <;> cases b <;> simp_all
  simpa [PairedOrRootNode, PairedNode, pairCount] using nodup.length_le_card

/-- Upper budget for the paired decision loop, charging even words filtered
out by the normalization, GC, or compatibility tests. -/
theorem faceWords_splitChecks_bound (T : SecondaryStructure n) (positive : 0 < pairCount T) :
    let p := pairCount T
    let m := 2*p + p*(2*p+1)
    ((faceWords T).map (fun w => Weighted.splitChecks (cappedTape w T).length)).sum ≤
      (4^p * 2^(p+1)) * (m*m*m) := by
  dsimp only
  let p := pairCount T
  let m := 2*p + p*(2*p+1)
  have fbound := faces_length_le T
  refine (sum_map_le _ _ (m*m*m) (fun w hw => ?_)).trans ?_
  · exact Weighted.splitChecks_le _ _ (cappedTape_faceWords_length positive hw)
  · apply Nat.mul_le_mul_right
    exact (faceWords_bound positive).trans
      (Nat.mul_le_mul_left _ (Nat.pow_le_pow_right (by decide) fbound))

/-- Value correctness for every GC filter and an input-size-independent bound
on split tests in the positive-pair branch of the same optimizer. -/
theorem compressed_paired_refinement (T : SecondaryStructure n) (allowed : Nat → Bool)
    (positive : 0 < pairCount T) :
    let p := pairCount T
    let m := 2*p + p*(2*p+1)
    (faceOptimum T allowed).map longestRun = (bestDesign T allowed).map longestRun ∧
    ((faceWords T).map (fun w => Weighted.splitChecks (cappedTape w T).length)).sum ≤
      (4^p * 2^(p+1)) * (m*m*m) :=
  ⟨faceOptimum_value T allowed, faceWords_splitChecks_bound T positive⟩

end RNA.Balanced.FaceSearch

#print axioms RNA.Balanced.FaceSearch.cappedTape_faceWords_length
#print axioms RNA.Balanced.FaceSearch.faceWords_splitChecks_bound
#print axioms RNA.Balanced.FaceSearch.compressed_paired_refinement
