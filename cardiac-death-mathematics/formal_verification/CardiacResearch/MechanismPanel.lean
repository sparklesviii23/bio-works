import CardiacResearch.MechanismOverlap
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Data.Fintype.Fin
import Mathlib.Algebra.BigOperators.Fin

/-! B10. Exact finite-panel separation boundary under both marginal
variance and pairwise error covariance caps. n indexes readings within one person. -/
noncomputable section
namespace CardiacResearch.Mech

variable {n : ℕ}

theorem finite_uniform {I Y : Type} (s : Finset I) (x : I → Y) (hs : s.Nonempty) :
    ∃ p : Lottery Y, ∀ f : Y → ℝ, (s.card:ℝ)*E p f = ∑ i ∈ s, f (x i) := by
  classical
  induction s using Finset.induction_on with
  | empty => simp at hs
  | insert i s hi ih =>
    by_cases h : s.Nonempty
    · obtain ⟨p,hp⟩ := ih h
      have hpos : 0 < (s.card:ℝ)+1 := by positivity
      let w : Share := ⟨1/((s.card:ℝ)+1),by positivity,by rw [div_le_iff₀ hpos]; simp⟩
      refine ⟨.mix w (.point (x i)) p, fun f => ?_⟩
      rw [Finset.card_insert_of_notMem hi, Nat.cast_add,Nat.cast_one, Finset.sum_insert hi,
        E, E, ← hp f]
      simp only [w]
      field_simp
      ring
    · have he := not_not.mp (mt Finset.nonempty_iff_ne_empty.mpr h)
      subst s
      exact ⟨.point (x i),fun f => by simp [E]⟩

theorem e_sum {Y : Type} (p : Lottery Y) (f : Fin n → Y → ℝ) :
    E p (fun y => ∑ i, f i y) = ∑ i, E p (f i) := by
  induction p with
  | point => rfl
  | mix w _ _ a b => simp only [E,a,b,Finset.mul_sum,Finset.sum_add_distrib]

abbrev ReadVec (n : ℕ) := Fin n → ℝ

def covAt (p : Lottery (ReadVec n)) (m : ℝ) (i j : Fin n) : ℝ :=
  E p (fun y => (y i-m)*(y j-m))

def panelOK (p : Lottery (ReadVec n)) (m V ρ : ℝ) : Prop :=
  (∀ i, E p (fun y => y i) = m) ∧ (∀ i, covAt p m i i ≤ V) ∧
  ∀ i j, i ≠ j → |covAt p m i j| ≤ ρ

/-- An outcome law under the pure mixture, conditional on D=1 or 0.
The combined tree is itself a candidate law for the constant-D model,
so the definition enforces equality of the entire observed distribution. -/
def panelOverlap (n : ℕ) (w : Share) (V ρ : ℝ) : Prop :=
  ∃ p q : Lottery (ReadVec n), panelOK p 1 V ρ ∧ panelOK q 0 V ρ ∧
    panelOK (.mix w p q) w.x V ρ

theorem cov_recenter (p : Lottery (ReadVec n)) (d m : ℝ)
    (h : ∀ i, E p (fun y => y i) = d) (i j : Fin n) :
    covAt p m i j = covAt p d i j + (d-m)^2 := by
  have he : (fun y : ReadVec n => (y i-m)*(y j-m)) =
      (fun y => (y i-d)*(y j-d) + (((d-m)*y i + (d-m)*y j) + (m^2-d^2))) := by
    funext y; ring
  unfold covAt
  rw [he,e_add,e_add,e_const,e_lin p _ _ (fun y => y i) (fun y => y j),h i,h j]
  ring

theorem mixed_cov (p q : Lottery (ReadVec n)) (w : Share)
    (hp : ∀ i, E p (fun y => y i) = 1) (hq : ∀ i, E q (fun y => y i) = 0)
    (i j : Fin n) :
    covAt (.mix w p q) w.x i j = joint w + (w.x*covAt p 1 i j + (1-w.x)*covAt q 0 i j) := by
  change w.x * covAt p w.x i j + (1-w.x) * covAt q w.x i j = _
  rw [cov_recenter p 1 _ hp,cov_recenter q 0 _ hq]
  unfold joint
  ring

