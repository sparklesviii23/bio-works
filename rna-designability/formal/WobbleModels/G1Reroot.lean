import Mathlib.Data.List.Rotate
import Mathlib.Data.Multiset.OrderedMonoid
namespace SixPair.Plane
variable {V S : Type}

/-- An ordered face boundary with site labels, child face identities and both edge incidences. -/
inductive Grove (V S : Type) where
  | nil
  | dot (site : S) (next : Grove V S)
  | edge (child : V) (left right : S) (inside next : Grove V S)

namespace Grove
def cat : Grove V S → Grove V S → Grove V S
  | .nil,t => t
  | .dot i s,t => .dot i (s.cat t)
  | .edge q l r b s,t => .edge q l r b (s.cat t)

@[simp] theorem cat_nil (s : Grove V S) : s.cat .nil = s := by
  induction s <;> simp [cat, *]

theorem cat_assoc (a b c : Grove V S) : (a.cat b).cat c = a.cat (b.cat c) := by
  induction a <;> simp [cat, *]

def trace : Grove V S → List S
  | .nil => []
  | .dot i t => i :: t.trace
  | .edge _ i j b t => i :: b.trace ++ j :: t.trace

@[simp] theorem trace_cat (a b : Grove V S) : (a.cat b).trace = a.trace ++ b.trace := by
  induction a <;> simp [cat,trace,List.append_assoc, *]

inductive Mark (V S : Type) where
  | dot (face : V) (site : S)
  | port (face : V) (site : S) (other : V) (opposite : S)

def marks (p : V) : Grove V S → Multiset (Mark V S)
  | .nil => 0
  | .dot i t => {Mark.dot p i} + t.marks p
  | .edge q i j b t => {Mark.port p i q j} + {Mark.port q j p i} + b.marks q + t.marks p

@[simp] theorem marks_cat (p : V) (a b : Grove V S) :
    (a.cat b).marks p = a.marks p + b.marks p := by
  induction a <;> simp [cat,marks,add_assoc, *]

def move (p : V) (l r : S) (before inside after : Grove V S) :=
  inside.cat (.edge p r l (after.cat before) .nil)

theorem cut_trace (p q : V) (l r : S) (before inside after : Grove V S) :
    List.IsRotated (before.cat (.edge q l r inside after)).trace
      (move p l r before inside after).trace := by
  simpa [move,trace,List.append_assoc] using
    (List.isRotated_append (l := before.trace ++ [l]) (l' := inside.trace ++ r :: after.trace))

theorem cut_marks (p q : V) (l r : S) (before inside after : Grove V S) :
    (before.cat (.edge q l r inside after)).marks p =
      (move p l r before inside after).marks q := by
  simp only [move,marks_cat,marks,add_zero]
  ac_rfl

/-- A cut identifies a new exterior face with a finite succession of edge crossings. -/
inductive Cut : V → Grove V S → V → Grove V S → Prop where
  | refl (p s) : Cut p s p s
  | cross (p q : V) (l r : S) (before inside after : Grove V S) :
      Cut p (before.cat (.edge q l r inside after)) q (move p l r before inside after)
  | trans : Cut p s q t → Cut q t v u → Cut p s v u

theorem Cut.preserves {p q : V} {s t : Grove V S} (c : Cut p s q t) :
    List.IsRotated s.trace t.trace ∧ s.marks p = t.marks q := by
  induction c with
  | refl => exact ⟨List.IsRotated.refl _,rfl⟩
  | cross => exact ⟨cut_trace ..,cut_marks ..⟩
  | trans _ _ a b => exact ⟨a.1.trans b.1,a.2.trans b.2⟩

/-- Original nonroot faces are identified by their incoming edge. -/
def occurs (v : V) : Grove V S → Prop
  | .nil => False
  | .dot _ t => occurs v t
  | .edge q _ _ b t => v = q ∨ occurs v b ∨ occurs v t

theorem expose {v : V} (t : Grove V S) (h : occurs v t)
    (p : V) (before after : Grove V S) : ∃ newRoot, Cut p (before.cat (t.cat after)) v newRoot := by
  induction t generalizing p before after with
  | nil => exact h.elim
  | dot i t ih =>
    simpa [cat_assoc,cat] using ih h p (before.cat (.dot i .nil)) after
  | edge q l r b t ib it =>
    rcases h with rfl | hb | ht
    · exact ⟨_,Cut.cross p v l r before b (t.cat after)⟩
    · obtain ⟨u,cut⟩ := ib hb q .nil (.edge p r l ((t.cat after).cat before) .nil)
      exact ⟨u,(Cut.cross p q l r before b (t.cat after)).trans cut⟩
    · simpa [cat_assoc,cat] using it ht p (before.cat (.edge q l r b .nil)) after

theorem reroot {v : V} (p : V) (s : Grove V S) (h : occurs v s) :
    ∃ t, Cut p s v t ∧ List.IsRotated s.trace t.trace ∧ s.marks p = t.marks v := by
  obtain ⟨t,c⟩ := expose s h p .nil .nil
  exact ⟨t,by simpa [cat] using c,by simpa [cat] using c.preserves⟩

#print axioms reroot
end Grove
end SixPair.Plane
