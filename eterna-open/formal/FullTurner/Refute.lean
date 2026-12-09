/-
Decision-tree certificates for impossibility in the Full Turner 2004 model.

A certificate for "no word has `T` as its unique optimum with gap `g`" is a tree that splits on the letters of target pairs
and of single sites.  Each leaf names a rival `S ≠ T` that is compatible with every word reaching the leaf and satisfies
`energy S < energy T + g` for all of them.  Loops that `S` and `T` share cancel.  A loop term may still depend on letters
that are not decided at the leaf; it then enters with its maximum (terms of the rival) or minimum (terms of the target) over
all letters for which the pairs of the loop are legal.
Author: Pomirleanu Vlad-Andrei
-/
import FullTurner.ZukerSound
import Turner.Refute
namespace FullTurner
open Turner (Base SS site legalGU Item Tree cancel)

/-! ## Energy as a list of local terms -/

/-- Value of a term, as a function of the letters `f` of a word of length `n`. -/
def evalF (d2 : Bool) (n : Nat) (f : Nat → Base) : Item → Int
  | .ext i j => extE d2 n f i j
  | .hairpin i j => hairpinE f i j
  | .interior i j k l => interiorE f i j k l
  | .mlClose i j => Params.mlClosing + stemE d2 (ptype (f j) (f i)) (f (j - 1)) (f (i + 1))
  | .mlBranch i j => stemE d2 (ptype (f i) (f j)) (f (i - 1)) (f (j + 1))
  | .mlUnp => Params.mlUnpaired

/-- Total of a list of terms. -/
def total (d2 : Bool) (n : Nat) (f : Nat → Base) : List Item → Int
  | [] => 0
  | t :: ts => evalF d2 n f t + total d2 n f ts

section
variable (d2 : Bool) (n : Nat) (f : Nat → Base)

theorem total_append (a b : List Item) : total d2 n f (a ++ b) = total d2 n f a + total d2 n f b := by
  induction a with
  | nil => simp [total]
  | cons t ts ih => simp only [List.cons_append, total, ih]; omega

theorem total_erase {t : Item} : ∀ {b : List Item}, t ∈ b →
    total d2 n f b = evalF d2 n f t + total d2 n f (b.erase t)
  | [], h => by simp at h
  | s :: b, h => by
    by_cases hs : s = t
    · subst hs; simp [total]
    · have hb : t ∈ b := by
        rcases List.mem_cons.mp h with rfl | h
        · exact absurd rfl hs
        · exact h
      have := total_erase hb
      rw [List.erase_cons_tail (by simpa using hs)]
      simp only [total]; omega

theorem total_cancel : ∀ a b : List Item,
    total d2 n f a - total d2 n f b = total d2 n f (cancel a b).1 - total d2 n f (cancel a b).2
  | [], b => by simp [cancel]
  | t :: a, b => by
    unfold cancel
    split
    · rename_i h
      have h1 := total_erase d2 n f (t := t) (b := b) (by simpa using h)
      have h2 := total_cancel a (b.erase t)
      simp only [total]; omega
    · have h2 := total_cancel a b
      simp only [total]; omega
end

section
variable (d2 : Bool) (w : List Base)

theorem total_extItems (S : SS) : ∀ i, total d2 w.length (site w) (S.extItems i) = (loopsOf d2 w).extLoop i S := by
  induction S with
  | nil => intro i; rfl
  | dot r ih => intro i; exact ih (i + 1)
  | arc x r _ ihr => intro i; simp only [SS.extItems, total, Loops.extLoop, ihr]; rfl

theorem total_mlItems (S : SS) : ∀ i, total d2 w.length (site w) (S.mlItems i) = (loopsOf d2 w).mlLoop i S := by
  induction S with
  | nil => intro i; rfl
  | dot r ih => intro i; simp only [SS.mlItems, total, Loops.mlLoop, ih]; rfl
  | arc x r _ ihr => intro i; simp only [SS.mlItems, total, Loops.mlLoop, ihr]; rfl

theorem total_loopItems (i : Nat) (x : SS) :
    total d2 w.length (site w) (SS.loopItems i x) = (loopsOf d2 w).loop i x := by
  unfold SS.loopItems Loops.loop
  split
  · rename_i h; simp only [total, Int.add_zero, h]; rfl
  · rename_i k y h; simp only [total, Int.add_zero, h]; rfl
  · rename_i h; simp only [total, total_mlItems, h]; rfl

