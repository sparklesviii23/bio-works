import IsolatedPairs.SuffixDesign
import IsolatedPairs.PrefixWalk
import IsolatedPairs.PrefixChart
import IsolatedPairs.WalkBalance
import IsolatedPairs.RepeatWindows
open RNA WalkMatching RegularFold PrefixWalk
namespace PrefixDesign

-- RNA-site ordinal translated directly to its non-epsilon graph edge.
def slot (m p : Nat) :=
  if p < 9 then p else if p < 9+10*m then 9+((p-9)%10) else
  if p < 9+16*m then 20+((p-(9+10*m))%6) else 27+(p-(9+16*m))

theorem index_site (p : Fin (14+8*(2*m))) :
    (index m (site m p)).val = slot m p.val := by
  change idx m (walkSite m p.val) = _
  unfold slot idx walkSite; split_ifs <;> omega

open SuffixDesign (decode)

def word (m : Nat) : Sequence (14+8*(2*m)) := fun i =>
  decode ((walk m).edge (site m i)).base

private theorem nonEpsilon (p : Fin (14+8*(2*m))) :
    ((walk m).edge (site m p)).base < 4 := by
  have control : ∀ j : Fin 33, j.val ≠ 19 → j.val ≠ 26 → j.val < 32 → (lookup j).base < 4 := by decide
  apply control
  all_goals rw [index_site]; unfold slot; split_ifs <;> omega

theorem allFits (a : Arc (14+8*(2*m))) (comp : Compatible (word m a.left) (word m a.right)) :
    fits ((walk m).edge (site m a.left)) ((walk m).edge (site m a.right)) := by
  have control : ∀ x y : Fin 4, Compatible (decode x.val) (decode y.val) →
      y.val = x.val ^^^ 1 := by decide
  exact ⟨nonEpsilon a.left,control ⟨_,nonEpsilon a.left⟩ ⟨_,nonEpsilon a.right⟩ comp⟩

private def Good (x y : Nat) : Prop :=
  ((x=0 ∨ x=6) ∧ (y=2 ∨ y=8)) ∨
  ((x=3 ∨ x=5) ∧ (y=27 ∨ y=28)) ∨ (x=29 ∧ y=31) ∨
  ((x=9 ∨ x=10 ∨ x=11) ∧ (y=13 ∨ y=23 ∨ y=25)) ∨
  ((x=14 ∨ x=15 ∨ x=16) ∧ (y=18 ∨ y=20 ∨ y=22))

private theorem good_letters : ∀ x y : Fin 33, Good x.val y.val →
    Compatible (decode (lookup x).base) (decode (lookup y).base) := by
  unfold Good; decide

set_option maxHeartbeats 1500000 in
theorem targetFits (m : Nat) : StructureCompatible (word m) (PrefixChart.T (2*m)) := by
  intro a ha
  apply good_letters (index m (site m a.left)) (index m (site m a.right))
  rw [index_site,index_site]
  have loc := (PrefixChart.mem_chart a).mp ha
  rcases loc with h|h|h|h|h|⟨j,hj,h|h|h⟩ <;> unfold Good slot <;> split_ifs <;> omega

theorem certificate (m : Nat) : UniqueDesigns (word m) (PrefixChart.T (2*m)) := by
  apply WalkBalance.designs (s := 2) (walk m) (site m) _ _ allFits (targetFits m)
  · rw [PrefixChart.count]
    have h := balance m
    push_cast
    omega
  · decide
  · intro v fold
    rw [(endpoints m).1,(endpoints m).2] at fold
    exact PeriodTables.Prefix.sound fold

theorem chart (m : Nat) : Designable ((RepeatWall.target (2*m)).pullbackOrderEmbedding
    (RepeatWall.omitCenter (2*m)).emb) := ⟨word m,certificate m⟩

theorem antichain :
    ∃ seq : Nat → WallAntichain.Core, StrictMono (fun i => (seq i).n) ∧
      ∀ i j, i ≠ j → ¬ GapBasis.Occurs (seq i).target (seq j).target := by
  apply SuffixDesign.antichain_of_prefix
  intro k
  simpa only [Nat.mul_succ] using chart (k+1)

#print axioms certificate
#print axioms antichain
end PrefixDesign
