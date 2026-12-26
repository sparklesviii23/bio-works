import IsolatedPairs.ChainWindows
open RNA IsolatedGap ChainFamily ChainArcs ChainWindows
namespace ChainCharts

variable {m n r : Nat}

def arcOfPair {T : SecondaryStructure n} {l u : Nat} (h : HasPair T l u) : Arc n :=
  ⟨⟨l,by obtain ⟨a,_,eq,_⟩ := h; rw [← eq]; exact a.left.isLt⟩,
   ⟨u,by obtain ⟨a,_,_,eq⟩ := h; rw [← eq]; exact a.right.isLt⟩,
   by obtain ⟨a,_,hl,hr⟩ := h
      change l < u
      rw [← hl,← hr]
      exact a.ordered⟩

theorem arcOfPair_mem {T : SecondaryStructure n} {l u : Nat} (h : HasPair T l u) :
    arcOfPair h ∈ T.arcs := by
  obtain ⟨a,ha,hl,hr⟩ := h
  have eq : a = arcOfPair (⟨a,ha,hl,hr⟩ : HasPair T l u) := Arc.ext (Fin.ext hl) (Fin.ext hr)
  exact eq ▸ ha

private theorem pullback_glue (e : Fin m ↪o Fin n) (F : SecondaryStructure n)
    (g : GapCondition e F) (S : SecondaryStructure m) :
    (glue e F g S).pullbackOrderEmbedding e = S := by
  apply SecondaryStructure.ext
  ext a
  rw [SecondaryStructure.mem_pullbackOrderEmbedding_iff]
  change a.mapOrderEmbedding e ∈ (S.mapOrderEmbedding e).arcs ∪ F.arcs ↔ a ∈ S.arcs
  simp only [Finset.mem_union, no_fixed e F g a, or_false, SecondaryStructure.mapOrderEmbedding_mem_iff]

theorem arcs_of_slots {I : Type} [Fintype I] (S : SecondaryStructure m)
    (e : Fin m ↪o Fin (ChainCoordinates.length r)) (enum : I → Arc m) (slot : I → Slot r)
    (count : Fintype.card I = pairCount S) (enum_mem : ∀ i, enum i ∈ S.arcs)
    (injective : Function.Injective slot)
    (mapped : ∀ i, (enum i).mapOrderEmbedding e = arc r (slot i)) :
    S.arcs = Finset.univ.image enum := by
  have inj : Function.Injective enum := by
    intro i j eq
    apply injective
    apply arc_injective r
    rw [← mapped i,← mapped j,eq]
  symm
  apply Finset.eq_of_subset_of_card_le
  · intro a ha
    obtain ⟨i,_,rfl⟩ := Finset.mem_image.mp ha
    exact enum_mem i
  · rw [Finset.card_image_of_injective _ inj,Finset.card_univ,count]
    rfl

theorem chart_of_slots {I : Type} [Fintype I] (S : SecondaryStructure m)
    (e : Fin m ↪o Fin (ChainCoordinates.length r)) (enum : I → Arc m) (slot : I → Slot r)
    (count : Fintype.card I = pairCount S) (enum_mem : ∀ i, enum i ∈ S.arcs)
    (injective : Function.Injective slot)
    (mapped : ∀ i, (enum i).mapOrderEmbedding e = arc r (slot i))
    (either : ∀ q, (∃ i, slot i = q) ∨ Clear e (arc r q)) :
    (full r).pullbackOrderEmbedding e = S := by
  have all := arcs_of_slots S e enum slot count enum_mem injective mapped
  obtain ⟨F,g,eq⟩ := assemble_full S e enum slot all mapped either
  rw [eq, pullback_glue]

namespace Prefix

abbrev Slots (r : Nat) := Fin 4 ⊕ ((Fin r × Fin 3) ⊕ Unit)

def slot (r : Nat) : Slots r → Slot r
  | .inl k => .inl k
  | .inr (.inl s) => .inr (.inl s)
  | .inr (.inr _) => .inr (.inr true)

def localLeft (r : Nat) (s : Slots r) := left r (slot r s) -
    (if s = .inr (.inr ()) then 4 else 0)

def localRight (r : Nat) : Slots r → Nat
  | .inl k => match k.val with | 0 => 2 | 1 => 10+8*r | 2 => 9+8*r | _ => 8
  | .inr (.inl (i,d)) => if d.val = 2 then 13+5*i.val else 8+8*r-3*i.val-2*d.val
  | .inr (.inr _) => 13+8*r

