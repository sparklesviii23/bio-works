/-
The inequalities of a pseudoknot certificate, as a computation that the kernel evaluates (`validCheckK`), and the proof that a
passing check gives the inequalities of `ValidK` (`validK_of_check`).  The pseudoknot cores are checked against every shape:
all positions and lengths of the stems, with the gap rows standing for all gap contents.
Author: Pomirleanu Vlad-Andrei
-/
import ComplexKnots.Sound
namespace ComplexKnots
open Turner (Base SS allFrom allFrom_spec)
open FullTurner (Loops Ctx Cert Valid RowValid validCheck valid_of_check)

namespace KM
section Check
variable (K : KM) (n : Nat) (d : KCert)

/-! ## Loops over stem lengths -/

/-- `f a` for the lengths `a₀ ≤ a < a₀ + c` of the stems from the pair `(i, j)`; the loop stops at the first length
without a stem (stems of all larger lengths are missing too, `stemOK_le`). -/
def stemAll (i j : Nat) (f : Nat → Bool) : Nat → Nat → Bool
  | 0, _ => true
  | c + 1, a => !K.stemOK a i j || (f a && stemAll i j f c (a + 1))

/-! ## Gap rows -/

def gapCheck : Bool :=
  allFrom (fun e => decide (d.G e e ≤ 0) && allFrom (fun i =>
    decide (d.G i e ≤ beta₃ + d.G (i + 1) e) &&
    allFrom (fun k => !K.pair i k || decide (d.G i e ≤ beta₂ + K.term i k + d.c.V i k + d.G (k + 1) e)) (e - (i + 1)) (i + 1)) e 0) (n + 1) 0

/-! ## Pseudoknot cores -/

/-- Lower bound for an H-type with the stems `(i, e, a)` and `(s, j, b)`. -/
def hLB (i e a s j b : Nat) : Int :=
  beta₂ * 2 + (K.stemE a i e + K.stemE b s j) + (d.G (i + a) s + d.G (s + b) (e - a + 1) + d.G (e + 1) (j - b + 1))

/-- Lower bound for a kissing hairpin with the stems `(i, e, a)`, `(s, t, b)`, `(u, j, c)`. -/
def kLB (i e a s t b u j c : Nat) : Int :=
  beta₂ * 3 + (K.stemE a i e + (K.stemE b s t + K.stemE c u j)) +
    (d.G (i + a) s + (d.G (s + b) (e - a + 1) + (d.G (e + 1) u + (d.G (u + c) (t - b + 1) + d.G (t + 1) (j - c + 1)))))

/-- All H-types with first site `i`. -/
def hCheck (i : Nat) : Bool :=
  allFrom (fun e => !K.pair i e || allFrom (fun s => allFrom (fun j => !K.pair s j ||
    K.stemAll i e (fun a => !decide (i + a ≤ s) || K.stemAll s j (fun b =>
      !(decide (s + b ≤ e - a + 1) && decide (e + 1 ≤ j - b + 1)) || decide (d.N i j ≤ K.hLB d i e a s j b))
      (n + 1) 1) (n + 1) 1) (n - (e + 1)) (e + 1)) (e - (i + 1)) (i + 1)) (n - (i + 1)) (i + 1)

/-- All kissing hairpins with the first stem from the pair `(i, e)`. -/
def kCheckE (i e : Nat) : Bool :=
  !K.pair i e || allFrom (fun u => allFrom (fun j => !K.pair u j ||
    allFrom (fun s => allFrom (fun t => !K.pair s t ||
      K.stemAll i e (fun a => !decide (i + a ≤ s) || K.stemAll s t (fun b =>
        !decide (s + b ≤ e - a + 1) || K.stemAll u j (fun c =>
          !(decide (u + c ≤ t - b + 1) && decide (t + 1 ≤ j - c + 1)) || decide (d.N i j ≤ K.kLB d i e a s t b u j c))
          (n + 1) 1) (n + 1) 1) (n + 1) 1) (j - (u + 1)) (u + 1)) (e - (i + 1)) (i + 1)) (n - (u + 1)) (u + 1)) (n - (e + 1)) (e + 1)

/-- All kissing hairpins with first site `i`. -/
def kCheck (i : Nat) : Bool := allFrom (fun e => K.kCheckE n d i e) (n - (i + 1)) (i + 1)

def knotCheck : Bool := allFrom (fun i => K.hCheck n d i && K.kCheck n d i) n 0

/-! ## Helices and rows -/

