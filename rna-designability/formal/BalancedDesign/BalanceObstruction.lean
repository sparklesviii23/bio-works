import BalancedDesign.FaceDots
import BalancedDesign.HairpinDesign
import BalancedDesign.GapFaces
import RNA.Motifs
/-!
# Targets with designs but without balanced designs of run at most three

Two obstructions.  First, consecutive unpaired sites of a target with at least
one pair carry one letter in every design, so a block of `k` unpaired sites
forces run at least `k`.  Second, the 13-site target `...((...))...` avoids the
two motifs, has no isolated pair, has hairpin loop length three and no block of
more than three unpaired sites.  It has a design with run three, but the GC count
of each design is in `{4,5,8,9}`, outside the balanced window `{6,7}`.
-/
namespace RNA.Balanced.Obstruction
open RNA RNA.Balanced.Cover RNA.Balanced.Gap49
set_option maxRecDepth 8192

/-- Every design is constant on a block of consecutive unpaired sites. -/
theorem block_constant {n : Nat} {T : SecondaryStructure n} {w : Sequence n}
    (hw : UniqueDesigns w T) (pair : T.arcs.Nonempty) {i j : Fin n}
    (free : ∀ t, i ≤ t → t ≤ j → ¬ T.positionPaired t) :
    ∀ t, i ≤ t → t ≤ j → w t = w i := by
  intro t it tj
  refine (RNA.IsolatedPairs.same_face_dots_equal hw pair (free i le_rfl (it.trans tj)) (free t it tj) ?_).symm
  intro a ha
  have l : ¬ (i ≤ a.left ∧ a.left ≤ j) := fun h => free _ h.1 h.2 ⟨a,ha,Or.inl rfl⟩
  have r : ¬ (i ≤ a.right ∧ a.right ≤ j) := fun h => free _ h.1 h.2 ⟨a,ha,Or.inr rfl⟩
  have o := a.ordered
  simp only [Fin.le_def, Fin.lt_def] at l r o it tj
  change (a.left.val < i.val ∧ i.val < a.right.val) ↔ (a.left.val < t.val ∧ t.val < a.right.val)
  omega

/-- A block of unpaired sites is no longer than the run of any design. -/
theorem block_le_run {n k : Nat} {T : SecondaryStructure n} {w : Sequence n}
    (hw : UniqueDesigns w T) (pair : T.arcs.Nonempty) (run : runBound w k) {i j : Fin n}
    (le : i ≤ j) (free : ∀ t, i ≤ t → t ≤ j → ¬ T.positionPaired t) :
    j.val + 1 ≤ i.val + k :=
  run i j le (block_constant hw pair free)

private abbrev arc (l r : Fin 13) (h : l < r) : Arc 13 := ⟨l,r,h⟩

/-- The target `...((...))...`. -/
def thirteen : SecondaryStructure 13 where
  arcs := {arc 3 9 (by decide), arc 4 8 (by decide)}
  isPartialMatching := by decide
  isNoncrossing := by decide

/-- The word `AAACCAAAGGAAA`. -/
def thirteenWord : Sequence 13 := ![.A,.A,.A,.C,.C,.A,.A,.A,.G,.G,.A,.A,.A]

theorem thirteen_designed : UniqueDesigns thirteenWord thirteen ∧ runBound thirteenWord 3 := by
  refine ⟨unique_of_ranked_cover (p := 2) (by decide +kernel) (by decide +kernel)
    (fun a => if a.right = 9 then 1 else 0) (fun _ => 0)
    (by decide +kernel) (by decide +kernel), ?_⟩
  unfold runBound
  decide +kernel

theorem thirteen_class : MotifFree thirteen ∧ admissible thirteen = true := by
  constructor
  · decide +kernel
  · decide +kernel

/-- The rival that replaces the outer pair by `(2,3)`. -/
private def leftRival : SecondaryStructure 13 where
  arcs := {arc 2 3 (by decide), arc 4 8 (by decide)}
  isPartialMatching := by decide
  isNoncrossing := by decide

/-- The rival that replaces the outer pair by `(9,10)`. -/
private def rightRival : SecondaryStructure 13 where
  arcs := {arc 9 10 (by decide), arc 4 8 (by decide)}
  isPartialMatching := by decide
  isNoncrossing := by decide

/-- The rival that replaces the inner pair by `(4,5)`. -/
private def openRival : SecondaryStructure 13 where
  arcs := {arc 3 9 (by decide), arc 4 5 (by decide)}
  isPartialMatching := by decide
  isNoncrossing := by decide

/-- The rival that replaces the inner pair by `(7,8)`. -/
private def closeRival : SecondaryStructure 13 where
  arcs := {arc 3 9 (by decide), arc 7 8 (by decide)}
  isPartialMatching := by decide
  isNoncrossing := by decide

private theorem pair_rule {w : Sequence 13} (hw : UniqueDesigns w thirteen)
    (S : SecondaryStructure 13) (ne : S ≠ thirteen) (size : pairCount S = pairCount thirteen) :
    ¬ StructureCompatible w S := fun h => by
  have := hw.2 S h ne
  omega

