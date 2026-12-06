import HairpinMinimum.NativeWindowState
namespace RNA.Hairpin.Locality.Windows.Native.Bottom
set_option maxHeartbeats 6000000
set_option maxRecDepth 8192

abbrev n := 33
private def arc (i j : Fin n) (h : i < j := by decide) : Arc n := ⟨i,j,h⟩
def target : SecondaryStructure n := ⟨{arc 0 32, arc 1 24, arc 2 16, arc 5 8, arc 11 14, arc 19 22, arc 27 30},by decide,by decide⟩
def mask (i : Fin n) := decide (i.val ∈ ([3, 4, 6, 7, 10, 12, 13, 18, 20, 21, 26, 28, 29] : List Nat))
def before : List Nat := [0, 25, 27, 30, 31, 32, 1, 17, 19, 22, 23, 24]
def after : List Nat := [0, 25, 27, 30, 31, 32, 1, 17, 19, 22, 23, 24]

private def tag : Tag n := fun i =>
  match i.val with
  | 8 => ⟨5,1⟩
  | 14 => ⟨11,1⟩
  | 16 => ⟨2,1⟩
  | 22 => ⟨19,1⟩
  | 24 => ⟨1,1⟩
  | 30 => ⟨27,1⟩
  | 32 => ⟨0,1⟩
  | _ => ⟨i,0⟩

private def rivals : List (Rival n) := [
  ⟨[arc 8 15],⟨{arc 0 32, arc 1 24, arc 2 16, arc 8 15, arc 11 14, arc 19 22, arc 27 30},by decide,by decide⟩⟩,
  ⟨[arc 9 14],⟨{arc 0 32, arc 1 24, arc 2 16, arc 5 8, arc 9 14, arc 19 22, arc 27 30},by decide,by decide⟩⟩,
  ⟨[arc 9 16],⟨{arc 0 32, arc 1 24, arc 5 8, arc 9 16, arc 11 14, arc 19 22, arc 27 30},by decide,by decide⟩⟩,
  ⟨[arc 16 23],⟨{arc 0 32, arc 1 24, arc 5 8, arc 11 14, arc 16 23, arc 19 22, arc 27 30},by decide,by decide⟩⟩,
  ⟨[arc 2 9],⟨{arc 0 32, arc 1 24, arc 2 9, arc 5 8, arc 11 14, arc 19 22, arc 27 30},by decide,by decide⟩⟩,
  ⟨[arc 2 15],⟨{arc 0 32, arc 1 24, arc 2 15, arc 5 8, arc 11 14, arc 19 22, arc 27 30},by decide,by decide⟩⟩,
  ⟨[arc 5 15],⟨{arc 0 32, arc 1 24, arc 2 16, arc 5 15, arc 11 14, arc 19 22, arc 27 30},by decide,by decide⟩⟩,
  ⟨[arc 9 17],⟨{arc 0 32, arc 1 24, arc 5 8, arc 9 17, arc 11 14, arc 19 22, arc 27 30},by decide,by decide⟩⟩,
  ⟨[arc 5 9],⟨{arc 0 32, arc 1 24, arc 2 16, arc 5 9, arc 11 14, arc 19 22, arc 27 30},by decide,by decide⟩⟩,
  ⟨[arc 1 15, arc 16 24],⟨{arc 0 32, arc 1 15, arc 5 8, arc 11 14, arc 16 24, arc 19 22, arc 27 30},by decide,by decide⟩⟩,
  ⟨[arc 9 15],⟨{arc 0 32, arc 1 24, arc 2 16, arc 5 8, arc 9 15, arc 11 14, arc 19 22},by decide,by decide⟩⟩,
  ⟨[arc 5 14, arc 8 11],⟨{arc 0 32, arc 1 24, arc 2 16, arc 5 14, arc 8 11, arc 19 22, arc 27 30},by decide,by decide⟩⟩,
  ⟨[arc 11 15],⟨{arc 0 32, arc 1 24, arc 2 16, arc 5 8, arc 11 15, arc 19 22, arc 27 30},by decide,by decide⟩⟩,
  ⟨[arc 2 17],⟨{arc 0 32, arc 1 24, arc 2 17, arc 5 8, arc 11 14, arc 19 22, arc 27 30},by decide,by decide⟩⟩,
  ⟨[arc 2 22, arc 16 19],⟨{arc 0 32, arc 1 24, arc 2 22, arc 5 8, arc 11 14, arc 16 19, arc 27 30},by decide,by decide⟩⟩,
  ⟨[arc 1 14, arc 2 11, arc 16 24],⟨{arc 0 32, arc 1 14, arc 2 11, arc 5 8, arc 16 24, arc 19 22, arc 27 30},by decide,by decide⟩⟩,
  ⟨[arc 2 5, arc 8 16],⟨{arc 0 32, arc 1 24, arc 2 5, arc 8 16, arc 11 14, arc 19 22, arc 27 30},by decide,by decide⟩⟩]

