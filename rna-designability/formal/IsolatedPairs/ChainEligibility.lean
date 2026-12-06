import IsolatedPairs.ChainCharts
import IsolatedPairs.FaceBounds
import RNA.Helix
open RNA ChainFamily
namespace ChainEligibility

variable {n r : Nat} {T : SecondaryStructure n} {outer tip : Bool}
abbrev Slot := ChainArcs.Slot

def offset (outer : Bool) : Nat := if outer then 9 else 0
def tipSize (tip : Bool) : Nat := if tip then 4 else 0
def bodyEnd (r : Nat) (outer tip : Bool) : Nat := offset outer+8*r+tipSize tip

abbrev allowed (outer tip : Bool) : Slot r → Prop
  | .inl _ => outer = true
  | .inr (.inl _) => True
  | .inr (.inr false) => tip = true
  | .inr (.inr true) => outer = true

def left (r : Nat) (outer tip : Bool) : Slot r → Nat
  | .inl k => match k.val with | 0 => 0 | 1 => 3 | 2 => 5 | _ => 6
  | .inr (.inl (i,d)) => offset outer+5*i.val+d.val
  | .inr (.inr false) => offset outer+5*r
  | .inr (.inr true) => bodyEnd r outer tip+2

def right (r : Nat) (outer tip : Bool) : Slot r → Nat
  | .inl k => match k.val with
    | 0 => 2 | 1 => bodyEnd r outer tip+1 | 2 => bodyEnd r outer tip | _ => 8
  | .inr (.inl (i,d)) =>
    if d.val = 2 then offset outer+5*i.val+4 else bodyEnd r outer tip-1-3*i.val-2*d.val
  | .inr (.inr false) => offset outer+5*r+3
  | .inr (.inr true) => bodyEnd r outer tip+4

structure Geometry (T : SecondaryStructure n) (r : Nat) (outer tip : Bool) : Prop where
  length : n = bodyEnd r outer tip+(if outer then 5 else 0)
  pair : ∀ q : Slot r, allowed outer tip q → HasPair T (left r outer tip q) (right r outer tip q)
  exhaustive : ∀ a ∈ T.arcs, ∃ q, allowed outer tip q ∧
    a.left.val = left r outer tip q ∧ a.right.val = right r outer tip q

def node (C : Geometry T r outer tip) (q : Slot r) (h : allowed outer tip q) : PairedNode T :=
  ⟨ChainCharts.arcOfPair (C.pair q h), ChainCharts.arcOfPair_mem (C.pair q h)⟩

@[simp] theorem node_left (C : Geometry T r outer tip) (q : Slot r) (h : allowed outer tip q) :
    (node C q h).val.left.val = left r outer tip q := rfl
@[simp] theorem node_right (C : Geometry T r outer tip) (q : Slot r) (h : allowed outer tip q) :
    (node C q h).val.right.val = right r outer tip q := rfl

private theorem eq_node (C : Geometry T r outer tip) (a : PairedNode T) (q : Slot r)
    (ok : allowed outer tip q) (hl : a.val.left.val = left r outer tip q)
    (hr : a.val.right.val = right r outer tip q) : a = node C q ok :=
  Subtype.ext (Arc.ext (Fin.ext hl) (Fin.ext hr))

private theorem root_bounds (C : Geometry T r outer tip) (positive : 0 < r) :
    pairedChildCount T none ≤ 2 ∨ pairedChildCount T none ≤ 3 ∧ ¬ HasUnpairedChild T none := by
  have length := C.length
  cases outer
  · left
    have hc := FaceBounds.root_single (node C (.inr (.inl (⟨0,positive⟩,0))) trivial)
      (by simp [left,offset])
      (by simp [right,bodyEnd,offset] at *; omega)
    omega
  · right
    apply FaceBounds.root_triple (node C (.inl 0) rfl) (node C (.inl 1) rfl)
      (node C (.inr (.inr true)) rfl)
    · simp [left]
    · simp [left,right]
    · simp [left,right, Nat.add_assoc]
    · simp [right] at *
      omega

