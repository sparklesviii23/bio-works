/-
Words with a fixed translation, and forbidden patterns.

* `codon`: the standard genetic code; `translate` reads a word in triplets, without stop codons.  `Syn p` is the set of all words that encode the peptide `p`.
* `synList p` lists `Syn p` completely (`mem_synList`).
* `maxRun`, `gcCount`, `HasGQuadruplex`: the forbidden patterns `G₃₊ N₁₋₇ G₃₊ N₁₋₇ G₃₊ N₁₋₇ G₃₊`, long runs, extreme GC content.
* `no_synonymous_design`: no word in `Syn p` designs `T`, if each word that is compatible with `T` has another structure that is at least as good.
Author: Pomirleanu Vlad-Andrei
-/
import FullTurner.ZukerSound
namespace Frontiers
open FullTurner
open Turner (Base SS site)

/-! ## The genetic code -/

/-- The 20 standard amino acids. -/
inductive Amino where
  | Ala | Arg | Asn | Asp | Cys | Gln | Glu | Gly | His | Ile | Leu | Lys | Met | Phe | Pro | Ser | Thr | Trp | Tyr | Val
  deriving DecidableEq, Repr

/-- The standard genetic code; `none` for the stop codons UAA, UAG, UGA. -/
def codon : Base → Base → Base → Option Amino
  | .U, .U, .U | .U, .U, .C => some .Phe
  | .U, .U, .A | .U, .U, .G => some .Leu
  | .U, .C, _ => some .Ser
  | .U, .A, .U | .U, .A, .C => some .Tyr
  | .U, .A, .A | .U, .A, .G => none
  | .U, .G, .U | .U, .G, .C => some .Cys
  | .U, .G, .A => none
  | .U, .G, .G => some .Trp
  | .C, .U, _ => some .Leu
  | .C, .C, _ => some .Pro
  | .C, .A, .U | .C, .A, .C => some .His
  | .C, .A, .A | .C, .A, .G => some .Gln
  | .C, .G, _ => some .Arg
  | .A, .U, .U | .A, .U, .C | .A, .U, .A => some .Ile
  | .A, .U, .G => some .Met
  | .A, .C, _ => some .Thr
  | .A, .A, .U | .A, .A, .C => some .Asn
  | .A, .A, .A | .A, .A, .G => some .Lys
  | .A, .G, .U | .A, .G, .C => some .Ser
  | .A, .G, .A | .A, .G, .G => some .Arg
  | .G, .U, _ => some .Val
  | .G, .C, _ => some .Ala
  | .G, .A, .U | .G, .A, .C => some .Asp
  | .G, .A, .A | .G, .A, .G => some .Glu
  | .G, .G, _ => some .Gly

/-- Translation in reading frame 0; `none` if a stop codon occurs or the length is not a multiple of 3. -/
def translate : List Base → Option (List Amino)
  | [] => some []
  | a :: b :: c :: r =>
    match codon a b c, translate r with
    | some x, some p => some (x :: p)
    | _, _ => none
  | _ => none

/-- The synonymous sequence space of a peptide. -/
def Syn (p : List Amino) (w : List Base) : Prop := translate w = some p

def letters4 : List Base := [.A, .C, .G, .U]

/-- All codons of an amino acid. -/
def codonsOf (x : Amino) : List (List Base) :=
  letters4.flatMap fun a => letters4.flatMap fun b => letters4.flatMap fun c => if codon a b c = some x then [[a, b, c]] else []

/-- All words that encode the peptide. -/
def synList : List Amino → List (List Base)
  | [] => [[]]
  | x :: p => (codonsOf x).flatMap fun c => (synList p).map fun r => c ++ r

theorem mem_letters4 (a : Base) : a ∈ letters4 := by cases a <;> decide

theorem mem_codonsOf {x : Amino} {a b c : Base} (h : codon a b c = some x) : [a, b, c] ∈ codonsOf x := by
  simp only [codonsOf, List.mem_flatMap]
  exact ⟨a, mem_letters4 a, b, mem_letters4 b, c, mem_letters4 c, by rw [ite_eq_left h]; exact List.mem_singleton.2 rfl⟩

theorem codon_of_mem {x : Amino} {u : List Base} (h : u ∈ codonsOf x) : ∃ a b c, u = [a, b, c] ∧ codon a b c = some x := by
  simp only [codonsOf, List.mem_flatMap] at h
  obtain ⟨a, _, b, _, c, _, h⟩ := h
  split at h
  · rename_i hc; exact ⟨a, b, c, List.mem_singleton.1 h, hc⟩
  · simp at h