private def tree : WordCover.Tree := .split 0 (.split 1 (.leaf 12) (.split 19 (.leaf 18) (.split 27 (.split 25 (.leaf 30) (.leaf 31) (.split 17 (.leaf 16) (.leaf 17) (.split 2 (.split 23 (.leaf 25) (.leaf 26) (.split 9 (.leaf 34) (.leaf 36) (.split 15 (.leaf 41) (.leaf 37) (.split 5 (.split 11 (.leaf 43) (.leaf 47) (.leaf 33) (.leaf 44)) (.leaf 48) (.leaf 32) (.leaf 38)) (.leaf 42)) (.leaf 39)) (.leaf 24)) (.leaf 46) (.split 23 (.leaf 25) (.leaf 26) (.leaf 35) (.leaf 24)) (.leaf 45)) (.leaf 15)) (.split 17 (.leaf 17) (.leaf 16) (.leaf 15) (.split 2 (.split 23 (.leaf 26) (.leaf 25) (.leaf 24) (.split 9 (.leaf 34) (.leaf 36) (.leaf 39) (.split 15 (.leaf 41) (.leaf 37) (.leaf 42) (.split 5 (.split 11 (.leaf 43) (.leaf 47) (.leaf 44) (.leaf 33)) (.leaf 48) (.leaf 38) (.leaf 32))))) (.leaf 46) (.leaf 45) (.split 23 (.leaf 26) (.leaf 25) (.leaf 24) (.leaf 35))))) (.leaf 0) (.leaf 1) (.leaf 2)) (.leaf 19) (.leaf 20)) (.leaf 13) (.leaf 14)) (.split 1 (.split 19 (.split 27 (.leaf 0) (.split 25 (.leaf 31) (.leaf 30) (.split 17 (.leaf 16) (.leaf 17) (.split 2 (.leaf 46) (.split 23 (.leaf 25) (.leaf 26) (.split 9 (.leaf 36) (.leaf 34) (.split 15 (.leaf 37) (.leaf 41) (.split 5 (.leaf 48) (.split 11 (.leaf 47) (.leaf 43) (.leaf 33) (.leaf 44)) (.leaf 32) (.leaf 38)) (.leaf 42)) (.leaf 39)) (.leaf 24)) (.split 23 (.leaf 25) (.leaf 26) (.leaf 35) (.leaf 24)) (.leaf 45)) (.leaf 15)) (.split 17 (.leaf 17) (.leaf 16) (.leaf 15) (.split 2 (.leaf 46) (.split 23 (.leaf 26) (.leaf 25) (.leaf 24) (.split 9 (.leaf 36) (.leaf 34) (.leaf 39) (.split 15 (.leaf 37) (.leaf 41) (.leaf 42) (.split 5 (.leaf 48) (.split 11 (.leaf 47) (.leaf 43) (.leaf 44) (.leaf 33)) (.leaf 38) (.leaf 32))))) (.leaf 45) (.split 23 (.leaf 26) (.leaf 25) (.leaf 24) (.leaf 35))))) (.leaf 2) (.leaf 1)) (.leaf 18) (.leaf 20) (.leaf 19)) (.leaf 12) (.leaf 14) (.leaf 13)) (.split 1 (.leaf 13) (.leaf 14) (.leaf 12) (.split 19 (.leaf 19) (.leaf 20) (.leaf 18) (.split 27 (.leaf 1) (.leaf 2) (.split 25 (.split 17 (.split 2 (.split 23 (.leaf 35) (.leaf 24) (.leaf 25) (.leaf 26)) (.leaf 45) (.split 23 (.split 9 (.split 15 (.split 5 (.leaf 32) (.leaf 38) (.split 11 (.leaf 33) (.leaf 44) (.leaf 43) (.leaf 47)) (.leaf 48)) (.leaf 42) (.leaf 41) (.leaf 37)) (.leaf 39) (.leaf 34) (.leaf 36)) (.leaf 24) (.leaf 25) (.leaf 26)) (.leaf 46)) (.leaf 15) (.leaf 16) (.leaf 17)) (.split 17 (.leaf 15) (.split 2 (.leaf 45) (.split 23 (.leaf 24) (.leaf 35) (.leaf 26) (.leaf 25)) (.split 23 (.leaf 24) (.split 9 (.leaf 39) (.split 15 (.leaf 42) (.split 5 (.leaf 38) (.leaf 32) (.split 11 (.leaf 44) (.leaf 33) (.leaf 43) (.leaf 47)) (.leaf 48)) (.leaf 41) (.leaf 37)) (.leaf 34) (.leaf 36)) (.leaf 26) (.leaf 25)) (.leaf 46)) (.leaf 17) (.leaf 16)) (.leaf 30) (.leaf 31)) (.leaf 0)))) (.split 1 (.leaf 14) (.leaf 13) (.split 19 (.leaf 20) (.leaf 19) (.split 27 (.leaf 2) (.leaf 1) (.leaf 0) (.split 25 (.split 17 (.split 2 (.split 23 (.leaf 35) (.leaf 24) (.leaf 25) (.leaf 26)) (.leaf 45) (.leaf 46) (.split 23 (.split 9 (.split 15 (.split 5 (.leaf 32) (.leaf 38) (.leaf 48) (.split 11 (.leaf 33) (.leaf 44) (.leaf 47) (.leaf 43))) (.leaf 42) (.leaf 37) (.leaf 41)) (.leaf 39) (.leaf 36) (.leaf 34)) (.leaf 24) (.leaf 25) (.leaf 26))) (.leaf 15) (.leaf 16) (.leaf 17)) (.split 17 (.leaf 15) (.split 2 (.leaf 45) (.split 23 (.leaf 24) (.leaf 35) (.leaf 26) (.leaf 25)) (.leaf 46) (.split 23 (.leaf 24) (.split 9 (.leaf 39) (.split 15 (.leaf 42) (.split 5 (.leaf 38) (.leaf 32) (.leaf 48) (.split 11 (.leaf 44) (.leaf 33) (.leaf 47) (.leaf 43))) (.leaf 37) (.leaf 41)) (.leaf 36) (.leaf 34)) (.leaf 26) (.leaf 25))) (.leaf 17) (.leaf 16)) (.leaf 31) (.leaf 30))) (.leaf 18)) (.leaf 12))