theorem total_arcItems (S : SS) : ∀ i, total d2 w.length (site w) (S.arcItems i) = (loopsOf d2 w).loops i S := by
  induction S with
  | nil => intro i; rfl
  | dot r ih => intro i; exact ih (i + 1)
  | arc x r ihx ihr =>
    intro i
    simp only [SS.arcItems, total_append, total_loopItems, ihx, ihr, Loops.loops]
    omega

theorem energy_eq_total (S : SS) : (loopsOf d2 w).energy S = total d2 w.length (site w) S.items := by
  simp [Loops.energy, SS.items, total_append, total_extItems, total_arcItems]

theorem ok_iff_arcs (S : SS) : ∀ i, (loopsOf d2 w).ok i S = true ↔
    ∀ p ∈ S.arcs i, p.1 + 4 ≤ p.2 ∧ legalGU (site w p.1) (site w p.2) = true := by
  induction S with
  | nil => intro i; simp [Loops.ok, SS.arcs]
  | dot r ih => intro i; simpa [Loops.ok, SS.arcs] using ih (i + 1)
  | arc x r ihx ihr =>
    intro i
    simp only [Loops.ok, SS.arcs, Bool.and_eq_true, ihx, ihr, List.mem_cons, List.mem_append]
    have hp : (loopsOf d2 w).pair i (i + x.size + 1) = true ↔
        i + 4 ≤ i + x.size + 1 ∧ legalGU (site w i) (site w (i + x.size + 1)) = true := by simp [loopsOf]
    rw [hp]
    constructor
    · rintro ⟨⟨h1, h2⟩, h3⟩ p (rfl | hp | hp)
      · exact h1
      · exact h2 p hp
      · exact h3 p hp
    · intro h
      exact ⟨⟨h _ (Or.inl rfl), fun p hp => h p (Or.inr (Or.inl hp))⟩, fun p hp => h p (Or.inr (Or.inr hp))⟩
end

/-! ## The letters a term depends on -/

/-- The sites `i, …, i + c - 1`. -/
def run : Nat → Nat → List Nat
  | 0, _ => []
  | c + 1, i => i :: run c (i + 1)

/-- Sites whose letters enter a term. -/
def sitesOf (n : Nat) : Item → List Nat
  | .ext i j => i :: j :: ((if 0 < i then [i - 1] else []) ++ if j + 1 < n then [j + 1] else [])
  | .hairpin i j => if j = i + 4 ∨ j = i + 5 ∨ j = i + 7 then run (j + 1 - i) i else [i, j, i + 1, j - 1]
  | .interior i j k l => if k = i + 1 ∨ j = l + 1 then [i, j, k, l] else [i, j, k, l, i + 1, j - 1, l + 1, k - 1]
  | .mlClose i j => [i, j, j - 1, i + 1]
  | .mlBranch i j => [i, j, i - 1, j + 1]
  | .mlUnp => []

theorem letters_congr {f g : Nat → Base} : ∀ c i, (∀ s ∈ run c i, f s = g s) → letters f c i = letters g c i
  | 0, _, _ => rfl
  | c + 1, i, h => by
    simp only [letters]
    rw [h i (by simp [run]), letters_congr c (i + 1) fun s hs => h s (by simp [run, hs])]

theorem mem_run : ∀ c i s, i ≤ s → s < i + c → s ∈ run c i
  | 0, _, _, h1, h2 => by omega
  | c + 1, i, s, h1, h2 => by
    simp only [run, List.mem_cons]
    by_cases h : s = i
    · exact Or.inl h
    · exact Or.inr (mem_run c (i + 1) s (by omega) (by omega))

theorem interiorT_left (b t u : Nat) (x y x' y' z1 z2 z3 z4 : Base) :
    interiorT 0 b t u x y x' y' = interiorT 0 b t u z1 z2 z3 z4 := by
  match b with
  | 0 => rfl
  | 1 => rfl
  | b + 2 => rfl

theorem interiorT_right (a t u : Nat) (x y x' y' z1 z2 z3 z4 : Base) :
    interiorT a 0 t u x y x' y' = interiorT a 0 t u z1 z2 z3 z4 := by
  match a with
  | 0 => rfl
  | 1 => rfl
  | a + 2 => rfl

