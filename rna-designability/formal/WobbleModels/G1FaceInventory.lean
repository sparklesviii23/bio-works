import WobbleModels.G1NativeFaces
namespace SixPair.NativeFaces
open RNA
variable {n : Nat} {T : SecondaryStructure n}

abbrev Entry (T : SecondaryStructure n) := PairedOrRootNode T × NonRootNode T

def Visits.entries {p lo hi} : Visits T p lo hi → List (Entry T)
  | .nil _ _ => []
  | .dot (p := p) u _ _ next => (p,.inr u) :: next.entries
  | .pair (p := p) a _ _ inside next => (p,.inl a) :: (inside.entries ++ next.entries)

theorem Visits.range {p lo hi} (v : Visits T p lo hi) : lo ≤ hi := by
  induction v with
  | nil => exact le_rfl
  | dot => omega
  | pair => omega

theorem Visits.member {p lo hi} (v : Visits T p lo hi) {e : Entry T} (h : e ∈ v.entries) :
    parent T e.2 = e.1 ∧ lo ≤ first e.2 ∧ first e.2 < hi := by
  induction v with
  | nil => simp [entries] at h
  | dot u site owner next ih =>
    rcases List.mem_cons.mp h with rfl | m
    · change _ ∧ _ ≤ u.val.val ∧ u.val.val < _
      have := next.range
      exact ⟨owner,by omega,by omega⟩
    · obtain ⟨hp,l,r⟩ := ih m
      exact ⟨hp,by omega,r⟩
  | pair a site owner inside next il ir =>
    have l := inside.range
    have r := next.range
    rcases List.mem_cons.mp h with rfl | m
    · change _ ∧ _ ≤ L a ∧ L a < _
      exact ⟨owner,by omega,by omega⟩
    · rcases List.mem_append.mp m with m | m
      · obtain ⟨hp,lh,rh⟩ := il m
        exact ⟨hp,by omega,by omega⟩
      · obtain ⟨hp,lh,rh⟩ := ir m
        exact ⟨hp,by omega,by omega⟩

theorem eq_of_first {c d : NonRootNode T} (h : first c = first d) : c = d :=
  NonRootNode.start_injective T (Fin.ext h)

theorem never_right (a : PairedNode T) (c : NonRootNode T) : first c ≠ R a := by
  intro eq
  cases c with
  | inl b =>
    have same := T.eq_of_mem_of_incident b.property a.property b.val.incident_left
      (Or.inr (Fin.ext eq))
    have lb : L b = L a := congrArg (fun (t : Arc n) => t.left.val) same
    have ord : L a < R a := a.val.ordered
    change L b = R a at eq
    omega
  | inr u => exact u.property ⟨a.val,a.property,Or.inr (Fin.ext eq)⟩

theorem Visits.covered {p lo hi} (v : Visits T p lo hi) (c : NonRootNode T)
    (l : lo ≤ first c) (r : first c < hi) : (parent T c,c) ∈ v.entries := by
  induction v with
  | nil => omega
  | @dot p lo hi u site owner next ih =>
    by_cases same : first c = lo
    · have eq : c = .inr u := eq_of_first (same.trans site.symm)
      subst c
      exact List.mem_cons.mpr (Or.inl (by rw [owner]))
    · exact List.mem_cons_of_mem _ (ih (by omega) r)
  | @pair p lo hi a site owner inside next il ir =>
    by_cases same : first c = lo
    · have eq : c = .inl a := eq_of_first (same.trans site.symm)
      subst c
      exact List.mem_cons.mpr (Or.inl (by rw [owner]))
    · apply List.mem_cons_of_mem
      apply List.mem_append.mpr
      by_cases inner : first c < R a
      · exact Or.inl (il (by omega) inner)
      · have := never_right a c
        exact Or.inr (ir (by omega) r)

theorem Visits.increasing {p lo hi} (v : Visits T p lo hi) :
    v.entries.Pairwise (fun e f => first e.2 < first f.2) := by
  induction v with
  | nil => exact .nil
  | dot u site owner next ih =>
    apply List.pairwise_cons.mpr
    refine ⟨?_,ih⟩
    intro e m
    have := (next.member m).2.1
    change u.val.val < _
    omega
  | pair a site owner inside next il ir =>
    apply List.pairwise_cons.mpr
    constructor
    · intro e m
      change L a < _
      rcases List.mem_append.mp m with m | m
      · have := (inside.member m).2.1; omega
      · have := (next.member m).2.1
        have ord : L a < R a := a.val.ordered
        omega
    · exact List.pairwise_append.mpr ⟨il,ir,fun e m f h => by
        have := (inside.member m).2.2
        have := (next.member h).2.1
        omega⟩

theorem whole_inventory (v : Visits T none 0 n) (p : PairedOrRootNode T) (c : NonRootNode T) :
    (p,c) ∈ v.entries ↔ parent T c = p := by
  constructor
  · intro h; exact (v.member h).1
  · rintro rfl
    exact v.covered c (Nat.zero_le _) (NonRootNode.start T c).isLt

noncomputable def pairChildren (v : Visits T none 0 n) (p : PairedOrRootNode T) : Finset (PairedNode T) := by
  classical
  exact Finset.univ.filter (fun a => (p,Sum.inl a) ∈ v.entries)

theorem paired_children (v : Visits T none 0 n) (p : PairedOrRootNode T) :
    pairChildren v p = pairedChildren T p := by
  ext a
  simp [pairChildren,pairedChildren,whole_inventory]

theorem dot_at (v : Visits T none 0 n) (p : PairedOrRootNode T) :
    (∃ u : UnpairedPosition T, (p,Sum.inr u) ∈ v.entries) ↔ HasUnpairedChild T p := by
  change _ ↔ ∃ u, u ∈ unpairedChildren T p
  simp only [unpairedChildren,Finset.mem_filter,Finset.mem_univ,true_and,whole_inventory]

#print axioms whole_inventory
#print axioms Visits.increasing
#print axioms paired_children
#print axioms dot_at
end SixPair.NativeFaces
