import BalancedDesign.Stack
namespace RNA.Balanced.Cover
open RNA
def hairpinArc (p m : Nat) (i : Fin p) : Arc (p+m+p) :=
  ⟨⟨i.val, by omega⟩, ⟨p+m+p-1-i.val, by omega⟩, by change i.val < p+m+p-1-i.val; omega⟩
def hairpin (p m : Nat) : SecondaryStructure (p+m+p) where
  arcs := Finset.univ.image (hairpinArc p m)
  isPartialMatching := by
    intro a ha b hb hit
    obtain ⟨i,_,rfl⟩ := Finset.mem_image.mp ha
    obtain ⟨j,_,rfl⟩ := Finset.mem_image.mp hb
    obtain ⟨x,hx,hy⟩ := hit
    apply congrArg (hairpinArc p m)
    apply Fin.ext
    rcases hx with hx|hx <;> rcases hy with hy|hy <;>
      have e := congrArg Fin.val (hx.symm.trans hy) <;> simp only [hairpinArc] at e <;> omega
  isNoncrossing := by
    intro a ha b hb
    obtain ⟨i,_,rfl⟩ := Finset.mem_image.mp ha
    obtain ⟨j,_,rfl⟩ := Finset.mem_image.mp hb
    simp only [Arc.Crosses,hairpinArc, Fin.lt_def]
    omega

def hairpinWord (p m : Nat) (i : Fin (p+m+p)) : Nucleotide :=
  if i.val < p then opening i.val
  else if i.val < p+m then opening p
  else (opening (p+m+p-1-i.val)).comp

private theorem opposite (i : Nat) : opening i ≠ opening (i+1) := by
  simp only [opening]; split_ifs <;> first | decide | omega

private theorem cut {p m} (a : Arc (p+m+p))
    (h : Compatible (hairpinWord p m a.left) (hairpinWord p m a.right)) :
    a.left.val < p+m ∧ p+m ≤ a.right.val := by
  have ord := a.ordered
  change a.left.val < a.right.val at ord
  by_contra! contra
  unfold Compatible hairpinWord opening at h
  split_ifs at h <;> first | contradiction | omega

private theorem depth_lt {p m} (a : Arc (p+m+p))
    (h : Compatible (hairpinWord p m a.left) (hairpinWord p m a.right)) :
    p+m+p-1-a.right.val < p := by
  obtain ⟨_,hr⟩ := cut a h
  omega

private theorem terminal {p m} (a : Arc (p+m+p))
    (h : Compatible (hairpinWord p m a.left) (hairpinWord p m a.right))
    (endpos : p+m+p-1-a.right.val + 1 = p) : a.left.val < p := by
  obtain ⟨hl,hr⟩ := cut a h
  by_contra! bad
  simp only [Compatible,hairpinWord,if_neg (by omega : ¬ a.left.val < p),
    if_pos hl, if_neg (by omega : ¬ a.right.val < p),
    if_neg (by omega : ¬ a.right.val < p+m)] at h
  have ne := opposite (p+m+p-1-a.right.val)
  rw [endpos] at ne
  unfold opening at h ne
  split_ifs at h <;> simp_all [Nucleotide.comp]

private theorem left_order {p m} {a b : Arc (p+m+p)}
    (ha : Compatible (hairpinWord p m a.left) (hairpinWord p m a.right))
    (hb : Compatible (hairpinWord p m b.left) (hairpinWord p m b.right))
    (co : coexist a b) :
    (a.right.val < b.right.val → b.left.val < a.left.val) ∧
    (b.right.val < a.right.val → a.left.val < b.left.val) := by
  obtain ⟨al,ar⟩ := cut a ha
  obtain ⟨bl,br⟩ := cut b hb
  rcases co with rfl|⟨dis,cross⟩
  · simp
  have ne : a.left ≠ b.left := fun e => dis ⟨a.left,Or.inl rfl,Or.inl e⟩
  simp only [← Fin.val_ne_iff] at ne
  simp only [Arc.Crosses,Fin.lt_def] at cross
  omega

