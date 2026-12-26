import IsolatedPairs.WindowGlue
import Mathlib.Tactic.NormNum
open RNA IsolatedGap ChainPeriod WindowGlue
namespace RepeatWindows
open RepeatWall
set_option maxHeartbeats 10000000

-- The two arms of each window are translated copies of contiguous intervals.
-- The omitted center between them can have arbitrary length.
def head (k i : Nat) : Fin (width (k+2)) :=
  ⟨9+5*(min i (k+1)), by unfold width; have := Nat.min_le_right i (k+1); omega⟩

namespace Prefix
def pos (k u : Nat) := if u < 19 then u else u+4+8*k

def emb (k : Nat) : Fin 30 ↪o Fin (width (k+2)) :=
  OrderEmbedding.ofStrictMono (fun u => ⟨pos k u.val, by
    unfold width pos; split <;> omega⟩)
    (by intro a b hab; change a.val < b.val at hab
        change pos k a.val < pos k b.val
        unfold pos; split <;> split <;> omega)

private theorem coordinates : coords ChainPrefix.target = {(0,2), (3,26), (5,25), (6,8), (9,24), (10,22), (11,13), (14,21), (15,19), (16,18), (27,29)} := by decide
private def Hit (k x y : Nat) : Prop :=
  (x = pos k 0 ∧ y = pos k 2) ∨
  (x = pos k 3 ∧ y = pos k 26) ∨
  (x = pos k 5 ∧ y = pos k 25) ∨
  (x = pos k 6 ∧ y = pos k 8) ∨
  (x = pos k 9 ∧ y = pos k 24) ∨
  (x = pos k 10 ∧ y = pos k 22) ∨
  (x = pos k 11 ∧ y = pos k 13) ∨
  (x = pos k 14 ∧ y = pos k 21) ∨
  (x = pos k 15 ∧ y = pos k 19) ∨
  (x = pos k 16 ∧ y = pos k 18) ∨
  (x = pos k 27 ∧ y = pos k 29)
private theorem hits (k : Nat) (a : Arc (width (k+2))) :
    a ∈ (ChainPrefix.target.mapOrderEmbedding (emb k)).arcs ↔ Hit k a.left.val a.right.val := by
  rw [mapped _ _ (pos k) (fun _ => rfl), coordinates]
  simp [Hit, Finset.image_insert, Prod.mk.injEq]

private def Gap (k x y : Nat) := 19 ≤ x ∧ y < 23+8*k
private theorem classifies (k x y : Nat) (loc : location (k+2) x y) :
    Hit k x y ∨ Gap k x y := by
  unfold Hit Gap
  norm_num [pos]
  rcases loc with h|h|h|h|h|h|⟨j,hj,h|h|h⟩ <;> omega
private theorem contained (k x y : Nat) (h : Hit k x y) : location (k+2) x y := by
  unfold Hit at h
  norm_num [pos] at h
  rcases h with h|h|h|h|h|h|h|h|h|h|h
  · left; omega
  · right; left; omega
  · right; right; left; omega
  · right; right; right; left; omega
  · right; right; right; right; right; right; refine ⟨0,by omega,?_⟩; left; omega
  · right; right; right; right; right; right; refine ⟨0,by omega,?_⟩; right; left; omega
  · right; right; right; right; right; right; refine ⟨0,by omega,?_⟩; right; right; omega
  · right; right; right; right; right; right; refine ⟨1,by omega,?_⟩; left; omega
  · right; right; right; right; right; right; refine ⟨1,by omega,?_⟩; right; left; omega
  · right; right; right; right; right; right; refine ⟨1,by omega,?_⟩; right; right; omega
  · right; right; right; right; left; omega