/-- **The list is the complete synonymous space.** -/
theorem mem_synList : ∀ (p : List Amino) (w : List Base), w ∈ synList p ↔ translate w = some p
  | [], w => by
    simp only [synList, List.mem_singleton]
    constructor
    · rintro rfl; rfl
    · intro h
      match w, h with
      | [], _ => rfl
      | [_], h => simp [translate] at h
      | [_, _], h => simp [translate] at h
      | a :: b :: c :: r, h =>
        simp only [translate] at h
        split at h <;> simp at h
  | x :: p, w => by
    simp only [synList, List.mem_flatMap, List.mem_map]
    constructor
    · rintro ⟨u, hu, r, hr, rfl⟩
      obtain ⟨a, b, c, rfl, hc⟩ := codon_of_mem hu
      have := (mem_synList p r).1 hr
      simp only [List.cons_append, List.nil_append, translate, hc, this]
    · intro h
      match w, h with
      | [], h => simp [translate] at h
      | [_], h => simp [translate] at h
      | [_, _], h => simp [translate] at h
      | a :: b :: c :: r, h =>
        simp only [translate] at h
        split at h
        · rename_i y q hy hq
          simp only [Option.some.injEq, List.cons.injEq] at h
          obtain ⟨rfl, rfl⟩ := h
          exact ⟨[a, b, c], mem_codonsOf hy, r, (mem_synList _ r).2 hq, rfl⟩
        · simp at h

/-! ## Patterns -/

/-- Number of letters C and G. -/
def gcCount (w : List Base) : Nat := w.countP fun b => decide (b = .C ∨ b = .G)

/-- The GC content lies between 40 and 60 percent. -/
def Balanced (w : List Base) : Prop := 40 * w.length ≤ 100 * gcCount w ∧ 100 * gcCount w ≤ 60 * w.length

instance (w : List Base) : Decidable (Balanced w) := inferInstanceAs (Decidable (_ ∧ _))

/-- `w` contains `k` equal letters in a row. -/
def HasRun (k : Nat) (w : List Base) : Prop := ∃ u b v, w = u ++ List.replicate k b ++ v

/-- Length of the longest run. -/
def maxRunFrom : Base → Nat → List Base → Nat
  | _, c, [] => c
  | b, c, x :: r => if x = b then maxRunFrom b (c + 1) r else max c (maxRunFrom x 1 r)

def maxRun : List Base → Nat
  | [] => 0
  | b :: r => maxRunFrom b 1 r

private theorem le_maxRunFrom : ∀ (w : List Base) (b : Base) (c : Nat), c ≤ maxRunFrom b c w
  | [], _, _ => Nat.le_refl _
  | x :: r, b, c => by
    simp only [maxRunFrom]
    split
    · have := le_maxRunFrom r b (c + 1); omega
    · exact Nat.le_max_left _ _

private theorem run_le_from : ∀ (u : List Base) (x b : Base) (c k : Nat) (v : List Base), k ≤ maxRunFrom x c (u ++ List.replicate k b ++ v)
  | [], x, b, c, k, v => by
    simp only [List.nil_append]
    have key : ∀ (k : Nat) (c : Nat), c + k ≤ maxRunFrom b c (List.replicate k b ++ v) := by
      intro k
      induction k with
      | zero => intro c; simpa using le_maxRunFrom v b c
      | succ k ih => intro c; simp only [List.replicate_succ, List.cons_append, maxRunFrom, ite_true]; have := ih (c + 1); omega
    cases k with
    | zero => exact Nat.zero_le _
    | succ k =>
      simp only [List.replicate_succ, List.cons_append, maxRunFrom]
      split
      · rename_i h; subst h; have := key k (c + 1); omega
      · have := key k 1; omega
  | y :: u, x, b, c, k, v => by
    simp only [List.cons_append, maxRunFrom]
    split
    · have := run_le_from u x b (c + 1) k v; simpa using this
    · have := run_le_from u y b 1 k v
      simp only [List.append_assoc] at this ⊢; omega

/-- Every run is at most as long as `maxRun`. -/
theorem run_le {k : Nat} {w : List Base} (h : HasRun k w) : k ≤ maxRun w := by
  obtain ⟨u, b, v, rfl⟩ := h
  cases u with
  | cons y u => simpa [maxRun] using run_le_from u y b 1 k v
  | nil =>
    cases k with
    | zero => exact Nat.zero_le _
    | succ k =>
      have := run_le_from [] b b 1 k v
      have key : ∀ (k c : Nat), c + k ≤ maxRunFrom b c (List.replicate k b ++ v) := by
        intro k
        induction k with
        | zero => intro c; simpa using le_maxRunFrom v b c
        | succ k ih => intro c; simp only [List.replicate_succ, List.cons_append, maxRunFrom, ite_true]; have := ih (c + 1); omega
      have := key k 1
      simp only [List.nil_append, List.replicate_succ, List.cons_append, maxRun]; omega

