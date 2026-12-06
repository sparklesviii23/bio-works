import WobbleModels.G1FaceGaps
import RNA.StructureOperations
namespace SixPair.Contour
open RNA BackboneGuard WeightedGap

noncomputable section

structure Fold {n : Nat} (w : Sequence n) where
  target : SecondaryStructure n
  wc : StructureCompatible w target
  dots : ∀ i, ¬ target.positionPaired i → w i = .C

theorem Fold.normal (z : Fold w) : Normal w z.target := by
  constructor
  · intro a ha
    have cp := z.wc a ha
    change w a.right = (w a.left).comp at cp
    unfold edge
    rw [cp]
    cases w a.left <;> rfl
  · intro i hi
    rw [z.dots _ hi]; rfl

private def Fold.cast {m n} (eq : m = n) (w : Sequence n) (z : Fold (fun i => w (Fin.cast eq i))) :
    Fold w := by subst n; exact z

private def Fold.cat {w : Sequence (m+n)}
    (a : Fold (fun i => w (Fin.castAdd n i))) (b : Fold (fun j => w (Fin.natAdd m j))) :
    Fold w where
  target := a.target.appendConsecutive b.target
  wc := (SecondaryStructure.structureCompatible_appendConsecutive_iff _ _ _).mpr ⟨a.wc,b.wc⟩
  dots := by
    refine Fin.addCases (fun i hi => a.dots i ?_) (fun j hj => b.dots j ?_)
    · exact fun h => hi ((SecondaryStructure.positionPaired_appendConsecutive_left_iff _ _ _).mpr h)
    · exact fun h => hj ((SecondaryStructure.positionPaired_appendConsecutive_right_iff _ _ _).mpr h)

private def Fold.pair {w : Sequence (n+2)} (cp : Compatible (w (Arc.outer n).left) (w (Arc.outer n).right))
    (z : Fold (fun i => w (Fin.interiorOrderEmbedding n i))) : Fold w where
  target := z.target.wrapOuter
  wc := (SecondaryStructure.structureCompatible_wrapOuter_iff _ _).mpr ⟨cp,z.wc⟩
  dots := by
    intro i hi
    have left : i.val ≠ 0 := by
      intro eq
      exact hi ⟨_,SecondaryStructure.outer_mem_wrapOuter _,Or.inl (Fin.ext eq)⟩
    have right : i.val ≠ n+1 := by
      intro eq
      exact hi ⟨_,SecondaryStructure.outer_mem_wrapOuter _,Or.inr (Fin.ext eq)⟩
    let j : Fin n := ⟨i.val-1,by omega⟩
    have eq : Fin.interiorOrderEmbedding n j = i := Fin.ext (by simp [j]; omega)
    rw [← eq] at hi ⊢
    exact z.dots j (fun h => hi ((SecondaryStructure.positionPaired_wrapOuter_interior_iff _ _).mpr h))

private def emptyFold : Fold (letters []) :=
  ⟨SecondaryStructure.empty _,fun _ ha => False.elim (Finset.notMem_empty _ ha),fun i => Fin.elim0 i⟩

private def dotFold (s : Site) (cs : s.base = .C) : Fold (letters [s]) :=
  ⟨SecondaryStructure.empty _,fun _ ha => False.elim (Finset.notMem_empty _ ha),
   fun i _ => by have eq : i = 0 := Fin.ext (by change i.val = 0; have := i.isLt; change i.val < 1 at this; omega); subst i; exact cs⟩

private def catFold {xs ys} (a : Fold (letters xs)) (b : Fold (letters ys)) :
    Fold (letters (xs ++ ys)) := by
  let eq : xs.length + ys.length = (xs ++ ys).length := (List.length_append ..).symm
  apply Fold.cast eq
  apply Fold.cat
  · convert a using 1
    funext i
    exact congrArg Site.base (List.getElem_append_left i.isLt)
  · convert b using 1
    funext i
    simp [letters, List.get_eq_getElem, List.getElem_append_right]

private def wrapFold {xs} (a b : Site) (cp : Compatible a.base b.base) (z : Fold (letters xs)) :
    Fold (letters (a :: (xs ++ [b]))) := by
  let eq : xs.length+2 = (a :: (xs ++ [b])).length := by simp
  apply Fold.cast eq
  apply Fold.pair
  · simpa [letters, List.get_eq_getElem, Arc.outer] using cp
  · convert z using 1
    funext i
    change (xs ++ [b])[i.val].base = (xs.get i).base
    rw [List.getElem_append_left i.isLt]
    rfl

