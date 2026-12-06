import WobbleModels.G1FaceInventory
namespace SixPair.NativeFaces
open RNA
variable {n : Nat} {T : SecondaryStructure n}

def Visits.direct {p lo hi} : Visits T p lo hi → List (NonRootNode T)
  | .nil _ _ => []
  | .dot u _ _ next => .inr u :: next.direct
  | .pair a _ _ _ next => .inl a :: next.direct

private theorem middle (a : PairedNode T) (c : NonRootNode T)
    (l : L a < first c) (r : first c < R a) : PairedNode.StrictlyContains T a c := by
  cases c with
  | inr u => exact ⟨l,r⟩
  | inl b =>
    change L a < L b at l
    change L b < R a at r
    have ord : L b < R b := b.val.ordered
    rcases pairedNode_laminar T a b with eq | e | e | e | e
    · subst b; omega
    · exact (Nat.lt_asymm r e).elim
    · change R b < L a at e
      omega
    · exact e
    · exact (Nat.lt_asymm l e.1).elim

private theorem different_parents {a : PairedNode T} {c : NonRootNode T}
    (h : PairedNode.StrictlyContains T a c) :
    parent T c ≠ parent T (.inl a) := by
  intro eq
  cases hp : parent T (.inl a) with
  | none => exact (parent_eq_root_iff T c).mp (eq.trans hp) a h
  | some b =>
    have outer := (parent_pair_contains T hp).1
    have inner := enclosing_left_le_parent T (eq.trans hp) a h
    exact (not_lt_of_ge inner) outer

theorem Visits.direct_iff {p lo hi} (v : Visits T p lo hi) (c : NonRootNode T) :
    c ∈ v.direct ↔ parent T c = p ∧ lo ≤ first c ∧ first c < hi := by
  induction v with
  | nil => simp [direct]
  | @dot p lo hi u site owner next ih =>
    have span := next.range
    have here : first (.inr u : NonRootNode T) = lo := site
    simp only [direct,List.mem_cons,ih]
    constructor
    · rintro (rfl | h)
      · exact ⟨owner,by omega,by omega⟩
      · exact ⟨h.1,by omega,h.2.2⟩
    · rintro ⟨hp,l,r⟩
      by_cases eq : first c = lo
      · exact Or.inl (eq_of_first (eq.trans here.symm))
      · exact Or.inr ⟨hp,by omega,r⟩
  | @pair p lo hi a site owner inside next _ ir =>
    have span := next.range
    have ord : L a < R a := a.val.ordered
    have here : first (.inl a : NonRootNode T) = lo := site
    simp only [direct,List.mem_cons,ir]
    constructor
    · rintro (rfl | h)
      · exact ⟨owner,by omega,by omega⟩
      · exact ⟨h.1,by omega,h.2.2⟩
    · rintro ⟨hp,l,r⟩
      by_cases eq : first c = lo
      · exact Or.inl (eq_of_first (eq.trans here.symm))
      · have interior : ¬ first c < R a := fun e =>
          different_parents (middle a c (by omega) e) (hp.trans owner.symm)
        have := never_right a c
        exact Or.inr ⟨hp,by omega,r⟩

theorem Visits.direct_sorted {p lo hi} (v : Visits T p lo hi) :
    v.direct.Pairwise (· < ·) := by
  induction v with
  | nil => exact .nil
  | dot u site owner next ih =>
    apply List.pairwise_cons.mpr
    refine ⟨?_,ih⟩
    intro c m
    have := ((next.direct_iff c).mp m).2.1
    change u.val.val < first c
    omega
  | pair a site owner inside next il ir =>
    apply List.pairwise_cons.mpr
    refine ⟨?_,ir⟩
    intro c m
    have := ((next.direct_iff c).mp m).2.1
    have ord : L a < R a := a.val.ordered
    change L a < first c
    omega

def beginFace : PairedOrRootNode T → Nat
  | none => 0
  | some a => L a + 1

def endFace : PairedOrRootNode T → Nat
  | none => n
  | some a => R a

theorem Visits.exact_children {p : PairedOrRootNode T} (v : Visits T p (beginFace p) (endFace p)) :
    v.direct = orderedChildren T p := by
  apply v.direct_sorted.eq_of_mem_iff (orderedChildren_sorted T p).pairwise
  intro c
  simp only [v.direct_iff,orderedChildren,Finset.mem_sort,children,Finset.mem_filter,
    Finset.mem_univ,true_and]
  refine ⟨And.left,fun h => ⟨h,?_⟩⟩
  cases p with
  | none => exact ⟨Nat.zero_le _,(NonRootNode.start T c).isLt⟩
  | some a =>
    have inner := parent_pair_contains T h
    change L a + 1 ≤ first c ∧ first c < R a
    cases c with
    | inr u => exact ⟨inner.1,inner.2⟩
    | inl b => exact ⟨inner.1,lt_trans b.val.ordered inner.2⟩

#print axioms Visits.exact_children
end SixPair.NativeFaces
