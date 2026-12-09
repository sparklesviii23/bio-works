/-
Soundness of integer certificates for unique optima among all noncrossing structures and all structures with H-type pseudoknots.

The tables `V`, `R` are those of the noncrossing case (`FullTurner/ZukerSound.lean`).  The table `W` for the exterior loop satisfies one more inequality for
every H-type pseudoknot of the word; `knotsAt` lists them, and the list is complete (`mem_knotsAt`).
* `forest_bound_pk`: the tables bound the energy of every structure from below.
* `pkUnique_of_check`: a second pass along the target proves unique optimality with a gap.
Author: Pomirleanu Vlad-Andrei
-/
import Pseudoknots.PKTurner
import FullTurner.ZukerSound
namespace Pseudoknots
open Turner (Base SS site allFrom allFrom_spec)
open FullTurner

/-! ## The H-type pseudoknots of a word -/

/-- The sites `s, s+1, …, s+c-1`. -/
def sitesFrom : Nat → Nat → List Nat
  | 0, _ => []
  | c + 1, s => s :: sitesFrom c (s + 1)

theorem mem_sitesFrom {c s k : Nat} (h1 : s ≤ k) (h2 : k < s + c) : k ∈ sitesFrom c s := by
  induction c generalizing s with
  | zero => omega
  | succ c ih =>
    simp only [sitesFrom, List.mem_cons]
    by_cases h : k = s
    · exact Or.inl h
    · exact Or.inr (ih (by omega) (by omega))

variable (K : KLoops)

/-- The possible lengths `m, m+1, …` (at most `c` of them) of a stem with outermost pair `(i, j)`, as long as the pairs are allowed. -/
def lengthsFrom (i j : Nat) : Nat → Nat → List Nat
  | 0, _ => []
  | c + 1, m => m :: bif K.pair (i + m) (j - m) then lengthsFrom i j c (m + 1) else []

/-- All H-type pseudoknots with first site `i` that end before site `n`. -/
def knotsAt (n i : Nat) : List Knot :=
  (sitesFrom (n - (i + 1)) (i + 1)).flatMap fun e => bif K.pair i e then
    (sitesFrom (e - (i + 1)) (i + 1)).flatMap fun s => (sitesFrom (n - (e + 1)) (e + 1)).flatMap fun j => bif K.pair s j then
      (lengthsFrom K i e (s - i) 1).flatMap fun a => (lengthsFrom K s j (min (e + 1 - (a + s)) (j - e)) 1).map fun b =>
        (⟨a, s - (i + a), b, e + 1 - (a + s + b), j - (e + b)⟩ : Knot)
    else [] else []

variable {K}

theorem mem_lengthsFrom {i j : Nat} : ∀ {c m q : Nat}, m ≤ q → q < m + c → (∀ t, m ≤ t → t < q → K.pair (i + t) (j - t) = true) → q ∈ lengthsFrom K i j c m
  | 0, m, q, h1, h2, _ => by omega
  | c + 1, m, q, h1, h2, h => by
    simp only [lengthsFrom, List.mem_cons]
    by_cases hq : q = m
    · exact Or.inl hq
    · refine Or.inr ?_
      rw [h m (by omega) (by omega), Bool.cond_true]
      exact mem_lengthsFrom (by omega) (by omega) fun t h1 h2 => h t (by omega) h2

/-- **The list of pseudoknots is complete.** -/
theorem mem_knotsAt {n i : Nat} {k : Knot} (hk : K.knotOK i k = true) (hn : i + k.size ≤ n) : k ∈ knotsAt K n i := by
  simp only [KLoops.knotOK, Bool.and_eq_true] at hk
  obtain ⟨⟨⟨ha, hb⟩, h1⟩, h2⟩ := hk
  have ha := Nat.le_of_ble_eq_true ha
  have hb := Nat.le_of_ble_eq_true hb
  rw [KLoops.stemOK_iff] at h1 h2
  have p1 := h1 0 (by omega)
  have p2 := h2 0 (by omega)
  simp only [Nat.add_zero, Nat.sub_zero] at p1 p2
  have e1 : k.e i = i + k.a + k.l₁ + k.b + k.l₂ + k.a - 1 := rfl
  have e2 : k.s i = i + k.a + k.l₁ := rfl
  have e3 : k.j i = i + k.size - 1 := rfl
  have e4 : k.size = 2 * k.a + 2 * k.b + k.l₁ + k.l₂ + k.l₃ := rfl
  refine List.mem_flatMap.2 ⟨k.e i, mem_sitesFrom (by omega) (by omega), ?_⟩
  rw [p1, Bool.cond_true]
  refine List.mem_flatMap.2 ⟨k.s i, mem_sitesFrom (by omega) (by omega), List.mem_flatMap.2 ⟨k.j i, mem_sitesFrom (by omega) (by omega), ?_⟩⟩
  rw [p2, Bool.cond_true]
  refine List.mem_flatMap.2 ⟨k.a, mem_lengthsFrom ha (by omega) (fun t _ ht => h1 t ht), List.mem_map.2 ⟨k.b, mem_lengthsFrom hb ?_ (fun t _ ht => h2 t ht), ?_⟩⟩
  · rw [Nat.min_def]; split <;> omega
  · have q1 : k.s i - (i + k.a) = k.l₁ := by omega
    have q2 : k.e i + 1 - (k.a + k.s i + k.b) = k.l₂ := by omega
    have q3 : k.j i - (k.e i + k.b) = k.l₃ := by omega
    rw [q1, q2, q3]

