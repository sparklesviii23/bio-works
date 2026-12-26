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

namespace P1
private abbrev n := 18
private def arc (i j : Fin n) (h : i < j := by decide) : Arc n := ⟨i,j,h⟩
def target : SecondaryStructure n := ⟨{arc 0 15, arc 1 3, arc 4 6, arc 7 9, arc 10 13},by decide,by decide⟩

private def rows : Array (List WordCover.Test) := #[
    [((1, true), (14, false))],
    [((0, false), (14, false))],
    [((11, false), (10, true))],
    [((0, true), (17, false))],
    [((0, false), (17, false))],
    [((0, false), (11, false)), ((12, false), (0, true))],
    [((10, false), (12, false))],
    [((0, false), (11, false)), ((10, true), (16, false))],
    [((0, false), (16, false))],
    [((1, false), (4, true)), ((1, true), (5, false))],
    [((1, false), (4, true)), ((2, false), (5, false))],
    [((1, false), (7, true)), ((1, true), (7, false))],
    [((4, false), (14, false))],
    [((4, true), (14, false))],
    [((7, false), (14, false))],
    [((1, false), (14, false))],
    [((7, true), (14, false))],
    [((10, false), (14, false))],
    [((14, false), (16, false))],
    [((14, false), (17, false))],
    [((1, false), (5, false)), ((2, false), (4, false))],
    [((2, false), (14, false))],
    [((1, false), (11, false)), ((1, true), (10, false))],
    [((1, false), (10, true)), ((1, true), (10, false))],
    [((1, false), (12, false)), ((2, false), (10, false))],
    [((1, false), (12, false)), ((2, false), (11, false))],
    [((1, false), (12, false)), ((1, true), (11, false))],
    [((2, false), (4, true)), ((1, true), (5, false))],
    [((1, false), (16, false)), ((2, false), (0, true))],
    [((2, false), (7, true)), ((1, true), (8, false))],
    [((4, false), (7, true)), ((4, true), (8, false))],
    [((8, false), (14, false))],
    [((4, false), (10, true)), ((4, true), (10, false))],
    [((5, false), (14, false))],
    [((11, false), (14, false))],
    [((0, false), (2, false)), ((1, true), (0, true))],
    [((4, false), (8, false)), ((5, false), (7, false))],
    [((4, false), (7, true)), ((5, false), (7, false))],
    [((0, false), (4, false)), ((4, true), (0, true))],
    [((1, false), (4, true)), ((2, false), (4, false))],
    [((5, false), (10, true)), ((4, true), (11, false))],
    [((8, false), (10, true)), ((7, true), (11, false))],
    [((4, false), (7, true)), ((5, false), (8, false))],
    [((0, false), (7, false)), ((7, true), (0, true))],
    [((1, false), (17, false)), ((2, false), (16, false))],
    [((0, false), (8, false)), ((7, true), (16, false))],
    [((0, false), (11, false)), ((12, false), (16, false))],
    [((0, false), (11, false)), ((10, true), (17, false))],
    [((1, false), (17, false)), ((2, false), (0, true))],
    [((4, false), (17, false)), ((5, false), (0, true))],
    [((2, false), (10, true)), ((1, true), (11, false))],
    [((5, false), (7, true)), ((4, true), (8, false))],
    [((5, false), (17, false)), ((4, true), (16, false))],
    [((2, false), (17, false)), ((1, true), (16, false))],
    [((7, false), (17, false)), ((8, false), (16, false))],
    [((11, false), (17, false)), ((12, false), (0, true))],
    [((2, false), (10, true)), ((1, true), (12, false))],
    [((11, false), (17, false)), ((10, true), (16, false))],
    [((2, false), (12, false)), ((1, true), (11, false))],
    [((12, false), (14, false))],
    [((7, false), (11, false)), ((8, false), (10, false))],
    [((7, false), (17, false)), ((8, false), (0, true))],
    [((7, false), (10, true)), ((7, true), (12, false))],
    [((10, false), (17, false)), ((11, false), (0, true))],
    [((1, false), (8, false)), ((2, false), (7, false))],
    [((5, false), (10, true)), ((4, true), (12, false))],
    [((8, false), (12, false)), ((7, true), (11, false))],
    [((7, false), (10, true)), ((8, false), (11, false))]]
