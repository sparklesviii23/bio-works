import Std
namespace SixPair.BackbonePath

/-- After removing a distinguished leaf, every vertex has its parent port
and zero through three ordered children. Unary nodes include all subdivisions. -/
inductive Tree where
  | tip
  | one (a : Tree)
  | two (a b : Tree)
  | three (a b c : Tree)
  deriving Repr

open Tree

def wt : Tree → Nat
  | tip => 0
  | one a => wt a
  | two a b => 1 + wt a + wt b
  | three a b c => 1 + wt a + wt b + wt c

/-- Select a descending path from the incoming port to a leaf. Every child
skipped by the path is a whole complementary component of weight ≤ 2. -/
inductive Ray : Tree → Prop where
  | tip : Ray .tip
  | one : Ray a → Ray (.one a)
  | twoL : Ray a → wt b ≤ 2 → Ray (.two a b)
  | twoR : wt a ≤ 2 → Ray b → Ray (.two a b)
  | threeL : Ray a → wt b ≤ 2 → wt c ≤ 2 → Ray (.three a b c)
  | threeM : wt a ≤ 2 → Ray b → wt c ≤ 2 → Ray (.three a b c)
  | threeR : wt a ≤ 2 → wt b ≤ 2 → Ray c → Ray (.three a b c)

/-- A leaf-to-leaf path wholly within a planted tree. The first index counts
all branching faces on the exterior side of the parent edge. Descending adds
the skipped siblings and the current branch to that single exterior component.
At the turn the exterior is cut off, and two rays go to distinct leaves. -/
inductive Inside : Nat → Tree → Prop where
  | one : Inside k a → Inside k (.one a)
  | twoL : Inside (k+1+wt b) a → Inside k (.two a b)
  | twoR : Inside (k+1+wt a) b → Inside k (.two a b)
  | threeL : Inside (k+1+wt b+wt c) a → Inside k (.three a b c)
  | threeM : Inside (k+1+wt a+wt c) b → Inside k (.three a b c)
  | threeR : Inside (k+1+wt a+wt b) c → Inside k (.three a b c)
  | turn₂ : k ≤ 2 → Ray a → Ray b → Inside k (.two a b)
  | turnLM : k ≤ 2 → Ray a → Ray b → wt c ≤ 2 → Inside k (.three a b c)
  | turnLR : k ≤ 2 → Ray a → wt b ≤ 2 → Ray c → Inside k (.three a b c)
  | turnMR : k ≤ 2 → wt a ≤ 2 → Ray b → Ray c → Inside k (.three a b c)

theorem ray_six (t : Tree) (h : wt t ≤ 6) : Ray t := by
  induction t with
  | tip => exact .tip
  | one a ih => exact .one (ih h)
  | two a b ia ib =>
    change 1 + wt a + wt b ≤ 6 at h
    by_cases small : wt b ≤ 2
    · exact .twoL (ia (by omega)) small
    · exact .twoR (by omega) (ib (by omega))
  | three a b c ia ib ic =>
    change 1 + wt a + wt b + wt c ≤ 6 at h
    by_cases sc : wt c ≤ 2
    · by_cases sb : wt b ≤ 2
      · exact .threeL (ia (by omega)) sb sc
      · exact .threeM (by omega) (ib (by omega)) sc
    · exact .threeR (by omega) (by omega) (ic (by omega))

theorem select_path (t : Tree) (k : Nat) (small : k ≤ 2)
    (budget : k + wt t ≤ 9) : Ray t ∨ Inside k t := by
  induction t generalizing k with
  | tip => exact .inl .tip
  | one a ih =>
    obtain h | h := ih k small budget
    · exact .inl (.one h)
    · exact .inr (.one h)
  | two a b ia ib =>
    change k + (1 + wt a + wt b) ≤ 9 at budget
    by_cases sa : wt a ≤ 6
    · by_cases sb : wt b ≤ 6
      · exact .inr (.turn₂ small (ray_six a sa) (ray_six b sb))
      · obtain h | h := ib (k+1+wt a) (by omega) (by omega)
        · exact .inl (.twoR (by omega) h)
        · exact .inr (.twoR h)
    · obtain h | h := ia (k+1+wt b) (by omega) (by omega)
      · exact .inl (.twoL h (by omega))
      · exact .inr (.twoL h)
  | three a b c ia ib ic =>
    change k + (1 + wt a + wt b + wt c) ≤ 9 at budget
    by_cases sa : wt a ≤ 6
    · by_cases sb : wt b ≤ 6
      · by_cases sc : wt c ≤ 6
        · by_cases tinyC : wt c ≤ 2
          · exact .inr (.turnLM small (ray_six a sa) (ray_six b sb) tinyC)
          · by_cases tinyB : wt b ≤ 2
            · exact .inr (.turnLR small (ray_six a sa) tinyB (ray_six c sc))
            · exact .inr (.turnMR small (by omega) (ray_six b sb) (ray_six c sc))
        · obtain h | h := ic (k+1+wt a+wt b) (by omega) (by omega)
          · exact .inl (.threeR (by omega) (by omega) h)
          · exact .inr (.threeR h)
      · obtain h | h := ib (k+1+wt a+wt c) (by omega) (by omega)
        · exact .inl (.threeM (by omega) h (by omega))
        · exact .inr (.threeM h)
    · obtain h | h := ia (k+1+wt b+wt c) (by omega) (by omega)
      · exact .inl (.threeL h (by omega) (by omega))
      · exact .inr (.threeL h)

