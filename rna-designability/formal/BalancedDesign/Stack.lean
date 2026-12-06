import BalancedDesign.RankedCover
namespace RNA.Balanced.Cover
open RNA
def stackArc (p : Nat) (i : Fin p) : Arc (p+p) :=
  ⟨⟨i.val, by omega⟩, ⟨p+p-1-i.val, by omega⟩, by change i.val < p+p-1-i.val; omega⟩
def stack (p : Nat) : SecondaryStructure (p+p) where
  arcs := Finset.univ.image (stackArc p)
  isPartialMatching := by
    intro a ha b hb hit
    obtain ⟨i,_,rfl⟩ := Finset.mem_image.mp ha
    obtain ⟨j,_,rfl⟩ := Finset.mem_image.mp hb
    obtain ⟨x,hx,hy⟩ := hit
    apply congrArg (stackArc p)
    apply Fin.ext
    rcases hx with hx|hx <;> rcases hy with hy|hy <;>
      have e := congrArg Fin.val (hx.symm.trans hy) <;> simp only [stackArc] at e <;> omega
  isNoncrossing := by
    intro a ha b hb
    obtain ⟨i,_,rfl⟩ := Finset.mem_image.mp ha
    obtain ⟨j,_,rfl⟩ := Finset.mem_image.mp hb
    simp only [Arc.Crosses,stackArc, Fin.lt_def]
    omega

def opening (i : Nat) : Nucleotide := if i%2 = 0 then .A else .C
def stackWord (p : Nat) (i : Fin (p+p)) : Nucleotide :=
  if i.val < p then opening i.val else (opening (p+p-1-i.val)).comp

private theorem sides {p} (a : Arc (p+p))
    (h : Compatible (stackWord p a.left) (stackWord p a.right)) :
    a.left.val < p ∧ p ≤ a.right.val := by
  have ord := a.ordered
  change a.left.val < a.right.val at ord
  by_cases l : a.left.val < p <;> by_cases r : a.right.val < p
  all_goals first | omega | (
    by_cases u : a.left.val%2=0 <;> by_cases v : a.right.val%2=0 <;>
    by_cases x : (p+p-1-a.left.val)%2=0 <;> by_cases y : (p+p-1-a.right.val)%2=0 <;>
    simp_all [Compatible,stackWord,opening])

private theorem canonical {p} (a : Arc (p+p)) (h : a.left.val < p)
    (e : a.left.val + a.right.val + 1 = p+p) : a ∈ (stack p).arcs := by
  apply Finset.mem_image.mpr
  refine ⟨⟨a.left.val,h⟩, Finset.mem_univ _, Arc.ext rfl (Fin.ext ?_)⟩
  change p+p-1-a.left.val = a.right.val
  omega

