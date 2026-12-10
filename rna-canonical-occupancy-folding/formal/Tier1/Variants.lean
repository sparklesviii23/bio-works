/-
Independent local openings of an arbitrary secondary structure, and the energy of structures with few of them.

* `vars t`: all structures obtained from `t` by opening pairs in disjoint places.  Two kinds of openings are used: a pair between
  two neighbouring loops that are interior or hairpin loops, and an isolated hairpin in a multiloop, neither first nor last.
* `vars_spec`: every variant with `c` openings is a structure of the same word and costs at most `720 c` dcal/mol more.
* `sum_vars`: the variants give the factor `(1 + δ) ^ opens t`.
* `cost_ge`: `22 · (number of pairs) - 816 · opens t ≤ E(t)` for every word, so a structure with few openings has
  positive energy.
Author: Pomirleanu Vlad-Andrei
-/
import Tier1.Merge
import Tier1.Sums
namespace Tier1
open Turner (Base SS site legalGU)
open FullTurner

namespace D

/-- The loop closed by the pair is not part of an opening further inside, and it is not a multiloop. -/
def free : D .V → Bool
  | hairpin _ => true
  | interior _ v _ => !free v
  | multi _ _ => false

@[simp] theorem free_hairpin (m : Nat) : free (hairpin m) = true := by rw [free]
@[simp] theorem free_interior (a b : Nat) (v : D .V) : free (interior a v b) = !free v := by rw [free]
@[simp] theorem free_multi (m : D .M) (x : D .M1) : free (multi m x) = false := by rw [free]

/-- The content of the outer pair after opening the pair around the given content; `a` and `b` are the unpaired sites between
the two pairs. -/
def open1 (a b : Nat) : D .V → D .V
  | hairpin h => hairpin (a + (h + 2) + b)
  | interior a' v b' => interior (a + 1 + a') v (b' + 1 + b)
  | multi m x => multi m x

/-- An isolated hairpin. -/
def iso : D .M1 → Bool
  | stem (hairpin _) _ => true
  | stem (interior _ _ _) _ => false
  | stem (multi _ _) _ => false

/-- `s` more unpaired sites after the last branch. -/
def grow (s : Nat) : D .M → D .M
  | first u (stem v b) => first u (stem v (b + s))
  | snoc m (stem v b) => snoc m (stem v (b + s))

/-- All variants with the number of openings. -/
def vars : {k : Kind} → D k → List (D k × Nat)
  | _, eps => [(eps, 0)]
  | _, unp w => (vars w).map fun p => (unp p.1, p.2)
  | _, branch w v => (vars w).flatMap fun p => (vars v).map fun q => (branch p.1 q.1, p.2 + q.2)
  | _, hairpin m => [(hairpin m, 0)]
  | _, interior a v b => ((vars v).map fun p => (interior a p.1 b, p.2)) ++
      if free v then (vars v).map fun p => (open1 a b p.1, p.2 + 1) else []
  | _, multi m x => (vars m).flatMap fun p => (vars x).map fun q => (multi p.1 q.1, p.2 + q.2)
  | _, stem v u => (vars v).map fun p => (stem p.1 u, p.2)
  | _, first u x => (vars x).map fun p => (first u p.1, p.2)
  | _, snoc m x => ((vars m).flatMap fun p => (vars x).map fun q => (snoc p.1 q.1, p.2 + q.2)) ++
      if iso x then (vars m).map fun p => (grow x.size p.1, p.2 + 1) else []

/-- Number of independent openings. -/
def opens : {k : Kind} → D k → Nat
  | _, eps => 0
  | _, unp w => opens w
  | _, branch w v => opens w + opens v
  | _, hairpin _ => 0
  | _, interior _ v _ => opens v + if free v then 1 else 0
  | _, multi m x => opens m + opens x
  | _, stem v _ => opens v
  | _, first _ x => opens x
  | _, snoc m x => opens m + opens x + if iso x then 1 else 0

/-- Number of pairs; for `V` without the closing pair. -/
def npairs : {k : Kind} → D k → Nat
  | _, eps => 0
  | _, unp w => npairs w
  | _, branch w v => npairs w + (npairs v + 1)
  | _, hairpin _ => 0
  | _, interior _ v _ => npairs v + 1
  | _, multi m x => npairs m + npairs x
  | _, stem v _ => npairs v + 1
  | _, first _ x => npairs x
  | _, snoc m x => npairs m + npairs x

theorem pairs_dots : ∀ m, (dots m).pairs = 0
  | 0 => rfl
  | m + 1 => pairs_dots m

theorem pairs_append (S T : SS) : (S.append T).pairs = S.pairs + T.pairs := by
  induction S with
  | nil => simp [SS.append, SS.pairs]
  | dot r ih => simpa [SS.append, SS.pairs] using ih
  | arc x r _ ih => simp only [SS.append, SS.pairs, ih]; omega

