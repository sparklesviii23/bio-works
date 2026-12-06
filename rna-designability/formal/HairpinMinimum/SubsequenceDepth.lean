import HairpinMinimum.FaceDegree
import Mathlib.Order.WellFoundedSet
namespace RNA.Hairpin.Locality.Forest

private def alphabet : Finset Char := {'(',')','.','x'}

private theorem symbols_in (f : Forest) : ∀ c ∈ f.symbols, c ∈ alphabet := by
  induction f with
  | nil => simp [symbols]
  | dot r ih | blocked r ih => simp [symbols,alphabet] at *; exact ih
  | pair i r ii ir =>
    simp [symbols,alphabet] at *
    intro c hc
    rcases hc with h | rfl | h
    · exact ii c h
    · simp
    · exact ir c h

/-- Higman's lemma with equality on the four syntax symbols. -/
theorem comparable_symbols (f : Nat → Forest) :
    ∃ i j, i < j ∧ (f i).symbols.Sublist (f j).symbols := by
  have fin := alphabet.finite_toSet
  have h := Set.PartiallyWellOrderedOn.partiallyWellOrderedOn_sublistForall₂
    (@Eq Char) (fin.partiallyWellOrderedOn (r := Eq))
  obtain ⟨i,j,lt,sub⟩ := h.exists_lt (f := fun i => (f i).symbols)
    (fun i => symbols_in (f i))
  obtain ⟨l,eq,incl⟩ := List.sublistForall₂_iff.mp sub
  rw [List.forall₂_eq_eq_eq] at eq
  exact ⟨i,j,lt,eq.symm ▸ incl⟩

/-- A fixed-pair-count subsequence antichain is finite. No bound on gaps is
used. Well-quasi-ordering alone does not say that the RNA cores are an antichain. -/
theorem finite_pair_slice (C : Set Forest) (p : Nat)
    (anti : ∀ f ∈ C, ∀ g ∈ C, f.pairs = p → g.pairs = p →
      f.symbols.Sublist g.symbols → f = g) : {f | f ∈ C ∧ f.pairs = p}.Finite := by
  by_contra! h
  let seq := h.natEmbedding _
  obtain ⟨i,j,lt,sub⟩ := comparable_symbols (fun i => (seq i).val)
  have hi := (seq i).property
  have hj := (seq j).property
  have eq := anti _ hi.1 _ hj.1 hi.2 hj.2 sub
  exact lt.ne (seq.injective (Subtype.ext eq))

theorem finite_cores_iff_depth_of_sublist (θ : Nat)
    (anti : ∀ f g, Core θ f → Core θ g → f.pairs = g.pairs →
      f.symbols.Sublist g.symbols → f = g) :
    {f | Core θ f}.Finite ↔ ∃ d, ∀ f, Core θ f → depth f ≤ d := by
  classical
  have slices (p) := finite_pair_slice {f | Core θ f} p
    (fun f hf g hg hp hq => anti f g hf hg (hp.trans hq.symm))
  let L (p) := (slices p).toFinset.sup fun f => f.symbols.length
  apply finite_iff_bounded_depth _ 9 L (fun _ hc => core_branches hc)
  intro f hf
  change f.symbols.length ≤ (slices f.pairs).toFinset.sup (fun a => a.symbols.length)
  have hm : f ∈ (slices f.pairs).toFinset := (slices f.pairs).mem_toFinset.mpr ⟨hf,rfl⟩
  exact Finset.le_sup (f := fun a : Forest => a.symbols.length) hm

#print axioms comparable_symbols
#print axioms finite_cores_iff_depth_of_sublist
end RNA.Hairpin.Locality.Forest
