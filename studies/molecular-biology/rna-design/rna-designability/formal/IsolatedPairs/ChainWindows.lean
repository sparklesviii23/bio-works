import IsolatedPairs.ChainArcs
open RNA IsolatedGap ChainFamily ChainArcs
namespace ChainWindows

variable {m n r : Nat}

/-- A site selection consisting of two consecutive blocks, with one
possibly empty interval omitted between them. -/
def twoBlocks (lo cut gap : Nat) (bound : lo+m+gap ≤ n) : Fin m ↪o Fin n :=
  OrderEmbedding.ofStrictMono
    (fun s => ⟨lo+s.val+(if s.val < cut then 0 else gap), by
      have := s.isLt
      split <;> omega⟩)
    (by intro i j h
        change i.val < j.val at h
        change lo+i.val+(if i.val < cut then 0 else gap) <
          lo+j.val+(if j.val < cut then 0 else gap)
        split <;> split <;> omega)

@[simp] theorem twoBlocks_val (lo cut gap : Nat) (bound : lo+m+gap ≤ n) (s : Fin m) :
    (twoBlocks lo cut gap bound s).val = lo+s.val+(if s.val < cut then 0 else gap) := rfl

def Clear (e : Fin m ↪o Fin n) (a : Arc n) : Prop :=
  (∀ s, a.left < e s ∧ e s < a.right) ∨ (∀ s, e s < a.left ∨ a.right < e s)

theorem clear_blocks (lo cut gap : Nat) (bound : lo+m+gap ≤ n) (a : Arc n)
    (h : (a.left.val < lo ∧ lo+m+gap ≤ a.right.val) ∨ a.right.val < lo ∨
       lo+m+gap ≤ a.left.val ∨ (lo+cut ≤ a.left.val ∧ a.right.val < lo+cut+gap)) :
    Clear (twoBlocks lo cut gap bound) a := by
  rcases h with inside | before | after | hole
  · left
    intro s
    have := s.isLt
    change a.left.val < _ ∧ _ < a.right.val
    simp only [twoBlocks_val]
    split <;> omega
  · exact .inr (fun s => .inr (by
      change a.right.val < _
      simp only [twoBlocks_val]
      split <;> omega))
  · exact .inr (fun s => .inl (by
      have := s.isLt
      change _ < a.left.val
      simp only [twoBlocks_val]
      split <;> omega))
  · right
    intro s
    change _ < a.left.val ∨ a.right.val < _
    simp only [twoBlocks_val]
    split <;> omega

/-- Coordinate certificates give a genuine gap restriction by placing all
omitted arcs in the frame and verifying its separation condition. -/
theorem assemble {I : Type} [Fintype I] (T : SecondaryStructure n) (S : SecondaryStructure m)
    (e : Fin m ↪o Fin n) (enum : I → Arc m) (chosen : I → Arc n)
    (all : S.arcs = Finset.univ.image enum)
    (mapped : ∀ i, (enum i).mapOrderEmbedding e = chosen i)
    (present : ∀ i, chosen i ∈ T.arcs)
    (either : ∀ a ∈ T.arcs, (∃ i, chosen i = a) ∨ Clear e a) :
    ∃ (F : SecondaryStructure n) (g : GapCondition e F), T = glue e F g S := by
  let chosenArcs := Finset.univ.image chosen
  let F : SecondaryStructure n :=
    ⟨T.arcs \ chosenArcs,
      by intro a ha b hb
         exact T.isPartialMatching (Finset.mem_sdiff.mp ha).1 (Finset.mem_sdiff.mp hb).1,
      by intro a ha b hb
         exact T.isNoncrossing (Finset.mem_sdiff.mp ha).1 (Finset.mem_sdiff.mp hb).1⟩
  have g : GapCondition e F := by
    intro a ha
    obtain ⟨inT,out⟩ := Finset.mem_sdiff.mp ha
    rcases either a inT with ⟨i,rfl⟩ | clear
    · exact (out (Finset.mem_image.mpr ⟨i,Finset.mem_univ _,rfl⟩)).elim
    · exact clear
  refine ⟨F,g,?_⟩
  apply SecondaryStructure.ext
  ext a
  change a ∈ T.arcs ↔ a ∈ (S.mapOrderEmbedding e).arcs ∪ (T.arcs \ chosenArcs)
  have same : a ∈ (S.mapOrderEmbedding e).arcs ↔ a ∈ chosenArcs := by
    rw [SecondaryStructure.mem_mapOrderEmbedding_iff, all]
    constructor
    · rintro ⟨b,hb,rfl⟩
      obtain ⟨i,_,rfl⟩ := Finset.mem_image.mp hb
      exact Finset.mem_image.mpr ⟨i,Finset.mem_univ _,(mapped i).symm⟩
    · intro ha
      obtain ⟨i,_,rfl⟩ := Finset.mem_image.mp ha
      exact ⟨enum i,Finset.mem_image.mpr ⟨i,Finset.mem_univ _,rfl⟩,mapped i⟩
  rw [Finset.mem_union, same, Finset.mem_sdiff]
  constructor
  · intro ha
    by_cases h : a ∈ chosenArcs
    · exact .inl h
    · exact .inr ⟨ha,h⟩
  · rintro (ha | ⟨ha,_⟩)
    · obtain ⟨i,_,rfl⟩ := Finset.mem_image.mp ha
      exact present i
    · exact ha

