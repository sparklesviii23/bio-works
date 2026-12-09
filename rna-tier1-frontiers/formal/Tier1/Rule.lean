/-
The label rule for canonical targets with up to five helices in a loop, and for minimum span 0.

Unpaired sites carry `A`.  A *short* helix has exactly two pairs and is not a hairpin; it reads `p q` with `q` = `C` or `G`.  Every other
helix is *long*; it reads `p q r r … r` with `p` = `C` or `G`, and `r = p` if `q` is `A` or `U`, and `r = q` otherwise.
`chk` lists the local conditions for one loop, `selectLab` chooses labels for the inner helices of a loop from short lists (found with
`cpp/rule_search`), and `selectLab_ok` states that the choice satisfies all conditions.  `Rule` has no geometry; the conditions are used in `Good.lean`.
Author: Pomirleanu Vlad-Andrei
-/
import RNA.Alphabet
import Mathlib.Data.List.Basic
set_option autoImplicit false
namespace Tier1
namespace Canonical
open RNA

abbrev Lab := Nucleotide × Nucleotide

/-- `C` or `G`. -/
def strong : Nucleotide → Bool
  | .C | .G => true
  | _ => false

/-- What a loop sees of its closing helix: the two letters (complemented) and the letters that must not stand at the first and at the last site. -/
structure Cl where
  a : Nucleotide
  b : Nucleotide
  e5 : Option Nucleotide
  e3 : Option Nucleotide
  deriving DecidableEq

/-- The closing helices that occur; `t` means minimum span 0. -/
def allowed (t : Bool) (s : Cl) : Bool :=
  strong s.a && (if t && s.b == s.a.comp then
    (s.e5 == some .U && s.e3 == some .U) || (s.e5 == some .U && s.e3 == some s.a.comp) || (s.e5 == some s.a && s.e3 == some .U)
  else s.e5 == none && s.e3 == none)

/-- The entry with number `i`. -/
def bit (K : List Bool) (i : ℕ) : Bool := K.getD i false
/-- The label with number `i`. -/
def lab (L : List Lab) (i : ℕ) : Lab := L.getD i (.C, .C)

/-- The letter before helix `k`; `g` lists the places with unpaired sites. -/
def lft (cl : Option Cl) (g : List Bool) (L : List Lab) : ℕ → Nucleotide
  | 0 => if bit g 0 then .A else match cl with | some s => s.a.comp | none => .A
  | k + 1 => if bit g (k + 1) then .A else (lab L k).1.comp

/-- The letter behind helix `k`. -/
def rgt (cl : Option Cl) (g : List Bool) (L : List Lab) (k : ℕ) : Nucleotide :=
  if bit g (k + 1) then .A else if k + 1 < L.length then (lab L (k + 1)).1 else match cl with | some s => s.a | none => .A

/-- A short helix `p q` with complementary letters restricts the sites of its inner loop if the minimum span is 0. -/
def forb (t : Bool) (l : Lab) (x : Nucleotide) : Option Nucleotide := if t && l.2 == l.1.comp then some x.comp else none

/-- Conditions on one inner helix. -/
def one (t : Bool) (cl : Option Cl) (K g : List Bool) (L : List Lab) (j : ℕ) : Bool :=
  (if bit K j then strong (lab L j).1 && !(t && (lab L j).2 == (lab L j).1.comp)
    else strong (lab L j).2 && allowed t ⟨(lab L j).2.comp, (lab L j).1.comp, forb t (lab L j) (lft cl g L j), forb t (lab L j) (rgt cl g L j)⟩) &&
  (match cl with | none => true | some s => !(lab L j == (s.a, s.b)) && (strong (lab L j).1 || !((lab L j).2 == s.a))) &&
  !(rgt cl g L j == (lft cl g L j).comp)

