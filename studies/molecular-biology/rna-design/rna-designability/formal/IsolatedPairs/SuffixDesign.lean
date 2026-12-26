import IsolatedPairs.SuffixWalk
import IsolatedPairs.SuffixChart
import IsolatedPairs.WalkBalance
import IsolatedPairs.RepeatWindows
open RNA WalkMatching RegularFold SuffixWalk
namespace SuffixDesign

-- RNA-site ordinal translated directly to its non-epsilon graph edge.
def slot (m p : Nat) :=
  if p < 10*m then p%10 else
  if p < 10*m+4 then 11+(p-10*m) else 15+((p-(10*m+4))%6)

theorem index_site (p : Fin (4+8*(2*m))) :
    (index m (site m p)).val = slot m p.val := by
  change idx m (if p.val < 10*m then p.val else p.val+1) = _
  unfold slot idx; split_ifs <;> omega

def decode : Nat → Nucleotide
  | 0 => .A
  | 1 => .U
  | 2 => .C
  | _ => .G

def word (m : Nat) : Sequence (4+8*(2*m)) := fun i =>
  decode ((walk m).edge (site m i)).base

private theorem nonEpsilon (p : Fin (4+8*(2*m))) :
    ((walk m).edge (site m p)).base < 4 := by
  have control : ∀ j : Fin 23, j.val ≠ 10 → j.val < 21 → (lookup j).base < 4 := by decide
  apply control
  all_goals rw [index_site]; unfold slot; split_ifs <;> omega

theorem allFits (a : Arc (4+8*(2*m))) (comp : Compatible (word m a.left) (word m a.right)) :
    fits ((walk m).edge (site m a.left)) ((walk m).edge (site m a.right)) := by
  have control : ∀ x y : Fin 4, Compatible (decode x.val) (decode y.val) →
      y.val = x.val ^^^ 1 := by decide
  exact ⟨nonEpsilon a.left,control ⟨_,nonEpsilon a.left⟩ ⟨_,nonEpsilon a.right⟩ comp⟩

private def Good (x y : Nat) : Prop :=
  ((x = 0 ∨ x = 1 ∨ x = 5 ∨ x = 6 ∨ x = 11) ∧
   (y = 14 ∨ y = 15 ∨ y = 17 ∨ y = 18 ∨ y = 20)) ∨
  (x = 2 ∧ y = 4) ∨ (x = 7 ∧ y = 9)

private theorem good_letters : ∀ x y : Fin 23, Good x.val y.val →
    Compatible (decode (lookup x).base) (decode (lookup y).base) := by
  unfold Good; decide

theorem targetFits (m : Nat) : StructureCompatible (word m) (SuffixChart.T (2*m)) := by
  intro a ha
  apply good_letters (index m (site m a.left)) (index m (site m a.right))
  rw [index_site,index_site]
  have loc := (SuffixChart.mem_chart a).mp ha
  rcases loc with h|⟨j,hj,h|h|h⟩ <;> unfold Good slot <;> split_ifs <;> omega

theorem certificate (m : Nat) : UniqueDesigns (word m) (SuffixChart.T (2*m)) := by
  apply WalkBalance.designs (s := 1) (walk m) (site m) _ _ allFits (targetFits m)
  · rw [SuffixChart.count]
    have h := balance m
    push_cast
    omega
  · decide
  · intro v fold
    rw [(endpoints m).1,(endpoints m).2] at fold
    exact PeriodTables.Suffix.sound fold

theorem chart (m : Nat) : Designable ((RepeatWall.target (2*m)).pullbackOrderEmbedding
    (RepeatWall.omitExterior (2*m)).emb) := ⟨word m,certificate m⟩

theorem antichain_of_prefix (positiveChart : ∀ k : Nat, let r := 2*k+2
    Designable ((RepeatWall.target r).pullbackOrderEmbedding (RepeatWall.omitCenter r).emb)) :
    ∃ seq : Nat → WallAntichain.Core, StrictMono (fun i => (seq i).n) ∧
      ∀ i j, i ≠ j → ¬ GapBasis.Occurs (seq i).target (seq j).target := by
  apply RepeatWindows.antichain_of_charts
  intro k
  exact ⟨positiveChart k,by simpa only [Nat.mul_succ] using chart (k+1)⟩

#print axioms certificate
#print axioms antichain_of_prefix
end SuffixDesign
