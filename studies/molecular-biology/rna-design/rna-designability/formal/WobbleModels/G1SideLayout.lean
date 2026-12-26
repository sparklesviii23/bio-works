import WobbleModels.G1SideCells
namespace SixPair.Lateral
open RNA Contour
variable {up : Bool}


/-- Absolute index within a consecutive copy of a site list. -/
def At (xs : List Site) (o j : Nat) (s : Site) : Prop :=
  ∃ i : Fin xs.length, o + i.val = j ∧ xs.get i = s

theorem at_one {a : Site} : At [a] o j s ↔ o = j ∧ a = s := by
  constructor
  · rintro ⟨i,hi,eq⟩
    have iz : i.val = 0 := by have := i.isLt; change i.val < 1 at this; omega
    obtain rfl : i = ⟨0,by simp⟩ := Fin.ext iz
    exact ⟨by simpa using hi,eq⟩
  · rintro ⟨rfl,rfl⟩; exact ⟨⟨0,by simp⟩,rfl,rfl⟩

theorem at_cat {xs ys : List Site} :
    At (xs++ys) o j s ↔ At xs o j s ∨ At ys (o+xs.length) j s := by
  constructor
  · rintro ⟨i,eq,h⟩
    by_cases small : i.val < xs.length
    · exact Or.inl ⟨⟨i,small⟩,eq,(List.getElem_append_left small).symm.trans h⟩
    · have len := i.isLt
      simp only [List.length_append] at len
      exact Or.inr ⟨⟨i.val-xs.length,by omega⟩,by change o+xs.length+(i.val-xs.length)=j; omega,
        (List.getElem_append_right (Nat.le_of_not_gt small)).symm.trans h⟩
  · rintro (⟨i,rfl,rfl⟩ | ⟨i,rfl,rfl⟩)
    · exact ⟨⟨i,by simp; omega⟩,rfl,List.getElem_append_left i.isLt⟩
    · let j : Fin (xs++ys).length := ⟨xs.length+i,by simp⟩
      refine ⟨j,by simp [j,Nat.add_assoc],?_⟩
      simp [j,List.get_eq_getElem,List.getElem_append_right]

structure Place where
  start : Nat
  cell : Cell

def Place.stop (p : Place) (up : Bool) (h : Int) (x : Nat) :=
  p.start + (p.cell.word up h x).length

def layout (up : Bool) (h : Int) (x : Nat) : Nat → List Cell → List Place
  | _,[] => []
  | o,c::cs => ⟨o,c⟩ :: layout up h x (o+(c.word up h x).length) cs

theorem At.locate {cs : List Cell} : At (emit up h x cs) o j s ↔
    ∃ p ∈ layout up h x o cs, At (p.cell.word up h x) p.start j s := by
  induction cs generalizing o with
  | nil =>
    constructor
    · rintro ⟨i,_,_⟩; exact Fin.elim0 i
    · simp [layout]
  | cons c cs ih =>
    change At (c.word up h x ++ emit up h x cs) o j s ↔ _
    rw [at_cat,ih]
    simp [layout]

theorem layout_cells (cs : List Cell) (up : Bool) (h : Int) (x o : Nat) :
    (layout up h x o cs).map Place.cell = cs := by
  induction cs generalizing o <;> simp_all [layout]

private theorem starts_after {cs : List Cell} {p : Place} (m : p ∈ layout up h x o cs) : o ≤ p.start := by
  induction cs generalizing o with
  | nil => simp [layout] at m
  | cons c cs ih =>
    rcases List.mem_cons.mp m with rfl | m
    · exact Nat.le_refl _
    · exact (Nat.le_add_right _ _).trans (ih m)

theorem ordered_places (cs : List Cell) (up : Bool) (h : Int) (x o : Nat) :
    (layout up h x o cs).Pairwise (fun a b => a.stop up h x ≤ b.start) := by
  induction cs generalizing o with
  | nil => exact .nil
  | cons c cs ih => exact List.pairwise_cons.mpr ⟨fun _ m => starts_after m,ih _⟩

