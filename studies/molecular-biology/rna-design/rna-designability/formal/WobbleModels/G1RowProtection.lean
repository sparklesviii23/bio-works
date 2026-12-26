import WobbleModels.G1SideProtection
namespace SixPair.Planted
open RNA Plane Plane.Grove Contour BackbonePath NativeFaces Lateral
variable {n : Nat} {T : SecondaryStructure n}

def SideSafe (os : List Occupant) := ∀ up s, Occupant.side up s ∈ os →
  ∃ d : Contour.DTree, Lateral.DTree.protectedFaces d ∧ Realizes up .axial d s

private theorem paint_facts {t : Boundary T} {os : List Occupant} {M : Marks T} {p : Face T}
    (h : Painted t os) (i : Info M p t) (rule : DotRule M) :
    (Occupant.dot ∈ os → HasDot M p) ∧ (os.any Occupant.isSide = true → 0 < arity t) ∧ SideSafe os := by
  induction h with
  | nil => simp [SideSafe]
  | dot site tail ih =>
    obtain ⟨_,side,safe⟩ := ih i.2
    exact ⟨fun _ => ⟨site,i.1⟩,side,fun b s m => safe b s (by simpa using m)⟩
  | side a v small rr tail ih =>
    obtain ⟨dot,_,safe⟩ := ih i.2.2.2.2
    refine ⟨fun m => dot (by simpa using m),fun _ => Nat.zero_lt_succ _,?_⟩
    intro b s m
    rcases List.mem_cons.mp m with eq | m
    · cases eq
      exact ⟨_,v.protected_of_info rule i.2.2.2.1 i.2.2.1,rr⟩
    · exact safe b s m

def RowDot (r : VisitPair) := Occupant.dot ∈ r.1 ∨ Occupant.dot ∈ r.2
def RowBranch (r : VisitPair) := r.1.any Occupant.isSide || r.2.any Occupant.isSide

structure AtFace (M : Marks T) (p : Face T) (r : VisitPair) : Prop where
  dot : RowDot r → HasDot M p
  branch : RowBranch r = true → 3 ≤ degree M p
  front : SideSafe r.1
  back : SideSafe r.2

inductive Chain (M : Marks T) : Face T → List VisitPair → Prop where
  | last {p r} : AtFace M p r → Chain M p [r]
  | cons {p q r rows} : AtFace M p r → neighbors M p q → neighbors M q p →
      Chain M q rows → Chain M p (r :: rows)

private theorem plain (M : Marks T) (p : Face T) (x y : List Nat)
    (hx : ∀ i ∈ x, Mark.dot p i ∈ M) (hy : ∀ i ∈ y, Mark.dot p i ∈ M) :
    AtFace M p (List.replicate x.length .dot,List.replicate y.length .dot) := by
  have find (ds : List Nat) (h : ∀ i ∈ ds, Mark.dot p i ∈ M)
      (m : Occupant.dot ∈ List.replicate ds.length .dot) : HasDot M p := by
    cases ds with
    | nil => simp at m
    | cons i ds => exact ⟨i,h i List.mem_cons_self⟩
  refine ⟨fun h => h.elim (find x hx) (find y hy),?_,?_,?_⟩
  · simp [RowBranch,List.any_eq_true,Occupant.isSide]
  all_goals intro b s h; simp at h

@[simp] theorem arity_cat (a b : Grove V S) : arity (a.cat b) = arity a + arity b := by
  induction a with
  | nil => simp [cat,arity,kids]
  | dot i t ih => exact ih
  | edge q l r b t ib it =>
    change arity (t.cat _) + 1 = arity t + 1 + _
    omega

