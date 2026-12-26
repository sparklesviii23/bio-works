import WobbleModels.G1SideAgreement
import WobbleModels.G1SignedIsolation
namespace SixPair.Lateral
open RNA Contour BackboneGuard

inductive Region where
  | dot (v : Nat)
  | edge (v : Nat) (flat back : Bool)
  | side (v : Nat) (up : Bool) (body : Side)

def Region.word (p : PathHeight) : Region → List Site
  | .dot v => [atom (2*v) (vertex p v) .C]
  | .edge v flat false => [atom (2*v+1) (vertex p v) (go flat)]
  | .edge v flat true => [atom (2*v+1) (vertex p (v+1)) (go flat).comp]
  | .side v up body => (Side.wrap .axial body).render up (2*v) (vertex p v)

def Region.valid (p : PathHeight) : Region → Prop
  | .dot v => v ≤ p.length
  | .edge v flat _ => v < p.length ∧ (flat = true → Flat p v)
  | .side v _ _ => v ≤ p.length ∧ Guarded p v

def visits {p v} : Gap p v → List Region
  | .nil => []
  | .dot _ t => .dot v :: visits t
  | .side _ u b t => .side v u b :: visits t

theorem visit_word {p v} (g : Gap p v) :
    (visits g).flatMap (Region.word p) = g.render := by
  induction g <;> simp_all [visits,Gap.render,Region.word]

private theorem visit_valid {p v} (g : Gap p v) (bound : v ≤ p.length) :
    ∀ a ∈ visits g, a.valid p := by
  induction g with
  | nil => simp [visits]
  | dot _ t ih =>
    intro a ha; rcases List.mem_cons.mp ha with rfl | m
    · exact bound
    · exact ih _ m
  | side gu u b t ih =>
    intro a ha; rcases List.mem_cons.mp ha with rfl | m
    · exact ⟨bound,gu⟩
    · exact ih _ m

def itinerary {p v} : Spine p v → List Region
  | .tip f r => visits f ++ visits r
  | .edge v _ flat _ f r t =>
    visits f ++ [.edge v flat false] ++ itinerary t ++ [.edge v flat true] ++ visits r

theorem itinerary_word {p v} (s : Spine p v) :
    (itinerary s).flatMap (Region.word p) = s.word := by
  induction s with
  | tip f r => simp [itinerary,Spine.word,Spine.rows,visit_word]
  | edge v _ flat _ f r t ih =>
    simp [itinerary,Spine.word,Spine.rows,List.flatMap_append,visit_word,ih,Region.word,List.append_assoc]

theorem itinerary_valid {p v} (s : Spine p v) : ∀ a ∈ itinerary s, a.valid p := by
  induction s with
  | tip f r =>
    intro a ha; rcases List.mem_append.mp ha with h | h
    · exact visit_valid f (by rfl) _ h
    · exact visit_valid r (by rfl) _ h
  | edge v hv flat rise f r t ih =>
    have edgeOK (b : Bool) : Region.valid p (.edge v flat b) := ⟨hv,by
      rintro rfl; exact ⟨hv,by simpa using rise.symm⟩⟩
    intro a ha
    simp only [itinerary,List.mem_append,List.mem_singleton] at ha
    rcases ha with (((m | rfl) | m) | rfl) | m
    · exact visit_valid f hv.le _ m
    · exact edgeOK _
    · exact ih _ m
    · exact edgeOK _
    · exact visit_valid r hv.le _ m

/-- Each physical site is indexed relative to the beginning of its precise
region occurrence, even if the same site labels occur in several regions. -/
def numbered (p : PathHeight) : Nat → List Region → List (Nat × Region)
  | _,[] => []
  | o,b :: bs => (o,b) :: numbered p (o+(b.word p).length) bs

theorem number_at (p : PathHeight) (bs : List Region) (o j : Nat) (a : Site) :
    At (bs.flatMap (Region.word p)) o j a ↔
      ∃ k b, (k,b) ∈ numbered p o bs ∧ At (b.word p) k j a := by
  induction bs generalizing o with
  | nil =>
    constructor
    · rintro ⟨i,_,_⟩; exact Fin.elim0 i
    · simp [numbered]
  | cons b bs ih =>
    change At (b.word p ++ bs.flatMap (Region.word p)) _ _ _ ↔ _
    rw [at_cat,ih]
    simp [numbered,and_or_left,or_and_right,exists_or,Prod.mk.injEq]

theorem number_source {p : PathHeight} {bs : List Region} (m : (k,b) ∈ numbered p o bs) :
    b ∈ bs := by
  induction bs generalizing o with
  | nil => simp [numbered] at m
  | cons a xs ih =>
    rcases List.mem_cons.mp m with eq | m
    · cases eq; exact .head _
    · exact .tail _ (ih m)

def inventory {p v} (s : Spine p v) := numbered p 0 (itinerary s)

