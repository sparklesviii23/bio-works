import HairpinMinimum.NativeWindowState
namespace RNA.Hairpin.Locality.Windows.Native.Middle
set_option maxHeartbeats 6000000
set_option maxRecDepth 8192

abbrev n := 29
private def arc (i j : Fin n) (h : i < j := by decide) : Arc n := ⟨i,j,h⟩
def target : SecondaryStructure n := ⟨{arc 0 28, arc 1 20, arc 2 12, arc 7 10, arc 15 18, arc 23 26},by decide,by decide⟩
def mask (i : Fin n) := decide (i.val ∈ ([3, 4, 6, 8, 9, 14, 16, 17, 22, 24, 25] : List Nat))
def before : List Nat := [0, 21, 23, 26, 27, 28, 1, 13, 15, 18, 19, 20]
def after : List Nat := [1, 13, 15, 18, 19, 20, 2, 5, 7, 10, 11, 12]

private def tag : Tag n := fun i =>
  match i.val with
  | 10 => ⟨7,1⟩
  | 12 => ⟨2,1⟩
  | 18 => ⟨15,1⟩
  | 20 => ⟨1,1⟩
  | 26 => ⟨23,1⟩
  | 28 => ⟨0,1⟩
  | _ => ⟨i,0⟩

private def rivals : List (Rival n) := [
  ⟨[arc 5 10],⟨{arc 0 28, arc 1 20, arc 2 12, arc 5 10, arc 15 18, arc 23 26},by decide,by decide⟩⟩,
  ⟨[arc 5 12],⟨{arc 0 28, arc 1 20, arc 5 12, arc 7 10, arc 15 18, arc 23 26},by decide,by decide⟩⟩,
  ⟨[arc 7 11],⟨{arc 0 28, arc 1 20, arc 2 12, arc 7 11, arc 15 18, arc 23 26},by decide,by decide⟩⟩,
  ⟨[arc 12 19],⟨{arc 0 28, arc 1 20, arc 7 10, arc 12 19, arc 15 18, arc 23 26},by decide,by decide⟩⟩,
  ⟨[arc 2 5],⟨{arc 0 28, arc 1 20, arc 2 5, arc 7 10, arc 15 18, arc 23 26},by decide,by decide⟩⟩,
  ⟨[arc 5 11],⟨{arc 0 28, arc 1 20, arc 2 12, arc 5 11, arc 7 10, arc 15 18},by decide,by decide⟩⟩,
  ⟨[arc 1 10, arc 2 7, arc 12 20],⟨{arc 0 28, arc 1 10, arc 2 7, arc 12 20, arc 15 18, arc 23 26},by decide,by decide⟩⟩,
  ⟨[arc 5 13],⟨{arc 0 28, arc 1 20, arc 5 13, arc 7 10, arc 15 18, arc 23 26},by decide,by decide⟩⟩,
  ⟨[arc 1 11, arc 12 20],⟨{arc 0 28, arc 1 11, arc 7 10, arc 12 20, arc 15 18, arc 23 26},by decide,by decide⟩⟩,
  ⟨[arc 2 11],⟨{arc 0 28, arc 1 20, arc 2 11, arc 7 10, arc 15 18, arc 23 26},by decide,by decide⟩⟩,
  ⟨[arc 2 13],⟨{arc 0 28, arc 1 20, arc 2 13, arc 7 10, arc 15 18, arc 23 26},by decide,by decide⟩⟩,
  ⟨[arc 2 18, arc 12 15],⟨{arc 0 28, arc 1 20, arc 2 18, arc 7 10, arc 12 15, arc 23 26},by decide,by decide⟩⟩]

