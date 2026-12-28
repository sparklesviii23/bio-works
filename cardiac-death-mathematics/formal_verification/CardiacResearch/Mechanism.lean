import CardiacResearch.Identifiability

/-!
Finite probability experiments for Paper B. A lottery is a finite binary probability
tree. Its law is the whole expectation functional on observables (all sets allowed).
The tree is a sampling representation and is deliberately NOT the observable law.
-/
noncomputable section
namespace CardiacResearch.Mech

structure Share where
  x : ℝ
  lo : 0 ≤ x
  hi : x ≤ 1

def zeroS : Share := ⟨0, le_rfl, zero_le_one⟩
def oneS : Share := ⟨1, zero_le_one, le_rfl⟩
def halfS : Share := ⟨1/2, by norm_num, by norm_num⟩

inductive Lottery (Y : Type) where
| point (y : Y)
| mix (w : Share) (left right : Lottery Y)

variable {Y Z I : Type}

def E : Lottery Y → (Y → ℝ) → ℝ
| .point y, f => f y
| .mix w p q, f => w.x * E p f + (1 - w.x) * E q f

def law (p : Lottery Z) (T : Z → Y) : (Y → ℝ) → ℝ :=
  fun f => E p (f ∘ T)

theorem e_const (p : Lottery Y) (c : ℝ) : E p (fun _ => c) = c := by
  induction p with
  | point => rfl
  | mix w _ _ a b => rw [E, a, b]; ring

theorem e_mono (p : Lottery Y) {f g : Y → ℝ} (h : ∀ y, f y ≤ g y) :
    E p f ≤ E p g := by
  induction p with
  | point y => exact h y
  | mix w _ _ a b =>
    rw [E, E]
    exact add_le_add (mul_le_mul_of_nonneg_left a w.lo)
      (mul_le_mul_of_nonneg_left b (sub_nonneg.mpr w.hi))

theorem e_lin (p : Lottery Y) (a b : ℝ) (f g : Y → ℝ) :
    E p (fun y => a * f y + b * g y) = a * E p f + b * E p g := by
  induction p with
  | point => rfl
  | mix w _ _ u v => simp only [E, u, v]; ring

theorem e_add (p : Lottery Y) (f g : Y → ℝ) :
    E p (fun y => f y + g y) = E p f + E p g := by
  simpa using e_lin p 1 1 f g

theorem e_sub (p : Lottery Y) (f g : Y → ℝ) :
    E p (fun y => f y - g y) = E p f - E p g := by
  simpa [sub_eq_add_neg] using e_lin p 1 (-1) f g

/-- B1: no statistic, including any event indicator, distinguishes equal laws.
Conversely all real statistics include point-separating indicators. -/
theorem point_law_iff (T : Z → Y) (a b : Z) :
    law (.point a) T = law (.point b) T ↔ T a = T b := by
  rw [← CardiacResearch.observational_equivalence_iff T a b]
  exact ⟨fun h f => congrFun h f, fun h => funext h⟩

/-- B2: I may index lead × time × repeat. Iso-loading is an explicit model
restriction. b contains fixed nuisance and e the joint error vector. -/
def traceObs (k b e : I → ℝ) (d r : ℝ) (i : I) := b i + k i * (d + r) + e i

theorem trace_equal (k b e : I → ℝ) (x : Share) :
    traceObs k b e 1 0 = traceObs k b e 0 1 ∧
    traceObs k b e 1 0 = traceObs k b e x.x (1 - x.x) := by
  constructor <;> funext i <;> unfold traceObs <;> ring

