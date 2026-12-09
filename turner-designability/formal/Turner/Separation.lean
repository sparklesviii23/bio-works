/-
Base-pair counting and the Turner model are incomparable, at equal minimum hairpin size and for
infinitely many targets in both directions.

* `three_family`: three hairpins separated by gaps of any lengths `≥ 8` contain the classical motif
  m3•, are undesignable by base-pair counting with Watson-Crick pairs and with wobble pairs for every
  minimum hairpin size up to 3, and have a Turner design with gap 342, the largest possible value.
* `bulged_family`: a stem of two pairs behind a bulge of any length `≥ 4` is designable in all these
  counting models and has no Turner design.
* `five55_separation`: five adjacent hairpins contain m5.
* `junction41_separation`: m3• inside a multiloop.
Author: Pomirleanu Vlad-Andrei
-/
import Turner.Designs
import Turner.Impossibility
namespace Turner
set_option maxRecDepth 100000

/-! ## The classical motifs -/

namespace SS

/-- Number of outermost pairs. -/
def deg : SS → Nat
  | nil => 0
  | dot r => r.deg
  | arc _ r => r.deg + 1

/-- Number of unpaired sites outside all pairs. -/
def unp : SS → Nat
  | nil => 0
  | dot r => r.unp + 1
  | arc _ r => r.unp

/-- Paired degree (counting the closing pair) and number of unpaired sites of every closed loop. -/
def innerFaces : SS → List (Nat × Nat)
  | nil => []
  | dot r => r.innerFaces
  | arc x r => (x.deg + 1, x.unp) :: (x.innerFaces ++ r.innerFaces)

/-- The same for all loops, the exterior loop first. -/
def faces (S : SS) : List (Nat × Nat) := (S.deg, S.unp) :: S.innerFaces

/-- m5: a loop of paired degree at least five. -/
def HasM5 (S : SS) : Prop := ∃ p ∈ S.faces, 4 < p.1

/-- m3•: a loop of paired degree at least three with an unpaired site. -/
def HasM3dot (S : SS) : Prop := ∃ p ∈ S.faces, 2 < p.1 ∧ 0 < p.2

theorem deg_append (S T : SS) : (S.append T).deg = S.deg + T.deg := by
  induction S with
  | nil => simp [append, deg]
  | dot r ih => simpa [append, deg] using ih
  | arc x r _ ih => simp only [append, deg, ih]; omega

theorem unp_append (S T : SS) : (S.append T).unp = S.unp + T.unp := by
  induction S with
  | nil => simp [append, unp]
  | dot r ih => simp only [append, unp, ih]; omega
  | arc x r _ ih => simpa [append, unp] using ih

end SS

theorem deg_dots (n : Nat) : (dots n).deg = 0 := by
  induction n with
  | zero => rfl
  | succ n ih => exact ih

theorem unp_dots (n : Nat) : (dots n).unp = n := by
  induction n with
  | zero => rfl
  | succ n ih => simp [dots, SS.unp, ih]

/-! ## Transfers between counting models -/

/-- A wobble design whose target pairs are Watson-Crick is a strict Watson-Crick design. -/
theorem wobble_to_wc {t : Nat} {w : List Base} {T : SS} {g : Int} (h : (wobbleModel t).Unique w T g)
    (hT : (wcModel t).Compat w T) : (wcModel t).Unique w T g := by
  refine ⟨h.1, hT, fun S hS hne => ?_⟩
  have := h.2.2 S ⟨hS.1, (ok_iff_arcs _ _ S 0).mpr fun p hp => by
    have h1 := (ok_iff_arcs _ _ S 0).mp hS.2 p hp
    exact ⟨standard_wc t _ _ h1.1, h1.2⟩⟩ hne
  rw [counting_energy, counting_energy] at this ⊢
  exact this

/-- Designability in both counting models for every minimum hairpin size up to 3. -/
def CountingDesignable (T : SS) : Prop := ∀ t, t ≤ 3 → (wcModel t).Designable T ∧ (wobbleModel t).Designable T

/-- Undesignability in both counting models for every minimum hairpin size up to 3. -/
def CountingUndesignable (T : SS) : Prop :=
  ∀ t, t ≤ 3 → ¬ (wcModel t).Designable T ∧ ¬ (wobbleModel t).Designable T

