import HairpinMinimum.WindowRules
namespace RNA.Hairpin.Locality.Windows.Mid
set_option maxHeartbeats 6000000
set_option maxRecDepth 8192
abbrev n := 22
private def arc (i j : Fin n) (h : i < j := by decide) : Arc n := ⟨i,j,h⟩
def target : SecondaryStructure n := ⟨{arc 0 21, arc 2 4, arc 5 19, arc 7 9, arc 10 17, arc 12 14},by decide,by decide⟩
def mask (i : Fin n) := decide (i.val ∈ ([3, 8, 13, 15] : List Nat))
private def tag : Tag n := fun i =>
  match i.val with
  | 4 => ⟨2,1⟩
  | 9 => ⟨7,1⟩
  | 14 => ⟨12,1⟩
  | 17 => ⟨10,1⟩
  | 19 => ⟨5,1⟩
  | 21 => ⟨0,1⟩
  | _ => ⟨i,0⟩
private def safe : List (List Atom) := [[⟨1,20,1⟩], [⟨1,20,2⟩], [⟨1,20,3⟩], [⟨6,18,0⟩]]
private def rivals : List (Rival n) := [
  ⟨[arc 1 4],⟨{arc 0 21, arc 1 4, arc 5 19, arc 7 9, arc 10 17, arc 12 14},by decide,by decide⟩⟩,
  ⟨[arc 1 19],⟨{arc 0 21, arc 1 19, arc 2 4, arc 7 9, arc 10 17, arc 12 14},by decide,by decide⟩⟩,
  ⟨[arc 1 5],⟨{arc 0 21, arc 1 5, arc 2 4, arc 7 9, arc 10 17, arc 12 14},by decide,by decide⟩⟩,
  ⟨[arc 1 21],⟨{arc 1 21, arc 2 4, arc 5 19, arc 7 9, arc 10 17, arc 12 14},by decide,by decide⟩⟩,
  ⟨[arc 1 6],⟨{arc 0 21, arc 1 6, arc 2 4, arc 7 9, arc 10 17, arc 12 14},by decide,by decide⟩⟩,
  ⟨[arc 1 18],⟨{arc 0 21, arc 1 18, arc 2 4, arc 7 9, arc 10 17, arc 12 14},by decide,by decide⟩⟩,
  ⟨[arc 1 20],⟨{arc 0 21, arc 1 20, arc 2 4, arc 5 19, arc 7 9, arc 10 17},by decide,by decide⟩⟩,
  ⟨[arc 0 20],⟨{arc 0 20, arc 2 4, arc 5 19, arc 7 9, arc 10 17, arc 12 14},by decide,by decide⟩⟩,
  ⟨[arc 6 10],⟨{arc 0 21, arc 2 4, arc 5 19, arc 6 10, arc 7 9, arc 12 14},by decide,by decide⟩⟩,
  ⟨[arc 6 11],⟨{arc 0 21, arc 2 4, arc 5 19, arc 6 11, arc 7 9, arc 12 14},by decide,by decide⟩⟩,
  ⟨[arc 6 16],⟨{arc 0 21, arc 2 4, arc 5 19, arc 6 16, arc 7 9, arc 12 14},by decide,by decide⟩⟩,
  ⟨[arc 6 17],⟨{arc 0 21, arc 2 4, arc 5 19, arc 6 17, arc 7 9, arc 12 14},by decide,by decide⟩⟩,
  ⟨[arc 7 18],⟨{arc 0 21, arc 2 4, arc 5 19, arc 7 18, arc 10 17, arc 12 14},by decide,by decide⟩⟩,
  ⟨[arc 12 16],⟨{arc 0 21, arc 2 4, arc 5 19, arc 7 9, arc 10 17, arc 12 16},by decide,by decide⟩⟩,
  ⟨[arc 5 20],⟨{arc 0 21, arc 2 4, arc 5 20, arc 7 9, arc 10 17, arc 12 14},by decide,by decide⟩⟩,
  ⟨[arc 5 18],⟨{arc 0 21, arc 2 4, arc 5 18, arc 7 9, arc 10 17, arc 12 14},by decide,by decide⟩⟩,
  ⟨[arc 10 16],⟨{arc 0 21, arc 2 4, arc 5 19, arc 7 9, arc 10 16, arc 12 14},by decide,by decide⟩⟩,
  ⟨[arc 2 20],⟨{arc 0 21, arc 2 20, arc 5 19, arc 7 9, arc 10 17, arc 12 14},by decide,by decide⟩⟩,
  ⟨[arc 6 9],⟨{arc 0 21, arc 2 4, arc 5 19, arc 6 9, arc 10 17, arc 12 14},by decide,by decide⟩⟩,
  ⟨[arc 10 18],⟨{arc 0 21, arc 2 4, arc 5 19, arc 7 9, arc 10 18, arc 12 14},by decide,by decide⟩⟩,
  ⟨[arc 11 14],⟨{arc 0 21, arc 2 4, arc 5 19, arc 7 9, arc 10 17, arc 11 14},by decide,by decide⟩⟩,
  ⟨[arc 9 18],⟨{arc 0 21, arc 2 4, arc 5 19, arc 9 18, arc 10 17, arc 12 14},by decide,by decide⟩⟩,
  ⟨[arc 11 16],⟨{arc 0 21, arc 2 4, arc 5 19, arc 7 9, arc 10 17, arc 11 16},by decide,by decide⟩⟩,
  ⟨[arc 14 16],⟨{arc 0 21, arc 2 4, arc 5 19, arc 7 9, arc 10 17, arc 14 16},by decide,by decide⟩⟩,
  ⟨[arc 11 17],⟨{arc 0 21, arc 2 4, arc 5 19, arc 7 9, arc 11 17, arc 12 14},by decide,by decide⟩⟩,
  ⟨[arc 0 2, arc 4 21],⟨{arc 0 2, arc 4 21, arc 5 19, arc 7 9, arc 10 17, arc 12 14},by decide,by decide⟩⟩,
  ⟨[arc 0 5, arc 19 21],⟨{arc 0 5, arc 2 4, arc 7 9, arc 10 17, arc 12 14, arc 19 21},by decide,by decide⟩⟩,
  ⟨[arc 4 20],⟨{arc 0 21, arc 4 20, arc 5 19, arc 7 9, arc 10 17, arc 12 14},by decide,by decide⟩⟩,
  ⟨[arc 11 18],⟨{arc 0 21, arc 2 4, arc 5 19, arc 7 9, arc 11 18, arc 12 14},by decide,by decide⟩⟩,
  ⟨[arc 10 12, arc 14 17],⟨{arc 0 21, arc 2 4, arc 5 19, arc 7 9, arc 10 12, arc 14 17},by decide,by decide⟩⟩,
  ⟨[arc 2 19, arc 4 18],⟨{arc 0 21, arc 2 19, arc 4 18, arc 7 9, arc 10 17, arc 12 14},by decide,by decide⟩⟩,
  ⟨[arc 6 19],⟨{arc 0 21, arc 2 4, arc 6 19, arc 7 9, arc 10 17, arc 12 14},by decide,by decide⟩⟩,
  ⟨[arc 6 18],⟨{arc 0 21, arc 2 4, arc 5 19, arc 6 18, arc 7 9, arc 10 17},by decide,by decide⟩⟩,
  ⟨[arc 6 20],⟨{arc 0 21, arc 2 4, arc 6 20, arc 7 9, arc 10 17, arc 12 14},by decide,by decide⟩⟩,
  ⟨[arc 5 10, arc 16 20],⟨{arc 0 21, arc 2 4, arc 5 10, arc 7 9, arc 12 14, arc 16 20},by decide,by decide⟩⟩,
  ⟨[arc 5 10, arc 17 19],⟨{arc 0 21, arc 2 4, arc 5 10, arc 7 9, arc 12 14, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 5 7, arc 9 19],⟨{arc 0 21, arc 2 4, arc 5 7, arc 9 19, arc 10 17, arc 12 14},by decide,by decide⟩⟩,
  ⟨[arc 5 11, arc 17 20],⟨{arc 0 21, arc 2 4, arc 5 11, arc 7 9, arc 12 14, arc 17 20},by decide,by decide⟩⟩,
  ⟨[arc 7 17, arc 9 16],⟨{arc 0 21, arc 2 4, arc 5 19, arc 7 17, arc 9 16, arc 12 14},by decide,by decide⟩⟩]