/-- Conditions on two inner helices, `i < j`. -/
def two (t : Bool) (g : List Bool) (L : List Lab) (i j : ℕ) : Bool :=
  (!(t || !(j == i + 1) || bit g j) || !(lab L i == lab L j)) &&
  (!((lab L j).1 == .A) || (!((lab L i).1 == (lab L j).2) && !((lab L i).1 == .U && (lab L i).2 == (lab L j).2))) &&
  (!((lab L i).1 == .U) || !((lab L j).1 == (lab L i).2)) &&
  (!(bit g (i + 1) && (lab L j).1 == .U) || !((lab L j).2 == (lab L i).1)) &&
  (!(bit g j && (lab L i).1 == .A) || !((lab L i).2 == (lab L j).1))

/-- Conditions at the two ends of the loop. -/
def ends (cl : Option Cl) (g : List Bool) (L : List Lab) : Bool :=
  match cl with
  | none => true
  | some s => !(s.e5 == some (if bit g 0 then .A else (lab L 0).1)) &&
      !(s.e3 == some (if bit g L.length then .A else (lab L (L.length - 1)).1.comp))

/-- All conditions for one loop. -/
def chk (t : Bool) (cl : Option Cl) (K g : List Bool) (L : List Lab) : Bool :=
  L.length == K.length && ends cl g L && (List.range L.length).all fun j => one t cl K g L j && (List.range j).all fun i => two t g L i j

/-- Exchange of `C` and `G`. -/
def swp : Nucleotide → Nucleotide
  | .C => .G
  | .G => .C
  | x => x

/-- Labels for the exterior loop, minimum span at least 1. -/
def ext1 : ℕ → List (List Lab)
  | 1 => [[(.C, .C)]]
  | 2 => [[(.C, .G), (.C, .C)]]
  | 3 => [[(.G, .C), (.C, .G), (.C, .C)]]
  | 4 => [[(.G, .G), (.G, .C), (.C, .G), (.C, .C)]]
  | 5 =>
    [[(.C, .G), (.G, .G), (.G, .C), (.C, .C), (.C, .A)], [(.C, .G), (.G, .G), (.G, .C), (.C, .A), (.C, .C)],
     [(.C, .G), (.G, .G), (.G, .C), (.C, .C), (.C, .C)], [(.G, .G), (.G, .C), (.C, .A), (.C, .G), (.C, .C)],
     [(.G, .G), (.G, .C), (.C, .G), (.C, .G), (.C, .C)], [(.C, .A), (.G, .G), (.G, .C), (.C, .G), (.C, .C)],
     [(.G, .G), (.C, .A), (.C, .G), (.G, .C), (.C, .C)], [(.G, .G), (.C, .G), (.C, .G), (.G, .C), (.C, .C)],
     [(.G, .G), (.G, .G), (.G, .C), (.C, .G), (.C, .C)]]
  | _ => []

/-- Labels for the exterior loop, minimum span 0. -/
def ext0 : ℕ → List (List Lab)
  | 1 => [[(.C, .C)]]
  | 2 => [[(.G, .G), (.C, .C)]]
  | 3 => [[(.G, .G), (.C, .C), (.C, .A)], [(.G, .G), (.C, .C), (.C, .G)]]
  | 4 =>
    [[(.G, .G), (.G, .A), (.C, .C), (.C, .A)], [(.G, .G), (.G, .A), (.C, .C), (.C, .G)], [(.G, .G), (.G, .C), (.G, .A), (.C, .C)],
     [(.G, .G), (.G, .C), (.C, .G), (.C, .C)], [(.G, .G), (.A, .C), (.C, .C), (.C, .A)], [(.G, .G), (.A, .C), (.C, .C), (.C, .G)],
     [(.C, .C), (.C, .G), (.A, .G), (.C, .A)], [(.C, .C), (.G, .G), (.G, .C), (.C, .G)], [(.G, .G), (.C, .C), (.C, .U), (.C, .A)],
     [(.G, .G), (.C, .C), (.C, .A), (.C, .G)]]
  | _ => []

