import HairpinMinimum.SpanDesign
namespace RNA.Hairpin.Locality
variable {n : Nat}
def OpenEnds (blocked : Fin n → Bool) (a : Arc n) :=
  blocked a.left = false ∧ blocked a.right = false

def Legal (θ : Nat) (blocked : Fin n → Bool) (w : Sequence n) (S : SecondaryStructure n) :=
  AdmissibleWord θ w S ∧ ∀ a ∈ S.arcs, OpenEnds blocked a

def MarkedUnique (θ : Nat) (blocked : Fin n → Bool) (w : Sequence n) (T : SecondaryStructure n) :=
  Legal θ blocked w T ∧ ∀ S, Legal θ blocked w S → S ≠ T → pairCount S < pairCount T

theorem unblocked {θ} {w : Sequence n} {T} :
    MarkedUnique θ (fun _ => false) w T → UniqueAt θ w T := by
  rintro ⟨hl,test⟩
  exact ⟨hl.1,fun S hs => test S ⟨hs, fun _ _ => ⟨rfl,rfl⟩⟩⟩

private def fits (a b : Arc n) : Bool := decide (¬ a.ShareEndpoint b ∧ ¬ a.Crosses b)

/-- Branch on whether the first candidate is used. -/
private def capFuel : Nat → List (Arc n) → Nat
  | 0, _ | _+1, [] => 0
  | k+1, a::xs => max (capFuel k xs) (capFuel k (xs.filter (fits a)) + 1)

def capacity (xs : List (Arc n)) := capFuel xs.length xs

private theorem fuel_bounds (fuel : Nat) (xs : List (Arc n)) (P : Finset (Arc n))
    (length : xs.length ≤ fuel) (sub : ∀ a ∈ P, a ∈ xs)
    (compatible : ∀ a ∈ P, ∀ b ∈ P, a ≠ b → fits a b = true) :
    P.card ≤ capFuel fuel xs := by
  induction fuel generalizing xs P with
  | zero =>
    have nil : xs = [] := List.length_eq_zero_iff.mp (by omega)
    subst xs
    have h : P = ∅ := Finset.eq_empty_iff_forall_notMem.mpr (fun a ha => List.not_mem_nil (sub a ha))
    simp [h,capFuel]
  | succ k ih =>
    cases xs with
    | nil =>
      have h : P = ∅ := Finset.eq_empty_iff_forall_notMem.mpr (fun a ha => List.not_mem_nil (sub a ha))
      simp [h,capFuel]
    | cons a xs =>
      simp only [List.length_cons,Nat.add_le_add_iff_right] at length
      rw [capFuel]
      by_cases ha : a ∈ P
      · have h := ih (xs.filter (fits a)) (P.erase a) ((List.length_filter_le _ _).trans length) (by
          intro b hb
          obtain ⟨ne,hp⟩ := Finset.mem_erase.mp hb
          exact List.mem_filter.mpr ⟨(List.mem_cons.mp (sub b hp)).resolve_left ne, compatible a ha b hp ne.symm⟩)
          (fun b hb c hc => compatible b (Finset.mem_of_mem_erase hb) c (Finset.mem_of_mem_erase hc))
        have hc := Finset.card_erase_add_one ha
        omega
      · have h := ih xs P length (by
          intro b hb
          exact (List.mem_cons.mp (sub b hb)).resolve_left (fun e => ha (e ▸ hb))) compatible
        omega

def allowed (θ : Nat) (blocked : Fin n → Bool) (w : Sequence n) (a : Arc n) : Bool :=
  decide (a.left.val + θ < a.right.val ∧ Compatible (w a.left) (w a.right) ∧
    blocked a.left = false ∧ blocked a.right = false)

/-- Sound certificate for a fixed designing word. Each off-target arc leaves
room for fewer pairs than the target after all its conflicts are removed. -/
theorem of_capacity {θ} {blocked : Fin n → Bool} {w : Sequence n} {T : SecondaryStructure n}
    (xs : List (Arc n)) (ht : Legal θ blocked w T)
    (covers : ∀ a, allowed θ blocked w a → a ∈ xs)
    (small : ∀ a ∈ xs, a ∉ T.arcs → capacity (xs.filter (fits a)) + 1 < pairCount T) :
    MarkedUnique θ blocked w T := by
  refine ⟨ht,?_⟩
  intro S hs ne
  by_contra! hle
  obtain ⟨a,ha,hn⟩ : ∃ a ∈ S.arcs, a ∉ T.arcs := by
    by_contra! h
    exact ne (SecondaryStructure.ext (Finset.eq_of_subset_of_card_le h hle))
  have inxs (b) (hb : b ∈ S.arcs) : b ∈ xs := covers b
    (decide_eq_true ⟨hs.1.1 b hb,hs.1.2 b hb,hs.2 b hb⟩)
  have comp (b) (hb : b ∈ S.arcs) (c) (hc : c ∈ S.arcs) (d : b ≠ c) :
      fits b c = true := decide_eq_true ⟨fun hit => d (S.isPartialMatching hb hc hit),S.isNoncrossing hb hc⟩
  have bound := fuel_bounds (xs.filter (fits a)).length (xs.filter (fits a)) (S.arcs.erase a) (le_refl _)
    (fun b hb => List.mem_filter.mpr ⟨inxs b (Finset.mem_of_mem_erase hb),
      comp a ha b (Finset.mem_of_mem_erase hb) (Finset.mem_erase.mp hb).1.symm⟩)
    (fun b hb c hc => comp b (Finset.mem_of_mem_erase hb) c (Finset.mem_of_mem_erase hc))
  change _ ≤ capacity _ at bound
  have hc := Finset.card_erase_add_one ha
  have := small a (inxs a ha) hn
  change T.arcs.card ≤ S.arcs.card at hle
  unfold pairCount at *
  omega

end RNA.Hairpin.Locality
