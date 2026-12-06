import HairpinMinimum.SpanDesign
import RNA.Motifs
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Tactic.FinCases
namespace RNA.Hairpin

/-- If every arc meets a listed position, any matching of the list's length
can be indexed bijectively by those positions, respecting incidence. -/
theorem index_by_positions {n k : Nat} (S : SecondaryStructure n) (p : Fin k → Fin n)
    (cover : ∀ a ∈ S.arcs, ∃ i, a.Incident (p i)) (size : pairCount S = k) :
    ∃ e : Fin k ≃ ↥S.arcs, ∀ i, (e i).val.Incident (p i) := by
  classical
  choose f hf using fun a : ↥S.arcs => cover a.val a.property
  have inj : Function.Injective f := by
    intro a b hab
    apply Subtype.ext
    exact S.isPartialMatching a.property b.property ⟨_,hf a,hab.symm ▸ hf b⟩
  have bij := (Fintype.bijective_iff_injective_and_card f).mpr
    ⟨inj, by rw [Fintype.card_coe, Fintype.card_fin]; exact size⟩
  let e := Equiv.ofBijective f bij
  refine ⟨e.symm,fun i => ?_⟩
  have h := hf (e.symm i)
  change (e.symm i).val.Incident (p (e (e.symm i))) at h
  simpa using h

/-- For targets with as many pairs as listed positions, test uniqueness
on competitors indexed by those positions. No geometric assumption on the
target or on the positions is needed beyond the explicit covering condition. -/
theorem unique_iff_indexed {n k θ} {T : SecondaryStructure n} {w : Sequence n}
    (p : Fin k → Fin n) (hk : 0 < k) (sz : pairCount T = k)
    (cover : ∀ S, AdmissibleWord θ w S → ∀ a ∈ S.arcs, ∃ i, a.Incident (p i)) :
    UniqueAt θ w T ↔ AdmissibleWord θ w T ∧
      ∀ S, AdmissibleWord θ w S → ∀ e : Fin k ≃ ↥S.arcs,
        (∀ i, (e i).val.Incident (p i)) → S = T := by
  rw [equal_size_test (sz.symm ▸ hk)]
  constructor
  · rintro ⟨ht,test⟩
    refine ⟨ht,fun S hs e _ => test S hs ?_⟩
    have card := Fintype.card_congr e
    rw [Fintype.card_fin,Fintype.card_coe] at card
    exact card.symm.trans sz.symm
  · rintro ⟨ht,test⟩
    refine ⟨ht,fun S hs he => ?_⟩
    obtain ⟨e,hi⟩ := index_by_positions S p (cover S hs) (he.trans sz)
    exact test S hs e hi

namespace MarkedFace
abbrev len (q : Nat) := 3*q+7

def word (q : Nat) (i : Fin (len q)) : Nucleotide :=
  if i.val = q+1 ∨ i.val = 2*q+3 ∨ i.val = 2*q+4 then .U
  else if i.val = 2*q+2 ∨ i.val = 3*q+6 then .C else .A

private def one (q : Nat) : Arc (len q) := ⟨⟨0,by unfold len; omega⟩,
  ⟨q+1,by unfold len; omega⟩,by change 0 < q+1; omega⟩
private def two (q : Nat) : Arc (len q) := ⟨⟨q+2,by unfold len; omega⟩,
  ⟨2*q+3,by unfold len; omega⟩,by change q+2 < 2*q+3; omega⟩
private def three (q : Nat) : Arc (len q) := ⟨⟨2*q+4,by unfold len; omega⟩,
  ⟨3*q+5,by unfold len; omega⟩,by change 2*q+4 < 3*q+5; omega⟩

private def arcs (q : Nat) : Finset (Arc (len q)) := {one q,two q,three q}

private theorem separate_of_gap {n} {a b : Arc n} (gap : a.right < b.left) :
    ¬ a.ShareEndpoint b ∧ ¬ a.Crosses b := by
  have ha := a.ordered
  have hb := b.ordered
  constructor
  · rintro ⟨p,h1,h2⟩
    rcases h1 with rfl | rfl <;> rcases h2 with h | h <;> simp only [Fin.lt_def, Fin.ext_iff] at * <;> omega
  · unfold Arc.Crosses
    simp only [Fin.lt_def] at *
    omega

