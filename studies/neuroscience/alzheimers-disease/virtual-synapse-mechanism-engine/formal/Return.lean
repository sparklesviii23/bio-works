import Std

/- Tier 2. Stateless exposure and a capacity that may only deteriorate.
The acute response may be arbitrary in the equal-input result. The
crossing and output bounds are hypotheses, supplied outside this file.
Integers are common subdivisions of each measured coordinate. -/
namespace ReturnTest

def stableCapacity (response : Int → Int → Int) : Prop :=
  ∀ input q r, q ≤ r → response input q ≤ response input r

def suppressive (response : Int → Int → Int) : Prop :=
  ∀ q x y, x ≤ y → response y q ≤ response x q

def singlePeak (response : Int → Int → Int) : Prop :=
  ∀ q x y z, x ≤ y → y ≤ z →
    min (response x q) (response z q) ≤ response y q

theorem same_input (response : Int → Int → Int)
    (cap : stableCapacity response)
    (x y old new : Int) (identical : y = x) (noGain : new ≤ old) :
    response y new ≤ response x old := by
  rw [identical]
  exact cap x new old noGain

theorem ordered_input (response : Int → Int → Int) (cap : stableCapacity response)
    (acute : suppressive response) (x y old new : Int)
    (exposure : x ≤ y) (noGain : new ≤ old) :
    response y new ≤ response x old := by
  have := acute new x y exposure
  have := cap x new old noGain
  omega

theorem bracket (response : Int → Int → Int) (cap : stableCapacity response)
    (curve : singlePeak response) (x y z a b c : Int)
    (left : x ≤ y) (right : y ≤ z) (low : a ≤ b) (high : c ≤ b) :
    min (response x a) (response z c) ≤ response y b := by
  have := cap x a b low
  have := cap z c b high
  have := curve b x y z left right
  omega

def contains (value read error : Int) : Prop :=
  read - error ≤ value ∧ value ≤ read + error

theorem error_order (x y a b r : Int)
    (early : contains x a r) (late : contains y b r)
    (margin : 2*r < b-a) : x < y := by
  unfold contains at *
  omega

theorem robust_rejection (response : Int → Int → Int)
    (cap : stableCapacity response) (acute : suppressive response)
    (x y old new x₀ y₀ a b rx ry : Int)
    (earlyX : contains x x₀ rx) (lateX : contains y y₀ rx)
    (earlyY : contains (response x old) a ry)
    (lateY : contains (response y new) b ry)
    (exposure : 2*rx < y₀-x₀) (gain : 2*ry < b-a) :
    old < new := by
  have e := error_order _ _ _ _ _ earlyX lateX exposure
  have g := error_order _ _ _ _ _ earlyY lateY gain
  by_cases h : new ≤ old
  · have := ordered_input response cap acute x y old new (by omega) h
    omega
  omega

/- Independent of the spatial or temporal parametrization of the return.
A caller can supply a path that visits the old input without identifying
its exact visit time. The margin must cover every point on that path. -/
theorem whole_return {T : Type} (response : Int → Int → Int)
    (cap : stableCapacity response) (x old : Int) (incoming capacity : T → Int)
    (visits : ∃ t, incoming t = x)
    (gain : ∀ t, response x old < response (incoming t) (capacity t)) :
    ∃ t, old < capacity t := by
  obtain ⟨t,ht⟩ := visits
  refine ⟨t,?_⟩
  have g := gain t
  rw [ht] at g
  by_cases h : capacity t ≤ old
  · have := cap x (capacity t) old h
    omega
  omega

/- If the old input is never sampled again, an arbitrary acute curve can
pass through a low early value and two higher late endpoint values. -/
theorem endpoints_alone_insufficient :
    ∃ f : Int → Int → Int, stableCapacity f ∧
       f 1 0 < f 0 0 ∧ f 1 0 < f 2 0 := by
  exact ⟨fun x _ => if x = 1 then 0 else 1,
    fun _ _ _ _ => Int.le_refl _, by decide, by decide⟩

/- Changes in a second unmeasured input have the same ambiguity as repair.
A pair of equal occupancies does not prove a specific molecular cause. -/
theorem hidden_input_witness :
    ∃ (response : Int → Int → Int) (x u v : Int),
      response x u < response x v ∧ u ≠ v :=
  ⟨fun a b => b-a, 4, 7, 9, by decide, by decide⟩

/- With stationary dynamics a fixed external input cannot produce a
rebound in a finite-window model after the switch leaves that window,
even if surviving capacity can decline. No equality of chemical states
is presumed. -/
def window (input : Nat → Int) (age horizon : Nat) : Nat → Int :=
  fun lag => if lag ≤ horizon then input (age-lag) else 0

theorem same_window (input : Nat → Int) (switch age₁ age₂ horizon : Nat)
    (value : Int) (fixed : ∀ i, switch ≤ i → input i = value)
    (h₁ : switch+horizon ≤ age₁) (h₂ : switch+horizon ≤ age₂) :
    window input age₁ horizon = window input age₂ horizon := by
  funext lag
  unfold window
  by_cases h : lag ≤ horizon
  · rw [ite_eq_left h, ite_eq_left h, fixed _ (by omega), fixed _ (by omega)]
  rw [ite_eq_right h, ite_eq_right h]

theorem history_obstruction (input : Nat → Int)
    (response : (Nat → Int) → Int → Int)
    (monotone : ∀ w u v, u ≤ v → response w u ≤ response w v)
    (switch age₁ age₂ horizon : Nat)
    (value a b q₁ q₂ e : Int)
    (fixed : ∀ i, switch ≤ i → input i = value)
    (order : age₁ ≤ age₂) (noRepair : q₂ ≤ q₁)
    (fit₁ : contains (response (window input age₁ horizon) q₁) a e)
    (fit₂ : contains (response (window input age₂ horizon) q₂) b e)
    (rebound : 2*e < b-a) : age₁ < switch+horizon := by
  by_cases h : switch+horizon ≤ age₁
  · have eq := same_window input switch age₁ age₂ horizon value fixed h (by omega)
    rw [eq] at fit₁
    have := error_order _ _ _ _ _ fit₁ fit₂ rebound
    have := monotone (window input age₂ horizon) q₂ q₁ noRepair
    omega
  omega

theorem fading_obstruction (early late a b error budget : Int)
    (fitted₁ : contains early a error) (fitted₂ : contains late b error)
    (contract : late - early ≤ budget) : b-a-2*error ≤ budget := by
  unfold contains at *
  omega

end ReturnTest