theorem hairpin_unique (p m : Nat) (hp : 0 < p) :
    UniqueDesigns (hairpinWord p m) (hairpin p m) := by
  let d (a : Arc (p+m+p)) := p+m+p-1-a.right.val
  let slot (a : Arc (p+m+p)) : Fin p := ⟨d a % p, Nat.mod_lt _ hp⟩
  let rank (a : Arc (p+m+p)) := if a.left.val < d a then d a else p-1-d a
  have mem {a : Arc (p+m+p)} (ha : Compatible (hairpinWord p m a.left) (hairpinWord p m a.right)) :
      a ∈ (hairpin p m).arcs ↔ a.left.val = d a := by
    constructor
    · intro h
      obtain ⟨i,_,rfl⟩ := Finset.mem_image.mp h
      simp only [d,hairpinArc]; omega
    · intro e
      refine Finset.mem_image.mpr ⟨⟨d a, depth_lt a ha⟩, Finset.mem_univ _, ?_⟩
      apply Arc.ext (Fin.ext e.symm) (Fin.ext ?_)
      change p+m+p-1-(p+m+p-1-a.right.val) = a.right.val
      omega
  apply unique_of_ranked_cover (p := p) (slot := slot) (rank := rank)
  · intro a ha
    obtain ⟨i,_,rfl⟩ := Finset.mem_image.mp ha
    simp [Compatible,hairpinWord,hairpinArc,i.isLt,
      show ¬ p+m+p-1-i.val < p+m by omega, show ¬ p+m+p-1-i.val < p by omega,
      show p+m+p-1-(p+m+p-1-i.val) = i.val by omega]
  · unfold pairCount hairpin
    rw [Finset.card_image_of_injective]
    · simp
    · intro a b e
      exact Fin.ext (congrArg (fun x => x.left.val) e)
  · intro a b ha hb co eq
    have e := congrArg Fin.val eq
    simp only [slot, Nat.mod_eq_of_lt (depth_lt a ha), Nat.mod_eq_of_lt (depth_lt b hb),d] at e
    rcases co with co|co
    · exact co
    · exact False.elim (co.1 ⟨a.right,Or.inr rfl,Or.inr (Fin.ext (by omega))⟩)
  · intro a ha bad
    have off := mt (mem ha).2 bad
    have da : d a < p := depth_lt a ha
    by_cases small : a.left.val < d a
    · refine ⟨⟨d a-1,by omega⟩, ?_⟩
      intro b hb sb co
      have be := congrArg Fin.val sb
      change d b % p = d a-1 at be
      have db : d b < p := depth_lt b hb
      rw [Nat.mod_eq_of_lt db] at be
      have ord := (left_order ha hb co).1 (by dsimp [d] at be small; omega)
      have smallb : b.left.val < d b := by omega
      exact ⟨mt (mem hb).1 (by omega), by simp [rank,small,smallb]; omega⟩
    · have next : d a + 1 < p := by
        by_contra! bound
        have hl := terminal a ha (by change d a + 1 = p; omega)
        omega
      refine ⟨⟨d a+1,next⟩, ?_⟩
      intro b hb sb co
      have be := congrArg Fin.val sb
      change d b % p = d a+1 at be
      have db : d b < p := depth_lt b hb
      rw [Nat.mod_eq_of_lt db] at be
      have ord := (left_order ha hb co).2 (by dsimp [d] at be; omega)
      have largeb : ¬ b.left.val < d b := by omega
      exact ⟨mt (mem hb).1 (by omega), by simp only [rank,if_neg small,if_neg largeb]; omega⟩

private theorem open_sum (p : Nat) : (∑ i : Fin p, gc (opening i.val)) = p/2 := by
  induction p with
  | zero => simp
  | succ p ih =>
    rw [Fin.sum_univ_castSucc]
    change (∑ i : Fin p, gc (opening i.val)) + gc (opening p) = (p+1)/2
    rw [ih]
    by_cases e : p%2 = 0 <;> simp [opening,e,gc] <;> omega

