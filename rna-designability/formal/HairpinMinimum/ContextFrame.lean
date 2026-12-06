import HairpinMinimum.SpineDepth
namespace RNA.Hairpin.Locality.Forest
namespace Context

def before : Context → List Char
  | .siblings l _ => l.symbols
  | .enclosed l _ c => l.symbols ++ '(' :: before c

def after : Context → List Char
  | .siblings _ r => r.symbols
  | .enclosed _ r c => after c ++ ')' :: r.symbols

private theorem append_symbols (l r : Forest) : (l.append r).symbols = l.symbols ++ r.symbols := by
  induction l <;> simp_all [append,symbols,List.append_assoc]

theorem fill_symbols (c : Context) (b : Forest) :
    (c.fill b).symbols = c.before ++ b.symbols ++ c.after := by
  induction c <;> simp_all [fill,append_symbols,before,after,symbols,List.append_assoc]

private theorem append_ep (f g : Forest) (p : Nat) :
    (f.append g).endpoints p = f.endpoints p ++ g.endpoints (p+f.symbols.length) := by
  induction f generalizing p with
  | nil => simp [append,symbols,endpoints]
  | dot r ih | blocked r ih =>
    simpa [append,endpoints,symbols,Nat.add_assoc,Nat.add_comm,Nat.add_left_comm] using ih (p+1)
  | pair i r _ ih =>
    simp [append,endpoints,symbols,ih,List.append_assoc,Nat.add_assoc,Nat.add_comm,Nat.add_left_comm]
    congr 1; omega

/-- Arcs contributed by the context, for a hole of length n. -/
def frame : Context → Nat → Nat → List (Nat × Nat)
  | .siblings l r, n, p => l.endpoints p ++ r.endpoints (p+l.symbols.length+n)
  | .enclosed l r c, n, p =>
    let q := p+l.symbols.length
    let body := c.before.length+n+c.after.length
    l.endpoints p ++ (q,q+1+body) :: c.frame n (q+1) ++ r.endpoints (q+2+body)

theorem fill_endpoints (c : Context) (b : Forest) (p : Nat) (a : Nat × Nat) :
    a ∈ (c.fill b).endpoints p ↔
      a ∈ c.frame b.symbols.length p ∨ a ∈ b.endpoints (p+c.before.length) := by
  induction c generalizing p with
  | siblings l r =>
    simp [fill,append_ep,frame,before,or_comm,or_left_comm]
  | enclosed l r c ih =>
    simp only [fill,append_ep,endpoints,List.mem_append,List.mem_cons,ih,fill_symbols,
      List.length_append,frame,before,List.length_cons]
    have eq : p + l.symbols.length + 1 + c.before.length =
        p + (l.symbols.length + (c.before.length+1)) := by omega
    rw [eq]
    tauto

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

def Outside (lo n x : Nat) := x < lo ∨ lo+n ≤ x

theorem frame_outside (c : Context) (n p : Nat) (a : Nat × Nat) (ha : a ∈ c.frame n p) :
    Outside (p+c.before.length) n a.1 ∧ Outside (p+c.before.length) n a.2 := by
  induction c generalizing p with
  | siblings l r =>
    rcases List.mem_append.mp ha with h | h
    · have := bounds l p h
      simp only [before,Outside]; omega
    · have := bounds r (p+l.symbols.length+n) h
      simp only [before,Outside]; omega
  | enclosed l r c ih =>
    simp only [frame,List.mem_append,List.mem_cons] at ha
    simp only [before,List.length_append,List.length_cons,Outside]
    rcases ha with ((hl | rfl | hc) | hr)
    · have := bounds l p hl; omega
    · simp; omega
    · have h := ih (p+l.symbols.length+1) hc
      unfold Outside at h
      omega
    · have := bounds r _ hr; omega

private def coord {n} (a : Arc n) := (a.left.val,a.right.val)
private theorem mem_geom {n} (T : SecondaryStructure n) (a : Arc n) :
    coord a ∈ geometry T ↔ a ∈ T.arcs := by
  constructor
  · intro h
    obtain ⟨b,hb,h⟩ := Finset.mem_image.mp h
    exact (show b = a from Arc.ext (Fin.ext (congrArg Prod.fst h)) (Fin.ext (congrArg Prod.snd h))) ▸ hb
  · exact Finset.mem_image_of_mem _

def cropEmb (c : Context) (b : Forest) : Fin b.symbols.length ↪o Fin (c.fill b).symbols.length :=
  OrderEmbedding.ofStrictMono (fun i => ⟨c.before.length+i.val,by
    simp only [fill_symbols,List.length_append]; have := i.isLt; omega⟩)
    (by intro i j h; change c.before.length+i.val < c.before.length+j.val; omega)

