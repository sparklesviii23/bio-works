import IsolatedPairs.RegularFold
import RNA.StructureTransport
import Mathlib.Algebra.BigOperators.Ring.Finset
open RNA RegularFold

namespace WalkMatching

variable {n q : Nat} {G : List (Edge q)} {s : Int}

/-- A walk indexed by its emitted positions, allowing epsilon edges as
positions that never participate in a pair. -/
structure Walk (G : List (Edge q)) (n : Nat) where
  vertex : Nat → Fin q
  edge : Fin n → Edge q
  prefixCharge : Nat → Int
  mem : ∀ i, edge i ∈ G
  src : ∀ i, (edge i).src = vertex i.val
  dst : ∀ i, (edge i).dst = vertex (i.val + 1)
  charge : ∀ i, (edge i).charge = prefixCharge (i.val + 1) - prefixCharge i.val

def Oriented (W : Walk G n) (a : Arc n) : Prop :=
  (W.edge a.left).mark = 1 ∧ (W.edge a.right).mark = 2

/-- Every noncrossing matching of compatible positions contributes a fold on
the actual walk. At flag zero, its arcs and unused sites match the marks. -/
theorem realizes (W : Walk G n) (R : SecondaryStructure n)
    (compatible : ∀ a ∈ R.arcs, fits (W.edge a.left) (W.edge a.right))
    (hi : Nat) (hn : hi ≤ n) (lo : Nat) (hl : lo ≤ hi)
    (P : Finset (Arc n)) (sub : P ⊆ R.arcs)
    (inside : ∀ a ∈ P, lo ≤ a.left.val ∧ a.right.val < hi) :
    ∃ b : Bool, Fold G s (W.vertex lo) (W.vertex hi)
        (s * (P.card : Int) + W.prefixCharge hi - W.prefixCharge lo, b) ∧
      (b = false →
        (∀ a ∈ P, Oriented W a) ∧
        ∀ j : Fin n, lo ≤ j.val → j.val < hi →
          (∀ a ∈ P, ¬ a.Incident j) → (W.edge j).mark = 0) := by
  classical
  induction hi using Nat.strong_induction_on generalizing lo P with
  | h hi ih =>
    by_cases empty : lo = hi
    · subst lo
      have hP : P = ∅ := Finset.eq_empty_iff_forall_notMem.mpr fun a ha => by
        have h := inside a ha
        have o := a.ordered
        omega
      refine ⟨false, ?_, ?_⟩
      · simpa [hP] using Fold.empty (G := G) (scale := s) (W.vertex hi)
      · simp only [hP, Finset.notMem_empty, false_implies, implies_true, true_and]
        intro _ j jl jh
        omega
    · let j : Fin n := ⟨hi - 1, by omega⟩
      have finish : j.val + 1 = hi := by simp [j]; omega
      by_cases paired : ∃ a ∈ P, a.right = j
      · obtain ⟨a, ha, he⟩ := paired
        let Q := P.erase a
        let L := Q.filter (fun b => b.right < a.left)
        let I := Q.filter (fun b => ¬ b.right < a.left)
        have qmem {b : Arc n} (hb : b ∈ Q) := Finset.mem_erase.mp hb
        have leftIn : ∀ b ∈ L, lo ≤ b.left.val ∧ b.right.val < a.left.val :=
          fun b hb => ⟨(inside b (qmem (Finset.mem_filter.mp hb).1).2).1,
            (Finset.mem_filter.mp hb).2⟩
        have innerIn : ∀ b ∈ I, a.left.val + 1 ≤ b.left.val ∧ b.right.val < j.val := by
          intro b hb
          obtain ⟨hq, hr⟩ := Finset.mem_filter.mp hb
          obtain ⟨diff, bp⟩ := qmem hq
          have dis : ¬ b.ShareEndpoint a := fun h => diff (R.isPartialMatching (sub bp) (sub ha) h)
          have leftNe : b.left ≠ a.left := fun h => dis ⟨_, .inl rfl, .inl h⟩
          have midNe : b.right ≠ a.left := fun h => dis ⟨_, .inr rfl, .inl h⟩
          have rightNe : b.right ≠ j := fun h => dis ⟨_, .inr rfl, .inr (h.trans he.symm)⟩
          have high := (inside b bp).2
          have br : b.right.val < j.val := by omega
          have bl : a.left < b.left := by
            by_contra hn
            have nc := R.isNoncrossing (sub bp) (sub ha)
            exact nc (.inl ⟨lt_of_le_of_ne (le_of_not_gt hn) leftNe,
              lt_of_le_of_ne (le_of_not_gt hr) midNe.symm, by rw [he]; exact br⟩)
          exact ⟨by omega, br⟩
        have al := (inside a ha).1
        have ar := (inside a ha).2
        have order := a.ordered
        obtain ⟨bL, foldL, marksL⟩ := ih a.left.val (by omega) (by omega) lo al L
          (fun b hb => sub (qmem (Finset.mem_filter.mp hb).1).2) leftIn
        obtain ⟨bI, foldI, marksI⟩ := ih j.val (by omega) (by omega) (a.left.val + 1)
          (by omega) I (fun b hb => sub (qmem (Finset.mem_filter.mp hb).1).2) innerIn
        let da := W.edge a.left
        let dj := W.edge j
        have pairFits : fits da dj := by simpa [da, dj, ← he] using compatible a (sub ha)
        rw [← W.dst a.left, ← W.src j] at foldI
        have pair := Fold.pair da dj (W.mem a.left) (W.mem j) pairFits foldI
        change Fold G s (W.edge a.left).src (W.edge j).dst _ at pair
        rw [W.src a.left, W.dst j, finish] at pair
        have folded := Fold.cat foldL pair
        have cardSplit : L.card + I.card + 1 = P.card := by
          have h := Finset.sum_filter_add_sum_filter_not Q (fun b => b.right < a.left) (fun _ => (1 : Nat))
          have h : L.card + I.card = Q.card := by simpa [L, I] using h
          have hq : Q.card = P.card - 1 := Finset.card_erase_of_mem ha
          have hpos := Finset.card_pos.mpr ⟨a, ha⟩
          omega
        have score : s * (L.card : Int) + W.prefixCharge a.left.val - W.prefixCharge lo +
            ((s + da.charge + dj.charge) +
              (s * (I.card : Int) + W.prefixCharge j.val - W.prefixCharge (a.left.val + 1))) =
            s * (P.card : Int) + W.prefixCharge hi - W.prefixCharge lo := by
          have hcast : (L.card : Int) + (I.card : Int) + 1 = P.card := by exact_mod_cast cardSplit
          have hcount := congrArg (s * ·) hcast
          simp only [mul_add, mul_one] at hcount
          rw [show da.charge = _ from W.charge a.left, show dj.charge = _ from W.charge j, finish]
          omega
        refine ⟨bL || (take s da dj).2 || bI, ?_, ?_⟩
        · change Fold G s (W.vertex lo) (W.vertex hi)
            (_, bL || ((take s da dj).2 || bI))
            at folded
          rw [← Bool.or_assoc] at folded
          simpa only [add, take, score, Bool.or_assoc] using folded
        · intro bm
          have bparts : bL = false ∧ (take s da dj).2 = false ∧ bI = false := by
            simpa only [Bool.or_assoc, Bool.or_eq_false_iff] using bm
          have chosen : Oriented W a := by
            have h := bparts.2.1
            simp only [take, decide_eq_false_iff_not, not_or, not_ne_iff] at h
            simpa [Oriented, da, dj, he] using h
          refine ⟨?_, ?_⟩
          · intro b hb
            by_cases h : b = a
            · simpa [h] using chosen
            · have hq : b ∈ Q := Finset.mem_erase.mpr ⟨h,hb⟩
              by_cases hr : b.right < a.left
              · exact (marksL bparts.1).1 b (Finset.mem_filter.mpr ⟨hq,hr⟩)
              · exact (marksI bparts.2.2).1 b (Finset.mem_filter.mpr ⟨hq,hr⟩)
          · intro k low high uncovered
            have notLeft : k ≠ a.left := fun h => uncovered a ha (.inl h)
            have notRight : k ≠ j := fun h => uncovered a ha (.inr (h.trans he.symm))
            by_cases before : k.val < a.left.val
            · exact (marksL bparts.1).2 k low before
                (fun b hb => uncovered b (qmem (Finset.mem_filter.mp hb).1).2)
            · exact (marksI bparts.2.2).2 k (by omega) (by omega)
                (fun b hb => uncovered b (qmem (Finset.mem_filter.mp hb).1).2)
      · have rest : ∀ a ∈ P, lo ≤ a.left.val ∧ a.right.val < j.val := by
          intro a ha
          have h := inside a ha
          have neq : a.right ≠ j := fun e => paired ⟨a,ha,e⟩
          exact ⟨h.1, by omega⟩
        obtain ⟨b, fold, marks⟩ := ih j.val (by omega) (by omega) lo (by omega) P sub rest
        let edge := W.edge j
        have single := Fold.unpaired (G := G) (scale := s) edge (W.mem j)
        change Fold G s (W.edge j).src (W.edge j).dst _ at single
        rw [W.src j, W.dst j, finish] at single
        have score : s * (P.card : Int) + W.prefixCharge j.val - W.prefixCharge lo +
            edge.charge = s * (P.card : Int) + W.prefixCharge hi - W.prefixCharge lo := by
          rw [show edge.charge = _ from W.charge j, finish]
          omega
        refine ⟨b || (skip edge).2, ?_, ?_⟩
        · simpa only [add, skip, score] using Fold.cat fold single
        · intro bm
          obtain ⟨hb, hj⟩ := Bool.or_eq_false_iff.mp bm
          refine ⟨(marks hb).1, ?_⟩
          intro k low high uncovered
          by_cases eq : k = j
          · simpa [skip, edge, eq] using hj
          · exact (marks hb).2 k low (by omega) uncovered

