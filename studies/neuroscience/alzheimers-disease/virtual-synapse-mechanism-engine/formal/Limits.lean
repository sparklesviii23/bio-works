import Std

/- Tier 2 restrictions on explicitly named reduced models. Inputs and
readouts are measured in common integer subdivisions. -/
namespace Limits

def edge (f : Int → Int) (a b : Int) := (f a + f b) * (b - a)

def pathArea (f : Int → Int) : List (Int × Int) → Int
  | [] => 0
  | (a,b) :: xs => edge f a b + pathArea f xs

def back (xs : List (Int × Int)) : List (Int × Int) :=
  xs.reverse.map fun e => (e.2,e.1)

theorem edge_reverses (f : Int → Int) (a b : Int) :
    edge f a b + edge f b a = 0 := by
  unfold edge
  rw [Int.add_comm (f b) (f a), ← Int.mul_add]
  rw [show b - a + (a - b) = 0 by omega, Int.mul_zero]

theorem path_split (f : Int → Int) (xs ys : List (Int × Int)) :
    pathArea f (xs ++ ys) = pathArea f xs + pathArea f ys := by
  induction xs with
  | nil => simp [pathArea]
  | cons p xs ih =>
    cases p
    simp [pathArea, ih, Int.add_assoc]

theorem direct_zero_area (f : Int → Int) (xs : List (Int × Int)) :
    pathArea f (xs ++ back xs) = 0 := by
  rw [path_split]
  induction xs with
  | nil => simp [pathArea, back]
  | cons p xs ih =>
    rcases p with ⟨a,b⟩
    have hr : back ((a,b)::xs) = back xs ++ [(b,a)] := by simp [back]
    rw [hr,path_split]
    simp only [pathArea]
    have := edge_reverses f a b
    omega

theorem shared_input_single_value (f : Int → Int) (x y : Int) (same : x = y) :
    f x = f y := by rw [same]

theorem lag_witness (width outbound inbound : Int)
    (wide : 0 < width) (later : outbound < inbound) :
    outbound * width + inbound * (-width) < 0 := by
  rw [Int.mul_neg]
  have := Int.mul_lt_mul_of_pos_right later wide
  omega

theorem no_reverse_on_ordered_exposure (f : Int → Int)
    (mono : ∀ a b, a ≤ b → f a ≤ f b) (u v : Int) (ordered : u ≤ v) :
    ¬ f v < f u := by
  have := mono u v ordered
  omega

theorem passive_cannot_clear (inner outer exchange active : Int)
    (gradient : outer ≤ inner) (k : Int) (nonneg : 0 ≤ k)
    (law : exchange = k*(inner-outer)) (noWork : active = 0) :
    outer ≤ outer + exchange - active := by
  have h := Int.mul_nonneg nonneg (show 0 ≤ inner-outer by omega)
  omega

theorem inward_recovery_iff (outer exchange active : Int) :
    outer + exchange - active < outer ↔ exchange < active := by omega

theorem instantaneous_threshold_forgets_duration
    (decision : Int → Bool) (x y : Int) (same : x = y) :
    ¬(decision x = true ∧ decision y = false) := by
  rw [same]
  simp

theorem ei_monotone_no_paradox (e₀ e₁ den₀ den₁ net₀ net₁ : Int)
    (positive : 0 < den₀) (lessRecurrent : den₀ ≤ den₁)
    (eNonneg : 0 ≤ e₁) (noExtraDrive : net₁ ≤ net₀)
    (old : e₀*den₀ = net₀) (new : e₁*den₁ = net₁) :
    e₁ ≤ e₀ := by
  have a := Int.mul_le_mul_of_nonneg_left lessRecurrent eNonneg
  by_cases h : e₁ ≤ e₀
  · exact h
  have b := Int.mul_lt_mul_of_pos_right (show e₀ < e₁ by omega) positive
  omega

theorem energetic_root_unique (f : Int → Int)
    (decreasing : ∀ a b, a < b → f b < f a) (a b : Int) (ha : f a = 0) (hb : f b = 0) :
    a = b := by
  by_cases h : a < b
  · have := decreasing a b h
    omega
  by_cases k : b < a
  · have := decreasing b a k
    omega
  omega

theorem equal_gradient_not_unique :
    let gradient := (3 : Int)
    12 = 4*gradient ∧ 24 = 8*gradient ∧ (4 : Int) ≠ 8 := by decide

theorem open_pore_energy_bound (turnover duration stores supply : Int)
    (deficit : stores < duration*(turnover-supply)) :
    stores + duration*supply < duration*turnover := by
  rw [Int.mul_sub] at deficit
  omega

end Limits

