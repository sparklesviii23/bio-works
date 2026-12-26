import WobbleModels.UnweightedKernel
namespace SixPair.RivalRows
open RNA WeightedGap

variable {n : Nat}

/-- Each row specifies a competitor. A word passing that row must make some
added pair fail to be Watson–Crick; a pair shared with the target need not be inspected. -/
def Passes (w : Sequence n) (T : SecondaryStructure n)
    (rows : List (SecondaryStructure n)) : Prop :=
  ∀ R ∈ rows, ∃ a ∈ R.arcs \ T.arcs, edge w a ≠ 2

theorem passes_of_design {w : Sequence n} {T : SecondaryStructure n}
    (design : SixPair.Designs w T) (rows : List (SecondaryStructure n))
    (proper : ∀ R ∈ rows, R ≠ T ∧ T.arcs.card ≤ R.arcs.card) :
    Passes w T rows := by
  intro R mem
  classical
  by_contra h
  push_neg at h
  have ok : legal w R := by
    intro a ha
    by_cases inTarget : a ∈ T.arcs
    · exact design.1 a inTarget
    · have wc := h a (Finset.mem_sdiff.mpr ⟨ha,inTarget⟩)
      change 0 < edge w a
      omega
  obtain ⟨ne,large⟩ := proper R mem
  exact (Nat.not_lt_of_ge large) (design.2 R ok ne)

theorem no_design_of_rows {T : SecondaryStructure n} (rows : List (SecondaryStructure n))
    (proper : ∀ R ∈ rows, R ≠ T ∧ T.arcs.card ≤ R.arcs.card)
    (domain : Sequence n → Prop)
    (necessary : ∀ w, SixPair.Normal w T → SixPair.Designs w T → domain w)
    (excluded : ¬ ∃ w, SixPair.Normal w T ∧ domain w ∧ Passes w T rows) :
    ¬ ∃ w, SixPair.Designs w T := by
  rintro ⟨w,design⟩
  obtain ⟨hd,hn⟩ := SixPair.normalize_design T w design
  exact excluded ⟨_,hn,necessary _ hn hd,passes_of_design hd rows proper⟩

#print axioms passes_of_design
#print axioms no_design_of_rows
end SixPair.RivalRows