private theorem outer_bounds (C : Geometry T r true tip) (positive : 0 < r)
    (k : Fin 4) :
    pairedChildCount T (some (node C (.inl k) rfl)) ≤ 1 ∨
      pairedChildCount T (some (node C (.inl k) rfl)) ≤ 2 ∧
        ¬ HasUnpairedChild T (some (node C (.inl k) rfl)) := by
  fin_cases k
  · exact .inl (FaceBounds.narrow _ (by simp [left,right]))
  · left
    apply FaceBounds.single _ (node C (.inl 2) rfl)
    · simp [left,right]
    · simp [right]
    · simp [left,right] <;> omega
  · right
    apply FaceBounds.double _ (node C (.inl 3) rfl)
      (node C (.inr (.inl (⟨0,positive⟩,0))) trivial)
    · simp [left,right,offset]
    · simp [left,right,offset]
    · simp [right,bodyEnd,offset] <;> omega
  · exact .inl (FaceBounds.narrow _ (by simp [left,right]))

private theorem shell_bounds (C : Geometry T r outer tip) (i : Fin r) (d : Fin 3) :
    pairedChildCount T (some (node C (.inr (.inl (i,d))) trivial)) ≤ 1 ∨
      pairedChildCount T (some (node C (.inr (.inl (i,d))) trivial)) ≤ 2 ∧
        ¬ HasUnpairedChild T (some (node C (.inr (.inl (i,d))) trivial)) := by
  have hi := i.isLt
  fin_cases d
  · left
    apply FaceBounds.single _ (node C (.inr (.inl (i,1))) trivial)
    · simp [left]
    · simp [right,bodyEnd] <;> omega
    · simp [left,right,bodyEnd] <;> omega
  · by_cases next : i.val+1 < r
    · right
      apply FaceBounds.double _ (node C (.inr (.inl (i,2))) trivial)
        (node C (.inr (.inl (⟨i.val+1,next⟩,0))) trivial)
      · simp [left] <;> omega
      · simp [left,right] <;> omega
      · simp [right,bodyEnd] <;> omega
    · cases tip
      · left
        apply FaceBounds.single _ (node C (.inr (.inl (i,2))) trivial)
        · simp [left] <;> omega
        · simp [right,bodyEnd,tipSize] <;> omega
        · simp [left,right,bodyEnd,tipSize] <;> omega
      · right
        apply FaceBounds.double _ (node C (.inr (.inl (i,2))) trivial)
          (node C (.inr (.inr false)) rfl)
        · simp [left] <;> omega
        · simp [left,right] <;> omega
        · simp [right,bodyEnd,tipSize] <;> omega
  · left
    apply FaceBounds.narrow
    simp [left,right] <;> omega

theorem Geometry.motif_free (C : Geometry T r outer tip) (positive : 0 < r) :
    MotifFree T := by
  apply FaceBounds.motif_free (root_bounds C positive)
  intro a
  obtain ⟨q,ok,hl,hr⟩ := C.exhaustive a.val a.property
  rw [eq_node C a q ok hl hr]
  rcases q with k | ⟨i,d⟩ | b
  · change outer = true at ok
    subst outer
    exact outer_bounds C positive k
  · exact shell_bounds C i d
  · cases b
    · exact .inl (FaceBounds.narrow _ (by simp [left,right]))
    · exact .inl (FaceBounds.narrow _ (by simp [left,right] <;> omega))

/-- The left exterior hairpin is isolated because it starts the backbone
and has only one interior site. -/
theorem Geometry.exterior_isolated (C : Geometry T r true tip) :
    ∃ a : Arc n, IsMaximalHelixRun T a 1 := by
  let a := node C (.inl 0) rfl
  refine ⟨a.val,by decide,a.property,?_,?_,?_⟩
  · rintro ⟨b,_,h⟩
    change a.val.left.val = b.left.val + 1 ∧ a.val.right.val+1 = b.right.val at h
    have hl : a.val.left.val = 0 := rfl
    omega
  · intro k
    have hz : k.val = 0 := by have := k.isLt; omega
    rw [hz]
    exact ⟨a.val,a.property,(Arc.stackOffset_zero_iff _ _).mpr rfl⟩
  · rintro ⟨b,_,h⟩
    change b.left.val = a.val.left.val+1 ∧ b.right.val+1 = a.val.right.val at h
    have hl : a.val.left.val = 0 := rfl
    have hr : a.val.right.val = 2 := rfl
    have := b.ordered
    omega

