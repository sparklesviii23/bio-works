/-
Certified lower bounds for the energy barrier of all folding paths out of a trap.

Mark some pairs of the trap that do not occur in the goal.  Every path of single-pair steps passes through a structure with exactly `Q` marked pairs,
for every `Q` between the two ends.  A dynamic program that counts the marked pairs bounds the energy of all such structures from below
(`cut_bound`), and this bound is a lower bound for the highest point of every path, however long it is (`escape_barrier`).
Author: Pomirleanu Vlad-Andrei
-/
import FullTurner.Kinetics
namespace FullTurner
open Turner (Base SS site allFrom allFrom_spec)

/-- 1 for marked pairs, 0 for all others. -/
def one (mk : Nat → Nat → Bool) (i j : Nat) : Nat := bif mk i j then 1 else 0

/-- Marked pairs of the pair at site `i` with content `x`, with the pair itself. -/
def arcCount (mk : Nat → Nat → Bool) (i : Nat) (x : SS) : Nat := one mk i (i + x.size + 1) + marked mk (i + 1) x

theorem marked_tops (mk : Nat → Nat → Bool) (S : SS) : ∀ i, marked mk i S = ((S.tops i).map fun p => arcCount mk p.1 p.2).sum := by
  induction S with
  | nil => intro i; rfl
  | dot r ih => intro i; exact ih (i + 1)
  | arc x r _ ihr => intro i; simp only [marked, SS.tops, List.map_cons, List.sum_cons, ihr, arcCount, one]

/-- Tables for structures with exactly `q` marked pairs; the first argument is `q`, the others are as in `Cert`. -/
structure GCert where
  V : Nat → Nat → Nat → Int
  R : Nat → Nat → Nat → Nat → Int
  W : Nat → Nat → Int

