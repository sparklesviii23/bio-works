import WobbleModels.SkeletonBudgets
import Mathlib.Data.Finset.Sort
namespace DirectInput
open RNA WeightedGap SkeletonBudget

variable {b n : Nat}

def paired (T : SecondaryStructure n) := Finset.univ.filter T.positionPaired
def positions (T : SecondaryStructure n) := (paired T).orderEmbOfFin rfl
def skeleton (T : SecondaryStructure n) := preimage (positions T) T

theorem support (T : SecondaryStructure n) : Supported (positions T) T := by
  intro a ha
  have endpoint (i : Fin n) (hi : a.Incident i) : i ∈ Set.range (positions T) := by
    rw [positions, Finset.range_orderEmbOfFin]
    exact Finset.mem_filter.mpr ⟨Finset.mem_univ _, a, ha, hi⟩
  exact ⟨endpoint _ (Or.inl rfl), endpoint _ (Or.inr rfl)⟩

theorem perfect (T : SecondaryStructure n) : ∀ i, (skeleton T).positionPaired i := by
  intro i
  have hi := (paired T).orderEmbOfFin_mem rfl i
  obtain ⟨a, ha, he⟩ := (Finset.mem_filter.mp hi).2
  rw [← transport_preimage _ _ (support T)] at ha
  obtain ⟨u, hu, rfl⟩ := Finset.mem_map.mp ha
  refine ⟨u, hu, ?_⟩
  exact he.elim (fun h => Or.inl ((positions T).injective h))
    (fun h => Or.inr ((positions T).injective h))

def marker (f : Fin b ↪o Fin n) (g : Nat) :=
  if h : g < b then (f ⟨g,h⟩).val else n

def lower (f : Fin b ↪o Fin n) : Nat → Nat
  | 0 => 0
  | g+1 => marker f g + 1

def gaps (f : Fin b ↪o Fin n) (g : Nat) :=
  if g ≤ b then marker f g - lower f g else 0

theorem lower_le (f : Fin b ↪o Fin n) {g} (hg : g ≤ b) : lower f g ≤ marker f g := by
  cases g with
  | zero => exact Nat.zero_le _
  | succ k =>
    have hk : k < b := by omega
    by_cases h : k+1 < b
    · simp only [lower,marker,dite_eq_left hk,dite_eq_left h]
      exact f.strictMono (show (⟨k,hk⟩ : Fin b) < ⟨k+1,h⟩ from Nat.lt_succ_self k)
    · simp only [lower,marker,dite_eq_left hk,dite_eq_right h]
      exact (f ⟨k,hk⟩).isLt

theorem start_eq (f : Fin b ↪o Fin n) {g} (hg : g ≤ b) : start (gaps f) g = lower f g := by
  induction g with
  | zero => rfl
  | succ k ih =>
    have hk : k ≤ b := by omega
    rw [start,ih hk,gaps,ite_eq_left hk,lower]
    have := lower_le f hk
    omega

theorem stop_eq (f : Fin b ↪o Fin n) {g} (hg : g ≤ b) :
    start (gaps f) g + gaps f g = marker f g := by
  rw [start_eq f hg,gaps,ite_eq_left hg]
  have := lower_le f hg
  omega

theorem size_eq (f : Fin b ↪o Fin n) : length b (gaps f) = n := by
  simpa [length,marker] using stop_eq f (Nat.le_refl b)

-- A layout with the same boundary indices and terminal length has the same gaps.
theorem gaps_unique (f : Fin b ↪o Fin n) (d : Nat → Nat)
    (ends : ∀ i : Fin b, index d (.boundary i) = (f i).val)
    (total : length b d = n) {g} (hg : g ≤ b) : d g = gaps f g := by
  have stop (k : Nat) (hk : k ≤ b) : start d k + d k = marker f k := by
    by_cases h : k < b
    · simpa [index,marker,h] using ends ⟨k,h⟩
    · have eq : k = b := by omega
      subst k
      simpa [length,marker] using total
  have lo : start d g = lower f g := by
    cases g with
    | zero => rfl
    | succ k => exact congrArg (· + 1) (stop k (by omega))
  have hs := stop g hg
  rw [lo] at hs
  rw [gaps,ite_eq_left hg]
  omega

