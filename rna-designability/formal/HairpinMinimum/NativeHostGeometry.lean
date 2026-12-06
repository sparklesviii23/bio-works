import HairpinMinimum.NativeHostDefs
import HairpinMinimum.NativeBottom
import HairpinMinimum.TopPlacement
namespace RNA.Hairpin.Locality.Windows.Native
open Forest

def spinePair (k p j : Nat) := (p+j,p+j+9*(k-j)+14)
def sidePair (k p j : Nat) := (p+k+9+8*j,p+k+12+8*j)
def centerPair (k p : Nat) := (p+k+3,p+k+6)

theorem chain_iff (k p : Nat) (a : Nat × Nat) :
    a ∈ (chain k).endpoints p ↔
      (∃ j ≤ k, a=spinePair k p j) ∨ a=centerPair k p ∨ (∃ j ≤ k, a=sidePair k p j) := by
  induction k generalizing p with
  | zero =>
    simp [chain,core,blocks,endpoints,symbols,spinePair,sidePair,centerPair,Nat.add_assoc]
  | succ k ih =>
    change a ∈ (pair ((chain k).append flank) nil).endpoints p ↔ _
    have fl : flank.symbols.length=7 := by decide
    simp only [endpoints,append_length,append_endpoints,chain_length,fl,List.mem_cons,List.mem_append,
      List.mem_nil_iff,or_false,ih]
    have newS : (p,p+1+(9*k+15+7))=spinePair (k+1) p 0 := by
      unfold spinePair; congr 1; omega
    have oldS (j) (hj : j≤k) : spinePair k (p+1) j=spinePair (k+1) p (j+1) := by
      unfold spinePair; congr 1 <;> omega
    have oldC : centerPair k (p+1)=centerPair (k+1) p := by unfold centerPair; congr 1 <;> omega
    have oldF (j) : sidePair k (p+1) j=sidePair (k+1) p j := by unfold sidePair; congr 1 <;> omega
    have newF : a ∈ flank.endpoints (p+1+(9*k+15)) ↔ a=sidePair (k+1) p (k+1) := by
      simp [flank,blocks,endpoints,symbols,sidePair,Nat.add_assoc,Nat.mul_add]
      constructor <;> intro eq <;> rw [eq] <;> apply Prod.ext <;> dsimp <;> omega
    rw [newS,oldC,newF]
    constructor
    · rintro (eq | ((⟨j,hj,eq⟩|eq|⟨j,hj,eq⟩)|eq))
      · exact .inl ⟨0,by omega,eq⟩
      · exact .inl ⟨j+1,by omega,eq.trans (oldS j hj)⟩
      · exact .inr (.inl eq)
      · exact .inr (.inr ⟨j,by omega,eq.trans (oldF j)⟩)
      · exact .inr (.inr ⟨k+1,by omega,eq⟩)
    · rintro (⟨j,hj,eq⟩|eq|⟨j,hj,eq⟩)
      · cases j with
        | zero => exact .inl eq
        | succ j => exact .inr (.inl (.inl ⟨j,by omega,eq.trans (oldS j (by omega)).symm⟩))
      · exact .inr (.inl (.inr (.inl eq)))
      · by_cases last : j=k+1
        · exact .inr (.inr (last ▸ eq))
        · exact .inr (.inl (.inr (.inr ⟨j,by omega,eq.trans (oldF j).symm⟩)))

theorem host_length (k) : (host k).symbols.length=9*k+26 := by
  rw [host,Context.fill_symbols]
  simp only [List.length_append,chain_length]
  have b : outside.before.length=8 := by decide
  have a : outside.after.length=3 := by decide
  omega

theorem host_iff (k : Nat) (a : Nat × Nat) :
    a ∈ (host k).endpoints 0 ↔
    a=(0,9*k+25) ∨ a=(3,6) ∨ (∃ j ≤ k, a=spinePair k 8 j) ∨ a=centerPair k 8 ∨
    (∃ j ≤ k, a=sidePair k 8 j) := by
  change a ∈ (pair (flank.append ((chain k).append (blocks 2))) nil).endpoints 0 ↔ _
  simp [endpoints,append_length,append_endpoints,chain_length,flank,blocks,symbols,chain_iff,
    Nat.add_comm,Nat.add_left_comm]
  rw [show 1+(2+(7+(9*k+15)))=9*k+25 by omega]

#print axioms host_iff
end RNA.Hairpin.Locality.Windows.Native
