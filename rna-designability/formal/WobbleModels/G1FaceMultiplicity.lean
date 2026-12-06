import WobbleModels.G1NativeCut
namespace SixPair.Plane.Grove
variable {V S : Type}

def vertices : Grove V S → Multiset V
  | .nil => 0
  | .dot _ t => t.vertices
  | .edge q _ _ b t => {q} + (b.vertices + t.vertices)

@[simp] theorem vertices_cat (a b : Grove V S) :
    (a.cat b).vertices = a.vertices + b.vertices := by
  induction a <;> simp [cat,vertices,add_assoc, *]

theorem cut_vertices {p q : V} {s t : Grove V S} (c : Cut p s q t) :
    {p} + s.vertices = {q} + t.vertices := by
  induction c with
  | refl => rfl
  | trans _ _ a b => exact a.trans b
  | cross =>
    simp only [vertices_cat,vertices,move,add_zero]
    ac_rfl

theorem mem_vertices (q : V) (s : Grove V S) : q ∈ s.vertices ↔ occurs q s := by
  induction s <;> simp [vertices,occurs, *]
end SixPair.Plane.Grove

namespace SixPair.NativeFaces
open RNA Plane Plane.Grove
variable {n : Nat} {T : SecondaryStructure n}

private theorem no_exterior {p lo hi} (v : Visits T p lo hi) :
    none ∉ v.plane.vertices := by
  induction v <;> simp [Visits.plane,vertices, *]

private theorem located {p lo hi} (v : Visits T p lo hi) {a : PairedNode T}
    (m : some a ∈ v.plane.vertices) : lo ≤ L a ∧ L a < hi := by
  obtain ⟨f,h⟩ := (v.plane_occurs a).mp ((mem_vertices _ _).mp m)
  exact (v.member h).2

theorem Visits.vertices_nodup {p lo hi} (v : Visits T p lo hi) : v.plane.vertices.Nodup := by
  induction v with
  | nil => simp [plane,vertices]
  | dot u site owner next ih => exact ih
  | pair a site owner inside next il ir =>
    simp only [plane,vertices,Multiset.singleton_add,Multiset.nodup_cons,
      Multiset.mem_add,not_or,Multiset.nodup_add]
    refine ⟨⟨fun h => ?_,fun h => ?_⟩,il,ir,Multiset.disjoint_left.mpr ?_⟩
    · have := located inside h; omega
    · have := located next h
      have ord : L a < R a := a.val.ordered
      omega
    · intro q h k
      cases q with
      | none => exact no_exterior inside h
      | some b =>
        have left := located inside h
        have right := located next k
        omega

/-- Each cut face occurs exactly once, including the original exterior after rerooting. -/
theorem cut_universe (v : Visits T none 0 n) {p : PairedOrRootNode T} {t : Grove _ Nat}
    (c : Cut none v.plane p t) :
    {p} + t.vertices = (Finset.univ : Finset (PairedOrRootNode T)).val := by
  rw [← cut_vertices c]
  let faces : Finset (PairedOrRootNode T) :=
    ⟨{none} + v.plane.vertices, by
      rw [Multiset.singleton_add, Multiset.nodup_cons]
      exact ⟨no_exterior v, v.vertices_nodup⟩⟩
  have eq : faces = Finset.univ := by
    apply Finset.eq_univ_of_forall
    intro q
    change q ∈ {none} + v.plane.vertices
    cases q with
    | none => simp
    | some a =>
      apply Multiset.mem_add.mpr
      right
      exact (mem_vertices _ _).mpr ((v.plane_occurs a).mpr ⟨_,(whole_inventory v _ _).mpr rfl⟩)
  exact congrArg Finset.val eq

#print axioms cut_universe
end SixPair.NativeFaces