theorem hairpin_gc (p m : Nat) :
    (∑ i, gc (hairpinWord p m i)) = 2*(p/2) + m*(p%2) := by
  rw [Fin.sum_univ_add]
  rw [Fin.sum_univ_add]
  have first (i : Fin p) : ((i.castAdd m).castAdd p).val < p := i.isLt
  have mid (i : Fin m) : ¬ ((i.natAdd p).castAdd p).val < p := by simp
  have mid' (i : Fin m) : ((i.natAdd p).castAdd p).val < p+m := (i.natAdd p).isLt
  have last₁ (i : Fin p) : ¬ (i.natAdd (p+m)).val < p := by simp; omega
  have last₂ (i : Fin p) : ¬ (i.natAdd (p+m)).val < p+m := by simp
  have mirror (i : Fin p) : p+m+p-1-(i.natAdd (p+m)).val = (Fin.revPerm i).val := by
    change p+m+p-1-(p+m+i.val) = p-(i.val+1)
    omega
  have cg (x : Nucleotide) : gc x.comp = gc x := by cases x <;> rfl
  simp only [hairpinWord,first,mid,mid',last₁,last₂,ite_true,ite_false,mirror,cg,Fin.val_castAdd]
  rw [Equiv.sum_comp Fin.revPerm (fun i : Fin p => gc (opening i.val)), open_sum]
  have e : gc (opening p) = p%2 := by
    by_cases h : p%2 = 0 <;> simp [opening,h,gc] <;> omega
  simp [e,open_sum]; ring

/-- A constant interval with inclusive endpoints contains at most k sites. -/
def runBound {n : Nat} (w : Sequence n) (k : Nat) : Prop :=
  ∀ i j : Fin n, i ≤ j → (∀ t, i ≤ t → t ≤ j → w t = w i) → j.val+1 ≤ i.val+k

private theorem adjacent_equal {p m} {i j : Fin (p+m+p)} (adj : i.val+1 = j.val)
    (eq : hairpinWord p m i = hairpinWord p m j) : p ≤ i.val ∧ j.val < p+m := by
  unfold hairpinWord opening at eq
  split_ifs at eq <;> first | contradiction | omega

theorem hairpin_run (p m : Nat) : runBound (hairpinWord p m) (max 1 m) := by
  intro i j le eq
  by_cases e : i.val = j.val
  · omega
  have lt : i.val < j.val := by change i.val ≤ j.val at le; omega
  let a : Fin (p+m+p) := ⟨i.val+1,by omega⟩
  let b : Fin (p+m+p) := ⟨j.val-1,by omega⟩
  have ea := eq a (by change i.val ≤ i.val+1; omega) (by change i.val+1 ≤ j.val; omega)
  have eb := eq b (by change i.val ≤ j.val-1; omega) (by change j.val-1 ≤ j.val; omega)
  have lo := (adjacent_equal (i:=i) (j:=a) rfl ea.symm).1
  have hi := (adjacent_equal (i:=b) (j:=j) (by change j.val-1+1=j.val; omega)
    (eb.trans (eq j le le_rfl).symm)).2
  omega

theorem hairpin_balanced_design (p m : Nat) (hp : 2 ≤ p) (loop : 1 ≤ m) (hm : 2*m ≤ p) :
    UniqueDesigns (hairpinWord p m) (hairpin p m) ∧ balanced (hairpinWord p m) ∧
    runBound (hairpinWord p m) (max 1 m) := by
  refine ⟨hairpin_unique p m (by omega), ?_, hairpin_run p m⟩
  rw [balanced,hairpin_gc]
  rcases Nat.mod_two_eq_zero_or_one p with h|h <;> simp [h] <;> omega

theorem hairpin_balance_iff (p m : Nat) :
    balanced (hairpinWord p m) ↔
      2*(p+m+p) ≤ 5*(2*(p/2)+m*(p%2)) ∧
      5*(2*(p/2)+m*(p%2)) ≤ 3*(p+m+p) := by
  rw [balanced,hairpin_gc]

theorem hairpin_run_three_design (p m : Nat) (loop : 1 ≤ m) (cap : m ≤ 3)
    (stem : 2*m ≤ p) : UniqueDesigns (hairpinWord p m) (hairpin p m) ∧
    balanced (hairpinWord p m) ∧ runBound (hairpinWord p m) 3 := by
  obtain ⟨hu,hg,hr⟩ := hairpin_balanced_design p m (by omega) loop stem
  refine ⟨hu,hg,fun i j le eq => ?_⟩
  have bound := hr i j le eq
  omega

#print axioms hairpin_balance_iff
#print axioms hairpin_run_three_design
#print axioms hairpin_unique
#print axioms hairpin_gc
#print axioms hairpin_run
#print axioms hairpin_balanced_design
end RNA.Balanced.Cover
