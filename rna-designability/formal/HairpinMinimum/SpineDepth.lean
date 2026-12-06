import HairpinMinimum.BandProjection
namespace RNA.Hairpin.Locality.Forest
open Finset

private def covers (z : Nat) (a : Nat × Nat) := decide (a.1 < z ∧ z < a.2)

private theorem bounds (f : Forest) (p) {a} (h : a ∈ f.endpoints p) :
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
    · simp; omega
    · have := ii _ h; omega
    · have := ir _ h; omega

private theorem zero_outside (f : Forest) (p z : Nat)
    (out : z ≤ p ∨ p+f.symbols.length ≤ z) : (f.endpoints p).countP (covers z) = 0 := by
  apply List.countP_eq_zero.mpr
  intro a ha
  have := bounds f p ha
  simp [covers]
  omega

theorem cover_le_depth (f : Forest) (p z : Nat) :
    (f.endpoints p).countP (covers z) ≤ f.depth := by
  induction f generalizing p with
  | nil => simp [endpoints,depth]
  | dot r ih | blocked r ih => exact ih _
  | pair i r ii ir =>
    simp only [endpoints,List.countP_append,List.countP_cons,depth]
    by_cases h : z < p+2+i.symbols.length
    · rw [zero_outside r _ z (.inl (by omega))]
      have bound := ii (p+1)
      split <;> omega
    · rw [zero_outside i _ z (.inr (by omega))]
      have bound := ir (p+2+i.symbols.length)
      simp [covers,show ¬ z < p+1+i.symbols.length by omega]
      omega

private def coords {n} (b : Arc n) := (b.left.val,b.right.val)
private theorem inj {n} : Function.Injective (@coords n) := fun _ _ h =>
  Arc.ext (Fin.ext (congrArg Prod.fst h)) (Fin.ext (congrArg Prod.snd h))

theorem geometric_depth (f : Forest) (U : SecondaryStructure f.symbols.length)
    (geo : geometry U = (f.endpoints 0).toFinset) (z : Fin f.symbols.length) :
    (U.arcs.filter (fun b => b.left < z ∧ z < b.right)).card ≤ f.depth := by
  let S := U.arcs.filter (fun b => b.left < z ∧ z < b.right)
  let L := (f.endpoints 0).filter (covers z.val)
  have incl : S.image coords ⊆ L.toFinset := by
    intro a ha
    obtain ⟨b,hb,rfl⟩ := mem_image.mp ha
    obtain ⟨hu,hl,hr⟩ := mem_filter.mp hb
    have mem : coords b ∈ geometry U := mem_image_of_mem _ hu
    rw [geo,List.mem_toFinset] at mem
    exact List.mem_toFinset.mpr (List.mem_filter.mpr ⟨mem,decide_eq_true ⟨hl,hr⟩⟩)
  have bound := (card_le_card incl).trans (List.toFinset_card_le L)
  rw [card_image_of_injective _ inj] at bound
  exact bound.trans (by simpa only [List.countP_eq_length_filter,L] using cover_le_depth f 0 z.val)

namespace BandControl
private theorem append_len (f g : Forest) :
    (f.append g).symbols.length = f.symbols.length + g.symbols.length := by
  induction f <;> simp_all [append,symbols] <;> omega

private theorem append_left (f g : Forest) (p : Nat) :
    ∀ a ∈ f.endpoints p, a ∈ (f.append g).endpoints p := by
  induction f generalizing p with
  | nil => simp [endpoints]
  | dot r ih | blocked r ih => exact ih _
  | pair i r _ ih =>
    intro a ha
    simp only [append,endpoints,List.mem_append,List.mem_cons] at *
    tauto

theorem chain_length (k) : (chain k).symbols.length = 7*k+11 := by
  induction k with
  | zero => decide
  | succ k ih =>
    simp [chain,middle,symbols,append_len,ih]
    omega

private theorem spine_mem (k j p : Nat) (lt : j < k) :
    (p+5*j,p+7*k+10-2*j) ∈ (chain k).endpoints p := by
  induction k generalizing j p with
  | zero => omega
  | succ k ih =>
    cases j with
    | zero =>
      simp only [chain,middle,endpoints,List.mem_append,List.mem_cons]
      left; left
      simp [symbols,append_len,chain_length]
      omega
    | succ j =>
      have mem := append_left (chain k) (.dot .nil) (p+5) _ (ih j (p+5) (by omega))
      simp only [chain,middle,endpoints,List.mem_append,List.mem_cons,List.mem_nil_iff,or_false]
      right; right
      convert mem using 1 <;> simp [symbols]; omega

private def coordsOf (k j : Nat) := (1+5*j,1+7*k+10-2*j)

theorem family_spine (k j : Nat) (lt : j < k) :
    coordsOf k j ∈ (family k).endpoints 0 := by
  have h := append_left (chain k) (.dot (.pair (.blocked .nil) (.dot (.blocked .nil)))) 1 _ (spine_mem k j 1 lt)
  apply List.mem_append_left
  exact List.mem_cons_of_mem _ h

/-- D is the original bottom interval; F is everything outside the chain.
Both include their boundary sites exactly as in the marked family. -/
def bottomRegion (k p : Nat) := decide (1+5*k ≤ p ∧ p < 1+5*k+11)
def outerRegion (k p : Nat) := decide (p < 1 ∨ 1+7*k+11 ≤ p)

