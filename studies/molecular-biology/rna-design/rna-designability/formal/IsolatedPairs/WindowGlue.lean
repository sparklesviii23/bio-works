import IsolatedPairs.RepeatTarget
import IsolatedPairs.ChainPeriod
open RNA IsolatedGap
namespace WindowGlue

/-- A target is a gap gluing if the mapped arcs are present and each
remaining arc has all image sites strictly on the same side. -/
theorem assemble (T : SecondaryStructure n) (S : SecondaryStructure m) (e : Fin m ↪o Fin n)
    (sub : (S.mapOrderEmbedding e).arcs ⊆ T.arcs)
    (rest : ∀ a ∈ T.arcs, a ∉ (S.mapOrderEmbedding e).arcs →
      (∀ j, a.left < e j ∧ e j < a.right) ∨ (∀ j, e j < a.left ∨ a.right < e j)) :
    ∃ F : SecondaryStructure n, ∃ g : GapCondition e F, T = glue e F g S := by
  let F : SecondaryStructure n :=
    ⟨T.arcs \ (S.mapOrderEmbedding e).arcs,
     fun {_} ha {_} hb => T.isPartialMatching (Finset.mem_sdiff.mp ha).1 (Finset.mem_sdiff.mp hb).1,
     fun {_} ha {_} hb => T.isNoncrossing (Finset.mem_sdiff.mp ha).1 (Finset.mem_sdiff.mp hb).1⟩
  have g : GapCondition e F := fun a ha =>
    rest a (Finset.mem_sdiff.mp ha).1 (Finset.mem_sdiff.mp ha).2
  refine ⟨F,g,SecondaryStructure.ext ?_⟩
  change T.arcs = _ ∪ (T.arcs \ (S.mapOrderEmbedding e).arcs)
  ext a
  simp only [Finset.mem_union, Finset.mem_sdiff]
  by_cases h : a ∈ (S.mapOrderEmbedding e).arcs <;> aesop

def coords (S : SecondaryStructure m) : Finset (Nat × Nat) :=
  S.arcs.image fun a => (a.left.val,a.right.val)

theorem mapped (S : SecondaryStructure m) (e : Fin m ↪o Fin n) (pos : Nat → Nat)
    (val : ∀ u, (e u).val = pos u.val) (a : Arc n) :
    a ∈ (S.mapOrderEmbedding e).arcs ↔
      (a.left.val,a.right.val) ∈ (coords S).image (fun p => (pos p.1,pos p.2)) := by
  rw [SecondaryStructure.mem_mapOrderEmbedding_iff]
  constructor
  · rintro ⟨b,hb,rfl⟩
    exact Finset.mem_image.mpr ⟨_,Finset.mem_image.mpr ⟨b,hb,rfl⟩,by simp [val]⟩
  · intro h
    obtain ⟨p,hp,eq⟩ := Finset.mem_image.mp h
    obtain ⟨b,hb,rfl⟩ := Finset.mem_image.mp hp
    exact ⟨b,hb,Arc.ext (Fin.ext ((val _).trans (congrArg Prod.fst eq)))
      (Fin.ext ((val _).trans (congrArg Prod.snd eq)))⟩
end WindowGlue
