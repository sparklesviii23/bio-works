import WobbleModels.G1PlantedShape
import WobbleModels.G1CutIncidence
namespace SixPair.Planted
open RNA Plane Plane.Grove NativeFaces Contour BackbonePath
variable {n : Nat} {T : SecondaryStructure n}
abbrev Face (T : SecondaryStructure n) := PairedOrRootNode T
abbrev Boundary (T : SecondaryStructure n) := Grove (Face T) Nat

private theorem kid_mem {V S} {x : V} (t : Grove V S) (hx : x ∈ kids t) : x ∈ t.vertices := by
  induction t with
  | nil => simp [kids] at hx
  | dot i t ih => exact ih hx
  | edge q l r b t ib it =>
    rcases List.mem_cons.mp hx with rfl | m
    · simp [vertices]
    · simp [vertices,it m]

private theorem kids_nodup {V S} (t : Grove V S) (h : t.vertices.Nodup) : (kids t).Nodup := by
  induction t with
  | nil => exact List.nodup_nil
  | dot i t ih => exact ih h
  | edge q l r b t ib it =>
    simp only [vertices,Multiset.singleton_add,Multiset.nodup_cons,Multiset.nodup_add,
      Multiset.mem_add,not_or] at h
    exact List.nodup_cons.mpr ⟨fun m => h.1.2 (kid_mem t m),it h.2.2.1⟩

private theorem forward (p : Face T) (t : Boundary T) {q : Face T} (h : q ∈ kids t) :
    neighbors (t.marks p) p q := by
  induction t with
  | nil => simp [kids] at h
  | dot i t ih =>
    obtain ⟨j,k,m⟩ := ih h
    exact ⟨j,k,by simp [marks,m]⟩
  | edge a l r b t ib it =>
    rcases List.mem_cons.mp h with rfl | m
    · exact ⟨l,r,by simp [marks]⟩
    · obtain ⟨i,j,hp⟩ := it m
      exact ⟨i,j,by simp [marks,hp]⟩

private theorem count_neighbors (M : Marks T) (p : Face T) (ls : List (Face T))
    (distinct : ls.Nodup) (valid : ∀ q ∈ ls, neighbors M p q) :
    ls.length ≤ degree M p := by
  classical
  rw [← List.toFinset_card_of_nodup distinct]
  apply Finset.card_le_card
  intro q h
  exact Finset.mem_filter.mpr ⟨Finset.mem_univ _,valid q (List.mem_toFinset.mp h)⟩

private theorem lift_neighbor {M N : Marks T} (sub : N ⊆ M) {p q : Face T}
    (h : neighbors N p q) : neighbors M p q := by
  obtain ⟨i,j,m⟩ := h
  exact ⟨i,j,sub m⟩

/-- The extra incoming incidence is available at every full child body. -/
def Rated (M : Marks T) : Boundary T → Prop
  | .nil => True
  | .dot _ t => Rated M t
  | .edge q _ _ b t => arity b + 1 ≤ degree M q ∧ Rated M b ∧ Rated M t