private theorem compare_places {xs : List Place} {rel : Place → Place → Prop}
    (ordered : xs.Pairwise rel) {a b : Place} (ha : a ∈ xs) (hb : b ∈ xs) :
    a = b ∨ rel a b ∨ rel b a := by
  induction xs with
  | nil => simp at ha
  | cons p ps ih =>
    obtain ⟨before,rest⟩ := List.pairwise_cons.mp ordered
    rcases List.mem_cons.mp ha with eq | ha'
    · subst a
      rcases List.mem_cons.mp hb with eq | hb'
      · exact Or.inl eq.symm
      · exact Or.inr (Or.inl (before _ hb'))
    · rcases List.mem_cons.mp hb with eq | hb'
      · subst b; exact Or.inr (Or.inr (before _ ha'))
      · exact ih rest ha' hb'

def guardAt (o d : Nat) (b : Bool) (xs : List Site) : Guard := ⟨o,o+xs.length+1,d,b⟩

def Place.maybe (p : Place) : Option Guard := match p.cell with
  | .hair d b xs => some (guardAt p.start d b xs)
  | _ => none

theorem guard_mem {ps : List Place} {a : Guard} :
    a ∈ ps.filterMap Place.maybe ↔
    ∃ o d b xs, (⟨o,.hair d b xs⟩ : Place) ∈ ps ∧ a = guardAt o d b xs := by
  rw [List.mem_filterMap]
  constructor
  · rintro ⟨⟨o,c⟩,m,eq⟩
    cases c with
    | au | dot => contradiction
    | hair d b xs =>
      exact ⟨_,_,_,_,m,(Option.some.inj eq).symm⟩
  · rintro ⟨o,d,b,xs,m,rfl⟩; exact ⟨_,m,rfl⟩

private theorem role_compare {cs : List Cell} (ord : cs.Pairwise Apart)
    {a b : Place} (ha : a ∈ layout up h x o cs) (hb : b ∈ layout up h x o cs) :
    a = b ∨ Apart a.cell b.cell ∨ Apart b.cell a.cell := by
  apply compare_places _ ha hb
  have H := layout_cells cs up h x o
  rw [← H,List.pairwise_map] at ord
  exact ord

theorem layout_order {cs : List Cell} (ord : cs.Pairwise Apart) (up : Bool) (h : Int) (x o : Nat) :
    OrderOK ((layout up h x o cs).filterMap Place.maybe) := by
  constructor
  · intro a ha
    obtain ⟨_,_,_,_,_,rfl⟩ := guard_mem.mp ha
    simp [guardAt]
  · intro a ha b hb ne
    obtain ⟨oa,da,ba,xa,ma,rfl⟩ := guard_mem.mp ha
    obtain ⟨ob,db,bb,xb,mb,rfl⟩ := guard_mem.mp hb
    rcases compare_places (ordered_places cs up h x o) ma mb with eq | ab | ba'
    · exact (ne (Option.some.inj (congrArg Place.maybe eq))).elim
    · left; simp [guardAt,Place.stop,Cell.word] at *; omega
    · right; simp [guardAt,Place.stop,Cell.word] at *; omega
  · intro a ha b hb depth dir
    obtain ⟨oa,da,ba,xa,ma,rfl⟩ := guard_mem.mp ha
    obtain ⟨ob,db,bb,xb,mb,rfl⟩ := guard_mem.mp hb
    change da = db at depth; change ba = bb at dir; subst db; subst bb
    rcases role_compare ord ma mb with eq | dif | dif
    · exact Option.some.inj (congrArg Place.maybe eq)
    · simp [Apart,Cell.d,Cell.role,different] at dif
    · simp [Apart,Cell.d,Cell.role,different] at dif

theorem dot_excludes_guard {cs : List Cell} (ord : cs.Pairwise Apart)
    (m : (⟨k,.dot d⟩ : Place) ∈ layout up h x o cs)
    (ga : a ∈ (layout up h x o cs).filterMap Place.maybe) : d ≠ a.depth := by
  obtain ⟨og,dg,b,xs,mh,rfl⟩ := guard_mem.mp ga
  rcases role_compare ord m mh with eq | dif | dif
  · cases eq
  · simpa [Apart,Cell.d,Cell.role,different,guardAt] using dif
  · exact Ne.symm (by simpa [Apart,Cell.d,Cell.role,different,guardAt] using dif)

end SixPair.Lateral