theorem evalF_congr {d2 : Bool} {n : Nat} {f g : Nat → Base} {t : Item} (h : ∀ s ∈ sitesOf n t, f s = g s) :
    evalF d2 n f t = evalF d2 n g t := by
  cases t with
  | mlUnp => rfl
  | mlClose i j => simp only [sitesOf, List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq] at h; simp only [evalF, h]
  | mlBranch i j => simp only [sitesOf, List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq] at h; simp only [evalF, h]
  | ext i j =>
    simp only [sitesOf, List.mem_cons, List.mem_append, forall_eq_or_imp] at h
    obtain ⟨h1, h2, h3⟩ := h
    simp only [evalF, extE, h1, h2]
    by_cases hi : 0 < i
    · have e1 : f (i - 1) = g (i - 1) := h3 _ (Or.inl (by simp [hi]))
      by_cases hj : j + 1 < n
      · have e2 : f (j + 1) = g (j + 1) := h3 _ (Or.inr (by simp [hj]))
        simp only [e1, e2]
      · simp only [e1, hj, ite_false]
    · by_cases hj : j + 1 < n
      · have e2 : f (j + 1) = g (j + 1) := h3 _ (Or.inr (by simp [hj]))
        simp only [e2, hi, ite_false]
      · simp only [hi, hj, ite_false]
  | hairpin i j =>
    simp only [sitesOf] at h
    by_cases hs : j = i + 4 ∨ j = i + 5 ∨ j = i + 7
    · rw [ite_eq_left hs] at h
      have e : ∀ s, i ≤ s → s ≤ j → f s = g s := fun s h1 h2 => h s (mem_run _ _ _ h1 (by omega))
      have e0 := letters_congr _ _ h
      simp only [evalF, hairpinE, special, ite_eq_left hs, e0, e i (by omega) (by omega), e j (by omega) (by omega),
        e (i + 1) (by omega) (by omega), e (j - 1) (by omega) (by omega)]
    · rw [ite_eq_right hs] at h
      simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq] at h
      simp only [evalF, hairpinE, special, ite_eq_right hs, h]
  | interior i j k l =>
    simp only [sitesOf] at h
    by_cases hs : k = i + 1 ∨ j = l + 1
    · rw [ite_eq_left hs] at h
      simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq] at h
      obtain ⟨h1, h2, h3, h4⟩ := h
      simp only [evalF, interiorE, h1, h2, h3, h4]
      rcases hs with hs | hs
      · rw [show k - (i + 1) = 0 by omega]; exact interiorT_left ..
      · rw [show j - (l + 1) = 0 by omega]; exact interiorT_right ..
    · rw [ite_eq_right hs] at h
      simp only [List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq] at h
      simp only [evalF, interiorE, h]

/-! ## Partial words

A partial word is a number with one octal digit for each site: 0 if the letter is open, and 4, 5, 6, 7 for A, C, G, U. -/

/-- Digit of the site `s`. -/
def digit (a s : Nat) : Nat := a / 8 ^ s % 8

def decided (a s : Nat) : Bool := Nat.ble 4 (digit a s)

/-- The letter of a site (A if it is open). -/
def fill (a s : Nat) : Base :=
  match digit a s with
  | 5 => .C
  | 6 => .G
  | 7 => .U
  | _ => .A

/-- Decide the letter of an open site. -/
def put (a s : Nat) (b : Base) : Nat := a + (4 + letter b) * 8 ^ s

/-- Every site is open or decided, and the word `w` agrees with the decided letters. -/
def Agrees (a : Nat) (w : List Base) : Prop := ∀ s, digit a s = 0 ∨ (decided a s = true ∧ site w s = fill a s)

theorem Agrees.eq {a : Nat} {w : List Base} (h : Agrees a w) {s : Nat} (hd : decided a s = true) : site w s = fill a s := by
  rcases h s with h0 | h1
  · unfold decided at hd; rw [h0] at hd; simp at hd
  · exact h1.2

theorem digit_add {a s v : Nat} (hb : v < 8) (h : digit a s = 0) (t : Nat) :
    digit (a + v * 8 ^ s) t = if t = s then v else digit a t := by
  unfold digit at *
  have h8 : ∀ k, 0 < 8 ^ k := fun k => Nat.pow_pos (by decide)
  rcases Nat.lt_trichotomy t s with hts | rfl | hts
  · rw [ite_eq_right (by omega)]
    obtain ⟨d, rfl⟩ : ∃ d, s = t + (d + 1) := ⟨s - t - 1, by omega⟩
    rw [Nat.pow_add, show v * (8 ^ t * 8 ^ (d + 1)) = 8 ^ t * (v * 8 ^ d * 8) by rw [Nat.pow_succ]; ac_rfl,
      Nat.add_mul_div_left _ _ (h8 t), Nat.add_mul_mod_self_right]
  · rw [ite_eq_left rfl, Nat.add_mul_div_right _ _ (h8 t), Nat.add_mod, h, Nat.zero_add, Nat.mod_mod, Nat.mod_eq_of_lt hb]
  · rw [ite_eq_right (by omega)]
    obtain ⟨d, rfl⟩ : ∃ d, t = s + 1 + d := ⟨t - s - 1, by omega⟩
    have key : (a + v * 8 ^ s) / 8 ^ (s + 1) = a / 8 ^ (s + 1) := by
      rw [Nat.pow_succ, ← Nat.div_div_eq_div_mul, ← Nat.div_div_eq_div_mul, Nat.add_mul_div_right _ _ (h8 s)]
      omega
    rw [Nat.pow_add, ← Nat.div_div_eq_div_mul, ← Nat.div_div_eq_div_mul, key]

