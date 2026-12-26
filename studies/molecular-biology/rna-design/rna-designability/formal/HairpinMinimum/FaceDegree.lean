import HairpinMinimum.MarkedCores
import Mathlib.Data.Fintype.Pigeonhole
namespace RNA.Hairpin.Locality
open Finset
variable {n θ : Nat}

private def Apart (a b : Arc n) :=
  a.right < b.left ∨ b.right < a.left ∨
  (a.left < b.left ∧ b.right < a.right) ∨ (b.left < a.left ∧ a.right < b.right)

private theorem free_of_apart {a b : Arc n} (h : Apart a b) :
    ¬ a.ShareEndpoint b ∧ ¬ a.Crosses b := by
  have ha := a.ordered
  have hb := b.ordered
  unfold Apart at h
  constructor
  · rintro ⟨p,hp,hq⟩
    rcases hp with rfl | rfl <;> rcases hq with e | e <;>
      simp only [Fin.lt_def,Fin.ext_iff] at * <;> omega
  · simp only [Arc.Crosses,Fin.lt_def] at *
    omega

/-- All other arcs are disjoint from or strictly inside this exterior child. -/
def Exterior (T : SecondaryStructure n) (a : Arc n) :=
  ∀ c ∈ T.arcs, c ≠ a → c.right < a.left ∨ a.right < c.left ∨
    (a.left < c.left ∧ c.right < a.right)

theorem sibling_swap {T : SecondaryStructure n} {a b : Arc n}
    (ha : a ∈ T.arcs) (hb : b ∈ T.arcs) (ea : Exterior T a) (eb : Exterior T b)
    (gap : a.right.val + θ < b.left.val) {w : Sequence n} (same : w a.left = w b.left)
    {blocked : Fin n → Bool} : ¬ MarkedUnique θ blocked w T := by
  intro d
  have oa : a.left.val < a.right.val := a.ordered
  have ob : b.left.val < b.right.val := b.ordered
  let outer : Arc n := ⟨a.left,b.right,by change a.left.val < b.right.val; omega⟩
  let inner : Arc n := ⟨a.right,b.left,by change a.right.val < b.left.val; omega⟩
  let keep := (T.arcs.erase a).erase b
  have outerInner : Apart outer inner := Or.inr (Or.inr (Or.inl ⟨a.ordered,b.ordered⟩))
  have mixed (c) (hc : c ∈ keep) : Apart c outer ∧ Apart c inner := by
    obtain ⟨nb,hc'⟩ := mem_erase.mp hc
    obtain ⟨na,hm⟩ := mem_erase.mp hc'
    have h1 := ea c hm na
    have h2 := eb c hm nb
    simp only [Apart,outer,inner,Fin.lt_def] at *
    omega
  let R : SecondaryStructure n := {
    arcs := insert outer (insert inner keep)
    isPartialMatching := by
      intro c hc e he hit
      simp only [mem_insert] at hc he
      rcases hc with rfl | rfl | hc <;> rcases he with rfl | rfl | he <;>
        first | rfl | exact ((free_of_apart outerInner).1 hit).elim |
        exact ((free_of_apart outerInner).1 (Arc.shareEndpoint_symm.mp hit)).elim |
        exact ((free_of_apart (mixed _ hc).1).1 hit).elim |
        exact ((free_of_apart (mixed _ hc).2).1 hit).elim |
        exact ((free_of_apart (mixed _ he).1).1 (Arc.shareEndpoint_symm.mp hit)).elim |
        exact ((free_of_apart (mixed _ he).2).1 (Arc.shareEndpoint_symm.mp hit)).elim |
        exact T.isPartialMatching (mem_of_mem_erase (mem_of_mem_erase hc))
          (mem_of_mem_erase (mem_of_mem_erase he)) hit
    isNoncrossing := by
      intro c hc e he hit
      simp only [mem_insert] at hc he
      rcases hc with rfl | rfl | hc <;> rcases he with rfl | rfl | he <;>
        first | exact Arc.not_crosses_self _ hit | exact (free_of_apart outerInner).2 hit |
        exact (free_of_apart outerInner).2 (Arc.crosses_symm.mp hit) |
        exact (free_of_apart (mixed _ hc).1).2 hit | exact (free_of_apart (mixed _ hc).2).2 hit |
        exact (free_of_apart (mixed _ he).1).2 (Arc.crosses_symm.mp hit) |
        exact (free_of_apart (mixed _ he).2).2 (Arc.crosses_symm.mp hit) |
        exact T.isNoncrossing (mem_of_mem_erase (mem_of_mem_erase hc))
          (mem_of_mem_erase (mem_of_mem_erase he)) hit }
  have neBA : b ≠ a := by intro e; subst b; omega
  have outNe : outer ≠ inner := fun e => a.left_ne_right (congrArg Arc.left e)
  have outNot : outer ∉ T.arcs := by
    intro h
    have e := T.isPartialMatching h ha ⟨a.left,.inl rfl,.inl rfl⟩
    have eq := congrArg (fun x : Arc n => x.right.val) e
    change b.right.val = a.right.val at eq
    omega
  have inNot : inner ∉ keep := fun h =>
    (free_of_apart (mixed _ h).2).1 (Arc.shareEndpoint_self _)
  have outerNotKeep : outer ∉ keep := fun h => outNot (mem_of_mem_erase (mem_of_mem_erase h))
  have count : pairCount R = pairCount T := by
    change (insert outer (insert inner keep)).card = T.arcs.card
    rw [card_insert_of_notMem (by simpa only [mem_insert,not_or] using And.intro outNe outerNotKeep),
        card_insert_of_notMem inNot]
    have ca := card_erase_add_one ha
    have cb := card_erase_add_one (mem_erase.mpr ⟨neBA,hb⟩)
    change keep.card + 1 = _ at cb
    omega
  have legal : Legal θ blocked w R := by
    have ca := d.1.1.2 a ha
    have cb := d.1.1.2 b hb
    have ba := d.1.2 a ha
    have bb := d.1.2 b hb
    refine ⟨⟨?_,?_⟩,?_⟩ <;> intro c hc <;> change c ∈ insert outer (insert inner keep) at hc <;>
      simp only [mem_insert] at hc <;> rcases hc with rfl | rfl | hc
    · change a.left.val + θ < b.right.val
      omega
    · exact gap
    · exact d.1.1.1 _ (mem_of_mem_erase (mem_of_mem_erase hc))
    · exact same.symm ▸ cb
    · exact same ▸ compatible_symm ca
    · exact d.1.1.2 _ (mem_of_mem_erase (mem_of_mem_erase hc))
    · exact ⟨ba.1,bb.2⟩
    · exact ⟨ba.2,bb.1⟩
    · exact d.1.2 _ (mem_of_mem_erase (mem_of_mem_erase hc))
  have diff : R ≠ T := fun e => outNot (e ▸ (show outer ∈ R.arcs from mem_insert_self _ _))
  exact (Nat.ne_of_lt (d.2 R legal diff)) count