def head (r i : Nat) : Fin (ChainCoordinates.length r) :=
  ⟨9+5*min i r, by unfold ChainCoordinates.length; have := Nat.min_le_right i r; omega⟩

theorem eq_coordinates {e : Fin m ↪o Fin n} {a : Arc m} {b : Arc n}
    (l : (e a.left).val = b.left.val) (u : (e a.right).val = b.right.val) :
    a.mapOrderEmbedding e = b := Arc.ext (Fin.ext l) (Fin.ext u)

/-- The selected indices specify a chart of the literal full chain. -/
theorem assemble_full {I : Type} [Fintype I] (S : SecondaryStructure m)
    (e : Fin m ↪o Fin (ChainCoordinates.length r)) (enum : I → Arc m) (slot : I → Slot r)
    (all : S.arcs = Finset.univ.image enum)
    (mapped : ∀ i, (enum i).mapOrderEmbedding e = arc r (slot i))
    (either : ∀ q, (∃ i, slot i = q) ∨ Clear e (arc r q)) :
    ∃ (F : SecondaryStructure (ChainCoordinates.length r)) (g : GapCondition e F),
      full r = glue e F g S := by
  apply assemble (full r) S e enum (fun s => arc r (slot s)) all mapped (fun _ => arc_mem _ _)
  intro a ha
  obtain ⟨q,rfl⟩ := arc_cases ha
  rcases either q with ⟨i,rfl⟩ | outside
  · exact .inl ⟨i,rfl⟩
  · exact .inr outside

namespace Start

abbrev Slots := Fin 4 ⊕ ((Fin 2 × Fin 3) ⊕ Unit)

def embed (r : Nat) (h : 2 ≤ r) : Fin 30 ↪o Fin (ChainCoordinates.length r) :=
  twoBlocks 0 19 (8*r-12) (by unfold ChainCoordinates.length; omega)

def localArc : Slots → Arc 30
  | .inl k => match k.val with
    | 0 => ⟨0,2,by decide⟩
    | 1 => ⟨3,26,by decide⟩
    | 2 => ⟨5,25,by decide⟩
    | _ => ⟨6,8,by decide⟩
  | .inr (.inl (i,d)) =>
    have hi := i.isLt
    have hd := d.isLt
    ⟨⟨9+5*i.val+d.val,by omega⟩,
      ⟨if d.val = 2 then 13+5*i.val else 24-3*i.val-2*d.val,by split <;> omega⟩,
      by change 9+5*i.val+d.val < (if d.val = 2 then 13+5*i.val else 24-3*i.val-2*d.val)
         split <;> omega⟩
  | .inr (.inr _) => ⟨27,29,by decide⟩

def slot (r : Nat) (h : 2 ≤ r) : Slots → Slot r
  | .inl k => .inl k
  | .inr (.inl (i,d)) => .inr (.inl (⟨i.val,by have := i.isLt; omega⟩,d))
  | .inr (.inr _) => .inr (.inr true)

theorem arcs : ChainPrefix.target.arcs = Finset.univ.image localArc := by decide

theorem mapped (r : Nat) (h : 2 ≤ r) (s : Slots) :
    (localArc s).mapOrderEmbedding (embed r h) = arc r (slot r h s) := by
  apply eq_coordinates
  all_goals
    rcases s with k | ⟨i,d⟩ | b
    · fin_cases k <;> simp [localArc,embed,arc,slot,left,right] <;> omega
    · have hi := i.isLt
      have hd := d.isLt
      simp only [localArc,embed,twoBlocks_val,arc,slot,left,right] at *
      split_ifs <;> omega
    · simp [localArc,embed,arc,slot,left,right]
      omega