theorem countingDesignable_of {w : List Base} {T : SS} {g : Int} (h : (wobbleModel 0).Unique w T g)
    (hT : (wcModel 0).Compat w T) (hs : spans 3 T = true) : CountingDesignable T := by
  intro t ht
  have hs' : spans t T = true := List.all_eq_true.mpr fun p hp => by
    have := of_decide_eq_true (List.all_eq_true.mp hs p hp)
    exact decide_eq_true (by omega)
  exact ⟨counting_theta_mono (Nat.zero_le t) hs' ⟨w, g, wobble_to_wc h hT⟩,
    counting_theta_mono (Nat.zero_le t) hs' ⟨w, g, h⟩⟩

theorem countingUndesignable_of {T : SS} (hs : spans 3 T = true) (h1 : ¬ (wcModel 3).Designable T)
    (h2 : ¬ (wobbleModel 3).Designable T) : CountingUndesignable T := fun _ ht =>
  ⟨fun h => h1 (counting_theta_mono ht hs h), fun h => h2 (counting_theta_mono ht hs h)⟩

/-! ## A relaxation of the Turner model that is monotone in long loop sides -/

/-- Internal loops whose asymmetry is computed from side lengths cut off at 8. -/
def clippedInterior (a b : Nat) (x y u v : Base) : Int :=
  match a, b with
  | a' + 1, b' + 1 =>
      internalInit (a' + b' + 2) + 60 * Int.ofNat ((min (a' + 1) 8 - min (b' + 1) 8) + (min (b' + 1) 8 - min (a' + 1) 8)) +
        internalClosure x y + internalClosure u v
  | a, b => interiorEnergy a b x y u v

def clipped : Model := { turner2004 with interior := clippedInterior }

theorem clipped_le (a b : Nat) (x y u v : Base) : clippedInterior a b x y u v ≤ interiorEnergy a b x y u v := by
  match a, b with
  | 0, _ => exact Int.le_refl _
  | _ + 1, 0 => exact Int.le_refl _
  | a + 1, b + 1 =>
    simp only [clippedInterior, interiorEnergy]
    have : Int.ofNat ((min (a + 1) 8 - min (b + 1) 8) + (min (b + 1) 8 - min (a + 1) 8)) ≤
        Int.ofNat ((a - b) + (b - a)) := Int.ofNat_le.mpr (by omega)
    omega

/-- A model with smaller loop energies has smaller energies. -/
theorem energy_le_of_loops {M : Model} {I : Nat → Nat → Base → Base → Base → Base → Int}
    (h : ∀ a b x y u v, I a b x y u v ≤ M.interior a b x y u v) (w : List Base) (S : SS) :
    ({ M with interior := I } : Model).energy w S ≤ M.energy w S := by
  have hml : ∀ (S : SS) f i, ({ M with interior := I } : Model).mlLoop f i S = M.mlLoop f i S := by
    intro S f
    induction S with
    | nil => intro i; rfl
    | dot r ih => intro i; simp only [Model.mlLoop, ih]
    | arc x r _ ih => intro i; simp only [Model.mlLoop, ih]
  have hext : ∀ (S : SS) f i, ({ M with interior := I } : Model).extLoop f i S = M.extLoop f i S := by
    intro S f
    induction S with
    | nil => intro i; rfl
    | dot r ih => intro i; simp only [Model.extLoop, ih]
    | arc x r _ ih => intro i; simp only [Model.extLoop, ih]
  have hloop : ∀ (x : SS) f i, ({ M with interior := I } : Model).loop f i x ≤ M.loop f i x := by
    intro x f i
    unfold Model.loop
    simp only
    split
    · exact Int.le_refl _
    · exact h ..
    · rw [hml]; exact Int.le_refl _
  have hloops : ∀ (S : SS) f i, ({ M with interior := I } : Model).loops f i S ≤ M.loops f i S := by
    intro S f
    induction S with
    | nil => intro i; exact Int.le_refl _
    | dot r ih => intro i; exact ih _
    | arc x r ihx ihr =>
      intro i
      have h1 := hloop x f i
      have h2 := ihx (i + 1)
      have h3 := ihr (i + x.size + 2)
      simp only [Model.loops]; omega
  have := hloops S (site w) 0
  simp only [Model.energy, hext]; omega