theorem digit_put {a s : Nat} (h : digit a s = 0) (b : Base) (t : Nat) : digit (put a s b) t = if t = s then 4 + letter b else digit a t :=
  digit_add (by cases b <;> decide) h t

theorem decided_put {a s : Nat} (h : digit a s = 0) (b : Base) {t : Nat} (ht : decided a t = true ∨ t = s) :
    decided (put a s b) t = true := by
  unfold decided
  rw [digit_put h]
  split
  · cases b <;> rfl
  · rename_i hne; exact ht.resolve_right hne

theorem Agrees.put {a s : Nat} {w : List Base} (ha : Agrees a w) (h : digit a s = 0) {b : Base} (hb : site w s = b) :
    Agrees (put a s b) w := by
  intro t
  unfold decided fill
  rw [digit_put h]
  split
  · rename_i hts; subst hts; rw [hb]; cases b <;> exact Or.inr ⟨rfl, rfl⟩
  · exact ha t

theorem agrees_zero (w : List Base) : Agrees 0 w := fun s => Or.inl (by simp [digit])

/-- The digits of the sites in the list; all other sites are open. -/
def mask (a : Nat) : List Nat → Nat
  | [] => 0
  | s :: l => if Nat.beq (digit (mask a l) s) 0 then mask a l + digit a s * 8 ^ s else mask a l

theorem digit_mask (a : Nat) : ∀ (l : List Nat) (t : Nat), (digit (mask a l) t = 0 ∨ digit (mask a l) t = digit a t) ∧
    (t ∈ l → digit (mask a l) t = digit a t)
  | [], t => by simp [mask, digit]
  | s :: l, t => by
    have ih := digit_mask a l
    have hd : digit a s < 8 := Nat.mod_lt _ (by decide)
    simp only [mask]
    split
    · rename_i h
      rw [digit_add hd (Nat.eq_of_beq_eq_true h)]
      split
      · rename_i hts; subst hts; exact ⟨Or.inr rfl, fun _ => rfl⟩
      · rename_i hts; exact ⟨(ih t).1, fun hm => (ih t).2 ((List.mem_cons.1 hm).resolve_left hts)⟩
    · rename_i h
      have hs : digit (mask a l) s ≠ 0 := fun e => h (by rw [e]; rfl)
      refine ⟨(ih t).1, fun hm => ?_⟩
      rcases List.mem_cons.1 hm with rfl | hm
      · exact (ih t).1.resolve_left hs
      · exact (ih t).2 hm

theorem Agrees.mask {a : Nat} {w : List Base} (h : Agrees a w) (l : List Nat) : Agrees (mask a l) w := by
  intro s
  rcases (digit_mask a l s).1 with h0 | h1
  · exact Or.inl h0
  · rcases h s with h2 | h2
    · exact Or.inl (h1.trans h2)
    · refine Or.inr ?_; unfold decided fill at *; rw [h1]; exact h2

/-- `k n`, where the kernel computes `n` first; equal arguments then lead to equal terms, which are evaluated once. -/
def force (n : Nat) (k : Nat → Nat) : Nat := Nat.rec (k 0) (fun m _ => k (Nat.succ m)) n + 0

theorem force_eq (n : Nat) (k : Nat → Nat) : force n k = k n := by cases n <;> rfl

/-! ## Bounds over open letters -/

/-- The pairs of a term. -/
def pairsOf : Item → List (Nat × Nat)
  | .ext i j | .hairpin i j | .mlClose i j | .mlBranch i j => [(i, j)]
  | .interior i j k l => [(i, j), (k, l)]
  | .mlUnp => []

/-- The pairs of the term are legal. -/
def legalItem (f : Nat → Base) (t : Item) : Bool := (pairsOf t).all fun p => legalGU (f p.1) (f p.2)