private def tree : WordCover.Tree := .split 0 (.split 1 (.leaf 12) (.split 15 (.leaf 18) (.split 23 (.split 21 (.leaf 30) (.leaf 31) (.split 13 (.leaf 16) (.leaf 17) (.split 2 (.split 19 (.leaf 25) (.leaf 26) (.split 5 (.leaf 35) (.leaf 38) (.split 11 (.leaf 42) (.leaf 43) (.split 7 (.leaf 33) (.leaf 40) (.leaf 34) (.leaf 36)) (.leaf 39)) (.leaf 41)) (.leaf 24)) (.leaf 45) (.split 19 (.leaf 25) (.leaf 26) (.leaf 37) (.leaf 24)) (.leaf 44)) (.leaf 15)) (.split 13 (.leaf 17) (.leaf 16) (.leaf 15) (.split 2 (.split 19 (.leaf 26) (.leaf 25) (.leaf 24) (.split 5 (.leaf 35) (.leaf 38) (.leaf 41) (.split 11 (.leaf 42) (.leaf 43) (.leaf 39) (.split 7 (.leaf 32) (.leaf 40) (.leaf 36) (.leaf 34))))) (.leaf 45) (.leaf 44) (.split 19 (.leaf 26) (.leaf 25) (.leaf 24) (.leaf 37))))) (.leaf 0) (.leaf 1) (.leaf 2)) (.leaf 19) (.leaf 20)) (.leaf 13) (.leaf 14)) (.split 1 (.split 15 (.split 23 (.leaf 0) (.split 21 (.leaf 31) (.leaf 30) (.split 13 (.leaf 16) (.leaf 17) (.split 2 (.leaf 45) (.split 19 (.leaf 25) (.leaf 26) (.split 5 (.leaf 38) (.leaf 35) (.split 11 (.leaf 43) (.leaf 42) (.split 7 (.leaf 40) (.leaf 32) (.leaf 34) (.leaf 36)) (.leaf 39)) (.leaf 41)) (.leaf 24)) (.split 19 (.leaf 25) (.leaf 26) (.leaf 37) (.leaf 24)) (.leaf 44)) (.leaf 15)) (.split 13 (.leaf 17) (.leaf 16) (.leaf 15) (.split 2 (.leaf 45) (.split 19 (.leaf 26) (.leaf 25) (.leaf 24) (.split 5 (.leaf 38) (.leaf 35) (.leaf 41) (.split 11 (.leaf 43) (.leaf 42) (.leaf 39) (.split 7 (.leaf 40) (.leaf 33) (.leaf 36) (.leaf 34))))) (.leaf 44) (.split 19 (.leaf 26) (.leaf 25) (.leaf 24) (.leaf 37))))) (.leaf 2) (.leaf 1)) (.leaf 18) (.leaf 20) (.leaf 19)) (.leaf 12) (.leaf 14) (.leaf 13)) (.split 1 (.leaf 13) (.leaf 14) (.leaf 12) (.split 15 (.leaf 19) (.leaf 20) (.leaf 18) (.split 23 (.leaf 1) (.leaf 2) (.split 21 (.split 13 (.split 2 (.split 19 (.leaf 37) (.leaf 24) (.leaf 25) (.leaf 26)) (.leaf 44) (.split 19 (.split 5 (.split 11 (.split 7 (.leaf 34) (.leaf 36) (.leaf 33) (.leaf 40)) (.leaf 39) (.leaf 42) (.leaf 43)) (.leaf 41) (.leaf 35) (.leaf 38)) (.leaf 24) (.leaf 25) (.leaf 26)) (.leaf 45)) (.leaf 15) (.leaf 16) (.leaf 17)) (.split 13 (.leaf 15) (.split 2 (.leaf 44) (.split 19 (.leaf 24) (.leaf 37) (.leaf 26) (.leaf 25)) (.split 19 (.leaf 24) (.split 5 (.leaf 41) (.split 11 (.leaf 39) (.split 7 (.leaf 36) (.leaf 34) (.leaf 32) (.leaf 40)) (.leaf 42) (.leaf 43)) (.leaf 35) (.leaf 38)) (.leaf 26) (.leaf 25)) (.leaf 45)) (.leaf 17) (.leaf 16)) (.leaf 30) (.leaf 31)) (.leaf 0)))) (.split 1 (.leaf 14) (.leaf 13) (.split 15 (.leaf 20) (.leaf 19) (.split 23 (.leaf 2) (.leaf 1) (.leaf 0) (.split 21 (.split 13 (.split 2 (.split 19 (.leaf 37) (.leaf 24) (.leaf 25) (.leaf 26)) (.leaf 44) (.leaf 45) (.split 19 (.split 5 (.split 11 (.split 7 (.leaf 34) (.leaf 36) (.leaf 40) (.leaf 32)) (.leaf 39) (.leaf 43) (.leaf 42)) (.leaf 41) (.leaf 38) (.leaf 35)) (.leaf 24) (.leaf 25) (.leaf 26))) (.leaf 15) (.leaf 16) (.leaf 17)) (.split 13 (.leaf 15) (.split 2 (.leaf 44) (.split 19 (.leaf 24) (.leaf 37) (.leaf 26) (.leaf 25)) (.leaf 45) (.split 19 (.leaf 24) (.split 5 (.leaf 41) (.split 11 (.leaf 39) (.split 7 (.leaf 36) (.leaf 34) (.leaf 40) (.leaf 33)) (.leaf 43) (.leaf 42)) (.leaf 38) (.leaf 35)) (.leaf 26) (.leaf 25))) (.leaf 17) (.leaf 16)) (.leaf 31) (.leaf 30))) (.leaf 18)) (.leaf 12))