theorem unit_states (w : Share) (h : 0 < w.x) (h' : w.x < 1) :
    0 < 1 - w.x ∧ 1 - w.x < 1 ∧
    (1, (0:ℝ)) ≠ ((0:ℝ), 1) ∧ (1, (0:ℝ)) ≠ (w.x, 1 - w.x) ∧
    (0, (1:ℝ)) ≠ (w.x, 1 - w.x) := by
  refine ⟨by linarith, by linarith, ?_, ?_, ?_⟩
  · intro he; have he' := congrArg Prod.fst he; norm_num at he'
  · intro he; have he' : (1:ℝ) = w.x := congrArg Prod.fst he; linarith
  · intro he; have he' : (0:ℝ) = w.x := congrArg Prod.fst he; linarith

/-- B2 supplementary: V1 omitted pairwise distinctness of the three
unconstrained real solutions. This is purely algebraic, not physiology. -/
theorem scalar_distinct {a b y : ℝ} (ha : a ≠ 0) (hb : b ≠ 0) (hy : y ≠ 0) :
    (y/a, (0:ℝ)) ≠ ((0:ℝ), y/b) ∧
    (y/a, (0:ℝ)) ≠ (y/(2*a), y/(2*b)) ∧
    ((0:ℝ), y/b) ≠ (y/(2*a), y/(2*b)) := by
  refine ⟨fun h => div_ne_zero hy ha (congrArg Prod.fst h), ?_, ?_⟩
  · intro h
    exact div_ne_zero hy (mul_ne_zero two_ne_zero hb) (congrArg Prod.snd h.symm)
  · intro h
    exact div_ne_zero hy (mul_ne_zero two_ne_zero ha) (congrArg Prod.fst h.symm)

/-- B3: exactly the projection of the closed strip onto r, including
infeasible strips (empty identified sets) and point measurements. -/
theorem strip_iff {l u r : ℝ} (hlu : l ≤ u) :
    (0 ≤ r ∧ r ≤ 1 ∧ ∃ d : ℝ, 0 ≤ d ∧ d ≤ 1 ∧ l ≤ d + r ∧ d + r ≤ u) ↔
    max 0 (l - 1) ≤ r ∧ r ≤ min 1 u := by
  constructor
  · rintro ⟨h0,h1,d,hd,hd',hl,hu⟩
    exact ⟨max_le h0 (by linarith), le_min h1 (by linarith)⟩
  · rw [max_le_iff, le_min_iff]
    rintro ⟨⟨h0,hl⟩,h1,hu⟩
    refine ⟨h0,h1,max 0 (l-r),le_max_left _ _,max_le zero_le_one (by linarith),?_,?_⟩
    · linarith [le_max_right (0:ℝ) (l-r)]
    · exact (le_sub_iff_add_le.mp (max_le (by linarith) (by linarith)))

/-- B4: A person draws a pure class once, then a joint error trace.
The comparison person always has both components (if w interior).
All statistics of all recorded samples have the same expectation. -/
def mixedTrace (k b : I → ℝ) (w : Share) (noise : Lottery (I → ℝ))
    (f : (I → ℝ) → ℝ) : ℝ :=
  w.x * law noise (fun e => traceObs k b e 1 0) f +
  (1-w.x) * law noise (fun e => traceObs k b e 0 1) f

theorem mixture_law (k b : I → ℝ) (w : Share) (noise : Lottery (I → ℝ)) :
    mixedTrace k b w noise = law noise (fun e => traceObs k b e w.x (1-w.x)) := by
  funext f
  unfold mixedTrace
  have h1 : (fun e => traceObs k b e 1 0) = (fun e => traceObs k b e w.x (1-w.x)) :=
    funext fun e => (trace_equal k b e w).2
  have h2 : (fun e => traceObs k b e 0 1) = (fun e => traceObs k b e w.x (1-w.x)) :=
    funext fun e => (trace_equal k b e w).1.symm.trans (trace_equal k b e w).2
  rw [h1,h2]
  ring

theorem unequal_second_moment (a b : ℝ) (w : Share) (h : 0 < w.x)
    (h' : w.x < 1) (hne : a ≠ b) :
    (w.x*a + (1-w.x)*b)^2 < w.x*a^2 + (1-w.x)*b^2 := by
  have hx := mul_pos (mul_pos h (sub_pos.mpr h')) (sq_pos_of_ne_zero (sub_ne_zero.mpr hne))
  linarith only [hx]

/-- B5: unrestricted real latent and nuisance coordinates, any index sets.
For linear signals this is full column rank modulo nuisance. Additivity
is enough and is stated in difference form, so affine offsets cancel. -/
theorem rank_mod_nuisance {P N : Type} (A : (P → ℝ) → I → ℝ) (B : (N → ℝ) → I → ℝ)
    (hA : ∀ x y i, A (x-y) i = A x i - A y i)
    (hB : ∀ x y i, B (x-y) i = B x i - B y i) :
    (∀ x y s t, (∀ i, A x i + B s i = A y i + B t i) → x = y) ↔
    ∀ v w, (∀ i, A v i = B w i) → v = 0 := by
  constructor
  · intro h v w he
    apply h v 0 0 w
    intro i
    have hzA : A 0 i = 0 := by simpa using hA v v i
    have hzB : B 0 i = 0 := by simpa using hB w w i
    rw [hzA, hzB, he i, add_zero, zero_add]
  · intro h x y s t he
    apply sub_eq_zero.mp
    apply h (x-y) (t-s)
    intro i
    rw [hA, hB]
    linarith [he i]

/-- Explicit converse for the two-column, two-sample case. -/
theorem rank_two_iff (a b c d : ℝ) :
    (∀ x y z w : ℝ, a*x+b*y = a*z+b*w → c*x+d*y = c*z+d*w → x=z ∧ y=w) ↔
    a*d-b*c ≠ 0 := by
  refine ⟨?_, fun h _ _ _ _ h1 h2 => CardiacResearch.rank_two_identifiability h h1 h2⟩
  intro hi hzero
  obtain ⟨hb, ha⟩ := hi b (-a) 0 0 (by ring) (by linarith)
  obtain ⟨hd, hc⟩ := hi d (-c) 0 0 (by linarith) (by ring)
  obtain ⟨bad,_⟩ := hi 1 0 0 0 (by linarith) (by linarith)
  norm_num at bad

/-- Conditioning of one target coordinate for probes d+r,d+(1+δ)r.
The error is exactly the observed contrast error divided by δ. -/
theorem inverse_error (d r u v δ : ℝ) (h : δ ≠ 0) :
    ((d+(1+δ)*r+v) - (d+r+u))/δ - r = (v-u)/δ := by
  field_simp
  ring

theorem noise_bound (u v δ ε : ℝ) (h : δ ≠ 0) (hu : |u| ≤ ε) (hv : |v| ≤ ε) :
    |(v-u)/δ| ≤ 2*ε/|δ| ∧ |(ε - (-ε))/δ| = 2*ε/|δ| := by
  have hε := (abs_nonneg u).trans hu
  rw [abs_div, abs_div, show ε - -ε = 2 * ε by ring, abs_of_nonneg (by positivity : 0 ≤ 2*ε)]
  refine ⟨div_le_div_of_nonneg_right ?_ (abs_pos.mpr h).le, rfl⟩
  linarith [abs_sub_le v 0 u, sub_zero v, show |v-0| = |v| by simp, show |0-u| = |u| by simp]

/-- Local injectivity on each sign component does not imply global injectivity.
The first-order coefficient of the square map is nonzero off zero. -/
theorem nonlinear_fold :
    (∀ x h : ℝ, (x+h)^2 = x^2 + (2*x)*h + h^2) ∧
    (∀ x : ℝ, x ≠ 0 → 2*x ≠ 0) ∧
    (∀ x y : ℝ, 0 < x*y → x^2 = y^2 → x=y) ∧
    (-1:ℝ)^2 = (1:ℝ)^2 ∧ (-1:ℝ) ≠ 1 := by
  refine ⟨fun x h => by ring, fun _ hx => mul_ne_zero two_ne_zero hx, ?_, by norm_num, by norm_num⟩
  intro x y h e
  have hx : (x-y)*(x+y) = 0 := by linarith
  rcases mul_eq_zero.mp hx with a|a
  · exact sub_eq_zero.mp a
  · nlinarith [sq_nonneg x]

/-- B6: U, X, Y binary. Natural X=U, optional intervention overwrites X.
In one model Y responds to X, in the other Y depends directly on U. -/
def scm (direct : Bool) (intervention : Option Bool) (u : Bool) : Bool × Bool :=
  let x := intervention.getD u
  (x, if direct then x else u)

def coin : Lottery Bool := .mix halfS (.point true) (.point false)
def eventY (p : Bool × Bool) : ℝ := if p.2 then 1 else 0

theorem causal_laws :
    law coin (scm true none) = law coin (scm false none) ∧
    law coin (scm true (some true)) eventY = 1 ∧
    law coin (scm false (some true)) eventY = 1/2 ∧
    law coin (scm true (some true)) ≠ law coin (scm false (some true)) := by
  have direct : law coin (scm true (some true)) eventY = 1 := by
    norm_num [law, coin, E, halfS, scm, eventY, Function.comp]
  have spurious : law coin (scm false (some true)) eventY = 1/2 := by
    norm_num [law, coin, E, halfS, scm, eventY, Function.comp]
  refine ⟨rfl,direct,spurious,?_⟩
  intro h
  rw [h,spurious] at direct
  norm_num at direct

/-- U1 exact target recovery iff target is constant on observation fibres. -/
theorem target_iff (T : Z → Y) (g : Z → ℝ) :
    (∀ z z', T z = T z' → g z = g z') ↔ ∃ f : Y → ℝ, g = f ∘ T :=
  Function.factorsThrough_iff g

theorem half_gap (T : Z → Y) (g : Z → ℝ) (f : Y → ℝ) (a b : Z) (h : T a = T b) :
    |g a - g b|/2 ≤ max |g a - f (T a)| |g b - f (T b)| := by
  rw [h]
  have h1 := abs_sub_le (g a) (f (T b)) (g b)
  rw [abs_sub_comm (f (T b)) (g b)] at h1
  linarith [le_max_left |g a - f (T b)| |g b - f (T b)|,
    le_max_right |g a - f (T b)| |g b - f (T b)|]

/-- The expected-error analogue includes arbitrary finite measurement noise. -/
theorem law_gap {p q : Lottery Y} (h : E p = E q) (a b : ℝ) (f : Y → ℝ) :
    |a-b|/2 ≤ max (E p (fun y => |a - f y|)) (E q (fun y => |b - f y|)) := by
  rw [h]
  have aux := e_mono q (f := fun _ => |a-b|) (g := fun y => |a-f y|+|b-f y|)
    (fun y => by simpa only [abs_sub_comm (f y) b] using abs_sub_le a (f y) b)
  rw [e_const, e_add] at aux
  linarith [le_max_left (E q (fun y => |a - f y|)) (E q (fun y => |b - f y|)),
    le_max_right (E q (fun y => |a - f y|)) (E q (fun y => |b - f y|))]

/-- The test returns probability of declaring q. The two distributions
share a fraction w of their entire data-vector law. No iid assumption. -/
theorem test_overlap (p q common : Lottery Y) (w : Share)
    (φ : Y → ℝ) (hφ : ∀ y, 0 ≤ φ y ∧ φ y ≤ 1) :
    w.x/2 ≤ max (E (.mix w common p) φ) (E (.mix w common q) (fun y => 1-φ y)) := by
  have hp := e_mono p (f := fun _ => 0) (g := φ) (fun y => (hφ y).1)
  have hq := e_mono q (f := fun _ => 0) (g := fun y => 1-φ y)
    (fun y => sub_nonneg.mpr (hφ y).2)
  rw [e_const] at hp hq
  have aux : w.x ≤ E (.mix w common p) φ + E (.mix w common q) (fun y => 1-φ y) := by
    rw [E,E,e_sub common (fun _ => 1) φ,e_const]
    linarith [mul_nonneg (sub_nonneg.mpr w.hi) hp, mul_nonneg (sub_nonneg.mpr w.hi) hq]
  generalize E (.mix w common p) φ = a at *
  generalize E (.mix w common q) (fun y => 1-φ y) = b at *
  linarith [le_max_left a b, le_max_right a b]

end CardiacResearch.Mech