theorem clipped_energy_le (w : List Base) (S : SS) : clipped.energy w S ≤ turner2004.energy w S :=
  energy_le_of_loops (M := turner2004) clipped_le w S

/-- Tables that do not decrease from `lo` on stay monotone after the logarithmic extension. -/
theorem initiation_mono {t : List Int} {last : Int} {lo : Nat}
    (h1 : ∀ b, b ≤ 30 → ∀ a, a ≤ b → lo ≤ a → t.getD a 0 ≤ t.getD b 0)
    (h2 : ∀ a, a ≤ 30 → lo ≤ a → t.getD a 0 ≤ last) {a b : Nat} (ha : lo ≤ a) (hab : a ≤ b) :
    initiation t last a ≤ initiation t last b := by
  unfold initiation
  split
  · split
    · exact h1 b ‹_› a hab ha
    · have := h2 a ‹_› ha; have := logExt_nonneg b; omega
  · rw [ite_eq_right (by omega)]
    have := logExt_mono (a := a) (b := b) (by omega) hab
    omega

theorem mono_clipped : Mono clipped 8 where
  hairpin := by
    intro l d x y h
    have : hairpinInit l ≤ hairpinInit (l + d) := initiation_mono (lo := 8) (by decide) (by decide) h (by omega)
    simp only [clipped, turner2004]; omega
  left := by
    intro a b d x y u v h
    simp only [clipped]
    match a, b with
    | 0, _ => omega
    | a + 1, 0 =>
      have : bulgeInit (a + 1) ≤ bulgeInit (a + 1 + d) := initiation_mono (lo := 2) (by decide) (by decide) (by omega) (by omega)
      rw [show a + 1 + d = (a + d) + 1 by omega]
      rw [show a + 1 + d = (a + d) + 1 by omega] at this
      simp only [clippedInterior, interiorEnergy]
      rw [ite_eq_right (by omega), ite_eq_right (by omega)]
      omega
    | a + 1, b + 1 =>
      have : internalInit (a + b + 2) ≤ internalInit (a + d + b + 2) :=
        initiation_mono (lo := 2) (by decide) (by decide) (by omega) (by omega)
      rw [show a + 1 + d = (a + d) + 1 by omega]
      simp only [clippedInterior]
      rw [show min (a + d + 1) 8 = 8 by omega, show min (a + 1) 8 = 8 by omega]
      omega
  right := by
    intro a b d x y u v h
    simp only [clipped]
    match a, b with
    | _, 0 => omega
    | 0, b + 1 =>
      have : bulgeInit (b + 1) ≤ bulgeInit (b + 1 + d) := initiation_mono (lo := 2) (by decide) (by decide) (by omega) (by omega)
      rw [show b + 1 + d = (b + d) + 1 by omega]
      rw [show b + 1 + d = (b + d) + 1 by omega] at this
      simp only [clippedInterior, interiorEnergy]
      rw [ite_eq_right (by omega), ite_eq_right (by omega)]
      omega
    | a + 1, b + 1 =>
      have : internalInit (a + b + 2) ≤ internalInit (a + (b + d) + 2) :=
        initiation_mono (lo := 2) (by decide) (by decide) (by omega) (by omega)
      rw [show b + 1 + d = (b + d) + 1 by omega]
      simp only [clippedInterior]
      rw [show min (b + d + 1) 8 = 8 by omega, show min (b + 1) 8 = 8 by omega]
      omega
  unp := by decide

theorem standard_clipped : clipped.Standard := fun _ _ h => h

theorem compat_clipped {w : List Base} {S : SS} : clipped.Compat w S ↔ turner2004.Compat w S := by
  unfold Model.Compat
  rw [ok_iff_arcs, ok_iff_arcs]
  exact Iff.rfl

/-! ## Three separated hairpins -/

/-- The hairpin with four pairs and three loop sites. -/
def H : SS := ss! "((((...))))"

/-- Three hairpins separated by `m₁` and `m₂` unpaired sites. -/
def three (m₁ m₂ : Nat) : SS := H.append ((dots m₁).append (H.append ((dots m₂).append H)))

