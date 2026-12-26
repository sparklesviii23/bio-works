import IsolatedPairs.ChainPrefix
import IsolatedPairs.ChainMiddle
import IsolatedPairs.ChainSuffix
import IsolatedPairs.Gap
open RNA IsolatedGap ExchangeColor
namespace ChainPeriod

def Window (T : SecondaryStructure n) (S : SecondaryStructure m) (i j : Fin m)
    (u v : Fin n) : Prop :=
  ∃ (e : Fin m ↪o Fin n) (frame : SecondaryStructure n) (g : GapCondition e frame),
    T = glue e frame g S ∧ e i = u ∧ e j = v

theorem transport {P : Bool → Bool → Prop} {T : SecondaryStructure n} {S : SecondaryStructure m}
    {i j : Fin m} {u v : Fin n} {w : Sequence n}
    (law : ∀ {s : Sequence m}, UniqueDesigns s S → P (family (s i)) (family (s j)))
    (d : UniqueDesigns w T) (link : Window T S i j u v) : P (family (w u)) (family (w v)) := by
  obtain ⟨e,F,g,rfl,rfl,rfl⟩ := link
  exact law (restrict_design e F g S d)

theorem conflict (T : SecondaryStructure n) (head : Nat → Fin n) (k : Nat)
    (start : Window T ChainPrefix.target 9 14 (head 0) (head 1))
    (steps : ∀ i < k, Window T ChainMiddle.target 0 10 (head i) (head (i+2)))
    (stop : Window T ChainSuffix.target 0 5 (head k) (head (k+1))) : ¬ Designable T := by
  rintro ⟨w,d⟩
  let f (i : Nat) := family (w (head i))
  have a : f 0 ≠ f 1 := transport (P := (· ≠ ·)) ChainPrefix.law d start
  have b (i : Nat) (lt : i < k) : f i = f (i+2) := by
    apply Classical.byContradiction
    exact transport (P := fun x y => ¬ x ≠ y) ChainMiddle.law d (steps i lt)
  have periodic (i : Nat) (le : i ≤ k) : f i ≠ f (i+1) := by
    induction i with
    | zero => exact a
    | succ i ih =>
      have same := b i (by omega)
      exact fun eq => ih (by omega) (same.trans eq.symm)
  exact (transport (P := fun x y => ¬ x ≠ y) ChainSuffix.law d stop) (periodic k (by omega))

#print axioms conflict
end ChainPeriod