structure GRow (L : Loops) (Q : Nat) (V : Nat → Nat → Nat → Int) (c : Ctx) (t : Nat → Nat → Nat → Int) (e : Nat) : Prop where
  stop : t 0 0 e ≤ 0
  unp : ∀ q m i, q ≤ Q → m ≤ 2 → i < e → t q m i ≤ c.u + t q m (i + 1)
  pair : ∀ q q' m i k, q + q' ≤ Q → m ≤ 2 → i < k → k < e → L.pair i k = true →
    t (q + q') m i ≤ c.br i k + V q i k + t q' (m - 1) (k + 1)

structure GValid (L : Loops) (n : Nat) (mk : Nat → Nat → Bool) (Q : Nat) (c : GCert) : Prop where
  hairpin : ∀ i j, i < j → j < n → L.pair i j = true → one mk i j ≤ Q → c.V (one mk i j) i j ≤ L.hairpin i j
  interior : ∀ q i j k l, i < k → k < l → l < j → j < n → L.pair i j = true → L.pair k l = true → one mk i j + q ≤ Q →
    c.V (one mk i j + q) i j ≤ L.interior i j k l + c.V q k l
  multi : ∀ q i j, i < j → j < n → L.pair i j = true → one mk i j + q ≤ Q →
    c.V (one mk i j + q) i j ≤ L.mlClose i j + c.R q 2 (i + 1) j
  inner : ∀ e, e < n → GRow L Q c.V L.mlCtx (fun q m i => c.R q m i e) e
  outer : GRow L Q c.V L.extCtx (fun q _ i => c.W q i) n

section
variable {L : Loops} {n Q : Nat} {mk : Nat → Nat → Bool} {c : GCert}

theorem gforest_bound {V : Nat → Nat → Nat → Int} {d : Ctx} {t : Nat → Nat → Nat → Int} {e : Nat} (hv : GRow L Q V d t e) (S : SS) :
    ∀ i m, i + S.size = e → L.ok i S = true →
    (∀ k y, (k, y) ∈ S.tops i → arcCount mk k y ≤ Q → V (arcCount mk k y) k (k + y.size + 1) ≤ L.arcE k y) →
    m ≤ 2 → m ≤ (S.tops i).length → marked mk i S ≤ Q → t (marked mk i S) m i ≤ L.forestE d i S := by
  induction S with
  | nil =>
    intro i m he _ _ _ hm _
    simp only [SS.tops, List.length_nil, Nat.le_zero] at hm
    simp only [SS.size, Nat.add_zero] at he
    subst hm he
    simpa [Loops.forestE, marked] using hv.stop
  | dot r ih =>
    intro i m he hok hV h2 hm hq
    simp only [SS.size] at he
    simp only [marked] at hq ⊢
    have h1 := ih (i + 1) m (by omega) (by simpa [Loops.ok] using hok) hV h2 hm hq
    have h3 := hv.unp (marked mk (i + 1) r) m i hq h2 (by omega)
    simp only [Loops.forestE]; omega
  | arc x r _ ihr =>
    intro i m he hok hV h2 hm hq
    simp only [SS.size] at he
    have hp := L.ok_tops (.arc x r) i hok i x (by simp [SS.tops])
    simp only [Loops.ok, Bool.and_eq_true] at hok
    simp only [SS.tops, List.length_cons] at hm
    have hc : marked mk i (.arc x r) = arcCount mk i x + marked mk (i + x.size + 2) r := by simp only [marked, arcCount, one]
    rw [hc] at hq ⊢
    have h1 := ihr (i + x.size + 2) (m - 1) (by omega) hok.2
      (fun k y h => hV k y (by simp [SS.tops, h])) (by omega) (by omega) (by omega)
    have h3 := hv.pair (arcCount mk i x) (marked mk (i + x.size + 2) r) m i (i + x.size + 1) hq h2 (by omega) (by omega) hp.1
    have h4 := hV i x (by simp [SS.tops]) (by omega)
    simp only [Loops.forestE]
    have e1 : i + x.size + 1 + 1 = i + x.size + 2 := by omega
    rw [e1] at h3
    omega

theorem garc_bound (hv : GValid L n mk Q c) {i : Nat} {x : SS} (hn : i + x.size + 1 < n) (hp : L.pair i (i + x.size + 1) = true)
    (hok : L.ok (i + 1) x = true)
    (hV : ∀ k y, (k, y) ∈ x.tops (i + 1) → arcCount mk k y ≤ Q → c.V (arcCount mk k y) k (k + y.size + 1) ≤ L.arcE k y)
    (hq : arcCount mk i x ≤ Q) : c.V (arcCount mk i x) i (i + x.size + 1) ≤ L.arcE i x := by
  unfold arcCount at hq ⊢
  match ht : x.tops (i + 1) with
  | [] =>
    have h0 : marked mk (i + 1) x = 0 := by rw [marked_tops, ht]; rfl
    rw [L.arcE_hairpin ht, h0, Nat.add_zero]
    exact hv.hairpin i (i + x.size + 1) (by omega) hn hp (by omega)
  | [(k, y)] =>
    have h0 : marked mk (i + 1) x = arcCount mk k y := by rw [marked_tops, ht]; simp
    rw [L.arcE_interior ht, h0]
    rw [h0] at hq
    have hm : (k, y) ∈ x.tops (i + 1) := by rw [ht]; exact List.mem_cons_self ..
    have hr := x.tops_range _ _ _ hm
    have hk := L.ok_tops x _ hok _ _ hm
    have h1 := hv.interior (arcCount mk k y) i (i + x.size + 1) k (k + y.size + 1) (by omega) (by omega) (by omega) hn hp hk.1 hq
    have h2 := hV k y hm (by omega)
    omega
  | a :: b :: t =>
    have hl : 2 ≤ (x.tops (i + 1)).length := by rw [ht]; simp
    rw [L.arcE_multi hl]
    have h1 := hv.multi (marked mk (i + 1) x) i (i + x.size + 1) (by omega) hn hp hq
    have h2 := gforest_bound (mk := mk) (hv.inner (i + x.size + 1) hn) x (i + 1) 2 (by omega) hok hV (by omega) hl (by omega)
    omega

theorem garcs_bound (hv : GValid L n mk Q c) (S : SS) : ∀ i, i + S.size ≤ n → L.ok i S = true →
    ∀ k y, (k, y) ∈ S.tops i → arcCount mk k y ≤ Q → c.V (arcCount mk k y) k (k + y.size + 1) ≤ L.arcE k y := by
  induction S with
  | nil => intro i _ _ k y h; simp [SS.tops] at h
  | dot r ih =>
    intro i hn hok k y h
    simp only [SS.size] at hn
    exact ih (i + 1) (by omega) (by simpa [Loops.ok] using hok) k y h
  | arc x r ihx ihr =>
    intro i hn hok k y h
    simp only [SS.size] at hn
    have hp := L.ok_tops (.arc x r) i hok i x (by simp [SS.tops])
    simp only [Loops.ok, Bool.and_eq_true] at hok
    simp only [SS.tops, List.mem_cons, Prod.mk.injEq] at h
    rcases h with ⟨rfl, rfl⟩ | h
    · exact garc_bound hv (by omega) hp.1 hp.2 (ihx (k + 1) (by omega) hp.2)
    · exact ihr _ (by omega) hok.2 k y h

/-- **Cut bound**: the tables bound the energy of every structure with exactly `q ≤ Q` marked pairs from below. -/
theorem cut_bound (hv : GValid L n mk Q c) {S : SS} (hS : L.Compat n S) (hq : marked mk 0 S ≤ Q) : c.W (marked mk 0 S) 0 ≤ L.energy S := by
  rw [L.energy_forest]
  exact gforest_bound hv.outer S 0 0 (by rw [Nat.zero_add]; exact hS.1) hS.2 (garcs_bound hv S 0 (by rw [Nat.zero_add]; exact hS.1.le) hS.2)
    (by omega) (by omega) hq

end

/-! ## Decidable check -/

section
variable (L : Loops) (n : Nat) (mk : Nat → Nat → Bool) (Q : Nat) (c : GCert)

/-- `p q q'` holds for all `q + q' ≤ Q`. -/
def allSplits (p : Nat → Nat → Bool) : Bool := allFrom (fun q => allFrom (fun q' => p q q') (Q + 1 - q) 0) (Q + 1) 0

def gpairCheck (i j : Nat) : Bool :=
  !L.pair i j ||
  (decide (c.V (one mk i j) i j ≤ L.hairpin i j) &&
   allFrom (fun q => decide (c.V (one mk i j + q) i j ≤ L.mlClose i j + c.R q 2 (i + 1) j)) (Q + 1 - one mk i j) 0 &&
   allFrom (fun k => allFrom (fun l => !L.pair k l ||
     allFrom (fun q => decide (c.V (one mk i j + q) i j ≤ L.interior i j k l + c.V q k l)) (Q + 1 - one mk i j) 0)
     (j - (k + 1)) (k + 1)) (j - (i + 1)) (i + 1) &&
   allSplits Q (fun q q' => decide (c.W (q + q') i ≤ L.ext i j + c.V q i j + c.W q' (j + 1))) &&
   allFrom (fun e => allSplits Q fun q q' => allFrom (fun m =>
     decide (c.R (q + q') m i e ≤ L.mlBranch i j + c.V q i j + c.R q' (m - 1) (j + 1) e)) 3 0) (n - (j + 1)) (j + 1))

def gvalidCheck : Bool :=
  decide (c.W 0 n ≤ 0) &&
  allFrom (fun e => decide (c.R 0 0 e e ≤ 0)) n 0 &&
  allFrom (fun i => allFrom (fun q => decide (c.W q i ≤ c.W q (i + 1))) (Q + 1) 0 &&
    allFrom (fun e => allFrom (fun q => allFrom (fun m => decide (c.R q m i e ≤ L.mlUnp + c.R q m (i + 1) e)) 3 0) (Q + 1) 0)
      (n - (i + 1)) (i + 1)) n 0 &&
  allFrom (fun i => allFrom (fun j => gpairCheck L n mk Q c i j) (n - (i + 1)) (i + 1)) n 0

variable {L n mk Q c}

theorem allSplits_spec {p : Nat → Nat → Bool} (h : allSplits Q p = true) {q q' : Nat} (hq : q + q' ≤ Q) : p q q' = true :=
  allFrom_spec (allFrom_spec h q (by omega) (by omega)) q' (by omega) (by omega)

theorem gvalid_of_check (h : gvalidCheck L n mk Q c = true) : GValid L n mk Q c := by
  simp only [gvalidCheck, Bool.and_eq_true] at h
  obtain ⟨⟨⟨hw, hr0⟩, hu⟩, hp⟩ := h
  have pc : ∀ i j, i < j → j < n → L.pair i j = true → _ := fun i j hij hj hc => by
    have h1 := allFrom_spec (allFrom_spec hp i (by omega) (by omega)) j (by omega) (by omega)
    simp only [gpairCheck, hc, Bool.not_true, Bool.false_or, Bool.and_eq_true] at h1
    exact h1
  refine ⟨fun i j a b d _ => of_decide_eq_true (pc i j a b d).1.1.1.1, ?_, ?_, fun e he => ⟨?_, ?_, ?_⟩, ⟨of_decide_eq_true hw, ?_, ?_⟩⟩
  · intro q i j k l hik hkl hlj hj hc hc' hq
    have h1 := allFrom_spec (allFrom_spec (pc i j (by omega) hj hc).1.1.2 k (by omega) (by omega)) l (by omega) (by omega)
    simp only [hc', Bool.not_true, Bool.false_or] at h1
    exact of_decide_eq_true (allFrom_spec h1 q (by omega) (by omega))
  · intro q i j hij hj hc hq
    exact of_decide_eq_true (allFrom_spec (pc i j hij hj hc).1.1.1.2 q (by omega) (by omega))
  · exact of_decide_eq_true (allFrom_spec hr0 e (by omega) (by omega))
  · intro q m i hq hm hi
    have h1 := allFrom_spec hu i (by omega) (by omega)
    simp only [Bool.and_eq_true] at h1
    exact of_decide_eq_true (allFrom_spec (allFrom_spec (allFrom_spec h1.2 e (by omega) (by omega)) q (by omega) (by omega)) m (by omega) (by omega))
  · intro q q' m i k hq hm hik hk hc
    exact of_decide_eq_true (allFrom_spec (allSplits_spec (allFrom_spec (pc i k hik (by omega) hc).2 e (by omega) (by omega)) hq) m (by omega) (by omega))
  · intro q m i hq _ hi
    have h1 := allFrom_spec hu i (by omega) (by omega)
    simp only [Bool.and_eq_true] at h1
    have := of_decide_eq_true (allFrom_spec h1.1 q (by omega) (by omega))
    simp only [Loops.extCtx]; omega
  · intro q q' m i k hq _ hik hk hc
    exact of_decide_eq_true (allSplits_spec (pc i k hik hk hc).1.2 hq)
end

/-- The complete check: the trap `S` has at least `Q` marked pairs, the goal `T` at most `Q`, and all structures with exactly `Q` marked pairs have
energy at least `B`. -/
def barrierCheck (L : Loops) (n : Nat) (S T : SS) (mk : Nat → Nat → Bool) (Q : Nat) (B : Int) (c : GCert) : Bool :=
  Nat.ble Q (marked mk 0 S) && Nat.ble (marked mk 0 T) Q && decide (B ≤ c.W Q 0) && gvalidCheck L n mk Q c

/-- **Escape barrier.**  Every path of single-pair steps from `S` to `T`, of any length and through any structures, reaches the energy `B`. -/
theorem escape_barrier {L : Loops} {n : Nat} {S T : SS} {mk : Nat → Nat → Bool} {Q : Nat} {B : Int} {c : GCert}
    (h : barrierCheck L n S T mk Q B c = true) {N : Nat} {γ : Nat → SS} (hγ : FoldingPath L n S T N γ) : ∃ t, t ≤ N ∧ B ≤ L.energy (γ t) := by
  simp only [barrierCheck, Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨⟨⟨h1, h2⟩, h3⟩, h4⟩ := h
  obtain ⟨t, ht, hq⟩ := path_level hγ mk (Nat.le_of_ble_eq_true h1) (Nat.le_of_ble_eq_true h2)
  have := cut_bound (gvalid_of_check h4) (hγ.compat t ht) (by omega)
  rw [hq] at this
  exact ⟨t, ht, h3.trans this⟩

/-- Marks from an explicit list of pairs. -/
def inList (l : List (Nat × Nat)) (i j : Nat) : Bool := l.any fun p => Nat.beq p.1 i && Nat.beq p.2 j

/-- Tables for `q = 0` and `q = 1` from two packed certificates. -/
def gpacked (c0 c1 : Cert) : GCert where
  V q := match q with | 0 => c0.V | _ => c1.V
  R q := match q with | 0 => c0.R | _ => c1.R
  W q := match q with | 0 => c0.W | _ => c1.W

end FullTurner
