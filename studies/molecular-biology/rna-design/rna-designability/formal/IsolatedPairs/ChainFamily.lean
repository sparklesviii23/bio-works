import IsolatedPairs.ChainCoordinates
import RNA.StructureOperations
open RNA
namespace ChainFamily

variable {n m : Nat}

def resize (h : n = m) (T : SecondaryStructure n) : SecondaryStructure m := h ▸ T

@[simp] theorem count_resize (h : n = m) (T : SecondaryStructure n) :
    pairCount (resize h T) = pairCount T := by subst m; rfl

def dot : SecondaryStructure 1 := .empty 1
def light : SecondaryStructure 3 := dot.wrapOuter
def heavy : SecondaryStructure 4 := (SecondaryStructure.empty 2).wrapOuter

def rightShell (X : SecondaryStructure n) : SecondaryStructure (n+8) :=
  resize (by omega) (((light.appendConsecutive X).wrapOuter.appendConsecutive dot).wrapOuter)

def leftShell (X : SecondaryStructure n) : SecondaryStructure (n+8) :=
  resize (by omega) ((dot.appendConsecutive (light.appendConsecutive X).wrapOuter).wrapOuter)

def shells (X : SecondaryStructure n) : (r : Nat) → SecondaryStructure (n+8*r)
  | 0 => X
  | r+1 => resize (by omega) (rightShell (shells X r))

def surround (X : SecondaryStructure n) : SecondaryStructure (n+14) :=
  resize (by omega) ((light.appendConsecutive (leftShell X)).appendConsecutive light)

def full (r : Nat) : SecondaryStructure (ChainCoordinates.length r) :=
  resize (by unfold ChainCoordinates.length; omega) (surround (shells heavy r))

def prefixTarget (r : Nat) : SecondaryStructure (14+8*r) :=
  resize (by omega) (surround (shells (SecondaryStructure.empty 0) r))

def suffix (r : Nat) : SecondaryStructure (4+8*r) := shells heavy r

@[simp] theorem count_light : pairCount light = 1 := rfl
@[simp] theorem count_heavy : pairCount heavy = 1 := rfl
@[simp] theorem count_dot : pairCount dot = 0 := rfl

@[simp] theorem count_rightShell (X : SecondaryStructure n) :
    pairCount (rightShell X) = pairCount X + 3 := by
  simp [rightShell]
  omega

@[simp] theorem count_leftShell (X : SecondaryStructure n) :
    pairCount (leftShell X) = pairCount X + 3 := by
  simp [leftShell]
  omega

@[simp] theorem count_shells (X : SecondaryStructure n) (r : Nat) :
    pairCount (shells X r) = pairCount X + 3*r := by
  induction r with
  | zero => rfl
  | succ r ih =>
    simp [shells, ih]
    omega

@[simp] theorem count_surround (X : SecondaryStructure n) :
    pairCount (surround X) = pairCount X + 5 := by
  simp [surround]
  omega

theorem count_prefix (r : Nat) : pairCount (prefixTarget r) = 5+3*r := by
  rw [prefixTarget, count_resize, count_surround, count_shells]
  change 0 + 3*r + 5 = 5+3*r
  omega

theorem count_suffix (r : Nat) : pairCount (suffix r) = 1+3*r := by simp [suffix]

/-- A numerical endpoint relation avoids transport of arc indices across
equal arithmetic expressions for backbone lengths. -/
def HasPair (T : SecondaryStructure n) (i j : Nat) : Prop :=
  ∃ a ∈ T.arcs, a.left.val = i ∧ a.right.val = j

theorem resize_pair {T : SecondaryStructure n} {i j : Nat} (h : n = m)
    (pair : HasPair T i j) : HasPair (resize h T) i j := by subst m; exact pair

theorem append_left {S : SecondaryStructure n} (T : SecondaryStructure m)
    {i j : Nat} (pair : HasPair S i j) : HasPair (S.appendConsecutive T) i j := by
  obtain ⟨a,ha,il,jr⟩ := pair
  exact ⟨a.mapOrderEmbedding _, (SecondaryStructure.left_mem_appendConsecutive_iff S T a).mpr ha, il, jr⟩