def target (q : Nat) : SecondaryStructure (len q) := by
  have ab := @separate_of_gap _ (one q) (two q) (by change q+1 < q+2; omega)
  have ac := @separate_of_gap _ (one q) (three q) (by change q+1 < 2*q+4; omega)
  have bc := @separate_of_gap _ (two q) (three q) (by change 2*q+3 < 2*q+4; omega)
  refine ⟨arcs q, ?_, ?_⟩
  · intro a ha b hb hit
    simp only [arcs, Finset.mem_insert, Finset.mem_singleton] at ha hb
    rcases ha with rfl | rfl | rfl <;> rcases hb with rfl | rfl | rfl <;>
      first | rfl | exact False.elim (ab.1 hit) | exact False.elim (ac.1 hit) |
      exact False.elim (bc.1 hit) | exact False.elim (ab.1 (Arc.shareEndpoint_symm.mp hit)) |
      exact False.elim (ac.1 (Arc.shareEndpoint_symm.mp hit)) |
      exact False.elim (bc.1 (Arc.shareEndpoint_symm.mp hit))
  · intro a ha b hb hit
    simp only [arcs, Finset.mem_insert, Finset.mem_singleton] at ha hb
    rcases ha with rfl | rfl | rfl <;> rcases hb with rfl | rfl | rfl <;>
      first | exact Arc.not_crosses_self _ hit | exact ab.2 hit | exact ac.2 hit | exact bc.2 hit |
      exact ab.2 (Arc.crosses_symm.mp hit) | exact ac.2 (Arc.crosses_symm.mp hit) |
      exact bc.2 (Arc.crosses_symm.mp hit)

private theorem size (q : Nat) : pairCount (target q) = 3 := by
  have ne {a b : Arc (len q)} (h : a.left.val ≠ b.left.val) : a ≠ b := fun e => h (e ▸ rfl)
  have ab : one q ≠ two q := ne (by change 0 ≠ q+2; omega)
  have ac : one q ≠ three q := ne (by change 0 ≠ 2*q+4; omega)
  have bc : two q ≠ three q := ne (by change q+2 ≠ 2*q+4; omega)
  simp [pairCount,target,arcs,ab,ac,bc]

private theorem admissible {q : Nat} (hq : 0 < q) : AdmissibleWord q (word q) (target q) := by
  constructor <;> intro a ha <;>
    change a ∈ arcs q at ha <;>
    simp only [arcs, Finset.mem_insert, Finset.mem_singleton] at ha <;>
    rcases ha with rfl | rfl | rfl
  all_goals simp (disch := omega) [one,two,three,word,Compatible,Nucleotide.comp] <;> try omega
  all_goals split_ifs <;> first | rfl | omega

private def uPos (q i : Nat) := i = q+1 ∨ i = 2*q+3 ∨ i = 2*q+4
private def aPos (q i : Nat) :=
  ¬ uPos q i ∧ i ≠ 2*q+2 ∧ i < 3*q+6

private theorem colors {q} {a : Arc (len q)} (hc : Compatible (word q a.left) (word q a.right)) :
    (uPos q a.left.val ∧ aPos q a.right.val) ∨ (aPos q a.left.val ∧ uPos q a.right.val) := by
  have hl := a.left.isLt
  have hr := a.right.isLt
  unfold len at hl hr
  unfold word Compatible at hc
  unfold uPos aPos
  split_ifs at hc <;> simp [Nucleotide.comp] at hc <;> unfold uPos <;> omega

private def positions (q : Nat) : Fin 3 → Fin (len q) :=
  fun i => if i.val = 0 then (one q).right else if i.val = 1 then (two q).right else (three q).left

private theorem listed {q} {i : Fin (len q)} (h : uPos q i.val) : ∃ k, positions q k = i := by
  rcases h with h | h | h
  · exact ⟨0, Fin.ext h.symm⟩
  · exact ⟨1, Fin.ext h.symm⟩
  · exact ⟨2, Fin.ext h.symm⟩

