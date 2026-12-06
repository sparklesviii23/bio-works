import WobbleModels.G1OrderedBackbone
import WobbleModels.G1FaceGaps
namespace SixPair.Planted
open RNA Plane Plane.Grove Contour BackbonePath NativeFaces Presentation
variable {V S : Type}

def signs : List Occupant → List Bool
  | [] => []
  | .dot :: xs => signs xs
  | .side s _ :: xs => s :: signs xs

/-- Each real side occupies the positions of its own labelled child edge. -/
inductive Painted : Grove V S → List Occupant → Prop where
  | nil : Painted .nil []
  | dot (site : S) {t : Grove V S} {rest : List Occupant} :
      Painted t rest → Painted (.dot site t) (.dot :: rest)
  | side (a : Child V S) {d : DTree} {s : Side} {up : Bool} {t : Grove V S} {rest : List Occupant} :
      View a.body d → wt d.erase ≤ 2 → Realizes up .axial d s → Painted t rest →
      Painted (a.wrap t) (.side up s :: rest)

theorem Rows.paint {t : Grove V S} {ks : List Tree} (v : Rows t ks) (small : Light ks)
    (flags : List Bool) (fit : flags.length = ks.length) :
    ∃ occupants, Painted t occupants ∧ signs occupants = flags := by
  induction v generalizing flags with
  | nil => exact ⟨[],.nil,(List.length_eq_zero_iff.mp fit).symm⟩
  | dot i _ ih =>
    obtain ⟨os,h,eq⟩ := ih small flags fit
    exact ⟨_,.dot i h,eq⟩
  | edge a v _ ih =>
    cases flags with
    | nil => simp at fit
    | cons b flags =>
      have bound := small _ List.mem_cons_self
      obtain ⟨s,r⟩ := DTree.small_side _ b bound
      obtain ⟨os,h,eq⟩ := ih (fun c m => small c (List.mem_cons_of_mem _ m)) flags (by simpa using fit)
      exact ⟨_,.side a v bound r h,by simp [signs,eq]⟩

private theorem allot {pre post : Grove V S} {ls rs : List Tree}
    (l : Rows pre ls) (r : Rows post rs) (small : Light (ls ++ rs))
    (cap : ls.length + rs.length ≤ 2) :
    ∃ f b, Painted pre f ∧ Painted post b ∧ (signs f ++ signs b).Nodup := by
  let flags := [true,false].take (ls.length + rs.length)
  have length : flags.length = ls.length + rs.length := by simp [flags,Nat.min_eq_left cap]
  obtain ⟨f,hf,ef⟩ := l.paint (fun _ m => small _ (List.mem_append_left _ m))
    (flags.take ls.length) (by simp [length])
  obtain ⟨b,hb,eb⟩ := r.paint (fun _ m => small _ (List.mem_append_right _ m))
    (flags.drop ls.length) (by simp [length])
  refine ⟨f,b,hf,hb,?_⟩
  rw [ef,eb,List.take_append_drop]
  exact (show [true,false].Nodup by decide).sublist (List.take_sublist _ _)

abbrev VisitPair := List Occupant × List Occupant

/-- One pair of ordered physical visits per actual path face, including both endpoints. -/
inductive SignedTrack : Grove V S → List VisitPair → Prop where
  | tip (ds : List S) : SignedTrack (dotRow ds .nil) [(List.replicate ds.length .dot,[])]
  | step {pre post : Grove V S} (a : Child V S) {f b : List Occupant} {tail : List VisitPair} :
      Painted pre f → Painted post b → (signs f ++ signs b).Nodup → SignedTrack a.body tail →
      SignedTrack (pre.cat (a.wrap post)) ((f,b) :: tail)

private theorem paint_dots (ds : List S) : Painted (dotRow ds (.nil : Grove V S))
    (List.replicate ds.length .dot) := by
  induction ds with
  | nil => exact .nil
  | cons i l ih => simpa [dotRow,List.replicate_succ] using Painted.dot i ih

private theorem signs_dots (n : Nat) : signs (List.replicate n .dot) = [] := by
  induction n with | zero => rfl | succ n ih => simpa [List.replicate_succ,signs] using ih

theorem Track.paint {t : Grove V S} (h : Track t) : ∃ rows, SignedTrack t rows := by
  induction h with
  | tip ds => exact ⟨_,.tip ds⟩
  | step a l r small cap inner ih =>
    obtain ⟨f,b,hf,hb,nodup⟩ := allot l r small cap
    obtain ⟨rows,rest⟩ := ih
    exact ⟨_,.step a hf hb nodup rest⟩

def rowGaps (rows : List VisitPair) : FaceGaps where
  length := rows.length - 1
  visit := fun second i => if second then (rows[i]?.getD ([],[])).2 else (rows[i]?.getD ([],[])).1

theorem SignedTrack.uniqueSigns {t : Grove V S} {rows : List VisitPair}
    (s : SignedTrack t rows) {f b : List Occupant} (h : (f,b) ∈ rows) : (signs f ++ signs b).Nodup := by
  induction s with
  | tip ds =>
    obtain ⟨rfl,rfl⟩ := Prod.ext_iff.mp (List.mem_singleton.mp h)
    simp [signs_dots,signs]
  | step a pf pb nodup tail ih =>
    rcases List.mem_cons.mp h with eq | m
    · cases eq; exact nodup
    · exact ih m

def SignedRoot (t : Grove V S) (rows : List VisitPair) :=
  ∃ (x y : List S) (a : Child V S) (tail : List VisitPair),
    t = dotRow x (a.wrap (dotRow y .nil)) ∧ SignedTrack a.body tail ∧
    rows = (List.replicate x.length .dot,List.replicate y.length .dot) :: tail

theorem RootTrack.paint {t : Grove V S} (h : RootTrack t) : ∃ rows, SignedRoot t rows := by
  obtain ⟨x,y,a,idSite,tr⟩ := h
  obtain ⟨tail,ht⟩ := tr.paint
  exact ⟨_,x,y,a,tail,idSite,ht,rfl⟩

theorem nine_of_signed_colorings
    (color : ∀ n (T : SecondaryStructure n) (v : Visits T none 0 n)
      (p : Face T) (t : Boundary T) (rows : List VisitPair), Cut none v.plane p t → SignedRoot t rows →
      {p} + t.vertices = (Finset.univ : Finset (Face T)).val →
      (∀ q, degree (t.marks p) q ≤ 4) →
      (∀ q u, (∃ i, Mark.dot q i ∈ t.marks p) → 3 ≤ degree (t.marks p) u →
        q ≠ u ∧ ¬ neighbors (t.marks p) q u) →
      Nonempty (ColoredBoundary (p := p) t)) :
    ∀ n (T : SecondaryStructure n), G1 T → branchCount T ≤ 9 → AllCDesign T := by
  apply nine_of_track_colorings
  intro n T v p t cut tr
  obtain ⟨rows,hs⟩ := tr.paint
  exact color n T v p t rows cut hs

#print axioms SignedTrack.uniqueSigns
#print axioms nine_of_signed_colorings
end SixPair.Planted
