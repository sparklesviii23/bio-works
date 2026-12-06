import BalancedDesign.PrunedExchange
import RNA.StructureTransport
namespace RNA.IsolatedPairs
open Finset
variable {n : Nat}

private def inside (e : Arc n) (i : Fin n) : Prop := e.left < i ∧ i < e.right

/-- Two unpaired positions are on the same face exactly when every target
    chord has them on the same side. This definition also covers the exterior. -/
def SameDotFace (T : SecondaryStructure n) (i j : Fin n) : Prop :=
  ∀ e ∈ T.arcs, inside e i ↔ inside e j

private def chord (i j : Fin n) (h : i ≠ j) : Arc n :=
  if hlt : i < j then ⟨i,j,hlt⟩ else ⟨j,i,lt_of_le_of_ne (le_of_not_gt hlt) h.symm⟩

private theorem chord_incident {i j q : Fin n} {h : i ≠ j} :
    (chord i j h).Incident q ↔ q = i ∨ q = j := by
  unfold chord Arc.Incident
  split <;> simp [or_comm]

private theorem chord_compatible {w : Sequence n} {i j : Fin n} {h : i ≠ j}
    (hc : Compatible (w i) (w j)) :
    Compatible (w (chord i j h).left) (w (chord i j h).right) := by
  unfold chord
  split
  · exact hc
  · exact compatible_symm hc

private theorem no_cross {e : Arc n} {i j : Fin n} {h : i ≠ j}
    (same : inside e i ↔ inside e j) : ¬ e.Crosses (chord i j h) := by
  unfold inside at same
  unfold chord Arc.Crosses
  split <;> dsimp <;> omega

private def singletonFold (a : Arc n) : SecondaryStructure n where
  arcs := {a}
  isPartialMatching := by intro b hb c hc _; simp_all
  isNoncrossing := by intro b hb c hc; simp_all

private theorem forbidden_small_chord {T : SecondaryStructure n} {w : Sequence n}
    (hw : UniqueDesigns w T) {i j : Fin n} (h : i ≠ j) (di : ¬ T.positionPaired i)
    {allowed : Finset (Arc n)} (hs : allowed.card ≤ 1)
    (visible : ∀ b ∈ T.arcs, Hits b (chord i j h) → b ∈ allowed) :
    ¬ Compatible (w i) (w j) := by
  classical
  intro hc
  let a := chord i j h
  let R := singletonFold a
  have ha : a ∉ T.arcs := fun hm => di ⟨a,hm,chord_incident.mpr (Or.inl rfl)⟩
  have he : IsExchange T R := by
    refine ⟨⟨a,mem_singleton_self _⟩, ?_, ?_⟩
    · exact disjoint_singleton_left.mpr ha
    · have sub : neighbors T R ⊆ allowed := by
        intro b hb
        obtain ⟨ht,c,hc',hit⟩ := mem_filter.mp hb
        have eq : c = a := mem_singleton.mp hc'
        rw [eq] at hit
        exact visible b ht hit
      exact (card_le_card sub).trans (by simpa [R,singletonFold] using hs)
  apply (uniqueDesigns_iff_no_exchange _ _).mp hw |>.2 R he
  intro c hc'
  have eq : c = a := mem_singleton.mp hc'
  subst c
  exact chord_compatible hc

private def distance (i j : Fin n) : ℕ :=
  if i ≤ j then j.val - i.val else i.val - j.val

private theorem nearest_face_edge {T : SecondaryStructure n} {i : Fin n}
    (ht : T.arcs.Nonempty) (di : ¬ T.positionPaired i) :
    ∃ e ∈ T.arcs, ∀ b ∈ T.arcs, b ≠ e →
      (inside b i ↔ inside b e.left) ∧ (inside b i ↔ inside b e.right) := by
  classical
  let points := univ.filter T.positionPaired
  have mem (q : Fin n) : q ∈ points ↔ T.positionPaired q := by simp [points]
  obtain ⟨a,ha⟩ := ht
  have hp : points.Nonempty := ⟨a.left,(mem _).mpr ⟨a,ha,a.incident_left⟩⟩
  obtain ⟨x,hx,near⟩ := points.exists_min_image (distance i) hp
  obtain ⟨e,he,hend⟩ := (mem x).mp hx
  refine ⟨e,he,?_⟩
  intro b hb hne
  have dis (y : Fin n) (hy : e.Incident y) : ¬ b.Incident y :=
    fun hy' => hne (T.eq_of_mem_of_incident hb he hy' hy)
  have noI : ¬ b.Incident i := fun hi => di ⟨b,hb,hi⟩
  have noX := dis x hend
  have side : inside b i ↔ inside b x := by
    have hl := near b.left ((mem _).mpr ⟨b,hb,b.incident_left⟩)
    have hr := near b.right ((mem _).mpr ⟨b,hb,b.incident_right⟩)
    unfold Arc.Incident at noI noX
    unfold distance at hl hr
    unfold inside
    split_ifs at hl hr <;> omega
  have same : inside b e.left ↔ inside b e.right := by
    have hl := dis _ e.incident_left
    have hr := dis _ e.incident_right
    have nc := T.not_crossing hb he
    have ho := e.ordered
    unfold Arc.Incident at hl hr
    unfold Arc.Crosses at nc
    unfold inside
    omega
  rcases hend with h | h <;> subst x
  · exact ⟨side,side.trans same⟩
  · exact ⟨side.trans same.symm,side⟩

