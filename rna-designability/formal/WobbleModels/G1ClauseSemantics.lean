import WobbleModels.G1Chart
import Std.Sat.CNF.Basic
import Std.Tactic.BVDecide.LRAT.Checker
namespace SixPair.Chart.Semantics
open RNA LocalRoles Std.Sat
variable {n m : Nat}

deriving instance DecidableEq for SiteKind
abbrev Descriptor (m : Nat) := Fin m × SiteKind

def desc (c : Data n m) (i : Fin n) : Descriptor m := (c.role i,c.kind i)
def read (label : Fin m → Nucleotide) (p : Descriptor m) := decode (label p.1) p.2

inductive Atom (m : Nat) where
  | base (r : Fin m) (x : Nucleotide)
  | gate (p q : Descriptor m)
  deriving DecidableEq

def truth (label : Fin m → Nucleotide) : Atom m → Bool
  | .base r x => decide (label r = x)
  | .gate p q => decide (Compatible (read label p) (read label q))

def two (r s : Fin m) (x y : Nucleotide) (t : Fin m) : Nucleotide :=
  if t = r then x else if t = s then y else .A

private theorem agrees (label : Fin m → Nucleotide) {r s t : Fin m} (h : t = r ∨ t = s) :
    two r s (label r) (label s) t = label t := by
  rcases h with rfl | rfl <;> simp [two]
  grind

def inScope (r s : Fin m) : Atom m → Prop
  | .base t _ => t = r ∨ t = s
  | .gate p q => (p.1 = r ∨ p.1 = s) ∧ (q.1 = r ∨ q.1 = s)

instance (r s : Fin m) (a : Atom m) : Decidable (inScope r s a) := by
  cases a <;> unfold inScope <;> infer_instance

private theorem truth_agrees (label : Fin m → Nucleotide) (r s : Fin m) (a : Atom m)
    (h : inScope r s a) : truth (two r s (label r) (label s)) a = truth label a := by
  cases a with
  | base t x => simp [truth, agrees label h]
  | gate p q => simp [truth, read, agrees label h.1, agrees label h.2]

abbrev Clause := CNF.Clause Nat

/-- A guard says the two indicated descriptors have distinct decoded letters.
The caller identifies these descriptors with one actual port inequality. -/
def guard (label : Fin m → Nucleotide) : Option (Descriptor m × Descriptor m) → Bool
  | none => false
  | some (p,q) => decide (read label p = read label q)

def smallOK (v : Nat → Atom m) (cl : Clause) (r s : Fin m)
    (g : Option (Descriptor m × Descriptor m)) : Prop :=
  (∀ lit ∈ cl, inScope r s (v lit.1)) ∧
  (∀ pq ∈ g.toList, inScope r s (.gate pq.1 pq.2)) ∧
  ∀ x y : Nucleotide, guard (two r s x y) g || cl.eval (fun i => truth (two r s x y) (v i))

theorem small_sound (label : Fin m → Nucleotide) (v : Nat → Atom m) (cl : Clause)
    (r s : Fin m) (g : Option (Descriptor m × Descriptor m)) (h : smallOK v cl r s g)
    (actual : guard label g = false) : cl.eval (fun i => truth label (v i)) = true := by
  have ht := h.2.2 (label r) (label s)
  have hg : guard (two r s (label r) (label s)) g = false := by
    cases g with
    | none => rfl
    | some pq =>
      have sc := h.2.1 pq (by simp)
      apply decide_eq_false
      intro equal
      apply of_decide_eq_false actual
      change decode _ _ = decode _ _ at equal ⊢
      simpa only [agrees label sc.1, agrees label sc.2] using equal
  rw [hg, Bool.false_or] at ht
  rw [← ht]
  apply CNF.Clause.eval_congr
  intro i hi
  rcases hi with hi | hi
  · exact (truth_agrees label r s _ (h.1 _ hi)).symm
  · exact (truth_agrees label r s _ (h.1 _ hi)).symm

def covers (v : Nat → Atom m) (c : Data n m) (cl : Clause) (p : Pair n) : Prop :=
  ∃ lit ∈ cl, lit.2 = false ∧
    (v lit.1 = .gate (desc c p.1) (desc c p.2) ∨
     v lit.1 = .gate (desc c p.2) (desc c p.1))

theorem row_sound {w : Sequence n} {T : SecondaryStructure n} (design : Designs w T)
    (c : Data n m) (label : Fin m → Nucleotide) (hw : ∀ i, w i = read label (desc c i))
    (v : Nat → Atom m) (cl : Clause) (row : List (Pair n))
    (ok : accepted T row = true) (cover : ∀ p ∈ row, covers v c cl p) :
    cl.eval (fun i => truth label (v i)) = true := by
  have fail := row_blocks design row ok
  push Not at fail
  obtain ⟨p,hp,bad⟩ := fail
  obtain ⟨lit,hl,sign,order⟩ := cover p hp
  rw [hw,hw] at bad
  apply List.any_eq_true.mpr
  refine ⟨lit,hl,?_⟩
  rcases order with eq | eq
  · simp only [eq, sign, truth, decide_eq_false bad]; rfl
  · have rev := fun h => bad (compatible_symm h)
    simp only [eq, sign, truth, decide_eq_false rev]; rfl

inductive Justified (T : SecondaryStructure n) (c : Data n m) (v : Nat → Atom m)
    (cl : Clause) : Prop where
  | small (r s : Fin m) (pq : Option (Pair n × Pair n))
      (member : ∀ a ∈ pq, a ∈ c.ports)
      (table : smallOK v cl r s (pq.map fun a => (desc c a.1.1, desc c a.2.1)))
  | row (extra : List (Pair n)) (ok : accepted T extra = true)
      (cover : ∀ p ∈ extra, covers v c cl p)

theorem no_design_of_certificate (T : SecondaryStructure n) (c : Data n m)
    (geometry : chartOK T c = true) (v : Nat → Atom m) (f : CNF Nat)
    (clauses : ∀ cl ∈ f.clauses, Justified T c v cl)
    (proof : Array Std.Tactic.BVDecide.LRAT.IntAction)
    (unsat : Std.Tactic.BVDecide.LRAT.check proof f = true) : ¬ ∃ w, Designs w T := by
  rintro ⟨word,design⟩
  obtain ⟨hd,hn⟩ := normalize_design T word design
  obtain ⟨⟨label,hw⟩,ports⟩ := represents c geometry hn hd
  have sat : f.eval (fun i => truth label (v i)) = true := by
    apply Array.all_eq_true.mpr
    intro i hi
    let cl := f.clauses[i]
    change cl.eval _ = true
    cases clauses cl (Array.getElem_mem hi) with
    | small r s pq member table =>
      apply small_sound _ _ _ _ _ _ table
      cases pq with
      | none => rfl
      | some a =>
        have ne := ports a (member a (by simp))
        rw [hw,hw] at ne
        exact decide_eq_false ne
    | row extra ok cover => exact row_sound hd c label hw v cl extra ok cover
  have contradiction := Std.Tactic.BVDecide.LRAT.check_sound proof f unsat (fun i => truth label (v i))
  rw [sat] at contradiction
  contradiction

#print axioms no_design_of_certificate
end SixPair.Chart.Semantics
