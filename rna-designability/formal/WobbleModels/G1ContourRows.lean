import WobbleModels.G1Contour
namespace SixPair.Contour
open RNA BackboneGuard

def Before (a b : Site) : Prop :=
  a.coord < b.coord ∨ (a.coord = b.coord ∧ ∃ v, a.coord = 2*v)

def marker (back : Bool) : Nucleotide := if back then .G else .C

structure RowSpec (p : PathHeight) (v : Nat) (back : Bool) (xs : List Site) : Prop where
  lower : ∀ a ∈ xs, 2*v ≤ a.coord
  sorted : xs.Pairwise Before
  hits : ∀ e, v ≤ e → Flat p e →
    atom (2*e+1) (vertex p e) (marker back) ∈ xs
  cs : ∀ a ∈ xs, a.base = .C →
    (back = false ∧ ∃ e, Flat p e ∧ a.coord = 2*e+1) ∨
    ∃ u, u ≤ p.length ∧ a.coord = 2*u ∧ FaceClass p u a

private theorem level_sorted {ys : List Site} (levels : ∀ s ∈ ys, s.coord = 2*v) :
    ys.Pairwise Before := by
  apply List.pairwise_iff_getElem.mpr
  intro i j hi hj _
  have a := levels _ (List.getElem_mem hi)
  have b := levels _ (List.getElem_mem hj)
  exact Or.inr ⟨a.trans b.symm, v, a⟩

private def View (p : PathHeight) (v : Nat) (ys : List Site) :=
  ∀ s ∈ ys, s.coord = 2*v ∧ (s.base = .C → FaceClass p v s)

private theorem tip_spec {p : PathHeight} {back : Bool} {ys : List Site}
    (hv : View p p.length ys) : RowSpec p p.length back ys where
  lower := fun a ha => (hv a ha).1.ge
  sorted := level_sorted fun a ha => (hv a ha).1
  hits := fun _ he flat => False.elim (Nat.not_lt_of_ge he flat.1)
  cs := fun a ha h => Or.inr ⟨_,Nat.le_refl _,(hv a ha).1,(hv a ha).2 h⟩

private def edgeSite (p : PathHeight) (v : Nat) (flat back : Bool) :=
  if back then atom (2*v+1) (vertex p (v+1)) (Nucleotide.comp (go flat))
  else atom (2*v+1) (vertex p v) (go flat)

private theorem edge_spec {p : PathHeight} {v} (bound : v < p.length)
    (flat back : Bool) (rise : p.height (v+1) = p.height v + if flat then 0 else 1)
    {ys zs : List Site} (g : View p v ys) (t : RowSpec p (v+1) back zs) :
    RowSpec p v back (ys ++ edgeSite p v flat back :: zs) := by
  let a := edgeSite p v flat back
  have coord : a.coord = 2*v+1 := by cases back <;> rfl
  change RowSpec p v back (ys ++ a :: zs)
  constructor
  · intro s hs
    rcases List.mem_append.mp hs with hy | hz
    · exact (g _ hy).1.ge
    · rcases List.mem_cons.mp hz with rfl | hz
      · omega
      · have := t.lower _ hz; omega
  · refine List.pairwise_append.mpr ⟨level_sorted (fun s hs => (g s hs).1),
      List.pairwise_cons.mpr ⟨?_,t.sorted⟩,?_⟩
    · intro s hs
      have := t.lower s hs
      exact Or.inl (by omega)
    · intro x hx y hy
      have xeq := (g x hx).1
      rcases List.mem_cons.mp hy with rfl | hy
      · exact Or.inl (by omega)
      · have := t.lower y hy; exact Or.inl (by omega)
  · intro e he hf
    apply List.mem_append_right
    by_cases h : v = e
    · subst e
      have eq := hf.2
      have f : flat = true := by cases flat <;> simp_all
      subst flat
      apply List.mem_cons.mpr
      left
      cases back <;> simp [a,edgeSite,marker,go,vertex,eq,Nucleotide.comp]
    · exact List.mem_cons_of_mem _ (t.hits _ (by omega) hf)
  · intro s hs hc
    rcases List.mem_append.mp hs with hy | hz
    · exact Or.inr ⟨_,bound.le,(g _ hy).1,(g _ hy).2 hc⟩
    · rcases List.mem_cons.mp hz with rfl | hz
      · cases flat <;> cases back <;> simp_all [a,edgeSite,go,atom,Nucleotide.comp]
        exact Or.inl ⟨bound,rise.symm⟩
      · exact t.cs _ hz hc

theorem Spine.geometry {p v} (s : Spine p v) :
    RowSpec p v false s.rows.1 ∧ RowSpec p v true s.rows.2 := by
  induction s with
  | tip f r =>
    exact ⟨tip_spec f.sites,tip_spec (fun a ha => r.sites a (List.mem_reverse.mp ha))⟩
  | edge v hv flat rise f r t ih =>
    exact ⟨edge_spec hv flat false rise f.sites ih.1,
      edge_spec hv flat true rise (fun a ha => r.sites a (List.mem_reverse.mp ha)) ih.2⟩

end SixPair.Contour