def Side.fold (up : Bool) (x : Nat) (h : Int) (s : Side) : Fold (letters (s.render up x h)) := by
  induction s generalizing h with
  | nil => exact emptyFold
  | dot => exact dotFold _ rfl
  | cat a b ia ib => exact catFold (ia _) (ib _)
  | wrap d a ih => exact wrapFold _ _ (compatible_comp _) (ih _)

def Gap.fold {p v} (g : Gap p v) : Fold (letters g.render) := by
  induction g with
  | nil => exact emptyFold
  | dot _ t ih => exact catFold (xs := [_]) (dotFold _ rfl) ih
  | side guard up body tail ih => exact catFold ((Side.wrap .axial body).fold _ _ _) ih

private def sameWord {xs ys : List Site} (h : xs = ys) (z : Fold (letters xs)) : Fold (letters ys) :=
  h ▸ z

def Spine.fold {p v} (s : Spine p v) : Fold (letters s.word) := by
  induction s with
  | tip f r => exact sameWord (by simp [word,rows]) (catFold f.fold r.fold)
  | edge v hv flat rise f r t ih =>
    let a := atom (2*v+1) (vertex p v) (go flat)
    let b := atom (2*v+1) (vertex p (v+1)) (Nucleotide.comp (go flat))
    have z := catFold (catFold f.fold (wrapFold a b (compatible_comp _) ih)) r.fold
    exact sameWord (by simp [word,rows,List.append_assoc,a,b]) z

theorem FaceGaps.target_path (z : FaceGaps) (protect : Protected z)
    (e : Nat) (bound : e < z.length) (touches : z.branch e || z.branch (e+1)) :
    ∃ (g c : Fin (z.spine protect).word.length),
      ((z.spine protect).word.get g).coord = 2*e+1 ∧
      ((z.spine protect).word.get c).coord = 2*e+1 ∧
      (z.spine protect).rows.1.length ≤ g.val ∧ c.val < (z.spine protect).rows.1.length ∧
      PositionPartner (z.spine protect).fold.target g c ∧
      ∀ R : SecondaryStructure (z.spine protect).word.length,
        Normal (letters (z.spine protect).word) R → PositionPartner R g c := by
  let s := z.spine protect
  obtain ⟨g,c,ge,ce,gr,cf,force⟩ :=
    z.force_horizontal protect s.fold.target s.fold.normal s.fold.dots e bound touches
  exact ⟨g,c,ge,ce,gr,cf,force _ s.fold.normal,force⟩

/-- A legal competitor reaching the constructed target under either scoring
rule is normal. This also covers a target with zero pairs. -/
theorem Fold.competitive {w : Sequence n} (z : Fold w) (R : SecondaryStructure n) (hr : legal w R)
    (tie : z.target.arcs.card ≤ R.arcs.card ∨ score w z.target ≤ score w R) : Normal w R := by
  apply (saturated_iff z.normal hr).mp
  rcases tie with h | h
  · exact h
  · have full : score w z.target = 2*z.target.arcs.card := by
      unfold score
      rw [Finset.sum_congr rfl z.normal.1]
      simp [Nat.mul_comm]
    have upper : score w R ≤ 2*R.arcs.card := by
      calc
        _ ≤ ∑ _a ∈ R.arcs, 2 := Finset.sum_le_sum (fun a _ => by
          unfold edge; cases w a.left <;> cases w a.right <;> decide)
        _ = _ := by simp [Nat.mul_comm]
    omega

/-- The edgeless face, with any number of dots including zero, is designed
by the constant C word in both score models. -/
theorem edgeless {n} (T : SecondaryStructure n) (empty : T.arcs = ∅) :
    SixPair.Designs (fun _ => .C) T ∧ WeightedGap.Designs (fun _ => .C) T := by
  have norm : Normal (fun _ => .C) T :=
    ⟨fun a ha => (Finset.notMem_empty a (empty ▸ ha)).elim,fun _ _ => rfl⟩
  have h : SixPair.Designs (fun _ => .C) T := by
    constructor
    · exact fun a ha => (Finset.notMem_empty a (empty ▸ ha)).elim
    · intro R legal different
      exfalso
      apply different
      apply SecondaryStructure.ext
      rw [empty]
      apply Finset.eq_empty_iff_forall_notMem.mpr
      exact fun a ha => (by decide : ¬ 0 < weight .C .C) (legal a ha)
  exact ⟨h,(normal_models norm).mp h⟩

#print axioms edgeless
#print axioms FaceGaps.target_path
end
end SixPair.Contour