private theorem frame_exists (k : Nat) :
    ∃ F, ∃ g : GapCondition (emb k) F, target (k+2) = glue (emb k) F g ChainPrefix.target := by
  apply assemble
  · intro a ha
    exact (mem_target a).mpr (contained k _ _ ((hits k a).mp ha))
  · intro a ha absent
    have gap := (classifies k _ _ ((mem_target a).mp ha)).resolve_left (fun h => absent ((hits k a).mpr h))
    unfold Gap at gap
    right; intro j; change pos k j.val < a.left.val ∨ a.right.val < pos k j.val; unfold pos; split <;> omega
theorem window (k : Nat) :
    Window (target (k+2)) ChainPrefix.target 9 14 (head k 0) (head k 1) := by
  obtain ⟨F,g,eq⟩ := frame_exists k
  refine ⟨emb k,F,g,eq,?_,?_⟩ <;> apply Fin.ext
  · change pos k 9 = 9+5*min 0 (k+1)
    rw [Nat.min_eq_left (by omega : 0 ≤ k+1)]
    first | rfl | (simp [pos]; omega)
  · change pos k 14 = 9+5*min 1 (k+1)
    rw [Nat.min_eq_left (by omega : 1 ≤ k+1)]
    first | rfl | (simp [pos]; omega)
end Prefix

namespace Middle
def pos (k i u : Nat) := if u < 15 then 9+5*i+u else 9+5*i+u+4+8*(k-i-1)

def emb (k i : Nat) (hi : i < k) : Fin 24 ↪o Fin (width (k+2)) :=
  OrderEmbedding.ofStrictMono (fun u => ⟨pos k i u.val, by
    unfold width pos; split <;> omega⟩)
    (by intro a b hab; change a.val < b.val at hab
        change pos k i a.val < pos k i b.val
        unfold pos; split <;> split <;> omega)

private theorem coordinates : coords ChainMiddle.target = {(0,23), (1,21), (2,4), (5,20), (6,18), (7,9), (10,17), (11,15), (12,14)} := by decide
private def Hit (k i x y : Nat) : Prop :=
  (x = pos k i 0 ∧ y = pos k i 23) ∨
  (x = pos k i 1 ∧ y = pos k i 21) ∨
  (x = pos k i 2 ∧ y = pos k i 4) ∨
  (x = pos k i 5 ∧ y = pos k i 20) ∨
  (x = pos k i 6 ∧ y = pos k i 18) ∨
  (x = pos k i 7 ∧ y = pos k i 9) ∨
  (x = pos k i 10 ∧ y = pos k i 17) ∨
  (x = pos k i 11 ∧ y = pos k i 15) ∨
  (x = pos k i 12 ∧ y = pos k i 14)
private theorem hits (k i : Nat) (hi : i < k) (a : Arc (width (k+2))) :
    a ∈ (ChainMiddle.target.mapOrderEmbedding (emb k i hi)).arcs ↔ Hit k i a.left.val a.right.val := by
  rw [mapped _ _ (pos k i) (fun _ => rfl), coordinates]
  simp [Hit, Finset.image_insert, Prod.mk.injEq]

private def Gap (k i x y : Nat) := y < 9+5*i ∨ 29+8*k-3*i ≤ x ∨ (x < 9+5*i ∧ 29+8*k-3*i ≤ y) ∨ (24+5*i ≤ x ∧ y < 20+8*k-3*i)
private theorem classifies (k i x y : Nat) (hi : i < k) (loc : location (k+2) x y) :
    Hit k i x y ∨ Gap k i x y := by
  unfold Hit Gap
  norm_num [pos]
  rcases loc with h|h|h|h|h|h|⟨j,hj,h|h|h⟩ <;> omega
