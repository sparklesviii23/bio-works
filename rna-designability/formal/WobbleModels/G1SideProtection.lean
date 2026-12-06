import WobbleModels.G1SignedTrack
import WobbleModels.G1SideCells
namespace SixPair.Planted
open RNA Plane Plane.Grove Contour BackbonePath NativeFaces Lateral
variable {n : Nat} {T : SecondaryStructure n}

def HasDot (M : Marks T) (p : Face T) := ∃ i, Mark.dot p i ∈ M
def DotRule (M : Marks T) := ∀ p q, HasDot M p → 3 ≤ degree M q →
  p ≠ q ∧ ¬ neighbors M p q

def Info (M : Marks T) (p : Face T) : Boundary T → Prop
  | .nil => True
  | .dot i t => Mark.dot p i ∈ M ∧ Info M p t
  | .edge q _ _ b t => neighbors M p q ∧ neighbors M q p ∧
      arity b + 1 ≤ degree M q ∧ Info M q b ∧ Info M p t

theorem info_of_marks (M : Marks T) (t : Boundary T) (p : Face T)
    (rates : Rated M t) (sub : t.marks p ⊆ M) : Info M p t := by
  induction t generalizing p with
  | nil => trivial
  | dot i t ih => exact ⟨sub (by simp [marks]),ih p rates (fun _ m => sub (by simp [marks,m]))⟩
  | edge q l r b t ib it =>
    exact ⟨⟨l,r,sub (by simp [marks])⟩,⟨r,l,sub (by simp [marks])⟩,
      rates.1,ib q rates.2.1 (fun _ m => sub (by simp [marks,m])),
      it p rates.2.2 (fun _ m => sub (by simp [marks,m]))⟩

theorem info_dotRow (M : Marks T) (p : Face T) (ds : List Nat) (t : Boundary T) :
    Info M p (dotRow ds t) ↔ (∀ i ∈ ds, Mark.dot p i ∈ M) ∧ Info M p t := by
  induction ds with
  | nil => simp [dotRow]
  | cons i ds ih => simp [dotRow,Info,ih,and_assoc]

theorem info_cat (M : Marks T) (p : Face T) (a b : Boundary T) :
    Info M p (a.cat b) ↔ Info M p a ∧ Info M p b := by
  induction a with
  | nil => simp [cat,Info]
  | dot i t ih => simp [cat,Info,ih,and_assoc]
  | edge q l r body t ib it => simp [cat,Info,it,and_assoc]

@[simp] theorem arity_dotRow (ds : List S) (t : Grove V S) :
    arity (dotRow ds t) = arity t := by
  induction ds with | nil => rfl | cons i ds ih => exact ih

@[simp] theorem arity_wrap (c : Child V S) (t : Grove V S) : arity (c.wrap t) = arity t + 1 := rfl

private theorem clear_gap {p : Face T} {M : Marks T} (no : ¬ HasDot M p)
    {ds : List Nat} (h : ∀ i ∈ ds, Mark.dot p i ∈ M) : ds.length = 0 := by
  cases ds with
  | nil => rfl
  | cons i ds => exact (no ⟨i,h i List.mem_cons_self⟩).elim

theorem View.clear_of_noDot {M : Marks T} {p : Face T} {t : Boundary T} {d : DTree}
    (v : View t d) (info : Info M p t) (no : ¬ HasDot M p) : Lateral.DTree.clear d := by
  cases v with
  | tip x =>
    simp only [info_dotRow,Child.wrap,Info] at info
    obtain ⟨gx,_⟩ := info
    exact clear_gap no gx
  | one x y a ha =>
    simp only [info_dotRow,Child.wrap,Info] at info
    obtain ⟨gx,_,_,_,_,gy,_⟩ := info
    exact ⟨clear_gap no gx,clear_gap no gy⟩
  | two x y z a b ha hb =>
    simp only [info_dotRow,Child.wrap,Info] at info
    obtain ⟨gx,_,_,_,_,gy,_,_,_,_,gz,_⟩ := info
    exact ⟨clear_gap no gx,clear_gap no gy,clear_gap no gz⟩
  | three x y z w a b c ha hb hc =>
    simp only [info_dotRow,Child.wrap,Info] at info
    obtain ⟨gx,_,_,_,_,gy,_,_,_,_,gz,_,_,_,_,gw,_⟩ := info
    exact ⟨clear_gap no gx,clear_gap no gy,clear_gap no gz,clear_gap no gw⟩

theorem View.protected_of_info {M : Marks T} {p : Face T} {t : Boundary T} {d : DTree}
    (v : View t d) (rule : DotRule M) (info : Info M p t)
    (incoming : arity t + 1 ≤ degree M p) : Lateral.DTree.protectedFaces d := by
  induction v generalizing p with
  | tip x =>
    trivial
  | one x y a va ia =>
    simp only [info_dotRow,Child.wrap,Info] at info
    obtain ⟨gx,_,parenta,bounda,infoa,gy,_⟩ := info
    exact ia infoa bounda
  | two x y z a b va vb ia ib =>
    simp only [info_dotRow,Child.wrap,Info] at info
    obtain ⟨gx,_,parenta,bounda,infoa,gy,_,parentb,boundb,infob,gz,_⟩ := info
    have branch : 3 ≤ degree M p := by
      simp only [arity_dotRow,arity_wrap,show arity (.nil : Boundary _) = 0 by rfl] at incoming
      omega
    have no : ¬ HasDot M p := fun h => (rule p p h branch).1 rfl
    exact ⟨⟨clear_gap no gx,clear_gap no gy,clear_gap no gz⟩,
      va.clear_of_noDot infoa (fun h => (rule _ _ h branch).2 parenta),
      vb.clear_of_noDot infob (fun h => (rule _ _ h branch).2 parentb),
      ia infoa bounda,
      ib infob boundb⟩
  | three x y z w a b c va vb vc ia ib ic =>
    simp only [info_dotRow,Child.wrap,Info] at info
    obtain ⟨gx,_,parenta,bounda,infoa,gy,_,parentb,boundb,infob,gz,_,parentc,boundc,infoc,gw,_⟩ := info
    have branch : 3 ≤ degree M p := by
      simp only [arity_dotRow,arity_wrap,show arity (.nil : Boundary _) = 0 by rfl] at incoming
      omega
    have no : ¬ HasDot M p := fun h => (rule p p h branch).1 rfl
    exact ⟨⟨clear_gap no gx,clear_gap no gy,clear_gap no gz,clear_gap no gw⟩,
      va.clear_of_noDot infoa (fun h => (rule _ _ h branch).2 parenta),
      vb.clear_of_noDot infob (fun h => (rule _ _ h branch).2 parentb),
      vc.clear_of_noDot infoc (fun h => (rule _ _ h branch).2 parentc),
      ia infoa bounda,
      ib infob boundb,
      ic infoc boundc⟩

#print axioms View.protected_of_info
end SixPair.Planted
