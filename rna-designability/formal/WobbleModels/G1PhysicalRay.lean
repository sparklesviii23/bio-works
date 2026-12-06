import WobbleModels.G1PathTurn
namespace SixPair.Planted
open Plane Plane.Grove Contour BackbonePath
variable {V S : Type}

@[simp] theorem dotRow_cat (ds : List S) (b t : Grove V S) :
    (dotRow ds b).cat t = dotRow ds (b.cat t) := by
  induction ds <;> simp [dotRow,cat, *]

@[simp] theorem dotRow_append (a b : List S) (t : Grove V S) :
    dotRow (a ++ b) t = dotRow a (dotRow b t) := by induction a <;> simp [dotRow, *]

private theorem emptyRow {t : Grove V S} (v : Rows t []) : ∃ ds, t = dotRow ds .nil := by
  generalize eq : ([] : List Tree) = ks at v
  induction v with
  | nil => exact ⟨[],rfl⟩
  | dot i _ ih =>
    obtain ⟨s,rfl⟩ := ih eq
    exact ⟨i :: s,rfl⟩
  | edge => simp at eq

def HasRay (t : Grove V S) := ∃ (x y : List S) (a : Child V S) (d : DTree),
  t = dotRow x (a.wrap (dotRow y .nil)) ∧ View a.body d ∧ Ray d.erase

def Reaches (p : V) (t : Grove V S) := ∃ q u, Cut p t q u ∧ HasRay u

private theorem earlier {p q : V} {s t : Grove V S} (h : Cut p s q t) (r : Reaches q t) :
    Reaches p s := by
  obtain ⟨v,u,c,hr⟩ := r
  exact ⟨v,u,h.trans c,hr⟩

/-- Crossing one physical edge carries the old exterior into its correct position
between the following and preceding siblings. -/
theorem advance (p : V) (back : Child V S) {body : Grove V S} {d out : DTree}
    (v : View body d) (vb : View back.body out) {ls rs : List Tree} {c : Tree}
    (h : children d.erase = ls ++ c :: rs) :
    ∃ (a rev : Child V S) (di de : DTree),
      Cut p (body.cat (back.wrap .nil)) a.face (a.body.cat (rev.wrap .nil)) ∧
      View a.body di ∧ di.erase = c ∧ View rev.body de ∧
      children de.erase = rs ++ out.erase :: ls := by
  obtain ⟨pre,post,a,child,rfl,left,right,va,ec⟩ := v.rows.focus h
  let rev : Child V S := ⟨p,a.right,a.left,post.cat (back.wrap pre)⟩
  have row : Rows rev.body (rs ++ out.erase :: ls) := right.cat (.edge back vb left)
  have max : (children d.erase).length ≤ 3 := by cases d <;> simp [DTree.erase,children]
  have cap : (rs ++ out.erase :: ls).length ≤ 3 := by simp [h] at max ⊢; omega
  obtain ⟨de,vr,eq⟩ := row.build cap
  refine ⟨a,rev,child,de,?_,va,ec,vr,eq⟩
  simpa [cat_assoc,Child.wrap,cat,move,rev] using
    (Cut.cross p a.face a.left a.right pre a.body (post.cat (back.wrap .nil)))

private theorem walk_ray (p : V) (back : Child V S) {body : Grove V S} {d out : DTree}
    (v : View body d) (vb : View back.body out) (ray : Ray d.erase) (reverseRay : Ray out.erase) :
    Reaches p (body.cat (back.wrap .nil)) := by
  rcases ray_choice ray with tip | ⟨ls,c,rs,h,rc,sm⟩
  · obtain ⟨ds,rfl⟩ := emptyRow (by simpa [tip,children] using v.rows)
    exact ⟨p,_,.refl _ _,ds,[],back,out,by simp [dotRow,cat],vb,reverseRay⟩
  · obtain ⟨a,rev,di,de,cut,vi,ec,ve,ee⟩ := advance p back v vb h
    have small : Light (rs ++ ls) := by
      intro x m; apply sm x; simpa only [List.mem_append,or_comm] using m
    have next := ray_slice ee reverseRay small
    have order := child_decreases (t := d.erase) (c := c) (by rw [h]; simp)
    exact earlier cut (walk_ray a.face rev vi ve (ec ▸ rc) next)
termination_by sizeOf d.erase
decreasing_by simpa only [ec] using order

private theorem walk_inside (p : V) (back : Child V S) {body : Grove V S} {d out : DTree}
    (v : View body d) (vb : View back.body out) (ins : Inside (wt out.erase) d.erase) :
    Reaches p (body.cat (back.wrap .nil)) := by
  obtain ⟨ls,c,rs,h,choice⟩ := turn_choice ins
  obtain ⟨a,rev,di,de,cut,vi,ec,ve,ee⟩ := advance p back v vb h
  have order := child_decreases (t := d.erase) (c := c) (by rw [h]; simp)
  apply earlier cut
  rcases choice with down | ⟨ray,reverse⟩
  · have w := (weight_children de.erase).trans (congrArg nodeWeight ee)
    exact walk_inside a.face rev vi ve (by rwa [w,ec])
  · exact walk_ray a.face rev vi ve (ec ▸ ray) (reverse _ ee)
termination_by sizeOf d.erase
decreasing_by simpa only [ec] using order

theorem physical_ray (p : V) (x y : List S) (a : Child V S) {d : DTree}
    (v : View a.body d) (path : Ray d.erase ∨ Inside 0 d.erase) :
    Reaches p (dotRow x (a.wrap (dotRow y .nil))) := by
  rcases path with r | inside
  · exact ⟨p,_,.refl _ _,x,y,a,d,rfl,v,r⟩
  · let back : Child V S := ⟨p,a.right,a.left,dotRow (y ++ x) .nil⟩
    have moveTo : Cut p (dotRow x (a.wrap (dotRow y .nil))) a.face
        (a.body.cat (back.wrap .nil)) := by
      simpa [back,Child.wrap,move,cat] using
        (Cut.cross p a.face a.left a.right (dotRow x .nil) a.body (dotRow y .nil))
    exact earlier moveTo (walk_inside a.face back v (View.tip (y ++ x)) inside)

#print axioms advance
#print axioms physical_ray
end SixPair.Planted
