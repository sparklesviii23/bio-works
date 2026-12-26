import WobbleModels.G1RowBarrier
import WobbleModels.G1Literal
namespace SixPair.TerminalRule
open RNA WeightedGap Inflation

def au : Nucleotide → Bool
  | .A | .U => true
  | .C | .G => false

def letter (f d : Nucleotide) (k : Fin 71) : Nucleotide :=
  if k.val % 2 = 1 then d else if k.val < 35 then f else f.comp

def rev (k : Fin 71) : Fin 71 := ⟨70-k.val,by omega⟩

private theorem reverse_pairs : ∀ f d e : Nucleotide, au f ≠ au d → au f ≠ au e →
    d ≠ e → ∀ k : Fin 71, weight (letter f d k) (letter f e (rev k)) = 2 := by decide

private def starts : Array Nat :=
  #[6,80,153,226,301,374,447,537,611,684,757,832,905,978,1080,1154,1227,1300,1375,1448,1521,1612]

def site (r : Fin 22) (k : Fin 71) : Fin 1684 :=
  ⟨((starts[r.val]?.getD 0)+k.val)%1684,Nat.mod_lt _ (by decide)⟩

def row (r s : Fin 22) : List (Ends 1684) :=
  (List.finRange 71).map fun k => (site r k,site s (rev k))

def checked : Bool :=
  (List.finRange 22).all fun r => (List.finRange 22).all fun s =>
    decide (s ≤ r) || barrierOK Literal.target (row r s)

def Claim := ∀ (w : Sequence 1684) (f d : Fin 22 → Nucleotide),
    WeightedGap.Designs w Literal.target →
    (∀ a ∈ Literal.target.arcs, edge w a = 2) →
    (∀ r, au (f r) ≠ au (d r)) →
    (∀ r k, w (site r k) = letter (f r) (d r) k) →
    ∃ h : Nucleotide → Nucleotide, (∀ x, au x ≠ au (h x)) ∧ ∀ r, d r = h (f r)

theorem sound (pass : checked = true) : Claim := by
  intro w f d design wc other reading
  have oriented (r s : Fin 22) (lt : r < s) (same : f r = f s) : d r = d s := by
    by_contra diff
    have test := (List.all_eq_true.mp (List.all_eq_true.mp pass r (List.mem_finRange r))) s
      (List.mem_finRange s)
    have bar : barrierOK Literal.target (row r s) = true := by simpa [not_le.mpr lt] using test
    apply forbids design wc (barrier_of_ok bar)
    intro p hp
    obtain ⟨k,_,rfl⟩ := List.mem_map.mp hp
    change weight (w (site r k)) (w (site s (rev k))) = 2
    rw [reading,reading,← same]
    exact reverse_pairs _ _ _ (other r) (same ▸ other s) diff k
  have agree (r s : Fin 22) (same : f r = f s) : d r = d s := by
    rcases lt_trichotomy r s with lt | eq | gt
    · exact oriented r s lt same
    · exact congrArg d eq
    · exact (oriented s r gt same.symm).symm
  classical
  let h (x : Nucleotide) := if hit : ∃ r, f r = x then d hit.choose
    else if au x then Nucleotide.C else Nucleotide.A
  refine ⟨h,?_,?_⟩
  · intro x
    dsimp [h]
    split
    · rename_i hit
      intro collision
      exact other hit.choose ((congrArg au hit.choose_spec).trans collision)
    · cases x <;> decide
  · intro r
    have hit : ∃ s, f s = f r := ⟨r,rfl⟩
    simp only [h,dite_eq_left hit]
    exact agree r _ hit.choose_spec.symm

def certificate : Option (PLift Claim) :=
  if pass : checked = true then some ⟨sound pass⟩ else none

#print axioms sound
end SixPair.TerminalRule