namespace Forest

private def heads : Forest → Nat → List (Nat × Nat)
  | .nil, _ => []
  | .dot r,p | .blocked r,p => heads r (p+1)
  | .pair i r,p => (p,p+1+i.symbols.length) :: heads r (p+2+i.symbols.length)

private theorem heads_length (f : Forest) (p) : (heads f p).length = f.roots := by
  induction f generalizing p <;> simp_all [heads,roots]

private theorem heads_mem (f : Forest) (p) {a} (h : a ∈ heads f p) : a ∈ f.endpoints p := by
  induction f generalizing p with
  | nil => simp [heads] at h
  | dot r ih | blocked r ih => exact ih _ h
  | pair i r _ ih =>
    simp only [heads,List.mem_cons] at h
    simp only [endpoints,List.mem_cons,List.mem_append,or_assoc]
    exact h.imp_right (fun hr => Or.inr (ih _ hr))

private theorem endpoint_bounds (f : Forest) (p) {a} (h : a ∈ f.endpoints p) :
    p ≤ a.1 ∧ a.1 < a.2 ∧ a.2 < p+f.symbols.length := by
  induction f generalizing p with
  | nil => simp [endpoints] at h
  | dot r ih | blocked r ih =>
    have := ih (p+1) h
    simp only [symbols,List.length_cons]
    omega
  | pair i r ii ir =>
    simp only [endpoints,List.mem_cons,List.mem_append,or_assoc] at h
    simp only [symbols,List.length_cons,List.length_append]
    rcases h with rfl | h | h
    · simp
      omega
    · have := ii _ h
      omega
    · have := ir _ h
      omega