/-- In a suffix the heavy tip cannot be stacked: neither neighboring left
endpoint is used by a target arc. -/
theorem Geometry.tip_isolated (C : Geometry T r false true) :
    ∃ a : Arc n, IsMaximalHelixRun T a 1 := by
  let a := node C (.inr (.inr false)) rfl
  have hl : a.val.left.val = 5*r := by simp [a,left,offset]
  have noNeighbor (b : Arc n) (mem : b ∈ T.arcs) :
      a.val.left.val ≠ b.left.val+1 ∧ b.left.val ≠ a.val.left.val+1 := by
    obtain ⟨q,ok,hq,_⟩ := C.exhaustive b mem
    rw [hl,hq]
    rcases q with k | ⟨i,d⟩ | b
    · exact False.elim (by simp [allowed] at ok)
    · have hi := i.isLt
      have hd := d.isLt
      simp [left,offset]
      omega
    · cases b
      · simp [left,offset]
      · simp [allowed] at ok
  refine ⟨a.val,by decide,a.property,?_,?_,?_⟩
  · rintro ⟨b,mem,h⟩
    exact (noNeighbor b mem).1 h.1
  · intro k
    have hz : k.val = 0 := by have := k.isLt; omega
    rw [hz]
    exact ⟨a.val,a.property,(Arc.stackOffset_zero_iff _ _).mpr rfl⟩
  · rintro ⟨b,mem,h⟩
    exact (noNeighbor b mem).2 h.1

def Eligible (T : SecondaryStructure n) : Prop :=
  MotifFree T ∧ ∃ a : Arc n, IsMaximalHelixRun T a 1

private theorem full_coordinates (r : Nat) (q : Slot r) :
    left r true true q = ChainArcs.left r q ∧ right r true true q = ChainArcs.right r q := by
  rcases q with k | ⟨i,d⟩ | b
  · fin_cases k <;> simp [left,right,ChainArcs.left,ChainArcs.right,bodyEnd,offset,tipSize] <;> omega
  · simp [left,right,ChainArcs.left,ChainArcs.right,bodyEnd,offset,tipSize]
    split_ifs <;> omega
  · cases b <;> simp [left,right,ChainArcs.left,ChainArcs.right,bodyEnd,offset,tipSize] <;> omega

theorem full_geometry (r : Nat) : Geometry (full r) r true true := by
  constructor
  · simp [ChainCoordinates.length,bodyEnd,offset,tipSize]
    omega
  · intro q _
    rw [(full_coordinates r q).1,(full_coordinates r q).2]
    exact ChainArcs.pair r q
  · intro a ha
    obtain ⟨q,rfl⟩ := ChainArcs.arc_cases ha
    refine ⟨q,?_,(full_coordinates r q).1.symm,(full_coordinates r q).2.symm⟩
    rcases q with k | p | b
    · rfl
    · trivial
    · cases b <;> rfl

private theorem prefix_coordinates (r : Nat) (s : ChainCharts.Prefix.Slots r) :
    left r true false (ChainCharts.Prefix.slot r s) = ChainCharts.Prefix.localLeft r s ∧
    right r true false (ChainCharts.Prefix.slot r s) = ChainCharts.Prefix.localRight r s := by
  rcases s with k | ⟨i,d⟩ | b
  · fin_cases k <;> simp [left,right,ChainCharts.Prefix.localLeft,ChainCharts.Prefix.localRight,
      ChainCharts.Prefix.slot,ChainArcs.left,bodyEnd,offset,tipSize] <;> omega
  · simp [left,right,ChainCharts.Prefix.localLeft,ChainCharts.Prefix.localRight,
      ChainCharts.Prefix.slot,ChainArcs.left,bodyEnd,offset,tipSize]
    split_ifs <;> omega
  · cases b
    simp [left,right,ChainCharts.Prefix.localLeft,ChainCharts.Prefix.localRight,
      ChainCharts.Prefix.slot,ChainArcs.left,bodyEnd,offset,tipSize]
    omega

