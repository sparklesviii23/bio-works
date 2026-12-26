import WobbleModels.G1RowHeight
namespace SixPair.Contour
open RNA BackboneGuard

structure Site where
  base : Nucleotide
  level : Int
  coord : Nat
  deriving DecidableEq

def step : Nucleotide → Int
  | .U => 1
  | .A => -1
  | _ => 0

/-- Each label records the height just before its nucleotide is consumed. -/
inductive Trace : Int → List Site → Int → Prop where
  | nil : Trace h [] h
  | cons {xs : List Site} : Trace (s.level + step s.base) xs h → Trace s.level (s :: xs) h

theorem Trace.append {xs ys : List Site} (hx : Trace a xs b) (hy : Trace b ys c) : Trace a (xs ++ ys) c := by
  induction hx with
  | nil => exact hy
  | cons _ ih => exact .cons (ih hy)

def atom (v : Nat) (h : Int) (b : Nucleotide) : Site := ⟨b,h,v⟩

theorem atomTrace (v : Nat) (h : Int) (b : Nucleotide) :
    Trace h [atom v h b] (h + step b) := .cons (s := atom v h b) .nil

/-- Relative outward direction. Both horizontal orientations are admitted. -/
inductive Port where | axial | cg | gc deriving DecidableEq

def enter (up : Bool) : Port → Nucleotide
  | .axial => if up then .U else .A
  | .cg => .C
  | .gc => .G

def stride (up : Bool) (d : Port) := step (enter up d)

def beyond (up : Bool) (a b : Int) : Prop := if up then a ≤ b else b ≤ a

/-- A side contour allows arbitrary ordered dots, sibling components and WC
wrappings. The common sign is retained through every horizontal guard. -/
inductive Side where
  | nil
  | dot
  | cat (a b : Side)
  | wrap (d : Port) (a : Side)

def Side.render (up : Bool) (x : Nat) (h : Int) : Side → List Site
  | .nil => []
  | .dot => [atom x h .C]
  | .cat a b => a.render up x h ++ b.render up x h
  | .wrap d a =>
    let k := h + stride up d
    [atom x h (enter up d)] ++ a.render up x k ++ [atom x k (Nucleotide.comp (enter up d))]

theorem Side.trace (a : Side) (up : Bool) (x : Nat) (h : Int) :
    Trace h (a.render up x h) h := by
  induction a generalizing h with
  | nil => exact .nil
  | dot => simpa [render,step] using atomTrace x h .C
  | cat _ _ ia ib => exact (ia _).append (ib _)
  | wrap d a ih =>
    have inv : h + stride up d + step (Nucleotide.comp (enter up d)) = h := by
      cases up <;> cases d <;> simp [stride,enter,step,Nucleotide.comp]
    have last := atomTrace x (h + stride up d) (Nucleotide.comp (enter up d))
    rw [inv] at last
    exact ((atomTrace x h _).append (ih _)).append last

theorem Side.bound (a : Side) (up : Bool) (x : Nat) (h : Int) :
    ∀ s ∈ a.render up x h, s.coord = x ∧ beyond up h s.level := by
  induction a generalizing h with
  | nil => simp [render]
  | dot => simp [render,atom,beyond]
  | cat _ _ ia ib =>
    intro s hs
    rcases List.mem_append.mp hs with ha | hb
    · exact ia _ _ ha
    · exact ib _ _ hb
  | wrap d a ih =>
    intro s hs
    simp only [render,List.singleton_append,List.mem_append,List.mem_cons,
      List.not_mem_nil,or_false] at hs
    rcases hs with (rfl | hs) | rfl
    · simp [atom,beyond]
    · obtain ⟨eq,hb⟩ := ih _ _ hs
      refine ⟨eq,?_⟩
      cases up <;> cases d <;> simp [beyond,stride,step,enter] at hb ⊢ <;> omega
    · cases up <;> cases d <;> simp [atom,beyond,stride,enter,step]

def vertex (p : PathHeight) (v : Nat) : Int := p.height v

/-- An arbitrary sequence of gap occupants on a path face. The entering AU
edge of a side is explicit even if the subtree inside it is empty. -/
inductive Gap (p : PathHeight) (v : Nat) : Type where
  | nil
  | dot (clear : Clear p v) (tail : Gap p v)
  | side (guard : Guarded p v) (up : Bool) (body : Side) (tail : Gap p v)