/-- Once earlier right endpoints agree, the same opening sites and the
noncrossing condition force the same partner at the next closing site. -/
private theorem nextPartner {R T : SecondaryStructure n}
    (opens : ∀ a ∈ R.arcs, ∃ b ∈ T.arcs, b.left = a.left)
    {a b : Arc n} (ha : a ∈ R.arcs) (hb : b ∈ T.arcs) (right : a.right = b.right)
    (earlier : ∀ c ∈ T.arcs, c.right < b.right → c ∈ R.arcs) :
    b.left ≤ a.left → a = b := by
  intro le
  by_cases eq : a.left = b.left
  · exact Arc.ext eq right
  have bBefore : b.left < a.left := lt_of_le_of_ne le (Ne.symm eq)
  obtain ⟨c,hc,left⟩ := opens a ha
  have d : c ≠ b := fun h => eq (left.symm.trans (congrArg Arc.left h))
  have distinct : c.right ≠ b.right := fun h =>
    d (T.isPartialMatching hc hb ⟨_, .inr rfl, .inr h⟩)
  have short : c.right < b.right := by
    by_contra hn
    have crosses : b.Crosses c := .inl ⟨by rwa [left], by
      rw [left, ← right]
      exact a.ordered, lt_of_le_of_ne (le_of_not_gt hn) distinct.symm⟩
    exact T.isNoncrossing hb hc crosses
  have inR := earlier c hc short
  have same := R.isPartialMatching inR ha ⟨_, .inl rfl, .inl left⟩
  exact False.elim ((ne_of_lt short) ((congrArg Arc.right same).trans right))