theorem append_right (S : SecondaryStructure n) {T : SecondaryStructure m}
    {i j : Nat} (pair : HasPair T i j) : HasPair (S.appendConsecutive T) (n+i) (n+j) := by
  obtain ⟨a,ha,il,jr⟩ := pair
  refine ⟨a.mapOrderEmbedding _, (SecondaryStructure.right_mem_appendConsecutive_iff S T a).mpr ha, ?_, ?_⟩
  · exact congrArg (n+·) il
  · exact congrArg (n+·) jr

theorem wrap_pair {T : SecondaryStructure n} {i j : Nat} (pair : HasPair T i j) :
    HasPair T.wrapOuter (i+1) (j+1) := by
  obtain ⟨a,ha,il,jr⟩ := pair
  refine ⟨a.mapOrderEmbedding _, (SecondaryStructure.interior_mem_wrapOuter_iff T a).mpr ha, ?_, ?_⟩
  · exact congrArg (·+1) il
  · exact congrArg (·+1) jr

theorem outer_pair (T : SecondaryStructure n) : HasPair T.wrapOuter 0 (n+1) :=
  ⟨Arc.outer n, SecondaryStructure.outer_mem_wrapOuter T, rfl, rfl⟩

theorem rightShell_lift {X : SecondaryStructure n} {i j : Nat} (a : HasPair X i j) :
    HasPair (rightShell X) (5+i) (5+j) := by
  unfold rightShell
  apply resize_pair
  convert wrap_pair (append_left dot (wrap_pair (append_right light a))) using 1 <;> omega

theorem rightShell_outer (X : SecondaryStructure n) : HasPair (rightShell X) 0 (n+7) := by
  unfold rightShell
  apply resize_pair
  convert outer_pair ((light.appendConsecutive X).wrapOuter.appendConsecutive dot) using 1 <;> omega

theorem rightShell_inner (X : SecondaryStructure n) : HasPair (rightShell X) 1 (n+5) := by
  unfold rightShell
  apply resize_pair
  convert wrap_pair (append_left dot (outer_pair (light.appendConsecutive X))) using 1 <;> omega

theorem shell_wall (X : SecondaryStructure n) (r i d : Nat) (inside : i < r) (side : d ≤ 1) :
    HasPair (shells X r) (5*i+d) (n+8*r-1-3*i-2*d) := by
  induction r generalizing i with
  | zero => omega
  | succ r ih =>
    change HasPair (resize _ (rightShell (shells X r))) _ _
    apply resize_pair
    cases i with
    | zero =>
      by_cases h : d = 0
      · subst d
        convert rightShell_outer (shells X r) using 1 <;> omega
      · have : d = 1 := by omega
        subst d
        convert rightShell_inner (shells X r) using 1 <;> omega
    | succ i =>
      have lifted := rightShell_lift (ih i (by omega))
      convert lifted using 1 <;> omega

theorem surround_lift {X : SecondaryStructure n} {i j : Nat} (a : HasPair X i j) :
    HasPair (surround X) (9+i) (9+j) := by
  unfold surround
  apply resize_pair
  unfold leftShell
  have b := wrap_pair (append_right dot (wrap_pair (append_right light a)))
  have c := resize_pair (by omega : (1 + (3+n+2) + 2) = n+8) b
  convert append_left light (append_right light c) using 1 <;> omega

theorem full_wall_mem (r : Nat) (z : Fin (2*r)) :
    ChainCoordinates.wall r z ∈ (full r).arcs := by
  have hz := z.isLt
  have chosen := shell_wall heavy r (z.val/2) (z.val%2) (by omega) (by omega)
  obtain ⟨a, ha, hl, hr⟩ := resize_pair (by unfold ChainCoordinates.length; omega :
    (4+8*r)+14 = ChainCoordinates.length r) (surround_lift chosen)
  have he : a = ChainCoordinates.wall r z := by
    apply Arc.ext <;> apply Fin.ext
    · change a.left.val = 9+5*(z.val/2)+z.val%2
      omega
    · change a.right.val = 12+8*r-3*(z.val/2)-2*(z.val%2)
      omega
  simpa only [full, he] using ha

#print axioms count_prefix
#print axioms count_suffix
#print axioms full_wall_mem
end ChainFamily