theorem at_inventory {p v} (s : Spine p v) (j : Fin s.word.length) :
    ∃ k b, (k,b) ∈ inventory s ∧ At (b.word p) k j (s.word.get j) := by
  apply (number_at p (itinerary s) 0 _ _).mp
  rw [itinerary_word]
  exact ⟨j,by simp,rfl⟩

theorem in_word {p v} {s : Spine p v} (m : (k,b) ∈ inventory s) (a : At (b.word p) k j t) :
    At s.word 0 j t := by
  rw [← itinerary_word]
  exact (number_at ..).mpr ⟨k,b,m,a⟩

/-- A face has at most one side occurrence of a given sign across its two visits. -/
def OnePerSign {p v} (s : Spine p v) : Prop :=
  ∀ k j u b a c, (k,Region.side u b a) ∈ inventory s →
    (j,Region.side u b c) ∈ inventory s → k = j ∧ a = c

private theorem odd_unique' {xs : List Site} (h : xs.Pairwise Before)
    {i j : Fin xs.length} (a : (xs.get i).coord = 2*e+1)
    (b : (xs.get j).coord = 2*e+1) : i = j := by
  have wrong {i j : Fin xs.length} (lt : i < j)
      (a : (xs.get i).coord = 2*e+1) (b : (xs.get j).coord = 2*e+1) : False := by
    have hb := h.rel_getElem_of_lt i.isLt j.isLt lt
    change Before (xs.get i) (xs.get j) at hb
    rcases hb with small | ⟨_,v,even⟩ <;> omega
  rcases lt_trichotomy i j with lt | eq | gt
  · exact (wrong lt a b).elim
  · exact eq
  · exact (wrong gt b a).elim

private theorem odd_same_row {p v} (s : Spine p v) {a b : Fin s.word.length}
    (ca : (s.word.get a).coord = 2*e+1) (cb : (s.word.get b).coord = 2*e+1)
    (row : (a.val < s.rows.1.length) ↔ (b.val < s.rows.1.length)) : a = b := by
  have ⟨f,r⟩ := s.geometry
  by_cases ha : a.val < s.rows.1.length
  · have hb := row.mp ha
    have move {j : Fin s.word.length} (hj : j.val < s.rows.1.length) :
        s.word.get j = s.rows.1.get ⟨j.val,hj⟩ := List.getElem_append_left hj
    rw [move ha] at ca
    rw [move hb] at cb
    exact Fin.ext (congrArg (fun z : Fin s.rows.1.length => z.val) (odd_unique' f.sorted ca cb))
  · have hb := mt row.mpr ha
    let idx := fun (i : Fin s.word.length) (_ : ¬ i.val < s.rows.1.length) =>
      s.rows.2.length-1-(i.val-s.rows.1.length)
    have valid (i : Fin s.word.length) (h : ¬ i.val < s.rows.1.length) : idx i h < s.rows.2.length := by
      have := i.isLt; simp [Spine.word] at this; dsimp [idx]; omega
    have move (i : Fin s.word.length) (h : ¬ i.val < s.rows.1.length) :
        s.word.get i = s.rows.2.get ⟨_,valid i h⟩ := by
      change (s.rows.1 ++ s.rows.2.reverse)[i.val] = s.rows.2[idx i h]'(valid i h)
      rw [List.getElem_append_right (Nat.le_of_not_gt h),List.getElem_reverse]
    rw [move a ha] at ca
    rw [move b hb] at cb
    have eq := congrArg Fin.val (odd_unique' r.sorted ca cb)
    change idx a ha = idx b hb at eq
    dsimp [idx] at eq
    have al := a.isLt; have bl := b.isLt
    simp only [Spine.word,List.length_append,List.length_reverse] at al bl
    apply Fin.ext; omega

/-- At either physical occurrence of a horizontal backbone edge, all normal
rivals and the target have the same partner. Both endpoints have odd coordinate. -/
theorem odd_partner {p : PathHeight} (s : Spine p 0) {e : Nat} (flat : Flat p e)
    (i : Fin s.word.length) (pos : (s.word.get i).coord = 2*e+1) :
    ∃ j, (s.word.get j).coord = 2*e+1 ∧ PositionPartner s.fold.target i j ∧
      ∀ R, Normal (letters s.word) R → PositionPartner R i j := by
  obtain ⟨g,c,hg,hc,gr,cf,force⟩ := rendered_forces s s.fold.normal s.fold.dots _ flat
  by_cases cut : i.val < s.rows.1.length
  · obtain rfl : i = c := odd_same_row s pos hc (by simp [cut,cf])
    exact ⟨g,hg,positionPartner_symm (force _ s.fold.normal),fun R n => positionPartner_symm (force R n)⟩
  · obtain rfl : i = g := odd_same_row s pos hg (by omega)
    exact ⟨c,hc,force _ s.fold.normal,force⟩

end SixPair.Lateral