/-- The opening and closing marks determine all arcs. -/
theorem eq_of_marks (W : Walk G n) (R T : SecondaryStructure n)
    (rArc : ∀ a ∈ R.arcs, Oriented W a)
    (tArc : ∀ a ∈ T.arcs, Oriented W a)
    (rDot : ∀ i, (∀ a ∈ R.arcs, ¬ a.Incident i) → (W.edge i).mark = 0)
    (tDot : ∀ i, (∀ a ∈ T.arcs, ¬ a.Incident i) → (W.edge i).mark = 0) : R = T := by
  classical
  have partners (A B : SecondaryStructure n)
      (aArc : ∀ a ∈ A.arcs, Oriented W a)
      (bArc : ∀ a ∈ B.arcs, Oriented W a)
      (bDot : ∀ i, (∀ a ∈ B.arcs, ¬ a.Incident i) → (W.edge i).mark = 0) :
      ∀ a ∈ A.arcs,
        (∃ b ∈ B.arcs, b.left = a.left) ∧ (∃ b ∈ B.arcs, b.right = a.right) := by
    intro a ha
    have marked (i : Fin n) (m : Nat) (hm : m ≠ 0) (mAt : (W.edge i).mark = m) :
        ∃ b ∈ B.arcs, b.Incident i := by
      by_contra! h
      exact hm (mAt.symm.trans (bDot i h))
    obtain ⟨b,hb,hbEnd⟩ := marked a.left 1 (by decide) (aArc a ha).1
    obtain ⟨c,hc,hcEnd⟩ := marked a.right 2 (by decide) (aArc a ha).2
    refine ⟨⟨b,hb,?_⟩,⟨c,hc,?_⟩⟩
    · rcases hbEnd with l | r
      · exact l.symm
      · have wrong := (bArc b hb).2
        rw [← r, (aArc a ha).1] at wrong
        contradiction
    · rcases hcEnd with l | r
      · have wrong := (bArc c hc).1
        rw [← l, (aArc a ha).2] at wrong
        contradiction
      · exact r.symm
  have rt := partners R T rArc tArc tDot
  have tr := partners T R tArc rArc rDot
  have both (k : Nat) :
      (∀ a ∈ R.arcs, a.right.val = k → a ∈ T.arcs) ∧
      (∀ b ∈ T.arcs, b.right.val = k → b ∈ R.arcs) := by
    induction k using Nat.strong_induction_on with
    | h k ih =>
      have same {a b : Arc n} (ha : a ∈ R.arcs) (hb : b ∈ T.arcs)
          (right : a.right = b.right) (kAt : a.right.val = k) : a = b := by
        rcases le_total b.left a.left with le | le
        · refine nextPartner (fun a h => (rt a h).1) ha hb right (fun c hc low => ?_) le
          have lt : c.right.val < k := by
            change c.right.val < b.right.val at low
            rw [← right, kAt] at low
            exact low
          exact (ih _ lt).2 c hc rfl
        · symm
          refine nextPartner (fun b h => (tr b h).1) hb ha right.symm (fun c hc low => ?_) le
          have lt : c.right.val < k := by
            change c.right.val < a.right.val at low
            simpa only [kAt] using low
          exact (ih _ lt).1 c hc rfl
      constructor
      · intro a ha ka
        obtain ⟨b,hb,h⟩ := (rt a ha).2
        rwa [same ha hb h.symm ka]
      · intro b hb kb
        obtain ⟨a,ha,h⟩ := (tr b hb).2
        rwa [← same ha hb h (by simpa [h] using kb)]
  exact SecondaryStructure.ext (Finset.ext fun a => ⟨fun h => (both _).1 a h rfl,
    fun h => (both _).2 a h rfl⟩)