private theorem classes {d x : Nucleotide} (h1 : x ≠ d.comp) (h2 : d ≠ x.comp.comp) :
    gc d + gc x = 1 := by
  revert h1 h2
  cases d <;> cases x <;> decide

/-- The GC count of every design of the target is 4, 5, 8 or 9. -/
theorem thirteen_gc {w : Sequence 13} (hw : UniqueDesigns w thirteen) :
    (∑ i, gc (w i)) ∈ ({4,5,8,9} : Finset Nat) := by
  have outer : w 9 = (w 3).comp := hw.1 ⟨3,9,by decide⟩ (by decide)
  have inner : w 8 = (w 4).comp := hw.1 ⟨4,8,by decide⟩ (by decide)
  have pair : thirteen.arcs.Nonempty := ⟨⟨3,9,by decide⟩, by decide⟩
  have two {P : Arc 13 → Prop} {a b : Arc 13} (ha : P a) (hb : P b) :
      ∀ c ∈ ({a,b} : Finset (Arc 13)), P c := by
    intro c hc
    rcases Finset.mem_insert.mp hc with rfl | hc
    · exact ha
    · exact Finset.mem_singleton.mp hc ▸ hb
  have eq (i j : Fin 13) (hi : ¬ thirteen.positionPaired i) (hj : ¬ thirteen.positionPaired j)
      (f : ∀ a ∈ thirteen.arcs, (a.left < i ∧ i < a.right) ↔ (a.left < j ∧ j < a.right)) :
      w j = w i := (RNA.IsolatedPairs.same_face_dots_equal hw pair hi hj f).symm
  have e1 := eq 0 1 (by decide) (by decide) (by decide)
  have e2 := eq 0 2 (by decide) (by decide) (by decide)
  have e10 := eq 0 10 (by decide) (by decide) (by decide)
  have e11 := eq 0 11 (by decide) (by decide) (by decide)
  have e12 := eq 0 12 (by decide) (by decide) (by decide)
  have e6 := eq 5 6 (by decide) (by decide) (by decide)
  have e7 := eq 5 7 (by decide) (by decide) (by decide)
  have out : gc (w 0) + gc (w 3) = 1 := by
    apply classes
    · intro h
      exact pair_rule hw leftRival (by decide) (by decide)
        (two (P := fun a => Compatible (w a.left) (w a.right)) (by rw [← e2] at h; exact h) inner)
    · intro h
      exact pair_rule hw rightRival (by decide) (by decide)
        (two (P := fun a => Compatible (w a.left) (w a.right))
          (by rw [← e10, ← outer] at h; exact h) inner)
  have inn : gc (w 5) + gc (w 4) = 1 := by
    apply classes
    · intro h
      exact pair_rule hw openRival (by decide) (by decide)
        (two (P := fun a => Compatible (w a.left) (w a.right)) outer
          (by change w 5 = (w 4).comp; rw [h, Nucleotide.comp_comp]))
    · intro h
      exact pair_rule hw closeRival (by decide) (by decide)
        (two (P := fun a => Compatible (w a.left) (w a.right)) outer
          (by change w 8 = (w 7).comp; rw [e7, h, inner, Nucleotide.comp_comp]))
  have hg (x : Nucleotide) : gc x.comp = gc x := by cases x <;> rfl
  have total : (∑ i, gc (w i)) = 6 * gc (w 0) + 2 * gc (w 3) + 2 * gc (w 4) + 3 * gc (w 5) := by
    simp only [Fin.sum_univ_succ, Fin.sum_univ_zero]
    change gc (w 0) + (gc (w 1) + (gc (w 2) + (gc (w 3) + (gc (w 4) + (gc (w 5) + (gc (w 6) +
      (gc (w 7) + (gc (w 8) + (gc (w 9) + (gc (w 10) + (gc (w 11) + (gc (w 12) + 0)))))))))))) = _
    rw [e1,e2,e10,e11,e12,e6,e7,outer,inner,hg,hg]
    omega
  rw [total]
  simp only [Finset.mem_insert, Finset.mem_singleton]
  omega

/-- The target has a design with run three, but no design is balanced. -/
theorem thirteen_obstruction : MotifFree thirteen ∧ admissible thirteen = true ∧
    (∃ w, UniqueDesigns w thirteen ∧ runBound w 3) ∧
    ¬ ∃ w, UniqueDesigns w thirteen ∧ balanced w := by
  refine ⟨thirteen_class.1, thirteen_class.2, ⟨_, thirteen_designed⟩, ?_⟩
  rintro ⟨w,hw,hb⟩
  have h := thirteen_gc hw
  simp only [Finset.mem_insert, Finset.mem_singleton] at h
  unfold balanced at hb
  omega

#print axioms block_le_run
#print axioms thirteen_gc
#print axioms thirteen_obstruction
end RNA.Balanced.Obstruction