theorem pair (r : Nat) (s : Slots r) :
    HasPair (prefixTarget r) (localLeft r s) (localRight r s) := by
  unfold prefixTarget
  apply resize_pair
  rcases s with k | ⟨i,d⟩ | b
  · fin_cases k
    · exact surround_left _
    · convert surround_middle (leftShell_outer (shells (SecondaryStructure.empty 0) r)) using 1 <;>
        simp [localLeft,localRight,slot,left] <;> omega
    · convert surround_middle (leftShell_inner (shells (SecondaryStructure.empty 0) r)) using 1 <;>
        simp [localLeft,localRight,slot,left] <;> omega
    · exact surround_middle (leftShell_leaf (shells (SecondaryStructure.empty 0) r))
  · have hi := i.isLt
    by_cases hd : d.val = 2
    · convert surround_lift (shell_leaf (SecondaryStructure.empty 0) r i.val hi) using 1 <;>
        simp [localLeft,localRight,slot,left,hd] <;> omega
    · have hsmall : d.val ≤ 1 := by have := d.isLt; omega
      convert surround_lift (shell_wall (SecondaryStructure.empty 0) r i.val d.val hi hsmall) using 1 <;>
        simp [localLeft,localRight,slot,left,hd] <;> omega
  · cases b
    convert surround_right (shells (SecondaryStructure.empty 0) r) using 1 <;>
      simp [localLeft,localRight,slot,left] <;> omega

def localArc (r : Nat) (s : Slots r) : Arc (14+8*r) := arcOfPair (pair r s)

@[simp] theorem embed_val (r : Nat) (s : Fin (14+8*r)) :
    ((ChainCoordinates.prefixChart r).emb s).val =
      (if s.val < ChainCoordinates.tip r then s.val else s.val+4) := rfl

theorem mapped (r : Nat) (s : Slots r) :
    (localArc r s).mapOrderEmbedding (ChainCoordinates.prefixChart r).emb = arc r (slot r s) := by
  apply eq_coordinates
  all_goals
    rcases s with k | ⟨i,d⟩ | b
    · fin_cases k <;>
        simp [localArc,localLeft,localRight,arcOfPair,slot,arc,left,right,ChainCoordinates.tip] <;>
        (try split_ifs) <;> (try simp only [*, ite_true, ite_false]) <;> omega
    · have hi := i.isLt
      have hd := d.isLt
      simp [localArc,localLeft,localRight,arcOfPair,slot,arc,left,right,ChainCoordinates.tip]
      (try split_ifs) <;> (try simp only [*, ite_true, ite_false]) <;> omega
    · cases b
      simp [localArc,localLeft,localRight,arcOfPair,slot,arc,left,right,ChainCoordinates.tip]
      (try split_ifs) <;> (try simp only [*, ite_true, ite_false]) <;> omega

theorem outside (r : Nat) (q : Slot r) :
    (∃ s, slot r s = q) ∨ Clear (ChainCoordinates.prefixChart r).emb (arc r q) := by
  rcases q with k | ⟨i,d⟩ | b
  · exact .inl ⟨.inl k,rfl⟩
  · exact .inl ⟨.inr (.inl (i,d)),rfl⟩
  · cases b
    · right
      right
      intro s
      change ((ChainCoordinates.prefixChart r).emb s).val < 9+5*r ∨
         12+5*r < ((ChainCoordinates.prefixChart r).emb s).val
      change (if s.val < 9+5*r then s.val else s.val+4) < 9+5*r ∨
        12+5*r < (if s.val < 9+5*r then s.val else s.val+4)
      split_ifs <;> omega
    · exact .inl ⟨.inr (.inr ()),rfl⟩

theorem slot_injective (r : Nat) : Function.Injective (slot r) := by
  intro a b eq
  rcases a with a | a | ⟨⟩ <;> rcases b with b | b | ⟨⟩ <;> simp_all [slot]

theorem arc_count (r : Nat) : Fintype.card (Slots r) = pairCount (prefixTarget r) := by
  simp [Slots,count_prefix]
  omega

theorem arcs_eq (r : Nat) : (prefixTarget r).arcs = Finset.univ.image (localArc r) :=
  arcs_of_slots _ (ChainCoordinates.prefixChart r).emb (localArc r) (slot r)
    (arc_count r) (fun s => arcOfPair_mem (pair r s)) (slot_injective r) (mapped r)

