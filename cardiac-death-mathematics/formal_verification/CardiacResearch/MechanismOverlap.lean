import CardiacResearch.MechanismMoments

/-! Full observable-law overlap for two competing finite latent laws.
The countermodels may have different error distributions. NO upper bound
on marginal error variances or on the real-valued readings is imposed. -/
noncomputable section
namespace CardiacResearch.Mech

abbrev Pair := ℝ × ℝ
def readings (d : Share) (e : Pair) : Pair := (d.x + e.1,d.x + e.2)
def repeatLaw (p : Lottery Share) (K : Errors) (f : Pair → ℝ) : ℝ :=
  E p (fun d => law (K d) (readings d) f)

def overlaps (p q : Lottery Share) (ρ : ℝ) : Prop :=
  ∃ K H : Errors, calibrated K ρ ∧ calibrated H ρ ∧ repeatLaw p K = repeatLaw q H

theorem overlap_necessary {p q : Lottery Share} {ρ : ℝ} (h : overlaps p q ρ) :
    E p Share.x = E q Share.x ∧ |E p joint - E q joint| ≤ 2*ρ := by
  obtain ⟨K,H,hK,hH,he⟩ := h
  obtain ⟨a,b,c⟩ := repeated_identity hK p
  obtain ⟨d,e,f⟩ := repeated_identity hH q
  have x : E p (firstRead K) = E q (firstRead H) := congrFun he Prod.fst
  have y : E p (crossRead K) = E q (crossRead H) :=
    congrFun he (fun z => z.1*(1-z.2))
  refine ⟨a.symm.trans (x.trans d), abs_le.mpr ?_⟩
  obtain ⟨cl,ch⟩ := abs_le.mp c
  obtain ⟨fl,fh⟩ := abs_le.mp f
  constructor <;> linarith

/-- Independently draw a share from the other model, center it, and
add (U,-k U), where U is a fair sign. -/
def branchNoise (m k : ℝ) (x : Share) : Lottery Pair :=
  .mix halfS (.point (x.x-m+1,x.x-m-k)) (.point (x.x-m-1,x.x-m+k))

def productNoise (m k : ℝ) : Lottery Share → Lottery Pair
| .point x => branchNoise m k x
| .mix w p q => .mix w (productNoise m k p) (productNoise m k q)

theorem product_eval (p : Lottery Share) (m k : ℝ) (f : Pair → ℝ) :
    E (productNoise m k p) f = E p (fun x => E (branchNoise m k x) f) := by
  induction p with
  | point => rfl
  | mix w _ _ a b => rw [productNoise,E,a,b,E]

def variance (p : Lottery Share) : ℝ := E p Share.x * (1-E p Share.x) - E p joint

theorem product_moments (p : Lottery Share) {m : ℝ} (hm : E p Share.x = m) (k : ℝ) :
    E (productNoise m k p) Prod.fst = 0 ∧ E (productNoise m k p) Prod.snd = 0 ∧
    E (productNoise m k p) cross = variance p - k := by
  have h1 : (fun x => E (branchNoise m k x) Prod.fst) = (fun x => x.x-m) := by
    funext x; simp only [E,branchNoise,halfS]; ring
  have h2 : (fun x => E (branchNoise m k x) Prod.snd) = (fun x => x.x-m) := by
    funext x; simp only [E,branchNoise,halfS]; ring
  have h3 : (fun x => E (branchNoise m k x) cross) =
      fun x => ((1-2*m)*x.x + (-1)*joint x) + (m^2-k) := by
    funext x; simp only [E,branchNoise,halfS,cross,joint]; ring
  rw [product_eval,product_eval,product_eval,h1,h2,h3,e_sub p Share.x (fun _ => m),
    e_const,e_add,e_lin p _ _ Share.x joint,e_const]
  unfold variance
  rw [hm]
  exact ⟨by ring,by ring,by ring⟩

theorem e_swap (p q : Lottery Share) (f : Share → Share → ℝ) :
    E p (fun x => E q (fun y => f x y)) = E q (fun y => E p (fun x => f x y)) := by
  induction p with
  | point => rfl
  | mix w r s a b =>
    simp only [E,a,b]
    exact (e_lin q w.x (1-w.x) (fun y => E r (fun x => f x y))
      (fun y => E s (fun x => f x y))).symm

theorem matching_laws (p q : Lottery Share) (m k : ℝ) :
    repeatLaw p (fun _ => productNoise m k q) = repeatLaw q (fun _ => productNoise m k p) := by
  funext f
  simp only [repeatLaw,law,product_eval]
  rw [e_swap]
  apply congrArg (E q)
  funext y
  apply congrArg (E p)
  funext x
  simp only [E,branchNoise,Function.comp_apply,readings]
  rw [show x.x + (y.x-m+1) = y.x + (x.x-m+1) by ring,
      show x.x + (y.x-m-k) = y.x + (x.x-m-k) by ring,
      show x.x + (y.x-m-1) = y.x + (x.x-m-1) by ring,
      show x.x + (y.x-m+k) = y.x + (x.x-m+k) by ring]