private def AtAnchor (q u : Nat) (a : Arc (len q)) :=
  (a.left.val = u ∧ aPos q a.right.val) ∨ (a.right.val = u ∧ aPos q a.left.val)

private theorem atAnchor {q} {a : Arc (len q)} {p : Fin (len q)}
    (hu : uPos q p.val) (inc : a.Incident p) (hc : Compatible (word q a.left) (word q a.right)) :
    AtAnchor q p.val a := by
  have h := colors hc
  rcases inc with rfl | rfl <;> rcases h with ⟨hl,hr⟩ | ⟨hl,hr⟩
  · exact Or.inl ⟨rfl,hr⟩
  · exact (hl.1 hu).elim
  · exact (hr.1 hu).elim
  · exact Or.inr ⟨rfl,hl⟩

private def Apart {n} (a b : Arc n) :=
  a.right.val < b.left.val ∨ b.right.val < a.left.val ∨
    (a.left.val < b.left.val ∧ b.right.val < a.right.val) ∨
    (b.left.val < a.left.val ∧ a.right.val < b.right.val)

private theorem apart {n} {S : SecondaryStructure n} {a b : Arc n}
    (ha : a ∈ S.arcs) (hb : b ∈ S.arcs) (ne : a ≠ b) : Apart a b := by
  have nc := S.isNoncrossing ha hb
  have dis (i) (hi : a.Incident i) (hj : b.Incident i) :=
    ne (S.isPartialMatching ha hb ⟨i,hi,hj⟩)
  have ll : a.left ≠ b.left := fun e => dis _ a.incident_left (.inl e)
  have lr : a.left ≠ b.right := fun e => dis _ a.incident_left (.inr e)
  have rl : a.right ≠ b.left := fun e => dis _ a.incident_right (.inl e)
  have rr : a.right ≠ b.right := fun e => dis _ a.incident_right (.inr e)
  have oa := a.ordered
  have ob := b.ordered
  simp only [Arc.Crosses, Fin.lt_def] at nc oa ob
  unfold Apart
  omega

set_option maxHeartbeats 1200000 in
private theorem forced {q : Nat} (hq : 0 < q) (a b c : Arc (len q))
    (ha : AtAnchor q (q+1) a) (hb : AtAnchor q (2*q+3) b) (hc : AtAnchor q (2*q+4) c)
    (sa : a.left.val + q < a.right.val) (sb : b.left.val + q < b.right.val)
    (sc : c.left.val + q < c.right.val)
    (ab : Apart a b) (ac : Apart a c) (bc : Apart b c) :
    a = one q ∧ b = two q ∧ c = three q := by
  suffices vals : a.left.val = 0 ∧ a.right.val = q+1 ∧
      b.left.val = q+2 ∧ b.right.val = 2*q+3 ∧ c.left.val = 2*q+4 ∧ c.right.val = 3*q+5 from
    ⟨Arc.ext (Fin.ext vals.1) (Fin.ext vals.2.1),
     Arc.ext (Fin.ext vals.2.2.1) (Fin.ext vals.2.2.2.1),
     Arc.ext (Fin.ext vals.2.2.2.2.1) (Fin.ext vals.2.2.2.2.2)⟩
  unfold AtAnchor aPos uPos at ha hb hc
  unfold Apart at ab ac bc
  rcases ha with ⟨_,_⟩ | ⟨_,_⟩ <;> rcases hb with ⟨_,_⟩ | ⟨_,_⟩ <;>
    rcases hc with ⟨_,_⟩ | ⟨_,_⟩ <;> omega

