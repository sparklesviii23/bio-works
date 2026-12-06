import WobbleModels.G1Path
import WobbleModels.G1Contour
namespace SixPair.Contour
open RNA BackbonePath

/-- The order and multiplicity of dots are independent at every child gap. -/
inductive DTree where
  | tip (dots : Nat)
  | one (left : Nat) (a : DTree) (right : Nat)
  | two (left : Nat) (a : DTree) (middle : Nat) (b : DTree) (right : Nat)
  | three (left : Nat) (a : DTree) (m : Nat) (b : DTree) (n : Nat) (c : DTree) (right : Nat)

def DTree.erase : DTree → Tree
  | .tip _ => .tip
  | .one _ a _ => .one a.erase
  | .two _ a _ b _ => .two a.erase b.erase
  | .three _ a _ b _ c _ => .three a.erase b.erase c.erase

def dots : Nat → Side
  | 0 => .nil
  | n+1 => .cat .dot (dots n)

def port : Dir → Port
  | .axial => .axial
  | .c => .cg
  | .g => .gc

private def nuc : Base → Nucleotide
  | .A => .A
  | .U => .U
  | .C => .C
  | .G => .G

private theorem nuc_inj : Function.Injective nuc := by
  intro a b; cases a <;> cases b <;> decide +revert

private theorem ports_wc (up : Bool) (p : Dir) :
    nuc (wc (forward up p)) = (enter up (port p)).comp := by cases up <;> cases p <;> rfl

private theorem ports_fwd (up : Bool) (p : Dir) :
    nuc (forward up p) = enter up (port p) := by cases up <;> cases p <;> rfl

/-- A labeled body for the specified dotted tree. At each internal vertex
the predicate checks the actual RNA ports for collisions, and each
horizontal child has no branch below it. The word inherits its contour
order and every dot multiplicity from the constructor indices. -/
inductive Realizes (up : Bool) : Dir → DTree → Side → Prop where
  | tip : Realizes up p (.tip n) (dots n)
  | one (ok : (enter up (port p)).comp ≠ enter up .axial) (ha : Realizes up .axial a x) :
    Realizes up p (.one l a r) (.cat (dots l) (.cat (.wrap .axial x) (dots r)))
  | two (ok : [(enter up .axial).comp,enter up (port p),enter up (port q)].Nodup)
      (pa : p = .axial ∨ wt a.erase = 0) (pb : q = .axial ∨ wt b.erase = 0)
      (ha : Realizes up p a x) (hb : Realizes up q b y) :
    Realizes up .axial (.two l a m b r)
      (.cat (dots l) (.cat (.wrap (port p) x) (.cat (dots m) (.cat (.wrap (port q) y) (dots r)))))
  | three (ok : [(enter up .axial).comp,enter up (port p),enter up (port q),enter up (port u)].Nodup)
      (pa : p = .axial ∨ wt a.erase = 0) (pb : q = .axial ∨ wt b.erase = 0)
      (pc : u = .axial ∨ wt c.erase = 0)
      (ha : Realizes up p a x) (hb : Realizes up q b y) (hc : Realizes up u c z) :
    Realizes up .axial (.three l a m b n c r)
      (.cat (dots l) (.cat (.wrap (port p) x) (.cat (dots m) (.cat (.wrap (port q) y)
        (.cat (dots n) (.cat (.wrap (port u) z) (dots r)))))))

theorem DTree.realize (t : DTree) (up : Bool) (p : Dir)
    (colored : Colored up p t.erase) : ∃ s, Realizes up p t s := by
  induction t generalizing p with
  | tip => exact ⟨_,.tip⟩
  | one l a r ih =>
    cases colored with
    | one ok ca =>
      obtain ⟨x,hx⟩ := ih _ ca
      refine ⟨_,.one ?_ hx⟩
      intro eq
      apply ok
      apply nuc_inj
      simpa only [ports_wc,ports_fwd,port] using eq
  | two l a m b r ia ib =>
    cases colored with
    | two ok pa pb ca cb =>
      obtain ⟨x,hx⟩ := ia _ ca
      obtain ⟨y,hy⟩ := ib _ cb
      exact ⟨_,.two (by simpa only [List.map_cons,List.map_nil,ports_wc,ports_fwd,port]
                           using ok.map nuc_inj) pa pb hx hy⟩
  | three l a m b n c r ia ib ic =>
    cases colored with
    | three ok pa pb pc ca cb cc =>
      obtain ⟨x,hx⟩ := ia _ ca
      obtain ⟨y,hy⟩ := ib _ cb
      obtain ⟨z,hz⟩ := ic _ cc
      exact ⟨_,.three (by simpa only [List.map_cons,List.map_nil,ports_wc,ports_fwd,port]
                             using ok.map nuc_inj) pa pb pc hx hy hz⟩

theorem DTree.small_side (t : DTree) (up : Bool) (small : wt t.erase ≤ 2) :
    ∃ s, Realizes up .axial t s :=
  t.realize up .axial (color_small up t.erase small _ (fun _ => rfl))

#print axioms DTree.small_side
end SixPair.Contour