/-- B8. Pairwise intersection of *full joint probability law* sets.
This is not a characterization of which models fit a particular observed law. -/
theorem full_overlap_iff (p q : Lottery Share) (ρ : ℝ) :
    overlaps p q ρ ↔ E p Share.x = E q Share.x ∧ |E p joint - E q joint| ≤ 2*ρ := by
  refine ⟨overlap_necessary, ?_⟩
  rintro ⟨hm,hg⟩
  let m := E p Share.x
  let k := (variance p + variance q)/2
  obtain ⟨hp1,hp2,hp3⟩ := product_moments p (m := m) rfl k
  obtain ⟨hq1,hq2,hq3⟩ := product_moments q hm.symm k
  have hvar : variance p - variance q = E q joint - E p joint := by
    unfold variance; rw [hm]; ring
  obtain ⟨hl,hu⟩ := abs_le.mp hg
  refine ⟨fun _ => productNoise m k q, fun _ => productNoise m k p,
    fun _ => ⟨hq1,hq2,?_⟩,fun _ => ⟨hp1,hp2,?_⟩,matching_laws p q m k⟩
  · rw [hq3]; unfold k; exact abs_le.mpr (by constructor <;> linarith)
  · rw [hp3]; unfold k; exact abs_le.mpr (by constructor <;> linarith)

/-- A person in P has one active component. In Q every person has the
same share, hence both components when w is interior. -/
theorem pure_coupled_iff (w : Share) (ρ : ℝ) :
    overlaps (.mix w (.point oneS) (.point zeroS)) (.point w) ρ ↔ w.x*(1-w.x)/2 ≤ ρ := by
  rw [full_overlap_iff]
  simp only [E,joint,oneS,zeroS,mul_one,mul_zero,add_zero,sub_self,zero_mul,zero_sub,abs_neg,
    abs_of_nonneg (mul_nonneg w.lo (sub_nonneg.mpr w.hi))]
  exact ⟨fun h => by linarith [h.2], fun h => ⟨trivial,by linarith⟩⟩

theorem observable_gap (p q : Lottery Share) {ρ : ℝ} (h : overlaps p q ρ)
    (f : Pair → ℝ) :
    ∃ K H : Errors, calibrated K ρ ∧ calibrated H ρ ∧
      |E p both - E q both|/2 ≤ max
        (repeatLaw p K (fun z => |E p both - f z|))
        (repeatLaw q H (fun z => |E q both - f z|)) := by
  obtain ⟨K,H,hK,hH,he⟩ := h
  refine ⟨K,H,hK,hH,?_⟩
  rw [he]
  have hpoint : ∀ d : Share, |E p both - E q both| ≤
      law (H d) (readings d) (fun z => |E p both - f z|) +
      law (H d) (readings d) (fun z => |E q both - f z|) := by
    intro d
    unfold law
    rw [← e_add]
    refine le_trans (e_const (H d) _).symm.le (e_mono _ ?_)
    intro e
    simp only [Function.comp_apply]
    rw [abs_sub_comm (E q both) (f (readings d e))]
    exact abs_sub_le _ _ _
  have aux := e_mono q (f := fun _ => |E p both - E q both|)
    (g := fun d => law (H d) (readings d) (fun z => |E p both - f z|) +
      law (H d) (readings d) (fun z => |E q both - f z|)) hpoint
  rw [e_const,e_add] at aux
  unfold repeatLaw
  generalize E q (fun d => law (H d) (readings d) (fun z => |E p both - f z|)) = a at *
  generalize E q (fun d => law (H d) (readings d) (fun z => |E q both - f z|)) = b at *
  linarith [le_max_left a b,le_max_right a b]

/-- Product sampling on independent people, each supplying one pair. -/
def batch (p : Lottery Share) (K : Errors) : ℕ → (List Pair → ℝ) → ℝ
| 0, f => f []
| n+1, f => repeatLaw p K (fun z => batch p K n (fun zs => f (z :: zs)))

theorem product_law_equal {p q : Lottery Share} {K H : Errors}
    (h : repeatLaw p K = repeatLaw q H) (n : ℕ) : batch p K n = batch q H n := by
  induction n with
  | zero => rfl
  | succ n ih => funext f; simp only [batch, h, ih]

theorem batch_const (p : Lottery Share) (K : Errors) (n : ℕ) (c : ℝ) :
    batch p K n (fun _ => c) = c := by
  induction n with
  | zero => rfl
  | succ n ih => simp only [batch, ih, repeatLaw, law, Function.comp_def, e_const]

theorem batch_add (p : Lottery Share) (K : Errors) (n : ℕ) (f g : List Pair → ℝ) :
    batch p K n (fun z => f z + g z) = batch p K n f + batch p K n g := by
  induction n generalizing f g with
  | zero => rfl
  | succ n ih =>
    simp only [batch, ih, repeatLaw, law, Function.comp_def, e_add]

/-- At or above the sharp covariance threshold, one pair of admissible
nuisance models defeats every sample size and every randomized test.
This is worst-case, not a conclusion for a known fixed error law. -/
theorem no_uniform_test (w : Share) {ρ : ℝ} (h : w.x*(1-w.x)/2 ≤ ρ) :
    let p : Lottery Share := .mix w (.point oneS) (.point zeroS)
    let q : Lottery Share := .point w
    ∃ K H : Errors, calibrated K ρ ∧ calibrated H ρ ∧ ∀ (n : ℕ) (φ : List Pair → ℝ),
      (∀ z, 0 ≤ φ z ∧ φ z ≤ 1) →
      1/2 ≤ max (batch p K n φ) (batch q H n (fun z => 1-φ z)) := by
  dsimp only
  obtain ⟨K,H,hK,hH,he⟩ := (pure_coupled_iff w ρ).mpr h
  refine ⟨K,H,hK,hH,fun n φ _ => ?_⟩
  rw [product_law_equal he n]
  have aux := batch_add (.point w) H n φ (fun z => 1-φ z)
  simp only [add_sub_cancel] at aux
  rw [batch_const] at aux
  generalize batch (.point w) H n φ = a at *
  generalize batch (.point w) H n (fun z => 1-φ z) = b at *
  linarith [le_max_left a b, le_max_right a b]

end CardiacResearch.Mech