theorem prefix_geometry (r : Nat) : Geometry (prefixTarget r) r true false := by
  constructor
  · simp [bodyEnd,offset,tipSize]
    omega
  · intro q h
    obtain ⟨s,rfl⟩ : ∃ s, ChainCharts.Prefix.slot r s = q := by
      rcases q with k | p | b
      · exact ⟨.inl k,rfl⟩
      · exact ⟨.inr (.inl p),rfl⟩
      · cases b
        · simp [allowed] at h
        · exact ⟨.inr (.inr ()),rfl⟩
    rw [(prefix_coordinates r s).1,(prefix_coordinates r s).2]
    exact ChainCharts.Prefix.pair r s
  · intro a ha
    rw [ChainCharts.Prefix.arcs_eq] at ha
    obtain ⟨s,_,rfl⟩ := Finset.mem_image.mp ha
    refine ⟨ChainCharts.Prefix.slot r s,?_,(prefix_coordinates r s).1.symm,(prefix_coordinates r s).2.symm⟩
    rcases s with k | p | b
    · rfl
    · trivial
    · rfl

private theorem suffix_coordinates (r : Nat) (s : ChainCharts.Suffix.Slots r) :
    left r false true (ChainCharts.Suffix.slot r s) = ChainCharts.Suffix.localLeft r s ∧
    right r false true (ChainCharts.Suffix.slot r s) = ChainCharts.Suffix.localRight r s := by
  rcases s with ⟨i,d⟩ | b
  · have hi := i.isLt
    have hd := d.isLt
    simp [left,right,ChainCharts.Suffix.localLeft,ChainCharts.Suffix.localRight,
      ChainCharts.Suffix.slot,ChainArcs.left,ChainArcs.right,bodyEnd,offset,tipSize]
    split_ifs <;> omega
  · simp [left,right,ChainCharts.Suffix.localLeft,ChainCharts.Suffix.localRight,
      ChainCharts.Suffix.slot,ChainArcs.left,ChainArcs.right,bodyEnd,offset,tipSize]
    omega

theorem suffix_geometry (r : Nat) : Geometry (suffix r) r false true := by
  constructor
  · simp [bodyEnd,offset,tipSize]
    omega
  · intro q h
    obtain ⟨s,rfl⟩ : ∃ s, ChainCharts.Suffix.slot r s = q := by
      rcases q with k | p | b
      · simp [allowed] at h
      · exact ⟨.inl p,rfl⟩
      · cases b
        · exact ⟨.inr (),rfl⟩
        · simp [allowed] at h
    rw [(suffix_coordinates r s).1,(suffix_coordinates r s).2]
    exact ChainCharts.Suffix.pair r s
  · intro a ha
    rw [ChainCharts.Suffix.arcs_eq] at ha
    obtain ⟨s,_,rfl⟩ := Finset.mem_image.mp ha
    refine ⟨ChainCharts.Suffix.slot r s,?_,(suffix_coordinates r s).1.symm,(suffix_coordinates r s).2.symm⟩
    rcases s with p | b
    · trivial
    · rfl

theorem full_eligible (r : Nat) (h : 0 < r) : Eligible (full r) :=
  ⟨(full_geometry r).motif_free h,(full_geometry r).exterior_isolated⟩

theorem prefix_eligible (r : Nat) (h : 0 < r) : Eligible (prefixTarget r) :=
  ⟨(prefix_geometry r).motif_free h,(prefix_geometry r).exterior_isolated⟩

theorem suffix_eligible (r : Nat) (h : 0 < r) : Eligible (suffix r) :=
  ⟨(suffix_geometry r).motif_free h,(suffix_geometry r).tip_isolated⟩

#print axioms Geometry.motif_free
#print axioms Geometry.tip_isolated
#print axioms full_eligible
#print axioms prefix_eligible
#print axioms suffix_eligible
end ChainEligibility
