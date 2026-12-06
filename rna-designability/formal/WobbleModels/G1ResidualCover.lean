import WobbleModels.G1ReadLRAT
import Mathlib.Tactic
namespace SixPair.ResidualCover
open Std.Sat Std.Tactic.BVDecide
abbrev Clause := CNF.Clause Nat

def bounded (n : Nat) (c : Clause) : Bool := c.all fun l => decide (l.1 < n)

def select (n : Nat) {g : Array Clause} (i : Fin g.size) := n+i.val

def extras (n : Nat) (g : Array Clause) : CNF Nat :=
  let ids := List.finRange g.size
  ⟨((ids.map (fun i => (select (g:=g) n i,true))) ::
     ids.flatMap (fun i => g[i].map fun l => [(select (g:=g) n i,false),(l.1,!l.2)])).toArray⟩

def Consequence (b : CNF Nat) (cs : List Clause) :=
  ∀ a : Nat → Bool, b.eval a = true → ∀ c ∈ cs, c.eval a = true

private theorem agrees {n : Nat} {a : Nat → Bool} {v : Nat} (h : v < n) (which : Nat) :
    (if v < n then a v else decide (v=which)) = a v := by simp [h]

theorem block_sound (b : CNF Nat) (n : Nat) (g : Array Clause)
    (hb : b.clauses.all (bounded n) = true) (hg : g.all (bounded n) = true)
    (unsat : (b ++ extras n g).Unsat) : Consequence b g.toList := by
  intro a ha c hc
  obtain ⟨i,hi,he⟩ := Array.getElem_of_mem (by simpa using hc : c ∈ g)
  let pick : Fin g.size := ⟨i,hi⟩
  let ext (v : Nat) := if v < n then a v else decide (v=n+i)
  by_contra fail
  have bad : c.eval a = false := Bool.eq_false_iff.mpr fail
  have be : b.eval ext = true := by
    rw [← ha]
    apply CNF.eval_congr
    rintro v ⟨cl,hcl,hl⟩
    have low := Array.all_eq_true_iff_forall_mem.mp hb cl hcl
    rcases hl with h|h
    all_goals exact agrees (of_decide_eq_true (List.all_eq_true.mp low _ h)) _
  have ge : (extras n g).eval ext = true := by
    apply Array.all_eq_true_iff_forall_mem.mpr
    intro cl hcl
    change cl ∈ ( _ :: _ : List Clause).toArray at hcl
    rw [List.mem_toArray, List.mem_cons] at hcl
    rcases hcl with rfl|h
    · apply List.any_eq_true.mpr
      refine ⟨(n+i,true), List.mem_map.mpr ⟨pick,List.mem_finRange _,rfl⟩,?_⟩
      simp [ext]
    · obtain ⟨j,_,hj⟩ := List.mem_flatMap.mp h
      obtain ⟨⟨v,p⟩,hl,rfl⟩ := List.mem_map.mp hj
      by_cases ji : j.val=i
      · have eq : g[j]=c := by simpa [ji] using he
        have hno : a v ≠ p := by
          intro hv
          have ev : c.eval a = true := List.any_eq_true.mpr
            ⟨(v,p),eq ▸ hl,by simpa using hv⟩
          simp_all
        have low := of_decide_eq_true (List.all_eq_true.mp (Array.all_eq_true.mp hg j.val j.isLt) _ hl)
        change (_ || (_ || false)) = true
        have ev : ext v = !p := by
          rw [show ext v = a v from agrees low _]
          cases p <;> simp_all
        simp [ev]
      · simp [CNF.Clause.eval,ext,select,ji]
  have yes : (b ++ extras n g).eval ext = true := by simp [be,ge]
  rw [unsat] at yes
  contradiction

def certified (b : CNF Nat) (n : Nat) (g : Array Clause) (hb : b.clauses.all (bounded n) = true)
    (proof : Array LRAT.IntAction) : Option (PLift (Consequence b g.toList)) :=
  if hg : g.all (bounded n) = true then
    if ok : LRAT.check proof (b ++ extras n g) = true then
      some ⟨block_sound b n g hb hg (LRAT.check_sound _ _ ok)⟩
    else none
  else none

theorem join {b : CNF Nat} {l r : List Clause} (hl : Consequence b l) (hr : Consequence b r) :
    Consequence b (l++r) := by
  intro a ha c hc
  rcases List.mem_append.mp hc with left|right
  · exact hl a ha c left
  · exact hr a ha c right

def close (b s : CNF Nat) (cs : List Clause) (hcs : Consequence b cs) (hs : s.Unsat) :
    Option (PLift b.Unsat) :=
  if ok : (List.finRange s.clauses.size).all (fun i =>
    b.clauses[i.val]? == some s.clauses[i] || cs.contains s.clauses[i]) = true then
    some ⟨by
      intro a
      cases ha : b.eval a with
      | false => rfl
      | true =>
        have yes : s.eval a = true := by
          apply Array.all_eq_true.mpr
          intro i hi
          have hit := List.all_eq_true.mp ok (⟨i,hi⟩ : Fin s.clauses.size) (List.mem_finRange _)
          simp only [Bool.or_eq_true,beq_iff_eq,List.contains_iff_mem] at hit
          rcases hit with h|h
          · exact Array.all_eq_true_iff_forall_mem.mp ha _ (Array.mem_of_getElem? h)
          · exact hcs a ha _ h
        rw [hs] at yes
        contradiction⟩
  else none

end SixPair.ResidualCover