def h₁ : List Base := rna! "GCGCAAAGCGC"
def h₂ : List Base := rna! "GCGGAAACCGC"
def h₃ : List Base := rna! "GCCCAAAGGGC"

def threeWord (m₁ m₂ : Nat) : List Base :=
  h₁ ++ (List.replicate m₁ .A ++ (h₂ ++ (List.replicate m₂ .A ++ h₃)))

theorem dots_dots_append (a b : Nat) (Z : SS) : (dots a).append ((dots b).append Z) = (dots (a + b)).append Z := by
  rw [← SS.append_assoc, dots_append]

theorem three_m3dot {m₁ m₂ : Nat} (h : 0 < m₁ + m₂) : (three m₁ m₂).HasM3dot := by
  refine ⟨_, List.mem_cons_self .., ?_⟩
  simp only [three, SS.deg_append, SS.unp_append, deg_dots, unp_dots]
  have e1 : H.deg = 1 := rfl
  have e2 : H.unp = 0 := rfl
  rw [e1, e2]; omega

/-- The base certificate, in the relaxed model. -/
theorem three_base : Avoids clipped (threeWord 8 8) (three 8 8) (-856) := by
  have h : clipped.Unique (threeWord 8 8) (three 8 8) 342 :=
    unique_of_check (c := Certs.three49_dp) (by decide +kernel)
  have e : clipped.energy (threeWord 8 8) (three 8 8) = -1198 := by decide +kernel
  intro S hS hne
  have := h.2.2 S hS hne
  omega

theorem three_avoids {m₁ m₂ : Nat} (h1 : 8 ≤ m₁) (h2 : 8 ≤ m₂) :
    Avoids clipped (threeWord m₁ m₂) (three m₁ m₂) (-856) := by
  have hH : H.size = 11 := rfl
  -- first gap
  have a1 : Avoids clipped (threeWord m₁ 8) (three m₁ 8) (-856) := by
    have e : ∀ m, insDots m (H.append (H.append ((dots 8).append H))) h₁.length = three m 8 := by
      intro m
      have := insDots_append m H (H.append ((dots 8).append H)) 0
      rw [insDots_zero] at this
      exact this
    have := avoid_inflate (u := h₁) (v := h₂ ++ (List.replicate 8 .A ++ h₃)) (T := H.append (H.append ((dots 8).append H)))
      (θ := -856) standard_clipped mono_clipped (by decide) (by omega) (by decide) (by decide) (by decide)
      (by rw [e]; exact three_base) h1
    rw [e] at this
    exact this
  -- second gap
  have e : ∀ m, insDots m (H.append ((dots m₁).append (H.append H))) (h₁ ++ (List.replicate m₁ Base.A ++ h₂)).length =
      three m₁ m := by
    intro m
    have := insDots_append m (H.append ((dots m₁).append H)) H 0
    rw [insDots_zero, SS.append_assoc, SS.append_assoc, SS.append_assoc, SS.append_assoc] at this
    rw [three, ← this]
    congr 1
    simp [hH, h₁, h₂]; omega
  have ew : ∀ m, padWord (h₁ ++ (List.replicate m₁ .A ++ h₂)) h₃ m = threeWord m₁ m := by
    intro m; simp [padWord, threeWord, List.append_assoc]
  have hU : ∀ b ∈ h₁ ++ (List.replicate m₁ .A ++ h₂), b ≠ .U := by
    intro b hb
    simp only [List.mem_append, List.mem_replicate] at hb
    rcases hb with hb | ⟨_, rfl⟩ | hb
    · exact (by decide : ∀ b ∈ h₁, b ≠ .U) b hb
    · decide
    · exact (by decide : ∀ b ∈ h₂, b ≠ .U) b hb
  have := avoid_inflate (u := h₁ ++ (List.replicate m₁ .A ++ h₂)) (v := h₃) (T := H.append ((dots m₁).append (H.append H)))
    (θ := -856) standard_clipped mono_clipped (by decide) (by omega) hU (by decide)
    (by simp [hH, h₁, h₂]) (by rw [e, ew]; exact a1) h2
  rw [e, ew] at this
  exact this

