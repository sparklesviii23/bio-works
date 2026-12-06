import HairpinMinimum.WindowRules
namespace RNA.Hairpin.Locality.Windows.Bot
set_option maxHeartbeats 6000000
set_option maxRecDepth 8192
abbrev n := 25
private def arc (i j : Fin n) (h : i < j := by decide) : Arc n := ⟨i,j,h⟩
def target : SecondaryStructure n := ⟨{arc 0 24, arc 2 4, arc 5 22, arc 7 9, arc 10 20, arc 12 14, arc 17 19},by decide,by decide⟩
def mask (i : Fin n) := decide (i.val ∈ ([3, 8, 13, 16, 18] : List Nat))
private def tag : Tag n := fun i =>
  match i.val with
  | 4 => ⟨2,1⟩
  | 9 => ⟨7,1⟩
  | 14 => ⟨12,1⟩
  | 19 => ⟨17,1⟩
  | 20 => ⟨10,1⟩
  | 22 => ⟨5,1⟩
  | 24 => ⟨0,1⟩
  | _ => ⟨i,0⟩
private def safe : List (List Atom) := [[⟨1,23,1⟩], [⟨1,23,2⟩], [⟨1,23,3⟩]]
private def rivals : List (Rival n) := [
  ⟨[arc 1 4],⟨{arc 0 24, arc 1 4, arc 5 22, arc 7 9, arc 10 20, arc 12 14, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 1 22],⟨{arc 0 24, arc 1 22, arc 2 4, arc 7 9, arc 10 20, arc 12 14, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 1 5],⟨{arc 0 24, arc 1 5, arc 2 4, arc 7 9, arc 10 20, arc 12 14, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 1 24],⟨{arc 1 24, arc 2 4, arc 5 22, arc 7 9, arc 10 20, arc 12 14, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 1 6],⟨{arc 0 24, arc 1 6, arc 2 4, arc 7 9, arc 10 20, arc 12 14, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 1 21],⟨{arc 0 24, arc 1 21, arc 2 4, arc 7 9, arc 10 20, arc 12 14, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 1 23],⟨{arc 0 24, arc 1 23, arc 2 4, arc 5 22, arc 7 9, arc 10 20, arc 12 14},by decide,by decide⟩⟩,
  ⟨[arc 0 23],⟨{arc 0 23, arc 2 4, arc 5 22, arc 7 9, arc 10 20, arc 12 14, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 6 10],⟨{arc 0 24, arc 2 4, arc 5 22, arc 6 10, arc 7 9, arc 12 14, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 6 11],⟨{arc 0 24, arc 2 4, arc 5 22, arc 6 11, arc 7 9, arc 12 14, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 6 15],⟨{arc 0 24, arc 2 4, arc 5 22, arc 6 15, arc 7 9, arc 12 14, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 6 20],⟨{arc 0 24, arc 2 4, arc 5 22, arc 6 20, arc 7 9, arc 12 14, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 7 21],⟨{arc 0 24, arc 2 4, arc 5 22, arc 7 21, arc 10 20, arc 12 14, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 11 17],⟨{arc 0 24, arc 2 4, arc 5 22, arc 7 9, arc 10 20, arc 11 17, arc 12 14},by decide,by decide⟩⟩,
  ⟨[arc 11 19],⟨{arc 0 24, arc 2 4, arc 5 22, arc 7 9, arc 10 20, arc 11 19, arc 12 14},by decide,by decide⟩⟩,
  ⟨[arc 12 15],⟨{arc 0 24, arc 2 4, arc 5 22, arc 7 9, arc 10 20, arc 12 15, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 15 19],⟨{arc 0 24, arc 2 4, arc 5 22, arc 7 9, arc 10 20, arc 12 14, arc 15 19},by decide,by decide⟩⟩,
  ⟨[arc 15 17],⟨{arc 0 24, arc 2 4, arc 5 22, arc 7 9, arc 10 20, arc 12 14, arc 15 17},by decide,by decide⟩⟩,
  ⟨[arc 2 23],⟨{arc 0 24, arc 2 23, arc 5 22, arc 7 9, arc 10 20, arc 12 14, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 5 23],⟨{arc 0 24, arc 2 4, arc 5 23, arc 7 9, arc 10 20, arc 12 14, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 6 9],⟨{arc 0 24, arc 2 4, arc 5 22, arc 6 9, arc 10 20, arc 12 14, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 5 21],⟨{arc 0 24, arc 2 4, arc 5 21, arc 7 9, arc 10 20, arc 12 14, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 10 21],⟨{arc 0 24, arc 2 4, arc 5 22, arc 7 9, arc 10 21, arc 12 14, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 11 14],⟨{arc 0 24, arc 2 4, arc 5 22, arc 7 9, arc 10 20, arc 11 14, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 9 21],⟨{arc 0 24, arc 2 4, arc 5 22, arc 9 21, arc 10 20, arc 12 14, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 0 2, arc 4 24],⟨{arc 0 2, arc 4 24, arc 5 22, arc 7 9, arc 10 20, arc 12 14, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 0 5, arc 22 24],⟨{arc 0 5, arc 2 4, arc 7 9, arc 10 20, arc 12 14, arc 17 19, arc 22 24},by decide,by decide⟩⟩,
  ⟨[arc 4 23],⟨{arc 0 24, arc 4 23, arc 5 22, arc 7 9, arc 10 20, arc 12 14, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 10 12, arc 14 20],⟨{arc 0 24, arc 2 4, arc 5 22, arc 7 9, arc 10 12, arc 14 20, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 11 20],⟨{arc 0 24, arc 2 4, arc 5 22, arc 7 9, arc 11 20, arc 12 14, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 11 15],⟨{arc 0 24, arc 2 4, arc 5 22, arc 7 9, arc 10 20, arc 11 15, arc 12 14},by decide,by decide⟩⟩,
  ⟨[arc 10 15],⟨{arc 0 24, arc 2 4, arc 5 22, arc 7 9, arc 10 15, arc 12 14, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 12 19, arc 14 17],⟨{arc 0 24, arc 2 4, arc 5 22, arc 7 9, arc 10 20, arc 12 19, arc 14 17},by decide,by decide⟩⟩,
  ⟨[arc 2 22, arc 4 21],⟨{arc 0 24, arc 2 22, arc 4 21, arc 7 9, arc 10 20, arc 12 14, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 6 21],⟨{arc 0 24, arc 2 4, arc 5 22, arc 6 21, arc 7 9, arc 10 20, arc 12 14},by decide,by decide⟩⟩,
  ⟨[arc 6 22],⟨{arc 0 24, arc 2 4, arc 6 22, arc 7 9, arc 10 20, arc 12 14, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 6 23],⟨{arc 0 24, arc 2 4, arc 6 23, arc 7 9, arc 10 20, arc 12 14, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 7 20, arc 9 19, arc 10 17],⟨{arc 0 24, arc 2 4, arc 5 22, arc 7 20, arc 9 19, arc 10 17, arc 12 14},by decide,by decide⟩⟩,
  ⟨[arc 5 7, arc 9 22],⟨{arc 0 24, arc 2 4, arc 5 7, arc 9 22, arc 10 20, arc 12 14, arc 17 19},by decide,by decide⟩⟩,
  ⟨[arc 5 10, arc 20 22],⟨{arc 0 24, arc 2 4, arc 5 10, arc 7 9, arc 12 14, arc 17 19, arc 20 22},by decide,by decide⟩⟩,
  ⟨[arc 1 20, arc 5 11],⟨{arc 0 24, arc 1 20, arc 2 4, arc 5 11, arc 7 9, arc 12 14, arc 17 19},by decide,by decide⟩⟩]