private theorem heads_order (f : Forest) (p) :
    (heads f p).Pairwise (fun a b => a.2 < b.1) := by
  induction f generalizing p with
  | nil => exact .nil
  | dot r ih | blocked r ih => exact ih _
  | pair i r _ ir =>
    refine .cons (fun a ha => ?_) (ir _)
    have h := (endpoint_bounds r _ (heads_mem r _ ha)).1
    change p+1+i.symbols.length < a.1
    omega

private theorem head_exterior (f : Forest) (p) {a c}
    (ha : a ∈ heads f p) (hc : c ∈ f.endpoints p) (ne : c ≠ a) :
    c.2 < a.1 ∨ a.2 < c.1 ∨ (a.1 < c.1 ∧ c.2 < a.2) := by
  induction f generalizing p with
  | nil => simp [heads] at ha
  | dot r ih | blocked r ih => exact ih _ ha hc
  | pair i r _ ir =>
    simp only [heads,List.mem_cons] at ha
    simp only [endpoints,List.mem_cons,List.mem_append,or_assoc] at hc
    rcases ha with rfl | ha
    · rcases hc with eq | hc | hc
      · exact (ne eq).elim
      · have := endpoint_bounds i _ hc
        exact Or.inr (Or.inr (by dsimp; omega))
      · have := endpoint_bounds r _ hc
        exact Or.inr (Or.inl (by dsimp; omega))
    · have ab := endpoint_bounds r _ (heads_mem r _ ha)
      rcases hc with rfl | hc | hc
      · exact Or.inl (by dsimp; omega)
      · have := endpoint_bounds i _ hc
        exact Or.inl (by omega)
      · exact ir _ ha hc

/-- Among exterior children 0,2,4,6,8 two have equal left letters. Their
intervening child supplies a valid lower bound on the new inner span. -/
theorem nine_roots {f : Forest} (h : 9 ≤ f.roots) : ¬ Designable θ f := by
  rintro ⟨T,eq,w,d⟩
  let L := heads f 0
  have len : 9 ≤ L.length := (heads_length f 0).symm ▸ h
  let e (i : Fin 9) := L[i.val]'(by omega)
  have pick (i : Fin 9) : ∃ a ∈ T.arcs, (a.left.val,a.right.val) = e i := by
    apply Finset.mem_image.mp
    change e i ∈ geometry T
    rw [eq]
    exact List.mem_toFinset.mpr (heads_mem f 0 (List.getElem_mem ..))
  choose a ha he using pick
  have ext (i) : Exterior T (a i) := by
    intro c hc ne
    have mem : (c.left.val,c.right.val) ∈ geometry T := Finset.mem_image_of_mem _ hc
    rw [eq] at mem
    have diff : (c.left.val,c.right.val) ≠ e i := by
      intro hx
      have hh := hx.trans (he i).symm
      exact ne (Arc.ext (Fin.ext (congrArg Prod.fst hh)) (Fin.ext (congrArg Prod.snd hh)))
    have hh := head_exterior f 0 (show e i ∈ L from List.getElem_mem ..) (List.mem_toFinset.mp mem) diff
    rw [← he i] at hh
    exact hh
  have ordered (i j : Fin 9) (lt : i < j) : (a i).right.val < (a j).left.val := by
    have hh := List.pairwise_iff_getElem.mp (heads_order f 0) i.val j.val
      (by change _ < L.length; omega) (by change _ < L.length; omega) lt
    change (e i).2 < (e j).1 at hh
    rw [← he i,← he j] at hh
    exact hh
  let even (i : Fin 5) : Fin 9 := ⟨2*i.val,by omega⟩
  obtain ⟨i,j,ne,same⟩ := Fintype.exists_ne_map_eq_of_card_lt
    (fun i : Fin 5 => w (a (even i)).left) (by decide)
  have impossible (i j : Fin 5) (lt : i < j) (same : w (a (even i)).left = w (a (even j)).left) : False := by
    let mid : Fin 9 := ⟨2*i.val+1,by omega⟩
    have g1 := ordered (even i) mid (by change 2*i.val < 2*i.val+1; omega)
    have g2 := ordered mid (even j) (by change 2*i.val+1 < 2*j.val; omega)
    have span := d.1.1.1 _ (ha mid)
    exact sibling_swap (ha _) (ha _) (ext _) (ext _) (by omega) same d
  rcases lt_or_gt_of_ne ne with lt | gt
  · exact impossible i j lt same
  · exact impossible j i gt same.symm

