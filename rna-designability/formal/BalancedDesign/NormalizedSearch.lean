import BalancedDesign.FaceSearch
namespace RNA.Balanced.FaceSearch
open DotKernel
variable {n : Nat}

def isGC : Nucleotide → Bool
  | .G | .C => true
  | .A | .U => false

/-- Two independent within-class involutions. -/
def flip (au gc : Bool) (x : Nucleotide) : Nucleotide :=
  if (if isGC x then gc else au) then x.comp else x

private theorem flip_class (a b : Bool) (x : Nucleotide) : isGC (flip a b x) = isGC x := by
  cases a <;> cases b <;> cases x <;> rfl

private theorem flip_inj (a b : Bool) : Function.Injective (flip a b) := by
  have inv (x : Nucleotide) : flip a b (flip a b x) = x := by
    cases a <;> cases b <;> cases x <;> rfl
  intro x y h
  exact (inv x).symm.trans ((congrArg (flip a b) h).trans (inv y))

private theorem flip_compatible (a b : Bool) (x y : Nucleotide) :
    Compatible (flip a b x) (flip a b y) ↔ Compatible x y := by
  cases a <;> cases b <;> cases x <;> cases y <;> decide

theorem flip_design (a b : Bool) (w : Sequence n) (T : SecondaryStructure n) :
    UniqueDesigns (flip a b ∘ w) T ↔ UniqueDesigns w T := by
  have eq (S : SecondaryStructure n) :
      StructureCompatible (flip a b ∘ w) S ↔ StructureCompatible w S := by
    simp only [StructureCompatible,Function.comp_apply,flip_compatible]
  simp only [UniqueDesigns,eq]

theorem flip_gc (a b : Bool) (w : Sequence n) : gcCount (flip a b ∘ w) = gcCount w := by
  have cls (x : Nucleotide) :
      (flip a b x = .G ∨ flip a b x = .C) ↔ (x = .G ∨ x = .C) := by
    cases a <;> cases b <;> cases x <;> decide
  simp only [gcCount, Function.comp_apply, cls]

theorem flip_run (a b : Bool) (w : Sequence n) : longestRun (flip a b ∘ w) = longestRun w := by
  simp only [longestRun,Function.comp_apply,(flip_inj a b).eq_iff]

def openings (T : SecondaryStructure n) (w : Sequence n) : List Nucleotide :=
  ((List.finRange n).filter fun i => decide (∃ e ∈ T.arcs, e.left = i)).map w

def firstClass (g : Bool) (xs : List Nucleotide) := xs.find? fun x => isGC x == g

private theorem first_flip (a b g : Bool) (xs : List Nucleotide) :
    firstClass g (xs.map (flip a b)) = (firstClass g xs).map (flip a b) := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    simp only [firstClass, List.map_cons,List.find?_cons,flip_class] at ih ⊢
    split <;> simp_all

def normal (T : SecondaryStructure n) (w : Sequence n) : Bool :=
  let xs := openings T w
  firstClass false xs != some .U && firstClass true xs != some .G

/-- The order on opening positions is the original backbone order. An absent
class leaves its dot orientations untouched. -/
theorem normal_representative (T : SecondaryStructure n) (w : Sequence n) :
    ∃ a b : Bool, normal T (flip a b ∘ w) = true := by
  let xs := openings T w
  let a := firstClass false xs == some .U
  let b := firstClass true xs == some .G
  refine ⟨a,b,?_⟩
  have reindex : openings T (flip a b ∘ w) = xs.map (flip a b) := by
    simp [xs,openings,List.map_map]
  simp only [normal,reindex,first_flip,Bool.and_eq_true]
  constructor
  · cases h : firstClass false xs with
    | none => rfl
    | some x => cases x <;> cases b <;> simp [a,h,flip,isGC]
  · cases h : firstClass true xs with
    | none => rfl
    | some x => cases x <;> cases a <;> simp [b,h,flip,isGC]