/-- Labels for a closed loop with `a = C`, minimum span at least 1. -/
def in1 : ℕ → List (List Lab)
  | 1 => [[(.G, .C)]]
  | 2 => [[(.G, .G), (.G, .C)]]
  | 3 => [[(.G, .G), (.G, .C), (.C, .C)], [(.G, .G), (.G, .C), (.C, .G)]]
  | 4 =>
    [[(.C, .G), (.G, .G), (.G, .C), (.C, .C)], [(.C, .C), (.G, .G), (.G, .C), (.C, .A)], [(.C, .G), (.G, .G), (.G, .C), (.C, .A)],
     [(.C, .A), (.G, .G), (.G, .C), (.C, .C)], [(.C, .A), (.G, .G), (.G, .C), (.C, .G)], [(.G, .G), (.G, .C), (.C, .A), (.C, .C)],
     [(.G, .G), (.G, .C), (.C, .A), (.C, .G)], [(.G, .G), (.G, .A), (.G, .C), (.C, .C)], [(.G, .G), (.G, .A), (.G, .C), (.C, .G)],
     [(.C, .C), (.G, .C), (.G, .C), (.U, .G)], [(.C, .G), (.G, .C), (.G, .C), (.U, .G)], [(.G, .G), (.G, .G), (.C, .C), (.G, .C)],
     [(.G, .G), (.G, .G), (.C, .G), (.G, .C)], [(.C, .C), (.G, .G), (.G, .C), (.G, .C)], [(.C, .G), (.G, .G), (.G, .C), (.G, .C)],
     [(.G, .G), (.G, .C), (.G, .C), (.C, .C)], [(.G, .G), (.G, .C), (.G, .C), (.C, .G)]]
  | _ => []

/-- Labels for a closed loop with `a = C`, minimum span 0. -/
def in0 : ℕ → List (List Lab)
  | 1 => [[(.G, .G)]]
  | 2 =>
    [[(.G, .G), (.C, .C)], [(.G, .G), (.G, .A)], [(.G, .G), (.U, .G)], [(.G, .A), (.G, .G)], [(.U, .G), (.C, .G)], [(.C, .C), (.A, .G)],
     [(.A, .G), (.G, .G)]]
  | 3 =>
    [[(.G, .G), (.G, .A), (.C, .C)], [(.C, .C), (.G, .G), (.G, .A)], [(.G, .A), (.G, .C), (.G, .G)], [(.C, .C), (.A, .G), (.U, .G)],
     [(.C, .A), (.G, .A), (.G, .G)], [(.A, .G), (.U, .G), (.C, .C)], [(.C, .G), (.C, .A), (.G, .G)], [(.C, .G), (.G, .C), (.G, .G)],
     [(.C, .C), (.G, .G), (.U, .G)], [(.G, .G), (.U, .G), (.C, .A)], [(.G, .G), (.G, .A), (.C, .A)], [(.A, .G), (.G, .G), (.U, .G)],
     [(.C, .C), (.G, .A), (.G, .G)], [(.G, .A), (.G, .G), (.U, .G)], [(.G, .C), (.G, .G), (.C, .A)], [(.G, .G), (.G, .C), (.C, .G)],
     [(.G, .A), (.G, .G), (.C, .A)], [(.G, .G), (.G, .C), (.C, .C)], [(.G, .G), (.G, .A), (.C, .G)], [(.C, .C), (.A, .G), (.G, .G)],
     [(.C, .G), (.G, .A), (.G, .G)]]
  | _ => []

/-- The label vectors that are tried. -/
def cands (t : Bool) (cl : Option Cl) (d : ℕ) : List (List Lab) :=
  match cl with
  | none => if t then ext0 d else ext1 d
  | some s => if s.a == .G then (if t then in0 d else in1 d).map (List.map fun l => (swp l.1, swp l.2)) else if t then in0 d else in1 d

/-- The labels of the inner helices. -/
def selectLab (t : Bool) (cl : Option Cl) (K g : List Bool) : List Lab := ((cands t cl K.length).find? (chk t cl K g)).getD []

/-- All helices are short, and unpaired sites separate them. -/
def spread (K g : List Bool) : Bool := (List.range K.length).all fun i => !bit K i && (i == 0 || bit g i)