/-- The omitted initial leaf contributes zero to the branching count.
In the ray case that leaf is the first endpoint. -/
theorem backbone_nine (t : Tree) (budget : wt t ≤ 9) :
    Ray t ∨ Inside 0 t := select_path t 0 (by decide) (by omega)


/-- Outgoing labels relative to the sign of a component. The axial direction
may be U or A. Horizontal directions retain their actual C/G labels. -/
inductive Dir where | axial | c | g
  deriving DecidableEq
inductive Base where | A | U | C | G
  deriving DecidableEq

def forward (up : Bool) : Dir → Base
  | .axial => if up then .U else .A
  | .c => .C
  | .g => .G

def wc : Base → Base
  | .A => .U
  | .U => .A
  | .G => .C
  | .C => .G

def branch : Tree → Bool
  | .two .. | .three .. => true
  | _ => false

theorem branch_le_weight (t : Tree) (h : branch t = true) : 1 ≤ wt t := by
  cases t <;> simp_all [branch, wt] <;> omega

/-- A proof carries the actual labels at every port. Only branch vertices
can start a horizontal edge. Every branch requires an axial incoming edge.
At a unary vertex there is exactly one axial child even after a GC guard. -/
inductive Colored (up : Bool) : Dir → Tree → Prop where
  | tip : Colored up p .tip
  | one : wc (forward up p) ≠ forward up .axial →
      Colored up .axial a → Colored up p (.one a)
  | two : [wc (forward up .axial), forward up p, forward up q].Nodup →
      (p = .axial ∨ wt a = 0) → (q = .axial ∨ wt b = 0) →
      Colored up p a → Colored up q b → Colored up .axial (.two a b)
  | three : [wc (forward up .axial), forward up p, forward up q, forward up r].Nodup →
      (p = .axial ∨ wt a = 0) → (q = .axial ∨ wt b = 0) → (r = .axial ∨ wt c = 0) →
      Colored up p a → Colored up q b → Colored up r c → Colored up .axial (.three a b c)

theorem color_small (up : Bool) (t : Tree) (small : wt t ≤ 2)
    (p : Dir) (safe : branch t = true → p = .axial) : Colored up p t := by
  induction t generalizing p with
  | tip => exact .tip
  | one a ih =>
    exact .one (by cases up <;> cases p <;> decide) (ih small .axial (fun _ => rfl))
  | two a b ia ib =>
    obtain rfl := safe rfl
    change 1 + wt a + wt b ≤ 2 at small
    by_cases bb : 0 < wt b
    · exact .two (p := .c) (q := .axial) (by cases up <;> decide)
        (Or.inr (by omega)) (Or.inl rfl)
        (ia (by omega) _ (fun ba => by have := branch_le_weight _ ba; omega))
        (ib (by omega) _ (fun _ => rfl))
    · exact .two (p := .axial) (q := .c) (by cases up <;> decide)
        (Or.inl rfl) (Or.inr (by omega))
        (ia (by omega) _ (fun _ => rfl))
        (ib (by omega) _ (fun br => by have := branch_le_weight _ br; omega))
  | three a b c ia ib ic =>
    obtain rfl := safe rfl
    change 1 + wt a + wt b + wt c ≤ 2 at small
    by_cases bc : 0 < wt c
    · exact .three (p := .c) (q := .g) (r := .axial) (by cases up <;> decide)
        (Or.inr (by omega)) (Or.inr (by omega)) (Or.inl rfl)
        (ia (by omega) _ (fun ba => by have := branch_le_weight _ ba; omega))
        (ib (by omega) _ (fun bb => by have := branch_le_weight _ bb; omega))
        (ic (by omega) _ (fun _ => rfl))
    · by_cases bb : 0 < wt b
      · exact .three (p := .c) (q := .axial) (r := .g) (by cases up <;> decide)
          (Or.inr (by omega)) (Or.inl rfl) (Or.inr (by omega))
          (ia (by omega) _ (fun ba => by have := branch_le_weight _ ba; omega))
          (ib (by omega) _ (fun _ => rfl))
          (ic (by omega) _ (fun br => by have := branch_le_weight _ br; omega))
      · exact .three (p := .axial) (q := .c) (r := .g) (by cases up <;> decide)
          (Or.inl rfl) (Or.inr (by omega)) (Or.inr (by omega))
          (ia (by omega) _ (fun _ => rfl))
          (ib (by omega) _ (fun br => by have := branch_le_weight _ br; omega))
          (ic (by omega) _ (fun br => by have := branch_le_weight _ br; omega))

/-- Any interior path leaves the entire outside on one side at the turn. -/
theorem outside_small {k t} (h : Inside k t) : k ≤ 2 := by
  induction h <;> omega

private def twig := two tip tip
private def fork := two twig twig

/-- A sharpness control for this particular path condition. The three
disjoint arms each have weight three, in addition to the central branch. -/
theorem ten_control : wt (three fork fork fork) = 10 ∧
    ¬ (Ray (three fork fork fork) ∨ Inside 0 (three fork fork fork)) := by
  have large : 2 < wt fork := by decide
  refine ⟨by decide, ?_⟩
  rintro (r | h)
  · cases r <;> omega
  · cases h <;> first | omega | (rename_i sub; have := outside_small sub; omega)

#print axioms ten_control
#print axioms backbone_nine
#print axioms color_small
end SixPair.BackbonePath