private theorem ep_shift (b : Forest) (p q : Nat) :
    b.endpoints (q+p) = (b.endpoints p).map (fun a => (q+a.1,q+a.2)) := by
  induction b generalizing p with
  | nil => rfl
  | dot r ih | blocked r ih => simpa [endpoints,Nat.add_assoc] using ih (p+1)
  | pair i r ii ir =>
    simp [endpoints,List.map_append,Nat.add_assoc,ii,ir]

theorem crop_trace (c : Context) (b : Forest) (U : SecondaryStructure b.symbols.length)
    (T : SecondaryStructure (c.fill b).symbols.length)
    (gu : geometry U = (b.endpoints 0).toFinset)
    (gt : geometry T = ((c.fill b).endpoints 0).toFinset) :
    Trace (c.cropEmb b) b.mask (c.fill b).mask U T := by
  let e := c.cropEmb b
  have middle (a : Arc (c.fill b).symbols.length) :
      a ∈ (U.mapOrderEmbedding e).arcs ↔ coord a ∈ b.endpoints c.before.length := by
    have ep := ep_shift b 0 c.before.length
    rw [Nat.add_zero] at ep
    rw [ep,List.mem_map,U.mem_mapOrderEmbedding_iff]
    constructor
    · rintro ⟨v,hv,rfl⟩
      have m := (mem_geom U v).mpr hv
      rw [gu,List.mem_toFinset] at m
      exact ⟨_,m,rfl⟩
    · rintro ⟨⟨l,r⟩,hp,eq⟩
      have bound := bounds b 0 hp
      let v : Arc b.symbols.length := ⟨⟨l,by simp at bound; omega⟩,⟨r,by simp at bound; omega⟩,bound.2.1⟩
      refine ⟨v,(mem_geom U v).mp ?_,Arc.ext (Fin.ext (congrArg Prod.fst eq)) (Fin.ext (congrArg Prod.snd eq))⟩
      rw [gu,List.mem_toFinset]
      exact hp
  have big (a : Arc (c.fill b).symbols.length) :
      a ∈ T.arcs ↔ coord a ∈ c.frame b.symbols.length 0 ∨ coord a ∈ b.endpoints c.before.length := by
    rw [← mem_geom,gt,List.mem_toFinset,c.fill_endpoints,Nat.zero_add]
  change Trace e b.mask (c.fill b).mask U T
  constructor
  · intro i hi
    have maskEq : (c.fill b).mask (e i) = b.mask i := by
      change ((c.fill b).symbols[(e i).val] == 'x') = (b.symbols[i.val] == 'x')
      congr 1
      apply Option.some.inj
      simp only [← List.getElem?_eq_getElem]
      change (c.fill b).symbols[c.before.length+i.val]? = b.symbols[i.val]?
      simp [fill_symbols,List.append_assoc,List.getElem?_append_right (by omega : c.before.length ≤ c.before.length+i.val),
        List.getElem?_append_left i.isLt]
    exact maskEq.trans hi
  · intro a ha
    exact (big a).mpr (.inr ((middle _).mp ha))
  · intro a ha miss
    have frameMem := ((big a).mp ha).resolve_right (fun m => miss ((middle _).mpr m))
    have h := c.frame_outside _ _ _ frameMem
    simp only [Nat.zero_add,Outside,coord] at h
    have site (i : Fin b.symbols.length) :
        c.before.length ≤ (e i).val ∧ (e i).val < c.before.length+b.symbols.length := by
      change _ ≤ c.before.length+i.val ∧ _; have := i.isLt
      change _ ∧ c.before.length+i.val < _
      omega
    constructor
    · intro i _ hit
      have hs := site i
      rcases hit with hit | hit <;> have he := congrArg Fin.val hit <;> omega
    · intro i j _ _
      have si := site i
      have sj := site j
      simp only [Interior,Fin.lt_def]
      omega

private def shift (cut extra x : Nat) := if x < cut then x else x+extra
private def both (v : Nat → Nat) (a : Nat × Nat) := (v a.1,v a.2)

private theorem translate (f : Forest) (a b : Nat) (v : Nat → Nat)
    (agree : ∀ j < f.symbols.length, v (a+j) = b+j) :
    (f.endpoints a).map (both v) = f.endpoints b := by
  induction f generalizing a b with
  | nil => rfl
  | dot r ih | blocked r ih =>
    apply ih
    intro j hj
    simpa [Nat.add_assoc,Nat.add_comm 1 j] using agree (1+j) (by simp [symbols]; omega)
  | pair i r ii ir =>
    simp only [symbols,List.length_cons,List.length_append] at agree
    simp only [endpoints,List.cons_append,List.map_cons,List.map_append,both,List.cons.injEq,Prod.mk.injEq]
    refine ⟨⟨by simpa using agree 0 (by omega),by simpa [Nat.add_assoc] using agree (1+i.symbols.length) (by omega)⟩,?_⟩
    congr 1
    · apply ii
      intro j hj
      simpa [Nat.add_assoc] using agree (1+j) (by omega)
    · apply ir
      intro j hj
      simpa [Nat.add_assoc] using agree (2+i.symbols.length+j) (by omega)

