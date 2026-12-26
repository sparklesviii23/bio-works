import IsolatedPairs.Port00
import IsolatedPairs.Port11
import IsolatedPairs.Port02
import IsolatedPairs.Port12
import IsolatedPairs.ChordTransport
import IsolatedPairs.Gap
open RNA IsolatedGap ChordTransport
namespace PortLaw
inductive Kind | sameRight | sameLeft | heavyRight | heavyLeft
def size : Kind → Nat
  | .sameRight | .sameLeft => 22
  | .heavyRight | .heavyLeft => 15
def pattern : (k : Kind) → SecondaryStructure (size k)
  | .sameRight => Port00.target
  | .sameLeft => Port11.target
  | .heavyRight => Port02.target
  | .heavyLeft => Port12.target
def parity : Kind → Bool
  | .sameRight | .sameLeft => true
  | .heavyRight | .heavyLeft => false
def first (k : Kind) : Fin (size k) := ⟨0,by cases k <;> decide⟩
def second (k : Kind) : Fin (size k) := ⟨11,by cases k <;> decide⟩

theorem basic (k : Kind) (w : Sequence (size k)) (d : UniqueDesigns w (pattern k)) :
    (ExchangeColor.family (w (first k)) ^^ ExchangeColor.family (w (second k))) = parity k := by
  cases k
  · have h := Port00.law d
    change (ExchangeColor.family (w (0 : Fin 22)) ^^ ExchangeColor.family (w (11 : Fin 22))) = true
    simpa using h
  · have h := Port11.law d
    change (ExchangeColor.family (w (0 : Fin 22)) ^^ ExchangeColor.family (w (11 : Fin 22))) = true
    simpa using h
  · have h := not_not.mp (Port02.law d)
    change (ExchangeColor.family (w (0 : Fin 15)) ^^ ExchangeColor.family (w (11 : Fin 15))) = false
    simp [h]
  · have h := not_not.mp (Port12.law d)
    change (ExchangeColor.family (w (0 : Fin 15)) ^^ ExchangeColor.family (w (11 : Fin 15))) = false
    simp [h]

def Link (T : SecondaryStructure n) (x y : Fin n) (t : Bool) : Prop :=
  ∃ (k : Kind) (p : Equiv.Perm (Fin (size k))) (geo : Geometric p)
    (e : Fin (size k) ↪o Fin n) (frame : SecondaryStructure n) (gap : GapCondition e frame),
    T = glue e frame gap (push p geo (pattern k)) ∧ x = e (p (first k)) ∧
    y = e (p (second k)) ∧ t = parity k

def Edges (T : SecondaryStructure n) (x y : Fin n) (t : Bool) :=
  Link T x y t ∨ Link T y x t

theorem even_walks (T : SecondaryStructure n) (good : Designable T) :
    ExchangeColor.EvenClosed (G := Edges T) := by
  obtain ⟨w,d⟩ := good
  have oriented {x y : Fin n} {t} (h : Link T x y t) :
      (ExchangeColor.family (w x) ^^ ExchangeColor.family (w y)) = t := by
    obtain ⟨k,p,geo,e,frame,gap,eq,rfl,rfl,rfl⟩ := h
    exact basic k _ (ChordTransport.restrict_design _ geo _ _
      (IsolatedGap.restrict_design e frame gap _ (eq ▸ d)))
  apply (ExchangeColor.potential_iff (G := Edges T) (fun h => h.symm)).mpr
  refine ⟨ExchangeColor.family ∘ w,?_⟩
  intro i j t h
  rcases h with direct | back
  · exact oriented direct
  · simpa only [Function.comp_apply,Bool.xor_comm] using oriented back
#print axioms even_walks
end PortLaw