/-! ## Lower bounds -/

/-- The inequalities of the table `W` for pseudoknots. -/
def KnotValid (K : KLoops) (n : Nat) (W : Nat → Int) : Prop := ∀ i k, i + k.size ≤ n → K.knotOK i k = true → W i ≤ K.knotE i k + W (i + k.size)

section
variable {n : Nat} {c : Cert}

theorem knot_pos {i : Nat} {k : Knot} (h : K.knotOK i k = true) : 4 ≤ k.size := by
  simp only [KLoops.knotOK, Bool.and_eq_true] at h
  have := Nat.le_of_ble_eq_true h.1.1.1
  have := Nat.le_of_ble_eq_true h.1.1.2
  simp only [Knot.size]; omega

/-- **The tables bound the energy of every structure**, noncrossing or with H-type pseudoknots. -/
theorem forest_bound_pk (hv : Valid K.toLoops n c) (hk : KnotValid K n c.W) (S : PS) : ∀ i, i + S.size = n → K.okPK i S = true → c.W i ≤ K.forestPK i S := by
  induction S with
  | nil => intro i he _; simp only [PS.size, Nat.add_zero] at he; subst he; simpa [KLoops.forestPK] using hv.outer.stop
  | dot r ih =>
    intro i he hok
    simp only [PS.size] at he
    have h1 := ih (i + 1) (by omega) hok
    have h3 := hv.outer.unp 0 i (by omega) (by omega)
    simp only [Loops.extCtx] at h3
    simp only [KLoops.forestPK]; omega
  | arc x r ih =>
    intro i he hok
    simp only [PS.size] at he
    simp only [KLoops.okPK, Bool.and_eq_true] at hok
    have h1 := ih (i + x.size + 2) (by omega) hok.2
    have h2 := arc_bound hv (i := i) (x := x) (by omega) hok.1.1 hok.1.2 (arcs_bound hv x (i + 1) (by omega) hok.1.2)
    have h3 := hv.outer.pair 0 i (i + x.size + 1) (by omega) (by omega) (by omega) hok.1.1
    simp only [Loops.extCtx] at h3
    simp only [KLoops.forestPK]
    rw [show i + x.size + 1 + 1 = i + x.size + 2 by omega] at h3
    omega
  | knot k r ih =>
    intro i he hok
    simp only [PS.size] at he
    simp only [KLoops.okPK, Bool.and_eq_true] at hok
    have h1 := ih (i + k.size) (by omega) hok.2
    have h3 := hk i k (by omega) hok.1
    simp only [KLoops.forestPK]; omega

/-! ## Structures different from the target -/

variable (K n c)

/-- All helices with first site `i` except the one that ends at `skip`, followed by anything, have energy `≥ θ`. -/
def arcsGE (i skip : Nat) (θ : Int) : Bool :=
  allFrom (fun k => Nat.beq k skip || !K.pair i k || decide (θ ≤ K.ext i k + c.V i k + c.W (k + 1))) (n - (i + 1)) (i + 1)

/-- The same for all pseudoknots that satisfy `p`. -/
def knotsGE (i : Nat) (p : Knot → Bool) (θ : Int) : Bool := (knotsAt K n i).all fun k => !p k || decide (θ ≤ K.knotE i k + c.W (i + k.size))

/-- Every structure `S ≠ T` on the sites from `i` on has energy `≥ θ`. -/
def avoidPK : Nat → PS → Int → Bool
  | _, .nil, _ => true
  | i, .dot r, θ => arcsGE K n c i 0 θ && knotsGE K n c i (fun _ => true) θ && avoidPK (i + 1) r θ
  | i, .arc x r, θ =>
    let j := i + x.size + 1
    decide (θ ≤ c.W (i + 1)) && arcsGE K n c i j θ && knotsGE K n c i (fun _ => true) θ &&
    avoidArc K.toLoops c (2 * x.size + 2) i x (θ - K.ext i j - c.W (j + 1)) && avoidPK (j + 1) r (θ - K.ext i j - c.V i j)
  | i, .knot k r, θ =>
    decide (1 ≤ k.size) && decide (θ ≤ c.W (i + 1)) && arcsGE K n c i 0 θ && knotsGE K n c i (fun k' => !decide (k' = k)) θ &&
    avoidPK (i + k.size) r (θ - K.knotE i k)