private def packed : Array (List Atom) := #[[⟨0,23,1⟩], [⟨0,23,2⟩], [⟨0,23,3⟩], [⟨0,23,1⟩], [⟨0,23,3⟩], [⟨0,23,2⟩], [⟨21,27,1⟩], [⟨21,27,2⟩], [⟨21,27,3⟩], [⟨0,0,1⟩], [⟨0,0,3⟩], [⟨0,0,2⟩], [⟨0,1,0⟩], [⟨0,1,2⟩], [⟨0,1,3⟩], [⟨21,13,1⟩], [⟨21,13,2⟩], [⟨21,13,3⟩], [⟨0,15,0⟩], [⟨0,15,2⟩], [⟨0,15,3⟩], [⟨0,15,0⟩], [⟨0,15,3⟩], [⟨0,15,2⟩], [⟨21,19,1⟩], [⟨21,19,2⟩], [⟨21,19,3⟩], [⟨0,1,0⟩], [⟨0,1,3⟩], [⟨0,1,2⟩], [⟨0,21,0⟩], [⟨0,21,1⟩], [⟨1,15,0⟩, ⟨1,15,0⟩, ⟨13,19,0⟩, ⟨1,1,0⟩, ⟨1,2,1⟩, ⟨13,5,0⟩, ⟨1,7,1⟩, ⟨1,7,1⟩, ⟨13,11,0⟩, ⟨1,2,1⟩, ⟨1,13,2⟩], [⟨1,15,0⟩, ⟨1,15,0⟩, ⟨13,19,0⟩, ⟨1,1,0⟩, ⟨1,2,1⟩, ⟨13,5,0⟩, ⟨1,7,1⟩, ⟨1,7,1⟩, ⟨13,11,0⟩, ⟨1,2,1⟩, ⟨1,13,3⟩], [⟨5,7,0⟩], [⟨5,2,0⟩], [⟨7,11,1⟩], [⟨2,19,0⟩], [⟨2,5,1⟩], [⟨5,11,1⟩], [⟨1,7,0⟩, ⟨2,7,1⟩, ⟨2,1,1⟩], [⟨5,13,1⟩], [⟨1,11,1⟩, ⟨2,1,1⟩], [⟨2,11,1⟩], [⟨2,13,1⟩], [⟨2,15,0⟩, ⟨2,15,0⟩]]
private theorem packed_eq : allRows tag (badRows before ++ goodRows after) rivals = packed := by decide
private theorem checked : check (allRows tag (badRows before ++ goodRows after) rivals) tree (fun _ => none) = true := by
  rw [packed_eq]
  decide +kernel
private theorem validRows : ∀ r ∈ rivals, acceptable mask target r 2 := by decide

theorem constraint (w : Sequence n) (design : MarkedUnique 2 mask w target) :
    State (toBits w) before → State (toBits w) after := by
  have h10 := (bits_wc (w 7) (w 10)).mp (design.1.1.2 (arc 7 10) (by decide))
  have h12 := (bits_wc (w 2) (w 12)).mp (design.1.1.2 (arc 2 12) (by decide))
  have h18 := (bits_wc (w 15) (w 18)).mp (design.1.1.2 (arc 15 18) (by decide))
  have h20 := (bits_wc (w 1) (w 20)).mp (design.1.1.2 (arc 1 20) (by decide))
  have h26 := (bits_wc (w 23) (w 26)).mp (design.1.1.2 (arc 23 26) (by decide))
  have h28 := (bits_wc (w 0) (w 28)).mp (design.1.1.2 (arc 0 28) (by decide))
  have code (i : Fin n) : bits (w i) = bits (w (tag i).1) ^^^ (tag i).2 := by
    have choices : ∀ i : Fin n, i = 0 ∨ i = 1 ∨ i = 2 ∨ i = 3 ∨ i = 4 ∨ i = 5 ∨ i = 6 ∨ i = 7 ∨ i = 8 ∨ i = 9 ∨ i = 10 ∨ i = 11 ∨ i = 12 ∨ i = 13 ∨ i = 14 ∨ i = 15 ∨ i = 16 ∨ i = 17 ∨ i = 18 ∨ i = 19 ∨ i = 20 ∨ i = 21 ∨ i = 22 ∨ i = 23 ∨ i = 24 ∨ i = 25 ∨ i = 26 ∨ i = 27 ∨ i = 28 := by decide
    rcases choices i with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> first | assumption | simp [tag]
  obtain ⟨row,hr,hit⟩ := certify tag (badRows before ++ goodRows after) rivals tree checked validRows design code
  intro h
  rcases List.mem_append.mp hr with bad | good
  · exact (bad_excludes bad hit h).elim
  · exact ⟨row,good,hit⟩

#print axioms constraint
end RNA.Hairpin.Locality.Windows.Native.Middle
