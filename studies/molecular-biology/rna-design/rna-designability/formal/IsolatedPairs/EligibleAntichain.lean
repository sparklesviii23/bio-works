import IsolatedPairs.GapMotif
import IsolatedPairs.ContourProof
open RNA ChainFamily ChainEligibility ChainAntichain GapBasis
namespace EligibleAntichain

private theorem isolated_of_negative {n : Nat} {T : SecondaryStructure n}
    (free : MotifFree T) (bad : ¬ Designable T) :
    ∃ a : Arc n, IsMaximalHelixRun T a 1 := by
  by_contra absent
  apply bad
  apply ContourProof.all_targets free
  intro H length
  exact absent ⟨H.outer, by
    have h : IsMaximalHelixRun T H.outer H.length := H.property
    rwa [length] at h⟩

/-- Each length bound has a literal eligible obstruction whose minimal
negative restrictions all exceed that bound. Motif-freeness is inherited by
gap restrictions, so the no-isolated-pair design theorem supplies eligibility
for the extracted minimal negative. -/
theorem beyond (b : Nat) :
    ∃ n > b, ∃ S : SecondaryStructure n, Minimal S ∧ Eligible S ∧
      Occurs S (full (2*(b+1))) := by
  let r := 2*(b+1)
  have lower : 2 ≤ r := by omega
  have wide : b < 2*r := by omega
  obtain ⟨n,S,minimal,inside⟩ := extract (full r) (ChainWindows.full_negative r lower)
  have large : b < n := by
    by_contra! h
    rcases ChainCharts.factors lower wide h (ChainCharts.ordinary_recut inside) with first | last
    · exact minimal.1 (first.inherits (ChartDesigns.Prefix.designs (b+1)))
    · exact minimal.1 (last.inherits (ChartDesigns.Suffix.designs (b+1)))
  have free := GapMotif.occurs_motif_free inside (full_eligible r (by omega)).1
  exact ⟨n,large,S,minimal,⟨free,isolated_of_negative free minimal.1⟩,inside⟩

/-- Choose a minimal negative inside the explicit length-2(b+1) repeat
host. The size of this restriction sets the bound for the next host. -/
noncomputable def next (b : Nat) :
    {n : Nat // b < n ∧ ∃ S : SecondaryStructure n, Minimal S ∧ Eligible S ∧
      Occurs S (full (2*(b+1)))} :=
  ⟨Classical.choose (beyond b), Classical.choose_spec (beyond b)⟩

noncomputable def bound : Nat → Nat
  | 0 => 0
  | k+1 => (next (bound k)).val

noncomputable def size (k : Nat) : Nat := (next (bound k)).val

noncomputable def obstruction (k : Nat) : SecondaryStructure (size k) :=
  Classical.choose (next (bound k)).property.2

theorem obstruction_spec (k : Nat) :
    Minimal (obstruction k) ∧ Eligible (obstruction k) ∧
      Occurs (obstruction k) (full (2*(bound k+1))) :=
  Classical.choose_spec (next (bound k)).property.2

theorem size_strictMono : StrictMono size :=
  strictMono_nat_of_lt_succ fun k => (next (bound (k+1))).property.1

theorem antichain (i j : Nat) (ne : i ≠ j) :
    ¬ RecutOccurs (obstruction i) (obstruction j) := by
  intro inside
  rcases lt_or_gt_of_ne ne with earlier | later
  · obtain ⟨p,geo,h⟩ := inside
    have bad : ¬ Designable (ChordTransport.push p geo (obstruction i)) :=
      fun good => (obstruction_spec i).1.1 ((ChordTransport.designable_iff p geo _).mp good)
    exact minimal_excludes_smaller (size_strictMono earlier) bad (obstruction_spec j).1 h
  · exact (not_le_of_gt (size_strictMono later)) inside.size_le

#print axioms beyond
#print axioms obstruction_spec
#print axioms size_strictMono
#print axioms antichain
end EligibleAntichain