theorem SignedTrack.chain {t : Boundary T} {p : Face T} {M : Marks T} {rows : List VisitPair}
    (s : SignedTrack t rows) (info : Info M p t) (incoming : arity t + 1 ≤ degree M p)
    (rule : DotRule M) : Chain M p rows := by
  induction s generalizing p with
  | tip ds =>
    exact .last (plain M p ds [] ((info_dotRow ..).mp info).1 (by simp))
  | @step pre post a f b tail pf pb unique rest ih =>
    obtain ⟨ip,edge⟩ := (info_cat ..).mp info
    obtain ⟨forward,backward,bound,ib,ir⟩ := edge
    obtain ⟨df,sf,cf⟩ := paint_facts pf ip rule
    obtain ⟨db,sb,cb⟩ := paint_facts pb ir rule
    simp only [arity_cat,arity_wrap] at incoming
    apply Chain.cons _ forward backward (ih ib bound)
    refine ⟨fun h => h.elim df db,?_,cf,cb⟩
    intro h
    rcases Bool.or_eq_true_iff.mp h with h | h
    · have := sf h; omega
    · have := sb h; omega

theorem SignedRoot.chain {t : Boundary T} {p : Face T} {M : Marks T} {rows : List VisitPair}
    (s : SignedRoot t rows) (info : Info M p t) (rule : DotRule M) : Chain M p rows := by
  obtain ⟨x,y,a,tail,rfl,h,rfl⟩ := s
  obtain ⟨hx,forward,backward,bound,ib,ir⟩ := (info_dotRow ..).mp info
  obtain ⟨hy,_⟩ := (info_dotRow ..).mp ir
  exact .cons (plain M p x y hx hy) forward backward (h.chain ib bound rule)

theorem Chain.headFace {M : Marks T} {p : Face T} {rows : List VisitPair}
    (s : Chain M p rows) {r : VisitPair} (h : rows[0]? = some r) : AtFace M p r := by
  cases s <;> simp at h <;> subst r <;> assumption

theorem Chain.separated {M : Marks T} {p : Face T} {rows : List VisitPair}
    (s : Chain M p rows) (rule : DotRule M) {i j : Nat} {r b : VisitPair}
    (ri : rows[i]? = some r) (bj : rows[j]? = some b) (dot : RowDot r) (br : RowBranch b = true) :
    i+1 < j ∨ j+1 < i := by
  induction s generalizing i j with
  | last hr =>
    cases i <;> cases j <;> simp_all
    exact ((rule _ _ (hr.dot dot) (hr.branch br)).1 rfl).elim
  | cons here fwd rev tail ih =>
    cases i with
    | zero =>
      simp at ri; subst r
      cases j with
      | zero =>
        simp at bj; subst b
        exact ((rule _ _ (here.dot dot) (here.branch br)).1 rfl).elim
      | succ j =>
        cases j with
        | zero =>
          have there := tail.headFace (by simpa using bj)
          exact ((rule _ _ (here.dot dot) (there.branch br)).2 fwd).elim
        | succ => omega
    | succ i =>
      cases j with
      | zero =>
        simp at bj; subst b
        cases i with
        | zero =>
          have there := tail.headFace (by simpa using ri)
          exact ((rule _ _ (there.dot dot) (here.branch br)).2 rev).elim
        | succ => omega
      | succ j =>
        have sep := ih (i := i) (j := j) (by simpa using ri) (by simpa using bj)
        omega

theorem Chain.protected_rows {M : Marks T} {p : Face T} {rows : List VisitPair}
    (s : Chain M p rows) (rule : DotRule M) : Protected (rowGaps rows) := by
  intro second v hv dot u hu branch
  have len : 0 < rows.length := by cases s <;> simp
  change v ≤ rows.length - 1 at hv
  change u ≤ rows.length - 1 at hu
  have rv := List.getElem?_eq_getElem (l := rows) (i := v) (by omega)
  have bu := List.getElem?_eq_getElem (l := rows) (i := u) (by omega)
  apply Or.symm
  apply s.separated rule rv bu
  · cases second <;> simp [rowGaps,rv] at dot
    · exact Or.inl dot
    · exact Or.inr dot
  · simpa [FaceGaps.branch,rowGaps,bu,RowBranch] using branch

#print axioms SignedRoot.chain
#print axioms Chain.protected_rows
end SixPair.Planted
