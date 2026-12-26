import RNA.Structure
import WobbleModels.GapProjection
import Mathlib.Data.Finset.Sort
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.Order.BigOperators.Group.Finset
namespace WeightedGap
open RNA
variable {n m : Nat}

def arcMap (f : Fin n ↪o Fin m) : Arc n ↪ Arc m where
  toFun a := ⟨f a.left, f a.right, f.strictMono a.ordered⟩
  inj' := by
    intro a b h
    exact Arc.ext (f.injective (congrArg Arc.left h)) (f.injective (congrArg Arc.right h))

@[simp] theorem mapped_left (f : Fin n ↪o Fin m) (a : Arc n) :
    (arcMap f a).left = f a.left := rfl
@[simp] theorem mapped_right (f : Fin n ↪o Fin m) (a : Arc n) :
    (arcMap f a).right = f a.right := rfl

theorem crosses_map (f : Fin n ↪o Fin m) (a b : Arc n) :
    ((arcMap f) a).Crosses ((arcMap f) b) ↔ a.Crosses b := by
  simp [Arc.Crosses]

theorem share_map (f : Fin n ↪o Fin m) (a b : Arc n) :
    ((arcMap f) a).ShareEndpoint ((arcMap f) b) ↔ a.ShareEndpoint b := by
  simp [Arc.ShareEndpoint, Arc.Incident, or_and_right, exists_or]

def transport (f : Fin n ↪o Fin m) (S : SecondaryStructure n) : SecondaryStructure m where
  arcs := S.arcs.map (arcMap f)
  isPartialMatching := by
    intro a ha b hb h
    obtain ⟨x,hx,rfl⟩ := Finset.mem_map.mp ha
    obtain ⟨y,hy,rfl⟩ := Finset.mem_map.mp hb
    exact congrArg _ (S.isPartialMatching hx hy ((share_map f x y).mp h))
  isNoncrossing := by
    intro a ha b hb h
    obtain ⟨x,hx,rfl⟩ := Finset.mem_map.mp ha
    obtain ⟨y,hy,rfl⟩ := Finset.mem_map.mp hb
    exact S.isNoncrossing hx hy ((crosses_map f x y).mp h)

theorem target_mem (f : Fin n ↪o Fin m) (T : SecondaryStructure n) (a : Arc n) :
    arcMap f a ∈ (transport f T).arcs ↔ a ∈ T.arcs := Finset.mem_map' _

def weight : Nucleotide → Nucleotide → Nat
  | .A,.U | .U,.A | .C,.G | .G,.C => 2
  | .G,.U | .U,.G => 1
  | _,_ => 0

def edge (w : Sequence n) (a : Arc n) := weight (w a.left) (w a.right)

def legal (w : Sequence n) (S : SecondaryStructure n) := ∀ a ∈ S.arcs, 0 < edge w a

def score (w : Sequence n) (S : SecondaryStructure n) := ∑ a ∈ S.arcs, edge w a

theorem transport_word (f : Fin n ↪o Fin m) (S : SecondaryStructure n)
    (w : Sequence n) (v : Sequence m) (h : ∀ i, v (f i) = w i) :
    (legal v (transport f S) ↔ legal w S) ∧ score v (transport f S) = score w S := by
  simp [legal, score, transport, Finset.sum_map, edge, h]

-- Use two positional charts for the same retained positions: the destination chart
-- decodes their projected gap coordinates. Its order specification is independent of f.
def projectionEmbedding (used : Nat → Finset Nat) (src : Fin n → Site) (dst : Fin m → Site)
    (f : Fin n → Fin m) (hs : ∀ i j, i < j → Before (src i) (src j))
    (hd : ∀ i j, Before (dst i) (dst j) → i < j)
    (hr : ∀ i, Retained used (src i)) (hf : ∀ i, dst (f i) = project used (src i)) :
    Fin n ↪o Fin m := by
  apply OrderEmbedding.ofStrictMono f
  intro i j hij
  apply hd
  rw [hf, hf]
  exact before_project (hr i) (hs i j hij)

def Designs (w : Sequence n) (T : SecondaryStructure n) : Prop :=
  legal w T ∧ ∀ R : SecondaryStructure n, legal w R → R ≠ T → score w R < score w T