theorem identity (r : Nat) :
    (full r).pullbackOrderEmbedding (ChainCoordinates.prefixChart r).emb = prefixTarget r := by
  apply chart_of_slots (prefixTarget r) (ChainCoordinates.prefixChart r).emb
    (localArc r) (slot r) (arc_count r) (fun s => arcOfPair_mem (pair r s))
    (slot_injective r) (mapped r) (outside r)

end Prefix

namespace Suffix

abbrev Slots (r : Nat) := (Fin r × Fin 3) ⊕ Unit

def slot (r : Nat) : Slots r → Slot r
  | .inl s => .inr (.inl s)
  | .inr _ => .inr (.inr false)

def localLeft (r : Nat) (s : Slots r) := left r (slot r s) - 9
def localRight (r : Nat) (s : Slots r) := right r (slot r s) - 9

theorem pair (r : Nat) (s : Slots r) :
    HasPair (suffix r) (localLeft r s) (localRight r s) := by
  unfold suffix
  rcases s with ⟨i,d⟩ | b
  · have hi := i.isLt
    by_cases hd : d.val = 2
    · convert shell_leaf heavy r i.val hi using 1 <;>
        simp [localLeft,localRight,slot,left,right,hd] <;> omega
    · have hsmall : d.val ≤ 1 := by have := d.isLt; omega
      convert shell_wall heavy r i.val d.val hi hsmall using 1 <;>
        simp [localLeft,localRight,slot,left,right,hd] <;> omega
  · convert shells_lift (outer_pair (SecondaryStructure.empty 2)) r using 1 <;>
      simp [localLeft,localRight,slot,left,right,heavy] <;> omega

def localArc (r : Nat) (s : Slots r) : Arc (4+8*r) := arcOfPair (pair r s)

@[simp] theorem embed_val (r : Nat) (s : Fin (4+8*r)) :
    ((ChainCoordinates.suffixChart r).emb s).val = s.val+9 := rfl

theorem mapped (r : Nat) (s : Slots r) :
    (localArc r s).mapOrderEmbedding (ChainCoordinates.suffixChart r).emb = arc r (slot r s) := by
  apply eq_coordinates
  all_goals
    simp only [localArc,arcOfPair,embed_val,arc,localLeft,localRight]
    rcases s with ⟨i,d⟩ | b
    · have hi := i.isLt
      have hd := d.isLt
      simp only [left,right,slot]
      (try split_ifs) <;> simp_all <;> omega
    · simp [left,right,slot] <;> omega

theorem outside (r : Nat) (q : Slot r) :
    (∃ s, slot r s = q) ∨ Clear (ChainCoordinates.suffixChart r).emb (arc r q) := by
  rcases q with k | ⟨i,d⟩ | b
  · fin_cases k
    · right; right
      intro s
      exact .inr (by change 2 < s.val+9; omega)
    · right; left
      intro s
      have bound : s.val < 4+8*r := s.isLt
      change 3 < s.val+9 ∧ s.val+9 < 14+8*r
      omega
    · right; left
      intro s
      have bound : s.val < 4+8*r := s.isLt
      change 5 < s.val+9 ∧ s.val+9 < 13+8*r
      omega
    · right; right
      intro s
      exact .inr (by change 8 < s.val+9; omega)
  · exact .inl ⟨.inl (i,d),rfl⟩
  · cases b
    · exact .inl ⟨.inr (),rfl⟩
    · right; right
      intro s
      have bound : s.val < 4+8*r := s.isLt
      exact .inl (by change s.val+9 < 15+8*r; omega)

theorem slot_injective (r : Nat) : Function.Injective (slot r) := by
  intro a b eq
  rcases a with a | ⟨⟩ <;> rcases b with b | ⟨⟩ <;> simp_all [slot]

theorem arc_count (r : Nat) : Fintype.card (Slots r) = pairCount (suffix r) := by
  simp [Slots,count_suffix]
  omega

theorem arcs_eq (r : Nat) : (suffix r).arcs = Finset.univ.image (localArc r) :=
  arcs_of_slots _ (ChainCoordinates.suffixChart r).emb (localArc r) (slot r)
    (arc_count r) (fun s => arcOfPair_mem (pair r s)) (slot_injective r) (mapped r)

theorem identity (r : Nat) :
    (full r).pullbackOrderEmbedding (ChainCoordinates.suffixChart r).emb = suffix r := by
  apply chart_of_slots (suffix r) (ChainCoordinates.suffixChart r).emb
    (localArc r) (slot r) (arc_count r) (fun s => arcOfPair_mem (pair r s))
    (slot_injective r) (mapped r) (outside r)

