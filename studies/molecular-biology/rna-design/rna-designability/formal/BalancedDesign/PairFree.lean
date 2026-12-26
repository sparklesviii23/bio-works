import BalancedDesign.CompressedRefinement
namespace RNA.Balanced.PairFree
open DotKernel FaceSearch

variable {n : Nat}

theorem unique_iff_no_arc (w : Sequence n) :
    UniqueDesigns w (SecondaryStructure.empty n) ↔
      ∀ a : Arc n, ¬ Compatible (w a.left) (w a.right) := by
  constructor
  · intro h a hc
    let S : SecondaryStructure n :=
      ⟨{a}, by simp [IsPartialMatching], by simp [IsNoncrossing, Arc.Crosses]⟩
    have comp : StructureCompatible w S := by simpa [StructureCompatible, S] using hc
    have ne : S ≠ SecondaryStructure.empty n := by
      intro eq
      have count := congrArg pairCount eq
      simp [pairCount, S, SecondaryStructure.empty] at count
    exact Nat.not_lt_zero _ (h.2 S comp ne)
  · intro h
    refine ⟨by simp [StructureCompatible, SecondaryStructure.empty], ?_⟩
    intro S comp ne
    exfalso
    apply ne
    apply SecondaryStructure.ext
    apply Finset.eq_empty_iff_forall_notMem.mpr
    intro a ha
    exact h a (comp a ha)

private theorem eq_of_same_class {w : Sequence n} (u : UniqueDesigns w (SecondaryStructure.empty n))
    {i j : Fin n} (same : isGC (w i) = isGC (w j)) : w i = w j := by
  have oriented {i j : Fin n} (lt : i < j) (same : isGC (w i) = isGC (w j)) :
      w i = w j := by
    have no := (unique_iff_no_arc w).mp u ⟨i,j,lt⟩
    change ¬ Compatible (w i) (w j) at no
    cases hi : w i <;> cases hj : w j <;> simp_all [isGC, Compatible, Nucleotide.comp]
  rcases lt_trichotomy i j with lt | rfl | gt
  · exact oriented lt same
  · rfl
  · exact (oriented gt same.symm).symm

private theorem monochrome_interval_le (w : Sequence n) (i j : Fin n)
    (same : ∀ k ∈ Finset.Icc i j, w k = w i) :
    (Finset.Icc i j).card ≤ longestRun w := by
  let F (i j : Fin n) : Nat :=
    if ∀ k ∈ Finset.Icc i j, w k = w i then (Finset.Icc i j).card else 0
  change _ ≤ Finset.univ.sup (fun i => Finset.univ.sup (F i))
  have eq : F i j = (Finset.Icc i j).card := ite_eq_left same
  rw [← eq]
  exact (Finset.le_sup (f := F i) (Finset.mem_univ j)).trans
    (Finset.le_sup (f := fun i => Finset.univ.sup (F i)) (Finset.mem_univ i))

