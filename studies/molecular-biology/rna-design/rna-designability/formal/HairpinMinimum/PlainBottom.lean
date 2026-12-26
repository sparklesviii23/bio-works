import HairpinMinimum.PlainBottomAU
import HairpinMinimum.TopGeometry
namespace RNA.Hairpin.Locality.BottomRun
open Forest Forest.BandControl Hybrid

theorem plain_bottom_unique {d} (hd : 0 < d) {T : SecondaryStructure (7*d+11)}
    (old : MarkedUnique 1 (chainMask d) (word d) T) (sz : pairCount T = 2*d+3) :
    UniqueAt 1 (plainWord d) T := by
  rw [equal_size_test (by omega)]
  have cp (a) (ha : a ∈ T.arcs) : Compatible (plainWord d a.left) (plainWord d a.right) := by
    have op := old.1.2 a ha
    simpa [plainWord,fillU,op.1,op.2] using old.1.1.2 a ha
  refine ⟨⟨old.1.1.1,cp⟩,fun S legal score => ?_⟩
  have keep := bottom_cg hd old sz legal score
  have nest (i) : ∃ a ∈ S.arcs, a.left.val = leftC d i ∧ a.right.val = rightG d i := by
    obtain ⟨a,ha,l,r⟩ := nested_CG d hd T old.1 sz i
    refine ⟨a,(keep a ?_).mpr ha,l,r⟩
    rintro ⟨p,hp,w⟩
    have pos := old_A_sites _ _ (plain_A.mp w)
    have bound : i.val < d+1 := i.isLt
    rcases hp with e|e <;> subst p <;> rcases pos with z|⟨k,hk,z⟩ <;>
      unfold leftC at l <;> unfold rightG at r <;> split at l <;> split at r <;> omega
  have equal := score.trans sz
  have extT := outer_AU d hd T old.1 sz
  have extS := plain_outer d hd S legal equal nest
  apply SecondaryStructure.ext
  symm
  apply Finset.eq_of_subset_of_card_le _ score.le
  intro t ht
  by_cases use : usesA (plainWord d) t
  · obtain ⟨p,hp,w⟩ := use
    have same {x y : Nat} (px : p.val = x)
        (tt : ∃ a ∈ T.arcs, a.left.val = x ∧ a.right.val = y)
        (ss : ∃ a ∈ S.arcs, a.left.val = x ∧ a.right.val = y) : t ∈ S.arcs := by
      obtain ⟨a,ha,l,r⟩ := tt
      obtain ⟨b,hb,l',r'⟩ := ss
      have ta := T.isPartialMatching ht ha ⟨p,hp,.inl (Fin.ext (px.trans l.symm))⟩
      have ab := Arc.ext (Fin.ext (l.trans l'.symm)) (Fin.ext (r.trans r'.symm))
      rwa [ta,ab]
    rcases old_A_sites _ _ (plain_A.mp w) with z|⟨k,hk,z⟩
    · exact same z extT.1 extS.1
    by_cases zero : k = 0
    · subst k
      exact same z extT.2 extS.2
    exact same z (middle_AU d hd T old.1 sz k hk (by omega))
      (plain_middle d hd S legal equal nest k hk (by omega))
  · exact (keep t use).mpr ht

/-- Plain design uses the geometry of the forest and leaves every site
available, including positions marked x in the forest representation. -/
def Ordinary (θ : Nat) (f : Forest) := ∃ w, UniqueAt θ w f.target

private theorem transport_plain {n m θ} (h : n = m) (A : Fin n → Bool) (T : SecondaryStructure n)
    (openT : ∀ a ∈ T.arcs, OpenEnds A a) (w : Sequence m)
    (test : ∀ U : SecondaryStructure m, geometry U = geometry T →
      (∀ a ∈ U.arcs, OpenEnds (fun i => A (Fin.cast h.symm i)) a) → UniqueAt θ w U) :
    ∃ v, UniqueAt θ v T := by subst m; exact ⟨w,test T rfl openT⟩

theorem ordinary_bottom (d) (hd : 0 < d) : Ordinary 1 (chain d) := by
  apply transport_plain (chain_length d) _ _ (target_open _) (plainWord d)
  intro U geom op
  have sz : pairCount U = 2*d+3 := by rw [← geom_card,geom,geom_card,target_size]
  apply plain_bottom_unique hd _ sz
  rw [target_geometry] at geom
  have admiss (a) (ha : a ∈ U.arcs) := by
    have mem : (a.left.val,a.right.val) ∈ geometry U := Finset.mem_image_of_mem _ ha
    rw [geom,List.mem_toFinset] at mem
    exact target_letters hd mem
  refine ⟨⟨⟨fun a h => (admiss a h).1,fun a h => (admiss a h).2⟩,op⟩,?_⟩
  intro S hs ne
  have le := score_bound d S hs.1
  by_contra! ge
  exact ne (geometry_injective ((full_geometry hd hs (by omega)).trans geom.symm))

theorem ordinary_top (d) : Ordinary 1 (topChain d) := by
  apply transport_plain (Height.top_length d) _ _ (target_open _) (Height.word d)
  exact fun U geom _ => Height.top_unique d U (geom.trans (target_geometry _))

#print axioms ordinary_bottom
#print axioms ordinary_top
end RNA.Hairpin.Locality.BottomRun
