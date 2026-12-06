import WobbleModels.G1PhysicalRows
namespace SixPair.BackboneGuard
open RNA StackPotential WeightedGap

def beforeSite (i : Fin n) : Finset (Fin n) := Finset.univ.filter (· < i)

def siteHeight (w : Sequence n) (i : Fin n) : Int :=
  (countIn w (beforeSite i) .U : Int) - countIn w (beforeSite i) .A

private theorem prefix_split (w : Sequence n) (a : Arc n) (x : Nucleotide)
    (hx : w a.left ≠ x) :
    countIn w (beforeSite a.right) x =
      countIn w (beforeSite a.left) x + countIn w (interior a) x := by
  unfold countIn
  rw [← Finset.sum_add_distrib]
  apply Finset.sum_congr rfl
  intro i _
  simp only [beforeSite,StackPotential.interior,Finset.mem_filter,Finset.mem_univ,true_and,StrictlyInside]
  have ord := a.ordered
  rcases lt_trichotomy i a.left with h | rfl' | h
  · simp [h,h.trans ord,not_lt_of_ge h.le]
  · subst i
    simp [ord]
    change (if w a.left = x then 1 else 0) = 0
    simp [hx]
  · by_cases inside : i < a.right <;> simp [h,inside,not_lt_of_ge h.le]

private theorem gc_height {w : Sequence n} {T R : SecondaryStructure n}
    (nt : Normal w T) (dots : ∀ i, ¬ T.positionPaired i → w i = .C)
    (nr : Normal w R) {a : Arc n} (mem : a ∈ R.arcs)
    (g : w a.left = .G ∨ w a.right = .G) :
    siteHeight w a.left = siteHeight w a.right := by
  have pair := nr.1 a mem
  unfold edge at pair
  have l : w a.left ≠ .A ∧ w a.left ≠ .U := by
    revert pair g
    cases w a.left <;> cases w a.right <;> decide
  unfold siteHeight
  rw [prefix_split w a .U l.2,prefix_split w a .A l.1,
      balanced_rival_arc nt dots nr mem]
  omega

theorem partner_color_height {w : Sequence n} {T R : SecondaryStructure n}
    (nt : Normal w T) (dots : ∀ i, ¬ T.positionPaired i → w i = .C)
    (nr : Normal w R) {i y} (gi : w i = .G) (arc : PositionPartner R i y) :
    w y = .C ∧ siteHeight w y = siteHeight w i := by
  obtain ⟨a,ha,⟨rfl,rfl⟩ | ⟨rfl,rfl⟩⟩ := arc
  · refine ⟨?_,(gc_height nt dots nr ha (Or.inl gi)).symm⟩
    have pair := nr.1 a ha
    unfold edge at pair
    rw [gi] at pair
    revert pair; cases w a.right <;> decide
  · refine ⟨?_,gc_height nt dots nr ha (Or.inr gi)⟩
    have pair := nr.1 a ha
    unfold edge at pair
    rw [gi] at pair
    revert pair; cases w a.left <;> decide

/-- All premises after the row data concern the constructed word and target.
No geometric or eligibility premise depends on a chosen rival. -/
theorem normal_path_forced {p : PathHeight} (s : Rows p k n)
    {w : Sequence n} {T : SecondaryStructure n} (nt : Normal w T)
    (dots : ∀ i, ¬ T.positionPaired i → w i = .C)
    (offset : Int)
    (gs : ∀ i, w (s.G i) = .G ∧ siteHeight w (s.G i) = offset + p.height (s.edge i))
    (cs : ∀ y, w y = .C → (∃ j, y = s.C j) ∨ ∃ v, s.coord y = 2*v ∧
      ((Guarded p v ∧ siteHeight w y ≠ offset + p.height v) ∨
       (v ≤ p.length ∧ Clear p v ∧ siteHeight w y = offset + p.height v))) :
    ∀ R : SecondaryStructure n, Normal w R → ∀ i, PositionPartner R (s.G i) (s.C i) := by
  intro R nr
  apply physical_path_forced s R
  · intro i
    by_contra hf
    have h := nr.2 _ hf
    simp [(gs i).1, light] at h
  · intro i y h
    obtain ⟨hy,eq⟩ := partner_color_height nt dots nr (gs i).1 h
    rw [(gs i).2] at eq
    rcases cs y hy with fix | ⟨v,hv,⟨guard,diff⟩ | ⟨endv,clear,same⟩⟩
    · exact Or.inl fix
    · exact Or.inr ⟨v,hv,Or.inl ⟨guard,by omega⟩⟩
    · exact Or.inr ⟨v,hv,Or.inr ⟨endv,clear,by omega⟩⟩

#print axioms partner_color_height
#print axioms normal_path_forced
end SixPair.BackboneGuard