/-- **Turner designs for all gap lengths.** -/
theorem three_design {m₁ m₂ : Nat} (h1 : 8 ≤ m₁) (h2 : 8 ≤ m₂) :
    UniqueMFE (threeWord m₁ m₂) (three m₁ m₂) 342 ∧ energy (threeWord m₁ m₂) (three m₁ m₂) = -1198 := by
  have c1 : turner2004.Compat h₁ H ∧ turner2004.energy h₁ H = -380 := by decide +kernel
  have c2 : turner2004.Compat h₂ H ∧ turner2004.energy h₂ H = -364 := by decide +kernel
  have c3 : turner2004.Compat h₃ H ∧ turner2004.energy h₃ H = -454 := by decide +kernel
  have cd : ∀ m, turner2004.Compat (List.replicate m .A) (dots m) := fun m => ⟨by simp, ok_dots _ _ _ _⟩
  have hE : turner2004.energy (threeWord m₁ m₂) (three m₁ m₂) = -1198 := by
    unfold threeWord three
    rw [energy_append _ c1.1.1, energy_append _ (cd m₁).1, energy_append _ c2.1.1, energy_append _ (cd m₂).1,
      energy_dots, energy_dots, c1.2, c2.2, c3.2]
    rfl
  refine ⟨⟨by omega, ?_, ?_⟩, hE⟩
  · unfold threeWord three
    rw [compat_append _ c1.1.1, compat_append _ (cd m₁).1, compat_append _ c2.1.1, compat_append _ (cd m₂).1]
    exact ⟨c1.1, cd m₁, c2.1, cd m₂, c3.1⟩
  · intro S hS hne
    rw [hE]
    have := three_avoids h1 h2 S (compat_clipped.mpr hS) hne
    have := clipped_energy_le (threeWord m₁ m₂) S
    omega

theorem three_gap_optimal (m₁ m₂ : Nat) (w : List Base) : ¬ UniqueMFE w (three m₁ m₂) 343 := by
  intro h
  have := gap_ceiling .nil ((dots m₁).append (H.append ((dots m₂).append H))) (stem 2 (dots 3)) h
  omega

theorem three44_wc : ¬ (wcModel 3).Designable (three 4 4) :=
  undesignable_of_check (free := true) (Ss := Certs.threeWC_rivals) (t := Certs.threeWC_tree)
    (standard_wc 3) (fun _ => letterFree_counting _ _) (by decide +kernel)

theorem three44_wobble : ¬ (wobbleModel 3).Designable (three 4 4) :=
  undesignable_of_check (free := true) (Ss := Certs.threeGU_rivals) (t := Certs.threeGU_tree)
    (standard_wobble 3) (fun _ => letterFree_counting _ _) (by decide +kernel)

theorem spans_iff {t : Nat} {S : SS} : spans t S = true ↔ (counting (fun _ _ => true) t).ok (fun _ => .A) 0 S = true := by
  rw [ok_iff_arcs]
  simp [spans, counting]

theorem three_spans (m₁ m₂ : Nat) : spans 3 (three m₁ m₂) = true := by
  rw [spans_iff]
  have hH : ∀ i, (counting (fun _ _ => true) 3).ok (fun _ => .A) i H = true := by
    intro i; simp [H, Model.ok, counting, SS.size]
  simp [three, ok_append, ok_dots, hH]

/-- **Counting fails for all gap lengths.** -/
theorem three_counting {m₁ m₂ : Nat} (h1 : 4 ≤ m₁) (h2 : 4 ≤ m₂) : CountingUndesignable (three m₁ m₂) := by
  -- deleting sites from the gaps leads back to `three 4 4`
  have down : ∀ legal : Base → Base → Bool, (counting legal 3).Designable (three m₁ m₂) →
      (counting legal 3).Designable (three 4 4) := by
    intro legal h
    have e2 : three m₁ m₂ = insDots (m₂ - 4) (three m₁ 4) ((H.append ((dots m₁).append H)).size + 0) := by
      have := insDots_append (m₂ - 4) (H.append ((dots m₁).append H)) ((dots 4).append H) 0
      rw [insDots_zero, dots_dots_append, show m₂ - 4 + 4 = m₂ by omega] at this
      simp only [SS.append_assoc] at this
      exact this.symm
    have e1 : three m₁ 4 = insDots (m₁ - 4) (three 4 4) (H.size + 0) := by
      have := insDots_append (m₁ - 4) H ((dots 4).append (H.append ((dots 4).append H))) 0
      rw [insDots_zero, dots_dots_append, show m₁ - 4 + 4 = m₁ by omega] at this
      exact this.symm
    rw [e2] at h
    have h := counting_deflate (by simp [three]) (three_spans m₁ 4) h
    rw [e1] at h
    exact counting_deflate (by simp [three]) (three_spans 4 4) h
  exact countingUndesignable_of (three_spans _ _) (fun h => three44_wc (down _ h)) (fun h => three44_wobble (down _ h))