theorem npairs_eq {k : Kind} (t : D k) : t.npairs = t.toSS.pairs := by
  induction t <;> simp_all [npairs, toSS, pairs_append, pairs_dots, SS.pairs]

/-! ## Sizes of the sums -/

theorem iso_vars {x : D .M1} (h : iso x = true) : vars x = [(x, 0)] ∧ opens x = 0 := by
  match x, h with
  | stem (hairpin _) _, _ => exact ⟨rfl, rfl⟩

section Sum
variable {R : Type} [CommSemiring R]

private theorem sum_prod {α β γ : Type} (l : List (α × Nat)) (l' : List (β × Nat)) (f : α → β → γ) (d : R) :
    (((l.flatMap fun p => l'.map fun q => (f p.1 q.1, p.2 + q.2)).map fun p => d ^ p.2).sum) =
      (l.map fun p => d ^ p.2).sum * (l'.map fun p => d ^ p.2).sum := by
  induction l with
  | nil => simp
  | cons a l ih =>
    rw [List.flatMap_cons, List.map_append, List.sum_append, ih, List.map_cons, List.sum_cons, add_mul]
    congr 1
    rw [List.map_map, ← List.sum_map_mul_left]
    congr 1
    refine List.map_congr_left fun q _ => ?_
    simp [pow_add]

private theorem sum_succ {α γ : Type} (l : List (α × Nat)) (f : α → γ) (d : R) :
    ((l.map fun p => (f p.1, p.2 + 1)).map fun p => d ^ p.2).sum = d * (l.map fun p => d ^ p.2).sum := by
  rw [List.map_map, ← List.sum_map_mul_left]
  congr 1
  refine List.map_congr_left fun q _ => ?_
  simp only [Function.comp, pow_succ]; ring

private theorem sum_same {α γ : Type} (l : List (α × Nat)) (f : α → γ) (d : R) :
    ((l.map fun p => (f p.1, p.2)).map fun p => d ^ p.2).sum = (l.map fun p => d ^ p.2).sum := by
  rw [List.map_map]; rfl

/-- **The variants form a product.** -/
theorem sum_vars (d : R) {k : Kind} (t : D k) : ((vars t).map fun p => d ^ p.2).sum = (1 + d) ^ opens t := by
  induction t with
  | eps => simp [vars, opens]
  | unp w ih => rw [vars, sum_same, ih]; rfl
  | branch w v ihw ihv => rw [vars, sum_prod, ihw, ihv, opens, pow_add]
  | hairpin m => simp [vars, opens]
  | interior a v b ih =>
    rw [vars, List.map_append, List.sum_append, sum_same (vars v) (fun v => interior a v b) d, ih, opens]
    split
    · rw [sum_succ, ih, pow_succ]; ring
    · simp
  | multi m x ihm ihx => rw [vars, sum_prod, ihm, ihx, opens, pow_add]
  | stem v u ih => rw [vars, sum_same (vars v) (fun v => stem v u) d, ih]; rfl
  | first u x ih => rw [vars, sum_same, ih]; rfl
  | snoc m x ihm ihx =>
    rw [vars, List.map_append, List.sum_append, sum_prod, ihm, ihx, opens]
    split
    · rename_i h
      rw [sum_succ, ihm, (iso_vars h).2, pow_succ]; ring
    · simp [pow_add]

end Sum

/-! ## The variants are different -/

/-- The variants of a free loop keep this loop. -/
theorem free_vars {v : D .V} (hf : free v = true) {v' : D .V} {c : Nat} (h : (v', c) ∈ vars v) :
    (∃ m, v = hairpin m ∧ v' = hairpin m) ∨ ∃ a u b u', v = interior a u b ∧ v' = interior a u' b ∧ (u', c) ∈ vars u := by
  cases v with
  | hairpin m => simp only [vars, List.mem_singleton, Prod.mk.injEq] at h; exact Or.inl ⟨m, rfl, h.1⟩
  | interior a u b =>
    simp only [free, Bool.not_eq_true'] at hf
    simp only [vars, hf, Bool.false_eq_true, ite_false, List.append_nil, List.mem_map, Prod.mk.injEq] at h
    obtain ⟨p, hp, h1, h2⟩ := h
    exact Or.inr ⟨a, u, b, p.1, rfl, h1.symm, by rw [← h2]; exact hp⟩
  | multi m x => simp at hf

theorem size_grow (s : Nat) : (m : D .M) → (grow s m).size = m.size + s
  | first u (stem v b) => by simp only [grow, size]; omega
  | snoc m (stem v b) => by simp only [grow, size]; omega

theorem grow_inj (s : Nat) {m m' : D .M} (h : grow s m = grow s m') : m = m' := by
  match m, m' with
  | first u (stem v b), first u' (stem v' b') =>
    simp only [grow, first.injEq, stem.injEq, Nat.add_right_cancel_iff] at h; rw [h.1, h.2.1, h.2.2]
  | first u (stem v b), snoc m' (stem v' b') => simp [grow] at h
  | snoc m (stem v b), first u' (stem v' b') => simp [grow] at h
  | snoc m (stem v b), snoc m' (stem v' b') =>
    simp only [grow, snoc.injEq, stem.injEq, Nat.add_right_cancel_iff] at h; rw [h.1, h.2.1, h.2.2]

/-- Variants have the same size. -/
theorem size_vars {k : Kind} (t : D k) : ∀ p ∈ vars t, p.1.size = t.size := by
  induction t with
  | eps => simp [vars]
  | unp w ih => simp only [vars, List.mem_map]; rintro _ ⟨p, hp, rfl⟩; simp only [size, ih p hp]
  | branch w v ihw ihv =>
    simp only [vars, List.mem_flatMap, List.mem_map]
    rintro _ ⟨p, hp, q, hq, rfl⟩; simp only [size, ihw p hp, ihv q hq]
  | hairpin m => simp [vars]
  | interior a v b ih =>
    intro p' hp'
    rw [vars, List.mem_append] at hp'
    rcases hp' with h | h
    · rw [List.mem_map] at h
      obtain ⟨p, hp, rfl⟩ := h
      simp only [size, ih p hp]
    · split at h
      · rename_i hf
        rw [List.mem_map] at h
        obtain ⟨p, hp, rfl⟩ := h
        have hs := ih p hp
        rcases free_vars hf hp with ⟨m, rfl, e⟩ | ⟨a', u, b', u', rfl, e, hu⟩
        · rw [e]; rfl
        · rw [e] at hs ⊢; simp only [open1, size] at hs ⊢; omega
      · simp at h
  | multi m x ihm ihx =>
    simp only [vars, List.mem_flatMap, List.mem_map]
    rintro _ ⟨p, hp, q, hq, rfl⟩; simp only [size, ihm p hp, ihx q hq]
  | stem v u ih => simp only [vars, List.mem_map]; rintro _ ⟨p, hp, rfl⟩; simp only [size, ih p hp]
  | first u x ih => simp only [vars, List.mem_map]; rintro _ ⟨p, hp, rfl⟩; simp only [size, ih p hp]
  | snoc m x ihm ihx =>
    intro p' hp'
    rw [vars, List.mem_append] at hp'
    rcases hp' with h | h
    · simp only [List.mem_flatMap, List.mem_map] at h
      obtain ⟨p, hp, q, hq, rfl⟩ := h
      simp only [size, ihm p hp, ihx q hq]
    · split at h
      · rw [List.mem_map] at h
        obtain ⟨p, hp, rfl⟩ := h
        simp only [size_grow, size, ihm p hp]
      · simp at h

private theorem nodup_prod {α β γ : Type} {l : List (α × Nat)} {l' : List (β × Nat)} {f : α → β → γ}
    (hf : ∀ a a' b b', f a b = f a' b' → a = a' ∧ b = b') (h : (l.map Prod.fst).Nodup) (h' : (l'.map Prod.fst).Nodup) :
    ((l.flatMap fun p => l'.map fun q => (f p.1 q.1, p.2 + q.2)).map Prod.fst).Nodup := by
  induction l with
  | nil => simp
  | cons a l ih =>
    rw [List.map_cons, List.nodup_cons] at h
    rw [List.flatMap_cons, List.map_append]
    refine List.Nodup.append ?_ (ih h.2) ?_
    · rw [List.map_map, show (Prod.fst ∘ fun q : β × Nat => (f a.1 q.1, a.2 + q.2)) = (fun b => f a.1 b) ∘ Prod.fst from rfl,
        ← List.map_map]
      exact h'.map fun b b' e => (hf _ _ _ _ e).2
    · intro c h1 h2
      simp only [List.mem_map, List.mem_flatMap] at h1 h2
      obtain ⟨_, ⟨q, _, rfl⟩, rfl⟩ := h1
      obtain ⟨_, ⟨p, hp, q', _, rfl⟩, e⟩ := h2
      exact h.1 (List.mem_map.2 ⟨p, hp, (hf _ _ _ _ e).1⟩)

private theorem nodup_map {α γ : Type} {l : List (α × Nat)} {f : α → γ} (c : Nat)
    (hf : ∀ a ∈ l.map Prod.fst, ∀ a' ∈ l.map Prod.fst, f a = f a' → a = a') (h : (l.map Prod.fst).Nodup) :
    ((l.map fun p => (f p.1, p.2 + c)).map Prod.fst).Nodup := by
  rw [List.map_map, show (Prod.fst ∘ fun p : α × Nat => (f p.1, p.2 + c)) = f ∘ Prod.fst from rfl, ← List.map_map]
  exact List.Nodup.map_on hf h

/-- **No variant is listed twice.** -/
theorem nodup_vars {k : Kind} (t : D k) : ((vars t).map Prod.fst).Nodup := by
  induction t with
  | eps => simp [vars]
  | unp w ih => exact nodup_map 0 (fun _ _ _ _ h => unp.inj h) ih
  | branch w v ihw ihv => exact nodup_prod (fun _ _ _ _ h => branch.inj h) ihw ihv
  | hairpin m => simp [vars]
  | interior a v b ih =>
    rw [vars, List.map_append]
    refine List.Nodup.append (nodup_map 0 (fun _ _ _ _ h => (interior.inj h).2.1) ih) ?_ ?_
    · split
      · rename_i hf
        refine nodup_map 1 ?_ ih
        intro v1 h1 v2 h2 e
        simp only [List.mem_map, Prod.exists, exists_and_right, exists_eq_right] at h1 h2
        obtain ⟨c1, h1⟩ := h1
        obtain ⟨c2, h2⟩ := h2
        rcases free_vars hf h1 with ⟨m, rfl, e1⟩ | ⟨a', u, b', u', rfl, e1, _⟩
        · rcases free_vars hf h2 with ⟨m', hm, e2⟩ | ⟨_, _, _, _, hm, _⟩
          · rw [e1, e2]; exact hm
          · cases hm
        · rcases free_vars hf h2 with ⟨m', hm, e2⟩ | ⟨a2, u2, b2, u2', hm, e2, _⟩
          · cases hm
          · obtain ⟨rfl, rfl, rfl⟩ := interior.inj hm
            rw [e1, e2] at e ⊢
            simp only [open1, interior.injEq] at e
            rw [e.2.1]
      · simp
    · split
      · rename_i hf
        intro t h1 h2
        simp only [List.mem_map] at h1 h2
        obtain ⟨_, ⟨p, _, rfl⟩, rfl⟩ := h1
        obtain ⟨_, ⟨q, hq, rfl⟩, e⟩ := h2
        rcases free_vars (c := q.2) hf hq with ⟨m, _, e1⟩ | ⟨a', u, b', u', _, e1, _⟩
        · rw [e1] at e; simp [open1] at e
        · rw [e1] at e; simp only [open1, interior.injEq] at e; omega
      · simp
  | multi m x ihm ihx => exact nodup_prod (fun _ _ _ _ h => multi.inj h) ihm ihx
  | stem v u ih => exact nodup_map 0 (fun _ _ _ _ h => (stem.inj h).1) ih
  | first u x ih => exact nodup_map 0 (fun _ _ _ _ h => (first.inj h).2) ih
  | snoc m x ihm ihx =>
    rw [vars, List.map_append]
    refine List.Nodup.append (nodup_prod (fun _ _ _ _ h => snoc.inj h) ihm ihx) ?_ ?_
    · split
      · exact nodup_map 1 (fun _ _ _ _ h => grow_inj _ h) ihm
      · simp
    · split
      · intro t h1 h2
        simp only [List.mem_map, List.mem_flatMap] at h1 h2
        obtain ⟨_, ⟨p, hp, q, _, rfl⟩, rfl⟩ := h1
        obtain ⟨_, ⟨r, hr, rfl⟩, e⟩ := h2
        have s1 := size_vars m p hp
        have s2 := size_vars m r hr
        simp only at e
        match hm : r.1 with
        | first u (stem v b) => rw [hm] at e; simp [grow] at e
        | snoc m' (stem v b) =>
          rw [hm] at e s2
          simp only [grow, snoc.injEq] at e
          rw [← e.1] at s1
          simp only [size] at s2
          omega
      · simp

/-! ## Costs of the variants -/

section Cost
variable {d2 : Bool} {w : List Base} {B : Nat}

theorem good_pair {v : D .V} {i : Nat} (h : v.good (loopsOf d2 w) B i = true) :
    (loopsOf d2 w).pair i (i + v.size + 1) = true := by
  have := v.goodSpec (L := loopsOf d2 w) (B := B) i
  rw [this, Bool.and_eq_true, Bool.and_eq_true] at h
  exact h.1.1

/-- Helix ends in a multiloop. -/
theorem stem_ge {p q : Base} (h : legalGU p q = true) (x y : Base) : -250 + 90 * weak (ptype p q) ≤ stemE d2 (ptype p q) x y := by
  have key : allPair (fun p q => allB fun x => allB fun y =>
      decide (-250 + 90 * weak (ptype p q) ≤ stemE true (ptype p q) x y) &&
      decide (-250 + 90 * weak (ptype p q) ≤ stemE false (ptype p q) x y)) = true := by decide +kernel
  have := allB_spec (allB_spec (allPair_spec key h) x) y
  simp only [Bool.and_eq_true, decide_eq_true_eq] at this
  cases d2
  · exact this.2
  · exact this.1

/-- An isolated hairpin in a multiloop never has negative energy. -/
theorem iso_ge {i m : Nat} (h : (loopsOf d2 w).pair i (i + m + 1) = true) :
    0 ≤ (loopsOf d2 w).mlBranch i (i + m + 1) + (loopsOf d2 w).hairpin i (i + m + 1) := by
  obtain ⟨h4, hp⟩ := pair_iff.1 h
  have h1 := stem_ge (d2 := d2) hp (site w (i - 1)) (site w (i + m + 1 + 1))
  have h2 := (hairpin_bound (f := site w) h4 hp).1
  have h3 := weak_nonneg (ptype (site w i) (site w (i + m + 1)))
  show 0 ≤ stemE d2 _ _ _ + hairpinE (site w) i (i + m + 1)
  omega

theorem cost_grow (s : Nat) : (m : D .M) → (i : Nat) → (grow s m).cost (loopsOf d2 w) i = m.cost (loopsOf d2 w) i ∧
    (grow s m).good (loopsOf d2 w) B i = m.good (loopsOf d2 w) B i
  | first u (stem v b), i => by
    have h0 : (loopsOf d2 w).mlUnp = 0 := rfl
    exact ⟨by simp [grow, cost, h0], rfl⟩
  | snoc m (stem v b), i => by
    have h0 : (loopsOf d2 w).mlUnp = 0 := rfl
    exact ⟨by simp [grow, cost, h0], rfl⟩

/-- **Every variant is a structure of the word and costs at most 720 dcal/mol for each opening.** -/
theorem vars_spec {k : Kind} (t : D k) : ∀ i, t.size ≤ B → t.good (loopsOf d2 w) B i = true → ∀ p ∈ vars t,
    p.1.good (loopsOf d2 w) B i = true ∧ p.1.cost (loopsOf d2 w) i ≤ t.cost (loopsOf d2 w) i + 720 * p.2 := by
  induction t with
  | eps => intro i _ _ p hp; simp only [vars, List.mem_singleton] at hp; subst hp; simp [good]
  | unp w' ih =>
    intro i hB hg p' hp'
    simp only [vars, List.mem_map] at hp'
    obtain ⟨p, hp, rfl⟩ := hp'
    exact ih i (by simp only [size] at hB; omega) hg p hp
  | branch w' v ihw ihv =>
    intro i hB hg p' hp'
    simp only [size] at hB
    simp only [good, Bool.and_eq_true] at hg
    simp only [vars, List.mem_flatMap, List.mem_map] at hp'
    obtain ⟨p, hp, q, hq, rfl⟩ := hp'
    obtain ⟨a1, a2⟩ := ihw i (by omega) hg.1 p hp
    obtain ⟨b1, b2⟩ := ihv (i + w'.size) (by omega) hg.2 q hq
    simp only [good, cost, size_vars _ p hp, size_vars _ q hq, a1, b1, Bool.and_self, true_and]
    push_cast; omega
  | hairpin m => intro i _ hg p hp; simp only [vars, List.mem_singleton] at hp; subst hp; simpa using hg
  | interior a v b ih =>
    intro i hB hg p' hp'
    simp only [size] at hB
    have hg0 := hg
    simp only [good, Bool.and_eq_true, decide_eq_true_eq] at hg
    obtain ⟨⟨g1, g2⟩, g3⟩ := hg
    rw [vars, List.mem_append] at hp'
    rcases hp' with h | h
    · rw [List.mem_map] at h
      obtain ⟨p, hp, rfl⟩ := h
      obtain ⟨b1, b2⟩ := ih (i + 1 + a) (by omega) g3 p hp
      simp only [good, cost, size_vars _ p hp, b1, g1, g2, decide_true, Bool.and_self, true_and]
      omega
    · split at h
      · rename_i hf
        rw [List.mem_map] at h
        obtain ⟨p, hp, rfl⟩ := h
        obtain ⟨b1, b2⟩ := ih (i + 1 + a) (by omega) g3 p hp
        have hs := size_vars _ p hp
        obtain ⟨_, q1⟩ := pair_iff.1 g1
        obtain ⟨q4, q2⟩ := pair_iff.1 (good_pair g3)
        rcases free_vars (c := p.2) hf hp with ⟨m, e0, e⟩ | ⟨a', u, b', u', e0, e, hu⟩
        · subst e0
          rw [e] at b1 b2 ⊢
          simp only [size] at g1 g2 q1 q2 q4 hB
          have key := merge_hairpin (site w) (i := i) (j := i + (a + (m + 2) + b) + 1) (k := i + 1 + a) (l := i + 1 + a + m + 1)
            (by omega) (by omega) (by omega) q1 q2
          simp only [open1, good, cost, size, g1, true_and] at b1 b2 ⊢
          have e1 : (loopsOf d2 w).hairpin = hairpinE (site w) := rfl
          have e2 : (loopsOf d2 w).interior = interiorE (site w) := rfl
          simp only [e1, e2] at b2 ⊢
          push_cast; omega
        · subst e0
          rw [e] at b1 b2 hs ⊢
          simp only [size] at g1 g2 q1 q2 q4 hB hs
          have hs' : u'.size = u.size := by omega
          simp only [good, Bool.and_eq_true, decide_eq_true_eq] at b1
          obtain ⟨⟨r1, r2⟩, r3⟩ := b1
          obtain ⟨_, q3⟩ := pair_iff.1 (good_pair r3)
          rw [hs'] at q3
          have key := merge_interior (site w) (i := i) (j := i + (a + (a' + (u.size + 2) + b' + 2) + b) + 1) (k := i + 1 + a)
            (l := i + 1 + a + (a' + (u.size + 2) + b') + 1) (k' := i + 1 + a + 1 + a') (l' := i + 1 + a + 1 + a' + u.size + 1)
            (by omega) (by omega) (by omega) (by omega) (by omega) q1 q2 q3
          simp only [open1, good, cost, size, hs'] at b2 ⊢
          have i1 : i + 1 + (a + 1 + a') = i + 1 + a + 1 + a' := by omega
          have i2 : i + (a + 1 + a' + (u.size + 2) + (b' + 1 + b)) + 1 = i + (a + (a' + (u.size + 2) + b' + 2) + b) + 1 := by omega
          rw [i1, i2]
          have e2 : (loopsOf d2 w).interior = interiorE (site w) := rfl
          rw [e2] at b2 ⊢
          refine ⟨?_, by push_cast; omega⟩
          simp only [g1, r3, Bool.and_true, Bool.true_and, decide_eq_true_eq]
          omega
      · simp at h
  | multi m x ihm ihx =>
    intro i hB hg p' hp'
    simp only [size] at hB
    simp only [good, Bool.and_eq_true] at hg
    simp only [vars, List.mem_flatMap, List.mem_map] at hp'
    obtain ⟨p, hp, q, hq, rfl⟩ := hp'
    obtain ⟨a1, a2⟩ := ihm (i + 1) (by omega) hg.2.1 p hp
    obtain ⟨b1, b2⟩ := ihx (i + 1 + m.size) (by omega) hg.2.2 q hq
    simp only [good, cost, size_vars _ p hp, size_vars _ q hq, a1, b1, hg.1, Bool.and_self, true_and]
    push_cast; omega
  | stem v u ih =>
    intro i hB hg p' hp'
    simp only [size] at hB
    simp only [vars, List.mem_map] at hp'
    obtain ⟨p, hp, rfl⟩ := hp'
    obtain ⟨a1, a2⟩ := ih i (by omega) hg p hp
    simp only [good, cost, size_vars _ p hp, a1, true_and]
    omega
  | first u x ih =>
    intro i hB hg p' hp'
    simp only [size] at hB
    simp only [vars, List.mem_map] at hp'
    obtain ⟨p, hp, rfl⟩ := hp'
    obtain ⟨a1, a2⟩ := ih (i + u) (by omega) hg p hp
    simp only [good, cost, a1, true_and]
    omega
  | snoc m x ihm ihx =>
    intro i hB hg p' hp'
    simp only [size] at hB
    simp only [good, Bool.and_eq_true] at hg
    rw [vars, List.mem_append] at hp'
    rcases hp' with h | h
    · simp only [List.mem_flatMap, List.mem_map] at h
      obtain ⟨p, hp, q, hq, rfl⟩ := h
      obtain ⟨a1, a2⟩ := ihm i (by omega) hg.1 p hp
      obtain ⟨b1, b2⟩ := ihx (i + m.size) (by omega) hg.2 q hq
      simp only [good, cost, size_vars _ p hp, a1, b1, Bool.and_self, true_and]
      push_cast; omega
    · split at h
      · rename_i hi
        rw [List.mem_map] at h
        obtain ⟨p, hp, rfl⟩ := h
        obtain ⟨a1, a2⟩ := ihm i (by omega) hg.1 p hp
        obtain ⟨c1, c2⟩ := cost_grow (d2 := d2) (w := w) (B := B) x.size p.1 i
        simp only [c1, c2, a1, true_and, cost]
        match x, hi, hg.2 with
        | stem (hairpin h) u, _, hx =>
          have h0 : (loopsOf d2 w).mlUnp = 0 := rfl
          have := iso_ge (d2 := d2) (w := w) (i := i + m.size) (m := h) hx
          simp only [cost, size, h0, zero_mul, add_zero]
          push_cast; omega
      · simp at h

/-! ## The energy of structures with few openings -/

/-- Surplus of energy at a pair, by the loop that it closes. -/
def phi : D .V → Int
  | hairpin _ => 158
  | interior _ v _ => if free v then 612 else 250
  | multi _ _ => 612

theorem phi_hairpin (m : Nat) : phi (hairpin m) = 158 := by rw [phi]
theorem phi_interior (a b : Nat) (v : D .V) : phi (interior a v b) = if free v then 612 else 250 := by rw [phi]
theorem phi_multi (m : D .M) (x : D .M1) : phi (multi m x) = 612 := by rw [phi]

/-- Surplus of an `M1` stretch. -/
def psi (x : D .M1) : Int := if iso x then -22 else 0

/-- The lower bound for each nonterminal. -/
def CostGe (L : Loops) (B : Nat) : {k : Kind} → D k → Prop
  | .W, t => ∀ i, t.good L B i = true → 22 * (t.npairs : Int) - 816 * t.opens ≤ t.cost L i
  | .V, t => ∀ i, t.good L B i = true → 22 * ((t.npairs : Int) + 1) - 816 * t.opens + t.phi ≤ t.cost L i
  | .M1, t => ∀ i, t.good L B i = true → 22 * (t.npairs : Int) - 816 * t.opens + t.psi ≤ t.cost L i
  | .M, t => ∀ i, t.good L B i = true → 22 * (t.npairs : Int) - 816 * t.opens - 22 ≤ t.cost L i

/-- Helix ends in the exterior loop. -/
theorem ext_ge {p q : Base} (h : legalGU p q = true) (n i j : Nat) (f : Nat → Base) (hp : f i = p) (hq : f j = q) :
    -170 + 100 * weak (ptype p q) ≤ extE true n f i j := by
  subst hp hq
  rw [extE_eq]
  refine le_trans ?_ (extMin_le _ _ _ _ _ _ h)
  have key : allPair (fun p q => decide (-170 + 100 * weak (ptype p q) ≤ extMin (ptype p q))) = true := by decide +kernel
  exact of_decide_eq_true (allPair_spec key h)

theorem interior_ge {i j k l : Nat} (p1 : legalGU (site w i) (site w j) = true) (p2 : legalGU (site w k) (site w l) = true) :
    -340 ≤ interiorE (site w) i j k l := by
  have h := inter_ge p1 (legal_swap p2) (k - (i + 1)) (j - (l + 1)) (site w (i + 1)) (site w (j - 1)) (site w (l + 1)) (site w (k - 1))
  have w1 := weak_nonneg (ptype (site w i) (site w j))
  have w2 := weak_nonneg (ptype (site w l) (site w k))
  have h3 := asy_nonneg (k - (i + 1)) (j - (l + 1))
  have h4 : -340 ≤ low (k - (i + 1)) (j - (l + 1)) := by
    generalize k - (i + 1) = a
    generalize j - (l + 1) = b
    unfold low
    split
    · rename_i h6; have := ini_ge h6; omega
    · split <;> omega
  unfold interiorE
  omega

/-- **Energy against pairs and openings**, for every word (dangles `-d2`). -/
theorem costGe {k : Kind} (t : D k) : CostGe (full w) B t := by
  induction t with
  | eps => intro i _; simp [npairs, opens, cost]
  | unp w' ih => intro i hg; exact ih i hg
  | branch w' v ihw ihv =>
    intro i hg
    simp only [good, Bool.and_eq_true] at hg
    have a1 := ihw i hg.1
    have a2 := ihv (i + w'.size) hg.2
    obtain ⟨h4, hp⟩ := pair_iff.1 (good_pair hg.2)
    have a3 := ext_ge hp w.length (i + w'.size) (i + w'.size + v.size + 1) (site w) rfl rfl
    have a4 := weak_nonneg (ptype (site w (i + w'.size)) (site w (i + w'.size + v.size + 1)))
    have e : (full w).ext = extE true w.length (site w) := rfl
    simp only [npairs, opens, cost, e]
    have key : 22 * ((v.npairs : Int) + 1) - 816 * v.opens ≤
        extE true w.length (site w) (i + w'.size) (i + w'.size + v.size + 1) + v.cost (full w) (i + w'.size) := by
      cases v with
      | hairpin m =>
        have a5 := (hairpin_bound (f := site w) h4 hp).1
        simp only [size] at a3 a4 a5 ⊢
        simp only [npairs, opens, cost]
        have e1 : (full w).hairpin = hairpinE (site w) := rfl
        rw [e1]; push_cast; omega
      | interior a u b =>
        have : 250 ≤ phi (interior a u b) := by rw [phi_interior]; split <;> omega
        omega
      | multi m x => have : phi (multi m x) = 612 := phi_multi m x; omega
    push_cast; omega
  | hairpin m =>
    intro i hg
    obtain ⟨h4, hp⟩ := pair_iff.1 hg
    have a5 := (hairpin_bound (f := site w) h4 hp).1
    have a6 := weak_le (ptype (site w i) (site w (i + m + 1)))
    show 22 * ((0 : Int) + 1) - 816 * 0 + 158 ≤ hairpinE (site w) i (i + m + 1)
    omega
  | interior a v b ih =>
    intro i hg
    simp only [good, Bool.and_eq_true] at hg
    have a1 := ih (i + 1 + a) hg.2
    obtain ⟨_, p1⟩ := pair_iff.1 hg.1.1
    obtain ⟨_, p2⟩ := pair_iff.1 (good_pair hg.2)
    have a2 := interior_ge (w := w) p1 p2
    have e2 : (full w).interior = interiorE (site w) := rfl
    simp only [npairs, opens, cost, e2, phi_interior]
    cases v with
    | hairpin m =>
      rw [phi_hairpin] at a1
      simp only [npairs, opens, free_hairpin, ite_true] at a1 ⊢
      push_cast at a1 ⊢; omega
    | interior a' u b' =>
      have hf : free (interior a' u b') = !free u := free_interior _ _ _
      rw [phi_interior] at a1
      by_cases hu : free u = true
      · rw [ite_eq_left hu] at a1
        rw [hf, hu]
        simp only [Bool.not_true, Bool.false_eq_true, ite_false]
        push_cast; omega
      · rw [ite_eq_right hu] at a1
        rw [hf, Bool.eq_false_iff.2 hu]
        simp only [Bool.not_false, ite_true]
        push_cast; omega
    | multi m x =>
      rw [phi_multi] at a1
      simp only [free_multi, Bool.false_eq_true, ite_false]
      push_cast; omega
  | multi m x ihm ihx =>
    intro i hg
    have hg0 := hg
    simp only [good, Bool.and_eq_true] at hg
    have a1 := ihm (i + 1) hg.2.1
    have a2 := ihx (i + 1 + m.size) hg.2.2
    obtain ⟨_, p1⟩ := pair_iff.1 hg.1
    have a3 := stem_ge (d2 := true) (legal_swap p1) (site w (i + (m.size + x.size) + 1 - 1)) (site w (i + 1))
    have a4 := weak_nonneg (ptype (site w (i + (m.size + x.size) + 1)) (site w i))
    have a5 : -22 ≤ psi x := by unfold psi; split <;> omega
    have e : (full w).mlClose i (i + (m.size + x.size) + 1) = 930 + stemE true (ptype (site w (i + (m.size + x.size) + 1)) (site w i))
        (site w (i + (m.size + x.size) + 1 - 1)) (site w (i + 1)) := rfl
    rw [phi_multi]
    simp only [npairs, opens, cost]
    push_cast; omega
  | stem v u ih =>
    intro i hg
    have a1 := ih i hg
    obtain ⟨_, p1⟩ := pair_iff.1 (good_pair hg)
    have a3 := stem_ge (d2 := true) p1 (site w (i - 1)) (site w (i + v.size + 1 + 1))
    have a4 := weak_nonneg (ptype (site w i) (site w (i + v.size + 1)))
    have e : (full w).mlBranch i (i + v.size + 1) = stemE true (ptype (site w i) (site w (i + v.size + 1))) (site w (i - 1))
        (site w (i + v.size + 1 + 1)) := rfl
    have h0 : (full w).mlUnp = 0 := rfl
    simp only [npairs, opens, cost, h0, zero_mul, add_zero, psi]
    cases v with
    | hairpin m =>
      have := iso_ge (d2 := true) (w := w) (i := i) (m := m) hg
      simp only [iso, ite_true, npairs, opens, cost, size]
      push_cast; omega
    | interior a u' b =>
      have : 250 ≤ phi (interior a u' b) := by rw [phi_interior]; split <;> omega
      simp only [iso, Bool.false_eq_true, ite_false]
      rw [e]; push_cast; omega
    | multi m x =>
      have : phi (multi m x) = 612 := phi_multi m x
      simp only [iso, Bool.false_eq_true, ite_false]
      rw [e]; push_cast; omega
  | first u x ih =>
    intro i hg
    have a1 := ih (i + u) hg
    have a5 : -22 ≤ psi x := by unfold psi; split <;> omega
    have h0 : (full w).mlUnp = 0 := rfl
    simp only [npairs, opens, cost, h0, zero_mul, zero_add]
    omega
  | snoc m x ihm ihx =>
    intro i hg
    simp only [good, Bool.and_eq_true] at hg
    have a1 := ihm i hg.1
    have a2 := ihx (i + m.size) hg.2
    simp only [npairs, opens, cost]
    unfold psi at a2
    split at a2
    · rename_i h; rw [ite_eq_left h]; push_cast; omega
    · rename_i h; rw [ite_eq_right h]; push_cast; omega

end Cost
end D
end Tier1
