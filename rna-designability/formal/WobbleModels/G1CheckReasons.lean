import WobbleModels.G1ClauseSemantics
namespace SixPair.Chart.Semantics
open RNA LocalRoles Std.Sat

inductive Reason (n m : Nat) where
  | small (r s : Fin m) (portCode : Nat)
  | row (extra : List (Pair n))

private instance (v : Nat → Atom m) (cl : Clause) (r s : Fin m) (g) :
    Decidable (smallOK v cl r s g) := by unfold smallOK; infer_instance

private instance (v : Nat → Atom m) (c : Data n m) (cl : Clause) (p) :
    Decidable (covers v c cl p) := by unfold covers; infer_instance

def getPort (c : Data n m) : Nat → Option (Pair n × Pair n)
  | 0 => none
  | k+1 => c.ports[k]?

private theorem getPort_mem {c : Data n m} {k} {p} (h : p ∈ getPort c k) : p ∈ c.ports := by
  cases k with
  | zero => contradiction
  | succ k => exact List.mem_of_getElem? h

def validReason (T : SecondaryStructure n) (c : Data n m) (v : Nat → Atom m)
    (cl : Clause) : Reason n m → Bool
  | .small r s k => decide (smallOK v cl r s ((getPort c k).map fun a =>
      (desc c a.1.1, desc c a.2.1)))
  | .row extra => accepted T extra && extra.all (fun p => decide (covers v c cl p))

theorem justified_of_valid (T : SecondaryStructure n) (c : Data n m) (v : Nat → Atom m)
    (cl : Clause) (reason : Reason n m) (h : validReason T c v cl reason = true) :
    Justified T c v cl := by
  cases reason with
  | small r s k =>
    exact .small r s (getPort c k) (fun _ hp => getPort_mem hp) (of_decide_eq_true h)
  | row extra =>
    simp only [validReason, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq] at h
    exact .row extra h.1 h.2

/-- The subinterval results have the same logical meaning as a sequential conjunction. -/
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

def allReasons (T : SecondaryStructure n) (c : Data n m) (v : Nat → Atom m)
    (f : CNF Nat) (rs : Array (Reason n m)) : Bool :=
  if eq : rs.size = f.clauses.size then
    checkRange (fun i => if h : i < rs.size then
      validReason T c v f.clauses[Fin.cast eq ⟨i,h⟩] rs[i] else false) 4 0 rs.size
  else false

theorem concrete_exclusion (T : SecondaryStructure n) (c : Data n m) (ok : chartOK T c = true)
    (v : Nat → Atom m) (f : CNF Nat) (rs : Array (Reason n m))
    (valid : allReasons T c v f rs = true) (proof : Array Std.Tactic.BVDecide.LRAT.IntAction)
    (checked : Std.Tactic.BVDecide.LRAT.check proof f = true) : ¬ ∃ w, Designs w T := by
  apply no_design_of_certificate T c ok v f _ proof checked
  unfold allReasons at valid
  split at valid
  next eq =>
    intro cl hcl
    obtain ⟨i,hi,he⟩ := Array.mem_iff_getElem.mp hcl
    subst cl
    let j : Fin rs.size := ⟨i,eq.symm ▸ hi⟩
    have good := range_sound _ _ _ i valid (Nat.zero_le i) j.isLt
    have bound : i < rs.size := j.isLt
    rw [dif_pos bound] at good
    exact justified_of_valid T c v _ rs[j] good
  next => contradiction

#print axioms concrete_exclusion
end SixPair.Chart.Semantics
