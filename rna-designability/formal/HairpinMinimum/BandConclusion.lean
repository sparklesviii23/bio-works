import HairpinMinimum.MarkedExpansion
namespace RNA.Hairpin.Locality
namespace Trace
variable {m n θ : Nat}
private theorem grow (e : Fin m ↪o Fin n) {i j : Fin m} (h : i.val + θ < j.val) :
    (e i).val + θ < (e j).val := by
  induction θ generalizing j with
  | zero => exact e.strictMono (show i < j from h)
  | succ k ih =>
    let j' : Fin m := ⟨j.val-1,by have := j.isLt; omega⟩
    have lj : j' < j := by change j.val-1 < j.val; omega
    have h' := ih (j := j') (by change i.val+k < j.val-1; omega)
    have lt : (e j').val < (e j).val := e.strictMono lj
    omega

/-- If every usable source site is accounted for, passivity eliminates all
lost target arcs. Span reflection is needed only for usable endpoint pairs. -/
theorem extend_unique {e : Fin m ↪o Fin n} {U : SecondaryStructure m} {T : SecondaryStructure n}
    {A : Fin m → Bool} {B : Fin n → Bool} (h : Trace e A B U T)
    (openT : ∀ a ∈ T.arcs, OpenEnds B a) (agree : B ∘ e = A)
    (surj : ∀ i, B i = false → ∃ j, e j = i)
    (span : ∀ a : Arc m, OpenEnds A a → (e a.left).val+θ < (e a.right).val → a.left.val+θ < a.right.val)
    (design : ∃ v, MarkedUnique θ A v U) : ∃ w, MarkedUnique θ B w T := by
  have eq : U.mapOrderEmbedding e = T := by
    apply SecondaryStructure.ext
    apply Finset.Subset.antisymm h.retained
    intro b hb
    by_contra miss
    obtain ⟨j,hj⟩ := surj b.left (openT b hb).1
    have av : A j = false := by rw [← agree]; change B (e j) = false; rw [hj]; exact (openT b hb).1
    exact (h.lost b hb miss).1 j av (hj.symm ▸ b.incident_left)
  obtain ⟨v,hv⟩ := design
  let w := Function.extend e v (fun _ => Nucleotide.A)
  have he : w ∘ e = v := Function.extend_comp e.injective _ _
  refine ⟨w,eq ▸ (marked_equiv_of_range e B w U (fun _ => grow e)
    (fun a ha => span a (agree ▸ ha)) surj).mpr ?_⟩
  simpa only [agree,he] using hv

theorem masked_open {T : SecondaryStructure n} {B : Fin n → Bool}
    (op : ∀ a ∈ T.arcs, OpenEnds B a) (D : Fin n → Bool) (a) (ha : a ∈ (maskedTarget T D).arcs) :
    OpenEnds (fun i => B i || D i) a := by
  obtain ⟨ht,hl,hr⟩ := Finset.mem_filter.mp ha
  obtain ⟨bl,br⟩ := op a ht
  simp [OpenEnds,bl,br,hl,hr]

end Trace

namespace Forest.Context

private theorem elem (f : Forest) (i : Fin f.symbols.length) :
    (f.mask i = false) ↔ f.symbols[i.val]? ≠ some 'x' := by
  rw [List.getElem?_eq_getElem i.isLt]
  simp [mask]

def inSlot (c : Context) (b : Forest) (p : Nat) :=
  decide (c.before.length ≤ p ∧ p < c.before.length+b.symbols.length)

private theorem before_get (c : Context) (b : Forest) (i : Nat) (h : i < c.before.length) :
    (c.fill b).symbols[i]? = c.before[i]? := by
  simp [fill_symbols,List.append_assoc,List.getElem?_append_left h]

private theorem after_get (c : Context) (b : Forest) (i : Nat) (h : c.before.length+b.symbols.length ≤ i) :
    (c.fill b).symbols[i]? = c.after[i-c.before.length-b.symbols.length]? := by
  simp [fill_symbols,List.append_assoc,List.getElem?_append_right (by omega : c.before.length ≤ i),
    List.getElem?_append_right (by omega : b.symbols.length ≤ i-c.before.length)]

private theorem inner_get (c : Context) (b : Forest) (i : Nat) (h : c.before.length ≤ i)
    (h' : i < c.before.length+b.symbols.length) :
    (c.fill b).symbols[i]? = b.symbols[i-c.before.length]? := by
  simp [fill_symbols,List.append_assoc,List.getElem?_append_right h,
    List.getElem?_append_left (by omega : i-c.before.length < b.symbols.length)]

theorem exterior_comparison (θ : Nat) (c : Context) (b : Forest) (design : b.Designable θ) :
    let D (i : Fin (c.fill b).symbols.length) := !(c.inSlot b i.val)
    ∃ w, MarkedUnique θ (fun i => (c.fill b).mask i || D i) w (Trace.maskedTarget (c.fill b).target D) := by
  dsimp only
  let D (i : Fin (c.fill b).symbols.length) := !(c.inSlot b i.val)
  let e := c.cropEmb b
  have dim (j : Fin b.symbols.length) : (e j).val = c.before.length+j.val := rfl
  have inD (j : Fin b.symbols.length) : D (e j) = false := by
    have := j.isLt
    simp [D,inSlot,dim]
  have val (j : Fin b.symbols.length) : (c.fill b).mask (e j) = b.mask j := by
    have hs := inner_get c b (e j).val (by rw [dim]; omega) (by rw [dim]; have := j.isLt; omega)
    rw [show (e j).val-c.before.length = j.val by rw [dim]; omega] at hs
    rw [List.getElem?_eq_getElem (e j).isLt,List.getElem?_eq_getElem j.isLt,Option.some.injEq] at hs
    exact congrArg (fun ch => ch == 'x') hs
  have trace := c.crop_trace b _ _ (target_geometry _) (target_geometry _)
  have cut := trace.mask_unused D (fun j _ => inD j) (target_open b)
  apply cut.extend_unique (Trace.masked_open (target_open _) D)
  · funext j
    change ((c.fill b).mask (e j) || D (e j)) = _
    simp [inD,val]
  · intro i hi
    have inS : c.before.length ≤ i.val ∧ i.val < c.before.length+b.symbols.length := by
      simpa [D,inSlot] using (Bool.or_eq_false_iff.mp hi).2
    exact ⟨⟨i.val-c.before.length,by omega⟩,Fin.ext (by change c.before.length+(i.val-c.before.length) = i.val; omega)⟩
  · intro a _ h
    change c.before.length+a.left.val+θ < c.before.length+a.right.val at h
    omega
  · exact (design_iff_word _ _).mp design

/-- With θ=1, one surviving blocker suffices to reflect the span of every
arc whose ends straddle the compressed interval. -/
theorem bottom_comparison (c : Context) (b : Forest) (pos : 1 ≤ b.symbols.length)
    (design : (c.fill (blocks 1)).Designable 1) :
    let D (i : Fin (c.fill b).symbols.length) := c.inSlot b i.val
    ∃ w, MarkedUnique 1 (fun i => (c.fill b).mask i || D i) w (Trace.maskedTarget (c.fill b).target D) := by
  dsimp only
  let s := c.fill (blocks 1)
  let e := c.slotEmb b 1 pos
  let p := c.before.length
  let L := b.symbols.length
  let D (i : Fin (c.fill b).symbols.length) := c.inSlot b i.val
  have ev (j : Fin s.symbols.length) :
      (e j).val = if j.val < p+1 then j.val else j.val+(L-1) := rfl
  have ctr (j : Fin s.symbols.length) (h : j.val = p) : s.mask j = true := by
    have get := inner_get c (blocks 1) j.val (by omega) (by change j.val < p+1; omega)
    change s.symbols[j.val]? = _ at get
    have ch : s.symbols[j.val]? = some 'x' := by simpa [p,h,blocks,symbols] using get
    rw [List.getElem?_eq_getElem j.isLt,Option.some.injEq] at ch
    change (s.symbols[j.val] == 'x') = true
    rw [ch]; decide
  have inactive (j : Fin s.symbols.length) (hi : s.mask j = false) : D (e j) = false := by
    have ne : j.val ≠ p := fun eq => Bool.noConfusion (hi.symm.trans (ctr j eq))
    change decide (p ≤ (e j).val ∧ (e j).val < p+L) = false
    rw [ev]; split <;> simp only [decide_eq_false_iff_not] <;> omega
  have trace := c.slot_trace b 1 pos _ _ (target_geometry _) (target_geometry _)
  have cut := trace.mask_unused D inactive (target_open s)
  apply cut.extend_unique (Trace.masked_open (target_open _) D)
  · funext j
    change ((c.fill b).mask (e j) || D (e j)) = s.mask j
    by_cases atp : j.val = p
    · rw [ctr j atp]
      have hD : D (e j) = true := by
        change decide (p ≤ (e j).val ∧ (e j).val < p+L) = true
        rw [ev,ite_eq_left (by omega)]; exact decide_eq_true (by omega)
      simp [hD]
    · have hD : D (e j) = false := by
        change decide (p ≤ (e j).val ∧ (e j).val < p+L) = false
        rw [ev]; split <;> simp only [decide_eq_false_iff_not] <;> omega
      rw [hD,Bool.or_false]
      have sym : (c.fill b).symbols[(e j).val]? = s.symbols[j.val]? := by
        by_cases lo : j.val < p
        · rw [before_get _ _ _ (by rw [ev,ite_eq_left (by omega)]; exact lo)]
          change _ = (c.fill (blocks 1)).symbols[j.val]?
          rw [before_get _ _ _ lo,ev,ite_eq_left (by omega)]
        · have jp : p+1 ≤ j.val := by omega
          have big : p+L ≤ (e j).val := by rw [ev,ite_eq_right (by omega)]; omega
          rw [after_get _ _ _ big]
          change _ = (c.fill (blocks 1)).symbols[j.val]?
          rw [after_get _ _ _ jp]
          congr 1
          change (e j).val-p-L = j.val-p-1
          rw [ev,ite_eq_right (by omega)]; omega
      rw [List.getElem?_eq_getElem (e j).isLt,List.getElem?_eq_getElem j.isLt,Option.some.injEq] at sym
      exact congrArg (fun ch => ch == 'x') sym
  · intro i hi
    have outside : ¬ (p ≤ i.val ∧ i.val < p+L) := by
      simpa [D,inSlot,p,L] using (Bool.or_eq_false_iff.mp hi).2
    have a := i.isLt
    simp only [fill_symbols,List.length_append] at a
    have len : s.symbols.length = p+1+c.after.length := by simp [s,p,fill_symbols,blocks,symbols]; omega
    by_cases lo : i.val < p
    · let j : Fin s.symbols.length := ⟨i.val,by omega⟩
      exact ⟨j,Fin.ext ((ev j).trans (ite_eq_left (by change i.val < p+1; omega)))⟩
    · let j : Fin s.symbols.length := ⟨i.val-(L-1),by dsimp [p,L] at *; omega⟩
      refine ⟨j,Fin.ext ?_⟩
      rw [ev,ite_eq_right (by change ¬i.val-(L-1) < p+1; omega)]
      change i.val-(L-1)+(L-1) = i.val
      omega
  · intro a op h
    change (e a.left).val + 1 < (e a.right).val at h
    have l : a.left.val ≠ p := fun eq => Bool.noConfusion (op.1.symm.trans (ctr _ eq))
    have r : a.right.val ≠ p := fun eq => Bool.noConfusion (op.2.symm.trans (ctr _ eq))
    rw [ev,ev] at h
    split at h <;> split at h <;> omega
  · exact (design_iff_word _ _).mp design

end Forest.Context
namespace Forest.BandControl

private def tailF := dot (pair (blocked nil) (dot (blocked nil)))
private def leftF := dot (pair (blocked nil) nil)
private def padCtx (l r : Forest) : Context → Context
  | .siblings a b => .siblings (l.append a) (b.append r)
  | .enclosed a b c => .enclosed (l.append a) (b.append r) c

private theorem assoc (f g h : Forest) : (f.append g).append h = f.append (g.append h) := by
  induction f <;> simp_all [append]
private theorem empty_append (f : Forest) : f.append nil = f := by induction f <;> simp_all [append]
private theorem app_len (f g : Forest) : (f.append g).symbols.length = f.symbols.length+g.symbols.length := by
  induction f <;> simp_all [symbols,append] <;> omega
private theorem pad_fill (l r f : Forest) (c : Context) :
    (padCtx l r c).fill f = l.append ((c.fill f).append r) := by
  cases c <;> simp [padCtx,Context.fill,assoc,append]
private theorem pad_before (l r : Forest) (c : Context) :
    (padCtx l r c).before.length = l.symbols.length+c.before.length := by
  cases c <;> simp [padCtx,Context.before,app_len]; omega

private def spineCtx : Nat → Context
  | 0 => .siblings nil nil
  | k+1 => .enclosed nil nil (padCtx leftF (.dot nil) (spineCtx k))
def topCtx (k : Nat) : Context := .enclosed nil nil (padCtx nil tailF (spineCtx k))
def outerCtx : Context := .enclosed nil nil (.siblings nil tailF)

/-- Notation T_k, with the entire bottom replaced by one blocked site. -/
def topChain (k : Nat) := (topCtx k).fill (blocks 1)

/-- The middle layers of a top window, with a single blocked center. -/
def topInner : Nat → Forest
  | 0 => blocks 1
  | k+1 => middle (topInner k)

theorem topChain_eq (k) : topChain k =
    pair ((topInner k).append (dot (pair (blocked nil) (dot (blocked nil))))) nil := by
  have inside (d) : (spineCtx d).fill (blocks 1) = topInner d := by
    induction d with
    | zero => simp [spineCtx,Context.fill,append,empty_append,topInner]
    | succ d ih => simp [spineCtx,Context.fill,pad_fill,ih,topInner,middle,leftF,append]
  simp [topChain,topCtx,Context.fill,pad_fill,inside,tailF,append]

private theorem spine_fill (k : Nat) : (spineCtx k).fill bottom = chain k := by
  induction k with
  | zero => simp [spineCtx,Context.fill,append,empty_append,chain]
  | succ k ih => simp [spineCtx,Context.fill,pad_fill,ih,chain,middle,leftF,append]
private theorem before_len (k : Nat) : (spineCtx k).before.length = 5*k := by
  induction k with
  | zero => rfl
  | succ k ih =>
    simp [spineCtx,Context.before,pad_before,leftF,symbols,ih]; omega

theorem top_fill (k) : (topCtx k).fill bottom = family k := by
  simp [topCtx,Context.fill,pad_fill,spine_fill,append,family,body,tailF]

theorem top_before (k) : (topCtx k).before.length = 1+5*k := by
  simp [topCtx,Context.before,pad_before,before_len,symbols]; omega

theorem outer_before : outerCtx.before.length = 1 := rfl
theorem outer_fill (k) : outerCtx.fill (chain k) = family k := rfl

theorem comparisons (k : Nat) (top : (topChain k).Designable 1)
    (bot : (chain k).Designable 1) :
    ∀ R ∈ [bottomRegion k,outerRegion k], ∃ w,
      MarkedUnique 1 (fun i : Fin (family k).symbols.length => (family k).mask i || R i.val) w
        (Trace.maskedTarget (family k).target (fun i => R i.val)) := by
  intro R mem
  simp only [List.mem_cons,List.mem_nil_iff,or_false] at mem
  rcases mem with rfl | rfl
  · have hh := (topCtx k).bottom_comparison bottom (by decide) top
    have same : (topCtx k).inSlot bottom = bottomRegion k := by
      funext i
      simp only [Context.inSlot,bottomRegion]
      have p : (topCtx k).before.length = 1+5*k := by simp [topCtx,Context.before,pad_before,before_len,symbols]; omega
      rw [p]; rfl
    dsimp only at hh
    rw [same,top_fill] at hh
    exact hh
  · have hh := outerCtx.exterior_comparison 1 (chain k) bot
    have same (i : Nat) : (!(outerCtx.inSlot (chain k) i)) = outerRegion k i := by
      change (!decide (1 ≤ i ∧ i < 1+(chain k).symbols.length)) = _
      rw [chain_length]
      by_cases inside : 1 ≤ i ∧ i < 1+(7*k+11)
      · simp [inside,outerRegion,show ¬i < 1 by omega,show ¬1+7*k+11 ≤ i by omega]
      · simp [inside,outerRegion]; omega
    dsimp only at hh
    simp only [same] at hh
    exact hh

/-- All syntactic reductions, including crops of arbitrary consecutive
siblings, are covered by the two one-sided designs. -/
theorem shallow_band {k : Nat} {f : Forest} (path : Reaches 1 (family k) f)
    (v : valid 1 f) (sh : f.depth < k) (top : (topChain k).Designable 1)
    (bot : (chain k).Designable 1) : f.Designable 1 := by
  obtain ⟨e,h⟩ := reaches_trace path
  exact shallow_design_of_projections (target_geometry _) (target_geometry _) h sh
    (target_valid v) (target_open _) (comparisons k top bot)

theorem no_basis_of_chains
    (bad : ∀ k, 0 < k → Bad 1 (family k))
    (top : ∀ k, 0 < k → (topChain k).Designable 1)
    (bot : ∀ k, 0 < k → (chain k).Designable 1) :
    (∀ d, ∃ f, Core 1 f ∧ d < depth f) ∧ ¬ ∃ F, Basis 1 F := by
  apply no_basis_of_shallow_exclusion (fun d => family (d+1)) (fun d => bad (d+1) (by omega))
  intro d f path core depth
  exact core.1.2.2 (shallow_band path core.1.1 (by omega) (top _ (by omega)) (bot _ (by omega)))

example : (topChain 1).symbols = "((.(x)x.).(x).x)".toList := by decide
#print axioms shallow_band
#print axioms no_basis_of_chains
end Forest.BandControl

end RNA.Hairpin.Locality
