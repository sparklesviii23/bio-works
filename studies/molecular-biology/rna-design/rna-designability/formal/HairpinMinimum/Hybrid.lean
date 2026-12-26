import HairpinMinimum.BottomGeometry
namespace RNA.Hairpin.Locality.Hybrid

def fillU {n} (mask : Fin n → Bool) (v : Sequence n) : Sequence n := fun i =>
  if mask i then .U else v i

def usesA {n} (w : Sequence n) (a : Arc n) := ∃ i, a.Incident i ∧ w i = .A

theorem not_U {n} {w : Sequence n} {a : Arc n} (comp : Compatible (w a.left) (w a.right))
    (no : ¬ usesA w a) {p} (hit : a.Incident p) : w p ≠ .U := by
  intro u
  apply no
  rcases hit with h|h <;> subst p
  · exact ⟨_,a.incident_right,by rw [u] at comp; exact comp⟩
  · refine ⟨_,a.incident_left,?_⟩
    rw [u] at comp
    revert comp
    cases w a.left <;> decide

private theorem same_A {n} {w : Sequence n} {a : Arc n} (comp : Compatible (w a.left) (w a.right))
    {i j} (hi : a.Incident i) (hj : a.Incident j) (wi : w i = .A) (wj : w j = .A) : i = j := by
  rcases hi with rfl|rfl <;> rcases hj with rfl|rfl <;> first | rfl | (rw [wi,wj] at comp; contradiction)