theorem unique_marked_face {q : Nat} (hq : 0 < q) : UniqueAt q (word q) (target q) := by
  have cover (S : SecondaryStructure (len q)) (hs : AdmissibleWord q (word q) S)
      (a) (ha : a ∈ S.arcs) : ∃ i, a.Incident (positions q i) := by
    rcases colors (hs.2 a ha) with ⟨hl,_⟩ | ⟨_,hr⟩
    · obtain ⟨i,h⟩ := listed hl
      exact ⟨i,Or.inl h⟩
    · obtain ⟨i,h⟩ := listed hr
      exact ⟨i,Or.inr h⟩
  apply (unique_iff_indexed (positions q) (by decide) (size q) cover).mpr
  refine ⟨admissible hq,?_⟩
  intro S hs e hi
  have he := Fintype.card_congr e
  rw [Fintype.card_fin,Fintype.card_coe] at he
  let a (i : Fin 3) := (e i).val
  have mem (i) : a i ∈ S.arcs := (e i).property
  have dist {i j} (h : i ≠ j) : a i ≠ a j := fun eq => h (e.injective (Subtype.ext eq))
  have anc (i) (h : uPos q (positions q i).val) :=
    atAnchor h (hi i) (hs.2 _ (mem i))
  obtain ⟨h0,h1,h2⟩ := forced hq (a 0) (a 1) (a 2)
    (anc 0 (.inl rfl)) (anc 1 (.inr (.inl rfl))) (anc 2 (.inr (.inr rfl)))
    (hs.1 _ (mem 0)) (hs.1 _ (mem 1)) (hs.1 _ (mem 2))
    (apart (mem 0) (mem 1) (dist (by decide)))
    (apart (mem 0) (mem 2) (dist (by decide)))
    (apart (mem 1) (mem 2) (dist (by decide)))
  apply SecondaryStructure.ext
  apply Finset.eq_of_subset_of_card_le _ (by change pairCount (target q) ≤ pairCount S; rw [size]; exact he.le)
  intro x hx
  obtain ⟨i,eq⟩ := e.surjective ⟨x,hx⟩
  have hx' : a i = x := congrArg Subtype.val eq
  subst x
  change a i ∈ arcs q
  fin_cases i <;> simp [arcs,h0,h1,h2]

theorem has_marked_face (q : Nat) : HasM3Dot (target q) := by
  let last : Fin (len q) := ⟨3*q+6, by unfold len; omega⟩
  have geometry (a : Arc (len q)) (ha : a ∈ (target q).arcs) :
      a.left.val + q + 1 = a.right.val ∧ a.right.val < last.val := by
    change a ∈ arcs q at ha
    simp only [arcs,Finset.mem_insert,Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl <;> simp [one,two,three,last] <;> omega
  have unpaired : ¬ (target q).positionPaired last := by
    rintro ⟨a,ha,hit⟩
    have h := (geometry a ha).2
    have bound : a.left.val < a.right.val := a.ordered
    rcases hit with e | e <;> have := congrArg Fin.val e <;> omega
  refine ⟨none, ?_, ?_⟩
  · let u : UnpairedPosition (target q) := ⟨last,unpaired⟩
    refine ⟨u,Finset.mem_filter.mpr ⟨Finset.mem_univ _,(parent_eq_root_iff _ _).mpr ?_⟩⟩
    intro b hab
    have h := (geometry b.val b.property).2
    exact (not_lt_of_ge h.le) hab.2
  · have allRoot : pairedChildren (target q) none = Finset.univ := by
      apply Finset.eq_univ_of_forall
      intro a
      apply Finset.mem_filter.mpr
      refine ⟨Finset.mem_univ _, (parent_eq_root_iff _ _).mpr ?_⟩
      intro b hab
      obtain ⟨hl,hr⟩ := hab
      have ha := (geometry a.val a.property).1
      have hb := (geometry b.val b.property).1
      simp only [Fin.lt_def] at hl hr
      omega
    change 2 < (pairedChildren (target q) none).card
    rw [allRoot,Finset.card_univ,Fintype.card_coe]
    change 2 < pairCount (target q)
    rw [size]
    decide

theorem stricter_span_fails (q : Nat) : ¬ SpanValid (q+1) (target q) := by
  intro valid
  have bad := valid (one q) (show one q ∈ arcs q by simp [arcs])
  change 0 + (q+1) < q+1 at bad
  omega

example : ¬ StructureCompatible (word 0) (target 0) := by
  intro h
  have bad := h (two 0) (show two 0 ∈ arcs 0 by simp [arcs])
  exact (by decide : ¬ Compatible (word 0 (two 0).left) (word 0 (two 0).right)) bad

#print axioms unique_iff_indexed
#print axioms has_marked_face
#print axioms index_by_positions
#print axioms unique_marked_face
end MarkedFace
end RNA.Hairpin
