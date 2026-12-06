import HairpinMinimum.SpanDesign
import HairpinMinimum.WordCover
namespace RNA.Hairpin.Locality
set_option maxHeartbeats 6000000
set_option maxRecDepth 8192

private def bits : Nucleotide → BitVec 2
  | .A => 0 | .U => 1 | .C => 2 | .G => 3
private theorem bits_wc (x y : Nucleotide) :
    Compatible x y ↔ bits y = bits x ^^^ 1 := by cases x <;> cases y <;> decide

private theorem reject_rival {n θ} {T : SecondaryStructure n} {w : Sequence n}
    (d : UniqueAt θ w T) (r : SecondaryStructure n) (hv : SpanValid θ r)
    (diff : r ≠ T) (size : pairCount T ≤ pairCount r) : StructureCompatible w r → False :=
  fun hc => (Nat.not_lt_of_ge size) (d.2 r ⟨hv,hc⟩ diff)

namespace P2
private abbrev n := 19
private def arc (i j : Fin n) (h : i < j := by decide) : Arc n := ⟨i,j,h⟩
def target : SecondaryStructure n := ⟨{arc 1 3, arc 5 7, arc 8 18, arc 11 13, arc 15 17},by decide,by decide⟩

private def rows : Array (List WordCover.Test) := #[
    [((0, false), (1, true))],
    [((0, false), (5, true))],
    [((0, false), (5, false))],
    [((0, false), (8, true))],
    [((0, false), (8, false))],
    [((1, false), (4, false))],
    [((0, false), (4, false))],
    [((4, false), (5, true))],
    [((4, false), (8, true))],
    [((4, false), (8, false))],
    [((0, false), (9, false))],
    [((0, false), (10, false))],
    [((9, false), (11, true))],
    [((9, false), (15, true))],
    [((9, false), (11, false))],
    [((9, false), (12, false))],
    [((10, false), (11, true))],
    [((9, false), (14, false))],
    [((10, false), (15, true))],
    [((11, false), (14, false))],
    [((14, false), (15, true))],
    [((8, false), (14, false))],
    [((1, false), (6, false)), ((1, true), (5, false))],
    [((8, false), (11, false)), ((11, true), (8, true))],
    [((0, false), (14, false))],
    [((0, false), (6, false))],
    [((8, false), (10, false))],
    [((2, false), (5, true)), ((1, true), (6, false))],
    [((5, false), (8, true)), ((6, false), (8, false))],
    [((11, false), (15, true)), ((11, true), (15, false))],
    [((9, false), (15, false))],
    [((9, false), (16, false))],
    [((9, false), (8, true))],
    [((12, false), (14, false))],
    [((8, false), (15, false)), ((16, false), (8, true))],
    [((2, false), (8, true)), ((1, true), (11, true)), ((8, false), (12, false))],
    [((0, false), (2, false))],
    [((14, false), (8, true))],
    [((1, false), (5, true)), ((1, true), (5, false))],
    [((10, false), (8, true))],
    [((1, false), (8, true)), ((1, true), (8, false))],
    [((5, false), (8, true)), ((6, false), (11, true)), ((5, true), (11, false))],
    [((5, false), (8, true)), ((5, true), (15, true)), ((8, false), (15, false))]]
