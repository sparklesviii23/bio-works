import WobbleModels.G1SideReadout
import WobbleModels.G1SignedTrack
namespace SixPair.Planted
open RNA BackboneGuard Plane Plane.Grove Contour
variable {V S : Type}

def axialLetters (os : List Occupant) := (signs os).map (fun b => enter b .axial)

theorem gap_readout {t : Grove V S} {p v} (g : Gap p v)
    (paint : Painted t g.occupants) :
    BodyOK t (g.render.map Site.base) (axialLetters g.occupants) := by
  induction g generalizing t with
  | nil => cases paint; exact .nil
  | dot clear tail ih =>
    cases paint with
    | dot i pt => exact .dot i (ih pt)
  | side guard up s tail ih =>
    cases paint with
    | side a view _ real pt =>
      obtain ⟨ps,body,nd⟩ := side_readout view real (2*v) (vertex p v + stride up .axial)
      simpa [Gap.render,Side.render,atom,sideBases,Gap.occupants,axialLetters,signs,
        List.append_assoc] using (BodyOK.edge a (enter up .axial) body nd (ih pt))

theorem BodyOK.cat {a b : Grove V S} {as bs ps qs : List Nucleotide}
    (l : BodyOK a as ps) (r : BodyOK b bs qs) :
    BodyOK (a.cat b) (as ++ bs) (ps ++ qs) := by
  induction l with
  | nil => exact r
  | dot i _ ih => exact .dot i ih
  | edge c base body ok _ _ ih =>
    simpa [Child.wrap,Grove.cat,List.append_assoc] using BodyOK.edge c base body ok ih

theorem guarded_of_axial {p v} (g : Gap p v) (nonempty : signs g.occupants ≠ []) :
    Guarded p v := by
  induction g with
  | nil => exact (nonempty rfl).elim
  | dot _ t ih => exact ih nonempty
  | side guard _ _ _ _ => exact guard

theorem internal_ports (f b : List Occupant) (incoming outgoing : Bool)
    (unique : (signs f ++ signs b).Nodup)
    (guard : signs f ++ signs b ≠ [] → incoming = true ∧ outgoing = true) :
    ((go incoming).comp :: (axialLetters f ++ go outgoing :: axialLetters b)).Nodup := by
  by_cases empty : signs f ++ signs b = []
  · obtain ⟨hf,hb⟩ := List.append_eq_nil_iff.mp empty
    cases incoming <;> cases outgoing <;> simp [axialLetters,hf,hb,go,Nucleotide.comp]
  · obtain ⟨rfl,rfl⟩ := guard empty
    have inj : Function.Injective (fun s => enter s .axial) := by
      intro a b eq
      cases a <;> cases b <;> simp_all [enter]
    have nd : (axialLetters f ++ axialLetters b).Nodup := by
      simpa [axialLetters] using unique.map inj
    have exclude (z : List Occupant) (a : Nucleotide) (ha : a = .C ∨ a = .G) :
        a ∉ axialLetters z := by
      rintro mem
      obtain ⟨flag,_,rfl⟩ := List.mem_map.mp mem
      cases flag <;> simp [enter] at ha
    apply (List.perm_middle.cons _).nodup_iff.mpr
    simp only [go,ite_true,Nucleotide.comp,List.nodup_cons,List.mem_cons,List.mem_append]
    simp [exclude f .C (.inl rfl),exclude b .C (.inl rfl),
      exclude f .G (.inr rfl),exclude b .G (.inr rfl),nd]

#print axioms internal_ports
#print axioms gap_readout
#print axioms BodyOK.cat
end SixPair.Planted
