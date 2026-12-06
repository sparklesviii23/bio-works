import BalancedDesign.GapEndpoint
namespace RNA.Balanced.Gap49
open RNA RNA.Balanced.Cover
set_option maxRecDepth 8192
set_option maxHeartbeats 0
variable {n : Nat}
private def allIn {α} (s : Finset α) (test : α → Bool) := decide (∀ a ∈ s, test a = true)
private def anyIn {α} (s : Finset α) (test : α → Bool) := decide (∃ a ∈ s, test a = true)
/-- A virtual exterior face covers the whole backbone. An ordinary face
covers the open interval between its closing pair's endpoints. -/
def covers (f : Option (Arc n)) (i : Fin n) : Bool :=
  match f with
  | none => true
  | some a => decide (a.left < i ∧ i < a.right)

def onFace (T : SecondaryStructure n) (f : Option (Arc n)) (i : Fin n) : Bool :=
  covers f i && !anyIn T.arcs (fun b => covers f b.left && covers (some b) i)

def boundary (T : SecondaryStructure n) (f : Option (Arc n)) : Finset (Arc n) :=
  T.arcs.filter fun a => some a = f ∨ onFace T f a.left

def dotSites (T : SecondaryStructure n) (f : Option (Arc n)) : Finset (Fin n) :=
  Finset.univ.filter fun i => onFace T f i ∧ ¬ T.positionPaired i

def faces (T : SecondaryStructure n) : Finset (Option (Arc n)) := insert none (T.arcs.image some)

def stacked (a b : Arc n) : Bool :=
  (a.left.val+1 == b.left.val) && (b.right.val+1 == a.right.val)

def admissible (T : SecondaryStructure n) : Bool :=
  allIn T.arcs (fun a => anyIn T.arcs (fun b => stacked a b || stacked b a)) &&
  allIn (faces T) fun f =>
    let d := (boundary T f).card
    decide (d ≤ 4) && (decide ((dotSites T f) = ∅) || decide (d ≤ 2))

def localClasses (T : SecondaryStructure n) (w : Sequence n) : Bool :=
  decide (StructureCompatible w T) && allIn (faces T) fun f =>
    let incident := boundary T f
    let dots := dotSites T f
    ([0,1] : List Nat).all (fun c =>
      decide ((incident.filter fun a => gc (w a.left) = c).card ≤ 2)) &&
      allIn dots (fun i => (allIn dots fun j => gc (w i) == gc (w j)) &&
        allIn incident fun a => gc (w i) != gc (w a.left))

def local21 : Sequence 49 := ![.A,.C,.A,.A,.A,.G,.U,.C,.A,.C,.C,.C,.A,.C,.A,.A,.A,.G,.U,.U,.G,.G,.A,.C,.C,.C,.A,.C,.A,.A,.A,.G,.U,.U,.C,.U,.U,.C,.C,.C,.U,.C,.A,.A,.A,.G,.A,.A,.A]
def local28 : Sequence 49 := ![.C,.A,.C,.C,.C,.U,.G,.A,.C,.A,.A,.A,.C,.A,.C,.C,.C,.U,.G,.G,.U,.U,.C,.A,.A,.A,.C,.A,.C,.C,.C,.U,.G,.G,.A,.G,.G,.A,.A,.A,.G,.A,.C,.C,.C,.U,.C,.C,.C]

theorem target_admissible : admissible target = true := by decide
theorem local21_allowed : localClasses target local21 = true ∧ (∑ i, gc (local21 i)) = 21 := by decide
theorem local28_allowed : localClasses target local28 = true ∧ (∑ i, gc (local28 i)) = 28 := by decide

theorem relaxation_gap : admissible target = true ∧
    ∀ g ∈ ([21,28] : List Nat), (∃ w, localClasses target w = true ∧ (∑ i, gc (w i)) = g) ∧
      ¬ ∃ w, UniqueDesigns w target ∧ (∑ i, gc (w i)) = g := by
  refine ⟨target_admissible, ?_⟩
  intro g hg
  simp only [List.mem_cons,List.not_mem_nil,or_false] at hg
  rcases hg with rfl|rfl
  · exact ⟨⟨local21,local21_allowed⟩, fun ⟨_,h,e⟩ => no_endpoint h (Or.inl e)⟩
  · exact ⟨⟨local28,local28_allowed⟩, fun ⟨_,h,e⟩ => no_endpoint h (Or.inr e)⟩

#print axioms relaxation_gap
end RNA.Balanced.Gap49
