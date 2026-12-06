import IsolatedPairs.WalkMatching
open RNA RegularFold WalkMatching
namespace WalkBalance

/-- Apply the fold bound to the compatible target itself. At zero excess
score its disagreement bit vanishes, hence all its marks are certified. -/
theorem designs {G : List (Edge q)} (W : Walk G n) (e : Fin m ↪o Fin n)
    (w : Sequence m) (T : SecondaryStructure m)
    (compatible : ∀ a : Arc m, Compatible (w a.left) (w a.right) →
      fits (W.edge (e a.left)) (W.edge (e a.right)))
    (targetFits : StructureCompatible w T)
    (balance : s * (pairCount T : Int) + W.prefixCharge n - W.prefixCharge 0 = 0)
    (positive : 0 < s)
    (cap : ∀ {v : V}, Fold G s (W.vertex 0) (W.vertex n) v → v.1 < 0 ∨ v = (0,false)) :
    UniqueDesigns w T := by
  let U := T.mapOrderEmbedding e
  have fit (a) (ha : a ∈ U.arcs) : fits (W.edge a.left) (W.edge a.right) := by
    obtain ⟨b,hb,rfl⟩ := (SecondaryStructure.mem_mapOrderEmbedding_iff e T a).mp ha
    exact compatible b (targetFits b hb)
  obtain ⟨b,fold,marks⟩ := realizes (s := s) W U fit n (by omega) 0 (by omega)
    U.arcs (fun _ h => h) (fun a _ => ⟨Nat.zero_le _,a.right.isLt⟩)
  have size : U.arcs.card = pairCount T := SecondaryStructure.pairCount_mapOrderEmbedding e T
  have bound := cap fold
  simp only [size,balance,Int.lt_irrefl,false_or] at bound
  obtain ⟨arcs,dots⟩ := marks (congrArg Prod.snd bound)
  exact WalkMatching.designs W e w T compatible targetFits arcs
    (fun i h => dots i (Nat.zero_le _) i.isLt h) balance positive cap

#print axioms designs
end WalkBalance