end Suffix

open GapBasis ChainAntichain in
theorem ordinary_recut {S : SecondaryStructure m} {T : SecondaryStructure n}
    (h : Occurs S T) : RecutOccurs S T := by
  let p : Equiv.Perm (Fin m) := Equiv.refl _
  have geo : ChordTransport.Geometric p := ChordTransport.geometric_shift m 0
  have undo (a : Arc m) : ChordTransport.image p a = a := by
    apply ChordTransport.eq_of_flags
    intro i
    exact ChordTransport.incident p a i
  have same : ChordTransport.push p geo S = S := by
    apply SecondaryStructure.ext
    ext a
    change a ∈ S.arcs.map (ChordTransport.arcMap p) ↔ a ∈ S.arcs
    constructor
    · intro ha
      obtain ⟨b,hb,hb'⟩ := Finset.mem_map.mp ha
      change ChordTransport.image p b = a at hb'
      exact ((undo b).symm.trans hb') ▸ hb
    · intro ha
      exact Finset.mem_map.mpr ⟨a,ha,undo a⟩
  exact ⟨p,geo,same.symm ▸ h⟩

open ChainAntichain in
theorem factors {r b : Nat} (h : 2 ≤ r) (wide : b < 2*r) {m : Nat} (small : m ≤ b)
    {S : SecondaryStructure m} (inside : RecutOccurs S (full r)) :
    RecutOccurs S (prefixTarget r) ∨ RecutOccurs S (suffix r) := by
  rcases full_short h wide small inside with hp | hs
  · exact .inl (Prefix.identity r ▸ hp)
  · exact .inr (Suffix.identity r ▸ hs)

open GapBasis ChainAntichain in
/-- Only the two periodic design theorems remain for an antichain of
minimal negatives in the ambient gap order. -/
theorem antichain_of_designs
    (prefixGood : ∀ k, Designable (prefixTarget (2*(k+1))))
    (suffixGood : ∀ k, Designable (suffix (2*(k+1)))) :
    ∃ (size : Nat → Nat) (family : ∀ k, SecondaryStructure (size k)),
      StrictMono size ∧ (∀ k, Minimal (family k)) ∧
        ∀ i j, i ≠ j → ¬ RecutOccurs (family i) (family j) := by
  apply indexed_antichain
  apply unbounded_minima
  intro b
  let r := 2*(b+1)
  have lower : 2 ≤ r := by omega
  have wide : b < 2*r := by omega
  refine ⟨_,full r,full_negative r lower,?_⟩
  intro m small S occurrence
  rcases factors lower wide small (ordinary_recut occurrence) with first | last
  · exact first.inherits (prefixGood b)
  · exact last.inherits (suffixGood b)

open ChainAntichain in
/-- For eligible hosts and controls, the periodic designs also rule out
all bounded catalogues, including catalogues whose patterns are unrestricted. -/
theorem no_catalogue_of_designs
    (eligible forbidden : {n : Nat} → SecondaryStructure n → Prop)
    (hostOK : ∀ k, eligible (full (2*(k+1))))
    (prefixOK : ∀ k, eligible (prefixTarget (2*(k+1))) ∧ Designable (prefixTarget (2*(k+1))))
    (suffixOK : ∀ k, eligible (suffix (2*(k+1))) ∧ Designable (suffix (2*(k+1))))
    (b : Nat) (bounded : ∀ {m}, ∀ S : SecondaryStructure m, forbidden S → m ≤ b) :
    ¬ (∀ {n}, ∀ T : SecondaryStructure n, eligible T →
      (Designable T ↔ ∀ {m}, ∀ S : SecondaryStructure m, forbidden S → ¬ RecutOccurs S T)) := by
  apply no_bounded_catalogue eligible forbidden _ b bounded
  intro bound
  let r := 2*(bound+1)
  have lower : 2 ≤ r := by omega
  have wide : bound < 2*r := by omega
  refine ⟨_, full r, hostOK bound, full_negative r lower, ?_⟩
  intro m small S occurrence
  rcases factors lower wide small occurrence with first | last
  · exact ⟨_, prefixTarget r, (prefixOK bound).1, (prefixOK bound).2, first⟩
  · exact ⟨_, suffix r, (suffixOK bound).1, (suffixOK bound).2, last⟩

#print axioms Prefix.identity
#print axioms Suffix.identity
#print axioms antichain_of_designs
#print axioms no_catalogue_of_designs
end ChainCharts
