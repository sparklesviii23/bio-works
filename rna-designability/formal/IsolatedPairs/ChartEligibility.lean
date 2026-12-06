import IsolatedPairs.FaceTiles
import IsolatedPairs.PrefixChart
open RNA RepeatWall FaceTiles
namespace ChartEligibility

-- b is the width of the exterior left context (0 or 9), and t is the
-- central hairpin width (0 or 4). e is the first site after all shells.
def Layout (b r t e x y : Nat) : Prop :=
  (b=9 ∧ ((x=0 ∧ y=2) ∨ (x=3 ∧ y=e+1) ∨ (x=5 ∧ y=e) ∨ (x=6 ∧ y=8) ∨
    (x=e+2 ∧ y=e+4))) ∨ (t=4 ∧ x=b+5*r ∧ y=x+3) ∨
  ∃ j < r, (x=b+5*j ∧ y+3*j+1=e) ∨ (x=b+5*j+1 ∧ y+3*j+3=e) ∨
    (x=b+5*j+2 ∧ y=b+5*j+4)

def HasLayout (T : SecondaryStructure n) (b r t : Nat) :=
  ∀ a : Arc n, a ∈ T.arcs ↔ Layout b r t (b+8*r+t) a.left.val a.right.val

private theorem move {T : SecondaryStructure n} (w : At T x y) (left : x = u) (right : y = v) :
    At T u v := left ▸ right ▸ w

def Eligible (T : SecondaryStructure n) := MotifFree T ∧ ∃ a : Arc n, IsMaximalHelixRun T a 1

private theorem isolated {T : SecondaryStructure n} (w : At T x (x+2))
    (noOut : ∀ a ∈ T.arcs, ¬ (a.left.val+1=x ∧ a.right.val=x+3)) :
    ∃ a, IsMaximalHelixRun T a 1 := by
  obtain ⟨a,hl,hr⟩ := w
  refine ⟨a.val,by decide,a.property,?_,?_,?_⟩
  · rintro ⟨q,hq,h⟩
    have eq := noOut q hq
    unfold Arc.Stacked Arc.StackOffset at h
    omega
  · intro j
    refine ⟨a.val,a.property,?_⟩
    unfold Arc.StackOffset
    omega
  · rintro ⟨q,_,h⟩
    unfold Arc.StackOffset at h
    have ord := q.ordered
    omega

