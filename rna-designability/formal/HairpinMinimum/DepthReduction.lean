import HairpinMinimum.FaceStars
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Data.Finset.Lattice.Fold
namespace RNA.Hairpin.Locality.Forest

def pairs : Forest → Nat
  | .nil => 0
  | .dot r | .blocked r => pairs r
  | .pair i r => pairs i + 1 + pairs r

def roots : Forest → Nat
  | .nil => 0
  | .dot r | .blocked r => roots r
  | .pair _ r => roots r + 1

def depth : Forest → Nat
  | .nil => 0
  | .dot r | .blocked r => depth r
  | .pair i r => max (depth i + 1) (depth r)

/-- Includes the virtual exterior face and every enclosed face. -/
def branches (k : Nat) : Forest → Prop
  | .nil => True
  | .dot r | .blocked r => branches k r
  | .pair i r => roots r + 1 ≤ k ∧ branches k i ∧ branches k r

theorem roots_le {k f} (h : branches k f) : roots f ≤ k := by
  induction f with
  | nil => exact Nat.zero_le _
  | dot r ih | blocked r ih => exact ih h
  | pair i r _ _ => exact h.1

theorem pairs_le {k f} (h : branches k f) (d : Nat) (hd : depth f ≤ d) :
    pairs f ≤ roots f * (k+1)^d := by
  induction f generalizing d with
  | nil => simp [pairs,roots]
  | dot r ih | blocked r ih => exact ih h d hd
  | pair i r ii ir =>
    obtain ⟨_,hi,hr⟩ := h
    change max _ _ ≤ d at hd
    obtain ⟨id,rd⟩ := max_le_iff.mp hd
    cases d with
    | zero => change depth i + 1 ≤ 0 at id; omega
    | succ d =>
      have si := ii hi d (Nat.le_of_succ_le_succ id)
      have sr := ir hr (d+1) rd
      have powpos : 0 < (k+1)^d := Nat.pow_pos (by omega)
      have bound := Nat.mul_le_mul_right ((k+1)^d) (roots_le hi)
      change pairs i + 1 + pairs r ≤ (roots r + 1) * (k+1)^(d+1)
      rw [Nat.add_mul,Nat.one_mul]
      have step : (k+1)^(d+1) = k*(k+1)^d + (k+1)^d := by
        rw [pow_succ',Nat.add_mul,Nat.one_mul]
      omega

/-- Finite pool containing all forests of symbol length at most n. -/
private def pool : Nat → Finset Forest
  | 0 => {.nil}
  | n+1 => let s := pool n
           {.nil} ∪ s.image .dot ∪ s.image .blocked ∪
             (s ×ˢ s).image (fun (i,r) => .pair i r)

private theorem mem_pool (f : Forest) (n) (len : f.symbols.length ≤ n) : f ∈ pool n := by
  induction n generalizing f with
  | zero =>
    cases f <;> simp_all [symbols,pool]
  | succ n ih =>
    cases f with
    | nil => simp [pool]
    | dot r =>
      have h := ih r (by simpa [symbols] using len)
      exact Finset.mem_union_left _ (Finset.mem_union_left _ (Finset.mem_union_right _ (Finset.mem_image_of_mem _ h)))
    | blocked r =>
      have h := ih r (by simpa [symbols] using len)
      exact Finset.mem_union_left _ (Finset.mem_union_right _ (Finset.mem_image_of_mem _ h))
    | pair i r =>
      simp only [symbols,List.length_cons,List.length_append] at len
      have hi := ih i (by omega)
      have hr := ih r (by omega)
      exact Finset.mem_union_right _ (Finset.mem_image.mpr ⟨(i,r),Finset.mem_product.mpr ⟨hi,hr⟩,rfl⟩)

/-- The combinatorial implication of Theorem R. The RNA-specific bounds
on branching and length are explicit hypotheses, with no monotonicity needed
of the bound as a function of pair count. -/
theorem finite_iff_bounded_depth (C : Set Forest) (k : Nat) (L : Nat → Nat)
    (degree : ∀ f ∈ C, branches k f) (length : ∀ f ∈ C, f.symbols.length ≤ L (pairs f)) :
    C.Finite ↔ ∃ d, ∀ f ∈ C, depth f ≤ d := by
  classical
  constructor
  · intro hc
    exact ⟨hc.toFinset.sup depth, fun f hf => Finset.le_sup (hc.mem_toFinset.mpr hf)⟩
  · rintro ⟨d,hd⟩
    let P := k*(k+1)^d
    let N := (Finset.range (P+1)).sup L
    apply (pool N).finite_toSet.subset
    intro f hf
    apply mem_pool
    have pb : pairs f ≤ P := (pairs_le (degree f hf) d (hd f hf)).trans
      (Nat.mul_le_mul_right _ (roots_le (degree f hf)))
    exact (length f hf).trans (Finset.le_sup (Finset.mem_range.mpr (Nat.lt_succ_of_le pb)))

private def delimiter (c : Char) := c == '(' || c == ')'

/-- k is the unfinished gap to the left of the current suffix. -/
def gapsAtMost (b : Nat) : Nat → List Char → Prop
  | k, [] => k ≤ b
  | k, c :: r => if delimiter c then k ≤ b ∧ gapsAtMost b 0 r else gapsAtMost b (k+1) r

private theorem length_from_gaps (xs : List Char) (k b : Nat) (h : gapsAtMost b k xs) :
    k + xs.length ≤ xs.countP delimiter + (xs.countP delimiter + 1)*b := by
  induction xs generalizing k with
  | nil => simpa [gapsAtMost] using h
  | cons c r ih =>
    cases hc : delimiter c
    · simp [gapsAtMost,hc] at h
      have := ih (k+1) h
      simp [hc]
      omega
    · simp [gapsAtMost,hc] at h
      have := ih 0 h.2
      simp [hc,Nat.add_mul] at *
      omega

private theorem delimiters (f : Forest) : f.symbols.countP delimiter = 2*f.pairs := by
  induction f with
  | nil => rfl
  | dot r ih | blocked r ih =>
    simpa [symbols,pairs,List.countP_cons,delimiter] using ih
  | pair i r ih rh =>
    simp [symbols,pairs,List.countP_append,delimiter] at *
    omega

theorem finite_iff_depth_of_gaps (C : Set Forest) (k : Nat) (B : Nat → Nat)
    (degree : ∀ f ∈ C, branches k f)
    (gaps : ∀ f ∈ C, gapsAtMost (B f.pairs) 0 f.symbols) :
    C.Finite ↔ ∃ d, ∀ f ∈ C, depth f ≤ d := by
  apply finite_iff_bounded_depth C k (fun p => 2*p+(2*p+1)*B p) degree
  intro f hf
  simpa only [Nat.zero_add,delimiters] using length_from_gaps _ _ _ (gaps f hf)

#print axioms finite_iff_depth_of_gaps
#print axioms finite_iff_bounded_depth
end RNA.Hairpin.Locality.Forest
