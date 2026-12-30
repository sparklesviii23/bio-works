import Std

/- Tier 2. Each dose tick applies the same map at the same level.
A list of n durations describes n dose ticks, each followed by its
own gap. Durations are in arbitrary clock ticks. A final zero is
allowed. Neither a binding rate nor a gap semigroup is required. -/
namespace PulseOrder

variable {B : Type}

structure Laws (B : Type) where
  le : B → B → Prop
  refl : ∀ x, le x x
  trans : ∀ {x y z}, le x y → le y z → le x z
  dose : B → B
  gap : Nat → B → B
  zero : ∀ x, gap 0 x = x
  preserve : ∀ {x y}, le x y → le (dose x) (dose y)
  unload : ∀ d x, le (gap d x) x

def intermittent (L : Laws B) : List Nat → B → B
  | [], x => x
  | d :: ds, x => intermittent L ds (L.gap d (L.dose x))

def packed (L : Laws B) : Nat → B → B
  | 0, x => x
  | n+1, x => packed L n (L.dose x)

theorem no_gaps (L : Laws B) (n : Nat) (x : B) :
    intermittent L (List.replicate n 0) x = packed L n x := by
  induction n generalizing x with
  | zero => rfl
  | succ n ih =>
    rw [List.replicate_succ, intermittent, L.zero, packed, ih]

/- In particular the first burden need not be a global minimum if
the initial ordering is measured. Gap maps need not preserve order. -/
theorem pack_order (L : Laws B) (ds : List Nat) (x y : B)
    (start : L.le x y) :
    L.le (intermittent L ds x) (packed L ds.length y) := by
  induction ds generalizing x y with
  | nil => exact start
  | cons d ds ih =>
    rw [intermittent, List.length_cons, packed]
    exact ih _ _ (L.trans (L.unload d (L.dose x)) (L.preserve start))

theorem common_wash (L : Laws B) (ds : List Nat) (x y : B)
    (start : L.le x y) (wash : B → B)
    (mono : ∀ a b, L.le a b → L.le (wash a) (wash b)) :
    L.le (wash (intermittent L ds x)) (wash (packed L ds.length y)) :=
  mono _ _ (pack_order L ds x y start)

/- Move the entire OFF time before the later packed train. Both
protocols now use the same OFF duration and number of ON ticks.
An arbitrary residual state before that waiting period is allowed. -/
theorem matched_duration (L : Laws B) (ds : List Nat) (bottom y : B)
    (minimal : ∀ b, L.le bottom b) (wash : B → B)
    (mono : ∀ a b, L.le a b → L.le (wash a) (wash b)) :
    L.le (wash (intermittent L ds bottom))
      (wash (packed L ds.length (L.gap ds.sum y))) :=
  common_wash L ds bottom _ (minimal _) wash mono

/- Componentwise lifting works over any index set. The abstract
order result above can also cover coupled order-preserving maps. -/
def pools {ι : Type} (l : ι → Laws B) : Laws (ι → B) where
  le x y := ∀ i, (l i).le (x i) (y i)
  refl x i := (l i).refl (x i)
  trans a b i := (l i).trans (a i) (b i)
  dose x i := (l i).dose (x i)
  gap d x i := (l i).gap d (x i)
  zero x := funext (fun i => (l i).zero (x i))
  preserve a i := (l i).preserve (a i)
  unload d x i := (l i).unload d (x i)

theorem pool_order {ι : Type} (l : ι → Laws B) (ds : List Nat)
    (x y : ι → B) (start : ∀ i, (l i).le (x i) (y i)) (i : ι) :
    (l i).le (intermittent (pools l) ds x i)
             (packed (pools l) ds.length y i) :=
  pack_order (pools l) ds x y start i

/- Capacity can itself be a vector under a specified comparison.
Response and error use any common integer subdivisions. -/
variable {K : Type}

structure Readout (L : Laws B) (K : Type) where
  capLe : K → K → Prop
  gain : B → K → Int
  suppress : ∀ x y k, L.le x y → gain y k ≤ gain x k
  support : ∀ x a b, capLe a b → gain x a ≤ gain x b

theorem gain_order (L : Laws B) (r : Readout L K)
    (x y : B) (a b : K) (burden : L.le x y) (capacity : r.capLe b a) :
    r.gain y b ≤ r.gain x a :=
  Int.le_trans (r.support y b a capacity) (r.suppress x y a burden)

def measured (observed trueValue error : Int) : Prop :=
  trueValue - error ≤ observed ∧ observed ≤ trueValue + error

theorem error_bound (a b x y e f : Int) (ordered : y ≤ x)
    (first : measured a x e) (second : measured b y f) :
    b - a ≤ e + f := by
  unfold measured at *
  omega

/- Sharpness concerns the observation inequality alone. A biological
family may impose other restrictions on the two true responses. -/
theorem error_bound_sharp (a b e f : Int) (he : 0 ≤ e) (hf : 0 ≤ f) :
    (∃ x y, y ≤ x ∧ measured a x e ∧ measured b y f) ↔ b - a ≤ e + f := by
  constructor
  · rintro ⟨x, y, h, h₁, h₂⟩
    exact error_bound a b x y e f h h₁ h₂
  · intro h
    refine ⟨a + e, b - f, ?_⟩
    unfold measured
    omega

theorem no_improvement (L : Laws B) (ds : List Nat) (x y : B)
    (start : L.le x y) (wash : B → B)
    (mono : ∀ a b, L.le a b → L.le (wash a) (wash b))
    (r : Readout L K) (a b : K) (capacity : r.capLe b a)
    (first second e : Int)
    (left : measured first (r.gain (wash (intermittent L ds x)) a) e)
    (right : measured second (r.gain (wash (packed L ds.length y)) b) e) :
    ¬ second - first > 2 * e := by
  have cmp := common_wash L ds x y start wash mono
  have gain := gain_order L r _ _ a b cmp capacity
  have limit := error_bound first second _ _ e e gain left right
  omega

/- A witness to the role of the initial order. All transition laws
hold here, but the first contact begins with two extra burden units.
With identity wash and gain 10 minus burden, gain rises at zero error. -/
def accumulating : Laws Nat where
  le := Nat.le
  refl := Nat.le_refl
  trans := Nat.le_trans
  dose x := x + 1
  gap d x := x - d
  zero x := Nat.sub_zero x
  preserve := fun h => Nat.succ_le_succ h
  unload d x := Nat.sub_le x d

theorem initial_order_matters :
    ¬ accumulating.le 2 0 ∧
    10 - Int.ofNat (intermittent accumulating [1, 0] 2) <
    10 - Int.ofNat (packed accumulating 2 0) := by
  change ¬ (2 : Nat) ≤ 0 ∧ (10 : Int) - 3 < 10 - 2
  decide

end PulseOrder
