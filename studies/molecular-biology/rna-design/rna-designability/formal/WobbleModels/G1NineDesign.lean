import WobbleModels.G1NativeReadout
import WobbleModels.G1RowInventory
namespace SixPair.Planted
open RNA BackboneGuard Plane Plane.Grove Contour Presentation NativeFaces
variable {n : Nat} {T : SecondaryStructure n}

/-- Index the typed contour word by its original position, using the unique
occurrence of each native index in the rotated trace. -/
theorem ready_reads (v : Visits T none 0 n) {p : Face T} {t : Boundary T}
    {rows : List VisitPair} (cut : Cut none v.plane p t) (r : Ready (p := p) t rows) :
    Nonempty (Reads (p := p) t ((rowGaps rows).spine r.protect)) := by
  let s := (rowGaps rows).spine r.protect
  obtain ⟨ps,body,nd⟩ := root_readout s (r.read_rows.symm ▸ r.signed)
  have rot : List.IsRotated (List.range n) t.trace := by
    simpa [v.trace_plane,List.range_eq_range'] using cut.preserves.1
  have unique : t.trace.Nodup := rot.perm.nodup_iff.mp List.nodup_range
  have length : t.trace.length = s.word.length := by simpa using body.length_eq
  have size : s.word.length = n := by simpa [← length] using rot.perm.length_eq.symm
  let label := fun i : Nat => ((s.word[t.trace.idxOf i]?).map Site.base).getD .C
  have point (k : Nat) (hk : k < t.trace.length) :
      label t.trace[k] = (s.word[k]'(length ▸ hk)).base := by
    simp [label,unique.idxOf_getElem k,List.getElem?_eq_getElem (length ▸ hk)]
  have read : t.trace.map label = s.word.map Site.base := by
    apply List.ext_getElem
    · simpa using length
    · intro k hk hk'
      simpa only [List.getElem_map] using point k (by simpa using hk)
  have ok := body.sound label read
  have inv : ({p} + t.vertices).Nodup := (cut_universe v cut) ▸ Finset.univ.nodup
  refine ⟨⟨fun i => label i.val,⟨?_,?_,?_⟩,size,?_⟩⟩
  · intro p q m; exact ok.dots _ _ _ m
  · intro p q i j m; exact ok.wc _ _ _ _ _ m
  · intro p q u i j k l m m' eq
    exact Fin.ext (table_injective ok nd _ inv m m' eq)
  · intro i
    have hk : i.val < t.trace.length := length.symm ▸ i.isLt
    have member := rot.perm.mem_iff.mpr (List.getElem_mem hk)
    refine ⟨⟨t.trace[i.val],List.mem_range.mp member⟩,List.getElem?_eq_getElem hk,?_⟩
    exact (point i.val hk).symm

/-- All positional G1 targets with at most nine branching faces admit the
same all-C-dot designer in the unweighted six-pair and weighted wobble models. -/
theorem nine_allC (n : Nat) (T : SecondaryStructure n) :
    G1 T → branchCount T ≤ 9 → AllCDesign T :=
  nine_of_word_labels (fun _ _ v _ _ _ cut r => ready_reads v cut r) n T

#print axioms ready_reads
#print axioms nine_allC
end SixPair.Planted