/-- The loops for which labels exist. -/
def fits (t : Bool) (cl : Option Cl) (K g : List Bool) : Bool :=
  decide (1 ≤ K.length) && g.length == K.length + 1 &&
  (match cl with
   | none => bit g 0 && bit g K.length && decide (K.length ≤ if t then 4 else 5) && (t || !(K.length == 5 && spread K g))
   | some s => allowed t s && !(K.length == 1 && !bit g 0 && !bit g 1) && decide (K.length ≤ if t then 3 else 4) && (t || !(K.length == 4 && spread K g)))

/-- All lists of a given length. -/
def bools : ℕ → List (List Bool)
  | 0 => [[]]
  | n + 1 => (bools n).flatMap fun l => [false :: l, true :: l]

theorem mem_bools : ∀ l : List Bool, l ∈ bools l.length
  | [] => by simp [bools]
  | b :: l => by
    simp only [List.length_cons, bools, List.mem_flatMap]
    exact ⟨l, mem_bools l, by cases b <;> simp⟩

/-- All closing helices. -/
def cls (t : Bool) : List (Option Cl) :=
  none :: ([Nucleotide.C, .G].flatMap fun a => [Nucleotide.A, .C, .G, .U].map fun b =>
    some ⟨a, b, none, none⟩) ++ (if t then [Nucleotide.C, .G].flatMap fun a =>
      [some ⟨a, a.comp, some .U, some .U⟩, some ⟨a, a.comp, some .U, some a.comp⟩, some ⟨a, a.comp, some a, some .U⟩] else [])

theorem mem_cls {t : Bool} {s : Cl} (h : allowed t s = true) : some s ∈ cls t := by
  obtain ⟨a, b, e5, e3⟩ := s
  revert h
  cases t <;> cases a <;> cases b <;> rcases e5 with _ | e5 <;> rcases e3 with _ | e3 <;> (try cases e5) <;> (try cases e3) <;> decide

/-- The statement that is checked by computation. -/
def okLen (t : Bool) (d : ℕ) : Bool :=
  (cls t).all fun cl => (bools d).all fun K => (bools (d + 1)).all fun g => !fits t cl K g || chk t cl K g (selectLab t cl K g)

theorem ok1 (t : Bool) : okLen t 1 = true := by cases t <;> decide +kernel
theorem ok2 (t : Bool) : okLen t 2 = true := by cases t <;> decide +kernel
theorem ok3 (t : Bool) : okLen t 3 = true := by cases t <;> decide +kernel
theorem ok4 (t : Bool) : okLen t 4 = true := by cases t <;> decide +kernel
theorem ok5 (t : Bool) : okLen t 5 = true := by cases t <;> decide +kernel

/-- **The rule works for every loop that fits.** -/
theorem selectLab_ok {t : Bool} {cl : Option Cl} {K g : List Bool} (h : fits t cl K g = true) : chk t cl K g (selectLab t cl K g) = true := by
  have hf := h
  unfold fits at h
  simp only [Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq] at h
  obtain ⟨⟨h1, h2⟩, h3⟩ := h
  have h5 : K.length ≤ 5 := by
    cases cl with
    | none => simp only [Bool.and_eq_true, decide_eq_true_eq] at h3; have := h3.1.2; split at this <;> omega
    | some s => simp only [Bool.and_eq_true, decide_eq_true_eq] at h3; have := h3.1.2; split at this <;> omega
  have hc : cl ∈ cls t := by
    cases cl with
    | none => exact List.mem_cons_self ..
    | some s => simp only [Bool.and_eq_true] at h3; exact mem_cls h3.1.1.1
  have key : okLen t K.length = true := by
    have : K.length = 1 ∨ K.length = 2 ∨ K.length = 3 ∨ K.length = 4 ∨ K.length = 5 := by omega
    rcases this with e | e | e | e | e <;> rw [e]
    exacts [ok1 t, ok2 t, ok3 t, ok4 t, ok5 t]
  have := List.all_eq_true.1 (List.all_eq_true.1 (List.all_eq_true.1 key cl hc) K (mem_bools K)) g (by rw [← h2]; exact mem_bools g)
  rw [hf] at this
  simpa using this

end Canonical
end Tier1
