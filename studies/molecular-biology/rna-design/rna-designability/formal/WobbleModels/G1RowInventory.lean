import WobbleModels.G1ReadWord
namespace SixPair.Planted
open Plane Plane.Grove RNA Lateral Contour NativeFaces Presentation BackboneGuard

private def hit (face : Nat) (sign : Bool) : Region → Bool
  | .side v b _ => decide (v = face ∧ b = sign)
  | _ => false

private theorem count_gap {p v} (g : Gap p v) (u : Nat) (b : Bool) :
    (visits g).countP (hit u b) = if v = u then (signs g.occupants).count b else 0 := by
  induction g with
  | nil => simp [visits,Gap.occupants,signs]
  | dot _ t ih => simpa [visits,Gap.occupants,signs,hit,List.countP_cons] using ih
  | side guard sign s t ih =>
    by_cases h : v = u <;> cases sign <;> cases b <;>
      simp [visits,Gap.occupants,signs,List.count_cons,List.countP_cons,hit,h,ih]

private theorem below {p v} (s : Spine p v) (u : Nat) (b : Bool) (lt : u < v) :
    (itinerary s).countP (hit u b) = 0 := by
  induction s with
  | tip f r => simp [itinerary,count_gap,show p.length ≠ u by omega]
  | edge i hv flat rise f r t ih =>
    simp [itinerary,count_gap,show i ≠ u by omega,ih (by omega),hit,List.countP_cons]

private theorem once {p v} (s : Spine p v)
    (unique : ∀ r ∈ s.faceRows, (signs r.1 ++ signs r.2).Nodup) (u : Nat) (b : Bool) :
    (itinerary s).countP (hit u b) ≤ 1 := by
  induction s with
  | tip f r =>
    have h := List.nodup_iff_count_le_one.mp (unique _ List.mem_cons_self) b
    by_cases eq : p.length = u <;> simp_all [itinerary,count_gap,List.count_append]
  | edge i hv flat rise f r t ih =>
    have h := List.nodup_iff_count_le_one.mp (unique _ List.mem_cons_self) b
    have mid := ih (fun r m => unique r (List.mem_cons_of_mem _ m))
    by_cases eq : i = u
    · have zero := below t u b (by omega)
      simpa [itinerary,count_gap,eq,hit,List.countP_cons,zero,List.count_append] using h
    · simpa [itinerary,count_gap,eq,hit,List.countP_cons] using mid

private theorem numbered_count (p : PathHeight) (o u : Nat) (b : Bool) (bs : List Region) :
    (numbered p o bs).countP (fun e => hit u b e.2) = bs.countP (hit u b) := by
  induction bs generalizing o with
  | nil => rfl
  | cons a t ih => simp [numbered,List.countP_cons,ih]

private theorem only_hit {α : Type} {x y : α} {l : List α} (f : α → Bool)
    (bound : l.countP f ≤ 1) (mx : x ∈ l) (my : y ∈ l) (hx : f x) (hy : f y) : x = y := by
  have xh := List.mem_filter.mpr ⟨mx,hx⟩
  have yh := List.mem_filter.mpr ⟨my,hy⟩
  have len : (l.filter f).length ≤ 1 := by simpa only [List.countP_eq_length_filter] using bound
  cases h : l.filter f with
  | nil => simp [h] at xh
  | cons a t =>
    cases t with
    | nil =>
      simp [h] at xh yh
      exact xh.trans yh.symm
    | cons => simp [h] at len

theorem single_inventory {p v} (s : Spine p v)
    (unique : ∀ r ∈ s.faceRows, (signs r.1 ++ signs r.2).Nodup) : OnePerSign s := by
  intro k j u b a c ma mc
  have h := once s unique u b
  rw [← numbered_count p 0 u b] at h
  have eq := only_hit _ h ma mc (by simp [hit]) (by simp [hit])
  cases eq
  exact ⟨rfl,rfl⟩

private theorem visit_side {p v} (g : Gap p v) {u b s} (m : Region.side u b s ∈ visits g) :
    Occupant.side b s ∈ g.occupants := by
  induction g with
  | nil => simp [visits] at m
  | dot c t ih => exact List.mem_cons_of_mem _ (ih (by simpa [visits] using m))
  | side g sign body t ih =>
    rcases List.mem_cons.mp m with eq | m
    · cases eq; exact List.mem_cons_self
    · exact List.mem_cons_of_mem _ (ih m)

private theorem side_safe {p v} (s : Spine p v)
    (safe : ∀ r ∈ s.faceRows, SideSafe r.1 ∧ SideSafe r.2)
    {u b body} (m : Region.side u b body ∈ itinerary s) :
    ∃ d : DTree, Lateral.DTree.protectedFaces d ∧ Realizes b .axial d body := by
  induction s with
  | tip f r =>
    have pair := safe _ List.mem_cons_self
    rcases List.mem_append.mp m with m | m
    · exact pair.1 _ _ (visit_side f m)
    · exact pair.2 _ _ (visit_side r m)
  | edge i hv flat rise f r t ih =>
    have pair := safe _ List.mem_cons_self
    simp only [itinerary,List.mem_append,List.mem_singleton] at m
    rcases m with (((m | bad) | m) | bad) | m
    · exact pair.1 _ _ (visit_side f m)
    · cases bad
    · exact ih (fun r m => safe r (List.mem_cons_of_mem _ m)) m
    · cases bad
    · exact pair.2 _ _ (visit_side r m)

theorem Ready.read_rows {p : Face T} {t : Boundary T} {rows : List VisitPair}
    (r : Ready (p := p) t rows) : ((rowGaps rows).spine r.protect).faceRows = rows := by
  have len : 0 < rows.length := by obtain ⟨x,y,a,l,_,_,rfl⟩ := r.signed; simp
  rw [FaceGaps.spine,FaceGaps.read_from]
  change (List.range' 0 (rows.length-1+1)).map _ = _
  rw [show rows.length-1+1 = rows.length by omega, ← List.range_eq_range']
  apply List.ext_getElem
  · simp
  · intro i hi hj
    simp [rowGaps,List.getElem?_eq_getElem hj]

theorem Ready.certified {p : Face T} {t : Boundary T} {rows : List VisitPair} (r : Ready (p := p) t rows) :
    let s := (rowGaps rows).spine r.protect
    OnePerSign s ∧ ProtectedSides s := by
  dsimp only
  constructor
  · apply single_inventory
    rw [r.read_rows]
    exact r.unique
  · intro k v b body m
    exact side_safe _ (by rw [r.read_rows]; exact r.safe) (number_source m)

theorem nine_of_word_labels
    (finish : ∀ n (T : SecondaryStructure n) (v : Visits T none 0 n)
      (p : Face T) (t : Boundary T) (rows : List VisitPair), Cut none v.plane p t →
      (r : Ready (p := p) t rows) → Nonempty (Reads (p := p) t ((rowGaps rows).spine r.protect))) :
    ∀ n (T : SecondaryStructure n), G1 T → branchCount T ≤ 9 → AllCDesign T := by
  apply nine_of_reads
  intro n T v p t rows c r
  exact ⟨r.certified.1,r.certified.2,finish n T v p t rows c r⟩

#print axioms Ready.certified
#print axioms nine_of_word_labels
end SixPair.Planted
