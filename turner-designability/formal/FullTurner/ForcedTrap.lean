/-
A target that can be designed, but only by words that misfold during transcription.

The target `(.(.(...).).).` with 14 sites is the unique optimum of some words (`forced_designable`).  Every such word has the form `GGGGG...CGCGC.`
(`forced_letters`).  After 12 letters the prefix is `GGGGGxyzCGCG`, and for all letters `x`, `y`, `z` the structures with at least one wrong pair have together
probability at least 57 percent (`forced_trap`).  No word can be a design for this target and keep a native majority at every moment of its synthesis.

The exhaustive scan of all words with at most 14 letters finds no smaller example, and no example with `P(T | w) ≥ 1/2` at full length
(`../KINETICS_AND_ROBUST_RESULTS.md`).
Author: Pomirleanu Vlad-Andrei
-/
import FullTurner.PrefixCert
import FullTurner.TreesForced
import FullTurner.CertsForced
namespace FullTurner
open Turner (Base SS site legalGU dots)
set_option maxRecDepth 100000

/-! ## A structure is determined by its pairs -/

theorem eq_of_arcs (S : SS) : ∀ (S' : SS) (i : Nat), S.size = S'.size → (∀ p, p ∈ S.arcs i ↔ p ∈ S'.arcs i) → S = S' := by
  induction S with
  | nil =>
    intro S' i hs _
    cases S' with
    | nil => rfl
    | dot r => simp [SS.size] at hs
    | arc x r => simp [SS.size] at hs
  | dot r ih =>
    intro S' i hs h
    cases S' with
    | nil => simp [SS.size] at hs
    | dot r' => simp only [SS.size] at hs; rw [ih r' (i + 1) (by omega) h]
    | arc x r' =>
      have h1 := (h (i, i + x.size + 1)).2 (by simp [SS.arcs])
      have := arcs_range r (i + 1) _ h1
      simp only at this; omega
  | arc x r ihx ihr =>
    intro S' i hs h
    cases S' with
    | nil => simp [SS.size] at hs
    | dot r' =>
      have h1 := (h (i, i + x.size + 1)).1 (by simp [SS.arcs])
      have := arcs_range r' (i + 1) _ h1
      simp only at this; omega
    | arc x' r' =>
      simp only [SS.size] at hs
      have hx : x.size = x'.size := by
        have h1 := (h (i, i + x.size + 1)).1 (by simp [SS.arcs])
        simp only [SS.arcs, List.mem_cons, List.mem_append, Prod.mk.injEq] at h1
        rcases h1 with h1 | h1 | h1
        · omega
        · have := arcs_range x' _ _ h1; simp only at this; omega
        · have := arcs_range r' _ _ h1; simp only at this; omega
      simp only [SS.arcs, List.mem_cons, List.mem_append] at h
      have e1 : x = x' := ihx x' (i + 1) hx fun p => by
        constructor
        · intro hp
          have a1 := arcs_range x _ p hp
          rcases (h p).1 (Or.inr (Or.inl hp)) with h1 | h1 | h1
          · subst h1; simp only at a1; omega
          · exact h1
          · have := arcs_range r' _ p h1; omega
        · intro hp
          have a1 := arcs_range x' _ p hp
          rcases (h p).2 (Or.inr (Or.inl hp)) with h1 | h1 | h1
          · subst h1; simp only at a1; omega
          · exact h1
          · have := arcs_range r _ p h1; omega
      have e2 : r = r' := ihr r' (i + x.size + 2) (by omega) fun p => by
        constructor
        · intro hp
          have a1 := arcs_range r _ p hp
          rcases (h p).1 (Or.inr (Or.inr hp)) with h1 | h1 | h1
          · subst h1; simp only at a1; omega
          · have := arcs_range x' _ p h1; omega
          · rw [hx]; exact h1
        · intro hp
          rw [hx] at hp
          have a1 := arcs_range r' _ p hp
          rcases (h p).2 (Or.inr (Or.inr (by exact hp))) with h1 | h1 | h1
          · subst h1; simp only at a1; omega
          · have := arcs_range x _ p h1; omega
          · exact h1
      rw [e1, e2]

/-! ## An upper bound for the native probability -/

/-- Sum of the weights, rounded up. -/
def weightSum (L : Loops) : List SS → Nat
  | [] => 0
  | S :: Rs => wUB (L.energy S) + weightSum L Rs

theorem weightSum_ge (L : Loops) : ∀ Rs : List SS, (Rs.map fun S => boltz (L.energy S)).sum * unit ≤ (weightSum L Rs : ℝ)
  | [] => by simp [weightSum]
  | S :: Rs => by
    simp only [weightSum, Nat.cast_add, List.map_cons, List.sum_cons, add_mul]
    exact add_le_add (wUB_spec _) (weightSum_ge L Rs)

/-- `Rs` are distinct non-native structures, and their weights exceed those of the native structures `Ns`. -/
def trapCheck (L : Loops) (n : Nat) (T : SS) (p q : Nat) (Ns Rs : List SS) : Bool :=
  Nat.ble 1 p && Nat.ble 1 q && increasing 0 Rs && Rs.all (fun S => decide (L.Compat n S) && !decide (Native T S)) &&
  Nat.ble (q * weightSum L Ns) (p * rivalSum L 0 Rs)

/-- If all native structures are in the list `Ns`, they have together probability at most `p / (p + q)`. -/
theorem nativeP_le {w : List Base} {T : SS} {p q k : Nat} {Ns Rs : List SS} (hk : k ≤ w.length) (hd : Ns.Nodup)
    (hN : ∀ S, S.size = k → Native T S → S ∈ Ns) (h : trapCheck (full (w.take k)) k T p q Ns Rs = true) :
    nativeP T w k ≤ (p : ℝ) / (p + q) := by
  simp only [trapCheck, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq, Bool.not_eq_true', decide_eq_false_iff_not] at h
  obtain ⟨⟨⟨⟨hp, hq⟩, hi⟩, hc⟩, hs⟩ := h
  have e : (w.take k).length = k := by rw [List.length_take]; omega
  have hp : (0 : ℝ) < p := by exact_mod_cast Nat.le_of_ble_eq_true hp
  have hq : (0 : ℝ) < q := by exact_mod_cast Nat.le_of_ble_eq_true hq
  have hu := unit_pos
  have hs : (q : ℝ) * weightSum (full (w.take k)) Ns ≤ p * rivalSum (full (w.take k)) 0 Rs := by exact_mod_cast Nat.le_of_ble_eq_true hs
  have h2 := rivalSum_le (full (w.take k)) 0 Rs
  simp only [sub_zero] at h2
  have h3 := weightSum_ge (full (w.take k)) Ns
  have hA : ∑ S ∈ ((full (w.take k)).ensemble k).filter (Native T), boltz ((full (w.take k)).energy S) ≤
      (Ns.map fun S => boltz ((full (w.take k)).energy S)).sum := by
    rw [← List.sum_toFinset _ hd]
    refine Finset.sum_le_sum_of_subset_of_nonneg (fun S hS => ?_) fun _ _ _ => boltz_nonneg _
    have := Finset.mem_filter.1 hS
    exact List.mem_toFinset.2 (hN S ((Loops.mem_ensemble _ _).1 this.1).1 this.2)
  have hB : (Rs.map fun S => boltz ((full (w.take k)).energy S)).sum ≤
      ∑ S ∈ ((full (w.take k)).ensemble k).filter (fun S => ¬ Native T S), boltz ((full (w.take k)).energy S) := by
    rw [← List.sum_toFinset _ (increasing_spec hi).2]
    refine Finset.sum_le_sum_of_subset_of_nonneg (fun S hS => ?_) fun _ _ _ => boltz_nonneg _
    have := hc S (List.mem_toFinset.1 hS)
    exact Finset.mem_filter.2 ⟨(Loops.mem_ensemble _ _).2 this.1, this.2⟩
  have hZ : (full (w.take k)).partition k = ∑ S ∈ ((full (w.take k)).ensemble k).filter (Native T), boltz ((full (w.take k)).energy S) +
      ∑ S ∈ ((full (w.take k)).ensemble k).filter (fun S => ¬ Native T S), boltz ((full (w.take k)).energy S) :=
    (Finset.sum_filter_add_sum_filter_not _ _ _).symm
  have hpos : 0 < (full (w.take k)).partition k := Loops.partition_pos (T := dots k) ⟨by simp, Loops.ok_dots _ _ _⟩
  have hnat : nativeP T w k = (∑ S ∈ ((full (w.take k)).ensemble k).filter (Native T), boltz ((full (w.take k)).energy S)) /
      (full (w.take k)).partition k := by
    unfold nativeP P Loops.prob
    rw [Finset.sum_div, e]; rfl
  rw [hnat, div_le_div_iff₀ hpos (by positivity), hZ]
  have key : (q : ℝ) * (∑ S ∈ ((full (w.take k)).ensemble k).filter (Native T), boltz ((full (w.take k)).energy S)) ≤
      p * ∑ S ∈ ((full (w.take k)).ensemble k).filter (fun S => ¬ Native T S), boltz ((full (w.take k)).energy S) := by
    refine le_of_mul_le_mul_right ?_ hu
    calc _ = (q : ℝ) * ((∑ S ∈ ((full (w.take k)).ensemble k).filter (Native T), boltz ((full (w.take k)).energy S)) * unit) := by ring
      _ ≤ q * weightSum (full (w.take k)) Ns := mul_le_mul_of_nonneg_left ((mul_le_mul_of_nonneg_right hA hu.le).trans h3) hq.le
      _ ≤ p * rivalSum (full (w.take k)) 0 Rs := hs
      _ ≤ p * ((∑ S ∈ ((full (w.take k)).ensemble k).filter (fun S => ¬ Native T S), boltz ((full (w.take k)).energy S)) * unit) :=
          mul_le_mul_of_nonneg_left (h2.trans (mul_le_mul_of_nonneg_right hB hu.le)) hp.le
      _ = _ := by ring
  linarith

/-! ## Forced letters -/

section
variable {T : SS} {rs : List Rival} {w : List Base} {a : Nat}

/-- If all other letters are refuted, the target pair `(i, j)` is a pair G-C. -/
theorem pair_must (hr : rs.all (rivalOK T.size T) = true) (hw : (loopsOf true w).Unique w.length T (1 : Nat)) (ha : Agrees a w) {i j : Nat}
    (h0 : ((T.arcs 0).contains (i, j) && freePair a i j) = true) {t1 t2 t3 t5 t6 : Turner.Tree}
    (h1 : checkTree true T 1 rs (put (put a i .A) j .U) t1 = true) (h2 : checkTree true T 1 rs (put (put a i .U) j .A) t2 = true)
    (h3 : checkTree true T 1 rs (put (put a i .C) j .G) t3 = true) (h5 : checkTree true T 1 rs (put (put a i .G) j .U) t5 = true)
    (h6 : checkTree true T 1 rs (put (put a i .U) j .G) t6 = true) : Agrees (put (put a i .G) j .C) w := by
  simp only [Bool.and_eq_true] at h0
  obtain ⟨harc, hf⟩ := h0
  simp only [freePair, Bool.and_eq_true, Bool.not_eq_true'] at hf
  have hi := Nat.eq_of_beq_eq_true hf.1.1
  have hj := Nat.eq_of_beq_eq_true hf.1.2
  have hji : j ≠ i := fun e => by have := hf.2; rw [e] at this; simp at this
  have go : ∀ x y, site w i = x → site w j = y → Agrees (put (put a i x) j y) w := fun x y hx hy =>
    (ha.put hi hx).put (by rw [digit_put hi, ite_eq_right hji]; exact hj) hy
  have hs := ((ok_iff_arcs true w T 0).mp hw.2.1.2 (i, j) (by simpa using harc)).2
  simp only at hs
  match hx : site w i, hy : site w j with
  | .G, .C => exact go _ _ hx hy
  | .A, .U => exact (checkTree_sound hr hw _ _ (go _ _ hx hy) h1).elim
  | .U, .A => exact (checkTree_sound hr hw _ _ (go _ _ hx hy) h2).elim
  | .C, .G => exact (checkTree_sound hr hw _ _ (go _ _ hx hy) h3).elim
  | .G, .U => exact (checkTree_sound hr hw _ _ (go _ _ hx hy) h5).elim
  | .U, .G => exact (checkTree_sound hr hw _ _ (go _ _ hx hy) h6).elim
  | .A, .A | .A, .C | .A, .G | .C, .A | .C, .C | .C, .U | .G, .A | .G, .G | .U, .C | .U, .U => rw [hx, hy] at hs; simp [legalGU] at hs

/-- If all other letters are refuted, the letter at `i` is G. -/
theorem base_must (hr : rs.all (rivalOK T.size T) = true) (hw : (loopsOf true w).Unique w.length T (1 : Nat)) (ha : Agrees a w) {i : Nat}
    (h0 : Nat.beq (digit a i) 0 = true) {t1 t2 t4 : Turner.Tree} (h1 : checkTree true T 1 rs (put a i .A) t1 = true)
    (h2 : checkTree true T 1 rs (put a i .C) t2 = true) (h4 : checkTree true T 1 rs (put a i .U) t4 = true) : Agrees (put a i .G) w := by
  have hi := Nat.eq_of_beq_eq_true h0
  match hx : site w i with
  | .G => exact ha.put hi hx
  | .A => exact (checkTree_sound hr hw _ _ (ha.put hi hx) h1).elim
  | .C => exact (checkTree_sound hr hw _ _ (ha.put hi hx) h2).elim
  | .U => exact (checkTree_sound hr hw _ _ (ha.put hi hx) h4).elim
end

/-- The target with 14 sites. -/
def forced14 : SS := ss! "(.(.(...).).)."

/-- **The letters are forced.**  Every design of the target has the form `GGGGG...CGCGC.`. -/
theorem forced_letters {w : List Base} {g : Int} (h : UniqueMFE w forced14 g) : w.length = 14 ∧ ∃ x y z u, w = [.G, .G, .G, .G, .G, x, y, z, .C, .G, .C, .G, .C, u] := by
  have hn : w.length = 14 := h.2.1.1.symm
  have hw : (loopsOf true w).Unique w.length Trees.forcedT (1 : Nat) := h.mono (by decide) h.1
  have hr := Trees.forced_rivals_ok
  have a1 := pair_must hr hw (agrees_zero w) (by decide) Trees.forced_0_AU_ok Trees.forced_0_UA_ok Trees.forced_0_CG_ok Trees.forced_0_GU_ok Trees.forced_0_UG_ok
  have a2 := pair_must hr hw a1 (by decide) Trees.forced_1_AU_ok Trees.forced_1_UA_ok Trees.forced_1_CG_ok Trees.forced_1_GU_ok Trees.forced_1_UG_ok
  have a3 := pair_must hr hw a2 (by decide) Trees.forced_2_AU_ok Trees.forced_2_UA_ok Trees.forced_2_CG_ok Trees.forced_2_GU_ok Trees.forced_2_UG_ok
  have a4 := base_must hr hw a3 (by decide) Trees.forced_3_A_ok Trees.forced_3_C_ok Trees.forced_3_U_ok
  have a5 := base_must hr hw a4 (by decide) Trees.forced_4_A_ok Trees.forced_4_C_ok Trees.forced_4_U_ok
  have a6 := base_must hr hw a5 (by decide) Trees.forced_5_A_ok Trees.forced_5_C_ok Trees.forced_5_U_ok
  have a7 := base_must hr hw a6 (by decide) Trees.forced_6_A_ok Trees.forced_6_C_ok Trees.forced_6_U_ok
  refine ⟨hn, site w 5, site w 6, site w 7, site w 13, ?_⟩
  have s0 := a7.eq (s := 0) (by decide)
  have s1 := a7.eq (s := 1) (by decide)
  have s2 := a7.eq (s := 2) (by decide)
  have s3 := a7.eq (s := 3) (by decide)
  have s4 := a7.eq (s := 4) (by decide)
  have s8 := a7.eq (s := 8) (by decide)
  have s9 := a7.eq (s := 9) (by decide)
  have s10 := a7.eq (s := 10) (by decide)
  have s11 := a7.eq (s := 11) (by decide)
  have s12 := a7.eq (s := 12) (by decide)
  match w, hn with
  | [c0, c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13], _ =>
    have e0 : c0 = .G := s0
    have e1 : c1 = .G := s1
    have e2 : c2 = .G := s2
    have e3 : c3 = .G := s3
    have e4 : c4 = .G := s4
    have e8 : c8 = .C := s8
    have e9 : c9 = .G := s9
    have e10 : c10 = .C := s10
    have e11 : c11 = .G := s11
    have e12 : c12 = .C := s12
    subst e0 e1 e2 e3 e4 e8 e9 e10 e11 e12
    rfl

/-- The target can be designed: `GGGGGAUUCGCGCA` has it as its unique optimum with gap 30. -/
theorem forced_designable : UniqueMFE (rna! "GGGGGAUUCGCGCA") forced14 30 := unique_of_check (c := Certs.forced14_dp) (by decide +kernel)

/-! ## The prefix with 12 letters -/

/-- All structures of 12 sites without wrong pairs. -/
def forcedNative : List SS := [ss! "............", ss! "....(...)...", ss! "..(.......).", ss! "..(.(...).)."]

theorem forced_native_mem {S : SS} (hs : S.size = 12) (h : Native forced14 S) : S ∈ forcedNative := by
  have hsub : ∀ p ∈ S.arcs 0, p = (2, 10) ∨ p = (4, 8) := by
    intro p hp
    have h1 := h p hp
    have h2 := arcs_range S 0 p hp
    have h3 : forced14.arcs 0 = [(0, 12), (2, 10), (4, 8)] := by decide
    rw [h3] at h1
    simp only [List.mem_cons, List.not_mem_nil, or_false] at h1
    rcases h1 with rfl | h1
    · simp only at h2; omega
    · exact h1
  have b0 : (ss! "............").arcs 0 = [] := by decide
  have b1 : (ss! "....(...)...").arcs 0 = [(4, 8)] := by decide
  have b2 : (ss! "..(.......).").arcs 0 = [(2, 10)] := by decide
  have b3 : (ss! "..(.(...).).").arcs 0 = [(2, 10), (4, 8)] := by decide
  by_cases h1 : ((2 : Nat), (10 : Nat)) ∈ S.arcs 0 <;> by_cases h2 : ((4 : Nat), (8 : Nat)) ∈ S.arcs 0
  · have : S = ss! "..(.(...).)." := eq_of_arcs S _ 0 (by rw [hs]; rfl) fun p => by
      rw [b3]; simp only [List.mem_cons, List.not_mem_nil, or_false]
      exact ⟨hsub p, by rintro (rfl | rfl) <;> assumption⟩
    rw [this]; simp [forcedNative]
  · have : S = ss! "..(.......)." := eq_of_arcs S _ 0 (by rw [hs]; rfl) fun p => by
      rw [b2]; simp only [List.mem_cons, List.not_mem_nil, or_false]
      refine ⟨fun hp => ?_, by rintro rfl; exact h1⟩
      rcases hsub p hp with e | rfl
      · exact e
      · exact absurd hp h2
    rw [this]; simp [forcedNative]
  · have : S = ss! "....(...)..." := eq_of_arcs S _ 0 (by rw [hs]; rfl) fun p => by
      rw [b1]; simp only [List.mem_cons, List.not_mem_nil, or_false]
      refine ⟨fun hp => ?_, by rintro rfl; exact h2⟩
      rcases hsub p hp with rfl | e
      · exact absurd hp h1
      · exact e
    rw [this]; simp [forcedNative]
  · have : S = ss! "............" := eq_of_arcs S _ 0 (by rw [hs]; rfl) fun p => by
      rw [b0]; simp only [List.not_mem_nil, iff_false]
      intro hp
      rcases hsub p hp with rfl | rfl
      · exact h1 hp
      · exact h2 hp
    rw [this]; simp [forcedNative]

/-- The check for all letters of the hairpin loop. -/
theorem forced_check (x y z : Base) :
    trapCheck (full [.G, .G, .G, .G, .G, x, y, z, .C, .G, .C, .G]) 12 forced14 43 57 forcedNative Certs.forced14_wrong = true := by
  have h : allB (fun x => allB fun y => allB fun z =>
      trapCheck (full [.G, .G, .G, .G, .G, x, y, z, .C, .G, .C, .G]) 12 forced14 43 57 forcedNative Certs.forced14_wrong) = true := by decide +kernel
  exact allB_spec (allB_spec (allB_spec h x) y) z

/-- **An unavoidable trap.**  The target `(.(.(...).).).` can be designed.  But every word that has it as its unique optimum spends the moment `k = 12` of its synthesis
mostly misfolded: the structures without wrong pairs have together at most 43 percent, those with a wrong pair at least 57 percent. -/
theorem forced_trap : Designable forced14 ∧ ∀ w g, UniqueMFE w forced14 g → nativeP forced14 w 12 ≤ 43 / 100 ∧ 57 / 100 ≤ trapP forced14 w 12 := by
  refine ⟨⟨_, _, forced_designable⟩, fun w g h => ?_⟩
  obtain ⟨hn, x, y, z, u, rfl⟩ := forced_letters h
  have h1 := nativeP_le (w := [.G, .G, .G, .G, .G, x, y, z, .C, .G, .C, .G, .C, u]) (k := 12) (by simp) (by decide) (fun S => forced_native_mem) (forced_check x y z)
  have h2 := native_add_trap h.2.1 (k := 12) (by simp)
  norm_num at h1
  constructor
  · exact h1
  · linarith

/-- No design of this target keeps a native majority for all prefixes. -/
theorem forced_never_safe {w : List Base} {g : Int} (h : UniqueMFE w forced14 g) {p q : ℝ} (hq : 1 / 2 ≤ q) : ¬ PrefixSafe w forced14 p q := by
  intro hs
  have h1 := (forced_trap.2 w g h).1
  have h2 := hs.prefixes 12 (by rw [(forced_letters h).1]; decide)
  linarith

end FullTurner
