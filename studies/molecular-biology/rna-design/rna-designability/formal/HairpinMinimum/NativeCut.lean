import HairpinMinimum.NativeBottom
namespace RNA.Hairpin.Locality.NativeTop
/-- Compressed ranks of the sites carrying A or U. -/
abbrev cut (d : Nat) := d+3
abbrev size (d : Nat) := 4*d+4
def run (r : Nat) := (r+2)/3
def sign (d i : Nat) := if i < cut d then (if i=0 then 1 else i%2)
  else (d+run (i-cut d))%2

structure Perfect (n : Nat) where
  mate : Nat → Nat
  bound : ∀ i < n, mate i < n
  inv : ∀ i < n, mate (mate i) = i
  diff : ∀ i < n, mate i ≠ i
  inside : ∀ i j, i < j → j < mate i → mate i < n → i < mate j ∧ mate j < mate i

namespace Perfect
variable {n : Nat} (p : Perfect n)

theorem even_interval (l r : Nat) (lr : l ≤ r) (rn : r ≤ n)
    (closed : ∀ i, l ≤ i → i < r → l ≤ p.mate i ∧ p.mate i < r) : (r-l)%2=0 := by
  by_cases eq : l=r
  · simp [eq]
  have lt : l < r := by omega
  obtain ⟨hl,hr⟩ := closed l (by omega) lt
  have ne := p.diff l (by omega)
  have bh := p.bound l (by omega)
  have inner := even_interval (l+1) (p.mate l) (by omega) bh.le (by
    intro i a b
    have := p.inside l i (by omega) b bh
    omega)
  have rest := even_interval (p.mate l+1) r (by omega) rn (by
    intro i a b
    obtain ⟨x,y⟩ := closed i (by omega) b
    have iv := p.inv i (by omega)
    have ivl := p.inv l (by omega)
    by_contra! h
    have small : l < p.mate i ∧ p.mate i < p.mate l := by
      constructor
      · by_contra! z
        have e : p.mate i = l := by omega
        rw [e] at iv; omega
      · by_contra! z
        have e : p.mate i = p.mate l := by omega
        rw [e,ivl] at iv; omega
    have := p.inside l (p.mate i) small.1 small.2 bh
    omega)
  omega
termination_by r-l

theorem parity {i : Nat} (hi : i < n) (lt : i < p.mate i) : i%2 ≠ p.mate i%2 := by
  have b := p.bound i hi
  have := p.even_interval (i+1) (p.mate i) (by omega) b.le (by
    intro j h k
    have := p.inside i j (by omega) k b
    omega)
  omega
end Perfect

structure TopMatching (d : Nat) extends Perfect (size d) where
  opposite : ∀ i < size d, sign d i ≠ sign d (mate i)
  short : ∀ i, 2 ≤ i → i+1 < cut d → mate i ≠ i+1

namespace TopMatching
variable {d : Nat} (s : TopMatching d)

private theorem tail_impossible (i : Nat) (lo : 2 ≤ i) (ij : i < s.mate i)
    (hi : s.mate i < cut d) : False := by
  have n : s.mate i < size d := by unfold cut size at *; omega
  have no := s.short i lo (by omega)
  have inner := s.inside i (i+1) (by omega) (by omega) n
  have diff := s.diff (i+1) (by omega)
  have ilt : i+1 < s.mate (i+1) := by omega
  exact tail_impossible (i+1) (by omega) ilt (by omega)
termination_by s.mate i-i

theorem only_left {i : Nat} (ij : i < s.mate i) (hi : s.mate i < cut d) :
    i=1 ∧ s.mate i=2 := by
  have n : cut d ≤ size d := by unfold cut size; omega
  have low : i < 2 := by by_contra! h; exact s.tail_impossible _ h ij hi
  have col := s.opposite i (by omega)
  have par := s.toPerfect.parity (by omega : i < size d) ij
  by_cases z : i=0
  · subst i
    simp [sign,hi,cut] at col
    change 0%2 ≠ s.mate 0%2 at par
    omega
  have one : i=1 := by omega
  subst i
  refine ⟨rfl,?_⟩
  by_contra neq
  have inner := s.inside 1 2 (by omega) (by omega) (by omega)
  have ne := s.diff 2 (by omega)
  exact s.tail_impossible 2 (by omega) (by omega) (by omega)

private theorem crosses_reverse {i j : Nat} (ij : i < j) (jl : j < cut d)
    (ci : cut d ≤ s.mate i) (_cj : cut d ≤ s.mate j) : s.mate j < s.mate i :=
  (s.inside i j ij (by omega) (s.bound _ (by unfold cut size at *; omega))).2