-- The equality of the large target with the transported target says precisely
-- that all omitted positions are target dots. The ambient word is arbitrary.
theorem delete_dots (f : Fin n ↪o Fin m) (T : SecondaryStructure n) (v : Sequence m)
    (hv : Designs v (transport f T)) : Designs (fun i => v (f i)) T := by
  have tr (S : SecondaryStructure n) :=
    transport_word f S (fun i => v (f i)) v (fun _ => rfl)
  refine ⟨(tr T).1.mp hv.1, ?_⟩
  intro R hr hne
  have ne : transport f R ≠ transport f T := by
    intro he
    apply hne
    apply SecondaryStructure.ext
    ext a
    rw [← target_mem f R a, he, target_mem]
  have h := hv.2 (transport f R) ((tr R).1.mpr hr) ne
  rwa [(tr R).2, (tr T).2] at h

-- Pull a structure supported on the image of f back to the shorter backbone.
def preimage (f : Fin n ↪o Fin m) (R : SecondaryStructure m) : SecondaryStructure n where
  arcs := Finset.univ.filter fun a => arcMap f a ∈ R.arcs
  isPartialMatching := by
    intro a ha b hb h
    apply (arcMap f).injective
    exact R.isPartialMatching (Finset.mem_filter.mp ha).2 (Finset.mem_filter.mp hb).2
      ((share_map f a b).mpr h)
  isNoncrossing := by
    intro a ha b hb h
    exact R.isNoncrossing (Finset.mem_filter.mp ha).2 (Finset.mem_filter.mp hb).2
      ((crosses_map f a b).mpr h)

def Supported (f : Fin n ↪o Fin m) (R : SecondaryStructure m) :=
  ∀ a ∈ R.arcs, (∃ i, f i = a.left) ∧ (∃ j, f j = a.right)

theorem transport_preimage (f : Fin n ↪o Fin m) (R : SecondaryStructure m)
    (support : Supported f R) : transport f (preimage f R) = R := by
  apply SecondaryStructure.ext
  ext a
  change a ∈ (preimage f R).arcs.map (arcMap f) ↔ _
  constructor
  · intro ha
    obtain ⟨b,hb,rfl⟩ := Finset.mem_map.mp ha
    exact (Finset.mem_filter.mp hb).2
  · intro ha
    obtain ⟨⟨i,hi⟩,j,hj⟩ := support a ha
    have hij := a.ordered
    rw [← hi, ← hj] at hij
    let b : Arc n := ⟨i,j,f.lt_iff_lt.mp hij⟩
    have he : arcMap f b = a := Arc.ext hi hj
    exact Finset.mem_map.mpr ⟨b, Finset.mem_filter.mpr ⟨Finset.mem_univ _, he ▸ ha⟩, he⟩