private theorem contained (k i x y : Nat) (hi : i < k) (h : Hit k i x y) : location (k+2) x y := by
  unfold Hit at h
  norm_num [pos] at h
  rcases h with h|h|h|h|h|h|h|h|h
  · right; right; right; right; right; right; refine ⟨i+0,by omega,?_⟩; left; omega
  · right; right; right; right; right; right; refine ⟨i+0,by omega,?_⟩; right; left; omega
  · right; right; right; right; right; right; refine ⟨i+0,by omega,?_⟩; right; right; omega
  · right; right; right; right; right; right; refine ⟨i+1,by omega,?_⟩; left; omega
  · right; right; right; right; right; right; refine ⟨i+1,by omega,?_⟩; right; left; omega
  · right; right; right; right; right; right; refine ⟨i+1,by omega,?_⟩; right; right; omega
  · right; right; right; right; right; right; refine ⟨i+2,by omega,?_⟩; left; omega
  · right; right; right; right; right; right; refine ⟨i+2,by omega,?_⟩; right; left; omega
  · right; right; right; right; right; right; refine ⟨i+2,by omega,?_⟩; right; right; omega
private theorem frame_exists (k i : Nat) (hi : i < k) :
    ∃ F, ∃ g : GapCondition (emb k i hi) F, target (k+2) = glue (emb k i hi) F g ChainMiddle.target := by
  apply assemble
  · intro a ha
    exact (mem_target a).mpr (contained k i _ _ hi ((hits k i hi a).mp ha))
  · intro a ha absent
    have gap := (classifies k i _ _ hi ((mem_target a).mp ha)).resolve_left (fun h => absent ((hits k i hi a).mpr h))
    unfold Gap at gap
    rcases gap with g|g|g|g
    · right; intro j; change pos k i j.val < a.left.val ∨ a.right.val < pos k i j.val; unfold pos; split <;> omega
    · right; intro j; change pos k i j.val < a.left.val ∨ a.right.val < pos k i j.val; unfold pos; split <;> omega
    · left; intro j; change a.left.val < pos k i j.val ∧ pos k i j.val < a.right.val; unfold pos; split <;> omega
    · right; intro j; change pos k i j.val < a.left.val ∨ a.right.val < pos k i j.val; unfold pos; split <;> omega
theorem window (k i : Nat) (hi : i < k) :
    Window (target (k+2)) ChainMiddle.target 0 10 (head k i) (head k (i+2)) := by
  obtain ⟨F,g,eq⟩ := frame_exists k i hi
  refine ⟨emb k i hi,F,g,eq,?_,?_⟩ <;> apply Fin.ext
  · change pos k i 0 = 9+5*min i (k+1)
    rw [Nat.min_eq_left (by omega : i ≤ k+1)]
    first | rfl | (simp [pos]; omega)
  · change pos k i 10 = 9+5*min (i+2) (k+1)
    rw [Nat.min_eq_left (by omega : (i+2) ≤ k+1)]
    first | rfl | (simp [pos]; omega)
end Middle

namespace Suffix
def pos (k u : Nat) := 9+5*k+u

def emb (k : Nat) : Fin 20 ↪o Fin (width (k+2)) :=
  OrderEmbedding.ofStrictMono (fun u => ⟨pos k u.val, by
    unfold width pos; omega⟩)
    (by intro a b hab; change a.val < b.val at hab
        change pos k a.val < pos k b.val
        unfold pos; omega)

private theorem coordinates : coords ChainSuffix.target = {(0,19), (1,17), (2,4), (5,16), (6,14), (7,9), (10,13)} := by decide
private def Hit (k x y : Nat) : Prop :=
  (x = pos k 0 ∧ y = pos k 19) ∨
  (x = pos k 1 ∧ y = pos k 17) ∨
  (x = pos k 2 ∧ y = pos k 4) ∨
  (x = pos k 5 ∧ y = pos k 16) ∨
  (x = pos k 6 ∧ y = pos k 14) ∨
  (x = pos k 7 ∧ y = pos k 9) ∨
  (x = pos k 10 ∧ y = pos k 13)
private theorem hits (k : Nat) (a : Arc (width (k+2))) :
    a ∈ (ChainSuffix.target.mapOrderEmbedding (emb k)).arcs ↔ Hit k a.left.val a.right.val := by
  rw [mapped _ _ (pos k) (fun _ => rfl), coordinates]
  simp [Hit, Finset.image_insert, Prod.mk.injEq]