private theorem run_bound {j} (h : j < size d) : run (j-cut d) ≤ d := by
  unfold cut size run at *; omega

/-- All spine sites cross: a wholly-left partner could only be index 1 or 2. -/
theorem spine_cross {i} (lo : 3 ≤ i) (hi : i < cut d) : cut d ≤ s.mate i := by
  by_contra! h
  have n : i < size d := by unfold cut size at *; omega
  have iv := s.inv i n
  have ne := s.diff i n
  rcases lt_or_gt_of_ne ne with a|a
  · have := s.only_left (i := s.mate i) (by omega) (by omega)
    omega
  · have := s.only_left a h
    omega

/-- If the left sites i,i+1 cross and have different letters, their
partners occupy strictly decreasing right runs. -/
private theorem drop_run {i} (pos : 0 < i) (hi : i+1 < cut d)
    (x : cut d ≤ s.mate i) (y : cut d ≤ s.mate (i+1)) :
    run (s.mate (i+1)-cut d) < run (s.mate i-cut d) := by
  have rev := s.crosses_reverse (by omega : i<i+1) hi x y
  have n : cut d ≤ size d := by unfold cut size; omega
  have a := s.opposite i (by omega)
  have b := s.opposite (i+1) (by omega)
  simp [sign,show i < cut d by omega,show i≠0 by omega,show ¬s.mate i < cut d by omega] at a
  simp [sign,hi,show ¬s.mate (i+1) < cut d by omega] at b
  unfold run at *
  omega

theorem hairpin : s.mate 1 = 2 := by
  by_contra bad
  have n : cut d ≤ size d := by unfold cut size; omega
  have cross (i) (lo : 1 ≤ i) (hi : i < cut d) : cut d ≤ s.mate i := by
    by_contra! h
    have ne := s.diff i (by omega)
    have iv := s.inv i (by omega)
    rcases lt_or_gt_of_ne ne with a|a
    · have h' := s.only_left (i := s.mate i) (by omega) (by omega)
      obtain ⟨eq,eq'⟩ := h'
      rw [eq] at eq'; contradiction
    · obtain ⟨eq,eq'⟩ := s.only_left a h
      rw [eq] at eq'; contradiction
  have budget (k : Nat) (hk : k+1 < cut d) :
      run (s.mate (k+1)-cut d) + k ≤ d := by
    induction k with
    | zero => exact run_bound (s.bound 1 (by omega))
    | succ k ih =>
      have := ih (by omega)
      have := s.drop_run (by omega : 0 < k+1) hk (cross _ (by omega) (by omega)) (cross _ (by omega) hk)
      omega
  have := budget (d+1) (by unfold cut; omega)
  omega

theorem spine_mate (i) (lo : 3 ≤ i) (hi : i < cut d) :
    s.mate i = cut d+3*(cut d-1-i)+2 := by
  let R (k : Nat) := run (s.mate k-cut d)
  have decrease {k} (l : 3 ≤ k) (h : k+1 < cut d) : R (k+1) < R k :=
    s.drop_run (by omega) h (s.spine_cross l (by omega)) (s.spine_cross (by omega) h)
  have last : 0 < R (d+2) := by
    have h := s.opposite (d+2) (by unfold size; omega)
    have c := s.spine_cross (i := d+2) (by unfold cut at hi; omega) (by unfold cut; omega)
    simp [sign,show d+2 < cut d by unfold cut; omega,show ¬ s.mate (d+2) < cut d by omega] at h
    change 0 < run _
    omega
  have lower (k : Nat) (hk : k+3 ≤ d+2) : k+1 ≤ R (d+2-k) := by
    induction k with
    | zero => simp only [Nat.sub_zero]; omega
    | succ k ih =>
      have := ih (by omega)
      have dd := decrease (k := d+2-(k+1)) (by omega) (by unfold cut; omega)
      rw [show d+2-(k+1)+1 = d+2-k by omega] at dd
      omega
  have upper (k : Nat) (hk : k+3 < cut d) : R (k+3)+k ≤ d := by
    induction k with
    | zero => exact run_bound (s.bound 3 (by unfold cut size at *; omega))
    | succ k ih =>
      have := ih (by omega)
      have dd := decrease (k := k+3) (by omega) (by omega)
      rw [show k+3+1=k+1+3 by omega] at dd
      omega
  have l := lower (d+2-i) (by unfold cut at hi; omega)
  rw [show d+2-(d+2-i)=i by unfold cut at hi; omega] at l
  have u := upper (i-3) (by omega)
  rw [show i-3+3=i by omega] at u
  have c := s.spine_cross lo hi
  have par := s.toPerfect.parity (by unfold cut size at *; omega : i<size d) (show i<s.mate i by omega)
  dsimp only [R,run,cut] at *
  omega

