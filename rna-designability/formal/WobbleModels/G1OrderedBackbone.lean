import WobbleModels.G1RayReduction
namespace SixPair.Planted
open RNA Plane Plane.Grove Contour BackbonePath NativeFaces Presentation
variable {V S : Type}

/-- An ordered leaf-to-leaf backbone in original site labels. The physical
forest index places each side on the correct visit of its path face. -/
inductive Track : Grove V S → Prop where
  | tip (dots : List S) : Track (dotRow dots .nil)
  | step {pre post : Grove V S} (a : Child V S) {ls rs : List Tree} :
      Rows pre ls → Rows post rs → Light (ls ++ rs) → ls.length + rs.length ≤ 2 →
      Track a.body → Track (pre.cat (a.wrap post))

theorem track_body {t : Grove V S} {d : DTree} (v : View t d) (ray : Ray d.erase) :
    Track t := by
  rcases ray_choice ray with tip | ⟨ls,c,rs,eq,rc,small⟩
  · have row : Rows t [] := by simpa [tip,children] using v.rows
    obtain ⟨ds,rfl⟩ := empty_of_row row
    exact .tip ds
  · obtain ⟨pre,post,a,di,idSite,l,r,vi,ec⟩ := v.rows.focus eq
    have cap : (children d.erase).length ≤ 3 := by cases d <;> simp [children,DTree.erase]
    have bound : ls.length + rs.length ≤ 2 := by simp [eq] at cap; omega
    have order := child_decreases (t := d.erase) (c := c) (by rw [eq]; simp)
    exact idSite ▸ Track.step a l r small bound (track_body vi (ec ▸ rc))
termination_by sizeOf d.erase
decreasing_by simpa only [ec] using order
where
  empty_of_row {t : Grove V S} (v : Rows t []) : ∃ ds, t = dotRow ds .nil := by
    generalize eq : ([] : List Tree) = ks at v
    induction v with
    | nil => exact ⟨[],rfl⟩
    | dot i _ ih => obtain ⟨ds,rfl⟩ := ih eq; exact ⟨i :: ds,rfl⟩
    | edge => simp at eq

def RootTrack (t : Grove V S) := ∃ (x y : List S) (a : Child V S),
    t = dotRow x (a.wrap (dotRow y .nil)) ∧ Track a.body

theorem HasRay.track {t : Grove V S} (h : HasRay t) : RootTrack t := by
  obtain ⟨x,y,a,d,eq,v,r⟩ := h
  exact ⟨x,y,a,eq,track_body v r⟩

theorem nine_of_track_colorings
    (color : ∀ n (T : SecondaryStructure n) (v : Visits T none 0 n)
      (p : Face T) (t : Boundary T), Cut none v.plane p t → RootTrack t →
      {p} + t.vertices = (Finset.univ : Finset (Face T)).val →
      (∀ q, degree (t.marks p) q ≤ 4) →
      (∀ q u, (∃ i, Mark.dot q i ∈ t.marks p) → 3 ≤ degree (t.marks p) u →
        q ≠ u ∧ ¬ neighbors (t.marks p) q u) →
      Nonempty (ColoredBoundary (p := p) t)) :
    ∀ n (T : SecondaryStructure n), G1 T → branchCount T ≤ 9 → AllCDesign T :=
  nine_of_ray_colorings (fun n T v p t cut ray => color n T v p t cut ray.track)

#print axioms track_body
#print axioms nine_of_track_colorings
end SixPair.Planted