/-- Only these rooted subforests are needed to invoke the R3 rule. -/
private inductive Below : Forest → Forest → Prop
  | self (f) : Below f f
  | dot {r g} : Below r g → Below (.dot r) g
  | blocked {r g} : Below r g → Below (.blocked r) g
  | inside {i g} (r) : Below i g → Below (.pair i r) g
  | tail {r g} (i) : Below r g → Below (.pair i r) g

private theorem append_nil' (f : Forest) : f.append .nil = f := by
  induction f <;> simp_all [append]

private theorem append_assoc' (f g h : Forest) : (f.append g).append h = f.append (g.append h) := by
  induction f <;> simp_all [append]

private def prefixContext (l : Forest) : Context → Context
  | .siblings a b => .siblings (l.append a) b
  | .enclosed a b c => .enclosed (l.append a) b c

private theorem prefix_fill (l : Forest) (c : Context) (g : Forest) :
    (prefixContext l c).fill g = l.append (c.fill g) := by
  cases c <;> simp [prefixContext,Context.fill,append_assoc']

private theorem crop_context {f g} (p : Below f g) : ∃ c : Context, c.fill g = f := by
  induction p with
  | self f => exact ⟨.siblings .nil .nil,append_nil' f⟩
  | inside r _ ih =>
    obtain ⟨c,hc⟩ := ih
    exact ⟨.enclosed .nil r c,by simp [Context.fill,append,hc]⟩
  | dot _ ih =>
    obtain ⟨c,hc⟩ := ih
    exact ⟨prefixContext (.dot .nil) c,by rw [prefix_fill,hc]; rfl⟩
  | blocked _ ih =>
    obtain ⟨c,hc⟩ := ih
    exact ⟨prefixContext (.blocked .nil) c,by rw [prefix_fill,hc]; rfl⟩
  | tail i _ ih =>
    obtain ⟨c,hc⟩ := ih
    exact ⟨prefixContext (.pair i .nil) c,by rw [prefix_fill,hc]; rfl⟩

private def spanTree (θ : Nat) : Forest → Prop
  | .nil => True
  | .dot r | .blocked r => spanTree θ r
  | .pair i r => θ < 1+i.symbols.length ∧ spanTree θ i ∧ spanTree θ r

private theorem valid_at (f : Forest) (p : Nat) :
    (∀ a ∈ f.endpoints p, a.1 + θ < a.2) ↔ spanTree θ f := by
  induction f generalizing p with
  | nil => simp [endpoints,spanTree]
  | dot r ih | blocked r ih => exact ih _
  | pair i r ii ir =>
    simp only [endpoints,List.forall_mem_append,List.forall_mem_cons,ii,ir,spanTree]
    rw [and_assoc,Nat.add_assoc,Nat.add_lt_add_iff_left]

private theorem valid_below {f g} (p : Below f g) (v : valid θ f) : valid θ g := by
  apply (valid_at g 0).mpr
  have ht := (valid_at f 0).mp v
  clear v
  induction p with
  | self => exact ht
  | dot _ ih | blocked _ ih => exact ih ht
  | inside _ _ ih => exact ih ht.2.1
  | tail _ _ ih => exact ih ht.2.2

private theorem roots_le_pairs (f : Forest) : f.roots ≤ f.pairs := by
  induction f <;> simp_all [roots,pairs]
  omega

private theorem crop_of_large_face (f : Forest) (bad : ¬ branches 9 f) :
    ∃ g, Below f g ∧ g.symbols.length < f.symbols.length ∧ 9 ≤ g.roots := by
  induction f with
  | nil => exact (bad trivial).elim
  | dot r ih =>
    obtain ⟨g,path,lt,big⟩ := ih bad
    exact ⟨g,.dot path,by simpa [symbols] using Nat.lt_succ_of_lt lt,big⟩
  | blocked r ih =>
    obtain ⟨g,path,lt,big⟩ := ih bad
    exact ⟨g,.blocked path,by simpa [symbols] using Nat.lt_succ_of_lt lt,big⟩
  | pair i r ii ir =>
    have li : i.symbols.length < (pair i r).symbols.length := by simp [symbols]; omega
    have lr : r.symbols.length < (pair i r).symbols.length := by simp [symbols]; omega
    by_cases big : 9 ≤ r.roots
    · exact ⟨r,.tail i (.self r),lr,big⟩
    by_cases bi : branches 9 i
    · have br : ¬ branches 9 r := fun h => bad ⟨by omega,bi,h⟩
      obtain ⟨g,path,lt,hg⟩ := ir br
      exact ⟨g,.tail i path,lt.trans lr,hg⟩
    · obtain ⟨g,path,lt,hg⟩ := ii bi
      exact ⟨g,.inside r path,lt.trans li,hg⟩

private theorem crop_obstructs {f g : Forest} (hc : Core θ f) (p : Below f g)
    (lt : g.symbols.length < f.symbols.length) (hg : 9 ≤ g.roots) : False := by
  obtain ⟨c,h⟩ := crop_context p
  have edit : Edit f g := h ▸ Edit.restrict c g (h.symm ▸ lt)
  have size := roots_le_pairs g
  exact nine_roots hg (hc.2 g ⟨edit,valid_below p hc.1.1,by omega⟩)

theorem core_branches {f : Forest} (hc : Core θ f) : branches 9 f := by
  by_contra hb
  obtain ⟨g,path,lt,big⟩ := crop_of_large_face f hb
  exact crop_obstructs hc path lt big

private theorem span_append (l r : Forest) : spanTree θ (l.append r) ↔ spanTree θ l ∧ spanTree θ r := by
  induction l with
  | nil => simp [append,spanTree]
  | dot l ih | blocked l ih => exact ih
  | pair i l _ ih => simp only [append,spanTree,ih,and_assoc]

theorem valid_crop (c : Context) (g : Forest) (v : valid θ (c.fill g)) : valid θ g := by
  apply (valid_at _ 0).mpr
  have ht := (valid_at _ 0).mp v
  clear v
  induction c with
  | siblings l r => exact ((span_append _ _).mp ((span_append _ _).mp ht).2).1
  | enclosed l r c ih => exact ih ((span_append _ _).mp ht).2.2.1

/-- A proper closed crop can have at most eight roots in a minimal core.
In particular this applies to the interior of each closing pair. -/
theorem core_crop_roots_le_eight {f g : Forest} (hc : Core θ f) (c : Context)
    (eq : c.fill g = f) (lt : g.symbols.length < f.symbols.length) :
    g.roots ≤ 8 := by
  by_contra! h
  have pos := roots_le_pairs g
  exact nine_roots h (hc.2 g ⟨eq ▸ Edit.restrict c g (eq.symm ▸ lt), valid_crop c g (eq.symm ▸ hc.1.1), by omega⟩)

/-- R(a)'s branching hypothesis is discharged for the actual marked order. -/
theorem finite_cores_iff_depth_of_gap (θ : Nat)
    (gap : ∀ f, Core θ f → gapsAtMost (gapBound θ f.pairs) 0 f.symbols) :
    {f | Core θ f}.Finite ↔ ∃ d, ∀ f, Core θ f → depth f ≤ d :=
  finite_cores_iff_depth (fun _ hc => core_branches hc) gap

section Controls

private def blockedLoop : Nat → Forest
  | 0 => .nil
  | k+1 => .blocked (blockedLoop k)

private def repeatHairpin (q : Nat) : Nat → Forest
  | 0 => .nil
  | k+1 => .pair (blockedLoop q) (repeatHairpin q k)

-- Each hairpin has span four. The blocked sites can never serve as endpoints.
example : valid 3 (repeatHairpin 3 9) := by unfold valid; decide
example : ¬ Designable 3 (repeatHairpin 3 9) := nine_roots (by decide)
example : ¬ valid 4 (repeatHairpin 3 9) := by unfold valid; decide
example : ¬ Designable 0 (repeatHairpin 0 9) := nine_roots (by decide)

end Controls
#print axioms sibling_swap
#print axioms nine_roots
#print axioms core_crop_roots_le_eight
#print axioms core_branches
#print axioms finite_cores_iff_depth_of_gap
end Forest
end RNA.Hairpin.Locality
