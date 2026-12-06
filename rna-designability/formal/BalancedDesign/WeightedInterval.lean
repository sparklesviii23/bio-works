import RNA.Structure
import Mathlib.Tactic
namespace RNA.Balanced.Weighted

variable {n : Nat}
abbrev Matrix := Array (Array Nat)
abbrev Rule := Nat → Nat → Bool
abbrev Cost := Nat → Nat → Nat

def value (D : Matrix) (lo hi : Nat) := (D[hi]?.getD #[])[lo]?.getD 0

def splitValue (ok : Rule) (cost : Cost) (D : Matrix) (lo j k : Nat) :=
  if lo ≤ k ∧ ok k j = true then value D lo k + value D (k+1) j + cost k j else 0

def step (ok : Rule) (cost : Cost) (D : Matrix) (lo j : Nat) :=
  max (value D lo j) ((Finset.range j).sup (splitValue ok cost D lo j))

/-- Column j contains entries for all half-open intervals [i,j). -/
def columns (ok : Rule) (cost : Cost) : Nat → Matrix
  | 0 => #[#[0]]
  | j+1 =>
    let prev := columns ok cost j
    prev.push (Array.ofFn fun i : Fin (j+2) =>
      if i.val ≤ j then step ok cost prev i.val j else 0)

def score (cost : Cost) (P : Finset (Arc n)) :=
  ∑ a ∈ P, cost a.left.val a.right.val

structure Legal (ok : Rule) (lo hi : Nat) (P : Finset (Arc n)) : Prop where
  matching : IsPartialMatching P
  planar : IsNoncrossing P
  region : ∀ a ∈ P, lo ≤ a.left.val ∧ a.right.val < hi ∧ ok a.left.val a.right.val = true

def Best (n : Nat) (ok : Rule) (cost : Cost) (lo hi v : Nat) :=
  (∀ P : Finset (Arc n), Legal ok lo hi P → score cost P ≤ v) ∧
  ∃ P : Finset (Arc n), Legal ok lo hi P ∧ score cost P = v

private theorem emptyLegal (ok : Rule) (lo hi : Nat) : Legal (n := n) ok lo hi ∅ :=
  ⟨by simp [IsPartialMatching], by simp [IsNoncrossing], by simp⟩

private theorem diagonal (ok : Rule) (cost : Cost) (j : Nat) : Best n ok cost j j 0 := by
  refine ⟨?_, ∅,emptyLegal _ _ _,by simp [score]⟩
  intro P hp
  have eq : P = ∅ := by
    apply Finset.eq_empty_iff_forall_notMem.mpr
    intro a ha
    obtain ⟨l,r,_⟩ := hp.region a ha
    have := a.ordered
    omega
  simp [eq,score]

/-- At the final paired endpoint all remaining arcs are strictly before the
opening or strictly inside the terminal pair. Both parts inherit validity. -/
private theorem divide {ok : Rule} {lo j : Nat} {P : Finset (Arc n)}
    (hp : Legal ok lo (j+1) P) {a : Arc n} (ha : a ∈ P) (endAt : a.right.val = j) :
    ∃ L R : Finset (Arc n), Legal ok lo a.left.val L ∧ Legal ok (a.left.val+1) j R ∧
      P = insert a (L ∪ R) ∧ a ∉ L ∪ R ∧ Disjoint L R := by
  let L := P.filter fun b => b.right < a.left
  let R := P.filter fun b => a.left < b.left ∧ b.right < a.right
  have left (b : Arc n) : b ∈ L ↔ b ∈ P ∧ b.right < a.left := Finset.mem_filter
  have right (b : Arc n) : b ∈ R ↔ b ∈ P ∧ a.left < b.left ∧ b.right < a.right := Finset.mem_filter
  have inherit (Q : Finset (Arc n)) (sub : Q ⊆ P) :
      IsPartialMatching Q ∧ IsNoncrossing Q :=
    ⟨fun {_} ha {_} hb => hp.matching (sub ha) (sub hb), fun {_} ha {_} hb => hp.planar (sub ha) (sub hb)⟩
  obtain ⟨lm,lp⟩ := inherit L (Finset.filter_subset _ _)
  obtain ⟨rm,rp⟩ := inherit R (Finset.filter_subset _ _)
  refine ⟨L,R,⟨lm,lp,?_⟩,⟨rm,rp,?_⟩,?_,?_,?_⟩
  · intro b hb
    obtain ⟨h,inL⟩ := (left b).mp hb
    exact ⟨(hp.region b h).1,inL,(hp.region b h).2.2⟩
  · intro b hb
    obtain ⟨h,ll,rr⟩ := (right b).mp hb
    exact ⟨ll, endAt ▸ rr, (hp.region b h).2.2⟩
  · ext b
    simp only [Finset.mem_insert, Finset.mem_union, left, right]
    constructor
    · intro hb
      by_cases eq : b = a
      · exact Or.inl eq
      right
      by_cases l : b.right < a.left
      · exact Or.inl ⟨hb,l⟩
      right
      have sep := fun hshare => eq (hp.matching hb ha hshare)
      have ll : b.left ≠ a.left := fun h => sep ⟨_,b.incident_left, Or.inl h⟩
      have rl : b.right ≠ a.left := fun h => sep ⟨_,b.incident_right, Or.inl h⟩
      have rr : b.right ≠ a.right := fun h => sep ⟨_,b.incident_right, Or.inr h⟩
      have cross := hp.planar hb ha
      unfold Arc.Crosses at cross
      have bound := (hp.region b hb).2.1
      exact ⟨hb,by omega,by omega⟩
    · rintro (rfl | ⟨h,_⟩ | ⟨h,_⟩) <;> assumption
  · simp only [Finset.mem_union, left, right]; have := a.ordered; omega
  · apply Finset.disjoint_left.mpr
    intro b hb hr
    have := ((left b).mp hb).2
    have := ((right b).mp hr).2.1
    have := b.ordered
    omega

private theorem combine {ok : Rule} {lo : Nat} (a : Arc n) (hl : lo ≤ a.left.val)
    (allowed : ok a.left.val a.right.val = true) {L R : Finset (Arc n)}
    (hL : Legal ok lo a.left.val L) (hR : Legal ok (a.left.val+1) a.right.val R) :
    Legal ok lo (a.right.val+1) (insert a (L ∪ R)) ∧ a ∉ L ∪ R ∧ Disjoint L R := by
  have left (b : Arc n) (h : b ∈ L) := hL.region b h
  have right (b : Arc n) (h : b ∈ R) := hR.region b h
  have ao := a.ordered
  have places (b : Arc n) (h : b ∈ insert a (L ∪ R)) :
      b = a ∨ (b ∈ L ∧ b.right < a.left) ∨
        (b ∈ R ∧ a.left < b.left ∧ b.right < a.right) := by
    rcases Finset.mem_insert.mp h with eq | hu
    · exact Or.inl eq
    rcases Finset.mem_union.mp hu with l | r
    · exact Or.inr (Or.inl ⟨l,(left _ l).2.1⟩)
    · exact Or.inr (Or.inr ⟨r,(right _ r).1,(right _ r).2.1⟩)
  refine ⟨⟨?_,?_,?_⟩,?_,?_⟩
  · intro b hb c hc share
    have bo := b.ordered
    have co := c.ordered
    rcases places b hb with rfl | ⟨bl,bl'⟩ | ⟨br,br',br''⟩ <;>
      rcases places c hc with eq | ⟨cl,cl'⟩ | ⟨cr,cr',cr''⟩
    all_goals first | exact eq.symm | exact hL.matching bl cl share | exact hR.matching br cr share | skip
    all_goals obtain ⟨i,ib,ic⟩ := share
    all_goals unfold Arc.Incident at ib ic
    all_goals first | subst c; omega | omega
  · intro b hb c hc
    have bo := b.ordered
    have co := c.ordered
    rcases places b hb with rfl | ⟨bl,bl'⟩ | ⟨br,br',br''⟩ <;>
      rcases places c hc with eq | ⟨cl,cl'⟩ | ⟨cr,cr',cr''⟩
    all_goals first | exact hL.planar bl cl | exact hR.planar br cr | skip
    all_goals unfold Arc.Crosses
    all_goals first | subst c; omega | omega
  · intro b hb
    rcases places b hb with rfl | ⟨l,h⟩ | ⟨r,h,h'⟩
    · exact ⟨hl,by omega,allowed⟩
    · obtain ⟨u,_,v⟩ := left b l
      exact ⟨u,by omega,v⟩
    · exact ⟨by omega,by omega,(right b r).2.2⟩
  · intro ha
    rcases Finset.mem_union.mp ha with l | r
    · have := left a l; omega
    · have := right a r; omega
  · apply Finset.disjoint_left.mpr
    intro b bl br
    have := left b bl; have := right b br; have := b.ordered; omega

private theorem score_join (cost : Cost) {a : Arc n} {L R : Finset (Arc n)}
    (fresh : a ∉ L ∪ R) (apart : Disjoint L R) :
    score cost (insert a (L ∪ R)) = score cost L + score cost R + cost a.left.val a.right.val := by
  simp [score,Finset.sum_insert fresh, Finset.sum_union apart, Nat.add_comm]


private theorem bestStep (ok : Rule) (cost : Cost) {lo j : Nat} (hl : lo ≤ j) (hn : j < n)
    (D : Matrix) (old : ∀ l h, l ≤ h → h ≤ j → Best n ok cost l h (value D l h)) :
    Best n ok cost lo (j+1) (step ok cost D lo j) := by
  let f := splitValue ok cost D lo j
  let suf := (Finset.range j).sup f
  change _ ∧ ∃ P : Finset (Arc n), Legal ok lo (j+1) P ∧ score cost P = max (value D lo j) suf
  constructor
  · intro P hp
    by_cases paired : ∃ a ∈ P, a.right.val = j
    · obtain ⟨a,ha,ending⟩ := paired
      obtain ⟨L,R,hL,hR,eq,fresh,apart⟩ := divide hp ha ending
      obtain ⟨la,_,allowed⟩ := hp.region a ha
      have kj : a.left.val < j := ending ▸ a.ordered
      have Lbound := (old _ _ la (by omega)).1 _ hL
      have Rbound := (old _ _ (by omega : a.left.val+1 ≤ j) le_rfl).1 _ hR
      have lower : f a.left.val ≤ suf := Finset.le_sup (Finset.mem_range.mpr kj)
      have oks : ok a.left.val j = true := ending ▸ allowed
      simp only [f,splitValue, la, oks, and_self, ite_true] at lower
      rw [eq,score_join cost fresh apart,ending]
      change _ ≤ max _ suf
      omega
    · have hsmall : Legal ok lo j P := by
        refine ⟨hp.matching,hp.planar,?_⟩
        intro a ha
        obtain ⟨l,r,ok'⟩ := hp.region a ha
        have ne : a.right.val ≠ j := fun eq => paired ⟨a,ha,eq⟩
        exact ⟨l,by omega,ok'⟩
      exact ((old _ _ hl le_rfl).1 P hsmall).trans (le_max_left _ _)
  · by_cases useSkip : suf ≤ value D lo j
    · obtain ⟨P,hP,eq⟩ := (old _ _ hl le_rfl).2
      refine ⟨P,⟨hP.matching,hP.planar,?_⟩,eq.trans (max_eq_left useSkip).symm⟩
      intro a ha
      obtain ⟨l,r,h⟩ := hP.region a ha
      exact ⟨l,by omega,h⟩
    · have nonempty : (Finset.range j).Nonempty := by
        by_contra! h
        simp [suf,h] at useSkip
      obtain ⟨k,hk,hv⟩ := Finset.exists_mem_eq_sup _ nonempty f
      change suf = f k at hv
      have kj := Finset.mem_range.mp hk
      have admissible : lo ≤ k ∧ ok k j = true := by
        by_contra h
        have zero : f k = 0 := by simp [f,splitValue,h]
        omega
      obtain ⟨L,hL,vL⟩ := (old lo k admissible.1 (by omega)).2
      obtain ⟨R,hR,vR⟩ := (old (k+1) j (by omega) le_rfl).2
      let a : Arc n := ⟨⟨k,by omega⟩,⟨j,hn⟩,kj⟩
      obtain ⟨hP,fresh,apart⟩ := combine a admissible.1 admissible.2 hL hR
      refine ⟨_,hP,?_⟩
      rw [score_join cost fresh apart, vL, vR, max_eq_right (by omega), hv]
      exact (ite_eq_left admissible).symm

@[simp] private theorem columns_size (ok : Rule) (cost : Cost) (h : Nat) :
    (columns ok cost h).size = h+1 := by
  induction h with
  | zero => rfl
  | succ h ih => simp [columns,ih]

theorem columns_best (ok : Rule) (cost : Cost) (h : Nat) (hn : h ≤ n) :
    ∀ l j, l ≤ j → j ≤ h → Best n ok cost l j (value (columns ok cost h) l j) := by
  induction h with
  | zero =>
    intro l j hlj hj
    have := Nat.eq_zero_of_le_zero hj
    subst j
    have := Nat.eq_zero_of_le_zero hlj
    subst l
    exact diagonal ok cost 0
  | succ h ih =>
    intro l j hlj hj
    have old := ih (by omega)
    by_cases eq : j = h+1
    · subst j
      have pos : l < h+2 := by omega
      simp only [columns,value,Array.getElem?_push,columns_size,ite_true,Option.getD_some,
        Array.getElem?_ofFn,dite_eq_left pos] 
      by_cases le : l ≤ h
      · simpa only [ite_eq_left le,Option.getD_some] using bestStep ok cost le (by omega : h < n) _ old
      · have ll : l = h+1 := by omega
        subst l
        simpa only [ite_eq_right le,Option.getD_some] using (diagonal (n := n) ok cost (h+1))
    · have hj' : j ≤ h := by omega
      simpa only [columns,value,Array.getElem?_push,columns_size,ite_eq_right eq] using old l j hlj hj'

def optimum (n : Nat) (ok : Rule) (cost : Cost) := value (columns ok cost n) 0 n

theorem optimum_best (n : Nat) (ok : Rule) (cost : Cost) :
    Best n ok cost 0 n (optimum n ok cost) :=
  columns_best ok cost n le_rfl 0 n (Nat.zero_le _) le_rfl

#print axioms optimum_best
end RNA.Balanced.Weighted