def Gap.render {p v} : Gap p v → List Site
  | .nil => []
  | .dot _ tail => atom (2*v) (vertex p v) .C :: tail.render
  | .side _ up body tail =>
    (Side.wrap .axial body).render up (2*v) (vertex p v) ++ tail.render

theorem Gap.trace {p v} (g : Gap p v) : Trace (vertex p v) g.render (vertex p v) := by
  induction g with
  | nil => exact .nil
  | dot c t ih => exact (atomTrace _ _ .C).append (by simpa [step] using ih)
  | side _ up body t ih => exact (Side.trace _ _ _ _).append ih

def FaceClass (p : PathHeight) (v : Nat) (s : Site) : Prop :=
  (Guarded p v ∧ s.level ≠ vertex p v) ∨ (Clear p v ∧ s.level = vertex p v)

theorem Gap.sites {p v} (g : Gap p v) :
    ∀ s ∈ g.render, s.coord = 2*v ∧ (s.base = .C → FaceClass p v s) := by
  induction g with
  | nil => simp [render]
  | dot clear _ ih =>
    intro s hs
    rcases List.mem_cons.mp hs with rfl | ht
    · exact ⟨rfl,fun _ => Or.inr ⟨clear,rfl⟩⟩
    · exact ih _ ht
  | side guard up body tail ih =>
    intro s hs
    rcases List.mem_append.mp hs with hs | ht
    · refine ⟨(Side.bound _ _ _ _ s hs).1,?_⟩
      simp only [Side.render,List.singleton_append,List.mem_append,List.mem_cons,
        List.not_mem_nil,or_false] at hs
      rcases hs with (rfl | hb) | rfl
      · cases up <;> simp [atom,enter]
      · have hb' := (Side.bound _ _ _ _ s hb).2
        intro _
        exact Or.inl ⟨guard,by cases up <;> simp_all [beyond,stride,enter,step] <;> omega⟩
      · cases up <;> simp [atom,enter,Nucleotide.comp]
    · exact ih _ ht

/-- Store both rows in increasing path-coordinate order. The physical word
reads the second row in reverse. Each edge carries the verified height change. -/
inductive Spine (p : PathHeight) : Nat → Type where
  | tip (f r : Gap p p.length) : Spine p p.length
  | edge (v : Nat) (hv : v < p.length) (flat : Bool)
      (rise : p.height (v+1) = p.height v + if flat then 0 else 1)
      (f r : Gap p v) (tail : Spine p (v+1)) : Spine p v

def go (flat : Bool) : Nucleotide := if flat then .C else .U

def Spine.rows {p v} : Spine p v → List Site × List Site
  | .tip f r => (f.render,r.render.reverse)
  | .edge v _ flat _ f r t =>
    let a := atom (2*v+1) (vertex p v) (go flat)
    let b := atom (2*v+1) (vertex p (v+1)) (Nucleotide.comp (go flat))
    (f.render ++ a :: t.rows.1, r.render.reverse ++ b :: t.rows.2)

def Spine.word {p v} (s : Spine p v) := s.rows.1 ++ s.rows.2.reverse

theorem Spine.trace {p v} (s : Spine p v) : Trace (vertex p v) s.word (vertex p v) := by
  induction s with
  | tip f r => simpa [word,rows] using f.trace.append r.trace
  | edge v _ flat rise f r t ih =>
    have up : vertex p v + step (go flat) = vertex p (v+1) := by
      cases flat <;> simp_all [vertex,go,step]
    have dn : vertex p (v+1) + step (Nucleotide.comp (go flat)) = vertex p v := by
      cases flat <;> simp_all [vertex,go,step,Nucleotide.comp]
    have a := (atomTrace (2*v+1) (vertex p v) (go flat))
    have b := (atomTrace (2*v+1) (vertex p (v+1)) (Nucleotide.comp (go flat)))
    rw [up] at a
    rw [dn] at b
    simpa [word,rows,List.append_assoc] using (((f.trace.append a).append ih).append b).append r.trace

end SixPair.Contour