def pairCheckK (i j : Nat) : Bool :=
  !K.pair i j ||
  (decide (d.V i j ≤ K.hairpin i j) &&
   decide (d.V i j ≤ K.mlClose i j + d.R 2 (i + 1) j) &&
   decide (d.W i ≤ K.ext i j + d.V i j + d.W (j + 1)) &&
   allFrom (fun k => allFrom (fun l => !K.pair k l || decide (d.V i j ≤ K.interior i j k l + d.V k l)) (j - (k + 1)) (k + 1)) (j - (i + 1)) (i + 1) &&
   allFrom (fun e => allFrom (fun m => decide (d.R m i e ≤ K.mlBranch i j + d.V i j + d.R (m - 1) (j + 1) e)) 3 0) (n - j) (j + 1))

/-- Rows: unpaired sites, pseudoknots in multiloops and in the exterior loop. -/
def rowCheckK : Bool :=
  decide (d.W n ≤ 0) &&
  allFrom (fun e => decide (d.R 0 e e ≤ 0)) (n + 1) 0 &&
  allFrom (fun i => decide (d.W i ≤ d.W (i + 1)) &&
    allFrom (fun e => allFrom (fun m => decide (d.R m i e ≤ K.mlUnp + d.R m (i + 1) e)) 3 0) (n - i) (i + 1) &&
    allFrom (fun q => decide (d.W i ≤ K.kExt + d.N i q + d.W (q + 1)) &&
      allFrom (fun e => allFrom (fun m => decide (d.R m i e ≤ K.kML + d.N i q + d.R (m - 2) (q + 1) e)) 3 0) (n - q) (q + 1))
      (n - (i + 1)) (i + 1)) n 0

def validCheckK : Bool :=
  validCheck K.toLoops n d.c && K.gapCheck n d && K.knotCheck n d && K.rowCheckK n d &&
  allFrom (fun i => allFrom (fun j => K.pairCheckK n d i j) (n - (i + 1)) (i + 1)) n 0

end Check
end KM

/-! ## Assembling a check from separately checked parts -/

theorem and_step {a b : Bool} (h1 : a = true) (h2 : b = true) : (a && b) = true := by rw [h1, h2]; rfl

theorem allFrom_step {p : Nat → Bool} {c s : Nat} (h1 : p s = true) (h2 : allFrom p c (s + 1) = true) :
    allFrom p (c + 1) s = true := by
  simp only [allFrom, h1, h2, Bool.and_self]

theorem allFrom_zero (p : Nat → Bool) (s : Nat) : allFrom p 0 s = true := rfl

/-! ## Soundness of the check -/

section Sound
variable {K : KM} {n : Nat} {d : KCert}

theorem stemOK_of_knot {i : Nat} {k : Knot} (h : K.knotOK i k = true) : ∀ s ∈ k.stems i, K.stemOK s.2.2 s.1 s.2.1 = true := by
  simp only [KM.knotOK, Bool.and_eq_true, List.all_eq_true] at h; exact h.1.2

theorem gapOK_of_knot {i : Nat} {k : Knot} (h : K.knotOK i k = true) : ∀ g ∈ k.gaps i, K.ok g.1 g.2 = true := by
  simp only [KM.knotOK, Bool.and_eq_true, List.all_eq_true] at h; exact h.2

