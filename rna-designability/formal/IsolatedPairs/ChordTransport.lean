import RNA.Structure
import Mathlib.Logic.Equiv.Fin.Rotate
open RNA
namespace ChordTransport

def image (perm : Equiv.Perm (Fin n)) (arc : Arc n) : Arc n :=
  if ordered : perm arc.left < perm arc.right then
    ⟨perm arc.left, perm arc.right, ordered⟩
  else
    ⟨perm arc.right, perm arc.left, lt_of_le_of_ne (le_of_not_gt ordered)
      ((perm.injective.ne arc.left_ne_right).symm)⟩

theorem incident (perm : Equiv.Perm (Fin n)) (arc : Arc n) (site : Fin n) :
    (image perm arc).Incident (perm site) ↔ arc.Incident site := by
  unfold image
  split <;> simp [Arc.Incident, or_comm]

theorem eq_of_flags {first second : Arc n}
    (flags : ∀ site, first.Incident site ↔ second.Incident site) : first = second := by
  have left := (flags first.left).mp first.incident_left
  have right := (flags first.right).mp first.incident_right
  have ord := first.ordered
  have ord' := second.ordered
  unfold Arc.Incident at left right
  apply Arc.ext <;> rcases left with eq | eq <;> rcases right with eq' | eq' <;> omega

def arcMap (perm : Equiv.Perm (Fin n)) : Arc n ↪ Arc n where
  toFun := image perm
  inj' := by
    intro first second equal
    apply eq_of_flags
    intro site
    rw [← incident perm first site, ← incident perm second site, equal]

theorem undo (perm : Equiv.Perm (Fin n)) (arc : Arc n) :
    image perm.symm (image perm arc) = arc := by
  apply eq_of_flags
  intro site
  have eq := incident perm.symm (image perm arc) (perm site)
  simpa only [Equiv.symm_apply_apply, incident] using eq

def Geometric (perm : Equiv.Perm (Fin n)) : Prop :=
  ∀ first second : Arc n, (image perm first).Crosses (image perm second) ↔ first.Crosses second

theorem geometric_inverse {perm : Equiv.Perm (Fin n)} (ok : Geometric perm) : Geometric perm.symm := by
  intro first second
  have eq := ok (image perm.symm first) (image perm.symm second)
  simpa only [show ∀ arc, image perm (image perm.symm arc) = arc from undo perm.symm] using eq.symm

def push (perm : Equiv.Perm (Fin n)) (ok : Geometric perm)
    (source : SecondaryStructure n) : SecondaryStructure n where
  arcs := source.arcs.map (arcMap perm)
  isPartialMatching := by
    intro first member second other share
    obtain ⟨orig,origIn,rfl⟩ := Finset.mem_map.mp member
    obtain ⟨dest,destIn,rfl⟩ := Finset.mem_map.mp other
    obtain ⟨site,firstSite,secondSite⟩ := share
    obtain ⟨old,rfl⟩ := perm.surjective site
    exact congrArg _ (source.isPartialMatching origIn destIn
      ⟨old,(incident perm orig old).mp firstSite,(incident perm dest old).mp secondSite⟩)
  isNoncrossing := by
    intro first member second other cross
    obtain ⟨orig,origIn,rfl⟩ := Finset.mem_map.mp member
    obtain ⟨dest,destIn,rfl⟩ := Finset.mem_map.mp other
    exact source.isNoncrossing origIn destIn ((ok orig dest).mp cross)

theorem count_push (perm : Equiv.Perm (Fin n)) (ok : Geometric perm)
    (source : SecondaryStructure n) : pairCount (push perm ok source) = pairCount source :=
  Finset.card_map _

theorem push_back (perm : Equiv.Perm (Fin n)) (ok : Geometric perm)
    (source : SecondaryStructure n) : push perm.symm (geometric_inverse ok) (push perm ok source) = source := by
  apply SecondaryStructure.ext
  ext arc
  constructor
  · intro member
    obtain ⟨mid,hm,rfl⟩ := Finset.mem_map.mp member
    obtain ⟨old,ho,rfl⟩ := Finset.mem_map.mp hm
    change image perm.symm (image perm old) ∈ source.arcs
    rwa [undo]
  · intro member
    exact Finset.mem_map.mpr ⟨image perm arc, Finset.mem_map.mpr ⟨arc,member,rfl⟩,undo perm arc⟩

theorem compatible_image (perm : Equiv.Perm (Fin n)) (word : Sequence n) (arc : Arc n) :
    Compatible (word (image perm arc).left) (word (image perm arc).right) ↔
      Compatible (word (perm arc.left)) (word (perm arc.right)) := by
  unfold image
  split
  · rfl
  · exact compatible_comm _ _