/-- `w` contains the pattern of a G-quadruplex: four blocks of at least three G, separated by one to seven letters. -/
def HasGQuadruplex (w : List Base) : Prop :=
  ∃ (u l₁ l₂ l₃ v : List Base) (a b c d : Nat), 3 ≤ a ∧ 3 ≤ b ∧ 3 ≤ c ∧ 3 ≤ d ∧ (1 ≤ l₁.length ∧ l₁.length ≤ 7) ∧ (1 ≤ l₂.length ∧ l₂.length ≤ 7) ∧
    (1 ≤ l₃.length ∧ l₃.length ≤ 7) ∧
    w = u ++ (List.replicate a .G ++ (l₁ ++ (List.replicate b .G ++ (l₂ ++ (List.replicate c .G ++ (l₃ ++ (List.replicate d .G ++ v)))))))

/-- A word with fewer than 12 letters G contains no such pattern. -/
theorem noGQuadruplex_of_count {w : List Base} (h : w.count .G < 12) : ¬ HasGQuadruplex w := by
  rintro ⟨u, l₁, l₂, l₃, v, a, b, c, d, ha, hb, hc, hd, _, _, _, rfl⟩
  simp only [List.count_append, List.count_replicate_self] at h
  omega

/-! ## Impossibility -/

/-- `w` is not compatible with `T`, or one of the rivals is another structure of `w` with an energy that is not higher. -/
def blocked (T : SS) (rivals : List SS) (w : List Base) : Bool :=
  !decide (Compat w T) || rivals.any fun S => decide (S ≠ T) && decide (Compat w S) && decide (energy w S ≤ energy w T)

theorem not_unique_of_blocked {T : SS} {rivals : List SS} {w : List Base} (h : blocked T rivals w = true) (gap : Int) : ¬ UniqueMFE w T gap := by
  intro hu
  simp only [blocked, Bool.or_eq_true, Bool.not_eq_true', decide_eq_false_iff_not, List.any_eq_true, Bool.and_eq_true, decide_eq_true_eq] at h
  rcases h with h | ⟨S, _, ⟨hne, hS⟩, hE⟩
  · exact h hu.2.1
  · have h1 := hu.2.2 S hS hne
    have h2 := hu.1
    change energy w T + gap ≤ energy w S at h1
    omega

/-- All words that start with `u` and continue with a synonymous word of `p` are blocked. -/
def blockedAfter (T : SS) (rivals : List SS) (p : List Amino) (u : List Base) : Bool := (synList p).all fun r => blocked T rivals (u ++ r)

/-- **No synonymous design**, with the first three codons split off to keep the single checks small. -/
theorem no_synonymous_design {T : SS} {rivals : List SS} {x y z : Amino} {p : List Amino}
    (h : ∀ u ∈ codonsOf x, ∀ v ∈ codonsOf y, ∀ t ∈ codonsOf z, blockedAfter T rivals p (u ++ (v ++ t)) = true) {w : List Base}
    (hw : translate w = some (x :: y :: z :: p)) (gap : Int) : ¬ UniqueMFE w T gap := by
  have h1 := (mem_synList _ w).2 hw
  simp only [synList, List.mem_flatMap, List.mem_map] at h1
  obtain ⟨u, hu, r, ⟨v, hv, s, ⟨t, ht, q, hq, rfl⟩, rfl⟩, rfl⟩ := h1
  have h2 := List.all_eq_true.1 (h u hu v hv t ht) q hq
  rw [List.append_assoc, List.append_assoc] at h2
  exact not_unique_of_blocked h2 gap

/-- Number of synonymous words with a property, by the first two codons. -/
theorem countP_synList (q : List Base → Bool) (x y : Amino) (p : List Amino) : (synList (x :: y :: p)).countP q =
    ((codonsOf x).map fun u => ((codonsOf y).map fun v => (synList p).countP fun r => q (u ++ (v ++ r))).sum).sum := by
  simp only [synList, List.countP_flatMap, List.countP_map, Function.comp_def]

/-- If the number of words with a property is the same after all choices of the first two codons, the total is a product. -/
theorem countP_const {q : List Base → Bool} {x y : Amino} {p : List Amino} {c : Nat}
    (h : ∀ u ∈ codonsOf x, ∀ v ∈ codonsOf y, ((synList p).countP fun r => q (u ++ (v ++ r))) = c) :
    (synList (x :: y :: p)).countP q = (codonsOf x).length * ((codonsOf y).length * c) := by
  have key : ∀ (l : List (List Base)) (g : List Base → Nat) (d : Nat), (∀ u ∈ l, g u = d) → (l.map g).sum = l.length * d := by
    intro l g d
    induction l with
    | nil => intro _; simp
    | cons a l ih =>
      intro hg
      rw [List.map_cons, List.sum_cons, ih fun u hu => hg u (List.mem_cons_of_mem _ hu), hg a (List.mem_cons_self ..), List.length_cons, Nat.succ_mul, Nat.add_comm]
  rw [countP_synList]
  exact key _ _ _ fun u hu => key _ _ _ fun v hv => h u hu v hv

end Frontiers
