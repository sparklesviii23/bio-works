import WobbleModels.G1NativeCut
import RNA.Endpoint
namespace SixPair.NativeFaces
open RNA Plane Plane.Grove
variable {n : Nat} {T : SecondaryStructure n}
abbrev Marks (T : SecondaryStructure n) := Multiset (Mark (PairedOrRootNode T) Nat)

def neighbors (M : Marks T) (p q : PairedOrRootNode T) : Prop :=
  ∃ i j, Mark.port p i q j ∈ M

theorem port_iff (v : Visits T none 0 n) (p q : PairedOrRootNode T) :
    neighbors (v.plane.marks none) p q ↔
      (∃ a : PairedNode T, p = some a ∧ parent T (.inl a) = q) ∨
      (∃ a : PairedNode T, q = some a ∧ parent T (.inl a) = p) := by
  unfold neighbors
  rw [v.marks_entries]
  simp only [Multiset.mem_coe,List.mem_flatMap]
  constructor
  · rintro ⟨i,j,⟨f,c⟩,ent,h⟩
    have owner := (whole_inventory v f c).mp ent
    cases c with
    | inr u => simp [incidenceList] at h
    | inl a =>
      simp only [incidenceList,List.mem_cons,List.not_mem_nil,or_false,Mark.port.injEq] at h
      rcases h with ⟨rfl,rfl,rfl,rfl⟩ | ⟨rfl,rfl,rfl,rfl⟩
      · exact Or.inr ⟨a,rfl,owner⟩
      · exact Or.inl ⟨a,rfl,owner⟩
  · rintro (⟨a,rfl,rfl⟩ | ⟨a,rfl,rfl⟩)
    · exact ⟨R a,L a,⟨_,.inl a⟩,(whole_inventory v _ _).mpr rfl,by simp [incidenceList]⟩
    · exact ⟨L a,R a,⟨_,.inl a⟩,(whole_inventory v _ _).mpr rfl,by simp [incidenceList]⟩

theorem dot_iff (v : Visits T none 0 n) (p : PairedOrRootNode T) :
    (∃ i, Mark.dot p i ∈ v.plane.marks none) ↔ HasUnpairedChild T p := by
  rw [v.marks_entries,← dot_at v p]
  simp only [Multiset.mem_coe,List.mem_flatMap]
  constructor
  · rintro ⟨i,⟨f,c⟩,m,h⟩
    cases c with
    | inr u =>
      simp only [incidenceList,List.mem_singleton,Mark.dot.injEq] at h
      exact ⟨u,h.1.symm ▸ m⟩
    | inl a => simp [incidenceList] at h
  · rintro ⟨u,m⟩
    exact ⟨u.val.val,⟨p,.inr u⟩,m,by simp [incidenceList]⟩

private theorem parent_ne_child (a b : PairedNode T) (hb : parent T (.inl b) = some a) :
    some b ≠ parent T (.inl a) := by
  intro eq
  have ab := (parent_pair_contains T hb).1
  have ba := (parent_pair_contains T eq.symm).1
  exact (lt_asymm ab ba)

noncomputable def degree (M : Marks T) (p : PairedOrRootNode T) : Nat := by
  classical
  exact (Finset.univ.filter (neighbors M p)).card

theorem degree_eq (v : Visits T none 0 n) (p : PairedOrRootNode T) :
    degree (v.plane.marks none) p = pairedDegree T p := by
  classical
  let ch := (pairedChildren T p).image (some : PairedNode T → PairedOrRootNode T)
  have size : ch.card = pairedChildCount T p := Finset.card_image_of_injective _ (Option.some_injective _)
  have child (q : PairedOrRootNode T) :
      q ∈ ch ↔ ∃ a : PairedNode T, q = some a ∧ parent T (.inl a) = p := by
    simp only [ch,Finset.mem_image,pairedChildren,Finset.mem_filter,Finset.mem_univ,true_and]
    grind
  unfold degree
  cases p with
  | none =>
    have eq : Finset.univ.filter (neighbors (v.plane.marks none) none) = ch := by
      ext q; simp only [Finset.mem_filter,Finset.mem_univ,true_and,port_iff,child]; simp
    rw [eq]; exact size
  | some a =>
    let par := parent T (.inl a)
    have eq : Finset.univ.filter (neighbors (v.plane.marks none) (some a)) = insert par ch := by
      ext q
      simp only [Finset.mem_filter,Finset.mem_univ,true_and,port_iff,Finset.mem_insert,child,par]
      grind
    have fresh : par ∉ ch := by
      rintro h
      obtain ⟨b,eq,hb⟩ := (child par).mp h
      exact parent_ne_child a b hb eq.symm
    rw [eq,Finset.card_insert_of_notMem fresh,size]
    exact Nat.add_comm _ _

theorem leaf_cut (T : SecondaryStructure n) (nonempty : T.arcs.Nonempty) :
    ∃ (a : PairedNode T) (v : Visits T none 0 n) (t : Grove (PairedOrRootNode T) Nat),
      pairedDegree T (some a) = 1 ∧ Cut none v.plane (some a) t ∧
      List.IsRotated (List.range n) t.trace ∧
      (∀ p, degree (t.marks (some a)) p = pairedDegree T p) ∧
      (∀ p, (∃ i, Mark.dot p i ∈ t.marks (some a)) ↔ HasUnpairedChild T p) := by
  classical
  obtain ⟨arc,mem⟩ := nonempty
  have any : (Finset.univ : Finset (PairedNode T)).Nonempty := ⟨⟨arc,mem⟩,Finset.mem_univ _⟩
  obtain ⟨a,_,maximal⟩ := Finset.exists_max_image _ L any
  have empty : pairedChildren T (some a) = ∅ := by
    apply Finset.eq_empty_iff_forall_notMem.mpr
    intro b h
    have hb := (Finset.mem_filter.mp h).2
    exact (not_lt_of_ge (maximal b (Finset.mem_univ _))) (parent_pair_contains T hb).1
  obtain ⟨v,t,c,tr,m⟩ := native_cut T a
  exact ⟨a,v,t,by simp [pairedDegree,pairedChildCount,empty],c,tr,
    fun p => m ▸ degree_eq v p,fun p => m ▸ dot_iff v p⟩

#print axioms degree_eq
#print axioms leaf_cut
end SixPair.NativeFaces