private theorem map_frame (c : Context) (p k L : Nat) (le : k ≤ L) :
    (c.frame k p).map (both (shift (p+c.before.length+k) (L-k))) = c.frame L p := by
  induction c generalizing p with
  | siblings l r =>
    simp only [frame,before,List.map_append]
    congr 1
    · apply translate
      intro j hj
      simp [shift,show p+j < p+l.symbols.length+k by omega]
    · apply translate
      intro j _
      unfold shift
      split <;> omega
  | enclosed l r c ih =>
    let q := p+l.symbols.length
    let cut := q+1+c.before.length+k
    have eq : p+(before (.enclosed l r c)).length+k = cut := by
      simp [before,cut,q]; omega
    rw [eq]
    have left := translate l p p (shift cut (L-k)) (by
      intro j hj; simp [shift,cut,q,show p+j < p+l.symbols.length+1+c.before.length+k by omega])
    have right := translate r (q+2+(c.before.length+k+c.after.length))
      (q+2+(c.before.length+L+c.after.length)) (shift cut (L-k)) (by
        intro j _; unfold shift cut; split <;> omega)
    have head : both (shift cut (L-k)) (q,q+1+(c.before.length+k+c.after.length)) =
        (q,q+1+(c.before.length+L+c.after.length)) := by
      simp only [both,Prod.mk.injEq,shift,cut]
      constructor <;> split <;> omega
    simp only [frame,List.map_append,List.map_cons,left]
    change _ ++ (both _ (q,_) :: _) ++ _ = _ ++ ((q,_) :: _) ++ _
    rw [head,right,ih (q+1)]

private theorem blockSyms (k : Nat) : (blocks k).symbols = List.replicate k 'x' := by
  induction k <;> simp_all [blocks,symbols,List.replicate_succ]
private theorem blockEP (k p : Nat) : (blocks k).endpoints p = [] := by
  induction k generalizing p <;> simp_all [blocks,endpoints]

def slotEmb (c : Context) (b : Forest) (k : Nat) (le : k ≤ b.symbols.length) :
    Fin (c.fill (blocks k)).symbols.length ↪o Fin (c.fill b).symbols.length :=
  OrderEmbedding.ofStrictMono (fun i => ⟨shift (c.before.length+k) (b.symbols.length-k) i.val,by
    have hi := i.isLt
    simp only [fill_symbols,blockSyms,List.length_append,List.length_replicate] at hi ⊢
    unfold shift
    split <;> omega⟩) (by
      intro i j h
      change i.val < j.val at h
      change shift _ _ i.val < shift _ _ j.val
      unfold shift
      split <;> split <;> omega)

private theorem active_slot (c : Context) (b : Forest) (k : Nat) (le : k ≤ b.symbols.length)
    (i : Fin (c.fill (blocks k)).symbols.length) (active : (c.fill (blocks k)).mask i = false) :
    Outside c.before.length b.symbols.length ((c.slotEmb b k le) i).val ∧
      (c.fill b).mask ((c.slotEmb b k le) i) = false := by
  let p := c.before.length
  have sm : (c.fill (blocks k)).symbols[i.val]? ≠ some 'x' := by
    rw [List.getElem?_eq_getElem i.isLt]
    simpa [mask] using active
  have sym := congrArg (fun l : List Char => l[i.val]?) (c.fill_symbols (blocks k))
  simp only [blockSyms,List.append_assoc] at sym
  have sm' := sym ▸ sm
  let j := (c.slotEmb b k le) i
  have val : j.val = shift (p+k) (b.symbols.length-k) i.val := rfl
  have eqsym := congrArg (fun l : List Char => l[j.val]?) (c.fill_symbols b)
  simp only [List.append_assoc] at eqsym
  have outside : i.val < p ∨ p+k ≤ i.val := by
    by_contra! h
    apply sm'
    rw [List.getElem?_append_right (by omega : c.before.length ≤ i.val),
      List.getElem?_append_left (by simp; omega : i.val-c.before.length < (List.replicate k 'x').length)]
    simp [show i.val-c.before.length < k by omega]
  have noX : (c.fill b).symbols[j.val]? ≠ some 'x' := by
    rw [eqsym]
    rcases outside with hl | hr
    · have hval : j.val = i.val := by rw [val]; simp [shift,show i.val < p+k by omega]
      rw [hval,List.getElem?_append_left hl]
      rw [List.getElem?_append_left hl] at sm'
      exact sm'
    · have hp : p ≤ i.val := by omega
      have hv : j.val = i.val + (b.symbols.length-k) := by simp [val,shift,show ¬i.val < p+k by omega]
      rw [List.getElem?_append_right hp,List.getElem?_append_right (by simp; omega)] at sm'
      rw [List.getElem?_append_right (by omega : c.before.length ≤ j.val),
        List.getElem?_append_right (by omega : b.symbols.length ≤ j.val-c.before.length)]
      simp only [List.length_replicate] at sm'
      rwa [show j.val-c.before.length-b.symbols.length = i.val-c.before.length-k by omega]
  refine ⟨?_,?_⟩
  · change Outside p _ j.val
    unfold Outside
    rw [val]
    unfold shift
    split <;> omega
  · rw [List.getElem?_eq_getElem j.isLt] at noX
    simpa [mask,j] using noX

