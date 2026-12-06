import IsolatedPairs.RepeatTarget
import Mathlib.Tactic
open RNA RepeatWall
namespace SuffixChart

def embedding (r : Nat) : Fin (4+8*r) ↪o Fin (width r) := (omitExterior r).emb
noncomputable def T (r : Nat) : SecondaryStructure (4+8*r) := (target r).pullbackOrderEmbedding (embedding r)

def Shape (r x y : Nat) : Prop :=
  (x = 5*r ∧ y = 5*r+3) ∨ ∃ j < r,
    (x = 5*j ∧ y+3*j = 3+8*r) ∨
    (x = 5*j+1 ∧ y+3*j = 1+8*r) ∨ (x = 5*j+2 ∧ y = 5*j+4)

theorem mem_chart (a : Arc (4+8*r)) : a ∈ (T r).arcs ↔ Shape r a.left a.right := by
  rw [T, SecondaryStructure.mem_pullbackOrderEmbedding_iff, mem_target]
  change location r (9+a.left.val) (9+a.right.val) ↔ _
  have bound := a.right.isLt
  have ord := a.ordered
  constructor
  · intro h
    rcases h with h|h|h|h|h|h|⟨j,hj,h⟩
    all_goals first | (exfalso; omega) | (left; omega) | (right; exact ⟨j,hj,by omega⟩)
  · rintro (h|⟨j,hj,h⟩)
    · unfold location; omega
    · right; right; right; right; right; right
      exact ⟨j,hj,by omega⟩

-- Number the three arcs of shell j by 3*j, 3*j+1 and 3*j+2.
def leftAt (r t : Nat) := if t = 3*r then 5*r else 5*(t/3)+t%3
def rightAt (r t : Nat) := if t = 3*r then 5*r+3 else
  if t%3 = 0 then 3+8*r-3*(t/3) else
  if t%3 = 1 then 1+8*r-3*(t/3) else 5*(t/3)+4

def arc (r : Nat) (t : Fin (1+3*r)) : Arc (4+8*r) :=
  ⟨⟨leftAt r t,by unfold leftAt; split <;> omega⟩,
   ⟨rightAt r t,by unfold rightAt; split_ifs <;> omega⟩,
   by change leftAt r t.val < rightAt r t.val
      unfold leftAt rightAt; split_ifs <;> omega⟩

theorem arc_mem (t : Fin (1+3*r)) : arc r t ∈ (T r).arcs := by
  rw [mem_chart]
  change Shape r (leftAt r t.val) (rightAt r t.val)
  by_cases h : t.val = 3*r
  · left; simp [leftAt,rightAt,h]
  · right
    refine ⟨t.val/3,by omega,?_⟩
    unfold leftAt rightAt; split_ifs <;> omega

theorem onto_arc (a : Arc (4+8*r)) (member : a ∈ (T r).arcs) :
    ∃ t, arc r t = a := by
  rcases (mem_chart a).mp member with h|⟨j,hj,h|h|h⟩
  · refine ⟨⟨3*r,by omega⟩,Arc.ext (Fin.ext ?_) (Fin.ext ?_)⟩ <;>
      simp [arc,leftAt,rightAt] <;> omega
  · let t : Fin (1+3*r) := ⟨3*j,by omega⟩
    refine ⟨t,Arc.ext (Fin.ext ?_) (Fin.ext ?_)⟩ <;>
      dsimp [t,arc,leftAt,rightAt] <;> split_ifs <;> omega
  · let t : Fin (1+3*r) := ⟨3*j+1,by omega⟩
    refine ⟨t,Arc.ext (Fin.ext ?_) (Fin.ext ?_)⟩ <;>
      dsimp [t,arc,leftAt,rightAt] <;> split_ifs <;> omega
  · let t : Fin (1+3*r) := ⟨3*j+2,by omega⟩
    refine ⟨t,Arc.ext (Fin.ext ?_) (Fin.ext ?_)⟩ <;>
      dsimp [t,arc,leftAt,rightAt] <;> split_ifs <;> omega

theorem count (r : Nat) : pairCount (T r) = 1+3*r := by
  classical
  have inj : Function.Injective (arc r) := by
    intro i j eq
    have same := congrArg (fun a : Arc (4+8*r) => a.left.val) eq
    change leftAt r i.val = leftAt r j.val at same
    unfold leftAt at same
    apply Fin.ext
    split_ifs at same <;> omega
  have allArcs : (T r).arcs = Finset.univ.image (arc r) := by
    apply Finset.ext
    intro a
    simp only [Finset.mem_image,Finset.mem_univ,true_and]
    exact ⟨onto_arc a,fun ⟨t,eq⟩ => eq ▸ arc_mem t⟩
  rw [pairCount,allArcs,Finset.card_image_of_injective _ inj]
  simp

#print axioms count
end SuffixChart