theorem stemAll_spec {i j : Nat} {f : Nat → Bool} : ∀ {c a₀ : Nat}, K.stemAll i j f c a₀ = true →
    ∀ a, a₀ ≤ a → a < a₀ + c → K.stemOK a i j = true → f a = true
  | 0, _, _, a, h1, h2, _ => absurd h2 (by omega)
  | c + 1, a₀, h, a, h1, h2, hs => by
    simp only [KM.stemAll, Bool.or_eq_true, Bool.not_eq_true', Bool.and_eq_true] at h
    rcases h with h | ⟨hf, hr⟩
    · rw [K.stemOK_false h1 h] at hs; exact absurd hs (by decide)
    · by_cases ha : a = a₀
      · exact ha ▸ hf
      · exact stemAll_spec hr a (by omega) (by omega) hs

theorem stemOK_pair {m i j : Nat} (h : K.stemOK m i j = true) (hm : 1 ≤ m) : K.pair i j = true := by
  obtain ⟨m', rfl⟩ : ∃ m', m = m' + 1 := ⟨m - 1, by omega⟩
  simp only [KM.stemOK, Bool.and_eq_true] at h; exact h.1

theorem knot_valid (hss : Valid K.toLoops n d.c)
    (hgap : ∀ e, e ≤ n → RowValid K.toLoops d.c.V K.gapCtx (fun _ i => d.G i e) e)
    (hk : K.knotCheck n d = true) : ∀ i k, i + k.size ≤ n → K.knotOK i k = true → d.N i (i + k.size - 1) ≤ K.coreE i k := by
  intro i k hn hok
  have gb : ∀ {x : Nat} {g : SS}, x + g.size ≤ n → K.ok x g = true → d.G x (x + g.size) ≤ K.gapE x g := by
    intro x g h1 h2
    have := FullTurner.forest_bound (hgap (x + g.size) h1) g x 0 rfl h2 (FullTurner.arcs_bound hss g x h1 h2) (by omega) (by omega)
    simpa [KM.gapE] using this
  have hs := stemOK_of_knot hok
  have hg := gapOK_of_knot hok
  have hpr : k.proper = true := by simp only [KM.knotOK, Bool.and_eq_true] at hok; exact hok.1.1
  have hci := allFrom_spec hk i (by omega) (by have := Knot.size_ge hpr; omega)
  simp only [Bool.and_eq_true] at hci
  cases k with
  | H a b g₁ g₂ g₃ =>
    simp only [Knot.proper, Bool.and_eq_true, Nat.ble_eq] at hpr
    simp only [Knot.stems, Knot.gaps, List.mem_cons, List.mem_nil_iff, or_false, forall_eq_or_imp, forall_eq] at hs hg
    simp only [Knot.size] at hn ⊢
    -- positions
    obtain ⟨s, hsdef⟩ : ∃ s, i + a + g₁.size = s := ⟨_, rfl⟩
    simp only [hsdef] at hs hg ⊢
    obtain ⟨e, hedef⟩ : ∃ e, s + b + g₂.size + a - 1 = e := ⟨_, rfl⟩
    simp only [hedef] at hs hg ⊢
    obtain ⟨j, hjdef⟩ : ∃ j, e + g₃.size + b = j := ⟨_, rfl⟩
    simp only [hjdef] at hs hg ⊢
    have hj : i + (2 * a + 2 * b + g₁.size + g₂.size + g₃.size) - 1 = j := by omega
    rw [hj]
    have p1 := stemOK_pair hs.1 hpr.1
    have p2 := stemOK_pair hs.2 hpr.2
    have c1 := allFrom_spec hci.1 e (by omega) (by omega)
    simp only [p1, Bool.not_true, Bool.false_or] at c1
    have c2 := allFrom_spec (allFrom_spec c1 s (by omega) (by omega)) j (by omega) (by omega)
    simp only [p2, Bool.not_true, Bool.false_or] at c2
    have c3 := stemAll_spec c2 a (by omega) (by omega) hs.1
    simp only [decide_eq_true (show i + a ≤ s by omega), Bool.not_true, Bool.false_or] at c3
    have c4 := stemAll_spec c3 b (by omega) (by omega) hs.2
    simp only [Bool.and_true, decide_eq_true (show s + b ≤ e - a + 1 by omega), decide_eq_true (show e + 1 ≤ j - b + 1 by omega),
      Bool.not_true, Bool.false_or, decide_eq_true_eq] at c4
    have q1 := gb (x := i + a) (g := g₁) (by omega) hg.1
    have q2 := gb (x := s + b) (g := g₂) (by omega) hg.2.1
    have q3 := gb (x := e + 1) (g := g₃) (by omega) hg.2.2
    rw [show i + a + g₁.size = s by omega] at q1
    rw [show s + b + g₂.size = e - a + 1 by omega] at q2
    rw [show e + 1 + g₃.size = j - b + 1 by omega] at q3
    simp only [KM.coreE, Knot.nstems, Knot.stems, Knot.gaps, List.map_cons, List.map_nil, List.sum_cons, List.sum_nil]
    simp only [KM.hLB] at c4
    simp only [hsdef, hedef, hjdef]
    omega
  | K a b c g₁ g₂ g₃ g₄ g₅ =>
    simp only [Knot.proper, Bool.and_eq_true, Nat.ble_eq] at hpr
    simp only [Knot.stems, Knot.gaps, List.mem_cons, List.mem_nil_iff, or_false, forall_eq_or_imp, forall_eq] at hs hg
    simp only [Knot.size] at hn ⊢
    obtain ⟨s, hsdef⟩ : ∃ s, i + a + g₁.size = s := ⟨_, rfl⟩
    simp only [hsdef] at hs hg ⊢
    obtain ⟨e, hedef⟩ : ∃ e, s + b + g₂.size + a - 1 = e := ⟨_, rfl⟩
    simp only [hedef] at hs hg ⊢
    obtain ⟨u, hudef⟩ : ∃ u, e + 1 + g₃.size = u := ⟨_, rfl⟩
    simp only [hudef] at hs hg ⊢
    obtain ⟨t, htdef⟩ : ∃ t, u + c + g₄.size + b - 1 = t := ⟨_, rfl⟩
    simp only [htdef] at hs hg ⊢
    obtain ⟨j, hjdef⟩ : ∃ j, t + g₅.size + c = j := ⟨_, rfl⟩
    simp only [hjdef] at hs hg ⊢
    have hj : i + (2 * a + 2 * b + 2 * c + g₁.size + g₂.size + g₃.size + g₄.size + g₅.size) - 1 = j := by omega
    rw [hj]
    have p1 := stemOK_pair hs.1 hpr.1.1
    have p2 := stemOK_pair hs.2.1 hpr.1.2
    have p3 := stemOK_pair hs.2.2 hpr.2
    have c1 := allFrom_spec hci.2 e (by omega) (by omega)
    simp only [KM.kCheckE, p1, Bool.not_true, Bool.false_or] at c1
    have c2 := allFrom_spec (allFrom_spec c1 u (by omega) (by omega)) j (by omega) (by omega)
    simp only [p3, Bool.not_true, Bool.false_or] at c2
    have c3 := allFrom_spec (allFrom_spec c2 s (by omega) (by omega)) t (by omega) (by omega)
    simp only [p2, Bool.not_true, Bool.false_or] at c3
    have c4 := stemAll_spec c3 a (by omega) (by omega) hs.1
    simp only [decide_eq_true (show i + a ≤ s by omega), Bool.not_true, Bool.false_or] at c4
    have c5 := stemAll_spec c4 b (by omega) (by omega) hs.2.1
    simp only [decide_eq_true (show s + b ≤ e - a + 1 by omega), Bool.not_true, Bool.false_or] at c5
    have c6 := stemAll_spec c5 c (by omega) (by omega) hs.2.2
    simp only [Bool.and_true, decide_eq_true (show u + c ≤ t - b + 1 by omega), decide_eq_true (show t + 1 ≤ j - c + 1 by omega),
      Bool.not_true, Bool.false_or, decide_eq_true_eq] at c6
    have q1 := gb (x := i + a) (g := g₁) (by omega) hg.1
    have q2 := gb (x := s + b) (g := g₂) (by omega) hg.2.1
    have q3 := gb (x := e + 1) (g := g₃) (by omega) hg.2.2.1
    have q4 := gb (x := u + c) (g := g₄) (by omega) hg.2.2.2.1
    have q5 := gb (x := t + 1) (g := g₅) (by omega) hg.2.2.2.2
    rw [show i + a + g₁.size = s by omega] at q1
    rw [show s + b + g₂.size = e - a + 1 by omega] at q2
    rw [show e + 1 + g₃.size = u by omega] at q3
    rw [show u + c + g₄.size = t - b + 1 by omega] at q4
    rw [show t + 1 + g₅.size = j - c + 1 by omega] at q5
    simp only [KM.coreE, Knot.nstems, Knot.stems, Knot.gaps, List.map_cons, List.map_nil, List.sum_cons, List.sum_nil]
    simp only [KM.kLB] at c6
    simp only [hsdef, hedef, hudef, htdef, hjdef]
    omega

theorem gap_valid (h : K.gapCheck n d = true) : ∀ e, e ≤ n → RowValid K.toLoops d.c.V K.gapCtx (fun _ i => d.G i e) e := by
  intro e he
  have h1 := allFrom_spec h e (by omega) (by omega)
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h1
  refine ⟨h1.1, fun m i _ hi => ?_, fun m i k _ hik hk hp => ?_⟩
  · have h2 := allFrom_spec h1.2 i (by omega) (by omega)
    simp only [Bool.and_eq_true, decide_eq_true_eq] at h2
    simpa [KM.gapCtx] using h2.1
  · have h2 := allFrom_spec h1.2 i (by omega) (by omega)
    simp only [Bool.and_eq_true, decide_eq_true_eq] at h2
    have h3 := allFrom_spec h2.2 k (by omega) (by omega)
    simp only [hp, Bool.not_true, Bool.false_or, decide_eq_true_eq] at h3
    simp only [KM.gapCtx]; omega

/-- **A passing check gives the inequalities of a valid certificate.** -/
theorem validK_of_check (h : K.validCheckK n d = true) : ValidK K n d := by
  simp only [KM.validCheckK, Bool.and_eq_true] at h
  obtain ⟨⟨⟨⟨hss, hgap⟩, hkn⟩, hrow⟩, hp⟩ := h
  have hss' := valid_of_check hss
  have hgap' := gap_valid hgap
  simp only [KM.rowCheckK, Bool.and_eq_true] at hrow
  obtain ⟨⟨hw, hr0⟩, hu⟩ := hrow
  have pc : ∀ i j, i < j → j < n → K.pair i j = true →
      (d.V i j ≤ K.hairpin i j) ∧ (d.V i j ≤ K.mlClose i j + d.R 2 (i + 1) j) ∧ (d.W i ≤ K.ext i j + d.V i j + d.W (j + 1)) ∧
      (∀ k l, i < k → k < l → l < j → K.pair k l = true → d.V i j ≤ K.interior i j k l + d.V k l) ∧
      (∀ e m, j < e → e ≤ n → m ≤ 2 → d.R m i e ≤ K.mlBranch i j + d.V i j + d.R (m - 1) (j + 1) e) := by
    intro i j hij hj hc
    have h1 := allFrom_spec (allFrom_spec hp i (by omega) (by omega)) j (by omega) (by omega)
    simp only [KM.pairCheckK, hc, Bool.not_true, Bool.false_or, Bool.and_eq_true, decide_eq_true_eq] at h1
    obtain ⟨⟨⟨⟨a1, a2⟩, a3⟩, a4⟩, a5⟩ := h1
    refine ⟨a1, a2, a3, fun k l h1 h2 h3 hp' => ?_, fun e m h1 h2 h3 => ?_⟩
    · have := allFrom_spec (allFrom_spec a4 k (by omega) (by omega)) l (by omega) (by omega)
      simpa [hp'] using this
    · exact of_decide_eq_true (allFrom_spec (allFrom_spec a5 e (by omega) (by omega)) m (by omega) (by omega))
  have hu' : ∀ i, i < n → d.W i ≤ d.W (i + 1) ∧ (∀ e m, i < e → e ≤ n → m ≤ 2 → d.R m i e ≤ K.mlUnp + d.R m (i + 1) e) ∧
      (∀ q, i < q → q < n → d.W i ≤ K.kExt + d.N i q + d.W (q + 1) ∧
        ∀ e m, q < e → e ≤ n → m ≤ 2 → d.R m i e ≤ K.kML + d.N i q + d.R (m - 2) (q + 1) e) := by
    intro i hi
    have h1 := allFrom_spec hu i (by omega) (by omega)
    simp only [Bool.and_eq_true, decide_eq_true_eq] at h1
    refine ⟨h1.1.1, fun e m a b c => of_decide_eq_true (allFrom_spec (allFrom_spec h1.1.2 e (by omega) (by omega)) m (by omega) (by omega)),
      fun q hq1 hq2 => ?_⟩
    have h2 := allFrom_spec h1.2 q (by omega) (by omega)
    simp only [Bool.and_eq_true, decide_eq_true_eq] at h2
    exact ⟨h2.1, fun e m a b c => of_decide_eq_true (allFrom_spec (allFrom_spec h2.2 e (by omega) (by omega)) m (by omega) (by omega))⟩
  refine ⟨hss', hgap', knot_valid hss' hgap' hkn, fun i j a b c => (pc i j a b c).1, fun i j k l a b c e f g => (pc i j (by omega) e f).2.2.2.1 k l a b c g,
    fun i j a b c => (pc i j a b c).2.1, fun e he => ⟨?_, ?_, ?_, ?_⟩, ⟨of_decide_eq_true hw, ?_, ?_, ?_⟩⟩
  · exact of_decide_eq_true (allFrom_spec hr0 e (by omega) (by omega))
  · intro m i hm hi; exact (hu' i (by omega)).2.1 e m hi he hm
  · intro m i k hm hik hk hc; exact (pc i k hik (by omega) hc).2.2.2.2 e m hk he hm
  · intro m i q hm hiq hq; exact ((hu' i (by omega)).2.2 q hiq (by omega)).2 e m hq he hm
  · intro m i _ hi; have := (hu' i hi).1; simp only [KM.extK]; omega
  · intro m i k _ hik hk hc; exact (pc i k hik hk hc).2.2.1
  · intro m i q _ hiq hq; exact ((hu' i (by omega)).2.2 q hiq hq).1

end Sound
end ComplexKnots

namespace ComplexKnots

/-- A certificate from packed rows (16 bits per entry, offset 32768, absolute column). -/
def kpacked (c : FullTurner.Cert) (G N V R0 R1 R2 : List Nat) (W : Nat) : KCert where
  c := c
  G := FullTurner.cell G
  N := FullTurner.cell N
  V := FullTurner.cell V
  R m := match m with
    | 0 => FullTurner.cell R0
    | 1 => FullTurner.cell R1
    | _ => FullTurner.cell R2
  W i := Int.ofNat (W >>> (16 * i) % 65536) - 32768

end ComplexKnots
