import WobbleModels.G1WeightedChart
import WobbleModels.G1WeightedPhysical
import WobbleModels.G1ReadLRAT
namespace SixPair.WeightedSemantics
open RNA LocalRoles WeightedGap Chart WeightedChart Std.Sat
open Chart.Semantics (Descriptor desc Clause)

variable {n m : Nat}
abbrev State := Nucleotide × Bool
abbrev Label (m : Nat) := Fin m → State

def heavy : Nucleotide → Bool
  | .G | .U => true
  | _ => false

def read (l : Label m) (p : Descriptor m) : Nucleotide :=
  let v := l p.1
  match p.2 with
  | .opening => v.1
  | .closing => v.1.comp
  | .dot => if v.2 then (dotOf v.1).comp else dotOf v.1

theorem decode_dot : ∀ a d : Nucleotide, TerminalRule.au d ≠ TerminalRule.au a →
    d = (if heavy d then (dotOf a).comp else dotOf a) := by decide

inductive Atom (m : Nat) where
  | fam (r : Fin m) | sign (r : Fin m) | dot (r : Fin m)
  | gate (p q : Descriptor m) (g : Nat)
  deriving DecidableEq

def truth (l : Label m) : Atom m → Bool
  | .fam r => !(TerminalRule.au (l r).1)
  | .sign r => heavy (l r).1
  | .dot r => (l r).2
  | .gate p q g => decide (g ≤ weight (read l p) (read l q))

def two (r s : Fin m) (x y : State) (i : Fin m) : State :=
  if i=r then x else if i=s then y else (.A,false)

private theorem agree (l : Label m) {r s t : Fin m} (h : t=r ∨ t=s) :
    two r s (l r) (l s) t = l t := by
  rcases h with rfl|rfl <;> simp [two]
  grind

def inScope (r s : Fin m) : Atom m → Prop
  | .fam i | .sign i | .dot i => i=r ∨ i=s
  | .gate p q _ => (p.1=r ∨ p.1=s) ∧ (q.1=r ∨ q.1=s)

instance (r s : Fin m) (a : Atom m) : Decidable (inScope r s a) := by
  cases a <;> unfold inScope <;> infer_instance

private theorem agrees (l : Label m) (r s : Fin m) (a : Atom m) (h : inScope r s a) :
    truth (two r s (l r) (l s)) a = truth l a := by
  cases a with
  | fam t | sign t | dot t => simp [truth,agree l h]
  | gate p q g =>
    simp only [truth,read,agree l h.1,agree l h.2]
    apply decide_eq_decide.mpr
    rfl

abbrev Guard (m : Nat) := Option (Descriptor m × Descriptor m)

def guard (l : Label m) : Guard m → Bool
  | none => false
  | some (p,q) => decide (read l p = read l q)

def smallOK (v : Nat → Atom m) (cl : Clause) (r s : Fin m) (g : Guard m) : Prop :=
  (∀ lit ∈ cl, inScope r s (v lit.1)) ∧ (∀ p ∈ g.toList, inScope r s (.gate p.1 p.2 2)) ∧
  ∀ x y : State, guard (two r s x y) g || cl.eval (fun i => truth (two r s x y) (v i))

instance (v : Nat → Atom m) (cl : Clause) (r s : Fin m) (g : Guard m) :
    Decidable (smallOK v cl r s g) := by unfold smallOK; infer_instance

theorem small_sound (l : Label m) (v : Nat → Atom m) (cl : Clause) (r s : Fin m) (g : Guard m)
    (ok : smallOK v cl r s g) (actual : guard l g = false) :
    cl.eval (fun i => truth l (v i)) = true := by
  have ht := ok.2.2 (l r) (l s)
  have hg : guard (two r s (l r) (l s)) g = false := by
    cases g with
    | none => rfl
    | some pq =>
      have sc := ok.2.1 pq (by simp)
      apply decide_eq_false
      intro eq
      apply of_decide_eq_false actual
      change read _ _ = read _ _ at eq ⊢
      simpa only [read,agree l sc.1,agree l sc.2] using eq
  rw [hg,Bool.false_or] at ht
  rw [← ht]
  apply CNF.Clause.eval_congr
  intro i hi
  rcases hi with hi|hi
  · exact (agrees l r s _ (ok.1 _ hi)).symm
  · exact (agrees l r s _ (ok.1 _ hi)).symm

