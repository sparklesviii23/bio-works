import WobbleModels.G1SignedIsolation
import WobbleModels.G1DecoratedSides
import WobbleModels.G1Lateral
namespace SixPair.Lateral
open RNA Contour BackbonePath
variable {up : Bool}


def zlev (up : Bool) (start : Int) (d : Nat) : Int :=
  if up then start + d else start - d

def deeper (up : Bool) (a b : Int) : Prop := if up then a < b else b < a

theorem zlev_inj (up : Bool) (h : Int) {i j : Nat} :
    zlev up h i = zlev up h j ↔ i = j := by cases up <;> simp [zlev]

theorem zlev_lt (up : Bool) (h : Int) {i j : Nat} :
    deeper up (zlev up h i) (zlev up h j) ↔ i < j := by cases up <;> simp [deeper,zlev]

theorem zlev_next (up : Bool) (h : Int) (d : Nat) :
    zlev up h d + stride up .axial = zlev up h (d+1) := by
  cases up <;> simp [zlev,stride,step,enter] <;> omega

inductive Role where | quiet | dot | hair (gFirst : Bool)
  deriving DecidableEq, Repr

/-- A horizontal hair is treated as one interval in physical contour order.
Its body stores every nucleotide, including its dotted axial chain. -/
inductive Cell where
  | au (d : Nat) (isU : Bool)
  | dot (d : Nat)
  | hair (d : Nat) (gFirst : Bool) (body : List Site)

def Cell.d : Cell → Nat | .au k _ | .dot k | .hair k .. => k
def Cell.role : Cell → Role | .au .. => .quiet | .dot _ => .dot | .hair _ b _ => .hair b

def different : Role → Role → Prop
  | .quiet,_ | _,.quiet | .dot,.dot => True
  | .hair a,.hair b => a ≠ b
  | _,_ => False

def Apart (a b : Cell) := a.d ≠ b.d ∨ different a.role b.role

def Cell.word (up : Bool) (h : Int) (x : Nat) : Cell → List Site
  | .au d isU => [atom x (zlev up h d) (if isU then .U else .A)]
  | .dot d => [atom x (zlev up h d) .C]
  | .hair d g body =>
    let b : Nucleotide := if g then .G else .C
    [atom x (zlev up h d) b] ++ body ++ [atom x (zlev up h d) b.comp]

def Cell.safe (up : Bool) (h : Int) : Cell → Prop
  | .hair d _ body => ∀ s ∈ body, s.base ≠ .G ∧ (s.base = .C → deeper up (zlev up h d) s.level)
  | _ => True

def emit (up : Bool) (h : Int) (x : Nat) (cs : List Cell) := cs.flatMap (Cell.word up h x)

structure Packed (up : Bool) (h : Int) (x d : Nat) (xs : List Site) (cs : List Cell) : Prop where
  word : emit up h x cs = xs
  order : cs.Pairwise Apart
  safe : ∀ c ∈ cs, c.safe up h
  lower : ∀ c ∈ cs, d ≤ c.d

theorem Packed.append {a b : List Site} {ls rs : List Cell}
    (l : Packed up h x d a ls) (r : Packed up h x d b rs)
    (compatible : ∀ i ∈ ls, ∀ j ∈ rs, Apart i j) :
    Packed up h x d (a++b) (ls++rs) where
  word := by simpa [emit,List.flatMap_append] using congrArg₂ List.append l.word r.word
  order := List.pairwise_append.mpr ⟨l.order,r.order,compatible⟩
  safe := by intro c hc; rcases List.mem_append.mp hc with hl | hr; exact l.safe _ hl; exact r.safe _ hr
  lower := by intro c hc; rcases List.mem_append.mp hc with hl | hr; exact l.lower _ hl; exact r.lower _ hr

theorem Packed.lowerTo {xs : List Site} {cs : List Cell} (l : Packed up h x d xs cs)
    (le : k ≤ d) : Packed up h x k xs cs := { l with lower := fun i hi => le.trans (l.lower i hi) }

theorem single (c : Cell) (hc : c.safe up h) (le : d ≤ c.d) :
    Packed up h x d (c.word up h x) [c] := by
  exact ⟨by simp [emit],by simp,by simpa using hc,by simpa using le⟩