private def cert : RNA.Hairpin.WordCover.Tree := .split 1 (.split 20 (.split 5 (.leaf 5) (.leaf 6) (.split 6 (.split 18 (.leaf 3) (.leaf 9) (.split 10 (.leaf 15) (.leaf 12) (.split 7 (.leaf 22) (.split 2 (.leaf 4) (.leaf 21) (.leaf 34) (.split 0 (.leaf 7) (.leaf 11) (.leaf 29) (.leaf 30))) (.leaf 25) (.leaf 16)) (.leaf 23)) (.leaf 19)) (.leaf 8) (.leaf 35) (.split 18 (.split 10 (.split 7 (.leaf 25) (.leaf 16) (.split 11 (.leaf 28) (.leaf 32) (.leaf 13) (.leaf 41)) (.leaf 22)) (.leaf 23) (.leaf 12) (.leaf 15)) (.leaf 9) (.leaf 36) (.leaf 3))) (.split 6 (.split 18 (.leaf 3) (.leaf 9) (.leaf 19) (.split 10 (.leaf 15) (.leaf 12) (.leaf 23) (.split 7 (.leaf 22) (.split 2 (.leaf 4) (.leaf 21) (.split 0 (.leaf 7) (.leaf 11) (.leaf 30) (.leaf 29)) (.leaf 34)) (.leaf 16) (.leaf 25)))) (.leaf 8) (.split 18 (.split 10 (.split 7 (.leaf 25) (.leaf 16) (.leaf 22) (.split 11 (.leaf 28) (.leaf 32) (.leaf 41) (.leaf 13))) (.leaf 23) (.leaf 15) (.leaf 12)) (.leaf 9) (.leaf 3) (.leaf 36)) (.leaf 35))) (.leaf 0) (.leaf 1) (.leaf 2)) (.split 20 (.leaf 0) (.split 5 (.leaf 6) (.leaf 5) (.split 6 (.leaf 8) (.split 18 (.leaf 9) (.leaf 3) (.split 10 (.leaf 12) (.leaf 15) (.split 7 (.split 2 (.leaf 21) (.leaf 4) (.leaf 34) (.split 0 (.leaf 11) (.leaf 7) (.leaf 29) (.leaf 30))) (.leaf 22) (.leaf 25) (.leaf 16)) (.leaf 23)) (.leaf 19)) (.leaf 35) (.split 18 (.leaf 9) (.split 10 (.leaf 23) (.split 7 (.leaf 16) (.leaf 25) (.split 11 (.leaf 32) (.leaf 28) (.leaf 13) (.leaf 41)) (.leaf 22)) (.leaf 12) (.leaf 15)) (.leaf 36) (.leaf 3))) (.split 6 (.leaf 8) (.split 18 (.leaf 9) (.leaf 3) (.leaf 19) (.split 10 (.leaf 12) (.leaf 15) (.leaf 23) (.split 7 (.split 2 (.leaf 21) (.leaf 4) (.split 0 (.leaf 11) (.leaf 7) (.leaf 30) (.leaf 29)) (.leaf 34)) (.leaf 22) (.leaf 16) (.leaf 25)))) (.split 18 (.leaf 9) (.split 10 (.leaf 23) (.split 7 (.leaf 16) (.leaf 25) (.leaf 22) (.split 11 (.leaf 32) (.leaf 28) (.leaf 41) (.leaf 13))) (.leaf 15) (.leaf 12)) (.leaf 3) (.leaf 36)) (.leaf 35))) (.leaf 2) (.leaf 1)) (.split 20 (.leaf 1) (.leaf 2) (.split 5 (.split 6 (.leaf 35) (.split 18 (.leaf 36) (.leaf 3) (.split 10 (.leaf 12) (.leaf 15) (.split 7 (.split 11 (.leaf 13) (.leaf 41) (.leaf 28) (.leaf 32)) (.leaf 22) (.leaf 25) (.leaf 16)) (.leaf 23)) (.leaf 9)) (.split 18 (.split 10 (.split 7 (.leaf 25) (.leaf 16) (.leaf 22) (.split 2 (.leaf 34) (.split 0 (.leaf 29) (.leaf 30) (.leaf 7) (.leaf 11)) (.leaf 4) (.leaf 21))) (.leaf 23) (.leaf 15) (.leaf 12)) (.leaf 19) (.leaf 3) (.leaf 9)) (.leaf 8)) (.split 6 (.split 18 (.leaf 3) (.leaf 36) (.split 10 (.leaf 15) (.leaf 12) (.split 7 (.leaf 22) (.split 11 (.leaf 41) (.leaf 13) (.leaf 28) (.leaf 32)) (.leaf 25) (.leaf 16)) (.leaf 23)) (.leaf 9)) (.leaf 35) (.split 18 (.leaf 19) (.split 10 (.leaf 23) (.split 7 (.leaf 16) (.leaf 25) (.leaf 22) (.split 2 (.split 0 (.leaf 30) (.leaf 29) (.leaf 7) (.leaf 11)) (.leaf 34) (.leaf 4) (.leaf 21))) (.leaf 15) (.leaf 12)) (.leaf 3) (.leaf 9)) (.leaf 8)) (.leaf 5) (.leaf 6)) (.leaf 0)) (.split 20 (.leaf 2) (.leaf 1) (.leaf 0) (.split 5 (.split 6 (.leaf 35) (.split 18 (.leaf 36) (.leaf 3) (.leaf 9) (.split 10 (.leaf 12) (.leaf 15) (.leaf 23) (.split 7 (.split 11 (.leaf 13) (.leaf 41) (.leaf 32) (.leaf 28)) (.leaf 22) (.leaf 16) (.leaf 25)))) (.leaf 8) (.split 18 (.split 10 (.split 7 (.leaf 25) (.leaf 16) (.split 2 (.leaf 34) (.split 0 (.leaf 29) (.leaf 30) (.leaf 11) (.leaf 7)) (.leaf 21) (.leaf 4)) (.leaf 22)) (.leaf 23) (.leaf 12) (.leaf 15)) (.leaf 19) (.leaf 9) (.leaf 3))) (.split 6 (.split 18 (.leaf 3) (.leaf 36) (.leaf 9) (.split 10 (.leaf 15) (.leaf 12) (.leaf 23) (.split 7 (.leaf 22) (.split 11 (.leaf 41) (.leaf 13) (.leaf 32) (.leaf 28)) (.leaf 16) (.leaf 25)))) (.leaf 35) (.leaf 8) (.split 18 (.leaf 19) (.split 10 (.leaf 23) (.split 7 (.leaf 16) (.leaf 25) (.split 2 (.split 0 (.leaf 30) (.leaf 29) (.leaf 11) (.leaf 7)) (.leaf 34) (.leaf 21) (.leaf 4)) (.leaf 22)) (.leaf 12) (.leaf 15)) (.leaf 9) (.leaf 3))) (.leaf 6) (.leaf 5)))
private theorem checked : check (rows tag safe rivals) cert (fun _ => none) = true := by decide
private theorem validRows : ∀ r ∈ rivals, acceptable mask target r := by decide
theorem constraint (w : Sequence n) (d : MarkedUnique 1 mask w target) : w 1 = w 20 → w 6 = w 18 := by
  have h4 := (bits_wc (w 2) (w 4)).mp (d.1.1.2 (arc 2 4) (by decide))
  have h9 := (bits_wc (w 7) (w 9)).mp (d.1.1.2 (arc 7 9) (by decide))
  have h14 := (bits_wc (w 12) (w 14)).mp (d.1.1.2 (arc 12 14) (by decide))
  have h17 := (bits_wc (w 10) (w 17)).mp (d.1.1.2 (arc 10 17) (by decide))
  have h19 := (bits_wc (w 5) (w 19)).mp (d.1.1.2 (arc 5 19) (by decide))
  have h21 := (bits_wc (w 0) (w 21)).mp (d.1.1.2 (arc 0 21) (by decide))
  have code (i : Fin n) : bits (w i) = bits (w (tag i).1) ^^^ (tag i).2 := by
    have choices : ∀ j : Fin n, j = 0 ∨ j = 1 ∨ j = 2 ∨ j = 3 ∨ j = 4 ∨ j = 5 ∨ j = 6 ∨ j = 7 ∨ j = 8 ∨ j = 9 ∨ j = 10 ∨ j = 11 ∨ j = 12 ∨ j = 13 ∨ j = 14 ∨ j = 15 ∨ j = 16 ∨ j = 17 ∨ j = 18 ∨ j = 19 ∨ j = 20 ∨ j = 21 := by decide
    rcases choices i with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> first | assumption | simp [tag]
  obtain ⟨r,hr,h⟩ := restrict_states tag safe rivals cert checked validRows d code
  simp only [safe,List.mem_cons,List.mem_nil_iff,or_false] at hr
  rcases hr with rfl | rfl | rfl | rfl
  · have eq := h ⟨1,20,1⟩ (by decide)
    simp [Atom.holds,toBits] at eq
    intro same
    rw [same] at eq
    exact (by decide : ∀ v : BitVec 2, v ≠ v ^^^ 1) _ eq |> False.elim
  · have eq := h ⟨1,20,2⟩ (by decide)
    simp [Atom.holds,toBits] at eq
    intro same
    rw [same] at eq
    exact (by decide : ∀ v : BitVec 2, v ≠ v ^^^ 2) _ eq |> False.elim
  · have eq := h ⟨1,20,3⟩ (by decide)
    simp [Atom.holds,toBits] at eq
    intro same
    rw [same] at eq
    exact (by decide : ∀ v : BitVec 2, v ≠ v ^^^ 3) _ eq |> False.elim
  · have eq := h ⟨6,18,0⟩ (by decide)
    simp [Atom.holds,toBits] at eq
    intro _; exact bits_inj eq.symm

#print axioms constraint
end RNA.Hairpin.Locality.Windows.Mid