/-- **Infinite separation, Turner above counting.**  For all gap lengths `m₁, m₂ ≥ 8` the target
contains m3•, no word designs it by base-pair counting (Watson-Crick or wobble, any minimum hairpin
size up to 3), and the Turner model has a design with gap 342, which no word exceeds. -/
theorem three_family {m₁ m₂ : Nat} (h1 : 8 ≤ m₁) (h2 : 8 ≤ m₂) :
    (three m₁ m₂).HasM3dot ∧ CountingUndesignable (three m₁ m₂) ∧
    UniqueMFE (threeWord m₁ m₂) (three m₁ m₂) 342 ∧ ∀ w, ¬ UniqueMFE w (three m₁ m₂) 343 :=
  ⟨three_m3dot (by omega), three_counting (by omega) (by omega), (three_design h1 h2).1, three_gap_optimal m₁ m₂⟩

/-! ## Two pairs behind a bulge -/

/-- `((.ᵇ(((...)))))` -/
def bulged (b : Nat) : SS := stem 2 ((dots b).append (stem 3 (dots 3)))

def bulgedWord (b : Nat) : List Base := padWord (rna! "GG") (rna! "GGGAAACCCCC") b

theorem mono_counting (legal : Base → Base → Bool) (t r : Nat) : Mono (counting legal t) r :=
  ⟨fun _ _ _ _ _ => Int.le_refl _, fun _ _ _ _ _ _ _ _ => Int.le_refl _, fun _ _ _ _ _ _ _ _ => Int.le_refl _, Int.le_refl _⟩

theorem insDots_bulged (b : Nat) : insDots b (stem 5 (dots 3)) 2 = bulged b := by
  simp [insDots, stem, bulged, SS.size]

theorem spans_bulged (b : Nat) : spans 3 (bulged b) = true := by
  rw [spans_iff]
  simp only [bulged, stem, Model.ok, ok_append, ok_dots, SS.size, SS.size_append, size_dots, counting]
  simp