theorem dot_word (n : Nat) (up : Bool) (x : Nat) (h : Int) :
    (dots n).render up x h = List.replicate n (atom x h .C) := by
  induction n with
  | zero => rfl
  | succ n ih => simp [dots,Side.render,ih,List.replicate_succ]

theorem dot_pack (n : Nat) (up : Bool) (h : Int) (x d : Nat) :
    Packed up h x d ((dots n).render up x (zlev up h d)) (List.replicate n (.dot d)) := by
  induction n with
  | zero => exact ⟨rfl,.nil,by simp,by simp⟩
  | succ n ih =>
    rw [List.replicate_succ]
    exact (single (.dot d) trivial (Nat.le_refl _)).append ih (by
      intro i hi j hj
      obtain rfl := List.mem_singleton.mp hi
      have eq := (List.mem_replicate.mp hj).2
      subst j
      exact Or.inr trivial)

/-- The G1 hypotheses actually needed inside the side: each branch face
and its horizontal child faces have zero dots. Requiring all child faces
clear is inherited from G1. -/
def DTree.clear : DTree → Prop
  | .tip n => n = 0
  | .one l _ r => l = 0 ∧ r = 0
  | .two l _ m _ r => l = 0 ∧ m = 0 ∧ r = 0
  | .three l _ m _ n _ r => l = 0 ∧ m = 0 ∧ n = 0 ∧ r = 0

def DTree.protectedFaces : DTree → Prop
  | .tip _ => True
  | .one _ a _ => DTree.protectedFaces a
  | .two l a m b r => (l = 0 ∧ m = 0 ∧ r = 0) ∧ DTree.clear a ∧ DTree.clear b ∧
                        DTree.protectedFaces a ∧ DTree.protectedFaces b
  | .three l a m b n c r => (l = 0 ∧ m = 0 ∧ n = 0 ∧ r = 0) ∧
    DTree.clear a ∧ DTree.clear b ∧ DTree.clear c ∧
    DTree.protectedFaces a ∧ DTree.protectedFaces b ∧ DTree.protectedFaces c

private theorem dot_noG {s : Site} (m : s ∈ (dots n).render up x h) : s.base ≠ .G := by
  rw [dot_word] at m
  have := (List.mem_replicate.mp m).2
  subst s; simp [atom]

theorem branchfree_noG {t : Contour.DTree} {s : Side} (r : Realizes up p t s)
    (w : wt t.erase = 0) : ∀ a ∈ s.render up x h, a.base ≠ .G := by
  induction r generalizing h with
  | tip => exact fun _ ha => dot_noG ha
  | one _ _ ih =>
    intro a ha
    change a ∈ _ ++ (_ ++ _) at ha
    rcases List.mem_append.mp ha with m | m
    · exact dot_noG m
    rcases List.mem_append.mp m with m | m
    · simp only [Side.render,List.singleton_append,List.mem_append,List.mem_cons,
        List.not_mem_nil,or_false] at m
      rcases m with (rfl | m) | rfl
      · cases up <;> simp [atom,enter,Nucleotide.comp]
      · exact ih w _ m
      · cases up <;> simp [atom,enter,Nucleotide.comp]
    · exact dot_noG m
  | two => simp [DTree.erase,wt] at w
  | three => simp [DTree.erase,wt] at w

theorem branchfree_body {t : Contour.DTree} {s : Side} (r : Realizes up p t s)
    (w : wt t.erase = 0) (clear : DTree.clear t) :
    ∀ a ∈ s.render up x h, a.base ≠ .G ∧ (a.base = .C → deeper up h a.level) := by
  intro a m
  refine ⟨branchfree_noG r w a m,?_⟩
  cases r with
  | tip =>
    change _ = 0 at clear
    subst_vars; simp [dots,Side.render] at m
  | one _ _ =>
    obtain ⟨rfl,rfl⟩ := clear
    simp only [Side.render,dots,List.nil_append,List.append_nil] at m
    intro hc
    exact (attachment_strict _ _ _ _ _ m (Or.inr hc)).2
  | two => simp [DTree.erase,wt] at w
  | three => simp [DTree.erase,wt] at w

end SixPair.Lateral
