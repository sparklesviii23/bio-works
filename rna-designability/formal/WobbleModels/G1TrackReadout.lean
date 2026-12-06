import WobbleModels.G1GapReadout
namespace SixPair.Planted
open RNA BackboneGuard Plane Plane.Grove Contour
variable {V S : Type}

private theorem spine_edge_bases {p v hv flat rise f b} (tail : Spine p (v+1)) :
    ((Spine.edge v hv flat rise f b tail).word.map Site.base) =
      f.render.map Site.base ++
      (([go flat] ++ tail.word.map Site.base ++ [(go flat).comp]) ++ b.render.map Site.base) := by
  simp [Spine.word,Spine.rows,atom,List.append_assoc]

private theorem dots_painted (ds : List S) : Painted (dotRow ds (.nil : Grove V S))
    (List.replicate ds.length .dot) := by
  induction ds with
  | nil => exact .nil
  | cons i ds ih => simpa [dotRow,List.replicate_succ] using Painted.dot i ih

private theorem signs_replicate (n : Nat) : signs (List.replicate n .dot) = [] := by
  induction n with
  | zero => rfl
  | succ n ih => simpa [List.replicate_succ,signs] using ih

private theorem track_nonempty {t : Grove V S} {rows : List VisitPair} (tr : SignedTrack t rows) : rows ≠ [] := by
  cases tr <;> simp

private theorem rows_nonempty {p v} (sp : Spine p v) : sp.faceRows ≠ [] := by
  cases sp <;> simp [Spine.faceRows]

/-- An incoming path half-edge is specified by its forward flat flag.
Guarded faces require a horizontal incoming edge. -/
theorem track_readout {t : Grove V S} {p v} (sp : Spine p v) (tr : SignedTrack t sp.faceRows)
    (incoming : Bool) (at_guard : Guarded p v → incoming = true) :
    ∃ ps, BodyOK t (sp.word.map Site.base) ps ∧ ((go incoming).comp :: ps).Nodup := by
  induction sp generalizing t incoming with
  | tip f b =>
    generalize eq : (Spine.tip f b).faceRows = rows at tr
    cases tr with
    | tip ds =>
      have pair := List.cons.inj eq |>.1
      obtain ⟨ef,eb⟩ := Prod.ext_iff.mp pair
      dsimp only at ef eb
      have pf := gap_readout f (ef.symm ▸ dots_painted (V := V) ds)
      have pb := gap_readout b (eb.symm ▸ (Painted.nil (V := V) (S := S)))
      refine ⟨[],?_,by simp⟩
      simpa [Spine.word,Spine.rows,axialLetters,ef,eb,signs_replicate,signs] using pf.cat pb
    | step a pf pb uniq deep => exact (track_nonempty deep (List.cons.inj eq).2.symm).elim
  | edge v hv flat rise f b tail ih =>
    generalize eq : (Spine.edge v hv flat rise f b tail).faceRows = rows at tr
    cases tr with
    | tip ds =>
      have bad := (List.cons.inj eq).2
      exact (rows_nonempty tail bad).elim
    | step a pf pb uniq deep =>
      obtain ⟨first,later⟩ := List.cons.inj eq
      obtain ⟨ef,eb⟩ := Prod.ext_iff.mp first
      dsimp only at ef eb
      have horizontal (hf : Flat p v) : flat = true := by
        cases flat with
        | true => rfl
        | false => simp at rise; have := hf.2; omega
      obtain ⟨ps,inner,nd⟩ := ih (later.symm ▸ deep) flat (fun gd => horizontal (gd.1 v rfl))
      have left := gap_readout f (ef.symm ▸ pf)
      have right := gap_readout b (eb.symm ▸ pb)
      refine ⟨axialLetters f.occupants ++ go flat :: axialLetters b.occupants,?_,?_⟩
      · rw [spine_edge_bases]
        exact left.cat (BodyOK.edge a (go flat) inner nd right)
      · apply internal_ports
        · simpa only [ef,eb] using uniq
        · intro nonempty
          have gd : Guarded p v := by
            by_cases hf : signs f.occupants = []
            · exact guarded_of_axial b (fun hb => nonempty (by simp [hf,hb]))
            · exact guarded_of_axial f hf
          exact ⟨at_guard gd,horizontal (gd.2 hv)⟩

private theorem dot_prefix_cat (ds : List S) (t : Grove V S) :
    (dotRow ds .nil).cat t = dotRow ds t := by
  induction ds <;> simp [dotRow,Grove.cat, *]

theorem root_readout {t : Grove V S} {p v} (sp : Spine p v) (rt : SignedRoot t sp.faceRows) :
    ∃ ps, BodyOK t (sp.word.map Site.base) ps ∧ ps.Nodup := by
  obtain ⟨ds,es,a,rows,rfl,deep,e⟩ := rt
  have tr : SignedTrack (dotRow ds (a.wrap (dotRow es .nil))) sp.faceRows := by
    rw [e,← dot_prefix_cat]
    exact .step a (dots_painted ds) (dots_painted es)
      (by simp [signs_replicate]) deep
  obtain ⟨ps,ok,nd⟩ := track_readout sp tr true (fun _ => rfl)
  exact ⟨ps,ok,nd.tail⟩

#print axioms root_readout
#print axioms track_readout
end SixPair.Planted