/-- Preserve every rival arc outside the A–U class, and restore every target
A–U arc. When mixed arcs cannot cross, a full-score rival has the same
C–G arcs as the marked target after all formerly blocked sites are filled U. -/
theorem cg_rigidity {n θ} {mask : Fin n → Bool} {v : Sequence n} {T S : SecondaryStructure n}
    (design : MarkedUnique θ mask v T) (legal : AdmissibleWord θ (fillU mask v) S)
    (score : pairCount T ≤ pairCount S)
    (sat : ∀ i, fillU mask v i = .A → ∃ b ∈ T.arcs, b.Incident i)
    (safe : ∀ t ∈ T.arcs, usesA (fillU mask v) t →
      ∀ a ∈ S.arcs, ¬ usesA (fillU mask v) a → ¬ t.Crosses a) :
    ∀ a, ¬ usesA (fillU mask v) a → (a ∈ S.arcs ↔ a ∈ T.arcs) := by
  classical
  let w := fillU mask v
  let P := T.arcs.filter (usesA w)
  let Q := S.arcs.filter (fun a => ¬ usesA w a)
  have oldComp {t} (ht : t ∈ T.arcs) : Compatible (w t.left) (w t.right) := by
    have op := design.1.2 t ht
    simpa [w,fillU,op.1,op.2] using design.1.1.2 t ht
  have separate {t a} (ht : t ∈ P) (ha : a ∈ Q) : ¬ t.ShareEndpoint a := by
    obtain ⟨ht,i,hi,wi⟩ := Finset.mem_filter.mp ht
    obtain ⟨ha,no⟩ := Finset.mem_filter.mp ha
    intro ⟨p,hp,hq⟩
    have na : w p ≠ .A := fun e => no ⟨p,hq,e⟩
    have nu : w p ≠ .U := not_U (legal.2 a ha) no hq
    have cp := oldComp ht
    rcases hi with rfl|rfl <;> rcases hp with rfl|rfl <;>
      first | exact na wi | (rw [wi] at cp; revert cp na nu; cases w t.left <;> cases w t.right <;> decide)
  let H : SecondaryStructure n := {
    arcs := P ∪ Q
    isPartialMatching := by
      intro a ha b hb hit
      rcases Finset.mem_union.mp ha with h|h <;> rcases Finset.mem_union.mp hb with g|g
      · exact T.isPartialMatching (Finset.mem_filter.mp h).1 (Finset.mem_filter.mp g).1 hit
      · exact (separate h g hit).elim
      · obtain ⟨p,hp,hq⟩ := hit
        exact (separate g h ⟨p,hq,hp⟩).elim
      · exact S.isPartialMatching (Finset.mem_filter.mp h).1 (Finset.mem_filter.mp g).1 hit
    isNoncrossing := by
      intro a ha b hb
      rcases Finset.mem_union.mp ha with h|h <;> rcases Finset.mem_union.mp hb with g|g <;>
        obtain ⟨mem,cls⟩ := Finset.mem_filter.mp h <;> obtain ⟨mem',cls'⟩ := Finset.mem_filter.mp g
      · exact T.isNoncrossing mem mem'
      · exact safe _ mem cls _ mem' cls'
      · exact fun cross => safe _ mem' cls' _ mem cls (Arc.crosses_symm.mp cross)
      · exact S.isNoncrossing mem mem' }
  have properties (a) (ha : a ∈ H.arcs) :
      a.left.val + θ < a.right.val ∧ Compatible (v a.left) (v a.right) ∧ OpenEnds mask a := by
    rcases Finset.mem_union.mp ha with h|h <;> obtain ⟨mem,cls⟩ := Finset.mem_filter.mp h
    · exact ⟨design.1.1.1 a mem,design.1.1.2 a mem,design.1.2 a mem⟩
    · have openAt (i) (hi : a.Incident i) : mask i = false := by
        apply Bool.eq_false_iff.mpr
        intro blocked
        exact not_U (legal.2 a mem) cls hi (by simp [fillU,blocked])
      have l := openAt _ a.incident_left
      have r := openAt _ a.incident_right
      exact ⟨legal.1 a mem,by simpa [fillU,l,r] using legal.2 a mem,l,r⟩
  have count : pairCount S ≤ pairCount H := by
    have restore (a : ↥S.arcs) : ∃ b : ↥H.arcs,
        (a.val ∈ Q ∧ b.val = a.val) ∨ (b.val ∈ P ∧ ∃ i, a.val.Incident i ∧ b.val.Incident i ∧ w i = .A) := by
      by_cases use : usesA w a.val
      · obtain ⟨i,hi,wi⟩ := use
        obtain ⟨b,hb,hp⟩ := sat i wi
        have mem : b ∈ P := Finset.mem_filter.mpr ⟨hb,i,hp,wi⟩
        exact ⟨⟨b,Finset.mem_union_left Q mem⟩,.inr ⟨mem,i,hi,hp,wi⟩⟩
      · have mem : a.val ∈ Q := Finset.mem_filter.mpr ⟨a.property,use⟩
        exact ⟨⟨a.val,Finset.mem_union_right P mem⟩,.inl ⟨mem,rfl⟩⟩
    choose f spec using restore
    have inj : Function.Injective f := by
      intro a b eq
      have first := spec a
      rw [eq] at first
      apply Subtype.ext
      rcases first with ⟨ha,e⟩|⟨ha,i,hi,hi',wi⟩ <;>
        rcases spec b with ⟨hb,g⟩|⟨hb,j,hj,hj',wj⟩
      · exact e.symm.trans g
      · exact ((Finset.mem_filter.mp ha).2 (e ▸ (Finset.mem_filter.mp hb).2)).elim
      · exact ((Finset.mem_filter.mp hb).2 (g ▸ (Finset.mem_filter.mp ha).2)).elim
      · have same := same_A (oldComp (Finset.mem_filter.mp ha).1) hi' hj' wi wj
        exact S.isPartialMatching a.property b.property ⟨i,hi,same ▸ hj⟩
    have bound := Fintype.card_le_of_injective f inj
    rw [Fintype.card_coe,Fintype.card_coe] at bound
    exact bound
  have eq : H = T := by
    by_contra ne
    have lt := design.2 H ⟨⟨fun a h => (properties a h).1,fun a h => (properties a h).2.1⟩,
      fun a h => (properties a h).2.2⟩ ne
    omega
  intro a no
  have iff' : a ∈ H.arcs ↔ a ∈ S.arcs := by simp [H,P,Q,w,no]
  simpa only [eq] using iff'.symm

#print axioms cg_rigidity
end RNA.Hairpin.Locality.Hybrid
