import IsolatedPairs.SuffixChart
open RNA RepeatWall
namespace PrefixChart

def embedding (r : Nat) : Fin (14+8*r) ↪o Fin (width r) := (omitCenter r).emb
noncomputable def T (r : Nat) : SecondaryStructure (14+8*r) := (target r).pullbackOrderEmbedding (embedding r)

def Shape (r x y : Nat) : Prop :=
  (x = 0 ∧ y = 2) ∨ (x = 3 ∧ y = 10+8*r) ∨
  (x = 5 ∧ y = 9+8*r) ∨ (x = 6 ∧ y = 8) ∨
  (x = 11+8*r ∧ y = 13+8*r) ∨ ∃ j < r,
    (x = 9+5*j ∧ y+3*j = 8+8*r) ∨
    (x = 10+5*j ∧ y+3*j = 6+8*r) ∨ (x = 11+5*j ∧ y = 13+5*j)

theorem mem_chart (a : Arc (14+8*r)) : a ∈ (T r).arcs ↔ Shape r a.left a.right := by
  rw [T,SecondaryStructure.mem_pullbackOrderEmbedding_iff, mem_target]
  change location r (if a.left.val < 9+5*r then a.left.val else a.left.val+4)
    (if a.right.val < 9+5*r then a.right.val else a.right.val+4) ↔ _
  constructor
  · intro h
    rcases h with h|h|h|h|h|h|⟨j,hj,h⟩
    all_goals (try split_ifs at h)
    all_goals first | (exfalso; omega) | (unfold Shape; omega) |
      (right; right; right; right; right; exact ⟨j,hj,by omega⟩) | exact False.elim h.1
  · rintro (h|h|h|h|h|⟨j,hj,h⟩)
    all_goals split_ifs
    all_goals first | (exfalso; omega) | (unfold location; omega) |
      (right; right; right; right; right; right; exact ⟨j,hj,by omega⟩)

def leftAt (r t : Nat) := if t=0 then 0 else if t=1 then 3 else if t=2 then 5 else
  if t=3 then 6 else if t=4 then 11+8*r else 9+5*((t-5)/3)+(t-5)%3
def rightAt (r t : Nat) := if t=0 then 2 else if t=1 then 10+8*r else if t=2 then 9+8*r else
  if t=3 then 8 else if t=4 then 13+8*r else
  if (t-5)%3=0 then 8+8*r-3*((t-5)/3) else
  if (t-5)%3=1 then 6+8*r-3*((t-5)/3) else 13+5*((t-5)/3)

def arc (r : Nat) (t : Fin (5+3*r)) : Arc (14+8*r) :=
  ⟨⟨leftAt r t,by unfold leftAt; split_ifs <;> omega⟩,
   ⟨rightAt r t,by unfold rightAt; split_ifs <;> omega⟩,
   by change leftAt r t.val < rightAt r t.val
      unfold leftAt rightAt; split_ifs <;> omega⟩

theorem arc_mem (t : Fin (5+3*r)) : arc r t ∈ (T r).arcs := by
  rw [mem_chart]
  change Shape r (leftAt r t.val) (rightAt r t.val)
  by_cases h : t.val < 5
  · interval_cases hval : t.val <;> unfold Shape leftAt rightAt <;> simp [hval]
  · right; right; right; right; right
    refine ⟨(t.val-5)/3,by omega,?_⟩
    unfold leftAt rightAt; split_ifs <;> omega

theorem onto_arc (a : Arc (14+8*r)) (member : a ∈ (T r).arcs) :
    ∃ t, arc r t = a := by
  rcases (mem_chart a).mp member with h|h|h|h|h|⟨j,hj,h|h|h⟩
  · let t : Fin (5+3*r) := ⟨0,by omega⟩
    refine ⟨t,Arc.ext (Fin.ext ?_) (Fin.ext ?_)⟩ <;>
      dsimp [t,arc,leftAt,rightAt] <;> (try split_ifs) <;> omega
  · let t : Fin (5+3*r) := ⟨1,by omega⟩
    refine ⟨t,Arc.ext (Fin.ext ?_) (Fin.ext ?_)⟩ <;>
      dsimp [t,arc,leftAt,rightAt] <;> (try split_ifs) <;> omega
  · let t : Fin (5+3*r) := ⟨2,by omega⟩
    refine ⟨t,Arc.ext (Fin.ext ?_) (Fin.ext ?_)⟩ <;>
      dsimp [t,arc,leftAt,rightAt] <;> (try split_ifs) <;> omega
  · let t : Fin (5+3*r) := ⟨3,by omega⟩
    refine ⟨t,Arc.ext (Fin.ext ?_) (Fin.ext ?_)⟩ <;>
      dsimp [t,arc,leftAt,rightAt] <;> (try split_ifs) <;> omega
  · let t : Fin (5+3*r) := ⟨4,by omega⟩
    refine ⟨t,Arc.ext (Fin.ext ?_) (Fin.ext ?_)⟩ <;>
      dsimp [t,arc,leftAt,rightAt] <;> (try split_ifs) <;> omega
  · let t : Fin (5+3*r) := ⟨5+3*j,by omega⟩
    refine ⟨t,Arc.ext (Fin.ext ?_) (Fin.ext ?_)⟩ <;>
      dsimp [t,arc,leftAt,rightAt] <;> (try split_ifs) <;> omega
  · let t : Fin (5+3*r) := ⟨5+3*j+1,by omega⟩
    refine ⟨t,Arc.ext (Fin.ext ?_) (Fin.ext ?_)⟩ <;>
      dsimp [t,arc,leftAt,rightAt] <;> (try split_ifs) <;> omega
  · let t : Fin (5+3*r) := ⟨5+3*j+2,by omega⟩
    refine ⟨t,Arc.ext (Fin.ext ?_) (Fin.ext ?_)⟩ <;>
      dsimp [t,arc,leftAt,rightAt] <;> (try split_ifs) <;> omega
theorem count (r : Nat) : pairCount (T r) = 5+3*r := by
  classical
  have inj : Function.Injective (arc r) := by
    intro i j eq
    have same := congrArg (fun a : Arc (14+8*r) => a.left.val) eq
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
end PrefixChart