private def Gap (k x y : Nat) := y < 9+5*k ∨ 29+5*k ≤ x ∨ (x < 9+5*k ∧ 29+5*k ≤ y)
private theorem classifies (k x y : Nat) (loc : location (k+2) x y) :
    Hit k x y ∨ Gap k x y := by
  unfold Hit Gap
  norm_num [pos]
  rcases loc with h|h|h|h|h|h|⟨j,hj,h|h|h⟩ <;> omega
private theorem contained (k x y : Nat) (h : Hit k x y) : location (k+2) x y := by
  unfold Hit at h
  norm_num [pos] at h
  rcases h with h|h|h|h|h|h|h
  · right; right; right; right; right; right; refine ⟨k+0,by omega,?_⟩; left; omega
  · right; right; right; right; right; right; refine ⟨k+0,by omega,?_⟩; right; left; omega
  · right; right; right; right; right; right; refine ⟨k+0,by omega,?_⟩; right; right; omega
  · right; right; right; right; right; right; refine ⟨k+1,by omega,?_⟩; left; omega
  · right; right; right; right; right; right; refine ⟨k+1,by omega,?_⟩; right; left; omega
  · right; right; right; right; right; right; refine ⟨k+1,by omega,?_⟩; right; right; omega
  · right; right; right; right; right; left; omega
private theorem frame_exists (k : Nat) :
    ∃ F, ∃ g : GapCondition (emb k) F, target (k+2) = glue (emb k) F g ChainSuffix.target := by
  apply assemble
  · intro a ha
    exact (mem_target a).mpr (contained k _ _ ((hits k a).mp ha))
  · intro a ha absent
    have gap := (classifies k _ _ ((mem_target a).mp ha)).resolve_left (fun h => absent ((hits k a).mpr h))
    unfold Gap at gap
    rcases gap with g|g|g
    · right; intro j; change pos k j.val < a.left.val ∨ a.right.val < pos k j.val; unfold pos; omega
    · right; intro j; change pos k j.val < a.left.val ∨ a.right.val < pos k j.val; unfold pos; omega
    · left; intro j; change a.left.val < pos k j.val ∧ pos k j.val < a.right.val; unfold pos; omega
theorem window (k : Nat) :
    Window (target (k+2)) ChainSuffix.target 0 5 (head k k) (head k (k+1)) := by
  obtain ⟨F,g,eq⟩ := frame_exists k
  refine ⟨emb k,F,g,eq,?_,?_⟩ <;> apply Fin.ext
  · change pos k 0 = 9+5*min k (k+1)
    rw [Nat.min_eq_left (by omega : k ≤ k+1)]
    first | rfl | (simp [pos]; omega)
  · change pos k 5 = 9+5*min (k+1) (k+1)
    rw [Nat.min_eq_left (by omega : (k+1) ≤ k+1)]
    first | rfl | (simp [pos]; omega)
end Suffix

theorem undesignable (k : Nat) : ¬ Designable (target (k+2)) :=
  conflict _ (head k) k (Prefix.window k) (Middle.window k) (Suffix.window k)

theorem antichain_of_charts (charts : ∀ k : Nat, let r := 2*k+2
    Designable ((target r).pullbackOrderEmbedding (omitCenter r).emb) ∧
    Designable ((target r).pullbackOrderEmbedding (omitExterior r).emb)) :
    ∃ seq : Nat → WallAntichain.Core, StrictMono (fun i => (seq i).n) ∧
      ∀ i j, i ≠ j → ¬ GapBasis.Occurs (seq i).target (seq j).target :=
  family_suffices (fun k => ⟨undesignable (2*k), charts k⟩)

#print axioms antichain_of_charts
#print axioms undesignable
end RepeatWindows
