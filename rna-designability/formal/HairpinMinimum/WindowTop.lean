import HairpinMinimum.WindowRules
namespace RNA.Hairpin.Locality.Windows.Top
set_option maxHeartbeats 6000000
set_option maxRecDepth 8192
abbrev n := 23
private def arc (i j : Fin n) (h : i < j := by decide) : Arc n := ⟨i,j,h⟩
def target : SecondaryStructure n := ⟨{arc 0 22, arc 1 15, arc 3 5, arc 6 13, arc 8 10, arc 17 19},by decide,by decide⟩
def mask (i : Fin n) := decide (i.val ∈ ([4, 9, 11, 18, 21] : List Nat))
private def tag : Tag n := fun i =>
  match i.val with
  | 5 => ⟨3,1⟩
  | 10 => ⟨8,1⟩
  | 13 => ⟨6,1⟩
  | 15 => ⟨1,1⟩
  | 19 => ⟨17,1⟩
  | 22 => ⟨0,1⟩
  | _ => ⟨i,0⟩
private def safe : List (List Atom) := [[⟨2,14,0⟩]]
private def rivals : List (Rival n) := [
  ⟨[arc 2 5],⟨{arc 0 22, arc 1 15, arc 2 5, arc 6 13, arc 8 10, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 2 13],⟨{arc 0 22, arc 1 15, arc 2 13, arc 3 5, arc 8 10, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 2 6],⟨{arc 0 22, arc 1 15, arc 2 6, arc 3 5, arc 8 10, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 2 15],⟨{arc 0 22, arc 2 15, arc 3 5, arc 6 13, arc 8 10, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 2 7],⟨{arc 0 22, arc 1 15, arc 2 7, arc 3 5, arc 8 10, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 2 12],⟨{arc 0 22, arc 1 15, arc 2 12, arc 3 5, arc 8 10, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 2 14],⟨{arc 0 22, arc 1 15, arc 2 14, arc 3 5, arc 6 13, arc 8 10},by decide,by decide⟩⟩,
  ⟨[arc 1 14],⟨{arc 0 22, arc 1 14, arc 3 5, arc 6 13, arc 8 10, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 2 16],⟨{arc 0 22, arc 2 16, arc 3 5, arc 6 13, arc 8 10, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 0 16],⟨{arc 0 16, arc 1 15, arc 3 5, arc 6 13, arc 8 10, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 2 20],⟨{arc 0 22, arc 2 20, arc 3 5, arc 6 13, arc 8 10, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 0 20],⟨{arc 0 20, arc 1 15, arc 3 5, arc 6 13, arc 8 10, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 8 12],⟨{arc 0 22, arc 1 15, arc 3 5, arc 6 13, arc 8 12, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 1 7, arc 13 16],⟨{arc 0 22, arc 1 7, arc 3 5, arc 8 10, arc 13 16, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 14 16],⟨{arc 0 22, arc 3 5, arc 6 13, arc 8 10, arc 14 16, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 6 14],⟨{arc 0 22, arc 1 15, arc 3 5, arc 6 14, arc 8 10, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 7 13],⟨{arc 0 22, arc 1 15, arc 3 5, arc 7 13, arc 8 10, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 7 12],⟨{arc 0 22, arc 1 15, arc 3 5, arc 6 13, arc 7 12, arc 8 10},by decide,by decide⟩⟩,
  ⟨[arc 6 12],⟨{arc 0 22, arc 1 15, arc 3 5, arc 6 12, arc 8 10, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 7 14],⟨{arc 0 22, arc 1 15, arc 3 5, arc 7 14, arc 8 10, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 1 16],⟨{arc 0 22, arc 1 16, arc 3 5, arc 6 13, arc 8 10, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 3 14],⟨{arc 0 22, arc 1 15, arc 3 14, arc 6 13, arc 8 10, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 5 14],⟨{arc 0 22, arc 1 15, arc 5 14, arc 6 13, arc 8 10, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 10 12],⟨{arc 0 22, arc 1 15, arc 3 5, arc 6 13, arc 10 12, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 15 20],⟨{arc 0 22, arc 3 5, arc 6 13, arc 8 10, arc 15 20, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 16 22],⟨{arc 1 15, arc 3 5, arc 6 13, arc 8 10, arc 16 22, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 1 20],⟨{arc 0 22, arc 1 20, arc 3 5, arc 6 13, arc 8 10, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 16 19],⟨{arc 0 22, arc 1 15, arc 3 5, arc 6 13, arc 8 10, arc 16 19},by decide,by decide⟩⟩,
  ⟨[arc 20 22],⟨{arc 1 15, arc 3 5, arc 6 13, arc 8 10, arc 17 19, arc 20 22},by decide,by decide⟩⟩,
  ⟨[arc 0 17, arc 19 22],⟨{arc 0 17, arc 1 15, arc 3 5, arc 6 13, arc 8 10, arc 19 22},by decide,by decide⟩⟩,
  ⟨[arc 1 19, arc 15 17],⟨{arc 0 22, arc 1 19, arc 3 5, arc 6 13, arc 8 10, arc 15 17},by decide,by decide⟩⟩,
  ⟨[arc 7 10],⟨{arc 0 22, arc 1 15, arc 3 5, arc 6 13, arc 7 10, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 1 6, arc 7 15],⟨{arc 0 22, arc 1 6, arc 3 5, arc 7 15, arc 8 10, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 1 6, arc 13 15],⟨{arc 0 22, arc 1 6, arc 3 5, arc 8 10, arc 13 15, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 0 14, arc 15 22],⟨{arc 0 14, arc 3 5, arc 6 13, arc 8 10, arc 15 22, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 3 13, arc 5 12],⟨{arc 0 22, arc 1 15, arc 3 13, arc 5 12, arc 8 10, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 1 3, arc 5 15],⟨{arc 0 22, arc 1 3, arc 5 15, arc 6 13, arc 8 10, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 6 8, arc 10 13],⟨{arc 0 22, arc 1 15, arc 3 5, arc 6 8, arc 10 13, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 17 20],⟨{arc 0 22, arc 1 15, arc 3 5, arc 6 13, arc 8 10, arc 17 20},by decide,by decide⟩⟩]