abbrev WRow (n : Nat) := List (Arc n × Bool)
def added (row : WRow n) := (row.map Prod.fst).toFinset
def strong (row : WRow n) := ((row.filter (·.2)).map Prod.fst).toFinset

def covers (v : Nat → Atom m) (c : Data n m) (cl : Clause) (a : Arc n) (g : Nat) : Prop :=
  ∃ lit ∈ cl, lit.2=false ∧
    (v lit.1 = .gate (desc c a.left) (desc c a.right) g ∨
     v lit.1 = .gate (desc c a.right) (desc c a.left) g)

instance (v : Nat → Atom m) (c : Data n m) (cl : Clause) (a : Arc n) (g : Nat) :
    Decidable (covers v c cl a g) := by unfold covers; infer_instance

def rowOK (T : SecondaryStructure n) (v : Nat → Atom m) (c : Data n m) (cl : Clause)
    (row : WRow n) : Bool :=
  let a := added row
  let b := strong row
  WeightedPhysical.accepted T a b && row.all (fun e => decide (covers v c cl e.1 (WeightedPhysical.lower b e.1)))

private theorem symm_weight (a b : Nucleotide) : weight a b = weight b a := by
  cases a <;> cases b <;> rfl

theorem row_sound {w : Sequence n} {T : SecondaryStructure n} (design : WeightedGap.Designs w T)
    (wc : TargetWC w T) (c : Data n m) (l : Label m) (hw : ∀ i, w i = read l (desc c i))
    (v : Nat → Atom m) (cl : Clause) (row : WRow n) (ok : rowOK T v c cl row = true) :
    cl.eval (fun i => truth l (v i)) = true := by
  simp only [rowOK,Bool.and_eq_true,List.all_eq_true,decide_eq_true_eq] at ok
  have fail := WeightedPhysical.blocks ok.1 wc design
  push Not at fail
  obtain ⟨a,ha,bad⟩ := fail
  obtain ⟨entry,he,ea⟩ := List.mem_map.mp (List.mem_toFinset.mp ha)
  obtain ⟨lit,hl,sign,order⟩ := ok.2 entry he
  rw [ea] at order
  change weight (w a.left) (w a.right) < _ at bad
  rw [hw,hw] at bad
  apply List.any_eq_true.mpr
  refine ⟨lit,hl,?_⟩
  rcases order with eq|eq
  · simp only [eq,sign,truth,decide_eq_false (not_le_of_gt bad)]; rfl
  · rw [symm_weight] at bad
    simp only [eq,sign,truth,decide_eq_false (not_le_of_gt bad)]; rfl

inductive Reason (n m : Nat) where
  | small (r s : Fin m) (port : Nat)
  | row (extra : WRow n)

def portAt (c : Data n m) (k : Nat) := (c.ports.toArray[k]?)

theorem port_mem {c : Data n m} {k : Nat} {p} (h : p ∈ portAt c k) : p ∈ c.ports := by
  apply List.mem_of_getElem? (i := k)
  simpa [portAt] using h

def valid (T : SecondaryStructure n) (c : Data n m) (v : Nat → Atom m) (cl : Clause) :
    Reason n m → Bool
  | .small r s k => decide (smallOK v cl r s ((portAt c k).map fun a => (desc c a.1.1,desc c a.2.1)))
  | .row row => rowOK T v c cl row

