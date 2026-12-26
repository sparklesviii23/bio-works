import WobbleModels.G1Rendered
namespace SixPair.Contour
open RNA BackboneGuard

/-- Site order is the physical order within this face's visit. The Boolean on
a side records the assigned outward AU sign. -/
inductive Occupant where
  | dot
  | side (up : Bool) (body : Side)

/-- Two ordered visits per face, indexed from the first end of the spine.
Values beyond the last face are ignored. -/
structure FaceGaps where
  length : Nat
  visit : Bool → Nat → List Occupant

def Occupant.isSide : Occupant → Bool
  | .dot => false
  | .side .. => true

def FaceGaps.branch (z : FaceGaps) (v : Nat) : Bool :=
  (z.visit false v).any Occupant.isSide || (z.visit true v).any Occupant.isSide

def FaceGaps.flat (z : FaceGaps) (e : Nat) : Bool :=
  z.branch e || z.branch (e+1)

def FaceGaps.height (z : FaceGaps) : Nat → Nat
  | 0 => 0
  | i+1 => z.height i + if z.flat i then 0 else 1

def FaceGaps.path (z : FaceGaps) : PathHeight where
  length := z.length
  height := z.height
  mono := fun {i j} hij => (monotone_nat_of_le_succ (f := z.height)
    (fun i => by rw [height]; exact Nat.le_add_right _ _)) hij

/-- The restriction of G1 dot protection to the path. Only actual faces up
to the final vertex are quantified. -/
def Protected (z : FaceGaps) : Prop :=
  ∀ row v, v ≤ z.length → Occupant.dot ∈ z.visit row v →
    ∀ u, u ≤ z.length → z.branch u = true → u+1 < v ∨ v+1 < u

private theorem flat_iff (z : FaceGaps) {e : Nat} :
    Flat z.path e ↔ e < z.length ∧ z.flat e = true := by
  change (e < z.length ∧ z.height e = z.height (e+1)) ↔ _
  rw [FaceGaps.height]
  cases z.flat e <;> simp

private theorem guard_face (z : FaceGaps) {v} (bound : v ≤ z.length) (h : z.branch v = true) : Guarded z.path v := by
  constructor
  · intro i hi
    apply (flat_iff z).mpr
    -- At an actual noninitial face the left edge is on the path.
    exact ⟨by omega,by simp [FaceGaps.flat,hi,h]⟩
  · intro hv
    exact (flat_iff z).mpr ⟨hv,by simp [FaceGaps.flat,h]⟩

private theorem clear_face (z : FaceGaps) (protect : Protected z) (row v)
    (bound : v ≤ z.length) (dot : Occupant.dot ∈ z.visit row v) : Clear z.path v := by
  have far := protect row v bound dot
  have absent (u) (hu : u ≤ z.length) (near : u ≤ v+1 ∧ v ≤ u+1) : z.branch u = false := by
    cases b : z.branch u with
    | false => rfl
    | true => have := far u hu b; omega
  constructor
  · intro e eq hf
    obtain ⟨_,h⟩ := (flat_iff z).mp hf
    simp [FaceGaps.flat,absent e (by omega) (by omega),eq,absent v bound (by omega)] at h
  · intro hf
    obtain ⟨hv,h⟩ := (flat_iff z).mp hf
    simp [FaceGaps.flat,absent v bound (by omega),absent (v+1) (by omega) (by omega)] at h

private theorem branch_of_side (z : FaceGaps) (row v up body)
    (h : Occupant.side up body ∈ z.visit row v) : z.branch v = true := by
  have h' : (z.visit row v).any Occupant.isSide = true :=
    List.any_eq_true.mpr ⟨_,h,rfl⟩
  cases row <;> simp_all [FaceGaps.branch]

private def FaceGaps.gap (z : FaceGaps) (protect : Protected z) (row v) (hv : v ≤ z.length)
    (xs : List Occupant) (member : ∀ a ∈ xs, a ∈ z.visit row v) : Gap z.path v :=
  match xs with
  | [] => .nil
  | .dot :: ys =>
    .dot (clear_face z protect row v hv (member _ (.head _)))
      (z.gap protect row v hv ys (fun a h => member a (.tail _ h)))
  | .side up b :: ys =>
    .side (guard_face z hv (branch_of_side z row v up b (member _ (.head _)))) up b
      (z.gap protect row v hv ys (fun a h => member a (.tail _ h)))