private def tree : WordCover.Tree := .split 8 (.split 0 (.leaf 3) (.leaf 4) (.split 5 (.split 4 (.leaf 7) (.leaf 9) (.split 1 (.leaf 38) (.split 14 (.leaf 37) (.leaf 21) (.split 9 (.leaf 32) (.split 11 (.leaf 14) (.leaf 12) (.split 15 (.leaf 30) (.leaf 13) (.leaf 20) (.split 10 (.leaf 39) (.leaf 26) (.leaf 16) (.leaf 11))) (.leaf 19)) (.split 11 (.split 15 (.leaf 29) (.leaf 42) (.leaf 13) (.leaf 30)) (.leaf 23) (.leaf 12) (.leaf 14)) (.leaf 10)) (.leaf 24)) (.leaf 0) (.leaf 5)) (.leaf 6)) (.split 4 (.leaf 8) (.leaf 7) (.split 1 (.leaf 40) (.leaf 38) (.leaf 0) (.leaf 5)) (.leaf 6)) (.leaf 1) (.leaf 2)) (.split 5 (.split 4 (.leaf 7) (.leaf 9) (.leaf 6) (.split 1 (.leaf 38) (.split 14 (.leaf 37) (.leaf 21) (.leaf 24) (.split 9 (.leaf 32) (.split 11 (.leaf 14) (.leaf 12) (.leaf 19) (.split 15 (.leaf 30) (.leaf 13) (.split 10 (.leaf 39) (.leaf 26) (.leaf 11) (.leaf 16)) (.leaf 20))) (.leaf 10) (.split 11 (.split 15 (.leaf 29) (.leaf 42) (.leaf 30) (.leaf 13)) (.leaf 23) (.leaf 14) (.leaf 12)))) (.leaf 5) (.leaf 0))) (.split 4 (.leaf 8) (.leaf 7) (.leaf 6) (.split 1 (.leaf 40) (.leaf 38) (.leaf 5) (.leaf 0))) (.leaf 2) (.leaf 1))) (.split 0 (.leaf 4) (.leaf 3) (.split 5 (.split 4 (.leaf 7) (.leaf 8) (.split 1 (.leaf 38) (.leaf 40) (.leaf 0) (.leaf 5)) (.leaf 6)) (.split 4 (.leaf 9) (.leaf 7) (.split 1 (.split 14 (.leaf 21) (.leaf 37) (.split 9 (.split 11 (.leaf 12) (.leaf 14) (.split 15 (.leaf 13) (.leaf 30) (.leaf 20) (.split 10 (.leaf 26) (.leaf 39) (.leaf 16) (.leaf 11))) (.leaf 19)) (.leaf 32) (.split 11 (.leaf 23) (.split 15 (.leaf 42) (.leaf 29) (.leaf 13) (.leaf 30)) (.leaf 12) (.leaf 14)) (.leaf 10)) (.leaf 24)) (.leaf 38) (.leaf 0) (.leaf 5)) (.leaf 6)) (.leaf 1) (.leaf 2)) (.split 5 (.split 4 (.leaf 7) (.leaf 8) (.leaf 6) (.split 1 (.leaf 38) (.leaf 40) (.leaf 5) (.leaf 0))) (.split 4 (.leaf 9) (.leaf 7) (.leaf 6) (.split 1 (.split 14 (.leaf 21) (.leaf 37) (.leaf 24) (.split 9 (.split 11 (.leaf 12) (.leaf 14) (.leaf 19) (.split 15 (.leaf 13) (.leaf 30) (.split 10 (.leaf 26) (.leaf 39) (.leaf 11) (.leaf 16)) (.leaf 20))) (.leaf 32) (.leaf 10) (.split 11 (.leaf 23) (.split 15 (.leaf 42) (.leaf 29) (.leaf 30) (.leaf 13)) (.leaf 14) (.leaf 12)))) (.leaf 38) (.leaf 5) (.leaf 0))) (.leaf 2) (.leaf 1))) (.split 0 (.split 5 (.leaf 1) (.leaf 2) (.split 4 (.split 1 (.leaf 0) (.leaf 5) (.leaf 38) (.split 14 (.split 9 (.split 11 (.leaf 12) (.leaf 14) (.split 15 (.leaf 13) (.leaf 30) (.leaf 29) (.leaf 42)) (.leaf 23)) (.leaf 10) (.leaf 32) (.split 11 (.split 15 (.leaf 20) (.split 10 (.leaf 16) (.leaf 11) (.leaf 39) (.leaf 26)) (.leaf 30) (.leaf 13)) (.leaf 19) (.leaf 14) (.leaf 12))) (.leaf 24) (.leaf 37) (.leaf 21))) (.leaf 6) (.leaf 7) (.leaf 9)) (.split 4 (.split 1 (.leaf 0) (.leaf 5) (.leaf 40) (.leaf 38)) (.leaf 6) (.leaf 8) (.leaf 7))) (.split 5 (.leaf 2) (.leaf 1) (.split 4 (.leaf 6) (.split 1 (.leaf 5) (.leaf 0) (.leaf 38) (.split 14 (.leaf 24) (.split 9 (.leaf 10) (.split 11 (.leaf 14) (.leaf 12) (.split 15 (.leaf 30) (.leaf 13) (.leaf 29) (.leaf 42)) (.leaf 23)) (.leaf 32) (.split 11 (.leaf 19) (.split 15 (.split 10 (.leaf 11) (.leaf 16) (.leaf 39) (.leaf 26)) (.leaf 20) (.leaf 30) (.leaf 13)) (.leaf 14) (.leaf 12))) (.leaf 37) (.leaf 21))) (.leaf 7) (.leaf 9)) (.split 4 (.leaf 6) (.split 1 (.leaf 5) (.leaf 0) (.leaf 40) (.leaf 38)) (.leaf 8) (.leaf 7))) (.leaf 3) (.leaf 4)) (.split 0 (.split 5 (.leaf 1) (.leaf 2) (.split 4 (.split 1 (.leaf 0) (.leaf 5) (.leaf 38) (.leaf 40)) (.leaf 6) (.leaf 7) (.leaf 8)) (.split 4 (.split 1 (.leaf 0) (.leaf 5) (.split 14 (.split 9 (.split 11 (.leaf 12) (.leaf 14) (.leaf 23) (.split 15 (.leaf 13) (.leaf 30) (.leaf 42) (.leaf 29))) (.leaf 10) (.split 11 (.split 15 (.leaf 20) (.split 10 (.leaf 16) (.leaf 11) (.leaf 26) (.leaf 39)) (.leaf 13) (.leaf 30)) (.leaf 19) (.leaf 12) (.leaf 14)) (.leaf 32)) (.leaf 24) (.leaf 21) (.leaf 37)) (.leaf 38)) (.leaf 6) (.leaf 9) (.leaf 7))) (.split 5 (.leaf 2) (.leaf 1) (.split 4 (.leaf 6) (.split 1 (.leaf 5) (.leaf 0) (.leaf 38) (.leaf 40)) (.leaf 7) (.leaf 8)) (.split 4 (.leaf 6) (.split 1 (.leaf 5) (.leaf 0) (.split 14 (.leaf 24) (.split 9 (.leaf 10) (.split 11 (.leaf 14) (.leaf 12) (.leaf 23) (.split 15 (.leaf 30) (.leaf 13) (.leaf 42) (.leaf 29))) (.split 11 (.leaf 19) (.split 15 (.split 10 (.leaf 11) (.leaf 16) (.leaf 26) (.leaf 39)) (.leaf 20) (.leaf 13) (.leaf 30)) (.leaf 12) (.leaf 14)) (.leaf 32)) (.leaf 21) (.leaf 37)) (.leaf 38)) (.leaf 9) (.leaf 7))) (.leaf 4) (.leaf 3))
private theorem checked : WordCover.checks rows tree (fun _ => none) = true := by decide
private theorem cover (x0 x1 x2 x4 x5 x6 x8 x9 x10 x11 x12 x14 x15 x16 : BitVec 2) :
    ((x1 ^^^ 1) = (x0 ^^^ 1)) ∨
    ((x5 ^^^ 1) = (x0 ^^^ 1)) ∨
    (x5 = (x0 ^^^ 1)) ∨
    ((x8 ^^^ 1) = (x0 ^^^ 1)) ∨
    (x8 = (x0 ^^^ 1)) ∨
    (x4 = (x1 ^^^ 1)) ∨
    (x4 = (x0 ^^^ 1)) ∨
    ((x5 ^^^ 1) = (x4 ^^^ 1)) ∨
    ((x8 ^^^ 1) = (x4 ^^^ 1)) ∨
    (x8 = (x4 ^^^ 1)) ∨
    (x9 = (x0 ^^^ 1)) ∨
    (x10 = (x0 ^^^ 1)) ∨
    ((x11 ^^^ 1) = (x9 ^^^ 1)) ∨
    ((x15 ^^^ 1) = (x9 ^^^ 1)) ∨
    (x11 = (x9 ^^^ 1)) ∨
    (x12 = (x9 ^^^ 1)) ∨
    ((x11 ^^^ 1) = (x10 ^^^ 1)) ∨
    (x14 = (x9 ^^^ 1)) ∨
    ((x15 ^^^ 1) = (x10 ^^^ 1)) ∨
    (x14 = (x11 ^^^ 1)) ∨
    ((x15 ^^^ 1) = (x14 ^^^ 1)) ∨
    (x14 = (x8 ^^^ 1)) ∨
    (x6 = (x1 ^^^ 1) ∧ x5 = ((x1 ^^^ 1) ^^^ 1)) ∨
    (x11 = (x8 ^^^ 1) ∧ (x8 ^^^ 1) = ((x11 ^^^ 1) ^^^ 1)) ∨
    (x14 = (x0 ^^^ 1)) ∨
    (x6 = (x0 ^^^ 1)) ∨
    (x10 = (x8 ^^^ 1)) ∨
    ((x5 ^^^ 1) = (x2 ^^^ 1) ∧ x6 = ((x1 ^^^ 1) ^^^ 1)) ∨
    ((x8 ^^^ 1) = (x5 ^^^ 1) ∧ x8 = (x6 ^^^ 1)) ∨
    ((x15 ^^^ 1) = (x11 ^^^ 1) ∧ x15 = ((x11 ^^^ 1) ^^^ 1)) ∨
    (x15 = (x9 ^^^ 1)) ∨
    (x16 = (x9 ^^^ 1)) ∨
    ((x8 ^^^ 1) = (x9 ^^^ 1)) ∨
    (x14 = (x12 ^^^ 1)) ∨
    (x15 = (x8 ^^^ 1) ∧ (x8 ^^^ 1) = (x16 ^^^ 1)) ∨
    ((x8 ^^^ 1) = (x2 ^^^ 1) ∧ (x11 ^^^ 1) = ((x1 ^^^ 1) ^^^ 1) ∧ x12 = (x8 ^^^ 1)) ∨
    (x2 = (x0 ^^^ 1)) ∨
    ((x8 ^^^ 1) = (x14 ^^^ 1)) ∨
    ((x5 ^^^ 1) = (x1 ^^^ 1) ∧ x5 = ((x1 ^^^ 1) ^^^ 1)) ∨
    ((x8 ^^^ 1) = (x10 ^^^ 1)) ∨
    ((x8 ^^^ 1) = (x1 ^^^ 1) ∧ x8 = ((x1 ^^^ 1) ^^^ 1)) ∨
    ((x8 ^^^ 1) = (x5 ^^^ 1) ∧ (x11 ^^^ 1) = (x6 ^^^ 1) ∧ x11 = ((x5 ^^^ 1) ^^^ 1)) ∨
    ((x8 ^^^ 1) = (x5 ^^^ 1) ∧ (x15 ^^^ 1) = ((x5 ^^^ 1) ^^^ 1) ∧ x15 = (x8 ^^^ 1)) := by
  let w : Nat → BitVec 2 := fun i => (#[x0,x1,x2,0,x4,x5,x6,0,x8,x9,x10,x11,x12,0,x14,x15,x16,0,0] : Array (BitVec 2))[i]?.getD 0
  obtain ⟨row,hr,hw⟩ := WordCover.cover rows tree checked w
  have h : rows.toList.any (fun r => r.all (fun t => decide (WordCover.holds w t))) = true :=
    List.any_eq_true.mpr ⟨row,hr,List.all_eq_true.mpr (fun t ht => decide_eq_true (hw t ht))⟩
  change List.any ([[((0,false),(1,true))], [((0,false),(5,true))], [((0,false),(5,false))], [((0,false),(8,true))], [((0,false),(8,false))], [((1,false),(4,false))], [((0,false),(4,false))], [((4,false),(5,true))], [((4,false),(8,true))], [((4,false),(8,false))], [((0,false),(9,false))], [((0,false),(10,false))], [((9,false),(11,true))], [((9,false),(15,true))], [((9,false),(11,false))], [((9,false),(12,false))], [((10,false),(11,true))], [((9,false),(14,false))], [((10,false),(15,true))], [((11,false),(14,false))], [((14,false),(15,true))], [((8,false),(14,false))], [((1,false),(6,false)), ((1,true),(5,false))], [((8,false),(11,false)), ((11,true),(8,true))], [((0,false),(14,false))], [((0,false),(6,false))], [((8,false),(10,false))], [((2,false),(5,true)), ((1,true),(6,false))], [((5,false),(8,true)), ((6,false),(8,false))], [((11,false),(15,true)), ((11,true),(15,false))], [((9,false),(15,false))], [((9,false),(16,false))], [((9,false),(8,true))], [((12,false),(14,false))], [((8,false),(15,false)), ((16,false),(8,true))], [((2,false),(8,true)), ((1,true),(11,true)), ((8,false),(12,false))], [((0,false),(2,false))], [((14,false),(8,true))], [((1,false),(5,true)), ((1,true),(5,false))], [((10,false),(8,true))], [((1,false),(8,true)), ((1,true),(8,false))], [((5,false),(8,true)), ((6,false),(11,true)), ((5,true),(11,false))], [((5,false),(8,true)), ((5,true),(15,true)), ((8,false),(15,false))]] : List (List WordCover.Test)) _ = true at h
  simp only [List.any_cons, List.any_nil, List.all_cons, List.all_nil, Bool.or_eq_true,
    Bool.and_eq_true, decide_eq_true_eq, Bool.false_eq_true, or_false, and_true] at h
  exact h

theorem no_design (w : Sequence n) : ¬ UniqueAt 1 w target := by
  intro d
  have h3 := (bits_wc (w 1) (w 3)).mp (d.1.2 (arc 1 3) (by decide))
  have h7 := (bits_wc (w 5) (w 7)).mp (d.1.2 (arc 5 7) (by decide))
  have h18 := (bits_wc (w 8) (w 18)).mp (d.1.2 (arc 8 18) (by decide))
  have h13 := (bits_wc (w 11) (w 13)).mp (d.1.2 (arc 11 13) (by decide))
  have h17 := (bits_wc (w 15) (w 17)).mp (d.1.2 (arc 15 17) (by decide))
  have alts := cover (bits (w 0)) (bits (w 1)) (bits (w 2)) (bits (w 4)) (bits (w 5)) (bits (w 6)) (bits (w 8)) (bits (w 9)) (bits (w 10)) (bits (w 11)) (bits (w 12)) (bits (w 14)) (bits (w 15)) (bits (w 16))
  rcases alts with alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt
  · let r : SecondaryStructure n := ⟨{arc 0 3, arc 5 7, arc 8 18, arc 11 13, arc 15 17},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 3, arc 5 7, arc 8 18, arc 11 13, arc 15 17} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · apply (bits_wc (w 0) (w 3)).mpr
      rw [h3]
      exact alt
    · exact d.1.2 (arc 5 7) (by decide)
    · exact d.1.2 (arc 8 18) (by decide)
    · exact d.1.2 (arc 11 13) (by decide)
    · exact d.1.2 (arc 15 17) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 0 7, arc 1 3, arc 8 18, arc 11 13, arc 15 17},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 7, arc 1 3, arc 8 18, arc 11 13, arc 15 17} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · apply (bits_wc (w 0) (w 7)).mpr
      rw [h7]
      exact alt
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 8 18) (by decide)
    · exact d.1.2 (arc 11 13) (by decide)
    · exact d.1.2 (arc 15 17) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 0 5, arc 1 3, arc 8 18, arc 11 13, arc 15 17},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 5, arc 1 3, arc 8 18, arc 11 13, arc 15 17} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · apply (bits_wc (w 0) (w 5)).mpr
      exact alt
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 8 18) (by decide)
    · exact d.1.2 (arc 11 13) (by decide)
    · exact d.1.2 (arc 15 17) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 0 18, arc 1 3, arc 5 7, arc 11 13, arc 15 17},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 18, arc 1 3, arc 5 7, arc 11 13, arc 15 17} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · apply (bits_wc (w 0) (w 18)).mpr
      rw [h18]
      exact alt
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 5 7) (by decide)
    · exact d.1.2 (arc 11 13) (by decide)
    · exact d.1.2 (arc 15 17) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 0 8, arc 1 3, arc 5 7, arc 11 13, arc 15 17},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 8, arc 1 3, arc 5 7, arc 11 13, arc 15 17} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · apply (bits_wc (w 0) (w 8)).mpr
      exact alt
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 5 7) (by decide)
    · exact d.1.2 (arc 11 13) (by decide)
    · exact d.1.2 (arc 15 17) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 1 4, arc 5 7, arc 8 18, arc 11 13, arc 15 17},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 1 4, arc 5 7, arc 8 18, arc 11 13, arc 15 17} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · apply (bits_wc (w 1) (w 4)).mpr
      exact alt
    · exact d.1.2 (arc 5 7) (by decide)
    · exact d.1.2 (arc 8 18) (by decide)
    · exact d.1.2 (arc 11 13) (by decide)
    · exact d.1.2 (arc 15 17) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 0 4, arc 1 3, arc 5 7, arc 8 18, arc 11 13},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 4, arc 1 3, arc 5 7, arc 8 18, arc 11 13} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · apply (bits_wc (w 0) (w 4)).mpr
      exact alt
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 5 7) (by decide)
    · exact d.1.2 (arc 8 18) (by decide)
    · exact d.1.2 (arc 11 13) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 1 3, arc 4 7, arc 8 18, arc 11 13, arc 15 17},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 1 3, arc 4 7, arc 8 18, arc 11 13, arc 15 17} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 1 3) (by decide)
    · apply (bits_wc (w 4) (w 7)).mpr
      rw [h7]
      exact alt
    · exact d.1.2 (arc 8 18) (by decide)
    · exact d.1.2 (arc 11 13) (by decide)
    · exact d.1.2 (arc 15 17) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 1 3, arc 4 18, arc 5 7, arc 11 13, arc 15 17},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 1 3, arc 4 18, arc 5 7, arc 11 13, arc 15 17} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 1 3) (by decide)
    · apply (bits_wc (w 4) (w 18)).mpr
      rw [h18]
      exact alt
    · exact d.1.2 (arc 5 7) (by decide)
    · exact d.1.2 (arc 11 13) (by decide)
    · exact d.1.2 (arc 15 17) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 1 3, arc 4 8, arc 5 7, arc 11 13, arc 15 17},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 1 3, arc 4 8, arc 5 7, arc 11 13, arc 15 17} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 1 3) (by decide)
    · apply (bits_wc (w 4) (w 8)).mpr
      exact alt
    · exact d.1.2 (arc 5 7) (by decide)
    · exact d.1.2 (arc 11 13) (by decide)
    · exact d.1.2 (arc 15 17) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 0 9, arc 1 3, arc 5 7, arc 11 13, arc 15 17},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 9, arc 1 3, arc 5 7, arc 11 13, arc 15 17} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · apply (bits_wc (w 0) (w 9)).mpr
      exact alt
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 5 7) (by decide)
    · exact d.1.2 (arc 11 13) (by decide)
    · exact d.1.2 (arc 15 17) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 0 10, arc 1 3, arc 5 7, arc 11 13, arc 15 17},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 10, arc 1 3, arc 5 7, arc 11 13, arc 15 17} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · apply (bits_wc (w 0) (w 10)).mpr
      exact alt
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 5 7) (by decide)
    · exact d.1.2 (arc 11 13) (by decide)
    · exact d.1.2 (arc 15 17) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 1 3, arc 5 7, arc 8 18, arc 9 13, arc 15 17},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 1 3, arc 5 7, arc 8 18, arc 9 13, arc 15 17} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 5 7) (by decide)
    · exact d.1.2 (arc 8 18) (by decide)
    · apply (bits_wc (w 9) (w 13)).mpr
      rw [h13]
      exact alt
    · exact d.1.2 (arc 15 17) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 1 3, arc 5 7, arc 8 18, arc 9 17, arc 11 13},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 1 3, arc 5 7, arc 8 18, arc 9 17, arc 11 13} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 5 7) (by decide)
    · exact d.1.2 (arc 8 18) (by decide)
    · apply (bits_wc (w 9) (w 17)).mpr
      rw [h17]
      exact alt
    · exact d.1.2 (arc 11 13) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 1 3, arc 5 7, arc 8 18, arc 9 11, arc 15 17},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 1 3, arc 5 7, arc 8 18, arc 9 11, arc 15 17} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 5 7) (by decide)
    · exact d.1.2 (arc 8 18) (by decide)
    · apply (bits_wc (w 9) (w 11)).mpr
      exact alt
    · exact d.1.2 (arc 15 17) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 1 3, arc 5 7, arc 8 18, arc 9 12, arc 15 17},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 1 3, arc 5 7, arc 8 18, arc 9 12, arc 15 17} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 5 7) (by decide)
    · exact d.1.2 (arc 8 18) (by decide)
    · apply (bits_wc (w 9) (w 12)).mpr
      exact alt
    · exact d.1.2 (arc 15 17) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 1 3, arc 5 7, arc 8 18, arc 10 13, arc 15 17},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 1 3, arc 5 7, arc 8 18, arc 10 13, arc 15 17} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 5 7) (by decide)
    · exact d.1.2 (arc 8 18) (by decide)
    · apply (bits_wc (w 10) (w 13)).mpr
      rw [h13]
      exact alt
    · exact d.1.2 (arc 15 17) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 1 3, arc 5 7, arc 8 18, arc 9 14, arc 11 13},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 1 3, arc 5 7, arc 8 18, arc 9 14, arc 11 13} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 5 7) (by decide)
    · exact d.1.2 (arc 8 18) (by decide)
    · apply (bits_wc (w 9) (w 14)).mpr
      exact alt
    · exact d.1.2 (arc 11 13) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 1 3, arc 5 7, arc 8 18, arc 10 17, arc 11 13},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 1 3, arc 5 7, arc 8 18, arc 10 17, arc 11 13} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 5 7) (by decide)
    · exact d.1.2 (arc 8 18) (by decide)
    · apply (bits_wc (w 10) (w 17)).mpr
      rw [h17]
      exact alt
    · exact d.1.2 (arc 11 13) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 1 3, arc 5 7, arc 8 18, arc 11 14, arc 15 17},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 1 3, arc 5 7, arc 8 18, arc 11 14, arc 15 17} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 5 7) (by decide)
    · exact d.1.2 (arc 8 18) (by decide)
    · apply (bits_wc (w 11) (w 14)).mpr
      exact alt
    · exact d.1.2 (arc 15 17) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 1 3, arc 5 7, arc 8 18, arc 11 13, arc 14 17},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 1 3, arc 5 7, arc 8 18, arc 11 13, arc 14 17} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 5 7) (by decide)
    · exact d.1.2 (arc 8 18) (by decide)
    · exact d.1.2 (arc 11 13) (by decide)
    · apply (bits_wc (w 14) (w 17)).mpr
      rw [h17]
      exact alt
  · let r : SecondaryStructure n := ⟨{arc 1 3, arc 5 7, arc 8 14, arc 11 13, arc 15 17},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 1 3, arc 5 7, arc 8 14, arc 11 13, arc 15 17} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 5 7) (by decide)
    · apply (bits_wc (w 8) (w 14)).mpr
      exact alt
    · exact d.1.2 (arc 11 13) (by decide)
    · exact d.1.2 (arc 15 17) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 1 6, arc 3 5, arc 8 18, arc 11 13, arc 15 17},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 1 6, arc 3 5, arc 8 18, arc 11 13, arc 15 17} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · apply (bits_wc (w 1) (w 6)).mpr
      exact alt.1
    · apply (bits_wc (w 3) (w 5)).mpr
      rw [h3]
      exact alt.2
    · exact d.1.2 (arc 8 18) (by decide)
    · exact d.1.2 (arc 11 13) (by decide)
    · exact d.1.2 (arc 15 17) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 1 3, arc 5 7, arc 8 11, arc 13 18, arc 15 17},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 1 3, arc 5 7, arc 8 11, arc 13 18, arc 15 17} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 5 7) (by decide)
    · apply (bits_wc (w 8) (w 11)).mpr
      exact alt.1
    · apply (bits_wc (w 13) (w 18)).mpr
      rw [h13, h18]
      exact alt.2
    · exact d.1.2 (arc 15 17) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 0 14, arc 1 3, arc 5 7, arc 11 13, arc 15 17},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 14, arc 1 3, arc 5 7, arc 11 13, arc 15 17} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · apply (bits_wc (w 0) (w 14)).mpr
      exact alt
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 5 7) (by decide)
    · exact d.1.2 (arc 11 13) (by decide)
    · exact d.1.2 (arc 15 17) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 0 6, arc 1 3, arc 8 18, arc 11 13, arc 15 17},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 6, arc 1 3, arc 8 18, arc 11 13, arc 15 17} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · apply (bits_wc (w 0) (w 6)).mpr
      exact alt
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 8 18) (by decide)
    · exact d.1.2 (arc 11 13) (by decide)
    · exact d.1.2 (arc 15 17) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 1 3, arc 5 7, arc 8 10, arc 11 13, arc 15 17},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 1 3, arc 5 7, arc 8 10, arc 11 13, arc 15 17} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 5 7) (by decide)
    · apply (bits_wc (w 8) (w 10)).mpr
      exact alt
    · exact d.1.2 (arc 11 13) (by decide)
    · exact d.1.2 (arc 15 17) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 2 7, arc 3 6, arc 8 18, arc 11 13, arc 15 17},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 2 7, arc 3 6, arc 8 18, arc 11 13, arc 15 17} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · apply (bits_wc (w 2) (w 7)).mpr
      rw [h7]
      exact alt.1
    · apply (bits_wc (w 3) (w 6)).mpr
      rw [h3]
      exact alt.2
    · exact d.1.2 (arc 8 18) (by decide)
    · exact d.1.2 (arc 11 13) (by decide)
    · exact d.1.2 (arc 15 17) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 1 3, arc 5 18, arc 6 8, arc 11 13, arc 15 17},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 1 3, arc 5 18, arc 6 8, arc 11 13, arc 15 17} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 1 3) (by decide)
    · apply (bits_wc (w 5) (w 18)).mpr
      rw [h18]
      exact alt.1
    · apply (bits_wc (w 6) (w 8)).mpr
      exact alt.2
    · exact d.1.2 (arc 11 13) (by decide)
    · exact d.1.2 (arc 15 17) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 1 3, arc 5 7, arc 8 18, arc 11 17, arc 13 15},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 1 3, arc 5 7, arc 8 18, arc 11 17, arc 13 15} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 5 7) (by decide)
    · exact d.1.2 (arc 8 18) (by decide)
    · apply (bits_wc (w 11) (w 17)).mpr
      rw [h17]
      exact alt.1
    · apply (bits_wc (w 13) (w 15)).mpr
      rw [h13]
      exact alt.2
  · let r : SecondaryStructure n := ⟨{arc 1 3, arc 5 7, arc 8 18, arc 9 15, arc 11 13},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 1 3, arc 5 7, arc 8 18, arc 9 15, arc 11 13} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 5 7) (by decide)
    · exact d.1.2 (arc 8 18) (by decide)
    · apply (bits_wc (w 9) (w 15)).mpr
      exact alt
    · exact d.1.2 (arc 11 13) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 1 3, arc 5 7, arc 8 18, arc 9 16, arc 11 13},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 1 3, arc 5 7, arc 8 18, arc 9 16, arc 11 13} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 5 7) (by decide)
    · exact d.1.2 (arc 8 18) (by decide)
    · apply (bits_wc (w 9) (w 16)).mpr
      exact alt
    · exact d.1.2 (arc 11 13) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 1 3, arc 5 7, arc 9 18, arc 11 13, arc 15 17},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 1 3, arc 5 7, arc 9 18, arc 11 13, arc 15 17} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 5 7) (by decide)
    · apply (bits_wc (w 9) (w 18)).mpr
      rw [h18]
      exact alt
    · exact d.1.2 (arc 11 13) (by decide)
    · exact d.1.2 (arc 15 17) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 1 3, arc 5 7, arc 8 18, arc 12 14, arc 15 17},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 1 3, arc 5 7, arc 8 18, arc 12 14, arc 15 17} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 5 7) (by decide)
    · exact d.1.2 (arc 8 18) (by decide)
    · apply (bits_wc (w 12) (w 14)).mpr
      exact alt
    · exact d.1.2 (arc 15 17) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 1 3, arc 5 7, arc 8 15, arc 11 13, arc 16 18},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 1 3, arc 5 7, arc 8 15, arc 11 13, arc 16 18} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 5 7) (by decide)
    · apply (bits_wc (w 8) (w 15)).mpr
      exact alt.1
    · exact d.1.2 (arc 11 13) (by decide)
    · apply (bits_wc (w 16) (w 18)).mpr
      rw [h18]
      exact alt.2
  · let r : SecondaryStructure n := ⟨{arc 2 18, arc 3 13, arc 5 7, arc 8 12, arc 15 17},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 2 18, arc 3 13, arc 5 7, arc 8 12, arc 15 17} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · apply (bits_wc (w 2) (w 18)).mpr
      rw [h18]
      exact alt.1
    · apply (bits_wc (w 3) (w 13)).mpr
      rw [h3, h13]
      exact alt.2.1
    · exact d.1.2 (arc 5 7) (by decide)
    · apply (bits_wc (w 8) (w 12)).mpr
      exact alt.2.2
    · exact d.1.2 (arc 15 17) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 0 2, arc 5 7, arc 8 18, arc 11 13, arc 15 17},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 2, arc 5 7, arc 8 18, arc 11 13, arc 15 17} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · apply (bits_wc (w 0) (w 2)).mpr
      exact alt
    · exact d.1.2 (arc 5 7) (by decide)
    · exact d.1.2 (arc 8 18) (by decide)
    · exact d.1.2 (arc 11 13) (by decide)
    · exact d.1.2 (arc 15 17) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 1 3, arc 5 7, arc 11 13, arc 14 18, arc 15 17},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 1 3, arc 5 7, arc 11 13, arc 14 18, arc 15 17} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 5 7) (by decide)
    · exact d.1.2 (arc 11 13) (by decide)
    · apply (bits_wc (w 14) (w 18)).mpr
      rw [h18]
      exact alt
    · exact d.1.2 (arc 15 17) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 1 7, arc 3 5, arc 8 18, arc 11 13, arc 15 17},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 1 7, arc 3 5, arc 8 18, arc 11 13, arc 15 17} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · apply (bits_wc (w 1) (w 7)).mpr
      rw [h7]
      exact alt.1
    · apply (bits_wc (w 3) (w 5)).mpr
      rw [h3]
      exact alt.2
    · exact d.1.2 (arc 8 18) (by decide)
    · exact d.1.2 (arc 11 13) (by decide)
    · exact d.1.2 (arc 15 17) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 1 3, arc 5 7, arc 10 18, arc 11 13, arc 15 17},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 1 3, arc 5 7, arc 10 18, arc 11 13, arc 15 17} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 5 7) (by decide)
    · apply (bits_wc (w 10) (w 18)).mpr
      rw [h18]
      exact alt
    · exact d.1.2 (arc 11 13) (by decide)
    · exact d.1.2 (arc 15 17) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 1 18, arc 3 8, arc 5 7, arc 11 13, arc 15 17},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 1 18, arc 3 8, arc 5 7, arc 11 13, arc 15 17} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · apply (bits_wc (w 1) (w 18)).mpr
      rw [h18]
      exact alt.1
    · apply (bits_wc (w 3) (w 8)).mpr
      rw [h3]
      exact alt.2
    · exact d.1.2 (arc 5 7) (by decide)
    · exact d.1.2 (arc 11 13) (by decide)
    · exact d.1.2 (arc 15 17) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 1 3, arc 5 18, arc 6 13, arc 7 11, arc 15 17},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 1 3, arc 5 18, arc 6 13, arc 7 11, arc 15 17} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 1 3) (by decide)
    · apply (bits_wc (w 5) (w 18)).mpr
      rw [h18]
      exact alt.1
    · apply (bits_wc (w 6) (w 13)).mpr
      rw [h13]
      exact alt.2.1
    · apply (bits_wc (w 7) (w 11)).mpr
      rw [h7]
      exact alt.2.2
    · exact d.1.2 (arc 15 17) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 1 3, arc 5 18, arc 7 17, arc 8 15, arc 11 13},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 1 3, arc 5 18, arc 7 17, arc 8 15, arc 11 13} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 1 3) (by decide)
    · apply (bits_wc (w 5) (w 18)).mpr
      rw [h18]
      exact alt.1
    · apply (bits_wc (w 7) (w 17)).mpr
      rw [h7, h17]
      exact alt.2.1
    · apply (bits_wc (w 8) (w 15)).mpr
      exact alt.2.2
    · exact d.1.2 (arc 11 13) (by decide)
#print axioms no_design
end P2
end RNA.Hairpin.Locality