theorem root_mate : s.mate 0 = size d-1 := by
  have n : 0 < size d := by unfold size; omega
  have ne := s.diff 0 n
  have x : cut d ≤ s.mate 0 := by
    by_contra! h
    have := s.only_left (i := 0) (by omega) h
    omega
  have b := s.bound 0 n
  cases d with
  | zero => unfold cut size at *; omega
  | succ k =>
    have sm := s.spine_mate 3 (by omega) (by unfold cut; omega)
    have := s.crosses_reverse (by decide : 0 < 3) (by unfold cut; omega) x (by omega)
    unfold cut size at *; omega

/-- Each pair of exposed right sites is trapped between two consecutive
spine bridges (or between the cut and the innermost bridge). -/
theorem right_hairpin (j) (hj : j < d) :
    s.mate (cut d+3*j) = cut d+3*j+1 := by
  let i := d+2-j
  let a := cut d+3*j
  have li : 3 ≤ i := by dsimp [i]; omega
  have hi : i < cut d := by dsimp [i,cut]; omega
  have up : s.mate i = a+2 := by
    rw [s.spine_mate i li hi]; dsimp [i,a,cut]; omega
  have bound : a < size d := by dsimp [a,cut,size]; omega
  have inside := s.inside i a (by dsimp [a]; omega) (by omega) (s.bound _ (by unfold cut size at *; omega))
  have neq := s.diff a bound
  have iv := s.inv a bound
  change s.mate a = a+1
  by_cases z : j=0
  · have eq : i+1=a := by dsimp [i,a,cut]; omega
    omega
  have prev := s.spine_mate (i+1) (by omega) (by dsimp [i,cut]; omega)
  have val : s.mate (i+1) = a-1 := by rw [prev]; dsimp [a,i,cut]; omega
  by_contra ne
  have mid : i+1 < s.mate a ∧ s.mate a < s.mate (i+1) := by
    constructor
    · by_contra! h
      have e : s.mate a = i+1 := by omega
      rw [e] at iv; dsimp [a,cut] at *; omega
    · by_contra! h
      have e : s.mate a = s.mate (i+1) := by omega
      have iv' := s.inv (i+1) (by dsimp [i,size]; omega)
      rw [e,iv'] at iv; dsimp [a,i,cut] at *; omega
  have := s.inside (i+1) (s.mate a) mid.1 mid.2 (s.bound _ (by dsimp [i,size]; omega))
  omega

theorem mate_unique (v : TopMatching d) (i : Nat) (hi : i < size d) : s.mate i = v.mate i := by
  have by_inv (k : Nat) (hk : k < size d) (l : s.mate k = i) (r : v.mate k = i) : s.mate i = v.mate i := by
    have x := s.inv k hk
    have y := v.inv k hk
    rwa [l,← (r ▸ y : v.mate i = k)] at x
  by_cases h : i < cut d
  · rcases i with _|i
    · rw [s.root_mate,v.root_mate]
    rcases i with _|i
    · rw [s.hairpin,v.hairpin]
    rcases i with _|i
    · exact by_inv 1 (by unfold size; omega) s.hairpin v.hairpin
    rw [s.spine_mate _ (by omega) h,v.spine_mate _ (by omega) h]
  by_cases last : i = size d-1
  · exact by_inv 0 (by unfold size; omega) (s.root_mate.trans last.symm) (v.root_mate.trans last.symm)
  let j := (i-cut d)/3
  have hj : j < d := by dsimp [j]; unfold size cut at *; omega
  have cases' : i=cut d+3*j ∨ i=cut d+3*j+1 ∨ i=cut d+3*j+2 := by dsimp [j]; omega
  rcases cases' with eq|eq|eq
  · rw [eq,s.right_hairpin j hj,v.right_hairpin j hj]
  · exact by_inv _ (by unfold cut size; omega) ((s.right_hairpin j hj).trans eq.symm) ((v.right_hairpin j hj).trans eq.symm)
  · let k := d+2-j
    have lo : 3 ≤ k := by dsimp [k]; omega
    have upper : k < cut d := by dsimp [k,cut]; omega
    have form : cut d+3*(cut d-1-k)+2 = i := by dsimp [k,cut] at *; omega
    exact by_inv k (by unfold cut size at *; omega) ((s.spine_mate k lo upper).trans form) ((v.spine_mate k lo upper).trans form)

end TopMatching
#print axioms TopMatching.mate_unique
end RNA.Hairpin.Locality.NativeTop