-- A common retained backbone can represent a rival even when the full source
-- is longer than the destination. Target sites may include unused positions.
theorem transfer_rival {k : Nat} (src : Fin k ↪o Fin n) (dst : Fin k ↪o Fin m)
    (R T : SecondaryStructure n) (T' : SecondaryStructure m)
    (w : Sequence n) (v : Sequence m) (hw : ∀ i, v (dst i) = w (src i))
    (ht : ∀ a, arcMap dst a ∈ T'.arcs ↔ arcMap src a ∈ T.arcs)
    (support : Supported src R) (hr : legal w R) (outside : ∃ a ∈ R.arcs, a ∉ T.arcs) :
    ∃ Q : SecondaryStructure m, legal v Q ∧ score v Q = score w R ∧
      ∃ b ∈ Q.arcs, b ∉ T'.arcs := by
  let P := preimage src R
  have he : transport src P = R := transport_preimage src R support
  have h₁ := transport_word src P (fun i => w (src i)) w (fun _ => rfl)
  rw [he] at h₁
  have h₂ := transport_word dst P (fun i => w (src i)) v hw
  refine ⟨transport dst P, h₂.1.mpr (h₁.1.mp hr), h₂.2.trans h₁.2.symm, ?_⟩
  obtain ⟨a,ha,hn⟩ := outside
  rw [← he] at ha
  obtain ⟨b,hb,rfl⟩ := Finset.mem_map.mp ha
  exact ⟨arcMap dst b, (target_mem dst P b).mpr hb, fun h => hn ((ht b).mp h)⟩

-- Positional target correspondence follows from decoding sites against a common skeleton K.
theorem chart_target {k : Nat} (src : Fin k ↪o Fin n) (dst : Fin k ↪o Fin m)
    (X : Fin n → Site) (Y : Fin m → Site) (used : Nat → Finset Nat)
    (K : Nat → Nat → Prop) (T : SecondaryStructure n) (T' : SecondaryStructure m)
    (hx : ∀ a : Arc n, a ∈ T.arcs ↔ TargetEdge K (X a.left) (X a.right))
    (hy : ∀ a : Arc m, a ∈ T'.arcs ↔ TargetEdge K (Y a.left) (Y a.right))
    (hc : ∀ i, Y (dst i) = project used (X (src i))) (a : Arc k) :
    arcMap dst a ∈ T'.arcs ↔ arcMap src a ∈ T.arcs := by
  rw [hx, hy, mapped_left, mapped_right, mapped_left, mapped_right, hc, hc]
  exact positional_iff _ _ _ _

def InLayout (b : Nat) (d : Nat → Nat) : Site → Prop
  | .dot g i => g ≤ b ∧ i < d g
  | .boundary g => g < b

-- Every retained position gets an actual destination index. The chart coverage
-- assumption describes all sites of the destination independently of the rival.
theorem place_retained (U : Finset (Fin n)) (X : Fin n → Site) (Y : Fin m → Site)
    (b : Nat) (d cap : Nat → Nat) (used : Nat → Finset Nat)
    (valid : ∀ i ∈ U, InLayout b d (X i))
    (keep : ∀ i ∈ U, Retained used (X i))
    (fits : ∀ g, (used g).card ≤ cap g)
    (covers : ∀ z, InLayout b cap z → ∃ j, Y j = z)
    (xs : ∀ i j, i < j → Before (X i) (X j))
    (ys : ∀ i j, Before (Y i) (Y j) → i < j) :
    ∃ dst : Fin U.card ↪o Fin m, ∀ i,
      Y (dst i) = project used (X (U.orderEmbOfFin rfl i)) := by
  classical
  let src := U.orderEmbOfFin rfl
  have mem (i : Fin U.card) : src i ∈ U := U.orderEmbOfFin_mem rfl i
  have h (i : Fin U.card) : ∃ j, Y j = project used (X (src i)) := by
    apply covers
    have hv := valid _ (mem i)
    have hk := keep _ (mem i)
    cases hz : X (src i) with
    | boundary g => rw [hz] at hv; exact hv
    | dot g t =>
      rw [hz] at hv hk
      exact ⟨hv.1, rank_fits hk (fits g)⟩
  let f (i : Fin U.card) := (h i).choose
  have hf (i : Fin U.card) : Y (f i) = project used (X (src i)) := (h i).choose_spec
  exact ⟨projectionEmbedding used (fun i => X (src i)) Y f
    (fun _ _ hij => xs _ _ (src.strictMono hij)) ys (fun i => keep _ (mem i)) hf, hf⟩

theorem outside_of_rival (w : Sequence n) (T R : SecondaryStructure n)
    (ht : legal w T) (hne : R ≠ T) (hscore : score w T ≤ score w R) :
    ∃ a ∈ R.arcs, a ∉ T.arcs := by
  by_contra! h
  have sub : R.arcs ⊆ T.arcs := fun _ ha => h _ ha
  have miss : ¬ T.arcs ⊆ R.arcs := fun rev =>
    hne (SecondaryStructure.ext (Finset.Subset.antisymm sub rev))
  obtain ⟨b,hb,hb'⟩ := Finset.not_subset.mp miss
  exact (not_lt_of_ge hscore) (Finset.sum_lt_sum_of_subset sub hb hb' (ht b hb) (by simp))

theorem short_rival (w : Sequence n) (T R : SecondaryStructure n)
    (hr : legal w R) (hs : 0 < score w T) (hd : score w T ≤ score w R)
    (a : Arc n) (ha : a ∈ R.arcs) (hout : a ∉ T.arcs) :
    ∃ Q : SecondaryStructure n, Q.arcs ⊆ R.arcs ∧ a ∈ Q.arcs ∧ Q ≠ T ∧
      legal w Q ∧ score w T ≤ score w Q ∧ Q.arcs.card ≤ score w T := by
  have distinct (Q : SecondaryStructure n) (h : a ∈ Q.arcs) : Q ≠ T := by
    rintro rfl
    exact hout h
  by_cases small : R.arcs.card ≤ score w T
  · exact ⟨R, Finset.Subset.rfl, ha, distinct R ha, hr, hd, small⟩
  obtain ⟨u, hau, hur, hc⟩ := Finset.exists_subsuperset_card_eq
    (Finset.singleton_subset_iff.mpr ha)
    (by rw [Finset.card_singleton]; omega : ({a} : Finset _).card ≤ score w T)
    (le_of_not_ge small)
  let Q : SecondaryStructure n := ⟨u, fun {_} hx {_} hy => R.isPartialMatching (hur hx) (hur hy),
    fun {_} hx {_} hy => R.isNoncrossing (hur hx) (hur hy)⟩
  have hmem : a ∈ Q.arcs := Finset.singleton_subset_iff.mp hau
  refine ⟨Q, hur, hmem, distinct Q hmem, fun b hb => hr b (hur hb), ?_, hc.le⟩
  calc
    score w T = ∑ _b ∈ u, 1 := by simp [hc]
    _ ≤ score w Q := Finset.sum_le_sum fun b hb => hr b (hur hb)

-- Count actual positions of a homogeneous gap touched by the shortened rival.
def touched (G : Finset (Fin n)) (Q : SecondaryStructure n) : Finset (Fin n) :=
  G.filter fun i => Q.positionPaired i

theorem touched_card (G : Finset (Fin n)) (w : Sequence n) (Q : SecondaryStructure n)
    (hr : legal w Q) (c : Nucleotide) (hc : ∀ i ∈ G, w i = c) :
    (touched G Q).card ≤ Q.arcs.card := by
  let pick (a : Arc n) := if a.left ∈ G then a.left else a.right
  apply le_trans (Finset.card_le_card (t := Q.arcs.image pick) ?_) Finset.card_image_le
  intro i hi
  obtain ⟨hg, a, ha, hp⟩ := Finset.mem_filter.mp hi
  apply Finset.mem_image.mpr
  refine ⟨a, ha, ?_⟩
  rcases hp with rfl | rfl
  · simp [pick, hg]
  · have hl : a.left ∉ G := by
      intro hl
      have pos := hr a ha
      unfold edge at pos
      rw [hc _ hl, hc _ hg] at pos
      cases c <;> contradiction
    simp [pick, hl]

-- Empty backbone and model-weight controls are checked separately.
example : transport (OrderIso.refl (Fin 0)).toOrderEmbedding (SecondaryStructure.empty 0) =
    SecondaryStructure.empty 0 := by
  apply SecondaryStructure.ext
  simp [transport, SecondaryStructure.empty]

example : weight .G .U = 1 ∧ weight .U .G = 1 ∧ weight .A .U = 2 ∧
    weight .G .C = 2 ∧ weight .U .U = 0 := by decide

-- Mutation: swapping the middle two sites sends disjoint arcs 01,23 to crossing arcs 02,13.
example : ¬ (Arc.Crosses (n := 4) ⟨0,1,by decide⟩ ⟨2,3,by decide⟩) ∧
    Arc.Crosses (n := 4) ⟨0,2,by decide⟩ ⟨1,3,by decide⟩ := by decide

-- A zero budget cannot retain even one prescribed edge.
example (R : SecondaryStructure n) (a : Arc n) (ha : a ∈ R.arcs) :
    ¬ R.arcs.card ≤ 0 := by
  exact Nat.not_le_of_lt (Finset.card_pos.mpr ⟨a, ha⟩)

#print axioms outside_of_rival
#print axioms touched_card
#print axioms place_retained
#print axioms delete_dots
#print axioms preimage
#print axioms transport_preimage
#print axioms transfer_rival
#print axioms chart_target
#print axioms short_rival
#print axioms transport
#print axioms target_mem
#print axioms transport_word
#print axioms projectionEmbedding
end WeightedGap