/-- If all intervals of length r+1 need a minority base, disjoint intervals
bound how many majority bases the word can have. -/
theorem majority_le {w : Sequence n} (u : UniqueDesigns w (SecondaryStructure.empty n))
    (major : Bool) :
    n - (Finset.univ.filter fun i => isGC (w i) ≠ major).card ≤
      longestRun w * ((Finset.univ.filter fun i => isGC (w i) ≠ major).card + 1) := by
  let minor := Finset.univ.filter fun i : Fin n => isGC (w i) ≠ major
  let b := minor.card
  let r := longestRun w
  change n - b ≤ r*(b+1)
  by_contra! h
  have fits : (b+1)*(r+1) ≤ n := by
    have eq : (b+1)*(r+1) = r*(b+1)+b+1 := by ring
    omega
  have hit (k : Fin (b+1)) :
      ∃ i : Fin n, k.val*(r+1) ≤ i.val ∧ i.val < (k.val+1)*(r+1) ∧ i ∈ minor := by
    have endFits : (k.val+1)*(r+1) ≤ n :=
      (Nat.mul_le_mul_right _ (show k.val+1 ≤ b+1 by omega)).trans fits
    have eq : (k.val+1)*(r+1) = k.val*(r+1)+r+1 := by ring
    let l : Fin n := ⟨k.val*(r+1), by omega⟩
    let j : Fin n := ⟨k.val*(r+1)+r, by omega⟩
    by_contra! none
    have all (i : Fin n) (hi : i ∈ Finset.Icc l j) : isGC (w i) = major := by
      have hlo : l.val ≤ i.val := (Finset.mem_Icc.mp hi).1
      have hup : i.val ≤ j.val := (Finset.mem_Icc.mp hi).2
      have no := none i (by exact hlo) (by change i.val ≤ k.val*(r+1)+r at hup; omega)
      simpa [minor] using no
    have same (i : Fin n) (hi : i ∈ Finset.Icc l j) : w i = w l :=
      eq_of_same_class u ((all i hi).trans (all l (Finset.mem_Icc.mpr
        ⟨le_rfl, by change k.val*(r+1) ≤ k.val*(r+1)+r; omega⟩)).symm)
    have bound := monochrome_interval_le w l j same
    rw [Fin.card_Icc] at bound
    change k.val*(r+1)+r+1 - k.val*(r+1) ≤ r at bound
    omega
  classical
  choose select hs₁ hs₂ hs₃ using hit
  have inj : Function.Injective select := by
    intro i j eq
    by_contra ne
    rcases lt_or_gt_of_ne ne with lt | gt
    · have h := Nat.mul_le_mul_right (r+1) (show i.val+1 ≤ j.val from lt)
      have lo := hs₁ j
      have hi := hs₂ i
      rw [eq] at hi
      omega
    · have h := Nat.mul_le_mul_right (r+1) (show j.val+1 ≤ i.val from gt)
      have lo := hs₁ i
      have hi := hs₂ j
      rw [eq] at lo
      omega
  have card : (Finset.univ : Finset (Fin (b+1))).card ≤ minor.card :=
    Finset.card_le_card_of_injOn select (fun k _ => hs₃ k) inj.injOn
  simp at card
  exact (Nat.lt_irrefl b) card



private def boundary (a b k : Nat) : Nat :=
  k * (a / (b+1) + 1) + min k (a % (b+1))

private theorem boundary_mono (a b : Nat) : StrictMono (boundary a b) := by
  intro i j h
  have prod := Nat.mul_le_mul_right (a / (b+1)+1) (show i+1 ≤ j from h)
  rw [Nat.add_mul, Nat.one_mul] at prod
  unfold boundary
  exact Nat.add_lt_add_of_lt_of_le
    ((Nat.lt_add_of_pos_right (Nat.zero_lt_succ (a/(b+1)))).trans_le prod)
    (min_le_min_right _ (Nat.le_of_lt h))

private theorem boundary_end (a b : Nat) : boundary a b (b+1) = a+b+1 := by
  have rem := Nat.mod_lt a (show 0 < b+1 by omega)
  rw [boundary, Nat.min_eq_right (by omega : a%(b+1) ≤ b+1), Nat.mul_add, Nat.mul_one]
  have div := Nat.mod_add_div a (b+1)
  omega

@[simp] private theorem boundary_zero (a b : Nat) : boundary a b 0 = 0 := by
  simp [boundary]

private theorem boundary_pos (a b k : Nat) (hk : 0 < k) : 0 < boundary a b k := by
  simpa only [boundary_zero] using boundary_mono a b hk

private def separator (a b : Nat) : Fin b ↪ Fin (a+b) where
  toFun k := ⟨boundary a b (k.val+1)-1, by
    have := boundary_mono a b (show k.val+1 < b+1 by omega)
    rw [boundary_end] at this
    have := k.isLt
    omega⟩
  inj' := by
    intro i j h
    have vi : 0 < boundary a b (i.val+1) := boundary_pos a b _ (by omega)
    have vj : 0 < boundary a b (j.val+1) := boundary_pos a b _ (by omega)
    have eq := congrArg Fin.val h
    change boundary a b (i.val+1)-1 = boundary a b (j.val+1)-1 at eq
    have eqB : boundary a b (i.val+1) = boundary a b (j.val+1) := by omega
    have eqI : i.val+1 = j.val+1 := (boundary_mono a b).injective eqB
    exact Fin.ext (by omega)

private def separatorSet (a b : Nat) : Finset (Fin (a+b)) :=
  Finset.univ.map (separator a b)

private theorem separatorSet_card (a b : Nat) : (separatorSet a b).card = b := by
  simp [separatorSet]

private def spell (a b : Nat) (gcMajor : Bool) : Sequence (a+b) :=
  fun i => if i ∈ separatorSet a b then (if gcMajor then .A else .C) else
    (if gcMajor then .C else .A)