private def packed : Array (List Atom) := #[[⟨0,27,1⟩], [⟨0,27,2⟩], [⟨0,27,3⟩], [⟨0,27,1⟩], [⟨0,27,3⟩], [⟨0,27,2⟩], [⟨25,31,1⟩], [⟨25,31,2⟩], [⟨25,31,3⟩], [⟨0,0,1⟩], [⟨0,0,3⟩], [⟨0,0,2⟩], [⟨0,1,0⟩], [⟨0,1,2⟩], [⟨0,1,3⟩], [⟨25,17,1⟩], [⟨25,17,2⟩], [⟨25,17,3⟩], [⟨0,19,0⟩], [⟨0,19,2⟩], [⟨0,19,3⟩], [⟨0,19,0⟩], [⟨0,19,3⟩], [⟨0,19,2⟩], [⟨25,23,1⟩], [⟨25,23,2⟩], [⟨25,23,3⟩], [⟨0,1,0⟩], [⟨0,1,3⟩], [⟨0,1,2⟩], [⟨0,25,0⟩], [⟨0,25,1⟩], [⟨5,15,0⟩], [⟨9,11,0⟩], [⟨9,2,0⟩], [⟨2,23,0⟩], [⟨2,9,1⟩], [⟨2,15,1⟩], [⟨5,15,1⟩], [⟨9,17,1⟩], [⟨5,9,1⟩], [⟨1,15,1⟩, ⟨2,1,1⟩], [⟨9,15,1⟩], [⟨5,11,0⟩, ⟨5,11,0⟩], [⟨11,15,1⟩], [⟨2,17,1⟩], [⟨2,19,0⟩, ⟨2,19,0⟩], [⟨1,11,0⟩, ⟨2,11,1⟩, ⟨2,1,1⟩], [⟨2,5,1⟩, ⟨5,2,1⟩]]
private theorem packed_eq : allRows tag (badRows before) rivals = packed := by decide
private theorem checked : check (allRows tag (badRows before) rivals) tree (fun _ => none) = true := by
  rw [packed_eq]
  decide +kernel