theorem cov_sum_nonneg (p : Lottery (ReadVec n)) (m : ℝ) :
    0 ≤ ∑ i, ∑ j, covAt p m i j := by
  have h := e_mono p (f := fun _ => 0)
    (g := fun y => (∑ i, (y i - m))*(∑ j, (y j - m)))
    (fun y => mul_self_nonneg _)
  rw [e_const] at h
  simp only [Finset.sum_mul,Finset.mul_sum] at h
  unfold covAt
  rw [Finset.sum_comm]
  simpa only [e_sum] using h

theorem covariance_cap {A : Fin n → Fin n → ℝ} (hn : 0 < n) (h : 0 ≤ ∑ i, ∑ j, A i j)
    {b a : ℝ} (hd : ∀ i, A i i ≤ b) (ho : ∀ i j, i ≠ j → A i j ≤ a) :
    0 ≤ b + ((n:ℝ)-1)*a := by
  have hr : ∀ i, ∑ j, A i j ≤ b+((n:ℝ)-1)*a := by
    intro i
    calc
      _ ≤ ∑ j : Fin n, ((if j=i then b-a else 0)+a) := by
        apply Finset.sum_le_sum
        intro j _
        by_cases e : j=i
        · subst j; simpa using hd i
        · simp only [ite_eq_right e,zero_add]; exact ho i j (Ne.symm e)
      _ = _ := by simp [Finset.sum_add_distrib]; ring
  have hsum := h.trans (Finset.sum_le_sum (s := Finset.univ) (fun i _ => hr i))
  simp only [Finset.sum_const,Finset.card_univ,Fintype.card_fin,nsmul_eq_mul] at hsum
  exact nonneg_of_mul_nonneg_right hsum (Nat.cast_pos.mpr hn)

theorem panel_necessary {w : Share} {V ρ : ℝ} (hn : 2 ≤ n) (h : panelOverlap n w V ρ) :
    joint w ≤ 2*ρ ∧ joint w + ((n:ℝ)-1)*max 0 (joint w-ρ) ≤ V := by
  obtain ⟨p,q,hp,hq,hc⟩ := h
  let A := fun i j => w.x*covAt p 1 i j + (1-w.x)*covAt q 0 i j
  have hsum : 0 ≤ ∑ i, ∑ j, A i j := by
    simp only [A,Finset.sum_add_distrib,← Finset.mul_sum]
    exact add_nonneg (mul_nonneg w.lo (cov_sum_nonneg p 1))
      (mul_nonneg (sub_nonneg.mpr w.hi) (cov_sum_nonneg q 0))
  have hd : ∀ i, A i i ≤ V - joint w := by
    intro i
    have hh := hc.2.1 i
    rw [mixed_cov p q w hp.1 hq.1] at hh
    unfold A
    linarith
  have ho : ∀ i j, i ≠ j → A i j ≤ ρ - joint w := by
    intro i j hne
    have hh := (abs_le.mp (hc.2.2 i j hne)).2
    rw [mixed_cov p q w hp.1 hq.1] at hh
    unfold A
    linarith
  let i : Fin n := ⟨0,by omega⟩
  let j : Fin n := ⟨1,by omega⟩
  have hne : i ≠ j := by intro e; have h' := congrArg Fin.val e; simp [i,j] at h'
  have hl : -ρ ≤ A i j := by
    have hx := mul_le_mul_of_nonneg_left (abs_le.mp (hp.2.2 i j hne)).1 w.lo
    have hy := mul_le_mul_of_nonneg_left (abs_le.mp (hq.2.2 i j hne)).1 (sub_nonneg.mpr w.hi)
    unfold A
    linarith only [hx,hy]
  refine ⟨by linarith [ho i j hne],?_⟩
  rcases le_total (joint w-ρ) 0 with ha|ha
  · rw [max_eq_left ha, mul_zero,add_zero]
    have aux : ∀ r : Lottery (ReadVec n), ∀ d, 0 ≤ covAt r d i i := by
      intro r d
      unfold covAt
      exact (e_const r 0).symm.le.trans (e_mono r fun y => mul_self_nonneg _)
    have hA : 0 ≤ A i i := add_nonneg (mul_nonneg w.lo (aux p 1))
      (mul_nonneg (sub_nonneg.mpr w.hi) (aux q 0))
    linarith [hd i]
  · rw [max_eq_right ha]
    linarith only [covariance_cap (by omega : 0 < n) hsum hd ho]

