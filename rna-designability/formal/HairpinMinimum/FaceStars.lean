import HairpinMinimum.MarkedBounds
namespace RNA.Hairpin.Locality
/-- Balanced marked structures. Blocked sites cannot occur in any rival. -/
inductive Forest
  | nil
  | dot (rest : Forest)
  | blocked (rest : Forest)
  | pair (inside rest : Forest)
  deriving DecidableEq, Repr

namespace Forest

def symbols : Forest → List Char
  | .nil => []
  | .dot r => '.' :: r.symbols
  | .blocked r => 'x' :: r.symbols
  | .pair i r => '(' :: i.symbols ++ ')' :: r.symbols

def endpoints : Forest → Nat → List (Nat × Nat)
  | .nil, _ => []
  | .dot r, p | .blocked r, p => endpoints r (p+1)
  | .pair i r, p => (p,p+1+i.symbols.length) ::
      endpoints i (p+1) ++ endpoints r (p+2+i.symbols.length)

def mask (s : Forest) (i : Fin s.symbols.length) := s.symbols[i] == 'x'

def geometry {n} (T : SecondaryStructure n) :=
  T.arcs.image fun a => (a.left.val,a.right.val)

theorem geometry_injective {n} : Function.Injective (@geometry n) := by
  intro T S h
  have sub (A B : SecondaryStructure n) (eq : geometry A = geometry B) : A.arcs ⊆ B.arcs := by
    intro a ha
    have mem := Finset.mem_image_of_mem (fun e : Arc n => (e.left.val,e.right.val)) ha
    change _ ∈ geometry A at mem
    rw [eq] at mem
    obtain ⟨b,hb,he⟩ := Finset.mem_image.mp mem
    have equal : b = a := Arc.ext (Fin.ext (congrArg Prod.fst he)) (Fin.ext (congrArg Prod.snd he))
    exact equal ▸ hb
  exact SecondaryStructure.ext (Finset.Subset.antisymm (sub T S h) (sub S T h.symm))

def Designable (θ : Nat) (s : Forest) :=
  ∃ (T : SecondaryStructure s.symbols.length), geometry T = (s.endpoints 0).toFinset ∧
  ∃ w, MarkedUnique θ s.mask w T

def hasPair : Forest → Bool
  | .nil => false
  | .dot r | .blocked r => hasPair r
  | .pair .. => true

/-- Each child block becomes a single x; all intervening sites are retained. -/
def collapse : Forest → Forest
  | .nil => .nil
  | .dot r => .dot r.collapse
  | .blocked r => .blocked r.collapse
  | .pair _ r => .blocked r.collapse

def star : Forest → Forest
  | .nil => .nil
  | .dot r => .dot r.star
  | .blocked r => .blocked r.star
  | .pair i r => .pair i.collapse r.star

/-- At the parent, keep only the focal child's star; collapse sibling blocks. -/
def extended : Forest → List Forest
  | .nil => []
  | .dot r => r.extended.map .dot
  | .blocked r => r.extended.map .blocked
  | .pair i r =>
    (if i.hasPair then [.pair i.star r.collapse] else []) ++ r.extended.map .blocked

def views (two : Bool) (f : Forest) :=
  (if f.hasPair then [f.star] else []) ++ (if two then f.extended else [])

def closedViews (two : Bool) : Forest → List Forest
  | .nil => []
  | .dot r | .blocked r => closedViews two r
  | .pair i r => (views two i).map (fun v => .pair v .nil) ++
      closedViews two i ++ closedViews two r

def stars (two : Bool) (f : Forest) := views two f ++ closedViews two f

end Forest
end RNA.Hairpin.Locality