private def tree : WordCover.Tree := .split 1 (.split 14 (.leaf 0) (.leaf 15) (.split 4 (.split 7 (.leaf 11) (.split 11 (.split 0 (.leaf 43) (.leaf 38) (.split 17 (.split 2 (.split 10 (.leaf 2) (.split 5 (.leaf 9) (.leaf 10) (.split 12 (.leaf 6) (.leaf 24) (.split 8 (.leaf 60) (.leaf 64) (.leaf 61) (.leaf 31)) (.leaf 59)) (.leaf 33)) (.split 5 (.leaf 9) (.leaf 10) (.leaf 40) (.leaf 33)) (.leaf 17)) (.leaf 39) (.split 10 (.leaf 2) (.split 5 (.leaf 9) (.leaf 40) (.split 12 (.leaf 6) (.leaf 26) (.split 8 (.leaf 60) (.leaf 67) (.leaf 61) (.leaf 31)) (.leaf 58)) (.leaf 10)) (.leaf 50) (.leaf 17)) (.leaf 21)) (.split 2 (.split 10 (.leaf 2) (.split 5 (.leaf 9) (.leaf 10) (.leaf 49) (.leaf 33)) (.split 5 (.leaf 9) (.leaf 10) (.leaf 40) (.leaf 33)) (.leaf 17)) (.leaf 39) (.leaf 48) (.leaf 21)) (.leaf 3) (.leaf 4)) (.leaf 1)) (.split 0 (.leaf 43) (.leaf 38) (.split 17 (.split 10 (.leaf 22) (.leaf 2) (.split 2 (.split 5 (.leaf 9) (.leaf 10) (.split 12 (.leaf 65) (.leaf 25) (.leaf 55) (.leaf 6)) (.leaf 33)) (.leaf 39) (.split 16 (.split 5 (.leaf 9) (.leaf 52) (.split 12 (.leaf 56) (.split 8 (.leaf 66) (.leaf 54) (.leaf 41) (.leaf 31)) (.leaf 55) (.leaf 6)) (.leaf 10)) (.leaf 28) (.leaf 57) (.leaf 8)) (.leaf 21)) (.leaf 17)) (.split 2 (.split 10 (.leaf 22) (.leaf 2) (.split 5 (.leaf 9) (.leaf 10) (.leaf 49) (.leaf 33)) (.leaf 17)) (.leaf 39) (.leaf 48) (.leaf 21)) (.leaf 3) (.leaf 4)) (.leaf 1)) (.split 0 (.leaf 43) (.leaf 38) (.split 17 (.split 10 (.leaf 23) (.leaf 63) (.leaf 2) (.leaf 17)) (.split 2 (.split 10 (.leaf 23) (.split 5 (.leaf 9) (.leaf 10) (.leaf 49) (.leaf 33)) (.leaf 2) (.leaf 17)) (.leaf 39) (.leaf 48) (.leaf 21)) (.leaf 3) (.leaf 4)) (.leaf 1)) (.leaf 34)) (.leaf 16) (.leaf 14)) (.split 7 (.leaf 11) (.split 11 (.split 0 (.leaf 38) (.split 17 (.leaf 4) (.leaf 3) (.split 10 (.leaf 2) (.leaf 32) (.leaf 47) (.leaf 17)) (.leaf 19)) (.split 17 (.split 8 (.split 5 (.leaf 36) (.leaf 42) (.leaf 49) (.leaf 33)) (.leaf 30) (.leaf 61) (.leaf 31)) (.split 2 (.split 10 (.leaf 2) (.leaf 32) (.split 16 (.leaf 53) (.leaf 44) (.leaf 57) (.leaf 8)) (.leaf 17)) (.split 10 (.leaf 2) (.leaf 32) (.split 12 (.leaf 58) (.leaf 25) (.leaf 55) (.leaf 6)) (.leaf 17)) (.leaf 48) (.leaf 21)) (.leaf 3) (.leaf 4)) (.leaf 1)) (.split 0 (.leaf 38) (.split 10 (.leaf 22) (.leaf 2) (.split 17 (.leaf 4) (.leaf 3) (.split 2 (.leaf 35) (.split 5 (.leaf 27) (.split 8 (.leaf 29) (.leaf 30) (.leaf 41) (.leaf 31)) (.leaf 40) (.leaf 33)) (.split 5 (.leaf 37) (.split 8 (.leaf 42) (.leaf 30) (.leaf 41) (.leaf 31)) (.leaf 40) (.leaf 33)) (.leaf 21)) (.leaf 19)) (.leaf 17)) (.split 10 (.leaf 22) (.leaf 2) (.split 17 (.split 5 (.leaf 37) (.split 8 (.leaf 42) (.leaf 30) (.leaf 41) (.leaf 31)) (.leaf 40) (.leaf 33)) (.split 2 (.split 5 (.leaf 37) (.leaf 20) (.leaf 40) (.leaf 33)) (.split 5 (.leaf 27) (.split 8 (.leaf 29) (.leaf 30) (.leaf 41) (.leaf 31)) (.leaf 40) (.leaf 33)) (.leaf 48) (.leaf 21)) (.leaf 3) (.leaf 4)) (.leaf 17)) (.leaf 1)) (.split 0 (.leaf 38) (.split 17 (.leaf 4) (.leaf 3) (.split 2 (.leaf 35) (.split 10 (.leaf 23) (.leaf 32) (.leaf 2) (.leaf 17)) (.split 10 (.leaf 23) (.leaf 32) (.leaf 2) (.leaf 17)) (.leaf 21)) (.leaf 19)) (.split 17 (.split 10 (.leaf 23) (.leaf 32) (.leaf 2) (.leaf 17)) (.split 10 (.leaf 23) (.leaf 32) (.leaf 2) (.leaf 17)) (.leaf 3) (.leaf 4)) (.leaf 1)) (.leaf 34)) (.leaf 16) (.leaf 14)) (.leaf 13) (.leaf 12)) (.split 4 (.split 7 (.leaf 11) (.split 11 (.split 0 (.leaf 43) (.leaf 38) (.leaf 1) (.split 17 (.split 2 (.split 10 (.leaf 2) (.split 5 (.leaf 9) (.leaf 10) (.leaf 33) (.split 12 (.leaf 6) (.leaf 24) (.leaf 59) (.split 8 (.leaf 60) (.leaf 64) (.leaf 31) (.leaf 61)))) (.leaf 17) (.split 5 (.leaf 9) (.leaf 10) (.leaf 33) (.leaf 40))) (.leaf 39) (.leaf 21) (.split 10 (.leaf 2) (.split 5 (.leaf 9) (.leaf 40) (.leaf 10) (.split 12 (.leaf 6) (.leaf 26) (.leaf 58) (.split 8 (.leaf 60) (.leaf 67) (.leaf 31) (.leaf 61)))) (.leaf 17) (.leaf 50))) (.split 2 (.split 10 (.leaf 2) (.split 5 (.leaf 9) (.leaf 10) (.leaf 33) (.leaf 49)) (.leaf 17) (.split 5 (.leaf 9) (.leaf 10) (.leaf 33) (.leaf 40))) (.leaf 39) (.leaf 21) (.leaf 48)) (.leaf 4) (.leaf 3))) (.split 0 (.leaf 43) (.leaf 38) (.leaf 1) (.split 17 (.split 10 (.leaf 22) (.leaf 2) (.leaf 17) (.split 2 (.split 5 (.leaf 9) (.leaf 10) (.leaf 33) (.split 12 (.leaf 65) (.leaf 25) (.leaf 6) (.leaf 55))) (.leaf 39) (.leaf 21) (.split 16 (.split 5 (.leaf 9) (.leaf 52) (.leaf 10) (.split 12 (.leaf 56) (.split 8 (.leaf 66) (.leaf 54) (.leaf 31) (.leaf 41)) (.leaf 6) (.leaf 55))) (.leaf 28) (.leaf 8) (.leaf 57)))) (.split 2 (.split 10 (.leaf 22) (.leaf 2) (.leaf 17) (.split 5 (.leaf 9) (.leaf 10) (.leaf 33) (.leaf 49))) (.leaf 39) (.leaf 21) (.leaf 48)) (.leaf 4) (.leaf 3))) (.leaf 34) (.split 0 (.leaf 43) (.leaf 38) (.leaf 1) (.split 17 (.split 10 (.leaf 23) (.leaf 63) (.leaf 17) (.leaf 2)) (.split 2 (.split 10 (.leaf 23) (.split 5 (.leaf 9) (.leaf 10) (.leaf 33) (.leaf 49)) (.leaf 17) (.leaf 2)) (.leaf 39) (.leaf 21) (.leaf 48)) (.leaf 4) (.leaf 3)))) (.leaf 14) (.leaf 16)) (.split 7 (.leaf 11) (.split 11 (.split 0 (.leaf 38) (.split 17 (.leaf 4) (.leaf 3) (.leaf 19) (.split 10 (.leaf 2) (.leaf 32) (.leaf 17) (.leaf 47))) (.leaf 1) (.split 17 (.split 8 (.split 5 (.leaf 36) (.leaf 42) (.leaf 33) (.leaf 49)) (.leaf 30) (.leaf 31) (.leaf 61)) (.split 2 (.split 10 (.leaf 2) (.leaf 32) (.leaf 17) (.split 16 (.leaf 53) (.leaf 44) (.leaf 8) (.leaf 57))) (.split 10 (.leaf 2) (.leaf 32) (.leaf 17) (.split 12 (.leaf 58) (.leaf 25) (.leaf 6) (.leaf 55))) (.leaf 21) (.leaf 48)) (.leaf 4) (.leaf 3))) (.split 0 (.leaf 38) (.split 10 (.leaf 22) (.leaf 2) (.leaf 17) (.split 17 (.leaf 4) (.leaf 3) (.leaf 19) (.split 2 (.leaf 35) (.split 5 (.leaf 27) (.split 8 (.leaf 29) (.leaf 30) (.leaf 31) (.leaf 41)) (.leaf 33) (.leaf 40)) (.leaf 21) (.split 5 (.leaf 37) (.split 8 (.leaf 42) (.leaf 30) (.leaf 31) (.leaf 41)) (.leaf 33) (.leaf 40))))) (.leaf 1) (.split 10 (.leaf 22) (.leaf 2) (.leaf 17) (.split 17 (.split 5 (.leaf 37) (.split 8 (.leaf 42) (.leaf 30) (.leaf 31) (.leaf 41)) (.leaf 33) (.leaf 40)) (.split 2 (.split 5 (.leaf 37) (.leaf 20) (.leaf 33) (.leaf 40)) (.split 5 (.leaf 27) (.split 8 (.leaf 29) (.leaf 30) (.leaf 31) (.leaf 41)) (.leaf 33) (.leaf 40)) (.leaf 21) (.leaf 48)) (.leaf 4) (.leaf 3)))) (.leaf 34) (.split 0 (.leaf 38) (.split 17 (.leaf 4) (.leaf 3) (.leaf 19) (.split 2 (.leaf 35) (.split 10 (.leaf 23) (.leaf 32) (.leaf 17) (.leaf 2)) (.leaf 21) (.split 10 (.leaf 23) (.leaf 32) (.leaf 17) (.leaf 2)))) (.leaf 1) (.split 17 (.split 10 (.leaf 23) (.leaf 32) (.leaf 17) (.leaf 2)) (.split 10 (.leaf 23) (.leaf 32) (.leaf 17) (.leaf 2)) (.leaf 4) (.leaf 3)))) (.leaf 14) (.leaf 16)) (.leaf 12) (.leaf 13))) (.split 14 (.leaf 15) (.leaf 0) (.split 4 (.split 7 (.split 11 (.split 0 (.split 10 (.leaf 2) (.leaf 22) (.split 17 (.leaf 3) (.leaf 4) (.split 2 (.split 5 (.split 8 (.leaf 30) (.leaf 29) (.leaf 41) (.leaf 31)) (.leaf 27) (.leaf 40) (.leaf 33)) (.leaf 35) (.split 5 (.split 8 (.leaf 30) (.leaf 42) (.leaf 41) (.leaf 31)) (.leaf 37) (.leaf 40) (.leaf 33)) (.leaf 21)) (.leaf 19)) (.leaf 17)) (.leaf 38) (.split 10 (.leaf 2) (.leaf 22) (.split 17 (.split 2 (.split 5 (.split 8 (.leaf 30) (.leaf 29) (.leaf 41) (.leaf 31)) (.leaf 27) (.leaf 40) (.leaf 33)) (.split 5 (.leaf 20) (.leaf 37) (.leaf 40) (.leaf 33)) (.leaf 48) (.leaf 21)) (.split 5 (.split 8 (.leaf 30) (.leaf 42) (.leaf 41) (.leaf 31)) (.leaf 37) (.leaf 40) (.leaf 33)) (.leaf 3) (.leaf 4)) (.leaf 17)) (.leaf 1)) (.split 0 (.split 17 (.leaf 3) (.leaf 4) (.split 10 (.leaf 32) (.leaf 2) (.leaf 47) (.leaf 17)) (.leaf 19)) (.leaf 38) (.split 17 (.split 2 (.split 10 (.leaf 32) (.leaf 2) (.split 12 (.leaf 25) (.leaf 58) (.leaf 55) (.leaf 6)) (.leaf 17)) (.split 10 (.leaf 32) (.leaf 2) (.split 16 (.leaf 44) (.leaf 53) (.leaf 57) (.leaf 8)) (.leaf 17)) (.leaf 48) (.leaf 21)) (.split 8 (.leaf 30) (.split 5 (.leaf 42) (.leaf 36) (.leaf 49) (.leaf 33)) (.leaf 61) (.leaf 31)) (.leaf 3) (.leaf 4)) (.leaf 1)) (.split 0 (.split 17 (.leaf 3) (.leaf 4) (.split 2 (.split 10 (.leaf 32) (.leaf 23) (.leaf 2) (.leaf 17)) (.leaf 35) (.split 10 (.leaf 32) (.leaf 23) (.leaf 2) (.leaf 17)) (.leaf 21)) (.leaf 19)) (.leaf 38) (.split 17 (.split 10 (.leaf 32) (.leaf 23) (.leaf 2) (.leaf 17)) (.split 10 (.leaf 32) (.leaf 23) (.leaf 2) (.leaf 17)) (.leaf 3) (.leaf 4)) (.leaf 1)) (.leaf 34)) (.leaf 11) (.leaf 16) (.leaf 14)) (.split 7 (.split 11 (.split 0 (.leaf 38) (.leaf 43) (.split 17 (.split 2 (.leaf 39) (.split 10 (.leaf 2) (.leaf 22) (.split 5 (.leaf 10) (.leaf 9) (.leaf 49) (.leaf 33)) (.leaf 17)) (.leaf 48) (.leaf 21)) (.split 10 (.leaf 2) (.leaf 22) (.split 2 (.leaf 39) (.split 5 (.leaf 10) (.leaf 9) (.split 12 (.leaf 25) (.leaf 65) (.leaf 55) (.leaf 6)) (.leaf 33)) (.split 16 (.leaf 28) (.split 5 (.leaf 52) (.leaf 9) (.split 12 (.split 8 (.leaf 54) (.leaf 66) (.leaf 41) (.leaf 31)) (.leaf 56) (.leaf 55) (.leaf 6)) (.leaf 10)) (.leaf 57) (.leaf 8)) (.leaf 21)) (.leaf 17)) (.leaf 3) (.leaf 4)) (.leaf 1)) (.split 0 (.leaf 38) (.leaf 43) (.split 17 (.split 2 (.leaf 39) (.split 10 (.split 5 (.leaf 10) (.leaf 9) (.leaf 49) (.leaf 33)) (.leaf 2) (.split 5 (.leaf 10) (.leaf 9) (.leaf 40) (.leaf 33)) (.leaf 17)) (.leaf 48) (.leaf 21)) (.split 2 (.leaf 39) (.split 10 (.split 5 (.leaf 10) (.leaf 9) (.split 12 (.leaf 24) (.leaf 6) (.split 8 (.leaf 64) (.leaf 60) (.leaf 61) (.leaf 31)) (.leaf 59)) (.leaf 33)) (.leaf 2) (.split 5 (.leaf 10) (.leaf 9) (.leaf 40) (.leaf 33)) (.leaf 17)) (.split 10 (.split 5 (.leaf 40) (.leaf 9) (.split 12 (.leaf 26) (.leaf 6) (.split 8 (.leaf 67) (.leaf 60) (.leaf 61) (.leaf 31)) (.leaf 58)) (.leaf 10)) (.leaf 2) (.leaf 50) (.leaf 17)) (.leaf 21)) (.leaf 3) (.leaf 4)) (.leaf 1)) (.split 0 (.leaf 38) (.leaf 43) (.split 17 (.split 2 (.leaf 39) (.split 10 (.split 5 (.leaf 10) (.leaf 9) (.leaf 49) (.leaf 33)) (.leaf 23) (.leaf 2) (.leaf 17)) (.leaf 48) (.leaf 21)) (.split 10 (.leaf 63) (.leaf 23) (.leaf 2) (.leaf 17)) (.leaf 3) (.leaf 4)) (.leaf 1)) (.leaf 34)) (.leaf 11) (.leaf 16) (.leaf 14)) (.leaf 13) (.leaf 12)) (.split 4 (.split 7 (.split 11 (.split 0 (.split 10 (.leaf 2) (.leaf 22) (.leaf 17) (.split 17 (.leaf 3) (.leaf 4) (.leaf 19) (.split 2 (.split 5 (.split 8 (.leaf 30) (.leaf 29) (.leaf 31) (.leaf 41)) (.leaf 27) (.leaf 33) (.leaf 40)) (.leaf 35) (.leaf 21) (.split 5 (.split 8 (.leaf 30) (.leaf 42) (.leaf 31) (.leaf 41)) (.leaf 37) (.leaf 33) (.leaf 40))))) (.leaf 38) (.leaf 1) (.split 10 (.leaf 2) (.leaf 22) (.leaf 17) (.split 17 (.split 2 (.split 5 (.split 8 (.leaf 30) (.leaf 29) (.leaf 31) (.leaf 41)) (.leaf 27) (.leaf 33) (.leaf 40)) (.split 5 (.leaf 20) (.leaf 37) (.leaf 33) (.leaf 40)) (.leaf 21) (.leaf 48)) (.split 5 (.split 8 (.leaf 30) (.leaf 42) (.leaf 31) (.leaf 41)) (.leaf 37) (.leaf 33) (.leaf 40)) (.leaf 4) (.leaf 3)))) (.split 0 (.split 17 (.leaf 3) (.leaf 4) (.leaf 19) (.split 10 (.leaf 32) (.leaf 2) (.leaf 17) (.leaf 47))) (.leaf 38) (.leaf 1) (.split 17 (.split 2 (.split 10 (.leaf 32) (.leaf 2) (.leaf 17) (.split 12 (.leaf 25) (.leaf 58) (.leaf 6) (.leaf 55))) (.split 10 (.leaf 32) (.leaf 2) (.leaf 17) (.split 16 (.leaf 44) (.leaf 53) (.leaf 8) (.leaf 57))) (.leaf 21) (.leaf 48)) (.split 8 (.leaf 30) (.split 5 (.leaf 42) (.leaf 36) (.leaf 33) (.leaf 49)) (.leaf 31) (.leaf 61)) (.leaf 4) (.leaf 3))) (.leaf 34) (.split 0 (.split 17 (.leaf 3) (.leaf 4) (.leaf 19) (.split 2 (.split 10 (.leaf 32) (.leaf 23) (.leaf 17) (.leaf 2)) (.leaf 35) (.leaf 21) (.split 10 (.leaf 32) (.leaf 23) (.leaf 17) (.leaf 2)))) (.leaf 38) (.leaf 1) (.split 17 (.split 10 (.leaf 32) (.leaf 23) (.leaf 17) (.leaf 2)) (.split 10 (.leaf 32) (.leaf 23) (.leaf 17) (.leaf 2)) (.leaf 4) (.leaf 3)))) (.leaf 11) (.leaf 14) (.leaf 16)) (.split 7 (.split 11 (.split 0 (.leaf 38) (.leaf 43) (.leaf 1) (.split 17 (.split 2 (.leaf 39) (.split 10 (.leaf 2) (.leaf 22) (.leaf 17) (.split 5 (.leaf 10) (.leaf 9) (.leaf 33) (.leaf 49))) (.leaf 21) (.leaf 48)) (.split 10 (.leaf 2) (.leaf 22) (.leaf 17) (.split 2 (.leaf 39) (.split 5 (.leaf 10) (.leaf 9) (.leaf 33) (.split 12 (.leaf 25) (.leaf 65) (.leaf 6) (.leaf 55))) (.leaf 21) (.split 16 (.leaf 28) (.split 5 (.leaf 52) (.leaf 9) (.leaf 10) (.split 12 (.split 8 (.leaf 54) (.leaf 66) (.leaf 31) (.leaf 41)) (.leaf 56) (.leaf 6) (.leaf 55))) (.leaf 8) (.leaf 57)))) (.leaf 4) (.leaf 3))) (.split 0 (.leaf 38) (.leaf 43) (.leaf 1) (.split 17 (.split 2 (.leaf 39) (.split 10 (.split 5 (.leaf 10) (.leaf 9) (.leaf 33) (.leaf 49)) (.leaf 2) (.leaf 17) (.split 5 (.leaf 10) (.leaf 9) (.leaf 33) (.leaf 40))) (.leaf 21) (.leaf 48)) (.split 2 (.leaf 39) (.split 10 (.split 5 (.leaf 10) (.leaf 9) (.leaf 33) (.split 12 (.leaf 24) (.leaf 6) (.leaf 59) (.split 8 (.leaf 64) (.leaf 60) (.leaf 31) (.leaf 61)))) (.leaf 2) (.leaf 17) (.split 5 (.leaf 10) (.leaf 9) (.leaf 33) (.leaf 40))) (.leaf 21) (.split 10 (.split 5 (.leaf 40) (.leaf 9) (.leaf 10) (.split 12 (.leaf 26) (.leaf 6) (.leaf 58) (.split 8 (.leaf 67) (.leaf 60) (.leaf 31) (.leaf 61)))) (.leaf 2) (.leaf 17) (.leaf 50))) (.leaf 4) (.leaf 3))) (.leaf 34) (.split 0 (.leaf 38) (.leaf 43) (.leaf 1) (.split 17 (.split 2 (.leaf 39) (.split 10 (.split 5 (.leaf 10) (.leaf 9) (.leaf 33) (.leaf 49)) (.leaf 23) (.leaf 17) (.leaf 2)) (.leaf 21) (.leaf 48)) (.split 10 (.leaf 63) (.leaf 23) (.leaf 17) (.leaf 2)) (.leaf 4) (.leaf 3)))) (.leaf 11) (.leaf 14) (.leaf 16)) (.leaf 12) (.leaf 13))) (.split 14 (.split 4 (.leaf 13) (.leaf 12) (.split 7 (.leaf 16) (.leaf 14) (.leaf 11) (.split 11 (.split 0 (.split 17 (.leaf 3) (.leaf 4) (.split 10 (.leaf 2) (.leaf 17) (.leaf 23) (.leaf 63)) (.split 2 (.leaf 48) (.leaf 21) (.split 10 (.leaf 2) (.leaf 17) (.leaf 23) (.split 5 (.leaf 49) (.leaf 33) (.leaf 9) (.leaf 10))) (.leaf 39))) (.leaf 1) (.leaf 43) (.leaf 38)) (.leaf 34) (.split 0 (.split 17 (.leaf 3) (.leaf 4) (.split 2 (.split 10 (.leaf 50) (.leaf 17) (.leaf 2) (.split 5 (.split 12 (.split 8 (.leaf 61) (.leaf 31) (.leaf 60) (.leaf 67)) (.leaf 58) (.leaf 6) (.leaf 26)) (.leaf 10) (.leaf 9) (.leaf 40))) (.leaf 21) (.split 10 (.split 5 (.leaf 40) (.leaf 33) (.leaf 9) (.leaf 10)) (.leaf 17) (.leaf 2) (.split 5 (.split 12 (.split 8 (.leaf 61) (.leaf 31) (.leaf 60) (.leaf 64)) (.leaf 59) (.leaf 6) (.leaf 24)) (.leaf 33) (.leaf 9) (.leaf 10))) (.leaf 39)) (.split 2 (.leaf 48) (.leaf 21) (.split 10 (.split 5 (.leaf 40) (.leaf 33) (.leaf 9) (.leaf 10)) (.leaf 17) (.leaf 2) (.split 5 (.leaf 49) (.leaf 33) (.leaf 9) (.leaf 10))) (.leaf 39))) (.leaf 1) (.leaf 43) (.leaf 38)) (.split 0 (.split 17 (.leaf 3) (.leaf 4) (.split 10 (.split 2 (.split 16 (.leaf 57) (.leaf 8) (.split 5 (.split 12 (.leaf 55) (.leaf 6) (.leaf 56) (.split 8 (.leaf 41) (.leaf 31) (.leaf 66) (.leaf 54))) (.leaf 10) (.leaf 9) (.leaf 52)) (.leaf 28)) (.leaf 21) (.split 5 (.split 12 (.leaf 55) (.leaf 6) (.leaf 65) (.leaf 25)) (.leaf 33) (.leaf 9) (.leaf 10)) (.leaf 39)) (.leaf 17) (.leaf 22) (.leaf 2)) (.split 2 (.leaf 48) (.leaf 21) (.split 10 (.split 5 (.leaf 49) (.leaf 33) (.leaf 9) (.leaf 10)) (.leaf 17) (.leaf 22) (.leaf 2)) (.leaf 39))) (.leaf 1) (.leaf 43) (.leaf 38)))) (.split 7 (.leaf 16) (.leaf 14) (.leaf 11) (.split 11 (.split 0 (.split 17 (.leaf 3) (.leaf 4) (.split 10 (.leaf 2) (.leaf 17) (.leaf 23) (.leaf 32)) (.split 10 (.leaf 2) (.leaf 17) (.leaf 23) (.leaf 32))) (.leaf 1) (.leaf 38) (.split 17 (.split 2 (.split 10 (.leaf 2) (.leaf 17) (.leaf 23) (.leaf 32)) (.leaf 21) (.leaf 35) (.split 10 (.leaf 2) (.leaf 17) (.leaf 23) (.leaf 32))) (.leaf 19) (.leaf 4) (.leaf 3))) (.leaf 34) (.split 0 (.split 17 (.leaf 3) (.leaf 4) (.split 8 (.leaf 61) (.leaf 31) (.split 5 (.leaf 49) (.leaf 33) (.leaf 36) (.leaf 42)) (.leaf 30)) (.split 2 (.leaf 48) (.leaf 21) (.split 10 (.split 16 (.leaf 57) (.leaf 8) (.leaf 53) (.leaf 44)) (.leaf 17) (.leaf 2) (.leaf 32)) (.split 10 (.split 12 (.leaf 55) (.leaf 6) (.leaf 58) (.leaf 25)) (.leaf 17) (.leaf 2) (.leaf 32)))) (.leaf 1) (.leaf 38) (.split 17 (.split 10 (.leaf 47) (.leaf 17) (.leaf 2) (.leaf 32)) (.leaf 19) (.leaf 4) (.leaf 3))) (.split 0 (.split 10 (.split 17 (.leaf 3) (.leaf 4) (.split 5 (.leaf 40) (.leaf 33) (.leaf 37) (.split 8 (.leaf 41) (.leaf 31) (.leaf 42) (.leaf 30))) (.split 2 (.leaf 48) (.leaf 21) (.split 5 (.leaf 40) (.leaf 33) (.leaf 37) (.leaf 20)) (.split 5 (.leaf 40) (.leaf 33) (.leaf 27) (.split 8 (.leaf 41) (.leaf 31) (.leaf 29) (.leaf 30))))) (.leaf 17) (.leaf 22) (.leaf 2)) (.leaf 1) (.leaf 38) (.split 10 (.split 17 (.split 2 (.split 5 (.leaf 40) (.leaf 33) (.leaf 37) (.split 8 (.leaf 41) (.leaf 31) (.leaf 42) (.leaf 30))) (.leaf 21) (.leaf 35) (.split 5 (.leaf 40) (.leaf 33) (.leaf 27) (.split 8 (.leaf 41) (.leaf 31) (.leaf 29) (.leaf 30)))) (.leaf 19) (.leaf 4) (.leaf 3)) (.leaf 17) (.leaf 22) (.leaf 2)))))) (.split 4 (.leaf 12) (.leaf 13) (.split 7 (.leaf 14) (.leaf 16) (.leaf 11) (.split 11 (.leaf 34) (.split 0 (.leaf 1) (.split 17 (.leaf 4) (.leaf 3) (.split 10 (.leaf 17) (.leaf 2) (.leaf 23) (.leaf 63)) (.split 2 (.leaf 21) (.leaf 48) (.split 10 (.leaf 17) (.leaf 2) (.leaf 23) (.split 5 (.leaf 33) (.leaf 49) (.leaf 9) (.leaf 10))) (.leaf 39))) (.leaf 43) (.leaf 38)) (.split 0 (.leaf 1) (.split 17 (.leaf 4) (.leaf 3) (.split 2 (.leaf 21) (.split 10 (.leaf 17) (.leaf 50) (.leaf 2) (.split 5 (.leaf 10) (.split 12 (.leaf 58) (.split 8 (.leaf 31) (.leaf 61) (.leaf 60) (.leaf 67)) (.leaf 6) (.leaf 26)) (.leaf 9) (.leaf 40))) (.split 10 (.leaf 17) (.split 5 (.leaf 33) (.leaf 40) (.leaf 9) (.leaf 10)) (.leaf 2) (.split 5 (.leaf 33) (.split 12 (.leaf 59) (.split 8 (.leaf 31) (.leaf 61) (.leaf 60) (.leaf 64)) (.leaf 6) (.leaf 24)) (.leaf 9) (.leaf 10))) (.leaf 39)) (.split 2 (.leaf 21) (.leaf 48) (.split 10 (.leaf 17) (.split 5 (.leaf 33) (.leaf 40) (.leaf 9) (.leaf 10)) (.leaf 2) (.split 5 (.leaf 33) (.leaf 49) (.leaf 9) (.leaf 10))) (.leaf 39))) (.leaf 43) (.leaf 38)) (.split 0 (.leaf 1) (.split 17 (.leaf 4) (.leaf 3) (.split 10 (.leaf 17) (.split 2 (.leaf 21) (.split 16 (.leaf 8) (.leaf 57) (.split 5 (.leaf 10) (.split 12 (.leaf 6) (.leaf 55) (.leaf 56) (.split 8 (.leaf 31) (.leaf 41) (.leaf 66) (.leaf 54))) (.leaf 9) (.leaf 52)) (.leaf 28)) (.split 5 (.leaf 33) (.split 12 (.leaf 6) (.leaf 55) (.leaf 65) (.leaf 25)) (.leaf 9) (.leaf 10)) (.leaf 39)) (.leaf 22) (.leaf 2)) (.split 2 (.leaf 21) (.leaf 48) (.split 10 (.leaf 17) (.split 5 (.leaf 33) (.leaf 49) (.leaf 9) (.leaf 10)) (.leaf 22) (.leaf 2)) (.leaf 39))) (.leaf 43) (.leaf 38)))) (.split 7 (.leaf 14) (.leaf 16) (.leaf 11) (.split 11 (.leaf 34) (.split 0 (.leaf 1) (.split 17 (.leaf 4) (.leaf 3) (.split 10 (.leaf 17) (.leaf 2) (.leaf 23) (.leaf 32)) (.split 10 (.leaf 17) (.leaf 2) (.leaf 23) (.leaf 32))) (.leaf 38) (.split 17 (.leaf 19) (.split 2 (.leaf 21) (.split 10 (.leaf 17) (.leaf 2) (.leaf 23) (.leaf 32)) (.leaf 35) (.split 10 (.leaf 17) (.leaf 2) (.leaf 23) (.leaf 32))) (.leaf 4) (.leaf 3))) (.split 0 (.leaf 1) (.split 17 (.leaf 4) (.leaf 3) (.split 8 (.leaf 31) (.leaf 61) (.split 5 (.leaf 33) (.leaf 49) (.leaf 36) (.leaf 42)) (.leaf 30)) (.split 2 (.leaf 21) (.leaf 48) (.split 10 (.leaf 17) (.split 16 (.leaf 8) (.leaf 57) (.leaf 53) (.leaf 44)) (.leaf 2) (.leaf 32)) (.split 10 (.leaf 17) (.split 12 (.leaf 6) (.leaf 55) (.leaf 58) (.leaf 25)) (.leaf 2) (.leaf 32)))) (.leaf 38) (.split 17 (.leaf 19) (.split 10 (.leaf 17) (.leaf 47) (.leaf 2) (.leaf 32)) (.leaf 4) (.leaf 3))) (.split 0 (.leaf 1) (.split 10 (.leaf 17) (.split 17 (.leaf 4) (.leaf 3) (.split 5 (.leaf 33) (.leaf 40) (.leaf 37) (.split 8 (.leaf 31) (.leaf 41) (.leaf 42) (.leaf 30))) (.split 2 (.leaf 21) (.leaf 48) (.split 5 (.leaf 33) (.leaf 40) (.leaf 37) (.leaf 20)) (.split 5 (.leaf 33) (.leaf 40) (.leaf 27) (.split 8 (.leaf 31) (.leaf 41) (.leaf 29) (.leaf 30))))) (.leaf 22) (.leaf 2)) (.leaf 38) (.split 10 (.leaf 17) (.split 17 (.leaf 19) (.split 2 (.leaf 21) (.split 5 (.leaf 33) (.leaf 40) (.leaf 37) (.split 8 (.leaf 31) (.leaf 41) (.leaf 42) (.leaf 30))) (.leaf 35) (.split 5 (.leaf 33) (.leaf 40) (.leaf 27) (.split 8 (.leaf 31) (.leaf 41) (.leaf 29) (.leaf 30)))) (.leaf 4) (.leaf 3)) (.leaf 22) (.leaf 2)))))) (.leaf 0) (.leaf 15)) (.split 14 (.split 4 (.leaf 13) (.leaf 12) (.split 7 (.leaf 16) (.leaf 14) (.split 11 (.split 0 (.split 17 (.leaf 3) (.leaf 4) (.split 10 (.leaf 2) (.leaf 17) (.leaf 32) (.leaf 23)) (.split 10 (.leaf 2) (.leaf 17) (.leaf 32) (.leaf 23))) (.leaf 1) (.split 17 (.split 2 (.split 10 (.leaf 2) (.leaf 17) (.leaf 32) (.leaf 23)) (.leaf 21) (.split 10 (.leaf 2) (.leaf 17) (.leaf 32) (.leaf 23)) (.leaf 35)) (.leaf 19) (.leaf 3) (.leaf 4)) (.leaf 38)) (.leaf 34) (.split 0 (.split 10 (.split 17 (.leaf 3) (.leaf 4) (.split 2 (.leaf 48) (.leaf 21) (.split 5 (.leaf 40) (.leaf 33) (.split 8 (.leaf 41) (.leaf 31) (.leaf 30) (.leaf 29)) (.leaf 27)) (.split 5 (.leaf 40) (.leaf 33) (.leaf 20) (.leaf 37))) (.split 5 (.leaf 40) (.leaf 33) (.split 8 (.leaf 41) (.leaf 31) (.leaf 30) (.leaf 42)) (.leaf 37))) (.leaf 17) (.leaf 2) (.leaf 22)) (.leaf 1) (.split 10 (.split 17 (.split 2 (.split 5 (.leaf 40) (.leaf 33) (.split 8 (.leaf 41) (.leaf 31) (.leaf 30) (.leaf 42)) (.leaf 37)) (.leaf 21) (.split 5 (.leaf 40) (.leaf 33) (.split 8 (.leaf 41) (.leaf 31) (.leaf 30) (.leaf 29)) (.leaf 27)) (.leaf 35)) (.leaf 19) (.leaf 3) (.leaf 4)) (.leaf 17) (.leaf 2) (.leaf 22)) (.leaf 38)) (.split 0 (.split 17 (.leaf 3) (.leaf 4) (.split 2 (.leaf 48) (.leaf 21) (.split 10 (.split 12 (.leaf 55) (.leaf 6) (.leaf 25) (.leaf 58)) (.leaf 17) (.leaf 32) (.leaf 2)) (.split 10 (.split 16 (.leaf 57) (.leaf 8) (.leaf 44) (.leaf 53)) (.leaf 17) (.leaf 32) (.leaf 2))) (.split 8 (.leaf 61) (.leaf 31) (.leaf 30) (.split 5 (.leaf 49) (.leaf 33) (.leaf 42) (.leaf 36)))) (.leaf 1) (.split 17 (.split 10 (.leaf 47) (.leaf 17) (.leaf 32) (.leaf 2)) (.leaf 19) (.leaf 3) (.leaf 4)) (.leaf 38))) (.leaf 11)) (.split 7 (.leaf 16) (.leaf 14) (.split 11 (.split 0 (.split 17 (.leaf 3) (.leaf 4) (.split 2 (.leaf 48) (.leaf 21) (.leaf 39) (.split 10 (.leaf 2) (.leaf 17) (.split 5 (.leaf 49) (.leaf 33) (.leaf 10) (.leaf 9)) (.leaf 23))) (.split 10 (.leaf 2) (.leaf 17) (.leaf 63) (.leaf 23))) (.leaf 1) (.leaf 38) (.leaf 43)) (.leaf 34) (.split 0 (.split 17 (.leaf 3) (.leaf 4) (.split 2 (.leaf 48) (.leaf 21) (.leaf 39) (.split 10 (.split 5 (.leaf 49) (.leaf 33) (.leaf 10) (.leaf 9)) (.leaf 17) (.leaf 2) (.leaf 22))) (.split 10 (.split 2 (.split 16 (.leaf 57) (.leaf 8) (.leaf 28) (.split 5 (.split 12 (.leaf 55) (.leaf 6) (.split 8 (.leaf 41) (.leaf 31) (.leaf 54) (.leaf 66)) (.leaf 56)) (.leaf 10) (.leaf 52) (.leaf 9))) (.leaf 21) (.leaf 39) (.split 5 (.split 12 (.leaf 55) (.leaf 6) (.leaf 25) (.leaf 65)) (.leaf 33) (.leaf 10) (.leaf 9))) (.leaf 17) (.leaf 2) (.leaf 22))) (.leaf 1) (.leaf 38) (.leaf 43)) (.split 0 (.split 17 (.leaf 3) (.leaf 4) (.split 2 (.leaf 48) (.leaf 21) (.leaf 39) (.split 10 (.split 5 (.leaf 40) (.leaf 33) (.leaf 10) (.leaf 9)) (.leaf 17) (.split 5 (.leaf 49) (.leaf 33) (.leaf 10) (.leaf 9)) (.leaf 2))) (.split 2 (.split 10 (.leaf 50) (.leaf 17) (.split 5 (.split 12 (.split 8 (.leaf 61) (.leaf 31) (.leaf 67) (.leaf 60)) (.leaf 58) (.leaf 26) (.leaf 6)) (.leaf 10) (.leaf 40) (.leaf 9)) (.leaf 2)) (.leaf 21) (.leaf 39) (.split 10 (.split 5 (.leaf 40) (.leaf 33) (.leaf 10) (.leaf 9)) (.leaf 17) (.split 5 (.split 12 (.split 8 (.leaf 61) (.leaf 31) (.leaf 64) (.leaf 60)) (.leaf 59) (.leaf 24) (.leaf 6)) (.leaf 33) (.leaf 10) (.leaf 9)) (.leaf 2)))) (.leaf 1) (.leaf 38) (.leaf 43))) (.leaf 11))) (.split 4 (.leaf 12) (.leaf 13) (.split 7 (.leaf 14) (.leaf 16) (.split 11 (.leaf 34) (.split 0 (.leaf 1) (.split 17 (.leaf 4) (.leaf 3) (.split 10 (.leaf 17) (.leaf 2) (.leaf 32) (.leaf 23)) (.split 10 (.leaf 17) (.leaf 2) (.leaf 32) (.leaf 23))) (.split 17 (.leaf 19) (.split 2 (.leaf 21) (.split 10 (.leaf 17) (.leaf 2) (.leaf 32) (.leaf 23)) (.split 10 (.leaf 17) (.leaf 2) (.leaf 32) (.leaf 23)) (.leaf 35)) (.leaf 3) (.leaf 4)) (.leaf 38)) (.split 0 (.leaf 1) (.split 10 (.leaf 17) (.split 17 (.leaf 4) (.leaf 3) (.split 2 (.leaf 21) (.leaf 48) (.split 5 (.leaf 33) (.leaf 40) (.split 8 (.leaf 31) (.leaf 41) (.leaf 30) (.leaf 29)) (.leaf 27)) (.split 5 (.leaf 33) (.leaf 40) (.leaf 20) (.leaf 37))) (.split 5 (.leaf 33) (.leaf 40) (.split 8 (.leaf 31) (.leaf 41) (.leaf 30) (.leaf 42)) (.leaf 37))) (.leaf 2) (.leaf 22)) (.split 10 (.leaf 17) (.split 17 (.leaf 19) (.split 2 (.leaf 21) (.split 5 (.leaf 33) (.leaf 40) (.split 8 (.leaf 31) (.leaf 41) (.leaf 30) (.leaf 42)) (.leaf 37)) (.split 5 (.leaf 33) (.leaf 40) (.split 8 (.leaf 31) (.leaf 41) (.leaf 30) (.leaf 29)) (.leaf 27)) (.leaf 35)) (.leaf 3) (.leaf 4)) (.leaf 2) (.leaf 22)) (.leaf 38)) (.split 0 (.leaf 1) (.split 17 (.leaf 4) (.leaf 3) (.split 2 (.leaf 21) (.leaf 48) (.split 10 (.leaf 17) (.split 12 (.leaf 6) (.leaf 55) (.leaf 25) (.leaf 58)) (.leaf 32) (.leaf 2)) (.split 10 (.leaf 17) (.split 16 (.leaf 8) (.leaf 57) (.leaf 44) (.leaf 53)) (.leaf 32) (.leaf 2))) (.split 8 (.leaf 31) (.leaf 61) (.leaf 30) (.split 5 (.leaf 33) (.leaf 49) (.leaf 42) (.leaf 36)))) (.split 17 (.leaf 19) (.split 10 (.leaf 17) (.leaf 47) (.leaf 32) (.leaf 2)) (.leaf 3) (.leaf 4)) (.leaf 38))) (.leaf 11)) (.split 7 (.leaf 14) (.leaf 16) (.split 11 (.leaf 34) (.split 0 (.leaf 1) (.split 17 (.leaf 4) (.leaf 3) (.split 2 (.leaf 21) (.leaf 48) (.leaf 39) (.split 10 (.leaf 17) (.leaf 2) (.split 5 (.leaf 33) (.leaf 49) (.leaf 10) (.leaf 9)) (.leaf 23))) (.split 10 (.leaf 17) (.leaf 2) (.leaf 63) (.leaf 23))) (.leaf 38) (.leaf 43)) (.split 0 (.leaf 1) (.split 17 (.leaf 4) (.leaf 3) (.split 2 (.leaf 21) (.leaf 48) (.leaf 39) (.split 10 (.leaf 17) (.split 5 (.leaf 33) (.leaf 49) (.leaf 10) (.leaf 9)) (.leaf 2) (.leaf 22))) (.split 10 (.leaf 17) (.split 2 (.leaf 21) (.split 16 (.leaf 8) (.leaf 57) (.leaf 28) (.split 5 (.leaf 10) (.split 12 (.leaf 6) (.leaf 55) (.split 8 (.leaf 31) (.leaf 41) (.leaf 54) (.leaf 66)) (.leaf 56)) (.leaf 52) (.leaf 9))) (.leaf 39) (.split 5 (.leaf 33) (.split 12 (.leaf 6) (.leaf 55) (.leaf 25) (.leaf 65)) (.leaf 10) (.leaf 9))) (.leaf 2) (.leaf 22))) (.leaf 38) (.leaf 43)) (.split 0 (.leaf 1) (.split 17 (.leaf 4) (.leaf 3) (.split 2 (.leaf 21) (.leaf 48) (.leaf 39) (.split 10 (.leaf 17) (.split 5 (.leaf 33) (.leaf 40) (.leaf 10) (.leaf 9)) (.split 5 (.leaf 33) (.leaf 49) (.leaf 10) (.leaf 9)) (.leaf 2))) (.split 2 (.leaf 21) (.split 10 (.leaf 17) (.leaf 50) (.split 5 (.leaf 10) (.split 12 (.leaf 58) (.split 8 (.leaf 31) (.leaf 61) (.leaf 67) (.leaf 60)) (.leaf 26) (.leaf 6)) (.leaf 40) (.leaf 9)) (.leaf 2)) (.leaf 39) (.split 10 (.leaf 17) (.split 5 (.leaf 33) (.leaf 40) (.leaf 10) (.leaf 9)) (.split 5 (.leaf 33) (.split 12 (.leaf 59) (.split 8 (.leaf 31) (.leaf 61) (.leaf 64) (.leaf 60)) (.leaf 24) (.leaf 6)) (.leaf 10) (.leaf 9)) (.leaf 2)))) (.leaf 38) (.leaf 43))) (.leaf 11))) (.leaf 15) (.leaf 0))
private theorem checked : WordCover.checks rows tree (fun _ => none) = true := by decide
private theorem cover (x0 x1 x2 x4 x5 x7 x8 x10 x11 x12 x14 x16 x17 : BitVec 2) :
    (x14 = ((x1 ^^^ 1) ^^^ 1)) ∨
    (x14 = (x0 ^^^ 1)) ∨
    ((x10 ^^^ 1) = (x11 ^^^ 1)) ∨
    (x17 = ((x0 ^^^ 1) ^^^ 1)) ∨
    (x17 = (x0 ^^^ 1)) ∨
    (x11 = (x0 ^^^ 1) ∧ (x0 ^^^ 1) = (x12 ^^^ 1)) ∨
    (x12 = (x10 ^^^ 1)) ∨
    (x11 = (x0 ^^^ 1) ∧ x16 = ((x10 ^^^ 1) ^^^ 1)) ∨
    (x16 = (x0 ^^^ 1)) ∨
    ((x4 ^^^ 1) = (x1 ^^^ 1) ∧ x5 = ((x1 ^^^ 1) ^^^ 1)) ∨
    ((x4 ^^^ 1) = (x1 ^^^ 1) ∧ x5 = (x2 ^^^ 1)) ∨
    ((x7 ^^^ 1) = (x1 ^^^ 1) ∧ x7 = ((x1 ^^^ 1) ^^^ 1)) ∨
    (x14 = (x4 ^^^ 1)) ∨
    (x14 = ((x4 ^^^ 1) ^^^ 1)) ∨
    (x14 = (x7 ^^^ 1)) ∨
    (x14 = (x1 ^^^ 1)) ∨
    (x14 = ((x7 ^^^ 1) ^^^ 1)) ∨
    (x14 = (x10 ^^^ 1)) ∨
    (x16 = (x14 ^^^ 1)) ∨
    (x17 = (x14 ^^^ 1)) ∨
    (x5 = (x1 ^^^ 1) ∧ x4 = (x2 ^^^ 1)) ∨
    (x14 = (x2 ^^^ 1)) ∨
    (x11 = (x1 ^^^ 1) ∧ x10 = ((x1 ^^^ 1) ^^^ 1)) ∨
    ((x10 ^^^ 1) = (x1 ^^^ 1) ∧ x10 = ((x1 ^^^ 1) ^^^ 1)) ∨
    (x12 = (x1 ^^^ 1) ∧ x10 = (x2 ^^^ 1)) ∨
    (x12 = (x1 ^^^ 1) ∧ x11 = (x2 ^^^ 1)) ∨
    (x12 = (x1 ^^^ 1) ∧ x11 = ((x1 ^^^ 1) ^^^ 1)) ∨
    ((x4 ^^^ 1) = (x2 ^^^ 1) ∧ x5 = ((x1 ^^^ 1) ^^^ 1)) ∨
    (x16 = (x1 ^^^ 1) ∧ (x0 ^^^ 1) = (x2 ^^^ 1)) ∨
    ((x7 ^^^ 1) = (x2 ^^^ 1) ∧ x8 = ((x1 ^^^ 1) ^^^ 1)) ∨
    ((x7 ^^^ 1) = (x4 ^^^ 1) ∧ x8 = ((x4 ^^^ 1) ^^^ 1)) ∨
    (x14 = (x8 ^^^ 1)) ∨
    ((x10 ^^^ 1) = (x4 ^^^ 1) ∧ x10 = ((x4 ^^^ 1) ^^^ 1)) ∨
    (x14 = (x5 ^^^ 1)) ∨
    (x14 = (x11 ^^^ 1)) ∨
    (x2 = (x0 ^^^ 1) ∧ (x0 ^^^ 1) = ((x1 ^^^ 1) ^^^ 1)) ∨
    (x8 = (x4 ^^^ 1) ∧ x7 = (x5 ^^^ 1)) ∨
    ((x7 ^^^ 1) = (x4 ^^^ 1) ∧ x7 = (x5 ^^^ 1)) ∨
    (x4 = (x0 ^^^ 1) ∧ (x0 ^^^ 1) = ((x4 ^^^ 1) ^^^ 1)) ∨
    ((x4 ^^^ 1) = (x1 ^^^ 1) ∧ x4 = (x2 ^^^ 1)) ∨
    ((x10 ^^^ 1) = (x5 ^^^ 1) ∧ x11 = ((x4 ^^^ 1) ^^^ 1)) ∨
    ((x10 ^^^ 1) = (x8 ^^^ 1) ∧ x11 = ((x7 ^^^ 1) ^^^ 1)) ∨
    ((x7 ^^^ 1) = (x4 ^^^ 1) ∧ x8 = (x5 ^^^ 1)) ∨
    (x7 = (x0 ^^^ 1) ∧ (x0 ^^^ 1) = ((x7 ^^^ 1) ^^^ 1)) ∨
    (x17 = (x1 ^^^ 1) ∧ x16 = (x2 ^^^ 1)) ∨
    (x8 = (x0 ^^^ 1) ∧ x16 = ((x7 ^^^ 1) ^^^ 1)) ∨
    (x11 = (x0 ^^^ 1) ∧ x16 = (x12 ^^^ 1)) ∨
    (x11 = (x0 ^^^ 1) ∧ x17 = ((x10 ^^^ 1) ^^^ 1)) ∨
    (x17 = (x1 ^^^ 1) ∧ (x0 ^^^ 1) = (x2 ^^^ 1)) ∨
    (x17 = (x4 ^^^ 1) ∧ (x0 ^^^ 1) = (x5 ^^^ 1)) ∨
    ((x10 ^^^ 1) = (x2 ^^^ 1) ∧ x11 = ((x1 ^^^ 1) ^^^ 1)) ∨
    ((x7 ^^^ 1) = (x5 ^^^ 1) ∧ x8 = ((x4 ^^^ 1) ^^^ 1)) ∨
    (x17 = (x5 ^^^ 1) ∧ x16 = ((x4 ^^^ 1) ^^^ 1)) ∨
    (x17 = (x2 ^^^ 1) ∧ x16 = ((x1 ^^^ 1) ^^^ 1)) ∨
    (x17 = (x7 ^^^ 1) ∧ x16 = (x8 ^^^ 1)) ∨
    (x17 = (x11 ^^^ 1) ∧ (x0 ^^^ 1) = (x12 ^^^ 1)) ∨
    ((x10 ^^^ 1) = (x2 ^^^ 1) ∧ x12 = ((x1 ^^^ 1) ^^^ 1)) ∨
    (x17 = (x11 ^^^ 1) ∧ x16 = ((x10 ^^^ 1) ^^^ 1)) ∨
    (x12 = (x2 ^^^ 1) ∧ x11 = ((x1 ^^^ 1) ^^^ 1)) ∨
    (x14 = (x12 ^^^ 1)) ∨
    (x11 = (x7 ^^^ 1) ∧ x10 = (x8 ^^^ 1)) ∨
    (x17 = (x7 ^^^ 1) ∧ (x0 ^^^ 1) = (x8 ^^^ 1)) ∨
    ((x10 ^^^ 1) = (x7 ^^^ 1) ∧ x12 = ((x7 ^^^ 1) ^^^ 1)) ∨
    (x17 = (x10 ^^^ 1) ∧ (x0 ^^^ 1) = (x11 ^^^ 1)) ∨
    (x8 = (x1 ^^^ 1) ∧ x7 = (x2 ^^^ 1)) ∨
    ((x10 ^^^ 1) = (x5 ^^^ 1) ∧ x12 = ((x4 ^^^ 1) ^^^ 1)) ∨
    (x12 = (x8 ^^^ 1) ∧ x11 = ((x7 ^^^ 1) ^^^ 1)) ∨
    ((x10 ^^^ 1) = (x7 ^^^ 1) ∧ x11 = (x8 ^^^ 1)) := by
  let w : Nat → BitVec 2 := fun i => (#[x0,x1,x2,0,x4,x5,0,x7,x8,0,x10,x11,x12,0,x14,0,x16,x17] : Array (BitVec 2))[i]?.getD 0
  obtain ⟨row,hr,hw⟩ := WordCover.cover rows tree checked w
  have h : rows.toList.any (fun r => r.all (fun t => decide (WordCover.holds w t))) = true :=
    List.any_eq_true.mpr ⟨row,hr,List.all_eq_true.mpr (fun t ht => decide_eq_true (hw t ht))⟩
  change List.any ([[((1,true),(14,false))], [((0,false),(14,false))], [((11,false),(10,true))], [((0,true),(17,false))], [((0,false),(17,false))], [((0,false),(11,false)), ((12,false),(0,true))], [((10,false),(12,false))], [((0,false),(11,false)), ((10,true),(16,false))], [((0,false),(16,false))], [((1,false),(4,true)), ((1,true),(5,false))], [((1,false),(4,true)), ((2,false),(5,false))], [((1,false),(7,true)), ((1,true),(7,false))], [((4,false),(14,false))], [((4,true),(14,false))], [((7,false),(14,false))], [((1,false),(14,false))], [((7,true),(14,false))], [((10,false),(14,false))], [((14,false),(16,false))], [((14,false),(17,false))], [((1,false),(5,false)), ((2,false),(4,false))], [((2,false),(14,false))], [((1,false),(11,false)), ((1,true),(10,false))], [((1,false),(10,true)), ((1,true),(10,false))], [((1,false),(12,false)), ((2,false),(10,false))], [((1,false),(12,false)), ((2,false),(11,false))], [((1,false),(12,false)), ((1,true),(11,false))], [((2,false),(4,true)), ((1,true),(5,false))], [((1,false),(16,false)), ((2,false),(0,true))], [((2,false),(7,true)), ((1,true),(8,false))], [((4,false),(7,true)), ((4,true),(8,false))], [((8,false),(14,false))], [((4,false),(10,true)), ((4,true),(10,false))], [((5,false),(14,false))], [((11,false),(14,false))], [((0,false),(2,false)), ((1,true),(0,true))], [((4,false),(8,false)), ((5,false),(7,false))], [((4,false),(7,true)), ((5,false),(7,false))], [((0,false),(4,false)), ((4,true),(0,true))], [((1,false),(4,true)), ((2,false),(4,false))], [((5,false),(10,true)), ((4,true),(11,false))], [((8,false),(10,true)), ((7,true),(11,false))], [((4,false),(7,true)), ((5,false),(8,false))], [((0,false),(7,false)), ((7,true),(0,true))], [((1,false),(17,false)), ((2,false),(16,false))], [((0,false),(8,false)), ((7,true),(16,false))], [((0,false),(11,false)), ((12,false),(16,false))], [((0,false),(11,false)), ((10,true),(17,false))], [((1,false),(17,false)), ((2,false),(0,true))], [((4,false),(17,false)), ((5,false),(0,true))], [((2,false),(10,true)), ((1,true),(11,false))], [((5,false),(7,true)), ((4,true),(8,false))], [((5,false),(17,false)), ((4,true),(16,false))], [((2,false),(17,false)), ((1,true),(16,false))], [((7,false),(17,false)), ((8,false),(16,false))], [((11,false),(17,false)), ((12,false),(0,true))], [((2,false),(10,true)), ((1,true),(12,false))], [((11,false),(17,false)), ((10,true),(16,false))], [((2,false),(12,false)), ((1,true),(11,false))], [((12,false),(14,false))], [((7,false),(11,false)), ((8,false),(10,false))], [((7,false),(17,false)), ((8,false),(0,true))], [((7,false),(10,true)), ((7,true),(12,false))], [((10,false),(17,false)), ((11,false),(0,true))], [((1,false),(8,false)), ((2,false),(7,false))], [((5,false),(10,true)), ((4,true),(12,false))], [((8,false),(12,false)), ((7,true),(11,false))], [((7,false),(10,true)), ((8,false),(11,false))]] : List (List WordCover.Test)) _ = true at h
  simp only [List.any_cons, List.any_nil, List.all_cons, List.all_nil, Bool.or_eq_true,
    Bool.and_eq_true, decide_eq_true_eq, Bool.false_eq_true, or_false, and_true] at h
  exact h

theorem no_design (w : Sequence n) : ¬ UniqueAt 1 w target := by
  intro d
  have h15 := (bits_wc (w 0) (w 15)).mp (d.1.2 (arc 0 15) (by decide))
  have h3 := (bits_wc (w 1) (w 3)).mp (d.1.2 (arc 1 3) (by decide))
  have h6 := (bits_wc (w 4) (w 6)).mp (d.1.2 (arc 4 6) (by decide))
  have h9 := (bits_wc (w 7) (w 9)).mp (d.1.2 (arc 7 9) (by decide))
  have h13 := (bits_wc (w 10) (w 13)).mp (d.1.2 (arc 10 13) (by decide))
  have alts := cover (bits (w 0)) (bits (w 1)) (bits (w 2)) (bits (w 4)) (bits (w 5)) (bits (w 7)) (bits (w 8)) (bits (w 10)) (bits (w 11)) (bits (w 12)) (bits (w 14)) (bits (w 16)) (bits (w 17))
  rcases alts with alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt | alt
  · let r : SecondaryStructure n := ⟨{arc 0 15, arc 3 14, arc 4 6, arc 7 9, arc 10 13},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 15, arc 3 14, arc 4 6, arc 7 9, arc 10 13} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 0 15) (by decide)
    · apply (bits_wc (w 3) (w 14)).mpr
      rw [h3]
      exact alt
    · exact d.1.2 (arc 4 6) (by decide)
    · exact d.1.2 (arc 7 9) (by decide)
    · exact d.1.2 (arc 10 13) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 0 14, arc 1 3, arc 4 6, arc 7 9, arc 10 13},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 14, arc 1 3, arc 4 6, arc 7 9, arc 10 13} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · apply (bits_wc (w 0) (w 14)).mpr
      exact alt
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 4 6) (by decide)
    · exact d.1.2 (arc 7 9) (by decide)
    · exact d.1.2 (arc 10 13) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 0 15, arc 1 3, arc 4 6, arc 7 9, arc 11 13},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 15, arc 1 3, arc 4 6, arc 7 9, arc 11 13} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 0 15) (by decide)
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 4 6) (by decide)
    · exact d.1.2 (arc 7 9) (by decide)
    · apply (bits_wc (w 11) (w 13)).mpr
      rw [h13]
      exact alt
  · let r : SecondaryStructure n := ⟨{arc 1 3, arc 4 6, arc 7 9, arc 10 13, arc 15 17},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 1 3, arc 4 6, arc 7 9, arc 10 13, arc 15 17} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 4 6) (by decide)
    · exact d.1.2 (arc 7 9) (by decide)
    · exact d.1.2 (arc 10 13) (by decide)
    · apply (bits_wc (w 15) (w 17)).mpr
      rw [h15]
      exact alt
  · let r : SecondaryStructure n := ⟨{arc 0 17, arc 1 3, arc 4 6, arc 7 9, arc 10 13},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 17, arc 1 3, arc 4 6, arc 7 9, arc 10 13} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · apply (bits_wc (w 0) (w 17)).mpr
      exact alt
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 4 6) (by decide)
    · exact d.1.2 (arc 7 9) (by decide)
    · exact d.1.2 (arc 10 13) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 0 11, arc 1 3, arc 4 6, arc 7 9, arc 12 15},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 11, arc 1 3, arc 4 6, arc 7 9, arc 12 15} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · apply (bits_wc (w 0) (w 11)).mpr
      exact alt.1
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 4 6) (by decide)
    · exact d.1.2 (arc 7 9) (by decide)
    · apply (bits_wc (w 12) (w 15)).mpr
      rw [h15]
      exact alt.2
  · let r : SecondaryStructure n := ⟨{arc 0 15, arc 1 3, arc 4 6, arc 7 9, arc 10 12},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 15, arc 1 3, arc 4 6, arc 7 9, arc 10 12} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 0 15) (by decide)
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 4 6) (by decide)
    · exact d.1.2 (arc 7 9) (by decide)
    · apply (bits_wc (w 10) (w 12)).mpr
      exact alt
  · let r : SecondaryStructure n := ⟨{arc 0 11, arc 1 3, arc 4 6, arc 7 9, arc 13 16},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 11, arc 1 3, arc 4 6, arc 7 9, arc 13 16} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · apply (bits_wc (w 0) (w 11)).mpr
      exact alt.1
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 4 6) (by decide)
    · exact d.1.2 (arc 7 9) (by decide)
    · apply (bits_wc (w 13) (w 16)).mpr
      rw [h13]
      exact alt.2
  · let r : SecondaryStructure n := ⟨{arc 0 16, arc 1 3, arc 4 6, arc 7 9, arc 10 13},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 16, arc 1 3, arc 4 6, arc 7 9, arc 10 13} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · apply (bits_wc (w 0) (w 16)).mpr
      exact alt
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 4 6) (by decide)
    · exact d.1.2 (arc 7 9) (by decide)
    · exact d.1.2 (arc 10 13) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 0 15, arc 1 6, arc 3 5, arc 7 9, arc 10 13},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 15, arc 1 6, arc 3 5, arc 7 9, arc 10 13} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 0 15) (by decide)
    · apply (bits_wc (w 1) (w 6)).mpr
      rw [h6]
      exact alt.1
    · apply (bits_wc (w 3) (w 5)).mpr
      rw [h3]
      exact alt.2
    · exact d.1.2 (arc 7 9) (by decide)
    · exact d.1.2 (arc 10 13) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 0 15, arc 1 6, arc 2 5, arc 7 9, arc 10 13},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 15, arc 1 6, arc 2 5, arc 7 9, arc 10 13} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 0 15) (by decide)
    · apply (bits_wc (w 1) (w 6)).mpr
      rw [h6]
      exact alt.1
    · apply (bits_wc (w 2) (w 5)).mpr
      exact alt.2
    · exact d.1.2 (arc 7 9) (by decide)
    · exact d.1.2 (arc 10 13) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 0 15, arc 1 9, arc 3 7, arc 4 6, arc 10 13},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 15, arc 1 9, arc 3 7, arc 4 6, arc 10 13} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 0 15) (by decide)
    · apply (bits_wc (w 1) (w 9)).mpr
      rw [h9]
      exact alt.1
    · apply (bits_wc (w 3) (w 7)).mpr
      rw [h3]
      exact alt.2
    · exact d.1.2 (arc 4 6) (by decide)
    · exact d.1.2 (arc 10 13) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 0 15, arc 1 3, arc 4 14, arc 7 9, arc 10 13},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 15, arc 1 3, arc 4 14, arc 7 9, arc 10 13} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 0 15) (by decide)
    · exact d.1.2 (arc 1 3) (by decide)
    · apply (bits_wc (w 4) (w 14)).mpr
      exact alt
    · exact d.1.2 (arc 7 9) (by decide)
    · exact d.1.2 (arc 10 13) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 0 15, arc 1 3, arc 6 14, arc 7 9, arc 10 13},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 15, arc 1 3, arc 6 14, arc 7 9, arc 10 13} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 0 15) (by decide)
    · exact d.1.2 (arc 1 3) (by decide)
    · apply (bits_wc (w 6) (w 14)).mpr
      rw [h6]
      exact alt
    · exact d.1.2 (arc 7 9) (by decide)
    · exact d.1.2 (arc 10 13) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 0 15, arc 1 3, arc 4 6, arc 7 14, arc 10 13},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 15, arc 1 3, arc 4 6, arc 7 14, arc 10 13} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 0 15) (by decide)
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 4 6) (by decide)
    · apply (bits_wc (w 7) (w 14)).mpr
      exact alt
    · exact d.1.2 (arc 10 13) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 0 15, arc 1 14, arc 4 6, arc 7 9, arc 10 13},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 15, arc 1 14, arc 4 6, arc 7 9, arc 10 13} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 0 15) (by decide)
    · apply (bits_wc (w 1) (w 14)).mpr
      exact alt
    · exact d.1.2 (arc 4 6) (by decide)
    · exact d.1.2 (arc 7 9) (by decide)
    · exact d.1.2 (arc 10 13) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 0 15, arc 1 3, arc 4 6, arc 9 14, arc 10 13},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 15, arc 1 3, arc 4 6, arc 9 14, arc 10 13} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 0 15) (by decide)
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 4 6) (by decide)
    · apply (bits_wc (w 9) (w 14)).mpr
      rw [h9]
      exact alt
    · exact d.1.2 (arc 10 13) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 0 15, arc 1 3, arc 4 6, arc 7 9, arc 10 14},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 15, arc 1 3, arc 4 6, arc 7 9, arc 10 14} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 0 15) (by decide)
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 4 6) (by decide)
    · exact d.1.2 (arc 7 9) (by decide)
    · apply (bits_wc (w 10) (w 14)).mpr
      exact alt
  · let r : SecondaryStructure n := ⟨{arc 1 3, arc 4 6, arc 7 9, arc 10 13, arc 14 16},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 1 3, arc 4 6, arc 7 9, arc 10 13, arc 14 16} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 4 6) (by decide)
    · exact d.1.2 (arc 7 9) (by decide)
    · exact d.1.2 (arc 10 13) (by decide)
    · apply (bits_wc (w 14) (w 16)).mpr
      exact alt
  · let r : SecondaryStructure n := ⟨{arc 1 3, arc 4 6, arc 7 9, arc 10 13, arc 14 17},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 1 3, arc 4 6, arc 7 9, arc 10 13, arc 14 17} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 4 6) (by decide)
    · exact d.1.2 (arc 7 9) (by decide)
    · exact d.1.2 (arc 10 13) (by decide)
    · apply (bits_wc (w 14) (w 17)).mpr
      exact alt
  · let r : SecondaryStructure n := ⟨{arc 0 15, arc 1 5, arc 2 4, arc 7 9, arc 10 13},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 15, arc 1 5, arc 2 4, arc 7 9, arc 10 13} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 0 15) (by decide)
    · apply (bits_wc (w 1) (w 5)).mpr
      exact alt.1
    · apply (bits_wc (w 2) (w 4)).mpr
      exact alt.2
    · exact d.1.2 (arc 7 9) (by decide)
    · exact d.1.2 (arc 10 13) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 0 15, arc 2 14, arc 4 6, arc 7 9, arc 10 13},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 15, arc 2 14, arc 4 6, arc 7 9, arc 10 13} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 0 15) (by decide)
    · apply (bits_wc (w 2) (w 14)).mpr
      exact alt
    · exact d.1.2 (arc 4 6) (by decide)
    · exact d.1.2 (arc 7 9) (by decide)
    · exact d.1.2 (arc 10 13) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 0 15, arc 1 11, arc 3 10, arc 4 6, arc 7 9},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 15, arc 1 11, arc 3 10, arc 4 6, arc 7 9} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 0 15) (by decide)
    · apply (bits_wc (w 1) (w 11)).mpr
      exact alt.1
    · apply (bits_wc (w 3) (w 10)).mpr
      rw [h3]
      exact alt.2
    · exact d.1.2 (arc 4 6) (by decide)
    · exact d.1.2 (arc 7 9) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 0 15, arc 1 13, arc 3 10, arc 4 6, arc 7 9},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 15, arc 1 13, arc 3 10, arc 4 6, arc 7 9} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 0 15) (by decide)
    · apply (bits_wc (w 1) (w 13)).mpr
      rw [h13]
      exact alt.1
    · apply (bits_wc (w 3) (w 10)).mpr
      rw [h3]
      exact alt.2
    · exact d.1.2 (arc 4 6) (by decide)
    · exact d.1.2 (arc 7 9) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 0 15, arc 1 12, arc 2 10, arc 4 6, arc 7 9},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 15, arc 1 12, arc 2 10, arc 4 6, arc 7 9} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 0 15) (by decide)
    · apply (bits_wc (w 1) (w 12)).mpr
      exact alt.1
    · apply (bits_wc (w 2) (w 10)).mpr
      exact alt.2
    · exact d.1.2 (arc 4 6) (by decide)
    · exact d.1.2 (arc 7 9) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 0 15, arc 1 12, arc 2 11, arc 4 6, arc 7 9},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 15, arc 1 12, arc 2 11, arc 4 6, arc 7 9} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 0 15) (by decide)
    · apply (bits_wc (w 1) (w 12)).mpr
      exact alt.1
    · apply (bits_wc (w 2) (w 11)).mpr
      exact alt.2
    · exact d.1.2 (arc 4 6) (by decide)
    · exact d.1.2 (arc 7 9) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 0 15, arc 1 12, arc 3 11, arc 4 6, arc 7 9},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 15, arc 1 12, arc 3 11, arc 4 6, arc 7 9} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 0 15) (by decide)
    · apply (bits_wc (w 1) (w 12)).mpr
      exact alt.1
    · apply (bits_wc (w 3) (w 11)).mpr
      rw [h3]
      exact alt.2
    · exact d.1.2 (arc 4 6) (by decide)
    · exact d.1.2 (arc 7 9) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 0 15, arc 2 6, arc 3 5, arc 7 9, arc 10 13},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 15, arc 2 6, arc 3 5, arc 7 9, arc 10 13} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 0 15) (by decide)
    · apply (bits_wc (w 2) (w 6)).mpr
      rw [h6]
      exact alt.1
    · apply (bits_wc (w 3) (w 5)).mpr
      rw [h3]
      exact alt.2
    · exact d.1.2 (arc 7 9) (by decide)
    · exact d.1.2 (arc 10 13) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 1 16, arc 2 15, arc 4 6, arc 7 9, arc 10 13},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 1 16, arc 2 15, arc 4 6, arc 7 9, arc 10 13} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · apply (bits_wc (w 1) (w 16)).mpr
      exact alt.1
    · apply (bits_wc (w 2) (w 15)).mpr
      rw [h15]
      exact alt.2
    · exact d.1.2 (arc 4 6) (by decide)
    · exact d.1.2 (arc 7 9) (by decide)
    · exact d.1.2 (arc 10 13) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 0 15, arc 2 9, arc 3 8, arc 4 6, arc 10 13},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 15, arc 2 9, arc 3 8, arc 4 6, arc 10 13} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 0 15) (by decide)
    · apply (bits_wc (w 2) (w 9)).mpr
      rw [h9]
      exact alt.1
    · apply (bits_wc (w 3) (w 8)).mpr
      rw [h3]
      exact alt.2
    · exact d.1.2 (arc 4 6) (by decide)
    · exact d.1.2 (arc 10 13) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 0 15, arc 1 3, arc 4 9, arc 6 8, arc 10 13},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 15, arc 1 3, arc 4 9, arc 6 8, arc 10 13} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 0 15) (by decide)
    · exact d.1.2 (arc 1 3) (by decide)
    · apply (bits_wc (w 4) (w 9)).mpr
      rw [h9]
      exact alt.1
    · apply (bits_wc (w 6) (w 8)).mpr
      rw [h6]
      exact alt.2
    · exact d.1.2 (arc 10 13) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 0 15, arc 1 3, arc 4 6, arc 8 14, arc 10 13},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 15, arc 1 3, arc 4 6, arc 8 14, arc 10 13} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 0 15) (by decide)
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 4 6) (by decide)
    · apply (bits_wc (w 8) (w 14)).mpr
      exact alt
    · exact d.1.2 (arc 10 13) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 0 15, arc 1 3, arc 4 13, arc 6 10, arc 7 9},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 15, arc 1 3, arc 4 13, arc 6 10, arc 7 9} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 0 15) (by decide)
    · exact d.1.2 (arc 1 3) (by decide)
    · apply (bits_wc (w 4) (w 13)).mpr
      rw [h13]
      exact alt.1
    · apply (bits_wc (w 6) (w 10)).mpr
      rw [h6]
      exact alt.2
    · exact d.1.2 (arc 7 9) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 0 15, arc 1 3, arc 5 14, arc 7 9, arc 10 13},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 15, arc 1 3, arc 5 14, arc 7 9, arc 10 13} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 0 15) (by decide)
    · exact d.1.2 (arc 1 3) (by decide)
    · apply (bits_wc (w 5) (w 14)).mpr
      exact alt
    · exact d.1.2 (arc 7 9) (by decide)
    · exact d.1.2 (arc 10 13) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 0 15, arc 1 3, arc 4 6, arc 7 9, arc 11 14},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 15, arc 1 3, arc 4 6, arc 7 9, arc 11 14} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 0 15) (by decide)
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 4 6) (by decide)
    · exact d.1.2 (arc 7 9) (by decide)
    · apply (bits_wc (w 11) (w 14)).mpr
      exact alt
  · let r : SecondaryStructure n := ⟨{arc 0 2, arc 3 15, arc 4 6, arc 7 9, arc 10 13},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 2, arc 3 15, arc 4 6, arc 7 9, arc 10 13} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · apply (bits_wc (w 0) (w 2)).mpr
      exact alt.1
    · apply (bits_wc (w 3) (w 15)).mpr
      rw [h3, h15]
      exact alt.2
    · exact d.1.2 (arc 4 6) (by decide)
    · exact d.1.2 (arc 7 9) (by decide)
    · exact d.1.2 (arc 10 13) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 0 15, arc 1 3, arc 4 8, arc 5 7, arc 10 13},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 15, arc 1 3, arc 4 8, arc 5 7, arc 10 13} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 0 15) (by decide)
    · exact d.1.2 (arc 1 3) (by decide)
    · apply (bits_wc (w 4) (w 8)).mpr
      exact alt.1
    · apply (bits_wc (w 5) (w 7)).mpr
      exact alt.2
    · exact d.1.2 (arc 10 13) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 0 15, arc 1 3, arc 4 9, arc 5 7, arc 10 13},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 15, arc 1 3, arc 4 9, arc 5 7, arc 10 13} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 0 15) (by decide)
    · exact d.1.2 (arc 1 3) (by decide)
    · apply (bits_wc (w 4) (w 9)).mpr
      rw [h9]
      exact alt.1
    · apply (bits_wc (w 5) (w 7)).mpr
      exact alt.2
    · exact d.1.2 (arc 10 13) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 0 4, arc 1 3, arc 6 15, arc 7 9, arc 10 13},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 4, arc 1 3, arc 6 15, arc 7 9, arc 10 13} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · apply (bits_wc (w 0) (w 4)).mpr
      exact alt.1
    · exact d.1.2 (arc 1 3) (by decide)
    · apply (bits_wc (w 6) (w 15)).mpr
      rw [h6, h15]
      exact alt.2
    · exact d.1.2 (arc 7 9) (by decide)
    · exact d.1.2 (arc 10 13) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 0 15, arc 1 6, arc 2 4, arc 7 9, arc 10 13},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 15, arc 1 6, arc 2 4, arc 7 9, arc 10 13} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 0 15) (by decide)
    · apply (bits_wc (w 1) (w 6)).mpr
      rw [h6]
      exact alt.1
    · apply (bits_wc (w 2) (w 4)).mpr
      exact alt.2
    · exact d.1.2 (arc 7 9) (by decide)
    · exact d.1.2 (arc 10 13) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 0 15, arc 1 3, arc 5 13, arc 6 11, arc 7 9},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 15, arc 1 3, arc 5 13, arc 6 11, arc 7 9} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 0 15) (by decide)
    · exact d.1.2 (arc 1 3) (by decide)
    · apply (bits_wc (w 5) (w 13)).mpr
      rw [h13]
      exact alt.1
    · apply (bits_wc (w 6) (w 11)).mpr
      rw [h6]
      exact alt.2
    · exact d.1.2 (arc 7 9) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 0 15, arc 1 3, arc 4 6, arc 8 13, arc 9 11},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 15, arc 1 3, arc 4 6, arc 8 13, arc 9 11} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 0 15) (by decide)
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 4 6) (by decide)
    · apply (bits_wc (w 8) (w 13)).mpr
      rw [h13]
      exact alt.1
    · apply (bits_wc (w 9) (w 11)).mpr
      rw [h9]
      exact alt.2
  · let r : SecondaryStructure n := ⟨{arc 0 15, arc 1 3, arc 4 9, arc 5 8, arc 10 13},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 15, arc 1 3, arc 4 9, arc 5 8, arc 10 13} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 0 15) (by decide)
    · exact d.1.2 (arc 1 3) (by decide)
    · apply (bits_wc (w 4) (w 9)).mpr
      rw [h9]
      exact alt.1
    · apply (bits_wc (w 5) (w 8)).mpr
      exact alt.2
    · exact d.1.2 (arc 10 13) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 0 7, arc 1 3, arc 4 6, arc 9 15, arc 10 13},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 7, arc 1 3, arc 4 6, arc 9 15, arc 10 13} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · apply (bits_wc (w 0) (w 7)).mpr
      exact alt.1
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 4 6) (by decide)
    · apply (bits_wc (w 9) (w 15)).mpr
      rw [h9, h15]
      exact alt.2
    · exact d.1.2 (arc 10 13) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 1 17, arc 2 16, arc 4 6, arc 7 9, arc 10 13},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 1 17, arc 2 16, arc 4 6, arc 7 9, arc 10 13} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · apply (bits_wc (w 1) (w 17)).mpr
      exact alt.1
    · apply (bits_wc (w 2) (w 16)).mpr
      exact alt.2
    · exact d.1.2 (arc 4 6) (by decide)
    · exact d.1.2 (arc 7 9) (by decide)
    · exact d.1.2 (arc 10 13) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 0 8, arc 1 3, arc 4 6, arc 9 16, arc 10 13},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 8, arc 1 3, arc 4 6, arc 9 16, arc 10 13} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · apply (bits_wc (w 0) (w 8)).mpr
      exact alt.1
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 4 6) (by decide)
    · apply (bits_wc (w 9) (w 16)).mpr
      rw [h9]
      exact alt.2
    · exact d.1.2 (arc 10 13) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 0 11, arc 1 3, arc 4 6, arc 7 9, arc 12 16},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 11, arc 1 3, arc 4 6, arc 7 9, arc 12 16} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · apply (bits_wc (w 0) (w 11)).mpr
      exact alt.1
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 4 6) (by decide)
    · exact d.1.2 (arc 7 9) (by decide)
    · apply (bits_wc (w 12) (w 16)).mpr
      exact alt.2
  · let r : SecondaryStructure n := ⟨{arc 0 11, arc 1 3, arc 4 6, arc 7 9, arc 13 17},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 11, arc 1 3, arc 4 6, arc 7 9, arc 13 17} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · apply (bits_wc (w 0) (w 11)).mpr
      exact alt.1
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 4 6) (by decide)
    · exact d.1.2 (arc 7 9) (by decide)
    · apply (bits_wc (w 13) (w 17)).mpr
      rw [h13]
      exact alt.2
  · let r : SecondaryStructure n := ⟨{arc 1 17, arc 2 15, arc 4 6, arc 7 9, arc 10 13},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 1 17, arc 2 15, arc 4 6, arc 7 9, arc 10 13} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · apply (bits_wc (w 1) (w 17)).mpr
      exact alt.1
    · apply (bits_wc (w 2) (w 15)).mpr
      rw [h15]
      exact alt.2
    · exact d.1.2 (arc 4 6) (by decide)
    · exact d.1.2 (arc 7 9) (by decide)
    · exact d.1.2 (arc 10 13) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 1 3, arc 4 17, arc 5 15, arc 7 9, arc 10 13},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 1 3, arc 4 17, arc 5 15, arc 7 9, arc 10 13} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 1 3) (by decide)
    · apply (bits_wc (w 4) (w 17)).mpr
      exact alt.1
    · apply (bits_wc (w 5) (w 15)).mpr
      rw [h15]
      exact alt.2
    · exact d.1.2 (arc 7 9) (by decide)
    · exact d.1.2 (arc 10 13) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 0 15, arc 2 13, arc 3 11, arc 4 6, arc 7 9},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 15, arc 2 13, arc 3 11, arc 4 6, arc 7 9} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 0 15) (by decide)
    · apply (bits_wc (w 2) (w 13)).mpr
      rw [h13]
      exact alt.1
    · apply (bits_wc (w 3) (w 11)).mpr
      rw [h3]
      exact alt.2
    · exact d.1.2 (arc 4 6) (by decide)
    · exact d.1.2 (arc 7 9) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 0 15, arc 1 3, arc 5 9, arc 6 8, arc 10 13},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 15, arc 1 3, arc 5 9, arc 6 8, arc 10 13} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 0 15) (by decide)
    · exact d.1.2 (arc 1 3) (by decide)
    · apply (bits_wc (w 5) (w 9)).mpr
      rw [h9]
      exact alt.1
    · apply (bits_wc (w 6) (w 8)).mpr
      rw [h6]
      exact alt.2
    · exact d.1.2 (arc 10 13) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 1 3, arc 5 17, arc 6 16, arc 7 9, arc 10 13},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 1 3, arc 5 17, arc 6 16, arc 7 9, arc 10 13} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 1 3) (by decide)
    · apply (bits_wc (w 5) (w 17)).mpr
      exact alt.1
    · apply (bits_wc (w 6) (w 16)).mpr
      rw [h6]
      exact alt.2
    · exact d.1.2 (arc 7 9) (by decide)
    · exact d.1.2 (arc 10 13) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 2 17, arc 3 16, arc 4 6, arc 7 9, arc 10 13},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 2 17, arc 3 16, arc 4 6, arc 7 9, arc 10 13} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · apply (bits_wc (w 2) (w 17)).mpr
      exact alt.1
    · apply (bits_wc (w 3) (w 16)).mpr
      rw [h3]
      exact alt.2
    · exact d.1.2 (arc 4 6) (by decide)
    · exact d.1.2 (arc 7 9) (by decide)
    · exact d.1.2 (arc 10 13) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 1 3, arc 4 6, arc 7 17, arc 8 16, arc 10 13},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 1 3, arc 4 6, arc 7 17, arc 8 16, arc 10 13} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 4 6) (by decide)
    · apply (bits_wc (w 7) (w 17)).mpr
      exact alt.1
    · apply (bits_wc (w 8) (w 16)).mpr
      exact alt.2
    · exact d.1.2 (arc 10 13) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 1 3, arc 4 6, arc 7 9, arc 11 17, arc 12 15},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 1 3, arc 4 6, arc 7 9, arc 11 17, arc 12 15} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 4 6) (by decide)
    · exact d.1.2 (arc 7 9) (by decide)
    · apply (bits_wc (w 11) (w 17)).mpr
      exact alt.1
    · apply (bits_wc (w 12) (w 15)).mpr
      rw [h15]
      exact alt.2
  · let r : SecondaryStructure n := ⟨{arc 0 15, arc 2 13, arc 3 12, arc 4 6, arc 7 9},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 15, arc 2 13, arc 3 12, arc 4 6, arc 7 9} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 0 15) (by decide)
    · apply (bits_wc (w 2) (w 13)).mpr
      rw [h13]
      exact alt.1
    · apply (bits_wc (w 3) (w 12)).mpr
      rw [h3]
      exact alt.2
    · exact d.1.2 (arc 4 6) (by decide)
    · exact d.1.2 (arc 7 9) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 1 3, arc 4 6, arc 7 9, arc 11 17, arc 13 16},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 1 3, arc 4 6, arc 7 9, arc 11 17, arc 13 16} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 4 6) (by decide)
    · exact d.1.2 (arc 7 9) (by decide)
    · apply (bits_wc (w 11) (w 17)).mpr
      exact alt.1
    · apply (bits_wc (w 13) (w 16)).mpr
      rw [h13]
      exact alt.2
  · let r : SecondaryStructure n := ⟨{arc 0 15, arc 2 12, arc 3 11, arc 4 6, arc 7 9},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 15, arc 2 12, arc 3 11, arc 4 6, arc 7 9} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 0 15) (by decide)
    · apply (bits_wc (w 2) (w 12)).mpr
      exact alt.1
    · apply (bits_wc (w 3) (w 11)).mpr
      rw [h3]
      exact alt.2
    · exact d.1.2 (arc 4 6) (by decide)
    · exact d.1.2 (arc 7 9) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 0 15, arc 1 3, arc 4 6, arc 7 9, arc 12 14},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 15, arc 1 3, arc 4 6, arc 7 9, arc 12 14} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 0 15) (by decide)
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 4 6) (by decide)
    · exact d.1.2 (arc 7 9) (by decide)
    · apply (bits_wc (w 12) (w 14)).mpr
      exact alt
  · let r : SecondaryStructure n := ⟨{arc 0 15, arc 1 3, arc 4 6, arc 7 11, arc 8 10},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 15, arc 1 3, arc 4 6, arc 7 11, arc 8 10} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 0 15) (by decide)
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 4 6) (by decide)
    · apply (bits_wc (w 7) (w 11)).mpr
      exact alt.1
    · apply (bits_wc (w 8) (w 10)).mpr
      exact alt.2
  · let r : SecondaryStructure n := ⟨{arc 1 3, arc 4 6, arc 7 17, arc 8 15, arc 10 13},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 1 3, arc 4 6, arc 7 17, arc 8 15, arc 10 13} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 4 6) (by decide)
    · apply (bits_wc (w 7) (w 17)).mpr
      exact alt.1
    · apply (bits_wc (w 8) (w 15)).mpr
      rw [h15]
      exact alt.2
    · exact d.1.2 (arc 10 13) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 0 15, arc 1 3, arc 4 6, arc 7 13, arc 9 12},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 15, arc 1 3, arc 4 6, arc 7 13, arc 9 12} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 0 15) (by decide)
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 4 6) (by decide)
    · apply (bits_wc (w 7) (w 13)).mpr
      rw [h13]
      exact alt.1
    · apply (bits_wc (w 9) (w 12)).mpr
      rw [h9]
      exact alt.2
  · let r : SecondaryStructure n := ⟨{arc 1 3, arc 4 6, arc 7 9, arc 10 17, arc 11 15},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 1 3, arc 4 6, arc 7 9, arc 10 17, arc 11 15} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 4 6) (by decide)
    · exact d.1.2 (arc 7 9) (by decide)
    · apply (bits_wc (w 10) (w 17)).mpr
      exact alt.1
    · apply (bits_wc (w 11) (w 15)).mpr
      rw [h15]
      exact alt.2
  · let r : SecondaryStructure n := ⟨{arc 0 15, arc 1 8, arc 2 7, arc 4 6, arc 10 13},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 15, arc 1 8, arc 2 7, arc 4 6, arc 10 13} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 0 15) (by decide)
    · apply (bits_wc (w 1) (w 8)).mpr
      exact alt.1
    · apply (bits_wc (w 2) (w 7)).mpr
      exact alt.2
    · exact d.1.2 (arc 4 6) (by decide)
    · exact d.1.2 (arc 10 13) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 0 15, arc 1 3, arc 5 13, arc 6 12, arc 7 9},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 15, arc 1 3, arc 5 13, arc 6 12, arc 7 9} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 0 15) (by decide)
    · exact d.1.2 (arc 1 3) (by decide)
    · apply (bits_wc (w 5) (w 13)).mpr
      rw [h13]
      exact alt.1
    · apply (bits_wc (w 6) (w 12)).mpr
      rw [h6]
      exact alt.2
    · exact d.1.2 (arc 7 9) (by decide)
  · let r : SecondaryStructure n := ⟨{arc 0 15, arc 1 3, arc 4 6, arc 8 12, arc 9 11},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 15, arc 1 3, arc 4 6, arc 8 12, arc 9 11} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 0 15) (by decide)
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 4 6) (by decide)
    · apply (bits_wc (w 8) (w 12)).mpr
      exact alt.1
    · apply (bits_wc (w 9) (w 11)).mpr
      rw [h9]
      exact alt.2
  · let r : SecondaryStructure n := ⟨{arc 0 15, arc 1 3, arc 4 6, arc 7 13, arc 8 11},by decide,by decide⟩
    apply reject_rival d r (by decide) (by decide) (by decide)
    intro a ha
    change a ∈ {arc 0 15, arc 1 3, arc 4 6, arc 7 13, arc 8 11} at ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl | rfl | rfl
    · exact d.1.2 (arc 0 15) (by decide)
    · exact d.1.2 (arc 1 3) (by decide)
    · exact d.1.2 (arc 4 6) (by decide)
    · apply (bits_wc (w 7) (w 13)).mpr
      rw [h13]
      exact alt.1
    · apply (bits_wc (w 8) (w 11)).mpr
      exact alt.2
#print axioms no_design
end P1
end RNA.Hairpin.Locality