def castEmb {m n : Nat} (h : m = n) : Fin m ↪o Fin n :=
  OrderEmbedding.ofStrictMono (Fin.cast h) (fun _ _ hlt => hlt)

theorem boundary_eq (f : Fin b ↪o Fin n) (i : Fin b) :
    castEmb (size_eq f) (boundaries b (gaps f) i) = f i := by
  apply Fin.ext
  change start (gaps f) i + gaps f i = _
  simpa [marker,i.isLt] using stop_eq f (Nat.le_of_lt i.isLt)

theorem expand (f : Fin b ↪o Fin n) (K : SecondaryStructure b) :
    transport (castEmb (size_eq f)) (target K (gaps f)) = transport f K := by
  apply SecondaryStructure.ext
  ext a
  change a ∈ (K.arcs.map _).map _ ↔ a ∈ K.arcs.map _
  have ea (u : Arc b) :
      arcMap (castEmb (size_eq f)) (arcMap (boundaries b (gaps f)) u) = arcMap f u :=
    Arc.ext (boundary_eq f _) (boundary_eq f _)
  simp [Finset.mem_map,ea]

theorem roundtrip (T : SecondaryStructure n) :
    transport (castEmb (size_eq (positions T))) (target (skeleton T) (gaps (positions T))) = T :=
  (expand _ _).trans (transport_preimage _ _ (support T))

theorem cast_transport {m n : Nat} (h : m = n) (T : SecondaryStructure m) :
    transport (castEmb h) T = h ▸ T := by
  subst n
  apply SecondaryStructure.ext
  ext a
  change a ∈ T.arcs.map _ ↔ _
  have hi (u : Arc m) : arcMap (castEmb (rfl : m = m)) u = u := Arc.ext rfl rfl
  simp [Finset.mem_map,hi]

def decideTarget (m : Model) (T : SecondaryStructure n) :=
  query (compile m (skeleton T)) (gaps (positions T))

theorem decideTarget_correct (m : Model) (T : SecondaryStructure n) :
    decideTarget m T = true ↔ ∃ w, Designed m w T := by
  have hc {j k : Nat} (h : j = k) (U : SecondaryStructure j) :
      (∃ w, Designed m w U) ↔ ∃ w, Designed m w (transport (castEmb h) U) := by
    rw [cast_transport]
    subst k
    rfl
  exact (query_correct m _ (perfect T) _).trans ((hc _ _).trans (by rw [roundtrip]))

private def sampleArcs : Finset (Arc 10) := {⟨1,6,by decide⟩, ⟨2,3,by decide⟩}

private def sample : SecondaryStructure 10 where
  arcs := sampleArcs
  isPartialMatching := by decide
  isNoncrossing := by decide

private def vector {n} (T : SecondaryStructure n) :=
  (List.range ((paired T).card + 1)).map (gaps (positions T))

set_option linter.hashCommand false in
#guard vector sample == [1,0,0,2,3]
set_option linter.hashCommand false in
#guard vector (SecondaryStructure.empty 0) == [0]
set_option linter.hashCommand false in
#guard vector (SecondaryStructure.empty 3) == [3]
set_option linter.hashCommand false in
#guard decideTarget .weighted (SecondaryStructure.empty 3) &&
    decideTarget .unit (SecondaryStructure.empty 0)

set_option linter.hashCommand false in
#guard decideTarget .unit (SecondaryStructure.empty 3) &&
    decideTarget .weighted (SecondaryStructure.empty 0)
set_option linter.hashCommand false in
#guard length (paired sample).card
    (fun g => if g < (paired sample).card then gaps (positions sample) g else 0) == 7

#print axioms gaps_unique
#print axioms roundtrip
#print axioms decideTarget_correct
end DirectInput
