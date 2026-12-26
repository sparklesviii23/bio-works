import WobbleModels.G1FaceIsolation
import WobbleModels.G1ContourRows
import WobbleModels.G1ContourHeight
import Mathlib.Data.Finset.Sort
namespace SixPair.Contour
open RNA BackboneGuard

private theorem index_of_coord {xs : List Site} (h : xs.Pairwise Before)
    {i j : Fin xs.length} (diff : (xs.get i).coord < (xs.get j).coord) : i < j := by
  by_contra! contra
  rcases contra.eq_or_lt with rfl | lt
  · exact (Nat.lt_irrefl _ diff)
  · have hb := h.rel_getElem_of_lt j.isLt i.isLt lt
    change Before (xs.get j) (xs.get i) at hb
    rcases hb with small | ⟨eq,_⟩ <;> omega

private theorem odd_unique {xs : List Site} (h : xs.Pairwise Before)
    {i j : Fin xs.length} (a : (xs.get i).coord = 2*e+1)
    (b : (xs.get j).coord = 2*e+1) : i = j := by
  have wrong {i j : Fin xs.length} (lt : i < j)
      (a : (xs.get i).coord = 2*e+1) (b : (xs.get j).coord = 2*e+1) : False := by
    have hb := h.rel_getElem_of_lt i.isLt j.isLt lt
    change Before (xs.get i) (xs.get j) at hb
    rcases hb with small | ⟨_,v,even⟩ <;> omega
  rcases lt_trichotomy i j with lt | eq | gt
  · exact (wrong lt a b).elim
  · exact eq
  · exact (wrong gt b a).elim

private abbrev full (f r : List Site) := f ++ r.reverse

private def fp (f r : List Site) (i : Fin f.length) : Fin (full f r).length :=
  ⟨i.val,by simp [full]; omega⟩

private def rp (f r : List Site) (j : Fin r.length) : Fin (full f r).length :=
  ⟨f.length + (r.length-1-j.val),by simp [full]; omega⟩

private theorem fget (f r : List Site) (i : Fin f.length) :
    (full f r).get (fp f r i) = f.get i := List.getElem_append_left i.isLt

private theorem rget (f r : List Site) (i : Fin r.length) :
    (full f r).get (rp f r i) = r.get i := by
  simp only [List.get_eq_getElem,full,rp]
  rw [List.getElem_append_right (by omega),List.getElem_reverse]
  congr 1 <;> omega

private theorem onF {f r : List Site} (y : Fin (full f r).length) (h : y.val < f.length) :
    ∃ i, y = fp f r i := ⟨⟨y,h⟩,rfl⟩

private theorem onR {f r : List Site} (y : Fin (full f r).length) (h : f.length ≤ y.val) :
    ∃ i, y = rp f r i := by
  have len := y.isLt
  simp [full] at len
  exact ⟨⟨r.length-1-(y.val-f.length),by omega⟩,Fin.ext (by simp [rp]; omega)⟩

private noncomputable def flatEdges (p : PathHeight) : Finset Nat :=
  (Finset.range p.length).filter (fun i => p.height i = p.height (i+1))

private theorem mem_flat {p : PathHeight} {e} : e ∈ flatEdges p ↔ Flat p e := by
  simp [flatEdges,Flat]

