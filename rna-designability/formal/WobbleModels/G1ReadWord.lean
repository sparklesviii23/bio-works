import WobbleModels.G1MarkedConsensus
namespace SixPair.Planted
open RNA Lateral Contour NativeFaces Presentation CircularSymmetry Plane Plane.Grove
variable {n : Nat} {T : SecondaryStructure n}

/-- All three coloring checks refer to the unrooted incidence marks and original
site labels. The final field reads those labels in physical cut order. -/
structure Reads {p : Face T} (t : Boundary T) {path : BackboneGuard.PathHeight} (s : Spine path 0) where
  word : Sequence n
  colors : MarkColor (t.marks p) word
  size : s.word.length = n
  read : ∀ i : Fin s.word.length, ∃ j : Fin n,
    t.trace[i.val]? = some j.val ∧ letters s.word i = word j

theorem design_of_read {p : Face T} {t : Boundary T} (v : Visits T none 0 n)
    (cut : Cut none v.plane p t) (pos : 0 < n) {path : BackboneGuard.PathHeight} (s : Spine path 0)
    (one : OnePerSign s) (safe : ProtectedSides s) (read : Reads (p := p) t s) : AllCDesign T := by
  obtain ⟨tr,m⟩ := cut.preserves
  have rot : List.IsRotated (List.range n) t.trace := by
    simpa [v.trace_plane,List.range_eq_range'] using tr
  obtain ⟨k,z,idx⟩ := cut_indices pos rot
  apply marked_design (w := read.word) v (m.symm ▸ read.colors)
  let w := fun i : Fin n => letters s.word (Fin.cast read.size.symm i)
  have transport {m n} (eq : m = n) (u : Sequence m) (h : Consensus u) :
      Consensus (fun i : Fin n => u (Fin.cast eq.symm i)) := by subst n; exact h
  have h : Consensus w := transport read.size _ (spine_consensus s one safe)
  have source : (w ∘ mirror z) ∘ mirror k = read.word := by
    funext j
    let i := mirror z (mirror k j)
    obtain ⟨a,lookup,letter⟩ := read.read (Fin.cast read.size.symm i)
    change t.trace[i.val]? = some a.val at lookup
    rw [idx] at lookup
    have eq : a = j := Fin.ext (by simpa [i] using (Option.some.inj lookup).symm)
    exact letter.trans (congrArg read.word eq)
  exact source ▸ consensus_reflect k (consensus_reflect z h)

theorem nine_of_reads
    (finish : ∀ n (T : SecondaryStructure n) (v : Visits T none 0 n)
      (p : Face T) (t : Boundary T) (rows : List VisitPair), Cut none v.plane p t →
      (r : Ready (p := p) t rows) →
      let s := (rowGaps rows).spine r.protect
      OnePerSign s ∧ ProtectedSides s ∧ Nonempty (Reads (p := p) t s)) :
    ∀ n (T : SecondaryStructure n), G1 T → branchCount T ≤ 9 → AllCDesign T := by
  intro n T ok nine
  by_cases any : T.arcs.Nonempty
  · obtain ⟨a,v,t,leaf,c,_,degrees,dots⟩ := leaf_cut T any
    have m := c.preserves.2
    have bound : ∀ p, degree (t.marks (some a)) p ≤ 4 := fun p => (degrees p).symm ▸ ok.1 p
    have rule : DotRule (t.marks (some a)) := by
      intro p q hd hb
      have g := ok.2 p q ((dots p).mp hd) ((degrees q) ▸ hb)
      exact ⟨g.1,fun h => g.2 ((port_iff v p q).mp (m.symm ▸ h))⟩
    obtain ⟨q,u,recut,ray⟩ := select_on_cut t (some a) (cut_universe v c)
      ((degrees _).trans leaf) bound (by simpa only [degrees,branchCount] using nine)
    obtain ⟨rows,hs⟩ := ray.track.paint
    have full := c.trans recut
    have r := ready hs (cut_universe v full) (recut.preserves.2 ▸ bound) (recut.preserves.2 ▸ rule)
    obtain ⟨one,safe,⟨read⟩⟩ := finish n T v q u rows full r
    exact design_of_read v full (Nat.zero_lt_of_lt a.val.right.isLt) _ one safe read
  · have empty := Finset.not_nonempty_iff_eq_empty.mp any
    exact ⟨fun _ => .C,fun _ _ => rfl,
      ⟨fun a ha => (Finset.notMem_empty a (empty ▸ ha)).elim,fun _ _ => rfl⟩,edgeless T empty⟩

#print axioms design_of_read
#print axioms nine_of_reads
end SixPair.Planted
