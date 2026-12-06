import RNA.Motifs
namespace SixPair.NativeFaces
open RNA
variable {n : Nat} {T : SecondaryStructure n}
abbrev L (q : PairedNode T) : Nat := q.val.left.val
abbrev R (q : PairedNode T) : Nat := q.val.right.val

def Above (p : PairedOrRootNode T) (q : PairedNode T) : Prop :=
  ∃ a, p = some a ∧ (q = a ∨ L q < L a ∧ R a < R q)

/-- Half-open interval of remaining children on one face, in original coordinates. -/
structure Window (p : PairedOrRootNode T) (lo hi : Nat) : Prop where
  range : lo ≤ hi
  bound : hi ≤ n
  edges : ∀ a, p = some a → L a < lo ∧ hi ≤ R a
  cover : ∀ q : PairedNode T, R q < lo ∨ hi ≤ L q ∨
    (lo ≤ L q ∧ R q < hi) ∨ Above p q

section Geometry
variable {p : PairedOrRootNode T} {lo hi : Nat} {q : PairedNode T}

private theorem ancestor_bounds (w : Window p lo hi) (h : Above p q) :
    L q < lo ∧ hi ≤ R q := by
  obtain ⟨a,eq,rfl | ⟨hl,hr⟩⟩ := h
  · exact w.edges _ eq
  · have := w.edges _ eq
    omega

private theorem lam (a b : PairedNode T) : a = b ∨ R a < L b ∨ R b < L a ∨
    (L a < L b ∧ R b < R a) ∨ (L b < L a ∧ R a < R b) :=
  pairedNode_laminar T a b

def first (c : NonRootNode T) : Nat := (NonRootNode.start T c).val
def last : NonRootNode T → Nat
  | .inl a => R a
  | .inr u => u.val.val

private theorem ordered (c : NonRootNode T) : first c ≤ last c := by
  cases c with
  | inl a => exact Nat.le_of_lt a.val.ordered
  | inr _ => exact le_rfl

private theorem contains_iff (q : PairedNode T) (c : NonRootNode T) :
    PairedNode.StrictlyContains T q c ↔ L q < first c ∧ last c < R q := by
  cases c <;> rfl

private theorem head_parent (w : Window p lo hi) (c : NonRootNode T)
    (start : first c = lo) (stop : last c < hi) : parent T c = p := by
  apply (parent_eq_iff_isParent T c p).mpr
  have above : ∀ q, PairedNode.StrictlyContains T q c → Above p q := by
    intro q h
    obtain ⟨hl,hr⟩ := (contains_iff q c).mp h
    have := ordered c
    rcases w.cover q with e | e | e | e <;> first | exact e | omega
  cases p with
  | none => exact fun q h => by simpa [Above] using above q h
  | some a =>
    constructor
    · apply (contains_iff a c).mpr
      have := w.edges a rfl
      omega
    · intro q h
      obtain ⟨b,eq,hq⟩ := above q h
      cases eq
      exact hq

end Geometry

/-- Each constructor consumes the indicated native sites and records the actual parent.
A child interval and the remaining siblings partition the unconsumed sites. -/
inductive Visits (T : SecondaryStructure n) : PairedOrRootNode T → Nat → Nat → Type where
  | nil (p k) : Visits T p k k
  | dot {p lo hi} (u : UnpairedPosition T) (site : u.val.val = lo)
      (owner : parent T (.inr u) = p) (next : Visits T p (lo+1) hi) : Visits T p lo hi
  | pair {p lo hi} (a : PairedNode T) (site : L a = lo) (owner : parent T (.inl a) = p)
      (inside : Visits T (some a) (lo+1) (R a)) (next : Visits T p (R a+1) hi) :
      Visits T p lo hi

theorem visit_window {p : PairedOrRootNode T} {lo hi : Nat} (w : Window p lo hi) :
    Nonempty (Visits T p lo hi) := by
  have rng := w.range
  by_cases empty : lo = hi
  · subst hi; exact ⟨.nil _ _⟩
  have bound := w.bound
  let i : Fin n := ⟨lo, by omega⟩
  by_cases hit : T.positionPaired i
  · obtain ⟨arc,mem,incident⟩ := hit
    let a : PairedNode T := ⟨arc,mem⟩
    have ends : lo = L a ∨ lo = R a :=
      incident.imp (congrArg Fin.val) (congrArg Fin.val)
    have ord : L a < R a := arc.ordered
    have atHead : L a = lo ∧ R a < hi := by
      rcases w.cover a with h | h | h | h
      · omega
      · omega
      · omega
      · have := ancestor_bounds w h; omega
    have inner : Window (some a) (lo+1) (R a) := by
      constructor
      · omega
      · omega
      · intro b eq; cases eq; omega
      · intro q
        rcases lam q a with rfl | d | d | d | d
        · exact Or.inr (Or.inr (Or.inr ⟨_,rfl,Or.inl rfl⟩))
        · exact Or.inl (by omega)
        · exact Or.inr (Or.inl (by omega))
        · exact Or.inr (Or.inr (Or.inr ⟨_,rfl,Or.inr d⟩))
        · exact Or.inr (Or.inr (Or.inl (by omega)))
    have tail : Window p (R a+1) hi := by
      constructor
      · omega
      · exact bound
      · intro b eq; have := w.edges b eq; omega
      · intro q
        rcases w.cover q with d | d | d | d
        · exact Or.inl (by omega)
        · exact Or.inr (Or.inl d)
        · rcases lam q a with rfl | e | e | e | e
          · exact Or.inl (by omega)
          · exact Or.inl (by omega)
          · exact Or.inr (Or.inr (Or.inl (by omega)))
          · omega
          · exact Or.inl (by omega)
        · exact Or.inr (Or.inr (Or.inr d))
    obtain ⟨v⟩ := visit_window inner
    obtain ⟨t⟩ := visit_window tail
    exact ⟨.pair a atHead.1 (head_parent w (.inl a) atHead.1 atHead.2) v t⟩
  · let u : UnpairedPosition T := ⟨i,hit⟩
    have tail : Window p (lo+1) hi := by
      constructor
      · omega
      · exact bound
      · intro a eq; have := w.edges a eq; omega
      · intro q
        have ne : L q ≠ lo := fun eq => hit ⟨q.val,q.property,Or.inl (Fin.ext eq.symm)⟩
        rcases w.cover q with d | d | d | d
        · exact Or.inl (by omega)
        · exact Or.inr (Or.inl d)
        · exact Or.inr (Or.inr (Or.inl (by omega)))
        · exact Or.inr (Or.inr (Or.inr d))
    obtain ⟨t⟩ := visit_window tail
    exact ⟨.dot u rfl (head_parent w (.inr u) rfl (show lo < hi by omega)) t⟩
termination_by hi-lo
decreasing_by all_goals (try dsimp only [a] at *); all_goals omega

theorem of_native (T : SecondaryStructure n) : Nonempty (Visits T none 0 n) :=
  visit_window ⟨Nat.zero_le _,le_rfl,by simp,fun q => Or.inr (Or.inr (Or.inl ⟨Nat.zero_le _,q.val.right.isLt⟩))⟩

#print axioms of_native
end SixPair.NativeFaces