private theorem validRows : ∀ r ∈ rivals, acceptable mask target r 2 := by decide

theorem constraint (w : Sequence n) (design : MarkedUnique 2 mask w target) :
    ¬ State (toBits w) before := by
  have h8 := (bits_wc (w 5) (w 8)).mp (design.1.1.2 (arc 5 8) (by decide))
  have h14 := (bits_wc (w 11) (w 14)).mp (design.1.1.2 (arc 11 14) (by decide))
  have h16 := (bits_wc (w 2) (w 16)).mp (design.1.1.2 (arc 2 16) (by decide))
  have h22 := (bits_wc (w 19) (w 22)).mp (design.1.1.2 (arc 19 22) (by decide))
  have h24 := (bits_wc (w 1) (w 24)).mp (design.1.1.2 (arc 1 24) (by decide))
  have h30 := (bits_wc (w 27) (w 30)).mp (design.1.1.2 (arc 27 30) (by decide))
  have h32 := (bits_wc (w 0) (w 32)).mp (design.1.1.2 (arc 0 32) (by decide))
  have code (i : Fin n) : bits (w i) = bits (w (tag i).1) ^^^ (tag i).2 := by
    have choices : ∀ i : Fin n, i = 0 ∨ i = 1 ∨ i = 2 ∨ i = 3 ∨ i = 4 ∨ i = 5 ∨ i = 6 ∨ i = 7 ∨ i = 8 ∨ i = 9 ∨ i = 10 ∨ i = 11 ∨ i = 12 ∨ i = 13 ∨ i = 14 ∨ i = 15 ∨ i = 16 ∨ i = 17 ∨ i = 18 ∨ i = 19 ∨ i = 20 ∨ i = 21 ∨ i = 22 ∨ i = 23 ∨ i = 24 ∨ i = 25 ∨ i = 26 ∨ i = 27 ∨ i = 28 ∨ i = 29 ∨ i = 30 ∨ i = 31 ∨ i = 32 := by decide
    rcases choices i with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> first | assumption | simp [tag]
  obtain ⟨row,hr,hit⟩ := certify tag (badRows before) rivals tree checked validRows design code
  exact bad_excludes hr hit

#print axioms constraint
end RNA.Hairpin.Locality.Windows.Native.Bottom