theorem fits_push (perm : Equiv.Perm (Fin n)) (ok : Geometric perm)
    (word : Sequence n) (source : SecondaryStructure n) :
    StructureCompatible word (push perm ok source) ↔ StructureCompatible (word ∘ perm) source := by
  constructor
  · intro fits arc member
    exact (compatible_image perm word arc).mp (fits _ (Finset.mem_map.mpr ⟨arc,member,rfl⟩))
  · intro fits arc member
    obtain ⟨old,ho,rfl⟩ := Finset.mem_map.mp member
    exact (compatible_image perm word old).mpr (fits old ho)

theorem restrict_design (perm : Equiv.Perm (Fin n)) (ok : Geometric perm)
    (word : Sequence n) (target : SecondaryStructure n)
    (design : UniqueDesigns word (push perm ok target)) : UniqueDesigns (word ∘ perm) target := by
  refine ⟨(fits_push perm ok word target).mp design.1, ?_⟩
  intro rival compatible different
  have ne : push perm ok rival ≠ push perm ok target := by
    intro eq
    exact different (by simpa only [push_back] using congrArg (push perm.symm (geometric_inverse ok)) eq)
  simpa only [count_push] using design.2 _ ((fits_push perm ok word rival).mpr compatible) ne

theorem designable_iff (perm : Equiv.Perm (Fin n)) (ok : Geometric perm)
    (target : SecondaryStructure n) : Designable (push perm ok target) ↔ Designable target := by
  constructor
  · rintro ⟨word,design⟩
    exact ⟨_,restrict_design perm ok word _ design⟩
  · rintro ⟨word,design⟩
    exact ⟨_,restrict_design perm.symm (geometric_inverse ok) word _
      (by simpa only [push_back] using design)⟩

theorem step_coords (arc : Arc (n+1)) :
    ((image (finRotate (n+1)) arc).left : Nat) =
      (if arc.right = Fin.last n then 0 else arc.left.val+1) ∧
    ((image (finRotate (n+1)) arc).right : Nat) =
      (if arc.right = Fin.last n then arc.left.val+1 else arc.right.val+1) := by
  have ord := arc.ordered
  have notLast : arc.left ≠ Fin.last n := by
    intro eq
    rw [eq] at ord
    exact (not_lt_of_ge arc.right.le_last) ord
  have leftVal := coe_finRotate_of_ne_last notLast
  by_cases wrap : arc.right = Fin.last n
  · have rightVal : (finRotate (n+1) arc.right).val = 0 := by rw [wrap,finRotate_last]; rfl
    have flipped : ¬ finRotate (n+1) arc.left < finRotate (n+1) arc.right := by
      change ¬ _ < (finRotate (n+1) arc.right).val
      omega
    simpa only [image,dite_eq_right flipped,ite_eq_left wrap] using And.intro rightVal leftVal
  · have rightVal := coe_finRotate_of_ne_last wrap
    have same : finRotate (n+1) arc.left < finRotate (n+1) arc.right := by
      change _ < (finRotate (n+1) arc.right).val
      omega
    simpa only [image,dite_eq_left same,ite_eq_right wrap] using And.intro leftVal rightVal

theorem geometric_step (n : Nat) : Geometric (finRotate n) := by
  cases n with
  | zero => intro arc; exact Fin.elim0 arc.left
  | succ n =>
    intro first second
    have ord := first.ordered
    have ord' := second.ordered
    simp only [Arc.Crosses, Fin.lt_def, (step_coords first).1, (step_coords first).2,
      (step_coords second).1, (step_coords second).2]
    split_ifs with firstWrap secondWrap secondWrap <;> simp_all only [Fin.ext_iff, Fin.val_last] <;> omega

theorem rotation_designability (target : SecondaryStructure n) :
    Designable (push (finRotate n) (geometric_step n) target) ↔ Designable target :=
  designable_iff _ _ target

theorem image_comp (first second : Equiv.Perm (Fin n)) (arc : Arc n) :
    image (first.trans second) arc = image second (image first arc) := by
  apply eq_of_flags
  intro site
  obtain ⟨old,rfl⟩ := (first.trans second).surjective site
  rw [incident]
  change arc.Incident old ↔ (image second (image first arc)).Incident (second (first old))
  rw [incident,incident]

def shift (n : Nat) : Nat → Equiv.Perm (Fin n)
  | 0 => Equiv.refl _
  | count + 1 => (shift n count).trans (finRotate n)

theorem geometric_shift (n count : Nat) : Geometric (shift n count) := by
  induction count with
  | zero =>
    have same : ∀ arc : Arc n, image (Equiv.refl _) arc = arc := by
      intro arc
      exact eq_of_flags (fun site => incident (Equiv.refl _) arc site)
    intro first second
    change (image (Equiv.refl _) first).Crosses (image (Equiv.refl _) second) ↔ _
    rw [same,same]
  | succ count ih =>
    intro first second
    simp only [shift,image_comp]
    exact ((geometric_step n) _ _).trans (ih _ _)

#print axioms rotation_designability
end ChordTransport