theorem body_budget (M : Marks T) (quartic : ∀ q, degree M q ≤ 4)
    (t : Boundary T) (p : Face T) (uniq : ({p} + t.vertices).Nodup)
    (sub : t.marks p ⊆ M) :
    Rated M t ∧ Small t ∧ cost t ≤ (t.vertices.filter (fun q => 3 ≤ degree M q)).card := by
  classical
  induction t generalizing p with
  | nil => simp [Rated,Small,cost,vertices]
  | dot i t ih =>
    exact ih p uniq (fun _ m => sub (by simp [marks,m]))
  | edge q l r b t ib it =>
    simp only [vertices,Multiset.singleton_add,Multiset.nodup_cons,Multiset.mem_cons,
      Multiset.mem_add,not_or,Multiset.nodup_add] at uniq
    have bm : b.marks q ⊆ M := fun _ h => sub (by simp [marks,h])
    have tm : t.marks p ⊆ M := fun _ h => sub (by simp [marks,h])
    have bu : ({q} + b.vertices).Nodup := by
      simp only [Multiset.singleton_add,Multiset.nodup_cons]
      exact ⟨uniq.2.1.1,uniq.2.2.1⟩
    have tu : ({p} + t.vertices).Nodup := by
      simp only [Multiset.singleton_add,Multiset.nodup_cons]
      exact ⟨uniq.1.2.2,uniq.2.2.2.1⟩
    have bound : arity b + 1 ≤ degree M q := by
      apply count_neighbors M q (p :: kids b)
      · exact List.nodup_cons.mpr ⟨fun m => uniq.1.2.1 (kid_mem b m),kids_nodup _ uniq.2.2.1⟩
      · intro x hx
        rcases List.mem_cons.mp hx with rfl | m
        · exact ⟨r,l,sub (by simp [marks])⟩
        · exact lift_neighbor bm (forward q b m)
    obtain ⟨rateB,smallB,cb⟩ := ib q bu bm
    obtain ⟨rateT,smallT,ct⟩ := it p tu tm
    have max := quartic q
    refine ⟨⟨bound,rateB,rateT⟩,⟨by omega,smallB,smallT⟩,?_⟩
    by_cases h : 3 ≤ degree M q <;> by_cases k : 2 ≤ arity b <;>
      simp [cost,vertices,h,k,Multiset.filter_add] <;> omega

theorem planted_counts (t : Boundary T) (p : Face T)
    (inventory : {p} + t.vertices = (Finset.univ : Finset (Face T)).val)
    (leaf : degree (t.marks p) p = 1) (quartic : ∀ q, degree (t.marks p) q ≤ 4)
    (nine : (Finset.univ.filter (fun q => 3 ≤ degree (t.marks p) q)).card ≤ 9) :
    arity t ≤ 1 ∧ Small t ∧ forks t ≤ 9 := by
  classical
  have uniq : ({p} + t.vertices).Nodup := inventory ▸ Finset.univ.nodup
  have top := count_neighbors (t.marks p) p (kids t)
    (kids_nodup _ (Multiset.nodup_cons.mp uniq).2) (fun _ m => forward p t m)
  change arity t ≤ _ at top
  rw [leaf] at top
  obtain ⟨_,small,cb⟩ := body_budget (t.marks p) quartic t p uniq (fun _ h => h)
  let pred := fun q => 3 ≤ degree (t.marks p) q
  have eq := congrArg (fun m : Multiset (Face T) => (m.filter pred).card) inventory
  have no : ¬ pred p := by dsimp [pred]; omega
  have sz : (t.vertices.filter pred).card = (Finset.univ.filter pred).card := by
    simpa [Multiset.filter_add,no,Finset.card,Finset.filter] using eq
  refine ⟨top,small,?_⟩
  change cost t ≤ (t.vertices.filter pred).card at cb
  rw [sz] at cb
  simp [forks,show ¬ 2 ≤ arity t by omega]
  exact cb.trans nine

theorem native_path (t : Boundary T) (p : Face T)
    (inventory : {p} + t.vertices = (Finset.univ : Finset (Face T)).val)
    (leaf : degree (t.marks p) p = 1) (quartic : ∀ q, degree (t.marks p) q ≤ 4)
    (nine : (Finset.univ.filter (fun q => 3 ≤ degree (t.marks p) q)).card ≤ 9) :
    ∃ d, Encodes t d ∧ rank d ≤ 1 ∧ wt d.erase ≤ 9 ∧ (Ray d.erase ∨ Inside 0 d.erase) := by
  obtain ⟨one,safe,budget⟩ := planted_counts t p inventory leaf quartic nine
  obtain ⟨d,e⟩ := encode t safe (by omega)
  obtain ⟨eq,w⟩ := e.count
  exact ⟨d,e,by omega,by omega,backbone_nine _ (by omega)⟩

#print axioms planted_counts
#print axioms native_path
end SixPair.Planted