theorem omitted (r : Nat) (h : 2 ≤ r) (q : Slot r) :
    (∃ s, slot r h s = q) ∨ Clear (embed r h) (arc r q) := by
  rcases q with k | ⟨i,d⟩ | b
  · exact .inl ⟨.inl k,rfl⟩
  · by_cases hi : i.val < 2
    · exact .inl ⟨.inr (.inl (⟨i.val,hi⟩,d)),rfl⟩
    · right
      apply clear_blocks
      refine .inr (.inr (.inr ?_))
      have il := i.isLt
      have dl := d.isLt
      simp only [arc,left,right]
      split_ifs <;> omega
  · cases b
    · right
      apply clear_blocks
      refine .inr (.inr (.inr ?_))
      change 19 ≤ 9+5*r ∧ 12+5*r < 19+(8*r-12)
      omega
    · exact .inl ⟨.inr (.inr ()),rfl⟩

theorem window (r : Nat) (h : 2 ≤ r) :
    ChainPeriod.Window (full r) ChainPrefix.target 9 14 (head r 0) (head r 1) := by
  let e := embed r h
  obtain ⟨F,g,eq⟩ := assemble_full ChainPrefix.target e localArc (slot r h)
    arcs (mapped r h) (omitted r h)
  refine ⟨e,F,g,eq,?_,?_⟩
  · apply Fin.ext
    simp [e,embed,head]
  · apply Fin.ext
    simp [e,embed,head,Nat.min_eq_left (show 1 ≤ r by omega)]

end Start

namespace Middle

abbrev Slots := Fin 3 × Fin 3

def embed (r i : Nat) (h : i < r-2) : Fin 24 ↪o Fin (ChainCoordinates.length r) :=
  twoBlocks (9+5*i) 15 (8*(r-i)-20) (by unfold ChainCoordinates.length; omega)

def localArc (s : Slots) : Arc 24 :=
  let (i,d) := s
  have hi := i.isLt
  have hd := d.isLt
  ⟨⟨5*i.val+d.val,by omega⟩,
   ⟨if d.val = 2 then 5*i.val+4 else 23-3*i.val-2*d.val,by split <;> omega⟩,
   by change 5*i.val+d.val < (if d.val = 2 then 5*i.val+4 else 23-3*i.val-2*d.val)
      split <;> omega⟩

def slot (r i : Nat) (h : i < r-2) (s : Slots) : Slot r :=
  .inr (.inl (⟨i+s.1.val,by have := s.1.isLt; omega⟩,s.2))

theorem arcs : ChainMiddle.target.arcs = Finset.univ.image localArc := by decide

theorem mapped (r i : Nat) (h : i < r-2) (s : Slots) :
    (localArc s).mapOrderEmbedding (embed r i h) = arc r (slot r i h s) := by
  obtain ⟨j,d⟩ := s
  have hj := j.isLt
  have hd := d.isLt
  apply eq_coordinates
  all_goals
    simp only [localArc,embed,twoBlocks_val,arc,slot,left,right]
    split_ifs <;> omega

theorem omitted (r i : Nat) (h : i < r-2) (q : Slot r) :
    (∃ s, slot r i h s = q) ∨ Clear (embed r i h) (arc r q) := by
  rcases q with k | ⟨j,d⟩ | b
  · right
    apply clear_blocks
    fin_cases k <;> simp [arc,left,right] <;> omega
  · have hj := j.isLt
    have hd := d.isLt
    by_cases earlier : j.val < i
    · right
      apply clear_blocks
      simp only [arc,left,right]
      split_ifs <;> omega
    · by_cases inside : j.val < i+3
      · have delta : j.val-i < 3 := by omega
        have eq : i+(j.val-i) = j.val := by omega
        refine .inl ⟨(⟨j.val-i,delta⟩,d),?_⟩
        have same : (⟨i+(j.val-i),by omega⟩ : Fin r) = j := Fin.ext eq
        simp [slot,same]
      · right
        apply clear_blocks
        simp only [arc,left,right]
        split_ifs <;> omega
  · right
    apply clear_blocks
    cases b <;> simp [arc,left,right] <;> omega

theorem window (r i : Nat) (h : i < r-2) :
    ChainPeriod.Window (full r) ChainMiddle.target 0 10 (head r i) (head r (i+2)) := by
  let e := embed r i h
  obtain ⟨F,g,eq⟩ := assemble_full ChainMiddle.target e localArc (slot r i h)
    arcs (mapped r i h) (omitted r i h)
  refine ⟨e,F,g,eq,?_,?_⟩
  · apply Fin.ext
    simp [e,embed,head,Nat.min_eq_left (show i ≤ r by omega)]
  · apply Fin.ext
    simp [e,embed,head,Nat.min_eq_left (show i+2 ≤ r by omega)]
    omega

end Middle

namespace Stop