theorem spine_separators {k n} {T : SecondaryStructure n}
    (spine : ∀ j < k, coordsOf k j ∈ geometry T) {x y : Fin n}
    (bi : bottomRegion k x.val = true) (oj : outerRegion k y.val = true) :
    ∃ K : Finset (Arc n), K.card = k ∧ ∀ b ∈ K, b ∈ T.arcs ∧ Interior b x ∧ ¬ Interior b y := by
  let S := (range k).image (coordsOf k)
  let K := T.arcs.filter (fun b => coords b ∈ S)
  have equal : K.image coords = S := by
    ext a
    constructor
    · rintro ha
      obtain ⟨b,hb,rfl⟩ := mem_image.mp ha
      exact (mem_filter.mp hb).2
    · intro ha
      obtain ⟨v,hv,rfl⟩ := mem_image.mp ha
      have gmem : coordsOf k v ∈ geometry T := spine v (mem_range.mp hv)
      obtain ⟨b,hb,eq⟩ := mem_image.mp gmem
      exact mem_image.mpr ⟨b,mem_filter.mpr ⟨hb,by change (b.left.val,b.right.val) ∈ S; rw [eq]; exact mem_image_of_mem _ hv⟩,eq⟩
  have cnt : K.card = k := by
    have eq := congrArg Finset.card equal
    have mono : Function.Injective (coordsOf k) := by
      intro a b h
      have q : 1+5*a = 1+5*b := congrArg Prod.fst h
      omega
    simpa [S,card_image_of_injective _ inj,card_image_of_injective _ mono] using eq
  refine ⟨K,cnt,?_⟩
  intro b hb
  obtain ⟨ht,hs⟩ := mem_filter.mp hb
  obtain ⟨v,hv,eq⟩ := mem_image.mp hs
  have lt := mem_range.mp hv
  have hl : 1+5*v = b.left.val := congrArg Prod.fst eq
  have hr : 1+7*k+10-2*v = b.right.val := congrArg Prod.snd eq
  simp only [bottomRegion,outerRegion,decide_eq_true_eq] at bi oj
  change _ ∧ (b.left.val < x.val ∧ x.val < b.right.val) ∧ ¬ (b.left.val < y.val ∧ y.val < b.right.val)
  exact ⟨ht,by omega,by omega⟩

theorem shallow_of_spine {k n : Nat} {B : Fin n → Bool} {f : Forest}
    {U : SecondaryStructure f.symbols.length} {T : SecondaryStructure n}
    (gu : geometry U = (f.endpoints 0).toFinset) (spine : ∀ j < k, coordsOf k j ∈ geometry T)
    {e : Fin f.symbols.length ↪o Fin n}
    (h : Trace e f.mask B U T) (shallow : f.depth < k)
    {i j : Fin f.symbols.length} (hi : f.mask i = false) (hj : f.mask j = false)
    (bi : bottomRegion k (e i).val = true) (oj : outerRegion k (e j).val = true) : False := by
  obtain ⟨K,cnt,sep⟩ := spine_separators spine bi oj
  have bound := h.separator_count hi hj K sep
  have := geometric_depth f U gu i
  omega

theorem shallow_excludes_both {k : Nat} {f : Forest}
    {U : SecondaryStructure f.symbols.length} {T : SecondaryStructure (family k).symbols.length}
    (gu : geometry U = (f.endpoints 0).toFinset) (gt : geometry T = ((family k).endpoints 0).toFinset)
    {e : Fin f.symbols.length ↪o Fin (family k).symbols.length}
    (h : Trace e f.mask (family k).mask U T) (shallow : f.depth < k)
    {i j : Fin f.symbols.length} (hi : f.mask i = false) (hj : f.mask j = false)
    (bi : bottomRegion k (e i).val = true) (oj : outerRegion k (e j).val = true) : False := by
  exact shallow_of_spine gu (fun v hv => gt ▸ List.mem_toFinset.mpr (family_spine k v hv)) h shallow hi hj bi oj

/-- The projections are on the original length; shortening the blocked
bottom or removing the blocked exterior is a separate comparison. -/
theorem shallow_design_of_projections {k : Nat} {f : Forest}
    {U : SecondaryStructure f.symbols.length} {T : SecondaryStructure (family k).symbols.length}
    (gu : geometry U = (f.endpoints 0).toFinset) (gt : geometry T = ((family k).endpoints 0).toFinset)
    {e : Fin f.symbols.length ↪o Fin (family k).symbols.length}
    (h : Trace e f.mask (family k).mask U T) (sh : f.depth < k)
    (v : SpanValid 1 U) (op : ∀ a ∈ U.arcs, OpenEnds f.mask a)
    (designs : ∀ R ∈ [bottomRegion k,outerRegion k], ∃ w,
      MarkedUnique 1 (fun i : Fin (family k).symbols.length => (family k).mask i || R i.val) w
        (Trace.maskedTarget T (fun i => R i.val))) : f.Designable 1 := by
  obtain ⟨w,hw⟩ := h.two_comparisons (fun i => bottomRegion k i.val)
    (fun i => outerRegion k i.val) v op (fun _ _ => shallow_excludes_both gu gt h sh)
    (designs _ (List.Mem.head _)) (designs _ (List.Mem.tail _ (List.Mem.head _)))
  exact ⟨U,gu,w,hw⟩

example : (family 2).symbols.length = 33 ∧
    bottomRegion 2 11 ∧ bottomRegion 2 21 ∧ ¬ bottomRegion 2 22 ∧
    outerRegion 2 0 ∧ ¬ outerRegion 2 25 ∧ outerRegion 2 26 := by decide

#print axioms shallow_design_of_projections
#print axioms shallow_excludes_both
end BandControl
end RNA.Hairpin.Locality.Forest