/-- Every horizontal edge has its physical G and C paired in every normal rival
of a normal all-C-dot target on the rendered word. The same chosen sites work
for all rivals, and no eligibility or coordinate hypotheses remain. -/
theorem rendered_geometry {p : PathHeight} (s : Spine p 0) {T : SecondaryStructure s.word.length}
    (nt : Normal (letters s.word) T)
    (dots : ∀ i, ¬ T.positionPaired i → letters s.word i = .C) :
    (∀ e, Flat p e → ∃ (g c : Fin s.word.length),
      (s.word.get g).coord = 2*e+1 ∧ (s.word.get c).coord = 2*e+1 ∧
      s.rows.1.length ≤ g.val ∧ c.val < s.rows.1.length ∧
      ∀ R : SecondaryStructure s.word.length, Normal (letters s.word) R → PositionPartner R g c) ∧
    (∀ (R : SecondaryStructure s.word.length), Normal (letters s.word) R →
      ∀ {x y : Fin s.word.length} {v u : Nat}, PositionPartner R x y →
        (s.word.get x).coord = 2*v → (s.word.get y).coord = 2*u →
        Guarded p v → u ≤ p.length → v = u) := by
  classical
  let f := s.rows.1
  let r := s.rows.2
  obtain ⟨fs,rs⟩ := s.geometry
  let es := flatEdges p
  let edge := es.orderEmbOfFin (k := es.card) rfl
  have good (i) : Flat p (edge i) := mem_flat.mp (es.orderEmbOfFin_mem rfl i)
  have covers (e) (h : Flat p e) : ∃ i, edge i = e :=
    (es.range_orderEmbOfFin rfl ▸ (mem_flat.mpr h : e ∈ es) : e ∈ Set.range edge)
  have chooseSite {xs : List Site} {a : Site} (mem : a ∈ xs) :
      ∃ i : Fin xs.length, xs.get i = a := by
    obtain ⟨i,hi,eq⟩ := List.getElem_of_mem mem
    exact ⟨⟨i,hi⟩,eq⟩
  choose fi hf using fun i => chooseSite (fs.hits _ (Nat.zero_le _) (good i))
  choose ri hr using fun i => chooseSite (rs.hits _ (Nat.zero_le _) (good i))
  let coord := fun (y : Fin s.word.length) => (s.word.get y).coord
  let rows : Rows p es.card s.word.length := {
    cut := f.length
    edge := edge
    fixed := good
    covers := covers
    order := edge.strictMono
    C := fun i => fp f r (fi i)
    G := fun i => rp f r (ri i)
    first := fun i => (fi i).isLt
    last := fun i => Nat.le_add_right _ _
    coord := coord
    atC := fun i => congrArg Site.coord ((fget f r (fi i)).trans (hf i))
    atG := fun i => congrArg Site.coord ((rget f r (ri i)).trans (hr i))
    fwd := by
      intro x y hx hy hc
      obtain ⟨i,rfl⟩ := onF (f := f) (r := r) x hx
      obtain ⟨j,rfl⟩ := onF (f := f) (r := r) y hy
      change ((full f r).get _).coord < ((full f r).get _).coord at hc
      rw [fget,fget] at hc
      exact index_of_coord fs.sorted hc
    rev := by
      intro x y hx hy hc
      obtain ⟨i,rfl⟩ := onR (f := f) (r := r) x hx
      obtain ⟨j,rfl⟩ := onR (f := f) (r := r) y hy
      change ((full f r).get _).coord < ((full f r).get _).coord at hc
      rw [rget,rget] at hc
      have ij : i < j := index_of_coord rs.sorted hc
      change f.length + (r.length-1-j.val) < f.length + (r.length-1-i.val)
      omega
  }
  have physical (y) := s.trace.physical y
  have transfer {y : Fin s.word.length} {v : Nat} (h : FaceClass p v (s.word.get y)) :
      (Guarded p v ∧ siteHeight (letters s.word) y ≠ -vertex p 0 + p.height v) ∨
      (Clear p v ∧ siteHeight (letters s.word) y = -vertex p 0 + p.height v) := by
    have eq := physical y
    rcases h with ⟨guard,diff⟩ | ⟨clear,same⟩
    · exact Or.inl ⟨guard,by unfold vertex at *; omega⟩
    · exact Or.inr ⟨clear,by unfold vertex at *; omega⟩
  have forced := normal_path_forced rows nt dots (-vertex p 0) (by
    intro i
    have tag := (rget f r (ri i)).trans (hr i)
    have base := congrArg Site.base tag
    have level := congrArg Site.level tag
    change (s.word.get (rows.G i)).level = vertex p (edge i) at level
    exact ⟨base,by have := physical (rows.G i); change _ = -vertex p 0 + vertex p (edge i); omega⟩) (by
    intro y hc
    have gap {v} (h : v ≤ p.length ∧ (s.word.get y).coord = 2*v ∧ FaceClass p v (s.word.get y)) :
        ∃ v, rows.coord y = 2*v ∧
          ((Guarded p v ∧ siteHeight (letters s.word) y ≠ -vertex p 0 + p.height v) ∨
          (v ≤ p.length ∧ Clear p v ∧ siteHeight (letters s.word) y = -vertex p 0 + p.height v)) := by
      obtain ⟨bound,eq,rest⟩ := h
      rcases transfer rest with guard | clear
      · exact ⟨v,eq,Or.inl guard⟩
      · exact ⟨v,eq,Or.inr ⟨bound,clear⟩⟩
    by_cases cut : y.val < f.length
    · obtain ⟨i,ei⟩ := onF (f := f) (r := r) y cut
      have tag : s.word.get y = f.get i := ei ▸ fget f r i
      change (s.word.get y).base = .C at hc
      rcases fs.cs _ (List.get_mem _ _) (tag ▸ hc) with ⟨_,e,he,eq⟩ | ⟨v,hv⟩
      · obtain ⟨j,rfl⟩ := covers e he
        have ij : i = fi j := odd_unique fs.sorted eq (congrArg Site.coord (hf j))
        exact Or.inl ⟨j,ei.trans (congrArg (fp f r) ij)⟩
      · exact Or.inr (gap (tag ▸ hv))
    · obtain ⟨i,ei⟩ := onR (f := f) (r := r) y (by omega)
      have tag : s.word.get y = r.get i := ei ▸ rget f r i
      change (s.word.get y).base = .C at hc
      rcases rs.cs _ (List.get_mem _ _) (tag ▸ hc) with ⟨impossible,_⟩ | ⟨v,hv⟩
      · contradiction
      · exact Or.inr (gap (tag ▸ hv)))
  constructor
  · intro e he
    obtain ⟨i,rfl⟩ := covers e he
    exact ⟨rows.G i,rows.C i,rows.atG i,rows.atC i,rows.last i,rows.first i,fun R nr => forced R nr i⟩
  · intro R nr x y v u xy gx gy guard hu
    exact guarded_partners_same_face rows (forced R nr) xy gx gy guard hu

theorem rendered_forces {p : PathHeight} (s : Spine p 0) {T : SecondaryStructure s.word.length}
    (nt : Normal (letters s.word) T)
    (dots : ∀ i, ¬ T.positionPaired i → letters s.word i = .C) :
    ∀ e, Flat p e → ∃ (g c : Fin s.word.length),
      (s.word.get g).coord = 2*e+1 ∧ (s.word.get c).coord = 2*e+1 ∧
      s.rows.1.length ≤ g.val ∧ c.val < s.rows.1.length ∧
      ∀ R : SecondaryStructure s.word.length, Normal (letters s.word) R → PositionPartner R g c := (rendered_geometry s nt dots).1

#print axioms rendered_geometry
#print axioms rendered_forces
end SixPair.Contour