private def checkRange (f : Nat → Bool) : Nat → Nat → Nat → Bool
  | 0, lo, hi => (List.range' lo (hi-lo)).all f
  | d+1, lo, hi =>
    let mid := (lo+hi)/2
    let left := Task.spawn fun _ => checkRange f d lo mid
    checkRange f d mid hi && left.get

private theorem range_sound {f : Nat → Bool} (depth lo hi i : Nat)
    (ok : checkRange f depth lo hi = true) (lower : lo ≤ i) (upper : i < hi) : f i = true := by
  induction depth generalizing lo hi with
  | zero =>
    apply List.all_eq_true.mp ok
    apply List.mem_range'_1.mpr
    omega
  | succ depth ih =>
    let mid := (lo+hi)/2
    change (checkRange f depth mid hi && checkRange f depth lo mid) = true at ok
    obtain ⟨right,left⟩ := Bool.and_eq_true_iff.mp ok
    by_cases h : i < mid
    · exact ih lo mid left lower h
    · exact ih mid hi right (by omega) upper

def validAll (T : SecondaryStructure n) (c : Data n m) (v : Nat → Atom m)
    (f : CNF Nat) (rs : Array (Reason n m)) : Bool :=
  if eq : rs.size=f.clauses.size then
    checkRange (fun i => if h : i < rs.size then
      valid T c v f.clauses[Fin.cast eq ⟨i,h⟩] rs[i] else false) 4 0 rs.size
  else false

theorem no_design (T : SecondaryStructure n) (c : Data n m)
    (chart : ∀ w, WeightedGap.Designs w T → TargetWC w T →
      (∃ f d, ∀ i, describes c f d w i) ∧ ∀ pq ∈ c.ports, w pq.1.1 ≠ w pq.2.1)
    (v : Nat → Atom m) (f : CNF Nat) (rs : Array (Reason n m))
    (valids : validAll T c v f rs = true) (p : Array Std.Tactic.BVDecide.LRAT.IntAction)
    (unsat : Std.Tactic.BVDecide.LRAT.check p f = true) : ¬ ∃ w, WeightedGap.Designs w T := by
  intro candidate
  obtain ⟨w,des,wc⟩ := (WeightedPairs.wc_target_iff _).mp candidate
  obtain ⟨⟨label,dots,rep⟩,ports⟩ := chart w des wc
  let l (r : Fin m) : State := (label r,heavy (dots r))
  have hw (i : Fin n) : w i = read l (desc c i) := by
    have rd := rep i
    cases k : c.kind i <;> simp only [describes,k,read,desc,l] at rd ⊢
    · exact rd
    · exact rd
    · exact rd.1.trans (decode_dot _ _ rd.2)
  have sat : f.eval (fun i => truth l (v i)) = true := by
    apply Array.all_eq_true.mpr
    intro i hi
    unfold validAll at valids
    split at valids
    next eq =>
      let j : Fin rs.size := ⟨i,eq.symm ▸ hi⟩
      have good := range_sound _ _ _ i valids (Nat.zero_le i) j.isLt
      have bound : i < rs.size := j.isLt
      rw [dite_eq_left bound] at good
      change valid T c v f.clauses[i] rs[j] = true at good
      cases reason : rs[j] with
      | small r s k =>
        rw [reason] at good
        apply small_sound _ _ _ r s _ (of_decide_eq_true good)
        cases entry : portAt c k with
        | none => rfl
        | some a =>
          have member : a ∈ portAt c k := by simp [entry]
          have ne := ports a (port_mem member)
          rw [hw,hw] at ne
          exact decide_eq_false ne
      | row extra =>
        rw [reason] at good
        exact row_sound des wc c l hw v _ extra good
    next => contradiction
  have contra := Std.Tactic.BVDecide.LRAT.check_sound p f unsat (fun i => truth l (v i))
  rw [sat] at contra
  contradiction

#print axioms no_design
end SixPair.WeightedSemantics