private def cert : RNA.Hairpin.WordCover.Tree := .split 1 (.split 23 (.split 5 (.leaf 4) (.leaf 5) (.split 6 (.split 10 (.leaf 14) (.leaf 11) (.split 21 (.split 7 (.leaf 23) (.leaf 15) (.split 2 (.leaf 3) (.leaf 21) (.split 0 (.leaf 6) (.leaf 10) (.split 11 (.split 15 (.split 17 (.leaf 17) (.leaf 16) (.split 12 (.leaf 26) (.leaf 18) (.leaf 35) (.leaf 31)) (.leaf 40)) (.leaf 13) (.split 17 (.leaf 17) (.leaf 16) (.leaf 19) (.leaf 20)) (.leaf 34)) (.leaf 12) (.leaf 32) (.split 15 (.split 17 (.leaf 19) (.leaf 20) (.leaf 16) (.leaf 17)) (.leaf 13) (.leaf 33) (.leaf 34))) (.leaf 28)) (.split 0 (.leaf 6) (.leaf 10) (.leaf 28) (.leaf 29))) (.leaf 41)) (.leaf 8) (.split 7 (.leaf 23) (.split 2 (.leaf 3) (.leaf 21) (.leaf 36) (.split 0 (.leaf 6) (.leaf 10) (.leaf 28) (.leaf 29))) (.leaf 27) (.leaf 15)) (.leaf 24)) (.leaf 42)) (.leaf 7) (.leaf 38) (.split 10 (.split 21 (.split 7 (.leaf 27) (.leaf 15) (.split 2 (.leaf 3) (.leaf 21) (.split 0 (.leaf 6) (.leaf 10) (.split 11 (.leaf 32) (.split 15 (.leaf 33) (.leaf 34) (.leaf 13) (.split 17 (.leaf 16) (.leaf 17) (.leaf 20) (.leaf 19))) (.leaf 12) (.leaf 43)) (.leaf 28)) (.split 0 (.leaf 6) (.leaf 10) (.leaf 28) (.leaf 29))) (.leaf 23)) (.leaf 8) (.leaf 37) (.leaf 24)) (.split 21 (.leaf 25) (.leaf 8) (.leaf 37) (.leaf 24)) (.leaf 11) (.leaf 14))) (.split 6 (.split 10 (.leaf 14) (.leaf 11) (.leaf 42) (.split 21 (.split 7 (.leaf 23) (.leaf 15) (.leaf 41) (.split 2 (.leaf 3) (.leaf 21) (.split 0 (.leaf 6) (.leaf 10) (.leaf 29) (.leaf 28)) (.split 0 (.leaf 6) (.leaf 10) (.leaf 28) (.split 11 (.split 15 (.split 17 (.leaf 17) (.leaf 16) (.leaf 40) (.split 12 (.leaf 26) (.leaf 18) (.leaf 31) (.leaf 35))) (.leaf 13) (.leaf 34) (.split 17 (.leaf 17) (.leaf 16) (.leaf 20) (.leaf 19))) (.leaf 12) (.split 15 (.split 17 (.leaf 19) (.leaf 20) (.leaf 17) (.leaf 16)) (.leaf 13) (.leaf 34) (.leaf 33)) (.leaf 32))))) (.leaf 8) (.leaf 24) (.split 7 (.leaf 23) (.split 2 (.leaf 3) (.leaf 21) (.split 0 (.leaf 6) (.leaf 10) (.leaf 29) (.leaf 28)) (.leaf 36)) (.leaf 15) (.leaf 27)))) (.leaf 7) (.split 10 (.split 21 (.split 7 (.leaf 27) (.leaf 15) (.leaf 23) (.split 2 (.leaf 3) (.leaf 21) (.split 0 (.leaf 6) (.leaf 10) (.leaf 29) (.leaf 28)) (.split 0 (.leaf 6) (.leaf 10) (.leaf 28) (.split 11 (.leaf 32) (.split 15 (.leaf 33) (.leaf 34) (.split 17 (.leaf 16) (.leaf 17) (.leaf 19) (.leaf 20)) (.leaf 13)) (.leaf 43) (.leaf 12))))) (.leaf 8) (.leaf 24) (.leaf 37)) (.split 21 (.leaf 25) (.leaf 8) (.leaf 24) (.leaf 37)) (.leaf 14) (.leaf 11)) (.leaf 38))) (.leaf 0) (.leaf 1) (.leaf 2)) (.split 23 (.leaf 0) (.split 5 (.leaf 5) (.leaf 4) (.split 6 (.leaf 7) (.split 10 (.leaf 11) (.leaf 14) (.split 21 (.leaf 8) (.split 7 (.leaf 15) (.leaf 23) (.split 2 (.leaf 21) (.leaf 3) (.split 0 (.leaf 10) (.leaf 6) (.split 11 (.leaf 12) (.split 15 (.leaf 13) (.split 17 (.leaf 16) (.leaf 17) (.split 12 (.leaf 18) (.leaf 26) (.leaf 35) (.leaf 31)) (.leaf 40)) (.split 17 (.leaf 16) (.leaf 17) (.leaf 19) (.leaf 20)) (.leaf 34)) (.leaf 32) (.split 15 (.leaf 13) (.split 17 (.leaf 20) (.leaf 19) (.leaf 16) (.leaf 17)) (.leaf 33) (.leaf 34))) (.leaf 28)) (.split 0 (.leaf 10) (.leaf 6) (.leaf 28) (.leaf 29))) (.leaf 41)) (.split 7 (.split 2 (.leaf 21) (.leaf 3) (.leaf 36) (.split 0 (.leaf 10) (.leaf 6) (.leaf 28) (.leaf 29))) (.leaf 23) (.leaf 27) (.leaf 15)) (.leaf 24)) (.leaf 42)) (.leaf 38) (.split 10 (.split 21 (.leaf 8) (.leaf 25) (.leaf 37) (.leaf 24)) (.split 21 (.leaf 8) (.split 7 (.leaf 15) (.leaf 27) (.split 2 (.leaf 21) (.leaf 3) (.split 0 (.leaf 10) (.leaf 6) (.split 11 (.split 15 (.leaf 34) (.leaf 33) (.leaf 13) (.split 17 (.leaf 17) (.leaf 16) (.leaf 20) (.leaf 19))) (.leaf 32) (.leaf 12) (.leaf 43)) (.leaf 28)) (.split 0 (.leaf 10) (.leaf 6) (.leaf 28) (.leaf 29))) (.leaf 23)) (.leaf 37) (.leaf 24)) (.leaf 11) (.leaf 14))) (.split 6 (.leaf 7) (.split 10 (.leaf 11) (.leaf 14) (.leaf 42) (.split 21 (.leaf 8) (.split 7 (.leaf 15) (.leaf 23) (.leaf 41) (.split 2 (.leaf 21) (.leaf 3) (.split 0 (.leaf 10) (.leaf 6) (.leaf 29) (.leaf 28)) (.split 0 (.leaf 10) (.leaf 6) (.leaf 28) (.split 11 (.leaf 12) (.split 15 (.leaf 13) (.split 17 (.leaf 16) (.leaf 17) (.leaf 40) (.split 12 (.leaf 18) (.leaf 26) (.leaf 31) (.leaf 35))) (.leaf 34) (.split 17 (.leaf 16) (.leaf 17) (.leaf 20) (.leaf 19))) (.split 15 (.leaf 13) (.split 17 (.leaf 20) (.leaf 19) (.leaf 17) (.leaf 16)) (.leaf 34) (.leaf 33)) (.leaf 32))))) (.leaf 24) (.split 7 (.split 2 (.leaf 21) (.leaf 3) (.split 0 (.leaf 10) (.leaf 6) (.leaf 29) (.leaf 28)) (.leaf 36)) (.leaf 23) (.leaf 15) (.leaf 27)))) (.split 10 (.split 21 (.leaf 8) (.leaf 25) (.leaf 24) (.leaf 37)) (.split 21 (.leaf 8) (.split 7 (.leaf 15) (.leaf 27) (.leaf 23) (.split 2 (.leaf 21) (.leaf 3) (.split 0 (.leaf 10) (.leaf 6) (.leaf 29) (.leaf 28)) (.split 0 (.leaf 10) (.leaf 6) (.leaf 28) (.split 11 (.split 15 (.leaf 34) (.leaf 33) (.split 17 (.leaf 17) (.leaf 16) (.leaf 19) (.leaf 20)) (.leaf 13)) (.leaf 32) (.leaf 43) (.leaf 12))))) (.leaf 24) (.leaf 37)) (.leaf 14) (.leaf 11)) (.leaf 38))) (.leaf 2) (.leaf 1)) (.split 23 (.leaf 1) (.leaf 2) (.split 5 (.split 6 (.leaf 38) (.split 10 (.leaf 11) (.leaf 14) (.split 21 (.leaf 37) (.leaf 24) (.split 7 (.split 2 (.split 0 (.split 11 (.leaf 12) (.leaf 43) (.leaf 32) (.split 15 (.leaf 13) (.split 17 (.leaf 20) (.leaf 19) (.leaf 16) (.leaf 17)) (.leaf 33) (.leaf 34))) (.leaf 28) (.leaf 6) (.leaf 10)) (.split 0 (.leaf 28) (.leaf 29) (.leaf 6) (.leaf 10)) (.leaf 3) (.leaf 21)) (.leaf 23) (.leaf 27) (.leaf 15)) (.leaf 8)) (.split 21 (.leaf 37) (.leaf 24) (.leaf 25) (.leaf 8))) (.split 10 (.split 21 (.split 7 (.leaf 27) (.leaf 15) (.leaf 23) (.split 2 (.leaf 36) (.split 0 (.leaf 28) (.leaf 29) (.leaf 6) (.leaf 10)) (.leaf 3) (.leaf 21))) (.leaf 24) (.split 7 (.split 2 (.split 0 (.split 11 (.leaf 32) (.split 15 (.leaf 33) (.leaf 34) (.split 17 (.leaf 16) (.leaf 17) (.leaf 19) (.leaf 20)) (.leaf 13)) (.split 15 (.split 17 (.leaf 19) (.leaf 20) (.leaf 17) (.leaf 16)) (.leaf 34) (.split 17 (.split 12 (.leaf 35) (.leaf 31) (.leaf 26) (.leaf 18)) (.leaf 40) (.leaf 17) (.leaf 16)) (.leaf 13)) (.leaf 12)) (.leaf 28) (.leaf 6) (.leaf 10)) (.split 0 (.leaf 28) (.leaf 29) (.leaf 6) (.leaf 10)) (.leaf 3) (.leaf 21)) (.leaf 41) (.leaf 23) (.leaf 15)) (.leaf 8)) (.leaf 42) (.leaf 14) (.leaf 11)) (.leaf 7)) (.split 6 (.split 10 (.leaf 14) (.leaf 11) (.split 21 (.leaf 24) (.leaf 37) (.split 7 (.leaf 23) (.split 2 (.split 0 (.leaf 29) (.leaf 28) (.leaf 6) (.leaf 10)) (.split 0 (.leaf 28) (.split 11 (.leaf 43) (.leaf 12) (.leaf 32) (.split 15 (.split 17 (.leaf 19) (.leaf 20) (.leaf 16) (.leaf 17)) (.leaf 13) (.leaf 33) (.leaf 34))) (.leaf 6) (.leaf 10)) (.leaf 3) (.leaf 21)) (.leaf 27) (.leaf 15)) (.leaf 8)) (.split 21 (.leaf 24) (.leaf 37) (.leaf 25) (.leaf 8))) (.leaf 38) (.split 10 (.leaf 42) (.split 21 (.leaf 24) (.split 7 (.leaf 15) (.leaf 27) (.leaf 23) (.split 2 (.split 0 (.leaf 29) (.leaf 28) (.leaf 6) (.leaf 10)) (.leaf 36) (.leaf 3) (.leaf 21))) (.split 7 (.leaf 41) (.split 2 (.split 0 (.leaf 29) (.leaf 28) (.leaf 6) (.leaf 10)) (.split 0 (.leaf 28) (.split 11 (.split 15 (.leaf 34) (.leaf 33) (.split 17 (.leaf 17) (.leaf 16) (.leaf 19) (.leaf 20)) (.leaf 13)) (.leaf 32) (.split 15 (.leaf 34) (.split 17 (.leaf 20) (.leaf 19) (.leaf 17) (.leaf 16)) (.split 17 (.leaf 40) (.split 12 (.leaf 31) (.leaf 35) (.leaf 26) (.leaf 18)) (.leaf 17) (.leaf 16)) (.leaf 13)) (.leaf 12)) (.leaf 6) (.leaf 10)) (.leaf 3) (.leaf 21)) (.leaf 23) (.leaf 15)) (.leaf 8)) (.leaf 14) (.leaf 11)) (.leaf 7)) (.leaf 4) (.leaf 5)) (.leaf 0)) (.split 23 (.leaf 2) (.leaf 1) (.leaf 0) (.split 5 (.split 6 (.leaf 38) (.split 10 (.leaf 11) (.leaf 14) (.split 21 (.leaf 37) (.leaf 24) (.leaf 8) (.leaf 25)) (.split 21 (.leaf 37) (.leaf 24) (.leaf 8) (.split 7 (.split 2 (.split 0 (.split 11 (.leaf 12) (.leaf 43) (.split 15 (.leaf 13) (.split 17 (.leaf 20) (.leaf 19) (.leaf 17) (.leaf 16)) (.leaf 34) (.leaf 33)) (.leaf 32)) (.leaf 28) (.leaf 10) (.leaf 6)) (.split 0 (.leaf 28) (.leaf 29) (.leaf 10) (.leaf 6)) (.leaf 21) (.leaf 3)) (.leaf 23) (.leaf 15) (.leaf 27)))) (.leaf 7) (.split 10 (.split 21 (.split 7 (.leaf 27) (.leaf 15) (.split 2 (.leaf 36) (.split 0 (.leaf 28) (.leaf 29) (.leaf 10) (.leaf 6)) (.leaf 21) (.leaf 3)) (.leaf 23)) (.leaf 24) (.leaf 8) (.split 7 (.split 2 (.split 0 (.split 11 (.leaf 32) (.split 15 (.leaf 33) (.leaf 34) (.leaf 13) (.split 17 (.leaf 16) (.leaf 17) (.leaf 20) (.leaf 19))) (.leaf 12) (.split 15 (.split 17 (.leaf 19) (.leaf 20) (.leaf 16) (.leaf 17)) (.leaf 34) (.leaf 13) (.split 17 (.split 12 (.leaf 35) (.leaf 31) (.leaf 18) (.leaf 26)) (.leaf 40) (.leaf 16) (.leaf 17)))) (.leaf 28) (.leaf 10) (.leaf 6)) (.split 0 (.leaf 28) (.leaf 29) (.leaf 10) (.leaf 6)) (.leaf 21) (.leaf 3)) (.leaf 41) (.leaf 15) (.leaf 23))) (.leaf 42) (.leaf 11) (.leaf 14))) (.split 6 (.split 10 (.leaf 14) (.leaf 11) (.split 21 (.leaf 24) (.leaf 37) (.leaf 8) (.leaf 25)) (.split 21 (.leaf 24) (.leaf 37) (.leaf 8) (.split 7 (.leaf 23) (.split 2 (.split 0 (.leaf 29) (.leaf 28) (.leaf 10) (.leaf 6)) (.split 0 (.leaf 28) (.split 11 (.leaf 43) (.leaf 12) (.split 15 (.split 17 (.leaf 19) (.leaf 20) (.leaf 17) (.leaf 16)) (.leaf 13) (.leaf 34) (.leaf 33)) (.leaf 32)) (.leaf 10) (.leaf 6)) (.leaf 21) (.leaf 3)) (.leaf 15) (.leaf 27)))) (.leaf 38) (.leaf 7) (.split 10 (.leaf 42) (.split 21 (.leaf 24) (.split 7 (.leaf 15) (.leaf 27) (.split 2 (.split 0 (.leaf 29) (.leaf 28) (.leaf 10) (.leaf 6)) (.leaf 36) (.leaf 21) (.leaf 3)) (.leaf 23)) (.leaf 8) (.split 7 (.leaf 41) (.split 2 (.split 0 (.leaf 29) (.leaf 28) (.leaf 10) (.leaf 6)) (.split 0 (.leaf 28) (.split 11 (.split 15 (.leaf 34) (.leaf 33) (.leaf 13) (.split 17 (.leaf 17) (.leaf 16) (.leaf 20) (.leaf 19))) (.leaf 32) (.leaf 12) (.split 15 (.leaf 34) (.split 17 (.leaf 20) (.leaf 19) (.leaf 16) (.leaf 17)) (.leaf 13) (.split 17 (.leaf 40) (.split 12 (.leaf 31) (.leaf 35) (.leaf 18) (.leaf 26)) (.leaf 16) (.leaf 17)))) (.leaf 10) (.leaf 6)) (.leaf 21) (.leaf 3)) (.leaf 15) (.leaf 23))) (.leaf 11) (.leaf 14))) (.leaf 5) (.leaf 4)))
private theorem checked : check (rows tag safe rivals) cert (fun _ => none) = true := by decide
private theorem validRows : ∀ r ∈ rivals, acceptable mask target r := by decide
theorem constraint (w : Sequence n) (d : MarkedUnique 1 mask w target) : w 1 ≠ w 23 := by
  have h4 := (bits_wc (w 2) (w 4)).mp (d.1.1.2 (arc 2 4) (by decide))
  have h9 := (bits_wc (w 7) (w 9)).mp (d.1.1.2 (arc 7 9) (by decide))
  have h14 := (bits_wc (w 12) (w 14)).mp (d.1.1.2 (arc 12 14) (by decide))
  have h19 := (bits_wc (w 17) (w 19)).mp (d.1.1.2 (arc 17 19) (by decide))
  have h20 := (bits_wc (w 10) (w 20)).mp (d.1.1.2 (arc 10 20) (by decide))
  have h22 := (bits_wc (w 5) (w 22)).mp (d.1.1.2 (arc 5 22) (by decide))
  have h24 := (bits_wc (w 0) (w 24)).mp (d.1.1.2 (arc 0 24) (by decide))
  have code (i : Fin n) : bits (w i) = bits (w (tag i).1) ^^^ (tag i).2 := by
    have choices : ∀ j : Fin n, j = 0 ∨ j = 1 ∨ j = 2 ∨ j = 3 ∨ j = 4 ∨ j = 5 ∨ j = 6 ∨ j = 7 ∨ j = 8 ∨ j = 9 ∨ j = 10 ∨ j = 11 ∨ j = 12 ∨ j = 13 ∨ j = 14 ∨ j = 15 ∨ j = 16 ∨ j = 17 ∨ j = 18 ∨ j = 19 ∨ j = 20 ∨ j = 21 ∨ j = 22 ∨ j = 23 ∨ j = 24 := by decide
    rcases choices i with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> first | assumption | simp [tag]
  obtain ⟨r,hr,h⟩ := restrict_states tag safe rivals cert checked validRows d code
  simp only [safe,List.mem_cons,List.mem_nil_iff,or_false] at hr
  rcases hr with rfl | rfl | rfl
  · have eq := h ⟨1,23,1⟩ (by decide)
    simp [Atom.holds,toBits] at eq
    intro same
    rw [same] at eq
    exact (by decide : ∀ v : BitVec 2, v ≠ v ^^^ 1) _ eq
  · have eq := h ⟨1,23,2⟩ (by decide)
    simp [Atom.holds,toBits] at eq
    intro same
    rw [same] at eq
    exact (by decide : ∀ v : BitVec 2, v ≠ v ^^^ 2) _ eq
  · have eq := h ⟨1,23,3⟩ (by decide)
    simp [Atom.holds,toBits] at eq
    intro same
    rw [same] at eq
    exact (by decide : ∀ v : BitVec 2, v ≠ v ^^^ 3) _ eq

#print axioms constraint
end RNA.Hairpin.Locality.Windows.Bot