private theorem four_letters {a b x y : Nucleotide} (hab : Compatible a b)
    (hxa : ¬ Compatible x a) (hxb : ¬ Compatible x b)
    (hya : ¬ Compatible y a) (hyb : ¬ Compatible y b)
    (hxy : ¬ Compatible x y) : x = y := by
  subst b
  cases a <;> cases x <;> cases y <;> first | rfl | contradiction

theorem same_face_dots_equal {T : SecondaryStructure n} {w : Sequence n} (hw : UniqueDesigns w T)
    (nonempty : T.arcs.Nonempty) {i j : Fin n} (di : ¬ T.positionPaired i)
    (dj : ¬ T.positionPaired j) (face : SameDotFace T i j) : w i = w j := by
  classical
  by_cases eq : i = j
  · rw [eq]
  obtain ⟨e,he,adj⟩ := nearest_face_edge nonempty di
  have end_excl (d : Fin n) (hd : ¬ T.positionPaired d) (y : Fin n) (hy : e.Incident y)
      (side : ∀ b ∈ T.arcs, b ≠ e → (inside b d ↔ inside b y)) : ¬ Compatible (w d) (w y) := by
    have neq : d ≠ y := fun h => hd ⟨e,he,h ▸ hy⟩
    apply forbidden_small_chord hw neq hd (allowed := {e}) (by simp)
    intro b hb hit
    by_contra hn
    have hne : b ≠ e := fun h => hn (mem_singleton.mpr h)
    rcases hit with ⟨q,hbq,hcq⟩ | cross
    · rcases chord_incident.mp hcq with h | h <;> subst q
      · exact hd ⟨b,hb,hbq⟩
      · exact hne (T.eq_of_mem_of_incident hb he hbq hy)
    · exact no_cross (side b hb hne) cross
  have hxy : ¬ Compatible (w i) (w j) := by
    apply forbidden_small_chord hw eq di (allowed := ∅) (by simp)
    intro b hb hit
    exfalso
    rcases hit with ⟨q,hbq,hcq⟩ | cross
    · rcases chord_incident.mp hcq with h | h <;> subst q
      · exact di ⟨b,hb,hbq⟩
      · exact dj ⟨b,hb,hbq⟩
    · exact no_cross (face b hb) cross
  apply four_letters (hw.1 e he) _ _ _ _ hxy
  · exact end_excl i di _ e.incident_left fun b hb hn => (adj b hb hn).1
  · exact end_excl i di _ e.incident_right fun b hb hn => (adj b hb hn).2
  · exact end_excl j dj _ e.incident_left fun b hb hn => (face b hb).symm.trans (adj b hb hn).1
  · exact end_excl j dj _ e.incident_right fun b hb hn => (face b hb).symm.trans (adj b hb hn).2

/-- Uniqueness restricts along any ordered subsequence retaining all paired positions. -/
theorem uniqueDesigns_restrict_dots {m : Nat} {T : SecondaryStructure n} {w : Sequence n}
    (hw : UniqueDesigns w T) (e : Fin m ↪o Fin n)
    (keep : SecondaryStructure.ArcsInOrderEmbeddingRange e T) :
    UniqueDesigns (fun i => w (e i)) (T.pullbackOrderEmbedding e) := by
  refine ⟨SecondaryStructure.structureCompatible_pullbackOrderEmbedding e T w hw.1, ?_⟩
  intro S hs ne
  have diff : S.mapOrderEmbedding e ≠ T := by
    intro heq
    apply ne
    rw [← heq, SecondaryStructure.pullbackOrderEmbedding_mapOrderEmbedding]
  have lt := hw.2 _ ((SecondaryStructure.structureCompatible_mapOrderEmbedding_iff e S w).mpr hs) diff
  simpa [SecondaryStructure.pairCount_pullbackOrderEmbedding_of_arcsInRange e T keep] using lt

/-- Deleting any one unpaired position preserves the given design on the shorter backbone. -/
theorem uniqueDesigns_delete_dot {T : SecondaryStructure (n+1)} {w : Sequence (n+1)}
    (hw : UniqueDesigns w T) (d : Fin (n+1)) (dot : ¬ T.positionPaired d) :
    UniqueDesigns (fun i => w (d.succAbove i)) (T.pullbackOrderEmbedding d.succAboveOrderEmb) := by
  apply uniqueDesigns_restrict_dots hw d.succAboveOrderEmb
  intro a ha
  have hl : a.left ≠ d := fun h => dot ⟨a,ha,Or.inl h.symm⟩
  have hr : a.right ≠ d := fun h => dot ⟨a,ha,Or.inr h.symm⟩
  obtain ⟨l,hL⟩ := Fin.exists_succAbove_eq hl
  obtain ⟨r,hR⟩ := Fin.exists_succAbove_eq hr
  have order : l < r := d.succAboveOrderEmb.lt_iff_lt.mp (by simpa [hL,hR] using a.ordered)
  exact ⟨⟨l,r,order⟩, Arc.ext hL hR⟩

#print axioms uniqueDesigns_delete_dot
#print axioms same_face_dots_equal
end RNA.IsolatedPairs