private def cert : RNA.Hairpin.WordCover.Tree := .split 2 (.split 14 (.leaf 0) (.leaf 7) (.split 6 (.leaf 2) (.leaf 3) (.split 1 (.leaf 4) (.split 3 (.leaf 1) (.split 16 (.leaf 21) (.leaf 9) (.split 7 (.leaf 14) (.leaf 5) (.leaf 17) (.leaf 20)) (.leaf 15)) (.leaf 23) (.leaf 22)) (.split 3 (.leaf 1) (.split 16 (.split 0 (.leaf 26) (.leaf 10) (.split 20 (.split 17 (.leaf 28) (.leaf 39) (.leaf 31) (.leaf 30)) (.leaf 11) (.leaf 25) (.leaf 12)) (.leaf 35)) (.leaf 9) (.split 7 (.split 0 (.split 20 (.leaf 29) (.leaf 11) (.leaf 25) (.leaf 27)) (.split 20 (.leaf 12) (.leaf 11) (.leaf 25) (.leaf 27)) (.leaf 26) (.leaf 10)) (.leaf 5) (.leaf 17) (.leaf 14)) (.leaf 15)) (.leaf 23) (.leaf 22)) (.leaf 8)) (.leaf 16)) (.split 6 (.leaf 2) (.leaf 3) (.leaf 16) (.split 1 (.leaf 4) (.split 3 (.leaf 1) (.split 16 (.leaf 21) (.leaf 9) (.leaf 15) (.split 7 (.leaf 14) (.leaf 5) (.leaf 20) (.leaf 17))) (.leaf 22) (.leaf 23)) (.leaf 8) (.split 3 (.leaf 1) (.split 16 (.split 0 (.leaf 26) (.leaf 10) (.leaf 35) (.split 20 (.split 17 (.leaf 28) (.leaf 39) (.leaf 30) (.leaf 31)) (.leaf 11) (.leaf 12) (.leaf 25))) (.leaf 9) (.leaf 15) (.split 7 (.split 0 (.split 20 (.leaf 29) (.leaf 11) (.leaf 27) (.leaf 25)) (.split 20 (.leaf 12) (.leaf 11) (.leaf 27) (.leaf 25)) (.leaf 10) (.leaf 26)) (.leaf 5) (.leaf 14) (.leaf 17))) (.leaf 22) (.leaf 23))))) (.split 14 (.leaf 7) (.leaf 0) (.split 6 (.leaf 3) (.leaf 2) (.split 1 (.split 3 (.split 16 (.leaf 9) (.leaf 21) (.split 7 (.leaf 5) (.leaf 14) (.leaf 17) (.leaf 20)) (.leaf 15)) (.leaf 1) (.leaf 23) (.leaf 22)) (.leaf 4) (.split 3 (.split 16 (.leaf 9) (.split 0 (.leaf 10) (.leaf 26) (.split 20 (.leaf 11) (.split 17 (.leaf 39) (.leaf 28) (.leaf 31) (.leaf 30)) (.leaf 25) (.leaf 12)) (.leaf 35)) (.split 7 (.leaf 5) (.split 0 (.split 20 (.leaf 11) (.leaf 12) (.leaf 25) (.leaf 27)) (.split 20 (.leaf 11) (.leaf 29) (.leaf 25) (.leaf 27)) (.leaf 26) (.leaf 10)) (.leaf 17) (.leaf 14)) (.leaf 15)) (.leaf 1) (.leaf 23) (.leaf 22)) (.leaf 8)) (.leaf 16)) (.split 6 (.leaf 3) (.leaf 2) (.leaf 16) (.split 1 (.split 3 (.split 16 (.leaf 9) (.leaf 21) (.leaf 15) (.split 7 (.leaf 5) (.leaf 14) (.leaf 20) (.leaf 17))) (.leaf 1) (.leaf 22) (.leaf 23)) (.leaf 4) (.leaf 8) (.split 3 (.split 16 (.leaf 9) (.split 0 (.leaf 10) (.leaf 26) (.leaf 35) (.split 20 (.leaf 11) (.split 17 (.leaf 39) (.leaf 28) (.leaf 30) (.leaf 31)) (.leaf 12) (.leaf 25))) (.leaf 15) (.split 7 (.leaf 5) (.split 0 (.split 20 (.leaf 11) (.leaf 12) (.leaf 27) (.leaf 25)) (.split 20 (.leaf 11) (.leaf 29) (.leaf 27) (.leaf 25)) (.leaf 10) (.leaf 26)) (.leaf 14) (.leaf 17))) (.leaf 1) (.leaf 22) (.leaf 23))))) (.split 14 (.split 6 (.split 1 (.split 3 (.leaf 23) (.leaf 22) (.leaf 1) (.split 16 (.split 7 (.leaf 17) (.leaf 14) (.split 0 (.leaf 26) (.leaf 10) (.split 20 (.leaf 25) (.leaf 27) (.leaf 29) (.leaf 11)) (.split 20 (.leaf 25) (.leaf 27) (.leaf 12) (.leaf 11))) (.leaf 5)) (.leaf 15) (.split 0 (.split 20 (.leaf 25) (.leaf 12) (.split 17 (.leaf 31) (.leaf 30) (.leaf 28) (.leaf 39)) (.leaf 11)) (.leaf 35) (.leaf 26) (.leaf 10)) (.leaf 9))) (.leaf 8) (.leaf 4) (.split 3 (.leaf 23) (.leaf 22) (.leaf 1) (.split 16 (.split 7 (.leaf 17) (.leaf 20) (.leaf 14) (.leaf 5)) (.leaf 15) (.leaf 21) (.leaf 9)))) (.leaf 16) (.leaf 2) (.leaf 3)) (.split 6 (.leaf 16) (.split 1 (.leaf 8) (.split 3 (.leaf 22) (.leaf 23) (.leaf 1) (.split 16 (.leaf 15) (.split 7 (.leaf 14) (.leaf 17) (.split 0 (.leaf 10) (.leaf 26) (.split 20 (.leaf 27) (.leaf 25) (.leaf 29) (.leaf 11)) (.split 20 (.leaf 27) (.leaf 25) (.leaf 12) (.leaf 11))) (.leaf 5)) (.split 0 (.leaf 35) (.split 20 (.leaf 12) (.leaf 25) (.split 17 (.leaf 30) (.leaf 31) (.leaf 28) (.leaf 39)) (.leaf 11)) (.leaf 26) (.leaf 10)) (.leaf 9))) (.leaf 4) (.split 3 (.leaf 22) (.leaf 23) (.leaf 1) (.split 16 (.leaf 15) (.split 7 (.leaf 20) (.leaf 17) (.leaf 14) (.leaf 5)) (.leaf 21) (.leaf 9)))) (.leaf 2) (.leaf 3)) (.leaf 0) (.leaf 7)) (.split 14 (.split 6 (.split 1 (.split 3 (.leaf 23) (.leaf 22) (.split 16 (.split 7 (.leaf 17) (.leaf 14) (.leaf 5) (.split 0 (.leaf 26) (.leaf 10) (.split 20 (.leaf 25) (.leaf 27) (.leaf 11) (.leaf 12)) (.split 20 (.leaf 25) (.leaf 27) (.leaf 11) (.leaf 29)))) (.leaf 15) (.leaf 9) (.split 0 (.split 20 (.leaf 25) (.leaf 12) (.leaf 11) (.split 17 (.leaf 31) (.leaf 30) (.leaf 39) (.leaf 28))) (.leaf 35) (.leaf 10) (.leaf 26))) (.leaf 1)) (.leaf 8) (.split 3 (.leaf 23) (.leaf 22) (.split 16 (.split 7 (.leaf 17) (.leaf 20) (.leaf 5) (.leaf 14)) (.leaf 15) (.leaf 9) (.leaf 21)) (.leaf 1)) (.leaf 4)) (.leaf 16) (.leaf 3) (.leaf 2)) (.split 6 (.leaf 16) (.split 1 (.leaf 8) (.split 3 (.leaf 22) (.leaf 23) (.split 16 (.leaf 15) (.split 7 (.leaf 14) (.leaf 17) (.leaf 5) (.split 0 (.leaf 10) (.leaf 26) (.split 20 (.leaf 27) (.leaf 25) (.leaf 11) (.leaf 12)) (.split 20 (.leaf 27) (.leaf 25) (.leaf 11) (.leaf 29)))) (.leaf 9) (.split 0 (.leaf 35) (.split 20 (.leaf 12) (.leaf 25) (.leaf 11) (.split 17 (.leaf 30) (.leaf 31) (.leaf 39) (.leaf 28))) (.leaf 10) (.leaf 26))) (.leaf 1)) (.split 3 (.leaf 22) (.leaf 23) (.split 16 (.leaf 15) (.split 7 (.leaf 20) (.leaf 17) (.leaf 5) (.leaf 14)) (.leaf 9) (.leaf 21)) (.leaf 1)) (.leaf 4)) (.leaf 3) (.leaf 2)) (.leaf 7) (.leaf 0))
private theorem checked : check (rows tag safe rivals) cert (fun _ => none) = true := by decide
private theorem validRows : ∀ r ∈ rivals, acceptable mask target r := by decide
theorem constraint (w : Sequence n) (d : MarkedUnique 1 mask w target) : w 2 = w 14 := by
  have h5 := (bits_wc (w 3) (w 5)).mp (d.1.1.2 (arc 3 5) (by decide))
  have h10 := (bits_wc (w 8) (w 10)).mp (d.1.1.2 (arc 8 10) (by decide))
  have h13 := (bits_wc (w 6) (w 13)).mp (d.1.1.2 (arc 6 13) (by decide))
  have h15 := (bits_wc (w 1) (w 15)).mp (d.1.1.2 (arc 1 15) (by decide))
  have h19 := (bits_wc (w 17) (w 19)).mp (d.1.1.2 (arc 17 19) (by decide))
  have h22 := (bits_wc (w 0) (w 22)).mp (d.1.1.2 (arc 0 22) (by decide))
  have code (i : Fin n) : bits (w i) = bits (w (tag i).1) ^^^ (tag i).2 := by
    have choices : ∀ j : Fin n, j = 0 ∨ j = 1 ∨ j = 2 ∨ j = 3 ∨ j = 4 ∨ j = 5 ∨ j = 6 ∨ j = 7 ∨ j = 8 ∨ j = 9 ∨ j = 10 ∨ j = 11 ∨ j = 12 ∨ j = 13 ∨ j = 14 ∨ j = 15 ∨ j = 16 ∨ j = 17 ∨ j = 18 ∨ j = 19 ∨ j = 20 ∨ j = 21 ∨ j = 22 := by decide
    rcases choices i with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> first | assumption | simp [tag]
  obtain ⟨r,hr,h⟩ := restrict_states tag safe rivals cert checked validRows d code
  simp only [safe,List.mem_cons,List.mem_nil_iff,or_false] at hr
  subst r
  have eq := h ⟨2,14,0⟩ (by decide)
  simp [Atom.holds,toBits] at eq
  exact bits_inj eq.symm

#print axioms constraint
end RNA.Hairpin.Locality.Windows.Top