theorem bulged_counting {b : Nat} (hb : 4 ≤ b) : CountingDesignable (bulged b) := by
  have base : (wobbleModel 0).Unique (bulgedWord 4) (bulged 4) 1 :=
    unique_of_check (c := Certs.bulged17_dp) (by decide +kernel)
  have hp : ∀ b, (bulged b).pairs = 5 := by intro b; rw [← insDots_bulged, pairs_insDots]; rfl
  have a0 : Avoids (wobbleModel 0) (bulgedWord 4) (bulged 4) (-4) := by
    intro S hS hne
    have := base.2.2 S hS hne
    rw [counting_energy, hp] at this
    omega
  have a1 := avoid_inflate (u := rna! "GG") (v := rna! "GGGAAACCCCC") (T := stem 5 (dots 3)) (standard_wobble 0) (mono_counting _ _ 4) (by decide) (by omega)
    (by decide) (by decide) (by decide) (by rw [show (rna! "GG").length = 2 from rfl, insDots_bulged]; exact a0) hb
  rw [show (rna! "GG").length = 2 from rfl, insDots_bulged] at a1
  have hc : (wcModel 0).Compat (bulgedWord b) (bulged b) := by
    have hst := stretch_padWord (rna! "GG") (rna! "GGGAAACCCCC") (Nat.zero_le b)
    have := ok_insert (M := wcModel 0) (stem 5 (dots 3)) 0 2 (by decide) (f := site (bulgedWord 0)) (f' := site (bulgedWord b))
      (d := b) hst (by decide)
    rw [insDots_bulged] at this
    exact ⟨by rw [← insDots_bulged, size_insDots, bulgedWord, length_padWord]; simp; omega, this⟩
  refine countingDesignable_of (w := bulgedWord b) (g := 1) ⟨by omega, ?_, fun S hS hne => ?_⟩ hc (spans_bulged b)
  · exact ⟨hc.1, (ok_iff_arcs _ _ _ 0).mpr fun p hp => by
      have h1 := (ok_iff_arcs _ _ _ 0).mp hc.2 p hp
      exact ⟨standard_wc 0 _ _ h1.1, h1.2⟩⟩
  · have := a1 S hS hne
    rw [counting_energy, hp]
    simp only [bulgedWord] at this ⊢; omega

/-- **Infinite separation, counting above Turner.**  For every bulge length `b ≥ 4` the target has
designs in both counting models for every minimum hairpin size up to 3 and no Turner design. -/
theorem bulged_family {b : Nat} (hb : 4 ≤ b) : CountingDesignable (bulged b) ∧ ¬ TurnerDesignable (bulged b) :=
  ⟨bulged_counting hb, bulge_undesignable .nil .nil (stem 2 (dots 3)) b hb⟩

/-! ## Finite separations -/

/-- The frustrated targets have designs in all counting models. -/
theorem frustrated_counting : CountingDesignable frustrated22 ∧ CountingDesignable frustrated22m ∧
    CountingDesignable frustrated21 ∧ CountingDesignable frustrated21m :=
  ⟨countingDesignable_of (w := rna! "GGAAGGAGGAAAAACCAACCCC") (g := 1)
      (unique_of_check (c := Certs.frustrated22_dp) (by decide +kernel)) (by decide +kernel) (by decide +kernel),
   countingDesignable_of (w := rna! "GGGGAAGGAAAAACCACCAACC") (g := 1)
      (unique_of_check (c := Certs.frustrated22m_dp) (by decide +kernel)) (by decide +kernel) (by decide +kernel),
   countingDesignable_of (w := rna! "GGGAAAAAGGGAAACCACCCC") (g := 1)
      (unique_of_check (c := Certs.frustrated21_dp) (by decide +kernel)) (by decide +kernel) (by decide +kernel),
   countingDesignable_of (w := rna! "GGGGAGGAAACCCAAAAACCC") (g := 1)
      (unique_of_check (c := Certs.frustrated21m_dp) (by decide +kernel)) (by decide +kernel) (by decide +kernel)⟩

/-- **m5.**  Five adjacent hairpins: undesignable by classical base-pair counting (minimum hairpin
size 0), with a Turner design of gap 326. -/
theorem five55_separation : five55.HasM5 ∧ ¬ (wcModel 0).Designable five55 ∧ ¬ (wobbleModel 0).Designable five55 ∧
    UniqueMFE five55_word five55 326 :=
  ⟨⟨_, List.mem_cons_self .., by decide⟩,
   undesignable_of_check (free := true) (Ss := Certs.fiveWC_rivals) (t := Certs.fiveWC_tree)
     (standard_wc 0) (fun _ => letterFree_counting _ _) (by decide +kernel),
   undesignable_of_check (free := true) (Ss := Certs.fiveGU_rivals) (t := Certs.fiveGU_tree)
     (standard_wobble 0) (fun _ => letterFree_counting _ _) (by decide +kernel),
   five55_design.1⟩

/-- **m3• in a multiloop.**  The three-way junction with one unpaired site on every side. -/
theorem junction41_separation : junction41.HasM3dot ∧ ¬ (wcModel 0).Designable junction41 ∧
    ¬ (wobbleModel 0).Designable junction41 ∧ UniqueMFE junction41_word junction41 322 :=
  ⟨⟨(3, 3), by decide +kernel, by decide⟩,
   undesignable_of_check (free := true) (Ss := Certs.junctionWC_rivals) (t := Certs.junctionWC_tree)
     (standard_wc 0) (fun _ => letterFree_counting _ _) (by decide +kernel),
   undesignable_of_check (free := true) (Ss := Certs.junctionGU_rivals) (t := Certs.junctionGU_tree)
     (standard_wobble 0) (fun _ => letterFree_counting _ _) (by decide +kernel),
   junction41_design.1⟩

end Turner