abbrev Slots := (Fin 2 × Fin 3) ⊕ Unit

def embed (r : Nat) (h : 2 ≤ r) : Fin 20 ↪o Fin (ChainCoordinates.length r) :=
  twoBlocks (9+5*(r-2)) 20 0 (by unfold ChainCoordinates.length; omega)

def localArc : Slots → Arc 20
  | .inl (i,d) =>
    have hi := i.isLt
    have hd := d.isLt
    ⟨⟨5*i.val+d.val,by omega⟩,
      ⟨if d.val = 2 then 5*i.val+4 else 19-3*i.val-2*d.val,by split <;> omega⟩,
      by change 5*i.val+d.val < (if d.val = 2 then 5*i.val+4 else 19-3*i.val-2*d.val)
         split <;> omega⟩
  | .inr _ => ⟨10,13,by decide⟩

def slot (r : Nat) (h : 2 ≤ r) : Slots → Slot r
  | .inl (i,d) => .inr (.inl (⟨r-2+i.val,by have := i.isLt; omega⟩,d))
  | .inr _ => .inr (.inr false)

theorem arcs : ChainSuffix.target.arcs = Finset.univ.image localArc := by decide

theorem mapped (r : Nat) (h : 2 ≤ r) (s : Slots) :
    (localArc s).mapOrderEmbedding (embed r h) = arc r (slot r h s) := by
  apply eq_coordinates
  all_goals
    rcases s with ⟨i,d⟩ | b
    · have hi := i.isLt
      have hd := d.isLt
      simp only [localArc,embed,twoBlocks_val,arc,slot,left,right]
      split_ifs <;> omega
    · simp [localArc,embed,arc,slot,left,right] <;> omega

theorem omitted (r : Nat) (h : 2 ≤ r) (q : Slot r) :
    (∃ s, slot r h s = q) ∨ Clear (embed r h) (arc r q) := by
  rcases q with k | ⟨i,d⟩ | b
  · right
    apply clear_blocks
    fin_cases k <;> simp [arc,left,right] <;> omega
  · have hi := i.isLt
    have hd := d.isLt
    by_cases earlier : i.val < r-2
    · right
      apply clear_blocks
      simp only [arc,left,right]
      split_ifs <;> omega
    · have delta : i.val-(r-2) < 2 := by omega
      have same : (⟨r-2+(i.val-(r-2)),by omega⟩ : Fin r) = i := by
        apply Fin.ext
        change r-2+(i.val-(r-2)) = i.val
        omega
      refine .inl ⟨.inl (⟨i.val-(r-2),delta⟩,d),?_⟩
      simp [slot,same]
  · cases b
    · exact .inl ⟨.inr (),rfl⟩
    · right
      apply clear_blocks
      change _ ∨ _ ∨ (9+5*(r-2)+20+0 ≤ 15+8*r) ∨ _
      exact .inr (.inr (.inl (by omega)))

theorem window (r : Nat) (h : 2 ≤ r) :
    ChainPeriod.Window (full r) ChainSuffix.target 0 5 (head r (r-2)) (head r (r-2+1)) := by
  let e := embed r h
  obtain ⟨F,g,eq⟩ := assemble_full ChainSuffix.target e localArc (slot r h)
    arcs (mapped r h) (omitted r h)
  refine ⟨e,F,g,eq,?_,?_⟩
  · apply Fin.ext
    simp [e,embed,head,Nat.min_eq_left (show r-2 ≤ r by omega)]
  · apply Fin.ext
    simp [e,embed,head,Nat.min_eq_left (show r-2+1 ≤ r by omega)]
    omega

end Stop

theorem full_negative (r : Nat) (h : 2 ≤ r) : ¬ Designable (full r) :=
  ChainPeriod.conflict (full r) (head r) (r-2) (Start.window r h) (Middle.window r) (Stop.window r h)

theorem full_short {r b : Nat} (h : 2 ≤ r) (wide : b < 2*r) {m : Nat} (small : m ≤ b)
    {S : SecondaryStructure m} (inside : ChainAntichain.RecutOccurs S (full r)) :
    ChainAntichain.RecutOccurs S ((full r).pullbackOrderEmbedding (ChainCoordinates.prefixChart r).emb) ∨
    ChainAntichain.RecutOccurs S ((full r).pullbackOrderEmbedding (ChainCoordinates.suffixChart r).emb) :=
  (ChainCoordinates.host (full r) (head r) (Start.window r h) (Middle.window r)
    (Stop.window r h) (full_wall_mem r) wide).2 small inside

#print axioms Start.window
#print axioms Middle.window
#print axioms Stop.window
#print axioms full_negative
#print axioms full_short
end ChainWindows