/-- Maximum (`up`) or minimum of a term over the letters of the sites `us`, restricted to legal pairs; all other sites of the
term are decided in `a`.  `c` is the value so far. -/
def extreme (d2 : Bool) (n : Nat) (up : Bool) (t : Item) : List Nat → Nat → Int
  | [], a => if legalItem (fill a) t then evalF d2 n (fill a) t else if up then -1000000 else 1000000
  | u :: us, a =>
    if up then max (max (extreme d2 n up t us (put a u .A)) (extreme d2 n up t us (put a u .C)))
      (max (extreme d2 n up t us (put a u .G)) (extreme d2 n up t us (put a u .U)))
    else min (min (extreme d2 n up t us (put a u .A)) (extreme d2 n up t us (put a u .C)))
      (min (extreme d2 n up t us (put a u .G)) (extreme d2 n up t us (put a u .U)))

/-- The open sites of a list, without repetitions. -/
def openSites (a : Nat) : List Nat → List Nat
  | [] => []
  | s :: l => if Nat.beq (digit a s) 0 && !(openSites a l).contains s then s :: openSites a l else openSites a l

theorem openSites_zero {a : Nat} : ∀ {l : List Nat} {s : Nat}, s ∈ openSites a l → digit a s = 0
  | [], s, h => by simp [openSites] at h
  | t :: l, s, h => by
    simp only [openSites] at h
    split at h
    · rename_i hc
      simp only [Bool.and_eq_true] at hc
      rcases List.mem_cons.1 h with rfl | h
      · exact Nat.eq_of_beq_eq_true hc.1
      · exact openSites_zero h
    · exact openSites_zero h