variable {K n c}

theorem arcsGE_spec {i skip : Nat} {θ : Int} (h : arcsGE K n c i skip θ = true) {k : Nat} (h1 : i < k) (h2 : k < n) (hne : k ≠ skip)
    (hp : K.pair i k = true) : θ ≤ K.ext i k + c.V i k + c.W (k + 1) := by
  have h3 := allFrom_spec h k (by omega) (by omega)
  have hb : Nat.beq k skip = false := Bool.eq_false_iff.2 fun e => hne (Nat.eq_of_beq_eq_true e)
  simpa [hb, hp] using h3

theorem knotsGE_spec {i : Nat} {p : Knot → Bool} {θ : Int} (h : knotsGE K n c i p θ = true) {k : Knot} (hk : K.knotOK i k = true) (hn : i + k.size ≤ n)
    (hp : p k = true) : θ ≤ K.knotE i k + c.W (i + k.size) := by
  have := List.all_eq_true.1 h k (mem_knotsAt hk hn)
  simpa [hp] using this

/-- **Every structure different from the target costs at least `θ`.** -/
theorem avoid_pk_sound (hv : Valid K.toLoops n c) (hk : KnotValid K n c.W) (T : PS) : ∀ i θ S, avoidPK K n c i T θ = true → i + T.size = n → S.size = T.size →
    K.okPK i S = true → S ≠ T → θ ≤ K.forestPK i S := by
  -- a structure that starts with a helix or a pseudoknot, bounded by the tables
  have harc : ∀ {i skip θ x r}, arcsGE K n c i skip θ = true → i + (PS.arc x r).size = n → K.okPK i (.arc x r) = true → i + x.size + 1 ≠ skip →
      θ ≤ K.forestPK i (.arc x r) := by
    intro i skip θ x r h hn hok hne
    simp only [PS.size] at hn
    simp only [KLoops.okPK, Bool.and_eq_true] at hok
    have h1 := arcsGE_spec h (k := i + x.size + 1) (by omega) (by omega) hne hok.1.1
    have h2 := arc_bound hv (i := i) (x := x) (by omega) hok.1.1 hok.1.2 (arcs_bound hv x (i + 1) (by omega) hok.1.2)
    have h3 := forest_bound_pk hv hk r (i + x.size + 2) (by omega) hok.2
    rw [show i + x.size + 1 + 1 = i + x.size + 2 by omega] at h1
    simp only [KLoops.forestPK]; omega
  have hknot : ∀ {i p θ k r}, knotsGE K n c i p θ = true → i + (PS.knot k r).size = n → K.okPK i (.knot k r) = true → p k = true →
      θ ≤ K.forestPK i (.knot k r) := by
    intro i p θ k r h hn hok hp
    simp only [PS.size] at hn
    simp only [KLoops.okPK, Bool.and_eq_true] at hok
    have h1 := knotsGE_spec h hok.1 (by omega) hp
    have h3 := forest_bound_pk hv hk r (i + k.size) (by omega) hok.2
    simp only [KLoops.forestPK]; omega
  induction T with
  | nil =>
    intro i θ S _ _ hs hok hne
    cases S with
    | nil => exact absurd rfl hne
    | dot r => simp [PS.size] at hs
    | arc x r => simp [PS.size] at hs
    | knot k r =>
      simp only [KLoops.okPK, Bool.and_eq_true] at hok
      have := knot_pos hok.1
      simp only [PS.size] at hs; omega
  | dot r ih =>
    intro i θ S h hn hs hok hne
    simp only [avoidPK, Bool.and_eq_true] at h
    obtain ⟨⟨ha, hk'⟩, hr⟩ := h
    cases S with
    | nil => simp [PS.size] at hs
    | dot r' =>
      simp only [PS.size] at hs hn
      exact ih (i + 1) θ r' hr (by omega) (by omega) hok fun e => hne (by rw [e])
    | arc x r' => exact harc ha (by rw [hs]; exact hn) hok (by omega)
    | knot k r' => exact hknot hk' (by rw [hs]; exact hn) hok rfl
  | arc x r ih =>
    intro i θ S h hn hs hok hne
    simp only [avoidPK, Bool.and_eq_true, decide_eq_true_eq] at h
    obtain ⟨⟨⟨⟨hw, ha⟩, hk'⟩, hx⟩, hr⟩ := h
    cases S with
    | nil => simp [PS.size] at hs
    | dot r' =>
      simp only [PS.size] at hs hn
      have := forest_bound_pk hv hk r' (i + 1) (by omega) hok
      simp only [KLoops.forestPK]; omega
    | knot k r' => exact hknot hk' (by rw [hs]; exact hn) hok rfl
    | arc x' r' =>
      by_cases hxs : x'.size = x.size
      · have hok0 := hok
        simp only [KLoops.okPK, Bool.and_eq_true] at hok
        simp only [PS.size] at hs hn
        have e1 : i + x.size + 1 + 1 = i + x.size + 2 := by omega
        rw [e1] at hx hr
        simp only [KLoops.forestPK]
        rw [hxs] at hok ⊢
        by_cases hxx : x' = x
        · subst hxx
          have h4 := arc_bound hv (i := i) (x := x') (by omega) hok.1.1 hok.1.2 (arcs_bound hv x' (i + 1) (by omega) hok.1.2)
          have := ih (i + x'.size + 2) _ r' hr (by omega) (by omega) hok.2 fun e => hne (by rw [e])
          omega
        · have h4 := (avoid_sound hv _).1 i x _ x' hx hxs (by omega) hok.1.2 hxx
          have h5 := forest_bound_pk hv hk r' (i + x.size + 2) (by omega) hok.2
          omega
      · exact harc ha (by rw [hs]; exact hn) hok (by omega)
  | knot k r ih =>
    intro i θ S h hn hs hok hne
    simp only [avoidPK, Bool.and_eq_true, decide_eq_true_eq] at h
    obtain ⟨⟨⟨⟨h0, hw⟩, ha⟩, hk'⟩, hr⟩ := h
    cases S with
    | nil => simp only [PS.size] at hs; omega
    | dot r' =>
      simp only [PS.size] at hs hn
      have := forest_bound_pk hv hk r' (i + 1) (by omega) hok
      simp only [KLoops.forestPK]; omega
    | arc x r' => exact harc ha (by rw [hs]; exact hn) hok (by omega)
    | knot k' r' =>
      by_cases hkk : k' = k
      · subst hkk
        simp only [PS.size] at hs hn
        simp only [KLoops.okPK, Bool.and_eq_true] at hok
        have := ih (i + k'.size) _ r' hr (by omega) (by omega) hok.2 fun e => hne (by rw [e])
        simp only [KLoops.forestPK]; omega
      · exact hknot hk' (by rw [hs]; exact hn) hok (by simp [hkk])

/-! ## The complete check -/

variable (K n c)

/-- The inequalities for all pseudoknots of the word. -/
def knotCheck : Bool := allFrom (fun i => (knotsAt K n i).all fun k => decide (c.W i ≤ K.knotE i k + c.W (i + k.size))) n 0

/-- The complete certificate check: noncrossing inequalities, pseudoknot inequalities, and the pass along the target. -/
def pkUniqueCheck (T : PS) (gap : Int) : Bool :=
  decide (1 ≤ gap) && decide (K.CompatPK n T) && validCheck K.toLoops n c && knotCheck K n c && avoidPK K n c 0 T (K.energyPK T + gap)

variable {K n c}

theorem knotValid_of_check (h : knotCheck K n c = true) : KnotValid K n c.W := by
  intro i k hn hk
  have hp := knot_pos hk
  have h1 := allFrom_spec h i (by omega) (by omega)
  exact of_decide_eq_true (List.all_eq_true.1 h1 k (mem_knotsAt hk hn))

/-- The certificate gives a lower bound for the energy of every noncrossing structure and every structure with H-type pseudoknots. -/
theorem pk_energy_ge (h1 : validCheck K.toLoops n c = true) (h2 : knotCheck K n c = true) {S : PS} (hS : K.CompatPK n S) : c.W 0 ≤ K.energyPK S :=
  forest_bound_pk (valid_of_check h1) (knotValid_of_check h2) S 0 (by rw [Nat.zero_add]; exact hS.1) hS.2

/-- **Soundness of the certificate** for every loop model with H-type pseudoknots, every target and every gap: `T` is better by `gap` than all other
noncrossing structures and all other structures with H-type pseudoknots. -/
theorem pkUnique_of_check {T : PS} {gap : Int} (h : pkUniqueCheck K n c T gap = true) : K.UniquePK n T gap := by
  simp only [pkUniqueCheck, Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨⟨⟨⟨hg, hT⟩, hv⟩, hk⟩, ha⟩ := h
  refine ⟨hg, hT, fun S hS hne => ?_⟩
  exact avoid_pk_sound (valid_of_check hv) (knotValid_of_check hk) T 0 _ S ha (by rw [Nat.zero_add]; exact hT.1) (by rw [hS.1, hT.1]) hS.2 hne

end
end Pseudoknots