theorem stack_unique (p : Nat) : UniqueDesigns (stackWord p) (stack p) := by
  by_cases hp : p = 0
  · subst p
    refine ⟨fun a => Fin.elim0 a.left, fun S _ ne => False.elim (ne (SecondaryStructure.ext ?_))⟩
    ext a
    exact Fin.elim0 a.left
  let slot (a : Arc (p+p)) : Fin p := ⟨a.left.val % p, Nat.mod_lt _ (by omega)⟩
  let rank (a : Arc (p+p)) := if a.left.val+a.right.val+1 < p+p then a.right.val else p+p-1-a.right.val
  apply unique_of_ranked_cover (p := p) (slot := slot) (rank := rank)
  · intro a ha
    obtain ⟨i,_,rfl⟩ := Finset.mem_image.mp ha
    have r : ¬p+p-1-i.val < p := by omega
    have refl' : p+p-1-(p+p-1-i.val) = i.val := by omega
    simp [stackWord, stackArc, i.isLt, r, refl']
  · unfold pairCount stack
    rw [Finset.card_image_of_injective]
    · simp
    · intro a b e
      exact Fin.ext (congrArg (fun x => x.left.val) e)
  · intro a b ha hb co eq
    have al := (sides a ha).1
    have bl := (sides b hb).1
    have e := congrArg Fin.val eq
    simp [slot,Nat.mod_eq_of_lt al,Nat.mod_eq_of_lt bl] at e
    rcases co with co|co
    · exact co
    · exact False.elim (co.1 ⟨a.left,Or.inl rfl,Or.inl (Fin.ext e)⟩)
  · intro a ha bad
    obtain ⟨al,ar⟩ := sides a ha
    have off := mt (canonical a al) bad
    by_cases small : a.left.val+a.right.val+1 < p+p
    · refine ⟨⟨a.left.val+1,by omega⟩, ?_⟩
      intro b hb sb co
      obtain ⟨bl,br⟩ := sides b hb
      have be := congrArg Fin.val sb
      simp only [slot, Nat.mod_eq_of_lt bl] at be
      have ord : b.right.val < a.right.val := by
        rcases co with rfl|⟨dis,cross⟩
        · omega
        · have neq : b.right ≠ a.right := fun e => dis ⟨b.right, Or.inr e, Or.inr rfl⟩
          simp only [Arc.Crosses,Fin.lt_def] at cross
          simp only [← Fin.val_ne_iff] at neq
          omega
      constructor
      · intro mem
        obtain ⟨i,_,e⟩ := Finset.mem_image.mp mem
        subst b
        simp only [stackArc] at ord be
        omega
      · simp [rank,small,show b.left.val+b.right.val+1 < p+p by omega,ord]
    · refine ⟨⟨a.left.val-1,by omega⟩, ?_⟩
      intro b hb sb co
      obtain ⟨bl,br⟩ := sides b hb
      have be := congrArg Fin.val sb
      simp only [slot, Nat.mod_eq_of_lt bl] at be
      have ord : a.right.val < b.right.val := by
        rcases co with rfl|⟨dis,cross⟩
        · omega
        · have neq : b.right ≠ a.right := fun e => dis ⟨b.right, Or.inr e, Or.inr rfl⟩
          simp only [Arc.Crosses,Fin.lt_def] at cross
          simp only [← Fin.val_ne_iff] at neq
          omega
      constructor
      · intro mem
        obtain ⟨i,_,e⟩ := Finset.mem_image.mp mem
        subst b
        simp only [stackArc] at ord be
        omega
      · simp only [rank,if_neg small, if_neg (show ¬ b.left.val+b.right.val+1 < p+p by omega)]
        omega

theorem stack_run_one (p : Nat) : runOne (stackWord p) := by
  intro i j adj
  unfold stackWord opening
  split_ifs <;> first | decide | omega

private theorem opening_gc (p : Nat) : (∑ i : Fin p, gc (opening i.val)) = p/2 := by
  induction p with
  | zero => simp
  | succ p ih =>
    rw [Fin.sum_univ_castSucc]
    change (∑ i : Fin p, gc (opening i.val)) + gc (opening p) = (p+1)/2
    rw [ih]
    by_cases e : p%2 = 0 <;> simp [opening,e,gc] <;> omega

private theorem mirrored_gc (p : Nat) :
    (∑ i : Fin (p+p), gc (if i.val<p then opening i.val else (opening (p+p-1-i.val)).comp)) = 2*(p/2) := by
  rw [Fin.sum_univ_add]
  have first (i : Fin p) : (i.castAdd p).val < p := i.isLt
  have last' (i : Fin p) : ¬ (i.natAdd p).val < p := by simp
  have mirror (i : Fin p) : p+p-1-(i.natAdd p).val = (Fin.revPerm i).val := by
    change p+p-1-(p+i.val) = p-(i.val+1)
    omega
  have cg (x : Nucleotide) : gc x.comp = gc x := by cases x <;> rfl
  simp only [Fin.val_castAdd,Fin.is_lt,last',ite_true,ite_false,mirror,cg]
  rw [Equiv.sum_comp Fin.revPerm (fun i : Fin p => gc (opening i.val)), opening_gc]
  omega

theorem stack_gc (p : Nat) : (∑ i, gc (stackWord p i)) = 2*(p/2) := by
  exact mirrored_gc p

theorem stack_balanced_design (p : Nat) (eligible : p % 2 = 0 ∨ 5 ≤ p) :
    UniqueDesigns (stackWord p) (stack p) ∧ balanced (stackWord p) ∧ runOne (stackWord p) := by
  refine ⟨stack_unique p, ?_, stack_run_one p⟩
  rw [balanced,stack_gc]
  omega

#print axioms stack_balanced_design
#print axioms stack_unique
end RNA.Balanced.Cover
