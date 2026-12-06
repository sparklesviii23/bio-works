import HairpinMinimum.DepthReduction
namespace RNA.Hairpin.Locality.Forest

def append : Forest → Forest → Forest
  | .nil, g => g
  | .dot r, g => .dot (append r g)
  | .blocked r, g => .blocked (append r g)
  | .pair i r, g => .pair i (append r g)

def blocks : Nat → Forest
  | 0 => .nil
  | k+1 => .blocked (blocks k)

/-- A hole covers consecutive siblings at an arbitrary nesting depth. -/
inductive Context
  | siblings (left right : Forest)
  | enclosed (left right : Forest) (inside : Context)

def Context.fill : Context → Forest → Forest
  | .siblings l r, g => l.append (g.append r)
  | .enclosed l r c, g => l.append (.pair (c.fill g) r)

def valid (θ : Nat) (f : Forest) := ∀ p ∈ f.endpoints 0, p.1 + θ < p.2

inductive Edit : Forest → Forest → Prop
  | dropDot (c : Context) : Edit (c.fill (.dot .nil)) (c.fill .nil)
  | dropBlocked (c : Context) : Edit (c.fill (.blocked .nil)) (c.fill .nil)
  | dropBlock (c : Context) (b : Forest) : 0 < b.pairs → Edit (c.fill b) (c.fill .nil)
  | restrict (c : Context) (b : Forest) :
      b.symbols.length < (c.fill b).symbols.length → Edit (c.fill b) b
  | replace (c : Context) (b : Forest) (k : Nat) :
      0 < b.pairs → 0 < k → k ≤ b.symbols.length → Edit (c.fill b) (c.fill (blocks k))
  | markDot (c : Context) : Edit (c.fill (.dot .nil)) (c.fill (.blocked .nil))

def Step (θ : Nat) (f g : Forest) := Edit f g ∧ valid θ g ∧ 0 < g.pairs
def Bad (θ : Nat) (f : Forest) := valid θ f ∧ 0 < f.pairs ∧ ¬ f.Designable θ
def Core (θ : Nat) (f : Forest) := Bad θ f ∧ ∀ g, Step θ f g → g.Designable θ

/-- Single natural-valued measure for all five reductions. -/
def rank : Forest → Nat
  | .nil => 0
  | .dot r => 2+r.rank
  | .blocked r => 1+r.rank
  | .pair i r => 3+i.rank+r.rank

private theorem rank_ge (f : Forest) : f.symbols.length + f.pairs ≤ f.rank := by
  induction f <;> simp_all [symbols,pairs,rank] <;> omega

private theorem append_rank (f g : Forest) : (f.append g).rank = f.rank+g.rank := by
  induction f <;> simp_all [append,rank] <;> omega
private theorem append_len (f g : Forest) : (f.append g).symbols.length = f.symbols.length+g.symbols.length := by
  induction f <;> simp_all [append,symbols] <;> omega
private theorem fill_rank (c : Context) (f : Forest) : (c.fill f).rank = (c.fill .nil).rank + f.rank := by
  induction c <;> simp_all [Context.fill,rank,append_rank] <;> omega
private theorem fill_len (c : Context) (f : Forest) :
    (c.fill f).symbols.length = (c.fill .nil).symbols.length + f.symbols.length := by
  induction c <;> simp_all [Context.fill,symbols,append_len] <;> omega
private theorem blocks_rank (k : Nat) : (blocks k).rank = k := by
  induction k <;> simp_all [blocks,rank]
  omega

theorem edit_decreases {f g} (e : Edit f g) : g.rank < f.rank := by
  cases e with
  | dropDot c => rw [fill_rank c (.dot .nil)]; simp [rank]
  | dropBlocked c => rw [fill_rank c (.blocked .nil)]; simp [rank]
  | dropBlock c b hb =>
    rw [fill_rank c b]
    have := rank_ge b
    omega
  | restrict c b h =>
    rw [fill_len] at h
    rw [fill_rank]
    have := rank_ge (c.fill .nil)
    omega
  | replace c b k hp _ hk =>
    rw [fill_rank c b,fill_rank c (blocks k),blocks_rank]
    have := rank_ge b
    omega
  | markDot c =>
    rw [fill_rank c (.dot .nil),fill_rank c (.blocked .nil)]
    simp [rank]

inductive Reaches (θ : Nat) : Forest → Forest → Prop
  | refl (f) : Reaches θ f f
  | cons {f g h} : Step θ f g → Reaches θ g h → Reaches θ f h

theorem descends {θ} (f : Forest) (h : Bad θ f) : ∃ g, Reaches θ f g ∧ Core θ g := by
  classical
  by_cases stop : ∀ g, Step θ f g → g.Designable θ
  · exact ⟨f,.refl f,h,stop⟩
  · push Not at stop
    obtain ⟨g,step,und⟩ := stop
    obtain ⟨z,path,core⟩ := descends g ⟨step.2.1,step.2.2,und⟩
    exact ⟨z,.cons step path,core⟩
termination_by f.rank
decreasing_by exact edit_decreases step.1

/-- An exact list under the marked reduction order. -/
def Basis (θ : Nat) (F : Finset Forest) :=
  ∀ f, valid θ f → (Bad θ f ↔ ∃ z ∈ F, Reaches θ f z)

theorem finite_cores_of_basis {θ F} (b : Basis θ F) : {f | Core θ f}.Finite := by
  apply F.finite_toSet.subset
  rintro f ⟨hf,terminal⟩
  obtain ⟨z,hz,path⟩ := (b f hf.1).mp hf
  cases path with
  | refl => exact hz
  | cons step tail =>
    have child := (b _ step.2.1).mpr ⟨_,hz,tail⟩
    exact (child.2.2 (terminal _ step)).elim

theorem basis_iff_finite_cores (θ : Nat)
    (lift : ∀ {f g}, Step θ f g → valid θ f → Bad θ g → Bad θ f) :
    (∃ F, Basis θ F) ↔ {f | Core θ f}.Finite := by
  classical
  constructor
  · rintro ⟨_,b⟩
    exact finite_cores_of_basis b
  · intro hc
    refine ⟨hc.toFinset,fun f validF => ⟨?_,?_⟩⟩
    · intro bad
      obtain ⟨z,path,core⟩ := descends f bad
      exact ⟨z,hc.mem_toFinset.mpr core,path⟩
    · rintro ⟨z,hz,path⟩
      have hb : Bad θ z := (show Core θ z from hc.mem_toFinset.mp hz).1
      clear hz
      induction path with
      | refl => exact hb
      | cons step _ ih => exact lift step validF (ih step.2.1 hb)

def gapBound (θ p : Nat) := 2*θ+2+(4*p-3)+(4*p-2)*θ

/-- Specialization of the finite-depth reduction to exactly R1--R5 with R4'.
The two hypotheses are the RNA-specific obligations of Theorem R(a). -/
theorem finite_cores_iff_depth {θ}
    (degree : ∀ f, Core θ f → branches 9 f)
    (gap : ∀ f, Core θ f → gapsAtMost (gapBound θ f.pairs) 0 f.symbols) :
    {f | Core θ f}.Finite ↔ ∃ d, ∀ f, Core θ f → depth f ≤ d :=
  finite_iff_depth_of_gaps _ 9 _ degree gap

#print axioms basis_iff_finite_cores
#print axioms descends
#print axioms finite_cores_iff_depth
end RNA.Hairpin.Locality.Forest