def normalList (T : SecondaryStructure n) (allowed : Nat → Bool) :=
  ((words T).filter (normal T)).filter fun w => allowed (gcCount w) && accepts T w

private theorem mem_normal {T : SecondaryStructure n} {allowed : Nat → Bool} (w : Sequence n) :
    w ∈ normalList T allowed ↔
      normal T w = true ∧ allowed (gcCount w) = true ∧ UniqueDesigns w T := by
  simp only [normalList,List.mem_filter,Bool.and_eq_true,accepts_iff]
  exact ⟨fun h => ⟨h.1.2,h.2⟩,fun h => ⟨⟨words_complete h.2.2,h.1⟩,h.2⟩⟩

private theorem optimal_representative {T : SecondaryStructure n} {allowed : Nat → Bool}
    (w : Sequence n) (gc : allowed (gcCount w) = true) (hu : UniqueDesigns w T) :
    ∃ v ∈ normalList T allowed, longestRun v = longestRun w := by
  obtain ⟨a,b,h⟩ := normal_representative T w
  exact ⟨_,(mem_normal _).mpr ⟨h,(flip_gc a b w).symm ▸ gc,(flip_design a b w T).mpr hu⟩,
    flip_run a b w⟩

def normalOptimum (T : SecondaryStructure n) (allowed : Nat → Bool) :=
  selectWord (normalList T allowed)

theorem normalOptimum_spec {T : SecondaryStructure n} {allowed : Nat → Bool} {w : Sequence n}
    (picked : normalOptimum T allowed = some w) :
    (normal T w = true ∧ allowed (gcCount w) = true ∧ UniqueDesigns w T) ∧
    ∀ v : Sequence n, allowed (gcCount v) = true → UniqueDesigns v T → longestRun w ≤ longestRun v := by
  let xs := normalList T allowed
  rw [normalOptimum,selectWord_eq] at picked
  change xs.minOn? longestRun = some w at picked
  have eq := List.minOn_eq_of_minOn?_eq_some picked
  refine ⟨(mem_normal w).mp ?_,?_⟩
  · rw [← eq]; exact List.minOn_mem
  · intro v gc u
    obtain ⟨v',hv',same⟩ := optimal_representative v gc u
    rw [← eq,← same]
    exact List.apply_minOn_le_of_mem hv'

theorem normalOptimum_none_iff (T : SecondaryStructure n) (allowed : Nat → Bool) :
    normalOptimum T allowed = none ↔ bestDesign T allowed = none := by
  rw [bestDesign_none_iff]
  have no : normalOptimum T allowed = none ↔ ¬ ∃ v, v ∈ normalList T allowed := by
    unfold normalOptimum
    rw [selectWord_eq]
    cases h : normalList T allowed with
    | nil => simp
    | cons x xs => simp [List.minOn?_cons_eq_some_minOn]
  rw [no]
  apply not_congr
  constructor
  · rintro ⟨v,hv⟩
    exact ⟨v,((mem_normal v).mp hv).2⟩
  · rintro ⟨v,gc,u⟩
    obtain ⟨v',hv',_⟩ := optimal_representative v gc u
    exact ⟨v',hv'⟩

theorem normalOptimum_value (T : SecondaryStructure n) (allowed : Nat → Bool) :
    (normalOptimum T allowed).map longestRun = (bestDesign T allowed).map longestRun := by
  cases a : normalOptimum T allowed with
  | none => rw [(normalOptimum_none_iff T allowed).mp a]
  | some w =>
    cases b : bestDesign T allowed with
    | none => have := (normalOptimum_none_iff T allowed).mpr b; simp_all
    | some v =>
      have A := normalOptimum_spec a
      have B := bestDesign_optimal b
      exact congrArg some (Nat.le_antisymm (A.2 v B.1.1 B.1.2) (B.2 w A.1.2.1 A.1.2.2))

#print axioms normalOptimum_none_iff
#print axioms normalOptimum_value
#print axioms normalOptimum_spec
end RNA.Balanced.FaceSearch