/-- All four non-crop edits fit this rule, including arbitrary permitted R4′
padding. The child has no available sites in the new slot. -/
theorem slot_trace (c : Context) (b : Forest) (k : Nat) (le : k ≤ b.symbols.length)
    (U : SecondaryStructure (c.fill (blocks k)).symbols.length)
    (T : SecondaryStructure (c.fill b).symbols.length)
    (gu : geometry U = ((c.fill (blocks k)).endpoints 0).toFinset)
    (gt : geometry T = ((c.fill b).endpoints 0).toFinset) :
    Trace (c.slotEmb b k le) (c.fill (blocks k)).mask (c.fill b).mask U T := by
  let e := c.slotEmb b k le
  let V := shift (c.before.length+k) (b.symbols.length-k)
  have frameEq : (c.frame k 0).map (both V) = c.frame b.symbols.length 0 := by
    simpa [V] using map_frame c 0 k b.symbols.length le
  have small (a : Arc (c.fill (blocks k)).symbols.length) :
      a ∈ U.arcs ↔ coord a ∈ c.frame k 0 := by
    rw [← mem_geom,gu,List.mem_toFinset,fill_endpoints,blockEP]
    simp [blockSyms]
  have img (a : Arc (c.fill b).symbols.length) :
      a ∈ (U.mapOrderEmbedding e).arcs ↔ coord a ∈ c.frame b.symbols.length 0 := by
    rw [← frameEq,List.mem_map,U.mem_mapOrderEmbedding_iff]
    constructor
    · rintro ⟨v,hv,rfl⟩
      exact ⟨_,(small _).mp hv,rfl⟩
    · rintro ⟨⟨l,r⟩,hp,eq⟩
      have hs : (l,r) ∈ (c.fill (blocks k)).endpoints 0 := by
        apply (c.fill_endpoints _ _ _).mpr
        left; simpa [blockSyms] using hp
      have bound := bounds _ _ hs
      let v : Arc (c.fill (blocks k)).symbols.length :=
        ⟨⟨l,by simp at bound; omega⟩,⟨r,by simp at bound; omega⟩,bound.2.1⟩
      exact ⟨v,(small _).mpr hp,Arc.ext (Fin.ext (congrArg Prod.fst eq)) (Fin.ext (congrArg Prod.snd eq))⟩
  have big (a : Arc (c.fill b).symbols.length) :
      a ∈ T.arcs ↔ coord a ∈ c.frame b.symbols.length 0 ∨ coord a ∈ b.endpoints c.before.length := by
    rw [← mem_geom,gt,List.mem_toFinset,c.fill_endpoints,Nat.zero_add]
  change Trace e _ _ U T
  refine ⟨fun i hi => (active_slot c b k le i hi).2,fun _ ha => (big _).mpr (.inl ((img _).mp ha)),?_⟩
  intro a ha miss
  have hb := ((big _).mp ha).resolve_left (fun h => miss ((img _).mpr h))
  have bd := bounds _ _ hb
  change c.before.length ≤ a.left.val ∧ a.left.val < a.right.val ∧ a.right.val < _ at bd
  have out (i) (hi : (c.fill (blocks k)).mask i = false) :
      (e i).val < c.before.length ∨ c.before.length+b.symbols.length ≤ (e i).val :=
    (active_slot c b k le i hi).1
  constructor
  · intro i hi hit
    have s := out i hi
    rcases hit with hit | hit <;> have he := congrArg Fin.val hit <;> omega
  · intro i j hi hj
    have si := out i hi
    have sj := out j hj
    simp only [Interior,Fin.lt_def]
    omega

#print axioms slot_trace

#print axioms crop_trace
end Context
end RNA.Hairpin.Locality.Forest