theorem nodup_openSites (a : Nat) : ∀ l : List Nat, (openSites a l).Nodup
  | [] => by simp [openSites]
  | t :: l => by
    simp only [openSites]
    split
    · rename_i hc
      simp only [Bool.and_eq_true, Bool.not_eq_true', List.contains_eq_mem, decide_eq_false_iff_not] at hc
      exact List.nodup_cons.2 ⟨hc.2, nodup_openSites a l⟩
    · exact nodup_openSites a l

theorem mem_openSites {a : Nat} : ∀ {l : List Nat} {s : Nat}, s ∈ l → digit a s = 0 → s ∈ openSites a l
  | t :: l, s, h, h0 => by
    simp only [openSites]
    by_cases hm : s ∈ openSites a l
    · split
      · exact List.mem_cons_of_mem _ hm
      · exact hm
    · rcases List.mem_cons.1 h with rfl | h
      · rw [ite_eq_left (by simp [h0, hm])]; exact List.mem_cons_self ..
      · exact absurd (mem_openSites h h0) hm

theorem extreme_spec {d2 : Bool} {n : Nat} {t : Item} {w : List Base} (hl : legalItem (site w) t = true)
    (hp : ∀ p ∈ pairsOf t, p.1 ∈ sitesOf n t ∧ p.2 ∈ sitesOf n t) : ∀ (us : List Nat) (a : Nat), Agrees a w →
    (∀ s ∈ sitesOf n t, decided a s = true ∨ s ∈ us) → (∀ u ∈ us, digit a u = 0) → us.Nodup →
    evalF d2 n (site w) t ≤ extreme d2 n true t us a ∧ extreme d2 n false t us a ≤ evalF d2 n (site w) t := by
  intro us
  induction us with
  | nil =>
    intro a ha hd _ _
    have he : ∀ s ∈ sitesOf n t, site w s = fill a s := fun s h => ha.eq ((hd s h).resolve_right (by simp))
    have h1 : legalItem (fill a) t = true := by
      simp only [legalItem, List.all_eq_true] at hl ⊢
      intro p h
      rw [← he _ (hp p h).1, ← he _ (hp p h).2]; exact hl p h
    simp only [extreme, h1, ite_true, evalF_congr he]
    omega
  | cons u us ih =>
    intro a ha hd hr hn
    have h0 : digit a u = 0 := hr u (List.mem_cons_self ..)
    have hn := List.nodup_cons.1 hn
    have h := ih (put a u (site w u)) (ha.put h0 rfl) (fun s hm => by
      rcases hd s hm with h | h
      · exact Or.inl (decided_put h0 _ (Or.inl h))
      · rcases List.mem_cons.1 h with h | h
        · exact Or.inl (decided_put h0 _ (Or.inr h))
        · exact Or.inr h) (fun v hv => by
          have hvu : v ≠ u := by rintro rfl; exact hn.1 hv
          rw [digit_put h0, ite_eq_right hvu]; exact hr v (List.mem_cons_of_mem _ hv)) hn.2
    simp only [extreme, ite_true, Bool.false_eq_true, ite_false]
    generalize site w u = b at h
    cases b <;> constructor <;> omega

/-! ## Rivals and trees -/

/-- A rival structure with its new pairs and the terms that do not cancel against the target. -/
structure Rival where
  S : SS
  new : List (Nat × Nat)
  gain : List Item
  loss : List Item

/-- The data of a rival are correct. -/
def rivalOK (n : Nat) (T : SS) (r : Rival) : Bool :=
  decide (r.S ≠ T) && r.S.size == T.size && ((r.S.arcs 0).all fun p => decide (p.1 + 4 ≤ p.2)) &&
  decide (cancel r.S.items T.items = (r.gain, r.loss)) &&
  ((r.S.arcs 0).all fun p => (T.arcs 0).contains p || r.new.contains p) &&
  (r.gain.all fun t => (pairsOf t).all fun p => (r.S.arcs 0).contains p && (sitesOf n t).contains p.1 && (sitesOf n t).contains p.2) &&
  (r.loss.all fun t => (pairsOf t).all fun p => (T.arcs 0).contains p && (sitesOf n t).contains p.1 && (sitesOf n t).contains p.2)

/-- Offset that makes all values natural numbers. -/
def shift : Int := 10000

/-- `shift +` the maximum of a term (`up`), or `shift -` the minimum, over the open letters. -/
def costAt (d2 : Bool) (n : Nat) (up : Bool) (t : Item) (a : Nat) : Nat :=
  (if up then shift + extreme d2 n true t (openSites a (sitesOf n t)) a
    else shift - extreme d2 n false t (openSites a (sitesOf n t)) a).toNat

/-- The value depends only on the letters of the term. -/
def cost (d2 : Bool) (n : Nat) (up : Bool) (a : Nat) (t : Item) : Nat := force (mask a (sitesOf n t)) fun b => costAt d2 n up t b + 0

/-- Sum over a list of terms. -/
def costs (d2 : Bool) (n : Nat) (up : Bool) (a : Nat) : List Item → Nat
  | [] => 0
  | t :: ts => cost d2 n up a t + costs d2 n up a ts

/-- The rival is compatible with all words that agree with `a`, and beats the target up to `g` on all of them. -/
def leafOK (d2 : Bool) (n g : Nat) (a : Nat) (r : Rival) : Bool :=
  (r.new.all fun p => decided a p.1 && decided a p.2 && legalGU (fill a p.1) (fill a p.2)) &&
  Nat.blt (costs d2 n true a r.gain + costs d2 n false a r.loss) ((r.gain.length + r.loss.length) * 10000 + g)

/-- Both sites are open and different. -/
def freePair (a i j : Nat) : Bool := Nat.beq (digit a i) 0 && Nat.beq (digit a j) 0 && !Nat.beq j i

def checkTree (d2 : Bool) (T : SS) (g : Nat) (rs : List Rival) : Nat → Tree → Bool
  | a, .leaf k =>
    match rs[k]? with
    | some r => leafOK d2 T.size g a r
    | none => false
  | a, .pair i j au ua cg gc gu ug =>
    ((T.arcs 0).contains (i, j) && freePair a i j) &&
    (checkTree d2 T g rs (put (put a i .A) j .U) au && (checkTree d2 T g rs (put (put a i .U) j .A) ua &&
    (checkTree d2 T g rs (put (put a i .C) j .G) cg && (checkTree d2 T g rs (put (put a i .G) j .C) gc &&
    (checkTree d2 T g rs (put (put a i .G) j .U) gu && checkTree d2 T g rs (put (put a i .U) j .G) ug)))))
  | a, .base i ta tc tg tu =>
    Nat.beq (digit a i) 0 && (checkTree d2 T g rs (put a i .A) ta && (checkTree d2 T g rs (put a i .C) tc &&
    (checkTree d2 T g rs (put a i .G) tg && checkTree d2 T g rs (put a i .U) tu)))

theorem cost_spec {d2 : Bool} {n : Nat} {w : List Base} {a : Nat} (ha : Agrees a w) {t : Item} (hl : legalItem (site w) t = true)
    (hp : ∀ p ∈ pairsOf t, p.1 ∈ sitesOf n t ∧ p.2 ∈ sitesOf n t) :
    evalF d2 n (site w) t + shift ≤ cost d2 n true a t ∧ shift - evalF d2 n (site w) t ≤ cost d2 n false a t := by
  have hm := ha.mask (sitesOf n t)
  have he := extreme_spec (d2 := d2) hl hp (openSites (mask a (sitesOf n t)) (sitesOf n t)) (mask a (sitesOf n t)) hm
    (fun s hs => by
      rcases hm s with h0 | h1
      · exact Or.inr (mem_openSites hs h0)
      · exact Or.inl h1.1)
    (fun u hu => openSites_zero hu) (nodup_openSites _ _)
  simp only [cost, force_eq, costAt, ite_true, Bool.false_eq_true, ite_false, Nat.add_zero]
  omega

/-- The pairs of all terms of a list are in `arcs`. -/
private theorem costs_spec {d2 : Bool} {n : Nat} {w : List Base} {a : Nat} {arcs : List (Nat × Nat)}
    (ha : Agrees a w) (hl : ∀ p ∈ arcs, legalGU (site w p.1) (site w p.2) = true) : ∀ ts : List Item,
    (ts.all fun t => (pairsOf t).all fun p => arcs.contains p && (sitesOf n t).contains p.1 && (sitesOf n t).contains p.2) = true →
    total d2 n (site w) ts + ts.length * shift ≤ costs d2 n true a ts ∧ ts.length * shift - total d2 n (site w) ts ≤ costs d2 n false a ts
  | [], _ => by simp [total, costs]
  | t :: ts, h => by
    simp only [List.all_cons, Bool.and_eq_true, List.all_eq_true, List.contains_iff_mem] at h
    obtain ⟨h2, h3⟩ := h
    have ih := costs_spec (d2 := d2) ha hl ts (by simpa [List.all_eq_true] using h3)
    have he := cost_spec (d2 := d2) (n := n) ha (t := t)
      (by simp only [legalItem, List.all_eq_true]; exact fun p hp => hl p (h2 p hp).1.1) (fun p hp => ⟨(h2 p hp).1.2, (h2 p hp).2⟩)
    simp only [total, costs, List.length_cons, shift] at *
    omega

theorem checkTree_sound {d2 : Bool} {T : SS} {g : Nat} {rs : List Rival} (hr : rs.all (rivalOK T.size T) = true)
    {w : List Base} (hw : (loopsOf d2 w).Unique w.length T g) (t : Tree) :
    ∀ a : Nat, Agrees a w → checkTree d2 T g rs a t = true → False := by
  have hT := (ok_iff_arcs d2 w T 0).mp hw.2.1.2
  have hn : T.size = w.length := hw.2.1.1
  induction t with
  | leaf k =>
    intro a ha h
    simp only [checkTree] at h
    cases hk : rs[k]? with
    | none => rw [hk] at h; simp at h
    | some r =>
      rw [hk] at h
      simp only [leafOK, Bool.and_eq_true, List.all_eq_true, Nat.blt_eq] at h
      obtain ⟨hnew, hlt⟩ := h
      have hS := List.all_eq_true.mp hr r (List.mem_of_getElem? hk)
      simp only [rivalOK, Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq] at hS
      obtain ⟨⟨⟨⟨⟨⟨hne, hsz⟩, hspan⟩, hcan⟩, harc⟩, hgain⟩, hloss⟩ := hS
      have hSl : ∀ p ∈ r.S.arcs 0, legalGU (site w p.1) (site w p.2) = true := by
        intro p hp
        have := List.all_eq_true.1 harc p hp
        simp only [Bool.or_eq_true, List.contains_iff_mem] at this
        rcases this with hm | hm
        · exact (hT p hm).2
        · have := hnew p hm
          rw [ha.eq this.1.1, ha.eq this.1.2]
          exact this.2
      have hc : (loopsOf d2 w).Compat w.length r.S :=
        ⟨by rw [hsz]; exact hw.2.1.1, (ok_iff_arcs d2 w r.S 0).mpr fun p hp =>
          ⟨by simpa using List.all_eq_true.1 hspan p hp, hSl p hp⟩⟩
      have h1 := hw.2.2 r.S hc hne
      rw [energy_eq_total, energy_eq_total, ← hn] at h1
      have h2 := total_cancel d2 T.size (site w) r.S.items T.items
      rw [hcan] at h2
      have h3 := costs_spec (d2 := d2) ha hSl r.gain hgain
      have h4 := costs_spec (d2 := d2) ha (fun p hp => (hT p hp).2) r.loss hloss
      simp only [shift] at h2 h3 h4
      omega
  | pair i j au ua cg gc gu ug h1 h2 h3 h4 h5 h6 =>
    intro a ha h
    simp only [checkTree, Bool.and_eq_true] at h
    obtain ⟨⟨harc, hf⟩, c1, c2, c3, c4, c5, c6⟩ := h
    simp only [freePair, Bool.and_eq_true, Bool.not_eq_true'] at hf
    have hi := Nat.eq_of_beq_eq_true hf.1.1
    have hj := Nat.eq_of_beq_eq_true hf.1.2
    have hji : j ≠ i := fun e => by have := hf.2; rw [e] at this; simp at this
    have go : ∀ x y, site w i = x → site w j = y → Agrees (put (put a i x) j y) w := fun x y hx hy =>
      (ha.put hi hx).put (by rw [digit_put hi, ite_eq_right hji]; exact hj) hy
    have hs := (hT (i, j) (by simpa using harc)).2
    simp only at hs
    match hx : site w i, hy : site w j with
    | .A, .U => exact h1 _ (go _ _ hx hy) c1
    | .U, .A => exact h2 _ (go _ _ hx hy) c2
    | .C, .G => exact h3 _ (go _ _ hx hy) c3
    | .G, .C => exact h4 _ (go _ _ hx hy) c4
    | .G, .U => exact h5 _ (go _ _ hx hy) c5
    | .U, .G => exact h6 _ (go _ _ hx hy) c6
    | .A, .A | .A, .C | .A, .G | .C, .A | .C, .C | .C, .U | .G, .A | .G, .G | .U, .C | .U, .U =>
      rw [hx, hy] at hs; simp [legalGU] at hs
  | base i ta tc tg tu h1 h2 h3 h4 =>
    intro a ha h
    simp only [checkTree, Bool.and_eq_true] at h
    obtain ⟨hf, c1, c2, c3, c4⟩ := h
    have hi := Nat.eq_of_beq_eq_true hf
    match hx : site w i with
    | .A => exact h1 _ (ha.put hi hx) c1
    | .C => exact h2 _ (ha.put hi hx) c2
    | .G => exact h3 _ (ha.put hi hx) c3
    | .U => exact h4 _ (ha.put hi hx) c4

/-- **Soundness of tree certificates**: no word has `T` as its unique optimum with gap `g`. -/
theorem no_gap_of_tree {d2 : Bool} {T : SS} {g : Nat} {rs : List Rival} {t : Tree} (hr : rs.all (rivalOK T.size T) = true)
    (h : checkTree d2 T g rs 0 t = true) (w : List Base) : ¬ (loopsOf d2 w).Unique w.length T g :=
  fun hw => checkTree_sound hr hw t 0 (agrees_zero w) h

/-- A split on a target pair, from the six subtrees.  Large trees are checked in parts. -/
theorem checkTree_pair {d2 : Bool} {T : SS} {g : Nat} {rs : List Rival} {a i j : Nat} {t1 t2 t3 t4 t5 t6 : Tree}
    (h0 : ((T.arcs 0).contains (i, j) && freePair a i j) = true)
    (h1 : checkTree d2 T g rs (put (put a i .A) j .U) t1 = true) (h2 : checkTree d2 T g rs (put (put a i .U) j .A) t2 = true)
    (h3 : checkTree d2 T g rs (put (put a i .C) j .G) t3 = true) (h4 : checkTree d2 T g rs (put (put a i .G) j .C) t4 = true)
    (h5 : checkTree d2 T g rs (put (put a i .G) j .U) t5 = true) (h6 : checkTree d2 T g rs (put (put a i .U) j .G) t6 = true) :
    checkTree d2 T g rs a (.pair i j t1 t2 t3 t4 t5 t6) = true := by
  rw [checkTree, h0, h1, h2, h3, h4, h5, h6]; rfl

/-- A split on a site, from the four subtrees. -/
theorem checkTree_base {d2 : Bool} {T : SS} {g : Nat} {rs : List Rival} {a i : Nat} {t1 t2 t3 t4 : Tree}
    (h0 : Nat.beq (digit a i) 0 = true) (h1 : checkTree d2 T g rs (put a i .A) t1 = true) (h2 : checkTree d2 T g rs (put a i .C) t2 = true)
    (h3 : checkTree d2 T g rs (put a i .G) t3 = true) (h4 : checkTree d2 T g rs (put a i .U) t4 = true) :
    checkTree d2 T g rs a (.base i t1 t2 t3 t4) = true := by
  rw [checkTree, h0, h1, h2, h3, h4]; rfl

theorem Loops.Unique.mono {L : Loops} {n : Nat} {T : SS} {g g' : Int} (h : L.Unique n T g) (h1 : 1 ≤ g') (h2 : g' ≤ g) :
    L.Unique n T g' :=
  ⟨h1, h.2.1, fun S hS hne => by have := h.2.2 S hS hne; omega⟩

/-- With gap 1 the target is not designable. -/
theorem undesignable_of_tree {T : SS} {rs : List Rival} {t : Tree} (hr : rs.all (rivalOK T.size T) = true)
    (h : checkTree true T 1 rs 0 t = true) : ¬ Designable T := by
  rintro ⟨w, g, hw⟩
  exact no_gap_of_tree hr h w (hw.mono (by decide) hw.1)

end FullTurner