theorem eligible (T : SecondaryStructure n) (b r t : Nat)
    (base : b=0 ∨ b=9) (tip : t=0 ∨ t=4) (rep : 2 ≤ r)
    (size : n = (if b=0 then 0 else 5)+b+8*r+t) (spec : HasLayout T b r t) : Eligible T := by
  let e := b+8*r+t
  have E : e = b+8*r+t := rfl
  have terminal : (b=0 ∧ n=e) ∨ (b=9 ∧ n=e+5) := by split_ifs at size <;> omega
  have atSite {x y : Nat} (h : Layout b r t e x y) : At T x y := by
    have bounds : x < y ∧ y < n := by
      rcases h with ⟨_,h|h|h|h|h⟩|h|⟨j,hj,h|h|h⟩ <;> omega
    let a : Arc n := ⟨⟨x,by omega⟩,⟨y,bounds.2⟩,bounds.1⟩
    exact ⟨⟨a,(spec a).mpr h⟩,rfl,rfl⟩
  have shellO (j) (hj : j<r) : At T (b+5*j) (e-3*j-1) := by
    apply atSite; right; right; exact ⟨j,hj,.inl ⟨rfl,by omega⟩⟩
  have shellI (j) (hj : j<r) : At T (b+5*j+1) (e-3*j-3) := by
    apply atSite; right; right; exact ⟨j,hj,.inr (.inl ⟨rfl,by omega⟩)⟩
  have leaf (j) (hj : j<r) : At T (b+5*j+2) (b+5*j+4) := by
    apply atSite; right; right; exact ⟨j,hj,.inr (.inr ⟨rfl,rfl⟩)⟩
  have heavy (h : t=4) : At T (b+5*r) (b+5*r+3) := atSite (.inr (.inl ⟨h,rfl,rfl⟩))
  have fixed (hb : b=9) : At T 0 2 ∧ At T 3 (e+1) ∧ At T 5 e ∧ At T 6 8 ∧ At T (e+2) (e+4) := by
    refine ⟨?_,?_,?_,?_,?_⟩
    all_goals apply atSite; left; exact ⟨hb,by omega⟩
  constructor
  · apply motifFree
    intro face
    cases face with
    | none =>
      change Plan T 0 n true
      rcases terminal with ⟨hb,hn⟩|⟨hb,hn⟩
      · apply Plan.unary 0 (n-1) (move (shellO 0 (by omega)) (by omega) (by omega))
        · omega
        · omega
      · obtain ⟨one,two,_,_,last⟩ := fixed hb
        exact Plan.ternary 2 (e+1) rfl one two (move last (by omega) (by omega))
    | some a =>
      change Plan T (a.val.left.val+1) a.val.right.val false
      rcases (spec a.val).mp a.property with ⟨hb,hf⟩|hh|⟨j,hj,hs⟩
      · obtain ⟨_,_,inner,light,_⟩ := fixed hb
        rcases hf with h|h|h|h|h
        · exact Plan.short (by omega)
        · exact Plan.unary 5 e inner (by omega) (by omega)
        · apply Plan.binary 8 (move light (by omega) rfl)
          exact move (shellO 0 (by omega)) (by omega) (by omega)
        · exact Plan.short (by omega)
        · exact Plan.short (by omega)
      · exact Plan.short (by omega)
      · rcases hs with ho|hi|hl
        · exact Plan.unary _ _ (shellI j hj) (by dsimp [e]; omega) (by dsimp [e]; omega)
        · by_cases more : j+1<r
          · apply Plan.binary (b+5*j+4) (move (leaf j hj) (by omega) rfl)
            exact move (shellO (j+1) more) (by omega) (by dsimp [e]; omega)
          · rcases tip with empty|full
            · exact Plan.unary _ _ (leaf j hj) (by omega) (by omega)
            · apply Plan.binary (b+5*j+4) (move (leaf j hj) (by omega) rfl)
              exact move (heavy full) (by omega) (by omega)
        · exact Plan.short (by omega)
  · rcases base with hb|hb
    · apply isolated (x := 2) (move (leaf 0 (by omega)) (by omega) (by omega))
      intro a ha
      rcases (spec a).mp ha with h|h|⟨j,hj,h|h|h⟩ <;> omega
    · apply isolated (fixed hb).1
      intro a ha; omega

theorem full (r : Nat) (hr : 2 ≤ r) : Eligible (target r) := by
  apply eligible _ 9 r 4 (by decide) (by decide) hr (by norm_num [width] <;> omega)
  intro a
  rw [mem_target]
  unfold location Layout
  constructor
  · rintro (h|h|h|h|h|h|⟨j,hj,h⟩)
    · left; omega
    · left; omega
    · left; omega
    · left; omega
    · left; omega
    · right; left; omega
    · right; right; exact ⟨j,hj,by omega⟩
  · rintro (h|h|⟨j,hj,h⟩)
    · omega
    · omega
    · right; right; right; right; right; right; exact ⟨j,hj,by omega⟩

theorem prefixChart (r : Nat) (hr : 2 ≤ r) : Eligible (PrefixChart.T r) := by
  apply eligible _ 9 r 0 (by decide) (by decide) hr (by norm_num <;> omega)
  intro a
  rw [PrefixChart.mem_chart]
  unfold PrefixChart.Shape Layout
  constructor
  · rintro (h|h|h|h|h|⟨j,hj,h⟩)
    · left; omega
    · left; omega
    · left; omega
    · left; omega
    · left; omega
    · right; right; exact ⟨j,hj,by omega⟩
  · rintro (h|h|⟨j,hj,h⟩)
    · omega
    · omega
    · right; right; right; right; right; exact ⟨j,hj,by omega⟩

theorem suffixChart (r : Nat) (hr : 2 ≤ r) : Eligible (SuffixChart.T r) := by
  apply eligible _ 0 r 4 (by decide) (by decide) hr (by norm_num <;> omega)
  intro a
  rw [SuffixChart.mem_chart]
  unfold SuffixChart.Shape Layout
  constructor
  · rintro (h|⟨j,hj,h⟩)
    · right; left; omega
    · right; right; exact ⟨j,hj,by omega⟩
  · rintro (h|h|⟨j,hj,h⟩)
    · omega
    · omega
    · right; exact ⟨j,hj,by omega⟩

#print axioms full
#print axioms prefixChart
#print axioms suffixChart
end ChartEligibility