/-- Regular simplex covariance witnesses from a single uniform index.
The formula also covers zero noise. -/
theorem simplex_panel (hn : 0 < n) (d a : ℝ) (ha : 0 ≤ a) :
    ∃ p : Lottery (ReadVec n), (∀ i, E p (fun y => y i) = d) ∧
      (∀ i, covAt p d i i = ((n:ℝ)-1)*a) ∧
      ∀ i j, i ≠ j → covAt p d i j = -a := by
  let b := Real.sqrt a
  let x : Fin n → ReadVec n := fun k i => (d-b) + (if k=i then (n:ℝ)*b else 0)
  have he : (Finset.univ : Finset (Fin n)).Nonempty := ⟨⟨0,hn⟩, Finset.mem_univ _⟩
  have hn' : 0 < (n:ℝ) := Nat.cast_pos.mpr hn
  obtain ⟨p,hp⟩ := finite_uniform _ x he
  simp only [Finset.card_univ,Fintype.card_fin] at hp
  have hb : b^2 = a := Real.sq_sqrt ha
  refine ⟨p,?_,?_,?_⟩
  · intro i
    apply mul_left_cancel₀ hn'.ne'
    rw [hp]
    simp [x,Finset.sum_add_distrib]
  · intro i
    have form : ∀ k, (x k i-d)*(x k i-d) =
        b^2 + (if k=i then ((n:ℝ)^2-2*n)*b^2 else 0) := by
      intro k
      unfold x
      split <;> ring
    apply mul_left_cancel₀ hn'.ne'
    unfold covAt
    rw [hp]
    simp [form,Finset.sum_add_distrib,hb]
    ring
  · intro i j hne
    have form : ∀ k, (x k i-d)*(x k j-d) =
        b^2 + (if k=i then -(n:ℝ)*b^2 else 0) + (if k=j then -(n:ℝ)*b^2 else 0) := by
      intro k
      unfold x
      by_cases hki : k=i
      · subst k; simp [hne]; ring
      · by_cases hkj : k=j
        · subst k; simp [hki]; ring
        · simp [hki,hkj]; ring
    apply mul_left_cancel₀ hn'.ne'
    unfold covAt
    rw [hp]
    simp [form,Finset.sum_add_distrib,hb]

/-- B10. The full n-reading distributions can coincide exactly up to this
boundary. Bounded readings, identical error laws, additional moments or
conditional independence are different experiments. -/
theorem panel_iff (w : Share) (V ρ : ℝ) (hn : 2 ≤ n) :
    panelOverlap n w V ρ ↔ joint w ≤ 2*ρ ∧
      joint w + ((n:ℝ)-1)*max 0 (joint w-ρ) ≤ V := by
  refine ⟨panel_necessary hn,?_⟩
  rintro ⟨hρ,hV⟩
  let a := max 0 (joint w-ρ)
  have ha : 0 ≤ a := le_max_left _ _
  have hv : 0 ≤ joint w := mul_nonneg w.lo (sub_nonneg.mpr w.hi)
  have haρ : a ≤ ρ := max_le (by linarith) (by linarith)
  have hav : joint w-ρ ≤ a := le_max_right _ _
  change joint w + ((n:ℝ)-1)*a ≤ V at hV
  obtain ⟨p,hp,dp,op⟩ := simplex_panel (by omega : 0<n) 1 a ha
  obtain ⟨q,hq,dq,oq⟩ := simplex_panel (by omega : 0<n) 0 a ha
  refine ⟨p,q,⟨hp,?_,?_⟩,⟨hq,?_,?_⟩,?_,?_,?_⟩
  · intro i; rw [dp]; linarith
  · intro i j h; rw [op i j h,abs_neg,abs_of_nonneg ha]; exact haρ
  · intro i; rw [dq]; linarith
  · intro i j h; rw [oq i j h,abs_neg,abs_of_nonneg ha]; exact haρ
  · intro i; rw [E,hp,hq]; ring
  · intro i; rw [mixed_cov p q w hp hq,dp,dq]; linarith only [hV]
  · intro i j h; rw [mixed_cov p q w hp hq,op i j h,oq i j h]
    exact abs_le.mpr (by constructor <;> linarith)

theorem panel_certificate :
    panelOverlap 2 halfS (3/8) (1/8) ∧ ¬panelOverlap 3 halfS (3/8) (1/8) := by
  rw [panel_iff _ _ _ (by decide : 2 ≤ 2),panel_iff _ _ _ (by decide : 2 ≤ 3)]
  norm_num [joint,halfS,max_def]

end CardiacResearch.Mech