private theorem isGC_spell (a b : Nat) (gcMajor : Bool) (i : Fin (a+b)) :
    isGC (spell a b gcMajor i) = if i ∈ separatorSet a b then !gcMajor else gcMajor := by
  by_cases h : i ∈ separatorSet a b <;> cases gcMajor <;> simp [spell, isGC, h]

private theorem spell_unique (a b : Nat) (gcMajor : Bool) :
    UniqueDesigns (spell a b gcMajor) (SecondaryStructure.empty (a+b)) := by
  rw [unique_iff_no_arc]
  intro arc
  by_cases l : arc.left ∈ separatorSet a b <;> by_cases r : arc.right ∈ separatorSet a b <;>
    cases gcMajor <;> simp [spell, l, r, Compatible, Nucleotide.comp]

private theorem spell_gc (a b : Nat) (gcMajor : Bool) :
    gcCount (spell a b gcMajor) = if gcMajor then a else b := by
  have gcEq (x : Nucleotide) : (x = .G ∨ x = .C) ↔ isGC x = true := by cases x <;> decide
  simp only [gcCount, gcEq, isGC_spell]
  cases gcMajor
  · have eq : Finset.univ.filter (fun i => (if i ∈ separatorSet a b then !false else false) = true) =
        separatorSet a b := by ext i; by_cases h : i ∈ separatorSet a b <;> simp [h]
    rw [eq]
    exact separatorSet_card a b
  · have eq : Finset.univ.filter (fun i => (if i ∈ separatorSet a b then !true else true) = true) =
        (separatorSet a b)ᶜ := by ext i; by_cases h : i ∈ separatorSet a b <;> simp [h]
    rw [eq, Finset.card_compl, separatorSet_card]
    simp

/-- Ceiling of the average number of majority sites per gap. -/
def capacity (a b : Nat) := a / (b+1) + if a % (b+1) = 0 then 0 else 1

private theorem gap_le (a b k : Nat) :
    boundary a b (k+1) ≤ boundary a b k + capacity a b + 1 := by
  unfold boundary capacity
  rw [Nat.add_mul, Nat.one_mul]
  split <;> rename_i h
  · simp [h]
    omega
  · omega

private theorem separator_gap (a b : Nat) (ge : b ≤ a) {k l : Nat}
    (lt : k < l) (hl : l ≤ b) :
    boundary a b k + 1 < boundary a b l := by
  by_cases q : a / (b+1) = 0
  · have mod_div := Nat.mod_add_div a (b+1)
    have rem := Nat.mod_lt a (show 0 < b+1 by omega)
    rw [q, Nat.mul_zero, Nat.add_zero] at mod_div
    have ab : a%(b+1) = b := by omega
    unfold boundary
    rw [q, ab, Nat.min_eq_left (by omega : k ≤ b), Nat.min_eq_left hl]
    simp
    omega
  · have mul := Nat.mul_le_mul_right (a / (b+1)+1) (show k+1 ≤ l by omega)
    rw [Nat.add_mul, Nat.one_mul] at mul
    have qpos := Nat.pos_of_ne_zero q
    have step : k * (a/(b+1)+1) + 1 < l * (a/(b+1)+1) :=
      (Nat.add_lt_add_left (show 1 < a/(b+1)+1 by omega) _).trans_le mul
    unfold boundary
    rw [Nat.add_right_comm]
    exact Nat.add_lt_add_of_lt_of_le step (min_le_min_right _ (show k ≤ l by omega))

private theorem capacity_pos (a b : Nat) (ha : 0 < a) : 0 < capacity a b := by
  have eq := Nat.mod_add_div a (b+1)
  unfold capacity
  by_cases h : a%(b+1) = 0
  · rw [ite_eq_left h, Nat.add_zero]
    by_contra! hz
    have q : a/(b+1) = 0 := Nat.eq_zero_of_le_zero hz
    simp [q, h] at eq
    omega
  · rw [ite_eq_right h]
    exact Nat.zero_lt_succ _

