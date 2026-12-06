import WobbleModels.G1PlantedView
namespace SixPair.Planted
open Plane Plane.Grove Contour BackbonePath
variable {V S : Type}

def children : Tree → List Tree
  | .tip => []
  | .one a => [a]
  | .two a b => [a,b]
  | .three a b c => [a,b,c]

def load (ks : List Tree) := (ks.map wt).sum
def nodeWeight (ks : List Tree) := (if 2 ≤ ks.length then 1 else 0) + load ks

theorem weight_children (a : Tree) : wt a = nodeWeight (children a) := by
  cases a <;> simp [wt,nodeWeight,load,children] <;> omega

@[simp] theorem load_cat (ls rs : List Tree) : load (ls ++ rs) = load ls + load rs := by
  simp [load]
@[simp] theorem load_cons (a : Tree) (ls : List Tree) : load (a :: ls) = wt a + load ls := rfl

inductive Rows : Grove V S → List Tree → Prop where
  | nil : Rows .nil []
  | dot {t : Grove V S} {ks : List Tree} (i : S) : Rows t ks → Rows (.dot i t) ks
  | edge (a : Child V S) {d : DTree} {t : Grove V S} {ks : List Tree} :
      View a.body d → Rows t ks → Rows (a.wrap t) (d.erase :: ks)

theorem Rows.dots {t : Grove V S} {ks : List Tree} (h : Rows t ks) (ds : List S) :
    Rows (dotRow ds t) ks := by induction ds with | nil => exact h | cons i _ ih => exact .dot i ih

theorem Rows.cat {t u : Grove V S} {ks ms : List Tree} (h : Rows t ks) (g : Rows u ms) :
    Rows (t.cat u) (ks ++ ms) := by
  induction h with
  | nil => exact g
  | dot i _ ih => exact .dot i ih
  | edge a v _ ih => exact .edge a v ih

theorem View.rows {t : Grove V S} {d : DTree} (v : View t d) : Rows t (children d.erase) := by
  cases v with
  | tip x => exact Rows.nil.dots x
  | one x y a h => exact (Rows.edge a h (.dots .nil y)).dots x
  | two x y z a b ha hb => exact (Rows.edge a ha ((Rows.edge b hb (.dots .nil z)).dots y)).dots x
  | three x y z w a b c ha hb hc =>
    exact (Rows.edge a ha ((Rows.edge b hb ((Rows.edge c hc (.dots .nil w)).dots z)).dots y)).dots x

theorem Rows.build {t : Grove V S} {ks : List Tree} (v : Rows t ks) (cap : ks.length ≤ 3) :
    ∃ d, View t d ∧ children d.erase = ks := by
  induction v with
  | nil => exact ⟨_,View.tip [],rfl⟩
  | dot i _ ih =>
    obtain ⟨d,h,eq⟩ := ih cap
    exact ⟨_,extendRow h i,by cases d <;> exact eq⟩
  | @edge a d t ks h _ ih =>
    obtain ⟨e,g,eq⟩ := ih (by simp at cap; omega)
    cases g with
    | tip x => exact ⟨_,View.one [] x a h,by simp_all [DTree.erase,children]⟩
    | one x y b hb => exact ⟨_,View.two [] x y a b h hb,by simp_all [DTree.erase,children]⟩
    | two x y z b c hb hc =>
      exact ⟨_,View.three [] x y z a b c h hb hc,by simp_all [DTree.erase,children]⟩
    | three => subst ks; simp [DTree.erase,children] at cap
where
  extendRow {t : Grove V S} {d : DTree} (v : View t d) (i : S) : View (.dot i t) (bump d) := by
    cases v with
    | tip x => exact .tip (i :: x)
    | one x y a h => exact .one (i :: x) y a h
    | two x y z a b ha hb => exact .two (i :: x) y z a b ha hb
    | three x y z w a b c ha hb hc => exact .three (i :: x) y z w a b c ha hb hc

theorem Rows.focus {t : Grove V S} {ks ls rs : List Tree} {c : Tree}
    (v : Rows t ks) (split : ks = ls ++ c :: rs) :
    ∃ (pre post : Grove V S) (a : Child V S) (d : DTree),
      t = pre.cat (a.wrap post) ∧ Rows pre ls ∧ Rows post rs ∧ View a.body d ∧ d.erase = c := by
  induction v generalizing ls with
  | nil => simp at split
  | dot i _ ih =>
    obtain ⟨pre,post,a,d,rfl,hp,hs,h,e⟩ := ih split
    exact ⟨.dot i pre,post,a,d,rfl,.dot i hp,hs,h,e⟩
  | @edge a d t ks va tail ih =>
    cases ls with
    | nil =>
      simp at split
      exact ⟨.nil,t,a,d,rfl,.nil,split.2 ▸ tail,va,split.1⟩
    | cons head ls =>
      simp only [List.cons_append,List.cons.injEq] at split
      obtain ⟨pre,post,b,e,rfl,hp,hs,h,eq⟩ := ih split.2
      exact ⟨a.wrap pre,post,b,e,rfl,split.1 ▸ Rows.edge a va hp,hs,h,eq⟩

#print axioms Rows.focus
#print axioms Rows.build
end SixPair.Planted
