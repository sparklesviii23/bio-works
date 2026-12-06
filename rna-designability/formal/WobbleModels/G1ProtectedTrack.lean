import WobbleModels.G1RowProtection
namespace SixPair.Planted
open RNA Plane Plane.Grove Contour Lateral BackbonePath NativeFaces Presentation
variable {n : Nat} {T : SecondaryStructure n}

theorem Chain.rowSafe {M : Marks T} {p : Face T} {rows : List VisitPair}
    (c : Chain M p rows) {r : VisitPair} (m : r ∈ rows) : SideSafe r.1 ∧ SideSafe r.2 := by
  induction c with
  | last h =>
    obtain rfl := List.mem_singleton.mp m
    exact ⟨h.front,h.back⟩
  | cons h forward back tail ih =>
    rcases List.mem_cons.mp m with rfl | m
    · exact ⟨h.front,h.back⟩
    · exact ih m

private theorem signs_plain (n : Nat) : signs (List.replicate n .dot) = [] := by
  induction n with | zero => rfl | succ n ih => simpa [List.replicate_succ,signs] using ih

theorem SignedRoot.rowUnique {t : Boundary T} {rows : List VisitPair}
    (s : SignedRoot t rows) {r : VisitPair} (m : r ∈ rows) : (signs r.1 ++ signs r.2).Nodup := by
  obtain ⟨x,y,a,tail,rfl,h,rfl⟩ := s
  rcases List.mem_cons.mp m with rfl | m
  · simp [signs_plain]
  · exact h.uniqueSigns (by simpa using m)

/-- The lists supplied to FaceGaps have the physical dot protection, sided
occurrence uniqueness and actual small-side realizations used by the guard proof. -/
structure Ready {p : Face T} (t : Boundary T) (rows : List VisitPair) : Prop where
  signed : SignedRoot t rows
  protect : Protected (rowGaps rows)
  unique : ∀ r ∈ rows, (signs r.1 ++ signs r.2).Nodup
  safe : ∀ r ∈ rows, SideSafe r.1 ∧ SideSafe r.2
  facts : Chain (t.marks p) p rows

theorem ready {p : Face T} {t : Boundary T} {rows : List VisitPair} (s : SignedRoot t rows)
    (inv : {p} + t.vertices = (Finset.univ : Finset (Face T)).val)
    (quartic : ∀ q, degree (t.marks p) q ≤ 4) (rule : DotRule (t.marks p)) : Ready (p := p) t rows := by
  have uniq : ({p} + t.vertices).Nodup := inv ▸ Finset.univ.nodup
  have rated := (body_budget (t.marks p) quartic t p uniq (fun _ m => m)).1
  have info := info_of_marks (t.marks p) t p rated (fun _ m => m)
  have c := s.chain info rule
  exact ⟨s,c.protected_rows rule,fun _ m => s.rowUnique m,fun _ m => c.rowSafe m,c⟩

theorem nine_of_ready_boundaries
    (finish : ∀ n (T : SecondaryStructure n) (v : Visits T none 0 n)
      (p : Face T) (t : Boundary T) (rows : List VisitPair), Cut none v.plane p t →
      Ready (p := p) t rows → Nonempty (ColoredBoundary (p := p) t)) :
    ∀ n (T : SecondaryStructure n), G1 T → branchCount T ≤ 9 → AllCDesign T := by
  apply nine_of_signed_colorings
  intro n T v p t rows cut s inv quartic rule
  exact finish n T v p t rows cut (ready s inv quartic rule)

#print axioms ready
#print axioms nine_of_ready_boundaries
end SixPair.Planted
