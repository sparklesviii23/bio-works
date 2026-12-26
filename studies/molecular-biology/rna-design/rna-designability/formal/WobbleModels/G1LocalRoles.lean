import RNA.Alphabet
namespace SixPair.LocalRoles
open RNA

/-- The normalized dot opposite the family of an incident edge. -/
def dotOf : Nucleotide → Nucleotide
  | .A | .U => .C
  | .C | .G => .A

theorem port_swap (x y : Nucleotide) :
    (Compatible x y.comp ∧ Compatible y x.comp) ↔ x = y := by
  cases x <;> cases y <;> decide

def AvoidsDotSwitch (d x : Nucleotide) : Prop :=
  ¬ Compatible d x ∧ ¬ Compatible d x.comp

instance (d x : Nucleotide) : Decidable (AvoidsDotSwitch d x) := by
  unfold AvoidsDotSwitch
  infer_instance

theorem tip (d x : Nucleotide) (h : d = .A ∨ d = .C) :
    AvoidsDotSwitch d x ↔ d = dotOf x := by
  rcases h with rfl | rfl <;> cases x <;> decide

theorem dotted_two (d parent child : Nucleotide) (h : d = .A ∨ d = .C) :
    (parent.comp ≠ child ∧ AvoidsDotSwitch d parent ∧ AvoidsDotSwitch d child) ↔
      (parent = child ∧ d = dotOf parent) := by
  rcases h with rfl | rfl <;> cases parent <;> cases child <;> decide

inductive SiteKind where
  | opening | closing | dot

def decode (x : Nucleotide) : SiteKind → Nucleotide
  | .opening => x
  | .closing => x.comp
  | .dot => dotOf x

/-- Adjacent equalities on each finite role chain suffice for a single
letter per role, including chains consisting of one opening site. -/
theorem role_assignment {n : Nat} {Role : Type} (w : Sequence n)
    (len : Role → Nat) (opening : Role → Nat → Fin n)
    (role : Fin n → Role) (offset : Fin n → Nat) (kind : Fin n → SiteKind)
    (valid : ∀ i, offset i < len (role i))
    (chain : ∀ r k, k+1 < len r → w (opening r k) = w (opening r (k+1)))
    (site : ∀ i, w i = decode (w (opening (role i) (offset i))) (kind i)) :
    ∃ label : Role → Nucleotide, ∀ i, w i = decode (label (role i)) (kind i) := by
  refine ⟨fun r => w (opening r 0), ?_⟩
  have constant (r : Role) (k : Nat) (bound : k < len r) :
      w (opening r k) = w (opening r 0) := by
    induction k with
    | zero => rfl
    | succ k ih => exact (chain r k bound).symm.trans (ih (Nat.lt_of_succ_lt bound))
  intro i
  exact (site i).trans (congrArg (fun x => decode x (kind i)) (constant _ _ (valid i)))

#print axioms role_assignment
#print axioms dotted_two
end SixPair.LocalRoles
