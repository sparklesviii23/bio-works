import Std

/- Tier 2. Intervals for residual capacity after allowing uncertain direct
effects. Endpoints in a shared integer subdivision. All finite prefixes,
no assumptions about the time course of residual exposure. -/
namespace Residual

def runningMin (u : Nat → Int) : Nat → Int
  | 0 => u 0
  | i+1 => min (runningMin u i) (u (i+1))

theorem prefix_bound (u : Nat → Int) (v : Int) (j : Nat) :
    v ≤ runningMin u j ↔ ∀ i, i ≤ j → v ≤ u i := by
  induction j with
  | zero =>
    simp [runningMin]
  | succ j ih =>
    rw [runningMin]
    constructor
    · intro h i hi
      have prev := ih.mp (by omega)
      by_cases last : i = j+1
      · rw [last]
        omega
      exact prev i (by omega)
    · intro h
      have a := ih.mpr (fun i hi => h i (by omega))
      have b := h (j+1) (by omega)
      omega

theorem tight_at (u : Nat → Int) (j i : Nat) (h : i ≤ j) :
    runningMin u j ≤ u i :=
  (prefix_bound u (runningMin u j) j).mp (by omega) i h

theorem decreases (u : Nat → Int) (i j : Nat) (h : i ≤ j) :
    runningMin u j ≤ runningMin u i := by
  apply (prefix_bound u _ i).mpr
  intro k hk
  exact tight_at u j k (by omega)

def persistent (l u : Nat → Int) (n : Nat) : Prop :=
  ∃ q : Nat → Int, (∀ i, i ≤ n → l i ≤ q i ∧ q i ≤ u i) ∧
                   (∀ i j, i ≤ j → j ≤ n → q j ≤ q i)

theorem persistent_iff (l u : Nat → Int) (n : Nat) :
    persistent l u n ↔ ∀ i j, i ≤ j → j ≤ n → l j ≤ u i := by
  constructor
  · rintro ⟨q, fits, mono⟩ i j h hn
    have := fits i (by omega)
    have := fits j hn
    have := mono i j h hn
    omega
  · intro order
    refine ⟨runningMin u, ?_, fun i j h _ => decreases u i j h⟩
    intro j hj
    exact ⟨(prefix_bound u _ j).mpr (fun i h => order i j h hj),
           tight_at u j j (by omega)⟩

theorem constant_iff (l u : Nat → Int) (n : Nat) :
    (∃ q : Int, ∀ i, i ≤ n → l i ≤ q ∧ q ≤ u i) ↔
    ∀ i j, i ≤ n → j ≤ n → l j ≤ u i := by
  constructor
  · rintro ⟨q, fit⟩ i j hi hj
    have := fit i hi
    have := fit j hj
    omega
  · intro order
    refine ⟨runningMin u n, ?_⟩
    intro j hj
    exact ⟨(prefix_bound u _ n).mpr (fun i h => order i j h hj),
           tight_at u n j hj⟩

theorem recovery_required (l u : Nat → Int) (n i j : Nat)
    (h : i ≤ j) (hn : j ≤ n) (gap : u i < l j) : ¬ persistent l u n := by
  intro possible
  have := (persistent_iff l u n).mp possible i j h hn
  omega

/- Cross-multiplied tests. Positivity of direct intervals is an explicit
condition on the application to ratios, not needed by these identities. -/
theorem paired_identity (a b c d e : Int) :
    (b-e)*(c-e) - (a+e)*(d+e) = b*c - a*d - e*(a+b+c+d) := by
  grind

theorem paired_certificate (a b c d e : Int) :
    (a+e)*(d+e) < (b-e)*(c-e) ↔ e*(a+b+c+d) < b*c-a*d := by
  have := paired_identity a b c d e
  omega

theorem unmeasured_certificate (a b lo hi e : Int) :
    (a+e)*hi < (b-e)*lo ↔ e*(lo+hi) < b*lo-a*hi := by
  have eq : (b-e)*lo-(a+e)*hi = b*lo-a*hi-e*(lo+hi) := by grind
  omega

theorem reference_sign (restart continued baseline : Int) :
    restart - baseline < 0 ∧ 0 < restart - continued ↔
    continued < restart ∧ restart < baseline := by omega

end Residual