/-- A zero endpoint cap certifies a design on the actual backbone after
mapping its sites to the walk. Epsilon positions can remain outside the
embedding. -/
theorem designs {m : Nat} (W : Walk G n) (e : Fin m ↪o Fin n)
    (w : Sequence m) (T : SecondaryStructure m)
    (compatible : ∀ a : Arc m, Compatible (w a.left) (w a.right) →
      fits (W.edge (e a.left)) (W.edge (e a.right)))
    (targetFits : StructureCompatible w T)
    (tArc : ∀ a ∈ (T.mapOrderEmbedding e).arcs, Oriented W a)
    (tDot : ∀ i, (∀ a ∈ (T.mapOrderEmbedding e).arcs, ¬ a.Incident i) →
      (W.edge i).mark = 0)
    (balance : s * (pairCount T : Int) + W.prefixCharge n - W.prefixCharge 0 = 0)
    (positive : 0 < s)
    (cap : ∀ {v : V}, Fold G s (W.vertex 0) (W.vertex n) v → v.1 < 0 ∨ v = (0,false)) :
    UniqueDesigns w T := by
  refine ⟨targetFits, ?_⟩
  intro R fit diff
  let R' := R.mapOrderEmbedding e
  have fit' (a) (ha : a ∈ R'.arcs) : fits (W.edge a.left) (W.edge a.right) := by
    obtain ⟨b,hb,rfl⟩ := (SecondaryStructure.mem_mapOrderEmbedding_iff e R a).mp ha
    exact compatible b (fit b hb)
  obtain ⟨b,fold,marks⟩ := realizes (s := s) W R' fit' n (by omega) 0 (by omega)
    R'.arcs (fun _ h => h) (fun a _ => ⟨Nat.zero_le _, a.right.isLt⟩)
  have size : R'.arcs.card = pairCount R := SecondaryStructure.pairCount_mapOrderEmbedding e R
  have bound := cap fold
  by_contra! h
  have ge' : (pairCount T : Int) ≤ pairCount R := by exact_mod_cast h
  have wide := mul_le_mul_of_nonneg_left ge' (le_of_lt positive)
  rcases bound with bad | good
  · simp only [size] at bad
    omega
  · have off : b = false := congrArg Prod.snd good
    have eq := eq_of_marks W R' (T.mapOrderEmbedding e) (marks off).1 tArc
      (fun i open_ => (marks off).2 i (Nat.zero_le _) i.isLt open_) tDot
    exact diff (SecondaryStructure.mapOrderEmbedding_injective e eq)

#print axioms designs
#print axioms realizes
#print axioms eq_of_marks
end WalkMatching