private theorem spell_interval_le (a b : Nat) (ge : b ≤ a) (gcMajor : Bool)
    (i j : Fin (a+b)) (same : ∀ k ∈ Finset.Icc i j, spell a b gcMajor k = spell a b gcMajor i) :
    (Finset.Icc i j).card ≤ capacity a b := by
  rw [Fin.card_Icc]
  by_cases ij : i ≤ j
  · have cls (k : Fin (a+b)) (hk : k ∈ Finset.Icc i j) :
        (k ∈ separatorSet a b) ↔ i ∈ separatorSet a b := by
      have eq := congrArg isGC (same k hk)
      rw [isGC_spell, isGC_spell] at eq
      by_cases ki : k ∈ separatorSet a b <;> by_cases ii : i ∈ separatorSet a b <;>
        cases gcMajor <;> simp_all
    by_cases ii : i ∈ separatorSet a b
    · have eq : j.val = i.val := by
        by_contra! neq
        have lt : i.val < j.val := by
          change i.val ≤ j.val at ij
          omega
        let v : Fin (a+b) := ⟨i.val+1, by omega⟩
        have vv : v ∈ separatorSet a b :=
          (cls v (Finset.mem_Icc.mpr ⟨by change i.val ≤ i.val+1; omega,
            by change i.val+1 ≤ j.val; omega⟩)).mpr ii
        obtain ⟨k, _, ki⟩ := Finset.mem_map.mp ii
        obtain ⟨l, _, lv⟩ := Finset.mem_map.mp vv
        have kv := congrArg Fin.val ki
        have lv' := congrArg Fin.val lv
        change boundary a b (k.val+1)-1 = i.val at kv
        change boundary a b (l.val+1)-1 = i.val+1 at lv'
        have kl : k.val+1 < l.val+1 := by
          by_contra! mono
          have := (boundary_mono a b).monotone mono
          omega
        have kvpos := boundary_pos a b (k.val+1) (by omega)
        have lvpos := boundary_pos a b (l.val+1) (by omega)
        have kv' : boundary a b (k.val+1) = i.val+1 := by omega
        have lv'' : boundary a b (l.val+1) = i.val+2 := by omega
        have gap : boundary a b (k.val+1) + 1 < boundary a b (l.val+1) :=
          separator_gap a b ge kl (by omega)
        rw [kv', lv''] at gap
        omega
      have pos : 0 < a := by omega
      have bound := capacity_pos a b pos
      omega
    · let P (k : Nat) := i.val < boundary a b k
      have last : P (b+1) := by simp [P, boundary_end]
      let k := Nat.find (show ∃ k, P k from ⟨_, last⟩)
      have found : i.val < boundary a b k := Nat.find_spec (show ∃ k, P k from ⟨_, last⟩)
      have kle : k ≤ b+1 := Nat.find_min' (show ∃ k, P k from ⟨_, last⟩) last
      have kpos : 0 < k := by
        by_contra! h
        have z : k = 0 := by omega
        simp [z, boundary] at found
      have prev : boundary a b (k-1) ≤ i.val :=
        Nat.le_of_not_gt (Nat.find_min (show ∃ k, P k from ⟨_, last⟩) (by omega : k-1 < k))
      have right : j.val + 1 < boundary a b k := by
        by_contra! bad
        have kb : k ≤ b := by
          by_contra! larger
          have eq : k = b+1 := by omega
          rw [eq, boundary_end] at bad
          omega
        let u : Fin b := ⟨k-1, by omega⟩
        have eq : (separator a b u).val = boundary a b k - 1 := by
          change boundary a b (k-1+1)-1 = _
          rw [show k-1+1 = k by omega]
        have inside : separator a b u ∈ Finset.Icc i j := by
          apply Finset.mem_Icc.mpr
          change i.val ≤ (separator a b u).val ∧ (separator a b u).val ≤ j.val
          rw [eq]
          omega
        exact ii ((cls _ inside).mp (Finset.mem_map.mpr ⟨u, Finset.mem_univ _, rfl⟩))
      have gap := gap_le a b (k-1)
      rw [show k-1+1 = k by omega] at gap
      omega
  · have le : j.val < i.val := lt_of_not_ge ij
    omega

private theorem spell_run_le (a b : Nat) (ge : b ≤ a) (gcMajor : Bool) :
    longestRun (spell a b gcMajor) ≤ capacity a b := by
  unfold longestRun
  apply Finset.sup_le
  intro i _
  apply Finset.sup_le
  intro j _
  split
  · exact spell_interval_le a b ge gcMajor i j ‹_›
  · exact Nat.zero_le _


private theorem capacity_le_of_total_le {a b r : Nat} (h : a ≤ r*(b+1)) :
    capacity a b ≤ r := by
  have qr := Nat.mod_add_div a (b+1)
  have qle : a/(b+1) ≤ r := by
    have hlt : a/(b+1) < r+1 := by
      apply (Nat.div_lt_iff_lt_mul (by omega)).mpr
      rw [Nat.add_mul, Nat.one_mul]
      omega
    omega
  unfold capacity
  by_cases m : a%(b+1) = 0
  · simpa only [ite_eq_left m, Nat.add_zero] using qle
  · rw [ite_eq_right m]
    by_contra! hbad
    have eq : a/(b+1) = r := by omega
    rw [eq, Nat.mul_comm (b+1) r] at qr
    omega

private theorem gc_le (w : Sequence n) : gcCount w ≤ n := by
  have bound := Finset.card_filter_le (s := (Finset.univ : Finset (Fin n)))
    (p := fun i => w i = .G ∨ w i = .C)
  simpa [gcCount] using bound

private theorem minor_eq (w : Sequence n) (major : Bool) :
    (Finset.univ.filter fun i => isGC (w i) ≠ major).card =
      if major then n - gcCount w else gcCount w := by
  cases major
  · have eq : Finset.univ.filter (fun i => isGC (w i) ≠ false) =
        Finset.univ.filter (fun i => w i = .G ∨ w i = .C) := by
      ext i
      cases hi : w i <;> simp [hi, isGC]
    exact congrArg Finset.card eq
  · have eq : Finset.univ.filter (fun i => isGC (w i) ≠ true) =
        (Finset.univ.filter (fun i => w i = .G ∨ w i = .C))ᶜ := by
      ext i
      cases hi : w i <;> simp [hi, isGC]
    rw [eq, Finset.card_compl]
    simp [gcCount]

private theorem spell_run_eq (a b : Nat) (ge : b ≤ a) (gcMajor : Bool) :
    longestRun (spell a b gcMajor) = capacity a b := by
  apply Nat.le_antisymm (spell_run_le _ _ ge _) (capacity_le_of_total_le ?_)
  have lower := majority_le (spell_unique a b gcMajor) gcMajor
  rw [minor_eq, spell_gc] at lower
  cases gcMajor <;> simp_all

private def resize {m n : Nat} (h : m = n) (w : Sequence m) : Sequence n := h ▸ w

private theorem resize_spec {m n : Nat} (h : m = n) (w : Sequence m) :
    gcCount (resize h w) = gcCount w ∧ longestRun (resize h w) = longestRun w ∧
      (UniqueDesigns (resize h w) (SecondaryStructure.empty n) ↔
        UniqueDesigns w (SecondaryStructure.empty m)) := by
  subst n
  exact ⟨rfl, rfl, Iff.rfl⟩

/-- One complementary-free word for a specified nucleotide GC count. -/
def representative (g : Fin (n+1)) : Sequence n :=
  if n - g.val ≤ g.val then resize (show g.val + (n - g.val) = n by omega)
    (spell g.val (n-g.val) true)
  else resize (show (n - g.val) + g.val = n by omega) (spell (n-g.val) g.val false)

theorem representative_run_eq (g : Fin (n+1)) :
    longestRun (representative g) = capacity (max g.val (n-g.val)) (min g.val (n-g.val)) := by
  unfold representative
  split
  · rename_i ge
    have spec := resize_spec (show g.val + (n-g.val) = n by omega) (spell g.val (n-g.val) true)
    rw [spec.2.1, max_eq_left ge, min_eq_right ge]
    exact spell_run_eq _ _ ge _
  · rename_i ge
    have le : g.val ≤ n-g.val := by omega
    have spec := resize_spec (show (n-g.val) + g.val = n by omega) (spell (n-g.val) g.val false)
    rw [spec.2.1, max_eq_right le, min_eq_left le]
    exact spell_run_eq _ _ le _

theorem representative_optimal (g : Fin (n+1)) :
    (gcCount (representative g) = g.val ∧
      UniqueDesigns (representative g) (SecondaryStructure.empty n)) ∧
    ∀ w : Sequence n, gcCount w = g.val → UniqueDesigns w (SecondaryStructure.empty n) →
      longestRun (representative g) ≤ longestRun w := by
  unfold representative
  split
  · rename_i ge
    have spec := resize_spec (show g.val + (n-g.val) = n by omega) (spell g.val (n-g.val) true)
    refine ⟨⟨spec.1.trans (spell_gc _ _ true), spec.2.2.mpr (spell_unique _ _ true)⟩, ?_⟩
    intro w gc unique
    rw [spec.2.1]
    apply (spell_run_le _ _ ge true).trans
    apply capacity_le_of_total_le
    have h := majority_le unique true
    simp only [minor_eq, ite_true, gc] at h
    simpa only [show n - (n-g.val) = g.val by omega] using h
  · rename_i ge
    have spec := resize_spec (show (n-g.val) + g.val = n by omega) (spell (n-g.val) g.val false)
    refine ⟨⟨spec.1.trans (spell_gc _ _ false), spec.2.2.mpr (spell_unique _ _ false)⟩, ?_⟩
    intro w gc unique
    rw [spec.2.1]
    apply (spell_run_le _ _ (by omega) false).trans
    apply capacity_le_of_total_le
    have h := majority_le unique false
    simp only [minor_eq, ite_eq_right (show false ≠ true by decide), gc] at h
    exact h

def words (n : Nat) : List (Sequence n) := (List.finRange (n+1)).map representative

theorem words_length (n : Nat) : (words n).length = n+1 := by simp [words]

def optimum (n : Nat) (allowed : Nat → Bool) : Option (Sequence n) :=
  ((words n).filter fun w => allowed (gcCount w)).minOn? longestRun

private theorem mem_optimum_pool {allowed : Nat → Bool} {v : Sequence n}
    (mem : v ∈ (words n).filter fun w => allowed (gcCount w)) :
    allowed (gcCount v) = true ∧ UniqueDesigns v (SecondaryStructure.empty n) := by
  obtain ⟨pool, h⟩ := List.mem_filter.mp mem
  obtain ⟨g, _, rfl⟩ := List.mem_map.mp pool
  exact ⟨h, (representative_optimal g).1.2⟩

private theorem representative_mem {allowed : Nat → Bool} {w : Sequence n}
    (valid : allowed (gcCount w) = true) :
    representative (⟨gcCount w, by have := gc_le w; omega⟩ : Fin (n+1)) ∈
      (words n).filter (fun w => allowed (gcCount w)) := by
  let g : Fin (n+1) := ⟨gcCount w, by have := gc_le w; omega⟩
  apply List.mem_filter.mpr
  refine ⟨List.mem_map.mpr ⟨g, List.mem_finRange _, rfl⟩, ?_⟩
  rw [(representative_optimal g).1.1]
  exact valid

theorem optimum_spec {allowed : Nat → Bool} {v : Sequence n}
    (picked : optimum n allowed = some v) :
    (allowed (gcCount v) = true ∧ UniqueDesigns v (SecondaryStructure.empty n)) ∧
      ∀ w : Sequence n, allowed (gcCount w) = true → UniqueDesigns w (SecondaryStructure.empty n) →
        longestRun v ≤ longestRun w := by
  have eq := List.minOn_eq_of_minOn?_eq_some picked
  refine ⟨mem_optimum_pool ?_, ?_⟩
  · rw [← eq]
    exact List.minOn_mem
  · intro w gc unique
    let g : Fin (n+1) := ⟨gcCount w, by have := gc_le w; omega⟩
    rw [← eq]
    exact (List.apply_minOn_le_of_mem (representative_mem gc)).trans
      ((representative_optimal g).2 w rfl unique)

theorem optimum_none_iff (n : Nat) (allowed : Nat → Bool) :
    optimum n allowed = none ↔ bestDesign (SecondaryStructure.empty n) allowed = none := by
  rw [bestDesign_none_iff]
  have no : optimum n allowed = none ↔
      ¬ ∃ w, w ∈ (words n).filter (fun w => allowed (gcCount w)) := by
    unfold optimum
    cases (words n).filter _ <;> simp [List.minOn?_cons_eq_some_minOn]
  rw [no]
  apply not_congr
  constructor
  · rintro ⟨w, hw⟩
    exact ⟨w, mem_optimum_pool hw⟩
  · rintro ⟨w, gc, _⟩
    exact ⟨_, representative_mem gc⟩

theorem optimum_value (n : Nat) (allowed : Nat → Bool) :
    (optimum n allowed).map longestRun = (bestDesign (SecondaryStructure.empty n) allowed).map longestRun := by
  cases h : optimum n allowed with
  | none => rw [(optimum_none_iff n allowed).mp h]
  | some v =>
    cases h' : bestDesign (SecondaryStructure.empty n) allowed with
    | none => have := (optimum_none_iff n allowed).mpr h'; simp_all
    | some w =>
      have A := optimum_spec h
      have B := bestDesign_optimal h'
      exact congrArg some (Nat.le_antisymm (A.2 w B.1.1 B.1.2) (B.2 v A.1.1 A.1.2))

#print axioms majority_le
#print axioms representative_run_eq
#print axioms representative_optimal
#print axioms optimum_value
end RNA.Balanced.PairFree