def FaceGaps.fromFace (z : FaceGaps) (protect : Protected z) (v d : Nat)
    (eq : v+d = z.length) : Spine z.path v := by
  induction d generalizing v with
  | zero =>
    have hv : v = z.length := eq
    subst v
    exact .tip (z.gap protect false _ (Nat.le_refl _) _ (fun _ h => h))
      (z.gap protect true _ (Nat.le_refl _) _ (fun _ h => h))
  | succ d ih =>
    exact .edge v (by change v < z.length; omega) (z.flat v) rfl
      (z.gap protect false v (by omega) _ (fun _ h => h))
      (z.gap protect true v (by omega) _ (fun _ h => h))
      (ih (v+1) (by omega))

def FaceGaps.spine (z : FaceGaps) (protect : Protected z) :=
  z.fromFace protect 0 z.length (Nat.zero_add _)

theorem FaceGaps.force_horizontal (z : FaceGaps) (protect : Protected z)
    (T : SecondaryStructure (z.spine protect).word.length)
    (nt : Normal (letters (z.spine protect).word) T)
    (dots : ∀ i, ¬ T.positionPaired i → letters (z.spine protect).word i = .C)
    (e : Nat) (bound : e < z.length) (touches : z.branch e || z.branch (e+1)) :
    ∃ (g c : Fin (z.spine protect).word.length),
      ((z.spine protect).word.get g).coord = 2*e+1 ∧
      ((z.spine protect).word.get c).coord = 2*e+1 ∧
      (z.spine protect).rows.1.length ≤ g.val ∧ c.val < (z.spine protect).rows.1.length ∧
      ∀ R : SecondaryStructure (z.spine protect).word.length,
        Normal (letters (z.spine protect).word) R → PositionPartner R g c :=
  rendered_forces _ nt dots e ((flat_iff z).mpr ⟨bound,touches⟩)

/-- A degree-four central face with two opposite signed excursions on
different visits, terminal dots at both leaves, and two horizontal edges. -/
def fixture : FaceGaps := ⟨4,fun row v =>
  match v,row with
  | 0,false | 4,false => [.dot]
  | 2,sign => [.side (!sign) (.wrap .axial .dot)]
  | _,_ => []⟩

theorem fixture_protected : Protected fixture := by
  intro row v hv hd u hu hb
  change v ≤ 4 at hv
  change u ≤ 4 at hu
  interval_cases v <;> interval_cases u <;> cases row <;>
    simp_all [fixture,FaceGaps.branch,Occupant.isSide]

theorem fixture_render :
    ((fixture.spine fixture_protected).word.map Site.base) =
      [.C,.U,.C,.U,.U,.C,.A,.A,.C,.U,.C,.A,.G,.A,.A,.C,.U,.U,.G,.A] := by
  decide

#print axioms fixture_render
#print axioms FaceGaps.force_horizontal
end SixPair.Contour

namespace SixPair.Contour

/-- Recover the ordered input occupants independently of guard proof terms. -/
def Gap.occupants {p v} : Gap p v → List Occupant
  | .nil => []
  | .dot _ t => .dot :: t.occupants
  | .side _ sign s t => .side sign s :: t.occupants

def Spine.faceRows {p v} : Spine p v → List (List Occupant × List Occupant)
  | .tip f b => [(f.occupants,b.occupants)]
  | .edge _ _ _ _ f b t => (f.occupants,b.occupants) :: t.faceRows

private theorem FaceGaps.read_gap (z : FaceGaps) (h : Protected z) (row v)
    (bound : v ≤ z.length) (xs : List Occupant) (mem : ∀ a ∈ xs, a ∈ z.visit row v) :
    (z.gap h row v bound xs mem).occupants = xs := by
  induction xs with
  | nil => rfl
  | cons a t ih => cases a <;> simp [gap,Gap.occupants,ih]

theorem FaceGaps.read_from (z : FaceGaps) (h : Protected z) (v d : Nat) (eq : v+d = z.length) :
    (z.fromFace h v d eq).faceRows =
      (List.range' v (d+1)).map (fun i => (z.visit false i,z.visit true i)) := by
  induction d generalizing v with
  | zero =>
    have e : v = z.length := by omega
    subst v
    change [((z.gap h false z.length _ _ _).occupants,(z.gap h true z.length _ _ _).occupants)] = _
    exact congrArg (fun x => [x]) (Prod.ext (z.read_gap h false z.length le_rfl _ (fun _ m => m))
      (z.read_gap h true z.length le_rfl _ (fun _ m => m)))
  | succ d ih =>
    change ((z.gap h false v _ _ _).occupants,(z.gap h true v _ _ _).occupants) ::
      (z.fromFace h (v+1) d _).faceRows = _
    rw [read_gap,read_gap,ih]
    rfl

end SixPair.Contour
