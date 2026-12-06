import WobbleModels.G1PlantedBudget
namespace SixPair.Planted
open RNA Plane Plane.Grove NativeFaces Contour BackbonePath
variable {V S : Type}

def dotRow : List S → Grove V S → Grove V S
  | [],t => t
  | i :: is,t => .dot i (dotRow is t)

structure Child (V S : Type) where
  face : V
  left : S
  right : S
  body : Grove V S

def Child.wrap (c : Child V S) (t : Grove V S) := Grove.edge c.face c.left c.right c.body t

/-- Explicit inverse view of the DTree on the original labelled boundary. -/
inductive View : Grove V S → DTree → Prop where
  | tip (x : List S) : View (dotRow x .nil) (.tip x.length)
  | one (x y : List S) (a : Child V S) {da : DTree} : View a.body da →
      View (dotRow x (a.wrap (dotRow y .nil))) (.one x.length da y.length)
  | two (x y z : List S) (a b : Child V S) {da db : DTree} : View a.body da → View b.body db →
      View (dotRow x (a.wrap (dotRow y (b.wrap (dotRow z .nil)))))
        (.two x.length da y.length db z.length)
  | three (x y z w : List S) (a b c : Child V S) {da db dc : DTree} :
      View a.body da → View b.body db → View c.body dc →
      View (dotRow x (a.wrap (dotRow y (b.wrap (dotRow z (c.wrap (dotRow w .nil)))))))
        (.three x.length da y.length db z.length dc w.length)

private theorem extend_dot {t : Grove V S} {d : DTree} (v : View t d) (i : S) :
    View (.dot i t) (bump d) := by
  cases v with
  | tip x => exact .tip (i :: x)
  | one x y a h => exact .one (i :: x) y a h
  | two x y z a b ha hb => exact .two (i :: x) y z a b ha hb
  | three x y z w a b c ha hb hc => exact .three (i :: x) y z w a b c ha hb hc

private theorem extend_edge (a : Child V S) {t : Grove V S} {d e f : DTree}
    (v : View a.body d) (next : View t e) (add : Prepend d e f) : View (a.wrap t) f := by
  cases next with
  | tip x => cases add; exact .one [] x a v
  | one x y b hb => cases add; exact .two [] x y a b v hb
  | two x y z b c hb hc => cases add; exact .three [] x y z a b c v hb hc
  | three => cases add

theorem Encodes.view {t : Grove V S} {d : DTree} (e : Encodes t d) : View t d := by
  induction e with
  | nil => exact .tip []
  | dot i _ ih => exact extend_dot ih i
  | edge q l r _ _ add ib it => exact extend_edge ⟨q,l,r,_⟩ ib it add

private theorem empty_marks (xs : List Nat) (p : Face T) :
    ¬ ∃ i j q, Mark.port p i q j ∈ (dotRow xs (.nil : Boundary T)).marks p := by
  induction xs with
  | nil => simp [dotRow,marks]
  | cons i xs ih =>
    simpa [dotRow,marks] using ih

theorem planted_path (t : Boundary T) (p : Face T)
    (inventory : {p} + t.vertices = (Finset.univ : Finset (Face T)).val)
    (leaf : degree (t.marks p) p = 1) (quartic : ∀ q, degree (t.marks p) q ≤ 4)
    (nine : (Finset.univ.filter (fun q => 3 ≤ degree (t.marks p) q)).card ≤ 9) :
    ∃ (x y : List Nat) (a : Child (Face T) Nat) (d : DTree),
      t = dotRow x (a.wrap (dotRow y .nil)) ∧ View a.body d ∧ wt d.erase ≤ 9 ∧
        (Ray d.erase ∨ Inside 0 d.erase) := by
  classical
  obtain ⟨d,e,one,w,_⟩ := native_path t p inventory leaf quartic nine
  cases e.view with
  | tip x =>
    have none : ∀ q, ¬ neighbors ((dotRow x (.nil : Boundary T)).marks p) p q := by
      rintro q ⟨i,j,h⟩
      exact empty_marks x p ⟨i,j,q,h⟩
    simp [degree,none] at leaf
  | one x y a v =>
    exact ⟨x,y,a,_,rfl,v,w,backbone_nine _ w⟩
  | two => simp [rank] at one
  | three => simp [rank] at one

#print axioms planted_path
end SixPair.Planted
